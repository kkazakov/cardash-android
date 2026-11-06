package com.wasp.cardash_launcher

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothSocket
import java.io.InputStream
import java.io.OutputStream
import java.util.UUID
import java.util.concurrent.Executors
import java.util.concurrent.RejectedExecutionException
import java.util.concurrent.ScheduledFuture
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicInteger
import kotlin.math.min

/**
 * Minimal read-only ELM327 client over Bluetooth Classic SPP.
 *
 * It deliberately only polls the values CarDash displays: speed, throttle, MAF
 * and ambient temperature. All writes happen through one thread; the Flutter
 * side polls [snapshot] for the latest values.
 *
 * Connection attempts are bounded and have a watchdog. A cheap adapter that is
 * switched off or out of range must not keep the Bluetooth stack in a permanent
 * connect loop.
 */
class ObdService(
    private val adapter: BluetoothAdapter,
    private val device: BluetoothDevice,
) {
    companion object {
        private val SPP_UUID: UUID =
            UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
        private const val READ_TIMEOUT_MS = 2_000L
        private const val CONNECT_TIMEOUT_MS = 12_000L
        private const val MAX_FAILURES = 3
        private const val AMBIENT_EVERY = 30
        private const val FUEL_RATE_PROBE_EVERY = 30
        private const val MAX_FUEL_RATE_MISSES = 5
    }

    private val socketLock = Any()
    private val attemptId = AtomicInteger(0)
    private val watchdog = Executors.newSingleThreadScheduledExecutor { runnable ->
        Thread(runnable, "cardash-obd-watchdog").also { it.isDaemon = true }
    }

    @Volatile private var thread: Thread? = null
    @Volatile private var running = true
    @Volatile private var connected = false
    @Volatile private var connecting = true
    @Volatile private var retryExhausted = false
    @Volatile private var speedKmh: Double? = null
    @Volatile private var throttlePercent: Double? = null
    @Volatile private var mafGramsPerSecond: Double? = null
    @Volatile private var fuelRateLph: Double? = null
    @Volatile private var fuelRateSupported: Boolean? = null
    private var fuelRateMisses = 0
    @Volatile private var ambientCelsius: Double? = null
    @Volatile private var error: String? = null
    @Volatile private var lastPollAt: Long = 0L

    @Volatile private var socket: BluetoothSocket? = null
    @Volatile private var input: InputStream? = null
    @Volatile private var output: OutputStream? = null
    private var connectTimeout: ScheduledFuture<*>? = null
    private var failures = 0

    @Synchronized
    fun start() {
        if (thread?.isAlive == true) return
        running = true
        retryExhausted = false
        thread = Thread({ runLoop() }, "cardash-obd").also {
            it.isDaemon = true
            it.start()
        }
    }

    fun stop() {
        running = false
        connected = false
        connecting = false
        retryExhausted = false
        attemptId.incrementAndGet()
        cancelConnectTimeout()
        watchdog.shutdownNow()
        closeSocket()
        thread?.interrupt()
        thread = null
    }

    fun snapshot(): Map<String, Any?> {
        return mapOf(
            "connected" to connected,
            "connecting" to connecting,
            "speedKmh" to speedKmh,
            "throttle" to throttlePercent,
            "maf" to mafGramsPerSecond,
            "fuelRateLph" to fuelRateLph,
            "ambient" to ambientCelsius,
            "error" to error,
            "updatedAt" to lastPollAt,
            "retryExhausted" to retryExhausted,
        )
    }

    private fun runLoop() {
        var backoff = 1_000L
        while (running) {
            connecting = true
            connected = false
            error = null
            val attempt = attemptId.incrementAndGet()
            try {
                val candidate = device.createRfcommSocketToServiceRecord(SPP_UUID)
                var stopped = false
                synchronized(socketLock) {
                    if (!running) {
                        stopped = true
                    } else {
                        socket = candidate
                    }
                }
                if (stopped) {
                    closeQuietly(candidate)
                    return
                }
                try {
                    adapter.cancelDiscovery()
                } catch (_: Throwable) {
                    // Discovery is optional; some stacks reject this without scan permission.
                }
                scheduleConnectTimeout(candidate, attempt)
                candidate.connect()
                // Invalidate the watchdog before it can close a live socket.
                attemptId.incrementAndGet()
                cancelConnectTimeout()
                if (!running) {
                    closeSocket()
                    return
                }

                val candidateInput = candidate.inputStream
                val candidateOutput = candidate.outputStream
                stopped = false
                synchronized(socketLock) {
                    if (!running) {
                        stopped = true
                    } else {
                        input = candidateInput
                        output = candidateOutput
                    }
                }
                if (stopped) {
                    closeQuietly(candidate)
                    return
                }

                fuelRateLph = null
                fuelRateSupported = null
                fuelRateMisses = 0
                handshake()
                if (!running) {
                    closeSocket()
                    return
                }
                connected = true
                connecting = false
                error = null
                failures = 0
                retryExhausted = false
                backoff = 1_000L
                pollLoop()
            } catch (problem: Throwable) {
                connected = false
                connecting = false
                cancelConnectTimeout()
                closeSocket()
                if (!running) break
                failures++
                if (failures >= MAX_FAILURES) {
                    retryExhausted = true
                    error = "Could not connect to the OBD-II adapter. Tap Retry."
                    running = false
                    break
                }
                error = "OBD adapter did not respond (attempt $failures/$MAX_FAILURES)."
                try {
                    Thread.sleep(backoff)
                } catch (_: InterruptedException) {
                    Thread.currentThread().interrupt()
                    break
                }
                backoff = min(backoff * 2, 10_000L)
            } finally {
                cancelConnectTimeout()
            }
        }
        connected = false
        connecting = false
        if (retryExhausted) {
            error = "Could not connect to the OBD-II adapter. Tap Retry."
        }
    }

    private fun scheduleConnectTimeout(target: BluetoothSocket, attempt: Int) {
        cancelConnectTimeout()
        connectTimeout = try {
            watchdog.schedule(
                {
                    if (attemptId.get() == attempt) {
                        // Closing the socket aborts a blocked RFCOMM connect.
                        closeSocket()
                    }
                },
                CONNECT_TIMEOUT_MS,
                TimeUnit.MILLISECONDS,
            )
        } catch (_: RejectedExecutionException) {
            null
        }
    }

    private fun cancelConnectTimeout() {
        connectTimeout?.cancel(false)
        connectTimeout = null
    }

    private fun handshake() {
        var responded = false
        for (command in listOf("ATZ", "ATE0", "ATL0", "ATS0", "ATH0", "ATSP0")) {
            send(command)
            val response = readResponse(if (command == "ATZ") 3_000L else 2_000L)
            if (response.isNotBlank()) responded = true
        }
        if (!responded) {
            throw IllegalStateException("OBD adapter did not respond")
        }
        // ATSP0 can start a protocol search on the first OBD request. Let it
        // finish with a generous timeout so the search response is not left in
        // the socket to be mistaken for the next PID's answer.
        send("0100")
        readResponse(3_000L)
    }

    private fun pollLoop() {
        var tick = 0
        while (running && connected) {
            val speed = readPid("010D", 1)?.firstOrNull()?.toInt()?.and(0xFF)?.toDouble()
            // PID 5E is the ECU's own fuel rate. It matches the car's trip
            // computer and is the only reliable source for a diesel engine.
            // Probe it occasionally when it is unsupported or still unknown so
            // a slow/unsupported PID cannot add a timeout to every poll.
            val probeFuelRate =
                fuelRateSupported == true || tick % FUEL_RATE_PROBE_EVERY == 0
            val fuelRate = if (probeFuelRate) {
                readPid("015E", 2)?.let { bytes ->
                    (((bytes[0].toInt() and 0xFF) shl 8) or (bytes[1].toInt() and 0xFF)) / 20.0
                }
            } else {
                null
            }
            if (probeFuelRate) {
                if (fuelRate != null) {
                    fuelRateSupported = true
                    fuelRateMisses = 0
                } else {
                    fuelRateMisses++
                    if (fuelRateMisses >= MAX_FUEL_RATE_MISSES) {
                        fuelRateSupported = false
                    }
                }
            }
            // Keep MAF next to speed and fuel rate so a transient sample pairs
            // the economy inputs as closely as possible.
            val maf = readPid("0110", 2)?.let { bytes ->
                (((bytes[0].toInt() and 0xFF) shl 8) or (bytes[1].toInt() and 0xFF)) / 100.0
            }
            val throttle = readThrottle()
            if (tick % AMBIENT_EVERY == 0) {
                ambientCelsius = readAmbient()
            }
            speedKmh = speed
            fuelRateLph = fuelRate
            throttlePercent = throttle
            mafGramsPerSecond = maf
            lastPollAt = System.currentTimeMillis()
            tick++
            try {
                Thread.sleep(700)
            } catch (_: InterruptedException) {
                Thread.currentThread().interrupt()
                return
            }
        }
    }

    private fun readThrottle(): Double? {
        val pedal = readPid("0149", 1)?.firstOrNull()?.toInt()?.and(0xFF)
        if (pedal != null) return pedal * 100.0 / 255.0
        val plate = readPid("0111", 1)?.firstOrNull()?.toInt()?.and(0xFF)
        return plate?.let { it * 100.0 / 255.0 }
    }

    private fun readAmbient(): Double? {
        val raw = readPid("0146", 1)?.firstOrNull()?.toInt()?.and(0xFF) ?: return null
        val celsius = raw - 40.0
        if (celsius < -40.0 || celsius > 215.0) return null
        return celsius
    }

    private fun readPid(command: String, expectedBytes: Int): ByteArray? {
        send(command)
        val response = readResponse(READ_TIMEOUT_MS)
        val compact = response.uppercase()
            .replace("\r", "")
            .replace("\n", "")
            .replace(" ", "")
        val marker = "41" + command.substring(2)
        val markerAt = compact.indexOf(marker)
        if (markerAt < 0) return null
        val data = compact.substring(markerAt + marker.length)
        if (data.length < expectedBytes * 2) return null
        return ByteArray(expectedBytes) { index ->
            data.substring(index * 2, index * 2 + 2).toInt(16).toByte()
        }
    }

    private fun send(command: String) {
        val out = output ?: throw IllegalStateException("OBD socket is not open")
        // A late response from the previous command must not be mistaken for
        // this command's answer; drop anything still queued first.
        drainInput()
        out.write("$command\r".toByteArray())
        out.flush()
    }

    private fun drainInput() {
        val source = input ?: return
        try {
            val scratch = ByteArray(256)
            var quietUntil = System.currentTimeMillis() + 40
            while (System.currentTimeMillis() < quietUntil) {
                if (source.available() > 0) {
                    if (source.read(scratch) <= 0) break
                    quietUntil = System.currentTimeMillis() + 40
                } else {
                    Thread.sleep(5)
                }
            }
        } catch (_: Throwable) {
            // The next read/write will surface a socket that has gone away.
        }
    }

    private fun readResponse(timeoutMs: Long): String {
        val source = input ?: return ""
        val deadline = System.currentTimeMillis() + timeoutMs
        val bytes = StringBuilder()
        val buffer = ByteArray(512)
        while (running && System.currentTimeMillis() < deadline) {
            val available = try {
                source.available()
            } catch (_: Throwable) {
                0
            }
            if (available > 0) {
                val count = source.read(buffer)
                if (count > 0) {
                    bytes.append(String(buffer, 0, count, Charsets.US_ASCII))
                    if (bytes.contains('>')) break
                }
            } else {
                try {
                    Thread.sleep(15)
                } catch (_: InterruptedException) {
                    Thread.currentThread().interrupt()
                    break
                }
            }
        }
        return bytes.toString()
    }

    private fun closeSocket() {
        val doomed = synchronized(socketLock) {
            val current = socket
            socket = null
            input = null
            output = null
            current
        }
        closeQuietly(doomed)
    }

    private fun closeQuietly(target: BluetoothSocket?) {
        try {
            target?.close()
        } catch (_: Throwable) {
            // Best effort.
        }
    }
}

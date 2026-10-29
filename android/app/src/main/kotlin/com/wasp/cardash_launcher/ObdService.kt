package com.wasp.cardash_launcher

import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothSocket
import java.io.InputStream
import java.io.OutputStream
import java.util.UUID
import kotlin.math.min

/**
 * Minimal read-only ELM327 client over Bluetooth Classic SPP.
 *
 * It deliberately only polls the values CarDash displays: speed, throttle, MAF
 * and ambient temperature. All writes happen through one thread; the Flutter
 * side polls [snapshot] for the latest values.
 */
class ObdService(
    private val adapter: BluetoothAdapter,
    private val device: BluetoothDevice,
) {
    companion object {
        private val SPP_UUID: UUID =
            UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
        private const val READ_TIMEOUT_MS = 2_000L
        private const val AMBIENT_EVERY = 30
    }

    private var thread: Thread? = null
    @Volatile private var running = true
    @Volatile private var connected = false
    @Volatile private var connecting = true
    @Volatile private var speedKmh: Double? = null
    @Volatile private var throttlePercent: Double? = null
    @Volatile private var mafGramsPerSecond: Double? = null
    @Volatile private var ambientCelsius: Double? = null
    @Volatile private var error: String? = null
    @Volatile private var lastPollAt: Long = 0L

    private var socket: BluetoothSocket? = null
    private var input: InputStream? = null
    private var output: OutputStream? = null

    fun start() {
        thread = Thread({ runLoop() }, "cardash-obd").also {
            it.isDaemon = true
            it.start()
        }
    }

    fun stop() {
        running = false
        connected = false
        connecting = false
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
            "ambient" to ambientCelsius,
            "error" to error,
            "updatedAt" to lastPollAt,
        )
    }

    private fun runLoop() {
        var backoff = 1_000L
        while (running) {
            try {
                connecting = true
                connected = false
                error = null
                socket = device.createRfcommSocketToServiceRecord(SPP_UUID)
                try {
                    adapter.cancelDiscovery()
                } catch (_: Throwable) {
                    // Discovery is optional; some stacks reject this without scan permission.
                }
                socket?.connect()
                input = socket?.inputStream
                output = socket?.outputStream
                handshake()
                connected = true
                connecting = false
                error = null
                backoff = 1_000L
                pollLoop()
            } catch (problem: Throwable) {
                connected = false
                connecting = false
                error = problem.message ?: "OBD connection lost"
                closeSocket()
                if (running) {
                    try {
                        Thread.sleep(backoff)
                    } catch (_: InterruptedException) {
                        Thread.currentThread().interrupt()
                    }
                    backoff = min(backoff * 2, 10_000L)
                }
            }
        }
        connected = false
        connecting = false
    }

    private fun handshake() {
        for (command in listOf("ATZ", "ATE0", "ATL0", "ATS0", "ATSP0")) {
            send(command)
            readResponse(if (command == "ATZ") 3_000L else 2_000L)
        }
    }

    private fun pollLoop() {
        var tick = 0
        while (running && connected) {
            val speed = readPid("010D", 1)?.firstOrNull()?.toInt()?.and(0xFF)?.toDouble()
            val throttle = readThrottle()
            val maf = readPid("0110", 2)?.let { bytes ->
                (((bytes[0].toInt() and 0xFF) shl 8) or (bytes[1].toInt() and 0xFF)) / 100.0
            }
            if (tick % AMBIENT_EVERY == 0) {
                ambientCelsius = readAmbient()
            }
            speedKmh = speed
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
        val out = output ?: error("OBD socket is not open")
        out.write("$command\r".toByteArray())
        out.flush()
    }

    private fun readResponse(timeoutMs: Long): String {
        val input = input ?: return ""
        val deadline = System.currentTimeMillis() + timeoutMs
        val bytes = StringBuilder()
        val buffer = ByteArray(512)
        while (running && System.currentTimeMillis() < deadline) {
            val available = try {
                input.available()
            } catch (_: Throwable) {
                0
            }
            if (available > 0) {
                val count = input.read(buffer)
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
        try {
            socket?.close()
        } catch (_: Throwable) {
            // Best effort.
        }
        socket = null
        input = null
        output = null
    }
}

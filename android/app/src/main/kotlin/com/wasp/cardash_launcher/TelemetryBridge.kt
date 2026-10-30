package com.wasp.cardash_launcher

import android.Manifest
import android.app.Activity
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothManager
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Geocoder
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Locale
import java.util.concurrent.Executors

/**
 * Bluetooth OBD, bonded-device listing and one-shot location for weather.
 *
 * OBD is Bluetooth Classic SPP only. The adapter itself is never scanned here;
 * the user pairs the ELM327 in Android Settings first.
 */
class TelemetryBridge(private val activity: Activity) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "com.wasp.cardash_launcher/telemetry"
        private const val REQUEST_BLUETOOTH = 41
        private const val REQUEST_LOCATION = 42
        private const val KIND_BLUETOOTH = 1
        private const val KIND_LOCATION = 2
    }

    private var channel: MethodChannel? = null
    private var obdService: ObdService? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private val locationExecutor = Executors.newSingleThreadExecutor()
    private var gpsManager: LocationManager? = null
    private var gpsListener: LocationListener? = null
    private var gpsLastLocation: Location? = null
    private var gpsLastFixAt: Long = 0L
    @Volatile private var gpsHasFix = false
    @Volatile private var gpsSpeedKmh: Double? = null
    @Volatile private var gpsUpdatedAt: Long = 0L
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var pendingPermissionKind = 0
    @Volatile private var disposed = false

    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(this) }
    }

    fun dispose() {
        disposed = true
        obdService?.stop()
        obdService = null
        stopGpsSpeed()
        channel?.setMethodCallHandler(null)
        channel = null
        locationExecutor.shutdownNow()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "listBondedDevices" -> listBondedDevices(result)
            "isBluetoothEnabled" -> result.success(bluetoothAdapter()?.isEnabled == true)
            "openBluetoothSettings" -> result.success(openBluetoothSettings())
            "ensureBluetoothPermission" -> ensurePermission(KIND_BLUETOOTH, result)
            "ensureLocationPermission" -> ensurePermission(KIND_LOCATION, result)
            "getLocation" -> getLocation(result)
            "connectObd" -> connectObd(call, result)
            "disconnectObd" -> {
                obdService?.stop()
                obdService = null
                result.success(true)
            }
            "getObdState" -> result.success(obdService?.snapshot() ?: emptyObdState())
            "startGpsSpeed" -> result.success(startGpsSpeed())
            "stopGpsSpeed" -> {
                stopGpsSpeed()
                result.success(true)
            }
            "getGpsSpeed" -> result.success(gpsSpeedState())
            else -> result.notImplemented()
        }
    }

    fun onRequestPermissionsResult(requestCode: Int, grantResults: IntArray) {
        val result = pendingPermissionResult ?: return
        val kind = pendingPermissionKind
        if (requestCode != REQUEST_BLUETOOTH && requestCode != REQUEST_LOCATION) return
        pendingPermissionResult = null
        pendingPermissionKind = 0
        result.success(
            if (kind == KIND_BLUETOOTH) hasBluetoothPermission() else hasLocationPermission(),
        )
    }

    private fun emptyObdState(): Map<String, Any?> {
        return mapOf(
            "connected" to false,
            "connecting" to false,
            "speedKmh" to null,
            "throttle" to null,
            "maf" to null,
            "ambient" to null,
            "error" to null,
            "updatedAt" to 0L,
        )
    }

    private fun bluetoothAdapter(): BluetoothAdapter? {
        return try {
            activity.getSystemService(BluetoothManager::class.java)?.adapter
        } catch (_: Throwable) {
            null
        }
    }

    private fun openBluetoothSettings(): Boolean {
        return try {
            val intent = Intent(Settings.ACTION_BLUETOOTH_SETTINGS)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            activity.startActivity(intent)
            true
        } catch (_: Throwable) {
            false
        }
    }

    private fun hasBluetoothPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return true
        return activity.checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) ==
            PackageManager.PERMISSION_GRANTED
    }

    private fun hasLocationPermission(): Boolean {
        val fine = activity.checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) ==
            PackageManager.PERMISSION_GRANTED
        val coarse = activity.checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) ==
            PackageManager.PERMISSION_GRANTED
        return fine || coarse
    }


    private fun hasFineLocationPermission(): Boolean {
        return activity.checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) ==
            PackageManager.PERMISSION_GRANTED
    }

    /**
     * Starts GPS speed updates without requesting permission. Returns false when
     * precise location is not already granted or the GPS provider is disabled.
     */
    private fun startGpsSpeed(): Boolean {
        if (!hasFineLocationPermission()) {
            stopGpsSpeed()
            return false
        }
        val manager = try {
            activity.getSystemService(LocationManager::class.java)
        } catch (_: Throwable) {
            null
        } ?: run {
            stopGpsSpeed()
            return false
        }
        val enabled = try {
            manager.isProviderEnabled(LocationManager.GPS_PROVIDER)
        } catch (_: Throwable) {
            false
        }
        if (!enabled) {
            stopGpsSpeed()
            return false
        }

        stopGpsSpeed()
        gpsManager = manager
        val listener = object : LocationListener {
            override fun onLocationChanged(location: Location) {
                updateGpsSpeed(location)
            }

            override fun onProviderDisabled(provider: String) {
                if (provider == LocationManager.GPS_PROVIDER) {
                    gpsHasFix = false
                    gpsSpeedKmh = null
                    gpsUpdatedAt = 0L
                }
            }

            override fun onProviderEnabled(provider: String) {}
            override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
        }
        gpsListener = listener
        return try {
            manager.requestLocationUpdates(
                LocationManager.GPS_PROVIDER,
                500L,
                0f,
                listener,
                Looper.getMainLooper(),
            )
            val last = try {
                manager.getLastKnownLocation(LocationManager.GPS_PROVIDER)
            } catch (_: Throwable) {
                null
            }
            if (last != null && System.currentTimeMillis() - last.time < 5_000L) {
                updateGpsSpeed(last)
            }
            true
        } catch (_: Throwable) {
            stopGpsSpeed()
            false
        }
    }

    private fun stopGpsSpeed() {
        val manager = gpsManager
        val listener = gpsListener
        if (manager != null && listener != null) {
            try {
                manager.removeUpdates(listener)
            } catch (_: Throwable) {
                // Best effort.
            }
        }
        gpsManager = null
        gpsListener = null
        gpsLastLocation = null
        gpsLastFixAt = 0L
        gpsHasFix = false
        gpsSpeedKmh = null
        gpsUpdatedAt = 0L
    }

    private fun updateGpsSpeed(location: Location) {
        if (!hasFineLocationPermission()) return
        val now = System.currentTimeMillis()
        val previous = gpsLastLocation
        val previousAt = gpsLastFixAt
        var speed = when {
            location.hasSpeed() -> location.speed * 3.6
            previous != null && previousAt > 0L -> {
                val seconds = (now - previousAt) / 1000.0
                if (seconds in 0.2..5.0) {
                    val meters = previous.distanceTo(location)
                    if (meters < 2.0) 0.0 else meters / seconds * 3.6
                } else {
                    0.0
                }
            }
            else -> 0.0
        }
        if (!speed.isFinite() || speed < 2.0) speed = 0.0
        gpsLastLocation = location
        gpsLastFixAt = now
        gpsSpeedKmh = speed
        gpsUpdatedAt = now
        gpsHasFix = true
    }

    private fun gpsSpeedState(): Map<String, Any?> {
        val permission = hasFineLocationPermission()
        val valid = permission && gpsHasFix
        return mapOf(
            "hasPermission" to permission,
            "hasFix" to valid,
            "speedKmh" to if (valid) gpsSpeedKmh else null,
            "updatedAt" to if (permission) gpsUpdatedAt else 0L,
        )
    }

    private fun ensurePermission(kind: Int, result: MethodChannel.Result) {
        val granted = if (kind == KIND_BLUETOOTH) {
            hasBluetoothPermission()
        } else {
            hasLocationPermission()
        }
        if (granted) {
            result.success(true)
            return
        }
        if (pendingPermissionResult != null) {
            result.error("permission_busy", "Another permission request is in progress.", null)
            return
        }
        pendingPermissionResult = result
        pendingPermissionKind = kind

        val permissions = if (kind == KIND_BLUETOOTH) {
            arrayOf(Manifest.permission.BLUETOOTH_CONNECT)
        } else {
            arrayOf(
                Manifest.permission.ACCESS_FINE_LOCATION,
                Manifest.permission.ACCESS_COARSE_LOCATION,
            )
        }
        val code = if (kind == KIND_BLUETOOTH) REQUEST_BLUETOOTH else REQUEST_LOCATION
        try {
            activity.requestPermissions(permissions, code)
        } catch (_: Throwable) {
            pendingPermissionResult = null
            pendingPermissionKind = 0
            result.success(false)
        }
    }

    private fun listBondedDevices(result: MethodChannel.Result) {
        if (!hasBluetoothPermission()) {
            result.error("permission", "Bluetooth permission is required.", null)
            return
        }
        val adapter = bluetoothAdapter()
        if (adapter == null) {
            result.error("unavailable", "Bluetooth is not available on this device.", null)
            return
        }
        if (!adapter.isEnabled) {
            result.error("disabled", "Bluetooth is turned off.", null)
            return
        }
        try {
            val devices = adapter.bondedDevices
                .map {
                    mapOf(
                        "name" to (it.name ?: "Unknown device"),
                        "address" to it.address,
                    )
                }
                .sortedBy { (it["name"] as? String)?.lowercase(Locale.getDefault()) ?: "" }
            result.success(devices)
        } catch (problem: Throwable) {
            result.error("list_failed", problem.message ?: "Could not list Bluetooth devices.", null)
        }
    }

    private fun connectObd(call: MethodCall, result: MethodChannel.Result) {
        val mac = call.argument<String>("address")
        if (mac.isNullOrBlank()) {
            result.error("bad_arguments", "A Bluetooth address is required.", null)
            return
        }
        if (!hasBluetoothPermission()) {
            result.error("permission", "Bluetooth permission is required.", null)
            return
        }
        val adapter = bluetoothAdapter()
        if (adapter == null) {
            result.error("unavailable", "Bluetooth is not available on this device.", null)
            return
        }
        if (!adapter.isEnabled) {
            result.error("disabled", "Bluetooth is turned off.", null)
            return
        }
        try {
            obdService?.stop()
            val device = adapter.getRemoteDevice(mac)
            obdService = ObdService(adapter, device).also { it.start() }
            result.success(true)
        } catch (problem: Throwable) {
            result.error("connect_failed", problem.message ?: "Could not start OBD.", null)
        }
    }

    private fun getLocation(result: MethodChannel.Result) {
        if (!hasLocationPermission()) {
            result.error("permission", "Location permission is required.", null)
            return
        }
        val manager = try {
            activity.getSystemService(LocationManager::class.java)
        } catch (_: Throwable) {
            null
        }
        if (manager == null) {
            result.error("unavailable", "Location is not available on this device.", null)
            return
        }

        val providers = listOf(
            LocationManager.GPS_PROVIDER,
            LocationManager.NETWORK_PROVIDER,
        ).filter {
            try {
                manager.isProviderEnabled(it)
            } catch (_: Throwable) {
                false
            }
        }
        val best = providers.mapNotNull {
            try {
                manager.getLastKnownLocation(it)
            } catch (_: Throwable) {
                null
            }
        }.maxByOrNull { it.time }

        if (best != null) {
            finishLocation(best, result)
            return
        }
        if (providers.isEmpty()) {
            result.error("location", "No location provider is enabled.", null)
            return
        }

        var delivered = false
        lateinit var listener: LocationListener
        val timeout = Runnable {
            if (delivered) return@Runnable
            delivered = true
            try {
                manager.removeUpdates(listener)
            } catch (_: Throwable) {
                // Best effort.
            }
            result.error("location", "Could not get a location fix.", null)
        }

        listener = object : LocationListener {
            override fun onLocationChanged(location: Location) {
                if (delivered) return
                delivered = true
                mainHandler.removeCallbacks(timeout)
                try {
                    manager.removeUpdates(this)
                } catch (_: Throwable) {
                    // Best effort.
                }
                finishLocation(location, result)
            }

            override fun onProviderDisabled(provider: String) {}
            override fun onProviderEnabled(provider: String) {}
            override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
        }

        try {
            for (provider in providers) {
                manager.requestLocationUpdates(
                    provider,
                    0L,
                    0f,
                    listener,
                    Looper.getMainLooper(),
                )
            }
            mainHandler.postDelayed(timeout, 15_000L)
        } catch (problem: Throwable) {
            delivered = true
            result.error("location", problem.message ?: "Could not start location updates.", null)
        }
    }

    private fun finishLocation(location: Location, result: MethodChannel.Result) {
        val latitude = location.latitude
        val longitude = location.longitude
        locationExecutor.execute {
            var place = ""
            try {
                if (Geocoder.isPresent()) {
                    @Suppress("DEPRECATION")
                    val addresses = Geocoder(activity, Locale.getDefault())
                        .getFromLocation(latitude, longitude, 1)
                    val address = addresses?.firstOrNull()
                    place = address?.locality
                        ?: address?.subAdminArea
                        ?: address?.adminArea
                        ?: address?.countryName
                        ?: ""
                }
            } catch (_: Throwable) {
                // A missing place name is fine; weather can still use coordinates.
            }
            if (disposed) return@execute
            mainHandler.post {
                if (!disposed) {
                    result.success(
                        mapOf(
                            "latitude" to latitude,
                            "longitude" to longitude,
                            "place" to place,
                        ),
                    )
                }
            }
        }
    }
}

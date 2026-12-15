package com.wasp.cardash_launcher

import android.app.Activity
import android.app.role.RoleManager
import android.content.ComponentName
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import android.net.Uri
import androidx.core.content.FileProvider
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.File
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors

/**
 * Exposes the package manager and the launcher role to Flutter.
 *
 * Icon and label lookups are done on a worker thread; results are posted back
 * to the platform thread because MethodChannel.Result is not thread-safe.
 */
class LauncherBridge(private val activity: Activity) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "com.wasp.cardash_launcher/apps"
        private const val ICON_SIZE_PX = 96
        private const val UPDATE_DOWNLOAD_HOST = "github.com"
        private const val UPDATE_DOWNLOAD_PATH_PREFIX =
            "/kkazakov/cardash-android/releases/download/"
    }

    private var channel: MethodChannel? = null
    private val executor = Executors.newSingleThreadExecutor()
    private val updateExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    @Volatile private var updateBusy = false
    @Volatile private var disposed = false

    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(this) }
    }

    fun dispose() {
        disposed = true
        channel?.setMethodCallHandler(null)
        channel = null
        executor.shutdownNow()
        updateExecutor.shutdownNow()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "listApps" -> loadApps(result)
            "launchApp" -> launchApp(call, result)
            "isDefaultHome" -> result.success(isDefaultHome())
            "requestDefaultHome" -> result.success(requestDefaultHome())
            "openUrl" -> openUrl(call, result)
            "downloadAndInstallUpdate" -> downloadAndInstallUpdate(call, result)
            else -> result.notImplemented()
        }
    }

    private fun downloadAndInstallUpdate(call: MethodCall, result: MethodChannel.Result) {
        val url = call.argument<String>("url")
        if (url.isNullOrBlank()) {
            result.error("bad_arguments", "An update URL is required.", null)
            return
        }
        if (!canInstallPackages()) {
            openUnknownSourcesSettings()
            result.success(
                mapOf(
                    "started" to false,
                    "permissionRequired" to true,
                    "message" to "Allow CarDash to install unknown apps, then tap Update again.",
                ),
            )
            return
        }
        if (updateBusy) {
            result.error("busy", "An update download is already running.", null)
            return
        }
        updateBusy = true
        updateExecutor.execute {
            try {
                val uri = Uri.parse(url)
                val path = uri.path.orEmpty()
                if (uri.scheme != "https" ||
                    uri.host != UPDATE_DOWNLOAD_HOST ||
                    !path.startsWith(UPDATE_DOWNLOAD_PATH_PREFIX)
                ) {
                    throw IllegalArgumentException("Untrusted update URL.")
                }
                val directory = File(activity.cacheDir, "updates")
                if (!directory.exists() && !directory.mkdirs()) {
                    throw IllegalStateException("Could not prepare update storage.")
                }
                val target = File(directory, "cardash-update.apk")
                val partial = File(directory, "cardash-update.apk.part")
                if (target.exists()) target.delete()
                if (partial.exists()) partial.delete()

                val connection = (URL(url).openConnection() as HttpURLConnection).apply {
                    instanceFollowRedirects = true
                    connectTimeout = 15_000
                    readTimeout = 90_000
                    setRequestProperty("User-Agent", "CarDash/${activity.packageName}")
                }
                try {
                    val status = connection.responseCode
                    if (status !in 200..299) {
                        throw IllegalStateException("Update download failed (HTTP $status).")
                    }
                    connection.inputStream.use { input ->
                        partial.outputStream().buffered().use { output ->
                            input.copyTo(output)
                        }
                    }
                } finally {
                    connection.disconnect()
                }
                if (partial.length() <= 0L) {
                    throw IllegalStateException("Downloaded update is empty.")
                }
                if (!partial.renameTo(target)) {
                    throw IllegalStateException("Could not finalize the update file.")
                }

                val archive = activity.packageManager.getPackageArchiveInfo(target.absolutePath, 0)
                @Suppress("DEPRECATION")
                val current = activity.packageManager.getPackageInfo(activity.packageName, 0)
                if (archive == null || archive.packageName != activity.packageName) {
                    target.delete()
                    throw IllegalStateException("Downloaded file is not a CarDash package.")
                }
                if (archive.longVersionCode <= current.longVersionCode) {
                    target.delete()
                    throw IllegalStateException("Downloaded update is not newer than the installed app.")
                }

                val authority = activity.packageName + ".fileprovider"
                val contentUri = FileProvider.getUriForFile(activity, authority, target)
                val intent = Intent(Intent.ACTION_VIEW).apply {
                    setDataAndType(contentUri, "application/vnd.android.package-archive")
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                }
                activity.runOnUiThread {
                    try {
                        activity.startActivity(intent)
                        result.success(
                            mapOf(
                                "started" to true,
                                "permissionRequired" to false,
                                "message" to "Download complete. Confirm installation in the system prompt.",
                            ),
                        )
                    } catch (_: Throwable) {
                        result.success(
                            mapOf(
                                "started" to false,
                                "permissionRequired" to false,
                                "message" to "Could not open the Android installer.",
                            ),
                        )
                    }
                }
            } catch (problem: Throwable) {
                result.success(
                    mapOf(
                        "started" to false,
                        "permissionRequired" to false,
                        "message" to (problem.message ?: "Could not download the update."),
                    ),
                )
            } finally {
                updateBusy = false
            }
        }
    }

    private fun canInstallPackages(): Boolean {
        return activity.packageManager.canRequestPackageInstalls()
    }

    private fun openUnknownSourcesSettings() {
        try {
            activity.startActivity(
                Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:${activity.packageName}"),
                ),
            )
        } catch (_: Throwable) {
            // The caller still receives permissionRequired and can retry.
        }
    }

    private fun openUrl(call: MethodCall, result: MethodChannel.Result) {
        val url = call.argument<String>("url")
        if (url.isNullOrBlank()) {
            result.error("bad_arguments", "A URL is required.", null)
            return
        }
        try {
            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            activity.startActivity(intent)
            result.success(true)
        } catch (_: Throwable) {
            result.success(false)
        }
    }

    private fun loadApps(result: MethodChannel.Result) {
        executor.execute {
            val apps = try {
                queryApps()
            } catch (error: Throwable) {
                post { result.error("list_failed", error.message ?: "Could not list apps.", null) }
                return@execute
            }
            post { result.success(apps) }
        }
    }

    private fun queryApps(): List<Map<String, Any?>> {
        val pm = activity.packageManager
        @Suppress("DEPRECATION")
        val resolved = pm.queryIntentActivities(
            Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER),
            0,
        )

        val seenPackages = HashSet<String>()
        val apps = ArrayList<Map<String, Any?>>(resolved.size)
        for (info in resolved) {
            val packageName = info.activityInfo?.packageName ?: continue
            val activityName = info.activityInfo?.name ?: continue
            if (packageName == activity.packageName) continue
            if (!seenPackages.add(packageName)) continue

            val label = try {
                info.loadLabel(pm)?.toString()?.trim().orEmpty()
            } catch (_: Throwable) {
                ""
            }.ifBlank { packageName }

            val iconBytes = try {
                drawableToPng(info.loadIcon(pm))
            } catch (_: Throwable) {
                null
            }

            val isSystem = try {
                val appInfo = pm.getApplicationInfo(packageName, 0)
                (appInfo.flags and (
                    ApplicationInfo.FLAG_SYSTEM or
                        ApplicationInfo.FLAG_UPDATED_SYSTEM_APP
                    )) != 0
            } catch (_: Throwable) {
                false
            }

            apps.add(
                mapOf(
                    "package" to packageName,
                    "activity" to activityName,
                    "label" to label,
                    "icon" to iconBytes,
                    "system" to isSystem,
                ),
            )
        }
        apps.sortBy { (it["label"] as? String)?.lowercase() ?: "" }
        return apps
    }

    private fun drawableToPng(drawable: Drawable): ByteArray {
        val bitmap = Bitmap.createBitmap(ICON_SIZE_PX, ICON_SIZE_PX, Bitmap.Config.ARGB_8888)
        return try {
            val canvas = Canvas(bitmap)
            drawable.setBounds(0, 0, ICON_SIZE_PX, ICON_SIZE_PX)
            drawable.draw(canvas)
            ByteArrayOutputStream().use { stream ->
                bitmap.compress(Bitmap.CompressFormat.PNG, 92, stream)
                stream.toByteArray()
            }
        } finally {
            bitmap.recycle()
        }
    }

    private fun launchApp(call: MethodCall, result: MethodChannel.Result) {
        val packageName = call.argument<String>("package")
        val activityName = call.argument<String>("activity")
        if (packageName.isNullOrBlank() || activityName.isNullOrBlank()) {
            result.error("bad_arguments", "A package and activity are required.", null)
            return
        }

        try {
            val component = ComponentName(packageName, activityName)
            val intent = Intent(Intent.ACTION_MAIN).apply {
                addCategory(Intent.CATEGORY_LAUNCHER)
                this.component = component
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED)
            }
            activity.startActivity(intent)
            result.success(true)
        } catch (_: Throwable) {
            // Some apps change their launcher activity after an update. Fall back
            // to the package's current launch intent before reporting a failure.
            val fallback = try {
                activity.packageManager.getLaunchIntentForPackage(packageName)
            } catch (_: Throwable) {
                null
            }
            if (fallback != null) {
                try {
                    fallback.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    activity.startActivity(fallback)
                    result.success(true)
                    return
                } catch (_: Throwable) {
                    // Fall through to the error below.
                }
            }
            result.error("launch_failed", "Could not open $packageName.", null)
        }
    }

    private fun isDefaultHome(): Boolean {
        return try {
            val roleManager = activity.getSystemService(RoleManager::class.java)
            if (roleManager != null && roleManager.isRoleAvailable(RoleManager.ROLE_HOME)) {
                roleManager.isRoleHeld(RoleManager.ROLE_HOME)
            } else {
                val homeIntent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME)
                val resolved = activity.packageManager.resolveActivity(
                    homeIntent,
                    PackageManager.MATCH_DEFAULT_ONLY,
                )
                resolved?.activityInfo?.packageName == activity.packageName
            }
        } catch (_: Throwable) {
            false
        }
    }

    private fun requestDefaultHome(): Boolean {
        return try {
            val roleManager = activity.getSystemService(RoleManager::class.java)
            if (roleManager != null && roleManager.isRoleAvailable(RoleManager.ROLE_HOME)) {
                if (roleManager.isRoleHeld(RoleManager.ROLE_HOME)) {
                    false
                } else {
                    activity.startActivityForResult(
                        roleManager.createRequestRoleIntent(RoleManager.ROLE_HOME),
                        9,
                    )
                    true
                }
            } else {
                activity.startActivity(Intent(Settings.ACTION_HOME_SETTINGS))
                true
            }
        } catch (_: Throwable) {
            false
        }
    }

    private fun post(block: () -> Unit) {
        if (!disposed) mainHandler.post(block)
    }
}

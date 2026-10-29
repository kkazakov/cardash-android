package com.wasp.cardash_launcher

import android.app.Activity
import android.app.NotificationManager
import android.content.ComponentName
import android.content.Intent
import android.media.MediaMetadata
import android.media.session.MediaSessionManager
import android.media.session.PlaybackState
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** Read-only now-playing metadata and song progress. */
class MediaBridge(private val activity: Activity) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "com.wasp.cardash_launcher/media"
    }

    private var channel: MethodChannel? = null

    private val component: ComponentName
        get() = ComponentName(activity, CardashNotificationListener::class.java)

    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(this) }
    }

    fun dispose() {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getMediaState" -> result.success(readState())
            "openNotificationAccessSettings" -> result.success(openAccessSettings())
            else -> result.notImplemented()
        }
    }

    private fun hasAccess(): Boolean {
        return try {
            val manager = activity.getSystemService(NotificationManager::class.java)
            manager?.isNotificationListenerAccessGranted(component) == true
        } catch (_: Throwable) {
            false
        }
    }

    private fun readState(): Map<String, Any?> {
        val access = hasAccess()
        if (!access) return emptyState(access)
        return try {
            val manager = activity.getSystemService(MediaSessionManager::class.java)
                ?: return emptyState(access)
            val sessions = manager.getActiveSessions(component)
            val usable = sessions.filter { controller ->
                val title = controller.metadata?.getString(MediaMetadata.METADATA_KEY_TITLE)
                    ?: controller.metadata?.getString(MediaMetadata.METADATA_KEY_DISPLAY_TITLE)
                !title.isNullOrBlank() || controller.playbackState != null
            }
            val controller = usable.firstOrNull {
                it.playbackState?.state == PlaybackState.STATE_PLAYING
            } ?: usable.firstOrNull() ?: return emptyState(access)

            val metadata = controller.metadata
            val title = metadata?.getString(MediaMetadata.METADATA_KEY_TITLE)?.trim()
                ?.takeIf { it.isNotEmpty() }
                ?: metadata?.getString(MediaMetadata.METADATA_KEY_DISPLAY_TITLE)?.trim()
                    ?.takeIf { it.isNotEmpty() }
            val artist = metadata?.getString(MediaMetadata.METADATA_KEY_ARTIST)?.trim()
                ?.takeIf { it.isNotEmpty() }
                ?: metadata?.getString(MediaMetadata.METADATA_KEY_ALBUM_ARTIST)?.trim()
                    ?.takeIf { it.isNotEmpty() }
            val duration = metadata?.getLong(MediaMetadata.METADATA_KEY_DURATION)
                ?.coerceAtLeast(0L) ?: 0L
            val playback = controller.playbackState
            val position = playback?.position?.coerceAtLeast(0L) ?: 0L
            val playing = playback?.state == PlaybackState.STATE_PLAYING

            mapOf(
                "hasAccess" to true,
                "hasSession" to true,
                "playing" to playing,
                "title" to title,
                "artist" to artist,
                "packageName" to controller.packageName,
                "durationMs" to duration,
                "positionMs" to if (duration > 0) position.coerceAtMost(duration) else position,
            )
        } catch (_: Throwable) {
            emptyState(access)
        }
    }

    private fun emptyState(access: Boolean): Map<String, Any?> {
        return mapOf(
            "hasAccess" to access,
            "hasSession" to false,
            "playing" to false,
            "title" to null,
            "artist" to null,
            "packageName" to null,
            "durationMs" to 0L,
            "positionMs" to 0L,
        )
    }

    private fun openAccessSettings(): Boolean {
        return try {
            val listener = component
            val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                Intent(Settings.ACTION_NOTIFICATION_LISTENER_DETAIL_SETTINGS).apply {
                    putExtra(
                        Settings.EXTRA_NOTIFICATION_LISTENER_COMPONENT_NAME,
                        listener.flattenToString(),
                    )
                }
            } else {
                Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
            }
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            activity.startActivity(intent)
            true
        } catch (_: Throwable) {
            try {
                val fallback = Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                activity.startActivity(fallback)
                true
            } catch (_: Throwable) {
                false
            }
        }
    }
}

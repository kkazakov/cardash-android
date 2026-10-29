package com.wasp.cardash_launcher

import android.service.notification.NotificationListenerService

/**
 * Enables the media-session component used for now-playing metadata.
 *
 * CarDash never reads notification content. The service only makes this package
 * eligible to query MediaSessionManager for the active media title, position and
 * playback state.
 */
class CardashNotificationListener : NotificationListenerService()

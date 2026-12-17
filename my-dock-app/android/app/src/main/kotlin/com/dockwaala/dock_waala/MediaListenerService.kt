package com.dockwaala.dock_waala

import android.service.notification.NotificationListenerService

/**
 * Required by Android's MediaSessionManager.getActiveSessions() so Dock Waala
 * can read active media metadata and send transport controls when the user
 * grants Notification Access.
 */
class MediaListenerService : NotificationListenerService()

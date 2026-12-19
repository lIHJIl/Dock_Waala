package com.dockwaala.dock_waala

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.ActivityInfo
import android.media.MediaMetadata
import android.media.session.MediaController
import android.media.session.MediaSessionManager
import android.media.session.PlaybackState
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.view.Display
import android.view.WindowManager
import androidx.core.app.NotificationManagerCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val mediaChannelName = "com.dockwaala/media"
    private val displayChannelName = "com.dockwaala/display"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        applyStandbyWindowFlags()
    }

    override fun onResume() {
        super.onResume()
        applyStandbyWindowFlags()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, mediaChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isPermissionGranted" -> result.success(isNotificationAccessGranted())
                    "openPermissionSettings" -> {
                        startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                        result.success(true)
                    }
                    "getPlaybackState" -> result.success(getPlaybackStateMap())
                    "playPause" -> {
                        val controller = getActiveMediaController()
                        if (controller != null) {
                            val playing = controller.playbackState?.state == PlaybackState.STATE_PLAYING
                            if (playing) {
                                controller.transportControls.pause()
                            } else {
                                controller.transportControls.play()
                            }
                        }
                        result.success(controller != null)
                    }
                    "next" -> {
                        val controller = getActiveMediaController()
                        controller?.transportControls?.skipToNext()
                        result.success(controller != null)
                    }
                    "previous" -> {
                        val controller = getActiveMediaController()
                        controller?.transportControls?.skipToPrevious()
                        result.success(controller != null)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, displayChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setRefreshMode" -> {
                        val mode = call.argument<String>("mode") ?: "auto"
                        applyRefreshMode(mode)
                        result.success(true)
                    }
                    "getSupportedRefreshRates" -> result.success(getRefreshRateStats())
                    else -> result.notImplemented()
                }
            }
    }

    private fun getCurrentDisplay(): Display? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            display
        } else {
            @Suppress("DEPRECATION")
            windowManager.defaultDisplay
        }
    }

    private fun applyRefreshMode(mode: String) {
        val currentDisplay = getCurrentDisplay() ?: return
        val params = window.attributes
        val currentMode = currentDisplay.mode
        val matchingModes = currentDisplay.supportedModes.filter {
            it.physicalWidth == currentMode.physicalWidth &&
                it.physicalHeight == currentMode.physicalHeight
        }
        when (mode) {
            "high" -> {
                val maxMode = matchingModes.maxByOrNull { it.refreshRate }
                if (maxMode != null) {
                    params.preferredDisplayModeId = maxMode.modeId
                }
            }
            "low" -> {
                val minMode = matchingModes.minByOrNull { it.refreshRate }
                if (minMode != null) {
                    params.preferredDisplayModeId = minMode.modeId
                }
            }
            else -> {
                params.preferredDisplayModeId = 0
            }
        }
        window.attributes = params
    }

    private fun getRefreshRateStats(): Map<String, Float> {
        val currentDisplay = getCurrentDisplay() ?: return mapOf(
            "minHz" to 60f,
            "maxHz" to 60f,
            "currentHz" to 60f,
        )
        val currentMode = currentDisplay.mode
        val matchingModes = currentDisplay.supportedModes.filter {
            it.physicalWidth == currentMode.physicalWidth &&
                it.physicalHeight == currentMode.physicalHeight
        }
        val minHz = matchingModes.minOfOrNull { it.refreshRate } ?: currentMode.refreshRate
        val maxHz = matchingModes.maxOfOrNull { it.refreshRate } ?: currentMode.refreshRate
        return mapOf(
            "minHz" to minHz,
            "maxHz" to maxHz,
            "currentHz" to currentMode.refreshRate,
        )
    }

    private fun isNotificationAccessGranted(): Boolean {
        return NotificationManagerCompat
            .getEnabledListenerPackages(this)
            .contains(packageName)
    }

    private fun getActiveMediaController(): MediaController? {
        if (!isNotificationAccessGranted()) return null
        return try {
            val manager = getSystemService(Context.MEDIA_SESSION_SERVICE) as MediaSessionManager
            val component = ComponentName(this, MediaListenerService::class.java)
            val sessions = manager.getActiveSessions(component)
            sessions.firstOrNull { it.playbackState?.state == PlaybackState.STATE_PLAYING }
                ?: sessions.firstOrNull()
        } catch (_: SecurityException) {
            null
        }
    }

    private fun getPlaybackStateMap(): Map<String, Any?>? {
        val controller = getActiveMediaController() ?: return null
        val metadata = controller.metadata
        val title = metadata?.getString(MediaMetadata.METADATA_KEY_TITLE)
        val artist = metadata?.getString(MediaMetadata.METADATA_KEY_ARTIST)
        val isPlaying = controller.playbackState?.state == PlaybackState.STATE_PLAYING
        return mapOf(
            "title" to title,
            "artist" to artist,
            "isPlaying" to isPlaying,
        )
    }

    private fun applyStandbyWindowFlags() {
        requestedOrientation = ActivityInfo.SCREEN_ORIENTATION_SENSOR_LANDSCAPE
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
        }
    }
}

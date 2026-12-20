package com.dockwaala.dock_waala

import android.app.ActivityManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ActivityInfo
import android.media.MediaMetadata
import android.media.session.MediaController
import android.media.session.MediaSessionManager
import android.media.session.PlaybackState
import android.net.TrafficStats
import android.os.BatteryManager
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.os.StatFs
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
    private val statsChannelName = "com.dockwaala/stats"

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

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, statsChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getDeviceStats" -> result.success(collectDeviceStats())
                    else -> result.notImplemented()
                }
            }
    }

    private fun collectDeviceStats(): Map<String, Any> {
        val rxBytes = TrafficStats.getTotalRxBytes().let { if (it < 0) 0L else it }
        val txBytes = TrafficStats.getTotalTxBytes().let { if (it < 0) 0L else it }

        val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val memInfo = ActivityManager.MemoryInfo()
        am.getMemoryInfo(memInfo)
        val ramTotal = memInfo.totalMem
        val ramUsed = (ramTotal - memInfo.availMem).coerceAtLeast(0L)

        val statFs = StatFs(Environment.getDataDirectory().path)
        val storageTotal = statFs.totalBytes
        val storageAvail = statFs.availableBytes
        val storageUsed = (storageTotal - storageAvail).coerceAtLeast(0L)

        val batteryIntent = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val level = batteryIntent?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
        val scale = batteryIntent?.getIntExtra(BatteryManager.EXTRA_SCALE, 100) ?: 100
        val batteryPct = if (level >= 0 && scale > 0) (level * 100) / scale else 0
        val tempTenths = batteryIntent?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, 0) ?: 0
        val voltageMv = batteryIntent?.getIntExtra(BatteryManager.EXTRA_VOLTAGE, 0) ?: 0
        val status = batteryIntent?.getIntExtra(BatteryManager.EXTRA_STATUS, -1) ?: -1
        val isCharging = status == BatteryManager.BATTERY_STATUS_CHARGING ||
            status == BatteryManager.BATTERY_STATUS_FULL

        val deviceName = "${Build.MANUFACTURER} ${Build.MODEL}".trim()
        return mapOf(
            "rxBytes" to rxBytes,
            "txBytes" to txBytes,
            "ramUsedBytes" to ramUsed,
            "ramTotalBytes" to ramTotal,
            "storageUsedBytes" to storageUsed,
            "storageTotalBytes" to storageTotal,
            "batteryLevel" to batteryPct,
            "batteryTempC" to (tempTenths / 10.0),
            "batteryVoltageMv" to voltageMv,
            "isCharging" to isCharging,
            "deviceModel" to deviceName,
            "androidVersion" to Build.VERSION.RELEASE,
        )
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

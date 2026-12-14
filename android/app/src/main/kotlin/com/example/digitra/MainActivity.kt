package com.example.digitra

import android.app.AppOpsManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.os.Process
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.example.digitra/usage"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "checkUsagePermission" -> result.success(hasUsageAccess())
                    "openUsageSettings" -> {
                        startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                        result.success(true)
                    }
                    "getInstalledApps" -> result.success(getInstalledApps())
                    "getUsageEvents" -> {
                        val start = call.argument<Number>("startMillis")?.toLong()
                        val end = call.argument<Number>("endMillis")?.toLong()
                        if (start == null || end == null) {
                            result.error("invalid_args", "startMillis and endMillis are required", null)
                        } else {
                            result.success(getUsageEvents(start, end))
                        }
                    }
                    "getUsageStats" -> {
                        val start = call.argument<Number>("startMillis")?.toLong()
                        val end = call.argument<Number>("endMillis")?.toLong()
                        if (start == null || end == null) {
                            result.error("invalid_args", "startMillis and endMillis are required", null)
                        } else {
                            result.success(getUsageStats(start, end))
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun hasUsageAccess(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = appOps.checkOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            Process.myUid(),
            packageName,
        )
        return mode == AppOpsManager.MODE_ALLOWED
    }

    @Suppress("DEPRECATION")
    private fun getInstalledApps(): List<Map<String, Any>> {
        val pm = packageManager
        return pm.getInstalledApplications(0).map { info ->
            mapOf(
                "packageName" to info.packageName,
                "appName" to pm.getApplicationLabel(info).toString(),
                "isSystemApp" to ((info.flags and ApplicationInfo.FLAG_SYSTEM) != 0),
            )
        }
    }

    private fun getUsageEvents(startMillis: Long, endMillis: Long): List<Map<String, Any>> {
        val usm = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val events = usm.queryEvents(startMillis, endMillis)
        val result = mutableListOf<Map<String, Any>>()
        val event = UsageEvents.Event()

        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            val type = when (event.eventType) {
                UsageEvents.Event.ACTIVITY_RESUMED -> "foreground"
                UsageEvents.Event.ACTIVITY_PAUSED -> "background"
                UsageEvents.Event.SCREEN_NON_INTERACTIVE -> "screenOff"
                UsageEvents.Event.SCREEN_INTERACTIVE -> "screenOn"
                UsageEvents.Event.KEYGUARD_SHOWN -> "screenOff"
                UsageEvents.Event.DEVICE_SHUTDOWN -> "shutdown"
                else -> null
            } ?: continue

            result.add(
                mapOf(
                    "packageName" to (event.packageName ?: ""),
                    "type" to type,
                    "timestampMillis" to event.timeStamp,
                ),
            )
        }
        return result
    }

    private fun getUsageStats(startMillis: Long, endMillis: Long): List<Map<String, Any>> {
        val usm = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        val stats = usm.queryUsageStats(UsageStatsManager.INTERVAL_BEST, startMillis, endMillis)
            ?: return emptyList()

        return stats
            .filter { it.totalTimeInForeground > 0 }
            .map { stat ->
                mapOf(
                    "packageName" to stat.packageName,
                    "totalTimeInForegroundMillis" to stat.totalTimeInForeground,
                    "firstTimeStampMillis" to stat.firstTimeStamp,
                    "lastTimeStampMillis" to stat.lastTimeStamp,
                    "lastTimeUsedMillis" to stat.lastTimeUsed,
                )
            }
    }
}

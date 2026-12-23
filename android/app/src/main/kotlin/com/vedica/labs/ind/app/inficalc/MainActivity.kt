package com.vedica.labs.ind.app.inficalc

import android.app.ActivityManager
import android.content.Context
import android.os.Build
import android.os.PowerManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "inficalc/device_profile",
        ).setMethodCallHandler { call, result ->
            if (call.method != "getDeviceProfile") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            try {
                val activityManager =
                    getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                val powerManager =
                    getSystemService(Context.POWER_SERVICE) as PowerManager
                val memoryInfo = ActivityManager.MemoryInfo()
                activityManager.getMemoryInfo(memoryInfo)
                val totalMemMb = (memoryInfo.totalMem / (1024L * 1024L)).toInt()
                result.success(
                    mapOf(
                        "isLowRamDevice" to activityManager.isLowRamDevice,
                        "memoryClassMb" to activityManager.memoryClass,
                        "totalMemMb" to totalMemMb,
                        "availableProcessors" to Runtime.getRuntime().availableProcessors(),
                        "isPowerSaveMode" to powerManager.isPowerSaveMode,
                        "sdkInt" to Build.VERSION.SDK_INT,
                        "glEsVersion" to activityManager.deviceConfigurationInfo.glEsVersion,
                    ),
                )
            } catch (error: Exception) {
                result.error("PROFILE_ERROR", error.message, null)
            }
        }
    }
}

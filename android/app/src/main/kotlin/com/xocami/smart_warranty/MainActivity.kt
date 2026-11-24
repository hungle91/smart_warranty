package com.xocami.smart_warranty

import android.content.Intent
import android.os.StatFs
import android.system.Os
import android.provider.Settings
import android.system.OsConstants
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.xocami.smart_warranty/storage")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "freeBytes" -> try {
                        result.success(StatFs(call.arguments as String).availableBytes)
                    } catch (e: Exception) {
                        result.error("statfs", e.message, null)
                    }
                    "syncDirectory" -> try {
                        val fd = Os.open(call.arguments as String, OsConstants.O_RDONLY, 0)
                        try {
                            Os.fsync(fd)
                        } finally {
                            Os.close(fd)
                        }
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("fsync", e.message, null)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.xocami.smart_warranty/window")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setSecure" -> {
                        if (call.arguments as Boolean) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(null)
                    }
                    "openSecuritySettings" -> try {
                        startActivity(Intent(Settings.ACTION_SECURITY_SETTINGS))
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("settings", e.message, null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}

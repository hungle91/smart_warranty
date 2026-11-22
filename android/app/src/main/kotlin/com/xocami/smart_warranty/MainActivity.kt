package com.xocami.smart_warranty

import android.os.StatFs
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.xocami.smart_warranty/storage")
            .setMethodCallHandler { call, result ->
                if (call.method == "freeBytes") {
                    try {
                        result.success(StatFs(call.arguments as String).availableBytes)
                    } catch (e: Exception) {
                        result.error("statfs", e.message, null)
                    }
                } else {
                    result.notImplemented()
                }
            }
    }
}

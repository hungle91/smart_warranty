package com.xocami.smart_warranty

import android.content.Intent
import android.net.Uri
import android.os.StatFs
import android.system.Os
import android.provider.Settings
import android.system.OsConstants
import android.view.WindowManager
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec

class MainActivity : FlutterFragmentActivity() {
    private var pendingSave: Pair<MethodChannel.Result, String>? = null

    // Plugins save with apply(), which reaches the disk later: exiting first
    // would drop a key that a key reset has just stored.
    private fun flushSharedPreferences() {
        File(applicationInfo.dataDir, "shared_prefs").listFiles()
            ?.filter { it.name.endsWith(".xml") }
            ?.forEach { getSharedPreferences(it.name.removeSuffix(".xml"), MODE_PRIVATE).edit().commit() }
    }

    private val createDocument =
        registerForActivityResult(ActivityResultContracts.CreateDocument()) { uri: Uri? ->
            val pending = pendingSave
            pendingSave = null
            if (pending == null) return@registerForActivityResult
            val (result, source) = pending
            if (uri == null) {
                result.success(null)
                return@registerForActivityResult
            }
            Thread {
                try {
                    val out = contentResolver.openOutputStream(uri, "w")
                        ?: throw IllegalStateException("cannot open $uri")
                    out.use { sink -> File(source).inputStream().use { it.copyTo(sink, 64 * 1024) } }
                    runOnUiThread { result.success(uri.toString()) }
                } catch (e: Exception) {
                    runOnUiThread { result.error("save", e.message, null) }
                }
            }.start()
        }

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
                    "saveToDocument" -> {
                        val args = call.arguments as Map<*, *>
                        if (pendingSave != null) {
                            result.error("busy", "a save is already in progress", null)
                        } else {
                            pendingSave = Pair(result, args["source"] as String)
                            createDocument.launch(args["fileName"] as String)
                        }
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
                    "restartApp" -> {
                        val launch = packageManager.getLaunchIntentForPackage(packageName)
                        if (launch == null) {
                            result.error("restart", "no launch intent", null)
                        } else {
                            flushSharedPreferences()
                            startActivity(Intent.makeRestartActivityTask(launch.component))
                            finishAffinity()
                            Runtime.getRuntime().exit(0)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.xocami.smart_warranty/crypto")
            .setMethodCallHandler { call, result ->
                if (call.method != "pbkdf2Sha256") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val args = call.arguments as Map<*, *>
                val password = (args["password"] as String).toCharArray()
                val salt = args["salt"] as ByteArray
                val iterations = args["iterations"] as Int
                // Off the main thread: 600k rounds would freeze the merged UI thread.
                kdf.execute {
                    val spec = PBEKeySpec(password, salt, iterations, 256)
                    try {
                        val key = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256")
                            .generateSecret(spec).encoded
                        runOnUiThread { result.success(key) }
                    } catch (e: Exception) {
                        runOnUiThread { result.error("pbkdf2", e.message, null) }
                    } finally {
                        spec.clearPassword()
                        password.fill('\u0000')
                    }
                }
            }
    }

    // One worker for the process: an Activity recreated on rotation would
    // otherwise leave its own thread behind.
    private companion object {
        val kdf = Executors.newSingleThreadExecutor()
    }
}

package com.xocami.smart_warranty

import android.app.Activity
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.ImageDecoder
import android.graphics.PixelFormat
import android.graphics.PorterDuff
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.OpenableColumns
import android.view.Gravity
import android.widget.FrameLayout
import android.widget.ProgressBar
import androidx.annotation.RequiresApi
import java.io.File
import java.io.InputStream
import java.util.UUID
import kotlin.math.max

/**
 * Receives files shared from other apps, copies them to `cache/shared_in` and
 * brings [MainActivity] to the front, where Dart reads that folder.
 *
 * The share sheet starts its target in a new task every time, so a filter on
 * [MainActivity] would start a second Flutter engine and database connection.
 *
 * Folder layout (read by `SharedDrop` in Dart): one folder per share, named
 * `<millis>_<files left out>_<uuid>`, holding `<index>_<display name>`. A folder
 * whose name starts with a dot is not ready.
 */
class ShareActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val uris = sharedUris()
        if (uris.isEmpty()) {
            openApp()
            return
        }
        setContentView(FrameLayout(this).apply {
            addView(ProgressBar(context), FrameLayout.LayoutParams(-2, -2, Gravity.CENTER))
        })
        // The read permission on the URIs lasts only while this activity does.
        Thread {
            receive(uris)
            runOnUiThread { if (!isFinishing) openApp() }
        }.start()
    }

    /** The launcher's own intent finds the running task and leaves its screens alone. */
    private fun openApp() {
        packageManager.getLaunchIntentForPackage(packageName)?.let(::startActivity)
        finish()
    }

    /** A `file://` URI could point into this app's private folder, so only `content://` counts. */
    private fun sharedUris(): List<Uri> {
        @Suppress("DEPRECATION")
        val found: List<Uri?> = try {
            when (intent.action) {
                Intent.ACTION_SEND -> listOf(intent.getParcelableExtra(Intent.EXTRA_STREAM))
                Intent.ACTION_SEND_MULTIPLE ->
                    intent.getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM).orEmpty()
                else -> emptyList()
            }
        } catch (e: RuntimeException) {
            emptyList() // Extras another app filled with something else.
        }
        return found.filterNotNull().filter { it.scheme == "content" }
    }

    private fun receive(uris: List<Uri>) {
        val root = File(cacheDir, "shared_in")
        val name = "${System.currentTimeMillis()}_${max(0, uris.size - MAX_FILES)}_${UUID.randomUUID()}"
        val part = File(root, ".$name")
        try {
            part.mkdirs()
            uris.take(MAX_FILES).forEachIndexed { index, uri ->
                if (isFinishing) return
                copy(uri, part, index)
            }
            if (!isFinishing) part.renameTo(File(root, name))
        } finally {
            part.deleteRecursively()
        }
    }

    /** A file that cannot be read stays empty; Dart reports it as left out. */
    private fun copy(uri: Uri, dir: File, index: Int) {
        val prefix = "%02d_".format(java.util.Locale.ROOT, index)
        var name = "file"
        try {
            name = displayName(uri)
            val image = contentResolver.getType(uri)?.startsWith("image/") == true
            // shortcut: Android 8 keeps the original image, so HEIC is refused there and
            // photos over 50 MP too; decode with BitmapFactory if that is ever reported.
            if (image && Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                val jpeg = File(dir, prefix + name.substringBeforeLast('.') + ".jpg")
                if (writeJpeg(uri, jpeg)) return
                jpeg.delete()
            }
            contentResolver.openInputStream(uri)?.use { copyCapped(it, File(dir, prefix + name)) }
                ?: File(dir, prefix + name).createNewFile()
        } catch (e: Exception) {
            File(dir, prefix + name).writeBytes(ByteArray(0))
        }
    }

    private fun displayName(uri: Uri): String {
        val shown = contentResolver
            .query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
        // The end is kept for the extension; 80 characters fit the 255 byte limit in any script.
        return shown.orEmpty().replace(Regex("[/\\\\\\p{Cntrl}]"), "_").trim().takeLast(80)
            .ifEmpty { "file" }
    }

    /** Scales while decoding, as the in-app photo picker does, so a huge photo never reaches Dart. */
    @RequiresApi(Build.VERSION_CODES.P)
    private fun writeJpeg(uri: Uri, target: File): Boolean = try {
        val source = ImageDecoder.createSource(contentResolver, uri)
        val bitmap = ImageDecoder.decodeBitmap(source) { decoder, info, _ ->
            decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
            val longest = max(info.size.width, info.size.height)
            if (longest > MAX_EDGE) {
                decoder.setTargetSize(
                    max(1, (info.size.width.toLong() * MAX_EDGE / longest).toInt()),
                    max(1, (info.size.height.toLong() * MAX_EDGE / longest).toInt()),
                )
            }
            // JPEG has no transparency and would turn it black.
            decoder.setPostProcessor { canvas ->
                canvas.drawColor(Color.WHITE, PorterDuff.Mode.DST_OVER)
                PixelFormat.OPAQUE
            }
        }
        target.outputStream().use { bitmap.compress(Bitmap.CompressFormat.JPEG, 90, it) }
    } catch (e: Exception) {
        false
    } catch (e: OutOfMemoryError) {
        false
    }

    /** Stops one byte past the limit: enough for Dart to refuse the file as too large. */
    private fun copyCapped(source: InputStream, target: File) {
        val buffer = ByteArray(64 * 1024)
        var left = MAX_BYTES + 1
        target.outputStream().use { sink ->
            while (left > 0) {
                val read = source.read(buffer, 0, minOf(buffer.size, left))
                if (read < 0) break
                sink.write(buffer, 0, read)
                left -= read
            }
        }
    }

    private companion object {
        const val MAX_FILES = 10
        const val MAX_EDGE = 4000
        const val MAX_BYTES = 25 * 1024 * 1024
    }
}

package com.xocami.backup_folder

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.database.Cursor
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.os.RemoteException
import android.provider.DocumentsContract
import android.provider.DocumentsContract.Document
import android.system.ErrnoException
import android.system.OsConstants
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException
import java.util.concurrent.Executors

/**
 * A folder the user picked once, written to later with nobody present. It is a plugin and not a
 * channel of MainActivity, because the engine of a background job only gets registered plugins.
 * Contract: lib/features/backup/domain/backup_folder.dart.
 *
 * The folder is served by another process, and Android freezes that process while nobody uses
 * it. A call from a background job does not thaw it: the call fails, the system ends the frozen
 * process, and the next call starts a new one. So every operation first asks the folder for its
 * name until it answers ([wake]), and a call that changes the folder is made again when it got
 * no answer ([ask]).
 */
class BackupFolderPlugin :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    PluginRegistry.ActivityResultListener {
    private lateinit var context: Context
    private lateinit var channel: MethodChannel
    private var activityBinding: ActivityPluginBinding? = null
    private var pendingPick: MethodChannel.Result? = null
    private val main = Handler(Looper.getMainLooper())
    private val resolver get() = context.contentResolver

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, CHANNEL)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityBinding = binding
        binding.addActivityResultListener(this)
    }

    override fun onDetachedFromActivity() {
        activityBinding?.removeActivityResultListener(this)
        activityBinding = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pick" -> pick(result)
            "describe" -> io(result) { describe(tree(call)) }
            "copyIn" -> io(result) {
                val tree = tree(call)
                inFolder(tree) { copyIn(tree, File(arg(call, "source")), arg(call, "name")) }
            }
            "list" -> io(result) {
                val tree = tree(call)
                inFolder(tree) { list(tree) }
            }
            "delete" -> io(result) {
                val tree = tree(call)
                inFolder(tree) { delete(tree, arg(call, "name")) }
            }
            "release" -> io(result) { release(tree(call)) }
            else -> result.notImplemented()
        }
    }

    private fun arg(call: MethodCall, name: String): String =
        call.argument<String>(name) ?: throw IllegalArgumentException("$name is missing")

    private fun tree(call: MethodCall): Uri = Uri.parse(arg(call, "token"))

    private fun pick(result: MethodChannel.Result) {
        val activity = activityBinding?.activity
        if (activity == null) {
            result.error("no_activity", "there is no screen to show the picker on", null)
            return
        }
        if (pendingPick != null) {
            result.error("busy", "a folder is already being picked", null)
            return
        }
        pendingPick = result
        try {
            activity.startActivityForResult(Intent(Intent.ACTION_OPEN_DOCUMENT_TREE), PICK_REQUEST)
        } catch (e: ActivityNotFoundException) {
            pendingPick = null
            result.error("failed", e.message, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != PICK_REQUEST) return false
        val result = pendingPick ?: return true
        pendingPick = null
        val tree = data?.data
        if (resultCode != Activity.RESULT_OK || tree == null) {
            result.success(null)
            return true
        }
        io(result) {
            resolver.takePersistableUriPermission(tree, ACCESS)
            describe(tree)
        }
        return true
    }

    private fun describe(tree: Uri): Map<String, Any?> {
        val held = resolver.persistedUriPermissions.any {
            it.uri == tree && it.isReadPermission && it.isWritePermission
        }
        if (!held) throw SecurityException("access to the folder was taken away")
        return mapOf(
            "token" to tree.toString(),
            "name" to wake(tree),
            "place" to placeOf(tree),
            "provider" to tree.authority,
        )
    }

    private fun placeOf(tree: Uri): String = when (tree.authority) {
        DOWNLOADS -> "device"
        EXTERNAL_STORAGE ->
            if (DocumentsContract.getTreeDocumentId(tree).startsWith("primary:")) "device" else "removable"
        else -> "app"
    }

    /** The folder's name, once what serves the folder answers. Says so when the folder is gone. */
    private fun wake(tree: Uri): String {
        var unanswered: RemoteException? = null
        repeat(ATTEMPTS) {
            val client = resolver.acquireUnstableContentProviderClient(tree.authority ?: "")
                ?: throw IOException("nothing serves the folder any more")
            try {
                // Through a client, not the resolver: the resolver answers null both for a folder
                // that is gone and for a provider that did not answer.
                val rows = client.query(folder(tree), arrayOf(Document.COLUMN_DISPLAY_NAME), null, null, null)
                    ?: throw FileNotFoundException("the folder is gone")
                return rows.use {
                    if (!it.moveToFirst()) throw FileNotFoundException("the folder is gone")
                    it.text(Document.COLUMN_DISPLAY_NAME) ?: ""
                }
            } catch (e: RemoteException) {
                unanswered = e
            } finally {
                client.close()
            }
            Thread.sleep(PAUSE_MS)
        }
        throw IOException("the folder does not answer", unanswered)
    }

    /** A call that changes the folder, made again while what serves the folder gives no answer. */
    private fun <T> ask(tree: Uri, call: () -> T?): T {
        var unanswered: Exception? = null
        repeat(ATTEMPTS) {
            try {
                call()?.let { return it }
            } catch (e: NullPointerException) {
                // DocumentsContract reads the answer without checking that there is one.
                unanswered = e
            }
            wake(tree)
        }
        throw IOException("the folder does not answer", unanswered)
    }

    /** Only a folder that is gone is reported as gone: a file missing in it is a failed call. */
    private fun <T> inFolder(tree: Uri, work: () -> T): T =
        try {
            wake(tree)
            work()
        } catch (e: FileNotFoundException) {
            wake(tree)
            throw IOException(e.message, e)
        }

    private fun copyIn(tree: Uri, source: File, name: String): Map<String, Any?> {
        val parent = folder(tree)
        var doc = ask(tree) { create(parent, "$name.part") }
        try {
            val flags = first(doc, Document.COLUMN_FLAGS) { it.number(Document.COLUMN_FLAGS) }
            if ((flags ?: 0L).toInt() and Document.FLAG_SUPPORTS_RENAME == 0) {
                // No rename here: written under its final name, and removed below if that fails.
                remove(doc)
                doc = ask(tree) { create(parent, name) }
                write(tree, source, doc)
            } else {
                write(tree, source, doc)
                val part = doc
                // The copy can take minutes, long enough for the provider to be frozen again.
                doc = ask(tree) { DocumentsContract.renameDocument(resolver, part, name) }
            }
            return first(doc, *FILE_COLUMNS) { fileRow(it, name) }
                ?: throw IOException("cannot read back $name")
        } catch (e: Exception) {
            remove(doc)
            throw e
        }
    }

    private fun create(parent: Uri, name: String): Uri? =
        DocumentsContract.createDocument(resolver, parent, MIME, name)

    private fun write(tree: Uri, source: File, doc: Uri) {
        val out = try {
            resolver.openOutputStream(doc, "w")
        } catch (e: FileNotFoundException) {
            wake(tree)
            resolver.openOutputStream(doc, "w")
        } ?: throw IOException("cannot open $doc")
        out.use { sink -> source.inputStream().use { it.copyTo(sink, 64 * 1024) } }
    }

    private fun remove(doc: Uri) {
        try {
            DocumentsContract.deleteDocument(resolver, doc)
        } catch (_: Exception) {
            // Already gone, or the folder is: the caller reports its own failure.
        }
    }

    private fun list(tree: Uri): List<Map<String, Any?>> {
        val files = mutableListOf<Map<String, Any?>>()
        children(tree) { row ->
            val name = row.text(Document.COLUMN_DISPLAY_NAME)
            if (name != null && row.text(Document.COLUMN_MIME_TYPE) != Document.MIME_TYPE_DIR) {
                files.add(fileRow(row, name))
            }
        }
        return files
    }

    private fun delete(tree: Uri, name: String): Boolean {
        val id = childIds(tree)[name] ?: return false
        val doc = DocumentsContract.buildDocumentUriUsingTree(tree, id)
        repeat(ATTEMPTS) {
            // deleteDocument reports success also when nothing answered, so the folder is read again.
            remove(doc)
            wake(tree)
            if (id !in childIds(tree).values) return true
        }
        throw IOException("cannot remove $name")
    }

    private fun childIds(tree: Uri): Map<String, String> {
        val ids = mutableMapOf<String, String>()
        children(tree) { row ->
            val name = row.text(Document.COLUMN_DISPLAY_NAME)
            val id = row.text(Document.COLUMN_DOCUMENT_ID)
            if (name != null && id != null) ids.putIfAbsent(name, id)
        }
        return ids
    }

    private fun release(tree: Uri): Any? {
        try {
            resolver.releasePersistableUriPermission(tree, ACCESS)
        } catch (_: SecurityException) {
            // Was not held any more.
        }
        return null
    }

    private fun folder(tree: Uri): Uri =
        DocumentsContract.buildDocumentUriUsingTree(tree, DocumentsContract.getTreeDocumentId(tree))

    private fun children(tree: Uri, each: (Cursor) -> Unit) {
        val uri = DocumentsContract.buildChildDocumentsUriUsingTree(
            tree,
            DocumentsContract.getTreeDocumentId(tree),
        )
        val columns = arrayOf(*FILE_COLUMNS, Document.COLUMN_MIME_TYPE, Document.COLUMN_DOCUMENT_ID)
        val cursor = resolver.query(uri, columns, null, null, null)
            ?: throw IOException("the folder cannot be read")
        cursor.use { while (it.moveToNext()) each(it) }
    }

    private fun <T> first(doc: Uri, vararg columns: String, read: (Cursor) -> T): T? =
        resolver.query(doc, columns, null, null, null)?.use { if (it.moveToFirst()) read(it) else null }

    private fun fileRow(row: Cursor, name: String): Map<String, Any?> = mapOf(
        "name" to (row.text(Document.COLUMN_DISPLAY_NAME) ?: name),
        "bytes" to row.number(Document.COLUMN_SIZE),
        "modified" to row.number(Document.COLUMN_LAST_MODIFIED),
    )

    // By name: some providers answer their own columns, whatever order was asked for.
    private fun Cursor.text(column: String): String? {
        val index = getColumnIndex(column)
        return if (index < 0 || isNull(index)) null else getString(index)
    }

    private fun Cursor.number(column: String): Long? {
        val index = getColumnIndex(column)
        return if (index < 0 || isNull(index)) null else getLong(index)
    }

    private fun io(result: MethodChannel.Result, work: () -> Any?) {
        worker.execute {
            try {
                val value = work()
                main.post { result.success(value) }
            } catch (e: Exception) {
                main.post { result.error(codeOf(e), e.message, null) }
            }
        }
    }

    private fun codeOf(e: Exception): String = when {
        e is SecurityException -> "no_access"
        e is FileNotFoundException -> "not_found"
        e is IOException && isOutOfSpace(e) -> "no_space"
        else -> "failed"
    }

    private fun isOutOfSpace(e: IOException): Boolean =
        (e.cause as? ErrnoException)?.errno == OsConstants.ENOSPC || e.message?.contains("ENOSPC") == true

    private companion object {
        const val CHANNEL = "com.xocami.smart_warranty/backup_folder"
        const val PICK_REQUEST = 28301
        const val MIME = "application/octet-stream"
        const val EXTERNAL_STORAGE = "com.android.externalstorage.documents"
        const val DOWNLOADS = "com.android.providers.downloads.documents"
        const val ACCESS = Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
        const val ATTEMPTS = 3
        const val PAUSE_MS = 300L
        val FILE_COLUMNS = arrayOf(
            Document.COLUMN_DISPLAY_NAME,
            Document.COLUMN_SIZE,
            Document.COLUMN_LAST_MODIFIED,
        )

        // One worker for the process: the app's engine and a background job's engine share it,
        // so two writes to the folder never overlap.
        val worker = Executors.newSingleThreadExecutor()
    }
}

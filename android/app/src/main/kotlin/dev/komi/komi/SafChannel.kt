package dev.komi.komi

import android.content.Context
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * Canal `dev.komi/saf`: lê uma pasta escolhida no seletor do Android (inclui o
 * Google Drive e outros provedores) sem nenhuma permissão extra: o acesso vale
 * só para a pasta que a pessoa escolheu. Somente leitura.
 *
 * - `list(tree)` → `[{name, uri, size}]` dos CBZ/CBR/ZIP/RAR da pasta e subpastas
 * - `copy(uri, dest)` → copia um documento para um arquivo do app; devolve os bytes
 */
class SafChannel(private val context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "dev.komi/saf")
    private val executor = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        executor.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        executor.execute {
            try {
                val value: Any = when (call.method) {
                    "list" -> list(Uri.parse(call.argument<String>("tree")!!))
                    "copy" -> copy(
                        Uri.parse(call.argument<String>("uri")!!),
                        File(call.argument<String>("dest")!!),
                    )
                    else -> {
                        main.post { result.notImplemented() }
                        return@execute
                    }
                }
                main.post { result.success(value) }
            } catch (e: Exception) {
                main.post { result.error("SAF_FAILED", e.message, null) }
            }
        }
    }

    private fun list(tree: Uri): List<Map<String, Any?>> {
        val out = mutableListOf<Map<String, Any?>>()
        walk(tree, DocumentsContract.getTreeDocumentId(tree), 0, out)
        return out
    }

    private fun walk(tree: Uri, docId: String, depth: Int, out: MutableList<Map<String, Any?>>) {
        if (depth > 6 || out.size >= MAX_FILES) return
        val children = DocumentsContract.buildChildDocumentsUriUsingTree(tree, docId)
        val cols = arrayOf(
            DocumentsContract.Document.COLUMN_DOCUMENT_ID,
            DocumentsContract.Document.COLUMN_DISPLAY_NAME,
            DocumentsContract.Document.COLUMN_MIME_TYPE,
            DocumentsContract.Document.COLUMN_SIZE,
        )
        context.contentResolver.query(children, cols, null, null, null)?.use { c ->
            while (c.moveToNext() && out.size < MAX_FILES) {
                val id = c.getString(0)
                val name = c.getString(1) ?: continue
                val mime = c.getString(2)
                if (mime == DocumentsContract.Document.MIME_TYPE_DIR) {
                    walk(tree, id, depth + 1, out)
                } else if (EXTENSIONS.any { name.lowercase().endsWith(it) }) {
                    out.add(
                        mapOf(
                            "name" to name,
                            "uri" to DocumentsContract.buildDocumentUriUsingTree(tree, id).toString(),
                            "size" to (if (c.isNull(3)) null else c.getLong(3)),
                        ),
                    )
                }
            }
        }
    }

    private fun copy(uri: Uri, dest: File): Long {
        dest.parentFile?.mkdirs()
        val tmp = File(dest.path + ".part")
        val n = context.contentResolver.openInputStream(uri)!!.use { input ->
            tmp.outputStream().use { input.copyTo(it) }
        }
        if (!tmp.renameTo(dest)) throw IllegalStateException("Não foi possível gravar o arquivo")
        return n
    }

    private companion object {
        val EXTENSIONS = listOf(".cbz", ".cbr", ".zip", ".rar")
        const val MAX_FILES = 2000
    }
}

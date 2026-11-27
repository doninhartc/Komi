package dev.komi.komi

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import net.sf.sevenzipjbinding.ExtractAskMode
import net.sf.sevenzipjbinding.ExtractOperationResult
import net.sf.sevenzipjbinding.IArchiveExtractCallback
import net.sf.sevenzipjbinding.IInArchive
import net.sf.sevenzipjbinding.ISequentialOutStream
import net.sf.sevenzipjbinding.PropID
import net.sf.sevenzipjbinding.SevenZip
import net.sf.sevenzipjbinding.impl.RandomAccessFileInStream
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileOutputStream
import java.io.RandomAccessFile
import java.util.concurrent.Executors

/**
 * Canal `dev.komi/archive`: leitura de arquivos RAR (CBR) via 7-Zip-JBinding.
 *
 * O 7-Zip detecta o formato pelo conteúdo, então também abre CBR que na
 * verdade são ZIP (e vice-versa). Nunca escreve no arquivo de origem.
 *
 * Métodos:
 * - `list(path)` → `[{name, size, dir}]`
 * - `read(path, entry)` → bytes da entrada (ou erro `NOT_FOUND`)
 * - `extractAll(path, destDir)` → caminhos relativos extraídos em `destDir`
 */
class RarChannel(messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
    private val channel = MethodChannel(messenger, "dev.komi/archive")
    private val executor = Executors.newFixedThreadPool(2)
    private val main = Handler(Looper.getMainLooper())

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        executor.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val path = call.argument<String>("path")
        if (path == null) {
            result.error("BAD_ARGS", "path ausente", null)
            return
        }
        executor.execute {
            try {
                val value: Any = when (call.method) {
                    "list" -> withArchive(path) { list(it) }
                    "read" -> withArchive(path) {
                        read(it, call.argument<String>("entry")!!)
                    }
                    "extractAll" -> withArchive(path) {
                        extractAll(it, File(call.argument<String>("destDir")!!))
                    }
                    else -> {
                        main.post { result.notImplemented() }
                        return@execute
                    }
                }
                main.post { result.success(value) }
            } catch (e: EntryNotFound) {
                main.post { result.error("NOT_FOUND", e.message, null) }
            } catch (e: Throwable) {
                main.post { result.error("ARCHIVE_ERROR", e.message ?: e.toString(), null) }
            }
        }
    }

    private class EntryNotFound(name: String) : Exception("Entrada não encontrada: $name")

    private inline fun <T> withArchive(path: String, block: (IInArchive) -> T): T {
        RandomAccessFile(path, "r").use { raf ->
            val archive = SevenZip.openInArchive(null, RandomAccessFileInStream(raf))
            try {
                return block(archive)
            } finally {
                archive.close()
            }
        }
    }

    private fun entryName(a: IInArchive, i: Int): String =
        (a.getProperty(i, PropID.PATH) as? String ?: "").replace('\\', '/')

    private fun isDir(a: IInArchive, i: Int): Boolean =
        a.getProperty(i, PropID.IS_FOLDER) as? Boolean ?: false

    private fun list(a: IInArchive): List<Map<String, Any>> =
        (0 until a.numberOfItems).map { i ->
            mapOf(
                "name" to entryName(a, i),
                "size" to ((a.getProperty(i, PropID.SIZE) as? Long) ?: 0L),
                "dir" to isDir(a, i),
            )
        }

    private fun read(a: IInArchive, entry: String): ByteArray {
        val index = (0 until a.numberOfItems).firstOrNull { entryName(a, it) == entry }
            ?: throw EntryNotFound(entry)
        val out = ByteArrayOutputStream()
        val res = a.extractSlow(index) { data ->
            out.write(data)
            data.size
        }
        if (res != ExtractOperationResult.OK) throw IllegalStateException("Falha ao extrair $entry: $res")
        return out.toByteArray()
    }

    /**
     * Extrai todos os arquivos em uma única passada — essencial para RAR
     * sólido, em que extrair entradas isoladas repete a descompressão.
     */
    private fun extractAll(a: IInArchive, destDir: File): List<String> {
        destDir.mkdirs()
        val root = destDir.canonicalFile
        val written = mutableListOf<String>()
        val indices = (0 until a.numberOfItems).filter { !isDir(a, it) }.toIntArray()

        a.extract(indices, false, object : IArchiveExtractCallback {
            private var current: FileOutputStream? = null
            private var currentName: String? = null

            override fun getStream(index: Int, mode: ExtractAskMode): ISequentialOutStream? {
                closeCurrent()
                if (mode != ExtractAskMode.EXTRACT) return null
                val name = entryName(a, index)
                val target = File(root, name).canonicalFile
                // Proteção contra "zip slip": nada fora de destDir.
                if (!target.path.startsWith(root.path + File.separator)) return null
                target.parentFile?.mkdirs()
                val stream = FileOutputStream(target)
                current = stream
                currentName = name
                return ISequentialOutStream { data ->
                    stream.write(data)
                    data.size
                }
            }

            override fun prepareOperation(mode: ExtractAskMode) {}

            override fun setOperationResult(result: ExtractOperationResult) {
                val name = currentName
                closeCurrent()
                if (result == ExtractOperationResult.OK && name != null) written.add(name)
            }

            override fun setTotal(total: Long) {}
            override fun setCompleted(complete: Long) {}

            private fun closeCurrent() {
                current?.close()
                current = null
                currentName = null
            }
        })
        return written
    }
}

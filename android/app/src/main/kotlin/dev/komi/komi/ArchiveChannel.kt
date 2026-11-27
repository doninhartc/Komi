package dev.komi.komi

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import me.zhanghai.android.libarchive.Archive
import me.zhanghai.android.libarchive.ArchiveEntry
import java.io.ByteArrayOutputStream
import java.io.File
import java.io.FileOutputStream
import java.io.OutputStream
import java.nio.ByteBuffer
import java.util.concurrent.Executors

/**
 * Canal `dev.komi/archive`: leitura de arquivos compactados via libarchive
 * (RAR4, RAR5, RAR sólido, ZIP, 7z). O formato é detectado pelo conteúdo.
 * Somente leitura: nunca escreve no arquivo de origem.
 *
 * Métodos:
 * - `list(path)` → `[{name, size}]` (apenas arquivos regulares)
 * - `read(path, entry)` → bytes da entrada (ou erro `NOT_FOUND`)
 * - `extractAll(path, destDir)` → caminhos relativos extraídos em `destDir`
 */
class ArchiveChannel(messenger: BinaryMessenger) : MethodChannel.MethodCallHandler {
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
                    "list" -> list(path)
                    "read" -> read(path, call.argument<String>("entry")!!)
                    "extractAll" -> extractAll(path, File(call.argument<String>("destDir")!!))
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

    /** Percorre as entradas em ordem; [visit] retorna `false` para parar. */
    private inline fun forEachEntry(path: String, visit: (archive: Long, entry: Long) -> Boolean) {
        val archive = Archive.readNew()
        try {
            Archive.readSupportFilterAll(archive)
            Archive.readSupportFormatAll(archive)
            Archive.readOpenFileName(archive, path.toByteArray(), BLOCK_SIZE)
            while (true) {
                val entry = Archive.readNextHeader(archive)
                if (entry == 0L) break
                if (!visit(archive, entry)) break
            }
        } finally {
            Archive.readFree(archive)
        }
    }

    private fun isFile(entry: Long) = ArchiveEntry.filetype(entry) == ArchiveEntry.AE_IFREG

    private fun nameOf(entry: Long): String {
        val name = ArchiveEntry.pathnameUtf8(entry)
            ?: ArchiveEntry.pathname(entry)?.let { String(it, Charsets.UTF_8) }
            ?: ""
        return name.replace('\\', '/')
    }

    /**
     * Copia os dados da entrada atual. Entradas vazias não são lidas: o
     * libarchive falha ao ler dados de entrada de 0 byte em RAR5 sólido
     * ("Unsupported block header size"), embora as entradas seguintes sejam
     * lidas normalmente.
     */
    private fun copyData(archive: Long, entry: Long, out: OutputStream) {
        if (ArchiveEntry.size(entry) == 0L) {
            Archive.readDataSkip(archive)
            return
        }
        val buffer = ByteBuffer.allocateDirect(BUFFER_SIZE)
        val chunk = ByteArray(BUFFER_SIZE)
        while (true) {
            buffer.clear()
            Archive.readData(archive, buffer)
            buffer.flip()
            val n = buffer.remaining()
            if (n == 0) break
            buffer.get(chunk, 0, n)
            out.write(chunk, 0, n)
        }
    }

    private fun list(path: String): List<Map<String, Any>> {
        val entries = mutableListOf<Map<String, Any>>()
        forEachEntry(path) { archive, entry ->
            if (isFile(entry)) {
                entries.add(mapOf("name" to nameOf(entry), "size" to ArchiveEntry.size(entry)))
            }
            Archive.readDataSkip(archive)
            true
        }
        return entries
    }

    private fun read(path: String, wanted: String): ByteArray {
        var bytes: ByteArray? = null
        forEachEntry(path) { archive, entry ->
            if (isFile(entry) && nameOf(entry) == wanted) {
                val out = ByteArrayOutputStream(ArchiveEntry.size(entry).coerceIn(0, Int.MAX_VALUE.toLong()).toInt())
                copyData(archive, entry, out)
                bytes = out.toByteArray()
                false
            } else {
                Archive.readDataSkip(archive)
                true
            }
        }
        return bytes ?: throw EntryNotFound(wanted)
    }

    /** Extrai tudo em uma passada (eficiente também para RAR sólido). */
    private fun extractAll(path: String, destDir: File): List<String> {
        destDir.mkdirs()
        val root = destDir.canonicalFile
        val written = mutableListOf<String>()
        forEachEntry(path) { archive, entry ->
            val name = nameOf(entry)
            val target = File(root, name).canonicalFile
            // Proteção contra "zip slip": nada é gravado fora de destDir.
            if (isFile(entry) && target.path.startsWith(root.path + File.separator)) {
                target.parentFile?.mkdirs()
                try {
                    FileOutputStream(target).use { copyData(archive, entry, it) }
                    written.add(name)
                } catch (e: Exception) {
                    // Uma entrada ilegível não impede as demais (RNF-002); o
                    // arquivo parcial é descartado.
                    target.delete()
                }
            } else {
                Archive.readDataSkip(archive)
            }
            true
        }
        return written
    }

    private companion object {
        const val BLOCK_SIZE = 64L * 1024
        const val BUFFER_SIZE = 64 * 1024
    }
}

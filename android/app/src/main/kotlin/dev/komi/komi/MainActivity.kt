package dev.komi.komi

import android.Manifest
import android.content.ContentValues
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.provider.Settings
import android.view.KeyEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private var archiveChannel: ArchiveChannel? = null
    private var safChannel: SafChannel? = null
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var volumeChannel: MethodChannel? = null

    /** Ligado pelo leitor (RF-012); fora dele o volume funciona normalmente. */
    private var interceptVolumeKeys = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        archiveChannel = ArchiveChannel(messenger)
        safChannel = SafChannel(this, messenger)

        // Teclas de volume no leitor (RF-012).
        volumeChannel = MethodChannel(messenger, "dev.komi/volume").also {
            it.setMethodCallHandler { call, result ->
                when (call.method) {
                    "setEnabled" -> {
                        interceptVolumeKeys = call.arguments as? Boolean ?: false
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }

        // Sistema e permissões de armazenamento (decisão D1).
        MethodChannel(messenger, "dev.komi/system").setMethodCallHandler { call, result ->
            when (call.method) {
                "sdkInt" -> result.success(Build.VERSION.SDK_INT)
                "hasStorageAccess" -> result.success(hasStorageAccess())
                "requestStorageAccess" -> requestStorageAccess(result)
                "saveImageToPictures" -> saveImageToPictures(
                    call.argument<String>("path")!!,
                    call.argument<String>("name")!!,
                    result,
                )
                else -> result.notImplemented()
            }
        }
    }

    private fun hasStorageAccess(): Boolean =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Environment.isExternalStorageManager()
        } else {
            checkSelfPermission(Manifest.permission.READ_EXTERNAL_STORAGE) ==
                PackageManager.PERMISSION_GRANTED
        }

    /**
     * Android 11+: abre a tela "Acesso a todos os arquivos" do Komi e responde
     * `null` imediatamente — o Dart verifica de novo quando o app volta ao
     * primeiro plano. Android ≤ 10: diálogo de permissão, responde `bool`.
     */
    private fun requestStorageAccess(result: MethodChannel.Result) {
        if (hasStorageAccess()) {
            result.success(true)
            return
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val intent = Intent(
                Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION,
                Uri.parse("package:$packageName"),
            )
            try {
                startActivity(intent)
            } catch (_: Exception) {
                startActivity(Intent(Settings.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION))
            }
            result.success(null)
        } else {
            pendingPermissionResult?.success(false)
            pendingPermissionResult = result
            requestPermissions(arrayOf(Manifest.permission.READ_EXTERNAL_STORAGE), REQ_STORAGE)
        }
    }

    /**
     * Exporta um recorte para Imagens/Komi pelo MediaStore (RF-029). Só no
     * Android 10+, que não exige permissão de escrita; antes disso responde
     * `false` e o app oferece apenas o compartilhamento.
     */
    private fun saveImageToPictures(path: String, name: String, result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            result.success(false)
            return
        }
        Thread {
            try {
                val values = ContentValues().apply {
                    put(MediaStore.Images.Media.DISPLAY_NAME, name)
                    put(MediaStore.Images.Media.MIME_TYPE, "image/png")
                    put(MediaStore.Images.Media.RELATIVE_PATH, Environment.DIRECTORY_PICTURES + "/Komi")
                    put(MediaStore.Images.Media.IS_PENDING, 1)
                }
                val uri = contentResolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values)
                    ?: throw IllegalStateException("MediaStore recusou o arquivo")
                contentResolver.openOutputStream(uri)!!.use { out ->
                    File(path).inputStream().use { it.copyTo(out) }
                }
                values.clear()
                values.put(MediaStore.Images.Media.IS_PENDING, 0)
                contentResolver.update(uri, values, null, null)
                runOnUiThread { result.success(true) }
            } catch (e: Exception) {
                runOnUiThread { result.error("SAVE_FAILED", e.message, null) }
            }
        }.start()
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_STORAGE) {
            pendingPermissionResult?.success(
                grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED,
            )
            pendingPermissionResult = null
        }
    }

    /**
     * Com o leitor ativo, volume para cima avança e para baixo volta. Só o
     * primeiro evento de cada pressionamento é enviado (sem repetição
     * automática); os demais, e a soltura, são consumidos para não alterar o
     * volume do aparelho.
     */
    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val isVolume = event.keyCode == KeyEvent.KEYCODE_VOLUME_UP ||
            event.keyCode == KeyEvent.KEYCODE_VOLUME_DOWN
        if (interceptVolumeKeys && isVolume) {
            if (event.action == KeyEvent.ACTION_DOWN && event.repeatCount == 0) {
                volumeChannel?.invokeMethod(
                    "key",
                    if (event.keyCode == KeyEvent.KEYCODE_VOLUME_UP) "up" else "down",
                )
            }
            return true
        }
        return super.dispatchKeyEvent(event)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        interceptVolumeKeys = false
        volumeChannel?.setMethodCallHandler(null)
        volumeChannel = null
        archiveChannel?.dispose()
        archiveChannel = null
        safChannel?.dispose()
        safChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private companion object {
        const val REQ_STORAGE = 4201
    }
}

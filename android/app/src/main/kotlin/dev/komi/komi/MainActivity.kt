package dev.komi.komi

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.Settings
import android.view.KeyEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var archiveChannel: ArchiveChannel? = null
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var volumeChannel: MethodChannel? = null

    /** Ligado pelo leitor (RF-012); fora dele o volume funciona normalmente. */
    private var interceptVolumeKeys = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        archiveChannel = ArchiveChannel(messenger)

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
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private companion object {
        const val REQ_STORAGE = 4201
    }
}

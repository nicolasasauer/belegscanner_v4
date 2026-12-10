package de.belegscanner.app

import android.content.ContentValues
import android.os.Environment
import android.provider.MediaStore
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * Einstieg der App. Zusätzlich der Kanal `de.belegscanner/ablage`: legt
 * Originale unverändert im offenen Ordner Pictures/Belegscanner ab
 * (MediaStore, ohne Speicherberechtigung ab Android 10).
 */
class MainActivity : FlutterActivity() {
    private val hintergrund = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "de.belegscanner/ablage")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "speichereOriginal" -> {
                        val pfad = call.argument<String>("pfad")
                        val name = call.argument<String>("name")
                        val mime = call.argument<String>("mime") ?: "image/jpeg"
                        if (pfad == null || name == null) {
                            result.error("argumente", "pfad und name fehlen", null)
                            return@setMethodCallHandler
                        }
                        hintergrund.execute {
                            try {
                                val uri = speichereOriginal(File(pfad), name, mime)
                                runOnUiThread { result.success(uri) }
                            } catch (e: Exception) {
                                runOnUiThread { result.error("ablage", e.message, null) }
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    /** Kopiert die Bytes 1:1 nach Pictures/Belegscanner und liefert die content-URI. */
    private fun speichereOriginal(datei: File, name: String, mime: String): String {
        val aufloeser = applicationContext.contentResolver
        val werte = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, name)
            put(MediaStore.MediaColumns.MIME_TYPE, mime)
            put(MediaStore.MediaColumns.RELATIVE_PATH, "${Environment.DIRECTORY_PICTURES}/Belegscanner")
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        val sammlung = MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        val uri = aufloeser.insert(sammlung, werte) ?: throw IllegalStateException("MediaStore: insert fehlgeschlagen")
        try {
            aufloeser.openOutputStream(uri, "w")!!.use { aus -> datei.inputStream().use { ein -> ein.copyTo(aus) } }
            aufloeser.update(uri, ContentValues().apply { put(MediaStore.MediaColumns.IS_PENDING, 0) }, null, null)
        } catch (e: Exception) {
            aufloeser.delete(uri, null, null)
            throw e
        }
        return uri.toString()
    }

    override fun onDestroy() {
        hintergrund.shutdown()
        super.onDestroy()
    }
}

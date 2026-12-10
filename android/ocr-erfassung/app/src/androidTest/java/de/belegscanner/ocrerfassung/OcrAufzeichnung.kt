package de.belegscanner.ocrerfassung

import android.graphics.BitmapFactory
import android.graphics.Point
import android.graphics.Rect
import android.os.Build
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.Text
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import java.io.ByteArrayOutputStream
import java.net.HttpURLConnection
import java.net.URL
import java.time.Instant
import java.util.concurrent.TimeUnit

/**
 * Liest alle Fälle, die der Server unter `liste.json` anbietet, mit ML Kit
 * Text Recognition v2 und schickt je Fall eine `ocr.json` zurück (Format:
 * schemas/ocr.schema.json).
 *
 * Aufruf über tools/erfassung/ocr_im_emulator.sh, das den Server startet und
 * per `adb reverse` auf 127.0.0.1 des Geräts legt. Argumente:
 *  - `server`: Adresse des Servers (Standard http://127.0.0.1:8765)
 *  - `geraet`: Bezeichnung für `source.device` (Standard: Modell)
 */
@RunWith(AndroidJUnit4::class)
class OcrAufzeichnung {

    companion object {
        /** Muss zur Abhängigkeit in app/build.gradle.kts passen. */
        const val MLKIT_VERSION = "16.0.1"
    }

    @Test
    fun alleFaelleLesen() {
        val args = InstrumentationRegistry.getArguments()
        val server = args.getString("server") ?: "http://127.0.0.1:8765"
        val geraet = args.getString("geraet") ?: "${Build.MANUFACTURER} ${Build.MODEL} API ${Build.VERSION.SDK_INT}"
        val liste = JSONArray(String(laden("$server/liste.json"), Charsets.UTF_8))
        val erkennung = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
        val fehler = mutableListOf<String>()
        var gelesen = 0
        try {
            for (i in 0 until liste.length()) {
                val fall = liste.getJSONObject(i)
                val id = fall.getString("fall")
                val seiten = fall.getJSONArray("seiten")
                val pages = JSONArray()
                for (s in 0 until seiten.length()) {
                    val name = seiten.getString(s)
                    val bytes = laden("$server/$id/$name")
                    val bild = BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
                    if (bild == null) {
                        fehler += "$id/$name: Bild nicht lesbar"
                        continue
                    }
                    val text = Tasks.await(
                        erkennung.process(InputImage.fromBitmap(bild, 0)),
                        180,
                        TimeUnit.SECONDS,
                    )
                    pages.put(seite(s, bild.width, bild.height, name, text))
                    bild.recycle()
                }
                if (pages.length() == 0) continue
                val doc = JSONObject()
                    .put("schema_version", 1)
                    .put("receipt_id", id)
                    .put(
                        "source",
                        JSONObject()
                            .put("engine", "mlkit-text-recognition-v2")
                            .put("engine_version", MLKIT_VERSION)
                            .put("device", geraet)
                            .put("recorded_at", Instant.now().toString()),
                    )
                    .put("pages", pages)
                senden("$server/$id/ocr.json", doc.toString(1).toByteArray(Charsets.UTF_8))
                gelesen++
                println("OCR-ERFASSUNG $id: ${pages.length()} Seite(n)")
            }
        } finally {
            erkennung.close()
        }
        println("OCR-ERFASSUNG fertig: $gelesen von ${liste.length()} Fällen")
        assertTrue(fehler.joinToString("\n"), fehler.isEmpty())
    }

    private fun seite(index: Int, w: Int, h: Int, bild: String, text: Text): JSONObject {
        val blocks = JSONArray()
        text.textBlocks.forEachIndexed { bi, block ->
            val lines = JSONArray()
            block.lines.forEachIndexed { li, line ->
                val words = JSONArray()
                line.elements.forEachIndexed { wi, el ->
                    val w0 = JSONObject()
                        .put("id", "p${index}b${bi}l${li}w$wi")
                        .put("text", el.text)
                        .put("bbox", box(el.boundingBox))
                        .put("confidence", el.confidence.toDouble())
                        .put("angle", el.angle.toDouble())
                    ecken(el.cornerPoints)?.let { w0.put("corners", it) }
                    words.put(w0)
                }
                val l0 = JSONObject()
                    .put("id", "p${index}b${bi}l$li")
                    .put("text", line.text)
                    .put("bbox", box(line.boundingBox))
                    .put("confidence", line.confidence.toDouble())
                    .put("angle", line.angle.toDouble())
                    .put("words", words)
                ecken(line.cornerPoints)?.let { l0.put("corners", it) }
                lines.put(l0)
            }
            blocks.put(
                JSONObject()
                    .put("id", "p${index}b$bi")
                    .put("bbox", box(block.boundingBox))
                    .put("lines", lines),
            )
        }
        return JSONObject()
            .put("index", index)
            .put("width", w)
            .put("height", h)
            .put("image", bild)
            .put("blocks", blocks)
    }

    private fun box(r: Rect?): JSONObject {
        val b = r ?: Rect()
        return JSONObject().put("left", b.left).put("top", b.top).put("right", b.right).put("bottom", b.bottom)
    }

    private fun ecken(p: Array<Point>?): JSONArray? {
        if (p == null || p.size != 4) return null
        val a = JSONArray()
        p.forEach { a.put(JSONObject().put("x", it.x).put("y", it.y)) }
        return a
    }

    /** Lädt eine Datei, bis zu drei Versuche, je Verbindung 60 s. */
    private fun laden(url: String): ByteArray {
        var letzter: Exception? = null
        repeat(3) {
            try {
                val c = URL(url).openConnection() as HttpURLConnection
                c.connectTimeout = 60_000
                c.readTimeout = 60_000
                c.setRequestProperty("Connection", "close")
                try {
                    check(c.responseCode == 200) { "$url: HTTP ${c.responseCode}" }
                    c.inputStream.use { input ->
                        val out = ByteArrayOutputStream()
                        input.copyTo(out)
                        return out.toByteArray()
                    }
                } finally {
                    c.disconnect()
                }
            } catch (e: Exception) {
                letzter = e
                Thread.sleep(500)
            }
        }
        throw IllegalStateException("Laden fehlgeschlagen: $url", letzter)
    }

    private fun senden(url: String, daten: ByteArray) {
        val c = URL(url).openConnection() as HttpURLConnection
        c.requestMethod = "PUT"
        c.doOutput = true
        c.connectTimeout = 60_000
        c.readTimeout = 60_000
        c.setRequestProperty("Content-Type", "application/json; charset=utf-8")
        c.setFixedLengthStreamingMode(daten.size)
        try {
            c.outputStream.use { it.write(daten) }
            check(c.responseCode in 200..299) { "$url: HTTP ${c.responseCode}" }
        } finally {
            c.disconnect()
        }
    }
}

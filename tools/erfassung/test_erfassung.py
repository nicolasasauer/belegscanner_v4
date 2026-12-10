"""Tests für die Erfassungswerkzeuge: python3 -m unittest discover -s tools/erfassung"""

import http.client
import json
import os
import sys
import tempfile
import threading
import unittest
from http.server import ThreadingHTTPServer

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ocr_server  # noqa: E402
import schwaerzen  # noqa: E402
import vorbereiten  # noqa: E402


def wort(i, text, l, t, r, b):
    return {"id": i, "text": text, "bbox": {"left": l, "top": t, "right": r, "bottom": b}, "confidence": 0.9}


def zeile(i, words):
    bb = {
        "left": min(w["bbox"]["left"] for w in words), "top": min(w["bbox"]["top"] for w in words),
        "right": max(w["bbox"]["right"] for w in words), "bottom": max(w["bbox"]["bottom"] for w in words),
    }
    return {"id": i, "text": " ".join(w["text"] for w in words), "bbox": bb, "words": words}


def beispiel():
    links = [
        zeile("l0", [wort("l0w0", "Kunden-Nr.:", 10, 10, 120, 30)]),
        zeile("l1", [wort("l1w0", "Terminal-ID", 10, 50, 120, 70)]),
        zeile("l2", [wort("l2w0", "Karte", 10, 90, 70, 110)]),
        zeile("l3", [wort("l3w0", "Betrag", 10, 130, 80, 150), wort("l3w1", "EUR", 90, 130, 120, 150)]),
        zeile("l4", [wort("l4w0", "Es", 10, 170, 30, 190), wort("l4w1", "bediente", 35, 170, 120, 190),
                     wort("l4w2", "Sie:", 125, 170, 160, 190), wort("l4w3", "Anna", 165, 170, 210, 190)]),
        zeile("l5", [wort("l5w0", "03.11.2026", 10, 210, 120, 230), wort("l5w1", "14:12", 130, 210, 180, 230)]),
        zeile("l6", [wort("l6w0", "MILCH", 10, 250, 80, 270)]),
    ]
    rechts = [
        zeile("r0", [wort("r0w0", "1234567", 300, 11, 380, 31)]),
        zeile("r1", [wort("r1w0", "56781234", 300, 51, 390, 71)]),
        zeile("r2", [wort("r2w0", "############4711", 250, 91, 390, 111)]),
        zeile("r3", [wort("r3w0", "23,47", 330, 131, 390, 151)]),
        zeile("r6", [wort("r6w0", "1,19", 340, 251, 390, 271)]),
    ]
    return {
        "schema_version": 1, "receipt_id": "R001", "source": {"engine": "test"},
        "pages": [{"index": 0, "width": 400, "height": 300, "image": "seite-1.png",
                   "blocks": [{"id": "b0", "bbox": {"left": 0, "top": 0, "right": 1, "bottom": 1}, "lines": links},
                              {"id": "b1", "bbox": {"left": 0, "top": 0, "right": 1, "bottom": 1}, "lines": rechts}]}],
    }


class SchwaerzenTest(unittest.TestCase):
    def test_auto_findet_nummern_und_namen_aber_keine_betraege(self):
        t = schwaerzen.auto_treffer(beispiel())
        self.assertEqual(t.get("r0w0"), "schluesselwort")  # Kunden-Nr. in anderem Block
        self.assertEqual(t.get("r1w0"), "schluesselwort")  # Terminal-ID
        self.assertEqual(t.get("r2w0"), "kartennummer")
        self.assertEqual(t.get("l4w3"), "name")
        for frei in ("r3w0", "r6w0", "l5w0", "l5w1", "l6w0", "l4w1"):
            self.assertNotIn(frei, t, frei)

    def test_anwenden_aendert_bild_und_json(self):
        from PIL import Image

        with tempfile.TemporaryDirectory() as d:
            with open(os.path.join(d, "ocr.json"), "w") as f:
                json.dump(beispiel(), f)
            Image.new("L", (400, 300), 255).save(os.path.join(d, "seite-1.png"))
            ids = schwaerzen.auto_treffer(beispiel())
            schwaerzen.anwenden(d, ids, [(0, (10.0, 250.0, 80.0, 270.0))])
            doc = json.load(open(os.path.join(d, "ocr.json")))
            texte = {w["id"]: w["text"] for _, _, w in schwaerzen.woerter(doc)}
            self.assertEqual(texte["r2w0"], "#" * 16)
            self.assertEqual(texte["l4w3"], "####")
            self.assertEqual(texte["l6w0"], "#####")  # per Box
            self.assertEqual(texte["r3w0"], "23,47")
            zeilen = {ln["id"]: ln["text"] for b in doc["pages"][0]["blocks"] for ln in b["lines"]}
            self.assertEqual(zeilen["l4"], "Es bediente Sie: ####")
            im = Image.open(os.path.join(d, "seite-1.png"))
            self.assertEqual(im.getpixel((320, 100)), 0)  # Kartennummer schwarz
            self.assertEqual(im.getpixel((360, 140)), 255)  # Betrag frei
            log = json.load(open(os.path.join(d, "schwaerzung.json")))
            self.assertTrue(all("text" not in e for e in log))
            # Zweiter Lauf: nichts Neues.
            self.assertEqual(schwaerzen.auto_treffer(doc), {})


class VorbereitenTest(unittest.TestCase):
    def test_drehung_metadaten_und_seiten(self):
        from PIL import Image

        with tempfile.TemporaryDirectory() as d:
            ein, aus = os.path.join(d, "eingang"), os.path.join(d, "faelle")
            os.makedirs(os.path.join(ein, "lang"))
            im = Image.new("RGB", (60, 40), (255, 255, 255))
            exif = Image.Exif()
            exif[0x0112] = 6  # um 90° gedreht
            exif[0x010F] = "Kamera"  # Make
            im.save(os.path.join(ein, "IMG_1.jpg"), exif=exif)
            im.save(os.path.join(ein, "zwei-1.jpg"))
            im.save(os.path.join(ein, "zwei-2.jpg"))
            im.save(os.path.join(ein, "lang", "a.jpg"))
            im.save(os.path.join(ein, "lang", "b.jpg"))
            os.makedirs(os.path.join(aus, "R007"))
            sys.argv = ["x", "--eingang", ein, "--faelle", aus, "--entfernen"]
            vorbereiten.main()
            faelle = sorted(os.listdir(aus))
            self.assertEqual(faelle, ["R007", "R008", "R009", "R010"])
            seiten = {f: sorted(os.listdir(os.path.join(aus, f))) for f in faelle}
            self.assertEqual(seiten["R008"], ["seite-1.jpg"])  # IMG_1
            self.assertEqual(seiten["R009"], ["seite-1.jpg", "seite-2.jpg"])  # lang/
            self.assertEqual(seiten["R010"], ["seite-1.jpg", "seite-2.jpg"])  # zwei-1/2
            gedreht = Image.open(os.path.join(aus, "R008", "seite-1.jpg"))
            self.assertEqual(gedreht.size, (40, 60))
            self.assertEqual(len(gedreht.getexif()), 0)
            self.assertEqual(os.listdir(ein), [])


class ServerTest(unittest.TestCase):
    def test_liste_bild_und_put(self):
        with tempfile.TemporaryDirectory() as d:
            for f in ("R001", "R002"):
                os.makedirs(os.path.join(d, f))
                open(os.path.join(d, f, "seite-1.jpg"), "wb").write(b"bild")
            open(os.path.join(d, "R002", "seite-2.jpg"), "wb").write(b"bild2")
            open(os.path.join(d, "R001", "ocr.json"), "w").write("{}")
            srv = ThreadingHTTPServer(("127.0.0.1", 0), ocr_server.handler(d, False))
            threading.Thread(target=srv.serve_forever, daemon=True).start()
            port = srv.server_address[1]
            try:
                c = http.client.HTTPConnection("127.0.0.1", port)
                c.request("GET", "/liste.json")
                self.assertEqual(json.loads(c.getresponse().read()),
                                 [{"fall": "R002", "seiten": ["seite-1.jpg", "seite-2.jpg"]}])
                c = http.client.HTTPConnection("127.0.0.1", port)
                c.request("GET", "/R002/seite-2.jpg")
                self.assertEqual(c.getresponse().read(), b"bild2")
                c = http.client.HTTPConnection("127.0.0.1", port)
                c.request("GET", "/../geheim")
                self.assertEqual(c.getresponse().status, 404)
                body = json.dumps({"receipt_id": "R002", "pages": []}).encode()
                c = http.client.HTTPConnection("127.0.0.1", port)
                c.request("PUT", "/R002/ocr.json", body=body)
                self.assertEqual(c.getresponse().status, 200)
                self.assertTrue(os.path.exists(os.path.join(d, "R002", "ocr.json")))
                c = http.client.HTTPConnection("127.0.0.1", port)
                c.request("PUT", "/R002/truth.json", body=body)
                self.assertEqual(c.getresponse().status, 400)
            finally:
                srv.shutdown()


if __name__ == "__main__":
    unittest.main()

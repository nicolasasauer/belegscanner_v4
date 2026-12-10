#!/usr/bin/env python3
"""Kleiner Server für die OCR-Erfassung im Emulator.

GET  /liste.json             Fälle mit Seitenbildern (aus dem Ordner berechnet)
GET  /<fall>/<seite-N.jpg>   Bild einer Seite
PUT  /<fall>/ocr.json        OCR-Ergebnis vom Gerät, wird im Fallordner gespeichert

Nur an 127.0.0.1 gebunden; das Gerät erreicht ihn über `adb reverse`.

    python3 tools/erfassung/ocr_server.py ORDNER [--port 8765] [--alle]

Ohne --alle werden nur Fälle ohne ocr.json angeboten.
"""

import argparse
import json
import os
import re
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

FALL = re.compile(r"^[A-Za-z0-9][A-Za-z0-9._-]*$")
SEITE = re.compile(r"^seite-(\d+)\.(jpe?g|png)$", re.I)


def seiten(ordner):
    s = [n for n in os.listdir(ordner) if SEITE.match(n)]
    return sorted(s, key=lambda n: int(SEITE.match(n).group(1)))


def liste(wurzel, alle):
    out = []
    for fall in sorted(os.listdir(wurzel)):
        d = os.path.join(wurzel, fall)
        if not os.path.isdir(d) or not FALL.match(fall):
            continue
        if not alle and os.path.exists(os.path.join(d, "ocr.json")):
            continue
        s = seiten(d)
        if s:
            out.append({"fall": fall, "seiten": s})
    return out


def handler(wurzel, alle):
    class H(BaseHTTPRequestHandler):
        def log_message(self, fmt, *args):  # ruhig bleiben
            pass

        def _teile(self):
            teile = [t for t in self.path.split("?")[0].split("/") if t]
            return teile

        def do_GET(self):
            teile = self._teile()
            if teile == ["liste.json"]:
                body = json.dumps(liste(wurzel, alle)).encode()
                return self._antwort(200, body, "application/json")
            if len(teile) == 2 and FALL.match(teile[0]) and SEITE.match(teile[1]):
                p = os.path.join(wurzel, teile[0], teile[1])
                if os.path.isfile(p):
                    with open(p, "rb") as f:
                        return self._antwort(200, f.read(), "application/octet-stream")
            self._antwort(404, b"nicht gefunden", "text/plain")

        def do_PUT(self):
            teile = self._teile()
            if len(teile) != 2 or not FALL.match(teile[0]) or teile[1] != "ocr.json":
                return self._antwort(400, b"nur /<fall>/ocr.json", "text/plain")
            d = os.path.join(wurzel, teile[0])
            if not os.path.isdir(d):
                return self._antwort(404, b"Fall unbekannt", "text/plain")
            n = int(self.headers.get("Content-Length", "0"))
            daten = json.loads(self.rfile.read(n).decode("utf-8"))
            if daten.get("receipt_id") != teile[0]:
                return self._antwort(400, b"receipt_id passt nicht", "text/plain")
            with open(os.path.join(d, "ocr.json"), "w", encoding="utf-8") as f:
                f.write(json.dumps(daten, ensure_ascii=False, indent=1) + "\n")
            print(f"ocr.json gespeichert: {teile[0]}", flush=True)
            self._antwort(200, b"ok", "text/plain")

        def _antwort(self, code, body, typ):
            self.send_response(code)
            self.send_header("Content-Type", typ)
            self.send_header("Content-Length", str(len(body)))
            self.send_header("Connection", "close")
            self.end_headers()
            self.wfile.write(body)

    return H


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("ordner")
    ap.add_argument("--port", type=int, default=8765)
    ap.add_argument("--alle", action="store_true")
    a = ap.parse_args()
    srv = ThreadingHTTPServer(("127.0.0.1", a.port), handler(os.path.abspath(a.ordner), a.alle))
    print(f"OCR-Server auf 127.0.0.1:{a.port}, {len(liste(a.ordner, a.alle))} Fälle", flush=True)
    srv.serve_forever()


if __name__ == "__main__":
    main()

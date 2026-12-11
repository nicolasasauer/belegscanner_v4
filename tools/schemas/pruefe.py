#!/usr/bin/env python3
"""Prüft JSON-Dateien gegen die Schemas in schemas/.

    python3 tools/schemas/pruefe.py testbons/kuenstlich            # ocr.json, truth.json je Fall
    python3 tools/schemas/pruefe.py --ergebnisse ordner/ergebnisse # Engine-Ergebnisse
    python3 tools/schemas/pruefe.py --ki ki-generiert/erwartet.json # Manifest des KI-Sets
    python3 tools/schemas/pruefe.py --export belege.json           # Export der App
    python3 tools/schemas/pruefe.py --stufe ordner                 # *.anfrage.json, *.antwort.json

In einem Set-Ordner wird neben truth.json auch truth.entwurf.json geprüft
(Entwurf aus bench draft oder dem Feedback-Export der App).

Braucht das Paket jsonschema (pip install jsonschema).
"""

import argparse
import json
import os
import sys

from jsonschema import Draft202012Validator
from referencing import Registry, Resource

WURZEL = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SCHEMAS = os.path.join(WURZEL, "schemas")


def lade_registry():
    reg = Registry()
    schemas = {}
    for name in os.listdir(SCHEMAS):
        if name.endswith(".schema.json"):
            s = json.load(open(os.path.join(SCHEMAS, name), encoding="utf-8"))
            schemas[name] = s
            res = Resource.from_contents(s)
            reg = reg.with_resource(s["$id"], res).with_resource(name, res)
    return reg, schemas


def validator(name, reg, schemas):
    return Draft202012Validator(schemas[name], registry=reg)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("set", nargs="?", help="Set-Ordner mit Fällen")
    ap.add_argument("--ergebnisse", help="Ordner mit Engine-Ergebnissen")
    ap.add_argument("--ki", help="Manifest des KI-Sets (ki-generiert/erwartet.json)")
    ap.add_argument("--export", help="belege.json aus dem Export der App")
    ap.add_argument("--stufe", help="Ordner mit Anfragen und Antworten der stärkeren Stufe (bench anfragen)")
    a = ap.parse_args()
    reg, schemas = lade_registry()
    v_ocr = validator("ocr.schema.json", reg, schemas)
    v_truth = validator("truth.schema.json", reg, schemas)
    v_res = validator("result.schema.json", reg, schemas)
    fehler = 0
    geprueft = 0

    def pruefe(v, pfad):
        nonlocal fehler, geprueft
        geprueft += 1
        daten = json.load(open(pfad, encoding="utf-8"))
        for e in sorted(v.iter_errors(daten), key=lambda e: list(e.path)):
            fehler += 1
            print(f"{os.path.relpath(pfad)}: {'/'.join(map(str, e.path)) or '(Wurzel)'}: {e.message}")

    if a.set:
        for fall in sorted(os.listdir(a.set)):
            d = os.path.join(a.set, fall)
            if not os.path.isdir(d):
                continue
            for name, v in (("ocr.json", v_ocr), ("truth.json", v_truth), ("truth.entwurf.json", v_truth)):
                if os.path.exists(os.path.join(d, name)):
                    pruefe(v, os.path.join(d, name))
    if a.stufe:
        v_anf = validator("stufe-anfrage.schema.json", reg, schemas)
        v_ant = validator("stufe-antwort.schema.json", reg, schemas)
        for name in sorted(os.listdir(a.stufe)):
            if name.endswith(".anfrage.json"):
                pruefe(v_anf, os.path.join(a.stufe, name))
            elif name.endswith(".antwort.json"):
                pruefe(v_ant, os.path.join(a.stufe, name))
    if a.export:
        pruefe(validator("export.schema.json", reg, schemas), a.export)
    if a.ki:
        pruefe(validator("ki-erwartet.schema.json", reg, schemas), a.ki)
    if a.ergebnisse:
        for name in sorted(os.listdir(a.ergebnisse)):
            if name.endswith(".json"):
                pruefe(v_res, os.path.join(a.ergebnisse, name))
    print(f"{geprueft} Dateien geprüft, {fehler} Fehler.")
    sys.exit(1 if fehler or geprueft == 0 else 0)


if __name__ == "__main__":
    main()

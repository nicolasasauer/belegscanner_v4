"""Tests: python3 -m unittest discover -s tools/ki_set"""

import json
import os
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from faelle import baue, pruefe  # noqa: E402


def manifest(*aufnahmen):
    return {"schema_version": 1, "set": "ki-generiert", "aufnahmen": list(aufnahmen)}


class FaelleTest(unittest.TestCase):
    def test_teile_werden_seiten_einer_aufnahme(self):
        with tempfile.TemporaryDirectory() as t:
            bilder = os.path.join(t, "ki")
            os.makedirs(bilder)
            for n in ("K37-lang-1.jpg", "K38-lang-2.jpg", "K21-netto-a.jpg"):
                with open(os.path.join(bilder, n), "wb") as f:
                    f.write(n.encode())
            m = manifest(
                {"id": "K37-K38", "dateien": ["K37-lang-1.jpg", "K38-lang-2.jpg"], "bon": "lang", "erwartet": "widerspruch"},
                {"id": "K21", "dateien": ["K21-netto-a.jpg"], "bon": "netto", "erwartet": "ok"},
            )
            self.assertEqual(pruefe(m), [])
            self.assertEqual(baue(m, bilder, os.path.join(t, "faelle")), 2)
            seite2 = os.path.join(t, "faelle", "K37-K38", "seite-2.jpg")
            self.assertEqual(open(seite2, "rb").read(), b"K38-lang-2.jpg", "unverändert kopiert")

    def test_gegenprobe_ungueltige_manifeste(self):
        self.assertTrue(pruefe(manifest({"id": "a b", "dateien": ["x.jpg"], "bon": "b", "erwartet": "ok"})))
        self.assertTrue(pruefe(manifest({"id": "K1", "dateien": ["x.jpg"], "bon": "b", "erwartet": "vielleicht"})))
        doppelt = {"id": "K1", "dateien": ["x.jpg"], "bon": "b", "erwartet": "ok"}
        self.assertTrue(pruefe(manifest(doppelt, dict(doppelt, id="K2"))))
        self.assertTrue(pruefe({"schema_version": 1, "set": "echt", "aufnahmen": []}))


if __name__ == "__main__":
    unittest.main()

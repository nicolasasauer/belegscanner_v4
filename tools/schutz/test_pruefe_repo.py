"""Tests für die Schutzprüfung: python3 -m unittest discover tools/schutz"""

import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from pruefe_repo import pruefe  # noqa: E402


class SchutzTest(unittest.TestCase):
    def test_kuenstliche_testbons_erlaubt(self):
        ok = [
            "testbons/kuenstlich/K001-flach/ocr.json",
            "testbons/kuenstlich/K001-flach/truth.json",
            "testbons/kuenstlich/K001-foto/seite-1.jpg",
            "testbons/kuenstlich/K009-foto/seite-2.jpg",
            "testbons/kuenstlich/K001-foto-mlkit/ocr.json",
            "testbons/kuenstlich/README.md",
            "crates/bench/src/main.rs",
            "schemas/truth.schema.json",
            "schemas/ocr.schema.json",
            "app/test/goldens/screens/liste_hell_1.0.png",
            "app/test/goldens/komponenten/betrag_dunkel_2.0.png",
            "docs/bilder/ui/liste_hell.png",
            "app/android/app/src/main/res/mipmap-hdpi/ic_launcher.png",
        ]
        self.assertEqual(pruefe(ok, dateisystem=False), [])

    def test_echte_bilder_und_soll_verboten(self):
        for p in [
            "fotos/IMG_2041.jpg",
            "testbons/echt/rewe.jpg",
            "docs/beleg.png",
            "irgendwo/scan.pdf",
            "faelle/R001/truth.json",
            "faelle/R001/ocr.json",
            "faelle/R001/truth.entwurf.json",
            "testbons/kuenstlich/R001/truth.json",
            "testbons/kuenstlich/K001-flach/IMG_1.jpg",
            "testbons/kuenstlich/K001-flach/unter/truth.json",
            "testbons/kuenstlich/foto.jpg",
            # Ausnahmen für UI-Bilder gelten nur für PNG an genau diesen Orten
            "app/test/goldens/beleg.jpg",
            "app/test/beleg.png",
            "app/assets/beleg.png",
            "docs/bilder/ui/beleg.jpg",
            "docs/bilder/ui/unter/beleg.png",
            "app/test/goldens/truth.json",
        ]:
            with self.subTest(p=p):
                self.assertTrue(pruefe([p], dateisystem=False), p)


if __name__ == "__main__":
    unittest.main()

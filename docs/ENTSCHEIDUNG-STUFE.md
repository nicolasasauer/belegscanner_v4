# Entscheidungspapier: Infrastruktur der stärkeren Stufe (M5)

*Stand 11.12.2026, zur Vorlage beim Besitzer. Preise laut Anbieterseiten
vom 11.12.2026: Sie ändern sich oft und sind vor einer Entscheidung neu zu
prüfen. Nichts davon ist eingerichtet: keine Konten, keine Schlüssel, kein
Deployment.*

## Worum es geht

Die lokale Pipeline liefert auf den künstlichen Testbons 97,5 % „Bon ohne
Korrektur“. Für den Rest soll optional eine KI die Bonzeilen beschriften
([STUFE.md](STUFE.md)). Gefragt wird sie nur, wenn die lokale Prüfung
scheitert und der Nutzer zustimmt. Protokoll, Prüfung (Grounding, alle
Prüfregeln) und Attrappe sind gebaut. Offen ist, **wer antwortet**.

Was hinausgeht, ist schon minimiert: nur Positions- und Summenzeilen (Text,
Boxen) und der Bildausschnitt der Positionszone. Kopf, Zahlung,
Kartendaten, TSE und Kundennummern bleiben auf dem Gerät.

## Optionen

| | A: nur lokal | B: Heimserver | C1: Cloudflare Worker + Gemini Flash | C2: Cloudflare Worker + Workers AI | C3: Worker + Mistral OCR + LLM |
|---|---|---|---|---|---|
| Was antwortet | niemand (oder später Gemma auf dem Gerät) | VLM (z. B. Qwen-VL) über Ollama/llama.cpp | Gemini Flash (Bild + Zeilen) | Vision-Modell auf Cloudflare | OCR-Dienst, danach ein Sprachmodell für die Positionen |
| Kosten je gefragtem Bon | 0 | Strom | ca. 0,5–1 ct (s. u.) | je Modell, vorher messen | ca. 0,4 ct OCR + Sprachmodell |
| Fixkosten | 0 | Hardware 100–600 €, Strom ca. 1–8 €/Monat | Workers Free (100 000 Anfragen/Tag) oder Paid ab 5 $/Monat | wie C1 | wie C1 |
| Datenschutz | maximal | sehr gut (eigene Hardware, Tailscale) | Auftragsverarbeitung bei Google, nur bezahlte API | Auftragsverarbeitung bei Cloudflare | Mistral (EU) plus LLM-Anbieter |
| Antwortzeit | – | Pi 5 ca. 1–4 min, Mini-PC mit GPU Sekunden | Sekunden | Sekunden | Sekunden |
| Play Store tauglich | ja | nein (nur der Besitzer) | ja | ja | ja |
| Betrieb | keiner | Server pflegen | Worker pflegen | Worker pflegen | zwei Anbieter |
| Genauigkeit | Long Tail bleibt | gut, langsam | voraussichtlich am besten je Euro | modellabhängig, unerprobt | OCR stark, Positionen brauchen zweiten Schritt |

### Kosten grob gerechnet (C1)
- Gemini 3.6 Flash, bezahlte Stufe: 0,75 $ je 1 Mio. Eingabe-Token und
  3,75 $ je 1 Mio. Ausgabe-Token bis 31.12.2026, ab 01.01.2027 1,50 $ bzw.
  7,50 $. Ein Bild zählt ab etwa 258 Token, ein langer Bonausschnitt eher
  mehrere Kacheln. Flash-Lite kostet 0,30 $ je 1 Mio. Eingabe-Token.
- Annahme je gefragtem Bon: etwa 2 500 Token Eingabe (Ausschnitt plus Zeilen)
  und 800 Token Ausgabe. Das sind etwa 0,5 ct zum heutigen Preis und etwa
  1 ct ab 2027.
- Gefragt werden nur Bons, die lokal nicht grün sind und freigegeben
  wurden. Ein Haushalt mit 40 Bons im Monat, davon 20–30 % gefragt, kommt
  auf unter 0,15 € im Monat. Bei 1 000 Play-Store-Nutzern sind es rund
  10 € im Monat plus Worker (Free genügt anfangs, Paid ab 5 $).
- Zum Vergleich C3: Mistral OCR 4.1 kostet 4 $ je 1 000 Seiten (0,4 ct je
  Bon), dazu der zweite Schritt. C2: Workers AI kostet 0,011 $ je 1 000
  Neuronen, 10 000 Neuronen pro Tag sind frei. Der Preis je Bon hängt vom
  Vision-Modell ab und muss gemessen werden.

## Datenschutz (Bons sind private Daten)

Kassenbons verraten Einkaufsgewohnheiten, Gesundheit (Apotheke, Drogerie),
Aufenthaltsorte, Zeiten und manchmal Namen oder Kartenfragmente.
- **Standard bleibt lokal.** Ohne Freigabe verlässt nichts das Gerät (im
  Code als Gegenprobe getestet).
- **Freigabe**: einmalig in den Einstellungen und/oder je Beleg („Stärkere
  Erkennung anfragen“). Empfehlung: je Beleg, mit Hinweis, welcher Anbieter
  die Daten sieht.
- **Datensparsamkeit**: nur Positions- und Summenzeilen und der Ausschnitt
  der Positionszone, keine Kopf- oder Zahlungszeilen. Später kann die App vor
  dem Versand zusätzlich schwärzen (Regeln aus `tools/erfassung/schwaerzen.py`
  in den Kern übernehmen).
- **Anbieter**: nur bezahlte API-Stufen. Bei kostenlosen Stufen behalten sich
  manche Anbieter vor, Eingaben zum Training zu nutzen. Vertrag zur
  Auftragsverarbeitung (AVV), Speicherdauer, Region und Nutzung zum Training
  vor der Wahl schriftlich prüfen. Bei Mistral (EU-Firma) und Cloudflare
  ebenso.
- **Worker**: speichert und protokolliert keine Inhalte, nur Zähler je Token
  (Kontingent, Missbrauch).
- **Play Store**: Datenschutzerklärung und Abschnitt „Datensicherheit“
  müssen die Übermittlung nennen (nur bei Freigabe, Zweck, Anbieter).

## Schlüssel-Handling

- **Kein Anbieter-Schlüssel in der App oder im Repo.** Der Schlüssel liegt
  nur als Secret im Worker (`wrangler secret`) bzw. auf dem Heimserver.
- **Gerätetoken**: Die App holt sich beim ersten Freischalten ein Token vom
  Worker und legt es im Android Keystore ab. Damit nicht jeder ein Token
  bekommt, wird die Echtheit der App über Play Integrity geprüft, bei einer
  bezahlten Funktion zusätzlich der Kaufbeleg von Google Play. Der Worker
  speichert nur den Hash des Tokens (KV oder Durable Object) mit
  Kontingent; Tokens lassen sich einzeln sperren.
- **Grenzen** je Token und Tag (z. B. 50 Anfragen), dazu ein Budget-Limit
  beim Anbieter, damit ein Leck nicht teuer wird.
- **Messung im privaten Repo**: Ein eigener Schlüssel als Actions-Secret
  nur dort (nie in diesem öffentlichen Repo). Die Antworten bleiben dort und
  werden mit `bench measure --antworten` gemessen.
- **Heimserver**: kein offener Port, nur über Tailscale; ein Token je Gerät.

## Empfehlung

1. **Frage 1 aus dem Konzept zuerst beantworten:** Darf ein Bon das Handy
   verlassen? Wenn nein, bleibt es bei A. Die gebaute Schnittstelle schadet
   nicht.
2. Wenn ja: **C1 (Cloudflare Worker + Gemini Flash, bezahlte Stufe)** als
   kleinste messbare Stufe, nur mit Freigabe je Beleg.
3. **Vorher messen, ohne App-Änderung:** Der Besitzer legt im privaten Repo
   einen Schlüssel an. Ein Workflow fragt das Modell für die Anfragen aus
   `bench anfragen` auf dem echten Set und misst mit `--antworten`. Erst wenn
   die Messlatte einen klaren Gewinn zeigt (mehr „Bon ohne Korrektur“, kein
   Falsch-grün), werden Worker und App-Anbindung gebaut.
4. B (Heimserver) nur, wenn die Cloud ausgeschlossen ist und der Besitzer
   einen Server betreiben will. C2 und C3 als Vergleich in derselben
   Messung, wenn C1 nicht überzeugt.

## Zu entscheiden (Besitzer)

- [ ] Darf ein Bon (minimiert, nach Freigabe) das Handy verlassen?
- [ ] Anbieter für den ersten Vergleich (Empfehlung: Gemini Flash, bezahlte Stufe).
- [ ] Freigabe je Beleg oder pauschal in den Einstellungen?
- [ ] Wer legt Konto, Schlüssel und Budget-Limit an (nur der Besitzer)?
- [ ] Soll die Stufe im Play Store eine bezahlte Funktion werden (Kontingent, Kaufbeleg)?

**Quellen** (Stand 11.12.2026): [Gemini-API-Preise](https://ai.google.dev/gemini-api/docs/pricing) ·
[Vertex-AI-Preise](https://cloud.google.com/vertex-ai/generative-ai/pricing) ·
[Mistral-Preise](https://docs.mistral.ai/models/pricing) ·
[Mistral OCR 4.1](https://docs.mistral.ai/models/ocr-4-1) ·
[Workers-Preise](https://developers.cloudflare.com/workers/platform/pricing/) ·
[Workers-AI-Preise](https://developers.cloudflare.com/workers-ai/platform/pricing/)

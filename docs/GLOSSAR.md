# 📖 Glossar: Fachbegriffe auf Deutsch

So schreiben wir Fachbegriffe in deutschem Text: README, `docs/`, Oberfläche, MCP-Tools, KI-Demo und den langen Text. Die Wörter in der Spalte **Nicht so** prüft `bin/ci` ([Test](../test/glossary_test.rb)). Die KI-Demo und der lange Text halten sich an dieselbe Liste.

## ✍️ Regeln

1. Ist der englische Begriff in der deutschen IT üblich, nehmen wir ihn: Tool, Button, Cache Hit, Rollback. Ein kurzer Satz erklärt ihn, wenn er neu ist.
2. Keine erfundenen deutschen Komposita für Fachbegriffe. Kein „Werkzeugvertrag“, sondern „Tool-Contract“.
3. Mitarbeiter werden geduzt („Du“, „dein Warenkorb“).
4. Generisches Maskulinum: „Mitarbeiter“, „Nutzer“, „Kunden“. Keine Gender-Sternchen, Doppelpunkte oder Partizipformen.
5. Deutsches Zahlenformat: 2.000, 1,7 s, 95,08 %, 15. Dezember 2026. Code, Befehle, Versionen und CLI-Ausgabe bleiben, wie sie sind.
6. Im Zweifel den Owner fragen und die Entscheidung hier eintragen.

## 📋 Begriffe

| Englisch | So schreiben wir es | Nicht so |
| --- | --- | --- |
| tool | Tool, Tools | Werkzeug, Werkzeuge, Werkzeugleiste |
| button | Button, Bestell-Button | Knopf, Knöpfe, Bestellknopf |
| card (MCP App) | Card, Warenkorb-Card | — |
| retry | Retry; für Mitarbeiter auch „wiederholen“ | — |
| render | rendern | — |
| token / API key | Token, API-Key | Zugangsschlüssel |
| secret | Secret | Geheimnis |
| template | Template | — |
| route | Route, Routen | — |
| state | State | — |
| lock | Lock | — |
| queue / enqueue | Queue, in die Queue stellen | Warteschlange |
| header | Header | Kopfzeile |
| journey | Journey | — |
| guide (`/so-funktionierts`) | Guide | Erklärseite |
| section | Abschnitt | Sektion |
| drill / rehearsal | Probelauf | — |
| rollback | Rollback | Rückweg |
| baseline | Baseline | — |
| warm-up | Warm-up, warmer Cache | vorgewärmt |
| traffic | Traffic | — |
| rate limit | Rate Limit | Schreibgrenzen, Drosselung |
| contract (API) | Contract, Spezifikation | — |
| guardrails | Guardrails | Leitplanken |
| versions | Versionen | — |
| job / worker | Job, Job-Worker, Recurring Job | Hintergrundschritt, Hintergrunddienst |
| AI demo | KI-Demo | — |
| authorize (payment) | autorisieren, Autorisierung | Zahlungsfreigabe |
| payroll registration | an die Lohnabrechnung melden, Meldung an die Lohnabrechnung | Gehaltsanmeldung |
| advocate | Advocate | Fürsprecher |
| cursor (pagination) | Cursor | Seitenmarke |
| request key | Request-Key | Anfragekennung |
| evidence page | Evidence-Seite | Belegleser |
| permission matrix | Berechtigungsmatrix | Besitzmatrix |
| think time | Think Time | Denkpause |
| instrumentation | Instrumentierung | Messsonde |
| cache miss | Cache Miss | Fehltreffer |
| usage ledger | Usage Ledger | Verbrauchsbuch |
| dry run | Dry Run | Trockenlauf |
| offboarding test | Offboarding-Test | Austrittstest |
| product demo | Produktdemo | Produktvorführung |
| labels | Labels | Schildchen |

Diese Wörter prüft `bin/ci` nicht, weil sie auch in normaler Bedeutung vorkommen: Karte (Kreditkarte), Vertrag (Mobilfunkvertrag), Basis, Probe, Stand, Sperre, Zustand, Vorlage, Wiederholung. Für die Fachbegriffe oben gilt trotzdem die mittlere Spalte.

## 🔎 Einzelfälle

| Statt | Schreiben wir |
| --- | --- |
| einen Cache an den Rand stellen | einen Cache an den Edge stellen |
| abgeschlossener Rahmen | Sandbox-iframe |
| fertig verkleinert | minifiziert |
| Fingerabdruck des Inhalts | Fingerprint des Inhalts |
| Protokoll | Log |
| während des Laufens | zur Laufzeit |
| Quelle der Wahrheit | Single Source of Truth |
| Worker leerlaufen lassen | Worker drainen |
| persönliche Inseln | personalisierte Fragmente |
| kostenlose Kontingente | Free Tier |
| hin und zurück | Round Trip |
| Stoß | Burst |
| Anstieg, Halten | Ramp-up, Hold |
| dauerhafte HTTP-Verbindung | Keep-Alive-Verbindung |
| an Ort und Stelle (Seite) | ohne Neuladen |
| Einmalige Bereitstellung | Anschlusspreis |
| Vorgemerkt | Ausstehend |

Bleiben dürfen „Ladekreis“ und „Kleine Zeile“.

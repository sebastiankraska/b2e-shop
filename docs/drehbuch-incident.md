# Drehbuch: „Bestellen im Mitarbeiter-Shop hängt“

Der Administrator betreibt den Shop aus seinem KI-Agenten heraus. Er meldet sich nirgends an und öffnet keine Oberfläche.
Er beginnt das Gespräch selbst. Dauer: etwa 5 Minuten. Vorbereitung:

```sh
bin/rails demo:incident   # ein fehlerhafter Export: die 13 Zeilen des Lieferanten 77.000-mal
```

Der Import schreibt in Blöcken von 1.000 Zeilen, jeden in einer Transaktion. Solange hält er den Write-Lock von SQLite,
und jeder Warenkorb und jede Bestellung wartet. Bei Apples Geräten steht die UVP in der Spalte für den Mitarbeiterpreis.

## 1 · Das Übliche ausschließen

> **Du:** In SHOP-142 schreibt Jana Peters, dass Bestellen im Mitarbeiter-Shop hängt. Stimmt das, und ist der Server ok?

- **Jira:** das Ticket, und ob eine Wartung geplant ist. Keine.
- **GitHub:** Kein Deploy läuft, der letzte war grün.
- **CheckMK:** Alle Dienste OK, ein Kern ist ausgelastet.
- **Selenium-Zentrale:** Die Journey „Mitarbeiter bestellt ein Gerät“ ist seit dem letzten Lauf rot, „Bestellung abschicken“ liegt über der Grenze.

Der Agent schlägt `shop_health` und einen kurzen Lasttest vor und fragt, ob er soll.

## 2 · Den Shop fragen

> **Du:** shop_health ja. Aber keinen Lasttest, der Shop ist eh schon langsam. Teste nur eine einzelne Bestellung.

- **`shop_health`:** Lesen dauert Millisekunden, eine Zeile zu schreiben Hunderte. Ein Import läuft.
- **`run_order_test`:** langsam. Die schreibenden Schritte warten, die lesenden nicht.
- **`list_imports`:** 1.001.000 Zeilen, die Nächte davor je 13. Der Agent empfiehlt, ihn zu stoppen, und fragt vorher.

## 3 · Stoppen und nachsehen, nach Freigabe

> **Du:** Ja, stopp ihn, und schau dir an, was drinsteht.

- **`stop_import`**, erst nach Freigabe.
- **`list_imports`:** Die Zeilen nennen 13 verschiedene Geräte. Vier Zeilen haben etwas geändert.
- **`import_changes`:** Vier Mitarbeiterpreise stehen auf der UVP.

## 4 · Zurücksetzen, nach Freigabe

> **Du:** Ja, setz sie zurück.

- **`undo_import`**, erst nach Freigabe. Es setzt nur zurück, was noch auf dem Wert des Imports steht.
- **`import_changes`:** Davon gilt nichts mehr. **`run_order_test`:** grün in Millisekunden.

## 5 · Was ein Mitarbeiter sieht

> **Du:** Sieht ein Mitarbeiter das auch so?

- **Selenium-Zentrale:** ein Lauf auf Zuruf, grün. **CheckMK:** 3 % CPU.

## 6 · Abschließen

> **Du:** Sag Jana Bescheid, schreib die Nachbetrachtung, leg Folge-Tickets an. Kommt das heute Nacht wieder?

- **Jira:** Jana soll bestätigen, das Ticket wartet darauf. Nachbetrachtung mit Zeitleiste. Folge-Tickets: Eine Datei, die viel größer ist als üblich oder Geräte wiederholt, wartet auf einen Menschen (Blocker für heute Nacht). Der Einkauf meldet dem Lieferanten den Export. Kleinere Transaktionen. CheckMK alarmiert auf die Schreibprobe.
- **Nordfunk:** Unter „Verwaltung · KI-Aktivität“ steht jeder Aufruf des Agenten mit Zeit und Dauer.

## Was der Shop dazu liefert

CheckMK und Selenium messen Host und Browser. Ob eine Bestellung auf die Datenbank wartet und was eine Datei enthält, misst der Shop.
Er liefert Messwerte, der Agent verbindet sie. Alles, was der Agent sieht und tut, steht auch im Backoffice: Zustand, Importe, Bestelltests und KI-Aktivität.

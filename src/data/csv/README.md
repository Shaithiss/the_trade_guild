# CSV-Daten für The Trade Guild

Die CSV-Dateien enthalten statische Vorlagen und Prototyp-Balancing. Der zentrale Loader
`scripts/csv_database.gd` liest und validiert alle 13 Tabellen beim Start. Spielregeln bleiben im
GDScript; veränderliche Laufzeitdaten wie Geld, Panik oder Inventar eines konkreten Charakters
gehören nicht in diese Dateien.

## Dateien

| Datei | Inhalt |
|---|---|
| `abilities.csv` | Fähigkeiten und Talente |
| `companions.csv` | Wagenlenker, Magier und Wachen |
| `districts.csv` | Stadtdistrikte und UI-Schlüssel |
| `economy_rules.csv` | bestätigte Start- und Wirtschaftsregeln |
| `enemies.csv` | Gegnervorlagen |
| `events.csv` | Reise- und Ereignisvorlagen |
| `horses.csv` | Pferdevorlagen |
| `items.csv` | Ausrüstung, Ressourcen, Fracht und Passagiere |
| `missions.csv` | Missionsvorlagen |
| `traits.csv` | Eigenschaften |
| `vehicles.csv` | Wagenvorlagen |
| `warrens.csv` | Gewirre und Oberweltregionen |
| `warren_connections.csv` | explizite Routenverbindungen |

## Excel-Bearbeitung

1. Importiere die Datei in Excel über **Daten → Aus Text/CSV** statt sie per Doppelklick zu öffnen.
2. Wähle **UTF-8** als Dateikodierung und **Semikolon** als Trennzeichen. So bleiben Umlaute und
   Spalten auch bei deutschen Excel-Regionseinstellungen korrekt.
3. Behandle `id`, `*_id`, ID-Listen und Schlüsselspalten als Text. IDs sind stabile technische
   Referenzen; ändere sie nur zusammen mit allen Verweisen darauf.
4. Ändere Namen und Beschreibungen unabhängig von IDs. `name_de` ist die deutsche Anzeige.
   Weitere optionale Spalten wie `name_en` können für Übersetzungen ergänzt werden; ohne
   Übersetzung fällt die Anzeige auf Deutsch zurück.
5. Exportiere als CSV mit UTF-8-Kodierung und Semikolon-Trennzeichen. Excel kann je nach
   Regionseinstellung stattdessen Kommas exportieren; prüfe daher die erste Zeile und den
   Trenner nach dem Export. Die Dateien müssen genau eine Kopfzeile enthalten.
6. Bewahre die Spaltennamen und vorhandenen ID-Referenzen. Pflichtfelder dürfen nicht leer sein.
   Leere Datenzeilen am Dateiende sind zu vermeiden.

## Platzhalter und Referenzen

- `PROTOTYPE_PLACEHOLDER` kennzeichnet einen noch nicht festgelegten Wert.
- `placeholder_fields` enthält die durch `|` getrennten Spaltennamen, deren Werte vorläufig sind.
  Jede Verwendung des Platzhalterwerts muss dort eingetragen sein.
- `data_status` ist `confirmed` für bestätigte Datensätze oder `prototype_placeholder`, wenn der
  Datensatz selbst offene Felder enthält.
- `NONE` bedeutet, dass ein einzelnes Feld absichtlich nicht zutrifft; es ist keine ID und kein
  Ersatz für einen noch unbekannten Wert.
- Mehrere Referenz-IDs stehen in einem Feld und werden mit `|` getrennt. Jede ID muss in der
  referenzierten Tabelle existieren.
- Die Zahlenwerte der vorhandenen Marktpreise sind vorläufige Platzhalter. Sie werden im
  Prototypmarkt angezeigt und verwendet, sind aber noch nicht als Balancing bestätigt.
- `NONE` im Preisfeld bedeutet, dass ein Datensatz nicht kaufbar ist, etwa ein Passagierauftrag.
- Provisorische Werte können bereits konkrete Zahlen oder Texte enthalten. Ihre betroffenen
  Spalten müssen trotzdem in `placeholder_fields` stehen.
- Ein angebotener Prototypauftrag darf `data_status=prototype_placeholder` haben, solange alle
  für Annahme und Auszahlung benötigten Felder konkrete Werte enthalten.
- Lore-Namen und kurze Eigenschaften in den Warren-Datensätzen orientieren sich an den Romanen;
  Reisezeit, Gefahrenstufe und andere Balancingzahlen sind keine kanonischen Fakten.
- In `warrens.csv` steuern `route_enabled` und `route_role` die aktiven Routenpunkte. Nur in
  `warren_connections.csv` explizit eingetragene Kanten sind erlaubt. `bidirectional` erzeugt eine
  Verbindung in beide Richtungen; `directed` und `overworld` gelten nur von `from_region_id` nach
  `to_region_id`.
- `economy_rules.csv` enthält konfigurierbare Reisedauer-/Vorrats-/Ereigniswerte. In `events.csv`
  ist `probability` ein Auswahlgewicht innerhalb des Ereignispools; die separate
  `travel_event_chance_percent`-Regel bestimmt, ob pro Reisetag überhaupt ein Ereignis auftritt.

Der Loader bricht den Datenbank-Import mit einer Fehlermeldung ab, wenn Pflichtspalten fehlen,
Schlüssel doppelt sind, ungültige Zahlen vorkommen oder Referenzen ins Leere zeigen.

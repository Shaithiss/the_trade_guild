# Spielsysteme — Implementierungsreferenz

Dieses Dokument beschreibt die funktionalen Grenzen der Systeme. Exakte, nicht im GDD festgelegte Zahlen sind bewusst nicht ergänzt.

## Kampagnen- und Gildenverwaltung

Verwaltet Entwicklungsstufe, wöchentliche Gildenanweisungen, Abgaben, bevorzugte Auftraggeber, gesperrte Missionen und mögliche Abwerbeversuche. Für den Prototyp kann die Gildenentwicklung zunächst auf die vorhandenen Grunddaten beschränkt werden; die vier langfristigen Stufen bleiben als Designziel erhalten.

## Stadt und Distrikte

Die Stadt ist ein Hub für Einkauf, Rekrutierung, Erholung und Verwaltung. Die drei Prototypdistrikte
sind Handelsdistrikt, Söldnerdistrikt und Wagenbauer. Missionen werden im Handelsdistrikt angezeigt
und angenommen; dort sind auch Käufe aus dem bepreisten Gegenstandskatalog möglich.

## Wirtschaft

Bucht Einnahmen und Ausgaben nachvollziehbar. Ausgaben: Löhne, Nahrung, Pferdefutter, Reparaturen, Medizin, Ausrüstung und Abgaben. Einnahmen: Missionen, Kredite und Verkauf. Kredite sind im GDD genannt, aber Konditionen und Rückzahlung sind offen.

Im Phase-3-Prototyp sind Missionanzahlungen und Gegenstandskäufe die implementierten Buchungen.
Jede Mission zahlt bei Annahme 50 % ihrer Gesamtbelohnung aus. Käufe verwenden den Goldwert in
`data/csv/items.csv`; alle Einträge mit einem Preis sind kaufbar. Geldbuchungen werden im
Kampagnenzustand protokolliert. Weitere Einnahmen und laufende Ausgaben werden erst ergänzt, wenn
ihre Regeln festgelegt sind.

## Missionen

Eine Mission enthält Auftraggeber, Fracht, Schwierigkeit, Start-/Zielbezug, Lieferzeitregel, Anzahlung und Belohnung. 50 % werden im Voraus bezahlt. Abschluss und Fehlschlag müssen die Geldbuchungen konsistent ausführen. Exakte Fristformel und Warenverlust-Berechnung siehe `OPEN_QUESTIONS.md`.

Die drei aktiven Angebote, ihre Belohnungen und ihre Fracht sind in `data/csv/missions.csv`
festgelegt. Das Dämonenangebot erfordert das Talent `demon_bending`. Fristen, Frachtmengen und
Zielregionen bleiben bis zu den entsprechenden späteren Phasen offen.

## Wagen und Pferde

Wagenzustand, Trefferpunkte, Resistenzen, Geschwindigkeit und Kapazitäten verwalten. Pferde erhöhen die Geschwindigkeit; Verletzung oder Tod senkt sie. Bei null Pferden können Wachen den Wagen ziehen. Details zu Ausdauer, Futterverbrauch, Pferdetod und Gewichtsmodifikatoren sind offen.

## Gesellschafter

Rollen, Eigenschaften, Inventar, Panik, Erfahrung, Level und persönliche Ziele abbilden. Rollen:
- Wagenlenker: Reisezeit in bestimmten Gebieten, Fluchtchance, Hinterhalt-Erkennung.
- Magier: Gewirre betreten/wechseln und Schutzschild; nimmt nicht am Kampf teil; jeder Wagen braucht einen.
- Wachen: Nah- und Fernkampf, Wagenverteidigung.

Persönlichkeit und Vorlieben sollen als Daten modelliert werden, damit Effekte erweiterbar bleiben. Konkrete Effekte nicht erfinden, wenn sie im GDD nur als Beispiel genannt sind.

## Panik und Verletzungen

Panikstufen und Schwellen exakt nach `GAME_DESIGN.md` darstellen. Panik kann in Taverne und Bordell reduziert werden. Ab 70 % können neue Eigenschaften entstehen. Verletzungen können im Kampf entstehen; permanente Verletzungen sind ab 50 % Leben möglich (die genaue Bedeutung dieser Schwelle muss geklärt werden). Behandlung erfolgt beim Heiler.

## Routen und Gewirre

Route als gerichteten Graphen modellieren. Nur explizit definierte Kanten sind befahrbar. Gewirre enthalten Durchquerungsdauer, Gefahren, Gegnertypen, magische Anforderungen, Eigenschaften, Vorteile und Ressourcen.

Oberwelt ist langsamer und vergleichsweise sicher. Magiertod beendet den Aufenthalt im Gewirr und zwingt den Wagen an die Oberfläche.

Der Phase-4-Prototyp verwendet die aktive Kette Oberwelt-Start → Telas → Imperial Warren →
Oberwelt-Ziel. Weitere vorhandene Einträge sind als nicht aktiv gekennzeichnet. Die Oberweltdauer
beträgt vorläufig drei Tage je Gewirr im Pfad, gleichmässig auf Oberweltabschnitte verteilt;
Gewirr-Durchquerungen sind mit je zwei Tagen vorläufig konfiguriert. Nicht bestätigte Werte bleiben
in den CSVs als Platzhalter markiert.

## Reiseereignisse

Unterstützte Ereigniskategorien:
- Kampf/Hinterhalt,
- Hindernis,
- Wagenereignis,
- illegaler Händler.

Ereignisse werden im Prototyp zufällig mit einer vorläufigen Chance von 20 % je Reisetag
ausgewählt; die vier Einträge haben vorläufig gleiche Gewichte. Ein ausgelöstes Ereignis pausiert
die Reise und kann bestätigt werden. Seine konkreten Auswirkungen sind noch Platzhalter; Kämpfe
und sonstige Konsequenzen gehören in spätere Phasen.
Die Zufallsquelle kann über einen Seed initialisiert werden, damit Reiseabläufe reproduzierbar
getestet werden können.

Der Vorratsverbrauch ist vorläufig ein Vorrat je Wagen und Reisetag. Ohne genügend Vorräte wird
der nächste Tag nicht fortgeschrieben. Beide Zahlenwerte sind in `data/csv/economy_rules.csv`
konfigurierbar und nicht als endgültiges Balancing bestätigt.

## Kampf

Rundenbasiert. Pro Runde kann jede Einheit eine Fähigkeit einsetzen. Positionen und Regeln zu Nah-/Fernkampf, Wagen, Flanke/Seitenwechsel, Sprunggegnern und Reihenfolge sind in `GAME_DESIGN.md` definiert. Sieg: keine Gegner leben. Flucht kostet einen Teil der Waren; dessen Umfang ist offen.

## UI und Präsentation

Stadt mit anklickbaren Distrikten. Kampf horizontal. Während des Kampfes sind Ausrüstung, Fähigkeiten, Lebenspunkte und Panik sichtbar. UI darf keine Kampf- oder Wirtschaftsregeln duplizieren.

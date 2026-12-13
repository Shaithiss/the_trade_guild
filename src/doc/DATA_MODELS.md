# Datenmodelle und Datenverträge

Die folgenden Modelle sind konzeptionelle Verträge, keine Vorgabe für konkrete Klassennamen. Die Implementierung kann Godot-`Resource`-Klassen, RefCounted-Klassen oder andere passende GDScript-Strukturen verwenden. Laufzeitinstanzen müssen von statischen Vorlagen getrennt werden.

## MissionDefinition / MissionState

**Definition**
- eindeutige ID
- Anzeigename und Missionstyp
- Auftraggeber
- Frachtdefinition und Frachtmenge
- Schwierigkeit
- Start und Ziel
- Fristtyp: exakter Tag oder spätester Tag
- Fristwert
- Gesamtbelohnung
- Anzahlungssatz (im GDD: 50 %, konfiguriert in `economy_rules.csv`)
- optionale erforderliche Fähigkeit und Fehlschlagfolge

**Laufzeitstatus**
- Status: angeboten, angenommen, unterwegs, abgeschlossen oder fehlgeschlagen
- tatsächlich verstrichene Tage
- gelieferte und verlorene Fracht
- bereits bezahlte Anzahlung
- ausstehende Auszahlung
- eindeutiger Annahmestatus gegen doppelte Annahme

Validierung: Mission darf nicht doppelt angenommen oder doppelt ausgezahlt werden.

## VehicleDefinition / VehicleState

**Definition**
- ID und Anzeigename
- maximale Wachenanzahl
- Pferdekapazität
- Elementresistenzen
- Basisgeschwindigkeit
- Geschwindigkeit in schwierigem Gelände
- maximale Trefferpunkte

**Laufzeitstatus**
- aktuelle Trefferpunkte
- aktueller Zustand/Ausrüstung
- zugeordnete Pferde
- zugeordnete Gesellschafter
- Ladungsstatus

## HorseDefinition / HorseState

Im GDD belegt: Pferde besitzen Eigenschaften; sie erhöhen Geschwindigkeit und können im Kampf beissen oder treten. Verletzte oder getötete Pferde reduzieren Reisegeschwindigkeit. Weitere Attribute wie Ausdauer und genaue Werte sind offen.

## CompanionDefinition / CompanionState

**Definition**
- ID, Name und Rolle
- Basiswerte und Fähigkeiten
- Persönlichkeitseigenschaften
- Vorlieben/Abneigungen
- berufliche Eigenschaften

**Laufzeitstatus**
- Lebenspunkte
- Panikwert 0–100
- Erfahrung und Level
- Verletzungen
- Inventar (Ausrüstung, mitgebrachte Verpflegung, gesammeltes Geld)
- persönliche Ziele und Loyalitäts-/Zufriedenheitszustand, soweit implementiert

Rollenwerte:
- Wagenlenker
- Magier
- Wache

Ein Wagen benötigt einen Magier. Der Magier nimmt nicht am Kampf teil.

## RegionDefinition (Gewirr oder Oberweltabschnitt)

- ID und Name
- Regionstyp (Oberwelt oder Gewirr), Aktivstatus und optionale Routenrolle (Start/Ziel)
- Durchquerungsdauer
- Gefahrenstufe
- Gegnertypen
- magische Anforderungen
- besondere Eigenschaften
- besondere Vorteile
- Ressourcen
- erlaubte Verbindungen zu anderen Knoten

Nur explizit konfigurierte Verbindungen sind gültig. Aktive Knoten und Verbindungen kommen aus
`warrens.csv` und `warren_connections.csv`; deaktivierte Datensätze bleiben als spätere Daten
erhalten, nehmen aber nicht an der Routenplanung teil.

## EnemyDefinition / EnemyState

Das GDD verlangt drei Gegnertypen für den Prototyp, definiert aber deren konkrete Werte und Fähigkeiten noch nicht. Das Modell soll mindestens Typ/ID, Lebenspunkte, Position und verfügbare Fähigkeiten unterstützen. Weitere Eigenschaften erst ergänzen, wenn sie im Gegnerdesign festgelegt sind.

## CombatState

- beteiligte Wachen und Gegner
- Position jeder Einheit
- aktuelle Runde
- aktive Seite bzw. Zugstatus
- Zustand: läuft, gewonnen, geflohen oder verloren
- Referenz auf Wagen und Ladung

Regeln: eine Fähigkeit je Einheit und Runde; Positionswechsel verbraucht den Zug; Nah-/Fernkampf abhängig von Position; Magier nimmt nicht teil.

## CampaignState

- gemeinsame Weltzeit / aktueller Tag, Jahreszeit und Jahr
- Geld
- Vorräte
- Ersatzteile
- Gilden-/Zweigstellenfortschritt
- aktive Missionen
- Wagen und Gesellschafter
- Gegenstandsinventar und nachvollziehbares Geldbuch

## Grundsätze

- Statische Vorlagen nicht durch Laufzeitänderungen überschreiben.
- IDs müssen stabil und eindeutig sein.
- Fehlende Daten validieren und verständliche Fehlermeldungen ausgeben.
- Keine unbelegten Pflichtfelder oder Spielregeln ergänzen.
- Prototypmissionen, Gegenstände, Distrikte, Charaktervorlagen und Wirtschaftswerte werden zentral
  über `CsvDatabase` aus `data/csv/*.csv` geladen und auf Spalten, Pflichtwerte, IDs, Zahlen und
  Referenzen geprüft. IDs sind mechanische Schlüssel; lokalisierte Namen sind Anzeigetexte.
- Bei Gegenständen bezeichnet `value` den Kaufpreis in Gold. Mit `placeholder_fields` markierte
  Zahlen sind vorläufige Prototypwerte und werden im Markt als Platzhalter gekennzeichnet.
  Gegenstände ohne gültigen numerischen Preis können nicht gekauft werden.
- Die gemeinsame Weltzeit schreitet in Phase 4 manuell in einzelnen Reisetagen fort. Vorratsbedarf,
  Reiseereignischance und Durchquerungszeiten sind konfigurierbare CSV-Werte; unbestätigte
  Prototypwerte bleiben mit `placeholder_fields` markiert.

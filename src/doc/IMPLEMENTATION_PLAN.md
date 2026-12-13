# Implementierungsplan

Die Umsetzung erfolgt in kleinen, testbaren Inkrementen. Reihenfolge priorisiert den im GDD beschriebenen Prototyp und dessen vollständigen Missionsablauf.

## Phase 0 — Projektaufnahme

- Bestehende `project.godot`, `scenes/main.tscn` und `scripts/main.gd` lesen.
- Godot-Version und aktuelle Startszene feststellen.
- Vorhandene Autoloads, Input-Mappings und Ressourcen prüfen.
- Nichts überschreiben, bevor Abhängigkeiten verstanden sind.

**Abnahme:** Projekt startet unverändert; Ist-Zustand ist dokumentiert.

## Phase 1 — Grundgerüst und Zustand

- Minimalen Kampagnenzustand mit Geld, Vorräten, Ersatzteilen und Weltzeit anlegen.
- Klare Zuständigkeiten für Gameplay und UI schaffen.
- Hauptszene als Einstieg beibehalten und bei Bedarf schrittweise erweitern.

**Abnahme:** Spiel startet und zeigt einen initialisierten Kampagnenzustand.

## Phase 2 — Daten und Personal/Wagen

- Datenmodelle für Wagen, Pferde, Gesellschafter, Missionen, Gewirre und Gegner vorbereiten.
- Einen Wagen, einen Wagenlenker, einen Magier, drei Wachen und zwei Pferde als Prototypdaten anlegen.
- Besatzung einem Wagen zuordnen und grundlegende Validierungen umsetzen.

**Abnahme:** Wagenübersicht zeigt korrekte Besatzung; ungültige Konfigurationen werden verhindert.

## Phase 3 — Stadt, Missionen und Wirtschaft

- Stadt mit drei Distrikten umsetzen.
- Missionen anzeigen und annehmen.
- 50-%-Anzahlung buchen.
- Einfache Einnahmen/Ausgaben und Belohnungsinvestition implementieren.
- Prototypangebote, Distrikte, Kaufpreise und Kampagnenstartwerte aus `data/csv/` laden.

**Abnahme:** Spieler kann eine Mission annehmen und die Geldbewegungen nachvollziehen.

## Phase 4 — Routenplanung und Reise

- Route als Graph mit Oberwelt, zwei Gewirren und Ziel abbilden.
- Nur erlaubte Gewirrverbindungen zulassen.
- Wagen tageweise entlang der Route bewegen.
- Gemeinsame Weltzeit und Pause implementieren.
- Tagesverbrauch und grundlegende Reiseereignisse einführen.

**Abnahme:** Spieler kann eine Route planen und eine Reise bis zum Ereignis oder Ziel durchführen.

**Umgesetzt:** `RouteGraph` und `TravelSystem` laden aktive Knoten sowie explizite Verbindungen
aus CSV. Der Prototyp-Pfad führt von der Oberwelt über Telas und Imperial Warren zurück zur
Oberwelt. Reisetage werden manuell einzeln fortgeschaltet; Ereignisse pausieren die Reise.
Vorratsverbrauch, Ereignischance, Ereignisgewichte und Warren-Durchquerungszeiten sind in den CSVs
konfigurierbar und als vorläufig markiert, soweit sie nicht ausdrücklich festgelegt wurden.

## Phase 5 — Kampf

- Horizontale Kampfszene.
- Wachen und Gegner mit Positionen.
- Runden- und Aktionssystem: eine Fähigkeit pro Einheit und Runde.
- Nah-/Fernkampf und Positionswechsel.
- Wagen und Ladung als schützenswerte Ziele.
- Sieg und Flucht.

**Abnahme:** Kampf kann begonnen, gewonnen oder durch Flucht verlassen werden; Kampfresultat fliesst in die Mission zurück.

## Phase 6 — Panik, Verletzungen und Tagesabschluss

- Panikwert und vier Zustandsstufen.
- Panikänderung im Kampf und Reduktion in passenden Stadteinrichtungen.
- Verletzungen und Behandlung beim Heiler.
- Tagesabschluss für Verbrauch, Reisezeit, Panik, Verletzungen und Erfahrung.

**Abnahme:** Personalzustand verändert sich nachvollziehbar und bleibt nach Kampf/Reise erhalten.

## Phase 7 — Lieferung und Prototypabschluss

- Lieferung, Fristprüfung, Warenverlust und Auszahlung integrieren.
- Geld in Verbesserungen investieren.
- Fehlerfälle prüfen: zerstörter Wagen, verlorene gesamte Fracht, Magiertod, Flucht.
- Den vollständigen Prototypablauf testen.

**Abnahme:** Alle sieben Prototypziele aus `GAME_DESIGN.md` sind spielbar.

## Arbeitsregeln pro Phase

- Nur die aktuelle Phase und notwendige Abhängigkeiten implementieren.
- Keine langfristigen Systeme wie politische Konflikte oder vollständige Gildenunabhängigkeit vorziehen.
- Jede Phase mit kurzer manueller Testliste und, wo sinnvoll, automatisierten Tests abschliessen.
- Offene Regeln nicht durch stillschweigende Annahmen ersetzen.

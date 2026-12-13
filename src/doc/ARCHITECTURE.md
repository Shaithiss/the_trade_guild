# Technische Architektur

## 1. Ziel

Die Architektur soll den Prototypumfang zuverlässig abbilden und spätere Erweiterungen ermöglichen. Spielregeln, Daten und Darstellung werden getrennt. Die Architektur ist ein Vorschlag zur Umsetzung; sie ist keine zusätzliche Gameplay-Spezifikation.

## 2. Verzeichnisverantwortung

Bestehende Projektordner bleiben bestehen. Neue Unterordner dürfen bei Bedarf ergänzt werden.

| Pfad | Verantwortung |
|---|---|
| `scenes/` | Godot-Szenen für Hauptansicht, Stadt, Wagen, Reise und Kampf |
| `scripts/` | Gameplay-Logik, Manager und wiederverwendbare GDScript-Klassen |
| `data/` | statische Definitionen für Missionen, Gewirre, Gegner, Gegenstände und Rollen |
| `ui/` | UI-Szenen und UI-spezifische Skripte |
| `assets/` | Grafiken, Audio, Fonts und sonstige Ressourcen |
| `docs/` | Design- und technische Dokumentation |
| `.github/` | Copilot-Anweisungen |

Mögliche interne Gliederung, nur bei tatsächlichem Bedarf:

```text
scripts/
├── core/
├── campaign/
├── economy/
├── personnel/
├── vehicles/
├── missions/
├── travel/
├── combat/
└── events/

scenes/
├── main.tscn
├── city/
├── branch/
├── travel/
└── combat/

data/
├── missions/
├── characters/
├── vehicles/
├── regions/
├── enemies/
└── items/

ui/
├── city/
├── mission/
├── travel/
└── combat/
```

Nicht alle Ordner müssen sofort erstellt werden. Leere Struktur ohne implementierten Nutzen vermeiden.

## 3. Verantwortungsbereiche

- **GameState/CampaignState:** Kampagnenzustand wie Geld, Weltzeit, Zweigstellenfortschritt und aktive Missionen.
- **TimeController:** gemeinsame pausierbare Weltzeit und Tagesfortschritt.
- **MissionSystem:** Annahme, Anzahlung, Fristen, Lieferstatus und Auszahlung.
- **TravelSystem:** Tagesreise, Routenfortschritt, Oberwelt/Gewirre und Reiseereignisse.
- **RouteGraph:** Knoten und erlaubte Verbindungen zwischen Oberwelt, Gewirren und Ziel.
- **VehicleSystem:** Wagenzustand, Pferde, Geschwindigkeit, Ladungsschutz und Reparaturzustand.
- **PersonnelSystem:** Gesellschafter, Rollen, Inventar, Eigenschaften, Erfahrung und Panik.
- **CombatSystem:** Kampfzustand, Initiative/Reihenfolge, Positionen, Aktionen, Sieg und Flucht.
- **EconomySystem:** Einnahmen, Ausgaben und Ressourcenbuchungen.
- **EventSystem:** Reise- und Kampagnenereignisse sowie Spielerentscheidungen.
- **UI:** zeigt Daten an und sendet Spieleraktionen an die zuständigen Systeme. Sie berechnet keine Kernregeln.

Die konkreten Klassen- und Node-Namen dürfen an den bestehenden Code angepasst werden. Keine parallelen Manager mit überlappender Verantwortung anlegen.

## 4. Datenfluss

1. UI sendet eine Spieleraktion an ein Gameplay-System.
2. Das System validiert die Aktion und ändert den Spielzustand.
3. Das System meldet Änderungen über Signale oder ein klar definiertes Ergebnis.
4. UI aktualisiert die Darstellung.
5. Bei einem wichtigen Ereignis pausiert der TimeController die Weltzeit und fordert eine Spielerentscheidung an.

## 5. Zeitmodell

Es gibt eine gemeinsame Weltzeit für alle Wagen. Zeitfortschritt sollte zentral gesteuert werden, nicht durch unabhängige Timer pro Wagen. Der Tagesabschluss verarbeitet alle aktiven Wagen konsistent: Reisefortschritt, Verbrauch, Erfahrung und andere tägliche Effekte. Bei wichtigen Ereignissen wird die Zeit angehalten.

Für den Prototyp gilt ein manuelles Tagesmodell: Jeder Reiseschritt schreibt genau einen Tag auf
der gemeinsamen Kampagnenzeit fort. Die Reise kann pausiert werden; ein wichtiges Ereignis pausiert
sie automatisch. Echtzeit-Fortschritt ist nicht implementiert.

Der vorläufige Vorratsverbrauch beträgt einen Vorrat je Wagen und Reisetag. Bei unzureichenden
Vorräten wird der Schritt ohne Zeit- oder Ressourcenänderung abgelehnt. Verbrauch und
Ereigniswerte stehen als konfigurierbare CSV-Prototypwerte in `economy_rules.csv`.

Der `RouteGraph` verwendet ausschliesslich aktive, explizit eingetragene Verbindungen.
`TravelSystem` berechnet die Oberweltdauer anhand der Zahl der Gewirre und der konfigurierten Tage
je Gewirr; Durchquerungszeiten der Gewirre kommen aus deren CSV-Datensätzen. Ereignisse werden pro
Reisetag anhand einer konfigurierten Chance zufällig ausgewählt und pausieren bis zur Bestätigung.
Ihre konkreten Folgen bleiben Platzhalter für spätere Phasen.

## 6. Datengetriebene Inhalte

Statische Prototypinhalte und Balancingwerte liegen in semikolongetrennten UTF-8-CSV-Dateien unter
`data/csv/`. `scripts/csv_database.gd` lädt die Tabellen zentral, validiert Spalten, Pflichtwerte,
eindeutige IDs, Zahlenfelder und ID-Referenzen und stellt Kopien der Datensätze für die Systeme
bereit. Mechanik und Verknüpfungen verwenden stabile IDs; Anzeigenamen bleiben lokalisierbar.

CSV-Dateien enthalten Vorlagen, keine Laufzeitstände. Spielregeln bleiben in GDScript,
Laufzeitinstanzen (z. B. Gesellschafter mit aktueller Panik und Erfahrung) bleiben getrennt von den
Vorlagen. Ungeklärte Felder werden explizit mit `PROTOTYPE_PLACEHOLDER` und
`placeholder_fields` gekennzeichnet; `NONE` kennzeichnet ein absichtlich nicht zutreffendes Feld.
Die Bearbeitungsregeln für Excel stehen in `data/csv/README.md`.

## 7. Zufall und Testbarkeit

Zufallsereignisse wie Treffer, Ladungsschaden und Verletzungen müssen über eine kontrollierbare Zufallsquelle laufen. Wo möglich, kann ein Seed für reproduzierbare Tests gesetzt werden. Kernregeln sollen ohne UI testbar sein.

## 8. Fehler- und Zustandsbehandlung

- Ungültige Aktionen müssen abgelehnt werden, ohne den Spielzustand teilweise zu verändern.
- Ressourcenverbrauch darf nicht unter null fallen, sofern keine explizite Regel dies erlaubt.
- Missionen müssen eindeutige Zustände besitzen (z. B. angenommen, unterwegs, abgeschlossen, fehlgeschlagen).
- Ein zerstörter Wagen führt gemäss GDD zum Verlust der Mission.
- Ein getöteter Magier erzwingt das Verlassen des Gewirrs.
- Verbindungen zwischen Gewirren müssen vor dem Routenwechsel validiert werden.

## 9. Speichern und Laden

Das GDD führt Speichern/Laden als offenen Punkt. Keine endgültige Speicherarchitektur oder automatische Speicherregel erfinden. Laufzeitdaten sollen dennoch so strukturiert werden, dass eine spätere Serialisierung möglich ist.

## 10. Integrationsregel

Vor neuen Autoloads, globalen Singletons oder grossen Refactorings prüfen, ob bestehende `main.gd`- und `main.tscn`-Strukturen die Funktion bereits abdecken. Kleine, reversible Schritte bevorzugen.

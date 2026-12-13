# GitHub Copilot Instructions — The Trade Guild

## Rolle und verbindliche Quellen

Du implementierst das Spiel **The Trade Guild** in diesem bestehenden Godot-Projekt. Das Game Design ist in `docs/GAME_DESIGN.md` zusammengefasst. Technische Leitplanken stehen in `docs/ARCHITECTURE.md`, Datenverträge in `docs/DATA_MODELS.md` und die Reihenfolge in `docs/IMPLEMENTATION_PLAN.md`.

1. Lies die relevanten Dokumentationsdateien, bevor du ein System implementierst oder änderst.
2. Das Game Design Document ist die fachliche Quelle der Wahrheit. Erfinde keine zusätzlichen Spielregeln, Ressourcen oder Systeme.
3. Wenn Anforderungen fehlen oder widersprüchlich sind, dokumentiere die Frage in `docs/OPEN_QUESTIONS.md`. Triff keine unmarkierte Designentscheidung.
4. Halte diese Markdown-Dokumentation aktuell, wenn sich eine bestätigte Architektur- oder Gameplay-Entscheidung ändert.

## Bestehendes Projekt respektieren

- Das Godot-Projekt liegt im Verzeichnis `src/`; `project.godot` ist die Projektdatei.
- Bestehende Dateien wie `scenes/main.tscn` und `scripts/main.gd` müssen zuerst gelesen und verstanden werden.
- Ersetze oder lösche keine bestehenden Szenen, Skripte, Ressourcen oder Projekteinstellungen ohne zwingenden Grund.
- Ändere `project.godot` nur, wenn es für eine konkrete Funktion notwendig ist.
- `.godot/` ist ein generiertes Godot-Verzeichnis und darf nicht als Quellcodebasis behandelt werden.
- Geheimnisse und lokale Konfigurationen aus `.env` niemals in Quellcode, Logs, Dokumentation oder Git eintragen.

## Godot- und GDScript-Regeln

- Verwende die im Projekt konfigurierte Godot-Version und deren API. Prüfe `project.godot`, bevor du versionsabhängige Funktionen nutzt.
- Schreibe idiomatisches, typisiertes GDScript, wo Typen sinnvoll bestimmbar sind.
- Verwende `class_name` nur für bewusst global verfügbare Klassen.
- Nutze Szenen für wiederverwendbare Spielobjekte und Nodes für Verhalten/Präsentation.
- Trenne Spielzustand und Regeln von UI und Darstellung.
- Vermeide übergrosse Skripte, versteckte Abhängigkeiten und unnötige Autoloads.
- Verwende Signale für lose gekoppelte Ereigniskommunikation.
- Nutze `Resource`-Klassen oder klar strukturierte Datenressourcen für statische Spieldaten, wenn das zum Projekt passt.
- Keine externen Plugins oder Add-ons hinzufügen, ohne den Bedarf zu begründen und die Zustimmung abzuwarten.
- Keine Platzhalterimplementierung als fertig deklarieren. TODOs müssen konkret und nachvollziehbar sein.

## Architekturprinzipien

- Gameplay-Systeme sollen unabhängig von UI-Szenen testbar sein.
- UI löst Aktionen aus und zeigt Zustand an; sie soll Spielregeln nicht selbst besitzen.
- Zeit, Reisen, Missionen, Kampf, Wirtschaft und Personalzustand müssen nachvollziehbare Zuständigkeiten haben.
- Verwende eine einzige gemeinsame Weltzeit für alle Wagen. Wichtige Ereignisse pausieren die Zeit und geben dem Spieler Gelegenheit zu reagieren.
- Zufallsereignisse müssen über eine kontrollierbare Zufallsquelle laufen, damit Tests reproduzierbar bleiben können.
- Balancing-Werte gehören nach Möglichkeit in Daten und nicht als verstreute Magic Numbers in Skripte.
- Vermeide vorzeitige Komplexität. Implementiere zuerst den beschriebenen Prototypumfang.

## Arbeitsweise

Bei jeder Aufgabe:

1. Prüfe die bestehenden Dateien und den aktuellen Projektzustand.
2. Nenne kurz, welche Szenen, Skripte und Daten betroffen sind.
3. Implementiere eine kleine, in sich geschlossene Änderung.
4. Prüfe GDScript-Syntax, Node-Pfade, Signalverbindungen und Ressourcenpfade.
5. Führe verfügbare Godot-Validierungen oder Tests aus. Behaupte keine erfolgreiche Ausführung, wenn sie nicht ausgeführt wurde.
6. Aktualisiere passende Dokumentation.
7. Fasse geänderte Dateien, Verhalten, Tests und offene Punkte zusammen.

## Tests und Codeabdeckung

- Lege automatisierte Godot-Tests unter `tests/` ab und verwende vorhandene Testwerkzeuge. Füge keine externen Plugins ohne Zustimmung hinzu.
- Schreibe für jede neue oder geänderte Produktionsfunktion mindestens einen fokussierten Test; prüfe zusätzlich relevante Signal- und Szenenverbindungen.
- Halte die gemessene Zeilenabdeckung des produktiven GDScripts bei mindestens 70 %. Tests und generierte Dateien unter `.godot/` zählen nicht zum Produktivcode; schliesse keine Produktionsdateien aus, um den Wert zu erhöhen.
- Führe die Tests mit `godot --headless --path src --script res://tests/run_tests.gd` vom Repository-Stamm aus. Falls Godot oder ein Coverage-Werkzeug nicht verfügbar ist, melde die fehlende Validierung ausdrücklich und behaupte nicht, die Abdeckung sei erreicht.

## Prototyp-Priorität

Der Prototyp umfasst:
- eine Stadt mit drei Distrikten,
- einen Wagen,
- einen Wagenlenker, einen Magier und drei Wachen,
- zwei Pferde,
- zwei unterschiedliche Gewirre und eine Oberwelt-Route,
- drei Gegnertypen und drei Missionstypen,
- ein einfaches Wirtschaftssystem,
- Panik- und Verletzungssystem,
- rundenbasiertes Kampfsystem,
- einfaches Routenplanungssystem.

Der Prototyp muss den vollständigen Missionsablauf von der Annahme bis zur Investition der Belohnung spielbar machen.

## Nicht tun

- Keine nicht dokumentierten Features als verbindliche Spielmechanik einbauen.
- Keine Darkest-Dungeon-Inhalte, Grafiken oder Assets kopieren. Die Referenz beschreibt Stimmung, Präsentation und Genregefühl.
- Keine grossflächige Umstrukturierung ohne Notwendigkeit.
- Keine Daten oder Spielstände durch Testläufe überschreiben.
- Keine Änderungen an `.env` oder geheimen Konfigurationen.

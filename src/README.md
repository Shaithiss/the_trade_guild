# The Trade Guild

Godot-Projekt für ein düsteres 2D-Fantasy-Handels- und Taktikspiel. Der Spieler leitet eine Zweigstelle der Tyrgalle-Handelsgilde, organisiert Liefermissionen, stellt Wagenbesatzungen zusammen, plant Routen durch die Oberwelt und magische Gewirre und schützt Ladung sowie Personal in rundenbasierten Kämpfen.

## Projektumgebung

- Engine: Godot
- Sprache: GDScript
- Editor: Visual Studio Code
- Godot-Projektdatei: `project.godot`
- Hauptszene: `scenes/main.tscn`
- Einstiegsskript: `scripts/main.gd`

## Projektstruktur

```text
src/
├── .github/
│   ├── copilot-instructions.md
│   └── instructions/
├── assets/
├── data/
├── docs/
├── scenes/
│   └── main.tscn
├── scripts/
│   └── main.gd
├── ui/
├── project.godot
└── README.md
```

Die vorhandenen Verzeichnisse `assets`, `data`, `scenes`, `scripts` und `ui` sollen weiterverwendet werden. Copilot darf bestehende Dateien nicht ohne Prüfung ersetzen.

## Dokumentation

- [Game Design](docs/GAME_DESIGN.md)
- [Architektur](docs/ARCHITECTURE.md)
- [Spielsysteme](docs/GAME_SYSTEMS.md)
- [Datenmodelle](docs/DATA_MODELS.md)
- [UI/UX](docs/UI_UX.md)
- [Implementierungsplan](docs/IMPLEMENTATION_PLAN.md)
- [Offene Designentscheidungen](docs/OPEN_QUESTIONS.md)
- [Copilot-Arbeitsanweisungen](.github/copilot-instructions.md)

## Prototyp-Ziel

Der erste spielbare Prototyp soll den vollständigen Kernablauf beweisen: Mission annehmen, Besatzung und Ausrüstung vorbereiten, Route planen, reisen, Ereignisse und Kämpfe bewältigen, Lieferung abschliessen und Belohnung in Verbesserungen investieren.

## Entwicklungsregel

Nicht spezifizierte Werte und Regeln dürfen nicht stillschweigend als endgültiges Game Design behandelt werden. Solche Punkte sind in `docs/OPEN_QUESTIONS.md` zu dokumentieren und für den Prototyp nur nach einer expliziten, klar gekennzeichneten Übergangsentscheidung zu implementieren.

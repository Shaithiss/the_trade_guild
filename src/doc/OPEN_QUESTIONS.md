# Offene Designentscheidungen

Diese Punkte sind im Game Design Document ausdrücklich offen oder für eine eindeutige Implementierung nicht ausreichend präzisiert. Copilot darf sie nicht eigenmächtig als endgültige Regeln festlegen.

## Im GDD ausdrücklich als offen markiert

1. **Niederlage und Tod:** Was passiert, wenn Gesellschafter sterben?
2. **Verletzungen:** Welche langfristigen Folgen haben sie?
3. **Erschöpfung:** Wie wirkt sich lange Reisezeit aus?
4. **Vorräte:** Wie lange kann eine Gruppe ohne Nachschub reisen?
5. **Pferde:** Wie funktionieren Ausdauer, Verletzung und Tod?
6. **Wagengewicht:** Wie beeinflusst Ladung Geschwindigkeit und Verbrauch?
7. **Gegnerverhalten:** Wie unterscheiden sich Gegner taktisch?
8. **Ereignisse:** Welche Ereignisse gibt es ausserhalb von Kämpfen?
9. **Schwierigkeitskurve:** Wie steigt die Herausforderung?
10. **Speichern und Laden:** Wann kann der Spieler speichern?
11. **Spielende:** Was bedeutet es konkret, die eigene Gilde zu gründen?

## Zusätzliche Präzisierungen für die Implementierung

12. **Prototyp-Stadt:** Welche drei Distrikte gehören in die erste Version?
13. **Prototyp-Gewirre:** Welche zwei Gewirre werden umgesetzt und welche konkreten Werte/Verbindungen besitzen sie?
14. **Gegner:** Welche drei Gegnertypen sind im Prototyp enthalten und welche Werte/Fähigkeiten haben sie?
15. **Missionstypen:** Welche drei Missionstypen und Frachten werden konkret verwendet?
16. **Fristformel:** Wie genau wird die Tabelle auf Seite 10 angewendet? Bedeutet „±1 Tag“ eine Abweichung von einem Tag vor oder nach dem Termin? Wie wird eine frühere Ankunft bei exakter Frist bewertet?
17. **Warenverlust:** Wie wird Teilverlust in die Auszahlung eingerechnet und wie wird der zurückzulassende Anteil bei Flucht bestimmt?
18. **Wagen-Schwellen:** Was gilt bei weniger als 20 % Wagen-LP? Sind die angegebenen Schwellen kumulativ oder jeweils eigenständige Bereiche?
19. **Permanente Verletzung:** Die Formulierung „Ab 50 % Leben“ ist mehrdeutig. Bezieht sie sich auf aktuelle Lebenspunkte oder erlittenen Schaden?
20. **Panik:** Wie stark steigt Panik durch konkrete Ereignisse und wie schnell sinkt sie in Erholungseinrichtungen?
21. **Erfahrung:** Wie viel Erfahrung wird pro Missionstag vergeben und wie funktionieren Levelkurve/Spezialisierungen?
22. **Weltzeit:** Wie schnell läuft Zeit zwischen Tagesabschlüssen? Das GDD beschreibt lineare, pausierbare Zeit und Tagesphasen, aber keine Echtzeitgeschwindigkeit.
23. **Gildenanweisungen:** Welche konkreten wöchentlichen Effekte und Abgabenwerte gelten?
24. **Kredite:** Welche Zinsen, Rückzahlungsfristen und Folgen bei Nichtzahlung gelten?
25. **Kampagnenstart:** Mit wie viel Geld, Vorräten und Ersatzteilen sowie an welchem Welt-Tag beginnt eine neue Kampagne? Phase 1 verwendet vorläufig zentral definierte `PROTOTYPE_PLACEHOLDER`-Werte (0 Geld, 0 Vorräte, 0 Ersatzteile, Tag 1); diese sind keine kanonischen Startwerte und müssen vor der Wirtschaftssimulation festgelegt werden.
26. **Wagenkapazitäten:** Wie viele Wachen und Pferde kann der Prototyp-Wagen tatsächlich aufnehmen? Die Besatzungsübersicht verwendet vorläufig `PROTOTYPE_PLACEHOLDER`-Kapazitäten von drei Wachen und zwei Pferden; sie sind keine kanonischen Fahrzeugwerte.

## Umgang mit offenen Punkten

- Für den Prototyp nur Werte verwenden, die für einen Test ausdrücklich festgelegt wurden.
- Temporäre Platzhalter als `PROTOTYPE_PLACEHOLDER` kennzeichnen und zentral in Daten halten.
- Keine Platzhalter als kanonisches Game Design dokumentieren.
- Sobald eine Frage entschieden ist, diese Datei aktualisieren und die betroffenen Abschnitte in `GAME_DESIGN.md`, `DATA_MODELS.md` und/oder `GAME_SYSTEMS.md` angleichen.

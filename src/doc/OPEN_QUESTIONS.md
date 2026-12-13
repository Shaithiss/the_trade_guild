# Offene Designentscheidungen

Diese Punkte sind im Game Design Document ausdrücklich offen oder für eine eindeutige Implementierung nicht ausreichend präzisiert. Copilot darf sie nicht eigenmächtig als endgültige Regeln festlegen.

## Für Phase 3 festgelegt

12. **Prototyp-Stadt:** Handelsdistrikt, Söldnerdistrikt und Wagenbauer.
15. **Prototypmissionen:** Transport von Weizen (50 Gold), Transport eines eingefangenen niederen
    Dämons (200 Gold; Magier benötigt „Dämonen Bändigen“) und Beförderung eines menschlichen
    Gildenmitglieds (100 Gold; Prestigeverlust bei Fehlschlag). Die Angebote stehen in
    `data/csv/missions.csv`.
25. **Kampagnenstart:** 100 Gold, 20 Vorräte, 5 Ersatzteile; 12. Frühling, 923. Jahr von Brands
    Schlaf. Die Jahreszeiten dauern je 20 Tage. Die Werte stehen in `data/csv/economy_rules.csv`.
27. **Käufe und Investitionen:** Käufe aus `data/csv/items.csv` sind im Handelsdistrikt verfügbar.
    `value` bezeichnet den Kaufpreis in Gold. Die aus dem bestehenden Prototyp übernommenen
    Zahlenwerte sind weiterhin ausdrücklich vorläufige Platzhalter und im Markt gekennzeichnet;
    Gegenstände ohne numerischen Preis sind nicht kaufbar. Die konkreten Preise sind noch nicht
    als Balancing bestätigt.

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

13. **Prototyp-Gewirre:** Welche zwei Gewirre werden umgesetzt und welche konkreten Werte/Verbindungen besitzen sie?
14. **Gegner:** Welche drei Gegnertypen sind im Prototyp enthalten und welche Werte/Fähigkeiten haben sie?
16. **Fristformel:** Wie genau wird die Tabelle auf Seite 10 angewendet? Bedeutet „±1 Tag“ eine Abweichung von einem Tag vor oder nach dem Termin? Wie wird eine frühere Ankunft bei exakter Frist bewertet?
17. **Warenverlust:** Wie wird Teilverlust in die Auszahlung eingerechnet und wie wird der zurückzulassende Anteil bei Flucht bestimmt?
18. **Wagen-Schwellen:** Was gilt bei weniger als 20 % Wagen-LP? Sind die angegebenen Schwellen kumulativ oder jeweils eigenständige Bereiche?
19. **Permanente Verletzung:** Die Formulierung „Ab 50 % Leben“ ist mehrdeutig. Bezieht sie sich auf aktuelle Lebenspunkte oder erlittenen Schaden?
20. **Panik:** Wie stark steigt Panik durch konkrete Ereignisse und wie schnell sinkt sie in Erholungseinrichtungen?
21. **Erfahrung:** Wie viel Erfahrung wird pro Missionstag vergeben und wie funktionieren Levelkurve/Spezialisierungen?
22. **Weltzeit:** Wie schnell läuft Zeit zwischen Tagesabschlüssen? Das GDD beschreibt lineare, pausierbare Zeit und Tagesphasen, aber keine Echtzeitgeschwindigkeit.
23. **Gildenanweisungen:** Welche konkreten wöchentlichen Effekte und Abgabenwerte gelten?
24. **Kredite:** Welche Zinsen, Rückzahlungsfristen und Folgen bei Nichtzahlung gelten?
26. **Wagenkapazitäten:** Wie viele Wachen und Pferde kann der Prototyp-Wagen tatsächlich aufnehmen? Die Besatzungsübersicht verwendet vorläufig `PROTOTYPE_PLACEHOLDER`-Kapazitäten von drei Wachen und zwei Pferden; sie sind keine kanonischen Fahrzeugwerte.
28. **Beförderungsmissionen:** Wie wird Prestige gemessen und wie hoch ist der Prestigeverlust bei einem Fehlschlag?
29. **Missionstermine und Routen:** Welche Liefermengen, Fristen und Zielregionen erhalten die drei Phase-3-Prototypmissionen? Diese Angaben werden für Reise und Lieferung benötigt und sind bis zu den entsprechenden Phasen zurückgestellt.

## Umgang mit offenen Punkten

- Für den Prototyp nur Werte verwenden, die für einen Test ausdrücklich festgelegt wurden.
- Temporäre Platzhalter als `PROTOTYPE_PLACEHOLDER` kennzeichnen und zentral in Daten halten.
- Keine Platzhalter als kanonisches Game Design dokumentieren.
- Sobald eine Frage entschieden ist, diese Datei aktualisieren und die betroffenen Abschnitte in `GAME_DESIGN.md`, `DATA_MODELS.md` und/oder `GAME_SYSTEMS.md` angleichen.

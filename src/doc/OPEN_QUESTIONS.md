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

## Für Phase 4 festgelegt

13. **Prototyp-Route:** Aktiver Pfad ist Oberwelt-Start → Telas → Imperial Warren →
    Oberwelt-Ziel. Zusätzliche Datensätze können in den CSVs inaktiv verbleiben und später
    aktiviert werden.
22. **Weltzeit:** Der Prototyp schreitet manuell mit einem Reisetag pro Aktion fort. Ein
    Echtzeitmodus ist zurückgestellt.

### Vorläufige, konfigurierbare Reiseannahmen

- Oberwelt: insgesamt drei Tage je Gewirr im Pfad, gleichmässig auf Oberweltabschnitte verteilt.
- Gewirr: zwei Durchquerungstage je aktivem Gewirr.
- Vorräte: ein Vorrat je Wagen und Reisetag; ohne ausreichenden Vorrat bleibt Weltzeit unverändert
  und die Reise pausiert.
- Ereignisse: 20 % Chance je Reisetag; die vier CSV-Ereignisse haben gleiche Auswahlgewichte.
- Die Reiseannahmen sind technische Prototypwerte, keine bestätigten Balancingregeln. Sie können
  in `data/csv/economy_rules.csv`, `warrens.csv` und `events.csv` geändert werden.

## Für die CSV-Vervollständigung festgelegt

- Die 13 CSV-Dateien dürfen belegbare Inhalte aus allen zehn Bänden des *Malazan Book of the
  Fallen* verwenden; Handlungsspoiler sind erlaubt.
- Spielwerte, die sich nicht aus den Romanen ableiten lassen, werden als vorläufige
  Prototypwerte geführt und in `placeholder_fields` markiert. Bestehende bestätigte
  Spielmechaniken und die Zahl der aktiven Prototypangebote bleiben unverändert.
- `deadline_day` in den Missionsvorlagen wird vorläufig als Reisetage ab Missionsannahme
  interpretiert; eine endgültige Fristberechnung ist noch nicht implementiert.
- Ein Passagier ohne Kaufpreis erhält `NONE` im Preisfeld und ist dadurch nicht im Markt kaufbar.

## Im GDD ausdrücklich als offen markiert

1. **Niederlage und Tod:** Was passiert, wenn Gesellschafter sterben?
2. **Verletzungen:** Welche langfristigen Folgen haben sie?
3. **Erschöpfung:** Wie wirkt sich lange Reisezeit aus?
4. **Vorräte:** Wie lange kann eine Gruppe ohne Nachschub reisen?
5. **Pferde:** Wie funktionieren Ausdauer, Verletzung und Tod?
6. **Wagengewicht:** Wie beeinflusst Ladung Geschwindigkeit und Verbrauch?
7. **Gegnerverhalten:** Wie unterscheiden sich Gegner taktisch? Die CSVs enthalten vorläufig
   Eleint, Wegelagerer und T'lan Imass mit prototypischen Fähigkeiten und Lebenspunkten; konkrete
   Kampfregeln bleiben offen.
8. **Ereignisse:** Welche Ereignisse gibt es ausserhalb von Kämpfen?
9. **Schwierigkeitskurve:** Wie steigt die Herausforderung?
10. **Speichern und Laden:** Wann kann der Spieler speichern?
11. **Spielende:** Was bedeutet es konkret, die eigene Gilde zu gründen?

## Zusätzliche Präzisierungen für die Implementierung

14. **Gegner:** Die Prototypdatensätze verwenden Eleint, Wegelagerer und T'lan Imass. Ihre Werte
    und Fähigkeiten in `enemies.csv` sind vorläufig und müssen noch im Kampfsystem abgestimmt werden.
16. **Fristformel:** Wie genau wird die Tabelle auf Seite 10 angewendet? Bedeutet „±1 Tag“ eine Abweichung von einem Tag vor oder nach dem Termin? Wie wird eine frühere Ankunft bei exakter Frist bewertet?
17. **Warenverlust:** Wie wird Teilverlust in die Auszahlung eingerechnet und wie wird der zurückzulassende Anteil bei Flucht bestimmt?
18. **Wagen-Schwellen:** Was gilt bei weniger als 20 % Wagen-LP? Sind die angegebenen Schwellen kumulativ oder jeweils eigenständige Bereiche?
19. **Permanente Verletzung:** Die Formulierung „Ab 50 % Leben“ ist mehrdeutig. Bezieht sie sich auf aktuelle Lebenspunkte oder erlittenen Schaden?
20. **Panik:** Wie stark steigt Panik durch konkrete Ereignisse und wie schnell sinkt sie in Erholungseinrichtungen?
21. **Erfahrung:** Wie viel Erfahrung wird pro Missionstag vergeben und wie funktionieren Levelkurve/Spezialisierungen?
23. **Gildenanweisungen:** Welche konkreten wöchentlichen Effekte und Abgabenwerte gelten?
24. **Kredite:** Welche Zinsen, Rückzahlungsfristen und Folgen bei Nichtzahlung gelten?
26. **Wagenkapazitäten:** Wie viele Wachen und Pferde kann der Prototyp-Wagen tatsächlich aufnehmen? In `vehicles.csv` stehen vorläufig drei Wachen und zwei Pferde; diese sind keine kanonischen Fahrzeugwerte.
28. **Beförderungsmissionen:** Wie wird Prestige gemessen? `missions.csv` verwendet vorläufig zehn Prestigeverlust bei Fehlschlag; ein Prestigesystem ist nicht implementiert.
29. **Missionstermine und Routen:** Die Prototypmissionen haben vorläufige Liefermengen, Fristen und Zielregionen in `missions.csv`. `deadline_day` zählt derzeit Reisetage ab Annahme; die endgültige Berechnung ist offen.
30. **Reiseereignisse:** Welche konkreten Auswirkungen und Spielerentscheidungen haben Hindernisse, Wagenereignisse und Händler? Die Beschreibungen in `events.csv` sind vorläufig; das Reisesystem pausiert derzeit nur und führt die Effekte nicht aus.

## Umgang mit offenen Punkten

- Für den Prototyp nur Werte verwenden, die für einen Test ausdrücklich festgelegt wurden.
- Temporäre Platzhalter als `PROTOTYPE_PLACEHOLDER` kennzeichnen und zentral in Daten halten.
- Keine Platzhalter als kanonisches Game Design dokumentieren.
- Sobald eine Frage entschieden ist, diese Datei aktualisieren und die betroffenen Abschnitte in `GAME_DESIGN.md`, `DATA_MODELS.md` und/oder `GAME_SYSTEMS.md` angleichen.

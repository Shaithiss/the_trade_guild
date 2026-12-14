# Game Design — The Trade Guild

## 1. Spielprämisse

Der Spieler leitet eine Zweigstelle der Tyrgalle-Handelsgilde. Er organisiert Handelsmissionen und transportiert Waren mit speziell ausgestatteten Wagen durch eine gefährliche Fantasy-Welt. Langfristiges Ziel ist, die Zweigstelle zu einer bedeutenden Handelsorganisation auszubauen, sich von der Tyrgalle-Handelsgilde loszusagen und eine eigene Gilde zu gründen.

**Genre und Präsentation:** düsteres 2D-Fantasy-Spiel im realistischen Comic-Stil. Darkest Dungeon dient als Referenz für Stimmung, Charakterdarstellung und rundenbasierte Kämpfe, nicht als zu kopierende Vorlage.

## 2. Zentrale Spielschleife

Das Spiel hat zwei miteinander verbundene Ebenen:

- **Verwaltung und Einkauf:** Geld ausgeben, Personal und Wagen verwalten, Missionen annehmen, Ausrüstung beschaffen und Routen vorbereiten.
- **Missionen und Kämpfe:** Wagen reisen tageweise entlang individuell geplanter Routen. Ereignisse können eintreten und Kämpfe auslösen.

Alle Wagen teilen eine gemeinsame lineare Weltzeit. Die Zeit kann jederzeit angehalten werden. Bei wichtigen Ereignissen wird sie automatisch pausiert, damit der Spieler reagieren kann.

### Missionsablauf

1. Tagesplanung: Wagen, Vorräte, Besatzung und Route prüfen.
2. Reisephase: Wagen bewegen sich entlang der geplanten Route.
3. Ereignisphase: Entscheidungen zu Hinterhalten, Verletzungen, Händlern oder Situationen treffen.
4. Kampfphase: Zeit pausiert; Kampf bestreiten oder fliehen.
5. Tagesabschluss: Verbrauch, Reisezeit, Panik, Verletzungen und Fortschritt berechnen.
6. Nächster Tag: Route und Strategie können angepasst werden.

## 3. Gilde und Zweigstelle

Die Gilde gibt jede Woche neue Anweisungen. Diese können Abgaben verändern, Auftraggeber bevorzugen, Handelsgeschäfte sperren oder versuchen, Gesellschafter abzuwerben.

Die Zweigstelle dient dazu, Missionen anzunehmen, Routen zu planen und Wagen mit Gesellschaftern auszustatten. Nicht eingesetztes Personal kann sich dort ausruhen; die Erholung ist schlechter als in der Stadt.

### Entwicklungsstufen

1. **Abhängige Zweigstelle:** Aufträge von Tyrgalle, Abgaben und begrenzte Entscheidungsfreiheit.
2. **Eigenständige Zweigstelle:** mehrere Wagen, erfahrenes Personal und eigene Handelsverträge.
3. **Einflussreiche Handelsorganisation:** politische und wirtschaftliche Konflikte; Wagen können von anderen Zweigstellen angegriffen werden.
4. **Eigene Gilde:** genügend Kapital, Personal, Einfluss und Handelsverbindungen, um sich von Tyrgalle loszusagen. Dies ist das langfristige Spielziel.

## 4. Stadt und Wirtschaft

In der Stadt können Ausrüstung, Wagen und Personal gekauft beziehungsweise angeworben werden. Personal kann in Einrichtungen Erholung finden. Tavernen und Bordelle haben begrenzte Plätze. Erschöpfte und verletzte Pferde müssen versorgt werden.

| Distrikt/Gebäude | Funktion |
|---|---|
| Handelsdistrikt | Missionen annehmen |
| Söldnerdistrikt | Gesellschafter rekrutieren |
| Schmied | Waffen und Rüstungen kaufen und verkaufen |
| Stallungen | Pferde kaufen und versorgen |
| Wagenbauer | Wagen reparieren und verbessern |
| Taverne | Panik reduzieren |
| Bordell | Panik reduzieren |
| Heiler | Verletzungen behandeln |
| Gildenverwaltung | Missionen, Gesellschafter und Zweigstelle verwalten |

Die drei Distrikte des Prototyps sind der Handelsdistrikt, der Söldnerdistrikt und der Wagenbauer.
Im Handelsdistrikt werden Missionen angenommen und Käufe aus dem Gegenstandskatalog getätigt.

### Ausgaben

Löhne, Verpflegung, Pferdefutter, Reparaturen, Medizin, Ausrüstung und Abgaben.

### Einnahmen

Gewinne aus erfolgreichen Missionen, Kredite von Banken und Verkauf gefundener Ausrüstung.

## 5. Wagen und Besatzung

Wagen besitzen:
- Kapazität für Wachen,
- Anzahl anschliessbarer Pferde; jedes Pferd erhöht die Geschwindigkeit,
- elementare Resistenzen,
- Basisgeschwindigkeit und Geschwindigkeit in schwierigem Gelände,
- Trefferpunkte.

Wird ein Wagen zerstört, ist die Mission verloren. Verletzte oder getötete Pferde verringern die Reisegeschwindigkeit. Sind keine Pferde mehr vorhanden, können Wachen den Wagen ziehen. Wird der Wagenlenker arbeitsunfähig, kann der Wagen im Kampf unkontrollierbar werden. Werden Wachen zu weit vom Wagen entfernt positioniert, ist die Ladung ungeschützt.

### Wagenzustand und Ladungsrisiko

Bei Treffern auf den Wagen gelten folgende im GDD genannte Schwellen:

| Wagen-LP | Chance auf Ladungsverlust pro Treffer | Chance, dass Magier verletzt wird |
|---|---:|---:|
| ab 70 % | 20 % | nicht angegeben |
| ab 50 % | 50 % | 20 % |
| ab 20 % | 70 % | 50 % |

Ein Angriff von vorne kann Pferde verletzen oder töten. Das GDD spezifiziert nicht, wie die Schwellen unter 20 % genau behandelt werden; siehe `OPEN_QUESTIONS.md`.

## 6. Gesellschafter

Gesellschafter haben ein Inventar aus angelegter Ausrüstung, mitgebrachter Verpflegung und gesammeltem Geld. Jeder besitzt individuelle Eigenschaften, Ziele und Verhaltensmuster. Beispiele: höhere Gewinnbeteiligung, Loyalität bei regelmässiger Erholung, Auszahlung nach einer Anzahl erfolgreicher Missionen oder mögliche Sabotage, wenn persönliche Ziele ignoriert werden.

### Eigenschaftsgruppen

- **Persönlichkeit:** ängstlich, gierig, mutig, loyal, arrogant.
- **Vorlieben/Abneigungen:** hasst Drachen, fürchtet Feuer, liebt Gold, mag bestimmte Gewirre nicht.
- **Berufliche Eigenschaften:** erfahrener Wagenlenker, begabter Heiler, hervorragender Bogenschütze, Dämonenspezialist.

Ein ängstlicher Gesellschafter kann beispielsweise weniger Panik aufbauen, wenn ein mutiger Charakter ihn begleitet. Manche Gesellschafter verlassen die Gilde, wenn sie eine bestimmte Geldsumme angesammelt haben.

### Panik

Panik steigt während Kämpfen und kann in der Stadt, beispielsweise in Tavernen oder Bordellen, reduziert werden.

| Panik | Zustand | Wirkung laut GDD |
|---|---|---|
| 0–39 % | Stabil | keine negativen Auswirkungen |
| 40–69 % | Nervös | leichte Nachteile bei bestimmten Fähigkeiten |
| 70–89 % | Panisch | höhere Wahrscheinlichkeit für Fehlverhalten, Flucht oder Befehlsverweigerung |
| 90–100 % | Zusammenbruch | kann kampfunfähig werden, fliehen oder langfristige Folgen erleiden |

Ab 70 % Panik können neue Eigenschaften entstehen, etwa Traumata oder besondere Fähigkeiten.

### Erfahrung und Rollen

Gesellschafter erhalten für jeden absolvierten Missionstag Erfahrung. Bei Levelaufstiegen können sie sich spezialisieren und Fähigkeiten ausbilden.

- **Wagenlenker:** reduziert Reisezeit in bestimmten Gebieten, erhöht Fluchtchance und kann Hinterhalte erkennen.
- **Magier:** ermöglicht Wechsel in Gewirre; nicht jeder Magier kann jedes Gewirr betreten. Hochmagier können alle Gewirre betreten, sind aber selten und teuer. Magier können Schutzschilde erzeugen, welche Hinterhaltchancen senken oder Gegnerresistenzen reduzieren. Der Magier nimmt nicht am Kampf teil. Jeder Wagen benötigt einen Magier.
- **Wachen:** verteidigen den Wagen und können Nah- sowie Fernkampf einsetzen.

## 7. Missionen und Lieferungen

Missionen unterscheiden sich nach Schwierigkeit und Lieferzeitfenster. Auftraggeber können Armeen, bekannte Figuren, Städte oder andere Gilden sein. Waren reichen von Getreide und Nahrung bis zu gefährlichen Gütern wie Dämonengefängnissen; solche Fracht benötigt einen Magier mit passender Kontrollfähigkeit.

Jeder Auftrag wird zu 50 % vorausbezahlt. Wird der Wagen zerstört oder gehen alle Waren verloren, muss die Anzahlung zurückgezahlt werden. Bei nicht vollständig erfüllten Lieferungen gibt es abhängig von Verspätung und Warenverlust finanzielle Strafen. Perfekte und termingenaue Ablieferung kann einen Bonus bringen.

Die drei Prototypangebote sind in `data/csv/missions.csv` festgelegt:

- Transport von Weizen: 50 Gold Belohnung, keine Besonderheiten.
- Transport eines eingefangenen niederen Dämons: 200 Gold Belohnung; der Magier muss
  „Dämonen Bändigen“ beherrschen. Der Prototyp-Magier besitzt dieses Talent.
- Beförderung eines menschlichen Gildenmitglieds: 100 Gold Belohnung; ein Fehlschlag verursacht
  Prestigeverlust. Die Höhe und Berechnung des Prestigeverlusts bleiben offen.

Die Liefermengen, Routenendpunkte, Fristen und der vorläufige Prestigeverlust stehen ebenfalls in
der CSV. Diese Werte sind Prototypannahmen, keine aus den Romanen abgeleiteten Fakten.

Die 50-%-Anzahlung wird bei Annahme als Einnahme gebucht. Preise der in der Stadt verfügbaren
Gegenstände stehen in `data/csv/items.csv`; ein ausgefüllter `value`-Wert ist der Kaufpreis in Gold.
Alle Gegenstandseinträge mit einem Preis können im Handelsdistrikt gekauft werden.

Es gibt:
- Aufträge mit einem exakten Liefertag,
- Aufträge mit einem spätesten Liefertag.

Laut GDD sind 60 % der Missionen späteste Frist und 40 % exakte Frist. Bei einer eingehaltenen spätesten Frist wird die volle Auszahlung gewährt.

### Zeitfenster-Regel

Das GDD nennt folgende Auszahlungen beziehungsweise Rückzahlungen bei Abweichung:

| Abweichung von der Frist | Regel |
|---|---|
| mehr als 8 Tage | 20 % der Anzahlung zurückzahlen |
| 5–7 Tage | keine zusätzliche Auszahlung |
| 2–4 Tage | 50 % der ausstehenden Auszahlung |
| ±1 Tag | 100 % der ausstehenden Auszahlung |

Die genaue mathematische Interpretation und die Behandlung von Warenverlust sind in `OPEN_QUESTIONS.md` zu klären, bevor ein endgültiges Belohnungsmodell festgelegt wird.

## 8. Routen und Reisen

Eine Route kann über die Oberwelt oder durch Gewirre führen. Die Oberwelt ist vergleichsweise sicher, aber langsam und bringt am wenigsten Geld. Für perfekte Liefertermine ist die Planung durch Gewirre wichtig.

Die Routenplanung ähnelt einem verzweigten Pfadplan wie in Slay the Spire. Gewirre sind teilweise miteinander verbunden; nicht jedes Gewirr ist von jedem anderen erreichbar. Ein Magier wird für den Wechsel benötigt. Wird der Magier getötet, verlässt der Wagen das Gewirr und reist deutlich langsamer an der Oberfläche weiter. Der Spieler kann jederzeit zur Oberfläche wechseln und an einem anderen Ort erneut in ein Gewirr einsteigen.

Jedes Gewirr besitzt eigene Durchquerungsdauer, Gefahrenstufe, Gegnertypen, magische Anforderungen, besondere Eigenschaften, Vorteile und Ressourcen. Beispiele im GDD:
- Starvald Demelain: Drachen.
- Tellann: Elder Warren des Feuers, mit den T'lan Imass verbunden.
- Hoods Weg: Zombies/Untote.
- Denul: Heilungsmöglichkeit.
- Andere Gewirre können Vorräte auffüllen oder besondere Händler bieten.

Eine Route mit nur einem Gewirr kann besonders kurz, aber schwierig sein. Eine Route über mehrere Gewirre kann sicherer, aber zeitintensiver sein.

Für Phase 4 wurde als editierbarer Prototyp-Pfad Oberwelt-Start → Telas → Imperial Warren →
Oberwelt-Ziel festgelegt. Weitere Regions- und Verbindungsdatensätze bleiben in den CSVs inaktiv,
bis sie ausdrücklich für eine Route aktiviert werden. Der Weltzeit-Schritt erfolgt zunächst
manuell tageweise; ein Echtzeitmodus ist nicht festgelegt.

### Reiseereignisse

- Gegnergruppe oder Hinterhalt: Kampf.
- Hindernis: Fähigkeit zum Umgehen nötig; sonst Route ändern oder zur Oberfläche zurückkehren.
- Wagenereignis: etwa Radbruch oder Verschwinden eines Gesellschafters; Route kann angepasst werden.
- Illegaler Händler: Ware kann verkauft werden; Auftraggeber ist verärgert und bietet eine Zeit lang keine Aufträge an.

## 9. Kampf

Kämpfe sind rundenbasiert und an Darkest Dungeon orientiert. Jeder Gesellschafter und Gegner kann pro Runde genau eine Fähigkeit einsetzen. Beispiele sind normaler Angriff, Heilung, Positionswechsel oder Spezialfähigkeit. Der Kampf ist gewonnen, wenn keine Gegner mehr leben.

Die drei prototypischen Gegner sind ein Eleint, ein Wegelagerer und ein T'lan Imass. Ihre
Lebenspunkte und Fähigkeiten in `data/csv/enemies.csv` sind vorläufige Spielwerte.

Flucht ist möglich, dabei muss ein Teil der Waren zurückgelassen werden. Pferde mit entsprechenden Eigenschaften können im Kampf beissen oder treten.

Alle Gesellschafter reisen auf dem Wagen. Für den Kampf können sie den Wagen verlassen und vor oder hinter ihm positioniert werden. Ab 50 % Leben besteht eine Chance auf eine permanente Verletzung, die beim Heiler teuer behandelt werden muss.

### Position und Angriffsregeln

- Wachen können während ihres Zuges die Position wechseln; das kostet den gesamten Zug.
- Auf dem Wagen ist nur Fernkampf möglich, am Boden nur Nahkampf.
- Springt ein Gegner auf den Wagen, wechseln Fernkämpfer auf dem Wagen in den Nahkampfmodus.
- Gegner können Wachen oder den Wagen angreifen, wenn keine Wachen zwischen Gegner und Wagen stehen.
- Fliegende Gegner können die Wagenseite wechseln.
- Springende Gegner können auf den Wagen springen und Fernkämpfer angreifen.
- Bei normalem Kampf oder erkanntem Hinterhalt handeln zuerst die Wachen; bei einem Hinterhalt zuerst die Gegner.
- Gegner agieren von vorne (beim Wagen) nach hinten. Nur der vorderste Gegner kann im Nahkampf angreifen.
- Wachen können in beliebiger Reihenfolge agieren. Nur die vorderste Wache kann im Nahkampf angreifen.

## 10. Ressourcen

- Geld: gesamtes Geld der Gilde.
- Vorräte: werden für Reisen benötigt und täglich verbraucht.
- Ersatzteile: werden für Reparaturen unterwegs benötigt.

Der Prototyp startet mit 100 Gold, 20 Vorräten und 5 Ersatzteilen. Der Kalender beginnt am
12. Tag des Frühlings im 923. Jahr von Brands Schlaf. Jede der vier Jahreszeiten dauert 20 Tage;
ein neues Jahr beginnt im Frühling. Die Startwerte und Kalenderparameter stehen in
`data/csv/economy_rules.csv`.

## 11. Technik, Grafik und Sound

- 2D-Grafik, düsterer realistischer Comic-Look.
- Visuelle Atmosphäre je Gewirr unterschiedlich: beispielsweise feurige, waldige oder unheimliche Umgebungen.
- In Kämpfen sollen Ausrüstung, Fähigkeiten, Lebenspunkte und Panik sichtbar sein.
- Stadt und Ruhephasen: fröhlichere Musik; Kämpfe: aufregender Sound.
- Stadt über anklickbare Distrikte; Kämpfe horizontal angeordnet.
- Godot, GDScript, VS Code, GitHub; Inkscape für Grafik und Audacity für Audio.

## 12. Prototypumfang und Abnahmekriterien

Der Prototyp enthält:
- eine Stadt mit drei Distrikten,
- einen Wagen,
- einen Wagenlenker, einen Magier, drei Wachen,
- zwei Pferde,
- zwei unterschiedliche Gewirre und eine Oberwelt-Route,
- drei Gegnertypen,
- drei Missionstypen,
- einfaches Wirtschaftssystem,
- Panik- und Verletzungssystem,
- rundenbasiertes Kampfsystem,
- einfaches Routenplanungssystem.

Der Prototyp ist erfolgreich, wenn der Spieler:
1. eine Mission annehmen kann,
2. Besatzung und Ausrüstung vorbereiten kann,
3. eine Route planen kann,
4. die Reise durchführen kann,
5. Ereignisse und Kämpfe bewältigen kann,
6. die Lieferung abschliessen kann,
7. die Belohnung in Verbesserungen investieren kann.

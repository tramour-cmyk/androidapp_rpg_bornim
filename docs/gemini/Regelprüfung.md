# Regelprüfung Kampfsystem

**Datum:** 18.12.2026, 20:16 (Berliner Zeit) · **Übergabe an:** Flo

## Fragestellung
Prüfung des Kampf- und Kerbensystems rein auf Regelebene (ohne technische Umsetzung): Wo gibt es logische Brüche oder Widersprüche, was fehlt im Regelwerk und was würde das System aus Spielersicht flüssiger machen?

---

## 1. Logische Brüche & Widersprüche

- **Fernkampf im Nahkampf ohne Malus:** Laut `docs/regeln/2188-regelseite.md:77` gilt `fern_nah_ungunst` (−25), wenn ein Gegner nah steht. Im Spiel wirkt die Regel nicht (`Arena.ungunst` wird außerhalb der Tests nicht aufgerufen). Auch die **Entfernung** wird beim Schuss bisher nicht auf die Trefferchance angerechnet (`docs/PROJEKTPLAN.md:66`).
- **Volle Deckung mit „0 %“ wählbar:** Ein voll gedeckter Gegner steht aktuell mit `0 %` in der Vorschau, obwohl volle Deckung regeltechnisch bedeutet, dass man das Ziel gar nicht sieht (`docs/PROJEKTPLAN.md:66`, Rat Sokrates noch offen).
- **Waffenwechsel läuft leer:** Nach `docs/regeln/kerben.md:9, 13` kommt eine zweite Waffe nur noch aus dem Gepäck. Da kein Startgepäck eine zweite Waffe enthält, gibt es faktisch keinen Waffenwechsel (die Eingebung zum Wechsel ist deaktiviert, `docs/regeln/kerben.md:17`).
- **Asymmetrie Held vs. Gegner beim Heranrücken:** Der Held verbraucht beim Tipp auf ein entferntes Ziel notfalls **alle** Kerben zum Laufen (`docs/regeln/kerben.md:38`); Gegner halten beim Heranrücken weiter eine Kerbe fürs Tun zurück (ohne Chefwort dazu).
- **Veraltete Passagen in Regelseiten:** In `docs/regeln/2188-regelseite.md:68–75` stehen unter den gültigen 18/10/6/4 m noch die abgelösten 15/5-m-Tabellen; in `Z. 104` steht die alte Initiative-Formel vor dem Kerben-Hinweis (mit Kerben zieht erst die ganze Gruppe, dann die Gegner). In `docs/regeln/offen.md:11` weicht der Wortlaut von `raum-flucht.md` („Sackgasse“) vom Spieltext („nur per Durchbruch“) ab.

---

## 2. Was im Regelwerk noch fehlt

- **Gegenschlag auf Fernkampf & Armbrust-Unterschiede:** Beides ist auf nach „Kampf fertig“ verschoben (`docs/PROJEKTPLAN.md:65–66, 116`). Aktuell schießen Bogen und Armbrust zudem unbegrenzt ohne Munition (`docs/regeln/kerben.md:13`).
- **Sonderregeln der Gegner ohne Code-Wirkung:** Laut `docs/PROJEKTPLAN.md:227` werden u. a. `KNOCKDOWN`, `PACK_TACTICS`, `CHARGE`, `ACID`, `MARTIAL_ADVANTAGE` sowie `POISON` bei der Spinne im Spielcode nicht ausgeführt.
- **Offene Taktik-Bausteine:** In `docs/regeln/2188-regelseite.md:138–145` fehlen noch **Flanke und Rücken**, **Bodenkosten**, **Sichtlinie** und **Flächenangriffe**; ebenso „Kulisse spielt mit“ (`docs/PROJEKTPLAN.md:67`), ein generelles Merkmal „fliegt“ (`docs/regeln/offen.md:9`) und ein möglicher Malus bei „verletzt stehen“ (`docs/regeln/offen.md:12`).

---

## 3. Aus Spielersicht: Was das System flüssiger & runder macht
*(Einschätzung auf Basis der Regeln)*

- **Initiative statt reiner Gruppen-Phasen:** Dass mit Kerben pauschal erst die gesamte Heldengruppe und danach alle Gegner ziehen (`docs/regeln/2188-regelseite.md:104`), macht Fokus-Feuer übermächtig und nimmt schnellen Gegnern (z. B. Wölfen) ihre Gefährlichkeit. Eine gemischte Zugfolge (oder starke Gegner dazwischen) erhöht die Spannung spürbar.
- **Dezentes Gefahrensignal bei „Lauern“:** Dass ein Lauernder beim freien Gehen zuschlägt, ohne dass die Vorschau vorab warnt (`docs/regeln/kerben.md:38`), ist konsequent – für Spieler ohne Vorwissen aber schwer zu lesen. Ein schlichtes Gefahren-Symbol am Lauernden (ohne exakte Schadens-/Trefferrechnung) verhindert Frust, ohne zu viel zu verraten.
- **Flanke/Rücken & Fernkampf-Abzüge zeitnah nachziehen:** Erst wenn Positionierung (Flanke/Rücken, Entfernungsstufen, Nahkampf-Malus für Schützen) spürbare Vor- und Nachteile bringt, lohnt sich die taktische Ebene über das reine „In-Reichweite-Laufen“ hinaus.
- **Ein-Tipp-Fluss für den Alltag:** Dass ein zweiter Tipp auf denselben Gegner direkt auslöst (`docs/PROJEKTPLAN.md:50`), hält das Tempo hoch; zusätzlich wäre ein automatisches „Rest-Kerben beim Zugende in gemerkte Reaktion“ angenehmer als manuelles Nachklicken.

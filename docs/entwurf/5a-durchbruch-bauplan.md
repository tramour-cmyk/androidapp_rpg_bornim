# Bauplan (5a) Durchbruch und Freischlag beim Vorbeifliehen

**Ludwig, 14.12., 12:00 (Fassung 1, ungeprüft)**. Zweig `claude/project-thread-g7lsdi` ab `main` c0f03d3.

## Grundlage (Wortlaut steht in den Dateien)
- Chef 13.12., 22:05 / 22:08: Durchbruch statt Sperre; Chance aus Größe, Grundwerten oder Fähigkeiten; der Gegner bekommt einen Freischlag („Nachteil, dass du halt angegriffen wirst umsonst“). `docs/regeln/raum-flucht.md` R3.
- Chef 13.12., 16:39: Freischlag beim Vorbeifliehen, „gilt für beide Seiten“. `docs/regeln/2188-regelseite.md` 8.
- Chef 14.12., 07:24: „Durchbruch mit Freischlag gilt auch für Gegner … Eine Regel für alle.“
- Chef 08.12., 10:20 Frage 3 „ja, eigener Punkt nach Schritt 2“ auf den Vorschlag: Held flieht wie Gegner auf kürzestem freiem Weg zum Ausgang, Probe wie heute vorher; misslingt sie, bleibt er stehen, Zug weg. Voraussetzung für (5a) laut Plan 2.3 Z. 49 („Offen (i) bei (5)“).
- Offene Frage `docs/regeln/offen.md` 3: wie Freischlag und Durchbruch zusammenwirken; legt (5a) mit Vorschlag fest.
- Grundsatz: Die Ebene rechnet, das Bild zeigt nur. Kein Danebenbiss: ein Freischlag hat die üblichen Ausgänge (Treffer, Streifer, Schild, Parade, Ausweichen …).

## Heute (gelesen)
- Held: `mars.gd` `_flee` = Probe Gewandtheit gegen schnellsten Gegner (`flucht_chance`), gelingt → `outcome = "FLED"`, kein Weg. `kerbe.gd` `held_zug` FLIEHEN: alle Kerben, danach `_setzt_nach` (Regel 13: schneller naher Gegner schlägt).
- Gegner: `mars.gd` `_fort` → `ebene.fliehe` → `ebene.flucht`/`_flucht_ausgang`; Sackgasse: bleibt, Ansage bleibt (`kein_ausweg`).
- `ebene.bei_schritt` (Unterbrechung unterwegs) setzt das Spiel nirgends.
- Vorschau (6): `kerbe.gd` `rechnung` FLIEHEN liefert `chance`, `nachsetzen`, `sackgasse`; `vorschau.gd` zeigt bei Sackgasse „nur per Durchbruch“.

## Was gebaut wird
1. **Held flieht mit Weg** (mit Ebene; ohne Ebene wie heute). Probe wie heute. Gelingt sie, geht die Ebene den Weg zum Ausgang (`fliehe`); `FLED` erst, wenn er hinaus ist. Bild: der Held läuft den Weg der Ebene (wie Gegner über `flucht_pfad`), dann Ende wie heute („Du bist entkommen.“).
2. **Durchbruch** (eine Regel für alle, Held, Gefährte, Gegner): Hat die Figur keinen freien Weg hinaus (`sackgasse`), plant die Ebene den kürzesten Weg hinaus, bei dem Feinde nicht sperren (Hindernisse, Wände, Verbündete umgehbar wie bisher). **Sperrer** = die Feinde, deren Form dieser Weg berührt.
   - Chance: Probe `_probe_chance` (Formel `werte.json` „proben“) mit **Kraft gegen Kraft des schwersten Sperrers** (niedrigste Chance), Stufe wie immer, dazu **Größe: Punkte je Meter Höhenunterschied** (Höhe der Ebene, `hoehe_volk`/`hoehe_je_art`). Beim Helden ersetzt die Durchbruchprobe die Fluchtprobe (ein Wurf, kein Doppelwurf).
   - Vorher schlägt jeder Sperrer einen Freischlag (gelingt der Durchbruch oder nicht).
   - Gelingt er: die Ebene stößt jeden Sperrer quer zum Weg beiseite (eigener Schritt des Sperrers, auf den nächsten freien Platz neben dem Weg), dann geht die Figur den Weg hinaus. Findet sich für einen Sperrer kein Platz, scheitert der Durchbruch (Figur bleibt).
   - Misslingt er: Figur bleibt, Zug weg; Gegner behält die Ansage (wie heute in der Sackgasse).
   - Zeilen: vorhandene Texte („{0} ist entkommen!“ / „Die Flucht misslingt!“, `mars.gd` MSG296_*); kein neuer Spieltext ohne Quelle.
3. **Freischlag beim Vorbeifliehen** (beide Seiten): unterwegs (über `bei_schritt` in `flucht`) schlägt jeder stehende Feind, in dessen Nahreichweite (`ebene.nah`) der Fliehende kommt, **einmal je Flucht** einen freien Schlag: ohne Kerben, nie kritisch (wie Antworten), Faktor aus den Daten. Nur wer einen Nahangriff hat (Bogenschütze ohne Nahwaffe nicht). Fällt der Fliehende, endet die Flucht. Held/Gefährte schlagen mit `held_schlag`, Gegner mit `auf_held`.
   - Vorschlag zum Zusammenwirken (Frage an den Chef): auch wer schon am Startplatz nah steht, bekommt den Freischlag; er ersetzt bei der Flucht das Nachsetzen nach Regel 13 (kein doppelter Schlag). Bis zum Wort des Chefs schaltbar über die Daten.
4. **Vorschau (6)**: Bei Sackgasse zeigt die Fluchtvorschau die Durchbruchchance (dieselbe Rechnung wie die Ausführung), die Sperrer rot markiert; die Freischläger in der Vorschau benannt wie heute „nachsetzen“.
5. **Zahlen nur in `tools/sim444/werte.json`**, neuer Block „durchbruch“: `grundwert` "kraft", `je_m_groesse` 20, `freischlag_faktor` 1.0, `freischlag_start_nah` true (mit `_quelle`). Begründung mit Beispielen am Test (Held Mensch gegen Wolf, Goblin, Krogg).
6. **Test** `godot/tests/durchbruch_5a.gd` im Kerntest (`godot/tests/logik.txt`, godot.yml), mit Gegenprobe `DURCHBRUCH_GEGENPROBE=1`: (a) eingekreister Held: Sackgasse, Weg mit Sperrern, Chance = Formel aus den Daten; (b) Durchbruch gelingt → Sperrer beiseite, Held hinaus, FLED erst danach; (c) misslingt → bleibt, Freischläge kamen; (d) freier Weg: Held flieht mit Weg, Freischlag je Feind höchstens einmal; (e) Gegner eingekreist: Durchbruch, Freischlag vom Helden; (f) Vorschau-Chance = ausgeführte Chance; (g) ohne Ebene wie heute. Bestehende Tests (weg_raum, vorschau_6, zurueck_raum, film_*) laufen weiter; angepasst nur, was Regel-Folge ist, mit Grund.
7. **Vorlage**: kurzer Film (≤15 s) Held eingekreist im Wald → Freischläge → Durchbruch → hinaus; dazu Gegner-Durchbruch; per `tools/meldung.sh` und im Thread; nummerierte Fragen (Chance-Formel und Zahl, Freischlag ersetzt Nachsetzen, ein Wurf).

## Nicht in diesem Auftrag
Wachschuss beim Zurückweichen (offen.md 2, eigener Punkt), Fähigkeiten im Durchbruch (später, wenn der Chef sie will), Kamera (8).

## Risiken
- Höhen in `hoehe_je_art` sind Modellhöhen (Wolf 1,55, Skelett 2,35), nicht Masse: Größe kann schief zählen. Alternative: Grundfläche der Kapsel.
- Weg durch Feinde: `Weg.suche` mit `sperren(f, ohne=Feinde)`; Sperrer per Abstand Weg–Form < Breite.
- Bild: beiseitegestoßener Sperrer spielt den Schritt als Ausweichen/Taumeln; prüfen am Film.

---
# Fassung 2 (14.12., 12:40) nach zwei Prüfern (beide „baubar mit Änderungen“)

Nachtrag nach dem Bau (14.12.): Gebaut wurde dazu „Befreien“ (Tipp auf einen Platz durch Feinde = Durchbruch, Chef 14.12., 14:20) und das Rennen bei Flucht, Durchbruch und Befreien (14:23/14:39); Gefährten fliehen weiter nicht, können sich aber befreien und rennen. Gültig ist `docs/regeln/raum-flucht.md` R3 „Durchbruch“.

Geändert gegenüber Fassung 1:
1. **Chance ohne „Kraft gegen Kraft“ der Gegner** (Gegner haben keine Grundwerte, zählen mit `gegner_grundwert` 5): Probe Kraft des Fliehenden gegen 5, Stufe wie immer, dazu **Größe wie beim Treffen**: Punkte je Verdopplung der Fläche von vorn (eigene gegen die des Sperrers, `ebene.gd` `sichtflaeche`, ohne Deckung), nicht Modellhöhe; **je weiterem Sperrer ein Abzug**. Daten: `durchbruch.je_verdopplung` 10, `je_weiterer_sperrer` 10.
2. **Eine Rechnung** `durchbruch_plan` (gebaut als `ebene.gd` `flucht_plan`) in der Ebene (Weg, Sperrer, Stoßplätze, Freischläger je Wegschritt, frei/möglich), daraus `durchbruch_chance` in mars; `kerbe.rechnung` (Vorschau) und Ausführung nutzen beide. Findet sich für einen Sperrer kein Platz, zeigt schon die Vorschau 0 %.
3. **Ablauf ohne `_sync` mitten in der Flucht**: Die Ebene plant zuerst, die Schläge laufen in mars/kerbe zwischen Wegstücken (Ebene geht bis zum Schritt des Schlägers, dann Schlag, dann weiter). Fällt der Fliehende, endet der Weg dort. Folgen eines Schlags (Rudelflucht) erst nach der Flucht.
4. **Einmal je Feind und Flucht**, Sperrer-Freischlag und Vorbeifliehen zusammen; Nachsetzen (Regel 13) bleibt wie heute beim Scheitern, aber nicht für wen, der schon frei geschlagen hat. Kein `freischlag_start_nah`-Umbau von Regel 13 ohne Chefwort.
5. **Freischlag auch beim Scheitern** (Chef 22:05 „Nachteil, dass du halt angegriffen wirst umsonst“), schaltbar `freischlag_beim_scheitern` true → Frage an den Chef.
6. **Gefährten** ausgeklammert (fliehen nicht; FLED beendet den Kampf wie heute). Boss: Held vor Boss weiter keine Flucht (`can_flee`); Gegner nach „eine Regel für alle“.
7. **Beiseitestoßen** bewegt fremde Figuren im Zug: als Ausnahme dem Chef vorlegen (Frage), gebaut als eigener Schritt „gestossen“ des Sperrers.
8. **Bild**: Wegstücke vor einem Freischlag als Gehen, das letzte Stück als Flucht (`flucht_pfad`, `flee_off`), eigener Cue für den Helden; Endfeld erst nach dem Lauf.
9. **Test (f)** gegen eine von Hand gerechnete Zahl; Test (c) prüft die Ausgänge der Freischläge (kein „daneben“ ohne Reaktion).
10. Texte: nur vorhandene Zeilen („ist entkommen“, „Die Flucht misslingt!“, Gegnerflucht wie heute); Bedarf an eigenen Zeilen als Fund an Sokrates (Story).

Fragen an den Chef (mit Film): A Chance-Formel und Zahlen; B Freischlag auch beim Scheitern; C Beiseitestoßen als Ausnahme; D Nachsetzen nicht doppelt.

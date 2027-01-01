# 2188 Schritt 1: Regelseite der Ebene

**Ort:** verschoben aus `docs/entwurf/` nach `docs/regeln/` am 13.12. (Yvonne), nach dem Merge von Ärgers Zweig (18e141f7); eine gültige Quelle je Regel (Chef 13.12., 21:52 „1 ja, 2 ja“ auf Sokrates 21:50; `docs/LEITFADEN.md` 8). Gebilligter Text unverändert; veraltete Sätze sind als „ersetzt“ markiert, mit Chefwort und Fundstelle.

Stand 02.12., 13:20. **Gebilligt** (Chef 13:14, „passt so, 👍“; Reichweite je Angriff Chef 12:55): alle VORSCHLÄGE gelten wie in Abschnitt 9. Gegengeprüft 12:34 und 13:16 (unbeteiligte Prüfer); Funde 13:16 eingearbeitet, Klarstellungen der Leitung mit „Leitung 13:20“. Grundlage: `DESIGN-GEGNER.md` 11a (Chef 02.12., 12:00, 12:19, 12:22). Drei Schichten: Regeln → Ebene → 3D nur Darstellung (11a). **VORSCHLAG** heißt: Vorschlag der Leitung, mit Abschnitt 9 gebilligt.

## 1. Ebene

- Jeder Kampfort hat eine flache Ebene mit festem x/y in Metern, Ursprung in der Mitte der Kampffläche. Die Achsen drehen nicht mit den Figuren (11a Gerüst 1; ersetzt „a längs zum Gegner, b quer“ in `arena.gd` 1–2).
- Kein Gitter, keine Felder; jede Figur steht frei (GEGNER 1, Chef 17.11., 22:33).
- **Rand:** die begehbare Fläche des Kampforts als Vieleck. Niemand verlässt sie, außer auf der Flucht: Wer fliehend den Rand erreicht, ist fort (11a Gerüst 4; GEGNER 6). *Ersetzt durch R4: „Fliehen heißt, einen Ausgang zu erreichen.“ (Chef 08.12., 10:20: „R1–R5 so“; `docs/regeln/raum-flucht.md`).* **Abgelöst (Chef 06.12.):** Standard 14 × 10 m, enge Orte eigener kleinerer Rand; Startabstand nach Eröffnung und Schussweiten nach Art in `DESIGN-GEGNER.md` 11a „Arena, Start und Schussweiten“. Alt: VORSCHLAG bis zur Vermessung je Kampfort: Rechteck 10 × 8 m um die Mitte; die Stellplätze liegen heute bis 3,9 m von der Mitte (`kampfort.gd` 28, 31: `BACK_M` 2,9 + `NEAR_M` 1,0).
- **Hindernisse:** Liste von Formen (Kreis oder Vieleck), je Hindernis vier Angaben: sperrt Weg, sperrt Schuss, gibt Deckung, Höhe in Metern. Anfangs ist die Liste leer, aber jede Rechnung fragt sie ab (11a Gerüst 3). *Ersetzt: seit Raum und Flucht Schritt 3 kommt die Liste aus `godot/regeln/kampforte.json` (`docs/regeln/raum-flucht.md` R5; Schritt 3 abgenommen Chef 13.12., 16:37 „Jahr“ = Ja zu main, `PROJEKTPLAN.md` 2.3 (5); auf `main` seit 13.12. mit 1116ffd9).*

## 2. Figur

- **Punkt** (x, y) in Metern; nur die Ebene setzt ihn, 3D liest ihn ab (11a Schritt 2).
- **Form,** am Modell gemessen: Menschengestalten Kreis r 0,3 m; Tiere und Untiere Kapsel mit Halbmesser r, Länge, Achse (längs, quer) und Vorderkante `vorn` (GEGNER 1, Chef 25.11., 09:55; `werte.json` `kapsel_je_art`, Messung 2170 vom 01.12.).
  **Neu gemessen (2188.4, Chef 05.12.: „messen alles mal sauber durch“, Tabelle gebilligt „Ja … mach weiter“):** jede Figur, auch Held und Gefährten, als Kapsel aus dem Kaufnetz in Kampfhaltung (Hülle über die Schleife; Arme gehören dazu, Waffe und Schwanz nicht, ein Schild verlängert die Kapsel bis zu seiner Kante), Messung `godot/tests/mass_2188.gd`, Ausgabe `tools/sim444/mass_2188_mess.txt`. Grund: die Ebene rechnet, das Bild spielt nur ab; passen die Formen nicht zum Modell, steckt im Bild der Wolf im Schild (Held mit Schild vorn 0,68 statt 0,30).
- **Höhe** in Metern: Völker aus `LISTE-FIGUREN.md` 153 (Mensch 1,75, Elf 1,72, Zwerg 1,35, Hügelvolk 1,05, Orkblütiger 1,85; Frauen 7 % kleiner), Goblin 1,08 (`LISTE-FIGUREN.md` 348). Gegnerarten sind nicht gemessen: VORSCHLAG, in Schritt 2 zuerst mit derselben Messung wie die Kapsel (`godot/tests/abstand_2170.gd`) und in den Katalog; bis dahin nutzen Tests der Schussbahn feste Testhöhen im Test selbst (Leitung 13:20).
- **Blickrichtung** als Winkel in der Ebene. Die Vorderkante liegt in Blickrichtung. Ein Gegner schaut zu seinem Ziel (11a Gerüst 2; GEGNER 5 „Blick“).
- **Sichtfeld** (Chef 02.12., 12:30): Winkel um die Blickrichtung, dazu „Kopf drehen“ (ja/nein, Zusatzwinkel). Manche Tiere sehen mit gedrehtem Kopf mehr, das kostet eine Handlung. Nur als Feld; die Regel kommt später. VORSCHLAG Startwert: 120° für alle, Kopf drehen +90°.

**Ort der Werte** (Chef 02.12., 12:30): Diese Seite legt nur Arten und Regelzahlen fest (Formarten, Angriffsarten mit Reichweite und Form, Schussweiten, Schritt). Die Werte je Figur (Form, Höhe, Sichtfeld, Angriffe) stehen im Figurenkatalog (Vorgang 649, `LISTE-FIGURENKATALOG-649.md`, erzeugte Seite `LISTE-FIGUREN.md`); die Ebene liest nur von dort.
- **Widerspruch:** Der Katalog sagt in Punkt 6 „Nicht in den Katalog: Modellmaße“ (`LISTE-FIGURENKATALOG-649.md` 14). Das Chefwort vom 02.12., 12:30 ersetzt ihn für Form und Höhe (Frage 9.7).
- Was heute doppelt steht: Anhang.

## 3. Angriffe

**Regel:** Ein Nahangriff trifft, wenn die Lücke von der eigenen Vorderkante bis zur Form des Ziels höchstens die Reichweite ist. Die Reichweite ist eine feste Regelzahl je Angriff (Chef 02.12., 12:55): Helden und Gefährten nach ihrer Waffe, nicht nach Volk; Gegner nach ihrer festen Ausstattung, je Angriff eine Zahl (ein Gegner kann mehrere Angriffe haben, etwa Stachel und Zange). Jeder Angriff hat seine Animation; ihr Trefferbild wird einmal gemessen, die gerundete Zahl gilt danach als Regel, und die Animation muss sie treffen (Test „Ebene trifft = Bild trifft“, 11a Schritt 4). Die Tabelle unten gibt die Startwerte je Angriffsart. Wer die längere Waffe hat, erreicht den anderen zuerst (GEGNER 1, Abstände 2).

**Treffer am Körper, Fehlangriff an Schild oder Waffe** (Chef 11.12., 08:26: „Aber da muss ein sichtbarer Treffer sein bzw. ein sichtbarer Fehlangriff (da in diesem Fall mit Schild abgewehrt)“; 08:28: „Das ist aus Arena, Ebenenberechnung, Rechnung nicht aus Bildern“; 08:30: fundamentaler Grundsatz): Sagen die Würfel Treffer, endet der Angriff in der Ebene mit der Spitze (Zähne, Klinge) am Körper des Ziels, am Schild vorbei in Rumpf, Bein oder Arm. Sagen sie Fehlangriff, endet er an Schild oder Waffe des Ziels oder das Ziel weicht aus. Die Ebene rechnet beides (`ebene.gd` `vorstoss`) und nennt dem Bild die Abwehrhaltung des Ziels dazu: beim Treffer eine, an der die Spitze vorbeikommt (der Schild zu hoch für den Wolf, zu tief für Grimmzahn), beim Fehlangriff eine, deren Schild die Spitze fängt. Das Bild spielt sie nur ab und rechnet nichts. *Nachtrag 13.12.: Chef 12.12., 22:50 „Ja zu 1“ auf die Frage, ob im Biss die Körpermitte in den Umriss darf, der Körper selbst bleibt draußen; ändert die Regel vom 25.11. nur für den Biss (Fundstelle `tools/sim444/werte.json` `arena.vorstoss.biss._im_umriss`).* Ersetzt 709c („Schildunterkante“) und die Vertretung vom 25.11. („Seitschritt am Schild vorbei“). Messwerkzeug: `godot/tests/treffer_koerper_438a.gd`.

**Ausgänge eines Angriffs** (Chef 11.12., 10:56: „entweder ich treffe meinen Gegner, dann verwunde ich ihn oder töte ihn, oder ich treffe ihn nicht, weil er ausweicht, abwehrt, und abwehren kann er mit Schild oder Waffen, oder er wehrt nicht ab und ich schlage sozusagen daneben oder beiße daneben“; 10:57 Rüstung und Deckung dazu; 10:58: „das muss ja auf der Ebene berechnet werden, dass ich eine Deckung habe“). Jeder Ausgang ist ein eigener Fall der Ebene und im Bild zu sehen. *Ersetzt für „daneben“ durch Chef 13.12., 12:20: „Danebenbisse gibt es nicht. Ein Danebenbiss würde heißen, dass er abgewehrt wird oder der Held ausweicht“ (`PROJEKTPLAN.md` 4.4.3; F10 in `DESIGN-KAMPF.md`).* Bestand am 11.12., 11:08 (gelesen in mars.gd, kerbe.gd, brs_kampf.gd, brs.gd, ebene.gd, kampfort.gd, figur.gd). *Tafel ist Stand 11.12. und in den Spalten „heute“ ersetzt (Goslar 16.12.): Streifer und Parade sind eigene Ausgänge (Chef 14.12., 07:23), bewaffnete Gegner parieren (Chef 15.12., 13:48), Rüstung fängt ab, wenn ihr Abzug höher ist als der Schaden, außer beim kritischen Treffer (Chef 15.12., 13:51/13:52; der Deckel 0,5 gilt sonst weiter, nur „0 Schaden nur durch Runden“ ist überholt), Helden parieren anteilig (Chef 15.12., 19:16), Deckung ist Ausgang (Chef 14.12., 22:13; 15.12.); Wortlaut und Regel in `docs/regeln/kampf-ebene-nachtraege.md` 10, 11, 21–23.*

| Ausgang | Regel heute | Ebene heute | Bild heute |
|---|---|---|---|
| Treffer (Wunde, Tod) | ja | Spitze am Körper (vorstoss, Treffer) | Zucken, Blut bei Kontakt |
| Abwehr mit Schild | nur als Zahl: `held_abwehr` nimmt den besten Wert aus Ausweichen, Schild, Waffe; der Name geht nicht in die Meldung | Fehlschlag endet an Schild oder Waffe der genannten Abwehrbewegung, ohne Unterschied | Schildträger pariert jeden Fehlschlag (kampfort.gd, `blockt`) |
| Abwehr mit Waffe (Parade) | wie oben (halbe Waffenfertigkeit), nicht benannt | wie oben | fehlt als eigener Fall; Abwehrbewegungen sind nur für Kämpfer mit Langschwert und Schild gemessen |
| Ausweichen | wie oben, nicht benannt; eigener Fall nur beim perfekten Ring („EVADED“) | fehlt (kein Schritt, kein Platz) | wer keinen Schild führt, weicht bei jedem Fehlschlag aus |
| Daneben (ohne Abwehr) *(entfällt, Chef 13.12., 12:20, siehe oben)* | fehlt: jeder Fehlwurf ist „verfehlt“, ohne Grund | fehlt | fehlt (immer Parade oder Ausweichen) |
| Rüstung | zieht vom Schaden ab, höchstens die Hälfte (`abzug_deckel` 0,5); 0 Schaden nur durch Runden | Treffer am Körper | Blut wie bei jedem Treffer; Funken fehlen |
| Deckung | fehlt als Ausgang | Hindernis mit „deckung“ verkleinert nur die sichtbare Fläche (Größe beim Treffen); kein Kampfort setzt heute Hindernisse | fehlt |
| Streifer | fehlt (es gibt nur Glückstreffer und kritisch) | fehlt | fehlt |


**Form von oben** (Chef 02.12., 12:30): Ein Angriff hat außer der Reichweite eine Form. **Linie** (Stich, Stoß, Biss): gerade nach vorn in Blickrichtung, trifft das erste Ziel auf der Linie. **Kreisbogen von–bis** (Hieb, Schwung): Winkel von links (−) bis rechts (+) um die Blickrichtung, Halbmesser = Vorderkante + Reichweite; dazu, wann er trifft: **Anfang** (die erste Form, die der Bogen berührt) oder **Ende** (nur am Endwinkel). Ob ein Schwung mehrere trifft, regeln die Flächenangriffe später (Abschnitt 8). Leitung 22:20 (Frage 2188.2): Getroffen wird im ganzen Bogen; „Anfang“ und „Ende“ sagen nur, wann der Treffer fällt, nicht wo.

**Neu gemessen (2188.4, Chef 05.12., wie Form):** die Reichweite gilt je Figur aus `reichweite_je_figur` (Spitze im Trefferbild ab der neuen Vorderkante; unter 0 gilt 0, der Kopf kommt dann nicht über Schnurrhaare, Beine oder Flügel hinaus; Kits je Kit, die Art ohne Kit der Median), etwa Biss Wolf 0,18, Grimmzahn 0,31, Ratte 0; die Startwerte unten gelten nur noch für Figuren ohne Messung. Winkel der Hiebe sind gemessen (Ausgabe), aber noch nicht übernommen.

Reichweite und Form je Angriffsart (VORSCHLAG; Winkel und Trefferzeitpunkt ungemessen, nach Art der Waffe gesetzt; „gemessen“ = Spitze im Trefferbild ab Vorderkante, `werte.json` `reichweite_je_angriff`, 01.12.):

| Angriffsart | Länge (GEGNER 1, 7) | Form (Vorschlag) | gemessen (m) | Vorschlag (m) | Herleitung |
|---|---|---|---|---|---|
| Biss | kurz | Linie | Ratte 0,06; Spinne 0,15 (Stand); Wolf 0,39; Säureschnecke 0,39; Grimmzahn 0,65; Egel −0,04 (Stand); Grabhund −0,04; Fledermaus −0,11; Hundertfüßer −1,07 | **0,4** | Median der Werte ab 0 (0,39). Unter 0 heißt: der Kopf liegt beim Biss hinter der Kapselkante, ein Fehler der Form, nicht der Reichweite. Ausreißer Hundertfüßer −1,07 (weiteste 0,01: die Bewegung zieht den Kopf zurück). |
| Hauer | kurz | Bogen −30° bis +30°, Anfang | Wildschwein −0,05 | **0,4** | wie Biss, der Hauer sitzt am Maul; −0,05 ist Ausreißer wie oben |
| Faust | kurz | Linie | nicht gemessen | **0,4** | kürzer als der Dolch, so lang wie der Biss |
| Klaue | kurz | Bogen −45° bis +45°, Anfang | Wiedergänger (Krallen, `figur.gd` 86) 0,59–0,64; weiteste 1,35–1,44 | **0,6** | Trefferbild; „weiteste“ ist Ausholen, nicht Treffen |
| Dolch | kurz | Linie | Held Hieb 0,55, Stich 0,63 | **0,6** | Mitte |
| Schwerthieb | normal | Bogen −60° bis +60°, Anfang | Held Langschwert 0,87; Goblin 1,03; Skelett 1,35–1,38 | **1,0** | Mitte Held und Goblin; Skelett schlägt im Bild mit Ausfallschritt (Ausreißer nach oben) |
| Stich (Schwert) | normal | Linie | Held Langschwert 1,07 | **1,1** | gemessen, gerundet |
| Stab | normal | Bogen −60° bis +60°, Anfang | Held 0,62 (weiteste 0,90); Schamane 0,30 | **1,0** | Länge normal wie das Schwert; die Messung zeigt nur den Griff der Bewegung |
| Speer | lang | Linie | Skelett-Speer 1,49; Kobold 0,89 (weiteste 1,19) | **1,5** | Skelett; beide sind im Bild als Hieb gemessen, nicht als Stoß (`werte.json` `Skelett:speer` Hieb); der Stoß wird neu gemessen wie Krogg und Grak (Leitung 13:20) |
| große Waffe | lang | Bogen −90° bis +90°, Ende (schwerer Schwung braucht Anlauf) | Grak (Axt) 1,55; Krogg (Morgenstern) 2,11 | **1,5** | Grak; Krogg ist zu lang, weil seine Kapsel zu klein ist (r 0,32 gegen Kasten 3,65 × 1,41 m, `werte.json` `_umriss_gemessen`), Frage 9.1 |

Schussweite (VORSCHLAG; heute alle `null`, `werte.json` `schussweite_je`): Ein Schuss geht bis zur Schussweite, gemessen ab dem eigenen Punkt.

**Es gilt (Sokrates 15.12., 15:05, nach Chef 06.12. „Ja zu 1 bis 3“, DESIGN-GEGNER 11a; so in `werte.json` `schussweite_je`):** Bogen, Armbrust, Zauber und Schamane 18 m (über die ganze Fläche), Wurf und Flaschen 10 m, Netz der Spinne 6 m, Säure der Schnecke 4 m. Die Tabelle darunter mit 15 und 5 m ist der alte Vorschlag und abgelöst.

| Fernangriff | Vorschlag (m) | Herleitung |
|---|---|---|
| Bogen, Kurzbogen (Held, Söldner, Späher) | **15** | reicht über den ganzen Kampfort (Diagonale 12,8 m); es begrenzen nur Rand und Schussbahn |
| Armbrust | **15** | wie Bogen |
| Zauber (Funkenpfeil, Arkanpfeil, Schamane) | **15** | wie Bogen |
| Wurf, Netz der Spinne, Säure der Schnecke | **5** | angelehnt an die bisherige Regel nah + 2 Felder (`werte.json` `kerbe` `schuss_felder` 2 × Feld 2,23 m ≈ 4,5 m, dort ab der Nahgrenze gezählt); jetzt ab dem eigenen Punkt, gerundet |

Fernwaffe, während ein Gegner nah steht: Ungunst −25 (GEGNER 1a; `werte.json` `fern_nah_ungunst`). *Befund Goslar 16.12. (kein Entscheid): im Spiel wirkt sie nicht; `Arena.ungunst` (`arena.gd`) ruft außerhalb der Tests niemand auf, `kerbe.gd` `held_schlag` rechnet sie nicht.*

Jede Art aus Kapitel 1 (GEGNER 9; Waffe aus `LISTE-BESTIARIUM.md` 26–68 und `figur.gd` 64–88):

| Art | Angriff | Reichweite (m) | fern |
|---|---|---|---|
| Riesenratte | Biss | 0,4 | – |
| Wolf | Biss | 0,4 | – |
| Grimmzahn | Biss | 0,4 | – |
| Wildschwein | Hauer | 0,4 | Ansturm aus fern (GEGNER 9) |
| Riesen-Hundertfüßer | Biss | 0,4 | – |
| Riesenspinne | Biss | 0,4 | Netz 5 |
| Riesenfledermaus | Biss | 0,4 | – |
| Riesenegel | Biss (Rüssel) | 0,4 | – |
| Goblin | Schwerthieb (Krummsäbel) | 1,0 | – |
| Goblin-Späher | keine Nahwaffe (GEGNER 1a) | – | Kurzbogen 15 |
| Kobold | Speer (Kit „Dolch und Fell“: Dolch 0,6) | 1,5 | – |
| Goblin-Schamane | Stab | 1,0 | Zauber 15 |
| Wiedergänger | Klaue | 0,6 | Nachschub (GLUT Regel 18) |
| Skelett | Schwerthieb (Kit „Speer“: Speer 1,5) | 1,0 | – |
| Grabhund | Biss (Bestiarium: Klauen des Ghuls; Modell beißt) | 0,4 | – |
| Säureschnecke | Biss (Scheinfuß) | 0,4 | Säure 5 |
| Krogg | große Waffe (Morgenstern) | 1,5 | – |
| Hauptmann Grak | große Waffe (Kriegsaxt) | 1,5 | – |

## 3a. Waffe vermessen und treffen lassen: der Ablauf

*Chef 31.12., 16:31: „Dann packt das doch mit dazu in die Messdatei, wo wir das festgelegt haben, wie das berechnet wird. … Nicht 5 Stellen.“ Dies ist die einzige Beschreibung des Ablaufs. Projektplan, Daten und Prüfprogramme verweisen hierher. Gilt für jede Waffe, ohne Ausnahme je Waffe oder Gegner; kein neues Messwerkzeug, keine neue Datei je Waffe.*

**Grundsatz** (Chef 31.12., 13:29 und 16:13): Die Ebene rechnet, das Bild folgt. „Treffer, Kollision, Schaden.“ Im Hieb zählt jede Stelle des wirksamen Teils, nicht die Spitze; die Spitze trifft nur beim Stich.

**Aufruf, ein Befehl je Waffe des Helden** (Chef 01.01.): `python tools/sim444/waffe_messen.py <waffe>` misst Form, Reichweite und Schwung, trägt sie ein (Schritte 2, 4, 5, 6), lässt die Prüfläufe laufen und macht die Bilder (Schritt 8). Von Hand trägt niemand Waffenmaße ein. Kann er einen Schritt nicht messen, hält er mit Schritt und Grund an und schreibt nichts: melden, nicht basteln; nach dem zweiten Halt ist die Waffe gesperrt, bis Bello sie mit `--freigeben "<Grund>"` freigibt (nur Bello; Halte und Freigaben bleiben stehen). `--pruefen` vergleicht nur. Vorher von Hand: Maße der Waffe (Schritt 1) und ihr Eintrag in `angriffe_je_art`; bisher nur Waffen mit einer Angriffsart. Die Bilder beurteilt die andere KI, der Chef nimmt ab.

In den Daten heißt der treffende Teil „spitze“. Beim Hieb ist damit die ganze Klinge ab `klinge_ab` gemeint; so ist auch „mit der Spitze“ in Abschnitt 3 zu lesen.

| Schritt | Was | Womit | Wohin |
|---|---|---|---|
| 1. Waffe messen | Am Netz, das im Spiel geladen wird: Länge, Beginn des treffenden Teils, Halbmesser. Gerade Klingen: größter Abstand zur Achse zwischen 25 und 95 % der Länge, ohne Parierstange. Axt, Hammer und Kolben des Helden haben auf `main` keinen gemessenen Halbmesser, dort gilt der zu dicke Kasten (offen); Weg für Axtblätter: am Netz über `waffen_stopp.json` `kapsel_bau`, wie bei Gegnerwaffen. Waffen ohne Spitze vorn in `ohne_stich`, breiter Griff in `griff_r_je` | Netz der Waffe | `godot/regeln/halt.json` (Maße); `godot/regeln/waffen_stopp.json` `klinge_ab`; `godot/regeln/klinge.json` `halbmesser_m` |
| 2. Waffe anmelden | Ohne diesen Schritt misst Schritt 4 nichts und meldet es auch nicht | `mass_2188.gd`, Zeile FORM | Erst `PAARE` in `mass_2188.gd` ergänzen und einmal laufen lassen; Zeile FORM liefert die Werte für `kapsel_je_art` in `tools/sim444/werte.json` (Schlüssel `held:<KLASSE>:<waffe>`). Dann `angriffe_je_art` eintragen, bei Stoßwaffen auch `arena.vorstoss.stoss`. Für Schritt 5 `PAARE` in `schwung_mess.gd`; die Waffe je Paar kann das Werkzeug erst mit der Erweiterung aus `claude/bello-zweihand-treffer` |
| 3. Ziel prüfen | Körper des Gegners in der Ebene so dick wie das sichtbare Netz, Beine eingeschlossen. Tiere misst das Werkzeug am Netz; alle anderen haben feste Dicken, die mit dem Netz zu vergleichen sind | `godot/tests/mass_2188.gd` | `werte.json` `form_je_art` |
| 4. Reichweite und Form des Trägers messen | Jede Angriffsbewegung mit dieser Waffe, mit Kaufmodellen. Reichweite nach der Waffe, nicht nach Volk (Abschnitt 3) | `mass_2188.gd` | Aus der Zeile ANGRIFF **nur `reichweite_treffer`, nie `weiteste`** (das ist Ausholen oder Rückschwung) nach `reichweite_je_figur`. Vorher die Zeit hinter „treffer“ mit `t` aus FORMJ und dem Bild vergleichen; passt sie nicht, erst die Kontaktzeit berichtigen, nicht auf `weiteste` ausweichen. Die Zeit muss der Aufschlag im Spiel sein (Großschwert, 31.12.: das Werkzeug nahm die Zeit des Stabs). Hat ein Angriff mehrere Bewegungen, gilt die kleinste Weite, damit jede erreicht (Auslegung Bello, 31.12.). Zeile FORMJ mit `tools/sim444/form_eintragen.py` nach `form_je_art` |
| 5. Trefferbewegung messen | Der ganze Schwung; Zeitpunkt des Aufschlags am Bild prüfen | `godot/tests/schwung_mess.gd` | `werte.json` `schwung_je_art` mit `tools/sim444/schwung_eintragen.py` |
| 6. Übernehmen, läuft zwischen den anderen mit | Nach **jeder** Änderung an `werte.json` (Schritt 2, 3, 4, 5) sofort nach `godot/daten/` kopieren, sonst misst der nächste Schritt mit alten Daten. Am Ende `python tools/regelwerte.py` und die Sollwerte in `godot/tests/katalog_kampf_2188.gd` (`JE_FIGUR`, `WAFFE`) nachziehen; beides prüft der Bauserver. Im Unterschied zu `main` darf sich nur die neue Waffe geändert haben. | `git diff` | – |
| 7. Treffen lassen | Die Ebene nennt die Hiebe, die reichen („reicht“, „tief“); das Bild wählt beim Treffer nur darunter und hält die Waffe an, wo sie den Körper sichtbar berührt (`kampf-ebene-nachtraege.md` 25) | `ebene.gd` `vorstoss`, `figur.gd` `waffe_stoppt` | nichts eintragen |
| 8. Prüfen | Waffe eines Gegners: `treffer_koerper_438a.gd`. Waffe des Helden: `waffen_reichweite_33.gd` (nur Ebene) und `blut_treffer_34.gd` (Bild), Stoß `stich_ebene_kampf.gd`. **Danach immer Einzelbilder des Aufschlags ansehen**, von der Seite und aus der Spielkamera: Berührt der treffende Teil, steckt kein Stiel im Körper, erst dann ein Film an den Chef | `godot/tests/` | – |

`form_eintragen.py` und `schwung_eintragen.py` ändern nur, was die Messdatei nennt (`form_eintragen.py Messdatei Schlüssel`: nur diese Figur); alles andere bleibt Zeichen für Zeichen, auch CRLF. In `tools/sim444/mass_2188_mess.txt` fehlen `held:FIGHTER:rapier`, `Tiefwaldspinne` und beim Langschwert `P1_AttackB_tief`, `P1_Stich_kurz`. Je Schlüssel gilt die erste FORMJ-Zeile.

**Womit eine Waffe trifft** (Chef 28.12., 10:48): Axt mit der breiten Schneide, Hammer mit der Schlagfläche, Schwert im Hieb näher als die Spitze, Stich mit Eindringtiefe. Waffen ohne Spitze vorn stechen nicht (`waffen_stopp.json` `ohne_stich`).

**Woran es schon gescheitert ist; vor jeder Fehlersuche durchgehen:**

1. „weiteste“ statt „reichweite_treffer“ eingetragen: Der Held bleibt zu weit weg stehen (Großschwert und Großaxt, 31.12.).
2. Kein Eintrag in `kapsel_je_art`: Der Held rechnet mit der Faust, 0,40 m. Kein Eintrag in `reichweite_je_figur`: Es gilt der Startwert der Angriffsart, nicht die Messung.
3. Halbmesser samt Parierstange gemessen: Das Bild zählte Treffer 5 bis 10 cm neben der Klinge (17.12.).
4. Der Körper des Gegners ist in der Ebene dicker als im Bild: Der Hieb zählt in der Luft (Skelett 7 bis 17 cm, 31.12.).
5. Dem Gegner fehlen in der Ebene die Beine: Tiefe Hiebe gehen unter ihm durch (Skelett, Wiedergänger, 24.12.).
6. Aufschlag zum falschen Zeitpunkt gemessen, etwa im Rückschwung (Krogg, 18.12.; Zweihandwaffen).
7. Die Waffe kommt nur nah und entfernt sich wieder: Das Bild hält sie am engsten Punkt an (`waffen_stopp.json` `kontakt.knapp_m`), ohne Berührung. Bei Zweihandwaffen schaut die Suche dafür kurz voraus (`kontakt.vorbei_s`), ob sie gleich noch näher kommen: Auf ihrem weiten Weg blieben sie sonst schon an einer früheren Stelle in der Luft stehen.
8. Sonderweg je Waffe statt dieses Ablaufs: beim Speer (30.12.) und bei Großschwert und Großaxt (31.12.) vom Chef beanstandet.

**Offen:** Kein Test am Bauserver sperrt, wenn ein Hieb des Helden im Bild vorbeigeht; darum sind die Einzelbilder in Schritt 8 Pflicht.

## 4. Zug

- **Reihenfolge** (`mars.gd` 522–543, 700–706): Initiative = 5 × Gewandtheit + 5 × Stufe + Zufall 0 bis 100, außer Atem −25 (`werte.json` `proben` 109–118). Höhere zuerst; bei Gleichstand Helden vor Gegnern, dann die Aufstellung. Überfall: Gegner zuerst; Held zuerst: Helden zuerst, Gegner überrascht. Krogg (Überfall) schlägt vor dem Helden. Nachgerufene bekommen eigene Initiative (`mars.gd` 2471). *Mit Kerben (im Spiel an) gilt das nicht: erst zieht die ganze Gruppe, dann die Gegner; Gegner zuerst nur bei Überfall oder Hinterhalt (`kerbe.gd` `start`/`_neue_runde`; Handbuch `[1267.handbuch.kampf]`). Befund Goslar 16.12.*
- Zu Beginn des Zugs: Gefallene werden übersprungen, Gift und Brand ticken, wer liegt, steht auf (`mars.gd` 1467–1490).
- **Streng nacheinander:** In der Ebene bewegt sich nur die Figur am Zug. Nur Antworten unterbrechen sie (Wachschuss, Gegenschlag; GLUT Regel 7, 8).
- **Weg je Zug in Schritten** (GEGNER 1, Abstände 6). **Widerspruch:** `DESIGN-GLUT.md` Regel 2 sagt frei schnell 2, normal 1, langsam 0 Schritte, jeder weitere 1 Kerbe. `werte.json` `weg_je_zug_schritte` sagt 6, 3, 0, je Kerbe 3 Schritte (Schritt 0,69 m gemessen, altes Feld 2,23 m, K = 3; `abstand_2170.md`). Regel 2 hat beim Umbenennen „Feld“ zu „Schritt“ die Zahl behalten. *Erledigt: `DESIGN-GLUT.md` Regel 2 sagt heute 6/3/0, je Kerbe 3 Schritte (dort: Chef 02.12., 13:14).*
- **VORSCHLAG:** Schritt 0,7 m; frei schnell 6, normal 3, langsam 0; je Kerbe 3 Schritte; Regel 2 wird so angepasst. **Grund:** gleicher Weg wie bisher (444: Siege alt und neu gleich, `abstand_2170.md`); mit 1 Schritt zu 0,7 m käme ein normaler Gegner bei 2,2 bis 3,4 m Startlücke nie in einem Zug heran; der Wachschuss löst je Schritt feiner aus (GLUT Regel 7), die Zahl der Schüsse bleibt durch die Kerben begrenzt.

- **Ohne Kerben** (bis sie nach Schritt 2 eingeschaltet werden, 11a) *(ersetzt: Kerben sind im ganzen Spiel an seit Testbuild 313, abgenommen Chef 09.12., 12:14 („… Fertig;-)“, `PROJEKTPLAN.md` 2.3 „Kerben am Gerät“))*: VORSCHLAG Weg je Zug = freier Weg + 3 Schritte, also schnell 9, normal 6, langsam 3 Schritte; die Startlücken liegen heute bei 1,38 bis 3,36 m (`abstand_2170.md`). Leitung 13:20: Langsame kommen mit 3 Schritten (2,1 m) plus Reichweite nicht immer heran (Wiedergänger 2,1 + 0,6 = 2,7 m gegen Start 2,72 m); die Startaufstellung in Schritt 2 stellt Langsame so, dass sie im ersten Zug herankommen.
- **Nah, mittel, fern als Formel** (GEGNER 1, Abstände 1–4): Lücke = Abstand der Formen. Nah: Lücke ≤ eigene Reichweite. Mittel: Lücke ≤ Weg dieses Zugs + Reichweite. Fern: darüber. Leitung 13:20: Diese Einordnung zählt ohne Richtung; ob der Angriff trifft, entscheidet Abschnitt 3 ab der Vorderkante in Blickrichtung; wer nicht zum Ziel schaut, dreht sich vorher (Kosten des Drehens: Schritt 2).
- **Für Schritt 2 festzulegen** (Fachkraft schlägt mit Test vor, Leitung entscheidet): Startaufstellung als x/y (auch Überfall), Länge von Lösen in Schritten (Absetzen: 2 Schritte, Chef 05.12., 13:59), Drehen (Kosten, Anstoßen langer Kapseln).
- **Drehen, entschieden für Schritt 2** (Leitung, Sokrates 03.12., 09:32, 2188.4-Ü6): Die Wende im Gehen kostet keinen Schritt, auch die Wende zum Ziel nach dem Umgehen (Kopf voraus, 1040.1). Kosten nur für Drehen im Stand; deren Zahl folgt später.

## 5. Bewegung mit Kollision

- **Schrittweise:** Ein Weg wird Schritt für Schritt gegangen; nach jedem Schritt prüft die Ebene Formen, Hindernisse und Antworten. Der Weg ist unterbrechbar (Wachschuss, später freier Schlag) (11a Gerüst 5). *Freier Schlag beim Vorbeifliehen: siehe 8 (gebaut mit (5a) 14.12., `raum-flucht.md` R3 „Durchbruch“).*
- **Durch Feinde kein Weg** (`arena.gd` 6–7, SRD „Movement and Position“; GEGNER 3 „Versperren“). *(Ausnahme seit (5a) 14.12.: führt der Weg der Flucht oder des Befreiens nur durch Feinde, bricht er durch, `raum-flucht.md` R3 „Durchbruch“.)*
- **Verbündete:** nie ineinander, nacheinander; um eine Figur herumgehen ist erlaubt, nur kein unnötiger Umweg (GEGNER 5, Tom, Chef 01.12., 11:12, Punkt 6). Das ersetzt „durch Verbündete schon“ im Kopf von `arena.gd` (Frage 9.5).
- **Ausweichen statt Warten:** Ist der Weg versperrt, geht die Figur um die Form herum; Stehenbleiben nur, wenn kein freier Weg da ist. Leitung 13:20 nach Frage 5: Ein Verbündeter, der den Weg sperrt, rückt erst am Ende des fremden Zugs einen Schritt zur Seite, ohne Regelwirkung; während des Zugs bewegt sich nur die Figur am Zug (Abschnitt 4) (*bestätigt auch für Gegner: sie rücken nur am Ende ihres eigenen Zugs zurecht, nicht im Zug des Helden; F8 ist damit ersetzt. Chef 14.12., 07:21 (Berliner Zeit, über Sokrates; Fragen 1 und 2 vom 07:02): „Flucht und Bewegung Nummer 1, Wachschuss ja. Nummer 2, Gegner zurechtdrücken. Das 2b, ja, passt dann auch.“ Weitergegeben von Sokrates 14.12., 07:29*) (11a Schritt 1; GEGNER „Code folgt: Umgehen“, heute `arena.gd` 376–377 und 537).
- **Heranrücken:** kürzester freier Weg zum Ziel, bis die eigene Reichweite das Ziel erreicht (GEGNER 5 „Natürlich und flüssig“). *(Gegner planen den Weg um ihr Rudel und treten zurück, wenn sie festsitzen: `kampf-ebene-nachtraege.md` 26, Chef 17.12., 18:30.)*
- **Platz finden:** der nächste Punkt am Ziel, an dem die eigene Form keine andere schneidet und die Reichweite reicht (GEGNER 4 „Rudel“, 11a Schritt 2).
- **Angriff:** trifft nach Abschnitt 3, in Blickrichtung (11a; GEGNER 1).
- **Absetzen:** kurz rückwärts oder schräg rückwärts, Blick zum Gegner, nie den Rücken; Untote und Krogg setzen sich nicht ab (GEGNER 5 „Rückweg“, „Ausnahmen“). *(Die Gründe, aus denen ein Gegner zurückgeht, stehen in `DESIGN-KAMPF.md` F7; eine Regel, zwei Fundorte, keine Abweichung im Inhalt, geprüft 14.12.)*
- **Flucht:** angesagt; im nächsten Zug geht der Fliehende auf kürzestem freiem Weg bis zum Rand, ohne Schrittgrenze, und ist damit fort *(ersetzt durch R4: bis zu einem Ausgang (Chef 08.12., 10:20: „R1–R5 so“; `docs/regeln/raum-flucht.md`))*; unterwegs treffen ihn Schüsse in Schussweite und Wachschuss je Schritt (GEGNER 6 „Ablauf“: „nach seinem nächsten Zug fort. Fort heißt: am Rand“). VORSCHLAG: keine Schrittgrenze auf dem Fluchtweg, damit beide Sätze aus GEGNER 6 zugleich gelten.

## 6. Schussbahn mit Höhe (entschieden, Chef 02.12., 12:19)

- Ein Schuss ist eine Strecke vom Schützen zum Ziel. Schneidet sie eine Form, geht er nur darüber, wenn diese Figur **deutlich kleiner** ist als der Schütze; wer überschossen wird, gibt keine Deckung. Sonst nicht durch eigene Leute: Seitschritt oder anderes Ziel. Für Helden wie Gegner (11a „Schussbahn mit Höhe“).
- Hindernisse mit „sperrt Schuss“ sperren je nach Höhe gleich (11a Gerüst 3).
- **VORSCHLAG „deutlich kleiner“ = mindestens 0,2 m kleiner als der Schütze.** Grund: Elf über Zwerg geht auch bei der Elfin (1,60 − 1,35 = 0,25), Mensch über Elf (0,03) nicht, Orkblütiger über Mensch (0,10) nicht; Mensch über Goblin (0,67) geht (Höhen Abschnitt 2). Höhen von Wolf, Ratte, Krogg misst Schritt 2.

## 7. Zufall und Rechnung 444

- Jeder Zufall, der eine Regel entscheidet (Initiative, Treffer, Seite beim Ausweichen), kommt aus der Ebene mit einem Seed. 3D würfelt nichts, was eine Regel ändert (11a Gerüst 6).
- Die Rechnung 444 rechnet auf derselben Ebene, keine zweite Wahrheit (11a Gerüst 7; GEGNER Jerry „Was fehlt“ 6, 1486).

## 8. Später (eigene Vorgänge nach Schritt 4; 11a „Später“)

- Deckung hinter Fels und Baum *(gebaut mit Plan 2.3 (7), Chef 14.12., 22:13 und 15.12.; Regel `docs/regeln/kampf-ebene-nachtraege.md` 11)*
- Flanke und Rücken
- freier Schlag beim Vorbeilaufen *(beim Vorbeifliehen jetzt Muss-Punkt (5a), für beide Seiten, gebaut mit (5a), Regel in `raum-flucht.md` R3 „Durchbruch“; Chef 13.12., 16:39: „… das gilt für beide Seiten. Auch wenn der Held direkt vorbeiflieht an den Monstern, dann kriegen die auch noch einen Freischlag.“; `PROJEKTPLAN.md` 2.3)*
- Bodenkosten
- Sichtlinie
- Flächenangriffe

## 9. Fragen an den Chef (je Votum ja)

1. **Angriffe:** Reichweite je Angriff (Held nach Waffe, Gegner nach Ausstattung, am Trefferbild gemessen, danach fest; Chef 12:55), Startwerte und Form je Angriffsart wie Tabelle Abschnitt 3; Messwerte unter 0 sind Fehler der Form; Krogg und Grak werden neu gemessen, bevor ihre Reichweite gilt?
2. **Weg je Zug:** Schritt 0,7 m; frei 6/3/0 Schritte, je Kerbe 3; ohne Kerben 9/6/3; DESIGN-GLUT Regel 2 wird so angepasst? *(„ohne Kerben“ ersetzt: Kerben sind im ganzen Spiel an seit Testbuild 313, abgenommen Chef 09.12., 12:14, siehe 4; GLUT Regel 2 angepasst)*
3. **Schussweiten:** Bogen, Armbrust, Zauber 15 m (über den ganzen Kampfort); Wurf, Netz, Säure 5 m? *(Schussweiten abgelöst, Chef 06.12., siehe 1)*
4. **Schussbahn:** „deutlich kleiner“ = mindestens 0,2 m?
5. **Verbündete:** kein Weg hindurch, herumgehen oder einer rückt beiseite; Wartende rücken nur am Ende eines fremden Zugs zurecht, ohne Regelwirkung?
6. **Flucht:** im Zug nach der Ansage ohne Schrittgrenze bis zum Rand, dann fort? *(ersetzt durch R4: bis zu einem Ausgang (Chef 08.12., 10:20: „R1–R5 so“; `docs/regeln/raum-flucht.md`))*
7. **Figurenkatalog:** Form, Höhe, Sichtfeld (vorerst 120°, Kopf drehen +90° für eine Handlung) und Angriffe je Figur stehen im Katalog, die Ebene liest nur dort; Rand vorläufig 10 × 8 m bis zur Vermessung? *(Rand abgelöst, Chef 06.12., siehe 1)*

Entscheidet die Leitung mit dem Prüfer, nicht der Chef: Rechnung 444 ruft die Ebene aus Godot auf (keine Python-Kopie).

## Anhang: was heute doppelt steht

- **Heute dreifach** statt im Katalog:
  1. `werte.json` `arena`: `umriss_mensch` 0,3, `umriss_vierbeiner` 0,45, `reichweite_mensch` 0,75 (alter Stand 1589.2) wiederholen `figur.gd` 12–13 (`HERO_R`, `HERO_REACH`) und `body_r`.
  2. `werte.json` `_umriss_gemessen` (1589.4: Kasten und Halbmesser je Art, etwa Wolf 1,09) und `kapsel_je_art` (2170: Wolf r 0,46, Länge 1,06) messen dieselbe Form zweimal mit verschiedenen Zahlen; `figur.gd` 4604 rechnet die Kapsel zur Laufzeit ein drittes Mal am Modell. `kapsel_je_art` liest nur `tools/sim444/abstand_2170.py`, Godot nicht.
  3. `werte.json` `reichweite_je_angriff` (Messwerte) und daraus abgeleitet `reichweite_art`, `reichweite_art_quelle`, `reichweite_art_offen`; Held und Söldner stehen je Klasse doppelt mit gleichen Zahlen (etwa `held:FIGHTER:longsword` = `soeldner:FIGHTER:longsword`). Nach dieser Seite sind die Messwerte nur noch Beleg; die Regelzahl steht je Angriffsart hier, je Figur im Katalog.


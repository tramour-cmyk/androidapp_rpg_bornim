# Gegnerverhalten (Regelblatt 1589.1)

**Regel: siehe** `docs/regeln/raum-flucht.md` (Raum und Flucht) und die Regelseite der Ebene `docs/regeln/2188-regelseite.md`. Wo eine Regelseite dasselbe regelt, gilt die Regelseite (Chef 13.12., 21:52 „2 ja“, `docs/LEITFADEN.md` 8).

**Gespräch Chef 01.12.:** Bewegung, 26 Funde, Abstände (entschieden 11:42) in `docs/gespraeche/2026-12-01-kampfregeln.md`.

**Entschieden 1589.1 A, Lohn A (Chef 17.11., 22:33): „Ansonsten folge ich deinem Votum … Mit A und Lohn können wir auch annehmen.“** **Begriffe (Chef 17.11., 23:44, „Ja, so machen.“, `LISTE-GLOSSAR.md` 5):** **Arena** (bisher „Blatt“), **Stellung**, **Beinarbeit**, **Denkweise**; Code `regeln/arena.gd`. In „Ergänzungen“ (Verlauf) steht noch „Blatt“ = Arena.

Das ganze Regelblatt gilt mit den Ergänzungen der vier Gegenleser, eingearbeitet unten. Der Chef ergänzte selbst Abschnitt 1 und 1a („wenn du aus meinen Ergänzungen noch was ableiten kannst, dann mach das“). Gebaut wird in vier Stufen (Abschnitt 11) ab Sa 21.11., 20:00. Der Halt bei Jerry (Chef 18:15) ist aufgehoben. Zahlen kommen aus der Rechnung 444.

## 1. Grundsatz: die Arena

- Intern ist der Kampf eine flache Arena mit X und Y, unsichtbar unter dem Kampfort. 3D ist nur die Umsetzung davon: Figuren gehen aneinander vorbei, halten Abstände, Bisse landen, neue Aufstellungen entstehen (Chef 18:15).
- **Fein wie Millimeterpapier, nicht grob wie ein Schachbrett** (Chef 22:33: „Ein Schachbrett ist mir zu grob … Millimeterpapier jetzt nicht wörtlich nehmen“). Jede Figur hat einen Punkt in Metern (x, y) und einen Umriss nach seiner Form, gemessen am Modell: Kreis für Menschengestalten, Kapsel oder Ellipse für längliche wie Wölfe, was praktisch passt (Chef 25.11., 09:55). Es gibt keine Felder, an die eine Figur gebunden ist.
- Die Figuren stehen von oben gesehen maßstabsgetreu in der Arena. Jeder Angriff hat eine Reichweite in Metern, eingetragen in `werte.json`, etwa Klaue, vorgestreckter Biss, Schwert, Speer, Bogen (Chef 18:50).
- **Abstand wird abgeleitet, nicht gesetzt** (Chef 22:33: „dass eben die Reichweiten da ableitbar sind … wann geht es über von fern in nah“; Chef 29.11., 17:50: „Es gibt nur nah, mittel und fern.“). **Abstände (Chef 01.12., 11:42, „Abstände A“):**
  1. Gemessen wird immer aus **Sicht** der Figur, die am Zug ist. Der Wolf kann für den Helden „mittel“ sein und der Held für den Wolf „nah“.
  2. **Nah:** mein Nahangriff reicht. Wer die längere Waffe hat, erreicht den anderen zuerst.
  3. **Mittel:** Weg und Schlag gehen noch in diesem Zug. Ein schneller Wolf hat mehr „mittel“ als ein Untoter.
  4. **Fern:** alles darüber; hier wirken Bogen und Zauber bis zu ihrer Schussweite. Fliehen heißt, den Rand der Arena erreichen. *Ersetzt durch R4: „Fliehen heißt, einen Ausgang zu erreichen.“ (Chef 08.12., 10:20: „R1–R5 so“; `docs/regeln/raum-flucht.md`).*
  5. **Gebunden:** ein Zustand statt eines Abstands. Griff, Netz, festgesaugter Egel und Liegen wirken gleich: kein Weg, bis man sich löst.
  6. Der Weg zählt in **Schritten** fester Länge. So bleiben Kerben ganze Zahlen, und der Wachschuss löst je Schritt aus. Das Wort „Feld“ fällt weg.
  7. **Waffenlängen** heißen kurz, normal, lang; „mittel“ ist nur noch ein Abstand.
  8. Lange Tiere (Wolf, Krogg) rechnen mit ihrer echten Form, nicht mit einem Kreis.
  9. Am Handy: beim Planen zwei Ringe am Boden um den Helden („Schlag reicht“, „Weg und Schlag reichen“), beim Antippen eines Gegners sein Ring; das Bild wird dem Chef vorgelegt.
  Zahlen (Schrittlänge, Reichweiten, Schussweiten) kommen aus Messung und Rechnung 444 (Vorgang 2170); Film vor `main`. Wörter: `LISTE-GLOSSAR.md` 5.
- **Die Plätze im MARS sind nicht mehr bindend** (Chef 22:33: „nicht mehr so ganz fix auf die ursprünglichen Gitterpositionen gebunden, die wir ja einblenden können“). Die Regeln rechnen mit den Punkten in der Arena; ein Raster der alten Plätze wird nicht mehr eingeblendet (Chef 08.12., 17:43: Raster im Kampf entfernt). **Vorn** heißt: näher am Feind als die eigenen Leute (Sokrates 2166).
- Jede Regel unten wird in der Arena entschieden, nie im Bild. Der Blickwinkel der Kamera ändert keine Regel (Abschnitt 10).
- Das Blatt gilt im MARS auch ohne Kerben. Ob das Kerbensystem ins Spiel kommt, ist ein eigener Entscheid. *Ersetzt: Kerben sind im ganzen Spiel an seit Testbuild 313, abgenommen Chef 09.12., 12:14 („… Fertig;-)“, `PROJEKTPLAN.md` 2.3 „Kerben am Gerät“).* Bis dahin sprechen Abschnitt 4 und 9 vom großen Schlag, angesagt, nicht von Kerben (Jerry, Perikles; Sokrates 2166).

## 1a. Waffe und Abstand (abgeleitet aus Chef 22:33)

- Chef 22:33: „entweder habe ich zum Beispiel einen Bogen, dann kommt einer nah an mich ran, dann muss ich auf die Waffe wechseln, um mich zu verteidigen. Weil ansonsten kriege ich halt einen Malus auf Bogenkampf im Nahkampf … Oder ich greife mit Bogen an und nähere mich und wechsle dann auf Schwert. Und wenn ich das nicht habe, ja, dann habe ich ein Problem, ein taktisches.“
- **Fernwaffe im Nahkampf mit Ungunst:** Steht ein Gegner nah (nach Abschnitt 1), schießt man mit Bogen, Armbrust oder Wurfwaffe mit Ungunst. Die Höhe rechnet Jerry mit 444; Vorschlag ist die übliche Ungunst (−25). Das ersetzt Regel 7 im Verlauf 930 von `DESIGN-KAMPF.md` („aus dem Handgemenge … ohne Strafe in Kapitel 1“; Verweis: Sokrates 2166).
- **Waffe wechseln** bleibt klein und frei, einmal je Zug (`DESIGN-GLUT.md` Regel 10). Wer Bogen und Nahwaffe trägt, wechselt also, wenn der Gegner heran ist, oder auf dem Weg heran. Das ist die taktische Wahl, die der Chef meint.
- **Wer keine Nahwaffe hat,** kämpft mit Faustkampf oder schießt mit Ungunst. Prüfen muss Jerry mit 444, ob das Jägerkind allein damit noch durchkommt (der Grund, warum Regel 7 die Strafe einst verwarf). Wenn nicht, bekommt es eine Nahwaffe zum Start, etwa ein Jagdmesser; den Text liefert Homer.
- Dasselbe gilt für Gegner: Ein Fernkämpfer, der heranrückende Nahkämpfer nah hat, schießt mit Ungunst. Darum weicht er zurück (Abschnitt 4). Der Goblin-Späher hat keine Nahwaffe, der Schamane nur den Stab.

## 2. Denkweise (entschieden: Chef 17.11., 21:56, „Ja, vier Denkweisen passen.“)

Jede Gegnerart hat eine von vier Denkweisen, passend zu ihrem Gegenwert:

| Denkweise | Wer | Kennzeichen |
|---|---|---|
| **Instinkt** | Tiere | greift an, was nah oder schwach ist; flieht als Rudel |
| **List** | Goblins, Kobold | nutzt Lücken, sucht den Schwächsten, bleibt nicht ehrlich stehen |
| **Stur** | Untote | geht stur auf den Nächsten los, weicht nie, wird nie müde |
| **Plan** | Bosse | folgt einer festen, lesbaren Reihenfolge; wer täuscht, täuscht als fester Teil davon (Sokrates 2166) |

## 3. Ziel (entschieden: Chef 17.11., 21:58, „Ja, passt so.“)

- **Instinkt:** der Nächste, bei gleichem Abstand der Verwundete.
- **List:** der Schwächste oder einer hinten, aber nur, wenn der Weg frei ist. Sonst der Nächste.
- **Stur:** der Nächste.
- **Plan:** die Reihenfolge des Bosses.
- Das Ziel wird zu Beginn jedes Zugs neu gewählt. Der Gegner bleibt beim bisherigen Ziel, solange kein anderes deutlich besser passt. Ohne diese Trägheit springen die Ziele hin und her.
- **Versperren** in der Arena ist eine echte Wahl: Wer vorn steht, deckt die hinteren. Ein listiger Gegner kommt an ihnen nur vorbei, wenn eine Lücke frei ist.

## 4. Rolle im Kampf

Die Denkweise sagt, was ein Gegner will. Die Rolle sagt, wo er steht und wie er kämpft (Chefwort 17:45: Nahkampf, Fernkampf, Rudel, Zauber, Boss).

- **Nahkampf:** rückt heran und bleibt am Gegner dran; zurück geht er nur mit Grund (Abschnitt 5; Chef 01.12., 11:12). Steht er vorn, bleibt er vorn.
- **Fernkampf:** bleibt fern (Abschnitt 1). Kommt ihm ein Nahkämpfer nah, weicht er einen Schritt zurück, höchstens bis zum Rand der Arena (Sokrates 2166) *(Rand ist eine Wand, R2; hinaus nur fliehend durch einen Ausgang, R4, `docs/regeln/raum-flucht.md`)*. Danach schießt er (Späher: „Schuss 1, Schritt zurück 1“). Ein Fernkämpfer rennt nie selbst ins Handgemenge.
- **Rudel:** handelt als Gruppe. Einer greift an, die anderen stellen sich um ihr Ziel (Einkreisen, Flanke; Sokrates 2166). Steht ein Anführer, folgt das Rudel ihm.
- **Zauber:** steht hinten, stärkt oder heilt andere und greift selbst nur schwach an. Nahkämpfer müssen an der Reihe vorbei (Schamane).
- **Boss:** ein Tun und eine Sonderregel; sein großer Schlag ist angesagt („holt aus“; Sokrates 2166).
- **Rollenwechsel:** Wer zwei Rollen hat (Riesenspinne: Netz, dann Biss), wechselt, sobald sein Ziel nah ist (Abschnitt 1) oder im Netz hängt (Jerry).

## 5. Bewegung

- **Vorn bleibt vorn** (Chef 17:45). Platztausch nur mit Grund, etwa wenn ein hinterer Gegner einen großen Schlag hat, oder wenn der vordere wankt; nicht jede Runde (Chef 01.12., 11:12, Punkt 4; ersetzt 863, 10.11.). Beim Platztausch gehen die Figuren nacheinander, nie ineinander; der hintere wartet seitlich, bis der Weg frei ist (Tom).
- **Am Gegner bleiben** (Chef 01.12., 11:12, Punkt 1): Nach seinem Angriff bleibt ein Nahkämpfer am Gegner dran. Zurück geht er nur mit Grund: ein Angriff trifft ihn, ein großer Schlag des Helden ist angesagt, Feuer, ein Zauber, oder er macht Platz. Kein Hin und Her.
- **In fremde Reichweite ohne Angriff** (Chef 05.12., 18:32, Vorschlag 2188.4 gebilligt): Gewürfelt wird nur, wenn das Ziel in Reichweite der Ebene ist (Regel). Ob eine Figur heranrückt, obwohl sie in diesem Zug nicht mehr angreifen kann, entscheidet ihre Denkweise: Stur (Untote) und Instinkt (Tiere, Rudel) gehen ran; List (Goblins, Kobold) wartet knapp außerhalb der Reichweite des Gegners und greift im nächsten Zug an; Fernkampf bleibt fern; der Held entscheidet selbst.
- **Langsame ohne Vorsprung** (Chef 06.12.): In der Ebene geht ein Langsamer je Zug nur seine Schritte, dann sind die anderen dran; es gibt kein Schlurfen am Stück mehr bis zum Helden. Darum entfällt „Langsame treffen im ersten Zug“ samt `langsam_vor_m` (Vorschlag (c), Leitung 13:20, Sokrates 02.12., 23:58): Langsame starten wie alle anderen und brauchen eben länger.
- **Tausch beim Losgehen** (Chef 06.12., „1a“): Wer aus der hinteren Reihe zum Nahangriff losgeht, tauscht in den Regeln sofort den Platz nach vorn (863), auch wenn er in diesem Zug noch nicht in Reichweite kommt und nicht würfelt.
- **Heranrücken nie weg vom Ziel** (Chef 06.12., „A“, Funde Testbuild 305): Kein Schritt beim Heranrücken vergrößert den Abstand zum Ziel. Wer nicht frei zum Ziel drehen kann, tritt schräg vor oder seitlich und dreht dort; die Drehung darf das Ziel unterwegs streifen (A3, A2, Chef 06.12.; ob sie bleiben, nach dem Umbau). **Zu nah** (A4, Chef 06.12., 19:03, Grundregel): Ein Monster, das näher als sein Angriffsplatz steht und nicht drehen kann, setzt direkt zurück bis zum Angriffsplatz (im Bild rückwärts mit Blick zum Ziel) und greift im selben Zug an; zu dicht ist ein normaler Zustand (auch der Held kann herantreten). Weggehen ohne Angriff bleibt verboten (`ebene.gd` schritt, _zurueck_zum_platz; Test `ebene_2188` Durchlauf und „Zu nah“).
- **Rückweg** (Chef 01.12., 11:12, Punkt 2 und 3): Wer zurückgeht, geht kurz rückwärts oder schräg rückwärts; längere Wege halb gedreht mit Blick zum Gegner. Er zeigt nie den Rücken, außer auf der Flucht. Das gilt für Gegner und Helden gleich.
- **Blick** (Chef 01.12., 11:12, Punkt 7): Ein Gegner schaut zu seinem Ziel, nicht immer zum Helden (wichtig mit Gefährten).
- **Lebendige Welt, oberster Grundsatz** (Chef 01.12., 11:12, Punkt 5): Wer wartet, darf sich ein wenig bewegen: zurechtrücken, einkreisen, zurückweichen. Verboten ist nur Herumlaufen ohne Grund.
- **Ausnahmen** (Homer): Untote setzen sich nicht ab, sie bleiben stehen und drücken nach; nur der Wiedergänger weicht einen Schritt vor Weihwasser oder Licht. Krogg setzt sich nicht ab, er versperrt („an Krogg kommt keiner vorbei“, `[428.krogg]`).
- **Natürlich und flüssig** (Chef 17:45; 01.12., 10:35: „es muss halt passen, es muss flüssig ausschauen, es muss aussehen wie ein vernünftiger Kampf“): Verboten ist das Seitwärtsschieben, die Figur gleitet quer ohne passende Schritte (Befund 1589: „Gesicht zum Gegner“ schob die Figuren seitwärts). Erlaubt ist jede Bewegung, die Sinn ergibt: ein kleiner Seitschritt, ein Schritt vor oder zurück, links antäuschen, rechts zuschlagen (Chef 01.12., 10:24 und 10:35). Wege gehen auf dem kürzesten Weg durch die Arena, ohne Schienen. Um eine Figur herumgehen ist erlaubt; verboten ist nur der unnötige Umweg (Chef 01.12., 11:12, Punkt 6).
- **1526 geht hierin auf:** Ein vorderer Wolf, der für einen hinteren Platz macht, weicht nur auf den frei gewordenen Platz, nicht ganz nach hinten. Er läuft nicht als Nächster wieder ganz vor („ein bisschen sinnlos“, Chef 17.11., 08:12).
- **Takt:** Drehen und Absetzen fallen in die Takte der Handlung (F9), nicht davor; Maß ist die Runde des Wolfsrudels, 14,6 s (784 A). (Maß ersetzt: F9 ist gestrichen, `DESIGN-KAMPF.md` Z. 40; Chef 09.12., 19:22: „Kampftempo ist Spielgefühl, darüber entscheidet der Chef“)
- **Menschengestalten** brauchen dafür Rückwärtsgehen gerade und schräg sowie den Seitschritt aus dem gekauften Paket UAL2 (Tom). Tiere und Untiere prüft Jerry mit ihren eigenen Bewegungen.

## 6. Flucht (entschieden: Chef 17.11., 22:03; Lohn A 22:33)

- **Selten und lesbar.** Ein Rudel ohne Anführer (gefallen oder keiner dabei) flieht, sobald die Hälfte besiegt ist, angesagt (Chef 01.12., 11:12, Punkt 11). Bei Grimmzahn gilt außerdem: Fällt er unter die Hälfte, flieht das Rudel vor Feuer (915). **Fällt Grak, fliehen die Goblins** wie das Rudel ohne Grimmzahn (Homer, `[428.goblin]`). Ein Goblin oder Kobold, der ohne Rudel kämpft, flieht unter ¼ Leben (Sokrates 2166). Die letzte Riesenratte flieht, sobald sie verwundet ist („Allein ist sie feige“, `[428.ratte]`). **Untote, Säureschnecke und Bosse fliehen nie.**
- **Ablauf** (wie in `DESIGN-KAMPF.md`, Chef 14:23): Der Gegner sagt die Flucht einen Zug vorher an und ist nach seinem nächsten Zug fort. Fort heißt: am Rand der Arena (Abschnitt 1). *Ersetzt durch R4: am Ausgang (Chef 08.12., 10:20: „R1–R5 so“; `docs/regeln/raum-flucht.md`).* Bis dahin treffen ihn Schuss und Zauber in Schussweite. Ein Nahkämpfer erreicht ihn nur, wenn er für ihn nah oder mittel steht (Abschnitt 1). Steht der Fliehende nah, setzt der Held nach (Rand und Schussweite: Chef 01.12., 11:42; Nachsetzen: Sokrates 2166).
- **Lohn A:** Flieht ein Gegner von selbst, gibt es die volle Erfahrung und die halbe Beute; der Kampf zählt als gewonnen, wer ihn festhält, bekommt alles. Das ersetzt „Beute weg“ in `DESIGN-KAMPF.md`, Baustein 1, Zeile Flucht (Verweis: Sokrates 2166). **Wer Gegner mit Feuer vertreibt, bekommt weder Beute noch Erfahrung,** wie entschieden (870c 3 A, 915): der Preis des Feuers. Den Unterschied zeigen eigene Ansage und Kampfzeile (705a B).
- **Ansagen und Lohnzeile:** `STORY-BRS-KAMPF.md`, Abschnitt „Flucht und Absprache der Gegner“, Marken `[1601.…]` (Homer 1601).

## 7. Absprache

- Höchstens **eine angesagte Absprache je Begegnung**, etwa „Der Schamane sammelt Kraft für den Goblin“ oder „Das Rudel kreist dich ein“. Sie steht in der Ansage, bevor sie wirkt.
- Gemischte Begegnungen (Wolf mit Späher, Kobold mit Schamane) folgen `DESIGN-GLUT.md` Regel 22: zwei Rezepte, die sich widersprechen, damit der Spieler wählen muss.
- Begründung: Mehr als eine Absprache ist nicht mehr lesbar, und der Kampf wird zum Raten.
- Ansagen: `STORY-BRS-KAMPF.md`, Marken `[1601.absprache.…]` (Schamane heilt oder stärkt, je nach Bau; Kobolde erst mit der Kür). „Einkreisen“ hat schon eine Ansage (`[986.circle.tip]`).
- Neue Absprachen über Einkreisen und Kraft sammeln hinaus sind Kür, später (Perikles).

## 8. Fairness (fasst Entschiedenes zusammen)

- Jeder große Schlag ist angesagt und hat den Ring (1048 A). **Nie ein unangesagter großer Schlag.** Mehr als zwei große Schläge in einer Runde gibt es nicht (Chef 01.12., 11:12, Punkt 9).
- Wie genau der Spieler die Absicht liest, hängt von der Lesestufe ab (1288b).
- **Täuschen** nur so: großer Schlag angesagt, kleiner geführt; nie umgekehrt (Chef 01.12., 11:12, Punkt 8). Täuschen können nur drei Arten: Goblin-Späher, Grimmzahn, Grak (`DESIGN-GLUT.md` 20; Sokrates 2166). Der Hinterhalt mit dem Rücken (1532) ist die angesagte Ausnahme beim Überfall.
- Eine Flucht des Helden steht zur Wahl, gelingt aber nicht sicher; keine Flucht in der Sackgasse (mit Warnung) und vor dem Boss (Chef 08.12., 10:20, `regeln/raum-flucht.md` R3; ersetzt „immer“ vom 01.12.); *(„keine Flucht“ ersetzt durch Durchbruch, Chef 13.12., 22:08, `regeln/raum-flucht.md` R3)* sie kostet alle übrigen Kerben (Chef 01.12., 11:12, Punkt 10).

## 9. Je Art (Grundlage Tabelle „Gegner im Glutsystem“ in `DESIGN-AKTIONSPUNKTE.md`; mit `werte.json` abgleichen, Lücken als Einzelvorgang, Perikles)

| Art | Denkweise | Rolle | Besonderheit (Bestand) |
|---|---|---|---|
| Riesenratte | Instinkt | Nahkampf, zu dritt Rudel | viele kleine Bisse, zu dritt Gunst |
| Wolf | Instinkt | Rudel | Anspringen; setzt nach, wenn du dich löst |
| Grimmzahn | Plan | Boss, Anführer Rudel | hetzt, Umreißen, Einkreisen |
| Wildschwein | Instinkt | Nahkampf | Ansturm aus fern (Chef 01.12., 11:42) |
| Riesen-Hundertfüßer | Instinkt | Nahkampf | Panzer, Wucht bricht ihn |
| Riesenspinne | Instinkt | Fernkampf (Netz), dann Nahkampf | Netz zieht heran, Gift sammeln |
| Riesenfledermaus | Instinkt | Nahkampf, flatternd | beißt und löst sich |
| Riesenegel | Instinkt | Nahkampf | saugt sich fest (Name: Sokrates 2166) |
| Goblin | List | Nahkampf | Schwerer Hieb nur in Graks Nähe |
| Goblin-Späher | List | Fernkampf | Anlegen, Schritt zurück |
| Kobold | List | Rudel | lauert mit dem Speer; allein feige, im Rudel stärker (`[428.kobold]`) |
| Goblin-Schamane | List | Zauber | Wundsegen, Kraft sammeln |
| Wiedergänger | Stur | Nahkampf | nie zurückgedrängt, nie müde, ruft Nachschub; weicht vor Weihwasser oder Licht |
| Skelett | Stur | Nahkampf | – |
| Grabhund | Stur | Nahkampf | Ziel: der Gelähmte zuerst (`[428.ghul]`) |
| Säureschnecke | Stur | Nahkampf | flieht nie; spuckt auf Abstand |
| Krogg | Plan | Boss | Prankenhieb, großer Schlag, angesagt (Sokrates 2166) |
| Hauptmann Grak | Plan | Boss | stärker neben Verbündeten |

Die Reihenfolge der Bosse (Abschnitt 3, „Plan“) legt Jerry beim Bau mit Homer fest. Grimmzahn bleibt ein Wolf in Bild und Ansage (heult, fletscht, duckt sich), nie ein Stratege; dass er zu klug kämpft, ist der Hinweis auf die roten Augen (Homer). Zahlen kommen aus der Rechnung 444, nicht aus dem Gefühl. Kür, nur wenn der Bau es leicht hergibt: Wildschwein geht auf den, der es zuletzt getroffen hat; Riesenfledermaus auf den, der sich zuletzt bewegt hat (Homer).

**Abgleich (Perikles, 17.11., 22:39):** Die Spalte „Besonderheit (Bestand)“ stammt aus dem Kerbensystem. Im Spiel (MARS ohne Kerben) fehlen Prankenhieb (Krogg), Umreißen (Grimmzahn), Ansturm (Wildschwein), Rudel (Kobold), Säure auf Abstand (Säureschnecke), Nachschub (Wiedergänger) und die eigenen Absichten des Schamanen; Lücken in 1603, Felder Denkweise und Rolle in 1589.2.

## 10. Kamera (nicht Teil dieses Blatts)

- Der Chef möchte den Kampf mit wechselndem Blickwinkel aufpeppen (11.11., 20:11; 17.11., 16:07). Heute gibt es im Kampfort kein Drehen, nur den Zoom beim Schlag (`kampfort.gd` `_hit_camera`; Verweis: Sokrates 2166).
- Die Kamera bleibt ein eigenes großes Vorhaben (1402): erst eine Vorlage, dann das Gespräch, erst dann Code. Weil die Regeln in der Arena gelten (Abschnitt 1), hängt dieses Regelblatt nicht von ihr ab.

## 11a. Ebene zuerst (Vorgang 2188; Chef 02.12., 12:00, 12:19, 12:22; gilt vor Abschnitt 11 Stufe 3)

**Chef 02.12., 12:00:** „Also, was du jetzt da geschrieben hast und dein Taktikexperte dazu ausgeführt hat, überzeugt mich auf jeden Fall. Nachhalten, wichtig für die Umsetzung.“ Anlass: Heute entscheiden Regeln (Kreise, Gegner ohne Reichweite) und Bild (Körperform, Bisslänge, `ohne_biss`) getrennt, ob gebissen wird; das verstößt gegen Abschnitt 1 „nie im Bild“.

**Drei Schichten in dieser Reihenfolge:** Regeln → Ebene (x/y, Formen, Reichweite je Angriff, Kollision) → 3D nur Darstellung.

1. **Regelseite** (Sokrates, Chef billigt; Deckel 5 $): Reichweite je Angriff als feste Regelzahl (Chef 12:55: Helden nach Waffe, Gegner nach Ausstattung; einmal am Trefferbild gemessen, danach fest, die Animation muss sie treffen; Startwerte je Angriffsart Biss, Klaue, Hauer, Faust, Dolch, Schwerthieb, Stich, Stab, Speer, große Waffe); gebilligt Chef 13:14; Schussweiten; Weg je Zug (Widerspruch `DESIGN-GLUT.md` Regel 2 gegen `werte.json` klären); Zugfolge; Ausweichen statt Warten; Schussbahn.
2. **Ebene rechnet allein** (Deckel 50 $): Punkte entstehen nur in der Ebene, 3D liest sie ab (2147 wird umgedreht); alte Kreisrechnungen (`luecke_alt`, `reichweite_nah`) raus; je Handlung ein Test mit Kollision: Heranrücken, Platz finden, Angriff, Absetzen, Ausweichen, Flucht, Schussbahn.
3. **Draufsicht-Film** für den Chef (Deckel 15 $): gezeichnet aus den Punkten der Spiel-Ebene (keine zweite Rechnung), Wolfsrudel und Goblins gegen die Gruppe.
4. **3D spielt nur ab** (Deckel 50 $): `angriffsplatz_m`, `hieb_plan`, `ohne_biss`/`_arena_biss`, `_rudel_plaetze` fliegen raus oder lesen nur die Ebene; Test „Ebene trifft = Bild trifft“; reicht eine Bewegung nicht, rückt das Modell nach, die Regel bleibt. **Linie (Chef 05.12.):** alles rechnet allein die 2D-Ebene, das 3D zeigt nur; dafür stammen Formen und Reichweiten aller Figuren einmal aus dem Kaufmodell (Messung `mass_2188`, Regelseite 2), danach fest. Ein Zug der Ebene (heran, Wende, Angriff, 2 Schritte absetzen) geht als Schrittliste ans Bild, das sie abspielt; `kampfort.arena_punkte_setzen` (Bild schreibt Punkte zurück) fällt weg. Die Teilung 2188.5 (nur Endpunkte) / 2188.4 entfällt, beides in einem Schritt.
5. **Flicken neu messen:** 709, 2181, 2175, 2177, 2178, 2180, 2185, 2098, Kobold-Weg (2184) ruhen bis Schritt 4.

**Gerüst von Anfang an** (damit spätere Taktik ohne Umbau dazukommt): (1) feste x/y je Kampfort statt „längs zum Gegner“; (2) Blickrichtung jeder Figur; (3) Hindernisse als Formen mit sperrt Weg, sperrt Schuss, gibt Deckung, dazu Höhe; Liste anfangs leer, jede Rechnung fragt sie ab; (4) Rand des Kampforts als Form und Fluchtziel; (5) Wege Schritt für Schritt, unterbrechbar (Wachschuss, später freier Schlag); (6) Zufall nur in der Ebene, ein Seed; (7) Rechnung 444 auf derselben Ebene.

**Schussbahn mit Höhe** (Chef 12:19: „Ja, so machen.“; Anlass 12:08 „so ein langer Elf schießt über einen Halbling oder Zwerg drüber“): Jede Form trägt eine Höhe. Ein Schuss geht über eine deutlich kleinere Figur hinweg (Elf über Zwerg, Hügelvolk, Wolf, Ratte; Krogg über Goblins); wer überschossen wird, gibt keine Deckung. Sonst nicht durch eigene Leute: Seitschritt oder anderes Ziel. Für Helden wie Gegner. Ersetzt im Kopf von `regeln/arena.gd` „Schüsse gehen über Wesen hinweg“.

**Figurenkatalog** (Chef 12:30, Frage: „kommt das dann mit in den Figurenkatalog rein?“; Antwort Sokrates 12:33 ja, Billigung mit der Regelseite): je Figur ihr 2D-Objekt im Katalog 649 (Umriss von oben, Höhe, Blickrichtung mit Sichtfeld, Kopfdrehung kostet eine Handlung, jeder Angriff mit Form: Linie oder Bogen von–bis, Treffer am Anfang oder Ende), Draufsicht-Bild je Figur mit eingezeichneten Angriffen; die Ebene liest nur dort. Regelseite: `docs/regeln/2188-regelseite.md`.

**Später** (eigene Vorgänge nach Schritt 4): Deckung hinter Fels und Baum, Flanke und Rücken, freier Schlag beim Vorbeilaufen, Bodenkosten, Sichtlinie, Flächenangriffe. *Freier Schlag beim Vorbeifliehen ist jetzt Muss-Punkt (5a), für beide Seiten, gebaut 14.12. (Regel `regeln/raum-flucht.md` R3 „Durchbruch“) (Chef 13.12., 16:39: „… das gilt für beide Seiten. Auch wenn der Held direkt vorbeiflieht an den Monstern, dann kriegen die auch noch einen Freischlag.“; `PROJEKTPLAN.md` 2.3).*

**Stehende Gegner drehen mit** (Chef 07.12., 17:04, Sichtung 2188.4, 4/6 a): nach jeder Handlung dreht jeder stehende Gegner zum nächsten Feind (angesagt: zum Ziel der Ansage), ohne Zeit; das Bild spielt die Drehung mit Schritten (`ebene.gd` `_zuwenden`). Wer flieht, dreht nicht; stößt die Drehung an, bleibt der Blick. **Später:** wenn Schleichen und Angriff in den Rücken gebaut werden, wird das Drehen eingeschränkt (z. B. nur zum Angreifer).

**Reihe vom 30.11. (Arena-Kampf mit Kerben) eingeordnet** (Chef 12:22: „Ja, dann machen wir die Reihe so“): erledigt bleibt 2151, 2150, 2148, 2065, 1588; 2147 wird in Schritt 2 umgedreht; 2152, 2156, 2157 gehen in Schritt 2 auf; Kerben einschalten erst nach Schritt 2; Film großer Schlag und Bosse 1589.5 nach Schritt 4; 709 ruht bis Schritt 4; 1607 läuft unabhängig; andere Bereiche nur auf freiem Platz der zwei Fachkräfte.

**Rand und Tests (Chef 06.12.):** Der Rand 10 × 8 m (`werte.json` `rand_m`) ist ein Vorschlag der Regelseite 2188, abgeleitet aus den alten Stellplätzen (bis 3,9 m von der Mitte) und nur pauschal mit allen Vorschlägen gebilligt (02.12., 13:14); er galt vorläufig (abgelöst durch „Arena, Start und Schussweiten“ unten). Viele Tests messen noch alte Regeln (Stellplätze, Anmarschzeit, Langsame im ersten Zug). Darum: den Umbau auf die Ebene zuerst fertig bauen, dann die Tests in einem Durchgang sichten; je rotem Test sagt die Sitzung, ob echter Fehler oder überholte Regel, gestrichen wird nur mit Wort des Chefs. Nach `main` weiter nur mit vollem grünem Lauf (R238); bis dahin bleibt der Umbau auf dem Zweig.

**Arena, Start und Schussweiten (Chef 06.12., „Ja zu 1 bis 3“; ersetzt den vorläufigen Rand 10 × 8 m und die Schussweiten der Regelseite 2188 Abschnitt 3):**
1. **Arena 14 × 10 m** als Standard für alle Kampforte (Mittelding: Platz für Fernkampf und Hindernisse, kein langes Gehen). Der Ort spricht über Hindernisse in der Fläche (Baum, Fels, Teichufer als Kante) und die Kulisse drumherum; nur wo Enge das Erlebnis ist (Höhle, Gasthaus), bekommt ein Ort einen kleineren eigenen Rand.
2. **Startabstand der vorderen Reihen nach Eröffnung:** normal 6,3 m (Schnelle sind im ersten Zug dran, Normale im zweiten, Langsame im dritten: der Fernkämpfer hat freie Schüsse), Überfall auf uns etwa 4 m und Gegner auch seitlich, wir überraschen 6,3 m mit erstem Zug. Die hintere Reihe steht gut 1 m weiter zurück. In `werte.json` als Grundwert je Eröffnung plus Zuschlag, nie fest im Code, damit Fähigkeiten ihn später verschieben. **Überfall gebaut** (Chef 06.12., 20:25 Vorschlag 1–3, „A“): gilt für jede Eröffnung „Gegner zuerst“ (Hinterhalt im hohen Gras, von hinten erreicht) und das Merkmal Überfall (Krogg); die vordere Reihe der Gegner steht `ueberfall_vor_m` (2,3 m) näher, also etwa 4 m; die hintere Reihe steht seitlich der Gruppe (`FOES:seitlich:0/1` (−1,0 | ∓4,2), etwa 4 m vom nächsten, allein auf der Seite des Söldners) mit Blick zur Gruppe (`arena.gd` start_punkt, start_blick; Test `arena_15892`).
3. **Schussweiten nach Art:** Bogen, Armbrust, Zauber über die ganze Fläche (18 m, Diagonale 17,2 m), Gegenspiel Deckung, Schussbahn und Ungunst im Nahkampf; Wurfwaffen (Dolch, Beil, Speer) und Flaschen (Brand, Weihwasser) 10 m; Netz der Spinne 6 m; Säure der Schnecke 4 m. Die alten 5 m stammten aus der Kerbenregel „nah + 2 Felder“.

**Raum und Flucht (Chef 08.12., 10:20, Regelseite `docs/regeln/raum-flucht.md` R1–R5):** Zurückweichen ist freies Gehen nach hinten, Blick zum Gegner, erst die freien Felder, dann je Feld eine Kerbe (3 Schritte), danach ein Tun im selben Zug; um Verbündete herum; der Rand ist eine Wand. Sackgasse (kein freier Weg zu einem Ausgang): keine Flucht, Warnung vor dem Bestätigen; *(„keine Flucht“ ersetzt durch Durchbruch, Chef 13.12., 22:08, `regeln/raum-flucht.md` R3)* Einkreisen sperrt die Flucht erst, wenn die Warnung sichtbar ist (Schritt 3/4). Rand als Vieleck mit Lücken als Ausgänge, für Helden und Gegner. Flucht des Helden mit Weg: eigener Punkt nach Schritt 2. Ersetzt „Flucht steht immer zur Wahl“ (DESIGN-KAMPF 363), „weit ist die letzte Stufe“ (DESIGN-AKTIONSPUNKTE 389, 410), „keine Wand“ (DESIGN-KAMPF 315, 323) und „Fort heißt: am Rand“ (Abschnitt 6: am Ausgang).

**Später (Fähigkeiten, nichts davon jetzt bauen; die Startaufstellung bleibt offen dafür):** Wachsam oder Spurenleser erkennt einen Überfall (Start normal statt nah); Schleichen eröffnet als „wir überraschen“ mit eigener Aufstellung, näher, auch im Rücken oder seitlich der Gegner (die Startaufstellung muss dann freie Punkte kennen, nicht nur zwei Reihen), Angriff in den Rücken mit Vorteil (die Ebene kennt den Blick jeder Figur); Kundschafter lässt die eigene hintere Reihe weiter zurück oder seitlich starten.

## 11. Bau (Perikles 22:15, entschieden mit 1589.1 A)

*Verlauf: Bauplan vom 17.–21.11. mit Rollen der alten Firma; die alte Ordnung ist seit Chef 06.12., 15:09 abgeschaltet (`LEITFADEN.md` 6).*

Je Stufe ein Vorgang mit eigenem Build, ab Sa 21.11., 20:00 (vorher Stillstand, 1594); nichts davon in Build 299.
1. **Arena unsichtbar** (Jerry): `regeln/arena.gd` mit Punkt, Umriss, Reichweite; Abstand abgeleitet (Abschnitt 1); Zielwahl je Denkweise mit Trägheit und Versperren (Strecken-Kreis-Prüfung); Flucht; Ungunst der Fernwaffe im Nahkampf (1a); Rechnung 444 lernt die Arena in derselben Stufe. Prüfbar mit Logiktest gegen die heutigen Wege.
2. **Bewegung Menschengestalten** (Tom, neben Stufe 1): Rückwärtsgehen gerade und schräg, Seitschritt aus UAL2, einmal gebaut für Welt und Kampf.
3. **Figuren in die Arena** (Jerry): `figur.gd` geht nur noch die Wege der Arena, mit Beinarbeit Bewegung nach Abschnitt 5 mit 1526 und den Ausnahmen; alte Regeln im Bild raus; Messtests 438, 709 neu; Film.
4. **Reihenfolge der Bosse** (Jerry mit Homer): Grimmzahn, Krogg, Grak.

Nicht auf die Arena warten 760 (Wolf springt beim Anspringen) und 1068 (Ring bei großen Schlägen): beide in den nächsten Build, mit Stufe 3 neu messen. 1532 (Hinterhalt mit dem Rücken) bleibt eigene Kür.

## Ergänzungen (Gegenlesen 17.11., eingearbeitet oben; Verlauf, es gilt der Text oben; Sokrates 2166)

(je Rolle ein Absatz mit Name und Zeit)

**Tom (17.11., 22:08), zu Abschnitt 5, nur Menschengestalten** (Held, Gefährten, Söldner und wer sonst auf dem Kaufkörper steht; Tiere und Untiere prüft Jerry mit ihren eigenen Bewegungen). Nachgesehen in `godot/daten/bewegungen.bin` und den gekauften Bewegungspaketen (UAL1, UAL2 im Kaufrepo).
1. **„Absetzen rückwärts, Gesicht zum Helden“ fehlt als Bewegung.** Unsere Figuren haben nur Gehen und Rennen vorwärts (je Waffenart), Drehen 90 Grad und seit 1406 Drehen 180 Grad in einem Zug. Rückwärts hieße heute: Gehen rückwärts abgespielt, die Füße laufen falsch. Die UAL2 (gekauft, gleiches Gerüst) hat Rückwärtsgehen gerade und schräg links und rechts (`Walk_Bwd_Loop`, `Walk_Bwd_L/R_Loop`) und Seitschritte (`Walk_L/R_Loop`). Einbau wie bei 1406 im Klassenbau, eine Bewegung für alle Menschengestalten. Ohne sie gilt Abschnitt 5 für Menschen nicht.
2. **Vorschlag zur Regel:** Absetzen bis 2 Felder rückwärts oder schräg rückwärts, das Gesicht bleibt zum Gegner. Weitere Wege: auf der Stelle zum Weg drehen, vorwärts gehen, am Ziel zurückdrehen. Seitschritt nur als ein einzelner Ausweichschritt, wenn ein Vorderer Platz macht (1526). So bleibt „kein Seitwärtstraben“ und trotzdem nie der Rücken zum Gegner.
3. **Drehen kostet Zeit:** 90 Grad etwa 2 s, 180 Grad etwa 1,3 bis 1,7 s im heutigen Tempo der Leute. Im Kampf muss das Drehen in den Takt der Handlung fallen (F9) und schneller laufen, sonst wird der Zug zäh (Maß ersetzt: F9 ist gestrichen, `DESIGN-KAMPF.md` Z. 40; Chef 09.12., 19:22: „Kampftempo ist Spielgefühl, darüber entscheidet der Chef“). Frage an Jerry: Wie lang darf ein Zug dauern?
4. **Platztausch:** Gleichzeitig aneinander vorbei gleiten die Figuren heute ineinander, in der Welt (691, ruht) wie im Kampfort (`figur.gd`, 438/562). Vorschlag: nacheinander, der hintere wartet seitlich, bis der Weg frei ist.
5. **Leute in der Welt** berührt das Blatt nicht; Drehen 180 Grad (1406) und Rückwärtsgehen nutzen aber beide denselben Bau, also einmal bauen für Welt und Kampf.

**Jerry (17.11., 22:08), Bau in `mars.gd`:**
- **Heute gibt es kein Blatt.** `mars.gd` kennt je Seite nur vier Plätze (vorn und hinten, je zwei; `SPOTS`, Zeile 118), das Kerbensystem drei Abstände je Gegner (nah, fern, weit; `kerbe.gd` 17–19). Wo eine Figur im Raum steht und wie sie geht, entscheiden `figur.gd` (Heimweg, Rückwärtsgehen, Gesicht zum Gegner, 1809–2100) und `kampfort.gd` im Bild. Genau das verbietet Abschnitt 1. Das Blatt ist also ein neuer Baustein, kein Umbau einer Stelle.
- **So würde ich bauen:** eine eigene Datei `regeln/blatt.gd`. Darin hat jede Figur einen Punkt (x, y in Metern), einen Umriss als Kreis (aus den Maßen, die `figur.gd` schon misst: `body_r`, `vorne`) und je Angriff eine Reichweite. `mars.gd` fragt das Blatt. Platz und Abstand (nah, fern, weit) werden daraus abgeleitet, die Regeln aus `DESIGN-GLUT.md` bleiben. `figur.gd` geht nur noch den Weg, den das Blatt vorgibt; die Einzelregeln fallen weg. Zuerst läuft das Blatt unsichtbar mit und misst gegen die heutigen Wege, erst dann wird umgeschaltet.
- **Was fehlt:** (1) Reichweite je Angriff als Feld in `werte.json`. (2) Umriss je Art, gemessen an den Modellen. (3) Prüfung, ob ein Weg einen anderen Umriss schneidet, für Versperren und Lücke; bei höchstens acht Figuren reicht eine einfache Strecken-Kreis-Prüfung. (4) Eine Zahl für „deutlich besser“ bei der Trägheit (Abschnitt 3), etwa 1 m näher oder ein Viertel weniger Leben. (5) Ansagen für Flucht und Absprache (Homer). (6) Die Rechnung 444 muss das Blatt kennen; heute rechnet sie nur nah, fern, weit. Sonst gibt es wieder zwei Wahrheiten: bei 1486 rechnete `sim.py` Teil 2 ganz anders als `handgemenge.py`.
- **Zwei Stellen im Text:** Abschnitt 4 (Boss: 3 Kerben) und 9 (Krogg: Prankenhieb mit 3 Kerben) setzen das Kerbensystem voraus. Das ist im Spiel heute aus (nur in Proben an, `probe.gd` `kerbe_an`). *(Ersetzt: Kerben sind im ganzen Spiel an seit Testbuild 313, abgenommen Chef 09.12., 12:14, `PROJEKTPLAN.md` 2.3 „Kerben am Gerät“; Goslar 16.12.)* Das Blatt muss auch im MARS ohne Kerben gelten, oder das Kerbensystem kommt vorher ins Spiel; das wäre eine eigene Entscheidung. Bei der Riesenspinne (erst Fernkampf, dann Nahkampf) fehlt eine Regel, wann die Rolle wechselt.
- **Kosten grob, in Sitzungen:** Blatt mit Ableitung von Platz und Abstand 2–3; Denkweise, Ziel und Trägheit 1; Rolle und Bewegung (vorn bleibt vorn, Absetzen, Fernkämpfer weicht, Rudel kreist ein) 2–3; Flucht 1; `figur.gd` aufs Blatt umstellen und die alten Regeln entfernen, mit Filmen, 2–3; Messtests neu auf dem Blatt (438, 709) 1–2; Rechnung 444 1. Zusammen etwa 10–13. Gebaute Muss wie 709, 760 und 1588 gehen darin auf und werden neu geprüft.
- **Stärkstes Gegenargument:** Das ist ein großer Umbau vor dem Ende von Kapitel 1. Ein kleinerer Weg wären Abschnitt 3 und 5 auf den heutigen vier Plätzen (Ziel, Trägheit, vorn bleibt vorn, 1526), etwa 2–3 Sitzungen. Er behebt, was der Chef gesehen hat, aber nicht die Ursache (Regeln im Bild). Mein Votum: das Blatt, in der Reihenfolge oben; der kleine Weg nur, wenn Perikles für Kapitel 1 die Zeit nicht hat.
- **Zu Toms Frage 3:** Maß ist die Runde des Wolfsrudels, 14,6 s (784 A); gemessen waren zuletzt 31,8–34,1 s (1415). Drehen und Absetzen müssen also in die Takte der Handlung fallen, nicht davor.

**Homer (17.11., 22:14), Story, Stil, Spielgefühl.** Gelesen gegen `LISTE-BESTIARIUM.md` (Arten, Gegenwirkung, Hintergrund 428, freigegeben) und `STORY-BRS-KAMPF.md` (Ansagen, 915, 986).
1. **Arten fehlen in Abschnitt 9:** Skelett, Grabhund, Säureschnecke (in Kapitel 1, Nachfolger gelten seit 03.11.). Vorschlag: Skelett Stur, Nahkampf. Grabhund Stur, Nahkampf, Ausnahme beim Ziel: geht auf den Gelähmten („Wer gelähmt am Boden liegt, ist für ihn schon tot“, `[428.ghul]`). Säureschnecke Stur, Nahkampf, flieht nie; Schleim hat sonst keine Denkweise.
2. **Kobold ist Rudel, nicht Nahkampf:** Bestiarium „Rudel (stärker in der Gruppe)“, `[428.kobold]` „Allein sind sie feige, im Rudel beißen sie zu“. Flucht wie Goblin (allein übrig).
3. **Riesenratte flieht nach Abschnitt 6 nie,** weil Ratten keinen Anführer haben, obwohl `[428.ratte]` „Allein ist sie feige, zu dritt dreist“ sagt. Vorschlag: die letzte Ratte flieht, sobald sie verwundet ist.
4. **Stur und Abschnitt 5 widersprechen sich:** „Nach einem Angriff setzt er sich ein bis zwei Schritte ab“ passt nicht zu Untoten („weicht nie“). Vorschlag: Untote bleiben nach dem Schlag stehen und drücken nach. Einzige lesbare Ausnahme: der Wiedergänger weicht einen Schritt vor Weihwasser oder Licht („Weihwasser fürchtet er mehr als jede Klinge“, `[428.wiedergaenger]`). Ebenso Krogg: er setzt sich nicht ab, er versperrt („an Krogg kommt keiner vorbei“, `[428.krogg]`); das ist Abschnitt 3 „Versperren“ von der Gegnerseite.
5. **Grak und die Goblins** (Story, Vorschlag): „sie gehorchen dem, der am härtesten zuschlägt“ (`[428.goblin]`). Fällt Grak, fliehen die übrigen Goblins wie das Rudel ohne Grimmzahn. Spiegelt den Wolfskampf und erzählt den Stamm ohne Worte.
6. **Grimmzahn als „Plan“ ist richtig und trägt Story:** ein Wolf, der zu klug kämpft, ist der Hinweis auf seine roten Augen. Die Ansagen bleiben Wolfsbilder (heult, fletscht, duckt sich), nie Worte eines Strategen; nichts erklärt ihn (Roter Faden, offene Fäden).
7. **Widerspruch Lohn bei Flucht:** Abschnitt 6 (volle EP, halbe Beute) ersetzt nur `DESIGN-KAMPF.md` 119. Entschieden und gebaut gilt noch 915: vor dem Feuer geflohene Wölfe bringen weder Beute noch Erfahrung (Bestiarium Zeile 49, `STORY-BRS-KAMPF.md` 51). Beim Entscheid ausdrücklich nennen, ob 915 mit fällt; dann ändere ich die Texte.
8. **Kür, nur wenn der Bau es leicht hergibt** (Instinkt mit Eigenart, lesbar aus dem Hintergrund): Wildschwein geht auf den, der es zuletzt getroffen hat („geht jedem aus dem Weg, der es in Ruhe lässt“). Riesenfledermaus auf den, der sich zuletzt bewegt hat („hört jeden Schritt“).
9. **Stil der Ansagen:** Figur beim Namen, nie „dich“ (Gefährten und Söldner stehen mit im Kampf); keine Zahlen; „Einkreisen“ hat schon eine Ansage (`[986.circle.tip]`), keine zweite. Im Spieltext nie „Tun“.
10. **Ansagen, Entwurf** (Marken und Endfassung mit dem Bau, Vorgang an Homer):
   - Flucht angesagt: {0} weicht zurück und sucht einen Ausweg. / EN: {0} backs away, looking for a way out.
   - Flucht gelungen: {0} ist fort. / EN: {0} is gone. (Nicht „ist entkommen!“, das ist die Flucht des Helden, `[870.14.flucht]`.)
   - Festgehalten: {0} kommt nicht mehr weg. / EN: {0} can't get away now.
   - Rudel ohne Anführer: Das Rudel zerstreut sich zwischen den Bäumen. / EN: The pack scatters among the trees.
   - Goblins ohne Grak: Die Goblins sehen ihren Hauptmann fallen und laufen. / EN: The goblins see their captain fall, and run.
   - Absprache Schamane: {0} raunt seinen Knochen etwas zu. {1} schlägt gleich härter zu. / EN: {0} mutters to his bones. {1} is about to strike harder.
   - Absprache Kobolde: Die Kobolde zischen einander zu und rücken zusammen. / EN: The kobolds hiss to each other and close ranks.

**Perikles (17.11., 22:15; 1598, Umfang, Vorrang, Reihenfolge; Kosten nach Jerry).**
- **Build 299:** nichts aus diesem Blatt. Entscheid erst nach allen vier Gegenlesungen, Bau ab Mi 13:00 zu, ab Do ≈ 10:00 Stillstand bis Sa 20:00 (1594). Bau 1589 beginnt realistisch Sa 20:00.
- **Zu Jerrys Frage, Blatt oder kleiner Weg:** das Blatt. Für Kapitel 1 gibt es keinen Termin (Oberste Direktive), der Grundsatz in Abschnitt 1 ist Chefwort (18:15). Der kleine Weg (2–3 Sitzungen) behebt das Gesehene im Bild und würde nach dem Blatt ein zweites Mal gebaut (Bekannte Fehler 302.3). Stärkstes Gegenargument: 10–13 Sitzungen bei Jerry, der schon die meisten Muss trägt, und der Chef sieht lange nichts Neues. Entkräftet durch Stufen mit je eigenem Build und Tom am Bewegungsteil (unten).
- **Muss für Kapitel 1** (jeder Gegner von Kapitel 1 ist betroffen), in dieser Reihenfolge, je Stufe ein Vorgang (1589.2 …, nach dem Entscheid): (1) `blatt.gd` läuft unsichtbar mit, dazu Zielwahl je Denkweise mit Trägheit und Versperren (3) und Flucht (6). Heute wählt `announce` das Ziel zufällig aus der vorderen Reihe (`dice.pick`), also prüfbar mit Logiktest, ohne Film; Rechnung 444 lernt das Blatt in derselben Stufe, sonst zwei Wahrheiten. (2) Rückwärtsgehen und Seitschritt für Menschengestalten aus UAL2 (Tom, Punkt 1), **neben** Stufe 1, weil Stufe 3 sonst wartet. (3) `figur.gd` aufs Blatt, Bewegung (5) mit 1526 und Homers Ausnahme für Untote und Krogg (Punkt 4), alte Regeln raus, mit Film; Messtests 438, 709 neu. (4) Reihenfolge der Bosse Grimmzahn, Krogg, Grak (Plan), Jerry mit Homer. Homers fehlende Arten (Punkt 1) gehören in Tabelle 9 vor dem Entscheid, nicht in den Bau.
- **Abgleich statt Neubau:** Rollen (4) und Tabelle 9 gegen `werte.json`, Lücken als Einzelvorgang; Fairness (8) ist Entschiedenes, der Bau steckt in 1068.
- **Später (Kür):** neue Absprachen (7) über Einkreisen und Kraft sammeln hinaus, Homers Eigenarten (Punkt 8); 1532 Hinterhalt mit dem Rücken bleibt eigene Kür und geht nicht in 1589 auf, sonst trägt ein Muss eine Kür; Kamera (10) bleibt 1402.
- **Nicht koppeln:** Das Blatt gilt im MARS ohne Kerben (Jerry, Punkt 4). Ob das Kerbensystem ins Spiel kommt, ist ein eigener Entscheid; „3 Kerben“ in Abschnitt 4 und 9 bis dahin als „großer Schlag, angesagt“ lesen. *(Ersetzt: Kerben sind im ganzen Spiel an seit Testbuild 313, abgenommen Chef 09.12., 12:14, `PROJEKTPLAN.md` 2.3 „Kerben am Gerät“; Goslar 16.12.)*
- **Was nicht auf das Blatt wartet:** 760 ist gebaut, 1068 hängt nur an Abschnitt 8. Beide nach dem Entscheid in den nächsten Build, mit Stufe 3 neu messen, statt Wochen hinter 1589 zu liegen.
- **Widersprüche:** (1) Lohn bei Flucht gegen 915 und 870c 3 A wie Homer, Punkt 7; dazu im Code `mars.gd` 343, Text 42 und 2656. (2) Die Zeile 1589 nennt „1561 geht darin auf“; 1561 ist ein erledigtes Wiederholrot (Technik), vermutlich falsche Nummer.

## Code folgt (2166, Chef 01.12., 11:12; je ein Vorgang mit Film nach dem Testbuild Kampf)

- Code folgt: Rückweg (Abschnitt 5) – `arena.gd` 305–307 lässt jeden Weg vom Feind weg ganz rückwärts gehen, auch lange.
- Code folgt: Umgehen (Abschnitt 5) – `arena.gd` 376–377 und 537 wartet bei versperrtem Weg, statt um die Figur herumzugehen.
- Code folgt: Platztausch (Abschnitt 5) – `mars.gd` 2098 tauscht jeden Nahkämpfer, der von hinten angreift, jede Runde (863).
- Code folgt: Rudelflucht (Abschnitt 6) – `mars.gd` 2528 lässt nicht Angreifbare sofort fliehen; `arena.gd` `flucht_grund` kennt kein Rudel, das nie einen Anführer hatte; das baut 2170 Stufe 2 (Sokrates 01.12., 11:52 b).
- Code folgt: Lesestufe der Bosse (`DESIGN-GLUT.md` 87, Punkt 19) – `kerbe.gd` 117 hebt Bosse auf `mindestens_boss` (`tools/sim444/werte.json` 42); Stufe 0 gilt auch für Bosse (Sokrates 2166).
- Code folgt: dritter großer Schlag (`DESIGN-GLUT.md` 58, Regel 9) – `kerbe.gd` 801–812 führt einen weiteren großen Schlag ohne Ring aus (`ringe_gekappt`), ebenso beschrieben in `docs/LISTE-REGELWERTE.md` 55 und `tools/sim444/werte.json` 33 („weitere ohne Ring“); einen dritten gibt es nicht (Sokrates 2166).
- Code folgt: Goblinflucht nach Graks Fall (Abschnitt 6, Regel 11) – `arena.gd` 211–212 lässt die Goblins sofort fliehen; wie das Rudel ab der Hälfte, angesagt (Sokrates 2166).
- Code folgt: Goblin oder Kobold ohne Rudel (Abschnitt 6) – `arena.gd` 215–216 prüft „als Letzter stehend“ statt „ohne Rudel“ (Sokrates 2166).
- Code folgt: Schritt 0,7 m (Regelseite 2188, 4; `werte.json` `schritt_m`, 2188.1) – `tools/sim444/abstand_2170.py` 240 schreibt beim nächsten Lauf den Messwert 0,69 zurück; die Regelzahl darf die Messung nicht mehr setzen. Unverändert, lesen nur: `arena.gd` 201 (rechnet ab jetzt mit 0,7), `godot/tests/abstand_2170_code.gd` 67, `godot/tests/arena_15892.gd` 130, `abstand_2170.py` 170, `abstand_2170_bild.py` 32.

# Kerben: Entscheide des Chefs zu Gegnern, Gepäck und Wechsel

**Ort:** Diese Regeln standen bisher im Projektplan 2.3 und sind am 13.12. nach `docs/regeln/` übernommen (Thread Christian; Sokrates 13.12., 22:50: „Übernimm dort den Chef-Wortlaut aus dem Plan wörtlich mit Datum, ohne etwas umzuformulieren.“). Der Wortlaut ist unverändert aus dem Plan kopiert; im Plan steht nur noch ein Verweis. Ersetzt ein späteres Chefwort einen Satz, wird der alte Satz als „ersetzt durch …“ markiert, nicht umformuliert (Chef 13.12., 21:52). Offene Fragen: `docs/regeln/offen.md`.

Das Kerbensystem selbst steht in `docs/DESIGN-GLUT.md`; Raum und Flucht in `docs/regeln/raum-flucht.md`. Hier stehen nur die Entscheide, die bisher allein im Plan lagen (Sitzung Berta, Kerben-Zweig; Inventur `docs/entwurf/kerben-regeln.md` liegt nur auf dem Zweig `claude/berta-kerben-regeln-96761493`).

## 1. Entscheide vom 08.12. (Plan 2.3, „Regeln in Kerben“)

Wort des Chefs (im Chat, 08.12., 22:50): „1A 2A 3A 4A 5 Rat“: (1) Von hinten: Gegner setzen die erste Runde aus; Atemlos: eine Kerbe weniger (67336b1); (2) freie Antwort nach perfektem Ring bleibt gestrichen; (3) Gegner wählen ihr Ziel wie alt aus der Arena, auch Gefährten, Schildwall fängt (76f8e0f); (4) großer Schlag von Wolf und Grimmzahn ist Anspringen und reißt um (0cef57c); (5) Grak ruft Hilfe und sammelt Kraft (b9d5511, 5cc960d). Zusatz (Chef 08.12., 22:06 über Sokrates): die zweite Waffe kommt nur noch aus dem Gepäck (2e62964, bbb2f40); mit jedem heutigen Startgepäck gibt es keine, also keinen Waffenwechsel.

## 2. Weitere Entscheide zu Kerben (Plan 2.3, „Regeln in Kerben“, dort unter „Offen“ (b) bis (f))

(b) Einkreisen (Rudel) und In den Schatten (Späher), Chef „5 Rat“: später; (c) „Schnell ›“ mit Kerben bleibt gesperrt (Sokrates 09.12., 00:08 im Namen des Chefs, Chef 08.12., 23:14: „Du bist dann Chef im Ring …“); (d) hinten ohne Fernwaffe: Nahkampf nur in Reichweite (geprüft, Kerntest), Chef bestätigt; (e) Pfeile im Gepäck: Bogen und Armbrust schießen unbegrenzt; (f) im Reiter Test gibt es ohne Gepäck keine zweite Waffe mehr.

## 3. Eingebung zum Wechsel (Plan 2.3)

**Eingebung zum Wechsel mit Kerben** (Chef 08.12., 16:24: „nicht jetzt“): Die Kerben kennen kein Anspringen und keine Flanke, daher kommt keine Eingebung zum Wechsel (`eingebung_1296`, Test angepasst). Offen.

## 4. Kerben gegen glut2: das Spiel gilt (Chef 14.12., 07:38)

Chef 14.12., 07:38 (über Sokrates, Frage 9 vom 08:28; A: das Spiel gilt, die Rechnung wird angepasst; B: umgekehrt): „9a.“ Das Spiel mit Kerben gilt; die Rechnung (`glut2`, `tools/sim444`) wird dem Spiel angepasst. Messung und Zahlen: `docs/regeln/offen.md` A 18.

## 5. Grak bleibt hart (Chef 14.12., 07:43)

Chef 14.12., 07:43 (über Sokrates, Frage 10 vom 08:36; A: Grak im Spiel leichter, B: er bleibt hart, nur die Rechnung lernt Hilfe rufen und Kraft sammeln): „10b“. Grak behält Hilfe rufen und Kraft sammeln und bleibt so schwer wie im Spiel; `glut2` (`tools/sim444`) lernt beide Züge nach. Zahlen: `docs/regeln/offen.md` A 16, Bericht `/mnt/project-files/christian/grak-a16.md`.

## 6. Autopilot: starke Ansage sperrt (Inventur Berta 08.12., Regel 59; Chef 08.12., 16:24 „alles nach Rat“) *(ersetzt durch Chef 16.12., 08:37 „113 A“: sperrt mit Kerben nicht mehr)*

**Entschieden, Chef 16.12., 08:37** (Frage 113 von Sokrates, 07:06: „Im Auto-Kampf hält das Spiel bei einer starken Ansage des Gegners nicht mehr an, die Regelseite sagt aber, es hält an. A: Das Spiel gilt, die Seite wird angepasst. B: Die Seite gilt, das Spiel wird geändert.“): „113 A“. Es gilt das Spiel: mit Kerben hält Held Auto bei einer starken Ansage nicht an, nur bei wenig Leben und vor Bossen (`mars.gd` 1221–1222). Der alte Satz darunter ist damit ersetzt.


Wörtlich aus `docs/entwurf/kerben-regeln.md` Zeile 87: „Autopilot: starke Ansage sperrt; Gefährten heilen, Flächenzauber, Zauber nur wenn stärker als die Waffe, Mana-Rücklage“; Quelle dort: „R1 (Chef 08.12., 16:24); GLUT 7.6 „Held Auto spielt mit dem Vorschlag““, Urteil d (bewusst ersetzt). Der Code (`godot/regeln/mars.gd` 1215) formuliert es so: mit Kerben sperrt eine angesagte starke Absicht nicht, nur Boss und Leben. Einen eigenen Chef-Wortlaut gibt es nicht, nur „alles nach Rat“ (16:24, über Sokrates).

## 7. Laufen, so weit er kann (Chef 14.12., 15:44)

Wortlaut (im Chat, über Sokrates): „So, zu den Kerben. Es kann ja nicht sein, wenn ich mich entscheiden will, dass ich laufen will, soweit ich kann, dann will ich doch laufen, soweit ich kann und nicht, dass das Gerät dann aufhört zu laufen und mir irgendeine Kerbe reserviert.“

Gebaut (Ludwig, Zweig `claude/project-thread-g7lsdi`): Rückt der Held oder ein Gefährte zu einem Ziel heran und kommt mit allen Kerben außer einer nicht heran, läuft er mit allen Kerben so weit wie möglich; für Abwehr bleibt dann keine. Kommt er heran, bleibt wie bisher eine Kerbe fürs Tun. Vorschau und Zug rechnen dasselbe (`kerbe.gd` `rechnung` und `held_zug`, `ebene.gd` `heran_felder`). Gegner rücken unverändert heran (eine Kerbe bleibt fürs Tun, `kerbe.gd` `_heran`), dazu kein Wort des Chefs. Tipp auf einen Platz (322.6; Chef 14.12., 15:49: „wenn ich doch denke als Spieler, ich klicke dahin, dass dann meine Figur auch dahin läuft, wo ich hinklicke und nicht einfach stehen bleibt“; Sokrates 15:58: „Platz-Tipp = so weit wie möglich, wie Gegner-Tipp“): Reichen freier Weg und Kerben nicht bis zum Platz, geht er so weit sie reichen; erreicht er von dort das gewählte Ziel nicht, gibt es kein Tun, der Rest geht in die Haltung. Die Vorschau geht den Weg vorher genau wie der Zug (`ebene.gd` `geh_probe`) und zeigt den Geist, wo er wirklich steht. Unterwegs drehen sich die Gegner nicht zu, erst am Ende des Wegs (vorher schoben sich ihre langen Körper nach jedem Feld in den geplanten Weg und hielten ihn an; das war die Ursache von „der läuft ja nur 2/3“, Test `gehen_ziel`). Gesperrt bleibt nur ein Platz ohne Weg. Kommt er an den getippten Gegner nicht heran, geht der Rest in die gewählte Haltung, nicht mehr still in Wehr (Chef 14.12., 20:10: „dass die Ansicht der Wahrheit entsprechen muss und nicht irgendwas für irgendwelche komischen Wehren oder sonst was zurückgehalten wird an Kerben“); das Kerbholz unten zeigt den Rest (Thread Hermann). Das gilt auch für einen Gegner, der hinter einem anderen steht: der Tipp sagt nicht mehr nur „du kommst nicht heran“, sondern geht den Weg um den vorderen herum so weit wie möglich (`kerbbild.gd` `tippen`). Lauern beim freien Gehen (322.5; Chef 14.12., 20:10: „wenn ich einfach auf einen Gegner zulaufe, muss ich mich doch nicht wundern, wenn der zuschlägt“, 20:14: „322.5, ja“): Geht der Held frei zu einem Platz und kommt dabei in die Reichweite eines Lauernden, schlägt dieser an der Grenze seiner Reichweite einmal zu, wie beim Heranrücken (Regel 17); die Vorschau warnt davor nicht eigens. Wer lauert, hält die Waffe sichtbar oben, bis er schlägt oder wieder am Zug ist (`kerbe.gd` `_lauernde_schlagen`, `kampfort.gd`). Kobolde lauern nur, solange der Held fern ist, und erst nach ihrem eigenen Zug: Lauern sieht man also ab der zweiten Runde, wenn der Held in der ersten fern bleibt. Der Durchbruch (Befreien) geht ganz oder gar nicht. Kommt er an den Gegner nur mit allen Kerben heran, läuft er hin, ohne Tun (vorher war Bestätigen dort gesperrt; Prüfer 14.12.). Die Proben der Vorschau stellen auch die Blicke zurück (vorher drehte die Vorschau den Helden mit, der Zug sparte dann eine Drehung und die Vorschau zeigte an ganzen Feldgrenzen eine Kerbe zu wenig Rest). Test `kerbe_arena_2152` Regel 2 „Grenzband“ (0,5 bis 6 Felder).

## 8. Kerbholz in der Leiste, Kerben nur unten (Plan 2.3 Zeile 51, übernommen Goslar 16.12.)

Chef 14.12., 18:15/18:17 (Wahl B mit Menü am Helden): „Das Bestätigen und Abbrechen sozusagen nur unten da ist. Nee, da gehe ich voll mit.“; 18:26: „bin ich dafür, dass wir das so umsetzen“; 18:09: kein Mischen von Wehr und Gegenschlag, eine Haltung je Zug. Gebaut (Hermann, `main` 8affaa79): unten Kerbholz mit „Zurück“, Handlungen, darunter „Abbrechen“ und „Bestätigen“ oder ohne Plan „Zug beenden“; ein Tipp auf ein Feld schaltet alle freien Kerben. Chef 15.12., 09:45 (Karte „1 Nur unten“; Anlass 09:06 „warum haben wir die jetzt eigentlich immer doppelt?“): beim Planen stehen die eigenen Kerben nur unten, nicht am Fuß (`main` abae56d3); Gefährten und Gegner zeigen ihre weiter am Fuß.

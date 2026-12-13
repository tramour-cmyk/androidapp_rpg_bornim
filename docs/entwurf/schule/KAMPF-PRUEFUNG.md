# Kampf-Doku gegen Projektplan 2.3 · Schule · 13.12.

Auftrag: Chef 13.12., 11:14 („Lies dir nochmal umfassend die MD zu Kampf, Ebenen, Arena, Kerben etc durch, gleich es mit der Projektliste ab, prüfe auf Schlüssigkeit und dann auf die weitere Vorgehensweise.“), 11:15 („Wichtig ist, wie wir weitermachen. Sinnvoll.“). Nur gelesen, nichts am Spiel geändert.

Gelesen (Stand `main` f72a31e, 13.12., 10:56): `docs/PROJEKTPLAN.md` 2.3 bis 2.5 und 4.4.3, `docs/vorgang/2188.md`, `2188.4.md`, `438a.md`, `docs/entwurf/2188-regelseite.md`, `DESIGN-GEGNER.md` 11a, `DESIGN-KAMPF.md`, `DESIGN-AKTIONSPUNKTE.md`, `t313-kerben.md`, `t314-gemeinsam.md`, `tools/godot/meldend.txt`, `godot/tests/logik.txt`; Theodors Zweig `claude/project-thread-99ydu5` (93 Commits über `main`, Spitze b14aa83, 13.12., 10:59) mit seinem Projektplan und seiner Regelseite; voller Lauf auf `main` 49071940952 (13.12., 06:30, Stand 8eba40f), Protokolle aller fünf Teile; `tools/regelcheck.py --namen` am Rechner.

## 1. Kurz

- **Der Abschluss vom 06.12. ist fast erreicht.** Laut Plan sind (2), (3), (4) erledigt (Chef 08.12.). Für (1) liegen alle verlangten Belege vor; nur der Haken des Chefs fehlt.
- **Was zwischen dem Kampf und „fertig“ liegt, kam nach dem 06.12. dazu:** Treffer am Körper und Treffertest, der `main` sperrt (Chef 11.12.); alle Ausgänge eines Angriffs sichtbar (Chef 11.12., 10:56); „Bild rechnet nichts mehr selbst“ mit den meldenden Tests (Chef 08./09.12.). Diese Punkte stehen im Plan, aber nicht als Bedingung des Abschlusses.
- **`main` ist im vollen Lauf rot, sperrend** (Typen in drei Dateien, `blende_2085`). Das gehört nicht zum Kampf, verhindert aber Bedingung (4) „voller Lauf grün“.
- Widersprüche, die unvereinbar sind: keine gefunden. Es fehlen nur Nachträge (Abschnitt 3).

## 2. Stand je Abschlussbedingung (Plan 2.3, Chef 06.12.)

| Nr. | Bedingung | Stand | Beleg |
|---|---|---|---|
| 1 | Bild geht den Weg der Ebene: `ablesen_2188` im vollen Lauf grün, im Testbuild nichts Falsches | **erfüllt, Haken fehlt** | Lauf 49071940952, Teil 2: „ABLESEN2188 138 Kämpfe … 0 Verstöße … gut“. Testbuild 313.8 („Jede Figur geht mit Schritten … keine dreht sich ohne Grund“) ✓, Chef 09.12., 12:14 („313.1 bis 313.14 ✓“). Testbuild 314.4 (Blicke, Drehen) ✓, Chef 10.12., 11:38. Plan Zeile 41: „Haken setzt der Chef nach 313“, nicht gesetzt. |
| 2 | Arena 14 × 10 m, Startabstand, Schussweiten, an Bild und Film abgenommen | **erledigt** | Plan Zeile 41 „Stand 08.12.“; `2188.4.md`: Startaufstellung abgenommen 06.12., 19:5x; Überfall „Passt so“ 06.12., 21:1x. |
| 3 | Kerben auf der Ebene, Staffel nachgerechnet, am Testbuild abgenommen | **erledigt** | Build 307 alle vier ✓ (Chef 07.12., 13:37); Testbuild 313 ✓ (09.12., 12:14). |
| 4 | Tests gesichtet, Überholte gestrichen, voller Lauf grün, auf `main` | **Sichtung erledigt; Lauf heute rot** | Sichtung auf `main` (Chef 09.12., 13:45 „Ja zu Anton“). Lauf 49071940952: sperrend rot `typen` (kampfort.gd 119/118, kerbbild.gd 74/65, probe.gd 141/140) und `blende_2085` (2,2-fach); meldend rot `wolf_mess_438`, `wege_15894`, `dreh_2065`, `biss_2071`. Auch der Lauf davor auf `main` (48968537940, 12.12.) ist rot. |
| zu 2.3 | `regelcheck.py` findet keinen alten Namen im Spiel, Hinweis „SRD 5.1“ heraus | **fast** | `regelcheck.py --namen` am Rechner: „5 alte Namen“, alle in `docs/entwurf/tests-sichtung.md`, die der Wächter nur über einen Kommentar in `godot.yml` (Zeile 1074) liest. Vermutung: Fehltreffer des Wächters, kein Name im Spiel. „SRD“ steht in `godot/` nur noch in Kommentaren (grep), kein sichtbarer Hinweis. |

## 3. Schlüssigkeit: was fehlt oder veraltet ist

Nichts davon ist unvereinbar; Entschiedenes gilt.

1. **Regel „Treffer am Körper“ und die Tabelle „Ausgänge eines Angriffs“** (Chef 11.12., 08:26–08:30, 10:56–10:58) stehen in der Regelseite 2188 nur auf Theodors Zweig, nicht auf `main`.
2. **Chef 12.12., 22:50 „Ja zu 1“** (im Biss darf die Körpermitte in den Umriss; ändert 25.11. nur für den Biss) steht im Plan auf Theodors Zweig und in `werte.json` (`arena.vorstoss.biss.im_umriss`), in keiner Regelseite, auch nicht dort. Die alte Frage „wo landet der Treffer am Schildträger“ (Plan Zeile 73, 709a/709c/1589.4/Ü69) ist damit entschieden; der Eintrag auf `main` nennt sie noch als widersprüchlich.
3. **Haken (1)** fehlt, obwohl 313.8 und 314.4 abgenommen sind (Tabelle oben).
4. **`DESIGN-KAMPF.md` 363** („die Flucht steht immer zur Wahl“) und **`DESIGN-AKTIONSPUNKTE.md` 389** („weit ist die letzte Stufe“) sind seit Chef 07.12. (Plan Zeile 42, (a) und (b)) überholt, tragen aber keinen Hinweis darauf. Gebaut ist die neue Regel noch nicht (Reihe „Raum, Flucht, Kamera“ Schritte 3 bis 4 offen).
5. **Plan Zeile 65** (`wege_15894`, „RATS weicht unter Last“) ist älter als der heutige Stand: im Lauf 49071940952 und auf Theodors Zweig meldet der Test andere Fälle (SLUGS „durch“, Fledermaus, Schamane „ruecken“; Plan 4.4.3 auf dem Zweig, Film 29).
6. **Schritt 5 aus 2188** („Flicken neu messen“: 709, 2181, 2175, 2177, 2178, 2180, 2185, 2098, 2184) ist nirgends als erledigt oder ersetzt geführt. 709, 709.1 und 2181 stehen weiter unter „Vorgänge“ in 2.3. Vermutung: `treffer_koerper_438a` deckt 709, 709.1, 2181, 2077 ab (Ziel „Treffer am Körper“ für jede Art); nicht je Vorgang geprüft.

## 4. Was zwischen heute und „Kampf fertig“ liegt

| Punkt | Chefwort | Stand | Beleg |
|---|---|---|---|
| A · 438a Biss, Schild, Blut, Treffertest | 11.12., 08:26/08:30, 11:08 („Treffertest? Ja“); 12.12., 22:50 | läuft bei Theodor; `treffer_koerper_438a` 800/800 grün, Kerntest 221 gut, 0 rot; Film 33 von zwei Prüfern nicht vorlegbar; Frage zum Effekt „blut“ bei Sokrates | Zweig b14aa83; Plan 4.4.3 auf dem Zweig; Gedächtnis `theodor-438a-film33.md` |
| B · alle Ausgänge sichtbar | 11.12., 10:56–10:58 | Treffer, Biss mit Schild, Biss daneben, Streifer beim Biss gebaut (Zweig); laut Tabelle der Regelseite (Zweig, Stand 11.12.) fehlen: Abwehr mit Schild oder Waffe als benannter Ausgang der Regel, Parade mit Waffe, Ausweichen in der Ebene, Daneben bei Hieben, Rüstung fängt ab (Funken), Deckung | Regelseite 2188 §3 auf dem Zweig |
| C · Fehlschlag-Teil des Treffertests sperrt | 11.12., 12:06 („Fehlschlag-Teil meldet nur“, bis die Ebene das Ausweichen rechnet) | meldet; 177 von 1224 falsch | Plan Zeile 68 auf Theodors Zweig |
| D · Bild rechnet nichts mehr selbst, Rest | 08.12.; 09.12., 07:26 (Tests sperren danach wieder) | offen: Drehen der Gegner in Ruhe in der Ebene (Schritt 4), `_nachbar_stoesst` (e), `wolf_mess_438`, `wege_15894`, `dreh_2065`, `biss_2071` meldend rot; `meldend.txt` hat 13 Muster | Plan Zeilen 68–70; `tools/godot/meldend.txt`; Lauf 49071940952 |
| E · `main` grün | CLAUDE.md 8, Bedingung (4) | rot: `typen` (3 Dateien), `blende_2085` | Lauf 49071940952, Teil 1 |
| F · Wächter, SRD | 2.3 | 5 Treffer, vermutlich Fehltreffer | Abschnitt 2 |

Nicht zu „Kampf fertig“ (laut Plan eigene Punkte danach): Reihe „Raum, Flucht, Kamera“ Schritte 3 bis 6, Schuss für Held und Söldner, Fähigkeiten, enge Orte (Plan Zeilen 41, 42); Ausgleich Kerben gegen `glut2` mit Grak (2.5, Chef entscheidet); Bestiarium-Menü.

## 5. Vorschlag: der Weg bis „Kampf fertig“

Grundsatz: Wer `ebene.gd`, `figur.gd` oder `kampfort.gd` ändert, arbeitet allein darin. Solange Theodor dort baut, startet kein zweiter Kampf-Thread an diesen Dateien.

1. **Jetzt, Chef:** Haken (1) setzen (Frage 1). Dann steht der Abschluss vom 06.12. vollständig; was bleibt, ist der Nachtrag vom 11.12.
2. **Jetzt, ohne Chef, ohne Konflikt:** kleiner Thread „`main` grün“: Typen in `kerbbild.gd` und `probe.gd` nachtragen, Ursache `blende_2085`, Wächter-Fehltreffer (Kommentar in `godot.yml` oder Regel im Wächter). `kampfort.gd` (1 Stelle) erst nach Theodors Merge, weil er dort baut. Kein Test wird geschwächt.
3. **Läuft, Theodor:** 438a fertig: Film vorlegbar, Chef sieht ihn, Ja zu `main`. Mit dem Merge kommen Regelseite §3 und der Treffertest auf `main`; dort fehlt noch der Satz zu 22:50 (Abschnitt 3, Punkt 2). Danach `ablesen_2188` im vollen Lauf neu prüfen, weil 438a das Bild beim Biss ändert (Ruck, Zucken).
4. **Nach 438a, ein Thread (Fable):** Ausgänge sichtbar (Punkt B): die Regel nennt den Ausgang (Schild, Parade, Ausweichen, daneben, Rüstung), die Ebene rechnet ihn, das Bild spielt ihn. Mit dem Ausweichen der Ebene sperrt auch der Fehlschlag-Teil (Punkt C, so vom Chef 11.12., 12:06 vorgesehen). Deckung nach Frage 2. Abnahme: je Ausgang ein kurzer Film mit Ton.
5. **Danach, ein Thread (Opus):** Rest „Bild rechnet nichts mehr selbst“ (Punkt D): Drehen in Ruhe in die Ebene, `_nachbar_stoesst` in die Ebene, Vorstoß gegen Dritte (SLUGS), `wolf_mess_438`. Ende: `meldend.txt` leer, alle Lagetests sperren wieder (Chef 09.12., 07:26).
6. **Schluss:** voller Lauf grün ohne meldende Gruppe; ein Testbuild „Kampf“ mit Prüffragen je Ausgang (Wolfsrudel, Grimmzahn, Goblins, Grak, Wiedergänger); der Chef urteilt am Handy; dann 2.3 Kampf-Haken.
7. **Nebenher, Doku (Sokrates oder Gustav):** Plan Zeilen 65 und 73 auf heute bringen; Hinweise in `DESIGN-KAMPF.md` 363 und `DESIGN-AKTIONSPUNKTE.md` 389 auf Chef 07.12.; Schritt 5 aus 2188 mit dem Treffertest abgleichen und 709, 709.1, 2181, 2077 schließen, wo er sie deckt.

Für und Wider der Reihenfolge 4 vor 5: Für: die Ausgänge sieht der Spieler, Schritt 5 kaum („für den Spieler nichts Sichtbares“, Heinrich 10.12., Plan Zeile 70); Kampf hat oberste Priorität (Chef 13.12., 11:06). Wider: bis Schritt 5 sperren die Lagetests nicht, ein Fehler im Bild fällt nur im Film auf. Rat: 4 vor 5, jeder Film mit zwei Prüfern wie bei Theodor.

## 6. Fragen an den Chef (mit Rat)

1. **Ja zu Haken (1) „Bild geht den Weg der Ebene“?** Belege: `ablesen_2188` 0 Verstöße im vollen Lauf heute früh, 313.8 und 314.4 von dir ✓. Rat: Ja.
2. **Gehört „alle Ausgänge sichtbar“ (dein Wort 11.12., 10:56) zu „Kampf fertig“, Deckung ausgenommen?** Deckung braucht Hindernisse im Kampfort, die erst in der Reihe „Raum, Flucht, Kamera“ (Schritt 3 und 5) kommen. Rat: Ja, Deckung mit Schritt 5 der Reihe.
3. **Gehört der Rest „Bild rechnet nichts mehr selbst“ (Lagetests sperren wieder) zu „Kampf fertig“?** Rat: Ja, als letzter Bau vor dem Testbuild, weil sonst niemand automatisch merkt, wenn das Bild wieder abweicht.

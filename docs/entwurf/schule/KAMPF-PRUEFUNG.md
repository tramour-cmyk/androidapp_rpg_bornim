# Kampf-Doku gegen Projektplan 2.3 · Schule · 13.12.

Auftrag: Chef 13.12., 11:14 („Lies dir nochmal umfassend die MD zu Kampf, Ebenen, Arena, Kerben etc durch, gleich es mit der Projektliste ab, prüfe auf Schlüssigkeit und dann auf die weitere Vorgehensweise.“), 11:15 („Wichtig ist, wie wir weitermachen. Sinnvoll.“). Nur gelesen, nichts am Spiel geändert.

Gelesen (Stand `main` f72a31e, 13.12., 10:56): `docs/PROJEKTPLAN.md` 2.3 bis 2.5 und 4.4.3, `docs/vorgang/2188.md`, `2188.4.md`, `438a.md`, `docs/entwurf/2188-regelseite.md`, `DESIGN-GEGNER.md` 11a, `DESIGN-KAMPF.md`, `DESIGN-AKTIONSPUNKTE.md`, `t313-kerben.md`, `t314-gemeinsam.md`, `tools/godot/meldend.txt`, `godot/tests/logik.txt`; Theodors Zweig `claude/project-thread-99ydu5` (93 Commits über `main`, Spitze b14aa83, 13.12., 10:59) mit seinem Projektplan und seiner Regelseite; voller Lauf auf `main` 49071940952 (13.12., 06:30, Stand 8eba40f), Protokolle aller fünf Teile; `tools/regelcheck.py --namen` am Rechner.

## 1. Kurz

- **Der Abschluss vom 06.12. ist zu drei Vierteln erreicht.** Laut Plan (Zeile 41) sind (2) Arena, (3) Kerben und aus (4) die Sichtung erledigt (Chef 08.12., rote Tests „bekannt rot“). Für (1) liegen alle verlangten Belege vor; nur der Haken des Chefs fehlt. Offen bleibt aus (4) „voller Lauf grün“.
- **Was zwischen dem Kampf und „fertig“ liegt, kam nach dem 06.12. dazu:** Treffer am Körper und Treffertest, der `main` sperrt (Chef 11.12.); alle Ausgänge eines Angriffs sichtbar (Chef 11.12., 10:56); „Bild rechnet nichts mehr selbst“ mit den meldenden Tests (Chef 08./09.12.). Diese Punkte stehen im Plan, aber nicht als Bedingung des Abschlusses. Messlatte für 2.3 bleibt „Fertig genug“ (Chef 04.12., 10:50, Plan Zeile 40): „am Handy in normaler Geschwindigkeit erkennbar, wer wen trifft; was darüber hinausgeht, ist später“.
- **`main` ist im vollen Lauf rot, sperrend:** fehlende Typen in drei Kampfdateien (`kampfort.gd`, `kerbbild.gd`, `probe.gd`) und `blende_2085` (Kampf Ratte). Beides ist seit 09.12. als Fund bekannt (Plan Zeile 67) und verhindert Bedingung (4) „voller Lauf grün“.
- Widersprüche, die unvereinbar sind: keine gefunden. Es fehlen nur Nachträge (Abschnitt 3).

## 2. Stand je Abschlussbedingung (Plan 2.3, Chef 06.12.)

| Nr. | Bedingung | Stand | Beleg |
|---|---|---|---|
| 1 | Bild geht den Weg der Ebene: `ablesen_2188` im vollen Lauf grün, im Testbuild nichts Falsches | **erfüllt, Haken fehlt** | Lauf 49071940952, Teil 2: „ABLESEN2188 138 Kämpfe … 0 Verstöße … gut“. Testbuild 313.8 („Jede Figur geht mit Schritten … keine dreht sich ohne Grund“) ✓, Chef 09.12., 12:14 („313.1 bis 313.14 ✓“). Testbuild 314.4 (Blicke, Drehen) ✓, Chef 10.12., 11:38. Plan Zeile 41: „Haken setzt der Chef nach 313“, nicht gesetzt. Die Testbuilds danach (315, 316, 318) galten laut Plan anderen Punkten (Relief, Wetter); einen Kampffund daraus habe ich im Plan nicht gefunden. |
| 2 | Arena 14 × 10 m, Startabstand, Schussweiten, an Bild und Film abgenommen | **erledigt** | Plan Zeile 41 „Stand 08.12.“; `2188.4.md`: Startaufstellung abgenommen 06.12., 19:5x; Überfall „Passt so“ 06.12., 21:1x. |
| 3 | Kerben auf der Ebene, Staffel nachgerechnet, am Testbuild abgenommen | **erledigt** | Build 307 alle vier ✓ (Chef 07.12., 13:37); Testbuild 313 ✓ (09.12., 12:14). |
| 4 | Tests gesichtet, Überholte gestrichen, voller Lauf grün, auf `main` | **Sichtung erledigt; Lauf heute rot** | Sichtung auf `main` (Chef 09.12., 13:45 „Ja zu Anton“). Lauf 49071940952: sperrend rot `typen` (kampfort.gd 119/118, kerbbild.gd 74/65, probe.gd 141/140) und `blende_2085` (2,2-fach); meldend rot `wolf_mess_438`, `wege_15894`, `dreh_2065`, `biss_2071`. Auch der Lauf davor auf `main` (48968537940, 12.12.) ist rot. |
| zu 2.3 | `regelcheck.py` findet keinen alten Namen im Spiel, Hinweis „SRD 5.1“ heraus | **fast** | `regelcheck.py --namen` am Rechner: „5 alte Namen“, alle in `docs/entwurf/tests-sichtung.md`, die der Wächter nur über einen Kommentar in `godot.yml` (Zeile 1074) liest. Vermutung: Fehltreffer des Wächters, kein Name im Spiel. „SRD“ steht in `godot/` nur noch in Kommentaren, in `godot/LIESMICH.md` 15 und als Prüfwort in `godot/tests/menue_test.gd` 158 (grep); einen sichtbaren Hinweis im Spiel habe ich nicht gefunden. |

## 3. Schlüssigkeit: was fehlt oder veraltet ist

Nichts davon ist unvereinbar; Entschiedenes gilt.

1. **Regel „Treffer am Körper“ und die Tabelle „Ausgänge eines Angriffs“** (Chef 11.12., 08:26–08:30, 10:56–10:58) stehen in der Regelseite 2188 nur auf Theodors Zweig, nicht auf `main`.
2. **Chef 12.12., 22:50 „Ja zu 1“** (im Biss darf die Körpermitte in den Umriss; ändert 25.11. nur für den Biss) steht im Plan auf Theodors Zweig und in `werte.json` (`arena.vorstoss.biss.im_umriss`), in keiner Regelseite, auch nicht dort. Die alte Frage „wo landet der Treffer am Schildträger“ (Plan Zeile 73: „war widersprüchlich belegt“) ist durch Chef 11.12., 08:26–08:30 entschieden (Regelseite auf dem Zweig: „Ersetzt 709c … und die Vertretung vom 25.11.“); 22:50 ändert 25.11. nur für den Biss. Auf `main` steht beides noch nicht in der Regelseite.
3. **Haken (1)** fehlt, obwohl 313.8 und 314.4 abgenommen sind (Tabelle oben).
4. **`DESIGN-KAMPF.md` 363** („die Flucht steht immer zur Wahl“) und **`DESIGN-AKTIONSPUNKTE.md` 389** („weit ist die letzte Stufe“) sind seit Chef 07.12. (Plan Zeile 42, (a) und (b)) überholt, tragen aber keinen Hinweis darauf. Gebaut ist die neue Regel noch nicht (Reihe „Raum, Flucht, Kamera“ Schritte 3 bis 4 offen).
5. **Plan Zeile 65** (`wege_15894`, „RATS weicht unter Last“) ist älter als der heutige Stand: im Lauf 49071940952 meldet der Test BATS „durch“ 2 und SHAMANS „ruecken“ 1, RATS nicht; auf Theodors Zweig kommt SLUGS „durch“ 4 dazu (seit der tiefen Abwehr, Plan 4.4.3 auf dem Zweig, Film 29).
6. **Schritt 5 aus 2188** („Flicken neu messen“: 709, 2181, 2175, 2177, 2178, 2180, 2185, 2098, 2184) ist nirgends als erledigt oder ersetzt geführt. 709, 709.1 und 2181 stehen weiter unter „Vorgänge“ in 2.3. Vermutung: `treffer_koerper_438a` deckt 709, 709.1, 2181, 2077 ab (Ziel „Treffer am Körper“ für jede Art); nicht je Vorgang geprüft.

## 4. Was zwischen heute und „Kampf fertig“ liegt

| Punkt | Chefwort | Stand | Beleg |
|---|---|---|---|
| A · 438a Biss, Schild, Blut, Treffertest | 11.12., 08:26/08:30, 11:08 („Treffertest? Ja“); 12.12., 22:50 | läuft bei Theodor; `treffer_koerper_438a` 800/800 grün, Kerntest 221 gut, 0 rot; Film 33 von zwei Prüfern nicht vorlegbar; Frage zum Effekt „blut“ bei Sokrates | Zweig b14aa83; Plan 4.4.3 auf dem Zweig; Gedächtnis `theodor-438a-film33.md` |
| B · alle Ausgänge sichtbar | 11.12., 10:56–10:58 | Treffer, Biss mit Schild, Biss daneben, Streifer beim Biss gebaut (Zweig); laut Tabelle der Regelseite (Zweig, Stand 11.12.) fehlen: Abwehr mit Schild oder Waffe als benannter Ausgang der Regel, Parade mit Waffe, Ausweichen in der Ebene, Daneben bei Hieben, Rüstung fängt ab (Funken), Deckung | Regelseite 2188 §3 auf dem Zweig |
| C · Fehlschlag-Teil des Treffertests sperrt | 11.12., 12:06 („Fehlschlag-Teil meldet nur“, bis die Ebene das Ausweichen rechnet) | meldet; 177 von 1224 falsch (Stand Film 27 bis 29) | Plan auf Theodors Zweig, Zeile 68 (damals 166) und 4.4.3 |
| D · Bild rechnet nichts mehr selbst, Rest | 08.12.; 09.12., 07:26 (Tests sperren danach wieder) | offen: Drehen der Gegner in Ruhe in der Ebene (Schritt 4), `_nachbar_stoesst` (e), `wolf_mess_438`, `wege_15894`, `dreh_2065`, `biss_2071` meldend rot; `meldend.txt` hat 12 Muster | Plan Zeilen 68–70; `tools/godot/meldend.txt`; Lauf 49071940952 |
| E · `main` grün | CLAUDE.md 8, Bedingung (4) | rot: `typen` (3 Dateien), `blende_2085` | Lauf 49071940952, Teil 1 |
| F · Wächter, SRD | 2.3 | 5 Treffer, vermutlich Fehltreffer | Abschnitt 2 |

Nicht zu „Kampf fertig“ (laut Plan eigene Punkte danach): Reihe „Raum, Flucht, Kamera“ Schritte 3 bis 6, Schuss für Held und Söldner, Fähigkeiten, enge Orte (Plan Zeilen 41, 42); Deckung als Ausgang (Sokrates 11.12., 11:09: „eigener Punkt, eigener Thread später“, Plan auf Theodors Zweig); Ausgleich Kerben gegen `glut2` mit Grak (2.5, Chef entscheidet).

Offen in 2.3, ohne Kampfdateien: **Bestiarium-Menü** je Held (Plan Zeile 55; Chef 10.12., 11:58 „nicht vergessen“, 12:38 Einbau neben der Chronik).

## 5. Vorschlag: der Weg bis „Kampf fertig“

Grundsatz: Wer `ebene.gd`, `figur.gd` oder `kampfort.gd` ändert, arbeitet allein darin. Solange Theodor dort baut, startet kein zweiter Kampf-Thread an diesen Dateien.

1. **Jetzt, Chef:** Haken (1) setzen (Frage 1). Zusammen mit Schritt 2 („main grün“) steht dann der Abschluss vom 06.12. vollständig; was bleibt, ist der Nachtrag vom 11.12. `ablesen_2188` sperrt nach Schritt 5 ohnehin wieder und hält (1) danach fest.
2. **Jetzt, ohne Chef:** kleiner Thread „`main` grün“: Typen in `kerbbild.gd` und `probe.gd` nachtragen, Wächter-Fehltreffer (Regel im Wächter, nicht `godot.yml`, das auch Theodor ändert). Nach Theodors Merge: `kampfort.gd` (1 Stelle) und die Ursache von `blende_2085` (misst „Kampf Ratte“ beim Vorwärmen; Theodor bringt neue Effekte). Kein Test wird geschwächt.
3. **Läuft, Theodor:** 438a fertig: Film vorlegbar, Chef sieht ihn, Ja zu `main`. Mit dem Merge kommen Regelseite §3 und der Treffertest auf `main`; dort fehlt noch der Satz zu 22:50 (Abschnitt 3, Punkt 2). Danach `ablesen_2188` im vollen Lauf neu prüfen, weil 438a das Bild beim Biss ändert (Ruck, Zucken).
4. **Nach 438a, ein Thread (Fable):** Ausgänge sichtbar (Punkt B, Umfang nach Frage 2): die Regel nennt den Ausgang (Schild, Parade, Ausweichen, daneben, Rüstung), die Ebene rechnet ihn, das Bild spielt ihn; dazu 1627 (Trefferbild je Angriff) und 2091 (Treffer-Bewegung Goblins, Kobold). Mit dem Ausweichen der Ebene sperrt auch der Fehlschlag-Teil (Punkt C, Chef 11.12., 12:06). Mitgeben: die offenen Funde aus Theodors Filmen 25 bis 33 (Plan 4.4.3 auf seinem Zweig). Abnahme: je Ausgang ein kurzer Film mit Ton.
5. **Danach, ein Thread (Opus):** Rest „Bild rechnet nichts mehr selbst“ (Punkt D): Drehen in Ruhe in die Ebene, `_nachbar_stoesst` in die Ebene, Vorstoß gegen Dritte (SLUGS), `wolf_mess_438`, Anspringen des Wolfs ohne Schritte der Ebene (`punkte_2147`, Plan Zeile 71). Ende: `meldend.txt` leer, alle Lagetests sperren wieder (Chef 09.12., 07:26; so entschieden, keine Frage).
6. **Parallel, jederzeit:** Bestiarium-Menü (eigener Thread, berührt keine Kampfdateien).
7. **Schluss:** voller Lauf grün ohne meldende Gruppe; ein Testbuild „Kampf“ mit Prüffragen je Ausgang (Wolfsrudel, Grimmzahn, Goblins, Grak, Wiedergänger); der Chef urteilt am Handy; dann 2.3 Kampf-Haken.
8. **Doku nach Theodors Merge (Sokrates oder Gustav):** Plan Zeile 65 auf heute bringen; Hinweise in `DESIGN-KAMPF.md` 363 und `DESIGN-AKTIONSPUNKTE.md` 389 auf Chef 07.12.; jeden Vorgang aus 2.3 (709, 709.1, 1627, 2091, 2181, 2077, 506.2, 1032, 2174, 494, 2188.3, 2188.5, 2188.6) und aus 2188 Schritt 5 (2175, 2177, 2178, 2180, 2185, 2098, 2184) zuordnen: schließen, wo der Treffertest ihn deckt, in Schritt 4 oder 5 aufnehmen, oder nach dem Meilenstein.

Für und Wider der Reihenfolge 4 vor 5: Für: die Ausgänge sieht der Spieler, Schritt 5 kaum („für den Spieler nichts Sichtbares“, Heinrich 10.12., Plan Zeile 70); Kampf hat oberste Priorität (Chef 13.12., 11:06). Wider: bis Schritt 5 sperren die Lagetests nicht, ein Fehler im Bild fällt nur im Film auf. Rat: 4 vor 5, jeder Film mit zwei Prüfern wie bei Theodor.

## 6. Fragen an den Chef (mit Rat)

1. **Ja zu Haken (1) „Bild geht den Weg der Ebene“?** Belege: `ablesen_2188` 0 Verstöße im vollen Lauf heute früh, 313.8 und 314.4 von dir ✓; der Plan sagt „Haken setzt der Chef nach 313“. Rat: Ja; 438a ändert das Bild beim Biss, darum prüft der Schluss-Testbuild es noch einmal mit.
2. **Gehören alle Ausgänge (dein Wort 11.12., 10:56: Schild, Parade, Ausweichen, daneben, Rüstung) zu „Kampf fertig“, oder reicht „erkennbar, wer wen trifft“ (dein Wort 04.12.)?** A: alle Ausgänge sichtbar. B: nur Treffer gegen Fehlschlag erkennbar (das liefert 438a), der Rest später. Deckung kommt so oder so später mit den Hindernissen. Rat: A, weil 2.3 „jeder Angriff sichtbar“ verlangt und dein Wort vom 11.12. jünger ist; es kostet einen Fable-Thread.

Inhaltlich gegengeprüft von: zwei unabhängigen Prüfern (Belege; offene Frage „Was fehlt, was widerspricht sich?“), 13.12.; alle Befunde eingearbeitet (12 statt 13 Muster, „(4) nur Sichtung erledigt“, Abschluss erst mit „main grün“, Bestiarium, Vorgänge zuordnen, „Fertig genug“, Theodors Funde mitgeben, Frage 3 als entschieden gestrichen, Deckung von Sokrates 11.12. schon zurückgestellt).

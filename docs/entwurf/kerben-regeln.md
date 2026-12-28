# Regeln des alten Kampfs im Kerbenweg: Inventur

Sitzung „Berta Regeln in Kerben“, 08.12., Stand Zweig `claude/kerben-an-1796726482` (0465508). Auftrag Chef 08.12., 21:1x: „Umsetzung von Regeln ins neue Kerbensystem … einmal quertesten“.

**Wie verglichen:** `godot/regeln/mars.gd` (alter Weg: `_skip_to_choice`, `_perform`, `_foe_turn`, `_strike`, `_brs_waffe`, `_tick`) Zeile für Zeile gegen `godot/regeln/kerbe.gd` (Kerbenweg: `handeln`, `held_zug`, `held_schlag`, `gegner_zug`, `auf_held`). Der Kerbenweg rechnet Waffenhieb und Funkenpfeil des Helden und jeden Gegnerschlag selbst; alle übrigen Zauber, Kampfhandlungen, Trank, Wurf, Flucht und `_hurt` laufen weiter durch den alten Code. Lücken liegen darum fast alle in `held_schlag` und `auf_held` und am Zugbeginn.

**Belege am Lauf (08.12., Rechner, Kerben an):** `mars_regeln` 8 abweichend und Abbruch; `probekampf_1020` FALSCH 6; `schirm_833` „kein Gegnerzug gefunden“. Mit Kerben aus: `mars_regeln` 1 abweichend („Rudel: Wolf flieht nicht“), also **kein** Verlust durch die Kerben, sondern seit 1589.2 überholt (Zeile 62).

**Urteil:** a lebt · b fehlt, Übertragung klar · c fehlt, braucht Entscheidung · d bewusst ersetzt.

**Zahlen: a 31 · b 26 · c 12 (in 5 Fragen und einer Nachfrage) · d 14 · zusammen 83.** (Stand 08.12., 22:16: Regel 60 von b nach c, siehe Frage 6.) Dazu 4 Funde außerhalb (unten).

Zeilen in `mars.gd` (M) und `kerbe.gd` (K) nach Stand 0465508. GLUT = `DESIGN-GLUT.md`, AP = `DESIGN-AKTIONSPUNKTE.md`, BRS = `DESIGN-BRS.md`, GEG = `DESIGN-GEGNER.md`.

## Zustände

| Nr. | Regel | alt | Kerbenweg | Quelle | Test | Urteil |
|---|---|---|---|---|---|---|
| 1 | Gift, Brand, Blutung schaden zu Beginn des eigenen Zugs | M 1479–1483, 1907–1924 | fehlt: K 440 (`zug_beginnen`) und K 1268 (`gegner_zug`) rufen `_tick` nie | BRS 7 (5); `werte.json` „zustaende“ (870.6) | mars_regeln 222 | b |
| 2 | Zustände zählen herunter und enden mit Zeile | M 1898–1906, 1929 | fehlt (wie 1) | wie 1 | mars_regeln 223 | b |
| 3 | Betäubt (Zustand): Zug fällt aus, danach 3 Züge Schutz | M 1896, 1927, 1850, 1883 | nur eigenes Feld `betaeubt` für Kroggs Überfall (K 452); Zustand STUN wirkt weder bei Held noch Gegner | GLUT Regel 1 „Betäubt: Zug fällt aus wie heute“ | mars_regeln 240–242 | b |
| 4 | Kritischer Treffer mit Klinge: Blutung 3 Züge | M 2780 | fehlt in K 1099–1111; über Kampfhandlungen lebt es (K 953 → M 2736) | `werte.json` „monsterregeln“ _quelle („Schnitt blutet, Wucht betäubt bei kritisch“) | mars_regeln 213 | b |
| 5 | Kritischer Treffer mit Wucht: zu 50 % betäubt | M 2782 | fehlt wie 4 | wie 4 | keiner | b |
| 6 | Verlangsamt, Geschwächt: Treffer −10; Geschwächt: Schaden × 0,8 (Held und Gegner) | M 2713–2731, 2747, 2175, 2979 | fehlt in K 1092 und K 1157, 1184 | `werte.json` „zustaende“ treffer, schaden_faktor | mars_regeln 249 (nur die Funktion) | b |
| 7 | Geblendet, Betrunken: Angriff mit Ungunst | M 1711–1715 | fehlt in K 1092, 1157 | STATUS_DESC M 175; Rausch aus der Welt (`aufruf.gd` 231) | keiner | b |
| 8 | Betrunken: Flucht mit Ungunst | M 1749 | K 869 → M 1742 | 532 | mars_regeln 161 | a |
| 9 | Sonderregel beim Treffer eines Gegners: Gift (Hundertfüßer; die Spinne sagt ihren Biss an, 78), Blendung (Fledermaus 20 %), Blutung (Riesenegel 30 %), Lähmung (Grabhund; Elfen immun) | M 1937–1959, 2186 | fehlt nach K 1186 | BRS 7 (5); `werte.json` „monsterregeln“ sonder; AP 353 „Lähmung bei Treffer“ | untote_506 | b |
| 10 | Kroggs Überfall: erster Treffer × 1,6, betäubt | M 1946, 2976 | K 1369–1373 (Chance statt Abwehrprobe, wie glut2 550) | `werte.json` „merkmale“ ueberfall | kerbe_930 | a |
| 11 | Widerstand: Abwehrprobe, Steinblut, Immunität je Art, Boss schüttelt Betäubung ab, Abwehr der Ausrüstung | M 1847–1885 | derselbe Code, greift, sobald Zustände entstehen | BRS 7 (5) | mars_regeln 256–271 | a |
| 12 | Alchemistenfeuer setzt 2 Züge in Brand | M 1803 | K 775 → M 1783 (entsteht; Wirkung fehlt mit 1) | 935 | wurf_935 | a |
| 13 | Kräutertrank nimmt Zustände (Rausch bleibt) | M 1762 | K 793 → M 1757 | 532 | keiner | a |
| 14 | Blutflügler: × 1,5 Schaden gegen Blutende, Zeile | M 2166–2170 | fehlt in K 1184 | BRS 7 Gegenwirkung; `werte.json` „gegenwirkung“ | keiner | b |
| 15 | Zustandszeichen in jeder Meldung | M 2673 | derselbe Code | 296.2 | mars_regeln 224 | a |

## Lage und Eröffnung

| Nr. | Regel | alt | Kerbenweg | Quelle | Test | Urteil |
|---|---|---|---|---|---|---|
| 16 | Reihenfolge nach Initiative (Gewandtheit, Stufe, Streuung) | M 529–540, 706 | Gruppe, dann Gegner (K 412–422) | GLUT 1 „Lesen, Planen, Antworten“; glut2.py | kerbe_930 | d |
| 17 | Hinterhalt (AMBUSHED): Gegner ziehen zuerst | M 541 | nur nähere Aufstellung (`arena.gd` 76); zuerst ziehen sie nur mit Merkmal Überfall (K 406) | GLUT Regel 4 „beim Überfall nah“ | mars_regeln 173 (prüft nur die Liste) | b |
| 18 | Von hinten (HERO_FIRST): Gegner verlieren den ersten Zug | M 543–546, 1494–1497 | fehlt | BRS 7 „Schleichen und Hinterhalt“; GLUT Regel 4, 11 | mars_regeln 181 | c (Frage 1) |
| 19 | Atemlos: Initiative −25, Zeile | M 530, 711, 1339 | ohne Wirkung (keine Initiative), Zeile fehlt | `werte.json` „proben“ | keiner | c (Frage 1) |
| 20 | Späher vor dem Kampf verjagen (Einschüchtern) | M 1319, 1399 | derselbe Code vor K 400 | 841 | einschuechtern_841 | a |
| 21 | Krogg schlägt zuerst (Merkmal Überfall) | M 547 | K 406–408 | `werte.json` ueberfall | mars_regeln „Krogg überfällt zuerst“ | a |
| 22 | Rauchbündel: Kroggs erster Schlag geht fehl | M 1351, 2141–2155 | K 404, 1130–1134 | D4.1, 1222; Chef 08.12., 16:24 R4 | rauch_1222 | a |
| 23 | Zeilen zu Beginn: „gut gestärkt“, „außer Atem“; Leben zu Kampfbeginn merken | M 1335–1341 | fehlt: K 400 ruft `_opening` nicht | 399.2, 1567 | mars_regeln _fed | b |
| 24 | Satt: Treffer +5, Schaden × 1,1 | M 2715, 2729 | fehlt in K 1092, 1109 | `werte.json` „zustaende“ satt | mars_regeln _fed | b |
| 25 | Ansage jedes Gegners als Zeile im Bericht, Zeichenzeile | M 1345, 2428–2442 | fehlt; die Ansage steht nur im Chip, je nach Lesestufe | GLUT 5 (was der Held sieht, hängt an der Lesestufe); Bauplan Stufe 3, 5 | schirm_833 mittelbar | d (offen bei „Kampf lesbar“) |
| 26 | Eingebungen zu Ansagen | M 2453–2455, 2491 | nur „offen“ (K 1188) | Projektplan 2.3 „Eingebung zum Wechsel mit Kerben“ (Chef 08.12., 16:24: „nicht jetzt“) | eingebung_1296 | d (offen) |
| 27 | Ring erklärt beim ersten Ring (`[219T.erster]`) | M 2450–2452 | fehlt vor K 1171 | 785.12 | keiner | b |

## Held

| Nr. | Regel | alt | Kerbenweg | Quelle | Test | Urteil |
|---|---|---|---|---|---|---|
| 28 | Ein Angriff je Zug (kein Extra-Angriff, kein Zweiwaffenkampf) | M 1812 | K 947–965 (ein Tun, Regel 6) | BRS 7 (3) | mars_regeln 18–21; Zeile 21 zählt Antworten (Gegenschlag, Wachschuss) als Hiebe: Test anpassen, Urteil d nach GLUT Regel 7 | a |
| 29 | Waffenschlag: Treffer gegen Abwehr, Schaden, kritisch nach 952 D | M 2736–2775 | K 1061–1111 | BRS 7 | kerbe_930, kerbe_rechnung_930 | a |
| 30 | Güte der Waffe im Schaden | M 2746 | fehlt in K 1079 | 870.6 | keiner | b |
| 31 | „kritisch +x %“ der Ausrüstung; Zauberschaden der Ausrüstung beim Funkenpfeil | M 2756, 2793 | fehlt in K 1099, 1071 | BRS „Zusatzeigenschaften“ (870a 6 A) | keiner | b |
| 32 | Gezogene Zweitwaffe rechnet mit ihrer eigenen Gruppe | M 2742 | K 651–658 nimmt immer die Hauptwaffe des Kampfblatts | 870.2 | mars_regeln 21 mittelbar | b |
| 33 | Finte, Ruhige Hand (nächster Schlag +Treffer), Beistand (+Treffer) | M 2750–2751 | fehlt in K 1092 | `werte.json` „handlungen“, „zauber“ | keiner | b |
| 34 | Am eigenen Zug: Beistand zählt herunter, Auf Abstand und Schildwall enden, Griff löst sich | M 1522–1528 | fehlt in K 860 | 870.5 | keiner | b |
| 35 | Auf Abstand: wer im Nahkampf angreift, läuft zuerst in die Spitze | M 2128–2131 | fehlt in K 1128 | 870.5 | keiner | b |
| 36 | Schildwall: der Nachbar fängt den Schlag | M 2122–2126 | fehlt; ohne Wirkung, solange nur der Held Ziel ist (Zeile 60) | 870.5 | keiner | c (Frage 3) |
| 37 | Griff: der Gegriffene kommt nicht vom Fleck und flieht nicht | M 2323, 2594, 2608 | Flucht lebt (M 2608), der Weg nicht (K 1224) | 870.5 | keiner | b |
| 38 | Stich aus dem Hinterhalt nur als erster eigener Schlag | M 989, 2752 | K 1061 merkt den Schlag nicht | 870.5 | keiner | b |
| 39 | Kampfhandlungen und Zauber selbst (Wuchtschlag, Schädelstoß, Durchschlag, Zwei auf einmal, Glutstrahlen, Fächer, Glutkugel, Arkanpfeil, Gleißstrahl, Wundsegen je Kampf, Bannschild einmal, Arkanhaut, Beistand) | M 1589–1692 | K 920–956 → derselbe Code; Kosten nach Regel 6 | BRS 7 (3), 12 | kerbe_930; mars_regeln _row_spell | a |
| 40 | Schwäche, Stärke, immun als Faktor | M 2814–2819 | K 1108 | BRS 7 (870a 8 A) | kerbe_rechnung_930 | a |
| 41 | Zeile beim ersten Mal („ist verwundbar gegen …“), Wissen im Ziel-Tipp | M 2820–2826 | fehlt in K 1108 | `[870.14.schwach]` | keiner | b |
| 42 | Gegenwirkung bei Waffe und Funkenpfeil: Rudel flieht vor Feuer, Wildschwein wird rasend (× 1,5), Schleim teilt sich, Wiedergänger bleibt nach Feuer oder Licht liegen | M 2877–2950, 2164 | K 1112 kennt nur das Netz; über Wurf und die übrigen Zauber lebt es; rasend fehlt in K 1184 | BRS 7 Gegenwirkung; glut2 2157 (f) | untote_506, feuer_915 | b |
| 43 | Fledermaus flattert: 20 % Fehlschlag im Nahkampf | M 2761 | Ungunst −25 auf das Tun, Antworten ohne (K 1087) | `werte.json` „kerbe“ „_ungunst“; GLUT 21; glut2 27 | kerbe_930 | d |
| 44 | Perfekter Ring: kein Schaden, Held weicht aus | M 2156, 2226 | K 1177–1180, dazu Goldkerbe (Regel 12) | 949 | kerbe_930 | a |
| 45 | Perfekter Ring: freie Antwort (Rückschlag; mit Dolch hinter den Gegner; Gebet; Flammen) | M 2202–2247 | fehlt | 219.3, 870a 3 A; dagegen BRS 7 „Riposte bleibt Fähigkeit des Duellanten“, GLUT Regel 12 | ring_perfekt | c (Frage 2) |
| 46 | Guter Ring: halber Schaden, Zeile | M 2171–2173 | Anteil K 1172; Zeile fehlt | 72.11 | keiner | b |
| 47 | Ring nur bei Schlägen mit Ring; Autopilot nimmt „gut“ | M 2054–2059 | K 1164–1171 | 1048 A; R1 (Chef 08.12., 16:24) | kerbe_930 | a |
| 48 | Warten und Abwehr: Angriff auf den Wartenden mit Nachteil, Ducken vor „Anlegen“ | M 1706, 2040 | Wehr (K 1136, 1147) | GLUT Regel 14; AP 426 „kein Ducken“ | kerbe_930 | d |
| 49 | Decken | M 1020, 1532 | fehlt | GLUT Regel 14 (Kapitel 2) | keiner | d |
| 50 | Reihen: Deckung hinten, Nahkampf von hinten und Schütze vorn mit Nachteil | M 1696–1705, 1719 | ohne Wirkung; Tausch kostet den freien Schritt (K 804) | Chef 29.11., 17:50 (1589.6, keine Reihe im Kampf); GLUT Regel 5 | kerbe_930 | d |
| 51 | Waffe wechseln | M 1728 | K 823 (frei, einmal je Zug) | GLUT Regel 10 | kerbe_930 | a |
| 52 | Trank trinken und geben | M 1757 | K 787 (1 Kerbe, Zug geht weiter) | GLUT Regel 10 | kerbe_930 | a |
| 53 | Wurf (Alchemistenfeuer, Weihwasser nur gegen Untote) | M 1783, 1048 | K 766 | 935; Chef 08.12., 16:24 R4 | wurf_935 | a |
| 54 | Flucht: Probe Gewandtheit, nie vor einem Boss | M 1735–1754 | K 865–872, dazu Nachsetzen | GLUT Regel 13 | mars_regeln 157–163 | a |
| 55 | Kraft schöpfen, einmal je Kampf | M 1662 | K 920 | GLUT Regel 11 | kerbe_930 | a |
| 56 | Letzter Atemzug, Untotenzähigkeit, kein Tod vor der ersten Wahl | M 2535–2553 | derselbe Code (`_hurt`) | 534, 506 | untote_506 | a |
| 57 | Held fällt: verloren; Gefährte: bewusstlos | M 2578–2584 | derselbe Code | 72 | kerbe_930 | a |
| 58 | Autopilot: nie gegen Bosse, nie unter einem Drittel Leben; Kraft schöpfen in Not; kein Feuer gegen Wölfe | M 1205–1211, 1071, 1078 | M 1205, K 713–731 | 705a B; Chef 08.12., 17:1x | autopilot-Tests | a |
| 59 | Autopilot: starke Ansage sperrt; Gefährten heilen, Flächenzauber, Zauber nur wenn stärker als die Waffe, Mana-Rücklage | M 1213, 1064–1101 | Vorschlag nach GLUT 7.1 (K 707) | R1 (Chef 08.12., 16:24); GLUT 7.6 „Held Auto spielt mit dem Vorschlag“ | kerbe_rechnung_930 | d |
| 60 | „Schnell ›“: leichter Kampf in einem Zug, Schaden nach Stufenabstand | M 1433–1466, 834 | wieder an (Chef 15.12., 11:17 „57, ja, unbedingt“): zu Beginn „Kämpfen/Schnell“, im Kampf „Schnell ›“; `mars.quick` beginnt mit `kerbe.gd` `beginnen` und spielt den Vorschlag (`act`), Schaden über `_hurt` mit `quick_harm`; vorher seit cba1b3d gesperrt | 259, 785.10 | schnell_78510 | a |

## Gegner

| Nr. | Regel | alt | Kerbenweg | Quelle | Test | Urteil |
|---|---|---|---|---|---|---|
| 61 | Ziel nach Denkweise, auch Gefährten | M 2292 (`Arena.ziel`) | immer der Held (K 595, 1275) | GEG 2, 3; GLUT 7.6 nennt den Söldner | arena-Tests | c (Frage 3) |
| 62 | Rudel flieht, wenn der Anführer fällt | M 2592 (nicht Angreifbare sofort), M 2575 (übrige ab der Hälfte, angesagt) | derselbe Code über `_hurt`, K 555, 1280 | GEG 6 (1589.2) | mars_regeln _pack_flees: auch mit Kerben aus rot, erwartet die alte Sofortflucht | a (Test überholt, Fund 1) |
| 63 | Flucht einzelner (allein, Ratte, Goblins nach Graks Fall), einen Zug vorher angesagt | M 2607, 2634 | K 555, 1280–1283 | GEG 6; Chef 08.12., 16:24 R4 | ring_597, flucht-Tests | a |
| 64 | Schlag des Gegners: beste Abwehr, Schaden, nie kritisch, Bannschild und Arkanhaut ziehen ab | M 2967–2979 | K 1154–1186 | BRS 7; 870.6a 3 A | kerbe_930 | a |
| 65 | Zusatzschaden je Ansage (Schwerer Hieb 0,82, Anlegen 0,64 …) | M 2974 | großer Schlag einheitlich × 1,6 (K 1335, 1365) | `werte.json` „kerbe“ „_ring“; GLUT Regel 16 | kerbe_rechnung_930 | d |
| 66 | Schwerer Hieb bricht ab einem Fünftel Leben | M 2565 | Taumeln (K 1390) | GLUT Regel 19 (1352a A) | kerbe_930 | a |
| 67 | Prankenhieb | M 280, 2384 | K 1352–1360 | GLUT Regel 21 | kerbe_930 | a |
| 68 | Anspringen (Wolf, Grimmzahn): hält am Platz, wirft um, aufstehen ohne Zugverlust (702 C), Sprung ins Leere nach Platzwechsel | M 2037, 2190–2193, 1484–1490 | Wolf ohne Sonderregel; nur Grimmzahn reißt um (K 1375) | AP 340 „Anspringen: Biss, der umreißt“; GLUT Regel 1; „monsterregeln“ wolf KNOCKDOWN | mars_regeln 124 | c (Frage 4) |
| 69 | Einkreisen: alle Wölfe beißen | M 1987, 2021–2028 | fehlt | AP 341 | absicht_1049 | c (Frage 5) |
| 70 | Jungwolf beißt nur mit seiner Chance, sonst knurrt er (Zeile) | M 2286, 1980 | Chance K 1374; Zeile fehlt | 399.2b | mars_regeln _cub_chance | b |
| 71 | Gift sammeln (Spinne): starker Biss, Gift | M 285, 2176 | großer Schlag mit Ring; vergiftet hat der Biss auch alt nicht (Spinne in OWN_INTENTS, M 1950: keine Sonderregel beim Treffer); seit 28.12. vergiftet jeder Biss, der trifft, wenn die Abwehrprobe misslingt (Chef, Test spinne_gift_334), nur die Zeile zum Giftbiss fehlt | glut2 26 „großer Schlag Gift“; 1048 A | keiner | d |
| 72 | Netz hält fest (Zug verloren) | M 2194 | zieht heran, nimmt eine Kerbe (K 1321–1327) | GLUT Regel 1, 21 | kerbe_930 | d |
| 73 | Anlegen (Späher) | M 287 | großer Schuss (K 578, 1333) | GLUT Regel 16 | kerbe_930 | a |
| 74 | In den Schatten: versteckt, Angriffe mit Nachteil | M 1992, 1708 | fehlt; Späher bleibt weit und täuscht | AP 348; GLUT Regel 20 | keiner | c (Frage 5) |
| 75 | Flanke, Durchbrechen: Angriff auf die hintere Reihe | M 2071–2108 | fehlt | Chef 29.11., 17:50 (keine Reihe); Projektplan 2.3 (Chef 08.12., 16:24) | eingebung_1296 | d |
| 76 | Hilfe rufen: Grak ruft einmal einen Goblin | M 1999, 2498–2530 | fehlt | AP 356; `[210T.call.eingebung]` | keiner | c (Frage 5) |
| 77 | Kraft sammeln: Grak heilt unter halbem Leben 28 % | M 2001–2005 | fehlt (nur der Schamane gibt Kraft) | AP 356; `werte.json` sammeln_anteil | keiner | c (Frage 5) |
| 78 | Schamane handelt wie ein Goblin | „absichten“ | heilt, gibt Kraft, Stab (K 561–569, 1294) | GLUT Regel 21; R3 | kerbe_930 | d |
| 79 | Merkmale je Exemplar | M 616 | derselbe Code | BRS 7 (1411b A) | merkmal-Tests | a |
| 80 | Schlag auf einen, der wegtrat, geht mit Nachteil auf einen anderen (301) | M 901 | fehlt; Ziel ist der Held | 1589.6 | keiner | d |

## Testmenü

| Nr. | Regel | alt | Kerbenweg | Quelle | Test | Urteil |
|---|---|---|---|---|---|---|
| 81 | Erzwungen: Schwerer Hieb | M 2380 | K 586 | 1020.2 C | probekampf_1020 | a |
| 82 | Erzwungen: Reihe, Flucht aller, Ausweichen, Prankenhieb; „Rettung nie“ beim Funkenpfeil | M 2253–2273, 2136, 2384, 2799 | fehlt | 1020.2 C, 1603, 555 | probekampf_1020 | b |
| 83 | Erzwungen: Anspringen | M 2376 | fehlt | 1020.2 C | probekampf_1020 | c (mit Frage 4) |

„Kritisch“, „unsterblich“ und „Kampf beenden“ leben (K 1103, M 2535, M 1292) und sind bei 29, 56 mitgezählt.

## c-Fragen (mit Rat)

**Frage 1: Von hinten und Atemlos (18, 19).** Alt: Schleicht der Held sich an, verlieren alle Gegner den ersten Zug; rennt er atemlos in den Kampf, zieht er später.
Rat A: Von hinten setzen die Gegner die erste Runde aus (kein Weg, kein Schlag, kein Lauern), ihre Ansage steht schon; Zeile „ist noch überrascht“ aus dem Bestand. Atemlos: der Held beginnt die erste Runde mit einer Kerbe weniger, Zeile „außer Atem“ aus dem Bestand.
Begründung: spielerfreundlich (Schleichen lohnt sichtbar, eine ganze Runde frei), taktisch klar (Abstand wählen oder zuschlagen), düster passend (Rennen kostet), Aufwand klein (ein Schalter je Fall, Zahlen: 1 Kerbe neu in `werte.json`). B: Atemlos ohne Wirkung, nur Zeile.

**Frage 2: Freie Antwort nach perfektem Ring (45).** Alt: perfekter Ring gab Rückschlag, Schritt hinter den Gegner, Gebet oder Flammen ohne Kosten.
Rat A: gestrichen lassen. Die Antwort ist jetzt die Haltung Gegenschlag (geplant, kostet Kerben), der perfekte Ring gibt Ausweichen und die Goldkerbe; die freie Riposte gehört laut BRS dem Duellanten.
Begründung: Taktik (sonst schlägt die Hand den Kopf: perfekt tippen wäre besser als planen), Aufwand null. Gegen A: Spielerfreundlichkeit, die Belohnung für den perfekten Ring ist bis Stufe 3 nur „kein Schaden“. B: Antwort bleibt, mit halbem Schaden wie jede Antwort.

**Frage 3: Greifen Gegner Gefährten an (61, 36)?** Mit Kerben schlägt jeder Gegner nur den Helden; Söldner und Begleiter kämpfen mit, werden aber nie getroffen. Alt wählte die Arena das Ziel nach Denkweise.
Rat A: Ziel wie alt aus der Arena, Haltung und Ring je Getroffenem; Schildwall wirkt dann wieder.
Begründung: düster und ehrlich (ein unverwundbarer Söldner ist ein Geschenk), taktisch (wen schütze ich), spielerfreundlich neutral. Aufwand mittel: Zielwahl in `planen` und `gegner_zug`, die Rechnung gegen glut2 bleibt (dort kämpft der Held allein). B: so lassen bis Kapitel 2 (Team), als offen eintragen.

**Frage 4: Anspringen des Wolfs (68, 83).** Alt: der Wolf springt an, der Held liegt, steht im eigenen Zug auf und handelt (702 C). Mit Kerben hat der Wolf keinen besonderen Schlag; nur Grimmzahn reißt um.
Rat A: der große Schlag von Wolf und Grimmzahn heißt Anspringen und reißt um wie in AP 340: Treffer nimmt im nächsten Zug eine Kerbe, nächster Angriff mit Ungunst; Zahlen aus „merkmale“ „umreissen“ (schon da). Aufstehen ohne Zugverlust bleibt so erhalten (702 C).
Begründung: Taktik (Wehr oder Gegenschlag gegen den Sprung), Düsternis (das Rudel wirft dich um), Aufwand klein. Gegen A: Wölfe werden härter; Kräutersammler gegen Wolf mit Späher liegt schon bei 49 Siegen je 100. Ich messe vorher und nachher und trage es bei 2.5 ein. B: gestrichen, Test angepasst.

**Frage 5: Sonderzüge, die es mit Kerben nicht gibt (69, 74, 76, 77).** Einkreisen (Rudel), In den Schatten (Späher), Hilfe rufen und Kraft sammeln (Grak).
Rat: Hilfe rufen und Kraft sammeln jetzt als Tun von Grak (je 2 Kerben wie AP 356, einmal bzw. unter halbem Leben; Zahlen aus dem Bestand), Einkreisen und Schatten später mit „Je Art eine eigene Frage“ (GLUT Regel 21).
Begründung: Grak ist der Abschluss von Kapitel 1 und verliert sonst zwei seiner vier Züge (Düsternis, Taktik „erst die Helfer oder erst Grak“); Einkreisen braucht Plätze um den Helden (Aufwand groß, hängt an der Ebene); der Späher hat mit Täuschen schon seine Frage. Aufwand Grak: klein bis mittel.

**Frage 6 (Nachfrage): „Schnell ›“ mit Kerben (60).** Der Knopf ist mit Kerben gesperrt, der Test `schnell_78510` prüft die Sperre und nennt „Chef 08.12.“; den Wortlaut finde ich nicht.
Rat A: gesperrt lassen, bis der Kerbenkampf steht; der Autopilot spielt leichte Kämpfe schon allein. B: freigeben, `mars.quick` über den Vorschlag der Bedienung, Schaden nach Stufenabstand wie alt.
Begründung für A: Aufwand (B braucht Tor, Regelkern und Test), Nutzen klein, solange Kapitel 1 kaum leichte Kämpfe hat.

## Stand der b-Regeln (08.12., 22:16)

Gebaut mit Kerntest in `godot/tests/kerbe_regeln.gd` (58 Prüfungen, Nummer der Regel in jeder Zeile):

| Commit | Regeln |
|---|---|
| 07d19ce | 1, 2, 3 Zustände am Zugbeginn |
| 052c021 | 4, 5 kritischer Hieb blutet oder betäubt · 6, 7 Zustände in Treffer und Schaden · 24 Sättigung |
| f954940 | 30, 31, 32 Güte und Zusatzeigenschaften · 33 Finte, Ruhige Hand, Beistand · 38 Hinterhalt nur als erster Schlag · 41 Schwäche-Zeile · 42, 14 Gegenwirkungen · 82 Rettung nie |
| 2006f63 | 9 Sonderregeln beim Treffer · 17 Hinterhalt · 23 Zeilen zu Beginn · 27 Ring erklärt · 34, 35, 37 Haltungen, Auf Abstand, Griff · 46 Zeile guter Ring · 70 Knurren · 82 Erzwingen |
| 4efe3d0 | Zugfolge zeigt im Gegnerzug den ziehenden Gegner (`schirm_833`) |

Angepasste Tests (Urteil d, DESIGN-GLUT Regel 1 und 7): `mars_regeln` zählt die Antwort im Gegnerzug nicht als Hieb des eigenen Zugs; `schirm_833` lässt mit Kerben auch den Söldner warten und erwartet den Knopf „Haltung“.

Offen aus b: keine. c: siehe nächster Abschnitt.

Lauf am Rechner (Kerben an): `tools/t logik` 215 gut, 1 rot (`punkte_2147`, bekannt); `probekampf_1020` gut; `schirm_833` 0 Fehler; `mars_regeln` 3 abweichend (Anspringen und Von hinten: Fragen 4 und 1; Rudel: Fund 1).

## Stand der c-Regeln (08.12., 23:25)

Wort des Chefs im Chat, 08.12., 22:50: „1A 2A 3A 4A 5 Rat“. Frage 6 beantwortet 15.12., 11:17: „Ich wüsste keinen Grund, warum der Schnellkampf mit Kerben nicht gehen sollte … 57, ja, unbedingt.“ (Regel 60 jetzt a).

| Frage | Wort | Regeln | Commit | Stand |
|---|---|---|---|---|
| 1 | A | 18 Von hinten: Gegner setzen die erste Runde aus · 19 Atemlos: eine Kerbe weniger (`werte.json` kerbe „atemlos_minus“) | 67336b1 | gebaut |
| 2 | A | 45 freie Antwort nach perfektem Ring | – | gestrichen |
| 3 | A | 61 Ziel wie alt aus der Arena, auch Gefährten · 36 Schildwall fängt | 76f8e0f | gebaut |
| 4 | A | 68, 83 großer Schlag von Wolf und Grimmzahn ist Anspringen, reißt um (`werte.json` kerbe „anspringen_arten“) | 0cef57c | gebaut |
| 5 | Rat | 76 Hilfe rufen, 77 Kraft sammeln (Grak) | b9d5511, 5cc960d | gebaut |
| 5 | Rat | 69 Einkreisen, 74 In den Schatten | – | offen (später, GLUT Regel 21) |
| 6 | – | 60 „Schnell ›“ | – | offen, Rat: gesperrt lassen |

Kerntest `kerbe_regeln`: 82 Prüfungen. Angepasst (Urteil d): `mars_regeln` 702 C erzwingt mit Kerben das Anspringen.
Lauf am Rechner auf 76f8e0f: `tools/t logik` 215 gut, 1 rot (`punkte_2147`, bekannt); `probekampf_1020` gut; `schirm_833` 0 Fehler; `mars_regeln` 1 abweichend (Rudel: Fund 1).

## Zusatz: was der Kampf erzeugt, das der Held nicht besitzt (Chef 08.12., 22:06 über Sokrates)

Wortlaut: „Die zweite Waffe (aufruf.gd ersatzwaffe, ‚ohne Gepäck‘) kommt künftig nur aus dem Inventar. Ohne zweite Waffe im Gepäck kein Waffenwechsel; nach hinten getauscht ohne Fernwaffe bleibt Wehr, Gegenstände, zurücktauschen. Prüf, ob noch mehr im Kampf erzeugt wird, das der Held nicht besitzt (Waffen, Munition, Tränke), und nimm es in die Inventur auf. Folgen für Siegquoten bei 2.5 eintragen.“

| Was | Woher vorher | Stand |
|---|---|---|
| Zweite Waffe | `aufruf.gd` ersatzwaffe erzeugte eine schlichte Waffe der anderen Art (uid negativ) | gebaut (2e62964, bbb2f40): nur aus `Zustand.beutel`, das erste Stück der anderen Art, das er führen darf |
| Heiltränke, Wurfzeug | `spiel.gd` gibt die Tasche aus dem Spielstand mit (lage „tasche“); der Vorgabewert 2 Tränke in `aufruf.gd` starte greift nur ohne Tasche (Tests) | aus dem Besitz, nichts zu tun |
| Rauchbündel | `zustand.anzahl` | aus dem Besitz |
| Munition | gibt es im Kampf nicht: Bogen und Armbrust schießen unbegrenzt | offen, Frage an den Chef |
| Probekampf (Reiter Test), Probeblätter (`Tabellen.probe`) | Tasche und Waffen nach Wahl im Reiter; Probeblätter mit festem Gepäck (`aufruf.gd` probe_gepaeck) | kein Spielstand, bleibt; im Reiter Test gibt es ohne Gepäck keine zweite Waffe mehr |

Heutiges Startgepäck (`werte.json` „welt“ „start“): jede der acht Herkünfte trägt eine Waffe und hat keine zweite im Gepäck, also kein Waffenwechsel (Kerntest „zweite“). Das Jägerkind steht mit dem Kurzbogen ohne Nahkampfwaffe da.
Offen: „nach hinten getauscht ohne Fernwaffe bleibt Wehr, Gegenstände, zurücktauschen“ gilt im Kerbenweg nicht, die hintere Reihe sperrt dort keinen Nahangriff (Abstand zählt, nicht die Reihe). Frage an den Chef.
Siegquoten: die Rechnung (`kerbe_rechnung_930`) spielt mit Blättern ohne zweite Waffe, sie ändert sich dadurch nicht.

## Bildtests, die nur mit Kerben rot sind (Stand 09.12., 00:12; Lauf 48163302498 auf 4efe3d0, am Rechner mit Kaufmodellen nachgestellt)

Auf main (Lauf 48150812300) rot und nicht mein Feld: biss_1284, wolf_mess_438, dreh_2065, drehschritt_2199, pim_verband_842; bekannt punkte_2147.
Bilddateien ändere ich nur mit dem Wort des Chefs in meinem Chat (Auftrag: „Ursache im Bild: melden“). „Sicher“ heißt: am Rechner nachgestellt und Ursache gelesen; „vermutet“: aus der Fehlermeldung.
Lauf 48253667596 (ec05e78, 09.12., 10:13): wechsel_950, ausholen_1000, welt_548, blick_2179, drehschritt_kurz_2199 grün. Nur mit Kerben noch rot: ablesen_2188, wege_15894, biss_2071 (3 Befunde: WOLVES 2, GRIMM 1), dreh_1072 (Absturz, Fund 5).


| Test | Befund | Ursache | Vorschlag | Stand |
|---|---|---|---|---|
| aufschlag_2024, stiel_2024 | 0 Treffer; Krogg 1,6 m neben dem Stiel | Regeln: Prankenhieb mit Kerben als „heavy“ angesagt, `figur.gd` 3737 liest „paw“ | `kerbe.gd` _absicht: „prankenhieb“ sagt `I_PAW` an | behoben ade2972, beide gut am Rechner |
| wechsel_950 | „hero hat sich nicht bewegt“ | Bild: `kampfort.gd` `ebene_platz` war vor der ersten Meldung mit Plätzen leer | beim Aufbau `ebene_platz[f.id] = f.place` | behoben 76963c8 (Chef 09.12., 07:4x im Chat), am Rechner 0 Fehler |
| ausholen_1000 | 12 Bilder nach den Ansagen ohne ausholende Haltung | Bild, anders als zuerst gemeldet: die Kerben-Meldungen ohne Zeile (KERBE_…) kehrten in `kampfort.gd` vor der Schleife der Ansagen um, die Axt blieb bis zur nächsten Zeile unten | in diesem Zweig von `kampfort.gd` für „heavy“ `ausholen(true)` | behoben fef774c (Chef 09.12., 07:4x), am Rechner gut |
| drehschritt_kurz_2199 | Held: Rumpf 4,5° und 17,2° im Stehen („gang anlauf“, „gang hieb“, SS_SwordAttack2) | Bild, sicher: dieselbe Ursache wie blick_2179 (1) | – | mit ec05e78 am Rechner grün (Logik 213 gut) |
| blick_2179 | Rumpf 21–46° in einem Bild (Lauf 48199098514: WOLVES, RUDEL, SPIDER, GRIMM, KROGG, SLUGS je 1) | Bild, sicher, zwei Ursachen in `figur.gd`: (1) `hurt`: das Ende des Treffer-Zuckens spielte die Grundhaltung über die Wende vor dem Antwortschlag, der Hieb setzte den Rumpf dann hart; (2) `_drehe_vor`: die Drehung vor dem Hieb kam in die Wende der Ruhe, die alte Wende setzte den Rumpf danach zurück | – | behoben ec05e78 (Chef 09.12., 08:1x), die sechs Kämpfe am Rechner je 0 Fehler; der ganze Test stürzt am Rechner ab, siehe Fund 5 |
| biss_2071 | Biss in die Klinge (WOLVES wolf3 1 Bild 0,035 m; GRIMM wolf2 2 Bilder 0,071 m) | Bild, vermutet: Haltung des Helden beim Biss (Wehr/Gegenschlag mit Kerben hält die Klinge vor); verwandt mit biss_1284 (a) auf main | mit „Bild rechnet nichts mehr selbst“ lösen | nachgestellt, Ursache nicht bis zur Zeile |
| ablesen_2188 | neu gemessen nach 76963c8 (GRAK, WOLVES, RUDEL, 18 Kämpfe): weiter rot, 31 Verstöße, nur GRAK: Söldner 1,58 m und gerufener Goblin 1,99 m neben ihrem Punkt | nicht das Bild: Seed 1, der Söldner rückt heran, der lauernde Grak schlägt, der Söldner weicht aus; danach stehen drei Orte: `arena_punkte` (0,57, −0,61, ein Teilstück des Wegs), letzter Schritt der Ebene (2,72, 0,05), Bild (2,13, −0,88). Vermutet `kerbe.gd` `_held_stueck` (1131–1141): die Teilstücke rechnen nach dem Ausweichen mit den Punkten von vorher | Punkte nach jedem Schlag des Lauernden neu aus der Ebene lesen | offen, greift ins Kerbensystem (Auftrag: kein Umbau) |
| welt_548 | „545 Haken ohne Wirkung“ | Bedienung: das Erklärfenster des ersten Kampfs (Kampf lesbar E2) bleibt, bis man es antippt; solange es steht, zeichnet `kampf_ui.gd` keinen Haken | der Test tippt das Fenster weg wie der Spieler und wartet auf den Haken | behoben im Test (Chef 09.12., 07:4x), am Rechner 0 Fehler |
| wege_15894 | BATS 17,1 s: wolf2 (Fledermaus) geht im Anlauf an seinen Punkt, Mitte 0,42 m in der Kapsel des Helden (r 0,45); Punkt (0,04, −6,07), Held (0,03, −6,80). Gleich in Lauf 48163302498 und dreimal am Rechner | Ebene, sicher im Befund: der Punkt, den die Ebene der Fledermaus am Helden gibt (`kerbe.gd` 281 `_stueck_ziel` → Ebene `feld`), liegt in der Kapsel des Helden; das Bild geht nur hin | Abstand der Fledermaus am Ziel in der Ebene prüfen (Kapsel des Fliegers) | offen, greift in die Ebene (nicht Kerbenregel, nicht Bild) |
| zucken_6011 | Lauf 48163302498: Exit 4; am Rechner 5 Zuckungen, 0 Befunde | unter Last, vermutet | im neuen Lauf 48182648932 ansehen | offen |

## Funde außerhalb des Auftrags (nicht behoben)

1. `mars_regeln` „Rudel“ ist auch mit Kerben aus rot: der Test erwartet die Sofortflucht der Jungwölfe, seit 1589.2 fliehen Angreifbare erst ab der Hälfte und angesagt. `godot.yml` 770 sperrt bei „abweichend“ nicht (nur bei SCRIPT ERROR).
2. Einschüchtern nach Charisma (`mars.gd` 1417 `_cow`) liest „cha“ aus dem alten Blatt; der Held nach BRS hat das Feld nicht, die Regel wirkt in keinem Weg.
3. Zustandstext Blutung „Heilung nur halb so stark“ (`mars.gd` 171) ist in keinem Weg gebaut.
4. Flächenzauber treffen „die Reihe“ (`mars.gd` 1628) nach den alten Plätzen, nicht nach der Arena; gilt in beiden Wegen.
5. Absturz (09.12., 08:36, am Rechner dreimal in Folge bei blick_2179 ganz, einmal bei ablesen_2188; im GitHub-Lauf 48253667596 bei dreh_1072, Seed 9, GRIMM: „Aborted“): `FATAL: Index … out of bounds (size() = 0)` in `ebene.gd` 111 `finde`, gerufen aus `figur.gd` `_ebene_form` ← `_nachbar_stoesst` ← `_process`. Ursache gelesen: die Regeln rechnen im Faden (`kampfort.gd` 1404 `worker`), `ebene.gd` 666 `_sync` leert dort `figuren`, während das Bild im Hauptfaden dieselbe Liste liest (seit 82aac3f, 2188.4). Am Handy wäre das ein Absturz mitten im Kampf. Greift in Ebene und Kampfort, nicht behoben.

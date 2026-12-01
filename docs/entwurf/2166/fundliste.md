# 2166 Fundliste (Ruth, Kampf, 01.12., 11:03)

Gelesen: DESIGN-GEGNER, DESIGN-GLUT, DESIGN-KAMPF ganz; Code regeln/mars.gd, regeln/arena.gd, regeln/lohn.gd, kampf/kampfort.gd an main. Nichts geändert, kein Lauf. Stichproben Sokrates 11:04 an main: 1 (GEGNER 49 gegen KAMPF F7), 4 (mars.gd 2096–2102), 10 (KAMPF 359), 11 (mars.gd 2528–2537) stimmen.

## A. Chefworte, die sich beißen oder nach dem Maßstab 10:35 nicht passen

1. **Absetzen gegen Handgemenge.** GEGNER 4 „rückt heran und bleibt im Handgemenge“ gegen GEGNER 5 / F7 „nach einem Angriff bis zwei Schritte rückwärts absetzen und dort stehen“. Wer sich absetzt, muss im nächsten Zug wieder heran: das Hin und Her, das KAMPF 309 „kostet die meiste Zeit, ohne dass etwas entschieden wird“ nennt. Herkunft: Rolle Chef 17.11., 17:45; F7 Chef 717 C (09.11., 08:58). Vorschlag: Absetzen nur mit Grund (getroffen, großer Schlag des Helden angesagt, Platz machen); sonst bleibt der Nahkämpfer in Reichweite.
2. **Rückweg.** F7 „nie den Rücken … kein langes Rückwärtsgehen“ gegen GEGNER 5 „auf der Stelle zum Weg drehen, vorwärts gehen“. Führt der Weg vom Helden weg, zeigt Drehen den Rücken, Rückwärts ist langes Rückwärtsgehen. Code arena.gd 305–307: jeder Weg vom Feind weg ganz rückwärts, Querweg mit Drehung (Nein Zeno R106, 26.11.). Herkunft: F7 Chef 717 C; Wege Tom 17.11. Vorschlag: kurz rückwärts oder schräg, lang halb gedreht mit Blick zum Gegner; oder fällt mit 1 weg.
3. **Held und Gegner verschieden.** F9 Held „geht zügig rückwärts heim; umdrehen nur auf der Flucht“ gegen Gegner „kein langes Rückwärtsgehen“. Herkunft: 784 A (Chef 11.11., 12:09). Vorschlag: eine Regel für alle.
4. **Platztausch.** F9 und Code (mars.gd 2098–2102): jeder Nahkämpfer, der von hinten angreift, tauscht jede Runde, gleichzeitig. GEGNER 5: „Platztausch nur aus gutem Grund … nacheinander, nie ineinander“; 1526: „läuft nicht als Nächster wieder ganz vor“. Herkunft: Chef 863 (10.11., 13:19) und 784 A gegen Chef 17.11., 17:45 und 08:12. Vorschlag: Chef entscheidet, danach F9 und Code angleichen.
5. **Wartende wie Statuen.** F3 „die Übrigen bleiben stehen: bewegt sich nur aus Angriff, Platztausch, Flucht, Ausweichen, Weichen“ gegen F8 (Zurechtrücken), GEGNER 4 Rudel (stellen sich um den Helden), Fernkampf (weicht zurück), GEGNER 5 („links antäuschen“). Herkunft: 439, 930a A (11.11., 16:09). Vorschlag: F3 als „kein Herumlaufen ohne Grund“; Zurechtrücken, Einkreisen, Zurückweichen in die Liste; kleine Bewegung beim Warten erlaubt.
6. **Kein Bogen.** GEGNER 5 „ohne Bogen“, arena.gd 225–226 „versperrt: nicht umgehen, warten“ gegen GEGNER 1 „gehen aneinander vorbei“, 4 Rudel „Einkreisen, Flanke“. Herkunft: F9 (784 A). Vorschlag: „kein unnötiger Umweg“; um eine Figur herum darf gegangen werden.
7. **Gesicht zum Helden.** Mit Begleiter oder Söldner sinnfrei. Herkunft: 717 C. Vorschlag: „Gesicht zum Gegner (sein Ziel oder der nächste Feind)“.
8. **Täuschen gegen „nie unangesagt groß“.** GEGNER 8 „Nie ein unangesagter großer Schlag“ (1048 A) gegen GLUT 20 / KAMPF Baustein 1 „groß angesagt, klein geführt, oder umgekehrt“; „umgekehrt“ ist ein unangesagter großer Schlag; „drei Arten“ doppeldeutig. Vorschlag: nur groß angesagt, klein geführt; „drei Arten“ ausschreiben.
9. **Ring.** GEGNER 8 „jeder große Schlag hat den Ring“ (1048 A) gegen GLUT 3.9 „höchstens zwei Ringe je Gegnerzug; weitere ohne Ring“. Vorschlag: dritter großer Schlag in derselben Runde nicht erlaubt.
10. **Flucht des Helden.** „steht immer zur Wahl“ (Chef 11.11., 12:56, KAMPF 359) gegen GLUT 3.13 „Fliehen kostet alle 3 Kerben“; nach Netz hat der Held nur 2. Vorschlag: „Fliehen kostet alle übrigen Kerben“.
11. **Rudelflucht.** GEGNER 6 „flieht, wenn Anführer gefallen und die Hälfte besiegt, sagt es einen Zug vorher an“ (Chef 17.11., 22:03) gegen mars.gd 2528–2537: fällt der Leitwolf, fliehen alle Folger sofort, ohne Ansage, ohne Hälfte. Lücke: Rudel ohne Anführer flieht nie, obwohl Abschnitt 2 „flieht als Rudel“ sagt. Vorschlag: Rudel ohne Anführer flieht ab der Hälfte; sofortige Flucht im Code als Befund.

## B. Abgeleitetes

12. GEGNER 1: aus „weit“ kann keiner schießen, Fernkampf soll aber „fern oder weit“ bleiben; wessen Schussweite gilt, offen. Vorschlag: Stufen in Metern oder „Fernkampf bleibt fern“.
13. GEGNER 1 „keine Felder“ gegen GLUT 3.2, 3.7, KAMPF 930 „Felder“. Vorschlag: Meter statt Felder vor dem Einbau.
14. GEGNER 4 Boss „3 Kerben … der dritte Schlag ist offen angesagt“: großer Schlag = 2 Kerben (GLUT 16), „dritter Schlag“ gibt es nicht. Vorschlag: „großer Schlag, angesagt (‚holt aus‘), eine Sonderregel“.
15. „Vorn bleibt vorn“ gegen GEGNER 1 „Plätze nicht bindend“; mars.gd rechnet mit Reihen (2266). Vorschlag: „vorn“ = näher am Feind als die eigenen Leute.
16. Fernkampf „weicht einen Schritt zurück, solange Platz“ gegen Chef 11.11., 12:23 „keine Wand“; gegen Langsame endlos. Vorschlag: Rand und Zahl der Schritte festlegen.
17. F9 Wolf vorn: 2,2 s Ansage passen nicht in 0,8 s Absetzen. Vorschlag: Überlappen der Zeilen erlauben.
18. GLUT 3.7 „Vertiefen +25 %“ gegen 12.2 „20 %“. Vorschlag: 25 %.
19. GLUT 5 Stufe 0 „! oder !!“ gegen 1288b A „nur !“; „Bosse und große Schläge mindestens Stufe 1“ macht 1288b leer. Vorschlag: Tabelle nach 1288b; „mindestens Stufe 1“ klären.
20. GLUT 5 „Spähen bis Geselle in Kapitel 1“ gegen 444 „höchstens 14–21, Geselle ab 25“: alles „ab Geselle“ kommt in Kapitel 1 nie. Vorschlag: Satz berichtigen.
21. Instinkt „der Nächste“ gegen Rudel „stellen sich um den Helden“. Vorschlag: „um ihr Ziel“.
22. GEGNER 6 Ablauf, Satz zu Nachsetzen verstümmelt, aus 930. Vorschlag: in Metern oder streichen.
23. GEGNER 2 „feste, lesbare Reihenfolge“ gegen GLUT 20 Bosse täuschen. Vorschlag: Täuschen als fester Teil der Reihenfolge.
24. Namen: „Blutflügler, Riesenegel“, „Blutegel“; Bestiarium 99: Riesenegel. Vorschlag: überall Riesenegel.
25. „Taumeln“ zwei Regeln (KAMPF Baustein 2 gegen GLUT 19, 1352a A). Vorschlag: im Glossar trennen.
26. Veraltete Verweise (GEGNER 10 Zeilen, GEGNER 6 Zeile 119, GLUT Kopf „nicht auf main“, GEGNER 1a, KAMPF Altteile nicht als Verlauf markiert). Vorschlag: nachziehen, Altteile als Verlauf kennzeichnen.

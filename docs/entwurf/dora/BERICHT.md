# Bindungsprobe am Helden – Bericht (Dora, 13.12.)

Zweig `claude/project-thread-qs0j0c`. Ausgangsstand: Cäsars grüner Stand über Bertas hol.py, Prüfsummen gegen das Kaufrepo gleich (figur 2/2, klassen 110/110, leute 39/39, kampf 120/120).

## Was gebaut ist
- `tools/blender348/v3/bindung.py`: jedes Kleidungsstück einmal an den Grundkörper gebunden (nächstes Dreieck, baryzentrisch, Abstand in Metern), ausgewertet am verformten Körper, Nähte verschweißt.
- Volk und Statur sind nur noch Formen des Körpers. Die Bindung ersetzt `lose_nachziehen` (held_voelker.py) und die Knochenanpassung G der Schrankteile: Schrankteile werden je Volk gebacken (`schrank_<VOLK>_<G>_<TEIL>`), heldfigur.gd nimmt sie ohne G. Ein Weg für Tracht und Schrankteil. Schalter `BINDUNG=0` gibt den alten Weg.
- Ork (Superhero): eine Bindung für beide Körper. Der Menschenkörper wird auf die Superhero-Haut gelegt (Abstand Median 0,1–0,3 cm, 95 % ≤ 2,2 cm, höchstens 4,3 cm) und gilt dann als Form des Menschenkörpers. Schalter `ORK_BINDUNG=1`, Vorgabe aus.
- Armschlitze: `godot/tests/schlitz_mess.gd` misst, wo Kette/Arm den Umhang durchsticht; `umhang_schlitz.py` schneidet dort Flächen heraus (Mann: 228 Ecken, 264 Flächen). Der ausgeblendete Ärmel ist NICHT gebaut.

## Zahlen (passform_mess.gd, alle 43 Bewegungen, Mann, Summe über drei Staturen)
Streuung = Doppelbau a1/a2 des Ausgangsstands: höchstens 62 Durchstiche je Summe (je Figur höchstens 86).

| | vorher a1 | Bindung p2 | nur Schlitze s | beides ps |
|---|---|---|---|---|
| Zwerg Wachtracht durch | 16911 | 14965 | 8989 | 10118 |
| Zwerg Wanderer durch | 15258 | 15112 | 9289 | 9604 |
| Hügelvolk Wachtracht | 13340 | 9510 | 3384 | 4001 |
| Hügelvolk Wanderer | 13739 | 11409 | 4044 | 5512 |
| Mensch Wachtracht | 12906 | 13315 | 6559 | 7192 |
| Mensch Wanderer | 12229 | 11083 | 6058 | 5777 |
| Rückenschild Rennen Zwerg Wache / Wanderer | 781 / 746 | 1047 / 1496 | 660 / 949 | 785 / 1203 |
| Rückenschild Rennen Hügelvolk Wache / Wanderer | 1780 / 1772 | 492 / 770 | 1649 / 1740 | 421 / 673 |

Umhangbreite Zwerg (--dehnung, Ruhelage): vorher Wachtracht 0,878 m, Schrank 0,989 m; Bindung beide 0,808 m. Hügelvolk beide 0,644 m. Restdehnung Zwerg mit Bindung: Kette 1,58, Umhang 1,32, Hose 2,76 (unverändert).

Schlechter durch die Bindung (über der Streuung, 11 Figuren, ganze Liste in tabelle_statur.txt), u. a.: Mensch schlank (Wache 3530→4121, Frau Wache 2871→3805), Mensch Frau kräftig Wanderer 4479→5052, Zwerg Wanderer normal 4738→5075, Zwerg Frau Wanderer kräftig 6669→7215, Rückenschild am Zwerg (Frau Wanderer normal Rennen 321→1041). „tiefer“ (3–10 cm) steigt teils, auch am Menschen normal (6518→7226, Streuung 24), Vermutung: das Verschweißen der Nähte.

Ork (Mann, Superhero, Bau po2 mit Naht): Wache besser (normal 4158→3134), Wanderer schlechter (normal 3519→3987, tiefer 11396→15059, Schild Rennen 394→442). Ohne Nahtfix (po) waren die Durchstiche am Ork gleich oder besser (tiefer und Schild am Wanderer auch dort schlechter); die Naht verschlechtert ihn, Ursache nicht geklärt.

Die Schlitze senken die Durchstiche Kette durch Umhang fast auf 0, aber nur, weil dort kein Stoff mehr ist. Im Bild sind es große, ausgefranste Löcher an den Schultern, keine Schlitze (Tafel `tafel_frage_c.jpg`, `schlitz_rennen.jpg`). So nicht vorlegbar.

## Rat
Der Weg trägt für das Volk: ein Weg für Tracht und Schrank, Umhang am Zwerg auf beiden Wegen gleich breit, Hügelvolk deutlich besser, Ork mit derselben Bindung möglich. Er trägt noch nicht für die Statur: am Menschen schlank und am Rückenschild des Zwergs wird es schlechter. Vermutung: der feste Abstand in Metern und der Verlust der eigenen Staturformen der Kleidung. Die Probe ist damit nicht ganz bestanden („Durchstiche nicht schlechter“ gilt nicht überall). Die Schlitze in dieser Form sind ein Flicken und sollten nicht weiterverfolgt werden; wenn, dann als echte Schnittkante mit ausgeblendetem Ärmel.

## Funde außerhalb des Auftrags
- `umhang_weiten` wirkt auch auf den Trachtenumhang und verschiebt ihn nach dem Bau (3,7 cm), Messpunkte und Bau passen sonst nicht zusammen.
- Rückenschild sitzt bei engerem Umhang näher am Rücken und sticht mehr (Bertas Ursache 4).
- 224 Fehler am Orkstämmigen (gleich_takten) unverändert, nur gemeldet.

Protokolle: `logs/<stand>/`, Tabellen `tabelle.txt`, `tabelle_ork.txt`, Auswertung `auswert.py`.

## Teil 2: Statur nachgebessert (Auftrag Sokrates 13.12., 03:18)

Gegenprobe mit vier Bauten, gleiche Messung (Mensch, Zwerg, Hügelvolk, M und W, alle 43 Bewegungen). Streuung a1/a2 je Figur höchstens 86; „schlechter“ heißt mehr als 90 über dem Ausgangsstand.

| Bau | Bindung | Statur der Kleidung | Figuren schlechter (von 36) | Summe durch (a1: 166936) |
|---|---|---|---|---|
| p2 | Dreieck, Abstand fest | aus dem Körper gebunden | 11 | 154090 |
| m | Dreieck, Abstand wächst mit (`BINDUNG_MIT`) | aus dem Körper gebunden | 11 (10 davon wie p2) | 154060 |
| e | Dreieck, Abstand fest | eigene Formen (`STATUR_EIGEN`) | 6 | 154030 |
| f | Feld (`BINDUNG_ART=feld`) | aus dem Körper gebunden | 9 | 146024 |
| **fe** | **Feld** | **eigene Formen** | **5** | **146597** |

- Vermutung „fester Abstand“: widerlegt. Mitwachsender Abstand ändert wenig (Mensch Frau schlank 3805 → 3578, vorher 2871).
- Vermutung „eigene Staturformen“: Mit ihnen ist der Mensch wieder wie vorher (11 von 12 in der Streuung, Frau schlank Wanderer 4100 → 4005 besser). Das ist aber kein Erfolg der Bindung: Mit STATUR_EIGEN läuft die Statur über das alte statur(); die Gegenprobe zeigt, dass die Bindung die Statur nicht trägt.
- Neu: Bindung als Verschiebungsfeld (jede Kleidecke folgt dem gewichteten Mittel der 16 nächsten Körperecken; Lagen an derselben Stelle gehen gleich mit). Senkt Zwerg und Hügelvolk weiter (f: Zwerg Wache M 16911 → 11533, Hügelvolk Wache W 14725 → 9880).
- fe, Summen M (a1 → fe): Zwerg Wache 16911 → 11768, Zwerg Wanderer 15258 → 14141, Hügelvolk Wache 13340 → 8751, Hügelvolk Wanderer 13739 → 11179, Mensch Wache 12906 → 12904, Mensch Wanderer 12229 → 12154. Frauen: Zwergin Wanderer 17187 → 18532 (schlechter), sonst gleich oder besser.
- Umhang Zwerg mit fe: 0,816 m auf beiden Wegen (Hügelvolk 0,645 m).

**Was in fe noch schlechter ist (gemessen):**
1. Zwerg Wanderer (Schrankteile): M normal 4738 → 4901, alle drei Zwerginnen (kräftig 6669 → 7422, normal 5686 → 5794, schlank 4832 → 5316). Paare a1 → fe: Umhang durch Kapuze steigt am meisten (M normal +531, Zwerginnen +219 bis +277), Kette durch Beine bei den Zwerginnen +212 bis +318, Arme durch Kette nur bei der Zwergin kräftig (+793). Vermutung, nicht gegengeprüft: Der Schrankumhang war am Zwerg 0,989 m breit und stand ab; jetzt ist er so breit wie der Trachtenumhang (0,816 m), wie der Auftrag es verlangte.
2. Rückenschild am Zwerg, in allen 12 Zwergfiguren (Rennen M normal 258 → 500, Zwergin normal 321 → 983). Die Ecken im Schild kommen von Kette und Armen (M normal Rennen: Kette 309, Arme 147, Umhang 44). Der kleinste Spalt am Schild sinkt bei M normal (Wanderer 3,3 → 0,5 cm), in anderen Figuren weniger oder gar nicht. Vermutung: Der Schild wird an den engeren Umhang angelegt und rückt in die Bahn des Ellbogens (Bertas Ursache 4). Die Verschlechterung kommt mit der Bindung.
3. Hügelvolk Mann kräftig Wanderer 4616 → 4739.
4. „tiefer“ (3–10 cm) steigt am Hügelvolk deutlich (Frau Wache normal 8736 → 12636, Mann Wache kräftig 4964 → 8416, Mann Wanderer normal 12082 → 15477). Nach dieser Spalte werden mehr Figuren schlechter als die 5 nach „durch“.
5. Streuung nur für Männer gemessen (a2); für Frauen gilt die Schwelle der Männer.

**Nicht gemessen:** Ork mit fe (ORK_BINDUNG aus, der Ork läuft weiter über den alten Weg, Schrankteile mit G), Elfen (Schrankteile werden gebacken, aber nicht gemessen), mitwachsender Abstand mit dem Feld.

**Kein Weg für alle:** fe ruft für Kleidung und Schrankteile wieder das alte `statur()` auf, die Bindung trägt nur das Volk. Der Ork bleibt Sonderfall. Die Vorgaben im Code bauen weiter p2 (`BINDUNG_ART=dreieck`, `STATUR_EIGEN=0`); fe braucht beide Schalter.

**Ergebnis Teil 2:** Ziel „keine Figur schlechter“ nicht erreicht. Bester Stand fe: 5 von 36 Figuren schlechter (statt 11), Rückenschild am Zwerg in allen Figuren schlechter, „tiefer“ am Hügelvolk schlechter. Rat: Das Verschiebungsfeld ist der bessere Bindungsweg und trägt das Volk. Die Statur trägt die Bindung nicht; dafür bräuchte es eine Staturform, die Körper und Kleid aus derselben Quelle bekommen (Vermutung). Der Rückenschild braucht Bertas Lösung zu Ursache 4 (Schildlage als Daten je Volk und Statur), sonst wird jeder engere Umhang ihn verschlechtern.

**Geprüft an:** tafel_fe_zwerg.jpg und tafel_fe_zwergin_rennen.jpg selbst angesehen. Der Umhang liegt enger an und ist auf beiden Wegen gleich breit; an der Schulter schaut mehr Kettenärmel heraus als vorher, ob er sticht oder nur unter dem schmaleren Umhang hervorkommt, zeigt das Bild nicht. Das Einzelbild Zwergin Rennen sieht mit fe sauberer aus, gemessen stecken aber mehr Umhang-Ecken im Schild (Rennen a1 20–29, fe 28–52); das Bild ist kein Beleg für eine Besserung. Messbilder aus dem Dorf, Licht und Signatur unverändert. Zwei Prüfer (Zahlen nachgerechnet: alle Tabellenwerte stimmen; offene Frage: Befunde oben eingearbeitet).

Tafeln: `tafel_fe_zwerg.jpg`, `tafel_fe_zwergin_rennen.jpg`. Tabellen: `tabelle_statur.txt` (a1 a2 p2 e f fe), `tabelle_mit.txt` (m).

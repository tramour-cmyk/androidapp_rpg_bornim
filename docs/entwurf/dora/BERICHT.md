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

Schlechter durch die Bindung (über der Streuung): Mensch schlank (Wache 3530→4121, Frau Wache 2871→3805), Mensch Frau kräftig Wanderer 4479→5052, Zwerg Wanderer normal 4738→5075, Zwerg Frau Wanderer kräftig 6669→7215, Rückenschild am Zwerg (Frau Wanderer normal Rennen 321→1041). „tiefer“ (3–10 cm) steigt teils, auch am Menschen normal (6518→7226, Streuung 24), Vermutung: das Verschweißen der Nähte.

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
| m | Dreieck, Abstand wächst mit (`BINDUNG_MIT`) | aus dem Körper gebunden | 11 (fast dieselben wie p2) | – |
| e | Dreieck, Abstand fest | eigene Formen (`STATUR_EIGEN`) | 6 | 154030 |
| f | Feld (`BINDUNG_ART=feld`) | aus dem Körper gebunden | 9 | 146024 |
| **fe** | **Feld** | **eigene Formen** | **5** | **146597** |

- Vermutung „fester Abstand“: widerlegt. Mitwachsender Abstand ändert wenig (Mensch Frau schlank 3805 → 3578, vorher 2871).
- Vermutung „eigene Staturformen“: bestätigt. Mit ihnen ist der Mensch in allen 12 Figuren gleich wie vorher (in der Streuung), Frau schlank Wache 2873 (vorher 2871).
- Neu: Bindung als Verschiebungsfeld (jede Kleidecke folgt dem gewichteten Mittel der 16 nächsten Körperecken; Lagen an derselben Stelle gehen gleich mit). Senkt Zwerg und Hügelvolk weiter: Zwerg Wache M 16911 → 11768, Hügelvolk Wache W 14725 → 9677.
- fe, Summen M (a1 → fe): Zwerg Wache 16911 → 11768, Zwerg Wanderer 15258 → 14141, Hügelvolk Wache 13340 → 8751, Hügelvolk Wanderer 13739 → 11179, Mensch Wache 12906 → 12904, Mensch Wanderer 12229 → 12154. Frauen: Zwergin Wanderer 17187 → 18532 (schlechter), sonst gleich oder besser.
- Umhang Zwerg mit fe: 0,816 m auf beiden Wegen (Hügelvolk 0,645 m).

**Was in fe noch schlechter ist:**
1. Zwerg Wanderer (Schrankteile) bei M normal 4738 → 4901 und bei allen drei Zwerginnen (kräftig 6669 → 7422). Gelesen in den Paaren: Kette durch Umhang, Arme durch Kette, Umhang durch Kapuze. Vermutung: Der Schrankumhang war vorher am Zwerg 0,989 m breit und stand weit ab; jetzt ist er so breit wie der Trachtenumhang (das verlangte der Auftrag), und die Kette darunter sticht öfter durch.
2. Rückenschild am Zwerg in allen Figuren (Rennen M normal 258 → 500, Zwergin normal 321 → 983). Gemessen: Der Spalt zwischen Schild und Umhang sinkt von bis 3,3 cm auf bis 0,5 cm, weil der Schild an den engeren Umhang angelegt wird; die Ecken im Schild kommen von Kette und Armen. Das ist Bertas Ursache 4 (Schild in der Bahn des Ellbogens), sie liegt in heldfigur.gd und nicht in der Bindung. Im Bild Zwergin kräftig Rennen steckt vorher der Umhang sichtbar im Schild, mit fe nicht mehr.
3. Hügelvolk Mann kräftig Wanderer 4616 → 4739 (knapp, +123).

**Abweichung vom ersten Auftrag:** fe ruft für die Schrankteile wieder ein eigenes `statur()` auf (mit dem Körper zusammen geglättet, wie vorher). Die Bindung trägt diese Formen nur über das Volk. Ein Weg für Tracht und Schrank bleibt es (dieselben zwei Schritte für beide).

**Ork:** nicht neu gebaut (fe ändert den Ork-Weg nicht; `ORK_BINDUNG` bleibt aus).

Tafeln: `tafel_fe_zwerg.jpg` (vorher/fe, Wachtracht und Schrank), `tafel_fe_zwergin_rennen.jpg`. Tabellen: `tabelle_statur.txt` (a1 a2 p2 e f fe), `tabelle_mit.txt` (m).

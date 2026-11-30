# 2121 · Figuren modular bauen?
Karla (Figur) · 30.11., 14:05 · E Figuren · aus Frage Doris 30.11., 10:18 zu 2086 und Entscheid Sokrates 10:22 („eigener Vorgang, später Vorlage mit Kosten und Bild“)
Kurz: Modular sehen Bram und Gwenna gleich aus und laden je Person etwa ein Viertel schneller, das Dorf aber nur 3 % schneller (Leute 33,9 → 31,7 % der Ladezeit, Ziel 25 % nicht erreicht); voller Bau geschätzt 30–45 $.
Beim Chef, weil: Code auf `main` (neues System an mehreren Orten, 1236), Geld, Aussehen

Geprüft an: Zweig `claude/figur-2121-modular`, alt `92fd32ddf7` (heutiger Bau), modular `23b8e8efd7` (Probe), Beleglauf `17474a2b08` (`tools/messung_2121/beleglauf.txt`); Bilder unten

![Bram vorn](../bilder/2121-bram-vorn.webp)
![Bram Arme gehoben](../bilder/2121-bram-arm.webp)
![Gwenna vorn](../bilder/2121-gwenna-vorn.webp)
![Gwenna Arme gehoben](../bilder/2121-gwenna-arm.webp)

**Frage:** Heute hat jede der 13 Kaufpersonen eine eigene, fertig gekleidete Datei (etwa 7 MB): Körper, Kopf mit 23 Gesichtsreglern, Stiefel und Kleid stecken in jeder Datei neu, zugeschnitten auf die Person. Beim Ortswechsel liest das Spiel jede Datei ganz. Modular hieße: Grundkörper je Geschlecht einmal (gemeinsamer Kopf mit Reglern, Hände, Augen, Brauen), Stiefel als geteiltes Teil, je Person nur noch ihr Kleid und das Stück Haut, das bei ihr sichtbar ist; alles hängt am selben Skelett. Sollen wir alle Leute so umbauen?

**Votum:** „2121 B“: nicht umbauen, der Stand aus 2086 bleibt. Der Gewinn im Dorf ist zu klein für die Kosten.

👍 = A, 👎 = B

**Berührt:** 2086 (Ladezeit Leute, Zweig `claude/figur-2086-leute`, noch nicht auf main), 475 (Leute auf dem Kaufkörper), 431h (Kleiderschrank des Helden), Tests `durchstich_1631`, `handgelenk_2028`, `leute_gleich_2086`; Figur, Technik.

**Begründung:** Ziel aus 2086: „Leute, Tiere“ im Dorf unter 25 % der Ladezeit. Modular senkt das nur von 33,9 auf etwa 31,7 %. Der größte Rest je Person bleibt ihr eigenes Kleidbild (872–923 KB PNG je Person), das modular genauso gelesen wird; sein Zeitanteil ist nicht einzeln gemessen.

**Sachverhalt:**
- Andere Spiele: Unreal Engine „Working with Modular Characters“ (dev.epicgames.com, ohne Datum, abgerufen 30.11.2026) nennt drei Wege: Leader Pose (Teile folgen dem Skelett des Hauptnetzes, billig im Spielablauf, teurer beim Zeichnen), Copy Pose (jedes Teil eigene Bewegung, teuerster Weg), Skeletal Mesh Merge (zur Laufzeit ein Netz, wenige Zeichenaufrufe, „not being able to utilize a character's morph targets“, also ohne Formregler). Godot 4.7 `MeshInstance3D.skeleton` (docs.godotengine.org, abgerufen 30.11.2026): „NodePath to the Skeleton3D associated with the instance“, also mehrere Netze an einem Skelett, je Teil ein MeshInstance3D mit eigener Haut. Diesen Weg nimmt die Probe; er ist schon im Spiel: Kleiderschrank des Helden (`heldfigur.gd` `schrank_an`, 431h). Bestand geprüft: `schrank_an` genommen.
- Prüfung aller Fälle (13 Kaufpersonen und der Held in 10 Trachten, `tools/messung_2121/liste_a.md`): Augen und Brauen sind je Geschlecht in allen Dateien gleich. Der Kopf ist bei 7 Männern auf 1 468 von 1 763 Ecken gleich, bei 6 Frauen auf 1 486 von 1 832; der Rest (Hals, Nacken unter Kragen, Kapuze, Tuch) und die sichtbare Haut am Körper sind je Person anders zugeschnitten. Gesichtsregler gleich, Statur-Regler am Kopf bis 1,4 mm anders (18 Ecken, gemessen). Stiefel: je Geschlecht 2 Formen für 13 Personen (mit und ohne Robe). Kleid, Kapuze (Garrick, Morwen) und Kopftuch (Liska) je Person eigen; Helm nur Jorin. Haare und Bärte kommen schon heute einmal je Geschlecht aus `haare.bin`. Der Held hat Kopf und Leib schon je Geschlecht gleich (Kleiderschrank 431h).
- Probe Bram und Gwenna (`tools/messung_2121/zerlege.py`, `godot/tests/modular_2121.gd`, nur Werkzeug und Test): Grundkörper je Geschlecht 3,9 und 4,3 MB, einmal je Spielstart; Stiefel geteilt; je Person 2,2 und 2,6 MB statt 6,9 und 6,6 MB.
- Bild (Spielkamera, Dorf, oben): alt und modular selbst angesehen, gleich in Gesicht, Haut, Haar, Kleid, Größe, Haltung, mit Spielshader, Tusche und Schatten. Abweichung rot markiert: Bram am Kragen unter dem Kinn 37–38 Bildpunkte (Ursache die Statur-Regler am gemeinsamen Kopf, siehe oben); Gwenna an den Handgelenken 17–19 Bildpunkte. Keine Haut durch Stoff, auch nicht mit gehobenen Armen.
- Beleglauf (Rechner, Lavapipe, nur das Verhältnis zählt; kalt, je Art ein frischer Prozess; vorher zwei Probe-Läufe, verworfen, weil die Probe noch Hals-Flecken zeigte und die Mipmaps des Grundkörpers der ersten Person angerechnet waren):

| Bauzeit je Person, ms | alt `92fd32ddf7` | modular `23b8e8efd7` |
|---|---|---|
| Bram ganz | 195 | 135 |
| Bram glTF lesen und bauen | 126 | 60 |
| Gwenna ganz | 170 | 133 |
| Gwenna glTF lesen und bauen | 111 | 53 |
| Grundkörper Mann, einmal je Spielstart | – | 88 |
| Grundkörper Frau, einmal je Spielstart | – | 104 |

- Hochrechnung auf alle Orte (`tools/messung_2121/hochrechnung.txt`; je Kaufperson glTF-Zeit aus 2086 mal 0,48, Grundkörper einmal im Dorf; Werte aus 2086 Beleglauf 2):

| Ort | heute: Laden / Leute, Tiere / Anteil | modular geschätzt |
|---|---|---|
| Dorf | 4 367 / 1 481 ms / 33,9 % | 4 224 / 1 338 ms / 31,7 % |
| Gasthaus | 651 / 355 / 54,5 % | 522 / 226 / 43,3 % |
| Laden | 530 / 167 / 31,5 % | 472 / 109 / 23,1 % |
| Ältester | 422 / 161 / 38,2 % | 374 / 113 / 30,2 % |
| Tempel | 539 / 298 / 55,3 % | 440 / 199 / 45,2 % |
| Wald | 2 133 / 530 / 24,8 % | 2 069 / 466 / 22,5 % |
| Tiefer Wald | 2 650 / 288 / 10,9 % | 2 585 / 223 / 8,6 % |
| Höhle | 1 468 / 747 / 50,9 % | unverändert (keine Kaufperson neu gebaut) |

- App-Größe (geschätzt, Rohdaten der Leute): heute 13 Dateien 93,8 MB; modular 2 Grundkörper, 4 Stiefel, 13 Kleider etwa 31–47 MB (je nachdem, ob die doppelten Hautbilder in den Kleidern wegfallen).
- Kosten dieses Vorgangs bisher: in der Vorgangsliste 0 $ eingetragen, Sitzungskosten hier nicht lesbar; Disponent trägt nach.

**Auswertung:**
- **A:** voller Bau. `held_klassen.py` legt je Geschlecht den Grundkörper, 4 Stiefel und je Person Kleid mit eigener Haut ab (19 Dateien statt 13), Statur-Regler am Kopf nur vom Körper (Kragen dann bei allen gleich); `heldfigur.gd person` setzt zusammen wie `schrank_an`; Tests 1631, 2028, 2086 umstellen; Bild aller 13 Personen alt gegen modular an dich. Kosten geschätzt 30–45 $ (Grundlage: 2086 bisher 10,59 $ für Messung und Teilbau; A sind 3–4 solche Abschnitte: Bauwerkzeug, Spielweg, Tests, Bild und Bauserverlauf). Gewinn: Dorf etwa 3 % kürzer, kleine Orte 11–20 % kürzer, App etwa 47–63 MB Rohdaten kleiner.
- **B (Empfehlung):** lassen; der Stand aus 2086 bleibt. Kosten 0 $. Für das 25-%-Ziel im Dorf wäre der nächste Hebel das Kleidbild je Person (eigener Vorgang, erst messen).
- **Stärkstes Gegenargument gegen B:** Gasthaus und Tempel würden um ein Fünftel schneller, und die App würde deutlich kleiner; das spürt man bei jedem Betreten. Dagegen: Das Dorf mit 4,4 s ist der längste Ortswechsel mit Leuten, dort bringt A nur 3 %, und die Zahlen sind vom Rechner, nicht vom Gerät.

**Folgerungen:** B: Zweig `claude/figur-2121-modular` bleibt als Probe, 2121 erledigt. A: Arbeitsplaner schreibt den Bauauftrag, Disponent startet Figur, Bild aller Personen vor `main`.

Fund außerhalb des Auftrags (nur gemeldet): Bram mit gehobenen Armen, alt wie modular: das Hemd beult an den Flanken weit über die Körperbreite aus. Bram vorn: am Kragen graue Flecken der Hemd-Innenseite.

Antwort: …

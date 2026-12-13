# Abschlussbericht: Statur und Lagen am Helden (Emil, 13.12., 11:30)

Auftrag `sokrates/statur-auftrag.md` (Chef 13.12., 08:09). Zweig `claude/project-thread-qeqj5c`, nichts nach main außer dem Eintrag im Projektplan. Alle Stände gebaut mit OPENBLAS_CORETYPE=Haswell und OPENBLAS_NUM_THREADS=1, in der Shell gesetzt; Cäsars 85cf879 ist nicht eingemischt. Zahl überall: „durch“ = Ecken, die durch ein anderes Stück stechen, Summe über 43 Bewegungen.

## Ergebnis in vier Sätzen

1. Kleid im Bau an etwas zu binden, löst das Problem nicht: Vier Arten sind gemessen, keine besteht die Regel des Auftrags (keine Figur schlechter als der bessere Ausgangsstand), jede verteilt die Durchstiche nur um.
2. Die großen Posten sind Kleid gegen Kleid, nicht Kleid gegen Körper: an der Zwergin kräftig Hemd und Hose gegen Kettenhemd 46 bis 53 %, Kettenhemd gegen Umhang 22 bis 23 %.
3. Der einzige Schritt mit belegter Wirkung ist, verdeckte enge Lagen nicht zu zeichnen, und zwar nur mit einer Maske, die in allen Bewegungen gedeckt bleibt; dafür gibt es jetzt ein Loch-Maß.
4. Für den Umhang ist an der Zwergin nichts belegt, das ihn löst. Das muss der Chef wissen, bevor er Frage C entscheidet.

## Die vier Bindungsarten

Ausgang: „alt“ (alter Weg) und „fe“ (Doras beste Bindung an die Haut, Verschiebungsfeld mit eigenen Staturformen). Zwergin als Wanderin, kräftig / normal / schlank:

| Art | Was sie tut | Zwergin | Urteil |
|---|---|---|---|
| alt | jedes Stück über Knochenmaße und eigene Staturform | 6638 / 5688 / 4825 | Ausgang |
| 1 fe (Dora) | Kleid folgt der Verschiebung der nächsten Hautecken | 7429 / 5776 / 5279 | alle drei schlechter als alt |
| 2 n1 | dazu Statur als Regel des Grundkörpers, eine Quelle für Körper und Kleid | 7261 / 5776 / 5664 | alle drei schlechter als alt |
| 3 af | Bindung überträgt auch Streckung und Drehung der Haut | 7849 / 5677 / 4867 | kräftig +1212 schlechter, sonst wie alt |
| 4 Lage darunter | Umhang hält Abstand zum Kettenhemd und geht mit ihm mit (nur kräftig gemessen) | auf alt 6531, auf fe 7288 | Kettenhemd gegen Umhang −19 bis −24 %, Summe +0,5 bis −4 % |

Am Menschen (Mann, Wache und Wanderer) dasselbe Muster bei jeder körpergeführten Statur: kräftig besser, schlank schlechter (Wache schlank alt 3484, n1 4001, af 3897). Die Vermutung „Nähte“ für das Maß „tiefer“ am Hügelvolk ist widerlegt (ohne Glätten bleibt es hoch: Frau Wache normal alt 8874, fe 12651, ohne Glätten 12165). Einzelheiten: GEGENPROBE.md, GEGENPROBE-LAGEN.md.

Zur Frage des Chefs (10:57, Umhang über jedem Oberteil): Art 4 ist kein Sonderweg für das Kettenhemd, gemessen ist aber nur dieser Fall. Allgemein hieße sie ein eigener Umhang je Oberteil, Volk, Statur und Geschlecht. Für höchstens 4 % lohnt das nicht.

## Was Ausblenden bringt (Zwergin kräftig)

| | alt | fe |
|---|---|---|
| wie heute | 6638 | 7429 |
| Bauerntracht ganz ausgeblendet (Obergrenze, geht nicht: gut drei Viertel davon sind sichtbar) | 3921 | 3694 |
| dazu Arme in Ruhe | 2289 | 3170 |
| davon Kettenhemd gegen Umhang | 1019 | 1802 |

## Loch-Maß und sichere Maske

Neu in `godot/tests/passform_mess.gd` (Schalter `--loch=`, auf dem Zweig): Es zählt Ecken der Stücke, die man ausblenden will, über denen in einer Bewegung keine andere Lage mehr liegt. So kann Ausblenden die Zahl nicht schönen.
- Maske aus der Ruhelage (Bauerntracht, 1477 Ecken bei alt, 1536 bei fe): nimmt 4003 / 4147 Durchstiche, öffnet aber 8231 / 7230 Löcher. Untauglich.
- Sichere Maske (nur Ecken, die in keinem geprüften Bild ein Loch sind, 518 / 661 Ecken): nimmt 37 % der Durchstiche der Ruhemaske, ohne Loch in den 43 Bewegungen.
- Nicht gemessen: wie viel die sichere Maske von der Summe 6638 / 7429 nimmt, und alle anderen Figuren. Das Maß zählt Ecken, keine sichtbare Fläche, und prüft 4 Bilder je Bewegung.

## Hinweis zu Frage C (Umhang)

Am Menschen (Mann, Wache, normal) fällt Kettenhemd gegen Umhang mit ruhenden Armen von 2210 auf 384: Dort ist es der Arm, Schlitze oder ein bewegtes Tuch können helfen. An der Zwergin kräftig bleiben auch mit ruhenden Armen und ohne Bauerntracht 1019 (alt) und 1802 (fe), und Binden nimmt höchstens ein Viertel. Vor der Entscheidung zu C wäre deshalb zu messen, was Schlitze oder Tuch an Zwerg und Hügelvolk bringen; am Menschen allein darf man C nicht entscheiden.

## Offen

- Entscheidung des Chefs zur Richtung (sichere Maske für enge Lagen; Umhang über Frage C).
- Volle Messmatrix: Gemessen sind nur die Figuren der Gegenproben, die meisten Zahlen an einer Figur (Zwergin kräftig).
- Aufgaben 2, 4, 5, 7 und Teil B (Halterungen, Rückenschild) des Auftrags sind nicht begonnen; die Gegenprobe trug nicht, der Auftrag verlangt dann den Halt.
- Die Probe „Lage darunter“ mit Kettenhemd und Bauerntracht als Fläche gibt es nur am alten Weg (6693, nicht besser).

## Funde (gemeldet, nicht behoben)

Gesicht der Zwergin wirkt im Messbild männlich und kahl; gelbe Flecken an beiden Schultern neben der Kapuze; Schrankteile tragen tote Formschlüssel `statur_*.001`; Doppelbau bei vier Bauten zugleich trotz fester Rechenkerne nicht byte-gleich (held_WACHE_M, Kleid_CLOAK, 339 Ecken bis 7,2 cm); Ärmel der Bauerntracht haben in der Datei des Menschen 5814, in der der Zwergin 6030 Ecken.

## Was im Zweig liegt

Berichte `docs/entwurf/emil/` (GEGENPROBE.md, LAGEN-VORLAGE.md, GEGENPROBE-LAGEN.md, dieser Bericht), zwei Bildtafeln, Protokolle `logs/`, Skripte `skripte/` (Probe umhang_aussen.py, Auszählung klassen.py), Probe-Code nur als Patch (probe_n1.patch, probe_affin_und_schalter.patch). Am Bau (`tools/`) ist nichts geändert. Geändert sind zwei Messwerkzeuge: passform_mess.gd (Loch-Maß) und passform_bild.gd (Schalter --g). Kein Kaufteil eingebaut. Kosten des Threads bis 11:20: 21,59 $.

Geprüft an: Protokolle und Bilder selbst gesehen; die Einzelberichte je von zwei bis drei unabhängigen Prüfern geprüft, dieser Bericht von zwei weiteren.

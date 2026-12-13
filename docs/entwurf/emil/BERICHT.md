# Abschlussbericht: Statur und Lagen am Helden (Emil, 13.12., 11:30)

Auftrag `sokrates/statur-auftrag.md` (Chef 13.12., 08:09). Zweig `claude/project-thread-qeqj5c` (von Doras `qs0j0c`), nichts nach main außer dem Eintrag im Projektplan. Alle Stände gebaut mit OPENBLAS_CORETYPE=Haswell und OPENBLAS_NUM_THREADS=1, in der Shell gesetzt (Sokrates 08:25); Cäsars 85cf879 ist nicht eingemischt.

**In Klartext:** Am Helden stechen Kleidungsstücke durcheinander, am stärksten an Zwergen. Ich sollte die Statur (schlank, normal, kräftig) aus einer einzigen Quelle bauen. Die Vorprobe dazu ist gescheitert, deshalb ist der Bau nicht begonnen. Stattdessen ist jetzt gemessen, woran es liegt und was nicht hilft. Bild: `tafel_kleid_gegen_kleid.jpg` (am Arm sticht der Hemdärmel durch, am Saum des Kettenhemds die Hose, an der Schulter das Kettenhemd durch den Umhang).

Zahl überall: „durch“ = Ecken eines Netzes, die durch ein anderes Stück stechen, Summe über 43 Bewegungen. Kürzel: „alt“ = alter Weg vor Doras Bindung; „fe“ = Doras beste Bindung (Kleid folgt der Haut).

## Ergebnis

1. Kleid im Bau an etwas zu binden, entfernt das Problem nicht. Drei Arten bestehen die Regel des Auftrags nicht (keine Figur schlechter als der bessere Ausgangsstand); die vierte ist nur an einer Figur gemessen und bringt dort höchstens 4 %.
2. Die großen Posten sind Kleid gegen Kleid: an der Zwergin kräftig Hemd und Hose gegen Kettenhemd 46 bis 53 %, Kettenhemd gegen Umhang 22 bis 23 %.
3. Verdeckte enge Lagen nicht zu zeichnen, ist der einzige Schritt mit großem möglichem Hebel. Belegt ist die Obergrenze (−41 bis −50 %, aber mit Löchern) und dass eine Maske ohne Löcher möglich ist; wie viel diese sichere Maske von der Summe nimmt, ist nicht gemessen. Sie hängt an der Kombination (welches Stück liegt über welchem), wie der Chef es beim Umhang eingewandt hat. Der Auftrag schloss Ausblenden aus (Nr. 6), das ist also eine neue Entscheidung.
4. Für den Umhang ist an der Zwergin nichts belegt, das ihn löst. Das muss der Chef wissen, bevor er Frage C entscheidet.

## Die Bindungsarten

Zwergin als Wanderin, kräftig / normal / schlank:

| Art | Was sie tut | Zwergin | Urteil |
|---|---|---|---|
| alt | jedes Stück über Knochenmaße und eigene Staturform | 6638 / 5688 / 4825 | Ausgang |
| 1 fe (Dora) | Kleid folgt der Verschiebung der nächsten Hautecken, eigene Staturform je Stück | 7429 / 5776 / 5279 | alle drei schlechter als alt |
| 2 n1 | Statur als Regel des Grundkörpers, eine Quelle für Körper und Kleid | 7261 / 5776 / 5664 | alle drei schlechter als alt |
| 3 af | Bindung überträgt auch Streckung und Drehung der Haut, Statur nur aus dem Körper | 7849 / 5677 / 4867 | kräftig +1211, normal gleich (−11), schlank +42; Zwerg Mann normal 5137 gegen 4727 |
| 4 Lage darunter | Umhang hält Abstand zum Kettenhemd und geht in der Bewegung mit ihm mit; nur kräftig gemessen | auf alt 6531, auf fe 7288 | Kettenhemd gegen Umhang −20 und −19 %, Summe −1,6 und −1,9 % |

Zu Art 4 mit 1 cm Mindestabstand dazu: 6673 (alt, +0,5 %) und 7129 (fe, −4 %), das Paar −23 und −24 %. Der Abstand allein, ohne Mitgehen, bringt nichts (6613 und 7525). Art 4 ist an der Regel des Auftrags nicht geprüft (eine Figur).

Doras weitere Fassungen (p2 Dreieck-Bindung, m mitwachsender Abstand, e, f) sind in ihrem Bericht `docs/entwurf/dora/BERICHT.md` verworfen. Was von Dora bleibt: Die Bindung trägt das Volk in der Wachtracht (Zwerg und Hügelvolk dort besser als alt), aber nicht die Zwerginnen als Wanderin und nicht die Statur.

Am Menschen (Mann) zeigt jede körpergeführte Statur dasselbe Muster: kräftig besser, schlank schlechter (Wache schlank alt 3484, n1 4001, af 3897; kräftig 5267, 4660, 4560). In der Summe über drei Staturen ist af am Menschen leicht besser als alt (Wache 12600 gegen 12872). Mein Vorschlag, die Regel deshalb auf Summen umzustellen, ist abgelehnt (Sokrates 10:07: das hieße das Maß schwächen).

Die Vermutung „Nähte“ für das Maß „tiefer“ am Hügelvolk ist widerlegt (Frau Wache normal alt 8874, fe 12651, ohne Glätten 12165). Woher „tiefer“ dort kommt, ist offen.

Zur Frage des Chefs (10:57, Umhang über jedem Oberteil): Art 4 ist kein Sonderweg für das Kettenhemd, gemessen ist aber nur dieser Fall. Allgemein hieße sie ein eigener Umhang je Oberteil, Volk, Statur und Geschlecht. Für höchstens 4 % lohnt das nicht.

## Was Ausblenden bringt (Zwergin kräftig)

| | alt | fe |
|---|---|---|
| wie heute | 6638 | 7429 |
| Bauerntracht ganz ausgeblendet (Obergrenze; geht so nicht, gut drei Viertel davon sind sichtbar) | 3921 | 3694 |
| dazu Arme in Ruhe | 2289 | 3170 |
| davon Kettenhemd gegen Umhang | 1019 | 1802 |

Beim Ausblenden steigt Kettenhemd gegen Umhang um rund 700 (1558 auf 2252, 1666 auf 2429); die Ursache ist nicht geprüft.

## Loch-Maß und sichere Maske

Neu in `godot/tests/passform_mess.gd` (Schalter `--loch=<Netzname>`, ohne `--weg` laufen lassen): Es zählt Ecken der Stücke, die man ausblenden will, über denen in einer Bewegung keine andere Lage mehr liegt. So kann Ausblenden die Zahl nicht schönen. Gemessen an der Bauerntracht der Zwergin kräftig unter Kettenhemd und Umhang.
- Maske aus der Ruhelage (das ist die Bauhaltung mit abgespreizten Armen; 1477 Ecken bei alt, 1536 bei fe): nimmt 4003 / 4147 Durchstiche, öffnet aber 8231 / 7230 Löcher. Untauglich. Diese Durchstiche zählen tiefer (bis 10 cm) als die Summe oben und sind kein Teil von ihr.
- Sichere Maske (nur Ecken, die in keinem geprüften Bild ein Loch sind; 518 / 661 Ecken): nimmt 37 % der Durchstiche der Ruhemaske (je Bild gezählt: 4947 von 13510, 5117 von 13952).
- Grenzen: eine Figur, eine Kombination; 4 Bilder je Bewegung; es zählt Ecken, keine sichtbare Fläche.

## Hinweis zu Frage C (Umhang)

Am Menschen (Mann, Wache, normal) fällt Kettenhemd gegen Umhang mit ruhenden Armen von 2210 auf 384: Dort ist es der Arm. An der Zwergin kräftig bleiben auch mit ruhenden Armen und ohne Bauerntracht 1019 (alt) und 1802 (fe). Binden an das Kettenhemd nimmt von diesem Paar 19 bis 24 % mit Bauerntracht und 34 bis 41 % ohne. Ob Volk, Statur oder Tracht den Unterschied zum Menschen macht, ist nicht getrennt gemessen. Vor der Entscheidung zu C wäre zu messen, was Schlitze oder ein bewegtes Tuch an Zwerg und Hügelvolk bringen; am Menschen allein darf man C nicht entscheiden.

## Abweichungen vom Auftrag

- Aufgabe 1 (Gegenprobe) trug nicht; der Auftrag verlangt dann den Halt. Aufgaben 2, 4, 5, 7, 8 und Teil B (Halterungen, Rückenschild) sind nicht begonnen.
- Weitergearbeitet habe ich nach dem Halt nur auf Anweisung von Sokrates: zweite Gegenprobe (09:59), Vorlage Lagen (10:07), Gegenprobe Lage darunter mit Loch-Maß (10:24), dieser Bericht (11:22).
- Die Gegenprobe ist an „durch“ beurteilt; „tiefer“ ist an der Zwergin nicht ausgewertet. Der Rückenschild war bei den Läufen angelegt, nicht aus. Ork und Elf sind nicht gemessen, die volle Matrix des Ausgangsstands auch nicht.
- Der Eintrag im Projektplan ging als reine Doku direkt auf main (Projektanweisung, Sokrates 10:42).

## Für den Nachfolger

- Die Vorgaben im Code des Zweigs bauen weiter Doras Dreieck-Bindung (`BINDUNG=1`); alt ist `BINDUNG=0`, fe ist `BINDUNG_ART=feld STATUR_EIGEN=1`. Meine Proben liegen nur als Patch vor (`probe_n1.patch`, `probe_affin_und_schalter.patch` mit `BINDUNG_ART=affin`, `ROH_VON`, `NAHT`); die Probe Lage darunter ist `skripte/umhang_aussen.py` (Schalter MODUS, MIND, GEW, UNTER, FERN) und arbeitet auf fertigen Dateien.
- Fallen: Nicht vier Bauten zugleich vergleichen (Doppelbau dann nicht byte-gleich); gepaart vergleichen (gleiche Rohtracht oder nur eine Datei tauschen). `NAHT=0` reißt das Kleid, die Messung ist dann wertlos. Die Protokolle `_u`, `_um`, `_uw`, `_umw`, `_h`, `_hw` ohne 2 stammen aus der fehlerhaften ersten Probe (Saum verrutscht). Stände nie über harte Verknüpfungen überschreiben. Schrankteile tragen tote Formschlüssel mit `.001`.

## Funde (gemeldet, nicht behoben)

Gesicht der Zwergin wirkt im Messbild männlich und kahl; gelbe Flecken an beiden Schultern neben der Kapuze; tote Formschlüssel `statur_*.001` in den Schrankteilen; Doppelbau bei vier Bauten zugleich trotz fester Rechenkerne nicht byte-gleich (held_WACHE_M, Kleid_CLOAK, 339 Ecken bis 7,2 cm); Ärmel der Bauerntracht haben in der Datei des Menschen 5814, in der der Zwergin 6030 Ecken.

## Was im Zweig liegt

`docs/entwurf/emil/`: GEGENPROBE.md, LAGEN-VORLAGE.md, GEGENPROBE-LAGEN.md, dieser Bericht, tabelle_gegenprobe.txt, zwei Bildtafeln, Protokolle `logs/`, Skripte `skripte/`, zwei Patches. Am Bau (`tools/`) ist nichts geändert. Geändert sind zwei Messwerkzeuge, `godot/tests/passform_mess.gd` (Loch-Maß) und `passform_bild.gd` (Schalter `--g`); neu ist `godot/tests/schlitz_mess.gd.uid` (fehlte zu Doras Messskript). Kein Kaufteil eingebaut. Kosten des Threads bis 11:20: 21,59 $ (laut Sitzungsdaten).

Geprüft an: Protokolle und Bilder selbst gesehen. GEGENPROBE.md war eine Zwischenmeldung ohne Prüfer; ihre Zahlen hat ein Prüfer dieses Berichts gegen die Protokolle nachgerechnet. LAGEN-VORLAGE.md und GEGENPROBE-LAGEN.md sind je von zwei Prüfern geprüft, die Nachträge von einem weiteren nachgerechnet. Diesen Bericht haben zwei Prüfer geprüft (Zahlen; offene Frage), ihre Befunde sind eingearbeitet; die Fassung danach ist nicht noch einmal geprüft.

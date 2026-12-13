# Statur am Helden aus einer Quelle – Gegenprobe (Aufgabe 1)

**Emil** [13.12., 09:55] · Auftrag `sokrates/statur-auftrag.md`, Zweig `claude/project-thread-qeqj5c` (von Doras 06e765c)

**Ergebnis: Die Gegenprobe trägt nicht.** Laut Auftrag halte ich an. Aufgabe 2 ist nicht begonnen, am Bau ist nichts geändert.

Gebaut wurde bei jedem Stand mit `OPENBLAS_CORETYPE=Haswell` und `OPENBLAS_NUM_THREADS=1`, in der Shell gesetzt (Sokrates 13.12., 08:25); Cäsars 85cf879 ist nicht eingemischt.

## Was gemessen ist
Stände (alle am Rechner gebaut, passform_mess.gd, 43 Bewegungen, Spalte „durch“):
- alt1, alt2: alter Weg vor der Bindung (`BINDUNG=0`), zweimal gebaut.
- fe1, fe2: Doras bester Stand (`BINDUNG_ART=feld STATUR_EIGEN=1`), zweimal gebaut.
- n1: Probe „Statur aus einer Quelle“. Die Statur ist eine Regel des Grundkörpers: Die Hautgewichte des Körpers sagen, um welchen Knochen eine Stelle gestreckt wird; jedes Kleidungsstück liest diese Gewichte an seiner Stelle ab (16 nächste Körperecken), gleich für Tracht und Schrankteil, am fertigen Volkskörper gerechnet. Kein eigenes statur() je Stück. Patch: `probe_n1.patch`.
- altp, feg, n1 teilen die Rohtracht von fe1 (gepaart, ohne Baustreuung).

| Figur (Wanderer) | alt1 / alt2 | fe1 / fe2 | n1 | n1 gegen den besseren Stand |
|---|---|---|---|---|
| Zwergin kräftig | 6638 / 6638 | 7429 / 7401 | 7261 | +623 schlechter |
| Zwergin normal | 5688 / 5688 | 5776 / 5774 | 5776 | +88 schlechter |
| Zwergin schlank | 4825 / 4825 | 5279 / 5288 | 5664 | +839 schlechter |
| Zwerg Mann normal | 4727 / 4723 | 4921 / 5086 | 4921 | +194 schlechter |

Schwelle aus dem eigenen Doppelbau: alt höchstens 4, fe an der Zwergin höchstens 28, am Zwerg Mann normal 165. Alle vier Figuren liegen darüber.

Der Rückenschild war bei diesen Läufen angelegt, nicht aus; ob das „durch“ ändert, habe ich nicht geprüft (Vermutung: nein, er zählt als starres Teil getrennt).

## Warum (belegt)
1. Zwei der vier Figuren haben die Statur „normal“. Dort ist keine Staturform beteiligt, n1 ist Zahl für Zahl gleich fe1 (5776, 4921). Die Verschlechterung gegen alt kommt also aus der Bindung an das Volk, nicht aus der Statur. Je Lagenpaar (alt1 → fe1): Zwerg Mann normal Umhang durch Kapuze 4 → 533, Kette durch Umhang (Teil 1) 89 → 384; Zwergin normal Kette durch Beine 687 → 1006, Umhang durch Kapuze 115 → 330, Kette durch Umhang 1327 → 1593. Andere Paare werden besser (Arme durch Kette 1141 → 698).
2. Bei schlank und kräftig hilft die eine Quelle nicht: Zwergin schlank wird schlechter als fe (5279 → 5664, Kette durch Umhang 1608 → 1869), kräftig nur wenig besser (7429 → 7261).
3. Am Menschen (Mann, gepaart mit altp; fe1 ist dort gleich alt): kräftig besser (Wache 5267 → 4660, Wanderer 5028 → 3989), schlank schlechter (Wache 3484 → 4001, Wanderer 3424 → 4123), normal gleich. Dasselbe Muster wie bei Doras p2 und f.

Damit ist Doras Vermutung „Körper und Kleid brauchen die Staturform aus derselben Quelle“ in dieser Form widerlegt: Die eine Quelle allein macht keine der vier Figuren so gut wie den Ausgangsstand.

## Nähte („tiefer“ am Hügelvolk)
- Ohne Verschweißen (Probeschalter `NAHT=0`) reißt das Kleid: Das Messwerkzeug zählt 700 statt 63 Lagen-Inseln, Ecken an derselben Naht liegen bis 6 cm auseinander. Die Zahlen (durch 844, tiefer 6090) sind deshalb nicht vergleichbar.
- Gültige Gegenprobe: ohne Glätten (`BINDUNG_RUNDEN=0`, Stand feg). Dann bekommen Ecken an derselben Stelle ohnehin dieselbe Verschiebung, das Verschweißen ist wirkungslos. „tiefer“ bleibt hoch:

| Figur (Wache) | alt1 | fe1 | feg |
|---|---|---|---|
| Hügelvolk Frau normal | 8874 | 12651 | 12165 |
| Hügelvolk Mann kräftig | 4936 | 8466 | 8442 |

Die Vermutung „Nähte verschweißen“ ist widerlegt. Woher „tiefer“ kommt, ist offen („durch“ ist an beiden Figuren mit fe deutlich besser als alt: 5172 → 3389, 4033 → 3145).

## Funde
- Der Doppelbau ist trotz fester Rechenkerne nicht byte-gleich, wenn vier Bauten gleichzeitig laufen: held_WACHE_M, Netz Kleid_CLOAK, 339 Ecken bis 7,2 cm verschieden (fe1 gegen fe2). Die Bauerntracht ist in der Lage gleich. Gemeldet, nicht untersucht (Cäsars Gebiet).
- Streuung fe1/fe2 am Zwerg Wanderer Mann: kräftig 5045/5280, normal 4921/5086.

## Rat
- Die Statur ist nicht die Ursache der fünf schlechteren Figuren, jedenfalls nicht allein. Die Ursache liegt in der Art, wie die Bindung das Kleid auf den Volkskörper bringt.
- Vermutung, nicht belegt: Das Verschiebungsfeld gibt jeder Kleidecke nur die Verschiebung der nächsten Körperecken mit, nicht deren örtliche Streckung und Drehung. Wo der Körper stark umgeformt wird (Hals und Kopf am Zwerg, Schritt, Statur), bewegen sich Lagen in verschiedenem Abstand zum Körper verschieden und kreuzen sich. Der alte Weg streckt alle Lagen um denselben Knochen mit demselben Faktor, das hält sie übereinander.
- Vorschlag für die nächste Gegenprobe (klein, ein Bau, vier Figuren plus Mensch schlank): Die Bindung überträgt je Kleidecke die örtliche Umformung des Körpers (bestpassende Streckung und Drehung der 16 nächsten Körperecken), den Abstand zur Haut weiter in Metern. Trägt das, kommt die Statur ohne eigenen Code aus der Bindung, so wie der Auftrag es will. Trägt es nicht, ist die Bindung als einziger Weg für Volk UND Statur in Frage gestellt, und das gehört dann vor den Chef.
- Offen bleibt auch dann: Messung des Ausgangsstands für alle übrigen Figuren (gebaut sind alle Völker, gemessen nur die Figuren der Gegenprobe).

**Geprüft an:** Zahlen aus `tabelle_gegenprobe.txt` und den Protokollen `logs/<stand>/` (Zeilen PASS und PASSFIGURSUMME), Paare mit `skripte/paare.py`. Keine Bilder, keine zwei Prüfer (Zwischenmeldung nach Halt, nicht die Meldung von Teil A).

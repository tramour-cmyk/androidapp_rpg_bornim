# Auftrag: Neuer Umhang am gekauften Körper, Gewichte automatisch gegen die Messung (Probe)

Thread Heinrich, 14.12., Fassung 2 (nach Prüfer 2 und 3; Prüfer 1 siehe unten). Zweig `claude/project-thread-mr422v`.

## Wort des Chefs (über Sokrates, 14.12.)

- 16:43: „So, damit ich es jetzt richtig kopiere, wir bauen einen neuen Umhang am aktuell laufenden Modell. Und das vermessen wir dann. Und ist dieser Umhang dann über die Arme oder nicht über die Arme?“
- 16:45: „Nummer 25, ja. Und ja heißt ja.“
- Auftrag Sokrates 16:46 dazu: neuer Umhang direkt am gekauften Körper; er liegt auf den Schultern und fällt hinten in voller Breite und Länge; vorn offen, die Arme bleiben frei darunter; nicht schmal, nicht abgeschnitten; Gewichte automatisch gegen `passform_mess.gd` über alle 43 Bewegungen; Probe am Menschen mit Kettenhemd; Deckel 40 $; Ergebnis ein Standbild heute neben neu, dann Halt.

**Meine Lesart von „Arme frei darunter“:** Die Arme sind unter dem Tuch, aber das Tuch hängt nicht an ihnen. Es liegt auf den Schulterkappen und fällt von dort mit Abstand gerade herunter, hinten und an den Seiten, mindestens so breit wie heute. Vorn bleibt es offen. Heute dagegen schmiegt es sich eng an Rücken und Oberarm (`held3.py cloak()` Z. 1452: Abstand 1,3 bis 2,2 cm). Ist die Lesart falsch, sieht der Chef es am Bild.

## Was schon war

- Umhang heute: Eigenbau an unserer eigenen Figur, von `kauf_kleid.py` auf den gekauften Körper übertragen; Gewichte nach festen Regeln (FOLGT Z. 461–491).
- Nicht noch einmal: bewegtes Tuch (431, 15.11., Chef abgelehnt), schmaler Umhang (Chef 30.11., 07:42), Armschlitze (13.12.), Halbumhang und Kürzen (Chef 14.12., 16:18 „dann machen wir langsam gar keinen Umhang mehr“), Tiefe im Shader (02.11.), FOLGT_BREIT (27.10.), ARM_LUFT (463).
- 2126 (Gewichte nach Höhe und Zusatzformen zur Laufzeit, 30.11.) ruht mit 👍 des Chefs vom 01.12.; Tango riet am 13.12. ab (löst „an der Hose festgenäht“ nicht). Nicht Teil dieser Probe.
- Eine automatische Suche der Gewichte gegen eine Messung und einen Umhang, der direkt am gekauften Körper entsteht, finde ich in Commit-Titeln, Plan, Archiv und Bauskripten nicht (Suche 14.12., 16:26 und 16:50; alte Zweige nicht im Inhalt gelesen).
- Messstand heute, Mensch Mann normal, Wanderer mit Kettenhemd, Kapuze, Umhang, Schild: durch 3682, davon mit Umhang 2304 (nachgemessen 16:51).

## Was gebaut wird

1. **Posen** (`godot/tests/passform_posen.gd`): schreibt Netz und Knochenlagen heraus, die `passform_mess.gd` benutzt (43 Bewegungen, je 4 Bilder).
2. **Form und Gewichte** (`docs/entwurf/heinrich/umhang_neu.py`): erzeugt den Umhang an Körper und Kettenhemd des fertigen Helden in der Ruhelage und schreibt ihn in eine Kopie von `schrank_M_UMHANG.bin`. Die Gewichte sucht das Werkzeug je Ecke: Es rechnet die Haut für alle Bilder nach und verschiebt die Gewichte, bis möglichst wenig durch das Tuch sticht. Damit kein „Flügel“ und kein Knittern entsteht, darf sich das Tuch kaum dehnen und Nachbarecken haben ähnliche Gewichte.
3. **Richter ist `passform_mess.gd`**, derselbe Aufruf wie für den Messstand.

## Was als Ergebnis zählt

- **Hauptzahl:** neue Form mit Gewichten nach der heutigen Regel (Lage darunter) gegen neue Form mit gesuchten Gewichten. Nur das zeigt, was die Suche bringt. Die Messung zählt nämlich nur Ecken, die der Umhang in Ruhe deckt; „heute gegen neu“ allein kann täuschen. Dazu die Zahl der gedeckten Ecken heute und neu.
- Rund die Hälfte des Umhangfehlers kommt vom schwingenden Arm (Matrix 14.12.). Ein Tuch ohne eigene Bewegung kann dem Arm nur ausweichen, wenn es Abstand hat. Bringt die Suche wenig, steht das so im Ergebnis.
- Ein Standbild: heute neben neu, ohne Schild, vorn-seitlich auf den Schwertarm, in einer Bewegung mit zurückschwingendem Arm (Name der Bewegung steht dabei), Stichstellen rot eingekreist, ein Satz in Worten. Ein zweites von hinten. Chat und Telegram. Geprüft an: DESIGN-ABNAHME „Vor jeder Vorlage“.
- Danach Halt.

## Grenzen und Offenes

- Nichts nach main außer dem Plan-Nachtrag (nicht bei Punkt 5a). Die getauschte `schrank_M_UMHANG.bin` wird zurückgesetzt und nicht committet.
- Keine Änderung an `kauf_kleid.py`, `held3.py`, `heldfigur.gd`, Kampfcode, `godot.yml`, `logik.txt`, `tools/sim444/werte.json`.
- Nur Mensch Mann normal, Wanderer. Offen bleiben: Frau, Völker, Staturen, Wachtracht (dort das größte Paar der Matrix), Kragen gegen Kapuze, die für den alten Umhang eingezogene Kleidung darunter (`unter_CLOAK`), Kampf (die Welt-Figur hat keinen Hieb).

## ABSCHLUSS (bevor der Thread „fertig“ meldet)

- Projektplan: Stand mit Abnahme des Chefs (Wortlaut, Uhrzeit, Beleg) und Commit auf main; Offenes als „offen“.
- Bestand „In Gebrauch“ für jedes eingebaute Kaufteil nachtragen.
- Zweig ganz in main, nichts ungesichert außer godot/project.godot; dann „archivierbar“ mit den Commits melden.

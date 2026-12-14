# Probe: neuer Umhang am gekauften Körper, Gewichte gesucht (Heinrich, 14.12.)

Auftrag: `AUFTRAG-UMHANG-NEU.md` (Chef 14.12., 16:45 „Nummer 25, ja. Und ja heißt ja.“). Nur Mensch Mann normal, Wanderer mit Kettenhemd, Kapuze, Umhang, Schild. Nichts auf main.

## Ergebnis

| Stand | Messung im Spiel: durch | davon mit Umhang | tiefer | Gegenzählung ohne Ruhemaske: durch |
|---|---|---|---|---|
| heute | 3682 | 2304 | 17483 | 18277 |
| neue Form, Gewichte der Lage darunter (mit Beinen) | 3215 | 1688 | 17209 | 11904 |
| neue Form, Gewichte gesucht (Dehnung schwach gewichtet) | 3255 | 1765 | 17208 | 11887 |
| neue Form, Gewichte gesucht (Dehnung stark gewichtet) | 3537 | 1977 | 17472 | 12431 |
| neue Form, hängt nur an Rumpf und Schultern (ohne Beine) | 3161 | 1613 | 17057 | 10599 |

- **Die neue Form bringt etwas:** Umhang-Anteil in der Messung des Spiels 2304 → 1613 (30 % weniger), in der Gegenzählung 18277 → 10599 (42 % weniger). Im Stehen und von hinten sticht im Bild nichts mehr durch.
- **Die Gewichtssuche bringt nichts Messbares.** Sie senkt ihr eigenes Stichmaß nur um 7 % (0,103 → 0,096), im Spiel 3215 → 3255. Ein Tuch, das fest an Knochen hängt, kann einem Arm oder Bein nur ausweichen, indem es ihm folgt, und dann dehnt es sich (Flügel, Lappen am Bein). Grenze der Aussage: eine Suche mit 11 Knochen und Gradientenabstieg; dass keine bessere Lösung existiert, ist damit nicht bewiesen.
- **Am besten ist die einfachste Regel:** Der Umhang hängt nur an Becken, Rücken, Hals und Schlüsselbeinen. Die Beine kommen vorn aus der Öffnung, statt das Tuch mitzunehmen.
- Es bleiben Stiche: Ärmel und Kettenhemd gegen das Tuch, wenn der Arm weit schwingt (Gegenzählung: Kettenhemd 4714, Ärmel 4532 über 43 Bewegungen).

## Was man sehen muss (Bilder `umhang-neu-rennen.jpg`, `umhang-neu-hinten.jpg`)

- Der neue Umhang ist eine weite Glocke von den Schultern. Er verdeckt Arme und Schwertarm von der Seite stärker als heute.
- Er ist in der Probe einfarbig (die Stoffzeichnung des alten Umhangs ist nicht übertragen) und hat keine Formen für schlank und kräftig, keine Spangen.

## Weg

- `godot/tests/passform_posen.gd`: schreibt Netz und Knochenlagen der Messung heraus.
- `umhang_neu.py bau`: Form = Hülle von Rumpf und Armen im Stehen je Höhe, nach unten nie enger, 2,2 cm Luft, vorn 150° offen; Gewichte nach Regel oder Suche; schreibt eine Kopie von `schrank_M_UMHANG.bin`. Schalter `BEIN=0`: ohne Beingewichte.
- `umhang_neu.py zaehl`: Gegenzählung. Die Messung des Spiels zählt nur Ecken, die der Umhang in der T-Haltung deckt, und ist darum für den Arm fast blind (Prüfer 1). Die Gegenzählung zählt je Bild alle Ecken anderer Lagen, die 0,5 bis 3 cm vor der Außenwand des Umhangs liegen. Sie ist nicht gegen Bilder geeicht; ich nutze sie nur zum Vergleich.
- Jeder Stand ein Messlauf; Rauschen 1 bis 2 Ecken je Bewegung.

## Offen

Frau, Völker, Staturen, Wachtracht, Kragen gegen Kapuze, Kampf (kein Hieb an der Welt-Figur), Stoffzeichnung, Einbau in den Bau (`kauf_kleid.py`, `held_klassen.py`).

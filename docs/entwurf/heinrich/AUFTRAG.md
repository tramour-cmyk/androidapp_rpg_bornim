# Auftrag Heinrich: Kauftracht geht mit der Haut (Passform am Helden) – Fassung 2, 14.12., nach drei Prüfern

**In Klartext:** Am Helden sticht das Hemd durch das Kettenhemd und die Hose durch dessen Saum. Vermutung: Kettenhemd und Kauftracht bewegen sich nach verschiedenen Regeln. Die Probe stellt beide auf dieselbe Regel und zeigt ein Bild vorher und nachher. Mehr nicht, bis der Chef das Bild gesehen hat.

## Ziel des Chefs (Wortlaut)
- 12.12., 11:46: „nicht ständig außenrum nur so rumzudoktern“. 12.12., 21:10: „jetzt mal gebacken kriegen“.
- 13.12., 15:45: „gebt mir ein Bild … Aber nicht hier 50 Läufe“.

## Was Fassung 1 falsch hatte (Prüfer, am Code belegt)
Fassung 1 wollte alle Stücke in feste Abstandsbänder legen und ihnen die Bewegung der Haut geben. Das gibt es zum größten Teil schon:
- Enge Teile der eigenen Tracht (Kettenhemd, Hose, Stiefel, Gürtel) gehen seit 27.10. mit der Haut (`kauf_kleid.py` ENG, Z. 35–37, 443–449).
- Umhang, Wappenrock, Robe folgen über der Hüfte der Lage darunter (FOLGT, Z. 461–491); eine Form „unter“ gibt es (`held_klassen.py` unter_<PLATZ>, `heldfigur.gd` kleide).
- Abstand zwischen Umhang und Kettenhemd ist gemessen und bringt in der Summe höchstens 4 % (Emil); Ärmel in der Tiefe zurück half am 02.11. nicht (Commit 3700d9fb0).
- Feste Bänder je Volk und Statur setzen die eine Bindung voraus, die an der Statur gescheitert ist (Dora, Emil).

## Was offen bleibt und nie versucht wurde (Prüfer 1, kein Versuch gefunden)
Die Kauftrachten (Bauer, Waldläufer, Ritter) und die Kapuze tragen ihre eigenen Bewegungsgewichte aus dem Kauf. Das Kettenhemd darüber geht mit der Haut. Genau dieses Paar ist der größte Posten: Zwergin kräftig, Hemd und Hose gegen Kettenhemd 46–53 % aller Durchstiche (`emil-statur/bericht.md`).

## Aufgaben
1. **Probe auf fertigen Dateien** (wie Emils `umhang_aussen.py`, kein Umbau des Baus): Hemd und Hose der Bauerntracht bekommen dort, wo sie anliegen, die Gewichte der Haut darunter, nach derselben Regel wie das Kettenhemd. Messen mit `passform_mess.gd` (von Emils Zweig, samt den Messzeilen in `heldfigur.gd`), gepaart gegen den Ausgang, Rückenschild angelegt, Rennen getrennt ausgewiesen, Loch-Maß läuft mit. Figuren: Zwergin Wanderin in drei Staturen, Zwerg Wanderer normal, Mensch Mann und Frau Wanderer normal.
2. **Bild vorher/nachher (2×2) an den Chef**, auf Telegram und im Thread, mit den Zahlen, auch wenn es schlecht aussieht. Messbild im Prüflicht, als solches gekennzeichnet.
3. **Halt.** Danach wird nicht nachgebessert. Weiter geht es nur mit dem Urteil des Chefs oder Sokrates.
4. **Nur mit Chefwort:** die Regel in den Bau (alle Kauftrachten, alle Völker mit Orkstämmigem, Mann und Frau). Dort gilt: keine Figur schlechter als vorher.

## Auch im besten Fall bleibt sichtbar
Ärmel und Kettenhemd gegen Umhang (am Menschen der größte Posten, Frage C), Rückenschild im Rennen (bis 12,8 cm, Frage E), Waffe, Haar, gedehnte Zwergkleidung (Frage D). Dieser Auftrag löst die Passform nicht, er prüft eine Ursache.

## Offen beim Chef (nicht Teil dieses Auftrags)
Plan Zeile 136, Fragen A–E. Dazu: Ausblenden verdeckter Flächen (Vorlage Schritt 2; Emils sichere Maske, Wirkung auf die Summe nicht gemessen) bleibt die Alternative und ist hier nicht entschieden. Doras Bindung ruht, sie wird hier weder benutzt noch verworfen.

## Grenzen
- Zweig `claude/project-thread-mr422v`. Kein Kampfcode (Ludwig), kein `vorlader.gd`, `modellspeicher.gd` (Otto). Prüfer 3: kein Konflikt; `godot.yml`, `logik.txt`, `pruefsatz_dauer.json` nicht anfassen.
- Gepaart messen; kein Test wird schwächer; Kauf-Rohdateien nie ins Spielrepo. Bei Kosten über 50 $ Bescheid.
- Bei Halt geht nur der Eintrag im Projektplan nach main.

ABSCHLUSS (bevor ein Thread „fertig“ meldet)
- Projektplan: Stand mit Abnahme des Chefs (Wortlaut, Uhrzeit, Beleg) und Commit auf main; Offenes als „offen“.
- Bestand „In Gebrauch“ für jedes eingebaute Kaufteil nachtragen.
- Zweig ganz in main, nichts ungesichert außer godot/project.godot; dann „archivierbar“ mit den Commits melden.

Geprüft von: Prüfer 1 (Tatsachen am Code), Prüfer 2 (offene Frage), Prüfer 3 (Konflikte Ludwig, Otto). Fassung 2 arbeitet ihre Befunde ein und ist danach nicht noch einmal geprüft.

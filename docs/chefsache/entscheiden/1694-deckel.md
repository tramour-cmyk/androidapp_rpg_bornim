# 1694 · Feste Faust: Gibst du 3 $ mehr für einen zweiten Bildlauf, weil der erste nur das Hauptmenü zeigte?
Sokrates · 30.11., 06:47 · E Figuren · Laufanforderung Fenja (Figur) 06:40, Kostenrahmen 1694 D erreicht
Kurz: Faust D ist auf dem Zweig eingetragen, der eine Bildlauf zeigte wegen eines fehlenden Startarguments nur das Hauptmenü; der Rahmen 10 $ ist bis auf 0,18 $ verbraucht; Votum A: 3 $ für genau einen weiteren Bildlauf.
Beim Chef, weil: Geld

Geprüft an: https://github.com/tramour-cmyk/androidapp_rpg_bornim/commit/c22736070 (Zweig claude/figur-1694-faust: Bau 915b6ff4d, Behebung des Aufrufs c22736070)

**Frage:** Du hast am 29.11., 17:40 „1694 D“ gewählt (feste Faust je Griffart, Probe Langschwert Stufe 5 und 11, Großaxt, Bild in Spielkamera) mit 10 $ Rahmen und heute 06:09 mit 👍 erlaubt, den Bau auf dem Zweig einzutragen und ein Bild zu machen. Der Bildlauf lief, zeigt aber in allen 18 Bildern nur das Hauptmenü, keine Figur. Ursache war ein Fehler im Aufruf, er ist behoben. Für einen zweiten Lauf reicht der Rahmen nicht mehr. Gibst du 3 $ mehr?

**Votum:** „1694 A“ (👍): Rahmen 1694 D um 3 $ auf 13 $; genau ein weiterer Bildlauf, Bild an dich; scheitert er, endet 1694 D ohne Bild.

**Berührt:** 1694 (Figur), 458.3 (Langschwert in der Hand im Dorffilm, dein 👎 29.11., 17:33).

**Begründung:** Der Bau ist fertig und gemessen; nur das Bild fehlt, und ohne Bild kannst du nicht urteilen. Der Fehler lag im Startaufruf des Bildskripts, nicht im Bau.

**Sachverhalt:**
- Bau Gerda als Patch, eingetragen von Fenja als 915b6ff4d (gepusht, nicht main); Bildlauf 06:38: 18 Bilder, alle Hauptmenü; Ursache: Aufruf ohne Argument hinter „--“, darum öffnet das Spiel das Hauptmenü (spiel.gd Z. 105); behoben in c22736070 (Fenja 06:40).
- Prüfer Fritz 06:45: „ja, Lauf frei … Die Ursache trägt“; der zweite Lauf nur mit deiner Freigabe (Rahmen).
- Kosten 1694 D: Gerda 7,84 $ (get_session 23:10) + Fenja 1,98 $ = 9,82 $ von 10 $ (Disponent 06:45). Ein Bildlauf mit Prüfung kostet etwa 1,5–2,5 $ (Fenja: 1,98 $ samt Eintragen).
- Vorgang 1694 gesamt bisher 109,39 $ (Vorgangsliste), über viele Fassungen seit 21.11.

**Auswertung:**
- **A (Empfehlung, 👍):** 3 $ mehr, ein Lauf, Bild an dich; danach entscheidest du am Bild, ob die feste Faust ins Spiel kommt.
- **B (👎):** kein Geld mehr; 1694 D endet ohne Bild, Zweig bleibt liegen; das Langschwert bleibt in der Hand wie heute.
- **Stärkstes Gegenargument gegen A:** 1694 hat schon über 100 $ gekostet, und jetzt scheitert sogar das Bild. Dagegen: Der Fehler war der Aufruf, nicht der Bau; 3 $ entscheiden, ob 10 $ Bau überhaupt etwas zeigen. Scheitert der Lauf, endet es ohne weiteres Geld.

**Folgerungen:** A: Disponent startet Fenja für genau einen Lauf, Prüfer, Bild an dich. B: Sokrates schließt 1694 D.

## Abgleich

- Lehren: `vorgang.py lehre suche Hauptmenü Bildlauf` ohne Treffer.
- Archiv hauptmenü bildlauf: keine Treffer. Dazu 1694 D (29.11., 17:40, Rahmen 10 $) und 1694 A (30.11., 06:09) gelten und sind oben genannt.

Antwort: …

# Testbuild · Build 325 · Kampfkamera nah, weit und frei drehbar, Flucht und Befreien, Blut, dazu die offenen Punkte aus Build 324
Kampf · Martin, Ludwig, Richard, Bruno, Anton, Ärger · Welt · Ulrich, Dietrich · Figuren · Zeppelin · Bau · Martin · 14.12.

Gegengelesen: Testfragen im Testbuild (Chef 09.12., 19:29); nur ein Testbuild zur Zeit (Chef 10.12., 22:15); jeder Build eine neue Nummer (Chef 11.12., 07:41); offene Testfragen des vorigen Builds gehören dazu (Chef 14.12., 11:47/11:48); Kamera im Testbuild abnehmen (Chef 14.12., 16:21: „ganz am Schluss muss das halt auch in die APK rein, damit ich das mal wirklich testen kann“). Auftrag Sokrates 14.12., 17:32: alle ungeprüften Punkte aus t324 plus Kamera, Flucht, Befreien und Blut. Aus t324 schon beantwortet und darum nicht mehr hier: 322.6 (main 15:37), 322.9 (main 17:19), 324.1 und 324.2 (Chef „9 klar“). Ergebnis Build 324 (Chef 14.12., 20:02): 322.1–322.4, 322.8, 322.10–322.16, 324.1, 324.2 ✓, darum gestrichen; offen 322.5, 322.6, 322.7.

Testbuild aus `claude/project-thread-laijyr`: main 152800bb mit Ludwig (Flucht, Befreien) und Blut, dazu Paula (db5f6dee: Leuchtfunke im Kampf trinken) und Friedrich (4f632f5b: gewählte Haltung bleibt, Bildrate unter der Zugleiste, Beißer sagen Biss an) und Kampfkamera Teil 1 und 2 (Martin), zusammengeführt nur für diesen Bau. Die Zeilen 322.x sind die offenen Prüfpunkte aus Build 322/324 mit ihren Nummern und Lagen; 325.x sind neu.

Ein Weg: über den letzten Build installieren; am A56 im Reiter „Test“ zuerst „Bildrate“ anschalten, dann je Zeile → „Lage herstellen“. Die Draufsicht ist im Kampf die Raute links neben dem Würfel (golden = an). Bei 322.5 und 322.7 ist eine Antwort auf eine Regelfrage gefragt, nicht nur ✓ oder ✗.

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 322.5 | Kampf | offen.md 23 | Handy | Zeile 322.5 → „Lage herstellen“ (Kobolde); warten, bis ein Kobold fern stehen bleibt und lauert (Ansage); einen Platz direkt neben ihm antippen, „Bestätigen“ | Heute: wer frei zu einem Platz neben dem Lauernden geht, läuft NICHT in seinen Schlag (beim Heranrücken an einen Gegner schon). **Frage:** Soll er auch beim freien Gehen zuschlagen? Antwort „ja“ oder „nein“ | – |
| 322.7 | Kampf | offen.md 25 | Handy | Zeile 322.7 → „Lage herstellen“ (Wölfe in der Höhle, Lager; nur ein Ausgang); einen Platz hinten im Lager antippen, von dem kein Weg an den Wölfen vorbei hinausführt (Vermutung: dort am ehesten zu sehen, nicht ausprobiert) | Auf dem Kostenschild steht „nur per Durchbruch“. **Frage:** Wortlaut so lassen oder „Sackgasse“ (so heißt es in der Regel)? | Warnung erscheint nicht, obwohl der Platz eingeschlossen ist |
| 325.1 | Kampf | 2.3 (8) | Handy | Zeile 325.1 → „Lage herstellen“ (Wölfe am Kampfort Felsen); einen Wolf antippen und bestätigen; den Angriff und die Bisse der Wölfe ansehen | Beim Angriff und bei jedem Biss fährt die Kamera nah an Handelnden und Ziel heran, beide ganz im Bild; bist du wieder dran, fährt sie weich zurück in den Überblick | Kamera bleibt weit; Held oder Wolf angeschnitten oder außerhalb; Bild springt statt zu fahren |
| 325.2 | Kampf | 2.3 (8) | Handy | Wie 325.1; wenn du dran bist: mit einem Finger waagerecht wischen, dann mit zwei Fingern drehen und kneifen (wie auf der Geländekarte); danach einen Platz und einen Wolf antippen | Wischen und Kneifen drehen und zoomen die Kamera und wählen dabei nie einen Weg, ein Ziel oder einen Hinweis; danach trifft jeder Tipp genau den Platz oder Wolf unter dem Finger, auch gedreht | Beim Wischen erscheint eine Vorschau oder der Held läuft los; nach dem Drehen trifft ein Tipp daneben |
| 325.3 | Kampf | 2.3 (8) | Handy | Wie 325.2, aber gedreht weiter spielen; auf die Angriffe achten; mit „Bildrate“ an | Bei einer Handlung dreht sich die Kamera selbst ein Stück, so dass kein anderer Wolf zwischen ihr und den beiden steht; danach zurück in deinen Winkel; gedreht kein spürbarer Ruckler | Ein Wolf verdeckt den Angriff; gedreht ruckelt es deutlich (gedreht zeigt sie die echten fernen Bäume statt des Hintergrundbilds); bekannt: Stämme am Rand können im Bild stehen |
| 325.4 | Kampf | 2.3 (5a) | Handy | Zeile 325.4 → „Lage herstellen“ (Wölfe am Kampfort Felsen); „Flucht“ wählen, auch wenn ein Wolf im Weg steht | Der Held rennt zum Ausgang; steht ein Wolf im Weg, stößt er ihn mit dem Schild beiseite (Durchbruch, kann misslingen, Schaden je Wolf); die Wölfe drehen sich ihm nach | Held geht statt zu rennen, läuft durch einen Wolf oder bleibt am Rand stehen; Wölfe stehen nur da |
| 325.5 | Kampf | 2.3 (5a) | Handy | Wie 325.4; wenn Wölfe den Helden einschließen, einen freien Platz hinter ihnen antippen (Draufsicht hilft), Kosten und Chance ansehen, bestätigen | Befreien: Vorschau zeigt Chance in Prozent und „Durchbruch“; der Held bricht durch, die Wölfe weichen sichtbar; misslingt es, schlagen sie zu | Keine Chance angezeigt; Held läuft durch die Wölfe ohne Stoß |
| 325.6 | Kampf | 4.4.3 | Handy | Im Menü „Blut“ auf „Dezent“, dann Zeile 325.6 → „Lage herstellen“ (Grimmzahn mit zwei Wölfen, Lichtung); ein paar Bisse ansehen; dann „Deutlich“ und wieder | Blut bei Biss und Treffer passt zur Stufe: dezent wenig, deutlich viel; jeder Biss, der trifft, zeigt Blut | Gleiches Blut bei jeder Stufe; Biss trifft ohne Blut, der Held ruckt trotzdem |

| 325.7 | Licht | 4.3 | Handy | Zeile 325.7 → „Lage herstellen“ (Wald, nachts, Vorräte); in einen Kampf gehen, dort in der Tasche den Leuchtfunken trinken; danach einen zweiten Kampf mit schon brennendem Funken | Im Kampf steigt der Funke von der Schulter über den Kopf auf und leuchtet; mit schon brennendem Funken leuchtet er im Kampf weiter, der Held ist zu erkennen | Kein Funke nach dem Trinken; Funke fehlt im zweiten Kampf |
## Lagen

- 322.5: probe=KOBOLDS kerben kampfort=lichtung
- 322.7: probe=WOLVES kerben kampfort=hoehle:lager
- 325.1: probe=WOLVES kerben kampfort=felsen
- 325.4: probe=WOLVES kerben kampfort=felsen
- 325.6: probe=GRIMM kerben kampfort=lichtung
- 325.7: ort=forest:9:9 uhr=00:30 vorraete

## Ergebnis

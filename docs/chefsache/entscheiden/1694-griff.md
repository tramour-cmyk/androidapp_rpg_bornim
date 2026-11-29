# 1694 · Griff für alle gehaltenen Waffen: jetzt ruhen lassen, oder mit welchem Deckel weiterbauen?
Sokrates · 29.11., 16:15 · E Figuren · aus deinem Wort 26.11., 15:14 „Na, dann wähle ich doch mal A.“ (erst Schätzung)
Kurz: Die Schätzung für die 12 übrigen Waffen liegt vor, der Prüfer hat sie verworfen; Vorschlag: 1694 ruht, Stand bleibt auf dem Zweig, kein Geld jetzt.
Beim Chef, weil: Geld; Obergrenze A (dritter abgelehnter Auftrag in 1694, `docs/vorgang/1694.md` Zeile 34)

Geprüft an: `main` fe36b04c17; Zweig `claude/figur-1694-griff` Kopf 9fe8a8064 (26.11., 13:13); `docs/vorgang/archiv/1694.md` Zeilen 561, 567, 597, 600

**Frage:** Vorgang 1694 soll erreichen, dass jede Hand jede Waffe wirklich umgreift (ein Griff für alle Träger, keine Einzellösung je Waffe). Bisher greift nur die Großaxt Stufe 1 im Spiel, und das nur in der Messung; ein Bild davon hast du noch nicht gesehen. Alle anderen Waffen greifen noch nicht. Du wolltest vor dem Weiterbauen eine Zahl. Die Zahl liegt vor, aber der Prüfer hat ihre Rechengrundlage verworfen. Bisher hat 1694 99,66 $ gekostet, dein Deckel war 20 $. Sollen wir 1694 jetzt ruhen lassen, oder mit welchem Umfang und welchem Deckel weitermachen?

**Votum:** „1694 A“: 1694 ruht, kein weiteres Geld, der Zweig bleibt wie er ist, nichts davon kommt nach `main`. Wieder aufgenommen wird 1694 nur auf dein Wort.

**Berührt:** 1621 Zweihänder kürzer, 1649 Zweihandwaffe im Stand, 1657 Stab durch die Knöchel, 1973 Zweihänder ohne Modell (alle warten auf 1694, `docs/LISTE-VORGAENGE.md` Zeilen 28, 59, 120, 171); Rollen Figur, Prüfer, Disponent, Arbeitsplaner.

**Begründung:** Für einen grünen Gegenstand in der Messung sind seit 24.11. etwa 26 $ dazugekommen (73,10 $ auf 99,66 $), und die Schätzung für den Rest reicht nach Annas eigener Rechnung bis 84,36 $; ihr Risiko-Satz sagt, die hohe Zahl ist wahrscheinlicher. Du hast am 29.11., 13:19 entschieden: „Zu deiner Nummer 1 entscheide ich mich für den Buchstaben A.“ (Kampf bleibt vorn, `docs/VORGANGSARCHIV.md` Zeile 15). Dein Deckel vom 25.11., 19:55 (👍 auf Option A) lautete: „Deckel 20 $, reicht er nicht, ruht 1694“ (`docs/VORGANGSARCHIV.md` Zeile 175).

**Sachverhalt:**
- Stand: Großaxt Stufe 1 im Spiel (Stehen und Gehen) grün, je 3 Läufe; im Prüfaufbau alle 12 Waffen rot (Handfläche 0,9 bis 1,6 cm und Daumen 0,7 bis 1,9 cm in der Luft), Zweihänder und Stab im Spiel knapp rot (`tools/messung_1694/faelle-26-11.md` auf dem Zweig, Zeilen 5 bis 28; `docs/vorgang/archiv/1694.md` Zeile 561).
- Bild: Von der grünen Großaxt gibt es kein Bild und keinen Film („Film fehlt“, Sabine 26.11., 13:21, `docs/vorgang/archiv/1694.md` Zeile 561). Vorhandene Bilder zeigen ältere Stände: `docs/chefsache/bilder/1694-griff-zwei.webp`, `1694-grossaxt-stab.webp`, `1694-stiele-vorher-nachher.webp` (auf `main`).
- Schätzung liegt vor: Anna (Figur) 26.11., 16:57: niedrig 35,53 $, hoch 84,36 $, Mitte etwa 60 $; ohne Zweihänder, Stab und Waffenrock 15,58 bis 44,46 $ (`docs/vorgang/archiv/1694.md` Zeile 597).
- Prüfer Otto 26.11., 17:01: „nein“. Preisgrundlage falsch: die Behebungsrunde kostete 9,97 $, nicht 8,93 $ (`docs/KOSTEN-GEBUCHT.tsv` Zeile 317); 6,65 $ ist eine reine Messrunde, keine Behebung; Zählung des Daumens falsch; Kostenstand des Disponenten fehlt zum dritten Mal. Summen rechnerisch richtig (`docs/vorgang/archiv/1694.md` Zeile 600).
- Damit ruht 1694 seit 26.11., 17:00 bei dir (Obergrenze A, `docs/vorgang/1694.md` Zeile 34). Die Rückmeldung 17:00 ist nur der Hinweis, dass die Antwort des Disponenten zum Kostenstand fehlt (`docs/vorgang/1694.md` Zeile 41).
- Kosten: 99,66 $ laut Vorgangsliste (`docs/LISTE-VORGAENGE.md` Zeile 55); der Kopf der Vorgangsdatei nennt noch 73,10 $ vom 24.11. (`docs/vorgang/1694.md` Zeile 3). Was die Schätzung selbst gekostet hat, ist nicht belegt (Annas Sitzung 7,75 $ gesamt, davon Teile für Vorgang 2029, `docs/KOSTEN-GEBUCHT.tsv` Zeile 1701).
- Dein Wort 26.11., 11:29 zum Zweihänder: „Da hält keine der beiden Hände das Schwert irgendwo in der Hand. … Wie der Prüfer da sagen kann, der hält, weiß ich nicht.“ (`docs/VORGANGSARCHIV.md` Zeile 115). Ein Ja aus der Messung reicht also nicht; Aussehen entscheidest du am Bild in der Spielkamera.

**Auswertung:**
- **A (Empfehlung):** 1694 ruht, Zweig bleibt, kein Lauf, kein Bau. Kosten 0 $. Die vier wartenden Vorgänge warten weiter.
- **B:** Eine Runde nur für den gemeinsamen Fehler aller 12 Waffen (Handfläche und Daumen in der Luft; eine Behebung in `griff.gd` für alle Träger), danach ein Bild in der Spielkamera von Großaxt, Zweihänder und Stab für dich. Deckel 20 $ (belegt sind 9,97 $ für eine Behebungsrunde; Annas hohe Zahl für diese Gruppe 17,86 $). Risiko: genau dieser Weg wurde schon einmal verworfen, die Handfläche pendelte (`docs/vorgang/archiv/1694.md` Zeile 561). Reicht der Deckel nicht, ruht 1694 wieder (dein Wort 25.11., 19:55).
- **C:** Erst die Schätzung nach den vier Punkten des Prüfers berichtigen lassen, Deckel 3 $, dann wieder du. Kosten bis 3 $, dafür eine belastbare Zahl; an der Größenordnung (35 bis 85 $) ändert sich nach den Prüferpunkten eher nach oben etwas.
- **D:** Teilstand Großaxt nach `main`. Nicht empfohlen: es gibt kein Bild davon, und die anderen 11 Waffen und der Zweihänder im Spiel sind rot.
- **Stärkstes Gegenargument gegen A:** Die Hände greifen im Spiel sichtbar nicht, das hast du selbst „ein Problem grundsätzlich“ genannt (23.11., 22:21, `docs/vorgang/1694.md` Zeile 51), und vier Vorgänge hängen daran. Ruhen heißt: der Held trägt Waffen weiter unglaubwürdig. Entkräftet nur teilweise: nichts geht verloren, der Stand liegt auf dem Zweig und B kann jederzeit starten; aber jeder weitere Dollar bringt nach bisheriger Erfahrung wenig, und du hast den Kampf nach vorn gestellt (29.11., 13:19).

**Folgerungen:** Sokrates trägt deine Antwort wörtlich mit Zeit ins Vorgangsarchiv ein und schließt die offenen Zeilen 1694-Ü53 (Chefsache anlegen) und 1694-Ü54 (Hinweis 26.11., 17:00 gelesen). Bei A: 1694 bleibt „ruht“, Kopf der Vorgangsdatei auf 99,66 $. Bei B oder C: der Arbeitsplaner schreibt den Auftrag mit deinem Deckel, der Disponent startet eine Figur-Sitzung auf 9fe8a8064; bei B kommt das Bild in der Spielkamera an dich, bevor irgendetwas nach `main` geht.

Antwort: …

# Kampf und Ladebilder · Build 334 · 0.348.1147 · Start, Beenden, Wirkungsanzeige, Zustandseffekte, Ladebilder, Goblins und Kobolde · ohne PR (Bau von main)
Kampf und Ladebilder · Gemini-Kampf, Stuttgart, Rostock · Bau · Stuttgart · 27.12., 06:47 · [APK](https://github.com/tramour-cmyk/androidapp_rpg_bornim/actions/runs/52055363998/artifacts/17954567544) · Datei bornim-build-334-0.348.1147.apk
Rot, bekannt, nicht melden: dreh_1072, dreh_2065, blick_2179 – Gegner drehen sich manchmal nicht ganz zum Ziel; wolf_mess_438, ausholen_1000 – messen nur, sperren nicht. Sonst alles grün. Lauf 52055363998.

Gegengelesen: Bello, 27.12. (Inhalt und Reihenfolge; Lagen 334.11, 334.12, 334.17, 334.18 sind nur am Code gelesen, nicht am Gerät)

Auftrag: Ja des Chefs zu Testbuild 334, 26.12. im Chat (Spracheingabe, sinngemäß bestätigt mit „Kein Stress wegen Testbild 334 …“), weitergegeben von Bello.

Testbuild = `main` (`0c94f99839`, im Spiel gleich `bf0218baae`) und nur diese Prüfliste dazu. Die Liste prüft zuerst Start und Beenden, dann die neue Wirkungsanzeige und die Zustandseffekte im Kampf, die Ladebilder und die nachgebesserten Figuren. Katze und Landkarte prüfen, ob ihre Dateien jetzt im Paket sind.

Nicht in diesem Bau, nicht prüfen: der neue Krogg und Grak, die ruhigeren Kampfbewegungen, Skelette und Wiedergänger.

Ein Weg: über Build 333 installieren; im Reiter „Test“ zuerst „Bildrate“ anschalten, dann je Zeile → „Lage herstellen“. Je Zeile reicht Passt oder Falsch.

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 334.1 | Technik | D | Handy | Das Spiel frisch starten und im Hauptmenü „Weiter“ oder eine Zeile dieser Liste wählen; dabei auf die Wartezeit achten und im Dorf die Leute, im Kampf Held und Gegner ansehen | Das Spiel startet ohne Hänger; die Ladezeit ist nicht länger als in Build 333; alle Figuren sind zu sehen | Das Spiel bleibt beim Start stehen; Ladezeit deutlich länger; Figuren fehlen oder stehen als graue Platzhalter da |
| 334.2 | Technik | D | Handy | Mit einem vorhandenen Spielstand ins Hauptmenü gehen (nach einer beliebigen Zeile dieser Liste: Menü → Hauptmenü), dort „Spiel beenden“ wählen und bestätigen | Das Spiel schließt sauber, ohne Meldung des Handys | Das Handy meldet, das Spiel sei abgestürzt oder reagiere nicht |
| 334.3 | Welt | A11 | Handy | Zeile 334.3 → „Lage herstellen“ (Gasthaus); die rote Katze liegt klein beim Kamin, am Fass oder mitten im Raum und ist im dunklen Raum schwer zu erkennen, darum mit zwei Fingern heranholen; ihr bis zu zwei Minuten zusehen | Die Katze ist zu sehen und bewegt sich (sie setzt sich auf, putzt sich manchmal, legt sich wieder hin) | Keine Katze im Gasthaus |
| 334.4 | Welt | N9 | Handy | Zeile 334.4 → „Lage herstellen“ (Dorf am Markt); die Karte öffnen und die Landkarte ansehen | Die Ortsnamen auf der Landkarte stehen in Handschrift | Ortsnamen in der gewöhnlichen Druckschrift des Spiels; Namen fehlen |
| 334.5 | Kampf | B | Handy | Zeile 334.5 → „Lage herstellen“ (Goblins, Lichtung, eigener Held mit vollen Vorräten); im Kampf Steinhaut trinken, im nächsten Zug Berserkertrank; dann auf die Zeichen im Spielerkasten tippen | Die Tränke stehen als Zeichen mit Rundenzahl in einer eigenen Zeile im Spielerkasten; der Name des Helden bleibt ganz; ein Tipp auf ein Zeichen zeigt die Erklärung; Kerbholz und Knöpfe darunter lassen sich gut treffen | Zeichen fehlen; Name abgeschnitten; Tipp zeigt nichts; Knöpfe zu klein oder verdeckt |
| 334.6 | Kampf | B | Handy | Dieselbe Lage wie 334.5 mit „Bildrate“ an; nach Steinhaut und Berserkertrank den Helden ansehen, mit zwei Fingern heranholen | Die Wirkung der Tränke ist an der Figur zu sehen, gedämpft und nicht grell; am Kopf sitzt nichts; der Kampf läuft dabei flüssig | Nichts zu sehen; grelles oder flackerndes Leuchten; etwas klebt am Kopf; Bild ruckelt, solange die Wirkung läuft |
| 334.7 | Kampf | B | Handy | Zeile 334.7 → „Lage herstellen“ (Spinne allein, Lichtung, Held fällt nicht) mit „Bildrate“ an; kämpfen, bis die Spinne den Helden vergiftet hat | Das Gift ist am Helden zu sehen, gedämpft, nichts am Kopf; im Spielerkasten steht das Zeichen dazu; der Kampf läuft flüssig | Gift nicht zu sehen; grell; etwas am Kopf; Zeichen fehlt; Bild ruckelt |
| 334.8 | Kampf | B | Handy | Zeile 334.8 → „Lage herstellen“ (Goblins, Lichtung, volle Tasche) mit „Bildrate“ an; aus der Tasche Alchemistenfeuer auf einen Goblin werfen | Der getroffene Goblin brennt sichtbar, gedämpft, nichts am Kopf; der Kampf läuft flüssig | Kein Brennen zu sehen; grell; Flammen am Kopf; Bild ruckelt |
| 334.9 | Welt | A | Handy | Zeile 334.9 → „Lage herstellen“ (Flüsterwald am östlichen Ausgang, Mittag); nach rechts aus dem Gebiet in den Tiefen Flüsterwald gehen | Beim Wechsel zu Fuß steht ein Ladebild des Tiefen Flüsterwalds mit dem Ortsnamen, dann geht es weich in den Ort | Nur Schwarz ohne Bild; Bild springt hart; falscher Ort im Bild |
| 334.10 | Welt | A | Handy | Zeile 334.10 → „Lage herstellen“ (Flüsterwald bei den Menhiren, Nacht); Menü → Hauptmenü → „Weiter“. Bei Bedarf wiederholen: das Spiel wechselt zwischen den Bildern der Stelle | Neues Ladebild des Flüsterwalds (Menhire im hohen Gras) steht unter dem Ortsnamen; bei Nacht dunkel, aber lesbar | Bild fehlt; Bild so dunkel, dass nichts zu erkennen ist |
| 334.11 | Welt | A | Handy | Zeile 334.11 → „Lage herstellen“ (Thessas Kramladen); Menü → Hauptmenü → „Weiter“, zwei- bis dreimal, bis verschiedene Bilder kamen | Die Ladebilder des Ladens zeigen den Tresen im Kerzenlicht und Thessa in ihrer Kleidung | Thessa ohne Kleidung; Bild fehlt |
| 334.12 | Welt | A | Handy | Zeile 334.12 → „Lage herstellen“ (Tempel); Menü → Hauptmenü → „Weiter“, zwei- bis dreimal, bis verschiedene Bilder kamen | Die Ladebilder des Tempels zeigen den Raum im Kerzenlicht; der Priester trägt sein dunkles Gewand | Priester im alten hellen Gewand mit Sonne; Bild fehlt |
| 334.13 | Bild | B | Handy | Zeile 334.13 → „Lage herstellen“ (Goblins, Lichtung); die Goblins mit zwei Fingern heranholen und von der Seite ansehen | Die Taille der Goblins ist geschlossen, kein Loch zwischen Rumpf und Beinen | Loch oder Spalt an der Taille |
| 334.14 | Bild | B | Handy | Zeile 334.14 → „Lage herstellen“ (Kobolde, Lichtung); die Kobolde mit zwei Fingern heranholen und von der Seite ansehen | Die Taille der Kobolde ist geschlossen, kein Loch zwischen Rumpf und Beinen | Loch oder Spalt an der Taille |
| 334.15 | Bild | B | Handy | Zeile 334.15 → „Lage herstellen“ (Wölfe, Lichtung, Söldner als Zauberlehrling); den Söldner im Kampf von hinten ansehen | Der Söldner trägt seine Robe, am Rücken scheint keine Haut durch | Haut am Rücken oder an der Seite zu sehen |
| 334.16 | Welt | C3 | Handy | Zeile 334.16 → „Lage herstellen“ (Flüsterwald am Teich, Mittag); zu einem Heilkraut gehen, erst darüber laufen, dann davor stehen bleiben und den Aktionsknopf antippen | Drüberlaufen sammelt nichts; vor dem Kraut zeigt der Aktionsknopf den Korb; Antippen sammelt genau einmal, danach ist das Kraut weg | Kraut wird beim Drüberlaufen gesammelt; Knopf zeigt keinen Korb; Sammeln geht mehrmals |
| 334.17 | Spiel | C4 | Handy | Hauptmenü → neues Spiel → Erschaffung, bei den Fertigkeiten; die Fertigkeiten ansehen und Bergbau gedrückt halten | Fertigkeiten, die in diesem Kapitel noch nichts bewirken, sind als solche markiert und bleiben wählbar; Bergbau ist dabei | Keine Markierung; markierte Fertigkeit lässt sich nicht wählen; Bergbau fehlt |
| 334.18 | Spiel | C5 | Handy | Zeile 334.18 → „Lage herstellen“ (Kapitelende, die Aufträge sind abgegeben); im Dorf bei Thessa einkaufen und bei Borin die Reparaturliste öffnen | Der Ruf bei der Person ist zu sehen, und die Preise sind niedriger als vor dem Auftrag | Kein Ruf zu sehen; Preise wie für einen Fremden |

## Lagen

- 334.3: ort=inn:5:5:UP merker=+intro_done
- 334.4: ort=village:15:9:DOWN uhr=12:00
- 334.5: probe=GOBLINS kerben kampfort=lichtung held=spiel vorraete
- 334.7: probe=SPINNE kerben kampfort=lichtung unsterblich
- 334.8: probe=GOBLINS kerben kampfort=lichtung tasche=voll
- 334.9: ort=forest:18:10:RIGHT uhr=12:00
- 334.10: ort=forest:14:26:DOWN uhr=23:00
- 334.11: ort=shop:4:5:UP merker=+intro_done
- 334.12: ort=temple:4:5:UP merker=+intro_done
- 334.13: probe=GOBLINS kerben kampfort=lichtung
- 334.14: probe=KOBOLDS kerben kampfort=lichtung
- 334.15: probe=WOLVES kerben kampfort=lichtung soeldner=Zauberlehrling
- 334.16: ort=forest:7:18:DOWN uhr=12:00
- 334.18: station=Kapitelende

## Ergebnis

Chef, 27.12., im Chat (weitergegeben von Bello, 27.12., 13:35); Wortlaut der Liste des Chefs, Tippfehler der Spracheingabe belassen:

- 334.1 ✓
- 334.2 ✓ Keine Schaltpläne dafür im Hauptmenü, aber über Android Zurück kommt man zu der
- 334.3 ✓ Aber: Ösugwege sehr eckig und ggf Kollisionslontrolöe mit Stuhl/Tisch
- 334.4 ✓ siehe Chat
- 334.5 ✓
- 334.6 ✓
- 334.7 ✗ siehe Chat
- 334.8 ✓
- 334.9 ✓
- 334.10 ✗ siehe Chat,  weiß nicht, was Ziel sein soll
- 334.11 ✓
- 334.12 ✓
- 334.13 ✓
- 334.14 ✓
- 334.15 ✓ Aber Nebenbefund siehe Chat
- 334.16 ✓ Sehr schön
- 334.17 ✗ siehe Chat
- 334.18 ✗ wo ist er denn zu sehen? siehe Chat

Lesart von Bello und „siehe Chat“ in Kurzform (Wortlaute in `docs/PROJEKTPLAN.md`, Stand 27.12.):

- 334.2: Im Hauptmenü gibt es keinen Knopf „Spiel beenden“; die Frage kommt nur über Android-Zurück (`godot/skripte/hauptmenue.gd:40`). Die Zeile der Liste war falsch beschrieben.
- 334.3: Die Katze ist da; ihre Laufwege sind sehr eckig, und sie läuft womöglich durch Stuhl und Tisch.
- 334.4: Handschrift für den Chef nicht als solche erkennbar; die Zeile hätte als Bild auf Telegram gereicht. Fund: „Tiefer Flüsterwald“ läuft in den Kartenrahmen.
- 334.7: Die Spinne sagt „Netz werfen“ an und wirft nicht, vergiftet nicht; der Held läuft bei Wehr und Gegenschlag von selbst heran; nichts davon steht im Kampfbericht. Gift nicht prüfbar.
- 334.10: Das Ladebild wechselt draußen nie (je Stelle nur eine Ansicht); die Zeile versprach einen Wechsel.
- 334.15: Robe passt; Ruckeln beim Zaubern (wohl Arkanpfeil), fünfmal Skriptfehler `get_parent` auf freigegebener Instanz.
- 334.17: Erschaffung uneinheitlich: zwei Magieschulen gesperrt, wirkungslose Fertigkeiten wählbar mit Hinweis; Chef will darüber sprechen.
- 334.18: Einblendung und Nachlass passen; die Rufstufe steht nirgends zum Nachlesen.
- Dazu: Ladebild springt bei „Weiter“ (Kamerarand 92); Waffe des Helden im Kampf nicht erkennbar (elf von 21 Waffen ohne Kampfmodell); Menüknöpfe ohne sichtbare Rückmeldung beim Drücken; „Bestiarium“ passt nicht zu Leuten.

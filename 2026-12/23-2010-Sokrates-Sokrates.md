# Entscheidungen für den Abend (Sokrates, 23.12.)

Alles, was auf dein Wort wartet, in einer Liste. Je Zeile: die Frage, meine Empfehlung, der Beleg. Reihenfolge nach Hebel.

## A. Freigaben nach `main` (Linux-Kerntest ist bei allen grün)

| Nr. | Was | Frage | Empfehlung | Beleg |
|---|---|---|---|---|
| A1 | **Zufallsspieler** (Leipzig, nur die Testdatei) | Nach `main`? | **Ja.** Er läuft wieder und kommt in 8 von 8 Läufen bis Krogg. | `sitzungen-23-12\leipzig\bericht.md`, Linux 233 gut, 0 rot |
| A2 | **Welt-Tests** (Offenbach, zwei sperrende Tests: kein Schweben, Tippen trifft) | Nach `main`, und ein Lauf am Bauserver als Beleg? | **Ja zu beidem.** Die zwei Tests brauchen gebaute Modelle und sind erst am Bauserver wirklich belegt. | `sitzungen-23-12\offenbach\bericht.md`, Linux 233 gut, 0 rot |
| A3 | **Sammeln über den Aktionsknopf** (Mainz, Korb-Zeichen, beide Bewegungen) | Erst Film und Bilder vom Bauserver, dann deine Abnahme, dann `main`. | Lauf starten (siehe C1). | `sitzungen-23-12\mainz\bericht.md`, Linux 234 gut, 0 rot |

## B. Inhaltliche Entscheidungen

| Nr. | Was | Frage | Empfehlung | Beleg |
|---|---|---|---|---|
| B1 | **Kapitel 2** (Homer, ganz geschrieben) | Sechs Fragen vorn in der Lesefassung; die wichtigste: Passt es als Grundlage? | **Ja.** Ich habe es ganz gelesen; Ton, Figuren und roter Faden tragen. | `sitzungen-23-12\homer\k2-gesamt-lesefassung.md` |
| B2 | **Ruf: wie viel bringt ein Auftrag** | Hebt jeder erledigte Auftrag die Stufe bei dieser Person um eins? | **Ja.** In Kapitel 1 erreicht man dann je Person „Bekannt“ (10 % Nachlass). | `sitzungen-23-12\nuernberg\bericht.md`, Nachtrag |
| B3 | **Ruf: Nachlass beim Händler** | Bekommt man bei Thessa und Morwen denselben Nachlass wie bei Borin? | **Ja, derselbe Wert**, eine Regel statt zwei. | ebenda |
| B4 | **Ruf-Texte** (Grüße, Preiszeilen, je eine Auskunft für fünf Personen) | Freigeben? | Erst lesen; ohne die Texte lässt sich Rufwert, Stufe und Preis trotzdem schon bauen. | `docs/STORY-RUF-K1.md` |
| B5 | **Zwei Stellen im Dorf** (Offenbachs Lauftest) | Beheben, oder als bekannt führen? | **Als bekannt führen.** Der Held gleitet weiter, 5 cm und 0,4 cm zu nah, am Handy kaum zu sehen. | `sitzungen-23-12\offenbach\bilder\fund_22_27.png`, `fund_22_11.png` |
| B6 | **Beleg „spielt Kapitel 1 durch“** | Reicht die Kette der Teilstrecken, oder soll der Zufallsspieler klüger kämpfen, bis er Krogg und Grak selbst schlägt? | **Kette reicht für jetzt.** Der klügere Kampf kommt nach „Kampf passt“. | `sitzungen-23-12\leipzig\bericht.md` |
| B7 | **Prüfung zum Gesellen außerhalb des Kampfs** | Soll eine Sitzung dazu zuerst einen Regelvorschlag machen? | **Ja.** Ohne sie sind Schatzjäger und drei Meisterschaften unerreichbar. | Plan 1.2, `godot/regeln/brs_fertigkeit.gd:105` |
| B8 | **Blutzahnhöhle lebendiger** | Über den abgenommenen Stand vom 8.12. hinaus? | Erst ein Vorschlag mit Bild aus den gekauften Effekten, dann entscheiden. | `docs/entwurf/4.3-hoehle/13_abnahme_spielsicht.jpg` |
| B9 | **Hund und Katze** (Geminis erste Probe) | Siehst du es wie ich? | Zurück an Gemini; die zweite Probe ist bestellt. | `probe_umhang\dorf_katze_hund\` |

## C. Was nur du tun kannst

| Nr. | Was | Warum du |
|---|---|---|
| C1 | **Bauserver-Lauf für das Sammeln** starten: auf GitHub unter Actions den Ablauf „Godot (Umzug 348)“ wählen, „Run workflow“, Zweig `claude/mainz-sammeln-aktionsknopf-7ea2fe`, Feld `bilder` mit `568`. | Am Rechner fehlt das Werkzeug dafür, und im Browser der App ist niemand bei GitHub angemeldet. Dein Ja zum Lauf liegt vor. |
| C2 | **NPC-Zip hochladen:** `C:\Bornim\ergebnisse\npc-einbau\npc_stufe4_v2.zip` an Release `stufe1` im Kaufrepo. | Weder Gemini noch ich haben Zugang. Danach: ein Bauserver-Lauf und der Dorf-Film (dein „Ja, beides frei“ deckt das). |

## D. Kleines, ohne Eile

- Fünf Reste zum Regelwächter (Potsdam), stehen als offen im Plan unter 2.3.
- Leipzigs drei Funde, darunter: Nach einer Niederlage gegen Krogg oder Grak erscheint kurz deren Sterbesatz.
- Gothas Fund: ein Test zur Schirmhöhe misst 1023 statt 1025.
- Atmen nach dem Rennen ist auf `main`, am Handy noch nicht angesehen.

# Schleichen: die Zeichen über den Köpfen (Entwurf)

**Entwurf Story-Profil, 29.12.2026. Nicht abgenommen, nicht im Spiel.** Auftrag Bello 29.12.; Anlass Chef 29.12. beim Testen von Testbuild 335: „Wird eigentlich irgendwo erklärt, was rote und weiße Rufezeichen bedeuten? Kann ich das irgendwo einsehen?“

## Bestand

- Das Handbuch hat einen Absatz zum Schleichen: `[423.kampf.schleichen]` „Aus dem Schatten“ (`STORY-HANDBUCH-2.md`, gleich in `godot/daten/texte.json`). Er nennt Schleichtaste, Hinterhalt, viele Gegner, Bosse und schwere Rüstung. Die Zeichen nennt er nicht.
- Weitere Sätze zum Schleichen: `[954.1.fert.schleichen]` (Erschaffung), `[870.14.ding.klirrt]` (schwere Rüstung).
- Zu den Zeichen selbst: kein Satz gefunden. Gesucht in `docs/STORY-*.md` und `godot/daten/texte.json` nach „Schleich“, „Rufzeichen“, „Ausrufezeichen“, „exclamation“, „geduckt“, „entdeckt“.

## Vorschlag

Der Absatz „Aus dem Schatten“ bleibt, wie er ist. Der neue Absatz steht direkt dahinter. Die Marken sind Vorschläge.

### Handbuch `[423.kampf.zeichen]`

| Nr. | Deutsch | Englisch |
| --- | --- | --- |
| 1 | **Zeichen über den Köpfen.** Beim Schleichen warnt dich ein weißes Ausrufezeichen über einem Gegner: Er hat etwas bemerkt, bleibt stehen und sieht zu dir her; du hörst dein Herz schlagen. | **Signs above their heads.** While you sneak, a white exclamation mark above a foe warns you: the foe has noticed something, stops and looks your way; you hear your heart beat. |
| 2 | Je länger er dich sieht, desto kräftiger wird das Zeichen. | The longer the foe sees you, the stronger the mark grows. |
| 3 | Kommst du ihm aus den Augen, vergisst er dich nach und nach. | Slip out of sight and you are slowly forgotten. |
| 4 | Wird das Zeichen rot, bist du entdeckt: Was jagt, jagt dich jetzt. | When the mark turns red, you are found: whatever hunts will hunt you now. |
| 5 | Bäume und Mauern verdecken dich ganz; von hinten und wenn du stillstehst, sieht er dich später, mit Übung im Schleichen noch später. | Trees and walls hide you completely; from behind and while you stand still you are seen later, and later still with practice in Stealth. |
| 6 | Dunkelheit ohne eigenes Licht hilft nur gegen Augen, die nachts nicht sehen. | Darkness without a light of your own helps only against eyes that cannot see at night. |
| 7 | Wer zu schwer trägt, ist zu laut zum Schleichen. | Carry too much and you are too loud to sneak. |
| 8 | Ein goldenes Ausrufezeichen über Leuten heißt: Sie haben dir etwas Neues zu sagen. | A golden exclamation mark above people means: they have something new to tell you. |

### Hinweis `[954a.5.hinweis]` (einmal je Spielstand, beim ersten Schleichen)

| Nr. | Deutsch | Englisch |
| --- | --- | --- |
| 9 | Ein weißes Ausrufezeichen über einem Gegner warnt dich, ein rotes heißt entdeckt; kommst du unentdeckt heran, bist du im Kampf zuerst am Zug. | A white exclamation mark above a foe warns you, a red one means you are found; get close undiscovered and you act first in the fight. |

## Belege am Code (Stand `main` 29.12.)

| Nr. | Beleg |
| --- | --- |
| 1 | `herde.gd` `_horche`: Wer den geduckten Helden sieht, stutzt, hält an, dreht sich hin; Herzschlag. Aufrecht entsteht kein neuer Verdacht. `streuner.gd` `zeige_verdacht`: Zeichen in der Textfarbe. |
| 2 | `zeige_verdacht`: Das Zeichen wird mit dem Verdacht deckender. |
| 3 | `schleichen.gd` `verdacht`: Ohne Sicht sinkt der Verdacht langsamer, als er steigt. Das Zeichen selbst steht nur, solange der Gegner ihn sieht; darum sagt der Satz „vergisst“ und nicht „verblasst“. |
| 4 | `zeige_verdacht`: rot bei vollem Verdacht und zu Beginn jeder Jagd. `_horche`: Wanderer und deutlich Schwächere wissen es dann nur und jagen nicht; darum „was jagt“. |
| 5 | `schleichen.gd` `verdeckt` (Bäume, Mauern, Höhlenwand, Dächer, Tor, Regal), `reichweite` (hinten, Stillstehen, Fertigkeit). |
| 6 | `schleichen.gd` `licht`: wirkt nicht bei Arten mit Nachtsicht. Das sind laut Werteliste Wolf, Goblins, Kobold, Riesenratte, Fledermaus, Riesenspinne, Skelett, Zombie, Ghul. |
| 7 | `schleichen.gd` `hindernis`: über der Tragkraft kein Schleichen. |
| 8 | `ruf.gd`, `leute.gd` `rufe`: Wer schon mit dem Helden sprach und Neues hat, zeigt ein goldenes „!“. |
| 9 | `schleichen.gd` Kopf: „Wer vor der Entdeckung angreift, beginnt den Kampf.“ |

## Für die Prüfer

- **Wort:** „Ausrufezeichen“ statt „Rufzeichen“, weil „Rufzeichen“ in Deutschland meist die Funkkennung meint.
- **Weggelassen:** Volk und Statur (kleine Körper fallen weniger auf) und dass dicht vor den Augen eines Gegners nichts hilft. Beides stimmt, macht den Absatz aber länger.
- **Nicht doppelt:** Bosse und schwere Rüstung stehen schon in „Aus dem Schatten“.
- **Satz 6** ist bewusst vorsichtig: In Kapitel 1 sehen fast alle Gegner im Dunkeln.
- **Nicht geprüft:** das Verhalten im laufenden Spiel; die Belege sind am Code gelesen.

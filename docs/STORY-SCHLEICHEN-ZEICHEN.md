# Schleichen: die Zeichen über den Köpfen (Entwurf)

**Entwurf Story-Profil, 29.12.2026, Fassung 2 nach dem ersten Prüfer. Nicht abgenommen, nicht im Spiel.** Auftrag Bello 29.12.; Anlass Chef 29.12. beim Testen von Testbuild 335: „Wird eigentlich irgendwo erklärt, was rote und weiße Rufezeichen bedeuten? Kann ich das irgendwo einsehen?“

## Bestand

- Das Handbuch hat einen Absatz zum Schleichen: `[423.kampf.schleichen]` „Aus dem Schatten“ (`STORY-HANDBUCH-2.md`, gleich in `godot/daten/texte.json`). Er nennt Schleichtaste, Hinterhalt, viele Gegner, Bosse und schwere Rüstung. Die Zeichen nennt er nicht.
- Weitere Sätze zum Schleichen: `[954.1.fert.schleichen]` (Erschaffung), `[870.14.ding.klirrt]` (schwere Rüstung).
- Zu den Zeichen selbst: kein Satz gefunden. Gesucht in `docs/STORY-*.md` und `godot/daten/texte.json` nach „Schleich“, „Rufzeichen“, „Ausrufezeichen“, „exclamation“, „geduckt“, „entdeckt“.

## Vorschlag

Der neue Absatz steht direkt hinter „Aus dem Schatten“. „Aus dem Schatten“ bekommt einen Satz dazu (Nr. 7). Die Marken sind Vorschläge.

### Handbuch `[423.kampf.zeichen]`

| Nr. | Deutsch | Englisch |
| --- | --- | --- |
| 1 | **Zeichen über den Köpfen.** Ein weißes Ausrufezeichen über einem Gegner warnt dich beim Schleichen: Er ahnt etwas und sieht zu dir her. | **Signs above their heads.** While you sneak, a white exclamation mark above a foe warns you: the foe suspects something and looks your way. |
| 2 | Bleib stehen oder geh hinter einen Baum oder eine Mauer, dann beruhigt er sich oft wieder. | Stand still or step behind a tree or a wall, and the foe will often settle again. |
| 3 | Solange das Zeichen nicht rot ist, kannst du ihn noch überraschen. | As long as the mark is not red, you can still take the foe by surprise. |
| 4 | Rot heißt: Er hat dich entdeckt, und die meisten greifen an. | Red means you are found, and most will attack. |
| 5 | Von hinten bemerkt er dich erst aus der Nähe, und mit Übung im Schleichen kommst du noch näher heran. | From behind you are noticed only at close range, and with practice in Stealth you get closer still. |
| 6 | Ein goldenes Ausrufezeichen über Leuten heißt: Sie haben dir etwas Neues zu sagen. | A golden exclamation mark above people means: they have something new to tell you. |

### Zusatz in `[423.kampf.schleichen]` „Aus dem Schatten“, hinter „sie klirrt.“

| Nr. | Deutsch | Englisch |
| --- | --- | --- |
| 7 | Wer zu schwer trägt, ist zu laut. | Carry too much and you are too loud. |

### Hinweis `[954a.5.hinweis]` (einmal je Spielstand, beim ersten Schleichen)

| Nr. | Deutsch | Englisch |
| --- | --- | --- |
| 8 | Weißes Ausrufezeichen: Ein Gegner ahnt etwas. Rotes: Er hat dich entdeckt. Greifst du vorher an, bist du zuerst am Zug. | White exclamation mark: a foe suspects something. Red: you are found. Attack before that and you act first. |

## Belege am Code (Stand `main` 29.12.)

| Nr. | Beleg |
| --- | --- |
| 1 | `herde.gd` `_horche`: Wer den geduckten Helden sieht, stutzt, hält an, dreht sich hin. Aufrecht entsteht kein neuer Verdacht. `streuner.gd` `zeige_verdacht`: Zeichen in der Textfarbe. |
| 2 | `schleichen.gd` `reichweite` (im Stehen sieht er weniger weit), `verdeckt` (Bäume, Mauern, Höhlenwand, Dächer, Tor, Regal), `verdacht` (ohne Sicht sinkt der Verdacht). „Oft“, weil dicht vor seinen Augen Stillstehen nicht hilft. |
| 3 | `herde.gd` `erschlichen`, `eroeffnung`: Der Held beginnt, solange der Verdacht nicht voll ist und der Gegner nicht jagt. Bosse ausgenommen, das steht in „Aus dem Schatten“. |
| 4 | `zeige_verdacht`: rot bei vollem Verdacht und zu Beginn jeder Jagd. `_horche`: Wanderer und deutlich Schwächere wissen es dann nur und jagen nicht; darum „die meisten“. |
| 5 | `schleichen.gd` `reichweite`: Blick von hinten und Fertigkeit verkürzen die Entfernung, aus der er den Helden sieht. |
| 6 | `ruf.gd`, `leute.gd` `rufe`: Wer schon mit dem Helden sprach und Neues hat, zeigt ein goldenes „!“. |
| 7 | `schleichen.gd` `hindernis`: über der Tragkraft kein Schleichen. |
| 8 | wie 1, 3 und 4. |

## Für die Prüfer

- **Wort:** „Ausrufezeichen“ statt „Rufzeichen“, weil „Rufzeichen“ in Deutschland meist die Funkkennung meint.
- **Gegenüber Fassung 1 gestrichen** (erster Prüfer): das Wachsen des Zeichens (bis Rot vergeht nur ein Bruchteil einer Sekunde), die Dunkelheit (hilft in Kapitel 1 kaum, fast alle Gegner sehen nachts), der Herzschlag.
- **Satz 5, zweite Hälfte** (Übung) ist ein Zusatz zum Vorschlag des Prüfers; ohne sie endet der Satz nach „Nähe“.
- **Hinweis:** drei kurze Sätze statt eines langen, weil das am Handy schneller zu lesen ist.
- **Weggelassen:** Volk und Statur (kleine Körper fallen weniger auf).
- **Nicht geprüft:** das Verhalten im laufenden Spiel; die Belege sind am Code gelesen.

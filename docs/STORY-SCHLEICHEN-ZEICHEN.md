# Schleichen: die Zeichen über den Köpfen

**Abgenommen vom Chef am 29.12.2026, 16:36 (Telegram, Daumen 454514365).** Fassung 5 des Story-Profils nach zwei Prüfern (Text und Code). Auftrag Bello 29.12.; Anlass Chef 29.12. beim Testen von Testbuild 335: „Wird eigentlich irgendwo erklärt, was rote und weiße Rufezeichen bedeuten? Kann ich das irgendwo einsehen?“

## Bestand

- Das Handbuch hat einen Absatz zum Schleichen: `[423.kampf.schleichen]` „Aus dem Schatten“ (`STORY-HANDBUCH-2.md`, gleich in `godot/daten/texte.json`). Er nennt Schleichtaste, Hinterhalt, viele Gegner, Bosse und schwere Rüstung. Die Zeichen nennt er nicht.
- Weitere Sätze zum Schleichen: `[954.1.fert.schleichen]` (Erschaffung), `[870.14.ding.klirrt]` (schwere Rüstung).
- Zu den Zeichen selbst: kein Satz gefunden. Gesucht in `docs/STORY-*.md` und `godot/daten/texte.json` nach „Schleich“, „Rufzeichen“, „Ausrufezeichen“, „exclamation“, „geduckt“, „entdeckt“.

## Vorschlag

Der neue Absatz steht direkt hinter „Aus dem Schatten“. „Aus dem Schatten“ bekommt einen Satz dazu (Nr. 8). Die Marken sind Vorschläge. Der Handbuch-Absatz hat deutsch 447 und englisch 439 Zeichen.

### Handbuch `[423.kampf.zeichen]`

| Nr. | Deutsch | Englisch |
| --- | --- | --- |
| 1 | **Zeichen über den Köpfen.** Ein weißes Ausrufezeichen über einem Gegner: Er ahnt etwas. | **Signs above their heads.** A white exclamation mark above a foe: the foe suspects something. |
| 2 | Bleib stehen, dann beruhigt er sich manchmal. | Stand still and the foe may settle. |
| 3 | Solange es weiß ist, kannst du ihn noch überraschen. | As long as it is white, you can still take the foe by surprise. |
| 4 | Rot heißt: entdeckt, er jagt dich, bis du weit genug weg bist. | Red means found and hunted until you are far enough away. |
| 5 | Ratten etwa jagen nie: Ihr Zeichen verschwindet, auch wenn sie dich entdeckt haben. | Rats, for one, never hunt: their mark vanishes even when they have found you. |
| 6 | Von hinten bemerkt er dich erst aus der Nähe. | From behind you are noticed only at close range. |
| 7 | Ein goldenes Ausrufezeichen über Leuten: Sie haben dir Neues zu sagen. | A golden exclamation mark above people: they have news for you. |

### Zusatz in `[423.kampf.schleichen]` „Aus dem Schatten“, hinter „sie klirrt.“

| Nr. | Deutsch | Englisch |
| --- | --- | --- |
| 8 | Wer zu schwer trägt, ist zum Schleichen zu laut. | Carry too much and you are too loud to sneak. |

### Hinweis `[954a.5.hinweis]` (einmal je Spielstand, beim ersten Schleichen)

| Nr. | Deutsch | Englisch |
| --- | --- | --- |
| 9 | Weißes Ausrufezeichen: Ein Gegner ahnt etwas. Rotes: Er hat dich entdeckt. Greifst du vorher an, bist du zuerst am Zug. | White exclamation mark: a foe suspects something. Red: you are found. Attack before that and you act first. |

## Belege am Code (Stand `main` 29.12.)

| Nr. | Beleg |
| --- | --- |
| 1 | `herde.gd` `_horche`: Wer den geduckten Helden sieht, stutzt, hält an, dreht sich hin. Aufrecht entsteht kein neuer Verdacht. `streuner.gd` `zeige_verdacht`: Zeichen in der Textfarbe. |
| 2 | `schleichen.gd` `reichweite` (im Stehen sieht er weniger weit), `verdacht` (ohne Sicht sinkt der Verdacht). Deckung nennt der Satz nicht mehr: In der kurzen Zeit erreicht sie kaum jemand. „Manchmal“, weil das weiße Zeichen nur einen Bruchteil einer Sekunde steht und dicht vor seinen Augen Stillstehen nicht hilft. |
| 3 | `herde.gd` `erschlichen`, `eroeffnung`: Der Held beginnt, solange der Verdacht nicht voll ist und der Gegner nicht jagt. Bosse ausgenommen, das steht in „Aus dem Schatten“. |
| 4 | `zeige_verdacht`: rot bei vollem Verdacht eines Jägers und zu Beginn jeder Jagd. `herde.gd`: Wer jagt, lässt ab, wenn der Held weit genug weg ist (auch an einem Schutzfeuer oder zu weit von seinem Platz). |
| 5 | `herde.gd` `_horche`: Wanderer und deutlich Schwächere merken sich die Entdeckung (`weiss_es`), hören auf zu horchen und zeigen kein Zeichen mehr; `erschlichen` gilt dann nicht mehr. Test `schleichen_karte.gd` `_zeichen`. Die Riesenratte ist Wanderer (`streuner.gd` `temper`: weder Jäger noch Lauerer). |
| 6 | `schleichen.gd` `reichweite`: Der Blick von hinten verkürzt die Entfernung, aus der er den Helden sieht. |
| 7 | `ruf.gd`, `leute.gd` `rufe`: Wer schon mit dem Helden sprach und Neues hat, zeigt ein goldenes „!“. |
| 8 | `schleichen.gd` `hindernis`: über der Tragkraft kein Schleichen. |
| 9 | wie 1, 3 und 4. Gilt nicht für Bosse; das sagt nur das Handbuch, damit der Hinweis kurz bleibt. |

## Für die Prüfer

- **Wort:** „Ausrufezeichen“ statt „Rufzeichen“, weil „Rufzeichen“ in Deutschland meist die Funkkennung meint.
- **Gestrichen seit Fassung 1:** das Wachsen des Zeichens (bis Rot vergeht nur ein Bruchteil einer Sekunde), die Dunkelheit (hilft in Kapitel 1 kaum, fast alle Gegner sehen nachts), der Herzschlag, die Übung, „beim Schleichen“ im ersten Satz (der Absatz steht hinter „Aus dem Schatten“).
- **Satz 5 beschreibt eine Schwäche der Anzeige, die der Text nicht heilt:** Der Spieler sieht nicht, ob das Zeichen verschwand, weil der Gegner sich beruhigt hat oder weil er, ohne zu jagen, Bescheid weiß.
- **Weggelassen:** Volk und Statur (kleine Körper fallen weniger auf).
- **Nicht geprüft:** das Verhalten im laufenden Spiel; die Belege sind am Code gelesen.

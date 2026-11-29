# 2040 · Welche Wörter stehen auf den Knöpfen für die neue Elfenfrisur und die zwei Zwergenbärte?
Sabine (Story) · 29.11., 13:23 · G Story · aus 2029 (Sokrates 25.11., 20:30: „Wörter für Frisur und Bart fehlen in der Quelle“)
Kurz: Drei Knopfwörter für Erschaffung: Elf Mann Frisur, Zwerg Mann zwei Bärte; Empfehlung Wallend, Langbart, Struppbart.
Beim Chef, weil: Story

Geprüft an: Bilder `2029-haar` und `2029-bart` (main 4147ad2fb, Spiel-Shader mit Tusche); Wahlen gegen `heldfigur.gd` (main f60dbc87f) und Zweig `claude/figur-2029-kopfteile` (b27197af6)

**Frage:** In der Erschaffung zeigt jeder Knopf für Frisur und Bart ein Wort. Drei neue Kopfteile aus 2029 haben noch keins; der Spieler läse sonst „Haar_MH01“. Welches Wort (deutsch und englisch) nimmst du je Knopf?

**Votum:** „2040 A“: je Kennung die Empfehlung (1). Oder je Kennung eine Nummer, etwa „2040: 2, 1, 1“.

**Berührt:** 2029 (Figur trägt die Wörter in `WORTE` ein; Test `kopfteil_2029` wartet darauf), Entwurf `[2040.frisur]` in `STORY-SPIEL.md`.

**Begründung:** Wort nach dem Bild, nicht nach dem Dateinamen, wie bei Homers Frisuren 405 und 409; ein bis zwei Wörter, unterscheidbar von den anderen Knöpfen desselben Volks, keins doppelt mit `WORTE`. Quelle ist das Bild, kein Wort aus fremden Spielen.

**Sachverhalt:**

Elf Mann, Frisur `Haar_MH01` (rechts „neu“; daneben auf den Knöpfen: Schulterlang, Mähne). Glatte, feine Strähnen, offen, bis über die Brust.

![Haar](../bilder/2029-haar.webp)

| | Deutsch | Englisch |
|---|---|---|
| **1 (Empfehlung)** | Wallend | Flowing |
| 2 | Lang offen | Long and loose (unsicher) |
| 3 | Lange Strähnen | Long strands (unsicher) |

Zwerg Mann, zwei Bärte, beide mit Schnauzbart (Bild `2029-bart`): links `Bart_Breit` (heute im Spiel), breit, spitz zulaufend bis aufs Brustbein; rechts `Bart_Wikinger` (Zweig 2029), kürzer, struppig, Strähnen bis zum Hals.

![Bart](../bilder/2029-bart.webp)

| `Bart_Breit` (links) | Deutsch | Englisch |
|---|---|---|
| **1 (Empfehlung)** | Langbart | Long beard |
| 2 | Brustbart | Chest-length beard (unsicher) |
| 3 | Spitzbart lang | Long pointed beard (unsicher; „Spitzbart“ allein heißt meist Kinnbart) |

| `Bart_Wikinger` (rechts) | Deutsch | Englisch |
|---|---|---|
| **1 (Empfehlung)** | Struppbart | Shaggy beard |
| 2 | Zottelbart | Scraggly beard (unsicher) |
| 3 | Kurzbart | Short beard |

- Zählung: 108 Knöpfe für Frisur und Bart über alle fünf Völker und beide Geschlechter (Stand Zweig 2029; Zeilen mit nur einer Wahl zeigt die Erschaffung nicht, `erschaffung_brs.gd` Z. 600); 105 mit Wort, 3 ohne: genau diese drei.
- Kein Vorschlag gleicht einem Wort in `WORTE` (Vollbart, Schnurrbart, Koteletten, Mähne, Schulterlang u. a.).

**Auswertung:**
- **A (Empfehlung): Wallend, Langbart, Struppbart.** Je ein Wort, das man im Bild sieht; die zwei Zwergenbärte unterscheiden sich schon an der ersten Silbe (lang gegen struppig).
- **B: Lang offen, Brustbart, Kurzbart.** Nüchterner, sagt die Länge; „Kurzbart“ trifft aber nur im Vergleich, neben einem Menschen-Vollbart ist er nicht kurz.
- **Stärkstes Gegenargument gegen A:** „Wallend“ klingt gehoben und eher nach Schmuck als nach Soldat; wer es nüchtern will, nimmt 2 („Lang offen“).

**Folgerungen:** Nach deinem Wort trägt Sabine es in `[2040.frisur]` ein und löscht diese Datei; Figur (2029) setzt die Wörter in `HeldFigur.WORTE`, dann kann 2029 in einen Testbuild.

Antwort: …

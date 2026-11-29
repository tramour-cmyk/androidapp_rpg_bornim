# 1753 · Streicherspur vor dem nahenden Jäger: Hörprobe und Film anhören, 👍 passt oder 👎 falsch · Klang · 29.11., 18:44

[Film von 29.11., 18:46](https://cdn.jsdelivr.net/gh/tramour-cmyk/androidapp_rpg_bornim@film/20261129-184602-1753/2026-11/29-1846-1753-Ingo.mp4) (eingetragen von meldung.sh, Ingo)

[Bild von 29.11., 18:45](https://github.com/tramour-cmyk/androidapp_rpg_bornim/blob/bilder/2026-11/29-1843-1753-Ingo.ogg) (eingetragen von meldung.sh, Ingo)

Im Wald und in der Höhle wächst unter der Ortsmusik eine dunkle Streicherspur, wenn ein Jäger näher kommt, der den Helden noch nicht bemerkt hat; die Musik wird dabei leiser und dumpfer. Dreht er ab, weicht alles in 2 s. Bemerkt er den Helden, schweigen Musik und Spur in 0,4 s bis zur Kampfmusik. Im Dorf nie, bei Lauerern und Wanderern nie. Sag 👍 oder was anders klingen soll.

- Stand: Zweig `claude/ingo-1753`, Commit `c39c3531b` (Spielcode, nicht auf main). Skript `godot/tests/spur_film_1753.gd`, ein Lauf.
- Hörprobe 45 s, Wolf (Jäger): kommt bis 5 Felder (0–8 s), dreht ab (12–24 s), kommt wieder bis 4 Felder (24–28 s), bemerkt bei 28 s: Stille, Kampf ab 31 s, Kampfmusik danach.
- Film 15 s mit Ton: der Moment „bemerkt, Stille“ dreimal.
- Pegel aus dem Lauf: nah Ortsmusik 59 % bzw. 45 %, Spur 0,45 bis 0,55 (Musik voll = 0,6), Tiefpass 1618 bzw. 925 Hz; das Band 1–4 kHz fällt beim Nähern um etwa 10 dB; bemerkt Musik und Spur 0.
- Test `godot/tests/spur_1753.gd`: 18 Kennungen (9 Jäger geben Nähe, 9 andere nie), 8 Karten in 4 Ortsarten (Wald, Höhle ja; Dorf, Häuser nein), Abdrehen, Bemerken, Musikregler; `tools/t logik` 194 gut, 0 rot.

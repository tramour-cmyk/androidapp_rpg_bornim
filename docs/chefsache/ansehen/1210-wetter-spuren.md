# 1210 · Wetter und Spuren im Dreck (W3, W4) · Quelle · 10.12.

Auftrag: Chef 10.12., 18:34 („Ja zu einem Thread Wetter und Spuren“). Zweig `claude/project-thread-ks44tx`. Code `godot/skripte/wetter.gd`, Zahlen `godot/daten/wetter.json`, Zeichnung der Spuren `godot/shader/spuren.gdshader`, Logik der Spuren `godot/regeln/spuren.gd` (aus der alten Fassung, schon da).

**Film 1 (15 s):** Regen am Mittag im Dorf (setzt weich ein), Ringe auf dem Teich im Flüsterwald, Gewitter um 23 Uhr im Dorf mit zwei Blitzen und Donner.
**Film 2 (8 s):** nach dem Regen Fußspuren im nassen Weg, dann eine Blutlache, wo ein Gegner fiel (nachgestellt).

- Aus dem Kauf R8 Weather FX: Regen, Spritzer, Ringe, Blitz. Klang: `rain_1–3`, `thunder_1–3` (CC0, schon im Spiel).
- Im Spiel nur über den Testmodus, Schalter „Wetter“: klar, Regen, Gewitter. Im normalen Spiel regnet es noch nie.
- Filme mit „Sichtlinie aus“ (Testmodus), damit der ganze Ort zu sehen ist; im Spiel regnet es nicht über dem Nebel.
- Signatur: Regen und Ringe werden nachts so dunkel wie die Nacht; der Blitz schlägt sichtbar am oberen Bildrand ein, auf freiem Boden, nicht hinter Häusern, nicht bei Leuten; sein Licht kommt von ihm. Spuren dunkeln den Boden nur ab.
- Offen: Bildrate am A56 (Testbuild); Hühner fliehen im Regen (alt) fehlt noch.

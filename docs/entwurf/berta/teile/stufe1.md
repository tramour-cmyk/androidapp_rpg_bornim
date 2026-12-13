## Stufe 1: Bauzeit oder Spielzeit?

**Alles wird im Bau vorgerechnet. Das Spiel verformt zur Laufzeit nichts frei.** (gelesen und am gebauten Modell geprüft)

| Was variiert | Wie | Wo |
|---|---|---|
| Volk | Je Volk × Tracht × Geschlecht eine eigene Datei `held_<VOLK>_<TRACHT>_<G>.bin`. Der Körper des Menschen wird über Knochenmaße umgebaut, die Kleidung wird mitgezogen. Ziele: Mensch 1,75 m; Zwerg 1,35 m, 1,35-fach breit; Hügelvolk 1,05 m, 1,15-fach; Orkstämmiger 1,85 m, 1,12-fach. | `tools/blender348/v3/held_voelker.py`, `voelker.py` (ZIELE) |
| Statur | Zwei Formschlüssel an jedem Netz: `statur_schlank` (0,85) und `statur_kraeftig` (1,2). Das Spiel setzt sie nur auf 0 oder 1, also drei Stufen. Jeder Zwischenwert wäre technisch möglich, einen Regler gibt es nicht. | `held_klassen.py:69, :522`; `godot/skripte/heldfigur.gd:23, :569–580` |
| Größe der Leute | gleichmäßiges Skalieren der ganzen Figur; Statur der Leute fest im Bau (0,84 / 1,0 / 1,2 / Zwerg 1,5) | `heldfigur.gd:2237`; `held3.py` (BW) |
| Schrankteile (Kettenhemd, Umhang, Kapuze als Gegenstand), Haare | für den Menschen gebaut, im Spiel je Knochen mit einer Abbildung an den Volkskörper gebunden | `held-klassen.json` „voelker“; `heldfigur.gd` kleide |
| Schild, Waffen | starr an einem Knochen; Lage wird beim Anlegen einmal gerechnet | `heldfigur.gd:923` bewaffne; `halt.gd`; `kampf/figur.gd:905` |

Folge: Es gibt **fünf getrennte Wege**, auf denen ein Kleid an einen Körper kommt, jeder mit eigenen festen Metern: (1) eigene Kleidung auf den Kaufkörper (`kauf_kleid.py`), (2) Volk über Knochenmaße (`held_voelker.py`, `volk_tracht.py`), (3) Statur-Formschlüssel (`held_klassen.py` statur), (4) Schrankteile über die Knochenabbildung im Spiel, (5) MakeHuman-Stücke (`kleid_mh.py`). Dazu kommen die Halterungen in Godot. Kein Weg kennt die Ergebnisse der anderen.

Was geprüft wird: `godot/tests/durchstich_1631.gd` misst den Helden nur als Menschen, Statur normal, nur in Ruhebewegungen (Zeile 49–65). Für Zwerg, Hügelvolk, Orkstämmigen, schlank und kräftig, Gehen und Rennen gibt es keinen Durchstich-Test. Die Fehler dort hat bisher nur der Chef am Handy gesehen.

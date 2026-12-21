# Magier-Robe (Baustein A – KISS v2 aus `ZAUBERER-KONZEPT.md`)

**Stand:** 20.12.2026, 21:03 (Berliner Zeit) · **Status:** **Abgenommen durch den Chef (20.12., 21:03: „Jetzt passt das. Die Schulter sieht gut aus, die Robe sieht gut aus, das Fallen sieht gut aus. Bestanden.“)**
**Film (KISS v5):** `C:\Bornim\probe_kampf\magier\magier_robe_kiss_v5.mp4` (14,00 s, 420 Bilder, 30 fps, 960×540, `tusche_licht.gdshader`, Telegram `5907`).

## Dateien (`C:\Bornim\probe_kampf\magier\`)
- **Robe-Skript:** `build_magier_robe.py` (Blender 5.2.3, 100 % prozeduraler `bmesh`-Eigenbau, keine Kaufware).
- **Animations-Export (echte Zauberer-Bewegungen):** `build_magier_anims.py` → `magier_anims.glb` (`Wiz_Idle`, `Wiz_Walk`, `Wiz_Run`, `Wiz_Cast`, `Wiz_DeathBack` aus `eingang\bewegungen_magier\`).
- **Komplett-Prototyp auf `held_WACHE_M.glb`:** `held_MAGIER_M.glb` (`Kleid` entfernt, `Male_Ranger_Feet_Boots` als flacher Schuh bei `z <= 0,115 m` unter dem Knöchelsaum `z = 0,175 m`).
- **Reiner Eigenbau (0 Kauf-Meshes, 0 Bilder):** `magier_robe_eigen.glb` (9 Teile, 1.870 Verts, 1.614 Faces, max. 4 Joints/Vertex; Rumpf + beide Ärmel nahtlos in **einem** Mesh `Magier_Robe`, inkl. symmetrischem BlendShape `liegend_flach` auf `Magier_Robe` & `Magier_Saumborte`).
- **Godot-Testszene:** `C:\Bornim\probe_kampf\godot_proj\magier_robe_film.gd` / `.tscn`.

## Was gegenüber v1 (Telegram `5902`) behoben wurde
1. **KISS ohne Weste/Mantille:** Zweite Brustschicht komplett entfernt → eine einzige durchgehende, schwere Wollrobe in dunklem Nachtblau-Schiefer (100 % matt) mit Stehkragen, dezenter Ocker-Webkante (Kragen, Ärmel, Saum), breitem mattem Ledergürtel, kleiner matter Gold-Schnalle, Beutel & Pergament. Keine durchstechenden Schichten, später frei kombinierbar mit separaten Umhängen.
2. **Echte Zauberer-Armhaltung:** Statt Schwert-&-Schild-Animationen jetzt echte Zauberer-Bewegungen (`Wiz_Idle`, `Wiz_Walk`, `Wiz_Run`, `Wiz_Cast`, `Wiz_DeathBack`).
3. **Bein-/Schuh-Durchstich behoben (`smoothstep`-Fix):** In v1 war `smoothstep(0.94, 0.68, z)` bei absteigenden Grenzen durch `max(e1 - e0, 1e-6)` auf `0` geklemmt, wodurch der gesamte Rock starr am `pelvis` hing. Mit repariertem `smoothstep` folgt der untere Rock sauber `thigh_l/r` und `calf_l/r` (bis 82 % `calf` am Knöchelsaum `z = 0,175 m`, `pelvis = 0` ab `z <= 0,68 m`).

4. **v3-Feinschliff (Telegram `5905`):**
   - **Nahtlose Raglan-Schultern:** Rumpf + linker/rechter Ärmel bilden jetzt ein einziges durchgehendes, zweiseitiges Netz (`Magier_Robe`) mit entspanntem 16-Ecken-Armloch statt angesteckter Röhren.
   - **Formschlüssel `liegend_flach`:** Symmetrischer BlendShape (flacht den Rock vorn & hinten um 62 % Richtung Beine ab, +10 % seitliche Breite) auf `Magier_Robe` und `Magier_Saumborte` – im Umfallen (`fall_ground.png`) liegt die Robe sauber flach statt als stehende Glocke. Für alle künftigen Roben (Magier, Tempel/Kleriker, Frau/Völker) automatisch mitgebaut.

5. **v4-Referenzabgleich gegen `held_WACHE_M.glb` (`wache_shoulder_ref.json`, Telegram `5906`):**
   - **B4-Hautbereinigung:** 43 übrige Achsel-Hautpunkte aus `RegularMale` entfernt (`|x| < 0,65` & `z < 1,54`) → 0 braune Stellen vorn in den Achseln.
   - **Arm-Tiefe & Schultergelenk:** Armloch um 1 Spalte nach hinten auf `y = +0,066..+0,074 m` (exakt `Kleid`), Oberkörperbreite auf `0,176 m` und Schulter-Gewichtung exakt nach `Kleid_shoulder_weights` (`spine_03 = 0` ab `x = 0,205`, `upperarm` ab `x = 0,145`) → kein Röhren-Überstand, Arme sitzen sauber seitlich am Rumpf.

6. **v5-Schulter- & Nacken-Fix (Diagnose `diag/front|left_side|right_side.png`, Telegram `5907`):**
   - **Ursache der „ausgekugelten linken Schulter“:** Side-by-Side-Gegenprobe gegen `held_WACHE_M.glb` in `Wiz_Idle` bewies, dass der Fehler im **FBX-Transfer** lag (`clavicle_l` ist bei UAL/`held_WACHE_M` 17 cm lang; 100 % Biped-Clavicle-Drehung riss die Schulter 10 cm aus der Brust – bekannt aus `tools/blender348/v3/geruest.py:19-23`). Dämpfung auf `20 %` (`Quaternion().slerp(qb, 0.20)` in `build_magier_anims.py`) behebt den Knick bei beiden Figuren komplett.
   - **Hoher Stehkragen (`z = 1,626 m` hinten/seitlich, `1,560 m` vorn):** Schließt den Nacken-Spalt von `RegularMale` sauber von allen Seiten.

## B4-Prüfung (`docs/DESIGN-STIL.md:109`, Einzelbilder in `peaks_kiss/`)
- **Stehen 360°** (`idle_front/side/back.png`): Geschlossene Silhouette, saubere Schultern, Schuhe ordentlich unter dem Saum.
- **Gehen 360°** (`walk_side_a.png`, `walk_back_a.png`): Kein Bein-/Schuh-Durchstich von vorn, seitlich oder hinten.
- **Laufen/Rennen 360°** (`run_side_a/b.png`, `run_back_a.png`): Rock schwingt mit beiden Laufbeinen sauber mit; selbst im vollen Rückschwung schlägt kein Bein/Schuh durch den Stoff.
- **Zaubern** (`cast_peak.png`): Saubere Ärmel- und Schulterverformung.
- **Umfallen** (`fall_mid.png`, `fall_ground.png`): Rock hebt und fällt sauber mit den Beinen mit, kein schwebender Schuh, kein Durchstich im Liegen.

## Nächste Schritte (erst nach Chef-Go)
- Nach Abnahme der Basis-Robe: Tempel-/Kleriker-Variante (z. B. Bruder Osric / Schwester Lyra) sowie Frauen- und Völker-Anpassung.

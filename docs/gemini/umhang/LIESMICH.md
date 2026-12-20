# Umhang- & Ausrüstungs-Ablage (`docs/gemini/umhang/`)

**Stand:** 20.12.2026 (Berliner Zeit) · **Status:** Ablage/Backup eigener Teile (noch **kein** Einbau ins Spiel; der folgt nach „Kampf fertig“).
**Werkstatt:** `C:\Bornim\probe_umhang` (außerhalb des Spielrepos, enthält zusätzlich entpackte Kaufware für lokale Tests).

## Inhalt (nur Eigenes, keine Kaufware)
- `skripte/` – Python-Skripte für Blender (`build_*.py`, `make_textures.py`, `inspect_char.py`, `prep_shield.py`). Der Basisordner ist oben über die Umgebungsvariable `PROBE_UMHANG_DIR` konfigurierbar (Standard: `C:\Bornim\probe_umhang`).
- `godot/` – Test-Szenen (`.tscn`), Skripte (`.gd`), `project.godot` und Bornim-Tusche-Shader (`cape_tusche.gdshader`).
- `texturen/` – 6 prozedural erzeugte, matte Wolltexturen (`tex_*.png`, erzeugt durch `make_textures.py`).
- `modelle/` – 6 GLBs **nur mit eigenen Teilen** (ohne Kauf-Körper/Kleidung, ohne eingebettete Bilder):
  - `cape_wache.glb`, `cape_reise.glb`, `cape_soeldner.glb`, `cape_dieb.glb`, `cape_asche.glb` (jeweils Umhang, Kragen, Spangen, Cape-Knochen + benötigte Körperknochen samt Gewichten).
  - `ausruestung_reise.glb` (Reise-Cape + `Gear_*`: Brustfibel, schräge Lederriemen, Brustband, Gürteltasche rechts, Trinkschlauch mit Korken links).
- `filme/` – die 5 aktuellen Showcase-Filme (jeweils unter 5 MB):
  - `cape_voelker_bereinigt.mp4`
  - `cape_haertetest.mp4`
  - `cape_varianten_neu.mp4`
  - `cape_ausruestung.mp4`
  - `cape_voelker_ausruestung.mp4`

## Benötigte Kaufpakete (nur lokal, nie ins Repo!)
Zum Nachbauen in der Werkstatt aus `C:\Bornim\Kaufmodelle` nach `C:\Bornim\probe_umhang\src\` entpacken:
- **Outfit/Körper (`src/outfit/`):** `Male_Ranger.gltf`/`.bin`, `Female_Ranger.gltf`/`.bin`, `Regular_Male_FullBody.gltf`/`.bin` + zugehörige `T_*.png` (Quaternius / Modular-Charakterpaket).
- **Schild (`src/shield/`):** `woden_shield_metal_frame.fbx`.
- **Animationen (`godot_test/`):** `UAL1_Standard.glb` (Universal Animation Library).

## Reihenfolge zum Nachbauen (Windows, Blender 5.2.3)
1. `skripte/make_textures.py` → erzeugt die 6 `tex_*.png` in `godot_test/textures/`.
2. `skripte/prep_shield.py` → konvertiert das Rückenschild nach `godot_test/schild.glb`.
3. `skripte/build_cape_variant.py` mit `VARIANT=wache|reise|soeldner|dieb|asche` und optional `OUT_GLB_EIGEN=<pfad>` → erzeugt die 5 Umhang-Schnitte (inkl. eigenem Export ohne Kauf-Meshes).
4. `skripte/build_cape_gear.py` mit `VARIANT=reise` und optional `OUT_GLB_EIGEN=<pfad>` → erzeugt Cape + Brustfibel/Riemen/Gürteltasche/Trinkschlauch.
5. `skripte/build_body_cape.py` / `skripte/build_race_gear.py` → proportionale Völker-Exports (`zwerg`, `frau`, `ork`).
6. Godot-Szenen in `godot/` mit `Godot_v4.7.2-stable_win64_console.exe` rendern und per `ffmpeg` zu MP4 kodieren.

## Abnahmen (Chef, 20.12.2026)
- `cape_varianten_neu.mp4` (20.12., 11:05): „Okay, also nein, du musst die Helligkeit nicht verändern, ich finde das super.“
- `cape_ausruestung.mp4` (20.12., 11:21): „Dein Cape-Gürtel-Taschen-Trinkschlauch-Video habe ich gesehen, das sieht doch ziemlich cool aus.“
- `cape_voelker_ausruestung.mp4` (20.12., 11:27): „Okay, bei deinem Video ist natürlich der alte Fehler, dass sie auf der Bodenebene durchsacken, aber ansonsten sieht's gut aus.“ (Bodenversatz liegt nur am Testboden, nicht an den Teilen.)

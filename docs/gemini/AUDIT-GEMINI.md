**Prüfer** [18.12., 19:50]

Reine Lesend-Prüfung (0 Dateiänderungen, keine schreibenden Git-Befehle). `godot` MCP lief sauber (`4.7.2.stable.official.ed1daf0bf`, `scenes: 4`, `scripts: 800`, `assets: 1657`, `other: 3075`). Bei `serena` MCP funktionierte `activate_project`, der `gdscript`-LSP schlug aber fehl (`Could not connect to 127.0.0.1:6008 within 30.0s`, vermutlich weil kein Godot-Editor läuft); ich habe daher ohne Workaround direkt per `read_file` und lesendem PowerShell geprüft.

---

### 1. Widersprüche & Lücken (`docs/PROJEKTPLAN.md` vs. `CLAUDE.md` / Repo)

- **`CLAUDE.md` lokal geändert & widerspricht Alt-Stand im Index:** `git diff -- CLAUDE.md` zeigt uncommittete Änderungen (inkl. UTF-8-BOM am Dateianfang). Neu darin u. a. `docs/KURZ-SIGNATUR.md` ([CLAUDE.md](file:///C:/Bornim/androidapp_rpg_bornim/CLAUDE.md#L16)), Verbot von `.env` / Zahlen im Code ([CLAUDE.md](file:///C:/Bornim/androidapp_rpg_bornim/CLAUDE.md#L21)) und zwei KI-Prüfer unter `.claude/agents/` ([CLAUDE.md](file:///C:/Bornim/androidapp_rpg_bornim/CLAUDE.md#L5)). `docs/KURZ-SIGNATUR.md`, `GEMINI.md`, `.mcp.json`, `.serena/`, `.claude/agents/`, `.claude/hooks/` und `CLAUDE.md.bak_20261218_1935` sind **untracked** (`git status --short`).
- **App-Kennung:** [CLAUDE.md](file:///C:/Bornim/androidapp_rpg_bornim/CLAUDE.md#L21) verbietet das Ändern von `de.bornim.game`. In [export_presets.cfg](file:///C:/Bornim/androidapp_rpg_bornim/godot/export_presets.cfg#L28) steht `package/unique_name="de.bornim.game.godot"` (Abweichung mit `.godot`-Zusatz, vermutlich Übergang während der Migration; im Plan sollte das klar abgegrenzt sein).
- **Kopfzahlen im Projektplan veraltet:** [PROJEKTPLAN.md](file:///C:/Bornim/androidapp_rpg_bornim/docs/PROJEKTPLAN.md#L13) meldet `Stand 13.11.` („Stufe 1: 2 von 4; Stufen 2–4: 0 von 35 abgehakt“). Direkt darunter sind aber **3 von 4** in Stufe 1 abgehakt (`1.1`, `1.3`, `1.4`: [PROJEKTPLAN.md](file:///C:/Bornim/androidapp_rpg_bornim/docs/PROJEKTPLAN.md#L32-L35)).
- **Widerspruch `SRD-Hinweis`:** [PROJEKTPLAN.md](file:///C:/Bornim/androidapp_rpg_bornim/docs/PROJEKTPLAN.md#L40) (2.3) nennt als Haken-Bedingung, dass `regelcheck.py` keinen alten Namen mehr findet und der Hinweis „SRD 5.1“ raus ist. In [PROJEKTPLAN.md](file:///C:/Bornim/androidapp_rpg_bornim/docs/PROJEKTPLAN.md#L15) und [PROJEKTPLAN.md](file:///C:/Bornim/androidapp_rpg_bornim/docs/PROJEKTPLAN.md#L293) (Stufe 6 / 6.1) ist genau das Entfallen des Lizenzhinweises `SRD 5.1 · CC BY 4.0` erst nach dem Marktstart vorgesehen. Zudem meldete der eigene Prüfeintrag [PROJEKTPLAN.md](file:///C:/Bornim/androidapp_rpg_bornim/docs/PROJEKTPLAN.md#L42) bereits „kein sichtbarer SRD-Hinweis im Spiel gefunden“.
- **Lokal fehlende Bau-Datei `godot/daten/werte.json`:** [brs.gd](file:///C:/Bornim/androidapp_rpg_bornim/godot/regeln/brs.gd#L4) / `:9` und [brs_held.gd](file:///C:/Bornim/androidapp_rpg_bornim/godot/regeln/brs_held.gd#L13) / `:17` erwarten `res://daten/werte.json`; die Datei existiert lokal nicht (`Test-Path` → `False`), nur `tools/sim444/werte.json` liegt vor (wird laut [godot/.gitignore](file:///C:/Bornim/androidapp_rpg_bornim/godot/.gitignore#L1) erst im Bau kopiert).
- **Widerspruch `PROJEKTPLAN.md` 4.5 vs. `KURZ-SIGNATUR.md`:** [PROJEKTPLAN.md](file:///C:/Bornim/androidapp_rpg_bornim/docs/PROJEKTPLAN.md#L274) führt `348.13 (Tusche nach Licht)` unter Signatur, implementiert ist das aber als Tiefen-/Screen-Filter (s. Abschnitt 3).

---

### 2. Tabu-Check (Zahlen im Code, Git-Index, `.tscn`, `project.godot`)

- **Git-Index (verbotene Dateien):** **Sauber** – `git ls-files` enthält keine `local.properties`, `.env`, `*.keystore`, `*.jks`, `*.p12`, `*.pfx`, `*.pem`, `*.key` oder `*.bak*`. Auch `git grep` auf API-Key-/Passwort-Muster ergab 0 Treffer.
- **Lücke in [.gitignore](file:///C:/Bornim/androidapp_rpg_bornim/.gitignore#L1-L21):** `local.properties`, `*.jks`, `*.keystore`, `*.p12`, `*.pfx`, `keystore.properties`, `signing.properties` sind gesperrt, **`.env` und `*.bak*` fehlen** (trotz Tabu in [CLAUDE.md](file:///C:/Bornim/androidapp_rpg_bornim/CLAUDE.md#L21) und untracked `CLAUDE.md.bak_20261218_1935`).
- **Unerwartete `git status`-Änderung an `godot/project.godot`:** Gegenüber HEAD wurden per `git diff -- godot/project.godot` u. a. `lights_and_shadows/directional_shadow/size=4096`, `soft_shadow_filter_quality=2`, `rendering_device/fallback_to_opengl3=true` und `boot_splash/use_filter=true` entfernt (vermutlich durch Editor-Neuspeichern; laut [CLAUDE.md](file:///C:/Bornim/androidapp_rpg_bornim/CLAUDE.md#L21) nicht committen!). Zudem sind 5 `.import`-Dateien unter `godot/figuren/` und `.claude/settings.json` lokal modifiziert.
- **4 `.tscn`-Szenen:** Alle 4 ([spiel.tscn](file:///C:/Bornim/androidapp_rpg_bornim/godot/spiel.tscn#L1-L6), [probe.tscn](file:///C:/Bornim/androidapp_rpg_bornim/godot/kampf/probe.tscn#L1-L6), [drehfilm.tscn](file:///C:/Bornim/androidapp_rpg_bornim/godot/probe/drehfilm.tscn#L1-L6), [zwischenbild_film.tscn](file:///C:/Bornim/androidapp_rpg_bornim/godot/tests/zwischenbild_film.tscn#L1-L6)) sind minimale 6-Zeilen-Hüllen mit je einem Skript-Root ohne Node-/Strukturfehler.
- **Hartcodierte Spielzahlen in `godot/regeln/*.gd`:** Positiv: `brs.gd`, `brs_fertigkeit.gd` und `brs_held.gd` lesen konsequent aus `daten/werte.json`. Folgende Spiel-/Balance-Konstanten stehen jedoch direkt im Code:
  - [arena.gd](file:///C:/Bornim/androidapp_rpg_bornim/godot/regeln/arena.gd#L15-L22): `FRONT_M := 1.4`, `BACK_M := 2.9`, `HALF_M := 0.9`, `FOE_HALF_M := 1.2`, `NEAR_M := 1.0`, `ALONE_HERO_B := 0.35`, `FOE_LEFT_BACK_M := 0.55`, `FOE_LEFT_OUT_M := 0.45`
  - [arena.gd](file:///C:/Bornim/androidapp_rpg_bornim/godot/regeln/arena.gd#L428-L429): `QUER_GRAD := 45.0`, `SCHRAEG_GRAD := 35.0`
  - [arena.gd](file:///C:/Bornim/androidapp_rpg_bornim/godot/regeln/arena.gd#L540-L542): `FLIEGER_GRAD := 90.0`, `BISS_SCHILD_GRAD := 60.0`
  - [brs_kampf.gd](file:///C:/Bornim/androidapp_rpg_bornim/godot/regeln/brs_kampf.gd#L27): `NACHTEIL_SONST := -25.0` (Fallback-Konstante im Code)
  - [tabellen.gd](file:///C:/Bornim/androidapp_rpg_bornim/godot/regeln/tabellen.gd#L16): `PROBE_STUFE := 3`
  - *(Die Konstanten in `ebene.gd` wie `GLEICH`, `SUCHE_GRAD`, `STOSS_MERK_MAX`, `FLUCHT_VERSUCHE` sind laut Kommentar Rechengenauigkeit/Speichergrenzen, keine Balance-Zahlen.)*
- **Kleiner Index-Hinweis:** `git ls-files` enthält 4 Pfade mit Umlauten in Anführungszeichen (`docs/alt/profile/Kern Büro.md`, `Prüfer.md`, `Wochenzählung.md`, `docs/profile/Oberfläche.md`) – rein formal unkritisch, unter Windows aber manchmal fehleranfällig bei Skripten.

---

### 3. Signatur-Abgleich (`docs/KURZ-SIGNATUR.md`)

- **Verstoß „Tuschelinie mitgezeichnet (nie als Filter)“** ([KURZ-SIGNATUR.md](file:///C:/Bornim/androidapp_rpg_bornim/docs/KURZ-SIGNATUR.md#L4)):
  Alle drei Tusche-Shader sind bildschirmfüllende **Post-Process-Filter** (`POSITION = vec4(VERTEX.xy, 1.0, 1.0)`, `hint_depth_texture`, `hint_screen_texture`):
  - [godot/shader/tusche.gdshader](file:///C:/Bornim/androidapp_rpg_bornim/godot/shader/tusche.gdshader#L5-L8) / `:28`
  - [godot/kampf/tusche.gdshader](file:///C:/Bornim/androidapp_rpg_bornim/godot/kampf/tusche.gdshader#L3-L6) / `:11`
  - [godot/kampf/tusche_licht.gdshader](file:///C:/Bornim/androidapp_rpg_bornim/godot/kampf/tusche_licht.gdshader#L5-L8) / `:30`
  *(Richtig umgesetzt wird immerhin „Lichtseite dünn, Schattenseite kräftig“ in `tusche.gdshader` und `tusche_licht.gdshader`.)*
- **Spannung mit „nie ohne Quelle aufhellen“** ([KURZ-SIGNATUR.md](file:///C:/Bornim/androidapp_rpg_bornim/docs/KURZ-SIGNATUR.md#L3)):
  - [kampfort.gd](file:///C:/Bornim/androidapp_rpg_bornim/godot/kampf/kampfort.gd#L358-L360): Basis-Umgebungslicht `ambient_light_color = Color(0.62, 0.66, 0.75)`, `ambient_light_energy = 0.75`; nachts (`:398-399`) noch `0.375` (`* 0.5`); Höhle (`:404-405`) `HOEHLE_UMGEBUNG` mit `1.0 * hoehle_licht()`.
  - [kampfort_licht.json](file:///C:/Bornim/androidapp_rpg_bornim/godot/daten/kampfort_licht.json#L5-L6): Wald-Tag nutzt `umgebung_staerke: 0.61` (Kommentar begründet die Anhebung per Chefwort 15.12.).
  - [licht.gd](file:///C:/Bornim/androidapp_rpg_bornim/godot/skripte/licht.gd#L29) / `:38` / `:41-42`: `NACHT_UMGEBUNG := 0.75`, `HOEHLE_UMGEBUNG := 0.12`, `INNEN_TAG_OHNE_HERD := 0.75`, `INNEN_NACHT_OHNE_HERD := 0.46` (trotz „ohne Herd“ deutliche Aufhellung ohne Quelle).
- **Material/Glanz & UI:**
  - Positiv: `SPECULAR = 0.0; ROUGHNESS = 1.0; METALLIC = 0.0` in [shader/toon.gdshader](file:///C:/Bornim/androidapp_rpg_bornim/godot/shader/toon.gdshader#L239-L241) und [kampf/toon.gdshader](file:///C:/Bornim/androidapp_rpg_bornim/godot/kampf/toon.gdshader#L97).
  - Prüfpunkt „Nur Gold, Feuer, Magie glänzen“ ([KURZ-SIGNATUR.md](file:///C:/Bornim/androidapp_rpg_bornim/docs/KURZ-SIGNATUR.md#L4)): [shader/toon.gdshader](file:///C:/Bornim/androidapp_rpg_bornim/godot/shader/toon.gdshader#L269-L275) fügt `SPECULAR_LIGHT` für **Eisen und Kettenhemd** (`v_eisen`, `v_kette`) hinzu; [kampf/toon.gdshader](file:///C:/Bornim/androidapp_rpg_bornim/godot/kampf/toon.gdshader#L5-L18) nutzt `glow`/`glut`/`glow_tex` (z. B. glühende Augen).
  - UI-Farben & Schrift passen zur Signatur (`alegreya_regular.ttf` und Gold/Schwarz-Palette in [kampf_ui.gd](file:///C:/Bornim/androidapp_rpg_bornim/godot/kampf/kampf_ui.gd#L24), `:161`, `:3678-3741`).

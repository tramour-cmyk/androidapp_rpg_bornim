# docs/gemini/WERKZEUG.md – Betriebshandbuch für Gemini-Arbeiter

Verbindliche Werkzeug-, Parallelbetriebs- und Schutzregeln für alle Gemini-Sitzungen (ausgelagert aus `GEMINI.md`).

## 1. Ordner-Trennung, Modellwahl & Shared-JSON-Sperren
- Jede Sitzung arbeitet exklusiv in ihrem eigenen Ordner/Worktree; fertige Arbeits-Worker zeitnah archivieren.
- **Modellwahl in `gemini_conv_cmd.json`:** `"flash"` (= **Gemini Helium**) für Routine-Fixes, Git-Batches, WSL-Kerntests, Kaufrepo-Uploads und einfache Prüfungen; `"pro"` (= **Gemini Neon**) für komplexe Kampflogik, 3D-Blender/Rigging, Kamera- & Grafik-Feinarbeit.
- **Shared-JSON-Zuständigkeit (nie parallel überschreiben):**
  - `gemini_conv_cmd.json` & Telegram-`outbox.json`: **nur die Leit-Sitzung** (`getUpdates` nie parallel pollen).
  - `wsl_job.json`: **immer max. 1× gleichzeitig** (ein WSL-Klon `~/bornim_test`).
  - `git_worktree_job.json`: **immer max. 1× gleichzeitig**.
  - `blender_job.json`, `godot_job.json`, `ffmpeg_job.json`: im Parallelbetrieb nicht anfassen — Binaries direkt in isolierten Stagings aufrufen.

## 2. Die 5 festen Ein-Befehl-Wrapper (ohne Argumente, keine Befehlsverkettung `;`)
Nie variable Inline-Befehle mit `BypassSandbox: true` absetzen — immer zuerst die zugehörige JSON schreiben und danach exakt den festen Befehl (mit `BypassSandbox: true`) aufrufen:
1. **Conversations (nur Leit-Sitzung):** `C:\Bornim\Werkzeuge\gemini_conv_cmd.json` (`{"action":"list"|"run"|"archive", ...}`) → `python C:\Bornim\Werkzeuge\gemini_start_conv.py` *(hängt automatisch den Pflicht-Lesesatz für `CLAUDE.md`, `GEMINI.md` & `docs/DESIGN-STIL.md` vor jeden Worker-Prompt)*
2. **WSL:** `C:\Bornim\Werkzeuge\wsl_job.json` (`{"action":"kerntest"|"script"|"uname", ...}`) → `python C:\Bornim\Werkzeuge\wsl_run.py` (Logs immer UTF-8 ohne BOM, nie PowerShell `Tee-Object`).
3. **Git-Worktrees (schreibend/Netzwerk):** `C:\Bornim\Werkzeuge\git_worktree_job.json` (`commit`, `push`, `fetch`, `merge_main`, `new_worktree`) → `python C:\Bornim\Werkzeuge\git_worktree_run.py` (erzwingt hart: Hauptrepo tabu, nur `claude/...`-Zweige, nie `main`, kein Force/Rebase).
4. **ADB (Galaxy A56):** `C:\Bornim\Werkzeuge\adb_job.json` (`devices`, `logcat`, `logcat_clear`, `screencap`, `pull`, lesendes `dumpsys`) → `python C:\Bornim\Werkzeuge\adb_run.py`
5. **Kaufrepo (nur mit ausdrücklichem Chefwort):** `C:\Bornim\Werkzeuge\gh_kauf_job.json` (`gh release view` / `upload` in `tramour-cmyk/bornim-kaufmodelle`) → `python C:\Bornim\Werkzeuge\gh_kauf_run.py`
6. **AUSTAUSCH-Eintrag (optional, sandboxed):** `python C:\Bornim\Werkzeuge\austausch_eintrag.py <eigene_json>` — setzt Berliner Windows-Zeit automatisch, prüft hart auf 3-Zeilen-Kopf + `Bild geprüft:` + `Nicht geprüft:` und hängt atomar vor `## 5.` an.

## 3. Ausfallsicherheit, Takt & Watchdog
- **Leit-Sitzung:** Führt selbst nie `git push`, WSL, Blender, Godot, ADB oder `gh` aus; 30-Min-Leit-Takt (`0,30 * * * *`) ohne `MaxIterations`-Limit.
- **Einmal-WSL-Worker:** Nach Bedarf frisch auf `"flash"` (Helium), max. 1× gleichzeitig, danach archivieren.
- **Watchdog:** Leit-Sitzung prüft in jedem Takt `updateTime` gegen `AUSTAUSCH.md`. Hängt ein Worker > 25 Min ohne Fertigmeldung, archiviert sie ihn und startet max. 1× Ersatz (beim zweiten Hänger Meldung an den Chef).
- **Keine hängenden Prozess-Abfragen:** In Workern kein `tasklist` und kein `Get-CimInstance` — Status über Logdateien (`EXIT_CODE=`) und `schedule` prüfen.

## 4. Godot-Popup- & Headless-Schutz
- Reine Prüf-/Messskripte immer mit `--headless` starten (kein Windows-`ALERT!`-Popup!).
- Bei `--script <datei.gd>` zwingend `extends SceneTree` verwenden (nie `extends Node`, sonst blockiert Windows mit einem `OK`-Dialog!).
- Vor GPU-Renderläufen ohne `--headless` das Skript kurz per `--headless --check-only` prüfen.
- Jedes eigene Godot-Skript muss bei Erfolg **und** Fehler sauber `quit()` aufrufen.

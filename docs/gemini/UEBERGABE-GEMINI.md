# Zentrale Übergabe für neue Gemini-Conversations

**Stand:** 22.12.2026, 10:58 (Berliner Zeit) · **Arbeitsbereich:** `c:\Bornim\androidapp_rpg_bornim` · **Kampf-Worktree (Abschnitt 3):** `C:\Bornim\parade_bau` (`claude/kontakt-ebene` @ `97d625ea82`) · **Austausch mit Claude:** `C:\Bornim\AUSTAUSCH.md` (außerhalb von Git)

Beim Start einer neuen Conversation bitte **zuerst diese Datei lesen**. Verbindliche Regeln stehen in `GEMINI.md` und `CLAUDE.md`.

---

## 1. Rolle & Arbeitsregeln
- **Rolle (`GEMINI.md`):** Unabhängiger Zweit-Prüfer – **nur prüfen, nichts im Spielrepo ohne ausdrücklichen Chef-Auftrag ändern, keine Commits/Pushes**. Strenge Belegpflicht (Dateipfad + Zeile oder Befehlsausgabe).
- **Sprache & Ablage:** Deutsch, Berliner Zeit (`TZ=Europe/Berlin`), generisches Maskulinum, kurz & sachlich (KISS). Alle Berichte unter `docs/gemini/`, isolierte Werkstatt-Proben unter `C:\Bornim\probe_kampf\` bzw. `C:\Bornim\probe_umhang\`.
- **Stil- & Qualitäts-Maßstab (Chef 21.12.):** `docs/DESIGN-STIL.md` (Signatur 1–3, Prüfpunkte A–D, 3-Varianten-Regel). **Verbindliches Quaternius-Niveau für alle Eigenbauten (keine 8-Bit-/Grundkörper-Klötze!):** Smooth-Shading + gezielte scharfe Kanten (`EdgeSplit`), ausgearbeitete Silhouetten & Details, echte 512×512 Bornim-UV-Textur im GLB, echte `tusche_licht.gdshader`-Kontur auf abgesetztem Grund **klar sichtbar**, alles matt (`specular = 0` außer Gold/Feuer/Magie). **Feste Griff-Konvention (kompatibel zu `faust_einhand.json` / `tragen.gd`):** Griffmitte im Ursprung `(0,0,0)` (`Grip_R`/`Grip_L`), Schaft/Klinge entlang `+Y` im GLB (`+Z` in Blender, `Tip`), Schneide/Vorn `+X`, Einhand-Griff-Halbmesser exakt **`r = 1,15 cm`** (`0,0115 m`); Hand-Proben immer mit `faust_einhand.json` (`faust_feste`/`faust_waffe`), nie pauschal `-90°`.
- **Zusammenarbeit:** Bei Rückfragen erst kurz antworten und auf Chef-Go warten. **Austausch mit Claude läuft ausschließlich über `C:\Bornim\AUSTAUSCH.md` (nie wieder Copy-Paste-Blöcke für Claude in den Chat!).** Nichts als abgenommen melden – das entscheidet der Chef.
- **Token-Spar-Rhythmus (Chef 21.12.):** Wecker nur bei aktiver Baustelle (**30 Min.**, max. 4–6 Durchläufe; nebenbei **60 Min.**; sonst aus). Chats kurz halten / rechtzeitig neu starten.

---

## 2. Aktueller Stand & Offenes (22.12.2026, 10:58)

### A. Nächster aktiver Chef-Auftrag (Kampfcode mit Sokrates — in neuer Conversation starten!)
- **Wo:** Worktree `C:\Bornim\parade_bau`, Zweig `claude/kontakt-ebene`, Stand `97d625ea82` (Kerntest 230/230). Details vollständig in `C:\Bornim\AUSTAUSCH.md` Abschnitt **2–5**.
- **Dateien für Gemini (keine parallele Bearbeitung durch Claude):** `godot/kampf/figur.gd`, `kampfort.gd`, `ausholen.gd`, `godot/regeln/ebene.gd`, `godot/daten/waffen_stopp.json`. (Vor Start: `git fetch` & `git status`; nach `main` nur mit Chef-Go + grünem Kerntest, Push nach `main` macht Claude.)
- **Die zwei zu lösenden Treffer-Probleme (Abschnitt 3, Ursache für alle Gegner/Hiebe lösen, keine Flicken):**
  1. **Problem 1 (Film 1, Telegram `5947`):** Held trifft Grak mit dem **Griff statt mit der Klinge** (`SS_SwordAttack2`, Saat 2/3/4, Halt bei `0,43 s` an Graks vorgestreckten Fingerkapseln `ring_02_r`/`index_01_r`/`pinky_01_l`).
  2. **Problem 2 (Film 2, Telegram `5948`):** Graks **Axt verdreht sich flach** beim Hieb aus dem Lauern (`KLASSE=ROGUE` vs. `GRAK`, Saat 2, `Ausholen`/`anim.seek(t0, true)`).
  - **Mitlesen beim Arbeiten:** Commit `97d625ea82` (`figur.gd` `hurt`-Ende) + Frage zu baugleichen Zeitgebern ~7221 / ~4060.
- **Werkzeuge für Abschnitt 3:**
  - Mess-Projektkopie: `C:\Users\ms\AppData\Local\Temp\claude\s\425978407426\scratchpad\bau\godot` (`tests\mess6*.gd`)
  - Filmskript: `C:\Users\ms\AppData\Local\Temp\claude\s\074431108606\scratchpad\film\vergleich2.gd`
  - Kerntest: `C:\Bornim\probe_kampf\g4\claude_skripte\kern.py C:/Bornim/parade_bau <Scratchpad> 12` → `KERN 230 Tests`
- **Parallel-Plan mit Sokrates (Abschnitt 4, abgestimmt 22.12., 10:56):**
  - Claude startet parallel (nach Chef-Go) **Sitzung 1** (3D-Treffertest 9, nur `godot/tests/`), **Sitzung 2** (fehlende Tiergegner lokal aus `C:\Bornim\Kaufmodelle\`), **Sitzung 5** (alte Zweige sichten).
  - **Sitzung 3 (Kamera 8)** darf **nicht** parallel zu Abschnitt 3 laufen (Konflikt in `kampfort.gd`).
  - **Angebot Gemini für danach:** Sitzung 4 (`P1_Blocked`-Parade in Blender) + Blender-Export-Teil von Sitzung 2.

### B. Abgeschlossene Werkstatt-Pakete (22.12., außerhalb Git, auf Telegram vorgelegt)
- **Muss-Punkte (9), (7b)–(7d), (8):** Vorlagen in `docs/gemini/VORLAGEN-MUSS-PUNKTE.md` (auf `main`), Chef-Entscheidungen offen.
- **Alle 13 Dorf-NPCs** (katalogtreu nach `docs/LISTE-FIGUREN.md`, `C:\Bornim\probe_umhang\npc_hybrid\`):
  - 5 Herren v3 (`build_dorf_5_v3.py`), Osric & Pim (`build_osric_pim.py`, sauberer Handgelenk-Ebenenschnitt ohne durchscheinende Haut), 6 Dorfdamen v3 (`build_dorf_6_damen.py`, passende Oberteil-/Ärmelpaare, bloße Hände, weiter Geh-Rock ohne Durchstich → `dorf_6_damen_v3.mp4`, Telegram **`5951`**).
- **Alltags-/Ruhe-Animationen v5** (`C:\Bornim\probe_umhang\ruhe_anims\bornim_alltag_anims_v5.glb`, `build_alltag_anims_v5.py`, alle 7 Clips `0,00 mm` Foot-Lock, echte UAL1 `+X`-Finger, ruhige Atmung):
  - `Stand_Lebendig_Atmung`, `Stand_Haende_Ruecken` (Osric vorn + Rückansicht), `Stand_Damen_Ruhig` (Lyra geschlossene Hände), `Stand_Haende_Huefte` (Rowena), `Geste_Winken` (Pim ohne Schulterkerbe), `Geste_Herwinken` (Thessa nach vorn), `Aktion_Trinken_Ruhig` (Borin aufrechter Krug am Mund) → `bornim_anims_v5_pruefung.mp4`, Telegram **`5950`**.
- **8 Helden-Charaktererstellungs-Presets v2** (`C:\Bornim\probe_umhang\held_presets\build_held_individualisierung.py`): 4 Männer + 4 Frauen, individuelle Gesichter/Frisuren/Bärte/Narben/Sommersprossen, sauberer Handgelenk-Schnitt, ruhige v5-Atmung → `held_individualisierung_v2.mp4`, Telegram **`5952`**.
- **35 Eigenbau-Gegenstände (Päckchen 1–8)** auf Quaternius-Referenzniveau (`5914`–`5927`), inkl. `waffen_armbrust.glb` (v1 in `docs/gemini/waffen/modelle/`, v2 mit Atlas in `probe_umhang\paeckchen\waffen4\`).

### C. Geparkt / Zur Sichtung beim Chef (älterer Bestand)
- **Magier-Robe KISS v5 (Baustein A):** abgenommen (`5907`); **Baustein B** (`5908`), **Osric Tempel-Robe** (`5909`), **W2 Wizard-Dodge** (`5903`) beim Chef; 2 offene Roben-Durchdringungen (Abschnitt 6 in `AUSTAUSCH.md`) erst nach Urteil.
- **Laden-/Katalog-Varianz ab Kapitel 2** & **Frau/Völker-Anpassung Roben**: geparkt bis nach „Kampf fertig“.

---

## 3. Lokale Umgebung & Einzeiler-Starter (Windows 11)
- **Werkzeuge:** Godot 4.7.2 (`C:\Bornim\Werkzeuge\Godot\Godot_v4.7.2-stable_win64_console.exe`), Blender 5.2.3 (`C:\Bornim\Werkzeuge\blender-5.2.3-windows-x64`), FFmpeg (`ffmpeg.exe`), WSL (`Ubuntu`).
- **Kaufmodelle:** Roh-Archive liegen lokal unter `C:\Bornim\Kaufmodelle` (nie ins Spielrepo legen!).
- **Feste Einzeiler-Starter (`C:\Bornim\Werkzeuge\`):**
  - Telegram: `outbox.json` → `python C:\Bornim\Werkzeuge\telegram_send_outbox.py` *(Credentials nur in Windows-Benutzervariablen; `getUpdates` nie parallel abfragen)*
  - Blender: `blender_job.json` (`{"script", "env", "args"}`) → `python C:\Bornim\Werkzeuge\blender_run.py`
  - Godot: `godot_job.json` (`{"project", "scene", "args"}`) → `python C:\Bornim\Werkzeuge\godot_run.py`
  - FFmpeg: `ffmpeg_job.json` (`{"args"}`) → `python C:\Bornim\Werkzeuge\ffmpeg_run.py`
- **Hinweis Spielrepo:** `GEMINI.md` und `docs/gemini/` sind nicht in `.gitignore` (`untracked`). Lokale Godot-Spieltests brauchen `godot/daten/*.json` aus `tools/godot/bau_am_rechner.py`.

---

## 4. Modellwahl (Google AI Pro)
- Alltag / Orga: **Gemini Helium Medium** · Standard Code-/Regelprüfung: **Gemini Neon Medium** · Verzwickte Bugs: **Orchestrator** / **Gemini Carbon Medium**.

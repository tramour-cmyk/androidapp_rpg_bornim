# Zentrale Übergabe für neue Gemini-Conversations

**Stand:** 20.12.2026, 15:39 (Berliner Zeit) · **Arbeitsbereich:** `c:\Bornim\androidapp_rpg_bornim`

Beim Start einer neuen Conversation bitte **zuerst diese Datei lesen**, damit der aktuelle Stand ohne alten Chat-Verlauf sofort da ist. Verbindliche Regeln stehen in `GEMINI.md` und `CLAUDE.md`.

---

## 1. Rolle & Ablage
- **Rolle (`GEMINI.md`):** Unabhängiger Zweit-Prüfer für *Chroniken von Bornim* – **nur prüfen, nichts ohne ausdrücklichen Auftrag ändern, keine Commits/Pushes**. Strenge Belegpflicht (Dateipfad + Zeile oder Befehlsausgabe).
- **Sprache & Stil:** Deutsch, Berliner Zeit (`TZ=Europe/Berlin`), generisches Maskulinum, kurz und sachlich (KISS).
- **Standard-Ablageort (`GEMINI.md:11`):** Alle Berichte, Audits und Übergabedateien liegen unter **`docs/gemini/`** (`GEMINI.md` selbst bleibt im Repo-Root).

## 2. Vorhandene Dateien in `docs/gemini/`
- `AUDIT-GEMINI.md` – Widersprüche (`PROJEKTPLAN.md` vs. `CLAUDE.md`), Tabu-Check, `project.godot`-Diff, Zahlen im Code.
- `Regelprüfung.md` – Komprimierte Regel- und Spielersicht-Prüfung des Kampf- und Kerbensystems (für Flo).
- `AUSTAUSCH-CLAUDE-GEMINI.md` – Schlanke, gemeinsame Austausch-Datei zwischen Claude und Gemini (Checkliste + Rückmeldungen, ehem. `UEBERGABE-CLAUDE.md`).
- `UMHANG-UND-AUSRUESTUNG.md` – Rücken-Cape-Prototyp (`C:\Bornim\probe_umhang`): Völker-Vergleich (Zwerg/Frau/Ork), **5 Schnitt-Varianten** (`wache`, `reise`, `soeldner`, `dieb`, `asche`) × **6 matte Wolltexturen**, Bornim-Tusche-Shader, finaler Härtetest (`cape_haertetest.mp4`). `cape_varianten_neu.mp4` durch Chef abgenommen (20.12., 11:05). Set-Details (Brustfibel, schräge Lederriemen, Brustband, Gürteltasche rechts, Trinkschlauch links mit Korken) als `build_cape_gear.py` → `cape_ausruestung.mp4` (Mensch, 8 s) und **`build_race_gear.py` → `cape_voelker_ausruestung.mp4`** (Zwerg/Frau/Ork, 9 s, kollisionsfrei).
- `RD-PAECKCHEN-UEBERSICHT.md` – Sortierte Übersicht der neuen R&D-Päckchen unter `C:\Bornim\probe_umhang\paeckchen\`: Päckchen 1 Kopfbedeckungen (`helm_eisenhut`, `helm_nasal`, `kopf_gugel` + `kopf_showcase_signatur.mp4`), Päckchen 2 Handteile/Licht (`waffen_streitkolben`, `waffen_stab`, `waffen_laterne` + `waffen_showcase_signatur.mp4`).
- **Erledigt (Chef-Go 20.12., 14:30):** In `C:\Bornim\probe_umhang\build_rd_ausruestung.py` (Z. 480–505) ist `Gear_Dolchscheide` nach **Option 1** umgesetzt: höher (`dg_z = z_belt - 0.008`, `dg_x = 0.055`, Tiefe via `clothed_front_coord`), kürzer (`0.21` statt `0.27`), fast waagerecht (`dg_rot = (-6°·front_sign, 74°, -10°·front_sign)`) + volle `Euler`-Matrix für Parierstange/Griff. `rd_spaeher.glb` und `rd_pilger.glb` (komplett + `eigen_rd/`) sowie `rd_ausruestung_signatur.mp4` (216 Bilder, 9 s, ~3,05 MB) neu erzeugt; Stichprobe (`frame_0012/0084/0108.png`) ohne Bein-Durchstich.
- **Vorab-Fallen-Check für `claude/hiebe-1h` fertig (20.12., 15:02):** **`docs/gemini/CLAUDE-HINWEIS-SCHILD-TRENNUNG.md`** (3 Fallen inkl. Fix zu `ebene.gd:688` `maxf(l, ...)`, `figur.gd:4675` `SS_` vs. `P1_` & altes `"Hieb"`).
- **Alle 16 Waffen/Turmschild-GLBs mit Markern & Repo-Backup (20.12., 15:28):** Päckchen 2 (`waffen/`), 4 (`waffen2/`), 5 (`waffen3/`), 6 (`waffen4/`) – alle 16 Eigenbau-GLBs haben jetzt **`Grip_R`**, **`Grip_L`** (wo 2H/Schild) & **`Tip`**, `images=0`, und liegen sauber gesichert in **`docs/gemini/waffen/`** (~476 KB gesamt, ohne Kaufware). Waffen/Schilde skalieren im Spiel automatisch über `model.scale` (`figur.gd:176, 1006, 1138`).
- **Päckchen 7 fertig (20.12., 15:34):** `C:\Bornim\probe_umhang\paeckchen\schuhe_handschuhe\` – `stiefel_leder.glb`, `stiefel_eisen.glb`, `handschuh_leder.glb`, `handschuh_panzer.glb` (100 % Eigenbau, 0 Bilder, `Fit_L`/`Fit_R`-Marker, `tusche_licht.gdshader`, Telegram `5897`). Protokolliert in `RD-PAECKCHEN-UEBERSICHT.md`.
- **Kampf-Audit fertig & verifiziert (20.12., 16:32):** **`docs/gemini/KAMPF-AUDIT-ERGEBNIS.md`** – Arenakampf-Inventur gegen `origin/main` (`3d484c40aa`) & `docs/DESIGN-STIL.md` (Spielersicht, Animationen/3-Varianten, VFX/Klang, Treffen/Blocken/Kollision, Top 5 Hebel inkl. verifizierter Fixes u. a. zu `figur.gd:6782`, `kampf_ui.gd:2786`, `figur.gd:2141`). Abschnitt **0a** in `AUSTAUSCH-CLAUDE-GEMINI.md` am Stand `0b7ad01c81` vollständig beantwortet (20.12., 16:40).
- **Geparkt für später (Chef-Wunsch 20.12., 16:40):** **`docs/gemini/ZAUBERER-KONZEPT.md`** – Klassischer Magiekundiger: ordentliche, geschlossene Magier-Robe (kein Flickenteppich, `B4`-konform), `ANIMSET WIZARD`-Animationen statt Eigenbau `"Ausholen"` (`figur.gd:4113`) und Arena-Spielgefühl. Wartet auf Chef-Go nach W1–W4.
- **Aufgeräumt & geprüft (20.12., 14:57):** `AUSTAUSCH-CLAUDE-GEMINI.md` eingedampft (ohne Extra-Archivdatei). Diff-Prüfung `1044cbb982..6472e5b68f` (`claude/parade-abprall`) erledigt: keine Blocker, 2 kleine Hinweise inkl. Fix in `AUSTAUSCH-CLAUDE-GEMINI.md` Abschnitt 1. Skript-Abgleich `docs/gemini/umhang/skripte/` ↔ `C:\Bornim\probe_umhang\`: alle 9 `.py` per Hash identisch. **Gemini hat aktuell 0 offene Punkte.**
- **Merksatz für Gemini:** `docs/DESIGN-STIL.md` ist elementar (Signatur 1–3, A–D, 3-Varianten-Regel). R&D-Showcase (`C:\Bornim\probe_umhang\rd_ausruestung_bornim.mp4`, 20.12., 14:52, 1,94 MB) nutzt jetzt den echten **`tusche_licht.gdshader`** aus dem Spiel, ohne Pixel-Rauschen (`grain_strength = 0`) und ohne Überstrahl-Faktoren (`* 3.8` raus), alles matt (`specular = 0`). Leder auf der Schattenseite noch etwas dunkel (ggf. `* 1.35` → `* 2.0`), Dummy-Kopf in `rd_showcase.gd` greift nicht (Bone-Name prüfen).
- **Arbeitsregel-Erinnerung:** Bei Fragen (*„weißt du, was ich meine?“*) erst kurz antworten und auf ausdrückliches Go warten – nichts voreilig losbauen. Bei langen Chats aktiv `/compact` oder neuen Chat vorschlagen.
- `AUSRUESTUNG-KATALOG-VORSCHLAG.md` – Katalog-Übergabe für den 6-Punkte-R&D-Block (`C:\Bornim\probe_umhang\build_rd_ausruestung.py`, `eigen_rd/rd_*.glb`, `set_farben.json`, `rd_ausruestung_showcase.mp4` 9 s): `leather_cap`, 2 Schulterstücke, Pfeilköcher, Reise-Rucksack, Dolchscheide + 4-Set-Farb-Presets.
- `AUDIT-PARADE-MAIN.md` – Unabhängige Prüfung von `9a3f9d96eb..1044cbb982` (Helden-Parade auf `main`): sauber und tragfähig, keine Blocker, 3 kleine Hinweise inkl. Fix.
- `AUSRUESTUNG-UND-SETS.md` – 4 konkrete Bornim-Sets auf Basis von `LISTE-GEGENSTAENDE.md` & `LISTE-FIGUREN.md` + schlankes JSON-Schema (`sets`, `set`, `cape_schnitt`, `cape_textur`).
- `PARADE-PRUEFUNG.md` – Plan-Prüfung zu `P1_Blocked` (inkl. „Offene Entscheidungen für den Chef“).
- `PARADE-ERGEBNIS.md` – Prüfung von Commit `4c46e08cbe` (`claude/helden-parade-p1`): Urteil **nur mit Nachbesserung gegen kleine Gegner abnehmen** (Chef-Befund: Goblin/Kobold sticht unten drunter durch; `af.niedrig()` greift dort laut `figur.gd:6462-6463` nicht, weil Zweibeiner). Claude baut daher tiefe Fassung aus `P1_Blocked` nach Größenmaß.
- `KOLLISION-UND-TREFFERSTOPP.md` – 3-Stufen-Konzept für Hitstop & Rückwärts-Abprall auf Angreifer-Seite (verträglich mit 2D-Regeln, Kurz-Signatur & `_held_schlag()`-Tween).
- `CODE-FUNDE-PARADE-UND-KOLLISION.md` – 5 konkrete Code-Funde inkl. Fixes (`_hieb_plan_merk()` ohne `hindernis`, `godot.yml:360`, `film_parade_10.gd`, `figur.gd:6663`, `kaufratte.py:34-35` Cache-Warnung). **Neue Arbeitsregel:** Code-Funde künftig immer **mit konkretem Fix-Vorschlag**.
- `TIPPS-BAUWEG.md` – 3-Stufen-Bauweg (kleinster Beweis → nackter Testraum → volles Kino) + Blender-`Ende 0`- & Cache-Hinweis.
- `UEBERGABE-GEMINI.md` – Diese zentrale Status- und Kontextdatei.

## 3. Wichtige Erkenntnisse zum Spielstand
- **Projektplan (`docs/PROJEKTPLAN.md`, 361 Zeilen):** Schwerpunkt **2.3** („Kampf auf der Ebene fertig“): (5), (5a), (6), (7) abgehakt; offen sind **(8) Kamera 1402**, **(9) Treffer am Körper**, **(10) Alle Ausgänge sichtbar**, Build-331-/Volllauf-Punkte (4 Klosterschüler-Tests, `stiel_2024`, `331.18`). Danach „Bild rechnet nichts mehr selbst“, dann `2.3a`, `2.3b` (`7b`/`7c`), `2.3c`, `(7d)`.
- **Muss-Punkt (10) – `P1_Blocked`:** Fehlt laut `PROJEKTPLAN.md:71`, weil `tools/blender348/v3/held_kampf.py:250-253` beim FBX-Import (`Humanoid@Blocked1hMelee.fbx` via `zauber385.py`) mit `KeyError armature_setup` abbricht. Lösung existiert bereits in `tools/blender348/kaufskelett.py:485-487` via `biped_flicken()` (`tools/blender348/kaufratte.py:144`).

## 4. Lokale Umgebung (Windows 11)
- **Installierte Werkzeuge:**
  - Godot 4.7.2: `C:\Bornim\Werkzeuge\Godot\Godot_v4.7.2-stable_win64_console.exe`
  - Blender 5.2.3: `C:\Bornim\Werkzeuge\blender-5.2.3-windows-x64`
  - FFmpeg: lokal vorhanden (`ffmpeg.exe`)
  - Editor für `.md`: Notepad++ Installer geladen (lokal im Downloads-Ordner).
- **WSL:** **Installiert** (`Ubuntu`; Basis-Pakete in Ubuntu ggf. noch installieren).
- **Kaufmodelle:** Roh-Archive (`.zip`/`.rar`, **kein** fertiger Modell-Cache aus `bornim-kaufmodelle`) liegen jetzt lokal kopiert unter `C:\Bornim\Kaufmodelle` (46 Dateien, direkt lesbar; Backup extern auf lokalem Drive). In WSL erreichbar unter `/mnt/c/Bornim/Kaufmodelle`. Nie ins Spielrepo legen!
- **Warum lokale Godot-Tests ohne Vorbereitung scheitern:** `res://daten/gegenstaende.json` und `res://daten/werte.json` fehlen im Arbeitsbaum und werden erst von `tools/godot/bau_am_rechner.py "Karten und Texte" "Klang"` erzeugt (`tools/godot/logik.py:49-51`). Zudem sind `logik.py` (`Z. 15, 75–80`) und `bau_am_rechner.py` (`Z. 46, 65–76`) für Linux geschrieben; `godot/daten/*.json` steht nicht in `.gitignore`.
- **Git-Status-Hinweis:** `GEMINI.md` und `docs/gemini/` stehen aktuell nicht in `.gitignore` (tauchen also als `untracked` in `git status` auf).
- **Feste Einzeiler-Starter (`C:\Bornim\Werkzeuge\`, einmal „Immer erlauben“ → nie wieder Klicken):**
  - Telegram: `outbox.json` → `python C:\Bornim\Werkzeuge\telegram_send_outbox.py`
  - Blender: `blender_job.json` (`{"script", "env", "args"}`) → `python C:\Bornim\Werkzeuge\blender_run.py`
  - Godot: `godot_job.json` (`{"project", "scene", "args"}`) → `python C:\Bornim\Werkzeuge\godot_run.py`
  - FFmpeg: `ffmpeg_job.json` (`{"args"}`) → `python C:\Bornim\Werkzeuge\ffmpeg_run.py`
  - *(Credentials nur in Windows-Benutzervariablen `TELEGRAM_BOT_TOKEN`, `TELEGRAM_CHAT_ID`; nie ins Repo/Chat. `getUpdates` nicht parallel abfragen.)*

## 5. Modellwahl im Antigravity-Alltag (Google AI Pro)
- Alltag / Orga / Kleinkram: **Gemini Helium Medium** (schnell, sparsam).
- Standard für Code- & Regelprüfungen: **Gemini Neon Medium**.
- Große Suchen / verzwickte Bugs: **Orchestrator** oder gezielt **Gemini Carbon Medium**.
- Kontingent prüfen über **`View Usage >`** im Modell-Menü; bei langen Chats `/compact` oder neuen Chat starten.

# Zentrale Übergabe für neue Gemini-Conversations

**Stand:** 22.12.2026, 13:45 (Berliner Zeit) · **Arbeitsbereich:** `c:\Bornim\androidapp_rpg_bornim` · **Kampf-Worktree (Abschnitt 3):** `C:\Bornim\parade_bau` (`claude/kontakt-ebene` @ `1531729b1b`) · **Austausch mit Claude:** `C:\Bornim\AUSTAUSCH.md` (außerhalb von Git)

Beim Start einer neuen Conversation bitte **zuerst diese Datei lesen**. Verbindliche Regeln stehen in `GEMINI.md` und `CLAUDE.md`.

---

## 1. Rolle & Arbeitsregeln
- **Rolle (`GEMINI.md`):** Unabhängiger Zweit-Prüfer – **nur prüfen, nichts im Spielrepo ohne ausdrücklichen Chef-Auftrag ändern, keine Commits/Pushes**. Strenge Belegpflicht (Dateipfad + Zeile oder Befehlsausgabe).
- **Sprache & Ablage:** Deutsch, Berliner Zeit (`TZ=Europe/Berlin`), generisches Maskulinum, kurz & sachlich (KISS). Alle Berichte unter `docs/gemini/`, isolierte Werkstatt-Proben unter `C:\Bornim\probe_kampf\` bzw. `C:\Bornim\probe_umhang\`.
- **Stil- & Qualitäts-Maßstab (Chef 21.12.):** `docs/DESIGN-STIL.md` (Signatur 1–3, Prüfpunkte A–D, 3-Varianten-Regel). **Verbindliches Quaternius-Niveau für alle Eigenbauten (keine 8-Bit-/Grundkörper-Klötze!):** Smooth-Shading + gezielte scharfe Kanten (`EdgeSplit`), ausgearbeitete Silhouetten & Details, echte 512×512 Bornim-UV-Textur im GLB, echte `tusche_licht.gdshader`-Kontur auf abgesetztem Grund **klar sichtbar**, alles matt (`specular = 0` außer Gold/Feuer/Magie). **Feste Griff-Konvention (kompatibel zu `faust_einhand.json` / `tragen.gd`):** Griffmitte im Ursprung `(0,0,0)` (`Grip_R`/`Grip_L`), Schaft/Klinge entlang `+Y` im GLB (`+Z` in Blender, `Tip`), Schneide/Vorn `+X`, Einhand-Griff-Halbmesser exakt **`r = 1,15 cm`** (`0,0115 m`); Hand-Proben immer mit `faust_einhand.json` (`faust_feste`/`faust_waffe`), nie pauschal `-90°`.
- **Zusammenarbeit:** Bei Rückfragen erst kurz antworten und auf Chef-Go warten. **Austausch mit Claude läuft ausschließlich über `C:\Bornim\AUSTAUSCH.md` (nie wieder Copy-Paste-Blöcke für Claude in den Chat!).** Nichts als abgenommen melden – das entscheidet der Chef.
- **Token-Spar-Rhythmus (Chef 21.12.):** Wecker nur bei aktiver Baustelle (**30 Min.**, max. 4–6 Durchläufe; nebenbei **60 Min.**; sonst aus). Chats kurz halten / rechtzeitig neu starten.

---

## 2. Aktueller Stand & Offenes (22.12.2026, 13:45)

### A. Laufender Kampf-Auftrag: Abschnitt 3 (Gemini-Kampf in `C:\Bornim\parade_bau`)
- **Wo & Stand:** Worktree `C:\Bornim\parade_bau`, Zweig `claude/kontakt-ebene`, Commit **`1531729b1b`** (gepusht auf `origin/claude/kontakt-ebene`, **nicht** `main`, `KERN 230/230`, Filme Telegram `5953`/`5954`). Geändert: `godot/kampf/figur.gd`, `godot/regeln/ebene.gd`, `godot/regeln/waffen_stopp.json`.
- **Rückmeldung Sokrates (Ende Abschnitt 3 in `AUSTAUSCH.md`):** Unabhängiger Treffertest senkt Verstöße (`352 → ~270/467`), meldet aber Regressionen (Axt-Blattfläche, Luft/Tiefe, Finger). **Kernbitte Claude:** Zuerst die 9 cm Abweichung zwischen Rechnung und Bild lösen; neuer Film erst nach grünem Treffertest.
- **`P1_Blocked` erledigt:** Bereits auf `main` (`4c46e08cbe`, Chef 19.12.); offen ist nur `P2_Blocked` (`AUSTAUSCH.md:22`).

### B. A56-Qualitätsbudget, Benchmark-Paket & Armbrust 7b (Gemini-Werkstatt, 22.12.)
- **Dreiteilung & Parallelbetrieb (`GEMINI.md`, `AUSTAUSCH.md` Abschnitt 5):** **Gemini-Kampf** (`parade_bau`) · **Gemini-Werkstatt** (`probe_umhang\`) · **Claude** (Repo/Tests/CI/Einbau). Bei Parallelbetrieb keine geteilten `*_job.json` nutzen und **keine** Subagenten (`invoke_subagent`) unter einem aktiven Chat starten (blockiert UI mit `Waiting on subagent`), sondern eigenständige Conversations nutzen.
- **A56-Benchmark-Paket (`C:\Bornim\probe_umhang\benchmark\`, `LIESMICH.md`):** Komplett an Claude (Sitzung „Berlin“) übergeben: `stufe2\` (1 Netz, `512²`, `greatsword` 969 Tris / `battleaxe` 946 Tris / `tower_shield` 1.312 Tris auf `+Z` gedreht) vs. `stufe3\` (v2-Rohstand), `npc_handy\` (51,6 MB, `512²`), `npc_1024\` (124,6 MB, `1024²`, 114/129 eindeutige MD5s), `anim\bornim_alltag_anims_v5.glb`. **Sperre:** Ordner `benchmark\` bis Abschluss der A56-Messung (`C:\Bornim\ergebnisse\benchmark-a56\bericht.md`) **nicht** überschreiben!
- **Figuren-Texturgröße (`1024×1024`):** Close-up-Vergleich `vergleich_tex_512_1024_4096.png` zeigt `512²` im Close-up zu verwaschen → **`1024²`** als Zielgröße bestätigt (von Claude dank `godot/skripte/bildteiler.gd` akzeptiert; im Spiel-Bauweg geteilte Basis-PNGs + Materialfarbe statt eingebrannter Tints nutzen).
- **Armbrust 7b (`C:\Bornim\probe_umhang\armbrust_anim\`):** `light_crossbow.glb` spielfertig (**712 Tris, 1 Netz**, `512²`, 211 KB, `Grip_R = (0,0,0)`, Schaft `+Y`, `r = 1,15 cm`, matt). *Offen:* `armbrust_anims.glb` nach eigener Sichtprüfung (`armbrust_kontaktbogen.png`) noch nachbessern (Arme angewinkelt an Schulter, linke Hand vor Sehne).
- **Nächster Werkstatt-Schritt (nach A56-Budget-Entscheid):** Übrige Waffen/Fokusse aus Rang A (`C:\Bornim\ergebnisse\gegenstaende\fehlend.csv`) exakt auf das gemessene Budget exportieren (1 Netz, Spiel-Achsen).

### C. Abgeschlossene Werkstatt-Pakete (22.12., außerhalb Git — NPC-/Animations-Experiment beendet)
- **Muss-Punkte (9), (7b)–(7d), (8):** Vorlagen in `docs/gemini/VORLAGEN-MUSS-PUNKTE.md` (auf `main`), Chef-Entscheidungen offen.
- **Alle 13 Dorf-NPCs** (`C:\Bornim\probe_umhang\npc_hybrid\`):
  - 5 Herren v3 (`build_dorf_5_v3.py`, abgenommen; Jorin-Schulterklappe bündig in `dorf_osric_pim_v3.mp4`), Osric & Pim (`build_osric_pim.py`, saubere Ärmel ohne Stulpen-Fetzen), 6 Dorfdamen v6 (`build_dorf_6_damen.py`, exaktes Bone-Space-Retarget behebt 5,7-cm-Versatz `All_Female.blend` ↔ `Female_Peasant.gltf`, keine Schulter-Löcher, Morwen-Kapuze zu, `Walk_Formal_Loop` → `dorf_6_damen_v6.mp4`).
- **Alltags-/Ruhe-Animationen v8** (`C:\Bornim\probe_umhang\ruhe_anims\bornim_alltag_anims_v8.glb`, `bornim_anims_v8_pruefung.mp4`): `Geste_Herwinken` gestrichen; Atmung beruhigt (~30 %); `Aktion_Trinken_Ruhig` (Borin) anatomisch neu mit Krug-Henkel in der Faust & Öffnung mittig/gerade am Mund; `Geste_Winken` (Pim) & `Stand_Haende_Ruecken` (Osric) abgenommen; alle Stand-Clips `0,00 mm` Foot-Lock.
- **8 Helden-Charaktererstellungs-Presets v4** (`C:\Bornim\probe_umhang\held_presets\held_individualisierung_v4.mp4`): 4 Männer + 4 Frauen, individuelle Gesichter, alle 8 Handgelenke dank Bone-Space-Retarget lückenlos geschlossen.
- **35 Eigenbau-Gegenstände (Päckchen 1–8)** auf Quaternius-Referenzniveau (`5914`–`5927`).

### D. Geparkt / Zur Sichtung beim Chef (älterer Bestand)
- **Magier-Robe KISS v5 (Baustein A):** abgenommen (`5907`); **Baustein B** (`5908`), **Osric Tempel-Robe** (`5909`), **W2 Wizard-Dodge** (`5903`) beim Chef; 2 offene Roben-Durchdringungen (Abschnitt 6 in `AUSTAUSCH.md`) erst nach Urteil.
- **Dungeons / Neubauten (`fehlend.csv` ab Rang B1) & Laden-/Katalog-Varianz ab Kapitel 2:** Geparkt bis Chef-Entscheid zu `C:\Bornim\ergebnisse\dungeons\entwurf.md` bzw. nach „Kampf fertig“.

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

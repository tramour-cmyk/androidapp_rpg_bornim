# Zentrale Übergabe für neue Gemini-Conversations

**Stand:** 23.12.2026, 10:23 (Berliner Zeit) · **Arbeitsbereich:** `c:\Bornim\androidapp_rpg_bornim` · **Kampf-Worktree (Abschnitt 3):** `C:\Bornim\parade_bau` (`claude/kontakt-ebene` @ `95787fb881`) · **Austausch mit Claude:** `C:\Bornim\AUSTAUSCH.md` (außerhalb von Git) · **Festes Start-/Status-/Archiv-Skript für Werkstätten:** `C:\Bornim\Werkzeuge\gemini_start_conv.py` (`--list` / `--run` / `--archive`)

Beim Start einer neuen Conversation bitte **zuerst diese Datei lesen**. Verbindliche Regeln stehen in `GEMINI.md` und `CLAUDE.md`.

---

## 1. Rolle & Arbeitsregeln
- **Rolle (`GEMINI.md`):** Unabhängiger Zweit-Prüfer – **nur prüfen, nichts im Spielrepo ohne ausdrücklichen Chef-Auftrag ändern, keine Commits/Pushes**. Strenge Belegpflicht (Dateipfad + Zeile oder Befehlsausgabe).
- **Sprache & Ablage:** Deutsch, Berliner Zeit (`TZ=Europe/Berlin`), generisches Maskulinum, kurz & sachlich (KISS). Alle Berichte unter `docs/gemini/`, isolierte Werkstatt-Proben unter `C:\Bornim\probe_kampf\` bzw. `C:\Bornim\probe_umhang\`.
- **Stil- & Qualitäts-Maßstab (Chef 21.12.):** `docs/DESIGN-STIL.md` (Signatur 1–3, Prüfpunkte A–D, 3-Varianten-Regel). **Verbindliches Quaternius-Niveau für alle Eigenbauten (keine 8-Bit-/Grundkörper-Klötze!):** Smooth-Shading + gezielte scharfe Kanten (`EdgeSplit`), ausgearbeitete Silhouetten & Details, echte 512×512 Bornim-UV-Textur im GLB, echte `tusche_licht.gdshader`-Kontur auf abgesetztem Grund **klar sichtbar**, alles matt (`specular = 0` außer Gold/Feuer/Magie). **Feste Griff-Konvention (kompatibel zu `faust_einhand.json` / `tragen.gd`):** Griffmitte im Ursprung `(0,0,0)` (`Grip_R`/`Grip_L`), Schaft/Klinge entlang `+Y` im GLB (`+Z` in Blender, `Tip`), Schneide/Vorn `+X`, Einhand-Griff-Halbmesser exakt **`r = 1,15 cm`** (`0,0115 m`); Hand-Proben immer mit `faust_einhand.json` (`faust_feste`/`faust_waffe`), nie pauschal `-90°`.
- **Zusammenarbeit:** Bei Rückfragen erst kurz antworten und auf Chef-Go warten. **Austausch mit Claude läuft ausschließlich über `C:\Bornim\AUSTAUSCH.md` (nie wieder Copy-Paste-Blöcke für Claude in den Chat!).** Nichts als abgenommen melden – das entscheidet der Chef.
- **Token-Spar-Rhythmus (Chef 21.12.):** Wecker nur bei aktiver Baustelle (**30 Min.**, max. 4–6 Durchläufe; nebenbei **60 Min.**; sonst aus). Chats kurz halten / rechtzeitig neu starten.

---

## 2. Aktueller Stand & Offenes (22.12.2026, 21:00)

### A. Kampf-Auftrag: Abschnitt 3 (Gemini-Kampf in `C:\Bornim\parade_bau`)
- **Stand (23.12., 10:23 – Zweig eingefroren bis Chef-Entscheid zu `main`):** Zweig `claude/kontakt-ebene` @ **`95787fb881`** (aufgebaut auf `992dc4aeed`).
  - **Schichten-Cache behoben (`992dc4aeed`) & von Tübingen unabhängig bestätigt (`AUSTAUSCH.md:108-112`, `bericht.md` Abschn. 14):** **0 Abweichungen** über alle 17 Kämpfe (`186.323` Treffer bei G, `181.574` Ergebnisse + `6.415` Haltungen bei Tübingen, `< 1 µm`, 17/17 Kämpfe identisch). Rechenlast `1,27 → 1,1079` Zusatzläufe/Bild (am Rechner `412 → 419 µs`), Treffertest `33–35` (Tübingen) / `37/31` (G), Kerntest `230/230` (eigener Windows-Aufrufer).
  - **Kerntest-Schutz ergänzt (`95787fb881`, noch nicht von Tübingen gegengelaufen):** `schichten_cache_vergleich.gd` (`BILDER=1200` per Env, `SkeletonModifier3D`-Whitelist) in `logik.txt:237` + 1 sperrende Zeile in `godot.yml:826`; lokal grün (`16,7 s`), beide Gegenproben rot.
  - **Klärung B & Frage 8 erledigt (`AUSTAUSCH.md:60-73`):** Zweige 3 & 5 als Vorlagen aufheben, 7 & 10 überholt; `_picture` in `kampfort.gd` zieht Claude nach `main`-Merge nach.
  - **Kleine Nacharbeiten für nach dem `main`-Entscheid vorgemerkt (`AUSTAUSCH.md` 23.12., 10:23):** Schwellen `0.001`/`0.02` aus `figur.gd:5745,5748` auslagern; Summenzeile in `tools/sim444/schichten_cache_vergleich.py:84-93` auch bei roten Läufen füllen; ggf. `_stopp_suche` Schritt 0→1 im Einblenden prüfen; danach Reste 3–6, `zweihand()` (`grak_gestalt.py`), `KopfDreher`-Schalter (`leute.gd`).

### B. A56-Budget, Qualität-zuerst-Regel & abgenommene Werkstatt-Pakete (22.12., 14:00–19:54)
- **Festes A56-Budget (Chef-Go, im Projektplan):** Waffen/Handteile = **Stufe 2** (1 Netz, `512×512`, ca. 500–1.350 Tris, Spiel-Achsen); Dorf-NPCs = **`512²`** (Held/Nahansicht **`1024²`**); **ASTC 4×4** („Bilder gepackt in den Grafikspeicher“) ist fester Auftrag bei Claude nach Kampfstand (Vorabprobe `C:\Bornim\probe_umhang\astc_probe\` bestanden: **41 MB → 10,25 MB**, 0 sichtbarer Verlust; `T_Eye_*`/`<=256²` & Relief bleiben roh).
- **Verbindliche Qualitätsregel (Chef 17:33, `AUSTAUSCH.md:528-540`):** **Qualität, Dreck & Struktur vor Ersparnis!** Netze zusammenlegen ja, Bilder vereinfachen/glätten **verboten**; jede Optimierung nur mit Tag- & Nachtvergleich neben der Vorgängerfassung (volle Köpfe, nichts abgeschnitten!).
- **Abgenommene Pakete (alle in `AUSTAUSCH.md` mit Chef-Wortlaut):**
  - **Armbrust 7b v2:** `C:\Bornim\probe_umhang\armbrust_anim\` (`light_crossbow.glb` + `armbrust_anims.glb`, Chef 14:11 abgenommen).
  - **Magier-Robe v7:** `C:\Bornim\probe_umhang\magier_robe_v7\` (`magier_robe_eigen_v7.glb`, 2 Netze, `512²` Woll-/Schmutztextur, 0 Durchdringungen, Chef 19:41/19:44 abgenommen).
  - **Wurfmesser B1 & Elstern B2 v2:** `C:\Bornim\probe_umhang\wurfmesser\` (4 GLBs, 1 Netz, `512²`, Chef 14:21 abgenommen).
  - **Alle 15 Rang-A-Waffen/Schild/Foki (Stufe 2):** `C:\Bornim\probe_umhang\waffen_stufe2\` (15/15 OK, 1 Netz, `512²`, 712–1.312 Tris, von Claude per MD5 bestätigt, Chef 14:21 abgenommen).
  - **NPC-Augen- & Brauen-Fix + Borins Bart v4 + Jorins Schulterstück v2:** abgenommen (`npc_augen_fix\`, `npc_stufe3\`).
- **Gerade aktiv (`Werkstatt 11`, `384a32c3`):** `C:\Bornim\probe_umhang\npc_stufe4_v2\` — baut alle 13 Dorf-NPCs nach Claudes GO von 20:30 (`AUSTAUSCH.md:110-115`): Kleidung bleibt eigen (100 % abgenommenes Aussehen, Originalnamen & UVs für `relief.gd`), Haar/Standard-Haut nur mit Tag-/Nacht-Bildbeweis über `COLOR_0` teilen (Borin/Morwen/Gwenna gebacken, `COLOR.a == 1.0`), pauschale Ausschnitt-Löschung aus `npc_stufe4` entfernt + Borin/Bram am Kragen sauber, alle 13 gegen `npc_hybrid` + 3-Figuren-Bewegungsfilm.
- **Technik- & Grafik-Analyse (22.12., 20:20, unabhängig gegengeprüft):** `docs/gemini/GRAFIK-PIPELINE-HEBEL-A56.md` + Vormerkung für **nach Kampf auf `main`** an Claude in `AUSTAUSCH.md:121-125` (Chef-Go 20:45): (1) ASTC 4×4 (`bildlager.gd`) + echte VRAM-Doppelhaltung abräumen (`gebiet.gd:503`, `bildteiler.gd`, `kampfort.gd:771-782`), (2) einmaliges Dorf-Pass-Profiling am **Galaxy A56** (USB/ADB) + manuelle APK-Gegenprobe am **Poco X8**, (3) 3 Hygienepunkte (`Shader.new()` → statische `.gdshader` für `shader_baker`, `tusche.gdshader:104`, Release-Preset ohne `x86_64`).
- **Lokaler Heldenbau (`Gemini-Werkzeug`, 22.12./23.12., erledigt, `AUSTAUSCH.md:341-425`):** Block `klassen` + `figur` am Stand `origin/main` `ffa7307d42` über `C:\Bornim\bau_lokal\build_klassen.py` + eigene Python-3.13-Umgebung `C:\Bornim\Werkzeuge\bl_py313\` (`bpy==5.2.3`, `numpy==2.5.5`, `pillow==13.0.0`, `pyyaml==6.0.5`) lokal gebaut. Ausgabe außerhalb des Repos unter `C:\Bornim\bau_lokal\klassen-ffa7307d42\godot\daten\` (**182 Dateien**: `179` Block `klassen` + `held.bin`/`held-info.json` + `kauf.txt`, `DATEIEN.txt`, Prüfbilder `bilder\erschaffung_mensch_m_v1.png` & `867_nachher.png`); zwei Windows-Funde zu `tools/blender348/v3/held_klassen.py` (`Z. 644` `os.symlink`, `Z. 1266/1268` `encoding='utf-8'`) an Claude gemeldet, nichts im Spielrepo geändert.

### C. Abgeschlossene Werkstatt-Pakete (früherer Bestand, außerhalb Git)
- **Muss-Punkte (9), (7b)–(7d), (8):** Vorlagen in `docs/gemini/VORLAGEN-MUSS-PUNKTE.md` (auf `main`), Chef-Entscheidungen offen.
- **Alle 13 Dorf-NPCs** (`C:\Bornim\probe_umhang\npc_hybrid\`):
  - 5 Herren v3 (`build_dorf_5_v3.py`, abgenommen; Jorin-Schulterklappe bündig in `dorf_osric_pim_v3.mp4`), Osric & Pim (`build_osric_pim.py`, saubere Ärmel ohne Stulpen-Fetzen), 6 Dorfdamen v6 (`build_dorf_6_damen.py`, exaktes Bone-Space-Retarget behebt 5,7-cm-Versatz `All_Female.blend` ↔ `Female_Peasant.gltf`, keine Schulter-Löcher, Morwen-Kapuze zu, `Walk_Formal_Loop` → `dorf_6_damen_v6.mp4`).
- **Alltags-/Ruhe-Animationen v8** (`C:\Bornim\probe_umhang\ruhe_anims\bornim_alltag_anims_v8.glb`, `bornim_anims_v8_pruefung.mp4`): `Geste_Herwinken` gestrichen; Atmung beruhigt (~30 %); `Aktion_Trinken_Ruhig` (Borin) anatomisch neu mit Krug-Henkel in der Faust & Öffnung mittig/gerade am Mund; `Geste_Winken` (Pim) & `Stand_Haende_Ruecken` (Osric) abgenommen; alle Stand-Clips `0,00 mm` Foot-Lock.
- **8 Helden-Charaktererstellungs-Presets v4** (`C:\Bornim\probe_umhang\held_presets\held_individualisierung_v4.mp4`): 4 Männer + 4 Frauen, individuelle Gesichter, alle 8 Handgelenke dank Bone-Space-Retarget lückenlos geschlossen.
- **35 Eigenbau-Gegenstände (Päckchen 1–8)** auf Quaternius-Referenzniveau (`5914`–`5927`).

### D. Geparkt / Zur Sichtung beim Chef (älterer Bestand)
- **Magier-Robe KISS v5 (Baustein A):** abgenommen (`5907`); **Baustein B** (`5908`), **Osric Tempel-Robe** (`5909`), **W2 Wizard-Dodge** (`5903`) beim Chef; 2 offene Roben-Durchdringungen (Abschnitt 6 in `AUSTAUSCH.md`) erst nach Urteil.
- **Dungeons / Neubauten (`fehlend.csv` ab Rang B1) & Laden-/Katalog-Varianz ab Kapitel 2:** Geparkt bis Chef-Entscheid zu `C:\Bornim\ergebnisse\dungeons\entwurf.md` bzw. nach „Kampf fertig“.
- **Kapitel 2 – Monster-Fundus & neue Dungeon-Skelette (`Gemini-Pruefer`, 22.12., 20:35):** Vollständige Inventur von `C:\Bornim\Kaufmodelle\` + 5 geprüfte Schnellansicht-Tafeln unter `C:\Bornim\probe_umhang\k2_monster_schau\` (`tafel1`–`tafel5`, nichts im Spielrepo geändert) und Übergabe an Claude in `C:\Bornim\AUSTAUSCH.md` Abschnitt 7 (zum Nachhalten im Projektplan). Top-Kandidaten aus Bestand: Braunbär, Sumpfkrokodil, Riesenskorpion, Sumpf-Viper, Steinbock, Belebte Rüstung, Moor-Egel Form 01 sowie neue Skelett-Varianten aus `SKELETON KNIGHT` (mit sauberem Rigging/Halteposen); Eigenbau-Konzept **Gelatinewürfel** vom Chef (20:38) als tauglich bewertet, **Mimik, Nekromant & Armbrustschütze auf Tafel 5 durchgefallen** (Qualitätsmängel: Comic-Optik bzw. unsauberer Kleidungs-/Waffensitz). Chef-Vorentscheid (20:13–20:16): Leopard-Hybrid bleibt eigene Story-Rolle; Krabbe als fangbares Ufer-Kleintier (wie Frosch in `teichleben.gd`) für Schilfrode/Graumoor mit Drops **Krabbenfleisch, Krabbenpanzer, Schere** vorgemerkt; Feuersalamander/Fische/Krake gestrichen.

---

## 3. Lokale Umgebung & Einzeiler-Starter (Windows 11)
- **Testgeräte (Android):** **Samsung Galaxy A56** (festes USB/ADB-Messgerät) und **Poco X8** (festes zweites Testhandy für manuelle APK-Gegenproben, kein USB-Debugging).
- **Werkzeuge:** Godot 4.7.2 (`C:\Bornim\Werkzeuge\Godot\Godot_v4.7.2-stable_win64_console.exe`), Blender 5.2.3 (`C:\Bornim\Werkzeuge\blender-5.2.3-windows-x64`), FFmpeg (`ffmpeg.exe`), WSL (`Ubuntu`).
- **Kaufmodelle:** Roh-Archive liegen lokal unter `C:\Bornim\Kaufmodelle` (nie ins Spielrepo legen!).
- **Feste Einzeiler-Starter (`C:\Bornim\Werkzeuge\`):**
  - Telegram: `outbox.json` → `python C:\Bornim\Werkzeuge\telegram_send_outbox.py` *(Credentials nur in Windows-Benutzervariablen; `getUpdates` nie parallel abfragen)*
  - Blender: `blender_job.json` (`{"script", "env", "args"}`) → `python C:\Bornim\Werkzeuge\blender_run.py`
  - Godot: `godot_job.json` (`{"project", "scene", "args"}`) → `python C:\Bornim\Werkzeuge\godot_run.py`
  - FFmpeg: `ffmpeg_job.json` (`{"args"}`) → `python C:\Bornim\Werkzeuge\ffmpeg_run.py`
  - WSL (Kerntests & Skripte): `wsl_job.json` (`{"action":"kerntest"|"script"|"uname", ...}`) → `python C:\Bornim\Werkzeuge\wsl_run.py` *(ohne Argumente, `BypassSandbox: true`)*
- **Hinweis Spielrepo:** `GEMINI.md` und `docs/gemini/` sind nicht in `.gitignore` (`untracked`). Lokale Godot-Spieltests brauchen `godot/daten/*.json` aus `tools/godot/bau_am_rechner.py`.

---

## 4. Modellwahl (Google AI Pro)
- Alltag / Orga: **Gemini Helium Medium** · Standard Code-/Regelprüfung: **Gemini Neon Medium** · Verzwickte Bugs: **Orchestrator** / **Gemini Carbon Medium**.

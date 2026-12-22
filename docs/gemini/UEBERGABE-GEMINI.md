# Zentrale Übergabe für neue Gemini-Conversations

**Stand:** 21.12.2026, 17:40 (Berliner Zeit) · **Arbeitsbereich:** `c:\Bornim\androidapp_rpg_bornim` · **Austausch mit Claude:** `C:\Bornim\AUSTAUSCH.md` (außerhalb von Git)

Beim Start einer neuen Conversation bitte **zuerst diese Datei lesen**. Verbindliche Regeln stehen in `GEMINI.md` und `CLAUDE.md`.

---

## 1. Rolle & Arbeitsregeln
- **Rolle (`GEMINI.md`):** Unabhängiger Zweit-Prüfer – **nur prüfen, nichts im Spielrepo ohne ausdrücklichen Chef-Auftrag ändern, keine Commits/Pushes**. Strenge Belegpflicht (Dateipfad + Zeile oder Befehlsausgabe).
- **Sprache & Ablage:** Deutsch, Berliner Zeit (`TZ=Europe/Berlin`), generisches Maskulinum, kurz & sachlich (KISS). Alle Berichte unter `docs/gemini/`, isolierte Werkstatt-Proben unter `C:\Bornim\probe_kampf\` bzw. `C:\Bornim\probe_umhang\`.
- **Stil- & Qualitäts-Maßstab (Chef 21.12.):** `docs/DESIGN-STIL.md` (Signatur 1–3, Prüfpunkte A–D, 3-Varianten-Regel). **Verbindliches Quaternius-Niveau für alle Eigenbauten (keine 8-Bit-/Grundkörper-Klötze!):** Smooth-Shading + gezielte scharfe Kanten (`EdgeSplit`), ausgearbeitete Silhouetten & Details, echte 512×512 Bornim-UV-Textur im GLB, echte `tusche_licht.gdshader`-Kontur auf abgesetztem Grund **klar sichtbar**, alles matt (`specular = 0` außer Gold/Feuer/Magie). **Feste Griff-Konvention (kompatibel zu `faust_einhand.json` / `tragen.gd`):** Griffmitte im Ursprung `(0,0,0)` (`Grip_R`/`Grip_L`), Schaft/Klinge entlang `+Y` im GLB (`+Z` in Blender, `Tip`), Schneide/Vorn `+X`, Einhand-Griff-Halbmesser exakt **`r = 1,15 cm`** (`0,0115 m`); Hand-Proben immer mit `faust_einhand.json` (`faust_feste`/`faust_waffe`), nie pauschal `-90°`.
- **Zusammenarbeit:** Bei Rückfragen erst kurz antworten und auf Chef-Go warten. **Austausch mit Claude läuft ausschließlich über `C:\Bornim\AUSTAUSCH.md` (nie wieder Copy-Paste-Blöcke für Claude in den Chat!).** Nichts als abgenommen melden – das entscheidet der Chef.
- **Token-Spar-Rhythmus (Chef 21.12.):** Wecker nur bei aktiver Baustelle (**30 Min.**, max. 4–6 Durchläufe; nebenbei **60 Min.**; sonst aus). Chats kurz halten / rechtzeitig neu starten.

---

## 2. Aktueller Stand & Offenes
- **Aktueller Stand (aus `C:\Bornim\AUSTAUSCH.md` `0g` & `0h`, Stand 21.12., 08:46):**
  1. **G3 (`7239a87e72`):** **Erledigt** und in `C:\Bornim\AUSTAUSCH.md` eingetragen (sauber, keine Blocker; 1 kleiner Defensiv-Hinweis für `ebene.gd:1612`).
  2. **G4 (Ausgangsstand `7239a87e72`):** **Erledigt!** Alle 6 Messläufe (`GOBLINS`, `KOBOLDS`, `GRAK`, mit/ohne Stopp), Grak-Treffer-Timing (+46,5 ms nach Ebenen-Aufschlag), geprüfter Kontrollfilm (`g4_kontrollfilm_7239a87e72.mp4`, Telegram `5910`) in `C:\Bornim\AUSTAUSCH.md` übergeben → **Claude baut jetzt Schritt (2): Live-3D-Kontakt-Schnitt (`0h`)**.
  3. **Qualitäts-Upgrade auf Referenzniveau (Chef-Auftrag 21.12., 512×512 UV-Atlas + `tusche_licht.gdshader` + `faust_einhand.json` `r = 1,15 cm`):**
     - **Abgenommene Referenz:** `referenz_q` (`ref_stiefel_leder.glb` `5914`, `ref_fackel.glb` in Spielfaust `5916`).
     - **100 % aller 8 Gegenstands-Päckchen (35 Eigenbau-Modelle) auf Referenzniveau geliefert:** Päckchen 8 v3 (`5917`), Päckchen 7 v3 (`5918`), Päckchen 1 v2 (`5919`), Päckchen 2 v2 (`5920`), Päckchen 4 v2 (`5922`), Päckchen 5 & 6 v2 (`5923`, Chef: *„Kudos dafür“*), Päckchen 3 v2 (`5927`).
  4. **Dorf-NPC Hybrid-Weg (erfolgreich bewiesen an Jorin, 21.12., 17:34–17:38):**
     - Prozedurale Python-Röhren-Kleidung (`kleidung_v1`) ist **endgültig verworfen**.
     - **Bewiesener Standard (`C:\Bornim\probe_umhang\npc_hybrid\`):** Ungeschnittener voller Kopf & Hals aus `Regular_Male_FullBody.gltf` + modulare Kauf-Outfits (`Peasant`, `Ranger`, `Knight_Cloth`, `Noble`, `Wizard`) mit direkt umgefärbten matten Bornim-Texturen + eigene Props (`helm_eisenhut`, `schulter_wache`, `ruecken_rucksack`, `ruecken_koecher`) + echter schwingender Bornim-Umhang (`cape_wache.glb` mit allen 12 `cape_l/m/r_01..04`-Knochen + `SpringBoneSimulator3D` ab `cape_*_01` + Boden-Kollisionsebene).
     - **Geprüfte Filme:** `jorin_vorher_nachher.mp4` (`5932`, 360° `Idle_Loop` + `Walk_Loop`) und `jorin_haertetest.mp4` (`5933`, 360° `Sprint_Loop` + `Death01` Umfallen, null Clipping).
  5. **Schild-Führen & nächster aktiver Chef-Auftrag (`C:\Bornim\AUSTAUSCH.md#L523-L529`):**
     - **G9 (`23bad12821`, Stufe 2, 17:28) erledigt & Grak-Film vom Chef abgenommen!**
     - **SOFORTIGER START-AUFTRAG FÜR NEUE CONVERSATION (Chefwort 21.12., 17:32, rein lesend & rechnend auf `origin/main`, kein Spielcode, kein Prototyp):**
       1. **`(9)` Treffer am Körper mit sperrendem Test:** Liste „erledigt / offen“ mit Fundstelle + 1 Satz, ob der Chef den Haken setzen kann.
       2. **`(7b)` Armbrust für Held & Söldner:** Bestand (`godot/kampf/schuss_held.gd`) + Entscheidungsvorlage (max. 3 Ja/Nein-Fragen + 1-Satz-Rat).
       3. **`(7c)` Gegenschlag mit Fernwaffe:** Regelrechnung Entfernung für Bogen & Armbrust (`kerbe.gd` `treff_bonus`, `ebene.gd` `treffer_lage`), Tabelle + was wegfällt.
       4. **`(7d)` „Kulisse spielt mit“ (`docs/DESIGN-KAMPF.md` Baustein 3):** Bestand Hindernisse + Entscheidungsvorlage (wie 7b).
       5. **`(8)` Kamera „Schütze am Rand“ (1402):** Bestand (`docs/regeln/draufsicht-und-kamera.md`) + Vorschlag in 5 Zeilen.
       - Form: kurz (max. 0,5 Seite je Punkt), jede Aussage mit Datei + Zeile, Ergebnis in `C:\Bornim\AUSTAUSCH.md` (oder `docs/gemini/VORLAGEN-MUSS-PUNKTE.md`) ablegen.
     - Austausch-Takt: Claude `:10` / `:40`, Gemini **`:25` / `:55`** (ohne blockierenden Chat-Cron!).
- **Abgenommen durch den Chef (20.12., 21:03):**
  - **Magier-Robe KISS v5 (Baustein A):** [MAGIER-ROBE-BAUSTEIN-A.md](MAGIER-ROBE-BAUSTEIN-A.md) · `C:\Bornim\probe_kampf\magier\` (`build_magier_robe.py`, `held_MAGIER_M.glb`, `magier_robe_eigen.glb`, `magier_robe_kiss_v5.mp4`, Telegram `5907`).
- **Zur Sichtung beim Chef (morgen früh, noch nicht abgenommen):**
  1. **Magier Baustein B (Stab + 3×3 Zauber-Kategorien):** [MAGIER-BAUSTEIN-B.md](MAGIER-BAUSTEIN-B.md) · `C:\Bornim\probe_kampf\magier\magier_baustein_b.mp4` (14,0 s, Telegram `5908`, `wizard_casts_messung.json`).
  2. **Tempel-Robe Bruder Osric (KISS-Baukasten `ROBE_PRESET=tempel_osric`):** [MAGIER-BAUSTEIN-B.md](MAGIER-BAUSTEIN-B.md) · `C:\Bornim\probe_kampf\magier\tempel_robe_b4.mp4` (10,5 s, Telegram `5909`, `tempel_robe_eigen.glb`).
  3. **W2-Ergänzung (`DodgeLeftWizard` / `DodgeRightWizard`):** [W2-AUSWEICHEN-AM-ORT.md](W2-AUSWEICHEN-AM-ORT.md) (Nachtrag 2) · `C:\Bornim\probe_kampf\w2\w2_wizard_dodge.mp4` (5,80 s, Telegram `5903`).
  4. **Allgemeine Kollision (Antwort an Claude, 0e – korrigiert auf reine Ebene):** [AUSTAUSCH-CLAUDE-GEMINI.md](AUSTAUSCH-CLAUDE-GEMINI.md) Abschnitt `0e` (geprüft an `d1d1b8b025`).
- **Für Claude bereitgestellt (Arbeitsteilung `0g` aus `762e0b95a0`, 20.12., 21:18):**
  - **G1 Bestandsliste:** [KONTAKT-BESTAND.md](KONTAKT-BESTAND.md) (26 Arten/Kits + 3 C1-Lücken).
  - **G2 Testmatrix:** [KONTAKT-TESTMATRIX.md](KONTAKT-TESTMATRIX.md) (~190 Paarungen M1–M6 für `kontakt_matrix.gd`).
  - **G3 Diff-Prüfung `3bb6b152c6`, `8ad1eabdaa`, `1d064d479d`:** [AUSTAUSCH-CLAUDE-GEMINI.md](AUSTAUSCH-CLAUDE-GEMINI.md) Abschnitt `0g` (Funde inkl. Fix: `ebene.gd:1599-1601` Ausweichen-`continue` verhindert Stopp + überspringt `andere`, `figur.gd:6795-6799` `_stopp_ende()` Guard `not z.down` + `assigned_animation`, `figur.gd:6845` `is float` vs. JSON-`int`; `1d064d479d` sauber).
  - **G4 Kontrollfilm:** wartet auf C3.
- **Geparkt / Eigener To-Do-Zettel (wartet auf Chef-Go, kein Claude-Austausch):**
  - **Dorf-NPCs nach Jorin-Blaupause aufhübschen (Chef 21.12., 17:34):** Alle 13 Dorf-NPCs aus [EIGENBAU-KLEIDUNG-BESTAND.md](EIGENBAU-KLEIDUNG-BESTAND.md) auf den bewiesenen Jorin-Hybrid-Standard (`Regular_Male/Female_FullBody` + modulare Quaternius-Einzelteile + matte Bornim-Umfärbung + Eigenbau-Props + `SpringBone`-Umhang ab `cape_*_01`) umstellen.
  - **Laden-/Katalog-Varianz ab Kapitel 2 (Chef 21.12., 17:34):** Auf Basis derselben 4 frei kombinierbaren Hybrid-Slots (`Body`, `Arms`, `Legs`, `Feet` über `Peasant`/`Ranger`/`Knight`/`Noble`/`Wizard`) + eigene matte Bornim-Texturen (Leinen, geöltes/beschlagenes Leder, Kette, Schuppen, Platte) + Eigenbau-Aufsätze (Schultern, Helme, Umhänge, Gürtel) eine klare Rüstungs-Steigerungsleiter für den Laden/Gegenstandskatalog bauen.
  - **Frau/Völker-Anpassung** der abgenommenen Roben-Basis (z. B. Schwester Lyra / Heldin / Zwerg / Ork).
  - **Eventuelle Spielregel:** Magier tragen nur lange Roben + Stab.
- **Wichtige aktive Dateien in `docs/gemini/`:** `AUSTAUSCH-CLAUDE-GEMINI.md`, `ZAUBERER-KONZEPT.md`, `MAGIER-ROBE-BAUSTEIN-A.md`, `W1`–`W4` (`W1-TREFFER-OHNE-SCHILD.md`, `W2-AUSWEICHEN-AM-ORT.md`, `W3-EFFEKTE-VERGLEICH.md`, `W4-KLANG-STAHL-AUF-STAHL.md`), `RD-PAECKCHEN-UEBERSICHT.md`, `waffen/` (16 Eigenbau-GLBs mit Markern).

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

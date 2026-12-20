# Rücken-Cape-Prototyp & Ausrüstungs-Baukasten (Stand 19.12.2026, Tagesabschluss)

**Aktualisiert:** 19.12.2026, 17:42 (Berliner Zeit) · **Arbeitsordner (außerhalb des Spielrepos):** `C:\Bornim\probe_umhang`
**Status:** **Machbarkeit & Härtetest abgeschlossen** (Blender 5.2.3 LTS + Godot 4.7.2 + FFmpeg 9.1). Spielrepo `c:\Bornim\androidapp_rpg_bornim` und `main` sind **unangetastet**; keine Kaufmodelle im Repo.

---

## 1. Bewährter technischer Ansatz (ohne Kaufpaket, 0 €)

Der alte Weg (`held3.py` `cloak()`, Formschlüssel `unter_CLOAK` in `tools/blender348/v3/kleid_mh_umhang.py`, siehe `docs/PROJEKTPLAN.md:162-174`) scheiterte, weil das Tuch über Arme und Beine lief und an Arm-/Beinknochen hing.

**Neuer Ansatz (alle Tests bestanden):**
1. **Schmales Rücken-Cape** statt Glocke über den Schultern → Arme und Schulterschutz bleiben **komplett frei**.
2. **Keine Arm- und keine Beingewichte:**
   - Kragen (`Cape_Kragen`), Bronze-Spangen (`Cape_Spange_L/R`) und obere Schulterzone fest an `spine_03`.
   - Darunter **3 eigene Knochenketten × 4 Glieder** (`cape_l_01..04`, `cape_m_01..04`, `cape_r_01..04`) ab unterhalb der Schulterblätter (`smoothstep`-Gewichtung).
3. **Kollision & Sperrebenen in Godot 4.7.2 (`SpringBoneSimulator3D`):**
   - **Keine doppelte Knochen-Steuerung:** `CapeSpring` steuert sauber `cape_*_02..04` (bzw. `01` starr an `spine_03` / separat).
   - **Einseiten-Sperrebene hinter dem Schild/Köcher:** `SpringBoneCollisionPlane3D` an `spine_03` (Normal `+Z`, Richtung Rücken) → Cape kann **nicht nach hinten durch Schild oder Köcher** schwingen.
   - **Tiefe Einseiten-Rücken-Ebene an `pelvis`** (Normal `-Z`) → Cape kann beim schnellen Rückwärtsfall (`Death01`) **nicht nach vorn über den Bauch** kippen („Vorcape“-Bug).
   - **Boden-Ebene an `root` (`y = 0,03`, Normal `+Y`)** → verhindert Einsinken in den Boden beim Liegen.
   - **Kompakte Körper-/Beinkapseln** (`pelvis`, `spine_01`, `thigh_l`, `thigh_r`) → **wichtig:** zu dicke `spine_01/02`-Kapseln drücken das Cape von innen durch die Schild-Ebene!
4. **Schild-/Köcher-Formel für alle Völker & Größen:**
   - **Obere Kante ≤ Unterkante Kapuze/Kragen** (`shield_top_y = min(z_top - 0,01, spine_03.z + 0,115 * sz)` → `shield_center_y = shield_top_y - 0,5 * shield_h`).
   - **Schildgröße prozentual zur Rückenlänge** (`spine_03 - pelvis`).

---

## 2. Bauanleitung / Skripte & Ergebnisse in `C:\Bornim\probe_umhang`

Alle Roh-Modelle stammen lokal aus `C:\Bornim\Kaufmodelle` (**nie** ins Spielrepo committen!):
- Kleidung (v2.1, **nicht** V3 wegen `PROJEKTPLAN.md:170`): `Modular Character Outfits - Fantasy[Source].zip` → `Male_Ranger.gltf` / `Female_Ranger.gltf`
- Animationen: `Universal Animation Library[Standard].zip` → `UAL1_Standard.glb` (`Walk_Loop`, `Sprint_Loop`, `Sword_Attack`, `Death01`)
- Platzhalter-Schild: `Shields.zip` → `woden_shield_metal_frame.fbx` (`godot_test/schild.glb`)

**Skripte:**
- `build_body_cape.py` – Vermisst den Körper per `BVHTree.ray_cast` und backt nicht-uniforme Skalierung **vor dem Export** fest in Knochen & Meshes ein (`scale = (1,1,1)` in Godot). Schließt `head`/`hood` **nur** beim Rücken-Raycast aus (nicht bei `height_full`!). Erzeugt `.glb` + `.json`-Messwerte.
- `build_cape_variant.py` – Erzeugt die **5 Schnitt-Varianten** mit gerolltem Lederkragen (`Cape_Kragen`), 2 matten Bronze-Spangen (`Cape_Spange_L/R`) und einheitlichem `0..1`-UV-Layout:
  - `godot_test/var_wache.glb` (**Wachmantel**, lang/schwer, gerade Kante)
  - `godot_test/var_reise.glb` (**Reise-Cape**, kürzer, gerundeter Saum)
  - `godot_test/var_soeldner.glb` (**Söldner-Umhang**, mittellang, **ausgefranster/zerfetzter Saum**)
  - `godot_test/var_dieb.glb` (**Dieb-/Späher-Cape**, kurz und schmal für agile Figuren; *neu 19.12., 21:23*)
  - `godot_test/var_asche.glb` (**Aschenpriester-Mantel**, lang, schmal, leicht verkohlter/gefranster Saum; *neu 19.12., 21:23*)
- `make_textures.py` – Erzeugt **6 sofort austauschbare Wolltexturen** (512×512 PNG, Webmuster, Handfärbe-Fleckbild, Lederkragen oben, Borte, Schmutz-/Rußsaum unten; 100 % matt nach `KURZ-SIGNATUR.md`):
  - `godot_test/textures/tex_wache_schiefer.png`
  - `godot_test/textures/tex_reise_moor.png` *(19.12., 21:23: im Schatten minimal aufgehellt)*
  - `godot_test/textures/tex_soeldner_rost.png`
  - `godot_test/textures/tex_orden_ochsenblut.png` (Bonus-Farbe)
  - `godot_test/textures/tex_oelhaut_schilf.png` *(Schilfrode Ölhaut-Umhang, Kapitel 2; neu 19.12., 21:23)*
  - `godot_test/textures/tex_asche_russ.png` *(Aschenpriester / Graue Kutte, Kultlager/Aschfurt; neu 19.12., 21:23)*
- `godot_test/cape_tusche.gdshader` – Vorschau-Shader nach `docs/KURZ-SIGNATUR.md` (100 % matte Wolle, warmes Licht aus sichtbarer Quelle, kaltes Blauschwarz im Schatten, mitgezeichnete Tuschelinie: Lichtseite dünn, Schattenseite kräftig).
- `godot_test/compare.gd` – Völker-Vergleich (**Zwerg 1,35 m · Frau 1,80 m · Ork 2,09 m**) mit Schild.
- `godot_test/variants.gd` – Optik-Showcase (**Wachmantel · Reise-Cape · Söldner-Umhang**) im Bornim-Look.
- `godot_test/haertetest.gd` – Finaler Härtetest (**Schwertschlag · Hinfallen · Aufstehen · Gehen danach**, inkl. **Köcher mit 5 Pfeilen** auf dem mittleren Reise-Cape).

**Abgenommene Kern-Videos:**
- `cape_voelker_bereinigt.mp4` (9 s) – **Zwerg, Frau und Ork** mit Schild: Gehen, Rennen, Hinfallen **sauber** (Schild unter Kapuze über dem Cape, kein Vorcape). *(Einziger Testboden-Effekt: Zwerg-Unterarm sinkt am Ende von `Death01` leicht in den grauen Testboden – nicht vom Cape.)*
- `cape_varianten_bornim.mp4` (9 s) – **3 Schnitt-Varianten im Bornim-Look** (vom Chef positiv beurteilt: „schaut ja dieser Mantel aus wie ein Mantel“).
- `cape_haertetest.mp4` (12 s, **aktueller Endstand**) – **Schwertschlag, Hinfallen, Aufstehen, Gehen danach** mit **Schild (L/R) & Köcher (Mitte)**: in allen 4 geprüften Phasen (`frame_0030`, `frame_0105`, `frame_0185`, `frame_0240`) **0 Durchstiche, 0 Vorcape, sauberer Rücksitz**.

---

## 3. Wichtige Stolperfallen (für Claude beim späteren Spieleinbau)

1. **`BVHTree.ray_cast` in Blender** liefert `(loc, norm, idx, dist)` (nicht `(hit, loc, norm, idx)`).
2. **glTF-Import von `Male_Ranger.gltf`/`Female_Ranger.gltf`** erzeugt ein unsichtbares `Icosphere`-Objekt → immer vor dem Raycast ausfiltern.
3. **Skalierung (`Zwerg`/`Ork`) nie als offenes `arm.scale` exportieren (`export_apply=False`)** → vor dem Export fest in Knochen und Meshes einbacken, sonst zerreißen `BoneAttachment3D`, `Skin` und `affine_inverse()` in Godot.
4. **Kopf/Kapuze (`head`/`hood`)** nur aus dem Rücken-Raycast ausklammern – **nicht** aus der Messung der Gesamthöhe.
5. **Keine zwei `SpringBoneSimulator3D` auf demselben Knochen** (verursachte Fehler auf `cape_*_02`).
6. **Keine konkurrierende `spine_02`-Ebene** zusammen mit der `spine_03`-Schild-Ebene und **keine zu dicken `spine_01/02`-Kapseln** → sonst wird der Stoff von innen durch das Schild gepresst.
7. **`SpringBoneCollisionPlane3D`** drückt Knochen in Richtung lokales `+Y` → Normale explizit per `Basis` ausrichten.
8. **Im echten Spiel:** Platzhalter-Schild durch die **eigenen Bornim-Schilde** ersetzen; Test-Shader `cape_tusche.gdshader` durch den **offiziellen Figuren-Shader** ersetzen; gegen die **echten Körper** aus `held_voelker.py` (inkl. Halbling/Zwerg) prüfen; Rechenzeit am Samsung A56 messen.
9. **Offener Hinweis:** `tex_reise_moor.png` wurde am 19.12., 21:23 im Schatten minimal angehoben; die 2 neuen Varianten (`var_dieb.glb`, `var_asche.glb`) und 2 neuen Texturen (`tex_oelhaut_schilf.png`, `tex_asche_russ.png`) sind erzeugt, aber noch nicht in einem neuen Godot-Showcase-Video gerendert.

---

## 4. Konzept: Ausrüstungs-Vielfalt & Sets (nachrangig nach dem Einbau)
Siehe ausführliches Konzept: [AUSRUESTUNG-UND-SETS.md](AUSRUESTUNG-UND-SETS.md) (4 konkrete Bornim-Sets auf Basis von `LISTE-GEGENSTAENDE.md` und `LISTE-FIGUREN.md`, datengetrieben über `set`, `cape_schnitt`, `cape_textur`).

- **Basis behalten:** Gekaufte Quaternius-Outfits (`Modular Character Outfits – Fantasy` v2.1) für enge Körperkleidung.
- **Varianz per Baukasten:** Farb-/Materialtexturen, 3+ Cape-Schnitte, starre Anbauteile an 1 Knochen (Schulterplatten, Gürtel, Köcher, Helme, Schilde, Waffen).
- **Set-System (rein datengetrieben, KISS):** Feld `"set"` in `godot/daten/gegenstaende.json` + kleine `sets`-Tabelle (2-/3-Teile-Boni). Keine Zahlen im Code.

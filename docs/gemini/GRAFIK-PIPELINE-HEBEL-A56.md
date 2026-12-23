# Technische Grafik- & Pipeline-Hebel (Android / Godot 4.7.2 Forward Mobile)

**Stand:** 22.12.2026, 20:20 (Berliner Zeit) · **Status:** Unabhängig gegengeprüft & bereinigt (rein lesend gegen Code, `docs/PROJEKTPLAN.md`, `C:\Bornim\AUSTAUSCH.md` und `bericht.md`)  
**Testgeräte:**
- **Samsung Galaxy A56** (Xclipse 540, Vulkan 1.3) — festes USB/ADB-Messgerät (`bericht.md:85`)
- **Poco X8** — zweites festes Testhandy für manuelle APK-Gegenproben (kein USB-Debugging am Rechner)

---

## 1. Ausgangslage (belegt)
Laut `C:\Bornim\ergebnisse\benchmark-a56\bericht.md:12-46,125-189`:
- **Limit ist klar die GPU**, nicht die CPU (bei 13 NPCs: **1,6–2,6 ms CPU** vs. **11,8–12,9 ms GPU**).
- **Speicher & Ladezeit** sind die akutesten Engpässe: 13 alte NPCs belegen bei 512² **363 MB VRAM** (328 MB Bilder), bei 1024² **992 MB VRAM** (951 MB Bilder) und **3,9 s** Ladezeit (`bericht.md:43-45`).
- **Das echte Dorf ist noch ungemessen:** Alle 73–91 FPS im Benchmark gelten **ohne** Häuser, `GrasBausatz`, `water_kit`, Nebel, Lampen und ohne längere Laufzeit (> 2 Min. Wärmedrosselung) (`bericht.md:98,106-110`).

---

## 2. Belastbarer 4-Punkte-Plan (nach Gegenprüfung)

### Punkt 1: Einmaliges Dorf-Pass-Profiling am A56 (+ manuelle APK-Gegenprobe am Poco X8)
- **Beleg:** Laut `bericht.md:106-108` fehlen Messwerte für leere Szene, Dorf-Objekte, `GrasBausatz` (~11 `MultiMeshInstance3D`, `godot/skripte/grasbausatz.gd:19-34,114-135`), `water_kit` (`godot/skripte/gebiet.gd:350-386`), FXAA (`godot/project.godot:56`), Nacht/Lampen und Grafikstufen Mittel/Niedrig.
- **Vorgehen:** Nach dem bewährten Zuschalt-Muster aus `godot/kampf/bausteine_806.gd:59-142` am echten Dorf per ADB am **A56** messen (`Leer → +Schatten → +Dorf → +Gras/Wasser → +13 NPCs → +Relief → +Tusche → +FXAA → +Glow`). Dieselbe Test-APK einmal manuell aufs **Poco X8** spielen (Sicht-, Stencil- & FPS-Gegenprobe auf zweitem Vulkan-Treiber).
- **Nutzen:** Erst echte Millisekunden-Daten, dann gezielte GPU-Eingriffe statt Raten.

### Punkt 2: ASTC 4×4 + echte Beseitigung der VRAM-Doppelhaltung
- **Beleg:**
  - ASTC 4×4 (`bildlager.gd`, Ausnahmen `<=256²`/`T_Eye_*`/Relief roh) ist bereits Chef-Auftrag an Claude nach `claude/kontakt-ebene` (`docs/PROJEKTPLAN.md:61,65`; `C:\Bornim\AUSTAUSCH.md:22,53`). In `C:\Bornim\probe_umhang\astc_probe\LIESMICH.md:13-23` spart das **75 % Farbtextur-VRAM** (**41,00 MB → 10,25 MB**, PSNR 50,0–57,8 dB). Offen ist noch Claudes Prüfung, ob `Image.compress(COMPRESS_ASTC)` im Android-Export-Template greift (`AUSTAUSCH.md:23`).
  - **Echte Ursachen der VRAM-Doppelhaltung (korrigiert nach Gegenprüfung):** Nicht `Gebiet.mip()` selbst hält Originale fest (`godot/skripte/gebiet.gd:325-340` speichert nur eine `WeakRef`), sondern:
    1. `Gebiet.male()` setzt nur `set_surface_override_material()` (`godot/skripte/gebiet.gd:503`) → das originale `BaseMaterial3D` samt ungemippter `albedo_texture` bleibt am `ArrayMesh` hängen.
    2. `BildTeiler._bilder` hält bis zu 96 Originaltexturen (`godot/skripte/bildteiler.gd:9,13,45`) und `ModellSpeicher._vorlagen` bis zu 48 glTF-Szenen (`godot/skripte/modellspeicher.gd:11-12,29`).
    3. Im Kampfort klebt `mit_mipmaps()` das neue Mipmap-Bild per `t.set_meta("mit_mip", neu)` dauerhaft direkt ans Original (`godot/kampf/kampfort.gd:771-782`), und `_picture()` lädt `.bild`-PNGs ohne Cache unkomprimiert (`kampfort.gd:930-937`, bereits von Claude in `AUSTAUSCH.md:18` vorgemerkt).
- **Vorgehen:** Beim Einbau von `bildlager.gd` die Originaltextur-Referenzen an diesen 3 Stellen sauber freigeben.

### Punkt 3: Schlanke Blender-Export-Pflichtchecks (Qualitäts-Gate vor Vorlage)
- **Beleg:** Bewährte Verträge existieren bereits (`godot/skripte/halt.gd:3-10` + `regeln/halt.json`; Griff-Konvention `(0,0,0)` = `Grip_R`, `+Y` Schaft, `+X` Schneide, `r = 1,15 cm` in `UEBERGABE-GEMINI.md:12`; `godot/skripte/relief.gd:26-28`).
- **Vorgehen:** Ein kurzes, automatisches Pflicht-Prüfskript nach jedem Blender-Export prüft rein hart und billig:
  - `NO_TEX = 0` (keine fehlenden Texturen → verhindert `bild("weiss")`-Leuchten wie bei den 5 NPC-Augen, `PROJEKTPLAN.md:29`)
  - Waffen-Griff `(0,0,0)` & Einhand-Radius `1,15 cm`
  - Materialnamen passen zu `relief.json` / `npc_farben.json`
  - Keine ungeplanten Atlanten und keine unnötig umgefärbten Textur-Duplikate (verhindert Rückläufer wie `npc_stufe4`, `AUSTAUSCH.md:20,87-91`)
- **Abgrenzung:** Kein zweiter Mesh-Kollisions-Simulator im Exporter – für echte Kampf-/Objekt-Kollision bleiben `ebene.gd`, `figur.gd` und `treffertest-9` (`AUSTAUSCH.md:13,37`) das alleinige System.

### Punkt 4: Drei kleine, risikofreie Hygienepunkte (im Vorbeigehen)
1. **Shader-Baker wirklich wirksam machen:** `godot/export_presets.cfg:39` aktiviert `shader_baker/enabled=true`, aber `gebiet.gd:366-367,399-401,561-565`, `kamera.gd:38-39`, `grasbausatz.gd:74-76` und `licht.gd:147-148` erzeugen zentrale Shader erst zur Laufzeit via `Shader.new()` + `.code.replace(...)`. Diese werden beim Export **nicht** vorgebaut (Ruckler beim ersten Ortsbetreten). Prüfen, welche davon als kleine statische `.gdshader`-Dateien (ggf. mit `#include`) abgelegt werden können.
2. **1-Zeilen-Fix in `godot/shader/tusche.gdshader:104`:** Das bereits in Zeile 47 gelesene `c` wiederverwenden statt `texture(screen_tex, SCREEN_UV).rgb` ein zweites Mal zu lesen.
3. **Release-Export-Preset ohne `x86_64=true`:** `godot/export_presets.cfg:25` enthält `architectures/x86_64=true` nur für den MuMu-Player am PC und bläht echte Android-APKs unnötig auf (für Release-Preset abtrennen).

---

## 3. Weitere beobachtete Stellen (auf Warteliste bis nach Dorf-/Kampf-Messung)
Erst anfassen, wenn das echte Profiling auf A56 / Poco X8 zeigt, dass die 30-FPS-Zielmarke eng wird:
- **Kampf-Tusche (`godot/kampf/signatur.gd:80-89`, `godot/kampf/tusche_licht.gdshader:90-144`):** 3 Fullscreen-Quads (Stencil 0, 2, 3), bei `umriss_dick > 1.0` bis zu 25+ `depth_tex`-Reads pro Pixel; dazu `determinant(mat3(MODEL_MATRIX))` pro Fragment in `godot/kampf/toon.gdshader:90`.
- **Physik-Last im Dorf:** Globale Jolt-Steps `velocity_steps=16` / `position_steps=4` (`godot/project.godot:62-63`, laut Kommentar nur für Ragdolls der Toten) sowie 27–54 Trimesh-Raycasts (`backface_collision = true`) je Physik-Tick in `godot/skripte/gebiet.gd:693-728`.
- **LODs / Shadow-Proxy-Meshes:** Bei orthogonaler Kamera (`Kamera.FERN = 9 m`) nur sinnvoll, wenn die 680k Tris der 13 NPCs im echten Dorf tatsächlich unter 30 FPS drücken.

---

## 4. Bewusst verworfene Punkte aus dem Erstentwurf (Protokoll der Gegenprüfung)
Diese Ideen wurden in der unabhängigen Gegenprüfung verworfen, damit niemand später Zeit daran verliert:
- **`cull_back` an Figuren:** Nicht machbar — einseitig modellierte Kleidung (Kragen, Säume, Umhänge) braucht `cull_disabled` + `innen_hell`/`rueck` (`toon.gdshader:29-32,246-249`), sonst entstehen Löcher.
- **2048er Schatten auf `HOCH`:** Widerspricht Chef-Beschluss `698a A` (`grafik.gd:3-9,29`); im Kampfort gilt ohnehin schon `2048` (`kampfort.gd:332,388`), und `directional_shadow_max_distance` steht im Dorf bereits eng auf `20.0 m` (`licht.gd:126`).
- **1-Pass-Tusche & „9× Matrix-Inversion“:** Fehlschluss — `INV_PROJECTION_MATRIX` ist fertig übergeben; Hardware-Stencil verhindert doppelte Fragment-Kosten zwischen Welt- und Helden-Quad (`kamera.gd:36-43`).
- **`eckfarbe()` beim Export linearisieren:** Bricht `gl_compatibility` (doppelte Linearisierung, `toon.gdshader:149-160`).
- **3-Pass-Durchsicht global reduzieren:** Bereits durch `1484a` (`gebiet.gd:614-661`) auf die wenigen Zellen in Sichtlinie begrenzt.
- **`.scn`/`.res` + verschlüsseltes `.pck` statt `GLTFDocument`:** Widerspricht Chef-Entscheid 14.12. (*Ladeblende reicht*, `vorlader.gd:15-16`) und bricht den `BKV1`/AES-256-CBC-Kaufmodell-Schutz (`gebiet.gd:202-217`), da `encrypt_pck` ein eigenes C++-Export-Template verlangt.

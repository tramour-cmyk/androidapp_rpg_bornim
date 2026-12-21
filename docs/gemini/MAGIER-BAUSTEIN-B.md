# Magier Baustein B (Zauber-Bewegungen + Stab) & Tempel-Roben-Baukasten

**Stand:** 20.12.2026, 21:12 (Berliner Zeit) · **Status:** Bereit zur Sichtung durch den Chef (nicht abgenommen).

## 1. Baustein B: Sichtung `CastSpell1..14Wizard` & 3×3-Zuordnung
- **Film:** `C:\Bornim\probe_kampf\magier\magier_baustein_b.mp4` (14,03 s, 30 fps, `tusche_licht.gdshader`, Telegram `5908`) – zeigt die abgenommene Magier-Robe (`held_MAGIER_M.glb`) mit unserem Eigenbau-Stab (`docs/gemini/waffen/modelle/waffen_stab.glb`, dunkel gebeiztes Esche-Holz, 0,85× skaliert in `hand_l`).
- **Messung aller 14 Clips:** `C:\Bornim\probe_kampf\magier\survey_wizard_casts.py` → `wizard_casts_messung.json` & `wizard_casts_all.glb` (alle 14 mit `clavicle` auf 20 % analog `geruest.py:19-23`; **alle 14** haben `rueckkehr_m = 0,000 m`).
- **Empfohlene 3×3-Zuordnung (3-Varianten-Pflicht aus `docs/DESIGN-STIL.md:67`):**
  1. **Kampfhaltung (Idle):** `Humanoid@IdleWizard.fbx` (2,33 s, Stab aufrecht in der linken Hand).
  2. **Geschoss (`FIRE_BOLT`, `MISSILES`):**
     - `CastSpell6Wizard` (2,17 s – knackiger Stab-Vorstoß `hand_l_fwd = 0,94 m`)
     - `CastSpell5Wizard` (3,33 s – Stab-Vorstoß `0,91 m` + Begleithand)
     - `CastSpell2Wizard` (3,83 s – kompakter Hand-Wurf `hand_r_fwd = 0,76 m`)
  3. **Fläche / Kegel (`FIREBALL`, `BURNING_HANDS`, `RAYS`):**
     - `CastSpell12Wizard` (4,50 s – breiter Fächer `hand_r_xspan = 1,20 m`)
     - `CastSpell13Wizard` (3,67 s – weiter Schwung `1,15 m`, hoch `1,70 m`)
     - `CastSpell3Wizard` (5,00 s – großer Feuerball-Bogen `hand_r_zmax = 2,01 m`)
  4. **Schutz / Segen / Heilung (`Z_HAUT`, `BLESS`, `HEAL`):**
     - `CastSpell4Wizard` (4,30 s – Stab + rechte Hand hoch `1,95 / 1,98 m`)
     - `CastSpell9Wizard` (5,50 s – ruhiges Heben am Körper `1,84 / 1,72 m`)
     - `CastSpell10Wizard` (3,33 s – Segenskreis über dem Kopf `1,93 m`, Stab ruht)
  - *(Spiel-Hinweis: Roh-Clips dauern 2,2–5,5 s; im Spiel auf ~1,8–2,5× beschleunigen → knackige ~1,0–1,6 s je Zauber.)*

## 2. KISS-Roben-Baukasten: Tempel-Robe (Bruder Osric)
- **Film:** `C:\Bornim\probe_kampf\magier\tempel_robe_b4.mp4` (10,50 s, 30 fps, `tusche_licht.gdshader`, Telegram `5909`).
- **Dateien:** `build_magier_robe.py` mit `ROBE_PRESET=tempel_osric` → `held_TEMPEL_M.glb`, `tempel_robe_eigen.glb` (8 Teile, 1.910 Verts, 1.636 Faces, 0 Kauf-Meshes, 0 Bilder).
- **Merkmale (`docs/LISTE-FIGUREN.md:18`):** Ungefärbte Naturwolle (100 % matt), dezente Tempel-Borte, schlichter Ledergürtel (ohne Magier-Beutel/Pergament), 8-strahlige gedämpft goldene Sonne auf der Brust (`Tempel_Sonne`), identische abgenommene KISS-v5-Grundform (nahtlose Schultern, hoher Stehkragen, `liegend_flach` beim Umfallen, 0 Durchstich).

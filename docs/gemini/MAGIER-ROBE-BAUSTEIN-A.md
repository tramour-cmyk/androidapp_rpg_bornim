# Magier-Robe (Baustein A aus `ZAUBERER-KONZEPT.md`)

**Stand:** 20.12.2026, 18:16 (Berliner Zeit) · **Status:** Bereit zur Sichtung durch den Chef (nicht abgenommen).
**Film:** `C:\Bornim\probe_kampf\magier\magier_robe_b4.mp4` (10,37 s, 311 Bilder, 30 fps, 960×540, `tusche_licht.gdshader`, Telegram `5902`).

## Dateien (`C:\Bornim\probe_kampf\magier\`)
- **Skript:** `build_magier_robe.py` (Blender 5.2.3, 100 % prozeduraler `bmesh`-Eigenbau, keine Kaufware).
- **Komplett-Prototyp auf `held_WACHE_M.glb`:** `held_MAGIER_M.glb` (`Kleid` entfernt, `Male_Ranger_Feet_Boots` wie `held_klassen.py:50` unter dem Saum bei `z <= 0,130 m` gekürzt).
- **Reiner Eigenbau (nur Robe + Zubehör + Armature, 0 Kauf-Meshes, 0 Bilder):** `magier_robe_eigen.glb` (12 Teile, 2.324 Verts, 2.102 Faces).
- **Godot-Testszene:** `C:\Bornim\probe_kampf\godot_proj\magier_robe_film.gd` / `.tscn`.

## Gestaltung (Signatur 1–3, `docs/DESIGN-STIL.md`)
- **Aus einem Guss, kein Flickenteppich, kein Spitzhut:** Durchgehende, schwere A-Linien-Wollrobe vom Stehkragen (`z = 1,578 m`) bis zum Knöchelsaum (`z = 0,135 m`) mit weichen vertikalen Faltenwürfen, verdickter Saumkante und dezenter matter Ocker-Webkante an Saum & Ärmelaufschlägen.
- **Offener Schulterkragen (Mantille):** Dunkles Asche-Anthrazit über den Schultern mit kleinem V-Ausschnitt vorn, kleinem mattem Gold-Verschluss (Fibel) und längerem Rückenteil – überdeckt die Ärmelansätze kollisionsfrei.
- **Breiter Ledergürtel:** Mattes Dunkelbraun mit dezenter matter Gold-Schnalle (einziger Glanz nach Signatur 3), rechts kleiner Lederbeutel, links gebundene Pergamentrolle.
- **Materialien:** Alle Stoffe und Leder 100 % matt (`Roughness = 0,94–0,98`, `Metallic = 0,0`, `Specular = 0,0`).

## B4-Prüfung (`docs/DESIGN-STIL.md:109`)
Einzelbilder selbst gesichtet (`C:\Bornim\probe_kampf\magier\peaks\`):
- **Stehen 360°** (`stehen_front.png`, `stehen_side.png`, `stehen_back.png`): Geschlossene Silhouette ohne Löcher an Hals, Ärmeln, Taille oder Saum; Gürtel, Schnalle, Beutel und Pergament liegen sauber vor dem Stoff.
- **Gehen** (`gehen_stride1.png`): Keine Knie durch die Robe, Rock folgt den Beinen über glatte `pelvis`/`thigh`/`calf`-Gewichtung (auf max. 4 Joints je Vertex begrenzt).
- **Rennen** (`rennen_stride1.png`): Keine Knie- oder Stiefelschaft-Durchdringung, Schulterkragen und Gürtel bleiben frei.
- **Ausholen** (`ausholen_peak.png`): Ärmel, Manschetten und Schulterkragen verformen sauber ohne Lücken oder Stoffrisse.

## Was noch nicht geprüft ist
- Frauenkörper (`held_*_W.glb`) und Völker (Zwerg/Ork) – erst nach Chef-Urteil zum Männer-Entwurf.
- Zauber-Animationen aus `ANIMSET WIZARD` (Baustein B) und Kombination mit `waffen_stab.glb`.

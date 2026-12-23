# Eigenbau-Waffen & Turmschild (Backup, ohne Kaufware)

**Stand:** 20.12.2026, 15:28 (Berliner Zeit) · **Ablage:** `docs/gemini/waffen/` (analog zu `docs/gemini/umhang/`)
**Lizenz / Herkunft:** 100 % Eigenbau (Blender 5.2.3), `export_materials="NONE"`, **0 eingebettete Bilder**, **keine Kaufware**. Gesamtgröße: **~476 KB** (16 GLBs + 4 Skripte).

## Plug-and-Play-Marker & Achsen-Konvention (Empty-Nodes in jedem GLB)
- **`Grip_R`:** Hauptgriff (rechte Hand), Ursprung `(0,0,0)` (Einhand-Griff-Halbmesser `r = 1,15 cm` passend zu `godot/daten/faust_einhand.json`)
- **`Grip_L`:** Zweithand (bei Zweihand-, Stangen- und Fernwaffen) bzw. Schildgriff (`waffen_turmschild.glb`)
- **`Tip`:** Spitze / Schlagfläche / Flammen- bzw. Fokuszentrum
- **Feste Achsen im GLB (`export_yup=True`):** Schaft/Klinge entlang **`+Y`** von `Grip_R` bis `Tip` (in Blender `+Z`), Schneide/Vorn **`+X`**.

## Übersicht (16 GLBs)
- **Aus `skripte/build_waffen.py` (Päckchen 2):** `waffen_streitkolben.glb` (`mace`), `waffen_stab.glb` (`staff`), `waffen_laterne.glb` (Handlaterne)
- **Aus `skripte/build_waffen2.py` (Päckchen 4):** `waffen_speer.glb` (`spear`), `waffen_streitaxt.glb` (`battleaxe`), `waffen_kriegshammer.glb` (`warhammer`), `waffen_turmschild.glb` (`tower_shield`)
- **Aus `skripte/build_waffen3.py` (Päckchen 5):** `waffen_rapier.glb` (`rapier`), `waffen_zauberstab.glb` (`wand`), `waffen_morgenstern.glb` (`morningstar`), `waffen_zweihaender.glb` (`greatsword`), `waffen_grossaxt.glb` (`greataxe`), `waffen_zweihandhammer.glb` (`maul`)
- **Aus `skripte/build_waffen4.py` (Päckchen 6):** `waffen_hellebarde.glb` (`halberd`), `waffen_langbogen.glb` (`longbow`), `waffen_armbrust.glb` (`light_crossbow`)

*(Skalierung je Volk läuft im Spiel automatisch über `model.scale` in `godot/kampf/figur.gd:176, 1006, 1138`. Texturen/Materialien sind bewusst nicht eingebettet – frei über Spielshader gestaltbar.)*

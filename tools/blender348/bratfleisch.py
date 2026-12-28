# 966 (Chef 28.12., 18:46: Fleisch am Lagerfeuer willentlich braten): das Stück Fleisch am Stock des Helden (held.gd hocke, feuerhaende.gd).
# Form aus dem gekauften „Medieval Market Asset Pack“ (MagicCGIStudios, RenderHub Extended Use; docs/LISTE-QUELLEN.md), Objekt
# Meat_Hanging_Frame_1, das hängende Stück mit dem Material Meat_Joint_6; ohne das Foto darauf, die Farbe (roh, gebräunt, schwarz) setzt
# das Spiel am Stoff. Das Stück ist im Paket flach, hier dicker, längs der Hochachse (der Stock geht hindurch), Mitte im Ursprung.
# Ergebnis gekauft, also nur verschlüsselt ins APK (kauf.txt). Aufruf: KAUF=<kaufpakete> OUT=<ordner> python -I bratfleisch.py
#   -> <OUT>/bratfleisch.glb
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kaufquelle
import bpy
from mathutils import Vector

LANG, DICK = 0.25, 2.4     # m Länge; so viel dicker als im Paket
quelle = kaufquelle.finde(os.environ.get('KAUF', ''), 'Medieval_Market_Asset_Pack.blend', 'BRATFLEISCH')
if not quelle:
    sys.exit('FEHLT Medieval_Market_Asset_Pack.blend unter KAUF')
OUT = os.environ.get('OUT', '.')
os.makedirs(OUT, exist_ok=True)
bpy.ops.wm.open_mainfile(filepath=quelle, use_scripts=False)
o = bpy.data.objects['Meat_Hanging_Frame_1']
me = o.data
stoff = next(i for i, m in enumerate(me.materials) if m and m.name == 'Meat_Joint_6')
nachbar = {}
for p in me.polygons:
    if p.material_index == stoff:
        for v in p.vertices:
            nachbar.setdefault(v, set()).update(p.vertices)
offen, insel = [min(nachbar)], set()     # eines der beiden Stücke mit diesem Material
while offen:
    v = offen.pop()
    if v not in insel:
        insel.add(v); offen += nachbar[v]
nr = {v: i for i, v in enumerate(sorted(insel))}
punkte = [o.matrix_world @ me.vertices[v].co for v in nr]
lo = Vector([min(p[i] for p in punkte) for i in range(3)]); hi = Vector([max(p[i] for p in punkte) for i in range(3)])
k = LANG / (hi.z - lo.z)
punkte = [(p - (lo + hi) * 0.5) * k for p in punkte]
punkte = [Vector((p.x * DICK, p.y, p.z)) for p in punkte]
netz = bpy.data.meshes.new('Bratfleisch')
netz.from_pydata(punkte, [], [[nr[v] for v in p.vertices] for p in me.polygons if p.vertices[0] in insel])
netz.validate(); netz.update()
netz.polygons.foreach_set('use_smooth', [True] * len(netz.polygons))
neu = bpy.data.objects.new('Bratfleisch', netz)
sz = bpy.data.scenes.new('bratfleisch')
bpy.context.window.scene = sz
sz.collection.objects.link(neu)
neu.select_set(True); bpy.context.view_layer.objects.active = neu
bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.mesh.remove_doubles(threshold=0.0005); bpy.ops.mesh.normals_make_consistent(inside=False); bpy.ops.object.mode_set(mode='OBJECT')
ziel = os.path.join(OUT, 'bratfleisch.glb')
bpy.ops.export_scene.gltf(filepath=ziel, export_format='GLB', use_selection=True, use_active_scene=True, export_yup=True, export_materials='NONE')
print('FERTIG bratfleisch: %d Flächen, %s cm, %d Bytes' % (len(netz.polygons), [round(x * 100, 1) for x in neu.dimensions], os.path.getsize(ziel)))

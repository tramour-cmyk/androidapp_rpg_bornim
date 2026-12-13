# Cäsar 12.12. (Teil B, aus Zacharias' cff486b in v3/held3.py): UV-Kugeln mit fester Flaechenreihenfolge. Blender 5.2 legt UV-Kugeln
# (bmesh.ops.create_uvsphere, bpy.ops.mesh.primitive_uv_sphere_add) je Lauf mit anderer Reihenfolge der Flaechen an, die Ecken bleiben
# gleich (Zacharias: drei Laeufe, drei Pruefsummen; Wuerfel, Zylinder, Ikosaeder gleich). Daran wichen UV-Abwicklung, Kleid, Gewichte
# und Bilder ab (Wache W bis 6,3 cm). Alle Bauskripte nehmen Kugeln nur von hier; die Textwache in godot/tests sperrt direkte Aufrufe.
# Einbinden (Blender laeuft mit -I, das Skriptverzeichnis steht nicht im Pfad), in jedem Skript gleich:
#   def _uvk():
#       import importlib.util as u, os
#       for d in (os.path.dirname(os.path.abspath(__file__)), os.path.dirname(os.path.dirname(os.path.abspath(__file__)))):
#           p = os.path.join(d, 'uvkugel.py')
#           if os.path.exists(p): s = u.spec_from_file_location('uvkugel', p); m = u.module_from_spec(s); s.loader.exec_module(m); return m
#       raise SystemExit('uvkugel.py fehlt neben ' + __file__)
# Wer ein Skript in einen Wegwerfordner kopiert (goblin.py), kopiert uvkugel.py mit.
import bmesh
import bpy


def kugel_fest(quelle, ziel):
    """quelle: BMesh mit der Kugel, ziel: leere, frische BMesh (Reihenfolge folgt dem Speicher der BMesh, darum nichts loeschen).
    Je Flaeche ab der kleinsten Ecke, Umlauf wie gebaut, Flaechen nach ihren Ecken sortiert; UV, Material, Glaettung bleiben."""
    uv = quelle.loops.layers.uv.active
    quelle.verts.index_update()
    fl = []
    for f in quelle.faces:
        ls = list(f.loops); k = min(range(len(ls)), key=lambda i: ls[i].vert.index); ls = ls[k:] + ls[:k]
        fl.append((tuple(l.vert.index for l in ls), [tuple(l[uv].uv) for l in ls] if uv else None, f.material_index, f.smooth))
    fl.sort(key=lambda x: x[0])
    vs_ = [ziel.verts.new(v.co) for v in quelle.verts]
    zuv = ziel.loops.layers.uv.new('UVMap') if uv else None
    for vs, uvs, mi, sm in fl:
        f = ziel.faces.new([vs_[i] for i in vs]); f.material_index = mi; f.smooth = sm
        if zuv:
            for l, u in zip(f.loops, uvs): l[zuv].uv = u
    return vs_


def uvkugel(bm, **kw):
    """statt bmesh.ops.create_uvsphere(bm, **kw); nur in eine leere BMesh. Rueckgabe wie dort: {'verts': [...]}"""
    if len(bm.verts): raise SystemExit('uvkugel: nur in leere BMesh')
    q = bmesh.new(); bmesh.ops.create_uvsphere(q, **kw)
    vs_ = kugel_fest(q, bm); q.free(); return {'verts': vs_}


def uvkugel_obj(**kw):
    """statt bpy.ops.mesh.primitive_uv_sphere_add(**kw); das neue Objekt ist danach aktiv wie dort"""
    r = bpy.ops.mesh.primitive_uv_sphere_add(**kw)
    me = bpy.context.active_object.data
    q = bmesh.new(); q.from_mesh(me); z = bmesh.new(); kugel_fest(q, z); q.free(); z.to_mesh(me); z.free(); me.update()
    return r

# Cäsar 12.12. (Teil B, UV-Kugel-Plan): Blender-Probe, meldend (godot.yml nach „Blender als Python-Modul“). Baut jede Kugelgroesse, die
# die Bauskripte nutzen, ueber uvkugel.py und zum Vergleich roh; je Kugel eine Pruefsumme ueber Ecken, Flaechen und UV. Zwei Laeufe als
# eigene Prozesse (die Unbestaendigkeit zeigt sich nur zwischen Prozessen):
#   bl/bin/python -I tools/blender348/uvkugel_probe.py > a.txt; bl/bin/python -I tools/blender348/uvkugel_probe.py > b.txt
#   bl/bin/python -I tools/blender348/uvkugel_probe.py --vergleich a.txt b.txt
# uvkugel muss in beiden Laeufen gleich sein (sonst Zeile FEHLER); roh darf abweichen (Zeile ROH, nur Auskunft).
import hashlib, os, sys


def summe(me):
    h = hashlib.sha256()
    for v in me.vertices: h.update(('%.6f %.6f %.6f;' % tuple(v.co)).encode())
    for p in me.polygons: h.update((' '.join(map(str, p.vertices)) + ';').encode())
    if me.uv_layers:
        for l in me.uv_layers.active.data: h.update(('%.6f %.6f;' % tuple(l.uv)).encode())
    return h.hexdigest()[:16]


def bauen():
    import bpy, bmesh
    import importlib.util as u
    s = u.spec_from_file_location('uvkugel', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'uvkugel.py'))
    UVK = u.module_from_spec(s); s.loader.exec_module(UVK)
    groessen = [(16, 10), (40, 24), (28, 18), (24, 12), (16, 8), (14, 8), (20, 10), (12, 8), (8, 6), (14, 10), (8, 5), (14, 9), (6, 4)]   # Prüfer 13.12.: goblin-Vorgaben
    for us, vs in groessen:
        for art in ('uvkugel', 'roh'):
            bm = bmesh.new()
            (UVK.uvkugel if art == 'uvkugel' else bmesh.ops.create_uvsphere)(bm, u_segments=us, v_segments=vs, radius=1.0)
            me = bpy.data.meshes.new('k'); bm.to_mesh(me); bm.free()
            print('KUGEL bm', art, us, vs, summe(me))
        for art in ('uvkugel', 'roh'):
            bpy.ops.wm.read_factory_settings(use_empty=True)
            (UVK.uvkugel_obj if art == 'uvkugel' else bpy.ops.mesh.primitive_uv_sphere_add)(radius=1, segments=us, ring_count=vs)
            print('KUGEL obj', art, us, vs, summe(bpy.context.active_object.data))


def vergleich(a, b):
    za = {l.rsplit(' ', 1)[0]: l.rsplit(' ', 1)[1] for l in open(a) if l.startswith('KUGEL')}
    zb = {l.rsplit(' ', 1)[0]: l.rsplit(' ', 1)[1] for l in open(b) if l.startswith('KUGEL')}
    fehler = 0
    for k in sorted(za):
        if za[k] == zb.get(k): continue
        if ' uvkugel ' in k: fehler += 1; print('FEHLER', k, za[k].strip(), zb.get(k, 'fehlt').strip())
        else: print('ROH', k, 'je Lauf anders')
    print('UVKUGELPROBE %d Kugeln, davon %d aus uvkugel, %d uvkugel ungleich' % (len(za), sum(' uvkugel ' in k for k in za), fehler))
    return 1 if fehler or not za else 0


if __name__ == '__main__':
    sys.exit(vergleich(sys.argv[2], sys.argv[3]) if sys.argv[1:2] == ['--vergleich'] else bauen())

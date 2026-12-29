# Kettenhemd des Wachsoldaten, Hose (siehe kettenhemd.py): das neue Hemd ist kürzer als das alte, die alte Hose (held3.py, Schale mit
# Loch unter dem Hemd) ließe das Becken offen. Hier entsteht die geschlossene Hose aus dem Leib des fertig gebauten Modells
# (Leib_BECKEN und Leib_OBERSCHENKEL verschweißt, wenige Millimeter nach außen, an den Knien bis in den Stiefel verlängert), mit Statur
# und Gewichten des Leibs. Bauweise von Gemini (C:\Bornim\ergebnisse\kettenhemd: build_v4_beckenkappe.py für den Mann,
# build_wache_w_step23.py Stufe 2 für die Frau; vom Chef am Bild angenommen), hier eine Fassung für beide, die Zahlen je Modell
# in kettenhemd.json. Ausgabe: nur Kleid_LEGS als eigene Datei, eingesetzt von kettenhemd.py. Die Farbe kommt aus einem Fleck im Bild
# des Modells (uv_fleck, je Modell gemessen und hier geprüft).
#   HELD=<held_WACHE_W.glb> AUS=<kappe.glb> MODELL=WACHE_W [BILD=<Held des Menschen, für Volksmodelle>] bl/bin/python -I kettenhemd_kappe.py
#   (oder blender -b -P …)
import bpy
import bmesh
import json
import math
import os
import sys
import tempfile
import numpy as np
from mathutils import Vector
from mathutils.kdtree import KDTree

HIER = os.path.dirname(os.path.abspath(__file__))
MODELL = os.environ['MODELL']
W = json.load(open(os.path.join(HIER, 'kettenhemd.json'), encoding='utf-8'))['modelle'][MODELL]
U0, U1, V0, V1 = W['uv_fleck']
OBEN = W['kappe_oben_z']
AB_UNTEN, AB_OBEN = W['abstand_m']
ACHSE_X, ACHSE_Y = W['achse']
WADE_X, WADE_Y = W['wade']
GLATT = W['glatt']
KNOCHEN = {"pelvis", "spine_01", "thigh_l", "thigh_r", "calf_l", "calf_r"}


def clamp(v, a, b):
    return max(a, min(b, v))


def smoothstep(e0, e1, x):
    if abs(e1 - e0) < 1e-8:
        return 1.0 if x >= e1 else 0.0
    t = clamp((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def fleck(img):
    """der Fleck samt 6 Bildpunkten Rand (kleinere Bildstufen) darf nirgends dunkel sein"""
    arr = np.array(img.pixels[:], dtype=np.float32).reshape(img.size[1], img.size[0], 4)
    h, w = img.size[1], img.size[0]
    x0 = max(0, int((U0 - 6.0 / w) * (w - 1)))
    x1 = min(w, int((U1 + 6.0 / w) * (w - 1)))
    y0 = max(0, int((V0 - 6.0 / h) * (h - 1)))
    y1 = min(h, int((V1 + 6.0 / h) * (h - 1)))
    patch = arr[y0:y1, x0:x1, :3]
    mn = patch.min((0, 1))
    mu = patch.mean((0, 1))
    assert mn.min() > W['uv_fleck_dunkel'], "Fleck im Bild des Modells trifft Dunkles: %s" % mn
    weit = max(abs(float(a) - b) for a, b in zip(mu, W['hose_farbe']))
    assert weit <= W['farbe_abstand'], "Fleck im Bild des Modells hat nicht die Farbe der Hose (%s statt %s): uv_fleck neu messen" % (mu, W['hose_farbe'])
    return [round(float(c), 4) for c in mu]


def bild_vom_menschen():
    """Volksmodelle tragen die Bilder der Kleidung nicht selbst (held-klassen.json „bilder_von“): das Bild der Hose aus dem Modell
    des Menschen (BILD), nur um den Fleck zu prüfen"""
    pfad = os.environ.get('BILD', '')
    if not pfad:
        return None
    sys.path.insert(0, HIER)
    import kettenhemd
    g = kettenhemd.Glb(pfad)
    netz = g.j['meshes'][g.j['nodes'][g.knoten('Kleid_LEGS')]['mesh']]
    stoff = g.j['materials'][netz['primitives'][0]['material']]
    bild = g.j['images'][g.j['textures'][stoff['pbrMetallicRoughness']['baseColorTexture']['index']]['source']]
    ziel = os.path.join(tempfile.mkdtemp(), 'bild.png')
    open(ziel, 'wb').write(g.bv[bild['bufferView']])
    return bpy.data.images.load(ziel)


def kappe(arm, legs, becken, schenkel, bone_names):
    stoff = legs.data.materials[0]
    img = next((n.image for n in stoff.node_tree.nodes if n.type == "TEX_IMAGE" and n.image is not None), None)
    if img is None:
        img = bild_vom_menschen()
    assert img is not None, "Kleid_LEGS ohne Bild"
    farbe = fleck(img)

    # Gewichte und Statur des Leibs je Ecke
    n_b = len(bone_names)
    b_idx = {n: i for i, n in enumerate(bone_names)}
    src_pts, src_W, src_s, src_k = [], [], [], []
    for src in (becken, schenkel):
        mw = src.matrix_world
        me = src.data
        gn = {vg.index: b_idx.get(vg.name, -1) for vg in src.vertex_groups}
        kb = me.shape_keys.key_blocks if me.shape_keys else {}
        sb, ss, sk = kb.get("Basis"), kb.get("statur_schlank"), kb.get("statur_kraeftig")
        for v in me.vertices:
            src_pts.append(mw @ v.co)
            row = np.zeros(n_b, dtype=np.float32)
            for g in v.groups:
                j = gn.get(g.group, -1)
                if j >= 0:
                    row[j] += g.weight
            if row.sum() > 1e-6:
                row /= row.sum()
            src_W.append(row)
            src_s.append((mw.to_3x3() @ (ss.data[v.index].co - sb.data[v.index].co)) if (ss and sb) else Vector())
            src_k.append((mw.to_3x3() @ (sk.data[v.index].co - sb.data[v.index].co)) if (sk and sb) else Vector())
    kd = KDTree(len(src_pts))
    for i, p in enumerate(src_pts):
        kd.insert(p, i)
    kd.balance()
    src_W = np.array(src_W, dtype=np.float32)

    # Becken und Oberschenkel in ein Netz, Naht verschweißt, oben unter dem Gürtel abgeschnitten
    bm = bmesh.new()
    for src in (becken, schenkel):
        bm_t = bmesh.new()
        bm_t.from_mesh(src.data)
        bm_t.transform(src.matrix_world)
        vmap = {v.index: bm.verts.new(v.co) for v in bm_t.verts}
        for f in bm_t.faces:
            try:
                bm.faces.new([vmap[v.index] for v in f.verts])
            except ValueError:
                pass
        bm_t.free()
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=0.001)
    bm.faces.ensure_lookup_table()
    weg = [f for f in bm.faces if f.calc_center_median().z > OBEN]
    if weg:
        bmesh.ops.delete(bm, geom=weg, context="FACES")
    weg = [v for v in bm.verts if not v.link_faces]
    if weg:
        bmesh.ops.delete(bm, geom=weg, context="VERTS")
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.faces.ensure_lookup_table()
    aussen = 0.0
    for f in bm.faces:
        c = f.calc_center_median()
        cx = (ACHSE_X if c.x >= 0.0 else -ACHSE_X) if c.z < W['achse_ab_z'] else 0.0
        radial = Vector((c.x - cx, c.y - ACHSE_Y, 0.0))
        if radial.length > 0.005:
            aussen += f.normal.dot(radial.normalized())
    if aussen < 0.0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)

    bm.verts.index_update()
    bm.verts.ensure_lookup_table()
    bm.normal_update()
    marke = bm.verts.layers.int.new("orig_id")
    ruhe_tbl, norm_tbl = [], []
    for i, v in enumerate(bm.verts):
        v[marke] = i
        ruhe_tbl.append(v.co.copy())
        norm_tbl.append(v.normal.copy())

    # nach außen, oben weniger (unter dem Hemd); zwischen den Schenkeln kaum, die Seiten dürfen die Mitte nicht kreuzen
    iz, ix = W['innen_z'], W['innen_x']
    for v in bm.verts:
        p = ruhe_tbl[v[marke]]
        n = norm_tbl[v[marke]]
        ab = AB_UNTEN + (AB_OBEN - AB_UNTEN) * smoothstep(W['abstand_z'][0], W['abstand_z'][1], p.z)
        if p.z < iz and abs(p.x) < ix:
            ab *= (0.45 + 0.55 * smoothstep(W['innen_weich'][0], W['innen_weich'][1], abs(p.x)))
        neu = p + n * ab
        if p.z < iz:
            if p.x > 0.0015 and neu.x < 0.001:
                neu.x = 0.001
            elif p.x < -0.0015 and neu.x > -0.001:
                neu.x = -0.001
        v.co = neu

    # Falte im Schritt einmal glätten (Ränder bleiben)
    bm.edges.ensure_lookup_table()
    rand = set()
    for e in bm.edges:
        if e.is_boundary:
            rand.add(e.verts[0][marke])
            rand.add(e.verts[1][marke])
    bm.normal_update()
    schritt = [v for v in bm.verts if v[marke] not in rand and W['schritt_z'][0] <= ruhe_tbl[v[marke]].z <= W['schritt_z'][1]]
    if schritt:
        bmesh.ops.smooth_vert(bm, verts=schritt, factor=0.20, use_axis_x=True, use_axis_y=True, use_axis_z=True)

    # beide Knieränder zweimal stiefel_m entlang der Wade in den Stiefel
    bm.edges.ensure_lookup_table()
    knie_l = [e for e in bm.edges if e.is_boundary and all(v.co.z < W['knie_z'] and v.co.x > 0.0 for v in e.verts)]
    knie_r = [e for e in bm.edges if e.is_boundary and all(v.co.z < W['knie_z'] and v.co.x < 0.0 for v in e.verts)]
    for seite, bn, kanten in ((-1, "calf_l", knie_l), (-2, "calf_r", knie_r)):
        if not kanten:
            continue
        b = arm.data.bones[bn]
        richtung = (arm.matrix_world @ b.tail_local - arm.matrix_world @ b.head_local).normalized()
        cx = WADE_X if bn == "calf_l" else -WADE_X
        r1 = bmesh.ops.extrude_edge_only(bm, edges=kanten)
        e1 = [g for g in r1["geom"] if isinstance(g, bmesh.types.BMEdge)]
        for nv in [g for g in r1["geom"] if isinstance(g, bmesh.types.BMVert)]:
            nv.co = nv.co + richtung * W['stiefel_m']
            nv.co.x = cx + (nv.co.x - cx) * 0.94
            nv.co.y = (WADE_Y + 0.011) + (nv.co.y - (WADE_Y + 0.011)) * 0.94
            nv[marke] = seite
        r2 = bmesh.ops.extrude_edge_only(bm, edges=e1)
        for nv in [g for g in r2["geom"] if isinstance(g, bmesh.types.BMVert)]:
            nv.co = nv.co + richtung * W['stiefel_m']
            nv.co.x = cx + (nv.co.x - cx) * 0.88
            nv.co.y = (WADE_Y + 0.022) + (nv.co.y - (WADE_Y + 0.022)) * 0.88
            nv[marke] = seite

    bm.verts.index_update()
    bm.verts.ensure_lookup_table()
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    wade = {}
    ruhe = [None] * len(bm.verts)
    for v in bm.verts:
        oi = v[marke]
        if oi < 0:
            wade[v.index] = "calf_l" if oi == -1 else "calf_r"
            ruhe[v.index] = v.co.copy()
        else:
            ruhe[v.index] = ruhe_tbl[oi]
    bm.verts.layers.int.remove(marke)

    # dicht: keine Kante mit mehr als zwei Flächen, genau die Ränder Bund und zwei Knie
    mehrfach = sum(1 for e in bm.edges if len(e.link_faces) > 2)
    gesehen, raender = set(), []
    for e in [e for e in bm.edges if e.is_boundary]:
        if e.index in gesehen:
            continue
        st = [e]
        gesehen.add(e.index)
        vs = set()
        while st:
            ce = st.pop()
            for v in ce.verts:
                vs.add(v)
                for ne in v.link_edges:
                    if ne.is_boundary and ne.index not in gesehen:
                        gesehen.add(ne.index)
                        st.append(ne)
        raender.append((len(vs), round(min(v.co.x for v in vs), 3), round(max(v.co.x for v in vs), 3),
                        round(min(v.co.z for v in vs), 3), round(max(v.co.z for v in vs), 3)))
    raender.sort(key=lambda r: -r[4])
    assert mehrfach == 0, "Hose nicht dicht: %d Kanten mit mehr als zwei Flächen" % mehrfach
    assert len(raender) == W['raender'], "Hose: %d Ränder erwartet, %d: %s" % (W['raender'], len(raender), raender)

    uv0 = bm.loops.layers.uv.new("UVMap")
    uv1 = bm.loops.layers.uv.new("UVMap.001")
    col = bm.loops.layers.color.new("Color")
    for f in bm.faces:
        f.smooth = True
        for lp in f.loops:
            co = lp.vert.co
            u_n = 0.5 + 0.45 * math.sin(math.atan2(co.y - ACHSE_Y, co.x))
            v_n = clamp((co.z - W['uv_unten_z']) / (OBEN - W['uv_unten_z']), 0.0, 1.0)
            lp[uv0].uv = (U0 + (U1 - U0) * u_n, V0 + (V1 - V0) * v_n)
            lp[uv1].uv = (0.0, 0.0)
            lp[col] = (1.0, 1.0, 1.0, 1.0)

    me = bpy.data.meshes.new("Kleid_LEGS_Mesh")
    bm.to_mesh(me)
    bm.free()
    ca = me.color_attributes.get("Color")
    if ca and ca.data_type != "BYTE_COLOR":
        vals = np.empty(len(ca.data) * 4, dtype=np.float32)
        ca.data.foreach_get("color", vals)
        me.color_attributes.remove(ca)
        ca = me.color_attributes.new("Color", "BYTE_COLOR", "CORNER")
        ca.data.foreach_set("color", vals)
    me.color_attributes.active_color = me.color_attributes.get("Color")
    me.color_attributes.render_color_index = 0

    # Gewichte und Statur von der nächsten Ecke des Leibs; die Verlängerung ganz an der Wade; in der Hüftfalte geglättet
    G = np.zeros((len(me.vertices), n_b), dtype=np.float32)
    ds, dk = [], []
    for vi, p in enumerate(ruhe):
        if vi in wade:
            G[vi, b_idx[wade[vi]]] = 1.0
            ds.append(Vector())
            dk.append(Vector())
        else:
            _, idx, _ = kd.find(p)
            G[vi] = src_W[idx]
            ds.append(src_s[idx])
            dk.append(src_k[idx])
    erlaubt = np.array([bn in KNOCHEN for bn in bone_names], dtype=bool)

    def norm(g):
        g = g * erlaubt[None, :]
        s = g.sum(1, keepdims=True)
        return np.where(s > 1e-6, g / np.maximum(s, 1e-6), 0.0)
    G = norm(G)
    nachbarn = [[] for _ in range(len(me.vertices))]
    for e in me.edges:
        nachbarn[e.vertices[0]].append(e.vertices[1])
        nachbarn[e.vertices[1]].append(e.vertices[0])
    hoehe = [(ruhe[vi].z if GLATT['z_aus'] == 'ruhe' else me.vertices[vi].co.z) for vi in range(len(me.vertices))]
    for _ in range(GLATT['runden']):
        G2 = G.copy()
        for vi in range(len(me.vertices)):
            if vi in wade or not nachbarn[vi] or not (GLATT['z'][0] <= hoehe[vi] <= GLATT['z'][1]):
                continue
            G2[vi] = (1.0 - GLATT['anteil']) * G[vi] + GLATT['anteil'] * G[nachbarn[vi]].mean(0)
        G = norm(G2)

    me.materials.append(stoff)
    legs.data = me
    legs.vertex_groups.clear()
    gruppen = {}
    for vi in range(len(me.vertices)):
        row = G[vi]
        top = np.argsort(row)[::-1][:4]
        vals = [(int(j), float(row[j])) for j in top if row[j] > 1e-4]
        tot = sum(w for _, w in vals)
        if tot <= 1e-6:
            vals = [(b_idx["pelvis"], 1.0)]
            tot = 1.0
        for j, w in vals:
            bn = bone_names[j]
            if bn not in gruppen:
                gruppen[bn] = legs.vertex_groups.new(name=bn)
            gruppen[bn].add([vi], w / tot, "REPLACE")
    legs.shape_key_add(name="Basis", from_mix=False)
    ks = legs.shape_key_add(name="statur_schlank", from_mix=False)
    kk = legs.shape_key_add(name="statur_kraeftig", from_mix=False)
    mwi = legs.matrix_world.inverted().to_3x3()
    for vi in range(len(me.vertices)):
        ks.data[vi].co = me.vertices[vi].co + (mwi @ ds[vi])
        kk.data[vi].co = me.vertices[vi].co + (mwi @ dk[vi])
    legs.active_shape_key_index = 0
    for kb in legs.data.shape_keys.key_blocks:
        kb.value = 0.0
    return {"ecken": len(me.vertices), "dreiecke": sum(len(p.vertices) - 2 for p in me.polygons), "raender": raender, "fleck_rgb": farbe}


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.environ['HELD'])
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    legs = bpy.data.objects["Kleid_LEGS"]
    d = kappe(arm, legs, bpy.data.objects["Leib_BECKEN"], bpy.data.objects["Leib_OBERSCHENKEL"], [b.name for b in arm.data.bones])
    bpy.ops.object.select_all(action="DESELECT")
    arm.select_set(True)
    legs.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.environ['AUS'], export_format="GLB", use_selection=True, export_animations=False,
                              export_apply=False, export_skins=True, export_morph=True, export_morph_normal=True,
                              export_vertex_color="ACTIVE")
    print("KETTENHEMD Kappe %s: %s" % (MODELL, json.dumps(d)))


if __name__ == "__main__":
    main()

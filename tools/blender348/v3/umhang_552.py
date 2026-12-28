# Rücken-Umhang 552 (Eigenbau, 0 €; Vorarbeit Gemini 24.12., Einbau Bello 28.12.): baut je Völkerkörper (5 Völker x M/W) das
# Umhangnetz Cape_Ruecken, Cape_Kragen, Cape_Spange_L/R samt Knochenketten cape_{l,m,r}_01..04 unter spine_03.
# Die Geometrie ist ganz gerechnet (Gitter, Falten, Kragen, Spangen); der gebaute Held (held_<Tracht>.bin) wird nur vermessen
# (Rücken, Hüfte, Schulterlinie). In die Ausgabe gehen allein der Umhang, spine_03 als Wurzel und die Umhangknochen: kein Netz und
# kein Gerüst des Kaufkörpers. Ausgabe: <AUS>/umhang_<Tracht>.bin (glb) und <AUS>/umhang.json (Maße je Körper für heldfigur.gd).
# Aufruf: blender -b -P tools/blender348/v3/umhang_552.py -- <godot/daten mit held_*.bin> <AUS> [Tracht …]
import sys
import bpy
import bmesh
import json
import math
import os
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

_ARGS = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
BAU_DATEN = _ARGS[0]
ASSETS = _ARGS[1]
NUR = _ARGS[2:]
META = {}
os.makedirs(ASSETS, exist_ok=True)

# Schnitt (Bello 28.12.): Breite oben in Schulterbreiten (Oberarmgelenk), Zuwachs bis zur Klemme, Umgriff, Falten, Kragen
W_TOP = float(os.environ.get("UMHANG_W_TOP", 0.90))
W_MID = float(os.environ.get("UMHANG_W_MID", 0.005))
WRAP_TOP = float(os.environ.get("UMHANG_WRAP", 0.020))
WRAP_BIS = 0.45
FALTEN = 5.0
FALTE_OBEN = 0.35
FALTE_TIEF = 1.6
SCHULTER_AB_MAX = 0.06
KRAGEN_H = 0.024
UV_OBEN = 0.885

# je Tracht des Helden ein Umhang (50: fünf Trachten, fünf Völker, zwei Geschlechter): Robe, Kapuze des Jägerkinds und Kutte tragen
# anders auf als das Kettenhemd; mit einem Umhang je Körper stach das Tuch dort bis 5 cm in die Kleidung (umhang_552 --trachten)
import json as _json
MODELS = [(k, "held_%s.bin" % k) for k in _json.load(open(os.path.join(BAU_DATEN, "held-klassen.json"), encoding="utf-8"))["trachten"]]

# der alte Umhang der Tracht zählt nicht; die Kleidung darunter (…_unter_CLOAK) bleibt mit dem neuen Umhang sichtbar und zählt
VOLL_VERMESSEN = ("ROBE", "KLOSTER")   # Trachten, deren Kleid ohne unter_CLOAK vermessen wird (build_for_model)
EXCLUDED_EXACT = {"Kleid_CLOAK", "Hauer", "Icosphere", "Leib_HAND", "Leib_FUSS"}


def is_body_cloth_mesh(name):
    if name in EXCLUDED_EXACT:
        return False
    nl = name.lower()
    if any(k in nl for k in ("eye", "brow", "hair", "haar", "bart", "beard", "regular")):
        return False
    return True


def build_for_model(key, fn):
    path = os.path.join(BAU_DATEN, fn)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=path)

    objs = list(bpy.context.scene.objects)
    arm = next(o for o in objs if o.type == "ARMATURE")
    all_meshes = [o for o in objs if o.type == "MESH"]
    body_meshes = [o for o in all_meshes if is_body_cloth_mesh(o.name)]
    # Die Roben (v8c2) liegen in der Datei mit unter_CLOAK = 1 (unter dem alten Umhang eingezogen), der Import übernimmt das. Mit
    # dem Rücken-Umhang trägt der Held die Kleidung ganz (heldfigur.gd kleide: kein unter_CLOAK); eingezogen vermessen saß der
    # Umhang an der Kapuzenwulst der Robe zu eng (Bauserver 28.12.: Zauberlehrling im Stehen 91 Ecken im Kleid)
    # Nur die Roben: die übrigen Umhänge sind eingezogen vermessen, so abgenommen und im Test grün, sie bleiben Byte für Byte
    for o in body_meshes if any(t in key for t in VOLL_VERMESSEN) else []:
        kb = o.data.shape_keys.key_blocks.get("unter_CLOAK") if o.data.shape_keys else None
        if kb: kb.value = 0.0

    # Build BVH of visible clothed torso/hips/legs/arms in rest pose
    deps = bpy.context.evaluated_depsgraph_get()
    verts, faces = [], []
    for m in body_meshes:
        bm_tmp = bmesh.new()
        bm_tmp.from_object(m, deps)
        bm_tmp.transform(m.matrix_world)
        b0 = len(verts)
        for v in bm_tmp.verts:
            verts.append(v.co.copy())
        for f in bm_tmp.faces:
            faces.append([b0 + v.index for v in f.verts])
        bm_tmp.free()
    bvh = BVHTree.FromPolygons(verts, faces)

    def b_world(bname):
        return arm.matrix_world @ arm.data.bones[bname].head_local

    foot_b = arm.data.bones.get("foot_l")
    ball_b = arm.data.bones.get("ball_l")
    back_sign = +1.0 if (foot_b and ball_b and b_world("foot_l").y > b_world("ball_l").y) else -1.0

    neck_pos = b_world("neck_01")
    s3_pos = b_world("spine_03")
    s2_pos = b_world("spine_02")
    pelvis_pos = b_world("pelvis")
    calf_pos = b_world("calf_l")
    ua_x = abs(b_world("upperarm_l").x)

    torso_h = max(0.25, neck_pos.z - pelvis_pos.z)
    torso_s = torso_h / 0.5714
    w_s = ua_x / 0.1919

    # Measure clothed back & hip width from BVH
    def clothed_back_coord(x, z, fallback_d):
        loc, _, _, _ = bvh.ray_cast(Vector((x, back_sign * 1.50, z)), Vector((0.0, -back_sign, 0.0)), 2.50)
        return loc.y * back_sign if loc is not None else fallback_d

    def clothed_side_x(side_sign, y_val, z):
        loc, _, _, _ = bvh.ray_cast(Vector((side_sign * 1.20, y_val, z)), Vector((-side_sign, 0.0, 0.0)), 2.00)
        return abs(loc.x) if loc is not None else 0.0

    hip_half_w = 0.0
    for zz in (pelvis_pos.z - 0.06 * torso_s, pelvis_pos.z, pelvis_pos.z + 0.06 * torso_s):
        for yy in (0.0, back_sign * 0.04, back_sign * 0.08):
            for sgn in (-1.0, +1.0):
                hip_half_w = max(hip_half_w, clothed_side_x(sgn, yy, zz))

    Z_TOP = min(neck_pos.z - 0.005 * torso_s, s3_pos.z + 0.168 * torso_s)
    Z_CLAMP = s3_pos.z + 0.055 * torso_s
    # Mid-calf / just below knee proportional to calf height (clears boots/calves during Hieb lunge)
    Z_BOTTOM = max(calf_pos.z * 0.98, 0.18)

    HALF_W_TOP = ua_x * W_TOP
    # Keep Z_CLAMP narrow inside upperarm/shoulder line so arm backswing in Hieb clears the cloak,
    # then flare cleanly below Z_CLAMP to drape over hips and lower legs.
    HALF_W_MID = HALF_W_TOP + W_MID * w_s
    HALF_W_BOT = max(HALF_W_MID + 0.125 * max(w_s, torso_s * 0.88), hip_half_w + 0.068)

    CLEARANCE_TOP = 0.020 * max(0.80, min(1.25, torso_s))
    CLEARANCE_WAIST = 0.024 * max(0.82, min(1.25, torso_s))
    THICKNESS = 0.008 * max(0.75, min(1.15, (torso_s + w_s) * 0.5))
    NX, NZ = 40, 32
    PLEAT_AMP = 0.020 * max(0.75, min(1.20, w_s))
    GS = max(0.68, min(1.20, (torso_s + w_s) * 0.5))

    # Spine back profile across cloak width
    spine_profile = {}
    for iz in range(NZ + 1):
        tz = iz / NZ
        z = Z_TOP + (Z_BOTTOM - Z_TOP) * tz
        if z >= Z_CLAMP:
            t_up = (Z_TOP - z) / max(0.01, Z_TOP - Z_CLAMP)
            hw = HALF_W_TOP + (HALF_W_MID - HALF_W_TOP) * (t_up ** 0.85)
        else:
            t_low = (Z_CLAMP - z) / max(0.01, Z_CLAMP - Z_BOTTOM)
            hw = HALF_W_MID + (HALF_W_BOT - HALF_W_MID) * (t_low ** 0.9)
        ds = []
        for f_x in (-0.85, -0.55, -0.25, 0.0, 0.25, 0.55, 0.85):
            loc, _, _, _ = bvh.ray_cast(Vector((f_x * hw, back_sign * 1.50, z)), Vector((0.0, -back_sign, 0.0)), 2.50)
            if loc is not None:
                ds.append(loc.y * back_sign)
        spine_profile[iz] = max(ds) if ds else 0.13 * w_s

    max_upper_d = max(
        spine_profile[iz]
        for iz in range(NZ + 1)
        if (Z_TOP - 0.22 * torso_s) <= (Z_TOP + (Z_BOTTOM - Z_TOP) * (iz / NZ)) <= Z_TOP
    )
    max_hip_d = max(
        spine_profile[iz]
        for iz in range(NZ + 1)
        if (pelvis_pos.z - 0.16 * torso_s) <= (Z_TOP + (Z_BOTTOM - Z_TOP) * (iz / NZ)) <= (pelvis_pos.z + 0.16 * torso_s)
    )

    upper_base = max_upper_d + CLEARANCE_TOP
    hip_base = max(upper_base, max_hip_d + CLEARANCE_WAIST)
    center_d_curve = []
    for iz in range(NZ + 1):
        tz = iz / NZ
        z = Z_TOP + (Z_BOTTOM - Z_TOP) * tz
        in_hip = (pelvis_pos.z - 0.18 * torso_s) <= z <= (pelvis_pos.z + 0.18 * torso_s)
        belt_pad = CLEARANCE_WAIST if in_hip else CLEARANCE_TOP
        if z >= pelvis_pos.z:
            t_env = (Z_TOP - z) / max(0.01, Z_TOP - pelvis_pos.z)
            env_d = upper_base + (hip_base - upper_base) * (t_env ** 1.2)
            raw_d = max(spine_profile[iz] + belt_pad, env_d)
        else:
            t_below = (pelvis_pos.z - z) / max(0.05, pelvis_pos.z - Z_BOTTOM)
            raw_d = max(spine_profile[iz] + CLEARANCE_TOP, hip_base - 0.008 * torso_s * t_below)
        center_d_curve.append(raw_d)

    for iz in range(1, NZ + 1):
        z = Z_TOP + (Z_BOTTOM - Z_TOP) * (iz / NZ)
        if z >= pelvis_pos.z:
            center_d_curve[iz] = max(center_d_curve[iz], center_d_curve[iz - 1] - 0.0012)
    for _ in range(10):
        sm = center_d_curve[:]
        for iz in range(1, NZ):
            sm[iz] = 0.25 * center_d_curve[iz - 1] + 0.50 * center_d_curve[iz] + 0.25 * center_d_curve[iz + 1]
        center_d_curve = sm
    for iz in range(NZ + 1):
        z = Z_TOP + (Z_BOTTOM - Z_TOP) * (iz / NZ)
        min_req = spine_profile[iz] + (CLEARANCE_WAIST if (pelvis_pos.z - 0.16 * torso_s) <= z <= (pelvis_pos.z + 0.18 * torso_s) else CLEARANCE_TOP)
        center_d_curve[iz] = max(center_d_curve[iz], min_req)
    for _ in range(3):
        sm = center_d_curve[:]
        for iz in range(1, NZ):
            sm[iz] = 0.25 * center_d_curve[iz - 1] + 0.50 * center_d_curve[iz] + 0.25 * center_d_curve[iz + 1]
        center_d_curve = sm

    # Schulterlinie: Höhe der Kleidung von oben, knapp vor der Rückenfläche; die Oberkante sinkt von der Mitte so weit wie die Schulter
    def schulter_z(x):
        y = back_sign * (clothed_back_coord(x, Z_TOP - 0.03 * torso_s, max_upper_d) - 0.035 * GS)
        loc, _, _, _ = bvh.ray_cast(Vector((x, y, Z_TOP + 0.40)), Vector((0.0, 0.0, -1.0)), 0.80)
        return loc.z if loc is not None else Z_TOP
    _sz0 = max(schulter_z(0.06 * w_s), schulter_z(-0.06 * w_s))
    def schulter_ab(x):
        return max(0.0, min(SCHULTER_AB_MAX * torso_s, _sz0 - schulter_z(x))) * min(1.0, abs(x) / max(0.01, HALF_W_TOP)) ** 1.5

    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.new("UVMap")
    grid = []
    for iz in range(NZ + 1):
        tz = iz / NZ
        z = Z_TOP + (Z_BOTTOM - Z_TOP) * tz
        if z >= Z_CLAMP:
            t_up = (Z_TOP - z) / max(0.01, Z_TOP - Z_CLAMP)
            half_w = HALF_W_TOP + (HALF_W_MID - HALF_W_TOP) * (t_up ** 0.85)
        else:
            t_low = (Z_CLAMP - z) / max(0.01, Z_CLAMP - Z_BOTTOM)
            half_w = HALF_W_MID + (HALF_W_BOT - HALF_W_MID) * (t_low ** 0.9)

        base_d = center_d_curve[iz]
        row = []
        for ix in range(NX + 1):
            tx = ix / NX
            sx = (tx - 0.5) * 2.0
            x = sx * half_w
            # Bello 28.12. („flaches Brett quer über dem Rücken … an den Schultern ansetzen und wie schwerer Stoff fallen“): oben legt
            # sich das Tuch um den Rücken zu den Schultern (WRAP_TOP, läuft bis WRAP_BIS aus), die Oberkante folgt der Schulterlinie
            # (schulter_ab), die Falten sind am Kragen gerafft (FALTEN, schon oben sichtbar) und stehen nur nach außen (kein Durchstich)
            oben = max(0.0, 1.0 - tz / WRAP_BIS) ** 1.5
            wrap_forward = (sx * sx) * GS * (0.015 * (1.0 - 0.60 * tz) + WRAP_TOP * oben)
            pleat_fade = FALTE_OBEN + (1.0 - FALTE_OBEN) * min(1.0, tz / 0.55) ** 1.2
            pleat = (0.5 - 0.5 * math.cos(sx * math.pi * FALTEN)) * FALTE_TIEF * PLEAT_AMP * pleat_fade
            z_hem = -0.032 * torso_s * (1.0 - sx * sx) * (tz ** 2.0)
            z_shoulder = -schulter_ab(x) * ((1.0 - tz) ** 2.5)
            z_collar = -0.008 * torso_s * (1.0 - sx * sx) * ((1.0 - tz) ** 4.0)

            d = base_d - wrap_forward + pleat
            zz = z + z_hem + z_collar + z_shoulder

            # Strict per-vertex clearance over clothed back/hips/calves so rest pose has 0 penetrations
            bd = max(clothed_back_coord(x + ox, zz + oz, -1.0) for ox, oz in ((0.0, 0.0), (0.008, 0.0), (-0.008, 0.0), (0.0, 0.008), (0.0, -0.008)))
            if bd > -0.5:
                req_c = CLEARANCE_WAIST if (pelvis_pos.z - 0.16 * torso_s) <= zz <= (pelvis_pos.z + 0.18 * torso_s) else CLEARANCE_TOP
                d = max(d, bd + req_c)

            v = bm.verts.new(Vector((x, back_sign * d, zz)))
            row.append((v, tx, (1.0 - tz) * UV_OBEN))   # ohne den Lederstreifen oben im Bild: der gehört nur dem Kragen (sonst ein dunkles Brett quer)
        grid.append(row)

    bm.verts.ensure_lookup_table()
    # Outward normal (+back_sign * Y) so Solidify offset=+1.0 extrudes OUTWARD (+Y), keeping grid as inner boundary
    for iz in range(NZ):
        for ix in range(NX):
            v00, u00, w00 = grid[iz][ix]
            v10, u10, w10 = grid[iz][ix + 1]
            v11, u11, w11 = grid[iz + 1][ix + 1]
            v01, u01, w01 = grid[iz + 1][ix]
            if back_sign > 0:
                f = bm.faces.new((v00, v10, v11, v01))
                uvs = [(u00, w00), (u10, w10), (u11, w11), (u01, w01)]
            else:
                f = bm.faces.new((v00, v01, v11, v10))
                uvs = [(u00, w00), (u01, w01), (u11, w11), (u10, w10)]
            f.smooth = True
            for loop, uv in zip(f.loops, uvs):
                loop[uv_layer].uv = uv

    # Rolled collar yoke
    collar_h = KRAGEN_H * torso_s
    collar_bm = bmesh.new()
    collar_uv = collar_bm.loops.layers.uv.new("UVMap")
    c_rows = []
    for ir, (dz, d_out) in enumerate(((collar_h, 0.004 * GS), (collar_h * 0.85, 0.016 * GS), (collar_h * 0.45, 0.022 * GS), (collar_h * 0.10, 0.018 * GS), (-collar_h * 0.15, 0.008 * GS))):
        r = []
        for ix in range(NX + 1):
            tx = ix / NX
            sx = (tx - 0.5) * 2.0
            base_v = grid[0][ix][0].co
            co = Vector((base_v.x * (1.02 if ir >= 3 else 0.99), base_v.y + back_sign * d_out, base_v.z + dz - 0.012 * torso_s * (sx * sx)))
            r.append((collar_bm.verts.new(co), tx, 0.93 + 0.015 * (4 - ir)))
        c_rows.append(r)
    for ir in range(4):
        for ix in range(NX):
            v00, u00, w00 = c_rows[ir][ix]
            v10, u10, w10 = c_rows[ir][ix + 1]
            v11, u11, w11 = c_rows[ir + 1][ix + 1]
            v01, u01, w01 = c_rows[ir + 1][ix]
            if back_sign > 0:
                f = collar_bm.faces.new((v00, v10, v11, v01))
                uvs = [(u00, w00), (u10, w10), (u11, w11), (u01, w01)]
            else:
                f = collar_bm.faces.new((v00, v01, v11, v10))
                uvs = [(u00, w00), (u01, w01), (u11, w11), (u10, w10)]
            f.smooth = True
            for loop, uv in zip(f.loops, uvs):
                loop[collar_uv].uv = uv

    cape_mesh = bpy.data.meshes.new("Cape_Ruecken_Mesh")
    bm.to_mesh(cape_mesh)
    bm.free()
    cape_obj = bpy.data.objects.new("Cape_Ruecken", cape_mesh)
    bpy.context.collection.objects.link(cape_obj)

    collar_mesh = bpy.data.meshes.new("Cape_Kragen_Mesh")
    collar_bm.to_mesh(collar_mesh)
    collar_bm.free()
    collar_obj = bpy.data.objects.new("Cape_Kragen", collar_mesh)
    bpy.context.collection.objects.link(collar_obj)

    for o in (cape_obj, collar_obj):
        sol = o.modifiers.new("Solidify", "SOLIDIFY")
        sol.thickness = THICKNESS if o == cape_obj else 0.011 * GS
        sol.offset = 1.0
        sol.use_rim = True

    clasp_objs = []
    for side_x in (-HALF_W_TOP * 0.78, +HALF_W_TOP * 0.78):
        bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=0.015 * GS, depth=0.014 * GS)
        cl = bpy.context.active_object
        cl.name = f"Cape_Spange_{'L' if side_x > 0 else 'R'}"
        by = clothed_back_coord(side_x, Z_TOP, max_upper_d)
        cl.location = (side_x, back_sign * max(by + CLEARANCE_TOP + 0.018 * GS, center_d_curve[0] + 0.014 * GS), Z_TOP - 0.016 * torso_s)
        cl.rotation_euler = (math.radians(90.0), 0.0, 0.0)
        clasp_objs.append(cl)

    # 3 x 4 SpringBone chains parented to spine_03
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm.data.edit_bones
    parent_spine = eb["spine_03"]
    N_SEG = 4
    chains = {
        "l": (+HALF_W_TOP * 0.94, +HALF_W_BOT * 0.78),
        "m": (0.0, 0.0),
        "r": (-HALF_W_TOP * 0.94, -HALF_W_BOT * 0.78),
    }
    chain_z = [Z_CLAMP - (Z_CLAMP - Z_BOTTOM) * (i / N_SEG) for i in range(N_SEG + 1)]
    chain_bones = {}
    for side, (x_top, x_bot) in chains.items():
        prev = parent_spine
        names = []
        for seg in range(N_SEG):
            bname = f"cape_{side}_0{seg + 1}"
            b = eb.new(bname)
            t0, t1 = seg / N_SEG, (seg + 1) / N_SEG
            z0, z1 = chain_z[seg], chain_z[seg + 1]
            iz0 = min(NZ, max(0, int(round((Z_TOP - z0) / (Z_TOP - Z_BOTTOM) * NZ))))
            iz1 = min(NZ, max(0, int(round((Z_TOP - z1) / (Z_TOP - Z_BOTTOM) * NZ))))
            b.head = Vector((x_top + (x_bot - x_top) * t0, back_sign * center_d_curve[iz0], z0))
            b.tail = Vector((x_top + (x_bot - x_top) * t1, back_sign * center_d_curve[iz1], z1))
            b.parent = prev
            b.use_connect = (seg > 0)
            b.use_deform = True
            prev = b
            names.append(bname)
        chain_bones[side] = names
    bpy.ops.object.mode_set(mode="OBJECT")

    # Skin cape_obj
    cape_obj.parent = arm
    cape_obj.matrix_parent_inverse = arm.matrix_world.inverted()
    arm_mod = cape_obj.modifiers.new("Armature", "ARMATURE")
    arm_mod.object = arm
    vg_spine = cape_obj.vertex_groups.new(name="spine_03")
    vg_map = {n: cape_obj.vertex_groups.new(name=n) for names in chain_bones.values() for n in names}
    seg_centers = [0.5 * (chain_z[i] + chain_z[i + 1]) for i in range(N_SEG)]
    anchors = [Z_TOP] + seg_centers

    for v in cape_obj.data.vertices:
        x, z = v.co.x, v.co.z
        if z >= Z_CLAMP:
            vg_spine.add([v.index], 1.0, "REPLACE")
            continue
        tz_low = max(0.0, min(1.0, (Z_CLAMP - z) / max(0.01, Z_CLAMP - Z_BOTTOM)))
        cx_side = (HALF_W_TOP * 0.94) + (HALF_W_BOT * 0.78 - HALF_W_TOP * 0.94) * tz_low
        spread = max(0.11, 0.30 * max(w_s, HALF_W_BOT / 0.28))
        w_l = max(0.0, 1.0 - abs(x - (+cx_side)) / spread) ** 1.3
        w_m = max(0.0, 1.0 - abs(x - 0.0) / (spread * 0.92)) ** 1.3
        w_r = max(0.0, 1.0 - abs(x - (-cx_side)) / spread) ** 1.3
        s_lr = max(1e-6, w_l + w_m + w_r)
        w_l /= s_lr
        w_m /= s_lr
        w_r /= s_lr
        vw_all = [0.0] * (N_SEG + 1)
        if z >= anchors[1]:
            u = (Z_CLAMP - z) / max(0.01, Z_CLAMP - anchors[1])
            u = u * u * (3.0 - 2.0 * u)
            vw_all[0] = 1.0 - u
            vw_all[1] = u
        elif z <= anchors[-1]:
            vw_all[-1] = 1.0
        else:
            for k in range(1, N_SEG):
                if anchors[k] >= z >= anchors[k + 1]:
                    u = (anchors[k] - z) / max(0.01, anchors[k] - anchors[k + 1])
                    u = u * u * (3.0 - 2.0 * u)
                    vw_all[k] = 1.0 - u
                    vw_all[k + 1] = u
                    break
        if vw_all[0] > 0.001:
            vg_spine.add([v.index], vw_all[0], "REPLACE")
        for side, sw in (("l", w_l), ("m", w_m), ("r", w_r)):
            for seg_idx in range(N_SEG):
                wt = sw * vw_all[seg_idx + 1]
                if wt > 0.001:
                    vg_map[f"cape_{side}_0{seg_idx + 1}"].add([v.index], wt, "REPLACE")

    for o in [collar_obj] + clasp_objs:
        o.parent = arm
        o.matrix_parent_inverse = arm.matrix_world.inverted()
        am = o.modifiers.new("Armature", "ARMATURE")
        am.object = arm
        vg = o.vertex_groups.new(name="spine_03")
        vg.add([v.index for v in o.data.vertices], 1.0, "REPLACE")

    for o in (cape_obj, collar_obj):
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier="Solidify")

    # nur spine_03 und die Umhangknochen bleiben (kein Gerüst des Kaufkörpers in der Datei)
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    for b in list(arm.data.edit_bones):
        if b.name != "spine_03" and not b.name.startswith("cape_"):
            arm.data.edit_bones.remove(b)
    bpy.ops.object.mode_set(mode="OBJECT")

    tris = sum(len(p.vertices) - 2 for o in [cape_obj, collar_obj] + clasp_objs for p in o.data.polygons)
    out_glb = os.path.join(ASSETS, f"umhang_{key}.glb")   # Godot lädt es als .bin (Export-Filter figuren/*.bin)
    bpy.ops.object.select_all(action="DESELECT")
    arm.select_set(True)
    for o in [cape_obj, collar_obj] + clasp_objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.export_scene.gltf(
        filepath=out_glb,
        export_format="GLB",
        use_selection=True,
        export_apply=False,
        export_skins=True,
        export_materials="NONE",
        export_yup=True,
    )

    meta = {
        "key": key,
        "z_top": round(Z_TOP, 4),
        "z_clamp": round(Z_CLAMP, 4),
        "z_bottom": round(Z_BOTTOM, 4),
        "half_w_top": round(HALF_W_TOP, 4),
        "half_w_mid": round(HALF_W_MID, 4),
        "half_w_bot": round(HALF_W_BOT, 4),
        "hip_half_w": round(hip_half_w, 4),
        "max_upper_d": round(max_upper_d, 4),
        "max_hip_d": round(max_hip_d, 4),
        "hip_plane_z": round(-back_sign * (max_hip_d - 0.055 * torso_s), 4),
        "torso_s": round(torso_s, 4),
        "w_s": round(w_s, 4),
        "gs": round(GS, 4),
        "seg_len": round((Z_CLAMP - Z_BOTTOM) / N_SEG, 4),
        "tris": tris,
        "bones": [b.name for b in arm.data.bones],
    }
    os.replace(out_glb, os.path.join(ASSETS, f"umhang_{key}.bin"))
    META[key] = meta
    print(f"BUILT {key}: tris={tris} Z=[{Z_BOTTOM:.3f}..{Z_TOP:.3f}] W=[{HALF_W_TOP:.3f}->{HALF_W_BOT:.3f}] hip_w={hip_half_w:.3f}")


if __name__ == "__main__":
    for key, fn in MODELS:
        if NUR and key not in NUR:
            continue
        build_for_model(key, fn)
    if not NUR:
        with open(os.path.join(ASSETS, "umhang_masse.json"), "w", encoding="utf-8") as f:
            json.dump(META, f, indent=1, sort_keys=True)
    print("ALL_BUILT", len(META))

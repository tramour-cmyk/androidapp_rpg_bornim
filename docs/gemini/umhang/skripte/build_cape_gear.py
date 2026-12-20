import bpy
import bmesh
import json
import math
import os
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

OUT_DIR = os.environ.get("PROBE_UMHANG_DIR", r"C:\Bornim\probe_umhang")
OUTFIT_DIR = os.path.join(OUT_DIR, "src", "outfit")
GODOT_DIR = os.path.join(OUT_DIR, "godot_test")

VARIANT = os.environ.get("VARIANT", "reise")
OUT_GLB = os.environ.get("OUT_GLB", os.path.join(GODOT_DIR, f"var_{VARIANT}_gear.glb"))
OUT_GLB_EIGEN = os.environ.get("OUT_GLB_EIGEN", "")
OUT_JSON = os.environ.get("OUT_JSON", os.path.join(GODOT_DIR, f"var_{VARIANT}_gear.json"))

PRESETS = {
    "reise": {
        "z_bottom": 0.80,
        "w_top_mul": 0.90,
        "w_bot_add": 0.105,
        "pleat_amp": 0.015,
        "tattered": False,
        "hem_drop": 0.055,
        "collar_h": 0.028,
    },
    "wache": {
        "z_bottom": 0.48,
        "w_top_mul": 1.00,
        "w_bot_add": 0.145,
        "pleat_amp": 0.022,
        "tattered": False,
        "hem_drop": 0.032,
        "collar_h": 0.038,
    },
}
P = PRESETS[VARIANT]

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(OUTFIT_DIR, "Male_Ranger.gltf"))

objs = list(bpy.context.scene.objects)
arm = next(o for o in objs if o.type == "ARMATURE")
meshes = [o for o in objs if o.type == "MESH" and not o.name.startswith("Icosphere")]

deps = bpy.context.evaluated_depsgraph_get()
torso_verts, torso_faces = [], []
for m in meshes:
    ml = m.name.lower()
    if "head" in ml or "hood" in ml:
        continue
    bm_tmp = bmesh.new()
    bm_tmp.from_object(m, deps)
    bm_tmp.transform(m.matrix_world)
    base_i = len(torso_verts)
    for v in bm_tmp.verts:
        torso_verts.append(v.co.copy())
    for f in bm_tmp.faces:
        torso_faces.append([base_i + v.index for v in f.verts])
    bm_tmp.free()

bvh = BVHTree.FromPolygons(torso_verts, torso_faces)

foot_b = arm.data.bones.get("foot_l")
ball_b = arm.data.bones.get("ball_l")
back_sign = +1.0 if (foot_b and ball_b and (arm.matrix_world @ foot_b.head_local).y > (arm.matrix_world @ ball_b.head_local).y) else -1.0
front_sign = -back_sign

def b_world(bname):
    return arm.matrix_world @ arm.data.bones[bname].head_local

neck_pos = b_world("neck_01")
s3_pos = b_world("spine_03")
s2_pos = b_world("spine_02")
pelvis_pos = b_world("pelvis")
ua_x = abs(b_world("upperarm_l").x)

Z_TOP = min(neck_pos.z - 0.004, s3_pos.z + 0.168)
Z_CLAMP = s3_pos.z + 0.055
Z_BOTTOM = P["z_bottom"]
HALF_W_TOP = min(max(0.11, ua_x - 0.018), 0.168) * P["w_top_mul"]
HALF_W_MID = HALF_W_TOP + 0.048
HALF_W_BOT = HALF_W_TOP + P["w_bot_add"]
CLEARANCE_TOP = 0.025
THICKNESS = 0.008
NX, NZ = 26, 32
PLEAT_AMP = P["pleat_amp"]

def clothed_back_coord(x, z, fallback_d):
    loc, _, _, _ = bvh.ray_cast(Vector((x, back_sign * 1.30, z)), Vector((0.0, -back_sign, 0.0)), 2.20)
    return loc.y * back_sign if loc is not None else fallback_d

def clothed_front_coord(x, z, fallback_d=0.12):
    loc, _, _, _ = bvh.ray_cast(Vector((x, front_sign * 1.30, z)), Vector((0.0, -front_sign, 0.0)), 2.20)
    return loc.y * front_sign if loc is not None else fallback_d

def clothed_side_coord(side_sign, y_off, z, fallback_x=0.16):
    # side_sign: +1 (+X / links), -1 (-X / rechts)
    loc, _, _, _ = bvh.ray_cast(Vector((side_sign * 1.20, y_off, z)), Vector((-side_sign, 0.0, 0.0)), 2.00)
    return loc.x if loc is not None else side_sign * fallback_x

def skin_rigid(obj, bone_name):
    obj.parent = arm
    obj.matrix_parent_inverse = arm.matrix_world.inverted()
    am = obj.modifiers.new("Armature", "ARMATURE")
    am.object = arm
    vg = obj.vertex_groups.new(name=bone_name)
    vg.add([v.index for v in obj.data.vertices], 1.0, "REPLACE")

# ---------------- 1. CAPE (identisch zu build_cape_variant.py) ----------------
spine_profile = {}
for iz in range(NZ + 1):
    tz = iz / NZ
    z = Z_TOP + (Z_BOTTOM - Z_TOP) * tz
    ds = []
    for sx in (-HALF_W_TOP * 0.7, -HALF_W_TOP * 0.35, 0.0, HALF_W_TOP * 0.35, HALF_W_TOP * 0.7):
        loc, _, _, _ = bvh.ray_cast(Vector((sx, back_sign * 1.30, z)), Vector((0.0, -back_sign, 0.0)), 2.20)
        if loc is not None:
            ds.append(loc.y * back_sign)
    spine_profile[iz] = max(ds) if ds else 0.13

max_upper_d = max(spine_profile[iz] for iz in range(NZ + 1) if (Z_TOP - 0.22) <= (Z_TOP + (Z_BOTTOM - Z_TOP) * (iz / NZ)) <= Z_TOP)
max_hip_d = max(spine_profile[iz] for iz in range(NZ + 1) if (pelvis_pos.z - 0.16) <= (Z_TOP + (Z_BOTTOM - Z_TOP) * (iz / NZ)) <= (pelvis_pos.z + 0.16))

center_d_curve = []
for iz in range(NZ + 1):
    tz = iz / NZ
    z = Z_TOP + (Z_BOTTOM - Z_TOP) * tz
    belt_pad = 0.032 if (pelvis_pos.z - 0.16) <= z <= (pelvis_pos.z + 0.18) else 0.022
    raw_d = max(spine_profile[iz] + belt_pad, (max_upper_d + CLEARANCE_TOP) + 0.026 * (tz ** 1.1))
    center_d_curve.append(raw_d)
for iz in range(1, NZ + 1):
    center_d_curve[iz] = max(center_d_curve[iz], center_d_curve[iz - 1] - 0.0015)
for _ in range(10):
    sm = center_d_curve[:]
    for iz in range(1, NZ):
        sm[iz] = 0.25 * center_d_curve[iz - 1] + 0.50 * center_d_curve[iz] + 0.25 * center_d_curve[iz + 1]
    center_d_curve = sm
for iz in range(NZ + 1):
    z = Z_TOP + (Z_BOTTOM - Z_TOP) * (iz / NZ)
    min_req = spine_profile[iz] + (0.034 if (pelvis_pos.z - 0.16) <= z <= (pelvis_pos.z + 0.18) else 0.018)
    center_d_curve[iz] = max(center_d_curve[iz], min_req)
for _ in range(3):
    sm = center_d_curve[:]
    for iz in range(1, NZ):
        sm[iz] = 0.25 * center_d_curve[iz - 1] + 0.50 * center_d_curve[iz] + 0.25 * center_d_curve[iz + 1]
    center_d_curve = sm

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
        wrap_forward = (sx * sx) * (0.016 * (1.0 - 0.60 * tz))
        pleat_fade = max(0.0, (tz - 0.12) / 0.88) ** 1.1
        pleat = math.sin(sx * math.pi * 3.0) * PLEAT_AMP * pleat_fade
        z_hem = -P["hem_drop"] * (1.0 - sx * sx) * (tz ** 2.0)
        z_shoulder = -0.015 * (sx * sx) * ((1.0 - tz) ** 2.5)
        z_collar = -0.008 * (1.0 - sx * sx) * ((1.0 - tz) ** 4.0)
        d = base_d - wrap_forward + pleat
        zz = z + z_hem + z_collar + z_shoulder
        if iz <= 3:
            bd = clothed_back_coord(x, zz, spine_profile[iz])
            d = max(d, bd + CLEARANCE_TOP)
        row.append((bm.verts.new(Vector((x, back_sign * d, zz))), tx, 1.0 - tz))
    grid.append(row)

bm.verts.ensure_lookup_table()
for iz in range(NZ):
    for ix in range(NX):
        v00, u00, w00 = grid[iz][ix]
        v10, u10, w10 = grid[iz][ix + 1]
        v11, u11, w11 = grid[iz + 1][ix + 1]
        v01, u01, w01 = grid[iz + 1][ix]
        if back_sign > 0:
            f = bm.faces.new((v00, v01, v11, v10))
            uvs = [(u00, w00), (u01, w01), (u11, w11), (u10, w10)]
        else:
            f = bm.faces.new((v00, v10, v11, v01))
            uvs = [(u00, w00), (u10, w10), (u11, w11), (u01, w01)]
        f.smooth = True
        for loop, uv in zip(f.loops, uvs):
            loop[uv_layer].uv = uv

collar_h = P["collar_h"]
collar_bm = bmesh.new()
collar_uv = collar_bm.loops.layers.uv.new("UVMap")
c_rows = []
for ir, (dz, d_out) in enumerate(((collar_h, 0.008), (collar_h * 0.55, 0.022), (0.0, 0.014))):
    r = []
    for ix in range(NX + 1):
        tx = ix / NX
        sx = (tx - 0.5) * 2.0
        base_v = grid[0][ix][0].co
        co = Vector((base_v.x * (1.02 if ir == 2 else 0.99), base_v.y + back_sign * d_out, base_v.z + dz - 0.012 * (sx * sx)))
        r.append((collar_bm.verts.new(co), tx, 0.93 + 0.03 * (2 - ir)))
    c_rows.append(r)
for ir in range(2):
    for ix in range(NX):
        v00, u00, w00 = c_rows[ir][ix]
        v10, u10, w10 = c_rows[ir][ix + 1]
        v11, u11, w11 = c_rows[ir + 1][ix + 1]
        v01, u01, w01 = c_rows[ir + 1][ix]
        f = collar_bm.faces.new((v00, v01, v11, v10))
        f.smooth = True
        for loop, uv in zip(f.loops, [(u00, w00), (u01, w01), (u11, w11), (u10, w10)]):
            loop[collar_uv].uv = uv

cape_mesh = bpy.data.meshes.new("Cape_Ruecken_Mesh")
bm.to_mesh(cape_mesh); bm.free()
cape_obj = bpy.data.objects.new("Cape_Ruecken", cape_mesh)
bpy.context.collection.objects.link(cape_obj)

collar_mesh = bpy.data.meshes.new("Cape_Kragen_Mesh")
collar_bm.to_mesh(collar_mesh); collar_bm.free()
collar_obj = bpy.data.objects.new("Cape_Kragen", collar_mesh)
bpy.context.collection.objects.link(collar_obj)

for o in (cape_obj, collar_obj):
    sol = o.modifiers.new("Solidify", "SOLIDIFY")
    sol.thickness = THICKNESS if o == cape_obj else 0.011
    sol.offset = 1.0
    sol.use_rim = True

clasp_objs = []
for side_x in (-HALF_W_TOP * 0.78, +HALF_W_TOP * 0.78):
    bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=0.016, depth=0.014)
    cl = bpy.context.active_object
    cl.name = f"Cape_Spange_{'L' if side_x > 0 else 'R'}"
    by = clothed_back_coord(side_x, Z_TOP, max_upper_d)
    cl.location = (side_x, back_sign * (by + CLEARANCE_TOP + 0.020), Z_TOP - 0.018)
    cl.rotation_euler = (math.radians(90.0), 0.0, 0.0)
    clasp_objs.append(cl)

# SpringBone chains
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode="EDIT")
eb = arm.data.edit_bones
parent_spine = eb["spine_03"]
N_SEG = 4
chains = {"l": +HALF_W_TOP * 0.94, "m": 0.0, "r": -HALF_W_TOP * 0.94}
chain_z = [Z_CLAMP - (Z_CLAMP - Z_BOTTOM) * (i / N_SEG) for i in range(N_SEG + 1)]
chain_bones = {}
for side, x_top in chains.items():
    prev = parent_spine
    names = []
    for seg in range(N_SEG):
        bname = f"cape_{side}_0{seg + 1}"
        b = eb.new(bname)
        t0, t1 = seg / N_SEG, (seg + 1) / N_SEG
        z0, z1 = chain_z[seg], chain_z[seg + 1]
        iz0 = min(NZ, max(0, int(round((Z_TOP - z0) / (Z_TOP - Z_BOTTOM) * NZ))))
        iz1 = min(NZ, max(0, int(round((Z_TOP - z1) / (Z_TOP - Z_BOTTOM) * NZ))))
        b.head = Vector((x_top * (1.0 + 0.45 * t0), back_sign * center_d_curve[iz0], z0))
        b.tail = Vector((x_top * (1.0 + 0.45 * t1), back_sign * center_d_curve[iz1], z1))
        b.parent = prev
        b.use_connect = (seg > 0)
        b.use_deform = True
        prev = b
        names.append(bname)
    chain_bones[side] = names
bpy.ops.object.mode_set(mode="OBJECT")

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
    w_l = max(0.0, 1.0 - abs(x - (+HALF_W_TOP * 1.15)) / 0.28) ** 1.3
    w_m = max(0.0, 1.0 - abs(x - 0.0) / 0.26) ** 1.3
    w_r = max(0.0, 1.0 - abs(x - (-HALF_W_TOP * 1.15)) / 0.28) ** 1.3
    s_lr = max(1e-6, w_l + w_m + w_r)
    w_l /= s_lr; w_m /= s_lr; w_r /= s_lr
    vw_all = [0.0] * (N_SEG + 1)
    if z >= anchors[1]:
        u = (Z_CLAMP - z) / max(0.01, Z_CLAMP - anchors[1])
        u = u * u * (3.0 - 2.0 * u)
        vw_all[0] = 1.0 - u; vw_all[1] = u
    elif z <= anchors[-1]:
        vw_all[-1] = 1.0
    else:
        for k in range(1, N_SEG):
            if anchors[k] >= z >= anchors[k + 1]:
                u = (anchors[k] - z) / max(0.01, anchors[k] - anchors[k + 1])
                u = u * u * (3.0 - 2.0 * u)
                vw_all[k] = 1.0 - u; vw_all[k + 1] = u
                break
    if vw_all[0] > 0.001:
        vg_spine.add([v.index], vw_all[0], "REPLACE")
    for side, sw in (("l", w_l), ("m", w_m), ("r", w_r)):
        for seg_idx in range(N_SEG):
            wt = sw * vw_all[seg_idx + 1]
            if wt > 0.001:
                vg_map[f"cape_{side}_0{seg_idx + 1}"].add([v.index], wt, "REPLACE")

for o in [collar_obj] + clasp_objs:
    skin_rigid(o, "spine_03")

# ---------------- 2. BRUSTSCHLIESSE & LEDERRIEMEN VORNE (an spine_03) ----------------
gear_leather_objs = []
gear_bronze_objs = []

z_clasp_front = s3_pos.z + 0.095
y_front_mid = clothed_front_coord(0.0, z_clasp_front, 0.13)
clasp_center = Vector((0.0, front_sign * (y_front_mid + 0.024), z_clasp_front))

# Rundfibel (Ring)
bpy.ops.mesh.primitive_torus_add(
    major_segments=24, minor_segments=10,
    major_radius=0.032, minor_radius=0.007,
    location=clasp_center,
    rotation=(math.radians(90.0), 0.0, 0.0),
)
fibel_ring = bpy.context.active_object
fibel_ring.name = "Gear_Fibel_Ring"
gear_bronze_objs.append(fibel_ring)

# Fibel-Dorn / Mittelsteg (schräg für mittelalterlichen Look)
bpy.ops.mesh.primitive_cylinder_add(
    vertices=10, radius=0.0055, depth=0.072,
    location=(0.0, front_sign * (y_front_mid + 0.028), z_clasp_front),
    rotation=(0.0, math.radians(32.0), 0.0),
)
fibel_pin = bpy.context.active_object
fibel_pin.name = "Gear_Fibel_Dorn"
gear_bronze_objs.append(fibel_pin)

# 2 kleine Zierniete an den Schulteransätzen vorne
for side_s in (-1.0, +1.0):
    sx = side_s * (HALF_W_TOP * 0.78)
    sz = Z_TOP - 0.026
    yf = clothed_front_coord(sx, sz, 0.12)
    bpy.ops.mesh.primitive_cylinder_add(
        vertices=12, radius=0.014, depth=0.012,
        location=(sx, front_sign * (yf + 0.022), sz),
        rotation=(math.radians(90.0), 0.0, 0.0),
    )
    niet = bpy.context.active_object
    niet.name = f"Gear_SchulterNiet_{'L' if side_s > 0 else 'R'}"
    gear_bronze_objs.append(niet)

    # Lederriemen von Schulter-Niet zur Brust-Fibel (folgt der Brustkontur per Raycast!)
    rbm = bmesh.new()
    steps = 10
    half_w = 0.014
    prev_pair = None
    for i in range(steps + 1):
        t = i / steps
        px = sx * (1.0 - t)
        pz = sz * (1.0 - t) + z_clasp_front * t
        py_hit = clothed_front_coord(px, pz, y_front_mid)
        py = front_sign * (py_hit + 0.020)
        # leicht schmaler an der Fibel
        pw = half_w * (1.0 - 0.15 * t)
        p_top = Vector((px, py, pz + pw))
        p_bot = Vector((px, py, pz - pw))
        vt = rbm.verts.new(p_top)
        vb = rbm.verts.new(p_bot)
        if prev_pair is not None:
            f = rbm.faces.new((prev_pair[0], prev_pair[1], vb, vt))
            f.smooth = True
        prev_pair = (vt, vb)
    rmesh = bpy.data.meshes.new(f"Gear_Riemen_{'L' if side_s > 0 else 'R'}_Mesh")
    rbm.to_mesh(rmesh); rbm.free()
    robj = bpy.data.objects.new(f"Gear_Riemen_{'L' if side_s > 0 else 'R'}", rmesh)
    bpy.context.collection.objects.link(robj)
    sol = robj.modifiers.new("Solidify", "SOLIDIFY")
    sol.thickness = 0.006
    sol.offset = 1.0
    sol.use_rim = True
    bpy.context.view_layer.objects.active = robj
    bpy.ops.object.modifier_apply(modifier="Solidify")
    gear_leather_objs.append(robj)

# Kurzer Brust-Kettengurt / Lederquerband unter der Fibel (hält Umhang zusammen)
qbm = bmesh.new()
prev_p = None
for i in range(13):
    t = (i / 12.0 - 0.5) * 2.0
    px = t * (HALF_W_TOP * 0.72)
    pz = z_clasp_front - 0.055 + 0.015 * (t * t)
    py_hit = clothed_front_coord(px, pz, y_front_mid)
    py = front_sign * (py_hit + 0.020)
    vt = qbm.verts.new(Vector((px, py, pz + 0.011)))
    vb = qbm.verts.new(Vector((px, py, pz - 0.011)))
    if prev_p is not None:
        f = qbm.faces.new((prev_p[0], prev_p[1], vb, vt))
        f.smooth = True
    prev_p = (vt, vb)
qmesh = bpy.data.meshes.new("Gear_Brustband_Mesh")
qbm.to_mesh(qmesh); qbm.free()
qobj = bpy.data.objects.new("Gear_Brustband", qmesh)
bpy.context.collection.objects.link(qobj)
sol_q = qobj.modifiers.new("Solidify", "SOLIDIFY")
sol_q.thickness = 0.0055
sol_q.offset = 1.0
sol_q.use_rim = True
bpy.context.view_layer.objects.active = qobj
bpy.ops.object.modifier_apply(modifier="Solidify")
gear_leather_objs.append(qobj)

for o in gear_leather_objs + gear_bronze_objs:
    skin_rigid(o, "spine_03")

# ---------------- 3. GÜRTELTASCHE (rechts, -X) & TRINKSCHLAUCH (links, +X) an pelvis ----------------
belt_leather_objs = []
belt_bronze_objs = []
belt_cork_objs = []

z_belt = pelvis_pos.z + 0.065

# Rechte Hüfte (-X): Leder-Gürteltasche (höher & näher am Gürtel, damit die Hand beim Gehen frei vorbeischwingt!)
y_hip_r = front_sign * 0.055
x_hip_r = clothed_side_coord(-1.0, y_hip_r, z_belt - 0.005, 0.165)
pouch_pos = Vector((x_hip_r - 0.022, y_hip_r, z_belt - 0.008))

bpy.ops.mesh.primitive_cube_add(size=1.0, location=pouch_pos)
pouch = bpy.context.active_object
pouch.name = "Gear_Guerteltasche"
pouch.scale = (0.056, 0.125, 0.115)
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
bev = pouch.modifiers.new("Bevel", "BEVEL")
bev.width = 0.012; bev.segments = 2
bpy.ops.object.modifier_apply(modifier="Bevel")
pouch.rotation_euler = (0.0, math.radians(-8.0), math.radians(10.0 * front_sign))
belt_leather_objs.append(pouch)

# Taschendeckel / Klappe
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(pouch_pos.x - 0.010, pouch_pos.y, pouch_pos.z + 0.022))
flap = bpy.context.active_object
flap.name = "Gear_Taschenklappe"
flap.scale = (0.048, 0.132, 0.072)
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
bev_f = flap.modifiers.new("Bevel", "BEVEL")
bev_f.width = 0.010; bev_f.segments = 2
bpy.ops.object.modifier_apply(modifier="Bevel")
flap.rotation_euler = (0.0, math.radians(-10.0), math.radians(10.0 * front_sign))
belt_leather_objs.append(flap)

# Bronze-Schnalle / Knopf auf der Klappe
bpy.ops.mesh.primitive_cylinder_add(
    vertices=12, radius=0.012, depth=0.010,
    location=(pouch_pos.x - 0.036, pouch_pos.y, pouch_pos.z - 0.008),
    rotation=(0.0, math.radians(90.0), 0.0),
)
pbtn = bpy.context.active_object
pbtn.name = "Gear_Taschenknopf"
belt_bronze_objs.append(pbtn)

# Linke Hüfte (+X): Leder-Trinkschlauch / Feldflasche (etwas höher & sauber am Gürtel)
y_hip_l = front_sign * 0.055
x_hip_l = clothed_side_coord(+1.0, y_hip_l, z_belt - 0.015, 0.165)
flask_pos = Vector((x_hip_l + 0.028, y_hip_l, z_belt - 0.025))

bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=12, radius=0.068, location=flask_pos)
flask = bpy.context.active_object
flask.name = "Gear_Trinkschlauch"
flask.scale = (0.58, 0.98, 1.12)
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
flask.rotation_euler = (math.radians(8.0 * front_sign), math.radians(10.0), math.radians(-8.0 * front_sign))
belt_leather_objs.append(flask)

# Flaschenhals (Bronze-Fassung)
neck_pos_f = flask_pos + Vector((0.012, 0.006 * front_sign, 0.076))
bpy.ops.mesh.primitive_cylinder_add(
    vertices=12, radius=0.017, depth=0.028,
    location=neck_pos_f,
    rotation=(math.radians(8.0 * front_sign), math.radians(10.0), 0.0),
)
fneck = bpy.context.active_object
fneck.name = "Gear_Flaschenhals"
belt_bronze_objs.append(fneck)

# Korken / Holzstopfen
bpy.ops.mesh.primitive_cylinder_add(
    vertices=12, radius=0.014, depth=0.026,
    location=neck_pos_f + Vector((0.004, 0.003 * front_sign, 0.020)),
    rotation=(math.radians(8.0 * front_sign), math.radians(10.0), 0.0),
)
fcork = bpy.context.active_object
fcork.name = "Gear_Korken"
belt_cork_objs.append(fcork)

# Kurze Gürtelschlaufen beidseitig
for nm, pos in (("Gear_Schlaufe_R", pouch_pos + Vector((0.012, 0.0, 0.068))),
                ("Gear_Schlaufe_L", flask_pos + Vector((-0.015, 0.0, 0.082)))):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=pos)
    lp = bpy.context.active_object
    lp.name = nm
    lp.scale = (0.022, 0.032, 0.056)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    belt_leather_objs.append(lp)

for o in belt_leather_objs + belt_bronze_objs + belt_cork_objs:
    skin_rigid(o, "pelvis")

# Solidify auf Cape & Kragen anwenden
for o in (cape_obj, collar_obj):
    bpy.context.view_layer.objects.active = o
    bpy.ops.object.modifier_apply(modifier="Solidify")

# Metadaten
back_len = max(0.20, s3_pos.z - pelvis_pos.z)
sh_scale = max(0.75, min(1.05, back_len / 0.362))
sh_h = 0.60 * sh_scale
shield_top_y = min(Z_TOP - 0.012, s3_pos.z + 0.115)
meta = {
    "variant": f"{VARIANT}_gear",
    "z_top": round(Z_TOP, 4),
    "back_plane_z": round(-(max_upper_d - 0.020), 4),
    "hip_plane_z": round(-(max_hip_d - 0.055), 4),
    "shield_scale": round(sh_scale, 4),
    "shield_target_y": round(shield_top_y - 0.5 * sh_h, 4),
    "shield_target_z": round(-(max_upper_d + 0.068), 4),
}
with open(OUT_JSON, "w", encoding="utf-8") as f:
    json.dump(meta, f, indent=2)

bpy.ops.object.select_all(action="DESELECT")
arm.select_set(True)
all_exports = meshes + [cape_obj, collar_obj] + clasp_objs + gear_leather_objs + gear_bronze_objs + belt_leather_objs + belt_bronze_objs + belt_cork_objs
for o in all_exports:
    o.select_set(True)
bpy.context.view_layer.objects.active = arm
bpy.ops.export_scene.gltf(
    filepath=OUT_GLB,
    export_format="GLB",
    use_selection=True,
    export_apply=False,
    export_skins=True,
    export_yup=True,
)
print("EXPORTED GEAR VARIANT:", VARIANT, "->", OUT_GLB, "objects:", len(all_exports))

# Zweiter Export: nur eigene Teile + Geruest (keine Kauf-Meshes, keine Bilder)
if OUT_GLB_EIGEN:
    bpy.ops.object.select_all(action="DESELECT")
    arm.select_set(True)
    own_exports = [cape_obj, collar_obj] + clasp_objs + gear_leather_objs + gear_bronze_objs + belt_leather_objs + belt_bronze_objs + belt_cork_objs
    for o in own_exports:
        o.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.export_scene.gltf(
        filepath=OUT_GLB_EIGEN,
        export_format="GLB",
        use_selection=True,
        export_apply=False,
        export_skins=True,
        export_materials="NONE",
        export_yup=True,
    )
    print("EXPORTED GEAR EIGEN:", VARIANT, "->", OUT_GLB_EIGEN, "objects:", len(own_exports))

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

OUTFIT = os.environ.get("OUTFIT", "Male_Ranger.gltf")
SX = float(os.environ.get("SX", "1.0"))
SY = float(os.environ.get("SY", "1.0"))
SZ = float(os.environ.get("SZ", "1.0"))
OUT_GLB = os.environ.get("OUT_GLB", os.path.join(GODOT_DIR, "body_cape.glb"))
OUT_JSON = os.environ.get("OUT_JSON", os.path.join(GODOT_DIR, "body_cape.json"))

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(OUTFIT_DIR, OUTFIT))

objs = list(bpy.context.scene.objects)
arm = next(o for o in objs if o.type == "ARMATURE")
meshes = [o for o in objs if o.type == "MESH" and not o.name.startswith("Icosphere")]

# BAKE non-uniform race/build scaling directly into Armature bones + Mesh vertices
# so exported GLB has strictly unit scale (1, 1, 1) and orthonormal matrices in Godot!
if abs(SX - 1.0) > 1e-4 or abs(SY - 1.0) > 1e-4 or abs(SZ - 1.0) > 1e-4:
    S_mat = Matrix.Diagonal((SX, SY, SZ, 1.0))
    # Bake mesh vertex positions cleanly in world space
    for m in meshes:
        if m.parent == arm:
            mw_orig = m.matrix_world.copy()
            m.data.transform(S_mat @ mw_orig)
            m.matrix_world = Matrix.Identity(4)
        else:
            m.data.transform(S_mat)
        m.data.update()
    # Bake armature bone rest poses cleanly
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    for eb in arm.data.edit_bones:
        eb.head = S_mat @ eb.head
        eb.tail = S_mat @ eb.tail
    bpy.ops.object.mode_set(mode="OBJECT")
    arm.scale = (1.0, 1.0, 1.0)
    arm.location = (0.0, 0.0, 0.0)
    arm.rotation_euler = (0.0, 0.0, 0.0)
    bpy.context.view_layer.update()

# 1) Measure FULL character height (WITH head/hood!)
deps = bpy.context.evaluated_depsgraph_get()
full_zs = []
torso_verts = []
torso_faces = []
for m in meshes:
    bm_tmp = bmesh.new()
    bm_tmp.from_object(m, deps)
    bm_tmp.transform(m.matrix_world)
    for v in bm_tmp.verts:
        full_zs.append(v.co.z)
    ml = m.name.lower()
    if "head" not in ml and "hood" not in ml:
        base_i = len(torso_verts)
        for v in bm_tmp.verts:
            torso_verts.append(v.co.copy())
        for f in bm_tmp.faces:
            torso_faces.append([base_i + v.index for v in f.verts])
    bm_tmp.free()

char_h = max(full_zs) - min(full_zs)
bvh = BVHTree.FromPolygons(torso_verts, torso_faces)
print(f"CHAR {OUTFIT} baked_scale=({SX},{SY},{SZ}) FULL_H={char_h:.3f}")

# Detect back direction using foot vs ball
foot_b = arm.data.bones.get("foot_l")
ball_b = arm.data.bones.get("ball_l")
if foot_b and ball_b:
    fy = (arm.matrix_world @ foot_b.head_local).y
    by = (arm.matrix_world @ ball_b.head_local).y
    back_sign = +1.0 if fy > by else -1.0
else:
    back_sign = +1.0

def b_world(bname):
    return arm.matrix_world @ arm.data.bones[bname].head_local

neck_pos = b_world("neck_01")
s3_pos = b_world("spine_03")
pelvis_pos = b_world("pelvis")
ua_l_pos = b_world("upperarm_l")
ua_x = abs(ua_l_pos.x)
calf_pos = b_world("calf_l")

# Proportion-aware cape dimensions (collar strictly below neck/hood base!)
Z_TOP = min(neck_pos.z - 0.006 * SZ, s3_pos.z + 0.165 * SZ)
Z_CLAMP = s3_pos.z + 0.055 * SZ
Z_BOTTOM = calf_pos.z - 0.04 * SZ
HALF_W_TOP = min(max(0.11, ua_x - 0.018 * SX), 0.168 * (1.0 + 0.40 * (SX - 1.0)))
HALF_W_MID = HALF_W_TOP + 0.048 * SX
HALF_W_BOT = HALF_W_TOP + 0.135 * SX
CLEARANCE_TOP = 0.025 * SY
THICKNESS = 0.008 * min(SX, SZ)
NX, NZ = 22, 32
PLEAT_AMP = 0.018 * SY

def clothed_back_coord(x, z, fallback_d):
    origin = Vector((x, back_sign * 1.30, z))
    direction = Vector((0.0, -back_sign, 0.0))
    loc, _, _, _ = bvh.ray_cast(origin, direction, 2.20)
    if loc is not None:
        return loc.y * back_sign
    return fallback_d

spine_profile = {}
for iz in range(NZ + 1):
    tz = iz / NZ
    z = Z_TOP + (Z_BOTTOM - Z_TOP) * tz
    ds = []
    for sx in (-HALF_W_TOP * 0.7, -HALF_W_TOP * 0.35, 0.0, HALF_W_TOP * 0.35, HALF_W_TOP * 0.7):
        loc, _, _, _ = bvh.ray_cast(Vector((sx, back_sign * 1.30, z)), Vector((0.0, -back_sign, 0.0)), 2.20)
        if loc is not None:
            ds.append(loc.y * back_sign)
    spine_profile[iz] = max(ds) if ds else 0.13 * SY

max_upper_d = max(
    spine_profile[iz]
    for iz in range(NZ + 1)
    if (Z_TOP - 0.22 * SZ) <= (Z_TOP + (Z_BOTTOM - Z_TOP) * (iz / NZ)) <= Z_TOP
)
max_hip_d = max(
    spine_profile[iz]
    for iz in range(NZ + 1)
    if (pelvis_pos.z - 0.16 * SZ) <= (Z_TOP + (Z_BOTTOM - Z_TOP) * (iz / NZ)) <= (pelvis_pos.z + 0.16 * SZ)
)

center_d_curve = []
for iz in range(NZ + 1):
    tz = iz / NZ
    z = Z_TOP + (Z_BOTTOM - Z_TOP) * tz
    in_belt = (pelvis_pos.z - 0.16 * SZ) <= z <= (pelvis_pos.z + 0.18 * SZ)
    belt_pad = (0.032 if in_belt else 0.022) * SY
    raw_d = max(
        spine_profile[iz] + belt_pad,
        (max_upper_d + CLEARANCE_TOP) + 0.026 * SY * (tz ** 1.1)
    )
    center_d_curve.append(raw_d)

for iz in range(1, NZ + 1):
    center_d_curve[iz] = max(center_d_curve[iz], center_d_curve[iz - 1] - 0.0015 * SY)
for _ in range(10):
    sm = center_d_curve[:]
    for iz in range(1, NZ):
        sm[iz] = 0.25 * center_d_curve[iz - 1] + 0.50 * center_d_curve[iz] + 0.25 * center_d_curve[iz + 1]
    center_d_curve = sm
for iz in range(NZ + 1):
    z = Z_TOP + (Z_BOTTOM - Z_TOP) * (iz / NZ)
    in_belt = (pelvis_pos.z - 0.16 * SZ) <= z <= (pelvis_pos.z + 0.18 * SZ)
    min_req = spine_profile[iz] + ((0.034 if in_belt else 0.018) * SY)
    center_d_curve[iz] = max(center_d_curve[iz], min_req)
for _ in range(3):
    sm = center_d_curve[:]
    for iz in range(1, NZ):
        sm[iz] = 0.25 * center_d_curve[iz - 1] + 0.50 * center_d_curve[iz] + 0.25 * center_d_curve[iz + 1]
    center_d_curve = sm

# Build cape mesh directly in unit world/armature space (identity matrix!)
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
        wrap_strength = 0.016 * SY * (1.0 - 0.60 * tz)
        wrap_forward = (sx * sx) * wrap_strength
        pleat_fade = max(0.0, (tz - 0.14) / 0.86) ** 1.15
        pleat = math.sin(sx * math.pi * 3.0) * PLEAT_AMP * pleat_fade
        z_hem_drop = -0.028 * SZ * (1.0 - sx * sx) * (tz ** 2.0)
        z_shoulder = -0.014 * SZ * (sx * sx) * ((1.0 - tz) ** 2.5)
        z_collar = -0.008 * SZ * (1.0 - sx * sx) * ((1.0 - tz) ** 4.0)

        d = base_d - wrap_forward + pleat
        zz = z + z_hem_drop + z_collar + z_shoulder
        if iz <= 3:
            bd = clothed_back_coord(x, zz, spine_profile[iz])
            d = max(d, bd + CLEARANCE_TOP)

        v = bm.verts.new(Vector((x, back_sign * d, zz)))
        row.append((v, tx, 1.0 - tz))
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

cape_mesh = bpy.data.meshes.new("Cape_Ruecken_Mesh")
bm.to_mesh(cape_mesh)
bm.free()

cape_obj = bpy.data.objects.new("Cape_Ruecken", cape_mesh)
bpy.context.collection.objects.link(cape_obj)

solid = cape_obj.modifiers.new("Solidify", "SOLIDIFY")
solid.thickness = THICKNESS
solid.offset = 1.0
solid.use_rim = True

mat = bpy.data.materials.new("Mat_Cape_Wolle")
mat.use_nodes = True
mat.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.14, 0.11, 0.085, 1.0)
mat.node_tree.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.92
cape_obj.data.materials.append(mat)

# Add 3 × 4 SpringBone chains in baked unit space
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
        x0 = x_top * (1.0 + 0.45 * t0)
        x1 = x_top * (1.0 + 0.45 * t1)
        z0, z1 = chain_z[seg], chain_z[seg + 1]
        iz0 = min(NZ, max(0, int(round((Z_TOP - z0) / (Z_TOP - Z_BOTTOM) * NZ))))
        iz1 = min(NZ, max(0, int(round((Z_TOP - z1) / (Z_TOP - Z_BOTTOM) * NZ))))
        b.head = Vector((x0, back_sign * center_d_curve[iz0], z0))
        b.tail = Vector((x1, back_sign * center_d_curve[iz1], z1))
        b.parent = prev
        b.use_connect = (seg > 0)
        b.use_deform = True
        prev = b
        names.append(bname)
    chain_bones[side] = names

bpy.ops.object.mode_set(mode="OBJECT")

cape_obj.parent = arm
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
    w_l = max(0.0, 1.0 - abs(x - (+HALF_W_TOP * 1.15)) / (0.28 * SX)) ** 1.3
    w_m = max(0.0, 1.0 - abs(x - 0.0) / (0.26 * SX)) ** 1.3
    w_r = max(0.0, 1.0 - abs(x - (-HALF_W_TOP * 1.15)) / (0.28 * SX)) ** 1.3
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

bpy.context.view_layer.objects.active = cape_obj
bpy.ops.object.modifier_apply(modifier="Solidify")

# Shield sizing & placement (top edge strictly BELOW hood/collar, scaled to back height!)
back_len = max(0.20, s3_pos.z - pelvis_pos.z)
sh_scale = max(0.68, min(1.12, (back_len / 0.362)))
sh_h = 0.60 * sh_scale
shield_top_y = min(Z_TOP - 0.010 * SZ, s3_pos.z + 0.115 * SZ)
shield_center_y = shield_top_y - 0.5 * sh_h

meta = {
    "outfit": OUTFIT,
    "scale_baked": [SX, SY, SZ],
    "height_full": round(char_h, 4),
    "z_top": round(Z_TOP, 4),
    "back_plane_z": round(-(max_upper_d - 0.020 * SY), 4),
    "hip_plane_z": round(-(max_hip_d - 0.055 * SY), 4),
    "shield_scale": round(sh_scale, 4),
    "shield_height": round(sh_h, 4),
    "shield_target_y": round(shield_center_y, 4),
    "shield_target_z": round(-(max_upper_d + 0.062 * SY), 4),
    "pelvis_radius": round(0.16 * max(SX, SY), 4),
    "spine_radius": round(0.15 * max(SX, SY), 4),
    "leg_radius": round(0.10 * max(SX, SY), 4),
}
with open(OUT_JSON, "w", encoding="utf-8") as f:
    json.dump(meta, f, indent=2)
print("META:", json.dumps(meta))

bpy.ops.object.select_all(action="DESELECT")
arm.select_set(True)
for m in meshes:
    m.select_set(True)
cape_obj.select_set(True)
bpy.context.view_layer.objects.active = arm
bpy.ops.export_scene.gltf(
    filepath=OUT_GLB,
    export_format="GLB",
    use_selection=True,
    export_apply=False,
    export_skins=True,
    export_yup=True,
)
print("EXPORTED:", OUT_GLB)

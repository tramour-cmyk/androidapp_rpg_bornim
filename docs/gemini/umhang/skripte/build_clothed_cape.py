import bpy
import bmesh
import math
import os
from mathutils import Vector
from mathutils.bvhtree import BVHTree

OUT_DIR = os.environ.get("PROBE_UMHANG_DIR", r"C:\Bornim\probe_umhang")
OUTFIT_DIR = os.path.join(OUT_DIR, "src", "outfit")
GODOT_DIR = os.path.join(OUT_DIR, "godot_test")
os.makedirs(GODOT_DIR, exist_ok=True)

bpy.ops.wm.read_factory_settings(use_empty=True)

# Import clothed Ranger outfit (already includes base body or body parts on UE/Godot skeleton!)
bpy.ops.import_scene.gltf(filepath=os.path.join(OUTFIT_DIR, "Male_Ranger.gltf"))

ranger_objs = list(bpy.context.scene.objects)
arm = next(o for o in ranger_objs if o.type == "ARMATURE")
meshes = [o for o in ranger_objs if o.type == "MESH" and not o.name.startswith("Icosphere")]
print("RANGER ARM:", arm.name, "BONES:", len(arm.data.bones))
print("RANGER MESHES:", [(m.name, len(m.data.vertices), len(m.data.polygons)) for m in meshes])

# Check key bone positions to confirm orientation & heights
for bn in ("pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "upperarm_l", "upperarm_r", "thigh_l", "thigh_r"):
    b = arm.data.bones.get(bn)
    if b:
        h = arm.matrix_world @ b.head_local
        print(f"BONE {bn}: ({h.x:.3f}, {h.y:.3f}, {h.z:.3f})")

# Determine facing direction using foot/toe or spine_03 vs body vertices
# Import base body head/torso only if Ranger lacks full skin mesh
has_body = any("body" in m.name.lower() or "regular" in m.name.lower() or "head" in m.name.lower() for m in meshes)
if not has_body:
    print("Importing base body for completeness...")

# Build combined BVH of ALL clothed meshes in world space
deps = bpy.context.evaluated_depsgraph_get()
all_verts = []
all_faces = []
for m in meshes:
    bm_tmp = bmesh.new()
    bm_tmp.from_object(m, deps)
    bm_tmp.transform(m.matrix_world)
    base_i = len(all_verts)
    for v in bm_tmp.verts:
        all_verts.append(v.co.copy())
    for f in bm_tmp.faces:
        all_faces.append([base_i + v.index for v in f.verts])
    bm_tmp.free()

bvh = BVHTree.FromPolygons(all_verts, all_faces)

# Measure bounds and detect back axis (+Y vs -Y)
xs = [v.x for v in all_verts]
ys = [v.y for v in all_verts]
zs = [v.z for v in all_verts]
print(f"BOUNDS X:[{min(xs):.3f},{max(xs):.3f}] Y:[{min(ys):.3f},{max(ys):.3f}] Z:[{min(zs):.3f},{max(zs):.3f}]")

# Detect back direction using foot toes (toes point forward; heels are back!)
foot_b = arm.data.bones.get("foot_l")
ball_b = arm.data.bones.get("ball_l")
if foot_b and ball_b:
    fy = (arm.matrix_world @ foot_b.head_local).y
    by = (arm.matrix_world @ ball_b.head_local).y
    back_sign = +1.0 if fy > by else -1.0  # Back is opposite of toes
else:
    back_sign = +1.0
print("BACK_SIGN (+1 means +Y is back, -1 means -Y is back):", back_sign)

# Also check shoulder/neck heights dynamically from bones!
neck_z = (arm.matrix_world @ arm.data.bones["neck_01"].head_local).z
spine3_z = (arm.matrix_world @ arm.data.bones["spine_03"].head_local).z
ua_x = abs((arm.matrix_world @ arm.data.bones["upperarm_l"].head_local).x)

Z_TOP = neck_z + 0.015            # Just behind base of neck
Z_CLAMP = spine3_z + 0.075        # ~1.385: flexible right below shoulder blades (NO stiff 1/3 plank!)
Z_BOTTOM = 0.50                   # Hem height (mid-calf)
HALF_W_TOP = min(0.175, ua_x - 0.015)  # Always strictly inside upperarm joint!
HALF_W_MID = HALF_W_TOP + 0.055
HALF_W_BOT = HALF_W_TOP + 0.165
CLEARANCE_TOP = 0.018             # 1.8 cm outside upper back
THICKNESS = 0.008
NX = 22
NZ = 32
PLEAT_AMP = 0.020

def clothed_back_coord(x, z, fallback_y):
    origin = Vector((x, back_sign * 0.90, z))
    direction = Vector((0.0, -back_sign, 0.0))
    loc, norm, idx, dist = bvh.ray_cast(origin, direction, 1.40)
    if loc is not None:
        return loc.y * back_sign
    return fallback_y

# Measure back depth profile across center strip (along positive back distance)
spine_profile = {}
for iz in range(NZ + 1):
    tz = iz / NZ
    z = Z_TOP + (Z_BOTTOM - Z_TOP) * tz
    ds = []
    for sx in (-0.12, -0.06, 0.0, 0.06, 0.12):
        loc, _, _, _ = bvh.ray_cast(Vector((sx, back_sign * 0.90, z)), Vector((0.0, -back_sign, 0.0)), 1.40)
        if loc is not None:
            ds.append(loc.y * back_sign)
    spine_profile[iz] = max(ds) if ds else 0.13

max_upper_d = max(
    spine_profile[iz]
    for iz in range(NZ + 1)
    if (Z_TOP - 0.22) <= (Z_TOP + (Z_BOTTOM - Z_TOP) * (iz / NZ)) <= (Z_TOP - 0.02)
)
max_hip_d = max(
    spine_profile[iz]
    for iz in range(NZ + 1)
    if 0.78 <= (Z_TOP + (Z_BOTTOM - Z_TOP) * (iz / NZ)) <= 1.15
)
print(f"Z_TOP={Z_TOP:.3f} Z_CLAMP={Z_CLAMP:.3f} HALF_W_TOP={HALF_W_TOP:.3f} max_upper_d={max_upper_d:.3f} max_hip_d={max_hip_d:.3f}")

# Smooth natural drape profile (no 1/3 height kink, no awkward shelf off the back!)
# Measure full back envelope including belt skirt so the cape hangs cleanly over it
center_d_curve = []
for iz in range(NZ + 1):
    tz = iz / NZ
    z = Z_TOP + (Z_BOTTOM - Z_TOP) * tz
    # Hang naturally downward with just enough clearance for the protruding leather belt
    belt_pad = 0.032 if (0.78 <= z <= 1.15) else 0.024
    raw_d = max(
        spine_profile[iz] + belt_pad,
        (max_upper_d + CLEARANCE_TOP) + 0.030 * (tz ** 1.1)
    )
    center_d_curve.append(raw_d)

# Enforce smooth downward drape (never tuck inward sharply under the shoulder blades!)
for iz in range(1, NZ + 1):
    center_d_curve[iz] = max(center_d_curve[iz], center_d_curve[iz - 1] - 0.0015)

# Heavy Gaussian-like smoothing across 10 passes so the silhouette curves like real wool
for _ in range(10):
    sm = center_d_curve[:]
    for iz in range(1, NZ):
        sm[iz] = 0.25 * center_d_curve[iz - 1] + 0.50 * center_d_curve[iz] + 0.25 * center_d_curve[iz + 1]
    center_d_curve = sm

# Guarantee every row stays strictly behind the actual clothed back/belt surface
for iz in range(NZ + 1):
    z = Z_TOP + (Z_BOTTOM - Z_TOP) * (iz / NZ)
    min_req = spine_profile[iz] + (0.034 if 0.80 <= z <= 1.15 else 0.018)
    center_d_curve[iz] = max(center_d_curve[iz], min_req)

# One final gentle smooth pass so transitions are silky
for _ in range(3):
    sm = center_d_curve[:]
    for iz in range(1, NZ):
        sm[iz] = 0.25 * center_d_curve[iz - 1] + 0.50 * center_d_curve[iz] + 0.25 * center_d_curve[iz + 1]
    center_d_curve = sm

# Build cape mesh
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

        wrap_strength = 0.020 * (1.0 - 0.60 * tz)
        wrap_forward = (sx * sx) * wrap_strength
        pleat_fade = max(0.0, (tz - 0.14) / 0.86) ** 1.15
        pleat = math.sin(sx * math.pi * 3.0) * PLEAT_AMP * pleat_fade
        z_hem_drop = -0.035 * (1.0 - sx * sx) * (tz ** 2.0)
        z_shoulder = -0.016 * (sx * sx) * ((1.0 - tz) ** 2.5)
        z_collar = -0.008 * (1.0 - sx * sx) * ((1.0 - tz) ** 4.0)

        d = base_d - wrap_forward + pleat
        zz = z + z_hem_drop + z_collar + z_shoulder
        if iz <= 3:
            bd = clothed_back_coord(x, zz, spine_profile[iz])
            d = max(d, bd + CLEARANCE_TOP)

        v = bm.verts.new((x, back_sign * d, zz))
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
        else:
            f = bm.faces.new((v00, v10, v11, v01))
        f.smooth = True
        uvs = [(u00, w00), (u01, w01), (u11, w11), (u10, w10)] if back_sign > 0 else [(u00, w00), (u10, w10), (u11, w11), (u01, w01)]
        for loop, uv in zip(f.loops, uvs):
            loop[uv_layer].uv = uv

cape_mesh = bpy.data.meshes.new("Cape_Ruecken_Mesh")
bm.to_mesh(cape_mesh)
bm.free()

cape_obj = bpy.data.objects.new("Cape_Ruecken", cape_mesh)
bpy.context.collection.objects.link(cape_obj)

solid = cape_obj.modifiers.new("Solidify", "SOLIDIFY")
solid.thickness = THICKNESS
solid.offset = 1.0  # Grow outward away from body!
solid.use_rim = True

# Medieval dark weathered wool material (stands out nicely against Ranger outfit)
mat = bpy.data.materials.new("Mat_Cape_Wolle")
mat.use_nodes = True
bsdf = mat.node_tree.nodes["Principled BSDF"]
bsdf.inputs["Base Color"].default_value = (0.14, 0.11, 0.085, 1.0)
bsdf.inputs["Roughness"].default_value = 0.88
cape_obj.data.materials.append(mat)

# Add 3 SpringBone chains × 4 segments starting right below shoulder blades (smooth bend!)
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode="EDIT")
eb = arm.data.edit_bones
parent_spine = eb["spine_03"]

N_SEG = 4
chains = {"l": +0.165, "m": 0.0, "r": -0.165}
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

# Parent & skin cape (ZERO arm/leg weights!)
cape_obj.parent = arm
arm_mod = cape_obj.modifiers.new("Armature", "ARMATURE")
arm_mod.object = arm

vg_spine = cape_obj.vertex_groups.new(name="spine_03")
vg_map = {n: cape_obj.vertex_groups.new(name=n) for names in chain_bones.values() for n in names}

# Smooth vertical linear-blend across spine_03 -> seg 1 -> seg 2 -> seg 3 -> seg 4
seg_centers = [0.5 * (chain_z[i] + chain_z[i + 1]) for i in range(N_SEG)]
anchors = [Z_TOP] + seg_centers  # 5 vertical anchor heights

for v in cape_obj.data.vertices:
    x, y, z = v.co.x, v.co.y, v.co.z
    if z >= Z_CLAMP:
        # Top shoulder band anchored cleanly to spine_03 (smooth fade begins at Z_CLAMP)
        vg_spine.add([v.index], 1.0, "REPLACE")
        continue

    # Horizontal weights across L / M / R chains
    w_l = max(0.0, 1.0 - abs(x - (+0.20)) / 0.28) ** 1.3
    w_m = max(0.0, 1.0 - abs(x - 0.00) / 0.26) ** 1.3
    w_r = max(0.0, 1.0 - abs(x - (-0.20)) / 0.28) ** 1.3
    s_lr = max(1e-6, w_l + w_m + w_r)
    w_l /= s_lr; w_m /= s_lr; w_r /= s_lr

    # Smooth vertical interpolation between spine_03 and the 4 spring segments
    vw_all = [0.0] * (N_SEG + 1)  # index 0 = spine_03, 1..4 = seg 1..4
    if z >= anchors[1]:
        u = (Z_CLAMP - z) / max(0.01, Z_CLAMP - anchors[1])
        u = u * u * (3.0 - 2.0 * u)  # smoothstep!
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

# Apply ONLY Solidify before GLB export so cape is solid double-sided mesh
bpy.context.view_layer.objects.active = cape_obj
bpy.ops.object.modifier_apply(modifier="Solidify")

# Export unified Godot-ready GLB
glb_out = os.path.join(GODOT_DIR, "held_mit_cape.glb")
bpy.ops.object.select_all(action="DESELECT")
arm.select_set(True)
for m in meshes:
    m.select_set(True)
cape_obj.select_set(True)
bpy.context.view_layer.objects.active = arm
bpy.ops.export_scene.gltf(
    filepath=glb_out,
    export_format="GLB",
    use_selection=True,
    export_apply=False,
    export_skins=True,
    export_yup=True,
)
print("EXPORTED:", glb_out)

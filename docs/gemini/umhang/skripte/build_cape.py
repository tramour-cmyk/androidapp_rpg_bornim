import bpy
import bmesh
import math
import os
from mathutils import Vector, Euler
from mathutils.bvhtree import BVHTree

OUT_DIR = os.environ.get("PROBE_UMHANG_DIR", r"C:\Bornim\probe_umhang")
SRC_BLEND = os.path.join(OUT_DIR, "src", "Regular_Male_FullBody.blend")
RENDER_DIR = os.path.join(OUT_DIR, "renders")
os.makedirs(RENDER_DIR, exist_ok=True)

# Parameters (all easy to tweak later)
Z_TOP = 1.525         # Collar height (back of neck base)
Z_CLAMP = 1.20        # Bottom of shield-clamp zone (fixed to spine_03)
Z_BOTTOM = 0.50       # Hem height (mid-calf)
HALF_W_TOP = 0.165    # Shoulder attachment half-width (inside upperarm joint at ±0.192!)
HALF_W_MID = 0.225    # Half-width at shield bottom / waist
HALF_W_BOT = 0.340    # Flared hem half-width
CLEARANCE_TOP = 0.028 # 2.8 cm clearance from bare body (room for chainmail/tunic)
CLEARANCE_BOT = 0.050 # Extra clearance at lower back / glutes so it drapes freely
THICKNESS = 0.008     # Cloth thickness (8 mm)
NX = 22               # Horizontal segments (smooth pleats)
NZ = 28               # Vertical segments (smooth bending)
PLEAT_AMP = 0.022     # Soft vertical fold wave amplitude at hem

# Open source character
bpy.ops.wm.open_mainfile(filepath=SRC_BLEND)

arm = bpy.data.objects["Armature"]
body = bpy.data.objects["RegularMale"]

# Hide Rigify helper widgets in viewport & renders
for obj in bpy.data.objects:
    if obj.name.startswith("WGT-"):
        obj.hide_viewport = True
        obj.hide_render = True

# Build BVH of body in world space (rest pose)
deps = bpy.context.evaluated_depsgraph_get()
bm_body = bmesh.new()
bm_body.from_object(body, deps)
bm_body.transform(body.matrix_world)
bvh = BVHTree.FromBMesh(bm_body)

def body_back_y(x, z, fallback_y=0.115):
    """Raycast from behind (+Y) toward front (-Y) to find the body's back surface."""
    loc, norm, idx, dist = bvh.ray_cast(Vector((x, 0.80, z)), Vector((0.0, -1.0, 0.0)), 1.20)
    if loc is not None:
        return loc.y
    return fallback_y

def body_top_z(x, y, z_start=1.65, fallback_z=1.52):
    """Raycast straight down to hug trapezius/shoulder line."""
    loc, norm, idx, dist = bvh.ray_cast(Vector((x, y, z_start)), Vector((0.0, 0.0, -1.0)), 0.35)
    if loc is not None:
        return loc.z
    return fallback_z

# Measure back profile along center spine to ensure the drape never penetrates buttocks/waist
spine_profile = {}
for iz in range(NZ + 1):
    tz = iz / NZ  # 0 = top, 1 = bottom
    z = Z_TOP + (Z_BOTTOM - Z_TOP) * tz
    ys = []
    for sx in (-0.10, -0.05, 0.0, 0.05, 0.10):
        loc, _, _, _ = bvh.ray_cast(Vector((sx, 0.80, z)), Vector((0.0, -1.0, 0.0)), 1.20)
        if loc is not None:
            ys.append(loc.y)
    spine_profile[iz] = max(ys) if ys else 0.11

# Find max back Y around hips/glutes so lower cape hangs cleanly outside it
max_hip_y = max(
    spine_profile[iz]
    for iz in range(NZ + 1)
    if 0.82 <= (Z_TOP + (Z_BOTTOM - Z_TOP) * (iz / NZ)) <= 1.15
)

# Smooth natural drape profile from shoulder blades downward (no harsh waist kink!)
max_upper_y = max(
    spine_profile[iz]
    for iz in range(NZ + 1)
    if 1.32 <= (Z_TOP + (Z_BOTTOM - Z_TOP) * (iz / NZ)) <= 1.50
)
center_y_curve = []
for iz in range(NZ + 1):
    tz = iz / NZ
    z = Z_TOP + (Z_BOTTOM - Z_TOP) * tz
    # Near collar/upper shoulders hug slightly closer; below shoulder blades hang cleanly past glutes
    if z >= 1.44:
        raw_y = spine_profile[iz] + CLEARANCE_TOP
    else:
        t_fall = (1.44 - z) / (1.44 - Z_BOTTOM)
        # Gentle straight-ish drape sloping slightly backward as gravity clears the glutes
        drape_line = (max_upper_y + CLEARANCE_TOP) + 0.085 * (t_fall ** 1.15)
        body_min = spine_profile[iz] + CLEARANCE_TOP + 0.020 * t_fall
        hip_clear = (max_hip_y + 0.042) if z <= 1.05 else 0.0
        raw_y = max(drape_line, body_min, hip_clear)
    center_y_curve.append(raw_y)

# Light 3-pass smoothing so the back profile has zero sharp angles
for _ in range(4):
    sm = center_y_curve[:]
    for iz in range(1, NZ):
        sm[iz] = 0.25 * center_y_curve[iz - 1] + 0.50 * center_y_curve[iz] + 0.25 * center_y_curve[iz + 1]
    center_y_curve = sm

# Build cape mesh
bm = bmesh.new()
uv_layer = bm.loops.layers.uv.new("UVMap")

grid = []
for iz in range(NZ + 1):
    tz = iz / NZ  # 0 = top, 1 = bottom
    z = Z_TOP + (Z_BOTTOM - Z_TOP) * tz
    # Width interpolation (shoulder -> waist -> flared hem)
    if z >= Z_CLAMP:
        t_up = (Z_TOP - z) / (Z_TOP - Z_CLAMP)
        half_w = HALF_W_TOP + (HALF_W_MID - HALF_W_TOP) * (t_up ** 0.85)
    else:
        t_low = (Z_CLAMP - z) / (Z_CLAMP - Z_BOTTOM)
        half_w = HALF_W_MID + (HALF_W_BOT - HALF_W_MID) * (t_low ** 0.9)

    base_y = center_y_curve[iz]
    row = []
    for ix in range(NX + 1):
        tx = ix / NX        # 0..1 across width
        sx = (tx - 0.5) * 2 # -1..+1
        x = sx * half_w

        # Gentle arc wrapping slightly around upper back (never cutting into shoulders/arms!)
        wrap_strength = 0.022 * (1.0 - 0.60 * tz)
        wrap_forward = (sx * sx) * wrap_strength

        # Subtle vertical pleats increasing toward the hem
        pleat_fade = max(0.0, (tz - 0.14) / 0.86) ** 1.15
        pleat = math.sin(sx * math.pi * 3.0) * PLEAT_AMP * pleat_fade

        # Slight rounded curve at the hem (center hangs ~3.5 cm lower than corners)
        z_hem_drop = -0.035 * (1.0 - sx * sx) * (tz ** 2.0)

        # Gentle shoulder slope so collar stays cleanly outside the back skin
        z_shoulder = -0.018 * (sx * sx) * ((1.0 - tz) ** 2.5)
        z_collar = -0.008 * (1.0 - sx * sx) * ((1.0 - tz) ** 4.0)

        y = base_y - wrap_forward + pleat
        zz = z + z_hem_drop + z_collar + z_shoulder
        if iz <= 2:
            # Guarantee every top-collar vertex stays strictly behind the body surface
            by = body_back_y(x, zz, fallback_y=spine_profile[iz])
            y = max(y, by + CLEARANCE_TOP)

        v = bm.verts.new((x, y, zz))
        row.append((v, tx, 1.0 - tz))
    grid.append(row)

bm.verts.ensure_lookup_table()
for iz in range(NZ):
    for ix in range(NX):
        v00, u00, w00 = grid[iz][ix]
        v10, u10, w10 = grid[iz][ix + 1]
        v11, u11, w11 = grid[iz + 1][ix + 1]
        v01, u01, w01 = grid[iz + 1][ix]
        f = bm.faces.new((v00, v01, v11, v10))
        f.smooth = True
        uvs = [(u00, w00), (u01, w01), (u11, w11), (u10, w10)]
        for loop, uv in zip(f.loops, uvs):
            loop[uv_layer].uv = uv

# Create cape object
cape_mesh = bpy.data.meshes.new("Cape_Ruecken_Mesh")
bm.to_mesh(cape_mesh)
bm.free()
bm_body.free()

cape_obj = bpy.data.objects.new("Cape_Ruecken", cape_mesh)
bpy.context.collection.objects.link(cape_obj)

# Add Solidify modifier so cloth looks substantial from both sides
solid = cape_obj.modifiers.new("Solidify", "SOLIDIFY")
solid.thickness = THICKNESS
solid.offset = 1.0  # Grow outward (+Y), never inward into body!
solid.use_rim = True

# Medieval dark earthy wool material (subtle weave, fits Bornim style)
mat = bpy.data.materials.new("Mat_Cape_Wolle")
mat.use_nodes = True
nt = mat.node_tree
bsdf = nt.nodes["Principled BSDF"]
bsdf.inputs["Base Color"].default_value = (0.11, 0.095, 0.082, 1.0)  # Dark weathered brown-charcoal
bsdf.inputs["Roughness"].default_value = 0.88
noise = nt.nodes.new("ShaderNodeTexNoise")
noise.inputs["Scale"].default_value = 180.0
noise.inputs["Detail"].default_value = 6.0
bump = nt.nodes.new("ShaderNodeBump")
bump.inputs["Strength"].default_value = 0.18
bump.inputs["Distance"].default_value = 0.002
nt.links.new(noise.outputs["Fac"], bump.inputs["Height"])
nt.links.new(bump.outputs["Normal"], bsdf.inputs["Normal"])
cape_obj.data.materials.append(mat)

# Replace missing-texture material on body, eyes & eyebrows with clean neutral mannequin shader
body_mat = bpy.data.materials.new("Mat_Body_Preview")
body_mat.use_nodes = True
bsdf_b = body_mat.node_tree.nodes["Principled BSDF"]
bsdf_b.inputs["Base Color"].default_value = (0.58, 0.47, 0.39, 1.0)
bsdf_b.inputs["Roughness"].default_value = 0.72
for mname in ("RegularMale", "Eyebrows", "Eyes"):
    mobj = bpy.data.objects.get(mname)
    if mobj and mobj.type == "MESH":
        mobj.data.materials.clear()
        mobj.data.materials.append(body_mat)

# Add 3 clean SpringBone chains under spine_03 (NO arm weights, NO leg weights!)
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode="EDIT")
eb = arm.data.edit_bones
parent_spine = eb["spine_03"]

chains = {
    "l": +0.17,   # Left chain X offset at anchor
    "m":  0.00,   # Center chain X
    "r": -0.17,   # Right chain X
}
chain_z = [1.20, 0.96, 0.73, 0.50]  # 3 segments per chain below shield-clamp zone
chain_bones = {}

for side, x_top in chains.items():
    prev = parent_spine
    names = []
    for seg in range(3):
        bname = f"cape_{side}_0{seg + 1}"
        b = eb.new(bname)
        t0 = seg / 3.0
        t1 = (seg + 1) / 3.0
        # Slight fan outward toward hem
        x0 = x_top * (1.0 + 0.45 * t0)
        x1 = x_top * (1.0 + 0.45 * t1)
        z0 = chain_z[seg]
        z1 = chain_z[seg + 1]
        iz0 = min(NZ, max(0, int(round((Z_TOP - z0) / (Z_TOP - Z_BOTTOM) * NZ))))
        iz1 = min(NZ, max(0, int(round((Z_TOP - z1) / (Z_TOP - Z_BOTTOM) * NZ))))
        b.head = Vector((x0, center_y_curve[iz0], z0))
        b.tail = Vector((x1, center_y_curve[iz1], z1))
        b.parent = prev
        b.use_connect = (seg > 0)
        b.use_deform = True
        prev = b
        names.append(bname)
    chain_bones[side] = names

bpy.ops.object.mode_set(mode="OBJECT")

# Parent cape to Armature with explicit, clean skin weights
cape_obj.parent = arm
arm_mod = cape_obj.modifiers.new("Armature", "ARMATURE")
arm_mod.object = arm

vg_spine = cape_obj.vertex_groups.new(name="spine_03")
vg_map = {}
for side, names in chain_bones.items():
    for n in names:
        vg_map[n] = cape_obj.vertex_groups.new(name=n)

# Weight assignment:
# - z >= Z_CLAMP (1.20 m): 100% spine_03 (shield/quiver clamp zone — rock solid!)
# - z <  Z_CLAMP: smooth blend from spine_03 into cape_{l,m,r}_01..03 (ZERO arm/leg weights!)
for v in cape_obj.data.vertices:
    x, y, z = v.co.x, v.co.y, v.co.z
    if z >= Z_CLAMP:
        vg_spine.add([v.index], 1.0, "REPLACE")
        continue

    # Horizontal weights across L / M / R chains (smooth Gaussian-like tent)
    w_l = max(0.0, 1.0 - abs(x - (+0.20)) / 0.28) ** 1.3
    w_m = max(0.0, 1.0 - abs(x - 0.00) / 0.26) ** 1.3
    w_r = max(0.0, 1.0 - abs(x - (-0.20)) / 0.28) ** 1.3
    s_lr = w_l + w_m + w_r
    if s_lr < 1e-6:
        w_m = 1.0
        s_lr = 1.0
    w_l /= s_lr; w_m /= s_lr; w_r /= s_lr

    # Vertical blend across spine_03 -> seg 1 -> seg 2 -> seg 3
    t_low = min(1.0, max(0.0, (Z_CLAMP - z) / (Z_CLAMP - Z_BOTTOM)))
    if t_low < 0.22:
        # Transition smoothly out of shield-clamp zone
        k_spring = t_low / 0.22
        k_spine = 1.0 - k_spring
        seg_w = [k_spring, 0.0, 0.0]
    elif t_low < 0.55:
        u = (t_low - 0.22) / 0.33
        k_spine = 0.0
        seg_w = [1.0 - u, u, 0.0]
    elif t_low < 0.85:
        u = (t_low - 0.55) / 0.30
        k_spine = 0.0
        seg_w = [0.0, 1.0 - u, u]
    else:
        k_spine = 0.0
        seg_w = [0.0, 0.0, 1.0]

    if k_spine > 0.001:
        vg_spine.add([v.index], k_spine, "REPLACE")
    for side, sw in (("l", w_l), ("m", w_m), ("r", w_r)):
        for seg_idx, vw in enumerate(seg_w):
            wt = sw * vw
            if wt > 0.001:
                vg_map[f"cape_{side}_0{seg_idx + 1}"].add([v.index], wt, "REPLACE")

# Apply Solidify modifier only for export stats check? Keep modifier live in .blend so user can edit thickness!
# Save clean editable .blend
blend_out = os.path.join(OUT_DIR, "ruecken_cape_mensch.blend")
bpy.ops.wm.save_as_mainfile(filepath=blend_out)
print("SAVED BLEND:", blend_out)

# Export standalone cape GLB (clean mesh + UVs + material)
bpy.ops.object.select_all(action="DESELECT")
cape_obj.select_set(True)
bpy.context.view_layer.objects.active = cape_obj
glb_cape = os.path.join(OUT_DIR, "ruecken_cape_nur_umhang.glb")
bpy.ops.export_scene.gltf(
    filepath=glb_cape,
    export_format="GLB",
    use_selection=True,
    export_apply=True,
)
print("SAVED GLB (cape only):", glb_cape)

# Export combined human + cape GLB (with rig for Godot preview)
bpy.ops.object.select_all(action="DESELECT")
arm.select_set(True)
body.select_set(True)
cape_obj.select_set(True)
bpy.context.view_layer.objects.active = arm
glb_full = os.path.join(OUT_DIR, "ruecken_cape_mensch.glb")
bpy.ops.export_scene.gltf(
    filepath=glb_full,
    export_format="GLB",
    use_selection=True,
    export_apply=True,
    export_def_bones=True,
)
print("SAVED GLB (full):", glb_full)

# --- Render 4 clean preview images ---
scene = bpy.context.scene
scene.render.engine = "BLENDER_WORKBENCH" if os.environ.get("USE_WB") == "1" else "BLENDER_EEVEE"
scene.render.resolution_x = 900
scene.render.resolution_y = 1100
scene.render.image_settings.file_format = "PNG"

# World background (soft neutral studio grey-blue so dark cape stands out)
world = bpy.data.worlds.new("StudioWorld")
scene.world = world
world.use_nodes = True
bg = world.node_tree.nodes.get("Background")
if bg:
    bg.inputs["Color"].default_value = (0.18, 0.20, 0.23, 1.0)
    bg.inputs["Strength"].default_value = 1.0

# 3-point lighting
def add_light(name, ltype, loc, rot_deg, energy, size=1.5):
    ld = bpy.data.lights.new(name, ltype)
    ld.energy = energy
    if ltype == "AREA":
        ld.size = size
    lo = bpy.data.objects.new(name, ld)
    lo.location = loc
    lo.rotation_euler = Euler([math.radians(a) for a in rot_deg])
    bpy.context.collection.objects.link(lo)

add_light("KeyLight", "AREA", (1.8, 2.2, 2.4), (55, 0, 145), 180.0, 1.8)
add_light("FillLight", "AREA", (-2.0, 1.6, 1.8), (65, 0, -130), 80.0, 2.0)
add_light("RimLight", "AREA", (0.0, -2.0, 2.2), (60, 0, 0), 110.0, 1.5)

# Camera helper
cam_data = bpy.data.cameras.new("Cam")
cam_data.lens = 50.0
cam_obj = bpy.data.objects.new("Cam", cam_data)
bpy.context.collection.objects.link(cam_obj)
scene.camera = cam_obj

def aim_camera(loc, target):
    cam_obj.location = Vector(loc)
    direction = Vector(target) - Vector(loc)
    cam_obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()

# 1. Back view
aim_camera((0.0, 2.65, 1.15), (0.0, 0.0, 1.02))
scene.render.filepath = os.path.join(RENDER_DIR, "01_hinten.png")
bpy.ops.render.render(write_still=True)

# 2. 3/4 rear-side view (shows arm clearance!)
aim_camera((1.85, 1.85, 1.32), (0.0, 0.0, 1.10))
scene.render.filepath = os.path.join(RENDER_DIR, "02_dreiviertel_hinten.png")
bpy.ops.render.render(write_still=True)

# 3. Side profile (shows shield-clamp zone & glute clearance!)
aim_camera((2.55, 0.25, 1.15), (0.0, 0.06, 1.02))
scene.render.filepath = os.path.join(RENDER_DIR, "03_seite.png")
bpy.ops.render.render(write_still=True)

# 4. Posed spring test (simulate slight stride backward flutter + upper arm raised)
bpy.context.view_layer.objects.active = arm
bpy.ops.object.mode_set(mode="POSE")
pb = arm.pose.bones
# Gently flutter lower cape chains BACKWARD (+Y) simulating run/stride motion
for side, scale in (("l", 1.05), ("m", 0.90), ("r", 1.05)):
    for idx, ang in ((1, 8), (2, 12), (3, 14)):
        b = pb.get(f"cape_{side}_0{idx}")
        if b:
            b.rotation_mode = "XYZ"
            b.rotation_euler = (math.radians(+ang * scale), 0.0, 0.0)
bpy.ops.object.mode_set(mode="OBJECT")

aim_camera((1.95, 1.65, 1.25), (0.0, 0.12, 1.00))
scene.render.filepath = os.path.join(RENDER_DIR, "04_schwing_test.png")
bpy.ops.render.render(write_still=True)

print("CAPE_VERTS:", len(cape_mesh.vertices), "CAPE_FACES:", len(cape_mesh.polygons))
print("DONE ALL RENDERS")

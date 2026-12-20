import bpy
import bmesh
import math
import os
from mathutils import Vector, Matrix

OUT_DIR = r"C:\Bornim\probe_umhang\paeckchen\waffen"
os.makedirs(OUT_DIR, exist_ok=True)

def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)

def smooth_all(obj):
    bm = bmesh.new(); bm.from_mesh(obj.data)
    for f in bm.faces: f.smooth = True
    bm.to_mesh(obj.data); bm.free()

def add_marker(name, loc):
    bpy.ops.object.empty_add(type="PLAIN_AXES", radius=0.05, location=loc)
    obj = bpy.context.active_object
    obj.name = name
    return obj

def export_glb(objs, path):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs: o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    bpy.ops.export_scene.gltf(
        filepath=path, export_format="GLB", use_selection=True,
        export_apply=True, export_materials="NONE", export_yup=True,
    )
    print("EXPORTED:", path)

# ---------- 1. FLANSCH-STREITKOLBEN (mace_flange) ----------
clear_scene()
objs = []
# Schaft
bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=0.017, depth=0.68, location=(0, 0, 0.34))
shaft = bpy.context.active_object; shaft.name = "Kolben_Schaft"; smooth_all(shaft); objs.append(shaft)
# Ledergriff
bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=0.022, depth=0.22, location=(0, 0, 0.14))
grip = bpy.context.active_object; grip.name = "Kolben_Griff"; smooth_all(grip); objs.append(grip)
# Knauf
bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=10, radius=0.030, location=(0, 0, 0.015))
pom = bpy.context.active_object; pom.name = "Kolben_Knauf"; smooth_all(pom); objs.append(pom)
# Kopf-Kern
bpy.ops.mesh.primitive_cylinder_add(vertices=14, radius=0.036, depth=0.16, location=(0, 0, 0.64))
core = bpy.context.active_object; core.name = "Kolben_Kern"; smooth_all(core); objs.append(core)
# 6 Flansche rundherum
for i in range(6):
    ang = i * (math.tau / 6.0)
    fx = math.cos(ang) * 0.056; fy = math.sin(ang) * 0.056
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(fx, fy, 0.64), rotation=(0, 0, ang))
    fl = bpy.context.active_object; fl.name = f"Kolben_Flansch_{i}"
    fl.scale = (0.048, 0.012, 0.14); bpy.ops.object.transform_apply(scale=True)
    bev = fl.modifiers.new("Bevel", "BEVEL"); bev.width = 0.004; bev.segments = 2
    bpy.ops.object.modifier_apply(modifier="Bevel")
    objs.append(fl)
# Spitze oben
bpy.ops.mesh.primitive_cone_add(vertices=8, radius1=0.028, radius2=0.004, depth=0.075, location=(0, 0, 0.755))
tip = bpy.context.active_object; tip.name = "Kolben_Spitze"; smooth_all(tip); objs.append(tip)

objs.append(add_marker("Grip_R", (0, 0, 0.14)))
objs.append(add_marker("Tip", (0, 0, 0.793)))
export_glb(objs, os.path.join(OUT_DIR, "waffen_streitkolben.glb"))

# ---------- 2. WANDER- / ASCHENSTAB (staff_wander) ----------
clear_scene()
objs = []
# Leicht geschwungener Holzschaft
bm = bmesh.new()
segs = 16; ring = 10
prev = None
for i in range(segs + 1):
    t = i / segs
    z = t * 1.55
    x = math.sin(t * math.pi * 1.6) * 0.022 + (0.065 * ((t - 0.78) / 0.22) ** 2 if t > 0.78 else 0.0)
    r = 0.020 * (1.0 - 0.18 * t) + (0.008 * math.sin(t * math.pi) if t > 0.85 else 0.0)
    cur = []
    for k in range(ring):
        a = k * (math.tau / ring)
        cur.append(bm.verts.new(Vector((x + math.cos(a) * r, math.sin(a) * r, z))))
    if prev:
        for k in range(ring):
            kn = (k + 1) % ring
            f = bm.faces.new((prev[k], prev[kn], cur[kn], cur[k])); f.smooth = True
    prev = cur
sm = bpy.data.meshes.new("Stab_Schaft_Mesh"); bm.to_mesh(sm); bm.free()
st = bpy.data.objects.new("Stab_Schaft", sm); bpy.context.collection.objects.link(st); objs.append(st)

# Beschlag-Ring + Fassung oben
bpy.ops.mesh.primitive_torus_add(major_segments=20, minor_segments=8, major_radius=0.072, minor_radius=0.011, location=(0.062, 0.0, 1.62), rotation=(math.radians(90.0), 0.0, 0.0))
sr = bpy.context.active_object; sr.name = "Stab_Bronzering"; smooth_all(sr); objs.append(sr)

# Leuchtkern / Runenstein im Ring
bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=0.036, location=(0.062, 0.0, 1.62))
orb = bpy.context.active_object; orb.name = "Stab_Gluehkern"; objs.append(orb)

# Griffwicklung
bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=0.024, depth=0.22, location=(0.018, 0.0, 0.96))
gw = bpy.context.active_object; gw.name = "Stab_Griff"; smooth_all(gw); objs.append(gw)

objs.append(add_marker("Grip_R", (0.018, 0.0, 0.96)))
objs.append(add_marker("Grip_L", (0.010, 0.0, 0.62)))
objs.append(add_marker("Tip", (0.062, 0.0, 1.62)))
export_glb(objs, os.path.join(OUT_DIR, "waffen_stab.glb"))

# ---------- 3. EISEN-LATERNE / HANDFACKEL (lanterne_eisen) ----------
clear_scene()
objs = []
# Bodenplatte
bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=0.088, depth=0.022, location=(0, 0, 0.011))
base = bpy.context.active_object; base.name = "Laterne_Boden"; objs.append(base)
# Dach / Haube
bpy.ops.mesh.primitive_cone_add(vertices=8, radius1=0.105, radius2=0.028, depth=0.095, location=(0, 0, 0.285))
roof = bpy.context.active_object; roof.name = "Laterne_Dach"; objs.append(roof)
# 4 Eckstreben
for i in range(4):
    ang = i * (math.tau / 4.0) + math.pi / 4.0
    bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=0.009, depth=0.23, location=(math.cos(ang) * 0.074, math.sin(ang) * 0.074, 0.135))
    bar = bpy.context.active_object; bar.name = f"Laterne_Strebe_{i}"; objs.append(bar)
# Tragering oben
bpy.ops.mesh.primitive_torus_add(major_segments=16, minor_segments=6, major_radius=0.036, minor_radius=0.006, location=(0, 0, 0.362), rotation=(math.radians(90.0), 0.0, 0.0))
hr = bpy.context.active_object; hr.name = "Laterne_Ring"; smooth_all(hr); objs.append(hr)
# Warmer Flammenkern (sichtbare Bornim-Lichtquelle!)
bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, radius=0.036, location=(0, 0, 0.125))
flm = bpy.context.active_object; flm.name = "Laterne_Flamme"
flm.scale = (0.85, 0.85, 1.45); bpy.ops.object.transform_apply(scale=True)
smooth_all(flm); objs.append(flm)

objs.append(add_marker("Grip_R", (0, 0, 0.362)))
objs.append(add_marker("Tip", (0, 0, 0.125)))
export_glb(objs, os.path.join(OUT_DIR, "waffen_laterne.glb"))
print("WAFFEN PACKAGE DONE")

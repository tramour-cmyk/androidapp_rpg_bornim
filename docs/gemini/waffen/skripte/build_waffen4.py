import bpy
import bmesh
import math
import os
from mathutils import Vector

OUT_DIR = r"C:\Bornim\probe_umhang\paeckchen\waffen4"
os.makedirs(OUT_DIR, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def add_marker(name, loc):
    bpy.ops.object.empty_add(type="PLAIN_AXES", radius=0.05, location=loc)
    obj = bpy.context.active_object
    obj.name = name
    return obj


def export_glb(filename):
    path = os.path.join(OUT_DIR, filename)
    bpy.ops.object.select_all(action="DESELECT")
    for o in bpy.context.scene.objects:
        if o.type in ("MESH", "EMPTY"):
            o.select_set(True)
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_materials="NONE",
        export_yup=True,
    )
    print("EXPORTED:", path, "bytes:", os.path.getsize(path))


def add_bevel(obj, width=0.004, segments=1):
    m = obj.modifiers.new("Bevel", "BEVEL")
    m.width = width
    m.segments = segments
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier="Bevel")


# ---------------- 1. HELLEBARDE (halberd, ca. 2.10 m) ----------------
clear_scene()
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.019, depth=1.78, location=(0, 0, 0.34))
bpy.context.active_object.name = "Hellebarde_Schaft"
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.022, depth=0.38, location=(0, 0, -0.02))
bpy.context.active_object.name = "Hellebarde_Griff"
bpy.ops.mesh.primitive_cone_add(vertices=10, radius1=0.022, radius2=0.006, depth=0.14, location=(0, 0, -0.60), rotation=(math.radians(180), 0, 0))
bpy.context.active_object.name = "Hellebarde_Schuh"
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0, 1.18))
he = bpy.context.active_object; he.name = "Hellebarde_Tuelle"; he.scale = (0.048, 0.068, 0.24); bpy.ops.object.transform_apply(scale=True); add_bevel(he, 0.005, 1)
# Beilblatt (+Y)
bm = bmesh.new()
prof = [(0.026, 1.07, 0.016), (0.026, 1.27, 0.016), (0.14, 1.32, 0.010), (0.215, 1.36, 0.0025), (0.225, 1.15, 0.0025), (0.185, 0.99, 0.0025), (0.11, 1.03, 0.010)]
fv = [bm.verts.new(Vector((th, y, z))) for y, z, th in prof]
bv = [bm.verts.new(Vector((-th, y, z))) for y, z, th in prof]
bm.faces.new(fv); bm.faces.new(list(reversed(bv)))
for i in range(len(prof)):
    j = (i + 1) % len(prof)
    bm.faces.new((fv[i], bv[i], bv[j], fv[j]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
hm = bpy.data.meshes.new("Hellebarde_Blatt_Mesh"); bm.to_mesh(hm); bm.free()
bpy.context.collection.objects.link(bpy.data.objects.new("Hellebarde_Blatt", hm))
# Rueckenhaken (-Y)
bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.024, radius2=0.003, depth=0.17, location=(0, -0.095, 1.17), rotation=(math.radians(108), 0, math.radians(45)))
bpy.context.active_object.name = "Hellebarde_Haken"
# Lange Stossspitze oben
bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.022, radius2=0.002, depth=0.40, location=(0, 0, 1.46), rotation=(0, 0, math.radians(45)))
bpy.context.active_object.name = "Hellebarde_Spitze"
add_marker("Grip_R", (0, 0, 0.08))
add_marker("Grip_L", (0, 0, -0.22))
add_marker("Tip", (0, 0, 1.66))
export_glb("waffen_hellebarde.glb")


# ---------------- 2. LANGBOGEN (longbow, ca. 1.75 m, leicht gespannt) ----------------
clear_scene()
# Gebogener Eiben-Bogenarm (D-Profil entlang Z, Wölbung nach +Y)
N = 18
bm = bmesh.new()
prev_ring = None
for i in range(N + 1):
    t = i / N
    s = (t - 0.5) * 2.0  # -1..1
    z = s * 0.87
    y = 0.22 * (1.0 - s * s)
    r_x = 0.017 * (1.0 - 0.42 * abs(s))
    r_y = 0.021 * (1.0 - 0.42 * abs(s))
    ring = [
        bm.verts.new(Vector((r_x, y, z))),
        bm.verts.new(Vector((0, y + r_y, z))),
        bm.verts.new(Vector((-r_x, y, z))),
        bm.verts.new(Vector((0, y - r_y * 0.65, z))),
    ]
    if prev_ring:
        for k in range(4):
            bm.faces.new((prev_ring[k], prev_ring[(k + 1) % 4], ring[(k + 1) % 4], ring[k])).smooth = True
    prev_ring = ring
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
lbm = bpy.data.meshes.new("Langbogen_Holz_Mesh"); bm.to_mesh(lbm); bm.free()
bpy.context.collection.objects.link(bpy.data.objects.new("Langbogen_Holz", lbm))
# Ledergriff
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.024, depth=0.16, location=(0, 0.22, 0.0))
bpy.context.active_object.name = "Langbogen_Griff"
# Sehne (gerade zwischen den beiden Hornnocken)
bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=0.0032, depth=1.74, location=(0, 0.0, 0.0))
bpy.context.active_object.name = "Langbogen_Sehne"
# Hornnocken oben & unten
for sz in (-0.87, 0.87):
    bpy.ops.mesh.primitive_cone_add(vertices=8, radius1=0.013, radius2=0.006, depth=0.055, location=(0, 0.0, sz), rotation=(math.radians(180 if sz < 0 else 0), 0, 0))
    bpy.context.active_object.name = f"Langbogen_Nocke_{'O' if sz > 0 else 'U'}"
add_marker("Grip_L", (0, 0.22, 0.0))
add_marker("Grip_R", (0, 0.0, 0.0))
add_marker("Tip", (0, 0.22, 0.87))
export_glb("waffen_langbogen.glb")


# ---------------- 3. ARMBRUST (light_crossbow, ca. 0.78 m laengs +Y) ----------------
clear_scene()
# Holzschaft (Saeule + Kolben)
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0.02, 0.0))
cs = bpy.context.active_object; cs.name = "Armbrust_Schaft"; cs.scale = (0.052, 0.74, 0.068); bpy.ops.object.transform_apply(scale=True); add_bevel(cs, 0.008, 1)
# Schaft-Verjuengung/Kolben hinten (-Y)
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, -0.32, -0.025), rotation=(math.radians(-10), 0, 0))
ck = bpy.context.active_object; ck.name = "Armbrust_Kolben"; ck.scale = (0.046, 0.24, 0.088); bpy.ops.object.transform_apply(scale=True); add_bevel(ck, 0.008, 1)
# Pfeilrinne / Nuss
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.020, depth=0.056, location=(0, -0.04, 0.040), rotation=(0, math.radians(90), 0))
bpy.context.active_object.name = "Armbrust_Nuss"
# Abzugsbuegel unten
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, -0.15, -0.055), rotation=(math.radians(22), 0, 0))
tr = bpy.context.active_object; tr.name = "Armbrust_Abzug"; tr.scale = (0.014, 0.17, 0.018); bpy.ops.object.transform_apply(scale=True)
# Stahl-Bogenarm vorn (+Y, quer in X)
bm = bmesh.new()
prev_r = None
for i in range(13):
    s = (i / 12 - 0.5) * 2.0
    x = s * 0.36
    y = 0.35 - 0.095 * (s * s)
    h = 0.022 * (1.0 - 0.40 * abs(s))
    th = 0.012 * (1.0 - 0.35 * abs(s))
    r = [
        bm.verts.new(Vector((x, y + th, 0.02 + h))),
        bm.verts.new(Vector((x, y + th, 0.02 - h))),
        bm.verts.new(Vector((x, y - th, 0.02 - h))),
        bm.verts.new(Vector((x, y - th, 0.02 + h))),
    ]
    if prev_r:
        for k in range(4):
            bm.faces.new((prev_r[k], prev_r[(k + 1) % 4], r[(k + 1) % 4], r[k])).smooth = True
    prev_r = r
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
cbm = bpy.data.meshes.new("Armbrust_Bogen_Mesh"); bm.to_mesh(cbm); bm.free()
bpy.context.collection.objects.link(bpy.data.objects.new("Armbrust_Bogen", cbm))
# Sehne (leicht gespannt)
for side in (-1.0, 1.0):
    p0 = Vector((side * 0.36, 0.255, 0.02))
    p1 = Vector((0.0, -0.04, 0.040))
    mid = 0.5 * (p0 + p1)
    d = p1 - p0
    rot = d.normalized().to_track_quat('Z', 'Y').to_euler()
    bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=0.0032, depth=d.length, location=mid, rotation=rot)
    bpy.context.active_object.name = f"Armbrust_Sehne_{'L' if side > 0 else 'R'}"
# Steigbuegel vorn
bpy.ops.mesh.primitive_torus_add(major_segments=16, minor_segments=6, major_radius=0.055, minor_radius=0.008, location=(0, 0.415, 0.01))
sb = bpy.context.active_object; sb.name = "Armbrust_Steigbuegel"; sb.scale = (0.85, 1.15, 1.0); bpy.ops.object.transform_apply(scale=True)
add_marker("Grip_R", (0, -0.14, -0.02))
add_marker("Grip_L", (0, 0.14, -0.02))
add_marker("Tip", (0, 0.415, 0.02))
export_glb("waffen_armbrust.glb")
print("PACK6_DONE")

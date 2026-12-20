import bpy
import bmesh
import math
import os
from mathutils import Vector

OUT_DIR = r"C:\Bornim\probe_umhang\paeckchen\waffen3"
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


def diamond_blade(name, z_start, z_end, w_base, t_base, w_mid=None, z_mid=None):
    bm = bmesh.new()
    rings = [(z_start, w_base, t_base)]
    if w_mid is not None and z_mid is not None:
        rings.append((z_mid, w_mid, t_base * 0.72))
    rings.append((z_end, 0.0, 0.0))
    rvs = []
    for z, rx, ry in rings:
        if rx == 0.0:
            rvs.append([bm.verts.new(Vector((0, 0, z)))])
        else:
            rvs.append([
                bm.verts.new(Vector((rx, 0, z))),
                bm.verts.new(Vector((0, ry, z))),
                bm.verts.new(Vector((-rx, 0, z))),
                bm.verts.new(Vector((0, -ry, z))),
            ])
    for i in range(len(rvs) - 1):
        r0, r1 = rvs[i], rvs[i + 1]
        if len(r1) == 1:
            for k in range(4):
                bm.faces.new((r0[k], r0[(k + 1) % 4], r1[0]))
        else:
            for k in range(4):
                bm.faces.new((r0[k], r0[(k + 1) % 4], r1[(k + 1) % 4], r1[k]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name + "_Mesh")
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    return obj


# ---------------- 1. RAPIER (rapier, ca. 1.05 m) ----------------
clear_scene()
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.015, depth=0.14, location=(0, 0, 0.0))
bpy.context.active_object.name = "Rapier_Griff"
bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, radius=0.024, location=(0, 0, -0.09))
p = bpy.context.active_object; p.name = "Rapier_Knauf"; p.scale = (0.9, 0.9, 1.35); bpy.ops.object.transform_apply(scale=True)
# Parierstange + Buegelgefäß
bpy.ops.mesh.primitive_cylinder_add(vertices=8, radius=0.008, depth=0.22, location=(0, 0, 0.075), rotation=(0, math.radians(90), 0))
bpy.context.active_object.name = "Rapier_Parierstange"
bpy.ops.mesh.primitive_torus_add(major_segments=18, minor_segments=6, major_radius=0.055, minor_radius=0.006, location=(0, 0.032, 0.02), rotation=(math.radians(90), 0, math.radians(90)))
bg = bpy.context.active_object; bg.name = "Rapier_Buegel"; bg.scale = (1.3, 1.0, 0.8); bpy.ops.object.transform_apply(scale=True)
bpy.ops.mesh.primitive_torus_add(major_segments=16, minor_segments=6, major_radius=0.038, minor_radius=0.0055, location=(0, 0, 0.088))
bpy.context.active_object.name = "Rapier_Korb"
diamond_blade("Rapier_Klinge", 0.08, 0.96, 0.014, 0.008, 0.009, 0.68)
add_marker("Grip_R", (0, 0, 0.0))
add_marker("Tip", (0, 0, 0.96))
export_glb("waffen_rapier.glb")


# ---------------- 2. ZAUBERSTAB (wand, ca. 0.42 m) ----------------
clear_scene()
bpy.ops.mesh.primitive_cone_add(vertices=10, radius1=0.015, radius2=0.009, depth=0.34, location=(0, 0, 0.08))
bpy.context.active_object.name = "Zauberstab_Schaft"
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.017, depth=0.11, location=(0, 0, -0.02))
bpy.context.active_object.name = "Zauberstab_Griff"
for rz, rr in ((0.06, 0.016), (0.23, 0.013)):
    bpy.ops.mesh.primitive_torus_add(major_segments=14, minor_segments=6, major_radius=rr, minor_radius=0.004, location=(0, 0, rz))
    bpy.context.active_object.name = f"Zauberstab_Ring_{int(rz*100)}"
# Fokuskristall (leicht geneigtes Oktaeder in kleiner Metallfassung)
bpy.ops.mesh.primitive_cone_add(vertices=6, radius1=0.022, radius2=0.002, depth=0.075, location=(0, 0, 0.29))
bpy.context.active_object.name = "Zauberstab_Stein_Oben"
bpy.ops.mesh.primitive_cone_add(vertices=6, radius1=0.022, radius2=0.008, depth=0.032, location=(0, 0, 0.238), rotation=(math.radians(180), 0, 0))
bpy.context.active_object.name = "Zauberstab_Stein_Fassung"
add_marker("Grip_R", (0, 0, -0.02))
add_marker("Tip", (0, 0, 0.328))
export_glb("waffen_zauberstab.glb")


# ---------------- 3. MORGENSTERN (morningstar, ca. 0.82 m) ----------------
clear_scene()
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.018, depth=0.68, location=(0, 0, 0.16))
bpy.context.active_object.name = "Morgenstern_Schaft"
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.022, depth=0.24, location=(0, 0, -0.04))
bpy.context.active_object.name = "Morgenstern_Griff"
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.025, depth=0.04, location=(0, 0, -0.19))
bpy.context.active_object.name = "Morgenstern_Knauf"
# Beschlagene Kugel + 10 Dornen
ball_c = Vector((0, 0, 0.54))
bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=10, radius=0.078, location=ball_c)
bpy.context.active_object.name = "Morgenstern_Kugel"
bpy.ops.mesh.primitive_torus_add(major_segments=14, minor_segments=6, major_radius=0.028, minor_radius=0.008, location=(0, 0, 0.455))
bpy.context.active_object.name = "Morgenstern_Bund"
dirs = [Vector((0, 0, 1))]
for k in range(4):
    a = k * math.pi * 0.5
    dirs.append(Vector((math.cos(a) * 0.88, math.sin(a) * 0.88, 0.47)).normalized())
    dirs.append(Vector((math.cos(a + 0.785) * 0.96, math.sin(a + 0.785) * 0.96, -0.28)).normalized())
for i, d in enumerate(dirs):
    rot = d.to_track_quat('Z', 'Y').to_euler()
    pos = ball_c + d * 0.098
    bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.017, radius2=0.002, depth=0.075, location=pos, rotation=rot)
    bpy.context.active_object.name = f"Morgenstern_Dorn_{i}"
add_marker("Grip_R", (0, 0, -0.04))
add_marker("Tip", (0, 0, 0.675))
export_glb("waffen_morgenstern.glb")


# ---------------- 4. ZWEIHAENDER (greatsword, ca. 1.48 m) ----------------
clear_scene()
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.019, depth=0.34, location=(0, 0, 0.0))
g = bpy.context.active_object; g.name = "Zweihaender_Griff"; g.scale = (1.15, 0.85, 1.0); bpy.ops.object.transform_apply(scale=True)
bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, radius=0.033, location=(0, 0, -0.19))
pm = bpy.context.active_object; pm.name = "Zweihaender_Knauf"; pm.scale = (1.0, 0.65, 1.05); bpy.ops.object.transform_apply(scale=True)
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0, 0.18))
pg = bpy.context.active_object; pg.name = "Zweihaender_Parierstange"; pg.scale = (0.34, 0.030, 0.024); bpy.ops.object.transform_apply(scale=True); add_bevel(pg, 0.004, 1)
# Ricasso + breite zweischneidige Klinge
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0, 0.28))
rc = bpy.context.active_object; rc.name = "Zweihaender_Ricasso"; rc.scale = (0.064, 0.018, 0.18); bpy.ops.object.transform_apply(scale=True); add_bevel(rc, 0.003, 1)
diamond_blade("Zweihaender_Klinge", 0.35, 1.29, 0.044, 0.012, 0.034, 0.96)
add_marker("Grip_R", (0, 0, 0.08))
add_marker("Grip_L", (0, 0, -0.10))
add_marker("Tip", (0, 0, 1.29))
export_glb("waffen_zweihaender.glb")


# ---------------- 5. GROSSAXT (greataxe, ca. 1.38 m) ----------------
clear_scene()
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.021, depth=1.30, location=(0, 0, 0.36))
gs = bpy.context.active_object; gs.name = "Grossaxt_Schaft"; gs.scale = (0.88, 1.12, 1.0); bpy.ops.object.transform_apply(scale=True)
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.024, depth=0.38, location=(0, 0, 0.02))
gg = bpy.context.active_object; gg.name = "Grossaxt_Griff"; gg.scale = (0.88, 1.12, 1.0); bpy.ops.object.transform_apply(scale=True)
bpy.ops.mesh.primitive_cone_add(vertices=10, radius1=0.024, radius2=0.007, depth=0.11, location=(0, 0, -0.32), rotation=(math.radians(180), 0, 0))
bpy.context.active_object.name = "Grossaxt_Schuh"
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0, 0.86))
ge = bpy.context.active_object; ge.name = "Grossaxt_Auge"; ge.scale = (0.064, 0.088, 0.15); bpy.ops.object.transform_apply(scale=True); add_bevel(ge, 0.006, 1)
# Große Bart-Klinge
bm = bmesh.new()
prof = [
    (0.038, 0.79, 0.022), (0.038, 0.93, 0.022), (0.14, 0.98, 0.015),
    (0.255, 1.05, 0.003), (0.285, 0.88, 0.003), (0.245, 0.66, 0.003), (0.135, 0.73, 0.014),
]
fv = [bm.verts.new(Vector((th, y, z))) for y, z, th in prof]
bv = [bm.verts.new(Vector((-th, y, z))) for y, z, th in prof]
bm.faces.new(fv); bm.faces.new(list(reversed(bv)))
for i in range(len(prof)):
    j = (i + 1) % len(prof)
    bm.faces.new((fv[i], bv[i], bv[j], fv[j]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
gm = bpy.data.meshes.new("Grossaxt_Blatt_Mesh"); bm.to_mesh(gm); bm.free()
bpy.context.collection.objects.link(bpy.data.objects.new("Grossaxt_Blatt", gm))
bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.028, radius2=0.004, depth=0.14, location=(0, -0.095, 0.86), rotation=(math.radians(90), math.radians(45), 0))
bpy.context.active_object.name = "Grossaxt_Dorn"
bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.022, radius2=0.003, depth=0.12, location=(0, 0, 0.985), rotation=(0, 0, math.radians(45)))
bpy.context.active_object.name = "Grossaxt_Spitze"
add_marker("Grip_R", (0, 0, 0.14))
add_marker("Grip_L", (0, 0, -0.14))
add_marker("Tip", (0, 0.285, 0.88))
export_glb("waffen_grossaxt.glb")


# ---------------- 6. ZWEIHANDHAMMER (maul, ca. 1.35 m) ----------------
clear_scene()
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.022, depth=1.28, location=(0, 0, 0.34))
bpy.context.active_object.name = "Maul_Schaft"
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.025, depth=0.38, location=(0, 0, 0.02))
bpy.context.active_object.name = "Maul_Griff"
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.030, depth=0.05, location=(0, 0, -0.31))
bpy.context.active_object.name = "Maul_Knauf"
for sx in (-0.024, 0.024):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(sx, 0, 0.72))
    lg = bpy.context.active_object; lg.name = f"Maul_Schiene_{'L' if sx > 0 else 'R'}"; lg.scale = (0.009, 0.028, 0.32); bpy.ops.object.transform_apply(scale=True)
# Massiver zweifach geschlagener Hammerkopf
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0, 0.88))
mh = bpy.context.active_object; mh.name = "Maul_Kopf"; mh.scale = (0.14, 0.28, 0.14); bpy.ops.object.transform_apply(scale=True); add_bevel(mh, 0.016, 1)
for sy in (-0.115, 0.115):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, sy, 0.88))
    mb = bpy.context.active_object; mb.name = f"Maul_Band_{'V' if sy > 0 else 'H'}"; mb.scale = (0.155, 0.028, 0.155); bpy.ops.object.transform_apply(scale=True); add_bevel(mb, 0.005, 1)
add_marker("Grip_R", (0, 0, 0.14))
add_marker("Grip_L", (0, 0, -0.14))
add_marker("Tip", (0, 0.14, 0.88))
export_glb("waffen_zweihandhammer.glb")
print("PACK5_DONE")

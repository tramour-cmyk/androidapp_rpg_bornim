import bpy
import bmesh
import math
import os
from mathutils import Vector, Matrix

OUT_DIR = r"C:\Bornim\probe_umhang\paeckchen\waffen2"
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


# ---------------- 1. SPEER (spear, ca. 1.95 m, Griffpunkt bei z=0) ----------------
clear_scene()
# Holzschaft
bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=0.017, depth=1.68, location=(0, 0, 0.28))
shaft = bpy.context.active_object
shaft.name = "Speer_Schaft"

# Lederwicklung im Griffbereich
bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=0.0205, depth=0.34, location=(0, 0, 0.02))
grip = bpy.context.active_object
grip.name = "Speer_Griff"

# Eisenschuh (unten)
bpy.ops.mesh.primitive_cone_add(vertices=12, radius1=0.021, radius2=0.006, depth=0.14, location=(0, 0, -0.62), rotation=(math.radians(180), 0, 0))
butt = bpy.context.active_object
butt.name = "Speer_Schuh"

# Tuelle (Eisenhuelse oben)
bpy.ops.mesh.primitive_cone_add(vertices=12, radius1=0.022, radius2=0.013, depth=0.14, location=(0, 0, 1.15))
sock = bpy.context.active_object
sock.name = "Speer_Tuelle"

# Blattfoermige Eisenspitze (abgeflachtes Diamond-Profil)
bm = bmesh.new()
rings = [
    (1.20, 0.016, 0.012),
    (1.26, 0.044, 0.015),
    (1.36, 0.036, 0.012),
    (1.48, 0.019, 0.008),
    (1.58, 0.000, 0.000),
]
ring_verts = []
for z, rx, ry in rings:
    if rx == 0.0:
        ring_verts.append([bm.verts.new(Vector((0, 0, z)))])
    else:
        ring_verts.append([
            bm.verts.new(Vector((rx, 0, z))),
            bm.verts.new(Vector((0, ry, z))),
            bm.verts.new(Vector((-rx, 0, z))),
            bm.verts.new(Vector((0, -ry, z))),
        ])
for i in range(len(ring_verts) - 1):
    r0, r1 = ring_verts[i], ring_verts[i + 1]
    if len(r1) == 1:
        tip = r1[0]
        for k in range(4):
            bm.faces.new((r0[k], r0[(k + 1) % 4], tip))
    else:
        for k in range(4):
            bm.faces.new((r0[k], r0[(k + 1) % 4], r1[(k + 1) % 4], r1[k]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
sm = bpy.data.meshes.new("Speer_Klinge_Mesh")
bm.to_mesh(sm)
bm.free()
blade = bpy.data.objects.new("Speer_Klinge", sm)
bpy.context.collection.objects.link(blade)

# Kleiner Parier-Bund unter der Tuelle
bpy.ops.mesh.primitive_torus_add(major_segments=16, minor_segments=6, major_radius=0.021, minor_radius=0.006, location=(0, 0, 1.09))
ring = bpy.context.active_object
ring.name = "Speer_Bund"

add_marker("Grip_R", (0, 0, 0.0))
add_marker("Grip_L", (0, 0, -0.30))
add_marker("Tip", (0, 0, 1.58))
export_glb("waffen_speer.glb")


# ---------------- 2. STREITAXT (battleaxe, ca. 0.92 m, Griffpunkt bei z=0) ----------------
clear_scene()
# Schaft
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.019, depth=0.86, location=(0, 0, 0.25))
ashaft = bpy.context.active_object
ashaft.name = "Axt_Schaft"
ashaft.scale = (0.85, 1.12, 1.0)
bpy.ops.object.transform_apply(scale=True)

# Ledergriff
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.0225, depth=0.26, location=(0, 0, 0.0))
agrip = bpy.context.active_object
agrip.name = "Axt_Griff"
agrip.scale = (0.88, 1.12, 1.0)
bpy.ops.object.transform_apply(scale=True)

# Knauf unten
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.026, depth=0.04, location=(0, 0, -0.18))
aknauf = bpy.context.active_object
aknauf.name = "Axt_Knauf"

# Eisen-Auge (Huelse)
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0, 0.56))
aeye = bpy.context.active_object
aeye.name = "Axt_Auge"
aeye.scale = (0.056, 0.072, 0.115)
bpy.ops.object.transform_apply(scale=True)
add_bevel(aeye, 0.005, 1)

# Geschwungenes, leicht gebaertetes Axtblatt (+Y = Schneide vorn)
bm = bmesh.new()
profile = [
    (0.032, 0.505, 0.018),
    (0.032, 0.615, 0.018),
    (0.110, 0.640, 0.012),
    (0.188, 0.688, 0.0025),
    (0.205, 0.575, 0.0025),
    (0.182, 0.455, 0.0025),
    (0.108, 0.482, 0.012),
]
front_v = [bm.verts.new(Vector((th, y, z))) for y, z, th in profile]
back_v = [bm.verts.new(Vector((-th, y, z))) for y, z, th in profile]
bm.faces.new(front_v)
bm.faces.new(list(reversed(back_v)))
n_p = len(profile)
for i in range(n_p):
    j = (i + 1) % n_p
    bm.faces.new((front_v[i], back_v[i], back_v[j], front_v[j]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
am = bpy.data.meshes.new("Axt_Blatt_Mesh")
bm.to_mesh(am)
bm.free()
ablade = bpy.data.objects.new("Axt_Blatt", am)
bpy.context.collection.objects.link(ablade)

# Rueckendorn (-Y)
bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.024, radius2=0.003, depth=0.115, location=(0, -0.09, 0.56), rotation=(math.radians(90), math.radians(45), 0))
aspike = bpy.context.active_object
aspike.name = "Axt_Dorn"

# Kopfspitze oben
bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.018, radius2=0.003, depth=0.085, location=(0, 0, 0.66), rotation=(0, 0, math.radians(45)))
atop = bpy.context.active_object
atop.name = "Axt_Spitze"

add_marker("Grip_R", (0, 0, 0.0))
add_marker("Tip", (0, 0.205, 0.575))
export_glb("waffen_streitaxt.glb")


# ---------------- 3. KRIEGSHAMMER (warhammer, ca. 0.88 m, Griffpunkt bei z=0) ----------------
clear_scene()
# Schaft
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.0185, depth=0.82, location=(0, 0, 0.24))
wshaft = bpy.context.active_object
wshaft.name = "Hammer_Schaft"

# Ledergriff
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.022, depth=0.25, location=(0, 0, 0.0))
wgrip = bpy.context.active_object
wgrip.name = "Hammer_Griff"

# Knauf unten
bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.026, depth=0.042, location=(0, 0, -0.175))
wknauf = bpy.context.active_object
wknauf.name = "Hammer_Knauf"

# Zwei seitliche Schaftfedern (Eisen-Langets)
for sx in (-0.020, 0.020):
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(sx, 0, 0.43))
    lg = bpy.context.active_object
    lg.name = f"Hammer_Schiene_{'L' if sx > 0 else 'R'}"
    lg.scale = (0.007, 0.022, 0.26)
    bpy.ops.object.transform_apply(scale=True)

# Mittelblock
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0, 0.56))
whub = bpy.context.active_object
whub.name = "Hammer_Kopf"
whub.scale = (0.064, 0.072, 0.078)
bpy.ops.object.transform_apply(scale=True)
add_bevel(whub, 0.006, 1)

# Schlagflaeche (+Y) mit gekerbtem Kranz
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0.075, 0.56))
wface = bpy.context.active_object
wface.name = "Hammer_Bahn"
wface.scale = (0.076, 0.082, 0.064)
bpy.ops.object.transform_apply(scale=True)
add_bevel(wface, 0.007, 1)

# Ruestungsbrecher-Schnabel (-Y, fest im Mittelblock verankert!)
bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.028, radius2=0.004, depth=0.145, location=(0, -0.072, 0.555), rotation=(math.radians(102), 0, math.radians(45)))
wbeak = bpy.context.active_object
wbeak.name = "Hammer_Schnabel"

# Stossspitze oben (tief im Mittelblock verankert)
bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.022, radius2=0.003, depth=0.125, location=(0, 0, 0.642), rotation=(0, 0, math.radians(45)))
wtop = bpy.context.active_object
wtop.name = "Hammer_Spitze"

add_marker("Grip_R", (0, 0, 0.0))
add_marker("Tip", (0, 0.116, 0.56))
export_glb("waffen_kriegshammer.glb")


# ---------------- 4. TURMSCHILD (tower_shield / Pavise, 1.22 m x 0.56 m, Mitte bei z=0.55) ----------------
clear_scene()
# Leicht gewölbter Schildkörper (Holzbohlen)
bm = bmesh.new()
nx, nz = 10, 8
w_half, h_bot, h_top, curve_d, thick = 0.28, -0.06, 1.16, 0.085, 0.028
grid_f, grid_b = [], []
for iz in range(nz + 1):
    tz = iz / nz
    z = h_bot + (h_top - h_bot) * tz
    # Leichte Verjuengung unten (klassische Pavise/Turmschild-Silhouette)
    w = w_half * (0.86 + 0.14 * math.sin(min(1.0, tz * 1.15) * math.pi * 0.5))
    rf, rb = [], []
    for ix in range(nx + 1):
        sx = (ix / nx - 0.5) * 2.0
        x = sx * w
        y = curve_d * (1.0 - sx * sx)
        rf.append(bm.verts.new(Vector((x, y + thick * 0.5, z))))
        rb.append(bm.verts.new(Vector((x, y - thick * 0.5, z))))
    grid_f.append(rf)
    grid_b.append(rb)
for iz in range(nz):
    for ix in range(nx):
        bm.faces.new((grid_f[iz][ix], grid_f[iz][ix + 1], grid_f[iz + 1][ix + 1], grid_f[iz + 1][ix])).smooth = True
        bm.faces.new((grid_b[iz][ix], grid_b[iz + 1][ix], grid_b[iz + 1][ix + 1], grid_b[iz][ix + 1])).smooth = True
for ix in range(nx):
    bm.faces.new((grid_f[0][ix], grid_b[0][ix], grid_b[0][ix + 1], grid_f[0][ix + 1]))
    bm.faces.new((grid_f[nz][ix], grid_f[nz][ix + 1], grid_b[nz][ix + 1], grid_b[nz][ix]))
for iz in range(nz):
    bm.faces.new((grid_f[iz][0], grid_f[iz + 1][0], grid_b[iz + 1][0], grid_b[iz][0]))
    bm.faces.new((grid_f[iz][nx], grid_b[iz][nx], grid_b[iz + 1][nx], grid_f[iz + 1][nx]))
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
shm = bpy.data.meshes.new("Turmschild_Koerper_Mesh")
bm.to_mesh(shm)
bm.free()
shobj = bpy.data.objects.new("Turmschild_Koerper", shm)
bpy.context.collection.objects.link(shobj)

# Eisen-Querbänder vorn (3 Stück, exakt der Schildwölbung folgend!)
for bz in (0.04, 0.55, 1.06):
    tz_b = (bz - h_bot) / (h_top - h_bot)
    wb = w_half * (0.86 + 0.14 * math.sin(min(1.0, tz_b * 1.15) * math.pi * 0.5)) * 0.96
    bbm = bmesh.new()
    bt_h, bt_d = 0.022, 0.012
    f_top, f_bot, b_top, b_bot = [], [], [], []
    for ix in range(nx + 1):
        sx = (ix / nx - 0.5) * 2.0
        x = sx * wb
        y_surf = curve_d * (1.0 - sx * sx) + thick * 0.5
        f_top.append(bbm.verts.new(Vector((x, y_surf + bt_d, bz + bt_h))))
        f_bot.append(bbm.verts.new(Vector((x, y_surf + bt_d, bz - bt_h))))
        b_top.append(bbm.verts.new(Vector((x, y_surf - 0.002, bz + bt_h))))
        b_bot.append(bbm.verts.new(Vector((x, y_surf - 0.002, bz - bt_h))))
    for ix in range(nx):
        bbm.faces.new((f_bot[ix], f_bot[ix + 1], f_top[ix + 1], f_top[ix]))
        bbm.faces.new((b_top[ix], f_top[ix], f_top[ix + 1], b_top[ix + 1]))
        bbm.faces.new((f_bot[ix], b_bot[ix], b_bot[ix + 1], f_bot[ix + 1]))
    bbm.faces.new((b_bot[0], f_bot[0], f_top[0], b_top[0]))
    bbm.faces.new((f_bot[nx], b_bot[nx], b_top[nx], f_top[nx]))
    bmesh.ops.recalc_face_normals(bbm, faces=bbm.faces)
    bm_m = bpy.data.meshes.new(f"Turmschild_Band_{int(bz * 100)}_Mesh")
    bbm.to_mesh(bm_m); bbm.free()
    band = bpy.data.objects.new(f"Turmschild_Band_{int(bz * 100)}", bm_m)
    bpy.context.collection.objects.link(band)

# Mittelgrat-Schildbuckel (Eisen)
bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=10, radius=0.095, location=(0, curve_d + thick * 0.55, 0.55))
boss = bpy.context.active_object
boss.name = "Turmschild_Buckel"
boss.scale = (0.85, 0.52, 1.25)
bpy.ops.object.transform_apply(scale=True)

# Vertikale Mittelrippe (Eisen)
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, curve_d + thick * 0.55, 0.55))
rib = bpy.context.active_object
rib.name = "Turmschild_Rippe"
rib.scale = (0.042, 0.022, 1.16)
bpy.ops.object.transform_apply(scale=True)
add_bevel(rib, 0.004, 1)

# Rückseitiger Griff
bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, curve_d - 0.075, 0.55))
sh_grip = bpy.context.active_object
sh_grip.name = "Turmschild_Griff"
sh_grip.scale = (0.036, 0.090, 0.16)
bpy.ops.object.transform_apply(scale=True)

add_marker("Grip_L", (0, curve_d - 0.075, 0.55))
add_marker("Tip", (0, curve_d + thick * 0.55, 1.16))
export_glb("waffen_turmschild.glb")
print("PACK3_DONE")

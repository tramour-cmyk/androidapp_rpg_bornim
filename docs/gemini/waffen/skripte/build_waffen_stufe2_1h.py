"""Baut die 4 einhaendigen Eigenbau-Waffen (Stufe 2) direkt nach docs/gemini/waffen/modelle/.

Exakt derselbe Stufe-2-Standard wie die vom Chef am 25.12. abgenommenen Modelle
waffen_rapier.glb, waffen_kriegshammer.glb und waffen_hellebarde.glb (aus
C:\\Bornim\\probe_umhang\\waffen_bogen_fix\\build_waffen_fix.py):
  - 1 zusammengefuehrtes Mesh, 1 Material (metallic=0, roughness=0.92, Specular=0.05)
  - 1 eingebettete 512x512-Textur (Leder, Eichenholz, Hammerschlag-Stahl, Altbronze, Horn)
  - Feste Griff-Konvention: Grip_R = (0, 0, 0), Schaft/Klinge +Y im GLB (+Z in Blender),
    Schneide/Vorn +X, gerippter Ledergriff r = 0,0107..0,0115 m (faust_einhand.json:140)
  - Reihenfolge: Streitkolben zuerst (Startwaffe „Stumpfe Waffen“), dann Streitaxt,
    Morgenstern, Speer.

Aufruf (Blender 5.2.3):
  blender.exe --background --factory-startup --python build_waffen_stufe2_1h.py
"""
import math
import os
import struct
import sys
import tempfile
import zlib
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

OUT_DIR = Path(__file__).resolve().parents[1] / "modelle"
OUT_DIR.mkdir(parents=True, exist_ok=True)
ATLAS_PATH = os.path.join(tempfile.gettempdir(), "bornim_waffen_fix_atlas_512.png")
ATLAS_HELL_PATH = os.path.join(tempfile.gettempdir(), "bornim_waffen_fix_atlas_hell_512.png")


def _hash2(x, y):
    n = (x * 374761393 + y * 668265263) ^ (x * 1274126177)
    n = (n ^ (n >> 13)) * 1274126177
    return ((n ^ (n >> 16)) & 0xFFFF) / 65535.0


def _vnoise(x, y):
    ix, iy = int(math.floor(x)), int(math.floor(y))
    fx, fy = x - ix, y - iy
    ux = fx * fx * (3.0 - 2.0 * fx)
    uy = fy * fy * (3.0 - 2.0 * fy)
    a = _hash2(ix, iy)
    b = _hash2(ix + 1, iy)
    c = _hash2(ix, iy + 1)
    d = _hash2(ix + 1, iy + 1)
    return a + (b - a) * ux + (c - a) * uy + (a - b - c + d) * ux * uy


def _fbm(x, y, octaves=4):
    v = 0.0
    amp = 0.5
    freq = 1.0
    for _ in range(octaves):
        v += amp * _vnoise(x * freq, y * freq)
        freq *= 2.03
        amp *= 0.5
    return v


def write_png_rgb(path, w, h, rgb_bytes):
    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    raw = bytearray()
    stride = w * 3
    for y in range(h):
        raw.append(0)
        raw.extend(rgb_bytes[y * stride:(y + 1) * stride])
    png = b"\x89PNG\r\n\x1a\n"
    png += chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0))
    png += chunk(b"IDAT", zlib.compress(bytes(raw), 6))
    png += chunk(b"IEND", b"")
    with open(path, "wb") as f:
        f.write(png)


def generate_atlas(path=ATLAS_PATH, bright_steel=False):
    """Kalibrierter Bornim-Atlas (512x512, 100 % matt, identisch zu Rapier/Kriegshammer).

    bright_steel=True: vom Chef (27.12., Vorschlag A) abgenommener hellerer
    Hammerschlag-/Patina-Stahl-Quadrant (qx=0, qy=1) fuer Streitkolben & Morgenstern;
    Leder/Holz/Bronze/Horn bleiben byte-identisch.
    """
    w = h = 512
    buf = bytearray(w * h * 3)
    steel_lums = []
    for py in range(h):
        for px in range(w):
            qx = 0 if px < 256 else 1
            qy = 0 if py < 256 else 1
            lx = (px % 256) / 256.0
            ly = (py % 256) / 256.0

            if qx == 0 and qy == 0:
                n_b = _fbm(lx * 9.0, ly * 7.0, 4)
                n_g = _fbm(lx * 52.0, ly * 52.0, 3)
                band = 0.85 if (ly * 8.0) % 1.0 < 0.14 else 1.0
                f = min(1.08, (0.76 + 0.30 * n_b + 0.14 * (n_g - 0.5)) * band)
                r, g, b = 0.34 * f, 0.22 * f, 0.145 * f
            elif qx == 1 and qy == 0:
                n1 = _fbm(lx * 16.0, ly * 3.5, 4)
                n2 = _fbm(lx * 44.0, ly * 12.0, 3)
                grain = 0.5 + 0.5 * math.sin((lx * 24.0 + n1 * 4.5) * math.pi)
                f = min(1.10, 0.68 + 0.38 * grain + 0.10 * (n2 - 0.5))
                r, g, b = 0.44 * f, 0.295 * f, 0.185 * f
            elif qx == 0 and qy == 1:
                if not bright_steel:
                    n_h = _fbm(lx * 24.0, ly * 24.0, 4)
                    dents = abs(math.sin(lx * 40.0 + n_h * 4.8) * math.cos(ly * 40.0 + n_h * 4.2))
                    f = max(0.45, min(1.38, 0.40 + 0.72 * n_h + 0.36 * dents))
                    r, g, b = 0.242 * f, 0.259 * f, 0.290 * f
                else:
                    # Hellerer, abgenutzter/geschliffener Hammerschlag-Stahl (100 % matt, Chef 27.12. A)
                    n_h = _fbm(lx * 26.0, ly * 26.0, 4)
                    n_broad = _fbm(lx * 5.0 + 1.3, ly * 5.0 + 2.1, 3)
                    n_fine = _fbm(lx * 62.0 + 3.7, ly * 62.0 + 1.9, 3)
                    dents = abs(math.sin(lx * 42.0 + n_h * 4.4) * math.cos(ly * 42.0 + n_h * 4.0))
                    brush = _fbm(lx * 44.0 + 4.1, ly * 11.0 + 1.7, 3)
                    f = 0.64 + 0.44 * n_h + 0.24 * dents + 0.14 * (n_broad - 0.5) + 0.12 * (n_fine - 0.5) + 0.12 * (brush - 0.5)
                    f = max(0.58, min(1.38, f))
                    patina = max(0.0, min(1.0, (0.98 - f) * 1.4))
                    r = 0.405 * f * (1.0 + 0.05 * patina)
                    g = 0.422 * f
                    b = 0.456 * f * (1.0 - 0.07 * patina)
                steel_lums.append(0.2126 * r + 0.7152 * g + 0.0722 * b)
            else:
                if lx < 0.55:
                    n_br = _fbm(lx * 16.0, ly * 16.0, 4)
                    dents = abs(math.sin(lx * 32.0 + n_br * 3.5) * math.cos(ly * 32.0 + n_br * 3.0))
                    f = min(1.08, 0.76 + 0.24 * n_br + 0.08 * dents)
                    r, g, b = 0.51 * f, 0.39 * f, 0.20 * f
                else:
                    n_s = _fbm(lx * 14.0, ly * 14.0, 3)
                    f = min(1.08, 0.80 + 0.20 * n_s)
                    r, g, b = 0.64 * f, 0.575 * f, 0.445 * f

            idx = (py * w + px) * 3
            buf[idx] = max(0, min(255, int(r * 255.0)))
            buf[idx + 1] = max(0, min(255, int(g * 255.0)))
            buf[idx + 2] = max(0, min(255, int(b * 255.0)))

    write_png_rgb(path, w, h, buf)
    sl_min = min(steel_lums) * 255.0
    sl_mean = (sum(steel_lums) / len(steel_lums)) * 255.0
    sl_max = max(steel_lums) * 255.0
    print(f"GENERATED ATLAS ({'HELL' if bright_steel else 'STD '}): {path} bytes={os.path.getsize(path)} steel_lum={sl_min:.1f}/{sl_mean:.1f}/{sl_max:.1f}")


UV_LEATHER = ((0.02, 0.48), (0.52, 0.98))
UV_WOOD = ((0.52, 0.98), (0.52, 0.98))
UV_STEEL = ((0.02, 0.48), (0.02, 0.48))
UV_BRONZE = ((0.52, 0.74), (0.02, 0.48))


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def make_atlas_material(atlas_path=ATLAS_PATH):
    mat = bpy.data.materials.new("Bornim_WaffenFix_Mat")
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes.get("Principled BSDF")
    bsdf.inputs["Roughness"].default_value = 0.92
    bsdf.inputs["Metallic"].default_value = 0.0
    if "Specular IOR Level" in bsdf.inputs:
        bsdf.inputs["Specular IOR Level"].default_value = 0.05
    tex = nt.nodes.new("ShaderNodeTexImage")
    img = bpy.data.images.load(atlas_path)
    img.pack()
    tex.image = img
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    return mat


def add_marker(name, loc):
    bpy.ops.object.empty_add(type="PLAIN_AXES", radius=0.04, location=loc)
    obj = bpy.context.active_object
    obj.name = name
    return obj


def shade_smooth_sharp(obj, angle_deg=38.0):
    me = obj.data
    if me is None or not hasattr(me, "polygons"):
        return
    me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
    me.update()
    es = obj.modifiers.new("EdgeSplit", "EDGE_SPLIT")
    es.split_angle = math.radians(angle_deg)
    es.use_edge_angle = True
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier="EdgeSplit")


def add_bevel(obj, width=0.003, segments=1):
    m = obj.modifiers.new("Bevel", "BEVEL")
    m.width = width
    m.segments = segments
    m.limit_method = "ANGLE"
    m.angle_limit = math.radians(30)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier="Bevel")


def assign_cyl_uv(obj, uv_quad):
    me = obj.data
    if not me.uv_layers:
        me.uv_layers.new(name="UVMap")
    uv_layer = me.uv_layers.active.data
    verts = me.vertices
    if not verts:
        return
    cx = sum(v.co.x for v in verts) / len(verts)
    cy = sum(v.co.y for v in verts) / len(verts)
    zs = [v.co.z for v in verts]
    z0, z1 = min(zs), max(zs)
    zspan = max(z1 - z0, 1e-4)
    (u0, u1), (v0, v1) = uv_quad
    for poly in me.polygons:
        for li in poly.loop_indices:
            v = verts[me.loops[li].vertex_index]
            ang = (math.atan2(v.co.y - cy, v.co.x - cx) + math.pi) / (2.0 * math.pi)
            tz = max(0.0, min(1.0, (v.co.z - z0) / zspan))
            uv_layer[li].uv = (u0 + ang * (u1 - u0), v0 + tz * (v1 - v0))


def make_lathe_uv(name, profile_rz, segs, mat, uv_quad, smooth_angle=42.0):
    bm = bmesh.new()
    rings = []
    for r, z in profile_rz:
        if r <= 1e-5:
            rings.append([bm.verts.new(Vector((0.0, 0.0, z)))])
        else:
            rings.append([
                bm.verts.new(Vector((math.cos(2 * math.pi * i / segs) * r, math.sin(2 * math.pi * i / segs) * r, z)))
                for i in range(segs)
            ])
    for k in range(len(rings) - 1):
        r0, r1 = rings[k], rings[k + 1]
        if len(r0) == 1 and len(r1) > 1:
            for i in range(segs):
                bm.faces.new((r0[0], r1[(i + 1) % segs], r1[i]))
        elif len(r1) == 1 and len(r0) > 1:
            for i in range(segs):
                bm.faces.new((r0[i], r0[(i + 1) % segs], r1[0]))
        elif len(r0) > 1 and len(r1) > 1:
            for i in range(segs):
                bm.faces.new((r0[i], r0[(i + 1) % segs], r1[(i + 1) % segs], r1[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name + "_Mesh")
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    ob.data.materials.append(mat)
    bpy.context.collection.objects.link(ob)
    assign_cyl_uv(ob, uv_quad)
    shade_smooth_sharp(ob, smooth_angle)
    return ob


def make_ribbed_grip_sleeve(name, mat, z0=-0.074, z1=0.074, ribs=6, r_groove=0.0107, r_peak=0.0115, segs=10):
    """Durchgehende Lederwicklung r = 0,0107..0,0115 m (faust_einhand.json:140)."""
    prof = [(0.0, z0), (r_groove, z0)]
    dz = (z1 - z0) / ribs
    for k in range(ribs):
        za = z0 + k * dz
        prof.append((r_peak, za + dz * 0.42))
        prof.append((r_groove, za + dz * 0.96))
    prof.append((0.0, z1))
    return make_lathe_uv(name, prof, segs, mat, UV_LEATHER, smooth_angle=52.0)


def make_clean_torus(name, loc, rot, major_r, minor_r, maj_seg, min_seg, mat, uv_quad, scale=None):
    bpy.ops.mesh.primitive_torus_add(
        major_segments=maj_seg, minor_segments=min_seg,
        major_radius=major_r, minor_radius=minor_r,
        location=loc, rotation=rot,
    )
    ob = bpy.context.active_object
    ob.name = name
    if scale is not None:
        ob.scale = scale
        bpy.ops.object.transform_apply(scale=True)
    ob.data.materials.append(mat)
    assign_cyl_uv(ob, uv_quad)
    shade_smooth_sharp(ob, 52.0)
    return ob


def diamond_blade_rings(name, rings_zwth, mat):
    bm = bmesh.new()
    rvs = []
    for z, rx, ry in rings_zwth:
        if rx <= 1e-6:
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
    me = bpy.data.meshes.new(name + "_Mesh")
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    ob.data.materials.append(mat)
    bpy.context.collection.objects.link(ob)
    assign_cyl_uv(ob, UV_STEEL)
    shade_smooth_sharp(ob, 26.0)
    return ob


def join_and_export(target_name, out_path):
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    bpy.ops.object.select_all(action="DESELECT")
    for m in meshes:
        m.select_set(True)
    bpy.context.view_layer.objects.active = meshes[0]
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    if len(meshes) > 1:
        bpy.ops.object.join()
    joined = bpy.context.view_layer.objects.active
    joined.name = target_name
    joined.data.name = target_name + "_Mesh"
    for m in joined.data.materials:
        if m and m.use_nodes:
            bsdf = m.node_tree.nodes.get("Principled BSDF")
            if bsdf:
                bsdf.inputs["Metallic"].default_value = 0.0
                bsdf.inputs["Roughness"].default_value = 0.92
    bpy.ops.outliner.orphans_purge(do_local_ids=True, do_linked_ids=True, do_recursive=True)
    tris = sum(len(p.vertices) - 2 for p in joined.data.polygons)
    bpy.ops.export_scene.gltf(
        filepath=str(out_path),
        export_format="GLB",
        export_texcoords=True,
        export_normals=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
        export_yup=True,
        export_apply=True,
    )
    print(f"EXPORTED {os.path.basename(out_path):28s} tris={tris:4d} bytes={os.path.getsize(out_path)}")


def build_streitkolben(atlas_path=ATLAS_HELL_PATH):
    clear_scene()
    mat = make_atlas_material(atlas_path)
    make_lathe_uv("Kolben_Schaft", [
        (0.0, -0.145), (0.014, -0.138), (0.024, -0.122), (0.022, -0.106), (0.013, -0.095),
        (0.0098, -0.080), (0.0098, 0.080), (0.015, 0.096), (0.0125, 0.112), (0.014, 0.400),
        (0.022, 0.425), (0.026, 0.560), (0.018, 0.590), (0.0, 0.655),
    ], 14, mat, UV_STEEL, 38.0)
    make_ribbed_grip_sleeve("Kolben_Wickel", mat, z0=-0.074, z1=0.074, ribs=6, segs=10)
    for zr, rr, tag in ((-0.088, 0.014, "U"), (0.094, 0.016, "O"), (0.422, 0.023, "KU"), (0.566, 0.021, "KO")):
        make_clean_torus(f"Kolben_Ring_{tag}", (0, 0, zr), (0, 0, 0), rr, 0.0038, 10, 5, mat, UV_BRONZE)
    for i in range(6):
        ang = i * (math.tau / 6.0)
        nx, ny = math.cos(ang), math.sin(ang)
        tx, ty = -ny, nx
        bm = bmesh.new()
        fl_pts = [
            (0.424, 0.020, 0.036, 0.0055, 0.0022),
            (0.455, 0.022, 0.052, 0.0060, 0.0022),
            (0.495, 0.023, 0.072, 0.0062, 0.0020),
            (0.530, 0.022, 0.060, 0.0058, 0.0020),
            (0.566, 0.018, 0.032, 0.0048, 0.0018),
        ]
        rings = []
        for zv, ri, ro, ti, to in fl_pts:
            rings.append([
                bm.verts.new(Vector((nx * ri + tx * ti, ny * ri + ty * ti, zv))),
                bm.verts.new(Vector((nx * ro + tx * to, ny * ro + ty * to, zv))),
                bm.verts.new(Vector((nx * ro - tx * to, ny * ro - ty * to, zv))),
                bm.verts.new(Vector((nx * ri - tx * ti, ny * ri - ty * ti, zv))),
            ])
        for k in range(len(rings) - 1):
            r0, r1 = rings[k], rings[k + 1]
            for s in range(4):
                bm.faces.new((r0[s], r0[(s + 1) % 4], r1[(s + 1) % 4], r1[s]))
        bm.faces.new(rings[0][::-1])
        bm.faces.new(rings[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        me = bpy.data.meshes.new(f"Kolben_Flansch_{i}_Mesh")
        bm.to_mesh(me)
        bm.free()
        ob = bpy.data.objects.new(f"Kolben_Flansch_{i}", me)
        ob.data.materials.append(mat)
        bpy.context.collection.objects.link(ob)
        assign_cyl_uv(ob, UV_STEEL)
        shade_smooth_sharp(ob, 34.0)
    add_marker("Grip_R", (0, 0, 0.0))
    add_marker("Grip_L", (0, 0, 0.0))
    add_marker("Tip", (0, 0, 0.655))
    join_and_export("Mace", OUT_DIR / "waffen_streitkolben.glb")


def build_streitaxt():
    clear_scene()
    mat = make_atlas_material()
    make_lathe_uv("Axt_Schaft", [
        (0.0, -0.155), (0.018, -0.140), (0.015, -0.115), (0.0105, -0.085),
        (0.0105, 0.085), (0.015, 0.110), (0.0155, 0.620), (0.0, 0.620),
    ], 14, mat, UV_WOOD, 44.0)
    make_ribbed_grip_sleeve("Axt_Wickel", mat, z0=-0.076, z1=0.076, ribs=7, segs=12)
    for zr, rr, tag in ((-0.095, 0.0145, "U"), (0.095, 0.015, "O")):
        make_clean_torus(f"Axt_Ring_{tag}", (0, 0, zr), (0, 0, 0), rr, 0.0035, 14, 6, mat, UV_BRONZE)
    bpy.ops.mesh.primitive_cube_add(size=1.0, location=(0, 0, 0.54))
    aeye = bpy.context.active_object
    aeye.name = "Axt_Auge"
    aeye.scale = (0.056, 0.044, 0.110)
    bpy.ops.object.transform_apply(scale=True)
    add_bevel(aeye, 0.004, 1)
    aeye.data.materials.append(mat)
    assign_cyl_uv(aeye, UV_STEEL)
    shade_smooth_sharp(aeye, 34.0)
    bm = bmesh.new()
    profile = [
        (0.024, 0.490, 0.015), (0.024, 0.590, 0.015), (0.102, 0.618, 0.010),
        (0.175, 0.662, 0.0028), (0.192, 0.555, 0.0028), (0.170, 0.438, 0.0028), (0.100, 0.468, 0.010),
    ]
    fv = [bm.verts.new(Vector((x, th, z))) for x, z, th in profile]
    bv = [bm.verts.new(Vector((x, -th, z))) for x, z, th in profile]
    bm.faces.new(fv)
    bm.faces.new(list(reversed(bv)))
    for i in range(len(profile)):
        j = (i + 1) % len(profile)
        bm.faces.new((fv[i], bv[i], bv[j], fv[j]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    am = bpy.data.meshes.new("Axt_Blatt_Mesh")
    bm.to_mesh(am)
    bm.free()
    abl = bpy.data.objects.new("Axt_Blatt", am)
    abl.data.materials.append(mat)
    bpy.context.collection.objects.link(abl)
    assign_cyl_uv(abl, UV_STEEL)
    shade_smooth_sharp(abl, 28.0)
    bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.022, radius2=0.0035, depth=0.115, location=(-0.068, 0, 0.54), rotation=(0, math.radians(-90), 0))
    asp = bpy.context.active_object
    asp.name = "Axt_Dorn"
    asp.data.materials.append(mat)
    assign_cyl_uv(asp, UV_STEEL)
    shade_smooth_sharp(asp, 30.0)
    bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.016, radius2=0.0035, depth=0.080, location=(0, 0, 0.635), rotation=(0, 0, math.radians(45)))
    atp = bpy.context.active_object
    atp.name = "Axt_Spitze"
    atp.data.materials.append(mat)
    assign_cyl_uv(atp, UV_STEEL)
    shade_smooth_sharp(atp, 30.0)
    add_marker("Grip_R", (0, 0, 0.0))
    add_marker("Grip_L", (0, 0, 0.0))
    add_marker("Tip", (0.192, 0, 0.555))
    join_and_export("Battleaxe", OUT_DIR / "waffen_streitaxt.glb")


def build_morgenstern(atlas_path=ATLAS_HELL_PATH):
    clear_scene()
    mat = make_atlas_material(atlas_path)
    make_lathe_uv("Morgenstern_Schaft", [
        (0.0, -0.145), (0.018, -0.132), (0.014, -0.105), (0.0105, -0.082),
        (0.0105, 0.082), (0.0145, 0.105), (0.0155, 0.500), (0.0, 0.500),
    ], 14, mat, UV_WOOD, 44.0)
    make_ribbed_grip_sleeve("Morgenstern_Wickel", mat, z0=-0.074, z1=0.074, ribs=7, segs=12)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=14, ring_count=9, radius=0.066, location=(0, 0, 0.545))
    ball = bpy.context.active_object
    ball.name = "Morgenstern_Kugel"
    ball.data.materials.append(mat)
    assign_cyl_uv(ball, UV_STEEL)
    shade_smooth_sharp(ball, 52.0)
    make_clean_torus("Morgenstern_Ring", (0, 0, 0.478), (0, 0, 0), 0.024, 0.005, 14, 6, mat, UV_BRONZE)
    spike_dirs = [(0, 0, 1)]
    for i in range(6):
        a = i * math.tau / 6.0
        spike_dirs.append((math.cos(a), math.sin(a), 0.12))
    for i in range(4):
        a = i * math.tau / 4.0 + math.pi / 4.0
        spike_dirs.append((math.cos(a) * 0.72, math.sin(a) * 0.72, 0.68))
    for idx_s, d in enumerate(spike_dirs):
        dv = Vector(d).normalized()
        pos = Vector((0, 0, 0.545)) + dv * 0.080
        bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.013, radius2=0.0025, depth=0.062, location=pos)
        sp = bpy.context.active_object
        sp.name = f"Morgenstern_Dorn_{idx_s}"
        sp.rotation_mode = "QUATERNION"
        sp.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(dv)
        bpy.ops.object.transform_apply(rotation=True)
        sp.data.materials.append(mat)
        assign_cyl_uv(sp, UV_STEEL)
        shade_smooth_sharp(sp, 30.0)
    add_marker("Grip_R", (0, 0, 0.0))
    add_marker("Tip", (0, 0, 0.655))
    join_and_export("Morningstar", OUT_DIR / "waffen_morgenstern.glb")


def build_speer():
    clear_scene()
    mat = make_atlas_material()
    make_lathe_uv("Speer_Schaft", [
        (0.0, -0.68), (0.013, -0.56), (0.013, -0.10), (0.0105, -0.08), (0.0105, 0.08),
        (0.014, 0.12), (0.0145, 1.08), (0.0, 1.08),
    ], 14, mat, UV_WOOD, 44.0)
    make_ribbed_grip_sleeve("Speer_Wickel", mat, z0=-0.076, z1=0.076, ribs=7, segs=12)
    make_lathe_uv("Speer_Schuh", [(0.0, -0.74), (0.007, -0.68), (0.0145, -0.54), (0.0, -0.54)], 12, mat, UV_STEEL, 36.0)
    make_lathe_uv("Speer_Tuelle", [(0.0, 1.02), (0.0165, 1.02), (0.0185, 1.08), (0.012, 1.22), (0.0, 1.22)], 14, mat, UV_STEEL, 36.0)
    make_clean_torus("Speer_Bund", (0, 0, 1.08), (0, 0, 0), 0.018, 0.0042, 14, 6, mat, UV_BRONZE)
    diamond_blade_rings("Speer_Klinge", [
        (1.20, 0.016, 0.010), (1.26, 0.044, 0.012), (1.36, 0.036, 0.010),
        (1.48, 0.019, 0.0065), (1.58, 0.0, 0.0),
    ], mat)
    add_marker("Grip_R", (0, 0, 0.0))
    add_marker("Grip_L", (0, 0, -0.30))
    add_marker("Tip", (0, 0, 1.58))
    join_and_export("Spear", OUT_DIR / "waffen_speer.glb")


if __name__ == "__main__":
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    build_all = "--alle" in argv
    generate_atlas(ATLAS_HELL_PATH, bright_steel=True)
    if build_all:
        generate_atlas(ATLAS_PATH, bright_steel=False)
    try:
        build_streitkolben(ATLAS_HELL_PATH)
        build_morgenstern(ATLAS_HELL_PATH)
        if build_all:
            build_streitaxt()
            build_speer()
    finally:
        for p in (ATLAS_PATH, ATLAS_HELL_PATH):
            if os.path.exists(p):
                os.remove(p)
    print("STUFE2_1H_DONE")

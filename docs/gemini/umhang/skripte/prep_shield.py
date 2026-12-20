import bpy
import os
from mathutils import Vector

OUT_DIR = os.environ.get("PROBE_UMHANG_DIR", r"C:\Bornim\probe_umhang")
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.fbx(filepath=os.path.join(OUT_DIR, "src", "shield", "woden_shield_metal_frame.fbx"))

meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
print("SHIELD MESHES:", [m.name for m in meshes])

bpy.ops.object.select_all(action="DESELECT")
for m in meshes:
    m.select_set(True)
bpy.context.view_layer.objects.active = meshes[0]
if len(meshes) > 1:
    bpy.ops.object.join()
sh = bpy.context.view_layer.objects.active
sh.name = "Rueckenschild"

# Apply transforms and compute bounding box
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
vs = [v.co for v in sh.data.vertices]
mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
sz = mx - mn
center = (mn + mx) * 0.5
print("RAW SIZE:", [round(x, 3) for x in sz], "CENTER:", [round(x, 3) for x in center])

# Center origin
for v in sh.data.vertices:
    v.co -= center

# Scale largest dimension to 0.60 m
max_dim = max(sz.x, sz.y, sz.z)
s = 0.60 / max(1e-6, max_dim)
for v in sh.data.vertices:
    v.co *= s

# Rotate so thinnest axis (shield thickness!) is along Y in Blender (= Z in Godot!)
dims = [sz.x, sz.y, sz.z]
thin_idx = dims.index(min(dims))
print("THIN AXIS INDEX (0=X,1=Y,2=Z):", thin_idx)
if thin_idx == 0:
    sh.rotation_euler = (0.0, 0.0, 1.5707963)
elif thin_idx == 2:
    sh.rotation_euler = (1.5707963, 0.0, 0.0)
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)

# Verify final bounds
vs = [v.co for v in sh.data.vertices]
print("FINAL SIZE (Blender X,Y,Z):", [round(max(v.x for v in vs)-min(v.x for v in vs), 3),
                                     round(max(v.y for v in vs)-min(v.y for v in vs), 3),
                                     round(max(v.z for v in vs)-min(v.z for v in vs), 3)])

# If any material uses missing image, give clean medieval wood + iron tones
for i, mat in enumerate(sh.data.materials):
    if mat and mat.use_nodes:
        bsdf = mat.node_tree.nodes.get("Principled BSDF")
        if bsdf:
            # Remove broken image links if any
            if not bsdf.inputs["Base Color"].is_linked:
                if i == 0:
                    bsdf.inputs["Base Color"].default_value = (0.34, 0.21, 0.11, 1.0)
                    bsdf.inputs["Roughness"].default_value = 0.80
                else:
                    bsdf.inputs["Base Color"].default_value = (0.28, 0.30, 0.33, 1.0)
                    bsdf.inputs["Metallic"].default_value = 0.82
                    bsdf.inputs["Roughness"].default_value = 0.42
if not sh.data.materials:
    m = bpy.data.materials.new("Mat_Schild_Holz")
    m.use_nodes = True
    bsdf = m.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (0.34, 0.21, 0.11, 1.0)
    bsdf.inputs["Roughness"].default_value = 0.80
    sh.data.materials.append(m)

out = os.path.join(OUT_DIR, "godot_test", "schild.glb")
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", use_selection=True, export_yup=True)
print("EXPORTED SHIELD:", out)

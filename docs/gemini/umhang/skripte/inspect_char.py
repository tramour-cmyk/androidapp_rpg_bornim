import bpy
import json
import os
from mathutils import Vector

OUT_DIR = os.environ.get("PROBE_UMHANG_DIR", r"C:\Bornim\probe_umhang")
bpy.ops.wm.open_mainfile(filepath=os.path.join(OUT_DIR, "src", "Regular_Male_FullBody.blend"))

info = {"objects": [], "bones": {}, "bbox": {}}
for obj in bpy.data.objects:
    entry = {"name": obj.name, "type": obj.type}
    if obj.type == "MESH":
        verts_w = [obj.matrix_world @ v.co for v in obj.data.vertices]
        xs = [v.x for v in verts_w]
        ys = [v.y for v in verts_w]
        zs = [v.z for v in verts_w]
        entry["verts"] = len(obj.data.vertices)
        entry["faces"] = len(obj.data.polygons)
        entry["min"] = [round(min(xs), 4), round(min(ys), 4), round(min(zs), 4)]
        entry["max"] = [round(max(xs), 4), round(max(ys), 4), round(max(zs), 4)]
    info["objects"].append(entry)
    if obj.type == "ARMATURE":
        info["armature_name"] = obj.name
        key_bones = [
            "root", "pelvis", "spine_01", "spine_02", "spine_03",
            "neck_01", "head", "Head",
            "clavicle_l", "clavicle_r", "upperarm_l", "upperarm_r",
            "thigh_l", "thigh_r", "calf_l", "calf_r", "foot_l", "foot_r",
        ]
        for b in obj.data.bones:
            if b.name in key_bones:
                h = obj.matrix_world @ b.head_local
                t = obj.matrix_world @ b.tail_local
                info["bones"][b.name] = {
                    "head": [round(h.x, 4), round(h.y, 4), round(h.z, 4)],
                    "tail": [round(t.x, 4), round(t.y, 4), round(t.z, 4)],
                    "parent": b.parent.name if b.parent else None,
                }
        info["bone_count"] = len(obj.data.bones)

# Determine facing direction using head/face or foot toes
with open(os.path.join(OUT_DIR, "char_info.json"), "w", encoding="utf-8") as f:
    json.dump(info, f, indent=2)
print("SAVED char_info.json")
print(json.dumps(info, indent=2))

# (9) 170 (Chef 16.12., 16:37 „169b und 170.“; Vorlage Sokrates 16:13: Schlag von oben als Dolchhieb gegen flache Ziele; Funde Lübeck
# /mnt/project-files/luebeck/funde.md): Sword_Heavy_D aus der UAL2 (CC0, gleiches Geruest wie der Kaufkoerper, keine Uebertragung)
# als eigene Datei dolch-bewegungen.glb, wie sturz-/schuss-bewegungen.glb (figur.gd laedt sie gleich). Name im Spiel: Dolch_oben.
# Welche Lagen ihn waehlen, rechnet die Ebene (form_je_art angriffe, mass_2188).
# Aufruf: KAUF=<kaufpakete> ZIEL=<ordner> bl/bin/python -I dolch_kampf.py   -> <ZIEL>/dolch-bewegungen.glb, dolch-bewegungen.json
import bpy, os, sys, json, glob

KAUF = os.environ.get('KAUF', '')
ZIEL = os.environ['ZIEL']
BEW = {'Dolch_oben': 'Sword_Heavy_D'}     # Name im Spiel: Bewegung der UAL2

f = sorted(glob.glob(os.path.join(KAUF, '**', 'Unreal-Godot', 'UAL2.glb'), recursive=True)) if KAUF else []
if not f: raise SystemExit('UAL2.glb fehlt (KAUF)')
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.render.fps = 30
bpy.ops.import_scene.gltf(filepath=f[0])
arm = next(o for o in bpy.data.objects if o.type == 'ARMATURE')
for o in [o for o in bpy.data.objects if o != arm]: bpy.data.objects.remove(o)
neu = {v: k for k, v in BEW.items()}
for a in list(bpy.data.actions):
    if a.name in neu:
        a.name = neu[a.name]; a.use_fake_user = True
    else:
        bpy.data.actions.remove(a)
fehlt = [k for k in BEW if k not in bpy.data.actions]
if fehlt: raise SystemExit('fehlt in UAL2: %s' % fehlt)
if arm.animation_data: arm.animation_data.action = None
for pb in arm.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True)
os.makedirs(ZIEL, exist_ok=True)
out = os.path.join(ZIEL, 'dolch-bewegungen.glb')
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', use_selection=True, export_animations=True,
                          export_animation_mode='ACTIONS', export_skins=True, export_force_sampling=True)
json.dump({'bewegungen': sorted(a.name for a in bpy.data.actions), 'dauer': {a.name: round((a.frame_range[1] - a.frame_range[0]) / 30.0, 3) for a in bpy.data.actions}},
          open(os.path.join(ZIEL, 'dolch-bewegungen.json'), 'w'), indent=1, ensure_ascii=False)
print('DOLCH BEWEGUNGEN OK', out, os.path.getsize(out), sorted(a.name for a in bpy.data.actions))

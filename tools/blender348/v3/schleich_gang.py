# Schleichen (Chef 28.12., 15:46): geduckter Gang und geduckter Stand aus der UAL Pro (UAL1.glb, gleiches Geruest wie der Kaufkoerper,
# keine Uebertragung) als eigene Datei schleich-bewegungen.glb wie dolch-bewegungen.glb. Die Namen beginnen mit „Gehen_“ und „Stehen_“,
# damit held.gd wechsel(), takt() und die Tritte der Kleidung und des Klangs sie wie Gang und Stand behandeln.
# Aufruf: KAUF=<kaufpakete> ZIEL=<ordner> bl/bin/python -I schleich_gang.py   -> <ZIEL>/schleich-bewegungen.glb
import bpy, os, glob, math
from mathutils import Matrix

KAUF = os.environ.get('KAUF', '')
ZIEL = os.environ['ZIEL']
BEW = {'Gehen_Schleichen': 'Crouch_Fwd_Loop', 'Stehen_Schleichen': 'Crouch_Idle_Loop'}     # Name im Spiel: Bewegung der UAL1

f = sorted(glob.glob(os.path.join(KAUF, '**', 'Unreal-Godot', 'UAL1.glb'), recursive=True)) if KAUF else []
if not f: raise SystemExit('UAL1.glb fehlt (KAUF)')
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
if fehlt: raise SystemExit('fehlt in UAL1: %s' % fehlt)


def spiele(a):
    arm.animation_data_create(); arm.animation_data.action = a
    if hasattr(arm.animation_data, 'action_slot') and a.slots: arm.animation_data.action_slot = a.slots[0]


# Stehen_Schleichen_R: der Stand mit dem anderen Fuss vorn, damit der Halt aus jedem Schritt kurz bleibt (sonst fuhren die Beine beim
# Anhalten durcheinander und 12 cm in den Boden). Der Gang beginnt genau in der Haltung des Stands; sein halber Umlauf ist die gespiegelte
# Haltung. Beine und Becken stehen so, der Oberkoerper regt sich wie in der Quelle (Drehung gegen ihr erstes Bild)
OBEN = ('spine', 'neck', 'Head', 'head', 'clavicle', 'upperarm', 'lowerarm', 'hand')
scn = bpy.context.scene
gang, stand = bpy.data.actions['Gehen_Schleichen'], bpy.data.actions['Stehen_Schleichen']
spiele(gang); scn.frame_set(int(round(gang.frame_range[1] / 2.0)))
halb = {pb.name: pb.matrix_basis.copy() for pb in arm.pose.bones}
spiele(stand); scn.frame_set(0)
null = {pb.name: pb.matrix_basis.inverted() for pb in arm.pose.bones}
bilder = []
for i in range(int(stand.frame_range[1]) + 1):
    scn.frame_set(i)
    bilder.append({pb.name: pb.matrix_basis.copy() for pb in arm.pose.bones if pb.name.startswith(OBEN)})
rechts = bpy.data.actions.new('Stehen_Schleichen_R'); rechts.use_fake_user = True
spiele(rechts)
for i, b in enumerate(bilder):
    for pb in arm.pose.bones:
        m = halb[pb.name] @ null[pb.name] @ b[pb.name] if pb.name in b else halb[pb.name]
        pb.rotation_mode = 'QUATERNION'
        pb.location, pb.rotation_quaternion = m.to_translation(), m.to_quaternion()
        pb.keyframe_insert('location', frame=i); pb.keyframe_insert('rotation_quaternion', frame=i)

# Blick nach vorn (Bello 28.12.: „Der Held schaut beim Schleichen auf den Boden“): in der Quelle liegt die Brust waagerecht und der Kopf
# hängt um 39 bis 47 Grad. Rücken, Hals und Kopf richten sich um HEBEN Grad je Gelenk auf, um die Querachse der Figur; die Oberarme drehen
# zurück und hängen wie in der Quelle. Beine und Takt bleiben. In allen drei Bewegungen gleich, so bleibt der Stand die Haltung des Gangs
HEBEN = [('spine_01', 6), ('spine_02', 8), ('spine_03', 9), ('neck_01', 10), ('Head', 9), ('upperarm_l', -14), ('upperarm_r', -14)]
for a in (gang, stand, rechts):
    spiele(a)
    bilder = []
    for i in range(int(a.frame_range[1]) + 1):
        scn.frame_set(i)
        for n, grad in HEBEN:
            pb = arm.pose.bones[n]
            ort = Matrix.Translation(pb.matrix.to_translation())
            pb.matrix = ort @ Matrix.Rotation(math.radians(-grad), 4, 'X') @ ort.inverted() @ pb.matrix
            bpy.context.view_layer.update()
        bilder.append({n: arm.pose.bones[n].matrix_basis.to_quaternion() for n, _ in HEBEN})
    for n, _ in HEBEN: arm.pose.bones[n].rotation_mode = 'QUATERNION'
    for i, b in enumerate(bilder):
        for n in b:
            if i and b[n].dot(bilder[i - 1][n]) < 0: b[n].negate()
            arm.pose.bones[n].rotation_quaternion = b[n]
            arm.pose.bones[n].keyframe_insert('rotation_quaternion', frame=i)
arm.animation_data.action = None
for pb in arm.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True)
os.makedirs(ZIEL, exist_ok=True)
out = os.path.join(ZIEL, 'schleich-bewegungen.glb')
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', use_selection=True, export_animations=True,
                          export_animation_mode='ACTIONS', export_skins=True, export_force_sampling=True)
print('SCHLEICH BEWEGUNGEN OK', out, os.path.getsize(out), sorted(a.name for a in bpy.data.actions))

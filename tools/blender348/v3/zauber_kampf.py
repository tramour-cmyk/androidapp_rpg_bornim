# Auftrag 22 (Chef 24.12., 11:49): Zauberbewegungen Wiz_Cast02 (Glutstrahlen / RAYS) und Wiz_Cast05 (Flammenfaecher / BURNING_HANDS)
# aus dem gekauften Protofactor-Satz „ANIMSET WIZARD“ (Ultimate Animation Collection – Wizard Animset) auf das Geruest der UAL
# (gleich dem Kaufkoerper) als eigene Datei zauber-bewegungen.glb (figur.gd laedt sie wie stab-bewegungen.bin).
# Aufruf: KAUF=<kaufpakete> ZIEL=<ordner> bl/bin/python -I zauber_kampf.py   -> <ZIEL>/zauber-bewegungen.glb, zauber-bewegungen.json
import bpy
import glob
import json
import os
import subprocess
import sys
import tempfile

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HIER))
import kaufquelle

KAUF = os.environ.get('KAUF', '')
ZIEL = os.environ['ZIEL']
BEW = {
    'Wiz_Cast02': 'CastSpell2Wizard',
    'Wiz_Cast05': 'CastSpell5Wizard',
}

ual = sorted(glob.glob(os.path.join(KAUF, '**', 'Unreal-Godot', 'UAL1.glb'), recursive=True)) if KAUF else []
if not ual:
    raise SystemExit('UAL1.glb fehlt (KAUF)')

tmp = tempfile.mkdtemp()
dateien = {}
for name, datei in BEW.items():
    src = kaufquelle.finde(KAUF, 'Humanoid@%s.fbx' % datei, 'WIZARD')
    if not src:
        raise SystemExit('fehlt: Humanoid@%s.fbx' % datei)
    out = os.path.join(tmp, name + '.glb')
    env = dict(os.environ, QUELLE=src, ZIEL=ual[0], NAME=name, OUT=out, BECKEN='bein')
    r = subprocess.run([sys.executable, '-I', os.path.join(HIER, 'zauber385.py')], env=env, capture_output=True, text=True)
    if r.returncode or not os.path.exists(out):
        print(r.stdout[-800:], r.stderr[-800:])
        raise SystemExit('nicht uebertragen: ' + name)
    print('ZAUBER', name, ' '.join(l for l in r.stdout.splitlines() if l.startswith(('ZAUBER385', 'ABWEICHUNG'))))
    dateien[name] = out

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.render.fps = 30
arm = None
for name, out in dateien.items():
    vorher = set(bpy.data.objects)
    va = set(bpy.data.actions)
    bpy.ops.import_scene.gltf(filepath=out)
    q = next(o for o in bpy.data.objects if o.type == 'ARMATURE' and o not in vorher)
    for o in [o for o in bpy.data.objects if o not in vorher and o != q]:
        bpy.data.objects.remove(o)
    for x in [x for x in bpy.data.actions if x not in va]:
        x.name = name
        x.use_fake_user = True
    if arm is None:
        arm = q
    else:
        bpy.data.objects.remove(q)

if arm.animation_data:
    arm.animation_data.action = None
for pb in arm.pose.bones:
    pb.rotation_quaternion = (1, 0, 0, 0)
    pb.location = (0, 0, 0)
bpy.ops.object.select_all(action='DESELECT')
arm.select_set(True)
os.makedirs(ZIEL, exist_ok=True)
out = os.path.join(ZIEL, 'zauber-bewegungen.glb')
bpy.ops.export_scene.gltf(
    filepath=out,
    export_format='GLB',
    use_selection=True,
    export_animations=True,
    export_animation_mode='ACTIONS',
    export_skins=True,
    export_force_sampling=True,
)
with open(os.path.join(ZIEL, 'zauber-bewegungen.json'), 'w', encoding='utf-8') as f:
    json.dump(
        {
            'bewegungen': sorted(a.name for a in bpy.data.actions),
            'dauer': {a.name: round((a.frame_range[1] - a.frame_range[0]) / 30.0, 3) for a in bpy.data.actions},
        },
        f,
        indent=1,
        ensure_ascii=False,
    )
print('ZAUBER BEWEGUNGEN OK', out, os.path.getsize(out), sorted(a.name for a in bpy.data.actions))

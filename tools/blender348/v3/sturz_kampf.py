# 438a (Chef 01.11.: Hinfallen und Aufstehen aus dem Paket der Waffe; 10.12., 20:12: „1 bis 4 ist okay“; 22:18: der frühere Versuch
# scheiterte, „weil sich der Held dann ständig selbst mit dem Schwert eigentlich abgestochen hat“): Sturz und Aufstehen des
# Kaufhelden als eigene Datei sturz-bewegungen.glb auf dem Geruest der UAL (wie kampf-bewegungen.glb; figur.gd laedt beide gleich).
# Je Paar eine Bewegung „Sturz_<lage>“ und „Auf_<lage>“; zauber385.py uebertraegt wie die SS_-Bewegungen in held_kampf.py.
# Aufruf: KAUF=<kaufpakete> ZIEL=<ordner> bl/bin/python -I sturz_kampf.py   -> <ZIEL>/sturz-bewegungen.glb, sturz-bewegungen.json
import bpy, os, sys, json, subprocess, tempfile

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
sys.path.insert(0, os.path.dirname(HIER))
import kaufquelle
import geruest as GE

KAUF = os.environ.get('KAUF', '')
ZIEL = os.environ['ZIEL']
# Lage: (Satz, Suchwort des Pakets, Fall, Aufstehen, Ruhe fuer das Angleichen)
PAARE = {
    'vorn': ('Humanoid@%sS&S.fbx', 'SWORD&SHIELD', 'DeathFront', 'GetBackUpFront', 'IdleCombat'),
    'links': ('Humanoid@%sS&S.fbx', 'SWORD&SHIELD', 'DeathLeft', 'GetBackUpLeft', 'IdleCombat'),
    'rechts': ('Humanoid@%sS&S.fbx', 'SWORD&SHIELD', 'DeathRight', 'GetBackUpRight', 'IdleCombat'),
    'rueck': ('Humanoid@%sS&S.fbx', 'SWORD&SHIELD', 'DeathBack', 'GetBackUpBack', 'IdleCombat'),
}
if os.environ.get('PAARE'): PAARE = {k: v for k, v in PAARE.items() if k in os.environ['PAARE'].split(',')}

pro = GE.ual_pro()
if not pro: raise SystemExit('UAL Pro fehlt (KAUF)')
tmp = tempfile.mkdtemp()
fertig = []
for lage, (muster, wer, fall, auf, ruhe) in PAARE.items():
    for name, n in (('Sturz_' + lage, fall), ('Auf_' + lage, auf)):
        src = kaufquelle.finde(KAUF, muster % n, wer)
        if not src: raise SystemExit('fehlt %s' % (muster % n))
        out = os.path.join(tmp, name + '.glb')
        env = dict(os.environ, QUELLE=src, ZIEL=pro, NAME=name, OUT=out, BECKEN='bein')
        if name.startswith('Auf_'): env['RUHE'] = kaufquelle.finde(KAUF, muster % ruhe, wer)
        r = subprocess.run([sys.executable, '-I', os.path.join(HIER, 'zauber385.py')], env=env, capture_output=True, text=True)
        if r.returncode or not os.path.exists(out):
            print(r.stdout[-600:], r.stderr[-600:]); raise SystemExit('%s nicht uebertragen' % name)
        print('STURZ', name, ' '.join(l for l in r.stdout.splitlines() if l.startswith(('ZAUBER385', 'ABWEICHUNG'))))
        fertig.append((name, out))

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.render.fps = 30
arm = None
for name, out in fertig:
    vorher = set(bpy.data.objects); va = set(bpy.data.actions)
    bpy.ops.import_scene.gltf(filepath=out)
    neu = [o for o in bpy.data.objects if o not in vorher]
    a = next(x for x in bpy.data.actions if x not in va)
    a.name = name; a.use_fake_user = True
    q = next(o for o in neu if o.type == 'ARMATURE')
    if arm is None:
        arm = q
        for o in [o for o in neu if o != q]: bpy.data.objects.remove(o)
    else:
        for o in neu: bpy.data.objects.remove(o)


if arm.animation_data: arm.animation_data.action = None
for pb in arm.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True)
os.makedirs(ZIEL, exist_ok=True)
out = os.path.join(ZIEL, 'sturz-bewegungen.glb')
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', use_selection=True, export_animations=True,
                          export_animation_mode='ACTIONS', export_skins=True, export_force_sampling=True)
json.dump({'bewegungen': sorted(a.name for a in bpy.data.actions), 'paare': sorted(PAARE)},
          open(os.path.join(ZIEL, 'sturz-bewegungen.json'), 'w'), indent=1, ensure_ascii=False)
print('STURZ BEWEGUNGEN OK', out, os.path.getsize(out), sorted(a.name for a in bpy.data.actions))

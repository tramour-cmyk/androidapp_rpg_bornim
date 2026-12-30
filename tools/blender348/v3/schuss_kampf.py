# (7) Teil B (Auftrag /mnt/project-files/sokrates/schritt-7-auftrag.md; Chef 06.12., 19:28: Schuss für Held und Söldner; 10.12., 20:49:
# „ein richtiger Pfeil. Und der surrt und fliegt.“): die Schussbewegungen aus dem gekauften Bow & Arrow (Protofactor) für den
# Kaufhelden als eigene Datei schuss-bewegungen.glb auf dem Geruest der UAL (wie sturz-bewegungen.glb; figur.gd laedt sie gleich).
# zauber385.py uebertraegt wie in sturz_kampf.py. Welche davon das Spiel spielt und wann der Pfeil fliegt: godot/regeln/schuss_held.json.
# Aufruf: KAUF=<kaufpakete> ZIEL=<ordner> bl/bin/python -I schuss_kampf.py   -> <ZIEL>/schuss-bewegungen.glb, schuss-bewegungen.json
import bpy, os, sys, json, subprocess, tempfile

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
sys.path.insert(0, os.path.dirname(HIER))
import kaufquelle
import geruest as GE
import zugarm
import bogen_ruhe_pfeil

KAUF = os.environ.get('KAUF', '')
ZIEL = os.environ['ZIEL']
MUSTER, WER = 'Humanoid@%s.fbx', 'BOW&ARROW'
# Name im Spiel: Bewegung des Pakets
BEW = {
    'Schuss_ganz': 'ShootArrowAllInOne',
    'Schuss_pfeil': 'DrawArrow',
    'Schuss_spannen': 'DrawBow',
    'Schuss_anfang': 'ShootArrowStart',
    'Schuss_ende': 'ShootArrowEnd',
    # Ruhe mit Bogen (Chef zu Build 332: die Grundhaltung mit Bogen „sieht nicht nach Schütze aus“; bisher Kampfstehen, die Haltung
    # für Klinge und Schild). Nur im Bau; welche das Spiel wann spielt, wählt figur.gd _idle
    'Bogen_ruhe': 'IdleBreatheBow',
    'Bogen_umsehen': 'IdleLookAroundBow',
    'Bogen_ruhe_pfeil': 'IdleBreatheBowLoaded',
    'Bogen_zielen': 'IdleBowAiming',
    'Bogen_heben': 'IdleBowToIdleBowAiming',
    'Bogen_heben_pfeil': 'IdleBowLoadedToIdleBowAiming',
}
if os.environ.get('BEW'): BEW = {k: v for k, v in BEW.items() if k in os.environ['BEW'].split(',')}

pro = GE.ual_pro()
if not pro: raise SystemExit('UAL Pro fehlt (KAUF)')
tmp = tempfile.mkdtemp()
fertig = []
for name, n in BEW.items():
    src = kaufquelle.finde(KAUF, MUSTER % n, WER)
    if not src: raise SystemExit('fehlt %s' % (MUSTER % n))
    out = os.path.join(tmp, name + '.glb')
    env = dict(os.environ, QUELLE=src, ZIEL=pro, NAME=name, OUT=out, BECKEN='bein')
    r = subprocess.run([sys.executable, '-I', os.path.join(HIER, 'zauber385.py')], env=env, capture_output=True, text=True)
    if r.returncode or not os.path.exists(out):
        print(r.stdout[-600:], r.stderr[-600:]); raise SystemExit('%s nicht uebertragen' % name)
    print('SCHUSS', name, ' '.join(l for l in r.stdout.splitlines() if l.startswith(('ZAUBER385', 'ABWEICHUNG'))))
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

# t332.9 Punkt 4: den Zugarm nach dem Loesen an der Wange halten (zugarm.py); Zeiten aus der Regel des Spiels
REGEL = os.path.join(HIER, '..', '..', '..', 'godot', 'regeln', 'schuss_held.json')
for e in json.load(open(REGEL, encoding='utf-8')).get('bewegungen', []):
    if 'zugarm_halten_bis_s' in e and e.get('name') in bpy.data.actions:
        n = zugarm.halten(arm, e['name'], e['los_s'], e['zugarm_halten_bis_s'], e['zugarm_senken_s'], e['zugarm_frei_s'])
        print('SCHUSS ZUGARM', e['name'], n, 'Bilder gehalten und geblendet')
    if 'kiefer_ab_s' in e and e.get('name') in bpy.data.actions:
        n = zugarm.anker(arm, e['name'], e['los_s'], e['kiefer_ab_s'], e['kiefer_voll_s'], e['zugarm_halten_bis_s'], e['zugarm_frei_s'],
                         e['kiefer_vor_m'], e['kiefer_seite_m'], e['kiefer_hoch_m'])
        print('SCHUSS KIEFER', e['name'], n[0], 'Bilder, Hand %.3f m gerueckt' % n[1])

# K1-021 Haltung B (Chef 30.12.): die Ruhe mit aufgelegtem Pfeil umformen (bogen_ruhe_pfeil.py)
if 'Bogen_ruhe_pfeil' in bpy.data.actions:
    print('SCHUSS BOGEN_B', bogen_ruhe_pfeil.baue(arm, 'Bogen_ruhe_pfeil', fps=30))

if arm.animation_data: arm.animation_data.action = None
for pb in arm.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True)
os.makedirs(ZIEL, exist_ok=True)
out = os.path.join(ZIEL, 'schuss-bewegungen.glb')
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', use_selection=True, export_animations=True,
                          export_animation_mode='ACTIONS', export_skins=True, export_force_sampling=True)
json.dump({'bewegungen': sorted(a.name for a in bpy.data.actions), 'dauer': {a.name: round((a.frame_range[1] - a.frame_range[0]) / 30.0, 3) for a in bpy.data.actions}},
          open(os.path.join(ZIEL, 'schuss-bewegungen.json'), 'w'), indent=1, ensure_ascii=False)
print('SCHUSS BEWEGUNGEN OK', out, os.path.getsize(out), sorted(a.name for a in bpy.data.actions))

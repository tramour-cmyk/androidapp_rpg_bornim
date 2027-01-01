# Paderborn 175 C (Chef 17.12., 08:03 „Den Stock führt man nach vorne und schlägt damit mit der langen Seite auf den Boden“; 08:15
# „Also 175, beides genau als Abwechslung“): zwei Stabschläge aus dem gekauften Protofactor-Satz „2 Handed Melee“ (Bild
# /mnt/project-files/paderborn/stabschlag-kandidaten.png: 1 AttackAForward, 3 JumpAttack) für Held und Gefährten mit Stab, als eigene
# Datei stab-bewegungen.glb wie dolch-bewegungen.glb (figur.gd lädt sie gleich). Übertragung wie die Paraden P2_ (held_kampf.py):
# zauber385.py vom Biped auf das Gerüst der UAL (gleich dem Kaufkörper). Griff und Aufschlag stehen in godot/regeln/stab.json
# (gemessen an der Satzdatei, deren Schwert Blender nicht einliest: KeyError beim FBX-Import wie Blocked1hMelee).
# Aufruf: KAUF=<kaufpakete> ZIEL=<ordner> bl/bin/python -I stab_kampf.py   -> <ZIEL>/stab-bewegungen.glb, stab-bewegungen.json
import bpy, os, sys, json, subprocess, tempfile

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(HIER))
import kaufquelle

KAUF = os.environ.get('KAUF', '')
ZIEL = os.environ['ZIEL']
# P2_IdleCombat (Chef 01.01., 12:00: nach dem Schlag „wie ganz am Anfang“, Hände nicht über Kreuz): Kampfstehen der Zweihandwaffen;
# beginnt in derselben Haltung wie beide Schläge. Vorher stand dort P2_IdleBlock, die gehaltene Abwehr
BEW = {'Stab_vor': 'AttackAForward2HandMelee', 'Stab_sprung': 'JumpAttack2HandMelee', 'P2_IdleCombat': 'IdleCombatB2HandMelee'}     # Name im Spiel: Datei des Satzes

ual = sorted(__import__('glob').glob(os.path.join(KAUF, '**', 'Unreal-Godot', 'UAL1.glb'), recursive=True)) if KAUF else []
if not ual: raise SystemExit('UAL1.glb fehlt (KAUF)')

# Übertragung je Bewegung (zauber385.py), dann eine Datei
tmp = tempfile.mkdtemp()
dateien = {}
for name, datei in BEW.items():
    src = kaufquelle.finde(KAUF, 'Humanoid@%s.fbx' % datei, '2HANDED')
    if not src: raise SystemExit('fehlt: Humanoid@%s.fbx' % datei)
    out = os.path.join(tmp, name + '.glb')
    env = dict(os.environ, QUELLE=src, ZIEL=ual[0], NAME=name, OUT=out, BECKEN='bein')
    r = subprocess.run([sys.executable, '-I', os.path.join(HIER, 'zauber385.py')], env=env, capture_output=True, text=True)
    if r.returncode or not os.path.exists(out):
        print(r.stdout[-800:], r.stderr[-800:]); raise SystemExit('nicht übertragen: ' + name)
    print('STAB', name, ' '.join(l for l in r.stdout.splitlines() if l.startswith(('ZAUBER385', 'ABWEICHUNG'))))
    dateien[name] = out
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.render.fps = 30
arm = None
for name, out in dateien.items():
    vorher = set(bpy.data.objects); va = set(bpy.data.actions)
    bpy.ops.import_scene.gltf(filepath=out)
    q = next(o for o in bpy.data.objects if o.type == 'ARMATURE' and o not in vorher)
    for o in [o for o in bpy.data.objects if o not in vorher and o != q]: bpy.data.objects.remove(o)
    for x in [x for x in bpy.data.actions if x not in va]:
        x.name = name; x.use_fake_user = True
    if arm is None: arm = q
    else: bpy.data.objects.remove(q)
# Schnitt (stab.json „schnitt“): Bilder heraus, in denen das Stabende im Boden steckt; die späteren rücken nach vorn
REGEL = json.load(open(os.path.join(HIER, '..', '..', '..', 'godot', 'regeln', 'stab.json')))
for name, (von, bis) in REGEL.get('schnitt', {}).items():
    a = bpy.data.actions.get(name)
    if a is None: raise SystemExit('Schnitt: Bewegung fehlt ' + name)
    f0 = a.frame_range[0]; n = bis - von + 1
    kurven = [fc for fc in getattr(a, 'fcurves', [])]
    if not kurven:     # Blender 5: Kurven in Ebenen und Streifen
        for ly in a.layers:
            for st in ly.strips:
                for cb in st.channelbags: kurven += list(cb.fcurves)
    f0 = min(fc.keyframe_points[0].co.x for fc in kurven if len(fc.keyframe_points)) - 1     # Schlüssel x ist Bild x im Spiel (gemessen 17.12.)
    for fc in kurven:
        weg = [i for i, k in enumerate(fc.keyframe_points) if f0 + von - 0.01 <= k.co.x <= f0 + bis + 0.01]
        for i in reversed(weg): fc.keyframe_points.remove(fc.keyframe_points[i])
        for k in fc.keyframe_points:
            if k.co.x > f0 + bis:
                k.co.x -= n; k.handle_left.x -= n; k.handle_right.x -= n
        fc.update()
    a.frame_range = (a.frame_range[0], a.frame_range[1] - n)
    print('STAB Schnitt', name, von, bis, 'Kurven', len(kurven), 'erster Schlüssel', f0, 'Ende', a.frame_range[1])
if arm.animation_data: arm.animation_data.action = None
for pb in arm.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True)
os.makedirs(ZIEL, exist_ok=True)
out = os.path.join(ZIEL, 'stab-bewegungen.glb')
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', use_selection=True, export_animations=True,
                          export_animation_mode='ACTIONS', export_skins=True, export_force_sampling=True)
json.dump({'bewegungen': sorted(a.name for a in bpy.data.actions),
           'dauer': {a.name: round((a.frame_range[1] - a.frame_range[0]) / 30.0, 3) for a in bpy.data.actions}},
          open(os.path.join(ZIEL, 'stab-bewegungen.json'), 'w'), indent=1, ensure_ascii=False)
print('STAB BEWEGUNGEN OK', out, os.path.getsize(out), sorted(a.name for a in bpy.data.actions))

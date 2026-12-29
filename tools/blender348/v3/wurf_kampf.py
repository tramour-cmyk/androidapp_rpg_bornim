# Wurfmesser-Wurfbewegung (Chef 28.12., 15:46; Bello 15:47/22:55/29.12.): OverhandThrow aus der UAL2 (CC0, gleiches Geruest
# wie der Kaufkoerper, keine Uebertragung) als eigene Datei wurf-bewegungen.glb, wie dolch-bewegungen.glb (figur.gd laedt sie gleich).
# Gemessen in Blender (40 Frames @ 30 fps = 1,333 s): 71,4 Grad Hueftdrehung, 126,6 Grad Brustdrehung, 126,2 Grad Schulterlinie,
# Ausfallschritt links (+0,21 m), Ausholen bis 0,250 s, Loslassen bei 0,333 s (Hand 1,64 m hoch), Nachschwung ab 0,333 s.
# Sanfte Daempfung der Vorwaertsneigung im Nachschwung (Dauer bleibt exakt 1,333 s) aus godot/regeln/wurf_held.json "nachschwung".
# Aufruf: KAUF=<kaufpakete> ZIEL=<ordner> bl/bin/python -I wurf_kampf.py   -> <ZIEL>/wurf-bewegungen.glb, wurf-bewegungen.json
import bpy, os, sys, json, glob, math
from mathutils import Quaternion, Vector

KAUF = os.environ.get('KAUF', '')
ZIEL = os.environ['ZIEL']
BEW = {'Wurf_ueberkopf': 'OverhandThrow'}     # Name im Spiel: Bewegung der UAL2
REGEL = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'godot', 'regeln', 'wurf_held.json')


def _smoothstep(a, b, x):
    t = max(0.0, min(1.0, (x - a) / max(1e-6, b - a)))
    return t * t * (3.0 - 2.0 * t)


def _daempfe_nachschwung(arm, act, ns_cfg):
    if not ns_cfg or not ns_cfg.get('aktiv', False):
        return
    fps = float(bpy.context.scene.render.fps)
    ab_s = float(ns_cfg['ab_s'])
    voll_ab_s = float(ns_cfg['voll_ab_s'])
    voll_bis_s = float(ns_cfg['voll_bis_s'])
    ende_s = float(ns_cfg['ende_s'])
    hebung_deg = float(ns_cfg['hebung_grad'])
    anteile = ns_cfg['anteile']
    knochen = [k for k in ('spine_01', 'spine_02', 'spine_03') if k in anteile and k in arm.pose.bones]
    if not knochen or hebung_deg == 0.0:
        return

    arm.animation_data_create()
    arm.animation_data.action = act
    f0 = int(round(act.frame_range[0]))
    f1 = int(round(act.frame_range[1]))
    mw3 = arm.matrix_world.to_3x3()
    mw3_inv = mw3.inverted()
    # UAL2-Figur blickt nach -Y in Blender -> Vorwaertsbeugung ist +X, Aufrichten ist -X
    ax = (mw3_inv @ Vector((1.0, 0.0, 0.0))).normalized()

    # Pass 1: Original-Lokaldrehungen unveraendert merken, dann in Eltern->Kind-Reihenfolge aufrichten
    neue_quats = {}
    for fr in range(f0, f1 + 1):
        bpy.context.scene.frame_set(fr)
        t = (fr - f0) / fps
        if t <= ab_s or t >= ende_s:
            w = 0.0
        elif t < voll_ab_s:
            w = _smoothstep(ab_s, voll_ab_s, t)
        elif t <= voll_bis_s:
            w = 1.0
        else:
            w = 1.0 - _smoothstep(voll_bis_s, ende_s, t)
        neue_quats[fr] = {}
        if w > 0.0:
            for nm in knochen:
                pb = arm.pose.bones[nm]
                pb.rotation_mode = 'QUATERNION'
                q_lift = Quaternion(ax, math.radians(-hebung_deg * float(anteile[nm]) * w))
                cur_m = pb.matrix.to_3x3()
                new_m = q_lift.to_matrix() @ cur_m
                m4 = pb.matrix.copy()
                for r in range(3):
                    for c in range(3):
                        m4[r][c] = new_m[r][c]
                m4.translation = pb.matrix.translation
                pb.matrix = m4
                bpy.context.view_layer.update()
                neue_quats[fr][nm] = pb.rotation_quaternion.copy()

    # Pass 2: Nur die betroffenen Wirbelsaeulen-Knochen zurueckschreiben (Dauer & restliche Knochen unveraendert)
    for fr, qmap in neue_quats.items():
        if not qmap:
            continue
        bpy.context.scene.frame_set(fr)
        for nm, q in qmap.items():
            pb = arm.pose.bones[nm]
            pb.rotation_mode = 'QUATERNION'
            pb.rotation_quaternion = q
            pb.keyframe_insert(data_path='rotation_quaternion', frame=fr)
    print('NACHSCHWUNG_DAEMPFUNG', knochen, 'hebung_deg=', hebung_deg, 'frames=', f0, f1)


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
if os.path.isfile(REGEL):
    with open(REGEL, 'r', encoding='utf-8') as rf:
        _daempfe_nachschwung(arm, bpy.data.actions['Wurf_ueberkopf'], json.load(rf).get('nachschwung', {}))
if arm.animation_data: arm.animation_data.action = None
for pb in arm.pose.bones: pb.rotation_quaternion = (1, 0, 0, 0); pb.location = (0, 0, 0)
bpy.ops.object.select_all(action='DESELECT'); arm.select_set(True)
os.makedirs(ZIEL, exist_ok=True)
out = os.path.join(ZIEL, 'wurf-bewegungen.glb')
bpy.ops.export_scene.gltf(filepath=out, export_format='GLB', use_selection=True, export_animations=True,
                          export_animation_mode='ACTIONS', export_skins=True, export_force_sampling=True)
json.dump({'bewegungen': sorted(a.name for a in bpy.data.actions), 'dauer': {a.name: round((a.frame_range[1] - a.frame_range[0]) / 30.0, 3) for a in bpy.data.actions}},
          open(os.path.join(ZIEL, 'wurf-bewegungen.json'), 'w'), indent=1, ensure_ascii=False)
print('WURF BEWEGUNGEN OK', out, os.path.getsize(out), sorted(a.name for a in bpy.data.actions))

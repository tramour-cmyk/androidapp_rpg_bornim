# Emil 13.12. (Gegenprobe, Sokrates 10:24; Probe, nicht main): Umhang an die Aussenflaeche des Kettenhemds gebunden statt an die Haut.
# Arbeitet auf den fertigen Schrankdateien eines Stands (kein Neubau, gepaart): bindet den Umhang des Menschen in seiner Grundform an
# das Kettenhemd des Menschen (bindung.py, Art dreieck: naechstes Dreieck, Abstand entlang der Normale in Metern) und rechnet ihn fuer
# jede Form des Kettenhemds neu (Statur; mit VOLK auch die Volksform aus schrank_<VOLK>_<G>_KETTE.glb).
# Aufruf: EIN=<stand> AUS=<stand> G=W [VOLK=DWARF] MODUS=u|r [MIND=0.01] python -I umhang_aussen.py
#   MODUS r = nur laden und wieder schreiben (Kontrolle: der Weg durch Blender aendert nichts Messbares)
#   MIND   = Mindestabstand in m fuer Ecken, die naeher als bindung.NAH am Kettenhemd liegen (ohne: Abstand wie am Menschen)
import bpy, os, sys
import numpy as np
sys.path.insert(0, os.path.join(os.environ['REPO'], 'tools', 'blender348', 'v3'))
import bindung as BD

EIN, AUS, G = os.environ['EIN'], os.environ['AUS'], os.environ.get('G', 'W')
VOLK, MODUS, MIND = os.environ.get('VOLK', ''), os.environ.get('MODUS', 'u'), float(os.environ.get('MIND', '-1'))
STATUR = ['statur_kraeftig', 'statur_schlank']
FERN = os.environ.get('FERN', '0') == '1'   # 1 = Ecken ohne Lage darunter (weiter als NAH+WEIT von ihr) bleiben wie im Ausgang, dazwischen weich (Pruefer 13.12.: sonst haengt der Saum an den Saumdreiecken des Kettenhemds und verrutscht)
GEW = os.environ.get('GEW', '0') == '1'   # 1 = Umhang nahe am Kettenhemd bekommt dessen Knochengewichte (geht in der Bewegung mit)


def gewichte(o, namen=None):
    # Knochengewichte je Ecke als Matrix (Ecken x Namen)
    gn = [g.name for g in o.vertex_groups]
    namen = namen if namen is not None else gn
    sp = {n: i for i, n in enumerate(namen)}
    W = np.zeros((len(o.data.vertices), len(namen)))
    for v in o.data.vertices:
        for g in v.groups:
            if gn[g.group] in sp: W[v.index, sp[gn[g.group]]] = g.weight
    return W, namen


def gewichte_mitfuehren(bd, ke, um, ziel):
    # je Umhangecke: Gewichte des Kettenhemds an ihrem Bindungspunkt; ab NAH weicher Uebergang (WEIT) zu den eigenen Gewichten
    namen = sorted({g.name for o in ke + um for g in o.vertex_groups})
    Wk = np.concatenate([gewichte(o, namen)[0] for o in ke])
    T = bd.k.T
    for o, z in zip(um, ziel):
        h, P = bd.daten[(o.name, None)]
        t = T[h['tri']]; b = h['bary']
        Wn = b[:, :1] * Wk[t[:, 0]] + b[:, 1:2] * Wk[t[:, 1]] + b[:, 2:] * Wk[t[:, 2]]
        We = gewichte(z, namen)[0]
        a = np.clip(((np.linalg.norm(h['off'], axis=1) if FERN else np.abs(h['off'][:, 2])) - BD.NAH) / max(BD.WEIT, 1e-6), 0, 1)[:, None]
        W = (1 - a) * Wn + a * We
        klein = np.sort(W, axis=1)[:, -4][:, None]   # hoechstens vier Knochen je Ecke
        W = np.where(W >= klein, W, 0.0); W /= np.maximum(W.sum(1, keepdims=True), 1e-9)
        vg = {g.name: g for g in z.vertex_groups}
        for g in list(z.vertex_groups): g.remove(range(len(z.data.vertices)))
        for j, n in enumerate(namen):
            idx = np.nonzero(W[:, j] > 1e-4)[0]
            if not len(idx): continue
            g = vg.get(n) or z.vertex_groups.new(name=n)
            for i in idx: g.add([int(i)], float(W[i, j]), 'REPLACE')
        print('UMHANG AUSSEN Gewichte mitgefuehrt %s: %d Ecken ganz vom Kettenhemd, %d im Uebergang, %d eigene; mittlere Aenderung %.2f' % (z.name, int((a < 0.001).sum()), int(((a >= 0.001) & (a < 0.999)).sum()), int((a >= 0.999).sum()), float(np.abs(W - We).sum(1).mean() / 2)))


def lade(p):
    vor = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=p)
    neu = [o for o in bpy.data.objects if o not in vor]
    for o in [o for o in neu if o.type == 'MESH' and o.name.startswith('Icosphere')]:
        neu.remove(o); bpy.data.objects.remove(o)
    return next(o for o in neu if o.type == 'ARMATURE'), sorted([o for o in neu if o.type == 'MESH'], key=lambda o: o.name)


def schreibe(p, arm, ms, weg):
    if os.path.exists(p): os.remove(p)   # Staende sind mit harten Verknuepfungen kopiert: nie durch die Verknuepfung schreiben
    for o in weg: bpy.data.objects.remove(o)
    arm.name = 'Armature'
    for o in ms:
        o.name = o.name.split('.')[0]; o.data.name = o.name
    bpy.ops.object.select_all(action='DESELECT')
    for o in [arm] + ms: o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=p, export_format='GLB', use_selection=True, export_animations=False, export_apply=False,
                              export_skins=True, export_morph=True, export_morph_normal=True, export_vertex_color='ACTIVE',
                              export_image_format='JPEG', export_jpeg_quality=90)
    print('UMHANG AUSSEN geschrieben', p, [(o.name, len(o.data.vertices)) for o in ms])


bpy.ops.wm.read_factory_settings(use_empty=True)
vk = (VOLK + '_') if VOLK else ''
ziel = os.path.join(AUS, 'schrank_%s%s_UMHANG.glb' % (vk, G))
if MODUS == 'r':
    a, ms = lade(os.path.join(EIN, 'schrank_%s%s_UMHANG.glb' % (vk, G)))
    schreibe(ziel, a, ms, [])
    sys.exit(0)
au, um = lade(os.path.join(EIN, 'schrank_%s_UMHANG.glb' % G))
ak, ke = lade(os.path.join(EIN, 'schrank_%s_KETTE.glb' % G))
UNTER = os.environ.get('UNTER', '')   # z. B. BAUER: Huelle = Kettenhemd und Aermel/Hose dieser Tracht (held_[VOLK_]<UNTER>_<G>.glb)


def tracht(p):
    a, ms = lade(p)
    gut = [o for o in ms if '_Peasant_Arms' in o.name or '_Peasant_Legs' in o.name]
    return [a] + [o for o in ms if o not in gut], gut


rest_h = []
if UNTER:
    rest_h, th = tracht(os.path.join(EIN, 'held_%s_%s.glb' % (UNTER, G)))
    ke = ke + th
print('UMHANG AUSSEN Mensch: Umhang', [(o.name, len(o.data.vertices), BD._keys(o)) for o in um], 'Kette', [(o.name, len(o.data.vertices), BD._keys(o)) for o in ke])
alt = {(o.name, k): BD._co(o, k) for o in um for k in [None] + BD._keys(o)}
for o in um:   # Statur des Umhangs kommt neu aus dem Kettenhemd
    for k in STATUR:
        kb = o.data.shape_keys.key_blocks.get(k) if o.data.shape_keys else None
        if kb: o.shape_key_remove(kb)
BD.ART = 'dreieck'
bd = BD.Bindung(BD.Koerper(ke), um)
for (n, k), (h, P) in bd.daten.items():
    z = h['off'][:, 2]
    print('UMHANG AUSSEN Abstand zur Kette %s %s: %d Ecken, innen (<0) %d, unter 1 cm %d, Median %.1f cm' % (n, k, len(z), int((z < 0).sum()), int((np.abs(z) < 0.01).sum()), 100 * float(np.median(z))))
    if MIND > 0:
        nah = (np.abs(z) < BD.NAH) & (z < MIND)
        z[nah] = MIND
        print('UMHANG AUSSEN Mindestabstand %.1f cm an %d Ecken' % (100 * MIND, int(nah.sum())))
def fern(o, k, vorher, neu):
    if not FERN: return neu
    a = np.clip((np.linalg.norm(bd.daten[(o.name, None)][0]['off'], axis=1) - BD.NAH) / max(BD.WEIT, 1e-6), 0, 1)[:, None]
    return vorher + (1 - a) * (neu - vorher)


if not VOLK:
    bd.anwenden(BD.Koerper(ke), formen_dazu=STATUR)
    for o in um:
        for k in [None] + STATUR:
            if (o.name, k) in alt: BD._setze(o, fern(o, k, alt[(o.name, k)], BD._co(o, k)), k)
    for o in um:
        for k in [None] + STATUR:
            if (o.name, k) in alt: print('UMHANG AUSSEN %s %s: gegen vorher im Mittel %.1f mm, hoechstens %.1f mm' % (o.name, k, 1000 * float(np.linalg.norm(BD._co(o, k) - alt[(o.name, k)], axis=1).mean()), 1000 * float(np.linalg.norm(BD._co(o, k) - alt[(o.name, k)], axis=1).max())))
    if GEW: gewichte_mitfuehren(bd, ke, um, um)
    schreibe(ziel, au, um, [ak] + ke + rest_h)
else:
    av, kv = lade(os.path.join(EIN, 'schrank_%s%s_KETTE.glb' % (vk, G)))
    avu, uv = lade(os.path.join(EIN, 'schrank_%s%s_UMHANG.glb' % (vk, G)))
    rest_v = []
    if UNTER:
        rest_v, tv = tracht(os.path.join(EIN, 'held_%s%s_%s.glb' % (vk, UNTER, G)))
        kv = kv + tv
    bd.anwenden(BD.Koerper(kv), formen_dazu=STATUR)
    for o, z in zip(um, uv):
        if len(o.data.vertices) != len(z.data.vertices): raise SystemExit('UMHANG AUSSEN FEHLER andere Eckenzahl %s %s' % (o.name, z.name))
        for k in [None] + STATUR:
            vorher = BD._co(z, k); neu = fern(o, k, vorher, BD._co(o, k))
            print('UMHANG AUSSEN %s %s: gegen vorher im Mittel %.1f mm, hoechstens %.1f mm' % (z.name, k, 1000 * float(np.linalg.norm(neu - vorher, axis=1).mean()), 1000 * float(np.linalg.norm(neu - vorher, axis=1).max())))
            BD._setze(z, neu, k)
    if GEW: gewichte_mitfuehren(bd, kv, um, uv)
    schreibe(ziel, avu, uv, [au, ak, av] + um + ke + kv + rest_h + rest_v)

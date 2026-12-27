# Kobold nach der Sage auf gekauftem Körper (Chef 10.12., 14:44 zum Eigenbau: „Waffenhaltung ist völlig falsch. Die Texturen wirken
# immer noch nicht echt … scheintot“; 14:46: „ein ordentliches 3D-Modell, eine ordentliche Animation dazu. Mehrere Variationen, was
# Angriff, Verteidigung, Sterben betrifft“; 14:53 „Zu 1 ja“: gekaufter Körper, gekaufter Bart, gekaufte Tracht, ohne Eigenbau-Teile).
# Gebaut wie grak_gestalt.py (348.12), alles aus dem Bestand (LISTE-BESTAND, Quaternius, CC0 1.0): Tracht Male_Peasant (Modular
# Character Outfits Fantasy), Kopf und Hals Regular_Male_FullBody, Bart, Schnurrbart, Haarkranz, Brauen (Universal Base Characters),
# Bewegungen aus der Universal Animation Library 1 (Pro) und 2. Eigen sind nur Maße und Farben: Kopfform (v3/kopf.py), Anteile
# (großer Kopf, kurze Beine, lange Arme, gebückt), Haut steingrau, Tracht zu Lumpen gedunkelt, Augen bernstein mit Schlitz.
# Waffe aus waffen.py (Speer, Dolch, Schild) in der Faust der gekauften Schwertbewegungen.
# Aufruf: OUT=<ordner> CC0=<cc0> KAUF=<kaufpakete> WAFFEN=<ordner mit spear-rost.glb …> [KIT=kappe|schild|fell] python -I kobold_gestalt.py
#         -> <OUT>/kobold-<kit>.glb, kobold-<kit>-info.json
import bpy, bmesh, os, sys, json, math
import numpy as np
from mathutils import Vector, Matrix, Quaternion
from mathutils.bvhtree import BVHTree
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'v3'))
import kopf as K
from glbquat import quat_stetig

OUT = os.environ.get('OUT', os.path.expanduser('~/koboldg'))
CC0 = os.environ.get('CC0', os.path.expanduser('~/cc0'))
KAUF = os.environ.get('KAUF', '/home/user/bornim-kaufmodelle')
WAFFEN = os.environ.get('WAFFEN', os.path.expanduser('~/waffen'))
KIT = os.environ.get('KIT', 'kappe')
TEX = int(os.environ.get('TEX', '1024'))
os.makedirs(os.path.join(OUT, 'tex'), exist_ok=True)


def zahl(name, vorgabe):
    return float(os.environ.get(name, vorgabe))


# je Kit: Größe (m), Waffe rechts, links, Tracht (Farbe, auf die das Bild gezogen wird), Bart, Haar
# Chef 10.12., 16:04: „die sollen vor allem nicht alle gleich ausschauen … Uniformität ist schlecht. Lebendig.“: je Kit eigene Statur
# (dick: Rumpf quer; bein; kopf), Haltung (beug), Haut, Haar, Kopfform (form: Regler aus kopf.py, über FORM gelegt), Tracht, Waffen
KITS = {
    'kappe':  dict(h=0.85, r='spear-rost', l='', tracht=0x2E2A22, bart='Hair_Beard', haar='kapuze', dick=0.92, bein=0.60, kopf=1.5,
                   beug='2,3,3,0,-6', haut=0x5E5846, haarfarbe=0x77736A, form={}, takt=1.0, arm_aus=10, gang=1.03,
                   bew={'Stehen': 'Sword_Idle', 'Gehen': 'Walk_Loop', 'Rennen': 'Jog_Fwd_Loop', 'Zurück': 'Jog_Bwd_Loop',
                        'Hieb': 'Sword_Dash', 'Hieb2': 'Sword_Regular_A', 'Hieb3': 'Sword_Attack', 'Abwehr': 'Sword_Block',
                        'Ausweichen': 'Dodge_Right', 'Ausweichen links': 'Dodge_Left', 'Treffer': 'Hit_Chest',
                        'Treffer2': 'Hit_Stomach', 'Tod': 'Death01', 'Tod2': 'Death02', 'Tod3': 'Death01', 'Tod4': 'Death02'},
                   tod_dreh={'Tod3': 90, 'Tod4': 90}),
    'schild': dict(h=0.78, r='spear-rost', l='round_shield-grob', tracht=0x262C24, bart='Hair_MuttonChops', haar='Hair_Balding',
                   dick=1.18, bein=0.55, kopf=1.4, beug='0,2,2,0,-4', haut=0x545A44, haarfarbe=0x3E3A34,
                   form=dict(breite=0.08, kiefer=0.15, nase=0.3, ohren=0.7, laenge=0.05, kinn=0.004), takt=1.12, gang=1.03,
                   bew={'Stehen': 'Idle_Shield_Loop', 'Gehen': 'Walk_Formal_Loop', 'Rennen': 'Jog_Fwd_Loop', 'Zurück': 'Jog_Bwd_Loop',
                        'Hieb': 'Sword_Dash', 'Hieb2': 'Sword_Light_B', 'Hieb3': 'Sword_Attack_Standing', 'Abwehr': 'Sword_Block',
                        'Ausweichen': 'Jog_Right_Loop', 'Ausweichen links': 'Jog_Left_Loop', 'Treffer': 'Hit_Chest',
                        'Treffer2': 'Hit_Stomach', 'Tod': 'Death02', 'Tod2': 'Death01', 'Tod3': 'Death02', 'Tod4': 'Death01'},
                   tod_dreh={'Tod3': 90, 'Tod4': 90}),
    'fell':   dict(h=0.89, r='dagger-kobold', l='', tracht=0x3A2620, bart='Hair_Moustache', haar='', dick=0.85, bein=0.66, kopf=1.6,
                   beug='6,9,9,-6,-16', haut=0x6A6258, haarfarbe=0x6A5A48, form=dict(nase=0.75, kinn=0.02, ohren=1.5, laenge=0.30), takt=0.88, gang=1.03,
                   bew={'Stehen': 'Zombie_Idle_Loop', 'Gehen': 'Crouch_Fwd_Loop', 'Rennen': 'Jog_Fwd_Loop', 'Zurück': 'Jog_Bwd_Loop',
                        'Hieb': 'Sword_Light_C', 'Hieb2': 'Zombie_Scratch', 'Hieb3': 'Sword_UpperCut', 'Abwehr': 'Dodge_Left',
                        'Ausweichen': 'Dodge_Right', 'Ausweichen links': 'Dodge_Left', 'Treffer': 'Hit_Chest',
                        'Treffer2': 'Hit_Stomach', 'Tod': 'Death01', 'Tod2': 'Death02', 'Tod3': 'Death02', 'Tod4': 'Death01'},
                   tod_dreh={'Tod3': -90, 'Tod4': -90}),
}[KIT]
HAUT = KITS['haut']     # steingrau mit Oliv (Entwurf A, Gesicht vom Chef für gut befunden)
HAAR = KITS['haarfarbe']     # schmutzig grau
AUGE = 0xD89A20                                         # bernstein
FORM = dict(K.FORMEN['hager'])
FORM.update(nase=zahl('KNASE', 0.55), hoecker=0.012, nasenbreite=0.25, spitze=0.006, ohren=zahl('KOHR', 1.1), brauen=0.012,
            augen_gross=zahl('KAUGE', 0.5), augen_tief=0.003, bdick=0.8, bwinkel=0.006, kinn=0.012, laenge=0.22)
FORM.update(KITS['form'])
# Anteile (Pose, dann als Ruhelage gesetzt): Bein lang und dick, Rumpf, Kopf, Hand; gebückt (Grad je Rückenknochen)
BEIN_L, BEIN_D, RUMPF, KOPF_F, HAND_F, DICK = KITS['bein'], 0.85 * KITS['dick'], 0.85, KITS['kopf'], 1.2, KITS['dick']
BEUGE = [float(x) for x in KITS['beug'].split(',')]     # spine_01..03, neck_01, Head
QUELLEN = []


def lin(h):
    c = [((h >> s) & 255) / 255.0 for s in (16, 8, 0)]
    return np.array([x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c])


def srgb(h):
    return np.array([((h >> s) & 255) / 255.0 for s in (16, 8, 0)])


def finde(name, in_pfad=''):
    for wurzel in (KAUF, CC0):
        for wo, _, fs in sorted(os.walk(wurzel)):
            if name in fs and in_pfad in wo: return os.path.join(wo, name)
    raise SystemExit('fehlt im Bestand: ' + name)


def importiere(pfad):
    vorher = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=pfad)
    neu = [o for o in bpy.data.objects if o not in vorher]
    for o in list(neu):     # der glTF-Import bringt eine Kugel ohne Material mit (Quaternius-Exporte)
        if o.type == 'MESH' and o.name.startswith('Icosphere'):
            neu.remove(o); bpy.data.objects.remove(o)
    QUELLEN.append(os.path.basename(pfad))
    return neu


welt, setze, glatt = K._welt, K._zurueck, K._glatt


def gewicht_feld(o, namen):
    idx = {o.vertex_groups[n].index: n for n in namen if n in o.vertex_groups}
    w = np.zeros(len(o.data.vertices))
    for v in o.data.vertices:
        for g in v.groups:
            if g.group in idx: w[v.index] += g.weight
    return w


def an_ruestung(o, arm):
    mw = o.matrix_world.copy()
    o.parent = arm; o.parent_type = 'OBJECT'
    o.matrix_world = mw
    mod = next((m for m in o.modifiers if m.type == 'ARMATURE'), None) or o.modifiers.new('Armature', 'ARMATURE')
    mod.object = arm


# ---------------------------------------------------------------- (1) Tracht und Gerüst
bpy.ops.wm.read_factory_settings(use_empty=True)
teile = importiere(finde('Male_Peasant.gltf', 'Outfits'))
ARM = next(o for o in teile if o.type == 'ARMATURE'); ARM.name = 'Kobold'
T = {o.name: o for o in teile if o.type == 'MESH'}
LEIB = T['Male_Peasant_Body']

# ---------------------------------------------------------------- (2) Kopf und Hals der Kauffigur, Haar und Bart
kt = importiere(finde('Regular_Male_FullBody.gltf'))
KOPF = next(o for o in kt if o.type == 'MESH' and o.name.startswith('Regular'))
AUGEN = next(o for o in kt if o.type == 'MESH' and o.name.startswith('Eyes'))
for o in kt:
    if o not in (KOPF, AUGEN): bpy.data.objects.remove(o)
HAARE = []
for n in (KITS['bart'], 'Hair_Moustache' if KITS['bart'] == 'Hair_Beard' else '', KITS['haar'], 'Eyebrows_Thick'):
    if not n or n == 'kapuze': continue
    ht = importiere(finde(n + '.gltf', 'Rigged to Head Bone'))
    h = next(o for o in ht if o.type == 'MESH')
    for o in ht:
        if o is not h: bpy.data.objects.remove(o)
    HAARE.append(h)
if KITS['haar'] == 'kapuze':     # Chef 10.12., 16:02: „Halbglatze oder Kapuze … Die müssen nicht alle gleich ausschauen“: Kapuze der gekauften
    rt = importiere(finde('Male_Ranger.gltf', 'Outfits'))     # Waldläufertracht
    KAPUZE = next(o for o in rt if o.name.startswith('Male_Ranger_Head_Hood'))
    for o in rt:
        if o is not KAPUZE: bpy.data.objects.remove(o)
    HAARE.append(KAPUZE)
for o in [KOPF, AUGEN] + HAARE:
    an_ruestung(o, ARM)
# wie Grak: Kopf, Hals und Brustansatz behalten; was die Tracht deckt, fällt weg, was durchstäche, rückt 4 mm unter den Stoff
V = welt(KOPF)
w_kh = gewicht_feld(KOPF, ('Head', 'neck_01'))
stoff_v, stoff_f = [], []
for o in (LEIB, T['Male_Peasant_Arms']):
    W_ = welt(o); n0 = len(stoff_v); stoff_v += [Vector(v) for v in W_]
    stoff_f += [tuple(n0 + i for i in p_.vertices) for p_ in o.data.polygons]
STOFF = BVHTree.FromPolygons(stoff_v, stoff_f)
weg = (V[:, 2] < 1.30) | (np.abs(V[:, 0]) > 0.20)
for i in np.nonzero(~weg & (w_kh < 0.6))[0]:
    p_ = Vector(V[i]); achse = Vector((0.0, 0.03, p_.z))
    r_ = p_ - achse; r_.z = 0.0
    if r_.length < 1e-4: continue
    loc, nor, _, dist = STOFF.find_nearest(p_)
    if loc is not None and (p_ - loc).dot(nor) > -0.004 and dist < 0.03:
        V[i] = loc - nor * 0.004
        p_ = Vector(V[i])
    treffer = STOFF.ray_cast(p_ + r_.normalized() * 0.001, r_.normalized(), 0.06)
    if treffer[0] is not None and p_.z < 1.60: weg[i] = True
setze(KOPF, V)
bm = bmesh.new(); bm.from_mesh(KOPF.data); bm.verts.ensure_lookup_table()
bmesh.ops.delete(bm, geom=[bm.verts[i] for i in np.nonzero(weg)[0]], context='VERTS')
bm.to_mesh(KOPF.data); bm.free()
KOPF.name = 'Kobold_Kopf'

# ---------------------------------------------------------------- (3) Kopfform: hager, lange Nase, große Ohren, große Augen
P = K.forme([KOPF, AUGEN] + HAARE, FORM, haut=KOPF)
# Ohren spitz: der obere Rand des Ohrs nach oben, hinten und außen (Maß am geformten Kopf, je Seite vom äußersten Punkt)
V = welt(KOPF); x, y, z = V[:, 0], V[:, 1], V[:, 2]
SPITZ = zahl('KSPITZ', 0.03)
for s in (1.0, -1.0):
    seite = x * s
    aussen = float(seite.max())
    ohr = glatt(aussen - 0.022, aussen - 0.012, seite) * (z > P['augen_z'] - 0.05)
    if not (ohr > 0.5).any(): continue
    z0, z1 = float(z[ohr > 0.5].min()), float(z[ohr > 0.5].max())
    t = glatt(z0 + 0.5 * (z1 - z0), z1, z) ** 1.5 * ohr
    V[:, 2] += SPITZ * t; V[:, 1] += 0.6 * SPITZ * t; V[:, 0] += s * 0.5 * SPITZ * t
setze(KOPF, V)
P = K.merkpunkte(KOPF, AUGEN)


# ---------------------------------------------------------------- (4) Farben: die gekauften Bilder umfärben (Struktur bleibt)
def farbknoten(mat):
    for n_ in mat.node_tree.nodes:
        if n_.type == 'TEX_IMAGE' and n_.image and not any(k in n_.image.name for k in ('Normal', 'Rough', 'ORM')):
            return n_


def lade(bild, kante):
    im = Image.open(bpy.path.abspath(bild.filepath)).convert('RGB')
    if im.size[0] != kante: im = im.resize((kante, kante), Image.LANCZOS)
    return np.asarray(im, dtype=np.float32) / 255.0


def speichere(a, name):
    p = os.path.join(OUT, 'tex', name)
    Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).save(p)
    return p


def auf_farbe(a, ziel, kontrast=1.0, rest=0.0):
    # Helligkeit des gekauften Bilds (Falten, Nähte, Poren, Strähnen) mal Zielfarbe; rest: Anteil der alten Farbe, der bleibt
    lum = a.mean(2)
    med = float(np.median(lum[lum > 0.08])) if (lum > 0.08).any() else 0.5
    f = np.clip(lum / med, 0.15, 2.2) ** kontrast
    b = srgb(ziel)[None, None, :] * f[..., None]
    if rest: b = b * (1 - rest) + a * (srgb(ziel).mean() / max(med, 1e-3)) * rest
    return b


def schmutz(b, staerke, saat, ton=(0.55, 0.50, 0.38)):
    # Dreck und Flecken: grobes und feines Rauschen dunkelt das Bild fleckig ab und zieht es ins Erdige (Lumpen, ungewaschen)
    rs = np.random.RandomState(saat); Hh, Ww = b.shape[:2]
    n = np.zeros((Hh, Ww), np.float32)
    for k, g in ((6, 0.5), (14, 0.3), (40, 0.2)):
        im = Image.fromarray((rs.rand(k, k) * 255).astype(np.uint8)).resize((Ww, Hh), Image.BICUBIC)
        n += g * np.asarray(im, dtype=np.float32) / 255.0
    n = np.clip((n - 0.35) / 0.4, 0, 1) ** 1.5
    return b * (1 - staerke * n[..., None]) * (1 - 0.5 * staerke * n[..., None] * (1 - np.array(ton))[None, None, :])


def faerbe_haut(a):
    b = schmutz(auf_farbe(a, HAUT, 1.25), 0.45, 3)
    lum = a.mean(2); med = float(np.median(lum[lum > 0.08]))
    b[..., 2] *= np.clip(0.92 + 0.2 * (lum / med - 1), 0.75, 1.1)     # Tiefen wärmer, Lichter kälter
    return b


def faerbe_tracht(a):
    # Lumpen: Stoff und Leder dunkel und stumpf, die eigene Farbe der Teile bleibt zu einem Drittel (Leder bleibt von Stoff verschieden)
    return schmutz(auf_farbe(a, KITS['tracht'], 0.45, 0.2), 0.7, 7)


def faerbe_auge(a):
    # Iris bernstein, Augapfel gelblich trüb, Pupille ein senkrechter Schlitz (Entwurf A)
    Hh, Ww = a.shape[:2]
    mx, mn = a.max(2), a.min(2)
    s = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-6), 0)
    iris = np.clip((s - 0.15) / 0.15, 0, 1)
    dunkel = (a.mean(2) < 0.08) & (iris < 0.5)     # Pupille
    b = a * np.array([0.80, 0.74, 0.56])
    ir = srgb(AUGE)[None, None, :] * np.clip(a.mean(2, keepdims=True) / 0.30, 0.4, 1.5)
    b = b * (1 - iris[..., None]) + ir * iris[..., None]
    # Pupillen suchen (zusammenhängende dunkle Flecken) und durch Schlitze ersetzen
    from PIL import ImageChops
    mk = Image.fromarray((dunkel * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5))
    lab = np.asarray(mk) > 0
    gesehen = np.zeros_like(lab)
    bild = Image.fromarray((np.clip(b, 0, 1) * 255).astype(np.uint8)); dr = ImageDraw.Draw(bild)
    for yy, xx in zip(*np.nonzero(lab)):
        if gesehen[yy, xx]: continue
        st = [(yy, xx)]; gesehen[yy, xx] = True; pts = []
        while st:
            cy, cx = st.pop(); pts.append((cy, cx))
            for ny, nx in ((cy + 1, cx), (cy - 1, cx), (cy, cx + 1), (cy, cx - 1)):
                if 0 <= ny < Hh and 0 <= nx < Ww and lab[ny, nx] and not gesehen[ny, nx]:
                    gesehen[ny, nx] = True; st.append((ny, nx))
        if len(pts) < 20: continue
        pa = np.array(pts); cy, cx = pa.mean(0); r = math.sqrt(len(pts) / math.pi)
        if r > Ww * 0.2: continue
        dr.ellipse([cx - r * 1.25, cy - r * 1.25, cx + r * 1.25, cy + r * 1.25], fill=tuple(int(c * 255) for c in srgb(AUGE) * 0.9))
        dr.ellipse([cx - r * 0.38, cy - r * 1.2, cx + r * 0.38, cy + r * 1.2], fill=(10, 7, 5))
        print('AUGE Pupille bei %d,%d Radius %.1f' % (cx, cy, r))
    return np.asarray(bild, dtype=np.float32) / 255.0


NEU = {}     # (altes Material, Art) -> neues Material


def umfaerben(o, i, art, fn, kante=TEX):
    m = o.data.materials[i]
    if (m.name, art) not in NEU:
        m2 = m.copy(); m2.name = 'Kobold_' + art
        kn = farbknoten(m2)
        kn.image = bpy.data.images.load(speichere(fn(lade(kn.image, kante)), 'kobold_%s_%s.png' % (art, KIT)), check_existing=True)
        NEU[(m.name, art)] = m2
    o.data.materials[i] = NEU[(m.name, art)]


for o in [KOPF] + list(T.values()):
    for i, m in enumerate(o.data.materials):
        if m is None: continue
        if m.name.startswith('MI_Regular'): umfaerben(o, i, 'haut', faerbe_haut)
        elif m.name.startswith('MI_Peasant'): umfaerben(o, i, 'tracht', faerbe_tracht)
umfaerben(AUGEN, 0, 'auge', faerbe_auge, 256)
for h in HAARE:
    if h.name.startswith('Male_Ranger'): umfaerben(h, 0, 'kapuze', lambda a: schmutz(auf_farbe(a, 0x2A2620, 0.5, 0.15), 0.7, 5))
    else: umfaerben(h, 0, 'haar', lambda a: schmutz(auf_farbe(a, HAAR, 1.7), 0.25, 11), 512)
# nur das Farbbild ins Spiel (der Toon-Shader liest keine Normalen, Rauheit, ORM)
for m in bpy.data.materials:
    if not m.node_tree: continue
    for n_ in list(m.node_tree.nodes):
        if n_.type == 'TEX_IMAGE' and n_.image and any(k in n_.image.name for k in ('Normal', 'Rough', 'ORM')):
            m.node_tree.nodes.remove(n_)
for o in [o for o in bpy.data.objects if o.type == 'MESH']:
    ca = o.data.color_attributes.get('Col') or o.data.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER')
    for d in ca.data: d.color = (1.0, 1.0, 1.0, 1.0)

# ---------------------------------------------------------------- (5) Anteile und Haltung: als Pose stellen, dann zur Ruhelage machen
bpy.context.view_layer.objects.active = ARM
PB = ARM.pose.bones
for s in 'lr':
    ARM.data.bones['foot_' + s].inherit_scale = 'NONE'
    PB['thigh_' + s].scale = (BEIN_D, BEIN_L, BEIN_D)
    PB['clavicle_' + s].scale = (1 / RUMPF,) * 3
    PB['hand_' + s].scale = (HAND_F,) * 3
PB['spine_01'].scale = (RUMPF * DICK, RUMPF, RUMPF * DICK)
PB['Head'].scale = (KOPF_F / RUMPF,) * 3
bpy.context.view_layer.update()


def drehe(b, achse, grad):     # Knochen b um eine Weltachse an seinem Kopf
    pb = PB[b]; h = pb.matrix.translation.copy()
    pb.matrix = Matrix.Translation(h) @ Matrix.Rotation(math.radians(grad), 4, achse) @ Matrix.Translation(-h) @ pb.matrix
    bpy.context.view_layer.update()


for b, g in zip(('spine_01', 'spine_02', 'spine_03', 'neck_01', 'Head'), BEUGE):
    drehe(b, 'X', g)
dg = bpy.context.evaluated_depsgraph_get()
for o in [o for o in bpy.data.objects if o.type == 'MESH']:
    e = o.evaluated_get(dg)
    co = np.empty(len(e.data.vertices) * 3); e.data.vertices.foreach_get('co', co)
    assert len(e.data.vertices) == len(o.data.vertices), o.name
    o.data.vertices.foreach_set('co', co); o.data.update()
bpy.ops.object.mode_set(mode='POSE')
bpy.ops.pose.armature_apply(selected=False)
bpy.ops.object.mode_set(mode='OBJECT')
for s in 'lr': ARM.data.bones['foot_' + s].inherit_scale = 'FULL'


def grenzen():
    zs = [welt(o)[:, 2] for o in bpy.data.objects if o.type == 'MESH' and not o.name.startswith('Waffe')]
    return min(float(z_.min()) for z_ in zs), max(float(z_.max()) for z_ in zs)


z0, z1 = grenzen()
s_ = KITS['h'] / (z1 - z0)
ARM.scale = (s_, s_, s_); ARM.location.z = -z0 * s_
bpy.context.view_layer.update()
bpy.ops.object.select_all(action='DESELECT')
for o in bpy.data.objects: o.select_set(True)
bpy.context.view_layer.objects.active = ARM
bpy.ops.object.transform_apply(location=True, rotation=False, scale=True)
print('MASS %.2f m, Kopf %.2f m, Faktor %.3f' % (grenzen()[1], (P['oben'] - P['kinn_z']) * KOPF_F * s_, s_))

# Wurzel aufrecht (Kopf nach oben): so ist ihre Ruhelage im Spiel ohne Drehung, und tod_1141 liest an ihr ab, wie weit der
# Sterbende am Ende gekippt ist (wie bei goblin.py)
bpy.context.view_layer.objects.active = ARM
bpy.ops.object.mode_set(mode='EDIT')
_eb = ARM.data.edit_bones['root']; _l = max(_eb.length, 0.05); _eb.tail = _eb.head + Vector((0.0, 0.0, _l)); _eb.roll = 0.0
bpy.ops.object.mode_set(mode='OBJECT')

# ---------------------------------------------------------------- (6) Bewegungen aus der gekauften Bibliothek auf unser Gerüst
ual = importiere(finde('UAL1.glb', 'Library.Pro'))
UA = next(o for o in ual if o.type == 'ARMATURE')
for o in importiere(finde('UAL2.glb')): bpy.data.objects.remove(o)
reihen = [b.name for b in ARM.data.bones]
eltern = {b.name: (b.parent.name if b.parent else None) for b in ARM.data.bones}
r_uns = {b.name: b.matrix_local.to_quaternion() for b in ARM.data.bones}
r_ual = {b.name: b.matrix_local.to_quaternion() for b in UA.data.bones}
becken_ual = UA.data.bones['pelvis'].head_local.copy()
# Beckenweg im Maß der Beine (die Füße bleiben am Boden): Höhe des Hüftgelenks über der Sohle gegen die Bibliothek
mass = ARM.data.bones['thigh_l'].head_local.z / UA.data.bones['thigh_l'].head_local.z
ARM.animation_data_create()
for pb in ARM.pose.bones: pb.rotation_mode = 'QUATERNION'
sc = bpy.context.scene
FPS = sc.render.fps / sc.render.fps_base


def binde(o, a):
    o.animation_data.action = a
    if len(getattr(a, 'slots', [])):
        o.animation_data.action_slot = a.slots[0]


FAUST_R = {}     # Finger der rechten Hand in der Schwerthaltung (Griff): in jeder Bewegung so, die Waffe bleibt in der Faust


# Waffenarm etwas vom Körper weg (KITS arm_aus, Grad): die Schwerthaltung der Bibliothek führt die Faust am Becken des aufrechten
# Mannes vorbei, beim Kobold mit dem Speer lag sie im Rumpf (hieb_844: Waffe durch den eigenen Körper)
def _unter(n):
    return [n] + [x for c in ARM.data.bones[n].children for x in _unter(c.name)]


ARM_R = _unter('upperarm_r') if KITS.get('arm_aus') else []
AUS_Q = Quaternion((0.0, 1.0, 0.0), -math.copysign(math.radians(KITS.get('arm_aus', 0.0)), ARM.data.bones['hand_r'].head_local.x))


LOOP_CLIPS = ('Stehen', 'Gehen', 'Rennen', 'Zurück')


def _fcurves_linear(act):
    for la in act.layers:
        for st in la.strips:
            for cb in st.channelbags:
                for fc in cb.fcurves:
                    for kp in fc.keyframe_points:
                        kp.interpolation = 'LINEAR'


def uebertrage(q_name, z_name, bis=None, takt=1.0):
    q = bpy.data.actions[q_name]; binde(UA, q)
    is_loop = (z_name in LOOP_CLIPS) and (not bis)
    a0, a1 = [int(round(v)) for v in q.frame_range]
    if bis: a1 = min(a1, a0 + bis)
    n_out = int(round((a1 - a0) * takt))
    z = bpy.data.actions.new(z_name); z.use_fake_user = True; ARM.animation_data.action = z
    prev_q = {}
    if is_loop:
        # Exakte Quellspanne [b0_ex, b1_ex] auf ganze Zielbilder 0..n_out legen (schließt Zurück/Rennen/Gehen/Stehen-Nähte).
        b0_ex, b1_ex = float(q.frame_range[0]), float(q.frame_range[1])
        D_first = None
        loc_first = None
        for k_ in range(n_out + 1):
            ARM.animation_data.action = z
            if k_ == n_out and D_first is not None:
                D = D_first
                loc_p = loc_first
            else:
                f_ex = b0_ex + (b1_ex - b0_ex) * (k_ / max(n_out, 1))
                fi = math.floor(f_ex)
                sc.frame_set(fi, subframe=f_ex - fi)
                D = {}
                for b in reihen:
                    pu = UA.pose.bones.get(b)
                    D[b] = (pu.matrix.to_quaternion() @ r_ual[b].inverted()) if pu else Quaternion()
                for b in ARM_R: D[b] = AUS_Q @ D[b]
                loc_p = r_uns['pelvis'].inverted() @ ((UA.pose.bones['pelvis'].matrix.translation - becken_ual) * mass)
                if k_ == 0:
                    D_first = {bk: bv.copy() for bk, bv in D.items()}
                    loc_first = loc_p.copy()
            for b in reihen:
                pb = ARM.pose.bones[b]
                dp = D[eltern[b]] if eltern[b] else Quaternion()
                qn = (FAUST_R.get(b) or (r_uns[b].inverted() @ (dp.inverted() @ D[b]) @ r_uns[b])).copy()
                if b in prev_q and qn.dot(prev_q[b]) < 0.0:
                    qn.negate()
                prev_q[b] = qn.copy()
                pb.rotation_quaternion = qn
                pb.keyframe_insert('rotation_quaternion', frame=k_)
                if b == 'pelvis':
                    pb.location = loc_p
                    pb.keyframe_insert('location', frame=k_)
        _fcurves_linear(z)
        return z, n_out
    for f in range(a0, a1 + 1):
        sc.frame_set(f)
        D = {}
        for b in reihen:
            pu = UA.pose.bones.get(b)
            D[b] = (pu.matrix.to_quaternion() @ r_ual[b].inverted()) if pu else Quaternion()
        for b in ARM_R: D[b] = AUS_Q @ D[b]
        for b in reihen:
            pb = ARM.pose.bones[b]
            dp = D[eltern[b]] if eltern[b] else Quaternion()
            qn = (FAUST_R.get(b) or (r_uns[b].inverted() @ (dp.inverted() @ D[b]) @ r_uns[b])).copy()
            # Quaternion-Halbkugel stetig halten: ohne Vorzeichen-Abgleich interpoliert Blender bei krummem takt (0.88/1.12)
            # durch (0,0,0,0) und erzeugt 180°-Sprünge (144,0° bei 24->30 fps).
            if b in prev_q and qn.dot(prev_q[b]) < 0.0:
                qn.negate()
            prev_q[b] = qn.copy()
            pb.rotation_quaternion = qn
            pb.keyframe_insert('rotation_quaternion', frame=(f - a0) * takt)
            if b == 'pelvis':
                d_ = UA.pose.bones['pelvis'].matrix.translation - becken_ual
                pb.location = r_uns[b].inverted() @ (d_ * mass)
                pb.keyframe_insert('location', frame=(f - a0) * takt)
    _fcurves_linear(z)
    return z, n_out


# Chef 14:46: mehrere Varianten für Angriff, Verteidigung, Sterben. Namen wie figur.gd sie kennt (Hieb, Treffer, Tod, Tod2,
# Ausweichen …); weitere Varianten (Hieb2, Hieb3, Abwehr, Treffer2) liegen bereit, figur.gd spielt sie erst nach Abstimmung
# Chef 10.12., 17:06: „Uniformität … Gleichtakt wollen wir definitiv nicht“: je Kit eigene Quellen (KITS bew) und eigener Takt
ZU = tuple((q_, z_) for z_, q_ in KITS['bew'].items())
KURZ = {'Jog_Right_Loop': 9, 'Jog_Left_Loop': 9}     # Schritt zur Seite: die ersten Bilder (wie Grak)
TAKT = KITS['takt']
griff_a, _ = uebertrage('Sword_Idle', 'Griff')
sc.frame_set(0)
for pb in ARM.pose.bones:
    if pb.name.endswith('_r') and pb.name.split('_')[0] in ('thumb', 'index', 'middle', 'ring', 'pinky'):
        FAUST_R[pb.name] = pb.rotation_quaternion.copy()
BEWEGT = {z_: uebertrage(q_, z_, KURZ.get(q_), TAKT * KITS.get('takt_je', {}).get(z_, 1.0)) for q_, z_ in ZU}
WEG = {}
alt_ = set(bpy.data.actions)
rm_ = importiere(finde('UAL1_RM.glb', 'Library.Pro'))
RA = next(o for o in rm_ if o.type == 'ARMATURE')
neu_ = {a_.name.split('.')[0]: a_ for a_ in bpy.data.actions if a_ not in alt_}
for q_, z_ in ZU:
    if z_ not in ('Gehen', 'Rennen', 'Zurück', 'Ausweichen', 'Ausweichen links') or q_ not in neu_: continue
    binde(RA, neu_[q_])
    a0, a1 = [int(round(v)) for v in neu_[q_].frame_range]
    if KURZ.get(q_): a1 = min(a1, a0 + KURZ[q_])
    roh = []
    sc.frame_set(a0); w0 = (RA.matrix_world @ RA.pose.bones['root'].matrix).translation.copy()
    WEG[z_] = []
    for f in range(a0, a1 + 1):
        sc.frame_set(f); w_ = (RA.matrix_world @ RA.pose.bones['root'].matrix).translation - w0
        roh.append([w_.x * mass, -w_.y * mass])
    roh = np.array(roh); n_ = BEWEGT[z_][1]     # auf die Bilder im eigenen Takt umrechnen
    t_ = np.linspace(0, len(roh) - 1, n_ + 1)
    WEG[z_] = [[round(float(np.interp(t, range(len(roh)), roh[:, 0])), 4), round(float(np.interp(t, range(len(roh)), roh[:, 1])), 4)] for t in t_]
    print('WEG %s aus %s: %d Bilder, Ende %.2f m seitlich, %.2f m vor' % (z_, q_, len(WEG[z_]), WEG[z_][-1][0], WEG[z_][-1][1]))
# Gehtempo im Spiel (gang, m/s; alter Kobold 1,03 m/s, kampfort.gd _langsam): der kleine Körper macht kurze Schritte, die Bewegung
# läuft im Spiel um „tempo“ schneller (figur.gd _mps); SPIEL = Bildvergrößerung der Gegner (kampfort.gd FOE_SIZE * WOLF_SIZE)
SPIEL = 1.5 * 0.88
v_ = math.hypot(*WEG['Gehen'][-1]) / (BEWEGT['Gehen'][1] / FPS) * SPIEL
TEMPO = {'Gehen': round(max(1.0, KITS['gang'] / v_), 2)}
print('TEMPO Gehen %.2f (ohne %.2f m/s im Spiel, Ziel %.2f)' % (TEMPO['Gehen'], v_, KITS['gang']))
for o in rm_ + ual: bpy.data.objects.remove(o)
for a_ in list(bpy.data.actions):
    if a_.name not in BEWEGT and a_ is not griff_a: bpy.data.actions.remove(a_)
# Boden (Chef 10.12., 17:06: „Der Kobold tot nach vorne … da versinken die Kobolde etwas in der Erde“): der Beckenweg der Bibliothek
# ist auf die kurzen Beine verkleinert, Rumpf und Kopf sind aber dicker als dort; im Liegen lag der Körper darum unter dem Boden.
# Je Bild der tiefste Punkt aller Netze; liegt er unter dem Boden, hebt das Becken den Körper um so viel (über die Bilder geglättet)
NETZE = [o for o in bpy.data.objects if o.type == 'MESH']


def tiefster():
    dg_ = bpy.context.evaluated_depsgraph_get(); zmin = 9.0
    for o in NETZE:
        e_ = o.evaluated_get(dg_); co = np.empty(len(e_.data.vertices) * 3); e_.data.vertices.foreach_get('co', co)
        M = np.array(e_.matrix_world)
        zmin = min(zmin, float((co.reshape(-1, 3) @ M[2, :3] + M[2, 3]).min()))
    return zmin


pbk = ARM.pose.bones['pelvis']
for z_, (a_, n_) in BEWEGT.items():
    ARM.animation_data.action = a_
    tief = []
    for f in range(n_ + 1):
        sc.frame_set(f); bpy.context.view_layer.update(); tief.append(tiefster())
    heb = np.maximum(0.0, -np.array(tief))
    if heb.max() < 0.004: continue
    # glätten: nie weniger heben als nötig (laufendes Maximum über ±2 Bilder, dann Mittel über ±2)
    if z_ in LOOP_CLIPS and len(heb) > 1:
        # Loop-Clip: zirkular glätten und Endbild == Startbild erzwingen (keine Becken-Z-Naht)
        per = heb[:-1]
        m_len = len(per)
        mx = np.array([max(per[(i + d) % m_len] for d in range(-2, 3)) for i in range(m_len)])
        gl_p = np.array([sum(mx[(i + d) % m_len] for d in range(-2, 3)) / 5.0 for i in range(m_len)])
        gl_p = np.maximum(gl_p, per)
        gl = np.append(gl_p, gl_p[0])
    else:
        mx = np.array([heb[max(0, i - 2):i + 3].max() for i in range(len(heb))])
        gl = np.array([mx[max(0, i - 2):i + 3].mean() for i in range(len(mx))])
        gl = np.maximum(gl, heb)
    for f in range(n_ + 1):
        sc.frame_set(f)
        pbk.location = pbk.location + r_uns['pelvis'].inverted() @ Vector((0.0, 0.0, float(gl[f])))
        pbk.keyframe_insert('location', frame=f)
    _fcurves_linear(a_)
    sc.frame_set(n_); bpy.context.view_layer.update()
    print('BODEN %s: tiefster Punkt %.3f m, gehoben bis %.3f m, danach am Ende %.3f m' % (z_, min(tief), gl.max(), tiefster()))
# Sterben in Fallrichtung: figur.gd (_tod_zur_richtung) wählt die Sterbebewegung, deren Wurzel am Ende in die Richtung des Stoßes
# gekippt ist (Goblins: „die Wurzel kippt“). Die gekauften Tode kippen das Becken, die Wurzel bleibt stehen; darum kippt hier die
# Wurzel mit zum Kopf hin und das Becken gleicht es aus: das Bild bleibt dasselbe, das Spiel kennt die Richtung.
pbr = ARM.pose.bones['root']; pbr.rotation_mode = 'QUATERNION'
AWi = ARM.matrix_world.inverted()
for z_, (a_, n_) in BEWEGT.items():
    if not z_.startswith('Tod'): continue
    ARM.animation_data.action = a_
    sc.frame_set(n_); bpy.context.view_layer.update()
    dreh_ = math.radians(KITS.get('tod_dreh', {}).get(z_, 0.0))     # seitlich fallen: der Sterbende dreht sich im Fallen weg
    kopf_ = Matrix.Rotation(dreh_, 4, 'Z') @ (ARM.matrix_world @ ARM.pose.bones['Head'].matrix).translation
    hin = Vector((kopf_.x, kopf_.y, 0.0))
    if hin.length < 0.1: continue
    hin.normalize(); achse_ = Vector((0, 0, 1)).cross(hin)
    R0 = ARM.matrix_world @ ARM.data.bones['root'].matrix_local
    prev_qr = None
    prev_qp = None
    for f in range(n_ + 1):
        sc.frame_set(f); bpy.context.view_layer.update()
        g_ = f / max(n_, 1); g_ = g_ * g_ * (3 - 2 * g_)
        Mb = Matrix.Rotation(dreh_ * g_, 4, 'Z') @ (ARM.matrix_world @ pbk.matrix)
        pbr.matrix = AWi @ (Matrix.Translation(R0.translation) @ Matrix.Rotation(math.radians(80.0) * g_, 4, achse_)
                            @ Matrix.Translation(-R0.translation) @ R0)     # um den eigenen Kopf der Wurzel: sie bleibt am Ort
        bpy.context.view_layer.update()
        pbk.matrix = AWi @ Mb; bpy.context.view_layer.update()
        if prev_qr is not None and pbr.rotation_quaternion.dot(prev_qr) < 0.0:
            pbr.rotation_quaternion.negate()
        prev_qr = pbr.rotation_quaternion.copy()
        if prev_qp is not None and pbk.rotation_quaternion.dot(prev_qp) < 0.0:
            pbk.rotation_quaternion.negate()
        prev_qp = pbk.rotation_quaternion.copy()
        pbr.keyframe_insert('rotation_quaternion', frame=f)
        pbk.keyframe_insert('rotation_quaternion', frame=f); pbk.keyframe_insert('location', frame=f)
    _fcurves_linear(a_)
    print('TOD RICHTUNG %s: Wurzel kippt nach (%.2f, %.2f)' % (z_, hin.x, hin.y))
pbr.rotation_quaternion = Quaternion(); pbr.location = (0.0, 0.0, 0.0)
for z_, (a_, n_) in BEWEGT.items():     # alle anderen Bewegungen stellen die Wurzel wieder auf
    if z_.startswith('Tod'): continue
    ARM.animation_data.action = a_
    for f in (0, n_): pbr.keyframe_insert('rotation_quaternion', frame=f)
    _fcurves_linear(a_)
ARM.animation_data.action = BEWEGT['Stehen'][0]
sc.frame_set(0); bpy.context.view_layer.update()

# ---------------------------------------------------------------- (7) Waffe in die Faust (Chef 14:44: „wie er die Waffen hält, das
# kann so gar nicht sein“): die gekauften Schwertbewegungen schließen die Faust um einen Griff. Griffmitte = Mitte zwischen den
# Grundgelenken und den mittleren Gliedern der vier Finger, Achse der Waffe = vom kleinen Finger zum Zeigefinger (Klinge am Daumen),
# gemessen in „Stehen“, Bild 0; die Waffe hängt am Handknochen und geht jede Bewegung mit
def faust(s):
    kn = lambda n: ARM.matrix_world @ PB['%s_%s' % (n, s)].head
    mitte = sum((kn(f + g) for f in ('index', 'middle', 'ring', 'pinky') for g in ('_01', '_03')), Vector()) / 8
    achse = ((kn('index_01') + kn('index_03')) - (kn('pinky_01') + kn('pinky_03'))).normalized()
    return mitte, achse


def waffe(kennung, s, name, groesse=1.0, schild=False):
    ws = importiere(os.path.join(WAFFEN, kennung + '.glb')); QUELLEN.pop()
    w = next(o for o in ws if o.type == 'MESH')
    for o in ws:
        if o is not w: bpy.data.objects.remove(o)
    w.name = name
    mitte, achse = faust(s)
    hand = (ARM.matrix_world @ PB['hand_' + s].matrix)
    if schild:     # Brett vor dem Unterarm: Fläche (−Y der Waffe) vom Körper weg, oben bleibt oben
        ua = (ARM.matrix_world @ PB['lowerarm_' + s].matrix)
        aus = Vector((1 if s == 'l' else -1, -0.6, 0)).normalized()
        zz = Vector((0, 0, 1)); xx = aus.cross(zz).normalized(); zz = xx.cross(aus).normalized()
        M = Matrix.Translation(mitte + aus * 0.03) @ Matrix((xx, -aus, zz)).transposed().to_4x4()
    else:
        vor = Vector((0, -1, 0)); xx = (vor - achse * vor.dot(achse))
        xx = xx.normalized() if xx.length > 1e-3 else achse.orthogonal().normalized()
        M = Matrix.Translation(mitte) @ Matrix((xx, achse.cross(xx), achse)).transposed().to_4x4()
    M = M @ Matrix.Scale(groesse, 4)
    w.parent = ARM; w.parent_type = 'BONE'; w.parent_bone = 'hand_' + s
    bpy.context.view_layer.update()
    w.matrix_world = M
    # Eckfarbe der Waffe („Color“, waffen.py) als „Col“ auf weißem Bild, wie der Shader liest
    me = w.data
    alt = me.color_attributes.get('Color')
    if alt is not None: alt.name = 'Col'
    me.color_attributes.active_color = me.color_attributes['Col']; me.color_attributes.render_color_index = me.color_attributes.find('Col')
    mat = bpy.data.materials.new('Kobold_' + name); mat.use_nodes = True
    ti = mat.node_tree.nodes.new('ShaderNodeTexImage')
    ti.image = bpy.data.images.load(speichere(np.ones((8, 8, 3), np.float32), 'weiss.png'), check_existing=True)
    mat.node_tree.links.new(ti.outputs['Color'], mat.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
    me.materials.clear(); me.materials.append(mat)
    if not me.uv_layers: me.uv_layers.new()
    print('WAFFE %s Hand %s: Griff %.3f m vom Handgelenk, Achse %s' % (kennung, s, (mitte - hand.translation).length,
                                                                    tuple(round(c, 2) for c in achse)))
    return w


ARM.animation_data.action = griff_a
sc.frame_set(0); bpy.context.view_layer.update()
klein = KITS['h'] / 1.08 * 1.25
WR = waffe(KITS['r'], 'r', 'Waffe', 1.0 if KITS['r'] == 'spear-rost' else klein)
if KITS['l']: waffe(KITS['l'], 'l', 'Schild', klein, schild=True)     # nicht „Waffe…“: figur.gd zählt sonst den Schild als Klinge

# ---------------------------------------------------------------- (7b) Waffe über dem Boden und nicht durch den eigenen Körper
# (Test hieb_844: die Waffe bleibt im ganzen Hieb über dem Boden und geht nicht durch den Körper). Die gekauften Hiebe sind für ein
# Schwert am aufrechten Mann gemacht; der Speer ist länger, der Kobold kürzer und dicker. Gemessen wie figur.gd (_hieb_bahn, koerper):
# die Waffe als Strecke längs ihrer längsten Achse, der Körper als Kapseln von Gelenk zu Gelenk (Dicke nach dem Namen), ohne Arme
# und Hände. Wo die Waffe anstößt, dreht das Handgelenk sie so wenig wie nötig weg (über die Bilder geglättet).
TIER_DICKE = (('Tongue', .015), ('Jaw', .04), ('Ear', .02), ('Tail', .04), ('pfote', .04), ('Knee', .04), ('Ankle', .035), ('Leg', .05),
              ('Spine', .16), ('ROOT', .16), ('Neck', .11), ('kopf', .1), ('hals', .11), ('Head', .08))
ZIEL_DICKE = (('spine', .15), ('chest', .14), ('belly', .14), ('waist', .13), ('pelvis', .15), ('body', .15), ('torso', .15),
              ('abdomen', .15), ('thorax', .12), ('neck', .08), ('head', .1), ('thigh', .08), ('upperarm', .06), ('upl', .05), ('upr', .05))
FINGER = ('thumb', 'index', 'middle', 'ring', 'pinky')


def spielname(n):     # Finger heißen im Spiel „hand_…“: figur.gd nimmt Arme und Hände nach dem Namen aus dem Körper aus
    return 'hand_' + n if n.split('_')[0] in FINGER else n


def kapseln_spiel():
    out = []
    for b_ in ARM.data.bones:
        if b_.parent is None: continue
        n = spielname(b_.name); r = next((d for k, d in TIER_DICKE if k in n), .05)
        if r <= .051: r = next((d for k, d in ZIEL_DICKE if k in n.lower()), r)
        if r < .03 or 'arm' in n.lower() or 'hand' in n.lower(): continue
        out.append((b_.name, b_.parent.name, r))
    return out


KAPS = kapseln_spiel()
_bb = np.array([list(c) for c in WR.bound_box]); _ax = int(np.argmax(_bb.max(0) - _bb.min(0)))
_m = (_bb.max(0) + _bb.min(0)) / 2; _e0 = _m.copy(); _e1 = _m.copy(); _e0[_ax] = _bb[:, _ax].min(); _e1[_ax] = _bb[:, _ax].max()
W_ENDEN = (Vector(_e0), Vector(_e1))
RAND_B, RAND_K = 0.06, 0.008     # Abstand zum Boden und zum Körper, den die Korrektur lässt (m)


def strecken_abstand(p1, q1, p2, q2):
    d1 = q1 - p1; d2 = q2 - p2; r = p1 - p2; a = d1 @ d1; e = d2 @ d2; f = d2 @ r
    if a < 1e-12 and e < 1e-12: return float(np.linalg.norm(r))
    if a < 1e-12: s_ = 0.0; t = min(max(f / e, 0), 1)
    else:
        c = d1 @ r
        if e < 1e-12: t = 0.0; s_ = min(max(-c / a, 0), 1)
        else:
            b_ = d1 @ d2; den = a * e - b_ * b_
            s_ = min(max((b_ * f - c * e) / den, 0), 1) if den > 1e-12 else 0.0
            t = (b_ * s_ + f) / e
            if t < 0: t = 0.0; s_ = min(max(-c / a, 0), 1)
            elif t > 1: t = 1.0; s_ = min(max((b_ - c) / a, 0), 1)
    return float(np.linalg.norm(p1 + d1 * s_ - p2 - d2 * t))


def waffe_frei(a, b, kaps, koerper=True):     # kleinster Überstand: Boden und Körper (>= 0 heißt frei)
    frei = min(a[2], b[2]) - RAND_B
    if koerper:
        for p, q, r in kaps: frei = min(frei, strecken_abstand(a, b, p, q) - r - RAND_K)
    return frei


def dreh(achse, w):
    return np.array(Matrix.Rotation(w, 3, Vector(achse)))


_gitter = sorted(((i, j) for i in range(-16, 17) for j in range(-16, 17)), key=lambda ij: ij[0] ** 2 + ij[1] ** 2)
for z_, (a_, n_) in BEWEGT.items():
    koerper_ = z_.startswith('Hieb') or z_ == 'Abwehr'
    is_loop = z_ in LOOP_CLIPS
    is_tod = z_.startswith('Tod')
    ARM.animation_data.action = a_
    lage = []; wahl = []; M0s = []
    for f in range(n_ + 1):
        sc.frame_set(f); bpy.context.view_layer.update()
        M0s.append((ARM.matrix_world @ PB['hand_r'].matrix).copy())
        hw = np.array(M0s[-1].translation)
        a = np.array(WR.matrix_world @ W_ENDEN[0]); b = np.array(WR.matrix_world @ W_ENDEN[1])
        kaps = [(np.array(ARM.matrix_world @ PB[p_].head), np.array(ARM.matrix_world @ PB[c_].head), r) for c_, p_, r in KAPS]
        d = (b - a) / np.linalg.norm(b - a); u = np.cross(d, (0, 0, 1.0))
        u = u / np.linalg.norm(u) if np.linalg.norm(u) > 1e-4 else np.array((1.0, 0, 0)); v = np.cross(d, u)
        lage.append((hw, a, b, kaps, u, v))
        if os.environ.get('WAFFE_LOG') and koerper_:
            eng = sorted((strecken_abstand(a, b, p, q) - r, KAPS[i][0], strecken_abstand(hw, hw, p, q) - r) for i, (p, q, r) in enumerate(kaps))[:2]
            print('  KN %s %d: %s' % (z_, f, ' '.join('%s z %.3f' % (n, (ARM.matrix_world @ PB[n].matrix).translation.z) for n in ('root', 'pelvis', 'foot_r', 'foot_l', 'hand_r', 'Head'))))
            print('  WL %s %d: Boden %.3f, eng %s a %s b %s' % (z_, f, min(a[2], b[2]), [(round(e[0], 3), e[1], round(e[2], 3)) for e in eng], np.round(a, 2), np.round(b, 2)))
        gef = (0, 0)
        if waffe_frei(a, b, kaps, koerper_) < 0:
            # Zeitlich stetige Winkelwahl: nahe an der vorigen Drehung bleiben statt Einzelbild-Sprung bei (0,0) neu zu suchen.
            prev_ij = wahl[-1] if (wahl and wahl[-1] is not None) else (0, 0)
            w_prev = 0.9 if f > 0 else 0.0
            gef = None; best_score = 1e18; hits = 0
            for i, j in _gitter[1:]:
                R = dreh(u, math.radians(5 * i)) @ dreh(v, math.radians(5 * j))
                if waffe_frei(hw + R @ (a - hw), hw + R @ (b - hw), kaps, koerper_) >= 0:
                    sc_ = math.hypot(i, j) + w_prev * math.hypot(i - prev_ij[0], j - prev_ij[1])
                    if sc_ < best_score:
                        best_score = sc_; gef = (i, j)
                    hits += 1
                    if hits >= 24 or (f == 0 and hits >= 1):
                        break
        wahl.append(gef)
    if all(w == (0, 0) for w in wahl): continue
    # Alte gebrochene Takt-Kurven von hand_r entfernen und alle Bilder 0..n_ sauber ganzzahlig schreiben.
    _dp = 'pose.bones["hand_r"].rotation_quaternion'
    for la in a_.layers:
        for st in la.strips:
            for cb in st.channelbags:
                for fc in [fc for fc in cb.fcurves if fc.data_path == _dp]: cb.fcurves.remove(fc)
    fest = sum(w is None for w in wahl)
    roh = np.array([w if w is not None else (0, 0) for w in wahl], float) * 5
    if is_loop and len(roh) > 1:
        rp = roh[:-1]; m_len = len(rp)
        gl_p = np.array([np.mean([rp[(i + d) % m_len] for d in range(-2, 3)], axis=0) for i in range(m_len)])
        gl = np.vstack([gl_p, gl_p[0]])
    else:
        gl = np.array([roh[max(0, i - 2):i + 3].mean(0) for i in range(len(roh))])
    rest = 0; prev_q = None
    for f in range(n_ + 1):
        hw, a, b, kaps, u, v = lage[f]
        if is_loop and f == n_:
            w = gl[0]
            R = dreh(u, math.radians(w[0])) @ dreh(v, math.radians(w[1]))
        else:
            w = gl[f]
            R = dreh(u, math.radians(w[0])) @ dreh(v, math.radians(w[1]))
            if wahl[f] is not None and waffe_frei(hw + R @ (a - hw), hw + R @ (b - hw), kaps, koerper_) < 0:
                if is_tod:
                    w = 0.5 * gl[f] + 0.5 * roh[f]
                else:
                    w = roh[f]
                R = dreh(u, math.radians(w[0])) @ dreh(v, math.radians(w[1]))
        sc.frame_set(f); bpy.context.view_layer.update()
        pb = PB['hand_r']
        Mn = Matrix.Translation(Vector(hw)) @ Matrix(R).to_4x4() @ Matrix.Translation(-Vector(hw)) @ M0s[f]
        pb.matrix = ARM.matrix_world.inverted() @ Mn; bpy.context.view_layer.update()
        qn = pb.rotation_quaternion.copy()
        if prev_q is not None and qn.dot(prev_q) < 0.0: qn.negate()
        prev_q = qn.copy()
        pb.rotation_quaternion = qn
        pb.keyframe_insert('rotation_quaternion', frame=f)
    _fcurves_linear(a_)
    # Nachbearbeitung der geschriebenen hand_r-Spur: Loop schließen, bei Tod Einzelbild-Spikes (>55°) dämpfen, Vorzeichen stetig halten.
    _fcs = [fc for la in a_.layers for st in la.strips for cb in st.channelbags for fc in cb.fcurves if fc.data_path == _dp]
    _fcs.sort(key=lambda fc: fc.array_index)
    if len(_fcs) == 4 and all(len(fc.keyframe_points) == n_ + 1 for fc in _fcs):
        _qs = [Quaternion([_fcs[c].keyframe_points[fi].co.y for c in range(4)]) for fi in range(n_ + 1)]
        if is_loop and n_ > 0:
            qf = _qs[0].copy()
            if qf.dot(_qs[n_ - 1]) < 0.0: qf.negate()
            _qs[n_] = qf
        if is_tod and n_ >= 3:
            for _ in range(3):
                changed = False
                q_new = [q.copy() for q in _qs]
                for fi in range(1, n_):
                    qa, qb, qc = _qs[fi - 1], _qs[fi], _qs[fi + 1]
                    ang_a = math.degrees(2.0 * math.acos(min(1.0, abs(qb.dot(qa)))))
                    ang_c = math.degrees(2.0 * math.acos(min(1.0, abs(qb.dot(qc)))))
                    if ang_a > 55.0 or ang_c > 55.0:
                        qm = qa.slerp(qc, 0.5)
                        q_new[fi] = qb.slerp(qm, 0.55)
                        changed = True
                _qs = q_new
                if not changed: break
        for fi in range(1, n_ + 1):
            if _qs[fi].dot(_qs[fi - 1]) < 0.0: _qs[fi] = -_qs[fi]
        for fi in range(n_ + 1):
            for c in range(4): _fcs[c].keyframe_points[fi].co.y = _qs[fi][c]
        for fc in _fcs: fc.update()
    for f in range(n_ + 1):
        sc.frame_set(f); bpy.context.view_layer.update()
        a2 = np.array(WR.matrix_world @ W_ENDEN[0]); b2 = np.array(WR.matrix_world @ W_ENDEN[1])
        if waffe_frei(a2, b2, lage[f][3], koerper_) < -0.002: rest += 1
    print('WAFFE FREI %s: %d von %d Bildern gedreht (bis %.0f Grad), %d ohne Lösung, %d danach noch im Weg' % (
        z_, int((np.abs(roh).sum(1) > 0).sum()), n_ + 1, float(np.abs(roh).max()), fest, rest))

bpy.data.actions.remove(griff_a)
# Aufschlag des Hiebs fürs Spiel: Spitze der Waffe am weitesten vorn (wie Grak: Abstand m, Zeit s, Drehung Grad, Höhe m)
ARM.animation_data.action = BEWEGT['Hieb'][0]
best = (0.0, 0, Vector())
for f in range(BEWEGT['Hieb'][1] + 1):
    sc.frame_set(f); bpy.context.view_layer.update()
    for v in WR.data.vertices:
        w_ = WR.matrix_world @ v.co
        if -w_.y > best[0]: best = (-w_.y, f, w_.copy())
HIEB = [round(math.hypot(best[2].x, best[2].y), 3), round(best[1] / FPS, 3), round(-math.degrees(math.atan2(best[2].x, -best[2].y)), 1),
        round(best[2].z, 2)]
print('HIEB Spitze %.2f m vor dem Ursprung nach %.2f s, %.2f m hoch' % (HIEB[0], HIEB[1], HIEB[3]))
ARM.animation_data.action = BEWEGT['Stehen'][0]
sc.frame_set(0); bpy.context.view_layer.update()

# ---------------------------------------------------------------- (8) Ausgabe
drei = 0
for o in bpy.data.objects:
    if o.type == 'MESH':
        o.data.calc_loop_triangles(); drei += len(o.data.loop_triangles)
info = {'waffen': [], 'geruest': 'cc0', 'groesse_cm': round(grenzen()[1] * 100, 1), 'fps': FPS, 'weg': WEG, 'tempo': TEMPO, 'hieb': HIEB,
        'dreiecke': drei, 'quellen': sorted(set(QUELLEN)), 'lizenz': 'Quaternius, CC0 1.0 (Lizenzdatei je Paket)'}
for z_, (a_, n_) in BEWEGT.items():
    info[z_ + '_s'] = round(n_ / FPS, 3)
for b_ in ARM.data.bones:     # Finger als „hand_…“ (spielname): figur.gd zählt sie sonst als Körper, durch den die Waffe geht
    alt_n, neu_n = b_.name, spielname(b_.name)
    if alt_n == neu_n: continue
    b_.name = neu_n     # Blender zieht nur die Kurven der zugewiesenen Bewegung nach: die anderen von Hand
    for a_ in bpy.data.actions:
        for fc in [fc for la in a_.layers for st in la.strips for cb in st.channelbags for fc in cb.fcurves]:
            if fc.data_path.startswith('pose.bones["%s"]' % alt_n):
                fc.data_path = fc.data_path.replace('pose.bones["%s"]' % alt_n, 'pose.bones["%s"]' % neu_n)
                if fc.group and fc.group.name == alt_n: fc.group.name = neu_n
bpy.ops.object.select_all(action='SELECT')
glb_pfad = os.path.join(OUT, 'kobold-%s.glb' % KIT)
bpy.ops.export_scene.gltf(filepath=glb_pfad, export_format='GLB', export_animations=True,
                          export_animation_mode='ACTIONS', export_skins=True, export_apply=False, export_yup=True,
                          export_image_format='AUTO', export_vertex_color='ACTIVE', export_all_vertex_colors=False)
quat_stetig(glb_pfad)
if os.environ.get('BLEND'): bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'kobold-%s.blend' % KIT))
json.dump(info, open(os.path.join(OUT, 'kobold-%s-info.json' % KIT), 'w'), indent=1, ensure_ascii=False)
print('FERTIG', KIT, json.dumps({k: v for k, v in info.items() if k != 'weg'}, ensure_ascii=False))

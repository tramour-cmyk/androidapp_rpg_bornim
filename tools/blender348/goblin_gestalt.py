# Goblins auf gekauftem Körper, nach der Methode Kobold (kobold_gestalt.py, Kaufmann 10.12.; Chef 10.12., 16:29 „1 ja“, 16:49
# „in der grafischen Überarbeitung von Goblin … Fable … Und dass das mit den Animationen auch läuft“; 16:04 „die sollen vor allem
# nicht alle gleich ausschauen … Uniformität ist schlecht. Lebendig.“; 17:06 „Gleichtakt wollen wir definitiv nicht“).
# Alles aus dem Bestand (LISTE-BESTAND, Quaternius, CC0 1.0): Trachtenteile aus Modular Character Outfits Fantasy (Source: Ranger,
# Peasant, Knight, Wizard gemischt), Kopf und Hals Regular_Male_FullBody, Haare aus Universal Base Characters, Bewegungen aus der
# Universal Animation Library 1 (Pro) und 2. Eigen sind Maße und Farben (Kopfform v3/kopf.py, lange Ohren, Anteile, Haltung,
# Haut grün in drei Tönen, Tracht zu dunklem Leder und Lumpen gefärbt, Augen gelb mit Schlitz) und zwei kleine Hauer wie bei Grak.
# Waffen aus waffen.py in der Faust der gekauften Bewegungen.
# Aufruf: OUT=<ordner> CC0=<cc0> KAUF=<kaufpakete> WAFFEN=<ordner mit scimitar-rost.glb …> ART=goblin KIT=leder|kappe|helm python -I goblin_gestalt.py
#         -> <OUT>/<art>-<kit>.glb, <art>-<kit>-info.json
import bpy, bmesh, os, sys, json, math
import numpy as np
from mathutils import Vector, Matrix, Quaternion
from mathutils.bvhtree import BVHTree
from PIL import Image, ImageDraw, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, 'v3'))
import kopf as K

OUT = os.environ.get('OUT', os.path.expanduser('~/koboldg'))
CC0 = os.environ.get('CC0', os.path.expanduser('~/cc0'))
KAUF = os.environ.get('KAUF', '/home/user/bornim-kaufmodelle')
WAFFEN = os.environ.get('WAFFEN', os.path.expanduser('~/waffen'))
KIT = os.environ.get('KIT', 'kappe')
TEX = int(os.environ.get('TEX', '1024'))
os.makedirs(os.path.join(OUT, 'tex'), exist_ok=True)


def zahl(name, vorgabe):
    return float(os.environ.get(name, vorgabe))


ART = os.environ.get('ART', 'goblin')
# je Kit: Größe (m), Waffen, Teile der Tracht (Netze aus All_Male.gltf), Farbe je Teil (Anfang des Netznamens -> Farbe, auf die das
# gekaufte Bild gezogen wird), Haar, Statur (dick: Rumpf quer; bein; kopf; arm), Haltung (beug), Haut, Kopfform, Bewegungen, Takt
ARTEN = {'goblin': {
    # Säbel und Schild: der Schläger der Horde, breit, Irokesenkamm, Lederwams mit Stachelschulter
    'leder': dict(h=1.10, r='scimitar-rost', l='round_shield-grob',
                  teile=['Male_Ranger_Body', 'Male_Ranger_Body_Belt_1', 'Male_Ranger_Arms', 'Male_Ranger_Arms_Bracer', 'Male_Peasant_Legs',
                         'Male_Ranger_Feet_Boots', 'Male_Knight_Acc_Pauldron_Spike'],
                  farbe={'Male_Ranger': 0x3A2A1C, 'Male_Peasant': 0x24221E, 'Male_Knight': 0x34363A},
                  haare=['Hair_Mohawk'], haarfarbe=0x181410, dick=1.15, bein=0.55, kopf=1.5, arm=1.15, beug='5,7,7,-6,-12',
                  haut=0x4A5A34, form=dict(breite=0.10, kiefer=0.22, nase=0.45, kinn=0.010, laenge=0.10), ohr=0.115, hauer=1.0, takt=1.0,
                  bew={'Stehen': 'Idle_Shield_Loop', 'Gehen': 'Walk_Loop', 'Rennen': 'Jog_Fwd_Loop', 'Zurück': 'Jog_Bwd_Loop',
                       'Hieb': 'Sword_Regular_A', 'Hieb2': 'Shield_OneShot', 'Hieb3': 'Sword_Regular_C', 'Abwehr': 'Sword_Block',
                       'Ausweichen': 'Jog_Right_Loop', 'Ausweichen links': 'Jog_Left_Loop', 'Treffer': 'Hit_Shoulder_L',
                       'Treffer2': 'Hit_Stomach', 'Tod': 'Death02', 'Tod2': 'Death01', 'Tod3': 'Hit_Knockback'}),
    # Handbeil: der Kleine, Hagere mit der Kapuze, lauert tief, hackt von oben
    'kappe': dict(h=1.00, r='handaxe-rost', l='',
                  teile=['Male_Peasant_Body', 'Male_Peasant_Arms', 'Male_Ranger_Legs', 'Male_Peasant_Feet', 'Male_Ranger_Head_Hood',
                         'Male_Knight_Acc_Scarf'],
                  farbe={'Male_Peasant': 0x2C2A20, 'Male_Ranger_Legs': 0x30241A, 'Male_Ranger_Head': 0x2A1E18, 'Male_Knight': 0x3C1C16},
                  haare=[], haarfarbe=0x181410, dick=1.0, bein=0.52, kopf=1.6, arm=1.2, beug='6,8,8,-10,-16',
                  haut=0x4A5C46, form=dict(nase=0.85, hoecker=0.016, kinn=0.016, laenge=0.26, breite=-0.06, ohren=0.3), ohr=0.12, hauer=0.6, takt=0.9,
                  bew={'Stehen': 'Sword_Idle', 'Gehen': 'Crouch_Fwd_Loop', 'Rennen': 'Jog_Fwd_Loop', 'Zurück': 'Jog_Bwd_Loop',
                       'Hieb': 'Sword_Heavy_A', 'Hieb2': 'Sword_Light_B', 'Hieb3': 'Sword_UpperCut', 'Abwehr': 'Dodge_Left',
                       'Ausweichen': 'Dodge_Right', 'Ausweichen links': 'Dodge_Left', 'Treffer': 'Hit_Head',
                       'Treffer2': 'Hit_Shoulder_R', 'Tod': 'Hit_Knockback', 'Tod2': 'Death02', 'Tod3': 'Death01'}),
    # zwei Klingen: der Lange mit dem Hörnerhelm, sehnig, schnell, Stoffwams mit Schulterstück
    'helm': dict(h=1.18, r='scimitar-rost', l='dagger-rost',
                 teile=['Male_Knight_Body_Cloth', 'Male_Peasant_Arms', 'Male_Ranger_Legs', 'Male_Ranger_Feet_Boots', 'Male_Knight_Head_Horns',
                        'Male_Ranger_Acc_Pauldron'],
                 farbe={'Male_Knight_Body': 0x3A2420, 'Male_Knight_Head': 0x3A3A3C, 'Male_Peasant': 0x2A2A24, 'Male_Ranger': 0x2E2418},
                 haare=[], haarfarbe=0x181410, dick=1.05, bein=0.60, kopf=1.45, arm=1.2, beug='0,0,0,-12,-22',
                 haut=0x5E6238, form=dict(nase=0.6, kinn=0.02, laenge=0.18, kiefer=0.08, brauen=0.014), ohr=0.105, hauer=0.8, takt=0.82,
                 bew={'Stehen': 'Zombie_Idle_Loop', 'Gehen': 'Zombie_Walk_Fwd_Loop', 'Rennen': 'Jog_Fwd_Loop', 'Zurück': 'Jog_Bwd_Loop',
                      'Hieb': 'Sword_Light_Combo', 'Hieb2': 'Sword_Regular_B', 'Hieb3': 'Sword_Dash', 'Abwehr': 'Sword_Block',
                      'Ausweichen': 'Dodge_Right', 'Ausweichen links': 'Dodge_Left', 'Treffer': 'Hit_Chest',
                      'Treffer2': 'Hit_Head', 'Tod': 'Death01', 'Tod2': 'Hit_Knockback', 'Tod3': 'Death02'}),
}}
KITS = ARTEN[ART][KIT]
HAUT = KITS['haut']
HAAR = KITS['haarfarbe']
AUGE = 0xE0B020                                         # gelb
ZAHN = 0xC8BC98
FORM = dict(K.FORMEN['kantig'])
FORM.update(nase=0.5, hoecker=0.010, nasenbreite=0.45, spitze=0.008, ohren=1.3, brauen=0.006,
            augen_gross=zahl('KAUGE', 0.9), augen_schmal=0.0, augen_tief=0.004, bdick=0.6, bwinkel=0.002)
FORM.update(KITS['form'])
if not KITS['ohr']: FORM['ohren'] = 0.0     # unter dem Helm
BEIN_L, BEIN_D, RUMPF, KOPF_F, HAND_F, DICK, ARM_F = KITS['bein'], 0.9 * KITS['dick'], 0.88, KITS['kopf'], 1.3, KITS['dick'], KITS['arm']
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


# ---------------------------------------------------------------- (1) Tracht und Gerüst: Teile aus allen Männertrachten gemischt
bpy.ops.wm.read_factory_settings(use_empty=True)
teile = importiere(finde('All_Male.gltf', 'Outfits'))
ARM = next(o for o in teile if o.type == 'ARMATURE'); ARM.name = 'Goblin'
T = {}
for o in teile:
    if o.type != 'MESH': continue
    if o.name.split('.')[0] in KITS['teile'] and o.name.split('.')[0] not in T: T[o.name.split('.')[0]] = o
    else: bpy.data.objects.remove(o)
fehlt = [t for t in KITS['teile'] if t not in T]
assert not fehlt, fehlt

# Lumpen: der Saum von Wams und Kittel ausgefranst (Randecken unten zufällig weg; das Paket hat keine Risse)
rs_ = np.random.RandomState(sum(map(ord, KIT)))
for n, o in T.items():
    if '_Body' not in n or 'Belt' in n: continue
    bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table()
    zs = np.array([v.co.z for v in bm.verts]); grenze = zs.min() + 0.3 * (zs.max() - zs.min())
    for runde in range(2):
        rand = [v for v in bm.verts if v.is_boundary and v.co.z < grenze and rs_.rand() < 0.4]
        bmesh.ops.delete(bm, geom=rand, context='VERTS'); bm.verts.ensure_lookup_table()
    bm.to_mesh(o.data); bm.free()

# ---------------------------------------------------------------- (2) Kopf und Hals der Kauffigur, Haar
kt = importiere(finde('Regular_Male_FullBody.gltf'))
KOPF = next(o for o in kt if o.type == 'MESH' and o.name.startswith('Regular'))
AUGEN = next(o for o in kt if o.type == 'MESH' and o.name.startswith('Eyes'))
for o in kt:
    if o not in (KOPF, AUGEN): bpy.data.objects.remove(o)
HAARE = []
for n in KITS['haare'] + ([] if os.environ.get('BRAUEN', '0') == '0' else ['Eyebrows_Thick']):     # ohne Brauenhaar: der Wulst reicht, die Augen bleiben von oben sichtbar
    ht = importiere(finde(n + '.gltf', 'Rigged to Head Bone'))
    h = next(o for o in ht if o.type == 'MESH')
    for o in ht:
        if o is not h: bpy.data.objects.remove(o)
    HAARE.append(h)
AMKOPF = [o for n, o in T.items() if '_Head_' in n]     # Kapuze, Helm: gehen mit der Kopfform mit
for o in [KOPF, AUGEN] + HAARE:
    an_ruestung(o, ARM)
# wie Grak: Kopf, Hals und Brustansatz behalten; was die Tracht deckt, fällt weg, was durchstäche, rückt 4 mm unter den Stoff
V = welt(KOPF)
w_kh = gewicht_feld(KOPF, ('Head', 'neck_01'))
stoff_v, stoff_f = [], []
for o in [o for n, o in T.items() if '_Body' in n or '_Arms' in n]:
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
KOPF.name = 'Goblin_Kopf'

# ---------------------------------------------------------------- (3) Kopfform: breiter Kiefer, Hakennase, lange Ohren zur Seite
P = K.forme([KOPF, AUGEN] + HAARE + AMKOPF, FORM, haut=KOPF)
# Ohren lang und spitz nach außen hinten: der äußere Teil des Ohrs wird zur Seite gezogen und läuft spitz zu
V = welt(KOPF); x, y, z = V[:, 0], V[:, 1], V[:, 2]
SPITZ = zahl('KSPITZ', KITS['ohr'])
for s in (1.0, -1.0):
    seite = x * s
    hoch = (z > P['augen_z'] - 0.05) & (z < P['augen_z'] + 0.06)
    aussen = float(seite[hoch].max())
    ohr = glatt(aussen - 0.030, aussen - 0.016, seite) * hoch
    if not (ohr > 0.5).any(): continue
    zm, ym = float(z[ohr > 0.5].mean()), float(y[ohr > 0.5].mean())
    t = glatt(aussen - 0.022, aussen, seite) * ohr
    V[:, 0] += s * SPITZ * t ** 1.3
    V[:, 2] = np.where(t > 0, zm + (z - zm) * (1 - 0.6 * t) + 0.55 * SPITZ * t, V[:, 2])
    V[:, 1] = np.where(t > 0, ym + (y - ym) * (1 - 0.5 * t) + 0.45 * SPITZ * t, V[:, 1])
setze(KOPF, V)
P = K.merkpunkte(KOPF, AUGEN)

# Helm: das Visier weg, damit das Gesicht zu sehen ist (Chef: jeder Goblin eigene Gestalt; ein gesichtsloser Helm liest sich als Ritter)
for o in AMKOPF:
    if 'Horns' not in o.name and 'Armet' not in o.name: continue
    W_ = welt(o)
    vorn = (W_[:, 1] < P['augen_y'] + zahl('VISIER_Y', 0.035)) & (W_[:, 2] < P['augen_z'] + zahl('VISIER_O', 0.035)) & (np.abs(W_[:, 0]) < P['augen_x'] + zahl('VISIER_X', 0.03))
    bm = bmesh.new(); bm.from_mesh(o.data); bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.verts[i] for i in np.nonzero(vorn)[0]], context='VERTS')
    bm.to_mesh(o.data); bm.free()
    print('VISIER %s: %d Ecken weg' % (o.name, int(vorn.sum())))

def rohr(punkte, radien, n=8):
    verts, faces = [], []
    for i, (p, r) in enumerate(zip(punkte, radien)):
        d = (punkte[min(i + 1, len(punkte) - 1)] - punkte[max(i - 1, 0)]).normalized()
        a = d.orthogonal().normalized(); b = d.cross(a).normalized()
        for k in range(n):
            ang = 2 * math.pi * k / n
            verts.append(p + (a * math.cos(ang) + b * math.sin(ang)) * r)
    for i in range(len(punkte) - 1):
        for k in range(n):
            faces.append((i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k))
    return verts, faces


# Hauer wie bei Grak (grak_gestalt.py), kleiner: aus dem Unterkiefer an den Mundwinkeln vor der Oberlippe nach oben
HAUER = []
V = welt(KOPF); x, y, z = V[:, 0], V[:, 1], V[:, 2]
for s in (-1, 1):
    g = KITS['hauer'] * (1.0 if s > 0 else 0.8)     # ungleich lang
    m_ = (np.abs(x - s * 0.022) < 0.006) & (np.abs(z - (P['mund_z'] - 0.008)) < 0.007) & (y < P['mitte'][1])
    yb = float(y[m_].min()) + 0.006 if m_.any() else P['kinn_y'] + 0.006
    b = Vector((s * 0.021, yb, P['mund_z'] - 0.012))
    pts = [b + Vector((s * 0.003 * t_ ** 1.5, -0.016 * math.sin(t_ * math.pi / 2), 0.046 * g * t_)) for t_ in np.linspace(0, 1, 6)]
    vs, fs = rohr(pts, [0.0064, 0.0062, 0.0054, 0.0042, 0.0026, 0.0004])
    me = bpy.data.meshes.new('Goblin_Hauer'); me.from_pydata([tuple(v) for v in vs], [], fs); me.update()
    o = bpy.data.objects.new('Goblin_Hauer_%s' % ('l' if s > 0 else 'r'), me); bpy.context.scene.collection.objects.link(o)
    o.vertex_groups.new(name='Head').add(range(len(vs)), 1.0, 'REPLACE')
    for p_ in me.polygons: p_.use_smooth = True
    an_ruestung(o, ARM); HAUER.append(o)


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
    return a


def faerbe_auge(a):
    # Iris bernstein, Augapfel gelblich trüb, Pupille ein senkrechter Schlitz (Entwurf A)
    Hh, Ww = a.shape[:2]
    mx, mn = a.max(2), a.min(2)
    s = np.where(mx > 0, (mx - mn) / np.maximum(mx, 1e-6), 0)
    iris = np.clip((s - 0.15) / 0.15, 0, 1)
    dunkel = (a.mean(2) < 0.08) & (iris < 0.5)     # Pupille
    b = a * np.array([0.85, 0.62, 0.22])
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
        m2 = m.copy(); m2.name = 'Goblin_' + art
        kn = farbknoten(m2)
        kn.image = bpy.data.images.load(speichere(fn(lade(kn.image, kante)), '%s_%s_%s.png' % (ART, art, KIT)), check_existing=True)
        NEU[(m.name, art)] = m2
    o.data.materials[i] = NEU[(m.name, art)]



def farbe_von(name):
    for k in sorted(KITS['farbe'], key=len, reverse=True):
        if name.startswith(k): return KITS['farbe'][k]
    raise SystemExit('keine Farbe für ' + name)


for o in [KOPF] + list(T.values()):
    for i, m in enumerate(o.data.materials):
        if m is None: continue
        if m.name.startswith('MI_Regular'): umfaerben(o, i, 'haut', faerbe_haut)
        else:
            z_ = farbe_von(o.name); eisen = z_ in (0x34363A, 0x3A3A3C)
            umfaerben(o, i, 'tracht_%06x' % z_, (lambda a, z_=z_, eisen=eisen: schmutz(schmutz(auf_farbe(a, z_, 0.6 if eisen else 0.5, 0.0 if eisen else 0.2), 0.85, 7), 0.5, 23, ton=(0.35, 0.3, 0.25))))
umfaerben(AUGEN, 0, 'auge', faerbe_auge, 256)
for h in HAARE:
    umfaerben(h, 0, 'haar', lambda a: schmutz(auf_farbe(a, HAAR, 1.4), 0.25, 11), 512)
# Hauer: Zahnfarbe als Eckfarbe auf weißem Bild
mz = bpy.data.materials.new('Goblin_Zahn'); mz.use_nodes = True
tz = mz.node_tree.nodes.new('ShaderNodeTexImage')
tz.image = bpy.data.images.load(speichere(np.ones((8, 8, 3), np.float32) * srgb(ZAHN)[None, None, :], 'zahn.png'), check_existing=True)
mz.node_tree.links.new(tz.outputs['Color'], mz.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
for o in HAUER:
    o.data.materials.append(mz); o.data.uv_layers.new()
# nur das Farbbild ins Spiel (der Toon-Shader liest keine Normalen, Rauheit, ORM)
for m in bpy.data.materials:
    if not m.node_tree: continue
    for n_ in list(m.node_tree.nodes):
        if n_.type == 'TEX_IMAGE' and n_.image and any(k in n_.image.name for k in ('Normal', 'Rough', 'ORM')):
            m.node_tree.nodes.remove(n_)
for o in [o for o in bpy.data.objects if o.type == 'MESH']:
    ca = o.data.color_attributes.get('Col') or o.data.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER')
    for d in ca.data: d.color = (1.0, 1.0, 1.0, 0.0 if o is AUGEN else 1.0)     # Augen glimmen (Eckfarbe mit Alpha 0, wie beim Schamanen)

# ---------------------------------------------------------------- (5) Anteile und Haltung: als Pose stellen, dann zur Ruhelage machen
bpy.context.view_layer.objects.active = ARM
PB = ARM.pose.bones
for s in 'lr':
    ARM.data.bones['foot_' + s].inherit_scale = 'NONE'
    PB['thigh_' + s].scale = (BEIN_D, BEIN_L, BEIN_D)
    PB['clavicle_' + s].scale = (1 / RUMPF,) * 3
    PB['upperarm_' + s].scale = (1.0, ARM_F, 1.0)
    PB['hand_' + s].scale = (HAND_F / ARM_F ** 0.5,) * 3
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


def uebertrage(q_name, z_name, bis=None, takt=1.0):
    q = bpy.data.actions[q_name]; binde(UA, q)
    a0, a1 = [int(round(v)) for v in q.frame_range]
    if bis: a1 = min(a1, a0 + bis)
    z = bpy.data.actions.new(z_name); z.use_fake_user = True; ARM.animation_data.action = z
    for f in range(a0, a1 + 1):
        sc.frame_set(f)
        D = {}
        for b in reihen:
            pu = UA.pose.bones.get(b)
            D[b] = (pu.matrix.to_quaternion() @ r_ual[b].inverted()) if pu else Quaternion()
        for b in reihen:
            pb = ARM.pose.bones[b]
            dp = D[eltern[b]] if eltern[b] else Quaternion()
            pb.rotation_quaternion = FAUST_R.get(b) or (r_uns[b].inverted() @ (dp.inverted() @ D[b]) @ r_uns[b])
            pb.keyframe_insert('rotation_quaternion', frame=(f - a0) * takt)
            if b == 'pelvis':
                d_ = UA.pose.bones['pelvis'].matrix.translation - becken_ual
                pb.location = r_uns[b].inverted() @ (d_ * mass)
                pb.keyframe_insert('location', frame=(f - a0) * takt)
    return z, int(round((a1 - a0) * takt))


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
if KITS['l']:     # linke Faust aus der gekauften Schildhaltung (Dolch, Schild, Bogen bleiben in der Hand)
    gl_a, _ = uebertrage('Idle_Shield_Loop', 'GriffL')
    sc.frame_set(0)
    for pb in ARM.pose.bones:
        if pb.name.endswith('_l') and pb.name.split('_')[0] in ('thumb', 'index', 'middle', 'ring', 'pinky'):
            FAUST_R[pb.name] = pb.rotation_quaternion.copy()
    bpy.data.actions.remove(gl_a)
    griff_a, _ = uebertrage('Sword_Idle', 'Griff')
BEWEGT = {z_: uebertrage(q_, z_, KURZ.get(q_), TAKT) for q_, z_ in ZU}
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
    mx = np.array([heb[max(0, i - 2):i + 3].max() for i in range(len(heb))])
    gl = np.array([mx[max(0, i - 2):i + 3].mean() for i in range(len(mx))])
    gl = np.maximum(gl, heb)
    for f in range(n_ + 1):
        sc.frame_set(f)
        pbk.location = pbk.location + r_uns['pelvis'].inverted() @ Vector((0.0, 0.0, float(gl[f])))
        pbk.keyframe_insert('location', frame=f)
    sc.frame_set(n_); bpy.context.view_layer.update()
    print('BODEN %s: tiefster Punkt %.3f m, gehoben bis %.3f m, danach am Ende %.3f m' % (z_, min(tief), gl.max(), tiefster()))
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
    mat = bpy.data.materials.new('Goblin_' + name); mat.use_nodes = True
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
klein = KITS['h'] / 1.08 * 0.80     # Waffen der Goblins gegen die Menschenwaffen verkleinert (figur.gd Runde 3)
WR = waffe(KITS['r'], 'r', 'Waffe', klein)
if KITS['l']: waffe(KITS['l'], 'l', 'Waffe_Schild' if 'shield' in KITS['l'] else 'Waffe_L', klein, schild='shield' in KITS['l'])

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
info = {'waffen': [], 'geruest': 'cc0', 'groesse_cm': round(grenzen()[1] * 100, 1), 'fps': FPS, 'weg': WEG, 'hieb': HIEB,
        'dreiecke': drei, 'quellen': sorted(set(QUELLEN)), 'lizenz': 'Quaternius, CC0 1.0 (Lizenzdatei je Paket)'}
for z_, (a_, n_) in BEWEGT.items():
    info[z_ + '_s'] = round(n_ / FPS, 3)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, '%s-%s.glb' % (ART, KIT)), export_format='GLB', export_animations=True,
                          export_animation_mode='ACTIONS', export_skins=True, export_apply=False, export_yup=True,
                          export_image_format='AUTO', export_vertex_color='ACTIVE', export_all_vertex_colors=False)
if os.environ.get('BLEND'): bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, '%s-%s.blend' % (ART, KIT)))
json.dump(info, open(os.path.join(OUT, '%s-%s-info.json' % (ART, KIT)), 'w'), indent=1, ensure_ascii=False)
print('FERTIG', KIT, json.dumps({k: v for k, v in info.items() if k != 'weg'}, ensure_ascii=False))

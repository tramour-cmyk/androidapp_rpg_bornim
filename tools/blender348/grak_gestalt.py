# 348.12 Gestalt (Update 26.12.: Grak NEU — Ritterrüstung, Irokese, Karmin-Umhang, Omie-Großaxt, 2,00 m):
# Aus vorhandenem Bestand (Quaternius CC0 1.0: All_Male.gltf Knight/Noble, Superhero_Male_FullBody.gltf Kopf,
# Hair_Mohawk.gltf, Eyebrows_Thick.gltf, UAL; Omie CC0: sm_greataxe.obj mit Rückfall auf WAFFEN/greataxe-grak.glb).
# Keine flache Brustplatte (kein Z-Fighting), prozedural gewebter Karmin-Umhang (kein Gürtel-Clipping, keine Icon-Reste),
# aufrechte Zweihand-Pose (GRAK_HALT), Blatt 38° gedreht, Knochen „axt“, Hieb/Tod/Wurzelweg unverändert für grak_348.gd & stiel_2024.gd.
# Aufruf: OUT=<ordner> CC0=<cc0-ordner> [KAUF=<pfad(;pfad)>] WAFFEN=<ordner> [UAL=<UAL1.glb>] python -I grak_gestalt.py
#         -> <OUT>/grak-gestalt.glb, grak-gestalt-info.json
import bpy, bmesh, os, sys, json, math, random
import numpy as np
from mathutils import Vector, Matrix, Quaternion
from mathutils.bvhtree import BVHTree
from PIL import Image, ImageDraw, ImageFilter

OUT = os.environ.get('OUT', os.path.expanduser('~/grakg'))
CC0 = os.environ.get('CC0', os.path.expanduser('~/cc0'))
KAUF = os.environ.get('KAUF', '')
WAFFEN = os.environ.get('WAFFEN', os.path.expanduser('~/waffen'))
TEX = int(os.environ.get('TEX', '1024'))
TEX_DIR = os.path.join(OUT, 'tex')
os.makedirs(TEX_DIR, exist_ok=True)
random.seed(348)
RNG = np.random.default_rng(348)

HOEHE = 2.00
AXT_LAENGE = 1.942
AXT_GRIFF = 0.68
AXT_KOPF = 1.162
AXT_BLATT_GRAD = float(os.environ.get('AXT_BLATT_GRAD', '0.0'))
QUELLEN = []


def srgb(h):
    return np.array([((h >> s) & 255) / 255.0 for s in (16, 8, 0)], dtype=np.float32)


def _wurzeln(extra=None):
    ws = []
    if extra:
        ws += [p for p in str(extra).split(os.pathsep) if p and os.path.isdir(p)]
    for p in ([p for p in KAUF.split(os.pathsep) if p] + [CC0]):
        if p and os.path.isdir(p) and p not in ws:
            ws.append(p)
    return ws


def finde_opt(name, in_pfad='', extra=None):
    teil = in_pfad.replace('/', os.sep)
    for wurzel in _wurzeln(extra):
        for wo, _, fs in sorted(os.walk(wurzel)):
            if name in fs and (not teil or teil in wo):
                return os.path.join(wo, name)
    return None


def finde(name, in_pfad='', extra=None):
    p = finde_opt(name, in_pfad, extra)
    if p is None:
        raise SystemExit('fehlt im Bestand: %s (KAUF=%s, CC0=%s)' % (name, KAUF, CC0))
    return p


def load_img(path, size=1024, mode='RGB'):
    im = Image.open(path).convert(mode)
    if size and im.size[0] != size:
        im = im.resize((size, size), Image.LANCZOS)
    return np.asarray(im, dtype=np.float32) / 255.0


def save_img(arr, name, mode='RGB'):
    p = os.path.join(TEX_DIR, name)
    Image.fromarray((np.clip(arr, 0.0, 1.0) * 255).astype(np.uint8), mode=mode).save(p)
    return p


def hsv_np(a):
    mx = a.max(2); mn = a.min(2); d = mx - mn
    h = np.zeros_like(mx)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    m = d > 1e-6
    i = m & (mx == r); h[i] = ((g[i] - b[i]) / d[i]) % 6
    i = m & (mx == g) & ~(mx == r); h[i] = (b[i] - r[i]) / d[i] + 2
    i = m & (mx == b) & ~(mx == r) & ~(mx == g); h[i] = (r[i] - g[i]) / d[i] + 4
    return h * 60.0, np.where(mx > 0, d / np.maximum(mx, 1e-6), 0.0), mx


def glatt(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def fbm_noise(h, w, freqs=(4, 8, 16, 32)):
    out = np.zeros((h, w), dtype=np.float32)
    ws = 0.0
    for f in freqs:
        gh, gw = max(2, h // f), max(2, w // f)
        r = RNG.random((gh, gw)).astype(np.float32)
        im = Image.fromarray((r * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC)
        wt = f / 32.0
        out += (np.asarray(im, np.float32) / 255.0) * wt
        ws += wt
    out /= max(ws, 1e-5)
    return np.clip((out - out.min()) / max(out.max() - out.min(), 1e-5), 0.0, 1.0)


def importiere(pfad):
    vorher = set(bpy.data.objects)
    if pfad.lower().endswith('.obj'):
        bpy.ops.wm.obj_import(filepath=pfad)
    else:
        bpy.ops.import_scene.gltf(filepath=pfad)
    neu = [o for o in bpy.data.objects if o not in vorher]
    for o in list(neu):
        if o.type == 'MESH' and o.name.startswith('Icosphere'):
            neu.remove(o); bpy.data.objects.remove(o)
    QUELLEN.append(os.path.basename(pfad))
    return neu


def welt(o):
    co = np.empty(len(o.data.vertices) * 3)
    o.data.vertices.foreach_get('co', co)
    M = np.array(o.matrix_world)
    return co.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3]


def setze(o, W):
    Mi = np.array(o.matrix_world.inverted())
    o.data.vertices.foreach_set('co', (W @ Mi[:3, :3].T + Mi[:3, 3]).ravel())
    o.data.update()


def gruppe(o, name):
    return o.vertex_groups.get(name) or o.vertex_groups.new(name=name)


def gewicht_feld(o, namen):
    idx = {o.vertex_groups[n].index for n in namen if n in o.vertex_groups}
    w = np.zeros(len(o.data.vertices))
    for v in o.data.vertices:
        for g in v.groups:
            if g.group in idx:
                w[v.index] += g.weight
    return w


def an_ruestung(o, arm):
    o.parent = arm
    o.matrix_parent_inverse = arm.matrix_world.inverted()
    mod = next((m for m in o.modifiers if m.type == 'ARMATURE'), None) or o.modifiers.new('Armature', 'ARMATURE')
    mod.object = arm


def make_tex_mat(name, img_path):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get('Principled BSDF')
    ti = mat.node_tree.nodes.new('ShaderNodeTexImage')
    img = bpy.data.images.load(img_path, check_existing=False)
    img.name = os.path.splitext(os.path.basename(img_path))[0]
    ti.image = img
    mat.node_tree.links.new(ti.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = 0.95
    return mat


def ensure_white_vcol(o):
    me = o.data
    ca = me.color_attributes.get('Col') or me.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER')
    for d in ca.data:
        d.color = (1.0, 1.0, 1.0, 1.0)


def paint_mask_uv(b, o, weight, color, strength=1.0, blur=1.0):
    Hh, Ww = b.shape[:2]
    mk = np.zeros((Hh, Ww), np.float32)
    me = o.data; uv = me.uv_layers.active.data
    me.calc_loop_triangles()
    for tri in me.loop_triangles:
        g3 = weight[list(tri.vertices)]
        if g3.max() < 0.02:
            continue
        q = np.array([(uv[li].uv[0] % 1.0 * Ww, (1.0 - uv[li].uv[1] % 1.0) * Hh) for li in tri.loops])
        x0, y0 = max(int(np.floor(q[:, 0].min())), 0), max(int(np.floor(q[:, 1].min())), 0)
        x1, y1 = min(int(np.ceil(q[:, 0].max())) + 1, Ww), min(int(np.ceil(q[:, 1].max())) + 1, Hh)
        if x1 <= x0 or y1 <= y0:
            continue
        gx, gy = np.meshgrid(np.arange(x0, x1) + 0.5, np.arange(y0, y1) + 0.5)
        d = (q[1, 1] - q[2, 1]) * (q[0, 0] - q[2, 0]) + (q[2, 0] - q[1, 0]) * (q[0, 1] - q[2, 1])
        if abs(d) < 1e-9:
            continue
        l0 = ((q[1, 1] - q[2, 1]) * (gx - q[2, 0]) + (q[2, 0] - q[1, 0]) * (gy - q[2, 1])) / d
        l1 = ((q[2, 1] - q[0, 1]) * (gx - q[2, 0]) + (q[0, 0] - q[2, 0]) * (gy - q[2, 1])) / d
        l2 = 1.0 - l0 - l1
        drin = (l0 >= -0.02) & (l1 >= -0.02) & (l2 >= -0.02)
        w = np.clip(l0 * g3[0] + l1 * g3[1] + l2 * g3[2], 0.0, 1.0)
        mk[y0:y1, x0:x1] = np.where(drin, np.maximum(mk[y0:y1, x0:x1], w), mk[y0:y1, x0:x1])
    if blur > 0:
        mk = np.asarray(Image.fromarray((mk * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(blur * Ww / 1024.0)), np.float32) / 255.0
    mk = mk[..., None] * strength
    return b * (1.0 - mk) + np.array(color, dtype=np.float32)[None, None, :] * mk


def make_tube_mesh(name, pts, rads, n=8, mat=None, bone='Head', arm=None):
    verts, faces = [], []
    for i, (p, r) in enumerate(zip(pts, rads)):
        d = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        a = d.orthogonal().normalized(); b = d.cross(a).normalized()
        for k in range(n):
            ang = 2 * math.pi * k / n
            verts.append(p + (a * math.cos(ang) + b * math.sin(ang)) * r)
    for i in range(len(pts) - 1):
        for k in range(n):
            faces.append((i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k))
    verts.append(pts[0] - (pts[1] - pts[0]).normalized() * rads[0] * 0.3)
    faces += [(len(verts) - 1, (k + 1) % n, k) for k in range(n)]
    if rads[-1] > 0:
        verts.append(pts[-1]); m = len(pts) - 1
        faces += [(len(verts) - 1, m * n + k, m * n + (k + 1) % n) for k in range(n)]
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in verts], [], faces); me.update()
    if not me.uv_layers:
        me.uv_layers.new()
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    if mat:
        me.materials.append(mat)
    gruppe(o, bone).add(range(len(verts)), 1.0, 'REPLACE')
    an_ruestung(o, arm)
    for p in me.polygons:
        p.use_smooth = True
    ensure_white_vcol(o)
    return o


def recolor_knight_clean(src_png, out_name, metal_mul=0.42, cloth_hex=0x6A1616, leather_mul=0.38):
    a = load_img(src_png, TEX)
    h, s, _ = hsv_np(a)
    blue_cloth = np.clip((s - 0.18) / 0.16, 0.0, 1.0) * np.clip(1.0 - np.abs(h - 215.0) / 55.0, 0.0, 1.0)
    warm_leather = np.clip((s - 0.18) / 0.16, 0.0, 1.0) * np.clip(1.0 - np.abs(h - 30.0) / 24.0, 0.0, 1.0) * (1.0 - blue_cloth)
    metal = np.clip(1.0 - blue_cloth - warm_leather, 0.0, 1.0)
    lum = np.clip(a.mean(2, keepdims=True), 0.12, 0.72)
    cloth_col = srgb(cloth_hex)[None, None, :] * np.clip(lum / 0.34, 0.45, 1.40)
    metal_col = lum * metal_mul * np.array([0.96, 0.96, 0.99])[None, None, :]
    leath_col = lum * leather_mul * np.array([1.10, 0.82, 0.62])[None, None, :]
    b = cloth_col * blue_cloth[..., None] + leath_col * warm_leather[..., None] + metal_col * metal[..., None]
    ns = fbm_noise(TEX, TEX, (8, 16, 32))[..., None]
    b *= (0.90 + 0.18 * ns)
    return save_img(b, out_name)


def make_woven_cape_tex(out_name='grak_umhang.png', base_hex=0x681717):
    H, W = 512, 512
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    weave = 0.90 + 0.06 * np.sin((xx + yy) * 0.85) + 0.04 * np.sin((xx - yy) * 0.65)
    folds = 0.92 + 0.12 * np.sin(xx / W * math.pi * 6.0)
    grime = fbm_noise(H, W, (4, 8, 16, 32))
    b = srgb(base_hex)[None, None, :] * (weave * folds * (0.76 + 0.42 * grime))[..., None]
    b *= np.linspace(1.06, 0.48, H, dtype=np.float32)[:, None, None]
    border = (yy > H * 0.90) & (yy < H * 0.935)
    b[border] = srgb(0x4E3D2A) * 0.72
    edge_dirt = (yy >= H * 0.935) | (xx < W * 0.03) | (xx > W * 0.97)
    b[edge_dirt] *= 0.65
    return save_img(b, out_name)


def make_bone_tex(name='grak_zahn.png', base_hex=0x8A7A5E, grime_hex=0x352B1E):
    n1 = fbm_noise(256, 256, (4, 8, 16))
    b = srgb(grime_hex)[None, None, :] * (1.0 - n1[..., None]) * 0.78 + srgb(base_hex)[None, None, :] * (0.45 + 0.56 * n1[..., None])
    return save_img(b, name)


# ---------------------------------------------------------------- (1) Rüstung & Gerüst (Knight + Noble)
bpy.ops.wm.read_factory_settings(use_empty=True)
teile = importiere(finde('All_Male.gltf', 'Outfits'))
ARM = next(o for o in teile if o.type == 'ARMATURE'); ARM.name = 'Grak'
keep = {
    'Male_Knight_Body_Armor', 'Male_Knight_Arms', 'Male_Knight_Legs_Armor', 'Male_Knight_Feet_Armor',
    'Male_Knight_Acc_Pauldron_Spike', 'Male_Knight_Acc_Pauldron_Round',
    'Male_Noble_Acc_Gorget',
}
T = {}
for o in list(teile):
    if o.type == 'MESH':
        if o.name in keep:
            T[o.name] = o
        else:
            bpy.data.objects.remove(o)

sl = T.pop('Male_Knight_Acc_Pauldron_Round')
sr = sl.copy(); sr.data = sl.data.copy()
bpy.context.scene.collection.objects.link(sr); sr.name = 'Grak_Pauldron_R'
for v in sr.data.vertices:
    v.co.x = -v.co.x
for p_ in sr.data.polygons:
    p_.flip()
for gname in [g.name for g in sr.vertex_groups]:
    if gname.endswith('_l'): sr.vertex_groups[gname].name = gname[:-2] + '_tmp'
for gname in [g.name for g in sr.vertex_groups]:
    if gname.endswith('_r'): sr.vertex_groups[gname].name = gname[:-2] + '_l'
for gname in [g.name for g in sr.vertex_groups]:
    if gname.endswith('_tmp'): sr.vertex_groups[gname].name = gname[:-4] + '_r'
an_ruestung(sr, ARM)
bpy.data.objects.remove(sl)
T['Grak_Pauldron_R'] = sr

# ---------------------------------------------------------------- (2) Hobgoblin-Kopf, Irokese, Brauen, Hauer
kt = importiere(finde('Superhero_Male_FullBody.gltf'))
KOPF = next(o for o in kt if o.type == 'MESH' and o.name.startswith('SuperHero'))
AUGEN = next(o for o in kt if o.type == 'MESH' and o.name.startswith('Eyes'))
for o in kt:
    if o not in (KOPF, AUGEN):
        bpy.data.objects.remove(o)
an_ruestung(KOPF, ARM); an_ruestung(AUGEN, ARM)

V = welt(KOPF); w_kh = gewicht_feld(KOPF, ('Head', 'neck_01'))
weg = (V[:, 2] < 1.48) | (w_kh < 0.25)
bm = bmesh.new(); bm.from_mesh(KOPF.data); bm.verts.ensure_lookup_table()
bmesh.ops.delete(bm, geom=[bm.verts[i] for i in np.nonzero(weg)[0]], context='VERTS')
bm.to_mesh(KOPF.data); bm.free()
KOPF.name = 'Grak_Kopf'

V = welt(KOPF); x, y, z = V[:, 0], V[:, 1], V[:, 2]
jaw = glatt(1.56, 1.62, z) * (1.0 - glatt(1.66, 1.71, z))
V[:, 0] *= (1.0 + 0.14 * jaw)
brow = np.exp(-((x / 0.055) ** 2 + ((y + 0.085) / 0.03) ** 2 + ((z - 1.705) / 0.015) ** 2))
V[:, 1] -= 0.012 * brow; V[:, 2] -= 0.006 * brow * (1.0 - np.clip(np.abs(x) / 0.045, 0.0, 1.0))
nose = np.exp(-((x / 0.024) ** 2 + ((y + 0.10) / 0.03) ** 2 + ((z - 1.665) / 0.018) ** 2))
V[:, 0] += 0.30 * x * nose; V[:, 1] += 0.006 * nose
ohr = glatt(0.072, 0.080, np.abs(x)) * glatt(-0.015, -0.005, y) * (1.0 - glatt(0.040, 0.050, y)) * glatt(1.640, 1.655, z) * (1.0 - glatt(1.730, 1.745, z))
sp = ohr * (glatt(1.682, 1.728, z) ** 1.4)
V[:, 2] += 0.038 * sp; V[:, 1] += 0.022 * sp; V[:, 0] += np.sign(x) * 0.016 * sp
setze(KOPF, V)
OHR_SPITZE = float((V[:, 2] * (sp > 0.5)).max()) if (sp > 0.5).any() else 0.0

HAARE = []
for hf in ('Hair_Mohawk.gltf', 'Eyebrows_Thick.gltf'):
    hs = importiere(finde(hf, 'Rigged to Head Bone'))
    for o in hs:
        if o.type == 'MESH':
            an_ruestung(o, ARM); HAARE.append(o)
        else:
            bpy.data.objects.remove(o)

zahn_mat = make_tex_mat('Grak_Zahn', make_bone_tex())
for s in (-1, 1):
    b = Vector((s * 0.019, -0.090, 1.622))
    pts = [b + Vector((s * 0.003 * t ** 1.4, -0.016 * math.sin(t * math.pi / 2), 0.030 * t)) for t in np.linspace(0, 1, 7)]
    make_tube_mesh('Grak_Hauer_%s' % ('l' if s > 0 else 'r'), pts, [0.0052, 0.0048, 0.0042, 0.0034, 0.0024, 0.0014, 0.0], n=8, mat=zahn_mat, bone='Head', arm=ARM)

# ---------------------------------------------------------------- (3) Farben & gewebter Karmin-Umhang
knight_png = recolor_knight_clean(finde('T_Knight_BaseColor.png'), 'T_Knight_Grak.png', metal_mul=0.78, cloth_hex=0x701A19, leather_mul=0.76)
noble_png = recolor_knight_clean(finde('T_Noble_BaseColor.png'), 'T_Noble_Grak.png', metal_mul=0.75, cloth_hex=0x651716, leather_mul=0.72)
cape_png = make_woven_cape_tex('grak_umhang.png', base_hex=0x681717)

Vk = welt(KOPF); xk, yk, zk = Vk[:, 0], Vk[:, 1], Vk[:, 2]
vorn = 1.0 - glatt(-0.02, 0.02, yk)
# Two razor-sharp, clearly separated diagonal RED warpaint stripes (ZERO blush blotch!)
band1 = vorn * np.exp(-(((zk - 1.668 + (np.abs(xk) - 0.024) * 0.34) / 0.0020) ** 2)) * glatt(0.020, 0.023, np.abs(xk)) * (1.0 - glatt(0.066, 0.069, np.abs(xk)))
band2 = vorn * np.exp(-(((zk - 1.649 + (np.abs(xk) - 0.024) * 0.34) / 0.0018) ** 2)) * glatt(0.026, 0.029, np.abs(xk)) * (1.0 - glatt(0.062, 0.065, np.abs(xk)))
warpaint = np.clip(np.maximum(band1, band2) * 1.45, 0.0, 1.0)
a0, a1 = np.array([0.044, 1.735]), np.array([0.025, 1.635])
seg = a1 - a0; Q = Vk[:, [0, 2]]; tt = np.clip(((Q - a0) @ seg) / (seg @ seg), 0.0, 1.0)
scar = vorn * np.exp(-(np.linalg.norm(Q - (a0 + tt[:, None] * seg), axis=1) / 0.0024) ** 2)

# Authentic Goblin/Hobgoblin earthy olive-grey skin (matched to goblin_gestalt.py, lifted for hoehle:halle legibility!)
a_sk = load_img(finde('T_Superhero_Male_Dark.png'), TEX)
lum_sk = a_sk.mean(2); med_sk = float(np.median(lum_sk[lum_sk > 0.15]))
b_sk = srgb(0x8C945D)[None, None, :] * np.clip(lum_sk / med_sk, 0.46, 1.42)[..., None]
# Deeper earthy warmth in shadows, cooler olive-grey in highlights (goblin_gestalt.py:381)
b_sk[..., 2] *= np.clip(0.92 + 0.18 * (lum_sk / med_sk - 1.0), 0.78, 1.10)
# Subtle organic dirt/grime ("schmutz" — smooth low/mid-freq, NO camo spots!)
n_g = 0.55 * fbm_noise(TEX, TEX, (12, 24, 48)) + 0.45 * fbm_noise(TEX, TEX, (6, 12))
grime_f = np.clip((n_g - 0.38) / 0.45, 0.0, 1.0) ** 1.45
b_sk *= (1.0 - 0.18 * grime_f[..., None]) * (1.0 - 0.12 * grime_f[..., None] * (1.0 - np.array([0.60, 0.55, 0.42]))[None, None, :])
# Facial structural shadows (lifted so eyes, brow, cheeks & jaw stay legible in hoehle:halle!)
sock_g = vorn * np.exp(-(((np.abs(xk) - 0.032) / 0.022) ** 2 + ((zk - 1.682) / 0.017) ** 2))
b_sk = paint_mask_uv(b_sk, KOPF, sock_g, [0.22, 0.24, 0.16], 0.56, 2.0)
cheek_hollow = vorn * np.exp(-(((np.abs(xk) - 0.048) / 0.022) ** 2 + ((zk - 1.636) / 0.020) ** 2))
b_sk = paint_mask_uv(b_sk, KOPF, cheek_hollow, [0.26, 0.27, 0.19], 0.36, 2.6)
chin_grime = glatt(1.622, 1.565, zk) * 0.72 + (1.0 - vorn) * 0.28
b_sk = paint_mask_uv(b_sk, KOPF, np.clip(chin_grime, 0.0, 1.0), [0.24, 0.25, 0.17], 0.38, 2.8)
# Natural pale-olive healed scar (zero neon pink!)
b_sk = paint_mask_uv(b_sk, KOPF, scar, [0.28, 0.25, 0.19], 0.52, 0.7)
# Crisp deep crimson-ochre RED warpaint stripes
wp_col = np.array([0.66, 0.12, 0.09], dtype=np.float32)
b_sk = paint_mask_uv(b_sk, KOPF, warpaint, wp_col, 0.92, 0.15)
kopf_png = save_img(b_sk, 'grak_kopf.png')

ea = load_img(finde('T_Eye_Brown.png'), 512)
_, es, _ = hsv_np(ea)
iris = np.clip((es - 0.15) / 0.15, 0.0, 1.0)[..., None]
eb = ea * (1.0 - iris) * np.array([0.74, 0.68, 0.52]) + srgb(0xE8A82C)[None, None, :] * (ea.mean(2, keepdims=True) / 0.35) * iris
augen_png = save_img(eb, 'grak_augen.png')
hair_png = save_img(load_img(finde('T_Hair_1_BaseColor.png'), 512) * np.array([0.44, 0.35, 0.29])[None, None, :], 'T_Hair_1_Grak.png')

mat_knight = make_tex_mat('Grak_Knight', knight_png)
mat_noble = make_tex_mat('Grak_Noble', noble_png)
mat_kopf = make_tex_mat('Grak_Kopf', kopf_png)
mat_aug = make_tex_mat('Grak_Augen', augen_png)
mat_hair = make_tex_mat('Grak_Hair', hair_png)
mat_cape = make_tex_mat('Grak_Cape', cape_png)

for nm, o in T.items():
    o.data.materials.clear()
    o.data.materials.append(mat_noble if 'Noble' in nm else mat_knight)
    ensure_white_vcol(o)
KOPF.data.materials.clear(); KOPF.data.materials.append(mat_kopf); ensure_white_vcol(KOPF)
AUGEN.data.materials.clear(); AUGEN.data.materials.append(mat_aug); ensure_white_vcol(AUGEN)
for ho in HAARE:
    ho.data.materials.clear(); ho.data.materials.append(mat_hair); ensure_white_vcol(ho)

# Umhang mit Abstand über Gürtel (kein Clipping, kein Icon-Blatt)
nu, nv = 18, 12
verts, faces, uvs, gew = [], [], [], []
for j in range(nv):
    tv = j / (nv - 1)
    zz = 1.48 - tv * (1.48 - 0.34)
    breit = 0.22 + 0.17 * tv
    for i in range(nu):
        tu = i / (nu - 1) * 2.0 - 1.0
        xx = tu * breit
        yy = 0.145 + 0.11 * tv + 0.03 * (1.0 - tv) * (1.0 - tu * tu)
        yy += (0.008 + 0.020 * tv) * math.cos(tu * math.pi * 3.0)
        yy += 0.035 * math.exp(-((zz - 1.08) / 0.15) ** 2)
        verts.append(Vector((xx, yy, zz)))
        uvs.append((i / (nu - 1), 1.0 - tv))
        wo = 1.0 - glatt(0.92, 1.32, zz)
        gew.append({'spine_03': 1.0 - wo, 'spine_01': wo * 0.65, 'pelvis': wo * 0.35})
for j in range(nv - 1):
    for i in range(nu - 1):
        faces.append((j * nu + i, j * nu + i + 1, (j + 1) * nu + i + 1, (j + 1) * nu + i))
me_u = bpy.data.meshes.new('Grak_Umhang')
me_u.from_pydata([tuple(v) for v in verts], [], faces); me_u.update()
uvl = me_u.uv_layers.new()
for p in me_u.polygons:
    p.use_smooth = True
    for li in p.loop_indices:
        uvl.data[li].uv = uvs[me_u.loops[li].vertex_index]
um = bpy.data.objects.new('Grak_Umhang', me_u); bpy.context.scene.collection.objects.link(um)
me_u.materials.append(mat_cape)
for kn in ('spine_03', 'spine_01', 'pelvis'):
    gruppe(um, kn)
for idx, ws in enumerate(gew):
    for kn, wt in ws.items():
        if wt > 0:
            gruppe(um, kn).add([idx], wt, 'REPLACE')
mo = um.modifiers.new('dicke', 'SOLIDIFY'); mo.thickness = 0.008
an_ruestung(um, ARM); ensure_white_vcol(um)

for m in bpy.data.materials:
    if not m.node_tree:
        continue
    for n_ in list(m.node_tree.nodes):
        if n_.type == 'TEX_IMAGE' and n_.image and any(k in n_.image.name for k in ('Normal', 'Rough', 'ORM')):
            m.node_tree.nodes.remove(n_)

# ---------------------------------------------------------------- (4) Größe: 200 cm (Scheitel ohne Irokese/Waffe)
def scheitel():
    return float(welt(KOPF)[:, 2].max())


s_ = HOEHE / scheitel()
ARM.scale = (s_, s_, s_)
bpy.context.view_layer.update()
bpy.ops.object.select_all(action='DESELECT')
for o in bpy.data.objects:
    o.select_set(True)
bpy.context.view_layer.objects.active = ARM
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)

# ---------------------------------------------------------------- (5) Großaxt (Omie sm_greataxe.obj, Rückfall WAFFEN/greataxe-grak.glb)
omie_axe = finde_opt('sm_greataxe.obj')
if omie_axe:
    axt_teile = importiere(omie_axe)
    axt = next(o for o in axt_teile if o.type == 'MESH')
    for o in axt_teile:
        if o is not axt:
            bpy.data.objects.remove(o)
    bpy.context.view_layer.objects.active = axt
    bpy.ops.object.select_all(action='DESELECT'); axt.select_set(True)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    Va = welt(axt)
    ext = np.ptp(Va, axis=0)
    longest = int(np.argmax(ext))
    if longest == 1:
        Va = Va[:, [0, 2, 1]] * np.array([1, -1, 1])
    elif longest == 0:
        Va = Va[:, [2, 1, 0]] * np.array([-1, 1, 1])
    h_cur = float(Va[:, 2].max() - Va[:, 2].min())
    top_m = Va[:, 2] > (Va[:, 2].min() + 0.72 * h_cur)
    top_ext = np.ptp(Va[top_m], axis=0)
    if top_ext[1] > top_ext[0]:
        # Align cutting-edge span to local +X (Griff-Konvention: +Z shaft, +X blade edge)
        Va = Va[:, [1, 0, 2]] * np.array([1.0, -1.0, 1.0])
        top_ext = np.ptp(Va[top_m], axis=0)
    print('AXT_ACHSE blade_ext_x=%.4f blade_ext_y=%.4f h=%.4f' % (top_ext[0], top_ext[1], h_cur))
    sc_a = AXT_LAENGE / max(h_cur, 1e-4)
    Va = (Va - np.array([Va[:, 0].mean(), Va[:, 1].mean(), Va[:, 2].min()])) * sc_a
    Va[:, 2] -= AXT_GRIFF
    setze(axt, Va)
    axe_tex_pfad = finde_opt('sm_greataxe_Mat_GreatAxe_BaseColor.tga')
    if axe_tex_pfad:
        axe_png = save_img(np.clip(load_img(axe_tex_pfad, 1024) * 0.64 + 0.02, 0.0, 1.0), 'omie_greataxe.png')
        axt.data.materials.clear(); axt.data.materials.append(make_tex_mat('Grak_Axe_Omie', axe_png))
    ensure_white_vcol(axt)
else:
    axt_teile = importiere(os.path.join(WAFFEN, 'greataxe-grak.glb'))
    QUELLEN.pop()
    axt = next(o for o in axt_teile if o.type == 'MESH')
    for o in axt_teile:
        if o is not axt and o.type == 'MESH':
            bpy.data.objects.remove(o)
    ensure_white_vcol(axt)
axt.name = 'Waffe'

# ---------------------------------------------------------------- (6) Bewegungen aus der UAL (aufrecht, wie bisher)
ual_pfad = finde_opt('UAL1_Standard.glb') or os.environ.get('UAL') or finde('UAL1.glb')
ual = importiere(ual_pfad)
UA = next(o for o in ual if o.type == 'ARMATURE')
pro_pfad = os.environ.get('UAL')
if pro_pfad and os.path.normcase(os.path.abspath(pro_pfad)) != os.path.normcase(os.path.abspath(ual_pfad)):
    for o in importiere(pro_pfad):
        bpy.data.objects.remove(o)
quelle = bpy.data.actions['Idle_Loop']
UA.animation_data.action = quelle
f0, f1 = [int(round(v)) for v in quelle.frame_range]
reihen = [b.name for b in ARM.data.bones]
eltern = {b.name: (b.parent.name if b.parent else None) for b in ARM.data.bones}
r_uns = {b.name: b.matrix_local.to_quaternion() for b in ARM.data.bones}
r_ual = {b.name: b.matrix_local.to_quaternion() for b in UA.data.bones}
becken_ual = UA.data.bones['pelvis'].head_local.copy()
mass = ARM.data.bones['pelvis'].head_local.z / becken_ual.z
ARM.animation_data_create()
for pb in ARM.pose.bones:
    pb.rotation_mode = 'QUATERNION'
sc = bpy.context.scene


def binde(o, a):
    o.animation_data.action = a
    if len(getattr(a, 'slots', [])):
        o.animation_data.action_slot = a.slots[0]


def uebertrage(q_name, z_name):
    q = bpy.data.actions[q_name]; binde(UA, q)
    a0, a1 = [int(round(v)) for v in q.frame_range]
    a1 = min(a1, a0 + KURZ.get(z_name, a1))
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
            pb.rotation_quaternion = r_uns[b].inverted() @ (dp.inverted() @ D[b]) @ r_uns[b]
            pb.keyframe_insert('rotation_quaternion', frame=f - a0)
            if b == 'pelvis':
                d_ = UA.pose.bones['pelvis'].matrix.translation - becken_ual
                pb.location = r_uns[b].inverted() @ (d_ * mass)
                pb.keyframe_insert('location', frame=f - a0)
    return z, a1 - a0


UAL_ZU = (('Walk_Loop', 'Gehen'), ('Hit_Chest', 'Treffer'), (os.environ.get('TOD_QUELLE', 'Death01'), 'Tod'))
PRO_ZU = (('Jog_Fwd_Loop', 'Rennen'), ('Jog_Bwd_Loop', 'Zurück'), ('Jog_Right_Loop', 'Ausweichen'), ('Jog_Left_Loop', 'Ausweichen links'))
KURZ = {'Ausweichen': 9, 'Ausweichen links': 9}
if pro_pfad:
    UAL_ZU += PRO_ZU
BEWEGT = {z_: uebertrage(q_, z_) for q_, z_ in UAL_ZU}
WEG = {}
RM = os.environ.get('UAL_RM') or (os.path.join(os.path.dirname(pro_pfad), 'UAL1_RM.glb') if pro_pfad else '')
if RM and os.path.exists(RM):
    alt_ = set(bpy.data.actions)
    rm_ = importiere(RM)
    RA = next(o for o in rm_ if o.type == 'ARMATURE')
    neu_ = {a_.name.split('.')[0]: a_ for a_ in bpy.data.actions if a_ not in alt_}
    for q_, z_ in UAL_ZU:
        if z_ not in ('Gehen',) + tuple(p_[1] for p_ in PRO_ZU) or q_ not in neu_:
            continue
        binde(RA, neu_[q_])
        a0, a1 = [int(round(v)) for v in neu_[q_].frame_range]
        a1 = min(a1, a0 + KURZ.get(z_, a1))
        sc.frame_set(a0); w0 = (RA.matrix_world @ RA.pose.bones['root'].matrix).translation.copy()
        WEG[z_] = []
        for f in range(a0, a1 + 1):
            sc.frame_set(f); w_ = (RA.matrix_world @ RA.pose.bones['root'].matrix).translation - w0
            WEG[z_].append([round(w_.x * mass, 4), round(-w_.y * mass, 4)])
        print('WEG %s aus %s: %d Bilder, Ende %.2f m seitlich, %.2f m vor' % (z_, q_, len(WEG[z_]), WEG[z_][-1][0], WEG[z_][-1][1]))
    for o in rm_:
        bpy.data.objects.remove(o)
    for a_ in neu_.values():
        bpy.data.actions.remove(a_)
akt, n_akt = uebertrage('Idle_Loop', 'Stehen')
for o in ual:
    bpy.data.objects.remove(o)
for a_ in list(bpy.data.actions):
    if a_ is not akt and a_.name not in BEWEGT:
        bpy.data.actions.remove(a_)
sc.frame_set(0); bpy.context.view_layer.update()

# ---------------------------------------------------------------- (7) Zweihand-Großaxt (GRAK_HALT, axt-Knochen, Hieb, Tod)
GRAK_HALT = ((-0.17, -0.35, 0.42), (-0.36, -0.10, 0.93), (-1.0, 0.4, -0.6), (1.0, 0.2, -0.8))
AXT_LINKS, GRIFF, HANDFL = 0.40, 0.085, 0.03
PB = ARM.pose.bones
WARN = []


def richte(b, ziel):
    pb = PB[b]; m = pb.matrix.copy(); h = m.translation.copy()
    q = m.col[1].xyz.normalized().rotation_difference((ziel - h).normalized())
    pb.matrix = Matrix.Translation(h) @ q.to_matrix().to_4x4() @ m.to_3x3().to_4x4()
    bpy.context.view_layer.update()


def zwei(s_, T_, pol):
    S = PB['upperarm_' + s_].matrix.translation.copy(); a, b_ = PB['upperarm_' + s_].length, PB['lowerarm_' + s_].length
    if (T_ - S).length > (a + b_) * 0.995:
        WARN.append('%s %.3f' % (s_, (T_ - S).length - a - b_))
    d = min((T_ - S).length, (a + b_) * 0.995); u = (T_ - S).normalized()
    x_ = (a * a - b_ * b_ + d * d) / (2 * d); hh = math.sqrt(max(a * a - x_ * x_, 0.0))
    p = Vector(pol); v = (p - u * p.dot(u)).normalized()
    richte('upperarm_' + s_, S + u * x_ + v * hh); richte('lowerarm_' + s_, S + u * d)
    pb = PB['hand_' + s_]; pb.matrix = Matrix.Translation(pb.matrix.translation) @ PB['lowerarm_' + s_].matrix.to_3x3().to_4x4()
    bpy.context.view_layer.update()


def griff(s_):
    pb = PB['hand_' + s_]; innen = Vector((1 if s_ == 'r' else -1, 0, 0))
    return pb.matrix.translation + pb.matrix.col[1].xyz.normalized() * GRIFF + innen * HANDFL


ITER = int(os.environ.get('ITER', '5'))


def zweihand(R, r, pol_r, pol_l, KH=None):
    r = Vector(r).normalized()
    for _ in range(ITER):
        zwei('r', R - (griff('r') - PB['hand_r'].matrix.translation), pol_r)
    if KH is not None:
        pb = PB['lowerarm_r']; A_ = pb.matrix.col[1].xyz.normalized(); h = pb.matrix.translation.copy()
        N = (PB['hand_r'].matrix.to_3x3() @ KH).normalized(); pn, pt = N - A_ * N.dot(A_), r - A_ * r.dot(A_)
        if pn.length > 1e-4 and pt.length > 1e-4:
            w = pn.angle(pt) * (1 if A_.dot(pn.cross(pt)) >= 0 else -1)
            pb.matrix = Matrix.Translation(h) @ Matrix.Rotation(w, 4, A_) @ Matrix.Translation(-h) @ pb.matrix
            bpy.context.view_layer.update()
        Rm = PB['hand_r'].matrix.to_3x3(); q = (Rm @ KH).normalized().rotation_difference(r)
        PB['hand_r'].matrix = Matrix.Translation(PB['hand_r'].matrix.translation) @ (q.to_matrix() @ Rm).to_4x4()
        bpy.context.view_layer.update()
    L = griff('r') - r * AXT_LINKS
    for _ in range(ITER):
        zwei('l', L - (griff('l') - PB['hand_l'].matrix.translation), pol_l)
    return (griff('l') - L).length


FINGER = [pb.name for pb in PB if pb.name.split('_')[0] in ('thumb', 'index', 'middle', 'ring', 'pinky')]
for side in ('r', 'l'):
    for f_name in ('index', 'middle', 'ring', 'pinky'):
        for seg, deg in (('01', 62), ('02', 78), ('03', 50)):
            bn = f'{f_name}_{seg}_{side}'
            if bn in PB:
                PB[bn].rotation_quaternion = Quaternion((1, 0, 0), math.radians(deg))
    for seg, deg in (('01', 30), ('02', 45)):
        bn = f'thumb_{seg}_{side}'
        if bn in PB:
            PB[bn].rotation_quaternion = Quaternion((0, 0, 1 if side == 'r' else -1), math.radians(deg))
bpy.context.view_layer.update()
FAUST = {b: PB[b].rotation_quaternion.copy() for b in FINGER}


def faeuste(f):
    for b in FINGER:
        PB[b].rotation_quaternion = FAUST[b]; PB[b].keyframe_insert('rotation_quaternion', frame=f)


ARME = [b + s for b in ('upperarm_', 'lowerarm_', 'hand_') for s in 'lr']
R_, r_, pr_, pl_ = GRAK_HALT
fehl = 0.0
for f in range(0, f1 - f0 + 1):
    sc.frame_set(f); bpy.context.view_layer.update()
    fehl = max(fehl, zweihand(PB['pelvis'].matrix.translation + Vector(R_), r_, pr_, pl_))
    for b in ARME:
        PB[b].keyframe_insert('rotation_quaternion', frame=f)
    faeuste(f)
print('ZWEIHAND linke Faust höchstens %.3f m neben dem Stiel, nicht erreicht: %s' % (fehl, ', '.join(sorted(set(WARN))) or 'keine'))
sc.frame_set(0); bpy.context.view_layer.update()
r_n = Vector(r_).normalized()
e0 = Vector((0, -1, 0)); e0 = (e0 - r_n * e0.dot(r_n)).normalized()
e = (Matrix.Rotation(math.radians(AXT_BLATT_GRAD), 3, r_n) @ e0).normalized()
M_axt = Matrix.Translation(ARM.matrix_world @ griff('r')) @ Matrix((e, r_n.cross(e).normalized(), r_n)).transposed().to_4x4()
axt.parent = ARM; axt.parent_type = 'BONE'; axt.parent_bone = 'hand_r'
bpy.context.view_layer.update()
axt.matrix_world = M_axt

TOD_LOS, TOD_WEICH = float(os.environ.get('TOD_LOS', '0.03')), 0.25
TOD_LOS_R = float(os.environ.get('TOD_LOS_R', '0.03'))
TOD_FALL = float(os.environ.get('TOD_FALL', '0.4'))
FPS = sc.render.fps / sc.render.fps_base
GRAK_HIEB = [
    (0.0, None),
    (0.15, -4, 0, (-0.14, -0.30, 0.82), (-0.12, -0.05, 0.99), (-1.0, 0.2, -0.2), (1.0, 0.2, -0.4)),
    (0.22, -7, -3, (-0.22, -0.16, 0.98), (-0.10, 0.40, 0.91), (-1.0, 0.1, 0.1), (1.0, 0.1, 0.0)),
    (0.30, -10, -6, (-0.20, 0.02, 1.00), (0.0, 0.75, 0.66), (-1.0, 0.1, 0.3), (1.0, 0.1, 0.3)),
    (0.38, -12, -8, (-0.20, 0.04, 1.02), (0.0, 0.80, 0.60), (-1.0, 0.1, 0.3), (1.0, 0.1, 0.3)),
    (0.44, -2, 8, (-0.14, -0.36, 0.98), (-0.05, -0.05, 1.0), (-1.0, 0.1, 0.0), (1.0, 0.1, 0.0)),
    (0.50, 0, 10, (-0.07, -0.46, 0.90), (0.0, -0.25, 0.97), (-1.0, 0.0, 0.0), (1.0, 0.0, 0.0)),
    (0.54, 3, 16, (-0.05, -0.64, 0.14), (0.0, -0.92, 0.39), (-1.0, 0.0, -0.2), (1.0, 0.0, -0.2)),
    (0.57, 4, 22, (-0.05, -0.78, -0.02), (0.0, -1.0, 0.0), (-1.0, 0.0, -0.3), (1.0, 0.0, -0.3)),
    (0.61, 10, 17, (0.02, -0.70, 0.02), (0.30, -0.92, -0.25), (-1.0, 0.0, -0.35), (1.0, 0.0, -0.35)),
    (0.65, 15, 13, (0.08, -0.60, 0.06), (0.52, -0.75, -0.40), (-1.0, 0.0, -0.4), (1.0, 0.0, -0.4)),
    (0.69, 15, 12, (0.08, -0.59, 0.06), (0.50, -0.80, -0.33), (-1.0, 0.0, -0.4), (1.0, 0.0, -0.4)),
    (0.73, 10, 13, (0.02, -0.59, 0.34), (0.32, -0.94, 0.05), (-1.0, 0.05, -0.4), (1.0, 0.05, -0.45)),
    (0.77, 6, 14, (-0.04, -0.58, 0.36), (0.06, -0.85, 0.52), (-1.0, 0.08, -0.4), (1.0, 0.08, -0.5)),
    (0.81, 3, 10, (-0.12, -0.50, 0.50), (-0.2, -0.45, 0.87), (-1.0, 0.3, -0.5), (1.0, 0.2, -0.7)),
    (0.90, None),
]
GRAK_WEG = {0.0: 'weich', 0.15: 'linear', 0.22: 'linear', 0.30: 'linear', 0.38: 'an', 0.44: 'linear', 0.50: 'linear',
            0.54: 'linear', 0.57: 'linear', 0.61: 'linear', 0.65: 'weich', 0.69: 'linear', 0.73: 'linear', 0.77: 'linear', 0.81: 'weich'}


def drehe(b, achse, grad):
    pb = PB[b]; h = pb.matrix.translation.copy()
    pb.matrix = Matrix.Translation(h) @ Matrix.Rotation(math.radians(grad), 4, achse) @ Matrix.Translation(-h) @ pb.matrix
    bpy.context.view_layer.update()


def key_alle(f):
    for pb in PB:
        pb.keyframe_insert('rotation_quaternion', frame=f); pb.keyframe_insert('location', frame=f)


MESS = {}


def miss(nm, f):
    G = griff('r'); r = (PB['hand_r'].matrix.to_3x3() @ KH).normalized()
    m = MESS.setdefault(nm, {'faust': 0.0, 'axt_z': 9.0})
    m['axt_z'] = min(m['axt_z'], (ARM.matrix_world @ (G + r * AXT_KOPF)).z)
    return G, r


sc.frame_set(0); bpy.context.view_layer.update()
KH = PB['hand_r'].matrix.to_3x3().inverted() @ r_n
B0 = PB['spine_03'].matrix.copy(); B0i = B0.to_3x3().inverted()
R0 = PB['pelvis'].matrix.translation + Vector(R_)
L0 = {pb.name: (pb.rotation_quaternion.copy(), pb.location.copy()) for pb in PB}
HANDK = ('hand_', 'thumb_', 'index_', 'middle_', 'ring_', 'pinky_')
NETZE = [o for o in bpy.data.objects if o.type == 'MESH' and o is not axt]


def knoten(o):
    gn = {g.index: g.name for g in o.vertex_groups}
    return [gn.get(max(o.data.vertices[p.vertices[0]].groups, key=lambda e: e.weight).group, '')
            if len(o.data.vertices[p.vertices[0]].groups) else '' for p in o.data.polygons]


KN = {o.name: knoten(o) for o in NETZE}


def baum_(o, dg):
    e = o.evaluated_get(dg); me = e.to_mesh(); bm = bmesh.new(); bm.from_mesh(me); bm.transform(o.matrix_world)
    t = BVHTree.FromBMesh(bm); bm.free(); e.to_mesh_clear(); return t


def treffer_():
    dg = bpy.context.evaluated_depsgraph_get(); ta = baum_(axt, dg); n_ = 0
    for o in NETZE:
        kn = KN[o.name]
        n_ += sum(1 for _, j in ta.overlap(baum_(o, dg)) if not (j < len(kn) and kn[j].startswith(HANDK)))
    e = axt.evaluated_get(dg); me = e.to_mesh()
    n_ += sum(1 for v in me.vertices if (axt.matrix_world @ v.co).z < 0.0); e.to_mesh_clear()
    return n_


AW = ARM.matrix_world.copy()
H = (AW @ PB['hand_r'].matrix).inverted() @ axt.matrix_world
M_axt0 = axt.matrix_world.copy()
bpy.context.view_layer.objects.active = ARM; bpy.ops.object.mode_set(mode='EDIT')
eb = ARM.data.edit_bones.new('axt'); eb.head = (0, 0, 0); eb.tail = (0, 0.1, 0); eb.parent = ARM.data.edit_bones['hand_r']
bpy.ops.object.mode_set(mode='POSE'); bpy.ops.object.mode_set(mode='OBJECT')
PB = ARM.pose.bones; PB['axt'].rotation_mode = 'QUATERNION'
axt.parent = ARM; axt.parent_type = 'BONE'; axt.parent_bone = 'axt'
bpy.context.view_layer.update(); axt.matrix_world = M_axt0; bpy.context.view_layer.update()
K_axt = (AW @ PB['axt'].matrix).inverted() @ axt.matrix_world


def axt_nach(M, f):
    pb = PB['axt']; pb.matrix = AW.inverted() @ M @ K_axt.inverted(); bpy.context.view_layer.update()
    pb.scale = (1, 1, 1)
    pb.keyframe_insert('rotation_quaternion', frame=f); pb.keyframe_insert('location', frame=f)


def axt_hand(f):
    axt_nach(AW @ PB['hand_r'].matrix @ H, f)


ARM.animation_data.action = akt
for f in range(0, f1 - f0 + 1):
    sc.frame_set(f); bpy.context.view_layer.update(); axt_hand(f)


def tiefst():
    dg = bpy.context.evaluated_depsgraph_get(); z_ = 9.0
    for o in NETZE:
        e = o.evaluated_get(dg); me = e.to_mesh()
        if len(me.vertices):
            v_ = np.empty(len(me.vertices) * 3); me.vertices.foreach_get('co', v_)
            z_ = min(z_, float((np.array(o.matrix_world) @ np.c_[v_.reshape(-1, 3), np.ones(len(me.vertices))].T)[2].min()))
        e.to_mesh_clear()
    return z_


def axt_tief():
    dg = bpy.context.evaluated_depsgraph_get(); e = axt.evaluated_get(dg); me = e.to_mesh()
    z_ = min((axt.matrix_world @ v.co).z for v in me.vertices); e.to_mesh_clear(); return z_


TRAGE = {'Rennen': ((0, 0, 0), (-0.6, -0.2, 0.77)), 'Zurück': ((0, 0, 0), (-0.6, -0.2, 0.77)),
         'Ausweichen': ((0, 0, 0), (-0.6, -0.2, 0.77)), 'Ausweichen links': ((0, 0, 0), (-0.6, -0.2, 0.77))}

for nm, (z, n) in BEWEGT.items():
    ARM.animation_data.action = z
    dR, rT = TRAGE.get(nm, ((0, 0, 0), r_))
    los, los_r = (TOD_LOS * n, TOD_LOS_R * n) if nm == 'Tod' else (n + 1, n + 1)
    for f in range(0, n + 1):
        sc.frame_set(f); bpy.context.view_layer.update()
        if nm == 'Tod':
            z_ = tiefst()
            if z_ < 0.0:
                pb = PB['pelvis']; pb.matrix = Matrix.Translation((0, 0, -z_)) @ pb.matrix; bpy.context.view_layer.update()
                pb.keyframe_insert('location', frame=f)
        quelle_q = {b: PB[b].rotation_quaternion.copy() for b in ARME + FINGER}
        B = PB['spine_03'].matrix.copy(); D = B.to_3x3() @ B0i
        ab = zweihand(B.translation + D @ (R0 + Vector(dR) - B0.translation), D @ Vector(rT), D @ Vector(pr_), D @ Vector(pl_), KH=KH)
        faeuste(f)
        for los_, seite in ((los, '_l'), (los_r, '_r')):
            w = 0.0 if f <= los_ else min(1.0, (f - los_) / (TOD_WEICH * FPS)); w = w * w * (3 - 2 * w)
            if w > 0.0:
                for b in ARME + FINGER:
                    if b.endswith(seite):
                        PB[b].rotation_quaternion = PB[b].rotation_quaternion.slerp(quelle_q[b], w)
                bpy.context.view_layer.update()
        for b in ARME + FINGER:
            PB[b].keyframe_insert('rotation_quaternion', frame=f)
        if f <= los_r:
            axt_hand(f); miss(nm, f)
        if f <= los:
            MESS[nm]['faust'] = max(MESS[nm]['faust'], ab)
    if nm == 'Tod':
        fl = int(math.floor(los_r)); sc.frame_set(fl); bpy.context.view_layer.update()
        M0 = axt.matrix_world.copy()
        nf = max(1, int(round(TOD_FALL * FPS)))
        sc.frame_set(n); bpy.context.view_layer.update()
        becken = AW @ PB['pelvis'].matrix.translation; kopf = AW @ PB['Head'].matrix.translation
        lang = Vector((kopf.x - becken.x, kopf.y - becken.y, 0.0)).normalized()
        quer = Vector((0, 0, 1)).cross(lang).normalized()
        if quer.dot(Vector((M0.translation.x - becken.x, M0.translation.y - becken.y, 0.0))) < 0:
            quer = -quer
        mitte = Vector((becken.x, becken.y, 0.0)) + lang * 0.3
        proben = list(range(fl + nf, n + 1, 3)) + [n]
        best = None
        for seite in (1, -1):
            for ab_ in (0.55, 0.8, 1.05):
                for winkel in (0, 35, -35):
                    zs = Quaternion((0, 0, 1), math.radians(winkel)) @ lang
                    R1 = Matrix((Vector((0, 0, 1)).cross(zs).normalized(), Vector((0, 0, 1)), zs)).transposed()
                    M1 = Matrix.Translation(mitte + quer * seite * ab_) @ R1.to_4x4()
                    axt_nach(M1, n); M1 = Matrix.Translation((0, 0, 0.004 - axt_tief())) @ M1
                    t_ = 0
                    for f in proben:
                        sc.frame_set(f); bpy.context.view_layer.update(); axt_nach(M1, f); t_ += treffer_()
                    for i in range(1, nf):
                        if fl + i > n: break
                        fall = (i / nf) ** 2
                        M = Matrix.Translation(M0.translation.lerp(M1.translation, fall)) @ M0.to_quaternion().slerp(M1.to_quaternion(), fall).to_matrix().to_4x4()
                        sc.frame_set(fl + i); bpy.context.view_layer.update(); axt_nach(M, fl + i); t_ += treffer_()
                    wert = (t_, seite != 1, ab_)
                    if best is None or wert < best[0]:
                        best = (wert, M1)
        M1 = best[1]
        for i in range(0, nf + 1):
            if fl + i > n: break
            fall = (i / nf) ** 2
            M = Matrix.Translation(M0.translation.lerp(M1.translation, fall)) @ M0.to_quaternion().slerp(M1.to_quaternion(), fall).to_matrix().to_4x4()
            sc.frame_set(fl + i); bpy.context.view_layer.update(); axt_nach(M, fl + i)
            if axt_tief() < 0.004:
                axt_nach(Matrix.Translation((0, 0, 0.004 - axt_tief())) @ M, fl + i)
        for f in range(fl + nf + 1, n + 1):
            sc.frame_set(f); bpy.context.view_layer.update(); axt_nach(M1, f)
        print('TOD Axt fällt ab Bild %d in %d Bildern, liegt %.2f m vom Becken, Treffer liegend %d' % (fl, nf, (M1.translation - becken).length, best[0][0]))

# Stehen@0 left-hand transform in axe frame (rigid grip across Hieb / ausholen_1000 without wrist sliding)
ARM.animation_data.action = akt
sc.frame_set(0); bpy.context.view_layer.update()
M_axt_s0 = AW @ PB['hand_r'].matrix @ H
HL0_IN_AXT = M_axt_s0.inverted() @ (AW @ PB['hand_l'].matrix)

hieb = bpy.data.actions.new('Hieb'); hieb.use_fake_user = True; ARM.animation_data.action = hieb
ST = (0, 0) + GRAK_HALT
HK = [(k[0], ST if k[1] is None else k[1:]) for k in GRAK_HIEB]
weg_ = {'weich': lambda s: s * s * (3 - 2 * s), 'linear': lambda s: s, 'an': lambda s: s ** 1.3}
nh = int(round(HK[-1][0] * FPS))
prev_e_des = None
for i in range(nh + 1):
    t = min(i / FPS, HK[-1][0])
    j = max(j for j in range(len(HK) - 1) if HK[j][0] <= t) if t < HK[-1][0] else len(HK) - 2
    (k0, A0), (k1, A1) = HK[j], HK[j + 1]
    s = weg_[GRAK_WEG[k0]](min(1.0, (t - k0) / (k1 - k0)))
    m = [a0 + (a1 - a0) * s for a0, a1 in zip(A0[:2], A1[:2])] + [Vector(a0).lerp(Vector(a1), s) for a0, a1 in zip(A0[2:], A1[2:])]
    if Vector(A0[3]).normalized().dot(Vector(A1[3]).normalized()) > -0.99:
        m[3] = Vector(A0[3]).normalized().slerp(Vector(A1[3]).normalized(), s)
    for b, (q, l) in L0.items():
        PB[b].rotation_quaternion = q; PB[b].location = l
    bpy.context.view_layer.update()
    dreh, vor, R, r, pol_r, pol_l = m
    drehe('spine_01', 'Z', dreh); drehe('spine_01', 'X', vor)
    drehe('neck_01', 'X', -vor); drehe('neck_01', 'Z', -dreh * 0.7)
    ab = zweihand(PB['pelvis'].matrix.translation + Vector(R), r, pol_r, pol_l, KH=KH)
    # Keep blade edge strictly inside world sagittal YZ plane (zero roll/twist flip around shaft, even on diagonal follow-through!)
    N_plane = Vector((1.0, 0.0, 0.0))
    M_bl = (PB['hand_r'].matrix @ H).to_3x3()
    r_arm = M_bl.col[2].xyz.normalized()
    e_cur = M_bl.col[0].xyz
    e_cur = (e_cur - r_arm * e_cur.dot(r_arm))
    e_des = N_plane.cross(r_arm)
    if e_cur.length > 1e-4 and e_des.length > 1e-4:
        e_cur.normalize(); e_des.normalize()
        if prev_e_des is not None and e_des.dot(prev_e_des) < 0.0:
            e_des = -e_des
        prev_e_des = e_des.copy()
        ang_tw = math.atan2(r_arm.dot(e_cur.cross(e_des)), max(-1.0, min(1.0, e_cur.dot(e_des))))
        g_arm = griff('r')
        PB['hand_r'].matrix = Matrix.Translation(g_arm) @ Matrix.Rotation(ang_tw, 4, r_arm) @ Matrix.Translation(-g_arm) @ PB['hand_r'].matrix
        bpy.context.view_layer.update()
        if i % 3 == 0 or abs(math.degrees(ang_tw)) > 25.0:
            print('HIEB_TWIST f=%2d t=%.3f tw=%.1fdeg' % (i, t, math.degrees(ang_tw)))
    # Lock left hand rigidly to exact Stehen@0 grip transform in axe frame (prevents sliding at Hieb@0.30..0.38)
    M_axt_now = AW @ PB['hand_r'].matrix @ H
    M_hl_soll = M_axt_now @ HL0_IN_AXT
    T_hl_arm = AW.inverted() @ M_hl_soll.translation
    zwei('l', T_hl_arm, pol_l)
    PB['hand_l'].matrix = Matrix.Translation(PB['hand_l'].matrix.translation) @ (AW.inverted().to_3x3() @ M_hl_soll.to_3x3()).to_4x4()
    bpy.context.view_layer.update()
    ab = (PB['hand_l'].matrix.translation - T_hl_arm).length
    key_alle(i); faeuste(i); axt_hand(i)
    miss('Hieb', i); MESS['Hieb']['faust'] = max(MESS['Hieb']['faust'], ab)
BEWEGT['Hieb'] = (hieb, nh)

T_AUF = 0.57
sc.frame_set(int(round(T_AUF * FPS))); bpy.context.view_layer.update()
dg_ = bpy.context.evaluated_depsgraph_get(); e_ = axt.evaluated_get(dg_); me_ = e_.to_mesh()
kp = max((axt.matrix_world @ v.co for v in me_.vertices), key=lambda w: math.hypot(w.x, w.y)); e_.to_mesh_clear()
HIEB = [round(math.hypot(kp.x, kp.y), 3), T_AUF, round(-math.degrees(math.atan2(kp.x, -kp.y)), 1), round(kp.z, 2)]
print('HIEB Aufschlag: Schneide %.2f m vor dem Ursprung, %.0f Grad, %.2f m hoch' % (HIEB[0], -HIEB[2], HIEB[3]))
for nm, m in MESS.items():
    print('BEWEGUNG %s %d Bilder: linke Faust höchstens %.3f m neben dem Stiel, Kopf der Axt tiefstens %.2f m über dem Boden'
          % (nm, BEWEGT[nm][1] + 1, m['faust'], m['axt_z']))
ARM.animation_data.action = akt
sc.frame_set(0); bpy.context.view_layer.update()


# ---------------------------------------------------------------- (7b) Mehrknochen-Umhangkette (3x4 Knochen) & Todeslage auf Koerper + Boden
def baue_und_animiere_umhang(kern_obj, body_objs, clearance=0.022, floor_z=0.020, rim_extra=0.095):
    orig_pose = ARM.data.pose_position
    ARM.data.pose_position = 'REST'
    bpy.context.view_layer.update()
    Vk = welt(kern_obj)
    z_top = float(Vk[:, 2].max())
    z_bot = float(Vk[:, 2].min())
    z_0 = z_top - 0.04
    z_4 = z_bot
    s_len = (z_0 - z_4) / 4.0
    z_nodes = [z_0 - s_len * k for k in range(5)]

    hw_nodes = []
    cols = ('m', 'l', 'r')
    u_cols = {'m': 0.0, 'l': 0.68, 'r': -0.68}
    node_pts = {c: [] for c in cols}
    for zn in z_nodes:
        band = np.abs(Vk[:, 2] - zn) <= max(0.14, s_len * 0.6)
        if not band.any():
            idx_n = int(np.argmin(np.abs(Vk[:, 2] - zn)))
            band = np.zeros(len(Vk), dtype=bool); band[idx_n] = True
        xs = Vk[band, 0]; ys = Vk[band, 1]
        hw = max(float(np.abs(xs).max()), 0.14)
        hw_nodes.append(hw)
        ym = float(np.median(ys[np.abs(xs) < hw * 0.28])) if (np.abs(xs) < hw * 0.28).any() else float(np.median(ys))
        for c in cols:
            xc = u_cols[c] * hw
            sel = np.abs(xs - xc) < hw * 0.28
            yc = float(np.median(ys[sel])) if sel.any() else ym
            node_pts[c].append(Vector((xc, yc, zn)))

    Mi = ARM.matrix_world.inverted()
    bpy.context.view_layer.objects.active = ARM
    bpy.ops.object.mode_set(mode='EDIT')
    umhang_bones = []
    for c in cols:
        for seg in range(4):
            bn = 'umhang_%s_%d' % (c, seg + 1)
            eb = ARM.data.edit_bones.new(bn)
            eb.head = Mi @ node_pts[c][seg]
            eb.tail = Mi @ node_pts[c][seg + 1]
            eb.parent = ARM.data.edit_bones['spine_03' if seg == 0 else ('umhang_%s_%d' % (c, seg))]
            eb.use_connect = (seg > 0)
            umhang_bones.append(bn)
    bpy.ops.object.mode_set(mode='OBJECT')
    PB_u = ARM.pose.bones
    rest_dir_w = {}
    for c in cols:
        for seg in range(4):
            bn = 'umhang_%s_%d' % (c, seg + 1)
            PB_u[bn].rotation_mode = 'QUATERNION'
            rest_dir_w[bn] = (node_pts[c][seg + 1] - node_pts[c][seg]).normalized()
    side_rest_xy = (AW @ PB_u['upperarm_l'].matrix.translation) - (AW @ PB_u['upperarm_r'].matrix.translation)
    side_rest_xy.z = 0.0
    side_rest_xy = side_rest_xy.normalized() if side_rest_xy.length > 1e-4 else Vector((1.0, 0.0, 0.0))
    # Ruhe-Orientierungen der Wirbelsaeule fuer exakte v3e-Treue in allen lebenden Animationen
    q_rest_sp = {bn: (AW.to_3x3() @ PB_u[bn].matrix.to_3x3()).to_quaternion() for bn in ('spine_03', 'spine_01', 'pelvis')}

    def _hw_at(zv):
        if zv >= z_nodes[0]:
            return hw_nodes[0]
        if zv <= z_nodes[-1]:
            return hw_nodes[-1]
        for k in range(4):
            if z_nodes[k] >= zv >= z_nodes[k + 1]:
                t = (z_nodes[k] - zv) / max(z_nodes[k] - z_nodes[k + 1], 1e-5)
                return hw_nodes[k] + (hw_nodes[k + 1] - hw_nodes[k]) * t
        return hw_nodes[-1]

    def _cape_w(pr):
        zv, xv = float(pr[2]), float(pr[0])
        tu = max(-1.0, min(1.0, xv / max(_hw_at(zv), 0.05)))
        if tu >= 0.0:
            t_h = float(glatt(0.06, 0.70, tu))
            hp = [('m', 1.0 - t_h), ('l', t_h)]
        else:
            t_h = float(glatt(0.06, 0.70, -tu))
            hp = [('m', 1.0 - t_h), ('r', t_h)]
        hp = [(c, w) for c, w in hp if w > 0.001]
        wd = {}
        z_blend_bot = z_0 - 0.10
        if zv >= z_blend_bot:
            w_sp = float(glatt(z_blend_bot, z_0 + 0.02, zv))
            if w_sp > 0.001:
                wd['spine_03'] = w_sp
            rem = 1.0 - w_sp
            if rem > 0.001:
                for c, wh in hp:
                    wd['umhang_%s_1' % c] = wd.get('umhang_%s_1' % c, 0.0) + rem * wh
        else:
            u_seg = max(0.0, min(3.0, (z_0 - 0.5 * s_len - zv) / max(s_len, 1e-5)))
            i0 = min(int(u_seg), 2)
            tb = float(glatt(0.10, 0.90, u_seg - i0))
            vp = [(i0, 1.0 - tb), (i0 + 1, tb)]
            vp = [(si, w) for si, w in vp if w > 0.001]
            for si, wv in vp:
                for c, wh in hp:
                    bn = 'umhang_%s_%d' % (c, si + 1)
                    wd[bn] = wd.get(bn, 0.0) + wv * wh
        # Hart <= 4 Knochen fuer glTF
        if len(wd) > 4:
            top4 = sorted(wd.items(), key=lambda kv: -kv[1])[:4]
            wd = dict(top4)
        tot = sum(wd.values())
        return {k: v / tot for k, v in wd.items()} if tot > 0 else {'spine_03': 1.0}

    kern_obj.vertex_groups.clear()
    for gn in ['spine_03'] + umhang_bones:
        gruppe(kern_obj, gn)
    max_inf = 0
    for vi in range(len(Vk)):
        ws = _cape_w(Vk[vi])
        max_inf = max(max_inf, len(ws))
        for gn, wt in ws.items():
            kern_obj.vertex_groups[gn].add([vi], wt, 'REPLACE')
    print('UMHANG_RIG %s: z=%.2f..%.2f bones=%d max_inf=%d' % (kern_obj.name, z_bot, z_top, len(umhang_bones), max_inf))

    ARM.data.pose_position = orig_pose
    bpy.context.view_layer.update()

    def _body_pts():
        dg = bpy.context.evaluated_depsgraph_get()
        chunks = []
        for o in body_objs:
            ev = o.evaluated_get(dg); me = ev.to_mesh()
            if len(me.vertices):
                arr = np.empty(len(me.vertices) * 3, dtype=np.float32)
                me.vertices.foreach_get('co', arr)
                Mw = np.array(o.matrix_world, dtype=np.float32)
                pts = arr.reshape(-1, 3) @ Mw[:3, :3].T + Mw[:3, 3]
                chunks.append(pts)
            ev.to_mesh_clear()
        return np.vstack(chunks) if chunks else np.zeros((0, 3), dtype=np.float32)

    def _req_z(bp, px, py, r_p=0.068):
        if len(bp) == 0:
            return floor_z
        dx = bp[:, 0] - px; dy = bp[:, 1] - py
        m = (dx * dx + dy * dy) <= (r_p * r_p)
        if m.any():
            return max(float(bp[m, 2].max()) + clearance, floor_z)
        return floor_z

    # Stehen (akt) liegt nicht in BEWEGT, muss aber ebenfalls animiert werden (sonst bleibt Umhang an spine_03!)
    alle_aktionen = list(BEWEGT.items()) + [('Stehen', (akt, n_akt))]
    for nm, (ac, n_fr) in alle_aktionen:
        ARM.animation_data.action = ac
        if nm != 'Tod':
            seg_wo = (0.0, 0.45, 0.90, 1.0)
            for f in range(0, n_fr + 1):
                sc.frame_set(f)
                for bn in umhang_bones:
                    PB_u[bn].rotation_quaternion = Quaternion()
                bpy.context.view_layer.update()
                d_sp3 = (AW.to_3x3() @ PB_u['spine_03'].matrix.to_3x3()).to_quaternion() @ q_rest_sp['spine_03'].inverted()
                d_sp1 = (AW.to_3x3() @ PB_u['spine_01'].matrix.to_3x3()).to_quaternion() @ q_rest_sp['spine_01'].inverted()
                d_pv = (AW.to_3x3() @ PB_u['pelvis'].matrix.to_3x3()).to_quaternion() @ q_rest_sp['pelvis'].inverted()
                d_low = d_sp1.slerp(d_pv, 0.35)
                side_now = (AW @ PB_u['upperarm_l'].matrix.translation) - (AW @ PB_u['upperarm_r'].matrix.translation)
                side_now.z = 0.0
                side_now = side_now.normalized() if side_now.length > 1e-4 else side_rest_xy
                ph = 2.0 * math.pi * f / max(n_fr, 1)
                for c in cols:
                    for seg in range(4):
                        bn = 'umhang_%s_%d' % (c, seg + 1)
                        pb = PB_u[bn]
                        Mw_b = AW @ pb.matrix
                        h_w = Mw_b.translation.copy()
                        d_cur = (Mw_b.to_3x3() @ Vector((0.0, 1.0, 0.0))).normalized()
                        # Exakte v3e-Gewichtung (spine_03 -> 0.65*spine_01 + 0.35*pelvis): 0 Clipping, identische Kapsel!
                        q_seg = d_sp3.slerp(d_low, seg_wo[seg])
                        d_v3e = (q_seg @ rest_dir_w[bn]).normalized()
                        sway = math.radians(0.5 + 0.2 * seg) * math.sin(ph - seg * 0.65)
                        d_fin = (Matrix.Rotation(sway, 3, side_now) @ d_v3e).normalized()
                        qd = d_cur.rotation_difference(d_fin)
                        pb.matrix = AW.inverted() @ (Matrix.Translation(h_w) @ qd.to_matrix().to_4x4() @ Mw_b.to_3x3().to_4x4())
                        pb.scale = (1.0, 1.0, 1.0)
                        bpy.context.view_layer.update()
                        pb.keyframe_insert('rotation_quaternion', frame=f)
            continue

        prev_dir = {}
        min_z_end, max_z_end, clip_end = 9.0, -9.0, 0
        for f in range(0, n_fr + 1):
            sc.frame_set(f)
            for bn in umhang_bones:
                PB_u[bn].rotation_quaternion = Quaternion()
            bpy.context.view_layer.update()
            bp = _body_pts()
            sp_w = AW @ PB_u['spine_03'].matrix.translation
            pv_w = AW @ PB_u['pelvis'].matrix.translation
            fl_w = 0.5 * ((AW @ PB_u['foot_l'].matrix.translation) + (AW @ PB_u['foot_r'].matrix.translation))
            torso_up = (sp_w - pv_w).normalized()
            fall_w = float(glatt(0.86, 0.25, torso_up.z))
            side_ax = (AW @ PB_u['upperarm_l'].matrix.translation) - (AW @ PB_u['upperarm_r'].matrix.translation)
            side_ax.z = 0.0
            side_ax = side_ax.normalized() if side_ax.length > 1e-4 else Vector((1.0, 0.0, 0.0))
            back_fl = fl_w - sp_w
            back_fl.z = 0.0
            if back_fl.length < 0.08:
                back_fl = pv_w - sp_w; back_fl.z = 0.0
            back_fl = back_fl.normalized() if back_fl.length > 1e-4 else Vector((0.0, 1.0, 0.0))

            for c in cols:
                out_s = 0.0 if c == 'm' else (1.0 if c == 'l' else -1.0)
                for seg in range(4):
                    bn = 'umhang_%s_%d' % (c, seg + 1)
                    pb = PB_u[bn]
                    Mw_b = AW @ pb.matrix
                    h_w = Mw_b.translation.copy()
                    d_cur = (Mw_b.to_3x3() @ Vector((0.0, 1.0, 0.0))).normalized()
                    seg_l = pb.bone.length
                    d_h = (back_fl + side_ax * (out_s * 0.07 * fall_w)).normalized() if fall_w > 0.05 else back_fl.copy()

                    # Direkte Hoehenprojektion auf echte Koerperoberflaeche + Boden (kein blindes Aufbaeumen!)
                    need_sin = -0.60 if out_s != 0.0 else -0.50
                    if seg == 0 and out_s == 0.0:
                        need_sin = -0.35
                    for s_f in (0.30, 0.55, 0.80, 1.0):
                        dist_s = max(seg_l * s_f, 0.05)
                        px = h_w.x + d_h.x * dist_s
                        py = h_w.y + d_h.y * dist_s
                        if out_s == 0.0:
                            z_req = _req_z(bp, px, py, 0.115)
                            for off_m in (-0.10, 0.10):
                                z_req = max(z_req, _req_z(bp, px + side_ax.x * off_m, py + side_ax.y * off_m, 0.085))
                        else:
                            z_req = _req_z(bp, px, py, 0.080)
                            po_x = px + side_ax.x * (out_s * rim_extra * 0.75)
                            po_y = py + side_ax.y * (out_s * rim_extra * 0.75)
                            z_req = max(z_req, _req_z(bp, po_x, po_y, 0.065) - 0.015)
                        need_sin = max(need_sin, (z_req - h_w.z) / dist_s)
                    # Begrenzung verhindert sowohl Boden-Clipping als auch steiles Abheben
                    sin_p = max(-0.62, min(0.32, need_sin))
                    cos_p = math.sqrt(max(0.0, 1.0 - sin_p * sin_p))
                    best_d = Vector((d_h.x * cos_p, d_h.y * cos_p, sin_p)).normalized()

                    if fall_w < 0.999:
                        d_goal = d_cur.slerp(best_d, fall_w).normalized()
                        if (h_w + d_goal * seg_l).z < floor_z:
                            d_goal = best_d
                    else:
                        d_goal = best_d

                    if bn in prev_dir:
                        d_fin = prev_dir[bn].slerp(d_goal, 0.78).normalized()
                        if (h_w + d_fin * seg_l).z < floor_z:
                            d_fin = d_goal
                    else:
                        d_fin = d_goal

                    qd = d_cur.rotation_difference(d_fin)
                    pb.matrix = AW.inverted() @ (Matrix.Translation(h_w) @ qd.to_matrix().to_4x4() @ Mw_b.to_3x3().to_4x4())
                    pb.scale = (1.0, 1.0, 1.0)
                    bpy.context.view_layer.update()
                    prev_dir[bn] = d_fin.copy()
                    pb.keyframe_insert('rotation_quaternion', frame=f)

            if f == n_fr:
                dg = bpy.context.evaluated_depsgraph_get()
                ev = kern_obj.evaluated_get(dg); me = ev.to_mesh()
                Mw_u = np.array(kern_obj.matrix_world, dtype=np.float32)
                arr = np.empty(len(me.vertices) * 3, dtype=np.float32)
                me.vertices.foreach_get('co', arr)
                vu = arr.reshape(-1, 3) @ Mw_u[:3, :3].T + Mw_u[:3, 3]
                ev.to_mesh_clear()
                min_z_end = float(vu[:, 2].min()); max_z_end = float(vu[:, 2].max())
                clip_end = sum(1 for p in vu if p[2] < _req_z(bp, float(p[0]), float(p[1]), 0.055) - (clearance - 0.008))
        print('TOD_UMHANG %s Ende (f=%d): min_z=%.3f m max_z=%.3f m clip=%d (Boden=%.3f m)' % (kern_obj.name, n_fr, min_z_end, max_z_end, clip_end, floor_z))

    ARM.animation_data.action = akt
    sc.frame_set(0); bpy.context.view_layer.update()


GRAK_BODY_OBJS = [o for o in T.values()] + [KOPF]
baue_und_animiere_umhang(um, GRAK_BODY_OBJS, clearance=0.024, floor_z=0.020, rim_extra=0.095)

# ---------------------------------------------------------------- (8) Ausgabe
info = {'hoehe': round(scheitel(), 3), 'ohr_spitze': round(OHR_SPITZE * s_, 3), 'quellen': sorted(set(QUELLEN)),
        'lizenz': 'Quaternius CC0 1.0 (All_Male, Superhero, Hair, UAL), Omie CC0 (sm_greataxe.obj)',
        'texturen': {}, 'spiel': {'weg': WEG, 'fps': FPS, 'hieb': HIEB}}
for o in bpy.data.objects:
    if o.type != 'MESH':
        continue
    imgs = []
    for m in o.data.materials:
        if m and m.node_tree:
            imgs += [n_.image.name for n_ in m.node_tree.nodes if n_.type == 'TEX_IMAGE' and n_.image]
    info['texturen'][o.name] = sorted(set(imgs))
for o in [o for o in bpy.data.objects if o.name.startswith('Icosphere')]:
    bpy.data.objects.remove(o)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, 'grak-gestalt.glb'), export_format='GLB', export_animations=True,
                          export_animation_mode='ACTIONS', export_skins=True, export_apply=False, export_yup=True,
                          export_image_format='AUTO', export_vertex_color='ACTIVE', export_all_vertex_colors=False)
if os.environ.get('BLEND'):
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'grak-gestalt.blend'))
json.dump(info, open(os.path.join(OUT, 'grak-gestalt-info.json'), 'w'), indent=1, ensure_ascii=False)
print('FERTIG', json.dumps({k: v for k, v in info.items() if k != 'spiel'}, ensure_ascii=False))

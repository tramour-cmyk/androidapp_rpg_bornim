# 494 Krogg-Figur (Update 26.12.: Krogg B „Bärenschrat im Bärenfell“ — 0 Textänderungen!):
# Bullig, breit, gebeugt, Fell & Knochen (keine Ritter-Stahlschultern -> klar getrennt von Grak!),
# (a) Bear_Rig-Bärenschädel als Kapuze über der Stirn (Hinterkopf geschlossen, Fangzähne im Oberkiefer),
# (b) Alpha-Scissor-Fellumhang (kaufgrabhund.py ROUND-Muster, lückenlos hinter dem Kern-Umhang),
# (c) Krallenhandschuhe („Kroggs Pranken“ / „Prankenhieb“), plus Falten/Narben/Schmutz-Gesicht,
# Vollbart/Brauen, Key_Metal vorn links am Gürtel, echte Skull.gltf rechts, Omie sm_mace.obj (Rückfall Spiked Mace.fbx).
# Keine Krogg_-Präfix-Fehlzuordnung auf Bären-UV (relief.json: krogg_leib).
# Aufruf: OUT=<ordner> CC0=<cc0-ordner> KAUF=<pfad(;pfad)> [UAL=<UAL1.glb>] python -I krogg_gestalt.py
#         -> <OUT>/krogg-gestalt.glb, krogg-gestalt-info.json
import bpy, bmesh, os, sys, json, math, random
import numpy as np
from mathutils import Vector, Matrix, Quaternion
from mathutils.bvhtree import BVHTree
from PIL import Image, ImageDraw, ImageFilter

OUT = os.environ.get('OUT', os.path.expanduser('~/krogg'))
CC0 = os.environ.get('CC0', os.path.expanduser('~/cc0'))
KAUF = os.environ.get('KAUF', os.path.expanduser('~/kauf'))
TEX = int(os.environ.get('TEX', '1024'))
TEX_DIR = os.path.join(OUT, 'tex')
os.makedirs(TEX_DIR, exist_ok=True)
random.seed(2026)
RNG = np.random.default_rng(2026)

HOEHE = 2.14
MACE_LEN = 0.99
GRIFF_Z = 0.14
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
    low = pfad.lower()
    if low.endswith('.fbx'):
        bpy.ops.import_scene.fbx(filepath=pfad)
    elif low.endswith('.obj'):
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
    co = np.empty(len(o.data.vertices) * 3); o.data.vertices.foreach_get('co', co)
    M = np.array(o.matrix_world)
    return co.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3]


def setze(o, W):
    Mi = np.array(o.matrix_world.inverted())
    o.data.vertices.foreach_set('co', (W @ Mi[:3, :3].T + Mi[:3, 3]).ravel()); o.data.update()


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


def make_tex_mat(name, img_path, schnitt=False, roughness=0.95):
    mat = bpy.data.materials.new(name); mat.use_nodes = True
    nt = mat.node_tree; bsdf = nt.nodes.get('Principled BSDF')
    ti = nt.nodes.new('ShaderNodeTexImage')
    img = bpy.data.images.load(img_path, check_existing=False)
    img.name = os.path.splitext(os.path.basename(img_path))[0]
    ti.image = img
    nt.links.new(ti.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = roughness
    if schnitt:
        # kaufgrabhund.py:420-429 -> glTF alphaMode=MASK
        r = nt.nodes.new('ShaderNodeMath'); r.operation = 'ROUND'
        nt.links.new(ti.outputs['Alpha'], r.inputs[0])
        nt.links.new(r.outputs[0], bsdf.inputs['Alpha'])
        if hasattr(mat, 'surface_render_method'):
            mat.surface_render_method = 'DITHERED'
        if hasattr(mat, 'blend_method'):
            try:
                mat.blend_method = 'CLIP'
            except TypeError:
                pass
    return mat


def ensure_white_vcol(o):
    me = o.data
    while len(me.color_attributes) > 0:
        me.color_attributes.remove(me.color_attributes[0])
    ca = me.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER')
    me.color_attributes.active = ca
    me.color_attributes.active_color = ca
    for d in ca.data:
        d.color = (1.0, 1.0, 1.0, 1.0)


def paint_mask_uv(b, o, weight, color, strength=1.0, blur=2.0):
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
    me = bpy.data.meshes.new(name); me.from_pydata([tuple(v) for v in verts], [], faces); me.update()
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


def add_prop_to_bone(gltf_path, bone_name, arm, name, loc, rot_deg, scale, mat_override=None, skip_col=True):
    """Attach prop as a skinned mesh weighted 100% to bone_name (avoids extra BoneAttachment3D nodes so stiel_2024/faustgriff only see Waffe!)."""
    objs = importiere(gltf_path)
    meshes = [o for o in objs if o.type == 'MESH' and (not skip_col or 'convcolonly' not in o.name.lower())]
    if not meshes:
        return None
    o = meshes[0]
    for other in objs:
        if other is not o:
            bpy.data.objects.remove(other)
    o.name = name
    R = Matrix.Rotation(math.radians(rot_deg[2]), 4, 'Z') @ Matrix.Rotation(math.radians(rot_deg[1]), 4, 'Y') @ Matrix.Rotation(math.radians(rot_deg[0]), 4, 'X')
    o.matrix_world = Matrix.Translation(loc) @ R @ Matrix.Diagonal((scale, scale, scale, 1.0))
    bpy.context.view_layer.update()
    # Bake transform into vertices in armature world space, then skin 100% to bone_name
    W = welt(o)
    o.parent = None
    o.matrix_world = Matrix.Identity(4)
    setze(o, W)
    o.vertex_groups.clear()
    gruppe(o, bone_name).add(range(len(o.data.vertices)), 1.0, 'REPLACE')
    an_ruestung(o, arm)
    if mat_override:
        o.data.materials.clear(); o.data.materials.append(mat_override)
    ensure_white_vcol(o)
    return o


def make_bone_tex(name, base_hex=0x5E503E, grime_hex=0x201811):
    n1 = fbm_noise(512, 512, (4, 8, 16, 32)); n2 = fbm_noise(512, 512, (2, 4, 8))
    mix = np.clip(0.68 * n1 + 0.32 * n2, 0.0, 1.0)
    b = srgb(grime_hex)[None, None, :] * (1.0 - mix[..., None]) * 0.80 + srgb(base_hex)[None, None, :] * (0.42 + 0.62 * mix[..., None])
    im = Image.fromarray((np.clip(b, 0, 1) * 255).astype(np.uint8))
    dr = ImageDraw.Draw(im)
    for _ in range(30):
        x0 = random.randint(20, 490); y0 = random.randint(20, 490)
        pts = [(x0, y0)]
        for _s in range(5):
            x0 += random.randint(-14, 14); y0 += random.randint(-24, 24)
            pts.append((x0, y0))
        dr.line(pts, fill=(24, 18, 12), width=random.choice([1, 2]))
    return save_img(np.asarray(im, np.float32) / 255.0, name)


def make_iron_tex(src_png, out_name='schrat_key_iron.png'):
    a = load_img(src_png, 512)
    lum = a.mean(2)
    med = max(float(np.median(lum)), 1e-4)
    val = np.clip(lum / med, 0.28, 1.12)
    n1 = fbm_noise(512, 512, (4, 8, 16, 32))
    rust_m = np.clip((n1 - 0.56) * 2.4, 0.0, 1.0)[..., None]
    iron = srgb(0x6C7074)[None, None, :] * val[..., None] * (0.78 + 0.36 * n1[..., None])
    rust = srgb(0x6A412A)[None, None, :] * (0.55 + 0.55 * n1[..., None])
    out = iron * (1.0 - rust_m * 0.36) + rust * (rust_m * 0.36)
    return save_img(np.clip(out, 0.0, 1.0), out_name)


def make_fur_card_rgba(out_name='baerenfell_karten.png'):
    # Probe (Auftrag 1, Chef-Daumen 27.12.): cooler, darker earthy bear pelt so ivory-ochre skull & warm skin pop cleanly (100% matte!)
    W, H = 1024, 1024
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    u = xx / W
    v = yy / H  # 0 = root top, 1 = tip bottom
    c_root = srgb(0x261D17)
    c_dark = srgb(0x362A22)
    c_mid = srgb(0x4B3B31)
    c_tip = srgb(0x5E4B3E)  # muted cool taupe-umber only on extreme tuft tips

    # Smooth longitudinal matted fur fibers (multi-scale noise stretched vertically)
    n_coarse = fbm_noise(H, W, (16, 32, 64))
    n_med = fbm_noise(H, W, (8, 16))
    r_f = RNG.random((H // 14, W // 3)).astype(np.float32)
    fib_img = Image.fromarray((r_f * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC).filter(ImageFilter.GaussianBlur(1.4))
    fib = np.asarray(fib_img, np.float32) / 255.0

    # Organic chunky overlapping bear-fur clumps -> smooth height field (no needle spikes, no blocky stairs)
    height = np.zeros((H, W), dtype=np.float32)
    clump_shade = np.zeros((H, W), dtype=np.float32)
    rng_py = random.Random(712)
    for pass_i, (cnt, hw_min, hw_max, l_min, l_max, tone_min, tone_max) in enumerate((
        (16, 0.068, 0.115, 0.56, 0.80, 0.55, 0.82),
        (22, 0.048, 0.088, 0.62, 0.90, 0.72, 1.00),
        (18, 0.030, 0.056, 0.52, 0.93, 0.86, 1.12),
    )):
        for _ in range(cnt):
            cx0 = rng_py.uniform(0.05, 0.95)
            hw = rng_py.uniform(hw_min, hw_max)
            ln = rng_py.uniform(l_min, l_max)
            sway = rng_py.uniform(-0.045, 0.045)
            tone = rng_py.uniform(tone_min, tone_max)
            t = np.clip(v / ln, 0.0, 1.0)
            cx = cx0 + sway * (t ** 1.55)
            # Thick rounded-tapered bear clump width profile (never razor needle!)
            w_prof = hw * ((1.0 - t ** 1.45) ** 0.72)
            dx = np.abs(u - cx)
            inside = np.clip(1.0 - dx / np.maximum(w_prof, 1e-4), 0.0, 1.0)
            # Soft rounded pillow volume per clump + vertical fade below ln
            mask_l = np.clip((ln - v) / 0.10, 0.0, 1.0)
            h_c = (inside ** 0.65) * mask_l
            # Only darken groove along outer edges of clump so tufts feel thick and matted
            ridge = 0.70 + 0.30 * np.sqrt(inside)
            # Layer priority with subtle smooth shading
            better = h_c > (height * 0.88)
            clump_shade = np.where(better, tone * ridge * (0.78 + 0.30 * t), clump_shade)
            height = np.maximum(height, h_c * (0.85 + 0.15 * pass_i / 2.0))

    # Solid matted upper hide seamlessly feeds clumps
    base_cov = np.clip((0.40 - v) / 0.16, 0.0, 1.0)
    alpha_f = np.maximum(height, base_cov)
    # Break edges organically with coarse + fiber noise (soft thick tuft silhouette)
    alpha_f = alpha_f + (n_med - 0.5) * 0.14 + (fib - 0.5) * 0.10
    alpha_im = Image.fromarray((np.clip(alpha_f, 0.0, 1.0) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.8))
    alpha_soft = np.asarray(alpha_im, np.float32) / 255.0
    alpha = np.clip((alpha_soft - 0.36) / 0.24, 0.0, 1.0)
    alpha[H - 10:, :] = 0.0

    # Continuous vertical color ramp: Braunschwarz root -> umber coat -> muted taupe ONLY at outer tip edges
    tip_t = np.clip((v - 0.22) / 0.72, 0.0, 1.0) ** 1.35
    col = c_root[None, None, :] * (1.0 - np.clip(v / 0.35, 0.0, 1.0))[..., None] \
        + c_dark[None, None, :] * np.clip(v / 0.35, 0.0, 1.0)[..., None] * (1.0 - tip_t)[..., None] \
        + (c_mid[None, None, :] * (1.0 - tip_t * 0.65)[..., None] + c_tip[None, None, :] * (tip_t * 0.65)[..., None]) * tip_t[..., None]
    # Add clump volume, fiber sheen, and matted grime noise (strictly matte dark!)
    fiber_mod = 0.78 + 0.34 * fib + 0.22 * (n_coarse - 0.5)
    col *= np.clip(clump_shade, 0.52, 1.18)[..., None] * np.clip(fiber_mod, 0.58, 1.24)[..., None]
    # Slightly darker along outer bottom silhouette rim so it doesn't look bright/glowing
    arr = np.zeros((H, W, 4), dtype=np.float32)
    arr[..., :3] = np.clip(col, 0.0, 1.0)
    arr[..., :3] = np.asarray(Image.fromarray((arr[..., :3] * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.9)), np.float32) / 255.0
    arr[..., 3] = alpha
    return save_img(arr, out_name, mode='RGBA')


def make_fur_hide_tex(out_name='baerenfell_rucken.png', base_hex=0x4B3B31, tip_hex=0x261D17):
    h, w = 512, 512
    n1 = fbm_noise(h, w, (4, 8, 16, 32)); n2 = fbm_noise(h, w, (2, 4, 8))
    r = RNG.random((h // 10, w // 4)).astype(np.float32)
    st = Image.fromarray((r * 255).astype(np.uint8)).resize((w, h), Image.BICUBIC).filter(ImageFilter.GaussianBlur(2.2))
    mix = np.clip(0.45 * (np.asarray(st, np.float32) / 255.0) + 0.35 * n1 + 0.20 * n2, 0.0, 1.0)
    b = srgb(tip_hex)[None, None, :] * (1.0 - mix[..., None]) + srgb(base_hex)[None, None, :] * mix[..., None]
    return save_img(b * np.linspace(1.02, 0.66, h, dtype=np.float32)[:, None, None], out_name)


def make_skull_bone_tex(out_name='baerenschaedel_kapuze.png', base_hex=0xB8A689, grime_hex=0x4E4032):
    H, W = 1024, 1024
    n1 = fbm_noise(H, W, (4, 8, 16, 32, 64))
    n2 = fbm_noise(H, W, (2, 4, 8))
    mix = np.clip(0.65 * n1 + 0.35 * n2, 0.0, 1.0)
    b = srgb(grime_hex)[None, None, :] * (1.0 - mix[..., None]) * 0.62 + srgb(base_hex)[None, None, :] * (0.58 + 0.46 * mix[..., None])
    im = Image.fromarray((np.clip(b, 0.0, 1.0) * 255).astype(np.uint8))
    dr = ImageDraw.Draw(im)
    # Fine weathered bone cracks & mineral stains (crevices ~0x4E4032)
    rng_s = random.Random(901)
    for _ in range(44):
        x0 = rng_s.randint(16, W - 16); y0 = rng_s.randint(16, H - 16)
        pts = [(x0, y0)]
        for _s in range(6):
            x0 += rng_s.randint(-24, 24); y0 += rng_s.randint(-28, 28)
            pts.append((x0, y0))
        dr.line(pts, fill=(68, 56, 44), width=rng_s.choice([1, 2]))
    # Subtle sagittal suture line near center
    mid_pts = [(W // 2 + rng_s.randint(-6, 6), y) for y in range(40, H - 40, 26)]
    dr.line(mid_pts, fill=(58, 46, 36), width=3)
    return save_img(np.asarray(im, np.float32) / 255.0, out_name)


def recolor_ranger_hide(src_png, out_name, cloth_hex=0x442F21, leather_hex=0x2F2016, metal_mul=0.38):
    a = load_img(src_png, TEX)
    h, s, _ = hsv_np(a)
    gruen = np.clip(1.0 - np.abs(h - 110.0) / 50.0, 0.0, 1.0) * np.clip((s - 0.10) / 0.12, 0.0, 1.0)
    braun = np.clip(1.0 - np.abs(h - 32.0) / 24.0, 0.0, 1.0) * np.clip((s - 0.10) / 0.12, 0.0, 1.0) * (1.0 - gruen)
    rest = np.clip(1.0 - gruen - braun, 0.0, 1.0)
    lum = a.mean(2, keepdims=True)
    b = srgb(cloth_hex)[None, None, :] * np.clip(lum / 0.30, 0.42, 1.48) * gruen[..., None] \
        + srgb(leather_hex)[None, None, :] * np.clip(lum / 0.32, 0.42, 1.42) * braun[..., None] \
        + lum * metal_mul * np.array([0.96, 0.94, 0.92])[None, None, :] * rest[..., None]
    ns = fbm_noise(TEX, TEX, (8, 16, 32))[..., None]
    return save_img(b * (0.86 + 0.24 * ns), out_name)


def cape_y_fn(tu, tv, zz, y_back):
    yy = y_back + 0.055 * tv + 0.020 * (1.0 - tv) * (1.0 - tu * tu)
    yy += (0.006 + 0.012 * tv) * math.cos(tu * math.pi * 3.0)
    yy += 0.016 * math.exp(-((zz - 1.08) / 0.15) ** 2)
    return yy


def add_fur_card_strip(bm, uvs_list, root_pts, dir_vec, length, droop=0.12, out_arch=0.04, n_seg=3):
    d_n = dir_vec.normalized(); m = len(root_pts); grid = []
    for j in range(n_seg + 1):
        tv = j / n_seg; row = []
        for i, rp in enumerate(root_pts):
            tu = i / max(m - 1, 1)
            off = d_n * (length * tv) + Vector((0, 0, -droop * (tv ** 1.5)))
            out_v = Vector((rp.x, rp.y, 0.0))
            if out_v.length > 1e-4:
                off += out_v.normalized() * (out_arch * math.sin(tv * math.pi * 0.85))
            v = bm.verts.new(rp + off)
            row.append((v, (tu, 1.0 - tv)))
        grid.append(row)
    for j in range(n_seg):
        for i in range(m - 1):
            v00, uv00 = grid[j][i]; v01, uv01 = grid[j][i + 1]
            v11, uv11 = grid[j + 1][i + 1]; v10, uv10 = grid[j + 1][i]
            f = bm.faces.new((v00, v01, v11, v10))
            uvs_list.append((f, [uv00, uv01, uv11, uv10]))
    return [pair[0] for row in grid for pair in row]


# ---------------------------------------------------------------- (1) Bulliger Ranger-Körper & Gerüst
bpy.ops.wm.read_factory_settings(use_empty=True)
teile = importiere(finde('All_Male.gltf', 'Outfits'))
ARM = next(o for o in teile if o.type == 'ARMATURE'); ARM.name = 'Krogg'
keep = {
    'Male_Ranger_Body', 'Male_Ranger_Body_Belt_1', 'Male_Ranger_Body_Belt_2',
    'Male_Ranger_Arms', 'Male_Ranger_Arms_Bracer',
    'Male_Ranger_Legs', 'Male_Ranger_Feet_Boots',
}
T = {}
for o in list(teile):
    if o.type == 'MESH':
        if o.name in keep:
            T[o.name] = o
        else:
            bpy.data.objects.remove(o)

bpy.context.view_layer.update()
KN0 = {b.name: (ARM.matrix_world @ b.head_local).copy() for b in ARM.data.bones}
RUMPF_X, RUMPF_Y, GLIED = 1.38, 1.28, 1.26
ARM_OBEN, ARM_UNTEN, HAND = 1.09, 1.13, 1.44
FINGERN = ('thumb', 'index', 'middle', 'ring', 'pinky')


def rumpf(p):
    wb = 1.0 + 0.16 * math.exp(-((p.z - 1.10) / 0.19) ** 2)
    return Vector((p.x * RUMPF_X * wb, KN0['spine_02'].y + (p.y - KN0['spine_02'].y) * RUMPF_Y * wb, p.z))


def dicker(a_, b_, k):
    ax = (b_ - a_).normalized()
    return lambda p: (a_ + ax * (p - a_).dot(ax)) + (p - (a_ + ax * (p - a_).dot(ax))) * k


ABB = {b: rumpf for b in ('pelvis', 'spine_01', 'spine_02', 'spine_03', 'neck_01', 'clavicle_l', 'clavicle_r')}
for s_ in 'lr':
    S = KN0['upperarm_' + s_]; E = KN0['lowerarm_' + s_]; Hd = KN0['hand_' + s_]
    sch = rumpf(S) - S
    a1 = (E - S).normalized(); a2 = (Hd - E).normalized()
    E2 = S + sch + (E - S) * ARM_OBEN; H2 = E2 + (Hd - E) * ARM_UNTEN
    d_o, d_u = dicker(S, E, GLIED), dicker(E, Hd, GLIED)
    def make_arm_fn(d_fn, off, orig, ax, fac):
        return lambda p: orig + (d_fn(p) + off - orig) + ax * (d_fn(p) + off - orig).dot(ax) * (fac - 1.0)
    ABB['upperarm_' + s_] = make_arm_fn(d_o, sch, S + sch, a1, ARM_OBEN)
    ABB['lowerarm_' + s_] = make_arm_fn(d_u, E2 - E, E2, a2, ARM_UNTEN)
    hand_fn = (lambda H2_=H2, Hd_=Hd: (lambda p: H2_ + (p - Hd_) * HAND))()
    ABB['hand_' + s_] = hand_fn
    for b in ARM.data.bones:
        if b.name.endswith('_' + s_) and b.name.split('_')[0] in FINGERN:
            ABB[b.name] = hand_fn
    ABB['thigh_' + s_] = dicker(KN0['thigh_' + s_], KN0['calf_' + s_], GLIED * 1.06)
    ABB['calf_' + s_] = dicker(KN0['calf_' + s_], KN0['foot_' + s_], GLIED * 1.03)

for o in T.values():
    gn = {g.index: g.name for g in o.vertex_groups}; V = welt(o)
    for v in o.data.vertices:
        p = Vector(V[v.index]); neu = Vector(); sw = 0.0
        for g in v.groups:
            f = ABB.get(gn[g.group])
            neu += (f(p) if f else p) * g.weight; sw += g.weight
        if sw > 0:
            V[v.index] = np.array(neu / sw)
    setze(o, V)

bpy.context.view_layer.objects.active = ARM
bpy.ops.object.mode_set(mode='EDIT')
Mi = ARM.matrix_world.inverted()
for eb in ARM.data.edit_bones:
    f = ABB.get(eb.name)
    if f:
        h = ARM.matrix_world @ eb.head; t = ARM.matrix_world @ eb.tail
        eb.head = Mi @ f(h); eb.tail = Mi @ f(t)
bpy.ops.object.mode_set(mode='OBJECT')
bpy.context.view_layer.update()
KN = {b.name: (ARM.matrix_world @ b.head_local).copy() for b in ARM.data.bones}

# ---------------------------------------------------------------- (2) Texturen (Bären-UV ohne krogg_-Präfix!) — Farbtrennung (1), 100 % matt
ranger_png = recolor_ranger_hide(finde('T_Ranger_BaseColor.png'), 'T_Ranger_Krogg.png', cloth_hex=0x6A4E38, leather_hex=0x825E40, metal_mul=0.95)
boots_png = recolor_ranger_hide(finde('T_Ranger_BaseColor.png'), 'T_Ranger_Krogg_Boots.png', cloth_hex=0x5D4634, leather_hex=0x6E513A, metal_mul=0.90)
mat_ranger = make_tex_mat('Krogg_Ranger', ranger_png, roughness=0.95)
mat_boots = make_tex_mat('Krogg_Boots', boots_png, roughness=0.96)
mat_fur_hide = make_tex_mat('Krogg_Pelz_Rucken', make_fur_hide_tex('baerenfell_rucken.png', 0x4B3B31, 0x261D17), roughness=0.98)
mat_fur_card = make_tex_mat('Baerenfell_Karten', make_fur_card_rgba(), schnitt=True, roughness=0.98)
mat_bone = make_tex_mat('Schrat_Knochen', make_bone_tex('schrat_knochen.png', 0xA89678, 0x4A3D30), roughness=0.96)
mat_claw = make_tex_mat('Schrat_Krallen', make_bone_tex('schrat_krallen.png', 0x8F7C63, 0x3A2F24), roughness=0.96)

a_hd = load_img(finde('T_Superhero_Male_Dark.png'), TEX)
lum_hd = a_hd.mean(2); med_hd = float(np.median(lum_hd[lum_hd > 0.15]))
b_hd = srgb(0x856A52)[None, None, :] * np.clip(lum_hd / med_hd, 0.36, 1.32)[..., None]
b_hd *= (0.82 + 0.28 * fbm_noise(TEX, TEX, (8, 16, 32))[..., None])
mat_hand = make_tex_mat('Krogg_Pranken_Haut', save_img(b_hd, 'pranken_haut.png'))

for nm, o in T.items():
    if nm == 'Male_Ranger_Arms':
        for i, m in enumerate(o.data.materials):
            o.data.materials[i] = mat_hand if (m and 'Regular_Male' in m.name) else mat_ranger
    elif nm in ('Male_Ranger_Feet_Boots', 'Male_Ranger_Legs'):
        o.data.materials.clear(); o.data.materials.append(mat_boots)
    else:
        o.data.materials.clear(); o.data.materials.append(mat_ranger)
    ensure_white_vcol(o)

# ---------------------------------------------------------------- (3) Markantes Gesicht, Bart, Brauen, Zähne, Hauer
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
KOPF.name = 'Krogg_Gesicht'

V = welt(KOPF)
c_head = Vector((0.0, -0.02, 1.66))
V = np.array([c_head + (Vector(p) - c_head) * Vector((1.22, 1.18, 1.10)) for p in V])
x, y, z = V[:, 0], V[:, 1], V[:, 2]
jaw = glatt(1.52, 1.59, z) * (1.0 - glatt(1.66, 1.71, z))
V[:, 0] *= (1.0 + 0.16 * jaw); V[:, 1] -= 0.016 * jaw * (y < -0.03)
cheek = np.exp(-(((np.abs(x) - 0.056) / 0.024) ** 2 + ((y + 0.088) / 0.035) ** 2 + ((z - 1.658) / 0.018) ** 2))
V[:, 0] += np.sign(x) * 0.012 * cheek; V[:, 1] -= 0.010 * cheek
hollow = np.exp(-(((np.abs(x) - 0.054) / 0.022) ** 2 + ((y + 0.080) / 0.030) ** 2 + ((z - 1.622) / 0.020) ** 2))
V[:, 0] -= np.sign(x) * 0.009 * hollow; V[:, 1] += 0.007 * hollow
brow = np.exp(-((x / 0.068) ** 2 + ((y + 0.095) / 0.035) ** 2 + ((z - 1.720) / 0.016) ** 2))
V[:, 1] -= 0.022 * brow; V[:, 2] -= 0.010 * brow * (1.0 - np.clip(np.abs(x) / 0.055, 0.0, 1.0))
socket = np.exp(-(((np.abs(x) - 0.036) / 0.020) ** 2 + ((y + 0.105) / 0.030) ** 2 + ((z - 1.692) / 0.014) ** 2))
V[:, 1] += 0.010 * socket
nose = np.exp(-((x / 0.028) ** 2 + ((y + 0.115) / 0.032) ** 2 + ((z - 1.668) / 0.020) ** 2))
V[:, 0] += 0.42 * x * nose; V[:, 1] -= 0.006 * nose; V[:, 0] += 0.005 * nose
ohr = glatt(0.088, 0.098, np.abs(x)) * glatt(1.63, 1.65, z) * (1.0 - glatt(1.75, 1.77, z))
sp = ohr * (glatt(1.68, 1.74, z) ** 1.3)
V[:, 2] += 0.030 * sp; V[:, 0] += np.sign(x) * 0.020 * sp
setze(KOPF, V)

Ve = welt(AUGEN)
Ve = np.array([c_head + (Vector(p) - c_head) * Vector((1.22, 1.18, 1.10)) for p in Ve])
setze(AUGEN, Ve)

vorn = 1.0 - glatt(-0.025, 0.02, y)
a_k = load_img(finde('T_Superhero_Male_Dark.png'), TEX)
lum_k = a_k.mean(2); med_k = float(np.median(lum_k[lum_k > 0.15]))
fb = srgb(0x9A7254)[None, None, :] * np.clip(lum_k / med_k, 0.42, 1.38)[..., None]
mottle = fbm_noise(TEX, TEX, (4, 8, 16, 32, 64)); grain = fbm_noise(TEX, TEX, (2, 4))
fb *= (0.76 + 0.36 * mottle + 0.14 * (grain - 0.5))[..., None]
# Weathered cave grime & dirt (ZERO red makeup! Lifted shadows so face reads clearly beneath skull hood)
grime = vorn * np.clip(glatt(1.62, 1.56, z) * 0.78 + np.exp(-((x / 0.072) ** 2 + ((z - 1.655) / 0.038) ** 2)) * 0.62, 0.0, 1.0)
fb = paint_mask_uv(fb, KOPF, grime, [0.29, 0.23, 0.17], 0.34, 3.0)
sock_w = vorn * np.exp(-(((np.abs(x) - 0.036) / 0.024) ** 2 + ((z - 1.694) / 0.017) ** 2))
fb = paint_mask_uv(fb, KOPF, sock_w, [0.20, 0.15, 0.12], 0.58, 2.2)
wrinkle = np.zeros(len(V), dtype=np.float32)
for wz in (1.724, 1.737, 1.750):
    wrinkle = np.maximum(wrinkle, vorn * np.exp(-((z - wz) / 0.0028) ** 2) * (1.0 - glatt(0.042, 0.062, np.abs(x))))
for wx in (-0.011, 0.0, 0.011):
    wrinkle = np.maximum(wrinkle, vorn * np.exp(-((x - wx) / 0.0025) ** 2) * glatt(1.695, 1.703, z) * (1.0 - glatt(1.726, 1.738, z)))
fold = vorn * np.exp(-((np.abs(x) - (0.022 + (1.672 - z) * 0.48)) / 0.0038) ** 2) * glatt(1.612, 1.622, z) * (1.0 - glatt(1.675, 1.682, z))
fb = paint_mask_uv(fb, KOPF, np.maximum(wrinkle, fold * 0.95), [0.22, 0.17, 0.13], 0.56, 0.8)
fb = paint_mask_uv(fb, KOPF, vorn * glatt(1.625, 1.595, z) * (1.0 - glatt(0.068, 0.088, np.abs(x))), [0.28, 0.23, 0.18], 0.45, 2.5)
# Natural healed claw scar (sunken dark shadow + muted pale grey-brown ridge, ZERO red tint!)
for off_x in (-0.007, 0.007):
    a0 = np.array([0.054 + off_x, 1.748]); a1 = np.array([0.020 + off_x, 1.630])
    seg = a1 - a0; Q = V[:, [0, 2]]; tt = np.clip(((Q - a0) @ seg) / (seg @ seg), 0.0, 1.0)
    dist = np.linalg.norm(Q - (a0 + tt[:, None] * seg), axis=1)
    fb = paint_mask_uv(fb, KOPF, vorn * np.exp(-(dist / 0.0040) ** 2), [0.24, 0.19, 0.15], 0.52, 0.9)
    fb = paint_mask_uv(fb, KOPF, vorn * np.exp(-(dist / 0.0016) ** 2), [0.66, 0.58, 0.49], 0.48, 0.6)
fb = paint_mask_uv(fb, KOPF, vorn * np.exp(-((z - 1.665) / 0.0065) ** 2) * glatt(0.018, 0.028, np.abs(x)) * (1.0 - glatt(0.072, 0.082, np.abs(x))), [0.28, 0.22, 0.17], 0.38, 1.6)
KOPF.data.materials.clear(); KOPF.data.materials.append(make_tex_mat('Krogg_Gesicht', save_img(fb, 'T_Superhero_Male_Krogg.png'))); ensure_white_vcol(KOPF)

ea = load_img(finde('T_Eye_Brown.png'), 512)
_, es, _ = hsv_np(ea)
iris = np.clip((es - 0.15) / 0.15, 0.0, 1.0)[..., None]
eb = ea * (1.0 - iris) * np.array([0.74, 0.66, 0.52]) + srgb(0xDF6824)[None, None, :] * (ea.mean(2, keepdims=True) / 0.30) * iris
AUGEN.data.materials.clear(); AUGEN.data.materials.append(make_tex_mat('Krogg_Augen', save_img(eb, 'schrat_augen.png'))); ensure_white_vcol(AUGEN)

hair_png = save_img(np.clip(load_img(finde('T_Hair_1_BaseColor.png'), 512) * np.array([0.32, 0.26, 0.22])[None, None, :], 0.0, 1.0), 'T_Hair_1_Krogg.png')
mat_hair = make_tex_mat('Krogg_Hair', hair_png, roughness=0.97)
for hf, sc_xyz, shift in (
    ('Hair_Beard.gltf', (1.36, 1.32, 1.24), Vector((0.0, -0.022, -0.015))),
    ('Hair_MuttonChops.gltf', (1.34, 1.28, 1.18), Vector((0.0, -0.014, -0.004))),
    ('Hair_Moustache.gltf', (1.30, 1.28, 1.16), Vector((0.0, -0.020, 0.006))),
    ('Eyebrows_Thick.gltf', (1.28, 1.28, 1.14), Vector((0.0, -0.022, 0.006))),
):
    hs = importiere(finde(hf, 'Rigged to Head Bone'))
    for o in hs:
        if o.type == 'MESH':
            Vh = np.array([c_head + (Vector(p) - c_head) * Vector(sc_xyz) + shift for p in welt(o)])
            if hf == 'Hair_Beard.gltf':
                low = glatt(1.60, 1.51, Vh[:, 2])
                Vh[:, 2] -= 0.055 * low; Vh[:, 1] -= 0.015 * low
            setze(o, Vh); an_ruestung(o, ARM)
            o.data.materials.clear(); o.data.materials.append(mat_hair); ensure_white_vcol(o)
        else:
            bpy.data.objects.remove(o)

for tx in (-0.022, -0.008, 0.006, 0.020):
    b = Vector((tx, -0.128, 1.622))
    make_tube_mesh('Krogg_Zahn_%d' % int(tx * 1000), [b, b + Vector((0.0, -0.003, 0.013))], [0.0042, 0.0022], n=5, mat=mat_bone, bone='Head', arm=ARM)
for s in (-1, 1):
    b = Vector((s * 0.036, -0.124, 1.608))
    pts = [b + Vector((s * 0.009 * t ** 1.3, -0.022 * math.sin(t * math.pi / 2), 0.056 * t)) for t in np.linspace(0, 1, 7)]
    make_tube_mesh('Krogg_Hauer_%s' % ('l' if s > 0 else 'r'), pts, [0.0102, 0.0092, 0.0080, 0.0062, 0.0042, 0.0022, 0.0], n=8, mat=mat_bone, bone='Head', arm=ARM)

# ---------------------------------------------------------------- (4) (a) Plastischer Bärenschädel-Kapuze (smooth subdivided Skull.gltf -> breit-bullige Bären-Schnauze!), (b) Schweres Braunschwarz-Bärenfell, (c) Horn-Krallen, Eisen-Schlüssel
sk_src = finde('Skull.gltf')
steile = importiere(sk_src)
RAW_SK = next(o for o in steile if o.type == 'MESH' and 'convcolonly' not in o.name.lower())
for o in steile:
    if o is not RAW_SK:
        bpy.data.objects.remove(o)

# Isolate upper cranium + upper zygomatic arches (drop lower mandible & loose human teeth)
bm_s = bmesh.new(); bm_s.from_mesh(RAW_SK.data); bm_s.verts.ensure_lookup_table()
seen_v = set(); comps_v = []
for v in bm_s.verts:
    if v.index in seen_v:
        continue
    st = [v]; seen_v.add(v.index); comp = []
    while st:
        u = st.pop(); comp.append(u)
        for e in u.link_edges:
            w = e.other_vert(u)
            if w.index not in seen_v:
                seen_v.add(w.index); st.append(w)
    comps_v.append(comp)
comps_v.sort(key=lambda c: -len(c))
keep_set = set(comps_v[0])
for c in comps_v[1:]:
    xs = [abs(v.co.x) for v in c]
    if 75 <= len(c) <= 95 and max(xs) > 0.068:
        keep_set.update(c)
del_verts = [v for v in bm_s.verts if v not in keep_set]
if del_verts:
    bmesh.ops.delete(bm_s, geom=del_verts, context='VERTS')
# Smoothly subdivide 1 level so bear muzzle, brow, cheekbones & deep sockets sculpt smoothly (NO bird beak spikes, NO flat facets!)
bmesh.ops.subdivide_edges(bm_s, edges=bm_s.edges[:], cuts=1, use_grid_fill=True, smooth=0.65)
bmesh.ops.triangulate(bm_s, faces=bm_s.faces[:])
bmesh.ops.recalc_face_normals(bm_s, faces=bm_s.faces[:])
me_sk = bpy.data.meshes.new('Baerenschaedel_Kapuze'); bm_s.to_mesh(me_sk); bm_s.free()
bpy.data.objects.remove(RAW_SK)
me_sk.validate(clean_customdata=False)
SKULL_HOOD = bpy.data.objects.new('Baerenschaedel_Kapuze', me_sk); bpy.context.scene.collection.objects.link(SKULL_HOOD)

# Morph into a BROAD, BLUNT, POWERFUL GRIZZLY BEAR SKULL (not a pointed bird beak!)
Vs = welt(SKULL_HOOD)
xs0, ys0, zs0 = Vs[:, 0].copy(), Vs[:, 1].copy(), Vs[:, 2].copy()
# Elongate muzzle forward smoothly AND keep muzzle squared-off & wide (ursine box muzzle!)
snout_t = np.clip((-0.032 - ys0) / 0.068, 0.0, 1.0)
# Broad flared cheekbones (zygomatic arches)
mid_zyg = np.exp(-(((ys0 + 0.008) / 0.044) ** 2 + ((zs0 - 0.088) / 0.036) ** 2)) * np.clip((np.abs(xs0) - 0.032) / 0.030, 0.0, 1.0)
# Prominent rounded supraorbital brow ridges framing deep sockets
brow_ridge = np.exp(-(((ys0 + 0.068) / 0.026) ** 2 + ((zs0 - 0.130) / 0.020) ** 2))
# Broad rounded orbital sockets (deeply pushed inward!)
eye_d = np.exp(-(((np.abs(xs0) - 0.035) / 0.022) ** 2 + ((zs0 - 0.104) / 0.022) ** 2)) * np.clip((-0.025 - ys0) / 0.040, 0.0, 1.0)
# Wide bear nasal aperture at blunt snout tip
nose_d = np.exp(-((xs0 / 0.020) ** 2 + ((zs0 - 0.078) / 0.020) ** 2)) * np.clip((-0.055 - ys0) / 0.035, 0.0, 1.0)
# Strong, natural rounded bear sagittal crest (not overly pointy peak!)
crest = np.exp(-((xs0 / 0.026) ** 2)) * np.clip((ys0 + 0.010) / 0.062, 0.0, 1.0) * np.clip((zs0 - 0.118) / 0.055, 0.0, 1.0)

# Keep muzzle BROAD & BOX-SHAPED (only gentle taper to 0.82 at front, NOT pointy 0.30 beak!)
X = xs0 * (1.0 + 0.28 * mid_zyg) * (1.0 - 0.18 * (snout_t ** 1.6))
# Canine boss flare along lower sides of muzzle
X += np.sign(xs0) * 0.010 * np.exp(-((snout_t - 0.62) / 0.30) ** 2) * np.clip((0.100 - zs0) / 0.040, 0.0, 1.0)
# Blunt forward extension (square-ish rounded snout, clean lower cheek line, seated over brow without oversized overhang!)
Y = ys0 - 0.032 * np.sqrt(snout_t + 1e-6) - 0.010 * brow_ridge + 0.024 * eye_d + 0.018 * nose_d
# Gentle sloped forehead stop + deep rounded snout bridge
fore_drop = np.clip((zs0 - 0.128) / 0.062, 0.0, 1.0) * np.clip((-ys0 + 0.035) / 0.085, 0.0, 1.0)
muzzle_box = np.clip((0.095 - zs0) / 0.045, 0.0, 1.0) * (snout_t ** 1.2)
Z = zs0 - 0.016 * fore_drop - 0.014 * (snout_t ** 1.4) + 0.013 * crest + 0.009 * brow_ridge - 0.004 * muzzle_box

# Seat war-hood directly onto Krogg's cranium/forehead (NO hovering chasm, BOTH orange eyes + eyebrows 100% clear, capsule <= 0.56!)
HOOD_ANCHOR = Vector((0.0, 0.010, 1.744))
SK_SCALE = 1.38
KIPP = math.radians(2)
R_kipp = Matrix.Rotation(KIPP, 3, 'X')
V_out = []
for px, py, pz in zip(X, Y, Z):
    # Slightly lower, broader grizzly bear cranium profile (pz * 0.72) hugging Krogg's forehead/crown
    q = R_kipp @ Vector((px * 1.12, py * 1.00, pz * 0.72 - 0.012))
    V_out.append((q.x * SK_SCALE, q.y * SK_SCALE + HOOD_ANCHOR.y, q.z * SK_SCALE + HOOD_ANCHOR.z))
V_out = np.array(V_out, dtype=np.float64)
setze(SKULL_HOOD, V_out)
V_k = welt(KOPF)
print('HELM_HEAD raw z_max=%.4f y_min=%.4f y_max=%.4f x_span=%.4f' % (V_k[:, 2].max(), V_k[:, 1].min(), V_k[:, 1].max(), np.ptp(V_k[:, 0])))
print('HELM_SKULL raw z=[%.4f,%.4f] y=[%.4f,%.4f] x=[%.4f,%.4f]' % (V_out[:, 2].min(), V_out[:, 2].max(), V_out[:, 1].min(), V_out[:, 1].max(), V_out[:, 0].min(), V_out[:, 0].max()))

# Smooth shading + clean front-top UV + crisp recessed Vertex-Color AO!
uv_lay_sk = me_sk.uv_layers.active or me_sk.uv_layers.new()
for p_ in me_sk.polygons:
    p_.use_smooth = True
    for li in p_.loop_indices:
        co = me_sk.vertices[me_sk.loops[li].vertex_index].co
        uv_lay_sk.data[li].uv = (co.x * 2.1 + 0.5, (co.y + co.z * 0.65) * 1.9 + 0.5)

ca_sk = me_sk.color_attributes.get('Col') or me_sk.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER')
ao_v = np.ones(len(me_sk.vertices), dtype=np.float32)
# Deep pitch-dark cavities inside sculpted orbital sockets & wide nasal opening
ao_v *= (1.0 - 0.94 * np.clip(eye_d * 1.75, 0.0, 1.0))
ao_v *= (1.0 - 0.92 * np.clip(nose_d * 1.85, 0.0, 1.0))
# Softened cheek/maxilla/rear AO (Farbtrennung 1!) so ivory-ochre dome separates sharply from dark fur
ao_v *= (1.0 - 0.30 * glatt(0.080, 0.046, zs0))
ao_v *= (1.0 - 0.32 * glatt(0.03, 0.13, ys0))
ao_v = np.clip(ao_v * (0.98 + 0.10 * np.clip(brow_ridge * 0.5 + crest * 0.3, 0.0, 1.0)), 0.06, 1.0)
for p_ in me_sk.polygons:
    for li in p_.loop_indices:
        av = float(ao_v[me_sk.loops[li].vertex_index])
        ca_sk.data[li].color = (av, av * 0.97, av * 0.92, 1.0)

gruppe(SKULL_HOOD, 'Head').add(range(len(me_sk.vertices)), 1.0, 'REPLACE')
an_ruestung(SKULL_HOOD, ARM)
SKULL_HOOD.data.materials.clear()
SKULL_HOOD.data.materials.append(make_tex_mat('Baerenschaedel_Mat', make_skull_bone_tex('baerenschaedel_kapuze.png', 0xB8A689, 0x4E4032), roughness=0.96))

# Anchor EVERY bear tooth (fangs, molars, incisors) directly onto the actual underside/maxilla rim of SKULL_HOOD!
V_sk_now = welt(SKULL_HOOD)
def _maxilla_anchor(tx, ty, band_x=0.016, band_y=0.020):
    dx = V_sk_now[:, 0] - tx
    dy = V_sk_now[:, 1] - ty
    m = (np.abs(dx) <= band_x) & (np.abs(dy) <= band_y)
    if not m.any():
        d2 = dx * dx + dy * dy
        idx_c = np.argsort(d2)[:12]
        cand = V_sk_now[idx_c]
    else:
        cand = V_sk_now[m]
    bi = int(np.argmin(cand[:, 2]))
    pt = cand[bi]
    return Vector((float(pt[0]), float(pt[1]), float(pt[2])))

y_snout = float(V_sk_now[:, 1].min())
for s in (-1, 1):
    anch = _maxilla_anchor(s * 0.048, y_snout + 0.028, band_x=0.016, band_y=0.018)
    fb_pt = anch + Vector((0.0, 0.001, 0.006))
    pts = [fb_pt + Vector((s * 0.003 * t, -0.006 * t + 0.005 * (t ** 2), -0.036 * t)) for t in np.linspace(0, 1, 6)]
    make_tube_mesh('Baerenschaedel_Fang_%s' % ('l' if s > 0 else 'r'), pts, [0.0110, 0.0096, 0.0074, 0.0050, 0.0025, 0.0], n=7, mat=mat_bone, bone='Head', arm=ARM)
    for mi, (dy_off, tx_abs, mr, ml) in enumerate(((0.056, 0.068, 0.0085, 0.019), (0.084, 0.079, 0.0092, 0.020), (0.112, 0.089, 0.0082, 0.018))):
        ma = _maxilla_anchor(s * tx_abs, y_snout + dy_off, band_x=0.016, band_y=0.018)
        mp = ma + Vector((0.0, 0.0, 0.005))
        make_tube_mesh('Baerenschaedel_Molar_%s_%d' % ('l' if s > 0 else 'r', mi), [mp, mp + Vector((0.0, 0.0, -ml))], [mr, mr * 0.42], n=6, mat=mat_bone, bone='Head', arm=ARM)
for ix in (-0.030, -0.010, 0.010, 0.030):
    ia = _maxilla_anchor(ix, y_snout + 0.012 + abs(ix) * 0.28, band_x=0.012, band_y=0.012)
    # Keep incisor root strictly inside the bottom edge of maxilla (0.002 m up) so zero bright dots poke into nostrils!
    ip = ia + Vector((0.0, 0.0, 0.002))
    make_tube_mesh('Baerenschaedel_Inc_%d' % int(ix * 1000), [ip, ip + Vector((0.0, -0.002, -0.019))], [0.0058, 0.0023], n=5, mat=mat_bone, bone='Head', arm=ARM)

# Snug rounded bear-fur hood wrapping seamlessly BEHIND/OVER the skull back & head nape (0 bone poke-through, 0 flat ear corners!)
bpy.context.view_layer.update()
def _build_bvh(objs):
    bm_c = bmesh.new()
    for o in objs:
        me_t = o.data
        v_map = [bm_c.verts.new(o.matrix_world @ v.co) for v in me_t.vertices]
        for p_ in me_t.polygons:
            try:
                bm_c.faces.new([v_map[vi] for vi in p_.vertices])
            except ValueError:
                pass
    bmesh.ops.recalc_face_normals(bm_c, faces=bm_c.faces[:])
    bvh = BVHTree.FromBMesh(bm_c)
    bm_c.free()
    return bvh

_bvh_head_skull = _build_bvh([KOPF, SKULL_HOOD])
bm_h = bmesh.new(); uv_h = []; nu, nv = 26, 14; grid_h = []
cx_axis, cy_axis = 0.0, 0.032
z_skull_max = float(V_sk_now[:, 2].max())
z_hood_bot = 1.53
for j in range(nv):
    tv = j / (nv - 1)
    collar_flare = glatt(0.68, 1.0, tv) * 0.055
    a_start = math.radians(6.0 + 10.0 * glatt(0.10, 0.85, tv))
    a_end = math.pi - a_start
    row = []
    for i in range(nu):
        tu = i / (nu - 1)
        u_sym = abs(tu * 2.0 - 1.0)
        ang = a_start + tu * (a_end - a_start)
        z_top_u = z_skull_max - 0.008 - 0.095 * (u_sym ** 1.75)
        zz = z_top_u - tv * (z_top_u - z_hood_bot)
        dir_out = Vector((math.cos(ang), math.sin(ang), 0.0))
        origin_out = Vector((cx_axis, cy_axis, zz)) + dir_out * 0.45
        hit, _, _, _ = _bvh_head_skull.ray_cast(origin_out, -dir_out, 0.46)
        if hit is not None:
            r_hit = max(0.055, (Vector((hit.x, hit.y, 0.0)) - Vector((cx_axis, cy_axis, 0.0))).length)
        else:
            r_hit = 0.095 + 0.040 * math.sin(min(tv * 1.4, 1.0) * math.pi * 0.5)
        r_fin = r_hit + 0.015 + (0.006 if j <= 2 else 0.0) + collar_flare
        pt = Vector((cx_axis + math.cos(ang) * r_fin, cy_axis + math.sin(ang) * r_fin, zz))
        loc, nor, _, dist = _bvh_head_skull.find_nearest(pt)
        if loc is not None:
            v_from = pt - loc
            if dist < 0.013 or v_from.dot(Vector((pt.x - cx_axis, pt.y - cy_axis, max(0.0, pt.z - 1.70)))) < 0.0:
                out_dir = Vector((pt.x - cx_axis, pt.y - cy_axis, 0.25 * max(0.0, pt.z - 1.70)))
                if out_dir.length > 1e-4:
                    pt = loc + out_dir.normalized() * 0.014
        row.append((bm_h.verts.new(pt), (tu * 2.0, 1.0 - tv)))
    grid_h.append(row)
for j in range(nv - 1):
    for i in range(nu - 1):
        v00, uv00 = grid_h[j][i]; v01, uv01 = grid_h[j][i + 1]
        v11, uv11 = grid_h[j + 1][i + 1]; v10, uv10 = grid_h[j + 1][i]
        uv_h.append((bm_h.faces.new((v00, v01, v11, v10)), [uv00, uv01, uv11, uv10]))
uv_lay = bm_h.loops.layers.uv.new()
for f, fuv in uv_h:
    for lp, uvc in zip(f.loops, fuv):
        lp[uv_lay].uv = uvc
me_hd = bpy.data.meshes.new('Baerenfell_Kapuze'); bm_h.to_mesh(me_hd); bm_h.free()
hood_pelt = bpy.data.objects.new('Baerenfell_Kapuze', me_hd); bpy.context.scene.collection.objects.link(hood_pelt)
me_hd.materials.append(mat_fur_hide)
# Upper hood 100% Head-weighted so skull & fur hood NEVER separate during Treffer/Hieb!
for v in me_hd.vertices:
    wt_h = glatt(1.52, 1.61, v.co.z)
    gruppe(hood_pelt, 'Head').add([v.index], wt_h, 'REPLACE')
    gruppe(hood_pelt, 'spine_03').add([v.index], 1.0 - wt_h, 'REPLACE')
hood_pelt.modifiers.new('dicke', 'SOLIDIFY').thickness = 0.012
an_ruestung(hood_pelt, ARM); ensure_white_vcol(hood_pelt)
for p in me_hd.polygons:
    p.use_smooth = True

# Kern-Umhang + geschichtete Alpha-Scissor-Fellkarten (lückenlos, ohne Durchstich, eng am Rücken)
Z_TOP, Z_BOT, W_TOP, W_BOT, Y_BACK = 1.58, 0.46, 0.34, 0.48, 0.130
nu, nv = 18, 12; verts, faces, uvs, gew = [], [], [], []
for j in range(nv):
    tv = j / (nv - 1); zz = Z_TOP - tv * (Z_TOP - Z_BOT); breit = W_TOP + (W_BOT - W_TOP) * tv
    for i in range(nu):
        tu = i / (nu - 1) * 2.0 - 1.0; zr = zz + ((0.045 if i % 3 == 0 else (-0.035 if i % 2 == 0 else 0.0)) if j == nv - 1 else 0.0)
        verts.append(Vector((tu * breit, cape_y_fn(tu, tv, zz, Y_BACK), zr)))
        uvs.append((i / (nu - 1), 1.0 - tv))
        wo = 1.0 - glatt(0.92, 1.32, zr)
        gew.append({'spine_03': 1.0 - wo, 'spine_01': wo * 0.65, 'pelvis': wo * 0.35})
for j in range(nv - 1):
    for i in range(nu - 1):
        faces.append((j * nu + i, j * nu + i + 1, (j + 1) * nu + i + 1, (j + 1) * nu + i))
me_u = bpy.data.meshes.new('Baerenfell_Umhang_Kern'); me_u.from_pydata([tuple(v) for v in verts], [], faces); me_u.update()
uvl = me_u.uv_layers.new()
for p in me_u.polygons:
    p.use_smooth = True
    for li in p.loop_indices:
        uvl.data[li].uv = uvs[me_u.loops[li].vertex_index]
um = bpy.data.objects.new('Baerenfell_Umhang_Kern', me_u); bpy.context.scene.collection.objects.link(um)
me_u.materials.append(mat_fur_hide)
for kn in ('spine_03', 'spine_01', 'pelvis'):
    gruppe(um, kn)
for idx, ws in enumerate(gew):
    for kn, wt in ws.items():
        if wt > 0:
            gruppe(um, kn).add([idx], wt, 'REPLACE')
um.modifiers.new('dicke', 'SOLIDIFY').thickness = 0.008
an_ruestung(um, ARM); ensure_white_vcol(um)

bm_fc = bmesh.new(); fc_uvs = []; fc_verts_bone = []; fc_cape_verts = set()


def add_card_ring(z_base, rx, ry, ang_s, ang_e, count, card_len, droop, arch, bone_name, y_off=0.02, tilt_out=0.20, tag_cape_back=False):
    for k in range(count):
        t0, t1 = k / count, (k + 1.0) / count
        a0 = math.radians(ang_s + (ang_e - ang_s) * (t0 - 0.18 / count))
        a1 = math.radians(ang_s + (ang_e - ang_s) * (t1 + 0.18 / count))
        am = 0.5 * (a0 + a1); j_z = random.uniform(-0.020, 0.020)
        pts = [Vector((rx * math.cos(a0), y_off + ry * math.sin(a0), z_base + j_z)),
               Vector((rx * 1.04 * math.cos(am), y_off + ry * 1.04 * math.sin(am), z_base + j_z + 0.008)),
               Vector((rx * math.cos(a1), y_off + ry * math.sin(a1), z_base + j_z))]
        is_back = tag_cape_back and math.sin(am) > 0.30
        for v in add_fur_card_strip(bm_fc, fc_uvs, pts, Vector((math.cos(am) * tilt_out, math.sin(am) * tilt_out, -1.0)), card_len * random.uniform(0.88, 1.12), droop, arch, 4):
            fc_verts_bone.append((v, bone_name))
            if is_back:
                fc_cape_verts.add(v)


# Heavy, compact draped bear pelt (collar sits cleanly behind jaw/ears, zero sharp card stabbing cheek!)
add_card_ring(1.63, 0.24, 0.18, 16, 164, 12, 0.25, 0.05, 0.045, 'spine_03', 0.055, 0.20)
add_card_ring(1.56, 0.34, 0.22, -4, 184, 14, 0.28, 0.06, 0.045, 'spine_03', 0.045, 0.18, tag_cape_back=True)
for sgn in (-1, 1):
    # Drape lapels off collarbones/shoulders below beard line (zero black spike past cheek!)
    pts_l = [Vector((sgn * 0.17, -0.025, 1.59)), Vector((sgn * 0.27, -0.035, 1.56)), Vector((sgn * 0.35, 0.010, 1.53))]
    for v in add_fur_card_strip(bm_fc, fc_uvs, pts_l, Vector((sgn * 0.10, -0.03, -1.0)), 0.25, 0.04, 0.03, 4):
        fc_verts_bone.append((v, 'spine_03'))
add_card_ring(1.73, 0.160, 0.145, 28, 152, 8, 0.17, 0.03, 0.020, 'Head', 0.052, 0.14)
for z_l, ln_l, bn in ((1.48, 0.33, 'spine_03'), (1.24, 0.34, 'spine_02'), (1.00, 0.34, 'spine_01'), (0.76, 0.32, 'pelvis')):
    tv = (Z_TOP - z_l) / (Z_TOP - Z_BOT); w_l = W_TOP + (W_BOT - W_TOP) * tv
    for i in range(6):
        tu0 = -1.0 + i * 0.333 - 0.05; tu1 = tu0 + 0.44; tum = 0.5 * (tu0 + tu1)
        pts = [Vector((t_c * w_l, cape_y_fn(max(-1.0, min(1.0, t_c)), tv, z_l, Y_BACK) + 0.012, z_l + random.uniform(-0.015, 0.015))) for t_c in (tu0, tum, tu1)]
        for v in add_fur_card_strip(bm_fc, fc_uvs, pts, Vector((tum * 0.08, 0.04, -1.0)), ln_l * random.uniform(0.90, 1.10), 0.02, 0.012, 4):
            fc_verts_bone.append((v, bn))
            fc_cape_verts.add(v)
for side in ('l', 'r'):
    w_pos = ARM.matrix_world @ ARM.data.bones['hand_' + side].head_local
    b_dir = -1.0 if side == 'r' else 1.0
    for k in range(6):
        ang = 2.0 * math.pi * k / 6; ang2 = 2.0 * math.pi * (k + 1.2) / 6; r_c = 0.064
        p0 = w_pos + Vector((0.0, r_c * math.cos(ang), r_c * math.sin(ang)))
        p1 = w_pos + Vector((0.0, r_c * math.cos(ang2), r_c * math.sin(ang2)))
        d_c = Vector((-b_dir * 0.88, math.cos(0.5 * (ang + ang2)) * 0.44, math.sin(0.5 * (ang + ang2)) * 0.44))
        for v in add_fur_card_strip(bm_fc, fc_uvs, [p0, 0.5 * (p0 + p1), p1], d_c, 0.13, 0.02, 0.03, 2):
            fc_verts_bone.append((v, 'lowerarm_' + side))
uv_lay_fc = bm_fc.loops.layers.uv.new()
for f, fuv in fc_uvs:
    for lp, uvc in zip(f.loops, fuv):
        lp[uv_lay_fc].uv = uvc
bm_fc.verts.index_update()
bone_map = {v.index: bn for v, bn in fc_verts_bone}
FC_CAPE_V_IDX = {v.index for v in fc_cape_verts}
me_fc = bpy.data.meshes.new('Baerenfell_Karten'); bm_fc.to_mesh(me_fc); bm_fc.free()
fur_cards = bpy.data.objects.new('Baerenfell_Karten', me_fc); bpy.context.scene.collection.objects.link(fur_cards)
me_fc.materials.append(mat_fur_card)
for bn in sorted(set(bone_map.values())):
    gruppe(fur_cards, bn)
for idx, bn in bone_map.items():
    gruppe(fur_cards, bn).add([idx], 1.0, 'REPLACE')
an_ruestung(fur_cards, ARM); ensure_white_vcol(fur_cards)
for p in me_fc.polygons:
    p.use_smooth = True

# Gebogener Knochenschutz (links, Fell & Knochen statt Ritterstahl)
for i_rib, (z_off, y_off, arc_h) in enumerate(((0.04, 0.02, 0.11), (0.0, -0.05, 0.09))):
    pts = [Vector((0.22 + 0.18 * t, y_off + 0.05 * math.sin(t * math.pi), 1.54 + z_off + arc_h * math.sin(t * math.pi * 0.85) - 0.10 * (t ** 1.7))) for t in np.linspace(0, 1, 9)]
    make_tube_mesh('Schrat_Knochenbogen_%d' % i_rib, pts, [0.016, 0.018, 0.017, 0.015, 0.013, 0.011, 0.009, 0.006, 0.003], n=8, mat=mat_bone, bone='spine_03', arm=ARM)

# Krallenhandschuhe („Kroggs Pranken“)
for side in ('l', 'r'):
    s_x = 1.0 if side == 'l' else -1.0
    for f_nm in FINGERN:
        bn_tip = '%s_03_%s' % (f_nm, side)
        if bn_tip not in ARM.data.bones:
            continue
        eb = ARM.data.bones[bn_tip]
        h_t = ARM.matrix_world @ eb.head_local; t_t = ARM.matrix_world @ eb.tail_local
        d_f = (t_t - h_t); d_f = Vector((s_x, 0.0, 0.0)) if d_f.length < 1e-4 else d_f.normalized()
        c_len = 0.098 if f_nm != 'thumb' else 0.072; c_rad = 0.014 if f_nm != 'pinky' else 0.011
        pts = [h_t + d_f * (c_len * 0.15 + c_len * t) + Vector((0, 0, -0.028 * (t ** 1.7))) for t in np.linspace(0, 1, 6)]
        make_tube_mesh('Krogg_Kralle_%s_%s' % (f_nm, side), pts, [c_rad, c_rad * 0.88, c_rad * 0.70, c_rad * 0.48, c_rad * 0.24, 0.0], n=6, mat=mat_claw, bone=bn_tip, arm=ARM)
    m_kn = ARM.matrix_world @ ARM.data.bones['middle_01_' + side].head_local
    make_tube_mesh('Krogg_Knuechel_%s' % side, [m_kn + Vector((-0.015, -0.044, 0.012)), m_kn + Vector((-0.015, 0.044, 0.012))], [0.014, 0.014], n=6, mat=mat_claw, bone='hand_' + side, arm=ARM)

# Key_Metal vorn links (dunkles gealtertes Eisen!) + Skull.gltf vorn rechts (schmutziger Knochen, skip convcolonly!)
key_gltf = finde_opt('Key_Metal.gltf')
if key_gltf:
    key_tex_p = finde_opt('T_Trim_Metal_Worn_BaseColor.png')
    k_mat = make_tex_mat('KeyMat', make_iron_tex(key_tex_p, 'schrat_key.png'), roughness=0.92) if key_tex_p else mat_claw
    add_prop_to_bone(key_gltf, 'pelvis', ARM, 'Krogg_Key', Vector((0.22, -0.268, 0.945)), (90, 0, 12), 1.55, k_mat)
    make_tube_mesh('Krogg_Key_Ring', [Vector((0.22, -0.252, 1.052)), Vector((0.22, -0.268, 1.022))], [0.011, 0.008], n=6, mat=k_mat, bone='pelvis', arm=ARM)

skull_gltf = finde_opt('Skull.gltf')
if skull_gltf:
    s_mat = make_tex_mat('BeltSkullMat', make_skull_bone_tex('schrat_belt_skull.png', 0xA89578, 0x483B2E), roughness=0.96)
    sk_belt = add_prop_to_bone(skull_gltf, 'pelvis', ARM, 'Krogg_Skull_Trophy', Vector((-0.192, -0.187, 0.965)), (10, -8, 22), 0.78, s_mat, skip_col=True)
    if sk_belt:
        # Clean planar UV + weathered white vcol so belt skull NEVER hits black trim pixels!
        uv_b = sk_belt.data.uv_layers.active or sk_belt.data.uv_layers.new()
        for p_ in sk_belt.data.polygons:
            p_.use_smooth = True
            for li in p_.loop_indices:
                co = sk_belt.data.vertices[sk_belt.data.loops[li].vertex_index].co
                uv_b.data[li].uv = (co.x * 3.0 + 0.5, co.z * 3.0 + 0.5)
        ensure_white_vcol(sk_belt)
        # Attach leather cord/ring tying trophy skull solidly to the belt!
        make_tube_mesh('Krogg_Skull_Strap', [Vector((-0.192, -0.185, 1.095)), Vector((-0.192, -0.187, 1.045))], [0.012, 0.009], n=6, mat=mat_ranger, bone='pelvis', arm=ARM)

for m in bpy.data.materials:
    if not m.node_tree:
        continue
    for n_ in list(m.node_tree.nodes):
        if n_.type == 'TEX_IMAGE' and n_.image and any(k in n_.image.name for k in ('Normal', 'Rough', 'ORM')):
            m.node_tree.nodes.remove(n_)

# ---------------------------------------------------------------- (5) Größe: 214 cm Scheitel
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

# ---------------------------------------------------------------- (6) Morgenstern (Omie sm_mace.obj, Rückfall Spiked Mace.fbx)
omie_mace = finde_opt('sm_mace.obj')
if omie_mace:
    mteile = importiere(omie_mace)
    WAFFE = next(o for o in mteile if o.type == 'MESH')
    for o in mteile:
        if o is not WAFFE:
            bpy.data.objects.remove(o)
    bpy.context.view_layer.objects.active = WAFFE
    bpy.ops.object.select_all(action='DESELECT'); WAFFE.select_set(True)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    Vm = welt(WAFFE)
    ext = np.ptp(Vm, axis=0); longest = int(np.argmax(ext))
    if longest == 1:
        Vm = Vm[:, [0, 2, 1]] * np.array([1, -1, 1])
    elif longest == 0:
        Vm = Vm[:, [2, 1, 0]] * np.array([-1, 1, 1])
    sc_m = MACE_LEN / max(float(Vm[:, 2].max() - Vm[:, 2].min()), 1e-4)
    Vm = (Vm - np.array([Vm[:, 0].mean(), Vm[:, 1].mean(), Vm[:, 2].min()])) * sc_m
    # Slim oversized handle (r=0.044 -> 0.022 m) to fit closed fist naturally while keeping brutal flanged head huge!
    t_head = glatt(0.53 * MACE_LEN, 0.74 * MACE_LEN, Vm[:, 2])
    xy_fac = 0.50 + 0.50 * t_head
    Vm[:, 0] *= xy_fac; Vm[:, 1] *= xy_fac
    setze(WAFFE, Vm)
    m_tex_p = finde_opt('sm_mace_Mat_Mace_BaseColor.tga')
    if m_tex_p:
        m_dark = np.clip(load_img(m_tex_p, 1024) * 0.86 + 0.06, 0.0, 1.0)
        rust_grad = np.linspace(0.50, 0.0, 1024, dtype=np.float32)[:, None, None]
        m_dark = m_dark * (1.0 - rust_grad * 0.24) + srgb(0x723120)[None, None, :] * (rust_grad * 0.24)
        WAFFE.data.materials.clear(); WAFFE.data.materials.append(make_tex_mat('Krogg_Mace', save_img(m_dark, 'omie_mace.png')))
    ensure_white_vcol(WAFFE)
else:
    mteile = importiere(finde('Spiked Mace.fbx'))
    WAFFE = next(o for o in mteile if o.type == 'MESH')
    for o in mteile:
        if o is not WAFFE:
            bpy.data.objects.remove(o)
    bpy.context.view_layer.objects.active = WAFFE
    bpy.ops.object.select_all(action='DESELECT'); WAFFE.select_set(True)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    Vw = welt(WAFFE); LW = 0.92 / float(Vw[:, 2].max() - Vw[:, 2].min())
    setze(WAFFE, (Vw - np.array([0, 0, Vw[:, 2].min()])) * LW)
    ensure_white_vcol(WAFFE)
WAFFE.name = 'Waffe'

# ---------------------------------------------------------------- (7) Bewegungen aus der UAL (Hieb, Prankenhieb, Tod, waffe-Knochen)
ual_pfad = finde_opt('UAL1_Standard.glb') or os.environ.get('UAL') or finde('UAL1.glb')
ual = importiere(ual_pfad)
UA = next(o for o in ual if o.type == 'ARMATURE')
pro_pfad = os.environ.get('UAL')
if pro_pfad and os.path.normcase(os.path.abspath(pro_pfad)) != os.path.normcase(os.path.abspath(ual_pfad)):
    for o in importiere(pro_pfad):
        bpy.data.objects.remove(o)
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
FPS = sc.render.fps / sc.render.fps_base
PB = ARM.pose.bones


def binde(o, a):
    o.animation_data.action = a
    if len(getattr(a, 'slots', [])):
        o.animation_data.action_slot = a.slots[0]


HALTUNG = (('spine_01', 'X', 5), ('spine_02', 'X', 6), ('spine_03', 'X', 4), ('neck_01', 'X', -9), ('Head', 'X', -6),
           ('clavicle_l', 'Y', -14), ('clavicle_r', 'Y', 14), ('upperarm_l', 'Z', 10))


def haltung_q(b, achse, grad):
    ax = r_uns[b].inverted() @ Vector({'X': (1, 0, 0), 'Y': (0, 1, 0), 'Z': (0, 0, 1)}[achse])
    return Quaternion(ax, math.radians(grad))


HALT_Q = [(b, haltung_q(b, a, g)) for b, a, g in HALTUNG if b in r_uns]
FAUST = {}
LEFT_CLAW_Q = {}
for f_nm in ('index', 'middle', 'ring', 'pinky'):
    for seg, deg in (('01', 18), ('02', 32), ('03', 28)):
        LEFT_CLAW_Q['%s_%s_l' % (f_nm, seg)] = Quaternion((1, 0, 0), math.radians(deg))
LEFT_CLAW_Q['thumb_01_l'] = Quaternion((0, 0, -1), math.radians(15))
LEFT_CLAW_Q['thumb_02_l'] = Quaternion((0, 0, -1), math.radians(24))


def gegen(b):
    return b[:-2] + ('_l' if b.endswith('_r') else '_r') if b[-2:] in ('_r', '_l') else b


def lokal(q_name, tempo=1.0, spiegeln=False, raffer=None):
    q = bpy.data.actions[q_name]; binde(UA, q)
    a0, a1 = q.frame_range
    n = int(round((a1 - a0) / tempo))
    zeiten = [a0 + f * tempo for f in range(0, n + 1)]
    if raffer:
        v_, b_, k_ = raffer
        zeiten = [t for t in zeiten if t < a0 + v_ * FPS * tempo] + \
            [a0 + (v_ + (b_ - v_) * i / k_) * FPS * tempo for i in range(0, k_ + 1)] + [t for t in zeiten if t > a0 + b_ * FPS * tempo]
    bilder = []
    for t in zeiten:
        sc.frame_set(int(t), subframe=t % 1)
        D = {}
        for b in reihen:
            pu = UA.pose.bones.get(b)
            D[b] = (pu.matrix.to_quaternion() @ r_ual[b].inverted()) if pu else Quaternion()
        if spiegeln:
            D = {b: Quaternion((D[gegen(b)].w, D[gegen(b)].x, -D[gegen(b)].y, -D[gegen(b)].z)) if gegen(b) in D else D[b] for b in reihen}
        R = {}
        for b in reihen:
            dp = D[eltern[b]] if eltern[b] else Quaternion()
            R[b] = r_uns[b].inverted() @ (dp.inverted() @ D[b]) @ r_uns[b]
        d_ = UA.pose.bones['pelvis'].matrix.translation - becken_ual
        if spiegeln:
            d_.x = -d_.x
        R['_becken'] = r_uns['pelvis'].inverted() @ (d_ * mass)
        bilder.append(R)
    return bilder


def seite(s_):
    return [b for b in reihen if b.endswith('_' + s_) and b.split('_')[0] in ('clavicle', 'upperarm', 'lowerarm', 'hand') + FINGERN]


ARM_R, ARM_L = seite('r'), seite('l')


def uebertrage(q_name, z_name, tempo=1.0, kurz=None, halt=True, arme=(), spiegeln=False, raffer=None, linke_kralle=False):
    bilder = lokal(q_name, tempo, spiegeln=spiegeln, raffer=raffer)
    if kurz:
        bilder = bilder[:kurz + 1]
    z = bpy.data.actions.new(z_name); z.use_fake_user = True; ARM.animation_data.action = z
    for f, R in enumerate(bilder):
        for kn, quelle in arme:
            for b in kn:
                R[b] = quelle[f % len(quelle)][b]
        for b in reihen:
            PB[b].rotation_quaternion = R[b]
        PB['pelvis'].location = R['_becken']; PB['pelvis'].keyframe_insert('location', frame=f)
        if halt:
            for b, hq in HALT_Q:
                PB[b].rotation_quaternion = PB[b].rotation_quaternion @ hq
        elif z_name == 'Tod' and 'spine_01' in PB:
            # Tiny 0.5 deg slump keeps Godot's GLTFDocument from stripping spine_01 (which leaked Stehen's +7 deg hunch into Tod!)
            s_t = min(1.0, f / max(len(bilder) * 0.25, 1.0))
            PB['spine_01'].rotation_quaternion = PB['spine_01'].rotation_quaternion @ haltung_q('spine_01', 'X', 0.5 * s_t)
        for b, qf in FAUST.items():
            PB[b].rotation_quaternion = qf
        if linke_kralle:
            for b, qk in LEFT_CLAW_Q.items():
                if b in PB:
                    PB[b].rotation_quaternion = qk
        for b in reihen:
            PB[b].keyframe_insert('rotation_quaternion', frame=f)
    return z, len(bilder) - 1


SWORD = lokal('Sword_Idle'); IDLE = lokal('Idle_Loop')
FAUST = {b: SWORD[0][b].copy() for b in ARM_R if b.split('_')[0] in FINGERN}
WA = [(ARM_R, SWORD)]
HIEB_Q = 'Sword_Attack_Standing' if pro_pfad and 'Sword_Attack_Standing' in bpy.data.actions else 'Sword_Attack'
ZU = [('Idle_Loop', 'Stehen', 1.0, None, WA), ('Walk_Loop', 'Gehen', 1.0, None, WA), ('Hit_Chest', 'Treffer', 1.0, None, WA),
      (os.environ.get('TOD_QUELLE', 'Death01'), 'Tod', 1.0, None, ()), (HIEB_Q, 'Hieb', float(os.environ.get('HIEB_TEMPO', '1.35')), None, [(ARM_L, IDLE)])]
FINGER_L = [b for b in ARM_L if b.split('_')[0] in FINGERN]
RAFFER_ENV = os.environ.get('PRANKE_RAFFER', '').strip()
RAFFER = tuple(float(x) for x in RAFFER_ENV.split(',')) + (3,) if RAFFER_ENV else None
ZU += [(HIEB_Q, 'Prankenhieb', float(os.environ.get('HIEB_TEMPO', '1.35')), None, [(ARM_R, SWORD), (FINGER_L, IDLE)], True, RAFFER)]
if pro_pfad:
    ZU += [('Jog_Fwd_Loop', 'Rennen', 1.0, None, WA), ('Jog_Bwd_Loop', 'Zurück', 1.0, None, WA),
           ('Jog_Right_Loop', 'Ausweichen', 1.0, 9, WA), ('Jog_Left_Loop', 'Ausweichen links', 1.0, 9, WA)]
BEWEGT = {e_[1]: uebertrage(*e_[:4], arme=e_[4], halt=e_[1] != 'Tod',
                            spiegeln=len(e_) > 5 and e_[5],
                            raffer=e_[6] if len(e_) > 6 else None,
                            linke_kralle=e_[1] not in ('Tod', 'Prankenhieb')) for e_ in ZU}
print('BEWEGUNG Hieb aus %s (PRANKE_RAFFER=%s)' % (HIEB_Q, RAFFER))
st_, nst = BEWEGT['Stehen']


def schliesse_gedaempft(act, n_fr, hand_bn, st_act, f_bot_min=8, f_bot_max=13):
    """Nach dem Tiefpunkt (f=10 @ 24 fps ~ f=12 @ 30 fps) gedämpft und ohne Rückschlag (f=19) in Stehen[0] zurückführen."""
    ARM.animation_data.action = st_act
    sc.frame_set(0); bpy.context.view_layer.update()
    st_q = {b: PB[b].rotation_quaternion.copy() for b in reihen}
    st_loc = PB['pelvis'].location.copy()

    ARM.animation_data.action = act
    f_bot = min(f_bot_min, n_fr)
    min_z = float('inf')
    for f_i in range(max(0, f_bot_min), min(f_bot_max, n_fr) + 1):
        sc.frame_set(f_i); bpy.context.view_layer.update()
        hz = (ARM.matrix_world @ PB[hand_bn].matrix.translation).z
        if hz < min_z:
            min_z = hz
            f_bot = f_i
    sc.frame_set(f_bot); bpy.context.view_layer.update()
    bot_q = {b: PB[b].rotation_quaternion.copy() for b in reihen}
    bot_loc = PB['pelvis'].location.copy()
    prev_q = {b: bot_q[b].copy() for b in reihen}
    span = max(1, n_fr - f_bot)
    for f_i in range(f_bot + 1, n_fr + 1):
        t = (f_i - f_bot) / float(span)
        w = t * t * (3.0 - 2.0 * t)
        for b in reihen:
            qt = st_q[b].copy()
            if bot_q[b].dot(qt) < 0.0:
                qt.negate()
            qf = bot_q[b].slerp(qt, w)
            if prev_q[b].dot(qf) < 0.0:
                qf.negate()
            prev_q[b] = qf.copy()
            PB[b].rotation_quaternion = qf
            PB[b].keyframe_insert('rotation_quaternion', frame=f_i)
        PB['pelvis'].location = bot_loc.lerp(st_loc, w)
        PB['pelvis'].keyframe_insert('location', frame=f_i)
    print('DAEMPFUNG %s: f_bot=%d (%.3f s) -> Stehen[0] bei f=%d (%.3f s), hand=%s min_z=%.3f m' % (
        act.name, f_bot, f_bot / FPS, n_fr, n_fr / FPS, hand_bn, min_z))


if HIEB_Q == 'Sword_Attack_Standing':
    schliesse_gedaempft(BEWEGT['Hieb'][0], BEWEGT['Hieb'][1], 'hand_r', st_, 8, 13)
    if RAFFER is None:
        schliesse_gedaempft(BEWEGT['Prankenhieb'][0], BEWEGT['Prankenhieb'][1], 'hand_l', st_, 8, 13)

pr_, npr = BEWEGT['Prankenhieb']
OBERARM_R = [b for b in ARM_R if not b.startswith('clavicle')]
for f in range(0, npr + 1):
    ARM.animation_data.action = st_; sc.frame_set(f % (nst + 1)); bpy.context.view_layer.update()
    rel = {b: PB['pelvis'].matrix.inverted() @ PB[b].matrix for b in OBERARM_R}
    ARM.animation_data.action = pr_; sc.frame_set(f); bpy.context.view_layer.update()
    P = PB['pelvis'].matrix.copy()
    for b in OBERARM_R:
        PB[b].matrix = P @ rel[b]; PB[b].location = (0, 0, 0); PB[b].scale = (1, 1, 1); bpy.context.view_layer.update()
    for b in OBERARM_R:
        PB[b].keyframe_insert('rotation_quaternion', frame=f)

WEG = {}
RM = os.environ.get('UAL_RM') or (os.path.join(os.path.dirname(pro_pfad), 'UAL1_RM.glb') if pro_pfad else '')
if RM and os.path.exists(RM):
    alt_ = set(bpy.data.actions)
    rm_ = importiere(RM)
    RA = next(o for o in rm_ if o.type == 'ARMATURE')
    neu_ = {a_.name.split('.')[0]: a_ for a_ in bpy.data.actions if a_ not in alt_}
    for q_, z_, t_, k_, *_ in ZU:
        if z_ not in ('Gehen', 'Rennen', 'Zurück', 'Ausweichen', 'Ausweichen links') or q_ not in neu_:
            continue
        binde(RA, neu_[q_])
        a0, a1 = [int(round(v)) for v in neu_[q_].frame_range]
        if k_:
            a1 = min(a1, a0 + k_)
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
for o in ual:
    bpy.data.objects.remove(o)
for a_ in list(bpy.data.actions):
    if a_.name not in BEWEGT:
        bpy.data.actions.remove(a_)
STEHEN = BEWEGT['Stehen'][0]; ARM.animation_data.action = STEHEN
sc.frame_set(0); bpy.context.view_layer.update()

# Morgenstern an eigenem Knochen „waffe“ (stiel_2024.gd!)
STIEL_KIPP = math.radians(float(os.environ.get('STIEL_KIPP', '30')))
pb_ = ARM.pose.bones; AW = ARM.matrix_world.copy()
faust = sum((AW @ pb_[k].head for k in ('index_02_r', 'middle_02_r', 'ring_02_r', 'thumb_02_r')), Vector()) / 4
achse = ((AW @ pb_['index_01_r'].head) - (AW @ pb_['pinky_01_r'].head)).normalized()
hand_y = (AW.to_3x3() @ pb_['hand_r'].matrix.col[1].xyz).normalized()
hand_y = (hand_y - achse * hand_y.dot(achse)).normalized()
achse = (achse * math.cos(STIEL_KIPP) - hand_y * math.sin(STIEL_KIPP)).normalized()
quer = hand_y.cross(achse).normalized(); hand_y = achse.cross(quer).normalized()
M_w = Matrix.Translation(faust) @ Matrix((quer, hand_y, achse)).transposed().to_4x4() @ Matrix.Translation((0, 0, -GRIFF_Z))
H_w = (AW @ PB['hand_r'].matrix).inverted() @ M_w
bpy.context.view_layer.objects.active = ARM; bpy.ops.object.mode_set(mode='EDIT')
eb = ARM.data.edit_bones.new('waffe'); eb.head = (0, 0, 0); eb.tail = (0, 0.1, 0); eb.parent = ARM.data.edit_bones['hand_r']
bpy.ops.object.mode_set(mode='OBJECT')
PB = ARM.pose.bones; PB['waffe'].rotation_mode = 'QUATERNION'
WAFFE.parent = ARM; WAFFE.parent_type = 'BONE'; WAFFE.parent_bone = 'waffe'
bpy.context.view_layer.update(); WAFFE.matrix_world = M_w; bpy.context.view_layer.update()
K_w = (AW @ PB['waffe'].matrix).inverted() @ WAFFE.matrix_world


def waffe_nach(M, f):
    pb = PB['waffe']; pb.matrix = AW.inverted() @ M @ K_w.inverted(); bpy.context.view_layer.update()
    pb.scale = (1, 1, 1)
    pb.keyframe_insert('rotation_quaternion', frame=f); pb.keyframe_insert('location', frame=f)


def waffe_hand(f):
    waffe_nach(AW @ PB['hand_r'].matrix @ H_w, f)


HANDK = ('hand_', 'thumb_', 'index_', 'middle_', 'ring_', 'pinky_')
NETZE = [o for o in bpy.data.objects if o.type == 'MESH' and o is not WAFFE]
ARMECKEN = gewicht_feld(T['Male_Ranger_Arms'], [b for b in reihen if b.split('_')[0] in ('lowerarm', 'hand') + FINGERN]) > 0.5


def welt_eval(o):
    dg = bpy.context.evaluated_depsgraph_get(); e = o.evaluated_get(dg); me = e.to_mesh()
    v_ = np.empty(len(me.vertices) * 3); me.vertices.foreach_get('co', v_); e.to_mesh_clear()
    M = np.array(o.matrix_world); return v_.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3]


def tiefst_ohne_arme():
    zs = [float(welt_eval(T['Male_Ranger_Feet_Boots'])[:, 2].min()),
          float(welt_eval(T['Male_Ranger_Legs'])[:, 2].min()),
          float(welt_eval(T['Male_Ranger_Body'])[:, 2].min()),
          float(welt_eval(KOPF)[:, 2].min())]
    va = welt_eval(T['Male_Ranger_Arms'])
    if (~ARMECKEN).any():
        zs.append(float(va[~ARMECKEN, 2].min()))
    return min(zs)


def waffe_tief():
    dg = bpy.context.evaluated_depsgraph_get(); e = WAFFE.evaluated_get(dg); me = e.to_mesh()
    z_ = min((WAFFE.matrix_world @ v.co).z for v in me.vertices); e.to_mesh_clear(); return z_


def waffe_tief_punkt():
    dg = bpy.context.evaluated_depsgraph_get(); e = WAFFE.evaluated_get(dg); me = e.to_mesh()
    best_p = None
    for v in me.vertices:
        wp = WAFFE.matrix_world @ v.co
        if best_p is None or wp.z < best_p.z:
            best_p = wp.copy()
    e.to_mesh_clear(); return best_p


def waffe_boden_schwenk(M, pivot, floor_z=0.004):
    """Dreht die Waffe um den Faustpunkt [pivot], falls der Kopf den Boden berührt — Griff bleibt in der Faust!"""
    M_cur = M.copy()
    for _ in range(48):
        p_min = waffe_tief_punkt()
        if p_min.z >= floor_z:
            break
        r = p_min - pivot
        ax = Vector((r.x, r.y, 0.0)).cross(Vector((0.0, 0.0, 1.0)))
        if ax.length < 1e-4:
            ax = Vector((1.0, 0.0, 0.0))
        else:
            ax.normalize()
        ang = math.radians(min(4.0, max(0.8, math.degrees((floor_z - p_min.z) / max(math.hypot(r.x, r.y), 0.12)))))
        M_cur = Matrix.Translation(pivot) @ Matrix.Rotation(ang, 4, ax) @ Matrix.Translation(-pivot) @ M_cur
        pb = PB['waffe']; pb.matrix = AW.inverted() @ M_cur @ K_w.inverted(); bpy.context.view_layer.update()
    p_min = waffe_tief_punkt()
    if p_min.z < floor_z:
        M_cur = Matrix.Translation((0.0, 0.0, floor_z - p_min.z)) @ M_cur
    return M_cur


TOD_FALL_S = float(os.environ.get('TOD_FALL', '0.42'))
BODEN_ABST = 0.02
BODEN_WAFFE = 0.004
for nm, (z, n) in BEWEGT.items():
    ARM.animation_data.action = z
    los = n + 1
    if nm == 'Tod':
        # Sobald die Faust in Bodennähe absinkt (ca. 0,35 m), bleibt der Griff in der Hand und die Keule
        # schwenkt außen flach neben den Körper auf z=0 (kein frühes Loslassen in der Luft, kein Hochschlagen!).
        for f_chk in range(int(0.30 * n), n + 1):
            sc.frame_set(f_chk); bpy.context.view_layer.update()
            faust_chk = sum((AW @ PB[k].head for k in ('index_02_r', 'middle_02_r', 'ring_02_r', 'thumb_02_r')), Vector()) / 4
            if faust_chk.z <= 0.34:
                los = f_chk
                break
        if los > n:
            los = max(0, n - max(1, int(round(TOD_FALL_S * FPS))))
    for f in range(0, n + 1):
        sc.frame_set(f); bpy.context.view_layer.update()
        if nm == 'Tod':
            z_ = tiefst_ohne_arme() + 0.01
            if z_ < 0.0:
                pb = PB['pelvis']; pb.matrix = Matrix.Translation((0, 0, -z_)) @ pb.matrix; bpy.context.view_layer.update()
                pb.keyframe_insert('location', frame=f)
        if f <= los:
            waffe_hand(f)
            if nm == 'Tod' and waffe_tief() < BODEN_WAFFE:
                faust_f = sum((AW @ PB[k].head for k in ('index_02_r', 'middle_02_r', 'ring_02_r', 'thumb_02_r')), Vector()) / 4
                M_h = AW @ PB['hand_r'].matrix @ H_w
                M_clamped = waffe_boden_schwenk(M_h, faust_f, BODEN_WAFFE)
                waffe_nach(M_clamped, f)
        if nm != 'Tod' and waffe_tief() < BODEN_ABST:
            for _ in range(15):
                if waffe_tief() >= BODEN_ABST:
                    break
                pb = PB['lowerarm_r']; h = pb.matrix.translation.copy()
                d = pb.matrix.col[1].xyz.normalized(); ax = d.cross(Vector((0, 0, 1)))
                if ax.length < 1e-3:
                    break
                pb.matrix = Matrix.Translation(h) @ Matrix.Rotation(math.radians(-3), 4, ax.normalized()) @ Matrix.Translation(-h) @ pb.matrix
                bpy.context.view_layer.update(); waffe_hand(f)
                if waffe_tief() < BODEN_ABST:
                    pb.matrix = Matrix.Translation(h) @ Matrix.Rotation(math.radians(6), 4, ax.normalized()) @ Matrix.Translation(-h) @ pb.matrix
                    bpy.context.view_layer.update(); waffe_hand(f)
            PB['lowerarm_r'].keyframe_insert('rotation_quaternion', frame=f)
    if nm == 'Tod':
        sc.frame_set(los); bpy.context.view_layer.update()
        M0 = WAFFE.matrix_world.copy()
        d0 = (M0.to_3x3() @ Vector((0.0, 0.0, 1.0))).normalized()
        faust_0 = sum((AW @ PB[k].head for k in ('index_02_r', 'middle_02_r', 'ring_02_r', 'thumb_02_r')), Vector()) / 4
        nf = max(1, min(n - los, int(round(TOD_FALL_S * FPS))))
        sc.frame_set(n); bpy.context.view_layer.update()
        becken = AW @ PB['pelvis'].matrix.translation; kopf_ = AW @ PB['Head'].matrix.translation
        faust_n = sum((AW @ PB[k].head for k in ('index_02_r', 'middle_02_r', 'ring_02_r', 'thumb_02_r')), Vector()) / 4
        lang = Vector((kopf_.x - becken.x, kopf_.y - becken.y, 0.0))
        lang = lang.normalized() if lang.length > 1e-4 else Vector((0.0, -1.0, 0.0))
        querv = Vector((0, 0, 1)).cross(lang).normalized()
        if querv.dot(Vector((faust_n.x - becken.x, faust_n.y - becken.y, 0.0))) < 0:
            querv = -querv
        # Zielrichtung schräg nach vorn-außen neben der rechten Faust (flach auf z=0, ohne Durchschlag/Hochklappen!)
        zs = (lang * 0.72 + querv * 0.69).normalized()
        R1 = Matrix((Vector((0, 0, 1)).cross(zs).normalized(), Vector((0, 0, 1)), zs)).transposed()
        grip_n = Vector((faust_n.x, faust_n.y, 0.0)) + querv * 0.06
        M1 = Matrix.Translation(grip_n) @ R1.to_4x4() @ Matrix.Translation((0.0, 0.0, -GRIFF_Z))
        waffe_nach(M1, n); M1 = Matrix.Translation((0, 0, BODEN_WAFFE - waffe_tief())) @ M1
        grip_end_z = (M1 @ Vector((0.0, 0.0, GRIFF_Z))).z
        for i in range(0, nf + 1):
            f_cur = los + i
            if f_cur > n:
                break
            sc.frame_set(f_cur); bpy.context.view_layer.update()
            faust_c = sum((AW @ PB[k].head for k in ('index_02_r', 'middle_02_r', 'ring_02_r', 'thumb_02_r')), Vector()) / 4
            t_f = i / nf
            t_s = t_f * t_f * (3.0 - 2.0 * t_f)
            # Schaft horizontal über die Außenseite glatt von d0 nach zs schwenken (nie über den Körper nach oben!)
            d_xy = Vector((d0.x, d0.y, 0.0))
            if d_xy.length < 1e-4:
                d_xy = zs.copy()
            d_xy.normalize()
            ang0 = math.atan2(d_xy.y, d_xy.x)
            ang1 = math.atan2(zs.y, zs.x)
            dang = (ang1 - ang0 + math.pi) % (2.0 * math.pi) - math.pi
            ang = ang0 + dang * t_s
            dir_xy = Vector((math.cos(ang), math.sin(ang), 0.0))
            dz = d0.z * (1.0 - t_s)
            d_cur = (dir_xy * math.sqrt(max(0.0, 1.0 - dz * dz)) + Vector((0.0, 0.0, dz))).normalized()
            up_r = Vector((0.0, 0.0, 1.0))
            x_ax = up_r.cross(d_cur).normalized()
            y_ax = d_cur.cross(x_ax).normalized()
            R_cur = Matrix((x_ax, y_ax, d_cur)).transposed().to_4x4()
            # Griff bleibt bis zum Ablegen direkt an der Faust und gleitet sanft auf die Endhöhe neben den Fingern
            grip_c = faust_c + querv * (0.06 * t_s)
            if t_f > 0.55:
                tg = (t_f - 0.55) / 0.45
                grip_c.z = grip_c.z * (1.0 - tg) + grip_end_z * tg
            M = Matrix.Translation(grip_c) @ R_cur @ Matrix.Translation((0.0, 0.0, -GRIFF_Z))
            waffe_nach(M, f_cur)
            wt = waffe_tief()
            if wt < BODEN_WAFFE:
                M = Matrix.Translation((0.0, 0.0, BODEN_WAFFE - wt)) @ M
                waffe_nach(M, f_cur)
        for f in range(los + nf + 1, n + 1):
            sc.frame_set(f); bpy.context.view_layer.update(); waffe_nach(M1, f)
        print('TOD Morgenstern bleibt bis Bodenkontakt (Bild %d/%d) in der Hand, legt sich in %d Bildern flach neben die Faust' % (los, n, nf))

INF_H = float('inf')
hieb, nh = BEWEGT['Hieb']; ARM.animation_data.action = hieb
spur_h = []
kopf_lok = Vector((0, 0, (MACE_LEN if omie_mace else 0.92) - 0.14))
for f in range(0, nh + 1):
    sc.frame_set(f); bpy.context.view_layer.update()
    spur_h.append((f, WAFFE.matrix_world @ kopf_lok))
weit_h = max(-e[1].y for e in spur_h)
# Aufschlag des Hiebs: der Hinschlag (Offenbach 18.12., 090da2a976), erstes örtliches Höchstmaß >= 90 % der größten Weite
# (nicht der Rückschwung bei ~0,63 s, dessen hohe Spitze kerbe_930 Regel 21 bricht)
best = None
for i, (f, kp) in enumerate(spur_h):
    nach = -spur_h[i + 1][1].y if i + 1 < len(spur_h) else -INF_H
    if -kp.y >= 0.9 * weit_h and -kp.y >= nach:
        best = (f, kp)
        break
f_auf, kp = best
HIEB = [round(math.hypot(kp.x, kp.y), 3), round(f_auf / FPS, 3), round(-math.degrees(math.atan2(kp.x, -kp.y)), 1), round(kp.z, 2)]
print('HIEB Aufschlag Bild %d (%.2f s von %.2f s): Kopf %.2f m vor, %.0f Grad, %.2f m hoch' % (f_auf, f_auf / FPS, nh / FPS, HIEB[0], -HIEB[2], HIEB[3]))

pr_, npr = BEWEGT['Prankenhieb']; ARM.animation_data.action = pr_
spur_ = []
for f in range(0, npr + 1):
    sc.frame_set(f); bpy.context.view_layer.update()
    spur_.append((f, AW @ PB['middle_01_l'].matrix.translation))
f_auf, kp = max(spur_, key=lambda e: -e[1].y)
PRANKE = [round(math.hypot(kp.x, kp.y), 3), round(f_auf / FPS, 3), round(-math.degrees(math.atan2(kp.x, -kp.y)), 1), round(kp.z, 2)]
print('PRANKE Aufschlag Bild %d (%.2f s von %.2f s): Pranke %.2f m vor, %.0f Grad, %.2f m hoch' % (f_auf, f_auf / FPS, npr / FPS, PRANKE[0], -PRANKE[2], PRANKE[3]))

ARM.animation_data.action = STEHEN; sc.frame_set(0); bpy.context.view_layer.update()


# ---------------------------------------------------------------- (7b) Mehrknochen-Fellkette (3x4 Knochen) & Todeslage auf Koerper + Boden
def baue_und_animiere_umhang(kern_obj, extra_obj, extra_v_idx, body_objs, clearance=0.030, floor_z=0.028, rim_extra=0.125):
    orig_pose = ARM.data.pose_position
    ARM.data.pose_position = 'REST'
    bpy.context.view_layer.update()
    Vk = welt(kern_obj)
    Ve = welt(extra_obj) if extra_obj is not None else None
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
        hw = max(float(np.abs(xs).max()), 0.16)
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

    re_cnt = 0
    if extra_obj is not None and extra_v_idx:
        for gn in ['spine_03'] + umhang_bones:
            gruppe(extra_obj, gn)
        all_gs = list(extra_obj.vertex_groups)
        for vi in sorted(extra_v_idx):
            for g in all_gs:
                g.remove([vi])
            ws = _cape_w(Ve[vi])
            max_inf = max(max_inf, len(ws))
            for gn, wt in ws.items():
                extra_obj.vertex_groups[gn].add([vi], wt, 'REPLACE')
            re_cnt += 1
    print('UMHANG_RIG %s: z=%.2f..%.2f bones=%d karten_verts=%d max_inf=%d' % (kern_obj.name, z_bot, z_top, len(umhang_bones), re_cnt, max_inf))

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

    def _req_z(bp, px, py, r_p=0.072):
        if len(bp) == 0:
            return floor_z
        dx = bp[:, 0] - px; dy = bp[:, 1] - py
        m = (dx * dx + dy * dy) <= (r_p * r_p)
        if m.any():
            return max(float(bp[m, 2].max()) + clearance, floor_z)
        return floor_z

    for nm, (ac, n_fr) in BEWEGT.items():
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
                    d_h = (back_fl + side_ax * (out_s * 0.08 * fall_w)).normalized() if fall_w > 0.05 else back_fl.copy()

                    # Direkte Hoehenprojektion auf echte Koerperoberflaeche + Boden (kein Aufbaeumen ueber den Ruecken!)
                    need_sin = -0.58 if out_s != 0.0 else -0.50
                    if seg == 0 and out_s == 0.0:
                        need_sin = -0.32
                    for s_f in (0.30, 0.55, 0.80, 1.0):
                        dist_s = max(seg_l * s_f, 0.05)
                        px = h_w.x + d_h.x * dist_s
                        py = h_w.y + d_h.y * dist_s
                        if out_s == 0.0:
                            z_req = _req_z(bp, px, py, 0.105)
                            for off_m in (-0.10, 0.10):
                                z_req = max(z_req, _req_z(bp, px + side_ax.x * off_m, py + side_ax.y * off_m, 0.080))
                        else:
                            z_req = _req_z(bp, px, py, 0.080)
                            po_x = px + side_ax.x * (out_s * rim_extra * 0.72)
                            po_y = py + side_ax.y * (out_s * rim_extra * 0.72)
                            z_req = max(z_req, _req_z(bp, po_x, po_y, 0.065) - 0.010)
                        need_sin = max(need_sin, (z_req - h_w.z) / dist_s)
                    # Feiner oberer Deckel: vermeidet Buckel-Woelbung und haelt den Guertel sauber bedeckt
                    hi_cap = 0.16 if seg == 0 else 0.22
                    sin_p = max(-0.56, min(hi_cap, need_sin))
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
                clip_end = sum(1 for p in vu if p[2] < _req_z(bp, float(p[0]), float(p[1]), 0.060) - (clearance - 0.012))
        print('TOD_UMHANG %s Ende (f=%d): min_z=%.3f m max_z=%.3f m clip=%d (Boden=%.3f m)' % (kern_obj.name, n_fr, min_z_end, max_z_end, clip_end, floor_z))

    ARM.animation_data.action = STEHEN
    sc.frame_set(0); bpy.context.view_layer.update()


KROGG_BODY_OBJS = [o for o in T.values()] + [KOPF]
baue_und_animiere_umhang(um, fur_cards, FC_CAPE_V_IDX, KROGG_BODY_OBJS, clearance=0.030, floor_z=0.036, rim_extra=0.120)

# ---------------------------------------------------------------- (8) Ausgabe
info = {'hoehe': round(scheitel(), 3), 'quellen': sorted(set(QUELLEN)),
        'lizenz': 'Quaternius CC0 1.0 (All_Male, Superhero, Hair, Fantasy Props, UAL), Omie CC0 (sm_mace.obj), Janpec Animal Pack Deluxe gekauft (Bear_Rig.fbx)',
        'masse': {'kopf_breite_m': round(float(np.ptp(welt(KOPF)[:, 0])), 3), 'hand_r_m': round(float((KN['hand_r'] - KN['lowerarm_r']).length * s_), 3)},
        'spiel': {'weg': WEG, 'fps': FPS, 'hieb': HIEB, 'pranke': PRANKE}}
info['ecken'] = sum(len(o.data.vertices) for o in bpy.data.objects if o.type == 'MESH')
info['dreiecke'] = sum(len(o.data.polygons) for o in bpy.data.objects if o.type == 'MESH')
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, 'krogg-gestalt.glb'), export_format='GLB', export_animations=True,
                          export_animation_mode='ACTIONS', export_skins=True, export_apply=False, export_yup=True,
                          export_image_format='AUTO', export_vertex_color='ACTIVE', export_all_vertex_colors=False)
if os.environ.get('BLEND'):
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, 'krogg-gestalt.blend'))
json.dump(info, open(os.path.join(OUT, 'krogg-gestalt-info.json'), 'w'), indent=1, ensure_ascii=False)
print('FERTIG', json.dumps({k: v for k, v in info.items() if k != 'spiel'}, ensure_ascii=False))

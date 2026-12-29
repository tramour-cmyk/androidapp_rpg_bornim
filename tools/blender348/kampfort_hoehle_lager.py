"""Build playable cave combat arena 'hoehle:lager' (Krogg camp) for kampfort_hoehle.py.

Based on approved Muster Lager R5 (wand/nische/felsmassen/uebergang wand-boden/R4 randrequisiten)
with ALL 5 Bello fixes (29.12., 10:20) built directly into the playable branch:
  1. FLOOR IN COMBAT LANE & FOREGROUND (max 40 mm, y=0 intact):
     - ~46 beveled, fractured limestone flagstones/slabs right across the middle and foreground
       (between hero and bottom edge!), plus outer transition slabs & rock rubble chips wedged
       into recessed joints so campfire & standing torch graze crisp slab bevels and cracks.
     - Crisp Voronoi fracture joints (d2 - d1) in floor vertex colors + seamless gritty cracked
       hoehlengrund.png embedded in 'erde' (NO polka dots, NO muddy blurry blotches!).
     - Surface names strictly 'erde' and 'feldstein' (no custom rock material!).
  2. NO SHARD PUDDLES:
     - Zero 'teichwasser' polygon discs or deep sharp holes — replaced by 3 soft, flat, matte
       damp dark-earth seepage patches with faint moss whispers.
  3. BRIGHTER FOREGROUND:
     - Lifted natural stone/earth value in foreground slabs & floor vertex colors (0 new lamps!).
  4. KISTEN CUT-SLOT:
     - Rear barrel shifted slightly to (7.00, -1.52) so hoehlenlicht.json cleanly copies the
       two stacked crates at mitte=[7.37, 0.72, -0.14], r=1.00 without clipping barrel/sacks.
     - Campfire stays at EXACT original (2.6, -4.9) so eingang, halle & lager all cut cleanly.
  5. SELF-CONTAINED:
     - Generates all 10 procedural prop textures + hoehlengrund.png inside <OUT>/tex_lager
       using only numpy + PIL (zero CC0/Kaufmodell dependency, zero clobbering of <OUT>/tex!).
"""
import json
import math
import numpy as np
import os
import random
import sys
if "--only-tex" not in sys.argv:
    import bmesh
    import bpy
    from mathutils import Matrix, Vector
try:
    from PIL import Image, ImageDraw, ImageFilter
    _HAS_PIL = True
except ImportError:
    _HAS_PIL = False

FIRE_POS_A = 2.70
FIRE_POS_B = -3.60

# Flat damp seepage patches (NO polygon puddle water!) — soft dark earth + subtle moss rim
DAMP_SPOTS = [
    (0.65, 3.35, 0.88, 0.64),    # front-right seepage beneath drip-line
    (0.35, -3.75, 0.82, 0.58),   # left drip-line near campfire/ledges
    (4.55, 1.85, 0.72, 0.52),    # rear-right seepage beneath overhang stalactites
    (-2.85, -3.10, 1.05, 0.78),
    (5.35, -1.55, 0.95, 0.72),
    (-0.90, 4.95, 1.10, 0.80),
]

UV_SCALE = {
    "feldstein": 1.66,
    "erde": 1.40,
    "holz": 0.85,
    "rinde": 0.80,
    "fell": 1.15,
    "stoff": 0.72,
    "sackleinen": 0.58,
    "heu": 0.70,
    "leder": 0.45,
    "eisen": 0.45,
    "knochen": 0.45,
    "glut": 0.65,
}

# ------------------------------------------------------------------ Procedural Textures (100% pure numpy/PIL)
def _tile_noise(h, w, gh, gw, seed):
    rng = np.random.default_rng(seed)
    g = rng.random((gh, gw), dtype=np.float32)
    yy = np.linspace(0, gh, h, endpoint=False)
    xx = np.linspace(0, gw, w, endpoint=False)
    yi = np.floor(yy).astype(np.int32)
    xi = np.floor(xx).astype(np.int32)
    fy = (yy - yi).astype(np.float32)[:, None]
    fx = (xx - xi).astype(np.float32)[None, :]
    uy = fy * fy * (3.0 - 2.0 * fy)
    ux = fx * fx * (3.0 - 2.0 * fx)
    y0, y1 = yi[:, None] % gh, (yi[:, None] + 1) % gh
    x0, x1 = xi[None, :] % gw, (xi[None, :] + 1) % gw
    a = g[y0, x0] * (1.0 - ux) + g[y0, x1] * ux
    b = g[y1, x0] * (1.0 - ux) + g[y1, x1] * ux
    return a * (1.0 - uy) + b * uy


def _fbm_img(h, w, base_gh, base_gw, octaves=4, seed=1):
    val = np.zeros((h, w), dtype=np.float32)
    amp, norm = 0.5, 0.0
    for i in range(octaves):
        s = 1 << i
        val += amp * _tile_noise(h, w, min(h // 2, base_gh * s), min(w // 2, base_gw * s), seed + i * 31)
        norm += amp
        amp *= 0.5
    return val / norm


def _save_rgb(tex_dir, name, arr):
    arr = np.clip(arr, 0.0, 1.0)
    Image.fromarray((arr * 255.0).astype(np.uint8), mode="RGB").save(os.path.join(tex_dir, name + ".png"))


def _build_shaggy_fur(tex_dir, size=1024):
    rng = np.random.default_rng(281202)
    u1 = _fbm_img(size, size, 6, 6, 4, 401)
    u2 = _fbm_img(size, size, 16, 16, 3, 419)
    c0 = np.array([0.11, 0.085, 0.068], np.float32)
    c1 = np.array([0.23, 0.175, 0.135], np.float32)
    under = (c0 + (c1 - c0) * u1[..., None]) * (0.85 + 0.30 * u2[..., None])
    img = Image.fromarray((np.clip(under, 0, 1) * 255).astype(np.uint8), mode="RGB")
    draw = ImageDraw.Draw(img, "RGBA")
    layers = [
        (3400, (16, 38), (11, 20), (34, 24, 18), (64, 46, 33), 185),
        (5200, (12, 30), (6, 12), (56, 40, 29), (104, 77, 54), 175),
        (6400, (10, 26), (2.5, 6.0), (84, 65, 47), (146, 122, 94), 145),
        (2600, (8, 22), (1.4, 3.0), (132, 114, 92), (174, 154, 128), 115),
    ]
    flow_x = _fbm_img(size, size, 4, 4, 2, 503) - 0.5
    flow_y = _fbm_img(size, size, 4, 4, 2, 521) - 0.5
    for count, len_rng, w_rng, col_d, col_h, alpha_max in layers:
        for _ in range(count):
            x0 = float(rng.uniform(0, size))
            y0 = float(rng.uniform(0, size))
            ix, iy = int(x0) % size, int(y0) % size
            ang_flow = np.arctan2(flow_y[iy, ix], flow_x[iy, ix])
            base_ang = ang_flow * 0.48 + 1.25 + float(rng.normal(0.0, 0.72))
            ln = float(rng.uniform(*len_rng))
            wd = float(rng.uniform(*w_rng))
            curl = float(rng.normal(0.0, 0.55))
            tcol = max(0.0, min(1.0, float(rng.random()) * 0.65 + float(u1[iy, ix]) * 0.45))
            cr = int(col_d[0] + (col_h[0] - col_d[0]) * tcol)
            cg = int(col_d[1] + (col_h[1] - col_d[1]) * tcol)
            cb = int(col_d[2] + (col_h[2] - col_d[2]) * tcol)
            al = int(rng.uniform(alpha_max * 0.55, alpha_max))
            pts_l, pts_r = [], []
            for s in range(5):
                u = s / 4.0
                a = base_ang + curl * (u * u)
                px = x0 + np.cos(base_ang) * ln * u * 0.65 + np.cos(a) * ln * u * 0.35
                py = y0 + np.sin(base_ang) * ln * u * 0.65 + np.sin(a) * ln * u * 0.35
                hw = wd * 0.5 * (1.0 - u ** 1.25)
                nx, ny = -np.sin(a), np.cos(a)
                pts_l.append((px + nx * hw, py + ny * hw))
                pts_r.append((px - nx * hw, py - ny * hw))
            poly = pts_l + pts_r[::-1]
            wraps = [(0, 0)]
            xs = [p[0] for p in poly]
            ys = [p[1] for p in poly]
            if min(xs) < 0:
                wraps.append((size, 0))
            elif max(xs) >= size:
                wraps.append((-size, 0))
            if min(ys) < 0:
                wraps.append((0, size))
            elif max(ys) >= size:
                wraps.append((0, -size))
            for ox, oy in wraps:
                draw.polygon([(p[0] + ox, p[1] + oy) for p in poly], fill=(cr, cg, cb, al))
    img = img.filter(ImageFilter.GaussianBlur(radius=0.55))
    arr = np.asarray(img, dtype=np.float32) / 255.0
    micro = (_fbm_img(size, size, 64, 64, 2, 577) - 0.5) * 0.08
    arr = arr * (0.80 + 0.38 * u1)[..., None] + micro[..., None]
    _save_rgb(tex_dir, "fell", arr)


def _build_sackleinen(tex_dir, size=512):
    rng = np.random.default_rng(4042912)
    threads = 64
    warp_thick = rng.uniform(0.76, 1.10, threads).astype(np.float32)
    weft_thick = rng.uniform(0.76, 1.10, threads).astype(np.float32)
    warp_col = rng.uniform(0.88, 1.10, threads).astype(np.float32)
    weft_col = rng.uniform(0.86, 1.10, threads).astype(np.float32)
    warp_jit = rng.uniform(-0.07, 0.07, threads).astype(np.float32)
    weft_jit = rng.uniform(-0.07, 0.07, threads).astype(np.float32)

    yy, xx = np.mgrid[0:size, 0:size].astype(np.float32) / size
    dw = (_fbm_img(size, size, 4, 4, 2, 11) - 0.5) * 0.012
    dh = (_fbm_img(size, size, 4, 4, 2, 29) - 0.5) * 0.012
    gx = ((xx + dw) % 1.0) * threads
    gy = ((yy + dh) % 1.0) * threads
    ix = np.floor(gx).astype(np.int32) % threads
    iy = np.floor(gy).astype(np.int32) % threads
    fx = (gx - np.floor(gx)) - 0.5 + warp_jit[ix]
    fy = (gy - np.floor(gy)) - 0.5 + weft_jit[iy]
    ox = np.clip(1.0 - (fx / np.maximum(warp_thick[ix] * 0.42, 0.05)) ** 2, 0.0, 1.0)
    oy = np.clip(1.0 - (fy / np.maximum(weft_thick[iy] * 0.42, 0.05)) ** 2, 0.0, 1.0)
    over_warp = ((ix + iy) % 2 == 0)
    w_a = 0.58 + 0.42 * (ox ** 0.7) * (0.82 + 0.18 * np.cos(fy * np.pi))
    w_b = 0.58 + 0.42 * (oy ** 0.7) * (0.82 + 0.18 * np.cos(fx * np.pi))
    weave = np.where(over_warp, w_a, w_b)
    strand = np.where(over_warp, warp_col[ix], weft_col[iy])
    fuzz = _fbm_img(size, size, 32, 32, 2, 71)
    stain = _fbm_img(size, size, 3, 3, 3, 97)
    fold_h = _fbm_img(size, size, 6, 6, 2, 131)
    shade = weave * strand * (0.88 + 0.24 * fuzz) * (0.76 + 0.36 * stain) * (0.90 + 0.18 * fold_h)
    warm = 0.96 + 0.08 * _fbm_img(size, size, 5, 5, 2, 163)
    rgb = np.stack([
        (114.0 / 255.0) * shade * warm,
        (96.0 / 255.0) * shade,
        (72.0 / 255.0) * shade * (2.0 - warm) * 0.96,
    ], axis=-1)
    _save_rgb(tex_dir, "sackleinen", rgb)


def _build_hoehlengrund(tex_dir, n=512):
    """Seamless 4.3-inspired cave bedrock, cracked flagstone seams, coarse grit & splitt (NO polka dots!)."""
    rng = np.random.default_rng(43029)

    def rausch(z, blur=0.0):
        a = rng.random((z, z))
        a = np.tile(a, (3, 3))
        im_ = Image.fromarray((a * 255).astype(np.uint8)).resize((3 * n, 3 * n), Image.BICUBIC)
        if blur:
            im_ = im_.filter(ImageFilter.GaussianBlur(blur))
        return np.asarray(im_, np.float32)[n:2 * n, n:2 * n] / 255.0

    def ss_np(a, b, x):
        if a > b:
            t = np.clip((x - b) / max(a - b, 1e-6), 0.0, 1.0)
            return 1.0 - t * t * (3.0 - 2.0 * t)
        t = np.clip((x - a) / max(b - a, 1e-6), 0.0, 1.0)
        return t * t * (3.0 - 2.0 * t)

    # Multi-scale limestone grit + rocky grain (inspired by hoehle.py:890-905)
    g = 0.42 * rausch(9) + 0.30 * rausch(32) + 0.28 * rausch(112)
    # Organic broken limestone fracture network (dark recessed crevices, sparse & varied — NO closed giraffe net!)
    cells = 4
    prng = np.random.default_rng(4377)
    pts = 0.14 + 0.72 * prng.random((cells, cells, 2)).astype(np.float32)
    yy, xx = np.mgrid[0:n, 0:n].astype(np.float32) * cells / n
    wx = (rausch(7, 1.5) - 0.5) * 0.62 + (rausch(21, 1.0) - 0.5) * 0.22
    wy = (rausch(7, 1.5) - 0.5) * 0.62 + (rausch(21, 1.0) - 0.5) * 0.22
    xxw, yyw = xx + wx, yy + wy
    cx, cy = np.floor(xxw).astype(np.int32), np.floor(yyw).astype(np.int32)
    d1 = np.full((n, n), 9.0, np.float32)
    d2 = d1.copy()
    idc = np.zeros((n, n), np.int32)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            gx, gy = cx + dx, cy + dy
            p = pts[gy % cells, gx % cells]
            ddx = (gx + p[..., 0]) - xxw
            ddy = (gy + p[..., 1]) - yyw
            d = np.sqrt(ddx * ddx + ddy * ddy)
            idn = (gy % cells) * cells + (gx % cells)
            m1 = d < d1
            d2 = np.where(m1, d1, np.minimum(d2, d))
            idc = np.where(m1, idn, idc)
            d1 = np.where(m1, d, d1)
    edge = d2 - d1
    # Fade fissures organically so they break up naturally instead of forming a closed tile grid
    crack_mask = ss_np(0.32, 0.68, rausch(5, 2.0)) * (0.45 + 0.55 * ss_np(0.25, 0.70, rausch(11, 1.2)))
    crack = ss_np(0.055, 0.008, edge) * crack_mask
    # Subtle worn slightly brighter bevel edge alongside major dark fissures
    lip = ss_np(0.028, 0.085, edge) * (1.0 - ss_np(0.095, 0.22, edge)) * 0.14 * crack_mask
    stone_vals = prng.uniform(0.86, 1.12, cells * cells).astype(np.float32)
    stone_tint = stone_vals[idc]
    splitt = ss_np(0.68, 0.88, rausch(168)) * 0.24 - ss_np(0.66, 0.86, rausch(196)) * 0.22
    grit = (rausch(256) - 0.5) * 0.12
    # Sharp primary Voronoi rock-plate fractures only (no wavy hair-like lines!)
    v = (0.98 + 0.46 * (g - 0.5) + splitt + grit + lip) * stone_tint * (1.0 - 0.64 * crack)
    # Slightly warmer earthy cave stone tone matching hoehle.py:905 (zero washed-out daylight!)
    rgb = np.stack([v * 0.46, v * 0.40, v * 0.34], axis=-1).clip(0.0, 1.0)
    _save_rgb(tex_dir, "hoehlengrund", rgb)


def generate_lager_textures(tex_dir):
    os.makedirs(tex_dir, exist_ok=True)
    needed = ("holz", "rinde", "fell", "stoff", "sackleinen", "heu", "leder", "eisen", "knochen", "glut", "hoehlengrund")
    if not _HAS_PIL:
        missing = [n for n in needed if not os.path.exists(os.path.join(tex_dir, n + ".png"))]
        if missing:
            raise RuntimeError(f"PIL missing in Blender Python and textures not pre-generated: {missing}. Run 'python kampfort_hoehle_lager.py --only-tex <OUT>' first.")
        print(f"TEX_LAGER: using {len(needed)} pre-generated textures in {tex_dir}")
        return
    N = 512
    yy, xx = np.mgrid[0:N, 0:N].astype(np.float32) / N

    # holz
    grain_warp = _fbm_img(N, N, 4, 2, 4, 11)
    rings = np.sin((xx * 16.0 + grain_warp * 4.2) * 2.0 * np.pi) * 0.5 + 0.5
    fine = _fbm_img(N, N, 8, 28, 3, 19)
    knots = (
        np.exp(-(((xx - 0.32) * 5.5) ** 2 + ((yy - 0.58) * 14.0) ** 2))
        + 0.6 * np.exp(-(((xx - 0.78) * 6.0) ** 2 + ((yy - 0.22) * 12.0) ** 2))
    )
    wood_t = np.clip(0.58 * fine + 0.32 * rings - 0.35 * knots, 0.0, 1.0)
    plank_id = np.floor(xx * 4.0)
    plank_tone = 0.90 + 0.16 * np.sin(plank_id * 3.7 + 0.5)
    seam = np.minimum(np.abs((xx * 4.0) % 1.0), 1.0 - np.abs((xx * 4.0) % 1.0))
    seam_ao = np.clip(seam / 0.026, 0.42, 1.0)
    _save_rgb(tex_dir, "holz", (np.array([0.33, 0.23, 0.15]) + np.array([0.27, 0.22, 0.14]) * wood_t[..., None]) * plank_tone[..., None] * seam_ao[..., None])

    # rinde
    furrow = np.abs(np.sin((xx * 14.0 + _fbm_img(N, N, 6, 6, 4, 27) * 3.8) * 2.0 * np.pi))
    bark_t = np.clip(0.55 * furrow ** 1.4 + 0.45 * _fbm_img(N, N, 12, 12, 4, 33), 0.0, 1.0)
    _save_rgb(tex_dir, "rinde", np.array([0.14, 0.10, 0.07]) + np.array([0.22, 0.15, 0.10]) * bark_t[..., None])

    # fell
    _build_shaggy_fur(tex_dir, 1024)

    # stoff
    twill = np.sin((xx * 96.0 + yy * 96.0) * 2.0 * np.pi) * 0.5 + 0.5
    warp = np.sin(xx * 64.0 * 2.0 * np.pi) * 0.5 + 0.5
    weft = np.sin(yy * 64.0 * 2.0 * np.pi) * 0.5 + 0.5
    st_t = np.clip(0.42 * (0.5 * twill + 0.25 * warp + 0.25 * weft) + 0.58 * _fbm_img(N, N, 6, 6, 4, 61), 0.0, 1.0)
    _save_rgb(tex_dir, "stoff", np.array([0.21, 0.13, 0.11]) + np.array([0.21, 0.13, 0.10]) * st_t[..., None])

    # sackleinen
    _build_sackleinen(tex_dir, 512)

    # heu
    h1 = _fbm_img(N, N, 6, 36, 3, 83)
    h2 = _fbm_img(N, N, 36, 6, 3, 89)
    ang = np.sin((xx * 22.0 + yy * 14.0 + h1 * 2.5) * 2.0 * np.pi) * 0.5 + 0.5
    straw = np.clip(0.4 * h1 + 0.35 * h2 + 0.25 * ang, 0.0, 1.0)
    _save_rgb(tex_dir, "heu", np.array([0.28, 0.22, 0.11]) + np.array([0.34, 0.28, 0.18]) * straw[..., None])

    # leder
    peb = _fbm_img(N, N, 24, 24, 3, 97)
    cre = 1.0 - np.abs(_fbm_img(N, N, 5, 5, 4, 103) * 2.0 - 1.0)
    ld_t = np.clip(0.55 * peb + 0.45 * (cre ** 1.8), 0.0, 1.0)
    _save_rgb(tex_dir, "leder", np.array([0.16, 0.11, 0.08]) + np.array([0.23, 0.16, 0.10]) * ld_t[..., None])

    # eisen
    dimple = _fbm_img(N, N, 14, 14, 3, 113)
    rust = np.clip((_fbm_img(N, N, 6, 6, 4, 127) - 0.56) * 2.6, 0.0, 1.0)
    iron = np.array([0.25, 0.25, 0.27]) + np.array([0.18, 0.17, 0.17]) * dimple[..., None]
    iron = iron * (1.0 - rust[..., None] * 0.55) + np.array([0.40, 0.25, 0.16]) * (rust[..., None] * 0.55)
    _save_rgb(tex_dir, "eisen", iron)

    # knochen
    bone_n = _fbm_img(N, N, 8, 8, 4, 137)
    pores = np.clip((_fbm_img(N, N, 32, 32, 2, 149) - 0.68) * 3.0, 0.0, 1.0)
    bn_t = np.clip(bone_n * 0.85 - pores * 0.35 + 0.15, 0.0, 1.0)
    _save_rgb(tex_dir, "knochen", np.array([0.42, 0.36, 0.27]) + np.array([0.32, 0.31, 0.26]) * bn_t[..., None])

    # glut
    crack = np.abs(_fbm_img(N, N, 12, 12, 4, 163) * 2.0 - 1.0)
    ember = np.clip((0.12 - crack) / 0.12, 0.0, 1.0) ** 1.6
    coal = _fbm_img(N, N, 18, 18, 3, 173) * 0.10 + 0.04
    _save_rgb(tex_dir, "glut", np.stack([coal + ember * 0.82, coal * 0.85 + ember * 0.40, coal * 0.72 + ember * 0.09], axis=-1))

    # hoehlengrund (embedded in material 'erde' — surface name stays 'erde'!)
    _build_hoehlengrund(tex_dir, 512)


# ------------------------------------------------------------------ Math Helpers
def mixc(a, b, t):
    t = max(0.0, min(1.0, t))
    return tuple(x + (y - x) * t for x, y in zip(a, b))


def ss(a, b, x):
    if a > b:
        t = max(0.0, min(1.0, (x - b) / max(a - b, 1e-9)))
        return 1.0 - t * t * (3.0 - 2.0 * t)
    t = max(0.0, min(1.0, (x - a) / max(b - a, 1e-9)))
    return t * t * (3.0 - 2.0 * t)


def h2(x, y, s=0):
    n = math.sin(x * 127.1 + y * 311.7 + s * 74.7) * 43758.5453123
    return n - math.floor(n)


def vnoise(x, y, s=0):
    ix, iy = math.floor(x), math.floor(y)
    fx, fy = x - ix, y - iy
    ux = fx * fx * (3.0 - 2.0 * fx)
    uy = fy * fy * (3.0 - 2.0 * fy)
    a = h2(ix, iy, s) * (1.0 - ux) + h2(ix + 1, iy, s) * ux
    b = h2(ix, iy + 1, s) * (1.0 - ux) + h2(ix + 1, iy + 1, s) * ux
    return a * (1.0 - uy) + b * uy


def fbm(x, y, s=0, octs=4):
    val, amp, norm, freq = 0.0, 0.5, 0.0, 1.0
    for i in range(octs):
        val += amp * vnoise(x * freq, y * freq, s + i * 17)
        norm += amp
        amp *= 0.5
        freq *= 2.07
    return val / norm


def ridged_fbm(x, y, s=0, octs=4):
    val, amp, norm, freq = 0.0, 0.5, 0.0, 1.0
    for i in range(octs):
        r = 1.0 - abs(vnoise(x * freq, y * freq, s + i * 23) * 2.0 - 1.0)
        val += amp * r * r
        norm += amp
        amp *= 0.52
        freq *= 2.13
    return val / norm


def voronoi_ab(a, b, cell_m=0.88, seed=307):
    """Organic irregular Voronoi flagstones in arena coords (returns d1, d2, cell_id, local_edge)."""
    wa = a + 0.22 * (fbm(a * 0.9, b * 0.9, seed + 11, 2) - 0.5)
    wb = b + 0.22 * (fbm(a * 0.9 + 3.1, b * 0.9, seed + 29, 2) - 0.5)
    gx, gy = wa / cell_m, wb / cell_m
    ix, iy = math.floor(gx), math.floor(gy)
    d1, d2, cid = 9.0, 9.0, 0
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            cx, cy = ix + dx, iy + dy
            px = cx + 0.16 + 0.68 * h2(cx, cy, seed + 1)
            py = cy + 0.16 + 0.68 * h2(cx, cy, seed + 2)
            d = math.hypot(gx - px, gy - py)
            if d < d1:
                d2 = d1
                d1 = d
                cid = int((cx * 73856093) ^ (cy * 19349663)) & 0xFFFF
            elif d < d2:
                d2 = d
    return d1, d2, cid, d2 - d1


def fight(a, b, z=0.0):
    # Blender +X=a (toward enemies), -Y=b (right), +Z=up -> export_yup Godot (a, z, b)
    return Vector((a, -b, z))


# ------------------------------------------------------------------ Mesh Builder
class MeshBuf:
    def __init__(self, name):
        self.name = name
        self.V, self.F, self.C, self.UV, self.M, self.S, self.T = [], [], [], [], [], [], []
        self._cur_m = "feldstein"
        self._cur_t = "wand"

    def proj_uv(self, p, n, m):
        s = UV_SCALE.get(m, 1.0)
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        if az >= ax and az >= ay:
            return (p.x / s, p.y / s)
        if ax >= ay:
            return (p.y / s, p.z / s)
        return (p.x / s, p.z / s)

    def add_face(self, pts, col_fn, uvs=None, smooth=False, alpha=1.0, mat=None, tag=None):
        if len(pts) < 3:
            return
        m = mat or self._cur_m
        t = tag or self._cur_t
        nrm = (pts[1] - pts[0]).cross(pts[-1] - pts[0])
        if nrm.length < 1e-9:
            return
        nrm.normalize()
        n0 = len(self.V)
        self.V.extend(pts)
        self.F.append(tuple(range(n0, n0 + len(pts))))
        if callable(col_fn):
            cols = []
            for p in pts:
                c = col_fn(p, nrm)
                cols.append((c[0], c[1], c[2], c[3] if len(c) == 4 else alpha))
            self.C.append(cols)
        else:
            ca = col_fn[3] if len(col_fn) == 4 else alpha
            self.C.append([(col_fn[0], col_fn[1], col_fn[2], ca)] * len(pts))
        self.UV.append(uvs if uvs is not None else [self.proj_uv(p, nrm, m) for p in pts])
        self.M.append(m)
        self.S.append(smooth)
        self.T.append(t)

    def add_grid(self, rows, col_fn, smooth=True, alpha=1.0, mat=None, tag=None, u_scale=None, v_scale=None, closed_u=False, flip=False):
        m = mat or self._cur_m
        t = tag or self._cur_t
        nr, nc = len(rows), len(rows[0])
        n0 = len(self.V)
        norms = [[Vector((0, 0, 1)) for _ in range(nc)] for _ in range(nr)]
        for i in range(nr):
            for j in range(nc):
                jl = (j - 1) % nc if closed_u else max(0, j - 1)
                jr = (j + 1) % nc if closed_u else min(nc - 1, j + 1)
                il, ir = max(0, i - 1), min(nr - 1, i + 1)
                du = rows[i][jr] - rows[i][jl]
                dv = rows[ir][j] - rows[il][j]
                nv = du.cross(dv)
                if flip:
                    nv = -nv
                norms[i][j] = nv.normalized() if nv.length > 1e-8 else Vector((0, 0, 1))
                self.V.append(rows[i][j])
        c_cache = [[None] * nc for _ in range(nr)]
        for i in range(nr):
            for j in range(nc):
                if callable(col_fn):
                    c = col_fn(rows[i][j], norms[i][j])
                    c_cache[i][j] = (c[0], c[1], c[2], c[3] if len(c) == 4 else alpha)
                else:
                    c_cache[i][j] = (col_fn[0], col_fn[1], col_fn[2], col_fn[3] if len(col_fn) == 4 else alpha)
        j_end = nc if closed_u else nc - 1
        for i in range(nr - 1):
            for j in range(j_end):
                jn = (j + 1) % nc
                a = n0 + i * nc + j
                b = n0 + i * nc + jn
                c = n0 + (i + 1) * nc + jn
                d = n0 + (i + 1) * nc + j
                idx_quad = (a, d, c, b) if flip else (a, b, c, d)
                pts_q = (rows[i][j], rows[i + 1][j], rows[i + 1][jn], rows[i][jn]) if flip else (rows[i][j], rows[i][jn], rows[i + 1][jn], rows[i + 1][j])
                cols_q = [c_cache[i][j], c_cache[i + 1][j], c_cache[i + 1][jn], c_cache[i][jn]] if flip else [c_cache[i][j], c_cache[i][jn], c_cache[i + 1][jn], c_cache[i + 1][j]]
                nrm = (pts_q[1] - pts_q[0]).cross(pts_q[3] - pts_q[0])
                nrm = nrm.normalized() if nrm.length > 1e-9 else Vector((0, 0, 1))
                if u_scale is not None and v_scale is not None:
                    u0, u1 = (j / j_end) * u_scale, ((j + 1) / j_end) * u_scale
                    v0, v1 = (i / (nr - 1)) * v_scale, ((i + 1) / (nr - 1)) * v_scale
                    uvs = [(u0, v0), (u0, v1), (u1, v1), (u1, v0)] if flip else [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]
                else:
                    uvs = [self.proj_uv(p, nrm, m) for p in pts_q]
                self.F.append(idx_quad)
                self.C.append(cols_q)
                self.UV.append(uvs)
                self.M.append(m)
                self.S.append(smooth)
                self.T.append(t)

    def add_bmesh(self, bm, col_fn, mat=None, tag=None, smooth=False, alpha=1.0):
        m = mat or self._cur_m
        t = tag or self._cur_t
        bm.verts.ensure_lookup_table()
        bm.faces.ensure_lookup_table()
        bm.verts.index_update()
        bm.faces.index_update()
        bm.normal_update()
        vmap = {}
        for v in bm.verts:
            vmap[v.index] = len(self.V)
            self.V.append(v.co.copy())
        for f in bm.faces:
            if len(f.verts) < 3:
                continue
            self.F.append(tuple(vmap[v.index] for v in f.verts))
            cols, uvs = [], []
            for lp in f.loops:
                p = lp.vert.co
                n = lp.vert.normal if smooth else f.normal
                if callable(col_fn):
                    c = col_fn(p, n)
                    cols.append((c[0], c[1], c[2], c[3] if len(c) == 4 else alpha))
                else:
                    cols.append((col_fn[0], col_fn[1], col_fn[2], col_fn[3] if len(col_fn) == 4 else alpha))
                uvs.append(self.proj_uv(p, f.normal, m))
            self.C.append(cols)
            self.UV.append(uvs)
            self.M.append(m)
            self.S.append(smooth)
            self.T.append(t)
        bm.free()

    def build_object(self, mat_cache):
        me = bpy.data.meshes.new(self.name)
        me.from_pydata([tuple(v) for v in self.V], [], self.F)
        used = sorted(set(self.M))
        idx = {n: i for i, n in enumerate(used)}
        for n in used:
            me.materials.append(mat_cache[n])
        ca = me.color_attributes.new("albedo", "FLOAT_COLOR", "CORNER")
        uv = me.uv_layers.new(name="UVMap")
        for fi, poly in enumerate(me.polygons):
            poly.material_index = idx[self.M[fi]]
            poly.use_smooth = self.S[fi]
            cols = self.C[fi]
            uvs = self.UV[fi]
            for j, li in enumerate(poly.loop_indices):
                ca.data[li].color = cols[j]
                uv.data[li].uv = uvs[j]
        me.validate(verbose=False)
        me.update()
        ob = bpy.data.objects.new(self.name, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob


def make_materials(tex_dir):
    """100% matte materials.
    - 'erde' embeds our crisp cracked/gritty hoehlengrund.png (NO polka dots, surface name stays 'erde'!).
    - 'feldstein' carries NO embedded rock texture (uses hoehle_fels.json kampf_wand triplanar limestone).
    """
    mats = {}
    all_names = [
        "erde", "feldstein",
        "holz", "rinde", "fell", "stoff",
        "sackleinen", "heu", "leder", "eisen", "knochen", "glut",
    ]
    for name in all_names:
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        nt = m.node_tree
        bsdf = nt.nodes["Principled BSDF"]
        bsdf.inputs["Roughness"].default_value = 1.0
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.0
        bsdf.inputs["Metallic"].default_value = 0.0
        if name == "erde":
            tpath = os.path.join(tex_dir, "hoehlengrund.png")
            if os.path.exists(tpath):
                img = bpy.data.images.load(tpath, check_existing=True)
                tn = nt.nodes.new("ShaderNodeTexImage")
                tn.image = img
                nt.links.new(tn.outputs["Color"], bsdf.inputs["Base Color"])
        elif name == "feldstein":
            bsdf.inputs["Base Color"].default_value = (0.48, 0.45, 0.40, 1.0)
        else:
            tpath = os.path.join(tex_dir, name + ".png")
            if os.path.exists(tpath):
                img = bpy.data.images.load(tpath, check_existing=True)
                tn = nt.nodes.new("ShaderNodeTexImage")
                tn.image = img
                nt.links.new(tn.outputs["Color"], bsdf.inputs["Base Color"])
        mats[name] = m
    return mats


# ------------------------------------------------------------------ Shared Primitives
def make_oriented_basis(ax):
    ax = ax.normalized()
    up = Vector((0, 0, 1)) if abs(ax.z) < 0.92 else Vector((1, 0, 0))
    u = ax.cross(up).normalized()
    v = ax.cross(u).normalized()
    return u, v, ax


def add_tube(buf, p0, p1, r0, r1, segs, col_fn, mat, tag, rings=2, wobble=0.0, seed=0, cap0=True, cap1=True, smooth=True):
    u, v, _ = make_oriented_basis(p1 - p0)
    rows = []
    for i in range(rings + 1):
        t = i / rings
        c = p0.lerp(p1, t)
        rr = r0 * (1.0 - t) + r1 * t
        ring = []
        for k in range(segs):
            ang = 2.0 * math.pi * k / segs
            w = 1.0 + wobble * (h2(k * 1.7 + seed, i * 2.3 + seed, seed) - 0.5)
            ring.append(c + (u * math.cos(ang) + v * math.sin(ang)) * (rr * w))
        rows.append(ring)
    buf.add_grid(rows, col_fn, smooth=smooth, mat=mat, tag=tag, closed_u=True,
                 u_scale=max(1.0, 2 * math.pi * (r0 + r1) * 0.5 / UV_SCALE.get(mat, 1.0)),
                 v_scale=max(0.5, (p1 - p0).length / UV_SCALE.get(mat, 1.0)))
    if cap0:
        buf.add_face(list(reversed(rows[0])), col_fn, smooth=False, mat=mat, tag=tag)
    if cap1:
        buf.add_face(rows[-1], col_fn, smooth=False, mat=mat, tag=tag)


def add_beveled_box(buf, center, sx, sy, sz, rot_z=0.0, bevel=0.012, col_fn=(1, 1, 1), mat="holz", tag="prop", rot_euler=None, smooth=False, alpha=1.0):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.transform(bm, matrix=Matrix.Diagonal((sx, sy, sz, 1.0)), verts=bm.verts)
    if bevel > 0.0:
        bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bevel, segments=1, affect="EDGES", clamp_overlap=True)
    if rot_euler is not None:
        R = Matrix.Rotation(rot_euler[2], 4, "Z") @ Matrix.Rotation(rot_euler[1], 4, "Y") @ Matrix.Rotation(rot_euler[0], 4, "X")
    else:
        R = Matrix.Rotation(rot_z, 4, "Z")
    bmesh.ops.transform(bm, matrix=Matrix.Translation(center) @ R, verts=bm.verts)
    buf.add_bmesh(bm, col_fn, mat=mat, tag=tag, smooth=smooth, alpha=alpha)


def add_faceted_rock(buf, center, rx, ry, rz, seed=0, rot_z=0.0, sub=2, flat_bottom=0.30, col_fn=None, alpha=0.0, tag="stein"):
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1.0)
    rl = random.Random(seed * 97 + 13)
    planes = [(Vector((rl.uniform(-1, 1), rl.uniform(-1, 1), rl.uniform(-0.4, 1.0))).normalized(), rl.uniform(0.68, 0.90)) for _ in range(5)]
    ca, sa = math.cos(rot_z), math.sin(rot_z)
    for v in bm.verts:
        p = v.co.copy()
        for n, d in planes:
            dot = p.dot(n)
            if dot > d:
                p -= n * (dot - d) * 0.72
        k = 1.0 + 0.22 * (ridged_fbm(p.x * 1.4 + seed * 3.1, p.y * 1.4 + p.z * 1.6, seed, 3) - 0.5)
        x, y, z = p.x * rx * k, p.y * ry * k, p.z * rz * k
        if z < -rz * flat_bottom:
            z = -rz * flat_bottom - 0.14 * (z + rz * flat_bottom)
        v.co = center + Vector((x * ca - y * sa, x * sa + y * ca, z))
    buf.add_bmesh(bm, col_fn, mat="feldstein", tag=tag, smooth=False, alpha=alpha)


def add_flagstone_plate(buf, a, b, rx, ry, height_above, sink_depth, rot_z=0.0, tilt_a=0.0, tilt_b=0.0, seed=0, col_fn=None, rim_col_fn=None, alpha=0.0, tag="platte", segs=8):
    """Crisp organic beveled flat-topped stone flagstone sunk into the floor.
    - Side & chamfer faces are strictly flat-shaded (smooth=False) so grazing fire/torch light
      catches unmistakable stone edges, fissures & reliefs!
    - Uses 'feldstein' with alpha=0.0 (kleine Stuecke scale in hoehlenlicht.gd!).
    """
    rl = random.Random(seed * 71 + 19)
    base_z = boden_z(a, b)
    R = Matrix.Rotation(rot_z, 3, "Z") @ Matrix.Rotation(tilt_a, 3, "Y") @ Matrix.Rotation(tilt_b, 3, "X")
    # Strictly keep exposed combat-lane plate tops <= +0.014 m so selection rings & Bodenschatten (y=0.020 m) NEVER clip!
    in_lane = (abs(a) < 4.15 and abs(b) < 2.65)
    h_top = min(0.020, height_above) if in_lane else height_above
    c_pos = fight(a, b, base_z)
    ring_bot, ring_mid, ring_top = [], [], []
    for k in range(segs):
        ang = 2.0 * math.pi * k / segs + rl.uniform(-0.24, 0.24)
        crag = rl.uniform(0.70, 1.24)
        lx = math.cos(ang) * rx * crag
        ly = math.sin(ang) * ry * crag
        dz = rl.uniform(-0.004, 0.003) if in_lane else rl.uniform(-0.009, 0.009)
        p_bot = c_pos + R @ Vector((lx * 1.12, ly * 1.12, -sink_depth))
        p_mid = c_pos + R @ Vector((lx * 1.00, ly * 1.00, h_top * 0.42 + dz))
        p_top = c_pos + R @ Vector((lx * 0.85, ly * 0.85, h_top + dz))
        if abs(p_mid.x) < 4.35 and abs(p_mid.y) < 2.85:
            p_mid.z = min(0.011, p_mid.z)
        if abs(p_top.x) < 4.35 and abs(p_top.y) < 2.85:
            p_top.z = min(0.014, p_top.z)
        ring_bot.append(p_bot)
        ring_mid.append(p_mid)
        ring_top.append(p_top)
    side_cfn = rim_col_fn or col_fn
    for k in range(segs):
        kn = (k + 1) % segs
        buf.add_face([ring_bot[k], ring_bot[kn], ring_mid[kn], ring_mid[k]], side_cfn, smooth=False, alpha=alpha, mat="feldstein", tag=tag)
        buf.add_face([ring_mid[k], ring_mid[kn], ring_top[kn], ring_top[k]], side_cfn, smooth=False, alpha=alpha, mat="feldstein", tag=tag)
    top_c = c_pos + R @ Vector((0, 0, h_top + (0.002 if in_lane else 0.005)))
    if abs(top_c.x) < 4.35 and abs(top_c.y) < 2.85:
        top_c.z = min(0.014, top_c.z)
    for k in range(segs):
        kn = (k + 1) % segs
        buf.add_face([ring_top[k], ring_top[kn], top_c], col_fn, smooth=False, alpha=alpha, mat="feldstein", tag=tag)


def add_wall_block(buf, ang, z_bot, z_top, width_m, depth_out, tilt=0.0, seed=0, col_fn=None, alpha=1.0, tag="wandblock"):
    rl = random.Random(seed * 131 + 7)
    r_shell = shell_r(ang)
    extra_back = 0.58 if (-39.0 < math.degrees(ang) < -19.0) else 0.30
    p_base = Vector((math.cos(ang) * (r_shell + extra_back), -math.sin(ang) * (r_shell + extra_back), 0.5 * (z_bot + z_top)))
    rad_in = Vector((-math.cos(ang), math.sin(ang), 0.0))
    tan = Vector((-rad_in.y, rad_in.x, 0.0))
    up = Vector((0, 0, 1))
    rx = width_m * 0.56
    ry = 0.85 + depth_out * 0.85
    rz = (z_top - z_bot) * 0.58
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    planes = [
        (Vector((rl.uniform(-1, 1), rl.uniform(-0.8, 1.0), rl.uniform(-0.8, 1.0))).normalized(), rl.uniform(0.62, 0.86))
        for _ in range(7)
    ]
    rot_m = Matrix((
        (tan.x, rad_in.x, up.x, 0),
        (tan.y, rad_in.y, up.y, 0),
        (tan.z, rad_in.z, up.z, 0),
        (0, 0, 0, 1),
    ))
    tilt_m = Matrix.Rotation(tilt, 4, "Y") @ Matrix.Rotation(rl.uniform(-0.22, 0.22), 4, "Z") @ Matrix.Rotation(rl.uniform(-0.14, 0.14), 4, "X")
    for v in bm.verts:
        p = v.co.copy()
        for n, d in planes:
            dot = p.dot(n)
            if dot > d:
                p -= n * (dot - d) * 0.78
        strata_k = 1.0 + 0.14 * math.sin(p.z * 5.2 + seed * 0.7)
        crag = 1.0 + 0.26 * (ridged_fbm(p.x * 1.6 + seed * 2.1, p.z * 1.9 + p.y * 1.3, seed, 3) - 0.45)
        wx = p.x * rx * crag * strata_k
        wy = p.y * ry * crag
        wz = p.z * rz * (0.94 + 0.14 * crag)
        v.co = p_base + (rot_m @ tilt_m @ Vector((wx, wy, wz))) + rad_in * (depth_out * 0.28)
    buf.add_bmesh(bm, col_fn, mat="feldstein", tag=tag, smooth=True, alpha=alpha)


def add_pebble_chip(buf, center, rx, ry, rz, seed=0, rot_z=0.0, col_fn=None, alpha=0.0, tag="geroell"):
    rl = random.Random(seed * 53 + 7)
    segs = 5
    ca, sa = math.cos(rot_z), math.sin(rot_z)
    ring_bot, ring_top = [], []
    for k in range(segs):
        ang = 2.0 * math.pi * k / segs + rl.uniform(-0.18, 0.18)
        rr = rl.uniform(0.76, 1.16)
        bx = math.cos(ang) * rx * rr
        by = math.sin(ang) * ry * rr
        tx = bx * rl.uniform(0.42, 0.68)
        ty = by * rl.uniform(0.42, 0.68)
        tz = rz * rl.uniform(0.78, 1.18)
        ring_bot.append(center + Vector((bx * ca - by * sa, bx * sa + by * ca, -rz * 0.42)))
        ring_top.append(center + Vector((tx * ca - ty * sa, tx * sa + ty * ca, tz)))
    for k in range(segs):
        kn = (k + 1) % segs
        buf.add_face([ring_bot[k], ring_bot[kn], ring_top[kn], ring_top[k]], col_fn, smooth=False, alpha=alpha, mat="feldstein", tag=tag)
    buf.add_face(ring_top, col_fn, smooth=False, alpha=alpha, mat="feldstein", tag=tag)


def add_rock_slab_ledge(buf, center_a, center_b, z_bot, z_top, len_a, len_b, rot_z=0.0, seed=0, col_fn=None, alpha=1.0, tag="stufe"):
    ca, sa = math.cos(rot_z), math.sin(rot_z)
    segs = 18
    rings_z = [0.0, 0.55, 0.88, 1.0]
    rad_scale = [1.08, 1.02, 1.04, 0.96]
    rows = []
    for ri, (tz, rs) in enumerate(zip(rings_z, rad_scale)):
        zz = z_bot + (z_top - z_bot) * tz
        ring = []
        for k in range(segs):
            ang = 2.0 * math.pi * k / segs
            crag = 0.88 + 0.16 * math.cos(ang * 3.0 + seed * 1.1) + 0.09 * math.sin(ang * 5.0 + seed * 2.3)
            crag += 0.09 * (ridged_fbm(math.cos(ang) * 1.6 + seed, math.sin(ang) * 1.6 + tz, seed, 2) - 0.4)
            lx = math.cos(ang) * len_a * 0.5 * crag * rs
            ly = math.sin(ang) * len_b * 0.5 * crag * rs
            rx = lx * ca - ly * sa
            ry = lx * sa + ly * ca
            dz = 0.025 * (fbm(rx * 0.7 + seed, ry * 0.7, seed + 5) - 0.5) if ri == len(rings_z) - 1 else 0.0
            ring.append(fight(center_a + rx, center_b + ry, zz + dz))
        rows.append(ring)
    buf.add_grid(rows, col_fn, smooth=False, alpha=alpha, mat="feldstein", tag=tag, closed_u=True, flip=False)
    top_c = fight(center_a, center_b, z_top + 0.015)
    top_r = rows[-1]
    for k in range(segs):
        kn = (k + 1) % segs
        buf.add_face([top_r[k], top_r[kn], top_c], col_fn, smooth=False, alpha=alpha, mat="feldstein", tag=tag)


def add_stalactite_natural(buf, top_anchor, r_top, length, seed=0, col_fn=None, alpha=1.0, tag="tropf", segs=9, rings=6, flare_mul=0.85, root_tuck=0.55):
    rows = []
    lean_x = (h2(seed, 1.3, 5) - 0.5) * length * 0.06
    lean_y = (h2(seed, 2.7, 9) - 0.5) * length * 0.06
    twist_p = h2(seed, 4.1, 13) * 6.28
    for i in range(rings + 1):
        t = i / rings
        if t < 0.14:
            top_blend = ss(0.0, 0.14, t)
            base_flare = (1.0 - root_tuck + root_tuck * top_blend) * (1.0 + flare_mul * 0.90)
        else:
            base_flare = 1.0 + flare_mul * math.exp(-(t - 0.14) * 4.2)
        taper = (1.0 - t * 0.89) ** 0.84
        collar = 1.0 + 0.14 * math.sin(t * math.pi * (3.2 + (seed % 3) * 0.9) + twist_p) * (1.0 - t * 0.50) * ss(0.10, 0.25, t)
        tip_cap = math.sqrt(max(0.05, 1.0 - max(0.0, (t - 0.86) / 0.14) ** 2)) if t > 0.86 else 1.0
        rr = r_top * base_flare * taper * collar * tip_cap
        z = -length * t
        c_off = Vector((lean_x * t * t, lean_y * t * t, z))
        ring = []
        for k in range(segs):
            ang = 2.0 * math.pi * k / segs
            flute = 1.0 + 0.12 * math.cos(ang * (3 + seed % 3) + seed * 0.7 + t * 0.8) + 0.07 * math.sin(ang * 5.0 + t * 3.5 + twist_p)
            ring.append(top_anchor + c_off + Vector((math.cos(ang) * rr * flute, math.sin(ang) * rr * flute, 0.0)))
        rows.append(ring)
    rows.reverse()
    buf.add_grid(rows, col_fn, smooth=True, alpha=alpha, mat="feldstein", tag=tag, closed_u=True)
    tip_r = rows[0]
    tip_c = top_anchor + Vector((lean_x, lean_y, -length - 0.02))
    for k in range(segs):
        kn = (k + 1) % segs
        buf.add_face([tip_r[kn], tip_r[k], tip_c], col_fn, smooth=True, alpha=alpha, mat="feldstein", tag=tag)


def add_stalagmite(buf, base, r_base, height, seed=0, col_fn=None, alpha=0.0, tag="tropf", segs=9, rings=6):
    rows = []
    lean_x = (h2(seed, 1.3, 5) - 0.5) * height * 0.06
    lean_y = (h2(seed, 2.7, 9) - 0.5) * height * 0.06
    for i in range(rings + 1):
        t = i / rings
        base_flare = 1.0 + 0.65 * math.exp(-t * 5.5)
        taper = (1.0 - t * 0.76) ** 0.90
        collar = 1.0 + 0.14 * math.sin(t * math.pi * (3.5 + (seed % 3)) + seed) * (1.0 - t * 0.55)
        tip_cap = math.sqrt(max(0.08, 1.0 - max(0.0, (t - 0.86) / 0.14) ** 2)) if t > 0.86 else 1.0
        rr = r_base * base_flare * taper * collar * tip_cap
        c_off = Vector((lean_x * t * t, lean_y * t * t, height * t))
        ring = []
        for k in range(segs):
            ang = 2.0 * math.pi * k / segs
            flute = 1.0 + 0.11 * math.cos(ang * (4 + seed % 3) + seed * 0.7) + 0.07 * math.sin(ang * 3.0 + t * 4.5 + seed)
            ring.append(base + c_off + Vector((math.cos(ang) * rr * flute, math.sin(ang) * rr * flute, 0.0)))
        rows.append(ring)
    buf.add_grid(rows, col_fn, smooth=True, alpha=alpha, mat="feldstein", tag=tag, closed_u=True)
    buf.add_face(rows[-1], col_fn, smooth=True, alpha=alpha, mat="feldstein", tag=tag)


# ------------------------------------------------------------------ R5 Cavern Shell & Alcove (KEPT 100%!)
HOCH_CAMP = 9.8
HOCH_OUTER = 11.4


def shell_r(ang):
    adeg = math.degrees(ang)
    w_left = ss(-46.0, -78.0, adeg)
    w_right = ss(36.0, 62.0, adeg)
    w_back = max(w_left, w_right)
    r_camp = 9.15 + 0.35 * math.cos(ang * 2.0) + 0.28 * (fbm(math.cos(ang) * 2.0, math.sin(ang) * 2.0, 51, 2) - 0.5)
    r_outer = 16.55 + 0.65 * (fbm(math.cos(ang) * 2.5 + 3.1, math.sin(ang) * 2.5, 52, 2) - 0.5)
    return r_camp * (1.0 - w_back) + r_outer * w_back


def alcove_lintel_z(ang):
    adeg = math.degrees(ang)
    slope = 4.65 - 0.036 * (adeg + 11.0)
    undul = 0.32 * (fbm(adeg * 0.14, 1.7, 63, 3) - 0.5) + 0.14 * math.sin(adeg * 0.55)
    return max(3.55, min(5.05, slope + undul))


def alcove_depth_at(ang, z):
    adeg = math.degrees(ang)
    t_l = ss(-31.5, -14.5, adeg)
    t_r = 1.0 - ss(-3.5, 10.5, adeg)
    env_h = t_l * t_r
    z_lin = alcove_lintel_z(ang)
    env_v = (1.0 - ss(z_lin - 0.90, z_lin + 0.70, z)) * ss(-0.35, 0.30, z)
    d1 = 3.25 * env_h * env_v
    dark1 = env_h * env_v
    fl_env = ss(-73.0, -63.0, adeg) * (1.0 - ss(-56.0, -47.0, adeg)) * (1.0 - ss(3.6, 5.2, z))
    d2 = 1.65 * fl_env
    dark2 = 0.72 * fl_env
    return d1 + d2, min(1.0, dark1 + dark2 * 0.85)


def wall_dist(a, b):
    r = math.hypot(a, b)
    ang = math.atan2(b, a)
    d_alc, _ = alcove_depth_at(ang, 0.4)
    return (shell_r(ang) + d_alc) - r


def wand_punkt(ang, u_h):
    adeg = math.degrees(ang)
    r0 = shell_r(ang)
    w_outer = max(ss(-46.0, -78.0, adeg), ss(36.0, 62.0, adeg))
    z_max = HOCH_CAMP * (1.0 - w_outer) + HOCH_OUTER * w_outer
    z_eff = z_max * (1.0 - (1.0 - u_h) ** 1.62)
    alc_push, _ = alcove_depth_at(ang, z_eff)
    z_lin = alcove_lintel_z(ang)
    butt_l = math.exp(-((adeg + 34.5) / 8.0) ** 2) * 1.15 * (1.0 - ss(0.50, 0.86, u_h))
    butt_r = math.exp(-((adeg - 20.5) / 9.5) ** 2) * 0.95 * (1.0 - ss(0.48, 0.86, u_h))
    in_alc_ang = ss(-27.0, -18.0, adeg) * (1.0 - ss(0.0, 8.0, adeg))
    brow_in = ss(z_lin - 0.35, z_lin + 1.25, z_eff) * 1.85 * (0.18 + 0.82 * in_alc_ang) * (1.0 - ss(0.72, 0.98, u_h))
    z_warp = z_eff + 0.48 * (fbm(math.cos(ang) * 3.0, math.sin(ang) * 3.0, 44, 3) - 0.5)
    strata = (
        0.34 * math.sin(z_warp * 1.38)
        + 0.16 * math.sin(z_warp * 2.95 + 0.8)
        + 0.10 * math.cos(z_warp * 4.9 - 0.5)
    )
    crag = (ridged_fbm(math.cos(ang) * 4.5 + 1.2, z_eff * 0.34 + math.sin(ang) * 2.0, 11, 3) - 0.44) * 0.52
    micro = (fbm(ang * 7.5, z_eff * 0.72, 19, 2) - 0.5) * 0.16
    foot_env = (1.0 - ss(0.0, 0.22, u_h)) ** 1.55
    foot_lobe = 0.65 + 0.55 * fbm(math.cos(ang) * 5.2, math.sin(ang) * 5.2, 77, 3)
    prop_clear = 1.0 - 0.68 * (ss(-44.0, -30.0, adeg) * (1.0 - ss(12.0, 26.0, adeg)))
    foot_in = foot_env * foot_lobe * 1.18 * prop_clear * (1.0 - 0.60 * ss(-28.0, -16.0, adeg) * (1.0 - ss(-2.0, 8.0, adeg)))
    vault_in = ss(0.58, 1.0, u_h) ** 1.22
    push_in = (butt_l + butt_r + brow_in + strata * 0.78 + crag + micro + foot_in) * (1.0 - vault_in)
    r_final = max(7.85, r0 + alc_push - push_in)
    p_wall = fight(r_final * math.cos(ang), r_final * math.sin(ang), z_eff)
    if u_h < 0.02:
        p_wall.z = -0.35
    p_hub = fight(-2.8, 0.0, HOCH_OUTER + 0.85)
    return p_wall.lerp(p_hub, vault_in * 0.95)


# ------------------------------------------------------------------ Floor Relief & Rich Traces (NEW!)
def damp_mask(a, b):
    """Soft flat wet seepage spots (replaces hard-edged puddle glass shards!)."""
    w = 0.0
    for da0, db0, rx, ry in DAMP_SPOTS:
        d = math.hypot((a - da0) / rx, (b - db0) / ry) / (0.80 + 0.35 * fbm(a * 1.2, b * 1.2, 229, 2))
        w = max(w, 0.58 * ss(1.0, 0.25, d))
    wd = wall_dist(a, b)
    w = max(w, 0.72 * ss(2.3, 0.25, wd) * (0.45 + 0.55 * fbm(a * 0.9, b * 0.9, 231, 2)))
    return min(1.0, w)


def steine_ab(a, b):
    _, _, cid, edge = voronoi_ab(a, b, cell_m=0.88, seed=307)
    # Recessed earth joints where edge is tiny, broad flat stone crowns inside!
    plate = ss(0.032, 0.145, edge)
    var = 0.76 + 0.24 * ((cid % 17) / 16.0)
    return plate * var, edge, cid


def flach_mask(a, b):
    return ss(0.0, 1.0, max((abs(a) - 4.15) / 1.35, (abs(b) - 2.65) / 1.35))


def plinth_mask(a, b):
    in_a = ss(5.15, 5.58, a)
    in_b = ss(-6.5, -5.7, b) * (1.0 - ss(1.9, 2.7, b))
    return in_a * in_b


def prop_level_mask(a, b):
    df = math.hypot(a - FIRE_POS_A, b - FIRE_POS_B)
    dk = math.hypot(a + 2.25, b - 2.75)
    dc = math.hypot(a + 2.65, b - 2.35)
    return max(
        1.0 - ss(0.75, 1.25, df),
        1.0 - ss(0.55, 0.95, dk),
        1.0 - ss(0.45, 0.80, dc),
    )


def boden_z(a, b):
    """Floor base mesh height (combat lane strictly inside [-0.016, +0.008] m so beveled
    stone flagstones rising up to +0.022 m keep total lane relief strictly <= 38 mm <= 40 mm!).
    """
    f = flach_mask(a, b)
    st, edge, _ = steine_ab(a, b)
    pm = plinth_mask(a, b)
    lvl = prop_level_mask(a, b)

    # Gentle joint dip underneath slab seams in combat lane (y=0 feet remain solidly grounded!)
    d_hero = math.hypot(a + 2.4, b + 0.9)
    d_merc = math.hypot(a + 2.4, b - 0.9)
    d_krogg = math.hypot(a - 1.9, b)
    stance_calm = 1.0 - 0.55 * max(
        1.0 - ss(0.28, 0.72, d_hero),
        1.0 - ss(0.28, 0.72, d_merc),
        1.0 - ss(0.32, 0.82, d_krogg),
    )
    joint_dip = -0.014 * (1.0 - ss(0.03, 0.14, edge))
    z_combat = (
        0.007 * (fbm(a * 0.82, b * 0.82, 21, 3) - 0.5)
        + joint_dip
        + 0.008 * (st - 0.45)
    ) * stance_calm * (1.0 - 0.75 * lvl) - 0.008 * (1.0 - lvl)

    z_outer = f * (
        0.26 * (fbm(a * 0.40, b * 0.40, 22, 3) - 0.46)
        + 0.12 * (fbm(a * 1.15, b * 1.15, 23, 3) - 0.5)
        + 0.042 * (st - 0.38)
    ) * (1.0 - lvl)

    z_plinth = pm * 0.20
    wd = wall_dist(a, b)
    bank = ss(2.35, -0.35, wd) * (0.48 + 0.42 * fbm(a * 0.58, b * 0.58, 207, 3))
    bank *= (1.0 - 0.58 * pm) * f * (1.0 - lvl)

    z = z_combat + z_outer + z_plinth + bank
    if abs(a) < 4.15 and abs(b) < 2.65:
        z = max(-0.022, min(-0.001, z))
    return z


def auf_boden(a, b, dz=0.0):
    return fight(a, b, boden_z(a, b) + dz)


def path_mask(a, b):
    def seg_dist(px, py, x0, y0, x1, y1):
        vx, vy = x1 - x0, y1 - y0
        l2 = vx * vx + vy * vy
        t = max(0.0, min(1.0, ((px - x0) * vx + (py - y0) * vy) / max(l2, 1e-6)))
        return math.hypot(px - (x0 + t * vx), py - (y0 + t * vy))
    d1 = seg_dist(a, b, -2.4, 0.25, 1.5, -0.15)
    d2 = seg_dist(a, b, 1.5, -0.15, 4.35, -2.15)
    d3 = seg_dist(a, b, 4.35, -2.15, 5.75, -3.45)
    d4 = seg_dist(a, b, 3.2, -0.65, 6.05, -0.35)
    d = min(d1, d2, d3, d4)
    w = 0.55 + 0.14 * (fbm(a * 1.4, b * 1.4, 71, 2) - 0.5)
    core = 1.0 - ss(w * 0.42, w * 1.05, d)
    rim = ss(w * 0.65, w * 1.08, d) * (1.0 - ss(w * 1.15, w * 1.72, d))
    return core, rim


def floor_col_fn(p, n):
    """Crisp Voronoi fracture joints + dusty lifted stone crowns + ash/soot + soft damp seepage (NO puddles!)."""
    a, b = p.x, -p.y
    st, edge, cid = steine_ab(a, b)
    dm = damp_mask(a, b)
    wd = wall_dist(a, b)
    p_core, p_rim = path_mask(a, b)

    # Natural warm earthy cave rock variation & crisp recessed joints (moody, NOT pale daylight!)
    macro = 0.76 + 0.20 * (fbm(a * 0.45, b * 0.45, 25, 3) - 0.5)
    crack_dark = ss(0.02, 0.14, edge)
    warm_k = (cid % 5) / 4.0
    stone_rgb = mixc((0.76, 0.72, 0.67), (0.90, 0.82, 0.72), warm_k)
    joint_rgb = (0.28, 0.24, 0.20)
    c = mixc(joint_rgb, stone_rgb, crack_dark)
    c = (c[0] * macro, c[1] * macro, c[2] * macro)

    # Subtle dusty lip along rock fracture edges
    lip = ss(0.06, 0.14, edge) * (1.0 - ss(0.16, 0.30, edge)) * 0.07
    c = (min(1.0, c[0] + lip), min(1.0, c[1] + lip), min(1.0, c[2] + lip))

    # Trampled path subtly worn darker
    c = mixc(c, (0.50, 0.44, 0.39), p_core * 0.36)
    c = mixc(c, (0.82, 0.76, 0.68), p_rim * 0.12)

    # Flat soft damp dark-earth seepage (matte, NO hard edge, NO glossy shard!)
    c = mixc(c, (0.30, 0.28, 0.27), dm * 0.58)

    # Subtle moss near wall base
    moss_n = ss(0.54, 0.82, fbm(a * 1.8, b * 1.8, 34, 3))
    moss_w = moss_n * max(dm * 0.32, ss(1.75, 0.25, wd) * 0.62) * (1.0 - p_core * 0.85)
    c = mixc(c, (0.30, 0.35, 0.23), min(0.40, moss_w))

    # Campfire ash, soot & charcoal stretched asymmetrically around FIRE_POS (2.70, -3.60)
    da_f = a - FIRE_POS_A
    db_f = b - FIRE_POS_B
    df = math.hypot((da_f - 0.25) * 0.82, (db_f + 0.18) * 0.96)
    ash_n = fbm(a * 2.1, b * 2.1, 88, 3)
    char_core = 1.0 - ss(0.38, 1.02, df - 0.22 * (ash_n - 0.5))
    ash_ring = (1.0 - ss(0.68, 2.30, df - 0.40 * (ash_n - 0.5))) * (1.0 - char_core * 0.65)
    c = mixc(c, (0.50, 0.49, 0.50), ash_ring * 0.72)
    c = mixc(c, (0.14, 0.13, 0.14), char_core * 0.86)

    db = math.hypot((a - 6.58) / 1.5, (b + 3.82) / 1.1)
    bed_ao = 1.0 - 0.24 * (1.0 - ss(0.5, 1.1, db))
    riser = math.exp(-((a - 5.22) / 0.24) ** 2) * ss(-6.6, -5.8, b) * (1.0 - ss(1.9, 2.7, b))
    wall_ao = 1.0 - 0.38 * ss(1.95, 0.05, wd)
    k = bed_ao * (1.0 - 0.24 * riser) * wall_ao
    return (max(0.14, min(1.0, c[0] * k)), max(0.14, min(1.0, c[1] * k)), max(0.14, min(1.0, c[2] * k)))


def rock_col_fn(base_lo=0.58, base_hi=0.95, wall_ao=True, niche_dark=False, moss_base=False):
    def fn(p, n):
        strata = 0.5 + 0.5 * math.sin(p.z * 1.55 + fbm(p.x * 0.28, p.y * 0.28, 31) * 3.1)
        crag = ridged_fbm(p.x * 0.42 + p.z * 0.18, p.y * 0.42 + p.z * 0.26, 17, 3)
        t = 0.38 + 0.26 * max(0.0, n.z) + 0.16 * strata + 0.16 * (crag - 0.42)
        if wall_ao:
            base_dark = ss(0.0, 1.35, p.z) * 0.28 + 0.72
            under_dark = 1.0 - 0.20 * max(0.0, -n.z)
            t *= base_dark * under_dark
        v_dark = 1.0
        if niche_dark:
            ang = math.atan2(-p.y, p.x)
            _, alc_d = alcove_depth_at(ang, p.z)
            r_cur = math.hypot(p.x, -p.y)
            r_mouth = shell_r(ang)
            in_pocket = ss(r_mouth - 0.35, r_mouth + 2.35, r_cur)
            v_dark = 1.0 - 0.68 * alc_d * (0.35 + 0.65 * in_pocket)
            t *= v_dark
        t = max(0.0, min(1.0, t))
        v = base_lo + (base_hi - base_lo) * t
        c = (v * 1.00, v * 0.968, v * 0.98)
        if moss_base:
            mw = ss(0.85, 0.05, p.z) * ss(0.48, 0.78, fbm(p.x * 0.9, p.y * 0.9, 24, 2)) * v_dark
            c = mixc(c, (0.34, 0.41, 0.24), mw * 0.62)
        return c
    return fn


def slab_col_fn(base_lo=0.70, base_hi=0.98, tint=(1.0, 0.96, 0.92), damp=0.0):
    def fn(p, n):
        crag = ridged_fbm(p.x * 0.9 + p.z * 0.4, p.y * 0.9, 17, 2)
        # Bevel sides noticeably lighter when facing upward-ish or darker near soil seam!
        side_ao = 0.58 + 0.42 * max(0.0, n.z)
        v = (base_lo + (base_hi - base_lo) * (0.45 + 0.35 * max(0.0, n.z) + 0.20 * (crag - 0.4))) * side_ao
        v *= (1.0 - 0.32 * damp)
        return (min(1.0, v * tint[0]), min(1.0, v * tint[1]), min(1.0, v * tint[2]))
    return fn


def find_ceiling_anchor_z(shell_pts, a, b, fallback_z=9.4):
    best_z, best_d2 = None, 999.0
    for p in shell_pts:
        if p.z < 5.6:
            continue
        dx, dy = p.x - a, (-p.y) - b
        d2 = dx * dx + dy * dy
        if d2 < best_d2:
            best_d2, best_z = d2, p.z
    if best_z is None or best_d2 > 4.5:
        return fallback_z
    return best_z


def check_wall_holes(buf):
    bad_norm, upper_cnt = 0, 0
    center = fight(-1.5, 0.0, 3.5)
    for fi, f in enumerate(buf.F):
        if buf.T[fi] not in ("wand", "decke"):
            continue
        p0, p1, p2 = buf.V[f[0]], buf.V[f[1]], buf.V[f[2]]
        mid = (p0 + p1 + p2) / 3.0
        if mid.z > 4.5:
            upper_cnt += 1
            n = (p1 - p0).cross(p2 - p0)
            if n.length > 1e-6 and n.dot(center - mid) < -0.25 * n.length * (center - mid).length:
                bad_norm += 1
    print(f"SHELL CHECK: upper_faces={upper_cnt}, inverted_normals={bad_norm}")


# ------------------------------------------------------------------ Build Playable Lager
def build_lager(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    tex_dir = os.path.join(out_dir, "tex_lager")
    generate_lager_textures(tex_dir)

    bpy.ops.wm.read_factory_settings(use_empty=True)
    mats = make_materials(tex_dir)
    buf = MeshBuf("Hoehle")

    # 1. R5 360° WATERTIGHT CAVERN SHELL (KEPT 100%!)
    U_N = 28
    ang_vals = []
    for i in range(72):
        ang_vals.append(math.radians(-65.0 + 120.0 * i / 72.0))
    for i in range(36):
        ang_vals.append(math.radians(55.0 + 240.0 * i / 36.0))
    ang_vals = sorted(((a + math.pi) % (2.0 * math.pi)) - math.pi for a in ang_vals)

    rows = [[wand_punkt(ang, i / (U_N - 1)) for ang in ang_vals] for i in range(U_N)]
    shell_pts = [p for row in rows for p in row]
    buf.add_grid(rows, rock_col_fn(base_lo=0.60, base_hi=0.96, wall_ao=True, niche_dark=True, moss_base=True),
                 smooth=True, alpha=1.0, mat="feldstein", tag="wand", closed_u=True, flip=False)
    top_hub = fight(-2.8, 0.0, HOCH_OUTER + 1.05)
    top_row = rows[-1]
    for j in range(len(ang_vals)):
        jn = (j + 1) % len(ang_vals)
        buf.add_face([top_row[j], top_row[jn], top_hub],
                     rock_col_fn(base_lo=0.56, base_hi=0.78, wall_ao=False, niche_dark=True),
                     smooth=True, alpha=1.0, mat="feldstein", tag="decke")
        shell_pts.append(top_hub)

    # 2. FLOOR GRID ('erde' with seamless cracked gritty hoehlengrund.png — NO puddles!)
    def make_axis_samples(lo_out, lo_in, hi_in, hi_out, n_lo, n_in, n_hi, extra):
        pts = []
        for i in range(n_lo):
            pts.append(lo_out + (lo_in - lo_out) * i / n_lo)
        for i in range(n_in + 1):
            pts.append(lo_in + (hi_in - lo_in) * i / n_in)
        for i in range(1, n_hi + 1):
            pts.append(hi_in + (hi_out - hi_in) * i / n_hi)
        pts.extend(extra)
        return sorted(set(round(x, 3) for x in pts))

    a_vals = make_axis_samples(-18.5, -4.8, 8.6, 13.5, 9, 46, 5, [5.18, 5.42, 5.65])
    b_vals = make_axis_samples(-18.5, -6.4, 6.4, 18.5, 8, 44, 8, [])
    frows = [[fight(a, b, boden_z(a, b)) for b in b_vals] for a in a_vals]
    buf.add_grid(frows, floor_col_fn, smooth=True, alpha=1.0, mat="erde", tag="boden")

    # 3. R5 24 ORGANIC LIMESTONE WALL ROCK MASSES (KEPT 100%!)
    wall_blocks = [
        (-36.5, -0.30, 3.10, 1.85, 0.95, 0.08, 701),
        (-32.0,  2.20, 5.20, 1.55, 0.72, -0.10, 702),
        (-45.5, -0.25, 2.50, 2.10, 0.85, 0.05, 703),
        (-54.0,  0.40, 3.80, 1.90, 0.90, -0.06, 704),
        (-74.0, -0.30, 3.60, 2.80, 1.05, 0.07, 705),
        (-89.0,  1.20, 5.40, 3.10, 0.85, -0.08, 706),
        (-21.2, -0.30, 4.45, 1.35, 0.72, 0.10, 711),
        (-21.5,  4.10, 6.20, 1.95, 0.88, -0.05, 712),
        (-11.0,  4.05, 6.45, 2.55, 1.05, 0.09, 713),
        (  0.5,  3.50, 5.85, 1.95, 0.92, -0.08, 714),
        (-14.5, -0.30, 1.95, 1.60, 0.65, 0.04, 715),
        ( -6.5,  0.80, 3.10, 1.45, 0.55, -0.06, 716),
        ( 15.0, -0.30, 2.75, 1.75, 0.85, -0.07, 721),
        ( 22.5,  1.65, 4.90, 2.15, 1.05, 0.10, 722),
        ( 30.5, -0.30, 3.30, 2.20, 0.95, -0.05, 723),
        ( 39.0,  0.90, 4.40, 2.05, 0.88, 0.08, 724),
        ( 52.0, -0.30, 3.90, 2.65, 0.95, -0.09, 725),
        ( 70.0,  0.30, 4.60, 3.20, 1.10, 0.06, 726),
        ( 86.0, -0.25, 3.50, 3.40, 0.95, -0.07, 727),
        (-104.0, 0.10, 4.50, 3.60, 1.05, 0.05, 731),
        ( 104.0, 0.00, 4.30, 3.50, 1.00, -0.05, 732),
        (-130.0, 0.50, 5.10, 4.00, 0.95, 0.08, 733),
        ( 130.0, 0.50, 5.00, 4.00, 0.95, -0.06, 734),
        ( 162.0, 0.00, 4.80, 4.40, 1.05, 0.04, 735),
    ]
    for adeg, zb, zt, wm, dout, tlt, sd in wall_blocks:
        add_wall_block(buf, math.radians(adeg), zb, zt, wm, dout, tilt=tlt, seed=sd,
                       col_fn=rock_col_fn(0.58, 0.96, wall_ao=True, niche_dark=True, moss_base=True), alpha=1.0, tag="wandblock")

    # 3b. R5 Stepped Rock Ledges
    ledge_specs = [
        ( 2.35, -6.55, -0.30, 0.46, 3.4, 2.1, -0.22, 831),
        ( 1.85, -7.25, -0.30, 1.02, 2.8, 1.6, -0.18, 832),
        ( 5.15, -6.55, -0.30, 0.58, 2.2, 1.8,  0.35, 833),
        ( 6.35,  4.45, -0.30, 0.44, 2.8, 2.1,  0.32, 834),
        ( 5.75,  5.35, -0.30, 0.96, 2.6, 1.7,  0.25, 835),
        ( 2.35,  6.15, -0.30, 0.42, 3.0, 2.1,  0.14, 836),
        (-2.60, -8.85, -0.30, 0.54, 3.8, 2.3,  0.28, 837),
        (-3.40,  9.25, -0.30, 0.48, 3.6, 2.2, -0.24, 838),
    ]
    for ca, cb, zb, zt, la, lb, rz, sd in ledge_specs:
        add_rock_slab_ledge(buf, ca, cb, zb, zt, la, lb, rot_z=rz, seed=sd,
                            col_fn=rock_col_fn(0.60, 0.95, wall_ao=True, moss_base=True), alpha=1.0)

    # 3c. BELLO POINT 1: DENSE FRACTURED LIMESTONE FLAGSTONES RIGHT IN COMBAT LANE & FOREGROUND!
    # Every slab inside |a|<4.15, |b|<2.65 stays strictly <= +0.022 m (total lane span <= 38 mm <= 40 mm!).
    # Sharp flat-shaded bevel rims catch grazing campfire (2.70, -3.60) & standing-torch (-2.76, 2.62) light!
    center_flagstones = [
        # --- FOREGROUND (larger irregular fractured cave rock plates tightly nested between Hero & bottom edge!) ---
        (-4.55,  0.30, 0.86, 0.64, 0.026, 0.4,  0.012, -0.010, 951),
        (-4.25,  1.60, 0.78, 0.58, 0.028, 1.2, -0.010,  0.012, 952),
        (-3.55, -0.55, 0.84, 0.62, 0.020, 0.2,  0.010, -0.008, 953),
        (-3.40,  0.65, 0.76, 0.56, 0.019, 2.1, -0.008,  0.010, 954),
        (-3.45,  1.92, 0.82, 0.62, 0.020, -0.6, 0.010,  0.010, 955),
        (-3.10, -1.85, 0.74, 0.54, 0.019, 0.8,  0.008, -0.008, 956),
        (-2.55,  1.78, 0.70, 0.52, 0.018, 1.6, -0.008,  0.008, 957),
        (-2.25, -2.08, 0.78, 0.56, 0.020, -0.3, 0.009,  0.007, 958),
        (-1.55,  2.22, 0.82, 0.60, 0.020, 0.5, -0.009,  0.009, 959),
        (-0.80,  2.50, 0.86, 0.64, 0.022, 1.9,  0.012, -0.008, 960),
        (-0.15,  1.95, 0.74, 0.54, 0.020, -0.7, 0.009,  0.010, 961),
        (-4.05,  2.72, 0.84, 0.60, 0.028, 0.3,  0.012, -0.010, 962),
        (-2.95,  3.25, 0.80, 0.58, 0.032, 1.1, -0.010,  0.012, 963),
        (-4.45, -1.25, 0.80, 0.58, 0.026, -0.5, 0.010,  0.009, 964),
        (-3.95, -2.35, 0.76, 0.54, 0.024, 0.9, -0.009, -0.010, 965),
        # --- CENTER COMBAT LANE (broad weathered fractured bedrock slabs, strictly <= +14 mm!) ---
        (-1.85, -0.05, 0.80, 0.62, 0.018, 0.4,  0.005, -0.004, 966),
        (-1.35, -1.35, 0.74, 0.54, 0.018, 1.4, -0.005,  0.005, 967),
        (-1.10,  0.98, 0.82, 0.60, 0.018, -0.4, 0.006,  0.004, 968),
        (-0.55, -0.35, 0.88, 0.68, 0.020, 0.7, -0.006, -0.005, 969),
        (-0.25, -1.75, 0.76, 0.56, 0.019, 2.2,  0.006,  0.004, 970),
        ( 0.25,  0.65, 0.84, 0.64, 0.020, -0.8, 0.006, -0.005, 971),
        ( 0.55, -0.95, 0.82, 0.60, 0.019, 0.2, -0.005,  0.006, 972),
        ( 0.95,  1.65, 0.78, 0.58, 0.019, 1.3,  0.006,  0.005, 973),
        ( 1.15,  0.15, 0.74, 0.56, 0.018, -0.5, 0.004, -0.004, 974),
        ( 1.35, -1.98, 0.80, 0.58, 0.020, 0.9, -0.006,  0.006, 975),
        ( 1.85,  1.15, 0.84, 0.60, 0.019, 1.8,  0.006, -0.005, 976),
        ( 2.40,  0.05, 0.78, 0.56, 0.018, -0.3, -0.005, 0.005, 977),
        ( 2.65, -1.48, 0.80, 0.60, 0.019, 0.6,  0.006,  0.004, 978),
        ( 2.95,  1.58, 0.82, 0.58, 0.020, 1.5, -0.006, -0.005, 979),
        ( 3.45, -0.55, 0.86, 0.62, 0.020, -0.7, 0.006,  0.005, 980),
        ( 3.60,  0.85, 0.76, 0.54, 0.019, 0.3, -0.005,  0.005, 981),
        ( 4.00, -1.80, 0.82, 0.60, 0.021, 1.2,  0.007, -0.005, 982),
        # --- Under/near Hero (-2.4, -0.9), Merc (-2.4, +0.9), Krogg (1.9, 0.0) broad flat grounding rock ---
        (-2.40, -0.90, 0.78, 0.66, 0.015, 0.1,  0.002,  0.002, 983),
        (-2.40,  0.90, 0.78, 0.66, 0.015, 0.8, -0.002,  0.002, 984),
        ( 1.95, -0.15, 0.90, 0.74, 0.015, -0.2, 0.002, -0.002, 985),
    ]
    outer_flagstones = [
        ( 1.45, -3.10, 0.48, 0.36, 0.032, 0.3,  0.03, -0.02, 901),
        ( 1.15, -4.45, 0.56, 0.42, 0.040, 1.1,  0.04,  0.03, 902),
        ( 3.95, -4.95, 0.62, 0.44, 0.044, -0.5, 0.03, -0.03, 903),
        ( 4.60, -3.35, 0.50, 0.38, 0.038, 0.7, -0.03,  0.02, 904),
        ( 0.25, -2.55, 0.48, 0.36, 0.019, 0.2,  0.008, 0.008, 905),
        (-0.85,  3.20, 0.56, 0.40, 0.032, -0.4, -0.02, 0.02, 906),
        ( 2.35,  3.32, 0.56, 0.40, 0.036, 0.9,  0.025, -0.02, 907),
        ( 3.55,  3.05, 0.48, 0.34, 0.032, -0.8, 0.02,  0.02, 908),
        (-1.45,  3.60, 0.58, 0.40, 0.038, 0.5,  0.03,  0.02, 909),
        (-3.65,  3.20, 0.52, 0.38, 0.034, -0.3, 0.02, -0.02, 910),
        (-4.55, -2.95, 0.58, 0.42, 0.040, 0.6, -0.03,  0.025, 911),
        (-2.15, -3.65, 0.56, 0.40, 0.036, 1.4,  0.03, -0.02, 912),
        ( 4.95, -0.75, 0.58, 0.42, 0.038, 0.15, -0.03, 0.02, 913),
        ( 4.90,  0.55, 0.54, 0.38, 0.036, -0.6, 0.025, 0.025, 914),
        ( 5.35,  2.45, 0.64, 0.44, 0.046, 0.4,  0.04, -0.03, 915),
        ( 3.75,  4.05, 0.60, 0.42, 0.042, -0.2, 0.03,  0.025, 916),
        ( 1.25,  4.45, 0.56, 0.38, 0.040, 0.8, -0.025, 0.03, 917),
        (-0.55,  4.15, 0.52, 0.36, 0.038, -1.0, 0.025, -0.025, 918),
    ]
    all_flags = center_flagstones + outer_flagstones
    for idx_f, (fa, fb, rx, ry, h_ab, rz, ta, tb, sd) in enumerate(all_flags):
        # Skip front-left crate/standfackel footprint so crate stays flush on flat dirt
        if math.hypot(fa + 2.25, fb - 2.75) < 0.62 or math.hypot(fa - FIRE_POS_A, fb - FIRE_POS_B) < 0.90:
            continue
        dm = damp_mask(fa, fb)
        # Warm earthy stone color matching cave floor (NO pale grey stepping-stone pancakes!)
        tint = mixc((0.92, 0.86, 0.79), (1.00, 0.90, 0.78), (idx_f % 5) / 4.0)
        add_flagstone_plate(
            buf, fa, fb, rx, ry, h_ab, sink_depth=0.048,
            rot_z=rz, tilt_a=ta, tilt_b=tb, seed=sd,
            col_fn=slab_col_fn(0.48, 0.72, tint=tint, damp=dm * 0.72),
            rim_col_fn=slab_col_fn(0.24, 0.42, tint=tint, damp=dm * 0.78),
            alpha=0.0, tag="platte", segs=8,
        )

    # Carved front edge stone curb defining Krogg's alcove plinth
    for k in range(10):
        b_c = -5.30 + 7.05 * k / 9.0
        a_c = 5.48 + 0.12 * math.sin(k * 1.4)
        rx = 0.22 + 0.06 * h2(k, 1, 840)
        ry = 0.44 + 0.12 * h2(k, 2, 841)
        rz = 0.15 + 0.04 * h2(k, 3, 842)
        add_faceted_rock(buf, fight(a_c, b_c, 0.08), rx, ry, rz, seed=840 + k, rot_z=0.1 * (k % 3 - 1), sub=1,
                         flat_bottom=0.38, col_fn=rock_col_fn(0.60, 0.92, wall_ao=True), alpha=0.0, tag="stufe")

    # 3d. R5 Talus Boulders & Wall-Foot Seam Apron (KEPT 100%!)
    talus_spots = [
        (-0.8, -6.55, 0.88, 0.68, 0.72, 101),
        ( 0.6, -6.15, 0.64, 0.50, 0.48, 102),
        ( 3.8, -7.25, 0.82, 0.64, 0.78, 103),
        ( 6.4,  3.25, 0.74, 0.60, 0.64, 111),
        ( 4.1,  5.15, 0.78, 0.62, 0.70, 112),
        ( 1.4,  6.25, 0.72, 0.58, 0.56, 113),
        ( 3.6, -5.85, 0.42, 0.32, 0.18, 121),
        ( 5.1,  2.75, 0.40, 0.30, 0.17, 122),
        ( 7.65, -4.85, 0.72, 0.58, 0.52, 131),
        ( 8.20, -2.55, 0.84, 0.64, 0.62, 132),
        ( 8.05,  2.25, 0.76, 0.60, 0.54, 133),
        ( 7.15,  3.95, 0.62, 0.48, 0.42, 134),
        (-2.90, -7.20, 0.96, 0.74, 0.68, 135),
        (-4.80, -9.10, 1.15, 0.85, 0.82, 136),
        (-1.40,  7.60, 0.88, 0.70, 0.62, 137),
        (-4.40,  8.95, 1.08, 0.84, 0.76, 138),
        ( 4.95,  6.70, 0.86, 0.68, 0.66, 139),
        ( 2.85, -5.15, 0.36, 0.28, 0.16, 140),
        (-1.95, -4.55, 0.48, 0.38, 0.26, 141),
        ( 2.40,  4.25, 0.50, 0.38, 0.28, 142),
        (-0.35,  5.55, 0.56, 0.44, 0.32, 143),
        ( 7.25, -4.45, 0.42, 0.34, 0.26, 144),
        ( 7.80, -3.25, 0.52, 0.40, 0.34, 145),
    ]
    for a, b, rx, ry, rz, sd in talus_spots:
        base_z = boden_z(a, b) - 0.28
        add_faceted_rock(buf, fight(a, b, base_z + rz * 0.44), rx, ry, rz, seed=sd, rot_z=sd * 0.87, sub=1,
                         col_fn=rock_col_fn(0.56, 0.92, wall_ao=True, moss_base=True), alpha=1.0, tag="stein")

    for a, b, r, h, sd in [
        ( 5.68, -6.38, 0.30, 1.48, 203),
        ( 5.96, -6.08, 0.19, 0.88, 206),
        ( 6.05,  3.15, 0.35, 2.15, 204),
        ( 5.65,  3.55, 0.21, 1.18, 205),
        (-3.65,  8.55, 0.32, 1.75, 207),
        (-4.15,  8.25, 0.20, 0.98, 208),
    ]:
        add_stalagmite(buf, auf_boden(a, b, -0.26), r, h, seed=sd,
                       col_fn=rock_col_fn(0.60, 0.93, wall_ao=True, moss_base=True), alpha=1.0, tag="tropf")

    # 4. R4/R5 TROPFSTEINE (KEPT 100%!)
    lip_groups = [
        (-25.0, 0.21, 1.42, 311, 0.12),
        (-21.5, 0.13, 0.82, 312, 0.10),
        (-18.2, 0.10, 0.54, 313, 0.08),
        (-11.0, 0.18, 1.08, 321, 0.12),
        ( -7.2, 0.115, 0.62, 322, 0.09),
        (  5.5, 0.195, 1.20, 331, 0.12),
        (  9.4, 0.125, 0.72, 332, 0.10),
        ( 12.8, 0.095, 0.46, 333, 0.08),
    ]
    for adeg, r_st, l_st, sd, back_shift in lip_groups:
        ang = math.radians(adeg)
        z_lin = alcove_lintel_z(ang)
        r_lip = shell_r(ang) - 1.05 + back_shift
        top_anchor = fight(r_lip * math.cos(ang), r_lip * math.sin(ang), z_lin + 1.05)
        add_stalactite_natural(buf, top_anchor, r_st, l_st + 1.05, seed=sd,
                               col_fn=rock_col_fn(0.56, 0.90, wall_ao=True), alpha=1.0, tag="tropf", segs=8, rings=6, flare_mul=0.88, root_tuck=0.55)

    ceiling_stalactites = [
        (0.60, -4.10, 0.30, 1.95, 351),
        (1.35, -3.98, 0.22, 1.35, 352),
        (2.15, -3.62, 0.29, 2.15, 353),
        (2.95, -2.95, 0.36, 2.75, 354),
        (3.32, -2.35, 0.22, 1.55, 355),
        (4.12, -2.18, 0.40, 3.25, 356),
        (4.28, -1.15, 0.24, 1.65, 357),
        (4.58, -0.32, 0.32, 2.15, 358),
        (4.18,  0.28, 0.21, 1.40, 359),
        (3.85,  1.62, 0.37, 2.95, 360),
        (3.68,  2.32, 0.27, 2.40, 361),
        (3.08,  3.12, 0.34, 3.05, 362),
        (2.38,  3.95, 0.26, 1.75, 363),
        (1.52,  4.28, 0.36, 2.65, 364),
    ]
    for a_st, b_st, r_st, l_st, sd in ceiling_stalactites:
        z_ceil = find_ceiling_anchor_z(shell_pts, a_st, b_st, fallback_z=9.2)
        anchor = fight(a_st, b_st, z_ceil + 0.85)
        add_stalactite_natural(buf, anchor, r_st, l_st + 0.85, seed=sd,
                               col_fn=rock_col_fn(0.54, 0.86, wall_ao=True), alpha=1.0, tag="tropf", segs=9, rings=6, flare_mul=0.92, root_tuck=0.55)

    # 5. CLUSTERED GRAVEL & ANGULAR RUBBLE CHIPS (incl. low foreground joint drifts!)
    gravel_rng = random.Random(9505)
    nests = [
        # Outer R5 nests
        ( 1.25, -4.45, 0.95, 0.72, 34, 0.045, 0.145, 0.50),
        ( 4.10, -5.20, 0.85, 0.68, 28, 0.050, 0.155, 0.52),
        ( 5.35, -0.55, 0.65, 1.65, 36, 0.045, 0.140, 0.45),
        ( 5.85,  2.45, 0.95, 1.05, 34, 0.055, 0.175, 0.56),
        ( 0.85,  3.85, 1.05, 0.68, 32, 0.045, 0.145, 0.48),
        (-2.25,  3.45, 0.85, 0.62, 24, 0.042, 0.130, 0.44),
        (-2.65, -3.15, 0.95, 0.78, 28, 0.048, 0.150, 0.48),
        ( 3.25,  3.55, 0.75, 0.65, 18, 0.040, 0.120, 0.42),
        # Low angular foreground & combat-lane joint drifts (<= 14 mm proud!)
        (-3.65,  0.95, 0.95, 0.90, 26, 0.045, 0.110, 0.24),
        (-1.25,  1.85, 0.90, 0.75, 22, 0.042, 0.105, 0.24),
        (-0.20, -1.05, 0.85, 0.70, 20, 0.040, 0.100, 0.22),
        ( 0.95,  0.95, 0.85, 0.70, 20, 0.040, 0.100, 0.22),
        (-4.15, -0.45, 0.95, 0.85, 22, 0.045, 0.115, 0.26),
        (-2.85,  2.15, 0.75, 0.60, 18, 0.042, 0.105, 0.24),
    ]
    chip_idx = 0
    for ca, cb, sa_r, sb_r, cnt, smin, smax, hmul in nests:
        for _ in range(cnt):
            chip_idx += 1
            a = ca + gravel_rng.gauss(0.0, sa_r * 0.48)
            b = cb + gravel_rng.gauss(0.0, sb_r * 0.48)
            if math.hypot(a + 2.4, b + 0.9) < 0.68 or math.hypot(a + 2.4, b - 0.9) < 0.68 or math.hypot(a - 1.95, b) < 0.82:
                continue
            if math.hypot(a - FIRE_POS_A, b - FIRE_POS_B) < 0.85:
                continue
            if wall_dist(a, b) < -0.1:
                continue
            near_lane = (abs(a) < 4.25 and abs(b) < 2.75)
            rx = gravel_rng.uniform(smin, smax) * (0.85 if near_lane else 1.0)
            ry = rx * gravel_rng.uniform(0.68, 0.96)
            rz = min(0.011, rx * 0.22) if near_lane else (rx * gravel_rng.uniform(0.32, hmul))
            bz = boden_z(a, b) - rz * 0.28
            dm = damp_mask(a, b)
            lo = 0.36 - 0.12 * dm
            hi = 0.62 - 0.18 * dm
            add_pebble_chip(buf, fight(a, b, bz + rz * 0.45), rx, ry, rz, seed=1000 + chip_idx,
                            rot_z=gravel_rng.uniform(0, math.pi * 2),
                            col_fn=rock_col_fn(lo, hi, wall_ao=False), alpha=0.0, tag="geroell")

    # 6. CAMPFIRE ('feldstein', 'rinde', 'glut') AT EXACT ORIGINAL (2.6, -4.9) so eingang/halle/lager cut cleanly!
    fc = auf_boden(2.6, -4.9)
    add_tube(buf, fc + Vector((0, 0, -0.02)), fc + Vector((0, 0, 0.040)), 0.72, 0.56, 14, (0.42, 0.40, 0.39), "erde", "feuer", rings=1, wobble=0.08, seed=401, cap0=False)
    for k in range(12):
        ang = 2.0 * math.pi * k / 12.0 + (h2(k, 1.1, 40) - 0.5) * 0.16
        dist = 0.72 + (h2(k, 2.2, 41) - 0.5) * 0.11
        sp = fc + Vector((math.cos(ang) * dist, math.sin(ang) * dist, 0.025))
        add_faceted_rock(buf, sp, 0.17 + 0.06 * h2(k, 3.3, 42), 0.13 + 0.05 * h2(k, 4.4, 43), 0.11 + 0.05 * h2(k, 5.5, 44),
                         seed=410 + k, rot_z=ang + 0.4, sub=1, col_fn=rock_col_fn(0.55, 0.88, wall_ao=False), alpha=0.0, tag="feuer")
    bm_em = bmesh.new()
    bmesh.ops.create_icosphere(bm_em, subdivisions=2, radius=0.38)
    for v in bm_em.verts:
        k = 1.0 + 0.28 * (h2(v.co.x * 5, v.co.y * 5, 420) - 0.5)
        v.co = fc + Vector((v.co.x * k, v.co.y * k, max(-0.02, v.co.z * 0.25 * k + 0.035)))
    buf.add_bmesh(bm_em, (0.85, 0.80, 0.76), mat="glut", tag="feuer", smooth=False)
    for k in range(6):
        ang = 2.0 * math.pi * k / 6.0 + 0.25
        len_l = 0.66 + 0.15 * h2(k, 6.1, 430)
        p_out = fc + Vector((math.cos(ang) * len_l, math.sin(ang) * len_l, 0.06))
        p_in = fc + Vector((math.cos(ang + 0.18) * 0.09, math.sin(ang + 0.18) * 0.09, 0.26 + 0.04 * (k % 2)))
        add_tube(buf, p_out, p_in, 0.085, 0.068, 7,
                 lambda p, n, c=fc: (0.32, 0.28, 0.25) if (p - c).length < 0.26 else (0.95, 0.90, 0.85),
                 "rinde", "feuer", rings=2, wobble=0.14, seed=430 + k, smooth=False)

    # Firewood stack
    wp_c = auf_boden(5.65, -5.05, 0.0)
    for row_i, cnt in ((0, 4), (1, 3), (2, 2)):
        for j in range(cnt):
            off_y = (j - (cnt - 1) * 0.5) * 0.135
            off_z = 0.055 + row_i * 0.105
            p0 = wp_c + Vector((-0.36, off_y, off_z))
            p1 = wp_c + Vector((0.36, off_y + 0.02 * (j - 1), off_z))
            add_tube(buf, p0, p1, 0.064, 0.056, 7, (0.92, 0.87, 0.82), "rinde", "lager", rings=2, wobble=0.10, seed=460 + row_i * 10 + j, smooth=False)

    # 7. APPROVED R4 SHAGGY FUR BED (KEPT 100%!)
    bed_a, bed_b, bed_rot = 6.58, -3.82, -0.34
    bed_l, bed_w = 2.55, 1.55
    ax = Vector((math.cos(bed_rot), math.sin(bed_rot), 0.0))
    qx = Vector((-ax.y, ax.x, 0.0))

    def bed_pt(u, v, dz=0.0):
        q = fight(bed_a, bed_b) + ax * (u * bed_l * 0.5) + qx * (v * bed_w * 0.5)
        return Vector((q.x, q.y, boden_z(q.x, -q.y) + dz))

    for (u0, v0, u1, v1, r_b, sd) in [
        (-1.05, -0.96, 0.92, -0.98, 0.072, 501),
        (0.95, -0.82, 0.98, 0.82, 0.075, 502),
        (-0.98, 0.98, 0.72, 0.96, 0.068, 503),
    ]:
        add_tube(buf, bed_pt(u0, v0, 0.02), bed_pt(u1, v1, 0.02), r_b, r_b * 0.9, 7, (0.88, 0.83, 0.78), "rinde", "lager", rings=2, wobble=0.14, seed=sd)
    for (su, sv, sr, sd) in [(-0.98, -0.58, 0.14, 511), (-1.04, 0.28, 0.12, 512), (0.86, 0.96, 0.13, 513)]:
        add_faceted_rock(buf, bed_pt(su, sv, 0.02), sr, sr * 0.85, 0.085, seed=sd, sub=1, col_fn=rock_col_fn(0.62, 0.90, wall_ao=False), alpha=0.0, tag="lager")

    m_rows = []
    for iu in range(14):
        u = -0.84 + 1.68 * iu / 13.0
        row = []
        for iv in range(10):
            v = -0.84 + 1.68 * iv / 9.0
            rad_e = math.hypot(u * 1.06, v * 1.06)
            edge_drop = 1.0 - ss(0.62, 1.0, rad_e)
            dip = -0.042 * math.exp(-((u / 0.52) ** 2 + (v / 0.48) ** 2))
            fluff = 0.018 * (fbm(u * 4.5 + 1.1, v * 4.5 + 2.3, 510) - 0.5)
            h_s = max(0.002, 0.115 * edge_drop + dip + fluff)
            r_mod = 0.90 + 0.08 * math.sin(math.atan2(v, u) * 5.0 + 0.7)
            row.append(bed_pt(u * r_mod, v * r_mod, h_s))
        m_rows.append(row)
    buf.add_grid(m_rows, lambda p, n: mixc((0.72, 0.67, 0.58), (1.0, 0.96, 0.88), 0.38 + 0.52 * max(0.0, n.z)),
                 smooth=True, mat="heu", tag="lager", u_scale=2.4, v_scale=1.6)
    for k in range(12):
        ang = 2.0 * math.pi * k / 12.0 + h2(k, 1, 520) * 0.25
        u0, v0 = math.cos(ang) * 0.80, math.sin(ang) * 0.80
        u1, v1 = math.cos(ang) * 0.96, math.sin(ang) * 0.96
        add_tube(buf, bed_pt(u0, v0, 0.020), bed_pt(u1, v1, 0.008), 0.012, 0.005, 4, (0.94, 0.88, 0.74), "heu", "lager", rings=1, cap0=False, cap1=False, smooth=True)

    f_rings, f_segs = 12, 44
    pelt_rows = []
    for ir in range(f_rings + 1):
        tr = ir / f_rings
        ring = []
        for k in range(f_segs):
            ang = 2.0 * math.pi * k / f_segs
            limb_lobes = (
                0.22 * math.exp(-((ang - 0.55) / 0.24) ** 2)
                + 0.22 * math.exp(-((ang - 5.73) / 0.24) ** 2)
                + 0.24 * math.exp(-((ang - 2.55) / 0.26) ** 2)
                + 0.24 * math.exp(-((ang - 3.73) / 0.26) ** 2)
                + 0.14 * math.exp(-((ang - 0.0) / 0.30) ** 2)
                + 0.12 * math.exp(-((ang - math.pi) / 0.28) ** 2)
            )
            shag_fringe = (
                0.080 * math.sin(ang * 11.0 + 0.5)
                + 0.055 * math.cos(ang * 17.0 - 0.8)
                + 0.038 * math.sin(ang * 23.0 + 1.4)
            ) * ss(0.45, 1.0, tr)
            r_out = 0.96 + limb_lobes + shag_fringe
            u = math.cos(ang) * tr * r_out
            v = math.sin(ang) * tr * r_out
            straw_top = 0.125 * (1.0 - ss(0.62, 1.0, math.hypot(u * 1.06, v * 1.06)))
            sleep_dip = -0.035 * math.exp(-((u / 0.52) ** 2 + (v / 0.48) ** 2))
            fur_loft = 0.068 * (1.0 - 0.65 * ss(0.76, 1.0, tr)) + 0.015 * math.sin(ang * 7.0 + tr * 5.0) * tr
            ruffle = 0.012 * math.cos(u * 6.5 + v * 4.2)
            ring.append(bed_pt(u, v, max(0.018, straw_top + sleep_dip + fur_loft + ruffle)))
        pelt_rows.append(ring)
    buf.add_grid(pelt_rows, lambda p, n: mixc((0.62, 0.56, 0.52), (1.0, 0.96, 0.92), 0.35 + 0.55 * max(0.0, n.z)),
                 smooth=True, mat="fell", tag="lager", closed_u=True, u_scale=1.6, v_scale=1.6)
    ruff_rows = []
    for ir in range(5):
        tr = 0.04 + 0.96 * ir / 4.0
        ring = []
        for k in range(28):
            ang = 2.0 * math.pi * k / 28.0
            shag = 0.08 * math.sin(ang * 9.0 + 1.2) + 0.045 * math.cos(ang * 15.0)
            u = 0.25 + math.cos(ang) * tr * (0.48 + shag * tr)
            v = math.sin(ang) * tr * (0.64 + shag * tr)
            ring.append(bed_pt(u, v, max(0.11, 0.210 - 0.065 * (tr ** 1.5) + 0.016 * (fbm(u * 5.0, v * 5.0, 528) - 0.5))))
        ruff_rows.append(ring)
    buf.add_grid(ruff_rows, lambda p, n: mixc((0.54, 0.49, 0.45), (0.96, 0.92, 0.88), 0.32 + 0.56 * max(0.0, n.z)),
                 smooth=True, mat="fell", tag="lager", closed_u=True, u_scale=1.1, v_scale=1.1)

    b_rows = []
    for iu in range(11):
        u = -0.92 + 0.92 * iu / 10.0
        row = []
        for iv in range(9):
            v = -0.82 + 1.64 * iv / 8.0
            fold = 0.022 * math.sin(u * 13.0 + v * 4.5) + 0.012 * math.cos(v * 9.0 - u * 6.0)
            drop = ss(0.72, 1.0, max(abs(v), -u * 0.95)) * 0.13
            row.append(bed_pt(u, v, max(0.05, 0.252 - drop + fold)))
        b_rows.append(row)
    buf.add_grid(b_rows, lambda p, n: mixc((0.64, 0.58, 0.56), (1.0, 0.95, 0.92), 0.38 + 0.52 * max(0.0, n.z)),
                 smooth=True, mat="stoff", tag="lager", u_scale=1.2, v_scale=1.0)

    r_p0 = bed_pt(-0.80, -0.58, 0.20)
    r_p1 = bed_pt(-0.76, 0.56, 0.20)
    add_tube(buf, r_p0, r_p1, 0.148, 0.142, 14, (0.92, 0.88, 0.85), "stoff", "lager", rings=4, wobble=0.05, seed=530)
    for t_s in (0.28, 0.72):
        sp0 = r_p0.lerp(r_p1, t_s - 0.03)
        sp1 = r_p0.lerp(r_p1, t_s + 0.03)
        add_tube(buf, sp0, sp1, 0.156, 0.156, 14, (0.90, 0.86, 0.82), "leder", "lager", rings=1, cap0=False, cap1=False)
        add_beveled_box(buf, sp0.lerp(sp1, 0.5) + Vector((0, 0, 0.154)), 0.062, 0.048, 0.020, rot_z=bed_rot, bevel=0.0, col_fn=(0.94, 0.92, 0.90), mat="eisen", tag="lager")

    bm_pil = bmesh.new()
    bmesh.ops.create_icosphere(bm_pil, subdivisions=2, radius=1.0)
    pil_c = bed_pt(0.62, 0.04, 0.215)
    ca_b, sa_b = math.cos(bed_rot), math.sin(bed_rot)
    for v in bm_pil.verts:
        px, py, pz = v.co.x * 0.29, v.co.y * 0.48, v.co.z * 0.145
        dent = 1.0 - 0.30 * math.exp(-((py / 0.22) ** 2 + (px / 0.18) ** 2))
        if pz > 0:
            pz *= dent
        crease = 1.0 + 0.10 * math.cos(math.atan2(py, px) * 6.0) + 0.05 * math.sin(py * 18.0)
        v.co = pil_c + Vector(((px * ca_b - py * sa_b) * crease, (px * sa_b + py * ca_b) * crease, pz))
    buf.add_bmesh(bm_pil, lambda p, n: mixc((0.68, 0.63, 0.56), (1.0, 0.96, 0.90), 0.38 + 0.52 * max(0.0, n.z)),
                  mat="sackleinen", tag="lager", smooth=True)

    # 8. APPROVED R4 CRATES, BARREL (shifted slightly for clean kisten cut-sphere!), SACKS, ROPE, SKULL & BONES
    def sack_col(base_rgb_dark, base_rgb_light, t, n_z, fold_k, grime_k):
        c = mixc(base_rgb_dark, base_rgb_light, 0.22 + 0.48 * max(0.0, n_z) + 0.30 * fold_k)
        return mixc(c, (0.34, 0.29, 0.24), grime_k)

    def add_standing_sack(a, b, rx, ry, height, rot_z=0.0, seed=600, lean=(0.08, -0.05)):
        base = auf_boden(a, b, -0.028)
        rows_s, fold_map = [], []
        rings_s, segs_s = 14, 22
        ca, sa = math.cos(rot_z), math.sin(rot_z)
        lean_ang = math.atan2(lean[1], lean[0]) if math.hypot(lean[0], lean[1]) > 1e-4 else rot_z
        ld = Vector((math.cos(lean_ang), math.sin(lean_ang), 0.0))
        for i in range(rings_s + 1):
            t = i / rings_s
            if t < 0.12:
                prof = 0.90 + 0.18 * ss(0.0, 0.12, t)
            elif t < 0.36:
                prof = 1.08 + 0.06 * math.sin(((t - 0.12) / 0.24) * math.pi)
            elif t < 0.72:
                prof = 1.08 * (1.0 - 0.74 * (((t - 0.36) / 0.36) ** 1.38))
            elif t < 0.79:
                prof = 0.255
            elif t < 0.92:
                prof = 0.255 + 0.125 * math.sin(((t - 0.79) / 0.13) * math.pi * 0.85)
            else:
                prof = 0.32 * (1.0 - 0.62 * ((t - 0.92) / 0.08))
            sag_xy = Vector((lean[0] * (t ** 1.35), lean[1] * (t ** 1.35), 0.0))
            if t > 0.78:
                sag_xy += ld * (0.075 * (((t - 0.78) / 0.22) ** 1.25))
            z_off = height * (t if t <= 0.80 else (0.80 + 0.15 * ((t - 0.80) / 0.20)))
            ring, f_ring = [], []
            for k in range(segs_s):
                ang = 2.0 * math.pi * k / segs_s
                corners = (0.14 * max(0.0, math.cos(4.0 * ang + 0.78)) ** 2) * (1.0 - ss(0.05, 0.42, t))
                lump = 0.10 * (fbm(math.cos(ang) * 1.9 + seed, t * 3.8 + seed, seed) - 0.45) * (1.0 - ss(0.60, 0.84, t))
                pleat_env = ss(0.30, 0.70, t) * (1.0 - 0.45 * ss(0.88, 1.0, t))
                pleat_wave = (0.16 * math.sin(ang * 5.0 + seed * 0.7) + 0.10 * math.cos(ang * 7.0 - 0.6) + 0.06 * math.sin(ang * 3.0 + 1.1)) * pleat_env
                belly_roll = 0.042 * math.sin(t * 20.0 + math.cos(ang) * 1.2) * ss(0.06, 0.18, t) * (1.0 - ss(0.45, 0.65, t))
                seam = 0.022 * (math.exp(-((math.sin(ang)) / 0.14) ** 2)) * (1.0 - ss(0.68, 0.85, t))
                r_mod = max(0.60, 1.0 + corners + lump + pleat_wave + belly_roll + seam)
                top_asym_z = (0.030 * math.sin(ang * 2.0 + lean_ang) + 0.016 * math.cos(ang * 3.0 - 0.5)) * ss(0.79, 1.0, t)
                lx_o = math.cos(ang) * rx * prof * r_mod * (1.12 if t > 0.80 else 1.0)
                ly_o = math.sin(ang) * ry * prof * r_mod * (0.80 if t > 0.80 else 1.0)
                ring.append(base + sag_xy + Vector((lx_o * ca - ly_o * sa, lx_o * sa + ly_o * ca, z_off + top_asym_z)))
                f_ring.append(max(0.0, min(1.0, 0.56 + pleat_wave * 2.0 + belly_roll * 2.4)))
            rows_s.append(ring)
            fold_map.append(f_ring)
        v_t_lookup = {(round(rows_s[i][k].x, 4), round(rows_s[i][k].y, 4), round(rows_s[i][k].z, 4)): (i / rings_s, fold_map[i][k]) for i in range(rings_s + 1) for k in range(segs_s)}
        def col_st(p, n):
            t, fk = v_t_lookup.get((round(p.x, 4), round(p.y, 4), round(p.z, 4)), (0.5, 0.5))
            grime = 0.55 * (1.0 - ss(0.0, 0.28, t)) + 0.25 * (1.0 - max(0.0, n.z)) * (1.0 - ss(0.25, 0.65, t))
            cinch_ao = 0.28 * math.exp(-((t - 0.755) / 0.055) ** 2)
            return sack_col((0.46, 0.41, 0.35), (0.98, 0.93, 0.86), t, n.z, max(0.0, fk - cinch_ao), min(0.65, grime))
        buf.add_grid(rows_s, col_st, smooth=True, mat="sackleinen", tag="lager", closed_u=True, u_scale=2.2, v_scale=1.6)
        buf.add_face(list(reversed(rows_s[0])), (0.36, 0.31, 0.26), smooth=False, mat="sackleinen", tag="lager")
        top_c = sum(rows_s[-1], Vector((0, 0, 0))) / segs_s + Vector((0, 0, 0.012))
        for k in range(segs_s):
            kn = (k + 1) % segs_s
            buf.add_face([rows_s[-1][k], rows_s[-1][kn], top_c], (0.62, 0.56, 0.48), smooth=True, mat="sackleinen", tag="lager")
        def cord_ring_from_t(t_val, rad_out=0.016):
            fi = t_val * rings_s
            i0 = max(0, min(rings_s - 1, int(fi)))
            fr = fi - i0
            mid_pts = [rows_s[i0][k].lerp(rows_s[i0 + 1][k], fr) for k in range(segs_s)]
            ctr = sum(mid_pts, Vector((0, 0, 0))) / segs_s
            out = []
            for p in mid_pts:
                dv = Vector((p.x - ctr.x, p.y - ctr.y, 0.0))
                if dv.length > 1e-4:
                    dv.normalize()
                out.append(p + dv * rad_out)
            return out, ctr
        c_low, ctr_l = cord_ring_from_t(0.735, 0.016)
        c_hi, _ = cord_ring_from_t(0.772, 0.016)
        for c_pts in (c_low, c_hi):
            for k in range(segs_s):
                add_tube(buf, c_pts[k], c_pts[(k + 1) % segs_s], 0.013, 0.013, 5, (0.58, 0.44, 0.30), "leder", "lager", rings=1, cap0=False, cap1=False)
        cam_hint = Vector((-1.0, 0.6, 0.0)).normalized()
        k_idx = max(range(segs_s), key=lambda kk: Vector((c_low[kk].x - ctr_l.x, c_low[kk].y - ctr_l.y, 0.0)).normalized().dot(cam_hint))
        k_dir = Vector((c_low[k_idx].x - ctr_l.x, c_low[k_idx].y - ctr_l.y, 0.0)).normalized()
        k_tan = Vector((-k_dir.y, k_dir.x, 0.0))
        knot_p = c_low[k_idx].lerp(c_hi[k_idx], 0.5) + k_dir * 0.014
        bm_k = bmesh.new()
        bmesh.ops.create_icosphere(bm_k, subdivisions=1, radius=0.028)
        for v in bm_k.verts:
            v.co = knot_p + Vector((v.co.x * 1.15, v.co.y * 1.15, v.co.z * 0.95))
        buf.add_bmesh(bm_k, (0.52, 0.38, 0.26), mat="leder", tag="lager", smooth=True)
        for s_t, len_d, spread in ((-1.0, 0.16, 0.048), (1.0, 0.11, 0.036)):
            p0 = knot_p + k_tan * (s_t * 0.015)
            p1 = p0 + k_dir * 0.070 + k_tan * (s_t * spread) - Vector((0, 0, len_d * 0.55))
            p2 = p1 + k_dir * 0.060 + k_tan * (s_t * spread * 0.4) - Vector((0, 0, len_d * 0.55))
            add_tube(buf, p0, p1, 0.011, 0.009, 5, (0.56, 0.42, 0.28), "leder", "lager", rings=1)
            add_tube(buf, p1, p2, 0.009, 0.007, 5, (0.52, 0.38, 0.25), "leder", "lager", rings=1)

    def add_lying_sack(a, b, length, width, height, rot_z=0.0, seed=602):
        c_pos = auf_boden(a, b, -0.018)
        ca, sa = math.cos(rot_z), math.sin(rot_z)
        ax_l = Vector((ca, sa, 0.0))
        ax_w = Vector((-sa, ca, 0.0))
        rows_l, fold_map = [], []
        rings_l, segs_l = 12, 16
        for i in range(rings_l + 1):
            t = i / rings_l
            x_l = (t - 0.5) * length
            if t < 0.08:
                rw, rh = width * 0.48 * (0.85 + 0.15 * (t / 0.08)), height * 0.16 * (0.65 + 0.35 * (t / 0.08))
            elif t < 0.68:
                u_b = (t - 0.08) / 0.60
                swell = math.sin(u_b * math.pi * 0.88)
                rw = width * (0.46 + 0.11 * swell)
                rh = height * (0.28 + 0.28 * swell) * (1.0 - 0.08 * math.exp(-((u_b - 0.52) / 0.22) ** 2))
            elif t < 0.78:
                u_g = (t - 0.68) / 0.10
                rw, rh = width * (0.44 * (1.0 - 0.72 * u_g)), height * (0.40 * (1.0 - 0.66 * u_g))
            elif t < 0.84:
                rw, rh = width * 0.13, height * 0.135
            elif t < 0.94:
                u_t = (t - 0.84) / 0.10
                rw = width * (0.13 + 0.08 * math.sin(u_t * math.pi * 0.85))
                rh = height * (0.135 + 0.05 * math.sin(u_t * math.pi * 0.85))
            else:
                u_t = (t - 0.94) / 0.06
                rw, rh = width * 0.175 * (1.0 - 0.62 * u_t), height * 0.16 * (1.0 - 0.62 * u_t)
            z_center = max(0.065, rh * 0.92) if t > 0.78 else (rh * 0.84 + 0.025 * ss(0.15, 0.72, t) * (1.0 - ss(0.76, 1.0, t)))
            y_bend = 0.035 * math.sin(t * math.pi) + (0.042 * ((t - 0.78) / 0.22) if t > 0.78 else 0.0)
            ring, f_ring = [], []
            for k in range(segs_l):
                ang = 2.0 * math.pi * k / segs_l
                cy, cz = math.cos(ang), math.sin(ang)
                cz_mod = cz * 0.62 if cz < 0.0 else cz
                pleat_env = ss(0.45, 0.78, t) * (1.0 - 0.45 * ss(0.90, 1.0, t))
                pleat = (0.15 * math.sin(ang * 5.0 + seed) + 0.09 * math.cos(ang * 7.0 - 0.4)) * pleat_env
                lump = 0.08 * (fbm(cy * 1.6 + seed, t * 3.5 + seed, seed) - 0.45) * (1.0 - ss(0.65, 0.85, t))
                ear = 0.18 * (abs(cy) ** 2.0) * (1.0 - ss(0.04, 0.20, t))
                rm = max(0.62, 1.0 + pleat + lump + ear)
                ring.append(c_pos + ax_l * x_l + ax_w * (cy * rw * rm + y_bend) + Vector((0, 0, max(-0.015, z_center + cz_mod * rh * rm))))
                f_ring.append(max(0.0, min(1.0, 0.56 + pleat * 2.0 + 0.14 * cz)))
            rows_l.append(ring)
            fold_map.append(f_ring)
        v_lookup = {(round(rows_l[i][k].x, 4), round(rows_l[i][k].y, 4), round(rows_l[i][k].z, 4)): (i / rings_l, fold_map[i][k]) for i in range(rings_l + 1) for k in range(segs_l)}
        def col_ly(p, n):
            t, fk = v_lookup.get((round(p.x, 4), round(p.y, 4), round(p.z, 4)), (0.5, 0.5))
            grime = 0.50 * (1.0 - max(0.0, n.z)) + 0.22 * (1.0 - ss(0.0, 0.20, t))
            cinch_ao = 0.30 * math.exp(-((t - 0.805) / 0.055) ** 2)
            return sack_col((0.44, 0.39, 0.33), (0.95, 0.90, 0.82), t, n.z, max(0.0, fk - cinch_ao), min(0.68, grime))
        buf.add_grid(rows_l, col_ly, smooth=True, mat="sackleinen", tag="lager", closed_u=True, u_scale=2.0, v_scale=1.6)
        rear_c = sum(rows_l[0], Vector((0, 0, 0))) / segs_l - ax_l * 0.012
        front_c = sum(rows_l[-1], Vector((0, 0, 0))) / segs_l + ax_l * 0.014
        for k in range(segs_l):
            kn = (k + 1) % segs_l
            buf.add_face([rows_l[0][kn], rear_c, rows_l[0][k]], (0.48, 0.43, 0.36), smooth=True, mat="sackleinen", tag="lager")
            buf.add_face([rows_l[-1][k], front_c, rows_l[-1][kn]], (0.58, 0.52, 0.44), smooth=True, mat="sackleinen", tag="lager")
        def cord_ly_from_t(t_val, rad_out=0.013):
            fi = t_val * rings_l
            i0 = max(0, min(rings_l - 1, int(fi)))
            fr = fi - i0
            mid_pts = [rows_l[i0][k].lerp(rows_l[i0 + 1][k], fr) for k in range(segs_l)]
            ctr = sum(mid_pts, Vector((0, 0, 0))) / segs_l
            out = []
            for p in mid_pts:
                dv = p - ctr
                dv -= ax_l * dv.dot(ax_l)
                if dv.length > 1e-4:
                    dv.normalize()
                out.append(p + dv * rad_out)
            return out, ctr
        cl_0, ctrl_0 = cord_ly_from_t(0.790, 0.013)
        cl_1, _ = cord_ly_from_t(0.828, 0.013)
        for c_pts in (cl_0, cl_1):
            for k in range(segs_l):
                add_tube(buf, c_pts[k], c_pts[(k + 1) % segs_l], 0.012, 0.012, 5, (0.56, 0.42, 0.28), "leder", "lager", rings=1, cap0=False, cap1=False)
        k_idx_l = max(range(segs_l), key=lambda kk: (cl_0[kk] - ctrl_0).z + 0.5 * (cl_0[kk] - ctrl_0).y)
        k_dir_l = (cl_0[k_idx_l] - ctrl_0).normalized()
        knot_p = cl_0[k_idx_l].lerp(cl_1[k_idx_l], 0.5) + k_dir_l * 0.012
        bm_k = bmesh.new()
        bmesh.ops.create_icosphere(bm_k, subdivisions=1, radius=0.024)
        for v in bm_k.verts:
            v.co = knot_p + v.co
        buf.add_bmesh(bm_k, (0.52, 0.38, 0.26), mat="leder", tag="lager", smooth=True)
        add_tube(buf, knot_p, knot_p + ax_l * 0.075 + ax_w * 0.055 - Vector((0, 0, 0.042)), 0.010, 0.008, 5, (0.54, 0.40, 0.27), "leder", "lager", rings=1)

    def add_crate(a, b, z_off, size, rot_z, open_top=False, tag="lager"):
        center_b = fight(a, b, boden_z(a, b) + z_off)
        R = Matrix.Rotation(rot_z, 3, "Z")
        hs, t, wt = size * 0.5, size * 0.095, size * 0.065
        h_box = size * 0.52 if open_top else size
        def cp(lx, ly, lz):
            return center_b + R @ Vector((lx, ly, lz))
        if open_top:
            add_beveled_box(buf, cp(0, 0, wt * 0.65), size * 0.90, size * 0.90, wt, rot_z=rot_z, bevel=0.0, col_fn=(1.0, 0.96, 0.90), mat="holz", tag=tag)
            add_beveled_box(buf, cp(0, -(hs - wt * 0.85), h_box * 0.5), size * 0.92, wt, h_box * 0.96, rot_z=rot_z, bevel=0.0, col_fn=(1.0, 0.95, 0.89), mat="holz", tag=tag)
            add_beveled_box(buf, cp(0,  (hs - wt * 0.85), h_box * 0.5), size * 0.92, wt, h_box * 0.96, rot_z=rot_z, bevel=0.0, col_fn=(1.0, 0.95, 0.89), mat="holz", tag=tag)
            add_beveled_box(buf, cp(-(hs - wt * 0.85), 0, h_box * 0.5), wt, size * 0.92, h_box * 0.96, rot_z=rot_z, bevel=0.0, col_fn=(1.0, 0.95, 0.89), mat="holz", tag=tag)
            add_beveled_box(buf, cp( (hs - wt * 0.85), 0, h_box * 0.5), wt, size * 0.92, h_box * 0.96, rot_z=rot_z, bevel=0.0, col_fn=(1.0, 0.95, 0.89), mat="holz", tag=tag)
            add_tube(buf, cp(-0.16, -0.05, wt + 0.095), cp(0.16, 0.07, wt + 0.11), 0.095, 0.088, 10, (1.0, 0.96, 0.92), "sackleinen", tag, rings=1)
            add_beveled_box(buf, cp(0.18, hs + 0.12, h_box * 0.56), size * 0.92, wt * 0.65, size * 0.72, rot_euler=(0.30, 0.0, rot_z + 0.06), bevel=0.0, col_fn=(0.96, 0.91, 0.86), mat="holz", tag=tag)
        else:
            add_beveled_box(buf, cp(0, 0, h_box * 0.5), size * 0.92, size * 0.92, h_box * 0.92, rot_z=rot_z, bevel=0.0, col_fn=(0.88, 0.82, 0.76), mat="holz", tag=tag)
        for sx in (-1, 1):
            for sy in (-1, 1):
                add_beveled_box(buf, cp(sx * (hs - t * 0.46), sy * (hs - t * 0.46), h_box * 0.5), t, t, h_box, rot_z=rot_z, bevel=0.0, col_fn=(0.96, 0.91, 0.86), mat="holz", tag=tag)
        for sz_ in (t * 0.45, h_box - t * 0.45):
            for side in (-1, 1):
                add_beveled_box(buf, cp(0, side * (hs - t * 0.40), sz_), size * 0.98, t * 0.80, t * 0.84, rot_z=rot_z, bevel=0.0, col_fn=(0.98, 0.93, 0.88), mat="holz", tag=tag)
                add_beveled_box(buf, cp(side * (hs - t * 0.40), 0, sz_), t * 0.80, size * 0.98, t * 0.84, rot_z=rot_z, bevel=0.0, col_fn=(0.98, 0.93, 0.88), mat="holz", tag=tag)
        for side_v, is_x in ((-1, True), (-1, False), (1, True), (1, False)):
            if is_x:
                p0, p1 = cp(side_v * (hs - 0.022), -hs + t, t * 0.9), cp(side_v * (hs - 0.022), hs - t, h_box - t * 0.9)
            else:
                p0, p1 = cp(-hs + t, side_v * (hs - 0.022), t * 0.9), cp(hs - t, side_v * (hs - 0.022), h_box - t * 0.9)
            add_tube(buf, p0, p1, t * 0.36, t * 0.36, 4, (0.94, 0.88, 0.82), "holz", tag, rings=1, smooth=False)
        for sz_ in (t * 0.42, h_box - t * 0.42):
            for sx in (-1, 1):
                for sy in (-1, 1):
                    add_beveled_box(buf, cp(sx * (hs - 0.015), sy * (hs - 0.015), sz_), t * 1.15, t * 1.15, t * 0.52, rot_z=rot_z, bevel=0.0, col_fn=(0.94, 0.92, 0.90), mat="eisen", tag=tag)

    add_crate(7.35, -0.15, -0.015, 0.82, 0.28, open_top=False, tag="kisten")
    add_crate(7.38, -0.12, 0.79, 0.60, 0.76, open_top=True, tag="kisten")

    # Barrel shifted slightly away from crate stack so hoehlenlicht.json kisten cut sphere captures ONLY the 2 crates!
    bar_c = auf_boden(7.00, -1.62, -0.015)
    b_rows_v = []
    for i in range(8):
        t = i / 7.0
        rr = 0.29 + 0.058 * math.sin(t * math.pi)
        b_rows_v.append([bar_c + Vector((math.cos(2 * math.pi * k / 12) * rr * (1.0 - 0.018 * abs(math.sin(2 * math.pi * k / 12 * 6.0))),
                                         math.sin(2 * math.pi * k / 12) * rr * (1.0 - 0.018 * abs(math.sin(2 * math.pi * k / 12 * 6.0))),
                                         t * 0.92)) for k in range(12)])
    buf.add_grid(b_rows_v, lambda p, n: mixc((0.76, 0.70, 0.64), (1.0, 0.96, 0.92), 0.35 + 0.45 * max(0.0, n.z)),
                 smooth=False, mat="holz", tag="lager", closed_u=True, u_scale=2.0, v_scale=1.1)
    buf.add_face([bar_c + Vector((math.cos(2 * math.pi * k / 12) * 0.265, math.sin(2 * math.pi * k / 12) * 0.265, 0.87)) for k in range(12)],
                 (0.84, 0.78, 0.72), smooth=False, mat="holz", tag="lager")
    for hz in (0.10, 0.31, 0.61, 0.82):
        rr = 0.310 + 0.058 * math.sin((hz / 0.92) * math.pi)
        add_tube(buf, bar_c + Vector((0, 0, hz - 0.024)), bar_c + Vector((0, 0, hz + 0.024)), rr, rr, 12, (0.94, 0.92, 0.90), "eisen", "lager", rings=1, cap0=False, cap1=False, smooth=False)

    add_standing_sack(6.72, 1.24, 0.41, 0.34, 0.68, rot_z=0.45, seed=601, lean=(0.09, -0.06))
    add_lying_sack(6.28, 1.82, 0.74, 0.46, 0.34, rot_z=2.45, seed=602)
    rc = auf_boden(5.90, 0.78, 0.015)
    for k in range(14):
        t0, t1 = k / 14.0, (k + 1) / 14.0
        a0, a1 = t0 * math.pi * 5.2, t1 * math.pi * 5.2
        r0, r1 = 0.14 + 0.07 * t0, 0.14 + 0.07 * t1
        p0 = rc + Vector((math.cos(a0) * r0, math.sin(a0) * r0, 0.026 + 0.026 * math.floor(t0 * 2.5)))
        p1 = rc + Vector((math.cos(a1) * r1, math.sin(a1) * r1, 0.026 + 0.026 * math.floor(t1 * 2.5)))
        add_tube(buf, p0, p1, 0.024, 0.024, 5, (0.92, 0.88, 0.80), "sackleinen", "lager", rings=1, cap0=(k == 0), cap1=(k == 13))

    sk_c = auf_boden(6.05, -2.05, 0.105)
    bm_sk = bmesh.new()
    bmesh.ops.create_icosphere(bm_sk, subdivisions=2, radius=1.0)
    yaw_sk = 3.05
    cs, sn = math.cos(yaw_sk), math.sin(yaw_sk)
    socket_map = {}
    for v in bm_sk.verts:
        p = v.co.copy()
        x, y, z = p.x * 0.145, p.y * 0.122, p.z * 0.135
        in_cavity = 0.0
        if x > 0.04 and z < 0.02:
            x *= 1.42
            y *= 0.72
        for sy in (-0.046, 0.046):
            d_eye = math.hypot((y - sy) / 0.036, (z - 0.014) / 0.034)
            if x > 0.03 and d_eye < 1.0:
                depth = 1.0 - d_eye * d_eye
                x -= 0.072 * depth
                in_cavity = max(in_cavity, depth)
        if x > 0.06 and abs(y) < 0.024 and -0.052 < z < -0.002:
            nd = 1.0 - abs(y) / 0.024
            x -= 0.046 * nd
            in_cavity = max(in_cavity, nd * 0.85)
        if x > 0.05 and 0.036 < z < 0.072:
            x += 0.020
        if z < -0.078:
            z = -0.078
        wpos = sk_c + Vector((x * cs - y * sn, x * sn + y * cs, z))
        v.co = wpos
        socket_map[tuple(round(c, 4) for c in wpos)] = in_cavity
    def sk_col(p, n):
        k = socket_map.get(tuple(round(c, 4) for c in p), 0.0)
        base = mixc((0.58, 0.52, 0.44), (1.0, 0.96, 0.90), 0.35 + 0.55 * max(0.0, n.z))
        return mixc(base, (0.14, 0.11, 0.09), min(1.0, k * 1.15))
    buf.add_bmesh(bm_sk, sk_col, mat="knochen", tag="lager", smooth=True)

    for k, (ba, bb, bl, bd) in enumerate([
        ( 6.25, -2.42, 0.38,  0.4),
        ( 5.78, -2.35, 0.34,  1.8),
        ( 6.55, -2.85, 0.44, -0.7),
        ( 5.92, -3.02, 0.30,  2.5),
        ( 6.65, -1.82, 0.36,  1.1),
        ( 5.65, -2.72, 0.28, -1.5),
        ( 0.95, -4.15, 0.34,  0.9),
        ( 1.25, -4.32, 0.26, -0.5),
        ( 3.15,  3.62, 0.36,  1.2),
        ( 3.42,  3.48, 0.24, -0.8),
    ]):
        dv = Vector((math.cos(bd), math.sin(bd), 0.0)) * (bl * 0.5)
        e0, e1 = fight(ba, bb) - dv, fight(ba, bb) + dv
        e0.z = boden_z(e0.x, -e0.y) + 0.026
        e1.z = boden_z(e1.x, -e1.y) + 0.026
        add_tube(buf, e0, e1, 0.024, 0.020, 5, (0.94, 0.90, 0.84), "knochen", "lager", rings=1)
        for end in (e0, e1):
            bm_kn = bmesh.new()
            bmesh.ops.create_icosphere(bm_kn, subdivisions=1, radius=0.042)
            for v in bm_kn.verts:
                v.co = end + Vector((v.co.x * 1.1, v.co.y * 0.85, v.co.z * 0.78))
            buf.add_bmesh(bm_kn, (0.96, 0.92, 0.86), mat="knochen", tag="lager", smooth=True)

    # ------------------------------------------------------------------ Automated Checks
    check_wall_holes(buf)

    # Check exact kisten cut sphere (Godot coords: x=a, y=z, z=b -> Blender (a, -b, z))
    k_ctr_g = Vector((7.37, 0.72, -0.14))
    k_r = 1.00
    k_mats = ("holz", "eisen", "sackleinen")
    k_min_y = 999.0
    k_in_crates, k_in_other = 0, 0
    k_missed_crates = 0
    for fi, f in enumerate(buf.F):
        if buf.M[fi] not in k_mats:
            continue
        ins = all((Vector((buf.V[vi].x, buf.V[vi].z, -buf.V[vi].y)) - k_ctr_g).length <= k_r for vi in f)
        if buf.T[fi] == "kisten":
            if ins:
                k_in_crates += 1
                for vi in f:
                    k_min_y = min(k_min_y, buf.V[vi].z)
            else:
                k_missed_crates += 1
        elif ins:
            k_in_other += 1
    print(f"KISTEN_CUT_CHECK mitte={tuple(round(x,2) for x in k_ctr_g)} r={k_r}: crate_faces_in={k_in_crates}, crate_faces_missed={k_missed_crates}, foreign_faces_in={k_in_other}, min_z_blender={k_min_y:.3f}")
    assert k_missed_crates == 0 and k_in_other == 0, f"kisten cut sphere mismatch! missed={k_missed_crates}, foreign={k_in_other}"

    # Check visible combat lane floor heights (boden grid + exposed plate/chip tops >= -0.022 m; skirts stay buried!)
    boden_vz = [buf.V[vi].z for fi, f in enumerate(buf.F) if buf.T[fi] == "boden"
                for vi in f if abs(buf.V[vi].x) < 4.15 and abs(buf.V[vi].y) < 2.65]
    top_vz = [buf.V[vi].z for fi, f in enumerate(buf.F) if buf.T[fi] in ("boden", "platte", "geroell")
              for vi in f if abs(buf.V[vi].x) < 4.15 and abs(buf.V[vi].y) < 2.65 and buf.V[vi].z >= -0.023]
    print(f"FLOOR RELIEF COMBAT LANE: boden=[{min(boden_vz)*1000:.1f}, {max(boden_vz)*1000:.1f}] mm, exposed_all=[{min(top_vz)*1000:.1f}, {max(top_vz)*1000:.1f}] mm, span={(max(top_vz)-min(top_vz))*1000:.1f} mm")
    assert (max(top_vz) - min(top_vz)) <= 0.041, f"Combat lane relief > 40 mm: {(max(top_vz)-min(top_vz))*1000:.1f} mm"

    bad = [(buf.T[fi], buf.M[fi], tuple(round(c, 3) for c in buf.V[vi])) for fi, f in enumerate(buf.F) for vi in f
           if abs(buf.V[vi].x) < 4.15 and abs(buf.V[vi].y) < 2.65 and 0.028 < buf.V[vi].z < 3.60]
    print(f"SAFEZONE_VIOLATIONS (>28 mm..3.6 m): {len(bad)}")
    assert len(bad) == 0, f"Combat safezone violated: {bad[:8]}"

    # Check vertex color brightness (hoehle_farben_507.gd: >= 0.30 for 'feldstein' & 'erde')
    for mat_chk in ("feldstein", "erde"):
        ls = [0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
              for fi, cols in enumerate(buf.C) if buf.M[fi] == mat_chk for c in cols]
        mean_l = sum(ls) / max(1, len(ls))
        print(f"HOEHLEFARBE_PRECHECK {mat_chk}: mean_luma={mean_l:.3f} (min required 0.300)")
        assert mean_l >= 0.30, f"{mat_chk} too dark: {mean_l:.3f}"

    tris = sum(len(f) - 2 for f in buf.F)
    names = sorted(set(buf.M))
    tag_counts = {}
    for t, f in zip(buf.T, buf.F):
        tag_counts[t] = tag_counts.get(t, 0) + (len(f) - 2)
    print(f"HOEHLE lager Dreiecke {tris}, Verts {len(buf.V)}, Stoffe {names}")
    print("LAGER TAGS:", json.dumps(tag_counts, sort_keys=True))

    ob = buf.build_object(mats)
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    out_glb = os.path.join(out_dir, "kampfort-hoehle-lager.glb")
    bpy.ops.export_scene.gltf(
        filepath=out_glb,
        export_format="GLB",
        use_selection=True,
        export_vertex_color="ACTIVE",
        export_yup=True,
        export_image_format="AUTO",
    )

    # Matching schema for hoehlenlicht_quellen.gd & kampfort.gd
    fc_g = [round(fc.x, 3), round(fc.z, 3), round(-fc.y, 3)]
    info = dict(
        ort="lager",
        dreiecke=tris,
        stoffe=names,
        lampen=[
            dict(pos=[round(fc.x, 3), round(fc.z + 0.9, 3), round(-fc.y, 3)], farbe="FF9440", reichweite=11.0, staerke=2.2, art="feuer"),
            dict(pos=[0.5, 4.0, 0.0], farbe="FFC890", reichweite=8.5, staerke=0.55, art="kampf"),
        ],
        merk=[
            dict(name="Feuer", pos=[fc_g[0], round(fc_g[1] + 0.45, 3), fc_g[2]]),
            dict(name="Kisten", pos=[7.37, 0.9, -0.14]),
            dict(name="Sack", pos=[6.72, 0.5, 1.24]),
            dict(name="Schlaflager", pos=[6.58, 0.35, -3.82]),
            dict(name="Knochen", pos=[6.05, 0.3, -2.05]),
        ],
        hinweis="Lager R5+ playable: Lampen ueber hoehlenlicht.json (4 OmniLight3D, 0 neue Lampen), dreh_max_grad=85",
    )
    out_info = os.path.join(out_dir, "hoehle-info-lager.json")
    with open(out_info, "w", encoding="utf-8") as f:
        json.dump(info, f, indent=1)
    print("EXPORTED:", out_glb)
    print("SAVED INFO:", out_info)
    return out_glb, out_info


if __name__ == "__main__":
    import sys as _sys
    if "--only-tex" in _sys.argv:
        idx = _sys.argv.index("--only-tex")
        out_d = _sys.argv[idx + 1]
        generate_lager_textures(os.path.join(out_d, "tex_lager"))
        print("TEX_LAGER_DONE:", os.path.join(out_d, "tex_lager"))
    else:
        build_lager(os.environ.get("OUT", os.path.join(os.path.dirname(os.path.abspath(__file__)), "out")))

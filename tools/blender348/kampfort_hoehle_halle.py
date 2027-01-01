"""Build playable cave combat arena 'hoehle:halle' (Graks Halle) for kampfort_hoehle.py.

Styled after approved Kroggs Lager (kampfort_hoehle_lager.py) with:
- 360° watertight limestone cavern shell (wider and taller than Lager, cool slate-grey palette)
- Sculpted limestone wall masses, stepped ledges, stalactite-stalagmite columns, ceiling stalactites
- Cracked limestone flagstones & organic floor plates in the combat lane (strictly <= 11 mm in safezone)
- Tactical cover obstacles inside the 14 x 10 m arena (measured by kampfort_vermessen.gd):
    1. Tall limestone monolith/stalagmite buttress at (-0.15, -1.85), ~2.05 m high (full cover for humans >= 1.75 m + versteck >= 1.6 m)
    2. Half-height sculpted boulder at (-2.25, +2.85), ~1.08 m high (foreground-right by standing torch)
    3. Half-height sculpted boulder at (+1.25, +2.85), ~1.14 m high (mid-right flank)
    4. Half-height sculpted boulder at (+4.55, -3.45), ~1.16 m high (rear-left flank)
- Self-contained procedural textures ('hoehlengrund.png', 'balken.png') via numpy + PIL.
"""
import json
import math
import os
import random
import sys

import numpy as np

if "--only-tex" not in sys.argv:
    import bmesh
    import bpy
    from mathutils import Matrix, Vector

_HERE = os.path.dirname(os.path.abspath(__file__))
if _HERE not in sys.path:
    sys.path.insert(0, _HERE)

import kampfort_hoehle_lager as _lg

try:
    from PIL import Image
    _HAS_PIL = True
except ImportError:
    _HAS_PIL = False

FIRE_POS_A = 1.60
FIRE_POS_B = -3.60

SAFE_A = 5.20
SAFE_B = 3.55
SAFE_Z_MAX = 0.011

HOCH_HALLE = 11.4
HOCH_OUTER = 12.6

DAMP_SPOTS = [
    (0.45, 3.65, 0.95, 0.68),
    (-1.40, -3.85, 1.05, 0.72),
    (4.95, 2.15, 0.90, 0.65),
    (6.10, -1.45, 1.15, 0.85),
    (-3.20, -3.20, 1.10, 0.75),
]

# Tactical obstacles inside 14 x 10 m arena (strictly clear of all PARTY/FOES start & ambush spots)
TACTICAL_ROCKS = [
    # (name, a, b, rx, ry, height_m, seed, rot_z, kind)
    ("H1_monolith_hoch", -1.15, -2.55, 0.68, 0.56, 2.02, 4101, 0.52, "monolith"),
    ("H2_fels_vorne_rechts", -2.28, 2.82, 0.63, 0.52, 1.08, 4102, 1.12, "boulder"),
    ("H3_fels_mitte_rechts", 1.25, 2.85, 0.64, 0.52, 1.14, 4103, -0.58, "boulder"),
    ("H4_fels_hinten_links", 4.55, -3.45, 0.66, 0.54, 1.16, 4104, 0.84, "boulder"),
]

# Keep floor relief strictly flat under tactical rock footprints so their base sits cleanly
ROCK_LEVEL_CENTERS = [(a, b, max(rx, ry) + 0.35) for _, a, b, rx, ry, _, _, _, _ in TACTICAL_ROCKS]


def _build_steinplatte(tex_dir, n=512):
    """Procedural dark-warm limestone flagstone texture for 'boden' (distinct from earthy 'erde', never stark white)."""
    rng = np.random.default_rng(51237)
    g1 = _lg._fbm_img(n, n, 6, 6, 3, 601)
    g2 = _lg._fbm_img(n, n, 24, 24, 3, 617)
    speck = _lg._fbm_img(n, n, 64, 64, 2, 631)
    pore = np.clip((speck - 0.64) * 3.0, 0.0, 1.0) * 0.14
    v = 0.56 + 0.14 * (g1 - 0.5) + 0.12 * (g2 - 0.5) - pore
    rgb = np.stack([v * 0.94, v * 0.87, v * 0.78], axis=-1).clip(0.0, 1.0)
    _lg._save_rgb(tex_dir, "steinplatte", rgb)


def generate_halle_textures(tex_dir):
    os.makedirs(tex_dir, exist_ok=True)
    needed = ("hoehlengrund", "steinplatte", "balken")
    if not _HAS_PIL:
        missing = [n for n in needed if not os.path.exists(os.path.join(tex_dir, n + ".png"))]
        if missing:
            raise RuntimeError(f"PIL missing and textures not pre-generated: {missing}")
        return
    _lg._build_hoehlengrund(tex_dir, 512)
    _build_steinplatte(tex_dir, 512)
    # Dark cave-beam texture for wall torch handle ('balken')
    n = 512
    yy, xx = np.mgrid[0:n, 0:n].astype(np.float32) / n
    warp = _lg._fbm_img(n, n, 4, 2, 4, 122)
    rings = np.sin((xx * 18.0 + warp * 3.8) * 2.0 * np.pi) * 0.5 + 0.5
    fine = _lg._fbm_img(n, n, 8, 32, 3, 129)
    wood_t = np.clip(0.60 * fine + 0.40 * rings, 0.0, 1.0)
    rgb = np.array([0.14, 0.10, 0.07], np.float32) + np.array([0.22, 0.16, 0.10], np.float32) * wood_t[..., None]
    _lg._save_rgb(tex_dir, "balken", rgb)


def make_halle_materials(tex_dir):
    mats = {}
    for name in ("erde", "boden", "feldstein", "balken", "pilz", "flamme"):
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        nt = m.node_tree
        bsdf = nt.nodes["Principled BSDF"]
        bsdf.inputs["Roughness"].default_value = 1.0
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.0
        bsdf.inputs["Metallic"].default_value = 0.0
        if name == "erde":
            tp = os.path.join(tex_dir, "hoehlengrund.png")
            if os.path.exists(tp):
                img = bpy.data.images.load(tp, check_existing=True)
                tn = nt.nodes.new("ShaderNodeTexImage")
                tn.image = img
                nt.links.new(tn.outputs["Color"], bsdf.inputs["Base Color"])
        elif name == "boden":
            tp = os.path.join(tex_dir, "steinplatte.png")
            if os.path.exists(tp):
                img = bpy.data.images.load(tp, check_existing=True)
                tn = nt.nodes.new("ShaderNodeTexImage")
                tn.image = img
                nt.links.new(tn.outputs["Color"], bsdf.inputs["Base Color"])
        elif name == "balken":
            tp = os.path.join(tex_dir, "balken.png")
            if os.path.exists(tp):
                img = bpy.data.images.load(tp, check_existing=True)
                tn = nt.nodes.new("ShaderNodeTexImage")
                tn.image = img
                nt.links.new(tn.outputs["Color"], bsdf.inputs["Base Color"])
        elif name == "feldstein":
            bsdf.inputs["Base Color"].default_value = (0.38, 0.34, 0.30, 1.0)
        else:
            bsdf.inputs["Base Color"].default_value = (0.85, 0.85, 0.85, 1.0)
        mats[name] = m
    return mats


# ------------------------------------------------------------------ 360° Hall Shell
def shell_r(ang):
    adeg = math.degrees(ang)
    w_left = _lg.ss(-52.0, -84.0, adeg)
    w_right = _lg.ss(48.0, 78.0, adeg)
    w_back = max(w_left, w_right)
    # Keep left wall near -48 deg at ~12.4 m for wall torch framing, while receding rear cavern to ~16.0 m for deep column silhouette!
    recess = _lg.ss(-42.0, -18.0, adeg) * (1.0 - _lg.ss(14.0, 38.0, adeg))
    r_hall = (
        12.4
        + 3.6 * recess
        + 0.55 * math.cos(ang * 2.0 + 0.3)
        + 0.45 * (_lg.fbm(math.cos(ang) * 2.1, math.sin(ang) * 2.1, 151, 2) - 0.5)
    )
    r_outer = 17.5 + 0.65 * (_lg.fbm(math.cos(ang) * 2.4 + 2.7, math.sin(ang) * 2.4, 152, 2) - 0.5)
    return r_hall * (1.0 - w_back) + r_outer * w_back


def wall_dist(a, b):
    r = math.hypot(a, b)
    ang = math.atan2(b, a)
    return shell_r(ang) - r


def wand_punkt(ang, u_h):
    adeg = math.degrees(ang)
    r0 = shell_r(ang)
    w_outer = max(_lg.ss(-52.0, -84.0, adeg), _lg.ss(48.0, 78.0, adeg))
    z_max = HOCH_HALLE * (1.0 - w_outer) + HOCH_OUTER * w_outer
    z_eff = z_max * (1.0 - (1.0 - u_h) ** 1.60)
    z_warp = z_eff + 0.52 * (_lg.fbm(math.cos(ang) * 3.0, math.sin(ang) * 3.0, 144, 3) - 0.5)
    strata = (
        0.36 * math.sin(z_warp * 1.32)
        + 0.18 * math.sin(z_warp * 2.85 + 0.6)
        + 0.11 * math.cos(z_warp * 4.7 - 0.4)
    )
    crag = (_lg.ridged_fbm(math.cos(ang) * 4.2 + 1.4, z_eff * 0.34 + math.sin(ang) * 2.0, 111, 3) - 0.44) * 0.56
    micro = (_lg.fbm(ang * 7.2, z_eff * 0.70, 119, 2) - 0.5) * 0.18
    butt_l = math.exp(-((adeg + 44.0) / 10.0) ** 2) * 1.05 * (1.0 - _lg.ss(0.55, 0.90, u_h))
    butt_r = math.exp(-((adeg - 34.0) / 11.0) ** 2) * 0.90 * (1.0 - _lg.ss(0.55, 0.90, u_h))
    foot_env = (1.0 - _lg.ss(0.0, 0.22, u_h)) ** 1.55
    foot_lobe = 0.65 + 0.55 * _lg.fbm(math.cos(ang) * 5.0, math.sin(ang) * 5.0, 177, 3)
    foot_in = foot_env * foot_lobe * 1.12
    vault_in = _lg.ss(0.58, 1.0, u_h) ** 1.22
    push_in = (butt_l + butt_r + strata * 0.78 + crag + micro + foot_in) * (1.0 - vault_in)
    r_final = max(9.6, r0 - push_in)
    p_wall = _lg.fight(r_final * math.cos(ang), r_final * math.sin(ang), z_eff)
    if u_h < 0.02:
        p_wall.z = -0.35
    p_hub = _lg.fight(-1.8, 0.0, HOCH_OUTER + 0.95)
    return p_wall.lerp(p_hub, vault_in * 0.95)


# ------------------------------------------------------------------ Floor Relief & Colors
def damp_mask(a, b):
    w = 0.0
    for da0, db0, rx, ry in DAMP_SPOTS:
        d = math.hypot((a - da0) / rx, (b - db0) / ry) / (0.80 + 0.35 * _lg.fbm(a * 1.2, b * 1.2, 329, 2))
        w = max(w, 0.56 * _lg.ss(1.0, 0.25, d))
    wd = wall_dist(a, b)
    w = max(w, 0.70 * _lg.ss(2.6, 0.35, wd) * (0.45 + 0.55 * _lg.fbm(a * 0.9, b * 0.9, 331, 2)))
    return min(1.0, w)


def steine_ab(a, b):
    _, _, cid, edge = _lg.voronoi_ab(a, b, cell_m=1.55, seed=507)
    plate = _lg.ss(0.024, 0.125, edge)
    var = 0.84 + 0.16 * ((cid % 17) / 16.0)
    return plate * var, edge, cid


def flach_mask(a, b):
    return _lg.ss(0.0, 1.0, max((abs(a) - SAFE_A) / 1.35, (abs(b) - SAFE_B) / 1.35))


def prop_level_mask(a, b):
    df = math.hypot(a - FIRE_POS_A, b - FIRE_POS_B)
    m = 1.0 - _lg.ss(0.75, 1.30, df)
    for ra, rb, rr in ROCK_LEVEL_CENTERS:
        m = max(m, 1.0 - _lg.ss(rr * 0.7, rr * 1.15, math.hypot(a - ra, b - rb)))
    return m


def boden_z(a, b):
    f = flach_mask(a, b)
    st, edge, _ = steine_ab(a, b)
    lvl = prop_level_mask(a, b)

    d_hero = math.hypot(a + 3.2, b - 0.35)
    d_p0 = math.hypot(a + 3.2, b + 0.9)
    d_p1 = math.hypot(a + 3.2, b - 0.9)
    d_grak = math.hypot(a - 3.1, b)
    stance_calm = 1.0 - 0.55 * max(
        1.0 - _lg.ss(0.30, 0.75, d_hero),
        1.0 - _lg.ss(0.30, 0.75, d_p0),
        1.0 - _lg.ss(0.30, 0.75, d_p1),
        1.0 - _lg.ss(0.35, 0.85, d_grak),
    )
    joint_dip = -0.013 * (1.0 - _lg.ss(0.03, 0.14, edge))
    z_combat = (
        0.007 * (_lg.fbm(a * 0.80, b * 0.80, 121, 3) - 0.5)
        + joint_dip
        + 0.008 * (st - 0.45)
    ) * stance_calm * (1.0 - 0.75 * lvl) - 0.008 * (1.0 - lvl)

    z_outer = f * (
        0.24 * (_lg.fbm(a * 0.36, b * 0.36, 122, 3) - 0.46)
        + 0.11 * (_lg.fbm(a * 1.10, b * 1.10, 123, 3) - 0.5)
        + 0.038 * (st - 0.38)
    ) * (1.0 - lvl)

    wd = wall_dist(a, b)
    # Keep bank strictly outside 14x10 arena edge (wall_dist <= 2.4 means >= 10 m from center)
    bank = _lg.ss(2.60, -0.35, wd) * (0.52 + 0.42 * _lg.fbm(a * 0.52, b * 0.52, 307, 3)) * f * (1.0 - lvl)
    z = z_combat + z_outer + bank
    if (abs(a) <= SAFE_A + 0.15 and abs(b) <= SAFE_B + 0.15) or (-6.40 <= a <= -4.20 and abs(b) <= 2.50):
        z = max(-0.022, min(-0.002, z))
    return z


def auf_boden(a, b, dz=0.0):
    return _lg.fight(a, b, boden_z(a, b) + dz)


def floor_col_fn(p, n):
    """Cool slate-limestone cave floor with crisp fracture joints, damp seepage & campfire soot."""
    a, b = p.x, -p.y
    st, edge, cid = steine_ab(a, b)
    dm = damp_mask(a, b)
    wd = wall_dist(a, b)

    macro = 0.78 + 0.22 * (_lg.fbm(a * 0.40, b * 0.40, 125, 3) - 0.5)
    vein_mask = _lg.ss(0.42, 0.76, _lg.fbm(a * 0.52 + 1.9, b * 0.52 - 1.2, 241, 2))
    crack_dark = 1.0 - (1.0 - _lg.ss(0.015, 0.11, edge)) * 0.46 * vein_mask
    cool_k = (cid % 5) / 4.0
    stone_rgb = _lg.mixc((0.64, 0.62, 0.60), (0.80, 0.76, 0.72), cool_k)
    joint_rgb = (0.30, 0.28, 0.27)
    c = _lg.mixc(joint_rgb, stone_rgb, crack_dark)
    c = (c[0] * macro, c[1] * macro, c[2] * macro)

    lip = _lg.ss(0.05, 0.12, edge) * (1.0 - _lg.ss(0.14, 0.26, edge)) * 0.05 * vein_mask
    c = (min(1.0, c[0] + lip), min(1.0, c[1] + lip), min(1.0, c[2] + lip))

    # Subtle worn central fight lane
    lane = math.exp(-((b / 2.2) ** 2)) * (1.0 - _lg.ss(3.5, 6.0, abs(a)))
    c = _lg.mixc(c, (0.54, 0.50, 0.47), lane * 0.24)

    # Damp seepage
    c = _lg.mixc(c, (0.29, 0.30, 0.31), dm * 0.55)

    # Subtle cave moss near wall base
    moss_n = _lg.ss(0.55, 0.82, _lg.fbm(a * 1.6, b * 1.6, 134, 3))
    moss_w = moss_n * max(dm * 0.26, _lg.ss(1.90, 0.25, wd) * 0.58)
    c = _lg.mixc(c, (0.29, 0.35, 0.26), min(0.36, moss_w))

    # Campfire soot & ash around (1.60, -3.60)
    df = math.hypot((a - FIRE_POS_A) * 0.88, (b - FIRE_POS_B) * 0.96)
    ash_n = _lg.fbm(a * 2.1, b * 2.1, 188, 3)
    char_core = 1.0 - _lg.ss(0.35, 0.96, df - 0.20 * (ash_n - 0.5))
    ash_ring = (1.0 - _lg.ss(0.62, 2.05, df - 0.35 * (ash_n - 0.5))) * (1.0 - char_core * 0.65)
    c = _lg.mixc(c, (0.48, 0.48, 0.50), ash_ring * 0.65)
    c = _lg.mixc(c, (0.16, 0.15, 0.16), char_core * 0.82)

    # Base AO around tactical obstacles and outer walls
    rock_ao = 1.0
    for _, ra, rb, rx, ry, _, _, _, _ in TACTICAL_ROCKS:
        dr = math.hypot((a - ra) / (rx * 1.55), (b - rb) / (ry * 1.55))
        rock_ao = min(rock_ao, 1.0 - 0.34 * (1.0 - _lg.ss(0.65, 1.35, dr)))
    wall_ao = 1.0 - 0.38 * _lg.ss(2.10, 0.05, wd)
    k = wall_ao * rock_ao
    return (max(0.16, min(1.0, c[0] * k)), max(0.16, min(1.0, c[1] * k)), max(0.16, min(1.0, c[2] * k)))


def rock_col_fn(base_lo=0.40, base_hi=0.68, wall_ao=True, moss_base=False):
    def fn(p, n):
        strata = 0.5 + 0.5 * math.sin(p.z * 1.55 + _lg.fbm(p.x * 0.28, p.y * 0.28, 131) * 3.1)
        crag = _lg.ridged_fbm(p.x * 0.44 + p.z * 0.18, p.y * 0.44 + p.z * 0.26, 117, 3)
        t = 0.38 + 0.26 * max(0.0, n.z) + 0.16 * strata + 0.16 * (crag - 0.42)
        if wall_ao:
            base_dark = _lg.ss(0.0, 1.35, p.z) * 0.32 + 0.68
            under_dark = 1.0 - 0.24 * max(0.0, -n.z)
            t *= base_dark * under_dark
        t = max(0.0, min(1.0, t))
        v = base_lo + (base_hi - base_lo) * t
        c = (v * 1.00, v * 0.94, v * 0.87)
        if moss_base:
            mw = _lg.ss(0.75, 0.05, p.z) * _lg.ss(0.50, 0.80, _lg.fbm(p.x * 0.9, p.y * 0.9, 124, 2))
            c = _lg.mixc(c, (0.28, 0.34, 0.21), mw * 0.52)
        return c
    return fn


def monolith_col_fn(base_lo=0.68, base_hi=0.95):
    """Moderately lighter, warm matte limestone tone for the tall cover monolith so it separates from the dark cave rear wall."""
    def fn(p, n):
        strata = 0.5 + 0.5 * math.sin(p.z * 2.10 + _lg.fbm(p.x * 0.45, p.y * 0.45, 137) * 2.8)
        crag = _lg.ridged_fbm(p.x * 0.72 + p.z * 0.24, p.y * 0.72 + p.z * 0.30, 119, 3)
        ridge = max(0.0, crag - 0.36) * 0.45
        top_lift = _lg.ss(0.15, 1.75, p.z) * 0.16
        t = 0.42 + 0.22 * max(0.0, n.z) + 0.16 * strata + ridge + top_lift
        base_ao = _lg.ss(0.0, 0.48, p.z) * 0.10 + 0.90
        under_ao = 1.0 - 0.14 * max(0.0, -n.z)
        t = max(0.0, min(1.0, t * base_ao * under_ao))
        v = base_lo + (base_hi - base_lo) * t
        return (min(1.0, v * 1.00), min(1.0, v * 0.92), min(1.0, v * 0.81))
    return fn


def slab_col_fn(base_lo=0.48, base_hi=0.72, tint=(0.95, 0.90, 0.84), damp=0.0):
    def fn(p, n):
        crag = _lg.ridged_fbm(p.x * 0.9 + p.z * 0.4, p.y * 0.9, 117, 2)
        side_ao = 0.58 + 0.42 * max(0.0, n.z)
        v = (base_lo + (base_hi - base_lo) * (0.45 + 0.35 * max(0.0, n.z) + 0.20 * (crag - 0.4))) * side_ao
        v *= (1.0 - 0.30 * damp)
        return (min(1.0, v * tint[0]), min(1.0, v * tint[1]), min(1.0, v * tint[2]))
    return fn


# ------------------------------------------------------------------ Local Floor Slabs (calling Halle's boden_z!)
def _clamp_safe_pt(p):
    in_main = (abs(p.x) <= SAFE_A + 0.15 and abs(p.y) <= SAFE_B + 0.15)
    in_back = (-6.30 <= p.x <= -4.20 and abs(p.y) <= 2.45)
    if in_main or in_back:
        p.z = min(SAFE_Z_MAX, p.z)
    return p


def _build_plate_from_poly2d(buf, a, b, poly2d, height_above, sink_depth, rot_z=0.0, tilt_a=0.0, tilt_b=0.0,
                             seed=0, col_fn=None, rim_col_fn=None, alpha=0.0, tag="platte",
                             bevel_ratio=0.86, base_skirt=1.10, is_crack_edge=None):
    if len(poly2d) < 3:
        return
    rl = random.Random(seed * 73 + 17)
    base_z = boden_z(a, b)
    R = Matrix.Rotation(rot_z, 3, "Z") @ Matrix.Rotation(tilt_a, 3, "Y") @ Matrix.Rotation(tilt_b, 3, "X")
    in_lane = (abs(a) < SAFE_A and abs(b) < SAFE_B)
    h_top = min(SAFE_Z_MAX + 0.002, height_above) if in_lane else height_above
    c_pos = _lg.fight(a, b, base_z)
    cx = sum(p[0] for p in poly2d) / len(poly2d)
    cy = sum(p[1] for p in poly2d) / len(poly2d)
    ring_bot, ring_mid, ring_top = [], [], []
    segs = len(poly2d)
    for k, (lx, ly) in enumerate(poly2d):
        dx_c, dy_c = lx - cx, ly - cy
        cracked = bool(is_crack_edge and is_crack_edge[k])
        br = 0.93 if cracked else bevel_ratio
        dz = rl.uniform(-0.003, 0.002) if in_lane else rl.uniform(-0.008, 0.008)
        p_bot = c_pos + R @ Vector((cx + dx_c * (1.03 if cracked else base_skirt), cy + dy_c * (1.03 if cracked else base_skirt), -sink_depth))
        p_mid = c_pos + R @ Vector((cx + dx_c * (0.98 if cracked else 1.00), cy + dy_c * (0.98 if cracked else 1.00), h_top * 0.45 + dz))
        p_top = c_pos + R @ Vector((cx + dx_c * br, cy + dy_c * br, h_top + dz))
        _clamp_safe_pt(p_mid)
        _clamp_safe_pt(p_top)
        if abs(p_bot.x) <= SAFE_A + 0.15 and abs(p_bot.y) <= SAFE_B + 0.15:
            p_bot.z = min(SAFE_Z_MAX - 0.015, p_bot.z)
        ring_bot.append(p_bot)
        ring_mid.append(p_mid)
        ring_top.append(p_top)
    side_cfn = rim_col_fn or col_fn
    for k in range(segs):
        kn = (k + 1) % segs
        buf.add_face([ring_bot[k], ring_bot[kn], ring_mid[kn], ring_mid[k]], side_cfn, smooth=False, alpha=alpha, mat="boden", tag=tag)
        buf.add_face([ring_mid[k], ring_mid[kn], ring_top[kn], ring_top[k]], side_cfn, smooth=False, alpha=alpha, mat="boden", tag=tag)
    top_c = c_pos + R @ Vector((cx, cy, h_top + (0.001 if in_lane else 0.004)))
    _clamp_safe_pt(top_c)
    for k in range(segs):
        kn = (k + 1) % segs
        buf.add_face([ring_top[k], ring_top[kn], top_c], col_fn, smooth=False, alpha=alpha, mat="boden", tag=tag)


def add_flagstone_plate(buf, a, b, rx, ry, height_above, sink_depth, rot_z=0.0, tilt_a=0.0, tilt_b=0.0, seed=0,
                        col_fn=None, rim_col_fn=None, alpha=0.0, tag="platte", segs=8, bevel_ratio=0.86, base_skirt=1.10):
    rl = random.Random(seed * 71 + 19)
    poly = []
    for k in range(segs):
        ang = 2.0 * math.pi * k / segs + rl.uniform(-0.26, 0.26)
        crag = rl.uniform(0.62, 1.32)
        poly.append((math.cos(ang) * rx * crag, math.sin(ang) * ry * crag))
    _build_plate_from_poly2d(buf, a, b, poly, height_above, sink_depth, rot_z, tilt_a, tilt_b, seed,
                             col_fn, rim_col_fn, alpha, tag, bevel_ratio, base_skirt)


def add_cracked_slab(buf, a, b, rx, ry, height_above, sink_depth, rot_z=0.0, split_ang=0.4,
                     pieces=2, gap=0.055, seed=0, col_fn=None, rim_col_fn=None, crack_rim_fn=None,
                     alpha=0.0, tag="platte", segs=11, bevel_ratio=0.84):
    rl = random.Random(seed * 89 + 31)
    poly = []
    for k in range(segs):
        ang = 2.0 * math.pi * k / segs + rl.uniform(-0.18, 0.18)
        crag = rl.uniform(0.70, 1.24)
        poly.append((math.cos(ang) * rx * crag, math.sin(ang) * ry * crag))

    nx, ny = math.cos(split_ang), math.sin(split_ang)
    d0 = rl.uniform(-0.16, 0.16) * min(rx, ry)
    p_a = _lg._clip_poly_halfplane(poly, nx, ny, d0 - gap * 0.42)
    p_b = _lg._clip_poly_halfplane(poly, -nx, -ny, -d0 - gap * 0.58)
    cuts = [(nx, ny, d0, gap)]
    parts = [(p_a, -nx * gap * 0.25, -ny * gap * 0.25, 0.0), (p_b, nx * gap * 0.25, ny * gap * 0.25, 0.002)]

    if pieces >= 3 and len(p_b) >= 4:
        ang2 = split_ang + rl.uniform(1.15, 1.95)
        n2x, n2y = math.cos(ang2), math.sin(ang2)
        cxb = sum(p[0] for p in p_b) / len(p_b)
        cyb = sum(p[1] for p in p_b) / len(p_b)
        d2 = n2x * cxb + n2y * cyb + rl.uniform(-0.10, 0.10) * min(rx, ry)
        gap2 = gap * rl.uniform(0.62, 1.28)
        p_b1 = _lg._clip_poly_halfplane(p_b, n2x, n2y, d2 - gap2 * 0.45)
        p_b2 = _lg._clip_poly_halfplane(p_b, -n2x, -n2y, -d2 - gap2 * 0.55)
        if len(p_b1) >= 3 and len(p_b2) >= 3:
            cuts.append((n2x, n2y, d2, gap2))
            parts = [
                (p_a, -nx * gap * 0.22, -ny * gap * 0.22, 0.000),
                (p_b1, nx * gap * 0.18 - n2x * gap2 * 0.22, ny * gap * 0.18 - n2y * gap2 * 0.22, 0.0025),
                (p_b2, nx * gap * 0.22 + n2x * gap2 * 0.30, ny * gap * 0.22 + n2y * gap2 * 0.30, -0.0015),
            ]

    for pi, (pp, ox, oy, dh) in enumerate(parts):
        if len(pp) < 3:
            continue
        jag_pp = _lg._jagged_crack_subdivide(pp, cuts, seed)
        shifted = [(vx + ox, vy + oy) for vx, vy in jag_pp]
        ta = rl.uniform(-0.006, 0.006)
        tb = rl.uniform(-0.006, 0.006)
        cr_flags = [any(abs(nx_c * vx + ny_c * vy - d_c) < gap_c * 2.4 for nx_c, ny_c, d_c, gap_c in cuts) for vx, vy in jag_pp]
        _build_plate_from_poly2d(
            buf, a, b, shifted, height_above + dh, sink_depth,
            rot_z=rot_z, tilt_a=ta, tilt_b=tb, seed=seed + pi * 17,
            col_fn=col_fn, rim_col_fn=(crack_rim_fn or rim_col_fn),
            alpha=alpha, tag=tag, bevel_ratio=bevel_ratio, base_skirt=1.08, is_crack_edge=cr_flags,
        )


def add_wall_block(buf, ang, z_bot, z_top, width_m, depth_out, tilt=0.0, seed=0, col_fn=None, alpha=1.0, tag="wandblock"):
    rl = random.Random(seed * 131 + 7)
    r_shell = shell_r(ang)
    p_base = Vector((math.cos(ang) * (r_shell + 0.35), -math.sin(ang) * (r_shell + 0.35), 0.5 * (z_bot + z_top)))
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
        crag = 1.0 + 0.26 * (_lg.ridged_fbm(p.x * 1.6 + seed * 2.1, p.z * 1.9 + p.y * 1.3, seed, 3) - 0.45)
        wx = p.x * rx * crag * strata_k
        wy = p.y * ry * crag
        wz = p.z * rz * (0.94 + 0.14 * crag)
        v.co = p_base + (rot_m @ tilt_m @ Vector((wx, wy, wz))) + rad_in * (depth_out * 0.28)
    buf.add_bmesh(bm, col_fn, mat="feldstein", tag=tag, smooth=True, alpha=alpha)


# ------------------------------------------------------------------ Tactical Cave Rocks & Monoliths
def add_tactical_boulder(buf, a, b, rx, ry, height_m, seed=0, rot_z=0.0, col_fn=None, tag="hindernis"):
    """Sculpted half-height faceted cave limestone boulder (1.0–1.2 m) firmly grounded in the cave floor."""
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=2, radius=1.0)
    rl = random.Random(seed * 97 + 19)
    planes = [
        (Vector((rl.uniform(-1.0, 1.0), rl.uniform(-1.0, 1.0), rl.uniform(-0.15, 1.0))).normalized(), rl.uniform(0.60, 0.84))
        for _ in range(7)
    ]
    ca, sa = math.cos(rot_z), math.sin(rot_z)
    base_z = boden_z(a, b) - 0.08
    # Normalize height after carving so top reaches exact target height_m above floor (0.0)
    raw = []
    for v in bm.verts:
        p = v.co.copy()
        for n, d in planes:
            dot = p.dot(n)
            if dot > d:
                p -= n * (dot - d) * 0.78
        strata = 1.0 + 0.08 * math.sin(p.z * 6.0 + seed * 0.9)
        crag = 1.0 + 0.22 * (_lg.ridged_fbm(p.x * 1.5 + seed * 2.7, p.y * 1.5 + p.z * 1.7, seed, 3) - 0.45)
        x = p.x * rx * crag * strata
        y = p.y * ry * crag * strata
        z = p.z * crag
        raw.append((v, x, y, z))
    z_min = min(z for _, _, _, z in raw)
    z_max = max(z for _, _, _, z in raw)
    span_z = max(0.1, z_max - z_min)
    for v, x, y, z in raw:
        tz = (z - z_min) / span_z
        # Broad grounded base flare, slightly tapered fractured crown
        taper = 1.08 - 0.24 * (tz ** 1.4)
        zz = base_z + tz * (height_m + 0.08)
        v.co = _lg.fight(a, b, 0.0) + Vector(((x * ca - y * sa) * taper, (x * sa + y * ca) * taper, zz))
    buf.add_bmesh(bm, col_fn, mat="feldstein", tag=tag, smooth=False, alpha=0.0)


def add_tactical_monolith(buf, a, b, rx, ry, height_m, seed=0, rot_z=0.0, col_fn=None, tag="hindernis"):
    """Tall craggy limestone stalagmite/rock spur (~2.0 m) giving full human cover & stealth.
    Built as a single solid mesh with an asymmetric rock shoulder and jagged ridge crest; last
    vertical band spans 1.48 m -> height_m so kampfort_vermessen (HOCH=1.6) reads full height!
    """
    base_z = boden_z(a, b) - 0.10
    ca, sa = math.cos(rot_z), math.sin(rot_z)
    segs = 16
    # Keep last vertical band spanning ~1.48 m -> height_m so kampfort_vermessen (HOCH=1.6) measures full top!
    z_fracs = [0.0, 0.16, 0.36, 0.54, 0.70, 1.0]
    rows = []
    for ri, tz in enumerate(z_fracs):
        zz = base_z + tz * (height_m + 0.08)
        # Craggy stepped rock buttress: broad shelf lower down (up to tz~0.5), tapered rocky spire above
        flare = 1.20 * math.exp(-tz * 4.2)
        shoulder = 0.24 * math.exp(-((tz - 0.34) / 0.19) ** 2)
        body = 0.94 * (1.0 - 0.44 * (tz ** 1.25)) + flare * 0.26
        # Slight natural rock lean toward crest
        lean_x = 0.11 * (tz ** 1.4)
        lean_y = -0.07 * (tz ** 1.2)
        ring = []
        for k in range(segs):
            ang = 2.0 * math.pi * k / segs
            # Asymmetric buttress lobe on one side breaks straight obelisk look
            sh_lobe = shoulder * max(0.0, math.cos(ang - 0.65))
            strata = 1.0 + 0.09 * math.sin(tz * 11.5 + seed * 0.4)
            flute = (
                1.0
                + 0.18 * math.cos(ang * 3.0 + seed * 0.7 + tz * 1.1)
                + 0.13 * math.sin(ang * 5.0 - seed * 1.1)
                + 0.11 * (_lg.ridged_fbm(math.cos(ang) * 1.9 + seed, math.sin(ang) * 1.9 + tz * 1.8, seed, 2) - 0.44)
            )
            lx = math.cos(ang) * rx * (body + sh_lobe) * flute * strata + lean_x
            ly = math.sin(ang) * ry * (body + sh_lobe * 0.75) * flute * strata + lean_y
            wx = lx * ca - ly * sa
            wy = lx * sa + ly * ca
            # Jagged oblique crest (higher spine on one side, still <= height_m+0.12)
            dz = (0.14 * math.cos(ang - 0.3) + 0.06 * math.sin(ang * 3.0 + seed)) if ri == len(z_fracs) - 1 else 0.0
            ring.append(_lg.fight(a, b, 0.0) + Vector((wx, wy, zz + dz)))
        rows.append(ring)
    buf.add_grid(rows, col_fn, smooth=False, alpha=0.0, mat="feldstein", tag=tag, closed_u=True, flip=False)
    top_c = _lg.fight(a, b, height_m + 0.14) + Vector((0.08 * ca, 0.08 * sa, 0.0))
    top_r = rows[-1]
    for k in range(segs):
        kn = (k + 1) % segs
        buf.add_face([top_r[k], top_r[kn], top_c], col_fn, smooth=False, alpha=0.0, mat="feldstein", tag=tag)


def add_halle_column(buf, a, b, r_base, height_m, seed=0, col_fn=None):
    """Grand stalactite-stalagmite cavern column (waist in middle, flared base and ceiling crown)."""
    z0 = boden_z(a, b) - 0.25
    segs = 12
    rings = []
    for i in range(14):
        t = i / 13.0
        z = z0 + (height_m + 0.5) * t
        waist = 1.0 - 0.42 * math.exp(-((t - 0.54) / 0.19) ** 2)
        flare = 1.0 + 0.85 * max(t - 0.78, 0.0) * 4.5 + 0.65 * max(0.16 - t, 0.0) * 5.2
        rr = r_base * waist * flare
        ring = []
        for k in range(segs):
            ang = 2.0 * math.pi * k / segs
            flute = 1.0 + 0.14 * math.sin(z * 2.1 + k * 1.3 + seed) + 0.09 * math.cos(ang * 4.0 + seed)
            ring.append(_lg.fight(a, b, z) + Vector((math.cos(ang) * rr * flute, math.sin(ang) * rr * flute, 0.0)))
        rings.append(ring)
    buf.add_grid(rings, col_fn, smooth=True, alpha=1.0, mat="feldstein", tag="saeule", closed_u=True, flip=False)


def add_wall_torch(buf, a, b, z_h, yaw_in):
    """Wall torch bracket + wooden shaft + flame cone (flamme stripped by hoehlenlicht.gd, replaced by shader flame)."""
    p = _lg.fight(a, b, z_h)
    inn = Vector((math.cos(yaw_in), math.sin(yaw_in), 0.0)).normalized()
    q = p + inn * 0.52 + Vector((0, 0, 0.16))
    _lg.add_tube(buf, q - Vector((0, 0, 0.56)) - inn * 0.12, q, 0.068, 0.056, 7, (0.92, 0.86, 0.78), "balken", "fackel", rings=2)
    _lg.add_tube(buf, p - inn * 0.05 - Vector((0, 0, 0.34)), q - Vector((0, 0, 0.28)), 0.032, 0.028, 6, (0.24, 0.22, 0.20), "feldstein", "fackel", rings=1)
    # Small flame cone marker (stripped by hoehlenlicht.gd)
    r_fl = 0.11
    h_fl = 0.42
    pts = []
    for i in range(4):
        t = i / 3.0
        rr = r_fl * (1.0 - t) + 0.008
        pts.append([q + Vector((math.cos(2 * math.pi * k / 6) * rr, math.sin(2 * math.pi * k / 6) * rr, t * h_fl)) for k in range(6)])
    buf.add_grid(pts, lambda v, n: _lg.mixc((1.0, 0.78, 0.38), (1.0, 0.48, 0.12), _lg.ss(q.z, q.z + h_fl, v.z)),
                 smooth=True, mat="flamme", tag="flamme", closed_u=True)
    return q


def add_mushroom_cluster(buf, a, b, cyan=True, seed=70):
    """Procedural glowing cave mushrooms nestled into rocky corners."""
    rl = random.Random(seed)
    col_cap = (0.48, 0.94, 0.88) if cyan else (0.76, 0.60, 0.98)
    col_stem = (0.32, 0.56, 0.54) if cyan else (0.48, 0.38, 0.62)
    for m in range(6):
        da = rl.uniform(-0.42, 0.42)
        db = rl.uniform(-0.42, 0.42)
        q = auf_boden(a + da, b + db, -0.02)
        h = rl.uniform(0.14, 0.26)
        r_cap = rl.uniform(0.08, 0.15)
        lean = Vector((rl.uniform(-0.04, 0.04), rl.uniform(-0.04, 0.04), h))
        _lg.add_tube(buf, q, q + lean, 0.022, 0.016, 6, col_stem, "pilz", "pilz", rings=1, cap0=False)
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=1, radius=1.0)
        for v in bm.verts:
            v.co = q + lean + Vector((v.co.x * r_cap, v.co.y * r_cap, max(-0.02, v.co.z * r_cap * 0.48)))
        buf.add_bmesh(bm, col_cap, mat="pilz", tag="pilz", smooth=True)


# ------------------------------------------------------------------ Build Playable Halle
def build_halle(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    tex_dir = os.path.join(out_dir, "tex_halle")
    generate_halle_textures(tex_dir)

    bpy.ops.wm.read_factory_settings(use_empty=True)
    mats = make_halle_materials(tex_dir)
    buf = _lg.MeshBuf("Hoehle")

    # 1. 360° WATERTIGHT CAVERN SHELL
    U_N = 28
    ang_vals = []
    for i in range(72):
        ang_vals.append(math.radians(-65.0 + 120.0 * i / 72.0))
    for i in range(36):
        ang_vals.append(math.radians(55.0 + 240.0 * i / 36.0))
    ang_vals = sorted(((a + math.pi) % (2.0 * math.pi)) - math.pi for a in ang_vals)

    rows = [[wand_punkt(ang, i / (U_N - 1)) for ang in ang_vals] for i in range(U_N)]
    shell_pts = [p for row in rows for p in row]
    buf.add_grid(rows, rock_col_fn(base_lo=0.32, base_hi=0.56, wall_ao=True, moss_base=True),
                 smooth=True, alpha=1.0, mat="feldstein", tag="wand", closed_u=True, flip=False)
    top_hub = _lg.fight(-1.8, 0.0, HOCH_OUTER + 1.05)
    top_row = rows[-1]
    for j in range(len(ang_vals)):
        jn = (j + 1) % len(ang_vals)
        buf.add_face([top_row[j], top_row[jn], top_hub],
                     rock_col_fn(base_lo=0.34, base_hi=0.52, wall_ao=False),
                     smooth=True, alpha=1.0, mat="feldstein", tag="decke")
        shell_pts.append(top_hub)

    # 2. FLOOR GRID ('erde' with seamless cracked gritty hoehlengrund.png)
    def make_axis_samples(lo_out, lo_in, hi_in, hi_out, n_lo, n_in, n_hi):
        pts = []
        for i in range(n_lo):
            pts.append(lo_out + (lo_in - lo_out) * i / n_lo)
        for i in range(n_in + 1):
            pts.append(lo_in + (hi_in - lo_in) * i / n_in)
        for i in range(1, n_hi + 1):
            pts.append(hi_in + (hi_out - hi_in) * i / n_hi)
        return sorted(set(round(x, 3) for x in pts))

    a_vals = make_axis_samples(-19.0, -6.2, 9.6, 15.5, 9, 48, 6)
    b_vals = make_axis_samples(-19.0, -7.2, 7.2, 19.0, 8, 46, 8)
    frows = [[_lg.fight(a, b, boden_z(a, b)) for b in b_vals] for a in a_vals]
    buf.add_grid(frows, floor_col_fn, smooth=True, alpha=1.0, mat="erde", tag="boden")

    # 3. SCULPTED CAVERN WALL ROCK MASSES & OUTER LEDGES (outside 14 x 10 m field)
    wall_blocks = [
        (-56.0, -0.35, 3.60, 2.50, 1.00,  0.07, 1701),
        (-33.0, -0.35, 3.20, 2.20, 0.90, -0.06, 1702),
        (-18.0, -0.35, 4.10, 2.40, 1.05,  0.08, 1703),
        ( -2.0, -0.35, 3.80, 2.60, 1.00, -0.05, 1704),
        ( 16.0, -0.35, 3.40, 2.30, 0.95,  0.06, 1705),
        ( 33.0, -0.35, 4.30, 2.50, 1.05, -0.07, 1706),
        ( 52.0, -0.35, 3.70, 2.80, 0.95,  0.05, 1707),
        ( 74.0, -0.35, 4.20, 3.20, 1.05, -0.08, 1708),
        (-74.0, -0.35, 4.10, 3.10, 1.00,  0.06, 1709),
        (-95.0,  0.00, 4.50, 3.60, 1.05, -0.05, 1710),
        ( 95.0,  0.00, 4.40, 3.50, 1.00,  0.06, 1711),
        (-125.0, 0.40, 5.00, 4.00, 0.95, -0.06, 1712),
        ( 125.0, 0.40, 4.90, 4.00, 0.95,  0.05, 1713),
        ( 162.0, 0.00, 4.80, 4.40, 1.05,  0.04, 1714),
        (-24.0,  3.20, 6.20, 2.40, 0.90, -0.07, 1715),
        ( 24.0,  3.10, 6.00, 2.30, 0.92,  0.08, 1716),
    ]
    for adeg, zb, zt, wm, dout, tlt, sd in wall_blocks:
        add_wall_block(buf, math.radians(adeg), zb, zt, wm, dout, tilt=tlt, seed=sd,
                       col_fn=rock_col_fn(0.38, 0.64, wall_ao=True, moss_base=True), alpha=1.0, tag="wandblock")

    # Outer stepped rock shelves (strictly outside 14x10 arena)
    ledge_specs = [
        ( 9.4, -9.2, -0.35, 0.52, 3.4, 2.2, -0.25, 1831),
        (11.0, -5.8, -0.35, 0.78, 3.2, 2.0,  0.22, 1832),
        ( 9.8,  5.6, -0.35, 0.62, 3.6, 2.2, -0.18, 1833),
        ( 6.8,  7.4, -0.35, 0.48, 3.0, 2.0,  0.30, 1834),
        (-2.2, -9.6, -0.35, 0.54, 4.0, 2.4,  0.24, 1835),
        (-2.8,  9.8, -0.35, 0.50, 3.8, 2.3, -0.22, 1836),
    ]
    for ca, cb, zb, zt, la, lb, rz, sd in ledge_specs:
        _lg.add_rock_slab_ledge(buf, ca, cb, zb, zt, la, lb, rot_z=rz, seed=sd,
                                 col_fn=rock_col_fn(0.40, 0.66, wall_ao=True, moss_base=True), alpha=1.0)

    # 3b. GRAND STALACTITE-STALAGMITE COLUMNS (framing the hall outside 14x10, clear of wall torch & mushrooms, deep dark wall behind!)
    hall_columns = [
        ( 7.35, -6.25, 0.72, HOCH_HALLE * 1.12, 2101),
        ( 8.85, -4.35, 0.68, HOCH_HALLE * 1.15, 2102),
        ( 8.55,  1.15, 0.72, HOCH_HALLE * 1.14, 2103),
        ( 7.90,  5.80, 0.70, HOCH_HALLE * 1.12, 2104),
    ]
    for ca, cb, cr, ch, sd in hall_columns:
        add_halle_column(buf, ca, cb, cr, ch, seed=sd,
                         col_fn=rock_col_fn(0.46, 0.74, wall_ao=True, moss_base=True))

    # 3c. ORGANIC BROKEN LIMESTONE FLOOR SLABS (material 'boden', combat lane strictly <= 11 mm!)
    def make_slab_cols(idx_seed, dm, soft_blend=False):
        tint = _lg.mixc((0.90, 0.85, 0.79), (0.98, 0.91, 0.83), (idx_seed % 7) / 6.0)
        if soft_blend:
            return (
                slab_col_fn(0.44, 0.64, tint=tint, damp=dm * 0.72),
                slab_col_fn(0.35, 0.52, tint=tint, damp=dm * 0.74),
                slab_col_fn(0.24, 0.40, tint=tint, damp=dm * 0.76),
            )
        return (
            slab_col_fn(0.46, 0.67, tint=tint, damp=dm * 0.70),
            slab_col_fn(0.24, 0.40, tint=tint, damp=dm * 0.76),
            slab_col_fn(0.20, 0.35, tint=tint, damp=dm * 0.78),
        )

    cracked_banks = [
        (-3.65,  0.42, 1.38, 1.02, 0.0095,  0.22,  0.65, 3, 0.048, 2201, True),
        (-2.10,  1.88, 1.24, 0.88, 0.0108, -0.35,  1.10, 2, 0.055, 2202, False),
        ( 0.52,  0.35, 1.48, 1.04, 0.0102,  0.48, -0.52, 3, 0.052, 2203, True),
        (-0.32,  2.24, 1.16, 0.76, 0.0092,  0.14,  0.88, 2, 0.036, 2204, True),
        ( 2.48,  0.08, 1.34, 0.96, 0.0098, -0.20,  1.32, 2, 0.030, 2205, True),
        (-2.85, -1.78, 1.18, 0.74, 0.0104,  0.62, -0.78, 2, 0.068, 2206, False),
        (-4.58,  1.65, 1.08, 0.78, 0.0090, -0.45,  0.40, 2, 0.044, 2207, False),
        ( 3.90, -1.10, 1.26, 0.86, 0.0096,  0.30,  0.90, 2, 0.046, 2208, True),
    ]
    for ci, (fa, fb, rx, ry, h_ab, rz, sp_a, pcs, gap, sd, sb) in enumerate(cracked_banks):
        dm = damp_mask(fa, fb)
        cfn, rfn, crfn = make_slab_cols(ci, dm, soft_blend=sb)
        add_cracked_slab(
            buf, fa, fb, rx, ry, h_ab, sink_depth=0.048,
            rot_z=rz, split_ang=sp_a, pieces=pcs, gap=gap, seed=sd,
            col_fn=cfn, rim_col_fn=rfn, crack_rim_fn=crfn,
            alpha=0.0, tag="platte", segs=11, bevel_ratio=(0.80 if sb else 0.87),
        )

    mixed_slabs = [
        (-2.35, -0.48, 1.02, 0.62, 0.0080,  0.30,  0.002, -0.002, 2301, True,  10, 0.79),
        ( 1.52, -0.58, 0.94, 0.56, 0.0084, -0.55, -0.002,  0.002, 2302, True,  10, 0.78),
        ( 3.46, -0.22, 0.98, 0.68, 0.0082,  0.18,  0.003, -0.002, 2303, True,   9, 0.79),
        (-1.18,  1.62, 0.78, 0.44, 0.0078,  0.92,  0.003,  0.002, 2304, True,   8, 0.80),
        (-3.62,  1.88, 0.66, 0.31, 0.0110,  1.15,  0.004, -0.003, 2311, False,  7, 0.86),
        (-1.42,  0.65, 0.58, 0.27, 0.0100, -0.82, -0.003,  0.002, 2312, False,  7, 0.88),
        ( 0.88,  1.58, 0.64, 0.32, 0.0110,  0.42,  0.003,  0.003, 2313, False,  8, 0.85),
        ( 1.98,  1.18, 0.48, 0.28, 0.0100, -1.25, -0.003, -0.002, 2314, False,  6, 0.89),
        (-4.52,  0.05, 0.54, 0.28, 0.0100,  0.72,  0.002,  0.002, 2315, True,   7, 0.83),
        (-3.98, -2.18, 0.68, 0.36, 0.0110, -0.44,  0.004, -0.003, 2316, False,  7, 0.86),
        ( 3.25, -1.48, 0.72, 0.34, 0.0110,  0.34, -0.003,  0.003, 2317, False,  8, 0.85),
        ( 4.32,  0.85, 0.62, 0.38, 0.0110,  1.05,  0.003, -0.002, 2318, True,   7, 0.82),
        (-0.52, -0.86, 0.26, 0.17, 0.0100,  0.45,  0.004, -0.003, 2321, False,  6, 0.90),
        (-0.88, -1.82, 0.32, 0.20, 0.0100,  1.72,  0.005,  0.003, 2323, False,  6, 0.89),
        ( 0.45, -1.55, 0.22, 0.14, 0.0090, -0.25,  0.003, -0.003, 2324, False,  5, 0.90),
        ( 1.28, -2.02, 0.36, 0.22, 0.0110,  0.88, -0.004,  0.004, 2325, False,  6, 0.88),
        (-4.72, -0.92, 0.28, 0.18, 0.0100, -0.62,  0.003,  0.002, 2326, False,  6, 0.89),
        ( 2.68,  1.65, 0.30, 0.19, 0.0100,  1.42,  0.004,  0.002, 2330, False,  6, 0.88),
        ( 0.58,  2.88, 0.42, 0.24, 0.0110, -0.48,  0.004, -0.003, 2333, False,  6, 0.87),
        # Outer irregular transition flagstones (staying well below 0.30 m!)
        ( 0.65, -3.45, 0.64, 0.36, 0.026,  0.30,  0.018, -0.015, 2901, False, 7, 0.85),
        (-1.60, -4.10, 0.78, 0.46, 0.032,  1.10,  0.022,  0.020, 2902, True,  8, 0.82),
        ( 3.20, -4.40, 0.72, 0.42, 0.030, -0.50,  0.020, -0.020, 2903, False, 8, 0.85),
        (-0.85,  3.85, 0.76, 0.44, 0.028, -0.40, -0.018,  0.018, 2906, True,  9, 0.82),
        ( 2.65,  3.75, 0.68, 0.38, 0.030,  0.90,  0.020, -0.018, 2907, True,  8, 0.83),
        ( 5.55,  2.85, 0.72, 0.44, 0.032, -0.60,  0.022,  0.020, 2908, True,  8, 0.83),
        ( 5.85, -1.65, 0.68, 0.40, 0.030,  0.35, -0.020,  0.018, 2909, True,  8, 0.83),
        (-3.95,  3.82, 0.74, 0.46, 0.030, -0.30,  0.018, -0.018, 2910, True,  9, 0.82),
    ]
    for idx_f, (fa, fb, rx, ry, h_ab, rz, ta, tb, sd, sb, segs_f, bev_r) in enumerate(mixed_slabs):
        if math.hypot(fa - FIRE_POS_A, fb - FIRE_POS_B) < 0.90:
            continue
        dm = damp_mask(fa, fb)
        cfn, rfn, _ = make_slab_cols(idx_f + 3, dm, soft_blend=sb)
        add_flagstone_plate(
            buf, fa, fb, rx, ry, h_ab, sink_depth=0.048,
            rot_z=rz, tilt_a=ta, tilt_b=tb, seed=sd,
            col_fn=cfn, rim_col_fn=rfn,
            alpha=0.0, tag="platte", segs=segs_f, bevel_ratio=bev_r,
        )

    # 3d. TACTICAL OBSTACLES IN THE 14 x 10 m COMBAT ARENA (Rule 1, 2, 3!)
    for name, ra, rb, rx, ry, h_m, sd, rz, kind in TACTICAL_ROCKS:
        if kind == "monolith":
            add_tactical_monolith(
                buf, ra, rb, rx, ry, h_m, seed=sd, rot_z=rz,
                col_fn=monolith_col_fn(), tag="hindernis",
            )
        else:
            add_tactical_boulder(
                buf, ra, rb, rx, ry, h_m, seed=sd, rot_z=rz,
                col_fn=rock_col_fn(0.40, 0.67, wall_ao=True, moss_base=True), tag="hindernis",
            )

    # Outer talus boulders & stalagmites (strictly outside 14x10 arena so they never clutter combat!)
    outer_talus = [
        (-1.2, -7.8, 0.95, 0.72, 0.78, 3101),
        ( 2.4, -8.2, 0.88, 0.68, 0.74, 3102),
        ( 7.9, -4.8, 0.82, 0.64, 0.68, 3103),
        ( 8.8,  2.2, 0.84, 0.66, 0.72, 3104),
        ( 5.8,  7.1, 0.86, 0.66, 0.70, 3105),
        (-0.8,  7.6, 0.92, 0.72, 0.66, 3106),
        (-4.8,  9.2, 1.05, 0.82, 0.78, 3107),
        (-5.2, -9.2, 1.10, 0.84, 0.80, 3108),
    ]
    for a, b, rx, ry, rz, sd in outer_talus:
        bz = boden_z(a, b) - 0.25
        _lg.add_faceted_rock(buf, _lg.fight(a, b, bz + rz * 0.44), rx, ry, rz, seed=sd, rot_z=sd * 0.83, sub=1,
                             col_fn=rock_col_fn(0.38, 0.64, wall_ao=True, moss_base=True), alpha=1.0, tag="stein")

    for a, b, r, h, sd in [
        ( 7.4, -7.9, 0.28, 1.55, 3201),
        ( 9.6,  1.2, 0.32, 1.85, 3202),
        ( 7.8,  5.9, 0.26, 1.35, 3203),
        (-3.4,  9.1, 0.30, 1.65, 3204),
    ]:
        _lg.add_stalagmite(buf, auf_boden(a, b, -0.25), r, h, seed=sd,
                           col_fn=rock_col_fn(0.40, 0.65, wall_ao=True, moss_base=True), alpha=1.0, tag="tropf")

    # 4. CEILING STALACTITES
    ceiling_stalactites = [
        ( 0.8, -4.8, 0.30, 2.15, 3351),
        ( 2.2, -4.4, 0.24, 1.65, 3352),
        ( 3.6, -3.8, 0.34, 2.75, 3353),
        ( 5.0, -2.8, 0.38, 3.10, 3354),
        ( 5.8, -0.9, 0.28, 2.15, 3355),
        ( 5.6,  1.4, 0.34, 2.65, 3356),
        ( 4.6,  3.1, 0.30, 2.45, 3357),
        ( 3.2,  4.2, 0.36, 2.85, 3358),
        ( 1.6,  4.6, 0.26, 1.95, 3359),
        (-0.8,  5.2, 0.32, 2.25, 3360),
        (-2.4, -5.2, 0.30, 2.10, 3361),
    ]
    for a_st, b_st, r_st, l_st, sd in ceiling_stalactites:
        z_ceil = _lg.find_ceiling_anchor_z(shell_pts, a_st, b_st, fallback_z=10.2)
        anchor = _lg.fight(a_st, b_st, z_ceil + 0.85)
        _lg.add_stalactite_natural(buf, anchor, r_st, l_st + 0.85, seed=sd,
                                   col_fn=rock_col_fn(0.36, 0.60, wall_ao=True), alpha=1.0, tag="tropf", segs=9, rings=6, flare_mul=0.90, root_tuck=0.55)

    # 5. CLUSTERED GRAVEL & ANGULAR RUBBLE CHIPS (<= 11 mm in combat lane; ring around tactical boulders!)
    gravel_rng = random.Random(9605)
    nests = [
        # Around tactical rocks (low chips <= 9 mm in combat lane!)
        (-1.15, -2.55, 0.95, 0.90, 26, 0.050, 0.130, 0.22),
        (-2.28,  2.82, 0.95, 0.85, 24, 0.048, 0.125, 0.22),
        ( 1.25,  2.85, 0.95, 0.85, 24, 0.048, 0.125, 0.22),
        ( 4.55, -3.45, 0.95, 0.85, 24, 0.050, 0.130, 0.24),
        # Combat lane joint drifts
        (-3.65,  0.95, 0.95, 0.90, 22, 0.045, 0.110, 0.22),
        (-1.25,  1.85, 0.90, 0.75, 20, 0.042, 0.105, 0.22),
        (-0.20, -0.65, 0.85, 0.70, 18, 0.040, 0.100, 0.20),
        ( 2.35,  0.85, 0.85, 0.70, 18, 0.040, 0.100, 0.20),
        # Outer nests
        ( 1.60, -4.60, 0.95, 0.75, 28, 0.050, 0.145, 0.35),
        ( 6.40,  1.80, 1.05, 0.95, 30, 0.050, 0.155, 0.40),
        (-2.40, -3.90, 0.95, 0.75, 24, 0.048, 0.140, 0.34),
    ]
    chip_idx = 0
    for ca, cb, sa_r, sb_r, cnt, smin, smax, hmul in nests:
        for _ in range(cnt):
            chip_idx += 1
            a = ca + gravel_rng.gauss(0.0, sa_r * 0.48)
            b = cb + gravel_rng.gauss(0.0, sb_r * 0.48)
            # Keep clear of start spots & inside tactical rock cores
            if math.hypot(a + 3.2, b - 0.35) < 0.75 or math.hypot(a + 3.2, b + 0.9) < 0.75 or math.hypot(a + 3.2, b - 0.9) < 0.75 or math.hypot(a - 3.1, b) < 0.90:
                continue
            if math.hypot(a - FIRE_POS_A, b - FIRE_POS_B) < 0.85:
                continue
            if any(math.hypot(a - ra, b - rb) < max(rx, ry) * 0.75 for _, ra, rb, rx, ry, _, _, _, _ in TACTICAL_ROCKS):
                continue
            if wall_dist(a, b) < -0.1:
                continue
            near_lane = (abs(a) < SAFE_A + 0.15 and abs(b) < SAFE_B + 0.15)
            rx = gravel_rng.uniform(smin, smax) * (0.85 if near_lane else 1.0)
            ry = rx * gravel_rng.uniform(0.68, 0.96)
            rz = min(0.009, rx * 0.19) if near_lane else min(0.18, rx * gravel_rng.uniform(0.32, hmul))
            bz = boden_z(a, b) - rz * 0.28
            dm = damp_mask(a, b)
            lo = 0.42 - 0.10 * dm
            hi = 0.64 - 0.12 * dm
            prev_m = buf._cur_m
            buf._cur_m = "boden"
            _lg.add_pebble_chip(buf, _lg.fight(a, b, bz + rz * 0.45), rx, ry, rz, seed=2000 + chip_idx,
                                rot_z=gravel_rng.uniform(0, math.pi * 2),
                                col_fn=rock_col_fn(lo, hi, wall_ao=False), alpha=0.0, tag="geroell")
            buf._cur_m = prev_m

    # 6. WALL TORCH (mounted cleanly on left-rear cavern wall, visible in 0° camera) & CAVE MUSHROOM CLUSTERS
    wt_ang = math.radians(-48.0)
    wt_u = min((i / 40.0 for i in range(41)), key=lambda u: abs(wand_punkt(wt_ang, u).z - 2.60))
    wt_wall = wand_punkt(wt_ang, wt_u)
    wt_q = add_wall_torch(buf, wt_wall.x, -wt_wall.y, wt_wall.z, wt_ang + math.pi)
    wt_pos_g = [round(wt_q.x, 3), round(wt_q.z, 3), round(-wt_q.y, 3)]

    p1_a, p1_b = 6.30, -6.70
    p2_a, p2_b = 8.80, -2.50
    add_mushroom_cluster(buf, p1_a, p1_b, cyan=True, seed=71)
    add_mushroom_cluster(buf, p2_a, p2_b, cyan=False, seed=72)
    p1_g = [round(p1_a, 3), round(boden_z(p1_a, p1_b) + 0.15, 3), round(p1_b, 3)]
    p2_g = [round(p2_a, 3), round(boden_z(p2_a, p2_b) + 0.15, 3), round(p2_b, 3)]

    # ------------------------------------------------------------------ Automated Checks
    _lg.check_wall_holes(buf)

    # Ring & combat lane safezone check (excluding intentional tactical obstacles 'hindernis')
    boden_vz = [buf.V[vi].z for fi, f in enumerate(buf.F) if buf.T[fi] == "boden"
                for vi in f if abs(buf.V[vi].x) <= SAFE_A and abs(buf.V[vi].y) <= SAFE_B]
    top_vz = [buf.V[vi].z for fi, f in enumerate(buf.F) if buf.T[fi] in ("boden", "platte", "geroell")
              for vi in f if abs(buf.V[vi].x) <= SAFE_A and abs(buf.V[vi].y) <= SAFE_B and buf.V[vi].z >= -0.023]
    print(f"HALLE FLOOR RELIEF (|a|<={SAFE_A},|b|<={SAFE_B}): boden=[{min(boden_vz)*1000:.1f}, {max(boden_vz)*1000:.1f}] mm, exposed=[{min(top_vz)*1000:.1f}, {max(top_vz)*1000:.1f}] mm, span={(max(top_vz)-min(top_vz))*1000:.1f} mm")
    assert (max(top_vz) - min(top_vz)) <= 0.041, f"Combat lane relief > 40 mm: {(max(top_vz)-min(top_vz))*1000:.1f} mm"
    assert max(top_vz) <= 0.0125, f"Ring safezone ceiling breached (>12.5 mm): {max(top_vz)*1000:.2f} mm"

    for mat_chk in ("feldstein", "erde", "boden"):
        ls = [0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2]
              for fi, cols in enumerate(buf.C) if buf.M[fi] == mat_chk for c in cols]
        mean_l = sum(ls) / max(1, len(ls))
        print(f"HOEHLEFARBE_PRECHECK {mat_chk}: mean_luma={mean_l:.3f} (min required 0.300)")
        assert mean_l >= 0.30, f"{mat_chk} too dark: {mean_l:.3f}"

    tris = sum(len(f) - 2 for f in buf.F)
    names = sorted(set(buf.M))
    print(f"HOEHLE halle Dreiecke {tris}, Verts {len(buf.V)}, Stoffe {names}")
    print(f"HALLE_QUELLEN wandfackel={wt_pos_g}, pilz1={p1_g}, pilz2={p2_g}")

    ob = buf.build_object(mats)
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob
    out_glb = os.path.join(out_dir, "kampfort-hoehle-halle.glb")
    bpy.ops.export_scene.gltf(
        filepath=out_glb,
        export_format="GLB",
        use_selection=True,
        export_vertex_color="ACTIVE",
        export_yup=True,
        export_image_format="AUTO",
    )

    info = dict(
        ort="halle",
        dreiecke=tris,
        stoffe=names,
        lampen=[
            dict(pos=[wt_pos_g[0], round(wt_pos_g[1] + 0.1, 3), wt_pos_g[2]], farbe="FFA050", reichweite=9.0, staerke=1.6, art="fackel"),
            dict(pos=[p1_g[0], round(p1_g[1] + 0.3, 3), p1_g[2]], farbe="7AF0E0", reichweite=3.2, staerke=0.45, art="pilz"),
            dict(pos=[p2_g[0], round(p2_g[1] + 0.3, 3), p2_g[2]], farbe="B890FF", reichweite=3.2, staerke=0.45, art="pilz"),
            dict(pos=[0.5, 4.0, 0.0], farbe="C8D4DC", reichweite=8.5, staerke=0.9, art="kampf"),
        ],
        merk=[
            dict(name="Fackel", pos=wt_pos_g),
            dict(name="Pilze", pos=p1_g),
            dict(name="Pilze", pos=p2_g),
        ],
        hinweis="K1-132 Graks Halle: Felsenrelief, volles Deckungshindernis + halbhohe Felsen; Lampen ueber hoehlenlicht.json",
    )
    out_info = os.path.join(out_dir, "hoehle-info-halle.json")
    with open(out_info, "w", encoding="utf-8") as f:
        json.dump(info, f, indent=1)
    print("EXPORTED:", out_glb)
    print("SAVED INFO:", out_info)
    return out_glb, out_info


if __name__ == "__main__":
    if "--only-tex" in sys.argv:
        idx = sys.argv.index("--only-tex")
        out_d = sys.argv[idx + 1]
        generate_halle_textures(os.path.join(out_d, "tex_halle"))
        print("TEX_HALLE_DONE:", os.path.join(out_d, "tex_halle"))
    else:
        build_halle(os.environ.get("OUT", os.path.join(os.path.dirname(os.path.abspath(__file__)), "out")))

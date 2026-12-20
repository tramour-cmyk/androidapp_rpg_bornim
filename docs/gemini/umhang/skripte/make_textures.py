import os
import math
import numpy as np
import bpy

OUT_DIR = os.environ.get("PROBE_UMHANG_DIR", r"C:\Bornim\probe_umhang")
TEX_DIR = os.path.join(OUT_DIR, "godot_test", "textures")
os.makedirs(TEX_DIR, exist_ok=True)

SIZE = 512

def make_wool_texture(filename, base_rgb, trim_rgb, leather_rgb, dirt_rgb, border_style="single"):
    rng = np.random.default_rng(abs(hash(filename)) % (2**32))
    y, x = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32)
    u = x / SIZE           # 0..1 left -> right
    v = y / SIZE           # 0..1 bottom (hem) -> top (collar) in Blender/Godot image UV

    # Coarse woven wool pattern (warp + weft)
    warp = 0.5 + 0.5 * np.sin(x * 2.0 * math.pi / 4.0)
    weft = 0.5 + 0.5 * np.sin(y * 2.0 * math.pi / 5.0)
    weave = (warp * 0.55 + weft * 0.45) - 0.5

    # Multi-scale fabric mottling (hand-dyed medieval wool never looks flat!)
    low_noise = np.zeros((SIZE, SIZE), dtype=np.float32)
    for freq, amp in ((6, 0.45), (14, 0.30), (32, 0.16)):
        gy = rng.uniform(-1, 1, (freq + 1, freq + 1)).astype(np.float32)
        iy = np.clip((y / SIZE) * freq, 0, freq - 1e-4)
        ix = np.clip((x / SIZE) * freq, 0, freq - 1e-4)
        y0 = iy.astype(np.int32); x0 = ix.astype(np.int32)
        fy = iy - y0; fx = ix - x0
        val = (gy[y0, x0] * (1 - fx) * (1 - fy) +
               gy[y0, x0 + 1] * fx * (1 - fy) +
               gy[y0 + 1, x0] * (1 - fx) * fy +
               gy[y0 + 1, x0 + 1] * fx * fy)
        low_noise += val * amp

    grain = rng.normal(0.0, 0.035, (SIZE, SIZE)).astype(np.float32)

    img = np.ones((SIZE, SIZE, 4), dtype=np.float32)
    base = np.array(base_rgb, dtype=np.float32)
    trim = np.array(trim_rgb, dtype=np.float32)
    leather = np.array(leather_rgb, dtype=np.float32)
    dirt = np.array(dirt_rgb, dtype=np.float32)

    # Apply subtle weave + mottling + grain
    col = base[None, None, :] * (1.0 + low_noise[:, :, None] * 0.22 + weave[:, :, None] * 0.14 + grain[:, :, None])

    # Subtle vertical hand-drawn ink hatching creases (Bornim style!)
    fold_shade = 0.08 * np.sin((u - 0.5) * 2.0 * math.pi * 3.0)
    col *= (1.0 + fold_shade[:, :, None])

    # Bottom hem weathering / mud / soot gradient (v near 0.0 = hem!)
    hem_mud = np.clip((0.24 - v) / 0.24, 0.0, 1.0) ** 1.6
    hem_mud = np.clip(hem_mud * (0.75 + 0.45 * (low_noise + 0.3)), 0.0, 0.85)
    col = col * (1.0 - hem_mud[:, :, None]) + dirt[None, None, :] * hem_mud[:, :, None]

    # Subtle woven trim border along bottom and left/right edges
    edge_dist = np.minimum(u, 1.0 - u)
    if border_style == "double":
        b_mask = ((v > 0.045) & (v < 0.068)) | ((v > 0.085) & (v < 0.098)) | ((edge_dist > 0.025) & (edge_dist < 0.042))
    elif border_style == "worn":
        b_mask = ((v > 0.03) & (v < 0.055)) & (low_noise > -0.25)
    else:
        b_mask = ((v > 0.04) & (v < 0.068)) | ((edge_dist > 0.022) & (edge_dist < 0.040))
    col = np.where(b_mask[:, :, None], trim[None, None, :] * (0.9 + 0.18 * weave[:, :, None]), col)

    # Dark stitched leather yoke / collar strip at top (v near 1.0 = top!)
    collar_mask = v > 0.90
    stitch_mask = (v > 0.892) & (v <= 0.902)
    col = np.where(collar_mask[:, :, None], leather[None, None, :] * (0.92 + 0.12 * low_noise[:, :, None] + 0.08 * grain[:, :, None]), col)
    # Dark hand-drawn ink line separating collar leather from wool
    col = np.where(stitch_mask[:, :, None], np.array([0.04, 0.035, 0.03], dtype=np.float32)[None, None, :], col)

    img[:, :, :3] = np.clip(col, 0.0, 1.0)
    img[:, :, 3] = 1.0

    b_img = bpy.data.images.new(filename, width=SIZE, height=SIZE, alpha=True)
    b_img.pixels.foreach_set(img.ravel())
    out_path = os.path.join(TEX_DIR, filename)
    b_img.filepath_raw = out_path
    b_img.file_format = "PNG"
    b_img.save()
    bpy.data.images.remove(b_img)
    print("SAVED TEX:", out_path)

# 4 swappable Bornim-palette wool textures (muted, earthy, grim medieval — zero neon!)
make_wool_texture(
    "tex_wache_schiefer.png",
    base_rgb=(0.14, 0.16, 0.19),     # Dunkles kaltes Schiefergrau (Wachmantel)
    trim_rgb=(0.30, 0.27, 0.21),     # Gedämpftes Alt-Messing/Leinen-Borte
    leather_rgb=(0.11, 0.085, 0.07), # Dunkles Leder oben
    dirt_rgb=(0.06, 0.06, 0.07),     # Kaltes Ruß-Grauschwarz am Saum
    border_style="double",
)
make_wool_texture(
    "tex_reise_moor.png",
    base_rgb=(0.20, 0.24, 0.16),     # Gedämpftes Moorgrün-Grau (minimal heller im kalten Schatten, 19.12.)
    trim_rgb=(0.29, 0.23, 0.15),     # Erdiges Braun
    leather_rgb=(0.17, 0.115, 0.075),# Warmes dunkles Leder
    dirt_rgb=(0.11, 0.095, 0.07),    # Trockener Waldschlamm
    border_style="single",
)
make_wool_texture(
    "tex_soeldner_rost.png",
    base_rgb=(0.22, 0.12, 0.09),     # Tiefes Rostbraun/Ruß (Söldner-Umhang)
    trim_rgb=(0.14, 0.11, 0.09),     # Abgewetztes Dunkelbraun
    leather_rgb=(0.09, 0.07, 0.055), # Verkohltes Leder
    dirt_rgb=(0.05, 0.04, 0.035),    # Starke Saum-Verschmutzung
    border_style="worn",
)
make_wool_texture(
    "tex_orden_ochsenblut.png",
    base_rgb=(0.22, 0.08, 0.09),     # Bonus-Farbe: dunkles Ochsenblut (zum leichten Umfärben!)
    trim_rgb=(0.34, 0.28, 0.16),     # Matte Gold-/Messingborte
    leather_rgb=(0.08, 0.06, 0.05),
    dirt_rgb=(0.05, 0.035, 0.035),
    border_style="double",
)
# 2 weitere Bornim-Texturen (19.12., nach docs/LISTE-FIGUREN.md):
make_wool_texture(
    "tex_oelhaut_schilf.png",
    base_rgb=(0.18, 0.15, 0.105),    # Schilfrode Ölhaut-Umhang (Kapitel 2), matt gewachst (kein Glanz!)
    trim_rgb=(0.12, 0.10, 0.075),    # Dunkler Naht-/Ölrand
    leather_rgb=(0.10, 0.08, 0.055), # Verwittertes Leder
    dirt_rgb=(0.07, 0.065, 0.045),   # Schilfschlamm/Feuchte am Saum
    border_style="single",
)
make_wool_texture(
    "tex_asche_russ.png",
    base_rgb=(0.24, 0.23, 0.22),     # Aschenpriester / Graue Kutte (Kultlager, Aschfurt)
    trim_rgb=(0.13, 0.12, 0.115),    # Schlichte dunkle Borte
    leather_rgb=(0.09, 0.08, 0.075), # Grauschwarzes Leder
    dirt_rgb=(0.055, 0.045, 0.04),   # Verkohlter Saum
    border_style="worn",
)
print("ALL 6 WOOL TEXTURES GENERATED")

# 506 Wiedergänger (Wochenziel 03.11. Reihe 2; Kauf 348.12c A, Chef 03.11., 15:40: „506 baut die Untoten aus dem Kauf“): gekaufter
# RenderHub „Evil Undead“ (wernerkurt; privates Repo, $KAUF, nie hierher und nie als Artefakt) nach `LISTE-FIGUREN.md`
# „Wiedergänger“ (ersetzt den Zombie, 348.12c; Regeln bleiben die des Zombies, Monsters.kt zombie):
#   1 160–185 cm, etwa wie der Held; jeder schlank, mittel oder kräftig (hier je Kit eine Statur, wie kaufskelett.py)
#   2 menschlich, ausgemergelt, überlange Arme mit langen Fingern und schwarzen Nägeln; kriecht und richtet sich auf (Auferstehen)
#   3 Gesicht wie ein Totenschädel, Grinsen ohne Lippen, Rippen frei (im Kauf); Augen matt, auch wo das Modell leuchtet; Erde an
#     Haut und Lumpen
#   4 Haut grabgrau, fahl oder erdbraun, nicht glänzend; Fleischreste gedämpft, kein Gedärm; drei Kits am Umriss verschieden
#     (Lumpen; Leichenhemd; rostiges Kettenhemd), immer Krallen statt Waffe (MonsterKit.kt zombie: Lumpen, Lederwams, Kettenhemd)
#   5 vorgebeugt, Arme hängen, Kopf vorgestoßen (Stehen idle1, Gehen walk2 des Kaufs: gemessen am weitesten vorgebeugt)
# 506 Wiedergänger — Paket B: Statt aufgeblasener Körper-Duplikat-Hülle (Z-Fighting an den Beinen bei lumpen, Rost-Strampelanzug
# bei kette) echte Quaternius-Kleidungsteile (CC0, Modular Character Outfits - Fantasy[Source]) passgenau per Gelenk-Frame-LBS +
# BVHTree-Abstand auf das Evil-Undead-Gerüst gelegt, mit echtem Stoff-Relief über relief.json (peasant/knight).
# Die Kits bleiben am Umriss klar verschieden: Lumpen (nur zerfetzte Hose, Rippen frei); Leichenhemd (zerrissenes Hemd + Hose);
# Kettenhemd (verwitterter dunkler Waffenrock/Kettenhemd + Hose). Immer Krallen statt Waffe, 100 % matt.
# Aufruf: KAUF=<ordner> OUT=<ordner> [KIT=lumpen] python -I kaufuntoter.py  ->  <OUT>/zombie-<kit>.glb, zombie-info.json
import os, sys, glob, json, math, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kaufquelle     # 980: von doppelten Kaufdateien nur, was Blender liest (Binär-FBX)
T0 = time.time()
import bpy
import bmesh
import numpy as np
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree
from kaufratte import lin, srgb, tris, aktion_von, weg as entferne, slot, welt_netz, importiere
from kaufspinne import male_lage

KAUF = os.environ.get('KAUF', '')
OUT = os.environ.get('OUT', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'out'))
os.makedirs(OUT, exist_ok=True)
ID = 'zombie'
TEX = 1024
FPS = 30
# Modellregel 7: ganze Figur unter 6.000 (Kauf: Körper 11.228, Zähne 1.654, Augen 468)
KOERPER_DREIECKE = int(os.environ.get('DREIECKE', '3500'))
ZAEHNE_DREIECKE, AUGEN_DREIECKE = 300, 96
RNG = np.random.default_rng(5061)
UMBENENNEN = {'neck_01': 'hals', 'head': 'kopf'}     # kopfdreh.gd

# Liste 4: drei Kits am Umriss verschieden; Hautton je Kit (Liste 4: grabgrau, fahl, erdbraun); Statur je Kit (Liste 1)
# huelle: (Knochenteile, Anteil längs des Knochens von–bis) je Teil; dicke m nach außen; loecher Anteil Flächen, die fehlen
KITS = {
    # Paket B v3.1: echte Quaternius-Kleidungsteile (CC0), deutlich zerschlissener (Grabkleidung, asymmetrisch, Löcher, ausgefranste Säume,
    # modrig/fleckig/verblichen, 100 % matt, kein abgesoffenes Schwarz); flache Schultern (kette) & Gelenkachsen aus v2 unverändert.
    'lumpen': {
        'haut': (0x6C685E, 0x262420), 'statur': 'schlank', 'stoff': 0x2E2820, 'dicke': 0.018, 'loecher': 0.30,
        'huelle': {'pelvis': (0, 1), 'thigh': (0, 0.45), 'spine_01': (0, 1), 'spine_02': (0, 0.6)}, 'saum': 0.10,
        'teile': [
            dict(gltf='Male_Peasant_Legs.gltf', tag='peasant', tex='T_Peasant_BaseColor.png', modus='lumpen',
                 tris=1350, abstand=0.015, rad=0.77, min_z_q=0.45, max_x_arm=0.99, zerfetzt=True, subdiv_len=0.034,
                 hose_saum_l=0.70, hose_saum_r=0.46, hose_zack=0.098, hose_risse=True, riss_seed=0,
                 hose_loecher=[
                     ('r', 'f', 0.62, 0.008, 0.060, 0.066, 0.3),
                     ('l', 'f', 0.78, 0.030, 0.056, 0.052, 1.4),
                     ('r', 'b', 0.61, 0.012, 0.052, 0.064, 0.9),
                     ('l', 'b', 0.78, 0.022, 0.048, 0.048, 2.7),
                 ],
                 hose_schlitze=[
                     ('r', -0.95, 0.19, 0.042),
                     ('r', 2.15, 0.18, 0.038),
                     ('l', 0.85, 0.12, 0.042),
                 ]),
        ],
    },
    'hemd': {
        'haut': (0x9C9486, 0x3A342C), 'statur': 'mittel', 'stoff': 0x5E564A, 'dicke': 0.024, 'loecher': 0.06,
        'huelle': {'pelvis': (0, 1), 'spine': (0, 1), 'clavicle': (0, 1), 'upperarm': (0, 0.75), 'thigh': (0, 0.8)}, 'saum': 0.12,
        'teile': [
            dict(gltf='Male_Peasant_Legs.gltf', tag='peasant', tex='T_Peasant_2_BaseColor.png', modus='hemd_hose',
                 tris=890, abstand=0.015, rad=0.78, min_z_q=0.48, max_x_arm=0.99, zerfetzt=True, subdiv_len=0.034,
                 hose_saum_l=0.44, hose_saum_r=0.69, hose_zack=0.095, hose_risse=True, riss_seed=1,
                 hose_loecher=[
                     ('l', 'f', 0.59, -0.004, 0.062, 0.072, 0.8),
                     ('r', 'f', 0.76, -0.026, 0.052, 0.048, 0.4),
                     ('l', 'b', 0.56, 0.008, 0.052, 0.062, 1.5),
                     ('r', 'b', 0.76, -0.018, 0.048, 0.046, 2.9),
                 ],
                 hose_schlitze=[
                     ('l', 0.95, 0.19, 0.042),
                     ('l', -2.15, 0.17, 0.038),
                     ('r', -0.90, 0.12, 0.040),
                 ]),
            dict(gltf='Male_Peasant_Body.gltf', tag='peasant', tex='T_Peasant_3_BaseColor.png', modus='hemd_ober',
                 tris=1180, abstand=0.036, min_z_q=0.99, max_x_arm=0.39, zerfetzt=True, subdiv_len=0.032,
                 asym_arm_l=0.225, asym_arm_r=0.365, hem_tilt=0.082, hem_amp=0.068, hem_seed=1,
                 ober_loecher=[
                     ('f', 0.068, 1.275, 0.068, 0.068, 0.4),
                     ('f', -0.082, 1.135, 0.058, 0.050, 1.7),
                     ('f', -0.255, 1.430, 0.048, 0.046, 2.3),
                     ('b', -0.055, 1.310, 0.066, 0.064, 0.9),
                     ('b', 0.072, 1.140, 0.054, 0.052, 2.1),
                 ],
                 ober_schlitze=[
                     (-0.02, 0.11, 0.032, 'f'),
                     (0.11, 0.10, 0.030, 'b'),
                 ]),
        ],
    },
    'kette': {
        'haut': (0x5E4C3A, 0x221A12), 'statur': 'kraeftig', 'stoff': 0x3C3A38, 'dicke': 0.03, 'loecher': 0.02,
        'huelle': {'pelvis': (0, 1), 'spine': (0, 1), 'clavicle': (0, 1), 'upperarm': (0, 0.5), 'thigh': (0, 0.4)}, 'saum': 0.05,
        'rost': True,
        'teile': [
            dict(gltf='Male_Peasant_Legs.gltf', tag='peasant', tex='T_Peasant_BaseColor.png', modus='kette_hose',
                 tris=890, abstand=0.015, rad=0.79, min_z_q=0.45, max_x_arm=0.99, zerfetzt=True, subdiv_len=0.034,
                 hose_saum_l=0.67, hose_saum_r=0.45, hose_zack=0.098, hose_risse=True, riss_seed=2,
                 hose_loecher=[
                     ('r', 'f', 0.62, 0.004, 0.062, 0.068, 1.1),
                     ('l', 'f', 0.76, 0.026, 0.054, 0.050, 0.6),
                     ('r', 'b', 0.60, -0.008, 0.054, 0.062, 0.5),
                     ('l', 'b', 0.77, 0.018, 0.046, 0.046, 1.8),
                 ],
                 hose_schlitze=[
                     ('r', -1.05, 0.18, 0.042),
                     ('r', 2.05, 0.17, 0.038),
                     ('l', 1.15, 0.12, 0.040),
                 ]),
            dict(gltf='Male_Knight_Body_Cloth.gltf', tag='knight', tex='T_Knight_BaseColor.png', modus='kette_ober',
                 tris=1160, abstand=0.025, min_z_q=1.08, max_x_arm=0.21, zerfetzt=True, shoulder_fit=True, subdiv_len=0.030,
                 hem_tilt=-0.068, hem_amp=0.066, hem_seed=2,
                 ober_loecher=[
                     ('f', -0.058, 1.265, 0.064, 0.062, 0.7),
                     ('f', 0.088, 1.165, 0.052, 0.052, 1.9),
                     ('b', 0.058, 1.285, 0.062, 0.060, 1.2),
                     ('b', -0.065, 1.175, 0.050, 0.050, 2.6),
                 ],
                 ober_schlitze=[
                     (0.02, 0.10, 0.034, 'f'),
                     (0.08, 0.09, 0.034, 'b'),
                 ]),
        ],
    },
}
STATUR = {'schlank': (0.88, 1.80), 'mittel': (1.0, 1.75), 'kraeftig': (1.12, 1.71)}     # (Dicke, Scheitel aufrecht m)
FLEISCH, ERDE, NAGEL = 0x4A2C26, 0x3A2E20, 0x141210
ZAHN, AUGE = 0x857A60, 0x56524C     # Zähne vergilbt; Augen milchig matt, nicht leuchtend
ROST, ROST_TIEF = 0x7A4424, 0x3A2214
NAGEL_AB = 0.55

# unser Name <- Kaufdatei (ohne „EvilUndead@“)
NAMEN = [('Stehen', 'idle1'), ('Lauern', 'idle5'), ('Gehen', 'walk2'), ('Rennen', 'run1'), ('Hieb', 'attack2'),
         ('Hieb2', 'attack6'), ('Treffer', 'gethit2'), ('Tod', 'death2'), ('Drohen', 'rage1'), ('Ausweichen', 'straferight'),
         ('Ausweichen links', 'strafeleft'), ('Auferstehen', 'standup'), ('Kriechen', 'crawl')]
TEMPO_AUS = ('Gehen', 'Rennen', 'Kriechen')         # Wurzelweg aus den Füßen am Boden
AUSWEICHEN_M = 0.9
IM_BODEN_ERLAUBT = ('Auferstehen',)                  # steigt aus dem Boden (wird nicht gehoben, nur der tiefste Punkt gemeldet)


def quelle():
    if not KAUF:
        sys.exit('KAUF fehlt (Ordner mit den gekauften Modellen)')
    t = kaufquelle.alle(KAUF, 'Base mesh.fbx', 'UNTOTER')
    t = [p for p in t if 'Undead' in p] or t
    if not t:
        sys.exit('Base mesh.fbx (Evil Undead) nicht gefunden unter %s (evil.undead.zip und darin Base mesh.zip, Animations.zip, '
                 'Textures.zip entpackt?)' % KAUF)
    stamm = os.path.dirname(os.path.dirname(os.path.dirname(t[0])))
    anim = kaufquelle.alle(stamm, 'EvilUndead@idle1.fbx', 'UNTOTER')
    tex = sorted(glob.glob(os.path.join(stamm, '**', 'T_EvilUndead_Albedo.tga'), recursive=True))
    if not anim or not tex:
        sys.exit('Bewegungen oder Bilder des Evil Undead fehlen unter %s' % stamm)
    return t[0], os.path.dirname(anim[0]), tex[0]


def auspacken():
    """Der Kauf liegt als evil.undead.zip vor, darin wieder Zips (Base mesh, Animations, Textures); kauf_laden.sh packt nur die
    äußere Ebene aus. Die inneren hier, neben sich (nur auf dem Läufer, nichts davon kommt ins Repo)."""
    import zipfile
    for z in glob.glob(os.path.join(KAUF, '**', 'Evil Undead', '*.zip'), recursive=True):
        if os.path.basename(z) in ('Base mesh.zip', 'Animations.zip', 'Textures.zip') and not os.path.isdir(z[:-4]):
            zipfile.ZipFile(z).extractall(z[:-4])
            print('AUSGEPACKT', os.path.basename(z))


def bild(pfad, kante=TEX):
    from PIL import Image
    im = Image.open(pfad).convert('RGB')
    if im.size[0] != kante:
        im = im.resize((kante, kante), Image.LANCZOS)
    return np.asarray(im, dtype=np.float32) / 255.0


def rauschen(n, glatt, kante=TEX):
    from PIL import Image, ImageFilter
    r = RNG.random((kante // n, kante // n)).astype(np.float32)
    im = Image.fromarray((r * 255).astype(np.uint8)).resize((kante, kante), Image.BICUBIC).filter(ImageFilter.GaussianBlur(glatt))
    a = np.asarray(im, np.float32) / 255.0
    return (a - a.min()) / max(a.max() - a.min(), 1e-4)


def haut_bild(albedo, koerper, kit):
    """Helligkeit des Kaufs (Falten, Rippen, Adern), Farbe je Kit; rote Fleischstellen dunkel und gedämpft; Erde an Füßen und
    Unterschenkeln (im Raum: Höhe in der Ruhelage), Flecken überall."""
    a = bild(albedo)
    lum = a.mean(2)
    sat = a.max(2) - a.min(2)
    bel = lum > 0.03
    med = float(np.median(lum[bel]))
    t = np.clip(lum / max(med, 1e-3), 0.15, 1.7)[..., None]
    hell, tief = (np.array(lin(c)) for c in kit['haut'])
    b = tief + (hell - tief) * np.clip((t - 0.3) / 0.95, 0, 1) ** 1.15
    rot = np.clip((a[..., 0] - a[..., 1] * 1.3 - 0.04) * 5, 0, 1) * np.clip((sat - 0.15) * 5, 0, 1)
    b = b * (1 - rot[..., None]) + np.array(lin(FLEISCH)) * (0.6 + 0.5 * t) * rot[..., None]
    fl = np.clip((rauschen(12, 4) - 0.55) * 2.5, 0, 1)[..., None] * 0.5
    b = b * (1 - fl) + np.array(lin(ERDE)) * t * fl
    b *= (0.9 + 0.16 * rauschen(64, 0.8)[..., None])
    P = np.array([(koerper.matrix_world @ v.co)[:] for v in koerper.data.vertices])
    lo, hi = P[:, 2].min(), P[:, 2].max()
    hoch = hi - lo

    def erde(X, grob=False):
        return np.clip((lo + 0.32 * hoch - X[:, 2]) / (0.12 * hoch), 0, 1)
    b = male_lage(b, koerper, erde, lin(ERDE), 0.75, 2.0)
    print('HAUT %s: Fleisch %.1f %%' % (kit['haut'][0], 100 * float((rot > 0.5)[bel].mean())))
    return np.clip(srgb(b), 0, 1)


def stoff_bild(kit):
    """Stoff der Hülle (gleiche UV wie der Körper): Lumpen und Hemd mit Grabflecken und Erde, Kettenhemd Eisen mit Ringen und Rost."""
    s = np.array(lin(kit['stoff']))
    t = 0.75 + 0.5 * rauschen(32, 1.2)[..., None]
    b = s * t
    if kit.get('rost'):
        yy, xx = np.mgrid[0:TEX, 0:TEX]
        ring = (np.sin(xx * 0.9) * np.sin(yy * 0.9 + (xx // 7) % 2 * 1.6)) * 0.5 + 0.5
        b = b * (0.7 + 0.55 * ring[..., None])
        m = np.clip((rauschen(10, 3) - 0.4) * 2.2, 0, 1)[..., None] * 0.85
        rost = np.array(lin(ROST)) * (1 - 0.5 * rauschen(30, 1)[..., None]) + np.array(lin(ROST_TIEF)) * 0.5 * rauschen(30, 1)[..., None]
        b = b * (1 - m) + rost * t * m
    else:
        fl = np.clip((rauschen(8, 5) - 0.45) * 2.0, 0, 1)[..., None] * 0.7
        b = b * (1 - fl) + np.array(lin(ERDE)) * t * fl
    return np.clip(srgb(b), 0, 1)


def speichere(b, name):
    from PIL import Image
    p = os.path.join(OUT, 'tex_untoter_%s.jpg' % name)
    Image.fromarray((b * 255).astype(np.uint8)).save(p, quality=90)
    return p


def material(o, bildpfad=None, name='Stoff', farbe=None):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get('Principled BSDF')
    if bildpfad:
        ti = mat.node_tree.nodes.new('ShaderNodeTexImage')
        ti.image = bpy.data.images.load(bildpfad, check_existing=False)
        mat.node_tree.links.new(ti.outputs['Color'], bsdf.inputs['Base Color'])
    else:
        c = lin(farbe)
        bsdf.inputs['Base Color'].default_value = (float(c[0]), float(c[1]), float(c[2]), 1.0)
    bsdf.inputs['Roughness'].default_value = 0.9
    o.data.materials.clear()
    o.data.materials.append(mat)


def eckfarbe(o, c):
    ca = o.data.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER')
    for li in range(len(o.data.loops)):
        ca.data[li].color = (float(c[0]), float(c[1]), float(c[2]), 1.0)
    o.data.color_attributes.active_color = ca


def duenn(o, ziel):
    vorher = tris([o])
    if vorher > ziel:
        mod = o.modifiers.new('weniger', 'DECIMATE')
        mod.ratio = ziel / vorher
        bpy.context.view_layer.objects.active = o
        bpy.ops.object.modifier_apply(modifier=mod.name)
    return vorher, tris([o])


BONE_KIND = {
    'pelvis': 'spine_01', 'spine_01': 'spine_02', 'spine_02': 'spine_03', 'spine_03': 'neck_01', 'neck_01': 'head',
    'thigh_l': 'calf_l', 'calf_l': 'foot_l', 'foot_l': 'ball_l',
    'thigh_r': 'calf_r', 'calf_r': 'foot_r', 'foot_r': 'ball_r',
    'clavicle_l': 'upperarm_l', 'upperarm_l': 'lowerarm_l', 'lowerarm_l': 'hand_l',
    'clavicle_r': 'upperarm_r', 'upperarm_r': 'lowerarm_r', 'lowerarm_r': 'hand_r',
}


def knochen_ende(rig, b):
    """Echtes Knochenende (Ruhelage) über den anatomischen Kindknochen (Evil Undead hat waagerechte tail_local!)."""
    ziel_n = BONE_KIND.get(b.name)
    if ziel_n:
        kb = rig.data.bones.get(ziel_n)
        if kb is not None:
            return rig.matrix_world @ kb.head_local
    if len(b.children) == 1:
        return rig.matrix_world @ b.children[0].head_local
    return rig.matrix_world @ b.tail_local


def _quaternius_datei(dateiname):
    """Findet CC0-Quaternius-Datei per os.walk (sicher gegen `[Source]`-Klammern in Ordnernamen)."""
    for wurzel in (KAUF, os.environ.get('CC0', '')):
        if not wurzel or not os.path.isdir(wurzel):
            continue
        for root, dirs, files in os.walk(wurzel):
            dirs.sort()
            files.sort()
            if dateiname in files:
                return os.path.join(root, dateiname)
    return None


def kleid_bild(src_png, modus, kit_name):
    """Verwitterte, 100 % matte Quaternius-Stoff-/Leder-/Rüstungstextur auf Original-UV (passt exakt zu relief.json).
    Paket B Pass 2: Helligkeit für Forward Mobile klar lesbar (kein Schwarz-Brei), kein helles Kreuz/Tabard auf kette,
    kein Ausbluten leerer heller UV-Ränder."""
    a_s = bild(src_png)
    a = np.where(a_s <= 0.04045, a_s / 12.92, ((a_s + 0.055) / 1.055) ** 2.4)
    lum = a.mean(2, keepdims=True)
    # Helle leere Hintergrundflächen im Quaternius-Atlas auf Stoff-Mittelwert dämpfen (verhindert helle Nahtlinien!)
    sat = (a.max(2, keepdims=True) - a.min(2, keepdims=True))
    # Detail-Modulation um den Median (0.6..1.4)
    med = max(float(np.median(lum[lum > 0.005])), 0.01)
    rel = np.clip((lum / med) ** 0.55, 0.55, 1.45)
    def _schmutz_stoff(base_rgb, moder_hex, schimmel_hex, fleck_hex, staub_hex, stark=0.58, blut_stark=0.0):
        # Große organische Grab-/Moder-/Schimmelflecken (kein Leopard-Rauschen!), Laufstreifen & Leinenwebstruktur (100 % matt)
        from PIL import Image, ImageFilter
        fl_big = np.clip((rauschen(4, 9.0) - 0.38) * 2.1, 0, 1)[..., None] * stark
        fl_med = np.clip((rauschen(7, 4.5) - 0.48) * 2.2, 0, 1)[..., None] * (stark * 0.58)
        mold = np.clip((rauschen(6, 5.5) - 0.52) * 2.4, 0, 1)[..., None] * (stark * 0.48)
        r_st = RNG.random((TEX // 40, TEX // 4)).astype(np.float32)
        st = np.asarray(Image.fromarray((r_st * 255).astype(np.uint8)).resize((TEX, TEX), Image.BICUBIC).filter(ImageFilter.GaussianBlur(1.8)), np.float32) / 255.0
        st_m = np.clip((st - 0.46) * 2.2, 0, 1)[..., None] * 0.36
        dust = np.clip((rauschen(8, 5.5) - 0.54) * 2.4, 0, 1)[..., None] * 0.34
        wy, wx = np.mgrid[0:TEX, 0:TEX]
        weave = 0.90 + 0.10 * (np.sin(wx * 1.45) * 0.5 + np.sin(wy * 1.55) * 0.5)[..., None]
        out = base_rgb * (1.0 - fl_big) + np.array(lin(moder_hex)) * (0.68 + 0.42 * rel) * fl_big
        out = out * (1.0 - mold) + np.array(lin(schimmel_hex)) * (0.72 + 0.38 * rel) * mold
        out = out * (1.0 - fl_med) + np.array(lin(fleck_hex)) * (0.60 + 0.40 * rel) * fl_med
        out = out * (1.0 - st_m) + np.array(lin(moder_hex)) * (0.58 + 0.32 * rel) * st_m
        out = out * (1.0 - dust) + np.array(lin(staub_hex)) * rel * dust
        if blut_stark > 0.0:
            bl_m = np.clip((rauschen(6, 4.0) - 0.66) * 3.0, 0, 1)[..., None] * blut_stark
            out = out * (1.0 - bl_m) + np.array(lin(0x4A261C)) * (0.62 + 0.38 * rel) * bl_m
        return out * weave

    if modus == 'lumpen':
        grund = np.array(lin(0x74624E)) * np.clip((lum / med) ** 0.60, 0.58, 1.38)
        warm = np.where(a[..., 0:1] > a[..., 2:3] + 0.01, 1.0, 0.0)
        b = _schmutz_stoff(grund * (0.88 + 0.24 * warm), 0x35271A, 0x3A3D2B, 0x241B13, 0x86755F, 0.62, 0.22)
    elif modus == 'hemd_hose':
        b = _schmutz_stoff(np.array(lin(0x64594B)) * rel, 0x32271D, 0x383B2B, 0x241D16, 0x7A6F5E, 0.60, 0.16)
    elif modus == 'hemd_ober':
        # Verblichenes, modrig-vergilbtes Leichenhemd (gut lesbar, nicht sauber, nicht abgesoffen!)
        grund = np.array(lin(0x988E78)) * np.clip((lum / med) ** 0.50, 0.65, 1.28)
        b = _schmutz_stoff(grund, 0x4B3E2E, 0x4E523A, 0x33291E, 0xA69C86, 0.56, 0.26)
    elif modus == 'kette_hose':
        b = _schmutz_stoff(np.array(lin(0x5E5850)) * rel, 0x32271D, 0x36392A, 0x221C16, 0x746C60, 0.60, 0.18)
    elif modus == 'kette_ober':
        from PIL import Image, ImageFilter
        ring_yy, ring_xx = np.mgrid[0:TEX, 0:TEX]
        # Feines, unregelmäßig gerostetes Kettengeflecht (kein grobes Karomuster!)
        r1 = np.sin(ring_xx * 1.05) * np.sin(ring_yy * 1.05 + (ring_xx // 6) % 2 * 1.57)
        r2 = np.cos(ring_xx * 1.05 + 0.9) * np.cos(ring_yy * 1.05 + ((ring_xx + 3) // 6) % 2 * 1.57)
        ring = np.clip((r1 + r2) * 0.5 + 0.5, 0.0, 1.0)
        ring_kontrast = 0.52 + 0.66 * (ring[..., None] ** 1.25)
        falte = np.clip(0.88 + (rel - 1.0) * 0.22, 0.72, 1.18)
        eisen = np.array(lin(0x64615B)) * falte * ring_kontrast
        rost_m = np.clip((rauschen(5, 5.5) - 0.36) * 2.2, 0, 1)[..., None] * 0.76
        rost_tief = np.clip((rauschen(9, 3.2) - 0.52) * 2.4, 0, 1)[..., None] * 0.54
        rost_c = np.array(lin(0x7A3F20)) * falte * (0.60 + 0.54 * (ring[..., None] ** 1.15))
        r_st = RNG.random((TEX // 40, TEX // 4)).astype(np.float32)
        st = np.asarray(Image.fromarray((r_st * 255).astype(np.uint8)).resize((TEX, TEX), Image.BICUBIC).filter(ImageFilter.GaussianBlur(1.7)), np.float32) / 255.0
        st_m = np.clip((st - 0.46) * 2.4, 0, 1)[..., None] * 0.36
        b = eisen * (1.0 - rost_m) + rost_c * rost_m
        b = b * (1.0 - rost_tief) + np.array(lin(0x432212)) * falte * rost_tief
        b = b * (1.0 - st_m) + np.array(lin(0x321D13)) * falte * st_m
        mold = np.clip((rauschen(6, 5.5) - 0.53) * 2.4, 0, 1)[..., None] * 0.36
        b = b * (1.0 - mold) + np.array(lin(0x363A28)) * falte * mold
        dreck = np.clip((rauschen(5, 6.0) - 0.46) * 2.1, 0, 1)[..., None] * 0.40
        b = b * (1.0 - dreck) + np.array(lin(ERDE)) * falte * dreck
    else:
        b = a * 0.6
    b *= (0.90 + 0.20 * rauschen(64, 0.7)[..., None])
    return np.clip(srgb(b), 0, 1)


def _knochen_frame(h, t):
    """Orthonormaler Frame (rechts, vorn, längs) für Knochensegment h -> t (beide Rigs blicken -Y)."""
    along = (t - h)
    if along.length < 1e-5:
        along = Vector((0, 0, 1))
    else:
        along = along.normalized()
    ref_fwd = Vector((0, -1, 0))
    fwd = ref_fwd - along * ref_fwd.dot(along)
    if fwd.length < 0.2:
        ref_fwd = Vector((0, 0, 1))
        fwd = ref_fwd - along * ref_fwd.dot(along)
    fwd.normalize()
    right = fwd.cross(along).normalized()
    fwd = along.cross(right).normalized()
    return Matrix((right, fwd, along)).transposed()


def _quaternius_kleid(rig, koerper, kit, kit_name):
    """Passt echte Quaternius-Kleidungsteile (CC0) über LBS-Knochenframes + BVHTree-Abstand sauber auf den Wiedergänger."""
    teile = []
    # BVHTree des bereits skalierten (statur) Evil-Undead-Körpers in Weltkoordinaten
    bm_k = bmesh.new()
    bm_k.from_mesh(koerper.data)
    bm_k.transform(koerper.matrix_world)
    bm_k.normal_update()
    bvh = BVHTree.FromBMesh(bm_k)
    bm_k.free()

    ur_map = {
        'pelvis': 'pelvis', 'spine_01': 'spine_01', 'spine_02': 'spine_02', 'spine_03': 'spine_03',
        'clavicle_l': 'clavicle_l', 'clavicle_r': 'clavicle_r',
        'upperarm_l': 'upperarm_l', 'upperarm_r': 'upperarm_r',
        'lowerarm_l': 'lowerarm_l', 'lowerarm_r': 'lowerarm_r',
        'thigh_l': 'thigh_l', 'thigh_r': 'thigh_r',
        'calf_l': 'calf_l', 'calf_r': 'calf_r',
        'foot_l': 'foot_l', 'foot_r': 'foot_r',
    }

    for idx, spec in enumerate(kit['teile']):
        gp = _quaternius_datei(spec['gltf'])
        tp = _quaternius_datei(spec['tex'])
        if not gp or not tp:
            print('FEHLT Quaternius-Teil:', spec['gltf'], spec['tex'])
            return None
        vorher = {o.name for o in bpy.data.objects}
        bpy.ops.import_scene.gltf(filepath=gp)
        neu = [o for o in bpy.data.objects if o.name not in vorher]
        qrig = next((o for o in neu if o.type == 'ARMATURE'), None)
        qms = [o for o in neu if o.type == 'MESH' and o.name != 'Icosphere' and 'Belt_2' not in o.name]
        # Bei mehreren Netzen nur das Hauptnetz nehmen (z. B. Male_Peasant_Legs, Male_Knight_Body_Cloth)
        basis = spec['gltf'][:-5]
        qm = next((o for o in qms if o.name == basis), qms[0])
        for o in neu:
            if o is not qm:
                if o is not qrig:
                    entferne([o])

        # Frame-Paare q -> u je Knochen bauen
        qM = qrig.matrix_world
        uM = rig.matrix_world
        xf = {}
        for qb_n, ub_n in ur_map.items():
            qb = qrig.data.bones.get(qb_n)
            ub = rig.data.bones.get(ub_n)
            if qb is None or ub is None:
                continue
            qh = qM @ qb.head_local
            qt = knochen_ende(qrig, qb)
            uh = uM @ ub.head_local
            ut = knochen_ende(rig, ub)
            qlen = max((qt - qh).length, 1e-4)
            ulen = max((ut - uh).length, 1e-4)
            qF = _knochen_frame(qh, qt)
            uF = _knochen_frame(uh, ut)
            # Radial etwas schlanker als Quaternius-Standardmensch, damit Lumpen am ausgemergelten Untoten sitzen; BVH schiebt sauber raus
            rad = spec.get('rad', 0.88 if 'Body' in spec['gltf'] else 0.78)
            S = Matrix.Diagonal((rad, rad, ulen / qlen, 1.0))
            xf[qb_n] = Matrix.Translation(uh) @ uF.to_4x4() @ S @ qF.to_4x4().inverted() @ Matrix.Translation(-qh)

        # In Quaternius-Raum trimmen (zerfetzte Beine unterhalb Knie / Ärmel über Ellbogen)
        bpy.ops.object.select_all(action='DESELECT')
        qm.select_set(True); bpy.context.view_layer.objects.active = qm
        for mod in list(qm.modifiers):
            if mod.type == 'ARMATURE':
                qm.modifiers.remove(mod)
        qm.parent = None
        bpy.context.view_layer.update()
        # Quaternius-Weltkoordinaten merken, offene glTF-UV-Nähte verschweißen (UVs pro Ecke bleiben erhalten!),
        # lange Kanten vor dem Ausschneiden fein teilen (organische Risse statt grober Klötze), dann zerfetzen
        bm = bmesh.new(); bm.from_mesh(qm.data)
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-4)
        sub_len = float(spec.get('subdiv_len', 0.0))
        if sub_len > 0.0:
            for _ in range(2):
                lang_e = [e for e in bm.edges if e.calc_length() > sub_len]
                if not lang_e:
                    break
                bmesh.ops.subdivide_edges(bm, edges=lang_e, cuts=1, use_grid_fill=True)
        bm.verts.ensure_lookup_table(); bm.faces.ensure_lookup_table()
        Mw_q = qm.matrix_world
        is_hose = bool(spec.get('hose_risse'))
        rseed = int(spec.get('riss_seed', idx))
        def rausch_q(p):
            return (math.sin(p.x * 37.0 + rseed * 1.9 + 0.7) * math.cos(p.y * 29.0 + 1.1) + math.sin(p.x * 73.0 - p.y * 41.0 + p.z * 53.0) * 0.65) * 0.038
        def loch_rausch(p, ph):
            return (0.55 * math.sin(p.x * 49.0 + p.z * 61.0 + ph) + 0.35 * math.cos(p.y * 43.0 - p.z * 83.0 + ph * 1.7) + 0.25 * math.sin(p.x * 97.0 + p.z * 113.0 - ph)) * 0.28
        weg = []
        for f in bm.faces:
            c = Mw_q @ f.calc_center_median()
            if is_hose:
                is_l = c.x >= 0.0
                cx_leg = 0.091 if is_l else -0.091
                ang = math.atan2(c.y - 0.036, c.x - cx_leg)
                s_base = spec['hose_saum_l'] if is_l else spec['hose_saum_r']
                zack = spec.get('hose_zack', 0.09)
                ph = rseed * 2.1 + (0.0 if is_l else 1.7)
                saum_z = s_base + zack * (
                    0.50 * math.sin(ang * 3.0 + ph)
                    + 0.38 * math.cos(ang * 5.0 - ph * 1.3)
                    + 0.28 * math.sin(ang * 9.0 + ph * 0.7)
                    + 0.16 * math.cos(ang * 13.0 - ph * 0.4)
                )
                if c.z < saum_z:
                    weg.append(f); continue
                slit_weg = False
                for s_side, s_ang, s_len, s_w in spec.get('hose_schlitze', []):
                    if (s_side == 'l') != is_l:
                        continue
                    w_ang = s_ang + 0.18 * math.sin(c.z * 28.0 + rseed * 1.3)
                    da = abs((ang - w_ang + math.pi) % (2.0 * math.pi) - math.pi)
                    w_eff = s_w * (1.0 + 0.35 * math.sin(c.z * 67.0 + rseed))
                    if da < w_eff and c.z < min(0.83, saum_z + s_len):
                        slit_weg = True; break
                if slit_weg:
                    weg.append(f); continue
                hole_weg = False
                for h_side, h_fb, hz, hx_off, hrx, hrz, hph in spec.get('hose_loecher', []):
                    if (h_side == 'l') != is_l:
                        continue
                    if h_fb == 'f' and c.y >= 0.032:
                        continue
                    if h_fb == 'b' and c.y <= 0.032:
                        continue
                    dx = (c.x - (cx_leg + hx_off)) / hrx
                    dz = (c.z - hz) / hrz
                    if (dx * dx + dz * dz) < (1.0 + loch_rausch(c, hph)) and c.z < 0.85:
                        hole_weg = True; break
                if hole_weg:
                    weg.append(f); continue
            else:
                zr = rausch_q(c) if spec.get('zerfetzt') else 0.0
                hem_seed = int(spec.get('hem_seed', rseed))
                ang_t = math.atan2(c.y - 0.025, c.x)
                hem_tilt = float(spec.get('hem_tilt', 0.0))
                hem_amp = float(spec.get('hem_amp', 0.04))
                hem_wave = hem_amp * (
                    0.50 * math.sin(ang_t * 3.0 + hem_seed * 1.7)
                    + 0.36 * math.cos(ang_t * 5.0 - hem_seed * 1.1)
                    + 0.28 * math.sin(ang_t * 9.0 + hem_seed * 0.5)
                    + 0.16 * math.cos(ang_t * 13.0 + hem_seed * 2.3)
                )
                saum_t = spec['min_z_q'] + hem_tilt * max(-1.0, min(1.0, c.x / 0.15)) + hem_wave
                if c.z < saum_t:
                    weg.append(f); continue
                slit_t = False
                for sx, slen, sw, sfb in spec.get('ober_schlitze', []):
                    if sfb == 'f' and c.y >= 0.025:
                        continue
                    if sfb == 'b' and c.y <= 0.025:
                        continue
                    wx = sx + 0.014 * math.sin(c.z * 34.0 + hem_seed)
                    if abs(c.x - wx) < sw * (0.85 + 0.4 * math.sin(c.z * 71.0 + sx * 19.0)) and c.z < saum_t + slen:
                        slit_t = True; break
                if slit_t:
                    weg.append(f); continue
                if 'asym_arm_l' in spec and c.x > 0.0:
                    arm_ang = math.atan2(c.y - 0.02, c.z - 1.44)
                    arm_cap = spec['asym_arm_l'] + 0.042 * (0.55 * math.sin(arm_ang * 3.0 + hem_seed) + 0.45 * math.cos(arm_ang * 6.0 - 0.9))
                    if c.x > arm_cap:
                        weg.append(f); continue
                elif 'asym_arm_r' in spec and c.x < 0.0:
                    arm_ang = math.atan2(c.y - 0.02, c.z - 1.44)
                    arm_cap = spec['asym_arm_r'] + 0.048 * (0.55 * math.cos(arm_ang * 3.0 - hem_seed) + 0.45 * math.sin(arm_ang * 7.0 + 1.1))
                    if -c.x > arm_cap:
                        weg.append(f); continue
                elif abs(c.x) > spec['max_x_arm'] + zr * 0.8:
                    weg.append(f); continue
                hole_t = False
                for h_fb, hx, hz, hrx, hrz, hph in spec.get('ober_loecher', []):
                    if h_fb == 'f' and c.y >= 0.030:
                        continue
                    if h_fb == 'b' and c.y <= 0.030:
                        continue
                    if spec.get('shoulder_fit') and c.z > 1.365:
                        continue
                    dx = (c.x - hx) / hrx
                    dz = (c.z - hz) / hrz
                    if (dx * dx + dz * dz) < (1.0 + loch_rausch(c, hph)):
                        hole_t = True; break
                if hole_t:
                    weg.append(f); continue
                if spec.get('shoulder_fit'):
                    max_sx = 0.160 - max(0.0, c.z - 1.34) * 0.28
                    if c.z > 1.33 and abs(c.x) > max_sx:
                        weg.append(f); continue
        if weg:
            bmesh.ops.delete(bm, geom=weg, context='FACES')
            bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
        bm.faces.ensure_lookup_table()
        seen_f = set(); comps = []
        for f in bm.faces:
            if f.index in seen_f:
                continue
            st = [f]; seen_f.add(f.index); comp = []
            while st:
                u = st.pop(); comp.append(u)
                for e in u.edges:
                    for nf in e.link_faces:
                        if nf.index not in seen_f:
                            seen_f.add(nf.index); st.append(nf)
            comps.append(comp)
        if len(comps) > 1:
            comps.sort(key=lambda c_: -len(c_))
            tiny = [f for c_ in comps[1:] if len(c_) < 28 for f in c_]
            if tiny:
                bmesh.ops.delete(bm, geom=tiny, context='FACES')
                bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
        for _ in range(3):
            spitz = [f for f in bm.faces if sum(1 for e in f.edges if len(e.link_faces) > 1) <= 1]
            if not spitz:
                break
            bmesh.ops.delete(bm, geom=spitz, context='FACES')
            bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
        bm.to_mesh(qm.data); bm.free(); qm.data.update()

        # Ausdünnen auf Ziel-Dreiecke (mit UV-Erhalt!)
        vorher_t = tris([qm])
        if vorher_t > spec['tris']:
            dm = qm.modifiers.new('weniger', 'DECIMATE')
            dm.ratio = spec['tris'] / vorher_t
            bpy.context.view_layer.objects.active = qm
            bpy.ops.object.modifier_apply(modifier=dm.name)

        # LBS-Übertragung jeder Ecke von Quaternius-Ruhelage nach Evil-Undead-Ruhelage
        q_vgn = {g.index: g.name for g in qm.vertex_groups}
        welt_p = []
        for v in qm.data.vertices:
            pq = Mw_q @ v.co
            acc = Vector((0, 0, 0)); wsum = 0.0
            for g in v.groups:
                bn = q_vgn.get(g.group, '')
                if bn in xf and g.weight > 1e-4:
                    acc += (xf[bn] @ pq) * g.weight
                    wsum += g.weight
            if wsum > 1e-4:
                welt_p.append(acc / wsum)
            else:
                welt_p.append(pq)

        # 1) BVHTree-Abstand sichern (Ecken + Flächenmitten + Kantenmitten -> NULL Durchdringung / Z-Fighting!)
        abstand = spec['abstand']
        bm_f = bmesh.new(); bm_f.from_mesh(qm.data)
        bm_f.verts.ensure_lookup_table(); bm_f.faces.ensure_lookup_table()
        face_vi = [[v.index for v in f.verts] for f in bm_f.faces]
        edge_vi = [(e.verts[0].index, e.verts[1].index) for e in bm_f.edges]
        nb_map = {v.index: [e.other_vert(v).index for e in v.link_edges] for v in bm_f.verts}
        b_verts = {v.index for v in bm_f.verts if v.is_boundary}
        bm_f.free()

        def push_out(pts, runden=2, abst=abstand):
            out = list(pts)
            for _ in range(runden):
                for i, p in enumerate(out):
                    loc, nrm, _, dist = bvh.find_nearest(p)
                    if loc is None or dist > 0.10:
                        continue
                    sgn = (p - loc).dot(nrm)
                    if sgn < abst:
                        out[i] = loc + nrm * abst
                # Auch Flächenmitten & Kantenmitten gegen Durchdringung großer Dreiecke sichern!
                extra = [Vector((0, 0, 0)) for _ in out]
                hits = [0] * len(out)
                for vis in face_vi:
                    c = sum((out[j] for j in vis), Vector()) / len(vis)
                    loc, nrm, _, dist = bvh.find_nearest(c)
                    if loc is None or dist > 0.10:
                        continue
                    sgn = (c - loc).dot(nrm)
                    if sgn < abst * 0.85:
                        d = (abst * 0.90 - sgn) * nrm
                        for j in vis:
                            extra[j] += d; hits[j] += 1
                for i0, i1 in edge_vi:
                    m = (out[i0] + out[i1]) * 0.5
                    loc, nrm, _, dist = bvh.find_nearest(m)
                    if loc is None or dist > 0.10:
                        continue
                    sgn = (m - loc).dot(nrm)
                    if sgn < abst * 0.85:
                        d = (abst * 0.90 - sgn) * nrm
                        extra[i0] += d; hits[i0] += 1
                        extra[i1] += d; hits[i1] += 1
                for i in range(len(out)):
                    if hits[i]:
                        out[i] = out[i] + extra[i] / hits[i]
            return out

        # Hosen: aufgeblasenes Quaternius-Volumen (besonders Hüftbeutel & Oberschenkel) eng an die ausgemergelten Knochen anlegen!
        if is_hose:
            for i, p in enumerate(welt_p):
                loc, nrm, _, dist = bvh.find_nearest(p, 0.30)
                if loc is None:
                    continue
                abst_p = 0.020 if p.z > 0.76 else abstand
                if dist > abst_p * 1.25 and dist < 0.20:
                    target_p = loc + nrm * (abst_p * 1.10)
                    w_t = 0.80 if p.z > 0.80 else 0.62
                    welt_p[i] = p.lerp(target_p, w_t)
        # Kettenhemd: überstehende Schulterspitzen & seitlich abstehende Armlochkanten sauber eng an Schulter/Rumpf anlegen
        if spec.get('shoulder_fit'):
            sh_z_ref = max(
                (uM @ rig.data.bones['clavicle_l'].head_local).z,
                (uM @ rig.data.bones['upperarm_l'].head_local).z,
            )
            for i, p in enumerate(welt_p):
                loc, nrm, _, dist = bvh.find_nearest(p, 0.35)
                if loc is None:
                    continue
                if p.z > sh_z_ref - 0.16 and abs(p.x) > 0.085:
                    # Direkt an den abfallenden Schulterbogen heranziehen (keine Flügel/Hörner!)
                    p_new = p.lerp(loc + nrm * 0.015, 0.90)
                    slope_cap = 1.490 - max(0.0, abs(p_new.x) - 0.075) * 0.95
                    if p_new.z > slope_cap:
                        p_new.z = slope_cap
                    if abs(p_new.x) > 0.155 and p_new.z > 1.36:
                        p_new.x = math.copysign(0.155, p_new.x)
                    welt_p[i] = p_new
                elif p.z > 1.16 and abs(p.x) > 0.145 and dist > 0.032:
                    welt_p[i] = p.lerp(loc + nrm * 0.022, 0.65)

        welt_p = push_out(welt_p, 2, abstand * (0.68 if spec.get('shoulder_fit') else 1.0))
        # 2) Sanfte Glättung (an Schultern/Hosen etwas stärker für faltenreichen, anliegenden Sitz), dann Abstand hart sichern
        n_sm = 5 if spec.get('shoulder_fit') else (2 if is_hose else 1)
        for _ in range(n_sm):
            sm = []
            for i, p in enumerate(welt_p):
                nbs = nb_map.get(i, [])
                if len(nbs) >= 2:
                    avg = sum((welt_p[j] for j in nbs), Vector()) / len(nbs)
                    fac = 0.45 if (spec.get('shoulder_fit') and p.z > 1.32 and abs(p.x) > 0.085) else (0.28 if is_hose else 0.22)
                    sm.append(p.lerp(avg, fac))
                else:
                    sm.append(p)
            welt_p = sm
        if spec.get('shoulder_fit'):
            for i, p in enumerate(welt_p):
                if abs(p.x) > 0.095 and p.z > 1.35:
                    slope_cap = 1.490 - max(0.0, abs(p.x) - 0.075) * 0.95
                    loc, nrm, _, _ = bvh.find_nearest(p, 0.35)
                    q = Vector((p.x, p.y, min(p.z, slope_cap)))
                    if loc is not None:
                        q = q.lerp(loc + nrm * 0.014, 0.55)
                        q.z = min(q.z, slope_cap)
                    welt_p[i] = q
            welt_p = push_out(welt_p, 2, 0.015)
        elif is_hose:
            # Sicherstellen, dass im Hüft-/Bund-/Oberschenkelbereich (z > 0.68) auch in Hockstellung keine Haut durchblitzt
            welt_p = push_out(welt_p, 3, abstand)
            for i, p in enumerate(welt_p):
                if p.z > 0.68:
                    loc, nrm, _, dist = bvh.find_nearest(p, 0.22)
                    min_h = 0.028 if p.y < 0.03 else 0.022
                    if loc is not None and (p - loc).dot(nrm) < min_h:
                        welt_p[i] = loc + nrm * min_h
        else:
            welt_p = push_out(welt_p, 3, abstand)

        # Zurück in lokalen Raum von `koerper` (identische Weltmatrix zum Rig)
        qm.matrix_world = koerper.matrix_world.copy()
        Mi_k = qm.matrix_world.inverted()
        for i, v in enumerate(qm.data.vertices):
            v.co = Mi_k @ welt_p[i]
        qm.data.update()

        # Vertex-Groups auf Evil-Undead-Knochen säubern & normalisieren (Head/leaf/root weg)
        erlaubt = sorted(set(ur_map.values()))
        g_neu = {n: qm.vertex_groups.get(n) or qm.vertex_groups.new(name=n) for n in erlaubt}
        for v in qm.data.vertices:
            ws = {}
            for g in v.groups:
                bn = q_vgn.get(g.group, '')
                if bn in ur_map and g.weight > 1e-4:
                    # Kettenhemd-Ärmelausschnitt ohne upperarm-Hochziehen halten!
                    if spec.get('shoulder_fit') and ur_map[bn].startswith('upperarm_'):
                        ws['clavicle_' + ur_map[bn][-1]] = ws.get('clavicle_' + ur_map[bn][-1], 0.0) + g.weight * 0.55
                        ws['spine_03'] = ws.get('spine_03', 0.0) + g.weight * 0.45
                    else:
                        ws[ur_map[bn]] = ws.get(ur_map[bn], 0.0) + g.weight
            # Entferne alte fremde Gewichte
            for g in list(v.groups):
                qm.vertex_groups[g.group].remove([v.index])
            if not ws:
                # Nächsten erlaubten Knochen wählen
                wp = qm.matrix_world @ v.co
                best = min(erlaubt, key=lambda bn: (wp - (uM @ rig.data.bones[bn].head_local)).length)
                ws = {best: 1.0}
            ws_sortiert = sorted(ws.items())
            s_w = sum(w for _, w in ws_sortiert)
            for bn, w in ws_sortiert:
                g_neu[bn].add([v.index], w / s_w, 'REPLACE')
        # Nicht benutzte leere Gruppen entfernen
        for g in list(qm.vertex_groups):
            if g.name not in erlaubt:
                qm.vertex_groups.remove(g)

        qm.parent = rig
        qm.matrix_parent_inverse = koerper.matrix_parent_inverse.copy()
        qm.matrix_basis = koerper.matrix_basis.copy()
        am = qm.modifiers.new('Armature', 'ARMATURE')
        am.object = rig
        # Textur speichern mit Präfix `tex_untoter_<tag>-<kit>-<idx>.jpg` -> relief.json!
        tag = spec['tag']
        tex_arr = kleid_bild(tp, spec['modus'], kit_name)
        tex_lin = np.where(tex_arr <= 0.04045, tex_arr / 12.92, ((tex_arr + 0.055) / 1.055) ** 2.4)
        z_min_h = min(p.z for p in welt_p)
        z_max_h = max(p.z for p in welt_p)
        if is_hose:
            def hose_moder(X, grob=False):
                w = np.clip((z_min_h + 0.24 - X[:, 2]) / 0.20, 0.0, 1.0)
                w *= (0.58 + 0.42 * np.sin(X[:, 0] * 29.0 + X[:, 1] * 21.0 + rseed))
                knie_m = np.clip(1.0 - np.abs(X[:, 2] - 0.58) / 0.12, 0.0, 1.0) * np.clip((-X[:, 1] + 0.04) / 0.10, 0.0, 1.0)
                return np.clip(np.maximum(w, knie_m * 0.62), 0.0, 1.0)
            tex_lin = male_lage(tex_lin, qm, hose_moder, lin(0x281E14), 0.56, 2.5)
        else:
            def ober_moder(X, grob=False):
                saum_m = np.clip((z_min_h + 0.13 - X[:, 2]) / 0.12, 0.0, 1.0) * (0.52 + 0.48 * np.sin(X[:, 0] * 33.0 - X[:, 1] * 27.0 + rseed))
                achsel_m = np.clip(1.0 - np.abs(np.abs(X[:, 0]) - 0.14) / 0.08, 0.0, 1.0) * np.clip(1.0 - np.abs(X[:, 2] - 1.32) / 0.11, 0.0, 1.0)
                kragen_m = np.clip((X[:, 2] - (z_max_h - 0.07)) / 0.07, 0.0, 1.0) * 0.32
                return np.clip(np.maximum(np.maximum(saum_m, achsel_m * 0.48), kragen_m), 0.0, 1.0)
            dreck_col = lin(0x362216) if spec['modus'] == 'kette_ober' else lin(0x3B2F20)
            tex_lin = male_lage(tex_lin, qm, ober_moder, dreck_col, 0.48, 2.2)
        tex_arr = np.clip(srgb(tex_lin), 0.0, 1.0)
        png = speichere(tex_arr, '%s-%s-%d' % (tag, kit_name, idx))
        material(qm, png, 'Stoff_%s_%d' % (tag, idx))
        ca = qm.data.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER')
        b_ring1 = {nb for vi in b_verts for nb in nb_map.get(vi, [])} - b_verts
        is_kette = (spec['modus'] == 'kette_ober')
        for poly in qm.data.polygons:
            for li in poly.loop_indices:
                vi = qm.data.loops[li].vertex_index
                vz = welt_p[vi].z
                if is_hose and vz > 0.88:
                    ca.data[li].color = (1.0, 1.0, 1.0, 1.0)
                elif is_kette and vz > 1.38:
                    ca.data[li].color = (0.98, 0.94, 0.90, 1.0)
                elif vi in b_verts:
                    ca.data[li].color = (0.58, 0.49, 0.41, 1.0) if is_kette else (0.56, 0.49, 0.41, 1.0)
                elif vi in b_ring1:
                    ca.data[li].color = (0.86, 0.80, 0.74, 1.0)
                else:
                    ca.data[li].color = (1.0, 1.0, 1.0, 1.0)
        qm.data.color_attributes.active_color = ca
        qm.name = 'Kit_%s_%d' % (tag, idx)
        entferne([qrig])
        print('KIT %s (%s): %d -> %d Dreiecke, Abstand >= %.3f m, Bild %s' % (
            qm.name, spec['gltf'], vorher_t, tris([qm]), abstand, os.path.basename(png)))
        teile.append(qm)
    return teile


def anteil(rig, b, p):
    """Lage einer Ecke längs ihres Knochens (Ruhelage): 0 am Kopf des Knochens, 1 am Ende."""
    h, t = rig.matrix_world @ b.head_local, knochen_ende(rig, b)
    ax = t - h
    return max(0.0, min(1.0, (p - h).dot(ax) / max(ax.length_squared, 1e-9)))


def huelle(rig, koerper, kit, name):
    """Kit als Hülle aus dem Körpernetz: Flächen, deren Ecken an den Knochen der Hülle hängen (im Anteil längs des Knochens),
    kopiert und längs der Normalen nach außen gesetzt; Löcher und ein zerrissener Saum nach Rauschen im Raum."""
    o = koerper.copy(); o.data = koerper.data.copy(); o.name = 'Kit'
    bpy.context.scene.collection.objects.link(o)
    namen = {g.index: g.name for g in o.vertex_groups}
    Mw = o.matrix_world
    drin = np.zeros(len(o.data.vertices), bool)
    rand = np.zeros(len(o.data.vertices))
    for v in o.data.vertices:
        if not v.groups:
            continue
        g = max(v.groups, key=lambda g: g.weight)
        bn = namen.get(g.group, '')
        b = rig.data.bones.get(bn)
        if b is None:
            continue
        for teil, (u0, u1) in kit['huelle'].items():
            if bn.startswith(teil):
                u = anteil(rig, b, Mw @ v.co)
                if u0 <= u <= u1:
                    drin[v.index] = True
                    rand[v.index] = (u1 - u) if u1 < 1 else 1.0
                break
    bm = bmesh.new(); bm.from_mesh(o.data)
    bm.verts.ensure_lookup_table(); bm.faces.ensure_lookup_table()
    # zerrissener Saum und Löcher: Rauschen im Raum (Ruhelage), damit links und rechts verschieden reißen
    def rausch(p):
        return (math.sin(p.x * 61.0 + 1.3) * math.sin(p.y * 47.0 + 0.7) * math.sin(p.z * 53.0 + 2.1)) * 0.5 + 0.5
    weg = []
    for f in bm.faces:
        if not all(drin[v.index] for v in f.verts):
            weg.append(f); continue
        c = Mw @ f.calc_center_median()
        r = min(rand[v.index] for v in f.verts)
        if r < kit['saum'] and rausch(c) < 0.55:
            weg.append(f); continue
        if RNG.random() < kit['loecher'] * (0.4 + rausch(c)):
            weg.append(f)
    bmesh.ops.delete(bm, geom=weg, context='FACES')
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context='VERTS')
    bm.normal_update()
    d = kit['dicke'] / max(Mw.to_scale()[0], 1e-6)
    for v in bm.verts:
        v.co = v.co + v.normal * d
    bm.to_mesh(o.data); bm.free()
    print('KIT %s: %d Flächen, %d Dreiecke, %.3f m nach außen' % (name, len(o.data.polygons), tris([o]), kit['dicke']))
    return o


def statur(rig, netze, dicke):
    """Liste 1: jede Ecke um die echte Achse ihres Hauptknochens (head -> Kind-head) dicker oder dünner; Kopf und Hals bleiben."""
    if abs(dicke - 1.0) < 1e-3:
        return
    Mr = rig.matrix_world
    achsen = {b.name: (Mr @ b.head_local, knochen_ende(rig, b)) for b in rig.data.bones}
    for o in netze:
        namen = {g.index: g.name for g in o.vertex_groups}
        Mk, Mi = o.matrix_world, o.matrix_world.inverted()
        for v in o.data.vertices:
            if not v.groups:
                continue
            g = max(v.groups, key=lambda g: g.weight)
            bn = namen.get(g.group, '')
            if bn not in achsen or bn in ('head', 'neck_01', 'jaw1'):
                continue
            h, t = achsen[bn]
            p = Mk @ v.co
            ax = t - h
            u = max(0.0, min(1.0, (p - h).dot(ax) / max(ax.length_squared, 1e-9)))
            q = h + ax * u
            v.co = Mi @ (q + (p - q) * dicke)
    print('STATUR Dicke %.2f (echte Gelenkachsen)' % dicke)


def naegel(rig, koerper):
    """Liste 2: schwarze Nägel. Das Netz hängt nur bis zum zweiten Fingerglied (*_02): Ecken im vorderen Teil dieses Glieds
    (Anteil längs des Knochens über NAGEL_AB) als Eckfarbe dunkel (Bild mal Eckfarbe)."""
    ca = koerper.data.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER')
    glied = {g.index: g.name for g in koerper.vertex_groups if g.name.endswith(('_02_l', '_02_r')) and not g.name.startswith('thumb')}
    glied.update({g.index: g.name for g in koerper.vertex_groups if g.name.startswith('thumb_02')})
    Mw = koerper.matrix_world
    spitz_ecke = set()
    for v in koerper.data.vertices:
        for g in v.groups:
            if g.group in glied and g.weight > 0.5:
                b = rig.data.bones.get(glied[g.group])
                if b is not None and anteil(rig, b, Mw @ v.co) > NAGEL_AB:
                    spitz_ecke.add(v.index)
    nagel = lin(NAGEL) / np.maximum(lin(0x6C685E), 1e-3)
    n = 0
    for p in koerper.data.polygons:
        spitz = sum(vi in spitz_ecke for vi in p.vertices) >= 2
        c = (float(nagel[0]), float(nagel[1]), float(nagel[2]), 1.0) if spitz else (1.0, 1.0, 1.0, 1.0)
        n += spitz
        for li in p.loop_indices:
            ca.data[li].color = c
    koerper.data.color_attributes.active_color = ca
    print('NAEGEL %d Flächen dunkel' % n)


def uebertrage(rig, anim_rig, a, nm):
    """Die Bewegungsdateien des Kaufs tragen ihr Gerüst in der ersten Haltung als Ruhelage (gemessen: lokale Drehungen fast null,
    auf das Gerüst des Körpers gelegt stand er in der T-Haltung). Darum je Bild die Lage jedes Knochens im Raum des Gerüsts aus der
    Bewegungsdatei nehmen und für unser Gerüst in lokale Werte umrechnen (Blender: Lage = Eltern-Lage · Eltern-Ruhe⁻¹ · Ruhe · lokal)."""
    from mathutils import Quaternion
    setze(anim_rig, a)
    r0, r1 = int(a.frame_range[0]), int(a.frame_range[1])
    knochen = [b for b in rig.data.bones if b.name in anim_rig.pose.bones]
    werte = {b.name: [] for b in knochen}
    for f in range(r0, r1 + 1):
        bpy.context.scene.frame_set(f)
        W = rig.matrix_world.inverted() @ anim_rig.matrix_world
        lage = {}
        for b in knochen:     # Eltern vor Kindern (Blender ordnet so)
            ziel = W @ anim_rig.pose.bones[b.name].matrix
            lage[b.name] = ziel
            if b.parent is not None and b.parent.name in lage:
                basis = (lage[b.parent.name] @ b.parent.matrix_local.inverted() @ b.matrix_local).inverted() @ ziel
            else:
                basis = b.matrix_local.inverted() @ ziel
            l, q, sc = basis.decompose()
            werte[b.name].append((l, q, sc))
    neu = bpy.data.actions.new(nm)
    neu.use_fake_user = True
    sl = neu.slots.new('OBJECT', rig.name)
    st = neu.layers.new('Ebene').strips.new(type='KEYFRAME')
    cb = st.channelbag(sl, ensure=True)
    n = r1 - r0 + 1
    for b in knochen:
        reihe = werte[b.name]
        for pfad, k, wahl in (('location', 3, 0), ('rotation_quaternion', 4, 1), ('scale', 3, 2)):
            for i in range(k):
                fc = cb.fcurves.new('pose.bones["%s"].%s' % (b.name, pfad), index=i)
                fc.keyframe_points.add(n)
                co = []
                vorher = None
                for j, w in enumerate(reihe):
                    v = w[wahl]
                    if wahl == 1:     # Vorzeichen der Drehung stetig halten (kein Sprung über die Gegenseite)
                        if vorher is not None and v.dot(vorher) < 0:
                            v = -v
                        vorher = v
                        reihe[j] = (w[0], v, w[2])
                    co += [r0 + j, v[i]]
                fc.keyframe_points.foreach_set('co', co)
                for kp in fc.keyframe_points:
                    kp.interpolation = 'LINEAR'
                fc.update()
    for pb in rig.pose.bones:
        pb.rotation_mode = 'QUATERNION'
    return neu


def aktionen(d, rig):
    akt = {}
    for nm, q in NAMEN:
        f = os.path.join(d, 'EvilUndead@%s.fbx' % q)
        if not os.path.exists(f):
            print('FEHLT Bewegung', q); continue
        neu = importiere(f)
        a = aktion_von(neu)
        ar = next((o for o in neu if o.type == 'ARMATURE'), None)
        if a is None or ar is None:
            entferne(neu); print('FEHLT Aktion', q); continue
        akt[nm] = uebertrage(rig, ar, a, nm + ' Kauf')
        entferne(neu)
        bpy.data.actions.remove(a)
    return akt


def setze(rig, a):
    rig.animation_data.action = a
    if slot(a) is not None:
        rig.animation_data.action_slot = slot(a)


def fuss_tempo(rig, a, s):
    """Tempo aus den Füßen am Boden (m/s in unseren Metern): je Fuß im tiefsten Drittel seiner Höhe die Bewegung nach hinten."""
    setze(rig, a)
    r0, r1 = int(a.frame_range[0]), int(a.frame_range[1])
    v = []
    for fuss in ('foot_l', 'foot_r'):
        pts = []
        for f in range(r0, r1 + 1):
            bpy.context.scene.frame_set(f)
            pts.append((rig.matrix_world @ rig.pose.bones[fuss].tail).copy())
        z = np.array([p.z for p in pts]); y = np.array([p.y for p in pts])
        m = z < np.percentile(z, 33)
        dy = np.diff(y) * FPS
        v += list(dy[m[1:]])
    return abs(float(np.median(v))) if v else 0.0


def baue(kit_name):
    kit = KITS[kit_name]
    fbx, d, albedo = quelle()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scn = bpy.context.scene
    scn.render.fps = FPS
    teile = importiere(fbx)
    rig = next(o for o in teile if o.type == 'ARMATURE')
    netze = {o.name: o for o in teile if o.type == 'MESH'}
    koerper = netze['body1']
    zaehne = next(o for n, o in netze.items() if n.startswith('teeth'))
    augen = next(o for n, o in netze.items() if n.startswith('eyes'))
    INFO = {'waffen': [], 'geruest': 'kauf', 'kit': kit_name, 'statur': kit['statur']}
    print('DREIECKE Körper %d -> %d, Zähne %d -> %d, Augen %d -> %d' % (*duenn(koerper, KOERPER_DREIECKE),
          *duenn(zaehne, ZAEHNE_DREIECKE), *duenn(augen, AUGEN_DREIECKE)))
    dicke, hoehe = STATUR[kit['statur']]
    statur(rig, [koerper], dicke)
    material(koerper, speichere(haut_bild(albedo, koerper, kit), 'haut-' + kit_name), 'Haut')
    kleid = _quaternius_kleid(rig, koerper, kit, kit_name) if kit.get('teile') else None
    if kleid is None:
        print('HINWEIS Fallback auf huelle() für', kit_name)
        hk = huelle(rig, koerper, kit, kit_name)
        material(hk, speichere(stoff_bild(kit), 'stoff-' + kit_name), 'Stoff')
        eckfarbe(hk, (1.0, 1.0, 1.0))
        kleid = [hk]
    naegel(rig, koerper)
    material(zaehne, None, 'Zahn', ZAHN)
    material(augen, None, 'Auge', AUGE)
    alle = [koerper, zaehne, augen] + kleid
    # ------------------------------------------------ Größe (Liste 1): Scheitel aufrecht in der Ruhelage
    P = welt_netz(alle, 1)
    s = float(os.environ.get('HOEHE', hoehe)) / max(P[:, 2].max() - P[:, 2].min(), 1e-4)
    rig.animation_data_create()
    akt = aktionen(d, rig)     # vor dem Maßstab: die Lage der Knochen wird im Raum des Gerüsts übertragen
    aussen = bpy.data.objects.new('Wiedergaenger', None)
    scn.collection.objects.link(aussen)
    rig.parent = aussen
    aussen.scale = (s, s, s)
    bpy.context.view_layer.update()
    for nm in ('Stehen', 'Gehen', 'Hieb'):
        if nm not in akt:
            sys.exit('%s fehlt im Kauf' % nm)
    setze(rig, akt['Stehen'])
    f0 = int(akt['Stehen'].frame_range[0])
    P = welt_netz([koerper], f0)
    lo, hi = P.min(0), P.max(0)
    aussen.location = (-(lo[0] + hi[0]) / 2, -(lo[1] + hi[1]) / 2, -lo[2])
    bpy.context.view_layer.update()
    P = welt_netz([koerper], f0)
    lo, hi = P.min(0), P.max(0)
    INFO['groesse_cm'] = round(float(hi[2] - lo[2]) * 100, 1)
    INFO['aufrecht_cm'] = round(hoehe * 100, 1)
    INFO['breite_m'] = round(float(hi[0] - lo[0]), 3)
    INFO['ursprung'] = [round(float(x), 4) for x in aussen.location]
    kopf = rig.matrix_world @ rig.pose.bones['head'].head
    becken = rig.matrix_world @ rig.pose.bones['pelvis'].head
    hand = min((rig.matrix_world @ rig.pose.bones[h].tail).z for h in ('hand_l', 'hand_r'))
    knie = (rig.matrix_world @ rig.pose.bones['calf_l'].head).z
    print('MASS Stehen: hoch %.3f (aufrecht %.2f), breit %.3f, Kopf %.2f m vor dem Becken, Hand %.2f m hoch, Knie %.2f m, Maßstab %.4f' % (
        hi[2] - lo[2], hoehe, hi[0] - lo[0], becken.y - kopf.y, hand, knie, s))
    # ------------------------------------------------ Wurzelweg aus den Füßen (der Kauf läuft auf der Stelle)
    wege = {}
    for nm in TEMPO_AUS:
        if nm not in akt:
            continue
        v = fuss_tempo(rig, akt[nm], s)
        n = int(akt[nm].frame_range[1] - akt[nm].frame_range[0])
        wege[nm] = [[0.0, round(v * i / FPS, 4)] for i in range(n + 1)]
        print('WEG %s: Füße am Boden %.2f m/s, %d Bilder' % (nm, v, n + 1))
    for nm, vz in (('Ausweichen', 1), ('Ausweichen links', -1)):
        if nm in akt:
            n = int(akt[nm].frame_range[1] - akt[nm].frame_range[0])
            wege[nm] = [[round(vz * AUSWEICHEN_M * (i / n) ** 0.8, 4), 0.0] for i in range(n + 1)]
    INFO['weg'] = wege
    INFO['fps'] = FPS
    # ------------------------------------------------ Spuren
    for nm, a in akt.items():
        a2 = a.copy(); a2.name = nm; a2.use_fake_user = True
        tr = rig.animation_data.nla_tracks.new(); tr.name = nm
        st = tr.strips.new(nm, int(a2.frame_range[0]), a2)
        if slot(a2) is not None and hasattr(st, 'action_slot'):
            st.action_slot = slot(a2)
        INFO.setdefault('zeiten', {})[nm] = round((st.action_frame_end - st.action_frame_start) / FPS, 3)
    for tr in rig.animation_data.nla_tracks:
        tr.mute = True
    gehoben, tief = {}, {}
    for nm in INFO['zeiten']:
        a = bpy.data.actions[nm]
        setze(rig, a)
        r0, r1 = int(a.frame_range[0]), int(a.frame_range[1])
        rig.location.z = 0.0
        # Grundlinie: der tiefste Punkt der ganzen Bewegung auf den Boden (Ausweichen schwebte 4 cm, Kriechen lag 30 cm im Boden)
        if nm not in IM_BODEN_ERLAUBT:
            rig.location.z = -min(float(welt_netz(alle, f)[:, 2].min()) for f in range(r0, r1 + 1)) / max(s, 1e-6)
        for f in range(r0, r1 + 1):
            rig.keyframe_insert('location', frame=f)
        if nm not in IM_BODEN_ERLAUBT:
            hoch = 0.0
            for _ in range(4):
                rest = 0.0
                for f in range(r0, r1 + 1):
                    z = float(welt_netz(alle, f)[:, 2].min())
                    if z < -0.002:
                        scn.frame_set(f)
                        rig.location.z = rig.location.z - z / max(s, 1e-6)
                        rig.keyframe_insert('location', frame=f)
                        hoch = max(hoch, rig.location.z * s)
                        rest = min(rest, z)
                if rest > -0.002:
                    break
            if hoch > 0.0:
                gehoben[nm] = round(float(hoch), 3)
        tief[nm] = round(min(float(welt_netz(alle, f)[:, 2].min()) for f in range(r0, r1 + 1)), 3)
    INFO['gehoben_m'] = gehoben
    INFO['tiefster_punkt_m'] = tief
    print('BODEN gehoben (m): %s; tiefster Punkt je Bewegung: %s' % (gehoben, tief))
    # Aufschlag des Hiebs (figur.gd „hieb“): Bild, in dem eine Hand (Fingerspitze) am weitesten vorn ist
    a = bpy.data.actions['Hieb']
    setze(rig, a)
    r0, r1 = int(a.frame_range[0]), int(a.frame_range[1])
    best = None
    for f in range(r0, r1 + 1):
        scn.frame_set(f); bpy.context.view_layer.update()
        for h in ('middle_02_r', 'middle_02_l', 'hand_r', 'hand_l'):
            if h not in rig.pose.bones:
                continue
            kp = rig.matrix_world @ rig.pose.bones[h].tail
            if best is None or -kp.y > best[1]:
                best = (f, -kp.y, kp)
    f_auf, _, kp = best
    INFO['hieb'] = [round(math.hypot(kp.x, kp.y), 3), round((f_auf - r0) / FPS, 3), round(-math.degrees(math.atan2(kp.x, -kp.y)), 1), round(kp.z, 2)]
    print('HIEB Aufschlag Bild %d (%.2f s von %.2f s): Krallen %.2f m vor dem Ursprung, %.0f Grad, %.2f m hoch' % (
        f_auf, (f_auf - r0) / FPS, (r1 - r0) / FPS, INFO['hieb'][0], -INFO['hieb'][2], INFO['hieb'][3]))
    rig.animation_data.action = None
    rig.location.z = 0.0
    for tr in rig.animation_data.nla_tracks:
        tr.mute = False
    for alt, neu in UMBENENNEN.items():
        if alt in rig.data.bones:
            rig.data.bones[alt].name = neu
    INFO['dreiecke'] = tris(alle)
    print('DREIECKE gesamt %d (Körper %d, Kleidung %d, Zähne %d, Augen %d)' % (INFO['dreiecke'], tris([koerper]), tris(kleid), tris([zaehne]), tris([augen])))
    bpy.ops.object.select_all(action='DESELECT')
    for o in [aussen, rig] + alle:
        o.select_set(True)
    pfad = os.path.join(OUT, '%s-%s.glb' % (ID, kit_name))
    bpy.ops.export_scene.gltf(filepath=pfad, export_format='GLB', use_selection=True, export_animations=True, export_skins=True,
                              export_animation_mode='NLA_TRACKS', export_yup=True, export_apply=False,
                              export_image_format='JPEG', export_jpeg_quality=88, export_vertex_color='ACTIVE',
                              export_all_vertex_colors=False,
                              export_optimize_animation_keep_anim_object=True, export_optimize_animation_keep_anim_armature=True)
    print('SEKUNDEN_BAU', round(time.time() - T0, 1))   # Cäsar 13.12.: Bauzeit ins Log, nicht in die Datei (Gegenprobe Lauf 49041736463)
    print('GLB %s %d Bytes' % (pfad, os.path.getsize(pfad)))
    return INFO


if __name__ == '__main__':
    auspacken()
    namen = [os.environ['KIT']] if os.environ.get('KIT') else list(KITS)
    info = {}
    for n in namen:
        info[n] = baue(n)
    json.dump(info, open(os.path.join(OUT, '%s-info.json' % ID), 'w'), indent=1, ensure_ascii=False)
    print('KAUFUNTOTER FERTIG %.1f s, Kits %s' % (time.time() - T0, ', '.join(namen)))

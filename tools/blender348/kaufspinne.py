# 494 Riesenspinne (Wochenziel 03.11. Reihe 3; Sokrates 15:4x: Kauf 348.12c nehmen, „nur Fehlendes selbst bauen, Spinne ohne
# Treffer“): gekaufte Protofactor „Darkness Spider“ (privates Repo, $KAUF, nie hierher und nie als Artefakt) nach
# `LISTE-FIGUREN.md` „Riesenspinne“ (Liste 348.11 b, gebilligt Chef 25.10., 23:33).
# Liste: Beine Spitze zu Spitze 1,5–1,7 m, Körper 40–55 cm hoch; acht Augen, zwei groß, matt; behaarte Kieferklauen mit
# gedämpften Gifttropfen; drei Häute auf einen Blick verschieden (schwarz mit blutroter Sanduhr; braun mit hellen Streifen und
# Beinringen; blassgrau mit Winkelmustern und Narben); Vorderbeine leicht erhoben, Giftzähne halb offen.
# Bemalung wie bei den anderen Kauftieren: aus dem Kaufbild nur die Helligkeit (Zeichnung, Behaarung), die Farben sind unsere;
# das Leuchtbild (ILLUM) bleibt weg (Liste „Augen matt“, 348.11 b „Leuchten nur, wo eine sichtbare Quelle ist“). Muster im Raum
# gemalt (Sanduhr, Streifen, Beinringe, Winkel, Narben), nicht ins Bild gezeichnet: die Kauf-UV ist links und rechts gespiegelt.
# Bewegungen unter unseren Namen (figur.gd), Wurzelweg aus den _RM-Dateien. Es fehlen im Kauf: Treffer und Ausweichen —
# Treffer wird aus dem Stehen gebaut (Zusammenzucken), Ausweichen aus dem Kriechen mit seitlichem Wurzelweg.
# Aufruf: KAUF=<ordner> OUT=<ordner> [FELL=schwarz] python -I kaufspinne.py
#         -> <OUT>/giant_spider-<haut>.glb, giant_spider-info.json
import os, sys, glob, json, math, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
T0 = time.time()
import bpy
import numpy as np
from mathutils import Vector, Matrix
from kaufratte import lin, srgb, tris, aktion_von, weg as entferne, slot, welt_netz, importiere

KAUF = os.environ.get('KAUF', '')
OUT = os.environ.get('OUT', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'out'))
os.makedirs(OUT, exist_ok=True)
ID = 'giant_spider'
DREIECKE = 5800              # Modellregel 7: unter 6.000 (Kauf 6.192)
TEX = 1024                   # Handy
# Liste 1 verlangt beides: Beine Spitze zu Spitze 1,5–1,7 m und Körper 40–55 cm hoch. Der Kauf ist flacher (bei 1,62 m Spannweite
# nur 38 cm Körper), darum auf die untere Körpergrenze 0,40 m skaliert, solange die Spannweite unter SPANNE_MAX bleibt.
KOERPER = float(os.environ.get('KOERPER', '0.40'))
SPANNE_MAX = float(os.environ.get('SPANNE_MAX', '1.70'))
SPANNE = float(os.environ.get('SPANNE', '1.62'))
FPS = 30
RNG = np.random.default_rng(494)

# Liste 4: drei Häute auf einen Blick verschieden. (Grund, Zeichnung dunkel, Muster) als sRGB; „muster“ je Haut unten
HAEUTE = {
    'schwarz': {'grund': 0x2A2420, 'tief': 0x121010, 'muster': 0x8A1414, 'zeichnung': 'sanduhr'},
    'braun': {'grund': 0x5A3E24, 'tief': 0x241A10, 'muster': 0xC2A273, 'zeichnung': 'streifen'},
    'grau': {'grund': 0x7E7A70, 'tief': 0x34322E, 'muster': 0xD2CEC2, 'zeichnung': 'winkel'},
}
# K1-004 Tiefwaldspinne (Chef Daumen 454514399, WEG 1): eigener Körper 1,35x, v3-Haut Ockergelb-Schwarz, 100 % matt
GROSS_ID = 'great_spider'
GROSS_FAKTOR = 1.35
HAEUTE_GROSS = {
    'schwarzgelb': {'grund': 0x2A2420, 'tief': 0x121010, 'muster': 0xC2A273, 'zeichnung': 'v3_schwarzgelb'},
}
AUGE = 0x151214             # Liste 3: acht Augen, zwei groß, matt (kein Leuchten)
GIFT = 0x6A6A48             # Gifttropfen gedämpft, nicht grell grün
KLAUE = 0x1C1A18

# Bewegungen: unser Name <- Kaufdatei (ohne „DARKNESS_SPIDER@“); Schleife = läuft im Spiel in Schleife
NAMEN = [('Stehen', 'idleNormal', True), ('Lefzen', 'idleLookAroundNormal', True), ('Drohen', 'idleThreat', True),
         ('Gehen', 'crawlNormal', True), ('Rennen', 'crawlThreat', True), ('Biss', 'Bite', False),
         ('Sprungbiss', 'jumpBiteNormal', False), ('Netzwurf', 'throwSpiderWebNormal', False),
         ('Bisskette', 'Bite3HitCombo', False), ('Tod', 'deathNormal', False)]
# Wurzelweg: unser Name <- Kaufdatei mit und ohne _RM
WEGE = [('Gehen', 'crawlNormal'), ('Rennen', 'crawlThreat'), ('Sprungbiss', 'jumpBiteNormal')]
# Rennen: das Kriechen in Drohhaltung ist nur so schnell wie das normale; schneller abspielen bis zu diesem Tempo (m/s)
TEMPO_ZIEL = {'Rennen': 2.2}
AUSWEICHEN_M = float(os.environ.get('AUSWEICHEN_M', '1.2'))     # Satz zur Seite (m), Beine aus dem Kriechen
AUSWEICHEN_BILDER = 10
TREFFER_BILDER = 9


def quelle():
    if not KAUF:
        sys.exit('KAUF fehlt (Ordner mit den gekauften Modellen)')
    t = sorted(glob.glob(os.path.join(KAUF, '**', 'DARKNESS_SPIDER.FBX'), recursive=True))
    # 595 (Lauf 352: eine halb ausgepackte Kopie aus dem Rar lag vorn, Blender: „ASCII FBX files are not supported“): nur ganze
    # binäre FBX (Kopf „Kaydara FBX Binary“), die anderen werden genannt
    for f in t:
        if open(f, 'rb').read(18) != b'Kaydara FBX Binary':
            print('QUELLE übergangen (kein binäres FBX): %s' % f)
    t = [f for f in t if open(f, 'rb').read(18) == b'Kaydara FBX Binary']
    if not t:
        sys.exit('DARKNESS_SPIDER.FBX nicht gefunden unter %s' % KAUF)
    # 968 (Lauf 43051633587): im Kaufordner liegen zwei Fassungen, „DARKNESS SPIDER RAW FILES“ als ASCII-FBX (Blender liest sie nicht)
    # und die aus dem Unity-Paket; sortiert kam die ASCII-Fassung zuerst. Nur Binär-FBX nehmen (Kopf „Kaydara FBX Binary“).
    binaer = [f for f in t if open(f, 'rb').read(18) == b'Kaydara FBX Binary']
    if not binaer:
        sys.exit('DARKNESS_SPIDER.FBX nur als ASCII-FBX vorhanden (Blender liest sie nicht): %s' % ', '.join(t))
    print('SPINNE Quelle %s (von %d)' % (binaer[0], len(t)), flush=True)
    return binaer[0], os.path.dirname(binaer[0])


def bild(pfad, kante):
    from PIL import Image
    im = Image.open(pfad).convert('RGB')
    if im.size[0] != kante:
        im = im.resize((kante, kante), Image.LANCZOS)
    return np.asarray(im, dtype=np.float32) / 255.0


def uv_mitte(me, poly, kante):
    uv = me.uv_layers.active.data
    q = np.array([uv[li].uv[:] for li in poly.loop_indices])
    return q.mean(0) * np.array([kante, kante])


def male_lage(b, o, fn, farbe, staerke=1.0, weich=1.0):
    """Muster nach der Lage im Raum (Ruhelage, Modellmeter) ins UV-Bild: Gewicht je Bildpunkt aus fn(Punkte) -> 0..1."""
    from PIL import Image, ImageFilter
    Hh, Ww = b.shape[:2]
    mk = np.zeros((Hh, Ww), np.float32)
    me = o.data
    uv = me.uv_layers.active.data
    me.calc_loop_triangles()
    M = np.array(o.matrix_world)
    co = np.empty(len(me.vertices) * 3); me.vertices.foreach_get('co', co)
    P = co.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3]
    for tri in me.loop_triangles:
        P3 = P[list(tri.vertices)]
        if fn(P3.mean(0)[None, :], grob=True)[0] < 0.01:
            continue
        q = np.array([(uv[li].uv[0] % 1 * Ww, (1 - uv[li].uv[1] % 1) * Hh) for li in tri.loops])
        x0, y0 = np.floor(q.min(0)).astype(int); x1, y1 = np.ceil(q.max(0)).astype(int) + 1
        x0, y0 = max(x0, 0), max(y0, 0); x1, y1 = min(x1, Ww), min(y1, Hh)
        if x1 <= x0 or y1 <= y0:
            continue
        gx, gy = np.meshgrid(np.arange(x0, x1) + 0.5, np.arange(y0, y1) + 0.5)
        d = (q[1, 1] - q[2, 1]) * (q[0, 0] - q[2, 0]) + (q[2, 0] - q[1, 0]) * (q[0, 1] - q[2, 1])
        if abs(d) < 1e-9:
            continue
        l0 = ((q[1, 1] - q[2, 1]) * (gx - q[2, 0]) + (q[2, 0] - q[1, 0]) * (gy - q[2, 1])) / d
        l1 = ((q[2, 1] - q[0, 1]) * (gx - q[2, 0]) + (q[0, 0] - q[2, 0]) * (gy - q[2, 1])) / d
        l2 = 1 - l0 - l1
        drin = (l0 >= -0.02) & (l1 >= -0.02) & (l2 >= -0.02)
        X = (l0[..., None] * P3[0] + l1[..., None] * P3[1] + l2[..., None] * P3[2]).reshape(-1, 3)
        w = np.clip(fn(X), 0, 1).reshape(l0.shape)
        mk[y0:y1, x0:x1] = np.where(drin, np.maximum(mk[y0:y1, x0:x1], w), mk[y0:y1, x0:x1])
    mk = Image.fromarray((np.clip(mk, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(weich * Ww / 1024))
    mk = np.asarray(mk, dtype=np.float32)[..., None] / 255.0 * staerke
    return b * (1 - mk) + np.array(farbe)[None, None, :] * mk


def gewicht_feld(o, teile):
    """Summe der Gewichte aller Knochen, deren Name einen der Teile enthält."""
    idx = {g.index for g in o.vertex_groups if any(t in g.name for t in teile)}
    w = np.zeros(len(o.data.vertices))
    for v in o.data.vertices:
        for g in v.groups:
            if g.group in idx:
                w[v.index] += g.weight
    return w


# Augen (gemessen am Kaufnetz, Ruhelage): die zwei großen sitzen bei x ±0,052, y −0,097, z 0,370 (dort markiert sie das
# Leuchtbild des Kaufs); die sechs kleinen ringsherum. Alle matt (Liste 3), kein Leuchten.
AUGEN_GROSS = [(0.052, -0.097, 0.370), (-0.052, -0.097, 0.370)]
AUGEN_KLEIN = [(0.022, -0.112, 0.377), (-0.022, -0.112, 0.377), (0.078, -0.108, 0.360), (-0.078, -0.108, 0.360),
               (0.040, -0.125, 0.352), (-0.040, -0.125, 0.352)]
R_GROSS, R_KLEIN = 0.023, 0.014     # r2 (Prüfer r1, r2: nur zwei dunkle Punkte): größer, dazu ein matter Rand
AUGENRAND = 0x56504A
# Körperteile im Kaufnetz (gemessen): Hinterleib y 0,12…0,54, Vorderteil y −0,15…0,13, Klauen y −0,35…−0,13


def muster_fn(art):
    """Zeichnung je Haut (Liste 4) als Funktion der Lage im Kaufnetz; grob=True nur für den Vorentscheid je Fläche."""
    if art == 'sanduhr':
        def fn(X, grob=False):
            # blutrote Sanduhr oben auf dem Hinterleib: zwei Dreiecke, die sich in der Mitte berühren
            y = (X[:, 1] - 0.33) / 0.16          # −1 … 1 über den Hinterleib
            x = X[:, 0] / 0.19
            oben = np.clip((X[:, 2] - 0.30) / 0.06, 0, 1)
            breit = 0.06 + 0.85 * np.abs(y) ** 1.2     # Taille schmal, Enden breit: Sanduhr (r1: Block)
            s = np.clip((1.0 - np.abs(x) / np.maximum(breit, 1e-3)) * 6, 0, 1) * (np.abs(y) < 0.92)
            if grob:
                return np.clip(s * 3 + oben * 0.2, 0, 1)
            return s * oben
    elif art == 'streifen':
        def fn(X, grob=False):
            # helle Längsstreifen auf dem Hinterleib, Ringe auf den Beinen
            oben = np.clip((X[:, 2] - 0.28) / 0.08, 0, 1)
            hl = np.clip((X[:, 1] - 0.12) / 0.05, 0, 1)
            streifen = np.clip((np.cos(X[:, 0] / 0.19 * math.pi * 3.0) * 0.5 + 0.5) ** 2 * 2.2 - 0.3, 0, 1) * hl * oben
            arm = np.clip((np.abs(X[:, 0]) - 0.18) / 0.05, 0, 1)
            ring = (np.cos(np.abs(X[:, 0]) / 0.075 * math.pi * 2.0) * 0.5 + 0.5) ** 4 * arm
            if grob:
                return np.clip(streifen * 3 + ring * 3, 0, 1)
            return np.clip(np.maximum(streifen, ring * 0.8), 0, 1)
    else:
        def fn(X, grob=False):
            # Winkelmuster (Zickzack quer) auf dem Hinterleib und Narben am Vorderteil
            oben = np.clip((X[:, 2] - 0.28) / 0.08, 0, 1)
            hl = np.clip((X[:, 1] - 0.14) / 0.05, 0, 1)
            w = np.abs(((X[:, 1] - np.abs(X[:, 0]) * 0.8) / 0.065) % 1.0 - 0.5)
            winkel = np.clip((1.0 - w / 0.22) * 2.0, 0, 1) * hl * oben
            narbe = np.zeros(len(X))
            for a0, a1 in (((0.045, -0.10, 0.40), (-0.02, 0.02, 0.38)), ((-0.06, -0.06, 0.39), (-0.09, 0.06, 0.36))):
                a0 = np.array(a0); a1 = np.array(a1); seg = a1 - a0
                t = np.clip(((X - a0) @ seg) / (seg @ seg), 0, 1)
                ab = np.linalg.norm(X - (a0 + t[:, None] * seg), axis=1)
                narbe = np.maximum(narbe, np.clip((1.0 - ab / 0.010) * 1.6, 0, 1))
            if grob:
                return np.clip(winkel * 3 + narbe * 8, 0, 1)
            return np.clip(np.maximum(winkel, narbe), 0, 1)
    return fn


def kugeln(punkte, radius):
    def fn(X, grob=False):
        w = np.zeros(len(X))
        r = radius * (3.0 if grob else 1.0)
        for p in punkte:
            d = np.linalg.norm(X - np.array(p), axis=1)
            w = np.maximum(w, np.clip((r - d) / (r * 0.35), 0, 1))
        return w
    return fn


def bemale(mesh, tex_dir, haut):
    """Kaufbild -> unsere Haut: nur die Helligkeit bleibt (Zeichnung, Behaarung), Farben und Muster sind unsere."""
    a = bild(os.path.join(tex_dir, 'DARKNESS_SPIDER_ALBEDO.jpg'), TEX)
    lum = a.mean(2)
    med = float(np.median(lum[lum > 0.03]))
    t = np.clip(lum / max(med, 1e-3), 0.25, 1.9)[..., None]
    grund = np.array(lin(haut['grund'])); tief = np.array(lin(haut['tief']))
    b = tief + (grund - tief) * np.clip((t - 0.5) / 1.1, 0, 1) ** 0.9
    b = b * (0.75 + 0.45 * t) / 1.2
    # feine Behaarung: gerichtetes Rauschen, damit der Panzer nicht glatt wirkt
    r = RNG.random((TEX // 6, TEX // 6)).astype(np.float32)
    from PIL import Image, ImageFilter
    st = Image.fromarray((r * 255).astype(np.uint8)).resize((TEX, TEX), Image.BILINEAR).filter(ImageFilter.GaussianBlur(0.8))
    b *= (0.9 + 0.2 * (np.asarray(st, np.float32)[..., None] / 255.0))
    b = male_lage(b, mesh, muster_fn(haut['zeichnung']), lin(haut['muster']), 0.95, 0.9)
    # Rand zuerst (etwas heller, matt), dann die Augen darauf: so sind acht Augen auf dunkler Haut zu erkennen
    b = male_lage(b, mesh, kugeln(AUGEN_KLEIN, R_KLEIN * 1.5), lin(AUGENRAND), 0.9, 0.5)
    b = male_lage(b, mesh, kugeln(AUGEN_GROSS, R_GROSS * 1.4), lin(AUGENRAND), 0.9, 0.5)
    b = male_lage(b, mesh, kugeln(AUGEN_KLEIN, R_KLEIN), lin(AUGE), 0.95, 0.4)
    b = male_lage(b, mesh, kugeln(AUGEN_GROSS, R_GROSS), lin(AUGE), 0.98, 0.4)
    # Kieferklauen dunkel, Giftzähne mit gedämpftem Tropfen (Liste 3)
    w_kl = gewicht_feld(mesh, ('chelicere',))
    return np.clip(srgb(b), 0, 1), w_kl


def bemale_v3_schwarzgelb(mesh, tex_dir):
    """v3-Haut (K1-004, Chef Daumen 454514399): schmutziges, gedämpftes Ockergelb auf tiefem Schwarz, 100 % matt."""
    from PIL import Image, ImageFilter
    global RNG
    rng_alt = RNG
    try:
        RNG = np.random.default_rng(494)
        arr_s, w_kl = bemale(mesh, tex_dir, HAEUTE['schwarz'])
        RNG = np.random.default_rng(494)
        arr_b, _ = bemale(mesh, tex_dir, HAEUTE['braun'])
    finally:
        RNG = rng_alt
    H, W = arr_s.shape[:2]
    lum_b = arr_b.mean(axis=2)
    lum_s = arr_s.mean(axis=2)
    redness_s = arr_s[..., 0] - arr_s[..., 2]
    is_eye_neutral = (np.minimum(lum_s, lum_b) > 0.16) & (redness_s < 0.08)
    rng = np.random.default_rng(1004)
    n_coarse = np.asarray(
        Image.fromarray((rng.random((28, 28)) * 255).astype(np.uint8))
        .resize((W, H), Image.BILINEAR)
        .filter(ImageFilter.GaussianBlur(14)),
        dtype=np.float32,
    ) / 255.0
    n_med = np.asarray(
        Image.fromarray((rng.random((110, 110)) * 255).astype(np.uint8))
        .resize((W, H), Image.BILINEAR)
        .filter(ImageFilter.GaussianBlur(3.0)),
        dtype=np.float32,
    ) / 255.0
    n_fine = np.asarray(
        Image.fromarray((rng.random((360, 360)) * 255).astype(np.uint8))
        .resize((W, H), Image.BILINEAR),
        dtype=np.float32,
    ) / 255.0
    dirt = np.clip(0.45 * n_coarse + 0.35 * n_med + 0.20 * n_fine, 0.0, 1.0)
    base_lum = np.where(redness_s > 0.08, lum_s * 0.36, lum_s * 0.68)
    dark_chitin = base_lum[..., None] * np.array([0.80, 0.79, 0.77], dtype=np.float32)
    dark_chitin *= (0.84 + 0.24 * (1.0 - dirt))[..., None]
    dark_col = np.where(is_eye_neutral[..., None], arr_s, dark_chitin)
    raw_mask = np.clip((lum_b - 0.165) / 0.28, 0.0, 1.0) * (~is_eye_neutral).astype(np.float32)
    erode = np.clip(0.76 + 0.30 * (lum_b / 0.45) - 0.32 * dirt, 0.22, 0.96)
    w = (np.clip((raw_mask - 0.22) / 0.35, 0.0, 1.0) * erode)[..., None]
    ochre_base = np.array([0.65, 0.515, 0.15], dtype=np.float32)
    mud_ochre = np.array([0.36, 0.29, 0.105], dtype=np.float32)
    grain = np.clip(lum_b / 0.37, 0.60, 0.98)[..., None]
    mud_mix = np.clip(0.08 + 0.34 * dirt, 0.0, 0.42)[..., None]
    stripe_col = (ochre_base * (1.0 - mud_mix) + mud_ochre * mud_mix) * grain
    out = dark_col * (1.0 - w) + stripe_col * w
    return np.clip(out, 0, 1), w_kl


def material(mesh, png, roughness=0.6):
    mat = bpy.data.materials.new('Spinne')
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get('Principled BSDF')
    ti = mat.node_tree.nodes.new('ShaderNodeTexImage')
    ti.image = bpy.data.images.load(png, check_existing=False)
    mat.node_tree.links.new(ti.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = roughness     # Panzer glänzt etwas, aber nicht nass (great_spider: 1,0 matt)
    if roughness >= 1.0 and 'Specular IOR Level' in bsdf.inputs:
        bsdf.inputs['Specular IOR Level'].default_value = 0.0
    mesh.data.materials.clear()
    mesh.data.materials.append(mat)


def aktionen(d, rig):
    """Bewegungen des Kaufs holen (je Datei eine), auf unser Gerüst legen (gleiche Knochennamen); {Kaufname: Aktion}."""
    akt = {}
    for _, q, _ in NAMEN:
        f = os.path.join(d, 'DARKNESS_SPIDER@%s.FBX' % q)
        if not os.path.exists(f):
            print('FEHLT Bewegung', q); continue
        neu = importiere(f)
        a = aktion_von(neu)
        if a is None:
            entferne(neu); print('FEHLT Aktion', q); continue
        a.use_fake_user = True
        akt[q] = a
        entferne(neu)
    return akt


def bilder(rig, a, f0, f1):
    """Lokale Drehungen (und Becken-Ort) je Bild einer Aktion auf unserem Gerüst."""
    rig.animation_data.action = a
    if slot(a) is not None:
        rig.animation_data.action_slot = slot(a)
    aus = []
    for f in range(f0, f1 + 1):
        bpy.context.scene.frame_set(f)
        aus.append({pb.name: (pb.rotation_quaternion.copy(), pb.location.copy(), pb.scale.copy()) for pb in rig.pose.bones})
    return aus


def setze_bilder(rig, name, folge):
    """Folge von Haltungen als eigene Aktion (ein Bild je Eintrag)."""
    a = bpy.data.actions.new(name)
    a.use_fake_user = True
    rig.animation_data.action = a
    if slot(a) is not None:
        rig.animation_data.action_slot = slot(a)
    for i, haltung in enumerate(folge):
        for pb in rig.pose.bones:
            q, l, s = haltung[pb.name]
            pb.rotation_quaternion = q; pb.location = l; pb.scale = s
            pb.keyframe_insert('rotation_quaternion', frame=i + 1)
            pb.keyframe_insert('location', frame=i + 1)
    return a


def treffer_bauen(rig, akt):
    """Im Kauf fehlt der Treffer (Sokrates 15:4x). Aus dem Stehen und dem Anfang des Todes gebaut: Zusammenzucken, gedämpft,
    dann zurück ins Stehen — so bleibt die Spinne erkennbar und zuckt nur."""
    for pb in rig.pose.bones:
        pb.rotation_mode = 'QUATERNION'
    ruhe = bilder(rig, akt['idleNormal'], int(akt['idleNormal'].frame_range[0]), int(akt['idleNormal'].frame_range[0]))[0]
    f0 = int(akt['deathNormal'].frame_range[0])
    tod = bilder(rig, akt['deathNormal'], f0, f0 + 5)
    folge = []
    for i in range(TREFFER_BILDER):
        t = i / (TREFFER_BILDER - 1)
        staerke = math.sin(math.pi * min(1.0, t * 1.15)) * 0.45     # hin und zurück, höchstens 45 % des Todesanfangs
        q = tod[min(len(tod) - 1, int(round(t * (len(tod) - 1))))]
        haltung = {}
        for b, (rq, loc, sc) in ruhe.items():
            zq, zl, zs = q[b]
            haltung[b] = (rq.slerp(zq, staerke), loc.lerp(zl, staerke), sc)
        folge.append(haltung)
    return setze_bilder(rig, 'Treffer', folge)


def ausweichen_bauen(rig, akt):
    """Im Kauf fehlt ein Satz zur Seite: die Beine laufen wie im Kriechen, der Wurzelweg trägt sie seitlich (AUSWEICHEN_M)."""
    f0 = int(akt['crawlNormal'].frame_range[0])
    folge = bilder(rig, akt['crawlNormal'], f0, f0 + AUSWEICHEN_BILDER)
    rechts = setze_bilder(rig, 'Ausweichen', folge)
    links = setze_bilder(rig, 'Ausweichen links', folge)
    return rechts, links


def haltung(rig, mesh, akt, namen):
    """Liste 5: Vorderbeine leicht erhoben und wippend, Giftzähne halb offen. Der Kauf stellt sie flach und geschlossen; in Ruhe
    und Drohen die Vorderbeine (leg_*_0, im Kauf die vordersten: Spitze bei y −0,47) heben und die Kieferklauen öffnen, je Bild.
    Die Drehrichtung wird gemessen, nicht geraten: beide Vorzeichen probieren, das nehmen, das die Spitze hebt bzw. öffnet."""
    heben = math.radians(float(os.environ.get('VORDERBEIN', '16')))
    oeffnen = math.radians(float(os.environ.get('KLAUE_AUF', '18')))
    wippen = math.radians(float(os.environ.get('WIPPEN', '5')))
    ENDE = {b[:-2]: (b[:-2] + '_d' if b[:-2] + '_d' in rig.pose.bones else b) for b in ('leg_L_0_a', 'leg_R_0_a')}

    def dreh(pb, achse, w):
        h = pb.matrix.translation.copy()
        pb.matrix = Matrix.Translation(h) @ Matrix.Rotation(w, 4, achse) @ Matrix.Translation(-h) @ pb.matrix
        bpy.context.view_layer.update()

    def spitze(nm):
        return (rig.matrix_world @ rig.pose.bones[nm].tail).copy()

    def achse_bein(b):
        p0 = (rig.matrix_world @ rig.pose.bones[b].head)
        p1 = spitze(ENDE[b[:-2]])
        d = Vector((p1.x - p0.x, p1.y - p0.y, 0.0))
        return (d.normalized().cross(Vector((0, 0, 1))) if d.length > 1e-4 else Vector((1, 0, 0)))

    # Vorzeichen messen (am ersten Bild von Stehen)
    a0 = bpy.data.actions.get(namen[0])
    rig.animation_data.action = a0
    if slot(a0) is not None:
        rig.animation_data.action_slot = slot(a0)
    bpy.context.scene.frame_set(int(a0.frame_range[0]))
    VZ = {}
    for b in ('leg_L_0_a', 'leg_R_0_a'):
        ax = achse_bein(b); z0 = spitze(ENDE[b[:-2]]).z
        dreh(rig.pose.bones[b], ax, heben)
        hoch = spitze(ENDE[b[:-2]]).z - z0
        dreh(rig.pose.bones[b], ax, -heben)
        VZ[b] = (ax, 1.0 if hoch > 0 else -1.0, abs(hoch))
    ziel = float(os.environ.get('VORDERBEIN_M', '0.07'))     # beide Seiten gleich weit heben (die Achsen liegen nicht spiegelbildlich)
    VZ = {b: (ax, vz * min(2.5, ziel / max(h, 1e-3)), h) for b, (ax, vz, h) in VZ.items()}
    KL = {}
    for b in ('chelicere_L_a', 'chelicere_R_a'):
        if b not in rig.pose.bones:
            continue
        x0 = abs(spitze(b).x)
        dreh(rig.pose.bones[b], Vector((0, 1, 0)), oeffnen)
        auf = abs(spitze(b).x) - x0
        dreh(rig.pose.bones[b], Vector((0, 1, 0)), -oeffnen)
        KL[b] = 1.0 if auf > 0 else -1.0
    print('HALTUNG gemessen: Hub je Vorderbein %s m, Klauen %s' % (
        {k: round(v[2], 3) for k, v in VZ.items()}, KL))
    gemessen = {}
    for nm in namen:
        a = bpy.data.actions.get(nm)
        if a is None:
            continue
        rig.animation_data.action = a
        if slot(a) is not None:
            rig.animation_data.action_slot = slot(a)
        f0, f1 = int(a.frame_range[0]), int(a.frame_range[1])
        bpy.context.scene.frame_set(f0)
        vorher = [round(spitze(ENDE[b[:-2]]).z, 3) for b in ('leg_L_0_a', 'leg_R_0_a')]
        for f in range(f0, f1 + 1):
            bpy.context.scene.frame_set(f)
            ph = math.sin(2 * math.pi * (f - f0) / max(f1 - f0, 1) * 2.0)
            for b, (ax, vz, _) in VZ.items():
                pb = rig.pose.bones[b]
                dreh(pb, ax, vz * (heben + wippen * ph))
                pb.keyframe_insert('rotation_quaternion', frame=f)
                pb.keyframe_insert('location', frame=f)
            for b, vz in KL.items():
                pb = rig.pose.bones[b]
                dreh(pb, Vector((0, 1, 0)), vz * oeffnen)
                pb.keyframe_insert('rotation_quaternion', frame=f)
                pb.keyframe_insert('location', frame=f)
        bpy.context.scene.frame_set(f0)
        nachher = [round(spitze(ENDE[b[:-2]]).z, 3) for b in ('leg_L_0_a', 'leg_R_0_a')]
        klauen = round(abs(spitze('chelicere_L_a').x - spitze('chelicere_R_a').x), 3) if len(KL) == 2 else None
        gemessen[nm] = {'vorderbein_m': [vorher, nachher], 'klauen_auf_m': klauen}
    rig.animation_data.action = None
    print('HALTUNG je Bewegung: %s' % gemessen)
    return gemessen


def wurzelweg(d, rig, s):
    """Wurzelweg je Bewegung: Ort des Wurzelknochens aus der _RM-Datei minus dem der Datei ohne Weg, in unseren Metern."""
    wege = {}
    for nm, q in WEGE:
        bahn = []
        for v in (q, q + '_RM'):
            f = os.path.join(d, 'DARKNESS_SPIDER@%s.FBX' % v)
            if not os.path.exists(f):
                break
            neu = importiere(f)
            r = next((o for o in neu if o.type == 'ARMATURE'), None)
            a = aktion_von(neu)
            if r is None or a is None or 'DARKNESS_SPIDER_ROOT' not in r.pose.bones:
                entferne(neu); break
            pb = r.pose.bones['DARKNESS_SPIDER_ROOT']
            pts = []
            for fr in range(int(a.frame_range[0]), int(a.frame_range[1]) + 1):
                bpy.context.scene.frame_set(fr)
                pts.append((r.matrix_world @ pb.matrix).translation.copy())
            bahn.append(pts)
            entferne(neu)
        if len(bahn) < 2:
            print('WEG fehlt', q); continue
        k = min(len(bahn[0]), len(bahn[1]))
        w = []
        for i in range(k):
            p = (bahn[1][i] - bahn[0][i]) - (bahn[1][0] - bahn[0][0])
            w.append([round(p.x * s, 4), round(-p.y * s, 4)])     # Blender −Y vorn = glTF +Z
        wege[nm] = w
        print('WEG %s (%s): %d Bilder, Ende x %.3f z %.3f m, %.2f m/s' % (
            nm, q, k, w[-1][0], w[-1][1], math.hypot(w[-1][0], w[-1][1]) / max((k - 1) / FPS, 1e-3)))
    return wege


def baue(haut_name, skala=1.0, haut=None, out_id=None):
    haut = HAEUTE[haut_name] if haut is None else haut
    out_id = ID if out_id is None else out_id
    fbx, d = quelle()
    tex_dir = d
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scn = bpy.context.scene
    scn.render.fps = FPS
    teile = importiere(fbx)
    rig = next(o for o in teile if o.type == 'ARMATURE')
    mesh = next(o for o in teile if o.type == 'MESH')
    INFO = {}
    # ------------------------------------------------ Ausdünnen (Modellregel 7)
    vorher = tris([mesh])
    if vorher > DREIECKE:
        mod = mesh.modifiers.new('weniger', 'DECIMATE')
        mod.ratio = DREIECKE / vorher
        bpy.context.view_layer.objects.active = mesh
        bpy.ops.object.modifier_apply(modifier=mod.name)
    print('DREIECKE %d -> %d' % (vorher, tris([mesh])))
    INFO['dreiecke'] = tris([mesh])
    # ------------------------------------------------ Bemalen (vor dem Skalieren: die Muster sind im Kaufnetz gemessen)
    if haut.get('zeichnung') == 'v3_schwarzgelb':
        b, _ = bemale_v3_schwarzgelb(mesh, tex_dir)
    else:
        b, _ = bemale(mesh, tex_dir, haut)
    from PIL import Image
    png = os.path.join(OUT, 'tex_spinne_%s.png' % haut_name)
    os.makedirs(OUT, exist_ok=True)
    Image.fromarray((b * 255).astype(np.uint8)).save(png)
    material(mesh, png, 1.0 if haut.get('zeichnung') == 'v3_schwarzgelb' else 0.6)
    # ------------------------------------------------ Bewegungen
    rig.animation_data_create()
    akt = aktionen(d, rig)
    if 'idleNormal' not in akt or 'crawlNormal' not in akt:
        sys.exit('Stehen oder Kriechen fehlt im Kauf')
    treffer_bauen(rig, akt)
    ausweichen_bauen(rig, akt)
    rig.animation_data.action = None
    # ------------------------------------------------ Größe und Boden (Liste 1): Spannweite SPANNE, Füße auf 0
    rig.animation_data.action = akt['idleNormal']
    if slot(akt['idleNormal']) is not None:
        rig.animation_data.action_slot = slot(akt['idleNormal'])
    f0 = int(akt['idleNormal'].frame_range[0])
    P = welt_netz([mesh], f0)
    lo, hi = P.min(0), P.max(0)
    print('MASS gekauft (Stehen): breit %.3f lang %.3f hoch %.3f, Boden %.3f' % (hi[0] - lo[0], hi[1] - lo[1], hi[2] - lo[2], lo[2]))
    s = SPANNE / max(hi[0] - lo[0], 1e-4)
    w_k0 = gewicht_feld(mesh, ('Abdomen', 'cephalothorax'))
    k0 = float(P[np.nonzero(w_k0 > 0.5)[0]][:, 2].max() - lo[2])
    s_k = KOERPER / max(k0, 1e-4)
    if s_k * (hi[0] - lo[0]) <= SPANNE_MAX:
        print('MASS Körper des Kaufs %.3f m: Maßstab %.4f statt %.4f (Spannweite %.3f m)' % (k0, s_k, s, s_k * (hi[0] - lo[0])))
        s = s_k
    s *= skala
    aussen = bpy.data.objects.new('Spinne', None)
    scn.collection.objects.link(aussen)
    rig.parent = aussen
    bpy.context.view_layer.update()
    aussen.scale = (s, s, s)
    bpy.context.view_layer.update()
    P = welt_netz([mesh], f0)
    lo, hi = P.min(0), P.max(0)
    aussen.location = (-(lo[0] + hi[0]) / 2, -(lo[1] + hi[1]) / 2, -lo[2])
    bpy.context.view_layer.update()
    P = welt_netz([mesh], f0)
    lo, hi = P.min(0), P.max(0)
    print('MASS neu (Stehen): breit %.3f lang %.3f hoch %.3f, Boden %.3f, Maßstab %.4f' % (
        hi[0] - lo[0], hi[1] - lo[1], hi[2] - lo[2], lo[2], s))
    INFO['breite_m'] = round(float(hi[0] - lo[0]), 3)
    INFO['laenge_m'] = round(float(hi[1] - lo[1]), 3)
    INFO['hoehe_m'] = round(float(hi[2] - lo[2]), 3)
    # Körperhöhe ohne Beine (Liste 1: Körper 40–55 cm hoch): Hinterleib und Vorderteil
    w_koerper = gewicht_feld(mesh, ('Abdomen', 'cephalothorax'))
    idx = np.nonzero(w_koerper > 0.5)[0]
    dg = bpy.context.evaluated_depsgraph_get()
    e = mesh.evaluated_get(dg); me = e.to_mesh()
    co = np.empty(len(me.vertices) * 3); me.vertices.foreach_get('co', co)
    M = np.array(mesh.matrix_world)
    PK = co.reshape(-1, 3) @ M[:3, :3].T + M[:3, 3]
    e.to_mesh_clear()
    if len(idx):
        INFO['koerper_hoch_m'] = round(float(PK[idx][:, 2].max()), 3)
        print('MASS Körper (Hinterleib, Vorderteil) oben %.3f m' % INFO['koerper_hoch_m'])
    # ------------------------------------------------ Wurzelweg und Tempo
    wege = wurzelweg(d, rig, s)
    wege['Ausweichen'] = [[round(AUSWEICHEN_M * (i / AUSWEICHEN_BILDER) ** 0.8, 4), 0.0] for i in range(AUSWEICHEN_BILDER + 1)]
    wege['Ausweichen links'] = [[-x, z] for x, z in wege['Ausweichen']]
    INFO['weg'] = wege
    INFO['fps'] = FPS
    tempo = {}
    for nm, ziel in TEMPO_ZIEL.items():
        if nm not in wege:
            continue
        w = wege[nm]
        v = math.hypot(w[-1][0], w[-1][1]) / max((len(w) - 1) / FPS, 1e-3)
        tempo[nm] = round(max(1.0, min(3.0, ziel / max(v, 1e-3))), 3)
        print('TEMPO %s: Quelle %.2f m/s, Ziel %.2f m/s, Faktor %.2f' % (nm, v, ziel, tempo[nm]))
    if tempo:
        INFO['tempo'] = tempo
    # ------------------------------------------------ Bewegungen als Spuren (figur.gd spielt sie über ihre Namen)
    def spur(nm, a, schleife=False):
        a2 = a.copy(); a2.name = nm; a2.use_fake_user = True
        tr = rig.animation_data.nla_tracks.new(); tr.name = nm
        st = tr.strips.new(nm, int(a2.frame_range[0]), a2)
        if slot(a2) is not None and hasattr(st, 'action_slot'):
            st.action_slot = slot(a2)
        INFO.setdefault('zeiten', {})[nm] = round((st.action_frame_end - st.action_frame_start) / FPS, 3)
        return st
    for nm, q, _ in NAMEN:
        if q in akt:
            spur(nm, akt[q])
    for nm in ('Treffer', 'Ausweichen', 'Ausweichen links'):
        if nm in bpy.data.actions:
            spur(nm, bpy.data.actions[nm])
    rig.animation_data.action = None
    INFO['haltung'] = haltung(rig, mesh, akt, ('Stehen', 'Lefzen', 'Drohen'))
    # M13: Schleifen vor dem Bodenheben schließen, damit Anfangs- und Endbild dieselbe Beinlage und damit dieselbe Hubhöhe bekommen
    for nm in ('Stehen', 'Lefzen', 'Drohen', 'Gehen', 'Rennen'):
        a = bpy.data.actions.get(nm)
        if a is not None:
            action_loop_schliessen(a, bilder_n=3)
    # Kein Teil im Boden (figur.gd setzt die Figur auf 0): der Kauf taucht im Biss 27 cm, im Rennen 22 cm ein. Die Beine hängen
    # an einem eigenen Zweig (Dummy025) und folgen dem Wurzelknochen nicht (gemessen: ROOT verschieben hebt die Füße nicht),
    # darum hebt der Ort des Gerüsts selbst — eine Spur je Bewegung, die der glTF-Export mitnimmt
    gehoben = {}
    for nm in list(INFO.get('zeiten', {})):
        a = bpy.data.actions.get(nm)
        if a is None:
            continue
        rig.animation_data.action = a
        if slot(a) is not None:
            rig.animation_data.action_slot = slot(a)
        rig.location.z = 0.0     # Grundlinie je Bewegung, sonst wirkt der Hub der vorigen weiter
        for f in range(int(a.frame_range[0]), int(a.frame_range[1]) + 1):
            rig.keyframe_insert('location', frame=f)
        hoch = 0.0
        for _ in range(4):     # in einem Durchgang blieb die Hälfte stehen (der Ort wirkt über den Maßstab); bis es sitzt
            rest = 0.0
            for f in range(int(a.frame_range[0]), int(a.frame_range[1]) + 1):
                bpy.context.scene.frame_set(f)
                z = float(welt_netz([mesh], f)[:, 2].min())
                if z < -0.001:
                    bpy.context.scene.frame_set(f)
                    rig.location.z = rig.location.z - z / max(s, 1e-6)
                    rig.keyframe_insert('location', frame=f)
                    hoch = max(hoch, rig.location.z * s)
                    rest = min(rest, z)
            if rest > -0.001:
                break
        if hoch > 0.0:
            gehoben[nm] = round(hoch, 3)
    rig.animation_data.action = None
    rig.location.z = 0.0
    if gehoben:
        print('BODEN gehoben (m): %s' % gehoben)
    INFO['gehoben_m'] = gehoben
    # Prüfung: in keiner Bewegung im Boden (figur.gd setzt die Figur auf 0)
    tief = {}
    for nm in list(INFO.get('zeiten', {})):
        a = bpy.data.actions.get(nm)
        if a is None:
            continue
        rig.animation_data.action = a
        if slot(a) is not None:
            rig.animation_data.action_slot = slot(a)
        z = 9.0
        for f in range(int(a.frame_range[0]), int(a.frame_range[1]) + 1):
            z = min(z, float(welt_netz([mesh], f)[:, 2].min()))
        tief[nm] = round(z, 3)
    rig.animation_data.action = None
    INFO['tiefster_punkt_m'] = tief
    print('BODEN tiefster Punkt je Bewegung: %s' % tief)
    # 595 (Chef 05.11., 19:2x, Build 266: „Animation Spinne sehr gut, gibt es mehr Angriffsbewegungen/Abwechslung?“): Biss und
    # Bisskette (Bite3HitCombo) je wie kauftier.py „biss“: Kieferklauen am weitesten vorn (−Y), Zeitpunkt, seitlich -> figur.gd
    # [Abstand Ursprung–Rand des Ziels, Zeitpunkt s, Drehung Grad]; figur.gd nimmt für die Bisskette nur den Unterschied zum Biss
    # (der Biss selbst bleibt, wie er abgenommen ist)
    w_kl = gewicht_feld(mesh, ('chelicere',))
    kl = np.nonzero(w_kl > 0.5)[0]
    biss = {}
    for nm in ('Biss', 'Bisskette'):
        a = bpy.data.actions.get(nm)
        if a is None:
            continue
        rig.animation_data.action = a
        if slot(a) is not None:
            rig.animation_data.action_slot = slot(a)
        a0, a1 = int(a.frame_range[0]), int(a.frame_range[1])
        vorn = []
        for f in range(a0, a1 + 1):
            P = np.array([tuple(v) for v in welt_netz([mesh], f)])
            P = P[kl] if len(kl) else P
            i = int(P[:, 1].argmin())
            vorn.append((f, float(P[i, 1]), float(P[i, 0])))
        best = min(vorn, key=lambda x: x[1])
        biss[nm] = [round(-best[1] - 0.07, 3), round((best[0] - a0) / FPS, 3), round(-math.degrees(math.atan2(best[2], -best[1])), 1)]
        print('BISS %s: Kieferklauen vorn %.2f m bei %.2f s (Länge %.2f s), seitlich %.2f m -> %s' % (
            nm, -best[1], (best[0] - a0) / FPS, (a1 - a0) / FPS, best[2], biss[nm]))
    rig.animation_data.action = None
    INFO['biss_je'] = biss
    # ------------------------------------------------ Export
    bpy.ops.object.select_all(action='DESELECT')
    for o in (aussen, rig, mesh):
        o.select_set(True)
    pfad = os.path.join(OUT, '%s-%s.glb' % (out_id, haut_name))
    bpy.ops.export_scene.gltf(filepath=pfad, export_format='GLB', use_selection=True, export_animations=True, export_skins=True,
                              export_animation_mode='NLA_TRACKS', export_yup=True, export_apply=False,
                              export_image_format='JPEG', export_jpeg_quality=88)
    from glbquat import quat_stetig
    quat_stetig(pfad)
    glb_bewegen_haerten(pfad, schleifen=('Stehen', 'Lefzen', 'Drohen', 'Gehen', 'Rennen'), max_grad=55.0, naht_bilder=3)
    print('SEKUNDEN_BAU', round(time.time() - T0, 1))   # Cäsar 13.12.: Bauzeit ins Log, nicht in die Datei (Gegenprobe Lauf 49041736463)
    print('GLB %s %d Bytes' % (pfad, os.path.getsize(pfad)))
    return INFO


def action_loop_schliessen(a, bilder_n=3):
    """M13: Zieht die letzten bilder_n Bilder einer Blender-Aktion weich auf den Wert des ersten Bilds (Drehung & Ort),
    damit Loop-Spuren ohne Naht springen und boden_halten an Anfang und Ende identisch hebt."""
    try:
        fcs = list(a.fcurves)
    except AttributeError:
        fcs = [fc for la in a.layers for st in la.strips for cb in st.channelbags for fc in cb.fcurves]
    a0, a1 = float(a.frame_range[0]), float(a.frame_range[1])
    if a1 - a0 < 1.0:
        return
    quat_groups = {}
    other = []
    for fc in fcs:
        if fc.data_path.endswith('rotation_quaternion'):
            quat_groups.setdefault(fc.data_path, {})[fc.array_index] = fc
        else:
            other.append(fc)
    from mathutils import Quaternion
    for dp, grp in quat_groups.items():
        if len(grp) < 4:
            other.extend(grp.values())
            continue
        q0 = Quaternion([grp[i].evaluate(a0) for i in range(4)]).normalized()
        q1 = Quaternion([grp[i].evaluate(a1) for i in range(4)]).normalized()
        if math.degrees(q0.rotation_difference(q1).angle) < 0.05:
            continue
        if q0.dot(q1) < 0.0:
            q0.negate()
        t_ab = a1 - min(float(bilder_n), a1 - a0)
        xs = sorted({round(kp.co.x, 4) for fc in grp.values() for kp in fc.keyframe_points if kp.co.x >= t_ab - 1e-4})
        for x in xs:
            u = min(max((x - t_ab) / max(a1 - t_ab, 1e-4), 0.0), 1.0)
            w = u * u * (3.0 - 2.0 * u)
            qx = Quaternion([grp[i].evaluate(x) for i in range(4)]).normalized()
            if qx.dot(q0) < 0.0:
                qx.negate()
            qn = qx.slerp(q0, w)
            for i in range(4):
                fc = grp[i]
                hit = next((kp for kp in fc.keyframe_points if abs(kp.co.x - x) < 1e-3), None)
                if hit is not None:
                    hit.co.y = qn[i]
                    hit.interpolation = 'LINEAR'
        for fc in grp.values():
            fc.update()
    for fc in other:
        v0 = fc.evaluate(a0)
        v1 = fc.evaluate(a1)
        if abs(v0 - v1) < 1e-5:
            continue
        t_ab = a1 - min(float(bilder_n), a1 - a0)
        for kp in fc.keyframe_points:
            if kp.co.x >= t_ab - 1e-4:
                u = min(max((kp.co.x - t_ab) / max(a1 - t_ab, 1e-4), 0.0), 1.0)
                w = u * u * (3.0 - 2.0 * u)
                kp.co.y = kp.co.y + (v0 - v1) * w
                kp.interpolation = 'LINEAR'
        fc.update()


def glb_bewegen_haerten(pfad, schleifen=(), max_grad=55.0, naht_bilder=3, max_runden=48):
    """M12/M13: Schließt Loop-Nähte (Drehung & Ort), dämpft echte Gelenksprünge > max_grad °/f per iterativer
    geodätischer Slerp-Entspannung (Endpunkte bleiben fest, normale Bewegung bleibt unberührt) und hält
    alle Quaternion-Vorzeichen danach streng stetig."""
    import struct

    def _norm(q):
        l = math.sqrt(sum(x * x for x in q))
        return tuple(x / l for x in q) if l > 1e-8 else (0.0, 0.0, 0.0, 1.0)

    def _ang(q0, q1):
        d = sum(a * b for a, b in zip(q0, q1))
        return math.degrees(2.0 * math.acos(min(1.0, abs(d))))

    def _slerp(q0, q1, t):
        d = sum(a * b for a, b in zip(q0, q1))
        if d < 0.0:
            q1 = tuple(-x for x in q1)
            d = -d
        if d > 0.9995:
            return _norm(tuple(a + t * (b - a) for a, b in zip(q0, q1)))
        th = math.acos(min(1.0, d))
        sth = math.sin(th)
        w0, w1 = math.sin((1.0 - t) * th) / sth, math.sin(t * th) / sth
        return _norm(tuple(w0 * a + w1 * b for a, b in zip(q0, q1)))

    b = bytearray(open(pfad, 'rb').read())
    jl = struct.unpack_from('<I', b, 12)[0]
    G = json.loads(b[20:20 + jl].decode('utf-8'))
    bin0 = 20 + jl + 8
    schleifen_set = set(schleifen)
    n_naht = 0
    n_glaett = 0
    max_vor = 0.0
    max_nach = 0.0
    for an in G.get('animations', []):
        is_loop = an.get('name', '') in schleifen_set
        for ch in an.get('channels', []):
            path_t = ch['target'].get('path')
            if path_t not in ('rotation', 'translation'):
                continue
            samp = an['samplers'][ch['sampler']]
            acc = G['accessors'][samp['output']]
            if acc.get('componentType') != 5126 or acc.get('sparse'):
                continue
            n = acc['count']
            if n < 3:
                continue
            t_acc = G['accessors'][samp['input']]
            t_bv = G['bufferViews'][t_acc['bufferView']]
            t_st = t_bv.get('byteStride', 4)
            t_o0 = bin0 + t_bv.get('byteOffset', 0) + t_acc.get('byteOffset', 0)
            ts = [struct.unpack_from('<f', b, t_o0 + k * t_st)[0] for k in range(n)]
            bv = G['bufferViews'][acc['bufferView']]
            ncomp = 4 if path_t == 'rotation' else 3
            st = bv.get('byteStride', ncomp * 4)
            o0 = bin0 + bv.get('byteOffset', 0) + acc.get('byteOffset', 0)
            vals = [struct.unpack_from('<%df' % ncomp, b, o0 + k * st) for k in range(n)]
            changed = False
            if path_t == 'translation':
                if is_loop:
                    d = math.sqrt(sum((a - c) ** 2 for a, c in zip(vals[0], vals[-1])))
                    if d > 1e-4:
                        m = min(max(1, naht_bilder), n - 1)
                        diff = tuple(vals[0][c] - vals[-1][c] for c in range(3))
                        for k in range(n - m, n):
                            u = (k - (n - m)) / max(1, m - 1)
                            w = u * u * (3.0 - 2.0 * u)
                            vals[k] = tuple(vals[k][c] + diff[c] * w for c in range(3))
                        vals[-1] = vals[0]
                        changed = True
                        n_naht += 1
            else:
                qs = [_norm(q) for q in vals]
                for k in range(1, n):
                    if sum(a * c for a, c in zip(qs[k - 1], qs[k])) < 0.0:
                        qs[k] = tuple(-x for x in qs[k])
                dts = [max((ts[k] - ts[k - 1]) * 30.0, 1e-3) for k in range(1, n)]
                v0 = max(_ang(qs[k - 1], qs[k]) / dts[k - 1] for k in range(1, n))
                max_vor = max(max_vor, v0)
                if is_loop and _ang(qs[0], qs[-1]) > 0.05:
                    m = min(max(1, naht_bilder), n - 1)
                    q_ziel = qs[0]
                    for k in range(n - m, n):
                        u = (k - (n - m)) / max(1, m - 1)
                        w = u * u * (3.0 - 2.0 * u)
                        qs[k] = _slerp(qs[k], q_ziel, w)
                    qs[-1] = qs[0]
                    changed = True
                    n_naht += 1
                period = n - 1
                if max(_ang(qs[k - 1], qs[k]) / dts[k - 1] for k in range(1, n)) > max_grad:
                    changed = True
                    n_glaett += 1
                    for _ in range(max_runden):
                        hot = set()
                        worst_step = 0.0
                        for k in range(1, n):
                            step = _ang(qs[k - 1], qs[k]) / dts[k - 1]
                            if step > worst_step:
                                worst_step = step
                            if step > max_grad:
                                hot.add(k - 1)
                                hot.add(k)
                        if worst_step <= max_grad:
                            break
                        nxt = list(qs)
                        if is_loop and period >= 3:
                            if 0 in hot or period in hot:
                                qm = _slerp(qs[period - 1], qs[1], 0.5)
                                nxt[0] = _slerp(qs[0], qm, 0.5)
                                nxt[period] = nxt[0]
                            for i in range(1, period):
                                if i in hot:
                                    qm = _slerp(qs[i - 1], qs[i + 1], 0.5)
                                    nxt[i] = _slerp(qs[i], qm, 0.5)
                        else:
                            for i in range(1, n - 1):
                                if i in hot:
                                    qm = _slerp(qs[i - 1], qs[i + 1], 0.5)
                                    nxt[i] = _slerp(qs[i], qm, 0.5)
                        qs = nxt
                vor = G['nodes'][ch['target']['node']].get('rotation', [0.0, 0.0, 0.0, 1.0])
                for k in range(n):
                    if sum(a * c for a, c in zip(qs[k], vor)) < 0.0:
                        qs[k] = tuple(-x for x in qs[k])
                    vor = qs[k]
                v1 = max(_ang(qs[k - 1], qs[k]) / dts[k - 1] for k in range(1, n))
                max_nach = max(max_nach, v1)
                vals = qs
            if changed:
                for k in range(n):
                    struct.pack_into('<%df' % ncomp, b, o0 + k * st, *vals[k])
    open(pfad, 'wb').write(bytes(b))
    print('M12 HAERTEN %s: naht=%d glaett=%d max_deg_f=%.1f->%.1f' % (
        os.path.basename(pfad), n_naht, n_glaett, max_vor, max_nach))


if __name__ == '__main__':
    art = os.environ.get('ART', ID)
    gebaut = []
    if art in (ID, 'alle'):
        namen = [os.environ['FELL']] if os.environ.get('FELL') else list(HAEUTE)
        info = {}
        for n in namen:
            info[n] = baue(n)
        json.dump(info, open(os.path.join(OUT, '%s-info.json' % ID), 'w'), indent=1, ensure_ascii=False)
        gebaut += [ID + ':' + n for n in namen]
    if art in (GROSS_ID, 'alle'):
        namen_g = [os.environ['FELL']] if os.environ.get('FELL') and art == GROSS_ID else list(HAEUTE_GROSS)
        info_g = {}
        for n in namen_g:
            info_g[n] = baue(n, skala=GROSS_FAKTOR, haut=HAEUTE_GROSS[n], out_id=GROSS_ID)
        json.dump(info_g, open(os.path.join(OUT, '%s-info.json' % GROSS_ID), 'w'), indent=1, ensure_ascii=False)
        gebaut += [GROSS_ID + ':' + n for n in namen_g]
    print('KAUFSPINNE FERTIG %.1f s, Häute %s' % (time.time() - T0, ', '.join(gebaut)))

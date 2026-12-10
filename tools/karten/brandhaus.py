"""
Ausgebranntes Haus im Kartenblatt (Borins Schmiede 30/13, Chef 09.12., 22:22 über Sokrates; Zacharias 10.12.): das Haus mit dieser Tür
wird im Bild verkohlt gezeichnet, wie mit Kohle auf dem Pergament: Fläche Ruß mit Ascheflecken, Schraffur schwarz, Umriss an
Stellen gebrochen, ein weicher Rußschatten nach Norden (Rauchspur). Der Türpfeil bleibt (die Tür ist im Spiel, nur verschlossen).
Die Blätter zeichnete früher core (MapSheetExport.kt); seit 870.9 liegen sie als Quelle unter godot/daten/karte-<id>.bild.

    python3 -I tools/karten/brandhaus.py <karte> <x> <y> [<ziel.png>]   # ohne Ziel: überschreibt godot/daten/karte-<karte>.bild
"""
import sys, os, json
import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
karte, tx, ty = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
quelle = os.path.join(ROOT, "godot", "daten", "karte-%s.bild" % karte)
ziel = sys.argv[4] if len(sys.argv) > 4 else quelle
blatt = json.load(open(os.path.join(ROOT, "godot", "daten", "kartenblatt.json")))
k = blatt["karten"][karte]
im = np.array(Image.open(quelle).convert("RGB")).astype(float)
H, W = im.shape[:2]
zelle = (W - 2 * blatt["rand"]) / k["breite"]           # Pixel je Kachel (924 - 2·12) / 36 = 25 beim Dorf
px = lambda x: blatt["rand"] + (x + 0.5) * zelle

# Haus finden: die Fläche innerhalb des dunklen Umrisses, die eine Kachel über der Tür liegt (Wege haben keinen Umriss)
hell = im.mean(axis=2)
rot = (im[..., 0] > 140) & (im[..., 1] < 90) & (im[..., 2] < 90)    # Pfeile
umriss = ndimage.binary_closing(hell < 135, iterations=1)
sx, sy = int(px(tx)), int(px(ty - 1))
fenster = np.zeros_like(umriss)                         # nur um die Tür suchen (der Blattrahmen umschließt sonst alles)
r = int(zelle * 5); fenster[max(0, sy - r): sy + r, max(0, sx - r): sx + r] = True
innen = ndimage.binary_fill_holes(umriss & fenster)
teile, _ = ndimage.label(innen)
n = teile[sy, sx]
if n == 0: raise SystemExit("kein Haus über der Tür %d/%d (Bildpunkt %d,%d)" % (tx, ty, sx, sy))
haus = ndimage.binary_dilation(teile == n, iterations=1)
ys, xs = np.where(haus)
print("HAUS %s %d/%d: %d Bildpunkte, x %d–%d, y %d–%d" % (karte, tx, ty, haus.sum(), xs.min(), xs.max(), ys.min(), ys.max()))

rng = np.random.default_rng(1330 + tx * 37 + ty)
def flecken(groesse, glatt):
    return ndimage.gaussian_filter(rng.standard_normal((H, W)), glatt) * groesse

# Fläche: Ruß (dunkles Braunschwarz), Ascheflecken heller und grauer, die alte Schraffur schwarz
russ = np.array([52, 44, 38.0]); asche = np.array([118, 112, 104.0])
a = np.clip(flecken(1, 4) * 3.2 + 0.25, 0, 1)[..., None]
farbe = russ * (1 - a) + asche * a
alt_dunkel = (hell < 140)[..., None]                    # Schraffur und Umriss
farbe = np.where(alt_dunkel, np.array([24, 20, 17.0]), farbe)
korn = flecken(9, 0.7)[..., None]
neu = np.clip(farbe + korn, 0, 255)

# Umriss an Stellen weggebrannt: am Rand ein paar Lücken ins Pergament
rand = haus & ~ndimage.binary_erosion(haus, iterations=3)
luecke = rand & (flecken(1, 3) > 0.32)
m = haus & ~luecke & ~rot
out = im.copy()
out[m] = neu[m]

# Rußschatten nach Norden und weich um das Haus (Rauch hat das Pergament geschwärzt)
hof = ndimage.gaussian_filter(np.roll(haus, -int(zelle * 0.5), axis=0).astype(float) * 1.0 + haus * 0.6, zelle * 0.55)
hof = np.clip(hof * (0.75 + 0.25 * np.clip(flecken(1, 6) * 3 + 0.5, 0, 1)), 0, 1)[..., None] * 0.55
weg = (~m)[..., None] & ~rot[..., None]
out = np.where(weg, out * (1 - hof) + np.array([40, 33, 27.0]) * hof, out)

Image.fromarray(np.clip(out, 0, 255).astype(np.uint8)).save(ziel, format="PNG", optimize=True)
print("GESCHRIEBEN", ziel)

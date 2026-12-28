"""
Laute der Dorftiere (401, Chef 28.10., 22:0x: „die Geräusche für alle Tiere, die jetzt hier rumstehen, auch mindestens 3“):
Ziege meckert und rupft Gras, Kaninchen knabbert (das Klopfen ist raus, Chef 29.10., 10:52: „nicht tauglich“). Die Hühner haben
ihre Laute seit 83c (huehner.py). Der Dorfhund (Auftrag 23, 24.12.) nutzt Bellen, leiseres Hecheln (180 Hz-Hochpass), Winseln und
Knurren aus den geprüften CC0-Aufnahmen (ohne Schnüffeln). Alle CC0 (QUELLEN.md, 401).

    python3 tools/klang/dorftiere.py <ordner mit den Aufnahmen> <ziel>     # WAV-Proben zum Anhören
    python3 tools/klang/dorftiere.py <ordner mit den Aufnahmen> --spiel    # nach godot/daten/klang/sfx (goat_*, rabbit_*, dog_*)
    python3 tools/klang/dorftiere.py <ordner mit den Aufnahmen> --schnurren   # nur cat_purr_1.ogg nach godot/daten/klang/sfx
    python3 tools/klang/dorftiere.py --hund                                # erzeugt dog_*.ogg in godot/daten/klang/sfx per ffmpeg

Aufnahmen (tools/klang/holen.sh): BigSoundBank (Joseph Sardin, CC0) 0279/0280 „Bleating goat #1/#2“, 1380/1381 „Goat #1/#2“,
0990 „Horse eating grass #2“, 0185 „Rat nibbling“; Hund (Auftrag 23): ghoul_angriff_2, idle_ghoul_2, wolf_tod_1, idle_wolf_2.
"""
import sys, os, subprocess

SFX_DIR = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "godot", "daten", "klang", "sfx"))
HUND_QUELLEN = {
    "dog_bark": ("ghoul_angriff_2.ogg", 1.26, 0.0),
    "dog_pant": ("idle_ghoul_2.ogg", 1.26, 180.0),
    "dog_whine": ("wolf_tod_1.ogg", 1.19, 0.0),
    "dog_growl": ("idle_wolf_2.ogg", 1.20, 0.0),
}


def baue_hund_ogg(sfx=SFX_DIR):
    for name, (src, tempo, hp_hz) in HUND_QUELLEN.items():
        q = os.path.join(sfx, src)
        if not os.path.isfile(q):
            raise FileNotFoundError(q)
        flt = [f"asetrate=44100*{tempo}", "aresample=44100"]
        if hp_hz > 0.0:
            flt.append(f"highpass=f={hp_hz:g}:poles=2")
        subprocess.run(
            ["ffmpeg", "-v", "error", "-y", "-i", q, "-af", ",".join(flt),
             "-ac", "1", "-ar", "44100", "-c:a", "libvorbis", "-q:a", "4",
             "-map_metadata", "-1", os.path.join(sfx, f"{name}_1.ogg")],
            check=True,
        )


if len(sys.argv) == 2 and sys.argv[1] == "--hund":
    baue_hund_ogg()
    print("Hundelaute nach", SFX_DIR)
    sys.exit(0)

import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from klang import *

D, OUT = sys.argv[1], sys.argv[2]
if not OUT.startswith("--"): os.makedirs(OUT, exist_ok=True)
L = lambda n: load(os.path.join(D, f"bsb_{n}.mp3"))

# Schnurren der Gasthaus-Katze (Chef 28.12., 15:18: „schnurren nicht erkennbar“): BigSoundBank 1010, zehn Atemzüge (5 ein, 5 aus) von
# Pause zu Pause. Das Handy gibt unter etwa 400 Hz nichts wieder: das Rasseln von 400 bis 2200 Hz aus derselben Aufnahme kommt nach
# vorn, der Brummanteil (70 bis 350 Hz) bleibt darunter; zwischen den Pulsen (25 je s) und in den Atempausen leiser: rau statt Rauschen
def schnurren(a=36.95, b=45.0, xfade=0.12, brumm=0.45, rau=0.6):
    from scipy.ndimage import uniform_filter1d
    x = load(os.path.join(D, "bsb_1010.flac"))[:int((b + 1) * SR)]
    band = lambda u, o: lowpass(highpass(x, u, 2), o, 2)
    lo, hi = band(70, 350), band(400, 2200)
    e = np.sqrt(np.maximum(uniform_filter1d(hi * hi, int(0.006 * SR)), 0))
    hi = hi * np.clip(e / np.percentile(e, 75), 0.02, 1.6) ** rau
    y = hi / np.std(hi) + brumm * lo / np.std(lo)
    i, n, k = int(a * SR), int((b - a) * SR), int(xfade * SR)
    t = np.linspace(0, np.pi / 2, k); s = y[i:i + n].copy()
    s[:k] = s[:k] * np.sin(t) + y[i + n:i + n + k] * np.cos(t)     # nahtlose Schleife
    return norm(s, -2.0, -18.0)

def baue_schnurren():     # ohne write(): dessen Ausblendung am Ende risse eine Lücke in die Schleife
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "4",
                    "-map_metadata", "-1", os.path.join(SFX_DIR, "cat_purr_1.ogg")], input=schnurren().astype(np.float32).tobytes(), check=True)

if OUT == "--schnurren":
    baue_schnurren()
    print("Schnurren nach", SFX_DIR); sys.exit(0)

def win(x, a, b, fi=0.02, fo=0.10): return cut(x, a, b, fi, fo)
# draußen im Dorf wie die Hühner: etwas Abstand, wenig Hall, nichts Hartes oben
def yard(x, hz=7000, wet=0.12, seed=1): return reverb(lowpass(highpass(x, 180, 2), hz, 2), wet, 0.6, seed=seed)

S = {}
# Meckern: vier Ziegen, je ein Ruf
S["goat_bleat"] = [yard(win(L("0279"), 0.16, 1.00)), yard(win(L("0280"), 0.18, 0.90), seed=2),
                   yard(win(L("1380"), 0.00, 1.22), seed=3), yard(win(L("1381"), 0.00, 1.45), seed=4)]
# Grasrupfen und Kauen: ein Pferd, ein wenig höher und dunkler (kleineres Maul, weiter weg)
graze = L("0990")
def rupf(a, b, seed): return yard(lowpass(pitch(win(graze, a, b, 0.03, 0.15), 3), 5000, 2), 6000, 0.10, seed)
S["goat_graze"] = [rupf(1.62, 2.90, 1), rupf(3.20, 4.20, 2), rupf(5.18, 6.35, 3)]
# Knabbern: eine Ratte am Korn, dunkler und leiser (Gras statt Korn)
nib = L("0185")
def knabber(a, b, seed): return yard(lowpass(win(nib, a, b, 0.02, 0.10), 3500, 2), 5000, 0.08, seed)
S["rabbit_munch"] = [knabber(9.45, 11.95, 1), knabber(24.75, 26.70, 2), knabber(29.45, 30.15, 3)]
# Gasthaus-Katze (Auftrag 28, Chef 24.12.2026): Schnurren-Schleife (oben), 3 Miauen, leises Aufwachen (alle CC0 1.0)
def miau_clean(x, a=0.0, b=None, fi=0.015, fo=0.05, hp=120, lp=None, rms=-18.0, peak=-3.0):
    y = trim(highpass(cut(x, a, b, fi, fo), hp, 2), -50)
    if lp: y = lowpass(y, lp, 2)
    return norm(y, peak, rms)
S["cat_purr"] = [schnurren()]
S["cat_meow"] = [miau_clean(L("1476"), rms=-17.9, peak=-3.0),
                 miau_clean(load(os.path.join(D, "cat_mewfood.wav")), 0.45, 0.92, rms=-17.2, peak=-3.0),
                 miau_clean(L("1478"), rms=-19.0, peak=-4.0)]
S["cat_wake"] = [miau_clean(load(os.path.join(D, "cat_mewpurr.wav")), fi=0.025, fo=0.08, hp=90, lp=4500, rms=-25.5, peak=-12.6)]
LEISE = {"goat_graze": -30, "rabbit_munch": -32}
def finish(name, x): return x if name.startswith("cat_") else norm(trim(x, -55), -1.0, LEISE.get(name, -22))

if OUT == "--spiel":
    sfx = SFX_DIR
    for name, takes in S.items():
        for i, x in enumerate(takes):
            tmp = os.path.join(sfx, "_tmp.wav"); write(tmp, finish(name, x))
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", tmp, "-ac", "1", "-ar", "44100", "-c:a", "libvorbis", "-q:a", "4",
                            "-map_metadata", "-1", os.path.join(sfx, f"{name}_{i + 1}.ogg")], check=True)
            os.remove(tmp)
    baue_schnurren()
    baue_hund_ogg(sfx)
    print("Tierlaute nach", os.path.normpath(sfx)); sys.exit(0)
for name, takes in S.items():
    for i, x in enumerate(takes): write(os.path.join(OUT, f"{name}_{i + 1}.wav"), finish(name, x))
print("Proben:", OUT)

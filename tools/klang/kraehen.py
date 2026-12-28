"""
Krähenrufe (Chef 28.12., Entscheidung C): kurzes, raues Krächzen beim Auffliegen (crow_caw_1–3) und ein ferner Ruf, dumpf
und mit etwas Raum (crow_far_1–3). Alle CC0 (QUELLEN.md, „Krähenrufe“). Der Flügelschlag dazu ist bird_flap (umwelt.py).

    python3 tools/klang/kraehen.py <ordner mit den Aufnahmen> <ziel>     # WAV-Proben zum Anhören
    python3 tools/klang/kraehen.py <ordner mit den Aufnahmen> --spiel    # OGG nach godot/daten/klang/sfx

Aufnahmen: BigSoundBank, Rabenkrähe 3461, 3462, 3463 (nah), 3464, 3465 (fern), „Le tiroir du fond“; 0956 „Crows #2“, zwei
Krähen antworten einander (fern), Joseph Sardin.
"""
import sys, os, subprocess, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from klang import *
D, OUT = sys.argv[1], sys.argv[2]
if OUT != "--spiel": os.makedirs(OUT, exist_ok=True)
L = lambda n: load(os.path.join(D, f"bsb_{n}.flac"))
def win(x, a, b, fi=0.015, fo=0.10): return cut(x, a, b, fi, fo)

def leise_pausen(x, unter_db=-24):
    """Rauschen zwischen den Rufen: was [unter_db] unter dem lautesten Ruf liegt, wird weich noch leiser."""
    w = int(0.03 * SR)
    e = np.sqrt(np.convolve(x * x, np.ones(w) / w, "same"))
    g = np.clip(e / (e.max() * 10 ** (unter_db / 20)), 0.1, 1.0)
    return x * np.convolve(g, np.ones(w) / w, "same")

def gleich_laut(*rufe):
    """Rufe einer Folge auf dieselbe Lautheit bringen (3465: der zweite ist 6 dB lauter), der letzte etwas leiser."""
    r = [x / np.sqrt(np.mean(x ** 2)) for x in rufe]; r[-1] = r[-1] * 0.8
    return np.concatenate(r)

S = {}
# nah: ein bis zwei Rufe, einen Halbton tiefer und oben gedämpft (rau statt schrill), fast ohne Raum, draußen
def nah(x, seed): return reverb(lowpass(highpass(pitch(x, -1), 350, 2), 5000, 2), 0.08, 0.5, seed=seed)
k2, k3 = L("3462"), L("3463")
S["crow_caw"] = [nah(win(L("3461"), 0.02, 0.51, fo=0.09), 1), nah(win(k2, 0.65, 1.86, fo=0.12), 2), nah(win(k3, 1.36, 2.62), 3)]
# fern: zwei bis drei Rufe hinter den Bäumen, oben dumpf, mehr Raum
def fern(x, seed): return reverb(lowpass(highpass(pitch(leise_pausen(x), -1), 400, 2), 1800, 2), 0.35, 1.8, 2000, seed, 0.04)
k5 = L("3465")
S["crow_far"] = [fern(win(L("3464"), 3.05, 5.10, fo=0.2), 1),
                 fern(gleich_laut(win(k5, 2.13, 3.45, 0.04, 0.2), win(k5, 3.49, 4.24, fo=0.12)), 2),
                 fern(win(L("0956"), 0.06, 1.95, 0.03, 0.12), 3)]

RMS = {"crow_caw": -21, "crow_far": -24}
def finish(x, name): return cut(norm(trim(x, -60), -3.0, RMS[name]), 0, None, 0.003, 0.03)

def schreibe(datei, x, *wie):
    """Gleitkommawerte ohne Zwischendatei an ffmpeg."""
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-", *wie, "-map_metadata", "-1", datei],
                   input=x.astype(np.float32).tobytes(), check=True)

spiel = OUT == "--spiel"
if spiel: OUT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "godot", "daten", "klang", "sfx"))
for name, takes in S.items():
    for i, x in enumerate(takes):
        if spiel: schreibe(os.path.join(OUT, f"{name}_{i + 1}.ogg"), finish(x, name), "-c:a", "libvorbis", "-q:a", "4")
        else: schreibe(os.path.join(OUT, f"{name}_{i + 1}.wav"), finish(x, name))
print("Krähenrufe nach", OUT)

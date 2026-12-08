"""
Laute der Leute am Markt (4.3, Chef 07.12., 21:0x: „Ja, mach das so mit dem Sound“): Bram am Stand rueckt Kisten und Aepfel,
Pims Eisenreifen rollt ueber das Pflaster und faellt um, Liska und Gwenna reden leise (ohne verstaendliche Worte, nur nah).
Je Laut drei Varianten. Alle CC0 (QUELLEN.md, 4.3 Leute am Markt; Lizenz auf der Quellseite geprueft 07.12.2026).

    python3 tools/klang/markt_leute.py <ordner mit den Aufnahmen> <ziel>     # WAV-Proben zum Anhoeren
    python3 tools/klang/markt_leute.py <ordner mit den Aufnahmen> --spiel    # nach godot/daten/klang/sfx

Aufnahmen (tools/klang/holen.sh, Freesound-Vorschau): 276882 „Bumping apples Pouring Apples“ (ScratchnSniff), 481890 „Moving Wood
Objects in Room“ (craigsmith), 452151 „metallic lid of pan rolling“ (kooust), 775018 „Metal lid - Roll and fall“ (Vrymaa),
617521 „2 young Women talking (Swiss German)“ (neilraouf).
"""
import sys, os, subprocess, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from klang import load, cut, trim, pitch, lowpass, highpass, reverb, norm, write
D, OUT = sys.argv[1], sys.argv[2]
if OUT != "--spiel": os.makedirs(OUT, exist_ok=True)
L = lambda n: load(os.path.join(D, f"fs_{n}.mp3"))

def win(x, a, b, fi=0.02, fo=0.10): return cut(x, a, b, fi, fo)
# draussen auf dem Platz wie die Dorftiere: etwas Abstand, wenig Hall, nichts Hartes oben
def yard(x, hz=7000, wet=0.12, seed=1): return reverb(lowpass(highpass(x, 120, 2), hz, 2), wet, 0.6, seed=seed)

S = {}
# Bram: Aepfel kullern in der Kiste, Kiste wird auf dem Brett gerueckt
apfel, holz = L("276882"), L("481890")
S["markt_aepfel"] = [yard(win(apfel, 14.18, 15.05)), yard(win(apfel, 16.20, 17.00), seed=2), yard(win(apfel, 17.76, 18.75), seed=3)]
S["markt_kiste"] = [yard(win(holz, 4.55, 5.50), 6000), yard(win(holz, 8.03, 8.75), 6000, seed=2), yard(win(holz, 14.42, 15.95), 6000, seed=3)]
# Pim: der Eisenreifen rollt (ein Topfdeckel, tiefer gestimmt: groesser), und er kippt zum Schluss scheppernd um
roll, fall = L("452151"), L("775018")
def rollen(a, b, seed): return yard(pitch(win(roll, a, b, 0.15, 0.30), -5), 5000, 0.10, seed)
S["reifen_rollen"] = [rollen(1.0, 4.0, 1), rollen(22.5, 25.5, 2), rollen(44.0, 47.0, 3)]
def kippen(a, b, seed): return yard(pitch(win(fall, a, b, 0.05, 0.25), -3), 6000, 0.12, seed)
S["reifen_fall"] = [kippen(0.2, 2.5, 1), kippen(11.2, 13.9, 2), kippen(16.9, 18.8, 3)]
# Liska und Gwenna: zwei Frauen im Gespraech, dumpf (keine Worte zu verstehen), wie ein paar Schritte entfernt
rede = L("617521")
def gespraech(a, b, seed): return reverb(lowpass(highpass(win(rede, a, b, 0.3, 0.6), 200, 2), 1100, 4), 0.15, 0.6, seed=seed)
S["frauen_gespraech"] = [gespraech(0.0, 7.9, 1), gespraech(11.6, 17.0, 2), gespraech(36.0, 44.0, 3)]
LEISE = {"markt_aepfel": -26, "markt_kiste": -26, "reifen_rollen": -24, "reifen_fall": -22, "frauen_gespraech": -30}
def finish(name, x): return norm(trim(x, -55), -1.0, LEISE.get(name, -24))

if OUT == "--spiel":
    sfx = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "godot", "daten", "klang", "sfx")
    for name, takes in S.items():
        for i, x in enumerate(takes):
            tmp = os.path.join(sfx, "_tmp.wav"); write(tmp, finish(name, x))
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", tmp, "-ac", "1", "-ar", "44100", "-c:a", "libvorbis", "-q:a", "4",
                            "-map_metadata", "-1", os.path.join(sfx, f"{name}_{i + 1}.ogg")], check=True)
            os.remove(tmp)
    print("Marktlaute nach", os.path.normpath(sfx)); sys.exit(0)
for name, takes in S.items():
    for i, x in enumerate(takes): write(os.path.join(OUT, f"{name}_{i + 1}.wav"), finish(name, x))
print("Proben:", OUT)

"""
Netz der Riesenspinne: ein weicher Schwung beim Abwurf (netz_wurf_1–3) und der Klang, wenn es haftet (netz_treffer_1–3).
Nur aus Aufnahmen, die schon im Spiel sind (godot/daten/klang/sfx, alle CC0, QUELLEN.md). Schwung: Mantelstoff (wipe_3), weich an-
und abschwellend. Treffer: weicher Aufschlag (loot_2 Leder), Fasern (step_tallgrass), danach zieht sich derselbe Stoff zu.
Danach raum.py netz_ für die Fassungen je Ort.

    python3 tools/klang/netz.py
"""
import os, sys, subprocess
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from klang import *
SFX = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "godot", "daten", "klang", "sfx")
L = lambda n: load(os.path.join(SFX, n + ".ogg"))


def ab_anschlag(x):
    a, b = segments(x, -18)[0]
    return cut(x, a, None, 0.002, 0.05)


def fassung(gras, tiefer, a, b):
    schlag = norm(highpass(pitch(ab_anschlag(L("loot_2")), tiefer), 160), -9)
    fasern = norm(pitch(ab_anschlag(L("step_tallgrass_%d" % gras)), -3), -5)
    zug = norm(highpass(pitch(cut(L("wipe_3"), a, b, 0.05, 0.22), -5), 300), -7)
    return trim(mix((schlag, 0, 1.0), (fasern, 0.0, 0.9), (zug, 0.06, 0.8)))


def wurf(a, b, tiefer):
    x = lowpass(highpass(pitch(cut(L("wipe_3"), a, b), tiefer), 300), 3500, 2)
    n = np.arange(len(x)) / len(x)
    h = np.sqrt(np.convolve(x * x, np.ones(1323) / 1323, "same")) + 1e-3   # eigene Stöße des Stoffs glätten
    return x / h * np.sin(np.pi * n ** 0.7) ** 2


def lege_ab(name, x, rms):
    ziel = os.path.join(SFX, name + ".ogg"); tmp = ziel + ".tmp.wav"
    write(tmp, norm(x, -1.5, rms))
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", tmp, "-ac", "1", "-ar", "44100", "-c:a", "libvorbis", "-q:a", "4",
                    "-map_metadata", "-1", ziel], check=True)
    os.remove(tmp)


if __name__ == "__main__":
    for i, args in enumerate([(2.38, 2.65, -3), (1.08, 1.35, -4), (1.58, 1.92, -2)]):
        lege_ab("netz_wurf_%d" % (i + 1), wurf(*args), -21)
    for i, args in enumerate([(1, -4, 2.38, 2.65), (2, -5, 1.08, 1.35), (3, -3, 1.58, 1.92)]):
        lege_ab("netz_treffer_%d" % (i + 1), fassung(*args), -19)

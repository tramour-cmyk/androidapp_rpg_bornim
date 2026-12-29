"""
Netztreffer der Riesenspinne: der Klang, wenn das Netz am Ziel haftet (netz_treffer_1–3). Nur aus Aufnahmen, die schon im Spiel
sind (godot/daten/klang/sfx, alle CC0, QUELLEN.md): weicher Aufschlag (loot_2 Leder), Fasern (step_tallgrass), danach zieht sich
der Stoff zu (wipe_3 Mantelstoff). Danach raum.py netz_treffer für die Fassungen je Ort.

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


if __name__ == "__main__":
    for i, args in enumerate([(1, -4, 2.38, 2.65), (2, -5, 1.08, 1.35), (3, -3, 1.58, 1.92)]):
        ziel = os.path.join(SFX, "netz_treffer_%d.ogg" % (i + 1))
        tmp = ziel + ".tmp.wav"
        write(tmp, norm(fassung(*args), -1.5, -19))
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", tmp, "-ac", "1", "-ar", "44100", "-c:a", "libvorbis", "-q:a", "4",
                        "-map_metadata", "-1", ziel], check=True)
        os.remove(tmp)

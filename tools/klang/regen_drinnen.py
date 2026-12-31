"""
Regen, wie man ihn im Haus hört (K1-006, Chef 31.12., 18:06, nach Hörprobe): die drei Schleifen rain_1–3 unter 1500 Hz, alle so laut
wie die gehörte Fassung (rain_2), nahtlos wie die Vorlage. Schreibt rain_indoor_1–3 nach godot/daten/klang/sfx.

    python3 tools/klang/regen_drinnen.py
"""
import sys, os, subprocess, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from klang import *
S = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "godot", "daten", "klang", "sfx")
HZ = 1500

def dumpf(x):
    """Zweiter Umlauf der Schleife: der Filter ist eingeschwungen, das Ende läuft in den Anfang."""
    return lowpass(np.tile(x, 2), HZ, 2)[len(x):]

rms = lambda x: np.sqrt(np.mean(x ** 2))
takes = [dumpf(load(os.path.join(S, f"rain_{i}.ogg"))) for i in (1, 2, 3)]
soll = rms(takes[1])
for i, y in enumerate(takes, 1):
    y = y * soll / rms(y)
    assert np.max(np.abs(y)) < 1.0
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "3",
                    "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact", os.path.join(S, f"rain_indoor_{i}.ogg")],
                   input=y.astype(np.float32).tobytes(), check=True)
    print(f"rain_indoor_{i}: {len(y) / SR:.1f} s, Mittel {20 * np.log10(rms(y)):.1f} dB, Spitze {np.max(np.abs(y)):.2f}, Naht {abs(y[-1] - y[0]):.4f}")

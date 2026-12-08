"""
4.7 Schritte je Untergrund, zweite Runde (Chef 08.12., 09:32 über Sokrates: bauen wie vorgeschlagen; step_stone trocken nach
DESIGN-STIL „Klang“, der Höhlenraum kommt vom Raumklang): Waldboden, hohes Gras, Geröll/Knochen in der Höhle, Teppich, Stein trocken.
Je drei Fassungen aus verschiedenen Schritten der Aufnahme, ohne Hall (Schritte bleiben trocken).
Alle CC0, BigSoundBank (Joseph Sardin), Quellen in QUELLEN.md „Runde 8“.

    python3 tools/klang/schritte_orte.py <ordner mit bsb_0137/1301/1843/0839/0373/0606.mp3> <ziel>    # WAV-Proben und Gänge
    python3 tools/klang/schritte_orte.py <ordner …> --spiel                                         # nach godot/daten/klang/sfx

Aufnahmen lädt tools/klang/holen.sh (BigSoundBank UPLOAD/mp3/<Nr>.mp3).
"""
import sys, os, subprocess, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from klang import *
D, OUT = sys.argv[1], sys.argv[2]
if OUT != "--spiel": os.makedirs(OUT, exist_ok=True)
A = {n: load(os.path.join(D, f"bsb_{n}.mp3")) for n in ("0137", "1301", "1843", "0839", "0373", "0606")}
C = lambda n, t, d: trim(cut(A[n], t - 0.03, t + d))

S = {}
# Waldboden (Wald, Tiefer Wald: Gras, Blumen, Weg): Füße im trockenen Laub, die dritte Fassung mit leisem Ästchen darunter
laub = [C("0137", t, 0.32) for t in (5.56, 10.68, 18.23)]
ast = lowpass(C("1301", 4.2, 0.1), 5000, 2) * 0.25
laub[2] = mix((laub[2], 0.0, 1.0), (ast, 0.02, 1.0))
S["step_forest"] = [highpass(x, 80, 2) for x in laub]
# Hohes Gras: Halme streifen am Bein, länger als ein Tritt, Höhen etwas gedämpft
S["step_tallgrass"] = [lowpass(highpass(C("1843", t, 0.38), 120, 2), 7000, 2) for t in (3.83, 4.46, 5.60)]
# Geröll und Knochen (Höhle): Kiesel unter der Sohle, tiefer, dunkler, trocken
S["step_rubble"] = [lowpass(pitch(C("0839", t, 0.3), -2), 4000, 2) for t in (3.07, 8.37, 9.70)]
# Teppich (Schenke, Ältester): weiche Sohle auf altem Holz, durch den Teppich gedämpft
S["step_rug"] = [lowpass(C("0373", t, 0.22), 1800, 2) for t in (0.12, 3.70, 8.07)]
# Stein in der Höhle, trocken (war Kenney footstep_concrete mit eingebautem Höhlenhall): Ledersohle auf Stein, tiefer und dunkler
# als das Pflaster im Dorf (dieselbe Aufnahme, andere Schritte)
S["step_stone"] = [lowpass(highpass(pitch(C("0606", t, 0.16), -3), 60, 2), 3500, 2) for t in (11.19, 15.46, 15.08)]


def finish(x, rms=-24): return norm(trim(highpass(x, 40), -55), -1.0, rms)


if OUT == "--spiel":
    sfx = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "godot", "daten", "klang", "sfx")
    for name, takes in S.items():
        for i, x in enumerate(takes):
            tmp = os.path.join(sfx, "_tmp.wav"); write(tmp, finish(x))
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", tmp, "-ac", "1", "-ar", "44100", "-c:a", "libvorbis", "-q:a", "4",
                            "-map_metadata", "-1", os.path.join(sfx, f"{name}_{i + 1}.ogg")], check=True)
            os.remove(tmp)
    print("Schritte nach", os.path.normpath(sfx)); sys.exit(0)
for name, takes in S.items():
    for i, x in enumerate(takes): write(os.path.join(OUT, f"{name}_{i + 1}.wav"), finish(x))
    # ein Gang: acht Schritte im Gehtempo (0,48 s), nie zweimal dieselbe Fassung hintereinander
    rnd = np.random.default_rng(3); n = int(4.6 * SR); out = np.zeros(n); last = -1; t = 0.2
    for k in range(8):
        j = rnd.integers(len(takes))
        while j == last: j = rnd.integers(len(takes))
        x = finish(takes[j]) * (0.8 + 0.2 * rnd.random()); i = int(t * SR); out[i:i + len(x)] += x[: n - i]; last = j
        t += 0.48 + (rnd.random() - 0.5) * 0.04
    write(os.path.join(OUT, f"gang_{name}.wav"), norm(out, -3.0))
print("Proben:", OUT)

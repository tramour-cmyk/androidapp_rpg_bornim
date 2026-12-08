"""
4.3 Blutzahnhöhle ausbauen (Chef 08.12., 19:4x: Schritte im Wasser und auf Knochen „Gerne“): Schritte in den Pfützen der Höhle
(karten.json cave „pfuetzen“) und auf Knochen (Kachel BONES, bisher step_rubble). Je drei Fassungen aus verschiedenen Stellen der
Aufnahmen, ohne Hall (den gibt der Raumklang der Höhle, 4.7). Alle CC0, BigSoundBank (Joseph Sardin), Quellen in QUELLEN.md „4.3 Schritte in der Höhle“. Raumfassung: tools/klang/raum.py step_puddle step_bones (nur cave behalten).

    python3 tools/klang/schritte_hoehle.py <ordner mit bsb_0495/0596/0839.mp3> <ziel>    # WAV-Proben und Gänge
    python3 tools/klang/schritte_hoehle.py <ordner …> --spiel                           # nach godot/daten/klang/sfx

Aufnahmen: https://bigsoundbank.com/UPLOAD/mp3/<Nr>.mp3
"""
import sys, os, subprocess, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from klang import *
D, OUT = sys.argv[1], sys.argv[2]
if OUT != "--spiel": os.makedirs(OUT, exist_ok=True)
A = {n: load(os.path.join(D, f"bsb_{n}.mp3")) for n in ("0495", "0596", "0839")}
C = lambda n, t, d: trim(cut(A[n], t - 0.03, t + d))
def finish(x, rms=-24): return norm(trim(highpass(x, 40), -55), -1.0, rms)
S = {}
# Pfütze: Fuß tritt in flaches Wasser auf Stein (0495 „Steps in the Mud“, sehr flüssig), Schlamm unten weg, das Platschen bleibt
S["step_puddle"] = [lowpass(highpass(C("0495", t, 0.36), 180, 2), 9000, 2) for t in (0.12, 1.26, 2.52)]
# Knochen: Kiesel unter der Sohle wie step_rubble, dazu je ein anderes Knacken (0596 „Bones cracking #1“) leise darunter
kies = [lowpass(pitch(C("0839", t, 0.3), -2), 4000, 2) for t in (3.07, 8.37, 9.70)]
S["step_bones"] = [mix((k, 0.0, 1.0), (highpass(C("0596", t, 0.2), 300, 2) * 0.55, 0.03, 1.0)) for k, t in zip(kies, (3.88, 5.52, 8.92))]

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
    rnd = np.random.default_rng(3); n = int(4.6 * SR); out = np.zeros(n); last = -1; t = 0.2
    for k in range(8):
        j = rnd.integers(len(takes))
        while j == last: j = rnd.integers(len(takes))
        x = finish(takes[j]) * (0.8 + 0.2 * rnd.random()); i = int(t * SR); out[i:i + len(x)] += x[: n - i]; last = j
        t += 0.48 + (rnd.random() - 0.5) * 0.04
    write(os.path.join(OUT, f"gang_{name}.wav"), norm(out, -3.0))
print("Proben:", OUT)

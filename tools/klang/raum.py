"""
Raumklang (119) für die Schritte (4.7, Chef 08.12., 10:5x: „warum Schritte keinen Raumklang haben sollen, weil gerade Schritte
erzeugen doch auch ein Echo“; „1 ja, bauen“): dieselbe Rechnung wie die übrigen Raumfassungen in godot/daten/klang/raum
(Room.kt der alten Fassung, kotlin-alt/core/.../audio/Room.kt: frühe Echos, acht gedämpfte Kammfilter, vier Allpässe).
Liest godot/daten/klang/sfx/step_*.ogg, schreibt raum/<cave|hall|tavern|room>/step_*.ogg; klang.gd wählt sie je Ort (effekt).

    python3 tools/klang/raum.py [präfix …]      # ohne Präfix: step_
"""
import os, sys, subprocess, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from klang import load, SR

KLANG = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "godot", "daten", "klang")
# Room.acoustics: Vorverzögerung ms, Echos (ms, Pegel), Nachhallzeit rt60 s, Dämpfung 0..1, Hallanteil, Dumpfheit
RAUM = {
    "cave": (28.0, [(43.0, 0.32), (71.0, 0.24), (109.0, 0.18), (151.0, 0.12)], 2.2, 0.55, 0.42, 0.0),
    "hall": (18.0, [(23.0, 0.2), (37.0, 0.15)], 1.5, 0.3, 0.3, 0.0),
    "tavern": (4.0, [(7.0, 0.18), (13.0, 0.12)], 0.38, 0.75, 0.2, 0.25),
    "room": (3.0, [(5.0, 0.15), (9.0, 0.1)], 0.3, 0.7, 0.16, 0.15),
}
COMBS = [1116, 1188, 1277, 1356, 1422, 1491, 1557, 1617]
ALLPASSES = [556, 441, 341, 225]
LIMIT = 0.99
MAX_TAIL = 2.0


def tiefpass1(x, a):
    from scipy.signal import lfilter
    return lfilter([1 - a], [1, -a], x)


def kamm(send, d, g, damp):
    # buf[k] = send[i] + lp*g mit lp = y*(1-damp) + lp*damp, y = buf[k] (d Takte alt); in Blöcken der Länge d
    from scipy.signal import lfilter
    n = len(send); late = np.zeros(n); buf = np.zeros(d); zi = np.zeros(1)
    for a in range(0, n, d):
        b = min(n, a + d); m = b - a
        y = buf[:m].copy()
        late[a:b] = y
        lp, zi = lfilter([1 - damp], [1, -damp], y, zi=zi)
        buf[:m] = send[a:b] + lp * g
    return late


def allpass(x, d):
    n = len(x); out = np.zeros(n); buf = np.zeros(d)
    for a in range(0, n, d):
        b = min(n, a + d); m = b - a
        bb = buf[:m].copy()
        out[a:b] = -x[a:b] + bb
        buf[:m] = x[a:b] + bb * 0.5
    return out


def raum(x, art, rate=SR):
    pre_ms, echos, rt60, damp, wet, muffle = RAUM[art]
    tail = int(min(rt60 * 0.8, MAX_TAIL) * rate)
    n = len(x) + tail
    dry = np.zeros(n); dry[:len(x)] = x
    if muffle > 0: dry = tiefpass1(dry, muffle)
    s = rate / 44100.0
    pre = round(pre_ms * rate / 1000)
    send = np.zeros(n); send[pre:] = dry[:n - pre]
    send = tiefpass1(send, 0.2 + 0.5 * damp)
    out = np.zeros(n)
    for ms, g in echos:
        d = round(ms * rate / 1000); out[d:] += g * send[:n - d]
    late = np.zeros(n)
    for ln in COMBS:
        d = max(1, round(ln * s)); g = 10.0 ** (-3.0 * d / rate / rt60)
        late += kamm(send, d, g, damp)
    for ln in ALLPASSES:
        late = allpass(late, max(1, round(ln * s)))
    out = dry + wet * out + wet / len(COMBS) * 1.6 * late
    fade = min(tail, int(0.25 * rate))
    if fade: out[n - fade:] *= np.arange(fade - 1, -1, -1) / fade
    p = np.max(np.abs(out))
    if p > LIMIT: out *= LIMIT / p
    return out


def schreibe(f, x):
    import soundfile as sf
    tmp = f + ".tmp.wav"; sf.write(tmp, np.clip(x, -1, 1), SR, subtype="PCM_16")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", tmp, "-ac", "1", "-ar", "44100", "-c:a", "libvorbis", "-q:a", "4",
                    "-map_metadata", "-1", f], check=True)
    os.remove(tmp)


if __name__ == "__main__":
    praefixe = sys.argv[1:] or ["step_"]
    sfx = os.path.join(KLANG, "sfx")
    namen = sorted(f for f in os.listdir(sfx) if f.endswith(".ogg") and any(f.startswith(p) for p in praefixe))
    for art in RAUM:
        for f in namen:
            schreibe(os.path.join(KLANG, "raum", art, f), raum(load(os.path.join(sfx, f)), art))
    print("Raumfassungen:", len(namen), "je", ", ".join(RAUM))

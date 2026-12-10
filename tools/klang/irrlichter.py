"""
Klang der Irrlichter (4.3 Nachtstücke, offener Punkt „Klang zu Irrlichtern“, Zacharias 10.12.): drei Fassungen zur Wahl des Chefs,
je eine nahtlose Schleife (12 s), die am Irrlicht steht. Aus CC0-Aufnahmen, die schon im Spiel stecken (QUELLEN.md:
Creepy incoherent chanting, 3 dark magic spells, Energy Drain, Magic Spell SFX, Wind), nichts gekauft.
  a  unheimlich: Gesang ohne Worte, tief gestimmt, gedämpft und weit hallend, darunter dunkler Magiehauch
  b  lockend:    glasige Magietöne, selten und unregelmäßig, mit langem Nachklang, ein leises Ziehen nach oben
  c  kalt:       hoher, pfeifender Wind und Energiesog, eisig hell, ohne Wärme

    tools/klang/holen.sh <ordner>                              # Aufnahmen laden (einmal)
    python3 tools/klang/irrlichter.py <ordner> <ziel>          # <ziel>/irrlicht_{a,b,c}.ogg (Schleifen)
    python3 tools/klang/irrlichter.py <ordner> <ziel> --proben # dazu Hörproben unter dem Nachtklang des Tiefen Walds, mit Messung
"""
import sys, os, glob, subprocess, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); from klang import *
D, ZIEL = sys.argv[1], sys.argv[2]
HERE = os.path.dirname(os.path.abspath(__file__))
SFX = os.path.join(HERE, "..", "..", "godot", "daten", "klang", "sfx")
L = 12.0                       # Länge der Schleife in s
N = int(L * SR)

def f(*muster):
    for m in muster:
        g = glob.glob(os.path.join(D, "**", m), recursive=True)
        if g: return g[0]
    raise SystemExit("fehlt: %s (tools/klang/holen.sh)" % (muster,))

def schleife(x, xf=1.5):
    """Nahtlos: das Ende über den Anfang blenden (gleiche Leistung)."""
    k = int(xf * SR); x = np.concatenate([x, np.zeros(max(0, N + k - len(x)))])
    y = x[:N].copy(); t = np.linspace(0, np.pi / 2, k)
    y[:k] = x[:k] * np.sin(t) + x[N:N + k] * np.cos(t)
    return y

def welle(n, takt, tief, ph=0.0):
    """Langsames An- und Abschwellen, ganzzahlig in der Schleife (keine Naht)."""
    t = np.arange(n) / SR
    return 1 - tief * (0.5 + 0.5 * np.cos(2 * np.pi * t / takt + ph))

def band(x, lo, hi):
    return lowpass(highpass(x, lo, 2), hi, 4)

def strecken(x, k):
    """k-fach langsamer ohne Tonhöhe zu halten: dunkler, zäher (wie Band)."""
    return pitch(x, -12 * np.log2(k))

def a_unheimlich():
    c1 = load(f("ethereal_chant_Subclip 03_03.wav", "chant3.wav"))
    c2 = load(f("ethereal_chant_Subclip 11_11.wav", "chant11.wav"))
    g = mix((pitch(c1[:int(7 * SR)], -3), 0, 0.8), (pitch(c2[:int(7 * SR)], -5), 5.0, 0.6))
    g = reverb(band(g, 260, 2400), wet=0.7, decay=3.5, damp=2200, seed=5, predelay=0.04)
    d = strecken(load(f("fout-01.flac")), 2.0)
    d = reverb(band(d, 260, 1500), wet=0.6, decay=3.0, damp=1600, seed=6)   # Handylautsprecher: unter 250 Hz hört man nichts
    x = mix((g, 0, 1.0), (d, 2.0, 0.35), (d[::-1].copy(), 7.0, 0.25))
    x = schleife(x) * welle(N, L / 2, 0.45)
    return norm(x, -6.0, -26)

def b_lockend():
    # glasig, hell, mit langem Nachklang; Abstände unregelmäßig, Töne leicht steigend (lockt weiter)
    t = [("magical_4.ogg", 0.0, -2, 0.9), ("magical_7_0.ogg", 3.1, 0, 0.6), ("magical_2.ogg", 5.4, 3, 0.45),
         ("magical_4.ogg", 8.3, 1, 0.7), ("magical_5.ogg", 10.2, 5, 0.35)]
    lagen = []
    for n, s, h, gain in t:
        y = band(pitch(load(f(n)), h), 400, 7000)
        lagen.append((reverb(y, wet=0.75, decay=4.0, damp=5000, seed=int(s * 10)), s, gain))
    x = mix(*lagen)
    hauch = band(load(f("ethereal_chant_Subclip 07_07.wav", "chant7.wav"))[:int(10 * SR)], 1800, 6000)
    x = mix((x, 0, 1.0), (reverb(pitch(hauch, 5), wet=0.8, decay=3.0, damp=6000, seed=9), 1.0, 0.18))
    x = schleife(x, 2.5) * welle(N, L / 3, 0.25, 1.0)
    return norm(x, -6.0, -27)

def c_kalt():
    w = load(f("wind background noise 2.wav"))[int(20 * SR): int(36 * SR)]
    w = w / (np.sqrt(np.mean(w ** 2)) + 1e-9)
    # Wind durch einen Spalt: enge Resonanzen, die langsam wandern (Gewichte je Frequenz, ganzzahlig in der Schleife)
    t = np.arange(len(w)) / SR; pfeif = np.zeros(len(w))
    for i, hz in enumerate([1250, 1480, 1760, 2090, 2490, 2960]):
        b, a = signal.iirpeak(hz, 40, fs=SR)
        g = 0.25 + 0.75 * (0.5 + 0.5 * np.cos(2 * np.pi * (t / L * (1 + i % 2) + i / 6.0))) ** 2
        pfeif += signal.lfilter(b, a, w) * g
    pfeif = mix((reverb(pfeif, wet=0.5, decay=2.5, damp=8000, seed=3), 0, 3.0), (band(w, 5000, 11000), 0, 0.25))
    sog = load(f("qubodup-PowerDrain.flac", "qubodup-PowerDrain.ogg"))
    sog = reverb(band(pitch(sog, 7), 900, 9000), wet=0.65, decay=3.2, damp=7000, seed=4)
    glas = reverb(band(pitch(load(f("magical_6_0.ogg")), 12), 3000, 12000), wet=0.85, decay=4.5, damp=9000, seed=8)
    x = mix((pfeif, 0, 1.0), (sog, 1.5, 0.1), (glas, 6.8, 0.25), (sog[::-1].copy(), 7.5, 0.08))
    x = schleife(x) * welle(N, L / 2, 0.5, 2.0)
    return norm(x, -6.0, -27)

FASSUNGEN = {"a": a_unheimlich, "b": b_lockend, "c": c_kalt}

def pegel(x):
    return 20 * np.log10(np.max(np.abs(x)) + 1e-12), 20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-12)

def ogg(wav, ziel):
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", wav, "-c:a", "libvorbis", "-q:a", "5", ziel], check=True)

os.makedirs(ZIEL, exist_ok=True)
fertig = {}
for k, fn in FASSUNGEN.items():
    x = fn(); fertig[k] = x
    w = os.path.join(ZIEL, "irrlicht_%s.wav" % k); write(w, x); ogg(w, w[:-4] + ".ogg"); os.remove(w)
    naht = 20 * np.log10(abs(x[-1] - x[0]) + 1e-12)
    print("IRRLICHT %s Spitze %.1f dB, Mittel %.1f dB, Naht %.1f dB" % ((k,) + pegel(x) + (naht,)))

if "--proben" in sys.argv:
    # Nachtklang Tiefer Wald, wie im Spiel: Wind, Grillen, einmal fern die Eule; das Irrlicht kommt nach 2 s näher
    T = 16.0; M = int(T * SR)
    def sfx(n): return load(os.path.join(SFX, n))
    def lang(x): return np.tile(x, int(np.ceil(M / len(x))) + 1)[:M]
    bett = mix((lang(sfx("wind_2.ogg")), 0, 0.35), (lang(load(f("cricketsounds090613.wav"))), 0, 0.15), (sfx("owl_2.ogg"), 9.5, 0.25))[:M]
    bett = norm(bett, -6.0, -32)
    for k, x in fertig.items():
        y = np.tile(x, 2)[:M].copy()
        r = np.clip((np.arange(M) / SR - 1.5) / 3.0, 0, 1); y *= r * r * (3 - 2 * r)
        p = norm(mix((bett, 0, 1.0), (y, 0, 1.0))[:M], -3.0)
        w = os.path.join(ZIEL, "probe_irrlicht_%s.wav" % k); write(w, p)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", w, "-c:a", "libmp3lame", "-q:a", "2", w[:-4] + ".mp3"], check=True); os.remove(w)
        print("PROBE %s Spitze %.1f dB, Mittel %.1f dB" % ((k,) + pegel(p)))

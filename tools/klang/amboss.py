"""
Ambossschläge fürs Flicken an Borins Amboss (K1-075; Chef 31.12.2026: „Vor allem brauchen wir auch ein Ambossgeräusch und am besten
3 verschiedene.“). Drei Aufnahmen von drei verschiedenen Ambossen, alle CC0 (QUELLEN.md „Ambossschläge“), Laden mit tools/klang/holen.sh.

    python3 tools/klang/amboss.py <ordner mit den Aufnahmen> <ziel>    # Hörprobe als WAV (dazu der Vorschlag anvil_daneben)
    python3 tools/klang/amboss.py <ordner> --spiel                     # nach godot/daten/klang/sfx und raum/tavern (nur dort steht ein Amboss)

- anvil_1: Schmied am Eisen: voller Schlag mit kurzem Singen.
- anvil_2: trockener, harter Schlag, fast ohne Nachklang.
- anvil_3: der Amboss klingt nach, tief gestimmt und früh gedämpft.
Der Anschlag liegt am Anfang der Datei (VORLAUF_S): gespielt wird im Bild des Treffers (spiel.gd flicke_am_amboss).
Pegel: gleiche Lautheit (lautheit) für alle drei, gemessen an der Raumfassung, ausgerichtet an den Nahklängen der Schenke (LAUT).
"""
import os, subprocess, sys
import numpy as np
from scipy import signal
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from klang import SR, highpass, lowpass, pitch, shelf_low
from raum import KLANG, raum

VORLAUF_S = 0.001
LAUT = -19.0   # LUFS, lautestes Fenster von 400 ms in der Schenke; dort gemessen: block -19 bis -21, hit_smash -18, Truhe -19 bis -20
SPITZE = 0.89  # -1 dB


def kanal(f):
    """Nur der linke Kanal: beide zusammen löschen sich bei 321889 teilweise aus."""
    r = subprocess.run(["ffmpeg", "-v", "error", "-i", f, "-af", "pan=mono|c0=c0", "-ar", str(SR), "-f", "f32le", "-"], capture_output=True, check=True)
    return np.frombuffer(r.stdout, np.float32).astype(np.float64)


def schlag(f, bei, semis, dauer, klingt_s, tief_db, hell_hz):
    """Ein Schlag um [bei] s: ab dem Anschlag [dauer] s, [semis] gestimmt; [klingt_s]: zusätzliches Abklingen um 60 dB in dieser Zeit."""
    x = pitch(highpass(kanal(f)[int((bei - 0.05) * SR): int((bei + dauer + 0.1) * SR)], 60), semis)
    x = lowpass(shelf_low(x, tief_db, 350), hell_hz, 2)
    a = np.abs(x)
    an = int(np.argmax(a > 0.25 * a.max())) - int(VORLAUF_S * SR)
    x = x[an: an + int(dauer * SR)].copy()
    n = int(VORLAUF_S * SR)
    x[:n] *= np.linspace(0, 1, n)
    x *= 10 ** (-3.0 * np.arange(len(x)) / SR / klingt_s)
    aus = int(0.08 * SR)
    x[-aus:] *= np.linspace(1, 0, aus) ** 2
    return x


def lautheit(x):
    """Lautestes 400-ms-Fenster nach ITU-R BS.1770 (K-Filter bei 48 kHz)."""
    y = signal.resample_poly(np.concatenate([np.zeros(int(0.4 * SR)), x, np.zeros(int(0.4 * SR))]), 160, 147)
    y = signal.lfilter([1.53512485958697, -2.69169618940638, 1.19839281085285], [1, -1.69065929318241, 0.73248077421585], y)
    y = signal.lfilter([1, -2, 1], [1, -1.99004745483398, 0.99007225036621], y)
    e = np.concatenate([[0], np.cumsum(y * y)])
    w = int(0.4 * 48000)
    return -0.691 + 10 * np.log10((e[w:] - e[:-w]).max() / w)


def pegeln(x, ziel=LAUT):
    """Auf [ziel] in der Schenke; Spitzen darüber weich begrenzt."""
    for _ in range(8):
        x = x * 10 ** ((ziel - lautheit(raum(x, "tavern"))) / 20)
        p = np.abs(x).max()
        if p > SPITZE:
            x = np.tanh(x / SPITZE) * SPITZE
    return x


def alle(d):
    f = lambda n: os.path.join(d, n)
    return {
        "anvil_1": schlag(f("bsb_3590.flac"), 8.573, -4, 0.75, 1.0, 9, 6500),
        "anvil_2": schlag(f("fs_434339.mp3"), 13.781, -3, 0.45, 1.5, 6, 6000),
        "anvil_3": schlag(f("fs_321889.mp3"), 5.234, -6, 0.9, 0.9, 12, 5000),
        # Vorschlag für den Fehlschlag, nicht im Spiel: der Hammer gleitet stumpf ab
        "anvil_daneben": schlag(f("fs_434339.mp3"), 7.588, -7, 0.35, 0.6, 9, 1800),
    }


def schreibe(f, x):
    """Ogg wie die übrigen Effekte (Mono, 44,1 kHz, Güte 4), Hörprobe als WAV; ohne das Paket soundfile."""
    art = ["-c:a", "libvorbis", "-q:a", "4"] if f.endswith(".ogg") else []
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-", *art, "-map_metadata", "-1", f],
                   input=np.clip(x, -1, 1).astype(np.float32).tobytes(), check=True)


if __name__ == "__main__":
    ziel = sys.argv[2]
    for name, x in alle(sys.argv[1]).items():
        x = pegeln(x, LAUT if name != "anvil_daneben" else LAUT - 4)
        if ziel == "--spiel":
            if name == "anvil_daneben":
                continue
            schreibe(os.path.join(KLANG, "sfx", name + ".ogg"), x)
            schreibe(os.path.join(KLANG, "raum", "tavern", name + ".ogg"), raum(x, "tavern"))
        else:
            os.makedirs(ziel, exist_ok=True)
            schreibe(os.path.join(ziel, name + ".wav"), x)
        print(f"{name}: {len(x) / SR:.2f} s, {lautheit(raum(x, 'tavern')):.1f} LUFS in der Schenke, Spitze {np.abs(x).max():.2f}")

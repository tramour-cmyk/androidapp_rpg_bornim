# Vergleichstest „mit Speicher gegen frisch“ über alle 17 Kämpfe (analog zu Tübingens kaempfe.txt).
# Lässt godot/tests/schichten_cache_vergleich.gd je Kampf in einem eigenen Godot-Lauf mit eigenem
# APPDATA laufen und bricht bei Abweichungen > 1 mm oder > 2 cm mit Exitcode 1 ab.
#
# Aufruf: python tools/sim444/schichten_cache_vergleich.py <Projektordner godot> [--godot <Pfad>] [--neben 4] [--nur GRAK]
import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

sys.stdout.reconfigure(encoding="utf-8", errors="replace")

KAEMPFE = [
    ("FIGHTER", "FIGHTER", "GOBLINS", 1),
    ("FIGHTER", "FIGHTER", "GOBLINS", 2),
    ("FIGHTER", "FIGHTER", "GOBLINS", 3),
    ("FIGHTER", "FIGHTER", "GOBLINS", 4),
    ("FIGHTER", "FIGHTER", "GRAK", 1),
    ("FIGHTER", "FIGHTER", "GRAK", 2),
    ("FIGHTER", "FIGHTER", "KOBOLDS", 1),
    ("FIGHTER", "FIGHTER", "KOBOLDS", 2),
    ("FIGHTER", "FIGHTER", "KOBOLDS", 3),
    ("FIGHTER", "FIGHTER", "KOBOLDS", 4),
    ("FIGHTER", "FIGHTER", "WOLVES", 1),
    ("FIGHTER", "", "GRAK", 1),
    ("FIGHTER", "", "GRAK", 2),
    ("FIGHTER", "", "GRAK", 3),
    ("FIGHTER", "", "GRAK", 4),
    ("ROGUE", "", "GRAK", 2),
    ("ROGUE", "", "GRAK", 3),
]


def lauf(arg):
    projekt, godot, (klasse, soeldner, gegner, saat) = arg
    name = "%s_%s_%s_%d" % (klasse, soeldner or "ohne", gegner, saat)
    d = tempfile.mkdtemp(prefix="cachecmp-")
    umg = dict(
        os.environ,
        APPDATA=d,
        LOCALAPPDATA=d,
        XDG_DATA_HOME=d,
        KLASSE=klasse,
        SOELDNER=soeldner,
        GEGNER=gegner,
        SAAT=str(saat),
        BILDER="40000",
    )
    try:
        r = subprocess.run(
            [godot, "--headless", "--path", projekt, "--fixed-fps", "60", "-s", "res://tests/schichten_cache_vergleich.gd"],
            env=umg,
            capture_output=True,
            timeout=900,
        )
        rc, text = r.returncode, (r.stdout + r.stderr).decode("utf-8", "replace")
    except subprocess.TimeoutExpired as x:
        rc, text = "Zeit", (x.stdout or b"").decode("utf-8", "replace")
    shutil.rmtree(d, ignore_errors=True)
    daten = {}
    diffs = []
    for z in text.splitlines():
        if z.startswith("CACHE_VERGLEICH|"):
            for p in z.split("|")[1:]:
                if "=" in p:
                    k, v = p.split("=", 1)
                    daten[k] = v
        elif z.startswith("CACHE_DIFF|"):
            diffs.append(z)
    return name, rc, daten, diffs, text


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("projekt")
    ap.add_argument("--godot", default=os.environ.get("GODOT", "godot"))
    ap.add_argument("--neben", type=int, default=4)
    ap.add_argument("--nur", default="")
    a = ap.parse_args()

    wahl = [k for k in KAEMPFE if not a.nur or k[2] == a.nur]
    tot_treffer = 0
    tot_neu = 0
    tot_1mm = 0
    tot_2cm = 0
    max_m = 0.0
    fehler = 0

    with ThreadPoolExecutor(a.neben) as ex:
        for name, rc, daten, diffs, text in ex.map(lauf, [(a.projekt, a.godot, k) for k in wahl]):
            hat_fehler = rc != 0 or not daten
            if hat_fehler:
                fehler += 1
                print("FEHLER", name, "rc=", rc, daten, flush=True)
                for df in diffs[:5]:
                    print(" ", df, flush=True)
                if not daten:
                    print("\n".join(text.splitlines()[-10:]), flush=True)
                    continue
            tr = int(daten.get("treffer", 0))
            nu = int(daten.get("neu", 0))
            k1 = int(daten.get("ueber_1mm", 0))
            g2 = int(daten.get("ueber_2cm", 0))
            mx = float(daten.get("max_m", 0.0))
            tot_treffer += tr
            tot_neu += nu
            tot_1mm += k1
            tot_2cm += g2
            max_m = max(max_m, mx)
            if not hat_fehler and (k1 > 0 or g2 > 0 or tr == 0):
                fehler += 1
            if not hat_fehler:
                print("%-28s treffer=%6d neu=%6d >1mm=%d >2cm=%d max=%.7f m (%s, %s Bilder)" % (
                    name, tr, nu, k1, g2, mx, daten.get("ausgang", "?"), daten.get("bilder", "?")), flush=True)
                for df in diffs[:5]:
                    print(" ", df, flush=True)

    print("SUMME (%d Kämpfe): treffer=%d neu=%d >1mm=%d >2cm=%d max=%.7f m fehler=%d" % (
        len(wahl), tot_treffer, tot_neu, tot_1mm, tot_2cm, max_m, fehler))
    sys.exit(1 if fehler else 0)


if __name__ == "__main__":
    main()

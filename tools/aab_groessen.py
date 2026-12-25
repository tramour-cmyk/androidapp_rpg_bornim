#!/usr/bin/env python3
"""Paketgröße (Bello 25.12.): Größen in einem AAB oder APK, nur Zahlen, keine Inhalte.
Aufruf: aab_groessen.py <datei> [tiefe]. Je Modul (oberster Ordner), die zehn größten Ordner in der Tiefe
(Vorgabe 3, im AAB also <modul>/assets/<ordner>) und je Dateiendung: Zahl, ungepackt, gepackt in Byte."""
import collections
import os
import sys
import zipfile


def tafel(titel, summe, grenze):
    print(titel)
    for k, (n, u, c) in sorted(summe.items(), key=lambda e: -e[1][2])[:grenze]:
        print(f"  {k:<44} {n:>6} Dateien {u:>12} {c:>12} Byte")


def main():
    sys.stdout.reconfigure(encoding="utf-8")
    datei, tiefe = sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 3
    modul, ordner, endung = (collections.defaultdict(lambda: [0, 0, 0]) for _ in range(3))
    with zipfile.ZipFile(datei) as z:
        for i in z.infolist():
            if i.is_dir():
                continue
            t = i.filename.split("/")
            for s, k in ((modul, t[0] if len(t) > 1 else "(oben)"), (ordner, "/".join(t[:-1][:tiefe]) or "(oben)"),
                         (endung, os.path.splitext(t[-1])[1] or "(ohne)")):
                s[k][0] += 1
                s[k][1] += i.file_size
                s[k][2] += i.compress_size
    print(f"GROESSEN {datei}: {os.path.getsize(datei)} Byte, {sum(v[0] for v in modul.values())} Dateien")
    tafel("Module (Zahl, ungepackt, gepackt):", modul, 20)
    tafel(f"Die zehn größten Ordner, Tiefe {tiefe}:", ordner, 10)
    tafel("Nach Dateiendung:", endung, 12)


if __name__ == "__main__":
    main()

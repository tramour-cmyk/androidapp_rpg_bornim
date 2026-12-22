"""Mess-App A56: Tabellen aus den Messdateien (messung_<name>.csv, eine Zeile je Sekunde).
Aufruf: python -I auswerten.py <ordner mit den csv>  ->  Markdown auf der Ausgabe"""
import csv, os, sys

NAMEN = ["A_stufe1", "A_stufe2", "A_stufe3", "B_6_512", "B_13_512", "B_6_1024", "B_13_1024", "B_6_stufe2", "B_13_stufe2", "B_13_512_relief", "B_13_stufe4v2_relief", "B_13_hybrid_relief"]
TITEL = {"A_stufe1": "Waffen Stufe 1", "A_stufe2": "Waffen Stufe 2", "A_stufe3": "Waffen Stufe 3", "B_6_512": "Dorf 6 NPCs, 512²",
         "B_13_512": "Dorf 13 NPCs, 512²", "B_6_1024": "Dorf 6 NPCs, 1024²", "B_13_1024": "Dorf 13 NPCs, 1024²",
         "B_6_stufe2": "Dorf 6 NPCs, neu gebaut", "B_13_stufe2": "Dorf 13 NPCs, neu gebaut",
         "B_13_512_relief": "Dorf 13 NPCs, 512², Relief", "B_13_stufe4v2_relief": "Dorf 13 NPCs, Stufe 4 v2, Relief",
         "B_13_hybrid_relief": "Dorf 13 NPCs, npc_hybrid, Relief"}
RAND = 10   # Sekunden für „Anfang“ und „Ende“


def de(x, n=1):
    return (f"{x:,.{n}f}").replace(",", "X").replace(".", ",").replace("X", ".")


def lies(p):
    with open(p, encoding="utf-8") as f:
        kopf = f.readline().strip().lstrip("# ")
        z = [{k: float(v) for k, v in r.items()} for r in csv.DictReader(f, delimiter=";")]
    return kopf, z


def mittel(z, k):
    return sum(r[k] for r in z) / len(z)


def main(ordner):
    a = ["| Einstellung | Sek. | FPS Mittel | schlechteste Sekunde (FPS) | ms je Bild Mittel | schlechtestes Bild (ms) | Grafikzeit CPU / GPU (ms) | FPS Anfang → Ende | GPU ms Anfang → Ende |",
         "|---|---:|---:|---:|---:|---:|---:|---:|---:|"]
    b = ["| Einstellung | Zeichenaufrufe (Bild + Schatten) | Dreiecke (Bild + Schatten) | Netze | Grafikspeicher MB | davon Bilder MB | Arbeitsspeicher Godot MB | Laden s |",
         "|---|---:|---:|---:|---:|---:|---:|---:|"]
    for n in NAMEN:
        p = os.path.join(ordner, f"messung_{n}.csv")
        if not os.path.exists(p) or os.path.getsize(p) == 0:
            a.append(f"| {TITEL[n]} | nicht gemessen | | | | | | | |")
            continue
        kopf, z = lies(p)
        if not z:
            a.append(f"| {TITEL[n]} | keine Zeile | | | | | | | |")
            continue
        teile = dict(t.strip().split(" ", 1) for t in kopf.split(";")[1:3])
        an, en, l = z[:RAND], z[-RAND:], z[-1]
        a.append(f"| {TITEL[n]} | {len(z)} | {de(mittel(z, 'fps'))} | {de(min(r['fps'] for r in z))} | {de(mittel(z, 'ms_mittel'))} | "
                 f"{de(max(r['ms_schlechtestes'] for r in z))} | {de(mittel(z, 'grafik_cpu_ms'))} / {de(mittel(z, 'grafik_gpu_ms'))} | "
                 f"{de(mittel(an, 'fps'))} → {de(mittel(en, 'fps'))} | {de(mittel(an, 'grafik_gpu_ms'))} → {de(mittel(en, 'grafik_gpu_ms'))} |")
        b.append(f"| {TITEL[n]} | {de(l['zeichenaufrufe'], 0)} ({de(l['zeichenaufrufe_bild'], 0)} + {de(l['zeichenaufrufe_schatten'], 0)}) | "
                 f"{de(l['dreiecke'], 0)} ({de(l['dreiecke_bild'], 0)} + {de(l['dreiecke_schatten'], 0)}) | {teile.get('Netze', '?')} | "
                 f"{de(z[0]['grafikspeicher_mb'], 0)} → {de(l['grafikspeicher_mb'], 0)} | {de(l['bilder_mb'], 0)} | {de(z[0]['speicher_mb'], 0)} → {de(l['speicher_mb'], 0)} | "
                 f"{de(float(teile.get('Laden', '0 ms').split()[0]) / 1000.0)} |")
    print("\n".join(a))
    print()
    print("\n".join(b))


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main(sys.argv[1])

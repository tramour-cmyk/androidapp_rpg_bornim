#!/usr/bin/env python3
"""2086 (d): Tabelle Schritte alt/neu je Figur und Ort aus der Ausgabe von beleglauf.sh (Zeilen LEUTE2086, LEUTE2086ROH).
Aufruf: python3 tools/messung_2086/tabelle.py <Log>  (auch ein Job-Log des Bauservers; Zeitstempel vorn werden übergangen)"""
import json, re, sys

SP = ["Lesen", "glTF lesen", "glTF-Bau", "Kopie", "Kleiden", "Gesicht", "Haltung", "Bewegungen", "Sonst"]


def spalte(k):
    if k in SP[:6]: return k
    if k == "Lesen, glTF-Bau (Tier/alt)": return "glTF-Bau"
    if k in ("Haltung", "Haltung, Stoffe"): return "Haltung"
    if k.startswith("Bew."): return "Bewegungen"
    return "Sonst"


def lies(zeilen):
    seite, ort, d = None, None, {"alt": {}, "neu": {}}
    for z in zeilen:
        z = re.sub(r"^\S*Z\s", "", z.rstrip("\n"))   # Zeitstempel des Bauservers
        m = re.match(r"== (alt|neu) ", z)
        if m: seite = m.group(1); continue
        if not seite: continue
        m = re.match(r"LEUTE2086 == (\S+): Laden (\d+) ms, Leute, Tiere (\d+) ms = ([\d.]+) %", z)
        if m:
            ort = m.group(1)
            d[seite].setdefault(ort, {"laden": m.group(2), "lt": m.group(3), "anteil": m.group(4), "fig": []})
            continue
        m = re.match(r"LEUTE2086ROH (\S+) (\{.*\})", z)
        if m and ort:
            t = {s: 0.0 for s in SP}
            for k, v in json.loads(m.group(2)).items(): t[spalte(k)] += v
            d[seite][ort]["fig"].append((m.group(1), t))
        m = re.match(r"leute_laden_2086 (alt|neu) Exit (\d+)", z)
        if m: d[m.group(1)]["exit"] = m.group(2)
    return d


def main():
    d = lies(open(sys.argv[1], encoding="utf-8", errors="replace"))
    a, n = d["alt"], d["neu"]
    print("| Ort | Figur | alt ganz | neu ganz | alt " + "/".join(SP) + " | neu (ebenso) |")
    print("|---|---|---|---|---|---|")
    zahl = 0
    for ort in n:
        if ort == "exit": continue
        fa = dict(a.get(ort, {}).get("fig", []))
        for name, t in n[ort]["fig"]:
            ta = fa.get(name)
            zahl += 1
            ga = "%.0f" % sum(ta.values()) if ta else "–"
            print("| %s | %s | %s | %.0f | %s | %s |" % (ort, name, ga, sum(t.values()),
                  "/".join("%.0f" % ta[s] for s in SP) if ta else "–", "/".join("%.0f" % t[s] for s in SP)))
    print()
    print("| Ort | alt Laden / Leute, Tiere / Anteil | neu Laden / Leute, Tiere / Anteil |")
    print("|---|---|---|")
    for ort in n:
        if ort == "exit": continue
        x = a.get(ort, {})
        print("| %s | %s / %s / %s %% | %s / %s / %s %% |" % (ort, x.get("laden", "–"), x.get("lt", "–"), x.get("anteil", "–"),
              n[ort]["laden"], n[ort]["lt"], n[ort]["anteil"]))
    print()
    print("%d Figuren-Zeilen; leute_laden_2086 alt Exit %s, neu Exit %s" % (zahl, a.get("exit", "?"), n.get("exit", "?")))


if __name__ == "__main__":
    main()

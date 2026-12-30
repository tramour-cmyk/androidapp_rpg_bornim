#!/usr/bin/env python3
"""K1-032: Setzt die vom Chef angenommene Lederkappe (Daumen 454514413, 30.12.)
sauber in den Kleiderschrank (godot/daten/schrank_<G>_LEATHER_CAP.bin + held-klassen.json + kauf.txt) ein.

Laeuft nach allen Bloecken des Kauf-Caches (godot.yml „Lederkappe (K1-032 Schrank)“):
  - Kein Neubau von held_klassen.py (der Klassen-Cache bleibt warm).
  - 0 Kaufmodelle im Repo: die 2 GLBs (lederkappe_k1_032/LEATHER_CAP_{M,W}.glb) sind 100 % Eigenbau.
  - Nutzt schrank_<G>_RANGER_HOOD.bin nur als Skelett-/Skin-Basis; RANGER_HOOD selbst bleibt unveraendert.
  - Entfernt 'leather_cap' aus eigen der WALD-Trachten (hood bleibt in eigen), damit Jaegerkind
    beim Anlegen von leather_cap wirklich Teil_LEATHER_CAP sieht und bei hood seine eigene Kapuze behaelt.

Aufruf:
  python3 tools/blender348/v3/lederkappe_k1_032.py <godot/daten-ordner> <held-klassen.json> [--ohne-kauf-txt]
"""
import json
import os
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import kettenhemd as kh  # noqa: E402

ASSET_DIR = os.path.join(HIER, "lederkappe_k1_032")
KENN = "LEATHER_CAP"
SRC_NODE = "Teil_LEATHER_CAP"
BASIS_NODE = "Teil_RANGER_HOOD"
MARKE = "lederkappe_k1_032"
FASSUNG = 1
WALD_RAUS_EIGEN = ("leather_cap",)


def _merge_extensions(dst, src):
    exts = list(dict.fromkeys(list(dst.j.get("extensionsUsed", [])) + list(src.j.get("extensionsUsed", []))))
    if exts:
        dst.j["extensionsUsed"] = exts


def baue_kappe_teil(basis_hood_glb, teil_glb, out_glb):
    """Ersetzt Teil_RANGER_HOOD auf einer Kopie des unveraenderten Skeletts/Skins durch Teil_LEATHER_CAP."""
    z = kh.Glb(basis_hood_glb)
    t = kh.Glb(teil_glb)
    kt = kh.karte_gelenke(t, z)
    _merge_extensions(z, t)

    k0 = z.knoten(BASIS_NODE)
    assert k0 >= 0, "%s ohne %s" % (basis_hood_glb, BASIS_NODE)
    qi = t.knoten(SRC_NODE)
    assert qi >= 0, "%s ohne %s" % (teil_glb, SRC_NODE)

    new_mesh_idx = kh.netz_hinueber(t, t.j["nodes"][qi]["mesh"], z, kt)
    nn = "Teil_%s" % KENN
    z.j["nodes"][k0]["mesh"] = new_mesh_idx
    z.j["nodes"][k0]["name"] = nn
    z.j["meshes"][new_mesh_idx]["name"] = nn
    z.j["nodes"][k0].setdefault("extras", {})[MARKE] = FASSUNG

    z.schreibe(out_glb + ".neu")
    os.replace(out_glb + ".neu", out_glb)
    g = kh.Glb(out_glb)
    return {
        "platz": "HEAD",
        "netze": [nn],
        "leib": [],
        "mb": round(os.path.getsize(out_glb) / 1e6, 2),
        "tris": kh.dreiecke(g, nn),
    }


def anwenden(daten_dir, info_path, kauf_txt_aktualisieren=True):
    info = json.load(open(info_path, encoding="utf-8"))
    info.setdefault("schrank", {})
    neue_kauf = []

    for g in ("M", "W"):
        hood_bin = os.path.join(daten_dir, "schrank_%s_RANGER_HOOD.bin" % g)
        teil_glb = os.path.join(ASSET_DIR, "%s_%s.glb" % (KENN, g))
        assert os.path.isfile(hood_bin), "Fehlt: %s" % hood_bin
        assert os.path.isfile(teil_glb), "Fehlt: %s" % teil_glb

        out_bin = os.path.join(daten_dir, "schrank_%s_%s.bin" % (g, KENN))
        meta = baue_kappe_teil(hood_bin, teil_glb, out_bin)
        sch_g = info["schrank"].setdefault(g, {})
        sch_g[KENN] = {k: meta[k] for k in ("platz", "netze", "leib", "mb")}
        neue_kauf.append("daten/schrank_%s_%s.bin" % (g, KENN))
        print(
            "LEDERKAPPE K1-032 %s %s: %d Dreiecke, %.2f MB -> %s"
            % (g, KENN, meta["tris"], meta["mb"], os.path.basename(out_bin))
        )

    # Waldtracht (alle Voelker M+W): leather_cap aus eigen entfernen, damit Jaegerkind beim Anlegen
    # von leather_cap das neue Schrankteil LEATHER_CAP sieht (hood bleibt in eigen!).
    bereinigt = 0
    for tr_name, tr in info.get("trachten", {}).items():
        if tr_name in ("WALD_M", "WALD_W") or tr_name.endswith(("_WALD_M", "_WALD_W")):
            eigen = list(tr.get("eigen", []))
            neu = [x for x in eigen if x not in WALD_RAUS_EIGEN]
            if neu != eigen:
                tr["eigen"] = neu
                bereinigt += 1
    print("LEDERKAPPE K1-032 eigen bereinigt: %d WALD-Trachten (leather_cap entfernt, hood bleibt)" % bereinigt)

    with open(info_path, "w", encoding="utf-8") as f:
        json.dump(info, f, indent=1, ensure_ascii=False)

    if kauf_txt_aktualisieren:
        kauf_path = os.path.join(daten_dir, "kauf.txt")
        vorhanden = []
        if os.path.isfile(kauf_path):
            vorhanden = [z.strip() for z in open(kauf_path, encoding="utf-8").read().splitlines() if z.strip()]
        eintraege = list(dict.fromkeys(vorhanden + neue_kauf))
        with open(kauf_path, "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(eintraege) + "\n")
        print(
            "LEDERKAPPE K1-032 kauf.txt: %d neue Eintraege (gesamt %d)"
            % (len(eintraege) - len(vorhanden), len(eintraege))
        )


def main(argv):
    args = list(argv)
    kauf_an = True
    if "--ohne-kauf-txt" in args:
        kauf_an = False
        args.remove("--ohne-kauf-txt")
    if len(args) != 2:
        sys.exit("Aufruf: lederkappe_k1_032.py <godot/daten-ordner> <held-klassen.json> [--ohne-kauf-txt]")
    anwenden(args[0], args[1], kauf_txt_aktualisieren=kauf_an)


if __name__ == "__main__":
    main(sys.argv[1:])

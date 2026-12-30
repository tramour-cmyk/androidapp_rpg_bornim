#!/usr/bin/env python3
"""K1-029: Setzt die 4 vom Chef angenommenen Ruestungen (Daumen 454514407, 30.12.)
sauber in den Kleiderschrank (godot/daten/schrank_<G>_<KENN>.bin + held-klassen.json + kauf.txt) ein.

Laeuft nach allen Bloecken des Kauf-Caches (godot.yml „Ruestungen (K1-029 Schrank)“):
  - Kein Neubau von held_klassen.py (der 68-Min-Klassen-Cache bleibt warm).
  - 0 Kaufmodelle im Repo: die 6 Brust-GLBs (ruestungen_k1_029/{KETTE,KETTE_SCHWER,SCHUPPE}_{M,W}.glb)
    und T_Kettenpanzer_SCHWER.png sind 100 % Eigenbau.
  - Kettenbeinlinge (KETTENBEINLINGE) entstehen hier zur Bauzeit direkt aus dem bereits gebauten
    schrank_<G>_RANGER_LEGS_F2.bin + T_Kettenpanzer_SCHWER.png (Stiefel unveraendert matt, Hose
    zylindrisch auf grobe Kettenringe gemappt, Morph-Targets statur_schlank/statur_kraeftig bleiben erhalten!).

Aufruf:
  python3 tools/blender348/v3/ruestungen_k1_029.py <godot/daten-ordner> <held-klassen.json> [--ohne-kauf-txt]
"""
import copy
import json
import math
import os
import struct
import sys

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import kettenhemd as kh  # noqa: E402

ASSET_DIR = os.path.join(HIER, "ruestungen_k1_029")
TEX_HEAVY = os.path.join(ASSET_DIR, "T_Kettenpanzer_SCHWER.png")
HEMD_NETZE = ("Kleid_CHEST", "Kleid_CHEST_unter_CLOAK")
BRUST_TEILE = ("KETTE", "KETTE_SCHWER", "SCHUPPE")
BRUST_LEIB = ["Leib_BECKEN", "Leib_OBERARM", "Leib_RUMPF", "Leib_UNTERARM"]
BEIN_LEIB = ["Leib_BECKEN", "Leib_FUSS", "Leib_OBERSCHENKEL", "Leib_UNTERSCHENKEL"]
WACHE_RAUS_EIGEN = ("chain_mail", "scale_mail")
MARKE = "ruestung_k1_029"
FASSUNG = 1
PRIMARY_RECT = (0.00, 0.50, 0.50, 1.00)


def _clamp(v, a, b):
    return max(a, min(b, v))


def _median(vals):
    s = sorted(vals)
    n = len(s)
    if n == 0:
        return 0.0
    m = n // 2
    return s[m] if n % 2 else 0.5 * (s[m - 1] + s[m])


def _merge_extensions(dst, src):
    exts = list(dict.fromkeys(list(dst.j.get("extensionsUsed", [])) + list(src.j.get("extensionsUsed", []))))
    if exts:
        dst.j["extensionsUsed"] = exts


def _force_matte(mat):
    pbr = mat.setdefault("pbrMetallicRoughness", {})
    pbr["metallicFactor"] = 0.0
    pbr["roughnessFactor"] = 0.92
    ext = mat.setdefault("extensions", {})
    ext["KHR_materials_specular"] = {"specularFactor": 0.0}


def _set_white_color0(g, prim, vert_count):
    for k in list(prim["attributes"].keys()):
        if k.startswith("COLOR_"):
            del prim["attributes"][k]
    daten = bytes([255, 255, 255, 255]) * vert_count
    prim["attributes"]["COLOR_0"] = g.neu_zugriff(
        {
            "componentType": 5121,
            "count": vert_count,
            "type": "VEC4",
            "normalized": True,
        },
        daten,
    )


def _unpack_accessor_bytes(g, acc_idx):
    a = g.j["accessors"][acc_idx]
    breit = kh.ZAHL[a["type"]] * kh.GROESSE[a["componentType"]]
    roh = g.lies(acc_idx)
    return a, breit, roh


def _read_indices(g, acc_idx):
    a = g.j["accessors"][acc_idx]
    roh = g.lies(acc_idx)
    fmt = {5121: "B", 5123: "H", 5125: "I"}[a["componentType"]]
    return list(struct.unpack("<%d%s" % (a["count"], fmt), roh))


def _vec3_min_max(daten, count):
    xs, ys, zs = [], [], []
    for i in range(count):
        x, y, z = struct.unpack_from("<fff", daten, i * 12)
        xs.append(x)
        ys.append(y)
        zs.append(z)
    return [min(xs), min(ys), min(zs)], [max(xs), max(ys), max(zs)]


def _map_uv_primary_gltf(u_n, v_n, pad=0.008):
    """Entspricht map_uv(..., 'primary', pad=0.008) in Blender + glTF-V-Spiegelung (v_gltf = 1 - v_blender)."""
    u0, v0, u1, v1 = PRIMARY_RECT
    u0 += pad
    v0 += pad
    u1 -= pad
    v1 -= pad
    u_bl = u0 + (u1 - u0) * _clamp(u_n, 0.0, 1.0)
    v_bl = v0 + (v1 - v0) * _clamp(v_n, 0.0, 1.0)
    return u_bl, 1.0 - v_bl


def _add_png_material(g, name, png_path, image_name):
    png_bytes = open(png_path, "rb").read()
    bv_idx = g.sicht(png_bytes)
    img_idx = len(g.j.setdefault("images", []))
    g.j["images"].append({"bufferView": bv_idx, "mimeType": "image/png", "name": image_name})
    samp_idx = len(g.j.setdefault("samplers", []))
    g.j["samplers"].append({"magFilter": 9729, "minFilter": 9987, "wrapS": 10497, "wrapT": 10497})
    tex_idx = len(g.j.setdefault("textures", []))
    g.j["textures"].append({"sampler": samp_idx, "source": img_idx})
    mat = {
        "name": name,
        "doubleSided": True,
        "pbrMetallicRoughness": {
            "baseColorTexture": {"index": tex_idx},
            "metallicFactor": 0.0,
            "roughnessFactor": 0.92,
        },
        "extensions": {"KHR_materials_specular": {"specularFactor": 0.0}},
    }
    mat_idx = len(g.j.setdefault("materials", []))
    g.j["materials"].append(mat)
    return mat_idx


def _rename_mesh_nodes(z, old_names, new_prefix):
    new_names = []
    for i, old in enumerate(old_names):
        k = z.knoten(old)
        assert k >= 0, "Knoten fehlt: %s" % old
        nn = "%s_%d" % (new_prefix, i)
        z.j["nodes"][k]["name"] = nn
        if "mesh" in z.j["nodes"][k]:
            z.j["meshes"][z.j["nodes"][k]["mesh"]]["name"] = nn
        new_names.append(nn)
    return new_names


def baue_brust_teil(basis_kette_glb, teil_glb, out_glb, kenn):
    """Ersetzt die zwei Schrank-Netze auf dem unveraenderten Skelett/Skin aus schrank_<G>_KETTE.bin."""
    z = kh.Glb(basis_kette_glb)
    t = kh.Glb(teil_glb)
    kt = kh.karte_gelenke(t, z)
    _merge_extensions(z, t)

    k0 = z.knoten("Teil_KETTE_0")
    k1 = z.knoten("Teil_KETTE_1")
    assert k0 >= 0 and k1 >= 0, "%s ohne Teil_KETTE_0/1" % basis_kette_glb

    for target_node, src_name, idx in ((k0, HEMD_NETZE[0], 0), (k1, HEMD_NETZE[1], 1)):
        qi = t.knoten(src_name)
        assert qi >= 0, "%s ohne %s" % (teil_glb, src_name)
        new_mesh_idx = kh.netz_hinueber(t, t.j["nodes"][qi]["mesh"], z, kt)
        nn = "Teil_%s_%d" % (kenn, idx)
        z.j["nodes"][target_node]["mesh"] = new_mesh_idx
        z.j["nodes"][target_node]["name"] = nn
        z.j["meshes"][new_mesh_idx]["name"] = nn

    z.j["nodes"][k0].setdefault("extras", {})[MARKE] = FASSUNG
    z.schreibe(out_glb + ".neu")
    os.replace(out_glb + ".neu", out_glb)
    g = kh.Glb(out_glb)
    netze = ["Teil_%s_0" % kenn, "Teil_%s_1" % kenn]
    return {
        "platz": "CHEST",
        "netze": netze,
        "leib": list(BRUST_LEIB),
        "mb": round(os.path.getsize(out_glb) / 1e6, 2),
        "tris": sum(kh.dreiecke(g, n) for n in netze),
    }


def baue_kettenbeinlinge(rlegs_glb, tex_path, out_glb, gender):
    """Erzeugt schrank_<G>_KETTENBEINLINGE.bin direkt aus schrank_<G>_RANGER_LEGS_F2.bin + T_Kettenpanzer_SCHWER.png.
    - Stiefel (Teil_RANGER_LEGS_F2_0): Geometrie/UV/Morph-Targets unveraendert, 100 % matt, COLOR_0 weiss.
    - Hose (Teil_RANGER_LEGS_F2_1): exakte zylindrische UV-Abbildung pro Bein (Naht innen), 100 % matt,
      Morph-Targets (statur_schlank, statur_kraeftig) vollstaendig erhalten!
    """
    z = kh.Glb(rlegs_glb)
    exts = list(dict.fromkeys(list(z.j.get("extensionsUsed", [])) + ["KHR_materials_specular"]))
    z.j["extensionsUsed"] = exts

    kb = z.knoten("Teil_RANGER_LEGS_F2_0")
    kp = z.knoten("Teil_RANGER_LEGS_F2_1")
    assert kb >= 0 and kp >= 0, "%s ohne Teil_RANGER_LEGS_F2_0/1" % rlegs_glb

    # 1) Stiefel: nur Material auf 100 % matt + COLOR_0 weiss opak
    bm = z.j["meshes"][z.j["nodes"][kb]["mesh"]]
    for prim in bm["primitives"]:
        bmat = z.j["materials"][prim["material"]]
        bmat["name"] = "ranger_boots_matte_%s" % gender
        _force_matte(bmat)
        pos_cnt = z.j["accessors"][prim["attributes"]["POSITION"]]["count"]
        _set_white_color0(z, prim, pos_cnt)

    # 2) Hose: jedes Dreieck entpacken -> saubere UV-Naht pro Bein, Position/Normal/Skin/Targets exakt kopieren!
    pm = z.j["meshes"][z.j["nodes"][kp]["mesh"]]
    assert len(pm["primitives"]) == 1, "unerwartete Primitive-Zahl bei Hose"
    prim = pm["primitives"][0]
    pos_acc, _, pos_raw = _unpack_accessor_bytes(z, prim["attributes"]["POSITION"])
    n_verts = pos_acc["count"]
    pts_bl = []
    for i in range(n_verts):
        gx, gy, gz = struct.unpack_from("<fff", pos_raw, i * 12)
        pts_bl.append((gx, -gz, gy))  # glTF (Y up, +Z front) -> Blender (Z up, -Y front)

    l_pts = [p for p in pts_bl if p[0] > 0.02 and 0.50 <= p[2] <= 0.80]
    r_pts = [p for p in pts_bl if p[0] < -0.02 and 0.50 <= p[2] <= 0.80]
    xc_l = _median([p[0] for p in l_pts]) if l_pts else 0.095
    yc_l = _median([p[1] for p in l_pts]) if l_pts else 0.020
    xc_r = _median([p[0] for p in r_pts]) if r_pts else -0.095
    yc_r = _median([p[1] for p in r_pts]) if r_pts else 0.020
    z_min = min(p[2] for p in pts_bl)
    z_max = max(p[2] for p in pts_bl)
    z_span = max(z_max - z_min, 0.1)

    indices = _read_indices(z, prim["indices"])
    assert len(indices) % 3 == 0, "Index-Zahl nicht durch 3 teilbar"
    n_out = len(indices)

    uvs = bytearray()
    for t_i in range(0, n_out, 3):
        tri = indices[t_i : t_i + 3]
        cx = (pts_bl[tri[0]][0] + pts_bl[tri[1]][0] + pts_bl[tri[2]][0]) / 3.0
        sgn = 1.0 if cx >= 0.0 else -1.0
        xc = xc_l if sgn > 0 else xc_r
        yc = yc_l if sgn > 0 else yc_r
        angs = []
        vs_z = []
        for vi in tri:
            bx, by, bz = pts_bl[vi]
            a = math.atan2(by - yc, sgn * (bx - xc))
            angs.append(a / (2.0 * math.pi) + 0.5)
            vs_z.append((bz - z_min) / z_span * 1.05)
        a0 = angs[0]
        angs_u = [a + round(a0 - a) for a in angs]
        bu = math.floor(sum(angs_u) / 3.0)
        bv = math.floor(sum(vs_z) / 3.0)
        for au, vz in zip(angs_u, vs_z):
            u_g, v_g = _map_uv_primary_gltf(au - bu, vz - bv, pad=0.008)
            uvs.extend(struct.pack("<ff", u_g, v_g))

    def _remap_attr(acc_idx):
        a, breit, roh = _unpack_accessor_bytes(z, acc_idx)
        out = bytearray(n_out * breit)
        for dst_i, src_i in enumerate(indices):
            out[dst_i * breit : (dst_i + 1) * breit] = roh[src_i * breit : (src_i + 1) * breit]
        meta = {k: v for k, v in a.items() if k not in ("bufferView", "byteOffset", "sparse", "min", "max")}
        meta["count"] = n_out
        if meta["type"] == "VEC3" and meta["componentType"] == 5126 and a.get("min") is not None:
            mn, mx = _vec3_min_max(out, n_out)
            meta["min"] = mn
            meta["max"] = mx
        return z.neu_zugriff(meta, bytes(out))

    new_attrs = {}
    for attr_name in ("POSITION", "NORMAL", "JOINTS_0", "WEIGHTS_0"):
        if attr_name in prim["attributes"]:
            new_attrs[attr_name] = _remap_attr(prim["attributes"][attr_name])
    new_attrs["TEXCOORD_0"] = z.neu_zugriff({"componentType": 5126, "count": n_out, "type": "VEC2"}, bytes(uvs))

    new_targets = []
    for tgt in prim.get("targets", []):
        new_targets.append({k: _remap_attr(v) for k, v in tgt.items()})

    idx_bytes = struct.pack("<%dI" % n_out, *range(n_out))
    new_indices = z.neu_zugriff({"componentType": 5125, "count": n_out, "type": "SCALAR"}, idx_bytes)

    prim["attributes"] = new_attrs
    prim["indices"] = new_indices
    if new_targets:
        prim["targets"] = new_targets
    _set_white_color0(z, prim, n_out)
    prim["material"] = _add_png_material(z, "chain_leggings_%s" % gender, tex_path, "T_Kettenpanzer_SCHWER")

    netze = _rename_mesh_nodes(z, ("Teil_RANGER_LEGS_F2_0", "Teil_RANGER_LEGS_F2_1"), "Teil_KETTENBEINLINGE")
    z.j["nodes"][kb].setdefault("extras", {})[MARKE] = FASSUNG
    z.schreibe(out_glb + ".neu")
    os.replace(out_glb + ".neu", out_glb)
    g = kh.Glb(out_glb)
    t_names = list((g.j["meshes"][g.j["nodes"][g.knoten(netze[1])]["mesh"]].get("extras") or {}).get("targetNames", []))
    return {
        "platz": "LEGS",
        "netze": netze,
        "leib": list(BEIN_LEIB),
        "mb": round(os.path.getsize(out_glb) / 1e6, 2),
        "tris": sum(kh.dreiecke(g, n) for n in netze),
        "targets": t_names,
    }


def anwenden(daten_dir, info_path, kauf_txt_aktualisieren=True):
    assert os.path.isfile(TEX_HEAVY), "Fehlt: %s" % TEX_HEAVY
    info = json.load(open(info_path, encoding="utf-8"))
    info.setdefault("schrank", {})
    neue_kauf = []

    for g in ("M", "W"):
        kette_bin = os.path.join(daten_dir, "schrank_%s_KETTE.bin" % g)
        rlegs_bin = os.path.join(daten_dir, "schrank_%s_RANGER_LEGS_F2.bin" % g)
        assert os.path.isfile(kette_bin), "Fehlt: %s" % kette_bin
        assert os.path.isfile(rlegs_bin), "Fehlt: %s" % rlegs_bin

        # Basis-Kopie im Speicher/Temp, damit KETTE_SCHWER und SCHUPPE sauber aus der urspruenglichen Bindung bauen
        basis_tmp = kette_bin + ".k1_029_basis"
        with open(kette_bin, "rb") as src_f, open(basis_tmp, "wb") as dst_f:
            dst_f.write(src_f.read())
        try:
            sch_g = info["schrank"].setdefault(g, {})
            for kenn in BRUST_TEILE:
                teil_glb = os.path.join(ASSET_DIR, "%s_%s.glb" % (kenn, g))
                assert os.path.isfile(teil_glb), "Fehlt: %s" % teil_glb
                out_bin = os.path.join(daten_dir, "schrank_%s_%s.bin" % (g, kenn))
                meta = baue_brust_teil(basis_tmp, teil_glb, out_bin, kenn)
                sch_g[kenn] = {k: meta[k] for k in ("platz", "netze", "leib", "mb")}
                if kenn != "KETTE":
                    neue_kauf.append("daten/schrank_%s_%s.bin" % (g, kenn))
                print("RUESTUNGEN K1-029 %s %s: %d Dreiecke, %.2f MB -> %s" % (g, kenn, meta["tris"], meta["mb"], os.path.basename(out_bin)))
        finally:
            if os.path.exists(basis_tmp):
                os.remove(basis_tmp)

        out_legs = os.path.join(daten_dir, "schrank_%s_KETTENBEINLINGE.bin" % g)
        meta_legs = baue_kettenbeinlinge(rlegs_bin, TEX_HEAVY, out_legs, g)
        sch_g["KETTENBEINLINGE"] = {k: meta_legs[k] for k in ("platz", "netze", "leib", "mb")}
        neue_kauf.append("daten/schrank_%s_KETTENBEINLINGE.bin" % g)
        print(
            "RUESTUNGEN K1-029 %s KETTENBEINLINGE: %d Dreiecke, %.2f MB, targets=%s -> %s"
            % (g, meta_legs["tris"], meta_legs["mb"], meta_legs["targets"], os.path.basename(out_legs))
        )

    # Wachsoldat (alle Voelker M+W): chain_mail & scale_mail aus eigen entfernen, damit der Held die neuen Schrankteile sieht.
    # chain_shirt bleibt in eigen, damit der Wachsoldat sein angenommenes Start-Kettenhemd mit rotem Wappenrock behaelt.
    bereinigt = 0
    for tr_name, tr in info.get("trachten", {}).items():
        if tr_name in ("WACHE_M", "WACHE_W") or tr_name.endswith(("_WACHE_M", "_WACHE_W")):
            eigen = list(tr.get("eigen", []))
            neu = [x for x in eigen if x not in WACHE_RAUS_EIGEN]
            if neu != eigen:
                tr["eigen"] = neu
                bereinigt += 1
    print("RUESTUNGEN K1-029 eigen bereinigt: %d WACHE-Trachten (chain_mail/scale_mail entfernt, chain_shirt bleibt)" % bereinigt)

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
        print("RUESTUNGEN K1-029 kauf.txt: %d neue Eintraege (gesamt %d)" % (len(eintraege) - len(vorhanden), len(eintraege)))


def main(argv):
    args = list(argv)
    kauf_an = True
    if "--ohne-kauf-txt" in args:
        kauf_an = False
        args.remove("--ohne-kauf-txt")
    if len(args) != 2:
        sys.exit("Aufruf: ruestungen_k1_029.py <godot/daten-ordner> <held-klassen.json> [--ohne-kauf-txt]")
    anwenden(args[0], args[1], kauf_txt_aktualisieren=kauf_an)


if __name__ == "__main__":
    main(sys.argv[1:])

#!/usr/bin/env python3
"""Figurenkatalog (649.2, 649b A): alles zu einer Monsterart an einer Stelle, erzeugt aus den Quellen des Spiels.

    python3 tools/figuren.py                  # Abschnitt „Monster im Spiel (erzeugt)“ als Markdown
    python3 tools/figuren.py --luecken        # nur die Lücken (Klang, Bewegung, Handlung, Aussehen unter drei, Chef 08.11.)
    python3 tools/figuren.py --pruefen DATEI  # Exit 1, wenn der Abschnitt in DATEI (LISTE-FIGUREN.md) veraltet ist
    python3 tools/figuren.py --modelle DIR    # dazu Bewegungen aus gebauten Modellen (*.glb, *.bin in DIR, Kampfbau)
    python3 tools/figuren.py --katalog DATEI  # Figurenkatalog fürs Spiel (4.4.2) als JSON schreiben (Bau: godot/daten/figuren.json)
    python3 tools/figuren.py --katalog-luecken  # was dem Katalog fehlt (Hintergrund, Modell, Stimme)

Keine eigene Datendatei (649b: „keine neue Datei, die still veraltet“): das Werkzeug liest nur, was das Spiel schon liest.
Art und Name: werte.json „kennungen“ (Quelle seit 870.3/1385); Werte: „monster“; Regeln und Beute: „monsterregeln“;
Handlungen: „absichten“ „je_art“; Begleiter: „merkmale“ „rudel“; Klänge: kampfklang.json und die Dateien in
daten/klang/sfx (je Anlass die Zahl der Fassungen); Auftritt: karten.json „begegnungen“ (Karte, Tag/Nacht, Anteil);
Kampfgruppe: aufruf.gd gegner() (Aufstellung je Kartengruppe); Aussehen: Felle aus der Tabelle, Kits aus figur.gd;
Bewegungen: Animationen der Modelle (Karte: godot/tiere/*.glb; Kampf: --modelle, die Modelle baut erst der Kampfbau).
Kampf (2188.1, Regelseite 2188, Chef 02.12., 12:30, 13:14): je Figur aus werte.json „arena“ Form (kapsel_je_art), Höhe
(hoehe_je_art; Held und Söldner hoehe_volk), Sichtfeld (sicht_grad, kopf_drehen_grad), Angriffe (angriffe_je_art, angriffsarten),
Fernangriff (fern_je_art, schussweite_je); gemessene Reichweite je Figur (reichweite_je_figur) vor dem Startwert; die Ebene
liest nur dort.
Figurenkatalog fürs Spiel (4.4.2, Profil Kataloge; Chef 09.12., 19:31 „alle konsolidiert an einer Stelle“): --katalog schreibt
Monster und Leute in eine Datei, aus der das Spiel liest (godot/regeln/figurenkatalog.gd; später das Bestiarium, Chef 10.12.,
11:58, 12:38). Was nur dort steht (Hintergrund [428]), liegt in tools/figuren/figuren.json; Leute aus kartenblatt.json
„leute“ und karten.json (Ort), Stimme wie ruf.gd aus tools/blender348/v3/leute.json, Gebiet = jede Karte außer Innenräumen.
Ändert nichts am übrigen Spiel. Build 2 (Code liest aus der Tabelle) wartet auf das neue Gegnerverhalten (1589, 1605).
"""
import json
import re
import struct
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
WERTE = WURZEL / "tools/sim444/werte.json"
KLANG = WURZEL / "godot/daten/klang/kampfklang.json"
SFX = WURZEL / "godot/daten/klang/sfx"
KARTEN = WURZEL / "godot/daten/karten.json"
AUFRUF = WURZEL / "godot/kampf/aufruf.gd"
FIGUR = WURZEL / "godot/kampf/figur.gd"
MARS = WURZEL / "godot/regeln/mars.gd"
TIERE = WURZEL / "godot/tiere"
QUELLE = WURZEL / "tools/figuren/figuren.json"
BLATT = WURZEL / "godot/daten/kartenblatt.json"
LEUTE = WURZEL / "tools/blender348/v3/leute.json"
LEUTE_GD = WURZEL / "godot/skripte/leute.gd"

ANFANG = "<!-- figuren.py: Anfang (erzeugt, nicht von Hand ändern; python3 tools/figuren.py) -->"
ENDE = "<!-- figuren.py: Ende -->"

# Kits je Art: Name der Liste in figur.gd (die Werte liest das Werkzeug dort, damit nichts doppelt steht)
KITS = {"wolf": "WOLF_COATS", "goblin": "GOBLIN_KITS", "goblin_archer": "SCOUT_KITS", "goblin_shaman": "SHAMAN_KITS",
        "kobold": "KOBOLD_KITS", "hobgoblin_captain": "GRAK_KITS", "bugbear": "KROGG_KITS", "skeleton": "SKELETT_KITS",
        "zombie": "WIEDERGAENGER_KITS"}
# Karte: Modell je Art in godot/tiere (Streuner)
KARTENMODELL = {"wolf": "wolf.glb", "dire_wolf": "wolf.glb", "giant_rat": "ratte.glb", "boar": "wildschwein.glb"}
# Einmalige Figuren (eine Form, DESIGN-STIL „Ausnahme einmalige Monster“): Aussehen ohne drei Varianten
EINMALIG = {"dire_wolf", "bugbear", "hobgoblin_captain"}
ANLAESSE = ["angriff", "schmerz", "tod", "idle"]
ANLASS_DE = {"angriff": "Angriff", "schmerz": "Treffer", "tod": "Tod", "idle": "Stimme"}


def lade(p):
    return json.loads(Path(p).read_text(encoding="utf-8"))


def gd_liste(text, name):
    m = re.search(r"^const %s\s*:?=\s*(\[[^\]]*\])" % re.escape(name), text, re.M)
    return re.findall(r'"([^"]+)"', m.group(1)) if m else []


def gd_konstanten(text):
    return dict(re.findall(r'^const ([A-Z_]+)\s*:?=\s*"([^"]+)"', text, re.M))


def aufstellungen(text, konst):
    """aufruf.gd gegner(): Kartengruppe -> Liste der Kennungen (Mars.X und Figur.X aufgelöst)."""
    kopf = text.find("var lineup: Array = {")
    rumpf = text[kopf:text.find("}.get(foe", kopf)]
    aus = {}
    for name, inhalt in re.findall(r'"([A-Z0-9]+)":\s*\[(.*?)\]\],?\s*(?:#.*)?$', rumpf, re.M):
        arten = []
        for e in re.findall(r'\[[^\[\]]*\]', inhalt + "]"):
            teile = [t.strip() for t in e.strip("[]").split(",")]
            if len(teile) < 2:
                continue
            a = teile[1]
            if a.startswith(("Mars.", "Figur.")):
                a = konst.get(a.split(".", 1)[1], a)
            arten.append(a.strip('"'))
        aus[name] = arten
    m = re.search(r"^const ART := \{(.*?)\}", text, re.M)
    art = {}
    if m:
        for g, a in re.findall(r'"([A-Z0-9]+)":\s*Mars\.([A-Z_]+)', m.group(1)):
            art[g] = konst.get(a, a)
    return aus, art


def glb_bewegungen(p):
    b = p.read_bytes()
    if b[:4] != b"glTF":
        return []
    lang = struct.unpack("<I", b[12:16])[0]
    j = json.loads(b[20:20 + lang])
    return [a.get("name", "") for a in j.get("animations", [])]


def klangzahl():
    zahl = {}
    for f in SFX.iterdir() if SFX.exists() else []:
        m = re.match(r"(.+)_\d+\.(ogg|wav|mp3)$", f.name)
        if m:
            zahl[m.group(1)] = zahl.get(m.group(1), 0) + 1
    return zahl


def zahl(x):
    return ("%g" % x).replace(".", ",") if isinstance(x, float) else str(x)


def sammeln(modelle=None):
    w = lade(WERTE)
    kl = lade(KLANG)
    karten = lade(KARTEN)["karten"]
    fig = FIGUR.read_text(encoding="utf-8")
    konst = gd_konstanten(MARS.read_text(encoding="utf-8"))
    konst.update(gd_konstanten(fig))
    aufst, art_von = aufstellungen(AUFRUF.read_text(encoding="utf-8"), konst)
    kz = klangzahl()
    rudel = w.get("merkmale", {}).get("rudel", {})
    absichten = w.get("absichten", {}).get("je_art", {})
    gebaut = {}
    if modelle:
        for f in sorted(Path(modelle).iterdir()):
            if f.suffix in (".glb", ".bin"):
                gebaut[f.stem] = glb_bewegungen(f)
    figuren = []
    for k, t in w["kennungen"].items():
        if k.startswith("_"):
            continue
        werte = w["monster"].get(t.get("art", ""), {})
        regeln = w.get("monsterregeln", {}).get(k, {})
        h = absichten.get(k, absichten.get("_sonst"))
        herkunft = "" if k in absichten else "allgemein"
        while isinstance(h, str):
            herkunft = h
            h = absichten.get(h, absichten.get("_sonst"))
        handlungen = list(dict.fromkeys(x[0] for x in (h or [])))
        stimme = kl.get("stimme", {}).get(k, {}).get("stimme", "")
        treffer = kl.get("fx_klang", {}).get(kl.get("monster_fx", {}).get(k, ""), "")
        klaenge = {a: kz.get(("idle_%s" if a == "idle" else "%s_" + a) % stimme, 0) if stimme else 0 for a in ANLAESSE}
        auftritt = []
        for kn, kv in karten.items():
            b = kv.get("begegnungen") or {}
            for zeit, schl in (("Tag", "tabelle"), ("Nacht", "nacht")):
                tab = b.get(schl) or []
                summe = sum(g for _, g in tab) or 1
                for a, g in tab:
                    if a == k:
                        auftritt.append("%s %s %d %%" % (kn, zeit, round(100 * g / summe)))
        gruppe = t.get("kartengruppe", "")
        mit = []
        if gruppe == "RUDEL":
            jw = rudel.get("Jungwolf", {})
            n = jw.get("anzahl")
            mit.append("Leitwolf mit %s Jungwolf" % ("–".join(map(str, n)) if isinstance(n, list) else n))
        elif gruppe in aufst:
            glieder = [art_von.get(gruppe, a) for a in aufst[gruppe]]
            if gruppe == "GRIMM":
                lw = rudel.get("Leibwache", {})
                mit.append("mit Leibwache: %s × Wolf" % lw.get("anzahl", "?"))
            else:
                mit.append("%d × %s" % (len(glieder), k) if len(set(glieder)) <= 1 else ", ".join(glieder))
        aussehen = t.get("felle") or (gd_liste(fig, KITS[k]) if k in KITS else [])
        bew_karte = glb_bewegungen(TIERE / KARTENMODELL[k]) if k in KARTENMODELL and (TIERE / KARTENMODELL[k]).exists() else []
        bew_kampf = sorted({b for stem, bs in gebaut.items() if stem == k or stem.startswith(k + "-") for b in bs})
        figuren.append({
            "kennung": k, "de": t.get("de", ""), "en": t.get("en", ""), "gruppe": t.get("gruppe", ""), "werte": werte,
            "regeln": regeln, "handlungen": handlungen, "handlungen_von": herkunft, "stimme": stimme, "treffer": treffer,
            "klaenge": klaenge, "auftritt": auftritt, "kartengruppe": gruppe, "mit": mit, "aussehen": aussehen,
            "vierbeiner": bool(t.get("vierbeiner")), "ruhe": t.get("ruhe", []), "sitz": t.get("sitz", []), "bew_karte": bew_karte, "bew_kampf": bew_kampf,
        })
    return figuren


def luecken(figuren, modelle=False):
    aus = []
    for f in figuren:
        k = f["kennung"]
        if not f["werte"]:
            aus.append((k, "keine Werte in „monster“"))
        if len(set(f["handlungen"])) < 2:
            aus.append((k, "nur eine Handlung (%s; Chef 08.11. „mehr als eine Handlung je Monsterart“)" % (", ".join(f["handlungen"]) or "–")))
        if not f["stimme"]:
            aus.append((k, "ohne Stimme (kampfklang.json „stimme“)"))
        for a, n in f["klaenge"].items():
            if f["stimme"] and n < 3:
                aus.append((k, "Klang %s: %d Fassungen (%s)" % (ANLASS_DE[a], n, ("idle_%s" if a == "idle" else "%s_" + a) % f["stimme"])))
        if k not in EINMALIG and f["aussehen"] and len(f["aussehen"]) < 3:
            aus.append((k, "Aussehen: %d Varianten" % len(f["aussehen"])))
        if f["vierbeiner"] and not f["ruhe"] and f["auftritt"]:
            aus.append((k, "ohne Ruhebewegung auf der Karte („ruhe“)"))
        if modelle and not f["bew_kampf"]:
            aus.append((k, "kein gebautes Kampfmodell im Verzeichnis"))
    return aus


def m(x):
    return ("%.2f" % x).rstrip("0").rstrip(".").replace(".", ",") + " m"


def kampf_zeilen(w):
    """2188.1: je Figur (Schlüssel wie kapsel_je_art) Form, Höhe, Sichtfeld, Angriffe mit Form und Reichweite, Fernangriff."""
    a = w.get("arena", {})
    kap, ang, fern = a.get("kapsel_je_art", {}), a.get("angriffe_je_art", {}), a.get("fern_je_art", {})
    arten, sw, hoch, hv = a.get("angriffsarten", {}), a.get("schussweite_je", {}), a.get("hoehe_je_art", {}), a.get("hoehe_volk", {})
    sicht = "%s°, Kopf drehen +%s°" % (a.get("sicht_grad", "–"), a.get("kopf_drehen_grad", "–"))
    volk = "nach Volk (%s; Frauen × %s)" % (", ".join("%s %s" % (v, zahl(h)) for v, h in hv.items()), zahl(a.get("frau_faktor", 1.0)))
    z = []
    kw = a.get("kit_wie", {})
    for k in sorted(list(kap) + list(kw), key=lambda x: (not x.startswith(("held:", "soeldner:")), x)):
        f = kap[kw.get(k, k)]
        form = "Kreis r %s" % m(f["r"]) if f.get("achse") == "kreis" else "Kapsel r %s, Länge %s, %s, vorn %s" % (m(f["r"]), m(f["laenge"]), f.get("achse"), m(f["vorn"]))
        held = k.startswith(("held:", "soeldner:"))
        h = volk if held else (m(hoch[kw.get(k, k)]) if kw.get(k, k) in hoch else "–")
        al = []
        for x in ang.get(k, []):
            e = arten.get(x, {})
            fo = "Linie" if e.get("form") == "linie" else "Bogen %s° bis %s°, Treffer %s" % (("%+d" % e.get("von", 0)).replace("-", "−"), "%+d" % e.get("bis", 0), "am Anfang" if e.get("treffer") == "anfang" else "am Ende")
            rw = a.get("reichweite_je_figur", {}).get(k, {}).get(x, e.get("reichweite", 0))
            al.append("%s (%s, %s ab Vorderkante)" % (x, fo, m(rw)))
        fe = "%s %s" % (fern[k], m(sw[fern[k]])) if k in fern and sw.get(fern[k]) is not None else "–"
        z.append("| `%s` | %s | %s | %s | %s | %s |" % (k, form, h, sicht, "; ".join(al) or "–", fe))
    return z


def seite(figuren, modelle=False, quelle=None):
    z = [ANFANG, "", "## Monster im Spiel (erzeugt, 649.2)", "",
         "Erzeugt von `tools/figuren.py` aus den Quellen, die das Spiel liest (Kopf des Werkzeugs); ändern dort, nicht hier. "
         "Klänge: Zahl der Fassungen je Anlass (Ziel drei). Bewegungen im Kampf stehen erst nach dem Kampfbau fest "
         "(`--modelle`); hier die der Kartenmodelle.", "",
         "| Kennung | Name | Gruppe | Stufe, Leben, Schutz, Angriff/Abwehr, Schaden | Art, Schwäche | Handlungen | Sonderregel, Beute | Auftritt | Kampfgruppe |",
         "|---|---|---|---|---|---|---|---|---|"]
    for f in figuren:
        w, r = f["werte"], f["regeln"]
        werte = "%s, %s, %s, %s/%s, %s" % tuple(zahl(w.get(x, "–")) for x in ("stufe", "leben", "ruestung", "angriff", "abwehr", "schaden")) if w else "–"
        schw = ", ".join("%s ×%s" % (s, zahl(v)) for s, v in (w.get("schwaeche") or {}).items())
        beute = ", ".join("%s %d %%" % (b, round(100 * c)) for b, c in r.get("beute", []))
        sonder = ", ".join(x for x in (r.get("sonder", ""), r.get("typ", "")) if x)
        hand = ", ".join(f["handlungen"]) + (" (%s)" % f["handlungen_von"] if f["handlungen_von"] == "allgemein" else " (wie %s)" % f["handlungen_von"] if f["handlungen_von"] else "")
        z.append("| `%s` | %s / %s | %s | %s | %s | %s | %s | %s | %s |" % (
            f["kennung"], f["de"], f["en"], f["gruppe"], werte, ", ".join(x for x in (w.get("art", ""), schw) if x) or "–",
            hand or "–", "; ".join(x for x in (sonder, beute) if x) or "–", ", ".join(f["auftritt"]) or "–",
            (f["kartengruppe"] + ": " if f["kartengruppe"] else "") + ", ".join(f["mit"]) if f["kartengruppe"] else "–"))
    z += ["", "### Klang, Aussehen, Bewegungen", "",
          "| Kennung | Stimme | Angriff | Treffer | Tod | Stimme (Ruhe) | Trefferklang | Aussehen | Ruhe auf der Karte | Bewegungen (Karte) |" + (" Bewegungen (Kampf) |" if modelle else ""),
          "|---|---|---|---|---|---|---|---|---|---|" + ("---|" if modelle else "")]
    for f in figuren:
        kl = f["klaenge"]
        z.append("| `%s` | %s | %s | %s | %s | %s | %s | %s | %s | %s |%s" % (
            f["kennung"], f["stimme"] or "–", kl["angriff"], kl["schmerz"], kl["tod"], kl["idle"], f["treffer"] or "–",
            ", ".join(f["aussehen"]) or "Kaufhäute (erst im Kampfbau)", ", ".join(f["ruhe"] + f["sitz"]) or "–", ", ".join(f["bew_karte"]) or "–",
            (" %s |" % (", ".join(f["bew_kampf"]) or "–")) if modelle else ""))
    if quelle is not None:
        z += ["", "### Kampf (2188.1, Regelseite 2188)", "",
              "Aus `werte.json` „arena“ (Chef 02.12., 12:30, 13:14). Schlüssel wie `kapsel_je_art`; Reichweite ab der eigenen Vorderkante; "
              "Schussweite ab dem eigenen Punkt.", "",
              "| Figur | Form von oben | Höhe | Sichtfeld | Nahangriffe (Form, Reichweite) | Fernangriff (Schussweite) |",
              "|---|---|---|---|---|---|"] + kampf_zeilen(quelle)
    lk = luecken(figuren, modelle)
    z += ["", "### Lücken (%d)" % len(lk), ""]
    z += ["- `%s`: %s" % (k, t) for k, t in lk] or ["- keine"]
    z += ["", ENDE]
    return "\n".join(z) + "\n"


def gebiet_von(blatt, karten):
    """Karte -> Gebiet: jede Karte außer Innenräumen (karten.json „art“ INTERIOR) ist ein Gebiet; ein Innenraum gehört zur
    Karte darüber (kartenblatt.json „karten“ „oben“)."""
    kb = blatt["karten"]
    aus = {}
    for k in karten:
        g = k
        while karten.get(g, {}).get("art") == "INTERIOR" and kb.get(g, {}).get("oben"):
            g = kb[g]["oben"]
        aus[k] = g
    return aus


def stimme_person(p):
    """Wie ruf.gd stimme(): Kind (klein), Frau, Mann; leer, wenn leute.json die Person nicht kennt."""
    if not isinstance(p, dict):
        return ""
    if p.get("kind") or float(p.get("groesse", 1.0)) < 0.8:
        return "hail_child"
    return "hail_woman" if p.get("sex", "m") == "w" else "hail_man"


def katalog(figuren=None):
    """Figurenkatalog fürs Spiel: Gebiete in Reihenfolge der Karten, Reiter monster und leute (je Kennung)."""
    figuren = figuren if figuren is not None else sammeln()
    w = lade(WERTE)
    q = lade(QUELLE)
    karten = lade(KARTEN)["karten"]
    blatt = lade(BLATT)
    leute = lade(LEUTE)
    zu = gebiet_von(blatt, karten)
    reihe = [k for k in karten if zu.get(k, k) == k]
    gebiete = [{"id": k, "de": karten[k]["name"]["de"], "en": karten[k]["name"]["en"]} for k in reihe]
    # wo jemand steht: Kennung -> Karten (karten.json „leute“; Bosse als „monster:<kennung>“)
    steht = {}
    for kn, kv in karten.items():
        for p in kv.get("leute") or []:
            a = p.get("aussehen", "")
            steht.setdefault(a[8:] if a.startswith("monster:") else p["id"], []).append(kn)
    monster = {}
    for f in figuren:
        k = f["kennung"]
        w_ = f["werte"]
        orte = [kn for kn in karten if any(a == k for z in ("tabelle", "nacht") for a, _ in (karten[kn].get("begegnungen") or {}).get(z) or [])]
        orte += [kn for kn in steht.get(k, []) if kn not in orte]
        geb = sorted({zu.get(o, o) for o in orte}, key=reihe.index)
        sw = w_.get("schwaeche") or {}
        e = {"name": {"de": f["de"], "en": f["en"]}, "gruppe": f["gruppe"], "gebiet": geb[0] if geb else "", "gebiete": geb,
             "einmalig": k in EINMALIG, "stufe": w_.get("stufe", 0), "leben": w_.get("leben", 0), "schutz": w_.get("ruestung", 0),
             "angriff": w_.get("angriff", 0), "abwehr": w_.get("abwehr", 0), "schaden": w_.get("schaden", 0), "kampfart": w_.get("art", ""),
             "schwaeche": [s for s, v in sw.items() if v > 1], "staerke": [s for s, v in sw.items() if 0 < v < 1],
             "immun": [s for s, v in sw.items() if v == 0], "sonder": f["regeln"].get("sonder", ""), "schadensart": f["regeln"].get("typ", ""),
             "beute": [b for b, _ in f["regeln"].get("beute", [])], "handlungen": f["handlungen"],
             "modell": {"karte": ("tiere/" + KARTENMODELL[k]) if k in KARTENMODELL else "", "kampf": k, "aussehen": f["aussehen"]},
             "stimme": f["stimme"], "klaenge": f["klaenge"]}
        h = q.get("hintergrund", {}).get(k)
        if h:
            e["hintergrund"] = h
        monster[k] = e
    personen = {}
    eintraege = list(blatt.get("leute", []))
    bekannt = {p["id"] for p in eintraege}
    for kn, kv in karten.items():
        for p in kv.get("leute") or []:
            if p["id"] not in bekannt and not p.get("aussehen", "").startswith("monster:"):
                eintraege.append({"id": p["id"], "karte": kn})
                bekannt.add(p["id"])
    for p in eintraege:
        i = p["id"]
        person = i if i in leute else (i.rsplit("_", 1)[0] if i.rsplit("_", 1)[0] in leute else i)
        e = personen.setdefault(person, {"name": {}, "rolle": {}, "kennungen": [], "orte": [], "modell": person if person in leute else "",
                                          "stimme": stimme_person(leute.get(person)), "tagesablauf": False})
        e["kennungen"].append(i)
        if p.get("name") and not e["name"]:
            e["name"] = p["name"]
        if p.get("was") and not e["rolle"]:
            e["rolle"] = p["was"]
        for o in steht.get(i, []) + [p.get("karte", "")]:
            if o and o not in e["orte"]:
                e["orte"].append(o)
        e["tagesablauf"] = e["tagesablauf"] or i in lade(KARTEN).get("tagesablauf", {})
    for e in personen.values():
        geb = sorted({zu.get(o, o) for o in e["orte"]}, key=reihe.index)
        e["gebiet"], e["gebiete"] = (geb[0] if geb else ""), geb
    return {"_quelle": "erzeugt von tools/figuren.py --katalog (4.4.2); nicht von Hand ändern, Quellen im Kopf des Werkzeugs",
            "gebiete": gebiete, "gruppen": q.get("gruppen", {}),
            "reiter": {"monster": monster, "leute": personen, "dorftiere": dorftiere(zu, reihe)}}


def dorftiere(zu, reihe):
    """Dorftiere (Chef 10.12., 12:59: „NPCs sind auch die Tiere“): aus leute.gd DORFTIERE (Tier, Karte) und TIERPAUSE (Pause,
    Anteil Fressen); Hühner stehen an den Heuballen (leute.gd dorftiere()), ihre Karte steht nicht in den Daten. Rind ist in
    TIERPAUSE, aber nicht gestellt (Chef 28.10., 16:12: „die Kuh muss da unten weg“). Modell: daten/dorftiere/kauf_<tier>-<fell>.bin."""
    text = LEUTE_GD.read_text(encoding="utf-8")
    m = re.search(r"^const DORFTIERE := (\{.*\})$", text, re.M)
    gestellt = {}
    for karte, liste in (json.loads(m.group(1)) if m else {}).items():
        for tier, _x, _y in liste:
            gestellt.setdefault(tier, [])
            if karte not in gestellt[tier]:
                gestellt[tier].append(karte)
    m = re.search(r"^const TIERPAUSE := (\{.*\})$", text, re.M)
    pause = json.loads(m.group(1)) if m else {}
    aus = {}
    for tier, (von, bis, fressen) in pause.items():
        if tier != "huhn" and tier not in gestellt:
            continue
        orte = gestellt.get(tier, [])
        geb = sorted({zu.get(o, o) for o in orte}, key=reihe.index)
        aus[tier] = {"name": {}, "gebiet": geb[0] if geb else "", "gebiete": geb, "orte": orte, "modell": "dorftiere/kauf_%s" % tier,
                     "pause": [von, bis], "fressen": fressen, "kampf": False}
    return aus


def katalog_luecken(kat):
    aus = []
    for k, e in kat["reiter"]["monster"].items():
        if "hintergrund" not in e:
            aus.append("monster %s: ohne Hintergrund" % k)
        if not e["gebiet"]:
            aus.append("monster %s: ohne Gebiet" % k)
    for k, e in kat["reiter"]["leute"].items():
        if not e["name"].get("en"):
            aus.append("leute %s: ohne Namen" % k)
        if not e["modell"]:
            aus.append("leute %s: ohne Modell (leute.json)" % k)
        if not e["stimme"]:
            aus.append("leute %s: ohne Stimme" % k)
        aus.append("leute %s: ohne Besonderheiten und Hintergrund (kein freigegebener Spieltext)" % k)
    for k, e in kat["reiter"]["dorftiere"].items():
        aus.append("dorftiere %s: ohne Namen (kein Spieltext)" % k)
        if not e["gebiet"]:
            aus.append("dorftiere %s: Ort nur im Code (Heuballen)" % k)
    return aus


def main(argv):
    if "--katalog" in argv:
        kat = katalog()
        Path(argv[argv.index("--katalog") + 1]).write_text(json.dumps(kat, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
        print("figuren.py: Katalog mit %d Monstern, %d Leuten, %d Dorftieren" % (len(kat["reiter"]["monster"]), len(kat["reiter"]["leute"]), len(kat["reiter"]["dorftiere"])))
        return 0
    if "--katalog-luecken" in argv:
        lk = katalog_luecken(katalog())
        print("\n".join(lk))
        print("%d Lücken im Katalog" % len(lk))
        return 0
    modelle = argv[argv.index("--modelle") + 1] if "--modelle" in argv else None
    figuren = sammeln(modelle)
    if "--luecken" in argv:
        lk = luecken(figuren, bool(modelle))
        for k, t in lk:
            print("%s: %s" % (k, t))
        print("%d Lücken bei %d Arten" % (len(lk), len(figuren)))
        return 0
    text = seite(figuren, bool(modelle), lade(WERTE))
    if "--pruefen" in argv:
        datei = Path(argv[argv.index("--pruefen") + 1])
        alt = datei.read_text(encoding="utf-8")
        a, e = alt.find(ANFANG), alt.find(ENDE)
        if a < 0 or e < 0:
            print("figuren.py: kein erzeugter Abschnitt in %s" % datei)
            return 1
        if alt[a:e + len(ENDE)] + "\n" != text:
            print("figuren.py: Abschnitt in %s veraltet; neu erzeugen: python3 tools/figuren.py" % datei)
            return 1
        print("figuren.py: Abschnitt aktuell (%d Arten)" % len(figuren))
        return 0
    sys.stdout.write(text)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

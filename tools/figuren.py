#!/usr/bin/env python3
"""Figurenkatalog (649.2, 649b A): alles zu einer Monsterart an einer Stelle, erzeugt aus den Quellen des Spiels.

    python3 tools/figuren.py                  # Abschnitt „Monster im Spiel (erzeugt)“ als Markdown
    python3 tools/figuren.py --luecken        # nur die Lücken (Klang, Bewegung, Handlung, Aussehen unter drei, Chef 08.11.)
    python3 tools/figuren.py --pruefen DATEI  # Exit 1, wenn der Abschnitt in DATEI (LISTE-FIGUREN.md) veraltet ist
    python3 tools/figuren.py --modelle DIR    # dazu Bewegungen aus gebauten Modellen (*.glb, *.bin in DIR, Kampfbau)
    python3 tools/figuren.py --katalog DATEI  # Figurenkatalog fürs Spiel (4.4.2) als JSON schreiben (Bau: godot/daten/figuren.json)
    python3 tools/figuren.py --katalog-luecken  # was dem Katalog fehlt (Hintergrund, Modell, Stimme)

Keine eigene Datendatei (649b: „keine neue Datei, die still veraltet“): das Werkzeug liest nur, was das Spiel schon liest.
Art und Name, Werte, Regeln: tools/figuren/figuren.json „kennungen“, „werte“ (je Kennung), „monsterregeln“ (161 Schritt 4a, früher werte.json;
tools/monsterwerte.py baut die alte Form); Beute: tools/figuren/figuren.json „beute“ (161);
Handlungen: „absichten“ „je_art“; Begleiter: „merkmale“ „rudel“; Klänge: kampfklang.json und die Dateien in
daten/klang/sfx (je Anlass die Zahl der Fassungen); Auftritt: karten.json „begegnungen“ (Karte, Tag/Nacht, Anteil);
Kampfgruppe: aufruf.gd gegner() (Aufstellung je Kartengruppe); Aussehen: Felle aus der Tabelle, Kits aus figur.gd;
Bewegungen: Animationen der Modelle (Karte: godot/tiere/*.glb; Kampf: --modelle, die Modelle baut erst der Kampfbau; godot/tiere sind nur Anschau-Tiere im Test-APK, spiel.gd tiere_an_aus).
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

sys.path.insert(0, str(Path(__file__).resolve().parent))
import monsterwerte     # 161 Schritt 4a: Monsterwerte aus dem Figurenkatalog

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


def klangdateien(stamm):
    """Dateien <stamm>_<n>.ogg|wav|mp3 in daten/klang/sfx, sortiert."""
    return sorted(f.name for f in SFX.iterdir() if re.fullmatch(re.escape(stamm) + r"_\d+\.(ogg|wav|mp3)", f.name)) if SFX.exists() else []


def zahl(x):
    return ("%g" % x).replace(".", ",") if isinstance(x, float) else str(x)


def sammeln(modelle=None):
    w = monsterwerte.fuelle(lade(WERTE))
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
        elif gruppe:
            mit.append("1 × %s" % k)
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
        beute = ", ".join("%s %d %%" % (b, round(100 * c)) for b, c in lade(QUELLE).get("beute", {}).get(f["kennung"], {}).get("dinge", []))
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


KERBE = WURZEL / "godot/regeln/kerbe.gd"
BLENDER = WURZEL / "tools/blender348"
# Felle der gebauten Körper: Körper -> (Bauskript, Name der Tabelle); die Namen liest das Werkzeug dort (Prüfer A 10.12.)
FELLE_BAU = {"giant_spider": ("kaufspinne.py", "HAEUTE"), "great_spider": ("kaufspinne.py", "HAEUTE_GROSS"), "ghoul": ("kaufgrabhund.py", "HAEUTE")}


def pruefe(treffer, was):
    """Fund im Spielcode, den der Katalog liest; fehlt er (umbenannt, umgebaut), bricht das Werkzeug ab statt still leer zu
    liefern (Prüfer D 10.12.)."""
    if not treffer:
        raise SystemExit("figuren.py: %s nicht gefunden; Werkzeug an den Code anpassen" % was)
    return treffer


def py_schluessel(datei, name, bedingung=None):
    """Schlüssel der Tabelle [name] = {…} in einem Bauskript (erste Ebene); mit [bedingung] die Tabelle im Block danach."""
    text = (BLENDER / datei).read_text(encoding="utf-8")
    if bedingung:
        text = text[text.find(bedingung):]
    m = re.search(r"^\s*%s = \{\n(.*?)^\s*\}" % re.escape(name), text, re.M | re.S)
    return re.findall(r"^\s*'([a-z_]+)':", m.group(1), re.M) if m else []


def kauftier_felle():
    """tools/blender348/kauftier.py TIERE: Tier -> Felle (Schlüssel von 'felle')."""
    text = (BLENDER / "kauftier.py").read_text(encoding="utf-8")
    aus, tier = {}, None
    for z in text[text.find("TIERE = {"):].splitlines()[1:]:
        if z.startswith("}"):
            break
        m = re.match(r"\s{4}'([a-z_]+)': \{", z)
        if m:
            tier = m.group(1)
        m = re.search(r"'felle': \{(.*?)\}", z)
        if m and tier:
            aus[tier] = re.findall(r"'([a-z]+)':", m.group(1))
    aus.setdefault("hund", ["braun"])
    return aus


def koerper_je_art(aufruf_text, fig_text, konst, aufst, art_von):
    """aufruf.gd gegner(): Kennung -> Körper, den der Kampf lädt (Figur.ersatz_art je Gruppe; Wölfe kaufwolf, sobald gebaut;
    Grimmzahn eigenes Modell dire_wolf); ohne Ersatz die Kennung selbst."""
    m = re.search(r"Figur\.ersatz_art = \{(.*?)\}\.get", aufruf_text)
    pruefe(m, "aufruf.gd Figur.ersatz_art")
    ersatz = {}
    for g, a in re.findall(r'"([A-Z0-9]+)":\s*([A-Za-z_."]+)', m.group(1) if m else ""):
        ersatz[g] = konst.get(a.split(".", 1)[1], a) if a.startswith("Figur.") else a.strip('"')
    m = re.search(r'if foe in \[(.*?)\] and FileAccess\.file_exists\("res://kampf/daten/kaufwolf', aufruf_text)
    pruefe(m, "aufruf.gd kaufwolf-Gruppen")
    wolfgruppen = re.findall(r'"([A-Z0-9]+)"', m.group(1)) if m else []
    aus = {}
    for g, glieder in aufst.items():
        k = art_von.get(g) or (glieder[0] if len(set(glieder)) == 1 else "")
        if not k:
            continue
        if g in ersatz:
            aus.setdefault(k, ersatz[g])
        elif g in wolfgruppen and k == "wolf":
            aus[k] = "kaufwolf"
    aus.setdefault("dire_wolf", "dire_wolf")
    return aus


def felle_je_koerper(koerper, k, fig_text):
    """Aussehen (Felle oder Kits) des Körpers, aus der Quelle, die das Modell baut oder lädt."""
    ersatz = dict(re.findall(r'"([a-z_]+)": \[([^\]]*)\]', re.search(r"^const ERSATZ_FELLE := \{(.*?)\}$", fig_text, re.M | re.S).group(1)))
    if koerper.startswith("kauf_"):
        return kauftier_felle().get(koerper[5:], [])
    if koerper in ersatz and koerper != "boar":
        return re.findall(r'"([^"]+)"', ersatz[koerper])
    if koerper == "dire_wolf":
        return py_schluessel("wolf.py", "COATS", "if ART == 'dire_wolf'")
    if koerper in FELLE_BAU:
        return py_schluessel(*FELLE_BAU[koerper])
    if k in KITS:
        return gd_liste(fig_text, KITS[k])
    return []


def kerben_handlungen(w):
    """Handlungen im Kerbensystem (kerbe.gd planen(), werte.json „kerbe“ „an“): je Artname die Züge aus den Zweigen
    „art == …“ (auch aus einer dort gerufenen Funktion, etwa _grak_waehlt); „allein“ = der Zweig fragt nur nach der Art, die
    übrigen Zweige erreicht die Art nie. Dazu anspringen (werte.json „kerbe“ „anspringen_arten“)."""
    text = KERBE.read_text(encoding="utf-8")

    def rumpf(name):
        r = text[text.find("func %s(" % name):]
        return r[:r.find("\nfunc ", 10)]

    zuege = lambda s: [x for a in re.findall(r'p\.art = "([a-z]+)"(?: if p\.gross else "([a-z]+)")?', s) for x in a if x]
    je, allein, arten = {}, set(), []
    for z in rumpf("planen").splitlines():
        m = re.match(r"\t\t(?:el)?if (.*):\s*(#.*)?$", z)
        if m:
            arten = re.findall(r'art == "([^"]+)"', m.group(1))
            for tr in re.findall(r"_hat_([a-z_]+)\(g\)", m.group(1)):
                arten += [v["art"] for k, v in w["kennungen"].items() if not k.startswith("_") and v.get(tr)]
            if arten and re.fullmatch(r'art == "[^"]+"', m.group(1).strip()):
                allein.update(arten)
            for f in re.findall(r"(_[a-z_]+)\(g, p\)", m.group(1)):
                for n in arten:
                    je.setdefault(n, [])
                    je[n] += [x for x in zuege(rumpf(f)) if x not in je[n]]
        elif re.match(r"\t\telse", z):
            arten = []
        for n in arten:
            je.setdefault(n, [])
            je[n] += [x for x in zuege(z) if x not in je[n]]
    for n, x in re.findall(r'\t\t\t+if [^\n]*art == "([^"]+)"[^\n]*:\n\t+p\.art = "([a-z]+)"', rumpf("planen")):   # tiefer, etwa Kroggs Prankenhieb
        je.setdefault(n, [])
        if x not in je[n]:
            je[n].append(x)
    return je, allein, w.get("kerbe", {}).get("anspringen_arten", [])


GESCHICHTE = WURZEL / "godot/skripte/geschichte.gd"
KLANG_GD = WURZEL / "godot/klang/klang.gd"
# Maße je Art in werte.json „arena“ (Sokrates 11.12., 07:45: vorhandene Daten in den Katalog, immer erzeugt); Schlüssel dort ist
# der deutsche Name der Art, bei Skelett und Wiedergänger „Art:Kit“
ARENA_MASSE = {"hoehe": "hoehe_je_art", "kapsel": "kapsel_je_art", "angriffe": "angriffe_je_art", "reichweite": "reichweite_je_figur",
               "fernangriff": "fern_je_art", "gang": "gang_je_art", "startabstand": "startabstand"}
# leute.json je Person (Prüfer G 11.12.: ein neuer oder umbenannter Schlüssel bricht laut ab)
KOERPER = ["sex", "kind", "alt", "groesse", "statur", "bauch", "gang", "geh", "ruhe", "kopfhaltung", "arme", "gebeugt", "sitzt", "steht", "traegt", "tragen"]
KLEIDUNG = ["kopf", "hemd", "sleeve", "rock", "pants", "umhang", "umhang_lang", "schuerze", "tabard", "latz", "schal", "tuch", "haut", "haar",
            "haar_unter", "frisur", "zopf", "bart", "bartlang", "reif", "sonne"]
KAUFKOPF = ["kauf", "gesicht", "kopfform", "lang"]
VERHALTEN = ("denkweise", "rolle", "rudel", "rudel_ab", "wachsamkeit", "ueberfall", "umreissen", "boss")


def ohne_notizen(x):
    """Notizen (Schlüssel mit „_“) aus Daten entfernen, auch verschachtelt."""
    if isinstance(x, dict):
        return {k: ohne_notizen(v) for k, v in x.items() if not str(k).startswith("_")}
    return [ohne_notizen(v) for v in x] if isinstance(x, list) else x


def arena_masse(arena, art):
    """Maße einer Art aus werte.json „arena“: Werte der Art, dazu je Kit („Art:Kit“) unter „je_kit“ (Prüfer G 11.12.: Kits gingen
    verloren, wenn die Art selbst einen Eintrag hat); Schussweite zum Fernangriff; ob die Form gemessen ist."""
    aus, je_kit = {}, {}
    for feld, quelle in ARENA_MASSE.items():
        pruefe(quelle in arena, "werte.json arena " + quelle)
        t = arena.get(quelle, {})
        if art in t:
            aus[feld] = t[art]
        for k, v in t.items():
            if k.startswith(art + ":"):
                je_kit.setdefault(k.split(":", 1)[1], {})[feld] = v
    if je_kit:
        aus["je_kit"] = je_kit
        aus["kit_wie"] = {k.split(":", 1)[1]: v for k, v in arena.get("kit_wie", {}).items() if k.startswith(art + ":")}
    if "fernangriff" in aus:
        aus["schussweite"] = arena.get("schussweite_je", {}).get(aus["fernangriff"])
    pruefe("reichweite_art" in arena, "werte.json arena reichweite_art")
    aus["reichweite_art"] = arena.get("reichweite_art", {}).get(art)
    aus["reichweite_offen"] = art in arena.get("reichweite_art_offen", []) or any(k.startswith(art + ":") for k in arena.get("reichweite_art_offen", []))
    aus["form_gemessen"] = art in arena.get("form_je_art", {}) or any(k.startswith(art + ":") for k in arena.get("form_je_art", {}))
    return aus


def laeden():
    """Wer was verkauft oder anbietet: geschichte.gd gespraech(), Zweig "<person>": (mit den dort gerufenen static func dieser Datei):
    shop(X) / shop_nur(X) mit Katalog.laden("Person") (161); dazu Dienste: shop(X, true) brauen, shop_nur nur Vorräte, tavern() Schenke,
    rest() Rast und Heilen, Knopf „reparatur“."""
    text = GESCHICHTE.read_text(encoding="utf-8")
    # 161 Schritt 1: Vorräte je Person aus dem Gegenstandskatalog „bezug“ (wie skripte/katalog.gd laden(): weg laden, ohne Platz)
    gg = json.loads((WURZEL / "tools/gegenstaende/gegenstaende.json").read_text(encoding="utf-8"))["gegenstaende"]
    listen = {wo: [g["id"] for g in gg if g.get("platz") is None and any(b.get("weg") == "laden" and b.get("wo") == wo
                                                                         for b in g.get("bezug") or [])]
              for wo in {b.get("wo") for g in gg for b in g.get("bezug") or [] if b.get("weg") == "laden"}}
    funcs = dict(re.findall(r"^static func ([a-z_]+)\(.*?$(.*?)(?=^static func |^func |\Z)", text, re.M | re.S))
    pruefe("gespraech" in funcs, "geschichte.gd gespraech()")
    aus = {}
    for person, block in re.findall(r'^\t\t"([a-z_]+)":\n(.*?)(?=^\t\t"[a-z_]+":|\Z)', funcs.get("gespraech", ""), re.M | re.S):
        block += "".join(funcs[f] for f in set(re.findall(r"\b([a-z_]+)\(k\b", block)) if f in funcs and f != "gespraech")
        e = {"waren": [], "dienste": []}
        for art, liste, zusatz in re.findall(r'(shop(?:_nur)?)\(Katalog\.laden\("([A-Za-z]+)"\)(, true)?', block):
            pruefe(liste in listen, "Katalog-Laden " + liste)
            e["waren"] += [d for d in listen.get(liste, []) if d not in e["waren"]]
            # ladenschirm.gd: ohne brauen und nur_vorraete zeigt der Laden auch wechselnde Ausrüstung (Laden.ware)
            for d, ja in (("brauen", zusatz), ("nur_vorraete", art == "shop_nur"), ("ausruestung", art == "shop" and not zusatz)):
                if ja and d not in e["dienste"]:
                    e["dienste"].append(d)
        for muster, d in ((r"\.tavern\(", "schenke"), (r"\.rest\(", "rast"), (r'"art": "reparatur"', "reparatur")):
            if re.search(muster, block) and d not in e["dienste"]:
                e["dienste"].append(d)
        if e["waren"] or e["dienste"]:
            aus[person] = e
    pruefe(aus, "geschichte.gd Läden je Person")
    return aus


def tierlaute():
    """Klänge der Dorftiere je Anlass: klang.gd TIERLAUT (fressen, anfang, ruf, held, schlaf, aufwachen)."""
    text = KLANG_GD.read_text(encoding="utf-8")
    m = re.search(r"^const TIERLAUT := \{(.*?)^\}", text, re.M | re.S)
    pruefe(m, "klang.gd TIERLAUT")
    aus = {}
    teile = re.split(r'^\t"([a-z_]+)": \{', m.group(1) if m else "", flags=re.M)
    for tier, block in zip(teile[1::2], teile[2::2]):
        anl = set(re.findall(r'"([a-z_]+)": \[', block))
        pruefe(anl <= {"fressen", "anfang", "ruf", "held", "schlaf", "aufwachen", "stehen", "nach_gehen", "winseln", "knurren"}, "klang.gd TIERLAUT bekannte Anlässe (%s)" % ", ".join(sorted(anl)))
        st = re.split(r'"(fressen|anfang|ruf|held|schlaf|aufwachen|stehen|nach_gehen|winseln|knurren)":', block)
        for anlass, rest in zip(st[1::2], st[2::2]):
            namen = list(dict.fromkeys(re.findall(r'\["([a-z_]+)"', rest)))
            pruefe(all(klangdateien(n) for n in namen), "Dateien zu TIERLAUT %s %s" % (tier, anlass))
            aus.setdefault(tier, {})[anlass] = [f for n in namen for f in klangdateien(n)]
    pruefe(aus, "klang.gd TIERLAUT je Tier")
    return aus


def katalog(figuren=None):
    """Figurenkatalog fürs Spiel: Gebiete in Reihenfolge der Karten, Reiter monster und leute (je Kennung)."""
    figuren = figuren if figuren is not None else sammeln()
    w = monsterwerte.fuelle(lade(WERTE))
    q = lade(QUELLE)
    karten = lade(KARTEN)["karten"]
    blatt = lade(BLATT)
    leute = lade(LEUTE)
    # Prüfer G 11.12.: fehlt eine Quelle, laut abbrechen statt still leer
    for ok, was in ((w.get("wirtschaft", {}).get("tiere_beruhigen", {}).get("arten"), "werte.json wirtschaft.tiere_beruhigen.arten"),
                    (q.get("beute"), "tools/figuren/figuren.json beute (161 Schritt 2)"),
                    (w.get("merkmale", {}).get("exemplar", {}).get("gruppen"), "werte.json merkmale.exemplar"),
                    (lade(KLANG).get("stimme") and lade(KLANG).get("monster_fx"), "kampfklang.json stimme, monster_fx"),
                    (lade(KARTEN).get("tagesablauf") and lade(KARTEN).get("taetigkeiten"), "karten.json tagesablauf, taetigkeiten"),
                    (all(isinstance(v, dict) and "sex" in v and "groesse" in v for k_, v in leute.items() if not k_.startswith("_")), "leute.json sex, groesse je Person")):
        pruefe(ok, was)
    zu = gebiet_von(blatt, karten)
    reihe = [k for k in karten if zu.get(k, k) == k]
    gebiete = [{"id": k, "de": karten[k]["name"]["de"], "en": karten[k]["name"]["en"]} for k in reihe]
    # wo jemand steht: Kennung -> Karten (karten.json „leute“; Bosse als „monster:<kennung>“)
    steht = {}
    for kn, kv in karten.items():
        for p in kv.get("leute") or []:
            a = p.get("aussehen", "")
            steht.setdefault(a[8:] if a.startswith("monster:") else p["id"], []).append(kn)
    fig = FIGUR.read_text(encoding="utf-8")
    auf = AUFRUF.read_text(encoding="utf-8")
    konst = gd_konstanten(MARS.read_text(encoding="utf-8"))
    konst.update(gd_konstanten(fig))
    aufst, art_von = aufstellungen(auf, konst)
    koerper_von = koerper_je_art(auf, fig, konst, aufst, art_von)
    kerbe_an = bool(w.get("kerbe", {}).get("an"))
    kerb_je, kerb_allein, springen = kerben_handlungen(w)
    m = re.search(r"^const WISSEN_GEGEN := \{(.*?)^\}", MARS.read_text(encoding="utf-8"), re.M | re.S)
    pruefe(m, "mars.gd WISSEN_GEGEN")
    wissen = {a: {"de": de, "en": en} for a, de, en in re.findall(r'"([a-z_]+)": \["([^"]+)", "([^"]+)"\]', m.group(1) if m else "")}
    rudel = w.get("merkmale", {}).get("rudel", {})
    begleiter = {}
    for g, a in (("RUDEL", "Jungwolf"), ("GRIMM", "Leibwache")):
        k_ = next((k for k, t_ in w["kennungen"].items() if not k.startswith("_") and t_.get("kartengruppe") == g), "dire_wolf" if g == "GRIMM" else "")
        if k_ and a in rudel:
            begleiter[k_] = {"art": a, **{x: v for x, v in rudel[a].items() if not x.startswith("_")}}
    for c, k_, feld in (("LEITWOLF", "wolf", "anfuehrer"), ("JUNGWOLF", "wolf", "name")):   # Namen im Rudelkampf (aufruf.gd)
        m = re.search(r'^const %s := \{"de": "([^"]+)", "en": "([^"]+)"' % c, auf, re.M)
        if m and k_ in begleiter:
            begleiter[k_][feld] = {"de": m.group(1), "en": m.group(2)}
    # Prüfer C 10.12.: manche Sonderregel in werte.json führt kein Spielcode aus; sonder_im_code sagt, ob der Code sie kennt
    spielcode = "\n".join(x.read_text(encoding="utf-8") for x in (WURZEL / "godot").rglob("*.gd") if "/tests/" not in str(x))
    monster = {}
    for f in figuren:
        k = f["kennung"]
        w_ = f["werte"]
        orte = [kn for kn in karten if any(a == k for z in ("tabelle", "nacht") for a, _ in (karten[kn].get("begegnungen") or {}).get(z) or [])]
        orte += [kn for kn in steht.get(k, []) if kn not in orte]
        geb = sorted({zu.get(o, o) for o in orte}, key=reihe.index)
        sw = w_.get("schwaeche") or {}
        mr = f["regeln"]
        koerper = koerper_von.get(k, k)
        name_art = w["kennungen"][k].get("art", "")
        grund = ["schuss", "anlegen"] if w_.get("art", "nah") != "nah" else ["schlag"]
        hand = list(kerb_je.get(name_art, []))
        hand += [] if name_art in kerb_allein else [x for x in grund if x not in hand]
        hand = hand if kerbe_an else f["handlungen"]
        if kerbe_an and name_art in springen:
            hand.append("anspringen")
        bt = q.get("beute", {}).get(k, {})     # 161 Schritt 2: Beute je Kennung aus der Handquelle
        e = {"name": {"de": f["de"], "en": f["en"]}, "gruppe": f["gruppe"], "gebiet": geb[0] if geb else "", "gebiete": geb,
             "einmalig": k in EINMALIG, "stufe": w_.get("stufe", 0), "leben": w_.get("leben", 0), "schutz": w_.get("ruestung", 0),
             "angriff": w_.get("angriff", 0), "abwehr": w_.get("abwehr", 0), "schaden": w_.get("schaden", 0), "kampfart": w_.get("art", ""),
             "schwaeche": [s for s, v in sw.items() if v > 1], "staerke": [s for s, v in sw.items() if 0 < v < 1],
             "immun": [s for s, v in sw.items() if v == 0], "immun_zustand": mr.get("immun", []), "sonder": mr.get("sonder", ""),
             "sonder_im_code": bool(mr.get("sonder")) and mr.get("sonder") != "NONE" and mr.get("sonder") in spielcode,
             "schadensart": mr.get("typ", ""), "vorsicht": wissen.get(k) or q.get("vorsicht", {}).get(k, {}),
             "beute": {x: bt.get(x, [] if x != "gold" else [0, 0]) for x in ("gold", "dinge", "einzelstueck", "zerlegen")},
             "handlungen": hand, "handlungen_aus": "kerbe.gd planen()" if kerbe_an else "werte.json absichten",
             "kartengruppe": f["kartengruppe"], "begleiter": begleiter.get(k, {}),
             "modell": {"koerper": koerper, "datei": "kampf/daten/%s-<fell>.bin" % koerper, "aussehen": felle_je_koerper(koerper, k, fig)},
             "stimme": f["stimme"], "klaenge": f["klaenge"],
             # Klangdateien je Anlass (daten/klang/sfx, Namen wie klang.gd) und Trefferklang (kampfklang.json monster_fx, fx_klang)
             "klangdateien": {a_: klangdateien(("idle_%s" if a_ == "idle" else "%s_" + a_) % f["stimme"]) if f["stimme"] else [] for a_ in ANLAESSE},
             "trefferklang": klangdateien(f["treffer"]) if f["treffer"] else [],
             # Bewegungen auf der Karte (werte.json „kennungen“ ruhe, sitz); die des Kampfs stehen erst nach dem Kampfbau fest (--modelle)
             "bewegungen_karte": f["ruhe"] + f["sitz"],
             # werte.json „monster“ (Denkweise, Rolle, Wachsamkeit …), „arena“ (Maße), „wirtschaft“ (beruhigen, zerlegen); Erfahrung
             # wie brs.gd erfahrung(): je_gegner_faktor × Stufe², Boss × boss_faktor, vor dem Stufenunterschied
             "verhalten": {x: w["monster"].get(name_art, {})[x] for x in VERHALTEN if x in w["monster"].get(name_art, {})},
             "masse": arena_masse(w.get("arena", {}), name_art),
             "beruhigbar": name_art in w.get("wirtschaft", {}).get("tiere_beruhigen", {}).get("arten", []),
             "erfahrung_basis": w["erfahrung"]["je_gegner_faktor"] * w_.get("stufe", 0) ** 2 * (w["erfahrung"]["boss_faktor"] if w_.get("boss") else 1),
             "stimme_tempo": lade(KLANG).get("stimme", {}).get(k, {}).get("tempo", 1.0),
             # Merkmale je Exemplar (werte.json merkmale.exemplar, 1411b A); Effekte (werte.json fx.monster, kampfklang.json monster_fx)
             "merkmale": {m_: ohne_notizen(v) for g_ in w.get("merkmale", {}).get("exemplar", {}).get("gruppen", {}).values()
                          if name_art in g_.get("arten", []) for m_, v in g_.get("merkmale", {}).items()},
             "fx": {**w.get("fx", {}).get("monster", {}).get(k, {}), "treffer": lade(KLANG).get("monster_fx", {}).get(k, "")}}
        h = q.get("hintergrund", {}).get(k)
        if h:
            e["hintergrund"] = h
        monster[k] = e
    pruefe(kerb_je and kerb_allein, "kerbe.gd planen() Züge je Art")
    pruefe(aufst and art_von, "aufruf.gd Aufstellungen")
    leer = [k for k, e in monster.items() if not e["modell"]["aussehen"] or not e["handlungen"]]
    pruefe(not leer, "Aussehen oder Handlungen für " + ", ".join(leer))
    # Eigenname wie bei den Leuten (Sokrates 10.12., 13:05 „die Regel gilt für alle“): Hauptmann Grak / Captain Grak -> Grak
    for e in monster.values():
        gleich = [x for x in e["name"]["de"].replace(",", "").split() if x in e["name"]["en"].replace(",", "").split()]
        e["sortname"] = gleich[0] if len(gleich) == 1 and gleich[0] not in (e["name"]["de"], ) else ""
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
                                          "stimme": stimme_person(leute.get(person))})
        e["klangdateien"] = klangdateien(e["stimme"]) if e["stimme"] else []
        e["kennungen"].append(i)
        if p.get("name") and not e["name"]:
            e["name"] = p["name"]
        if p.get("was") and not e["rolle"]:
            e["rolle"] = p["was"]
        for o in steht.get(i, []) + [p.get("karte", "")]:
            if o and o not in e["orte"]:
                e["orte"].append(o)
    erste = q.get("erste_begegnung", {})
    # Sokrates 11.12., 07:45: vorhandene Daten der Leute aus karten.json (Auftritt, Tagesablauf), leute.json (Körper, Kleidung,
    # Haltung) und geschichte.gd (Laden)
    kj = lade(KARTEN)
    laden = laeden()
    for p_, e in personen.items():
        auftritt = {}
        for kn, kv in karten.items():
            for pk in kv.get("leute") or []:
                if pk["id"] in e["kennungen"]:
                    auftritt[pk["id"]] = {"karte": kn, **{x: pk[x] for x in ("x", "y", "aussehen", "blick", "streifen", "runde") if x in pk}}
        e["auftritt"] = auftritt
        e["tagesablauf"] = {i: kj["tagesablauf"][i] for i in e["kennungen"] if i in kj.get("tagesablauf", {})}
        lj = leute.get(p_) if isinstance(leute.get(p_), dict) else {}
        fremd = set(lj) - set(KOERPER + KLEIDUNG + KAUFKOPF)
        pruefe(not fremd, "leute.json %s: unbekannte Schlüssel %s (in figuren.py KOERPER, KLEIDUNG oder KAUFKOPF einordnen)" % (p_, sorted(fremd)))
        e["koerper"] = {x: ohne_notizen(lj[x]) for x in KOERPER if x in lj}
        e["kleidung"] = {x: lj[x] for x in KLEIDUNG if x in lj}
        e["laden"] = laden.get(p_, {"waren": [], "dienste": []})
        # Tätigkeiten aus dem Tagesablauf (sechstes Feld, karten.json „taetigkeiten“)
        e["taetigkeiten"] = {t: ohne_notizen(kj["taetigkeiten"][t]) for plan in e["tagesablauf"].values() for z in plan
                             if len(z) > 5 and z[5] in kj.get("taetigkeiten", {}) for t in [z[5]]}
        e["modell_kauf"] = ohne_notizen({x: lj[x] for x in KAUFKOPF if x in lj})
        for feld in ("hintergrund", "besonderheiten"):     # Texte nur aus der Quelle (tools/figuren/figuren.json „leute“)
            if q.get("leute", {}).get(p_, {}).get(feld):
                e[feld] = q["leute"][p_][feld]
        geb = sorted({zu.get(o, o) for o in e["orte"]}, key=reihe.index)
        e["gebiet"], e["gebiete"] = erste.get(p_, geb[0] if geb else ""), geb
        # Sortieren nach dem Eigennamen (Sokrates 10.12., 13:05 „A Ja“): das Wort, das im deutschen und englischen Namen gleich
        # steht (Schwester Lyra / Sister Lyra -> Lyra); sonst der ganze Name
        de, en = e["name"].get("de", ""), e["name"].get("en", "")
        gleich = [x for x in de.split() if x in en.split()]
        e["sortname"] = gleich[0] if len(gleich) == 1 else ""
    return {"_quelle": "erzeugt von tools/figuren.py --katalog (4.4.2); nicht von Hand ändern, Quellen im Kopf des Werkzeugs",
            "gebiete": gebiete, "sicht_grad": w["arena"]["sicht_grad"],
            "beruhigen_rang_bis_tierstufe": w["wirtschaft"]["tiere_beruhigen"]["rang_bis_tierstufe"], "gruppen": q.get("gruppen", {}), "anzeige": {x: v for x, v in q.get("anzeige", {}).items() if not x.startswith("_")},
            "reiter": {"monster": monster, "leute": personen, "dorftiere": dorftiere(zu, reihe)},
            # 161 Schritt 4a: monster (je Art), kennungen, monsterregeln aus der Handquelle in der Form von werte.json; brs.gd lade() trägt sie ein
            "monsterwerte": monsterwerte.bloecke(q)}


def QUELLE_DATEN():
    return lade(QUELLE)


def dorftiere(zu, reihe):
    """Dorftiere (Chef 10.12., 12:59: „NPCs sind auch die Tiere“): aus der Handquelle „dorftiere“ (161 Schritt 3: Plätze, Pause,
    Anteil Fressen, Flucht); Hühner stehen an den Heuballen (leute.gd dorftiere()), ihre Karte steht nicht in den Daten. Rind ist in
    TIERPAUSE, aber nicht gestellt (Chef 28.10., 16:12: „die Kuh muss da unten weg“). Modell: daten/dorftiere/kauf_<tier>-<fell>.bin."""
    # 161 Schritt 3: Plätze, Pause, Fressen, Flucht aus der Handquelle „dorftiere“ (früher leute.gd DORFTIERE, TIERPAUSE, FLIEHEN)
    dt = {t: v for t, v in QUELLE_DATEN().get("dorftiere", {}).items() if not t.startswith("_")}
    pruefe(dt and all("pause" in v and "fressen" in v and "stellen" in v for v in dt.values()), "tools/figuren/figuren.json dorftiere pause, fressen, stellen")
    gestellt = {t: list(v["stellen"]) for t, v in dt.items() if v.get("stellen")}
    pause = {t: [v["pause"][0], v["pause"][1], v["fressen"]] for t, v in dt.items()}
    aus = {}
    for tier, (von, bis, fressen) in pause.items():
        if tier != "huhn" and tier not in gestellt:
            continue
        orte = gestellt.get(tier, [])
        if tier == "huhn":     # leute.gd dorftiere(): Hühner an jedem Heuballen (Zeichen „y“ der Karte)
            orte = [kn for kn, kv in lade(KARTEN)["karten"].items() if any("y" in z for z in kv.get("zeilen", []))]
        geb = sorted({zu.get(o, o) for o in orte}, key=reihe.index)
        modell = "figuren/gasthaus_katze" if tier == "katze" else ("dorftiere/kauf_%s" % tier)
        aussehen = ["rot"] if tier == "katze" else kauftier_felle().get(tier, [])
        aus[tier] = {"name": QUELLE_DATEN().get("dorftiere", {}).get(tier, {}).get("name", {}), "gebiet": geb[0] if geb else "", "gebiete": geb, "orte": orte, "modell": modell,
                     "aussehen": aussehen,
                     "pause": [von, bis], "fressen": fressen, "kampf": False, "klangdateien": tierlaute().get(tier, {}),
                     "flieht": bool(dt[tier].get("flieht", False)), "einzeln": bool(dt[tier].get("einzeln", False)),
                     "verhalten": dt[tier].get("verhalten", {}), "stellen": dt[tier].get("stellen", {})}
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
        for feld in ("hintergrund", "besonderheiten"):
            if feld not in e:
                aus.append("leute %s: ohne %s" % (k, feld))
    for k, e in kat["reiter"]["monster"].items():
        if not e["vorsicht"]:
            aus.append("monster %s: ohne Vorsicht" % k)
    an = kat.get("anzeige", {})
    m_ = kat["reiter"]["monster"].values()
    for art, werte in (("sonder", {e["sonder"] for e in m_ if e["sonder"] not in ("", "NONE")}), ("handlung", {h for e in m_ for h in e["handlungen"]}),
                       ("zustand", {z for e in m_ for z in e["immun_zustand"]}), ("gruppe", {e["gruppe"] for e in m_}),
                       ("fell", {f for e in list(m_) + list(kat["reiter"]["dorftiere"].values()) for f in (e["modell"]["aussehen"] if isinstance(e["modell"], dict) else e.get("aussehen", []))})):
        for w_ in sorted(werte - set(an.get(art, {}))):
            aus.append("anzeige %s %s: ohne Text" % (art, w_))
    for k, e in kat["reiter"]["dorftiere"].items():
        if not e["name"]:
            aus.append("dorftiere %s: ohne Namen" % k)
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
    text = seite(figuren, bool(modelle), monsterwerte.fuelle(lade(WERTE)))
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

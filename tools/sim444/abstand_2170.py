#!/usr/bin/env python3
"""2170 Stufe 1 (Abstände A, Chef 01.12., 11:42): aus der Messung godot/tests/abstand_2170.gd (Ausgabe abstand_2170_mess.txt)
die Zahlen für werte.json „arena“ und Rechnung 444 (glut2.py) alt gegen neu. Nur Werkzeug, kein Spielcode.

  python3 tools/sim444/abstand_2170.py [--kaempfe 300] [--schreibe]   # Markdown auf stdout; --schreibe trägt werte.json ein

Regeln der Rechnung (Vorschlag, Frage an Sokrates, nicht entschieden):
  - Schritt = Schritt des Helden aus dem Gang (Weg je Gehschleife / 2).
  - Reichweite der Art = Hauptangriff (Biss, Hauer oder Hieb): Spitze im Trefferbild vor der eigenen Vorderkante; ohne Kopf- oder
    Kieferknochen (Spinne, Egel) der Stand im Spiel beim Aufschlag (bite/hieb [0]) vor der Vorderkante; unter 0 zählt 0.
  - Feld alt in Metern = Median über die Arten von (Startlücke − Reichweite); K = Schritte je Feld (gerundet). Weg je Zug frei =
    frei alt × K Schritte, jede Kerbe für den Weg K Schritte (glut2.py opt „abstand“).
  - Start je Art = ⌈(Startlücke − Reichweite der Art) / Schritt⌉; der Held braucht ⌈(Reichweite Art − Reichweite Held) / Schritt⌉
    Schritte mehr, wenn seine Waffe kürzer ist.
"""
import json, math, os, random, re, statistics, sys
from decimal import Decimal, ROUND_HALF_UP

HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import sim
import handgemenge as hg
import glut2
import arena

MESS = os.path.join(HIER, "abstand_2170_mess.txt")
KAMPF_ART = {"RATS": "giant_rat", "WOLVES": "wolf", "GRIMM": "dire_wolf", "SPIDER": "giant_spider", "SCOUT": "goblin_archer",
             "GOBLINS": "goblin", "KOBOLDS": "kobold", "SHAMANS": "goblin_shaman", "BOARS": "boar", "CENTIPEDES": "giant_centipede",
             "LEECHES": "stirge", "SLUGS": "ochre_jelly", "BATS": "giant_bat", "SKELETONS": "skeleton", "WIEDERGAENGER3": "zombie",
             "GRABHUNDE": "ghoul", "KROGG": "bugbear", "GRAK": "hobgoblin_captain"}
HAUPT = ["Biss", "Hauer", "Hieb"]
# Waffe der Herkunft (werte.json herkuenfte) -> gemessene Waffe im Spiel (Hieb ohne Schild); Dolche und Faust nicht gemessen
WAFFE_MESS = {"Einhänder": "longsword", "Stumpfe Waffen": "quarterstaff", "Dolche": "dagger"}
ERSATZ = "quarterstaff"     # Faust (Bogen in der Hand) nicht gemessen; zählt nur ohne Fernaktion, nur für die Rechnung, Frage


def lies():
    m = {"kapsel": {}, "gang": {}, "angriff": {}, "start": {}, "fern": [], "zeilen": 0}
    for z in open(MESS, encoding="utf-8"):
        z = z.strip()
        if z.startswith("KAPSEL "):
            t = z.split()
            m["kapsel"][t[1]] = {"r": float(t[3]), "laenge": float(t[5]), "achse": t[7], "vorn": float(t[9])}
        elif z.startswith("GANG ") and "ohne" not in z:
            t = z.split()
            m["gang"][t[1]] = {"gehen": float(t[3]), "rennen": float(t[6]), "schritt": float(t[15])}
        elif z.startswith("START "):
            t = z.split()
            m["start"].setdefault(t[1], float(t[3]))
        elif z.startswith("FERN "):
            m["fern"].append(z[5:])
        elif z.startswith("ANGRIFF ") and "kein Nahangriff" not in z:
            t = z.split()
            art, hn = t[1], t[2]
            e = {}
            r = re.search(r"spitze (-?[\d.]+) reichweite (-?[\d.]+) \| weiteste", z)
            if r:
                e["treffer"] = float(r.group(2))
            r = re.search(r"weiteste (-?[\d.]+) bei ([\d.]+) s reichweite (-?[\d.]+)", z)
            if r:
                e["weiteste"] = float(r.group(3))
            r = re.search(r"reichweite_stand (-?[\d.]+)", z)
            if r:
                e["stand"] = float(r.group(1))
            m["angriff"].setdefault(art, {})[hn] = e
        else:
            continue
        m["zeilen"] += 1
    return m


def name(ken, key):
    """Messschlüssel -> Name: Kennung -> Art (kennungen, Figurenkatalog 161), Kit bleibt angehängt (Skelett:speer)."""
    base, _, kit = key.partition(":")
    return ken[base] + (":" + kit if kit else "") if base in ken else key


def zahlen(m, W):
    ken = {k: v["art"] for k, v in W["kennungen"].items() if isinstance(v, dict)}
    held = "held:FIGHTER:longsword"
    schritt = m["gang"][held]["schritt"]
    reich, quelle, je = {}, {}, {}
    for key in m["kapsel"]:
        if key.split(":")[0] not in ken:
            continue
        a = m["angriff"].get(key, {})
        hn = next((h for h in HAUPT if h in a), None)
        if hn is None:
            je[name(ken, key)] = (None, "kein Nahangriff")
            continue
        e = a[hn]
        je[name(ken, key)] = (e["treffer"], f"{hn} Trefferbild") if "treffer" in e else \
            (e["stand"], f"{hn} Stand beim Aufschlag (keine Kopfknochen)")
    for art in ken.values():
        kits = sorted(x for x in je if x == art or x.startswith(art + ":"))
        if len(kits) == 1:
            reich[art], quelle[art] = je[kits[0]]
        else:
            reich[art] = statistics.median(je[x][0] for x in kits)
            quelle[art] = "Median der Kits %s (%s)" % (", ".join(x.split(":")[1] for x in kits), je[kits[0]][1])
    start = {ken[KAMPF_ART[k]]: v for k, v in m["start"].items()}
    feld = statistics.median(max(0.0, start[a] - max(0.0, reich[a] or 0.0)) for a in start)
    k = max(1, round(feld / schritt))
    hw = {w: m["angriff"][key]["Hieb"]["treffer"] for w, key in
          {"longsword": "held:FIGHTER:longsword", "quarterstaff": "held:WIZARD:quarterstaff", "dagger": "held:ROGUE:dagger"}.items()}
    return {"schritt": schritt, "feld": feld, "k": k, "reich": reich, "quelle": quelle, "je": je, "start": start, "held_waffe": hw, "ken": ken}


def offene(m, Z):
    """Arten, deren Hauptwert fraglich ist: unter 0, ohne Spitze (nur Stand), oder Spitze im Trefferbild mehr als 0,3 m vor oder hinter
    der weitesten im ganzen Angriff (Trefferzeit trifft nicht die Spitze)."""
    out = {}
    for key in m["kapsel"]:
        if key.split(":")[0] not in Z["ken"]:
            continue
        nm = name(Z["ken"], key)
        r, q = Z["je"][nm]
        a = m["angriff"].get(key, {})
        hn = next((h for h in HAUPT if h in a), None)
        g = []
        if r is not None and r < 0:
            g.append(f"{r:.2f} m unter 0")
        if "Stand" in q:
            g.append("ohne Kopfknochen, nur Stand")
        if hn and "treffer" in a[hn] and a[hn]["weiteste"] - a[hn]["treffer"] > 0.3:
            g.append(f"weiteste {a[hn]['weiteste']:.2f} statt {a[hn]['treffer']:.2f} im Trefferbild")
        if g:
            out[nm] = ", ".join(g)
    return out


def abstand_opt(Z, H, waffe):
    rh = Z["held_waffe"][WAFFE_MESS.get(waffe, ERSATZ)]
    s = Z["schritt"]
    st, fe = {}, {}
    for art, r in Z["reich"].items():
        rg = max(0.0, r or 0.0)
        st[art] = math.ceil(max(0.0, Z["start"][art] - rg) / s - 1e-9)
        fe[art] = math.ceil(max(0.0, rg - max(0.0, rh)) / s - 1e-9)
    for nm, kp in (("Jungwolf", "Wolf"), ("Leibwache", "Wolf"), ("Rudel", "Wolf")):
        st[nm], fe[nm] = st[kp], fe[kp]
    return {"k": Z["k"], "start": st, "fehl": fe}


PAARE = os.path.join(HIER, "abstand_2170_paare.txt")
# Punktabstand der Zeilen: 0,25 bis 10 m in Schritten von 0,25 m (nur Prüfraster, keine Spielzahl)
RASTER = [0.25 * i for i in range(1, 41)]


def modelle(A):
    """Alle gemessenen Modelle (Held und Söldner je Klasse und Waffe, jede Art, jedes Kit) und die Arten mit Kits ohne Kit."""
    ks = list(A["kapsel_je_art"])
    return ks + sorted({k.split(":")[0] for k in ks if ":" in k and not k.startswith(("held:", "soeldner:"))})


def tempo_kerben(W, key):
    """Tempo und Kerben des Modells: Menschengestalt normal (Frage 2170 a: Gefährten mit dem Tempo des Helden; hier ohne Bogen
    des Helden normal), Kerben des Helden; Gegner nach werte.json kerbe tempo_gegner, Kerben gegner oder boss."""
    K = W["kerbe"]
    if key.startswith(("held:", "soeldner:")):
        return "normal", int(K["held"])
    art = key.split(":")[0]
    boss = bool(W["monster"].get(art, {}).get("boss", False))
    return K["tempo_gegner"].get(art, "normal"), int(K["boss" if boss else "gegner"])


def _fmt2(x: float) -> str:
    return str(Decimal(f"{x:.16f}").quantize(Decimal("0.01"), rounding=ROUND_HALF_UP))


def zeile(A, f, t, modus, tempo, kerben):
    """Eine Zeile je Paar und Sicht: [f] am Zug sieht [t]; modus aus (Kerben aus), an (Kerben an), gebunden."""
    r = arena.reichweite(A, f)
    w = arena.weg_schritte(A, tempo, kerben if modus == "an" else 0, modus == "gebunden")
    s = float(A["schritt_m"])
    vv = arena.kapsel(A, f)["vorn"] + arena.kapsel(A, t)["vorn"]
    if r is None:
        bis = "nah_bis – mittel_bis –"
    else:
        bis = f"nah_bis {_fmt2(r + vv)} mittel_bis {_fmt2(r + w * s + vv)}"
    wo = "".join(arena.wort(r, w, s, arena.luecke_gegenueber(A, f, t, d))[0] for d in RASTER)
    return f"PAAR {f} -> {t} | {modus} | R {'–' if r is None else f'{r:.2f}'} weg {w} | {bis} | {wo}"


def paare(W):
    A = W["arena"]
    ms = modelle(A)
    z = []
    for f in ms:
        tempo, kerben = tempo_kerben(W, f)
        for t in ms:
            if t != f:
                for modus in ("aus", "an", "gebunden"):
                    z.append(zeile(A, f, t, modus, tempo, kerben))
    return z


def main():
    import argparse
    p = argparse.ArgumentParser()
    p.add_argument("--kaempfe", type=int, default=300)
    p.add_argument("--laeufe", type=int, default=25)
    p.add_argument("--schreibe", action="store_true")
    p.add_argument("--paare", action="store_true", help="2170 Stufe 2: eine Zeile je Paar und Sicht nach arena.py, in abstand_2170_paare.txt")
    a = p.parse_args()
    W = sim.lade(os.path.join(HIER, "werte.json"))
    if a.paare:
        z = paare(W)
        open(PAARE, "w", encoding="utf-8", newline="\n").write("\n".join(z) + "\n")
        print(f"{len(z)} Zeilen in {os.path.relpath(PAARE)}")
        return
    H = sim.lade(os.path.join(HIER, "handgemenge.json"))
    m = lies()
    Z = zahlen(m, W)
    if a.schreibe:
        schreibe(m, Z, W)
    W["monster"]["Rudel"] = dict(W["monster"]["Wolf"], rudel="Jungwolf")
    glut2.GEGENWERT["Rudel"] = glut2.GEGENWERT["Wolf"]
    H["tempo_gegner"]["Rudel"] = H["tempo_gegner"]["Wolf"]
    rng = random.Random(1411)
    herk = list(sim.ohne_info(W["herkuenfte"]))
    arten = [v for v in Z["ken"].values()]
    faelle = list(glut2.FAELLE) + [(x, W["monster"][x]["stufe"]) for x in arten if x not in dict(glut2.FAELLE)]
    fb = {hk: sim.fortschritt_alle(W, hk, a.laeufe, rng, True)["fert_bei"] for hk in herk}
    held = {(hk, sf): hg.held_bei(W, hk, sf, fb[hk]) for hk in herk for _, sf in faelle}
    n = a.kaempfe
    roh = {}
    for hk in herk:
        for gg, sf in faelle:
            h = held[(hk, sf)]
            o_alt = {"politik": "schlag_haltung"}
            o_neu = {"politik": "schlag_haltung", "abstand": abstand_opt(Z, H, h.waffe)}
            roh[(hk, gg)] = (glut2.messe(W, H, h, gg, n, random.Random(2170), o_alt),
                             glut2.messe(W, H, h, gg, n, random.Random(2170), o_neu))
    ausgabe(m, Z, W, H, herk, faelle, roh, n)


def schreibe(m, Z, W):
    pfad = os.path.join(HIER, "werte.json")
    roh = open(pfad, encoding="utf-8").read()
    w = json.loads(roh)
    ar = w["arena"]
    q = "2170 Stufe 1: godot/tests/abstand_2170.gd mit Kaufmodellen, Ausgabe tools/sim444/abstand_2170_mess.txt (01.12.)"
    ar["_schritt_m"] = q + ", GANG held:FIGHTER:longsword „schritt“ (Weg je Gehschleife / 2). Als Regel offen: Frage 2170 (Schrittlänge)"
    ar["schritt_m"] = Z["schritt"]
    ar["_weg_je_zug_schritte"] = ("Rechnung tools/sim444/abstand_2170.py: Feld alt = Median (Startlücke − Reichweite) = %.2f m, "
                                  "K = %d Schritte je Feld; frei = werte.json kerbe frei × K; jede Kerbe für den Weg K Schritte. "
                                  "Vorschlag, Frage 2170 (Weg je Zug)" % (Z["feld"], Z["k"]))
    ar["weg_je_zug_schritte"] = {t: f * Z["k"] for t, f in w["kerbe"]["frei"].items()}
    ar["kerbe_weg_schritte"] = Z["k"]
    ar["_kapsel_je_art"] = q + ", KAPSEL: Halbmesser r, Länge, Achse (laengs, quer, kreis), Vorderkante vorn (m, vom Punkt der Figur)"
    ar["kapsel_je_art"] = {name(Z["ken"], k): v for k, v in m["kapsel"].items()}
    ar["_reichweite_je_angriff"] = (q + ", ANGRIFF: m vor der eigenen Vorderkante; treffer = Spitze im Trefferbild, weiteste = im "
                                    "ganzen Angriff, stand = Stand im Spiel beim Aufschlag (bite/hieb [0]); Held und Söldner je Klasse "
                                    "und Waffe; Bogen: Hieb mit Bogen in der Hand (kein Nahangriff). Hauptwert je Art: reichweite_art")
    ar["reichweite_je_angriff"] = {name(Z["ken"], k): v for k, v in m["angriff"].items()}
    offen = offene(m, Z)
    ar["_reichweite_art"] = ("Rechnung abstand_2170.py: Hauptangriff (Biss, Hauer, Hieb), Quelle je Art in reichweite_art_quelle; "
                             "OFFEN, Frage 2170 (f): welcher Wert gilt (Spitze im Trefferbild oder Stand im Spiel); fraglich: "
                             + "; ".join(f"{k} ({v})" for k, v in offen.items()))
    ar["reichweite_art_offen"] = sorted(offen)
    ar["reichweite_art"] = Z["reich"]
    ar["reichweite_art_quelle"] = Z["quelle"]
    ar["_gang_je_art"] = q + ", GANG: gehen und rennen in m/s (figur._mps)"
    ar["gang_je_art"] = {name(Z["ken"], k): {"gehen": v["gehen"], "rennen": v["rennen"]} for k, v in m["gang"].items()}
    ar["_startabstand"] = q + ", START: Lücke Kapsel zu Kapsel, nächstes Paar Held/Gegner zu Kampfbeginn (Probekampf, Seed 7)"
    ar["startabstand"] = {Z["ken"][KAMPF_ART[k]]: v for k, v in m["start"].items()}
    ar["_schussweite_je"] = ("2170: am Modell nicht messbar (FERN-Zeilen der Messung); ohne Regel null. Offen: Frage 2170 "
                             "(Schussweite Bogen, Kurzbogen des Spähers, Netz der Spinne, Stab des Schamanen, Funkenpfeil, Arkanpfeil)")
    ar["schussweite_je"] = {"shortbow": None, "goblin_archer": None, "giant_spider_netz": None, "goblin_shaman": None,
                            "Funkenpfeil": None, "Arkanpfeil": None}
    # nur den Block „arena“ ergänzen, die Form der übrigen Datei bleibt (eine Zeile je Schlüssel)
    alt = json.loads(roh)["arena"]
    neu = "".join(f",\n    {json.dumps(k, ensure_ascii=False)}: {json.dumps(v, ensure_ascii=False)}" for k, v in ar.items() if k not in alt)
    marke = '"rudel_besiegt": 0.5, "allein_leben": 0.25'
    assert roh.count(marke) == 1
    roh = roh.replace(marke, marke + neu)
    json.loads(roh)
    open(pfad, "w", encoding="utf-8").write(roh)


def ausgabe(m, Z, W, H, herk, faelle, roh, n):
    tg = H["tempo_gegner"]
    print("# 2170 Stufe 1: Abstände messen und rechnen\n")
    print(f"Ausgabe von `python3 tools/sim444/abstand_2170.py --kaempfe {n}` (Messung `godot/tests/abstand_2170.gd`, "
          f"{m["zeilen"]} Mess-Zeilen (KAPSEL, GANG, START, FERN, ANGRIFF) in `abstand_2170_mess.txt`). Politik S, je Zelle {n} Kämpfe, Seed 2170 alt wie neu.\n")
    print("## Zahlen\n")
    print(f"- Schritt {Z['schritt']:.2f} m (Held, Gehen); Feld alt {Z['feld']:.2f} m; K = {Z['k']} Schritte je Feld")
    print(f"- Weg je Zug frei: schnell {2 * Z['k']}, normal {Z['k']}, langsam 0 Schritte; je Kerbe {Z['k']} Schritte")
    print(f"- Held Hieb im Trefferbild: Langschwert {Z['held_waffe']['longsword']:.2f} m, Stab {Z['held_waffe']['quarterstaff']:.2f} m, "
          f"Dolch {Z['held_waffe']['dagger']:.2f} m (Faust nicht gemessen, nur ohne Fernaktion wie Stab)\n")
    print("| Art | Tempo | Kapsel r | Länge | Achse | Reichweite | Quelle | Start | Gehen m/s |")
    print("|---|---|---|---|---|---|---|---|---|")
    for key, kp in m["kapsel"].items():
        if key.split(":")[0] not in Z["ken"]:
            continue
        nm = name(Z["ken"], key)
        art = nm.split(":")[0]
        r, q = Z["je"][nm]
        print(f"| {nm} | {tg.get(art, '–')} | {kp['r']:.2f} | {kp['laenge']:.2f} | {kp['achse']} | "
              f"{'–' if r is None else f'{r:.2f}'} | {q} | {Z['start'][art]:.2f} | {m['gang'][key]['gehen']:.2f} |")
    print("\nReichweite je Art für die Rechnung (Kits: Median): " + ", ".join(
        f"{a} {'–' if r is None else f'{r:.2f}'}" for a, r in Z["reich"].items()))
    print("\nFraglich (in werte.json „reichweite_art_offen“, Frage 2170 f): " + "; ".join(f"{k}: {v}" for k, v in offene(m, Z).items()))
    print("\n## Lage zu Zugbeginn des Helden (neu, alle Herkünfte, Anteil nah / mittel / fern)\n")
    print("| Fall | nah | mittel | fern | Sieg alt | Sieg neu |")
    print("|---|---|---|---|---|---|")
    for gg, sf in faelle:
        nah = sum(roh[(hk, gg)][1]["lage_nah"] for hk in herk)
        mit = sum(roh[(hk, gg)][1]["lage_mittel"] for hk in herk)
        fe = sum(roh[(hk, gg)][1]["lage_fern"] for hk in herk)
        s = nah + mit + fe or 1
        qa = statistics.mean(roh[(hk, gg)][0]["quote"] for hk in herk)
        qn = statistics.mean(roh[(hk, gg)][1]["quote"] for hk in herk)
        print(f"| {gg} {sf} | {100 * nah / s:.0f} % | {100 * mit / s:.0f} % | {100 * fe / s:.0f} % | {100 * qa:.0f} % | {100 * qn:.0f} % |")
    print("\n## Sieg % alt / neu je Herkunft\n")
    print("| Fall | " + " | ".join(herk) + " |")
    print("|" + "---|" * (len(herk) + 1))
    for gg, sf in faelle:
        print(f"| {gg} {sf} | " + " | ".join(f"{100 * roh[(hk, gg)][0]['quote']:.0f}/{100 * roh[(hk, gg)][1]['quote']:.0f}" for hk in herk) + " |")
    print("\nNah, mittel, fern aus Sicht des Helden zu Beginn seines Zugs gegen sein Ziel: nah = 0 Schritte bis zur eigenen Reichweite, "
          "mittel = mit freiem Weg und aller Kerben außer einer erreichbar, sonst fern; Fernwaffe und Zauber zählen ohne Weg.")
    print("\n## Vergleich (nur Vergleich, keine Zahlenquelle)\n")
    print("D&D 5e, System Reference Document 5.1 (Wizards of the Coast, CC BY 4.0, Januar 2023), „Movement and Position“ und "
          "„Weapons“: Weg je Zug als Tempo in Fuß (Mensch 30 ft = 6 Felder zu 5 ft), Nahreichweite 5 ft, Waffen mit „Reach“ 10 ft, "
          "Fernwaffen mit zwei Weiten (Kurzbogen 80/320 ft, Langbogen 150/600 ft), dazu Nachteil im Nahkampf. Dort ist der Weg je Zug "
          "das Sechsfache der Nahreichweite; hier (Schritt %.2f m, normal %d Schritte frei = %.2f m, Langschwert %.2f m) etwa das %.1f-Fache."
          % (Z["schritt"], Z["k"], Z["k"] * Z["schritt"], Z["held_waffe"]["longsword"], Z["k"] * Z["schritt"] / Z["held_waffe"]["longsword"]))


if __name__ == "__main__":
    main()

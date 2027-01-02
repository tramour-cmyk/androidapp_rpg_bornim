#!/usr/bin/env python3
"""Gegenstandskatalog (458): prueft tools/gegenstaende/gegenstaende.json und erzeugt docs/LISTE-GEGENSTAENDE.md.

    python3 tools/gegenstaende.py            # pruefen und Uebersicht neu schreiben
    python3 tools/gegenstaende.py --pruefen  # nur pruefen (Exit 1 bei Fehlern oder veralteter Uebersicht)
    python3 tools/gegenstaende.py --daten    # nur die Daten pruefen, nicht die Seite (Bau, 1385: die Seite liegt auf main)

Die Datendatei ist die einzige Quelle: das Spiel liest sie (458.2 kopiert sie im Bau nach godot/daten/),
die Uebersicht wird nie von Hand geschrieben. Wer fuellt: Jerry Stufe, Preis, Zustand, Beute (458.2, aus 444);
Tom Netz, Material, Zeichen, Modell, Laeden (458.3, aus 455.2); Homer Name und Text (458.4).
"""
import json
import re
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
DATEI = WURZEL / "tools/gegenstaende/gegenstaende.json"
LISTE = WURZEL / "docs/LISTE-GEGENSTAENDE.md"

# Spalten: Name -> (Pflicht, Erklaerung). null heisst: noch nicht festgelegt (zaehlt als offen).
AUFBAU = {
    "id": (True, "feste Kennung, klein mit Unterstrich, nie aendern (Spielstaende)"),
    "name": (True, "{de, en}"),
    "art": (True, "eine aus ARTEN"),
    "gruppe": (False, "nur Waffen: Waffengruppe des BRS (werte.json „waffen“), liest BrsHeld.WAFFE_GRUPPE (161 Schritt 1)"),
    "kampftasche": (False, "im Kampf aus der Tasche (161 Schritt 1, früher werte.json kampftasche und spiel.gd KAMPF_TASCHE): {folge, art trinken/werfen/licht, heilt_zustaende, regel = Eintrag in werte.json kampftraenke}"),
    "ding": (False, "Ding im Beutel (161 Schritt 1, früher texte.json dinge und sprache.gd DINGE): {folge, art POTION/BOMB/KEY/…, seltenheit, kurz, heilt_leiden}; Name und Text aus name/text"),
    "form": (False, "Ausrüstung als Grundform des BRS (161 Schritt 1, früher held.json grundformen und grundform_reihe): {folge, geschlecht, slot, art, gewicht, schadensart, finesse, fern, zweihaendig, fokus, vielseitig, reichweite, schaden, ruestung; wuerfe = Zahl im Kampf bei Waffen, die man wirft (Bündel), nach einem Sieg alle wieder da, nach Niederlage oder Flucht fehlen die geworfenen; beute: false = nicht in zufälliger Beute; zusatz = feste Zusatzeigenschaften [[Kennung, Wert]], die jedes Stück hat (beute.gd mit_fest)}; Name aus name, Preis/Stufe aus preis/stufe"),
    "wirkung": (False, "Kurzzeile der Wirkung im Laden {de, en}, {0} = Zahl aus den Regeln (161 Schritt 1, früher ladenschirm.gd KURZ)"),
    "tragart": (False, "wie die Waffe unterwegs getragen wird: stab, schulter, bogen, armbrust; Fokus in der linken Hand: buch, symbol (161 Schritt 1, früher tragen.gd ARTEN)"),
    "platz": (False, "eine aus PLAETZE oder null (nicht anlegbar)"),
    "grip_l_lokal": (False, "nur Waffen, die der Held beidhändig führt: Griffpunkt der linken Hand [x, y, z] in m ab der rechten Faust, y zur Spitze (K1-037, K1-038); Haltung, Gang und Hiebe für alle gemeinsam in werte.json zweihand_haltung"),
    "stufe": (False, "Heldenstufe ab der erhaeltlich (BRS); null = offen"),
    "preis": (False, "Grundpreis in Gold (BRS, vor Ruf); 0 = unverkaeuflich; null = offen"),
    "netz": (False, "Modellnetz (455), z. B. Datei im Kaufrepo"),
    "teil": (False, "431h Stufe 2: Teile im Kleiderschrank (held_klassen.py SCHRANK_TEILE), Liste; leer = das Teil der eigenen Tracht (1569)"),
    "cape_schnitt": (False, "K1-031: nur Umhänge: Schnitt aus godot/daten/umhang.json „schnitte“ (reise, soeldner, dieb, asche); ohne = der heutige Umhang"),
    "cape_textur": (False, "K1-031: nur Umhänge: Stoff, wenn er vom Schnitt abweicht (Name des Bilds godot/daten/<name>.bild)"),
    "material": (False, "Material des Netzes (455); bei Sammelgut und Nahrung die Stoffart fuer die Last (werte.json tragkraft last_stoff, 2.9)"),
    "zeichen": (False, "Zeichnung/Tusche des Netzes (455)"),
    "modell": (False, "Quelle und Lizenz des Modells (LISTE-BESTAND.md)"),
    "bezug": (True, "Liste von {weg, wo?, rezept?, gold?, immer?}; weg aus WEGE; gold = Lohn des Herstellers; immer: true = Ausrüstung liegt in jeder Ware (beute.gd ladenware)"),
    "last": (False, "2.9: Last dieses Stuecks, nur wenn sie vom Grundwert seiner Art abweicht (werte.json tragkraft)"),
    "zustand": (False, "true = nutzt sich ab (Abnutzung, Reparatur); null = offen"),
    "text": (False, "{de, en}, ein Satz (Homer)"),
    "grundform": (False, "bei Einzelstuecken: id der Grundform"),
    "einzel": (False, "bei Einzelstuecken: Werte nach dem BRS {seltenheit, guete, zusatz} (161 Schritt 1, frueher werte.json gegenstaende.einzelstuecke)"),
    "alt": (False, "Werte der alten Fassung (SRD), gelten nicht; Hilfe beim Uebertragen, faellt mit Stufe 6"),
}
ARTEN = {
    "waffe": "Waffen", "schild": "Schilde", "ruestung": "Rüstung", "schmuck": "Schmuck", "fokus": "Zauberfokus",
    "licht": "Licht", "einzelstueck": "Einzelstücke", "trank": "Tränke", "wurf": "Wurfgeschosse", "munition": "Munition",
    "nahrung": "Nahrung", "rohstoff": "Rohstoffe", "werkzeug": "Werkzeug", "handlung": "Handlungsgegenstände",
}
PLAETZE = {"kopf", "oberkoerper", "arme", "beine", "umhang", "hals", "finger", "haupthand", "nebenhand", "beide_haende"}
WEGE = {
    "laden": "Laden", "beute": "Beute", "herstellen": "Herstellen", "sammeln": "Sammeln",
    "fund": "Fund", "handlung": "Handlung", "zerlegen": "Zerlegen",
}


def lade():
    return json.loads(DATEI.read_text(encoding="utf-8"))["gegenstaende"]


def pruefe(gg):
    fehler, ids = [], set()
    for i, g in enumerate(gg):
        wo = g.get("id", f"Zeile {i}")
        for k in g:
            if k not in AUFBAU:
                fehler.append(f"{wo}: unbekannte Spalte {k}")
        for k, (pflicht, _) in AUFBAU.items():
            if pflicht and not g.get(k) and k != "bezug":
                fehler.append(f"{wo}: {k} fehlt")
        if g.get("id") in ids:
            fehler.append(f"{wo}: doppelt")
        ids.add(g.get("id"))
        if g.get("art") not in ARTEN:
            fehler.append(f"{wo}: Art {g.get('art')} unbekannt")
        gl = g.get("grip_l_lokal")
        if gl is not None and (g.get("platz") != "beide_haende" or not isinstance(gl, list) or len(gl) != 3):
            fehler.append(f"{wo}: grip_l_lokal nur bei Waffen für beide Hände, drei Zahlen")
        if g.get("platz") not in PLAETZE | {None}:
            fehler.append(f"{wo}: Platz {g.get('platz')} unbekannt")
        n = g.get("name") or {}
        if not (n.get("de") and n.get("en")):
            fehler.append(f"{wo}: Name DE/EN unvollständig")
        if not isinstance(g.get("bezug"), list):
            fehler.append(f"{wo}: bezug ist keine Liste")
        for b in g.get("bezug") or []:
            if b.get("weg") not in WEGE:
                fehler.append(f"{wo}: Bezugsweg {b.get('weg')} unbekannt")
            for z in (b.get("rezept") or {}):
                if z not in {x.get("id") for x in gg}:
                    fehler.append(f"{wo}: Zutat {z} nicht im Katalog")
        if g.get("grundform") and g["grundform"] not in {x.get("id") for x in gg}:
            fehler.append(f"{wo}: Grundform {g['grundform']} nicht im Katalog")
    # 161 Schritt 1: Reihenfolgen eindeutig (sonst unbestimmte Folge im Spiel)
    for feld in ("ding", "form", "kampftasche"):
        folgen = [g[feld].get("folge") for g in gg if isinstance(g.get(feld), dict)]
        if None in folgen or len(set(folgen)) != len(folgen):
            fehler.append(f"Feld {feld}: folge fehlt oder doppelt")
    # 161 Schritt 1: Rezepte je Hersteller in eindeutiger Folge (Katalog.rezepte)
    rz = {}
    for g in gg:
        for bz in g.get("bezug") or []:
            if bz.get("weg") == "herstellen" and bz.get("rezept") and bz.get("folge") is not None:
                rz.setdefault(bz.get("wo"), []).append(bz["folge"])
    for wo, fo in rz.items():
        if len(set(fo)) != len(fo):
            fehler.append(f"Rezepte {wo}: folge doppelt")
    # 161 Schritt 1: Inhalt der neuen Felder gegen die Regeln (werte.json waffen, kampftraenke)
    w = json.loads((WURZEL / "tools" / "sim444" / "werte.json").read_text(encoding="utf-8"))
    for g in gg:
        if g.get("gruppe") is not None and g["gruppe"] not in w.get("waffen", {}):
            fehler.append(f"{g.get('id')}: Gruppe {g['gruppe']} nicht in werte.json waffen")
        erlaubt = w["gegenstaende"]["erlaubt"].get((g.get("form") or {}).get("slot"), [])
        for z in (g.get("form") or {}).get("zusatz", []):
            if len(z) != 2 or z[0] not in erlaubt or not isinstance(z[1], int) or z[1] < 1:
                fehler.append(f"{g.get('id')}: fester Zusatz {z} nicht in werte.json gegenstaende erlaubt oder ohne ganze Zahl")
        r = (g.get("kampftasche") or {}).get("regel")
        if r is not None and r not in w.get("kampftraenke", {}):
            fehler.append(f"{g.get('id')}: Kampftaschenregel {r} nicht in werte.json kampftraenke")
    # 161 Schritt 1: Mess- und Regeldateien nennen nur Kennungen des Katalogs
    for datei, kennungen in _fremde_kennungen():
        for k in kennungen:
            if k not in ids:
                fehler.append(f"{datei}: Kennung {k} nicht im Katalog")
    fehler += bau(gg)
    return fehler


# Chef 27.12. („Figurenkatalog, Gegenständekatalog ist das Maß aller Dinge. … das muss alles an einer Stelle zentral stehen.“):
# Waffen, Schilde und ihre Einzelstücke ohne Modellnetz, die bis zu ihrem Anschluss fehlen dürfen: Kennung -> Grund
BAU_AUSNAHMEN = {
    "greataxe_grak": "Einzelstück mit Grundform Großaxt (greataxe): Netz greataxe-grak kennt waffen.py, godot.yml legt es aber weder in die Welt- (dinge=) noch in die Kampf-Bauliste (for w in …); im Spiel lädt der Held über die Grundform greataxe.bin",
}


# Was die Blender-Baulisten in godot.yml außer den Katalognetzen bauen dürfen, je mit Grund (keine Katalogzeile, weil der Spieler es
# nicht bekommt). Die Listen selbst bleiben in godot.yml stehen und werden hier in beide Richtungen geprüft, nicht erzeugt: Der Text
# des Schritts geht in die Kennung des Bau-Caches ein (tools/godot/kauf_cache.py _liste_eingaben), der Katalog nicht; eine erzeugte
# Liste ließe den Cache nach einer Katalogänderung alt.
BAU_ZUSATZ = {
    "scimitar-rost": "Goblinwaffe", "handaxe-rost": "Goblinwaffe", "dagger-rost": "Goblinwaffe", "spear-rost": "Goblinwaffe",
    "round_shield-grob": "Goblinschild", "staff-schamane": "Stab des Goblinschamanen", "dagger-kobold": "Koboldwaffe",
    "quiver": "Köcher auf dem Rücken (Garrick, 643), kein Gegenstand",
}


def _kennung(netz):
    """Kennung eines Netzes „<werkzeug> <kennung>“: der Rest hinter dem ersten Leerzeichen, ohne Rand (wie eigenbau_waffe.py kennungen)."""
    return netz.split(" ", 1)[1].strip()


def bau(gg):
    """Katalog gegen Bau: was der Katalog als Netz nennt, baut der Bau auch (Fund 27.12.: elf Waffen im Katalog, nicht im Bau)."""
    fehler = []
    nach_id = {g.get("id"): g for g in gg}
    eigenbau = json.loads((WURZEL / "tools/gegenstaende/eigenbau_waffen.json").read_text(encoding="utf-8")).get("dateien", {})
    kinds = set(re.findall(r"'([a-z_\-]+)':\s*build_", (WURZEL / "tools/blender348/waffen.py").read_text(encoding="utf-8")))
    yml = (WURZEL / ".github/workflows/godot.yml").read_text(encoding="utf-8")
    kampf = set()
    for zeile in re.findall(r"for w in ([^;]+); do cp \$OUT/\$w\.glb \$D/\$w\.bin", yml):
        kampf |= set(zeile.split())
    welt = set()
    for zeile in re.findall(r'dinge="\$dinge ([^"$]+)"', yml):
        welt |= set(zeile.split())
    # der Schritt „Leute bauen“ baut dazu, was die Leute tragen (leute.json traegt), über dieselbe Schleife
    leute = json.loads((WURZEL / "tools/blender348/v3/leute.json").read_text(encoding="utf-8"))
    welt |= {v["traegt"] for k, v in leute.items() if k != "_liesmich" and isinstance(v, dict) and v.get("traegt")}
    if not kampf or not welt:
        fehler.append("godot.yml: Bauliste für Kampf („for w in …“) oder Welt (dinge=…) nicht gefunden")
    if "eigenbau_waffe.py godot/daten/waffen godot/kampf/daten" not in yml:
        fehler.append("godot.yml: Aufruf von eigenbau_waffe.py (Welt und Kampf) nicht gefunden")
    genannt, blender = set(), set()
    for g in gg:
        form = nach_id.get(g.get("grundform"), g)
        handplatz = form.get("platz") in ("haupthand", "nebenhand", "beide_haende") or (form.get("form") or {}).get("slot") in ("MAIN_HAND", "OFF_HAND")
        if form.get("art") not in ("waffe", "schild", "fokus") and not (handplatz and form.get("art") != "licht"):
            continue
        k, netz = g.get("id"), g.get("netz")
        hier = []
        if not netz:
            hier.append(f"{k}: ohne Modellnetz (netz leer), im Kampf bleibt die Hand leer")
        elif isinstance(netz, str) and netz.startswith("eigenbau_waffe.py "):
            n = _kennung(netz)
            genannt.add(n)
            if n not in eigenbau:
                hier.append(f"{k}: Netz „{netz}“ hat keine Datei in eigenbau_waffen.json dateien")
            if not g.get("grundform") and n != k:
                hier.append(f"{k}: Grundform-Netz „{netz}“ baut „{n}.bin“, Godot lädt aber „{k}.bin“")
        elif isinstance(netz, str) and netz.startswith("waffen.py "):
            n = _kennung(netz)
            if n not in kinds:
                hier.append(f"{k}: Netz „{netz}“ kennt waffen.py nicht (KINDS)")
            if n not in kampf:
                hier.append(f"{k}: Netz „{netz}“ fehlt in der Kampf-Bauliste (godot.yml „for w in …“)")
            if n not in welt:
                hier.append(f"{k}: Netz „{netz}“ fehlt in der Welt-Bauliste (godot.yml dinge=…)")
            if not g.get("grundform") and n != k:
                hier.append(f"{k}: Grundform-Netz „{netz}“ baut „{n}.bin“, Godot lädt aber „{k}.bin“")
            if not hier:
                blender.add(n)
        else:
            hier.append(f"{k}: Modellnetz „{netz}“ baut kein Modell (weder waffen.py noch eigenbau_waffe.py)")
        if k not in BAU_AUSNAHMEN:
            fehler += hier
        elif not hier:
            fehler.append(f"Ausnahme {k} überholt (BAU_AUSNAHMEN in tools/gegenstaende.py): streichen")
    quelle = WURZEL / json.loads((WURZEL / "tools/gegenstaende/eigenbau_waffen.json").read_text(encoding="utf-8")).get("quelle", "")
    for k, e in eigenbau.items():
        if not (quelle / str(e.get("datei", ""))).is_file():
            fehler.append(f"eigenbau_waffen.json: Datei {e.get('datei')} für {k} fehlt in {quelle.relative_to(WURZEL).as_posix()}")
    for k in eigenbau:
        if k not in genannt and k not in BAU_AUSNAHMEN:
            fehler.append(f"eigenbau_waffen.json: Datei für {k}, aber keine Katalogzeile nennt sie als Netz und keine Ausnahme nennt den Grund")
    # Gegenrichtung: die Bauserver-Listen bauen nichts, was weder der Katalog noch BAU_ZUSATZ nennt
    for name, liste in (("Kampf", kampf), ("Welt", welt)):
        for n in sorted(liste - blender - set(BAU_ZUSATZ)):
            fehler.append(f"godot.yml {name}-Bauliste: {n} steht in keiner Katalogzeile als Netz „waffen.py {n}“ und nicht in BAU_ZUSATZ")
    for n in sorted(set(BAU_ZUSATZ) - kampf - welt):
        fehler.append(f"BAU_ZUSATZ {n} steht in keiner Bauliste (tools/gegenstaende.py): streichen")
    for n in sorted((kampf | welt) - kinds):
        fehler.append(f"godot.yml Bauliste: {n} kennt waffen.py nicht (KINDS)")
    for k in BAU_AUSNAHMEN:
        if k not in nach_id:
            fehler.append(f"Ausnahme {k} nicht im Katalog (BAU_AUSNAHMEN in tools/gegenstaende.py): streichen")
    return fehler


def _fremde_kennungen():
    regeln = WURZEL / "godot" / "regeln"
    halt = json.loads((regeln / "halt.json").read_text(encoding="utf-8"))
    klinge = json.loads((regeln / "klinge.json").read_text(encoding="utf-8"))
    return [("godot/regeln/halt.json", [k for k in halt if not k.startswith("_")]),
            ("godot/regeln/klinge.json", list(klinge.get("waffen", [])) + list(klinge.get("schilde", [])))]


def zelle(v):
    return "–" if v in (None, "", []) else str(v).replace("|", "/")


def bezug_text(b, namen=None):
    t = WEGE[b["weg"]]
    if b.get("wo"):
        t += f" {b['wo']}"
    if b.get("rezept"):
        t += " (" + ", ".join(f"{n}× {(namen or {}).get(z, z)}" for z, n in b["rezept"].items()) + (f", {b['gold']} Gold" if b.get("gold") else "") + ")"
    return t


def offen(g):
    return [k for k in ("stufe", "preis", "netz", "modell", "zustand", "text") if g.get(k) is None
            and not (k in ("netz", "modell") and g["art"] in ("trank", "wurf", "munition", "nahrung", "rohstoff", "handlung"))
            and not (k == "zustand" and g["art"] not in ("waffe", "schild", "ruestung", "werkzeug", "einzelstueck"))]


def guete_zeile():
    """Güte (Chef 29.12., 14:12: „Haben wir jetzt unsere Qualität auch drin?“): gehört zum einzelnen Fundstück, darum oben statt je
    Gegenstand; Zahlen aus werte.json, Namen und Deckel wie beute.gd"""
    b = json.loads((WURZEL / "tools" / "sim444" / "werte.json").read_text(encoding="utf-8"))["gegenstaende"]
    zahl = lambda x: f"{x:g}".replace(".", ",")
    stufen = "; ".join(f"{n}: Wirkung × {zahl(f)}, Preis × {zahl(p)}"
                       for n, f, p in zip(b["guete"], b["guete_faktor"], b["guete_preis"]))
    return (f"**Güte** (je Fundstück, nicht je Gegenstand): {stufen}. Händler verkaufen {b['guete'][0]}; in Kapitel 1 bringt "
            f"gewöhnliche Beute höchstens {b['guete_decke_kapitel1']}. Einzelstücke haben ihre feste Güte.")


def erzeuge(gg):
    z = ["# Gegenstände (erzeugt, nicht von Hand ändern)", "",
         "Aus `tools/gegenstaende/gegenstaende.json` mit `python3 tools/gegenstaende.py` (458). Ändern nur in der "
         "Datendatei, dann das Werkzeug laufen lassen und beides committen. Werte „alt“ stammen aus der alten "
         "Fassung (SRD) und gelten nicht für das Bornimer Rollenspielsystem; „–“ heißt noch offen. Wer füllt: Jerry "
         "Stufe, Preis, Zustand, Beute (458.2); Tom Netz, Modell, Läden (458.3); Homer Namen und Texte (458.4).", ""]
    namen = {g["id"]: g["name"]["de"] for g in gg}
    fertig = sum(1 for g in gg if not offen(g))
    z += [f"**Stand:** {len(gg)} Gegenstände, davon {fertig} vollständig; "
          + ", ".join(f"{ARTEN[a]} {sum(1 for g in gg if g['art'] == a)}" for a in ARTEN if any(g['art'] == a for g in gg))
          + ".", "", guete_zeile(), "", "## Nach Art", ""]
    for a, titel in ARTEN.items():
        teil = [g for g in gg if g["art"] == a]
        if not teil:
            continue
        z += [f"### {titel} ({len(teil)})", "",
              "| Kennung | Name | Platz | Stufe | Preis | Modell | Bezug | offen |", "|---|---|---|---|---|---|---|---|"]
        for g in teil:
            alt = g.get("alt") or {}
            stufe = zelle(g.get("stufe")) if g.get("stufe") is not None else f"– (alt {zelle(alt.get('stufe'))})"
            preis = zelle(g.get("preis")) if g.get("preis") is not None else f"– (alt {zelle(alt.get('preis'))})"
            name = g["name"]["de"] + (f" ({g['grundform']})" if g.get("grundform") else "")
            z.append(f"| `{g['id']}` | {name} | {zelle(g.get('platz'))} | {stufe} | {preis} | {zelle(g.get('modell'))} | "
                     f"{zelle('; '.join(bezug_text(b, namen) for b in g['bezug']))} | {zelle(', '.join(offen(g)))} |")
        z.append("")
    z += ["## Nach Bezugsweg", ""]
    for w, titel in WEGE.items():
        orte = {}
        for g in gg:
            for b in g["bezug"]:
                if b["weg"] == w:
                    orte.setdefault(b.get("wo") or "–", []).append(g["name"]["de"])
        if not orte:
            continue
        z += [f"### {titel}", ""]
        for wo, namen in orte.items():
            z.append(f"- **{wo}:** {', '.join(namen)}" if wo != "–" else f"- {', '.join(namen)}")
        z.append("")
    z += ["## Spalten der Datendatei", "", "| Spalte | Pflicht | Bedeutung |", "|---|---|---|"]
    z += [f"| `{k}` | {'ja' if p else 'nein'} | {e} |" for k, (p, e) in AUFBAU.items()]
    z += ["", f"Arten: {', '.join(ARTEN)}. Plätze: {', '.join(sorted(PLAETZE))}. Bezugswege: {', '.join(WEGE)}.", ""]
    return "\n".join(z)


def main():
    gg = lade()
    fehler = pruefe(gg)
    for f in fehler:
        print("Fehler:", f)
    if "--daten" in sys.argv:
        print(f"gegenstaende: {len(gg)} Gegenstände, {len(fehler)} Fehler")
        return 1 if fehler else 0
    text = erzeuge(gg)
    if "--pruefen" in sys.argv:
        alt = LISTE.read_text(encoding="utf-8") if LISTE.exists() else ""
        if alt != text:
            print("Übersicht veraltet: python3 tools/gegenstaende.py")
            return 1
        return 1 if fehler else 0
    if fehler:
        return 1
    LISTE.write_text(text, encoding="utf-8", newline="\n")
    print(f"{LISTE.relative_to(WURZEL)}: {len(gg)} Gegenstände")
    return 0


if __name__ == "__main__":
    sys.exit(main())

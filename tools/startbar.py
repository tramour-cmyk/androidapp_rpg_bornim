#!/usr/bin/env python3
"""Startbares je Rolle (166) aus der einen Vorgangsliste `docs/LISTE-VORGAENGE.md` (275.2, Chef 07.11., 21:5x).

Aufruf: python3 tools/startbar.py [--alle] [--stand] [--md] [--loesen] [--liegt] [--leichen [TAGE]] [--urteile [STUNDEN]]   (--urteile: Chefurteile der letzten Stunden gegen die Zeile, 1192; --liegt: startbares Muss je Rolle nach Pause, 891; --leichen: Funde 1188 je Besitzer)   (Ford ruft es in jedem Lauf, LISTE-BETRIEB.md Schritt 1 und 4)
Eine Tabelle, je Vorgang eine Zeile: Nr. · Titel · Besitzer · Kl. · Stand · wartet auf · Zweig · Build · Bereich · Kosten.
Reihenfolge der Zeilen eines Besitzers = Vorrang. Vorräte `ARBEIT-*.md` haben keine Tabelle mehr, nur Übergabe, Pause und „Zu <Nr>“.
Je Rolle: oberstes startbares Muss und oberste startbare Kür (Kl. „M?“ zählt als Kür), dazu, warum andere Zeilen nicht startbar sind
(--alle: jede Zeile); --stand: „offen n, Muss m, startbar s, gesperrt g“. „Pause bis <Zeit>“ oben im Vorrat sperrt die Rolle; „Halt nur für <Nr>, …“ oder eine Pause ohne Datum mit Nummern nur diese Zeilen, eine Pause ohne Datum und Nummern nur die Kür (1246).
Stand = ein Wort der Liste WORTE, dahinter nach Komma oder Doppelpunkt höchstens ein kurzer Zusatz; gerechnet wird nur mit dem Wort.
**Automatik A „wartet auf“** (275.2): Feld mit Nummern, Rollen, Daten (TT.MM.[ HH:MM]) oder „Chef[ <Dateinummer>]“, mit Komma getrennt; „Chef Gespräch“ (1236) löst der Archiveintrag „- **<Nr>, Chef Gespräch …“.
Erfüllt: Nummer erledigt (für die Sperre auch gebaut oder zu testen, 190.1; geschrieben wird nur bei erledigt, D80.3); Datum vorbei;
Chefsache-Datei weg; t<Build> mit Archiveintrag.
Eine Rolle erfüllt sich nie von selbst: die Zeile erscheint bei dieser Rolle als ihre Arbeit (Klasse der wartenden Zeile), bis die Rolle
das Feld mit `vorgang.py warte <Nr> –` leert. Jeder Lauf zeigt erfüllte Felder als „GELÖST“; mit --loesen (lauf.py --sperre) schreibt
er sie: erfüllte Teile fallen weg, ist das Feld leer und das Wort wartet, Chef, ruht oder Dauer, wird die Zeile „startbar, gelöst …“.
Muss durch Wartende (190.3, 162): wartet eine Muss-Zeile auf Nummer X, zählt X als Muss (Ausgabe „↑ Muss: <Rolle> wartet“).
Zeilen mit „wiederholt“ im Titel stehen vor allem anderen, nur die „jetzt“-Zeilen davor (620.1 A).
Ab 6 gebauten oder zu testenden Muss eines Teams (ohne Sammelbuild) sperrt neues Muss bis zum Test, aber nur, wenn es sich mit
Ungetestetem überschneidet (Nummer, Titelwort wie Ort oder Figur, geänderte Datei; 779, Chef 09.11., 17:30); frei bleiben wiederholt,
„jetzt“, Rückläufer mit Build und Angefangenes (620.1 B, Chef 08.11., 10:55/10:57; ein Rückläufer ist ein Fund, den der Chef
zum zweiten Mal meldet, also „wiederholt“ nach 620.1 A; Angefangenes ist kein neues Muss; 729).
Wächter 424: eine sonst startbare Zeile, die Regeln des alten Systems nennt, ruht. Exit 1 bei unlesbaren oder ungültigen Zeilen.
Laufende Sitzungen kennt das Werkzeug nicht; die liest Ford aus list_sessions.
"""
import os, re, sys, datetime, subprocess
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bereiche  # 651: feste Liste der Bereiche

DOCS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs")
ROLLEN = [("ARBEIT-KREATIV.md", "Homer"), ("ARBEIT-TEAM-TOM.md", "Tom"), ("ARBEIT-TEAM-JERRY.md", "Jerry"), ("ARBEIT-TEAM-SPIKE.md", "Spike"),
          ("ARBEIT-PROJEKT.md", "Perikles"), ("ARBEIT-PRUEFUNG.md", "Diogenes"), ("ARBEIT-BERATUNG.md", "Sokrates")]
VORRAT = {r: d for d, r in ROLLEN}
VORRAT["Ford"] = "ARBEIT-BETRIEB.md"
BESITZER = [r for _, r in ROLLEN] + ["Ford", "Ideen"]  # „Ideen“: Ideenspeicher, wird nie gestartet (LISTE-IDEEN.md)
WARTE_ROLLEN = [r for _, r in ROLLEN] + ["Ford"]
FERTIG = re.compile(r"erledigt|auf main|getestet|gebaut|zu testen", re.I)
ROLLEN_NAMEN = r"(?:Homer|Tom|Jerry|Spike|Tuffy|Perikles|Diogenes|Sokrates|Ford(?: 2)?|Chef)"  # 394: Spike, Tuffy
JETZT = datetime.datetime.now()
LISTE = "LISTE-VORGAENGE.md"
SPALTEN = ["Nr.", "Titel", "Besitzer", "Kl.", "Stand", "wartet auf", "Zweig", "Build", "Bereich", "Kosten"]
KOPF = "| " + " | ".join(SPALTEN) + " |"
# Wortliste 275 (Chef 27.10., 15:09: festes Wort); Reihenfolge = vom offensten zum geschlossensten
WORTE = ["in Arbeit", "startbar", "offen", "nach Meilenstein", "wartet", "Chef", "Dauer", "ruht", "gebaut", "zu testen", "aufgeteilt", "Idee", "erledigt"]
SONDER = ("Pflege",)  # 340.3: Zeilen des Werkzeugs, je Besitzer eine (Spiegel fiel mit 340, 1871 Stilllegung C)
CHEF_ORDNER = ("entscheiden", "ansehen", "billigen", "tun")

def blank(t):
    """Stand ohne Markdown-Zeichen am Anfang."""
    return re.sub(r"^[\s*`_]+", "", re.sub(r"\*\*|`", "", t)).strip()

def lesen(name):
    if not name: return ""  # 1893: Profil ohne Vorrat
    p = os.path.join(DOCS, name)
    return open(p, encoding="utf-8").read() if name and os.path.isfile(p) else ""  # Homer 1264: Besitzer ohne Vorrat („Ideen“) gab docs/

def liste_merken(docs=None):
    """275 Stufe 2: nach jedem Schreiben eines Werkzeugs den Inhalt von LISTE-VORGAENGE.md merken (git hash-object, höchstens 200,
    in <git-common-dir>/bornim-liste-ok); die Commit-Prüfung warnt bei einem Stand, den kein Werkzeug geschrieben hat. Fehler still."""
    try:
        import subprocess
        d = docs or DOCS
        h = subprocess.run(["git", "-C", d, "hash-object", LISTE], capture_output=True, text=True).stdout.strip()
        g = subprocess.run(["git", "-C", d, "rev-parse", "--git-common-dir"], capture_output=True, text=True).stdout.strip()
        if not h or not g: return
        f = os.path.join(d, g, "bornim-liste-ok") if not os.path.isabs(g) else os.path.join(g, "bornim-liste-ok")
        alt = open(f).read().split() if os.path.exists(f) else []
        open(f, "w").write("\n".join((alt + [h])[-200:]) + "\n")
    except Exception:
        pass

# ---------------------------------------------------------------- Tabelle lesen

def zeilen(inhalt, unles=None):
    """Tabellenzeilen (Nr, Kl, Thema, Rest) einer Tabelle im alten Vorratsformat „| Nr. | Kl. | … |“ (für Abschnitte, die noch so aussehen,
    z. B. Prüflisten); die Vorgänge selbst stehen nur in der Liste (zeilen_liste)."""
    aus = []
    for z in inhalt.splitlines():
        if not z.startswith("| "): continue
        t = [x.strip() for x in z.split("|")][1:-1]
        if not t or t[0] in ("Nr.", "Nr") or set(t[0]) <= set("-: "): continue
        if len(t) < 4 or t[1] not in ("M", "K", "M?", "–", "-"):
            if unles is not None: unles.append(t[0])
            continue
        aus.append((t[0], t[1], t[2], " | ".join(t[3:])))
    return aus

def zellen(z):
    return [x.strip() for x in z.split("|")][1:-1]

def tabellen(text):
    """Alle Markdown-Tabellen eines Textes: [(Kopf, [(Zeilennummer, Zellen)])]."""
    aus, kopf, zs = [], None, []
    L = text.split("\n")
    for i, z in enumerate(L):
        if z.startswith("|"):
            t = zellen(z)
            if kopf is None:
                if i + 1 < len(L) and re.match(r"^\|[\s:|-]+\|\s*$", L[i + 1]): kopf = t
                continue
            if set("".join(t)) <= set("-: "): continue
            zs.append((i, t))
        else:
            if kopf is not None: aus.append((kopf, zs))
            kopf, zs = None, []
    if kopf is not None: aus.append((kopf, zs))
    return aus

SCHLUESSEL = {"Nr.": "nr", "Nr": "nr", "Titel": "titel", "Vorgang": "titel", "Besitzer": "besitzer", "Vorrat": "besitzer", "Kl.": "kl",
              "Stand": "stand", "wartet auf": "warte", "Zweig": "zweig", "Build": "build", "Bereich": "bereich", "Kosten": "kosten"}
SCHLUESSEL.update({"Block": "block", "Bezug": "bezug", "*Stand*": "stand", "*Sitzung*": "sitzung", "*Runde*": "runde", "*Kosten*": "kosten"})

# 1893 (1727, Umschalt-Commit 1871): Leser und Schreiber der umgestellten Liste (Muster docs/entwurf/1727-muster/LISTE-VORGAENGE.md,
# tools/umstellung1727/umstellen.py). Kopf ohne Besitzer und Build: Besitzer = Fachprofil des Blocks (chefsache/themenbloecke.md),
# Build aus der Vorgangsdatei („- Build:“ unter „## Herkunft“); Kl. „Eilt“ zählt als Muss mit d["eilt"] (Vorrang wie „jetzt“).
# Rechenfelder (*Stand* …) kursiv; Stand schreibt bis zum Auftragsrechner weiter vorgang.py. Alte Liste liest und schreibt alles wie bisher.
SPALTEN_NEU = ["Nr.", "Titel", "Block", "Bereich", "Kl.", "wartet auf", "Bezug", "Zweig", "*Stand*", "*Sitzung*", "*Runde*", "*Kosten*"]
KOPF_NEU = "| " + " | ".join(SPALTEN_NEU) + " |"
BUERO = ["Disponent", "Arbeitsplaner", "Prüfer", "Tester"]  # wartet auf: Ford → Disponent, Perikles → Arbeitsplaner, Diogenes → Prüfer
NEU = None  # Kopf der zuletzt gelesenen Liste: True neu, False alt

def themenbloecke(docs=None):
    """(Block → Fachprofil, Bereich → Block, Vorgang → Block); Block ohne Fachprofil („–“, Marktstart) → „Arbeitsplaner“ (verteilt)."""
    try: t = open(os.path.join(docs or DOCS, "chefsache", "themenbloecke.md"), encoding="utf-8").read()
    except OSError: t = ""
    profil, nach_bereich, nach_nr = {"9": "Arbeitsplaner"}, {"G Regeln": "10"}, {}
    for z in t.splitlines():
        if not re.match(r"\| \d+ \|", z): continue
        c = [x.strip() for x in z.strip().strip("|").split(" | ")]
        if len(c) < 7: continue
        profil[c[0]] = c[2] if c[2] not in ("", "–", "-") else "Arbeitsplaner"
        for b in re.split(r",\s*", c[5]):
            if b and b != "–": nach_bereich[b] = c[0]
        for n in re.split(r",\s*", c[6]):
            if n and n != "–": nach_nr[n] = c[0]
    return profil, nach_bereich, nach_nr

# 2066 (Chef 27.11., 22:03 „Ja, nicht Jahr.“, 22:08 „Systemkritisch passt … wenn ich halt sage, das ist jetzt zu erledigen“): Stufen
# 1 Krit (systemkritisch: Fehler hält Spiel oder Betrieb an), 2 Jetzt (nur Sokrates, mit Wortlaut des Chefs in der Vorgangsdatei),
# 3 Eilt, 4 Muss, 5 Kür; „Fund des Chefs“ ist keine eigene Stufe mehr. Jede Folge (lauf.py Start, Aufträge, Büro, ordnen, --rolle) ruft rang().
STUFEN = ("Krit", "Jetzt", "Eilt", "M", "K")
VORRANG_KL = ("Krit", "Jetzt", "Eilt")  # Kl. der Liste; gelesen als Muss mit d["eilt"], die Kl. selbst in d["stufe"]

class UnbekannteKlasse(ValueError):
    """2066: Kl. außerhalb von STUFEN, M?, – (laut statt still einordnen)."""

def stufe_von(d):
    """2066: Stufe einer Zeile (dict wie vorgangsliste): 1 Krit, 2 Jetzt, 3 Eilt, 4 Muss (M? 4.5), 5 Kür (auch „–“), 6 nach dem
    Meilenstein (Kl. „N“ oder Stand „nach …“); unbekannte Kl. → UnbekannteKlasse."""
    kl = (d.get("kl") or "").strip()
    v = kl if kl in VORRANG_KL else (d.get("stufe") if d.get("stufe") in VORRANG_KL else "Eilt") if d.get("eilt") else None
    if v: return STUFEN.index(v) + 1
    if kl == "N" or (d.get("stand") or "").startswith("nach"): return 6
    if kl in STUFEN: return STUFEN.index(kl) + 1
    if kl == "M?": return 4.5
    if kl in ("–", "-"): return 5
    raise UnbekannteKlasse("Klasse „%s“ von %s unbekannt (%s, M?, –; 2066)" % (kl, d.get("nr") or "?", ", ".join(STUFEN)))

def blockfolge(docs=None):
    """2066: Blocknummern in Zeilenfolge von chefsache/themenbloecke.md (Reihenfolge legt der Chef fest)."""
    try: t = open(os.path.join(docs or DOCS, "chefsache", "themenbloecke.md"), encoding="utf-8").read()
    except OSError: t = ""
    return [z.split("|")[1].strip() for z in t.splitlines() if re.match(r"\| \d+ \|", z)]

def rang(d, docs=None, folge=None):
    """2066: DER Schlüssel jeder Folge: (Stufe, Blockrang); Block aus d["block"] oder block_von, Block außerhalb der Datei (9) zuletzt.
    Gleichstand löst der Rufer (Zeilenfolge, Eingang, Liegezeit). folge: blockfolge(docs), wenn schon gelesen."""
    folge = blockfolge(docs) if folge is None else folge
    b = (d.get("block") or "").strip() or block_von(d.get("nr") or "", d.get("bereich"), docs)
    return (stufe_von(d), folge.index(b) if b in folge else len(folge))

def block_von(nr, bereich, docs=None):
    """Block eines Vorgangs wie umstellen.py: Vorgangsnummer (auch Unternummer 458.3 → 458), sonst Bereich, sonst 9 „Übriges“."""
    _, nach_bereich, nach_nr = themenbloecke(docs)
    n = nr or ""
    while n:
        if n in nach_nr: return nach_nr[n]
        n = n.rsplit(".", 1)[0] if "." in n else re.sub(r"[a-z]+$", "", n) if re.search(r"[a-z]$", n) else ""
    return nach_bereich.get((bereich or "").strip(), "9")

def profile(docs=None):
    """Alle Besitzer der neuen Liste: Fachprofile der Themenblöcke, dann Büro."""
    aus = []
    for p in list(themenbloecke(docs)[0].values()) + BUERO:
        if p not in aus: aus.append(p)
    return aus

for _p in profile():
    if _p not in BESITZER: BESITZER.append(_p)
    if _p not in WARTE_ROLLEN: WARTE_ROLLEN.append(_p)

def build_aus_datei(nr, docs=None):
    """Build aus „- Build: <n>“ der Vorgangsdatei (Herkunft der Umstellung, danach vorgang.py build), sonst „–“."""
    try: t = open(os.path.join(docs or DOCS, "vorgang", "%s.md" % nr), encoding="utf-8").read()
    except OSError: return "–"
    m = re.findall(r"(?m)^- Build: (.+)$", t)
    return m[-1].strip() if m else "–"

def besitzer_reihe():
    """[(Vorratsdatei, Besitzer)] für Schleifen je Besitzer: alte Liste ROLLEN, neue Liste je Profil ohne Vorrat (1893)."""
    if NEU is None: vorgangsliste()
    return [(None, p) for p in profile()] if NEU else ROLLEN

def kursiv_weg(x):
    x = (x or "").strip()
    return x[1:-1].strip() if len(x) >= 2 and x[0] == "*" and x[-1] == "*" and not x.startswith("**") else x

def tafel_zeilen(text):
    """Zeilen aller Vorgangstabellen eines Textes als dict mit den Schlüsseln aus SCHLUESSEL (nr, titel, besitzer, kl, stand, bereich,
    kosten, …), Spalten über den Kopf: liest die Liste mit Feldern (275.2) und das alte Format (Archiv, Git-Stände vor 275.2) gleich."""
    aus = []
    for kopf, zs in tabellen(text):
        if not ("Nr." in kopf and ("Stand" in kopf or "*Stand*" in kopf)): continue
        idx = {SCHLUESSEL[k]: n for n, k in enumerate(kopf) if k in SCHLUESSEL}
        for _, t in zs:
            if len(t) < len(kopf): continue
            aus.append({k: t[n] for k, n in idx.items()})
    return aus

def wort_von(stand):
    """Erstes Wort der Wortliste am Anfang des Stands (längstes zuerst), sonst None."""
    b = blank(stand)
    for w in sorted(WORTE, key=len, reverse=True):
        if b == w or b.startswith(w) and not b[len(w):len(w) + 1].isalnum(): return w
    return None

def zusatz_von(stand):
    w = wort_von(stand)
    return blank(stand)[len(w):].lstrip(" ,:;–-").strip() if w else ""

def vorgangsliste(text=None):
    """Zeilen der Vorgangsliste als dict (nr, titel, besitzer, kl, stand, wort, zusatz, warte [Liste], zweig, build, bereich, kosten,
    zeile, i). Liest die erste Tabelle mit Spalte „Besitzer“ und „wartet auf“."""
    global NEU
    text = lesen(LISTE) if text is None else text
    for kopf, zs in tabellen(text):
        if "wartet auf" not in kopf or not ("Besitzer" in kopf or "Block" in kopf): continue
        neu = "Besitzer" not in kopf
        NEU = neu
        idx = {SCHLUESSEL.get(k, k): n for n, k in enumerate(kopf)}
        aus = []
        L = text.split("\n")
        profil = themenbloecke()[0] if neu else {}
        for i, t in zs:
            d = {k: (t[n] if n < len(t) else "") for k, n in idx.items()}
            if neu:  # 1893
                for k in ("stand", "sitzung", "runde", "kosten"): d[k] = kursiv_weg(d.get(k, ""))
                d["besitzer"] = profil.get(d.get("block", ""), "Arbeitsplaner")
                d["besitzer"] = next((r for k, r in ROUTINE_BESITZER.items() if k in d.get("titel", "")), d["besitzer"])  # 2019
                d["eilt"] = d.get("kl") in VORRANG_KL  # 2066: Krit und Jetzt vor Eilt, alle drei zählen als Muss
                if d["eilt"]: d["stufe"] = d["kl"]; d["kl"] = "M"
                d["build"] = build_aus_datei(d.get("nr", ""))
            d["zeile"] = L[i]; d["i"] = i; d["spalten"] = len(t)
            d["wort"] = wort_von(d.get("stand", "")); d["zusatz"] = zusatz_von(d.get("stand", ""))
            w = d.get("warte", "").strip()
            d["warte"] = [] if w in ("", "–", "-") else [x.strip() for x in w.split(",") if x.strip()]
            aus.append(d)
        return aus
    return []

def zeile_text(d, neu=None):
    """dict → Tabellenzeile im Format KOPF (alte Liste) bzw. KOPF_NEU (1893: Kopf der zuletzt gelesenen Liste, sonst neu=True/False)."""
    w = ", ".join(d.get("warte") or []) or "–"
    if (NEU if neu is None else neu):
        kl = d.get("kl", "")
        if kl in VORRANG_KL: pass
        elif d.get("eilt"): kl = d.get("stufe") if d.get("stufe") in VORRANG_KL else "Eilt"  # 2066
        block = d.get("block") or block_von(d.get("nr", ""), d.get("bereich", ""))
        bz = d.get("bezug") or "–"
        werte = [d.get("nr", ""), d.get("titel", ""), block, d.get("bereich", ""), kl, w, bz, d.get("zweig") or "–"]
        rech = ["*%s*" % (str(d.get(k) or ("0" if k == "runde" else "–")).replace("*", "")) for k in ("stand", "sitzung", "runde", "kosten")]
        return "| " + " | ".join(str(x).replace("|", "/").replace("\n", " ").strip() for x in werte + rech) + " |"
    werte = [d.get("nr", ""), d.get("titel", ""), d.get("besitzer", ""), d.get("kl", ""), d.get("stand", ""), w,
             d.get("zweig") or "–", d.get("build") or "–", d.get("bereich", ""), d.get("kosten") or "–"]
    return "| " + " | ".join(str(x).replace("|", "/").replace("\n", " ").strip() for x in werte) + " |"

_LISTE = None
# 719 A (Chef 09.11., 11:26): jeder Wochentermin legt sich an seinem Tag selbst als Muss beim Besitzer an; Ford startet ihn wie jeden Vorgang.
# lauf.py --sperre legt an (vorgang.neu), ersetzt WOCHENSTART; erledigt setzt der Besitzer. Neue Termine nur hier eintragen. Ab 10.11. (09.11. lief von Hand).
WOCHENTERMINE = [  # (Wochentag 0 = Mo, ab Stunde, Besitzer, Name, Bereich)
    # 1871 Stilllegung C: „Perikles Wochenziel“, „Haken-Frage (720)“ (VA „Wochenziel fällt weg“ 19.11., 17:44) und die Rollenspiegel
    # je Rolle (VA „340 Rollenspiegel und 621 A Probelauf fallen“ 19.11., 10:53) fallen
    (0, 8, "Diogenes", "Wochenzählung (Kennzahlen, Wochentermine gelaufen, Teilhaken 720)", "Q QM"),
    (6, 9, "Homer", "Ideenspeicher", "B Abläufe"),
]

# 1766 (1727, L-T5, L-T7; routine-rundblick.md „Auslöser“, routine-wochenzaehlung.md), erst mit tools/1727-SCHARF:
# Starter der Routinen über dieselbe Mechanik. Sechstes Feld „nach“: legt sich erst an, wenn der Wochentermin dieses Namens vom selben
# Tag erledigt ist (im Archiv der Liste); der Rundblick liest die neue Spalte der Wochenzählung (Vorschlag routine-rundblick.md „Tag und Stunde“).
WOCHENTERMINE_1727 = [
    (0, 8, "Sokrates", "Rundblick (Routine, Auftrag docs/entwurf/1727-muster/routine-rundblick.md Teil A)", "B Abläufe", "Wochenzählung"),
    # 1907 (Chef 22.11., 09:55; Gesamtbild 4.3 G:451, L-O15): Ideenspeicher urteilt Sokrates einmal die Woche über lauf.py statt Homer
    # (Stunde nur frühester Start; lauf.rundblick_zeilen startet, sobald frei); ersetzt den Wochentermin „Ideenspeicher“ (WEG_1727)
    (6, 9, "Sokrates", "Ideenlauf (Routine, Auftrag docs/entwurf/1727-muster/routine-ideenlauf.md Teil A)", "B Abläufe", None),
]
WEG_1727 = {"Ideenspeicher"}  # 1907: alte Wochentermine, die scharf durch WOCHENTERMINE_1727 ersetzt sind
ERSETZT_1727 = {"Wochenzählung (Kennzahlen, Wochentermine gelaufen, Teilhaken 720)":
                "Wochenzählung (Routine, Auftrag docs/entwurf/1727-muster/routine-wochenzaehlung.md)"}

# 2019 (Alter Ego 24.11., 12:33): der Wochentermin trägt die Rolle der Routine, nicht den Blockbesitzer aus dem Bereich (2018: Q QM → Werkzeug,
# darum Laufsperre); lauf.rundblick_zeilen startet ihn als Routine
ROUTINE_BESITZER = {"Wochenzählung (Routine": "Wochenzählung"}

def scharf_1727():
    return os.path.isfile(os.path.join(os.path.dirname(os.path.abspath(__file__)), "1727-SCHARF"))

def nach_erledigt(titel, archiv):
    """1793: Zeile mit diesem Titelanfang steht im Archiv oder in der Liste mit Stand „erledigt“."""
    if titel in archiv: return True
    return any(d["titel"].startswith(titel) and d["wort"] == "erledigt" for d in zeilen_liste())

def nach_ausgefallen(jetzt, scharf=None):
    """1793: Wochentermine mit „nach“, deren Nachholfrist (Termintag und Folgetag) vorbei ist, ohne dass sie angelegt wurden:
    [(Titel ohne Datum, Termintag TT.MM., nach)] für eine Warnung (lauf.py), nur am Tag nach der Frist."""
    jetzt = jetzt.replace(tzinfo=None)
    scharf = scharf_1727() if scharf is None else scharf
    if not scharf: return []
    archiv = lesen("LISTE-VORGAENGE-ARCHIV.md"); da = lesen(LISTE) + archiv; aus = []
    for wt, h, wer, name, ber, nach in WOCHENTERMINE_1727:
        if not nach: continue  # 1907: ohne „nach“ kein Nachholen, nichts auszufallen
        for zurueck in (2,):  # nur am Tag nach der Frist, sonst jeder Lauf eine Woche lang
            t = jetzt - datetime.timedelta(days=zurueck)
            if t.weekday() != wt or t.date() < datetime.date(2026, 11, 23): continue
            tg = t.strftime("%d.%m.")
            if ("Wochentermin %s: %s" % (tg, name)) not in da: aus.append((name, tg, nach))
    return aus

def wochentermine_faellig(jetzt, scharf=None):
    """719: [(Titel, Bereich, Besitzer)] heute fällig und noch ohne Zeile in Liste oder Archiv."""
    jetzt = jetzt.replace(tzinfo=None)  # 1372: lauf.py gibt Berliner Zeit mit Zone, startbar rechnet ohne (Absturz am ersten Montag 08:00 von urteil_faellig)
    tag = jetzt.strftime("%d.%m.")
    archiv = lesen("LISTE-VORGAENGE-ARCHIV.md")
    da = lesen(LISTE) + archiv
    scharf = scharf_1727() if scharf is None else scharf
    termine = [(wt, h, wer, ERSETZT_1727.get(name, name) if scharf else name, ber, None) for wt, h, wer, name, ber in WOCHENTERMINE
               if not (scharf and name in WEG_1727)]
    termine += WOCHENTERMINE_1727 if scharf else []
    aus = []
    for wt, h, wer, name, ber, nach in termine:
        if jetzt.date() < datetime.date(2026, 11, 10): continue
        if not nach:
            if jetzt.weekday() == wt and jetzt.hour >= h and ("Wochentermin %s: %s" % (tag, name)) not in da:
                aus.append(("Wochentermin %s: %s (719)" % (tag, name), ber, wer))
            continue
        # 1793 (Sokrates, Nachprüfung 22:30): mit „nach“ am Tag selbst und am Folgetag nachholen, unter dem Datum des Termintags;
        # „nach“ gilt als erledigt, sobald die Zeile im Archiv steht oder in der Liste „erledigt“ trägt (vor dem Aufräumen)
        for zurueck in (0, 1):
            t = jetzt - datetime.timedelta(days=zurueck)
            if t.weekday() != wt or (zurueck == 0 and jetzt.hour < h): continue
            tg = t.strftime("%d.%m.")
            if ("Wochentermin %s: %s" % (tg, name)) in da: continue
            if nach_erledigt("Wochentermin %s: %s" % (tg, nach), archiv): aus.append(("Wochentermin %s: %s (719)" % (tg, name), ber, wer))
    return aus + urteil_faellig(jetzt, da)  # 1189: Leichenprüfung alle 48 h legt lauf.leichenpruefung_anlegen an

# 1188 (Sokrates zu 1186, Chef 13.11., 16:28 „prüf nochmal alle Vorräte“, 16:44 „warum gibt es da so viele Leichen?“): Zeilen
# veralten still (99 ruhte seit 17.10. überholt; Chefurteil nie nachgezogen, Arbeit unter Unternummern erledigt, Richtungswechsel).
# Montags ab 8 Uhr legt lauf.py --sperre je Besitzer eine Zeile an, die ihm einmal zum Urteil vorlegt: Mütter, deren Unternummern alle
# erledigt sind, und Zeilen jeder Klasse ohne Bewegung seit URTEIL_TAGE: je Nummer gilt (neuer Termin im Feld „wartet auf“) oder
# schließen. Jedes Urteil ändert die Zeile, damit beginnen die Tage neu.
URTEIL_TAGE = 14
URTEIL_MAX = 15  # Nummern je Zeile (Titel höchstens 400 Zeichen); der Rest kommt am nächsten Montag
SAMMEL = 25  # Commits, die mehr Zeilen der Liste ändern (Wochenziel, Klassen, Umschaltung), sind keine Bewegung der Zeile
RUHIG = (None, "in Arbeit", "Dauer", "Idee", "erledigt", "aufgeteilt")  # wird nicht vorgelegt

def _vorlegbar(d, jetzt):
    """1188: offene Zeile, die ein Urteil braucht: nicht in Arbeit oder fertig, nicht Ideen (Homer sonntags), nicht Pflege,
    kein Datum in der Zukunft im Feld „wartet auf“ (schon geurteilt). „gebaut“ und „zu testen“ nur ohne Build (Sokrates 16:55: (d)
    gebaut außerhalb von Bereich B, „greift“ schließt nur B, 866, 896; (e) „zu testen“ ohne Build schließt keiner, 1079, 1122);
    mit Build wartet die Zeile auf den Test (test_vorbei, wenn er im Archiv steht)."""
    if d["besitzer"] == "Ideen" or d["nr"] in SONDER or d["wort"] in RUHIG: return False
    if d["wort"] in ("gebaut", "zu testen") and str(d.get("build") or "").strip().isdigit(): return False
    return not any(art(w) == "datum" and datum_von(w) > jetzt for w in d.get("warte") or [])

def ohne_bewegung(zs=None, jetzt=None):
    """1188: [(Tage, dict)] vorlegbare Zeilen jeder Klasse ohne Bewegung seit URTEIL_TAGE, älteste zuerst. Bewegung = letzte
    Änderung der Zeile nach git blame -M (verschobene Zeilen zählen nicht), ohne Sammel-Commits."""
    jetzt = jetzt or JETZT
    zs = zeilen_liste() if zs is None else zs
    zeit = zeilen_zeiten(jetzt)
    if not zeit: return []  # kein Git: lieber nichts vorlegen als alles
    aus = []
    for d in zs:
        if not _vorlegbar(d, jetzt) or d["i"] >= len(zeit) or zeit[d["i"]] is None: continue
        tage = (jetzt - datetime.datetime.fromtimestamp(zeit[d["i"]])).days
        if tage >= URTEIL_TAGE: aus.append((tage, d))
    return sorted(aus, key=lambda x: -x[0])

def zeilen_zeiten(jetzt=None, pfad=None):
    """Je Zeile der Liste (Index wie d["i"]) die Zeit der letzten Änderung (Unix-Sekunden) nach git blame -M, ohne Sammel-Commits
    (über SAMMEL Zeilen, 60 Tage); [] ohne Git (1188, 1799)."""
    jetzt = jetzt or JETZT
    pfad = pfad or os.path.join(DOCS, LISTE)
    seit = (jetzt - datetime.timedelta(days=60)).strftime("%Y-%m-%d")
    gross = []; c = None
    # 1189: im Repo der Liste (lauf.py liest ../bornim-main/docs; git -C tools/ fand die Datei dort nicht, G „ohne Bewegung“ fehlte)
    git = lambda *a: _git("-C", os.path.dirname(os.path.abspath(pfad)), *a)
    for z in git("log", "--since=" + seit, "--format=@%H", "--numstat", "--", pfad).stdout.splitlines():
        if z.startswith("@"): c = z[1:]
        elif c and z.split("\t")[0].isdigit() and int(z.split("\t")[0]) > SAMMEL: gross.append(c)
    import tempfile
    with tempfile.NamedTemporaryFile("w", suffix=".txt", delete=False) as f:
        f.write("\n".join(gross) + "\n"); ign = f.name
    try:
        out = git("blame", "-M", "--ignore-revs-file", ign, "--line-porcelain", "--", pfad).stdout
    finally:
        os.unlink(ign)
    zeit, cur = [], None
    for z in out.splitlines():
        if z.startswith("committer-time "): cur = int(z.split()[1])
        elif z.startswith("\t"): zeit.append(cur)
    return zeit

def mutter_fertig(zs=None, jetzt=None):
    """1188 (b): vorlegbare Zeilen, deren Unternummern (Nr.k, eine Stufe tiefer) es gibt und alle erledigt sind (Archiv oder Liste)."""
    jetzt = jetzt or JETZT
    zs = zeilen_liste() if zs is None else zs
    offen = {d["nr"] for d in zs if d["wort"] not in ("erledigt", "aufgeteilt")}
    alle = set(archiv()) | {d["nr"] for d in zs}
    aus = []
    for d in zs:
        if not _vorlegbar(d, jetzt): continue
        kinder = [k for k in alle if k.startswith(d["nr"] + ".") and k.count(".") == d["nr"].count(".") + 1]
        if kinder and not any(k in offen for k in kinder): aus.append(d)
    return aus

def test_vorbei(zs=None):
    """1188 (zu 1189): Zeilen „gebaut“ oder „zu testen“ mit Build, dessen Test im Vorgangsarchiv steht („- **tN, Build N getestet“);
    Automatik B hätte sie schließen oder zurückgeben sollen."""
    zs = zeilen_liste() if zs is None else zs
    getestet = set(getestete_builds())
    return [d for d in zs if d["wort"] in ("gebaut", "zu testen") and str(d.get("build") or "").strip() in getestet]

LEICHEN_ARTEN = ("Build getestet, Zeile offen", "Unternummern alle erledigt", "ohne Bewegung seit %d Tagen")

def leichen(jetzt=None, tage=URTEIL_TAGE):
    """1188: {Besitzer: {Art: [Nr]}} in der Folge LEICHEN_ARTEN, jede Nummer einmal (startbar.py --leichen [TAGE], Montagszeile)."""
    jetzt = jetzt or JETZT
    global URTEIL_TAGE
    alt_tage, URTEIL_TAGE = URTEIL_TAGE, tage
    try:
        funde = [(LEICHEN_ARTEN[0], test_vorbei()), (LEICHEN_ARTEN[1], mutter_fertig(jetzt=jetzt)),
                 (LEICHEN_ARTEN[2] % tage, [d for _, d in ohne_bewegung(jetzt=jetzt)])]
    finally:
        URTEIL_TAGE = alt_tage
    aus, schon = {}, set()
    for art_, ds in funde:
        for d in ds:
            if d["nr"] in schon or d["besitzer"] == "Ideen": continue
            schon.add(d["nr"]); aus.setdefault(d["besitzer"], {}).setdefault(art_, []).append(d["nr"])
    return aus

def urteil_faellig(jetzt, da=None):
    """1188: montags ab 8 Uhr je Besitzer mit Funden (leichen) eine Zeile (Titel, Bereich, Besitzer), noch ohne Zeile in Liste
    oder Archiv; höchstens URTEIL_MAX Nummern, der Rest am nächsten Montag."""
    if jetzt.weekday() != 0 or jetzt.hour < 8 or jetzt.date() < datetime.date(2026, 11, 16): return []
    da = lesen(LISTE) + lesen("LISTE-VORGAENGE-ARCHIV.md") if da is None else da
    tag = jetzt.strftime("%d.%m.")
    aus = []
    for wer, je in leichen(jetzt).items():
        kopf = "Wochentermin %s: Urteil alte Zeilen %s" % (tag, wer)
        if kopf in da: continue
        teile, frei = [], URTEIL_MAX
        for art_, nrn in je.items():
            if frei > 0: teile.append("%s: %s" % (art_, ", ".join(nrn[:frei]))); frei -= len(nrn[:frei])
        rest = sum(len(n) for n in je.values()) - (URTEIL_MAX - frei)
        aus.append(("%s, je Nr. gilt (neuer Termin im Feld „wartet auf“) oder schließen; %s%s (1188)"
                    % (kopf, "; ".join(teile), " (+%d am nächsten Montag)" % rest if rest > 0 else ""), "B Abläufe", wer))
    return aus

# 1189 (Auftrag 29.11., 20:33; Sokrates 18:39 b; Chef 13.11., 17:09 „1189 A“, 16.11., 13:59 G und K): lauf.py legt spätestens alle
# 48 h genau eine Übergabezeile „Leichenprüfung TT.MM., HH:MM, N Funde: …“ in 1189 an den Disponenten (uebergabe.uebergabe).
# Fällig aus dem Bestand: jüngste solche Zeile in docs/vorgang/1189.md oder archiv/1189.md 48 h oder älter, fehlt sie: sofort;
# eine offene Zeile sperrt die nächste nicht. K (urteil_fehlfaelle) vor G (leichen, 7 Tage), höchstens 800 Zeichen.
# Vierter Lauf: zusätzlich Rückstufungsprüfung an Sokrates. (1192 legte die Zeile für Diogenes an; 1425/1871 stellten sie still.)
LEICHEN_NR = "1189"
LEICHEN_STUNDEN = 48
LEICHEN_TAGE = 7
LEICHEN_MAX = 800
LEICHEN_RUECKSTUFUNG = 4  # Lauf, nach dem Sokrates die Rückstufung prüft (Sokrates 18:39 (3))
LP_ZEILE = re.compile(r"^\| (%s-Ü\d+) \| Disponent \| Leichenprüfung (\d{1,2})\.(\d{1,2})\., (\d{1,2}):(\d\d), (\d+) Funde?\b" % LEICHEN_NR, re.M)

def _zeit_bei(tag, monat, h, mi, jetzt):
    """TT.MM., HH:MM im Jahr von jetzt; liegt es mehr als einen Tag nach jetzt, im Vorjahr (Dezember im Januar)."""
    t = datetime.datetime(jetzt.year, monat, tag, h, mi)
    return t.replace(year=t.year - 1) if t > jetzt + datetime.timedelta(days=1) else t

def leichenlaeufe(jetzt, texte=None):
    """1189: [(Zeit, Funde)] der Leichenprüfungszeilen, älteste zuerst, je Ü-Kennung einmal (Vorgangsdatei und Archiv)."""
    if texte is None:
        texte = [lesen(os.path.join("vorgang", LEICHEN_NR + ".md")), lesen(os.path.join("vorgang", "archiv", LEICHEN_NR + ".md"))]
    je = {}
    for t in texte:
        for k, tg, mo, h, mi, n in LP_ZEILE.findall(t):
            try: je[k] = (_zeit_bei(int(tg), int(mo), int(h), int(mi), jetzt), int(n))
            except ValueError: pass
    return sorted(je.values())

def chefworte(stunden=48, jetzt=None, ordner=None):
    """1189 (Sokrates 18:39 (2)): [(Zeit, Nr)] je Eintrag unter „## Chefworte“ einer docs/vorgang/<Nr>.md der letzten n Stunden."""
    jetzt = (jetzt or JETZT).replace(tzinfo=None)
    ordner = ordner or os.path.join(DOCS, "vorgang")
    aus = []
    for f in sorted(os.listdir(ordner)) if os.path.isdir(ordner) else []:
        if not f.endswith(".md"): continue
        try: t = open(os.path.join(ordner, f), encoding="utf-8").read()
        except OSError: continue
        m = re.search(r"(?ms)^## Chefworte\s*$(.*?)(?=^## |\Z)", t)
        for tg, mo, h, mi in re.findall(r"(?m)^- \*\*(\d{1,2})\.(\d{1,2})\., (\d{1,2}):(\d\d)\*\*, Chef\b", m.group(1) if m else ""):
            try: w = _zeit_bei(int(tg), int(mo), int(h), int(mi), jetzt)
            except ValueError: continue
            if jetzt - datetime.timedelta(hours=stunden) <= w <= jetzt: aus.append((w, f[:-3]))
    return aus

def _zeilen_seit(zs, jetzt):
    """Nr → letzte Änderung der Zeile (Berliner Zeit, ohne Zone) nach zeilen_zeiten; leer ohne Git."""
    import zoneinfo
    z = zeilen_zeiten(jetzt); b = zoneinfo.ZoneInfo("Europe/Berlin")
    return {d["nr"]: datetime.datetime.fromtimestamp(z[d["i"]], b).replace(tzinfo=None) for d in zs if d["i"] < len(z) and z[d["i"]]}

def _wartet_auf_chef(d):
    return d["wort"] == "Chef" or any(re.match(r"Chef\b", w) for w in d.get("warte") or [])

def urteil_fehlfaelle(stunden=48, jetzt=None, text=None, ordner=None, zeiten=None):
    """1189 K: [(Nr, Grund)] aus Chefurteilen im Vorgangsarchiv (urteile) und Chefworten der Vorgangsdateien (chefworte) der letzten
    n Stunden: Nummer ohne Zeile und ohne Archiv, oder Zeile wartet noch auf „Chef“, obwohl das Wort jünger ist als die letzte
    Änderung der Zeile (ohne Git-Zeit zählt sie als Fund). Erledigt oder Archiv ist kein Fund (R109); Oberzeile erledigt und
    Buildpunkt N.k mit Prüfliste docs/vorgang/BN.md auch nicht (1189-Ü6)."""
    jetzt = (jetzt or JETZT).replace(tzinfo=None)
    zs = zeilen_liste(); je = {d["nr"]: d for d in zs}; arch = archiv()
    zeiten = _zeilen_seit(zs, jetzt) if zeiten is None else zeiten
    vo = ordner or os.path.join(DOCS, "vorgang")
    # 1189-Ü6 (Prüfer 22:20): N.k mit Prüfliste docs/vorgang/BN.md ist Prüfpunkt k von Build N, kein Vorgang (301.6–301.10 von t301)
    buildpunkt = lambda n: bool(re.fullmatch(r"\d+\.\d+", n)) and os.path.isfile(os.path.join(vo, "B%s.md" % n.split(".")[0]))
    worte = [(w, "Urteil", [n for n, _, _ in nrs]) for w, _, nrs in urteile(stunden, jetzt, text)]
    worte += [(w, "Chefwort", [n]) for w, n in chefworte(stunden, jetzt, ordner)]
    aus, schon = [], set()
    for w, quelle, nrs in sorted(worte, key=lambda x: x[0]):
        for n in nrs:
            if n in schon: continue
            d = je.get(n); wann = "%s %s" % (quelle, w.strftime("%d.%m., %H:%M"))
            if d is None:
                ober = n.rsplit(".", 1)[0] if "." in n else ""
                if n in arch or buildpunkt(n) or (ober and re.match(r"(fertig|erledigt)\b", blank(VORG.get(ober, "")), re.I)): continue
                aus.append((n, "ohne Zeile (%s)" % wann))
            elif d["wort"] in ("erledigt", "aufgeteilt") or not _wartet_auf_chef(d): continue
            elif zeiten.get(n) is None or zeiten[n] < w: aus.append((n, "wartet auf Chef (%s)" % wann))
            else: continue
            schon.add(n)
    return aus

def leichenpruefung_faellig(jetzt, texte=None, k=None, g=None):
    """1189: Text der Übergabezeile an den Disponenten, wenn die Leichenprüfung fällig ist, sonst None (siehe oben)."""
    jetzt = jetzt.replace(tzinfo=None)
    laeufe = leichenlaeufe(jetzt, texte)
    if laeufe and jetzt - laeufe[-1][0] < datetime.timedelta(hours=LEICHEN_STUNDEN): return None
    k = urteil_fehlfaelle(LEICHEN_STUNDEN, jetzt) if k is None else k
    g = leichen(jetzt, tage=LEICHEN_TAGE) if g is None else g
    schon = set(); teile = []  # (Kopf des Teils, [Nr mit Zusatz])
    kk = []
    for n, grund in k:
        if n not in schon: schon.add(n); kk.append("%s %s" % (n, grund))
    if kk: teile.append(("K", kk))
    for wer in sorted(g):
        for art_, nrn in g[wer].items():
            nn = [n for n in nrn if n not in schon]; schon.update(nn)
            if nn: teile.append(("G %s, %s" % (wer, art_), nn))
    gesamt = sum(len(x) for _, x in teile)
    kopf = "Leichenprüfung %s, %d Funde: " % (jetzt.strftime("%d.%m., %H:%M"), gesamt)
    if not gesamt: return kopf + "keine (K: Chefworte %d h, G: startbar.py --leichen %d)" % (LEICHEN_STUNDEN, LEICHEN_TAGE)
    rest = lambda r: " +%d weitere (`startbar.py --leichen %d`)" % (r, LEICHEN_TAGE) if r else ""
    gezeigt, text = 0, kopf
    for name, items in teile:
        neu = None
        for i in range(len(items), 0, -1):
            v = text + ("; " if text != kopf else "") + "%s: %s" % (name, ", ".join(items[:i]))
            if len(v + rest(gesamt - gezeigt - i)) <= LEICHEN_MAX: neu = (v, i); break
        if not neu: break
        text, gezeigt = neu[0], gezeigt + neu[1]
        if neu[1] < len(items): break
    return text + rest(gesamt - gezeigt)

def rueckstufung_faellig(was, jetzt, texte=None):
    """1189 (d): Ist die Zeile was die LEICHEN_RUECKSTUFUNG-te, Text der Zeile an Sokrates, sonst None."""
    laeufe = leichenlaeufe(jetzt.replace(tzinfo=None), texte)
    if len(laeufe) != LEICHEN_RUECKSTUFUNG - 1: return None
    m = re.match(r"Leichenprüfung [^,]+, [^,]+, (\d+) Funde", was)
    funde = [n for _, n in laeufe] + [int(m.group(1)) if m else 0]
    return "Rückstufungsprüfung: Funde je Lauf %s; Werkzeugkosten 0 $" % ", ".join(str(n) for n in funde)

def urteile(stunden=48, jetzt=None, text=None):
    """1192: Antworten des Chefs im Vorgangsarchiv der letzten n Stunden (ohne Vorentscheide und Laufzusagen) mit jeder Nummer
    aus dem fetten Kopf und deren Stand jetzt: [(Zeit, Kopf, [(Nr, Ort, Stand)])]; Ort „Liste <Besitzer>“, „Archiv“ oder „ohne Zeile“."""
    jetzt = jetzt or JETZT
    aus = []
    for z in (lesen("VORGANGSARCHIV.md") if text is None else text).splitlines():
        m = re.match(r"- \*\*(.+?)\*\*", z)
        t = ZEIT.search(z)
        if not m or not t or z.rstrip().endswith("**Vorentscheid**") or laufzusage(z) or not re.search(r"Chef|Nutzer", z): continue
        try: w = _zeit(t)
        except ValueError: continue
        if not (jetzt - datetime.timedelta(hours=stunden) <= w <= jetzt): continue
        kopf = m.group(1)
        nrn = []
        for nr in re.findall(r"(?<![\w.])(\d{2,4}(?:\.\d+[a-z]?)*[a-z]?)(?![\w.]| ?(?:h|Uhr|\$|%|px|KB|Tage|Stunden|Minuten)\b)", kopf):
            if nr in nrn or not (nr in VORG or int(re.match(r"\d+", nr).group()) >= 100): continue
            nrn.append(nr)
        je = []
        for nr in nrn:
            d = next((d for d in zeilen_liste() if d["nr"] == nr), None)
            if d: je.append((nr, "Liste " + d["besitzer"], d["stand"]))
            elif nr in archiv(): je.append((nr, "Archiv", archiv()[nr]))
            else: je.append((nr, "ohne Zeile", ""))
        aus.append((w, kopf, je))
    return aus

def getestete_builds(text=None):
    """Build-Nummer → Zeit des Tests aus dem Vorgangsarchiv. Kennt „t282, Build 282 getestet (13.11., 10:40 …“ und seit 290 auch
    „t291 getestet (16.11., 13:42 …“ und „t286 getestet, t287 getestet (15.11., 16:58 …“ (1424: die alte Form allein sah 286–291 nicht)."""
    erg = {}
    for m in re.finditer(r"^- \*\*([^*]*getestet[^*]*)\*\* \((\d\d)\.(\d\d)\., (\d\d):(\d\d)", text if text is not None else lesen("VORGANGSARCHIV.md"), re.M):
        kopf, tg, mo, h, mi = m.groups()
        heute = datetime.date.today()
        jahr = heute.year if (int(mo), int(tg)) <= (heute.month, heute.day) else heute.year - 1  # Test liegt immer zurück
        zeit = datetime.datetime(jahr, int(mo), int(tg), int(h), int(mi))
        for n in re.findall(r"\bt(\d+)(?:, Build \1)? getestet", kopf):
            erg.setdefault(n, zeit)
    return erg

LIEGT_STUNDEN = 6

def getestet_nicht_auf_main(jetzt=None, stunden=LIEGT_STUNDEN):
    """1424 (Chef 16.11., 13:13: „die APK-Läufe sind schneller geworden, dafür haben wir mehr Fehler“): ein getesteter Build, dessen
    Zweig claude/build-<n> nach `stunden` noch nicht in origin/main steckt, hält Behebungen von allen neuen Zweigen fern (Läufe 508,
    519 rot an wolf_mess_438 und lage_785_8, behoben nur auf build-290/291). Liste (n, Stunden seit Test), älteste zuerst."""
    jetzt = jetzt or JETZT
    erg = []
    for n, zeit in getestete_builds().items():
        h = (jetzt - zeit).total_seconds() / 3600
        if h < stunden: continue
        z = "claude/build-" + n
        if _git("rev-parse", "-q", "--verify", "origin/" + z).returncode != 0: continue  # Zweig weg = zusammengeführt
        if _git("merge-base", "--is-ancestor", "origin/" + z, "origin/main").returncode == 0: continue
        if _inhalt_auf_main("origin/" + z): continue
        erg.append((n, int(h)))
    return sorted(erg, key=lambda x: int(x[0]))

def _inhalt_auf_main(zweig):
    """1477 (Sokrates 16.11., 18:53): Inhalt steckt schon in main, wenn `git cherry` außer Gleichem („-“) nur Reverts („+ … Revert "…"“)
    nennt; die nehmen auf dem Build-Zweig Dinge zurück, die später auf main kamen, Mischen baute main zurück (build-274, -288)."""
    r = _git("cherry", "-v", "origin/main", zweig)
    if r.returncode != 0: return False
    for zeile in r.stdout.splitlines():
        if zeile.startswith("+") and not zeile.split(" ", 2)[-1].startswith('Revert "'):
            return False
    return True

def zusammenfuehren_faellig(jetzt=None):
    """1424: liegt ein getesteter Build länger als LIEGT_STUNDEN neben main und hat keiner eine offene Zeile „Zusammenführen“, legt
    lauf.py --sperre sie bei Sokrates an (Punkt 13 LISTE-CHECK-BUILD-TEST: er hört das Ergebnis und führt zusammen; rote Tests gibt
    er ans Team). (Titel, Bereich, Besitzer) oder None."""
    offen = lambda d: d["wort"] not in (None, "erledigt", "verworfen", "aufgeteilt")
    if any(offen(d) and d["titel"].startswith("Zusammenführen") for d in zeilen_liste()):
        return None
    liegt = getestet_nicht_auf_main(jetzt)
    if not liegt: return None
    # 1585 (Ford 17.11., 18:38): bei vielen Builds lag der Titel über 400 Zeichen, vorgang.py lehnte ab, die Zeile kam nie
    builds = ", ".join("%s (%d h)" % b for b in liegt[:6]) + (" und %d weitere" % (len(liegt) - 6) if len(liegt) > 6 else "")
    return ("Zusammenführen: getestet, nicht auf main: Build %s; grün machen und PR zusammenführen (Punkt 13), rote Tests ans Team (1424)" % builds,
            "B Abläufe", "Sokrates")

def sammelbuild_faellig():
    """774 (Chef 09.11., 15:29: „wenn jeder auf den anderen wartet …“): warten mindestens 4 fertige Punkte von Tom und Jerry
    ohne Build und hat keiner eine offene Zeile „Sammelbuild“, legt lauf.py --sperre sie beim Team mit den meisten an
    (Gleichstand: Tom). (Titel, Bereich, Besitzer) oder None."""
    zs = zeilen_liste()
    offen = lambda d: d["wort"] not in (None, "erledigt", "verworfen", "aufgeteilt")
    # 1131 (Sokrates 1129): eine Sammelbuild-Zeile, deren Build schon getestet ist (Vorgangsarchiv „tn, Build n getestet“), hält
    # die Automatik nicht mehr an (825 stand nach t274 noch auf „gebaut“, 10.11. bis 13.11. kein Sammelbuild)
    getestet = set(getestete_builds())
    def build_getestet(d):
        nrn = [str(d.get("build") or "")] + re.findall(r"\bt(\d+)\b", str(d.get("stand") or "") + " " + str(d.get("warte") or ""))
        return any(n.strip() in getestet for n in nrn if n.strip().isdigit())
    if any(offen(d) and d["titel"].startswith("Sammelbuild") and not build_getestet(d) for d in zs):
        return None
    # 1139 (von Jerry, 1138): ein offener, noch nicht getesteter Build hält die Automatik ebenso an, auch ohne Zeile „Sammelbuild“
    # (Regel 3: „läuft schon ein offener Build ohne Test, kommt der Punkt dort hinein“); sonst legte sie 1138 doppelt zu Build 284 an
    if any(offen(d) and str(d.get("build") or "").strip().isdigit() and not build_getestet(d) for d in zs):
        return None
    fertig = [d for d in zs if d["besitzer"] in ("Tom", "Jerry") and d["wort"] in ("gebaut", "zu testen")
              and d.get("build") in ("", "–", "-", None) and not d.get("bereich", "").startswith("B ")
              and not re.search(r"\bt\d+\b", " ".join(d.get("warte") or []))  # 1139: wartet schon auf einen Test
              and not any(w in UEBERNAHME or w == "Diogenes" for w in (d.get("warte") or []))]
    if len(fertig) < 4:
        return None
    n = {r: [d["nr"] for d in fertig if d["besitzer"] == r] for r in ("Tom", "Jerry")}
    wer = "Jerry" if len(n["Jerry"]) > len(n["Tom"]) else "Tom"
    return ("Sammelbuild: alle fertigen Zweige beider Teams (Tom %s; Jerry %s), build <n> --mit für jede Nummer (774); Prüfliste ansehen/t<n> "
            "erst ab 4 Handypunkten, Punkte ohne dich nach grünem Lauf ohne Testbitte auf main (1524)"
            % (", ".join(n["Tom"]) or "–", ", ".join(n["Jerry"]) or "–"), "E Technik", wer)

def zeilen_liste():
    global _LISTE
    if _LISTE is None: _LISTE = vorgangsliste()
    return _LISTE

def neu_laden():
    global _LISTE, VORG, _FREMD
    _LISTE = None; _FREMD = None; VORG = vorgaenge()

def archiv():
    """Nummer → Stand aus LISTE-VORGAENGE-ARCHIV.md (altes Format: … | Kosten | Vorrat | Stand |)."""
    tafel = {}
    for z in lesen("LISTE-VORGAENGE-ARCHIV.md").splitlines():
        t = [x.strip() for x in z.split("|")]
        if z.startswith("| ") and len(t) > 7 and t[1] not in ("Nr.",): tafel[t[1]] = t[-2]
    return tafel

def vorgaenge():
    """Nummer → Stand aus Liste und Archiv (die Liste geht vor)."""
    tafel = archiv()
    for d in zeilen_liste():
        if d["nr"] not in SONDER: tafel[d["nr"]] = d["stand"]
    return tafel

VORG = vorgaenge()

def stand_von(nr):
    """72s.1 → 72s.1, 72s, 72: nächste Nummer mit Zeile in Liste oder Archiv."""
    while nr:
        if nr in VORG: return nr, VORG[nr]
        kurz = re.sub(r"(\.\d+[a-z]*|[a-zA-Z])$", "", nr)  # auch Suffix M, T (177M, 72.10a.11T)
        if kurz == nr: break
        nr = kurz
    return None, None

def bekannt(nr):
    return nr in VORG

def chefdateien():
    d = os.path.join(DOCS, "chefsache", "entscheiden")
    return os.listdir(d) if os.path.isdir(d) else []

def chef_datei(nr):
    """Liegt zur Nummer eine Datei in entscheiden/, ansehen/, billigen/ oder tun/ (Name beginnt mit der Nummer ohne Punkte)?"""
    pre = nr.replace(".", "").lower()
    for ordner in CHEF_ORDNER:
        d = os.path.join(DOCS, "chefsache", ordner)
        if os.path.isdir(d) and any(f.lower().startswith(pre + "-") or f.lower().startswith(pre + ".") for f in os.listdir(d)): return True
    return False

# ---------------------------------------------------------------- Zeit

ZEIT = re.compile(r"(?<![\d.])(\d{1,2})\.(\d{1,2})\.,? (\d{1,2}):(\d\d)")

def _zeit(m):
    d = jahr_von(int(m.group(1)), int(m.group(2)))
    return datetime.datetime(d.year, d.month, d.day, int(m.group(3)), int(m.group(4)))

def jahr_von(tag, monat):
    """Datum zu TT.MM.: dieses Jahr, liegt es mehr als ein halbes Jahr zurück, das nächste (Januartermine im Herbst, D28.4)."""
    h = datetime.date.today()
    d = datetime.date(h.year, monat, tag)
    return d if d >= h - datetime.timedelta(days=183) else datetime.date(h.year + 1, monat, tag)

def laufzusage(z):
    """Archivkopf „- **<Nr>, Läufe frei**“, den Sokrates nach 480.1 gab (1011); mit „Chef an“ oder „(Nutzer“ ist es eine Chefantwort."""
    return bool(re.match(r"- \*\*[^*]*, Läufe frei\*\*", z)) and "Sokrates" in z and not re.search(r"Chef an |\(Nutzer", z)

def antworten(text=None):
    """Vorgangsarchiv → {Dateikürzel (348.13a → 34813a): (Nr., Zeit der jüngsten Antwort des Chefs)}; Vorentscheide (→ **Vorentscheid**)
    und Laufzusagen von Sokrates nach 480.1 (laufzusage, 1010, 1011) zählen nicht."""
    antwort = {}
    for z in (lesen("VORGANGSARCHIV.md") if text is None else text).splitlines():
        m = re.match(r"- \*\*([0-9A-Za-z][0-9A-Za-z.]*?)(?:,|\*\*| )", z)
        t = ZEIT.search(z)
        if not m or not t or z.rstrip().endswith("**Vorentscheid**") or laufzusage(z): continue
        k = m.group(1).replace(".", "").lower()
        try: w = _zeit(t)
        except ValueError: continue
        if k not in antwort or w > antwort[k][1]: antwort[k] = (m.group(1), w)
    return antwort

def ueberholt(name, inhalt, antwort):
    """Ist die Vorlage name (z. B. 34813a-tusche.md) mit diesem Inhalt laut antwort beantwortet? Zeit aus Zeile 1 oder 2 der Datei."""
    k = name.split("-")[0].lower()
    t = ZEIT.search("\n".join(inhalt.splitlines()[:2]))
    if k not in antwort or not t: return None
    try: seit = _zeit(t)
    except ValueError: return None
    return antwort[k] if antwort[k][1] > seit else None

def beantwortet():
    """383.3 (Chef 27.10., 19:55: „Sachen, die nicht mehr zur Vorlage sind, dann weg“): Vorlagen in entscheiden/, ansehen/, billigen/,
    zu deren Nummer das Vorgangsarchiv eine Antwort des Chefs hat, die jünger ist als die Zeit in Zeile 1 oder 2 der Datei.
    Liefert [(ordner/datei, Nr. im Archiv, Archivzeit)]."""
    antwort = antworten(); aus = []
    for ordner in ("entscheiden", "ansehen", "billigen"):
        d = os.path.join(DOCS, "chefsache", ordner)
        for f in (sorted(os.listdir(d)) if os.path.isdir(d) else []):
            if not f.endswith(".md"): continue
            a = ueberholt(f, open(os.path.join(d, f), encoding="utf-8").read(), antwort)
            if a: aus.append((ordner + "/" + f, a[0], a[1]))
    return aus

# ---------------------------------------------------------------- Feld „wartet auf“ (Automatik A)

DATUM = re.compile(r"^(\d{1,2})\.(\d{1,2})\.(?: (\d{1,2}):(\d\d))?$")
NUMMER = re.compile(r"^D?\d+[A-Za-z0-9.]*$")

# 1622 (Tom 18.11.: 476 wartet auf 458.3, das „gebaut“ auf einem Zweig liegt; der Weiter-Haken trieb ihn zweimal dorthin): „<Nr> main“
# im Feld „wartet auf“ löst erst mit „erledigt“ oder „auf main“, auch für die Teams (190.1 bleibt für die blanke Nummer: wer auf
# gebautem Code weiterbauen kann, schreibt nur die Nummer)
def nr_teil(token):
    return token[:-5] if token.endswith(" main") else token

def nur_main(token):
    return token.endswith(" main")

def art(token):
    """rolle, chef, datum, nr oder None (ungültig); „<Nr> main“ ist nr (1622)."""
    if token in WARTE_ROLLEN: return "rolle"
    if nur_main(token): token = nr_teil(token)
    if token == "Chef Gespräch": return "gespraech"  # 1236: großes Vorhaben, Sokrates bündelt in der Chefrunde
    if re.fullmatch(r"Chef(?: [0-9][0-9a-z.]*)?", token): return "chef"
    if DATUM.match(token): return "datum"
    if re.fullmatch(r"t\d+", token): return "build"  # Test des Builds n: erfüllt mit dem Archiveintrag „- **t<n>“ (Antwort des Chefs)
    if NUMMER.match(token) and not token.endswith("."): return "nr"
    return None

def datum_von(token):
    m = DATUM.match(token)
    d = jahr_von(int(m.group(1)), int(m.group(2)))
    return datetime.datetime(d.year, d.month, d.day, int(m.group(3) or 0), int(m.group(4) or 0))

def erfuellt(token, nr="", streng=False):
    """Ist der Teil des Felds erfüllt? Rolle: nie von selbst. Nummer: für die Sperre auch „gebaut“, „zu testen“ (190.1: Wartende dürfen
    weiterbauen); streng (Automatik A schreibt, D80.3): nur „erledigt“, sonst ginge die Abhängigkeit verloren, wenn der Test scheitert."""
    a = art(token)
    if a == "nr" and nur_main(token): streng = True; token = nr_teil(token)
    if a == "datum":
        try: return datum_von(token) <= JETZT
        except ValueError: return False
    if a == "chef":
        teile = token.split(" ", 1)
        return not chef_datei(teile[1] if len(teile) > 1 else nr)
    if a == "build":
        return build_im_archiv(token[1:], lesen("VORGANGSARCHIV.md"))
    if a == "gespraech":  # 1236: erfüllt mit dem Archiveintrag „- **<Nr>, Chef Gespräch …“ (Chef „los“ oder „anders“)
        return bool(nr) and re.search(r"(?m)^- \*\*" + re.escape(nr) + r", Chef Gespräch\b", lesen("VORGANGSARCHIV.md")) is not None
    if a == "nr":
        for d in zeilen_liste():
            if d["nr"] == token: return d["wort"] == "erledigt" if streng else d["wort"] in ("erledigt", "gebaut", "zu testen")
        n, st = stand_von(token)  # Archiv oder Oberzeile (72s.1 → 72)
        if streng: return bool(st) and bool(re.match(r"(fertig|erledigt|auf main|getestet)\b", blank(st), re.I))
        return bool(st) and bool(FERTIG.search(st) or re.match(r"(fertig|erledigt)\b", blank(st), re.I))
    return False

# 1294 (Befund Diogenes 15.11., 13:05): 190.1 („gebaut“, „zu testen“ lösen) gilt für die Teams, die auf gebautem Code weiterbauen.
# Wer nicht baut (Perikles, Diogenes, Sokrates, Homer), wartet auf das Ergebnis: 1128.3 auf den Bautest von 1060, 870.12 auf die
# Abnahme von 870.13; dort löst nur „erledigt“.
WEITERBAUEN = ("Tom", "Jerry", "Spike")  # 1328: Spike baut eigenen Code

def offen_warte(d):
    streng = d.get("besitzer") not in WEITERBAUEN
    return [t for t in d["warte"] if not erfuellt(t, d["nr"], streng=streng and art(t) == "nr")]

GEPRUEFT = re.compile(r"Geprüft an:?\s*(?:https?://\S+|bilder:\S+|`?[0-9a-f]{7,40}`?|Lauf \d{3,})")  # 340.4

def pruefen_zeile(d, alle_nr=None):
    """Formfehler einer Listenzeile (275.2); leer = gut."""
    f = []
    soll = len(SPALTEN_NEU if NEU else SPALTEN)
    if d.get("spalten") not in (None, soll): f.append("%d statt %d Spalten" % (d["spalten"], soll))
    if not d["nr"]: f.append("Nummer fehlt")
    if d.get("besitzer") not in BESITZER: f.append("Besitzer „%s“ (nur %s)" % (d.get("besitzer"), ", ".join(BESITZER)))
    if d.get("kl") not in ("M", "K", "M?", "–") + VORRANG_KL: f.append("Klasse „%s“ (Krit, Jetzt, Eilt, M, K, M?, –; 2066)" % d.get("kl"))
    if not d["wort"]: f.append("Stand „%s“ beginnt mit keinem Wort der Liste (%s)" % (d.get("stand"), ", ".join(WORTE)))
    for t in d["warte"]:
        a = art(t)
        if not a: f.append("„wartet auf %s“: nur Nummer, Rolle, Datum TT.MM.[ HH:MM], Test t<Build> oder „Chef[ <Datei>]“" % t)
        elif a == "nr" and alle_nr is not None and nr_teil(t) not in alle_nr and stand_von(nr_teil(t))[0] is None: f.append("„wartet auf %s“: Nummer unbekannt" % t)
        elif a == "datum":
            try: datum_von(t)
            except ValueError: f.append("„wartet auf %s“: Datum unlesbar" % t)
        elif a == "rolle" and t == d.get("besitzer"): f.append("„wartet auf %s“: auf sich selbst" % t)
    if d["wort"] in ("wartet", "Chef") and not d["warte"]:
        f.append("„%s“ ohne Feld „wartet auf“ (Test des Chefs: Stand „gebaut“ oder „zu testen“ mit Build; Ereignis ohne Nummer: „ruht“ mit Zusatz)" % d["wort"])
    if d["wort"] == "Chef" and not any(art(t) == "chef" for t in d["warte"]): f.append("„Chef“ ohne „Chef“ im Feld „wartet auf“")
    if d["wort"] == "gebaut" and not GEPRUEFT.search(d.get("stand", "")): f.append("„gebaut“ ohne „Geprüft an: <Link, Lauf oder Commit>“ (340.4, D80.7)")
    if d["nr"] not in SONDER and not bereiche.gueltig(d.get("bereich")):  # 651: feste Liste
        f.append("Bereich „%s“ nicht in der festen Liste (`python3 tools/bereiche.py`; Vorschlag „%s“)" % (d.get("bereich"), bereiche.einordnen(d.get("bereich"))))
    return f

def pruefen_liste(zs=None):
    """[(Nr, Fehler)] aller Zeilen; doppelte Nummern (außer Pflege je Besitzer)."""
    zs = zeilen_liste() if zs is None else zs
    alle = set(VORG) | {d["nr"] for d in zs}
    aus, gesehen = [], set()
    for d in zs:
        k = (d["nr"], d["besitzer"]) if d["nr"] in SONDER else d["nr"]
        if k in gesehen: aus.append((d["nr"], "doppelt"))
        gesehen.add(k)
        aus += [(d["nr"], x) for x in pruefen_zeile(d, alle)]
    return aus

def loesbar(d):
    """Automatik A: (neues Feld, neuer Stand oder None, erfüllte Teile) oder None, wenn nichts erfüllt ist."""
    if d["wort"] == "erledigt" or not d["warte"]: return None
    weg = [t for t in d["warte"] if erfuellt(t, d["nr"], streng=True)]
    if not weg: return None
    rest = [t for t in d["warte"] if t not in weg]
    stand = None
    if not rest and d["wort"] in ("wartet", "Chef", "ruht", "Dauer"):
        stand = "startbar, gelöst %s: %s" % (JETZT.strftime("%d.%m."), ", ".join(weg))
    return rest, stand, weg

# ---------------------------------------------------------------- Sperre je Zeile

# 424 (Chef 31.10., 21:3x: „keine Energie mehr in das alte SRD-System stecken“): eine sonst startbare Zeile,
# die Regeln des alten Systems nennt, ruht; frei bleiben Zeilen zur Ablösung (Ersatznamen, Glossar, Lizenz)
# und zum Bornimer Rollenspielsystem (BRS, früher Spielsystem 2.0). Absicht des Chefs für Altes: „Chef erlaubt alt“ in die Zeile schreiben.
ALTES_SYSTEM = re.compile(r"\bSRD\b|\b[WwDd]20\b|Rettungsw[uü]rf|Trefferw[uü]rfel|Zauberpl[aä]tz|\bCharisma\b|vier Klassen"
                          r"|Rüstungsklasse|Übungsbonus|\bTalente\b"  # nicht „Kleriker“, „Klasse“: sperrte Aussehen (Schild 406)
                          r"|talente\.gd|klassisch\.gd")  # D50: Wortliste erweitert (Diogenes Lauf 50); 882.2: ohne Kotlin-Dateien
ALT_FREI = re.compile(r"Spielsystem 2\.0|Bornimer Rollenspielsystem|\bBRS\b|(?<![\d.])2\.0\b|^424\b|Ersatz|Ablösung|ablösen|ohne SRD|Glossar|Lizenz|Chef erlaubt alt"
                      r"|Umzug|Wächter|(?<![\d.])870(\.\d+)?\b")  # D50; 886: Umzug BRS (870) baut das alte System ab, sperrte sonst sich selbst

def altes_system(thema, rest, nr=""):
    t = nr + " " + thema + " " + rest
    return bool(ALTES_SYSTEM.search(t)) and not ALT_FREI.search(t)

def b_gebaut(d):
    """724 A (Chef 09.11., 11:27): Vorgang im Bereich B ist mit dem „greift“ von Diogenes erledigt; „gebaut“ wartet auf Diogenes, nicht auf Test."""
    return d["wort"] == "gebaut" and d.get("bereich", "").startswith("B ")

def b_nicht_auf_main(d):
    """1311 (Chef 15.11., 19:13: „Da braucht ihr mich doch nicht dafür“): Werkzeug im Bereich B, „gebaut“ auf einem Zweig, der noch
    nicht in origin/main steckt: der Besitzer mischt sofort nach grünem Lauf, ohne Test des Chefs; Diogenes prüft erst danach „greift“.
    Zweig fehlt auf origin (nach dem Mischen gelöscht) = auf main."""
    z = d.get("zweig")
    if not b_gebaut(d) or z in (None, "", "–", "-") or z.startswith("claude/build-"): return False
    if _git("rev-parse", "-q", "--verify", "origin/" + z).returncode != 0:
        if _git("fetch", "-q", "origin", "%s:refs/remotes/origin/%s" % (z, z)).returncode != 0: return False
    return _git("merge-base", "--is-ancestor", "origin/" + z, "origin/main").returncode != 0

# 1312 (Chef 15.11., 19:28: „Einspielen ist das Beste, aber wenn das auch nicht passiert, dann doch wenigstens vorlegen und nicht
# irgendwo rumliegen lassen.“): Spielcode „gebaut“ ohne Build und ohne Vorlage ist nach VORLAGE_STUNDEN für den Besitzer startbar.
# Vorlage = Build-Nummer im Feld Build, t<n> im Feld „wartet auf“ (Test oder Film zu t<n>) oder ein Termin dort (Sammelbuild,
# Antwort auf einen Film). Ersetzt „fährt im nächsten Build“ ohne Termin und die zwei Tage aus 1129 A 3a.
VORLAGE_STUNDEN = 6
VORLAGE_FENSTER = 14  # Tage Git-Verlauf; länger „gebaut“ zählt als so alt
_GEBAUT_SEIT = None

def gebaut_seit():
    """Nummer → Zeitpunkt (Unix), an dem der Stand zuletzt auf „gebaut“ wechselte (Git-Verlauf der Liste; Kostenbuchung, Rang und
    Titeländerung ohne Wechsel zählen nicht). Fehlt eine Nummer, war sie im Fenster schon „gebaut“ oder Git fehlt."""
    global _GEBAUT_SEIT
    if _GEBAUT_SEIT is not None: return _GEBAUT_SEIT
    _GEBAUT_SEIT = {}
    out = _git("log", "--since=%d.days" % VORLAGE_FENSTER, "--format=ZEIT %ct", "-U0", "--", os.path.join(DOCS, LISTE)).stdout
    def auswerten(t, minus, plus):
        for nr, w in plus.items():
            if w == "gebaut" and minus.get(nr) != "gebaut" and nr not in _GEBAUT_SEIT: _GEBAUT_SEIT[nr] = t
    t, minus, plus = None, {}, {}
    for z in out.splitlines():
        if z.startswith("ZEIT "):
            if t is not None: auswerten(t, minus, plus)
            t, minus, plus = int(z[5:]), {}, {}
        elif z[:3] in ("-| ", "+| "):
            c = zellen(z[1:])
            if len(c) >= 5: (minus if z[0] == "-" else plus)[c[0]] = wort_von(c[4])
    if t is not None: auswerten(t, minus, plus)
    return _GEBAUT_SEIT

def liegt_ohne_vorlage(d):
    """1312: Stunden, seit die Spielcode-Zeile „gebaut“ ohne Build und ohne Vorlage liegt (nur ab VORLAGE_STUNDEN), sonst None.
    Spielcode = Tom oder Jerry, nicht Bereich B (Werkzeug mischt der Besitzer selbst, 1311), nicht der Sammelbuild-Zweig."""
    if d["wort"] != "gebaut" or d["besitzer"] not in WEITERBAUEN or (d.get("bereich") or "").startswith("B "): return None
    if (d.get("zweig") or "").startswith("claude/build-") or str(d.get("build") or "").strip() not in ("", "–", "-"): return None
    if offen_warte(d): return None
    # Teil-Klon (GitHub Action zug-index, checkout filter blob:none): der Verlauf der Liste lädt dort Blob für Blob (über 2 min,
    # nachgestellt 15.11., 19:50, Lauf 13257 hing); dort keine Frist rechnen, Ford und die Sitzungen haben den vollen Verlauf
    if _git("config", "--get", "remote.origin.partialclonefilter").stdout.strip(): return None
    seit = gebaut_seit()
    if _git("rev-parse", "-q", "--verify", "HEAD").returncode != 0: return None  # ohne Git lieber nichts melden als alles
    t = seit.get(d["nr"])
    h = (JETZT - datetime.datetime.fromtimestamp(t)).total_seconds() / 3600 if t else VORLAGE_FENSTER * 24
    return int(h) if h >= VORLAGE_STUNDEN else None

def build_im_archiv(n, arch):
    """Test des Builds n im Archiv: fetter Kopf eines Eintrags nennt t<n> („- **t287, Build 287 getestet**“, „- **t286, t287 …**“,
    1347-Fund Chef 15.11., 22:37: „- **t286 getestet, t287 getestet**“ hielt 1217 und 1173 auf „wartet auf t287“)."""
    return re.search(r"(?m)^- \*\*[^*\n]*\bt%s\b[^*\n]*\*\*" % re.escape(str(n)), arch) is not None

def offener_build():
    """Nummer des jüngsten Builds mit Zeilen „zu testen“ ohne Test im Archiv (dort kommt ein fertiger Punkt hinein, 1139), sonst None."""
    arch = lesen("VORGANGSARCHIV.md")
    nrn = {str(d.get("build") or "").strip() for d in zeilen_liste() if d["wort"] == "zu testen"}
    offen = [int(n) for n in nrn if n.isdigit() and not build_im_archiv(n, arch)]
    return max(offen) if offen else None

VORLAGE_MARKE = " (1312: Spielcode gebaut seit "

def vorlage_auftrag(d, h):
    b = offener_build()
    weg = ("in den offenen Build %d mischen (`vorgang.py build %d --mit %s`)" % (b, b, d["nr"]) if b
           else "Sammelbuild anlegen (LISTE-CHECK-BUILD-TEST 3; Testbitte erst ab 4 Handypunkten, Punkte ohne dich nach grünem Lauf "
                "ohne Testbitte auf main, 1524)")
    return (VORLAGE_MARKE + "%d h ohne Build: vorlegen, %s; oder Bild/Film an den Chef und den Termin der Antwort "
            "ins Feld „wartet auf“; nie „fährt im nächsten Build“ ohne Termin)" % (h, weg))

# 1332 (Chef 15.11., 21:07: „Und wieder bin ich bass erstaunt, dass irgendwelche Sachen rumliegen und sich keiner darum kümmert.“):
# „zu testen, ohne Rückmeldung t<n>“ (vorgang.py build, Punkt ohne Antwort im Test) ist sofort startbar für den Besitzer, bis ein
# Termin im Feld „wartet auf“ steht (Vorlage) oder die Zeile in einem neuen Build liegt. Ersetzt „in die nächste Prüfliste“.
OHNE_RUECKMELDUNG = re.compile(r"\bohne Rückmeldung\b")

def ohne_rueckmeldung(d):
    return d["wort"] == "zu testen" and bool(OHNE_RUECKMELDUNG.search(d.get("stand") or "")) and \
        str(d.get("build") or "").strip() in ("", "–", "-") and not offen_warte(d)

RUECKMELDUNG_AUFTRAG = (" (1332: im Test ohne Rückmeldung: selbst prüfen und schließen, oder als Bild, Film, Hörprobe an den Chef "
                        "und den Termin der Antwort ins Feld „wartet auf“, oder in den nächsten Build mit Prüfzeile)")

def haengt(d, tiefe=0):
    """1332 (3): Leiche = offene Zeile, die weder startbar ist noch auf einen Termin, einen Test, eine Person oder eine Zeile wartet,
    die selbst vorankommt. Ruhendes (ruht, Dauer, nach Meilenstein, Idee, aufgeteilt) und Gebautes (1312, Diogenes) zählen nicht."""
    if d["wort"] not in ("startbar", "offen", "wartet", "Chef", "in Arbeit") or d["besitzer"] == "Ideen" or d["nr"] in SONDER: return False
    g = sperre(d)
    if g is None or g.startswith(("Pause", "ruht", "nach dem Meilenstein", "Dauerzeile", "in Arbeit bei")): return False
    offen = offen_warte(d)
    if not offen: return True  # gesperrt ohne Grund im Feld (etwa „wartet“ ohne Feld)
    for t in offen:
        a = art(t)
        if a in ("datum", "build", "chef", "gespraech", "rolle"): return False
        if a == "nr":
            ziel = next((z for z in zeilen_liste() if z["nr"] == nr_teil(t)), None)
            if ziel is None: continue  # Archiv oder unbekannt: kommt nicht voran
            if ziel["wort"] in ("gebaut", "zu testen", "ruht", "nach Meilenstein", "Dauer"): return False
            if tiefe < 8 and not haengt(ziel, tiefe + 1) and ziel["wort"] != "erledigt": return False
    return True

def b_offen_streng(d):
    """1221 (Diogenes 13.11., 20:27): „greift“ prüft erst, wenn jede Nummer im Feld „wartet auf“ erledigt ist; „gebaut“ oder
    „zu testen“ (882.1 vor dem Test) zählt hier nicht als erfüllt, sonst startet lauf.py Diogenes stündlich für nichts."""
    return [t for t in d["warte"] if not erfuellt(t, d["nr"], streng=art(t) == "nr")]

def sperre(d):
    """Grund, warum die Zeile für ihren Besitzer nicht startbar ist, sonst None."""
    w = d["wort"]
    if w is None: return "UNLESBAR"
    if w == "erledigt": return "ERLEDIGT"
    if w in ("aufgeteilt", "Idee"): return w
    offen = offen_warte(d)
    for t in offen:
        a = art(t)
        if a == "chef": return "Chef (Datei in der Chefsache)"
        if a == "gespraech": return "Chef Gespräch (großes Vorhaben, Sokrates bündelt in der Chefrunde, 1236)"
    # 1311: ein Termin im Feld ist der Prüftag für „greift“, das Mischen wartet nicht darauf; Auftrag „mischen“ im Titel (plan)
    if all(art(t) == "datum" for t in offen) and b_nicht_auf_main(d): return None
    for t in offen:
        a = art(t)
        if a == "rolle": return "wartet auf " + t
        if a == "nr":
            n, st = stand_von(nr_teil(t))
            return "wartet auf %s (%s)" % (t, wort_von(st) or st or "Nummer unbekannt")
        if a == "datum": return ("ruht bis " if w == "ruht" else "Termin ") + t
        if a == "build": return "wartet auf Test %s (Chef)" % t
        if a is None: return "wartet auf „%s“ (ungültig)" % t
    if b_gebaut(d):
        for t in b_offen_streng(d):
            n, st = stand_von(t)
            return "wartet auf %s (%s), dann Diogenes (greift?)" % (t, wort_von(st) or st or "Nummer unbekannt")
        return "wartet auf Diogenes (greift?)"
    if w == "gebaut":
        if liegt_ohne_vorlage(d) is not None: return None  # 1312: vorlegen (Auftrag im Titel, plan)
        return "wartet auf Test/Build (gebaut)"  # 190.1
    if w == "zu testen" and ohne_rueckmeldung(d): return None  # 1332: selbst prüfen oder vorlegen (Auftrag im Titel, plan)
    if w == "zu testen": return "wartet auf Test (Build%s)" % ((" " + d["build"]) if d.get("build") not in ("", "–", "-", None) else "")
    if w == "ruht" and not d["warte"]: return "ruht" + ((" (" + d["zusatz"][:60] + ")") if d["zusatz"].startswith("424") else "")
    if w == "Dauer" and not d["warte"]: return "Dauerzeile"
    if w in ("wartet", "Chef") and not d["warte"]: return "wartet (ohne Feld „wartet auf“)"
    if w == "nach Meilenstein": return "nach dem Meilenstein"
    if w in ("startbar", "offen", "in Arbeit", "wartet", "Chef", "ruht", "Dauer") and altes_system(d["titel"], d["stand"], d["nr"]):
        return "ruht (424: altes SRD-System)"
    return None

# 1538 Freigabe ab 40 $ fällt (Archiv „Dollar-Freigabe weg“ 20.11., 08:19; 1871 Stilllegung C (g)): Laufbremse und Höchstdauer je Auftrag in lauf.py.

def blocker(nr, rest=None, chef=None, thema=""):
    """Kompatibel zu früher: Grund der Listenzeile nr, sonst None."""
    for d in zeilen_liste():
        if d["nr"] == nr: return sperre(d)
    return None

# ---------------------------------------------------------------- je Rolle

WIEDERHOLT = re.compile(r"\bwiederholt\b", re.I)
_FREMD = None

def fremd_wartend():
    """Nummer → Rollen, deren offene Muss-Zeile auf diese Nummer wartet (190.3)."""
    global _FREMD
    if _FREMD is not None: return _FREMD
    _FREMD = {}
    besitz = {d["nr"]: d["besitzer"] for d in zeilen_liste()}
    for d in zeilen_liste():
        if d["kl"] != "M" or d["wort"] == "erledigt": continue
        for t in offen_warte(d):
            if art(t) == "nr" and besitz.get(nr_teil(t)) not in (None, d["besitzer"]):
                _FREMD.setdefault(nr_teil(t), []).append(d["besitzer"])
    return _FREMD

def jetzt_zeile(d):
    return bool(d.get("eilt")) or "„jetzt“" in d["titel"] + d["stand"]  # 1893: Kl. Eilt der neuen Liste

def plan(rolle):
    """[(nr, kl, titel, d, grund)] der Rolle in Vorrangfolge: eigene Zeilen (ohne erledigt), danach fremde, die auf die Rolle warten
    (grund None = startbar). Fremde Zeilen haben d["fuer"] = Besitzer."""
    f = fremd_wartend()
    eigen, fremd = [], []
    for d in zeilen_liste():
        if d["wort"] == "erledigt" or d["nr"] in SONDER and d["besitzer"] != rolle: continue
        if d["besitzer"] == rolle:
            kl = "M" if d["nr"] in f and d["kl"] != "–" else d["kl"]
            mischen = " (1311: Werkzeug gebaut auf %s, nicht auf main: nach grünem Lauf jetzt mischen, ohne Test des Chefs; dann Diogenes „greift“)" % d["zweig"] if b_nicht_auf_main(d) else ""
            h = liegt_ohne_vorlage(d)
            if h is not None: mischen = vorlage_auftrag(d, h); kl = "M" if kl not in ("–", "-") else kl  # 1504: Vorlegen ist Muss (auch für die Aushilfe, 433)
            if ohne_rueckmeldung(d): mischen = RUECKMELDUNG_AUFTRAG
            try: stufe_von(d); g = sperre(d)
            except UnbekannteKlasse as e: g = str(e)  # 2066: laut (lauf.py WARNUNG-LAUT), nie still als Kür
            eigen.append((d["nr"], kl, d["titel"] + mischen, d, g))
        elif rolle in offen_warte(d) or rolle == "Diogenes" and b_gebaut(d) and not b_offen_streng(d) and not b_nicht_auf_main(d):  # 724 A, 1221
            # die Rolle ist dran, sobald alle übrigen Teile des Felds erfüllt sind (z. B. „Diogenes, 625“: prüfen nach Build 269);
            # ruht die Zeile (ruht, Dauer, nach Meilenstein, aufgeteilt, Idee), ruht sie auch für die Rolle (D80.5)
            rest = [t for t in offen_warte(d) if art(t) != "rolle"]
            w = d["wort"] if d["wort"] in ("ruht", "Dauer", "nach Meilenstein", "aufgeteilt", "Idee") else "startbar"
            grund = sperre(dict(d, wort=w, zusatz=d["zusatz"] if w != "startbar" else "", warte=rest)) if rest or w != "startbar" else None
            fremd.append((d["nr"], d["kl"], d["titel"] + " (für %s)" % d["besitzer"], dict(d, fuer=d["besitzer"]), grund))
    # D80.5: fremde Arbeit hinter der letzten eigenen startbaren Zeile derselben Stufe (Muss, Kür, nach Meilenstein, Pflege), nicht ganz
    # ans Ende; den eigenen Vorrang behält die Rolle, ihre Stelle in einer fremden Reihe kennt die Liste nicht
    folge = blockfolge()
    def _rang(z):
        try: return rang(z[3], folge=folge)
        except UnbekannteKlasse: return (99, 0)
    eigen.sort(key=_rang)  # 2066: eigene Zeilen nach dem einen Schlüssel (Stufe, Block), sonst Listenfolge
    def stufe(z):
        if z[0] in SONDER: return 3
        if "fuer" not in z[3] and z[3]["wort"] == "nach Meilenstein": return 2
        return 0 if z[1] == "M" else 1
    zs = list(eigen)
    for z in sorted(fremd, key=lambda x: x[1] != "M"):
        pos = max([k + 1 for k, e in enumerate(zs) if ("fuer" in e[3] or e[4] is None) and stufe(e) <= stufe(z)]
                  or [k + 1 for k, e in enumerate(zs) if stufe(e) < stufe(z)] or [0])
        zs.insert(pos, z)
    w = [z for z in zs if WIEDERHOLT.search(z[2]) and z[1] == "M"]  # D84.2: nur Muss; 620.1 A (Chef 07.11., 21:00): wiederholte Funde vor allem anderen, nur „jetzt“ davor
    if w:
        rest = [z for z in zs if z not in w]
        k = 0
        while k < len(rest) and jetzt_zeile(rest[k][3]): k += 1
        zs = rest[:k] + w + rest[k:]
    v = [z for z in zs if "fuer" not in z[3] and VORLAGE_MARKE in z[2]]  # 1504 (D286.1): Vorlegen nach 1312 vor jedem anderen Muss, nur „jetzt“ und Wiederholtes davor
    if v:
        rest = [z for z in zs if z not in v]
        k = 0
        while k < len(rest) and (jetzt_zeile(rest[k][3]) or rest[k] in w): k += 1
        zs = rest[:k] + v + rest[k:]
    n = ungetestet(rolle)
    if n >= GRENZE_UNGETESTET:  # 620.1 B (Chef 08.11., 10:55/10:57): bis zum Test kein neues Muss, außer wiederholt, „jetzt“, Rückläufer
        g = "Sperre 620.1 B: %d ungetestete Muss, erst gemeinsamer Build und Test" % n
        offen = ungetestet_zeilen(rolle)
        def sperre_779(z):  # 779 (Chef 09.11., 17:30): nur Arbeit, die sich mit Ungetestetem überschneidet (Nummer, Ort/Figur im Titel, Datei)
            if not (z[4] is None and z[1] == "M" and "fuer" not in z[3] and neu_gesperrt(z)): return None
            mit = ueberschneidung(z[3], offen)
            return "%s; überschneidet sich mit %s" % (g, mit) if mit else None
        zs = [z[:4] + (sperre_779(z),) if sperre_779(z) else z for z in zs]
    inhalt = lesen(VORRAT.get(rolle, ""))  # 1246: Halt nur für genannte Nummern; Pause ohne Datum und Nummern nur für die Kür
    h = halt(inhalt)
    if h: zs = [z[:4] + ("Halt (Vorrat oben)",) if z[4] is None and "fuer" not in z[3] and ist_frei(z[0], h) else z for z in zs]
    if pause_ohne_datum(inhalt): zs = [z[:4] + ("Pause ohne Datum, nur Muss",) if z[4] is None and z[1] != "M" else z for z in zs]
    zs = [z[:4] + (w,) if z[4] in (None, "nach dem Meilenstein") and (w := planer_wartet(z[0])) else z for z in zs]  # 2006
    return [z for z in zs if z[1] not in ("–", "-")]

def planer_wartet(nr):
    """2006 (Sokrates 23.11., 19:02): „wartet auf <Nr>-Ü<k> (Arbeitsplaner)“, solange in docs/vorgang/<nr>.md eine Übergabe an den
    Arbeitsplaner nicht erledigt ist (uebergabe.planer_wartet, dieselbe Prüfung wie lauf.ruecklaeufer_offen); sonst None."""
    if not re.match(r"B?\d", str(nr)): return None
    import uebergabe
    return uebergabe.planer_wartet(lesen(os.path.join("vorgang", "%s.md" % nr)))

GRENZE_UNGETESTET = 6

def ungetestet(rolle):
    """620.1 B: eigene Muss-Zeilen eines Teams, gebaut oder zu testen; der Sammelbuild selbst (Zweig claude/build-…) zählt nicht,
    Bereich B auch nicht (1128 A, Chef 13.11., 13:36: Werkzeuge schließt Diogenes mit „greift“, der Chef testet sie nie)."""
    if rolle not in BAUTEAMS: return 0
    return len(ungetestet_zeilen(rolle))

def ungetestet_zeilen(rolle):
    """1129 A 2 (Chef 13.11., 13:59): nur Zeilen, die in einem Build auf den Test warten; fertig ohne Build sperrt nichts,
    denn kein Test des Chefs löste sie (die Sperre hing an 30 Zeilen ohne Build). Sie fahren im nächsten Sammelbuild mit
    (ohne_build_zeilen, Ausgabe in --stand)."""
    return [d for d in fertig_zeilen(rolle) if (d.get("build") or "").strip() not in ("", "–", "-")]


def fertig_zeilen(rolle):
    return [d for d in zeilen_liste() if d["besitzer"] == rolle and d["kl"] == "M" and d["wort"] in ("gebaut", "zu testen")
            and not (d.get("zweig") or "").startswith("claude/build-")
            and not (d.get("bereich") or "").startswith("B ")]


def ohne_build_zeilen(rolle):
    """1129 A 2: fertig, aber in keinem Build — Pflicht im nächsten Sammelbuild."""
    return [d for d in fertig_zeilen(rolle) if (d.get("build") or "").strip() in ("", "–", "-") and not ohne_rueckmeldung(d)]  # 1332: die sind startbar

# 779: Wörter, die in fast jedem Titel eines Teams stehen und allein keine Überschneidung machen (Dorf, Höhle: ganzes Gebiet eines Teams)
ALLGEMEIN = {"kampf", "mars", "chef", "build", "held", "helden", "gegner", "alt", "neu", "spiel", "test", "idee", "werte", "regel",
             "regeln", "zeile", "fehler", "prüfen", "brs", "text", "texte", "bild", "stand", "kapitel", "nach", "ohne", "statt", "beim",
             "dorf", "höhle", "testmenü", "gibt", "kein", "keine", "allein", "halt", "zurück", "sieht", "wirkt", "zeigt", "läuft", "geht",
             "ganz", "ganze", "sichtbar", "richtig", "bleibt", "nimmt", "macht", "steht", "gegen", "grund", "eine", "einen", "einer", "nicht", "immer", "wieder", "mehr", "auch", "noch", "dann", "aber", "oder", "unter", "über",
             "jede", "jeden", "jeder", "jedes", "einmal", "design", "hinweis"}  # 792: Allerweltswörter ohne Thema (D114.1)

def _woerter(t):
    t = re.sub(r"\([^)]*\)", " ", t)  # Klammern sind meist Herkunft („Chef 07.11., t268“), nicht Inhalt
    t = t.lower().translate(str.maketrans("äöüß", "aous"))
    return {w for w in re.findall(r"[a-z]{4,}", t) if w not in {x.translate(str.maketrans("äöüß", "aous")) for x in ALLGEMEIN}}

BEUGUNG = {"e", "en", "es", "s", "n", "er", "ern", "ens"}
KEIN_NAME = {"greifen", "greife"}  # 970 (b): Verb, nicht der Greif

def _gleich(a, b):
    """Beugung wie „wolf/wolfe“, „aldric/aldrics“, kein Wortteil wie „schwert/schwertarm“ (792); 970 (b): nur echte Endungen,
    also nicht „greift/greif“, „lage/lager“."""
    if a == b: return True
    k, l = sorted((a, b), key=len)
    return len(k) >= 4 and l.startswith(k) and l[len(k):] in BEUGUNG and l not in KEIN_NAME

# 965 (Chef 11.11., 14:56 „hat jeder einen Job?“): Titelwörter zählen nur als Ort oder Figur; Kurzformen, die in den Quellen nur
# zusammengesetzt stehen („Riesenratte“, „Goblin-Späher“)
NAMEN_EXTRA = {"ratte", "ratten", "fledermaus", "spinne", "egel", "schnecke", "hundertfusser", "spaher", "schurke", "grabhund",
               "untote", "lager", "teich", "schenke", "schlagbaum", "lagerfeuer", "kessel", "hutte"}
# Wörter aus Namen wie „Der alte Kael“, „Haus des Ältesten“, „Bauer Bram“, die allein keine Figur und keinen Ort meinen
NAMEN_AUS = {"alte", "bosse", "eigenes", "graue", "grauen", "haus", "norden", "sohn", "tisch", "tiefer", "kapitelende", "schlafenden",
             "handler", "bauer", "bruder", "schwester", "wache", "jager", "hauptmann", "wald"}  # „wald“ auch in WALD_M, Waldläufer
_NAMEN = None

def namen():
    """965: Orte und Figuren von Kapitel 1 aus LISTE-FIGUREN.md (Spalten Figur und Ort) und PROJEKTPLAN.md 2.13–2.16 (Gegner, Orte,
    Stationen, Leute), dazu NAMEN_EXTRA; Wörter wie _woerter."""
    global _NAMEN
    if _NAMEN is None:
        n = set(NAMEN_EXTRA)
        for z in lesen("LISTE-FIGUREN.md").split("## Abnahmelisten")[0].splitlines():
            s = [x.strip() for x in z.strip().strip("|").split("|")]
            if z.startswith("|") and len(s) > 2 and s[0] not in ("Figur",) and not s[0].startswith("---"):
                n |= _woerter(s[0] + " " + s[-1])
        p = lesen("PROJEKTPLAN.md")
        m = re.search(r"\*\*2\.13\*\*(.*?)\*\*2\.17\*\*", p, re.S)
        for x in re.findall(r"\[[ x]\] ([^·:\n(]+)", m.group(1) if m else ""):
            n |= _woerter(x)
        _NAMEN = n - NAMEN_AUS
    return _NAMEN

def _namen_im(t):
    return {w for w in _woerter(t) if any(_gleich(w, n) for n in namen())}

_GIT = {}

def _git(*a):
    """git im Werkzeugordner; gemerkt je Aufruf (startbar ruft dieselben Paare je Rolle mehrfach)."""
    if a not in _GIT:
        import subprocess
        _GIT[a] = subprocess.run(["git", "-C", os.path.dirname(os.path.abspath(__file__))] + list(a), capture_output=True, text=True)
    return _GIT[a]

_DATEIEN = {}

_ZWEIGE = None

def _dateien(zweig):
    """Spieldateien, die die eigenen Commits des Zweigs ändern: Commits, die weder auf main noch auf einem anderen Zweig liegen,
    außer Zweigen, die auf diesem aufbauen (965, 970 (a): sonst teilt jeder gestapelte Zweig alle Dateien seiner Unterlage,
    auch einer, die keine Zeile der Liste trägt)."""
    global _ZWEIGE
    if not zweig or zweig in ("–", "-"): return set()
    if _ZWEIGE is None:  # einmal: alle Commits über main mit Eltern und Dateien, je Commit die Zweige, die ihn enthalten
        eltern, dateien, spitzen, enthalten = {}, {}, {}, {}
        for z in _git("log", "--format=%H %P", "--remotes=origin", "--not", "origin/main").stdout.splitlines():
            h, *p = z.split(); eltern[h] = p
        c = None
        for z in _git("log", "--name-only", "--format=@%H", "--remotes=origin", "--not", "origin/main").stdout.splitlines():
            if z.startswith("@"): c = z[1:]; dateien[c] = set()
            elif z and c: dateien[c].add(z)
        for z in _git("for-each-ref", "--format=%(objectname) %(refname:short)", "refs/remotes/origin").stdout.splitlines():
            h, r = z.split(" ", 1)
            if r.startswith("origin/claude/build-") or r in ("origin", "origin/HEAD") or h not in eltern: continue  # Sammelbuilds tragen fremde Zweige
            spitzen[r[len("origin/"):]] = h
            offen = [h]
            while offen:
                k = offen.pop()
                if r in enthalten.setdefault(k, set()): continue
                enthalten[k].add(r); offen += [e for e in eltern.get(k, []) if e in eltern]
        _ZWEIGE = (spitzen, enthalten, dateien)
    if zweig not in _DATEIEN:
        spitzen, enthalten, dateien = _ZWEIGE
        s = spitzen.get(zweig)
        auf = enthalten.get(s, set())  # Zweige, die auf diesem aufbauen
        eigen = [k for k, r in enthalten.items() if s and ("origin/" + zweig) in r and r <= auf]
        _DATEIEN[zweig] = {f for k in eigen for f in dateien.get(k, ()) if not re.match(r"(\.[^/]+|tools|docs|test|tests)/|.*(_test|test_)[^/]*$|.*\.md$", f)}
    return _DATEIEN[zweig]

def ueberschneidung(d, offen):
    """779: Text „702 (wolf)“ der ersten ungetesteten Zeile, mit der d sich überschneidet: nennt ihre Nummer, teilt einen Ort oder
    eine Figur im Titel (965: nicht mehr jedes Titelwort; Beugung wie _gleich), liegt auf ihrem Zweig (Stapel) oder teilt eine
    eigene geänderte Datei; sonst None."""
    wd = _namen_im(d["titel"]); fd = None
    for o in offen:
        if o["nr"] == d["nr"]: continue
        if re.search(r"(?<![\d.])%s(?![\d])" % re.escape(o["nr"]), d["titel"] + " " + " ".join(d.get("warte") or [])): return o["nr"]
        gleich = sorted(a for a in wd for b in _namen_im(o["titel"]) if _gleich(a, b))
        if gleich: return "%s (%s)" % (o["nr"], gleich[0])
        if d.get("zweig") not in (None, "", "–", "-"):
            oz = o.get("zweig")
            if oz not in (None, "", "–", "-") and oz != d["zweig"] and _dateien(oz) and \
                    _git("merge-base", "--is-ancestor", "origin/" + oz, "origin/" + d["zweig"]).returncode == 0:
                return "%s (Zweig liegt darauf)" % o["nr"]
            fd = _dateien(d["zweig"]) if fd is None else fd
            g = fd & _dateien(oz)
            if g: return "%s (%s)" % (o["nr"], sorted(g)[0].rsplit("/", 1)[-1])
    return None

def neu_gesperrt(z):
    """620.1 B: True für nicht angefangene Arbeit (auch „wartet“ mit erfülltem Feld), weder wiederholt noch „jetzt“ noch Rückläufer."""
    d = z[3]
    if d["wort"] == "in Arbeit": return False
    if d["titel"].startswith("Sammelbuild"): return False  # 774: die Sperre wartet auf diesen Build, darf ihn nicht selbst sperren
    if WIEDERHOLT.search(z[2]) or jetzt_zeile(d): return False
    if VORLAGE_MARKE in z[2]: return False  # 1504: Vorlegen bringt Ungetestetes in den Test, die Sperre wartet genau darauf
    return d.get("build") in ("", "–", "-", None)

def pause(inhalt):
    """„Pause bis TT.MM.[, HH[:MM] Uhr]“ in den ersten 14 Zeilen: Text, solange der Zeitpunkt nicht erreicht ist (D27.4).
    Nicht lesbares Datum sperrt vorsichtshalber und sagt es."""
    for z in inhalt.splitlines()[:14]:
        m = re.search(r"Pause bis (?:\w{1,3},? )?(\d\d)\.(\d\d)\.(?:,? (\d\d)(?::(\d\d))?(?: Uhr)?)?", z)
        if m:
            try:
                bis = datetime.datetime(JETZT.year, int(m.group(2)), int(m.group(1)), int(m.group(3) or 0), int(m.group(4) or 0))
            except ValueError: return m.group(0)[10:] + " (nicht lesbar)"
            if bis > JETZT: return m.group(0)[10:]
    return None  # 1246: Pause ohne Datum sperrt nicht mehr die ganze Rolle, sondern nur die genannten Nummern (halt), ohne Nummern nur die Kür

def _kopf_pause_ohne_datum(inhalt):
    for z in inhalt.splitlines()[:14]:
        if "Pause bis" in z and not re.search(r"Pause bis (?:\w{1,3},? )?\d\d\.\d\d\.", z) and z.lstrip().startswith(("**Pause", "Pause")):
            return z
    return None

NUMMER = re.compile(r"(?<![\w.])(\d{2,4}(?:\.\d+)?[a-z]?(?:\.\d+)?)(?![\w:])")

def halt(inhalt):
    """1246 (Chef 14.11., 10:28: „wenn ich nachts schlafe und ihr alle aufeinander wartet …“): Nummern, die angehalten sind:
    „Halt nur für 1072, 709, …“ oben im Vorrat (bis zur ersten Klammer) oder eine Pause ohne lesbares Datum, die Nummern nennt
    (Datum und Uhrzeit zählen nicht). Nur diese Zeilen sind gesperrt, alles andere bleibt startbar."""
    for z in inhalt.splitlines()[:14]:
        m = re.match(r"\s*\**Halt(?: nur)? für:?\s*([^(]*)", z)
        if m: return NUMMER.findall(m.group(1).split("**")[0])
    z = _kopf_pause_ohne_datum(inhalt)
    if z:
        rein = re.sub(r"\d\d\.\d\d\.(?:\d{2,4})?|\d\d?:\d\d", " ", z)
        return NUMMER.findall(rein)
    return []

def pause_ohne_datum(inhalt):
    """1246: Pause ohne lesbares Datum und ohne Nummern: Text; sperrt nur die Kür, Muss bleibt startbar (sonst Stillstand über Nacht)."""
    z = _kopf_pause_ohne_datum(inhalt)
    return z.strip()[:60] if z and not halt(inhalt) else None

def pause_frei(inhalt):
    """870.17 (870b A, Chef 10.11., 16:08): „frei für: 870.x, 709, …“ in der Pause-Zeile; diese Nummern bleiben trotz Pause
    startbar („870.x“ = alle 870.<k>), sonst nichts. Ohne Angabe []."""
    for z in inhalt.splitlines()[:14]:
        if "Pause bis" in z:
            m = re.search(r"frei für:?\s*([0-9][0-9A-Za-z., ]*)", z)
            return [x for x in re.split(r"[,\s]+", m.group(1).strip(" .")) if x] if m else []
    return []

def ist_frei(nr, frei):
    return any(nr == f or (f.endswith(".x") and nr.startswith(f[:-1])) for f in frei)

LIEGT_ROLLEN = ["Tom", "Jerry", "Spike", "Diogenes", "Homer", "Perikles"]  # wie lauf.START_REIHE; Sokrates und Ford startet nie der Vorrat

def startbares_muss():
    """891 (654, Chef 10.11., 17:15): {(Rolle, Nr)} startbarer Muss-Zeilen nach Pause und „frei für“ (wie lauf.stand). Läuft keine
    Sitzung der Rolle, „liegt“ die Zeile: wer sie startbar gemacht hat, meldet es Ford sofort (vorgang.py, LISTE-BETRIEB.md „Meldungen an Ford“)."""
    aus = set()
    for datei, rolle in ROLLEN:
        if rolle not in LIEGT_ROLLEN: continue
        inhalt = lesen(datei)
        m = [z for z in plan(rolle) if z[1] == "M" and not z[4]]
        if pause(inhalt) and pause_frei(inhalt):  # 1364: Pause ohne „frei für“ hält nur die Kür
            frei = pause_frei(inhalt)
            m = [z for z in m if ist_frei(z[0], frei)]
        aus |= {(rolle, z[0]) for z in m}
    return aus

def kuer_ruht():
    """2052 (Chef 26.11., 12:33): Zahl der startbaren Muss- und Eilt-Zeilen über alle Besitzer ohne Disponent (Pause wie lauf.stand).
    Über 0: Ausgaben an den Disponenten zeigen Kür nur als Zahl („Kür: n ruht“), --alle zeigt sie. Auftrag und Laufbremse prüft
    erst lauf.py (lauf.muss_startbar)."""
    nrs = set()
    for datei, rolle in besitzer_reihe():
        if rolle == "Disponent": continue
        inhalt = lesen(datei) if datei else ""
        m = [z for z in plan(rolle) if z[1] == "M" and not z[4]]
        if pause(inhalt) and pause_frei(inhalt): m = [z for z in m if ist_frei(z[0], pause_frei(inhalt))]
        nrs |= {z[0] for z in m}
    return len(nrs)

UEBERNAHME = {"Tom": "Jerry", "Jerry": "Tom"}  # Spielteams für Sammelbuild und „OHNE BUILD“ (317, 1129 A 2); Übernahme 1364 fällt (1871)
BAUTEAMS = ("Tom", "Jerry", "Spike")  # 1328.2: Sperre 620.1 B und gemeinsamer Build für alle drei
GERAET = re.compile(r"Test|Gerät|Build|APK", re.I)

# 1364 Übernahme Tom ↔ Jerry fällt (1871 Stilllegung C; Disponent teilt jeden Auftrag zu, G:130, G:498).

def loesen(schreiben=False):
    """Automatik A über die ganze Liste: [(Nr, Besitzer, erfüllte Teile, neuer Stand)]; mit schreiben die Liste ändern."""
    aus = []
    p = os.path.join(DOCS, LISTE)
    text = lesen(LISTE); L = text.split("\n")
    for d in vorgangsliste(text):
        r = loesbar(d)
        if not r: continue
        rest, stand, weg = r
        aus.append((d["nr"], d["besitzer"], weg, stand))
        if schreiben:
            n = dict(d, warte=rest)
            if stand: n["stand"] = stand
            L[d["i"]] = zeile_text(n)
    if schreiben and aus:
        open(p, "w", encoding="utf-8").write("\n".join(L)); liste_merken(DOCS); neu_laden()
    return aus

# 827 A, Bau 828 (Chef 10.11., 07:10): „festgefahren“ = zwei Rückläufer des Chefs oder über 30 $ Kosten; jede weitere Sitzung zu so
# einem Vorgang startet lauf.py ab STARK_AB einmal auf STARK_MODELL (Marke „stärkstes Modell TT.MM.“ am Titel); Auswertung nach drei Vorgängen (Sokrates).
# Rückläufer = Marke „zurück t<n>[, t<m>…]“ im Titel: setzt vorgang.py build <n> bei ✗; Funde außerhalb einer Prüfliste von Hand (Build des Chefs).
STARK_AB = datetime.datetime(2099, 1, 1, 0, 0)  # Berliner Zeit; aus (Chef 13.11., 22:08: „wir nehmen kein neues Modell Fable“, statt dessen Aufwand hoch je Aufgabe, 827.1)
STARK_MODELL = "fable"
STARK_KOSTEN = 30.0
STARK_RUECK = 2
STARK_ROLLEN = ("Tom", "Jerry", "Spike")  # Bauarbeit (Spike, Tuffy auf deren Zeilen); Beratung und Abläufe starten nicht über die Zeilenregel
STARK_MARKE = re.compile(r"stärkstes Modell \d")  # 827 A: eine Sitzung je Vorgang, danach Auswertung
RUECK = re.compile(r"zurück ((?:t\d+(?:, )?)+)")

def rueck_builds(titel):
    """Builds aus der Marke „zurück t269, t272“ im Titel, sortiert, ohne Doppelte."""
    m = RUECK.search(titel or "")
    return sorted({int(x) for x in re.findall(r"t(\d+)", m.group(1))}) if m else []

def rueck_marke(titel, n):
    """Titel mit Build n in der Marke „zurück …“ (angehängt oder ergänzt)."""
    b = rueck_builds(titel)
    if int(n) in b: return titel
    neu = "zurück " + ", ".join("t%d" % x for x in sorted(b + [int(n)]))
    return RUECK.sub(neu, titel, count=1) if b else "%s · %s" % (titel.rstrip(), neu)

def kosten_wert(k):
    m = re.search(r"\d+(?:,\d+)?", (k or "").replace(".", ""))
    return float(m.group(0).replace(",", ".")) if m else 0.0

def festgefahren(d):
    """Grund („2 Rückläufer (t269, t272)“, „41,37 $“) oder None; nur offene Arbeit."""
    if not d or d.get("besitzer") not in STARK_ROLLEN or d.get("wort") in ("erledigt", "ruht", "Idee", "nach Meilenstein", "Dauer") or d.get("kl") not in ("M", "K", "M?"): return None
    b = rueck_builds(d.get("titel")); k = kosten_wert(d.get("kosten"))
    g = (["%d Rückläufer (%s)" % (len(b), ", ".join("t%d" % x for x in b))] if len(b) >= STARK_RUECK else []) + ([d["kosten"]] if k > STARK_KOSTEN else [])
    return ", ".join(g) or None

# ---------------------------------------------------------------- 1137.2 Wächter Vollzug
VOLLZUG_AB = datetime.date(2026, 11, 13)   # 1137 (Chef 13.11., 14:03): gilt für Einträge ab heute
BIS = re.compile(r"\bbis (\d{1,2})\.(\d{1,2})\.,? (\d{1,2}):(\d\d)")
NUMMER = re.compile(r"(?<![\w.:])(\d{2,4}(?:\.\d+)?[a-z]?(?:\.\d+)?)(?![\w.:])")   # nicht 14 aus 14:03


def vollzug_gemeldet(nr, text=None):
    """1137.1 (1): Vollzugsmeldung „Vollzug <Nr>: … Geprüft an: <Commit|Lauf>“ in einer Commit-Nachricht der letzten Woche, im
    Protokoll, in einem Vorrat, im Tagesbericht oder im Vorgangsarchiv. Die Vorlage der Zeile („Geprüft an: <Commit>“ mit spitzen
    Klammern) zählt nicht, sonst meldete der Auftragstext seinen eigenen Vollzug."""
    if text is None:
        text = vollzug_quelle()
    for m in re.finditer(r"Vollzug\s+" + re.escape(nr) + r"(?![.\w])([^\n]*)", text):   # 1137.2 (a): 1129.3 ist nicht 1129
        if re.search(r"Geprüft an:\s*[0-9A-Za-z]", m.group(1)):
            return True
    return False


def vollzug_offen(archiv_text=None, jetzt=None):
    """1137.2 (Chef 13.11., 14:03): Archiveinträge ab 13.11. mit Folgevorgängen und Stichtag („bis TT.MM., HH:MM“), deren
    Stichtag vorbei ist und zu deren Folgevorgängen keine Vollzugsmeldung vorliegt. Liefert [(Empfehler, Nr., Stichtag, [offene Nr.])]."""
    jetzt = jetzt or datetime.datetime.now()
    nummern = {d["nr"] for d in zeilen_liste()} | set(archiv())
    verworfen = {d["nr"] for d in zeilen_liste() if d["wort"] == "verworfen"}
    termin = {}   # eigener Termin einer Zeile (wartet auf TT.MM.[ HH:MM])
    for d in zeilen_liste():
        for t in (d.get("warte") or []):
            mt = re.match(r"(\d{1,2})\.(\d{1,2})\.(?:,? ?(\d{1,2}):(\d\d))?$", str(t).strip())
            if mt:
                try:
                    j = jahr_von(int(mt.group(1)), int(mt.group(2)))
                    termin[d["nr"]] = datetime.datetime(j.year, j.month, j.day, int(mt.group(3) or 23), int(mt.group(4) or 59))
                except ValueError:
                    pass
    getestet = set(getestete_builds())
    for d in zeilen_liste():   # wartet eine Zeile auf den Test eines Builds, der noch nicht getestet ist, ist sie nicht fällig
        for t in (d.get("warte") or []):
            mb = re.match(r"t(\d+)$", str(t).strip())
            if mb and mb.group(1) not in getestet:
                termin[d["nr"]] = datetime.datetime.max
    gemeldet = None
    aus = []
    for z in (lesen("VORGANGSARCHIV.md") if archiv_text is None else archiv_text).splitlines():
        m = re.match(r"- \*\*([0-9A-Za-z][0-9A-Za-z.]*?)(?:,|\*\*| )", z)
        t = ZEIT.search(z)
        b = BIS.search(z)
        if not (m and t and b):
            continue
        try:
            wann, stichtag = _zeit(t), _zeit(b)
        except ValueError:
            continue
        if wann.date() < VOLLZUG_AB or stichtag > jetzt:
            continue
        e = re.search(r"\((?:Nutzer; )?(?:Vorschlag|Votum|Vorentscheid) ([A-ZÄÖÜ][\wäöüß ]*?)(?:,|\)|$)", z)
        empfehler = e.group(1).strip() if e else "Sokrates"
        # 1137.2 (d, Sokrates 15:41): Unternummern nur für Nummern zwischen „zuerst“ und „bis“; ein bloßer Bezug („zu 1128 A“) zählt nicht
        mz = re.search(r"\bzuerst\b(.*?)\bbis \d", z)
        eltern = set(NUMMER.findall(mz.group(1))) if mz else set()
        # 1137.2 (d): ein Bezug („zu 1128 A“, „nach 1077“, „aus 1140“) ist kein Folgevorgang
        bezug = set(re.findall(r"\b(?:zu|nach|aus|wie|siehe)\s+(\d{2,4}(?:\.\d+)?[a-z]?)(?![\w.:])", z)) | set(re.findall(r"(?<![\w.:])(\d{2,4}(?:\.\d+)?) [A-DW]\d?\b", z))
        folge = []
        for n in dict.fromkeys(NUMMER.findall(z)):
            if n not in nummern or (n in bezug and n != m.group(1) and n not in eltern):
                continue
            if n == m.group(1):
                # 1137.2 (c, Sokrates 15:41; 1173 Perikles, 1170 Perikles): die eigene Nummer zählt, wenn sie ein offener Vorgang
                # eines anderen als des Empfehlers ist
                if any(d["nr"] == n and d["besitzer"] != empfehler and d["wort"] not in ("erledigt", "verworfen") for d in zeilen_liste()):
                    folge.append(n)
                continue
            # 1137.2 (b): ein Elternvorgang („zuerst 1128, 1129 bis …“) steht für seine Unternummern, auch erledigte; eine
            # Unternummer mit eigenem späterem Termin (1129.4 Mo 16.11.) ist bis dahin nicht fällig
            kinder = sorted(k for k in nummern if k.startswith(n + ".") and not (k in termin and termin[k] > stichtag)) if n in eltern else []
            if not kinder and n in termin and termin[n] > jetzt:
                continue   # 1137.2 (e, Sokrates 16:04): direkt genannt mit eigenem späterem Termin (1172 Mo 16.11.) ist bis dahin nicht fällig
            folge += kinder or [n]
        folge = [n for n in dict.fromkeys(folge) if n not in verworfen]
        if not folge:
            continue
        if gemeldet is None:   # Quellen einmal lesen
            gemeldet = vollzug_quelle()
        offen = [n for n in folge if not vollzug_gemeldet(n, gemeldet)]
        if offen:
            aus.append((empfehler, m.group(1), stichtag, offen))
    return aus


def vollzug_quelle():
    """Text, in dem vollzug_gemeldet sucht (Protokoll, Vorräte, Archiv, Tagesbericht, Commit-Nachrichten der letzten Woche)."""
    text = "\n".join(lesen(d) for d in ["ARBEIT-BETRIEB.md", "VORGANGSARCHIV.md", "ARBEIT-TAGESBERICHT.md",
                                        os.path.join("..", "CHANGELOG.md")] + list(VORRAT.values()))
    try:
        text += subprocess.run(["git", "-C", os.path.dirname(DOCS), "log", "--since=7 days", "--format=%B"],
                               capture_output=True, text=True, timeout=20).stdout
    except (OSError, subprocess.SubprocessError):
        pass
    return text


def festgefahrene():
    return [(d, festgefahren(d)) for d in zeilen_liste() if festgefahren(d)]

def main():
    alle = "--alle" in sys.argv
    stand = "--stand" in sys.argv
    md = "--md" in sys.argv
    falsch = 0
    info = {}
    if "--liegt" in sys.argv:  # 891: startbares Muss je Rolle; „liegt“, wenn keine Sitzung der Rolle läuft (das weiß nur list_sessions)
        for r, nr in sorted(startbares_muss()): print("LIEGT %s %s (wenn keine Sitzung %s läuft)" % (r, nr, r))
        return
    if "--leichen" in sys.argv:  # 1188 (zu 1189): Funde je Besitzer; Zahl dahinter = Tage ohne Bewegung (Vorgabe URTEIL_TAGE)
        i = sys.argv.index("--leichen"); n = sys.argv[i + 1] if len(sys.argv) > i + 1 and sys.argv[i + 1].isdigit() else URTEIL_TAGE
        for wer, je in leichen(tage=int(n)).items():
            for art_, nrn in je.items(): print("LEICHE %s · %s (%d): %s" % (wer, art_, len(nrn), ", ".join(nrn)))
        return
    if "--urteile" in sys.argv:  # 1192 (1189 A): Chefurteile der letzten n Stunden (Vorgabe 48) gegen die Zeile derselben Nummer
        i = sys.argv.index("--urteile"); n = sys.argv[i + 1] if len(sys.argv) > i + 1 and sys.argv[i + 1].isdigit() else 48
        for w, kopf, je in urteile(int(n)):
            print("URTEIL %s · %s → %s" % (w.strftime("%d.%m., %H:%M"), kopf[:90],
                  "; ".join("%s %s%s" % (nr, ort, (": " + st) if st else "") for nr, ort, st in je) or "keine Nummer"))
        return
    if "--loesen" in sys.argv:
        for nr, wer, weg, st in loesen(True): print("GELÖST %s (%s): wartet auf %s erfüllt%s" % (nr, wer, ", ".join(weg), (" → " + st) if st else ""))
    if md: print("## Offen je Rolle\n\nVom Werkzeug gerechnet (`tools/startbar.py --md`, 167.10), Stand %s; „startbar“ heißt: nichts hält die Zeile auf, eine laufende Sitzung kennt das Werkzeug nicht.\n" % datetime.date.today().strftime("%d.%m."))
    else: print("Startbar am %s (Systemdatum):" % datetime.date.today().strftime("%d.%m."))
    fehler = pruefen_liste()
    if not zeilen_liste():
        print("  UNLESBAR: %s ohne Tabelle (Kopf %s oder %s)" % (LISTE, KOPF, KOPF_NEU)); sys.exit(1)
    ruht = 0 if alle or md else kuer_ruht()  # 2052
    if ruht: print("  NUR MUSS: %d Muss/Eilt startbar, Kür ruht (2052; --alle zeigt sie)" % ruht)
    for datei, rolle in besitzer_reihe():
        inhalt = lesen(datei)
        zs = plan(rolle)
        sperr = {z[0]: z[4] for z in zs}
        warn = ""
        unles = sorted({nr for nr, _ in fehler if any(d["nr"] == nr and d["besitzer"] == rolle for d in zeilen_liste())})
        if unles: warn += "  UNLESBAR (Liste): " + ", ".join(unles)
        p = pause(inhalt)
        frei = pause_frei(inhalt) if p else []
        if p:  # 889, 892 (D148.1): Pause sperrt jede Zeile, die nicht unter „frei für“ steht, in jeder Ausgabe (auch --md, --stand)
            zs = [z if z[4] or (frei and ist_frei(z[0], frei)) or (not frei and z[1] == "M") else z[:4] + ("Pause, nicht frei" if frei else "Pause, nur Muss",) for z in zs]
            if not frei and any(z[1] == "M" and not z[4] for z in zs): p += ", nur Kür angehalten (1364)"  # Muss startet trotz Pause
        if frei: p += ", frei für " + ", ".join(frei)  # 870.17
        if md:
            print("**%s** – offen %d, Muss %d, startbar %d%s\n" % (rolle, len(zs), sum(1 for z in zs if z[1] == "M"), sum(1 for z in zs if not z[4]), (", PAUSE bis " + p) if p else ""))
            print("| Nr. | Kl. | Was | Stand |\n|---|---|---|---|")
            for nr, kl, thema, d, grund in zs:
                print("| %s | %s | %s | %s |" % (nr, kl, re.sub(r"\*\*|`|\|", "", thema)[:90].strip(), grund or "startbar"))
            print()
            continue
        if p: print("  %s: PAUSE bis %s%s" % (rolle, p, warn))  # Zahlen und Testzählung laufen weiter
        elif pause_ohne_datum(inhalt): print("  %s: PAUSE ohne Datum (nicht lesbar), sperrt nur die Kür; Datum oder „Halt nur für <Nr>“ setzen (1246)" % rolle)
        elif halt(inhalt): print("  %s: Halt nur für %s (1246)" % (rolle, ", ".join(halt(inhalt))))
        erstes = {"M": None, "K": None, "N": None}
        sperren = []
        for nr, kl, thema, d, b in zs:
            if b == "nach dem Meilenstein":  # 190.10: letzte Stufe vor Leerlauf
                sperren.append((nr, b))
                if erstes["N"] is None: erstes["N"] = (nr, kl, thema)
                continue
            if b: sperren.append((nr, b)); continue
            art_ = "M" if kl == "M" else "K"
            if erstes[art_] is None: erstes[art_] = (nr, kl, thema)
        if rolle in BAUTEAMS:
            # wie bisher alle eigenen Zeilen, die auf einen Test warten, auch die schon einem Build zugeordneten (D80.6)
            gebaut = sum(1 for z in zs if "fuer" not in z[3] and (z[4] or "").startswith("wartet auf Test"))
            info[rolle] = ([z for z in zs if not z[4]], gebaut, erstes["M"])
        def kurz(e):
            if not e: return "–"
            return "%s %s%s" % (e[0], re.sub(r"\*\*|`", "", e[2])[:70], (" ↑ Muss: %s wartet" % ", ".join(fremd_wartend()[e[0]])) if e[0] in fremd_wartend() else "")
        if (not p or frei) and ruht:  # 2052: Kür nur als Zahl
            print("  %s: Muss %s | Kür: %d ruht%s" % (rolle, kurz(erstes["M"]), sum(1 for z in zs if z[1] != "M" and not z[4]), warn))
        elif not p or frei: print("  %s: Muss %s | Kür %s%s%s" % (rolle, kurz(erstes["M"]), kurz(erstes["K"]), (" | nach dem Meilenstein " + kurz(erstes["N"])) if erstes["N"] else "", warn))
        if stand:
            print("      offen %d, Muss %d, startbar %d, gesperrt %d" % (len(zs), sum(1 for z in zs if z[1] == "M"), sum(1 for z in zs if not z[4]), len(sperren)))
        if alle:
            for nr, b in sperren: print("      nicht startbar: %s: %s" % (nr, b))
        elif sperren:
            print("      nicht startbar: " + "; ".join("%s: %s" % s for s in sperren[:6]) + (" …" if len(sperren) > 6 else ""))
    if not md:
        mf = ["%s (%s)" % (z[0], rolle) for _, rolle in besitzer_reihe() for z in plan(rolle) if z[1] == "M?" and not z[4]]
        if mf: print("  M? für den Disponenten (lauf.py gibt sie als Zeile KLASSE aus, 1871): " + ", ".join(mf))
        teams = [r for r in BAUTEAMS if r in info]
        if all(r in info for r in UEBERNAHME) and sum(info[r][1] for r in teams) >= 4:  # 317: ab 4 fertigen Punkten aller Teams bittet der Erste
            print("  Gemeinsamer Build: %s warten auf Test (ab 4 bittet der Erste, dann alle fertigen Zweige ohne Obergrenze; 317, Chef 07.11., 20:5x)%s" % (", ".join("%s %d" % (r, info[r][1]) for r in teams),
                  "".join("; Sperre 620.1 B für %s (%d ungetestete Muss)" % (r, ungetestet(r)) for r in teams if ungetestet(r) >= GRENZE_UNGETESTET)))
        if "--loesen" not in sys.argv:
            for nr, wer, weg, st in loesen(False): print("  GELÖST %s (%s): wartet auf %s erfüllt (schreibt lauf.py --sperre)" % (nr, wer, ", ".join(weg)))
        for wer, nr, stichtag, offen in vollzug_offen():  # 1137.2
            print("  VOLLZUG FEHLT %s (%s): Stichtag %s vorbei, keine Vollzugsmeldung zu %s (Telegram „Vollzug <Nr>: was gilt, "
                  "Geprüft an: <Commit>“; Fehlendes mit Ursache und neuem Termin an den Chef, 1137.1)"
                  % (nr, wer, stichtag.strftime("%d.%m., %H:%M"), ", ".join(offen)))
        for r in UEBERNAHME:  # 1129 A 2: fertig ohne Build fährt Pflicht im nächsten Sammelbuild
            ob = ohne_build_zeilen(r)
            if ob: print("  OHNE BUILD %s (%d, Pflicht im nächsten Sammelbuild, 1129 A 2; sperrt nicht): %s"
                         % (r, len(ob), ", ".join(d["nr"] for d in ob[:12]) + (" …" if len(ob) > 12 else "")))
        lz = [d for d in zeilen_liste() if haengt(d)]  # 1332 (3): Ford liest --stand jeden Lauf und gibt sie dem Besitzer
        if lz: print("  LEICHE (1332: weder startbar noch Termin, Test, Person oder Zeile, die vorankommt; Ford: dem Besitzer in den Vorrat): %s"
                     % "; ".join("%s %s: %s" % (d["nr"], d["besitzer"], sperre(d)) for d in lz[:15]))
        ff = festgefahrene()
        if ff: print("  Festgefahren (827.1: mehr Leistung nur mit „Nachfolger: … (Aufwand hoch, weil …)“): %s" % ("; ".join("%s %s: %s%s" % (d["nr"], d["besitzer"], g, " (gehabt)" if STARK_MARKE.search(d["titel"]) else "") for d, g in ff)))
        for nr, f in fehler: print("  UNLESBAR %s: %s" % (nr, f))
    sys.exit(1 if fehler else 0)

if __name__ == "__main__":
    main()

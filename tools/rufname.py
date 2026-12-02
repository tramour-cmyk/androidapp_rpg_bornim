#!/usr/bin/env python3
"""Rufnamen (1739, Bauliste 1727 „Rufnamen“; VA „Rufname je Sitzung“ 20.11., 07:57, „Rufnamen im Alphabet“ 20.11., 08:04).

Jede Sitzung bekommt beim Start einen Vornamen aus fester Liste: je Tag (Berliner Zeit) in Startreihenfolge A, B, C …,
nie doppelt am Tag, nie der Name einer Spielfigur oder einer alten Rolle (Sperrliste, RF:13). Sokrates behält seinen Namen.
2036 (Chef 25.11., 18:04 „alle Fachkräfte haben Frauennamen und alle anderen Rollen … Männernamen“): Rolle in uebergabe.FACHPROFILE
→ Name aus WEIBLICH, jede andere (auch unbekannte) → MAENNLICH; Buchstabe weiter nach Zahl aller heute vergebenen Namen.
Vergeben wird von einem Werkzeug (`lauf.py`), nicht von einer Sitzung (P20:12).

Titelform START: „<Rufname> – <Nr>: <Thema> (TT.MM., HH:MM)“ (wie 436); 2041 d: „<Rufname> – <Status> – <Nr> – <Betreff>“
(titel(), Zeile TITEL aus vorgang.py). Der Bereich
einer Rufnamen-Sitzung ist der Besitzer des ersten Vorgangs im Titel (`bereich()`); so bleiben Kosten und Besetzung
ohne eigenes Verzeichnis zählbar.

    python3 tools/rufname.py [--rolle R] [Sitzungsdatei]   # nächster freier Rufname für Rolle R; Datei im Format der lauf.py-Eingabe (sonst stdin)
    python3 tools/rufname.py --pruefen         # Namensliste gegen die Sperrliste; Exit 1, wenn ein Buchstabe für ein Geschlecht keinen freien Namen hat
    python3 tools/rufname.py --titel "<Titel>" # Rufname und Bereich eines Titels

Rückwärtsverträglich: Titel mit altem Rollennamen liefern `aus_titel() is None`; Aufrufer behandeln sie wie bisher.
"""
import datetime
import glob
import json
import os
import re
import sys
from zoneinfo import ZoneInfo

BERLIN = ZoneInfo("Europe/Berlin")
HIER = os.path.dirname(os.path.abspath(__file__))
DOCS = os.path.join(HIER, "..", "docs")

# Feste Liste, je Buchstabe in Vergabefolge (ohne Q, X, Y). Bürovornamen, keine Fantasynamen, damit sie nie mit
# Spielfiguren verwechselt werden; die Sperrliste prüft das trotzdem bei jeder Vergabe.
# 2036: getrennt nach Geschlecht; MAENNLICH je Buchstabe der alte Name und zwei neue.
WEIBLICH = {
    "A": ["Anna", "Alma"], "B": ["Britta", "Bettina"], "C": ["Carla", "Clara"], "D": ["Dana", "Doris"], "E": ["Elke", "Erna"],
    "F": ["Frieda", "Fenja"], "G": ["Gerda", "Greta"], "H": ["Heike", "Hanna"], "I": ["Ida", "Ilse"], "J": ["Jana", "Jutta"],
    "K": ["Karla", "Katja"], "L": ["Lena", "Lotte"], "M": ["Marta", "Margit"], "N": ["Nora", "Nadine"], "O": ["Olga", "Oda"],
    "P": ["Paula", "Petra"], "R": ["Rita", "Ruth"], "S": ["Sabine", "Silke"], "T": ["Tanja", "Thea"], "U": ["Ulla", "Ute"],
    "V": ["Vera", "Viola"], "W": ["Wiebke", "Wanda"], "Z": ["Zora", "Zita"],
}
MAENNLICH = {
    "A": ["Arne", "Axel", "Alfred"], "B": ["Benno", "Bodo", "Burkhard"], "C": ["Conrad", "Clemens", "Christoph"],
    "D": ["Dirk", "Dieter", "Dennis"], "E": ["Emil", "Erik", "Egon"], "F": ["Fritz", "Frank", "Florian"],
    "G": ["Gustav", "Georg", "Günter"], "H": ["Hugo", "Holger", "Heiko"], "I": ["Ingo", "Ivo", "Ingolf"],
    "J": ["Jonas", "Jens", "Jürgen"], "K": ["Knut", "Klaus", "Kurt"], "L": ["Lutz", "Lars", "Lothar"],
    "M": ["Moritz", "Markus", "Michael"], "N": ["Nils", "Norbert", "Niklas"], "O": ["Otto", "Olaf", "Oskar"],
    "P": ["Pit", "Peter", "Patrick"], "R": ["Rudi", "Rolf", "Roland"], "S": ["Sven", "Stefan", "Steffen"],
    "T": ["Timo", "Thomas", "Torsten"], "U": ["Uwe", "Ulf", "Udo"], "V": ["Volker", "Viktor", "Valentin"],
    "W": ["Werner", "Walter", "Wolfgang"], "Z": ["Zeno", "Zacharias", "Zoltan"],
}
NAMEN = {b: WEIBLICH[b] + MAENNLICH[b] for b in WEIBLICH}  # beide Geschlechter; Erkennung (ALLE), Sperrliste
BUCHSTABEN = list(NAMEN)
ALLE = {n for ns in NAMEN.values() for n in ns} | {"Edda", "Ines", "Selma", "Inge", "Tilda", "Detlef", "Ralf", "Mira"}  # 2041: Mira; 2035: im Bestand vergeben, nicht in NAMEN; nur Erkennung, keine Vergabe

# Alte Rollen- und Sitzungsnamen (CLAUDE.md „Rollen“, startbar.BESITZER, Account); Sokrates bleibt, vergeben wird er nie.
ALTE_ROLLEN = {"Chef", "Sokrates", "Homer", "Perikles", "Diogenes", "Ford", "Tom", "Jerry", "Spike", "Tuffy", "Max", "Zentrale"}
# Wo Spielfiguren stehen: Aussehen (LISTE-FIGUREN.md) und alle Spieltexte (STORY-*.md).
FIGUREN_QUELLEN = ["LISTE-FIGUREN.md", "STORY-*.md"]

_SPERRE = {}
_ZEILEN = {}  # Vorgangsliste einmal je Aufruf (bereich() ohne zeilen)


def sperrliste(docs=None):
    """Namen aus NAMEN, die gesperrt sind: alte Rollen und jeder Name, der als ganzes Wort in einer Figurenquelle steht."""
    docs = docs or DOCS
    if docs in _SPERRE: return _SPERRE[docs]
    text = ""
    for muster in FIGUREN_QUELLEN:
        for p in sorted(glob.glob(os.path.join(docs, muster))):
            try: text += open(p, encoding="utf-8").read() + "\n"
            except OSError: pass
    gesperrt = {n for n in ALLE if n in ALTE_ROLLEN or re.search(r"(?<![\wÄÖÜäöüß])%s(?![\wÄÖÜäöüß])" % re.escape(n), text)}
    _SPERRE[docs] = gesperrt
    return gesperrt


def aus_titel(titel):
    """Rufname am Anfang des Titels („Anna – 1739: …“, auch „Anna, …“, „Anna:“), sonst None (alte Rolle, Sokrates, fremd)."""
    m = re.match(r"\s*([A-ZÄÖÜ][a-zäöüß]+)(?=$|[ ,:])", titel or "")
    return m.group(1) if m and m.group(1) in ALLE else None


def berlin_tag(iso):
    """TT.MM.JJJJ (Berliner Zeit) eines ISO-Zeitstempels; None, wenn unlesbar."""
    try: z = datetime.datetime.fromisoformat(str(iso).strip().replace("Z", "+00:00"))
    except ValueError: return None
    if z.tzinfo is None: z = z.replace(tzinfo=datetime.timezone.utc)
    return z.astimezone(BERLIN).strftime("%d.%m.%Y")


def heute_vergeben(sitzungen, jetzt=None):
    """Rufnamen der Sitzungen, die heute (Berlin) angelegt wurden, in Startreihenfolge. sitzungen: (Titel, created_at)."""
    tag = (jetzt or datetime.datetime.now(BERLIN)).astimezone(BERLIN).strftime("%d.%m.%Y")
    heute = sorted((str(c), t) for t, c in sitzungen if berlin_tag(c) == tag)
    return [n for _, t in heute for n in [aus_titel(t)] if n]


def laufende(pfad=None):
    """2041 d (Fall Anna …78AKMt und …779idR, Chef 21:39): Rufnamen der laufenden Sitzungen aus ARBEIT-BESETZUNG.md, gleich welcher Tag."""
    try: t = open(pfad or BESETZUNG or os.path.join(DOCS, "ARBEIT-BESETZUNG.md"), encoding="utf-8").read()
    except OSError: return set()
    return {n for z in t.splitlines() for f in [[x.strip() for x in z.split("|")]] if len(f) > 3 for n in [aus_titel(f[2].lstrip("["))] if n}


def fachkraft(rolle):
    """2036: Fachkraft = Rolle in uebergabe.FACHPROFILE (bekommt einen Frauennamen); jede andere Rolle, auch unbekannt, nicht."""
    sys.path.insert(0, HIER)
    import uebergabe
    return (rolle or "").strip() in uebergabe.FACHPROFILE


def naechster(vergeben, docs=None, laufend=(), weiblich=False):
    """Nächster Rufname: Buchstabe nach Zahl der heute vergebenen (A, B, C …, nach Z wieder A), erster freier Name dort
    aus WEIBLICH (weiblich=True) oder MAENNLICH (2036); ist der Buchstabe für dieses Geschlecht erschöpft oder gesperrt,
    der nächste Buchstabe. None nur, wenn die ganze Liste dieses Geschlechts vergeben ist."""
    belegt = set(vergeben) | set(laufend)  # 2041 d: nie der Name einer laufenden Sitzung
    gesperrt = sperrliste(docs)
    liste = WEIBLICH if weiblich else MAENNLICH
    start = len(vergeben) % len(BUCHSTABEN)
    for i in range(len(BUCHSTABEN)):
        for n in liste[BUCHSTABEN[(start + i) % len(BUCHSTABEN)]]:
            if n not in belegt and n not in gesperrt: return n
    return None


STATUS = ("in Arbeit", "beim Prüfer", "wartet", "frei")  # 2041 d, Lesart A (Sokrates 25.11., 21:01): aus der Übergabezeile der Sitzung
_NEU = re.compile(r"\s*(?P<name>[A-ZÄÖÜ][a-zäöüß]+) – (?P<status>%s) – (?P<nr>\d[0-9a-zA-Z.]*) – (?P<betreff>.*?)\s*$" % "|".join(STATUS))
_ALT = re.compile(r"\s*(?P<name>[A-ZÄÖÜ][a-zäöüß]+) – (?P<nr>\d[0-9a-zA-Z.]*): (?P<betreff>.*?)(?: \(\d\d\.\d\d\., \d\d:\d\d\))?\s*$")
# Sitzungen ohne Vorgang oder mit fremdem Vorgang behalten ihren Titel (DISPONENT_TITEL, FREI_TITEL, Prüfer am Titel R11)
BEHALTEN = {"Disponent", "Arbeitsplaner", "Planer", "Prüfer", "Tester", "Sokrates", "Alter Ego", "Wache", "Rundblick", "Ideenlauf",
            "Tagesbericht", "Wochenzählung", "Ford", "Diogenes", "Perikles"}
BESETZUNG = None  # Pfad zu ARBEIT-BESETZUNG.md; Tests setzen ihn


_PRUEF = re.compile(r"\s*(?P<name>[A-ZÄÖÜ][a-zäöüß]+) – Prüfer – (?:(?P<frei>frei)|(?P<status>in Arbeit) – (?P<nr>\d[0-9a-zA-Z.]*) – (?P<betreff>.*?))\s*$")


def pruefer_titel(rufname, nr=None, betreff=None):
    """2042 Teil 7 (Chef 22:43): „<Name> – Prüfer – frei“, mit nr „<Name> – Prüfer – in Arbeit – <Nr> – <Betreff>“."""
    return "%s – Prüfer – in Arbeit – %s – %s" % (rufname, nr, betreff or "Vorgang %s" % nr) if nr else "%s – Prüfer – frei" % rufname


def titel(rufname, nr, thema, status="in Arbeit"):
    """2041 d (Chef 25.11., 20:36): „<Rufname> – <Status> – <Nr> – <Betreff>“; None bei unbekanntem Status.
    Alte Form „<Rufname> – <Nr>: <Thema> (TT.MM., HH:MM)“ lesen alle Leser weiter (teile())."""
    return "%s – %s – %s – %s" % (rufname, status, nr, thema) if status in STATUS else None


def teile(titel_):
    """Name, Status (None in alter Form), Nr, Betreff eines Rufnamen-Titels alt oder neu; None sonst (Disponent, Sokrates, fremd)."""
    p = _PRUEF.match(titel_ or "")  # 2042 Teil 7
    if p: return {"name": p.group("name"), "status": "frei" if p.group("frei") else "in Arbeit", "nr": p.group("nr"), "betreff": p.group("betreff"), "pruefer": True}
    m = _NEU.match(titel_ or "") or _ALT.match(titel_ or "")
    if not m or m.group("name") not in ALLE: return None
    g = m.groupdict()
    return {"name": g["name"], "status": g.get("status"), "nr": g["nr"], "betreff": g["betreff"]}


def besetzt(sid, pfad=None):
    """(Rolle, Rufname) der Sitzung sid aus ARBEIT-BESETZUNG.md; (None, None), wenn sie dort fehlt."""
    try: t = open(pfad or BESETZUNG or os.path.join(DOCS, "ARBEIT-BESETZUNG.md"), encoding="utf-8").read()
    except OSError: return None, None
    for z in t.splitlines():
        f = [x.strip() for x in z.split("|")]
        if sid and len(f) > 3 and re.search(r"\b%s\b" % re.escape(sid), f[2]):
            return f[1], aus_titel(f[2].lstrip("["))
    return None, None


def betreff(nr):
    """Betreff aus dem Vorgangstitel (lauf.thema wie der START-Titel, 1960); sonst die Nummer allein."""
    try:
        sys.path.insert(0, HIER)
        import lauf, startbar
        t = next((d["titel"] for d in (_ZEILEN.get("liste") or startbar.zeilen_liste()) if d.get("nr") == nr), "")
        return lauf.thema(t) if t else ""
    except Exception:
        return ""


PROTOKOLL = None  # 2042 Teil 6: Protokoll (jsonl) der eigenen Sitzung; Tests setzen ihn, sonst BORNIM_PROTOKOLL oder das jüngste unter ~/.claude/projects


def _eigenes_protokoll():
    if PROTOKOLL or os.environ.get("BORNIM_PROTOKOLL"): return PROTOKOLL or os.environ.get("BORNIM_PROTOKOLL")
    if os.environ.get("BORNIM_SITZUNG"): return None  # Test oder Handaufruf mit fremder Kennung: nie das Protokoll dieses Rechners
    p = sorted(glob.glob(os.path.expanduser("~/.claude/projects/*/*.jsonl")), key=os.path.getmtime)
    return p[-1] if p else None


def eigene_sitzung():
    s = os.environ.get("BORNIM_SITZUNG") or os.environ.get("CLAUDE_CODE_REMOTE_SESSION_ID", "")
    return "session_" + s[4:] if s.startswith("cse_") else s


def eigener_start(pfad=None):
    """2042 Teil 6 (Nachtrag Sokrates 22:36 (1)): (Rolle, Rufname) aus der ersten Startnachricht der eigenen Sitzung
    („Dein Rufname: X (Rolle Y …“ aus lauf.mit_rufnamen, „Du bist **Disponent**“); (None, None) ohne Protokoll oder Treffer."""
    p = pfad or _eigenes_protokoll()
    if not p: return None, None
    kopf = ""
    try:
        with open(p, encoding="utf-8", errors="replace") as f:
            for i, l in enumerate(f):  # nur die erste Nachricht des Nutzers: spätere Zitate (START-Zeilen, Tests) zählen nicht
                if i > 200: break
                try: d = json.loads(l)
                except ValueError: continue
                if d.get("type") != "user": continue
                c = (d.get("message") or {}).get("content")
                kopf = c if isinstance(c, str) else " ".join(x.get("text", "") for x in c or [] if isinstance(x, dict))
                break
    except OSError: return None, None
    m = re.search(r"Dein Rufname: (\w+) \(Rolle (\w+)", kopf)
    if m: return m.group(2), m.group(1)  # auch ein Name außerhalb NAMEN (Dora 25.11., 22:49): die Startnachricht gilt
    m = re.search(r"Du bist \*\*(\w+)\*\*", kopf)
    return (m.group(1), None) if m else (None, None)


def titel_zeile(sid, nr, status, fuer=False, pfad=None, rolle=None):
    """2041 d: „TITEL <Titel>“ für die eigene Sitzung (fuer: „TITEL <Kennung> <Titel>“ für eine andere, Prüfer bei ja/nein).
    None für Sitzungen, die ihren Titel behalten (BEHALTEN). 2042 Teil 6: für die eigene Sitzung Rolle und Rufname aus der
    Startnachricht (eigener_start), erst danach aus der Besetzung; nie ein Platzhalter: ohne Rufname „WARNUNG TITEL …“ (laut)."""
    r, name = besetzt(sid, pfad)
    if not fuer and sid and sid == eigene_sitzung():
        sr, sn = eigener_start()
        r, name = sr or r, sn or name
    if (rolle or r) == "Prüfer" and name:  # 2042 Teil 7: annehmen → in Arbeit, ja/nein → frei
        t = pruefer_titel(name, nr, betreff(nr)) if status == "in Arbeit" else pruefer_titel(name) if status == "frei" else None
        return None if not t else ("TITEL %s %s" % (sid, t)) if fuer else "TITEL %s" % t
    if (rolle or r) in BEHALTEN: return None
    if not name: return "WARNUNG TITEL %s: Rufname unbekannt (keine Startnachricht, nicht in ARBEIT-BESETZUNG.md); Titel nicht gesetzt (2042)" % sid
    t = titel(name, nr, betreff(nr) or "Vorgang %s" % nr, status)
    return ("TITEL %s %s" % (sid, t)) if fuer else ("TITEL %s" % t) if t else None


TITEL_HINWEIS = "→ Titel setzen: set_session_title mit dem Text nach „TITEL“; steht davor eine Kennung, an jener Sitzung (2041 d)"


def bereich(titel_, zeilen=None):
    """Bereich einer Rufnamen-Sitzung = Besitzer des ersten Vorgangs im Titel; None ohne Rufname oder ohne Treffer.
    zeilen: Liste von dicts mit „nr“, „besitzer“ (startbar.vorgangsliste); ohne Angabe aus der Vorgangsliste gelesen."""
    if not aus_titel(titel_) and not _NEU.match(titel_ or ""): return None  # 2194: Rufname von Hand außerhalb ALLE (Karin), Titel in neuer Form
    m = re.search(r" – (\d{2,4}[a-zA-Z]?(?:\.\d+[a-z]?)*)\b", titel_)
    if not m: return None
    if zeilen is None:
        if "liste" not in _ZEILEN:
            try:
                sys.path.insert(0, HIER)
                import startbar
                _ZEILEN["liste"] = startbar.vorgangsliste(startbar.lesen(startbar.LISTE))
            except Exception:
                _ZEILEN["liste"] = []
        zeilen = _ZEILEN["liste"]
    for d in zeilen:
        if d.get("nr") == m.group(1): return d.get("besitzer")
    return None


_UEB = {}
def aus_uebergaben(sid, docs=None):
    """2194: Rolle einer Sitzung aus den Übergaben, die sie erledigt oder angenommen hat (Spalte „an“, Kennung im Zustand), häufigste;
    None ohne Treffer. Für Hand- und Notstarts ohne Startsperre (Fall Axel …c4wc 02.12.: Arbeitsplaner, Titel „– in Arbeit – 1720“ gab Technik)."""
    if not sid: return None
    o = os.path.join(docs or DOCS, "vorgang")
    if o not in _UEB:
        sys.path.insert(0, HIER)
        import uebergabe
        ok = set(uebergabe.FACHPROFILE) | {"Arbeitsplaner", "Prüfer", "Tester"}; je = {}
        for f in glob.glob(os.path.join(o, "*.md")) + glob.glob(os.path.join(o, "archiv", "*.md")):
            try: txt = open(f, encoding="utf-8").read()
            except OSError: continue
            for m in uebergabe.ZEILE.finditer(txt):
                for s in re.findall(r"session_\w+", m.group("z")):
                    if m.group("an") in ok: je.setdefault(s, []).append(m.group("an"))
        _UEB.clear(); _UEB[o] = je
    rs = _UEB[o].get(sid)
    return max(set(rs), key=rs.count) if rs else None


BETRIEB = None  # Pfad zu ARBEIT-BETRIEB.md; lauf.py setzt ihn auf seine DOCS, sonst docs/ neben tools/
_SPERREN = {}  # (Pfad, mtime, Größe) → Einträge


def sperr_eintraege(text, jahr):
    """1957: (Zeitpunkt naiv, Rolle, Rufname, Nr oder None; 2042 Teil 6) aus Startsperren „… Start <Rollen> (lauf.py, <Rolle> <Nr> <Rufname>, …)“.
    Ein Eintrag nur, wo im selben Abschnitt der Klammer (bis Komma/Semikolon) eine Rolle der Zeile und ein Rufname stehen."""
    aus = []
    for l in text.splitlines():
        m = re.search(r"Startsperre (\d\d):(\d\d) Start (\w+(?:, \w+)*)(.*)", l)
        k = re.match(r"- \d\d:\d\d (\d\d)\.(\d\d)\.:", l)
        if not m or not k: continue
        try: d = datetime.datetime(jahr, int(k.group(2)), int(k.group(1)), int(m.group(1)), int(m.group(2)))
        except ValueError: continue
        rollen = m.group(3).split(", ")
        for teil in re.split(r"[,;]", m.group(4)):
            w = re.findall(r"[\wÄÖÜäöüß]+", teil)
            r = next((x for x in w if x in rollen), None); n = next((x for x in w if x in ALLE), None)
            nr = re.search(r"\b(\d[0-9a-zA-Z.]*)\b", teil)
            if r and n: aus.append((d, r, n, nr.group(1) if nr else None))
    return aus


SPERRE_VOR_MIN = 10  # 2042 (Sokrates 16:44): ältere Sperre gehört zu einer anderen Sitzung mit demselben Rufnamen (Emil 09:04 vs. 15:33)

def rolle(titel_, created_at=None, betrieb=None):
    """1957: Startrolle einer Rufnamen-Sitzung aus der Startsperre, die lauf.py beim START schreibt (Rufname je Tag eindeutig):
    Sperre am Berliner Tag von created_at mit diesem Rufnamen, die jüngste von 10 Minuten vor bis 5 Minuten nach created_at. None ohne Rufname
    oder ohne passende Sperre (dann wie bisher bereich()). Ohne created_at die jüngste Sperre mit diesem Rufnamen."""
    n = aus_titel(titel_)
    if not n: return None
    if re.search(r"\bPrüf(er|ung)\b", titel_): return "Prüfer"  # 2042 Teil 6 (Ralf „– 2041: Prüfer Ü15“), R11; Teil 7 „Name – Prüfer – …“
    p = betrieb or BETRIEB or os.path.join(DOCS, "ARBEIT-BETRIEB.md")
    c = None
    if created_at:
        try: c = datetime.datetime.fromisoformat(str(created_at).strip().replace("Z", "+00:00"))
        except ValueError: return None
        if c.tzinfo is None: c = c.replace(tzinfo=datetime.timezone.utc)
        c = c.astimezone(BERLIN).replace(tzinfo=None)
    jahr = c.year if c else datetime.datetime.now(BERLIN).year
    try:
        st = os.stat(p); schl = (p, st.st_mtime_ns, st.st_size, jahr)
        if schl not in _SPERREN: _SPERREN.clear(); _SPERREN[schl] = sperr_eintraege(open(p, encoding="utf-8").read(), jahr)
        e = _SPERREN[schl]
    except OSError:
        return None
    e = [x for x in e if x[2] == n and (c is None or (x[0].date() == c.date() and c - datetime.timedelta(minutes=SPERRE_VOR_MIN) <= x[0] <= c + datetime.timedelta(minutes=5)))]
    t = teile(titel_)  # 2042 Teil 6 (Paula 21:44 „Kampf 1589.4“ vor nie ausgeführter 21:47 „Arbeitsplaner 2031“): Sperre mit der Nr des Titels
    mit_nr = [x for x in e if t and len(x) > 3 and x[3] == t["nr"]]
    return max(mit_nr or e)[1] if e else None


def lies_sitzungen(text):
    """(Titel, created_at) aus Zeilen im Format der lauf.py-Eingabe: Kennung | Stand | updated_at | Titel | Kosten | created_at | …"""
    aus = []
    for z in text.splitlines():
        f = [x.strip() for x in z.split("|")]
        if len(f) >= 6 and f[0].startswith("session_"): aus.append((f[3], f[5]))
    return aus


def main(a):
    if a[:1] == ["--pruefen"]:
        g = sperrliste()
        frei = {b: (sum(n not in g for n in WEIBLICH[b]), sum(n not in g for n in MAENNLICH[b])) for b in BUCHSTABEN}
        leer = ["%s %s" % (b, "weiblich" if w == 0 else "männlich") for b, (w, m) in frei.items() for z in (w, m) if z == 0]
        for n in sorted(g): print("gesperrt: %s" % n)
        print("frei je Buchstabe (weiblich/männlich): " + ", ".join("%s %d/%d" % (b, w, m) for b, (w, m) in frei.items()))
        if leer: print("rufname.py: Buchstabe ohne freien Namen: %s" % ", ".join(leer)); return 1
        print("rufname.py: %d Namen (%d weiblich, %d männlich in der Vergabe), %d gesperrt, jeder Buchstabe hat je Geschlecht einen freien"
              % (len(ALLE), sum(map(len, WEIBLICH.values())), sum(map(len, MAENNLICH.values())), len(g)))
        return 0
    if a[:1] == ["--titel"] and len(a) > 1:
        print("Rufname: %s · Bereich: %s" % (aus_titel(a[1]) or "-", bereich(a[1]) or "-"))
        return 0
    r = None
    if a[:1] == ["--rolle"] and len(a) > 1: r, a = a[1], a[2:]  # 2036: Rolle mitgeben; ohne gilt sie als unbekannt (männlich)
    text = open(a[0], encoding="utf-8").read() if a else sys.stdin.read()
    n = naechster(heute_vergeben(lies_sitzungen(text)), weiblich=fachkraft(r))
    if not n: print("rufname.py: alle Namen heute vergeben"); return 1
    print(n)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))

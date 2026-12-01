#!/usr/bin/env python3
"""2168 (Auftrag Sokrates 01.12., 11:01; Fund Disponent 10:38; Nein Volker 12:24): Startsperre und Obergrenze zählen eine Fachkraft-
Startsperre (mit Rufnamen) nur, solange ihre Sitzung unterwegs ist (jünger als START_PRUEF_MIN) oder angekommen ist (angekommen_nr);
ein nie gestarteter Vorschlag zählt danach nicht, Alter Ego nie als Fachkraft. Fälle:
(0) „Start Alter Ego, Kampf“ ergibt die Rolle „Alter Ego“, nicht „Alter“.
(a) frischer Start: Sperre 10:39 Kampf 2154 Margit, JETZT 10:40, keine Sitzung, Obergrenze 2 → laufend 1, Rolle Kampf gesperrt.
(b) Fall 10:36 (Kampf 2154 Margit, Arbeitsplaner 1709 Nils, nie gestartet), JETZT 10:42 → zählt nicht, Fenja allein läuft, Kampf frei.
(c) Margit angekommen (Sitzung 10:40) → zählt einmal, nicht Sitzung plus Sperre.
(d) Lauf main an einer Kopie (ohne Netz, ohne Push), Fall 10:36 um 10:42, Fenja läuft, Obergrenze 2, Kampf 2154 Eilt startbar
    → START Kampf mit 2154; Bremse echt (nur Obergrenze 2 gesetzt, keine Chefwort-Laufsperre, Guthaben unbekannt).
Aufruf: python3 tools/lauf_2168_test.py"""
import datetime, glob, os, re, shutil, subprocess, sys, tempfile
H = os.path.dirname(os.path.abspath(__file__)); W = os.path.dirname(H)
sys.path.insert(0, H)
sys.argv = [sys.argv[0]]
import lauf, guthaben

fehler = 0
def pruefe(ok, was):
    global fehler
    print(("ok  " if ok else "FEHLER"), was)
    fehler += not ok

SPERREN = ("- 10:24 01.12.: Startsperre 10:24 Start Alter Ego, Kampf (lauf.py, Alter Ego Neustart Chef 10:23, Kampf 2157 Fenja)\n"
           "- 10:25 01.12.: Startsperre 10:25 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2157 Erik)\n"
           "- 10:36 01.12.: Startsperre 10:36 Start Kampf, Arbeitsplaner (lauf.py, Kampf 2154 Margit, Arbeitsplaner 1709 Nils)\n"
           "- 10:37 01.12.: Startsperre 10:37 Start Wache (lauf.py)\n")
FRISCH = "- 10:39 01.12.: Startsperre 10:39 Start Kampf (lauf.py, Kampf 2154 Margit)\n"
O = "- **2168 Laufsperre** (01.12., 08:04, Chef an Sokrates: „x“) → **Laufsperre: höchstens zwei Fachkräfte zugleich, spätestens 28.12., 20:00**\n"
ZEILE = {"nr": "2154", "bereich": "E Kampf", "eilt": True, "titel": "x", "stand": "startbar"}
J0 = datetime.datetime(2026, 12, 1, 10, 40, tzinfo=lauf.BERLIN)
def utc(h, m): return J0.replace(hour=h, minute=m).astimezone(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
# Sitzungsliste: Fenja (Kampf 2157), Alter Ego und Erik (Arbeitsplaner 2157) laufen; Margit (2154) und Nils (1709) nie gestartet
KURZ = ("session_01 | working | %s | Fenja – 2157: Glut | 1.0 | %s\n" % (utc(10, 39), utc(10, 25)) +
        "session_02 | working | %s | Alter Ego – Supervisor (01.12.) | 1.0 | %s\n" % (utc(10, 39), utc(10, 24)) +
        "session_03 | working | %s | Erik – 2157: Auftrag | 1.0 | %s\n" % (utc(10, 39), utc(10, 25)))
MARGIT = "session_04 | working | %s | Margit – 2154: Glut | 1.0 | %s\n" % (utc(10, 40), utc(10, 40))

d = tempfile.mkdtemp(prefix="lauf-2168-")
try:
    def stand(protokoll, kurz, jetzt):
        """In-Prozess: Protokoll, Sitzungsliste und JETZT setzen; (marken nach marken_fach_weg, Bremse mit laufend, weg)."""
        open(os.path.join(d, "ARBEIT-BETRIEB.md"), "w", encoding="utf-8").write("## Protokoll\n" + protokoll)
        sp = os.path.join(d, "s.txt"); open(sp, "w", encoding="utf-8").write(kurz + "# has_more: nein\n")
        lauf.DOCS = d; lauf.JETZT = jetzt
        m = lauf.startmarken(); leb = lauf.sitzungen_lesen([sp])
        try: weg = lauf.marken_fach_weg(m, alle=leb)
        except TypeError: weg = lauf.marken_fach_weg(m)  # Stand b5c7d7466a ohne alle: zeigt den Fehler statt abzustürzen
        b = guthaben.Bremse(jetzt, "", archiv=O, protokoll=[], laufend=None)
        lauf.laufend_setzen(b, leb, m, fertig=set())
        return m, b, weg
    gesperrt = lambda m, r: r in m and (lauf.JETZT - m[r]).total_seconds() < lauf.SPERRE_MIN * 60  # Rollensperre lauf.py ~2322, ~2541

    # (0) Leitung
    open(os.path.join(d, "ARBEIT-BETRIEB.md"), "w", encoding="utf-8").write(SPERREN); lauf.DOCS = d; lauf.JETZT = J0
    m = lauf.startmarken()
    pruefe("Alter Ego" in m and "Alter" not in m, "(0) „Alter Ego“ als Leitung gelesen: %s" % sorted(m))

    # (a) frischer Start, Sitzung noch unterwegs
    m, b, weg = stand(FRISCH, "", J0)
    pruefe(b.ober and b.ober["n"] == 2, "(a) Obergrenze 2 gelesen: %s" % (b.ober and b.ober["n"]))
    pruefe(b.laufend == 1, "(a) frischer Start 10:39 um 10:40 zählt: laufend %s (%s)" % (b.laufend, b.namen))
    pruefe(gesperrt(m, "Kampf"), "(a) Rolle Kampf gesperrt (Startmarke): %s" % sorted(m))

    # (b) Fall 10:36 nach START_PRUEF_MIN ohne Sitzung: Vorschlag zählt nicht
    m, b, weg = stand(SPERREN, KURZ, J0.replace(minute=42))
    pruefe(sorted(weg) == ["Arbeitsplaner", "Kampf"], "(b) Vorschläge 10:36 aus den Marken: %s" % weg)
    pruefe("Wache" in m and "Alter Ego" in m, "(b) Sperren ohne Rufnamen bleiben: %s" % sorted(m))
    pruefe(b.laufend == 1, "(b) nur Fenja läuft: laufend %s (%s)" % (b.laufend, b.namen))
    pruefe(not gesperrt(m, "Kampf") and not b.ober_grund("Kampf", ZEILE), "(b) Kampf 2154 frei: %s" % b.ober_grund("Kampf", ZEILE))

    # (c) Margit angekommen: einmal gezählt
    m, b, weg = stand(FRISCH, MARGIT, J0.replace(minute=46))
    pruefe(weg == [] and "Kampf" in m, "(c) angekommene Sperre bleibt: weg %s" % weg)
    pruefe(b.laufend == 1, "(c) Sitzung plus Sperre einmal gezählt: laufend %s (%s)" % (b.laufend, b.namen))

    # (d) derselbe Lauf main startet die startbare Zeile
    A = os.path.join(d, "A"); os.makedirs(os.path.join(A, "tools"))
    shutil.copytree(os.path.join(W, "docs"), os.path.join(A, "docs"))
    for p in glob.glob(os.path.join(H, "*")):
        if os.path.isfile(p): shutil.copy2(p, os.path.join(A, "tools"))
    if os.path.isdir(os.path.join(H, "umstellung1727")): shutil.copytree(os.path.join(H, "umstellung1727"), os.path.join(A, "tools", "umstellung1727"))
    bp = os.path.join(A, "docs", "ARBEIT-BETRIEB.md")
    t = "".join(l for l in open(bp, encoding="utf-8").read().splitlines(True) if "Startsperre " not in l)
    open(bp, "w", encoding="utf-8").write(t.rstrip("\n") + "\n" + SPERREN)
    SEP = "|---|---|---|---|---|---|---|---|---|---|---|---|\n"
    li = os.path.join(A, "docs", "LISTE-VORGAENGE.md")
    kopf, rest = open(li, encoding="utf-8").read().split(SEP, 1)
    rest = re.sub(r"\A(\|[^\n]*\n)+", "", rest)  # nur die Testzeile
    open(li, "w", encoding="utf-8").write(kopf + SEP + "| 2154 | Test 2168 Kampf | 2 | E Kampf | Eilt | – | – | – | *startbar* | *–* | *0* | *–* |\n" + rest)
    AUFTRAG = open(os.path.join(W, "docs", "vorgang", "2006.md"), encoding="utf-8").read().split("## Auftrag (23.11., 22:09)\n", 1)[1].split("\n## ", 1)[0]
    open(os.path.join(A, "docs", "vorgang", "2154.md"), "w", encoding="utf-8").write("# 2154 · Test 2168\n\n## Auftrag (23.11., 22:09)\n%s\n" % AUFTRAG)
    ENV = dict(os.environ, GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@t", GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@t", BORNIM_OHNE_PUSH="1", BORNIM_LAUF_VOLL="1",
               BORNIM_MELDUNGEN=os.path.join(d, "meldungen.tsv"), BORNIM_WARN_STAND=os.path.join(d, "warn.json"), BORNIM_SITZUNG="session_test2168")
    for k in ("BORNIM_WURZEL", "BORNIM_JETZT", "GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"): ENV.pop(k, None)
    open(ENV["BORNIM_MELDUNGEN"], "w").close()
    for c in (["init", "-q", "-b", "main"], ["add", "-A"], ["commit", "-q", "-m", "Test 2168"]):
        subprocess.run(["git"] + c, cwd=A, env=ENV, capture_output=True)
    seite = os.path.join(d, "seite.txt"); open(seite, "w", encoding="utf-8").write(KURZ + "# has_more: nein\n")
    prog = ("import datetime, sys; sys.path.insert(0, 'tools'); sys.argv = ['lauf.py', '--ohne-pull', %r]\n"
            "import lauf\nlauf.JETZT = datetime.datetime(2026, 12, 1, 10, 42, tzinfo=lauf.BERLIN)\n"
            "lauf.protokoll_pushen = lambda f, n: (print('GEPUSHT-TEST ' + f('').replace(chr(10), ' ')), True)[1]\nlauf.herzschlag_pushen = lambda leb: None\n"
            "import guthaben\nguthaben.obergrenze = lambda j, a=None: guthaben.obergrenzen(%r, 2026)[0]\n"
            "guthaben.laufsperre = lambda j, a=None: None\nguthaben.stufe = lambda b, j: ('unbekannt', None, None)\nlauf.main()\n") % (seite, O)
    r = subprocess.run([sys.executable, "-c", prog], cwd=A, env=ENV, capture_output=True, text=True, timeout=600)
    pruefe(r.returncode == 0, "(d) Lauf ohne Absturz %s" % r.stderr[-1500:])
    zl = r.stdout.splitlines()
    st = [l for l in zl if l.startswith("START Kampf |") and "2154" in l]
    ls = [l for l in zl if l.startswith("LAUFSPERRE ")]
    pruefe(any("höchstens 2 Fachkräfte zugleich, 1 laufen" in l for l in ls), "(d) Obergrenze 2, 1 läuft: %s" % [l[:160] for l in ls])
    pruefe(bool(st), "(d) derselbe Lauf gibt START Kampf mit 2154 aus: %s" % [l[:170] for l in zl if l.startswith(("START", "NICHTS"))])
    for l in st: print("    " + l[:300])
finally:
    shutil.rmtree(d, ignore_errors=True)

print("lauf_2168_test: %s" % ("gut" if not fehler else "%d Fehler" % fehler))
sys.exit(1 if fehler else 0)

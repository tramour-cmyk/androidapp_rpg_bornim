#!/usr/bin/env python3
"""2134 (Hinweis Prüfer Fritz 30.11., 14:57; Sokrates 20:37, Lehre R179): die Titelform prüft der Test an festen Fällen, nicht an
der lebenden Vorgangsliste; einen schlechten Titel weist der Schreibweg ab (`vorgang.py neu`, `setze titel=`), `vorgang.py pruefen`
meldet ihn. Eine Regel für alle: lauf.titel_fehler (Thema aus lauf.thema, Bedingung wie titel_thema_test 1960).
Fall 2143: „11 Werkzeuge …“ machte die Werkzeugtests auf main rot (19:40–20:36).
Ohne Netz, ohne Push (Kopie von tools/ und docs/). Aufruf: python3 tools/titel_2134_test.py"""
import glob, os, re, shutil, subprocess, sys, tempfile
H = os.path.dirname(os.path.abspath(__file__)); W = os.path.dirname(H)
sys.path.insert(0, H); sys.argv = sys.argv[:1]
import lauf

fehl = 0
def soll(name, ok, zeige=""):
    global fehl; fehl += not ok; print(("ok  " if ok else "FEHL"), name, ("" if ok else str(zeige)[-1200:]))

SCHLECHT = "11 Werkzeuge lesen die lebende Liste statt fester Fälle"  # Fall 2143 (führende Zahl: Thema leer)

# (1) feste Fälle der Regel
tf = getattr(lauf, "titel_fehler", None); thf = getattr(lauf, "thema_fehler", None)
soll("lauf.titel_fehler und lauf.thema_fehler da", tf and thf, (tf, thf))
if tf and thf:
    for t in (SCHLECHT, "", "„offen bleibt alles"):
        soll("schlechter Titel %r abgewiesen" % t, tf(t), tf(t))
    for th, warum in (("", "leer"), ("x" * 51, "über 50 Zeichen"), ("Zitat „offen", "offene Anführung"), ("a | b", "|"),
                      ("Auftrag 1727 Rest", "Auftrag <Zahl>"), ("Lauf hängt,", "Endzeichen"), ("A – B", "„ – “")):
        soll("Thema %r: Fehler (%s)" % (th, warum), thf(th), thf(th))
    for t in ("Elf Werkzeuge lesen die lebende Liste statt fester Fälle", "Wachsoldatin im Hauptmenü, Schild schwebt neben ihr",
              "Kampf: Wolf springt beim „Anspringen“ nicht, er beißt nur", "Zweihandwaffen kürzer Großaxt 131→110 cm, Kriegshammer 115→100"):
        soll("guter Titel %r: kein Fehler" % t[:40], tf(t) is None, tf(t))

# (2)–(4) an einer Kopie
d = tempfile.mkdtemp(prefix="titel-2134-")
try:
    A = os.path.join(d, "A"); os.makedirs(os.path.join(A, "tools"))
    shutil.copytree(os.path.join(W, "docs"), os.path.join(A, "docs"))
    for p in glob.glob(os.path.join(H, "*")):
        if os.path.isfile(p): shutil.copy2(p, os.path.join(A, "tools"))
    ENV = dict(os.environ, GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@t", GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@t", BORNIM_OHNE_PUSH="1",
               BORNIM_SITZUNG="session_test2134")
    for k in ("BORNIM_WURZEL", "BORNIM_JETZT", "GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"): ENV.pop(k, None)
    for c in (["init", "-q", "-b", "main"], ["add", "-A"], ["commit", "-q", "-m", "Stand"]):
        subprocess.run(["git"] + c, cwd=A, env=ENV, capture_output=True)
    li = os.path.join(A, "docs", "LISTE-VORGAENGE.md")
    t = open(li, encoding="utf-8").read()
    m = re.search(r"(?m)^\| (\d+) \| ([^|\n]+) \|(.*)$", t)
    gut_nr = m.group(1)
    run = lambda *a: subprocess.run([sys.executable, "tools/vorgang.py"] + list(a), cwd=A, env=ENV, capture_output=True, text=True, timeout=300)

    # (2) vorgang.py neu mit Titel „11 Werkzeuge …“ bricht ab, Liste unverändert
    r = run("neu", SCHLECHT, "B Werkzeuge", "M", "Werkzeug", "--nr", "9134")
    soll("neu „11 Werkzeuge …“: Abbruch (Exit ≠ 0) mit Grund Titel", r.returncode != 0 and "Titel" in r.stdout + r.stderr, (r.returncode, r.stdout[-400:], r.stderr[-400:]))
    soll("neu „11 Werkzeuge …“: Liste unverändert", open(li, encoding="utf-8").read() == t, "9134 angelegt")
    open(li, "w", encoding="utf-8").write(t)
    r = run("neu", "Elf Werkzeuge lesen die lebende Liste statt fester Fälle", "B Werkzeuge", "M", "Werkzeug", "--nr", "9135")
    soll("neu mit gutem Titel: angelegt", r.returncode == 0 and "| 9135 |" in open(li, encoding="utf-8").read(), (r.returncode, r.stdout[-400:], r.stderr[-400:]))
    open(li, "w", encoding="utf-8").write(t)

    # (3) setze titel= mit schlechtem Titel bricht ab
    r = run("setze", gut_nr, "titel=" + SCHLECHT)
    soll("setze %s titel=„11 Werkzeuge …“: Abbruch mit Grund Titel" % gut_nr, r.returncode != 0 and "Titel" in r.stdout + r.stderr, (r.returncode, r.stdout[-400:], r.stderr[-400:]))
    soll("setze titel=: Liste unverändert", open(li, encoding="utf-8").read() == t, "Titel geschrieben")
    open(li, "w", encoding="utf-8").write(t)

    # (4) lebende Liste mit schlechtem Titel: titel_thema_test bleibt grün, vorgang.py pruefen meldet ihn
    open(li, "w", encoding="utf-8").write(t[:m.start()] + m.group(0) + "\n" + "| 9134 | %s | 7 | B Werkzeuge | M | – | – | – | *startbar* | *–* | *0* | *–* |" % SCHLECHT + t[m.end():])
    r = subprocess.run([sys.executable, "tools/titel_thema_test.py"], cwd=A, env=ENV, capture_output=True, text=True, timeout=300)
    soll("titel_thema_test mit „11 Werkzeuge …“ in der Liste: grün (liest keine lebende Liste)", r.returncode == 0,
         [l for l in r.stdout.splitlines() if l.startswith("FEHL")] or r.stderr[-400:])
    r = run("pruefen")
    soll("vorgang.py pruefen meldet 9134 mit Titelfehler (Exit 1)", r.returncode == 1 and re.search(r"(?m)^9134: .*Titel", r.stdout), r.stdout[-600:])
finally:
    shutil.rmtree(d, ignore_errors=True)

print("titel_2134_test: %s" % ("alles grün" if not fehl else "%d FEHL" % fehl))
sys.exit(1 if fehl else 0)

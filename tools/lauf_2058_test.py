#!/usr/bin/env python3
"""2058 (Chef 26.11., 16:05 👍 auf Votum A): ein Arbeitsplaner, der noch läuft (unter WEITER_TOKEN, unter WEITER_MIN Ruhe), bekommt den
nächsten Auftrag per WEITER, bis er drei Aufträge geschrieben hat; danach ARCHIVIERE und frischer START. Zählweise: ein Auftrag = ein
Vorgang mit Rückmeldung „Auftrag steht“ oder „Frage“ dieser Sitzung (lauf.auftraege_der_sitzung). Kopie von tools/ und docs/, nur
Testzeilen ohne Auftrag (also Auftragszeilen für den Planer), ohne Netz, ohne Push:
(Z) Zählung: Archivkopie und mehrere Rückmeldungen zu einem Vorgang zählen einmal, fremde Sitzung und andere Wörter nicht.
(A) Planer ruht 30 Min., 50 Tsd. Token, 1 Auftrag → WEITER an ihn mit „Auftrag <Nr>“, kein START Arbeitsplaner für denselben Auftrag.
(B) 3 Aufträge → kein WEITER, START Arbeitsplaner und ARCHIVIERE der alten Sitzung.
(C) 250 Tsd. Token, 1 Auftrag → kein WEITER, START.
(D) wie A, 12 Zeilen ohne Auftrag (über ZWEITER_PLANER_AB) → WEITER an den ersten und START zweiter Planer (zwei Planer zugleich).
(E) Planer ruht erst 7 Min. (unter SPERRE_MIN, belegt die Rolle), 12 Zeilen → WEITER an ihn (Beleglauf 30.11., 15:34: frischer
    zweiter Planer statt WEITER) und START zweiter Planer; (F) dasselbe mit 3 Aufträgen → kein WEITER, START.
Aufruf: python3 tools/lauf_2058_test.py"""
import glob, os, re, shutil, subprocess, sys, tempfile
H = os.path.dirname(os.path.abspath(__file__)); W = os.path.dirname(H)

fehl = 0
def soll(name, ok, zeige=""):
    global fehl; fehl += not ok; print(("ok  " if ok else "FEHL"), name, ("" if ok else str(zeige)[-1500:]))

SEP = "|---|---|---|---|---|---|---|---|---|---|---|---|\n"
def zeile(n):
    return "| %s | Test 2058 %s | 2 | E Kampf | M | – | – | – | *startbar* | *–* | *0* | *–* |\n" % (n, n)
SID = "session_test2058planer"
def rueck(sid, wort, zeit="28.11., 19:00"):
    return "- **%s**, Arbeitsplaner (`%s`):\n> %s (Ingolf, Arbeitsplaner, %s): Test\n\n" % (zeit, sid, wort, zeit)
def vdatei(nr, *r):
    return "# %s · Test 2058\n\n## Rückmeldungen\n\nWörtlich.\n\n%s## Übergaben\n" % (nr, "".join(r))

d = tempfile.mkdtemp(prefix="lauf-2058-")
try:
    A = os.path.join(d, "A"); os.makedirs(os.path.join(A, "tools"))
    shutil.copytree(os.path.join(W, "docs"), os.path.join(A, "docs"))
    for p in glob.glob(os.path.join(H, "*")):
        if os.path.isfile(p): shutil.copy2(p, os.path.join(A, "tools"))
    if os.path.isdir(os.path.join(H, "umstellung1727")): shutil.copytree(os.path.join(H, "umstellung1727"), os.path.join(A, "tools", "umstellung1727"))
    b = os.path.join(A, "docs", "ARBEIT-BETRIEB.md")
    betrieb = "".join(l for l in open(b, encoding="utf-8").read().splitlines(True) if "Startsperre " not in l)
    li = os.path.join(A, "docs", "LISTE-VORGAENGE.md")
    kopf, rest = open(li, encoding="utf-8").read().split(SEP, 1)
    rest = re.sub(r"\A(\|[^\n]*\n)+", "", rest)  # nur Testzeilen
    V = os.path.join(A, "docs", "vorgang")
    for p in glob.glob(os.path.join(V, "*.md")) + glob.glob(os.path.join(V, "archiv", "*.md")):  # echte Rückmeldungen raus
        if re.search(r"/(97\d\d)\.md$", p): os.remove(p)
    ENV = dict(os.environ, GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@t", GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@t", BORNIM_OHNE_PUSH="1", BORNIM_LAUF_VOLL="1",
               BORNIM_MELDUNGEN=os.path.join(d, "meldungen.tsv"), BORNIM_SITZUNG="session_test2058")
    for k in ("BORNIM_WURZEL", "BORNIM_JETZT", "GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"): ENV.pop(k, None)
    subprocess.run(["git", "init", "-q", "-b", "main"], cwd=A, env=ENV, capture_output=True)

    def rueckmeldungen(zahl):
        """zahl Vorgänge 9701… mit Rückmeldung der Testsitzung; dazu Lärm, der nicht zählt."""
        for p in glob.glob(os.path.join(V, "97*.md")) + glob.glob(os.path.join(V, "archiv", "97*.md")): os.remove(p)
        os.makedirs(os.path.join(V, "archiv"), exist_ok=True)
        for i in range(zahl):
            n = "97%02d" % (i + 1)
            t = vdatei(n, rueck(SID, "Frage" if i == 1 else "Auftrag steht"), rueck(SID, "Auftrag steht", "28.11., 19:30"))
            open(os.path.join(V, n + ".md"), "w", encoding="utf-8").write(t)
            open(os.path.join(V, "archiv", n + ".md"), "w", encoding="utf-8").write(t)  # Archivkopie
        open(os.path.join(V, "9790.md"), "w", encoding="utf-8").write(vdatei("9790", rueck("session_andere", "Auftrag steht"), rueck(SID, "fertig")))

    def lauf(fall, nrs, tok, zahl, ruht="2026-11-28T19:30:00Z"):
        open(b, "w", encoding="utf-8").write(betrieb)
        open(li, "w", encoding="utf-8").write(kopf + SEP + "".join(zeile(n) for n in nrs) + rest)
        open(ENV["BORNIM_MELDUNGEN"], "w").close()
        rueckmeldungen(zahl)
        for c in (["add", "-A"], ["commit", "-q", "-m", "Test 2058 " + fall]):
            subprocess.run(["git"] + c, cwd=A, env=ENV, capture_output=True)
        seite = os.path.join(d, "seite-%s.txt" % fall)
        open(seite, "w", encoding="utf-8").write("# has_more: nein\n%s | idle | %s | Arbeitsplaner – Auftrag 9690 (28.11., 20:00) | 1.0 | 2026-11-28T19:00:00Z | %d\n" % (SID, ruht, tok))
        prog = ("import datetime, sys; sys.path.insert(0, 'tools'); sys.argv = ['lauf.py', '--ohne-pull', %r]\n"
                "import lauf\nlauf.JETZT = datetime.datetime(2026, 11, 28, 21, 0, tzinfo=lauf.BERLIN)\n"
                "lauf.protokoll_pushen = lambda f, n: True\nlauf.herzschlag_pushen = lambda leb: None\n"
                "import guthaben\nguthaben.Bremse.erlaubt = lambda *a, **k: None\nguthaben.Bremse.zaehle = lambda *a, **k: None\n"
                "lauf.main()\n") % (seite,)
        r = subprocess.run([sys.executable, "-c", prog], cwd=A, env=dict(ENV, BORNIM_WARN_STAND=os.path.join(d, "warn-%s.json" % fall)),
                           capture_output=True, text=True, timeout=600)
        soll("%s: Lauf ohne Absturz" % fall, r.returncode == 0, r.stderr[-1500:])
        zl = r.stdout.splitlines()
        weiter = [l for l in zl if l.startswith("WEITER %s | Arbeitsplaner | " % SID)]
        start = [l for l in zl if l.startswith("START Arbeitsplaner |")]
        arch = [l for l in zl if l.startswith("ARCHIVIERE %s |" % SID)]
        return zl, weiter, start, arch
    def zeig(zl): return [l[:200] for l in zl if l.startswith(("START", "NICHTS Arbeitsplaner", "WEITER", "ARCHIVIERE"))]

    # (Z) Zählung als Funktion
    rueckmeldungen(2)
    prog = ("import sys; sys.path.insert(0, 'tools'); sys.argv = ['x']\nimport lauf\n"
            "print(lauf.auftraege_der_sitzung(%r), lauf.auftraege_der_sitzung('session_andere'), lauf.auftraege_der_sitzung('session_keine'))\n") % SID
    r = subprocess.run([sys.executable, "-c", prog], cwd=A, env=ENV, capture_output=True, text=True, timeout=300)
    soll("Z: 2 Vorgänge mit Rückmeldung (je zwei, Archivkopie, Frage) → 2; fremde 1; keine 0", r.stdout.strip().splitlines()[-1:] == ["2 1 0"], (r.stdout[-300:], r.stderr[-1000:]))

    NR3 = ["9601", "9602", "9603"]
    zl, w, s, a = lauf("A", NR3, 50000, 1)
    soll("A: 1 Auftrag, 50 Tsd., ruht 30 Min. → WEITER an den Planer", len(w) == 1, zeig(zl))
    soll("A: WEITER nennt „Auftrag <Nr>“ einer Testzeile", bool(w) and any("Auftrag %s" % n in w[0] for n in NR3), w)
    soll("A: kein START Arbeitsplaner, keine ARCHIVIERE des Planers", not s and not a, zeig(zl))

    zl, w, s, a = lauf("B", NR3, 50000, 3)
    soll("B: 3 Aufträge → kein WEITER", not w, zeig(zl))
    soll("B: 3 Aufträge → START Arbeitsplaner und ARCHIVIERE der alten Sitzung", len(s) == 1 and len(a) == 1, zeig(zl))

    zl, w, s, a = lauf("C", NR3, 250000, 1)
    soll("C: 250 Tsd. Token → kein WEITER, START Arbeitsplaner", not w and len(s) == 1, zeig(zl))

    NR12 = ["96%02d" % i for i in range(1, 13)]
    zl, w, s, a = lauf("D", NR12, 50000, 1)
    soll("D: 12 Zeilen ohne Auftrag → WEITER an den ersten Planer", len(w) == 1, zeig(zl))
    soll("D: und START zweiter Planer (1932) zu einem anderen Auftrag", len(s) == 1 and "zweiter Planer (1932" in s[0]
         and bool(w) and re.search(r"Auftrag (\d+)", w[0]).group(1) not in s[0].split(" | ")[6], zeig(zl))

    zl, w, s, a = lauf("E", NR12, 50000, 1, "2026-11-28T19:53:00Z")
    soll("E: ruht 7 Min. (unter SPERRE_MIN, belegt), 12 Zeilen → WEITER an ihn statt frischem zweiten Planer", len(w) == 1, zeig(zl))
    soll("E: dazu START zweiter Planer zu einem anderen Auftrag (2 zugleich)", len(s) == 1 and bool(w) and re.search(r"Auftrag (\d+)", w[0]).group(1) not in s[0].split(" | ")[6], zeig(zl))
    zl, w, s, a = lauf("F", NR12, 50000, 3, "2026-11-28T19:53:00Z")
    soll("F: ruht 7 Min., 3 Aufträge, 12 Zeilen → kein WEITER, START zweiter Planer", not w and len(s) == 1, zeig(zl))
finally:
    shutil.rmtree(d, ignore_errors=True)

print("lauf_2058_test: %s" % ("alles grün" if not fehl else "%d FEHL" % fehl))
sys.exit(1 if fehl else 0)

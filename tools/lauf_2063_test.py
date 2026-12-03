#!/usr/bin/env python3
"""2063 (Fund Alter Ego 27.11., 13:12): mit `--ohne <Rolle>:Grund` gibt lauf.py für die Rolle weder START noch ARCHIVIERE noch
ÜBERTRAGE aus (Hilfe Z. 64, 1148). vorgaenger() schrieb ARCHIVIERE sofort; der Schlussfilter 1964 ersetzte nur START.
Fälle: ruhende Sokrates-Sitzung über SPERRE_MIN (ÜBERTRAGE gilt mit, falls eine Frage offen ist), dazu
  A offene Übergabezeile an Sokrates (sokrates_zeilen, 1763 C),
  B Chefsache-Datei ohne Stellungnahme (194.2);
je mit `--ohne Sokrates:Test` (kein START, kein ARCHIVIERE, kein ÜBERTRAGE Sokrates) und ohne.
2194 (Sokrates 02.12., 20:34, Antwort A): Leitung gilt als laufend, bis sie archiviert ist; die ruhende Sitzung bekommt daher auch
ohne --ohne weder ARCHIVIERE noch START daneben (Gegenprobe). Den Ausschluss von START prüft der Fall mit archivierter Sitzung.
Ohne Netz, ohne Push (Ende zu Ende an einer Kopie von tools/ und docs/ wie lauf_1964_test). Aufruf: python3 tools/lauf_2063_test.py"""
import glob, os, re, shutil, subprocess, sys, tempfile
H = os.path.dirname(os.path.abspath(__file__)); W = os.path.dirname(H)

fehl = 0
def soll(name, ok, zeige=""):
    global fehl; fehl += not ok; print(("ok  " if ok else "FEHL"), name, ("" if ok else str(zeige)[-1500:]))

SO = "session_so2063"
# JETZT 24.11., 08:00 Berlin = 07:00Z; Sokrates ruht seit 05:30Z (90 Min., über SPERRE_MIN 20 und WEITER_MIN 60)
SEITE = ("# has_more: nein\n%s | idle | 2026-11-24T05:30:00Z | Sokrates – 1999: Stellungnahme (24.11., 06:00) | 1,00 | 2026-11-24T05:00:00Z\n" % SO)
UE = ("# Vorgang 9063\n\n## Übergaben\n\n| Ü | an | was | seit | Zustand |\n|---|---|---|---|---|\n"
      "| 9063-Ü1 | Sokrates | steckt fest (2063-Test) | 24.11., 07:00 | offen |\n")
SEITE_ARCH = SEITE.replace(" | idle | ", " | archived | ")
CS = "# 9063: Testfrage\n\nVon Werkzeug (2063-Test): Soll x oder y?\n"

def lauf(fall, ohne, seite_text=SEITE):
    d = tempfile.mkdtemp(prefix="lauf-2063-")
    try:
        A = os.path.join(d, "A"); os.makedirs(os.path.join(A, "tools"))
        shutil.copytree(os.path.join(W, "docs"), os.path.join(A, "docs"))
        for p in glob.glob(os.path.join(H, "*")):
            if os.path.isfile(p): shutil.copy2(p, os.path.join(A, "tools"))
        # nur der Testfall: lebende offene Zeilen an Sokrates und lebende Chefsache weg, dann der Fall dazu
        for p in glob.glob(os.path.join(A, "docs", "vorgang", "*.md")):
            t = open(p, encoding="utf-8").read()
            n = re.sub(r"(?m)^(\| [\w.]+-Ü\d+ \| Sokrates \|.*\| )offen( \|)$", r"\1erledigt 24.11., 07:00 session_x\2", t)
            if n != t: open(p, "w", encoding="utf-8").write(n)
        shutil.rmtree(os.path.join(A, "docs", "chefsache", "entscheiden"), ignore_errors=True)
        if fall == "A":
            open(os.path.join(A, "docs", "vorgang", "9063.md"), "w", encoding="utf-8").write(UE)
        else:
            os.makedirs(os.path.join(A, "docs", "chefsache", "entscheiden"))
            open(os.path.join(A, "docs", "chefsache", "entscheiden", "9063-testfrage.md"), "w", encoding="utf-8").write(CS)
        ENV = dict(os.environ, GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@t", GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@t", BORNIM_OHNE_PUSH="1", BORNIM_LAUF_VOLL="1",
                   BORNIM_WARN_STAND=os.path.join(d, "warn.json"), BORNIM_MELDUNGEN=os.path.join(d, "meldungen.tsv"), BORNIM_SITZUNG="session_test2063",
                   BORNIM_LAUF_REST=os.path.join(d, "rest.txt"))
        for k in ("BORNIM_WURZEL", "BORNIM_JETZT", "GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"): ENV.pop(k, None)
        open(ENV["BORNIM_MELDUNGEN"], "w").close()
        for c in (["init", "-q", "-b", "main"], ["add", "-A"], ["commit", "-q", "-m", "Stand"]):
            subprocess.run(["git"] + c, cwd=A, env=ENV, capture_output=True)
        seite = os.path.join(d, "seite.txt"); open(seite, "w", encoding="utf-8").write(seite_text)
        args = ["--ohne-pull", "--nur-muss"] + (["--ohne", "Sokrates:Test"] if ohne else []) + [seite]
        prog = ("import datetime, sys; sys.path.insert(0, 'tools'); sys.argv = ['lauf.py'] + %r\n"
                "import lauf\nlauf.JETZT = datetime.datetime(2026, 11, 24, 8, 0, tzinfo=lauf.BERLIN)\n"
                "lauf.protokoll_pushen = lambda f, n: (print('GEPUSHT-TEST ' + n), True)[1]\nlauf.herzschlag_pushen = lambda leb: None\n"
                "lauf.main()\n") % args
        r = subprocess.run([sys.executable, "-c", prog], cwd=A, env=ENV, capture_output=True, text=True, timeout=600)
        rest = os.path.join(d, "rest.txt")
        return r, r.stdout + "\n" + (open(rest, encoding="utf-8").read() if os.path.isfile(rest) else "")
    finally:
        shutil.rmtree(d, ignore_errors=True)

for fall, wo in (("A", "offene Übergabezeile an Sokrates (1763 C)"), ("B", "Chefsache ohne Stellungnahme (194.2)")):
    r, aus = lauf(fall, True)
    soll("%s --ohne: Lauf ohne Absturz" % fall, r.returncode == 0, r.stderr[-1500:])
    z = aus.splitlines()
    arch = [l[:160] for l in z if re.match(r"(ARCHIVIERE|ÜBERTRAGE|PR-ABO) %s " % SO, l) or (l.startswith(("ARCHIVIERE ", "ÜBERTRAGE ")) and " | Sokrates |" in l)]
    soll("%s --ohne Sokrates, %s: kein ARCHIVIERE/ÜBERTRAGE Sokrates" % (fall, wo), not arch, arch)
    st = [l[:160] for l in z if l.startswith("START Sokrates")]
    soll("%s --ohne Sokrates, %s: kein START Sokrates" % (fall, wo), not st, st)
    r, aus = lauf(fall, False)
    soll("%s Gegenprobe: Lauf ohne Absturz" % fall, r.returncode == 0, r.stderr[-1500:])
    z = aus.splitlines()
    zs = [l[:160] for l in z if "Sokrates" in l]
    soll("%s Gegenprobe ohne --ohne, %s: kein START neben der laufenden Leitung (2194)" % (fall, wo), not any(l.startswith("START Sokrates") for l in z), zs)
    soll("%s Gegenprobe ohne --ohne, %s: kein ARCHIVIERE der ruhenden, nicht archivierten Leitung (2194)" % (fall, wo),
         not any(l.startswith("ARCHIVIERE %s " % SO) for l in z), zs)
    # Leitung archiviert: ohne --ohne START, mit --ohne nur NICHTS mit Ausschluss
    r, aus = lauf(fall, True, SEITE_ARCH); z = aus.splitlines()
    soll("%s archiviert, --ohne: Lauf ohne Absturz" % fall, r.returncode == 0, r.stderr[-1500:])
    soll("%s archiviert, --ohne: kein START Sokrates" % fall, not any(l.startswith("START Sokrates") for l in z), [l[:160] for l in z if "Sokrates" in l])
    soll("%s archiviert, --ohne: NICHTS Sokrates mit Ausschluss" % fall, any(l.startswith("NICHTS Sokrates: mit --ohne Sokrates ausgeschlossen (Test)") for l in z),
         [l[:160] for l in z if "Sokrates" in l])
    r, aus = lauf(fall, False, SEITE_ARCH); z = aus.splitlines()
    soll("%s archiviert, Gegenprobe: START Sokrates" % fall, any(l.startswith("START Sokrates") for l in z), [l[:160] for l in z if "Sokrates" in l])

print("lauf_2063_test: %s" % ("alles grün" if not fehl else "%d FEHL" % fehl))
sys.exit(1 if fehl else 0)

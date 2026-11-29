#!/usr/bin/env python3
"""1507 (Sokrates nach Chef 17.11., 06:15: Diogenes-Meldungen mit Daumen „nicht kapiert“): 👍/👎 nur, wo der Chef abnimmt,
nie auf Prüfberichte der Abnahme. Rot, wenn
  (a) der Startblock von Prüfer oder Tester (Kern Abnahme, Fachprofil, jedes zuladbare Querprofil, wie lauf.mit_kern ihn baut)
      „👍“, „👎“ oder „Daum…“ enthält,
  (b) der alte Satz „Fertiges lautlos“ in einem Starttext steht: START-Zeile jeder Rolle mit Profil, Zeichenketten (ohne
      Docstrings) in lauf.py, auftrag.py, vorgang.py, uebergabe.py, Routinen-Aufträge docs/entwurf/1727-muster/routine-*.md.
Die Entscheidfrage der Leitung „👍 = A, 👎 = B“ (Kern Leitung) prüft der Test nicht (bleibt)."""
import ast, glob, os, re, shutil, sys, tempfile
HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
sys.argv = [sys.argv[0]]
import lauf

DOCS = os.path.join(HIER, "..", "docs")
DAUMEN = re.compile(r"👍|👎|[Dd]aum")
ALT = "Fertiges lautlos"
fehler = 0
def pruefe(ok, was):
    global fehler
    if not ok:
        fehler += 1
        print("FEHLER", was)

# Probe-Docs: echte Profile, dazu ein Auftrag 9999, der alle Querprofile zulädt (Prüfer bekommt so auch Zugang Kaufrepo)
tmp = tempfile.mkdtemp()
try:
    os.symlink(os.path.abspath(os.path.join(DOCS, "profile")), os.path.join(tmp, "profile"))
    os.makedirs(os.path.join(tmp, "vorgang"))
    with open(os.path.join(tmp, "vorgang", "9999.md"), "w", encoding="utf-8") as f:
        f.write("# 9999 · Probe\n\n## Auftrag (29.11., 22:00)\n\n4. **Beachte:** Querprofil Signatur und Leben, "
                "Querprofil Fremde Inhalte, Profil Werkzeug.\n\n## Rückmeldungen\n")
    lauf.NEU_LISTE = True
    profile = sorted(os.path.basename(p)[:-3] for p in glob.glob(os.path.join(DOCS, "profile", "*.md")))
    pruefe("Kern Abnahme" in profile and "Prüfer" in profile and "Tester" in profile, "Profile der Abnahme fehlen: %s" % profile)
    rollen = sorted(set(profile) | set(lauf.KERN_VON))
    for rolle in rollen:
        l = lauf.mit_kern("START %s | opus | env | repo | main | %s – 9999: Probe | Weiter mit 9999." % (rolle, rolle), docs=tmp)
        pruefe(ALT not in l, "%s: alter Satz „%s“ im Starttext" % (rolle, ALT))
        if rolle in ("Prüfer", "Tester"):
            teile, _ = lauf.startblock(rolle, "9999", docs=tmp)
            namen = [n for n, _ in teile]
            pruefe("Kern Abnahme" in namen and rolle in namen, "%s: Startblock ohne Kern Abnahme oder Fachprofil: %s" % (rolle, namen))
            for z in l.split("\\n"):
                m = DAUMEN.search(z)
                pruefe(not m, "%s: „%s“ im Starttext der Abnahme: %s" % (rolle, m.group(0) if m else "", z[:160]))
finally:
    shutil.rmtree(tmp)

# Zeichenketten der Startwege (Docstrings sind keine Starttexte)
for datei in ("lauf.py", "auftrag.py", "vorgang.py", "uebergabe.py"):
    baum = ast.parse(open(os.path.join(HIER, datei), encoding="utf-8").read())
    doc = {id(k.body[0].value) for k in ast.walk(baum)
           if isinstance(k, (ast.Module, ast.FunctionDef, ast.ClassDef)) and k.body and isinstance(k.body[0], ast.Expr)}
    for k in ast.walk(baum):
        if isinstance(k, ast.Constant) and isinstance(k.value, str) and id(k) not in doc:
            pruefe(ALT not in k.value, "%s:%d: alter Satz „%s“" % (datei, k.lineno, ALT))
for p in sorted(glob.glob(os.path.join(DOCS, "entwurf", "1727-muster", "routine-*.md"))):
    for i, z in enumerate(open(p, encoding="utf-8"), 1):
        pruefe(ALT not in z, "%s:%d: alter Satz „%s“" % (os.path.relpath(p, DOCS), i, ALT))

print("daumen_1507_test: %d Rollen, %s" % (len(rollen), "grün" if not fehler else "%d Fehler" % fehler))
sys.exit(1 if fehler else 0)

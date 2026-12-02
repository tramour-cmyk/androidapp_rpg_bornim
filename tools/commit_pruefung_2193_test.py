# 2193 (Chef 02.12., 16:38; Weg c Sokrates 20:14): ein Commit auf main, der tools/*.py und tools/*.sh (oberste Ebene, ohne *_test.py)
# wachsen lässt, hält an, wenn er nicht im selben Commit eine Chefwort-Zeile mit Zeit unter „## Chefworte“ einer docs/vorgang/NR.md
# hinzufügt (oder der Commit direkt davor, Weg b Sokrates 21:20). Aufruf: python3 tools/commit_pruefung_2193_test.py
import os, subprocess, sys, tempfile
HIER = os.path.dirname(os.path.abspath(__file__))
PR = os.path.join(HIER, "commit-pruefung.py")
fehler = 0
def soll(name, ok, info=""):
    global fehler
    print(("gut  " if ok else "FEHL ") + name + ("" if ok else "  " + info[-400:]))
    if not ok: fehler += 1
def g(cwd, *a):
    return subprocess.run(["git"] + list(a), cwd=cwd, capture_output=True, text=True)
def pruefen(cwd):
    r = subprocess.run([sys.executable, PR], cwd=cwd, capture_output=True, text=True)
    return r.returncode, r.stderr
def schreib(cwd, p, inhalt):
    os.makedirs(os.path.dirname(os.path.join(cwd, p)), exist_ok=True)
    open(os.path.join(cwd, p), "w").write(inhalt)
PY = "a = 1\n"
VG = "# 9 · x\n\n## Chefworte\n\nWörtlich, mit Zeit.\n\n- **01.12., 10:00**, Chef in Sitzung Sokrates:\n> alt\n\n## Übergaben\n"
CW = "- **01.12., 16:38**, Chef in Sitzung Sokrates:\n> Ja.\n\n"
def repo(t, name, zweig="main"):
    r = os.path.join(t, name)
    g(t, "init", "-q", "-b", "main", r)
    for k, v in (("user.email", "x@x"), ("user.name", "x")): g(r, "config", k, v)
    schreib(r, "tools/x.py", PY * 3); schreib(r, "tools/x_test.py", PY); schreib(r, "tools/sub/y.py", PY); schreib(r, "docs/vorgang/9.md", VG)
    g(r, "add", "-A"); g(r, "commit", "-qm", "c1")
    if zweig != "main": g(r, "checkout", "-q", "-b", zweig)
    return r
with tempfile.TemporaryDirectory() as t:
    r = repo(t, "1"); schreib(r, "tools/x.py", PY * 5); g(r, "add", "-A")
    rc, err = pruefen(r)
    soll("(1) tools/x.py wächst ohne Chefwort-Zeile: Halt", rc == 1 and "tools/x.py" in err and "+2" in err and "Chefwort" in err, "rc=%s %s" % (rc, err))
    r = repo(t, "2"); schreib(r, "tools/x.py", PY * 5); schreib(r, "docs/vorgang/9.md", VG.replace("\n## Übergaben", CW + "## Übergaben")); g(r, "add", "-A")
    rc, err = pruefen(r)
    soll("(2) mit hinzugefügter Chefwort-Zeile mit Zeit: geht", rc == 0 and "2193" not in err, "rc=%s %s" % (rc, err))
    r = repo(t, "2b"); schreib(r, "tools/x.py", PY * 5); schreib(r, "docs/vorgang/9.md", VG.replace("\n## Übergaben", "- Chef sagt ja\n\n## Übergaben")); g(r, "add", "-A")
    rc, err = pruefen(r)
    soll("(2b) Zeile ohne Zeit zählt nicht: Halt", rc == 1 and "tools/x.py" in err, "rc=%s %s" % (rc, err))
    r = repo(t, "2c"); schreib(r, "docs/vorgang/9.md", VG.replace("\n## Übergaben", CW + "## Übergaben")); g(r, "commit", "-qam", "chefwort")
    schreib(r, "tools/x.py", PY * 5); g(r, "add", "-A")
    rc, err = pruefen(r)
    soll("(2c) Chefwort-Zeile im Commit direkt davor: geht", rc == 0, "rc=%s %s" % (rc, err))
    r = repo(t, "2d"); schreib(r, "docs/vorgang/9.md", VG.replace("\n## Übergaben", CW + "## Übergaben")); g(r, "commit", "-qam", "chefwort")
    schreib(r, "f", "1\n"); g(r, "add", "f"); g(r, "commit", "-qm", "anderes")
    schreib(r, "tools/x.py", PY * 5); g(r, "add", "-A")
    rc, err = pruefen(r)
    soll("(2d) Chefwort-Zeile zwei Commits davor: Halt", rc == 1 and "tools/x.py" in err, "rc=%s %s" % (rc, err))
    r = repo(t, "3"); schreib(r, "tools/x_test.py", PY * 9); g(r, "add", "-A")
    rc, err = pruefen(r)
    soll("(3) nur *_test.py wächst: geht", rc == 0, "rc=%s %s" % (rc, err))
    r = repo(t, "4"); schreib(r, "tools/sub/y.py", PY * 9); g(r, "add", "-A")
    rc, err = pruefen(r)
    soll("(4) Datei in Unterordner von tools/ wächst: geht", rc == 0, "rc=%s %s" % (rc, err))
    r = repo(t, "5"); schreib(r, "tools/x.py", PY); g(r, "add", "-A")
    rc, err = pruefen(r)
    soll("(5) tools/ schrumpft: geht", rc == 0, "rc=%s %s" % (rc, err))
    r = repo(t, "5b"); g(r, "mv", "tools/x.py", "tools/z.py")
    rc, err = pruefen(r)
    soll("(5b) Umbenennen ohne Wachstum: geht", rc == 0, "rc=%s %s" % (rc, err))
    r = repo(t, "6"); g(r, "checkout", "-q", "-b", "b"); schreib(r, "tools/neu.sh", "echo\n" * 4); g(r, "add", "-A"); g(r, "commit", "-qm", "b")
    g(r, "checkout", "-q", "main"); m = g(r, "merge", "-q", "--no-commit", "--no-ff", "b")
    rc, err = pruefen(r)
    soll("(6) Merge auf main mit Wachstum ohne Zeile: Halt", g(r, "rev-parse", "-q", "--verify", "MERGE_HEAD").stdout.strip() != ""
         and rc == 1 and "tools/neu.sh" in err and "+4" in err, "rc=%s %s %s" % (rc, err, m.stderr))
    r = repo(t, "7", "claude/werkzeug-x"); schreib(r, "tools/x.py", PY * 9); g(r, "add", "-A")
    rc, err = pruefen(r)
    soll("(7) Arbeitszweig: geht", rc == 0, "rc=%s %s" % (rc, err))
print("COMMIT-PRUEFUNG-2193 %s" % ("gut" if not fehler else "%d rot" % fehler))
sys.exit(1 if fehler else 0)

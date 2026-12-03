# 2150: Regel 374 („Video auf main“) hält ein Zusammenführen nicht mehr an, wenn das Video unverändert von MERGE_HEAD kommt;
# neues oder geändertes Video hält weiter an. Aufruf: python3 tools/commit_pruefung_2150_test.py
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
    open(os.path.join(cwd, p), "wb").write(inhalt)
def repo(t, name):
    r = os.path.join(t, name)
    g(t, "init", "-q", "-b", "start", r)
    for k, v in (("user.email", "x@x"), ("user.name", "x")): g(r, "config", k, v)
    schreib(r, "f", b"1\n"); g(r, "add", "f"); g(r, "commit", "-qm", "c1")
    g(r, "checkout", "-q", "-b", "a"); schreib(r, "x.mp4", b"film-a"); g(r, "add", "x.mp4"); g(r, "commit", "-q", "--no-verify", "-m", "a: video")
    g(r, "checkout", "-q", "-b", "b", "start"); schreib(r, "g", b"2\n"); g(r, "add", "g"); g(r, "commit", "-q", "--no-verify", "-m", "b: g")
    m = g(r, "merge", "-q", "--no-commit", "--no-ff", "a")
    return r, m
with tempfile.TemporaryDirectory() as t:
    # (a) Video kommt unverändert von der anderen Seite
    r, m = repo(t, "a")
    soll("(a) Ausgangslage: MERGE_HEAD gesetzt, x.mp4 im Index", g(r, "rev-parse", "-q", "--verify", "MERGE_HEAD").stdout.strip() != ""
         and "x.mp4" in g(r, "diff", "--cached", "--name-only").stdout, m.stderr)
    rc, err = pruefen(r)
    soll("(a) Zusammenführen, Video unverändert von MERGE_HEAD: kein Halt 374", rc == 0 and "Video auf main" not in err, "rc=%s %s" % (rc, err))
    # (b) Video im Zusammenführen geändert
    r, m = repo(t, "b")
    schreib(r, "x.mp4", b"film-geaendert"); g(r, "add", "x.mp4")
    rc, err = pruefen(r)
    soll("(b) Zusammenführen, Video geändert: Halt 374", rc == 1 and "Video auf main (x.mp4)" in err, "rc=%s %s" % (rc, err))
    # (b2) im Zusammenführen kommt ein weiteres, neues Video dazu; nur dieses wird genannt
    r, m = repo(t, "b2")
    schreib(r, "y.webm", b"neu"); g(r, "add", "y.webm")
    rc, err = pruefen(r)
    soll("(b2) Zusammenführen, neues Video dazu: Halt 374 nennt nur y.webm", rc == 1 and "Video auf main (y.webm)" in err, "rc=%s %s" % (rc, err))
    # (c) neues Video ohne Zusammenführen
    r, m = repo(t, "c")
    g(r, "merge", "--abort"); schreib(r, "z.mp4", b"neu"); g(r, "add", "z.mp4")
    rc, err = pruefen(r)
    soll("(c) ohne Zusammenführen, neues Video: Halt 374", rc == 1 and "Video auf main (z.mp4)" in err, "rc=%s %s" % (rc, err))
print("COMMIT-PRUEFUNG-2150 %s" % ("gut" if not fehler else "%d rot" % fehler))
sys.exit(1 if fehler else 0)

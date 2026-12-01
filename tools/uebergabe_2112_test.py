#!/usr/bin/env python3
"""2112 (Chef 30.11., 08:48 „A“): Übergaben einer archivierten Sitzung gibt das Werkzeug ohne Warten auf die Frist frei, wie
abgebrochen (1782, Celery task_reject_on_worker_lost statt SQS-Sichtbarkeitsfrist); ruhend und working warten weiter.
Teil A: `uebergabe.py offen --sitzungen` in einem Wegwerf-Repo (nacktes origin, wie uebergabe_test).
Teil B: `lauf.py --ohne-pull SEITE` ohne Schalter (Takt des Disponenten) gibt im selben Lauf frei und weckt den Empfänger
(Fall 30.11.: die Fristenrunde lief nur mit --sperre, 00:53–08:33 nichts frei). Ohne Netz. Aufruf: python3 tools/uebergabe_2112_test.py"""
import datetime, glob, json, os, re, shutil, subprocess, sys, tempfile
from zoneinfo import ZoneInfo

H = os.path.dirname(os.path.abspath(__file__)); W = os.path.dirname(H)
WZ = os.path.join(H, "uebergabe.py")
BERLIN = ZoneInfo("Europe/Berlin")
fehl = 0
def soll(name, ok, zeige=""):
    global fehl; fehl += not ok; print(("ok  " if ok else "FEHL"), name, ("" if ok else str(zeige)[-1500:]))

d = tempfile.mkdtemp(prefix="ue2112-")
ENV = dict(os.environ, GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@t", GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@t",
           BORNIM_WARN_STAND=os.path.join(d, "warn.json"), BORNIM_MELDUNGEN=os.path.join(d, "meldungen.tsv"))
for k in ("BORNIM_WURZEL", "BORNIM_OHNE_PUSH", "BORNIM_JETZT", "BORNIM_SITZUNG", "GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"): ENV.pop(k, None)
def g(*a, cwd=None): return subprocess.run(["git"] + list(a), cwd=cwd, env=ENV, capture_output=True, text=True)

try:
    # ---- Teil A: uebergabe.py offen --sitzungen
    o = os.path.join(d, "a-origin.git"); A = os.path.join(d, "a")
    g("init", "-q", "--bare", "-b", "main", o); g("clone", "-q", o, A); g("checkout", "-q", "-b", "main", cwd=A)
    os.makedirs(os.path.join(A, "docs"))
    open(os.path.join(A, "docs", "ARBEIT-BESETZUNG.md"), "w").write("| Rolle | Sitzung | Vorgang | Zweig | seit |\n|---|---|---|---|---|\n")
    g("add", "-A", cwd=A); g("commit", "-q", "-m", "start", cwd=A); g("push", "-q", "origin", "main", cwd=A)
    def ue(sid, zeit, *a):
        e = dict(ENV, BORNIM_WURZEL=A, BORNIM_SITZUNG=sid, BORNIM_JETZT=zeit)
        p = subprocess.run([sys.executable, WZ] + list(a), env=e, capture_output=True, text=True)
        return p.returncode, p.stdout + p.stderr
    def datei():
        g("fetch", "-q", "origin", cwd=A); return g("show", "origin/main:docs/vorgang/9112.md", cwd=A).stdout
    def kurz(**st):
        p = os.path.join(d, "s.txt")
        open(p, "w").write("".join("%s | %s | 2026-11-30T07:00:00Z | x | - |\n" % (k, v) for k, v in st.items()) + "# has_more: nein\n")
        return p
    def zeile(k):
        return next((z for z in datei().splitlines() if z.startswith("| %s |" % k)), "")
    ue("session_ABS", "30.11., 09:00", "uebergabe", "9112", "Disponent", "Hinweis eins")
    ue("session_ABS", "30.11., 09:00", "uebergabe", "9112", "Figur", "Auftrag zwei")
    ue("session_ABS", "30.11., 09:00", "uebergabe", "9112", "Prüfer", "Prüfung drei")
    # 1 archiviert, Frist offen → wieder 1
    ue("session_ARCH", "30.11., 09:01", "annehmen", "9112-Ü1", "--frist", "60")
    rc, t = ue("session_DISP", "30.11., 09:10", "offen", "--sitzungen", kurz(session_ARCH="archived"))
    soll("archiviert vor der Frist → wieder offen (Halter archiviert)", "9112-Ü1" in t and "wieder offen (Halter archiviert)" in t, t)
    soll("Zeile 9112-Ü1 steht „offen (wieder 1)“", zeile("9112-Ü1").endswith("| offen (wieder 1) |"), datei())
    # 2 zweites Mal archiviert → steckt fest (1782 bleibt)
    ue("session_ARCH2", "30.11., 09:11", "annehmen", "9112-Ü1", "--frist", "60")
    rc, t = ue("session_DISP", "30.11., 09:12", "offen", "--sitzungen", kurz(session_ARCH2="archived"))
    soll("zweites Mal archiviert → steckt fest", "steckt fest (zweites Mal: Halter archiviert" in t and "| steckt fest (" in zeile("9112-Ü1"), (t, zeile("9112-Ü1")))
    # 3 ruht (idle), Frist offen → bleibt angenommen
    ue("session_RUHT", "30.11., 09:13", "annehmen", "9112-Ü2", "--frist", "60")
    rc, t = ue("session_DISP", "30.11., 09:20", "offen", "--sitzungen", kurz(session_RUHT="idle"))
    soll("ruht vor der Frist → bleibt angenommen", "angenommen session_RUHT" in zeile("9112-Ü2"), zeile("9112-Ü2"))
    # 4 working, Frist offen → bleibt
    ue("session_BAU", "30.11., 09:21", "annehmen", "9112-Ü3", "--frist", "60")
    rc, t = ue("session_DISP", "30.11., 09:25", "offen", "--sitzungen", kurz(session_BAU="working"))
    soll("working vor der Frist → bleibt angenommen", "angenommen session_BAU" in zeile("9112-Ü3"), zeile("9112-Ü3"))
    # 5 Seite wie list_sessions (JSON, session_status ARCHIVED, Bucket COMPLETED) → frei
    js = os.path.join(d, "s.json")
    json.dump({"ccr": {"data": [{"id": "session_RUHT", "session_status": "SESSION_STATUS_ARCHIVED", "status_bucket": "SESSION_STATUS_BUCKET_COMPLETED"},
                                {"id": "session_BAU", "session_status": "SESSION_STATUS_RUNNING", "status_bucket": "SESSION_STATUS_BUCKET_WORKING"}],
                       "has_more": False}}, open(js, "w"))
    rc, t = ue("session_DISP", "30.11., 09:30", "offen", "--sitzungen", js)
    soll("list_sessions-Seite: ARCHIVED → wieder offen", zeile("9112-Ü2").endswith("| offen (wieder 1) |") and "wieder offen (Halter archiviert)" in t, (t, zeile("9112-Ü2")))
    soll("list_sessions-Seite: WORKING bleibt", "angenommen session_BAU" in zeile("9112-Ü3"), zeile("9112-Ü3"))
    # 6 ruht, Frist abgelaufen → wie bisher frei (Frist abgelaufen, Halter ruht)
    ue("session_RUHT2", "30.11., 09:31", "annehmen", "9112-Ü2", "--frist", "5")
    rc, t = ue("session_DISP", "30.11., 09:40", "offen", "--sitzungen", kurz(session_RUHT2="idle"))
    soll("ruht nach der Frist → steckt fest (zweites Mal, Frist abgelaufen)", "steckt fest (zweites Mal: Frist abgelaufen, Halter ruht" in t, t)

    # ---- Teil B: lauf.py ohne Schalter gibt frei und weckt im selben Lauf
    B = os.path.join(d, "B"); OB = os.path.join(d, "b-origin.git")
    os.makedirs(os.path.join(B, "tools"))
    shutil.copytree(os.path.join(W, "docs"), os.path.join(B, "docs"))
    for p in glob.glob(os.path.join(H, "*")):
        if os.path.isfile(p): shutil.copy2(p, os.path.join(B, "tools"))
    jetzt = datetime.datetime.now(BERLIN)
    seit = (jetzt - datetime.timedelta(minutes=10)).strftime("%d.%m., %H:%M"); bis = (jetzt + datetime.timedelta(hours=2)).strftime("%d.%m., %H:%M")
    open(os.path.join(B, "docs", "vorgang", "9112.md"), "w", encoding="utf-8").write(
        "# 9112 · Probe 2112\n\n## Übergaben\n\n| Ü | an | was | seit | Zustand |\n|---|---|---|---|---|\n"
        "| 9112-Ü1 | Disponent | Hinweis Probe 2112 | %s | angenommen session_01PROBEARCHIV bis %s |\n" % (seit, bis))
    g("init", "-q", "--bare", "-b", "main", OB, cwd=d)
    g("init", "-q", "-b", "main", cwd=B); g("add", "-A", cwd=B); g("commit", "-q", "-m", "Stand", cwd=B)
    g("remote", "add", "origin", OB, cwd=B); g("push", "-q", "origin", "main", cwd=B); g("branch", "-q", "-u", "origin/main", cwd=B)
    seite = os.path.join(d, "seite.txt")
    open(seite, "w", encoding="utf-8").write("session_01PROBEARCHIV | archived | %s | Probe | - |\n# has_more: nein\n" % jetzt.strftime("%Y-%m-%dT%H:%M:%SZ"))
    rest = os.path.join(d, "rest.txt")
    r = subprocess.run([sys.executable, os.path.join(B, "tools", "lauf.py"), "--ohne-pull", seite], cwd=B, env=dict(ENV, BORNIM_SITZUNG="session_test2112", BORNIM_LAUF_REST=rest),
                       capture_output=True, text=True, timeout=900)
    alle = open(rest, encoding="utf-8").read() if os.path.isfile(rest) else r.stdout  # alle Zeilen des Laufs (Ausgabe kürzt)
    soll("lauf.py ohne Schalter endet ohne Absturz", r.returncode == 0 and "Traceback" not in r.stderr, r.stderr[-1500:] or r.stdout[-1500:])
    soll("lauf.py ohne Schalter: 9112-Ü1 wieder offen", re.search(r"NICHTS Übergabe: [^\n]*9112-Ü1[^\n]*wieder offen", alle), alle[-2500:])
    ob = g("show", "main:docs/vorgang/9112.md", cwd=OB).stdout
    soll("origin/main: 9112-Ü1 offen (wieder 1)", "| offen (wieder 1) |" in ob, ob)
    soll("selber Lauf weckt den Empfänger (NACHRICHT Ford … 9112-Ü1)", re.search(r"NACHRICHT Ford \| - \| Offene Zeilen an Disponent[^\n]*9112-Ü1", alle), alle[-2500:])
finally:
    shutil.rmtree(d, ignore_errors=True)
print("uebergabe_2112_test: %s" % ("alles grün" if not fehl else "%d FEHL" % fehl))
sys.exit(1 if fehl else 0)

#!/usr/bin/env python3
"""2073: herzschlag.py ohne --datei liest die Zeitmarke von origin/main (nach Fetch), nie die Arbeitskopie; ohne erreichbares origin
weder WECKEN noch NEUSTART, sondern „WACHE unbekannt: origin/main nicht erreichbar …“, Exit 1. Wegwerf-Repo mit nacktem lokalem
origin (Muster lauf_herzschlag_test.py), ohne Netz. Aufruf: python3 tools/herzschlag_2073_test.py"""
import datetime, os, shutil, subprocess, sys, tempfile
from zoneinfo import ZoneInfo

H = os.path.dirname(os.path.abspath(__file__))
BERLIN = ZoneInfo("Europe/Berlin")
fehl = 0
def soll(name, ok, zeige=""):
    global fehl; fehl += not ok; print(("ok  " if ok else "FEHL"), name, "→", str(zeige).strip()[-600:])

d = tempfile.mkdtemp(prefix="herzschlag-2073-")
A = os.path.join(d, "A"); B = os.path.join(d, "B"); O = os.path.join(d, "origin.git")
ENV = dict(os.environ, GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@t", GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@t", GIT_TERMINAL_PROMPT="0")
for k in ("BORNIM_WURZEL", "GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"): ENV.pop(k, None)
def g(*a, cwd=A): return subprocess.run(["git"] + list(a), cwd=cwd, env=ENV, capture_output=True, text=True)
def marke_schreiben(wurzel, t):
    open(os.path.join(wurzel, "docs", "ARBEIT-BESETZUNG.md"), "w", encoding="utf-8").write(
        "# Besetzung\n\n**Stand:** %s (lauf.py)\n" % t.strftime("%d.%m., %H:%M"))
def hs(*a):
    r = subprocess.run([sys.executable, os.path.join(A, "tools", "herzschlag.py")] + list(a), cwd=A, env=ENV, capture_output=True, text=True, timeout=60)
    return r.returncode, r.stdout + r.stderr
try:
    jetzt = datetime.datetime.now(BERLIN)
    alt, frisch = jetzt - datetime.timedelta(hours=3), jetzt - datetime.timedelta(minutes=10)
    os.makedirs(os.path.join(A, "tools")); os.makedirs(os.path.join(A, "docs"))
    shutil.copy2(os.path.join(H, "herzschlag.py"), os.path.join(A, "tools"))
    marke_schreiben(A, alt)
    g("init", "-q", "--bare", "-b", "main", O, cwd=d)
    g("init", "-q", "-b", "main"); g("add", "-A"); g("commit", "-q", "-m", "alt"); g("remote", "add", "origin", O); g("push", "-q", "origin", "main")
    # andere Sitzung (B) pusht eine frische Marke; A holt nicht
    g("clone", "-q", O, B, cwd=d); marke_schreiben(B, frisch); g("commit", "-qam", "frisch", cwd=B); g("push", "-q", "origin", "main", cwd=B)
    rc, z = hs("--wache", "--probe")
    soll("Arbeitskopie 3 h alt, origin/main 10 Min.: --wache gibt WACHE ok mit Marke von origin/main",
         rc == 0 and z.startswith("WACHE ok") and frisch.strftime("%H:%M") in z, (rc, z))
    rc, z = hs()
    soll("Normalaufruf liest ebenso origin/main: HERZSCHLAG ok", rc == 0 and z.startswith("HERZSCHLAG ok") and frisch.strftime("%H:%M") in z, (rc, z))
    rc, z = hs("--wache", "--probe", "--datei", os.path.join(A, "docs", "ARBEIT-BESETZUNG.md"))
    soll("--datei bleibt: liest die Datei (3 h alt) → WECKEN", rc == 2 and z.startswith("WACHE WECKEN Disponent"), (rc, z))
    # origin nicht erreichbar
    g("remote", "set-url", "origin", os.path.join(d, "fehlt.git"))
    rc, z = hs("--wache", "--probe")
    soll("origin nicht erreichbar: „WACHE unbekannt: origin/main nicht erreichbar“, Exit 1, kein WECKEN/NEUSTART",
         rc == 1 and z.startswith("WACHE unbekannt: origin/main nicht erreichbar") and "WECKEN" not in z and "NEUSTART" not in z, (rc, z))
    rc, z = hs("--wache", "--probe", "--geweckt", (jetzt - datetime.timedelta(hours=2)).strftime("%d.%m.%Y %H:%M"))
    soll("origin nicht erreichbar, geweckt vor 2 h: trotzdem kein NEUSTART", rc == 1 and "NEUSTART" not in z and "WECKEN" not in z, (rc, z))
    rc, z = hs()
    soll("origin nicht erreichbar, Normalaufruf: Exit 1, kein ALARM", rc == 1 and "ALARM" not in z and "nicht erreichbar" in z, (rc, z))
finally:
    shutil.rmtree(d, ignore_errors=True)
print("herzschlag_2073_test: %s" % ("alles grün" if not fehl else "%d FEHL" % fehl))
sys.exit(1 if fehl else 0)

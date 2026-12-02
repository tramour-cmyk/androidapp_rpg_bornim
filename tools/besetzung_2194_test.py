#!/usr/bin/env python3
"""2194 (Fund Disponent 02.12., 20:06): ARBEIT-BESETZUNG.md (lauf.py 19:40) führte Sokrates (Notstart) und Karin (Rufname von Hand)
nicht und Axel (Arbeitsplaner, Handstart) als Technik; lauf.py gab „ARCHIVIERE … | Sokrates“ für die laufende Leitung aus.
Drei Fälle wie im Betrieb: Kurzform wie die Seite 19:40, Kopie von tools/ und docs/ in ein Wegwerf-Repo mit eigenem origin,
`lauf.py --ohne-pull SEITE`; geprüft werden die Ausgabe und die gepushte Besetzung. Ohne Netz. Aufruf: python3 tools/besetzung_2194_test.py"""
import datetime, glob, os, shutil, subprocess, sys, tempfile
from zoneinfo import ZoneInfo

H = os.path.dirname(os.path.abspath(__file__)); W = os.path.dirname(H)
sys.path.insert(0, H)
import kosten
fehl = 0
def soll(name, ok, zeige=""):
    global fehl; fehl += not ok; print(("ok  " if ok else "FEHL"), name, ("" if ok else str(zeige)[-1500:]))

SOK, KARIN, AXEL = "session_t2194Sokrates", "session_t2194Karin", "session_t2194Axel"
KARIN_T = "Karin – in Arbeit – 2179 – Held und Gefährten richten sich im Kampf nicht …"
AXEL_T = "Axel – in Arbeit – 1720 – Vordergrund deckt bis zur halben Bildfläche …"
VORGANG = ("# 9994 · Test 2194\n\n## Übergaben\n\n| Ü | an | was | seit | Zustand |\n|---|---|---|---|---|\n"
           "| 9994-Ü1 | Arbeitsplaner | Auftrag schreiben | 02.12., 17:10 | erledigt 02.12., 17:13 %s |\n"
           "| 9994-Ü2 | Sokrates | Frage: Test 2194 | 02.12., 19:00 | offen |\n" % AXEL)

d = tempfile.mkdtemp(prefix="besetzung-2194-")
A = os.path.join(d, "A"); O = os.path.join(d, "origin.git")
ENV = dict(os.environ, GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@t", GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@t",
           BORNIM_WARN_STAND=os.path.join(d, "warn.json"), BORNIM_MELDUNGEN=os.path.join(d, "meldungen.tsv"),
           BORNIM_SITZUNG="session_test2194")
for k in ("BORNIM_WURZEL", "BORNIM_OHNE_PUSH", "BORNIM_JETZT", "GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"): ENV.pop(k, None)
def g(*a, cwd=A):
    return subprocess.run(["git"] + list(a), cwd=cwd, env=ENV, capture_output=True, text=True)
try:
    open(ENV["BORNIM_MELDUNGEN"], "w").close()
    os.makedirs(os.path.join(A, "tools"))
    shutil.copytree(os.path.join(W, "docs"), os.path.join(A, "docs"))
    for p in glob.glob(os.path.join(H, "*")):
        if os.path.isfile(p): shutil.copy2(p, os.path.join(A, "tools"))
    open(os.path.join(A, "docs", "vorgang", "9994.md"), "w", encoding="utf-8").write(VORGANG)
    g("init", "-q", "--bare", "-b", "main", O, cwd=d)
    g("init", "-q", "-b", "main"); g("add", "-A"); g("commit", "-q", "-m", "Stand"); g("remote", "add", "origin", O); g("push", "-q", "origin", "main")
    g("branch", "-q", "-u", "origin/main")
    u = datetime.datetime.now(datetime.timezone.utc)
    iso = lambda m: (u - datetime.timedelta(minutes=m)).strftime("%Y-%m-%dT%H:%M:%SZ")
    seite = os.path.join(d, "seite.txt")
    open(seite, "w", encoding="utf-8").write("# has_more: nein\n"  # wie die Seite des Disponenten 19:40: Sokrates idle, Token unbekannt
        "%s | idle | %s | Sokrates – Leitung (02.12.) | - | %s | -\n" % (SOK, iso(40), iso(105)) +
        "%s | working | %s | %s | - | %s | -\n" % (KARIN, iso(2), KARIN_T, iso(780)) +
        "%s | working | %s | %s | - | %s | -\n" % (AXEL, iso(1), AXEL_T, iso(150)))
    # Einheit: Rolle je Sitzung (kosten.rolle, wie lauf.py sie für Besetzung und Wecker nimmt)
    import rufname
    rufname.DOCS = os.path.join(A, "docs")
    try: ra = kosten.rolle(AXEL_T, iso(150), AXEL)
    except TypeError: ra = kosten.rolle(AXEL_T, iso(150))  # vor 2194: ohne Kennung
    soll("Karin (Rufname außerhalb der Namensliste) zählt als Kampf, nicht Sonstige", kosten.rolle(KARIN_T, iso(780)) == "Kampf", kosten.rolle(KARIN_T, iso(780)))
    soll("Axel (Arbeitsplaner ohne Startsperre, nahm 9994-Ü1 an Arbeitsplaner) zählt als Arbeitsplaner, nicht Technik", ra == "Arbeitsplaner", ra)
    soll("Sokrates-Notstart zählt als Sokrates", kosten.rolle("Sokrates – Leitung (02.12.)", iso(105)) == "Sokrates")
    # Lauf
    r = subprocess.run([sys.executable, os.path.join(A, "tools", "lauf.py"), "--ohne-pull", seite], cwd=A, env=ENV, capture_output=True, text=True, timeout=600)
    soll("lauf.py endet ohne Absturz", r.returncode == 0 and "Traceback" not in r.stderr, r.stderr[-800:] or r.stdout[-800:])
    soll("kein ARCHIVIERE der laufenden Leitung", "ARCHIVIERE %s" % SOK not in r.stdout, [l for l in r.stdout.splitlines() if "Sokrates" in l])
    soll("kein START Sokrates neben der laufenden Leitung", "START Sokrates |" not in r.stdout, [l for l in r.stdout.splitlines() if "Sokrates" in l])
    b = g("show", "main:docs/ARBEIT-BESETZUNG.md", cwd=O).stdout
    zeile = lambda sid: next((l for l in b.splitlines() if sid in l), "")
    soll("Besetzung führt Sokrates als Sokrates", zeile(SOK).startswith("| Sokrates |"), zeile(SOK) or b[-600:])
    soll("Besetzung führt Karin als Kampf zu 2179", zeile(KARIN).startswith("| Kampf |") and "| 2179 |" in zeile(KARIN), zeile(KARIN) or b[-600:])
    soll("Besetzung führt Axel als Arbeitsplaner", zeile(AXEL).startswith("| Arbeitsplaner |"), zeile(AXEL) or b[-600:])
finally:
    shutil.rmtree(d, ignore_errors=True)
print("FEHLER: %d" % fehl if fehl else "alles grün")
sys.exit(1 if fehl else 0)

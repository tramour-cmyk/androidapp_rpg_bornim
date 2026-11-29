#!/usr/bin/env python3
"""2078 (Chef 29.11., 20:01, Votum A): der Disponent wächst langsamer. Je Posten aus Messung 2 (Alter Ego 21:25) ein Fall mit Byte-Grenze:
(1) list_sessions, (2) archive_session, (3) get_session: Haken tools/sitzung-haken.py ersetzt die Antwort (updatedMCPToolOutput) durch
höchstens eine Zeile je Sitzung, volle Antwort als Datei; lauf.py gibt mit der Datei dieselben START und ARCHIVIERE wie mit der Seite.
(4) create_session-Eingabe: START-Zeile trägt den Auftrag als Verweis, nicht wörtlich; `vorgang.py auftrag NR` zeigt ihn wörtlich.
(5) lauf.py im Takt höchstens 2 KB (KONSOLE_MAX). (6) vorgang.py-Aufrufe des Disponenten im Takt höchstens 2 KB.
Haken in .claude/settings.json eingetragen. Ohne Netz, ohne Push. Aufruf: python3 tools/sitzung_2078_test.py"""
import glob, importlib.util, json, os, re, shutil, subprocess, sys, tempfile
H = os.path.dirname(os.path.abspath(__file__)); W = os.path.dirname(H)
sys.path.insert(0, H); sys.argv = sys.argv[:1]
import lauf

fehl = 0
def soll(name, ok, zeige=""):
    global fehl; fehl += not ok; print(("ok  " if ok else "FEHL"), name, ("" if ok else str(zeige)[:500]))

d = tempfile.mkdtemp(prefix="sitzung-2078-")
os.environ["BORNIM_SEITEN"] = os.path.join(d, "seiten")
p = os.path.join(H, "sitzung-haken.py")
haken = None
if os.path.isfile(p):
    spec = importlib.util.spec_from_file_location("sitzung_haken", p); haken = importlib.util.module_from_spec(spec); spec.loader.exec_module(haken)

def ersetzt(werkzeug, text, tid="toolu_test"):
    """Text, den der Disponent sieht: Ersatz des Hakens oder die rohe Antwort."""
    e = {"tool_name": "mcp__claude-code-remote__" + werkzeug, "tool_use_id": tid, "tool_response": [{"type": "text", "text": text}]}
    a = haken.antwort(e, alle=True) if haken else None
    if not a: return text
    return a["hookSpecificOutput"]["updatedMCPToolOutput"][0]["text"]

def sitzung(i, status="SESSION_STATUS_IDLE", bucket="SESSION_STATUS_BUCKET_COMPLETED", titel=None, **k):
    s = {"id": "session_01Test%014d" % i, "title": titel or "Anna – in Arbeit – 20%02d – Probe" % i, "session_status": status,
         "created_at": "2026-11-27T%02d:00:00.000000Z" % (i % 24), "updated_at": "2026-11-27T%02d:05:00.000000Z" % (i % 24),
         "origin": "claude_code_mcp_seed", "unread": True, "environment_kind": "anthropic_cloud", "parent_session_id": "session_01Eltern",
         "status_bucket": bucket, "post_turn_summary": {"recent_action": "Auftrag erledigt und gemeldet, nichts weiter " * 2}}
    s.update(k); return s

def rahmen(obj):
    return ('<other-session nonce="abc" untrusted="true">\nAnother Claude session\'s record (JSON).\n    %s\n</other-session nonce="abc">'
            % json.dumps({"ccr": obj}, ensure_ascii=False))

def zeilen_je_sitzung(t, ids):
    return max([sum(1 for z in t.splitlines() if i in z or ("…" + i[-6:]) in z) for i in ids] or [0])

# (1) list_sessions: 40 Sitzungen, eine Seite mit has_more
daten = [sitzung(i, *(("SESSION_STATUS_ARCHIVED", "SESSION_STATUS_BUCKET_COMPLETED") if i % 3 == 0 else ())) for i in range(40)]
seite = rahmen({"data": daten, "has_more": True, "first_id": daten[0]["id"], "last_id": daten[-1]["id"]})
sieht = ersetzt("list_sessions", seite)
lebend = [s for s in daten if s["session_status"] != "SESSION_STATUS_ARCHIVED"]
grenze = 400 + 130 * len(lebend)
print("BYTE list_sessions: %d vorher, %d nachher (Grenze %d)" % (len(seite.encode()), len(sieht.encode()), grenze))
soll("(1) list_sessions unter %d Byte" % grenze, len(sieht.encode()) <= grenze, len(sieht.encode()))
soll("(1) höchstens eine Zeile je Sitzung", zeilen_je_sitzung(sieht, [s["id"] for s in daten]) <= 1, sieht[:400])
soll("(1) jede lebende Sitzung hat eine Zeile", all(("…" + s["id"][-6:]) in sieht for s in lebend), sieht[:400])
soll("(1) has_more und after_id genannt", "# has_more: ja" in sieht and daten[-1]["id"] in sieht, sieht[-300:])
m = re.match(r"SEITE (\S+) \|", sieht)
soll("(1) erste Zeile nennt die Datei", bool(m) and os.path.isfile(m.group(1)), sieht[:200])
datei = m.group(1) if m else None
if datei: soll("(1) Datei = volle Antwort", open(datei, encoding="utf-8").read() == seite)
ohne = rahmen({"data": daten[:5], "has_more": False})
soll("(1) letzte Seite: # has_more: nein", ersetzt("list_sessions", ohne).endswith("# has_more: nein"))

# (1) lauf.py: dieselben START und ARCHIVIERE mit der Datei des Hakens wie mit der rohen Seite (Takt an einer Kopie)
A = os.path.join(d, "A"); os.makedirs(os.path.join(A, "tools"))
shutil.copytree(os.path.join(W, "docs"), os.path.join(A, "docs"))
for q in glob.glob(os.path.join(H, "*")):
    if os.path.isfile(q): shutil.copy2(q, os.path.join(A, "tools"))
ENV = dict(os.environ, GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@t", GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@t", BORNIM_OHNE_PUSH="1",
           BORNIM_WARN_STAND=os.path.join(d, "warn.json"), BORNIM_MELDUNGEN=os.path.join(d, "meldungen.tsv"), BORNIM_SITZUNG="session_test2078",
           BORNIM_LAUF_VOLL="1")
for k in ("BORNIM_WURZEL", "BORNIM_JETZT", "GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"): ENV.pop(k, None)
open(ENV["BORNIM_MELDUNGEN"], "w").close()
for c in (["init", "-q", "-b", "main"], ["add", "-A"], ["commit", "-q", "-m", "t"]):
    subprocess.run(["git"] + c, cwd=A, env=ENV, capture_output=True)
# echte Fälle: alte ruhende Sitzungen (Archivkandidaten) und eine Sitzung heute
heute = [sitzung(100 + i, created_at="2026-11-29T%02d:00:00.000000Z" % (8 + i), updated_at="2026-11-29T%02d:10:00.000000Z" % (8 + i),
                 titel="%s – in Arbeit – 90%02d – Probe" % (n, i)) for i, n in enumerate(["Berta", "Carl", "Dora"])]
heute.append(sitzung(200, created_at="2026-11-28T20:00:00.000000Z", updated_at="2026-11-28T20:00:00.000000Z", titel="Erich – in Arbeit – 9010 – alt"))
heute += [sitzung(300 + i, created_at="2026-11-29T0%d:00:00.000000Z" % (i + 1), updated_at="2026-11-29T0%d:30:00.000000Z" % (i + 1),
                  titel="Sokrates – Leitung (29.11.)", external_metadata={"usage": {"cost_usd": 2.5 + i}}) for i in range(2)]  # ältere: ARCHIVIERE
takt = rahmen({"data": heute, "has_more": False})
roh = os.path.join(d, "roh.txt"); open(roh, "w", encoding="utf-8").write(takt)
k = ersetzt("list_sessions", takt, "toolu_takt"); m2 = re.match(r"SEITE (\S+) \|", k)
def lauf_takt(seitepfad):
    prog = ("import datetime, sys; sys.path.insert(0, 'tools'); sys.argv = ['lauf.py', '--ohne-pull', %r]\n"
            "import lauf\nlauf.JETZT = datetime.datetime(2026, 11, 29, 14, 0, tzinfo=lauf.BERLIN)\n"
            "lauf.protokoll_pushen = lambda f, n: (print('GEPUSHT-TEST ' + n), True)[1]\nlauf.herzschlag_pushen = lambda leb: None\n"
            "import guthaben\nguthaben.Bremse.erlaubt = lambda *a, **k: None\nlauf.main()\n") % seitepfad
    subprocess.run(["git", "checkout", "-q", "--", "."], cwd=A, env=ENV, capture_output=True)
    r = subprocess.run([sys.executable, "-c", prog], cwd=A, env=dict(ENV, BORNIM_LAUF_REST=os.path.join(d, "rest-%s.txt" % os.path.basename(seitepfad))),
                       capture_output=True, text=True, timeout=600)
    return r, sorted(l for l in r.stdout.splitlines() if l.startswith(("START ", "ARCHIVIERE ", "WEITER ", "BUCHE ", "ÜBERTRAGE ")))
r1, t1 = lauf_takt(roh)
soll("(1) Takt mit roher Seite ohne Absturz", r1.returncode == 0, r1.stderr[-800:])
if m2:
    r2, t2 = lauf_takt(m2.group(1))
    soll("(1) Takt mit Datei des Hakens ohne Absturz", r2.returncode == 0, r2.stderr[-800:])
    soll("(1) dieselben START, ARCHIVIERE, WEITER, BUCHE, ÜBERTRAGE", t1 == t2, (t1, t2))
    soll("(1) Takt archiviert die ältere Leitung", any(x.startswith("ARCHIVIERE " + heute[-2]["id"]) for x in t1), t1)
    print("TAKT Taten: %d (%s)" % (len(t1), ", ".join(sorted(set(x.split()[0] for x in t1)))))
else: soll("(1) Haken legt die Takt-Seite ab", False, k[:200])

# (2) archive_session, (3) get_session: eine Zeile, Kurzzeile für lauf.py, Datei voll
voll = sitzung(7, status="SESSION_STATUS_ARCHIVED", environment_id="env_x", session_context={"sources": [{"git_repository": {"url": "https://x/y"}}], "model": "opus"},
               external_metadata={"usage": {"cost_usd": 1.23}, "context_usage": {"used_tokens": 123456, "max_tokens": 1000000},
                                  "post_turn_summary": {"needs_action": "Soll der Wolf bellen?"}, "turn_handoff": {"tools": ["Bash"] * 40}})
for w, grenze in (("archive_session", 400), ("get_session", 400)):
    roh = rahmen(voll); sieht = ersetzt(w, roh, "toolu_" + w)
    print("BYTE %s: %d vorher, %d nachher (Grenze %d)" % (w, len(roh.encode()), len(sieht.encode()), grenze))
    soll("(%s) %s unter %d Byte" % ("2" if w[0] == "a" else "3", w, grenze), len(sieht.encode()) <= grenze, len(sieht.encode()))
    soll("(%s) %s eine Zeile" % ("2" if w[0] == "a" else "3", w), len(sieht.splitlines()) == 1, sieht)
    if haken and len(sieht.splitlines()) == 1:
        import kosten
        kz = kosten.kurzzeilen(sieht.replace("ARCHIVIERT ", "", 1))
        soll("(%s) Kurzzeile lesbar (Kennung, archived, Kosten, Token)" % w, kz and kz[0]["id"] == voll["id"] and kz[0]["session_status"] == "SESSION_STATUS_ARCHIVED"
             and kz[0]["external_metadata"]["usage"]["cost_usd"] == 1.23 and kz[0]["context_usage"]["used_tokens"] == 123456, sieht)
        soll("(%s) Frage aus post_turn_summary in der Zeile" % w, "Soll der Wolf bellen?" in sieht, sieht)
soll("(2) kurze Antwort (Fehler) bleibt", ersetzt("archive_session", "Error: not found") == "Error: not found")
soll("(3) fremde Werkzeuge bleiben", haken is not None and haken.antwort({"tool_name": "Bash", "tool_response": {"stdout": "x" * 999}}, alle=True) is None)

# (4) START-Zeile: Auftrag als Verweis; vorgang.py auftrag NR zeigt ihn wörtlich
dd = os.path.join(A, "docs")
AUFTRAG = ("1. **Ziel:** WOERTLICH-2078 Probe für den Verweis.\n2. **Systemfrage:** kein neuer Weg.\n3. **Bisher:** nichts.\n"
           "4. **Beachte:** Profil Werkzeug.\n5. **Umsetzen:** Zweig claude/probe.\n6. **Prüfart und Prüfe vor dem Senden:** Test. (1) Grün?\n7. **Zurück:** fertig per vorgang.py.")
open(os.path.join(dd, "vorgang", "9401.md"), "w", encoding="utf-8").write("# 9401 · Test 2078\n\n## Auftrag (29.11., 23:00)\n\n%s\n\n## Chefworte\n" % AUFTRAG)
li = os.path.join(dd, "LISTE-VORGAENGE.md"); SEP = "|---|---|---|---|---|---|---|---|---|---|---|---|\n"
kopf, rest = open(li, encoding="utf-8").read().split(SEP, 1)
open(li, "w", encoding="utf-8").write(kopf + SEP + "| 9401 | Test 2078 9401 | 3 | B Werkzeuge | M | – | – | – | *startbar* | *–* | *0* | *–* |\n" + rest)
lauf.neue_liste()
zs = lauf.start_zeilen("Werkzeug", "9401", "Bau das Werkzeug.", [], docs=dd)
st = next((z for z in zs if z.startswith("START ")), "")
msg = st.split(" | ", 7)[-1].replace("\\n", "\n") if st else ""
k4, auf = lauf._block("Werkzeug", "9401", dd)
print("BYTE START Werkzeug 9401 (create_session-Eingabe): %d" % len(st.encode()))
soll("(4) START-Zeile da", bool(st), zs)
soll("(4) Auftrag nicht wörtlich in der Startnachricht", "WOERTLICH-2078" not in msg, msg[-500:])
soll("(4) Verweis auf vorgang.py auftrag 9401", "vorgang.py auftrag 9401" in msg and "docs/vorgang/9401.md" in msg, msg[-500:])
soll("(4) Ladetext bleibt wörtlich", bool(k4) and k4 in msg, msg[:300])
soll("(4) Kaufrepo-Satz und Nachricht bleiben", "Bau das Werkzeug." in msg and ("add_repo" in msg or "Kaufrepo" not in st), msg[-300:])
r = subprocess.run([sys.executable, os.path.join(A, "tools", "vorgang.py"), "auftrag", "9401"], cwd=A, env=dict(ENV, BORNIM_WURZEL=A),
                   capture_output=True, text=True, timeout=120)
soll("(4) vorgang.py auftrag 9401 zeigt den Auftrag wörtlich", r.returncode == 0 and AUFTRAG in r.stdout and auf and auf.strip() in r.stdout, (r.returncode, r.stdout[:300], r.stderr[-300:]))

# (5) lauf.py im Takt höchstens 2 KB
soll("(5) KONSOLE_MAX höchstens 2048", lauf.KONSOLE_MAX <= 2048, lauf.KONSOLE_MAX)
taten = ["ARCHIVIERE session_01Hmoj7%019d | Werkzeug | 1,20 $ | 20%02d | Anna – in Arbeit – 20%02d – Probe mit langem Titel …" % (i, i, i) for i in range(14)] + [
    "START Figur | opus | env_1 | https://github.com/x/y | main | Anna – 2024 | " + "x" * 6000, "WARNUNG " + "w" * 400]
z5 = lauf.konsole(taten, os.path.join(d, "rest5.txt"))
druck = "".join(l + "\n" for l in z5) + lauf.rest_zeile(taten, os.path.join(d, "rest5.txt")) + "\n"
print("BYTE lauf.py Takt-Konsole: %d" % len(druck.encode()))
soll("(5) Takt-Konsole höchstens 2048 Byte", len(druck.encode()) <= 2048, len(druck.encode()))

# (6) vorgang.py-Aufrufe des Disponenten im Takt (annehmen, erledigt, rueckmeldung, --rolle Disponent) höchstens 2 KB
r = subprocess.run([sys.executable, os.path.join(A, "tools", "vorgang.py"), "--rolle", "Disponent"], cwd=A, env=dict(ENV, BORNIM_WURZEL=A),
                   capture_output=True, text=True, timeout=120)
print("BYTE vorgang.py --rolle Disponent: %d" % len((r.stdout + r.stderr).encode()))
soll("(6) vorgang.py --rolle Disponent höchstens 2048 Byte", len((r.stdout + r.stderr).encode()) <= 2048, len(r.stdout))

# Haken eingetragen
s = json.load(open(os.path.join(W, ".claude", "settings.json"), encoding="utf-8"))
eintr = [e for e in s.get("hooks", {}).get("PostToolUse", []) if any("sitzung-haken.py" in h.get("command", "") for h in e.get("hooks", []))]
soll("Haken in .claude/settings.json (PostToolUse)", len(eintr) == 1, eintr)
if eintr:
    rx = re.compile(eintr[0].get("matcher", ""))
    for w in ("list_sessions", "get_session", "archive_session"):
        soll("Matcher trifft %s" % w, bool(rx.fullmatch("mcp__claude-code-remote__" + w)))
    soll("Matcher trifft create_session nicht", not rx.fullmatch("mcp__claude-code-remote__create_session"))

shutil.rmtree(d, ignore_errors=True)
print("sitzung_2078_test: %s" % ("FEHL %d" % fehl if fehl else "alle grün"))
sys.exit(1 if fehl else 0)

#!/usr/bin/env python3
# 1520: Neustart-Haken: Schwellen je Rolle (Tabelle SCHWELLEN), Sperre ab der Schwelle, Ford und Übergabe nie gesperrt.
# Ohne Netz. Aufruf: python3 tools/neustart-haken_test.py
import importlib.util, json, os, shutil, subprocess, sys, tempfile
HIER = os.path.dirname(os.path.abspath(__file__))
fehl = 0
def soll(name, ok, zeige=""):
    global fehl; fehl += not ok; print(("ok  " if ok else "FEHL"), name, ("" if ok else zeige))

tmp = tempfile.mkdtemp()
HAKEN = os.path.join(HIER, "neustart-haken.py")
# ohne Kaufrepo, ohne Sitzungskennung (kein „Ford (aktuell)“, nicht geschützt), ohne Prüfliste
ENV = {k: v for k, v in os.environ.items() if k not in ("CLAUDE_CODE_REMOTE_SESSION_ID", "BORNIM_NEUSTART_AB", "BORNIM_SPERRE_AB")}
ENV.update(BORNIM_KAUF=os.path.join(tmp, "kein-kauf"), CLAUDE_PROJECT_DIR=tmp, HOME=tmp)
n = [0]

def protokoll(erste, token):
    n[0] += 1
    p = os.path.join(tmp, "p%d.jsonl" % n[0])
    with open(p, "w") as f:
        f.write(json.dumps({"type": "user", "message": {"content": erste}}) + "\n")
        f.write(json.dumps({"type": "assistant", "message": {"usage": {"input_tokens": 2, "cache_read_input_tokens": token - 2}}}) + "\n")
    return p

def vor(erste, token, werkzeug="Bash", eingabe=None):
    sid = "t1520-%d-%d" % (os.getpid(), n[0] + 1)
    e = {"session_id": sid, "transcript_path": protokoll(erste, token), "tool_name": werkzeug, "tool_input": eingabe or {"command": "ls tools"}}
    r = subprocess.run([sys.executable, HAKEN, "vor"], input=json.dumps(e), capture_output=True, text=True, env=ENV)
    for f in ("/tmp/bornim-name-" + sid, "/tmp/bornim-neustart-" + sid + ".json"):
        try: os.remove(f)
        except OSError: pass
    return r.returncode

spec = importlib.util.spec_from_file_location("neustarthaken", HAKEN)
nh = importlib.util.module_from_spec(spec); spec.loader.exec_module(nh)

# Tabelle je Rolle
soll("Tabelle SCHWELLEN vorhanden", isinstance(getattr(nh, "SCHWELLEN", None), dict))
soll("Spike 200/300 Tsd.", nh.schwellen("Spike") == (200000, 300000), nh.schwellen("Spike"))
soll("Werkzeug fest (Chef 27.11., 10:57) 300/450 Tsd.", nh.schwellen("Werkzeug") == nh.FEST_2711 == (300000, 450000))
soll("unbekannte Rolle: Standard", nh.schwellen("") == nh.STANDARD == (200000, 300000))
soll("Sokrates 400/500 Tsd. (1643)", nh.schwellen("Sokrates") == (400000, 500000))
soll("Kaufrepo +200 Tsd. (818)", nh.schwellen("Spike", True) == (400000, 500000))
soll("Erinnerung bei 2/3 der Sperre (Standard)", nh.STANDARD[0] == round(nh.STANDARD[1] * 2 / 3, -5))

# Rolle aus der ersten Nachricht
p = protokoll("Dein Rufname: Tanja (Rolle Werkzeug; Titel, Besetzung, Meldung).\n\nAuftrag", 1000)
soll("Rolle aus Rufnamen-Start (Werkzeug)", nh.rolle(p, "t1520-r1-%d" % os.getpid()) == "Werkzeug", nh.rolle(p, "x"))
p = protokoll("Dein Rufname: Britta (Rolle Spike; Titel)", 1000)
soll("Rolle aus Rufnamen-Start (Spike)", nh.rolle(p, "t1520-r2-%d" % os.getpid()) == "Spike")
for s in ("t1520-r1-%d" % os.getpid(), "t1520-r2-%d" % os.getpid()):
    try: os.remove("/tmp/bornim-name-" + s)
    except OSError: pass

# Sperre am Werkzeugaufruf
W = "Dein Rufname: Tanja (Rolle Werkzeug; Titel)\n\nAuftrag"
soll("Werkzeug 290 Tsd.: frei", vor(W, 290000) == 0)
soll("Werkzeug 460 Tsd.: gesperrt (Übergang 2042)", vor(W, 460000) == 2)
S = "Sokrates – 1727: Leitung"
soll("Sokrates 450 Tsd.: frei", vor(S, 450000) == 0)
soll("Sokrates 510 Tsd.: gesperrt", vor(S, 510000) == 2)

# Disponent nie gesperrt (1574; 2035 Fassung 2, Chef 19:47: am Titel „Rufname – Disponent – …“ bzw. an der ersten Nachricht, keine Handzeile)
soll("Disponent 900 Tsd.: frei", vor("Disponent – Betrieb", 900000) == 0)
soll("Titel mit Rufnamen „Detlef – Disponent – Betrieb“ 900 Tsd.: frei", vor("Detlef – Disponent – Betrieb", 900000) == 0)
soll("Rufnamen-Start Rolle Disponent 900 Tsd.: frei", vor("Dein Rufname: Detlef (Rolle Disponent; Titel, Besetzung, Meldung).\n\nAuftrag", 900000) == 0)
soll("Startnachricht lauf.py --start Disponent („**Kern Büro**“ … „**Disponent**“) 900 Tsd.: frei (2078)", vor("**Kern Büro**\nDu arbeitest im **Büro**; … Disponent und Arbeitsplaner.\n\n**Disponent**\n**Disponent.** Du läufst dauerhaft", 900000) == 0)
soll("Startnachricht Kern Büro mit Rolle Arbeitsplaner 900 Tsd.: gesperrt (2078)", vor("**Kern Büro**\nDu arbeitest im **Büro**; … Disponent und Arbeitsplaner.\n\n**Arbeitsplaner**\nDu planst", 900000) == 2)
soll("„Wache – Disponent (24.11., 07:01)“ 900 Tsd.: gesperrt", vor("Wache – Disponent (24.11., 07:01)", 900000) == 2)
soll("„Disponent-Starter (23.11., 10:13)“ 900 Tsd.: gesperrt", vor("Disponent-Starter (23.11., 10:13)", 900000) == 2)
soll("Fachkraft „Sabine – 2035: rote lauf-Tests“ 900 Tsd.: gesperrt", vor("Sabine – 2035: rote lauf-Tests (25.11., 19:04)", 900000) == 2)
os.makedirs(os.path.join(tmp, "wurzel", "docs"))
open(os.path.join(tmp, "wurzel", "docs", "ARBEIT-BETRIEB.md"), "w", encoding="utf-8").write(
    "# Betrieb\n\n**Disponent (aktuell)** Detlef `session_01Test2035X` (seit 25.11., 19:31)\n**Ford (aktuell)** `session_01Test2035X`\n")
ENV.update(BORNIM_WURZEL=os.path.join(tmp, "wurzel"), CLAUDE_PROJECT_DIR=os.path.join(tmp, "wurzel"), CLAUDE_CODE_REMOTE_SESSION_ID="session_01Test2035X")
soll("Handzeile „Disponent (aktuell)“ mit eigener Kennung, erste Nachricht ohne Rolle, 900 Tsd.: gesperrt (Handzeile zählt nicht)", vor("Weiter: Betrieb", 900000) == 2)
ENV.pop("BORNIM_WURZEL"); ENV.pop("CLAUDE_CODE_REMOTE_SESSION_ID"); ENV["CLAUDE_PROJECT_DIR"] = tmp

# Übergabe, Push, Nachricht an Ford ab der Sperre frei (1537)
soll("Übergabe (Edit ARBEIT-*.md) frei", vor(W, 900000, "Edit", {"file_path": "/home/user/x/docs/ARBEIT-TEAM-SPIKE.md"}) == 0)
soll("Commit und Push frei", vor(W, 900000, "Bash", {"command": "git add -A && git commit -qm x && git push -q origin main"}) == 0)
soll("vorgang.py rueckmeldung frei", vor(W, 900000, "Bash", {"command": "python3 tools/vorgang.py rueckmeldung 1520 \"fertig\""}) == 0)
soll("Nachricht an Ford frei", vor(W, 900000, "mcp__claude-code-remote__send_message", {"message": "Neustart"}) == 0)
soll("anderes Lesen gesperrt", vor(W, 900000, "Read", {"file_path": "/home/user/x/tools/lauf.py"}) == 2)

# 2123 (Chef 23.11., 15:30; Sokrates 30.11., 12:36): die Wache läuft wie der Disponent ohne Neustart, in jeder Startform
def lauf(art, erste, token, werkzeug="Bash"):
    sid = "t2123-%d-%d" % (os.getpid(), n[0] + 1)
    e = {"session_id": sid, "transcript_path": protokoll(erste, token), "tool_name": werkzeug, "tool_input": {"command": "ls tools"}, "prompt": "weiter"}
    r = subprocess.run([sys.executable, HAKEN, art], input=json.dumps(e), capture_output=True, text=True, env=ENV)
    for f in ("/tmp/bornim-name-" + sid, "/tmp/bornim-neustart-" + sid + ".json", "/tmp/bornim-kern-" + sid):
        try: os.remove(f)
        except OSError: pass
    return r.returncode, r.stdout + r.stderr

ZIEL = "Ziel: nichts hängt, ohne dass es jemand merkt. Du misst und meldest, du behebst nichts."
WACHE = {
    "Rufnamen-Start „Dein Rufname: X (Rolle Wache …)“": "Dein Rufname: Wanda (Rolle Wache; Titel, Besetzung, Meldung).\n\n**Wache**\n" + ZIEL,
    "lauf.py --start mit Kern („**Kern …**“ … „**Wache**“)": "**Kern Betrieb**\nDu arbeitest im **Betrieb**; Wache.\n\n**Wache**\n" + ZIEL,
    "lauf.py --start ohne Kern („**Wache**“ zuerst)": "**Wache**\n" + ZIEL + "\n\nAuftrag: Wache – Betrieb",
    "Handstart kopiertexte-uhren.md C": "Auftrag: Wache (Profil docs/profile/Wache.md). Vorgängerin session_01Hmoj78CoScvkasiYmBbPTG ist an der Token-Sperre.",
    "„Du bist **Wache**“": "## Kern\nDu bist **Wache**.\n\nAuftrag: Betrieb",
}
for form, erste in WACHE.items():
    soll("Wache, %s, 900 Tsd.: vor frei" % form, lauf("vor", erste, 900000)[0] == 0)
    c, aus = lauf("nach", erste, 900000)
    soll("Wache, %s, 900 Tsd.: nach ohne Erinnerung" % form, c == 0 and "Neustart-Haken" not in aus, aus[:200])
    c, aus = lauf("prompt", erste, 900000)
    soll("Wache, %s, 900 Tsd.: prompt ohne Erinnerung" % form, "Neustart-Haken" not in aus, aus[:200])
    soll("Wache, %s: liest tool-results nicht gesperrt (2042 nur Disponent)" % form,
         vor(erste, 1000, "Read", {"file_path": "/root/.claude/x/tool-results/a.txt"}) == 0)
# Gegenproben: andere Rollen bleiben gesperrt und erinnert
for wer, erste in (("Werkzeug", W), ("Arbeitsplaner", "Dein Rufname: Knut (Rolle Arbeitsplaner; Titel)\n\nAuftrag"),
                   ("Fachkraft „Wache – Disponent (…)“", "Wache – Disponent (24.11., 07:01)"),
                   ("Kern Büro Arbeitsplaner", "**Kern Büro**\nDu arbeitest im **Büro**.\n\n**Arbeitsplaner**\nDu planst")):
    soll("Gegenprobe %s 900 Tsd.: vor gesperrt" % wer, lauf("vor", erste, 900000)[0] == 2)
    soll("Gegenprobe %s 900 Tsd.: prompt erinnert" % wer, "Neustart-Haken" in lauf("prompt", erste, 900000)[1])
soll("NIE_NEUSTART = {Disponent, Wache}", getattr(nh, "NIE_NEUSTART", None) == {"Disponent", "Wache"})

shutil.rmtree(tmp, ignore_errors=True)
print("neustart-haken_test: %s" % ("alles grün" if not fehl else "%d FEHL" % fehl))
sys.exit(1 if fehl else 0)

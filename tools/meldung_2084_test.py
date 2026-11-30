#!/usr/bin/env python3
"""2084 (Chef 29.11., 14:13: „Vorlage auf Telegram … aber dafür keine Abstimmungsschaltflächen?“): Textmeldung mit Abstimmzeile
„👍 = A, 👎 = B“ trägt die Schaltflächen 👍 👎 wie Bild und Film (2039); Text ohne Abstimmzeile nicht. Antwort-Bezug (--frage,
reply_parameters) und Vorschaukarten aus bleiben. Ohne Netz: --probe und ein Ersatz-curl, der die Felder aufschreibt.
Aufruf: python3 tools/meldung_2084_test.py"""
import os, shutil, subprocess, sys, tempfile
HIER = os.path.dirname(os.path.abspath(__file__))
fehl = 0
def soll(name, ok, zeige=""):
    global fehl; fehl += not ok; print(("ok  " if ok else "FEHL"), name, ("" if ok else zeige))

tmp = tempfile.mkdtemp()
tools = os.path.join(tmp, "tools"); os.makedirs(tools)
for n in os.listdir(HIER):
    if n == "meldung.sh": shutil.copy(os.path.join(HIER, n), tools)
    elif not n.startswith("."): os.symlink(os.path.join(HIER, n), os.path.join(tools, n))
os.makedirs(os.path.join(tmp, "docs"))
open(os.path.join(tmp, "docs", "LISTE-VORGAENGE.md"), "w").write("# Liste\n")
bin_ = os.path.join(tmp, "bin"); os.makedirs(bin_)
log = os.path.join(tmp, "curl.log")
open(os.path.join(bin_, "curl"), "w").write('#!/usr/bin/env bash\nfor a in "$@"; do printf "%%s\\n" "$a"; done >> "%s"\necho \'{"ok":true,"result":{"message_id":1}}\'\n' % log)
os.chmod(os.path.join(bin_, "curl"), 0o755)
open(os.path.join(bin_, "git"), "w").write("#!/usr/bin/env bash\nexit 1\n"); os.chmod(os.path.join(bin_, "git"), 0o755)  # kein Protokoll-Push
ENV = {k: v for k, v in os.environ.items() if k != "TELEGRAM_BOT_TOKEN"}
ENV.update(MELDUNG_WEITER="1", HOME=tmp)
ECHT = dict(ENV, PATH=bin_ + ":" + ENV["PATH"], TELEGRAM_BOT_TOKEN="0:ersatz", MELDUNG_WERKZEUG="1")  # ohne Sperre „erste Meldung“ (1739)

VORLAGE = "2040: Frisur und Bart, Votum A (Vorschlag Doris).\nA: Liste übernehmen; B: neu fassen.\n👍 = A, 👎 = B"
OHNE = "2040: Stand, Liste liegt in entscheiden/"

def probe(*arg):
    r = subprocess.run(["bash", os.path.join(tools, "meldung.sh"), "--probe", *arg], capture_output=True, text=True, env=ENV)
    return r.returncode, r.stdout + r.stderr
def senden(*arg):
    if os.path.exists(log): os.remove(log)
    r = subprocess.run(["bash", os.path.join(tools, "meldung.sh"), *arg], capture_output=True, text=True, env=ECHT)
    return r.returncode, (open(log, encoding="utf-8").read() if os.path.exists(log) else ""), r.stdout + r.stderr

rc, aus = probe("Sokrates", VORLAGE)
print("--probe Vorlage:\n" + aus)
soll("--probe: Text mit „👍 = A, 👎 = B“ zeigt Schaltflächen", rc == 0 and "(Schaltflächen: 👍 👎)" in aus, aus[-300:])
rc, aus = probe("Sokrates", OHNE)
print("--probe ohne Abstimmzeile:\n" + aus)
soll("--probe: Text ohne Abstimmzeile ohne Schaltflächen", rc == 0 and "Schaltflächen" not in aus, aus[-300:])

rc, felder, aus = senden("Sokrates", VORLAGE)
soll("Versand Vorlage: sendMessage mit reply_markup 👍 👎", rc == 0 and "sendMessage" in felder and 'reply_markup={"inline_keyboard":[[{"text":"👍"' in felder, (rc, felder[-400:], aus[-200:]))
soll("Versand Vorlage: Vorschaukarten weiter aus", 'link_preview_options={"is_disabled":true}' in felder, felder[-300:])
rc, felder, aus = senden("Sokrates", OHNE)
soll("Versand ohne Abstimmzeile: kein reply_markup", rc == 0 and "sendMessage" in felder and "reply_markup" not in felder, (rc, felder[-300:], aus[-200:]))
rc, felder, aus = senden("--frage", "5152", "Sokrates", "2040: Liste so lassen?\n👍 = A, 👎 = B")
soll("--frage mit Abstimmzeile: Antwort-Bezug bleibt, dazu Schaltflächen", rc == 0 and 'reply_parameters={"message_id":5152' in felder and "reply_markup=" in felder, (rc, felder[-400:], aus[-200:]))
shutil.rmtree(tmp, ignore_errors=True)
print("MELDUNG2084 %d Fehler" % fehl)
sys.exit(1 if fehl else 0)

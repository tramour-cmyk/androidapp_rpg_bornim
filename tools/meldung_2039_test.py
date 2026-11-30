#!/usr/bin/env python3
"""2039 (Chef 25.11., 19:25: „meiner Chefsache ist nichts zum Angucken … Videos, aber ohne Abstellbeschaltfläche“):
Teil 1: meldung.sh sendet Bild oder Film „<Nr>: …“ nur mit Datei docs/chefsache/ansehen/<nr>-….md oder entscheiden/<nr>[-…].md;
docs/entwurf/ gilt nur für Prüflisten t<Build> (1199, 1208). Teil 2 B: unter jedem Bild und Film mit Nummer zwei Schaltflächen 👍 👎.
Ohne Netz: meldung.sh --probe in einer Kopie von tools/ mit eigenem docs/. Aufruf: python3 tools/meldung_2039_test.py"""
import os, shutil, subprocess, sys, tempfile
HIER = os.path.dirname(os.path.abspath(__file__))
fehl = 0
def soll(name, ok, zeige=""):
    global fehl; fehl += not ok; print(("ok  " if ok else "FEHL"), name, ("" if ok else zeige))

tmp = tempfile.mkdtemp()
tools = os.path.join(tmp, "tools"); os.makedirs(tools)
for n in os.listdir(HIER):   # Kopie von meldung.sh (realpath zeigt auf tmp/tools), Rest verlinkt
    if n == "meldung.sh": shutil.copy(os.path.join(HIER, n), tools)
    elif not n.startswith("."): os.symlink(os.path.join(HIER, n), os.path.join(tools, n))
docs = os.path.join(tmp, "docs")
for o in ("entwurf", "chefsache/ansehen", "chefsache/entscheiden"): os.makedirs(os.path.join(docs, o))
open(os.path.join(docs, "LISTE-VORGAENGE.md"), "w").write("# Liste\n")
bild = os.path.join(tmp, "b.png"); open(bild, "wb").write(b"\x89PNG\r\n\x1a\n")
ENV = {k: v for k, v in os.environ.items() if k not in ("TELEGRAM_BOT_TOKEN",)}
ENV.update(MELDUNG_WEITER="1", HOME=tmp)

def lauf(art, text, datei=bild):
    r = subprocess.run(["bash", os.path.join(tools, "meldung.sh"), "--probe", art, datei, "Ulla", text], capture_output=True, text=True, env=ENV)
    return r.returncode, r.stdout + r.stderr

def leg(pfad, inhalt="# x\n"):
    p = os.path.join(docs, pfad); open(p, "w", encoding="utf-8").write(inhalt); return p

# Teil 1: Datei nur in entwurf/ hält an (Fall 1708 Berit 25.11., 18:44; 2024)
p = leg("entwurf/1708-blut-beleg.md")
rc, aus = lauf("--bild", "1708: Blut am Treffpunkt zum Ansehen")
soll("Bild 1708 mit Datei nur in entwurf/: nichts gesendet", rc == 2, (rc, aus[-300:]))
soll("Halt-Text nennt ansehen/", "chefsache/ansehen/1708-" in aus, aus[-300:])
leg("entwurf/2024-prankenhieb-beleg.md")
film = os.path.join(tmp, "f.mp4"); open(film, "wb").write(b"")
rc, aus = lauf("--film", "2024: Kroggs Prankenhieb", film)
soll("Film 2024 mit Datei nur in entwurf/: nichts gesendet", rc == 2 and "ansehen" in aus, (rc, aus[-300:]))
os.remove(p)
leg("chefsache/ansehen/1708-blut-beleg.md")
rc, aus = lauf("--bild", "1708: Blut am Treffpunkt zum Ansehen")
soll("Bild 1708 mit ansehen/1708-….md: geht (Probe)", rc == 0, (rc, aus[-300:]))
# Teil 2 B: Schaltflächen 👍 👎 unter Bild und Film mit Nummer
soll("Bild 1708 trägt Schaltflächen 👍 👎", "Schaltflächen: 👍 👎" in aus, aus[-300:])
leg("chefsache/entscheiden/2040-frisur-bart.md")
rc, aus = lauf("--bild", "2040: Frisur und Bart")
soll("entscheiden/2040-….md: geht", rc == 0, (rc, aus[-300:]))
leg("chefsache/entscheiden/2041.md")
rc, aus = lauf("--datei", "2041: Bild in voller Größe")
soll("entscheiden/2041.md: geht", rc == 0, (rc, aus[-300:]))
# Prüfliste t<Build> darf weiter aus entwurf/ (1199, 1208)
leg("entwurf/t301-hoehle.md", "# t301 Prüfliste\nAPK: x\n\n| # | Art | Nr. | Was | Wo und wie | Passt | Falsch |\n|---|---|---|---|---|---|---|\n"
    "| 301.1 | Handy | 1566 | Wasser | Höhle betreten | glänzt | matt |\n")
rc, aus = lauf("--bild", "t301.1: Höhlenwasser")
soll("Prüfliste t301 aus entwurf/: geht", rc == 0, (rc, aus[-300:]))
soll("Prüfpunkt trägt Schaltflächen", "Schaltflächen: 👍 👎" in aus, aus[-300:])
# Text ohne Bild: keine Schaltflächen
r = subprocess.run(["bash", os.path.join(tools, "meldung.sh"), "--probe", "Ulla", "1708: Stand"], capture_output=True, text=True, env=ENV)
soll("Text ohne Bild: keine Schaltflächen", r.returncode == 0 and "Schaltflächen" not in r.stdout, r.stdout[-200:] + r.stderr[-200:])
shutil.rmtree(tmp, ignore_errors=True)
print("MELDUNG2039 %d Fehler" % fehl)
sys.exit(1 if fehl else 0)

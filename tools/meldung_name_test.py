#!/usr/bin/env python3
"""Chef 09.12., 17:07 und 18:34: meldung.sh nimmt Bild, Datei und Film mit „Name: …“ statt Vorgangsnummer am Textanfang an
(ohne Datei auf Chefsache); mit Nummer ohne Datei und ganz ohne Kopf bleibt es bei „nichts gesendet“. Nur --probe, sendet nichts.
Aufruf: python3 tools/meldung_name_test.py"""
import os, subprocess, sys, tempfile

HIER = os.path.dirname(os.path.abspath(__file__))
fehler = 0
def soll(name, ok, info=""):
    global fehler
    print(("ok   " if ok else "FEHL ") + name, "" if ok else info)
    if not ok: fehler += 1

tmp = tempfile.mkdtemp()
bild = os.path.join(tmp, "b.png"); open(bild, "wb").write(b"\x89PNG\r\n\x1a\n")
film = os.path.join(tmp, "f.mp4"); open(film, "wb").write(b"x")

def lauf(opt, datei, text):
    env = dict(os.environ, MELDUNG_WEITER="1", MELDUNG_WERKZEUG="1")
    r = subprocess.run([os.path.join(HIER, "meldung.sh"), "--probe", opt, datei, "Test", text], env=env,
                       capture_output=True, text=True, timeout=60)
    return r.returncode, r.stdout + r.stderr

for opt, d in (("--bild", bild), ("--datei", bild)):
    rc, o = lauf(opt, d, "Ida: Kampftext als Bild")
    soll(f"{opt} mit „Ida: …“ geht", rc == 0, o)
    rc, o = lauf(opt, d, "Ida: Kampftext als Bild")
    soll(f"{opt} mit Name: keine Chefsache-Forderung", "Chefsache" not in o and "ansehen" not in o, o)
    rc, o = lauf(opt, d, "Kampftext ohne Kopf")
    soll(f"{opt} ohne Kopf: nichts gesendet", rc == 2 and "Namen" in o, o)
    rc, o = lauf(opt, d, "99999.1: Probe ohne Datei")
    soll(f"{opt} mit Nummer ohne Datei: weiter nichts gesendet", rc == 2 and "keine Datei" in o, o)
rc, o = lauf("--bild", bild, "[Ida]: in Klammern")
soll("--bild mit „[Ida]: …“ geht", rc == 0, o)
print("MELDUNGNAME %d Fehler" % fehler)
sys.exit(1 if fehler else 0)

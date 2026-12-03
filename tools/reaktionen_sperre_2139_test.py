#!/usr/bin/env python3
"""2139: Stop-Haken (gepusht-haken.py) hält Sokrates und Alter Ego einmal an, solange ein 👍 des Chefs auf eine Meldung mit
Vorgangsnummer (ab 30.11.) nicht im Vorgangsarchiv steht („Nachricht <Kennung>“). Probedaten für reaktionen.tsv, meldungen.tsv
und Archiv, ohne Netz; Arbeitskopien leer (kein Push-Befund). Aufruf: python3 tools/reaktionen_sperre_2139_test.py"""
import importlib.util, io, json, os, sys, tempfile

H = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, H)
import reaktionen
s = importlib.util.spec_from_file_location("gepusht_haken", os.path.join(H, "gepusht-haken.py"))
gh = importlib.util.module_from_spec(s); s.loader.exec_module(gh)
gh.orte = lambda: []  # kein Push-Befund, nur 2139 zählt

SIEBEN = [("5225", "2032", "11:38", "11:50"), ("5226", "2074", "11:38", "11:47"), ("5227", "2071", "11:52", "11:58"),
          ("5232", "2045", "12:02", "12:05"), ("5233", "2034", "12:03", "12:04"), ("5234", "1694", "13:16", "13:34"),
          ("5235", "1694", "13:16", "13:34"), ("5237", "9", "13:52", "13:57")]
d = tempfile.mkdtemp(prefix="sperre-2139-")
fehl = 0
def soll(name, ok, zeige=""):
    global fehl; fehl += not ok; print(("ok  " if ok else "FEHL"), name, ("" if ok else "→ " + str(zeige)[-500:]))

def lage(reakt, meld, archiv="", netz=True):
    """reakt: [(Kennung, Emoji, Zeit)], meld: [(Kennung, Nummern, Datum Zeit)]."""
    r = "".join("%d\t2026-11-30 %s\treaktion\t%s\t%s\t\t\t\n" % (100 + i, t, e, k) for i, (k, e, t) in enumerate(reakt))
    m = "".join("%s\t%s\tSokrates\ttext\t%s\n" % (w, n, k) for k, n, w in meld)
    def zl(zweig, datei, streng=False):
        if not netz: return None, ""
        return "kopf", r if zweig == "reaktionen" else m
    reaktionen.zweig_lesen = zl
    reaktionen.archiv_text = lambda: archiv

def zug(kopf, aktiv=False):
    """Stop-Haken mit einem Verlauf, dessen letzte Antwort mit KOPF beginnt; (Exit, stderr)."""
    tr = os.path.join(d, "t.jsonl")
    open(tr, "w", encoding="utf-8").write(json.dumps({"type": "user", "message": {"content": "frage"}}) + "\n" +
        json.dumps({"type": "assistant", "message": {"content": [{"type": "text", "text": kopf + " Antwort."}]}}) + "\n")
    alt_in, alt_err = sys.stdin, sys.stderr
    sys.stdin = io.StringIO(json.dumps({"transcript_path": tr, "stop_hook_active": aktiv})); sys.stderr = io.StringIO()
    try: rc = gh.main()
    finally: err = sys.stderr.getvalue(); sys.stdin, sys.stderr = alt_in, alt_err
    return rc, err

SOK = "**Sokrates** [30.11., 18:20]"
AE = "**Alter Ego** [30.11., 18:20]"
MELD = [(k, n, "2026-11-30 " + w) for k, n, w, _ in SIEBEN]
REAKT = [(k, "👍", t) for k, _, _, t in SIEBEN]

# 1–8: jeder der sieben Fälle (5234/5235 einzeln) ohne Archiveintrag hält an, mit Eintrag durch
for k, n, w, t in SIEBEN:
    lage([(k, "👍", t)], MELD)
    rc, err = zug(SOK)
    soll("ohne Archiv hält an: Nachricht %s (%s)" % (k, n), rc == 2 and ("Nachricht %s" % k) in err and "2139" in err, (rc, err))
    lage([(k, "👍", t)], MELD, archiv="- **x** (30.11., 👍 (Telegram, %s), Nachricht %s) → **y**\n" % (t, k))
    rc, err = zug(SOK)
    soll("mit Archiv durch: Nachricht %s" % k, rc == 0 and not err, (rc, err))
# alle sieben zugleich: eine Meldung nennt alle; Archiv mit Kennungsliste lässt durch
lage(REAKT, MELD)
rc, err = zug(SOK)
soll("alle sieben offen: hält an und nennt alle", rc == 2 and all(("Nachricht %s" % k) in err for k, _, _, _ in SIEBEN), (rc, err))
lage(REAKT, MELD, archiv="Nachrichten 5225, 5226, 5227, 5232, 5233, 5234, 5235 und 5237\n")
soll("alle sieben im Archiv (Kennungsliste): durch", zug(SOK) == (0, ""), zug(SOK))
# Alter Ego hält ebenso an
lage(REAKT[:1], MELD)
rc, err = zug(AE)
soll("Alter Ego hält an", rc == 2 and "Nachricht 5225" in err, (rc, err))
# Durchlassen
lage([("6001", "👍", "14:00")], [("6001", "", "2026-11-30 13:59")])
soll("👍 auf Meldung ohne Nummer: durch", zug(SOK) == (0, ""), zug(SOK))
lage([("6002", "👍", "14:00")], [("6002", "t300.9", "2026-11-30 13:59")])
soll("👍 auf Prüfpunkt t300.9 (keine Vorgangsnummer): durch", zug(SOK) == (0, ""), zug(SOK))
lage([("6003", "👍", "14:00")], [("6003", "2032", "2026-11-29 23:50")])
soll("👍 auf Meldung vor 30.11.: durch", zug(SOK) == (0, ""), zug(SOK))
for emo in ("👎", "✅", "❤"):
    lage([("5225", emo, "11:50")], MELD)
    soll("%s statt 👍: durch" % emo, zug(SOK) == (0, ""), zug(SOK))
lage(REAKT, MELD, netz=False)
soll("Netzfehler (Zweige nicht geholt): durch", zug(SOK) == (0, ""), zug(SOK))
def wirft(*a, **k): raise RuntimeError("kein Netz")
lage(REAKT, MELD); reaktionen.zweig_lesen = wirft
soll("Fehler beim Lesen: durch", zug(SOK) == (0, ""), zug(SOK))
lage(REAKT, MELD)
for kopf in ("**Werkzeug** [30.11., 18:20]", "**Disponent** [30.11., 18:20]", "Antwort ohne Kopf, Sokrates erwähnt"):
    soll("andere Rolle (%s): durch" % kopf[:14], zug(kopf) == (0, ""), zug(kopf))
soll("zweites Beenden (stop_hook_active): durch", zug(SOK, aktiv=True) == (0, ""), zug(SOK, aktiv=True))
print("reaktionen_sperre_2139_test: %s" % ("alles grün" if not fehl else "%d FEHL" % fehl))
sys.exit(1 if fehl else 0)

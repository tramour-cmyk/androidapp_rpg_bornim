#!/usr/bin/env python3
"""1983 (Chef 23.11., 07:27 A und 07:40 Regel A): ein freier Prüfer bekommt den nächsten Prüfauftrag per Wecker, bis er drei Vorgänge
geprüft hat, nie einen Vorgang, den er schon geprüft hat; danach ARCHIVIERE und START Prüfer. Zählung wie 2058 (lauf.auftraege_der_sitzung,
ZAEHL_WORTE["Prüfer"]): ein Vorgang mit Rückmeldung „ja“, „nein“, „Beleg fehlt“, „nein, Auftrag“ oder „ja, Lauf frei“ der Sitzung;
„Hinweis“ zählt nicht. uebergabe.wecker(…, "Prüfer", scharf=True) in einer Kopie ohne Git und Netz:
(a) 1 geprüft → Wecker; (b) 3 → kein Wecker, START Prüfer, ARCHIVIERE „archivieren“; (c) Nr schon geprüft → kein Wecker für Nr,
anderer freier Prüfer oder START; (d) „ja, Lauf frei“ zählt, „Hinweis“ nicht; (e) PRÜFER-Zeile nennt 200 Tsd. und 60 Minuten.
Aufruf: python3 tools/uebergabe_1983_test.py"""
import os, shutil, subprocess, sys, tempfile

H = os.path.dirname(os.path.abspath(__file__))
fehl = 0
def soll(name, ok, zeige=""):
    global fehl; fehl += not ok; print(("ok  " if ok else "FEHL"), name, ("" if ok else str(zeige)[-1500:]))

P1, P2 = "session_test1983eins", "session_test1983zwei"
def bes_zeile(sid, name): return "| Prüfer | [%s – Prüfer – frei](https://claude.ai/code/%s) | Betrieb | – | 02.12., 06:00 |\n" % (name, sid)
def rueck(sid, wort): return "- **02.12., 06:00**, Prüfer (`%s`):\n> %s (Test, Prüfer, 02.12., 06:00): Test 1983\n\n" % (sid, wort)

d = tempfile.mkdtemp(prefix="ue1983-")
try:
    V = os.path.join(d, "docs", "vorgang")
    def fall(name, prufer, rueckm, nr="9850"):
        """prufer: [(sid, name)]; rueckm: {nr: [(sid, wort)]}, Nr mit „a“ am Ende liegt im Archiv. Ausgabe von wecker."""
        shutil.rmtree(os.path.join(d, "docs"), ignore_errors=True); os.makedirs(os.path.join(V, "archiv"))
        open(os.path.join(d, "docs", "ARBEIT-BESETZUNG.md"), "w", encoding="utf-8").write(
            "| Rolle | Sitzung | Vorgang | Zweig | seit |\n|---|---|---|---|---|\n" + "".join(bes_zeile(*p) for p in prufer))
        for n, rs in rueckm.items():
            p = os.path.join(V, "archiv", n[:-1] + ".md") if n.endswith("a") else os.path.join(V, n + ".md")
            open(p, "w", encoding="utf-8").write("# %s · Test 1983\n\n## Rückmeldungen\n\n%s## Übergaben\n" % (n, "".join(rueck(*r) for r in rs)))
        prog = "import sys; sys.path.insert(0, %r); import uebergabe; uebergabe.wecker(%r, %r, 'Prüfer', scharf=True)" % (H, nr, nr + "-Ü1")
        env = dict(os.environ, BORNIM_WURZEL=d, GIT_CEILING_DIRECTORIES=os.path.dirname(d))
        for k in ("GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE", "BORNIM_JETZT"): env.pop(k, None)
        r = subprocess.run([sys.executable, "-c", prog], cwd=d, env=env, capture_output=True, text=True, timeout=300)
        soll("%s: ohne Absturz" % name, r.returncode == 0, r.stderr)
        return r.stdout
    def wecker(t, sid): return any(l.startswith("WECKER %s |" % sid) for l in t.splitlines())
    def start(t): return any(l.startswith("START Prüfer 9850") for l in t.splitlines())
    def archiv(t, sid): return any(l.startswith("ARCHIVIERE %s |" % sid) and "archivieren" in l for l in t.splitlines())

    t = fall("a", [(P1, "Eins")], {"9801": [(P1, "ja")]})
    soll("(a) 1 geprüft → Wecker an P1", wecker(t, P1) and not start(t), t)
    soll("(e) PRÜFER-Zeile nennt 200 Tsd. und 60 Minuten", any(l.startswith("PRÜFER %s" % P1) and "200 Tsd." in l and "60 Minuten" in l for l in t.splitlines()), t)

    drei = {"9801": [(P1, "ja")], "9802": [(P1, "nein"), (P1, "ja")], "9803a": [(P1, "Beleg fehlt")], "9803": [(P1, "ja")]}
    t = fall("b", [(P1, "Eins")], drei)
    soll("(b) 3 geprüft (Archivkopie einmal) → kein Wecker, START Prüfer, ARCHIVIERE archivieren", not wecker(t, P1) and start(t) and archiv(t, P1), t)
    t = fall("b2", [(P1, "Eins"), (P2, "Zwei")], drei)
    soll("(b2) P1 mit 3, P2 frei → Wecker an P2, ARCHIVIERE P1", wecker(t, P2) and not wecker(t, P1) and archiv(t, P1) and not start(t), t)

    t = fall("c", [(P1, "Eins")], {"9850": [(P1, "Beleg fehlt")]})
    soll("(c) P1 hat 9850 geprüft (Beleg fehlt) → kein Wecker, START", not wecker(t, P1) and start(t), t)
    t = fall("c2", [(P1, "Eins"), (P2, "Zwei")], {"9850": [(P1, "nein")], "9801": [(P2, "ja")]})
    soll("(c2) P1 hat 9850 geprüft, P2 frei → Wecker an P2", wecker(t, P2) and not wecker(t, P1) and not start(t), t)

    t = fall("d", [(P1, "Eins")], {"9811": [(P1, "ja, Lauf frei")], "9812": [(P1, "nein, Auftrag")], "9813": [(P1, "nein, steckt fest")]})
    soll("(d) „ja, Lauf frei“, „nein, Auftrag“ zählen → 3, kein Wecker", not wecker(t, P1) and start(t) and archiv(t, P1), t)
    t = fall("d2", [(P1, "Eins")], {"9850": [(P1, "Hinweis: x")], "9821": [(P1, "Hinweis")], "9822": [(P1, "Hinweis")], "9823": [(P1, "ja")],
                                    "9824": [(P1, "jawohl")], "9825": [("session_andere", "ja")]})
    soll("(d2) „Hinweis“ (auch zu 9850), „jawohl“ und fremde Sitzung zählen nicht → Wecker an P1", wecker(t, P1) and not start(t), t)
finally:
    shutil.rmtree(d, ignore_errors=True)
print("ROT: %d Fälle" % fehl if fehl else "GRÜN")
sys.exit(1 if fehl else 0)

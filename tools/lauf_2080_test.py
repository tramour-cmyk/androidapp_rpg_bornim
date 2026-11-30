#!/usr/bin/env python3
"""2080 (Chef 29.11., 13:21: „wenn ein Themenblock 5 alt hat, dann sind das die 5 alt, die gebaut werden“): Startplätze streng nach
Stufe über alle Bereiche (zeile_rang), nicht eine Fachkraft je Block. Fälle an einer Liste nur aus Testzeilen (Kopie von tools/ und
docs/, ohne Netz, ohne Push), Testdeckel wie lauf_2066_test D:
(A) 5 Eilt Kampf (Block 2), je 1 Muss Regeln (Block 10) und Welt (Block 5), Deckel 5 → 5 START Kampf zu den 5 Eilt-Nummern, kein Muss.
(B) 2 Eilt Kampf, dieselben Muss, Deckel 3 → 2 START Kampf, dann Muss Regeln (Blockrang vor Welt), Welt nicht.
(C) Doppelstart derselben Nummer bleibt gesperrt (2049): 3 Eilt Kampf, Sitzung „Kampf – 9401 …“ arbeitet → START Kampf 9402 und
    9403, kein START 9401; in keinem Fall eine Nummer zweimal.
(D) wie C, dazu arbeitet eine Sitzung einer anderen Rolle an 9402 (Beleglauf 30.11., 00:23: Kampf startete 1708, an der „Dana – in
    Arbeit – 1708“ arbeitete) → weiterer START Kampf nur 9403.
2080-Ü5 (Chef 30.11., 06:31 👍: höchstens 6 Fachkräfte zugleich, Jetzt/Eilt dürfen darüber), echte Bremse ohne Chefwort-Laufsperre:
(E) 2 Fachkräfte laufen (Figur, Klang), 3 Eilt Kampf, Muss Regeln und Welt → Kampf 9401–9403, Regeln 9412 (6 laufen), Welt nicht.
(F) 8 Eilt Kampf, keine läuft → 7 START Kampf (Eilt eine über die Höchstzahl, 2002 B), 9408 nicht.
Aufruf: python3 tools/lauf_2080_test.py"""
import glob, os, re, shutil, subprocess, sys, tempfile
H = os.path.dirname(os.path.abspath(__file__)); W = os.path.dirname(H)

fehl = 0
def soll(name, ok, zeige=""):
    global fehl; fehl += not ok; print(("ok  " if ok else "FEHL"), name, ("" if ok else str(zeige)[-1500:]))

AUFTRAG = open(os.path.join(W, "docs", "vorgang", "2006.md"), encoding="utf-8").read().split("## Auftrag (23.11., 22:09)\n", 1)[1].split("\n## ", 1)[0]
SEP = "|---|---|---|---|---|---|---|---|---|---|---|---|\n"
def zeile(n, bl, ber, kl):
    return "| %s | Test 2080 %s | %d | %s | %s | – | – | – | *startbar* | *–* | *0* | *–* |\n" % (n, n, bl, ber, kl)
KAMPF = [("940%d" % i, 2, "E Kampf", "Eilt") for i in range(1, 9)][:5]
KAMPF8 = [("940%d" % i, 2, "E Kampf", "Eilt") for i in range(1, 9)]
MUSS = [("9411", 5, "E Welt", "M"), ("9412", 10, "G Balance", "M")]  # Liste: Welt vor Regeln; Blockrang: Regeln (10) vor Welt (5)
FACH_NICHT = ("Arbeitsplaner", "Prüfer", "Tester", "Tagesbericht", "Wochenzählung", "Sokrates")

d = tempfile.mkdtemp(prefix="lauf-2080-")
try:
    A = os.path.join(d, "A"); os.makedirs(os.path.join(A, "tools"))
    shutil.copytree(os.path.join(W, "docs"), os.path.join(A, "docs"))
    for p in glob.glob(os.path.join(H, "*")):
        if os.path.isfile(p): shutil.copy2(p, os.path.join(A, "tools"))
    shutil.copytree(os.path.join(H, "umstellung1727"), os.path.join(A, "tools", "umstellung1727"))
    b = os.path.join(A, "docs", "ARBEIT-BETRIEB.md")
    betrieb = "".join(l for l in open(b, encoding="utf-8").read().splitlines(True) if "Startsperre " not in l)
    li = os.path.join(A, "docs", "LISTE-VORGAENGE.md")
    kopf, rest = open(li, encoding="utf-8").read().split(SEP, 1)
    rest = re.sub(r"\A(\|[^\n]*\n)+", "", rest)  # alle echten Zeilen raus: nur Testzeilen
    for n, *_ in KAMPF8 + MUSS:
        open(os.path.join(A, "docs", "vorgang", "%s.md" % n), "w", encoding="utf-8").write("# %s · Test 2080\n\n## Auftrag (23.11., 22:09)\n%s\n" % (n, AUFTRAG))
    ENV = dict(os.environ, GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@t", GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@t", BORNIM_OHNE_PUSH="1", BORNIM_LAUF_VOLL="1",
               BORNIM_MELDUNGEN=os.path.join(d, "meldungen.tsv"), BORNIM_SITZUNG="session_test2080")
    for k in ("BORNIM_WURZEL", "BORNIM_JETZT", "GIT_DIR", "GIT_WORK_TREE", "GIT_INDEX_FILE"): ENV.pop(k, None)
    subprocess.run(["git", "init", "-q", "-b", "main"], cwd=A, env=ENV, capture_output=True)

    def lauf(fall, zeilen, deckel, kurz="", echt=False):
        """lauf.py an der Kopie mit Testzeilen und Testdeckel (Fachkräfte zugleich); (alle Zeilen, [(Rolle, Nr)] der Fachkraft-STARTs).
        echt: Bremse unverändert, nur ohne Chefwort-Laufsperre und Guthabenstufe (2080-Ü5: dann gilt guthaben.HOECHSTZAHL)."""
        open(b, "w", encoding="utf-8").write(betrieb)
        open(li, "w", encoding="utf-8").write(kopf + SEP + "".join(zeile(*z) for z in zeilen) + rest)
        open(ENV["BORNIM_MELDUNGEN"], "w").close()
        for c in (["add", "-A"], ["commit", "-q", "-m", "Test 2080 " + fall]):
            subprocess.run(["git"] + c, cwd=A, env=ENV, capture_output=True)
        seite = os.path.join(d, "seite-%s.txt" % fall)
        open(seite, "w", encoding="utf-8").write(kurz + "# has_more: nein\n")
        prog = ("import datetime, sys; sys.path.insert(0, 'tools'); sys.argv = ['lauf.py', '--ohne-pull', %r]\n"
                "import lauf\nlauf.JETZT = datetime.datetime(2026, 11, 28, 21, 0, tzinfo=lauf.BERLIN)\n"
                "lauf.protokoll_pushen = lambda f, n: (print('GEPUSHT-TEST ' + f('').replace(chr(10), ' ')), True)[1]\nlauf.herzschlag_pushen = lambda leb: None\n"
                "import guthaben\nZ = [0]\n"
                + ("guthaben.obergrenze = lambda j, a=None: None\nguthaben.laufsperre = lambda j, a=None: None\n"
                   "guthaben.stufe = lambda b, j: ('unbekannt', None, None)\n" if echt else
                "guthaben.Bremse.erlaubt = lambda self, r, kl, z: None if not guthaben.fachkraft(r) or Z[0] < %d else 'Testdeckel %d Fachkräfte'\n"
                "guthaben.Bremse.zaehle = lambda self, r, z: Z.__setitem__(0, Z[0] + (1 if guthaben.fachkraft(r) else 0))\n" % (deckel, deckel))
                + "lauf.main()\n") % (seite,)
        r = subprocess.run([sys.executable, "-c", prog], cwd=A, env=dict(ENV, BORNIM_WARN_STAND=os.path.join(d, "warn-%s.json" % fall)),
                           capture_output=True, text=True, timeout=600)
        soll("%s: Lauf ohne Absturz" % fall, r.returncode == 0, r.stderr[-1500:])
        zl = r.stdout.splitlines()
        nrs = [n for n, *_ in zeilen]
        starts = [(l[6:].split(" |")[0], next((n for n in nrs if " – %s" % n in l or "Vorgang %s " % n in l), "?")) for l in zl if l.startswith("START ")]
        return zl, [s for s in starts if s[0] not in FACH_NICHT and s[1] != "?"]  # „?“: offene Übergabe einer echten Nummer aus docs/, nicht Sache des Tests

    def zeig(zl): return [l[:170] for l in zl if l.startswith(("START", "NICHTS", "WEITER", "NUR MUSS", "WARNUNG-LAUT", "Startsperre", "- "))]

    zl, fach = lauf("A", KAMPF + MUSS, 5)
    soll("A: 5 Eilt in einem Block, Deckel 5 → 5 START Kampf zu 9401–9405", fach == [("Kampf", n) for n, *_ in KAMPF], (fach, zeig(zl)))
    soll("A: kein Muss-Start", not any(n in ("9411", "9412") for _, n in fach), fach)
    sp = [l for l in zl if l.startswith("GEPUSHT-TEST") and "Startsperre" in l]
    soll("A: Startsperre nennt alle 5 Kampf-Nummern", bool(sp) and all("Kampf 940%d" % i in sp[-1] for i in range(1, 6)), sp)

    zl, fach = lauf("B", KAMPF[:2] + MUSS, 3)
    soll("B: 2 Eilt Kampf, Deckel 3 → Kampf 9401, 9402, dann Muss Regeln 9412", fach == [("Kampf", "9401"), ("Kampf", "9402"), ("Regeln", "9412")], (fach, zeig(zl)))
    soll("B: Muss Welt 9411 nach Blockrang hinter Regeln, kein START", not any(n == "9411" for _, n in fach), fach)

    kurz = "session_test2080kampf | working | 2026-11-28T19:55:00Z | Kampf – 9401 Test 2080 9401 | 1.0 | 2026-11-28T19:30:00Z\n"
    zl, fach = lauf("C", KAMPF[:3] + MUSS, 5, kurz)
    soll("C: Sitzung arbeitet an 9401 → kein zweiter START 9401", not any(n == "9401" for _, n in fach), (fach, zeig(zl)))
    soll("C: übrige Eilt der Rolle starten: Kampf 9402, 9403, dann Muss Regeln, Welt", fach == [("Kampf", "9402"), ("Kampf", "9403"), ("Regeln", "9412"), ("Welt", "9411")], (fach, zeig(zl)))
    soll("C: keine Nummer zweimal", len({n for _, n in fach}) == len(fach), fach)

    kurz += "session_test2080planer | working | 2026-11-28T19:58:00Z | Arbeitsplaner – 9402 offene Übergabe | 1.0 | 2026-11-28T19:40:00Z\n"
    zl, fach = lauf("D", KAMPF[:3] + MUSS, 5, kurz)
    soll("D: Nummer in Arbeit bei einer anderen Rolle (Planer 9402) → kein weiterer START dazu", fach[:1] == [("Kampf", "9403")] and not any(n in ("9401", "9402") for _, n in fach), (fach, zeig(zl)))

    kurz = ("session_test2080figur | working | 2026-11-28T19:55:00Z | Figur – 9501 Test | 1.0 | 2026-11-28T19:30:00Z\n"
            "session_test2080klang | working | 2026-11-28T19:56:00Z | Klang – 9502 Test | 1.0 | 2026-11-28T19:31:00Z\n")
    zl, fach = lauf("E", KAMPF[:3] + MUSS, 0, kurz, echt=True)
    soll("E: Höchstzahl 6, 2 laufen → Kampf 9401–9403, Regeln 9412, Welt nicht", fach == [("Kampf", "9401"), ("Kampf", "9402"), ("Kampf", "9403"), ("Regeln", "9412")], (fach, zeig(zl)))
    soll("E: Zeile LAUFSPERRE nennt höchstens 6 Fachkräfte", any(l.startswith("LAUFSPERRE ") and "höchstens 6 Fachkräfte zugleich" in l for l in zl), zeig(zl))
    zl, fach = lauf("F", KAMPF8 + MUSS, 0, echt=True)
    soll("F: 8 Eilt Kampf, keine läuft → 7 START Kampf (Eilt eine über 6), 9408 und Muss nicht", fach == [("Kampf", "940%d" % i) for i in range(1, 8)], (fach, zeig(zl)))
finally:
    shutil.rmtree(d, ignore_errors=True)

print("lauf_2080_test: %s" % ("alles grün" if not fehl else "%d FEHL" % fehl))
sys.exit(1 if fehl else 0)

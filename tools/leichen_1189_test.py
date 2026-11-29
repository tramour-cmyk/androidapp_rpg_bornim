#!/usr/bin/env python3
"""1189 (Auftrag 29.11., 20:33, Jutta; Sokrates 18:39 b): Leichenprüfung alle 48 h als Übergabezeile an den Disponenten.
Fälligkeit aus der letzten Zeile „Leichenprüfung TT.MM., HH:MM“ in docs/vorgang/1189.md oder archiv/1189.md (fehlt sie: sofort),
K aus Vorgangsarchiv und „## Chefworte“ jeder Vorgangsdatei (48 h), G aus startbar.leichen(tage=7), Text höchstens 800 Zeichen,
K vor G, vierter Lauf zusätzlich eine Zeile an Sokrates (Rückstufungsprüfung). Fester `jetzt`, Testtexte, kein Push.
Aufruf: python3 tools/leichen_1189_test.py"""
import datetime, os, sys, tempfile
H = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, H); sys.argv = sys.argv[:1]
import startbar, lauf, uebergabe

fehl = 0; faelle = 0
def soll(name, f):
    global fehl, faelle
    faelle += 1
    try: ok, zeige = f()
    except Exception as e: ok, zeige = False, "%s: %s" % (type(e).__name__, e)
    fehl += not ok; print(("ok  " if ok else "FEHL"), name, ("" if ok else str(zeige)[-1500:]))

J = datetime.datetime(2026, 11, 29, 21, 0)
startbar.jahr_von = lambda t, m: datetime.date(2026, m, t)  # Test unabhängig vom Tag des Laufs

KOPF = ("| Nr. | Titel | Block | Bereich | Kl. | wartet auf | Bezug | Zweig | *Stand* | *Sitzung* | *Runde* | *Kosten* |\n"
        "|---|---|---|---|---|---|---|---|---|---|---|---|\n")
def zeile(nr, warte="–", stand="startbar"):
    return "| %s | Testzeile %s | 7 | Q QM | M | %s | – | – | *%s* | *–* | *0* | *–* |\n" % (nr, nr, warte, stand)
docs = tempfile.mkdtemp(prefix="leichen-1189-")
for o in ("chefsache", "vorgang/archiv"): os.makedirs(os.path.join(docs, o))
def schreib(name, text): open(os.path.join(docs, name), "w", encoding="utf-8").write(text)
schreib("chefsache/themenbloecke.md", "| 7 | Firma | Werkzeug | nein | – | Q QM | – |\n")
schreib("LISTE-VORGAENGE.md", "# Liste\n\n" + KOPF + zeile("9101", "Chef") + zeile("9102", "–", "erledigt") + zeile("9104", "Chef")
        + zeile("9107", "Chef") + zeile("9108", "Chef"))
schreib("LISTE-VORGAENGE-ARCHIV.md", "| Nr. | Titel | Besitzer | Kl. | Bereich | Kosten | Vorrat | Stand |\n|---|---|---|---|---|---|---|---|\n"
        "| 9103 | Alt | Tom | M | Q QM | – | – | erledigt 20.11. |\n")
# Vorgangsarchiv: Urteil 29.11., 10:00 nennt 9105 (ohne Zeile, ohne Archiv: K), 9102 (erledigt) und 9103 (Archiv): kein Fund
schreib("VORGANGSARCHIV.md", "# Archiv\n\n- **9105, 9102, 9103 A** (29.11., 10:00, Chef): ja\n- **9109 A** (25.11., 10:00, Chef): alt\n"
        "- **9300.4 bestanden** (29.11., 11:00, Chef an Sokrates): Prüfpunkt 4 von t9300\n")
schreib("vorgang/B9300.md", "# B9300 · Prüfliste t9300\n")  # 1189-Ü6 (Prüfer 22:20): 301.6–301.10 waren Buildpunkte von t301
def chefwort(nr, zeit): schreib("vorgang/%s.md" % nr, "# %s · Test\n\n## Chefworte\n\n- **%s**, Chef in Sitzung X (`session_t`):\n> ja\n" % (nr, zeit))
chefwort("9101", "29.11., 18:00")  # Zeile wartet auf Chef, älter als das Wort: K
chefwort("9104", "29.11., 12:00")  # Zeile nach dem Wort geändert (neue Frage): kein Fund (R39)
chefwort("9107", "26.11., 12:00")  # älter als 48 h: kein Fund
chefwort("9102", "29.11., 12:00")  # erledigt: kein Fund (R109)
schreib("vorgang/9108.md", "# 9108\n\n## Rückmeldungen\n\n- **29.11., 12:00**, Chef in Sitzung X:\n> nicht im Abschnitt Chefworte\n")
startbar.DOCS = docs; startbar.neu_laden()
ZEITEN = {"9101": J - datetime.timedelta(hours=10), "9104": J - datetime.timedelta(hours=1),
          "9107": J - datetime.timedelta(days=5), "9108": J - datetime.timedelta(days=5)}

def lp(k, tt, funde=3): return "| 1189-Ü%d | Disponent | Leichenprüfung %s, %d Funde: K: –; G: – | %s | offen |\n" % (k, tt, funde, tt)
def kurz(): return startbar.leichenpruefung_faellig(J, texte=[], k=[], g={})

# 1. keine Zeile → fällig
soll("keine Leichenprüfungszeile: sofort fällig", lambda: ((w := kurz()) is not None and w.startswith("Leichenprüfung 29.11., 21:00"), w))
# 2. letzte vor 47 h → nicht fällig; offene Zeile sperrt nicht, der Abstand zählt
soll("letzte vor 47 h: nicht fällig", lambda: ((w := startbar.leichenpruefung_faellig(J, texte=[lp(4, "27.11., 22:00")], k=[], g={})) is None, w))
# 3. letzte vor 48 h (offen) → fällig; jüngste zählt, auch aus dem Archiv
soll("letzte vor 48 h (offen): fällig", lambda: ((w := startbar.leichenpruefung_faellig(J, texte=[lp(4, "27.11., 21:00")], k=[], g={})) is not None, w))
soll("jüngste Zeile zählt, auch aus archiv/1189.md", lambda: (
    (w := startbar.leichenpruefung_faellig(J, texte=[lp(4, "25.11., 21:00"), lp(5, "28.11., 09:00")], k=[], g={})) is None, w))

# 4. K aus dem Vorgangsarchiv, 5. K aus „## Chefworte“, 6. Erledigtes und Archiv kein Fund, R39
K = []
def k_lesen():
    K[:] = startbar.urteil_fehlfaelle(48, jetzt=J, zeiten=ZEITEN); return True, K
soll("urteil_fehlfaelle läuft", k_lesen)
kn = lambda: [n for n, _ in K]
soll("K aus Vorgangsarchiv: 9105 ohne Zeile und ohne Archiv", lambda: ("9105" in kn(), K))
soll("K aus ## Chefworte: 9101 wartet auf Chef, Wort jünger als die Zeile", lambda: ("9101" in kn(), K))
soll("erledigte (9102) und archivierte (9103) Nummer: kein Fund", lambda: ("9102" not in kn() and "9103" not in kn(), K))
soll("Buildpunkt 9300.4 (docs/vorgang/B9300.md): kein Fund (1189-Ü6, R39)", lambda: ("9300.4" not in kn(), K))
soll("Zeile nach dem Wort geändert (9104), Wort älter 48 h (9107), Chef nicht in ## Chefworte (9108): kein Fund",
     lambda: (not {"9104", "9107", "9108", "9109"} & set(kn()), K))

# 7. Text: höchstens 800 Zeichen, K vor G, Rest als „+N weitere“, eine Nummer nur einmal
G = {"Tom": {"ohne Bewegung seit 7 Tagen": [str(1000 + i) for i in range(200)]},
     "Werkzeug": {"Unternummern alle erledigt": ["9101", "777"]}}
def text_pruefen():
    w = startbar.leichenpruefung_faellig(J, texte=[], k=[("9105", "ohne Zeile (Urteil 29.11., 10:00)"), ("9101", "wartet auf Chef (Chefwort 29.11., 18:00)")], g=G)
    ok = (w is not None and len(w) <= 800 and w.index("9105") < w.index("1000") and "weitere (`startbar.py --leichen 7`)" in w
          and w.count("9101") == 1 and ", 203 Funde" in w)
    return ok, "%d Zeichen: %s" % (len(w or ""), w)
soll("Text ≤ 800 Zeichen, K vor G, Rest „+N weitere“, Nummer einmal", text_pruefen)

# 8. lauf.leichenpruefung_anlegen: genau eine Zeile an den Disponenten, zweiter Lauf in 48 h keine, vierter Lauf auch an Sokrates
rufe = []
def ue(nr, an, was):
    rufe.append((nr, an, was)); return "1189-Ü%d" % (len(rufe) + 10)
uebergabe.uebergabe = ue
startbar.leichen = lambda jetzt=None, tage=14: {"Tom": {"ohne Bewegung seit %d Tagen" % tage: ["1001"]}}
startbar.urteil_fehlfaelle = lambda stunden=48, jetzt=None, **k: [("9105", "ohne Zeile")]
datei = os.path.join(docs, "vorgang", "1189.md")
def lauf_bei(t, inhalt=None):
    if inhalt is not None: open(datei, "w", encoding="utf-8").write(inhalt)
    lauf.JETZT = t.replace(tzinfo=lauf.BERLIN); aus = []; vor = len(rufe)
    lauf.leichenpruefung_anlegen(aus); return rufe[vor:], aus
def erster():
    neu, aus = lauf_bei(J, "# 1189\n\n## Übergaben\n\n| Ü | an | was | seit | Zustand |\n|---|---|---|---|---|\n")
    ok = len(neu) == 1 and neu[0][:2] == ("1189", "Disponent") and "NICHTS Disponent: Leichenprüfung 1189-Ü11 angelegt" in aus
    if neu: open(datei, "a", encoding="utf-8").write("| 1189-Ü11 | Disponent | %s | 29.11., 21:00 | offen |\n" % neu[0][2])
    return ok, (neu, aus)
soll("lauf: fällig → genau eine Zeile an den Disponenten, Ausgabe NICHTS", erster)
soll("lauf: zweiter Lauf 1 h später → keine Zeile", lambda: ((r := lauf_bei(J + datetime.timedelta(hours=1)))[0] == [], r))
def vierter():
    t = "# 1189\n\n## Übergaben\n\n" + lp(4, "23.11., 21:00", 5) + lp(5, "25.11., 21:00", 4) + lp(6, "27.11., 21:00", 0)
    neu, aus = lauf_bei(J, t)
    ok = (len(neu) == 2 and neu[0][1] == "Disponent" and neu[1][:2] == ("1189", "Sokrates")
          and neu[1][2] == "Rückstufungsprüfung: Funde je Lauf 5, 4, 0, 2; Werkzeugkosten 0 $")
    return ok, (neu, aus)
soll("lauf: vierter Lauf → zusätzlich eine Zeile an Sokrates", vierter)
def sechster():
    t = "# 1189\n\n" + "".join(lp(4 + i, "%02d.11., 21:00" % (19 + 2 * i), 1) for i in range(5))
    neu, _ = lauf_bei(J, t); return len(neu) == 1, neu
soll("lauf: sechster Lauf → keine Zeile an Sokrates", sechster)
def fehler():
    alt = uebergabe.uebergabe; uebergabe.uebergabe = lambda *a: (_ for _ in ()).throw(uebergabe.Fehler("Test"))
    try: neu, aus = lauf_bei(J, "# 1189\n")
    finally: uebergabe.uebergabe = alt
    return any(l.startswith("WARNUNG Leichenprüfung 1189") for l in aus), aus
soll("lauf: Fehler beim Schreiben → WARNUNG", fehler)
def im_lauf():
    q = open(os.path.join(H, "lauf.py"), encoding="utf-8").read()
    return q.count("    leichenpruefung_anlegen(ausgabe)") == 1 and q.index("    wochentermine_anlegen(ausgabe)") < q.index("    leichenpruefung_anlegen(ausgabe)"), ""
soll("lauf.main ruft leichenpruefung_anlegen neben wochentermine_anlegen", im_lauf)
def nicht_mehr_montags():
    return all(not t.startswith("Leichenprüfung") for t, _, _ in startbar.wochentermine_faellig(J, scharf=True)), ""
soll("wochentermine_faellig legt keine Leichenprüfungszeile mehr an", nicht_mehr_montags)
def blame_fremd():
    # lauf.py liest die Liste aus ../bornim-main/docs: git blame muss im Repo der Liste laufen, sonst fehlt G „ohne Bewegung“
    import subprocess
    r = tempfile.mkdtemp(prefix="leichen-1189-git-"); os.makedirs(os.path.join(r, "docs"))
    open(os.path.join(r, "docs", "LISTE-VORGAENGE.md"), "w", encoding="utf-8").write("a\nb\n")
    env = dict(os.environ, GIT_AUTHOR_NAME="t", GIT_AUTHOR_EMAIL="t@t", GIT_COMMITTER_NAME="t", GIT_COMMITTER_EMAIL="t@t")
    for c in (["init", "-q"], ["add", "-A"], ["commit", "-q", "-m", "x"]): subprocess.run(["git", "-C", r] + c, env=env, capture_output=True)
    startbar._GIT.clear()
    z = startbar.zeilen_zeiten(J, pfad=os.path.join(r, "docs", "LISTE-VORGAENGE.md"))
    return len(z) == 2 and all(z), z
soll("zeilen_zeiten liest Git im Repo der Liste (bornim-main)", blame_fremd)

print("%s: %d von %d Fällen grün" % ("GRÜN" if not fehl else "ROT", faelle - fehl, faelle))
sys.exit(1 if fehl else 0)

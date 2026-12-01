#!/usr/bin/env python3
"""1642: Startwarnung nach 6 h als Vorgang, Zähler hoch; Warnung weg → Vorgang erledigt; unter 6 h nichts; Pflegezeilen fallen weg.
Besitzer als Profil (eine Quelle, auch für den Start-Haken); nach dem Push Übergabe an den Besitzer für neue Vorgänge und für offene
Werkzeug-Vorgänge ohne docs/vorgang/<Nr>.md (je Vorgang einmal); scheitert sie, steht es in der Ausgabe. Kein echter Push, kein Wecker."""
import contextlib, datetime, importlib.util, io, json, os, re, sys, tempfile
HIER = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HIER)
import startwarnung as W, startbar

jetzt = W.jetzt()
echt, echt_git = W.zeige, W.git
fehler = []
w = dict(schluessel="groesse:docs/ARBEIT-BETRIEB.md", besitzer=W.datei_besitzer("docs/ARBEIT-BETRIEB.md"), code="Größe",
         text="docs/ARBEIT-BETRIEB.md hat 31953 Bytes (Grenze 30000)")

# Besitzer fest, als Profil (Ford → Disponent, Perikles → Arbeitsplaner, Diogenes → Prüfer)
soll = {"docs/ARBEIT-BETRIEB.md": "Disponent", "docs/ARBEIT-PRUEFUNG.md": "Prüfer", "docs/ARBEIT-PROJEKT.md": "Arbeitsplaner",
        "docs/ARBEIT-TEAM-SPIKE.md": "Arbeitsplaner", "STORY-MERKMALE-TIERE.md": "Story", "docs/irgendwas.md": "Arbeitsplaner"}
for p, b in soll.items():
    if W.datei_besitzer(p) != b: fehler.append("Besitzer %s: %s statt %s" % (p, W.datei_besitzer(p), b))
alt = {"Ford", "Perikles", "Diogenes"}
tabellen = list(W.VORRAT.values()) + list(W.ROLLE.values()) + list(W.FREMD.values())
if alt & set(tabellen): fehler.append("alte Rollennamen in den Tabellen: %s" % sorted(alt & set(tabellen)))
if any(b not in startbar.profile() for b in tabellen): fehler.append("Tabellen nicht nur Profile: %s" % sorted(set(tabellen) - set(startbar.profile())))


def lauf(stand, liste=None):
    W.stand_laden = lambda ref="origin/main": stand
    W.zeige = lambda ref, p: (liste if (p == W.LISTE and liste is not None) else ("" if p == W.STAND else echt(ref, p)))
    return W.berechnen("origin/main", [w], jetzt)

# unter 6 h: kein Vorgang
aus, m = lauf({w["schluessel"]: {"seit": (jetzt - datetime.timedelta(hours=5)).isoformat()}})
if m or "| Startwarnung" in aus.get(W.LISTE, ""): fehler.append("unter 6 h angelegt")
if any(z.startswith("| Pflege |") for z in aus.get(W.LISTE, echt("origin/main", W.LISTE)).split("\n")): fehler.append("Pflegezeile blieb")

# über 6 h: Vorgang (Zeile über startbar.vorgangsliste, nicht Spaltentext), Besitzer Disponent im Stand, Zähler hoch
aus, m = lauf({w["schluessel"]: {"seit": (jetzt - datetime.timedelta(hours=7)).isoformat()}})
st = json.loads(aus.get(W.STAND, "{}"))
nr = st.get(w["schluessel"], {}).get("vorgang")
if not nr: fehler.append("kein Vorgang nach 7 h")
else:
    d = next((x for x in startbar.vorgangsliste(aus[W.LISTE]) if x["nr"] == nr), None)
    if not d or d["wort"] != "startbar" or "Startwarnung" not in d["titel"] or d["kl"] != "K": fehler.append("Zeile falsch: %s" % (d and d["zeile"]))
    if st[w["schluessel"]].get("besitzer") != "Disponent": fehler.append("Besitzer im Stand %s" % st[w["schluessel"]].get("besitzer"))
    mm = re.search(r"Nächste freie Vorgangsnummer: (\d+)", aus.get("docs/ARBEIT-BETRIEB.md", ""))
    if not mm or int(mm.group(1)) != int(nr) + 1: fehler.append("Zähler nicht hoch")
    liste = aus[W.LISTE]
    aus2, m2 = lauf(st, liste)
    if m2: fehler.append("zweimal angelegt: %s" % m2)
    if not hasattr(W, "uebergaben"): fehler.append("keine Übergabe nach dem Push (W.uebergaben fehlt)")
    else:
        # Übergaben: neuer Vorgang an Disponent, offene Werkzeug-Vorgänge ohne Datei nachgeholt, je Vorgang einmal
        offen = [x for x in startbar.vorgangsliste(liste) if "Von Werkzeug (Startwarnung" in x["titel"] and x["wort"] != "erledigt"]
        dateien = {}
        W.stand_laden = lambda ref="origin/main": st
        W.zeige = lambda ref, p: (liste if p == W.LISTE else dateien.get(p, "") if p.startswith("docs/vorgang/") else echt(ref, p))
        gerufen = []
        W.uebergabe_rufen = lambda n, an, was: (gerufen.append((n, an, was)), dateien.__setitem__("docs/vorgang/%s.md" % n, "x"))
        with contextlib.redirect_stdout(io.StringIO()): W.uebergaben("origin/main")
        an = {n: b for n, b, _ in gerufen}
        if an.get(nr) != "Disponent": fehler.append("Übergabe neuer Vorgang %s an %s" % (nr, an.get(nr)))
        ohne = [x["nr"] for x in offen if not echt("origin/main", "docs/vorgang/%s.md" % x["nr"])]
        if not ohne or any(n not in an for n in ohne): fehler.append("nicht nachgeholt: %s (gerufen %s)" % (ohne, sorted(an)))
        if len(gerufen) != len(an): fehler.append("doppelt übergeben")
        vorher = len(gerufen)
        with contextlib.redirect_stdout(io.StringIO()): W.uebergaben("origin/main")
        if len(gerufen) != vorher: fehler.append("zweiter Lauf übergab erneut")
        # Übergabe scheitert: laut
        dateien.clear()
        def kaputt(n, an, was): raise RuntimeError("kein Netz")
        W.uebergabe_rufen = kaputt
        o = io.StringIO()
        with contextlib.redirect_stdout(o): ok = W.uebergaben("origin/main")
        if ok or "startwarnung: Übergabe %s fehlgeschlagen: kein Netz" % nr not in o.getvalue(): fehler.append("Fehlschlag still: %r" % o.getvalue()[:200])
        # pflegen: Übergabe erst nach gelungenem Push
        folge = []
        W.sammeln = lambda ref="origin/main", taeglich=True: [w]
        W.berechnen = lambda basis, ws, zeit: ({W.LISTE: liste}, ["%s bei Disponent: x" % nr])
        def git(*a, eingabe=None, env=None):
            if a[0] == "push": folge.append("push")
            return type("R", (), dict(returncode=0, stdout="abc\n"))()
        W.git = git
        W.uebergaben = lambda ref: folge.append("uebergaben " + ref) or True
        with contextlib.redirect_stdout(io.StringIO()): W.pflegen(False)
        if folge != ["push", "uebergaben abc"]: fehler.append("pflegen: Folge %s" % folge)
        W.git = echt_git
    # Warnung weg: erledigt
    import importlib; importlib.reload(W)
    W.stand_laden = lambda ref="origin/main": st
    W.zeige = lambda ref, p: (liste if p == W.LISTE else ("" if p == W.STAND else echt(ref, p)))
    aus3, m3 = W.berechnen("origin/main", [], jetzt)
    z3 = next((z for z in aus3.get(W.LISTE, "").split("\n") if z.startswith(f"| {nr} |")), "")
    if "erledigt, Warnung weg" not in z3: fehler.append("nicht erledigt: " + z3)

# Start-Haken: Besitzer aus startwarnung (eine Quelle)
spec = importlib.util.spec_from_file_location("neustarthaken", os.path.join(HIER, "neustart-haken.py"))
nh = importlib.util.module_from_spec(spec); spec.loader.exec_module(nh)
with tempfile.TemporaryDirectory() as t:
    os.makedirs(os.path.join(t, "docs"))
    open(os.path.join(t, "docs", "ARBEIT-BETRIEB.md"), "w").write("x" * 40000)
    os.environ.pop("CLAUDE_PROJECT_DIR", None)
    o = io.StringIO()
    with contextlib.redirect_stdout(o): nh.start({"cwd": t})
    if "Besitzer Disponent" not in o.getvalue(): fehler.append("Start-Haken: %r" % o.getvalue()[:160])
if hasattr(nh, "BESITZER_VORRAT"): fehler.append("Start-Haken hat eigene Tabelle")

# 1646: Archive (Verlauf) nie unter 77/98
alt = [x["schluessel"] for x in W.sammeln("HEAD", taeglich=False) if x["code"] in ("77", "98")]
if any(v in k for k in alt for v in W.VERLAUF): fehler.append("Archiv gemeldet: %s" % alt)
print("startwarnung_test:", "grün" if not fehler else "ROT: " + "; ".join(fehler))
sys.exit(1 if fehler else 0)

# 1313 (Sokrates 15.11., 20:05): Prüfpunkte des Überblicks. Aufruf: python3 tools/ueberblick_test.py
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import ueberblick as u

fehl = 0
def soll(name, ist, erwartet):
    global fehl; ok = ist == erwartet; fehl += not ok; print(("ok  " if ok else "FEHL"), name, ist)

zs, kommt, test, pruef, gebaut = u.rechnen()
erste = [d for _, d, _ in kommt[:u.ANZAHL]]
soll("kein „gebaut“ in den 20", [d["nr"] for d in erste if d["wort"] == "gebaut"], [])
soll("nichts zum Testen in den 20", [d["nr"] for d in erste if u.wartet_auf_test(d)], [])
gruende = [g for _, _, g in kommt]
soll("Wartendes erst nach allem Startbaren", all(g is None for g in gruende[:gruende.index(next((g for g in gruende if g), None))]) if any(gruende) else True, True)

# Probe: die letzte startbare Zeile vorziehen („jetzt“), dann steht sie vorn
ziel = next((d for _, d, g in reversed(kommt) if g is None), None)
alt = u.s.zeilen_liste
liste = alt()
for d in liste:
    if ziel and d["nr"] == ziel["nr"]: d["titel"] += " · „jetzt“ " + __import__("datetime").datetime.now().strftime("%d.%m., %H:%M"); d["kl"] = "M"  # „jetzt“ ist immer Muss (CLAUDE.md)
u.s.zeilen_liste = lambda: liste
_, kommt2, *_ = u.rechnen()
u.s.zeilen_liste = alt
soll("vorgezogen (%s) steht auf Rang 1" % (ziel or {}).get("nr"), kommt2[0][1]["nr"] if ziel else None, ziel["nr"] if ziel else None)
# 1440: Blocknummern fest und eindeutig, Übriges nicht doppelt
nums = [r["num"] for _, r in u.BLOECKE] + [u.UEBRIG_NUM]
soll("Blocknummern eindeutig", len(nums) == len(set(nums)), True)
soll("Blocknummer im Überblick", "**%d** %s" % (u.nummer(0), u.name(0)) in u.md(), True)

# 1495: Kalendertage bis 24 Uhr; gestern + heute = seit 0:00 gestern (neu genau, Gegenrechnung Sokrates)
import datetime, zoneinfo, startbar as s
n0 = datetime.datetime.now(zoneinfo.ZoneInfo("Europe/Berlin")).replace(hour=0, minute=0, second=0, microsecond=0)
cm = lambda t: s._git("rev-list", "-1", "--before=" + t.isoformat(), "HEAD").stdout.strip() or None
g, h, x = u._stand(cm(n0 - datetime.timedelta(days=1))), u._stand(cm(n0)), u._stand(None)
if g and h:
    soll("neu: gestern + heute = seit gestern", u._bilanz(g, h)[1] + u._bilanz(h, x)[1], u._bilanz(g, x)[1])
mo = u.morgen()
soll("Zeile heute, gestern, Woche, Monat", mo is not None and all(k in mo[1] for k in ("heute", "gestern", "Woche", "Monat")), True)
# 1592: „in Arbeit“ aus der Besetzung (Vorgang je Sitzung), Betrieb und Kopfzeilen zählen nicht
probe = "| Rolle | Sitzung | Vorgang | Zweig | seit |\n|---|---|---|---|---|\n| Tom | [x](u) | 297.11 | – | 17.11. |\n| Ford | [f](u) | Betrieb | – | 17.11. |\n| Jerry | [j](u) | 1561 | claude/jerry-1 | 17.11. |"
soll("Besetzung gelesen", sorted(u.besetzt(probe)), ["1561", "297.11"])
soll("in Arbeit zählt Besetzung", u.in_arbeit({"wort": "startbar", "nr": "1561"}, {"1561"}), True)
soll("gebaut zählt nicht als in Arbeit", u.in_arbeit({"wort": "gebaut", "nr": "1561"}, {"1561"}), False)
soll("Stand in den 20 aus Besetzung", u.kurzstand({"wort": "startbar", "nr": "1561", "stand": ""}, None, {"1561"}), "in Arbeit")
# 2039 Teil 3 (Chef 25.11., 19:53 „Aufträge zählen, nicht nur Vorgänge“): nur aus Übergabezeilen in docs/vorgang/*.md und archiv/*.md
# (Zeilen wandern ins Archiv, Dateien werden nie gelöscht: git log --diff-filter=D leer, 29.11.); jede Kennung NR-Ün einmal
au = u.auftraege()
soll("Bestand gelesen (Dateien, Zeilen, Kennungen > 0)", au["dateien"] > 0 and au["zeilen"] > 0 and len(au["je"]) > 0, True)
print("     Bestand: %d Dateien, %d Übergabezeilen, %d Kennungen, davon fertig %d, Prüfer-Ja %d" % (
    au["dateien"], au["zeilen"], len(au["je"]), sum(a == "fertig" for a, _ in au["je"].values()), sum(a == "ja" for a, _ in au["je"].values())))
bis = datetime.datetime(2026, 11, 25, 19, 57)   # Prüffälle Alter Ego 19:47, Stand des Auftrags 19:57
def fall(nr, bis=bis):
    je = [a for k, (a, t) in au["je"].items() if k.rsplit("-Ü", 1)[0] == nr and t <= bis]
    return je.count("fertig"), je.count("ja")
soll("2028 bis 25.11., 19:57: fertig 2, Prüfer-Ja 0 (Ü2, Ü4; beide nein)", fall("2028"), (2, 0))
soll("1589.4 bis 25.11., 19:57: 0, 0 (Rückmeldungen gingen als Frage)", fall("1589.4"), (0, 0))
soll("Stummelzeile „von Figur“ im Archiv zählt nicht doppelt", sorted(k for k, (a, t) in au["je"].items() if k.startswith("2028-") and a == "fertig" and t <= bis), ["2028-Ü2", "2028-Ü4"])
z = u.art_der_zeile
soll("Zeile „prüfen: „fertig““ an Prüfer = fertig", z("Prüfer", "prüfen: „fertig“ (Rückmeldung 25.11., 15:11 von Figur): „fertig.“ (1739)"), "fertig")
soll("„fertig“ an Disponent (ohne Commit) zählt nicht", z("Disponent", "„fertig“ ohne Commit (Rückmeldung …): nicht annehmen"), None)
soll("Laufanforderung freigegeben = Prüfer-Ja", z("Disponent", "Laufanforderung freigegeben (ja, Lauf frei des Prüfers, …)"), "ja")
soll("ja, Lauf frei = Prüfer-Ja", z("Disponent", "ja, Lauf frei (Rückmeldung …) ohne offene Laufanforderung"), "ja")
import rueckmeldung as rm
for sp in ("ja: passt", "Ja, passt", "ja passt"):
    an, was = rm.weitergabe(rm.worte(sp), None, "29.11., 13:00", "Prüfer", sp, "# 2039 · x\n")
    soll("Schreibung „%s“ ergibt eine Zeile Prüfer-Ja" % sp, z(an, was), "ja")
# Spaltenzahlen gleich einer Handzählung (Stichtag gestern bis heute 0:00 aus den Zeilen selbst)
mo = u.morgen()
soll("Zeilen „Aufträge fertig“ und „Aufträge mit Prüfer-Ja“ im Überblick", mo is not None and "| Aufträge fertig |" in mo[1] and "| Aufträge mit Prüfer-Ja |" in mo[1], True)
import glob, re
heute = "%d.%d." % (n0.day, n0.month)
hand = len({z.split("|")[1].strip() for f in glob.glob(os.path.join(s.DOCS, "vorgang", "*.md")) + glob.glob(os.path.join(s.DOCS, "vorgang", "archiv", "*.md"))
            for z in open(f, encoding="utf-8") if re.match(r"\| \S+-Ü\d+ \| Prüfer \| prüfen: „fertig“", z)
            and re.search(r"\| 0?%s, \d\d:\d\d \|[^|]*\|\s*$" % re.escape(heute).replace(r"\.", r"\.0?", 1), z)})
zeile = next((l for l in (mo or ["", ""])[1].splitlines() if l.startswith("| Aufträge fertig |")), "")
soll("Aufträge fertig heute = Handzählung (%d)" % hand, zeile.split("|")[2].strip() if zeile else None, str(hand))
sys.exit(1 if fehl else 0)

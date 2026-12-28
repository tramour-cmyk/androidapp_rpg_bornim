#!/usr/bin/env python3
"""1739 (Archiv „Qualität eigener Kostenteil“ 20.11., 09:45): Teile Spiel, Qualität, Verwaltung; Nacharbeit gegen Prüfen."""
import contextlib, datetime, io, os, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kostenbericht as kb

B = kb.BERLIN
fehler = 0


def pruefe(name, ist, soll):
    global fehler
    if ist != soll:
        fehler += 1
        print(f"FEHLER {name}: {ist!r} statt {soll!r}")


pruefe("Betreff Kerben", kb.nach_betreff("Kerben-Regeln: Inventur"), "E Kampf")
pruefe("Betreff Test", kb.nach_betreff("Tests sichten: Entwurf"), "Q QS")
pruefe("Betreff unbekannt", kb.nach_betreff("Merge origin/main"), "? unbekannt")
pruefe("teile", kb.teil_von({"E": 3, "G": 1, "Q": 2, "B": 4, "M": 1, "?": 9}), {"Spiel": 4, "Qualität": 2, "Verwaltung": 5})
vg = {"10": ("E Welt", None, "Von Chef (18.11., 14:34, Fund, Build 298): Streitkolben fehlt", True),
      "11": ("E Welt", None, "Von Sokrates: Wegweiser", False)}
zp = datetime.datetime(2026, 11, 21, 12, 0, tzinfo=B)
pruefe("Fund des Chefs", kb.ist_nacharbeit("10", "Tom: 10 Streitkolben", zp, vg, {}), True)
pruefe("erste Arbeit", kb.ist_nacharbeit("11", "Tom: 11 Wegweiser", zp, vg, {}), False)
pruefe("nach nein", kb.ist_nacharbeit("11", "Tom: 11 Wegweiser", zp, vg, {"11": zp - datetime.timedelta(hours=1)}), True)
pruefe("vor nein", kb.ist_nacharbeit("11", "Tom: 11 Wegweiser", zp, vg, {"11": zp + datetime.timedelta(hours=1)}), False)
pruefe("Revert", kb.ist_nacharbeit(None, "Revert \"Tom: 11\"", zp, vg, {}), True)
pruefe("Testpunkt", kb.ist_nacharbeit(None, "t82.3 Rückläufer Blende", zp, vg, {}), True)
pruefe("Build 300 ist kein Testpunkt", kb.ist_nacharbeit(None, "Spike: Build 300 Prüfliste", zp, vg, {}), False)

with tempfile.TemporaryDirectory() as d:
    os.makedirs(os.path.join(d, "docs", "vorgang"))
    open(os.path.join(d, "docs", "vorgang", "11.md"), "w", encoding="utf-8").write(
        "# 11\n\n## Rückmeldungen\n\n- **21.11., 10:00**, Tom:\n> fertig, 1234567\n"
        "- **21.11., 11:00**, Diogenes:\n> **Diogenes** [21.11., 11:00] nein, Wegweiser fehlt\n"
        "- **21.11., 11:30**, Diogenes:\n> nein, weiter\n- **30.12., 09:00**, Tom:\n> nein, aus dem Vorjahr\n")
    alt, kb.REPO = kb.REPO, d
    try:
        n = kb.erstes_nein(datetime.datetime(2026, 11, 21, 22, 0, tzinfo=B))
    finally:
        kb.REPO = alt
    pruefe("erstes nein", n.get("11"), datetime.datetime(2025, 12, 30, 9, 0, tzinfo=B))
    open(os.path.join(d, "docs", "vorgang", "11.md"), "w", encoding="utf-8").write(
        "# 11\n\n## Rückmeldungen\n\n- **21.11., 11:00**, Diogenes:\n> **Diogenes** [21.11., 11:00] nein, Wegweiser fehlt\n")
    kb.REPO = d
    try:
        n = kb.erstes_nein(datetime.datetime(2026, 11, 21, 22, 0, tzinfo=B))
    finally:
        kb.REPO = alt
    pruefe("nein hinter Stempel", n.get("11"), datetime.datetime(2026, 11, 21, 11, 0, tzinfo=B))

# Chef 09.12., 18:34: dritte Spalte „Bereich“ in KOSTEN-GEBUCHT.tsv; ungültige oder fehlende Bereiche zählen nicht
with tempfile.TemporaryDirectory() as d:
    os.makedirs(os.path.join(d, "docs"))
    open(os.path.join(d, "docs", "KOSTEN-GEBUCHT.tsv"), "w", encoding="utf-8").write(
        "session_a\t1.00\tE Kampf\nsession_b\t2.00\nsession_c\t3.00\tQuatsch\nsession_d\t4,00\tQ QS\n"
        "session_e\t30.00\tG Story\t2026-12-20=5.00 2026-12-21=15.00\n"
        "session_f\t7.00\tB Steuerung\t2026-12-21=7.00\nsession_g\t5.00\tB Werkzeuge\t2026-12-21=5.00\n")
    alt_d, kb.DOCS = kb.DOCS, os.path.join(d, "docs")
    try:
        pruefe("Bereich je Sitzung", kb.gebucht_bereiche(), {"session_a": "E Kampf", "session_d": "Q QS", "session_e": "G Story", "session_f": "B Steuerung",
                                                          "session_g": "B Werkzeuge"})
        pruefe("Beträge unverändert", kb.gebucht(), {"session_a": 1.0, "session_b": 2.0, "session_c": 3.0, "session_d": 4.0, "session_e": 30.0, "session_f": 7.0, "session_g": 5.0})
        pruefe("Tage im Verhältnis", kb.gebucht_tage(), {"session_e": {datetime.date(2026, 12, 20): 0.25, datetime.date(2026, 12, 21): 0.75},
                                                         "session_f": {datetime.date(2026, 12, 21): 1.0}, "session_g": {datetime.date(2026, 12, 21): 1.0}})
        # ganzer Bericht ohne Commits und Vorgänge: Sitzung mit Tagen steht in zwei Wochen, die mit Bereich ohne Tag nur im Bereich
        alt_f = kb.commits, kb.vorgaenge, kb.ford_sitzungen, kb.erstes_nein, sys.argv
        kb.commits, kb.vorgaenge, kb.ford_sitzungen, kb.erstes_nein = lambda: [], lambda: {}, lambda: {}, lambda heute: {}
        sys.argv = ["kostenbericht.py", "--ohne-holen"]
        puffer = io.StringIO()
        try:
            with contextlib.redirect_stdout(puffer):
                kb.main()
        finally:
            kb.commits, kb.vorgaenge, kb.ford_sitzungen, kb.erstes_nein, sys.argv = alt_f
        bericht = puffer.getvalue()
        wochen = [[x.strip() for x in z.split("|")[1:-1]] for z in bericht.split("## Je Woche")[1].split("## Qualität")[0].splitlines() if z.startswith("| ")]
        spalte = {n: i for i, n in enumerate(wochen[0])}
        pruefe("Wochen aus den Tagen", [[w[0], w[spalte["zusammen"]]] for w in wochen[1:]], [["21.12.–27.12.", "**34,50 $**"], ["14.12.–20.12.", "**7,50 $**"]])
        # Chef 28.12.: Leitung (bisher „B Steuerung“) ist ein eigener Posten neben Betrieb, in beiden Tabellen; die Verwaltung bleibt gleich
        pruefe("Leitung neben Betrieb je Woche", [wochen[1][spalte.get(n, 0)] for n in ("L Leitung", "B Betrieb", "Verwaltung (L, B, M)")],
               ["7,00 $", "5,00 $", "12,00 $ (35 %)"])
        posten = {z.split("|")[1].strip(): z.split("|")[2].strip() for z in bericht.split("## Je Bereich")[1].split("## Je Woche")[0].splitlines() if z.startswith("| **")}
        pruefe("Leitung neben Betrieb je Bereich", [posten.get("**L Leitung**"), posten.get("**B Betrieb**")], ["**7,00 $**", "**5,00 $**"])
        pruefe("Bauserver fehlt, steht im Bericht", "**Kosten des Bauservers sind nicht enthalten**" in bericht, True)
    finally:
        kb.DOCS = alt_d

print("kostenbericht_test: " + ("grün" if not fehler else f"{fehler} Fehler"))
sys.exit(1 if fehler else 0)

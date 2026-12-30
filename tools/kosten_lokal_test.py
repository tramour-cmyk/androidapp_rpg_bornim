#!/usr/bin/env python3
"""kosten_lokal.py an erfundenen Protokollen: rechnet, ersetzt statt zu addieren, lässt fremde Zeilen in Ruhe, meldet fehlende Bereiche.
Aufruf: python3 tools/kosten_lokal_test.py"""
import datetime
import json
import os
import sqlite3
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kosten_lokal as kl  # noqa: E402

PREISE = {"m": {"eingabe": 1, "ausgabe": 10, "cache_lesen": 0, "cache_5min": 0, "cache_1std": 0}}
fehler = 0


def pruefe(name, ist, soll):
    global fehler
    if ist != soll:
        fehler += 1
        print(f"ROT {name}: {ist!r} statt {soll!r}")


def antwort(nr, zeit, ausgabe, modell="m"):
    return {"type": "assistant", "timestamp": zeit, "message": {"id": nr, "model": modell, "usage": {"output_tokens": ausgabe}}}


def schreibe(datei, *zeilen):
    os.makedirs(os.path.dirname(datei), exist_ok=True)
    with open(datei, "w", encoding="utf-8") as f:
        f.write("".join(json.dumps(z) + "\n" for z in zeilen) + '{"halb')


with tempfile.TemporaryDirectory() as d:
    a = [{"type": "bridge-session", "bridgeSessionId": "cse_AAA111"}, {"type": "custom-title", "customTitle": "Alt"},
         antwort("1", "2026-12-20T10:00:00.000Z", 50_000), antwort("1", "2026-12-20T10:00:01.000Z", 100_000),  # dieselbe Antwort wächst
         {"type": "cost-state", "totalCostUSD": 3.0},                                   # Programm zählt mehr als die Antworten
         antwort("2", "2026-12-20T23:30:00.000Z", 100_000)]                              # in Berlin schon der 21.
    schreibe(d + "/p/a.jsonl", *a)
    schreibe(d + "/p/a/subagents/x.jsonl", antwort("3", "2026-12-20T23:40:00.000Z", 200_000))
    schreibe(d + "/p/b.jsonl", antwort("1", "2026-12-20T10:00:00.000Z", 100_000), antwort("9", "2026-12-22T10:00:00.000Z", 100_000),
             antwort("8", "2026-12-22T10:00:00.000Z", 5, "neu"))                         # Kopie der Antwort 1, ein Modell ohne Preis
    liste, ohne_preis = kl.sitzungen(d + "/p/*.jsonl", PREISE)
    pruefe("Beträge: Stand plus alles danach, jede Antwort einmal", [(s[0], s[1], s[2]) for s in liste],
           [("session_AAA111", "Alt", 6.0), ("session_lokal_b", "", 1.0)])
    pruefe("Tage in Berliner Zeit, zusammen der Betrag", kl.tage_feld(liste[0][3]), "2026-12-20=1.50 2026-12-21=4.50")
    pruefe("Modell ohne Preis gemeldet", dict(ohne_preis), {"neu": 1})

    fremd = ["session_x\t1.50", "session_y\t2,00\tQ QS"]
    eins, meldungen = kl.buchen(fremd, liste, {"A111": "E Kampf"})
    pruefe("neu gebucht, fremde Zeilen gleich", eins, fremd + ["session_AAA111\t6.00\tE Kampf\t2026-12-20=1.50 2026-12-21=4.50"])
    pruefe("fehlender Bereich gemeldet", [m for m in meldungen if m.startswith("OHNE BEREICH")], ["OHNE BEREICH, nicht gebucht: …okal_b „“ 1.00 $"])
    pruefe("zweimal buchen ändert nichts", kl.buchen(eins, liste, {})[0], eins)

    schreibe(d + "/p/a.jsonl", *a, antwort("4", "2026-12-21T12:00:00.000Z", 100_000))
    zwei, _ = kl.buchen(eins, kl.sitzungen(d + "/p/*.jsonl", PREISE)[0], {})
    pruefe("gewachsen: ersetzt, nicht addiert, Bereich bleibt", [z.split("\t")[:3] for z in zwei[2:]], [["session_AAA111", "7.00", "E Kampf"]])
    drei, meldungen = kl.buchen(zwei, liste, {})
    pruefe("gekürztes Protokoll: größerer Betrag bleibt", (drei, sum("kleiner als gebucht" in m for m in meldungen)), (zwei, 1))

    doppelt = ["session_x\t5.00\tE Kampf\t2026-12-20=5.00", "session_x\t3.00\tE Kampf\t2026-12-20=3.00"]
    pruefe("doppelte Kennung: die erste Zeile gilt, wie in lauf.py", kl.buchen(doppelt, [("session_x", "x", 9.0, {datetime.date(2026, 12, 20): 9.0})], {})[0],
           ["session_x\t9.00\tE Kampf\t2026-12-20=9.00", doppelt[1]])

    neu = [("session_t", "E Figuren: B1 · Bogen", 2.0, {datetime.date(2026, 12, 20): 2.0})]
    pruefe("neue Sitzung: Bereich aus dem Titel", kl.buchen([], neu, {})[0], ["session_t\t2.00\tE Figuren\t2026-12-20=2.00"])
    pruefe("gebuchter Bereich gilt vor dem Titel", kl.buchen(["session_t\t1.00\tE Kampf\t2026-12-20=1.00"], neu, {})[0][0].split("\t")[2], "E Kampf")
    pruefe("Titel ohne Bereich wird nicht gebucht", kl.buchen([], [("session_u", "B1 · Bogen", 2.0, {})], {})[0], [])
    tag = datetime.date
    pruefe("letzte Buchung", kl.letzte_buchung(eins, tag(2026, 12, 24)), "Letzte Buchung reicht bis 21.12., vor 3 Tagen")
    pruefe("letzte Buchung zu alt", kl.letzte_buchung(eins, tag(2026, 12, 30)), "WARNUNG, zu lange her: Letzte Buchung reicht bis 21.12., vor 9 Tagen")
    pruefe("noch keine Buchung", kl.letzte_buchung(fremd, tag(2026, 12, 30)), "Letzte Buchung am Rechner: noch keine")

    g = d + "/gemini"
    ruf = {"created_at": "2026-12-20T10:00:00Z", "model": "g", "input_tokens": 1, "cache_read_tokens": 2, "output_tokens": 3}
    schreibe(g + "/brain/k1/.system_generated/logs/transcript.jsonl", ruf, ruf, {"type": "USER"})
    schreibe(g + "/brain/k2/.system_generated/logs/transcript.jsonl", ruf)
    schreibe(g + "/brain/fremd/.system_generated/logs/transcript.jsonl", ruf)
    schreibe(g + "/brain/unbekannt/.system_generated/logs/transcript.jsonl", ruf)
    db = sqlite3.connect(g + "/conversation_summaries.db")
    db.execute("create table conversation_summaries (conversation_id text, title text, workspace_uris text)")
    db.executemany("insert into conversation_summaries values (?, ?, ?)", [("k1", "E Figuren: Robe\tv8", '["file:///c:/Bornim"]'), ("k2", "Robe", '["file:///C:/Bornim/x"]'),
                                                                                 ("fremd", "Privat", '["file:///c:/Bornimer"]')])
    db.commit()
    db.close()
    datei = d + "/g.tsv"
    kl.gemini_schreiben(datei, {("alt", "g"): ["alt", "g", "2026-12-01", "", "weg", 7, 7, 7]})
    kl.gemini_schreiben(datei, kl.gemini_lesen(g))
    pruefe("Gemini: Tokens je Unterhaltung, Bereich aus dem Titel, alte Zeile bleibt", open(datei, encoding="utf-8").read().splitlines()[1:],
           ["alt\tg\t2026-12-01\t\tweg\t7\t7\t7", "k1\tg\t2026-12-20\tE Figuren\tE Figuren: Robe v8\t2\t4\t6", "k2\tg\t2026-12-20\t\tRobe\t1\t2\t3"])

print("kosten_lokal_test: " + ("grün" if not fehler else f"{fehler} Fehler"))
sys.exit(1 if fehler else 0)

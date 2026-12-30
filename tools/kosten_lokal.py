#!/usr/bin/env python3
"""Kosten der Sitzungen am Rechner buchen (Chef 28.12.: „meine Kostenerfassungszählung hast du nicht vergessen.“).

Aufruf, montags durch Bello:
  python tools/kosten_lokal.py                                    Probe: zeigt, was gebucht würde, schreibt nichts
  python tools/kosten_lokal.py --schreiben                        bucht in docs/KOSTEN-GEBUCHT.tsv und schreibt die Gemini-Datei
  … --bereich WY8="B Steuerung" --bereich 8Ai4f="E Kampf"         Bereich neuer Sitzungen: Ende der Kennung, Bereich aus bereiche.py
Danach python tools/kostenbericht.py --schreiben, beide Dateien committen.

Eine Zeile je Sitzung: Kennung, Betrag, Bereich, Tage (Berliner Zeit). Wächst eine gebuchte Sitzung, wird ihr Betrag ersetzt, nicht
addiert; ein kleinerer Betrag ersetzt nie einen größeren, denn Claude Code löscht alte Protokolle. Alle anderen Zeilen bleiben Zeichen
für Zeichen. Neue Sitzung: Bereich = Anfang des Titels, z. B. „E Figuren: B1 · Bogen“. Ohne Bereich wird nicht gebucht, sondern gemeldet.
Betrag = letzter Kostenstand, den Claude Code ins Protokoll schreibt (cost-state), dazu alles danach aus den Tokenzählern mal
Listenpreis (kosten_preise.json). Ein Rechenwert, keine Rechnung.
Gelesen werden nur die Projektordner des Spiels (C--Bornim*), nie andere; bei Gemini nur Unterhaltungen aus C:/Bornim. Titel stehen nur auf dem Bildschirm, nicht im Repo.
Gemini: nur Tokens, je Unterhaltung und Modell eine Zeile, in eigener Datei außerhalb des Repos. Bereich = Anfang des Titels, z. B.
„E Figuren: Robe v8“.
"""
import argparse
import collections
import datetime
import glob
import json
import os
import re
import sqlite3
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import bereiche  # noqa: E402
from kostenbericht import BERLIN, DOCS  # noqa: E402

PROTOKOLLE = os.path.expanduser("~/.claude/projects/C--Bornim*/*.jsonl")
GEMINI = os.path.expanduser("~/.gemini/antigravity")
GEMINI_DATEI = "C:/Bornim/ergebnisse/kosten_nacherhebung/gemini-token.tsv"
GEMINI_KOPF = ["Kennung", "Modell", "Datum", "Bereich", "Titel", "Eingabe", "Cache", "Ausgabe"]
FRIST_TAGE = 8  # so lange darf die letzte Buchung zurückliegen


def zeilen_json(datei):
    with open(datei, encoding="utf-8", errors="replace") as f:
        for z in f:
            try:
                yield json.loads(z)
            except ValueError:  # letzte Zeile einer laufenden Sitzung kann halb geschrieben sein
                pass


def berliner_tag(zeit):
    return datetime.datetime.fromisoformat(zeit.replace("Z", "+00:00")).astimezone(BERLIN).date()


def preis(modell, u, preise):
    """Kosten eines Aufrufs in $; None, wenn das Modell keinen Preis hat."""
    neu = u.get("cache_creation") or {"ephemeral_5m_input_tokens": u.get("cache_creation_input_tokens", 0)}
    t = {"eingabe": u.get("input_tokens", 0), "ausgabe": u.get("output_tokens", 0), "cache_lesen": u.get("cache_read_input_tokens", 0),
         "cache_5min": neu.get("ephemeral_5m_input_tokens", 0), "cache_1std": neu.get("ephemeral_1h_input_tokens", 0)}
    if not any(t.values()):
        return 0.0
    if modell not in preise:
        return None
    p = preise[modell]
    if "gross" in p and sum(t.values()) - t["ausgabe"] > p["ab_token"]:
        p = p["gross"]
    return sum(t[k] * p[k] for k in t) / 1e6


def sitzung_lesen(datei):
    """Titel, Kennung, Kostenstand und alle Antworten (Nachricht → Modell, Zähler, Zeit) einer Sitzung samt Unteragenten."""
    s = {"kennung": None, "titel": "", "stand": 0.0, "stand_zeit": "", "antworten": {}}
    letzte = ""
    for f in [datei] + glob.glob(glob.escape(datei[:-6]) + "/**/*.jsonl", recursive=True):
        for d in zeilen_json(f):
            zeit, art = d.get("timestamp") or "", d.get("type")
            if f == datei:
                letzte = max(letzte, zeit)
                if art == "cost-state":
                    s["stand"], s["stand_zeit"] = d["totalCostUSD"], letzte
                elif art == "custom-title":
                    s["titel"] = d.get("customTitle") or ""
                elif art == "bridge-session":
                    s["kennung"] = re.sub(r"^cse_", "session_", d["bridgeSessionId"])
            if art != "assistant" or not d["message"].get("usage"):
                continue
            m, alt = d["message"], s["antworten"].get(d["message"]["id"])
            # dieselbe Antwort steht mehrmals da, der höchste Zähler gilt, die erste Zeit bleibt
            if not alt or m["usage"].get("output_tokens", 0) >= alt[1].get("output_tokens", 0):
                s["antworten"][m["id"]] = (m["model"], m["usage"], alt[2] if alt else zeit)
    s["kennung"] = s["kennung"] or "session_lokal_" + re.sub(r"\W", "", os.path.basename(datei)[:-6][:8])
    s["beginn"] = min((a[2] for a in s["antworten"].values()), default="")
    return s


def sitzungen(muster, preise):
    """[(Kennung, Titel, Betrag, {Tag: Betrag})] und die Modelle ohne Preis; jede Antwort zählt einmal, in der älteren Sitzung."""
    aus, gesehen, ohne_preis = [], set(), collections.Counter()
    for s in sorted(map(sitzung_lesen, glob.glob(muster)), key=lambda s: s["beginn"]):
        ganz, danach, tage = 0.0, 0.0, collections.Counter()
        for nr, (modell, u, zeit) in s["antworten"].items():
            if nr in gesehen:
                continue
            gesehen.add(nr)
            k = preis(modell, u, preise)
            if k is None:
                ohne_preis[modell] += 1
                continue
            ganz += k
            tage[berliner_tag(zeit)] += k
            if zeit > s["stand_zeit"]:
                danach += k
        betrag = s["stand"] + danach
        if betrag >= 0.005 and ganz:
            aus.append((s["kennung"], s["titel"], round(betrag, 2), {t: k * betrag / ganz for t, k in tage.items()}))
    return aus, ohne_preis


def tage_feld(tage):
    return " ".join(f"{t}={k:.2f}" for t, k in sorted(tage.items()) if k >= 0.005)


def titel_bereich(titel):
    """Bereich am Anfang des Titels, „E Figuren: B1 · Bogen“ → „E Figuren“, sonst leer (Chef 30.12.)"""
    anfang = " ".join(re.split(r"[\s:]+", (titel or "").strip())[:2])
    return anfang if bereiche.gueltig(anfang) else ""


def buchen(zeilen, liste, neue_bereiche):
    """Buchungszeilen nach dem Buchen und die Meldungen dazu. neue_bereiche: Ende der Kennung → Bereich."""
    aus, wo = list(zeilen), {}
    for i, z in enumerate(zeilen):
        wo.setdefault(z.split("\t")[0], i)  # steht eine Kennung doppelt da, gilt die erste Zeile, wie in lauf.py kosten_addieren
    meldungen = []
    for kennung, titel, betrag, tage in liste:
        name = f"…{kennung[-6:]} „{titel}“"
        alt = aus[wo[kennung]].split("\t") if kennung in wo else []
        wahl = [b for ende, b in neue_bereiche.items() if kennung.endswith(ende)]
        bereich = wahl[0] if wahl else (alt[2] if len(alt) > 2 else titel_bereich(titel))
        if not bereiche.gueltig(bereich):
            meldungen.append(f"OHNE BEREICH, nicht gebucht: {name} {betrag:.2f} $")
            continue
        vorher = float(alt[1].replace(",", ".")) if alt else 0.0
        if betrag < vorher:
            meldungen.append(f"kleiner als gebucht, bleibt bei {vorher:.2f} $: {name} jetzt {betrag:.2f} $ (Protokoll gekürzt?)")
            continue
        neu = "\t".join([kennung, f"{betrag:.2f}", bereich, tage_feld(tage)])
        if not alt:
            wo[kennung] = len(aus)
            aus.append(neu)
            meldungen.append(f"neu: {name} {betrag:.2f} $, {bereich}")
        elif neu != aus[wo[kennung]]:
            aus[wo[kennung]] = neu
            meldungen.append(f"ersetzt: {name} {vorher:.2f} $ → {betrag:.2f} $, {bereich}")
    return aus, meldungen


def letzte_buchung(zeilen, heute):
    tage = [t for z in zeilen for t in re.findall(r"(\d{4}-\d\d-\d\d)=", "\t".join(z.split("\t")[3:4]))]
    if not tage:
        return "Letzte Buchung am Rechner: noch keine"
    tag = datetime.date.fromisoformat(max(tage))
    n = (heute - tag).days
    return ("WARNUNG, zu lange her: " if n > FRIST_TAGE else "") + f"Letzte Buchung reicht bis {tag:%d.%m.}, vor {n} Tagen"


def gemini_lesen(ordner):
    """{(Kennung, Modell): Zeile als Liste nach GEMINI_KOPF}"""
    db = sqlite3.connect(f"file:{ordner}/conversation_summaries.db?mode=ro", uri=True)
    titel = {k: t for k, t, orte in db.execute("select conversation_id, title, workspace_uris from conversation_summaries")
             if re.search(r"/Bornim(?![^/\"\\,\]])", orte or "", re.I)}
    db.close()
    aus = {}
    for f in glob.glob(ordner + "/brain/*/.system_generated/logs/transcript.jsonl"):
        kennung = re.split(r"[\\/]", f)[-4]
        if kennung not in titel:  # nicht aus einem Ordner C:/Bornim oder unbekannt: nie lesen
            continue
        name = re.sub(r"\s+", " ", titel[kennung] or "").strip()
        for d in zeilen_json(f):
            if "output_tokens" not in d:
                continue
            z = aus.setdefault((kennung, d.get("model") or "?"), [kennung, d.get("model") or "?", str(berliner_tag(d["created_at"])),
                                                                   titel_bereich(name), name, 0, 0, 0])
            for i, feld in enumerate(("input_tokens", "cache_read_tokens", "output_tokens"), 5):
                z[i] += int(d.get(feld) or 0)
    return aus


def gemini_schreiben(datei, neu):
    """Zeilen, deren Protokoll es nicht mehr gibt, bleiben stehen."""
    alle = {}
    if os.path.exists(datei):
        alle = {tuple(z.split("\t")[:2]): z.split("\t") for z in open(datei, encoding="utf-8").read().splitlines()[1:]}
    alle.update(neu)
    with open(datei, "w", encoding="utf-8", newline="\n") as f:
        for z in [GEMINI_KOPF] + sorted(alle.values(), key=lambda z: (z[2], z[0], z[1])):
            f.write("\t".join(map(str, z)) + "\n")


def main():
    a = argparse.ArgumentParser(description="Kosten der Sitzungen am Rechner buchen")
    a.add_argument("--schreiben", action="store_true")
    a.add_argument("--bereich", action="append", default=[], metavar='ENDE="E Kampf"')
    a = a.parse_args()
    sys.stdout.reconfigure(encoding="utf-8")
    neue_bereiche = dict(b.split("=", 1) for b in a.bereich)
    for b in neue_bereiche.values():
        if not bereiche.gueltig(b):
            sys.exit(f"kein gültiger Bereich: {b} (Liste: python tools/bereiche.py)")
    datei = os.path.join(DOCS, "KOSTEN-GEBUCHT.tsv")
    alt = open(datei, encoding="utf-8").read().splitlines()
    print(letzte_buchung(alt, datetime.datetime.now(BERLIN).date()))
    preise = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "kosten_preise.json"), encoding="utf-8"))
    liste, ohne_preis = sitzungen(PROTOKOLLE, preise)
    neu, meldungen = buchen(alt, liste, neue_bereiche)
    print("\n".join(meldungen) or "nichts Neues")
    for modell, n in ohne_preis.items():
        print(f"OHNE PREIS, fehlt in den Beträgen: {modell}, {n} Aufrufe (kosten_preise.json ergänzen)")
    print(f"{len(liste)} Sitzungen am Rechner, zusammen {sum(s[2] for s in liste):.2f} $")
    gemini = gemini_lesen(GEMINI) if os.path.isdir(GEMINI) else {}
    print(f"Gemini: {len({k[0] for k in gemini})} Unterhaltungen, {sum(z[7] for z in gemini.values()) / 1e6:.1f} Mio. Token Ausgabe, "
          f"{len({k[0] for k, z in gemini.items() if not z[3]})} ohne Bereich im Titel")
    if not a.schreiben:
        print("Probe, nichts geschrieben (--schreiben bucht)")
        return
    with open(datei, "w", encoding="utf-8", newline="\n") as f:
        f.write("".join(z + "\n" for z in neu))
    if gemini:
        gemini_schreiben(GEMINI_DATEI, gemini)
    print("geschrieben: docs/KOSTEN-GEBUCHT.tsv" + (f", {GEMINI_DATEI}" if gemini else ""))


if __name__ == "__main__":
    main()

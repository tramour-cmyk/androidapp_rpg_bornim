#!/usr/bin/env python3
"""1387: Takt der Übersicht-Commits an echten Pushzeiten 22.–26.11. nachrechnen (tools/zug_index_takt_daten.txt).

Rot, wenn die neue Regel an einem Tag mehr als 50 Commits ergäbe, der jüngste Stand länger als 80 min ausbliebe oder die Regel
nicht in zug-index.yml steht.
Die Verspätung ist nach oben begrenzt durch ABSTAND − KAPPE + TAKT + Laufzeit (ohne Push, ohne Zeitplan, nur Herzschlag-Kette). Die heutige Regel (4ab0c0655) muss an 22.–25.11. über 60 liegen (zeigt den Fehler)."""
import collections
import os
import sys
from datetime import datetime
from zoneinfo import ZoneInfo

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import zug_index_takt as takt  # noqa: E402

BERLIN = ZoneInfo("Europe/Berlin")
HIER = os.path.dirname(os.path.abspath(__file__))
# Gezählt 29.11.: TZ=Europe/Berlin git log origin/main --since=<Tag> --until=<Tag 23:59:59> --format=%s | grep -c '^Chefsache: Übersicht'
ECHT_ALT = {"22.11.": 110, "23.11.": 69, "24.11.": 69, "25.11.": 66, "26.11.": 67}


def lade():
    zeilen = [z.strip() for z in open(os.path.join(HIER, "zug_index_takt_daten.txt"), encoding="utf-8")]
    return [datetime.fromisoformat(z).replace(tzinfo=BERLIN).timestamp() for z in zeilen if z and not z.startswith("#")]


def je_tag(zeiten):
    c = collections.Counter(datetime.fromtimestamp(t, BERLIN).strftime("%d.%m.") for t in zeiten)
    return {tag: c.get(tag, 0) for tag in ECHT_ALT}


def main():
    fehler = []
    # Einheit warten()
    assert takt.warten(1000, None) == 0
    assert takt.warten(5000, 1000) == 0
    assert takt.warten(1000 + 600, 1000) is None      # 20 min zu früh: ohne Commit enden, Nachlauf holt nach
    assert takt.warten(1000 + 1500, 1000) == 300      # 5 min zu früh: warten
    pushes = lade()
    assert len(pushes) > 1000, len(pushes)
    alt, min_alt = takt.simuliere_alt(pushes)
    neu, verspaetung, min_neu, gewartet = takt.simuliere_neu(pushes)
    a, b = je_tag(alt), je_tag(neu)
    tage = len(ECHT_ALT)
    print(f"{len(pushes)} Pushes, {tage} Tage; Commits je Tag: echt (alte Regel, mit Stempelfilter) / alte Regel nachgerechnet / neue Regel")
    for tag in ECHT_ALT:
        print(f"  {tag}  {ECHT_ALT[tag]:4d} / {a[tag]:4d} / {b[tag]:3d}")
        if tag != "26.11." and not (ECHT_ALT[tag] > 60 and a[tag] > 60):
            fehler.append(f"{tag}: alte Regel nicht über 60 (Test zeigt den Fehler nicht)")
        if b[tag] > 50:
            fehler.append(f"{tag}: neue Regel {b[tag]} Commits (über 50)")
    grenze = (takt.ABSTAND - takt.KAPPE + takt.TAKT + 60) / 60
    print(f"größte Verspätung des jüngsten Stands (neu): {verspaetung / 60:.1f} min nachgerechnet, höchstens {grenze:.0f} min"
          " (ohne Push und ohne Zeitplan, Nachlauf über die Herzschlag-Kette)")
    print(f"Runner-Minuten je Tag (abgerechnet, auf volle Minuten je Job): alt {min_alt / tage:.0f}, neu {min_neu / tage:.0f},"
          f" Mehrkosten {(min_neu - min_alt) / tage:+.0f}; davon Warten neu {gewartet / 60 / tage:.0f} min")
    if verspaetung > 80 * 60 or grenze > 80:
        fehler.append(f"Verspätung {verspaetung / 60:.1f} min (Grenze {grenze:.0f}) über 80 min")
    yml = open(os.path.join(HIER, "..", ".github", "workflows", "zug-index.yml"), encoding="utf-8").read()
    for muss in ("tools/zug_index_takt.py", "cancel-in-progress: false"):
        if muss not in yml:
            fehler.append(f"zug-index.yml ohne {muss!r}")
    kette = open(os.path.join(HIER, "..", ".github", "workflows", "herzschlag-kette.yml"), encoding="utf-8").read()
    if "gh workflow run zug-index.yml" not in kette:
        fehler.append("Herzschlag-Kette stößt zug-index.yml nicht an (Nachlauf fehlt)")
    if "sleep 60" in yml:
        fehler.append("zug-index.yml hat noch die alte 60-s-Wartezeit")
    for f in fehler:
        print("FEHLER:", f)
    print("rot" if fehler else "grün")
    return 1 if fehler else 0


if __name__ == "__main__":
    sys.exit(main())

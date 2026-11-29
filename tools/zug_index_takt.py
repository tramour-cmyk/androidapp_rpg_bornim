#!/usr/bin/env python3
"""1387: Takt der Übersicht-Commits („Chefsache: Übersicht“, mit und ohne „mit Rollen“) in zug-index.yml.

Regel (Drosselung mit Mindestabstand, Throttle mit Nachlauf): ein Lauf mit echter Änderung schreibt sofort, wenn der letzte
Übersicht-Commit mindestens ABSTAND Sekunden alt ist; sonst wartet er im Runner bis dahin, holt main neu und rechnet neu.
GitHub hält je concurrency-Gruppe höchstens einen laufenden und einen wartenden Lauf; ein neuer wartender ersetzt den älteren
(Doku „Control the concurrency of workflows and jobs“, gelesen 29.11.). So entsteht höchstens ein Commit je ABSTAND, und der
Lauf des letzten Pushs schreibt dessen Stand selbst, ohne weiteren Push und ohne Zeitplan.

Aufruf im Workflow: zug_index_takt.py <Unixzeit des letzten Übersicht-Commits oder leer>  → Sekunden Wartezeit (0 = schreiben).
"""
import bisect
import math
import sys
import time

ABSTAND = 1800  # 30 min: höchstens 48 Commits je Tag (Ziel unter 60, Auftrag 1387 höchstens 50)
KAPPE = 600     # länger als 10 min wartet kein Lauf (Runner-Minuten); den Rest holt der nächste Push oder die Kette nach
TAKT = 3360     # Herzschlag-Kette stößt zug-index.yml etwa alle 56 min an (sleep 3300 plus Lauf)


def warten(jetzt, zuletzt, abstand=ABSTAND, kappe=KAPPE):
    """Sekunden bis zum nächsten erlaubten Übersicht-Commit: 0 = jetzt schreiben; None = länger als `kappe`, ohne Commit enden."""
    w = 0 if zuletzt is None else max(0, int(math.ceil(zuletzt + abstand - jetzt)))
    return w if w <= kappe else None


def _abgerechnet(sekunden):
    return int(math.ceil(sekunden / 60)) if sekunden > 0 else 0  # GitHub rechnet je Job auf volle Minuten auf


def simuliere_neu(pushes, takt=TAKT, laufzeit=30, abstand=ABSTAND, kappe=KAPPE):
    """Nachrechnung der neuen Regel an Pushzeiten (Unixzeit, sortiert); jeder Push gilt als echte Änderung (ungünstigster Fall).
    Auslöser: jeder Push und alle `takt` Sekunden die Herzschlag-Kette (kein Zeitplan). Ein Lauf je Auslöser; was während eines
    Laufs ankommt, wird ein wartender Lauf (der neueste ersetzt ältere). Liefert (Commitzeiten, größte Verspätung in s,
    Runner-Minuten, Wartesekunden)."""
    kette = [pushes[0] + k * takt for k in range(int((pushes[-1] - pushes[0]) / takt) + 3)]
    verlauf = pushes
    pushes = ausloeser = sorted(pushes + kette)  # auch der Kettenlauf ändert etwas („Offen je Rolle“, ungünstigster Fall)
    commits, staende, minuten, gewartet = [], [], 0, 0
    stand, zuletzt, frei, j, n = float("-inf"), None, float("-inf"), 0, len(ausloeser)
    while j < n:
        start = max(ausloeser[j], frei)
        while j < n and ausloeser[j] <= start:   # alle Auslöser bis zum Start gehen in diesen einen Lauf
            j += 1
        t = start
        while True:
            pull = t
            t += laufzeit                       # git pull und zug-index.py
            neuester = pushes[max(0, bisect.bisect_right(pushes, pull) - 1)]
            if neuester <= stand or neuester > pull:
                break                           # nichts Neues: Ende ohne Commit
            w = warten(t, zuletzt, abstand, kappe)
            if w is None:
                break                           # zu früh, Rest holt der nächste Auslöser nach
            if w > 0:                           # kurz vor der Zeit: warten, dann neu holen und rechnen
                t += w
                gewartet += w
                continue
            stand, zuletzt = pull, t
            commits.append(t)
            staende.append(pull)
            break
        minuten += _abgerechnet(t - start)
        frei = t
    verspaetung = 0
    for p in verlauf:                           # Verspätung: Push bis zum ersten Commit, dessen pull ihn enthält
        k = bisect.bisect_left(staende, p)
        verspaetung = max(verspaetung, (commits[k] - p) if k < len(commits) else float("inf"))
    return commits, verspaetung, minuten, gewartet


def simuliere_alt(pushes, laufzeit=30, pause=60):
    """Heutige Regel (4ab0c0655): jeder Push startet einen Lauf, der 60 s wartet; ein neuer Push bricht ihn ab (cancel-in-progress).
    Liefert (Commitzeiten, Runner-Minuten)."""
    commits, minuten = [], 0
    for k, p in enumerate(pushes):
        ende = p + pause + laufzeit
        naechster = pushes[k + 1] if k + 1 < len(pushes) else None
        if naechster is not None and naechster < ende:
            minuten += _abgerechnet(naechster - p)
        else:
            minuten += _abgerechnet(ende - p)
            commits.append(ende)
    return commits, minuten


if __name__ == "__main__":
    arg = sys.argv[1].strip() if len(sys.argv) > 1 else ""
    w = warten(time.time(), int(arg) if arg else None)
    print("nein" if w is None else w)

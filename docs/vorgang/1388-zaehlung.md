# 1388 · Zählung rote Läufe „Godot (Umzug 348)“ (`godot.yml`)

Gezählt 29.11., 21:06 (Lena, Werkzeug). Zählweise wie Lauf 255 (`docs/PRUEFBERICHT.md`, „Rote Läufe (464)“): rot = `conclusion` „failure“, gezählt = „success“ + „failure“, abgebrochen („cancelled“) und Startfehler („startup_failure“) getrennt. Tage in Berliner Zeit, nach `created_at`.

## Je Zeitraum

| Zeitraum | rot von gezählt | abgebrochen | Startfehler | rot `main` | rot `claude/build-…` | rot Teamzweig | rot sonst | geholt / `total_count` |
|---|---|---|---|---|---|---|---|---|
| 09.–15.11. (Lauf 255, Vergleich) | 93 von 159 (58 %) | 37 | 2 | 0 | 21 | 72 | – | – |
| 16.–22.11. | **27 von 66 (40,9 %)** | 8 | 0 | 0 | 17 | 10 | 0 | 74 / 74 |
| 23.11., 00:00 – 29.11., 21:06 | **9 von 23 (39,1 %)** | 0 | 0 | 0 | 1 | 0 | 8 | 23 / 23 |

Teamzweig = `claude/tom…`, `claude/spike…`, `claude/jerry…`, `claude/tuffy…` (wie `tagesbericht.py` `rote_laeufe()`). „Sonst“ ab 23.11. sind Zweige mit Rufnamen: `claude/moritz-1589.2` 5, `claude/wiebke-431-volkskoerper` 1, `claude/kampf-2071-arena` 1, `claude/kampf-2046-fenster` 1.

Vollständig: 97 Läufe geholt, Laufnummern 510 bis 606 lückenlos, je Tag geholt = `total_count`; nichts fehlt, nichts geschätzt. Kein Lauf zum Zählzeitpunkt offen.

## Je Tag (rot / gezählt, abgebrochen)

| Tag | rot / gezählt | abgebrochen |
|---|---|---|
| Mo 16.11. | 12 / 30 | 1 |
| Di 17.11. | 8 / 16 | 3 |
| Mi 18.11. | 7 / 13 | 3 |
| Do 19.11. | 0 / 1 | 0 |
| Fr 20.11. | 0 / 0 | 0 |
| Sa 21.11. | 0 / 5 | 1 |
| So 22.11. | 0 / 1 | 0 |
| **Summe 16.–22.11.** | **27 / 66** | **8** |
| Mo 23.11. | 1 / 5 | 0 |
| Di 24.11. | 1 / 6 | 0 |
| Mi 25.11. | 0 / 3 | 0 |
| Do 26.11. | 3 / 3 | 0 |
| Fr 27.11. | 0 / 0 | 0 |
| Sa 28.11. | 2 / 2 | 0 |
| So 29.11. (bis 21:06) | 2 / 4 | 0 |
| **Summe 23.–29.11.** | **9 / 23** | **0** |

## Rote Tests 23.–29.11. (Anmerkungen „918 rot“, `rotbuch.rote_tests`)

| Test | rote Läufe | Lauf (Nummer · Kennung) |
|---|---|---|
| `wolf_mess_438` | 8 von 9 | 586 · 45235537206, 598 · 45772717217, 599 · 45848970589, 600 · 45887352754, 601 · 46180935967, 602 · 46192733694, 603 · 46254817786, 605 · 46271661075 |
| `tausch_1041` | 6 | 598 · 45772717217, 599 · 45848970589, 600 · 45887352754, 601 · 46180935967, 602 · 46192733694, 603 · 46254817786 |
| `dreh_1072` | 6 | 599 · 45848970589, 600 · 45887352754, 601 · 46180935967, 602 · 46192733694, 603 · 46254817786, 605 · 46271661075 |

Je 2: `halt_653`, `ausholen_1000`, `biss_1284`, `reihe_1305`, `dreh_2065`; je 1: `angriff_824`, `stab_menue_1516`, `durchstich_1631`, `stehen_973`, `wege_15894`, `biss_2071`, `schild_406`. Lauf 590 (`claude/wiebke-431-volkskoerper`) ohne `wolf_mess_438`: `halt_653`, `stab_menue_1516`.

## Befehl

Abfrage `rotbuch.holen` je Berliner Tag (`created=<von>..<bis>` in UTC, ohne `status`-Filter, Seiten zu 100 bis kürzer), rote Tests mit `rotbuch.rote_tests`:

```python
import sys, datetime, collections; sys.path.insert(0, "tools"); import rotbuch
from zoneinfo import ZoneInfo
B, U = ZoneInfo("Europe/Berlin"), datetime.timezone.utc; jetzt = datetime.datetime.now(B)
f = lambda t: t.astimezone(U).strftime("%Y-%m-%dT%H:%M:%SZ")
for i in range(14):
    a = datetime.datetime(2026, 11, 16, tzinfo=B) + datetime.timedelta(days=i); e = min(a + datetime.timedelta(days=1), jetzt)
    ls = []
    for s in range(1, 11):
        r = rotbuch.holen("actions/workflows/godot.yml/runs?per_page=100&page=%d&created=%s..%s" % (s, f(a), f(e - datetime.timedelta(seconds=1))))
        ls += r["workflow_runs"]
        if len(r["workflow_runs"]) < 100: break
    k = collections.Counter(l["conclusion"] for l in ls)
    print(a.date(), k["failure"], k["failure"] + k["success"], k["cancelled"], k["startup_failure"], len(ls), r["total_count"])
    if a.date() >= datetime.date(2026, 11, 23): print([(l["run_number"], l["id"], rotbuch.rote_tests(l, {})) for l in ls if l["conclusion"] == "failure"])
```

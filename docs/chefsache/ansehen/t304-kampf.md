# Kampf · Build 304 · 0.348.634 · Testbuild Kampf · [PR #225](https://github.com/tramour-cmyk/androidapp_rpg_bornim/pull/225) · Datei bornim-0.348.634-build-304.apk
E Kampf · Kampf (Handy 1589.6 mit 2147; Film 1588 mit 2065, Film 2024; ohne Prüfpunkt 2157, 2152, 2156, 2098, 2170 Stufe 1, 2046) · 02.12., 04:16 · [APK (Lauf 46803822385, Artefakt bornim-godot-apk-rot)](https://github.com/tramour-cmyk/androidapp_rpg_bornim/actions/runs/46803822385/artifacts/15569354718)
Rot, bekannt, nicht melden: dreh_1072 – Seed 9: die Schnecke dreht bei Bild 655 nicht zum Helden zurück, weil das Ziel selbst den Schwenk sperrt (2175); wolf_mess_438 – wolf3 beißt 0,05 m in Ansgars Unterarm, wie auf `main`.

Gegengelesen: Dirk (Prüfer) 02.12., 04:28 (B304-Ü5, „ja“ an 2b250c0ec7: 304.1 Schritte gegen kampf_ui.gd 1102–1146 und 1587–1597, Ziele aus Arena.erreichbar (arena.gd 107), Lage probe=WOLVES mit Testheld Wachsoldat (testmodus.gd 235, 776); 304.2 Film an 82f1dea8cf, godot/ gleich 102e06c512; nicht prüfbar 0 von 3, 304.3 wartet auf Film (B304-Ü2)).

Testbuild aus `claude/kampf-testbuild` an `102e06c512` (2174 fertig, Sokrates 02.12., 04:12, 2174-Ü18) mit `main` von 04:12, ohne Konflikt, ohne Änderung an `godot/` durch `main`; ohne 709, 2170 Stufe 2, 2154, 2077, 2163. Kaufmodelle: alle 5 Blöcke Cache-Treffer (`kauf_cache.py pruefen`, 02.12., 04:14). Löst Build 303 ab (rot, ohne Testbitte).

Im Bau geprüft: Kerbenrechnung auf der Arena (2152, 2156, 2157; `kerbe_930`), Grabhund bleibt am Helden (2098; `wege_15894`), Reihen-Tests auf der Arena (2046; `reihe_1305`, `tausch_1041`, `stehen_973`, `biss_1284`), Messwerte der Abstände (2170 Stufe 1; `sim444`). Kerben bleiben hinter dem Schalter `kerbe.an` (aus), im Spiel noch nicht zu sehen.

Ein Weg: über Build 301 installieren; Zeile 304.1 → „Lage herstellen“ (Probekampf Wolfsrudel).

Als Film auf Telegram: 304.2 (Wölfe drehen am Ziel zum Helden), 304.3 (Kroggs Prankenhieb). Handypunkte: 1 (304.1); Testbitte mit 1 Handypunkt: Chef an Sokrates im Chat 02.12., 07:01 „Ja, schick die Testbitte.“ (Checkliste 3; B303-Ü4). Filme 304.2 und 304.3: Chef 👍.

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 304.1 | Kampf | 1589.6, 2147 | Handy | Alle Stufen. Zeile 304.1 → „Lage herstellen“ (Probekampf Wolfsrudel, drei Wölfe); kämpfen, bis ein Wolf den Helden berührt; dann im Zug des Helden „Angriff“ tippen; stehen mehrere Wölfe am Helden, kommt eine Liste mit einem Knopf je Wolf: den Knopf eines Wolfs am Helden tippen; das in jedem Zug des Helden wiederholen, solange Wölfe den Helden berühren | „Angriff“ ist tippbar, sobald ein Wolf den Helden berührt; bei einem Wolf greift der Held ihn sofort an; bei mehreren hat jeder Wolf am Helden einen hellen Ring am Boden und einen Knopf mit seinem Namen in der Liste, und der Held greift den getippten an | „Angriff“ bleibt grau, obwohl ein Wolf den Helden berührt; ein Wolf am Helden fehlt in der Liste oder hat keinen Ring; oder der Held greift einen anderen Wolf an als den getippten |
| 304.2 | Kampf | 1588, 2065 | Film | Alle Stufen. Probekampf Wolfsrudel Seed 7, Bild 2240–2400, links alt (ohne 1588), rechts neu: wolf3 kommt bei Bild 2321 neben einem Nachbarn an seinem Ziel an [Film von 02.12., 04:37](https://cdn.jsdelivr.net/gh/tramour-cmyk/androidapp_rpg_bornim@film/20261202-043715-t304.2/2026-12/02-0437-t304.2-Toni.mp4) | Rechts dreht sich wolf3 nach der Ankunft mit einem Tritt beiseite wieder zum Helden | Rechts bleibt wolf3 an seinem Ziel abgewandt stehen, ohne auf der Flucht zu sein |
| 304.3 | Figur | 2024 | Film | Alle Stufen. Probekampf gegen Krogg, zweimal Prankenhieb: einmal Ring getroffen, einmal verfehlt [Film von 02.12., 05:04](https://cdn.jsdelivr.net/gh/tramour-cmyk/androidapp_rpg_bornim@film/20261202-050418-t304.3/2026-12/02-0504-t304.3-Frida.mp4) | Krogg holt mit der freien linken Pranke aus und schlägt damit zu, der Morgenstern bleibt in der rechten Faust; verfehlt: der Held zuckt im Augenblick, in dem die Pranke ankommt | Krogg schlägt mit dem Morgenstern, der Morgenstern löst sich aus der Faust, oder der Held zuckt erst nach dem Aufschlag |

## Lagen

- 304.1: probe=WOLVES

## Ergebnis

- 304.1 ✓
- Rest ✓

Chef im Chat 02.12., 07:13: „Build 304 · Ergebnis - 304.1 ✓“; 304.2, 304.3 Chef 👍.

# Kampf · Build 303 · Version folgt · Testbuild Kampf · [PR #224](https://github.com/tramour-cmyk/androidapp_rpg_bornim/pull/224)
E Kampf · Kampf (Handy 1589.6 mit 2147; Film 1588 mit 2065, Film 2024; ohne Prüfpunkt 2157, 2152, 2156, 2098, 2170 Stufe 1, 2046) · 01.12., 22:35 · APK folgt

Testbuild aus `claude/kampf-testbuild` an `b437152120` (2174, Prüfer-Ja Ingolf 01.12., 22:27, 2174-Ü8) mit `main` von 22:28, ohne Konflikt; ohne 709, 2170 Stufe 2, 2154, 2077, 2163 (Sokrates 21:06/21:43). Kaufmodelle: alle 5 Blöcke Cache-Treffer (`kauf_cache.py pruefen`, 01.12., 22:31).

Abweichung zur Liste im Auftrag B303: der Zweig trägt auch 2147, 2152 (über 2157) und 2046 (Stand „gebaut“); sie sind hier aufgenommen (Sokrates 22:41, B303-Ü3: ja).

Im Bau geprüft: Kerbenrechnung auf der Arena (2152, 2156, 2157; `kerbe_930`), Grabhund bleibt am Helden (2098; `wege_15894`), Drehung am Ziel (2065, 2046; `dreh_2065`, `dreh_1072`), Messwerte der Abstände (2170 Stufe 1; `sim444`). Kerben bleiben hinter dem Schalter `kerbe.an` (aus), im Spiel noch nicht zu sehen.

Ein Weg: über Build 302 installieren; Zeile 303.1 → „Lage herstellen“ (Probekampf Wolfsrudel).

Als Film auf Telegram: 303.2 (Wölfe drehen am Ziel zum Helden), 303.3 (Kroggs Prankenhieb). Handypunkte: 1 (303.1); Testbitte erst nach Wort des Chefs zu weniger als 4 Handypunkten (Checkliste 3; Sokrates 22:43, B303-Ü4), sein Wort kommt hierher.

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 303.1 | Kampf | 1589.6, 2147 | Handy | Alle Stufen. Zeile 303.1 → „Lage herstellen“ (Probekampf Wolfsrudel); kämpfen, bis mindestens drei Wölfe den Helden berühren, einer davon hinter einem anderen; Nahangriff wählen, dann jeden Wolf am Helden einmal antippen | Jeder Wolf, der den Helden berührt, lässt sich antippen, und der Held greift ihn mit der Nahwaffe an | Ein Wolf am Helden lässt sich nicht antippen, oder der Held greift ihn nicht an |
| 303.2 | Kampf | 1588, 2065 | Film | Alle Stufen. Probekampf Wolfsrudel, Seed 9 und Seed 7, wolf3 neben einem Nachbarn, alt gegen neu in einem Film | Jeder Wolf, der an seinem Ziel ankommt, dreht sich wieder zum Helden, auch dicht neben einem Nachbarn | Ein Wolf bleibt an seinem Ziel abgewandt stehen, ohne auf der Flucht zu sein |
| 303.3 | Figur | 2024 | Film | Alle Stufen. Probekampf gegen Krogg, zweimal Prankenhieb: einmal Ring getroffen, einmal verfehlt [Film von 01.12., 23:10](https://cdn.jsdelivr.net/gh/tramour-cmyk/androidapp_rpg_bornim@film/20261201-231045-t303.3/2026-12/01-2309-t303.3-Tobias.mp4) | Krogg holt mit der freien linken Pranke aus und schlägt damit zu, der Morgenstern bleibt in der rechten Faust; verfehlt: der Held zuckt im Augenblick, in dem die Pranke ankommt | Krogg schlägt mit dem Morgenstern, der Morgenstern löst sich aus der Faust, oder der Held zuckt erst nach dem Aufschlag |

## Lagen

- 303.1: probe=WOLVES

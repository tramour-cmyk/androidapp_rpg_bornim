# 2170 Stufe 1: Abstände messen und rechnen

Ausgabe von `python3 tools/sim444/abstand_2170.py --kaempfe 300` (Messung `godot/tests/abstand_2170.gd`, 158 Mess-Zeilen (KAPSEL, GANG, START, FERN, ANGRIFF) in `abstand_2170_mess.txt`). Politik S, je Zelle 300 Kämpfe, Seed 2170 alt wie neu.

## Zahlen

- Schritt 0.69 m (Held, Gehen); Feld alt 2.23 m; K = 3 Schritte je Feld
- Weg je Zug frei: schnell 6, normal 3, langsam 0 Schritte; je Glut 3 Schritte
- Held Hieb im Trefferbild: Langschwert 0.87 m, Stab 0.62 m, Dolch 0.55 m (Faust nicht gemessen, nur ohne Fernaktion wie Stab)

| Art | Tempo | Kapsel r | Länge | Achse | Reichweite | Quelle | Start | Gehen m/s |
|---|---|---|---|---|---|---|---|---|
| Riesenratte | schnell | 0.30 | 1.10 | laengs | 0.06 | Biss Trefferbild | 2.58 | 1.39 |
| Wolf | schnell | 0.46 | 1.06 | laengs | 0.39 | Biss Trefferbild | 2.25 | 1.31 |
| Grimmzahn | schnell | 0.81 | 1.85 | laengs | 0.65 | Biss Trefferbild | 1.42 | 2.29 |
| Riesenspinne | normal | 0.63 | 0.95 | quer | 0.15 | Biss Stand beim Aufschlag (keine Kopfknochen) | 2.40 | 1.46 |
| Goblin | normal | 0.24 | 0.04 | laengs | 1.03 | Hieb Trefferbild | 3.25 | 1.85 |
| Goblin-Späher | normal | 0.24 | 0.04 | laengs | – | kein Nahangriff | 3.28 | 1.40 |
| Kobold | normal | 0.24 | 0.05 | laengs | 0.89 | Hieb Trefferbild | 3.11 | 1.37 |
| Goblin-Schamane | normal | 0.23 | 0.03 | laengs | 0.30 | Hieb Trefferbild | 3.25 | 1.70 |
| Wildschwein | schnell | 0.34 | 0.86 | laengs | -0.05 | Hauer Trefferbild | 2.75 | 1.04 |
| Riesen-Hundertfüßer | normal | 0.46 | 0.44 | laengs | -1.07 | Biss Trefferbild | 2.84 | 0.80 |
| Riesenegel | schnell | 0.33 | 0.24 | laengs | -0.04 | Biss Stand beim Aufschlag (keine Kopfknochen) | 2.27 | 0.60 |
| Säureschnecke | langsam | 0.40 | 1.89 | laengs | 0.39 | Biss Trefferbild | 1.38 | 0.60 |
| Riesenfledermaus | schnell | 0.30 | 1.08 | quer | -0.11 | Biss Trefferbild | 3.04 | 1.40 |
| Skelett:schwert | normal | 0.24 | 0.11 | quer | 1.38 | Hieb Trefferbild | 3.36 | 1.64 |
| Skelett:schild | normal | 0.24 | 0.11 | quer | 1.35 | Hieb Trefferbild | 3.36 | 1.60 |
| Skelett:speer | normal | 0.25 | 0.11 | quer | 1.49 | Hieb Trefferbild | 3.36 | 1.67 |
| Wiedergänger:lumpen | langsam | 0.24 | 0.39 | quer | 0.64 | Hieb Trefferbild | 2.72 | 0.88 |
| Wiedergänger:hemd | langsam | 0.23 | 0.38 | quer | 0.61 | Hieb Trefferbild | 2.72 | 0.85 |
| Wiedergänger:kette | langsam | 0.23 | 0.37 | quer | 0.59 | Hieb Trefferbild | 2.72 | 0.82 |
| Grabhund | normal | 0.43 | 1.24 | laengs | -0.04 | Biss Trefferbild | 2.56 | 0.98 |
| Krogg | normal | 0.32 | 0.01 | quer | 2.11 | Hieb Trefferbild | 3.15 | 1.60 |
| Grak | normal | 0.27 | 0.05 | laengs | 1.55 | Hieb Trefferbild | 3.18 | 1.37 |

Reichweite je Art für die Rechnung (Kits: Median): Riesenratte 0.06, Kobold 0.89, Riesenegel -0.04, Wolf 0.39, Wildschwein -0.05, Riesen-Hundertfüßer -1.07, Goblin 1.03, Goblin-Späher –, Skelett 1.38, Wiedergänger 0.61, Riesenfledermaus -0.11, Goblin-Schamane 0.30, Riesenspinne 0.15, Grabhund -0.04, Säureschnecke 0.39, Krogg 2.11, Grimmzahn 0.65, Grak 1.55

Fraglich (in werte.json „reichweite_art_offen“, Frage 2170 f): Riesenspinne: ohne Kopfknochen, nur Stand; Wildschwein: -0.05 m unter 0; Riesen-Hundertfüßer: -1.07 m unter 0, weiteste 0.01 statt -1.07 im Trefferbild; Riesenegel: -0.04 m unter 0, ohne Kopfknochen, nur Stand; Riesenfledermaus: -0.11 m unter 0; Wiedergänger:lumpen: weiteste 1.44 statt 0.64 im Trefferbild; Wiedergänger:hemd: weiteste 1.39 statt 0.61 im Trefferbild; Wiedergänger:kette: weiteste 1.35 statt 0.59 im Trefferbild; Grabhund: -0.04 m unter 0

## Lage zu Zugbeginn des Helden (neu, alle Herkünfte, Anteil nah / mittel / fern)

| Fall | nah | mittel | fern | Sieg alt | Sieg neu |
|---|---|---|---|---|---|
| Rudel 1 | 72 % | 28 % | 0 % | 96 % | 96 % |
| Kobold 1 | 59 % | 41 % | 0 % | 100 % | 100 % |
| Wiedergänger 2 | 70 % | 30 % | 0 % | 100 % | 100 % |
| Goblin-Späher 2 | 0 % | 100 % | 0 % | 100 % | 100 % |
| Skelett 2 | 83 % | 17 % | 0 % | 90 % | 90 % |
| Wolf+Goblin-Späher 2 | 36 % | 64 % | 0 % | 84 % | 84 % |
| Riesenfledermaus 3 | 0 % | 100 % | 0 % | 98 % | 99 % |
| Kobold+Goblin-Schamane 3 | 23 % | 77 % | 0 % | 100 % | 100 % |
| Riesenspinne 4 | 66 % | 34 % | 0 % | 97 % | 98 % |
| Krogg 4 | 76 % | 24 % | 0 % | 86 % | 86 % |
| Grimmzahn 5 | 87 % | 13 % | 0 % | 88 % | 88 % |
| Grak 6 | 88 % | 12 % | 0 % | 92 % | 92 % |
| Riesenratte 1 | 63 % | 37 % | 0 % | 100 % | 100 % |
| Riesenegel 1 | 64 % | 36 % | 0 % | 100 % | 100 % |
| Wolf 2 | 68 % | 32 % | 0 % | 100 % | 100 % |
| Wildschwein 2 | 71 % | 29 % | 0 % | 100 % | 100 % |
| Riesen-Hundertfüßer 2 | 75 % | 25 % | 0 % | 100 % | 100 % |
| Goblin 2 | 65 % | 35 % | 0 % | 100 % | 100 % |
| Goblin-Schamane 3 | 0 % | 100 % | 0 % | 100 % | 100 % |
| Grabhund 4 | 78 % | 22 % | 0 % | 100 % | 100 % |
| Säureschnecke 5 | 77 % | 23 % | 0 % | 100 % | 100 % |

## Sieg % alt / neu je Herkunft

| Fall | Wachsoldat | Jägerkind | Zauberlehrling | Klosterschüler | Kräutersammler | Schmiedelehrling | Herumtreiber | Wanderer |
|---|---|---|---|---|---|---|---|---|
| Rudel 1 | 100/100 | 96/98 | 99/99 | 100/100 | 77/77 | 99/99 | 96/96 | 100/100 |
| Kobold 1 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 |
| Wiedergänger 2 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 |
| Goblin-Späher 2 | 100/100 | 100/100 | 100/100 | 100/100 | 98/98 | 100/100 | 100/100 | 100/100 |
| Skelett 2 | 100/100 | 93/95 | 100/100 | 100/100 | 38/38 | 100/100 | 90/90 | 100/100 |
| Wolf+Goblin-Späher 2 | 99/100 | 90/92 | 93/94 | 100/100 | 39/37 | 83/83 | 81/81 | 88/86 |
| Riesenfledermaus 3 | 100/100 | 100/100 | 94/98 | 100/100 | 98/98 | 97/97 | 100/100 | 99/99 |
| Kobold+Goblin-Schamane 3 | 100/100 | 100/100 | 99/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 |
| Riesenspinne 4 | 100/100 | 99/100 | 100/100 | 100/100 | 85/85 | 100/100 | 97/97 | 98/98 |
| Krogg 4 | 100/100 | 88/89 | 81/81 | 100/100 | 52/52 | 87/87 | 86/86 | 91/91 |
| Grimmzahn 5 | 100/100 | 94/95 | 86/85 | 100/100 | 57/57 | 90/90 | 86/86 | 93/93 |
| Grak 6 | 100/100 | 97/95 | 91/89 | 100/100 | 72/72 | 95/95 | 88/88 | 96/96 |
| Riesenratte 1 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 |
| Riesenegel 1 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 |
| Wolf 2 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 |
| Wildschwein 2 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 |
| Riesen-Hundertfüßer 2 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 |
| Goblin 2 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 |
| Goblin-Schamane 3 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 |
| Grabhund 4 | 100/100 | 100/100 | 100/100 | 100/100 | 99/99 | 100/100 | 100/100 | 100/100 |
| Säureschnecke 5 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 | 100/100 |

Nah, mittel, fern aus Sicht des Helden zu Beginn seines Zugs gegen sein Ziel: nah = 0 Schritte bis zur eigenen Reichweite, mittel = mit freiem Weg und aller Glut außer einer erreichbar, sonst fern; Fernwaffe und Zauber zählen ohne Weg.

## Vergleich (nur Vergleich, keine Zahlenquelle)

D&D 5e, System Reference Document 5.1 (Wizards of the Coast, CC BY 4.0, Januar 2023), „Movement and Position“ und „Weapons“: Weg je Zug als Tempo in Fuß (Mensch 30 ft = 6 Felder zu 5 ft), Nahreichweite 5 ft, Waffen mit „Reach“ 10 ft, Fernwaffen mit zwei Weiten (Kurzbogen 80/320 ft, Langbogen 150/600 ft), dazu Nachteil im Nahkampf. Dort ist der Weg je Zug das Sechsfache der Nahreichweite; hier (Schritt 0.69 m, normal 3 Schritte frei = 2.07 m, Langschwert 0.87 m) etwa das 2.4-Fache.

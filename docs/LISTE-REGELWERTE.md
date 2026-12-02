# Regelwerte (erzeugt, nicht von Hand ändern)

Nachschlagen (969, Chef 11.11., 15:49): jede Zahl des Bornimer Rollenspielsystems, mit der das Spiel heute rechnet, je Block die Regel als Satz (`DESIGN-BRS.md`), Formel und Erläuterung, die heutige Zahl und wo sie im Spiel gelesen wird. Aus `tools/sim444/werte.json` mit `python3 tools/regelwerte.py`.

**Stand:** `werte.json` aus Commit `381010ede5` auf `main`; 31 Blöcke.

- **Ändern:** nur in `werte.json` auf einem Arbeitszweig (das Spiel liest die Datei, also testet der Chef); nach dem Mischen auf `main` das Werkzeug laufen lassen und die Seite committen. Wer Einfluss nehmen will, nennt Block und Wert (z. B. `ueben.bedarf_teiler`).
- **Herkunft** je Block: N = Nachschlagewerk DESIGN-BRS.md, B = LISTE-BESTIARIUM.md 'Werte 2.0', A = Annahme (im Nachschlagewerk ohne Zahl, hier gesetzt, damit gerechnet werden kann).
- **wirkt in:** Fundstellen des Schlüssels in Dateien, die den Block lesen (Spielcode ohne Tests, dazu die Simulation `tools/sim444`); Pfade unter `godot/`, „Sim.“ = die Simulation `tools/sim444` liest den Wert auch; „–“ heißt: im Code nicht unter diesem Namen gefunden (oft nur Simulation, über eine Hilfsfunktion gelesen oder noch nicht gebaut).

**Blöcke:** [lauf](#lauf), [kerbe](#kerbe), [held](#held), [kampf](#kampf), [proben](#proben), [gegenwirkung](#gegenwirkung), [erfahrung](#erfahrung), [ueben](#ueben), [waffen](#waffen), [schulen](#schulen), [zauber](#zauber), [handlungen](#handlungen), [ruestungen](#ruestungen), [herkuenfte](#herkuenfte), [monster](#monster), [arena](#arena), [merkmale](#merkmale), [wirtschaft](#wirtschaft), [fortschritt](#fortschritt), [erschaffung](#erschaffung), [absichten](#absichten), [rast_1046](#rast_1046), [kampftraenke](#kampftraenke), [kampftasche](#kampftasche), [welt](#welt), [zustaende](#zustaende), [gegenstaende](#gegenstaende), [monsterregeln](#monsterregeln), [absicht_zusatz](#absicht_zusatz), [kennungen](#kennungen), [fx](#fx)

## lauf

- **Herkunft der Zahlen:** Auftrag 444: je Fall 1000 Kaempfe; Fortschritt: Laeufe je Herkunft (A)
- **Gelesen von:** `regeln/kerbe.gd`, `tools/sim444/sim.py`, `tools/sim444/handlungen.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `kaempfe_je_fall` | 1000 | – | Sim. |
| `fortschritt_laeufe` | 400 | – | Sim. |
| `stufen` | 1, 2, 3, 4, 5, 6 | – | Sim. |
| `zufallskeim` | 444 | – | Sim. |
| `max_runden` | 60 | – | `regeln/kerbe.gd:150`, Sim. |

## kerbe

- **Herkunft der Zahlen:** 930.6 (DESIGN-GLUT.md 3-5, Bauplan 10 Stufe 1): Kerbensystem, Regelkern regeln/kerbe.gd hinter dem Schalter an (false: alter Kampf bis zur Abnahme); Zahlen aus der Rechnung tools/sim444/glut2.py (930.5, nachgerechnet Sokrates 14.11., 20:45), alles A bis zum Test des Chefs
- **Gelesen von:** `regeln/kerbe.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `an` | nein | – | `regeln/kerbe.gd:49` |
| `held` | 3 | – | `regeln/kerbe.gd:64`, `regeln/kerbe.gd:321` |
| `gegner` | 2 | Regel 17, 21 (glut2.py planen, gegner_zug): wer lauert (Kobold, solange der Held nicht nah ist, einen Zug; Grak und Kobold mit uebrigen Kerben nach dem Schlag); Wahl der Ansage je Art in Anteilen; Spaeher bleibt weit; Prankenhieb (Krogg, 3 Kerben, Ring, Wehr hilft nicht, schleudert auf fern, danach offen); Netz (Spinne aus fern, Ring, Treffer zieht heran und nimmt eine Kerbe); Schamane heilt um schamane_heilung, sammelt Kraft (naechster Schlag eines anderen gross) | `regeln/kerbe.gd:69`, `regeln/kerbe.gd:321` |
| `boss` | 3 | – | `regeln/kerbe.gd:69`, `regeln/kerbe.gd:339`, +1 |
| `mindestens` | 1 | – | `regeln/kerbe.gd:64` |
| `schritt` | 1 | – | `regeln/kerbe.gd:828`, `regeln/kerbe.gd:829`, +4 |
| `schuss_felder` | 2 | – | `regeln/kerbe.gd:193` |
| `loesen` | 1 | – | `regeln/kerbe.gd:653`, `regeln/kerbe.gd:773`, +2 |
| `tun` | 1 | – | `regeln/kerbe.gd:38`, `regeln/kerbe.gd:95`, +18 |
| `tun_schwer` | 2 | – | `regeln/kerbe.gd:95` |
| `trank` | 1 | – | `regeln/kerbe.gd:667`, `regeln/kerbe.gd:684`, +5 |
| `kraft_schoepfen` | 1 | – | `regeln/kerbe.gd:811` |
| `fliehen` | 3 | – | `regeln/kerbe.gd:33` |
| `schwer` | Glutstrahlen, Flammenfächer, Glutkugel, Wuchtschlag, Schädelstoß, Durchschlag, Zwei auf einmal, Schildstoß | – | `regeln/kerbe.gd:95` |
| `vertiefen` | 0,25 | Regel 7: je uebrige Kerbe im Tun dieses Zugs Schaden mal (1 + vertiefen); 930.5: 15 % zu schwach, 25 % am ausgeglichensten | `regeln/kerbe.gd:100`, `regeln/kerbe.gd:458`, +3 |
| `antwort_anteil` | 0,5 | Regel 7, 8: Gegenschlag und Wachschuss mit antwort_anteil des Schadens, nie kritisch, voll ab antwort_voll_ab der Waffenfertigkeit (Geselle); Wehr je Kerbe ein Schlag mit wehr_ungunst, gegen grosse Schlaege der Ring langsamer (Fenster mal wehr_ring_faktor, A) | `regeln/kerbe.gd:105` |
| `antwort_voll_ab` | 25 | – | `regeln/kerbe.gd:105` |
| `wehr_ungunst` | -25 | – | `regeln/kerbe.gd:974` |
| `wehr_ring_faktor` | 1,5 | – | `regeln/kerbe.gd:997` |
| `offen_faktor` | 1,25 | 1366 (1288b A, Chef 16.11.): wer in Gegenschlag steht, wenn ein grosser Schlag kommt, steht offen: Gunst fuer den Schlag (wie ungunst, umgekehrt), Schaden mal offen_faktor; Wehr gegen kleine Schlaege nur wehr_klein_anteil von wehr_ungunst (15 statt 25 Punkte) | `regeln/kerbe.gd:980` |
| `wehr_klein_anteil` | 0,6 | – | `regeln/kerbe.gd:974` |
| `gross_kosten` | 2 | Regel 2, 3, 6, 10, 11, 13: je weiteres Feld, Loesen aus nah, Tun, schweres Tun (festes Vertiefen ohne Schadensplus), Trank, Kraft schoepfen, Fliehen (alle Kerben) | `regeln/kerbe.gd:520`, `regeln/kerbe.gd:523`, +4 |
| `gross_faktor` | 1,6 | – | `regeln/kerbe.gd:971`, `regeln/kerbe.gd:1149`, +2 |
| `ringe_je_gegnerzug` | 2 | Regel 9, 16: grosser Schlag kostet gross_kosten und kommt mit Ring, Schaden mal gross_faktor; hoechstens ringe_je_gegnerzug Ringe je Gegnerzug, weitere ohne Ring | `regeln/kerbe.gd:992` |
| `taumeln_anteil` | 0,2 | Regel 19 (1352a A, Chef 16.11.): verliert ein Gegner seit seiner Ansage eines grossen Schlags diesen Anteil seines Lebens (jeder Schaden), geht der Schlag ins Leere | `regeln/kerbe.gd:1209` |
| `gold_ab_stufe` | 4 | Regel 12: ab Heldenstufe, einmal je Kampf, nach perfektem Ring oder Leben unter dem Anteil; vierte Kerbe im naechsten Zug | `regeln/kerbe.gd:334` |
| `gold_unter_leben` | 0,5 | – | `regeln/kerbe.gd:952` |
| `ungunst` | -25 | Fledermaus flattert (Tun des Helden mit Ungunst, Antworten ohne); nach dem Prankenhieb ist Krogg offen (naechstes Tun mit Gunst): 25 Punkte wie Umreissen | `regeln/kerbe.gd:923`, `regeln/kerbe.gd:925`, +1 |
| `lauern_arten` | Kobold, Grak | – | `regeln/kerbe.gd:1196` |

- **haushalt:** Regel 1, 15: Kerben je Zug Held, gewoehnlicher Gegner, Boss; nie unter mindestens (Umreissen, Netz nehmen je eine)
- **arena:** 2152, abgeleitet, vorläufig bis zum Testbuild Kampf (Sokrates 01.12., 03:10 auf 2152-Ü5): ein Feld (freier Schritt, weiteres Feld je Kerbe, Lösen, Netz, Absetzen) ist eine Abstandsstufe in Metern der Arena, Länge = Lücke vom Stellplatz bis nah (Held allein gegen Vierbeiner vorn allein, arena.gd), im Code aus der Geometrie berechnet (kerbe.gd feld_m), keine freie Zahl; Schussweite (Wachschuss, Grenze fern/weit) = nah + schuss_felder Felder; Wachschuss je Kerbe ein Schuss vor jedem Feld in Schussweite

### kerbe.frei

Gelesen in: `regeln/kerbe.gd:37`, `regeln/kerbe.gd:90`, +2

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schnell` | 2 | – | `regeln/kerbe.gd:81`, `regeln/kerbe.gd:890` |
| `normal` | 1 | – | `regeln/kerbe.gd:81`, `regeln/kerbe.gd:85` |
| `langsam` | 0 | – | `regeln/kerbe.gd:81`, `regeln/kerbe.gd:652` |

### kerbe.held_tempo

Gelesen in: `regeln/kerbe.gd:74`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schnell_ab_gewandtheit` | 6 | – | `regeln/kerbe.gd:77` |
| `stufe_weniger` | Schwere Rüstung | – | `regeln/kerbe.gd:76` |

### kerbe.tempo_gegner

Gelesen in: `regeln/kerbe.gd:85`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Riesenratte` | schnell | – | – |
| `Kobold` | normal | – | `regeln/kerbe.gd:515` |
| `Riesenegel` | schnell | – | – |
| `Wolf` | schnell | – | – |
| `Wildschwein` | schnell | – | – |
| `Riesen-Hundertfüßer` | normal | – | – |
| `Goblin` | normal | – | – |
| `Goblin-Späher` | normal | – | `regeln/kerbe.gd:346` |
| `Skelett` | normal | – | – |
| `Wiedergänger` | langsam | – | – |
| `Riesenfledermaus` | schnell | – | `regeln/kerbe.gd:517`, `regeln/kerbe.gd:922`, +1 |
| `Goblin-Schamane` | normal | – | `regeln/kerbe.gd:503`, `regeln/kerbe.gd:620`, +1 |
| `Riesenspinne` | normal | – | `regeln/kerbe.gd:512`, `regeln/kerbe.gd:1135`, +1 |
| `Grabhund` | normal | – | – |
| `Säureschnecke` | langsam | – | – |
| `Krogg` | normal | – | `regeln/kerbe.gd:525` |
| `Grimmzahn` | schnell | – | `regeln/kerbe.gd:1093` |
| `Grak` | normal | – | – |

### kerbe.lesen

Gelesen in: `regeln/kerbe.gd:110`, `regeln/kerbe.gd:117`, +1

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `basis` | 2 | – | `regeln/kerbe.gd:120` |
| `teiler` | 4 | – | `regeln/kerbe.gd:120` |
| `spaehen_teiler` | 5 | – | `regeln/kerbe.gd:112` |
| `geselle` | 25 | – | `regeln/kerbe.gd:112` |
| `geselle_plus` | 1 | – | `regeln/kerbe.gd:120` |
| `mindestens_boss` | 1 | – | `regeln/kerbe.gd:122` |
| `groesse_ab` | 1 | – | `regeln/kerbe.gd:564` |
| `gegenwert_sonst` | 3 | – | `regeln/kerbe.gd:119` |

| Eintrag | Riesenratte | Wolf | Jungwolf | Wildschwein | Riesen-Hundertfüßer | Riesenspinne | Riesenfledermaus | Riesenegel | Goblin | Goblin-Späher | Goblin-Schamane | Kobold | Skelett | Wiedergänger | Grabhund | Säureschnecke | Krogg | Grimmzahn | Grak |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| gegenwert | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 3 | 3 | 3 | 3 | 4 | 4 | 4 | 2 | 6 | 6 | 8 |

### kerbe.taeuschen

Gelesen in: `regeln/kerbe.gd:496`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arten` | Goblin-Späher, Grimmzahn, Grak | – | `regeln/kerbe.gd:528` |
| `anteil` | 0,3 | – | `regeln/kerbe.gd:528` |

### kerbe.plan

Gelesen in: `regeln/kerbe.gd:341`, `regeln/kerbe.gd:346`, +7

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `gross_nah` | 0,35 | – | `regeln/kerbe.gd:523` |
| `gross_nah_halb` | 0,5 | – | `regeln/kerbe.gd:524` |
| `gross_fern` | 0,4 | – | `regeln/kerbe.gd:520` |
| `prankenhieb` | 0,5 | – | `regeln/kerbe.gd:138`, `regeln/kerbe.gd:525`, +3 |
| `prankenhieb_kosten` | 3 | – | `regeln/kerbe.gd:525`, `regeln/kerbe.gd:1166`, +1 |
| `schamane_heilen` | 0,6 | – | `regeln/kerbe.gd:505` |
| `schamane_heilen_unter` | 0,6 | – | `regeln/kerbe.gd:504` |
| `schamane_kraft` | 0,35 | – | `regeln/kerbe.gd:507` |
| `schamane_heilung` | 8 | – | `regeln/kerbe.gd:1120` |
| `spaeher_weit` | ja | – | `regeln/kerbe.gd:346` |

### kerbe.rechnung

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ring` | 0,2, 0,5, 0,3 | – | – |
| `ring_wehr` | 0,45, 0,45, 0,1 | – | – |

## held

- **Regel** (`DESIGN-BRS.md` „2. Der Held“): Abgeleitet: Leben aus Zähigkeit und Stufe, Ausdauer aus Zähigkeit, Wille und Stufe, je Stufe langsamer steigend als das Leben (930 Frage 10, Chef 11.11., 14:45; Zahlen Jerry mit 444), Mana aus Wille (10 + 5 × Wille)
- **Regel** (`DESIGN-BRS.md` „4. Heldenstufe und Erfahrung“): Leben des Helden – 10 + 5 × Stufe + 2 × Zähigkeit
- **Herkunft der Zahlen:** N 2 und 4; Startwert Fertigkeit 10 (N 2); Punkte 18 (Entscheidung 64), 21 (Vorschlag 422 a)
- **Gelesen von:** `regeln/arena.gd`, `regeln/brs.gd`, `regeln/brs_fertigkeit.gd`, `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, `regeln/mars.gd`, `skripte/menue.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `grundwert_min` | 3 | – | `regeln/brs_held.gd:98`, `regeln/brs_kampf.gd:62`, Sim. |
| `grundwert_max` | 8 | – | `regeln/brs_held.gd:99`, `regeln/brs_kampf.gd:68`, Sim. |
| `punkte_frei` | 6 | – | – |
| `punkte_frei_variante` | 9 | – | – |
| `startfertigkeit` | 10 | – | `regeln/brs_held.gd:249`, `regeln/brs_kampf.gd:70`, Sim. |
| `leben_basis` | 10 | – | `regeln/brs_held.gd:269`, `regeln/brs_kampf.gd:104`, Sim. |
| `leben_je_stufe` | 5 | – | `regeln/brs_held.gd:269`, `regeln/brs_kampf.gd:104`, Sim. |
| `leben_je_zaehigkeit` | 2 | – | `regeln/brs_held.gd:269`, `regeln/brs_kampf.gd:104`, +1, Sim. |
| `mana_basis` | 10 | – | `regeln/brs_held.gd:270`, `regeln/mars.gd:737`, Sim. |
| `mana_je_wille` | 5 | – | `regeln/brs_held.gd:270`, `regeln/mars.gd:737`, +1, Sim. |
| `mana_nach_sieg_je_wille` | 0,5 | 1411 A (Chef 16.11., 19:32): nach jedem gewonnenen Kampf Mana + Wille x 0,5, aufgerundet, hoechstens bis zum Hoechstwert (1478) | `regeln/brs_held.gd:278`, Sim. |
| `kapitelgrenze` | 6 | – | `regeln/brs.gd:147`, Sim. |
| `rangdecken_kapitel` | 24, 49 | Kapitel 1: Anfaenger bis 24, Bewaehrungsprobe, dann Geselle bis 49 (N 3, N 5 Tabelle 'Kapitel als Takt') | `regeln/brs_fertigkeit.gd:18`, Sim. |

## kampf

- **Regel** (`DESIGN-BRS.md` „Entwurf A zur Entscheidung: Rechenmodelle für den Kampf“): Gemeinsam ist allen: Schaden = (Waffe + Grundwert + Fertigkeit) × Faktor − Rüstung, kleine Streuung.
- **Regel** (`DESIGN-BRS.md` „4. Heldenstufe und Erfahrung“): Wahrnehmung – Trefferchance im Fernkampf + 1 Prozentpunkt je Punkt
- **Herkunft der Zahlen:** Modell D (N Entwurf A) und N 4; Streuung und Erstschlag A
- **Gelesen von:** `regeln/brs.gd`, `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, `regeln/kerbe.gd`, `regeln/mars.gd`, `skripte/menue.gd`, `tools/sim444/sim.py`, `tools/sim444/handlungen.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `trefferchance_basis` | 70 | – | `regeln/brs.gd:78`, Sim. |
| `trefferchance_je_punkt` | 0,5 | – | `regeln/brs.gd:78`, Sim. |
| `trefferchance_min` | 5 | – | `regeln/brs.gd:79`, Sim. |
| `trefferchance_max` | 95 | – | `regeln/brs.gd:79`, Sim. |
| `stufenfaktor_je_stufe` | 0,1 | – | `regeln/brs.gd:73`, Sim. |
| `fertigkeit_im_schaden_je_punkt` | 0,01 | – | `regeln/brs.gd:89`, `regeln/brs_held.gd:311`, Sim. |
| `ruestungsfertigkeit_im_abzug_je_punkt` | 0,01 | – | `regeln/brs_held.gd:358`, `regeln/brs_kampf.gd:146`, +1, Sim. |
| `abzug_deckel` | 0,5 | 481.2 A (Chef 15.11., 12:44): Rüstung und Schild ziehen höchstens diesen Anteil eines Treffers ab, für Helden und Gegner | `regeln/brs.gd:100`, Sim. |
| `glueckstreffer_anteil` | 0,01 | – | `regeln/brs.gd:87`, `regeln/brs_kampf.gd:167`, Sim. |
| `kritisch_faktor` | 1,5 | 952 D (Chef 11.11., 20:03): kritisch in Prozent = zweiter Grundwert x Fertigkeit / 50, nie der Grundwert des Schadens; welcher Grundwert: 'kritisch' je Waffengruppe und Schule (null = nie kritisch) | `regeln/brs.gd:91`, `regeln/mars.gd:2699`, Sim. |
| `kritisch_je_punkt` | 1 | – | `regeln/brs_held.gd:302`, Sim. |
| `kritisch_fertigkeit_teiler` | 50 | – | `regeln/brs_held.gd:302`, Sim. |
| `ausweichen_je_gewandtheit` | 2 | – | `regeln/brs_kampf.gd:127`, `skripte/menue.gd:477`, Sim. |
| `fernkampf_treffer_je_wahrnehmung` | 1 | – | `regeln/kerbe.gd:917`, `regeln/mars.gd:2689`, +1, Sim. |
| `parieren_anteil_waffenfertigkeit` | 0,5 | – | `regeln/brs_kampf.gd:132`, Sim. |
| `streuung` | 0,2 | A: Schaden x gleichverteilt 0,8 bis 1,2 ('kleine Streuung') | `regeln/brs.gd:92`, `regeln/mars.gd:1619`, Sim. |
| `held_schlaegt_zuerst` | ja | – | – |
| `schaden_runden` | ja | – | `regeln/brs.gd:101`, Sim. |
| `leicht_ab` | 4 | 870.6 (LISTE-UMZUG-BRS.md 5: leichter Gegner nach Stufenunterschied statt Herausforderungsgrad): ab so vielen Heldenstufen ueber dem staerksten Gegner (kein Boss) ist der Kampf leicht; der Held verliert dann nur die Haelfte, ab 'leicht_null_ab' nichts (alt EASY_GAP 4, 7, 10 nach CR, A) | `regeln/mars.gd:520` |
| `leicht_halb_ab` | 7 | – | `regeln/mars.gd:832` |
| `leicht_null_ab` | 10 | – | `regeln/mars.gd:832` |

- **erstschlag:** A: Held beginnt jede Runde; Hinterhalt (Schleichen) nicht gerechnet

## proben

- **Regel** (`DESIGN-BRS.md` „7. Kampf“): (5) Proben als Prozent wie die Trefferchance: Initiative und Flucht nach Gewandtheit, Abwehrprobe mit Zähigkeit (Gift, Krankheit), Wille (Furcht, Zauber), Gewandtheit (Flächen)
- **Herkunft der Zahlen:** 870.5 (870a 5 A, DESIGN-BRS.md 7): Proben als Prozent wie die Trefferchance; alle Zahlen vorlaeufig (A, Jerry), die Simulation kennt sie noch nicht; Werte-Vorlage an den Chef vor B1
- **Gelesen von:** `regeln/mars.gd`, `skripte/geschichte.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `basis` | 50 | – | `regeln/mars.gd:682`, `regeln/mars.gd:712` |
| `je_punkt` | 5 | – | `regeln/brs_held.gd:367`, `regeln/mars.gd:682`, +2 |
| `je_stufe` | 5 | – | `regeln/mars.gd:683`, `regeln/mars.gd:702`, +2, Sim. |
| `min` | 5 | – | `regeln/mars.gd:684`, `regeln/mars.gd:1380`, +1, Sim. |
| `max` | 95 | – | `regeln/mars.gd:684`, `regeln/mars.gd:1380`, +1, Sim. |
| `gegner_grundwert` | 5 | – | `regeln/mars.gd:676` |
| `abwehr_mitte` | 11 | Abwehrprobe gegen einen Zustand mit Zaehigkeit (Gift, Betaeubung, Blindheit), Wille oder Gewandtheit gegen den staerksten stehenden Gegner; je Punkt Schwere des alten Rettungswurfs ueber abwehr_mitte ein Grundwertpunkt mehr dagegen | `regeln/mars.gd:1837` |
| `initiative_streuung` | 100 | Reihenfolge nach je_punkt x Gewandtheit + je_stufe x Stufe + Zufall 0 bis initiative_streuung; ausser Atem minus initiative_atemlos | `regeln/mars.gd:703` |
| `initiative_atemlos` | 25 | – | `regeln/mars.gd:705` |
| `einschuechtern_basis` | 5 | – | `regeln/mars.gd:1378` |
| `einschuechtern_je_punkt` | 1 | – | `regeln/mars.gd:1378` |
| `ueberreden_basis` | 5 | – | – |
| `ueberreden_je_punkt` | 1 | – | – |
| `tiere_beruhigen_basis` | 5 | – | Sim. |
| `tiere_beruhigen_je_punkt` | 1 | – | Sim. |
| `handeln_basis` | 5 | – | – |
| `handeln_je_punkt` | 1 | – | `skripte/laden.gd:14`, `skripte/laden.gd:15` |

- **formel:** Chance = basis + je_punkt x (eigener Grundwert - Grundwert dagegen) + je_stufe x (eigene Stufe - Stufe dagegen), begrenzt auf min bis max; Gegner ohne Grundwerte zaehlen mit gegner_grundwert
- **flucht:** Gewandtheit des Helden gegen die des schnellsten stehenden Gegners (Stufe dazu); betrunken mit Ungunst (merkmale umreissen)
- **ohne_grundwert:** 1253 (Chef 14.11., 21:03, ersetzt 1051 A: 5 % plus 1 je Punkt; vorher 1084: 30 plus 0,6): Proben mit einer Fertigkeit ohne Grundwert (Ueberreden, Einschuechtern, Handeln, Tiere beruhigen), je Fertigkeit <name>_basis und <name>_je_punkt (Name klein, Umlaute als ae, oe, ue): Chance = basis + je_punkt x Fertigkeitswert + je_stufe x (eigene Stufe - Stufe dagegen), begrenzt auf min bis max; auf gleicher Stufe 5 / 29 / 54 / 79 / 95 % bei 0 / 24 / 49 / 74 / 100 Punkten; Uebung je Versuch, gelungen oder nicht. Einschuechtern: gegen die Stufe des Goblin-Spaehers (841, mars.gd); Ueberreden: gegen die Stufe der Figur aus ueberreden_stufe (Pim 1, Vorentscheid Sokrates 1084, 23:08), dazu minus <name>_gegen der Figur (1037, Pim 0; geschichte.gd probe_chance, Stufe dort noch nicht gerechnet); Tiere beruhigen: gegen die Stufe des Tiers, Ranggrenze wirtschaft tiere_beruhigen (sim.py, im Spiel noch nicht gebaut); Handeln: noch keine Probe im Spiel, die Preise rechnen mit welt handeln_je_punkt

| Eintrag | Pim |
|---|---|
| ueberreden_gegen | 0 |
| ueberreden_stufe | 1 |

## gegenwirkung

- **Herkunft der Zahlen:** 870.5 (870a 8 A, LISTE-BESTIARIUM.md): das falsche Mittel staerkt oder kostet, nie toedlich; Zahlen A (Jerry), Werte-Vorlage an den Chef vor B1; Simulation kennt sie noch nicht
- **Gelesen von:** `regeln/mars.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `rasend_schaden` | 1,5 | – | `regeln/mars.gd:2128` |
| `blut_schaden` | 1,5 | – | `regeln/mars.gd:2130` |
| `teilen_leben` | 0,5 | – | `regeln/mars.gd:2873` |

## erfahrung

- **Regel** (`DESIGN-BRS.md` „4. Heldenstufe und Erfahrung“): Deckel: Höchstens 40 Prozent der Erfahrung für die nächste Stufe dürfen aus Fertigkeitsaufstiegen stammen.
- **Regel** (`DESIGN-BRS.md`, Tabelle): Heldenstufe – Leben, Größenordnung im Kampf, Zugang zu Gebieten – 1, 2, 3 …; jedes Kapitel setzt eine Grenze (weich, bis zwei darüber) – Erfahrung aus Kampf, Quests, Story und Fertigkeitsaufstiegen. Bis zur nächsten Stufe 100 × jetzige Stufe; Sieg 10 × Gegnerstufe² (Boss × 3; Held höher um d: × (1 − d/9), ab 9 null; Gegner höher um d: × (1 + d/10), höchstens × 2); Topf je Gebiet 10 × Stufe² je Art, leer 10 %; je 5 Fertigkeitspunkte 20 × Heldenstufe, höchstens 40 % einer Stufe; Bewährungsprobe 25 × Heldenstufe; über der Kapitelgrenze ein Viertel (Regelwerte erfahrung, Seite 969)
- **Herkunft der Zahlen:** N 4 Tabelle 'Zahlen fuer die Simulation', Modell D; Fertigkeits- und Proben-Erfahrung A
- **Gelesen von:** `regeln/brs.gd`, `regeln/brs_fertigkeit.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `je_gegner_faktor` | 10 | – | `regeln/brs.gd:128`, `regeln/brs.gd:162`, Sim. |
| `boss_faktor` | 3 | – | `regeln/brs.gd:130`, Sim. |
| `bis_naechste_stufe_je_stufe` | 100 | – | `regeln/brs.gd:152`, Sim. |
| `hoeher_null_ab` | 9 | – | `regeln/brs.gd:134`, Sim. |
| `tiefer_teiler` | 10 | – | `regeln/brs.gd:136`, Sim. |
| `tiefer_hoechstens` | 2 | – | `regeln/brs.gd:136`, Sim. |
| `fertigkeit_schritt` | 5 | A: je 5 Punkte Fertigkeitsaufstieg 20 x Heldenstufe Erfahrung (bei Stufe 1 also 20 von 100) | `regeln/brs_fertigkeit.gd:92`, Sim. |
| `fertigkeit_schritt_erfahrung_je_heldenstufe` | 20 | – | `regeln/brs_fertigkeit.gd:93`, Sim. |
| `fertigkeit_deckel` | 0,4 | – | `regeln/brs.gd:187`, `regeln/brs.gd:207`, Sim. |
| `probe_erfahrung_je_heldenstufe` | 25 | A: Bewaehrungsprobe bestanden = 25 x Heldenstufe Erfahrung (Tat) | `regeln/brs_fertigkeit.gd:115`, Sim. |
| `weich_stufen` | 2 | N 4, E 18: ab der Kapitelgrenze bis zu 2 Stufen darueber, dort nur ein Viertel der Erfahrung (472; die Simulation rechnet noch mit harter Grenze) | `regeln/brs.gd:148` |
| `weich_faktor` | 0,25 | – | `regeln/brs.gd:185` |
| `topf_rest_anteil` | 0,1 | E 19, E 21: Topf je Gebiet = 10 x Stufe^2 jeder Art des Gebiets einmal (ohne Bosse, A); leer: nur noch dieser Anteil (A, 'kleiner Anteil', 'kaum'); 472 | `regeln/brs.gd:179` |

## ueben

- **Regel** (`DESIGN-BRS.md` „Wie Fertigkeiten wachsen“): Grundwert je Fertigkeit (1255 A): Kraft: Einhänder, Zweihänder, Stangenwaffen, Stumpfe Waffen, Faustkampf, Einschüchtern, Bergbau, Schmieden · Gewandtheit: Dolche, Wurfwaffen, Bogen, Ausweichen, Schleichen, Schlösser knacken, Fallen entschärfen, Schneidern · Zähigkeit: Leichte, Mittlere, Schwere Rüstung, Schild · …
- **Herkunft der Zahlen:** N 3 'Wie Fertigkeiten wachsen'; alle Zahlen A
- **Gelesen von:** `regeln/brs_fertigkeit.gd`, `regeln/brs_held.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `uebung_je_benutzung` | 1 | – | `regeln/brs_fertigkeit.gd:76`, Sim. |
| `bedarf_basis` | 10 | Uebung fuer +1 Punkt = (Wert + 10) / 5: bei 10 sind es 4, bei 24 rund 7, bei 49 rund 12 | `regeln/brs_fertigkeit.gd:63`, Sim. |
| `bedarf_teiler` | 5 | – | `regeln/brs_fertigkeit.gd:63`, Sim. |
| `leicht_teiler` | 5 | Uebung x (1 + (Gegnerstufe - Heldenstufe) / 5), begrenzt 0,1 bis 1,5 (966 A, Chef 11.11., 15:58: „0,1 … die Belohnung sollte nicht so groß sein“) ('zu leichte Ziele bringen kaum etwas') | `regeln/brs_fertigkeit.gd:67`, Sim. |
| `leicht_min` | 0,1 | – | `regeln/brs_fertigkeit.gd:67`, Sim. |
| `leicht_max` | 1,5 | – | `regeln/brs_fertigkeit.gd:67`, Sim. |
| `puffer_uebung` | 15 | an der Rangdecke werden bis zu 15 Uebung gemerkt | `regeln/brs_fertigkeit.gd:99`, Sim. |
| `probe_siege` | 3 | Bewaehrungsprobe: 3 Siege gegen Gegner mindestens der eigenen Stufe, in denen die Fertigkeit benutzt wurde | `regeln/brs_fertigkeit.gd:111`, `regeln/brs_fertigkeit.gd:122`, Sim. |
| `grundwert_schwellen` | 15, 25, 50, 75, 100 | 644a.1 B (Chef 14.11., 22:03, ersetzt 644a F grundwert_punkte 10): ein Grundwert steigt um 1, sobald die beste Fertigkeit an ihm den Wert 15, 25, 50, 75, 100 erreicht (Wert, nicht Gewinn; hoechstens +5; nur die beste je Grundwert); grundwert_von nach DESIGN-BRS.md Abschnitt 3 (1255 A), Schneidern (975a A, 1460) | `regeln/brs_held.gd:181` |

| Eintrag | Einhänder | Zweihänder | Stangenwaffen | Stumpfe Waffen | Faustkampf | Einschüchtern | Bergbau | Schmieden | Dolche | Wurfwaffen | Bogen | Ausweichen | Schleichen | Schlösser knacken | Fallen entschärfen | Schneidern | Leichte Rüstung | Mittlere Rüstung | Schwere Rüstung | Schild | Evokation | Illusion | Beschwörung | Handeln | Alchemie | Kochen | Runenkunde | Heilkunde | Heilmagie | Schutzmagie | Überreden | Tiere beruhigen | Armbrust | Spähen | Kräutersammeln | Angeln | Jagd |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| grundwert_von | kraft | kraft | kraft | kraft | kraft | kraft | kraft | kraft | gewandtheit | gewandtheit | gewandtheit | gewandtheit | gewandtheit | gewandtheit | gewandtheit | gewandtheit | zaehigkeit | zaehigkeit | zaehigkeit | zaehigkeit | verstand | verstand | verstand | verstand | verstand | verstand | verstand | verstand | wille | wille | wille | wille | wahrnehmung | wahrnehmung | wahrnehmung | wahrnehmung | wahrnehmung |

## waffen

- **Regel** (`DESIGN-BRS.md` „4. Heldenstufe und Erfahrung“): Grundschaden der Waffe – Faustkampf 2, Dolch und Wurfwaffe 4, Einhänder, Stumpfe Waffe und Bogen 6, Stangenwaffe und Armbrust 8, Zweihänder 10
- **Herkunft der Zahlen:** N 4: Grundschaden und Grundwert; Klingen fuer Schleim-Widerstand A
- **Gelesen von:** `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, `regeln/kerbe.gd`, `regeln/mars.gd`, `skripte/beute.gd`, `skripte/menue.gd`, `tools/sim444/sim.py`, `tools/sim444/handlungen.py`

| Eintrag | schaden | grundwert | art | typ | kritisch |
|---|---|---|---|---|---|
| Faustkampf | 2 | kraft | nah | wucht | gewandtheit |
| Dolche | 4 | gewandtheit | nah | stich | wahrnehmung |
| Wurfwaffen | 4 | gewandtheit | fern | stich | wahrnehmung |
| Einhänder | 6 | kraft | nah | schnitt | gewandtheit |
| Stumpfe Waffen | 6 | kraft | nah | wucht | gewandtheit |
| Bogen | 6 | gewandtheit | fern | stich | wahrnehmung |
| Stangenwaffen | 8 | kraft | nah | stich | gewandtheit |
| Armbrust | 8 | – | fern | stich | wahrnehmung |
| Zweihänder | 10 | kraft | nah | schnitt | gewandtheit |

## schulen

- **Herkunft der Zahlen:** 952 D (Chef 11.11., 20:03): Grundwert des Zauberschadens (Heilung: Wille) und des kritischen Treffers je Schule; Mana bleibt Wille
- **Gelesen von:** `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, `tools/sim444/sim.py`

| Eintrag | grundwert | kritisch |
|---|---|---|
| Evokation | verstand | wille |
| Illusion | verstand | wille |
| Beschwörung | verstand | wille |
| Heilmagie | wille | – |
| Schutzmagie | wille | – |

## zauber

- **Regel** (`DESIGN-BRS.md` „4. Heldenstufe und Erfahrung“): Zauber – Schaden wie Waffe mit Grundschaden des Zaubers, Fertigkeit = Schule
- **Herkunft der Zahlen:** N 4: Zauber wie Waffe, Grundwert nach der Schule (schulen, 952 D), Fertigkeit = Schule; Grundschaden, Kosten, Heilung A
- **Gelesen von:** `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, `regeln/kerbe.gd`, `regeln/mars.gd`, `tools/sim444/sim.py`, `tools/sim444/handlungen.py`

- **neu:** 870.3 (870a 3 A, Namen STORY-BRS-KOENNEN.md [870.14.zauber.*]): Zahlen A, gemessen mit 444 Teil 7; 'ab' = Fertigkeitswert der Schule; 'ziele': eins, reihe (vordere oder gewaehlte Reihe), drei (drei Strahlen, je ein Ziel)

| Eintrag | schule | schaden | kosten | art | typ | ab | ziele |
|---|---|---|---|---|---|---|---|
| Funkenpfeil | Evokation | 6 | 4 | zauber | feuer |  |  |
| Glutstrahlen | Evokation | 4 | 6 | zauber | feuer | 25 | drei |
| Flammenfächer | Evokation | 5 | 6 | zauber | feuer | 25 | reihe |
| Glutkugel | Evokation | 8 | 10 | zauber | feuer | 40 | reihe |
| Gleißstrahl | Heilmagie | 5 | 4 | zauber | licht | 10 | eins |

### zauber.Wundsegen

Gelesen in: `regeln/kerbe.gd:645`, `regeln/mars.gd:235`, +3, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schule` | Heilmagie | – | `regeln/brs_held.gd:505`, `regeln/kerbe.gd:905`, +4, Sim. |
| `heilung` | 6 | Heilung = (6 + Wille) x (1 + Heilmagie / 100), wenn Leben unter der Haelfte | `regeln/mars.gd:1793`, Sim. |
| `kosten` | 5 | – | `regeln/kerbe.gd:578`, `regeln/kerbe.gd:643`, +3, Sim. |
| `heilen_unter` | 0,5 | – | `regeln/kerbe.gd:645`, Sim. |
| `je_kampf` | 2 | – | `regeln/mars.gd:653`, `regeln/mars.gd:976`, Sim. |

### zauber.Bannschild

Gelesen in: `regeln/kerbe.gd:643`, `regeln/mars.gd:235`, +1, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schule` | Schutzmagie | – | `regeln/brs_held.gd:505`, `regeln/kerbe.gd:905`, +4, Sim. |
| `ruestung` | 2 | – | `regeln/brs_held.gd:513`, `regeln/brs_held.gd:518`, +11, Sim. |
| `kosten` | 4 | – | `regeln/kerbe.gd:578`, `regeln/kerbe.gd:643`, +3, Sim. |

- **bannschild:** A: einmal je Kampf in Runde 1, Ruestung +2, Abzug mit Schutzmagie als Fertigkeit

### zauber.Arkanpfeil

Gelesen in: `regeln/mars.gd:234`, `regeln/mars.gd:238`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schule` | Evokation | – | `regeln/brs_held.gd:505`, `regeln/kerbe.gd:905`, +4, Sim. |
| `schaden` | 5 | – | `regeln/brs_held.gd:310`, `regeln/brs_held.gd:547`, +15, Sim. |
| `kosten` | 3 | – | `regeln/kerbe.gd:578`, `regeln/kerbe.gd:643`, +3, Sim. |
| `art` | zauber | – | `regeln/brs_held.gd:330`, `regeln/brs_held.gd:342`, +31, Sim. |
| `typ` | – | – | `regeln/kerbe.gd:907`, `regeln/kerbe.gd:915`, +8, Sim. |
| `ab` | 10 | – | `regeln/brs_held.gd:500`, `regeln/brs_held.gd:505`, +2 |
| `ziele` | eins | – | – |

- **arkan:** ohne Schadensart: keine Schwaeche, keine Staerke

### zauber.Arkanhaut

Gelesen in: `regeln/mars.gd:235`, `regeln/mars.gd:239`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schule` | Schutzmagie | – | `regeln/brs_held.gd:505`, `regeln/kerbe.gd:905`, +4, Sim. |
| `ruestung` | 2 | – | `regeln/brs_held.gd:513`, `regeln/brs_held.gd:518`, +11, Sim. |
| `kosten` | 5 | – | `regeln/kerbe.gd:578`, `regeln/kerbe.gd:643`, +3, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:500`, `regeln/brs_held.gd:505`, +2 |

- **arkanhaut:** A: bis Kampfende Ruestung +2 (mit Schutzmagie wie Bannschild), zusammen mit Bannschild

### zauber.Beistand

Gelesen in: `regeln/mars.gd:235`, `regeln/mars.gd:240`, +1, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schule` | Heilmagie | – | `regeln/brs_held.gd:505`, `regeln/kerbe.gd:905`, +4, Sim. |
| `treffer` | 25 | – | `regeln/brs_kampf.gd:160`, `regeln/mars.gd:1657`, +5, Sim. |
| `runden` | 4 | – | `regeln/mars.gd:1632`, Sim. |
| `kosten` | 4 | – | `regeln/kerbe.gd:578`, `regeln/kerbe.gd:643`, +3, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:500`, `regeln/brs_held.gd:505`, +2 |

- **beistand:** A: eigene Trefferchance +25 Prozentpunkte fuer 4 Runden

## handlungen

- **Regel** (`DESIGN-BRS.md` „7. Kampf“): (3) Kampfhandlungen hängen an Fertigkeiten: für alle Kraft schöpfen (einmal je Kampf, Leben zurück)
- **Herkunft der Zahlen:** 870.3 (870a 3 A, DESIGN-BRS.md 7): Kampfhandlungen haengen an Fertigkeiten, frei ab Rang Geselle ('ab' 25 = erste Rangdecke + 1, held rangdecken_kapitel); Kraft schoepfen fuer alle; Namen STORY-BRS-KOENNEN.md [870.14.hand.*]; alle Zahlen A, gemessen mit 444 Teil 7, dann Chef
- **Gelesen von:** `regeln/brs_held.gd`, `regeln/mars.gd`, `tools/sim444/handlungen.py`

### handlungen.Wuchtschlag

Gelesen in: `regeln/mars.gd:220`, `regeln/mars.gd:226`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Zweihänder | – | `regeln/brs_held.gd:335`, `regeln/brs_held.gd:359`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:500`, `regeln/brs_held.gd:505`, +2 |
| `schaden_faktor` | 1,5 | – | `regeln/mars.gd:1655`, `regeln/mars.gd:1657`, +2, Sim. |
| `treffer` | -15 | – | `regeln/mars.gd:1657`, `regeln/mars.gd:1660`, +4, Sim. |

### handlungen.Schädelstoß

Gelesen in: `regeln/mars.gd:221`, `regeln/mars.gd:226`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Stumpfe Waffen | – | `regeln/brs_held.gd:335`, `regeln/brs_held.gd:359`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:500`, `regeln/brs_held.gd:505`, +2 |
| `treffer` | -10 | – | `regeln/mars.gd:1657`, `regeln/mars.gd:1660`, +4, Sim. |
| `betaeubt_chance` | 0,3 | – | `regeln/mars.gd:1664`, Sim. |
| `betaeubt_zuege` | 1 | – | `regeln/mars.gd:1665`, Sim. |

### handlungen.Durchschlag

Gelesen in: `regeln/mars.gd:222`, `regeln/mars.gd:228`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Armbrust | – | `regeln/brs_held.gd:335`, `regeln/brs_held.gd:359`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:500`, `regeln/brs_held.gd:505`, +2 |
| `ruestung_anteil` | 0,5 | – | `regeln/mars.gd:1670`, Sim. |

### handlungen.Zwei auf einmal

Gelesen in: `regeln/mars.gd:222`, `regeln/mars.gd:228`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Wurfwaffen | – | `regeln/brs_held.gd:335`, `regeln/brs_held.gd:359`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:500`, `regeln/brs_held.gd:505`, +2 |
| `wuerfe` | 2 | – | `regeln/mars.gd:1673`, Sim. |
| `schaden_faktor` | 0,6 | – | `regeln/mars.gd:1655`, `regeln/mars.gd:1657`, +2, Sim. |

### handlungen.Kraft schöpfen

Gelesen in: `regeln/mars.gd:220`, `regeln/mars.gd:225`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | – | – | `regeln/brs_held.gd:335`, `regeln/brs_held.gd:359`, +4, Sim. |
| `alle` | ja | – | `regeln/brs_held.gd:500`, `regeln/mars.gd:650`, Sim. |
| `ab` | 0 | – | `regeln/brs_held.gd:500`, `regeln/brs_held.gd:505`, +2 |
| `je_kampf` | 1 | – | `regeln/mars.gd:653`, `regeln/mars.gd:976`, Sim. |
| `heilung_anteil` | 0,25 | – | `regeln/mars.gd:1647`, Sim. |
| `unter` | 0,5 | – | `regeln/mars.gd:1065`, Sim. |

- **kraft:** einmal je Kampf, ganzer Zug: Leben + 25 % des Hoechstwerts, wenn unter der Haelfte

### handlungen.Finte

Gelesen in: `regeln/mars.gd:220`, `regeln/mars.gd:225`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Einhänder | – | `regeln/brs_held.gd:335`, `regeln/brs_held.gd:359`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:500`, `regeln/brs_held.gd:505`, +2 |
| `naechster_treffer` | 30 | – | `regeln/mars.gd:1651`, Sim. |

- **finte:** ganzer Zug ohne Schaden, der naechste Schlag +30 Prozentpunkte

### handlungen.Stich aus dem Hinterhalt

Gelesen in: `regeln/mars.gd:220`, `regeln/mars.gd:225`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Dolche | – | `regeln/brs_held.gd:335`, `regeln/brs_held.gd:359`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:500`, `regeln/brs_held.gd:505`, +2 |
| `schaden_faktor` | 1,5 | – | `regeln/mars.gd:1655`, `regeln/mars.gd:1657`, +2, Sim. |
| `nur_erster` | ja | – | – |

- **hinterhalt:** der erste eigene Schlag im Kampf (oder gegen einen Ueberraschten) x 1,5

### handlungen.Auf Abstand

Gelesen in: `regeln/mars.gd:221`, `regeln/mars.gd:226`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Stangenwaffen | – | `regeln/brs_held.gd:335`, `regeln/brs_held.gd:359`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:500`, `regeln/brs_held.gd:505`, +2 |
| `treffer` | -10 | – | `regeln/mars.gd:1657`, `regeln/mars.gd:1660`, +4, Sim. |
| `gegenstoss_faktor` | 0,5 | – | `regeln/mars.gd:2092`, Sim. |

- **abstand:** Schlag mit -10 Prozentpunkten, dazu Haltung bis zum naechsten Zug: wer den Helden im Nahkampf angreift, laeuft zuerst in die Spitze (Schlag x 0,5)

### handlungen.Griff

Gelesen in: `regeln/mars.gd:221`, `regeln/mars.gd:227`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Faustkampf | – | `regeln/brs_held.gd:335`, `regeln/brs_held.gd:359`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:500`, `regeln/brs_held.gd:505`, +2 |

- **griff:** Ziel kann bis zum naechsten Zug des Helden nicht den Platz wechseln oder fliehen; Schlag x 0,5

### handlungen.Schildwall

Gelesen in: `regeln/mars.gd:221`, `regeln/mars.gd:227`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Schild | – | `regeln/brs_held.gd:335`, `regeln/brs_held.gd:359`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:500`, `regeln/brs_held.gd:505`, +2 |

- **schildwall:** Vorform von Decken (Waechter): eine Runde lang faengt der Schild einen Schlag gegen den Gefaehrten daneben ab (Abwehr mit Schild)

### handlungen.Ruhige Hand

Gelesen in: `regeln/mars.gd:222`, `regeln/mars.gd:227`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Bogen | – | `regeln/brs_held.gd:335`, `regeln/brs_held.gd:359`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:500`, `regeln/brs_held.gd:505`, +2 |
| `naechster_treffer` | 30 | – | `regeln/mars.gd:1651`, Sim. |

- **ruhig:** Vorform von Zielschuss (Scharfschuetze): ganzer Zug, der naechste Schuss +30 Prozentpunkte

### handlungen.Wehrhaltung

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | – | – | `regeln/brs_held.gd:335`, `regeln/brs_held.gd:359`, +4, Sim. |
| `ab` | 0 | – | `regeln/brs_held.gd:500`, `regeln/brs_held.gd:505`, +2 |
| `abwehr` | 15 | Haltung bis zum naechsten Zug: Abwehr +15, eigener Treffer -15 (alte 'Kampfstil Verteidigung'; Homer: nur wenn behalten); 444 Teil 7: ohne Wirkung, darum nicht frei (kein 'alle'), Chef entscheidet | `regeln/brs_held.gd:515`, `regeln/mars.gd:631`, +2, Sim. |
| `treffer` | -15 | – | `regeln/mars.gd:1657`, `regeln/mars.gd:1660`, +4, Sim. |

## ruestungen

- **Herkunft der Zahlen:** A: Ruestungswerte nicht im Nachschlagewerk; Beispiel Modell D rechnet mit 2 und 3
- **Gelesen von:** `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, `skripte/kampfuebung.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schild_wert` | 2 | A: Abzug = Ruestung x (1 + Ruestungsfertigkeit/100) + Schildwert x (1 + Schild/100) | `regeln/brs_held.gd:342`, `regeln/brs_held.gd:361`, +2, Sim. |

| Eintrag | wert | fertigkeit |
|---|---|---|
| keine | 0 | – |
| Leichte Rüstung | 1 | Leichte Rüstung |
| Mittlere Rüstung | 3 | Mittlere Rüstung |
| Schwere Rüstung | 5 | Schwere Rüstung |

## herkuenfte

- **Regel** (`DESIGN-BRS.md` „2. Der Held“): Klosterschüler – Heilmagie, Heilkunde, Kräutersammeln – Heiler, Paladin
- **Herkunft der Zahlen:** Startfertigkeiten N 2; Punkteverteilung, Waffe, Ruestung A (die Herkunft verteilt die Punkte vor, N 2)
- **Gelesen von:** `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, `tools/sim444/sim.py`, `tools/sim444/handlungen.py`

| Eintrag | fertigkeiten | plus | plus_variante | waffe | ruestung | schild | zauber |
|---|---|---|---|---|---|---|---|
| Wachsoldat | Schild, Mittlere Rüstung, Einhänder | kraft 3; zaehigkeit 3 | gewandtheit 1; wille 1; wahrnehmung 1 | Einhänder | Mittlere Rüstung | ja | – |
| Jägerkind | Bogen, Wurfwaffen, Spähen | gewandtheit 3; wahrnehmung 3 | zaehigkeit 2; kraft 1 | Bogen | Leichte Rüstung | nein | – |
| Klosterschüler | Heilmagie, Heilkunde, Kräutersammeln | wille 3; zaehigkeit 1; verstand 2 | kraft 2; zaehigkeit 1 | Stumpfe Waffen | Leichte Rüstung | nein | Wundsegen |
| Kräutersammler | Kräutersammeln, Alchemie, Spähen | verstand 3; wahrnehmung 3 | gewandtheit 2; zaehigkeit 1 | Dolche | Leichte Rüstung | nein | – |
| Herumtreiber | Schleichen, Spähen, Dolche | gewandtheit 4; wahrnehmung 2 | zaehigkeit 2; kraft 1 | Dolche | Leichte Rüstung | nein | – |

### herkuenfte.Zauberlehrling

Gelesen in: `regeln/brs_kampf.gd:20`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeiten` | Evokation, Schutzmagie | – | `regeln/brs_held.gd:215`, `regeln/brs_held.gd:225`, +3, Sim. |
| `waffe` | Stumpfe Waffen | – | `regeln/brs_held.gd:513`, `regeln/brs_held.gd:518`, +5, Sim. |
| `ruestung` | keine | – | `regeln/brs_held.gd:513`, `regeln/brs_held.gd:518`, +6, Sim. |
| `schild` | nein | – | `regeln/brs_held.gd:513`, `regeln/brs_held.gd:519`, +6, Sim. |
| `zauber` | Bannschild, Funkenpfeil | – | `regeln/brs_held.gd:502`, `regeln/brs_held.gd:515`, +4, Sim. |

- **1066:** 1050a A (Chef 12.11., 20:02): Verstand 3, Wille 3 statt Wille 5, Verstand 1

#### herkuenfte.Zauberlehrling.plus

Gelesen in: `regeln/brs_held.gd:117`, `regeln/brs_held.gd:138`, +2, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `verstand` | 3 | – | `regeln/brs_held.gd:197`, `regeln/brs_held.gd:290`, +1, Sim. |
| `wille` | 3 | – | `regeln/brs_held.gd:197`, `regeln/brs_held.gd:270`, +4, Sim. |

#### herkuenfte.Zauberlehrling.plus_variante

Gelesen in: `regeln/brs_held.gd:117`, `regeln/brs_kampf.gd:65`, +1, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `zaehigkeit` | 2 | – | `regeln/brs_held.gd:197`, `regeln/brs_held.gd:269`, +3, Sim. |
| `gewandtheit` | 1 | – | `regeln/brs_held.gd:197`, `regeln/brs_held.gd:290`, +2, Sim. |

### herkuenfte.Schmiedelehrling

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeiten` | Schmieden, Bergbau, Stumpfe Waffen | – | `regeln/brs_held.gd:215`, `regeln/brs_held.gd:225`, +3, Sim. |
| `waffe` | Stumpfe Waffen | – | `regeln/brs_held.gd:513`, `regeln/brs_held.gd:518`, +5, Sim. |
| `ruestung` | Leichte Rüstung | – | `regeln/brs_held.gd:513`, `regeln/brs_held.gd:518`, +6, Sim. |
| `schild` | nein | – | `regeln/brs_held.gd:513`, `regeln/brs_held.gd:519`, +6, Sim. |
| `zauber` | – | – | `regeln/brs_held.gd:502`, `regeln/brs_held.gd:515`, +4, Sim. |

- **959:** 461c (3), DESIGN-BRS 2: Stumpfe Waffen gehoert zur Herkunft

| Eintrag | kraft | zaehigkeit | verstand | gewandtheit |
|---|---|---|---|---|
| plus | 3 | 1 | 2 |  |
| plus_variante |  | 2 |  | 1 |

### herkuenfte.Wanderer

Gelesen in: `regeln/brs_held.gd:19`, `regeln/brs_kampf.gd:51`, +2, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeiten` | Einhänder, Ausweichen | – | `regeln/brs_held.gd:215`, `regeln/brs_held.gd:225`, +3, Sim. |
| `waffe` | Einhänder | – | `regeln/brs_held.gd:513`, `regeln/brs_held.gd:518`, +5, Sim. |
| `ruestung` | Leichte Rüstung | – | `regeln/brs_held.gd:513`, `regeln/brs_held.gd:518`, +6, Sim. |
| `schild` | nein | – | `regeln/brs_held.gd:513`, `regeln/brs_held.gd:519`, +6, Sim. |
| `zauber` | – | – | `regeln/brs_held.gd:502`, `regeln/brs_held.gd:515`, +4, Sim. |

- **wanderer:** A: der Wanderer waehlt selbst; gerechnet ist ein Kampfbau (Schwert, Ausweichen)

#### herkuenfte.Wanderer.plus

Gelesen in: `regeln/brs_held.gd:117`, `regeln/brs_held.gd:138`, +2, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `kraft` | 4 | – | `regeln/brs_held.gd:197`, `regeln/brs_held.gd:290`, +1, Sim. |
| `zaehigkeit` | 2 | – | `regeln/brs_held.gd:197`, `regeln/brs_held.gd:269`, +3, Sim. |

#### herkuenfte.Wanderer.plus_variante

Gelesen in: `regeln/brs_held.gd:117`, `regeln/brs_kampf.gd:65`, +1, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `gewandtheit` | 2 | – | `regeln/brs_held.gd:197`, `regeln/brs_held.gd:290`, +2, Sim. |
| `wahrnehmung` | 1 | – | `regeln/brs_held.gd:197`, `regeln/brs_held.gd:290`, +1, Sim. |

## monster

- **Herkunft der Zahlen:** B 'Werte 2.0' (427, Chef 02.11., 18:54; Krogg, Grimmzahn vorlaeufig bis 427.1); art nah/fern/zauber und Schwaechen A nach B-Spalte 'Angriff' und Hinweis Schwaechen +-50 %
- **Gelesen von:** `regeln/brs.gd`, `tools/sim444/sim.py`, `tools/sim444/handlungen.py`

- **schwaeche:** 870.5 (870a 8 A, LISTE-BESTIARIUM.md): Schwaeche x1,5, Staerke x0,5, immun 0 je Schadensart (schnitt, stich, wucht, feuer, gift, saeure, licht); Waffen tragen ihre Art (Dolche, Speere, Boegen stechen, Schwerter schneiden, Stumpfes und Faust wucht), A
- **denkweise:** 1589.2 (DESIGN-GEGNER.md 2, 4, Tabelle 9; 1589.1 A, Chef 17.11., 22:33): denkweise Instinkt, List, Stur, Plan; rolle nah, fern, rudel, zauber, boss, zwei Rollen in der Reihenfolge des Wechsels (Riesenspinne: Netz, dann Biss); rudel_ab: ab so vielen Stehenden der Art die zweite Rolle (Riesenratte, Tabelle 9 'Nahkampf, zu dritt Rudel', [428.ratte] 'zu dritt dreist'); gelesen von regeln/arena.gd

| Eintrag | denkweise | rolle | rudel_ab | stufe | leben | ruestung | schaden | angriff | abwehr | wachsamkeit | art | gebiet | schwaeche | boss | ueberfall | rudel | umreissen |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Riesenratte | Instinkt | nah, rudel | 3 | 1 | 20 | 1 | 3 | 10 | 5 | 10 | nah | Wald, Höhle | feuer 1,5 |  |  |  |  |
| Kobold | List | rudel |  | 1 | 24 | 1 | 3 | 10 | 5 | 0 | nah | Wald, Tiefer Wald |  |  |  |  |  |
| Riesenegel | Instinkt | nah |  | 1 | 18 | 2 | 3 | 15 | 9 | 0 | nah | Wald, Tiefer Wald | feuer 1,5 |  |  |  |  |
| Wolf | Instinkt | rudel |  | 2 | 25 | 1 | 6 | 15 | 12 | 30 | nah | Wald, Tiefer Wald | feuer 1,5 |  |  |  |  |
| Wildschwein | Instinkt | nah |  | 2 | 29 | 0 | 3 | 10 | 8 | 10 | nah | Wald, Tiefer Wald | stich 1,5; schnitt 0,5 |  |  |  |  |
| Riesen-Hundertfüßer | Instinkt | nah |  | 2 | 22 | 1 | 3 | 15 | 12 | 0 | nah | Wald, Tiefer Wald | wucht 1,5; stich 0,5 |  |  |  |  |
| Goblin | List | nah |  | 2 | 18 | 2 | 5 | 15 | 16 | 10 | nah | Wald, Tiefer Wald, Höhle |  |  |  |  |  |
| Goblin-Späher | List | fern |  | 2 | 22 | 1 | 5 | 15 | 12 | 20 | fern | Wald, Tiefer Wald, Höhle |  |  |  |  |  |
| Skelett | Stur | nah |  | 2 | 36 | 1 | 5 | 15 | 12 | 10 | nah | Wald, Tiefer Wald, Höhle | wucht 1,5; stich 0,5; gift 0 |  |  |  |  |
| Wiedergänger | Stur | nah |  | 2 | 44 | 0 | 3 | 10 | 2 | 0 | nah | Wald, Tiefer Wald, Höhle | feuer 1,5; gift 0 |  |  |  |  |
| Riesenfledermaus | Instinkt | nah |  | 3 | 46 | 1 | 5 | 20 | 17 | 40 | nah | Wald, Tiefer Wald, Höhle | stich 1,5 |  |  |  |  |
| Goblin-Schamane | List | zauber |  | 3 | 29 | 1 | 4 | 15 | 15 | 50 | zauber | Tiefer Wald, Höhle | stich 1,5; feuer 0,5 |  |  |  |  |
| Riesenspinne | Instinkt | fern, nah |  | 4 | 43 | 2 | 7 | 25 | 24 | 40 | nah | Tiefer Wald, Höhle | feuer 1,5; gift 0,5 |  |  |  |  |
| Grabhund | Stur | nah |  | 4 | 37 | 1 | 6 | 25 | 20 | 40 | nah | Tiefer Wald, Höhle | licht 1,5; gift 0 |  |  |  |  |
| Säureschnecke | Stur | nah |  | 5 | 44 | 0 | 5 | 30 | 17 | 10 | nah | Höhle | feuer 1,5; saeure 0 |  |  |  |  |
| Krogg | Plan | boss |  | 4 | 55 | 2 | 7 | 20 | 28 | 60 | nah | Höhle |  | ja | ja |  |  |
| Grimmzahn | Plan | boss |  | 5 | 55 | 2 | 7 | 22 | 29 | 80 | nah | Tiefer Wald |  | ja |  | Leibwache | ja |

### monster.Grak

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `denkweise` | Plan | – | – |
| `rolle` | boss | – | – |
| `stufe` | 6 | – | `regeln/brs.gd:60`, `regeln/brs.gd:118`, +10, Sim. |
| `leben` | 60 | 870c 1 A (Vorentscheid Sokrates 10.11.): 75 -> 60, Wachsoldat Stufe 6 ohne Ring etwa 85 % im echten Kampf (ruft hoechstens einen Goblin) | `regeln/brs.gd:55`, Sim. |
| `ruestung` | 2 | – | Sim. |
| `schaden` | 7 | – | `regeln/brs.gd:54`, `regeln/brs.gd:118`, Sim. |
| `angriff` | 25 | – | `regeln/brs.gd:53`, `regeln/brs.gd:118`, Sim. |
| `abwehr` | 38 | – | Sim. |
| `wachsamkeit` | 90 | – | – |
| `art` | nah | – | `regeln/brs.gd:37`, Sim. |
| `gebiet` | Höhle | – | `regeln/brs.gd:161` |
| `boss` | ja | – | `regeln/brs.gd:50`, `regeln/brs.gd:61`, +2, Sim. |

## arena

- **Herkunft der Zahlen:** 1589.2 (DESIGN-GEGNER.md 1, 1a, 3; regeln/arena.gd): Punkte in Metern aus den Stellplaetzen (kampfort.gd _stand); Umriss als Kreis und Reichweite des Nahangriffs aus figur.gd (348.7: HERO_R 0,3, HERO_REACH 0,75; body_r: Vierbeiner 0,45 m wie der Wolf, 1,1 m lang); Umriss und Reichweite je Art fehlen (Frage 1589.2), bis dahin Mensch und Vierbeiner, Gegner ohne eigene Reichweite
- **Gelesen von:** `regeln/arena.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `umriss_mensch` | 0,3 | – | `regeln/arena.gd:71`, `regeln/kerbe.gd:183` |
| `umriss_vierbeiner` | 0,45 | – | `regeln/arena.gd:70`, `regeln/kerbe.gd:183` |
| `reichweite_mensch` | 0,75 | – | `regeln/arena.gd:157`, `regeln/arena.gd:187`, +1 |
| `schussweite` | – | Grenze fern/weit in Metern; ohne Quelle null (Frage 1589.2): dann ist in der Arena keiner weit | – |
| `traegheit_m` | 1 | Abschnitt 3 'deutlich besser', Zahlen aus Jerrys Ergaenzung (4) im Regelblatt: 1 m naeher oder ein Viertel weniger Leben; nur Schwelle fuer den Wechsel, 'gleicher Abstand' (Instinkt) heisst gleich (Spanne ohne Quelle, Frage 1589.2) | `regeln/arena.gd:315` |
| `traegheit_leben` | 0,25 | – | `regeln/arena.gd:318` |
| `fern_nah_ungunst` | -25 | 1a: Fernwaffe, waehrend ein Gegner nah steht; Vorschlag die uebliche Ungunst, Endwert 1589.6 (444) | `regeln/arena.gd:344` |
| `rudel_besiegt` | 0,5 | – | `regeln/arena.gd:360` |
| `allein_leben` | 0,25 | – | `regeln/arena.gd:366` |
| `schritt_m` | 0,69 | 2170 Stufe 1: godot/tests/abstand_2170.gd mit Kaufmodellen, Ausgabe tools/sim444/abstand_2170_mess.txt (01.12.), GANG held:FIGHTER:longsword „schritt“ (Weg je Gehschleife / 2). Als Regel offen: Frage 2170 (Schrittlänge) | `regeln/arena.gd:201` |
| `kerbe_weg_schritte` | 3 | 2170 Stufe 2: Schritte je Kerbe für den Weg (Kerbensystem an), jede Kerbe außer einer (Rechnung Stufe 1); Name nach LISTE-GLOSSAR.md (Kerbe, nicht Glut) | `regeln/arena.gd:111` |
| `reichweite_wert` | treffer | 2170 Stufe 2: welcher Wert aus reichweite_je_angriff als Reichweite gilt, treffer (Spitze im Trefferbild) oder stand (Stand im Spiel beim Aufschlag); fehlt er, gilt der andere. OFFEN, Frage 2170 (f); Film in beiden Fassungen | `regeln/arena.gd:93` |
| `reichweite_art_offen` | Grabhund, Riesen-Hundertfüßer, Riesenegel, Riesenfledermaus, Riesenspinne, Wiedergänger:hemd, Wiedergänger:kette, Wiedergänger:lumpen, Wildschwein | – | – |

- **umriss_gemessen:** 1589.4 (Sokrates 24.11., 20:47 zu F2 und 21:08): Wege rechnen mit figur.gd umriss_r = halbe Diagonale des Kastens der Netze in Ruhe am Boden (footprint; der Kasten liegt ganz im Kreis), am Modell gemessen 24.11. mit Kaufmodellen (Messweg: Probekampf je Art, footprint nach 20 Bildern; Kasten Breite x Laenge in m: Wolf 0,92x1,98, Grimmzahn 1,62x3,46, Riesenratte 0,60x1,70, Keiler 0,67x1,54, Hundertfuesser 0,91x1,35, Spinne 2,20x1,25, Fledermaus 1,68x0,60, Egel 0,66x0,90, Saeureschnecke 0,80x2,68, Goblin 0,98x1,69, Spaeher 1,13x0,95, Schamane 1,02x0,95, Kobold 0,97x1,74, Skelett 1,12x0,60, Wiedergaenger 0,95x0,95, Grabhund 0,87x2,11, Krogg 3,65x1,41, Grak 2,44x1,50). Halbmesser: Wolf 1,09, Grimmzahn 1,91, Riesenratte 0,90, Keiler 0,84, Hundertfuesser 0,81, Spinne 1,27, Fledermaus 0,89, Egel 0,56, Saeureschnecke 1,40, Goblin 0,98, Spaeher 0,74, Schamane 0,70, Kobold 1,00, Skelett 0,64, Wiedergaenger 0,67, Grabhund 1,14, Krogg 1,96, Grak 1,43; Held und Soeldner 0,3 (HERO_R). Die Zahlen oben (Mensch, Vierbeiner) nutzen bis Stufe 4 nur die Regeln der Stufe 1 (Abstand, Versperren)
- **flucht:** Abschnitt 6: Rudel ohne Anfuehrer ab diesem Anteil Besiegter; Goblin oder Kobold allein unter diesem Anteil Leben

| Eintrag | schnell | normal | langsam | held:FIGHTER:longsword | soeldner:CLERIC:quarterstaff | Riesenratte | held:WIZARD:quarterstaff | soeldner:ROGUE:shortbow | held:ROGUE:shortbow | soeldner:WIZARD:quarterstaff | held:CLERIC:quarterstaff | soeldner:FIGHTER:longsword | held:ROGUE:dagger | Wolf | Grimmzahn | Riesenspinne | Goblin | Goblin-Späher | Kobold | Goblin-Schamane | Wildschwein | Riesen-Hundertfüßer | Riesenegel | Säureschnecke | Riesenfledermaus | Skelett:schwert | Skelett:schild | Skelett:speer | Wiedergänger:lumpen | Wiedergänger:hemd | Wiedergänger:kette | Grabhund | Krogg | Grak | Skelett | Wiedergänger | shortbow | goblin_archer | giant_spider_netz | goblin_shaman | Funkenpfeil | Arkanpfeil |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| weg_je_zug_schritte | 6 | 3 | 0 |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| kapsel_je_art |  |  |  | r 0,3; laenge 0; achse kreis; vorn 0,3 | r 0,3; laenge 0; achse kreis; vorn 0,3 | r 0,3; laenge 1,1; achse laengs; vorn 0,69 | r 0,3; laenge 0; achse kreis; vorn 0,3 | r 0,3; laenge 0; achse kreis; vorn 0,3 | r 0,3; laenge 0; achse kreis; vorn 0,3 | r 0,3; laenge 0; achse kreis; vorn 0,3 | r 0,3; laenge 0; achse kreis; vorn 0,3 | r 0,3; laenge 0; achse kreis; vorn 0,3 | r 0,3; laenge 0; achse kreis; vorn 0,3 | r 0,46; laenge 1,06; achse laengs; vorn 1,19 | r 0,81; laenge 1,85; achse laengs; vorn 2,08 | r 0,63; laenge 0,95; achse quer; vorn 0,63 | r 0,24; laenge 0,04; achse laengs; vorn 0,36 | r 0,24; laenge 0,04; achse laengs; vorn 0,35 | r 0,24; laenge 0,05; achse laengs; vorn 0,37 | r 0,23; laenge 0,03; achse laengs; vorn 0,33 | r 0,34; laenge 0,86; achse laengs; vorn 0,77 | r 0,46; laenge 0,44; achse laengs; vorn 0,67 | r 0,33; laenge 0,24; achse laengs; vorn 0,45 | r 0,4; laenge 1,89; achse laengs; vorn 1,34 | r 0,3; laenge 1,08; achse quer; vorn 0,31 | r 0,24; laenge 0,11; achse quer; vorn 0,24 | r 0,24; laenge 0,11; achse quer; vorn 0,23 | r 0,25; laenge 0,11; achse quer; vorn 0,24 | r 0,24; laenge 0,39; achse quer; vorn 0,1 | r 0,23; laenge 0,38; achse quer; vorn 0,1 | r 0,23; laenge 0,37; achse quer; vorn 0,1 | r 0,43; laenge 1,24; achse laengs; vorn 1,05 | r 0,32; laenge 0,01; achse quer; vorn 0,36 | r 0,27; laenge 0,05; achse laengs; vorn 0,33 |  |  |  |  |  |  |  |  |
| reichweite_art |  |  |  |  |  | 0,06 |  |  |  |  |  |  |  | 0,39 | 0,65 | 0,15 | 1,03 | – | 0,89 | 0,3 | -0,05 | -1,07 | -0,04 | 0,39 | -0,11 |  |  |  |  |  |  | -0,04 | 2,11 | 1,55 | 1,38 | 0,61 |  |  |  |  |  |  |
| reichweite_art_quelle |  |  |  |  |  | Biss Trefferbild |  |  |  |  |  |  |  | Biss Trefferbild | Biss Trefferbild | Biss Stand beim Aufschlag (keine Kopfknochen) | Hieb Trefferbild | kein Nahangriff | Hieb Trefferbild | Hieb Trefferbild | Hauer Trefferbild | Biss Trefferbild | Biss Stand beim Aufschlag (keine Kopfknochen) | Biss Trefferbild | Biss Trefferbild |  |  |  |  |  |  | Biss Trefferbild | Hieb Trefferbild | Hieb Trefferbild | Median der Kits schild, schwert, speer (Hieb Trefferbild) | Median der Kits hemd, kette, lumpen (Hieb Trefferbild) |  |  |  |  |  |  |
| gang_je_art |  |  |  | gehen 2,13; rennen 4,27 | gehen 2,13; rennen 4,27 | gehen 1,39; rennen 3,56 | gehen 2,13; rennen 4,27 | gehen 2,13; rennen 4,27 | gehen 2,13; rennen 4,27 | gehen 2,13; rennen 4,27 | gehen 2,13; rennen 4,27 | gehen 2,13; rennen 4,27 | gehen 2,13; rennen 4,27 | gehen 1,31; rennen 5,36 | gehen 2,29; rennen 9,39 | gehen 1,46; rennen 2,2 | gehen 1,85; rennen 0 | gehen 1,4; rennen 0 | gehen 1,37; rennen 0 | gehen 1,7; rennen 0 | gehen 1,04; rennen 1,69 | gehen 0,8; rennen 2 | gehen 0,6; rennen 0,96 | gehen 0,6; rennen 0,84 | gehen 1,4; rennen 0 | gehen 1,64; rennen 4,74 | gehen 1,6; rennen 4,63 | gehen 1,67; rennen 4,83 | gehen 0,88; rennen 4,21 | gehen 0,85; rennen 4,07 | gehen 0,82; rennen 3,95 | gehen 0,98; rennen 4,52 | gehen 1,6; rennen 8,77 | gehen 1,37; rennen 7,52 |  |  |  |  |  |  |  |  |
| startabstand |  |  |  |  |  | 2,58 |  |  |  |  |  |  |  | 2,25 | 1,42 | 2,4 | 3,25 | 3,28 | 3,11 | 3,25 | 2,75 | 2,84 | 2,27 | 1,38 | 3,04 |  |  |  |  |  |  | 2,56 | 3,15 | 3,18 | 3,36 | 2,72 |  |  |  |  |  |  |
| schussweite_je |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  | – | – | – | – | – | – |

### arena.reichweite_je_angriff

Gelesen in: `regeln/arena.gd:96`

#### arena.reichweite_je_angriff.held:FIGHTER:longsword

| Eintrag | treffer | weiteste |
|---|---|---|
| Hieb | 0,87 | 0,94 |
| Stich | 1,07 | 1,07 |
| SS_SwordAttack1 | 0,92 | 1,14 |
| SS_SwordAttack2 | 1,02 | 1,21 |
| SS_SwordAttack3 | -0,13 | 0,92 |

#### arena.reichweite_je_angriff.soeldner:CLERIC:quarterstaff

| Eintrag | treffer | weiteste |
|---|---|---|
| Hieb | 0,62 | 0,9 |
| Stich | 0,36 | 0,95 |
| SS_SwordAttack1 | 0,58 | 1,27 |
| SS_SwordAttack2 | 0,44 | 1,4 |
| SS_SwordAttack3 | 0,08 | 1,02 |

#### arena.reichweite_je_angriff.Riesenratte

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Biss | 0,06 | 0,06 | 0,11 |
| Sprungbiss | 0,09 | 0,09 | 0,14 |

#### arena.reichweite_je_angriff.held:WIZARD:quarterstaff

| Eintrag | treffer | weiteste |
|---|---|---|
| Hieb | 0,62 | 0,9 |
| Stich | 0,36 | 0,95 |
| SS_SwordAttack1 | 0,58 | 1,27 |
| SS_SwordAttack2 | 0,44 | 1,4 |
| SS_SwordAttack3 | 0,08 | 1,02 |

#### arena.reichweite_je_angriff.soeldner:ROGUE:shortbow

| Eintrag | treffer | weiteste |
|---|---|---|
| Hieb | -0,22 | -0,03 |
| Stich | -0,08 | -0,03 |
| SS_SwordAttack1 | 0,34 | 0,66 |
| SS_SwordAttack2 | 0,32 | 0,73 |
| SS_SwordAttack3 | 0,36 | 0,67 |

#### arena.reichweite_je_angriff.held:ROGUE:shortbow

| Eintrag | treffer | weiteste |
|---|---|---|
| Hieb | -0,22 | -0,03 |
| Stich | -0,08 | -0,03 |
| SS_SwordAttack1 | 0,34 | 0,66 |
| SS_SwordAttack2 | 0,32 | 0,73 |
| SS_SwordAttack3 | 0,36 | 0,67 |

#### arena.reichweite_je_angriff.soeldner:WIZARD:quarterstaff

| Eintrag | treffer | weiteste |
|---|---|---|
| Hieb | 0,62 | 0,9 |
| Stich | 0,36 | 0,95 |
| SS_SwordAttack1 | 0,58 | 1,27 |
| SS_SwordAttack2 | 0,44 | 1,4 |
| SS_SwordAttack3 | 0,08 | 1,02 |

#### arena.reichweite_je_angriff.held:CLERIC:quarterstaff

| Eintrag | treffer | weiteste |
|---|---|---|
| Hieb | 0,62 | 0,9 |
| Stich | 0,36 | 0,95 |
| SS_SwordAttack1 | 0,58 | 1,27 |
| SS_SwordAttack2 | 0,44 | 1,4 |
| SS_SwordAttack3 | 0,08 | 1,02 |

#### arena.reichweite_je_angriff.soeldner:FIGHTER:longsword

| Eintrag | treffer | weiteste |
|---|---|---|
| Hieb | 0,87 | 0,94 |
| Stich | 1,07 | 1,07 |
| SS_SwordAttack1 | 0,92 | 1,14 |
| SS_SwordAttack2 | 1,02 | 1,21 |
| SS_SwordAttack3 | -0,13 | 0,92 |

#### arena.reichweite_je_angriff.held:ROGUE:dagger

| Eintrag | treffer | weiteste |
|---|---|---|
| Hieb | 0,55 | 0,55 |
| Stich | 0,63 | 0,63 |
| SS_SwordAttack1 | 0,54 | 0,73 |
| SS_SwordAttack2 | 0,62 | 0,8 |
| SS_SwordAttack3 | -0,13 | 0,5 |

#### arena.reichweite_je_angriff.Wolf

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Biss | 0,39 | 0,4 | 0,3 |

#### arena.reichweite_je_angriff.Grimmzahn

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Biss | 0,65 | 0,67 | 0,48 |

#### arena.reichweite_je_angriff.Riesenspinne

| Eintrag | stand |
|---|---|
| Biss | 0,15 |
| Sprungbiss | 0,18 |
| Bisskette | 0,16 |

#### arena.reichweite_je_angriff.Goblin

Gelesen in: `regeln/arena.gd:25`, `regeln/arena.gd:363`

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Hieb | 1,03 | 1,17 | 0,32 |

#### arena.reichweite_je_angriff.Kobold

Gelesen in: `regeln/arena.gd:25`

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Hieb | 0,89 | 1,19 | 0,24 |

#### arena.reichweite_je_angriff.Goblin-Schamane

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Hieb | 0,3 | 0,49 | -0,21 |

#### arena.reichweite_je_angriff.Wildschwein

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Hauer | -0,05 | -0,05 | -0,08 |

#### arena.reichweite_je_angriff.Riesen-Hundertfüßer

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Biss | -1,07 | 0,01 | -0,28 |

#### arena.reichweite_je_angriff.Riesenegel

| Eintrag | stand |
|---|---|
| Biss | -0,04 |

#### arena.reichweite_je_angriff.Säureschnecke

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Biss | 0,39 | 0,43 | 0,45 |

#### arena.reichweite_je_angriff.Riesenfledermaus

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Biss | -0,11 | -0,09 | 0,47 |

#### arena.reichweite_je_angriff.Skelett:schwert

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Hieb | 1,38 | 1,39 | 1,29 |

#### arena.reichweite_je_angriff.Skelett:schild

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Hieb | 1,35 | 1,35 | 1,25 |

#### arena.reichweite_je_angriff.Skelett:speer

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Hieb | 1,49 | 1,5 | 1,38 |

#### arena.reichweite_je_angriff.Wiedergänger:lumpen

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Hieb | 0,64 | 1,44 | 1,57 |

#### arena.reichweite_je_angriff.Wiedergänger:hemd

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Hieb | 0,61 | 1,39 | 1,5 |

#### arena.reichweite_je_angriff.Wiedergänger:kette

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Hieb | 0,59 | 1,35 | 1,45 |

#### arena.reichweite_je_angriff.Grabhund

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Biss | -0,04 | -0,01 | 0,17 |
| Sprungbiss |  | -0,09 |  |

#### arena.reichweite_je_angriff.Krogg

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Hieb | 2,11 | 2,11 | 1,86 |

#### arena.reichweite_je_angriff.Grak

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Hieb | 1,55 | 1,55 | 1,23 |

## merkmale

- **Herkunft der Zahlen:** 427.1 (Jerry 02.11.): aus dem alten Spiel umgerechnet (core Packs.kt, Battle.kt, Monsters.kt), A; 1 Punkt W20 = 5 % = 10 Punkte Angriff (trefferchance_je_punkt 0,5)
- **Gelesen von:** `regeln/brs.gd`, `regeln/brs_kampf.gd`, `regeln/kerbe.gd`, `regeln/lohn.gd`, `regeln/mars.gd`, `tools/sim444/sim.py`, `tools/sim444/handlungen.py`

### merkmale.exemplar

Herkunft: 1488 (1411b A, Chef 16.11., 20:59; Werte wie Rechnung 1411.1, merkmale_1411.py): je Exemplar hoechstens ein Merkmal, Bosse fest, Säureschnecke ohne; klein (geringer Schaden) nur das Leben der Tiermerkmale (Annahme 1488)

Gelesen in: `regeln/mars.gd:611`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `gewoehnlich` | 0,5 | – | `regeln/mars.gd:623`, Sim. |

#### merkmale.exemplar.gruppen

Gelesen in: `regeln/mars.gd:616`, Sim.

#### merkmale.exemplar.gruppen.tier

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arten` | Wolf, Jungwolf, Wildschwein, Riesen-Hundertfüßer, Riesenspinne, Riesenegel | – | `regeln/kerbe.gd:528`, `regeln/mars.gd:617`, Sim. |

| Eintrag | jung | alt | kräftig | angeschlagen |
|---|---|---|---|---|
| merkmale | leben 0,85; angriff 0,9; abwehr 1,1 | leben 0,9; angriff 0,9 | leben 1,15; schaden 1,15 | leben 0,7 |

#### merkmale.exemplar.gruppen.klein

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arten` | Riesenratte, Riesenfledermaus | – | `regeln/kerbe.gd:528`, `regeln/mars.gd:617`, Sim. |

| Eintrag | jung | alt | kräftig | angeschlagen |
|---|---|---|---|---|
| merkmale | leben 0,85 | leben 0,9 | leben 1,15 | leben 0,7 |

#### merkmale.exemplar.gruppen.waffe

Gelesen in: `regeln/brs_kampf.gd:86`, `regeln/brs_kampf.gd:88`, +3, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arten` | Skelett, Wiedergänger, Grabhund, Goblin, Goblin-Späher, Goblin-Schamane, Kobold | – | `regeln/kerbe.gd:528`, `regeln/mars.gd:617`, Sim. |

| Eintrag | rostige Waffe | gute Waffe | brüchig | zäh |
|---|---|---|---|---|
| merkmale | schaden 0,75 | schaden 1,2 | leben 0,8 | leben 1,2 |

### merkmale.rudel

Gelesen in: `regeln/brs.gd:44`, `regeln/brs.gd:51`, +10, Sim.

- **info:** A: Begleiter stehen hinter dem Anfuehrer, jeder greift je Runde nach ihm mit 'chance' an, nicht angreifbar (angreifbar: false; Jungwolf im Spiel angreifbar), fliehen, wenn er faellt (wie im alten Spiel). Angriff = Anfuehrer + angriff_verschiebung, Schaden = Anfuehrer x schaden_anteil

#### merkmale.rudel.Leibwache

Herkunft: Packs.kt guard: 2 Woelfe, 55 %, -1 auf W20, 1W4 gegen 2W6+1 des Leitwolfs

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `anzahl` | 2 | – | Sim. |
| `chance` | 0,55 | – | `regeln/brs.gd:56`, `regeln/brs_kampf.gd:160`, +2, Sim. |
| `angriff_verschiebung` | -10 | – | `regeln/brs.gd:53`, Sim. |
| `schaden_anteil` | 0,31 | – | `regeln/brs.gd:54`, `regeln/mars.gd:1892`, Sim. |
| `koerper` | Wolf | – | `regeln/brs.gd:48`, `regeln/kerbe.gd:171`, +2 |
| `leben_anteil` | 1 | – | `regeln/brs.gd:55` |
| `angreifbar` | nein | – | `regeln/brs.gd:57`, `regeln/mars.gd:394` |
| `erfahrung_anteil` | 0,25 | vorlaeufig (870.5): wie alt Packs.kt xpShare 0,25 je Wolf der Leibwache; Werte-Vorlage an den Chef vor B1 | `regeln/lohn.gd:48` |

#### merkmale.rudel.Jungwolf

Herkunft: A (870.3): Packs.kt cubs, 399.2a: 1-2 Jungwoelfe hinter dem Wolf, 50 %, -1 auf W20, 1W3 gegen 2W4+2 des Wolfs, halbe Leben; im Spiel angreifbar; seit 870c 3 A rechnet die Simulation sie als Monster 'Rudel' (Wolf mit 1-2 Jungwoelfen, nicht angreifbar, fliehen mit ihm); Werte bleiben: Wanderer Stufe 1 gegen das Rudel im echten Kampf 69 % (Ziel etwa 70)

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `anzahl` | 1, 2 | – | Sim. |
| `chance` | 0,5 | – | `regeln/brs.gd:56`, `regeln/brs_kampf.gd:160`, +2, Sim. |
| `angriff_verschiebung` | -10 | – | `regeln/brs.gd:53`, Sim. |
| `schaden_anteil` | 0,29 | – | `regeln/brs.gd:54`, `regeln/mars.gd:1892`, Sim. |
| `koerper` | Wolf | – | `regeln/brs.gd:48`, `regeln/kerbe.gd:171`, +2 |
| `leben_anteil` | 0,5 | – | `regeln/brs.gd:55` |
| `angreifbar` | ja | – | `regeln/brs.gd:57`, `regeln/mars.gd:394` |
| `erfahrung_anteil` | 0,3 | vorlaeufig (870.5): wie alt Packs.kt xpShare 0,3 je Jungwolf; Werte-Vorlage an den Chef vor B1 | `regeln/lohn.gd:48` |

### merkmale.umreissen

Herkunft: Monsters.kt KNOCKDOWN: bei Treffer Rettungswurf Staerke 11 (etwa die Haelfte), sonst liegt der Held, sein naechster Angriff mit Nachteil

Gelesen in: `regeln/brs.gd:52`, `regeln/brs_kampf.gd:35`, +3, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `chance_bei_treffer` | 0,5 | – | `regeln/kerbe.gd:1190`, Sim. |
| `naechster_angriff_treffer` | -25 | – | `regeln/brs_kampf.gd:35`, `regeln/kerbe.gd:920`, Sim. |

### merkmale.ueberfall

Herkunft: Monsters.kt SURPRISE_ATTACK, Battle.kt: erster Treffer +2W6 (zu 2W8+2 also x1,6) und betaeubt (Konstitution 12, etwa die Haelfte) fuer einen Zug; Sokrates 02.11., 19:0x: Held beginnt im Nachteil (Gegner zuerst); Morwens Rauch (D4.1): der erste Hieb geht fehl

Gelesen in: `regeln/kerbe.gd:328`, `regeln/kerbe.gd:343`, +3, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `gegner_zuerst` | ja | – | `regeln/kerbe.gd:360`, `regeln/mars.gd:541`, Sim. |
| `erster_treffer_faktor` | 1,6 | – | `regeln/kerbe.gd:1184`, `regeln/mars.gd:2915`, Sim. |
| `betaeubt_chance` | 0,5 | – | `regeln/kerbe.gd:1186`, `regeln/mars.gd:1664`, Sim. |
| `betaeubt_zuege` | 1 | – | `regeln/kerbe.gd:1187`, `regeln/mars.gd:1665`, Sim. |

## wirtschaft

- **Regel** (`DESIGN-BRS.md` „8. Die Welt“): Tiere beruhigen: Ein feindliches Tier lässt sich vor dem Kampf beruhigen
- **Regel** (`DESIGN-BRS.md` „10. Herstellen und Sammeln“): Fleisch, Fell, Knochen, Sehnen, Zähne – erlegte Tiere – Jagd (Zerlegen nach dem Sieg; ohne Jagd weniger und schlechtere Teile, nie nichts)
- **Regel** (`DESIGN-BRS.md` „11. Ausrüstung: Seltenheit, Abnutzung und Reparatur“): Ausrüstung hat einen Zustand: Makellos (neu gekauft, frisch hergestellt oder voll repariert), Benutzt, Beschädigt, Defekt (Vorschlag Chef 31.10., 21:5x).
- **Herkunft der Zahlen:** Stufe 3 (447.3): N 8 Tiere beruhigen, N 10 Zerlegen, N 11 Abnutzung und Reparatur; Gold, Beute, Preise, Startausruestung aus der alten Fassung (Monsters.kt, Items.kt, Rules.kt; Katalog 458 'alt'); alles Uebrige A
- **Gelesen von:** `regeln/tabellen.gd`, `skripte/spiel.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `punkte_variante` | ja | gerechnet mit 21 Punkten (Entscheidung 77), also den Herkuenften mit plus_variante | Sim. |
| `startgold` | 20 | alt: 15 bis 25 Gold, 1 bis 3 Heiltraenke je Klasse; hier Mittel | `skripte/spiel.gd:1760`, Sim. |
| `start_heiltraenke` | 2 | – | `skripte/spiel.gd:1761`, Sim. |
| `verkauf_anteil` | 0,5 | alt: Haendler zahlt den halben Ladenpreis (Game.kt sellPrice) | Sim. |
| `dorf_alle_kaempfe` | 8 | A: der Held geht alle 8 Kaempfe ins Dorf, frueher, sobald ein Stueck 'Beschaedigt' ist (Warnung, N 11); dort verkaufen, reparieren, Traenke kaufen | Sim. |

### wirtschaft.preise

Herkunft: Ladenpreise alt (Katalog 458 'alt'); Teile ohne alten Preis A; Verband 1037 A

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Heiltrank` | 25 | – | Sim. |
| `Großer Heiltrank` | 75 | – | Sim. |
| `Verband` | 8 | – | Sim. |
| `Alchemistenfeuer` | 30 | – | Sim. |
| `Weihwasser` | 25 | – | – |
| `Fleisch` | 6 | – | Sim. |
| `Wolfsfell` | 24 | – | – |
| `Hauer` | 20 | – | – |
| `Spinnendrüse` | 30 | – | – |
| `Fledermausflügel` | 16 | – | – |
| `Fell klein` | 8 | – | – |
| `Zähne` | 10 | – | – |
| `Schwarte` | 12 | – | – |
| `Giftdrüse` | 20 | – | – |
| `Panzerplatten` | 10 | – | – |
| `Spinnseide` | 20 | – | – |
| `Knochen` | 4 | – | – |
| `Säure` | 20 | – | – |

### wirtschaft.beute

Herkunft: alt Monsters.kt: Gold als Wuerfel (min, max), Beute mit Chance; Tierteile (Fleisch, Fell, Hauer, Druese, Fluegel) nur noch ueber Zerlegen

Gelesen in: `regeln/tabellen.gd:32`, `regeln/tabellen.gd:44`, Sim.

| Eintrag | gold | dinge |
|---|---|---|
| Riesenratte | 1, 4 | (Heiltrank, 0,08) |
| Kobold | 2, 8 | (Heiltrank, 0,12), (Alchemistenfeuer, 0,04) |
| Riesenegel | 1, 3 | (Heiltrank, 0,06) |
| Wolf | 1, 6 | (Heiltrank, 0,12) |
| Wildschwein | 1, 3 | (Heiltrank, 0,08) |
| Riesen-Hundertfüßer | 1, 3 | (Heiltrank, 0,1) |
| Goblin | 2, 12 | (Heiltrank, 0,15), (Alchemistenfeuer, 0,06) |
| Goblin-Späher | 2, 16 | (Heiltrank, 0,15), (Alchemistenfeuer, 0,05) |
| Skelett | 1, 8 | (Heiltrank, 0,08), (Weihwasser, 0,04) |
| Wiedergänger | 1, 6 | (Heiltrank, 0,1), (Weihwasser, 0,06) |
| Riesenfledermaus | 1, 4 | (Heiltrank, 0,1) |
| Goblin-Schamane | 3, 18 | (Heiltrank, 0,25), (Großer Heiltrank, 0,06) |
| Riesenspinne | 2, 20 | (Großer Heiltrank, 0,15) |
| Grabhund | 2, 16 | (Großer Heiltrank, 0,15), (Weihwasser, 0,06) |
| Säureschnecke | 3, 30 | (Großer Heiltrank, 0,2) |

### wirtschaft.zerlegen

Herkunft: N 10, Teile nach Bestiarium 'Zerlegen (Vorschlag)'; Formel A: das erste Teil immer ('nie nichts'), jedes weitere mit Chance = Ausbeute; Erloes x Ausbeute (Guete); Ausbeute = min + (1 - min) x Jagd / jagd_voll

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ausbeute_min` | 0,4 | – | Sim. |
| `jagd_voll` | 49 | – | Sim. |

| Eintrag | Riesenratte | Wolf | Wildschwein | Riesen-Hundertfüßer | Riesenspinne | Riesenfledermaus | Skelett | Säureschnecke |
|---|---|---|---|---|---|---|---|---|
| teile | Fleisch, Fell klein | Fleisch, Wolfsfell, Zähne | Fleisch, Schwarte, Hauer | Giftdrüse, Panzerplatten | Spinnendrüse, Spinnseide | Fledermausflügel | Knochen | Säure |

### wirtschaft.tiere_beruhigen

Herkunft: N 8 und Entscheidung 58: vor dem Kampf, gelingt es, dreht das Tier ab, Erfahrung wie fuer einen Sieg; je hoeher der Rang, desto staerkere Tiere; misslingt es, schlaegt das Tier zuerst. Chance wie alle Proben ohne Grundwert (proben tiere_beruhigen_basis, 1084, 1051 A; vorher 50 + 0,5 je Punkt gegen die Wachsamkeit des Tiers)

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arten` | Riesenratte, Wolf, Wildschwein, Riesenfledermaus | – | Sim. |
| `rang_bis_tierstufe` | (24, 2), (49, 4) | Anfaenger (bis 24) beruhigt Tiere bis Stufe 2, Geselle (bis 49) bis Stufe 4 | Sim. |

### wirtschaft.abnutzung

Herkunft: N 11: Zustaende Makellos, Benutzt, Beschaedigt, Defekt; Leistung sinkt; defekt wirkt nicht; gegen viel schwaechere Gegner kaum Abnutzung. Zahlen A

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `waffe_je_treffer` | 1 | Zustandspunkte (von 100) je eigenem Treffer (Waffe), je erlittenem Treffer (Ruestung, Schild), je Abwehr mit dem Schild | Sim. |
| `ruestung_je_treffer` | 1 | – | Sim. |
| `schild_je_abwehr` | 1 | – | Sim. |
| `faktor_teiler` | 5 | x (1 + (Gegnerstufe - Heldenstufe) / 5), 0,05 bis 1,5 | Sim. |
| `faktor_min` | 0,05 | – | Sim. |
| `faktor_max` | 1,5 | – | Sim. |

| Eintrag | Makellos | Benutzt | Beschädigt | Defekt |
|---|---|---|---|---|
| zustand_ab | 90 | 50 | 1 | 0 |
| leistung | 1 | 0,95 | 0,75 | 0 |

### wirtschaft.reparatur

Herkunft: N 11: beim Handwerker gegen Gold (Ruf nicht gerechnet), selbst mit Material und Rang; Zahlen A

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `handwerker_anteil` | 0,5 | von 0 auf 100 kostet die Haelfte des Ladenpreises, anteilig | Sim. |
| `selbst_anteil` | 0,2 | Material: ein Fuenftel des Ladenpreises, anteilig; braucht die Fertigkeit des Materials mit Rang wie N 11 | Sim. |

| Eintrag | Anfänger | Geselle | Meister |
|---|---|---|---|
| rang_ab | 1 | 25 | 50 |

### wirtschaft.ausruestung

Herkunft: Startausruestung je Waffen- und Ruestungsart: Gegenstand, Ladenpreis alt (Katalog 458), Material und Reparaturrang nach N 11 (A)

Gelesen in: `skripte/spiel.gd:1716`, `skripte/spiel.gd:1721`, Sim.

- **holz:** A: Boegen repariert der Schmied (Geselle), N 11 nennt Boegen beim Gesellen ohne Werkstoff

#### wirtschaft.ausruestung.Einhänder

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ding` | Langschwert | – | `skripte/spiel.gd:1009`, `skripte/spiel.gd:1017`, +9, Sim. |
| `preis` | 15 | – | Sim. |
| `material` | Metall | – | Sim. |
| `rang` | Geselle | – | Sim. |

#### wirtschaft.ausruestung.Bogen

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ding` | Kurzbogen | – | `skripte/spiel.gd:1009`, `skripte/spiel.gd:1017`, +9, Sim. |
| `preis` | 25 | – | Sim. |
| `material` | Holz | – | Sim. |
| `rang` | Geselle | – | Sim. |

#### wirtschaft.ausruestung.Dolche

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ding` | Dolch | – | `skripte/spiel.gd:1009`, `skripte/spiel.gd:1017`, +9, Sim. |
| `preis` | 2 | – | Sim. |
| `material` | Metall | – | Sim. |
| `rang` | Anfänger | – | Sim. |

#### wirtschaft.ausruestung.Stumpfe Waffen

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ding` | Streitkolben | – | `skripte/spiel.gd:1009`, `skripte/spiel.gd:1017`, +9, Sim. |
| `preis` | 5 | – | Sim. |
| `material` | Metall | – | Sim. |
| `rang` | Anfänger | – | Sim. |

#### wirtschaft.ausruestung.Mittlere Rüstung

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ding` | Kettenhemd | – | `skripte/spiel.gd:1009`, `skripte/spiel.gd:1017`, +9, Sim. |
| `preis` | 50 | – | Sim. |
| `material` | Metall | – | Sim. |
| `rang` | Geselle | – | Sim. |

#### wirtschaft.ausruestung.Leichte Rüstung

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ding` | Lederrüstung | – | `skripte/spiel.gd:1009`, `skripte/spiel.gd:1017`, +9, Sim. |
| `preis` | 10 | – | Sim. |
| `material` | Leder | – | Sim. |
| `rang` | Anfänger | – | Sim. |

#### wirtschaft.ausruestung.Schild

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ding` | Schild | – | `skripte/spiel.gd:1009`, `skripte/spiel.gd:1017`, +9, Sim. |
| `preis` | 10 | – | Sim. |
| `material` | Metall | – | Sim. |
| `rang` | Geselle | – | Sim. |

#### wirtschaft.ausruestung.material_fertigkeit

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Metall` | Schmieden | – | – |
| `Leder` | Schneidern | – | – |
| `Stoff` | Schneidern | – | – |
| `Holz` | Schmieden | – | – |

### wirtschaft.traenke

Herkunft: Wirkung im BRS ohne Zahl (A); alt heilt der Heiltrank 2W4+2, der grosse 4W4+4; Preis alt

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `trinken_unter` | 0,35 | A: Held trinkt statt anzugreifen, wenn Leben unter 35 % (erst den kleinen, dann den grossen) | Sim. |
| `vorrat_ziel` | 3 | A: im Dorf kauft er Heiltraenke bis 3 im Beutel, wenn das Gold reicht | Sim. |
| `brauen_kosten` | 8 | A: wer Alchemie hat, braut den Heiltrank selbst statt zu kaufen; Kraeuter fuer 8 Gold (2 x 'herbs' alt zum halben Preis), uebt Alchemie | Sim. |

- **heilung:** 923: Heilung der Heiltraenke nur in welt.heilung (potion, greater_potion), wie im Spiel

## fortschritt

- **Herkunft der Zahlen:** A: Held kaempft Zufallsbegegnungen seines Gebiets; Leben und Mana voll vor jedem Kampf; Niederlage ohne Erfahrung, er macht weiter; Erfahrungstopf, Quests, Hauptquest nicht gerechnet
- **Gelesen von:** `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `gegner_band_unten` | 2 | Gegnerstufe von Heldenstufe - 2 bis Heldenstufe + 1, gleich verteilt ueber die Arten (ohne Bosse) | Sim. |
| `gegner_band_oben` | 1 | – | Sim. |
| `max_kaempfe` | 2000 | – | Sim. |

## erschaffung

- **Regel** (`DESIGN-BRS.md` „Heldenerschaffung“): der Spieler verteilt 9 Punkte, kein Wert über 8 (933 A, 11.11.; gleiche Rechnung wie Entscheidung 77: Start 1, 21 Punkte, 12 für die Untergrenze 3 gebunden), etwa Wille 8, Verstand 6, Zähigkeit 4, sonst 3.
- **Herkunft der Zahlen:** 470 (Abnahme 1.1): N 2 'Heldenerschaffung', E 68-72, 77, 78; die Simulation rechnet die Voelker nicht. Grenzen 3 bis 8 und Startwert der Fertigkeiten stehen unter 'held'; die Herkunft verteilt 'plus' und 'plus_variante' vor (zusammen die 9 freien Punkte, Spalte '21' der Simulation)
- **Gelesen von:** `regeln/brs_fertigkeit.gd`, `regeln/brs_held.gd`, `regeln/brs_kampf.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `grundwerte` | kraft, gewandtheit, zaehigkeit, verstand, wille, wahrnehmung | – | `regeln/brs_held.gd:90`, `regeln/brs_held.gd:564`, +1 |
| `start` | 1 | – | `regeln/brs_held.gd:101`, `regeln/brs_held.gd:472` |
| `punkte` | 21 | E 77: jeder Grundwert beginnt bei 1, 21 Punkte, danach jeder zwischen 3 und 8 (12 gebunden, 9 frei) | `regeln/brs_held.gd:101` |
| `volk_max` | 9 | E 78: das Volk hebt bis 9; 933 A (Chef 11.11., 13:07): senkt bis 2 (vorher nie unter 3) | `regeln/brs_held.gd:192` |
| `volk_min` | 2 | – | `regeln/brs_held.gd:193` |
| `wanderer_fertigkeiten` | 2 | – | `regeln/brs_held.gd:219` |
| `nicht_waehlbar` | Bergbau, Illusion, Beschwörung | 984.1 (Chef 11.11., 20:12 „984 A“): Illusion und Beschwörung in Kapitel 1 nicht zur Wahl wie Bergbau (461c) | `regeln/brs_held.gd:226`, `regeln/brs_held.gd:240`, +1 |
| `verborgen` | Bergbau | 461c: Bergbau zeigt sich erst ab Kapitel 2; die übrigen nicht wählbaren stehen bei der Erschaffung matt da (984.1, Fund t278.38) | `regeln/brs_held.gd:235` |

### erschaffung.voelker

Gelesen in: `regeln/brs_held.gd:91`, `regeln/brs_held.gd:137`, +3

- **voelker:** E 72: Mensch +1 frei und eine Startfertigkeit mehr (Wandelbar); sonst je +1, +1, -1 und ein Merkmal

| Eintrag | plus | frei | fertigkeit_extra | merkmal |
|---|---|---|---|---|
| Mensch | – | 1 | 1 | Wandelbar |
| Elf | gewandtheit 1; wahrnehmung 1; zaehigkeit -1 |  |  | Wachsame Sinne |
| Zwerg | zaehigkeit 1; verstand 1; gewandtheit -1 |  |  | Steinblut |
| Hügelvolk | gewandtheit 1; wille 1; kraft -1 |  |  | Glückskind |
| Orkblütiger | kraft 1; zaehigkeit 1; wille -1 |  |  | Letzter Atemzug |

### erschaffung.fertigkeiten

Gelesen in: `regeln/brs_fertigkeit.gd:127`, `regeln/brs_held.gd:215`, +4

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Waffen` | Einhänder, Zweihänder, Stangenwaffen, Stumpfe Waffen, Dolche, Faustkampf, Schild, Bogen, Armbrust, Wurfwaffen | – | – |
| `Rüstung` | Leichte Rüstung, Mittlere Rüstung, Schwere Rüstung, Ausweichen | – | – |
| `Schatten` | Schleichen, Spähen, Schlösser knacken, Fallen entschärfen | – | – |
| `Magie` | Evokation, Schutzmagie, Heilmagie, Illusion, Beschwörung | – | – |
| `Wildnis` | Tiere beruhigen | – | – |
| `Gesellschaft` | Überreden, Einschüchtern, Handeln | – | – |
| `Sammeln` | Kräutersammeln, Bergbau, Angeln, Jagd | – | – |
| `Meisterschaften` | Schmieden, Schneidern, Alchemie, Kochen, Runenkunde, Heilkunde | – | – |

- **fertigkeiten:** N 3: 37 Fertigkeiten in acht Gruppen; Bergbau zeigt sich ab Kapitel 2 (461c), zur Wahl erst dann

## absichten

- **Herkunft der Zahlen:** 1049 (Sokrates 12.11.): was jede Art im MARS ansagt, als Tabelle statt Zweigen in mars.gd _pick_intent; je Eintrag [Absicht, Anzahl im Los, Bedingung]; gewuerfelt nur bei mehr als einer Absicht; Stand gleich dem Code vor 1049 (Test absicht_1049); Namen neuer Absichten von Homer (1057)
- **Gelesen von:** `regeln/mars.gd`

- **bedingungen:** netz (1589.2, DESIGN-GEGNER.md 4 Rollenwechsel): die Spinne ist in der Rolle Fernkampf, ihr Ziel steht weder nah noch im Netz (arena.gd rolle_jetzt); rudel: zwei Woelfe stehen, keiner kreist schon, der Held hat gewaehlt, angreifbar; reihe: ein Gegner deckt einen anderen; nicht_versteckt: der Spaeher steht nicht im Schatten; ruf: Grak hat noch keinen gerufen und es ist ein Platz frei; halbes_leben: unter der Haelfte des Lebens

### absichten.je_art

Gelesen in: `regeln/mars.gd:2345`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `giant_rat` | (bite, 1) | – | `regeln/mars.gd:132` |
| `giant_bat` | (bite, 1) | – | `regeln/mars.gd:133` |
| `ghoul` | (bite, 1) | – | – |
| `zombie` | (claw, 1) | – | `regeln/mars.gd:2782`, `regeln/mars.gd:2818` |
| `wolf` | (pounce, 2), (circle, 1, rudel) | – | `regeln/mars.gd:126`, `regeln/mars.gd:2778` |
| `dire_wolf` | wolf | – | `regeln/mars.gd:127` |
| `giant_spider` | (venom, 1), (web, 1, netz) | – | `regeln/mars.gd:128`, `regeln/mars.gd:383`, +3 |
| `goblin_archer` | (aim, 1), (aim, 1, nicht_versteckt), (shadow, 1, nicht_versteckt) | – | `regeln/mars.gd:125`, `regeln/mars.gd:383` |
| `goblin` | (slash, 2), (flank, 1, reihe) | – | `regeln/mars.gd:124` |
| `goblin_shaman` | goblin | – | `regeln/mars.gd:135` |
| `hobgoblin_captain` | (heavy, 2), (breakthrough, 1, reihe), (call, 1, ruf), (gather, 1, halbes_leben) | – | `regeln/mars.gd:123` |
| `bugbear` | (morningstar, 2), (paw, 1) | – | `regeln/mars.gd:455` |
| `boar` | (tusks, 1) | – | `regeln/mars.gd:2779`, `regeln/mars.gd:2856` |
| `giant_centipede` | (poison_claws, 1) | – | – |
| `stirge` | (sucker, 1) | – | `regeln/mars.gd:2129`, `regeln/mars.gd:2781` |
| `ochre_jelly` | (tongue, 1) | – | `regeln/mars.gd:2783`, `regeln/mars.gd:2859` |
| `kobold` | (stab, 1) | – | `regeln/mars.gd:134` |
| `skeleton` | (stab, 1) | – | – |

- **1603:** 1603 (Fund Perikles 17.11.): Grundangriffe je Art nach Homer 1057, Kroggs Prankenhieb [1069.ansage.prankenhieb] im Los 2 : 1 wie Wolf, Goblin, Grak; Kobold und Skelett stechen wirklich; _sonst seitdem leer

## rast_1046

- **Herkunft der Zahlen:** 1046 (1038 A, R1, Chef 12.11., 16:24): Simulation, ob Kapitel 1 ohne Grinden durchspielbar bleibt, wenn die Kurze Erholung kein Leben mehr gibt. Zahlen der Rast aus godot/skripte/rast.gd (KURZ_MIN, LANG_MIN, ZIMMER_PREIS, kurz_heilung alt = Viertel aufgerundet) und spiel.gd (Niederlage: Leben und Mana voll, 4 Stunden); Verhalten des Spielers A
- **Gelesen von:** – (im Code nicht unter dem Blocknamen gefunden)

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `kurz_minuten` | 120 | – | Sim. |
| `lang_minuten` | 540 | – | Sim. |
| `niederlage_minuten` | 240 | – | Sim. |
| `zimmer_preis` | 5 | – | Sim. |
| `start_minuten` | 480 | Spielbeginn 8 Uhr am Tag 1; Langes Ausruhen geht einmal je Spieltag (rast.gd lange_erlaubt), am Feuer frei, im Zimmer 5 Gold | Sim. |
| `kaempfe_je_tag` | 4, 8, 12 | A: Kaempfe je Spieltag (eine Spielminute je Sekunde auf der Karte, zustand.gd uhr: ein Tag sind 24 Minuten Spiel); jede Zahl ein eigener Fall | Sim. |
| `heilen_unter` | 0,5 | A: vor einem Kampf heilt der Held, wenn Leben oder Mana unter der Haelfte: R1 erst Verband, dann Braten, dann Langes Ausruhen, wenn heute noch nicht; alt Kurze Erholungen bis Leben voll | `regeln/kerbe.gd:645`, Sim. |
| `verband_vorrat` | 3 | A: im Dorf nach den Heiltraenken Verbaende bis 3 im Beutel (Preis wirtschaft preise Verband, Wirkung welt verband) | Sim. |
| `fleisch_essen` | ja | A: das erste Teil von Ratte, Wolf, Wildschwein ist Fleisch; der Held behaelt es als Braten (heilt welt heilung roast_meat) statt es zu verkaufen; der Erloes von 1 bis 2 Gold je Stueck bleibt in der Rechnung | Sim. |

## kampftraenke

- **Herkunft der Zahlen:** 481.1 (Jerry 02.11.): Vorschlag Sokrates (Zu 481, Chat 18:58): Kampftraenke mit Preis, je ein Zug, Wirkung nach Kraeuterkunde statt Sperre; seit 876 (857a A, Chef 10.11.) nach Alchemie; Chef 18:55 'zwei Runden unverwundbar'. Alle Zahlen A
- **Gelesen von:** `regeln/mars.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wirkung_grund` | 0,5 | A: Wirkung = 0,5 + 0,05 x Alchemie (857a A), hoechstens 2: ohne Alchemie 0,5 (halbe Wirkung statt Gift), Startwert 10 = 1, Decke Kapitel 1 (24) = 1,7, ab 30 = 2 | `regeln/mars.gd:1777`, Sim. |
| `wirkung_je_alchemie` | 0,05 | – | `regeln/mars.gd:1777`, Sim. |
| `wirkung_max` | 2 | – | `regeln/mars.gd:1777`, Sim. |
| `heiltraenke` | 2 | – | Sim. |
| `proben_alchemie` | 10, 24, 30 | – | Sim. |
| `alchemie_decke` | 24 | Spalte 'Alch. 24': wer mit Alchemie beginnt, hat sie bis zur Decke von Kapitel 1 geuebt (Sammeln ist nicht gerechnet) | Sim. |

### kampftraenke.satz

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Steinhaut` | 1 | – | Sim. |
| `Berserkertrank` | 1 | – | Sim. |
| `Alchemistenfeuer` | 2 | – | Sim. |

### kampftraenke.proben

Gelesen in: `regeln/mars.gd:668`, Sim.

| Eintrag | Steinhaut | Berserkertrank | Alchemistenfeuer |
|---|---|---|---|
| Satz wie oben | 1 | 1 | 2 |
| 2 Steinhaut, 1 Berserker, 4 Feuer | 2 | 1 | 4 |
| 6 Feuer |  |  | 6 |

### kampftraenke.Steinhaut

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `preis` | 40 | – | Sim. |
| `runden` | 2 | – | `regeln/mars.gd:1632`, Sim. |
| `schutz` | 0,5 | – | Sim. |

- **steinhaut:** A: zwei Runden kommt Schaden x (1 - 0,5 x Wirkung) an; Wirkung 2 = unverwundbar (Chef 18:55)

### kampftraenke.Berserkertrank

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `preis` | 40 | – | Sim. |
| `runden` | 3 | – | `regeln/mars.gd:1632`, Sim. |
| `schaden_plus` | 0,5 | – | Sim. |

- **berserker:** A: drei Runden Waffenschaden x (1 + 0,5 x Wirkung); nicht fuer Zauber

### kampftraenke.Alchemistenfeuer

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schaden` | 10 | – | `regeln/mars.gd:631`, `regeln/mars.gd:1137`, +10, Sim. |
| `fertigkeit` | Wurfwaffen | – | `regeln/mars.gd:650`, `regeln/mars.gd:776`, Sim. |
| `typ` | feuer | – | `regeln/mars.gd:1150`, `regeln/mars.gd:1779`, +6, Sim. |

- **feuer:** A: geworfen (Treffer mit Wurfwaffen und Wahrnehmung), Grundschaden 10 x Wirkung, Feuer; Preis aus 'wirtschaft'; geworfen, wenn sein Grundschaden den der Waffe oder des Zaubers uebersteigt

### kampftraenke.Weihwasser

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schaden` | 10 | – | `regeln/mars.gd:631`, `regeln/mars.gd:1137`, +10, Sim. |
| `fertigkeit` | Wurfwaffen | – | `regeln/mars.gd:650`, `regeln/mars.gd:776`, Sim. |
| `typ` | licht | – | `regeln/mars.gd:1150`, `regeln/mars.gd:1779`, +6, Sim. |
| `nur_untote` | ja | – | `regeln/mars.gd:1045` |

- **weih:** 870.6 A: wie Alchemistenfeuer (alt beide 2W6), Licht, wirkt nur gegen Untote (Homer 870.15); Preis aus 'wirtschaft'

## kampftasche

- **Herkunft der Zahlen:** 532, 935 (Jerry 11.11.; alt ItemKind POTION, BOMB, Battle.useItem): was der Held im Kampf aus der Tasche nimmt; trinken (Heilung: welt heilung), werfen (Ding -> Eintrag in kampftraenke), heilt_zustaende: nimmt alle Zustaende ausser dem Rausch
- **Gelesen von:** `regeln/tabellen.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `trinken` | potion, greater_potion, superior_potion, remedy | – | `regeln/tabellen.gd:56` |
| `heilt_zustaende` | remedy | – | `regeln/tabellen.gd:58` |

| Eintrag | alchemist_fire | holy_water |
|---|---|---|
| werfen | Alchemistenfeuer | Weihwasser |

## welt

- **Herkunft der Zahlen:** 870.4 (Tom 11.11., LISTE-UMZUG-BRS.md Schritt 4): die Welt nach dem BRS statt nach dem SRD (Heldwerte entfallen). Alle Zahlen A als Uebergang, so gewaehlt, dass sich wenig aendert (Leben nach BRS sind auf Stufe 1 etwa doppelt so gross wie die alten TP); Vorentscheid Sokrates erbeten (783 W5), Messung 444, Vorlage an den Chef vor B1
- **Gelesen von:** `regeln/brs_held.gd`, `regeln/mars.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `essen_je_kochen` | 0,2 | A: eine Mahlzeit heilt dazu 0,2 Leben je Punkt Kochen (alt: Modifikator Konstitution) | `skripte/laden.gd:26` |
| `handeln_je_punkt` | 0,002 | A: kaufen je Punkt Handeln 0,2 % billiger, verkaufen 0,2 % teurer (Handeln 100: 20 %, wie alt hoechstens Charisma +4); Ruf spaeter | `skripte/laden.gd:14`, `skripte/laden.gd:15` |
| `brauen_je_alchemie` | 0,01 | A: Chance auf einen Trank mehr bei Morwens Sud je Punkt Alchemie 1 % (alt 10 % je Punkt Mod(INT)) | `skripte/laden.gd:19` |
| `kraut_je_kraeutersammeln` | 0,01 | A: Chance auf ein Kraut mehr: 1 % je Punkt Kraeutersammeln (875) und 5 % je Punkt Wahrnehmung ueber 3, darunter 5 % weniger (933: Volk senkt bis 2; alt 15 % je Punkt Mod(WEI)) | `skripte/laden.gd:23` |
| `kraut_je_wahrnehmung` | 0,05 | – | `skripte/laden.gd:24` |
| `kraut_wahrnehmung_ab` | 3 | – | `skripte/laden.gd:24` |
| `bemerken_felder` | 4 | – | `regeln/brs_held.gd:382` |
| `bemerken_je_gewandtheit` | 0,2 | – | `regeln/brs_held.gd:381` |
| `bemerken_min` | 2 | – | `regeln/brs_held.gd:382` |
| `hinterhalt_je_wahrnehmung` | 0,075 | – | `regeln/brs_held.gd:387` |
| `hinterhalt_min` | 0,4 | – | `regeln/brs_held.gd:387` |
| `sinne_ab` | 3 | A: Monster bemerken den Helden aus bemerken_felder, je Punkt Gewandtheit ueber sinne_ab ein Fuenftelfeld spaeter (abgerundet, Gewandtheit 8: ein Feld), mindestens bemerken_min (alt je zwei Punkte Mod(GES) ein Feld); Hinterhalt je Punkt Wahrnehmung ueber sinne_ab 7,5 % seltener, hoechstens bis 40 %; unter sinne_ab (Volk senkt bis 2, 933) je Punkt 7,5 % haeufiger, Bemerken bleibt durch das Abrunden gleich (alt 15 % je Punkt Mod(WEI)) | `regeln/brs_held.gd:381`, `regeln/brs_held.gd:387`, +1 |
| `wissen_verstand_ab` | 6 | 870d Vorentscheid Sokrates (11.11., 02:00): Schwaechen und Staerken der Gegner vorher sehen ab Verstand 6 (alt INT 12) | `regeln/brs_held.gd:376`, `regeln/mars.gd:2791` |
| `leiden_zaehigkeit_ab` | 5 | A: Gift und Blutung aus einem Kampf klingen je Punkt Zaehigkeit ueber 5 eine Runde frueher ab (alt Mod(KON)) | `skripte/spiel.gd:872` |

### welt.heilung

Gelesen in: `regeln/mars.gd:1793`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `potion` | 14 | – | Sim. |
| `greater_potion` | 28 | – | Sim. |
| `superior_potion` | 56 | – | – |
| `remedy` | 5 | – | – |
| `roast_meat` | 14 | – | Sim. |

### welt.verband

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `grund` | 5 | – | Sim. |
| `je_heilkunde` | 0,2 | – | Sim. |
| `uebung` | 1 | – | Sim. |

### welt.ausdauer

Gelesen in: `regeln/brs_held.gd:366`, `regeln/brs_held.gd:373`, +2

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `sekunden` | 6 | – | `regeln/brs_held.gd:367` |
| `je_punkt` | 0,5 | – | `regeln/brs_held.gd:367`, `regeln/mars.gd:682`, +2 |
| `mitte` | 10 | – | `regeln/brs_held.gd:367` |
| `je_zwei_stufen` | 1 | – | `regeln/brs_held.gd:368` |
| `min` | 2 | – | `regeln/brs_held.gd:369`, `regeln/mars.gd:684`, +1, Sim. |
| `schwer_kraft` | 7 | – | `regeln/brs_held.gd:373` |

### welt.gebiet

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `forest` | Wald | – | – |
| `deep_forest` | Tiefer Wald | – | – |
| `cave` | Höhle | – | – |

### welt.start

Gelesen in: `regeln/brs_held.gd:101`, `regeln/brs_held.gd:472`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Wachsoldat` | longsword, chain_shirt, round_shield, wraps, boots, cloak | – | Sim. |
| `Jägerkind` | shortbow, leather, hood, gloves, boots | – | – |
| `Zauberlehrling` | quarterstaff, robe, leggings | – | – |
| `Klosterschüler` | quarterstaff, novice_habit, wraps, leggings | – | – |
| `Kräutersammler` | dagger, forager_shirt, wraps, leggings | – | Sim. |
| `Schmiedelehrling` | quarterstaff, smith_shirt, wraps, leggings | – | Sim. |
| `Herumtreiber` | dagger, leather, gloves, boots | – | – |
| `Wanderer` | shortsword, wayfarer_shirt, wraps, leggings | – | `regeln/brs_held.gd:19` |

## zustaende

- **Herkunft der Zahlen:** 870.6 (Zu 870.6 von Tom 11.11., 02:13; Sokrates 20:05): was im Kampf noch in Wuerfeln der alten Fassung rechnete (Gift, Brand, Blutung, Schwaechung, Saettigung, Sammeln des Schamanen, Untotenzaehigkeit) nach dem BRS, ohne Massstab der alten Trefferpunkte. Alle Zahlen A, bis 444 sie misst (dann Chef)
- **Gelesen von:** `regeln/mars.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `sammeln_anteil` | 0,28 | A: Grak heilt sich beim Sammeln um diesen Anteil seines vollen Lebens (alt 2W10 gegen 6W10+6 Trefferpunkte, im Mittel 11 von 39 = 28 %; 0,5 nahm 444 bis 11 Punkte bei Stufe 5, 870.6 Tuffy 11.11.) | `regeln/mars.gd:1982` |

### zustaende.schaden_anteil

Gelesen in: `regeln/mars.gd:1892`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `POISON` | 0,08 | – | `regeln/mars.gd:156`, `regeln/mars.gd:168`, +8 |
| `BURN` | 0,1 | – | `regeln/mars.gd:157`, `regeln/mars.gd:169`, +4 |
| `BLEED` | 0,06 | – | `regeln/mars.gd:158`, `regeln/mars.gd:170`, +6 |

### zustaende.treffer

Gelesen in: `regeln/mars.gd:1657`, `regeln/mars.gd:1660`, +4

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `SLOW` | -10 | – | `regeln/mars.gd:160`, `regeln/mars.gd:172`, +2 |
| `WEAK` | -10 | – | `regeln/mars.gd:161`, `regeln/mars.gd:173`, +4 |
| `satt` | 5 | – | `regeln/mars.gd:2655`, `regeln/mars.gd:2670` |

### zustaende.schaden_faktor

Gelesen in: `regeln/mars.gd:1655`, `regeln/mars.gd:1657`, +2

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `WEAK` | 0,8 | – | `regeln/mars.gd:161`, `regeln/mars.gd:173`, +4 |
| `satt` | 1,1 | – | `regeln/mars.gd:2655`, `regeln/mars.gd:2670` |

### zustaende.untot_zaeh

Gelesen in: `regeln/mars.gd:711`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `basis` | 95 | – | `regeln/mars.gd:682`, `regeln/mars.gd:712` |
| `je_prozent` | 1,1 | – | `regeln/mars.gd:712` |

## gegenstaende

- **Regel** (`DESIGN-BRS.md` „11. Ausrüstung: Seltenheit, Abnutzung und Reparatur“): Seltenheitsdecke je Kapitel (644 C2): in Kapitel 1 als Beute höchstens ungewöhnlich, Bosse und besondere Funde höchstens selten
- **Herkunft der Zahlen:** 870.6 (N 11, 870a 6 A, 644 B und C): was beim Fund gewuerfelt wird (godot/skripte/beute.gd). Seltenheiten, Gewichte, Decken, Mindeststufen, Preisfaktoren: Startwerte der alten Fassung (Loot.kt, beute.gd); Guete, Werte und Deckel der Zusatzeigenschaften, Gewichtung nach Fertigkeiten: A, bis 444 sie misst (dann Chef)
- **Gelesen von:** `regeln/brs_held.gd`, `skripte/beute.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `seltenheiten` | COMMON, UNCOMMON, RARE, VERY_RARE, EPIC, DIVINE | – | – |
| `kapitel1_ungewoehnlich_ab_stufe` | 2 | – | `skripte/beute.gd:56` |
| `kapitel1_ungewoehnlich_promille` | 150 | – | `skripte/beute.gd:57` |
| `beute_chance` | 0,38 | Chance, dass ein gewoehnlicher Gegner ein Stueck fallen laesst (Loot.drops); Bosse eins der Decke 'besonders' ab selten und 0 bis 2 weitere, Elite eins ab ungewoehnlich | `skripte/beute.gd:194` |
| `preis_grund_plus` | 10 | – | `skripte/beute.gd:320` |
| `preis_je_stufe` | 0,2 | – | `skripte/beute.gd:320` |
| `guete` | Normal, Gut, Meisterhaft | A: Guete beim Fund (gewoehnliche Beute, Bosse und besondere Funde); in Kapitel 1 als gewoehnliche Beute hoechstens Gut; Haendler verkaufen Normal; Einzelstuecke fest. Alt 'plus' (+1 ab selten) geht in Guete auf (870a 6 A) | `regeln/brs_held.gd:474`, `regeln/brs_held.gd:514`, +8 |
| `guete_faktor` | 1, 1,15, 1,3 | A: Faktor auf den Grundschaden der Waffe und den Schutzwert von Ruestung und Schild (N 11 'hebt die Werte der Grundform') | `regeln/brs_held.gd:530`, `regeln/brs_held.gd:538`, +5 |
| `guete_preis` | 1, 1,5, 2,5 | – | `skripte/beute.gd:319` |
| `guete_gewicht_beute` | 85, 12, 3 | – | `skripte/beute.gd:70` |
| `guete_gewicht_besonders` | 50, 35, 15 | – | `skripte/beute.gd:70` |
| `guete_decke_kapitel1` | Gut | – | `skripte/beute.gd:72` |
| `zusatz_schritt_stufen` | 3 | – | `skripte/beute.gd:95` |
| `zusatz_gewicht` | 2 | 644a D: beim Fund wuerfeln Grundwerte als Zusatzeigenschaft mit halbem Gewicht (zusatz_gewicht x grundwert_gewicht) gegenueber den uebrigen (zusatz_gewicht) | `skripte/beute.gd:119` |
| `grundwert_gewicht` | 0,5 | – | `skripte/beute.gd:123` |
| `beute_stufe_ueber_held` | 1 | 644a A: Beute eines Kampfs in der Stufe des staerksten Gegners, hoechstens Heldenstufe + beute_stufe_ueber_held (beute.gd beute_stufe); Gaben ebenso (beute.gd gabe_stufe) | `skripte/beute.gd:208`, `skripte/beute.gd:228` |
| `laden_grundwert_ab_kapitel` | 2 | 644a D (N 11 'Kein Deckel'): Haendler verkaufen erst ab diesem Kapitel Stuecke mit einem Grundwert als Zusatzeigenschaft (beute.gd laden_ohne_grundwert) | `skripte/beute.gd:251` |
| `fertigkeit_grund` | 10 | A (870a 6, kein Klassenfilter): Beute nach den Fertigkeiten des Helden gewichtet: Gewicht je Grundform = fertigkeit_grund + Wert der Fertigkeit, die sie braucht (Waffengruppe, Ruestung, Schild); ohne Fertigkeit fertigkeit_grund + fertigkeit_grund | `skripte/beute.gd:151` |

- **spanne:** 644a A mit Spanne (Chef 12.11., 08:21; DESIGN-BRS.md 11 'Gegenstandsstufe'): die Gegenstandsstufe hebt die Zusatzeigenschaften in Schritten von zusatz_schritt_stufen Stufen (1-3 einmal, 4-6 doppelt, 7-9 dreifach ...); 'spanne' [von, bis] mal Schritt, beim Fund gewuerfelt, am Stueck steht die Zahl, die wirkt; Schutzwert 'wert' mal Schritt; Grundwert je Stueck immer +1; Fertigkeit (episch) +1, ab Stufe 6 +2. Rechnung tools/sim444/stufe644a.py

### gegenstaende.zusatzzahl

Gelesen in: `skripte/beute.gd:22`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `COMMON` | 0 | – | `regeln/brs_held.gd:474`, `skripte/beute.gd:12`, +9 |
| `UNCOMMON` | 1 | – | `skripte/beute.gd:12`, `skripte/beute.gd:58`, +4 |
| `RARE` | 2 | – | `skripte/beute.gd:12`, `skripte/beute.gd:190` |
| `VERY_RARE` | 3 | – | `skripte/beute.gd:12` |
| `EPIC` | 4 | – | `skripte/beute.gd:12`, `skripte/beute.gd:339` |
| `DIVINE` | 5 | – | `skripte/beute.gd:12`, `skripte/beute.gd:40`, +1 |

### gegenstaende.gewicht

Gelesen in: `regeln/brs_held.gd:324`, `skripte/beute.gd:43`, +1

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `COMMON` | 560 | – | `regeln/brs_held.gd:474`, `skripte/beute.gd:12`, +9 |
| `UNCOMMON` | 270 | – | `skripte/beute.gd:12`, `skripte/beute.gd:58`, +4 |
| `RARE` | 115 | – | `skripte/beute.gd:12`, `skripte/beute.gd:190` |
| `VERY_RARE` | 40 | – | `skripte/beute.gd:12` |
| `EPIC` | 12 | – | `skripte/beute.gd:12`, `skripte/beute.gd:339` |
| `DIVINE` | 3 | – | `skripte/beute.gd:12`, `skripte/beute.gd:40`, +1 |

### gegenstaende.mindeststufe

Gelesen in: `skripte/beute.gd:30`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `EPIC` | 3 | – | `skripte/beute.gd:12`, `skripte/beute.gd:339` |
| `DIVINE` | 5 | – | `skripte/beute.gd:12`, `skripte/beute.gd:40`, +1 |

### gegenstaende.decke_beute

Gelesen in: `skripte/beute.gd:36`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `1` | UNCOMMON | – | – |
| `2` | RARE | – | – |
| `3` | VERY_RARE | – | – |
| `sonst` | EPIC | – | `skripte/beute.gd:34` |

### gegenstaende.decke_besonders

Gelesen in: `skripte/beute.gd:37`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `1` | RARE | – | – |
| `2` | VERY_RARE | – | – |
| `3` | EPIC | – | – |
| `4` | EPIC | – | – |
| `sonst` | DIVINE | – | `skripte/beute.gd:34` |

### gegenstaende.preis_faktor

Gelesen in: `skripte/beute.gd:319`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `COMMON` | 1 | – | `regeln/brs_held.gd:474`, `skripte/beute.gd:12`, +9 |
| `UNCOMMON` | 3 | – | `skripte/beute.gd:12`, `skripte/beute.gd:58`, +4 |
| `RARE` | 8 | – | `skripte/beute.gd:12`, `skripte/beute.gd:190` |
| `VERY_RARE` | 20 | – | `skripte/beute.gd:12` |
| `EPIC` | 50 | – | `skripte/beute.gd:12`, `skripte/beute.gd:339` |
| `DIVINE` | 150 | – | `skripte/beute.gd:12`, `skripte/beute.gd:40`, +1 |

### gegenstaende.zusatz

Gelesen in: `regeln/brs_held.gd:78`, `regeln/brs_held.gd:515`, +7

#### gegenstaende.zusatz.STR

Gelesen in: `regeln/brs_held.gd:63`, `regeln/brs_held.gd:197`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:343`, `regeln/brs_held.gd:360`, +2 |
| `grundwert` | kraft | – | `regeln/brs_held.gd:163`, `regeln/brs_held.gd:309`, +3 |

#### gegenstaende.zusatz.DEX

Gelesen in: `regeln/brs_held.gd:63`, `regeln/brs_held.gd:197`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:343`, `regeln/brs_held.gd:360`, +2 |
| `grundwert` | gewandtheit | – | `regeln/brs_held.gd:163`, `regeln/brs_held.gd:309`, +3 |

#### gegenstaende.zusatz.CON

Gelesen in: `regeln/brs_held.gd:64`, `regeln/brs_held.gd:197`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:343`, `regeln/brs_held.gd:360`, +2 |
| `grundwert` | zaehigkeit | – | `regeln/brs_held.gd:163`, `regeln/brs_held.gd:309`, +3 |

#### gegenstaende.zusatz.INT

Gelesen in: `regeln/brs_held.gd:64`, `regeln/brs_held.gd:197`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:343`, `regeln/brs_held.gd:360`, +2 |
| `grundwert` | verstand | – | `regeln/brs_held.gd:163`, `regeln/brs_held.gd:309`, +3 |

#### gegenstaende.zusatz.WIS

Gelesen in: `regeln/brs_held.gd:64`, `regeln/brs_held.gd:197`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:343`, `regeln/brs_held.gd:360`, +2 |
| `grundwert` | wahrnehmung | – | `regeln/brs_held.gd:163`, `regeln/brs_held.gd:309`, +3 |

#### gegenstaende.zusatz.CHA

Gelesen in: `regeln/brs_held.gd:65`, `regeln/brs_held.gd:197`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:343`, `regeln/brs_held.gd:360`, +2 |
| `grundwert` | wille | – | `regeln/brs_held.gd:163`, `regeln/brs_held.gd:309`, +3 |

#### gegenstaende.zusatz.AC

Gelesen in: `regeln/brs_held.gd:66`, `regeln/brs_held.gd:362`, +1

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:343`, `regeln/brs_held.gd:360`, +2 |
| `je_schritt` | ja | – | `skripte/beute.gd:104` |
| `gewicht` | 0,5 | – | `regeln/brs_held.gd:324`, `skripte/beute.gd:43`, +1 |

#### gegenstaende.zusatz.HP

Gelesen in: `regeln/brs_held.gd:66`, `regeln/brs_held.gd:269`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `spanne` | 4, 6 | – | `skripte/beute.gd:102` |

#### gegenstaende.zusatz.SP

Gelesen in: `regeln/brs_held.gd:66`, `regeln/brs_held.gd:270`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `spanne` | 4, 6 | – | `skripte/beute.gd:102` |

#### gegenstaende.zusatz.CRIT

Gelesen in: `regeln/brs_held.gd:67`, `regeln/brs_held.gd:291`, +2

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `spanne` | 2, 4 | – | `skripte/beute.gd:102` |
| `prozent` | ja | – | `regeln/brs_held.gd:77`, `regeln/brs_held.gd:82`, +1 |

#### gegenstaende.zusatz.SPELL

Gelesen in: `regeln/brs_held.gd:67`, `regeln/brs_held.gd:416`, +1

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `spanne` | 8, 12 | – | `skripte/beute.gd:102` |
| `prozent` | ja | – | `regeln/brs_held.gd:77`, `regeln/brs_held.gd:82`, +1 |

#### gegenstaende.zusatz.TENACITY

Gelesen in: `regeln/brs_held.gd:68`, `regeln/brs_held.gd:72`, +3

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `spanne` | 4, 6 | – | `skripte/beute.gd:102` |
| `prozent` | ja | – | `regeln/brs_held.gd:77`, `regeln/brs_held.gd:82`, +1 |

#### gegenstaende.zusatz.SKILL

Gelesen in: `regeln/brs_held.gd:75`, `regeln/brs_held.gd:76`, +5

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:343`, `regeln/brs_held.gd:360`, +2 |
| `wert2_ab_stufe` | 6 | – | `skripte/beute.gd:105` |
| `ab_seltenheit` | EPIC | – | `skripte/beute.gd:90` |

### gegenstaende.deckel

Gelesen in: `regeln/brs_held.gd:403`

### gegenstaende.erlaubt

Gelesen in: `skripte/beute.gd:81`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `WAFFE` | STR, DEX, CRIT | – | `skripte/beute.gd:86` |
| `FERNWAFFE` | DEX, WIS, CRIT | – | `skripte/beute.gd:86` |
| `FOKUS` | CHA, INT, SPELL, SP, CRIT | – | `skripte/beute.gd:85` |
| `SHIELD` | AC, HP, CON, STR, TENACITY | – | `regeln/brs_held.gd:332`, `regeln/brs_held.gd:342`, +2 |
| `HEAD` | STR, DEX, CON, INT, WIS, CHA, AC, HP, SP, SPELL, TENACITY | – | `skripte/beute.gd:11` |
| `CHEST` | AC, HP, STR, DEX, CON, TENACITY | – | `regeln/brs_held.gd:320`, `regeln/brs_held.gd:334`, +4 |
| `ARMS` | STR, DEX, CRIT, AC | – | `skripte/beute.gd:11` |
| `LEGS` | DEX, CON, AC, HP, TENACITY | – | `skripte/beute.gd:11` |
| `CLOAK` | AC, TENACITY, DEX, CHA, HP | – | `skripte/beute.gd:11` |
| `AMULET` | STR, DEX, CON, INT, WIS, CHA, SPELL, HP, SP, TENACITY | – | `skripte/beute.gd:11` |
| `RING` | STR, DEX, CON, INT, WIS, CHA, CRIT, SPELL, SP | – | `skripte/beute.gd:11`, `skripte/beute.gd:88` |

### gegenstaende.einzelstuecke

Gelesen in: `skripte/beute.gd:237`, `skripte/beute.gd:330`

| Eintrag | grundform | seltenheit | guete | zusatz |
|---|---|---|---|---|
| ring_protection | ring | RARE | 0 | (AC, 1), (HP, 5) |
| gauntlets_ogre | gloves | RARE | 0 | (STR, 1), (CRIT, 3) |
| greataxe_grak | greataxe | RARE | 2 | (STR, 1), (CRIT, 3) |
| longsword_oakford | longsword | RARE | 2 | (STR, 1), (HP, 5) |
| staff_of_embers | staff | RARE | 2 | (CHA, 1), (SPELL, 10) |
| rapier_whisper | dagger | RARE | 2 | (DEX, 1), (CRIT, 3) |
| mace_of_dawn | mace | RARE | 2 | (STR, 1), (SPELL, 10) |
| amulet_grimfang | amulet | RARE | 0 | (DEX, 1), (CRIT, 3), (HP, 5) |
| cloak_protection | cloak | RARE | 0 | (AC, 1), (TENACITY, 5) |
| cloak_thessa | cloak | UNCOMMON | 0 | (TENACITY, 5) |
| dagger_borin | dagger | UNCOMMON | 0 | (CRIT, 3) |
| greatsword_nameless | greatsword | RARE | 2 | (STR, 1), (CRIT, 3) |
| spear_wolf | spear | RARE | 2 | (STR, 1), (HP, 5) |
| longbow_blackyew | longbow | RARE | 2 | (DEX, 1), (CRIT, 3) |
| crossbow_nightwatch | light_crossbow | RARE | 2 | (WIS, 1), (CRIT, 3) |

## monsterregeln

- **Herkunft der Zahlen:** 870.6 (LISTE-UMZUG-BRS.md 3: tabellen.json geloescht): was das Spiel je Kennung ausser den Werten (monster) braucht: Sonderregel im Kampf (MARS), Schadensart des Angriffs (Schnitt blutet, Wucht betaeubt bei kritisch), Gift im Verhaeltnis zum ueblichen (alt 1W4 gegen 1W6), immun gegen Zustaende, Gold nur, wo 'wirtschaft' 'beute' keins nennt (Bosse; Wurf gleichverteilt min bis max), Beute als Kennung der Dinge mit Chance (alt Monsters.kt; Spinnseide 870.6, A). Tierteile bleiben Beute, bis es Zerlegen im Spiel gibt; 'einzelstueck' [[Kennung, Chance]]: Einzelstueck dieser Gegnerart als Beute (633, alt Monsters.kt loot; beute.gd kampfbeute)
- **Gelesen von:** `regeln/tabellen.gd`, `skripte/beute.gd`

| Eintrag | sonder | typ | beute | gold | einzelstueck | gift | immun |
|---|---|---|---|---|---|---|---|
| wolf | KNOCKDOWN | stich | (potion, 0,12), (raw_meat, 0,6), (wolf_pelt, 0,45) |  |  |  |  |
| hobgoblin_captain | MARTIAL_ADVANTAGE | schnitt | (sun_amulet, 1), (prophet_letter, 1), (grak_key, 1) | 8, 80 | (greataxe_grak, 1) |  |  |
| goblin | NONE | schnitt | (potion, 0,15), (alchemist_fire, 0,06) |  |  |  |  |
| goblin_archer | NONE | stich | (potion, 0,15), (alchemist_fire, 0,05) |  |  |  |  |
| giant_spider | POISON | stich | (greater_potion, 0,15), (spider_gland, 0,6), (spider_silk, 0,5) |  | (cloak_protection, 0,03) | 1 |  |
| dire_wolf | KNOCKDOWN | stich | (greater_potion, 0,5), (wolf_pelt, 1), (raw_meat, 1) | 4, 40 | (amulet_grimfang, 1) |  |  |
| giant_rat | NONE | stich | (potion, 0,08), (raw_meat, 0,3) |  |  |  |  |
| giant_bat | EVASIVE | stich | (potion, 0,1), (bat_wing, 0,6) |  |  |  |  |
| kobold | PACK_TACTICS | stich | (potion, 0,12), (alchemist_fire, 0,04) |  |  |  |  |
| goblin_shaman | SHAMAN | wucht | (potion, 0,25), (greater_potion, 0,06) |  |  |  |  |
| boar | CHARGE | schnitt | (potion, 0,08), (raw_meat, 0,8), (boar_tusk, 0,5) |  |  |  |  |
| giant_centipede | POISON | stich | (potion, 0,1) |  |  | 0,71 |  |
| bugbear | SURPRISE_ATTACK | stich | (rusty_key, 1) | 4, 40 | (gauntlets_ogre, 1) |  |  |
| stirge | BLOOD_DRAIN | stich | (potion, 0,06) |  |  |  |  |
| ochre_jelly | ACID | wucht | (greater_potion, 0,2) |  |  |  | BLEED, STUN, BLIND |
| skeleton | NONE | stich | (potion, 0,08), (holy_water, 0,04) |  |  |  | POISON, BLEED |
| zombie | UNDEAD_FORTITUDE | wucht | (potion, 0,1), (holy_water, 0,06) |  |  |  | POISON, BLEED |
| ghoul | PARALYZE | schnitt | (greater_potion, 0,15), (holy_water, 0,06) |  |  |  | POISON |

## absicht_zusatz

- **Herkunft der Zahlen:** 870.6: Zusatzschaden einer Absicht als Anteil am Schaden des Gegners (alt Wuerfel der Absicht durch Schaden des Monsters: Grak 2W6 bzw. 1W6 zu 1W10+3, Spinne 2W6 zu 1W8+3, Spaeher 1W6 zu 1W6+2)
- **Gelesen von:** `regeln/mars.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `heavy` | 0,82 | – | `regeln/mars.gd:58`, `regeln/mars.gd:262`, +2 |
| `paw` | 0,3 | 1603 C (Sokrates 24.11., 00:07): Zusatz 0,3, Maß Ringannahme halb gut, Grenze 10 Punkte (tools/sim444/rechnung_1603_ergebnis.md) | `regeln/mars.gd:80`, `regeln/mars.gd:279`, +2 |
| `breakthrough` | 0,41 | – | `regeln/mars.gd:78`, `regeln/mars.gd:288` |
| `venom` | 0,93 | – | `regeln/mars.gd:82`, `regeln/mars.gd:284`, +1 |
| `aim` | 0,64 | – | `regeln/mars.gd:84`, `regeln/mars.gd:286` |

## kennungen

- **Regel** (`DESIGN-BRS.md` „12. Namen“): Stirge, Ockergallerte, Grottenschrat (Krogg), Hobgoblin (Grak) – Riesenegel, Säureschnecke, Bärenschrat, Goblin-Hauptmann (Zwischennamen Blutflügler, Ockerschleim entfallen; 348.12c A, 1473 [1473.namen])
- **Herkunft der Zahlen:** 870.3 (649a Schritt 1): Kennung im Spiel -> Art (Zeile in 'monster'), Anzeigename (DESIGN-BRS.md 12, STORY-BRS-OBERFLAECHE.md [870.15.namen.monster]), Gruppe; interne Kennungen bleiben. Modell und Bewegung: Figurenkatalog 649.2. 1385 (649b A Build 1): die übrigen Felder spiegeln Listen im Code (kartengruppe, jaeger, lauerer, ruhe, sitz: streuner.gd GRUPPE, JAEGER, LAUERER, RUHE_KARTE, SITZ_KARTE; vierbeiner, felle, kopf, schatten, groesse_modell: figur.gd VIERBEINER, ERSATZ_FELLE, ERSATZ_KOPF, ERSATZ_SCHATTEN, ART_GROESSE; groesse_kampfort: kampfort.gd ART_SIZE); der Code liest sie noch nicht (Build 2), tools/figurenpruefung.py hält beide gleich
- **Gelesen von:** `regeln/brs.gd`, `regeln/tabellen.gd`

| Eintrag | art | de | en | gruppe | kartengruppe | ruhe | vierbeiner | felle | kopf | schatten | groesse_modell | groesse_kampfort | jaeger | sitz | lauerer |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| giant_rat | Riesenratte | Riesenratte | Giant Rat | Tier | RATTE | Lefzen | ja | braun, grau, schwarz | 0,4 | 0,3, 0,85, -0,08 | 2 | 0,7576 |  |  |  |
| kobold | Kobold | Kobold | Kobold | Kobold | KOBOLDS |  |  |  |  |  |  |  | ja |  |  |
| stirge | Riesenegel | Riesenegel | Giant Leech | Tier | LEECHES | Umsehen | ja |  |  |  |  |  |  |  |  |
| wolf | Wolf | Wolf | Wolf | Tier | RUDEL | Lefzen, UmsehenL, UmsehenR, Scharren, Hecheln, Knurren | ja |  |  |  |  |  | ja | HockeUmsehenL, HockeUmsehenR, HockeHecheln, HockeKnurren |  |
| boar | Wildschwein | Wildschwein | Boar | Tier | BOARS | Fressen | ja | dunkel, grau, rost |  |  |  | 1,0526 | ja |  |  |
| giant_centipede | Riesen-Hundertfüßer | Riesen-Hundertfüßer | Giant Centipede | Tier | CENTIPEDES |  | ja |  |  |  |  |  |  |  |  |
| goblin | Goblin | Goblin | Goblin | Goblin | GOBLINS |  |  |  |  |  |  |  | ja |  |  |
| goblin_archer | Goblin-Späher | Goblin-Späher | Goblin Scout | Goblin | SCOUTS |  |  |  |  |  |  |  | ja |  |  |
| skeleton | Skelett | Skelett | Skeleton | Untoter | SKELETT |  |  |  |  |  |  |  | ja |  |  |
| zombie | Wiedergänger | Wiedergänger | Revenant | Untoter | WIEDERGAENGER | Lauern |  |  |  |  |  |  | ja |  |  |
| giant_bat | Riesenfledermaus | Riesenfledermaus | Giant Bat | Tier | FLEDERMAUS | Lefzen | ja | braun, schwarz, grau | 0,98 | 0,9, 0,5, -0,04 |  | 0,7576 |  |  | ja |
| goblin_shaman | Goblin-Schamane | Goblin-Schamane | Goblin Shaman | Goblin | SHAMANS |  |  |  |  |  |  |  | ja |  |  |
| giant_spider | Riesenspinne | Riesenspinne | Giant Spider | Tier | SPINNE | Lefzen |  |  |  |  |  |  |  |  | ja |
| ghoul | Grabhund | Grabhund | Grave Hound | Untoter | GRABHUND | Lefzen, Umsehen |  |  |  |  |  |  | ja |  |  |
| ochre_jelly | Säureschnecke | Säureschnecke | Acid Slug | Tier | SLUGS | Umsehen | ja |  |  |  |  |  |  |  | ja |
| bugbear | Krogg | Krogg der Grobian | Krogg the Brute | Bärenschrat | KROGG |  |  |  |  |  |  |  |  |  |  |
| dire_wolf | Grimmzahn | Grimmzahn, der Leitwolf | Grimfang, the Pack Leader | Tier | GRIMM | Lefzen, UmsehenL, UmsehenR, Scharren, Hecheln, Knurren |  |  |  |  | 1,75 |  |  | HockeUmsehenL, HockeUmsehenR, HockeHecheln, HockeKnurren |  |
| hobgoblin_captain | Grak | Hauptmann Grak | Captain Grak | Goblin-Hauptmann | GRAK |  |  |  |  |  |  |  |  |  |  |

## fx

- **Herkunft der Zahlen:** 623.2 (623 E, 623.8 A Szene 2 Wolfskampf): je Anlass der Effekt im Kampf, Zuordnung LISTE-EFFEKTE.md; Pakete nur im Bau (godot.yml, Lizenz: nie ins Repo), fehlt eines, bleibt es wie bisher. art: teilchen (Szene des Pakets), spur (Trail3D-Stil, R3), geschoss (R2). Gedämpft (623.8 A): glanz = Faktor auf emission_energy, grau = Anteil Richtung ton (Helligkeit bleibt), hell = Faktor auf die Farbe, lichter false = Punktlichter weg (am Handy je Licht teuer), weg = Knoten weg; groesse in m je 1,8 m Körperhöhe
- **Gelesen von:** `kampf/treffer_fx.gd`

### fx.anlass

Gelesen in: `kampf/treffer_fx.gd:32`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `treffer` | blut | – | – |
| `kritisch` | kritisch | – | – |
| `parade` | parade | – | – |
| `ausweichen` | luftzug | – | – |

### fx.waffengruppe

Gelesen in: `kampf/treffer_fx.gd:37`

#### fx.waffengruppe.Faustkampf

#### fx.waffengruppe.Dolche

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `hieb` | klingenspur | – | – |

#### fx.waffengruppe.Einhänder

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `hieb` | klingenspur | – | – |

#### fx.waffengruppe.Zweihänder

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `hieb` | klingenspur | – | – |

#### fx.waffengruppe.Stangenwaffen

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `hieb` | klingenspur | – | – |

#### fx.waffengruppe.Stumpfe Waffen

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `treffer` | staubschlag | – | – |

#### fx.waffengruppe.Wurfwaffen

#### fx.waffengruppe.Bogen

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `geschoss` | pfeilspur | – | – |

#### fx.waffengruppe.Armbrust

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `geschoss` | pfeilspur | – | – |

### fx.zauber

Gelesen in: `kampf/treffer_fx.gd:45`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `MISSILES` | arkan | – | – |
| `BOMB_SMOKE` | rauch | – | – |

### fx.zustand

Gelesen in: `kampf/treffer_fx.gd:49`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `BURN` | brennend | – | – |
| `POISON` | vergiftet | – | – |
| `BLEED` | blutend | – | – |
| `STUN` | betaeubt | – | – |
| `SLOW` | verlangsamt | – | – |

### fx.monster

Gelesen in: `kampf/treffer_fx.gd:41`

| Eintrag | sprung |
|---|---|
| wolf | staubschlag |
| dire_wolf | staubschlag |

### fx.effekte

Gelesen in: `kampf/treffer_fx.gd:27`

| Eintrag | art | pfad | farbe | energie | breite | shader | glanz | grau | ton | hell | groesse | lichter | weg |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| klingenspur | spur | res://addons/reeboo_trails/presets/steel_slash.tres | 0,86, 0,84, 0,78, 0,85 | 0,9 | 1 | body_alpha 0,7; edge_width 0,06 |  |  |  |  |  |  |  |
| luftzug | spur | res://addons/reeboo_trails/presets/dash_wind.tres | 0,7, 0,7, 0,66, 0,3 | 0,35 | 0,5 |  |  |  |  |  |  |  |  |
| pfeilspur | spur | res://addons/reeboo_trails/presets/arrow_streak.tres | 0,8, 0,77, 0,7, 0,55 | 0,55 |  |  |  |  |  |  |  |  |  |
| blut | teilchen | res://addons/reeboo_vfx/pack3_effects/blood_hit.tscn |  |  |  |  | 1 | 0,15 | 0,45, 0,02, 0,03 | 0,8 | 0,6 |  |  |
| kritisch | teilchen | res://addons/reeboo_vfx/effects/critical_hit.tscn |  |  |  |  | 0,3 | 0,55 | 0,85, 0,62, 0,3 |  | 0,55 | nein |  |
| parade | teilchen | res://addons/reeboo_vfx/effects/parry_block.tscn |  |  |  |  | 0,3 | 0,75 | 0,9, 0,74, 0,45 |  | 0,25 | nein | Flash, Ring, Arc, Shield |
| staubschlag | teilchen | res://addons/reeboo_vfx/effects/dust_impact.tscn |  |  |  |  | 0,8 | 0,3 | 0,55, 0,48, 0,38 | 1,25 | 0,3 | nein | Flash, Ring, Wave |
| arkan | geschoss | res://addons/reeboo_projectiles/elements/arcane/arcane_projectile.tscn |  |  |  |  |  |  |  |  |  |  |  |
| rauch | teilchen | res://addons/reeboo_vfx/effects/smoke_poof.tscn, res://addons/reeboo_vfx/pack3_effects/smoke_poof.tscn |  |  |  |  |  |  |  |  |  |  |  |
| brennend | teilchen | res://addons/reeboo_vfx/effects/burning.tscn |  |  |  |  |  |  |  |  |  |  |  |
| vergiftet | teilchen | res://addons/reeboo_vfx/status_effects/poisoned.tscn |  |  |  |  |  |  |  |  |  |  |  |
| blutend | teilchen | res://addons/reeboo_vfx/status_effects/bleeding.tscn |  |  |  |  |  |  |  |  |  |  |  |
| betaeubt | teilchen | res://addons/reeboo_vfx/status_effects/shocked.tscn |  |  |  |  |  |  |  |  |  |  |  |
| verlangsamt | teilchen | res://addons/reeboo_vfx/status_effects/chilled.tscn |  |  |  |  |  |  |  |  |  |  |  |

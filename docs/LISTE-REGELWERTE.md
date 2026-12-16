# Regelwerte (erzeugt, nicht von Hand ändern)

Nachschlagen (969, Chef 11.11., 15:49): jede Zahl des Bornimer Rollenspielsystems, mit der das Spiel heute rechnet, je Block die Regel als Satz (`DESIGN-BRS.md`), Formel und Erläuterung, die heutige Zahl und wo sie im Spiel gelesen wird. Aus `tools/sim444/werte.json` mit `python3 tools/regelwerte.py`.

**Stand:** `werte.json` aus Commit `ca88d5b` auf `main`; 34 Blöcke.

- **Ändern:** nur in `werte.json` auf einem Arbeitszweig (das Spiel liest die Datei, also testet der Chef); nach dem Mischen auf `main` das Werkzeug laufen lassen und die Seite committen. Wer Einfluss nehmen will, nennt Block und Wert (z. B. `ueben.bedarf_teiler`).
- **Herkunft** je Block: N = Nachschlagewerk DESIGN-BRS.md, B = LISTE-BESTIARIUM.md 'Werte 2.0', A = Annahme (im Nachschlagewerk ohne Zahl, hier gesetzt, damit gerechnet werden kann).
- **wirkt in:** Fundstellen des Schlüssels in Dateien, die den Block lesen (Spielcode ohne Tests, dazu die Simulation `tools/sim444`); Pfade unter `godot/`, „Sim.“ = die Simulation `tools/sim444` liest den Wert auch; „–“ heißt: im Code nicht unter diesem Namen gefunden (oft nur Simulation, über eine Hilfsfunktion gelesen oder noch nicht gebaut).

**Blöcke:** [lauf](#lauf), [kerbe](#kerbe), [held](#held), [kampf](#kampf), [proben](#proben), [gegenwirkung](#gegenwirkung), [erfahrung](#erfahrung), [ueben](#ueben), [waffen](#waffen), [schulen](#schulen), [zauber](#zauber), [handlungen](#handlungen), [ruestungen](#ruestungen), [herkuenfte](#herkuenfte), [monster](#monster), [arena](#arena), [merkmale](#merkmale), [wirtschaft](#wirtschaft), [fortschritt](#fortschritt), [erschaffung](#erschaffung), [absichten](#absichten), [rast_1046](#rast_1046), [kampftraenke](#kampftraenke), [kampftasche](#kampftasche), [welt](#welt), [zustaende](#zustaende), [gegenstaende](#gegenstaende), [tragkraft](#tragkraft), [rueckenschild](#rueckenschild), [gang_volk](#gang_volk), [monsterregeln](#monsterregeln), [absicht_zusatz](#absicht_zusatz), [kennungen](#kennungen), [fx](#fx)

## lauf

- **Herkunft der Zahlen:** Auftrag 444: je Fall 1000 Kaempfe; Fortschritt: Laeufe je Herkunft (A)
- **Gelesen von:** `regeln/kerbe.gd`, `tools/sim444/sim.py`, `tools/sim444/handlungen.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `kaempfe_je_fall` | 1000 | – | Sim. |
| `fortschritt_laeufe` | 400 | – | Sim. |
| `stufen` | 1, 2, 3, 4, 5, 6 | – | Sim. |
| `zufallskeim` | 444 | – | Sim. |
| `max_runden` | 60 | – | `regeln/kerbe.gd:152`, Sim. |

## kerbe

- **Herkunft der Zahlen:** 930.6 (DESIGN-GLUT.md 3-5, Bauplan 10 Stufe 1): Kerbensystem, Regelkern regeln/kerbe.gd hinter dem Schalter an (false: alter Kampf bis zur Abnahme; ersetzt: an, im ganzen Spiel seit Testbuild 313, abgenommen Chef 09.12., 12:14, PROJEKTPLAN 2.3 „Kerben am Gerät“); Zahlen aus der Rechnung tools/sim444/glut2.py (930.5, nachgerechnet Sokrates 14.11., 20:45), alles A bis zum Test des Chefs
- **Gelesen von:** `regeln/ebene.gd`, `regeln/kerbe.gd`, `skripte/menue.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `an` | ja | – | `regeln/kerbe.gd:51`, `skripte/menue.gd:1366`, +1 |
| `held` | 3 | – | `regeln/kerbe.gd:66`, `regeln/kerbe.gd:374`, +6 |
| `gegner` | 2 | Regel 17, 21 (glut2.py planen, gegner_zug): wer lauert (Kobold, solange der Held nicht nah ist, einen Zug; Grak und Kobold mit uebrigen Kerben nach dem Schlag); Wahl der Ansage je Art in Anteilen; Spaeher bleibt weit; Prankenhieb (Krogg, 3 Kerben, Ring, Wehr hilft nicht, schleudert auf fern, danach offen); Netz (Spinne aus fern, Ring, Treffer zieht heran und nimmt eine Kerbe); Schamane heilt um schamane_heilung, sammelt Kraft (naechster Schlag eines anderen gross) | `regeln/kerbe.gd:71`, `regeln/kerbe.gd:374` |
| `boss` | 3 | – | `regeln/kerbe.gd:71`, `regeln/kerbe.gd:404`, +1 |
| `mindestens` | 1 | – | `regeln/kerbe.gd:66` |
| `schritt` | 1 | – | `regeln/kerbe.gd:644`, `regeln/kerbe.gd:661`, +20 |
| `schuss_felder` | 2 | – | `regeln/kerbe.gd:206` |
| `loesen` | 1 | – | `regeln/kerbe.gd:580`, `regeln/kerbe.gd:601`, +13 |
| `tun` | 1 | – | `regeln/kerbe.gd:40`, `regeln/kerbe.gd:97`, +27 |
| `tun_schwer` | 2 | – | `regeln/kerbe.gd:97` |
| `trank` | 1 | – | `regeln/kerbe.gd:1021`, `regeln/kerbe.gd:1056`, +5 |
| `kraft_schoepfen` | 1 | – | `regeln/kerbe.gd:699`, `regeln/kerbe.gd:1209` |
| `fliehen` | 3 | – | `regeln/kerbe.gd:33` |
| `schwer` | Glutstrahlen, Flammenfächer, Glutkugel, Wuchtschlag, Schädelstoß, Durchschlag, Zwei auf einmal, Schildstoß | – | `regeln/kerbe.gd:97` |
| `vertiefen` | 0,25 | Regel 7: je uebrige Kerbe im Tun dieses Zugs Schaden mal (1 + vertiefen); 930.5: 15 % zu schwach, 25 % am ausgeglichensten | `regeln/kerbe.gd:102`, `regeln/kerbe.gd:547`, +6 |
| `antwort_anteil` | 0,5 | Regel 7, 8: Gegenschlag und Wachschuss mit antwort_anteil des Schadens, nie kritisch, voll ab antwort_voll_ab der Waffenfertigkeit (Geselle); Wehr je Kerbe ein Schlag mit wehr_ungunst, gegen grosse Schlaege der Ring langsamer (Fenster mal wehr_ring_faktor, A) | `regeln/kerbe.gd:107` |
| `antwort_voll_ab` | 25 | – | `regeln/kerbe.gd:107` |
| `wehr_ungunst` | -25 | – | `regeln/kerbe.gd:1654` |
| `wehr_ring_faktor` | 1,5 | – | `regeln/kerbe.gd:1684` |
| `offen_faktor` | 1,25 | 1366 (1288b A, Chef 16.11.): wer in Gegenschlag steht, wenn ein grosser Schlag kommt, steht offen: Gunst fuer den Schlag (wie ungunst, umgekehrt), Schaden mal offen_faktor; Wehr gegen kleine Schlaege nur wehr_klein_anteil von wehr_ungunst (15 statt 25 Punkte) | `regeln/kerbe.gd:1660` |
| `wehr_klein_anteil` | 0,6 | – | `regeln/kerbe.gd:1654` |
| `gross_kosten` | 2 | Regel 2, 3, 6, 10, 11, 13: je weiteres Feld, Loesen aus nah, Tun, schweres Tun (festes Vertiefen ohne Schadensplus), Trank, Kraft schoepfen, Fliehen (alle Kerben) | `regeln/kerbe.gd:775`, `regeln/kerbe.gd:778`, +7 |
| `gross_faktor` | 1,6 | – | `regeln/kerbe.gd:1651`, `regeln/kerbe.gd:1897`, +2 |
| `ringe_je_gegnerzug` | 2 | Regel 9, 16: grosser Schlag kostet gross_kosten und kommt mit Ring, Schaden mal gross_faktor; hoechstens ringe_je_gegnerzug Ringe je Gegnerzug, weitere ohne Ring | `regeln/kerbe.gd:1679` |
| `taumeln_anteil` | 0,2 | Regel 19 (1352a A, Chef 16.11.): verliert ein Gegner seit seiner Ansage eines grossen Schlags diesen Anteil seines Lebens (jeder Schaden), geht der Schlag ins Leere | `regeln/kerbe.gd:1977` |
| `gold_ab_stufe` | 4 | Regel 12: ab Heldenstufe, einmal je Kampf, nach perfektem Ring oder Leben unter dem Anteil; vierte Kerbe im naechsten Zug | `regeln/kerbe.gd:387` |
| `gold_unter_leben` | 0,5 | – | `regeln/kerbe.gd:1619` |
| `ungunst` | -25 | Fledermaus flattert (Tun des Helden mit Ungunst, Antworten ohne); nach dem Prankenhieb ist Krogg offen (naechstes Tun mit Gunst): 25 Punkte wie Umreissen | `regeln/kerbe.gd:1519`, `regeln/kerbe.gd:1521`, +1 |
| `lauern_arten` | Kobold, Grak | – | `regeln/kerbe.gd:1949` |
| `anspringen_arten` | Wolf, Grimmzahn | Chef 08.12., 22:50 (4A; DESIGN-AKTIONSPUNKTE 340): der grosse Schlag dieser Arten heisst Anspringen und reisst um (merkmale umreissen: eine Kerbe weniger, naechster Angriff Ungunst); glut2.py kennt es nicht | `regeln/kerbe.gd:787` |
| `atemlos_minus` | 1 | Chef 08.12., 22:50 (1A): wer atemlos in den Kampf rennt, beginnt den ersten Zug mit so vielen Kerben weniger (alt Initiative -25); A, bis 444 misst | `regeln/kerbe.gd:430` |

- **haushalt:** Regel 1, 15: Kerben je Zug Held, gewoehnlicher Gegner, Boss; nie unter mindestens (Umreissen, Netz nehmen je eine)
- **arena:** 2152, abgeleitet, vorläufig bis zum Testbuild Kampf (Sokrates 01.12., 03:10 auf 2152-Ü5): ein Feld (freier Schritt, weiteres Feld je Kerbe, Lösen, Netz, Absetzen) ist eine Abstandsstufe in Metern der Arena, Länge = Lücke vom Stellplatz bis nah (Held allein gegen Vierbeiner vorn allein, arena.gd), im Code aus der Geometrie berechnet (kerbe.gd feld_m), keine freie Zahl; Schussweite (Wachschuss, Grenze fern/weit) = nah + schuss_felder Felder; Wachschuss je Kerbe ein Schuss vor jedem Feld in Schussweite

### kerbe.frei

Gelesen in: `regeln/ebene.gd:920`, `regeln/ebene.gd:940`, +17

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schnell` | 2 | – | `regeln/kerbe.gd:83`, `regeln/kerbe.gd:583`, +1 |
| `normal` | 1 | – | `regeln/ebene.gd:29`, `regeln/ebene.gd:281`, +3 |
| `langsam` | 0 | – | `regeln/kerbe.gd:83`, `regeln/kerbe.gd:1006` |

### kerbe.held_tempo

Gelesen in: `regeln/kerbe.gd:76`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schnell_ab_gewandtheit` | 6 | – | `regeln/kerbe.gd:79` |
| `stufe_weniger` | Schwere Rüstung | – | `regeln/kerbe.gd:78` |

### kerbe.tempo_gegner

Gelesen in: `regeln/ebene.gd:281`, `regeln/kerbe.gd:87`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Riesenratte` | schnell | – | – |
| `Kobold` | normal | – | `regeln/kerbe.gd:768`, `regeln/kerbe.gd:1389` |
| `Riesenegel` | schnell | – | – |
| `Wolf` | schnell | – | – |
| `Wildschwein` | schnell | – | – |
| `Riesen-Hundertfüßer` | normal | – | – |
| `Goblin` | normal | – | – |
| `Goblin-Späher` | normal | – | `regeln/kerbe.gd:392` |
| `Skelett` | normal | – | – |
| `Wiedergänger` | langsam | – | – |
| `Riesenfledermaus` | schnell | – | `regeln/kerbe.gd:773`, `regeln/kerbe.gd:1518`, +1 |
| `Goblin-Schamane` | normal | – | `regeln/kerbe.gd:756`, `regeln/kerbe.gd:960`, +1 |
| `Riesenspinne` | normal | – | `regeln/kerbe.gd:765`, `regeln/kerbe.gd:1883`, +1 |
| `Grabhund` | normal | – | – |
| `Säureschnecke` | langsam | – | – |
| `Krogg` | normal | – | `regeln/kerbe.gd:783` |
| `Grimmzahn` | schnell | – | `regeln/kerbe.gd:1807` |
| `Grak` | normal | – | `regeln/kerbe.gd:775` |

### kerbe.lesen

Gelesen in: `regeln/kerbe.gd:112`, `regeln/kerbe.gd:119`, +1

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `basis` | 2 | – | `regeln/kerbe.gd:122` |
| `teiler` | 4 | – | `regeln/kerbe.gd:122` |
| `spaehen_teiler` | 5 | – | `regeln/kerbe.gd:114` |
| `geselle` | 25 | – | `regeln/kerbe.gd:114` |
| `geselle_plus` | 1 | – | `regeln/kerbe.gd:122` |
| `mindestens_boss` | 1 | – | `regeln/kerbe.gd:124` |
| `groesse_ab` | 1 | – | `regeln/kerbe.gd:903` |
| `gegenwert_sonst` | 3 | – | `regeln/kerbe.gd:121` |

| Eintrag | Riesenratte | Wolf | Jungwolf | Wildschwein | Riesen-Hundertfüßer | Riesenspinne | Riesenfledermaus | Riesenegel | Goblin | Goblin-Späher | Goblin-Schamane | Kobold | Skelett | Wiedergänger | Grabhund | Säureschnecke | Krogg | Grimmzahn | Grak |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| gegenwert | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 3 | 3 | 3 | 3 | 4 | 4 | 4 | 2 | 6 | 6 | 8 |

### kerbe.taeuschen

Gelesen in: `regeln/kerbe.gd:743`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arten` | Goblin-Späher, Grimmzahn, Grak | – | `regeln/kerbe.gd:803` |
| `anteil` | 0,3 | – | `regeln/kerbe.gd:803` |

### kerbe.plan

Gelesen in: `regeln/kerbe.gd:392`, `regeln/kerbe.gd:406`, +8

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `gross_nah` | 0,35 | – | `regeln/kerbe.gd:781` |
| `gross_nah_halb` | 0,5 | – | `regeln/kerbe.gd:782` |
| `gross_fern` | 0,4 | – | `regeln/kerbe.gd:778` |
| `prankenhieb` | 0,5 | – | `regeln/kerbe.gd:140`, `regeln/kerbe.gd:783`, +5 |
| `prankenhieb_kosten` | 3 | – | `regeln/kerbe.gd:783`, `regeln/kerbe.gd:797`, +2 |
| `schamane_heilen` | 0,6 | – | `regeln/kerbe.gd:758` |
| `schamane_heilen_unter` | 0,6 | – | `regeln/kerbe.gd:757` |
| `schamane_kraft` | 0,35 | – | `regeln/kerbe.gd:760` |
| `schamane_heilung` | 8 | – | `regeln/kerbe.gd:1851` |
| `spaeher_weit` | ja | – | `regeln/kerbe.gd:392` |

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
| `mana_basis` | 10 | – | `regeln/brs_held.gd:270`, `regeln/mars.gd:751`, Sim. |
| `mana_je_wille` | 5 | – | `regeln/brs_held.gd:270`, `regeln/mars.gd:751`, +1, Sim. |
| `mana_nach_sieg_je_wille` | 0,5 | 1411 A (Chef 16.11., 19:32): nach jedem gewonnenen Kampf Mana + Wille x 0,5, aufgerundet, hoechstens bis zum Hoechstwert (1478) | `regeln/brs_held.gd:278`, Sim. |
| `kapitelgrenze` | 6 | – | `regeln/brs.gd:160`, Sim. |
| `rangdecken_kapitel` | 24, 49 | Kapitel 1: Anfaenger bis 24, Bewaehrungsprobe, dann Geselle bis 49 (N 3, N 5 Tabelle 'Kapitel als Takt') | `regeln/brs_fertigkeit.gd:18`, Sim. |

## kampf

- **Regel** (`DESIGN-BRS.md` „Entwurf A zur Entscheidung: Rechenmodelle für den Kampf“): Gemeinsam ist allen: Schaden = (Waffe + Grundwert + Fertigkeit) × Faktor − Rüstung, kleine Streuung.
- **Regel** (`DESIGN-BRS.md` „4. Heldenstufe und Erfahrung“): Wahrnehmung – Trefferchance im Fernkampf + 1 Prozentpunkt je Punkt
- **Herkunft der Zahlen:** Modell D (N Entwurf A) und N 4; Streuung und Erstschlag A
- **Gelesen von:** `regeln/brs.gd`, `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, `regeln/kerbe.gd`, `regeln/mars.gd`, `skripte/menue.gd`, `tools/sim444/sim.py`, `tools/sim444/handlungen.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `trefferchance_basis` | 70 | – | `regeln/brs.gd:78`, Sim. |
| `trefferchance_je_punkt` | 0,5 | – | `regeln/brs.gd:78`, `regeln/mars.gd:3076`, Sim. |
| `trefferchance_min` | 5 | – | `regeln/brs.gd:79`, Sim. |
| `trefferchance_max` | 95 | – | `regeln/brs.gd:79`, Sim. |
| `stufenfaktor_je_stufe` | 0,1 | – | `regeln/brs.gd:73`, Sim. |
| `fertigkeit_im_schaden_je_punkt` | 0,01 | – | `regeln/brs.gd:89`, `regeln/brs_held.gd:311`, Sim. |
| `ruestungsfertigkeit_im_abzug_je_punkt` | 0,01 | – | `regeln/brs_held.gd:359`, `regeln/brs_kampf.gd:169`, +1, Sim. |
| `abzug_deckel` | 0,5 | 481.2 A (Chef 15.11., 12:44): Rüstung und Schild ziehen höchstens diesen Anteil eines Treffers ab, für Helden und Gegner | `regeln/brs.gd:110`, Sim. |
| `ruestung_faengt_ganz` | ja | (10) Chef 15.12., 13:51 „67. Ich folge deinem Rat. Also A und der kritische Treffer schlägt zu.“; 13:52 „Rüstung fängt ab, wenn der Rüstungswert höher ist als der Schadenswert“: ist der Abzug höher als der Schaden, 0 Schaden (der Deckel gilt dann nicht), außer beim kritischen Treffer (docs/regeln/kampf-ebene-nachtraege.md 22) | `regeln/brs.gd:105`, Sim. |
| `glueckstreffer_anteil` | 0,01 | – | `regeln/brs.gd:87`, `regeln/brs_kampf.gd:190`, Sim. |
| `kritisch_faktor` | 1,5 | 952 D (Chef 11.11., 20:03): kritisch in Prozent = zweiter Grundwert x Fertigkeit / 50, nie der Grundwert des Schadens; welcher Grundwert: 'kritisch' je Waffengruppe und Schule (null = nie kritisch) | `regeln/brs.gd:91`, `regeln/mars.gd:3165`, Sim. |
| `kritisch_je_punkt` | 1 | – | `regeln/brs_held.gd:302`, Sim. |
| `kritisch_fertigkeit_teiler` | 50 | – | `regeln/brs_held.gd:302`, Sim. |
| `ausweichen_je_gewandtheit` | 2 | – | `regeln/brs_kampf.gd:160`, `skripte/menue.gd:486`, Sim. |
| `fernkampf_treffer_je_wahrnehmung` | 1 | – | `regeln/kerbe.gd:1515`, `regeln/mars.gd:3154`, +1, Sim. |
| `parieren_anteil_waffenfertigkeit` | 0,5 | – | `regeln/brs_kampf.gd:144`, Sim. |
| `streuung` | 0,2 | A: Schaden x gleichverteilt 0,8 bis 1,2 ('kleine Streuung') | `regeln/brs.gd:92`, `regeln/mars.gd:1674`, Sim. |
| `held_schlaegt_zuerst` | ja | – | – |
| `schaden_runden` | ja | – | `regeln/brs.gd:114`, Sim. |
| `leicht_ab` | 4 | 870.6 (LISTE-UMZUG-BRS.md 5: leichter Gegner nach Stufenunterschied statt Herausforderungsgrad): ab so vielen Heldenstufen ueber dem staerksten Gegner (kein Boss) ist der Kampf leicht; der Held verliert dann nur die Haelfte, ab 'leicht_null_ab' nichts (alt EASY_GAP 4, 7, 10 nach CR, A) | `regeln/mars.gd:533` |
| `leicht_halb_ab` | 7 | – | `regeln/mars.gd:846` |
| `leicht_null_ab` | 10 | – | `regeln/mars.gd:846` |

- **erstschlag:** A: Held beginnt jede Runde; Hinterhalt (Schleichen) nicht gerechnet

| Eintrag | quarterstaff | staff |
|---|---|---|
| paradewert_ding | 5 | 5 |

## proben

- **Regel** (`DESIGN-BRS.md` „7. Kampf“): (5) Proben als Prozent wie die Trefferchance: Initiative und Flucht nach Gewandtheit, Abwehrprobe mit Zähigkeit (Gift, Krankheit), Wille (Furcht, Zauber), Gewandtheit (Flächen)
- **Herkunft der Zahlen:** 870.5 (870a 5 A, DESIGN-BRS.md 7): Proben als Prozent wie die Trefferchance; alle Zahlen vorlaeufig (A, Jerry), die Simulation kennt sie noch nicht; Werte-Vorlage an den Chef vor B1
- **Gelesen von:** `regeln/mars.gd`, `skripte/geschichte.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `basis` | 50 | – | `regeln/mars.gd:696`, `regeln/mars.gd:726` |
| `je_punkt` | 5 | – | `regeln/brs_held.gd:368`, `regeln/mars.gd:696`, +2 |
| `je_stufe` | 5 | – | `regeln/mars.gd:697`, `regeln/mars.gd:716`, +2, Sim. |
| `min` | 5 | – | `regeln/mars.gd:698`, `regeln/mars.gd:1403`, +2, Sim. |
| `max` | 95 | – | `regeln/mars.gd:698`, `regeln/mars.gd:1403`, +2, Sim. |
| `gegner_grundwert` | 5 | – | `regeln/mars.gd:689` |
| `abwehr_mitte` | 11 | Abwehrprobe gegen einen Zustand mit Zaehigkeit (Gift, Betaeubung, Blindheit), Wille oder Gewandtheit gegen den staerksten stehenden Gegner; je Punkt Schwere des alten Rettungswurfs ueber abwehr_mitte ein Grundwertpunkt mehr dagegen | `regeln/mars.gd:2094` |
| `initiative_streuung` | 100 | Reihenfolge nach je_punkt x Gewandtheit + je_stufe x Stufe + Zufall 0 bis initiative_streuung; ausser Atem minus initiative_atemlos | `regeln/mars.gd:717` |
| `initiative_atemlos` | 25 | – | `regeln/mars.gd:719` |
| `einschuechtern_basis` | 5 | – | `regeln/mars.gd:1401` |
| `einschuechtern_je_punkt` | 1 | – | `regeln/mars.gd:1401` |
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
| `rasend_schaden` | 1,5 | – | `regeln/mars.gd:2442` |
| `blut_schaden` | 1,5 | – | `regeln/mars.gd:2444` |
| `teilen_leben` | 0,5 | – | `regeln/mars.gd:3374` |

## erfahrung

- **Regel** (`DESIGN-BRS.md` „4. Heldenstufe und Erfahrung“): Deckel: Höchstens 40 Prozent der Erfahrung für die nächste Stufe dürfen aus Fertigkeitsaufstiegen stammen.
- **Regel** (`DESIGN-BRS.md`, Tabelle): Heldenstufe – Leben, Größenordnung im Kampf, Zugang zu Gebieten – 1, 2, 3 …; jedes Kapitel setzt eine Grenze (weich, bis zwei darüber) – Erfahrung aus Kampf, Quests, Story und Fertigkeitsaufstiegen. Bis zur nächsten Stufe 100 × jetzige Stufe; Sieg 10 × Gegnerstufe² (Boss × 3; Held höher um d: × (1 − d/9), ab 9 null; Gegner höher um d: × (1 + d/10), höchstens × 2); Topf je Gebiet 10 × Stufe² je Art, leer 10 %; je 5 Fertigkeitspunkte 20 × Heldenstufe, höchstens 40 % einer Stufe; Bewährungsprobe 25 × Heldenstufe; über der Kapitelgrenze ein Viertel (Regelwerte erfahrung, Seite 969)
- **Herkunft der Zahlen:** N 4 Tabelle 'Zahlen fuer die Simulation', Modell D; Fertigkeits- und Proben-Erfahrung A
- **Gelesen von:** `regeln/brs.gd`, `regeln/brs_fertigkeit.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `je_gegner_faktor` | 10 | – | `regeln/brs.gd:141`, `regeln/brs.gd:175`, Sim. |
| `boss_faktor` | 3 | – | `regeln/brs.gd:143`, Sim. |
| `bis_naechste_stufe_je_stufe` | 100 | – | `regeln/brs.gd:165`, Sim. |
| `hoeher_null_ab` | 9 | – | `regeln/brs.gd:147`, Sim. |
| `tiefer_teiler` | 10 | – | `regeln/brs.gd:149`, Sim. |
| `tiefer_hoechstens` | 2 | – | `regeln/brs.gd:149`, Sim. |
| `fertigkeit_schritt` | 5 | A: je 5 Punkte Fertigkeitsaufstieg 20 x Heldenstufe Erfahrung (bei Stufe 1 also 20 von 100) | `regeln/brs_fertigkeit.gd:92`, Sim. |
| `fertigkeit_schritt_erfahrung_je_heldenstufe` | 20 | – | `regeln/brs_fertigkeit.gd:93`, Sim. |
| `fertigkeit_deckel` | 0,4 | – | `regeln/brs.gd:200`, `regeln/brs.gd:220`, Sim. |
| `probe_erfahrung_je_heldenstufe` | 25 | A: Bewaehrungsprobe bestanden = 25 x Heldenstufe Erfahrung (Tat) | `regeln/brs_fertigkeit.gd:115`, Sim. |
| `weich_stufen` | 2 | N 4, E 18: ab der Kapitelgrenze bis zu 2 Stufen darueber, dort nur ein Viertel der Erfahrung (472; die Simulation rechnet noch mit harter Grenze) | `regeln/brs.gd:161` |
| `weich_faktor` | 0,25 | – | `regeln/brs.gd:198` |
| `topf_rest_anteil` | 0,1 | E 19, E 21: Topf je Gebiet = 10 x Stufe^2 jeder Art des Gebiets einmal (ohne Bosse, A); leer: nur noch dieser Anteil (A, 'kleiner Anteil', 'kaum'); 472 | `regeln/brs.gd:192` |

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

Gelesen in: `regeln/kerbe.gd:989`, `regeln/mars.gd:236`, +3, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schule` | Heilmagie | – | `regeln/brs_held.gd:517`, `regeln/kerbe.gd:1508`, +4, Sim. |
| `heilung` | 6 | Heilung = (6 + Wille) x (1 + Heilmagie / 100), wenn Leben unter der Haelfte | `regeln/mars.gd:2045`, Sim. |
| `kosten` | 5 | – | `regeln/kerbe.gd:917`, `regeln/kerbe.gd:987`, +3, Sim. |
| `heilen_unter` | 0,5 | – | `regeln/kerbe.gd:989`, Sim. |
| `je_kampf` | 2 | – | `regeln/mars.gd:666`, `regeln/mars.gd:990`, Sim. |

### zauber.Bannschild

Gelesen in: `regeln/kerbe.gd:987`, `regeln/mars.gd:236`, +1, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schule` | Schutzmagie | – | `regeln/brs_held.gd:517`, `regeln/kerbe.gd:1508`, +4, Sim. |
| `ruestung` | 2 | – | `regeln/brs_held.gd:530`, `regeln/brs_held.gd:535`, +12, Sim. |
| `kosten` | 4 | – | `regeln/kerbe.gd:917`, `regeln/kerbe.gd:987`, +3, Sim. |

- **bannschild:** A: einmal je Kampf in Runde 1, Ruestung +2, Abzug mit Schutzmagie als Fertigkeit

### zauber.Arkanpfeil

Gelesen in: `regeln/mars.gd:235`, `regeln/mars.gd:239`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schule` | Evokation | – | `regeln/brs_held.gd:517`, `regeln/kerbe.gd:1508`, +4, Sim. |
| `schaden` | 5 | – | `regeln/brs_held.gd:310`, `regeln/brs_held.gd:565`, +16, Sim. |
| `kosten` | 3 | – | `regeln/kerbe.gd:917`, `regeln/kerbe.gd:987`, +3, Sim. |
| `art` | zauber | – | `regeln/brs_held.gd:331`, `regeln/brs_held.gd:343`, +35, Sim. |
| `typ` | – | – | `regeln/kerbe.gd:1556`, `regeln/kerbe.gd:1563`, +8, Sim. |
| `ab` | 10 | – | `regeln/brs_held.gd:512`, `regeln/brs_held.gd:517`, +2 |
| `ziele` | eins | – | `regeln/kerbe.gd:581`, `regeln/kerbe.gd:595`, +3 |

- **arkan:** ohne Schadensart: keine Schwaeche, keine Staerke

### zauber.Arkanhaut

Gelesen in: `regeln/mars.gd:236`, `regeln/mars.gd:240`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schule` | Schutzmagie | – | `regeln/brs_held.gd:517`, `regeln/kerbe.gd:1508`, +4, Sim. |
| `ruestung` | 2 | – | `regeln/brs_held.gd:530`, `regeln/brs_held.gd:535`, +12, Sim. |
| `kosten` | 5 | – | `regeln/kerbe.gd:917`, `regeln/kerbe.gd:987`, +3, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:512`, `regeln/brs_held.gd:517`, +2 |

- **arkanhaut:** A: bis Kampfende Ruestung +2 (mit Schutzmagie wie Bannschild), zusammen mit Bannschild

### zauber.Beistand

Gelesen in: `regeln/mars.gd:236`, `regeln/mars.gd:241`, +1, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schule` | Heilmagie | – | `regeln/brs_held.gd:517`, `regeln/kerbe.gd:1508`, +4, Sim. |
| `treffer` | 25 | – | `regeln/brs_kampf.gd:183`, `regeln/kerbe.gd:710`, +7, Sim. |
| `runden` | 4 | – | `regeln/mars.gd:1687`, Sim. |
| `kosten` | 4 | – | `regeln/kerbe.gd:917`, `regeln/kerbe.gd:987`, +3, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:512`, `regeln/brs_held.gd:517`, +2 |

- **beistand:** A: eigene Trefferchance +25 Prozentpunkte fuer 4 Runden

## handlungen

- **Regel** (`DESIGN-BRS.md` „7. Kampf“): (3) Kampfhandlungen hängen an Fertigkeiten: für alle Kraft schöpfen (einmal je Kampf, Leben zurück)
- **Herkunft der Zahlen:** 870.3 (870a 3 A, DESIGN-BRS.md 7): Kampfhandlungen haengen an Fertigkeiten, frei ab Rang Geselle ('ab' 25 = erste Rangdecke + 1, held rangdecken_kapitel); Kraft schoepfen fuer alle; Namen STORY-BRS-KOENNEN.md [870.14.hand.*]; alle Zahlen A, gemessen mit 444 Teil 7, dann Chef
- **Gelesen von:** `regeln/brs_held.gd`, `regeln/mars.gd`, `tools/sim444/handlungen.py`

### handlungen.Wuchtschlag

Gelesen in: `regeln/mars.gd:221`, `regeln/mars.gd:227`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Zweihänder | – | `regeln/brs_held.gd:336`, `regeln/brs_held.gd:360`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:512`, `regeln/brs_held.gd:517`, +2 |
| `schaden_faktor` | 1,5 | – | `regeln/mars.gd:1711`, `regeln/mars.gd:1714`, +2, Sim. |
| `treffer` | -15 | – | `regeln/mars.gd:1714`, `regeln/mars.gd:1717`, +5, Sim. |

### handlungen.Schädelstoß

Gelesen in: `regeln/mars.gd:222`, `regeln/mars.gd:227`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Stumpfe Waffen | – | `regeln/brs_held.gd:336`, `regeln/brs_held.gd:360`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:512`, `regeln/brs_held.gd:517`, +2 |
| `treffer` | -10 | – | `regeln/mars.gd:1714`, `regeln/mars.gd:1717`, +5, Sim. |
| `betaeubt_chance` | 0,3 | – | `regeln/mars.gd:1721`, Sim. |
| `betaeubt_zuege` | 1 | – | `regeln/mars.gd:1722`, Sim. |

### handlungen.Durchschlag

Gelesen in: `regeln/mars.gd:223`, `regeln/mars.gd:229`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Armbrust | – | `regeln/brs_held.gd:336`, `regeln/brs_held.gd:360`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:512`, `regeln/brs_held.gd:517`, +2 |
| `ruestung_anteil` | 0,5 | – | `regeln/mars.gd:1727`, Sim. |

### handlungen.Zwei auf einmal

Gelesen in: `regeln/mars.gd:223`, `regeln/mars.gd:229`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Wurfwaffen | – | `regeln/brs_held.gd:336`, `regeln/brs_held.gd:360`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:512`, `regeln/brs_held.gd:517`, +2 |
| `wuerfe` | 2 | – | `regeln/mars.gd:1730`, Sim. |
| `schaden_faktor` | 0,6 | – | `regeln/mars.gd:1711`, `regeln/mars.gd:1714`, +2, Sim. |

### handlungen.Kraft schöpfen

Gelesen in: `regeln/mars.gd:221`, `regeln/mars.gd:226`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | – | – | `regeln/brs_held.gd:336`, `regeln/brs_held.gd:360`, +4, Sim. |
| `alle` | ja | – | `regeln/brs_held.gd:512`, `regeln/mars.gd:663`, Sim. |
| `ab` | 0 | – | `regeln/brs_held.gd:512`, `regeln/brs_held.gd:517`, +2 |
| `je_kampf` | 1 | – | `regeln/mars.gd:666`, `regeln/mars.gd:990`, Sim. |
| `heilung_anteil` | 0,25 | – | `regeln/mars.gd:1702`, Sim. |
| `unter` | 0,5 | – | `regeln/mars.gd:1082`, Sim. |

- **kraft:** einmal je Kampf, ganzer Zug: Leben + 25 % des Hoechstwerts, wenn unter der Haelfte

### handlungen.Finte

Gelesen in: `regeln/mars.gd:221`, `regeln/mars.gd:226`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Einhänder | – | `regeln/brs_held.gd:336`, `regeln/brs_held.gd:360`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:512`, `regeln/brs_held.gd:517`, +2 |
| `naechster_treffer` | 30 | – | `regeln/mars.gd:1706`, Sim. |

- **finte:** ganzer Zug ohne Schaden, der naechste Schlag +30 Prozentpunkte

### handlungen.Stich aus dem Hinterhalt

Gelesen in: `regeln/mars.gd:221`, `regeln/mars.gd:226`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Dolche | – | `regeln/brs_held.gd:336`, `regeln/brs_held.gd:360`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:512`, `regeln/brs_held.gd:517`, +2 |
| `schaden_faktor` | 1,5 | – | `regeln/mars.gd:1711`, `regeln/mars.gd:1714`, +2, Sim. |
| `nur_erster` | ja | – | – |

- **hinterhalt:** der erste eigene Schlag im Kampf (oder gegen einen Ueberraschten) x 1,5

### handlungen.Auf Abstand

Gelesen in: `regeln/mars.gd:222`, `regeln/mars.gd:227`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Stangenwaffen | – | `regeln/brs_held.gd:336`, `regeln/brs_held.gd:360`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:512`, `regeln/brs_held.gd:517`, +2 |
| `treffer` | -10 | – | `regeln/mars.gd:1714`, `regeln/mars.gd:1717`, +5, Sim. |
| `gegenstoss_faktor` | 0,5 | – | `regeln/mars.gd:2432`, Sim. |

- **abstand:** Schlag mit -10 Prozentpunkten, dazu Haltung bis zum naechsten Zug: wer den Helden im Nahkampf angreift, laeuft zuerst in die Spitze (Schlag x 0,5)

### handlungen.Griff

Gelesen in: `regeln/mars.gd:222`, `regeln/mars.gd:228`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Faustkampf | – | `regeln/brs_held.gd:336`, `regeln/brs_held.gd:360`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:512`, `regeln/brs_held.gd:517`, +2 |

- **griff:** Ziel kann bis zum naechsten Zug des Helden nicht den Platz wechseln oder fliehen; Schlag x 0,5

### handlungen.Schildwall

Gelesen in: `regeln/mars.gd:222`, `regeln/mars.gd:228`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Schild | – | `regeln/brs_held.gd:336`, `regeln/brs_held.gd:360`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:512`, `regeln/brs_held.gd:517`, +2 |

- **schildwall:** Vorform von Decken (Waechter): eine Runde lang faengt der Schild einen Schlag gegen den Gefaehrten daneben ab (Abwehr mit Schild)

### handlungen.Ruhige Hand

Gelesen in: `regeln/mars.gd:223`, `regeln/mars.gd:228`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Bogen | – | `regeln/brs_held.gd:336`, `regeln/brs_held.gd:360`, +4, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd:512`, `regeln/brs_held.gd:517`, +2 |
| `naechster_treffer` | 30 | – | `regeln/mars.gd:1706`, Sim. |

- **ruhig:** Vorform von Zielschuss (Scharfschuetze): ganzer Zug, der naechste Schuss +30 Prozentpunkte

### handlungen.Wehrhaltung

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | – | – | `regeln/brs_held.gd:336`, `regeln/brs_held.gd:360`, +4, Sim. |
| `ab` | 0 | – | `regeln/brs_held.gd:512`, `regeln/brs_held.gd:517`, +2 |
| `abwehr` | 15 | Haltung bis zum naechsten Zug: Abwehr +15, eigener Treffer -15 (alte 'Kampfstil Verteidigung'; Homer: nur wenn behalten); 444 Teil 7: ohne Wirkung, darum nicht frei (kein 'alle'), Chef entscheidet | `regeln/brs_held.gd:532`, `regeln/mars.gd:644`, +2, Sim. |
| `treffer` | -15 | – | `regeln/mars.gd:1714`, `regeln/mars.gd:1717`, +5, Sim. |

## ruestungen

- **Herkunft der Zahlen:** A: Ruestungswerte nicht im Nachschlagewerk; Beispiel Modell D rechnet mit 2 und 3
- **Gelesen von:** `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, `skripte/kampfuebung.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schild_wert` | 2 | A: Abzug = Ruestung x (1 + Ruestungsfertigkeit/100) + Schildwert x (1 + Schild/100) | `regeln/brs_held.gd:343`, `regeln/brs_held.gd:362`, +2, Sim. |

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
| `waffe` | Stumpfe Waffen | – | `regeln/brs_held.gd:530`, `regeln/brs_held.gd:535`, +5, Sim. |
| `ruestung` | keine | – | `regeln/brs_held.gd:530`, `regeln/brs_held.gd:535`, +6, Sim. |
| `schild` | nein | – | `regeln/brs_held.gd:530`, `regeln/brs_held.gd:536`, +6, Sim. |
| `zauber` | Bannschild, Funkenpfeil | – | `regeln/brs_held.gd:514`, `regeln/brs_held.gd:532`, +4, Sim. |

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
| `waffe` | Stumpfe Waffen | – | `regeln/brs_held.gd:530`, `regeln/brs_held.gd:535`, +5, Sim. |
| `ruestung` | Leichte Rüstung | – | `regeln/brs_held.gd:530`, `regeln/brs_held.gd:535`, +6, Sim. |
| `schild` | nein | – | `regeln/brs_held.gd:530`, `regeln/brs_held.gd:536`, +6, Sim. |
| `zauber` | – | – | `regeln/brs_held.gd:514`, `regeln/brs_held.gd:532`, +4, Sim. |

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
| `waffe` | Einhänder | – | `regeln/brs_held.gd:530`, `regeln/brs_held.gd:535`, +5, Sim. |
| `ruestung` | Leichte Rüstung | – | `regeln/brs_held.gd:530`, `regeln/brs_held.gd:535`, +6, Sim. |
| `schild` | nein | – | `regeln/brs_held.gd:530`, `regeln/brs_held.gd:536`, +6, Sim. |
| `zauber` | – | – | `regeln/brs_held.gd:514`, `regeln/brs_held.gd:532`, +4, Sim. |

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
| `stufe` | 6 | – | `regeln/brs.gd:60`, `regeln/brs.gd:131`, +10, Sim. |
| `leben` | 60 | 870c 1 A (Vorentscheid Sokrates 10.11.): 75 -> 60, Wachsoldat Stufe 6 ohne Ring etwa 85 % im echten Kampf (ruft hoechstens einen Goblin) | `regeln/brs.gd:55`, Sim. |
| `ruestung` | 2 | – | Sim. |
| `schaden` | 7 | – | `regeln/brs.gd:54`, `regeln/brs.gd:131`, Sim. |
| `angriff` | 25 | – | `regeln/brs.gd:53`, `regeln/brs.gd:131`, Sim. |
| `abwehr` | 38 | – | Sim. |
| `wachsamkeit` | 90 | – | – |
| `art` | nah | – | `regeln/brs.gd:37`, Sim. |
| `gebiet` | Höhle | – | `regeln/brs.gd:174` |
| `boss` | ja | – | `regeln/brs.gd:50`, `regeln/brs.gd:61`, +2, Sim. |

## arena

- **Herkunft der Zahlen:** 1589.2 (DESIGN-GEGNER.md 1, 1a, 3; regeln/arena.gd): Punkte in Metern aus den Stellplaetzen (kampfort.gd _stand); Umriss als Kreis und Reichweite des Nahangriffs aus figur.gd (348.7: HERO_R 0,3, HERO_REACH 0,75; body_r: Vierbeiner 0,45 m wie der Wolf, 1,1 m lang); Umriss und Reichweite je Art fehlen (Frage 1589.2), bis dahin Mensch und Vierbeiner, Gegner ohne eigene Reichweite
- **Gelesen von:** `regeln/arena.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `umriss_mensch` | 0,3 | – | `regeln/arena.gd:101`, `regeln/ebene.gd:270`, +1 |
| `umriss_vierbeiner` | 0,45 | – | `regeln/arena.gd:100`, `regeln/kerbe.gd:185` |
| `reichweite_mensch` | 0,75 | – | `regeln/kerbe.gd:185` |
| `schussweite` | – | Grenze fern/weit in Metern; ohne Quelle null (Frage 1589.2): dann ist in der Arena keiner weit | – |
| `traegheit_m` | 1 | Abschnitt 3 'deutlich besser', Zahlen aus Jerrys Ergaenzung (4) im Regelblatt: 1 m naeher oder ein Viertel weniger Leben; nur Schwelle fuer den Wechsel, 'gleicher Abstand' (Instinkt) heisst gleich (Spanne ohne Quelle, Frage 1589.2) | `regeln/arena.gd:364` |
| `traegheit_leben` | 0,25 | – | `regeln/arena.gd:367` |
| `fern_nah_ungunst` | -25 | 1a: Fernwaffe, waehrend ein Gegner nah steht; Vorschlag die uebliche Ungunst, Endwert 1589.6 (444) | `regeln/arena.gd:393` |
| `rudel_besiegt` | 0,5 | – | `regeln/arena.gd:409` |
| `allein_leben` | 0,25 | – | `regeln/arena.gd:415` |
| `schritt_m` | 0,7 | 2170 Stufe 1: godot/tests/abstand_2170.gd mit Kaufmodellen, Ausgabe tools/sim444/abstand_2170_mess.txt (01.12.), GANG held:FIGHTER:longsword „schritt“ (Weg je Gehschleife / 2). Als Regel offen: Frage 2170 (Schrittlänge). Regel: 0,7 m (Regelseite 2188, Chef 02.12., 13:14, Abschnitt 4) | `kampf/vorschau.gd:370`, `regeln/arena.gd:250`, +18 |
| `kerbe_weg_schritte` | 3 | 2170 Stufe 2: Schritte je Kerbe für den Weg (Kerbensystem an), jede Kerbe außer einer (Rechnung Stufe 1); Name nach LISTE-GLOSSAR.md (Kerbe, nicht Glut) | `kampf/vorschau.gd:370`, `regeln/arena.gd:171`, +7 |
| `reichweite_wert` | treffer | 2170 Stufe 2: welcher Wert aus reichweite_je_angriff als Reichweite gilt, treffer (Spitze im Trefferbild) oder stand (Stand im Spiel beim Aufschlag); fehlt er, gilt der andere. OFFEN, Frage 2170 (f); Film in beiden Fassungen | – |
| `reichweite_art_offen` | Grabhund, Riesen-Hundertfüßer, Riesenegel, Riesenfledermaus, Riesenspinne, Wiedergänger:hemd, Wiedergänger:kette, Wiedergänger:lumpen, Wildschwein | – | – |
| `rand_m` | 14, 10 | Rechteck Breite × Tiefe in m um die Mitte; Chef 06.12. („Ja zu 1 bis 3“, DESIGN-GEGNER 11a „Arena, Start und Schussweiten“): Standard 14 × 10 m für alle Kampforte, enge Orte (Höhle, Gasthaus) später eigener kleinerer Rand; alt Regelseite 2188, Chef 02.12., 13:14: vorläufig 10 × 8 | – |
| `flieger` | Riesenfledermaus | (7) Teil A, Chef 14.12., 22:13 (Frage 42 D: Schützt Deckung gegen Flieger wie Fledermäuse? „nein, schützt nicht“): gegen diese Arten gibt ein Hindernis keine Deckung (ebene.gd fliegt). Welche Arten sonst fliegen, ist offen (docs/regeln/offen.md A 11). | – |
| `schuss_ueber_m` | 0,2 | Regelseite 2188, Chef 02.12., 13:14, Abschnitt 6: ein Schuss geht über eine Figur, die mindestens so viel kleiner ist als der Schütze (m) | `regeln/ebene.gd:1518` |
| `sicht_grad` | 120 | Regelseite 2188, Chef 02.12., 13:14, Abschnitt 2: Sichtfeld in Grad um die Blickrichtung, für alle gleich (Startwert); kopf_drehen_grad kommt dazu und kostet eine Handlung (Regel später) | – |
| `kopf_drehen_grad` | 90 | – | – |
| `frau_faktor` | 0,93 | – | – |
| `absetzen_schritte` | 2 | Chef 05.12., 13:59: 2 Schritte (damit am Handy eine Lücke zu sehen ist). So viele Schritte geht, wer sich nach dem Angriff absetzt, rückwärts oder schräg rückwärts (Arena.SCHRAEG_GRAD), Blick zum Gegner; nie Untote, nie Krogg (Arena.setzt_ab) | `regeln/ebene.gd:661`, `regeln/ebene.gd:789`, +2 |
| `loesen_schritte` | 1 | Vorschlag 2188.2, Leitung entscheidet (Regelseite 4): so viele Schritte geht, wer sich aus dem Nahkampf löst (ohne Flucht), Blick zum Gegner | – |
| `meldung_fremd_m` | 0,3 | Vorstoß B: steht eine Figur im Bild weiter als so (m) neben dem Punkt ihrer Meldung, wurde sie danach von Hand neu gestellt (Tests, snap_to); dann gilt für Schlag und Drehung ihr Stand im Bild (figur.gd EBENE_FREMD_M). Rechengrenze, keine Spielzahl. | `kampf/figur.gd:4181` |

- **umriss_gemessen:** 1589.4 (Sokrates 24.11., 20:47 zu F2 und 21:08): Wege rechnen mit figur.gd umriss_r = halbe Diagonale des Kastens der Netze in Ruhe am Boden (footprint; der Kasten liegt ganz im Kreis), am Modell gemessen 24.11. mit Kaufmodellen (Messweg: Probekampf je Art, footprint nach 20 Bildern; Kasten Breite x Laenge in m: Wolf 0,92x1,98, Grimmzahn 1,62x3,46, Riesenratte 0,60x1,70, Keiler 0,67x1,54, Hundertfuesser 0,91x1,35, Spinne 2,20x1,25, Fledermaus 1,68x0,60, Egel 0,66x0,90, Saeureschnecke 0,80x2,68, Goblin 0,98x1,69, Spaeher 1,13x0,95, Schamane 1,02x0,95, Kobold 0,97x1,74, Skelett 1,12x0,60, Wiedergaenger 0,95x0,95, Grabhund 0,87x2,11, Krogg 3,65x1,41, Grak 2,44x1,50). Halbmesser: Wolf 1,09, Grimmzahn 1,91, Riesenratte 0,90, Keiler 0,84, Hundertfuesser 0,81, Spinne 1,27, Fledermaus 0,89, Egel 0,56, Saeureschnecke 1,40, Goblin 0,98, Spaeher 0,74, Schamane 0,70, Kobold 1,00, Skelett 0,64, Wiedergaenger 0,67, Grabhund 1,14, Krogg 1,96, Grak 1,43; Held und Soeldner 0,3 (HERO_R). Die Zahlen oben (Mensch, Vierbeiner) nutzen bis Stufe 4 nur die Regeln der Stufe 1 (Abstand, Versperren)
- **flucht:** Abschnitt 6: Rudel ohne Anfuehrer ab diesem Anteil Besiegter; Goblin oder Kobold allein unter diesem Anteil Leben
- **kapsel_ruhe:** 2188.4 Sichtung (Chef 07.12., 17:23, Punkt 7 b): Tiere mit Ruhegesten: Form über Kampfhaltung und alle Ruhehaltungen ohne Umsehen (tests/mass_2188.gd FORMRUHE), größter Umriss, vorn bleibt die Kampfhaltung (Reichweiten unverändert)

### arena.weg_je_zug_schritte

Gelesen in: `regeln/arena.gd:171`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schnell` | 6 | – | – |
| `normal` | 3 | – | – |
| `langsam` | 0 | – | – |

### arena.kapsel_je_art

Gelesen in: `regeln/arena.gd:109`, `regeln/arena.gd:198`

| Eintrag | r | laenge | achse | vorn |
|---|---|---|---|---|
| held:FIGHTER:longsword | 0,45 | 0,16 | laengs | 0,68 |
| soeldner:CLERIC:quarterstaff | 0,31 | 0,12 | quer | 0,4 |
| Riesenratte | 0,37 | 0,69 | laengs | 1,03 |
| held:WIZARD:quarterstaff | 0,35 | 0,01 | quer | 0,49 |
| soeldner:ROGUE:shortbow | 0,31 | 0,1 | quer | 0,37 |
| held:ROGUE:shortbow | 0,31 | 0,1 | quer | 0,37 |
| soeldner:WIZARD:quarterstaff | 0,35 | 0,01 | quer | 0,49 |
| held:CLERIC:quarterstaff | 0,31 | 0,12 | quer | 0,4 |
| soeldner:FIGHTER:longsword | 0,45 | 0,16 | laengs | 0,68 |
| held:ROGUE:dagger | 0,31 | 0,1 | quer | 0,37 |
| Wolf | 0,38 | 1,49 | laengs | 1,4 |
| Grimmzahn | 0,67 | 2,61 | laengs | 2,45 |
| Riesenspinne | 0,81 | 0,09 | quer | 0,9 |
| Goblin | 0,41 | 0,03 | quer | 0,49 |
| Goblin-Späher | 0,3 | 0,13 | quer | 0,36 |
| Kobold | 0,29 | 0,12 | laengs | 0,37 |
| Goblin-Schamane | 0,32 | 0,14 | laengs | 0,54 |
| Wildschwein | 0,33 | 0,98 | laengs | 0,86 |
| Riesen-Hundertfüßer | 0,37 | 0,83 | laengs | 0,78 |
| Riesenegel | 0,3 | 0,43 | laengs | 0,53 |
| Säureschnecke | 0,32 | 2,34 | laengs | 1,78 |
| Riesenfledermaus | 0,26 | 1,17 | quer | 0,35 |
| Skelett:schwert | 0,21 | 0,27 | quer | 0,21 |
| Skelett:schild | 0,22 | 0,25 | quer | 0,35 |
| Skelett:speer | 0,2 | 0,47 | quer | 0,2 |
| Wiedergänger:lumpen | 0,67 | 0,01 | laengs | 0,62 |
| Wiedergänger:hemd | 0,66 | 0,02 | laengs | 0,6 |
| Wiedergänger:kette | 0,64 | 0,03 | laengs | 0,6 |
| Grabhund | 0,34 | 0,94 | laengs | 1,17 |
| Krogg | 0,6 | 0,99 | quer | 0,56 |
| Grak | 0,48 | 0,04 | quer | 0,46 |

### arena.reichweite_art

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Riesenratte` | 0,06 | – | – |
| `Kobold` | 0,89 | – | `regeln/arena.gd:25` |
| `Riesenegel` | -0,04 | – | – |
| `Wolf` | 0,39 | – | – |
| `Wildschwein` | -0,05 | – | – |
| `Riesen-Hundertfüßer` | -1,07 | – | – |
| `Goblin` | 1,03 | – | `regeln/arena.gd:25`, `regeln/arena.gd:412` |
| `Goblin-Späher` | – | – | – |
| `Skelett` | 1,38 | – | – |
| `Wiedergänger` | 0,61 | – | – |
| `Riesenfledermaus` | -0,11 | – | – |
| `Goblin-Schamane` | 0,3 | – | – |
| `Riesenspinne` | 0,15 | – | – |
| `Grabhund` | -0,04 | – | – |
| `Säureschnecke` | 0,39 | – | – |
| `Krogg` | 2,11 | – | – |
| `Grimmzahn` | 0,65 | – | – |
| `Grak` | 1,55 | – | – |

### arena.reichweite_art_quelle

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Riesenratte` | Biss Trefferbild | – | – |
| `Kobold` | Hieb Trefferbild | – | `regeln/arena.gd:25` |
| `Riesenegel` | Biss Stand beim Aufschlag (keine Kopfknochen) | – | – |
| `Wolf` | Biss Trefferbild | – | – |
| `Wildschwein` | Hauer Trefferbild | – | – |
| `Riesen-Hundertfüßer` | Biss Trefferbild | – | – |
| `Goblin` | Hieb Trefferbild | – | `regeln/arena.gd:25`, `regeln/arena.gd:412` |
| `Goblin-Späher` | kein Nahangriff | – | – |
| `Skelett` | Median der Kits schild, schwert, speer (Hieb Trefferbild) | – | – |
| `Wiedergänger` | Median der Kits hemd, kette, lumpen (Hieb Trefferbild) | – | – |
| `Riesenfledermaus` | Biss Trefferbild | – | – |
| `Goblin-Schamane` | Hieb Trefferbild | – | – |
| `Riesenspinne` | Biss Stand beim Aufschlag (keine Kopfknochen) | – | – |
| `Grabhund` | Biss Trefferbild | – | – |
| `Säureschnecke` | Biss Trefferbild | – | – |
| `Krogg` | Hieb Trefferbild | – | – |
| `Grimmzahn` | Biss Trefferbild | – | – |
| `Grak` | Hieb Trefferbild | – | – |

### arena.gang_je_art

| Eintrag | gehen | rennen |
|---|---|---|
| held:FIGHTER:longsword | 2,13 | 4,27 |
| soeldner:CLERIC:quarterstaff | 2,13 | 4,27 |
| Riesenratte | 1,39 | 3,56 |
| held:WIZARD:quarterstaff | 2,13 | 4,27 |
| soeldner:ROGUE:shortbow | 2,13 | 4,27 |
| held:ROGUE:shortbow | 2,13 | 4,27 |
| soeldner:WIZARD:quarterstaff | 2,13 | 4,27 |
| held:CLERIC:quarterstaff | 2,13 | 4,27 |
| soeldner:FIGHTER:longsword | 2,13 | 4,27 |
| held:ROGUE:dagger | 2,13 | 4,27 |
| Wolf | 1,31 | 5,36 |
| Grimmzahn | 2,29 | 9,39 |
| Riesenspinne | 1,46 | 2,2 |
| Goblin | 1,3 | 3,1 |
| Goblin-Späher | 1,3 | 3,25 |
| Kobold | 1,03 | 2,57 |
| Goblin-Schamane | 1,3 | 2,78 |
| Wildschwein | 1,04 | 1,69 |
| Riesen-Hundertfüßer | 0,8 | 2 |
| Riesenegel | 0,6 | 0,96 |
| Säureschnecke | 0,6 | 0,84 |
| Riesenfledermaus | 1,4 | 0 |
| Skelett:schwert | 1,64 | 4,74 |
| Skelett:schild | 1,6 | 4,63 |
| Skelett:speer | 1,67 | 4,83 |
| Wiedergänger:lumpen | 0,88 | 4,21 |
| Wiedergänger:hemd | 0,85 | 4,07 |
| Wiedergänger:kette | 0,82 | 3,95 |
| Grabhund | 0,98 | 4,52 |
| Krogg | 1,6 | 8,77 |
| Grak | 1,37 | 7,52 |

### arena.startabstand

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Riesenratte` | 2,58 | – | – |
| `Wolf` | 2,25 | – | – |
| `Grimmzahn` | 1,42 | – | – |
| `Riesenspinne` | 2,4 | – | – |
| `Goblin-Späher` | 5,14 | – | – |
| `Goblin` | 5,19 | – | `regeln/arena.gd:25`, `regeln/arena.gd:412` |
| `Kobold` | 5,31 | – | `regeln/arena.gd:25` |
| `Goblin-Schamane` | 5,14 | – | – |
| `Wildschwein` | 2,75 | – | – |
| `Riesen-Hundertfüßer` | 2,84 | – | – |
| `Riesenegel` | 2,27 | – | – |
| `Säureschnecke` | 1,38 | – | – |
| `Riesenfledermaus` | 3,04 | – | – |
| `Skelett` | 3,36 | – | – |
| `Wiedergänger` | 2,72 | – | – |
| `Grabhund` | 2,56 | – | – |
| `Krogg` | 3,15 | – | – |
| `Grak` | 3,18 | – | – |

### arena.schussweite_je

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `shortbow` | 18 | – | – |
| `goblin_archer` | 18 | – | – |
| `giant_spider_netz` | 6 | – | – |
| `goblin_shaman` | 18 | – | – |
| `Funkenpfeil` | 18 | – | – |
| `Arkanpfeil` | 18 | – | – |
| `longbow` | 18 | – | – |
| `light_crossbow` | 18 | – | – |
| `crossbow_nightwatch` | 18 | – | – |
| `wurf` | 10 | – | – |
| `ochre_jelly_saeure` | 4 | – | – |

### arena.angriffsarten

Gelesen in: `regeln/arena.gd:144`, `regeln/arena.gd:217`

| Eintrag | laenge | reichweite | form | von | bis | treffer |
|---|---|---|---|---|---|---|
| Biss | kurz | 0,4 | linie |  |  |  |
| Hauer | kurz | 0,4 | bogen | -30 | 30 | anfang |
| Faust | kurz | 0,4 | linie |  |  |  |
| Klaue | kurz | 0,6 | bogen | -45 | 45 | anfang |
| Dolch | kurz | 0,6 | linie |  |  |  |
| Schwerthieb | normal | 1 | bogen | -60 | 60 | anfang |
| Stich | normal | 1,1 | linie |  |  |  |
| Stab | normal | 1 | bogen | -60 | 60 | anfang |
| Speer | lang | 1,5 | linie |  |  |  |
| große Waffe | lang | 1,5 | bogen | -90 | 90 | ende |

### arena.weg_ohne_kerben_schritte

Gelesen in: `regeln/arena.gd:170`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schnell` | 9 | – | – |
| `normal` | 6 | – | – |
| `langsam` | 3 | – | – |

### arena.hoehe_volk

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Mensch` | 1,75 | – | – |
| `Elf` | 1,72 | – | – |
| `Zwerg` | 1,35 | – | – |
| `Hügelvolk` | 1,05 | – | – |
| `Orkblütiger` | 1,85 | – | – |

### arena.angriffe_je_art

Gelesen in: `regeln/arena.gd:134`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `held:FIGHTER:longsword` | Schwerthieb, Stich | – | – |
| `soeldner:CLERIC:quarterstaff` | Stab | – | – |
| `Riesenratte` | Biss | – | – |
| `held:WIZARD:quarterstaff` | Stab | – | – |
| `soeldner:ROGUE:shortbow` | – | – | – |
| `held:ROGUE:shortbow` | – | – | – |
| `soeldner:WIZARD:quarterstaff` | Stab | – | – |
| `held:CLERIC:quarterstaff` | Stab | – | – |
| `soeldner:FIGHTER:longsword` | Schwerthieb, Stich | – | – |
| `held:ROGUE:dagger` | Dolch | – | – |
| `Wolf` | Biss | – | – |
| `Grimmzahn` | Biss | – | – |
| `Riesenspinne` | Biss | – | – |
| `Goblin` | Schwerthieb | – | `regeln/arena.gd:25`, `regeln/arena.gd:412` |
| `Goblin-Späher` | – | – | – |
| `Kobold` | Speer | – | `regeln/arena.gd:25` |
| `Goblin-Schamane` | Stab | – | – |
| `Wildschwein` | Hauer | – | – |
| `Riesen-Hundertfüßer` | Biss | – | – |
| `Riesenegel` | Biss | – | – |
| `Säureschnecke` | Biss | – | – |
| `Riesenfledermaus` | Biss | – | – |
| `Skelett:schwert` | Schwerthieb | – | – |
| `Skelett:schild` | Schwerthieb | – | – |
| `Skelett:speer` | Speer | – | – |
| `Wiedergänger:lumpen` | Klaue | – | – |
| `Wiedergänger:hemd` | Klaue | – | – |
| `Wiedergänger:kette` | Klaue | – | – |
| `Grabhund` | Biss | – | – |
| `Krogg` | große Waffe | – | – |
| `Grak` | große Waffe | – | – |
| `Kobold:fell` | Dolch | – | – |
| `Skelett` | Schwerthieb | – | – |
| `Wiedergänger` | Klaue | – | – |

### arena.hoehe_je_art

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Riesenratte` | 0,55 | – | – |
| `Wolf` | 1,55 | – | – |
| `Grimmzahn` | 2,45 | – | – |
| `Riesenspinne` | 0,45 | – | – |
| `Goblin` | 1,45 | – | `regeln/arena.gd:25`, `regeln/arena.gd:412` |
| `Goblin-Späher` | 1,4 | – | – |
| `Kobold` | 1 | – | `regeln/arena.gd:25` |
| `Goblin-Schamane` | 1,35 | – | – |
| `Wildschwein` | 0,95 | – | – |
| `Riesen-Hundertfüßer` | 0,35 | – | – |
| `Riesenegel` | 0,3 | – | – |
| `Säureschnecke` | 0,7 | – | – |
| `Riesenfledermaus` | 0,95 | – | – |
| `Skelett:schwert` | 2,35 | – | – |
| `Skelett:schild` | 2,3 | – | – |
| `Skelett:speer` | 2,4 | – | – |
| `Wiedergänger:lumpen` | 2,15 | – | – |
| `Wiedergänger:hemd` | 2,1 | – | – |
| `Wiedergänger:kette` | 2,05 | – | – |
| `Grabhund` | 1,35 | – | – |
| `Krogg` | 2,75 | – | – |
| `Grak` | 2,4 | – | – |

### arena.reichweite_je_figur

Gelesen in: `regeln/arena.gd:147`

#### arena.reichweite_je_figur.held:FIGHTER:longsword

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Schwerthieb` | 0,6 | – | – |
| `Stich` | 0,8 | – | – |

#### arena.reichweite_je_figur.soeldner:CLERIC:quarterstaff

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Stab` | 0,77 | – | – |

#### arena.reichweite_je_figur.Riesenratte

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Biss` | 0 | – | – |

#### arena.reichweite_je_figur.held:WIZARD:quarterstaff

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Stab` | 0,69 | – | – |

#### arena.reichweite_je_figur.soeldner:WIZARD:quarterstaff

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Stab` | 0,69 | – | – |

#### arena.reichweite_je_figur.held:CLERIC:quarterstaff

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Stab` | 0,77 | – | – |

#### arena.reichweite_je_figur.soeldner:FIGHTER:longsword

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Schwerthieb` | 0,6 | – | – |
| `Stich` | 0,8 | – | – |

#### arena.reichweite_je_figur.held:ROGUE:dagger

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Dolch` | 0,5 | – | – |

#### arena.reichweite_je_figur.Wolf

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Biss` | 0,18 | – | – |

#### arena.reichweite_je_figur.Grimmzahn

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Biss` | 0,31 | – | – |

#### arena.reichweite_je_figur.Riesenspinne

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Biss` | 0 | – | – |

#### arena.reichweite_je_figur.Goblin

Gelesen in: `regeln/arena.gd:25`, `regeln/arena.gd:412`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Schwerthieb` | 0,4 | – | – |

#### arena.reichweite_je_figur.Kobold

Gelesen in: `regeln/arena.gd:25`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Speer` | 0,8 | – | – |

#### arena.reichweite_je_figur.Goblin-Schamane

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Stab` | 0,89 | – | – |

#### arena.reichweite_je_figur.Wildschwein

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Hauer` | 0 | – | – |

#### arena.reichweite_je_figur.Riesen-Hundertfüßer

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Biss` | 0 | – | – |

#### arena.reichweite_je_figur.Riesenegel

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Biss` | 0 | – | – |

#### arena.reichweite_je_figur.Säureschnecke

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Biss` | 0,07 | – | – |

#### arena.reichweite_je_figur.Riesenfledermaus

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Biss` | 0 | – | – |

#### arena.reichweite_je_figur.Skelett

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Schwerthieb` | 1,29 | – | – |

#### arena.reichweite_je_figur.Skelett:schild

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Schwerthieb` | 1,26 | – | – |

#### arena.reichweite_je_figur.Skelett:schwert

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Schwerthieb` | 1,31 | – | – |

#### arena.reichweite_je_figur.Skelett:speer

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Speer` | 1,45 | – | – |

#### arena.reichweite_je_figur.Wiedergänger

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Klaue` | 1,12 | – | – |

#### arena.reichweite_je_figur.Wiedergänger:hemd

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Klaue` | 1,12 | – | – |

#### arena.reichweite_je_figur.Wiedergänger:kette

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Klaue` | 1,08 | – | – |

#### arena.reichweite_je_figur.Wiedergänger:lumpen

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Klaue` | 1,16 | – | – |

#### arena.reichweite_je_figur.Grabhund

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Biss` | 0,1 | – | – |

#### arena.reichweite_je_figur.Krogg

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `große Waffe` | 1,91 | – | – |

#### arena.reichweite_je_figur.Grak

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `große Waffe` | 1,67 | – | – |

### arena.kit_wie

Gelesen in: `regeln/arena.gd:120`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Kobold:fell` | Kobold | – | – |

### arena.start_je_platz

Gelesen in: `regeln/arena.gd:62`, `regeln/arena.gd:85`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `PARTY:vorn:0` | -3,2, -0,9 | – | `regeln/arena.gd:86` |
| `PARTY:vorn:1` | -3,2, 0,9 | – | `regeln/arena.gd:86` |
| `PARTY:vorn:allein` | -3,2, 0,35 | – | – |
| `PARTY:hinten:0` | -4,5, -0,1 | – | – |
| `PARTY:hinten:1` | -4,5, 1,3 | – | – |
| `PARTY:hinten:allein` | -5,1, 0,35 | – | – |
| `FOES:vorn:0` | 3,65, -1,65 | – | – |
| `FOES:vorn:1` | 3,1, 1,2 | – | – |
| `FOES:vorn:allein` | 3,1, 0 | – | – |
| `FOES:hinten:0` | 4,9, -1,2 | – | – |
| `FOES:hinten:1` | 4,9, 1,2 | – | – |
| `FOES:hinten:allein` | 5,3, 2,4 | – | – |
| `FOES:seitlich:0` | -1, -4,2 | – | – |
| `FOES:seitlich:1` | -1, 4,2 | – | – |
| `ueberfall_vor_m` | 2,3 | – | `regeln/arena.gd:70` |

### arena.drehen

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `pruef_grad` | 15 | – | – |

| Eintrag | kreis | kapsel |
|---|---|---|
| schritte_je_90 | 0 | 1 |

### arena.fern_je_art

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `soeldner:ROGUE:shortbow` | shortbow | – | – |
| `held:ROGUE:shortbow` | shortbow | – | – |
| `Riesenspinne` | giant_spider_netz | – | – |
| `Goblin-Späher` | goblin_archer | – | – |
| `Goblin-Schamane` | goblin_shaman | – | – |
| `Säureschnecke` | ochre_jelly_saeure | – | – |

### arena.vorstoss

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `sture_beisser` | ja | – | – |
| `schild_steil_grad` | 45 | – | – |
| `ziel_grad` | 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6 | – | – |
| `seit_m` | 0,04, -0,04, 0,08, -0,08, 0,12, -0,12, 0,16, -0,16, 0,2, -0,2 | – | – |
| `max_m` | 1 | – | – |
| `suche_m` | 0,02 | – | – |
| `ersatz_hoehe` | 0,5 | – | – |

#### arena.vorstoss.biss

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `im_umriss` | ja | Chef 12.12., 22:50 „Ja zu 1“ (Frage: im Biss darf die Körpermitte in den Umriss, der Körper selbst bleibt draußen); ändert die Regel vom 25.11. nur für den Biss | – |
| `tief` | 0,01 | – | – |
| `luft` | 0,05 | – | – |
| `daneben` | 0,3 | – | – |
| `daneben_klein` | 0,12 | – | – |
| `klein_m` | 0,7 | – | – |

#### arena.vorstoss.hieb

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `tief` | 0,02 | – | – |
| `luft` | 0,02 | – | – |
| `daneben` | 0,3 | – | – |
| `rueck_m` | 0,4 | – | – |
| `niedrig_m` | 0,8 | Chef 14.12., 20:04 (gegen bodennahe Gegner von oben nach unten schlagen); Zahl wie 595 vom 11.11. (figur.gd NIEDRIG_M: Egel 0,27, Ratte 0,56, Schnecke 0,69 m) | – |

### arena.groesse

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wirkung` | 5 | – | – |
| `bezug` | held:FIGHTER:longsword | – | – |
| `flaeche_min` | 0,05 | – | – |

### arena.durchbruch

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `grundwert` | kraft | – | – |
| `je_verdopplung` | 10 | – | – |
| `je_weiterer_sperrer` | 10 | – | – |
| `stoss_weit_m` | 1,5 | – | – |
| `freischlag_faktor` | 1 | – | – |
| `freischlag_beim_scheitern` | ja | – | – |
| `zurueckdrehen_tritt_m` | 0,6 | – | – |
| `stoss_ruck_s` | 0,12 | – | – |
| `stoss_ruck_anteil` | 0,6 | – | – |
| `stoss_kipp_grad` | 15 | – | – |
| `stoss_fangen_s` | 0,3 | – | – |
| `stoss_dreh_s` | 0,35 | – | – |
| `stoss_kontakt_m` | 0,1 | – | – |
| `stoss_warte_max_s` | 4 | – | – |
| `ram_bewegung` | SS_ShieldAttack1 | – | – |
| `ram_s` | 0,35 | – | – |

### arena.reichweite_je_angriff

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

Gelesen in: `regeln/arena.gd:25`, `regeln/arena.gd:412`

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

### arena.form_je_art

Gelesen in: `regeln/arena.gd:119`

| Eintrag | angriffe | haltung | kampf | koerper |
|---|---|---|---|---|
| Wildschwein | – | Stehen | schild –; waffe – | (-0,13, -0,05, 0, -0,58, -0,05, 0,69, 0,16), (-0,58, -0,05, 0,69, -0,44, -0,04, 0,68, 0,16), (-0,44, -0,04, 0,68, -0,3, -0,04, 0,68, 0,16), (-0,3, -0,04, 0,68, -0,17, -0,03, 0,67, 0,16), (-0,17, -0,03, 0,67, -0,03, -0,03, 0,68, 0,16), (-0,03, -0,03, 0,68, 0,11, -0,03, 0,69, 0,16), (0,11, -0,03, 0,69, 0,23, -0,02, 0,67, 0,11), (0,23, -0,02, 0,67, 0,33, -0,01, 0,68, 0,11), (0,33, -0,01, 0,68, 0,43, 0,01, 0,69, 0,11), (0,43, 0,01, 0,69, 0,54, 0,03, 0,64, 0,1), (0,43, 0,01, 0,69, 0,58, 0,05, 0,86, 0,08) |

#### arena.form_je_art.Goblin

Gelesen in: `regeln/arena.gd:25`, `regeln/arena.gd:412`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0, 0, -0,34, -0,06, 0, 0,5, 0,2), (-0,06, 0, 0,5, -0,04, 0, 0,62, 0,2), (-0,04, 0, 0,62, -0,03, 0, 0,7, 0,2), (-0,03, 0, 0,7, 0, -0,02, 0,8, 0,2), (0, -0,02, 0,8, 0,05, -0,06, 0,96, 0,11), (0,05, -0,06, 0,96, 0,09, -0,08, 1,02, 0,11), (-0,06, 0, 0,5, -0,04, 0,08, 0,52, 0,11), (-0,06, 0, 0,5, -0,07, -0,08, 0,52, 0,11) | – | `regeln/arena.gd:99` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0, 0, -0,34, 0,02, -0,02, 0,37, 0,2), (0,02, -0,02, 0,37, 0,06, -0,04, 0,47, 0,2), (0,06, -0,04, 0,47, 0,09, -0,06, 0,55, 0,2), (0,09, -0,06, 0,55, 0,15, -0,04, 0,63, 0,2), (0,15, -0,04, 0,63, 0,24, -0,04, 0,78, 0,11), (0,24, -0,04, 0,78, 0,29, -0,03, 0,83, 0,11), (0,02, -0,02, 0,37, -0,02, 0,04, 0,42, 0,11), (0,02, -0,02, 0,37, 0,07, -0,08, 0,35, 0,11); spitze (0,93, -0,11, 0,37, 1,08, -0,88, 0,36, 0), (1,43, 0, 1,02, 1,43, 0, 1,02, 0); t 0,23 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Goblin-Schamane

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0, 0, -0,33, -0,06, 0, 0,49, 0,2), (-0,06, 0, 0,49, -0,04, 0, 0,6, 0,2), (-0,04, 0, 0,6, -0,03, 0, 0,68, 0,2), (-0,03, 0, 0,68, 0,01, -0,01, 0,77, 0,2), (0,01, -0,01, 0,77, 0,08, -0,03, 0,93, 0,11), (0,08, -0,03, 0,93, 0,11, -0,04, 0,98, 0,11), (-0,06, 0, 0,49, -0,04, 0,08, 0,51, 0,11), (-0,06, 0, 0,49, -0,07, -0,08, 0,51, 0,11) | – | `regeln/arena.gd:99` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0, 0, -0,33, 0,07, 0,05, 0,31, 0,2), (0,07, 0,05, 0,31, 0,13, 0,05, 0,4, 0,2), (0,13, 0,05, 0,4, 0,17, 0,05, 0,48, 0,2), (0,17, 0,05, 0,48, 0,23, -0,01, 0,54, 0,2), (0,23, -0,01, 0,54, 0,36, -0,09, 0,6, 0,11), (0,36, -0,09, 0,6, 0,4, -0,14, 0,61, 0,11), (0,07, 0,05, 0,31, 0,14, 0,09, 0,29, 0,11), (0,07, 0,05, 0,31, 0,02, 0,01, 0,36, 0,11); spitze (0,23, -0,5, 0,05, 1,47, 0,05, 0,99, 0), (1,47, 0, 1,03, 1,47, 0, 1,03, 0); t 0,17 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Goblin-Späher

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0, 0, -0,31, -0,06, 0, 0,53, 0,2), (-0,06, 0, 0,53, -0,04, 0, 0,64, 0,2), (-0,04, 0, 0,64, -0,03, 0, 0,72, 0,2), (-0,03, 0, 0,72, -0,01, -0,01, 0,83, 0,2), (-0,01, -0,01, 0,83, 0,04, -0,02, 0,99, 0,11), (0,04, -0,02, 0,99, 0,07, -0,03, 1,05, 0,11), (-0,06, 0, 0,53, -0,04, 0,08, 0,55, 0,11), (-0,06, 0, 0,53, -0,08, -0,08, 0,55, 0,11) | – | `regeln/arena.gd:99` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib –; spitze (0,74, 0, 0,94, 0,74, 0, 0,94, 0); t 0,5 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Grabhund

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,18, 0, 0,65, -0,18, 0, 0,65, 0,15), (-0,18, 0, 0,65, -0,18, 0,17, 0,65, 0,08), (-0,18, 0, 0,65, -0,18, -0,17, 0,65, 0,08), (-0,18, 0, 0,65, -0,07, 0, 0,66, 0,16), (-0,07, 0, 0,66, 0,1, 0, 0,67, 0,16), (0,1, 0, 0,67, 0,24, 0, 0,68, 0,16), (0,24, 0, 0,68, 0,4, 0, 0,69, 0,16), (0,4, 0, 0,69, 0,67, 0, 0,74, 0,11), (0,67, 0, 0,74, 0,77, 0, 0,73, 0,11), (0,77, 0, 0,73, 0,86, 0, 0,71, 0,08) | – | `regeln/arena.gd:99` |

#### arena.form_je_art.Grabhund.angriffe

| Eintrag | biss | leib | spitze | t |
|---|---|---|---|---|
| Biss | ja | (0,01, 0, 0,6, 0,11, 0, 0,63, 0,16), (0,11, 0, 0,63, 0,26, 0, 0,7, 0,16), (0,26, 0, 0,7, 0,37, 0, 0,79, 0,16), (0,37, 0, 0,79, 0,51, 0, 0,87, 0,16) | (0,88, 0,02, 0,94, 0,96, 0,03, 0,91, 0,08), (1,29, 0,03, 0,81, 1,29, 0,03, 0,81, 0), (0,77, 0,01, 0,73, 0,86, 0,01, 0,71, 0,08), (0,81, -0,03, 0,9, 0,9, -0,05, 0,9, 0,08), (0,83, -0,04, 1,01, 0,91, -0,06, 1,01, 0,08), (0,88, 0,06, 0,86, 0,94, 0,08, 0,79, 0,08), (0,87, 0,07, 0,79, 0,92, 0,1, 0,73, 0,08), (0,84, 0,05, 0,76, 0,91, 0,07, 0,72, 0,08), (0,79, 0,01, 0,74, 0,87, 0,02, 0,71, 0,08), (0,77, -0,05, 0,77, 0,86, -0,06, 0,74, 0,08), (0,76, -0,13, 0,73, 0,85, -0,15, 0,71, 0,08), (0,77, -0,07, 0,71, 0,86, -0,08, 0,68, 0,08) | 0,37 |
| Sprungbiss | ja | (-0,07, 0, 1,18, 0,03, 0, 1,21, 0,16), (0,03, 0, 1,21, 0,17, 0, 1,29, 0,16), (0,17, 0, 1,29, 0,29, 0, 1,37, 0,16), (0,29, 0, 1,37, 0,44, 0, 1,42, 0,16) | (0,81, 0,02, 1,39, 0,88, 0,03, 1,34, 0,08), (1,16, 0,07, 1,16, 1,16, 0,07, 1,16, 0), (0,77, 0, 0,73, 0,86, 0, 0,71, 0,08), (0,68, 0, 0,8, 0,74, 0, 0,72, 0,08), (0,69, 0, 1,21, 0,78, 0, 1,18, 0,08), (0,75, -0,03, 1,49, 0,84, -0,05, 1,48, 0,08), (0,8, 0,06, 1,23, 0,85, 0,09, 1,16, 0,08), (0,76, 0,14, 0,74, 0,79, 0,18, 0,66, 0,08), (0,77, 0,07, 0,57, 0,82, 0,1, 0,5, 0,08), (0,78, 0, 0,67, 0,86, 0,01, 0,63, 0,08), (0,77, -0,06, 0,77, 0,86, -0,07, 0,74, 0,08), (0,76, -0,14, 0,73, 0,85, -0,16, 0,71, 0,08), (0,77, -0,08, 0,71, 0,86, -0,09, 0,68, 0,08) | 0,5 |

#### arena.form_je_art.Grabhund.kampf

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schild` | – | – | – |
| `waffe` | – | – | – |

#### arena.form_je_art.Grak

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0, 0, 0, -0,11, 0,01, 1,23, 0,2), (-0,11, 0,01, 1,23, -0,08, 0, 1,4, 0,2), (-0,08, 0, 1,4, -0,08, 0, 1,55, 0,2), (-0,08, 0, 1,55, -0,06, -0,01, 1,73, 0,2), (-0,06, -0,01, 1,73, -0,04, -0,01, 2,02, 0,11), (-0,04, -0,01, 2,02, 0, -0,02, 2,12, 0,11), (-0,11, 0,01, 1,23, -0,07, 0,13, 1,26, 0,11), (-0,11, 0,01, 1,23, -0,13, -0,11, 1,26, 0,11) | – | `regeln/arena.gd:99` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0, 0, 0, -0,1, 0,03, 1,23, 0,2), (-0,1, 0,03, 1,23, -0,07, 0,02, 1,4, 0,2), (-0,07, 0,02, 1,4, -0,04, 0,01, 1,54, 0,2), (-0,04, 0,01, 1,54, 0,01, 0, 1,71, 0,2), (0,01, 0, 1,71, 0,09, -0,02, 2, 0,11), (0,09, -0,02, 2, 0,13, -0,04, 2,1, 0,11), (-0,1, 0,03, 1,23, -0,04, 0,14, 1,26, 0,11), (-0,1, 0,03, 1,23, -0,15, -0,08, 1,26, 0,11); spitze (0,09, -0,69, 1,95, 1,88, -1,33, 1,36, 0), (1,69, 0, 1,43, 1,69, 0, 1,43, 0); t 0,57 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Grimmzahn

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,03, 0, 0,01, -0,88, 0, 1,76, 0,21), (-0,88, 0, 1,76, -0,52, 0, 1,74, 0,21), (-0,52, 0, 1,74, -0,16, 0, 1,72, 0,21), (-0,16, 0, 1,72, 0,21, 0, 1,69, 0,21), (0,21, 0, 1,69, 0,57, 0, 1,71, 0,21), (0,57, 0, 1,71, 0,93, 0, 1,73, 0,21), (0,93, 0, 1,73, 1,2, 0, 1,83, 0,15), (1,2, 0, 1,83, 1,43, 0, 1,96, 0,15), (1,43, 0, 1,96, 1,65, 0, 2,11, 0,13), (1,65, 0, 2,11, 1,96, 0, 2,06, 0,13), (1,96, 0, 2,06, 2,34, 0, 1,94, 0,13), (1,65, 0, 2,11, 2,07, 0, 2,46, 0,11) | – | `regeln/arena.gd:99` |

| Eintrag | Biss | schild | waffe |
|---|---|---|---|
| angriffe | biss ja; leib (-0,03, 0, 0,01, -0,61, -0,04, 1,55, 0,21), (-0,61, -0,04, 1,55, -0,24, -0,04, 1,55, 0,21), (-0,24, -0,04, 1,55, 0,12, -0,03, 1,55, 0,21), (0,12, -0,03, 1,55, 0,48, -0,03, 1,52, 0,21), (0,48, -0,03, 1,52, 0,84, -0,04, 1,51, 0,21), (0,84, -0,04, 1,51, 1,2, -0,03, 1,51, 0,21); spitze (1,74, -0,02, 1,62, 1,99, 0, 1,69, 0,13), (1,99, 0, 1,69, 2,3, 0,01, 1,7, 0,05), (2,3, 0,01, 1,7, 2,69, 0, 1,64, 0,05), (2,3, 0,01, 1,7, 2,34, 0,01, 1,68, 0,02), (2,34, 0,01, 1,68, 2,44, 0,01, 1,68, 0,02), (2,44, 0,01, 1,68, 2,53, 0,01, 1,67, 0,02), (1,99, 0, 1,69, 2,33, 0,13, 2,1, 0,11), (2,78, 0,04, 1,81, 2,78, 0,04, 1,81, 0), (1,6, 0,03, 1,91, 1,8, 0,08, 2,07, 0,13), (1,8, 0,08, 2,07, 2,11, 0,08, 2,14, 0,05), (2,11, 0,08, 2,14, 2,48, 0, 2,05, 0,05), (2,11, 0,08, 2,14, 2,14, 0,07, 2,12, 0,02), (2,14, 0,07, 2,12, 2,24, 0,06, 2,11, 0,02), (2,24, 0,06, 2,11, 2,33, 0,04, 2,09, 0,02), (1,8, 0,08, 2,07, 2,07, 0,28, 2,51, 0,11), (1,72, 0, 1,69, 1,96, 0,03, 1,8, 0,13), (1,96, 0,03, 1,8, 2,27, 0,04, 1,81, 0,05), (2,27, 0,04, 1,81, 2,66, 0, 1,75, 0,05), (2,27, 0,04, 1,81, 2,3, 0,03, 1,79, 0,02), (2,3, 0,03, 1,79, 2,41, 0,02, 1,79, 0,02), (2,41, 0,02, 1,79, 2,5, 0,02, 1,78, 0,02), (1,96, 0,03, 1,8, 2,3, 0,2, 2,19, 0,11), (1,74, -0,01, 1,65, 1,98, 0,01, 1,73, 0,13), (1,98, 0,01, 1,73, 2,3, 0,02, 1,74, 0,05), (2,3, 0,02, 1,74, 2,69, 0, 1,67, 0,05), (2,3, 0,02, 1,74, 2,33, 0,01, 1,71, 0,02), (2,33, 0,01, 1,71, 2,44, 0,02, 1,71, 0,02), (2,44, 0,02, 1,71, 2,52, 0,01, 1,7, 0,02), (1,98, 0,01, 1,73, 2,33, 0,16, 2,12, 0,11), (1,74, -0,02, 1,63, 1,99, 0, 1,7, 0,13), (1,99, 0, 1,7, 2,3, 0,01, 1,72, 0,05), (2,3, 0,01, 1,72, 2,69, 0, 1,66, 0,05), (2,3, 0,01, 1,72, 2,33, 0,01, 1,7, 0,02), (2,33, 0,01, 1,7, 2,44, 0,01, 1,7, 0,02), (2,44, 0,01, 1,7, 2,53, 0,01, 1,68, 0,02), (1,99, 0, 1,7, 2,33, 0,14, 2,11, 0,11), (1,69, -0,01, 1,59, 1,94, 0, 1,65, 0,13), (1,94, 0, 1,65, 2,26, 0,01, 1,64, 0,05), (2,26, 0,01, 1,64, 2,64, 0, 1,54, 0,05), (2,26, 0,01, 1,64, 2,29, 0,01, 1,61, 0,02), (2,29, 0,01, 1,61, 2,4, 0,01, 1,6, 0,02), (2,4, 0,01, 1,6, 2,48, 0,01, 1,58, 0,02), (1,94, 0, 1,65, 2,32, 0,1, 2,03, 0,11), (1,61, 0, 1,59, 1,86, 0,01, 1,67, 0,13), (1,86, 0,01, 1,67, 2,17, 0,01, 1,63, 0,05), (2,17, 0,01, 1,63, 2,54, 0,01, 1,5, 0,05), (2,17, 0,01, 1,63, 2,19, 0,01, 1,6, 0,02), (2,19, 0,01, 1,6, 2,3, 0,01, 1,58, 0,02), (2,3, 0,01, 1,58, 2,39, 0,01, 1,55, 0,02), (1,86, 0,01, 1,67, 2,27, 0,07, 2,02, 0,11), (1,43, 0,01, 1,84, 1,67, 0, 1,97, 0,13), (1,67, 0, 1,97, 1,96, 0, 1,87, 0,05), (1,96, 0, 1,87, 2,27, 0, 1,61, 0,05), (1,96, 0, 1,87, 1,98, 0, 1,83, 0,02), (1,98, 0, 1,83, 2,06, 0, 1,81, 0,02), (2,06, 0, 1,81, 2,13, 0, 1,73, 0,02), (1,67, 0, 1,97, 2,14, -0,01, 2,24, 0,11), (1,43, 0,03, 1,9, 1,67, 0,03, 2,02, 0,13), (1,67, 0,03, 2,02, 1,96, 0,03, 1,91, 0,05), (1,96, 0,03, 1,91, 2,25, 0,03, 1,64, 0,05), (1,96, 0,03, 1,91, 1,97, 0,03, 1,87, 0,02), (1,97, 0,03, 1,87, 2,06, 0,03, 1,85, 0,02), (2,06, 0,03, 1,85, 2,12, 0,03, 1,76, 0,02), (1,67, 0,03, 2,02, 2,16, 0,03, 2,27, 0,11), (1,43, 0,02, 1,85, 1,67, 0,02, 1,98, 0,13), (1,67, 0,02, 1,98, 1,96, 0,03, 1,88, 0,05), (1,96, 0,03, 1,88, 2,26, 0,03, 1,62, 0,05), (1,96, 0,03, 1,88, 1,98, 0,03, 1,84, 0,02), (1,98, 0,03, 1,84, 2,06, 0,03, 1,82, 0,02), (2,06, 0,03, 1,82, 2,13, 0,03, 1,74, 0,02), (1,67, 0,02, 1,98, 2,14, 0,03, 2,25, 0,11), (1,43, -0,02, 1,92, 1,67, -0,01, 2,04, 0,13), (1,67, -0,01, 2,04, 1,96, -0,01, 1,92, 0,05), (1,96, -0,01, 1,92, 2,25, -0,01, 1,65, 0,05), (1,96, -0,01, 1,92, 1,97, -0,01, 1,89, 0,02), (1,97, -0,01, 1,89, 2,06, -0,01, 1,86, 0,02), (2,06, -0,01, 1,86, 2,13, -0,01, 1,78, 0,02), (1,67, -0,01, 2,04, 2,16, -0,01, 2,29, 0,11); t 1 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Kobold

Gelesen in: `regeln/arena.gd:25`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0, 0, -0,25, -0,06, 0,03, 0,35, 0,2), (-0,06, 0,03, 0,35, -0,06, 0,03, 0,44, 0,2), (-0,06, 0,03, 0,44, -0,07, 0,03, 0,5, 0,2), (-0,07, 0,03, 0,5, -0,04, 0,01, 0,57, 0,2), (-0,04, 0,01, 0,57, 0,02, -0,02, 0,69, 0,11), (0,02, -0,02, 0,69, 0,04, -0,04, 0,72, 0,11), (-0,06, 0,03, 0,35, -0,03, 0,09, 0,36, 0,11), (-0,06, 0,03, 0,35, -0,09, -0,03, 0,36, 0,11) | – | `regeln/arena.gd:99` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0, 0, -0,25, -0,02, -0,05, 0,27, 0,2), (-0,02, -0,05, 0,27, 0,03, 0, 0,33, 0,2), (0,03, 0, 0,33, 0,05, 0,03, 0,38, 0,2), (0,05, 0,03, 0,38, 0,12, 0,07, 0,41, 0,2), (0,12, 0,07, 0,41, 0,22, 0,13, 0,46, 0,11), (0,22, 0,13, 0,46, 0,26, 0,16, 0,47, 0,11), (-0,02, -0,05, 0,27, -0,05, 0,01, 0,27, 0,11), (-0,02, -0,05, 0,27, 0,03, -0,1, 0,29, 0,11); spitze (0,04, -0,3, 0,59, 1,6, 0, 0,56, 0), (1,6, 0, 0,55, 1,6, 0, 0,55, 0); t 0,33 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Krogg

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0, 0, 0, -0,14, 0,01, 1,44, 0,2), (-0,14, 0,01, 1,44, -0,09, 0, 1,64, 0,2), (-0,09, 0, 1,64, -0,07, -0,01, 1,8, 0,2), (-0,07, -0,01, 1,8, -0,01, -0,02, 2, 0,2), (-0,01, -0,02, 2, 0,08, -0,04, 2,33, 0,11), (0,08, -0,04, 2,33, 0,15, -0,06, 2,45, 0,11), (-0,14, 0,01, 1,44, -0,08, 0,18, 1,47, 0,11), (-0,14, 0,01, 1,44, -0,16, -0,17, 1,47, 0,11) | – | `regeln/arena.gd:99` |

#### arena.form_je_art.Krogg.angriffe

| Eintrag | biss | leib | spitze | t |
|---|---|---|---|---|
| Hieb | nein | (0, 0, 0, -0,13, -0,06, 1,15, 0,2), (-0,13, -0,06, 1,15, -0,07, -0,03, 1,34, 0,2), (-0,07, -0,03, 1,34, -0,04, -0,01, 1,5, 0,2), (-0,04, -0,01, 1,5, 0,11, 0,02, 1,65, 0,2), (0,11, 0,02, 1,65, 0,36, 0,09, 1,87, 0,11), (0,36, 0,09, 1,87, 0,46, 0,13, 1,95, 0,11), (-0,13, -0,06, 1,15, -0,15, 0,12, 1,17, 0,11), (-0,13, -0,06, 1,15, -0,06, -0,23, 1,2, 0,11) | (1,51, 0,22, 1,18, 2,47, -0,22, 1,78, 0), (2,34, 0, 1,49, 2,34, 0, 1,49, 0) | 0,63 |
| Prankenhieb | nein | (0, 0, 0, -0,18, -0,06, 1,23, 0,2), (-0,18, -0,06, 1,23, -0,17, -0,06, 1,43, 0,2), (-0,17, -0,06, 1,43, -0,19, -0,06, 1,6, 0,2), (-0,19, -0,06, 1,6, -0,09, 0, 1,77, 0,2), (-0,09, 0, 1,77, 0,09, 0,1, 2,05, 0,11), (0,09, 0,1, 2,05, 0,16, 0,15, 2,15, 0,11), (-0,18, -0,06, 1,23, -0,24, 0,11, 1,26, 0,11), (-0,18, -0,06, 1,23, -0,09, -0,22, 1,27, 0,11) | (0,7, -0,87, 1,2, 1,43, -0,3, 1,98, 0), (1,64, 0, 1,44, 1,64, 0, 1,44, 0) | 0,77 |

#### arena.form_je_art.Krogg.kampf

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schild` | – | – | – |
| `waffe` | – | – | – |

#### arena.form_je_art.Riesen-Hundertfüßer

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,38, -0,02, 0,07, -0,38, -0,02, 0,07, 0,16), (-0,26, -0,02, 0,04, -0,26, -0,02, 0,04, 0,16), (-0,15, -0,01, 0,04, -0,15, -0,01, 0,04, 0,16), (-0,05, -0,02, 0,04, -0,05, -0,02, 0,04, 0,16), (0,06, -0,02, 0,06, 0,06, -0,02, 0,06, 0,16), (0,17, -0,03, 0,09, 0,17, -0,03, 0,09, 0,16), (0,27, -0,03, 0,13, 0,27, -0,03, 0,13, 0,16), (0,38, -0,02, 0,15, 0,38, -0,02, 0,15, 0,16), (0,49, -0,01, 0,16, 0,54, 0,02, 0,1, 0,08), (0,54, 0,02, 0,1, 0,6, 0,03, 0,14, 0,08), (0,49, -0,01, 0,16, 0,54, -0,03, 0,1, 0,08), (0,54, -0,03, 0,1, 0,6, -0,04, 0,14, 0,08) | – | `regeln/arena.gd:99` |

| Eintrag | Biss | schild | waffe |
|---|---|---|---|
| angriffe | biss ja; leib (-0,33, -0,1, 0,05, -0,33, -0,1, 0,05, 0,16), (-0,21, -0,06, 0,05, -0,21, -0,06, 0,05, 0,16), (-0,11, -0,03, 0,06, -0,11, -0,03, 0,06, 0,16), (0, -0,01, 0,06, 0, -0,01, 0,06, 0,16), (0,11, 0,01, 0,07, 0,11, 0,01, 0,07, 0,16), (0,21, 0,02, 0,1, 0,21, 0,02, 0,1, 0,16), (0,31, 0,08, 0,1, 0,31, 0,08, 0,1, 0,16), (0,4, 0,11, 0,14, 0,4, 0,11, 0,14, 0,16); spitze (0,5, 0,15, 0,17, 0,53, 0,18, 0,1, 0,08), (0,53, 0,18, 0,1, 0,58, 0,22, 0,13, 0,08), (0,5, 0,15, 0,17, 0,54, 0,13, 0,11, 0,08), (0,54, 0,13, 0,11, 0,61, 0,16, 0,14, 0,08), (0,84, 0, 0,08, 0,84, 0, 0,08, 0), (0,39, 0,09, 0,32, 0,46, 0,12, 0,3, 0,08), (0,46, 0,12, 0,3, 0,53, 0,13, 0,34, 0,08), (0,39, 0,09, 0,32, 0,47, 0,07, 0,29, 0,08), (0,47, 0,07, 0,29, 0,51, 0,05, 0,35, 0,08), (0,47, 0,18, 0,18, 0,53, 0,23, 0,17, 0,08), (0,53, 0,23, 0,17, 0,49, 0,22, 0,23, 0,08), (0,47, 0,18, 0,18, 0,54, 0,19, 0,16, 0,08), (0,54, 0,19, 0,16, 0,56, 0,18, 0,24, 0,08), (0,49, 0,19, 0,14, 0,54, 0,17, 0,08, 0,08), (0,54, 0,17, 0,08, 0,55, 0,24, 0,1, 0,08), (0,49, 0,19, 0,14, 0,56, 0,15, 0,12, 0,08), (0,56, 0,15, 0,12, 0,6, 0,21, 0,14, 0,08), (0,5, 0,17, 0,14, 0,53, 0,18, 0,07, 0,08), (0,53, 0,18, 0,07, 0,57, 0,23, 0,1, 0,08), (0,5, 0,17, 0,14, 0,55, 0,14, 0,08, 0,08), (0,55, 0,14, 0,08, 0,6, 0,18, 0,12, 0,08), (0,49, 0,12, 0,22, 0,52, 0,16, 0,16, 0,08), (0,52, 0,16, 0,16, 0,58, 0,2, 0,18, 0,08), (0,49, 0,12, 0,22, 0,53, 0,12, 0,16, 0,08), (0,53, 0,12, 0,16, 0,6, 0,13, 0,19, 0,08), (0,43, 0,09, 0,33, 0,48, 0,13, 0,29, 0,08), (0,48, 0,13, 0,29, 0,55, 0,15, 0,31, 0,08), (0,43, 0,09, 0,33, 0,49, 0,08, 0,27, 0,08), (0,49, 0,08, 0,27, 0,55, 0,07, 0,32, 0,08), (0,4, 0,08, 0,36, 0,46, 0,12, 0,33, 0,08), (0,46, 0,12, 0,33, 0,53, 0,13, 0,36, 0,08), (0,4, 0,08, 0,36, 0,46, 0,07, 0,31, 0,08), (0,46, 0,07, 0,31, 0,52, 0,05, 0,36, 0,08), (0,53, 0,11, 0,09, 0,6, 0,15, 0,09, 0,08), (0,6, 0,15, 0,09, 0,66, 0,19, 0,08, 0,08), (0,53, 0,11, 0,09, 0,61, 0,11, 0,09, 0,08), (0,61, 0,11, 0,09, 0,68, 0,12, 0,12, 0,08), (0,53, 0,09, 0,05, 0,59, 0,14, 0,05, 0,08), (0,59, 0,14, 0,05, 0,64, 0,19, 0,05, 0,08), (0,53, 0,09, 0,05, 0,61, 0,1, 0,06, 0,08), (0,61, 0,1, 0,06, 0,68, 0,11, 0,07, 0,08), (0,54, 0,08, 0,09, 0,61, 0,13, 0,09, 0,08), (0,61, 0,13, 0,09, 0,65, 0,17, 0,12, 0,08), (0,54, 0,08, 0,09, 0,62, 0,08, 0,09, 0,08), (0,62, 0,08, 0,09, 0,69, 0,06, 0,08, 0,08), (0,53, 0,11, 0,06, 0,6, 0,14, 0,06, 0,08), (0,6, 0,14, 0,06, 0,67, 0,17, 0,07, 0,08), (0,53, 0,11, 0,06, 0,6, 0,09, 0,05, 0,08), (0,6, 0,09, 0,05, 0,68, 0,08, 0,05, 0,08); t 0,77 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Riesenegel

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | – | – | `regeln/arena.gd:99` |

| Eintrag | Biss | schild | waffe |
|---|---|---|---|
| angriffe | biss ja; leib –; ohne_weg ja; spitze (0,6, -0,07, 0,12, 0,6, 0,07, 0,12, 0); t 0,43 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Riesenfledermaus

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0,01, 0, 0,67, 0,04, 0, 0,74, 0,11), (0,04, 0, 0,74, 0,07, 0, 0,78, 0,1) | – | `regeln/arena.gd:99` |

| Eintrag | Biss | schild | waffe |
|---|---|---|---|
| angriffe | biss ja; leib –; spitze (0,1, -0,01, 0,61, 0,12, -0,01, 0,67, 0,1), (0,12, -0,01, 0,67, 0,17, -0,02, 0,73, 0,05), (0,33, 0, 0,76, 0,33, 0, 0,76, 0), (0,04, 0, 0,74, 0,07, -0,01, 0,79, 0,1), (0,07, -0,01, 0,79, 0,13, -0,02, 0,84, 0,05), (0,04, 0, 0,76, 0,07, -0,01, 0,81, 0,1), (0,07, -0,01, 0,81, 0,13, -0,02, 0,86, 0,05), (0,04, 0, 0,79, 0,07, -0,01, 0,84, 0,1), (0,07, -0,01, 0,84, 0,14, -0,02, 0,88, 0,05), (0,09, -0,01, 0,65, 0,1, -0,01, 0,7, 0,1), (0,1, -0,01, 0,7, 0,16, -0,02, 0,76, 0,05), (0,06, -0,01, 0,71, 0,08, -0,01, 0,76, 0,1), (0,08, -0,01, 0,76, 0,15, -0,02, 0,81, 0,05), (0,04, -0,01, 0,74, 0,07, -0,01, 0,78, 0,1), (0,07, -0,01, 0,78, 0,14, -0,02, 0,83, 0,05), (-0,19, 0,02, 0,72, -0,17, 0,02, 0,77, 0,1), (-0,17, 0,02, 0,77, -0,1, 0,01, 0,81, 0,05), (-0,19, 0,02, 0,75, -0,17, 0,02, 0,8, 0,1), (-0,17, 0,02, 0,8, -0,1, 0,01, 0,85, 0,05), (-0,17, 0,02, 0,77, -0,1, 0,01, 0,82, 0,05), (-0,19, 0,02, 0,68, -0,17, 0,02, 0,73, 0,1), (-0,17, 0,02, 0,73, -0,1, 0,01, 0,77, 0,05); t 0,3 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Riesenratte

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,13, -0,11, 0,39, -0,13, -0,11, 0,39, 0,15), (-0,13, -0,11, 0,39, -0,13, -0,01, 0,39, 0,08), (-0,13, -0,11, 0,39, -0,13, -0,21, 0,39, 0,08), (-0,13, -0,11, 0,39, 0,01, -0,11, 0,35, 0,16), (0,01, -0,11, 0,35, 0,26, -0,11, 0,34, 0,16), (0,26, -0,11, 0,34, 0,53, -0,11, 0,34, 0,11), (0,53, -0,11, 0,34, 0,66, -0,11, 0,4, 0,1), (0,03, -0,11, 0,06, 0,03, 0,2, 0,06, 0,16) | – | `regeln/arena.gd:99` |

#### arena.form_je_art.Riesenratte.angriffe

| Eintrag | biss | leib | spitze | t |
|---|---|---|---|---|
| Biss | ja | (-0,13, -0,1, 0,4, 0, -0,11, 0,35, 0,16), (0, -0,11, 0,35, 0,26, -0,13, 0,32, 0,16), (0,02, -0,11, 0,06, 0,06, 0,19, 0,06, 0,16) | (0,52, -0,13, 0,32, 0,65, -0,09, 0,35, 0,1), (1,01, 0,11, 0,26, 1,01, 0,11, 0,26, 0), (0,51, -0,17, 0,34, 0,64, -0,19, 0,4, 0,1), (0,5, -0,2, 0,46, 0,61, -0,22, 0,54, 0,1), (0,5, -0,19, 0,52, 0,62, -0,2, 0,59, 0,1), (0,51, -0,16, 0,48, 0,65, -0,13, 0,49, 0,1), (0,52, -0,12, 0,35, 0,65, -0,06, 0,35, 0,1), (0,52, -0,12, 0,32, 0,65, -0,08, 0,34, 0,1), (0,51, -0,16, 0,34, 0,64, -0,17, 0,39, 0,1), (0,51, -0,18, 0,36, 0,64, -0,2, 0,41, 0,1), (0,51, -0,18, 0,35, 0,64, -0,2, 0,41, 0,1), (0,51, -0,17, 0,36, 0,64, -0,19, 0,42, 0,1) | 0,7 |
| Sprungbiss | ja | (-0,08, -0,1, 0,45, 0,04, -0,12, 0,38, 0,16), (0,04, -0,12, 0,38, 0,29, -0,14, 0,32, 0,16), (0,01, -0,11, 0,06, 0,07, 0,19, 0,06, 0,16) | (0,55, -0,13, 0,31, 0,68, -0,08, 0,32, 0,1), (0,93, 0,15, 0,25, 0,93, 0,15, 0,25, 0), (0,49, -0,21, 0,34, 0,62, -0,23, 0,4, 0,1), (0,45, -0,24, 0,66, 0,54, -0,27, 0,76, 0,1), (0,45, -0,23, 0,86, 0,55, -0,25, 0,95, 0,1), (0,51, -0,19, 0,81, 0,65, -0,16, 0,82, 0,1), (0,54, -0,13, 0,45, 0,67, -0,07, 0,44, 0,1), (0,55, -0,14, 0,31, 0,68, -0,11, 0,32, 0,1), (0,51, -0,2, 0,34, 0,64, -0,21, 0,39, 0,1), (0,49, -0,21, 0,36, 0,62, -0,24, 0,41, 0,1), (0,49, -0,21, 0,35, 0,62, -0,24, 0,41, 0,1), (0,49, -0,21, 0,36, 0,62, -0,23, 0,42, 0,1) | 0,67 |

#### arena.form_je_art.Riesenratte.kampf

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schild` | – | – | – |
| `waffe` | – | – | – |

#### arena.form_je_art.Riesenspinne

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0,06, 0, -0,05, -0,05, 0, 0,25, 0,15), (-0,05, 0, 0,25, -0,11, 0, 0,24, 0,15), (-0,11, 0, 0,24, -0,22, 0, 0,26, 0,15), (-0,22, 0, 0,26, -0,35, 0, 0,26, 0,15), (-0,05, 0, 0,25, -0,03, 0, 0,25, 0,12) | – | `regeln/arena.gd:99` |

#### arena.form_je_art.Riesenspinne.angriffe

| Eintrag | biss | leib | ohne_weg | spitze | t |
|---|---|---|---|---|---|
| Biss | ja | – | ja | (0,63, -0,15, 0,24, 0,63, 0,15, 0,24, 0) | 0,4 |
| Bisskette | ja | – | ja | (0,63, -0,15, 0,24, 0,63, 0,15, 0,24, 0) | 1,4 |
| Sprungbiss | ja | – | ja | (0,48, -0,13, 0,48, 0,48, 0,13, 0,48, 0) | 0,53 |

#### arena.form_je_art.Riesenspinne.kampf

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schild` | – | – | – |
| `waffe` | – | – | – |

#### arena.form_je_art.Skelett:schild

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,06, -0,06, 1,21, -0,06, -0,06, 1,21, 0,2), (-0,06, -0,06, 1,21, -0,05, 0,05, 1,21, 0,11), (-0,06, -0,06, 1,21, -0,06, -0,17, 1,21, 0,11), (-0,06, -0,06, 1,21, -0,06, -0,06, 1,34, 0,21), (-0,06, -0,06, 1,34, -0,06, -0,06, 1,53, 0,21), (-0,06, -0,06, 1,53, -0,06, -0,06, 1,72, 0,21), (-0,06, -0,06, 1,72, -0,06, -0,06, 1,91, 0,15), (-0,06, -0,06, 1,91, -0,04, -0,07, 1,99, 0,15), (-0,04, -0,07, 1,99, -0,04, -0,07, 2,07, 0,13) | – | `regeln/arena.gd:99` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0,06, -0,01, 1,18, 0,07, -0,01, 1,31, 0,21), (0,07, -0,01, 1,31, 0,1, 0,03, 1,49, 0,21), (0,1, 0,03, 1,49, 0,13, 0,08, 1,68, 0,21); spitze (1,61, 0, 1,48, 1,61, 0, 1,48, 0); t 0,53 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Skelett:schwert

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,06, -0,07, 1,24, -0,06, -0,07, 1,24, 0,2), (-0,06, -0,07, 1,24, -0,05, 0,05, 1,24, 0,11), (-0,06, -0,07, 1,24, -0,06, -0,18, 1,24, 0,11), (-0,06, -0,07, 1,24, -0,06, -0,07, 1,37, 0,21), (-0,06, -0,07, 1,37, -0,06, -0,07, 1,56, 0,21), (-0,06, -0,07, 1,56, -0,06, -0,07, 1,76, 0,21), (-0,06, -0,07, 1,76, -0,06, -0,07, 1,96, 0,15), (-0,06, -0,07, 1,96, -0,04, -0,07, 2,04, 0,15), (-0,04, -0,07, 2,04, -0,04, -0,07, 2,12, 0,13) | – | `regeln/arena.gd:99` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0,06, -0,02, 1,21, 0,07, -0,01, 1,34, 0,21), (0,07, -0,01, 1,34, 0,1, 0,03, 1,53, 0,21), (0,1, 0,03, 1,53, 0,14, 0,08, 1,71, 0,21); spitze (1,65, 0, 1,5, 1,65, 0, 1,5, 0); t 0,53 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Skelett:speer

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,06, 0,03, 1,26, -0,06, 0,03, 1,26, 0,2), (-0,06, 0,03, 1,26, -0,05, 0,14, 1,26, 0,11), (-0,06, 0,03, 1,26, -0,06, -0,09, 1,26, 0,11), (-0,06, 0,03, 1,26, -0,06, 0,03, 1,39, 0,21), (-0,06, 0,03, 1,39, -0,06, 0,03, 1,59, 0,21), (-0,06, 0,03, 1,59, -0,06, 0,03, 1,79, 0,21), (-0,06, 0,03, 1,79, -0,06, 0,03, 1,99, 0,15), (-0,06, 0,03, 1,99, -0,04, 0,02, 2,07, 0,15), (-0,04, 0,02, 2,07, -0,03, 0,02, 2,15, 0,13) | – | `regeln/arena.gd:99` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0,03, 0,07, 1,23, 0,04, 0,07, 1,36, 0,21), (0,04, 0,07, 1,36, 0,08, 0,12, 1,55, 0,21), (0,08, 0,12, 1,55, 0,12, 0,16, 1,74, 0,21); spitze (1,74, 0, 1,57, 1,74, 0, 1,57, 0); t 0,53 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Säureschnecke

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0,18, 0, 0,3, 0,18, 0, 0,3, 0,15), (0,18, 0, 0,3, 0,29, 0, 0,31, 0,15), (0,29, 0, 0,31, 0,41, 0, 0,3, 0,15), (0,41, 0, 0,3, 0,52, 0, 0,3, 0,15), (0,52, 0, 0,3, 0,64, 0, 0,3, 0,15), (0,64, 0, 0,3, 0,75, 0, 0,31, 0,15), (0,75, 0, 0,31, 0,87, 0, 0,31, 0,08), (0,18, 0, 0,3, 0,18, 0, 0,3, 0,15), (0,18, 0, 0,3, 0,01, 0, 0,3, 0,15), (0,01, 0, 0,3, -0,16, 0, 0,28, 0,15), (-0,16, 0, 0,28, -0,32, 0, 0,26, 0,15), (-0,32, 0, 0,26, -0,49, 0, 0,24, 0,15), (-0,49, 0, 0,24, -0,65, 0, 0,21, 0,15), (-0,65, 0, 0,21, -0,82, 0, 0,18, 0,15) | – | `regeln/arena.gd:99` |

| Eintrag | Biss | schild | waffe |
|---|---|---|---|
| angriffe | biss ja; leib –; spitze (0,76, 0,03, 0,4, 0,88, 0,03, 0,4, 0,08), (0,88, 0,03, 0,4, 0,95, 0,04, 0,22, 0,04), (0,95, 0,04, 0,22, 1, 0,04, 0,17, 0,04), (1, 0,04, 0,17, 1,04, 0,04, 0,11, 0,04), (0,88, 0,03, 0,4, 1,02, 0,04, 0,39, 0,02), (1,02, 0,04, 0,39, 1,17, 0,05, 0,45, 0,02), (1,17, 0,05, 0,45, 1,28, 0,05, 0,49, 0,02), (1,28, 0,05, 0,49, 1,4, 0,05, 0,53, 0,02), (1,4, 0,05, 0,53, 1,5, 0,06, 0,57, 0,02), (1,5, 0,06, 0,57, 1,6, 0,06, 0,61, 0,02), (1,6, 0,06, 0,61, 1,69, 0,06, 0,65, 0,02), (1,5, 0,06, 0,57, 1,6, 0,08, 0,59, 0,02), (1,6, 0,08, 0,59, 1,67, 0,1, 0,6, 0,02), (1,67, 0,1, 0,6, 1,75, 0,11, 0,6, 0,02), (1,5, 0,06, 0,57, 1,6, 0,04, 0,59, 0,02), (1,6, 0,04, 0,59, 1,67, 0,03, 0,6, 0,02), (1,67, 0,03, 0,6, 1,75, 0,02, 0,6, 0,02), (1,87, -0,07, 0,6, 1,87, -0,07, 0,6, 0), (0,75, 0,03, 0,31, 0,87, 0,03, 0,31, 0,08), (0,87, 0,03, 0,31, 0,94, 0,04, 0,14, 0,04), (0,94, 0,04, 0,14, 1,01, 0,04, 0,1, 0,04), (1,01, 0,04, 0,1, 1,07, 0,04, 0,07, 0,04), (0,87, 0,03, 0,31, 1,01, 0,04, 0,3, 0,02), (1,01, 0,04, 0,3, 1,16, 0,04, 0,32, 0,02), (1,16, 0,04, 0,32, 1,26, 0,05, 0,33, 0,02), (1,26, 0,05, 0,33, 1,37, 0,05, 0,34, 0,02), (1,37, 0,05, 0,34, 1,47, 0,06, 0,35, 0,02), (1,47, 0,06, 0,35, 1,56, 0,06, 0,36, 0,02), (1,56, 0,06, 0,36, 1,64, 0,06, 0,38, 0,02), (1,47, 0,06, 0,35, 1,55, 0,08, 0,35, 0,02), (1,55, 0,08, 0,35, 1,61, 0,09, 0,33, 0,02), (1,61, 0,09, 0,33, 1,68, 0,11, 0,32, 0,02), (1,47, 0,06, 0,35, 1,56, 0,04, 0,35, 0,02), (1,56, 0,04, 0,35, 1,62, 0,03, 0,33, 0,02), (1,62, 0,03, 0,33, 1,68, 0,02, 0,32, 0,02), (0,97, 0,04, 0,44, 1,14, 0,05, 0,44, 0,08), (1,14, 0,05, 0,44, 1,21, 0,05, 0,27, 0,04), (1,21, 0,05, 0,27, 1,23, 0,05, 0,2, 0,04), (1,23, 0,05, 0,2, 1,21, 0,05, 0,13, 0,04), (1,14, 0,05, 0,44, 1,28, 0,05, 0,43, 0,02), (1,28, 0,05, 0,43, 1,57, 0,06, 0,79, 0,02), (1,57, 0,06, 0,79, 1,46, 0,06, 1,08, 0,02), (1,46, 0,06, 1,08, 1,13, 0,04, 1,13, 0,02), (1,13, 0,04, 1,13, 0,97, 0,04, 0,88, 0,02), (0,97, 0,04, 0,88, 1,12, 0,04, 0,64, 0,02), (1,12, 0,04, 0,64, 1,38, 0,05, 0,6, 0,02), (0,97, 0,04, 0,88, 1,07, 0,1, 0,62, 0,02), (1,07, 0,1, 0,62, 1,24, 0,14, 0,56, 0,02), (1,24, 0,14, 0,56, 1,45, 0,18, 0,6, 0,02), (0,97, 0,04, 0,88, 1,07, -0,02, 0,62, 0,02), (1,07, -0,02, 0,62, 1,25, -0,04, 0,56, 0,02), (1,25, -0,04, 0,56, 1,46, -0,07, 0,6, 0,02), (1,21, 0,05, 0,27, 1,23, 0,05, 0,19, 0,04), (1,23, 0,05, 0,19, 1,22, 0,05, 0,13, 0,04), (1,14, 0,05, 0,44, 1,29, 0,05, 0,43, 0,02), (1,29, 0,05, 0,43, 1,61, 0,06, 0,76, 0,02), (1,61, 0,06, 0,76, 1,59, 0,06, 1,06, 0,02), (1,59, 0,06, 1,06, 1,28, 0,05, 1,21, 0,02), (1,28, 0,05, 1,21, 1,05, 0,04, 1,02, 0,02), (1,05, 0,04, 1,02, 1,17, 0,05, 0,77, 0,02), (1,17, 0,05, 0,77, 1,43, 0,06, 0,78, 0,02), (1,05, 0,04, 1,02, 1,11, 0,11, 0,76, 0,02), (1,11, 0,11, 0,76, 1,3, 0,14, 0,72, 0,02), (1,3, 0,14, 0,72, 1,47, 0,19, 0,85, 0,02), (1,05, 0,04, 1,02, 1,12, -0,02, 0,76, 0,02), (1,12, -0,02, 0,76, 1,31, -0,04, 0,72, 0,02), (1,31, -0,04, 0,72, 1,48, -0,07, 0,84, 0,02), (0,95, 0,04, 0,44, 1,12, 0,04, 0,44, 0,08), (1,12, 0,04, 0,44, 1,2, 0,05, 0,27, 0,04), (1,2, 0,05, 0,27, 1,21, 0,05, 0,19, 0,04), (1,21, 0,05, 0,19, 1,2, 0,05, 0,13, 0,04), (1,12, 0,04, 0,44, 1,27, 0,05, 0,43, 0,02), (1,27, 0,05, 0,43, 1,56, 0,06, 0,79, 0,02), (1,56, 0,06, 0,79, 1,57, 0,06, 1,1, 0,02), (1,57, 0,06, 1,1, 1,33, 0,05, 1,34, 0,02), (1,33, 0,05, 1,34, 1,03, 0,04, 1,31, 0,02), (1,03, 0,04, 1,31, 0,99, 0,04, 1,03, 0,02), (0,99, 0,04, 1,03, 1,22, 0,05, 0,92, 0,02), (1,03, 0,04, 1,31, 0,93, 0,1, 1,05, 0,02), (0,93, 0,1, 1,05, 1,07, 0,13, 0,92, 0,02), (1,07, 0,13, 0,92, 1,26, 0,18, 1,02, 0,02), (1,03, 0,04, 1,31, 0,94, -0,02, 1,05, 0,02), (0,94, -0,02, 1,05, 1,08, -0,05, 0,92, 0,02), (1,08, -0,05, 0,92, 1,27, -0,08, 1,02, 0,02), (0,77, 0,03, 0,43, 0,89, 0,03, 0,43, 0,08), (0,89, 0,03, 0,43, 0,96, 0,04, 0,26, 0,04), (0,96, 0,04, 0,26, 1,01, 0,04, 0,2, 0,04), (1,01, 0,04, 0,2, 1,04, 0,04, 0,14, 0,04), (0,89, 0,03, 0,43, 0,98, 0,04, 0,4, 0,02), (0,98, 0,04, 0,4, 1,13, 0,04, 0,54, 0,02), (1,13, 0,04, 0,54, 1,22, 0,05, 0,64, 0,02), (1,22, 0,05, 0,64, 1,32, 0,05, 0,76, 0,02), (1,32, 0,05, 0,76, 1,41, 0,05, 0,86, 0,02), (1,41, 0,05, 0,86, 1,49, 0,06, 0,96, 0,02), (1,49, 0,06, 0,96, 1,57, 0,06, 1,05, 0,02), (1,41, 0,05, 0,86, 1,51, 0,09, 0,94, 0,02), (1,51, 0,09, 0,94, 1,58, 0,1, 0,98, 0,02), (1,58, 0,1, 0,98, 1,66, 0,12, 1,03, 0,02), (1,41, 0,05, 0,86, 1,51, 0,03, 0,94, 0,02), (1,51, 0,03, 0,94, 1,58, 0,02, 0,98, 0,02), (1,58, 0,02, 0,98, 1,67, 0,01, 1,03, 0,02), (0,76, 0,03, 0,39, 0,87, 0,03, 0,39, 0,08), (0,87, 0,03, 0,39, 0,95, 0,04, 0,22, 0,04), (1, 0,04, 0,17, 1,05, 0,04, 0,12, 0,04), (0,87, 0,03, 0,39, 0,99, 0,04, 0,37, 0,02), (0,99, 0,04, 0,37, 1,15, 0,04, 0,44, 0,02), (1,15, 0,04, 0,44, 1,26, 0,05, 0,48, 0,02), (1,26, 0,05, 0,48, 1,38, 0,05, 0,52, 0,02), (1,38, 0,05, 0,52, 1,48, 0,06, 0,56, 0,02), (1,48, 0,06, 0,56, 1,58, 0,06, 0,6, 0,02), (1,58, 0,06, 0,6, 1,67, 0,06, 0,64, 0,02), (1,48, 0,06, 0,56, 1,58, 0,08, 0,58, 0,02), (1,58, 0,08, 0,58, 1,65, 0,1, 0,58, 0,02), (1,65, 0,1, 0,58, 1,73, 0,11, 0,59, 0,02), (1,48, 0,06, 0,56, 1,59, 0,04, 0,58, 0,02), (1,59, 0,04, 0,58, 1,66, 0,03, 0,58, 0,02), (1,66, 0,03, 0,58, 1,74, 0,02, 0,59, 0,02), (0,75, 0,03, 0,33, 0,87, 0,03, 0,33, 0,08), (0,87, 0,03, 0,33, 0,94, 0,04, 0,16, 0,04), (0,94, 0,04, 0,16, 1,01, 0,04, 0,12, 0,04), (1,01, 0,04, 0,12, 1,06, 0,04, 0,08, 0,04), (0,87, 0,03, 0,33, 1,01, 0,04, 0,32, 0,02), (1,01, 0,04, 0,32, 1,16, 0,04, 0,35, 0,02), (1,16, 0,04, 0,35, 1,26, 0,05, 0,36, 0,02), (1,26, 0,05, 0,36, 1,37, 0,05, 0,37, 0,02), (1,37, 0,05, 0,37, 1,47, 0,06, 0,38, 0,02), (1,47, 0,06, 0,38, 1,56, 0,06, 0,4, 0,02), (1,56, 0,06, 0,4, 1,64, 0,06, 0,41, 0,02), (1,47, 0,06, 0,38, 1,56, 0,08, 0,38, 0,02), (1,56, 0,08, 0,38, 1,62, 0,09, 0,37, 0,02), (1,62, 0,09, 0,37, 1,69, 0,11, 0,35, 0,02), (1,47, 0,06, 0,38, 1,56, 0,04, 0,38, 0,02), (1,56, 0,04, 0,38, 1,62, 0,03, 0,37, 0,02), (1,62, 0,03, 0,37, 1,69, 0,02, 0,35, 0,02), (0,9, 0,03, 0,31, 1,04, 0,04, 0,31, 0,08), (1,04, 0,04, 0,31, 1,12, 0,04, 0,14, 0,04), (1,12, 0,04, 0,14, 1,18, 0,05, 0,1, 0,04), (1,18, 0,05, 0,1, 1,24, 0,05, 0,07, 0,04), (1,04, 0,04, 0,31, 1,19, 0,05, 0,3, 0,02), (1,19, 0,05, 0,3, 1,33, 0,05, 0,32, 0,02), (1,33, 0,05, 0,32, 1,43, 0,06, 0,33, 0,02), (1,43, 0,06, 0,33, 1,54, 0,06, 0,34, 0,02), (1,54, 0,06, 0,34, 1,64, 0,06, 0,35, 0,02), (1,64, 0,06, 0,35, 1,73, 0,07, 0,36, 0,02), (1,73, 0,07, 0,36, 1,81, 0,07, 0,37, 0,02), (1,64, 0,06, 0,35, 1,73, 0,09, 0,34, 0,02), (1,73, 0,09, 0,34, 1,79, 0,1, 0,33, 0,02), (1,79, 0,1, 0,33, 1,85, 0,11, 0,31, 0,02), (1,64, 0,06, 0,35, 1,73, 0,05, 0,34, 0,02), (1,73, 0,05, 0,34, 1,79, 0,04, 0,33, 0,02), (1,79, 0,04, 0,33, 1,86, 0,03, 0,31, 0,02), (1,07, 0,04, 0,31, 1,24, 0,05, 0,31, 0,08), (1,24, 0,05, 0,31, 1,32, 0,05, 0,14, 0,04), (1,32, 0,05, 0,14, 1,38, 0,05, 0,1, 0,04), (1,38, 0,05, 0,1, 1,44, 0,06, 0,07, 0,04), (1,24, 0,05, 0,31, 1,39, 0,06, 0,3, 0,02), (1,39, 0,06, 0,3, 1,54, 0,06, 0,32, 0,02), (1,54, 0,06, 0,32, 1,63, 0,07, 0,33, 0,02), (1,63, 0,07, 0,33, 1,74, 0,07, 0,33, 0,02), (1,74, 0,07, 0,33, 1,84, 0,07, 0,35, 0,02), (1,84, 0,07, 0,35, 1,93, 0,08, 0,36, 0,02), (1,93, 0,08, 0,36, 2,02, 0,08, 0,37, 0,02), (1,84, 0,07, 0,35, 1,93, 0,1, 0,34, 0,02), (1,93, 0,1, 0,34, 1,99, 0,11, 0,33, 0,02), (1,99, 0,11, 0,33, 2,06, 0,12, 0,31, 0,02), (1,84, 0,07, 0,35, 1,93, 0,06, 0,34, 0,02), (1,93, 0,06, 0,34, 1,99, 0,05, 0,33, 0,02), (1,99, 0,05, 0,33, 2,06, 0,04, 0,31, 0,02), (0,91, 0,04, 0,31, 1,06, 0,04, 0,31, 0,08), (1,06, 0,04, 0,31, 1,13, 0,04, 0,14, 0,04), (1,13, 0,04, 0,14, 1,2, 0,05, 0,1, 0,04), (1,2, 0,05, 0,1, 1,26, 0,05, 0,07, 0,04), (1,06, 0,04, 0,31, 1,21, 0,05, 0,3, 0,02), (1,21, 0,05, 0,3, 1,35, 0,05, 0,32, 0,02), (1,35, 0,05, 0,32, 1,45, 0,06, 0,33, 0,02), (1,45, 0,06, 0,33, 1,56, 0,06, 0,34, 0,02), (1,56, 0,06, 0,34, 1,66, 0,07, 0,35, 0,02), (1,66, 0,07, 0,35, 1,75, 0,07, 0,36, 0,02), (1,75, 0,07, 0,36, 1,83, 0,07, 0,37, 0,02), (1,66, 0,07, 0,35, 1,75, 0,09, 0,34, 0,02), (1,75, 0,09, 0,34, 1,81, 0,1, 0,33, 0,02), (1,81, 0,1, 0,33, 1,87, 0,12, 0,31, 0,02), (1,66, 0,07, 0,35, 1,75, 0,05, 0,34, 0,02), (1,75, 0,05, 0,34, 1,81, 0,04, 0,33, 0,02), (1,81, 0,04, 0,33, 1,88, 0,03, 0,31, 0,02); t 0,07 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Wiedergänger:hemd

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,18, 0,02, 1,22, -0,22, 0,03, 1,37, 0,2), (-0,22, 0,03, 1,37, -0,22, 0,04, 1,53, 0,2), (-0,22, 0,04, 1,53, -0,13, 0,02, 1,67, 0,2), (-0,13, 0,02, 1,67, 0,01, -0,02, 1,83, 0,15), (0,01, -0,02, 1,83, 0,08, -0,03, 1,9, 0,13), (-0,18, 0,02, 1,22, -0,16, 0,12, 1,12, 0,11), (-0,16, 0,12, 1,12, 0,02, 0,2, 0,87, 0,11), (-0,18, 0,02, 1,22, -0,22, -0,07, 1,12, 0,11), (-0,22, -0,07, 1,12, -0,19, -0,2, 0,83, 0,11) | – | `regeln/arena.gd:99` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib –; spitze (1,72, 0, 1,48, 1,72, 0, 1,48, 0); t 0,37 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Wiedergänger:kette

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,17, 0,01, 1,2, -0,21, 0,03, 1,35, 0,2), (-0,21, 0,03, 1,35, -0,22, 0,03, 1,5, 0,2), (-0,22, 0,03, 1,5, -0,13, 0,01, 1,63, 0,2), (-0,13, 0,01, 1,63, 0,01, -0,02, 1,79, 0,15), (0,01, -0,02, 1,79, 0,08, -0,04, 1,86, 0,13), (-0,17, 0,01, 1,2, -0,16, 0,11, 1,1, 0,11), (-0,16, 0,11, 1,1, 0,02, 0,18, 0,86, 0,11), (-0,17, 0,01, 1,2, -0,21, -0,08, 1,1, 0,11), (-0,21, -0,08, 1,1, -0,18, -0,2, 0,82, 0,11) | – | `regeln/arena.gd:99` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib –; spitze (1,68, 0, 1,44, 1,68, 0, 1,44, 0); t 0,37 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Wiedergänger:lumpen

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,18, 0,02, 1,25, -0,23, 0,03, 1,41, 0,2), (-0,23, 0,03, 1,41, -0,23, 0,04, 1,57, 0,2), (-0,23, 0,04, 1,57, -0,14, 0,02, 1,71, 0,2), (-0,14, 0,02, 1,71, 0,01, -0,02, 1,88, 0,15), (0,01, -0,02, 1,88, 0,08, -0,03, 1,95, 0,13), (-0,18, 0,02, 1,25, -0,17, 0,13, 1,15, 0,11), (-0,17, 0,13, 1,15, 0,02, 0,2, 0,89, 0,11), (-0,18, 0,02, 1,25, -0,23, -0,08, 1,15, 0,11), (-0,23, -0,08, 1,15, -0,2, -0,21, 0,84, 0,11) | – | `regeln/arena.gd:99` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib –; spitze (1,78, 0, 1,53, 1,78, 0, 1,53, 0); t 0,37 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Wolf

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,01, 0, 0, -0,5, 0, 1, 0,21), (-0,5, 0, 1, -0,3, 0, 0,99, 0,21), (-0,3, 0, 0,99, -0,09, 0, 0,98, 0,21), (-0,09, 0, 0,98, 0,12, 0, 0,97, 0,21), (0,12, 0, 0,97, 0,32, 0, 0,98, 0,21), (0,32, 0, 0,98, 0,53, 0, 0,99, 0,21), (0,53, 0, 0,99, 0,69, 0, 1,04, 0,15), (0,69, 0, 1,04, 0,82, 0, 1,12, 0,15), (0,82, 0, 1,12, 0,95, 0, 1,2, 0,13), (0,95, 0, 1,2, 1,12, 0, 1,18, 0,13), (1,12, 0, 1,18, 1,34, 0, 1,11, 0,13), (0,95, 0, 1,2, 1,18, 0, 1,4, 0,11) | – | `regeln/arena.gd:99` |

| Eintrag | Biss | schild | waffe |
|---|---|---|---|
| angriffe | biss ja; leib (-0,01, 0, 0, -0,35, -0,02, 0,89, 0,21), (-0,35, -0,02, 0,89, -0,14, -0,02, 0,88, 0,21), (-0,14, -0,02, 0,88, 0,07, -0,02, 0,88, 0,21), (0,07, -0,02, 0,88, 0,27, -0,02, 0,87, 0,21), (0,27, -0,02, 0,87, 0,48, -0,02, 0,87, 0,21), (0,48, -0,02, 0,87, 0,69, -0,02, 0,86, 0,21); spitze (0,99, -0,01, 0,92, 1,14, 0, 0,96, 0,13), (1,14, 0, 0,96, 1,32, 0,01, 0,97, 0,05), (1,32, 0,01, 0,97, 1,54, 0, 0,94, 0,05), (1,32, 0,01, 0,97, 1,33, 0, 0,96, 0,02), (1,33, 0, 0,96, 1,4, 0, 0,96, 0,02), (1,4, 0, 0,96, 1,45, 0, 0,95, 0,02), (1,14, 0, 0,96, 1,33, 0,08, 1,2, 0,11), (0,82, 0, 1,12, 0,95, 0, 1,2, 0,13), (0,95, 0, 1,2, 1,12, 0,01, 1,18, 0,05), (1,12, 0,01, 1,18, 1,34, 0,01, 1,11, 0,05), (1,12, 0,01, 1,18, 1,14, 0,01, 1,16, 0,02), (1,14, 0,01, 1,16, 1,2, 0,01, 1,15, 0,02), (1,2, 0,01, 1,15, 1,25, 0,01, 1,14, 0,02), (0,95, 0, 1,2, 1,18, 0,01, 1,4, 0,11), (0,8, 0, 1,03, 0,94, -0,01, 1,1, 0,13), (0,94, -0,01, 1,1, 1,11, 0, 1,08, 0,05), (1,11, 0, 1,08, 1,33, 0, 1,01, 0,05), (1,11, 0, 1,08, 1,13, 0, 1,06, 0,02), (1,13, 0, 1,06, 1,19, 0, 1,06, 0,02), (1,19, 0, 1,06, 1,24, 0, 1,04, 0,02), (0,94, -0,01, 1,1, 1,17, 0, 1,31, 0,11), (0,77, -0,02, 0,86, 0,91, -0,03, 0,91, 0,13), (0,91, -0,03, 0,91, 1,09, -0,02, 0,87, 0,05), (1,09, -0,02, 0,87, 1,3, 0, 0,8, 0,05), (1,09, -0,02, 0,87, 1,1, -0,02, 0,86, 0,02), (1,1, -0,02, 0,86, 1,16, -0,01, 0,85, 0,02), (1,16, -0,01, 0,85, 1,21, -0,01, 0,83, 0,02), (0,91, -0,03, 0,91, 1,16, -0,03, 1,1, 0,11), (0,84, 0,01, 1,09, 0,95, 0,03, 1,19, 0,13), (0,95, 0,03, 1,19, 1,13, 0,03, 1,22, 0,05), (1,13, 0,03, 1,22, 1,34, 0, 1,14, 0,05), (1,13, 0,03, 1,22, 1,14, 0,03, 1,21, 0,02), (1,14, 0,03, 1,21, 1,2, 0,02, 1,19, 0,02), (1,2, 0,02, 1,19, 1,25, 0,02, 1,18, 0,02), (0,95, 0,03, 1,19, 1,12, 0,11, 1,44, 0,11), (0,98, 0, 0,97, 1,12, 0,02, 1,03, 0,13), (1,12, 0,02, 1,03, 1,3, 0,02, 1,04, 0,05), (1,3, 0,02, 1,04, 1,52, 0, 1, 0,05), (1,3, 0,02, 1,04, 1,32, 0,01, 1,02, 0,02), (1,32, 0,01, 1,02, 1,38, 0,01, 1,02, 0,02), (1,38, 0,01, 1,02, 1,43, 0,01, 1,02, 0,02), (1,12, 0,02, 1,03, 1,32, 0,12, 1,25, 0,11), (0,99, -0,01, 0,93, 1,14, 0, 0,98, 0,13), (1,14, 0, 0,98, 1,32, 0,01, 0,99, 0,05), (1,32, 0,01, 0,99, 1,54, 0, 0,95, 0,05), (1,32, 0,01, 0,99, 1,33, 0,01, 0,97, 0,02), (1,33, 0,01, 0,97, 1,39, 0,01, 0,97, 0,02), (1,39, 0,01, 0,97, 1,45, 0, 0,97, 0,02), (1,14, 0, 0,98, 1,33, 0,08, 1,21, 0,11), (0,95, 0, 0,9, 1,09, 0, 0,94, 0,13), (1,09, 0, 0,94, 1,27, 0,01, 0,92, 0,05), (1,27, 0,01, 0,92, 1,49, 0, 0,86, 0,05), (1,27, 0,01, 0,92, 1,29, 0, 0,91, 0,02), (1,29, 0, 0,91, 1,35, 0,01, 0,9, 0,02), (1,35, 0,01, 0,9, 1,4, 0, 0,89, 0,02), (1,09, 0, 0,94, 1,32, 0,05, 1,15, 0,11), (0,87, 0, 1, 1, 0,01, 1,07, 0,13), (1, 0,01, 1,07, 1,18, 0,01, 1,04, 0,05), (1,18, 0,01, 1,04, 1,39, 0,01, 0,97, 0,05), (1,18, 0,01, 1,04, 1,2, 0,01, 1,03, 0,02), (1,2, 0,01, 1,03, 1,26, 0,01, 1,02, 0,02), (1,26, 0,01, 1,02, 1,31, 0,01, 1, 0,02), (1, 0,01, 1,07, 1,24, 0,02, 1,27, 0,11), (0,82, 0, 1,05, 0,95, 0, 1,12, 0,13), (0,95, 0, 1,12, 1,12, 0, 1,07, 0,05), (1,12, 0, 1,07, 1,29, 0, 0,92, 0,05), (1,12, 0, 1,07, 1,13, 0, 1,05, 0,02), (1,13, 0, 1,05, 1,18, 0, 1,03, 0,02), (1,18, 0, 1,03, 1,22, 0, 0,99, 0,02), (0,95, 0, 1,12, 1,22, 0, 1,28, 0,11), (0,82, 0,02, 1,09, 0,95, 0,02, 1,16, 0,13), (0,95, 0,02, 1,16, 1,12, 0,02, 1,09, 0,05), (1,12, 0,02, 1,09, 1,29, 0,02, 0,94, 0,05), (1,12, 0,02, 1,09, 1,13, 0,02, 1,07, 0,02), (1,13, 0,02, 1,07, 1,18, 0,02, 1,05, 0,02), (1,18, 0,02, 1,05, 1,21, 0,02, 1,01, 0,02), (0,95, 0,02, 1,16, 1,23, 0,02, 1,3, 0,11), (0,82, 0,01, 1,06, 0,95, 0,01, 1,13, 0,13), (0,95, 0,01, 1,13, 1,12, 0,01, 1,07, 0,05), (1,12, 0,01, 1,07, 1,29, 0,02, 0,93, 0,05), (1,12, 0,01, 1,07, 1,13, 0,01, 1,05, 0,02), (1,13, 0,01, 1,05, 1,18, 0,02, 1,04, 0,02), (1,18, 0,02, 1,04, 1,22, 0,02, 0,99, 0,02), (0,95, 0,01, 1,13, 1,22, 0,02, 1,28, 0,11), (0,82, -0,01, 1,1, 0,95, -0,01, 1,16, 0,13), (0,95, -0,01, 1,16, 1,12, -0,01, 1,1, 0,05), (1,12, -0,01, 1,1, 1,29, -0,01, 0,95, 0,05), (1,12, -0,01, 1,1, 1,13, -0,01, 1,08, 0,02), (1,13, -0,01, 1,08, 1,18, -0,01, 1,06, 0,02), (1,18, -0,01, 1,06, 1,21, -0,01, 1,02, 0,02), (0,95, -0,01, 1,16, 1,23, -0,01, 1,31, 0,11); t 1 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.held:FIGHTER:longsword

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (0,17, 0,08, 0,53, 0,04, 0,18, 0,1, 0,06), (-0,1, -0,29, 0,52, -0,3, -0,17, 0,12, 0,06), (0,02, -0,25, 1,31, -0,08, -0,33, 1,09, 0,06), (-0,08, -0,33, 1,09, 0,12, -0,44, 1,17, 0,05) | – | – |
| `haltung` | SS_IdleCombat | – | – |
| `koerper` | (-0,05, 0, 0,87, 0,03, -0,04, 1,23, 0,17), (0,03, -0,04, 1,23, 0,11, -0,1, 1,42, 0,14), (0,11, -0,1, 1,42, 0,15, -0,12, 1,49, 0,08), (0,15, -0,12, 1,59, 0,15, -0,12, 1,59, 0,11), (-0,05, 0,09, 0,9, 0,17, 0,08, 0,53, 0,08), (-0,05, -0,09, 0,9, -0,1, -0,29, 0,52, 0,08) | – | `regeln/arena.gd:99` |

| Eintrag | schild | tief | waffe |
|---|---|---|---|
| abwehr | (0,04, -0,47, 1,17, 0,39, 0, 1,29, 0,07), (0,38, -0,3, 1,01, 0,05, -0,17, 1,45, 0,07), (0,2, -0,54, 0,95, 0,23, 0,06, 1,51, 0,07), (-0,12, -0,41, 1,39, 0,55, -0,07, 1,07, 0,07) | glieder (0,09, 0,06, 0,52, 0,04, 0,18, 0,08, 0,06), (-0,15, -0,34, 0,51, -0,31, -0,16, 0,12, 0,06), (-0,19, -0,3, 1,32, -0,25, -0,46, 1,13, 0,06), (-0,25, -0,46, 1,13, -0,04, -0,55, 1,1, 0,05); waffe (0, -0,48, 1,02, 0,55, -0,88, 0,69, 0,1) | (0,04, -0,52, 1,3, -0,11, -0,31, 2,01, 0,1) |
| kampf | (0,55, -0,33, 1, 0,62, 0,24, 1,18, 0,07), (0,72, 0,01, 0,85, 0,45, -0,11, 1,33, 0,07), (0,68, -0,27, 0,76, 0,49, 0,18, 1,42, 0,07), (0,42, -0,39, 1,24, 0,75, 0,3, 0,93, 0,07) | glieder (0,17, 0,08, 0,53, 0,04, 0,18, 0,1, 0,06), (-0,1, -0,29, 0,52, -0,3, -0,17, 0,12, 0,06), (0,02, -0,25, 1,31, -0,08, -0,33, 1,09, 0,06), (-0,08, -0,33, 1,09, 0,12, -0,43, 1,01, 0,05); waffe (0,14, -0,36, 0,92, 0,59, -0,77, 0,47, 0,1) | (0,23, -0,44, 1,21, 0,14, -0,37, 1,95, 0,1) |

#### arena.form_je_art.held:FIGHTER:longsword.angriffe

| Eintrag | biss | leib | spitze | t | tief |
|---|---|---|---|---|---|
| Hieb | nein | (0,02, 0, 0,77, 0,05, 0, 1,14, 0,17), (0,05, 0, 1,14, 0,09, 0,01, 1,35, 0,14), (0,09, 0,01, 1,53, 0,09, 0,01, 1,53, 0,11), (0,03, 0,09, 0,8, 0,41, 0,16, 0,63, 0,08), (0,01, -0,09, 0,8, 0,17, -0,18, 0,41, 0,08), (-0,07, 0,34, 0,78, 0,08, 0,55, 1,32, 0,07), (-0,23, 0,6, 1,05, 0,24, 0,28, 1,05, 0,07), (-0,3, 0,5, 0,78, 0,31, 0,39, 1,32, 0,07), (0,16, 0,18, 0,78, -0,16, 0,71, 1,32, 0,07) | (0,58, -0,13, 1,37, 1,24, 0,19, 1,21, 0) | 0,33 | leib (0, 0, 0,78, 0,04, 0, 1,15, 0,17), (0,04, 0, 1,15, 0,07, 0, 1,36, 0,14), (0,07, 0, 1,54, 0,07, 0, 1,54, 0,11), (0,01, 0,09, 0,81, 0,39, 0,16, 0,63, 0,08), (0, -0,09, 0,81, 0,16, -0,18, 0,42, 0,08), (-0,05, 0,33, 0,78, 0,09, 0,54, 1,32, 0,07), (-0,21, 0,6, 1,05, 0,24, 0,27, 1,06, 0,07), (-0,28, 0,5, 0,77, 0,31, 0,38, 1,33, 0,07), (0,17, 0,17, 0,79, -0,14, 0,71, 1,32, 0,07); spitze (0,55, -0,2, 1,13, 1,05, -0,41, 0,6, 0); t 0,53 |
| SS_SwordAttack1 | nein | (-0,05, 0,02, 0,86, 0,08, 0,09, 1,19, 0,17), (0,08, 0,09, 1,19, 0,19, 0,15, 1,37, 0,14), (0,23, 0,17, 1,54, 0,23, 0,17, 1,54, 0,11), (-0,1, 0,09, 0,89, 0,16, 0,1, 0,55, 0,08), (0,02, -0,05, 0,87, -0,08, -0,18, 0,48, 0,08), (0,44, 0,24, 0,79, 0,14, 0,7, 1,05, 0,07), (0,24, 0,58, 0,66, 0,33, 0,36, 1,17, 0,07), (0,39, 0,35, 0,54, 0,18, 0,58, 1,3, 0,07), (0,48, 0,13, 1,05, 0,09, 0,81, 0,79, 0,07) | (0,76, 0,22, 1,1, 1,44, -0,11, 1,12, 0) | 0,2 | leib (-0,05, -0,01, 0,86, 0,09, 0,1, 1,18, 0,17), (0,09, 0,1, 1,18, 0,19, 0,22, 1,33, 0,14), (0,23, 0,25, 1,49, 0,23, 0,25, 1,49, 0,11), (-0,12, 0,04, 0,89, 0,16, 0,07, 0,57, 0,08), (0,03, -0,05, 0,86, -0,08, -0,16, 0,46, 0,08), (0,26, 0,31, 0,7, -0,1, 0,67, 1,01, 0,07), (-0,04, 0,57, 0,62, 0,21, 0,41, 1,1, 0,07), (0,14, 0,39, 0,46, 0,02, 0,59, 1,25, 0,07), (0,39, 0,23, 0,94, -0,23, 0,75, 0,77, 0,07); spitze (0,59, 0,42, 0,81, 0,34, 1,11, 0,65, 0); t 0,3 |
| SS_SwordAttack2 | nein | (-0,06, 0,11, 0,85, 0,13, 0,26, 1,13, 0,17), (0,13, 0,26, 1,13, 0,26, 0,39, 1,24, 0,14), (0,31, 0,44, 1,38, 0,31, 0,44, 1,38, 0,11), (-0,13, 0,17, 0,9, 0,17, 0,19, 0,59, 0,08), (0,02, 0,08, 0,85, -0,07, -0,08, 0,46, 0,08), (0,38, 0,53, 0,73, -0,17, 0,73, 0,88, 0,07), (0,02, 0,61, 0,54, 0,19, 0,65, 1,07, 0,07), (0,29, 0,51, 0,46, -0,08, 0,75, 1,15, 0,07), (0,46, 0,56, 0,99, -0,25, 0,71, 0,61, 0,07) | (0,77, 0,12, 0,71, 1,51, 0,22, 0,76, 0) | 0,57 | leib (-0,05, 0,12, 0,86, 0,17, 0,27, 1,1, 0,17), (0,17, 0,27, 1,1, 0,31, 0,41, 1,19, 0,14), (0,37, 0,46, 1,33, 0,37, 0,46, 1,33, 0,11), (-0,11, 0,17, 0,91, 0,17, 0,2, 0,59, 0,08), (0,03, 0,09, 0,84, -0,06, -0,06, 0,45, 0,08), (0,31, 0,61, 0,66, -0,2, 0,73, 0,95, 0,07), (-0,09, 0,65, 0,56, 0,19, 0,69, 1,05, 0,07), (0,17, 0,59, 0,42, -0,06, 0,75, 1,19, 0,07), (0,45, 0,63, 0,91, -0,34, 0,71, 0,7, 0,07); spitze (0,51, 0,13, 0,51, 1,14, 0,36, 0,15, 0); t 0,67 |
| SS_SwordAttack3 | nein | (-0,05, 0,01, 0,79, 0,03, 0,1, 1,14, 0,17), (0,03, 0,1, 1,14, 0,11, 0,17, 1,33, 0,14), (0,15, 0,18, 1,5, 0,15, 0,18, 1,5, 0,11), (-0,11, 0,08, 0,81, 0,21, 0,05, 0,53, 0,08), (0,02, -0,04, 0,82, -0,07, -0,19, 0,43, 0,08), (0,31, 0,24, 0,74, 0,06, 0,72, 1,01, 0,07), (0,13, 0,59, 0,63, 0,24, 0,36, 1,13, 0,07), (0,26, 0,36, 0,49, 0,12, 0,6, 1,26, 0,07), (0,37, 0,13, 0,99, 0,01, 0,83, 0,76, 0,07) | (0,51, -0,38, 0,94, 1,22, -0,15, 0,88, 0) | 0,9 | leib (-0,05, -0,03, 0,77, 0,02, 0,06, 1,11, 0,17), (0,02, 0,06, 1,11, 0,09, 0,17, 1,29, 0,14), (0,13, 0,2, 1,46, 0,13, 0,2, 1,46, 0,11), (-0,13, 0,02, 0,79, 0,22, 0,04, 0,53, 0,08), (0,03, -0,07, 0,79, -0,09, -0,17, 0,39, 0,08), (0,2, 0,29, 0,7, -0,17, 0,65, 1, 0,07), (-0,09, 0,57, 0,61, 0,12, 0,38, 1,09, 0,07), (0,09, 0,39, 0,46, -0,07, 0,56, 1,25, 0,07), (0,31, 0,2, 0,94, -0,28, 0,75, 0,76, 0,07); spitze (0,67, 0,14, 0,86, 0,31, 0,54, 0,34, 0); t 0,83 |

#### arena.form_je_art.held:FIGHTER:longsword.wehr

| Eintrag | glieder | koerper | schild | t | tief | waffe |
|---|---|---|---|---|---|---|
| SS_BlockHeavy1 | (0,13, 0,07, 0,55, 0,07, 0,18, 0,11, 0,06), (-0,1, -0,32, 0,58, -0,28, -0,2, 0,18, 0,06), (-0,21, -0,27, 1,34, -0,2, -0,46, 1,18, 0,06), (-0,2, -0,46, 1,18, -0,03, -0,55, 1,32, 0,05) | (-0,02, -0,05, 0,93, -0,1, -0,06, 1,29, 0,17), (-0,1, -0,06, 1,29, -0,18, -0,11, 1,48, 0,14), (-0,18, -0,11, 1,48, -0,2, -0,14, 1,56, 0,08), (-0,2, -0,14, 1,66, -0,2, -0,14, 1,66, 0,11), (-0,01, 0,05, 0,95, 0,13, 0,07, 0,55, 0,08), (-0,03, -0,13, 0,96, -0,1, -0,32, 0,58, 0,08) | (0,09, -0,44, 1,21, 0,38, -0,07, 1,58, 0,07), (0,48, -0,34, 1,28, -0,01, -0,17, 1,51, 0,07), (0,33, -0,52, 1,1, 0,13, 0,02, 1,69, 0,07), (-0,16, -0,35, 1,32, 0,63, -0,15, 1,47, 0,07) | 0,233 | glieder (0,13, 0,07, 0,55, 0,07, 0,18, 0,11, 0,06), (-0,1, -0,32, 0,58, -0,28, -0,2, 0,18, 0,06), (-0,21, -0,27, 1,34, -0,2, -0,46, 1,18, 0,06), (-0,2, -0,46, 1,18, 0,01, -0,58, 1,17, 0,05); waffe (0,05, -0,52, 1,08, 0,49, -1,04, 0,74, 0,1) | (0,08, -0,55, 1,38, -0,12, -0,41, 2,09, 0,1) |
| SS_BlockHeavy2 | (0,16, 0,07, 0,51, 0,03, 0,18, 0,09, 0,06), (-0,1, -0,31, 0,51, -0,31, -0,17, 0,13, 0,06), (-0,16, -0,29, 1,31, -0,15, -0,48, 1,15, 0,06), (-0,15, -0,48, 1,15, 0,02, -0,49, 1,31, 0,05) | (-0,04, -0,05, 0,87, -0,1, -0,07, 1,23, 0,17), (-0,1, -0,07, 1,23, -0,17, -0,11, 1,43, 0,14), (-0,17, -0,11, 1,43, -0,19, -0,13, 1,51, 0,08), (-0,19, -0,13, 1,61, -0,19, -0,13, 1,61, 0,11), (-0,04, 0,04, 0,89, 0,16, 0,07, 0,51, 0,08), (-0,04, -0,14, 0,9, -0,1, -0,31, 0,51, 0,08) | (0,28, -0,43, 1,42, 0,43, 0,13, 1,55, 0,07), (0,59, -0,18, 1,33, 0,12, -0,12, 1,64, 0,07), (0,52, -0,46, 1,27, 0,2, 0,16, 1,7, 0,07), (0,05, -0,41, 1,57, 0,67, 0,11, 1,4, 0,07) | 0,267 | glieder (0,16, 0,07, 0,51, 0,03, 0,18, 0,09, 0,06), (-0,1, -0,31, 0,51, -0,31, -0,17, 0,13, 0,06), (-0,16, -0,29, 1,31, -0,15, -0,48, 1,15, 0,06), (-0,15, -0,48, 1,15, 0,08, -0,53, 1,17, 0,05); waffe (0,13, -0,46, 1,09, 0,6, -0,92, 0,73, 0,1) | (0,12, -0,45, 1,37, -0,13, -0,45, 2,08, 0,1) |
| SS_BlockLight | (0,16, 0,08, 0,52, 0,03, 0,18, 0,09, 0,06), (-0,09, -0,3, 0,51, -0,3, -0,17, 0,13, 0,06), (-0,09, -0,29, 1,31, -0,12, -0,43, 1,11, 0,06), (-0,12, -0,43, 1,11, 0,07, -0,5, 1,24, 0,05) | (-0,04, -0,04, 0,88, -0,07, -0,06, 1,24, 0,17), (-0,07, -0,06, 1,24, -0,1, -0,11, 1,45, 0,14), (-0,1, -0,11, 1,45, -0,1, -0,13, 1,53, 0,08), (-0,1, -0,13, 1,63, -0,1, -0,13, 1,63, 0,11), (-0,05, 0,05, 0,9, 0,16, 0,08, 0,52, 0,08), (-0,04, -0,13, 0,9, -0,09, -0,3, 0,51, 0,08) | (0,34, -0,44, 1,39, 0,5, 0,13, 1,49, 0,07), (0,65, -0,2, 1,28, 0,18, -0,12, 1,59, 0,07), (0,57, -0,48, 1,23, 0,27, 0,17, 1,64, 0,07), (0,1, -0,4, 1,54, 0,73, 0,09, 1,33, 0,07) | 0,167 | glieder (0,16, 0,08, 0,52, 0,03, 0,18, 0,09, 0,06), (-0,09, -0,3, 0,51, -0,3, -0,17, 0,13, 0,06), (-0,09, -0,29, 1,31, -0,12, -0,43, 1,11, 0,06), (-0,12, -0,43, 1,11, 0,1, -0,52, 1,08, 0,05); waffe (0,12, -0,46, 0,98, 0,65, -0,89, 0,65, 0,1) | (0,17, -0,49, 1,3, -0,08, -0,42, 2,01, 0,1) |
| SS_BlockMedium1 | (0,12, 0,07, 0,53, 0,04, 0,18, 0,09, 0,06), (-0,12, -0,32, 0,53, -0,3, -0,18, 0,13, 0,06), (-0,11, -0,29, 1,35, -0,16, -0,41, 1,14, 0,06), (-0,16, -0,41, 1,14, 0,04, -0,48, 1,25, 0,05) | (-0,08, -0,05, 0,89, -0,08, -0,07, 1,26, 0,17), (-0,08, -0,07, 1,26, -0,08, -0,11, 1,47, 0,14), (-0,08, -0,11, 1,47, -0,06, -0,14, 1,54, 0,08), (-0,06, -0,14, 1,64, -0,06, -0,14, 1,64, 0,11), (-0,07, 0,04, 0,91, 0,12, 0,07, 0,53, 0,08), (-0,08, -0,14, 0,92, -0,12, -0,32, 0,53, 0,08) | (0,11, -0,45, 1,19, 0,45, 0,03, 1,26, 0,07), (0,41, -0,27, 0,98, 0,15, -0,15, 1,47, 0,07), (0,24, -0,51, 0,95, 0,32, 0,09, 1,5, 0,07), (-0,02, -0,39, 1,43, 0,58, -0,02, 1,02, 0,07) | 0,267 | glieder (0,12, 0,07, 0,53, 0,04, 0,18, 0,09, 0,06), (-0,12, -0,32, 0,53, -0,3, -0,18, 0,13, 0,06), (-0,11, -0,29, 1,35, -0,16, -0,41, 1,14, 0,06), (-0,16, -0,41, 1,14, 0,06, -0,49, 1,1, 0,05); waffe (0,09, -0,41, 1,02, 0,67, -0,71, 0,65, 0,1) | (0,16, -0,46, 1,28, 0,09, -0,24, 2, 0,1) |
| SS_BlockMedium2 | (0,16, 0,09, 0,53, 0,04, 0,18, 0,1, 0,06), (-0,09, -0,29, 0,52, -0,3, -0,17, 0,13, 0,06), (-0,01, -0,27, 1,33, -0,12, -0,36, 1,12, 0,06), (-0,12, -0,36, 1,12, 0,08, -0,46, 1,19, 0,05) | (-0,05, -0,01, 0,88, 0, -0,05, 1,24, 0,17), (0, -0,05, 1,24, 0,05, -0,11, 1,44, 0,14), (0,05, -0,11, 1,44, 0,08, -0,14, 1,51, 0,08), (0,08, -0,14, 1,61, 0,08, -0,14, 1,61, 0,11), (-0,04, 0,08, 0,9, 0,16, 0,09, 0,53, 0,08), (-0,04, -0,11, 0,9, -0,09, -0,29, 0,52, 0,08) | (0,17, -0,38, 1,13, 0,54, 0,09, 1,13, 0,07), (0,4, -0,19, 0,85, 0,3, -0,11, 1,4, 0,07), (0,22, -0,42, 0,85, 0,49, 0,13, 1,4, 0,07), (0,12, -0,34, 1,4, 0,59, 0,05, 0,85, 0,07) | 0,133 | glieder (0,16, 0,09, 0,53, 0,04, 0,18, 0,1, 0,06), (-0,09, -0,29, 0,52, -0,3, -0,17, 0,13, 0,06), (-0,01, -0,27, 1,33, -0,12, -0,36, 1,12, 0,06), (-0,12, -0,36, 1,12, 0,08, -0,45, 1,03, 0,05); waffe (0,1, -0,37, 0,95, 0,56, -0,74, 0,48, 0,1) | (0,2, -0,46, 1,23, 0,13, -0,39, 1,98, 0,1) |
| SS_ParryHigh1 | (0,17, 0,08, 0,52, 0,04, 0,19, 0,09, 0,06), (-0,11, -0,3, 0,52, -0,3, -0,18, 0,12, 0,06), (-0,07, -0,29, 1,3, -0,18, -0,4, 1,11, 0,06), (-0,18, -0,4, 1,11, 0,02, -0,5, 1,19, 0,05) | (-0,04, 0, 0,87, -0,02, -0,06, 1,23, 0,17), (-0,02, -0,06, 1,23, 0, -0,15, 1,42, 0,14), (0, -0,15, 1,42, 0,03, -0,18, 1,5, 0,08), (0,03, -0,18, 1,6, 0,03, -0,18, 1,6, 0,11), (-0,04, 0,09, 0,9, 0,17, 0,08, 0,52, 0,08), (-0,04, -0,09, 0,89, -0,11, -0,3, 0,52, 0,08) | (0,59, -0,42, 1,28, 0,57, 0,09, 1,61, 0,07), (0,85, -0,11, 1,37, 0,31, -0,22, 1,51, 0,07), (0,86, -0,36, 1,21, 0,3, 0,03, 1,68, 0,07), (0,32, -0,47, 1,35, 0,84, 0,14, 1,54, 0,07) | 0,233 | glieder (0,17, 0,08, 0,52, 0,04, 0,19, 0,09, 0,06), (-0,11, -0,3, 0,52, -0,3, -0,18, 0,12, 0,06), (-0,07, -0,29, 1,3, -0,18, -0,4, 1,11, 0,06), (-0,18, -0,4, 1,11, 0,03, -0,51, 1,04, 0,05); waffe (0,08, -0,43, 0,96, 0,53, -0,87, 0,56, 0,1) | (0,14, -0,5, 1,23, 0,07, -0,35, 1,97, 0,1) |
| SS_ParryHigh2 | (0,19, 0,08, 0,51, 0,04, 0,19, 0,09, 0,06), (-0,07, -0,31, 0,56, -0,27, -0,2, 0,16, 0,06), (-0,06, -0,26, 1,3, -0,09, -0,39, 1,09, 0,06), (-0,09, -0,39, 1,09, 0,05, -0,48, 1,25, 0,05) | (0,03, -0,01, 0,89, 0,01, -0,05, 1,25, 0,17), (0,01, -0,05, 1,25, -0,03, -0,12, 1,45, 0,14), (-0,03, -0,12, 1,45, -0,03, -0,15, 1,53, 0,08), (-0,03, -0,15, 1,63, -0,03, -0,15, 1,63, 0,11), (0,05, 0,08, 0,92, 0,19, 0,08, 0,51, 0,08), (0,02, -0,1, 0,92, -0,07, -0,31, 0,56, 0,08) | (0,66, -0,4, 1,74, 0,35, 0,1, 1,86, 0,07), (0,74, -0,04, 1,91, 0,28, -0,27, 1,68, 0,07), (0,89, -0,29, 1,85, 0,12, -0,02, 1,74, 0,07), (0,43, -0,52, 1,62, 0,58, 0,21, 1,97, 0,07) | 0,267 | glieder (0,19, 0,08, 0,51, 0,04, 0,19, 0,09, 0,06), (-0,07, -0,31, 0,56, -0,27, -0,2, 0,16, 0,06), (-0,06, -0,26, 1,3, -0,09, -0,39, 1,09, 0,06), (-0,09, -0,39, 1,09, 0,1, -0,53, 1,11, 0,05); waffe (0,16, -0,5, 1,01, 0,55, -1,12, 0,84, 0,1) | (0,14, -0,48, 1,33, -0,21, -0,27, 1,97, 0,1) |
| SS_ParryLeft | (0,19, 0,1, 0,54, 0,04, 0,14, 0,11, 0,06), (0, -0,23, 0,52, -0,27, -0,16, 0,15, 0,06), (0,26, -0,12, 1,4, 0,2, -0,33, 1,27, 0,06), (0,2, -0,33, 1,27, 0,43, -0,3, 1,34, 0,05) | (0,04, -0,07, 0,9, 0,14, 0,01, 1,24, 0,17), (0,14, 0,01, 1,24, 0,21, 0,07, 1,44, 0,14), (0,21, 0,07, 1,44, 0,26, 0,09, 1,5, 0,08), (0,26, 0,09, 1,6, 0,26, 0,09, 1,6, 0,11), (0, 0,01, 0,92, 0,19, 0,1, 0,54, 0,08), (0,09, -0,15, 0,93, 0, -0,23, 0,52, 0,08) | (0,71, 0,57, 1,45, 0,23, 0,63, 1,08, 0,07), (0,62, 0,77, 1,1, 0,32, 0,43, 1,44, 0,07), (0,86, 0,74, 1,28, 0,08, 0,46, 1,26, 0,07), (0,55, 0,41, 1,62, 0,39, 0,79, 0,91, 0,07) | 0,333 | glieder (0,19, 0,1, 0,54, 0,04, 0,14, 0,11, 0,06), (0, -0,23, 0,52, -0,27, -0,16, 0,15, 0,06), (0,26, -0,12, 1,4, 0,2, -0,33, 1,27, 0,06), (0,2, -0,33, 1,27, 0,42, -0,3, 1,18, 0,05); waffe (0,37, -0,23, 1,1, 0,94, 0,06, 0,71, 0,1) | (0,53, -0,24, 1,36, 0,41, 0,06, 2,04, 0,1) |
| SS_ParryRight | (0,21, 0,12, 0,54, 0,08, 0,26, 0,12, 0,06), (-0,09, -0,15, 0,55, -0,25, -0,24, 0,13, 0,06), (-0,07, -0,21, 1,19, -0,2, -0,16, 0,98, 0,06), (-0,2, -0,16, 0,98, -0,15, -0,38, 1,06, 0,05) | (0,09, 0,13, 0,91, 0,1, -0,06, 1,23, 0,17), (0,1, -0,06, 1,23, 0,06, -0,22, 1,36, 0,14), (0,06, -0,22, 1,36, 0,06, -0,29, 1,41, 0,08), (0,06, -0,29, 1,51, 0,06, -0,29, 1,51, 0,11), (0,14, 0,2, 0,96, 0,21, 0,12, 0,54, 0,08), (0,05, 0,05, 0,91, -0,09, -0,15, 0,55, 0,08) | (0,28, -0,38, 0,74, 0,46, -0,64, 1,24, 0,07), (0,55, -0,66, 0,85, 0,18, -0,36, 1,14, 0,07), (0,47, -0,52, 0,59, 0,27, -0,49, 1,39, 0,07), (0,09, -0,23, 0,88, 0,64, -0,79, 1,1, 0,07) | 0,4 | glieder (0,21, 0,12, 0,54, 0,08, 0,26, 0,12, 0,06), (-0,09, -0,15, 0,55, -0,25, -0,24, 0,13, 0,06), (-0,07, -0,21, 1,19, -0,2, -0,16, 0,98, 0,06), (-0,2, -0,16, 0,98, -0,15, -0,38, 0,9, 0,05); waffe (-0,06, -0,38, 0,82, -0,26, -0,95, 0,37, 0,1) | (-0,08, -0,47, 1,1, -0,16, -0,36, 1,84, 0,1) |

#### arena.form_je_art.held:ROGUE:dagger

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (0,23, 0,15, 0,54, 0,12, 0,17, 0,1, 0,06), (0,09, -0,17, 0,48, -0,15, -0,18, 0,09, 0,06), (-0,09, -0,22, 1,38, -0,01, -0,3, 1,15, 0,06), (-0,01, -0,3, 1,15, 0,23, -0,28, 1,12, 0,05), (0,04, 0,2, 1,37, 0,27, 0,29, 1,31, 0,06), (0,27, 0,29, 1,31, 0,29, 0,22, 1,08, 0,05) | – | – |
| `haltung` | Kampfstehen | – | – |
| `koerper` | (-0,07, 0, 0,84, -0,05, -0,01, 1,21, 0,17), (-0,05, -0,01, 1,21, -0,04, 0, 1,42, 0,14), (-0,04, 0, 1,42, -0,04, 0, 1,51, 0,08), (-0,04, 0, 1,61, -0,04, 0, 1,61, 0,11), (-0,05, 0,09, 0,87, 0,23, 0,15, 0,54, 0,08), (-0,08, -0,09, 0,87, 0,09, -0,17, 0,48, 0,08) | – | `regeln/arena.gd:99` |

| Eintrag | schild | waffe |
|---|---|---|
| kampf | – | (0,34, -0,25, 1,14, 0,45, -0,46, 1,34, 0,06) |

#### arena.form_je_art.held:ROGUE:dagger.angriffe

| Eintrag | biss | leib | spitze | t | tief |
|---|---|---|---|---|---|
| Hieb | nein | (0,05, 0, 0,76, 0,09, 0, 1,13, 0,17), (0,09, 0, 1,13, 0,12, 0,01, 1,34, 0,14), (0,13, 0,01, 1,52, 0,13, 0,01, 1,52, 0,11), (0,05, 0,09, 0,79, 0,42, 0,15, 0,57, 0,08), (0,04, -0,09, 0,79, 0,19, -0,18, 0,39, 0,08) | (0,67, 0,02, 1,14, 0,87, 0,13, 0,94, 0) | 0,37 | leib (0, 0, 0,78, 0,04, 0, 1,15, 0,17), (0,04, 0, 1,15, 0,07, 0, 1,36, 0,14), (0,07, 0, 1,54, 0,07, 0, 1,54, 0,11), (0,01, 0,09, 0,81, 0,39, 0,16, 0,63, 0,08), (0, -0,09, 0,81, 0,16, -0,18, 0,42, 0,08); spitze (0,55, -0,2, 1,13, 0,75, -0,28, 0,92, 0); t 0,53 |
| SS_SwordAttack1 | nein | (-0,05, 0,02, 0,86, 0,08, 0,09, 1,19, 0,17), (0,08, 0,09, 1,19, 0,19, 0,15, 1,37, 0,14), (0,23, 0,17, 1,54, 0,23, 0,17, 1,54, 0,11), (-0,1, 0,09, 0,89, 0,16, 0,1, 0,55, 0,08), (0,02, -0,05, 0,87, -0,08, -0,18, 0,48, 0,08) | (0,76, 0,22, 1,1, 1,03, 0,09, 1,11, 0) | 0,2 | leib (-0,05, -0,01, 0,78, 0,08, 0,11, 1,1, 0,17), (0,08, 0,11, 1,1, 0,16, 0,25, 1,24, 0,14), (0,2, 0,29, 1,4, 0,2, 0,29, 1,4, 0,11), (-0,12, 0,03, 0,82, 0,21, 0,11, 0,55, 0,08), (0,04, -0,04, 0,78, -0,07, -0,15, 0,38, 0,08); spitze (0,34, 0,47, 0,72, 0,09, 0,64, 0,69, 0); t 0,57 |
| SS_SwordAttack2 | nein | (-0,07, 0,1, 0,85, 0,11, 0,24, 1,14, 0,17), (0,11, 0,24, 1,14, 0,24, 0,37, 1,26, 0,14), (0,29, 0,42, 1,41, 0,29, 0,42, 1,41, 0,11), (-0,13, 0,16, 0,89, 0,17, 0,18, 0,58, 0,08), (0,02, 0,07, 0,85, -0,07, -0,1, 0,47, 0,08) | (0,89, 0,16, 0,9, 1,11, 0,14, 1,12, 0) | 0,53 | leib (-0,05, 0,12, 0,86, 0,17, 0,27, 1,1, 0,17), (0,17, 0,27, 1,1, 0,31, 0,41, 1,19, 0,14), (0,37, 0,46, 1,33, 0,37, 0,46, 1,33, 0,11), (-0,11, 0,17, 0,91, 0,17, 0,2, 0,59, 0,08), (0,03, 0,09, 0,84, -0,06, -0,06, 0,45, 0,08); spitze (0,51, 0,13, 0,51, 0,76, 0,23, 0,37, 0); t 0,67 |
| SS_SwordAttack3 | nein | (-0,05, 0,01, 0,79, 0,03, 0,1, 1,14, 0,17), (0,03, 0,1, 1,14, 0,11, 0,17, 1,33, 0,14), (0,15, 0,18, 1,5, 0,15, 0,18, 1,5, 0,11), (-0,11, 0,08, 0,81, 0,21, 0,05, 0,53, 0,08), (0,02, -0,04, 0,82, -0,07, -0,19, 0,43, 0,08) | (0,51, -0,38, 0,94, 0,8, -0,29, 0,92, 0) | 0,9 | leib (-0,05, -0,06, 0,76, 0,02, 0,04, 1,11, 0,17), (0,02, 0,04, 1,11, 0,07, 0,16, 1,28, 0,14), (0,11, 0,2, 1,44, 0,11, 0,2, 1,44, 0,11), (-0,13, -0,03, 0,79, 0,21, 0,04, 0,54, 0,08), (0,04, -0,08, 0,78, -0,08, -0,15, 0,37, 0,08); spitze (0,44, 0,46, 0,81, 0,19, 0,47, 0,65, 0); t 0,8 |

#### arena.form_je_art.held:ROGUE:shortbow

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (0,23, 0,15, 0,54, 0,12, 0,17, 0,1, 0,06), (0,09, -0,17, 0,48, -0,15, -0,18, 0,09, 0,06), (-0,09, -0,22, 1,38, -0,01, -0,3, 1,15, 0,06), (-0,01, -0,3, 1,15, 0,23, -0,28, 1,12, 0,05), (0,04, 0,2, 1,37, 0,27, 0,29, 1,31, 0,06), (0,27, 0,29, 1,31, 0,29, 0,22, 1,08, 0,05) | – | – |
| `haltung` | Kampfstehen | – | – |
| `koerper` | (-0,07, 0, 0,84, -0,05, -0,01, 1,21, 0,17), (-0,05, -0,01, 1,21, -0,04, 0, 1,42, 0,14), (-0,04, 0, 1,42, -0,04, 0, 1,51, 0,08), (-0,04, 0, 1,61, -0,04, 0, 1,61, 0,11), (-0,05, 0,09, 0,87, 0,23, 0,15, 0,54, 0,08), (-0,08, -0,09, 0,87, 0,09, -0,17, 0,48, 0,08) | – | `regeln/arena.gd:99` |

| Eintrag | schild | waffe |
|---|---|---|
| kampf | – | – |

#### arena.form_je_art.held:ROGUE:shortbow.angriffe

| Eintrag | biss | leib | spitze | t | tief |
|---|---|---|---|---|---|
| Hieb | nein | (-0,08, 0, 0,82, -0,06, -0,01, 1,19, 0,17), (-0,06, -0,01, 1,19, -0,06, -0,01, 1,4, 0,14), (-0,06, -0,01, 1,58, -0,06, -0,01, 1,58, 0,11), (-0,06, 0,09, 0,84, 0,24, 0,15, 0,54, 0,08), (-0,1, -0,09, 0,84, 0,1, -0,17, 0,47, 0,08) | (0, 0,81, 0,97, 0,45, -0,09, 0,93, 0) | 0,07 | leib (-0,06, 0, 0,84, -0,04, -0,01, 1,2, 0,17), (-0,04, -0,01, 1,2, -0,04, 0, 1,42, 0,14), (-0,03, 0, 1,6, -0,03, 0, 1,6, 0,11), (-0,05, 0,09, 0,86, 0,28, 0,15, 0,59, 0,08), (-0,08, -0,09, 0,86, 0,1, -0,17, 0,47, 0,08); spitze (0,06, 0,75, 0,92, 0,43, -0,19, 0,97, 0); t 0,73 |
| SS_SwordAttack1 | nein | (-0,05, 0,01, 0,86, 0,04, -0,02, 1,21, 0,17), (0,04, -0,02, 1,21, 0,12, -0,07, 1,4, 0,14), (0,16, -0,09, 1,57, 0,16, -0,09, 1,57, 0,11), (-0,05, 0,1, 0,88, 0,19, 0,09, 0,53, 0,08), (-0,04, -0,08, 0,88, -0,1, -0,27, 0,5, 0,08) | (0,81, 0,07, 0,61, 0,44, -0,29, 1,48, 0) | 0,97 | leib (0, 0,07, 0,85, 0,16, 0,09, 1,18, 0,17), (0,16, 0,09, 1,18, 0,31, 0,12, 1,33, 0,14), (0,36, 0,12, 1,49, 0,36, 0,12, 1,49, 0,11), (-0,03, 0,15, 0,88, 0,23, 0,1, 0,54, 0,08), (0,04, -0,01, 0,86, -0,04, -0,22, 0,5, 0,08); spitze (0,22, 0,46, 0,35, 0,66, 0,01, 1,14, 0); t 0,77 |
| SS_SwordAttack2 | nein | (-0,03, 0,02, 0,87, 0,07, 0, 1,22, 0,17), (0,07, 0, 1,22, 0,16, -0,04, 1,41, 0,14), (0,21, -0,05, 1,58, 0,21, -0,05, 1,58, 0,11), (-0,03, 0,11, 0,89, 0,22, 0,09, 0,54, 0,08), (-0,01, -0,07, 0,89, -0,08, -0,26, 0,51, 0,08) | (0,81, 0,08, 0,59, 0,45, -0,24, 1,48, 0) | 1,13 | leib (-0,06, 0,11, 0,85, 0,13, 0,26, 1,13, 0,17), (0,13, 0,26, 1,13, 0,26, 0,39, 1,24, 0,14), (0,31, 0,44, 1,38, 0,31, 0,44, 1,38, 0,11), (-0,13, 0,17, 0,9, 0,17, 0,19, 0,59, 0,08), (0,02, 0,08, 0,85, -0,07, -0,08, 0,46, 0,08); spitze (0,04, 0,51, 0,32, 0,43, 0,65, 1,24, 0); t 0,57 |
| SS_SwordAttack3 | nein | (-0,05, 0,08, 0,86, 0,06, 0,04, 1,2, 0,17), (0,06, 0,04, 1,2, 0,16, -0,02, 1,39, 0,14), (0,2, -0,04, 1,55, 0,2, -0,04, 1,55, 0,11), (-0,04, 0,17, 0,88, 0,22, 0,14, 0,53, 0,08), (-0,05, -0,01, 0,88, -0,11, -0,24, 0,52, 0,08) | (0,85, 0,19, 0,55, 0,51, -0,32, 1,36, 0) | 1,53 | leib (-0,05, 0,01, 0,79, 0,03, 0,1, 1,14, 0,17), (0,03, 0,1, 1,14, 0,11, 0,17, 1,33, 0,14), (0,15, 0,18, 1,5, 0,15, 0,18, 1,5, 0,11), (-0,11, 0,08, 0,81, 0,21, 0,05, 0,53, 0,08), (0,02, -0,04, 0,82, -0,07, -0,19, 0,43, 0,08); spitze (0,09, 0,57, 0,39, 0,39, 0,15, 1,25, 0); t 0,9 |

#### arena.form_je_art.held:WIZARD:quarterstaff

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (0,23, 0,15, 0,54, 0,12, 0,17, 0,1, 0,06), (0,09, -0,17, 0,48, -0,15, -0,18, 0,09, 0,06), (-0,09, -0,22, 1,38, -0,01, -0,3, 1,15, 0,06), (-0,01, -0,3, 1,15, 0,23, -0,28, 1,12, 0,05), (0,04, 0,2, 1,37, 0,27, 0,29, 1,31, 0,06), (0,27, 0,29, 1,31, 0,29, 0,22, 1,08, 0,05) | – | – |
| `haltung` | Kampfstehen | – | – |
| `koerper` | (-0,07, 0, 0,84, -0,05, -0,01, 1,21, 0,17), (-0,05, -0,01, 1,21, -0,04, 0, 1,42, 0,14), (-0,04, 0, 1,42, -0,04, 0, 1,51, 0,08), (-0,04, 0, 1,61, -0,04, 0, 1,61, 0,11), (-0,05, 0,09, 0,87, 0,23, 0,15, 0,54, 0,08), (-0,08, -0,09, 0,87, 0,09, -0,17, 0,48, 0,08) | – | `regeln/arena.gd:99` |

| Eintrag | schild | waffe |
|---|---|---|
| kampf | – | (0,01, 0,43, 0,52, 0,59, -0,73, 1,61, 0) |

#### arena.form_je_art.held:WIZARD:quarterstaff.angriffe

| Eintrag | biss | leib | spitze | t | tief |
|---|---|---|---|---|---|
| Hieb | nein | (0,02, 0, 0,77, 0,05, 0, 1,14, 0,17), (0,05, 0, 1,14, 0,09, 0,01, 1,35, 0,14), (0,09, 0,01, 1,53, 0,09, 0,01, 1,53, 0,11), (0,03, 0,09, 0,8, 0,41, 0,16, 0,63, 0,08), (0,01, -0,09, 0,8, 0,17, -0,18, 0,41, 0,08) | (-0,28, -0,56, 1,57, 1,22, 0,17, 1,22, 0) | 0,33 | leib (0, 0, 0,78, 0,04, 0, 1,15, 0,17), (0,04, 0, 1,15, 0,07, 0, 1,36, 0,14), (0,07, 0, 1,54, 0,07, 0, 1,54, 0,11), (0,01, 0,09, 0,81, 0,39, 0,16, 0,63, 0,08), (0, -0,09, 0,81, 0,16, -0,18, 0,42, 0,08); spitze (-0,1, 0,07, 1,82, 1,03, -0,4, 0,63, 0); t 0,53 |
| SS_SwordAttack1 | nein | (-0,05, 0,02, 0,86, 0,08, 0,09, 1,19, 0,17), (0,08, 0,09, 1,19, 0,19, 0,15, 1,37, 0,14), (0,23, 0,17, 1,54, 0,23, 0,17, 1,54, 0,11), (-0,1, 0,09, 0,89, 0,16, 0,1, 0,55, 0,08), (0,02, -0,05, 0,87, -0,08, -0,18, 0,48, 0,08) | (-0,12, 0,65, 1,1, 1,41, -0,09, 1,12, 0) | 0,2 | leib (-0,05, 0,02, 0,86, 0,07, 0,06, 1,2, 0,17), (0,07, 0,06, 1,2, 0,18, 0,08, 1,39, 0,14), (0,23, 0,08, 1,56, 0,23, 0,08, 1,56, 0,11), (-0,08, 0,11, 0,88, 0,18, 0,12, 0,54, 0,08), (0, -0,05, 0,88, -0,06, -0,23, 0,5, 0,08); spitze (0,91, 0,39, 0,56, 0,43, -0,74, 1,73, 0); t 0,13 |
| SS_SwordAttack2 | nein | (-0,06, 0,11, 0,85, 0,13, 0,26, 1,13, 0,17), (0,13, 0,26, 1,13, 0,26, 0,39, 1,24, 0,14), (0,31, 0,44, 1,38, 0,31, 0,44, 1,38, 0,11), (-0,13, 0,17, 0,9, 0,17, 0,19, 0,59, 0,08), (0,02, 0,08, 0,85, -0,07, -0,08, 0,46, 0,08) | (-0,2, 0, 0,64, 1,48, 0,22, 0,76, 0) | 0,57 | leib (-0,05, 0,12, 0,86, 0,17, 0,27, 1,1, 0,17), (0,17, 0,27, 1,1, 0,31, 0,41, 1,19, 0,14), (0,37, 0,46, 1,33, 0,37, 0,46, 1,33, 0,11), (-0,11, 0,17, 0,91, 0,17, 0,2, 0,59, 0,08), (0,03, 0,09, 0,84, -0,06, -0,06, 0,45, 0,08); spitze (-0,3, -0,15, 0,97, 1,1, 0,35, 0,17, 0); t 0,67 |
| SS_SwordAttack3 | nein | (-0,05, -0,06, 0,76, 0,02, 0,04, 1,11, 0,17), (0,02, 0,04, 1,11, 0,07, 0,16, 1,28, 0,14), (0,11, 0,2, 1,44, 0,11, 0,2, 1,44, 0,11), (-0,13, -0,03, 0,79, 0,21, 0,04, 0,54, 0,08), (0,04, -0,08, 0,78, -0,08, -0,15, 0,37, 0,08) | (1,26, 0,43, 1,35, -0,16, 0,48, 0,42, 0) | 0,8 | leib (-0,05, 0,08, 0,87, 0,06, 0,06, 1,22, 0,17), (0,06, 0,06, 1,22, 0,13, 0, 1,42, 0,14), (0,16, -0,03, 1,59, 0,16, -0,03, 1,59, 0,11), (-0,04, 0,17, 0,89, 0,17, 0,12, 0,52, 0,08), (-0,05, -0,01, 0,9, -0,14, -0,23, 0,55, 0,08); spitze (0,05, -0,88, 0,5, -0,46, -0,03, 1,89, 0); t 1,33 |

## merkmale

- **Herkunft der Zahlen:** 427.1 (Jerry 02.11.): aus dem alten Spiel umgerechnet (core Packs.kt, Battle.kt, Monsters.kt), A; 1 Punkt W20 = 5 % = 10 Punkte Angriff (trefferchance_je_punkt 0,5)
- **Gelesen von:** `regeln/brs.gd`, `regeln/brs_kampf.gd`, `regeln/kerbe.gd`, `regeln/lohn.gd`, `regeln/mars.gd`, `tools/sim444/sim.py`, `tools/sim444/handlungen.py`

### merkmale.exemplar

Herkunft: 1488 (1411b A, Chef 16.11., 20:59; Werte wie Rechnung 1411.1, merkmale_1411.py): je Exemplar hoechstens ein Merkmal, Bosse fest, Säureschnecke ohne; klein (geringer Schaden) nur das Leben der Tiermerkmale (Annahme 1488)

Gelesen in: `regeln/mars.gd:624`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `gewoehnlich` | 0,5 | – | `regeln/mars.gd:636`, Sim. |

#### merkmale.exemplar.gruppen

Gelesen in: `regeln/mars.gd:629`, Sim.

#### merkmale.exemplar.gruppen.tier

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arten` | Wolf, Jungwolf, Wildschwein, Riesen-Hundertfüßer, Riesenspinne, Riesenegel | – | `regeln/kerbe.gd:803`, `regeln/mars.gd:630`, Sim. |

| Eintrag | jung | alt | kräftig | angeschlagen |
|---|---|---|---|---|
| merkmale | leben 0,85; angriff 0,9; abwehr 1,1 | leben 0,9; angriff 0,9 | leben 1,15; schaden 1,15 | leben 0,7 |

#### merkmale.exemplar.gruppen.klein

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arten` | Riesenratte, Riesenfledermaus | – | `regeln/kerbe.gd:803`, `regeln/mars.gd:630`, Sim. |

| Eintrag | jung | alt | kräftig | angeschlagen |
|---|---|---|---|---|
| merkmale | leben 0,85 | leben 0,9 | leben 1,15 | leben 0,7 |

#### merkmale.exemplar.gruppen.waffe

Gelesen in: `regeln/brs_kampf.gd:86`, `regeln/brs_kampf.gd:88`, +2, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arten` | Skelett, Wiedergänger, Grabhund, Goblin, Goblin-Späher, Goblin-Schamane, Kobold | – | `regeln/kerbe.gd:803`, `regeln/mars.gd:630`, Sim. |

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
| `chance` | 0,55 | – | `regeln/brs.gd:56`, `regeln/brs_kampf.gd:183`, +11, Sim. |
| `angriff_verschiebung` | -10 | – | `regeln/brs.gd:53`, Sim. |
| `schaden_anteil` | 0,31 | – | `regeln/brs.gd:54`, `regeln/mars.gd:2149`, Sim. |
| `koerper` | Wolf | – | `regeln/brs.gd:48`, `regeln/kerbe.gd:173`, +2 |
| `leben_anteil` | 1 | – | `regeln/brs.gd:55` |
| `angreifbar` | nein | – | `regeln/brs.gd:57`, `regeln/mars.gd:397` |
| `erfahrung_anteil` | 0,25 | vorlaeufig (870.5): wie alt Packs.kt xpShare 0,25 je Wolf der Leibwache; Werte-Vorlage an den Chef vor B1 | `regeln/lohn.gd:48` |

#### merkmale.rudel.Jungwolf

Herkunft: A (870.3): Packs.kt cubs, 399.2a: 1-2 Jungwoelfe hinter dem Wolf, 50 %, -1 auf W20, 1W3 gegen 2W4+2 des Wolfs, halbe Leben; im Spiel angreifbar; seit 870c 3 A rechnet die Simulation sie als Monster 'Rudel' (Wolf mit 1-2 Jungwoelfen, nicht angreifbar, fliehen mit ihm); Werte bleiben: Wanderer Stufe 1 gegen das Rudel im echten Kampf 69 % (Ziel etwa 70)

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `anzahl` | 1, 2 | – | Sim. |
| `chance` | 0,5 | – | `regeln/brs.gd:56`, `regeln/brs_kampf.gd:183`, +11, Sim. |
| `angriff_verschiebung` | -10 | – | `regeln/brs.gd:53`, Sim. |
| `schaden_anteil` | 0,29 | – | `regeln/brs.gd:54`, `regeln/mars.gd:2149`, Sim. |
| `koerper` | Wolf | – | `regeln/brs.gd:48`, `regeln/kerbe.gd:173`, +2 |
| `leben_anteil` | 0,5 | – | `regeln/brs.gd:55` |
| `angreifbar` | ja | – | `regeln/brs.gd:57`, `regeln/mars.gd:397` |
| `erfahrung_anteil` | 0,3 | vorlaeufig (870.5): wie alt Packs.kt xpShare 0,3 je Jungwolf; Werte-Vorlage an den Chef vor B1 | `regeln/lohn.gd:48` |

### merkmale.umreissen

Herkunft: Monsters.kt KNOCKDOWN: bei Treffer Rettungswurf Staerke 11 (etwa die Haelfte), sonst liegt der Held, sein naechster Angriff mit Nachteil

Gelesen in: `regeln/brs.gd:52`, `regeln/brs_kampf.gd:35`, +3, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `chance_bei_treffer` | 0,5 | – | `regeln/kerbe.gd:1940`, Sim. |
| `naechster_angriff_treffer` | -25 | – | `regeln/brs_kampf.gd:35`, `regeln/kerbe.gd:1517`, Sim. |

### merkmale.ueberfall

Herkunft: Monsters.kt SURPRISE_ATTACK, Battle.kt: erster Treffer +2W6 (zu 2W8+2 also x1,6) und betaeubt (Konstitution 12, etwa die Haelfte) fuer einen Zug; Sokrates 02.11., 19:0x: Held beginnt im Nachteil (Gegner zuerst); Morwens Rauch (D4.1): der erste Hieb geht fehl

Gelesen in: `regeln/kerbe.gd:381`, `regeln/kerbe.gd:408`, +3, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `gegner_zuerst` | ja | – | `regeln/kerbe.gd:434`, `regeln/mars.gd:554`, Sim. |
| `erster_treffer_faktor` | 1,6 | – | `regeln/kerbe.gd:1934`, `regeln/mars.gd:3421`, Sim. |
| `betaeubt_chance` | 0,5 | – | `regeln/kerbe.gd:1936`, `regeln/mars.gd:1721`, Sim. |
| `betaeubt_zuege` | 1 | – | `regeln/kerbe.gd:1937`, `regeln/mars.gd:1722`, Sim. |

## wirtschaft

- **Regel** (`DESIGN-BRS.md` „8. Die Welt“): Tiere beruhigen: Ein feindliches Tier lässt sich vor dem Kampf beruhigen
- **Regel** (`DESIGN-BRS.md` „10. Herstellen und Sammeln“): Fleisch, Fell, Knochen, Sehnen, Zähne – erlegte Tiere – Jagd (Zerlegen nach dem Sieg; ohne Jagd weniger und schlechtere Teile, nie nichts)
- **Regel** (`DESIGN-BRS.md` „11. Ausrüstung: Seltenheit, Abnutzung und Reparatur“): am Kampfende verliert jedes angelegte Stück, das laut Katalog abnutzt, 4 Punkte × Stufenfaktor (stärkster Gegner) × Güte (Schlecht 1,5, Normal 1, Gut 0,75, Meisterhaft 0,5): Normal gegen gleich Starke Beschädigt nach 13, Defekt nach 25 Kämpfen.
- **Herkunft der Zahlen:** Stufe 3 (447.3): N 8 Tiere beruhigen, N 10 Zerlegen, N 11 Abnutzung und Reparatur; Gold, Beute, Preise, Startausruestung aus der alten Fassung (Monsters.kt, Items.kt, Rules.kt; Katalog 458 'alt'); alles Uebrige A
- **Gelesen von:** `regeln/abnutzung.gd`, `regeln/reparatur.gd`, `regeln/tabellen.gd`, `skripte/spiel.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `punkte_variante` | ja | gerechnet mit 21 Punkten (Entscheidung 77), also den Herkuenften mit plus_variante | Sim. |
| `startgold` | 20 | alt: 15 bis 25 Gold, 1 bis 3 Heiltraenke je Klasse; hier Mittel | `skripte/spiel.gd:1865`, Sim. |
| `start_heiltraenke` | 2 | – | `skripte/spiel.gd:1866`, Sim. |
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

Gelesen in: `regeln/abnutzung.gd:10`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `waffe_je_treffer` | 1 | – | Sim. |
| `ruestung_je_treffer` | 1 | – | Sim. |
| `schild_je_abwehr` | 1 | – | – |
| `faktor_teiler` | 5 | x (1 + (Gegnerstufe - Heldenstufe) / 5), 0,05 bis 1,5 | `regeln/abnutzung.gd:38`, Sim. |
| `faktor_min` | 0,05 | – | `regeln/abnutzung.gd:38`, Sim. |
| `faktor_max` | 1,5 | – | `regeln/abnutzung.gd:38`, Sim. |
| `je_kampf` | 4 | Zustandspunkte (von 100) je eigenem Treffer (Waffe), je erlittenem Treffer (Ruestung, Schild), je Abwehr mit dem Schild 3.5 (Chef 06.12.: Ja zu Vorschlag 21:56 mit 4 Punkten): am Kampfende verliert jedes angelegte Stueck, das laut Katalog (Spalte zustand) abnutzt, je_kampf x Stufenfaktor (Gegnerstufe = staerkster Gegner) x guete; Warnung beim Wechsel nach Beschaedigt und unter warnung_unter; im Spiel gilt je_kampf, die Werte je Treffer rechnet nur sim.py | `regeln/abnutzung.gd:44`, Sim. |
| `warnung_unter` | 10 | – | `regeln/abnutzung.gd:51` |

#### wirtschaft.abnutzung.zustand_ab

Gelesen in: `regeln/abnutzung.gd:19`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Makellos` | 90 | – | `regeln/abnutzung.gd:7`, `regeln/abnutzung.gd:20`, Sim. |
| `Benutzt` | 50 | – | `regeln/abnutzung.gd:7`, `regeln/abnutzung.gd:21`, Sim. |
| `Beschädigt` | 1 | – | `regeln/abnutzung.gd:7`, Sim. |
| `Defekt` | 0 | – | `regeln/abnutzung.gd:7`, `regeln/abnutzung.gd:22`, Sim. |

#### wirtschaft.abnutzung.ersatz_punkte

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Makellos` | 100 | – | `regeln/abnutzung.gd:7`, `regeln/abnutzung.gd:20`, Sim. |
| `Benutzt` | 70 | – | `regeln/abnutzung.gd:7`, `regeln/abnutzung.gd:21`, Sim. |
| `Beschädigt` | 30 | – | `regeln/abnutzung.gd:7`, Sim. |
| `Defekt` | 0 | – | `regeln/abnutzung.gd:7`, `regeln/abnutzung.gd:22`, Sim. |

#### wirtschaft.abnutzung.leistung

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Makellos` | 1 | – | `regeln/abnutzung.gd:7`, `regeln/abnutzung.gd:20`, Sim. |
| `Benutzt` | 0,95 | – | `regeln/abnutzung.gd:7`, `regeln/abnutzung.gd:21`, Sim. |
| `Beschädigt` | 0,75 | – | `regeln/abnutzung.gd:7`, Sim. |
| `Defekt` | 0 | – | `regeln/abnutzung.gd:7`, `regeln/abnutzung.gd:22`, Sim. |

#### wirtschaft.abnutzung.guete

Gelesen in: `regeln/abnutzung.gd:43`, `regeln/abnutzung.gd:44`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Schlecht` | 1,5 | – | `regeln/abnutzung.gd:8` |
| `Normal` | 1 | – | `regeln/abnutzung.gd:8`, `regeln/abnutzung.gd:43` |
| `Gut` | 0,75 | – | `regeln/abnutzung.gd:8` |
| `Meisterhaft` | 0,5 | – | `regeln/abnutzung.gd:8` |

### wirtschaft.reparatur

Herkunft: N 11: beim Handwerker gegen Gold (Ruf nicht gerechnet), selbst mit Material und Rang; Zahlen A

Gelesen in: `regeln/reparatur.gd:8`, `skripte/spiel.gd:1232`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `handwerker_anteil` | 0,3 | von 0 auf 100 kostet 30 % des Ladenpreises (beute.gd preis), anteilig (Chef 06.12.: Borin 30 %, vorher 0,5) | `regeln/reparatur.gd:29`, Sim. |
| `nicht_magisch` | EPIC, DIVINE | 3.5 (Chef 06.12.): Borin repariert nichts Magisches (episch, goettlich) | `regeln/reparatur.gd:22` |
| `set_plus` | 25 | 3.5 Reparaturset (Chef 06.12.): +set_plus Zustandspunkte, hoechstens bis set_bis; Preis im Gegenstandskatalog (10 Gold), Laden Thessa | `regeln/reparatur.gd:73` |
| `set_bis` | 50 | – | `regeln/reparatur.gd:67`, `regeln/reparatur.gd:73` |
| `set_id` | repair_kit | – | `regeln/reparatur.gd:74` |
| `selbst_anteil` | 0,2 | Material: ein Fuenftel des Ladenpreises, anteilig; braucht die Fertigkeit des Materials mit Rang wie N 11 | Sim. |

#### wirtschaft.reparatur.ruf_rabatt

Gelesen in: `regeln/reparatur.gd:33`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Fremd` | 0 | – | `regeln/reparatur.gd:25` |
| `Bekannt` | 0,1 | – | – |
| `Geschätzt` | 0,2 | – | – |
| `Vertraut` | 0,3 | – | – |

#### wirtschaft.reparatur.rang_ab

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Anfänger` | 1 | – | – |
| `Geselle` | 25 | – | – |
| `Meister` | 50 | – | – |

### wirtschaft.ausruestung

Herkunft: Startausruestung je Waffen- und Ruestungsart: Gegenstand, Ladenpreis alt (Katalog 458), Material und Reparaturrang nach N 11 (A)

Gelesen in: `skripte/spiel.gd:1821`, `skripte/spiel.gd:1826`, Sim.

- **holz:** A: Boegen repariert der Schmied (Geselle), N 11 nennt Boegen beim Gesellen ohne Werkstoff

#### wirtschaft.ausruestung.Einhänder

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ding` | Langschwert | – | `skripte/spiel.gd:1068`, `skripte/spiel.gd:1076`, +9, Sim. |
| `preis` | 15 | – | `regeln/reparatur.gd:36`, `regeln/reparatur.gd:48`, +2, Sim. |
| `material` | Metall | – | Sim. |
| `rang` | Geselle | – | Sim. |

#### wirtschaft.ausruestung.Bogen

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ding` | Kurzbogen | – | `skripte/spiel.gd:1068`, `skripte/spiel.gd:1076`, +9, Sim. |
| `preis` | 25 | – | `regeln/reparatur.gd:36`, `regeln/reparatur.gd:48`, +2, Sim. |
| `material` | Holz | – | Sim. |
| `rang` | Geselle | – | Sim. |

#### wirtschaft.ausruestung.Dolche

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ding` | Dolch | – | `skripte/spiel.gd:1068`, `skripte/spiel.gd:1076`, +9, Sim. |
| `preis` | 2 | – | `regeln/reparatur.gd:36`, `regeln/reparatur.gd:48`, +2, Sim. |
| `material` | Metall | – | Sim. |
| `rang` | Anfänger | – | Sim. |

#### wirtschaft.ausruestung.Stumpfe Waffen

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ding` | Streitkolben | – | `skripte/spiel.gd:1068`, `skripte/spiel.gd:1076`, +9, Sim. |
| `preis` | 5 | – | `regeln/reparatur.gd:36`, `regeln/reparatur.gd:48`, +2, Sim. |
| `material` | Metall | – | Sim. |
| `rang` | Anfänger | – | Sim. |

#### wirtschaft.ausruestung.Mittlere Rüstung

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ding` | Kettenhemd | – | `skripte/spiel.gd:1068`, `skripte/spiel.gd:1076`, +9, Sim. |
| `preis` | 50 | – | `regeln/reparatur.gd:36`, `regeln/reparatur.gd:48`, +2, Sim. |
| `material` | Metall | – | Sim. |
| `rang` | Geselle | – | Sim. |

#### wirtschaft.ausruestung.Leichte Rüstung

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ding` | Lederrüstung | – | `skripte/spiel.gd:1068`, `skripte/spiel.gd:1076`, +9, Sim. |
| `preis` | 10 | – | `regeln/reparatur.gd:36`, `regeln/reparatur.gd:48`, +2, Sim. |
| `material` | Leder | – | Sim. |
| `rang` | Anfänger | – | Sim. |

#### wirtschaft.ausruestung.Schild

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ding` | Schild | – | `skripte/spiel.gd:1068`, `skripte/spiel.gd:1076`, +9, Sim. |
| `preis` | 10 | – | `regeln/reparatur.gd:36`, `regeln/reparatur.gd:48`, +2, Sim. |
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
| `grundwerte` | kraft, gewandtheit, zaehigkeit, verstand, wille, wahrnehmung | – | `regeln/brs_held.gd:90`, `regeln/brs_held.gd:582`, +1 |
| `start` | 1 | – | `regeln/brs_held.gd:101`, `regeln/brs_held.gd:484` |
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
- **Gelesen von:** `regeln/kerbe.gd`, `regeln/mars.gd`

- **bedingungen:** netz (1589.2, DESIGN-GEGNER.md 4 Rollenwechsel): die Spinne ist in der Rolle Fernkampf, ihr Ziel steht weder nah noch im Netz (arena.gd rolle_jetzt); rudel: zwei Woelfe stehen, keiner kreist schon, der Held hat gewaehlt, angreifbar; reihe: ein Gegner deckt einen anderen; nicht_versteckt: der Spaeher steht nicht im Schatten; ruf: Grak hat noch keinen gerufen und es ist ein Platz frei; halbes_leben: unter der Haelfte des Lebens

### absichten.je_art

Gelesen in: `regeln/kerbe.gd:837`, `regeln/mars.gd:2640`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `giant_rat` | (bite, 1) | – | `regeln/mars.gd:133` |
| `giant_bat` | (bite, 1) | – | `regeln/mars.gd:134` |
| `ghoul` | (bite, 1) | – | – |
| `zombie` | (claw, 1) | – | `regeln/mars.gd:3261`, `regeln/mars.gd:3319` |
| `wolf` | (pounce, 2), (circle, 1, rudel) | – | `regeln/mars.gd:127`, `regeln/mars.gd:3257` |
| `dire_wolf` | wolf | – | `regeln/mars.gd:128` |
| `giant_spider` | (venom, 1), (web, 1, netz) | – | `regeln/mars.gd:129`, `regeln/mars.gd:386`, +3 |
| `goblin_archer` | (aim, 1), (aim, 1, nicht_versteckt), (shadow, 1, nicht_versteckt) | – | `regeln/mars.gd:126`, `regeln/mars.gd:386` |
| `goblin` | (slash, 2), (flank, 1, reihe) | – | `regeln/mars.gd:125` |
| `goblin_shaman` | goblin | – | `regeln/mars.gd:136` |
| `hobgoblin_captain` | (heavy, 2), (breakthrough, 1, reihe), (call, 1, ruf), (gather, 1, halbes_leben) | – | `regeln/mars.gd:124` |
| `bugbear` | (morningstar, 2), (paw, 1) | – | `regeln/mars.gd:458` |
| `boar` | (tusks, 1) | – | `regeln/mars.gd:3258`, `regeln/mars.gd:3357` |
| `giant_centipede` | (poison_claws, 1) | – | – |
| `stirge` | (sucker, 1) | – | `regeln/mars.gd:2443`, `regeln/mars.gd:3260` |
| `ochre_jelly` | (tongue, 1) | – | `regeln/mars.gd:3262`, `regeln/mars.gd:3360` |
| `kobold` | (stab, 1) | – | `regeln/mars.gd:135` |
| `skeleton` | (stab, 1) | – | – |

- **1603:** 1603 (Fund Perikles 17.11.): Grundangriffe je Art nach Homer 1057, Kroggs Prankenhieb [1069.ansage.prankenhieb] im Los 2 : 1 wie Wolf, Goblin, Grak; Kobold und Skelett stechen wirklich; _sonst seitdem leer

### absichten.grund_je_art

Herkunft: Chef 14.12., 16:51 „Heap bei Wölfen ist ja eh falsch“: der einfache Angriff je Art im Kerbenkampf (kerbe.gd _absicht); Namen wie je_art (Homer 1057), Wolf beißt; ohne Eintrag bleibt „Hieb“

Gelesen in: `regeln/kerbe.gd:885`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wolf` | bite | – | `regeln/mars.gd:127`, `regeln/mars.gd:3257` |
| `dire_wolf` | bite | – | `regeln/mars.gd:128` |
| `giant_rat` | bite | – | `regeln/mars.gd:133` |
| `giant_bat` | bite | – | `regeln/mars.gd:134` |
| `ghoul` | bite | – | – |
| `zombie` | claw | – | `regeln/mars.gd:3261`, `regeln/mars.gd:3319` |
| `bugbear` | morningstar | – | `regeln/mars.gd:458` |
| `boar` | tusks | – | `regeln/mars.gd:3258`, `regeln/mars.gd:3357` |
| `giant_centipede` | poison_claws | – | – |
| `stirge` | sucker | – | `regeln/mars.gd:2443`, `regeln/mars.gd:3260` |
| `ochre_jelly` | tongue | – | `regeln/mars.gd:3262`, `regeln/mars.gd:3360` |
| `kobold` | stab | – | `regeln/mars.gd:135` |
| `skeleton` | stab | – | – |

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
| `heilen_unter` | 0,5 | A: vor einem Kampf heilt der Held, wenn Leben oder Mana unter der Haelfte: R1 erst Verband, dann Braten, dann Langes Ausruhen, wenn heute noch nicht; alt Kurze Erholungen bis Leben voll | `regeln/kerbe.gd:989`, Sim. |
| `verband_vorrat` | 3 | A: im Dorf nach den Heiltraenken Verbaende bis 3 im Beutel (Preis wirtschaft preise Verband, Wirkung welt verband) | Sim. |
| `fleisch_essen` | ja | A: das erste Teil von Ratte, Wolf, Wildschwein ist Fleisch; der Held behaelt es als Braten (heilt welt heilung roast_meat) statt es zu verkaufen; der Erloes von 1 bis 2 Gold je Stueck bleibt in der Rechnung | Sim. |

## kampftraenke

- **Herkunft der Zahlen:** 481.1 (Jerry 02.11.): Vorschlag Sokrates (Zu 481, Chat 18:58): Kampftraenke mit Preis, je ein Zug, Wirkung nach Kraeuterkunde statt Sperre; seit 876 (857a A, Chef 10.11.) nach Alchemie; Chef 18:55 'zwei Runden unverwundbar'. Alle Zahlen A
- **Gelesen von:** `regeln/mars.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wirkung_grund` | 0,5 | A: Wirkung = 0,5 + 0,05 x Alchemie (857a A), hoechstens 2: ohne Alchemie 0,5 (halbe Wirkung statt Gift), Startwert 10 = 1, Decke Kapitel 1 (24) = 1,7, ab 30 = 2 | `regeln/mars.gd:2029`, Sim. |
| `wirkung_je_alchemie` | 0,05 | – | `regeln/mars.gd:2029`, Sim. |
| `wirkung_max` | 2 | – | `regeln/mars.gd:2029`, Sim. |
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

Gelesen in: `regeln/mars.gd:681`, Sim.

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
| `runden` | 2 | – | `regeln/mars.gd:1687`, Sim. |
| `schutz` | 0,5 | – | Sim. |

- **steinhaut:** A: zwei Runden kommt Schaden x (1 - 0,5 x Wirkung) an; Wirkung 2 = unverwundbar (Chef 18:55)

### kampftraenke.Berserkertrank

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `preis` | 40 | – | Sim. |
| `runden` | 3 | – | `regeln/mars.gd:1687`, Sim. |
| `schaden_plus` | 0,5 | – | Sim. |

- **berserker:** A: drei Runden Waffenschaden x (1 + 0,5 x Wirkung); nicht fuer Zauber

### kampftraenke.Alchemistenfeuer

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schaden` | 10 | – | `regeln/mars.gd:644`, `regeln/mars.gd:1154`, +11, Sim. |
| `fertigkeit` | Wurfwaffen | – | `regeln/mars.gd:663`, `regeln/mars.gd:790`, Sim. |
| `typ` | feuer | – | `regeln/mars.gd:1167`, `regeln/mars.gd:2031`, +6, Sim. |

- **feuer:** A: geworfen (Treffer mit Wurfwaffen und Wahrnehmung), Grundschaden 10 x Wirkung, Feuer; Preis aus 'wirtschaft'; geworfen, wenn sein Grundschaden den der Waffe oder des Zaubers uebersteigt

### kampftraenke.Weihwasser

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schaden` | 10 | – | `regeln/mars.gd:644`, `regeln/mars.gd:1154`, +11, Sim. |
| `fertigkeit` | Wurfwaffen | – | `regeln/mars.gd:663`, `regeln/mars.gd:790`, Sim. |
| `typ` | licht | – | `regeln/mars.gd:1167`, `regeln/mars.gd:2031`, +6, Sim. |
| `nur_untote` | ja | – | `regeln/mars.gd:1060` |

- **weih:** 870.6 A: wie Alchemistenfeuer (alt beide 2W6), Licht, wirkt nur gegen Untote (Homer 870.15); Preis aus 'wirtschaft'

## kampftasche

- **Herkunft der Zahlen:** 532, 935 (Jerry 11.11.; alt ItemKind POTION, BOMB, Battle.useItem): was der Held im Kampf aus der Tasche nimmt; trinken (Heilung: welt heilung), werfen (Ding -> Eintrag in kampftraenke), heilt_zustaende: nimmt alle Zustaende ausser dem Rausch; licht: setzt den Leuchtfunken (Chef 14.12., 18:05: „im Kampf … aus der Tasche den Trank nehme und einen Leuchtfunken aktiviere“), kostet wie jeder Trank eine Kerbe
- **Gelesen von:** `regeln/tabellen.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `trinken` | potion, greater_potion, superior_potion, remedy | – | `regeln/tabellen.gd:56` |
| `licht` | spark_potion | – | `regeln/tabellen.gd:59`, `regeln/tabellen.gd:61` |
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
| `bemerken_felder` | 4 | – | `regeln/brs_held.gd:383` |
| `bemerken_je_gewandtheit` | 0,2 | – | `regeln/brs_held.gd:382` |
| `bemerken_min` | 2 | – | `regeln/brs_held.gd:383` |
| `hinterhalt_je_wahrnehmung` | 0,075 | – | `regeln/brs_held.gd:388` |
| `hinterhalt_min` | 0,4 | – | `regeln/brs_held.gd:388` |
| `sinne_ab` | 3 | A: Monster bemerken den Helden aus bemerken_felder, je Punkt Gewandtheit ueber sinne_ab ein Fuenftelfeld spaeter (abgerundet, Gewandtheit 8: ein Feld), mindestens bemerken_min (alt je zwei Punkte Mod(GES) ein Feld); Hinterhalt je Punkt Wahrnehmung ueber sinne_ab 7,5 % seltener, hoechstens bis 40 %; unter sinne_ab (Volk senkt bis 2, 933) je Punkt 7,5 % haeufiger, Bemerken bleibt durch das Abrunden gleich (alt 15 % je Punkt Mod(WEI)) | `regeln/brs_held.gd:382`, `regeln/brs_held.gd:388`, +1 |
| `wissen_verstand_ab` | 6 | 870d Vorentscheid Sokrates (11.11., 02:00): Schwaechen und Staerken der Gegner vorher sehen ab Verstand 6 (alt INT 12) | `regeln/brs_held.gd:377`, `regeln/mars.gd:3270`, +2 |
| `wissen_siege_min` | 1 | Gedaechtnis je Held (Chef 10.12., 13:23: angewandt, wirksam und Kampf gewonnen; Karte 13:27 Variante 1 Verstand): eine Schwaeche oder Staerke einer Gegnerart ist gelernt nach (wissen_verstand_ab - Verstand) gewonnenen Kaempfen, in denen sie wirkte, mindestens wissen_siege_min (Verstand 5: 1, 4: 2, 3: 3); Staerken und Treffer der Gefaehrten zaehlen mit, Verstand unter 3 rechnet weiter (2: 4); der Ziel-Tipp zeigt nur Bekanntes, ohne ? (Chef 13:35 Ja zu 1, 2, 3, 4; 13:53); Flaggen im Spielstand | `regeln/mars.gd:3285`, `skripte/bestiarium.gd:54` |
| `leiden_zaehigkeit_ab` | 5 | A: Gift und Blutung aus einem Kampf klingen je Punkt Zaehigkeit ueber 5 eine Runde frueher ab (alt Mod(KON)) | `skripte/spiel.gd:918` |

### welt.heilung

Gelesen in: `regeln/mars.gd:2045`, Sim.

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

Gelesen in: `regeln/brs_held.gd:367`, `regeln/brs_held.gd:374`, +2

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `sekunden` | 6 | – | `regeln/brs_held.gd:368` |
| `je_punkt` | 0,5 | – | `regeln/brs_held.gd:368`, `regeln/mars.gd:696`, +2 |
| `mitte` | 10 | – | `regeln/brs_held.gd:368` |
| `je_zwei_stufen` | 1 | – | `regeln/brs_held.gd:369` |
| `min` | 2 | – | `regeln/brs_held.gd:370`, `regeln/mars.gd:698`, +2, Sim. |
| `schwer_kraft` | 7 | – | `regeln/brs_held.gd:374` |

### welt.gebiet

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `forest` | Wald | – | – |
| `deep_forest` | Tiefer Wald | – | – |
| `cave` | Höhle | – | – |

### welt.start

Gelesen in: `regeln/brs_held.gd:101`, `regeln/brs_held.gd:484`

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
| `sammeln_anteil` | 0,28 | A: Grak heilt sich beim Sammeln um diesen Anteil seines vollen Lebens (alt 2W10 gegen 6W10+6 Trefferpunkte, im Mittel 11 von 39 = 28 %; 0,5 nahm 444 bis 11 Punkte bei Stufe 5, 870.6 Tuffy 11.11.) | `regeln/kerbe.gd:1874`, `regeln/mars.gd:2241` |

### zustaende.schaden_anteil

Gelesen in: `regeln/mars.gd:2149`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `POISON` | 0,08 | – | `regeln/mars.gd:157`, `regeln/mars.gd:169`, +8 |
| `BURN` | 0,1 | – | `regeln/mars.gd:158`, `regeln/mars.gd:170`, +4 |
| `BLEED` | 0,06 | – | `regeln/mars.gd:159`, `regeln/mars.gd:171`, +6 |

### zustaende.treffer

Gelesen in: `regeln/mars.gd:1714`, `regeln/mars.gd:1717`, +5

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `SLOW` | -10 | – | `regeln/mars.gd:161`, `regeln/mars.gd:173`, +2 |
| `WEAK` | -10 | – | `regeln/mars.gd:162`, `regeln/mars.gd:174`, +4 |
| `satt` | 5 | – | `regeln/mars.gd:3120`, `regeln/mars.gd:3135` |

### zustaende.schaden_faktor

Gelesen in: `regeln/mars.gd:1711`, `regeln/mars.gd:1714`, +2

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `WEAK` | 0,8 | – | `regeln/mars.gd:162`, `regeln/mars.gd:174`, +4 |
| `satt` | 1,1 | – | `regeln/mars.gd:3120`, `regeln/mars.gd:3135` |

### zustaende.untot_zaeh

Gelesen in: `regeln/mars.gd:725`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `basis` | 95 | – | `regeln/mars.gd:696`, `regeln/mars.gd:726` |
| `je_prozent` | 1,1 | – | `regeln/mars.gd:726` |

## gegenstaende

- **Regel** (`DESIGN-BRS.md` „11. Ausrüstung: Seltenheit, Abnutzung und Reparatur“): Seltenheitsdecke je Kapitel (644 C2): in Kapitel 1 als Beute höchstens ungewöhnlich, Bosse und besondere Funde höchstens selten
- **Herkunft der Zahlen:** 870.6 (N 11, 870a 6 A, 644 B und C): was beim Fund gewuerfelt wird (godot/skripte/beute.gd). Seltenheiten, Gewichte, Decken, Mindeststufen, Preisfaktoren: Startwerte der alten Fassung (Loot.kt, beute.gd); Guete, Werte und Deckel der Zusatzeigenschaften, Gewichtung nach Fertigkeiten: A, bis 444 sie misst (dann Chef)
- **Gelesen von:** `regeln/brs_held.gd`, `skripte/beute.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `seltenheiten` | COMMON, UNCOMMON, RARE, VERY_RARE, EPIC, DIVINE | – | – |
| `kapitel1_ungewoehnlich_ab_stufe` | 2 | – | `skripte/beute.gd:65` |
| `kapitel1_ungewoehnlich_promille` | 150 | – | `skripte/beute.gd:66` |
| `beute_chance` | 0,38 | Chance, dass ein gewoehnlicher Gegner ein Stueck fallen laesst (Loot.drops); Bosse eins der Decke 'besonders' ab selten und 0 bis 2 weitere, Elite eins ab ungewoehnlich | `skripte/beute.gd:210` |
| `preis_grund_plus` | 10 | – | `skripte/beute.gd:336` |
| `preis_je_stufe` | 0,2 | – | `skripte/beute.gd:336` |
| `guete` | Normal, Gut, Meisterhaft | A: Guete beim Fund (gewoehnliche Beute, Bosse und besondere Funde); in Kapitel 1 als gewoehnliche Beute hoechstens Gut; Haendler verkaufen Normal; Einzelstuecke fest. Alt 'plus' (+1 ab selten) geht in Guete auf (870a 6 A) | `regeln/brs_held.gd:486`, `regeln/brs_held.gd:531`, +8 |
| `guete_faktor` | 1, 1,15, 1,3 | A: Faktor auf den Grundschaden der Waffe und den Schutzwert von Ruestung und Schild (N 11 'hebt die Werte der Grundform') | `regeln/brs_held.gd:548`, `regeln/brs_held.gd:556`, +5 |
| `guete_preis` | 1, 1,5, 2,5 | – | `skripte/beute.gd:335` |
| `guete_gewicht_beute` | 85, 12, 3 | – | `skripte/beute.gd:79` |
| `guete_gewicht_besonders` | 50, 35, 15 | – | `skripte/beute.gd:79` |
| `guete_decke_kapitel1` | Gut | – | `skripte/beute.gd:81` |
| `zusatz_schritt_stufen` | 3 | – | `skripte/beute.gd:104` |
| `zusatz_gewicht` | 2 | 644a D: beim Fund wuerfeln Grundwerte als Zusatzeigenschaft mit halbem Gewicht (zusatz_gewicht x grundwert_gewicht) gegenueber den uebrigen (zusatz_gewicht) | `skripte/beute.gd:128` |
| `grundwert_gewicht` | 0,5 | – | `skripte/beute.gd:132` |
| `beute_stufe_ueber_held` | 1 | 644a A: Beute eines Kampfs in der Stufe des staerksten Gegners, hoechstens Heldenstufe + beute_stufe_ueber_held (beute.gd beute_stufe); Gaben ebenso (beute.gd gabe_stufe) | `skripte/beute.gd:224`, `skripte/beute.gd:244` |
| `laden_grundwert_ab_kapitel` | 2 | 644a D (N 11 'Kein Deckel'): Haendler verkaufen erst ab diesem Kapitel Stuecke mit einem Grundwert als Zusatzeigenschaft (beute.gd laden_ohne_grundwert) | `skripte/beute.gd:267` |
| `fertigkeit_grund` | 10 | A (870a 6, kein Klassenfilter): Beute nach den Fertigkeiten des Helden gewichtet: Gewicht je Grundform = fertigkeit_grund + Wert der Fertigkeit, die sie braucht (Waffengruppe, Ruestung, Schild); ohne Fertigkeit fertigkeit_grund + fertigkeit_grund | `skripte/beute.gd:160` |

- **spanne:** 644a A mit Spanne (Chef 12.11., 08:21; DESIGN-BRS.md 11 'Gegenstandsstufe'): die Gegenstandsstufe hebt die Zusatzeigenschaften in Schritten von zusatz_schritt_stufen Stufen (1-3 einmal, 4-6 doppelt, 7-9 dreifach ...); 'spanne' [von, bis] mal Schritt, beim Fund gewuerfelt, am Stueck steht die Zahl, die wirkt; Schutzwert 'wert' mal Schritt; Grundwert je Stueck immer +1; Fertigkeit (episch) +1, ab Stufe 6 +2. Rechnung tools/sim444/stufe644a.py

### gegenstaende.zusatzzahl

Gelesen in: `skripte/beute.gd:22`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `COMMON` | 0 | – | `regeln/brs_held.gd:486`, `regeln/brs_held.gd:531`, +11 |
| `UNCOMMON` | 1 | – | `skripte/beute.gd:12`, `skripte/beute.gd:67`, +4 |
| `RARE` | 2 | – | `skripte/beute.gd:12`, `skripte/beute.gd:206` |
| `VERY_RARE` | 3 | – | `skripte/beute.gd:12` |
| `EPIC` | 4 | – | `skripte/beute.gd:12`, `skripte/beute.gd:355` |
| `DIVINE` | 5 | – | `skripte/beute.gd:12`, `skripte/beute.gd:49`, +1 |

### gegenstaende.gewicht

Gelesen in: `regeln/brs_held.gd:325`, `skripte/beute.gd:52`, +1

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `COMMON` | 560 | – | `regeln/brs_held.gd:486`, `regeln/brs_held.gd:531`, +11 |
| `UNCOMMON` | 270 | – | `skripte/beute.gd:12`, `skripte/beute.gd:67`, +4 |
| `RARE` | 115 | – | `skripte/beute.gd:12`, `skripte/beute.gd:206` |
| `VERY_RARE` | 40 | – | `skripte/beute.gd:12` |
| `EPIC` | 12 | – | `skripte/beute.gd:12`, `skripte/beute.gd:355` |
| `DIVINE` | 3 | – | `skripte/beute.gd:12`, `skripte/beute.gd:49`, +1 |

### gegenstaende.mindeststufe

Gelesen in: `skripte/beute.gd:39`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `EPIC` | 3 | – | `skripte/beute.gd:12`, `skripte/beute.gd:355` |
| `DIVINE` | 5 | – | `skripte/beute.gd:12`, `skripte/beute.gd:49`, +1 |

### gegenstaende.decke_beute

Gelesen in: `skripte/beute.gd:45`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `1` | UNCOMMON | – | – |
| `2` | RARE | – | – |
| `3` | VERY_RARE | – | – |
| `sonst` | EPIC | – | `skripte/beute.gd:43` |

### gegenstaende.decke_besonders

Gelesen in: `skripte/beute.gd:46`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `1` | RARE | – | – |
| `2` | VERY_RARE | – | – |
| `3` | EPIC | – | – |
| `4` | EPIC | – | – |
| `sonst` | DIVINE | – | `skripte/beute.gd:43` |

### gegenstaende.preis_faktor

Gelesen in: `skripte/beute.gd:335`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `COMMON` | 1 | – | `regeln/brs_held.gd:486`, `regeln/brs_held.gd:531`, +11 |
| `UNCOMMON` | 3 | – | `skripte/beute.gd:12`, `skripte/beute.gd:67`, +4 |
| `RARE` | 8 | – | `skripte/beute.gd:12`, `skripte/beute.gd:206` |
| `VERY_RARE` | 20 | – | `skripte/beute.gd:12` |
| `EPIC` | 50 | – | `skripte/beute.gd:12`, `skripte/beute.gd:355` |
| `DIVINE` | 150 | – | `skripte/beute.gd:12`, `skripte/beute.gd:49`, +1 |

### gegenstaende.zusatz

Gelesen in: `regeln/brs_held.gd:78`, `regeln/brs_held.gd:532`, +7

#### gegenstaende.zusatz.STR

Gelesen in: `regeln/brs_held.gd:63`, `regeln/brs_held.gd:197`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:344`, `regeln/brs_held.gd:361`, +2 |
| `grundwert` | kraft | – | `regeln/brs_held.gd:163`, `regeln/brs_held.gd:309`, +3 |

#### gegenstaende.zusatz.DEX

Gelesen in: `regeln/brs_held.gd:63`, `regeln/brs_held.gd:197`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:344`, `regeln/brs_held.gd:361`, +2 |
| `grundwert` | gewandtheit | – | `regeln/brs_held.gd:163`, `regeln/brs_held.gd:309`, +3 |

#### gegenstaende.zusatz.CON

Gelesen in: `regeln/brs_held.gd:64`, `regeln/brs_held.gd:197`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:344`, `regeln/brs_held.gd:361`, +2 |
| `grundwert` | zaehigkeit | – | `regeln/brs_held.gd:163`, `regeln/brs_held.gd:309`, +3 |

#### gegenstaende.zusatz.INT

Gelesen in: `regeln/brs_held.gd:64`, `regeln/brs_held.gd:197`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:344`, `regeln/brs_held.gd:361`, +2 |
| `grundwert` | verstand | – | `regeln/brs_held.gd:163`, `regeln/brs_held.gd:309`, +3 |

#### gegenstaende.zusatz.WIS

Gelesen in: `regeln/brs_held.gd:64`, `regeln/brs_held.gd:197`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:344`, `regeln/brs_held.gd:361`, +2 |
| `grundwert` | wahrnehmung | – | `regeln/brs_held.gd:163`, `regeln/brs_held.gd:309`, +3 |

#### gegenstaende.zusatz.CHA

Gelesen in: `regeln/brs_held.gd:65`, `regeln/brs_held.gd:197`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:344`, `regeln/brs_held.gd:361`, +2 |
| `grundwert` | wille | – | `regeln/brs_held.gd:163`, `regeln/brs_held.gd:309`, +3 |

#### gegenstaende.zusatz.AC

Gelesen in: `regeln/brs_held.gd:66`, `regeln/brs_held.gd:363`, +1

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:344`, `regeln/brs_held.gd:361`, +2 |
| `je_schritt` | ja | – | `skripte/beute.gd:113` |
| `gewicht` | 0,5 | – | `regeln/brs_held.gd:325`, `skripte/beute.gd:52`, +1 |

#### gegenstaende.zusatz.HP

Gelesen in: `regeln/brs_held.gd:66`, `regeln/brs_held.gd:269`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `spanne` | 4, 6 | – | `skripte/beute.gd:111` |

#### gegenstaende.zusatz.SP

Gelesen in: `regeln/brs_held.gd:66`, `regeln/brs_held.gd:270`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `spanne` | 4, 6 | – | `skripte/beute.gd:111` |

#### gegenstaende.zusatz.CRIT

Gelesen in: `regeln/brs_held.gd:67`, `regeln/brs_held.gd:291`, +2

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `spanne` | 2, 4 | – | `skripte/beute.gd:111` |
| `prozent` | ja | – | `regeln/brs_held.gd:77`, `regeln/brs_held.gd:82`, +1 |

#### gegenstaende.zusatz.SPELL

Gelesen in: `regeln/brs_held.gd:67`, `regeln/brs_held.gd:418`, +1

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `spanne` | 8, 12 | – | `skripte/beute.gd:111` |
| `prozent` | ja | – | `regeln/brs_held.gd:77`, `regeln/brs_held.gd:82`, +1 |

#### gegenstaende.zusatz.TENACITY

Gelesen in: `regeln/brs_held.gd:68`, `regeln/brs_held.gd:72`, +3

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `spanne` | 4, 6 | – | `skripte/beute.gd:111` |
| `prozent` | ja | – | `regeln/brs_held.gd:77`, `regeln/brs_held.gd:82`, +1 |

#### gegenstaende.zusatz.SKILL

Gelesen in: `regeln/brs_held.gd:75`, `regeln/brs_held.gd:76`, +5

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd:344`, `regeln/brs_held.gd:361`, +2 |
| `wert2_ab_stufe` | 6 | – | `skripte/beute.gd:114` |
| `ab_seltenheit` | EPIC | – | `skripte/beute.gd:99` |

### gegenstaende.deckel

Gelesen in: `regeln/brs_held.gd:404`

### gegenstaende.erlaubt

Gelesen in: `skripte/beute.gd:90`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `WAFFE` | STR, DEX, CRIT | – | `skripte/beute.gd:95` |
| `FERNWAFFE` | DEX, WIS, CRIT | – | `skripte/beute.gd:95` |
| `FOKUS` | CHA, INT, SPELL, SP, CRIT | – | `skripte/beute.gd:94` |
| `SHIELD` | AC, HP, CON, STR, TENACITY | – | `regeln/brs_held.gd:333`, `regeln/brs_held.gd:343`, +2 |
| `HEAD` | STR, DEX, CON, INT, WIS, CHA, AC, HP, SP, SPELL, TENACITY | – | `skripte/beute.gd:11` |
| `CHEST` | AC, HP, STR, DEX, CON, TENACITY | – | `regeln/brs_held.gd:321`, `regeln/brs_held.gd:335`, +6 |
| `ARMS` | STR, DEX, CRIT, AC | – | `skripte/beute.gd:11` |
| `LEGS` | DEX, CON, AC, HP, TENACITY | – | `skripte/beute.gd:11` |
| `CLOAK` | AC, TENACITY, DEX, CHA, HP | – | `skripte/beute.gd:11` |
| `AMULET` | STR, DEX, CON, INT, WIS, CHA, SPELL, HP, SP, TENACITY | – | `skripte/beute.gd:11` |
| `RING` | STR, DEX, CON, INT, WIS, CHA, CRIT, SPELL, SP | – | `skripte/beute.gd:11`, `skripte/beute.gd:97` |

### gegenstaende.einzelstuecke

Gelesen in: `skripte/beute.gd:253`, `skripte/beute.gd:346`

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

## tragkraft

- **Regel** (`DESIGN-BRS.md` „10. Herstellen und Sammeln“): Tragkraft: Kraft bestimmt, wie viel der Held trägt.
- **Herkunft der Zahlen:** 2.9 Tragkraft (DESIGN-BRS.md 10, E 41; Chef 06.12., 22:3x: Ja zu Vorschlag Ausruestung 21:56 und Nachrechnung 22:30 mit den Lasten von Sokrates 22:31). Grenze = grund + je_kraft x Kraft (Wert mit Uebung und Ausruestung), mit Nimmersatt-Beutel + nimmersatt. Ueber der Grenze unterwegs (Gehen und Rennen) Tempo x Grenze / Last, mindestens tempo_min; im Kampf ohne Wirkung; aufnehmen geht immer
- **Gelesen von:** `regeln/tragkraft.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `grund` | 25 | – | `regeln/tragkraft.gd:12` |
| `je_kraft` | 5 | – | `regeln/tragkraft.gd:12` |
| `nimmersatt` | 25 | – | `regeln/tragkraft.gd:13` |
| `nimmersatt_id` | bottomless_bag | – | `regeln/tragkraft.gd:13`, `skripte/ladenschirm.gd:580` |
| `tempo_min` | 0,5 | – | `regeln/tragkraft.gd:55`, `skripte/held.gd:552` |
| `gang` | schwer | Chef 10.12., 06:12 (Rennen unter Last wie Zeitlupe): wie er ueber der Grenze laeuft (held.gd last_art). heute: wie bisher; tempo: Bewegung nach dem wahren Tempo (unter der Rennschwelle ohne Last geht er); schwer: wie tempo, dazu bei tempo_min um beuge_grad vorgebeugt, Atem sichtbar (atem_last) und hoerbar (keuchen_pegel): Abstand keuchen_s von, bis; nach keuchen_folge Zuegen Pause keuchen_pause_s von, bis; deckel: die Last deckelt nur das Hoechsttempo (Rennen x Grenze / Last), Gehen bleibt. Chef 10.12., 07:33: bei Last nehmen wir B (schwer) | `regeln/tragkraft.gd:58` |
| `beuge_grad` | 16 | – | `skripte/held.gd:553` |
| `atem_last` | 0,8 | – | `skripte/held.gd:556` |
| `keuchen_s` | 2,4, 4,2 | – | `skripte/held.gd:561` |
| `keuchen_folge` | 4 | – | `skripte/held.gd:564` |
| `keuchen_pause_s` | 8, 14 | – | `skripte/held.gd:562` |
| `keuchen_pegel` | 0,3 | – | `skripte/held.gd:568`, `skripte/held.gd:572` |

### tragkraft.last_ruestung

Gelesen in: `regeln/tragkraft.gd:27`

| Eintrag | CLOTH | LIGHT | MEDIUM | HEAVY |
|---|---|---|---|---|
| oberkoerper | 2 | 5 | 10 | 15 |
| teil | 1 | 1 | 2 | 3 |

### tragkraft.last_art

Gelesen in: `regeln/tragkraft.gd:30`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `waffe_haupthand` | 3 | – | – |
| `waffe_beide_haende` | 6 | – | – |
| `schild` | 5 | – | – |
| `fokus` | 1 | – | – |
| `licht` | 1 | – | – |
| `umhang` | 1 | – | – |
| `schmuck` | 0 | – | – |
| `trank` | 0,5 | – | – |
| `wurf` | 0,5 | – | – |
| `werkzeug` | 0,5 | – | – |
| `nahrung` | 0,3 | – | – |
| `rohstoff` | 0,3 | – | – |
| `handlung` | 0 | – | – |

### tragkraft.last_stoff

Gelesen in: `regeln/tragkraft.gd:28`, `regeln/tragkraft.gd:29`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Kraut` | 0,1 | – | – |
| `Pilz` | 0,1 | – | – |
| `Fleisch` | 0,3 | – | – |
| `Knochen` | 0,3 | – | – |
| `Zahn` | 0,3 | – | – |
| `Kralle` | 0,3 | – | – |
| `Fell` | 1 | – | – |
| `Leder` | 1 | – | – |
| `Stoff` | 1 | – | – |
| `Erz` | 2 | – | – |
| `Metall` | 2 | – | – |

## rueckenschild

- **Herkunft der Zahlen:** Chef 11.12., 08:22 (Build 318, Ausrüstung: Schild schwebt in der Luft, nicht direkt am Rücken): der Rückenschild rückt an Körper und Kleidung heran, bis er an der nächsten Stelle so weit (Meter, Ruhehaltung Stehen; heldfigur.gd anlegen_ruecken, Xanthippe) frei steht; negativ: er drückt so tief in Umhang und Stoff (bei 0,005 blieb er am Umhang über den Schulterblättern hängen; bei -0,02 im Bild nichts durchgestochen)
- **Gelesen von:** `skripte/heldfigur.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `luft` | -0,02 | – | `skripte/heldfigur.gd:1883` |

## gang_volk

- **Herkunft der Zahlen:** Chef 10.12., 06:12 (Zwerg geht staksig): Fassungen des Gangs je Volk (heldfigur.gd gang_volk); wahl = gueltige Fassung, Vorgabe heute, bis der Chef waehlt. weit: der Oberschenkel schwingt so viel weiter (laengerer Schritt, weniger Schritte je Sekunde); tempo: Anteil am Tempo unterwegs (Gehen und Rennen)
- **Gelesen von:** `skripte/heldfigur.gd`

| Eintrag | wahl | heute | weit | gemach | beides |
|---|---|---|---|---|---|
| DWARF | gemach | – | weit 1,35 | tempo 0,8 | weit 1,2; tempo 0,88 |
| HALFLING | gemach | – |  | tempo 0,8 |  |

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
| `heavy` | 0,82 | – | `regeln/mars.gd:59`, `regeln/mars.gd:263`, +2 |
| `paw` | 0,3 | 1603 C (Sokrates 24.11., 00:07): Zusatz 0,3, Maß Ringannahme halb gut, Grenze 10 Punkte (tools/sim444/rechnung_1603_ergebnis.md) | `regeln/mars.gd:81`, `regeln/mars.gd:280`, +2 |
| `breakthrough` | 0,41 | – | `regeln/mars.gd:79`, `regeln/mars.gd:291` |
| `venom` | 0,93 | – | `regeln/mars.gd:83`, `regeln/mars.gd:287`, +1 |
| `aim` | 0,64 | – | `regeln/mars.gd:85`, `regeln/mars.gd:289` |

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
| `hinterhalt` | stich | – | – |
| `treffer` | blut | – | – |
| `biss` | biss_blut | – | – |
| `kritisch` | kritisch | – | – |
| `parade` | parade | – | – |
| `parade_waffe` | parade_waffe | – | – |
| `ausweichen` | luftzug | – | – |
| `streifer` | funken | – | – |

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

Gelesen in: `kampf/treffer_fx.gd:46`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `MISSILES` | arkan | – | – |
| `BOMB_SMOKE` | rauch | – | – |
| `FIREBALL` | feuerball | – | – |
| `FIRE_BOLT` | feuerbolzen | – | – |

### fx.zustand

Gelesen in: `kampf/treffer_fx.gd:50`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `BURN` | brennend | – | – |
| `POISON` | vergiftet | – | – |
| `BLEED` | blutend | – | – |
| `STUN` | betaeubt | – | – |
| `SLOW` | verlangsamt | – | – |

### fx.monster

Gelesen in: `kampf/treffer_fx.gd:42`

| Eintrag | sprung |
|---|---|
| wolf | staubschlag |
| dire_wolf | staubschlag |

### fx.effekte

Gelesen in: `kampf/treffer_fx.gd:27`

| Eintrag | art | pfad | farbe | energie | breite | shader | glanz | grau | ton | lichter | groesse | weg |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| klingenspur | spur | res://addons/reeboo_trails/presets/steel_slash.tres | 0,86, 0,84, 0,78, 0,85 | 0,9 | 1 | body_alpha 0,7; edge_width 0,06 |  |  |  |  |  |  |
| luftzug | spur | res://addons/reeboo_trails/presets/dash_wind.tres | 0,7, 0,7, 0,66, 0,3 | 0,35 | 0,5 |  |  |  |  |  |  |  |
| pfeilspur | spur | res://addons/reeboo_trails/presets/arrow_streak.tres | 0,8, 0,77, 0,7, 0,55 | 0,55 |  |  |  |  |  |  |  |  |
| kritisch | teilchen | res://addons/reeboo_vfx/effects/critical_hit.tscn |  |  |  |  | 0,3 | 0,55 | 0,85, 0,62, 0,3 | nein | 0,55 |  |
| parade | teilchen | res://addons/reeboo_vfx/effects/parry_block.tscn |  |  |  |  | 0,3 | 0,75 | 0,9, 0,74, 0,45 | nein | 0,25 | Flash, Ring, Arc, Shield |
| arkan | geschoss | res://addons/reeboo_projectiles/elements/arcane/arcane_projectile.tscn |  |  |  |  |  |  |  |  |  |  |
| rauch | teilchen | res://addons/reeboo_vfx/effects/smoke_poof.tscn, res://addons/reeboo_vfx/pack3_effects/smoke_poof.tscn |  |  |  |  |  |  |  |  |  |  |
| brennend | teilchen | res://addons/reeboo_vfx/effects/burning.tscn |  |  |  |  |  |  |  |  |  |  |
| vergiftet | teilchen | res://addons/reeboo_vfx/status_effects/poisoned.tscn |  |  |  |  |  |  |  |  |  |  |
| blutend | teilchen | res://addons/reeboo_vfx/status_effects/bleeding.tscn |  |  |  |  |  |  |  |  |  |  |
| betaeubt | teilchen | res://addons/reeboo_vfx/status_effects/shocked.tscn |  |  |  |  |  |  |  |  |  |  |
| verlangsamt | teilchen | res://addons/reeboo_vfx/status_effects/chilled.tscn |  |  |  |  |  |  |  |  |  |  |

#### fx.effekte.blut

Gelesen in: `kampf/treffer_fx.gd:147`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | 438a Teil 2 (zwei Prüfer zu Film 33: leuchtend rote Scheiben und Bänder an den Wölfen; Sokrates 13.12., 10:48: bekommt das Aussehen des Bisses, nur Gold, Feuer, Magie glänzen): Tropfen, matt, dunkel wie biss_blut; etwas heller und größer, weil die Tropfen mit dessen Werten am schwarzen Fell nicht zu sehen waren (Film 34, Bild 74 bis 84, 1262 bis 1272). Richard 14.12. (Sokrates 16:52 zu 322.9: Blut der Treffer wie das neue Bissblut): dieselben Werte wie biss_blut | – |
| `blut` | ja | – | `kampf/treffer_fx.gd:147` |
| `pfad` | res://addons/reeboo_vfx/pack3_effects/blood_hit.tscn | – | `kampf/treffer_fx.gd:55` |
| `glanz` | 0,3 | – | `kampf/treffer_fx.gd:318` |
| `grau` | 0,3 | – | `kampf/treffer_fx.gd:319` |
| `ton` | 0,5, 0,02, 0,03 | – | `kampf/treffer_fx.gd:323` |
| `hell` | 0,8 | – | `kampf/treffer_fx.gd:320` |
| `groesse` | 1 | – | `kampf/treffer_fx.gd:143`, `kampf/treffer_fx.gd:151`, +4 |
| `weg` | Splash, Mist, Blobs | – | `kampf/treffer_fx.gd:270` |

| Eintrag | Droplets |
|---|---|
| teile | anzahl 50; masse 0,08, 0,12; groesse 0,3, 1,9; tempo 1,5, 4,5; streuung_grad 70; fall 9,8; ballung 1; kugel_m 0,05 |

#### fx.effekte.biss_blut

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | 438a Teil 2 (zwei Prüfer zu Film 25, Sokrates 13.12., 00:00: Blut am Getroffenen, keine flachen Scheiben): Blut des Bisses ohne die flache Scheibe (Splash) und die runden Kleckse (Blobs); hängt am Gebissenen. Sokrates 13.12., 08:30 (Film 29: „flache, glatte rote Fläche … nicht wie Spritzer“; Tropfen und Spritzer, die kurz fliegen und fallen, mattes dunkles Rot): ohne die rote Wolke (Mist), die runden Kleckse blieben hellrot und flach (Probe 13.12.); teile = je Knoten des Effekts Zahl, Maße des Vierecks (m), Größe (von, bis), Tempo (m/s von, bis), Streuung, Fall (m/s²), Ballung (1 = alle zugleich), Kugel des Beginns (m). Richard 14.12. (Chef 16:07 zu 322.9: „ich nehme Schaden, aber Blut gibt es keins mehr“; gemessen tests/blut_sichtbar_3229.gd: 0 rote Bildpunkte um den Helden): Tropfen heller, größer, mehr, weiter matt (glanz) | – |
| `blut` | ja | – | `kampf/treffer_fx.gd:147` |
| `pfad` | res://addons/reeboo_vfx/pack3_effects/blood_hit.tscn | – | `kampf/treffer_fx.gd:55` |
| `glanz` | 0,3 | – | `kampf/treffer_fx.gd:318` |
| `grau` | 0,3 | – | `kampf/treffer_fx.gd:319` |
| `ton` | 0,5, 0,02, 0,03 | – | `kampf/treffer_fx.gd:323` |
| `hell` | 0,8 | – | `kampf/treffer_fx.gd:320` |
| `groesse` | 1 | – | `kampf/treffer_fx.gd:143`, `kampf/treffer_fx.gd:151`, +4 |
| `weg` | Splash, Mist, Blobs | – | `kampf/treffer_fx.gd:270` |

| Eintrag | Droplets |
|---|---|
| teile | anzahl 50; masse 0,08, 0,12; groesse 0,3, 1,9; tempo 1,5, 4,5; streuung_grad 70; fall 9,8; ballung 1; kugel_m 0,05 |

#### fx.effekte.parade_waffe

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | (10) Parade mit der Waffe ohne Schild, kleiner als am Schild (Chef 15.12., 18:18 „gerne mit kleinerem Blitz“) | – |
| `pfad` | res://addons/reeboo_vfx/effects/parry_block.tscn | – | `kampf/treffer_fx.gd:55` |
| `glanz` | 0,15 | – | `kampf/treffer_fx.gd:318` |
| `grau` | 0,75 | – | `kampf/treffer_fx.gd:319` |
| `ton` | 0,9, 0,74, 0,45 | – | `kampf/treffer_fx.gd:323` |
| `lichter` | nein | – | `kampf/treffer_fx.gd:272` |
| `weg` | Flash, Ring, Arc, Shield | – | `kampf/treffer_fx.gd:270` |
| `groesse` | 0,12 | – | `kampf/treffer_fx.gd:143`, `kampf/treffer_fx.gd:151`, +4 |

#### fx.effekte.funken

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | – | – |
| `pfad` | res://addons/reeboo_vfx/effects/parry_block.tscn | – | `kampf/treffer_fx.gd:55` |
| `glanz` | 0,3 | – | `kampf/treffer_fx.gd:318` |
| `grau` | 0,75 | – | `kampf/treffer_fx.gd:319` |
| `ton` | 0,9, 0,74, 0,45 | – | `kampf/treffer_fx.gd:323` |
| `lichter` | nein | – | `kampf/treffer_fx.gd:272` |
| `weg` | Flash, Ring, Arc, Shield, Clang, Glint | – | `kampf/treffer_fx.gd:270` |
| `groesse` | 0,12 | – | `kampf/treffer_fx.gd:143`, `kampf/treffer_fx.gd:151`, +4 |
| `mitte_y` | 1,2 | – | `kampf/treffer_fx.gd:154` |

- **funken:** 438a Streifer (11.12.): nur Sparks und Metal der Parade; mit Clang und Glint leuchtete der Effekt golden über die Szene (Film 11, Bild 750)

#### fx.effekte.goldspur

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | spur | Ignaz 16.12. (Vorauswahl 7, Chef 06:44): Spur epischer und göttlicher Waffen, Gold darf glänzen; Farbe gedämpft wie die Stahlspur | – |
| `pfad` | res://addons/reeboo_trails/presets/holy_edge.tres | – | `kampf/treffer_fx.gd:55` |
| `farbe` | 0,85, 0,66, 0,3, 0,8 | – | `kampf/treffer_fx.gd:101` |
| `energie` | 0,9 | – | `kampf/treffer_fx.gd:110` |
| `breite` | 1 | – | `kampf/treffer_fx.gd:198` |

| Eintrag | body_alpha | edge_width |
|---|---|---|
| shader | 0,7 | 0,06 |

#### fx.effekte.stich

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | Ignaz 16.12. (Vorauswahl 25, Chef 06:44): nur beim Stich aus dem Hinterhalt | – |
| `pfad` | res://addons/reeboo_combat/effects/impacts/hit_stab.tscn | – | `kampf/treffer_fx.gd:55` |
| `lichter` | nein | – | `kampf/treffer_fx.gd:272` |
| `groesse` | 0,5 | – | `kampf/treffer_fx.gd:143`, `kampf/treffer_fx.gd:151`, +4 |

| Eintrag | staerke |
|---|---|
| kampf | 0,8 |

#### fx.effekte.feuerball

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | geschoss | Ignaz 15.12. (Vorauswahl 51): Glutkugel fliegt als Feuerball, Feuer darf glänzen | – |
| `pfad` | res://addons/reeboo_combat/effects/projectiles/projectile_fireball.tscn | – | `kampf/treffer_fx.gd:55` |
| `lichter` | nein | – | `kampf/treffer_fx.gd:272` |
| `groesse` | 0,6 | – | `kampf/treffer_fx.gd:143`, `kampf/treffer_fx.gd:151`, +4 |

| Eintrag | staerke |
|---|---|
| kampf | 0,8 |

#### fx.effekte.feuerbolzen

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | geschoss | Ignaz 15.12. (Vorauswahl 41): Funkenpfeil fliegt als Feuerbolzen | – |
| `pfad` | res://addons/reeboo_combat/effects/projectiles/projectile_fire_bolt.tscn | – | `kampf/treffer_fx.gd:55` |
| `lichter` | nein | – | `kampf/treffer_fx.gd:272` |
| `groesse` | 0,6 | – | `kampf/treffer_fx.gd:143`, `kampf/treffer_fx.gd:151`, +4 |

| Eintrag | staerke |
|---|---|
| kampf | 0,8 |

#### fx.effekte.parade_funken

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | Ignaz 15.12. (Chef 14:10 Vorauswahl 22): Funkenschauer Klinge auf Klinge, Combat Mega R1; Abwechslung zur Parade (fx.alternativen) | – |
| `pfad` | res://addons/reeboo_combat/effects/impacts/hit_parry_sparks.tscn | – | `kampf/treffer_fx.gd:55` |
| `lichter` | nein | – | `kampf/treffer_fx.gd:272` |
| `groesse` | 0,5 | – | `kampf/treffer_fx.gd:143`, `kampf/treffer_fx.gd:151`, +4 |

| Eintrag | staerke |
|---|---|
| kampf | 0,8 |

#### fx.effekte.klirren

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | Ignaz 15.12. (Vorauswahl 21): Rüstung klirrt, Abwechslung zum Streifer-Funken | – |
| `pfad` | res://addons/reeboo_combat/effects/impacts/hit_armor_clang.tscn | – | `kampf/treffer_fx.gd:55` |
| `lichter` | nein | – | `kampf/treffer_fx.gd:272` |
| `groesse` | 0,5 | – | `kampf/treffer_fx.gd:143`, `kampf/treffer_fx.gd:151`, +4 |
| `mitte_y` | 1,2 | – | `kampf/treffer_fx.gd:154` |

| Eintrag | staerke |
|---|---|
| kampf | 0,7 |

#### fx.effekte.krit_funken

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | Ignaz 15.12. (Vorauswahl 31): Funkenfächer in Gold, Abwechslung zum Goldstern | – |
| `pfad` | res://addons/reeboo_combat/effects/impacts/hit_critical.tscn | – | `kampf/treffer_fx.gd:55` |
| `lichter` | nein | – | `kampf/treffer_fx.gd:272` |
| `groesse` | 0,5 | – | `kampf/treffer_fx.gd:143`, `kampf/treffer_fx.gd:151`, +4 |

| Eintrag | farben | staerke |
|---|---|---|
| kampf | (1, 0,86, 0,55), (0,85, 0,62, 0,3), (0,4, 0,2, 0,08) | 0,8 |

#### fx.effekte.wuchtschlag

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | Ignaz 15.12. (Vorauswahl 26): Keule, Hammer; Abwechslung zum Staubschlag | – |
| `pfad` | res://addons/reeboo_combat/effects/impacts/hit_heavy_smash.tscn | – | `kampf/treffer_fx.gd:55` |
| `lichter` | nein | – | `kampf/treffer_fx.gd:272` |
| `groesse` | 0,45 | – | `kampf/treffer_fx.gd:143`, `kampf/treffer_fx.gd:151`, +4 |

| Eintrag | staerke |
|---|---|
| kampf | 0,6 |

#### fx.effekte.staubschlag

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | – | – |
| `pfad` | res://addons/reeboo_vfx/effects/dust_impact.tscn | – | `kampf/treffer_fx.gd:55` |
| `glanz` | 0,55 | – | `kampf/treffer_fx.gd:318` |
| `grau` | 0,5 | – | `kampf/treffer_fx.gd:319` |
| `ton` | 0,42, 0,37, 0,3 | – | `kampf/treffer_fx.gd:323` |
| `hell` | 1 | – | `kampf/treffer_fx.gd:320` |
| `lichter` | nein | – | `kampf/treffer_fx.gd:272` |
| `weg` | Flash, Ring, Wave, Specks | – | `kampf/treffer_fx.gd:270` |
| `groesse` | 0,3 | – | `kampf/treffer_fx.gd:143`, `kampf/treffer_fx.gd:151`, +4 |

| Eintrag | alpha_scale | softness | erosion_edge | puff_shading | Roll | Plume |
|---|---|---|---|---|---|---|
| schader | 1 | 0,85 | 0,25 | 0,4 |  |  |
| teile |  |  |  |  | anzahl 22; groesse 0,5, 0,9 | groesse 0,7, 1,1 |

### fx.spur_selten

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `EPIC` | goldspur | Ignaz 16.12.: Spur der Waffe nach Seltenheit (kampfort.gd _fx_szene2); sonst die der Waffengruppe | – |
| `DIVINE` | goldspur | – | – |

### fx.alternativen

Gelesen in: `kampf/treffer_fx.gd:71`

| Eintrag | mit | anteil |
|---|---|---|
| kritisch | krit_funken | 0,5 |
| parade | parade_funken | 0,5 |
| parade_waffe | parade_funken | 0,5 |
| funken | klirren | 0,5 |
| Stumpfe Waffen/treffer | wuchtschlag | 0,5 |

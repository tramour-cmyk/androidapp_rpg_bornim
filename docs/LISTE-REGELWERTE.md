# Regelwerte (erzeugt, nicht von Hand ändern)

Nachschlagen (969, Chef 11.11., 15:49): jede Zahl des Bornimer Rollenspielsystems, mit der das Spiel heute rechnet, je Block die Regel als Satz (`DESIGN-BRS.md`), Formel und Erläuterung, die heutige Zahl und wo sie im Spiel gelesen wird. Aus `tools/sim444/werte.json` mit `python3 tools/regelwerte.py`.

**Stand:** 41 Blöcke; die Seite gehört zu `werte.json` und zum Spielcode desselben Commits (der Bau prüft den Gleichstand mit `--pruefen`).

- **Ändern:** nur in `werte.json` auf einem Arbeitszweig (das Spiel liest die Datei, also testet der Chef); im selben Commit das Werkzeug laufen lassen und die Seite mit committen. Wer Einfluss nehmen will, nennt Block und Wert (z. B. `ueben.bedarf_teiler`).
- **Herkunft** je Block: N = Nachschlagewerk DESIGN-BRS.md, B = LISTE-BESTIARIUM.md 'Werte 2.0', A = Annahme (im Nachschlagewerk ohne Zahl, hier gesetzt, damit gerechnet werden kann).
- **wirkt in:** Dateien, die den Block lesen und den Schlüssel nennen (Spielcode ohne Tests, dazu die Simulation `tools/sim444`); Pfade unter `godot/`, „Sim.“ = die Simulation `tools/sim444` liest den Wert auch; „–“ heißt: im Code nicht unter diesem Namen gefunden (oft nur Simulation, über eine Hilfsfunktion gelesen oder noch nicht gebaut).

**Blöcke:** [lauf](#lauf), [kerbe](#kerbe), [held](#held), [kampf](#kampf), [proben](#proben), [gegenwirkung](#gegenwirkung), [erfahrung](#erfahrung), [ueben](#ueben), [lehrmeister](#lehrmeister), [waffen](#waffen), [schulen](#schulen), [zauber](#zauber), [handlungen](#handlungen), [ruestungen](#ruestungen), [herkuenfte](#herkuenfte), [arena](#arena), [merkmale](#merkmale), [wirtschaft](#wirtschaft), [fortschritt](#fortschritt), [erschaffung](#erschaffung), [absichten](#absichten), [rast_1046](#rast_1046), [kampftraenke](#kampftraenke), [welt](#welt), [zustaende](#zustaende), [gegenstaende](#gegenstaende), [tragkraft](#tragkraft), [anzeige](#anzeige), [schwierigkeit](#schwierigkeit), [rueckenschild](#rueckenschild), [schild_block](#schild_block), [gang_schulter](#gang_schulter), [gang_volk](#gang_volk), [zweihand_haltung](#zweihand_haltung), [sammeln_haltung](#sammeln_haltung), [absicht_zusatz](#absicht_zusatz), [fx](#fx), [pfeile](#pfeile), [monster](#monster), [kennungen](#kennungen), [monsterregeln](#monsterregeln)

## lauf

- **Herkunft der Zahlen:** Auftrag 444: je Fall 1000 Kaempfe; Fortschritt: Laeufe je Herkunft (A)
- **Gelesen von:** `regeln/kerbe.gd`, `tools/sim444/sim.py`, `tools/sim444/handlungen.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `kaempfe_je_fall` | 1000 | – | Sim. |
| `fortschritt_laeufe` | 400 | – | Sim. |
| `stufen` | 1, 2, 3, 4, 5, 6 | – | Sim. |
| `zufallskeim` | 444 | – | Sim. |
| `max_runden` | 60 | – | `regeln/kerbe.gd`, Sim. |

## kerbe

- **Herkunft der Zahlen:** 930.6 (DESIGN-GLUT.md 3-5, Bauplan 10 Stufe 1): Kerbensystem, Regelkern regeln/kerbe.gd hinter dem Schalter an (false: alter Kampf bis zur Abnahme; ersetzt: an, im ganzen Spiel seit Testbuild 313, abgenommen Chef 09.12., 12:14, PROJEKTPLAN 2.3 „Kerben am Gerät“); Zahlen aus der Rechnung tools/sim444/glut2.py (930.5, nachgerechnet Sokrates 14.11., 20:45), alles A bis zum Test des Chefs
- **Gelesen von:** `regeln/ebene.gd`, `regeln/kerbe.gd`, `skripte/menue.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `an` | ja | – | `regeln/kerbe.gd`, `skripte/menue.gd` |
| `held` | 3 | – | `regeln/kerbe.gd`, `skripte/menue.gd` |
| `gegner` | 2 | Regel 17, 21 (glut2.py planen, gegner_zug): wer lauert (Kobold, solange der Held nicht nah ist, einen Zug; Grak und Kobold mit uebrigen Kerben nach dem Schlag); Wahl der Ansage je Art in Anteilen; Spaeher bleibt weit; Prankenhieb (Krogg, 3 Kerben, Ring, Wehr hilft nicht, schleudert auf fern, danach offen); Netz (Spinne aus fern, Ring, Treffer zieht heran und nimmt eine Kerbe); Schamane heilt um schamane_heilung, sammelt Kraft (naechster Schlag eines anderen gross) | `regeln/kerbe.gd` |
| `boss` | 3 | – | `regeln/kerbe.gd` |
| `mindestens` | 1 | – | `regeln/kerbe.gd` |
| `schritt` | 1 | – | `regeln/kerbe.gd` |
| `schuss_felder` | 2 | – | `regeln/kerbe.gd` |
| `loesen` | 1 | – | `regeln/kerbe.gd` |
| `tun` | 1 | – | `regeln/kerbe.gd` |
| `tun_schwer` | 2 | – | `regeln/kerbe.gd` |
| `trank` | 1 | – | `regeln/kerbe.gd` |
| `pfeil_wechseln` | 1 | – | `kampf/kerbbild.gd`, `regeln/kerbe.gd` |
| `nebenhand` | 1 | – | `regeln/kerbe.gd` |
| `kraft_schoepfen` | 1 | – | `regeln/kerbe.gd` |
| `fliehen` | 3 | – | `regeln/kerbe.gd` |
| `schwer` | Glutstrahlen, Flammenfächer, Glutkugel, Wuchtschlag, Schädelstoß, Durchschlag, Zwei auf einmal, Schildstoß | – | `regeln/kerbe.gd` |
| `vertiefen` | 0,25 | Regel 7: je uebrige Kerbe im Tun dieses Zugs Schaden mal (1 + vertiefen); 930.5: 15 % zu schwach, 25 % am ausgeglichensten | `regeln/kerbe.gd` |
| `antwort_anteil` | 0,5 | Regel 7, 8: Gegenschlag und Wachschuss mit antwort_anteil des Schadens, nie kritisch, voll ab antwort_voll_ab der Waffenfertigkeit (Geselle); Wehr je Kerbe ein Schlag mit wehr_ungunst, gegen grosse Schlaege der Ring langsamer (Fenster mal wehr_ring_faktor, A) | `regeln/kerbe.gd` |
| `antwort_voll_ab` | 25 | – | `regeln/kerbe.gd` |
| `wehr_ungunst` | -25 | – | `regeln/kerbe.gd` |
| `wehr_ring_faktor` | 1,5 | – | `regeln/kerbe.gd` |
| `offen_faktor` | 1,25 | 1366 (1288b A, Chef 16.11.): wer in Gegenschlag steht, wenn ein grosser Schlag kommt, steht offen: Gunst fuer den Schlag (wie ungunst, umgekehrt), Schaden mal offen_faktor; Wehr gegen kleine Schlaege nur wehr_klein_anteil von wehr_ungunst (15 statt 25 Punkte) | `regeln/kerbe.gd` |
| `wehr_klein_anteil` | 0,6 | – | `regeln/kerbe.gd` |
| `gross_kosten` | 2 | Regel 2, 3, 6, 10, 11, 13: je weiteres Feld, Loesen aus nah, Tun, schweres Tun (festes Vertiefen ohne Schadensplus), Trank, Pfeil wechseln (K1-135, Chef 01.01.: kein Waffenwechsel, kostet eine Kerbe), Kraft schoepfen, Fliehen (alle Kerben) | `regeln/kerbe.gd` |
| `gross_faktor` | 1,6 | – | `regeln/kerbe.gd` |
| `ringe_je_gegnerzug` | 2 | Regel 9, 16: grosser Schlag kostet gross_kosten und kommt mit Ring, Schaden mal gross_faktor; hoechstens ringe_je_gegnerzug Ringe je Gegnerzug, weitere ohne Ring | `regeln/kerbe.gd` |
| `taumeln_anteil` | 0,2 | Regel 19 (1352a A, Chef 16.11.): verliert ein Gegner seit seiner Ansage eines grossen Schlags diesen Anteil seines Lebens (jeder Schaden), geht der Schlag ins Leere | `regeln/kerbe.gd` |
| `gold_ab_stufe` | 4 | Regel 12: ab Heldenstufe, einmal je Kampf, nach perfektem Ring oder Leben unter dem Anteil; vierte Kerbe im naechsten Zug | `regeln/kerbe.gd` |
| `gold_unter_leben` | 0,5 | – | `regeln/kerbe.gd` |
| `ungunst` | -25 | Fledermaus flattert (Tun des Helden mit Ungunst, Antworten ohne); nach dem Prankenhieb ist Krogg offen (naechstes Tun mit Gunst): 25 Punkte wie Umreissen | `regeln/kerbe.gd` |
| `lauern_arten` | Kobold, Grak | – | `regeln/kerbe.gd` |
| `anspringen_arten` | Wolf, Grimmzahn | Chef 08.12., 22:50 (4A; DESIGN-AKTIONSPUNKTE 340): der grosse Schlag dieser Arten heisst Anspringen und reisst um (merkmale umreissen: eine Kerbe weniger, naechster Angriff Ungunst); glut2.py kennt es nicht | `regeln/kerbe.gd` |
| `atemlos_minus` | 1 | Chef 08.12., 22:50 (1A): wer atemlos in den Kampf rennt, beginnt den ersten Zug mit so vielen Kerben weniger (alt Initiative -25); A, bis 444 misst | `regeln/kerbe.gd` |

- **haushalt:** Regel 1, 15: Kerben je Zug Held, gewoehnlicher Gegner, Boss; nie unter mindestens (Umreissen, Netz nehmen je eine)
- **arena:** 2152, abgeleitet, vorläufig bis zum Testbuild Kampf (Sokrates 01.12., 03:10 auf 2152-Ü5): ein Feld (freier Schritt, weiteres Feld je Kerbe, Lösen, Netz, Absetzen) ist eine Abstandsstufe in Metern der Arena, Länge = Lücke vom Stellplatz bis nah (Held allein gegen Vierbeiner vorn allein, arena.gd), im Code aus der Geometrie berechnet (kerbe.gd feld_m), keine freie Zahl; Schussweite (Wachschuss, Grenze fern/weit) = nah + schuss_felder Felder; Wachschuss je Kerbe ein Schuss vor jedem Feld in Schussweite

### kerbe.frei

Gelesen in: `regeln/ebene.gd`, `regeln/kerbe.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schnell` | 2 | – | `regeln/kerbe.gd` |
| `normal` | 1 | – | `regeln/ebene.gd`, `regeln/kerbe.gd`, +1 |
| `langsam` | 0 | – | `regeln/kerbe.gd` |

### kerbe.held_tempo

Gelesen in: `regeln/kerbe.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schnell_ab_gewandtheit` | 6 | – | `regeln/kerbe.gd` |
| `stufe_weniger` | Schwere Rüstung | – | `regeln/kerbe.gd` |

### kerbe.tempo_gegner

Gelesen in: `regeln/ebene.gd`, `regeln/kerbe.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Riesenratte` | schnell | – | – |
| `Kobold` | normal | – | `regeln/kerbe.gd` |
| `Riesenegel` | schnell | – | – |
| `Wolf` | schnell | – | – |
| `Wildschwein` | schnell | – | – |
| `Riesen-Hundertfüßer` | normal | – | – |
| `Goblin` | normal | – | – |
| `Goblin-Späher` | normal | – | `regeln/kerbe.gd` |
| `Skelett` | normal | – | – |
| `Wiedergänger` | langsam | – | – |
| `Riesenfledermaus` | schnell | – | `regeln/kerbe.gd` |
| `Goblin-Schamane` | normal | – | `regeln/kerbe.gd` |
| `Riesenspinne` | normal | – | – |
| `Tiefwaldspinne` | normal | – | – |
| `Grabhund` | normal | – | – |
| `Säureschnecke` | langsam | – | – |
| `Krogg` | normal | – | `regeln/kerbe.gd` |
| `Grimmzahn` | schnell | – | `regeln/kerbe.gd` |
| `Grak` | normal | – | `regeln/kerbe.gd` |

### kerbe.lesen

Gelesen in: `regeln/kerbe.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `basis` | 2 | – | `regeln/kerbe.gd` |
| `teiler` | 4 | – | `regeln/kerbe.gd` |
| `spaehen_teiler` | 5 | – | `regeln/kerbe.gd` |
| `geselle` | 25 | – | `regeln/kerbe.gd` |
| `geselle_plus` | 1 | – | `regeln/kerbe.gd` |
| `mindestens_boss` | 1 | – | `regeln/kerbe.gd` |
| `groesse_ab` | 1 | – | `regeln/kerbe.gd` |
| `gegenwert_sonst` | 3 | – | `regeln/kerbe.gd` |

| Eintrag | Riesenratte | Wolf | Jungwolf | Wildschwein | Riesen-Hundertfüßer | Riesenspinne | Tiefwaldspinne | Riesenfledermaus | Riesenegel | Goblin | Goblin-Späher | Goblin-Schamane | Kobold | Skelett | Wiedergänger | Grabhund | Säureschnecke | Krogg | Grimmzahn | Grak |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| gegenwert | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 1 | 3 | 3 | 3 | 3 | 4 | 4 | 4 | 2 | 6 | 6 | 8 |

### kerbe.taeuschen

Gelesen in: `regeln/kerbe.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arten` | Goblin-Späher, Grimmzahn, Grak | – | `regeln/kerbe.gd` |
| `anteil` | 0,3 | – | `regeln/kerbe.gd` |

### kerbe.plan

Gelesen in: `regeln/kerbe.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `gross_nah` | 0,35 | – | `regeln/kerbe.gd` |
| `gross_nah_halb` | 0,5 | – | `regeln/kerbe.gd` |
| `gross_fern` | 0,4 | – | `regeln/kerbe.gd` |
| `prankenhieb` | 0,5 | – | `regeln/kerbe.gd` |
| `prankenhieb_kosten` | 3 | – | `regeln/kerbe.gd` |
| `schamane_heilen` | 0,6 | – | `regeln/kerbe.gd` |
| `schamane_heilen_unter` | 0,6 | – | `regeln/kerbe.gd` |
| `schamane_kraft` | 0,35 | – | `regeln/kerbe.gd` |
| `schamane_heilung` | 8 | – | `regeln/kerbe.gd` |
| `spaeher_weit` | ja | – | `regeln/kerbe.gd` |

### kerbe.vorschlag

Gelesen in: `regeln/kerbe.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ausweich_richtungen` | 16 | – | `regeln/kerbe.gd` |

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
| `grundwert_min` | 3 | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `grundwert_max` | 8 | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `punkte_frei` | 6 | – | – |
| `punkte_frei_variante` | 9 | – | – |
| `startfertigkeit` | 10 | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `leben_basis` | 10 | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `leben_je_stufe` | 5 | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `leben_je_zaehigkeit` | 2 | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, +1, Sim. |
| `mana_basis` | 10 | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `mana_je_wille` | 5 | – | `regeln/brs_held.gd`, `regeln/mars.gd`, +1, Sim. |
| `mana_nach_sieg_je_wille` | 0,5 | 1411 A (Chef 16.11., 19:32): nach jedem gewonnenen Kampf Mana + Wille x 0,5, aufgerundet, hoechstens bis zum Hoechstwert (1478) | `regeln/brs_held.gd`, Sim. |
| `kapitelgrenze` | 6 | – | `regeln/brs.gd`, Sim. |
| `rangdecken_kapitel` | 24, 49 | Kapitel 1: Anfaenger bis 24, Bewaehrungsprobe, dann Geselle bis 49 (N 3, N 5 Tabelle 'Kapitel als Takt') | `regeln/brs_fertigkeit.gd`, Sim. |

## kampf

- **Regel** (`DESIGN-BRS.md` „Entwurf A zur Entscheidung: Rechenmodelle für den Kampf“): Gemeinsam ist allen: Schaden = (Waffe + Grundwert + Fertigkeit) × Faktor − Rüstung, kleine Streuung.
- **Regel** (`DESIGN-BRS.md` „4. Heldenstufe und Erfahrung“): Wahrnehmung – Trefferchance im Fernkampf + 1 Prozentpunkt je Punkt
- **Herkunft der Zahlen:** Modell D (N Entwurf A) und N 4; Streuung und Erstschlag A
- **Gelesen von:** `regeln/brs.gd`, `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, `regeln/kerbe.gd`, `regeln/mars.gd`, `skripte/menue.gd`, `tools/sim444/sim.py`, `tools/sim444/handlungen.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `trefferchance_basis` | 70 | – | `regeln/brs.gd`, Sim. |
| `trefferchance_je_punkt` | 0,5 | – | `regeln/brs.gd`, `regeln/mars.gd`, Sim. |
| `trefferchance_min` | 5 | – | `regeln/brs.gd`, Sim. |
| `trefferchance_max` | 95 | – | `regeln/brs.gd`, Sim. |
| `stufenfaktor_je_stufe` | 0,1 | – | `regeln/brs.gd`, Sim. |
| `fertigkeit_im_schaden_je_punkt` | 0,01 | – | `regeln/brs.gd`, `regeln/brs_held.gd`, Sim. |
| `ruestungsfertigkeit_im_abzug_je_punkt` | 0,01 | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, +1, Sim. |
| `abzug_deckel` | 0,5 | 481.2 A (Chef 15.11., 12:44): Rüstung und Schild ziehen höchstens diesen Anteil eines Treffers ab, für Helden und Gegner | `regeln/brs.gd`, Sim. |
| `ruestung_faengt_ganz` | ja | (10) Chef 15.12., 13:51 „67. Ich folge deinem Rat. Also A und der kritische Treffer schlägt zu.“; 13:52 „Rüstung fängt ab, wenn der Rüstungswert höher ist als der Schadenswert“: ist der Abzug höher als der Schaden, 0 Schaden (der Deckel gilt dann nicht), außer beim kritischen Treffer (docs/regeln/kampf-ebene-nachtraege.md 22) | `regeln/brs.gd`, Sim. |
| `glueckstreffer_anteil` | 0,01 | – | `regeln/brs.gd`, `regeln/brs_kampf.gd`, Sim. |
| `kritisch_faktor` | 1,5 | 952 D (Chef 11.11., 20:03): kritisch in Prozent = zweiter Grundwert x Fertigkeit / 50, nie der Grundwert des Schadens; welcher Grundwert: 'kritisch' je Waffengruppe und Schule (null = nie kritisch) | `regeln/brs.gd`, `regeln/mars.gd`, Sim. |
| `kritisch_je_punkt` | 1 | – | `regeln/brs_held.gd`, Sim. |
| `kritisch_fertigkeit_teiler` | 50 | – | `regeln/brs_held.gd`, Sim. |
| `ausweichen_je_gewandtheit` | 2 | – | `regeln/brs_kampf.gd`, `skripte/menue.gd`, Sim. |
| `fernkampf_treffer_je_wahrnehmung` | 1 | – | `regeln/kerbe.gd`, `regeln/mars.gd`, +1, Sim. |
| `parieren_anteil_waffenfertigkeit` | 0,5 | – | `regeln/brs_kampf.gd`, Sim. |
| `parade_anteil_gegner` | 0,5 | – | `regeln/mars.gd` |
| `parade_gegner` | goblin, kobold, hobgoblin_captain, bugbear, skeleton, goblin_shaman | (10) 2b (Chef 15.12., 13:48 Frage 65; 17.12., 10:21 „für die Parade brauche ich natürlich die Waffen … eine Alternative zum Ausweichen … im Ergebnis werde ich nicht getroffen“): Gegner mit Nahkampfwaffe parieren den knappen Teil (Anteil) eines Fehlschlags, sonst weichen sie aus; nur Abwehrbild, Trefferchance gleich (wie Regel 23) | `regeln/mars.gd` |
| `streuung` | 0,2 | A: Schaden x gleichverteilt 0,8 bis 1,2 ('kleine Streuung') | `regeln/brs.gd`, `regeln/mars.gd`, Sim. |
| `held_schlaegt_zuerst` | ja | – | – |
| `schaden_runden` | ja | – | `regeln/brs.gd`, Sim. |
| `leicht_ab` | 4 | 870.6 (LISTE-UMZUG-BRS.md 5: leichter Gegner nach Stufenunterschied statt Herausforderungsgrad): ab so vielen Heldenstufen ueber dem staerksten Gegner (kein Boss) ist der Kampf leicht; der Held verliert dann nur die Haelfte, ab 'leicht_null_ab' nichts (alt EASY_GAP 4, 7, 10 nach CR, A) | `regeln/mars.gd` |
| `leicht_halb_ab` | 7 | – | `regeln/mars.gd` |
| `leicht_null_ab` | 10 | – | `regeln/mars.gd` |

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
| `basis` | 50 | – | `regeln/mars.gd` |
| `je_punkt` | 5 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |
| `je_stufe` | 5 | – | `regeln/mars.gd`, `skripte/geschichte.gd`, Sim. |
| `min` | 5 | – | `regeln/mars.gd`, `skripte/geschichte.gd`, Sim. |
| `max` | 95 | – | `regeln/mars.gd`, `skripte/geschichte.gd`, Sim. |
| `gegner_grundwert` | 5 | – | `regeln/mars.gd` |
| `abwehr_mitte` | 11 | Abwehrprobe gegen einen Zustand mit Zaehigkeit (Gift, Betaeubung, Blindheit), Wille oder Gewandtheit gegen den staerksten stehenden Gegner; je Punkt Schwere des alten Rettungswurfs ueber abwehr_mitte ein Grundwertpunkt mehr dagegen | `regeln/mars.gd` |
| `initiative_streuung` | 100 | Reihenfolge nach je_punkt x Gewandtheit + je_stufe x Stufe + Zufall 0 bis initiative_streuung; ausser Atem minus initiative_atemlos | `regeln/mars.gd` |
| `initiative_atemlos` | 25 | – | `regeln/mars.gd` |
| `einschuechtern_basis` | 5 | – | `regeln/mars.gd` |
| `einschuechtern_je_punkt` | 1 | – | `regeln/mars.gd` |
| `ueberreden_basis` | 5 | – | – |
| `ueberreden_je_punkt` | 1 | – | – |
| `tiere_beruhigen_basis` | 5 | – | Sim. |
| `tiere_beruhigen_je_punkt` | 1 | – | Sim. |
| `handeln_basis` | 5 | – | – |
| `handeln_je_punkt` | 1 | – | `skripte/laden.gd` |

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
| `rasend_schaden` | 1,5 | – | `regeln/mars.gd` |
| `blut_schaden` | 1,5 | – | `regeln/mars.gd` |
| `teilen_leben` | 0,5 | – | `regeln/mars.gd` |

## erfahrung

- **Regel** (`DESIGN-BRS.md` „4. Heldenstufe und Erfahrung“): Deckel: Höchstens 40 Prozent der Erfahrung für die nächste Stufe dürfen aus Fertigkeitsaufstiegen stammen.
- **Regel** (`DESIGN-BRS.md`, Tabelle): Heldenstufe – Leben, Größenordnung im Kampf, Zugang zu Gebieten – 1, 2, 3 …; jedes Kapitel setzt eine Grenze (weich, bis zwei darüber) – Erfahrung aus Kampf, Quests, Story und Fertigkeitsaufstiegen. Bis zur nächsten Stufe 100 × jetzige Stufe; Sieg 10 × Gegnerstufe² (Boss × 3; Held höher um d: × (1 − d/9), ab 9 null; Gegner höher um d: × (1 + d/10), höchstens × 2); Topf je Gebiet 10 × Stufe² je Art, leer 10 %; je 5 Fertigkeitspunkte 20 × Heldenstufe, höchstens 40 % einer Stufe; Bewährungsprobe 25 × Heldenstufe; über der Kapitelgrenze ein Viertel (Regelwerte erfahrung, Seite 969)
- **Herkunft der Zahlen:** N 4 Tabelle 'Zahlen fuer die Simulation', Modell D; Fertigkeits- und Proben-Erfahrung A
- **Gelesen von:** `regeln/brs.gd`, `regeln/brs_fertigkeit.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `je_gegner_faktor` | 10 | – | `regeln/brs.gd`, Sim. |
| `boss_faktor` | 3 | – | `regeln/brs.gd`, Sim. |
| `bis_naechste_stufe_je_stufe` | 100 | – | `regeln/brs.gd`, Sim. |
| `hoeher_null_ab` | 9 | – | `regeln/brs.gd`, Sim. |
| `tiefer_teiler` | 10 | – | `regeln/brs.gd`, Sim. |
| `tiefer_hoechstens` | 2 | – | `regeln/brs.gd`, Sim. |
| `fertigkeit_schritt` | 5 | A: je 5 Punkte Fertigkeitsaufstieg 20 x Heldenstufe Erfahrung (bei Stufe 1 also 20 von 100) | `regeln/brs_fertigkeit.gd`, Sim. |
| `fertigkeit_schritt_erfahrung_je_heldenstufe` | 20 | – | `regeln/brs_fertigkeit.gd`, Sim. |
| `fertigkeit_deckel` | 0,4 | – | `regeln/brs.gd`, Sim. |
| `probe_erfahrung_je_heldenstufe` | 25 | A: Bewaehrungsprobe bestanden = 25 x Heldenstufe Erfahrung (Tat) | `regeln/brs_fertigkeit.gd`, Sim. |
| `weich_stufen` | 2 | N 4, E 18: ab der Kapitelgrenze bis zu 2 Stufen darueber, dort nur ein Viertel der Erfahrung (472; die Simulation rechnet noch mit harter Grenze) | `regeln/brs.gd` |
| `weich_faktor` | 0,25 | – | `regeln/brs.gd` |
| `topf_rest_anteil` | 0,1 | E 19, E 21: Topf je Gebiet = 10 x Stufe^2 jeder Art des Gebiets einmal (ohne Bosse, A); leer: nur noch dieser Anteil (A, 'kleiner Anteil', 'kaum'); 472 | `regeln/brs.gd` |

## ueben

- **Regel** (`DESIGN-BRS.md` „Wie Fertigkeiten wachsen“): Grundwert je Fertigkeit (1255 A): Kraft: Einhänder, Zweihänder, Stangenwaffen, Stumpfe Waffen, Faustkampf, Einschüchtern, Bergbau, Schmieden · Gewandtheit: Dolche, Wurfwaffen, Bogen, Ausweichen, Schleichen, Schlösser knacken, Fallen entschärfen, Schneidern · Zähigkeit: Leichte, Mittlere, Schwere Rüstung, Schild · …
- **Herkunft der Zahlen:** N 3 'Wie Fertigkeiten wachsen'; alle Zahlen A
- **Gelesen von:** `regeln/brs_fertigkeit.gd`, `regeln/brs_held.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `uebung_je_benutzung` | 1 | – | `regeln/brs_fertigkeit.gd`, Sim. |
| `bedarf_basis` | 10 | Uebung fuer +1 Punkt = (Wert + 10) / 5: bei 10 sind es 4, bei 24 rund 7, bei 49 rund 12 | `regeln/brs_fertigkeit.gd`, Sim. |
| `bedarf_teiler` | 5 | – | `regeln/brs_fertigkeit.gd`, Sim. |
| `leicht_teiler` | 5 | Uebung x (1 + (Gegnerstufe - Heldenstufe) / 5), begrenzt 0,1 bis 1,5 (966 A, Chef 11.11., 15:58: „0,1 … die Belohnung sollte nicht so groß sein“) ('zu leichte Ziele bringen kaum etwas') | `regeln/brs_fertigkeit.gd`, Sim. |
| `leicht_min` | 0,1 | – | `regeln/brs_fertigkeit.gd`, `skripte/laden.gd`, +1, Sim. |
| `leicht_max` | 1,5 | – | `regeln/brs_fertigkeit.gd`, Sim. |
| `puffer_uebung` | 15 | an der Rangdecke werden bis zu 15 Uebung gemerkt | `regeln/brs_fertigkeit.gd`, Sim. |
| `probe_siege` | 3 | Bewaehrungsprobe: 3 Siege gegen Gegner mindestens der eigenen Stufe, in denen die Fertigkeit benutzt wurde | `regeln/brs_fertigkeit.gd`, Sim. |
| `probe_gegner_genuegt` | 4 | ab dieser Gegnerstufe zaehlt ein Sieg immer, auch wenn der Held schon hoeher ist (Chef 02.01., Daumen 454514532; Kapitel 1: staerkster Gegner hat Stufe 6) | `regeln/brs_fertigkeit.gd`, Sim. |
| `grundwert_schwellen` | 15, 25, 50, 75, 100 | 644a.1 B (Chef 14.11., 22:03, ersetzt 644a F grundwert_punkte 10): ein Grundwert steigt um 1, sobald die beste Fertigkeit an ihm den Wert 15, 25, 50, 75, 100 erreicht (Wert, nicht Gewinn; hoechstens +5; nur die beste je Grundwert); grundwert_von nach DESIGN-BRS.md Abschnitt 3 (1255 A), Schneidern (975a A, 1460) | `regeln/brs_held.gd` |

| Eintrag | Einhänder | Zweihänder | Stangenwaffen | Stumpfe Waffen | Faustkampf | Einschüchtern | Bergbau | Schmieden | Dolche | Wurfwaffen | Bogen | Ausweichen | Schleichen | Schlösser knacken | Fallen entschärfen | Schneidern | Leichte Rüstung | Mittlere Rüstung | Schwere Rüstung | Schild | Evokation | Illusion | Beschwörung | Handeln | Alchemie | Kochen | Runenkunde | Heilkunde | Heilmagie | Schutzmagie | Überreden | Tiere beruhigen | Armbrust | Spähen | Kräutersammeln | Angeln | Jagd |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| grundwert_von | kraft | kraft | kraft | kraft | kraft | kraft | kraft | kraft | gewandtheit | gewandtheit | gewandtheit | gewandtheit | gewandtheit | gewandtheit | gewandtheit | gewandtheit | zaehigkeit | zaehigkeit | zaehigkeit | zaehigkeit | verstand | verstand | verstand | verstand | verstand | verstand | verstand | verstand | wille | wille | wille | wille | wahrnehmung | wahrnehmung | wahrnehmung | wahrnehmung | wahrnehmung |

## lehrmeister

- **Regel** (`DESIGN-BRS.md` „5. Der Pfad und der Lehrmeister“): Sobald zwei Kernfertigkeiten eines Pfads Geselle erreicht haben (zum Beispiel Schild und Heilmagie), spricht dich ein Lehrmeister an: „Willst du Paladin werden?“
- **Herkunft der Zahlen:** 3.1 / 2.6 Lehrmeister-Kern Kapitel 1 (Release-Plan v3; Chef 25.12. Daumen 454514189, 454514190; Chef 27.12.). docs/STORY-LEHRMEISTER-K1.md: Einladung, sobald zwei Kernfertigkeiten des Pfads Geselle sind (erster Wert ueber der Rangdecke 24); Probe am Ende von Geselle (49, Teil 2b). Kernfertigkeiten docs/DESIGN-BRS.md 5; Morwen in Kapitel 1 Evokation und Schutzmagie (docs/STORY-K1-RELEASE.md 3)
- **Gelesen von:** `regeln/lehrmeister.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `einladung_wert` | 25 | – | `regeln/lehrmeister.gd` |
| `einladung_kernfertigkeiten` | 2 | – | `regeln/lehrmeister.gd` |
| `probe_wert` | 49 | – | `regeln/lehrmeister.gd` |
| `einladend` | jorin, morwen, osric, garrick | wer in Kapitel 1 einlaedt: Thessas Pfad ruht bis Kapitel 2 (Chef 25.12., Frage 5); Garrick laedt mit dem Bogen allein ein (Chef 27.12., Daumen 454514261, Weg A) | `regeln/lehrmeister.gd` |
| `ablehnung` | 447.4.wahl.nein | Marken der Antworten, die selbst das Nein einer Wahl sind (Chef 27.12., Daumen 454514265 bis 454514274, Wahl A): steht so ein Knopf in der Wahl, entfaellt der Zusatzknopf Nicht jetzt [1074.zweit]; alle anderen Wahlen behalten ihn (Chef 12.11.) | `regeln/lehrmeister.gd` |

### lehrmeister.bewaehrung

| Eintrag | fertigkeit | anzahl | zaehlt |
|---|---|---|---|
| bw_morwen | Kräutersammeln | 10 |  |
| bw_osric | Heilkunde | 5 | verband |
| bw_thessa | Handeln | 10 | verkauf |

### lehrmeister.anklang

Gelesen in: `regeln/lehrmeister.gd`

| Eintrag | fertigkeit | wert |
|---|---|---|
| jorin | Schild | 13 |
| garrick | Bogen | 16 |
| morwen | Evokation | 14 |

### lehrmeister.personen

Gelesen in: `regeln/lehrmeister.gd`

| Eintrag | pfad | kernfertigkeiten |
|---|---|---|
| jorin | waechter | Schild, Schwere Rüstung |
| morwen | magier | Evokation, Schutzmagie |
| osric | heiler | Heilmagie, Schutzmagie, Heilkunde |
| thessa | schatzjaeger | Schlösser knacken, Fallen entschärfen, Spähen |

#### lehrmeister.personen.garrick

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `pfad` | waldlaeufer | – | `regeln/lehrmeister.gd` |
| `kernfertigkeiten` | Bogen, Tiere beruhigen, Jagd | – | `regeln/lehrmeister.gd` |
| `einladung_zaehlt` | Bogen | – | `regeln/lehrmeister.gd` |
| `einladung_kernfertigkeiten` | 1 | – | `regeln/lehrmeister.gd` |
| `hinweis` | nein | – | `regeln/lehrmeister.gd` |

- **kapitel1:** Chef 27.12., Daumen 454514261 (Weg A): Garrick laedt in Kapitel 1 mit dem Bogen allein ein; Tiere beruhigen und Jagd bewirken dort nichts. Sein Hinweis-Satz nennt das Beruhigen und entfaellt bis Kapitel 2

## waffen

- **Regel** (`DESIGN-BRS.md` „4. Heldenstufe und Erfahrung“): Grundschaden der Waffe – Faustkampf 2, Wurfwaffe 4 (angenommen, Chef 29.12., Daumen 454514347; dazu drei Würfe je Kampf, 14 Gold bei Thessa, ab Stufe 1; das Jägerkind beginnt mit einem Bündel, Daumen 454514348), Dolch 5 (Chef 25.12., vorher 4), Einhänder, Stumpfe Waffe und Bogen 6, Stangenwaffe und Armbrust 8, …
- **Herkunft der Zahlen:** N 4: Grundschaden und Grundwert; Klingen fuer Schleim-Widerstand A
- **Gelesen von:** `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, `regeln/kerbe.gd`, `regeln/mars.gd`, `skripte/beute.gd`, `skripte/menue.gd`, `tools/sim444/sim.py`, `tools/sim444/handlungen.py`

| Eintrag | schaden | grundwert | art | typ | kritisch |
|---|---|---|---|---|---|
| Faustkampf | 2 | kraft | nah | wucht | gewandtheit |
| Dolche | 5 | gewandtheit | nah | stich | wahrnehmung |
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
- **Gelesen von:** `kampf/kerbbild.gd`, `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, `regeln/kerbe.gd`, `regeln/mars.gd`, `skripte/kampfuebung.gd`, `tools/sim444/sim.py`, `tools/sim444/handlungen.py`

- **neu:** 870.3 (870a 3 A, Namen STORY-BRS-KOENNEN.md [870.14.zauber.*]): Zahlen A, gemessen mit 444 Teil 7; 'ab' = Fertigkeitswert der Schule; 'ziele': eins, reihe (vordere oder gewaehlte Reihe), drei (drei Strahlen, je ein Ziel)

| Eintrag | schule | schaden | kosten | art | typ | ab | ziele |
|---|---|---|---|---|---|---|---|
| Funkenpfeil | Evokation | 6 | 4 | zauber | feuer |  |  |
| Glutstrahlen | Evokation | 4 | 6 | zauber | feuer | 25 | drei |
| Flammenfächer | Evokation | 5 | 6 | zauber | feuer | 25 | reihe |
| Glutkugel | Evokation | 8 | 10 | zauber | feuer | 40 | reihe |
| Gleißstrahl | Heilmagie | 5 | 4 | zauber | licht | 10 | eins |

### zauber.Wundsegen

Gelesen in: `regeln/kerbe.gd`, `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schule` | Heilmagie | – | `regeln/brs_held.gd`, `regeln/kerbe.gd`, +2, Sim. |
| `heilung` | 6 | Heilung = (6 + Wille) x (1 + Heilmagie / 100), wenn Leben unter der Haelfte | `regeln/mars.gd`, Sim. |
| `kosten` | 5 | – | `regeln/kerbe.gd`, `regeln/mars.gd`, Sim. |
| `heilen_unter` | 0,5 | – | `regeln/kerbe.gd`, Sim. |
| `je_kampf` | 2 | – | `regeln/mars.gd`, Sim. |

### zauber.Bannschild

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schule` | Schutzmagie | – | `regeln/brs_held.gd`, `regeln/kerbe.gd`, +2, Sim. |
| `ruestung` | 2 | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, +3, Sim. |
| `kosten` | 4 | – | `regeln/kerbe.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 10 | K1-075 (Chef 31.12.): wer Schutzmagie frei wählt, kann ihn sofort | `regeln/brs_held.gd`, `regeln/mars.gd` |

- **bannschild:** A: einmal je Kampf in Runde 1, Ruestung +2, Abzug mit Schutzmagie als Fertigkeit

### zauber.Arkanpfeil

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schule` | Evokation | – | `regeln/brs_held.gd`, `regeln/kerbe.gd`, +2, Sim. |
| `schaden` | 5 | – | `kampf/kerbbild.gd`, `regeln/brs_held.gd`, +4, Sim. |
| `kosten` | 3 | – | `regeln/kerbe.gd`, `regeln/mars.gd`, Sim. |
| `art` | zauber | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, +3, Sim. |
| `typ` | – | – | `regeln/kerbe.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 10 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |
| `ziele` | eins | – | `kampf/kerbbild.gd`, `regeln/kerbe.gd` |

- **arkan:** ohne Schadensart: keine Schwaeche, keine Staerke

### zauber.Arkanhaut

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schule` | Schutzmagie | – | `regeln/brs_held.gd`, `regeln/kerbe.gd`, +2, Sim. |
| `ruestung` | 2 | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, +3, Sim. |
| `kosten` | 5 | – | `regeln/kerbe.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |

- **arkanhaut:** A: bis Kampfende Ruestung +2 (mit Schutzmagie wie Bannschild), zusammen mit Bannschild

### zauber.Beistand

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schule` | Heilmagie | – | `regeln/brs_held.gd`, `regeln/kerbe.gd`, +2, Sim. |
| `treffer` | 25 | – | `regeln/brs_kampf.gd`, `regeln/kerbe.gd`, +1, Sim. |
| `runden` | 4 | – | `regeln/mars.gd`, Sim. |
| `kosten` | 4 | – | `regeln/kerbe.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |

- **beistand:** A: eigene Trefferchance +25 Prozentpunkte fuer 4 Runden

## handlungen

- **Regel** (`DESIGN-BRS.md` „7. Kampf“): (3) Kampfhandlungen hängen an Fertigkeiten: für alle Kraft schöpfen (einmal je Kampf, Leben zurück)
- **Herkunft der Zahlen:** 870.3 (870a 3 A, DESIGN-BRS.md 7): Kampfhandlungen haengen an Fertigkeiten, frei ab Rang Geselle ('ab' 25 = erste Rangdecke + 1, held rangdecken_kapitel); Kraft schoepfen fuer alle; Namen STORY-BRS-KOENNEN.md [870.14.hand.*]; alle Zahlen A, gemessen mit 444 Teil 7, dann Chef
- **Gelesen von:** `regeln/brs_held.gd`, `regeln/mars.gd`, `tools/sim444/handlungen.py`

### handlungen.Wuchtschlag

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Zweihänder | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |
| `schaden_faktor` | 1,5 | – | `regeln/mars.gd`, Sim. |
| `treffer` | -15 | – | `regeln/mars.gd`, Sim. |

### handlungen.Schädelstoß

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Stumpfe Waffen | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |
| `treffer` | -10 | – | `regeln/mars.gd`, Sim. |
| `betaeubt_chance` | 0,3 | – | `regeln/mars.gd`, Sim. |
| `betaeubt_zuege` | 1 | – | `regeln/mars.gd`, Sim. |

### handlungen.Durchschlag

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Armbrust | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |
| `ruestung_anteil` | 0,5 | – | `regeln/mars.gd`, Sim. |

### handlungen.Zwei auf einmal

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Wurfwaffen | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |
| `wuerfe` | 2 | – | `regeln/mars.gd`, Sim. |
| `schaden_faktor` | 0,6 | – | `regeln/mars.gd`, Sim. |

### handlungen.Kraft schöpfen

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | – | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `alle` | ja | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 0 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |
| `je_kampf` | 1 | – | `regeln/mars.gd`, Sim. |
| `heilung_anteil` | 0,25 | – | `regeln/mars.gd`, Sim. |
| `unter` | 0,5 | – | `regeln/mars.gd`, Sim. |

- **kraft:** einmal je Kampf, ganzer Zug: Leben + 25 % des Hoechstwerts, wenn unter der Haelfte

### handlungen.Finte

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Einhänder | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |
| `naechster_treffer` | 30 | – | `regeln/mars.gd`, Sim. |
| `naechster_schaden_faktor` | 1,5 | – | `regeln/mars.gd`, Sim. |

- **finte:** ganzer Zug ohne Schaden, der naechste Schlag +30 Prozentpunkte und Schaden x 1,5 (K1-017, Chef 31.12.2026)

### handlungen.Stich aus dem Hinterhalt

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Dolche | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |
| `schaden_faktor` | 1,5 | – | `regeln/mars.gd`, Sim. |
| `nur_erster` | ja | – | – |

- **hinterhalt:** der erste eigene Schlag im Kampf (oder gegen einen Ueberraschten) x 1,5

### handlungen.Auf Abstand

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Stangenwaffen | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |
| `treffer` | -10 | – | `regeln/mars.gd`, Sim. |
| `gegenstoss_faktor` | 0,5 | – | `regeln/mars.gd`, Sim. |

- **abstand:** Schlag mit -10 Prozentpunkten, dazu Haltung bis zum naechsten Zug: wer den Helden im Nahkampf angreift, laeuft zuerst in die Spitze (Schlag x 0,5)

### handlungen.Griff

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Faustkampf | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |

- **griff:** Ziel kann bis zum naechsten Zug des Helden nicht den Platz wechseln oder fliehen; Schlag x 0,5

### handlungen.Schildwall

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Schild | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |

- **schildwall:** Vorform von Decken (Waechter): eine Runde lang faengt der Schild einen Schlag gegen den Gefaehrten daneben ab (Abwehr mit Schild)

### handlungen.Ruhige Hand

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Bogen | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 25 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |
| `naechster_treffer` | 30 | – | `regeln/mars.gd`, Sim. |
| `naechster_schaden_faktor` | 1,5 | – | `regeln/mars.gd`, Sim. |

- **ruhig:** Vorform von Zielschuss (Scharfschuetze): ganzer Zug, der naechste Schuss +30 Prozentpunkte und Schaden x 1,5 (K1-017, Chef 31.12.2026)

### handlungen.Wehrhaltung

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | – | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `ab` | 0 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |
| `abwehr` | 15 | Haltung bis zum naechsten Zug: Abwehr +15, eigener Treffer -15 (alte 'Kampfstil Verteidigung'; Homer: nur wenn behalten); 444 Teil 7: ohne Wirkung, darum nicht frei (kein 'alle'), Chef entscheidet | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `treffer` | -15 | – | `regeln/mars.gd`, Sim. |

## ruestungen

- **Herkunft der Zahlen:** A: Ruestungswerte nicht im Nachschlagewerk; Beispiel Modell D rechnet mit 2 und 3
- **Gelesen von:** `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, `skripte/kampfuebung.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schild_wert` | 2 | A: Abzug = Ruestung x (1 + Ruestungsfertigkeit/100) + Schildwert x (1 + Schild/100) | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |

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

Gelesen in: `regeln/brs_kampf.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeiten` | Evokation, Schutzmagie | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `waffe` | Stumpfe Waffen | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `ruestung` | keine | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `schild` | nein | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `zauber` | Bannschild, Funkenpfeil | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |

- **1066:** 1050a A (Chef 12.11., 20:02): Verstand 3, Wille 3 statt Wille 5, Verstand 1

#### herkuenfte.Zauberlehrling.plus

Gelesen in: `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `verstand` | 3 | – | `regeln/brs_held.gd`, Sim. |
| `wille` | 3 | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |

#### herkuenfte.Zauberlehrling.plus_variante

Gelesen in: `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `zaehigkeit` | 2 | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `gewandtheit` | 1 | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |

### herkuenfte.Schmiedelehrling

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeiten` | Schmieden, Bergbau, Stumpfe Waffen | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `waffe` | Stumpfe Waffen | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `ruestung` | Leichte Rüstung | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `schild` | nein | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `zauber` | – | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |

- **959:** 461c (3), DESIGN-BRS 2: Stumpfe Waffen gehoert zur Herkunft

| Eintrag | kraft | zaehigkeit | verstand | gewandtheit |
|---|---|---|---|---|
| plus | 3 | 1 | 2 |  |
| plus_variante |  | 2 |  | 1 |

### herkuenfte.Wanderer

Gelesen in: `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeiten` | Einhänder, Ausweichen | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `waffe` | Einhänder | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `ruestung` | Leichte Rüstung | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `schild` | nein | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `zauber` | – | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |

- **wanderer:** A: der Wanderer waehlt selbst; gerechnet ist ein Kampfbau (Schwert, Ausweichen)

#### herkuenfte.Wanderer.plus

Gelesen in: `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `kraft` | 4 | – | `regeln/brs_held.gd`, Sim. |
| `zaehigkeit` | 2 | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |

#### herkuenfte.Wanderer.plus_variante

Gelesen in: `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `gewandtheit` | 2 | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, Sim. |
| `wahrnehmung` | 1 | – | `regeln/brs_held.gd`, Sim. |

## arena

- **Herkunft der Zahlen:** 1589.2 (DESIGN-GEGNER.md 1, 1a, 3; regeln/arena.gd): Punkte in Metern aus den Stellplaetzen (kampfort.gd _stand); Umriss als Kreis und Reichweite des Nahangriffs aus figur.gd (348.7: HERO_R 0,3, HERO_REACH 0,75; body_r: Vierbeiner 0,45 m wie der Wolf, 1,1 m lang); Umriss und Reichweite je Art fehlen (Frage 1589.2), bis dahin Mensch und Vierbeiner, Gegner ohne eigene Reichweite
- **Gelesen von:** `regeln/arena.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `umriss_mensch` | 0,3 | – | `regeln/arena.gd`, `regeln/ebene.gd`, +1 |
| `umriss_vierbeiner` | 0,45 | – | `regeln/arena.gd`, `regeln/kerbe.gd` |
| `reichweite_mensch` | 0,75 | – | `regeln/kerbe.gd` |
| `schussweite` | – | Grenze fern/weit in Metern; ohne Quelle null (Frage 1589.2): dann ist in der Arena keiner weit | – |
| `traegheit_m` | 1 | Abschnitt 3 'deutlich besser', Zahlen aus Jerrys Ergaenzung (4) im Regelblatt: 1 m naeher oder ein Viertel weniger Leben; nur Schwelle fuer den Wechsel, 'gleicher Abstand' (Instinkt) heisst gleich (Spanne ohne Quelle, Frage 1589.2) | `regeln/arena.gd` |
| `traegheit_leben` | 0,25 | – | `regeln/arena.gd` |
| `fern_nah_ungunst` | -25 | 1a: Fernwaffe, waehrend ein Gegner nah steht; Vorschlag die uebliche Ungunst, Endwert 1589.6 (444) | `regeln/arena.gd` |
| `rudel_besiegt` | 0,5 | – | `regeln/arena.gd` |
| `allein_leben` | 0,25 | – | `regeln/arena.gd` |
| `schritt_m` | 0,7 | 2170 Stufe 1: godot/tests/abstand_2170.gd mit Kaufmodellen, Ausgabe tools/sim444/abstand_2170_mess.txt (01.12.), GANG held:FIGHTER:longsword „schritt“ (Weg je Gehschleife / 2). Als Regel offen: Frage 2170 (Schrittlänge). Regel: 0,7 m (Regelseite 2188, Chef 02.12., 13:14, Abschnitt 4) | `kampf/figur.gd`, `kampf/vorschau.gd`, +4 |
| `kerbe_weg_schritte` | 3 | 2170 Stufe 2: Schritte je Kerbe für den Weg (Kerbensystem an), jede Kerbe außer einer (Rechnung Stufe 1); Name nach LISTE-GLOSSAR.md (Kerbe, nicht Glut) | `kampf/vorschau.gd`, `regeln/arena.gd`, +1 |
| `reichweite_wert` | treffer | 2170 Stufe 2: welcher Wert aus reichweite_je_angriff als Reichweite gilt, treffer (Spitze im Trefferbild) oder stand (Stand im Spiel beim Aufschlag); fehlt er, gilt der andere. OFFEN, Frage 2170 (f); Film in beiden Fassungen | – |
| `reichweite_art_offen` | Grabhund, Riesen-Hundertfüßer, Riesenegel, Riesenfledermaus, Riesenspinne, Wiedergänger:hemd, Wiedergänger:kette, Wiedergänger:lumpen, Wildschwein | – | – |
| `rand_m` | 14, 10 | Rechteck Breite × Tiefe in m um die Mitte; Chef 06.12. („Ja zu 1 bis 3“, DESIGN-GEGNER 11a „Arena, Start und Schussweiten“): Standard 14 × 10 m für alle Kampforte, enge Orte (Höhle, Gasthaus) später eigener kleinerer Rand; alt Regelseite 2188, Chef 02.12., 13:14: vorläufig 10 × 8 | – |
| `flieger` | Riesenfledermaus | (7) Teil A, Chef 14.12., 22:13 (Frage 42 D: Schützt Deckung gegen Flieger wie Fledermäuse? „nein, schützt nicht“): gegen diese Arten gibt ein Hindernis keine Deckung (ebene.gd fliegt). Welche Arten sonst fliegen, ist offen (docs/regeln/offen.md A 11). | – |
| `schuss_ueber_m` | 0,2 | Regelseite 2188, Chef 02.12., 13:14, Abschnitt 6: ein Schuss geht über eine Figur, die mindestens so viel kleiner ist als der Schütze (m) | `regeln/ebene.gd` |
| `sicht_grad` | 120 | Regelseite 2188, Chef 02.12., 13:14, Abschnitt 2: Sichtfeld in Grad um die Blickrichtung, für alle gleich (Startwert); kopf_drehen_grad kommt dazu und kostet eine Handlung (Regel später) | – |
| `kopf_drehen_grad` | 90 | – | – |
| `frau_faktor` | 0,93 | – | – |
| `absetzen_schritte` | 2 | Chef 05.12., 13:59: 2 Schritte (damit am Handy eine Lücke zu sehen ist). So viele Schritte geht, wer sich nach dem Angriff absetzt, rückwärts oder schräg rückwärts (Arena.SCHRAEG_GRAD), Blick zum Gegner; nie Untote, nie Krogg (Arena.setzt_ab) | `regeln/ebene.gd` |
| `klemme_zurueck_schritte` | 1 | Osnabrück (Chef 17.12., 18:30 „193. A und B“, B: „Wenn er festsitzt, darf er einen Schritt zurück und neu ansetzen“): so viele Schritte tritt ein Gegner beim Heranrücken zurück, wenn kein Schritt zum Ziel und kein Umweg frei ist (ebene.gd _klemme_zurueck), je Heranrücken | `regeln/ebene.gd` |
| `formweg_lagen` | 1300 | K1-132 (Chef 01.01., 16:27: ein Gegner bleibt nicht stehen, obwohl ein Weg frei ist): Rechenzeit, keine Spielzahl. So viele Lagen prüft die Suche nach einem Weg für die ganze Form höchstens, wenn ein Gegner feststeckt (ebene.gd _formweg_suchen) | `regeln/ebene.gd` |
| `loesen_schritte` | 1 | Vorschlag 2188.2, Leitung entscheidet (Regelseite 4): so viele Schritte geht, wer sich aus dem Nahkampf löst (ohne Flucht), Blick zum Gegner | – |
| `ausholen_ohne_messung` | 0,3, 0,38 | – | `regeln/arena.gd` |
| `meldung_fremd_m` | 0,3 | Vorstoß B: steht eine Figur im Bild weiter als so (m) neben dem Punkt ihrer Meldung, wurde sie danach von Hand neu gestellt (Tests, snap_to); dann gilt für Schlag und Drehung ihr Stand im Bild (figur.gd EBENE_FREMD_M). Rechengrenze, keine Spielzahl. | `kampf/figur.gd` |

- **umriss_gemessen:** 1589.4 (Sokrates 24.11., 20:47 zu F2 und 21:08): Wege rechnen mit figur.gd umriss_r = halbe Diagonale des Kastens der Netze in Ruhe am Boden (footprint; der Kasten liegt ganz im Kreis), am Modell gemessen 24.11. mit Kaufmodellen (Messweg: Probekampf je Art, footprint nach 20 Bildern; Kasten Breite x Laenge in m: Wolf 0,92x1,98, Grimmzahn 1,62x3,46, Riesenratte 0,60x1,70, Keiler 0,67x1,54, Hundertfuesser 0,91x1,35, Spinne 2,20x1,25, Fledermaus 1,68x0,60, Egel 0,66x0,90, Saeureschnecke 0,80x2,68, Goblin 0,98x1,69, Spaeher 1,13x0,95, Schamane 1,02x0,95, Kobold 0,97x1,74, Skelett 1,12x0,60, Wiedergaenger 0,95x0,95, Grabhund 0,87x2,11, Krogg 3,65x1,41, Grak 2,44x1,50). Halbmesser: Wolf 1,09, Grimmzahn 1,91, Riesenratte 0,90, Keiler 0,84, Hundertfuesser 0,81, Spinne 1,27, Fledermaus 0,89, Egel 0,56, Saeureschnecke 1,40, Goblin 0,98, Spaeher 0,74, Schamane 0,70, Kobold 1,00, Skelett 0,64, Wiedergaenger 0,67, Grabhund 1,14, Krogg 1,96, Grak 1,43; Held und Soeldner 0,3 (HERO_R). Die Zahlen oben (Mensch, Vierbeiner) nutzen bis Stufe 4 nur die Regeln der Stufe 1 (Abstand, Versperren)
- **flucht:** Abschnitt 6: Rudel ohne Anfuehrer ab diesem Anteil Besiegter; Goblin oder Kobold allein unter diesem Anteil Leben
- **kapsel_ruhe:** 2188.4 Sichtung (Chef 07.12., 17:23, Punkt 7 b): Tiere mit Ruhegesten: Form über Kampfhaltung und alle Ruhehaltungen ohne Umsehen (tests/mass_2188.gd FORMRUHE), größter Umriss, vorn bleibt die Kampfhaltung (Reichweiten unverändert)

### arena.ausholen_je_art

Gelesen in: `regeln/arena.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Goblin:helm` | 0,225, 0,258 | – | – |
| `Goblin:kappe` | 0,292, 0,325 | – | – |
| `Goblin:leder` | 0, 0 | – | – |
| `Kobold:fell` | 0, 0 | – | – |
| `Kobold:kappe` | 0,167, 0,208 | – | – |
| `Kobold:schild` | 0,183, 0,217 | – | – |
| `Krogg` | 0,275, 0,283 | – | – |

### arena.arme_je_art

Gelesen in: `regeln/arena.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Goblin:helm` | (0,08, -0,06, 0,88, 0,12, 0,14, 0,88, 0,1), (0,12, 0,12, 0,89, 0,2, 0,34, 0,66, 0,09), (0,2, 0,33, 0,68, 0,54, 0,29, 0,35, 0,16), (0,04, -0,11, 0,88, -0,14, -0,15, 0,95, 0,11), (-0,14, -0,14, 0,95, -0,36, -0,18, 0,73, 0,1), (-0,36, -0,16, 0,74, -0,42, -0,47, 0,35, 0,22) | – | – |
| `Goblin:kappe` | (0,17, -0,03, 0,66, 0,18, 0,13, 0,71, 0,11), (0,18, 0,13, 0,7, 0,13, 0,22, 0,44, 0,09), (0,13, 0,21, 0,46, 0,12, 0,3, 0,01, 0,19), (0,16, -0,08, 0,66, 0,08, -0,19, 0,78, 0,1), (0,08, -0,19, 0,76, -0,06, -0,28, 0,55, 0,1), (-0,06, -0,28, 0,56, 0,09, -0,26, 0,18, 0,21) | – | – |
| `Goblin:leder` | (0,11, -0,06, 0,9, 0,12, 0,15, 0,92, 0,1), (0,13, 0,14, 0,92, 0,39, 0,13, 0,75, 0,09), (0,39, 0,13, 0,77, 0,4, -0,33, 0,72, 0,17), (0,08, -0,11, 0,9, -0,12, -0,17, 0,92, 0,09), (-0,11, -0,17, 0,92, -0,24, -0,17, 0,64, 0,1), (-0,25, -0,17, 0,65, -0,08, -0,32, 0,24, 0,19) | – | – |
| `Grak` | (0,06, 0,01, 1,95, -0,02, 0,26, 1,91, 0,11), (-0,01, 0,25, 1,91, 0,07, 0,33, 1,57, 0,08), (0,07, 0,32, 1,59, 0,22, 0,13, 1,37, 0,08), (0,04, -0,08, 1,95, -0,18, -0,23, 1,92, 0,1), (-0,17, -0,23, 1,92, 0, -0,44, 1,7, 0,08), (0, -0,44, 1,71, 0,25, -0,23, 1,77, 0,08) | – | – |
| `Kobold:fell` | (0,13, -0,03, 0,58, 0,14, 0,09, 0,65, 0,13), (0,14, 0,09, 0,62, 0,11, 0,15, 0,44, 0,1), (0,11, 0,14, 0,47, 0,1, 0,21, 0,16, 0,17), (0,12, -0,06, 0,59, 0,06, -0,15, 0,69, 0,12), (0,07, -0,15, 0,66, -0,01, -0,21, 0,51, 0,11), (-0,02, -0,21, 0,54, 0,07, -0,19, 0,28, 0,16) | – | – |
| `Kobold:kappe` | (0,04, -0,04, 0,65, 0,07, 0,1, 0,64, 0,09), (0,07, 0,08, 0,65, 0,11, 0,21, 0,53, 0,08), (0,11, 0,2, 0,54, 0,35, 0,17, 0,32, 0,14), (0,02, -0,07, 0,65, -0,1, -0,09, 0,69, 0,1), (-0,1, -0,09, 0,69, -0,22, -0,13, 0,57, 0,09), (-0,22, -0,12, 0,58, -0,25, -0,32, 0,4, 0,15) | – | – |
| `Kobold:schild` | (0,04, -0,02, 0,72, 0,05, 0,14, 0,71, 0,09), (0,06, 0,14, 0,71, 0,24, 0,13, 0,6, 0,08), (0,24, 0,13, 0,6, 0,24, -0,2, 0,58, 0,14), (0,02, -0,06, 0,72, -0,14, -0,11, 0,71, 0,09), (-0,14, -0,11, 0,71, -0,24, -0,11, 0,52, 0,08), (-0,24, -0,11, 0,53, -0,11, -0,22, 0,24, 0,16) | – | – |

### arena.weg_je_zug_schritte

Gelesen in: `regeln/arena.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schnell` | 6 | – | – |
| `normal` | 3 | – | – |
| `langsam` | 0 | – | – |

### arena.ziel_ende_je_art

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Wolf` | (head_top, –, 0,01), (head_jawend, –, 0,012), (ear_01_01, 0,068, 0,061) | – | – |
| `Goblin` | (head, –, 0,217) | – | `regeln/arena.gd` |
| `Goblin-Schamane` | (head, –, 0,212) | – | – |
| `Goblin-Späher` | (head, –, 0,206) | – | – |
| `Kobold` | (head, –, 0,17) | – | `regeln/arena.gd` |

### arena.ziel_dicke_je_art

Gelesen in: `regeln/arena.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Wolf` | (head_jawend, 0,038) | – | – |
| `Skelett` | (spine2, 0,091), (spine1, 0,032), (spine, 0,051), (pelvis, 0,057), (thigh, 0,057), (neck, 0,127), (hals, 0,069) | – | – |

### arena.kapsel_je_art

Gelesen in: `regeln/arena.gd`

| Eintrag | r | laenge | achse | vorn |
|---|---|---|---|---|
| held:FIGHTER:longsword | 0,45 | 0,16 | laengs | 0,68 |
| soeldner:CLERIC:quarterstaff | 0,31 | 0,12 | quer | 0,4 |
| Riesenratte | 0,37 | 0,69 | laengs | 1,03 |
| held:WIZARD:quarterstaff | 0,35 | 0,01 | quer | 0,49 |
| soeldner:ROGUE:shortbow | 0,31 | 0,14 | laengs | 0,54 |
| held:ROGUE:shortbow | 0,31 | 0,14 | laengs | 0,54 |
| soeldner:WIZARD:quarterstaff | 0,35 | 0,01 | quer | 0,49 |
| held:CLERIC:quarterstaff | 0,31 | 0,12 | quer | 0,4 |
| soeldner:FIGHTER:longsword | 0,45 | 0,16 | laengs | 0,68 |
| held:ROGUE:dagger | 0,31 | 0,1 | quer | 0,37 |
| Wolf | 0,38 | 1,49 | laengs | 1,4 |
| Grimmzahn | 0,67 | 2,61 | laengs | 2,45 |
| Riesenspinne | 0,81 | 0,09 | quer | 0,9 |
| Tiefwaldspinne | 1,0935 | 0,1215 | quer | 1,215 |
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
| Krogg | 0,58 | 1,04 | quer | 0,56 |
| Grak | 0,58 | 0,06 | quer | 0,53 |
| held:FIGHTER:rapier | 0,45 | 0,16 | laengs | 0,68 |
| held:FIGHTER:spear | 0,45 | 0,16 | laengs | 0,68 |
| held:FIGHTER:greatsword | 0,36 | 0,18 | laengs | 0,38 |
| held:FIGHTER:greataxe | 0,36 | 0,18 | laengs | 0,38 |
| held:FIGHTER:maul | 0,36 | 0,18 | laengs | 0,38 |
| held:FIGHTER:halberd | 0,36 | 0,18 | laengs | 0,38 |

### arena.reichweite_art

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Riesenratte` | 0,06 | – | – |
| `Kobold` | 0,89 | – | `regeln/arena.gd` |
| `Riesenegel` | -0,04 | – | – |
| `Wolf` | 0,39 | – | – |
| `Wildschwein` | -0,05 | – | – |
| `Riesen-Hundertfüßer` | -1,07 | – | – |
| `Goblin` | 1,03 | – | `regeln/arena.gd` |
| `Goblin-Späher` | – | – | – |
| `Skelett` | 1,38 | – | – |
| `Wiedergänger` | 0,61 | – | – |
| `Riesenfledermaus` | -0,11 | – | – |
| `Goblin-Schamane` | 0,3 | – | – |
| `Riesenspinne` | 0,15 | – | – |
| `Tiefwaldspinne` | 0,2025 | – | – |
| `Grabhund` | -0,04 | – | – |
| `Säureschnecke` | 0,39 | – | – |
| `Krogg` | 2,11 | – | – |
| `Grimmzahn` | 0,65 | – | – |
| `Grak` | 1,55 | – | – |

### arena.reichweite_art_quelle

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Riesenratte` | Biss Trefferbild | – | – |
| `Kobold` | Hieb Trefferbild | – | `regeln/arena.gd` |
| `Riesenegel` | Biss Stand beim Aufschlag (keine Kopfknochen) | – | – |
| `Wolf` | Biss Trefferbild | – | – |
| `Wildschwein` | Hauer Trefferbild | – | – |
| `Riesen-Hundertfüßer` | Biss Trefferbild | – | – |
| `Goblin` | Hieb Trefferbild | – | `regeln/arena.gd` |
| `Goblin-Späher` | kein Nahangriff | – | – |
| `Skelett` | Median der Kits schild, schwert, speer (Hieb Trefferbild) | – | – |
| `Wiedergänger` | Median der Kits hemd, kette, lumpen (Hieb Trefferbild) | – | – |
| `Riesenfledermaus` | Biss Trefferbild | – | – |
| `Goblin-Schamane` | Hieb Trefferbild | – | – |
| `Riesenspinne` | Biss Stand beim Aufschlag (keine Kopfknochen) | – | – |
| `Tiefwaldspinne` | Biss Stand beim Aufschlag (1,35x Riesenspinne, keine Kopfknochen) | – | – |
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
| Tiefwaldspinne | 1,97 | 2,2 |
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
| held:FIGHTER:rapier | 2,13 | 4,27 |
| held:FIGHTER:spear | 2,13 | 4,27 |
| held:FIGHTER:greatsword | 2,13 | 4,27 |
| held:FIGHTER:greataxe | 2,13 | 4,27 |
| held:FIGHTER:maul | 2,13 | 4,27 |
| held:FIGHTER:halberd | 2,13 | 4,27 |

### arena.startabstand

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Riesenratte` | 2,58 | – | – |
| `Wolf` | 2,25 | – | – |
| `Grimmzahn` | 1,42 | – | – |
| `Riesenspinne` | 2,4 | – | – |
| `Tiefwaldspinne` | 2,7 | – | – |
| `Goblin-Späher` | 5,14 | – | – |
| `Goblin` | 5,19 | – | `regeln/arena.gd` |
| `Kobold` | 5,31 | – | `regeln/arena.gd` |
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
| `great_spider_netz` | 6 | – | – |
| `goblin_shaman` | 18 | – | – |
| `Funkenpfeil` | 18 | – | – |
| `Arkanpfeil` | 18 | – | – |
| `longbow` | 18 | – | – |
| `light_crossbow` | 18 | – | – |
| `crossbow_nightwatch` | 18 | – | – |
| `wurf` | 10 | – | – |
| `ochre_jelly_saeure` | 4 | – | – |

### arena.angriffsarten

Gelesen in: `regeln/arena.gd`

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

Gelesen in: `regeln/arena.gd`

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

Gelesen in: `regeln/arena.gd`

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
| `Tiefwaldspinne` | Biss | – | – |
| `Goblin` | Schwerthieb | – | `regeln/arena.gd` |
| `Goblin-Späher` | – | – | – |
| `Kobold` | Speer | – | `regeln/arena.gd` |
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
| `held:FIGHTER:rapier` | Schwerthieb, Stich | – | – |
| `held:FIGHTER:spear` | Stich, Speer | – | – |
| `held:FIGHTER:greatsword` | große Waffe | – | – |
| `held:FIGHTER:greataxe` | große Waffe | – | – |
| `held:FIGHTER:maul` | große Waffe | – | – |
| `held:FIGHTER:halberd` | große Waffe | – | – |

### arena.hoehe_je_art

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Riesenratte` | 0,55 | – | – |
| `Wolf` | 1,55 | – | – |
| `Grimmzahn` | 2,45 | – | – |
| `Riesenspinne` | 0,45 | – | – |
| `Tiefwaldspinne` | 0,6075 | – | – |
| `Goblin` | 1,45 | – | `regeln/arena.gd` |
| `Goblin-Späher` | 1,4 | – | – |
| `Kobold` | 1 | – | `regeln/arena.gd` |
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

Gelesen in: `regeln/arena.gd`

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

#### arena.reichweite_je_figur.Tiefwaldspinne

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Biss` | 0 | – | – |

#### arena.reichweite_je_figur.Goblin

Gelesen in: `regeln/arena.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Schwerthieb` | 0,4 | – | – |

#### arena.reichweite_je_figur.Kobold

Gelesen in: `regeln/arena.gd`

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

#### arena.reichweite_je_figur.held:FIGHTER:rapier

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Schwerthieb` | 0,6 | – | – |
| `Stich` | 0,8 | – | – |

#### arena.reichweite_je_figur.held:FIGHTER:spear

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Stich` | 1,34 | – | – |
| `Speer` | 1,5 | – | – |

#### arena.reichweite_je_figur.held:FIGHTER:greatsword

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `große Waffe` | 1,43 | – | – |

#### arena.reichweite_je_figur.held:FIGHTER:greataxe

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `große Waffe` | 1,25 | – | – |

#### arena.reichweite_je_figur.held:FIGHTER:maul

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `große Waffe` | 1,1 | – | – |

#### arena.reichweite_je_figur.held:FIGHTER:halberd

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `große Waffe` | 1,77 | – | – |

### arena.kit_je_nr

Gelesen in: `regeln/arena.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Goblin` | leder, kappe, helm | – | `regeln/arena.gd` |
| `Kobold` | kappe, schild, fell | – | `regeln/arena.gd` |

### arena.kit_wie

Gelesen in: `regeln/arena.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Kobold:fell` | Kobold | – | – |

### arena.start_je_platz

Gelesen in: `regeln/arena.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `PARTY:vorn:0` | -3,2, -0,9 | – | `regeln/arena.gd` |
| `PARTY:vorn:1` | -3,2, 0,9 | – | `regeln/arena.gd` |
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
| `ueberfall_vor_m` | 2,3 | – | `regeln/arena.gd` |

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
| `Tiefwaldspinne` | great_spider_netz | – | – |
| `Goblin-Späher` | goblin_archer | – | – |
| `Goblin-Schamane` | goblin_shaman | – | – |
| `Säureschnecke` | ochre_jelly_saeure | – | – |

### arena.ausholen_gebaut

Gelesen in: `regeln/arena.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Grak` | 0,3, 0,38 | – | – |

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

### arena.schild_naehe_je_art

Gelesen in: `regeln/arena.gd`

#### arena.schild_naehe_je_art.Goblin:helm

| Eintrag | Stich |
|---|---|
| held:FIGHTER:longsword | SS_BlockHeavy1 0,35; SS_BlockHeavy2 0,56; SS_BlockLight 0,55; SS_BlockMedium1 0,29; SS_BlockMedium2 0,31; SS_ParryHigh1 0,61; SS_ParryHigh2 0,6; SS_ParryLeft 0,08; SS_ParryRight 0,4 |

#### arena.schild_naehe_je_art.Goblin:kappe

| Eintrag | Hieb3 | Hieb2 | Hieb |
|---|---|---|---|
| held:FIGHTER:longsword | SS_BlockHeavy1 0,18; SS_BlockHeavy2 0; SS_BlockLight 0,02; SS_BlockMedium1 0; SS_BlockMedium2 0; SS_ParryHigh1 0,12; SS_ParryHigh2 0,01; SS_ParryLeft 0; SS_ParryRight 0,04 | SS_BlockHeavy2 0,47; SS_BlockMedium1 0,25; SS_ParryHigh1 0,49 | SS_BlockLight 0,45; SS_ParryHigh2 0,57; SS_ParryLeft 0,01 |

#### arena.schild_naehe_je_art.Goblin:leder

| Eintrag | Hieb | Stich |
|---|---|---|
| held:FIGHTER:longsword | SS_BlockHeavy1 0,39; SS_BlockHeavy2 0,56; SS_BlockLight 0,61; SS_BlockMedium1 0,26; SS_BlockMedium2 0,25; SS_ParryHigh1 0,63; SS_ParryHigh2 0,68; SS_ParryLeft 0,1; SS_ParryRight 0,4 | SS_BlockHeavy1 0,16; SS_BlockHeavy2 0,14; SS_BlockLight 0,12; SS_BlockMedium1 0,06; SS_BlockMedium2 0,02; SS_ParryHigh1 0,01; SS_ParryHigh2 0; SS_ParryLeft 0; SS_ParryRight 0,08 |

#### arena.schild_naehe_je_art.Grak

| Eintrag | Hieb |
|---|---|
| held:FIGHTER:longsword | SS_BlockHeavy1 0,15; SS_BlockHeavy2 0,04; SS_BlockLight 0,02; SS_BlockMedium1 0,05; SS_BlockMedium2 0,05; SS_ParryHigh1 0; SS_ParryHigh2 0,08; SS_ParryLeft 0,01; SS_ParryRight 0,37 |

#### arena.schild_naehe_je_art.Kobold:kappe

| Eintrag | Hieb | Hieb3 |
|---|---|---|
| held:FIGHTER:longsword | SS_BlockHeavy1 0,45; SS_BlockHeavy2 0,42; SS_BlockLight 0,48; SS_BlockMedium1 0,21; SS_BlockMedium2 0,21; SS_ParryHigh1 0,39; SS_ParryHigh2 0,49; SS_ParryLeft 0,28; SS_ParryRight 0,07 | SS_BlockHeavy1 0,36; SS_BlockHeavy2 0,31; SS_BlockLight 0,32; SS_BlockMedium1 0,17; SS_BlockMedium2 0,01; SS_ParryHigh1 0,35; SS_ParryHigh2 0,69; SS_ParryLeft 0,01; SS_ParryRight 0,33 |

### arena.schwung_je_art

Gelesen in: `regeln/arena.gd`

| Eintrag | Stab_sprung | Stab_vor | Hieb | Hieb2 | Hieb3 | Stich | Dolch_oben | P1_AttackA | P1_AttackB | P1_AttackC | SS_SwordAttack1 | SS_SwordAttack2 | SS_SwordAttack3 | P1_AttackB_tief | P1_Stich_kurz |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| held:FIGHTER:greataxe | bahn (0, 0,26, -0,24, 1,26, 0,21, -0,28, 2,23, 0, 0,23, -0,27, 1,87, 0,21, -0,28, 2,23, 0,02, 0,45, -0,31, 1,9, 0,34, -0,29, 1,93, 0,01, 0,34, -0,29, 1,93, 0,47, -0,32, 2,08, 0,01, 0,47, -0,32, 2,08, 0,35, -0,31, 2,19, 0,01, 0,35, -0,31, 2,19, 0,44, -0,33, 2,23, 0,01, 0,23, -0,28, 2,07, 0,47, -0,32, 2,08, 0,01, 0,2, -0,27, 2,04, 0,07, -0,25, 2,03, 0,01), (0,117, 0,27, -0,26, 1,21, 0,25, -0,36, 2,18, 0, 0,26, -0,32, 1,82, 0,25, -0,36, 2,18, 0,02, 0,49, -0,36, 1,84, 0,38, -0,34, 1,88, 0,01, 0,38, -0,34, 1,88, 0,51, -0,38, 2,02, 0,01, 0,51, -0,38, 2,02, 0,39, -0,37, 2,13, 0,01, 0,39, -0,37, 2,13, 0,49, -0,39, 2,16, 0,01, 0,28, -0,34, 2,02, 0,51, -0,38, 2,02, 0,01, 0,24, -0,33, 1,98, 0,11, -0,32, 1,98, 0,01), (0,171, 0,28, -0,27, 1,15, 0,31, -0,42, 2,12, 0, 0,3, -0,36, 1,76, 0,31, -0,42, 2,12, 0,02, 0,53, -0,4, 1,77, 0,42, -0,39, 1,81, 0,01, 0,42, -0,39, 1,81, 0,56, -0,42, 1,94, 0,01, 0,56, -0,42, 1,94, 0,45, -0,43, 2,06, 0,01, 0,45, -0,43, 2,06, 0,55, -0,44, 2,09, 0,01, 0,32, -0,4, 1,95, 0,56, -0,42, 1,94, 0,01, 0,28, -0,39, 1,92, 0,16, -0,37, 1,93, 0,01), (0,206, 0,29, -0,28, 1,1, 0,37, -0,47, 2,06, 0, 0,34, -0,4, 1,7, 0,37, -0,47, 2,06, 0,02, 0,57, -0,43, 1,7, 0,46, -0,42, 1,74, 0,01, 0,46, -0,42, 1,74, 0,61, -0,47, 1,87, 0,01, 0,61, -0,47, 1,87, 0,5, -0,47, 1,99, 0,01, 0,5, -0,47, 1,99, 0,6, -0,49, 2,01, 0,01, 0,37, -0,44, 1,9, 0,61, -0,47, 1,87, 0,01, 0,33, -0,43, 1,86, 0,21, -0,41, 1,88, 0,01), (0,233, 0,3, -0,29, 1,05, 0,43, -0,52, 2, 0, 0,38, -0,43, 1,65, 0,43, -0,52, 2, 0,02, 0,61, -0,47, 1,63, 0,5, -0,46, 1,68, 0,01, 0,5, -0,46, 1,68, 0,66, -0,52, 1,8, 0,01, 0,66, -0,52, 1,8, 0,56, -0,52, 1,92, 0,01, 0,56, -0,52, 1,92, 0,66, -0,55, 1,94, 0,01, 0,42, -0,48, 1,84, 0,66, -0,52, 1,8, 0,01, 0,38, -0,47, 1,81, 0,26, -0,45, 1,83, 0,01), (0,256, 0,32, -0,3, 1,01, 0,48, -0,58, 1,94, 0, 0,42, -0,47, 1,6, 0,48, -0,58, 1,94, 0,02, 0,65, -0,51, 1,56, 0,55, -0,51, 1,62, 0,01, 0,55, -0,51, 1,62, 0,71, -0,57, 1,73, 0,01, 0,71, -0,57, 1,73, 0,61, -0,58, 1,85, 0,01, 0,61, -0,58, 1,85, 0,71, -0,61, 1,87, 0,01, 0,47, -0,53, 1,78, 0,71, -0,57, 1,73, 0,01, 0,43, -0,52, 1,75, 0,31, -0,5, 1,78, 0,01), (0,275, 0,33, -0,3, 0,97, 0,53, -0,64, 1,87, 0, 0,45, -0,52, 1,54, 0,53, -0,64, 1,87, 0,02, 0,68, -0,56, 1,5, 0,58, -0,55, 1,56, 0,01, 0,58, -0,55, 1,56, 0,74, -0,62, 1,66, 0,01, 0,74, -0,62, 1,66, 0,65, -0,64, 1,79, 0,01, 0,65, -0,64, 1,79, 0,75, -0,67, 1,79, 0,01, 0,51, -0,59, 1,72, 0,74, -0,62, 1,66, 0,01, 0,47, -0,57, 1,7, 0,35, -0,55, 1,73, 0,01), (0,292, 0,34, -0,31, 0,94, 0,56, -0,71, 1,81, 0, 0,48, -0,56, 1,49, 0,56, -0,71, 1,81, 0,02, 0,7, -0,61, 1,43, 0,6, -0,61, 1,5, 0,01, 0,6, -0,61, 1,5, 0,77, -0,69, 1,58, 0,01, 0,77, -0,69, 1,58, 0,68, -0,71, 1,72, 0,01, 0,68, -0,71, 1,72, 0,78, -0,74, 1,72, 0,01, 0,54, -0,65, 1,66, 0,77, -0,69, 1,58, 0,01, 0,5, -0,63, 1,64, 0,38, -0,61, 1,68, 0,01), (0,306, 0,34, -0,32, 0,91, 0,59, -0,78, 1,74, 0, 0,5, -0,61, 1,43, 0,59, -0,78, 1,74, 0,02, 0,72, -0,66, 1,37, 0,62, -0,66, 1,44, 0,01, 0,62, -0,66, 1,44, 0,79, -0,75, 1,51, 0,01, 0,79, -0,75, 1,51, 0,7, -0,78, 1,64, 0,01, 0,7, -0,78, 1,64, 0,81, -0,81, 1,64, 0,01, 0,57, -0,7, 1,59, 0,79, -0,75, 1,51, 0,01, 0,52, -0,68, 1,58, 0,41, -0,66, 1,62, 0,01), (0,319, 0,35, -0,33, 0,88, 0,62, -0,84, 1,67, 0, 0,52, -0,65, 1,38, 0,62, -0,84, 1,67, 0,02, 0,73, -0,7, 1,3, 0,64, -0,7, 1,37, 0,01, 0,64, -0,7, 1,37, 0,81, -0,8, 1,43, 0,01, 0,81, -0,8, 1,43, 0,73, -0,84, 1,57, 0,01, 0,73, -0,84, 1,57, 0,83, -0,87, 1,56, 0,01, 0,59, -0,76, 1,53, 0,81, -0,8, 1,43, 0,01, 0,55, -0,73, 1,52, 0,43, -0,71, 1,57, 0,01), (0,331, 0,36, -0,34, 0,85, 0,64, -0,9, 1,6, 0, 0,54, -0,7, 1,32, 0,64, -0,9, 1,6, 0,02, 0,74, -0,75, 1,23, 0,66, -0,75, 1,31, 0,01, 0,66, -0,75, 1,31, 0,82, -0,85, 1,35, 0,01, 0,82, -0,85, 1,35, 0,75, -0,9, 1,49, 0,01, 0,75, -0,9, 1,49, 0,84, -0,93, 1,47, 0,01, 0,61, -0,81, 1,46, 0,82, -0,85, 1,35, 0,01, 0,57, -0,79, 1,45, 0,46, -0,76, 1,51, 0,01), (0,342, 0,37, -0,34, 0,82, 0,66, -0,96, 1,52, 0, 0,55, -0,73, 1,27, 0,66, -0,96, 1,52, 0,02, 0,75, -0,78, 1,16, 0,67, -0,79, 1,25, 0,01, 0,67, -0,79, 1,25, 0,83, -0,9, 1,28, 0,01, 0,83, -0,9, 1,28, 0,77, -0,95, 1,42, 0,01, 0,77, -0,95, 1,42, 0,86, -0,99, 1,39, 0,01, 0,63, -0,86, 1,4, 0,83, -0,9, 1,28, 0,01, 0,59, -0,83, 1,39, 0,48, -0,81, 1,46, 0,01), (0,354, 0,37, -0,35, 0,79, 0,69, -1,02, 1,43, 0, 0,57, -0,77, 1,2, 0,69, -1,02, 1,43, 0,02, 0,77, -0,82, 1,08, 0,69, -0,83, 1,17, 0,01, 0,69, -0,83, 1,17, 0,85, -0,95, 1,18, 0,01, 0,85, -0,95, 1,18, 0,78, -1, 1,32, 0,01, 0,78, -1, 1,32, 0,88, -1,04, 1,29, 0,01, 0,65, -0,91, 1,32, 0,85, -0,95, 1,18, 0,01, 0,61, -0,88, 1,32, 0,51, -0,86, 1,39, 0,01), (0,365, 0,38, -0,35, 0,77, 0,7, -1,07, 1,36, 0, 0,58, -0,8, 1,14, 0,7, -1,07, 1,36, 0,02, 0,77, -0,85, 1,02, 0,7, -0,86, 1,1, 0,01, 0,7, -0,86, 1,1, 0,85, -0,99, 1,11, 0,01, 0,85, -0,99, 1,11, 0,79, -1,05, 1,24, 0,01, 0,79, -1,05, 1,24, 0,88, -1,09, 1,2, 0,01, 0,66, -0,95, 1,25, 0,85, -0,99, 1,11, 0,01, 0,62, -0,92, 1,25, 0,52, -0,9, 1,33, 0,01), (0,381, 0,4, -0,36, 0,76, 0,74, -1,11, 1,29, 0, 0,61, -0,83, 1,09, 0,74, -1,11, 1,29, 0,02, 0,79, -0,88, 0,95, 0,72, -0,89, 1,04, 0,01, 0,72, -0,89, 1,04, 0,87, -1,02, 1,02, 0,01, 0,87, -1,02, 1,02, 0,82, -1,09, 1,16, 0,01, 0,82, -1,09, 1,16, 0,91, -1,13, 1,11, 0,01, 0,7, -0,99, 1,18, 0,87, -1,02, 1,02, 0,01, 0,66, -0,95, 1,19, 0,56, -0,94, 1,28, 0,01), (0,412, 0,44, -0,37, 0,76, 0,79, -1,16, 1,22, 0, 0,66, -0,87, 1,05, 0,79, -1,16, 1,22, 0,02, 0,81, -0,92, 0,88, 0,75, -0,94, 0,98, 0,01, 0,75, -0,94, 0,98, 0,89, -1,08, 0,94, 0,01, 0,89, -1,08, 0,94, 0,86, -1,14, 1,08, 0,01, 0,86, -1,14, 1,08, 0,93, -1,19, 1,03, 0,01, 0,74, -1,04, 1,13, 0,89, -1,08, 0,94, 0,01, 0,7, -1, 1,14, 0,63, -0,98, 1,23, 0,01), (0,45, 0,5, -0,4, 0,81, 0,79, -1,21, 1,3, 0, 0,68, -0,91, 1,12, 0,79, -1,21, 1,3, 0,02, 0,83, -0,98, 0,96, 0,77, -0,98, 1,06, 0,01, 0,77, -0,98, 1,06, 0,9, -1,14, 1,02, 0,01, 0,9, -1,14, 1,02, 0,86, -1,2, 1,17, 0,01, 0,86, -1,2, 1,17, 0,93, -1,25, 1,11, 0,01, 0,75, -1,08, 1,21, 0,9, -1,14, 1,02, 0,01, 0,72, -1,04, 1,22, 0,64, -1,01, 1,31, 0,01), (0,469, 0,54, -0,42, 0,86, 0,76, -1,21, 1,39, 0, 0,68, -0,92, 1,2, 0,76, -1,21, 1,39, 0,02, 0,83, -1,01, 1,04, 0,77, -1, 1,14, 0,01, 0,77, -1, 1,14, 0,89, -1,16, 1,12, 0,01, 0,89, -1,16, 1,12, 0,84, -1,21, 1,26, 0,01, 0,84, -1,21, 1,26, 0,91, -1,27, 1,21, 0,01, 0,74, -1,09, 1,29, 0,89, -1,16, 1,12, 0,01, 0,7, -1,05, 1,3, 0,62, -1,01, 1,39, 0,01), (0,481, 0,55, -0,44, 0,91, 0,71, -1,21, 1,49, 0, 0,65, -0,93, 1,27, 0,71, -1,21, 1,49, 0,02, 0,81, -1,02, 1,13, 0,74, -1,01, 1,23, 0,01, 0,74, -1,01, 1,23, 0,86, -1,18, 1,22, 0,01, 0,86, -1,18, 1,22, 0,8, -1,22, 1,36, 0,01, 0,8, -1,22, 1,36, 0,87, -1,28, 1,32, 0,01, 0,7, -1,09, 1,38, 0,86, -1,18, 1,22, 0,01, 0,67, -1,05, 1,38, 0,58, -1,01, 1,47, 0,01), (0,494, 0,57, -0,45, 0,96, 0,66, -1,21, 1,58, 0, 0,63, -0,93, 1,35, 0,66, -1,21, 1,58, 0,02, 0,79, -1,03, 1,22, 0,72, -1,02, 1,31, 0,01, 0,72, -1,02, 1,31, 0,83, -1,18, 1,32, 0,01, 0,83, -1,18, 1,32, 0,76, -1,22, 1,46, 0,01, 0,76, -1,22, 1,46, 0,83, -1,29, 1,42, 0,01, 0,66, -1,09, 1,46, 0,83, -1,18, 1,32, 0,01, 0,63, -1,05, 1,46, 0,54, -1, 1,54, 0,01), (0,504, 0,58, -0,46, 1, 0,62, -1,19, 1,66, 0, 0,6, -0,92, 1,42, 0,62, -1,19, 1,66, 0,02, 0,77, -1,03, 1,31, 0,69, -1,01, 1,39, 0,01, 0,69, -1,01, 1,39, 0,8, -1,18, 1,42, 0,01, 0,8, -1,18, 1,42, 0,72, -1,21, 1,55, 0,01, 0,72, -1,21, 1,55, 0,79, -1,28, 1,52, 0,01, 0,62, -1,08, 1,54, 0,8, -1,18, 1,42, 0,01, 0,59, -1,03, 1,54, 0,5, -0,98, 1,6, 0,01), (0,515, 0,58, -0,49, 1,04, 0,56, -1,17, 1,74, 0, 0,57, -0,92, 1,48, 0,56, -1,17, 1,74, 0,02, 0,75, -1,04, 1,39, 0,66, -1,02, 1,47, 0,01, 0,66, -1,02, 1,47, 0,77, -1,18, 1,51, 0,01, 0,77, -1,18, 1,51, 0,67, -1,2, 1,64, 0,01, 0,67, -1,2, 1,64, 0,75, -1,27, 1,62, 0,01, 0,58, -1,07, 1,61, 0,77, -1,18, 1,51, 0,01, 0,55, -1,03, 1,6, 0,45, -0,97, 1,66, 0,01), (0,523, 0,59, -0,49, 1,08, 0,51, -1,14, 1,82, 0, 0,54, -0,9, 1,55, 0,51, -1,14, 1,82, 0,02, 0,72, -1,02, 1,48, 0,63, -0,99, 1,55, 0,01, 0,63, -0,99, 1,55, 0,73, -1,16, 1,61, 0,01, 0,73, -1,16, 1,61, 0,63, -1,17, 1,73, 0,01, 0,63, -1,17, 1,73, 0,7, -1,24, 1,72, 0,01, 0,54, -1,04, 1,69, 0,73, -1,16, 1,61, 0,01, 0,51, -1, 1,68, 0,41, -0,93, 1,72, 0,01), (0,531, 0,58, -0,49, 1,13, 0,46, -1,09, 1,89, 0, 0,51, -0,87, 1,61, 0,46, -1,09, 1,89, 0,02, 0,69, -1, 1,57, 0,6, -0,97, 1,62, 0,01, 0,6, -0,97, 1,62, 0,69, -1,13, 1,7, 0,01, 0,69, -1,13, 1,7, 0,58, -1,13, 1,81, 0,01, 0,58, -1,13, 1,81, 0,66, -1,2, 1,82, 0,01, 0,5, -1, 1,76, 0,69, -1,13, 1,7, 0,01, 0,47, -0,96, 1,75, 0,37, -0,9, 1,78, 0,01), (0,54, 0,58, -0,49, 1,18, 0,4, -1,04, 1,98, 0, 0,46, -0,83, 1,69, 0,4, -1,04, 1,98, 0,02, 0,65, -0,96, 1,66, 0,55, -0,93, 1,71, 0,01, 0,55, -0,93, 1,71, 0,65, -1,08, 1,8, 0,01, 0,65, -1,08, 1,8, 0,53, -1,08, 1,91, 0,01, 0,53, -1,08, 1,91, 0,6, -1,15, 1,92, 0,01, 0,44, -0,95, 1,84, 0,65, -1,08, 1,8, 0,01, 0,42, -0,91, 1,82, 0,31, -0,85, 1,84, 0,01), (0,546, 0,57, -0,48, 1,23, 0,35, -0,98, 2,04, 0, 0,43, -0,8, 1,74, 0,35, -0,98, 2,04, 0,02, 0,62, -0,93, 1,74, 0,52, -0,89, 1,77, 0,01, 0,52, -0,89, 1,77, 0,61, -1,04, 1,88, 0,01, 0,61, -1,04, 1,88, 0,48, -1,03, 1,98, 0,01, 0,48, -1,03, 1,98, 0,56, -1,1, 2, 0,01, 0,4, -0,91, 1,9, 0,61, -1,04, 1,88, 0,01, 0,38, -0,87, 1,87, 0,27, -0,81, 1,89, 0,01), (0,552, 0,56, -0,48, 1,27, 0,3, -0,93, 2,09, 0, 0,39, -0,76, 1,79, 0,3, -0,93, 2,09, 0,02, 0,59, -0,89, 1,8, 0,48, -0,85, 1,83, 0,01, 0,48, -0,85, 1,83, 0,56, -0,99, 1,96, 0,01, 0,56, -0,99, 1,96, 0,43, -0,98, 2,05, 0,01, 0,43, -0,98, 2,05, 0,51, -1,04, 2,08, 0,01, 0,36, -0,86, 1,96, 0,56, -0,99, 1,96, 0,01, 0,33, -0,83, 1,92, 0,22, -0,76, 1,93, 0,01), (0,558, 0,55, -0,47, 1,3, 0,24, -0,87, 2,14, 0, 0,36, -0,72, 1,83, 0,24, -0,87, 2,14, 0,02, 0,55, -0,85, 1,87, 0,44, -0,81, 1,89, 0,01, 0,44, -0,81, 1,89, 0,52, -0,94, 2,02, 0,01, 0,52, -0,94, 2,02, 0,38, -0,92, 2,11, 0,01, 0,38, -0,92, 2,11, 0,45, -0,98, 2,14, 0,01, 0,31, -0,82, 2, 0,52, -0,94, 2,02, 0,01, 0,29, -0,78, 1,97, 0,18, -0,72, 1,96, 0,01), (0,565, 0,54, -0,46, 1,34, 0,19, -0,81, 2,18, 0, 0,32, -0,68, 1,87, 0,19, -0,81, 2,18, 0,02, 0,51, -0,8, 1,93, 0,4, -0,76, 1,94, 0,01, 0,4, -0,76, 1,94, 0,47, -0,88, 2,09, 0,01, 0,47, -0,88, 2,09, 0,33, -0,86, 2,16, 0,01, 0,33, -0,86, 2,16, 0,4, -0,92, 2,21, 0,01, 0,26, -0,76, 2,05, 0,47, -0,88, 2,09, 0,01, 0,24, -0,73, 2,01, 0,13, -0,67, 1,99, 0,01), (0,571, 0,53, -0,45, 1,38, 0,13, -0,75, 2,22, 0, 0,28, -0,64, 1,91, 0,13, -0,75, 2,22, 0,02, 0,47, -0,75, 1,98, 0,36, -0,71, 1,99, 0,01, 0,36, -0,71, 1,99, 0,42, -0,82, 2,15, 0,01, 0,42, -0,82, 2,15, 0,27, -0,8, 2,21, 0,01, 0,27, -0,8, 2,21, 0,34, -0,85, 2,26, 0,01, 0,22, -0,71, 2,09, 0,42, -0,82, 2,15, 0,01, 0,2, -0,68, 2,05, 0,09, -0,62, 2,02, 0,01), (0,577, 0,52, -0,45, 1,41, 0,08, -0,68, 2,26, 0, 0,24, -0,59, 1,95, 0,08, -0,68, 2,26, 0,02, 0,42, -0,7, 2,04, 0,32, -0,66, 2,03, 0,01, 0,32, -0,66, 2,03, 0,37, -0,75, 2,2, 0,01, 0,37, -0,75, 2,2, 0,22, -0,73, 2,25, 0,01, 0,22, -0,73, 2,25, 0,29, -0,78, 2,32, 0,01, 0,17, -0,65, 2,12, 0,37, -0,75, 2,2, 0,01, 0,15, -0,62, 2,08, 0,05, -0,56, 2,04, 0,01), (0,583, 0,51, -0,44, 1,45, 0,02, -0,6, 2,28, 0, 0,2, -0,54, 1,98, 0,02, -0,6, 2,28, 0,02, 0,38, -0,64, 2,08, 0,27, -0,6, 2,07, 0,01, 0,27, -0,6, 2,07, 0,32, -0,68, 2,25, 0,01, 0,32, -0,68, 2,25, 0,16, -0,65, 2,29, 0,01, 0,16, -0,65, 2,29, 0,23, -0,7, 2,36, 0,01, 0,12, -0,58, 2,15, 0,32, -0,68, 2,25, 0,01, 0,1, -0,56, 2,11, 0, -0,51, 2,06, 0,01), (0,59, 0,5, -0,43, 1,48, -0,03, -0,53, 2,3, 0, 0,16, -0,49, 2, -0,03, -0,53, 2,3, 0,02, 0,33, -0,58, 2,12, 0,23, -0,54, 2,1, 0,01, 0,23, -0,54, 2,1, 0,26, -0,61, 2,29, 0,01, 0,26, -0,61, 2,29, 0,11, -0,58, 2,32, 0,01, 0,11, -0,58, 2,32, 0,17, -0,62, 2,4, 0,01, 0,07, -0,52, 2,17, 0,26, -0,61, 2,29, 0,01, 0,06, -0,5, 2,13, -0,04, -0,45, 2,07, 0,01), (0,596, 0,48, -0,42, 1,51, -0,09, -0,45, 2,31, 0, 0,12, -0,44, 2,02, -0,09, -0,45, 2,31, 0,02, 0,29, -0,52, 2,16, 0,18, -0,48, 2,13, 0,01, 0,18, -0,48, 2,13, 0,21, -0,54, 2,32, 0,01, 0,21, -0,54, 2,32, 0,05, -0,5, 2,34, 0,01, 0,05, -0,5, 2,34, 0,11, -0,54, 2,42, 0,01, 0,02, -0,45, 2,19, 0,21, -0,54, 2,32, 0,01, 0,01, -0,44, 2,14, -0,08, -0,39, 2,07, 0,01), (0,602, 0,47, -0,41, 1,54, -0,14, -0,38, 2,31, 0, 0,08, -0,39, 2,03, -0,14, -0,38, 2,31, 0,02, 0,24, -0,46, 2,18, 0,14, -0,43, 2,15, 0,01, 0,14, -0,43, 2,15, 0,15, -0,47, 2,34, 0,01, 0,15, -0,47, 2,34, 0, -0,42, 2,36, 0,01, 0, -0,42, 2,36, 0,05, -0,45, 2,44, 0,01, -0,02, -0,39, 2,2, 0,15, -0,47, 2,34, 0,01, -0,03, -0,38, 2,15, -0,12, -0,34, 2,07, 0,01), (0,61, 0,45, -0,4, 1,58, -0,2, -0,28, 2,31, 0, 0,04, -0,33, 2,04, -0,2, -0,28, 2,31, 0,02, 0,18, -0,39, 2,21, 0,08, -0,35, 2,16, 0,01, 0,08, -0,35, 2,16, 0,09, -0,37, 2,36, 0,01, 0,09, -0,37, 2,36, -0,07, -0,33, 2,36, 0,01, -0,07, -0,33, 2,36, -0,02, -0,35, 2,45, 0,01, -0,08, -0,31, 2,2, 0,09, -0,37, 2,36, 0,01, -0,08, -0,3, 2,15, -0,17, -0,27, 2,06, 0,01), (0,617, 0,43, -0,39, 1,61, -0,25, -0,21, 2,29, 0, 0, -0,28, 2,04, -0,25, -0,21, 2,29, 0,02, 0,14, -0,33, 2,22, 0,04, -0,3, 2,17, 0,01, 0,04, -0,3, 2,17, 0,04, -0,3, 2,37, 0,01, 0,04, -0,3, 2,37, -0,12, -0,26, 2,36, 0,01, -0,12, -0,26, 2,36, -0,08, -0,27, 2,45, 0,01, -0,12, -0,25, 2,2, 0,04, -0,3, 2,37, 0,01, -0,12, -0,24, 2,14, -0,2, -0,21, 2,05, 0,01), (0,625, 0,41, -0,38, 1,65, -0,3, -0,12, 2,27, 0, -0,04, -0,22, 2,04, -0,3, -0,12, 2,27, 0,02, 0,09, -0,25, 2,23, -0,01, -0,22, 2,17, 0,01, -0,01, -0,22, 2,17, -0,03, -0,21, 2,37, 0,01, -0,03, -0,21, 2,37, -0,18, -0,16, 2,34, 0,01, -0,18, -0,16, 2,34, -0,14, -0,17, 2,44, 0,01, -0,17, -0,17, 2,18, -0,03, -0,21, 2,37, 0,01, -0,17, -0,17, 2,13, -0,25, -0,15, 2,03, 0,01), (0,633, 0,39, -0,36, 1,69, -0,35, -0,03, 2,23, 0, -0,08, -0,15, 2,03, -0,35, -0,03, 2,23, 0,02, 0,03, -0,18, 2,23, -0,05, -0,15, 2,16, 0,01, -0,05, -0,15, 2,16, -0,09, -0,12, 2,35, 0,01, -0,09, -0,12, 2,35, -0,24, -0,07, 2,31, 0,01, -0,24, -0,07, 2,31, -0,21, -0,07, 2,42, 0,01, -0,22, -0,09, 2,15, -0,09, -0,12, 2,35, 0,01, -0,21, -0,1, 2,1, -0,28, -0,08, 2, 0,01), (0,64, 0,37, -0,32, 1,71, -0,39, 0,07, 2,19, 0, -0,11, -0,07, 2,01, -0,39, 0,07, 2,19, 0,02, -0,01, -0,09, 2,22, -0,09, -0,06, 2,14, 0,01, -0,09, -0,06, 2,14, -0,13, -0,02, 2,33, 0,01, -0,13, -0,02, 2,33, -0,28, 0,03, 2,28, 0,01, -0,28, 0,03, 2,28, -0,25, 0,04, 2,39, 0,01, -0,25, 0, 2,13, -0,13, -0,02, 2,33, 0,01, -0,25, -0,01, 2,07, -0,31, 0, 1,97, 0,01), (0,648, 0,35, -0,3, 1,74, -0,42, 0,15, 2,13, 0, -0,14, -0,01, 1,99, -0,42, 0,15, 2,13, 0,02, -0,05, -0,01, 2,2, -0,13, 0,01, 2,12, 0,01, -0,13, 0,01, 2,12, -0,18, 0,07, 2,3, 0,01, -0,18, 0,07, 2,3, -0,32, 0,12, 2,24, 0,01, -0,32, 0,12, 2,24, -0,3, 0,14, 2,34, 0,01, -0,28, 0,08, 2,09, -0,18, 0,07, 2,3, 0,01, -0,27, 0,06, 2,04, -0,33, 0,07, 1,92, 0,01), (0,656, 0,33, -0,28, 1,76, -0,44, 0,23, 2,07, 0, -0,16, 0,05, 1,96, -0,44, 0,23, 2,07, 0,02, -0,08, 0,06, 2,18, -0,16, 0,08, 2,09, 0,01, -0,16, 0,08, 2,09, -0,22, 0,16, 2,26, 0,01, -0,22, 0,16, 2,26, -0,35, 0,21, 2,18, 0,01, -0,35, 0,21, 2,18, -0,34, 0,23, 2,29, 0,01, -0,31, 0,15, 2,04, -0,22, 0,16, 2,26, 0,01, -0,29, 0,13, 1,99, -0,34, 0,13, 1,88, 0,01), (0,665, 0,31, -0,26, 1,79, -0,46, 0,31, 2, 0, -0,18, 0,1, 1,92, -0,46, 0,31, 2, 0,02, -0,12, 0,13, 2,15, -0,18, 0,14, 2,05, 0,01, -0,18, 0,14, 2,05, -0,25, 0,23, 2,21, 0,01, -0,25, 0,23, 2,21, -0,37, 0,29, 2,12, 0,01, -0,37, 0,29, 2,12, -0,37, 0,32, 2,23, 0,01, -0,32, 0,22, 1,99, -0,25, 0,23, 2,21, 0,01, -0,31, 0,19, 1,94, -0,35, 0,18, 1,82, 0,01), (0,673, 0,29, -0,24, 1,81, -0,47, 0,37, 1,94, 0, -0,19, 0,14, 1,89, -0,47, 0,37, 1,94, 0,02, -0,14, 0,19, 2,11, -0,2, 0,19, 2,01, 0,01, -0,2, 0,19, 2,01, -0,27, 0,3, 2,16, 0,01, -0,27, 0,3, 2,16, -0,39, 0,35, 2,06, 0,01, -0,39, 0,35, 2,06, -0,39, 0,39, 2,16, 0,01, -0,34, 0,27, 1,93, -0,27, 0,3, 2,16, 0,01, -0,32, 0,24, 1,89, -0,35, 0,23, 1,77, 0,01), (0,683, 0,27, -0,22, 1,83, -0,47, 0,43, 1,85, 0, -0,2, 0,19, 1,84, -0,47, 0,43, 1,85, 0,02, -0,17, 0,25, 2,06, -0,22, 0,25, 1,96, 0,01, -0,22, 0,25, 1,96, -0,3, 0,37, 2,1, 0,01, -0,3, 0,37, 2,1, -0,4, 0,42, 1,98, 0,01, -0,4, 0,42, 1,98, -0,41, 0,46, 2,08, 0,01, -0,34, 0,33, 1,86, -0,3, 0,37, 2,1, 0,01, -0,32, 0,3, 1,83, -0,35, 0,27, 1,7, 0,01), (0,694, 0,24, -0,2, 1,86, -0,46, 0,48, 1,76, 0, -0,2, 0,23, 1,79, -0,46, 0,48, 1,76, 0,02, -0,19, 0,31, 2,01, -0,23, 0,3, 1,9, 0,01, -0,23, 0,3, 1,9, -0,31, 0,44, 2,02, 0,01, -0,31, 0,44, 2,02, -0,4, 0,48, 1,9, 0,01, -0,4, 0,48, 1,9, -0,42, 0,53, 1,99, 0,01, -0,34, 0,38, 1,79, -0,31, 0,44, 2,02, 0,01, -0,32, 0,34, 1,76, -0,33, 0,31, 1,64, 0,01), (0,704, 0,22, -0,17, 1,88, -0,44, 0,52, 1,67, 0, -0,2, 0,26, 1,75, -0,44, 0,52, 1,67, 0,02, -0,2, 0,35, 1,96, -0,23, 0,34, 1,85, 0,01, -0,23, 0,34, 1,85, -0,32, 0,49, 1,95, 0,01, -0,32, 0,49, 1,95, -0,4, 0,53, 1,82, 0,01, -0,4, 0,53, 1,82, -0,42, 0,58, 1,9, 0,01, -0,33, 0,41, 1,73, -0,32, 0,49, 1,95, 0,01, -0,31, 0,37, 1,7, -0,32, 0,33, 1,58, 0,01), (0,719, 0,19, -0,15, 1,9, -0,42, 0,54, 1,57, 0, -0,19, 0,29, 1,69, -0,42, 0,54, 1,57, 0,02, -0,21, 0,4, 1,89, -0,23, 0,38, 1,78, 0,01, -0,23, 0,38, 1,78, -0,32, 0,54, 1,86, 0,01, -0,32, 0,54, 1,86, -0,39, 0,56, 1,71, 0,01, -0,39, 0,56, 1,71, -0,41, 0,63, 1,79, 0,01, -0,32, 0,44, 1,64, -0,32, 0,54, 1,86, 0,01, -0,29, 0,4, 1,62, -0,29, 0,34, 1,5, 0,01), (0,733, 0,17, -0,13, 1,92, -0,38, 0,56, 1,47, 0, -0,18, 0,31, 1,63, -0,38, 0,56, 1,47, 0,02, -0,21, 0,43, 1,82, -0,22, 0,4, 1,71, 0,01, -0,22, 0,4, 1,71, -0,31, 0,57, 1,76, 0,01, -0,31, 0,57, 1,76, -0,36, 0,59, 1,61, 0,01, -0,36, 0,59, 1,61, -0,39, 0,66, 1,68, 0,01, -0,29, 0,45, 1,56, -0,31, 0,57, 1,76, 0,01, -0,27, 0,41, 1,54, -0,25, 0,35, 1,43, 0,01), (0,752, 0,14, -0,1, 1,93, -0,36, 0,53, 1,37, 0, -0,18, 0,3, 1,58, -0,36, 0,53, 1,37, 0,02, -0,22, 0,44, 1,75, -0,22, 0,4, 1,64, 0,01, -0,22, 0,4, 1,64, -0,32, 0,58, 1,67, 0,01, -0,32, 0,58, 1,67, -0,35, 0,58, 1,52, 0,01, -0,35, 0,58, 1,52, -0,39, 0,66, 1,58, 0,01, -0,28, 0,44, 1,48, -0,32, 0,58, 1,67, 0,01, -0,25, 0,39, 1,47, -0,23, 0,32, 1,37, 0,01), (0,775, 0,1, -0,08, 1,96, -0,35, 0,49, 1,3, 0, -0,19, 0,28, 1,54, -0,35, 0,49, 1,3, 0,02, -0,25, 0,44, 1,69, -0,24, 0,39, 1,59, 0,01, -0,24, 0,39, 1,59, -0,34, 0,56, 1,59, 0,01, -0,34, 0,56, 1,59, -0,36, 0,55, 1,44, 0,01, -0,36, 0,55, 1,44, -0,4, 0,63, 1,48, 0,01, -0,28, 0,41, 1,42, -0,34, 0,56, 1,59, 0,01, -0,26, 0,36, 1,42, -0,23, 0,28, 1,33, 0,01), (0,804, 0,04, -0,07, 1,99, -0,42, 0,42, 1,28, 0, -0,25, 0,24, 1,54, -0,42, 0,42, 1,28, 0,02, -0,32, 0,41, 1,68, -0,31, 0,35, 1,58, 0,01, -0,31, 0,35, 1,58, -0,41, 0,52, 1,57, 0,01, -0,41, 0,52, 1,57, -0,43, 0,49, 1,41, 0,01, -0,43, 0,49, 1,41, -0,48, 0,58, 1,45, 0,01, -0,35, 0,35, 1,41, -0,41, 0,52, 1,57, 0,01, -0,32, 0,31, 1,41, -0,29, 0,22, 1,32, 0,01), (0,831, -0,01, -0,07, 2,01, -0,51, 0,38, 1,3, 0, -0,33, 0,22, 1,56, -0,51, 0,38, 1,3, 0,02, -0,4, 0,39, 1,7, -0,39, 0,33, 1,6, 0,01, -0,39, 0,33, 1,6, -0,5, 0,49, 1,58, 0,01, -0,5, 0,49, 1,58, -0,52, 0,46, 1,43, 0,01, -0,52, 0,46, 1,43, -0,57, 0,54, 1,47, 0,01, -0,44, 0,32, 1,43, -0,5, 0,49, 1,58, 0,01, -0,41, 0,28, 1,43, -0,37, 0,19, 1,35, 0,01), (0,854, -0,05, -0,06, 2,02, -0,6, 0,37, 1,34, 0, -0,4, 0,21, 1,59, -0,6, 0,37, 1,34, 0,02, -0,47, 0,38, 1,73, -0,46, 0,32, 1,63, 0,01, -0,46, 0,32, 1,63, -0,58, 0,48, 1,63, 0,01, -0,58, 0,48, 1,63, -0,61, 0,44, 1,47, 0,01, -0,61, 0,44, 1,47, -0,66, 0,53, 1,51, 0,01, -0,52, 0,31, 1,47, -0,58, 0,48, 1,63, 0,01, -0,49, 0,27, 1,46, -0,45, 0,18, 1,38, 0,01), (0,879, -0,09, -0,06, 2,03, -0,7, 0,36, 1,39, 0, -0,47, 0,21, 1,62, -0,7, 0,36, 1,39, 0,02, -0,55, 0,37, 1,77, -0,54, 0,31, 1,67, 0,01, -0,54, 0,31, 1,67, -0,67, 0,47, 1,67, 0,01, -0,67, 0,47, 1,67, -0,7, 0,43, 1,52, 0,01, -0,7, 0,43, 1,52, -0,75, 0,52, 1,57, 0,01, -0,6, 0,31, 1,51, -0,67, 0,47, 1,67, 0,01, -0,57, 0,26, 1,5, -0,53, 0,18, 1,42, 0,01), (0,906, -0,13, -0,06, 2,03, -0,79, 0,35, 1,43, 0, -0,55, 0,2, 1,65, -0,79, 0,35, 1,43, 0,02, -0,62, 0,35, 1,81, -0,62, 0,3, 1,71, 0,01, -0,62, 0,3, 1,71, -0,75, 0,45, 1,72, 0,01, -0,75, 0,45, 1,72, -0,79, 0,42, 1,57, 0,01, -0,79, 0,42, 1,57, -0,84, 0,49, 1,62, 0,01, -0,69, 0,29, 1,55, -0,75, 0,45, 1,72, 0,01, -0,65, 0,25, 1,54, -0,62, 0,17, 1,45, 0,01), (0,935, -0,17, -0,06, 2,03, -0,88, 0,31, 1,46, 0, -0,62, 0,18, 1,67, -0,88, 0,31, 1,46, 0,02, -0,7, 0,33, 1,83, -0,69, 0,27, 1,73, 0,01, -0,69, 0,27, 1,73, -0,84, 0,41, 1,75, 0,01, -0,84, 0,41, 1,75, -0,88, 0,38, 1,6, 0,01, -0,88, 0,38, 1,6, -0,93, 0,46, 1,65, 0,01, -0,77, 0,27, 1,57, -0,84, 0,41, 1,75, 0,01, -0,73, 0,23, 1,56, -0,7, 0,15, 1,47, 0,01), (0,963, -0,21, -0,06, 2,02, -0,96, 0,26, 1,47, 0, -0,68, 0,15, 1,67, -0,96, 0,26, 1,47, 0,02, -0,76, 0,29, 1,83, -0,76, 0,24, 1,73, 0,01, -0,76, 0,24, 1,73, -0,91, 0,37, 1,75, 0,01, -0,91, 0,37, 1,75, -0,96, 0,33, 1,6, 0,01, -0,96, 0,33, 1,6, -1,01, 0,4, 1,66, 0,01, -0,84, 0,22, 1,57, -0,91, 0,37, 1,75, 0,01, -0,8, 0,19, 1,56, -0,76, 0,11, 1,47, 0,01), (0,996, -0,25, -0,06, 1,99, -1,03, 0,2, 1,44, 0, -0,74, 0,11, 1,65, -1,03, 0,2, 1,44, 0,02, -0,83, 0,25, 1,8, -0,82, 0,19, 1,7, 0,01, -0,82, 0,19, 1,7, -0,98, 0,32, 1,73, 0,01, -0,98, 0,32, 1,73, -1,03, 0,27, 1,58, 0,01, -1,03, 0,27, 1,58, -1,09, 0,34, 1,63, 0,01, -0,9, 0,17, 1,55, -0,98, 0,32, 1,73, 0,01, -0,86, 0,14, 1,54, -0,82, 0,06, 1,45, 0,01), (1,031, -0,28, -0,06, 1,97, -1,08, 0,12, 1,43, 0, -0,79, 0,05, 1,63, -1,08, 0,12, 1,43, 0,02, -0,88, 0,2, 1,78, -0,87, 0,14, 1,68, 0,01, -0,87, 0,14, 1,68, -1,04, 0,25, 1,7, 0,01, -1,04, 0,25, 1,7, -1,08, 0,19, 1,56, 0,01, -1,08, 0,19, 1,56, -1,15, 0,26, 1,61, 0,01, -0,95, 0,1, 1,53, -1,04, 0,25, 1,7, 0,01, -0,91, 0,07, 1,52, -0,87, -0,01, 1,43, 0,01), (1,071, -0,31, -0,05, 1,89, -1,13, 0,05, 1,37, 0, -0,83, 0,01, 1,57, -1,13, 0,05, 1,37, 0,02, -0,93, 0,15, 1,72, -0,92, 0,09, 1,62, 0,01, -0,92, 0,09, 1,62, -1,09, 0,19, 1,64, 0,01, -1,09, 0,19, 1,64, -1,14, 0,13, 1,5, 0,01, -1,14, 0,13, 1,5, -1,2, 0,19, 1,55, 0,01, -1, 0,05, 1,47, -1,09, 0,19, 1,64, 0,01, -0,96, 0,02, 1,47, -0,91, -0,06, 1,38, 0,01), (1,11, -0,3, -0,06, 1,81, -1,18, -0,04, 1,37, 0, -0,86, -0,04, 1,53, -1,18, -0,04, 1,37, 0,02, -0,95, 0,09, 1,69, -0,95, 0,03, 1,6, 0,01, -0,95, 0,03, 1,6, -1,13, 0,11, 1,63, 0,01, -1,13, 0,11, 1,63, -1,18, 0,04, 1,5, 0,01, -1,18, 0,04, 1,5, -1,25, 0,1, 1,55, 0,01, -1,04, -0,03, 1,46, -1,13, 0,11, 1,63, 0,01, -0,99, -0,05, 1,45, -0,95, -0,13, 1,35, 0,01), (1,144, -0,27, -0,07, 1,75, -1,19, -0,1, 1,44, 0, -0,85, -0,09, 1,55, -1,19, -0,1, 1,44, 0,02, -0,94, 0,04, 1,73, -0,94, -0,02, 1,63, 0,01, -0,94, -0,02, 1,63, -1,11, 0,05, 1,69, 0,01, -1,11, 0,05, 1,69, -1,18, -0,02, 1,56, 0,01, -1,18, -0,02, 1,56, -1,24, 0,03, 1,63, 0,01, -1,05, -0,08, 1,5, -1,11, 0,05, 1,69, 0,01, -1, -0,11, 1,48, -0,96, -0,17, 1,39, 0,01), (1,167, -0,22, -0,08, 1,71, -1,18, -0,14, 1,51, 0, -0,82, -0,12, 1,59, -1,18, -0,14, 1,51, 0,02, -0,89, 0, 1,77, -0,9, -0,06, 1,68, 0,01, -0,9, -0,06, 1,68, -1,07, 0, 1,76, 0,01, -1,07, 0, 1,76, -1,15, -0,07, 1,64, 0,01, -1,15, -0,07, 1,64, -1,21, -0,02, 1,72, 0,01, -1,02, -0,12, 1,56, -1,07, 0, 1,76, 0,01, -0,98, -0,14, 1,54, -0,95, -0,2, 1,43, 0,01), (1,181, -0,17, -0,08, 1,69, -1,14, -0,16, 1,6, 0, -0,78, -0,13, 1,63, -1,14, -0,16, 1,6, 0,02, -0,83, -0,03, 1,83, -0,85, -0,08, 1,73, 0,01, -0,85, -0,08, 1,73, -1,01, -0,03, 1,84, 0,01, -1,01, -0,03, 1,84, -1,1, -0,09, 1,73, 0,01, -1,1, -0,09, 1,73, -1,15, -0,05, 1,81, 0,01, -0,98, -0,14, 1,63, -1,01, -0,03, 1,84, 0,01, -0,94, -0,15, 1,6, -0,93, -0,21, 1,49, 0,01), (1,194, -0,12, -0,08, 1,67, -1,1, -0,18, 1,67, 0, -0,74, -0,14, 1,67, -1,1, -0,18, 1,67, 0,02, -0,77, -0,05, 1,88, -0,8, -0,1, 1,78, 0,01, -0,8, -0,1, 1,78, -0,95, -0,05, 1,91, 0,01, -0,95, -0,05, 1,91, -1,05, -0,12, 1,8, 0,01, -1,05, -0,12, 1,8, -1,09, -0,08, 1,89, 0,01, -0,94, -0,16, 1,69, -0,95, -0,05, 1,91, 0,01, -0,9, -0,17, 1,65, -0,89, -0,22, 1,54, 0,01), (1,204, -0,08, -0,08, 1,65, -1,05, -0,2, 1,74, 0, -0,69, -0,15, 1,71, -1,05, -0,2, 1,74, 0,02, -0,7, -0,07, 1,92, -0,74, -0,11, 1,82, 0,01, -0,74, -0,11, 1,82, -0,88, -0,07, 1,96, 0,01, -0,88, -0,07, 1,96, -0,99, -0,14, 1,86, 0,01, -0,99, -0,14, 1,86, -1,02, -0,1, 1,96, 0,01, -0,88, -0,17, 1,74, -0,88, -0,07, 1,96, 0,01, -0,85, -0,18, 1,7, -0,86, -0,23, 1,59, 0,01), (1,212, -0,03, -0,08, 1,63, -0,99, -0,21, 1,8, 0, -0,64, -0,16, 1,74, -0,99, -0,21, 1,8, 0,02, -0,63, -0,08, 1,95, -0,68, -0,12, 1,86, 0,01, -0,68, -0,12, 1,86, -0,8, -0,09, 2,01, 0,01, -0,8, -0,09, 2,01, -0,92, -0,15, 1,92, 0,01, -0,92, -0,15, 1,92, -0,94, -0,12, 2,02, 0,01, -0,83, -0,18, 1,79, -0,8, -0,09, 2,01, 0,01, -0,8, -0,19, 1,75, -0,81, -0,23, 1,63, 0,01), (1,221, 0,01, -0,08, 1,61, -0,92, -0,21, 1,86, 0, -0,58, -0,16, 1,77, -0,92, -0,21, 1,86, 0,02, -0,55, -0,09, 1,99, -0,61, -0,13, 1,89, 0,01, -0,61, -0,13, 1,89, -0,72, -0,1, 2,06, 0,01, -0,72, -0,1, 2,06, -0,84, -0,16, 1,98, 0,01, -0,84, -0,16, 1,98, -0,86, -0,13, 2,08, 0,01, -0,76, -0,19, 1,84, -0,72, -0,1, 2,06, 0,01, -0,74, -0,19, 1,79, -0,76, -0,24, 1,68, 0,01), (1,229, 0,06, -0,08, 1,59, -0,85, -0,22, 1,92, 0, -0,52, -0,17, 1,8, -0,85, -0,22, 1,92, 0,02, -0,47, -0,1, 2,01, -0,53, -0,14, 1,92, 0,01, -0,53, -0,14, 1,92, -0,63, -0,11, 2,1, 0,01, -0,63, -0,11, 2,1, -0,76, -0,17, 2,03, 0,01, -0,76, -0,17, 2,03, -0,77, -0,14, 2,13, 0,01, -0,7, -0,19, 1,88, -0,63, -0,11, 2,1, 0,01, -0,67, -0,2, 1,83, -0,71, -0,24, 1,72, 0,01), (1,238, 0,11, -0,08, 1,56, -0,76, -0,23, 1,98, 0, -0,44, -0,17, 1,82, -0,76, -0,23, 1,98, 0,02, -0,38, -0,1, 2,03, -0,45, -0,14, 1,95, 0,01, -0,45, -0,14, 1,95, -0,52, -0,12, 2,14, 0,01, -0,52, -0,12, 2,14, -0,66, -0,18, 2,08, 0,01, -0,66, -0,18, 2,08, -0,66, -0,15, 2,18, 0,01, -0,61, -0,2, 1,92, -0,52, -0,12, 2,14, 0,01, -0,6, -0,2, 1,87, -0,64, -0,24, 1,76, 0,01), (1,246, 0,16, -0,08, 1,53, -0,66, -0,23, 2,03, 0, -0,36, -0,17, 1,85, -0,66, -0,23, 2,03, 0,02, -0,27, -0,11, 2,05, -0,35, -0,15, 1,98, 0,01, -0,35, -0,15, 1,98, -0,4, -0,13, 2,17, 0,01, -0,4, -0,13, 2,17, -0,55, -0,18, 2,12, 0,01, -0,55, -0,18, 2,12, -0,53, -0,16, 2,23, 0,01, -0,51, -0,2, 1,97, -0,4, -0,13, 2,17, 0,01, -0,5, -0,2, 1,91, -0,56, -0,24, 1,81, 0,01), (1,252, 0,21, -0,07, 1,5, -0,58, -0,23, 2,07, 0, -0,29, -0,17, 1,86, -0,58, -0,23, 2,07, 0,02, -0,18, -0,12, 2,06, -0,27, -0,15, 1,99, 0,01, -0,27, -0,15, 1,99, -0,31, -0,14, 2,19, 0,01, -0,31, -0,14, 2,19, -0,46, -0,19, 2,15, 0,01, -0,46, -0,19, 2,15, -0,43, -0,17, 2,25, 0,01, -0,44, -0,2, 1,99, -0,31, -0,14, 2,19, 0,01, -0,43, -0,2, 1,94, -0,5, -0,24, 1,84, 0,01), (1,258, 0,24, -0,07, 1,47, -0,49, -0,23, 2,1, 0, -0,22, -0,17, 1,87, -0,49, -0,23, 2,1, 0,02, -0,09, -0,12, 2,06, -0,18, -0,15, 2, 0,01, -0,18, -0,15, 2, -0,21, -0,14, 2,2, 0,01, -0,21, -0,14, 2,2, -0,36, -0,19, 2,18, 0,01, -0,36, -0,19, 2,18, -0,33, -0,17, 2,27, 0,01, -0,35, -0,2, 2,01, -0,21, -0,14, 2,2, 0,01, -0,35, -0,2, 1,96, -0,43, -0,23, 1,87, 0,01), (1,265, 0,28, -0,07, 1,44, -0,39, -0,23, 2,13, 0, -0,14, -0,17, 1,88, -0,39, -0,23, 2,13, 0,02, 0, -0,12, 2,05, -0,1, -0,15, 2, 0,01, -0,1, -0,15, 2, -0,1, -0,14, 2,2, 0,01, -0,1, -0,14, 2,2, -0,26, -0,18, 2,19, 0,01, -0,26, -0,18, 2,19, -0,22, -0,17, 2,29, 0,01, -0,27, -0,2, 2,03, -0,1, -0,14, 2,2, 0,01, -0,27, -0,2, 1,98, -0,35, -0,23, 1,89, 0,01), (1,271, 0,33, -0,07, 1,4, -0,28, -0,22, 2,16, 0, -0,05, -0,17, 1,88, -0,28, -0,22, 2,16, 0,02, 0,1, -0,12, 2,04, 0, -0,15, 2, 0,01, 0, -0,15, 2, 0,02, -0,14, 2,2, 0,01, 0,02, -0,14, 2,2, -0,14, -0,19, 2,21, 0,01, -0,14, -0,19, 2,21, -0,09, -0,17, 2,3, 0,01, -0,16, -0,19, 2,05, 0,02, -0,14, 2,2, 0,01, -0,17, -0,2, 2, -0,26, -0,22, 1,92, 0,01), (1,275, 0,36, -0,07, 1,38, -0,19, -0,22, 2,18, 0, 0,01, -0,17, 1,89, -0,19, -0,22, 2,18, 0,02, 0,18, -0,12, 2,03, 0,07, -0,15, 2, 0,01, 0,07, -0,15, 2, 0,1, -0,15, 2,2, 0,01, 0,1, -0,15, 2,2, -0,05, -0,19, 2,22, 0,01, -0,05, -0,19, 2,22, 0,01, -0,17, 2,3, 0,01, -0,09, -0,19, 2,06, 0,1, -0,15, 2,2, 0,01, -0,1, -0,2, 2,01, -0,2, -0,22, 1,93, 0,01), (1,281, 0,4, -0,07, 1,34, -0,06, -0,22, 2,19, 0, 0,11, -0,17, 1,88, -0,06, -0,22, 2,19, 0,02, 0,3, -0,13, 2,01, 0,19, -0,16, 1,99, 0,01, 0,19, -0,16, 1,99, 0,24, -0,15, 2,18, 0,01, 0,24, -0,15, 2,18, 0,08, -0,19, 2,21, 0,01, 0,08, -0,19, 2,21, 0,15, -0,18, 2,3, 0,01, 0,03, -0,2, 2,06, 0,24, -0,15, 2,18, 0,01, 0,02, -0,2, 2,01, -0,09, -0,22, 1,95, 0,01), (1,285, 0,43, -0,07, 1,31, 0,03, -0,22, 2,2, 0, 0,17, -0,17, 1,87, 0,03, -0,22, 2,2, 0,02, 0,37, -0,13, 1,99, 0,26, -0,16, 1,97, 0,01, 0,26, -0,16, 1,97, 0,33, -0,16, 2,16, 0,01, 0,33, -0,16, 2,16, 0,18, -0,19, 2,21, 0,01, 0,18, -0,19, 2,21, 0,25, -0,18, 2,28, 0,01, 0,11, -0,2, 2,06, 0,33, -0,16, 2,16, 0,01, 0,09, -0,2, 2,01, -0,02, -0,22, 1,96, 0,01), (1,29, 0,45, -0,07, 1,28, 0,12, -0,22, 2,19, 0, 0,24, -0,17, 1,86, 0,12, -0,22, 2,19, 0,02, 0,45, -0,14, 1,96, 0,33, -0,16, 1,95, 0,01, 0,33, -0,16, 1,95, 0,41, -0,16, 2,14, 0,01, 0,41, -0,16, 2,14, 0,27, -0,19, 2,19, 0,01, 0,27, -0,19, 2,19, 0,35, -0,18, 2,26, 0,01, 0,19, -0,2, 2,05, 0,41, -0,16, 2,14, 0,01, 0,17, -0,2, 2, 0,05, -0,22, 1,96, 0,01), (1,296, 0,49, -0,07, 1,23, 0,26, -0,22, 2,18, 0, 0,34, -0,17, 1,83, 0,26, -0,22, 2,18, 0,02, 0,56, -0,14, 1,91, 0,44, -0,16, 1,91, 0,01, 0,44, -0,16, 1,91, 0,54, -0,16, 2,09, 0,01, 0,54, -0,16, 2,09, 0,4, -0,19, 2,16, 0,01, 0,4, -0,19, 2,16, 0,49, -0,19, 2,22, 0,01, 0,31, -0,19, 2,03, 0,54, -0,16, 2,09, 0,01, 0,28, -0,19, 1,98, 0,16, -0,21, 1,95, 0,01), (1,3, 0,51, -0,07, 1,2, 0,35, -0,22, 2,16, 0, 0,41, -0,17, 1,81, 0,35, -0,22, 2,16, 0,02, 0,63, -0,14, 1,86, 0,52, -0,16, 1,88, 0,01, 0,52, -0,16, 1,88, 0,63, -0,16, 2,05, 0,01, 0,63, -0,16, 2,05, 0,49, -0,19, 2,13, 0,01, 0,49, -0,19, 2,13, 0,59, -0,19, 2,18, 0,01, 0,39, -0,19, 2, 0,63, -0,16, 2,05, 0,01, 0,36, -0,19, 1,96, 0,24, -0,21, 1,94, 0,01), (1,304, 0,53, -0,07, 1,17, 0,45, -0,21, 2,14, 0, 0,48, -0,16, 1,78, 0,45, -0,21, 2,14, 0,02, 0,71, -0,14, 1,82, 0,59, -0,16, 1,85, 0,01, 0,59, -0,16, 1,85, 0,72, -0,16, 2, 0,01, 0,72, -0,16, 2, 0,59, -0,19, 2,1, 0,01, 0,59, -0,19, 2,1, 0,69, -0,18, 2,14, 0,01, 0,48, -0,19, 1,98, 0,72, -0,16, 2, 0,01, 0,45, -0,19, 1,94, 0,32, -0,2, 1,93, 0,01), (1,308, 0,55, -0,07, 1,14, 0,55, -0,21, 2,11, 0, 0,55, -0,16, 1,75, 0,55, -0,21, 2,11, 0,02, 0,78, -0,14, 1,77, 0,67, -0,15, 1,81, 0,01, 0,67, -0,15, 1,81, 0,81, -0,16, 1,95, 0,01, 0,81, -0,16, 1,95, 0,69, -0,19, 2,05, 0,01, 0,69, -0,19, 2,05, 0,79, -0,18, 2,09, 0,01, 0,57, -0,18, 1,95, 0,81, -0,16, 1,95, 0,01, 0,53, -0,18, 1,91, 0,41, -0,2, 1,91, 0,01), (1,315, 0,55, -0,05, 1,11, 0,67, -0,17, 2,07, 0, 0,62, -0,13, 1,72, 0,67, -0,17, 2,07, 0,02, 0,85, -0,11, 1,71, 0,75, -0,12, 1,76, 0,01, 0,75, -0,12, 1,76, 0,91, -0,13, 1,88, 0,01, 0,91, -0,13, 1,88, 0,8, -0,15, 2, 0,01, 0,8, -0,15, 2, 0,9, -0,15, 2,03, 0,01, 0,67, -0,15, 1,91, 0,91, -0,13, 1,88, 0,01, 0,63, -0,15, 1,88, 0,5, -0,16, 1,9, 0,01), (1,319, 0,56, -0,04, 1,08, 0,76, -0,16, 2,03, 0, 0,69, -0,12, 1,68, 0,76, -0,16, 2,03, 0,02, 0,91, -0,1, 1,66, 0,81, -0,12, 1,71, 0,01, 0,81, -0,12, 1,71, 0,98, -0,12, 1,82, 0,01, 0,98, -0,12, 1,82, 0,89, -0,14, 1,95, 0,01, 0,89, -0,14, 1,95, 0,99, -0,14, 1,97, 0,01, 0,75, -0,14, 1,87, 0,98, -0,12, 1,82, 0,01, 0,7, -0,14, 1,84, 0,58, -0,15, 1,87, 0,01), (1,323, 0,57, -0,04, 1,05, 0,85, -0,15, 1,98, 0, 0,75, -0,11, 1,64, 0,85, -0,15, 1,98, 0,02, 0,97, -0,1, 1,6, 0,88, -0,11, 1,66, 0,01, 0,88, -0,11, 1,66, 1,05, -0,11, 1,76, 0,01, 1,05, -0,11, 1,76, 0,97, -0,14, 1,89, 0,01, 0,97, -0,14, 1,89, 1,07, -0,13, 1,9, 0,01, 0,82, -0,13, 1,82, 1,05, -0,11, 1,76, 0,01, 0,77, -0,13, 1,8, 0,65, -0,14, 1,84, 0,01), (1,327, 0,58, -0,04, 1,02, 0,93, -0,14, 1,93, 0, 0,8, -0,1, 1,6, 0,93, -0,14, 1,93, 0,02, 1,02, -0,09, 1,53, 0,93, -0,1, 1,61, 0,01, 0,93, -0,1, 1,61, 1,11, -0,11, 1,69, 0,01, 1,11, -0,11, 1,69, 1,04, -0,13, 1,83, 0,01, 1,04, -0,13, 1,83, 1,15, -0,12, 1,83, 0,01, 0,89, -0,12, 1,77, 1,11, -0,11, 1,69, 0,01, 0,84, -0,12, 1,75, 0,72, -0,13, 1,8, 0,01), (1,331, 0,59, -0,03, 0,99, 1,01, -0,13, 1,87, 0, 0,85, -0,09, 1,55, 1,01, -0,13, 1,87, 0,02, 1,07, -0,09, 1,47, 0,99, -0,09, 1,55, 0,01, 0,99, -0,09, 1,55, 1,17, -0,1, 1,62, 0,01, 1,17, -0,1, 1,62, 1,11, -0,12, 1,76, 0,01, 1,11, -0,12, 1,76, 1,22, -0,12, 1,75, 0,01, 0,96, -0,11, 1,72, 1,17, -0,1, 1,62, 0,01, 0,91, -0,11, 1,7, 0,79, -0,12, 1,76, 0,01), (1,335, 0,6, -0,03, 0,96, 1,09, -0,11, 1,8, 0, 0,91, -0,08, 1,49, 1,09, -0,11, 1,8, 0,02, 1,12, -0,07, 1,39, 1,04, -0,08, 1,48, 0,01, 1,04, -0,08, 1,48, 1,23, -0,08, 1,53, 0,01, 1,23, -0,08, 1,53, 1,19, -0,1, 1,69, 0,01, 1,19, -0,1, 1,69, 1,29, -0,09, 1,67, 0,01, 1,03, -0,09, 1,65, 1,23, -0,08, 1,53, 0,01, 0,98, -0,09, 1,64, 0,87, -0,1, 1,71, 0,01), (1,34, 0,6, -0,02, 0,93, 1,18, -0,08, 1,72, 0, 0,97, -0,05, 1,43, 1,18, -0,08, 1,72, 0,02, 1,16, -0,04, 1,31, 1,1, -0,05, 1,4, 0,01, 1,1, -0,05, 1,4, 1,3, -0,04, 1,44, 0,01, 1,3, -0,04, 1,44, 1,26, -0,06, 1,59, 0,01, 1,26, -0,06, 1,59, 1,36, -0,05, 1,56, 0,01, 1,1, -0,06, 1,58, 1,3, -0,04, 1,44, 0,01, 1,05, -0,07, 1,57, 0,95, -0,08, 1,65, 0,01), (1,344, 0,61, -0,01, 0,9, 1,26, -0,05, 1,63, 0, 1,02, -0,03, 1,36, 1,26, -0,05, 1,63, 0,02, 1,2, -0,01, 1,23, 1,15, -0,02, 1,32, 0,01, 1,15, -0,02, 1,32, 1,35, -0,01, 1,34, 0,01, 1,35, -0,01, 1,34, 1,33, -0,03, 1,5, 0,01, 1,33, -0,03, 1,5, 1,43, -0,02, 1,46, 0,01, 1,17, -0,04, 1,5, 1,35, -0,01, 1,34, 0,01, 1,11, -0,04, 1,5, 1,02, -0,05, 1,58, 0,01), (1,348, 0,61, 0, 0,87, 1,33, -0,02, 1,54, 0, 1,07, -0,01, 1,29, 1,33, -0,02, 1,54, 0,02, 1,24, 0,01, 1,14, 1,19, 0, 1,24, 0,01, 1,19, 0, 1,24, 1,39, 0,01, 1,24, 0,01, 1,39, 0,01, 1,24, 1,39, 0, 1,4, 0,01, 1,39, 0, 1,4, 1,48, 0,01, 1,35, 0,01, 1,23, -0,01, 1,41, 1,39, 0,01, 1,24, 0,01, 1,17, -0,02, 1,42, 1,09, -0,03, 1,51, 0,01), (1,352, 0,61, 0, 0,85, 1,39, 0,01, 1,44, 0, 1,11, 0, 1,22, 1,39, 0,01, 1,44, 0,02, 1,26, 0,03, 1,05, 1,22, 0,02, 1,16, 0,01, 1,22, 0,02, 1,16, 1,42, 0,03, 1,14, 0,01, 1,42, 0,03, 1,14, 1,43, 0,02, 1,3, 0,01, 1,43, 0,02, 1,3, 1,52, 0,03, 1,24, 0,01, 1,28, 0,01, 1,33, 1,42, 0,03, 1,14, 0,01, 1,22, 0, 1,34, 1,15, -0,01, 1,44, 0,01), (1,356, 0,61, 0, 0,82, 1,44, 0,02, 1,34, 0, 1,14, 0,02, 1,15, 1,44, 0,02, 1,34, 0,02, 1,28, 0,04, 0,97, 1,25, 0,03, 1,08, 0,01, 1,25, 0,03, 1,08, 1,44, 0,05, 1,04, 0,01, 1,44, 0,05, 1,04, 1,47, 0,04, 1,2, 0,01, 1,47, 0,04, 1,2, 1,56, 0,05, 1,13, 0,01, 1,32, 0,02, 1,24, 1,44, 0,05, 1,04, 0,01, 1,27, 0,02, 1,25, 1,2, 0,01, 1,36, 0,01), (1,36, 0,62, 0, 0,79, 1,49, 0,04, 1,25, 0, 1,17, 0,02, 1,08, 1,49, 0,04, 1,25, 0,02, 1,29, 0,04, 0,89, 1,27, 0,03, 1, 0,01, 1,27, 0,03, 1, 1,46, 0,05, 0,94, 0,01, 1,46, 0,05, 0,94, 1,5, 0,04, 1,1, 0,01, 1,5, 0,04, 1,1, 1,58, 0,05, 1,03, 0,01, 1,35, 0,03, 1,15, 1,46, 0,05, 0,94, 0,01, 1,3, 0,03, 1,17, 1,24, 0,02, 1,28, 0,01), (1,365, 0,62, 0, 0,77, 1,52, 0,04, 1,15, 0, 1,19, 0,03, 1,01, 1,52, 0,04, 1,15, 0,02, 1,29, 0,04, 0,81, 1,28, 0,03, 0,92, 0,01, 1,28, 0,03, 0,92, 1,47, 0,05, 0,85, 0,01, 1,47, 0,05, 0,85, 1,52, 0,05, 1, 0,01, 1,52, 0,05, 1, 1,6, 0,05, 0,93, 0,01, 1,38, 0,04, 1,07, 1,47, 0,05, 0,85, 0,01, 1,33, 0,03, 1,1, 1,28, 0,03, 1,21, 0,01), (1,371, 0,62, 0, 0,73, 1,55, 0,05, 1,03, 0, 1,21, 0,03, 0,92, 1,55, 0,05, 1,03, 0,02, 1,29, 0,04, 0,71, 1,3, 0,04, 0,82, 0,01, 1,3, 0,04, 0,82, 1,47, 0,05, 0,73, 0,01, 1,47, 0,05, 0,73, 1,54, 0,05, 0,88, 0,01, 1,54, 0,05, 0,88, 1,61, 0,06, 0,79, 0,01, 1,4, 0,04, 0,96, 1,47, 0,05, 0,73, 0,01, 1,36, 0,04, 0,99, 1,32, 0,03, 1,11, 0,01), (1,377, 0,61, 0,01, 0,7, 1,57, 0,06, 0,9, 0, 1,22, 0,04, 0,83, 1,57, 0,06, 0,9, 0,02, 1,28, 0,05, 0,61, 1,3, 0,05, 0,72, 0,01, 1,3, 0,05, 0,72, 1,47, 0,06, 0,61, 0,01, 1,47, 0,06, 0,61, 1,55, 0,06, 0,75, 0,01, 1,55, 0,06, 0,75, 1,6, 0,07, 0,66, 0,01, 1,42, 0,05, 0,85, 1,47, 0,06, 0,61, 0,01, 1,37, 0,04, 0,88, 1,35, 0,04, 1, 0,01), (1,383, 0,61, 0,01, 0,66, 1,58, 0,06, 0,78, 0, 1,22, 0,04, 0,73, 1,58, 0,06, 0,78, 0,02, 1,27, 0,06, 0,51, 1,29, 0,05, 0,62, 0,01, 1,29, 0,05, 0,62, 1,45, 0,07, 0,5, 0,01, 1,45, 0,07, 0,5, 1,54, 0,07, 0,63, 0,01, 1,54, 0,07, 0,63, 1,59, 0,07, 0,54, 0,01, 1,42, 0,05, 0,74, 1,45, 0,07, 0,5, 0,01, 1,38, 0,05, 0,77, 1,37, 0,04, 0,9, 0,01), (1,39, 0,6, 0,02, 0,62, 1,58, 0,07, 0,65, 0, 1,22, 0,05, 0,64, 1,58, 0,07, 0,65, 0,02, 1,24, 0,06, 0,41, 1,28, 0,06, 0,53, 0,01, 1,28, 0,06, 0,53, 1,42, 0,07, 0,39, 0,01, 1,42, 0,07, 0,39, 1,53, 0,07, 0,51, 0,01, 1,53, 0,07, 0,51, 1,57, 0,08, 0,41, 0,01, 1,42, 0,06, 0,63, 1,42, 0,07, 0,39, 0,01, 1,38, 0,05, 0,67, 1,38, 0,05, 0,79, 0,01), (1,394, 0,6, 0, 0,57, 1,58, 0,05, 0,55, 0, 1,22, 0,03, 0,56, 1,58, 0,05, 0,55, 0,02, 1,23, 0,04, 0,33, 1,27, 0,04, 0,44, 0,01, 1,27, 0,04, 0,44, 1,41, 0,05, 0,29, 0,01, 1,41, 0,05, 0,29, 1,52, 0,05, 0,41, 0,01, 1,52, 0,05, 0,41, 1,55, 0,05, 0,31, 0,01, 1,41, 0,04, 0,53, 1,41, 0,05, 0,29, 0,01, 1,38, 0,03, 0,57, 1,38, 0,03, 0,7, 0,01), (1,4, 0,59, 0, 0,54, 1,56, 0,05, 0,44, 0, 1,2, 0,03, 0,48, 1,56, 0,05, 0,44, 0,02, 1,2, 0,04, 0,25, 1,24, 0,04, 0,35, 0,01, 1,24, 0,04, 0,35, 1,37, 0,05, 0,2, 0,01, 1,37, 0,05, 0,2, 1,49, 0,05, 0,3, 0,01, 1,49, 0,05, 0,3, 1,52, 0,06, 0,2, 0,01, 1,4, 0,04, 0,44, 1,37, 0,05, 0,2, 0,01, 1,37, 0,04, 0,48, 1,38, 0,04, 0,6, 0,01), (1,41, 0,57, 0,01, 0,51, 1,54, 0,05, 0,34, 0, 1,18, 0,03, 0,4, 1,54, 0,05, 0,34, 0,02, 1,16, 0,05, 0,17, 1,22, 0,04, 0,27, 0,01, 1,22, 0,04, 0,27, 1,33, 0,06, 0,11, 0,01, 1,33, 0,06, 0,11, 1,46, 0,05, 0,21, 0,01, 1,46, 0,05, 0,21, 1,48, 0,06, 0,11, 0,01, 1,38, 0,04, 0,35, 1,33, 0,06, 0,11, 0,01, 1,35, 0,04, 0,39, 1,37, 0,03, 0,52, 0,01), (1,421, 0,56, 0,02, 0,47, 1,51, 0,05, 0,24, 0, 1,16, 0,04, 0,32, 1,51, 0,05, 0,24, 0,02, 1,12, 0,06, 0,1, 1,18, 0,05, 0,2, 0,01, 1,18, 0,05, 0,2, 1,29, 0,06, 0,03, 0,01, 1,29, 0,06, 0,03, 1,42, 0,06, 0,12, 0,01, 1,42, 0,06, 0,12, 1,44, 0,07, 0,01, 0,01, 1,35, 0,04, 0,26, 1,29, 0,06, 0,03, 0,01, 1,32, 0,04, 0,31, 1,35, 0,03, 0,43, 0,01), (1,431, 0,54, 0,03, 0,44, 1,47, 0,05, 0,14, 0, 1,13, 0,04, 0,25, 1,47, 0,05, 0,14, 0,02, 1,08, 0,07, 0,03, 1,15, 0,06, 0,12, 0,01, 1,15, 0,06, 0,12, 1,24, 0,07, -0,06, 0,01, 1,24, 0,07, -0,06, 1,38, 0,06, 0,03, 0,01, 1,38, 0,06, 0,03, 1,39, 0,08, -0,08, 0,01, 1,31, 0,05, 0,17, 1,24, 0,07, -0,06, 0,01, 1,29, 0,04, 0,22, 1,33, 0,03, 0,34, 0,01), (1,456, 0,51, 0,06, 0,38, 1,44, 0,06, 0,06, 0, 1,1, 0,06, 0,17, 1,44, 0,06, 0,06, 0,02, 1,04, 0,11, -0,05, 1,11, 0,09, 0,04, 0,01, 1,11, 0,09, 0,04, 1,2, 0,11, -0,13, 0,01, 1,2, 0,11, -0,13, 1,34, 0,09, -0,06, 0,01, 1,34, 0,09, -0,06, 1,35, 0,11, -0,16, 0,01, 1,28, 0,07, 0,09, 1,2, 0,11, -0,13, 0,01, 1,26, 0,06, 0,14, 1,3, 0,03, 0,25, 0,01), (1,481, 0,54, 0,11, 0,37, 1,48, 0,12, 0,11, 0, 1,13, 0,12, 0,2, 1,48, 0,12, 0,11, 0,02, 1,09, 0,17, -0,01, 1,15, 0,15, 0,08, 0,01, 1,15, 0,15, 0,08, 1,26, 0,18, -0,09, 0,01, 1,26, 0,18, -0,09, 1,39, 0,16, -0,01, 0,01, 1,39, 0,16, -0,01, 1,4, 0,18, -0,11, 0,01, 1,32, 0,13, 0,13, 1,26, 0,18, -0,09, 0,01, 1,3, 0,11, 0,18, 1,33, 0,08, 0,3, 0,01), (1,5, 0,58, 0,13, 0,35, 1,54, 0,16, 0,18, 0, 1,19, 0,15, 0,24, 1,54, 0,16, 0,18, 0,02, 1,17, 0,2, 0,02, 1,22, 0,18, 0,12, 0,01, 1,22, 0,18, 0,12, 1,34, 0,22, -0,04, 0,01, 1,34, 0,22, -0,04, 1,47, 0,19, 0,06, 0,01, 1,47, 0,19, 0,06, 1,48, 0,22, -0,05, 0,01, 1,38, 0,16, 0,19, 1,34, 0,22, -0,04, 0,01, 1,35, 0,15, 0,23, 1,37, 0,12, 0,35, 0,01), (1,521, 0,6, 0,12, 0,38, 1,57, 0,12, 0,27, 0, 1,21, 0,12, 0,31, 1,57, 0,12, 0,27, 0,02, 1,21, 0,18, 0,08, 1,26, 0,15, 0,19, 0,01, 1,26, 0,15, 0,19, 1,38, 0,19, 0,04, 0,01, 1,38, 0,19, 0,04, 1,5, 0,16, 0,14, 0,01, 1,5, 0,16, 0,14, 1,53, 0,18, 0,04, 0,01, 1,41, 0,13, 0,27, 1,38, 0,19, 0,04, 0,01, 1,38, 0,12, 0,31, 1,39, 0,09, 0,43, 0,01), (1,54, 0,62, 0,11, 0,4, 1,59, 0,09, 0,36, 0, 1,24, 0,1, 0,37, 1,59, 0,09, 0,36, 0,02, 1,25, 0,16, 0,15, 1,29, 0,13, 0,25, 0,01, 1,29, 0,13, 0,25, 1,42, 0,16, 0,11, 0,01, 1,42, 0,16, 0,11, 1,54, 0,13, 0,22, 0,01, 1,54, 0,13, 0,22, 1,57, 0,15, 0,13, 0,01, 1,43, 0,1, 0,34, 1,42, 0,16, 0,11, 0,01, 1,4, 0,09, 0,38, 1,4, 0,06, 0,51, 0,01), (1,558, 0,63, 0,11, 0,43, 1,61, 0,06, 0,46, 0, 1,25, 0,08, 0,45, 1,61, 0,06, 0,46, 0,02, 1,28, 0,14, 0,23, 1,31, 0,11, 0,33, 0,01, 1,31, 0,11, 0,33, 1,46, 0,14, 0,2, 0,01, 1,46, 0,14, 0,2, 1,57, 0,1, 0,32, 0,01, 1,57, 0,1, 0,32, 1,61, 0,12, 0,23, 0,01, 1,45, 0,07, 0,43, 1,46, 0,14, 0,2, 0,01, 1,41, 0,07, 0,47, 1,41, 0,03, 0,59, 0,01), (1,575, 0,65, 0,1, 0,46, 1,62, 0,04, 0,56, 0, 1,27, 0,06, 0,52, 1,62, 0,04, 0,56, 0,02, 1,31, 0,12, 0,3, 1,33, 0,09, 0,41, 0,01, 1,33, 0,09, 0,41, 1,49, 0,12, 0,29, 0,01, 1,49, 0,12, 0,29, 1,59, 0,08, 0,42, 0,01, 1,59, 0,08, 0,42, 1,63, 0,1, 0,33, 0,01, 1,47, 0,05, 0,52, 1,49, 0,12, 0,29, 0,01, 1,42, 0,05, 0,56, 1,41, 0,01, 0,68, 0,01), (1,592, 0,67, 0,1, 0,49, 1,63, 0,02, 0,67, 0, 1,27, 0,05, 0,6, 1,63, 0,02, 0,67, 0,02, 1,34, 0,11, 0,39, 1,35, 0,07, 0,5, 0,01, 1,35, 0,07, 0,5, 1,52, 0,1, 0,39, 0,01, 1,52, 0,1, 0,39, 1,6, 0,06, 0,52, 0,01, 1,6, 0,06, 0,52, 1,66, 0,08, 0,44, 0,01, 1,47, 0,04, 0,62, 1,52, 0,1, 0,39, 0,01, 1,43, 0,03, 0,65, 1,4, 0, 0,77, 0,01), (1,606, 0,68, 0,09, 0,52, 1,62, 0, 0,76, 0, 1,28, 0,03, 0,67, 1,62, 0, 0,76, 0,02, 1,36, 0,09, 0,46, 1,36, 0,06, 0,58, 0,01, 1,36, 0,06, 0,58, 1,54, 0,08, 0,48, 0,01, 1,54, 0,08, 0,48, 1,61, 0,04, 0,62, 0,01, 1,61, 0,04, 0,62, 1,67, 0,07, 0,54, 0,01, 1,47, 0,02, 0,7, 1,54, 0,08, 0,48, 0,01, 1,43, 0,01, 0,73, 1,4, -0,02, 0,85, 0,01), (1,621, 0,69, 0,09, 0,55, 1,62, -0,01, 0,86, 0, 1,28, 0,02, 0,75, 1,62, -0,01, 0,86, 0,02, 1,37, 0,08, 0,55, 1,37, 0,05, 0,66, 0,01, 1,37, 0,05, 0,66, 1,55, 0,07, 0,58, 0,01, 1,55, 0,07, 0,58, 1,61, 0,03, 0,72, 0,01, 1,61, 0,03, 0,72, 1,68, 0,05, 0,64, 0,01, 1,47, 0,01, 0,79, 1,55, 0,07, 0,58, 0,01, 1,42, 0, 0,82, 1,38, -0,03, 0,93, 0,01), (1,635, 0,7, 0,08, 0,58, 1,6, -0,03, 0,96, 0, 1,27, 0,01, 0,82, 1,6, -0,03, 0,96, 0,02, 1,38, 0,07, 0,63, 1,37, 0,04, 0,74, 0,01, 1,37, 0,04, 0,74, 1,56, 0,06, 0,67, 0,01, 1,56, 0,06, 0,67, 1,61, 0,02, 0,82, 0,01, 1,61, 0,02, 0,82, 1,68, 0,04, 0,75, 0,01, 1,46, 0, 0,88, 1,56, 0,06, 0,67, 0,01, 1,41, -0,01, 0,9, 1,36, -0,04, 1,01, 0,01), (1,65, 0,71, 0,08, 0,61, 1,58, -0,04, 1,06, 0, 1,26, 0, 0,9, 1,58, -0,04, 1,06, 0,02, 1,38, 0,06, 0,71, 1,36, 0,03, 0,82, 0,01, 1,36, 0,03, 0,82, 1,56, 0,05, 0,77, 0,01, 1,56, 0,05, 0,77, 1,59, 0, 0,92, 0,01, 1,59, 0, 0,92, 1,67, 0,03, 0,86, 0,01, 1,44, -0,02, 0,97, 1,56, 0,05, 0,77, 0,01, 1,39, -0,02, 0,99, 1,33, -0,06, 1,1, 0,01), (1,665, 0,72, 0,07, 0,65, 1,54, -0,05, 1,16, 0, 1,24, -0,01, 0,97, 1,54, -0,05, 1,16, 0,02, 1,38, 0,05, 0,8, 1,35, 0,02, 0,91, 0,01, 1,35, 0,02, 0,91, 1,55, 0,04, 0,87, 0,01, 1,55, 0,04, 0,87, 1,57, -0,01, 1,02, 0,01, 1,57, -0,01, 1,02, 1,66, 0,01, 0,96, 0,01, 1,42, -0,03, 1,06, 1,55, 0,04, 0,87, 0,01, 1,37, -0,03, 1,08, 1,3, -0,07, 1,18, 0,01), (1,679, 0,73, 0,07, 0,68, 1,51, -0,07, 1,26, 0, 1,22, -0,02, 1,05, 1,51, -0,07, 1,26, 0,02, 1,37, 0,04, 0,88, 1,34, 0,01, 0,99, 0,01, 1,34, 0,01, 0,99, 1,53, 0,03, 0,97, 0,01, 1,53, 0,03, 0,97, 1,55, -0,02, 1,12, 0,01, 1,55, -0,02, 1,12, 1,64, 0, 1,07, 0,01, 1,39, -0,04, 1,15, 1,53, 0,03, 0,97, 0,01, 1,34, -0,04, 1,16, 1,26, -0,08, 1,25, 0,01), (1,694, 0,73, 0,06, 0,72, 1,46, -0,08, 1,35, 0, 1,19, -0,03, 1,12, 1,46, -0,08, 1,35, 0,02, 1,36, 0,03, 0,97, 1,31, 0, 1,07, 0,01, 1,31, 0, 1,07, 1,51, 0,02, 1,06, 0,01, 1,51, 0,02, 1,06, 1,52, -0,03, 1,22, 0,01, 1,52, -0,03, 1,22, 1,61, -0,01, 1,17, 0,01, 1,36, -0,05, 1,23, 1,51, 0,02, 1,06, 0,01, 1,3, -0,06, 1,24, 1,22, -0,09, 1,32, 0,01), (1,708, 0,73, 0,05, 0,75, 1,41, -0,09, 1,44, 0, 1,16, -0,04, 1,18, 1,41, -0,09, 1,44, 0,02, 1,34, 0,02, 1,05, 1,29, -0,01, 1,14, 0,01, 1,29, -0,01, 1,14, 1,49, 0,01, 1,15, 0,01, 1,49, 0,01, 1,15, 1,48, -0,04, 1,31, 0,01, 1,48, -0,04, 1,31, 1,57, -0,02, 1,27, 0,01, 1,32, -0,06, 1,31, 1,49, 0,01, 1,15, 0,01, 1,26, -0,07, 1,31, 1,17, -0,1, 1,39, 0,01), (1,723, 0,73, 0,05, 0,78, 1,36, -0,1, 1,52, 0, 1,13, -0,05, 1,25, 1,36, -0,1, 1,52, 0,02, 1,32, 0,01, 1,13, 1,26, -0,02, 1,22, 0,01, 1,26, -0,02, 1,22, 1,45, 0, 1,24, 0,01, 1,45, 0, 1,24, 1,43, -0,05, 1,4, 0,01, 1,43, -0,05, 1,4, 1,53, -0,03, 1,36, 0,01, 1,27, -0,07, 1,39, 1,45, 0, 1,24, 0,01, 1,22, -0,08, 1,38, 1,12, -0,11, 1,46, 0,01), (1,742, 0,73, 0,02, 0,79, 1,29, -0,13, 1,59, 0, 1,09, -0,07, 1,29, 1,29, -0,13, 1,59, 0,02, 1,28, -0,01, 1,19, 1,22, -0,05, 1,28, 0,01, 1,22, -0,05, 1,28, 1,41, -0,03, 1,32, 0,01, 1,41, -0,03, 1,32, 1,38, -0,08, 1,47, 0,01, 1,38, -0,08, 1,47, 1,48, -0,06, 1,45, 0,01, 1,22, -0,1, 1,44, 1,41, -0,03, 1,32, 0,01, 1,16, -0,1, 1,44, 1,06, -0,14, 1,5, 0,01), (1,756, 0,73, 0,02, 0,83, 1,23, -0,13, 1,66, 0, 1,05, -0,08, 1,36, 1,23, -0,13, 1,66, 0,02, 1,25, -0,02, 1,27, 1,18, -0,05, 1,35, 0,01, 1,18, -0,05, 1,35, 1,37, -0,04, 1,4, 0,01, 1,37, -0,04, 1,4, 1,32, -0,09, 1,55, 0,01, 1,32, -0,09, 1,55, 1,43, -0,06, 1,53, 0,01, 1,17, -0,1, 1,51, 1,37, -0,04, 1,4, 0,01, 1,11, -0,11, 1,5, 1,01, -0,14, 1,56, 0,01), (1,771, 0,72, 0,01, 0,87, 1,17, -0,14, 1,73, 0, 1, -0,08, 1,41, 1,17, -0,14, 1,73, 0,02, 1,21, -0,02, 1,34, 1,13, -0,06, 1,41, 0,01, 1,13, -0,06, 1,41, 1,32, -0,04, 1,48, 0,01, 1,32, -0,04, 1,48, 1,27, -0,09, 1,63, 0,01, 1,27, -0,09, 1,63, 1,37, -0,07, 1,62, 0,01, 1,11, -0,11, 1,58, 1,32, -0,04, 1,48, 0,01, 1,06, -0,11, 1,56, 0,95, -0,15, 1,62, 0,01), (1,787, 0,71, 0,01, 0,91, 1,09, -0,14, 1,8, 0, 0,95, -0,09, 1,48, 1,09, -0,14, 1,8, 0,02, 1,17, -0,03, 1,41, 1,08, -0,06, 1,48, 0,01, 1,08, -0,06, 1,48, 1,26, -0,04, 1,57, 0,01, 1,26, -0,04, 1,57, 1,2, -0,1, 1,71, 0,01, 1,2, -0,1, 1,71, 1,3, -0,07, 1,71, 0,01, 1,05, -0,11, 1,65, 1,26, -0,04, 1,57, 0,01, 1, -0,12, 1,63, 0,89, -0,15, 1,67, 0,01), (1,804, 0,7, 0, 0,95, 1,02, -0,15, 1,87, 0, 0,9, -0,09, 1,53, 1,02, -0,15, 1,87, 0,02, 1,12, -0,03, 1,49, 1,03, -0,07, 1,55, 0,01, 1,03, -0,07, 1,55, 1,2, -0,05, 1,65, 0,01, 1,2, -0,05, 1,65, 1,13, -0,1, 1,78, 0,01, 1,13, -0,1, 1,78, 1,23, -0,08, 1,79, 0,01, 0,98, -0,12, 1,71, 1,2, -0,05, 1,65, 0,01, 0,93, -0,12, 1,69, 0,82, -0,16, 1,72, 0,01), (1,821, 0,68, 0, 0,99, 0,94, -0,16, 1,93, 0, 0,84, -0,1, 1,58, 0,94, -0,16, 1,93, 0,02, 1,06, -0,04, 1,55, 0,97, -0,07, 1,61, 0,01, 0,97, -0,07, 1,61, 1,14, -0,05, 1,72, 0,01, 1,14, -0,05, 1,72, 1,05, -0,11, 1,85, 0,01, 1,05, -0,11, 1,85, 1,16, -0,08, 1,86, 0,01, 0,91, -0,12, 1,77, 1,14, -0,05, 1,72, 0,01, 0,87, -0,13, 1,74, 0,75, -0,17, 1,77, 0,01), (1,837, 0,67, -0,01, 1,03, 0,86, -0,16, 1,98, 0, 0,79, -0,1, 1,63, 0,86, -0,16, 1,98, 0,02, 1,01, -0,04, 1,62, 0,91, -0,08, 1,67, 0,01, 0,91, -0,08, 1,67, 1,07, -0,06, 1,78, 0,01, 1,07, -0,06, 1,78, 0,98, -0,11, 1,91, 0,01, 0,98, -0,11, 1,91, 1,08, -0,09, 1,93, 0,01, 0,85, -0,13, 1,82, 1,07, -0,06, 1,78, 0,01, 0,8, -0,14, 1,79, 0,68, -0,17, 1,81, 0,01), (1,856, 0,64, -0,01, 1,07, 0,77, -0,17, 2,03, 0, 0,73, -0,11, 1,68, 0,77, -0,17, 2,03, 0,02, 0,95, -0,05, 1,68, 0,85, -0,08, 1,72, 0,01, 0,85, -0,08, 1,72, 1, -0,06, 1,85, 0,01, 1, -0,06, 1,85, 0,9, -0,12, 1,97, 0,01, 0,9, -0,12, 1,97, 1, -0,09, 1,99, 0,01, 0,77, -0,13, 1,87, 1, -0,06, 1,85, 0,01, 0,73, -0,14, 1,84, 0,61, -0,18, 1,85, 0,01), (1,873, 0,62, -0,02, 1,11, 0,7, -0,17, 2,07, 0, 0,67, -0,11, 1,72, 0,7, -0,17, 2,07, 0,02, 0,89, -0,05, 1,73, 0,79, -0,09, 1,77, 0,01, 0,79, -0,09, 1,77, 0,93, -0,07, 1,91, 0,01, 0,93, -0,07, 1,91, 0,83, -0,12, 2,01, 0,01, 0,83, -0,12, 2,01, 0,92, -0,1, 2,05, 0,01, 0,7, -0,14, 1,91, 0,93, -0,07, 1,91, 0,01, 0,66, -0,14, 1,88, 0,54, -0,18, 1,88, 0,01), (1,892, 0,6, -0,02, 1,14, 0,61, -0,17, 2,11, 0, 0,61, -0,12, 1,76, 0,61, -0,17, 2,11, 0,02, 0,83, -0,05, 1,78, 0,72, -0,09, 1,81, 0,01, 0,72, -0,09, 1,81, 0,86, -0,07, 1,96, 0,01, 0,86, -0,07, 1,96, 0,74, -0,12, 2,06, 0,01, 0,74, -0,12, 2,06, 0,84, -0,1, 2,1, 0,01, 0,63, -0,14, 1,95, 0,86, -0,07, 1,96, 0,01, 0,59, -0,15, 1,91, 0,47, -0,19, 1,91, 0,01), (1,912, 0,57, -0,03, 1,18, 0,52, -0,18, 2,15, 0, 0,54, -0,12, 1,79, 0,52, -0,18, 2,15, 0,02, 0,76, -0,06, 1,83, 0,65, -0,1, 1,86, 0,01, 0,65, -0,1, 1,86, 0,78, -0,08, 2,01, 0,01, 0,78, -0,08, 2,01, 0,66, -0,13, 2,11, 0,01, 0,66, -0,13, 2,11, 0,75, -0,1, 2,15, 0,01, 0,55, -0,15, 1,99, 0,78, -0,08, 2,01, 0,01, 0,51, -0,15, 1,95, 0,39, -0,19, 1,94, 0,01), (1,935, 0,54, -0,04, 1,22, 0,43, -0,18, 2,18, 0, 0,47, -0,13, 1,83, 0,43, -0,18, 2,18, 0,02, 0,69, -0,06, 1,88, 0,58, -0,1, 1,9, 0,01, 0,58, -0,1, 1,9, 0,69, -0,08, 2,06, 0,01, 0,69, -0,08, 2,06, 0,57, -0,13, 2,15, 0,01, 0,57, -0,13, 2,15, 0,66, -0,11, 2,2, 0,01, 0,47, -0,15, 2,03, 0,69, -0,08, 2,06, 0,01, 0,43, -0,16, 1,99, 0,32, -0,19, 1,97, 0,01), (1,962, 0,5, -0,05, 1,26, 0,33, -0,18, 2,22, 0, 0,39, -0,13, 1,86, 0,33, -0,18, 2,22, 0,02, 0,61, -0,07, 1,93, 0,5, -0,11, 1,94, 0,01, 0,5, -0,11, 1,94, 0,61, -0,09, 2,11, 0,01, 0,61, -0,09, 2,11, 0,47, -0,13, 2,19, 0,01, 0,47, -0,13, 2,19, 0,56, -0,11, 2,25, 0,01, 0,38, -0,15, 2,06, 0,61, -0,09, 2,11, 0,01, 0,35, -0,16, 2,02, 0,23, -0,2, 1,99, 0,01), (1,994, 0,46, -0,07, 1,29, 0,24, -0,18, 2,24, 0, 0,32, -0,14, 1,89, 0,24, -0,18, 2,24, 0,02, 0,53, -0,08, 1,97, 0,42, -0,12, 1,98, 0,01, 0,42, -0,12, 1,98, 0,51, -0,09, 2,15, 0,01, 0,51, -0,09, 2,15, 0,38, -0,14, 2,23, 0,01, 0,38, -0,14, 2,23, 0,46, -0,12, 2,29, 0,01, 0,29, -0,16, 2,09, 0,51, -0,09, 2,15, 0,01, 0,26, -0,17, 2,05, 0,15, -0,2, 2,02, 0,01), (2,029, 0,41, -0,09, 1,33, 0,14, -0,18, 2,26, 0, 0,24, -0,15, 1,92, 0,14, -0,18, 2,26, 0,02, 0,45, -0,09, 2, 0,34, -0,12, 2,01, 0,01, 0,34, -0,12, 2,01, 0,42, -0,1, 2,18, 0,01, 0,42, -0,1, 2,18, 0,28, -0,14, 2,25, 0,01, 0,28, -0,14, 2,25, 0,37, -0,12, 2,32, 0,01, 0,2, -0,16, 2,11, 0,42, -0,1, 2,18, 0,01, 0,18, -0,17, 2,07, 0,06, -0,2, 2,03, 0,01), (2,081, 0,37, -0,12, 1,35, 0,05, -0,18, 2,27, 0, 0,16, -0,16, 1,93, 0,05, -0,18, 2,27, 0,02, 0,37, -0,11, 2,03, 0,26, -0,14, 2,02, 0,01, 0,26, -0,14, 2,02, 0,34, -0,12, 2,21, 0,01, 0,34, -0,12, 2,21, 0,19, -0,15, 2,27, 0,01, 0,19, -0,15, 2,27, 0,27, -0,13, 2,33, 0,01, 0,12, -0,17, 2,13, 0,34, -0,12, 2,21, 0,01, 0,09, -0,17, 2,08, -0,02, -0,2, 2,04, 0,01); s 2,2 | bahn (0, 0,26, -0,24, 1,25, 0,18, -0,3, 2,23, 0, 0,21, -0,28, 1,87, 0,18, -0,3, 2,23, 0,02, 0,44, -0,32, 1,91, 0,33, -0,3, 1,93, 0,01, 0,33, -0,3, 1,93, 0,45, -0,33, 2,09, 0,01, 0,45, -0,33, 2,09, 0,33, -0,32, 2,19, 0,01, 0,33, -0,32, 2,19, 0,42, -0,33, 2,23, 0,01, 0,22, -0,29, 2,07, 0,45, -0,33, 2,09, 0,01, 0,18, -0,28, 2,03, 0,06, -0,26, 2,02, 0,01), (0,081, 0,23, -0,27, 1,25, 0,11, -0,34, 2,22, 0, 0,15, -0,31, 1,86, 0,11, -0,34, 2,22, 0,02, 0,37, -0,36, 1,9, 0,26, -0,34, 1,93, 0,01, 0,26, -0,34, 1,93, 0,38, -0,38, 2,08, 0,01, 0,38, -0,38, 2,08, 0,25, -0,36, 2,18, 0,01, 0,25, -0,36, 2,18, 0,34, -0,39, 2,22, 0,01, 0,15, -0,33, 2,06, 0,38, -0,38, 2,08, 0,01, 0,11, -0,32, 2,02, -0,01, -0,29, 2, 0,01), (0,123, 0,22, -0,31, 1,2, 0,04, -0,39, 2,16, 0, 0,11, -0,36, 1,81, 0,04, -0,39, 2,16, 0,02, 0,33, -0,41, 1,86, 0,21, -0,39, 1,88, 0,01, 0,21, -0,39, 1,88, 0,32, -0,43, 2,05, 0,01, 0,32, -0,43, 2,05, 0,19, -0,42, 2,13, 0,01, 0,19, -0,42, 2,13, 0,28, -0,44, 2,18, 0,01, 0,09, -0,38, 2,01, 0,32, -0,43, 2,05, 0,01, 0,06, -0,37, 1,97, -0,06, -0,34, 1,95, 0,01), (0,167, 0,2, -0,33, 1,19, -0,02, -0,43, 2,14, 0, 0,06, -0,39, 1,79, -0,02, -0,43, 2,14, 0,02, 0,27, -0,46, 1,85, 0,16, -0,43, 1,86, 0,01, 0,16, -0,43, 1,86, 0,26, -0,49, 2,03, 0,01, 0,26, -0,49, 2,03, 0,12, -0,46, 2,11, 0,01, 0,12, -0,46, 2,11, 0,2, -0,5, 2,16, 0,01, 0,03, -0,42, 1,98, 0,26, -0,49, 2,03, 0,01, 0, -0,4, 1,94, -0,11, -0,36, 1,92, 0,01), (0,208, 0,17, -0,35, 1,17, -0,06, -0,49, 2,11, 0, 0,03, -0,44, 1,76, -0,06, -0,49, 2,11, 0,02, 0,23, -0,54, 1,82, 0,12, -0,5, 1,84, 0,01, 0,12, -0,5, 1,84, 0,21, -0,58, 2, 0,01, 0,21, -0,58, 2, 0,08, -0,54, 2,08, 0,01, 0,08, -0,54, 2,08, 0,16, -0,59, 2,13, 0,01, 0, -0,47, 1,96, 0,21, -0,58, 2, 0,01, -0,03, -0,45, 1,92, -0,14, -0,4, 1,9, 0,01), (0,227, 0,15, -0,37, 1,15, -0,1, -0,55, 2,08, 0, 0, -0,48, 1,74, -0,1, -0,55, 2,08, 0,02, 0,18, -0,61, 1,79, 0,08, -0,56, 1,81, 0,01, 0,08, -0,56, 1,81, 0,16, -0,66, 1,96, 0,01, 0,16, -0,66, 1,96, 0,04, -0,61, 2,05, 0,01, 0,04, -0,61, 2,05, 0,11, -0,67, 2,1, 0,01, -0,04, -0,53, 1,93, 0,16, -0,66, 1,96, 0,01, -0,06, -0,5, 1,89, -0,17, -0,44, 1,88, 0,01), (0,252, 0,13, -0,39, 1,14, -0,14, -0,6, 2,06, 0, -0,04, -0,52, 1,72, -0,14, -0,6, 2,06, 0,02, 0,13, -0,67, 1,76, 0,03, -0,61, 1,78, 0,01, 0,03, -0,61, 1,78, 0,1, -0,73, 1,93, 0,01, 0,1, -0,73, 1,93, -0,02, -0,68, 2,02, 0,01, -0,02, -0,68, 2,02, 0,05, -0,75, 2,06, 0,01, -0,08, -0,58, 1,91, 0,1, -0,73, 1,93, 0,01, -0,1, -0,55, 1,87, -0,2, -0,47, 1,86, 0,01), (0,273, 0,1, -0,4, 1,14, -0,21, -0,64, 2,04, 0, -0,09, -0,55, 1,71, -0,21, -0,64, 2,04, 0,02, 0,06, -0,72, 1,74, -0,03, -0,65, 1,76, 0,01, -0,03, -0,65, 1,76, 0,03, -0,79, 1,9, 0,01, 0,03, -0,79, 1,9, -0,09, -0,73, 2, 0,01, -0,09, -0,73, 2, -0,03, -0,81, 2,03, 0,01, -0,14, -0,62, 1,89, 0,03, -0,79, 1,9, 0,01, -0,16, -0,58, 1,86, -0,25, -0,49, 1,85, 0,01), (0,285, 0,07, -0,42, 1,14, -0,28, -0,67, 2,02, 0, -0,15, -0,57, 1,7, -0,28, -0,67, 2,02, 0,02, -0,01, -0,76, 1,72, -0,1, -0,68, 1,75, 0,01, -0,1, -0,68, 1,75, -0,06, -0,83, 1,88, 0,01, -0,06, -0,83, 1,88, -0,18, -0,76, 1,97, 0,01, -0,18, -0,76, 1,97, -0,13, -0,85, 2,01, 0,01, -0,21, -0,64, 1,87, -0,06, -0,83, 1,88, 0,01, -0,22, -0,6, 1,84, -0,3, -0,5, 1,84, 0,01), (0,298, 0,04, -0,43, 1,14, -0,37, -0,68, 1,99, 0, -0,22, -0,59, 1,68, -0,37, -0,68, 1,99, 0,02, -0,1, -0,78, 1,7, -0,17, -0,7, 1,73, 0,01, -0,17, -0,7, 1,73, -0,16, -0,86, 1,86, 0,01, -0,16, -0,86, 1,86, -0,27, -0,78, 1,95, 0,01, -0,27, -0,78, 1,95, -0,23, -0,88, 1,98, 0,01, -0,29, -0,66, 1,85, -0,16, -0,86, 1,86, 0,01, -0,3, -0,61, 1,82, -0,36, -0,51, 1,82, 0,01), (0,317, 0,01, -0,43, 1,15, -0,45, -0,67, 1,98, 0, -0,28, -0,58, 1,67, -0,45, -0,67, 1,98, 0,02, -0,18, -0,79, 1,69, -0,25, -0,7, 1,72, 0,01, -0,25, -0,7, 1,72, -0,25, -0,86, 1,85, 0,01, -0,25, -0,86, 1,85, -0,36, -0,78, 1,94, 0,01, -0,36, -0,78, 1,94, -0,33, -0,87, 1,97, 0,01, -0,37, -0,64, 1,84, -0,25, -0,86, 1,85, 0,01, -0,37, -0,6, 1,81, -0,43, -0,49, 1,81, 0,01), (0,335, -0,02, -0,44, 1,16, -0,55, -0,63, 1,96, 0, -0,35, -0,56, 1,67, -0,55, -0,63, 1,96, 0,02, -0,27, -0,77, 1,69, -0,33, -0,68, 1,72, 0,01, -0,33, -0,68, 1,72, -0,36, -0,83, 1,84, 0,01, -0,36, -0,83, 1,84, -0,46, -0,75, 1,93, 0,01, -0,46, -0,75, 1,93, -0,44, -0,84, 1,96, 0,01, -0,45, -0,61, 1,83, -0,36, -0,83, 1,84, 0,01, -0,45, -0,57, 1,8, -0,5, -0,46, 1,8, 0,01), (0,344, -0,04, -0,44, 1,18, -0,62, -0,57, 1,96, 0, -0,41, -0,52, 1,67, -0,62, -0,57, 1,96, 0,02, -0,35, -0,74, 1,7, -0,4, -0,64, 1,72, 0,01, -0,4, -0,64, 1,72, -0,44, -0,79, 1,85, 0,01, -0,44, -0,79, 1,85, -0,55, -0,69, 1,92, 0,01, -0,55, -0,69, 1,92, -0,54, -0,79, 1,96, 0,01, -0,52, -0,57, 1,83, -0,44, -0,79, 1,85, 0,01, -0,51, -0,52, 1,8, -0,55, -0,41, 1,79, 0,01), (0,352, -0,06, -0,41, 1,22, -0,69, -0,47, 1,97, 0, -0,46, -0,45, 1,69, -0,69, -0,47, 1,97, 0,02, -0,41, -0,67, 1,74, -0,46, -0,57, 1,75, 0,01, -0,46, -0,57, 1,75, -0,52, -0,71, 1,88, 0,01, -0,52, -0,71, 1,88, -0,62, -0,6, 1,95, 0,01, -0,62, -0,6, 1,95, -0,62, -0,7, 1,99, 0,01, -0,58, -0,48, 1,85, -0,52, -0,71, 1,88, 0,01, -0,57, -0,44, 1,81, -0,6, -0,32, 1,8, 0,01), (0,36, -0,08, -0,4, 1,24, -0,75, -0,39, 1,95, 0, -0,5, -0,4, 1,69, -0,75, -0,39, 1,95, 0,02, -0,48, -0,62, 1,74, -0,52, -0,51, 1,75, 0,01, -0,52, -0,51, 1,75, -0,59, -0,65, 1,88, 0,01, -0,59, -0,65, 1,88, -0,69, -0,53, 1,94, 0,01, -0,69, -0,53, 1,94, -0,7, -0,63, 1,98, 0,01, -0,64, -0,41, 1,84, -0,59, -0,65, 1,88, 0,01, -0,62, -0,38, 1,8, -0,64, -0,25, 1,78, 0,01), (0,369, -0,1, -0,39, 1,25, -0,8, -0,32, 1,94, 0, -0,54, -0,35, 1,68, -0,8, -0,32, 1,94, 0,02, -0,53, -0,57, 1,75, -0,57, -0,46, 1,75, 0,01, -0,57, -0,46, 1,75, -0,65, -0,58, 1,88, 0,01, -0,65, -0,58, 1,88, -0,74, -0,46, 1,93, 0,01, -0,74, -0,46, 1,93, -0,76, -0,55, 1,98, 0,01, -0,68, -0,35, 1,83, -0,65, -0,58, 1,88, 0,01, -0,66, -0,31, 1,79, -0,67, -0,19, 1,77, 0,01), (0,383, -0,12, -0,38, 1,27, -0,84, -0,22, 1,92, 0, -0,57, -0,28, 1,68, -0,84, -0,22, 1,92, 0,02, -0,58, -0,5, 1,76, -0,61, -0,38, 1,75, 0,01, -0,61, -0,38, 1,75, -0,71, -0,49, 1,89, 0,01, -0,71, -0,49, 1,89, -0,79, -0,36, 1,92, 0,01, -0,79, -0,36, 1,92, -0,81, -0,45, 1,98, 0,01, -0,72, -0,26, 1,82, -0,71, -0,49, 1,89, 0,01, -0,69, -0,23, 1,78, -0,7, -0,11, 1,75, 0,01), (0,398, -0,14, -0,37, 1,29, -0,86, -0,12, 1,9, 0, -0,6, -0,21, 1,68, -0,86, -0,12, 1,9, 0,02, -0,62, -0,42, 1,77, -0,64, -0,31, 1,75, 0,01, -0,64, -0,31, 1,75, -0,75, -0,4, 1,89, 0,01, -0,75, -0,4, 1,89, -0,83, -0,26, 1,91, 0,01, -0,83, -0,26, 1,91, -0,86, -0,35, 1,97, 0,01, -0,75, -0,18, 1,81, -0,75, -0,4, 1,89, 0,01, -0,72, -0,15, 1,77, -0,71, -0,03, 1,73, 0,01), (0,406, -0,15, -0,35, 1,31, -0,88, -0,01, 1,88, 0, -0,61, -0,14, 1,67, -0,88, -0,01, 1,88, 0,02, -0,64, -0,34, 1,78, -0,66, -0,23, 1,75, 0,01, -0,66, -0,23, 1,75, -0,78, -0,3, 1,9, 0,01, -0,78, -0,3, 1,9, -0,85, -0,16, 1,91, 0,01, -0,85, -0,16, 1,91, -0,88, -0,23, 1,97, 0,01, -0,76, -0,09, 1,79, -0,78, -0,3, 1,9, 0,01, -0,73, -0,06, 1,76, -0,72, 0,05, 1,7, 0,01), (0,415, -0,17, -0,33, 1,34, -0,88, 0,11, 1,85, 0, -0,62, -0,06, 1,66, -0,88, 0,11, 1,85, 0,02, -0,66, -0,24, 1,79, -0,67, -0,13, 1,75, 0,01, -0,67, -0,13, 1,75, -0,8, -0,19, 1,9, 0,01, -0,8, -0,19, 1,9, -0,86, -0,04, 1,89, 0,01, -0,86, -0,04, 1,89, -0,9, -0,1, 1,97, 0,01, -0,76, 0,02, 1,78, -0,8, -0,19, 1,9, 0,01, -0,73, 0,03, 1,74, -0,71, 0,14, 1,67, 0,01), (0,423, -0,18, -0,31, 1,36, -0,87, 0,22, 1,81, 0, -0,62, 0,03, 1,65, -0,87, 0,22, 1,81, 0,02, -0,68, -0,14, 1,79, -0,68, -0,04, 1,74, 0,01, -0,68, -0,04, 1,74, -0,81, -0,07, 1,89, 0,01, -0,81, -0,07, 1,89, -0,86, 0,08, 1,87, 0,01, -0,86, 0,08, 1,87, -0,91, 0,03, 1,95, 0,01, -0,76, 0,12, 1,75, -0,81, -0,07, 1,89, 0,01, -0,73, 0,13, 1,71, -0,7, 0,23, 1,63, 0,01), (0,431, -0,2, -0,29, 1,38, -0,85, 0,33, 1,76, 0, -0,61, 0,1, 1,62, -0,85, 0,33, 1,76, 0,02, -0,69, -0,04, 1,78, -0,68, 0,05, 1,72, 0,01, -0,68, 0,05, 1,72, -0,81, 0,05, 1,87, 0,01, -0,81, 0,05, 1,87, -0,85, 0,2, 1,84, 0,01, -0,85, 0,2, 1,84, -0,91, 0,15, 1,92, 0,01, -0,75, 0,21, 1,71, -0,81, 0,05, 1,87, 0,01, -0,72, 0,22, 1,67, -0,68, 0,31, 1,59, 0,01), (0,444, -0,2, -0,27, 1,4, -0,83, 0,42, 1,73, 0, -0,6, 0,17, 1,61, -0,83, 0,42, 1,73, 0,02, -0,68, 0,04, 1,78, -0,67, 0,13, 1,71, 0,01, -0,67, 0,13, 1,71, -0,8, 0,14, 1,86, 0,01, -0,8, 0,14, 1,86, -0,83, 0,29, 1,81, 0,01, -0,83, 0,29, 1,81, -0,89, 0,26, 1,9, 0,01, -0,73, 0,29, 1,69, -0,8, 0,14, 1,86, 0,01, -0,69, 0,29, 1,65, -0,66, 0,37, 1,56, 0,01), (0,46, -0,21, -0,24, 1,43, -0,79, 0,51, 1,68, 0, -0,57, 0,23, 1,59, -0,79, 0,51, 1,68, 0,02, -0,66, 0,12, 1,77, -0,65, 0,21, 1,7, 0,01, -0,65, 0,21, 1,7, -0,78, 0,25, 1,84, 0,01, -0,78, 0,25, 1,84, -0,8, 0,39, 1,78, 0,01, -0,8, 0,39, 1,78, -0,86, 0,37, 1,87, 0,01, -0,7, 0,37, 1,66, -0,78, 0,25, 1,84, 0,01, -0,66, 0,37, 1,62, -0,62, 0,43, 1,52, 0,01), (0,473, -0,21, -0,22, 1,45, -0,73, 0,59, 1,65, 0, -0,54, 0,29, 1,57, -0,73, 0,59, 1,65, 0,02, -0,63, 0,21, 1,77, -0,61, 0,28, 1,68, 0,01, -0,61, 0,28, 1,68, -0,74, 0,34, 1,83, 0,01, -0,74, 0,34, 1,83, -0,75, 0,48, 1,75, 0,01, -0,75, 0,48, 1,75, -0,81, 0,47, 1,84, 0,01, -0,65, 0,44, 1,63, -0,74, 0,34, 1,83, 0,01, -0,62, 0,43, 1,59, -0,58, 0,49, 1,48, 0,01), (0,483, -0,2, -0,19, 1,47, -0,67, 0,66, 1,6, 0, -0,5, 0,35, 1,55, -0,67, 0,66, 1,6, 0,02, -0,59, 0,29, 1,76, -0,57, 0,36, 1,66, 0,01, -0,57, 0,36, 1,66, -0,68, 0,44, 1,81, 0,01, -0,68, 0,44, 1,81, -0,69, 0,57, 1,71, 0,01, -0,69, 0,57, 1,71, -0,74, 0,57, 1,81, 0,01, -0,6, 0,51, 1,59, -0,68, 0,44, 1,81, 0,01, -0,57, 0,49, 1,55, -0,53, 0,53, 1,44, 0,01), (0,494, -0,2, -0,16, 1,49, -0,61, 0,72, 1,54, 0, -0,46, 0,4, 1,52, -0,61, 0,72, 1,54, 0,02, -0,54, 0,37, 1,73, -0,52, 0,42, 1,63, 0,01, -0,52, 0,42, 1,63, -0,63, 0,52, 1,77, 0,01, -0,63, 0,52, 1,77, -0,63, 0,65, 1,66, 0,01, -0,63, 0,65, 1,66, -0,68, 0,66, 1,76, 0,01, -0,55, 0,57, 1,55, -0,63, 0,52, 1,77, 0,01, -0,52, 0,55, 1,51, -0,48, 0,57, 1,39, 0,01), (0,506, -0,19, -0,14, 1,51, -0,55, 0,77, 1,48, 0, -0,42, 0,44, 1,49, -0,55, 0,77, 1,48, 0,02, -0,5, 0,43, 1,7, -0,48, 0,47, 1,6, 0,01, -0,48, 0,47, 1,6, -0,58, 0,59, 1,73, 0,01, -0,58, 0,59, 1,73, -0,58, 0,7, 1,61, 0,01, -0,58, 0,7, 1,61, -0,62, 0,73, 1,71, 0,01, -0,5, 0,62, 1,5, -0,58, 0,59, 1,73, 0,01, -0,47, 0,59, 1,47, -0,43, 0,6, 1,35, 0,01), (0,527, -0,17, -0,12, 1,52, -0,49, 0,81, 1,42, 0, -0,37, 0,47, 1,46, -0,49, 0,81, 1,42, 0,02, -0,45, 0,48, 1,68, -0,43, 0,52, 1,57, 0,01, -0,43, 0,52, 1,57, -0,51, 0,65, 1,69, 0,01, -0,51, 0,65, 1,69, -0,51, 0,76, 1,56, 0,01, -0,51, 0,76, 1,56, -0,55, 0,79, 1,66, 0,01, -0,44, 0,65, 1,46, -0,51, 0,65, 1,69, 0,01, -0,42, 0,62, 1,42, -0,38, 0,62, 1,3, 0,01), (0,546, -0,14, -0,08, 1,53, -0,43, 0,84, 1,36, 0, -0,33, 0,5, 1,42, -0,43, 0,84, 1,36, 0,02, -0,38, 0,54, 1,64, -0,37, 0,56, 1,53, 0,01, -0,37, 0,56, 1,53, -0,44, 0,71, 1,64, 0,01, -0,44, 0,71, 1,64, -0,45, 0,8, 1,51, 0,01, -0,45, 0,8, 1,51, -0,48, 0,85, 1,6, 0,01, -0,39, 0,69, 1,41, -0,44, 0,71, 1,64, 0,01, -0,37, 0,65, 1,38, -0,34, 0,63, 1,25, 0,01), (0,56, -0,11, -0,05, 1,54, -0,38, 0,85, 1,29, 0, -0,28, 0,52, 1,38, -0,38, 0,85, 1,29, 0,02, -0,32, 0,59, 1,6, -0,32, 0,6, 1,48, 0,01, -0,32, 0,6, 1,48, -0,37, 0,76, 1,58, 0,01, -0,37, 0,76, 1,58, -0,39, 0,84, 1,44, 0,01, -0,39, 0,84, 1,44, -0,41, 0,89, 1,53, 0,01, -0,34, 0,71, 1,35, -0,37, 0,76, 1,58, 0,01, -0,33, 0,67, 1,32, -0,31, 0,64, 1,2, 0,01), (0,615, -0,02, 0, 1,57, -0,44, 0,82, 1,25, 0, -0,29, 0,52, 1,36, -0,44, 0,82, 1,25, 0,02, -0,3, 0,62, 1,57, -0,31, 0,61, 1,46, 0,01, -0,31, 0,61, 1,46, -0,37, 0,78, 1,54, 0,01, -0,37, 0,78, 1,54, -0,42, 0,83, 1,39, 0,01, -0,42, 0,83, 1,39, -0,43, 0,89, 1,48, 0,01, -0,37, 0,69, 1,32, -0,37, 0,78, 1,54, 0,01, -0,36, 0,65, 1,29, -0,36, 0,6, 1,18, 0,01), (0,635, 0,04, 0,01, 1,58, -0,52, 0,77, 1,31, 0, -0,31, 0,49, 1,41, -0,52, 0,77, 1,31, 0,02, -0,3, 0,6, 1,62, -0,33, 0,58, 1,51, 0,01, -0,33, 0,58, 1,51, -0,4, 0,75, 1,6, 0,01, -0,4, 0,75, 1,6, -0,47, 0,79, 1,46, 0,01, -0,47, 0,79, 1,46, -0,48, 0,85, 1,54, 0,01, -0,42, 0,65, 1,38, -0,4, 0,75, 1,6, 0,01, -0,41, 0,61, 1,35, -0,42, 0,56, 1,23, 0,01), (0,646, 0,1, 0,02, 1,59, -0,54, 0,74, 1,42, 0, -0,31, 0,47, 1,48, -0,54, 0,74, 1,42, 0,02, -0,28, 0,57, 1,69, -0,32, 0,56, 1,58, 0,01, -0,32, 0,56, 1,58, -0,39, 0,72, 1,68, 0,01, -0,39, 0,72, 1,68, -0,48, 0,75, 1,56, 0,01, -0,48, 0,75, 1,56, -0,49, 0,82, 1,64, 0,01, -0,43, 0,63, 1,47, -0,39, 0,72, 1,68, 0,01, -0,42, 0,58, 1,44, -0,44, 0,54, 1,32, 0,01), (0,656, 0,16, 0,02, 1,59, -0,55, 0,7, 1,53, 0, -0,29, 0,45, 1,55, -0,55, 0,7, 1,53, 0,02, -0,24, 0,55, 1,75, -0,29, 0,53, 1,65, 0,01, -0,29, 0,53, 1,65, -0,36, 0,69, 1,77, 0,01, -0,36, 0,69, 1,77, -0,47, 0,72, 1,66, 0,01, -0,47, 0,72, 1,66, -0,47, 0,78, 1,74, 0,01, -0,43, 0,6, 1,56, -0,36, 0,69, 1,77, 0,01, -0,41, 0,56, 1,52, -0,45, 0,51, 1,41, 0,01), (0,667, 0,22, 0,03, 1,58, -0,53, 0,66, 1,64, 0, -0,26, 0,43, 1,61, -0,53, 0,66, 1,64, 0,02, -0,18, 0,53, 1,81, -0,25, 0,51, 1,72, 0,01, -0,25, 0,51, 1,72, -0,3, 0,66, 1,84, 0,01, -0,3, 0,66, 1,84, -0,43, 0,68, 1,75, 0,01, -0,43, 0,68, 1,75, -0,42, 0,75, 1,83, 0,01, -0,4, 0,57, 1,64, -0,3, 0,66, 1,84, 0,01, -0,39, 0,53, 1,61, -0,44, 0,48, 1,5, 0,01), (0,679, 0,26, 0,03, 1,57, -0,49, 0,63, 1,74, 0, -0,22, 0,41, 1,67, -0,49, 0,63, 1,74, 0,02, -0,12, 0,51, 1,86, -0,2, 0,49, 1,78, 0,01, -0,2, 0,49, 1,78, -0,24, 0,63, 1,91, 0,01, -0,24, 0,63, 1,91, -0,38, 0,65, 1,84, 0,01, -0,38, 0,65, 1,84, -0,36, 0,71, 1,92, 0,01, -0,36, 0,54, 1,72, -0,24, 0,63, 1,91, 0,01, -0,35, 0,51, 1,69, -0,41, 0,46, 1,59, 0,01), (0,692, 0,31, 0,03, 1,56, -0,44, 0,6, 1,83, 0, -0,17, 0,39, 1,73, -0,44, 0,6, 1,83, 0,02, -0,05, 0,49, 1,91, -0,14, 0,47, 1,84, 0,01, -0,14, 0,47, 1,84, -0,17, 0,6, 1,98, 0,01, -0,17, 0,6, 1,98, -0,32, 0,62, 1,92, 0,01, -0,32, 0,62, 1,92, -0,29, 0,68, 2,01, 0,01, -0,31, 0,52, 1,8, -0,17, 0,6, 1,98, 0,01, -0,3, 0,48, 1,76, -0,37, 0,44, 1,67, 0,01), (0,702, 0,35, 0,03, 1,54, -0,37, 0,57, 1,93, 0, -0,1, 0,37, 1,79, -0,37, 0,57, 1,93, 0,02, 0,03, 0,46, 1,95, -0,07, 0,44, 1,89, 0,01, -0,07, 0,44, 1,89, -0,08, 0,57, 2,04, 0,01, -0,08, 0,57, 2,04, -0,24, 0,59, 2, 0,01, -0,24, 0,59, 2, -0,2, 0,64, 2,09, 0,01, -0,23, 0,49, 1,88, -0,08, 0,57, 2,04, 0,01, -0,23, 0,45, 1,84, -0,31, 0,41, 1,75, 0,01), (0,706, 0,39, 0,02, 1,53, -0,3, 0,54, 2, 0, -0,05, 0,35, 1,82, -0,3, 0,54, 2, 0,02, 0,1, 0,43, 1,98, 0, 0,42, 1,93, 0,01, 0, 0,42, 1,93, -0,01, 0,54, 2,09, 0,01, -0,01, 0,54, 2,09, -0,17, 0,56, 2,06, 0,01, -0,17, 0,56, 2,06, -0,12, 0,61, 2,15, 0,01, -0,17, 0,46, 1,93, -0,01, 0,54, 2,09, 0,01, -0,18, 0,43, 1,89, -0,26, 0,39, 1,81, 0,01), (0,71, 0,42, 0,02, 1,51, -0,23, 0,51, 2,06, 0, 0,01, 0,33, 1,86, -0,23, 0,51, 2,06, 0,02, 0,17, 0,41, 2,01, 0,06, 0,39, 1,96, 0,01, 0,06, 0,39, 1,96, 0,07, 0,51, 2,13, 0,01, 0,07, 0,51, 2,13, -0,09, 0,53, 2,12, 0,01, -0,09, 0,53, 2,12, -0,04, 0,57, 2,2, 0,01, -0,1, 0,44, 1,98, 0,07, 0,51, 2,13, 0,01, -0,11, 0,41, 1,94, -0,2, 0,37, 1,86, 0,01), (0,715, 0,45, 0,02, 1,49, -0,14, 0,48, 2,12, 0, 0,07, 0,31, 1,89, -0,14, 0,48, 2,12, 0,02, 0,24, 0,38, 2,03, 0,14, 0,37, 1,99, 0,01, 0,14, 0,37, 1,99, 0,16, 0,48, 2,16, 0,01, 0,16, 0,48, 2,16, 0, 0,5, 2,16, 0,01, 0, 0,5, 2,16, 0,06, 0,54, 2,24, 0,01, -0,03, 0,41, 2,03, 0,16, 0,48, 2,16, 0,01, -0,04, 0,38, 1,98, -0,14, 0,35, 1,91, 0,01), (0,719, 0,48, 0,01, 1,47, -0,06, 0,45, 2,17, 0, 0,14, 0,29, 1,91, -0,06, 0,45, 2,17, 0,02, 0,32, 0,36, 2,04, 0,21, 0,34, 2,01, 0,01, 0,21, 0,34, 2,01, 0,25, 0,44, 2,18, 0,01, 0,25, 0,44, 2,18, 0,09, 0,46, 2,2, 0,01, 0,09, 0,46, 2,2, 0,15, 0,5, 2,27, 0,01, 0,05, 0,38, 2,06, 0,25, 0,44, 2,18, 0,01, 0,04, 0,36, 2,02, -0,07, 0,33, 1,96, 0,01), (0,723, 0,51, 0,01, 1,45, 0,04, 0,42, 2,21, 0, 0,21, 0,27, 1,93, 0,04, 0,42, 2,21, 0,02, 0,4, 0,33, 2,04, 0,29, 0,32, 2,02, 0,01, 0,29, 0,32, 2,02, 0,34, 0,41, 2,19, 0,01, 0,34, 0,41, 2,19, 0,19, 0,43, 2,22, 0,01, 0,19, 0,43, 2,22, 0,26, 0,47, 2,29, 0,01, 0,13, 0,35, 2,09, 0,34, 0,41, 2,19, 0,01, 0,12, 0,33, 2,04, 0,01, 0,3, 1,99, 0,01), (0,727, 0,54, 0,01, 1,43, 0,14, 0,38, 2,23, 0, 0,29, 0,24, 1,94, 0,14, 0,38, 2,23, 0,02, 0,49, 0,3, 2,03, 0,37, 0,29, 2,02, 0,01, 0,37, 0,29, 2,02, 0,44, 0,38, 2,19, 0,01, 0,44, 0,38, 2,19, 0,29, 0,39, 2,24, 0,01, 0,29, 0,39, 2,24, 0,36, 0,43, 2,3, 0,01, 0,22, 0,33, 2,11, 0,44, 0,38, 2,19, 0,01, 0,2, 0,3, 2,06, 0,09, 0,27, 2,02, 0,01), (0,731, 0,57, 0,01, 1,4, 0,24, 0,35, 2,25, 0, 0,36, 0,22, 1,94, 0,24, 0,35, 2,25, 0,02, 0,57, 0,28, 2,02, 0,46, 0,27, 2,02, 0,01, 0,46, 0,27, 2,02, 0,54, 0,35, 2,18, 0,01, 0,54, 0,35, 2,18, 0,39, 0,36, 2,25, 0,01, 0,39, 0,36, 2,25, 0,47, 0,4, 2,3, 0,01, 0,31, 0,3, 2,12, 0,54, 0,35, 2,18, 0,01, 0,29, 0,28, 2,08, 0,17, 0,25, 2,04, 0,01), (0,735, 0,62, -0,03, 1,37, 0,35, 0,3, 2,25, 0, 0,45, 0,18, 1,93, 0,35, 0,3, 2,25, 0,02, 0,66, 0,23, 1,99, 0,55, 0,22, 2, 0,01, 0,55, 0,22, 2, 0,64, 0,3, 2,16, 0,01, 0,64, 0,3, 2,16, 0,5, 0,31, 2,23, 0,01, 0,5, 0,31, 2,23, 0,59, 0,34, 2,29, 0,01, 0,41, 0,25, 2,11, 0,64, 0,3, 2,16, 0,01, 0,39, 0,23, 2,07, 0,27, 0,2, 2,04, 0,01), (0,744, 0,62, 0, 1,34, 0,45, 0,29, 2,26, 0, 0,51, 0,18, 1,92, 0,45, 0,29, 2,26, 0,02, 0,74, 0,23, 1,97, 0,62, 0,22, 1,99, 0,01, 0,62, 0,22, 1,99, 0,73, 0,29, 2,14, 0,01, 0,73, 0,29, 2,14, 0,6, 0,3, 2,23, 0,01, 0,6, 0,3, 2,23, 0,69, 0,33, 2,27, 0,01, 0,5, 0,25, 2,11, 0,73, 0,29, 2,14, 0,01, 0,47, 0,23, 2,07, 0,34, 0,21, 2,06, 0,01), (0,75, 0,64, 0, 1,31, 0,55, 0,27, 2,25, 0, 0,58, 0,17, 1,91, 0,55, 0,27, 2,25, 0,02, 0,81, 0,21, 1,94, 0,69, 0,2, 1,96, 0,01, 0,69, 0,2, 1,96, 0,82, 0,27, 2,11, 0,01, 0,82, 0,27, 2,11, 0,69, 0,28, 2,21, 0,01, 0,69, 0,28, 2,21, 0,78, 0,3, 2,25, 0,01, 0,58, 0,23, 2,1, 0,82, 0,27, 2,11, 0,01, 0,55, 0,21, 2,06, 0,42, 0,19, 2,05, 0,01), (0,756, 0,66, -0,01, 1,28, 0,64, 0,25, 2,23, 0, 0,65, 0,15, 1,88, 0,64, 0,25, 2,23, 0,02, 0,88, 0,19, 1,9, 0,77, 0,19, 1,93, 0,01, 0,77, 0,19, 1,93, 0,9, 0,24, 2,07, 0,01, 0,9, 0,24, 2,07, 0,78, 0,25, 2,18, 0,01, 0,78, 0,25, 2,18, 0,88, 0,28, 2,21, 0,01, 0,66, 0,21, 2,07, 0,9, 0,24, 2,07, 0,01, 0,63, 0,19, 2,04, 0,5, 0,17, 2,04, 0,01), (0,762, 0,68, -0,01, 1,25, 0,74, 0,22, 2,2, 0, 0,72, 0,14, 1,86, 0,74, 0,22, 2,2, 0,02, 0,94, 0,17, 1,85, 0,84, 0,17, 1,9, 0,01, 0,84, 0,17, 1,9, 0,98, 0,22, 2,02, 0,01, 0,98, 0,22, 2,02, 0,87, 0,23, 2,14, 0,01, 0,87, 0,23, 2,14, 0,97, 0,25, 2,16, 0,01, 0,75, 0,19, 2,05, 0,98, 0,22, 2,02, 0,01, 0,71, 0,18, 2,01, 0,58, 0,16, 2,03, 0,01), (0,769, 0,7, -0,01, 1,21, 0,86, 0,2, 2,16, 0, 0,8, 0,12, 1,81, 0,86, 0,2, 2,16, 0,02, 1,03, 0,15, 1,78, 0,93, 0,15, 1,84, 0,01, 0,93, 0,15, 1,84, 1,09, 0,2, 1,95, 0,01, 1,09, 0,2, 1,95, 0,99, 0,2, 2,08, 0,01, 0,99, 0,2, 2,08, 1,09, 0,22, 2,09, 0,01, 0,86, 0,17, 2, 1,09, 0,2, 1,95, 0,01, 0,81, 0,15, 1,97, 0,69, 0,14, 1,99, 0,01), (0,773, 0,71, -0,01, 1,17, 0,99, 0,18, 2,09, 0, 0,89, 0,11, 1,75, 0,99, 0,18, 2,09, 0,02, 1,11, 0,14, 1,7, 1,02, 0,13, 1,77, 0,01, 1,02, 0,13, 1,77, 1,19, 0,17, 1,86, 0,01, 1,19, 0,17, 1,86, 1,11, 0,18, 2, 0,01, 1,11, 0,18, 2, 1,21, 0,2, 2, 0,01, 0,96, 0,15, 1,93, 1,19, 0,17, 1,86, 0,01, 0,91, 0,14, 1,91, 0,8, 0,12, 1,95, 0,01), (0,777, 0,72, -0,01, 1,13, 1,11, 0,15, 2,02, 0, 0,97, 0,09, 1,69, 1,11, 0,15, 2,02, 0,02, 1,18, 0,12, 1,61, 1,1, 0,11, 1,69, 0,01, 1,1, 0,11, 1,69, 1,28, 0,15, 1,76, 0,01, 1,28, 0,15, 1,76, 1,21, 0,16, 1,91, 0,01, 1,21, 0,16, 1,91, 1,32, 0,18, 1,9, 0,01, 1,06, 0,13, 1,86, 1,28, 0,15, 1,76, 0,01, 1,01, 0,12, 1,84, 0,9, 0,11, 1,9, 0,01), (0,781, 0,73, -0,01, 1,09, 1,21, 0,13, 1,93, 0, 1,04, 0,08, 1,62, 1,21, 0,13, 1,93, 0,02, 1,24, 0,1, 1,52, 1,17, 0,1, 1,6, 0,01, 1,17, 0,1, 1,6, 1,36, 0,13, 1,66, 0,01, 1,36, 0,13, 1,66, 1,31, 0,14, 1,81, 0,01, 1,31, 0,14, 1,81, 1,41, 0,15, 1,79, 0,01, 1,15, 0,11, 1,78, 1,36, 0,13, 1,66, 0,01, 1,1, 0,1, 1,77, 0,99, 0,09, 1,83, 0,01), (0,785, 0,74, -0,02, 1,04, 1,31, 0,12, 1,83, 0, 1,1, 0,07, 1,54, 1,31, 0,12, 1,83, 0,02, 1,3, 0,09, 1,42, 1,23, 0,08, 1,51, 0,01, 1,23, 0,08, 1,51, 1,43, 0,12, 1,54, 0,01, 1,43, 0,12, 1,54, 1,39, 0,12, 1,7, 0,01, 1,39, 0,12, 1,7, 1,49, 0,13, 1,67, 0,01, 1,23, 0,1, 1,69, 1,43, 0,12, 1,54, 0,01, 1,18, 0,09, 1,68, 1,08, 0,08, 1,76, 0,01), (0,79, 0,74, -0,02, 1, 1,4, 0,1, 1,72, 0, 1,16, 0,05, 1,46, 1,4, 0,1, 1,72, 0,02, 1,34, 0,07, 1,31, 1,28, 0,07, 1,42, 0,01, 1,28, 0,07, 1,42, 1,48, 0,1, 1,43, 0,01, 1,48, 0,1, 1,43, 1,47, 0,1, 1,59, 0,01, 1,47, 0,1, 1,59, 1,56, 0,11, 1,54, 0,01, 1,31, 0,08, 1,59, 1,48, 0,1, 1,43, 0,01, 1,25, 0,07, 1,59, 1,16, 0,06, 1,67, 0,01), (0,794, 0,74, -0,02, 0,96, 1,48, 0,08, 1,61, 0, 1,21, 0,04, 1,37, 1,48, 0,08, 1,61, 0,02, 1,37, 0,06, 1,21, 1,33, 0,05, 1,32, 0,01, 1,33, 0,05, 1,32, 1,53, 0,08, 1,3, 0,01, 1,53, 0,08, 1,3, 1,53, 0,08, 1,47, 0,01, 1,53, 0,08, 1,47, 1,62, 0,09, 1,41, 0,01, 1,37, 0,06, 1,49, 1,53, 0,08, 1,3, 0,01, 1,32, 0,06, 1,49, 1,23, 0,05, 1,59, 0,01), (0,798, 0,74, -0,02, 0,92, 1,54, 0,06, 1,49, 0, 1,25, 0,03, 1,28, 1,54, 0,06, 1,49, 0,02, 1,39, 0,04, 1,1, 1,36, 0,04, 1,21, 0,01, 1,36, 0,04, 1,21, 1,56, 0,06, 1,18, 0,01, 1,56, 0,06, 1,18, 1,58, 0,06, 1,34, 0,01, 1,58, 0,06, 1,34, 1,66, 0,07, 1,28, 0,01, 1,42, 0,05, 1,38, 1,56, 0,06, 1,18, 0,01, 1,37, 0,04, 1,39, 1,3, 0,04, 1,49, 0,01), (0,804, 0,74, -0,03, 0,89, 1,59, 0,05, 1,38, 0, 1,28, 0,02, 1,2, 1,59, 0,05, 1,38, 0,02, 1,41, 0,03, 1,01, 1,38, 0,03, 1,12, 0,01, 1,38, 0,03, 1,12, 1,58, 0,04, 1,07, 0,01, 1,58, 0,04, 1,07, 1,61, 0,05, 1,23, 0,01, 1,61, 0,05, 1,23, 1,69, 0,05, 1,16, 0,01, 1,46, 0,03, 1,28, 1,58, 0,04, 1,07, 0,01, 1,41, 0,03, 1,3, 1,34, 0,03, 1,41, 0,01), (0,813, 0,74, -0,03, 0,86, 1,62, 0,04, 1,28, 0, 1,3, 0,01, 1,13, 1,62, 0,04, 1,28, 0,02, 1,41, 0,03, 0,93, 1,4, 0,02, 1,04, 0,01, 1,4, 0,02, 1,04, 1,59, 0,04, 0,98, 0,01, 1,59, 0,04, 0,98, 1,63, 0,04, 1,13, 0,01, 1,63, 0,04, 1,13, 1,71, 0,05, 1,06, 0,01, 1,48, 0,03, 1,2, 1,59, 0,04, 0,98, 0,01, 1,43, 0,02, 1,22, 1,38, 0,02, 1,33, 0,01), (0,821, 0,73, -0,03, 0,84, 1,65, 0,03, 1,18, 0, 1,31, 0,01, 1,06, 1,65, 0,03, 1,18, 0,02, 1,41, 0,02, 0,85, 1,4, 0,02, 0,96, 0,01, 1,4, 0,02, 0,96, 1,59, 0,04, 0,88, 0,01, 1,59, 0,04, 0,88, 1,65, 0,04, 1,03, 0,01, 1,65, 0,04, 1,03, 1,72, 0,05, 0,95, 0,01, 1,5, 0,03, 1,11, 1,59, 0,04, 0,88, 0,01, 1,46, 0,02, 1,13, 1,41, 0,02, 1,25, 0,01), (0,829, 0,73, -0,03, 0,81, 1,67, 0,03, 1,09, 0, 1,32, 0,01, 0,98, 1,67, 0,03, 1,09, 0,02, 1,4, 0,02, 0,77, 1,41, 0,02, 0,88, 0,01, 1,41, 0,02, 0,88, 1,58, 0,03, 0,79, 0,01, 1,58, 0,03, 0,79, 1,65, 0,04, 0,94, 0,01, 1,65, 0,04, 0,94, 1,72, 0,04, 0,85, 0,01, 1,52, 0,02, 1,02, 1,58, 0,03, 0,79, 0,01, 1,47, 0,02, 1,05, 1,44, 0,01, 1,17, 0,01), (0,838, 0,73, -0,06, 0,75, 1,69, 0, 0,93, 0, 1,34, -0,02, 0,86, 1,69, 0, 0,93, 0,02, 1,39, -0,01, 0,64, 1,41, -0,01, 0,75, 0,01, 1,41, -0,01, 0,75, 1,58, 0, 0,64, 0,01, 1,58, 0, 0,64, 1,66, 0, 0,78, 0,01, 1,66, 0, 0,78, 1,71, 0,01, 0,69, 0,01, 1,53, -0,01, 0,88, 1,58, 0, 0,64, 0,01, 1,49, -0,01, 0,91, 1,47, -0,02, 1,03, 0,01), (0,844, 0,72, -0,06, 0,72, 1,69, 0, 0,8, 0, 1,34, -0,02, 0,77, 1,69, 0, 0,8, 0,02, 1,37, -0,01, 0,55, 1,4, -0,01, 0,66, 0,01, 1,4, -0,01, 0,66, 1,55, 0, 0,53, 0,01, 1,55, 0, 0,53, 1,65, 0, 0,66, 0,01, 1,65, 0, 0,66, 1,7, 0,01, 0,56, 0,01, 1,54, -0,01, 0,77, 1,55, 0, 0,53, 0,01, 1,5, -0,02, 0,81, 1,49, -0,02, 0,93, 0,01), (0,85, 0,71, -0,06, 0,7, 1,69, 0, 0,68, 0, 1,33, -0,03, 0,69, 1,69, 0, 0,68, 0,02, 1,34, -0,01, 0,46, 1,38, -0,02, 0,57, 0,01, 1,38, -0,02, 0,57, 1,52, 0, 0,42, 0,01, 1,52, 0, 0,42, 1,63, 0, 0,54, 0,01, 1,63, 0, 0,54, 1,67, 0,01, 0,44, 0,01, 1,53, -0,01, 0,66, 1,52, 0, 0,42, 0,01, 1,49, -0,02, 0,7, 1,5, -0,02, 0,83, 0,01), (0,856, 0,7, -0,07, 0,67, 1,68, 0, 0,56, 0, 1,32, -0,03, 0,6, 1,68, 0, 0,56, 0,02, 1,31, -0,01, 0,37, 1,36, -0,02, 0,48, 0,01, 1,36, -0,02, 0,48, 1,48, 0, 0,32, 0,01, 1,48, 0, 0,32, 1,61, 0, 0,43, 0,01, 1,61, 0, 0,43, 1,63, 0,01, 0,33, 0,01, 1,51, -0,01, 0,56, 1,48, 0, 0,32, 0,01, 1,48, -0,02, 0,6, 1,5, -0,02, 0,73, 0,01), (0,862, 0,69, -0,07, 0,65, 1,65, 0, 0,45, 0, 1,3, -0,03, 0,52, 1,65, 0, 0,45, 0,02, 1,27, -0,02, 0,29, 1,33, -0,02, 0,39, 0,01, 1,33, -0,02, 0,39, 1,44, 0, 0,23, 0,01, 1,44, 0, 0,23, 1,57, 0, 0,32, 0,01, 1,57, 0, 0,32, 1,58, 0,01, 0,22, 0,01, 1,49, -0,01, 0,46, 1,44, 0, 0,23, 0,01, 1,46, -0,02, 0,51, 1,49, -0,02, 0,63, 0,01), (0,871, 0,69, -0,07, 0,63, 1,63, -0,01, 0,35, 0, 1,28, -0,03, 0,45, 1,63, -0,01, 0,35, 0,02, 1,23, -0,02, 0,23, 1,3, -0,03, 0,32, 0,01, 1,3, -0,03, 0,32, 1,4, -0,01, 0,15, 0,01, 1,4, -0,01, 0,15, 1,53, -0,01, 0,23, 0,01, 1,53, -0,01, 0,23, 1,54, 0, 0,12, 0,01, 1,47, -0,02, 0,38, 1,4, -0,01, 0,15, 0,01, 1,44, -0,02, 0,42, 1,48, -0,03, 0,54, 0,01), (0,89, 0,69, -0,08, 0,61, 1,6, -0,04, 0,25, 0, 1,26, -0,05, 0,38, 1,6, -0,04, 0,25, 0,02, 1,2, -0,05, 0,16, 1,27, -0,05, 0,25, 0,01, 1,27, -0,05, 0,25, 1,35, -0,04, 0,06, 0,01, 1,35, -0,04, 0,06, 1,5, -0,04, 0,14, 0,01, 1,5, -0,04, 0,14, 1,49, -0,04, 0,03, 0,01, 1,44, -0,05, 0,29, 1,35, -0,04, 0,06, 0,01, 1,42, -0,05, 0,34, 1,47, -0,05, 0,46, 0,01), (0,917, 0,7, -0,09, 0,57, 1,58, -0,08, 0,16, 0, 1,26, -0,08, 0,31, 1,58, -0,08, 0,16, 0,02, 1,18, -0,08, 0,1, 1,26, -0,08, 0,18, 0,01, 1,26, -0,08, 0,18, 1,33, -0,08, -0,01, 0,01, 1,33, -0,08, -0,01, 1,48, -0,08, 0,06, 0,01, 1,48, -0,08, 0,06, 1,47, -0,08, -0,05, 0,01, 1,43, -0,08, 0,21, 1,33, -0,08, -0,01, 0,01, 1,41, -0,08, 0,26, 1,47, -0,08, 0,38, 0,01), (0,965, 0,72, -0,1, 0,56, 1,64, -0,13, 0,23, 0, 1,31, -0,12, 0,35, 1,64, -0,13, 0,23, 0,02, 1,25, -0,11, 0,13, 1,32, -0,11, 0,22, 0,01, 1,32, -0,11, 0,22, 1,4, -0,11, 0,04, 0,01, 1,4, -0,11, 0,04, 1,55, -0,12, 0,11, 0,01, 1,55, -0,12, 0,11, 1,55, -0,12, 0,01, 0,01, 1,49, -0,12, 0,26, 1,4, -0,11, 0,04, 0,01, 1,46, -0,12, 0,31, 1,51, -0,13, 0,43, 0,01), (0,975, 0,73, -0,1, 0,57, 1,68, -0,13, 0,33, 0, 1,33, -0,12, 0,42, 1,68, -0,13, 0,33, 0,02, 1,29, -0,1, 0,19, 1,36, -0,11, 0,29, 0,01, 1,36, -0,11, 0,29, 1,46, -0,11, 0,12, 0,01, 1,46, -0,11, 0,12, 1,6, -0,12, 0,21, 0,01, 1,6, -0,12, 0,21, 1,61, -0,11, 0,1, 0,01, 1,52, -0,13, 0,35, 1,46, -0,11, 0,12, 0,01, 1,5, -0,13, 0,4, 1,53, -0,14, 0,52, 0,01), (0,983, 0,74, -0,1, 0,58, 1,71, -0,14, 0,43, 0, 1,36, -0,13, 0,49, 1,71, -0,14, 0,43, 0,02, 1,34, -0,1, 0,26, 1,39, -0,12, 0,36, 0,01, 1,39, -0,12, 0,36, 1,51, -0,11, 0,2, 0,01, 1,51, -0,11, 0,2, 1,64, -0,12, 0,3, 0,01, 1,64, -0,12, 0,3, 1,66, -0,12, 0,2, 0,01, 1,55, -0,13, 0,44, 1,51, -0,11, 0,2, 0,01, 1,52, -0,13, 0,48, 1,54, -0,15, 0,6, 0,01), (0,992, 0,75, -0,11, 0,6, 1,73, -0,15, 0,54, 0, 1,37, -0,14, 0,56, 1,73, -0,15, 0,54, 0,02, 1,38, -0,11, 0,33, 1,42, -0,12, 0,44, 0,01, 1,42, -0,12, 0,44, 1,55, -0,12, 0,29, 0,01, 1,55, -0,12, 0,29, 1,67, -0,13, 0,4, 0,01, 1,67, -0,13, 0,4, 1,7, -0,12, 0,3, 0,01, 1,57, -0,14, 0,53, 1,55, -0,12, 0,29, 0,01, 1,53, -0,15, 0,57, 1,54, -0,16, 0,69, 0,01), (0,998, 0,76, -0,09, 0,64, 1,74, -0,14, 0,65, 0, 1,38, -0,12, 0,65, 1,74, -0,14, 0,65, 0,02, 1,4, -0,09, 0,42, 1,44, -0,11, 0,53, 0,01, 1,44, -0,11, 0,53, 1,59, -0,1, 0,39, 0,01, 1,59, -0,1, 0,39, 1,69, -0,12, 0,51, 0,01, 1,69, -0,12, 0,51, 1,73, -0,11, 0,42, 0,01, 1,58, -0,13, 0,63, 1,59, -0,1, 0,39, 0,01, 1,54, -0,13, 0,67, 1,54, -0,15, 0,8, 0,01), (1,008, 0,77, -0,09, 0,67, 1,75, -0,14, 0,75, 0, 1,39, -0,12, 0,72, 1,75, -0,14, 0,75, 0,02, 1,43, -0,09, 0,49, 1,45, -0,11, 0,61, 0,01, 1,45, -0,11, 0,61, 1,61, -0,1, 0,48, 0,01, 1,61, -0,1, 0,48, 1,71, -0,12, 0,61, 0,01, 1,71, -0,12, 0,61, 1,75, -0,11, 0,51, 0,01, 1,59, -0,13, 0,72, 1,61, -0,1, 0,48, 0,01, 1,55, -0,14, 0,75, 1,53, -0,15, 0,88, 0,01), (1,021, 0,78, -0,08, 0,69, 1,74, -0,14, 0,86, 0, 1,39, -0,12, 0,8, 1,74, -0,14, 0,86, 0,02, 1,45, -0,09, 0,58, 1,46, -0,1, 0,69, 0,01, 1,46, -0,1, 0,69, 1,63, -0,09, 0,58, 0,01, 1,63, -0,09, 0,58, 1,71, -0,12, 0,71, 0,01, 1,71, -0,12, 0,71, 1,77, -0,1, 0,62, 0,01, 1,59, -0,13, 0,81, 1,63, -0,09, 0,58, 0,01, 1,54, -0,13, 0,84, 1,52, -0,15, 0,96, 0,01), (1,033, 0,78, -0,08, 0,72, 1,73, -0,14, 0,96, 0, 1,38, -0,12, 0,87, 1,73, -0,14, 0,96, 0,02, 1,46, -0,08, 0,66, 1,46, -0,1, 0,77, 0,01, 1,46, -0,1, 0,77, 1,64, -0,09, 0,68, 0,01, 1,64, -0,09, 0,68, 1,71, -0,11, 0,82, 0,01, 1,71, -0,11, 0,82, 1,77, -0,1, 0,73, 0,01, 1,58, -0,13, 0,9, 1,64, -0,09, 0,68, 0,01, 1,53, -0,13, 0,93, 1,5, -0,15, 1,05, 0,01), (1,04, 0,79, -0,08, 0,75, 1,71, -0,12, 1,09, 0, 1,37, -0,11, 0,96, 1,71, -0,12, 1,09, 0,02, 1,47, -0,07, 0,76, 1,46, -0,09, 0,87, 0,01, 1,46, -0,09, 0,87, 1,64, -0,07, 0,79, 0,01, 1,64, -0,07, 0,79, 1,7, -0,1, 0,94, 0,01, 1,7, -0,1, 0,94, 1,77, -0,08, 0,86, 0,01, 1,56, -0,11, 1,01, 1,64, -0,07, 0,79, 0,01, 1,51, -0,12, 1,04, 1,47, -0,14, 1,15, 0,01), (1,046, 0,79, -0,08, 0,78, 1,67, -0,11, 1,21, 0, 1,35, -0,1, 1,05, 1,67, -0,11, 1,21, 0,02, 1,46, -0,06, 0,85, 1,45, -0,08, 0,97, 0,01, 1,45, -0,08, 0,97, 1,64, -0,06, 0,91, 0,01, 1,64, -0,06, 0,91, 1,68, -0,08, 1,06, 0,01, 1,68, -0,08, 1,06, 1,76, -0,06, 0,99, 0,01, 1,54, -0,1, 1,12, 1,64, -0,06, 0,91, 0,01, 1,49, -0,11, 1,14, 1,43, -0,13, 1,25, 0,01), (1,052, 0,79, -0,08, 0,81, 1,63, -0,09, 1,32, 0, 1,32, -0,09, 1,14, 1,63, -0,09, 1,32, 0,02, 1,45, -0,05, 0,95, 1,43, -0,07, 1,06, 0,01, 1,43, -0,07, 1,06, 1,62, -0,04, 1,02, 0,01, 1,62, -0,04, 1,02, 1,65, -0,07, 1,18, 0,01, 1,65, -0,07, 1,18, 1,74, -0,05, 1,11, 0,01, 1,5, -0,09, 1,22, 1,62, -0,04, 1,02, 0,01, 1,45, -0,1, 1,24, 1,39, -0,12, 1,34, 0,01), (1,058, 0,79, -0,08, 0,85, 1,57, -0,08, 1,43, 0, 1,29, -0,08, 1,22, 1,57, -0,08, 1,43, 0,02, 1,44, -0,04, 1,05, 1,4, -0,06, 1,16, 0,01, 1,4, -0,06, 1,16, 1,6, -0,03, 1,13, 0,01, 1,6, -0,03, 1,13, 1,61, -0,05, 1,29, 0,01, 1,61, -0,05, 1,29, 1,7, -0,03, 1,23, 0,01, 1,46, -0,08, 1,32, 1,6, -0,03, 1,13, 0,01, 1,4, -0,09, 1,33, 1,33, -0,11, 1,43, 0,01), (1,065, 0,79, -0,08, 0,88, 1,51, -0,07, 1,54, 0, 1,24, -0,07, 1,3, 1,51, -0,07, 1,54, 0,02, 1,41, -0,03, 1,14, 1,36, -0,05, 1,25, 0,01, 1,36, -0,05, 1,25, 1,56, -0,02, 1,24, 0,01, 1,56, -0,02, 1,24, 1,56, -0,04, 1,4, 0,01, 1,56, -0,04, 1,4, 1,65, -0,02, 1,35, 0,01, 1,4, -0,07, 1,42, 1,56, -0,02, 1,24, 0,01, 1,35, -0,08, 1,42, 1,27, -0,1, 1,51, 0,01), (1,073, 0,78, -0,08, 0,91, 1,45, -0,05, 1,63, 0, 1,2, -0,06, 1,36, 1,45, -0,05, 1,63, 0,02, 1,38, -0,01, 1,22, 1,32, -0,04, 1,32, 0,01, 1,32, -0,04, 1,32, 1,52, 0, 1,33, 0,01, 1,52, 0, 1,33, 1,51, -0,02, 1,49, 0,01, 1,51, -0,02, 1,49, 1,61, 0, 1,45, 0,01, 1,35, -0,05, 1,5, 1,52, 0, 1,33, 0,01, 1,3, -0,06, 1,5, 1,21, -0,09, 1,58, 0,01), (1,083, 0,77, -0,08, 0,94, 1,37, -0,03, 1,71, 0, 1,15, -0,05, 1,43, 1,37, -0,03, 1,71, 0,02, 1,34, 0, 1,3, 1,28, -0,02, 1,4, 0,01, 1,28, -0,02, 1,4, 1,47, 0,02, 1,43, 0,01, 1,47, 0,02, 1,43, 1,45, 0, 1,58, 0,01, 1,45, 0, 1,58, 1,55, 0,02, 1,55, 0,01, 1,29, -0,04, 1,57, 1,47, 0,02, 1,43, 0,01, 1,24, -0,05, 1,57, 1,14, -0,07, 1,64, 0,01), (1,094, 0,76, -0,08, 0,97, 1,3, -0,01, 1,79, 0, 1,1, -0,04, 1,49, 1,3, -0,01, 1,79, 0,02, 1,3, 0,02, 1,38, 1,23, -0,01, 1,47, 0,01, 1,23, -0,01, 1,47, 1,42, 0,03, 1,51, 0,01, 1,42, 0,03, 1,51, 1,38, 0,02, 1,67, 0,01, 1,38, 0,02, 1,67, 1,48, 0,04, 1,64, 0,01, 1,22, -0,02, 1,64, 1,42, 0,03, 1,51, 0,01, 1,17, -0,03, 1,63, 1,07, -0,06, 1,7, 0,01), (1,102, 0,75, -0,08, 1, 1,21, 0, 1,86, 0, 1,05, -0,03, 1,54, 1,21, 0, 1,86, 0,02, 1,25, 0,02, 1,45, 1,17, 0, 1,53, 0,01, 1,17, 0, 1,53, 1,36, 0,04, 1,59, 0,01, 1,36, 0,04, 1,59, 1,31, 0,03, 1,74, 0,01, 1,31, 0,03, 1,74, 1,41, 0,05, 1,73, 0,01, 1,16, -0,01, 1,7, 1,36, 0,04, 1,59, 0,01, 1,1, -0,02, 1,69, 1, -0,05, 1,75, 0,01), (1,108, 0,74, -0,09, 1,02, 1,12, -0,01, 1,93, 0, 0,98, -0,04, 1,59, 1,12, -0,01, 1,93, 0,02, 1,19, 0,02, 1,52, 1,1, 0, 1,6, 0,01, 1,1, 0, 1,6, 1,28, 0,04, 1,67, 0,01, 1,28, 0,04, 1,67, 1,22, 0,02, 1,82, 0,01, 1,22, 0,02, 1,82, 1,32, 0,05, 1,81, 0,01, 1,07, -0,02, 1,77, 1,28, 0,04, 1,67, 0,01, 1,02, -0,03, 1,75, 0,91, -0,06, 1,8, 0,01), (1,115, 0,72, -0,1, 1,05, 1,01, -0,01, 1,98, 0, 0,9, -0,04, 1,64, 1,01, -0,01, 1,98, 0,02, 1,12, 0,01, 1,59, 1,03, -0,01, 1,66, 0,01, 1,03, -0,01, 1,66, 1,2, 0,04, 1,75, 0,01, 1,2, 0,04, 1,75, 1,13, 0,02, 1,89, 0,01, 1,13, 0,02, 1,89, 1,23, 0,04, 1,89, 0,01, 0,98, -0,02, 1,82, 1,2, 0,04, 1,75, 0,01, 0,93, -0,03, 1,8, 0,82, -0,06, 1,84, 0,01), (1,121, 0,7, -0,1, 1,08, 0,91, -0,02, 2,03, 0, 0,83, -0,05, 1,68, 0,91, -0,02, 2,03, 0,02, 1,05, 0,01, 1,65, 0,96, -0,01, 1,71, 0,01, 0,96, -0,01, 1,71, 1,12, 0,03, 1,82, 0,01, 1,12, 0,03, 1,82, 1,03, 0,01, 1,95, 0,01, 1,03, 0,01, 1,95, 1,13, 0,04, 1,96, 0,01, 0,89, -0,02, 1,87, 1,12, 0,03, 1,82, 0,01, 0,85, -0,04, 1,84, 0,73, -0,07, 1,87, 0,01), (1,127, 0,68, -0,11, 1,1, 0,8, -0,02, 2,07, 0, 0,76, -0,05, 1,72, 0,8, -0,02, 2,07, 0,02, 0,98, 0,01, 1,7, 0,88, -0,02, 1,75, 0,01, 0,88, -0,02, 1,75, 1,03, 0,03, 1,88, 0,01, 1,03, 0,03, 1,88, 0,92, 0,01, 2, 0,01, 0,92, 0,01, 2, 1,03, 0,04, 2,02, 0,01, 0,8, -0,03, 1,91, 1,03, 0,03, 1,88, 0,01, 0,75, -0,04, 1,88, 0,64, -0,07, 1,9, 0,01), (1,133, 0,66, -0,12, 1,13, 0,69, -0,02, 2,1, 0, 0,68, -0,06, 1,74, 0,69, -0,02, 2,1, 0,02, 0,9, 0, 1,75, 0,8, -0,02, 1,79, 0,01, 0,8, -0,02, 1,79, 0,93, 0,03, 1,93, 0,01, 0,93, 0,03, 1,93, 0,82, 0,01, 2,04, 0,01, 0,82, 0,01, 2,04, 0,92, 0,04, 2,07, 0,01, 0,7, -0,03, 1,94, 0,93, 0,03, 1,93, 0,01, 0,66, -0,05, 1,91, 0,54, -0,08, 1,91, 0,01), (1,146, 0,64, -0,13, 1,15, 0,6, -0,05, 2,12, 0, 0,61, -0,08, 1,76, 0,6, -0,05, 2,12, 0,02, 0,84, -0,02, 1,79, 0,73, -0,05, 1,82, 0,01, 0,73, -0,05, 1,82, 0,86, 0, 1,97, 0,01, 0,86, 0, 1,97, 0,73, -0,02, 2,07, 0,01, 0,73, -0,02, 2,07, 0,83, 0, 2,11, 0,01, 0,62, -0,06, 1,96, 0,86, 0, 1,97, 0,01, 0,59, -0,07, 1,92, 0,47, -0,1, 1,92, 0,01), (1,158, 0,62, -0,14, 1,16, 0,5, -0,08, 2,14, 0, 0,55, -0,1, 1,78, 0,5, -0,08, 2,14, 0,02, 0,77, -0,05, 1,82, 0,66, -0,07, 1,84, 0,01, 0,66, -0,07, 1,84, 0,78, -0,03, 2, 0,01, 0,78, -0,03, 2, 0,65, -0,05, 2,1, 0,01, 0,65, -0,05, 2,1, 0,74, -0,03, 2,14, 0,01, 0,54, -0,08, 1,98, 0,78, -0,03, 2, 0,01, 0,51, -0,09, 1,94, 0,39, -0,12, 1,92, 0,01), (1,171, 0,59, -0,16, 1,19, 0,4, -0,12, 2,15, 0, 0,47, -0,14, 1,79, 0,4, -0,12, 2,15, 0,02, 0,69, -0,09, 1,86, 0,58, -0,11, 1,87, 0,01, 0,58, -0,11, 1,87, 0,68, -0,08, 2,04, 0,01, 0,68, -0,08, 2,04, 0,54, -0,1, 2,12, 0,01, 0,54, -0,1, 2,12, 0,63, -0,08, 2,17, 0,01, 0,45, -0,12, 1,99, 0,68, -0,08, 2,04, 0,01, 0,42, -0,13, 1,95, 0,3, -0,15, 1,92, 0,01), (1,179, 0,58, -0,2, 1,19, 0,32, -0,19, 2,14, 0, 0,42, -0,19, 1,79, 0,32, -0,19, 2,14, 0,02, 0,63, -0,17, 1,87, 0,52, -0,18, 1,87, 0,01, 0,52, -0,18, 1,87, 0,61, -0,16, 2,05, 0,01, 0,61, -0,16, 2,05, 0,47, -0,17, 2,12, 0,01, 0,47, -0,17, 2,12, 0,55, -0,16, 2,18, 0,01, 0,38, -0,19, 1,98, 0,61, -0,16, 2,05, 0,01, 0,35, -0,19, 1,94, 0,23, -0,21, 1,91, 0,01), (1,188, 0,54, -0,22, 1,22, 0,22, -0,23, 2,14, 0, 0,34, -0,23, 1,8, 0,22, -0,23, 2,14, 0,02, 0,55, -0,21, 1,9, 0,43, -0,22, 1,89, 0,01, 0,43, -0,22, 1,89, 0,52, -0,21, 2,08, 0,01, 0,52, -0,21, 2,08, 0,37, -0,22, 2,14, 0,01, 0,37, -0,22, 2,14, 0,45, -0,21, 2,21, 0,01, 0,29, -0,23, 2, 0,52, -0,21, 2,08, 0,01, 0,26, -0,23, 1,95, 0,15, -0,24, 1,91, 0,01), (1,196, 0,51, -0,24, 1,25, 0,11, -0,26, 2,14, 0, 0,26, -0,25, 1,81, 0,11, -0,26, 2,14, 0,02, 0,46, -0,25, 1,92, 0,34, -0,25, 1,91, 0,01, 0,34, -0,25, 1,91, 0,41, -0,26, 2,1, 0,01, 0,41, -0,26, 2,1, 0,26, -0,26, 2,15, 0,01, 0,26, -0,26, 2,15, 0,34, -0,26, 2,22, 0,01, 0,19, -0,26, 2, 0,41, -0,26, 2,1, 0,01, 0,17, -0,26, 1,95, 0,06, -0,26, 1,9, 0,01), (1,206, 0,47, -0,25, 1,27, 0,02, -0,28, 2,14, 0, 0,19, -0,27, 1,82, 0,02, -0,28, 2,14, 0,02, 0,38, -0,28, 1,94, 0,27, -0,28, 1,92, 0,01, 0,27, -0,28, 1,92, 0,33, -0,29, 2,11, 0,01, 0,33, -0,29, 2,11, 0,17, -0,29, 2,15, 0,01, 0,17, -0,29, 2,15, 0,24, -0,29, 2,23, 0,01, 0,11, -0,28, 2, 0,33, -0,29, 2,11, 0,01, 0,09, -0,28, 1,95, -0,02, -0,27, 1,9, 0,01), (1,223, 0,43, -0,26, 1,29, -0,08, -0,29, 2,13, 0, 0,11, -0,28, 1,82, -0,08, -0,29, 2,13, 0,02, 0,29, -0,3, 1,96, 0,18, -0,29, 1,93, 0,01, 0,18, -0,29, 1,93, 0,23, -0,31, 2,12, 0,01, 0,23, -0,31, 2,12, 0,07, -0,3, 2,15, 0,01, 0,07, -0,3, 2,15, 0,13, -0,31, 2,24, 0,01, 0,02, -0,29, 2, 0,23, -0,31, 2,12, 0,01, 0,01, -0,29, 1,95, -0,1, -0,28, 1,88, 0,01), (1,238, 0,39, -0,27, 1,32, -0,19, -0,29, 2,11, 0, 0,03, -0,28, 1,82, -0,19, -0,29, 2,11, 0,02, 0,2, -0,31, 1,97, 0,09, -0,3, 1,93, 0,01, 0,09, -0,3, 1,93, 0,12, -0,32, 2,13, 0,01, 0,12, -0,32, 2,13, -0,04, -0,31, 2,15, 0,01, -0,04, -0,31, 2,15, 0,02, -0,32, 2,24, 0,01, -0,07, -0,29, 1,99, 0,12, -0,32, 2,13, 0,01, -0,09, -0,29, 1,94, -0,19, -0,27, 1,87, 0,01), (1,246, 0,35, -0,28, 1,34, -0,27, -0,28, 2,1, 0, -0,04, -0,28, 1,82, -0,27, -0,28, 2,1, 0,02, 0,12, -0,31, 1,98, 0,02, -0,29, 1,94, 0,01, 0,02, -0,29, 1,94, 0,03, -0,31, 2,14, 0,01, 0,03, -0,31, 2,14, -0,13, -0,3, 2,14, 0,01, -0,13, -0,3, 2,14, -0,08, -0,31, 2,23, 0,01, -0,15, -0,28, 1,99, 0,03, -0,31, 2,14, 0,01, -0,16, -0,27, 1,93, -0,26, -0,26, 1,85, 0,01), (1,256, 0,31, -0,28, 1,37, -0,37, -0,25, 2,07, 0, -0,12, -0,26, 1,82, -0,37, -0,25, 2,07, 0,02, 0,03, -0,3, 1,99, -0,08, -0,28, 1,94, 0,01, -0,08, -0,28, 1,94, -0,08, -0,3, 2,14, 0,01, -0,08, -0,3, 2,14, -0,24, -0,28, 2,13, 0,01, -0,24, -0,28, 2,13, -0,19, -0,3, 2,23, 0,01, -0,25, -0,26, 1,97, -0,08, -0,3, 2,14, 0,01, -0,25, -0,26, 1,92, -0,34, -0,23, 1,83, 0,01), (1,267, 0,26, -0,29, 1,39, -0,47, -0,22, 2,04, 0, -0,2, -0,25, 1,81, -0,47, -0,22, 2,04, 0,02, -0,07, -0,29, 1,99, -0,17, -0,27, 1,93, 0,01, -0,17, -0,27, 1,93, -0,18, -0,29, 2,13, 0,01, -0,18, -0,29, 2,13, -0,34, -0,25, 2,11, 0,01, -0,34, -0,25, 2,11, -0,3, -0,27, 2,21, 0,01, -0,34, -0,24, 1,95, -0,18, -0,29, 2,13, 0,01, -0,34, -0,23, 1,9, -0,42, -0,21, 1,81, 0,01), (1,292, 0,22, -0,29, 1,42, -0,55, -0,19, 2,01, 0, -0,27, -0,23, 1,8, -0,55, -0,19, 2,01, 0,02, -0,15, -0,28, 1,99, -0,24, -0,25, 1,92, 0,01, -0,24, -0,25, 1,92, -0,27, -0,27, 2,12, 0,01, -0,27, -0,27, 2,12, -0,43, -0,23, 2,09, 0,01, -0,43, -0,23, 2,09, -0,4, -0,25, 2,19, 0,01, -0,41, -0,21, 1,93, -0,27, -0,27, 2,12, 0,01, -0,41, -0,21, 1,88, -0,48, -0,18, 1,78, 0,01), (1,323, 0,17, -0,29, 1,44, -0,64, -0,15, 1,98, 0, -0,34, -0,2, 1,78, -0,64, -0,15, 1,98, 0,02, -0,24, -0,26, 1,98, -0,32, -0,23, 1,91, 0,01, -0,32, -0,23, 1,91, -0,37, -0,24, 2,11, 0,01, -0,37, -0,24, 2,11, -0,52, -0,19, 2,07, 0,01, -0,52, -0,19, 2,07, -0,5, -0,21, 2,17, 0,01, -0,49, -0,18, 1,91, -0,37, -0,24, 2,11, 0,01, -0,48, -0,18, 1,86, -0,55, -0,15, 1,75, 0,01), (1,392, 0,16, -0,31, 1,41, -0,57, -0,09, 2,03, 0, -0,31, -0,17, 1,8, -0,57, -0,09, 2,03, 0,02, -0,2, -0,25, 1,99, -0,28, -0,2, 1,93, 0,01, -0,28, -0,2, 1,93, -0,31, -0,22, 2,12, 0,01, -0,31, -0,22, 2,12, -0,46, -0,15, 2,1, 0,01, -0,46, -0,15, 2,1, -0,43, -0,18, 2,2, 0,01, -0,44, -0,13, 1,94, -0,31, -0,22, 2,12, 0,01, -0,44, -0,13, 1,89, -0,5, -0,08, 1,79, 0,01), (1,423, 0,17, -0,31, 1,37, -0,49, -0,08, 2,07, 0, -0,25, -0,16, 1,81, -0,49, -0,08, 2,07, 0,02, -0,12, -0,25, 1,98, -0,21, -0,2, 1,93, 0,01, -0,21, -0,2, 1,93, -0,23, -0,22, 2,13, 0,01, -0,23, -0,22, 2,13, -0,37, -0,15, 2,12, 0,01, -0,37, -0,15, 2,12, -0,33, -0,18, 2,22, 0,01, -0,37, -0,13, 1,96, -0,23, -0,22, 2,13, 0,01, -0,37, -0,12, 1,91, -0,44, -0,07, 1,82, 0,01), (1,444, 0,18, -0,32, 1,33, -0,4, -0,07, 2,09, 0, -0,18, -0,16, 1,81, -0,4, -0,07, 2,09, 0,02, -0,04, -0,25, 1,97, -0,14, -0,2, 1,93, 0,01, -0,14, -0,2, 1,93, -0,13, -0,22, 2,13, 0,01, -0,13, -0,22, 2,13, -0,27, -0,14, 2,13, 0,01, -0,27, -0,14, 2,13, -0,23, -0,18, 2,23, 0,01, -0,29, -0,12, 1,98, -0,13, -0,22, 2,13, 0,01, -0,29, -0,11, 1,92, -0,37, -0,06, 1,84, 0,01), (1,458, 0,19, -0,31, 1,29, -0,31, -0,07, 2,1, 0, -0,12, -0,16, 1,8, -0,31, -0,07, 2,1, 0,02, 0,03, -0,24, 1,95, -0,07, -0,19, 1,91, 0,01, -0,07, -0,19, 1,91, -0,04, -0,21, 2,11, 0,01, -0,04, -0,21, 2,11, -0,18, -0,14, 2,13, 0,01, -0,18, -0,14, 2,13, -0,13, -0,17, 2,22, 0,01, -0,21, -0,11, 1,98, -0,04, -0,21, 2,11, 0,01, -0,22, -0,11, 1,92, -0,31, -0,06, 1,85, 0,01), (1,477, 0,2, -0,31, 1,25, -0,23, -0,06, 2,1, 0, -0,07, -0,15, 1,79, -0,23, -0,06, 2,1, 0,02, 0,1, -0,23, 1,92, 0, -0,18, 1,9, 0,01, 0, -0,18, 1,9, 0,05, -0,2, 2,09, 0,01, 0,05, -0,2, 2,09, -0,09, -0,13, 2,12, 0,01, -0,09, -0,13, 2,12, -0,03, -0,15, 2,2, 0,01, -0,14, -0,11, 1,97, 0,05, -0,2, 2,09, 0,01, -0,16, -0,1, 1,92, -0,25, -0,05, 1,85, 0,01), (1,506, 0,2, -0,27, 1,25, -0,14, -0,02, 2,13, 0, -0,02, -0,11, 1,81, -0,14, -0,02, 2,13, 0,02, 0,17, -0,18, 1,92, 0,07, -0,14, 1,91, 0,01, 0,07, -0,14, 1,91, 0,13, -0,15, 2,09, 0,01, 0,13, -0,15, 2,09, -0,01, -0,08, 2,14, 0,01, -0,01, -0,08, 2,14, 0,07, -0,11, 2,22, 0,01, -0,07, -0,07, 1,99, 0,13, -0,15, 2,09, 0,01, -0,09, -0,06, 1,94, -0,2, -0,02, 1,89, 0,01), (1,527, 0,2, -0,25, 1,23, -0,05, -0,03, 2,15, 0, 0,04, -0,11, 1,81, -0,05, -0,03, 2,15, 0,02, 0,25, -0,17, 1,9, 0,14, -0,13, 1,9, 0,01, 0,14, -0,13, 1,9, 0,23, -0,14, 2,08, 0,01, 0,23, -0,14, 2,08, 0,09, -0,08, 2,14, 0,01, 0,09, -0,08, 2,14, 0,17, -0,1, 2,21, 0,01, 0,01, -0,07, 2, 0,23, -0,14, 2,08, 0,01, -0,02, -0,06, 1,95, -0,13, -0,03, 1,91, 0,01), (1,563, 0,2, -0,24, 1,22, 0,04, -0,05, 2,17, 0, 0,1, -0,12, 1,82, 0,04, -0,05, 2,17, 0,02, 0,31, -0,17, 1,89, 0,2, -0,14, 1,9, 0,01, 0,2, -0,14, 1,9, 0,31, -0,15, 2,07, 0,01, 0,31, -0,15, 2,07, 0,18, -0,09, 2,14, 0,01, 0,18, -0,09, 2,14, 0,27, -0,11, 2,2, 0,01, 0,09, -0,08, 2,01, 0,31, -0,15, 2,07, 0,01, 0,05, -0,08, 1,97, -0,06, -0,05, 1,94, 0,01), (1,592, 0,21, -0,24, 1,23, 0,11, -0,11, 2,19, 0, 0,15, -0,16, 1,84, 0,11, -0,11, 2,19, 0,02, 0,37, -0,22, 1,89, 0,26, -0,18, 1,91, 0,01, 0,26, -0,18, 1,91, 0,38, -0,2, 2,07, 0,01, 0,38, -0,2, 2,07, 0,25, -0,16, 2,16, 0,01, 0,25, -0,16, 2,16, 0,34, -0,18, 2,21, 0,01, 0,15, -0,14, 2,04, 0,38, -0,2, 2,07, 0,01, 0,11, -0,13, 2, -0,01, -0,1, 1,98, 0,01), (1,64, 0,23, -0,24, 1,24, 0,16, -0,2, 2,21, 0, 0,19, -0,21, 1,86, 0,16, -0,2, 2,21, 0,02, 0,41, -0,26, 1,89, 0,3, -0,24, 1,92, 0,01, 0,3, -0,24, 1,92, 0,43, -0,26, 2,07, 0,01, 0,43, -0,26, 2,07, 0,3, -0,23, 2,17, 0,01, 0,3, -0,23, 2,17, 0,4, -0,25, 2,21, 0,01, 0,19, -0,21, 2,05, 0,43, -0,26, 2,07, 0,01, 0,16, -0,2, 2,02, 0,04, -0,17, 2,01, 0,01); s 1,7 |  |  |  |  |  |  |  |  |  |  |  |  |  |
| held:FIGHTER:greatsword | bahn (0, 0,27, -0,28, 1,19, 0,2, -0,34, 2,42, 0,04), (0,117, 0,28, -0,3, 1,15, 0,25, -0,42, 2,38, 0,04), (0,167, 0,28, -0,31, 1,09, 0,31, -0,48, 2,31, 0,04), (0,2, 0,28, -0,32, 1,03, 0,37, -0,54, 2,25, 0,04), (0,225, 0,29, -0,32, 0,98, 0,43, -0,6, 2,18, 0,04), (0,248, 0,3, -0,33, 0,93, 0,49, -0,66, 2,11, 0,04), (0,267, 0,31, -0,34, 0,89, 0,54, -0,73, 2,04, 0,04), (0,283, 0,31, -0,35, 0,85, 0,58, -0,81, 1,97, 0,04), (0,298, 0,32, -0,35, 0,81, 0,61, -0,88, 1,9, 0,04), (0,308, 0,32, -0,36, 0,79, 0,63, -0,95, 1,83, 0,04), (0,325, 0,34, -0,35, 0,79, 0,68, -1,03, 1,77, 0,04), (0,335, 0,34, -0,35, 0,77, 0,7, -1,1, 1,7, 0,04), (0,346, 0,35, -0,35, 0,75, 0,73, -1,16, 1,62, 0,04), (0,356, 0,36, -0,36, 0,73, 0,75, -1,22, 1,53, 0,04), (0,367, 0,37, -0,36, 0,72, 0,76, -1,28, 1,45, 0,04), (0,385, 0,39, -0,36, 0,72, 0,81, -1,33, 1,37, 0,04), (0,431, 0,46, -0,38, 0,75, 0,86, -1,41, 1,32, 0,04), (0,452, 0,5, -0,4, 0,81, 0,83, -1,42, 1,43, 0,04), (0,471, 0,53, -0,42, 0,86, 0,78, -1,43, 1,54, 0,04), (0,481, 0,55, -0,43, 0,9, 0,73, -1,42, 1,63, 0,04), (0,492, 0,56, -0,44, 0,95, 0,67, -1,41, 1,72, 0,04), (0,502, 0,57, -0,45, 0,99, 0,62, -1,39, 1,81, 0,04), (0,51, 0,57, -0,46, 1,04, 0,56, -1,35, 1,9, 0,04), (0,519, 0,57, -0,46, 1,08, 0,5, -1,3, 1,99, 0,04), (0,529, 0,58, -0,5, 1,12, 0,42, -1,28, 2,08, 0,04), (0,538, 0,57, -0,5, 1,17, 0,35, -1,21, 2,16, 0,04), (0,544, 0,57, -0,49, 1,21, 0,29, -1,14, 2,23, 0,04), (0,55, 0,56, -0,49, 1,25, 0,22, -1,08, 2,29, 0,04), (0,556, 0,55, -0,48, 1,29, 0,16, -1,01, 2,35, 0,04), (0,563, 0,54, -0,47, 1,33, 0,1, -0,93, 2,39, 0,04), (0,569, 0,53, -0,46, 1,37, 0,03, -0,85, 2,43, 0,04), (0,575, 0,52, -0,46, 1,4, -0,03, -0,77, 2,47, 0,04), (0,581, 0,5, -0,45, 1,44, -0,1, -0,68, 2,5, 0,04), (0,588, 0,49, -0,44, 1,47, -0,16, -0,58, 2,51, 0,04), (0,594, 0,48, -0,43, 1,5, -0,23, -0,49, 2,52, 0,04), (0,6, 0,46, -0,42, 1,53, -0,29, -0,4, 2,52, 0,04), (0,606, 0,45, -0,41, 1,56, -0,34, -0,3, 2,51, 0,04), (0,613, 0,44, -0,4, 1,59, -0,4, -0,22, 2,49, 0,04), (0,619, 0,42, -0,4, 1,62, -0,45, -0,13, 2,47, 0,04), (0,625, 0,41, -0,39, 1,65, -0,49, -0,04, 2,43, 0,04), (0,631, 0,39, -0,38, 1,68, -0,54, 0,04, 2,39, 0,04), (0,64, 0,37, -0,37, 1,71, -0,58, 0,14, 2,32, 0,04), (0,648, 0,35, -0,36, 1,74, -0,61, 0,24, 2,25, 0,04), (0,656, 0,33, -0,34, 1,78, -0,63, 0,33, 2,17, 0,04), (0,665, 0,32, -0,33, 1,81, -0,64, 0,41, 2,08, 0,04), (0,673, 0,3, -0,32, 1,84, -0,65, 0,47, 2, 0,04), (0,681, 0,28, -0,31, 1,87, -0,64, 0,52, 1,91, 0,04), (0,692, 0,25, -0,3, 1,9, -0,63, 0,57, 1,8, 0,04), (0,702, 0,23, -0,28, 1,93, -0,6, 0,62, 1,7, 0,04), (0,715, 0,2, -0,26, 1,96, -0,57, 0,64, 1,59, 0,04), (0,727, 0,17, -0,24, 1,99, -0,53, 0,65, 1,49, 0,04), (0,738, 0,16, -0,19, 1,98, -0,5, 0,67, 1,38, 0,04), (0,756, 0,12, -0,19, 2,04, -0,47, 0,61, 1,3, 0,04), (0,779, 0,08, -0,16, 2,06, -0,47, 0,56, 1,21, 0,04), (0,806, 0,03, -0,13, 2,07, -0,54, 0,5, 1,17, 0,04), (0,833, -0,01, -0,12, 2,08, -0,64, 0,46, 1,18, 0,04), (0,854, -0,05, -0,11, 2,09, -0,73, 0,46, 1,23, 0,04), (0,877, -0,08, -0,11, 2,09, -0,83, 0,45, 1,28, 0,04), (0,9, -0,12, -0,1, 2,1, -0,92, 0,44, 1,33, 0,04), (0,927, -0,16, -0,1, 2,09, -1,02, 0,41, 1,36, 0,04), (0,956, -0,2, -0,09, 2,07, -1,12, 0,36, 1,37, 0,04), (0,987, -0,24, -0,07, 2,04, -1,2, 0,3, 1,35, 0,04), (1,019, -0,27, -0,06, 1,99, -1,26, 0,23, 1,3, 0,04), (1,052, -0,3, -0,05, 1,93, -1,32, 0,16, 1,26, 0,04), (1,088, -0,31, -0,04, 1,86, -1,38, 0,07, 1,23, 0,04), (1,121, -0,3, -0,05, 1,79, -1,42, -0,01, 1,28, 0,04), (1,146, -0,26, -0,06, 1,75, -1,44, -0,07, 1,36, 0,04), (1,167, -0,22, -0,07, 1,71, -1,43, -0,11, 1,46, 0,04), (1,179, -0,18, -0,07, 1,69, -1,41, -0,14, 1,56, 0,04), (1,192, -0,13, -0,07, 1,67, -1,37, -0,16, 1,66, 0,04), (1,204, -0,08, -0,08, 1,65, -1,31, -0,19, 1,76, 0,04), (1,212, -0,03, -0,08, 1,63, -1,25, -0,2, 1,85, 0,04), (1,221, 0,01, -0,08, 1,61, -1,18, -0,21, 1,93, 0,04), (1,229, 0,06, -0,08, 1,59, -1,1, -0,23, 2,01, 0,04), (1,238, 0,11, -0,08, 1,56, -1, -0,23, 2,09, 0,04), (1,244, 0,15, -0,08, 1,54, -0,92, -0,24, 2,15, 0,04), (1,25, 0,19, -0,08, 1,51, -0,82, -0,24, 2,21, 0,04), (1,256, 0,23, -0,08, 1,48, -0,72, -0,25, 2,26, 0,04), (1,263, 0,27, -0,08, 1,45, -0,61, -0,25, 2,3, 0,04), (1,269, 0,31, -0,08, 1,41, -0,49, -0,25, 2,35, 0,04), (1,273, 0,34, -0,08, 1,39, -0,39, -0,25, 2,38, 0,04), (1,277, 0,37, -0,08, 1,37, -0,29, -0,26, 2,4, 0,04), (1,281, 0,4, -0,09, 1,34, -0,19, -0,26, 2,42, 0,04), (1,285, 0,42, -0,09, 1,31, -0,08, -0,26, 2,43, 0,04), (1,29, 0,45, -0,09, 1,28, 0,02, -0,26, 2,43, 0,04), (1,294, 0,47, -0,09, 1,25, 0,13, -0,27, 2,43, 0,04), (1,298, 0,49, -0,09, 1,22, 0,24, -0,27, 2,42, 0,04), (1,302, 0,52, -0,09, 1,18, 0,36, -0,27, 2,4, 0,04), (1,306, 0,54, -0,09, 1,15, 0,48, -0,27, 2,38, 0,04), (1,31, 0,56, -0,09, 1,12, 0,61, -0,26, 2,35, 0,04), (1,315, 0,57, -0,09, 1,08, 0,72, -0,26, 2,3, 0,04), (1,319, 0,59, -0,09, 1,05, 0,84, -0,25, 2,25, 0,04), (1,323, 0,6, -0,09, 1,01, 0,95, -0,25, 2,19, 0,04), (1,329, 0,59, -0,07, 0,98, 1,07, -0,21, 2,11, 0,04), (1,333, 0,59, -0,06, 0,95, 1,17, -0,2, 2,04, 0,04), (1,337, 0,6, -0,05, 0,92, 1,28, -0,16, 1,95, 0,04), (1,342, 0,6, -0,04, 0,89, 1,38, -0,13, 1,85, 0,04), (1,346, 0,6, -0,04, 0,87, 1,48, -0,09, 1,75, 0,04), (1,35, 0,61, -0,03, 0,84, 1,56, -0,06, 1,64, 0,04), (1,354, 0,6, -0,03, 0,82, 1,62, -0,04, 1,52, 0,04), (1,358, 0,6, -0,02, 0,79, 1,68, -0,02, 1,41, 0,04), (1,363, 0,6, -0,02, 0,77, 1,73, -0,01, 1,3, 0,04), (1,367, 0,6, -0,02, 0,76, 1,76, 0, 1,2, 0,04), (1,371, 0,6, -0,02, 0,73, 1,79, 0, 1,1, 0,04), (1,377, 0,6, -0,01, 0,7, 1,81, 0,01, 0,96, 0,04), (1,381, 0,59, 0, 0,68, 1,82, 0,02, 0,86, 0,04), (1,388, 0,59, 0, 0,64, 1,83, 0,02, 0,72, 0,04), (1,394, 0,58, 0,01, 0,61, 1,82, 0,03, 0,58, 0,04), (1,4, 0,57, 0,01, 0,59, 1,81, 0,03, 0,45, 0,04), (1,41, 0,56, 0,02, 0,55, 1,78, 0,03, 0,34, 0,04), (1,421, 0,55, 0,03, 0,52, 1,75, 0,03, 0,23, 0,04), (1,431, 0,53, 0,04, 0,49, 1,72, 0,03, 0,12, 0,04), (1,458, 0,51, 0,08, 0,43, 1,68, 0,04, 0,02, 0,04), (1,49, 0,54, 0,1, 0,37, 1,75, 0,09, 0,08, 0,04), (1,508, 0,57, 0,1, 0,36, 1,8, 0,09, 0,17, 0,04), (1,525, 0,59, 0,1, 0,37, 1,82, 0,05, 0,26, 0,04), (1,544, 0,61, 0,09, 0,4, 1,84, 0,01, 0,36, 0,04), (1,558, 0,62, 0,08, 0,42, 1,86, -0,01, 0,46, 0,04), (1,575, 0,64, 0,08, 0,44, 1,86, -0,04, 0,57, 0,04), (1,59, 0,65, 0,07, 0,47, 1,87, -0,06, 0,68, 0,04), (1,604, 0,67, 0,06, 0,49, 1,86, -0,08, 0,79, 0,04), (1,617, 0,68, 0,06, 0,52, 1,85, -0,1, 0,89, 0,04), (1,629, 0,69, 0,05, 0,54, 1,83, -0,11, 0,99, 0,04), (1,646, 0,71, 0,03, 0,54, 1,81, -0,15, 1,09, 0,04), (1,658, 0,72, 0,03, 0,57, 1,78, -0,16, 1,19, 0,04), (1,671, 0,72, 0,02, 0,61, 1,74, -0,16, 1,29, 0,04), (1,683, 0,73, 0,02, 0,64, 1,7, -0,17, 1,39, 0,04), (1,696, 0,73, 0,02, 0,67, 1,65, -0,18, 1,49, 0,04), (1,708, 0,74, 0,01, 0,7, 1,6, -0,19, 1,58, 0,04), (1,721, 0,74, 0,01, 0,74, 1,54, -0,19, 1,66, 0,04), (1,733, 0,74, 0,01, 0,77, 1,48, -0,19, 1,74, 0,04), (1,746, 0,73, 0, 0,81, 1,42, -0,2, 1,82, 0,04), (1,76, 0,73, 0, 0,84, 1,34, -0,2, 1,9, 0,04), (1,775, 0,72, 0, 0,88, 1,26, -0,2, 1,98, 0,04), (1,79, 0,71, -0,01, 0,92, 1,18, -0,21, 2,05, 0,04), (1,804, 0,7, -0,01, 0,95, 1,1, -0,21, 2,11, 0,04), (1,819, 0,69, -0,01, 0,99, 1,01, -0,21, 2,17, 0,04), (1,835, 0,67, -0,02, 1,03, 0,92, -0,21, 2,22, 0,04), (1,852, 0,65, -0,02, 1,06, 0,83, -0,22, 2,27, 0,04), (1,869, 0,63, -0,02, 1,1, 0,73, -0,22, 2,32, 0,04), (1,89, 0,6, -0,03, 1,14, 0,62, -0,22, 2,36, 0,04), (1,91, 0,57, -0,03, 1,18, 0,52, -0,22, 2,4, 0,04), (1,931, 0,54, -0,04, 1,21, 0,42, -0,22, 2,43, 0,04), (1,954, 0,51, -0,05, 1,25, 0,32, -0,22, 2,46, 0,04), (1,981, 0,47, -0,06, 1,28, 0,22, -0,22, 2,49, 0,04), (2,01, 0,43, -0,08, 1,31, 0,12, -0,21, 2,5, 0,04), (2,048, 0,39, -0,1, 1,34, 0,02, -0,21, 2,51, 0,04), (2,119, 0,34, -0,14, 1,35, -0,08, -0,19, 2,51, 0,04); s 2,2 | bahn (0, 0,27, -0,28, 1,2, 0,18, -0,35, 2,43, 0,04), (0,081, 0,24, -0,3, 1,2, 0,08, -0,38, 2,43, 0,04), (0,133, 0,22, -0,31, 1,2, -0,02, -0,41, 2,42, 0,04), (0,179, 0,19, -0,34, 1,18, -0,09, -0,47, 2,38, 0,04), (0,217, 0,16, -0,36, 1,16, -0,14, -0,56, 2,35, 0,04), (0,242, 0,14, -0,38, 1,15, -0,2, -0,64, 2,31, 0,04), (0,271, 0,1, -0,4, 1,14, -0,28, -0,7, 2,28, 0,04), (0,285, 0,07, -0,42, 1,14, -0,38, -0,73, 2,25, 0,04), (0,298, 0,04, -0,43, 1,14, -0,48, -0,75, 2,22, 0,04), (0,317, 0,01, -0,43, 1,15, -0,58, -0,72, 2,2, 0,04), (0,335, -0,02, -0,44, 1,16, -0,69, -0,67, 2,18, 0,04), (0,344, -0,04, -0,44, 1,18, -0,78, -0,6, 2,16, 0,04), (0,352, -0,07, -0,44, 1,19, -0,86, -0,51, 2,14, 0,04), (0,36, -0,09, -0,44, 1,21, -0,94, -0,42, 2,12, 0,04), (0,369, -0,12, -0,43, 1,22, -1, -0,33, 2,09, 0,04), (0,381, -0,13, -0,43, 1,24, -1,03, -0,23, 2,07, 0,04), (0,394, -0,15, -0,42, 1,26, -1,07, -0,12, 2,05, 0,04), (0,404, -0,17, -0,4, 1,28, -1,08, 0, 2,02, 0,04), (0,41, -0,18, -0,39, 1,3, -1,09, 0,11, 1,99, 0,04), (0,417, -0,2, -0,38, 1,32, -1,08, 0,22, 1,96, 0,04), (0,423, -0,21, -0,36, 1,34, -1,07, 0,32, 1,91, 0,04), (0,429, -0,22, -0,35, 1,36, -1,06, 0,42, 1,87, 0,04), (0,438, -0,23, -0,33, 1,38, -1,03, 0,51, 1,82, 0,04), (0,452, -0,24, -0,31, 1,41, -0,99, 0,6, 1,78, 0,04), (0,465, -0,25, -0,29, 1,42, -0,95, 0,68, 1,73, 0,04), (0,475, -0,24, -0,27, 1,45, -0,89, 0,76, 1,68, 0,04), (0,483, -0,24, -0,25, 1,47, -0,83, 0,83, 1,63, 0,04), (0,494, -0,24, -0,23, 1,5, -0,75, 0,9, 1,55, 0,04), (0,508, -0,23, -0,21, 1,52, -0,68, 0,95, 1,48, 0,04), (0,529, -0,22, -0,2, 1,54, -0,61, 0,97, 1,41, 0,04), (0,544, -0,17, -0,16, 1,56, -0,54, 1,01, 1,35, 0,04), (0,558, -0,14, -0,13, 1,58, -0,48, 1,02, 1,27, 0,04), (0,608, -0,05, -0,09, 1,62, -0,51, 0,98, 1,2, 0,04), (0,625, 0,01, -0,07, 1,63, -0,6, 0,93, 1,24, 0,04), (0,635, 0,06, -0,09, 1,66, -0,65, 0,88, 1,32, 0,04), (0,644, 0,11, -0,08, 1,65, -0,68, 0,85, 1,42, 0,04), (0,652, 0,16, -0,07, 1,64, -0,69, 0,82, 1,52, 0,04), (0,66, 0,22, -0,05, 1,63, -0,69, 0,79, 1,62, 0,04), (0,671, 0,27, -0,04, 1,61, -0,67, 0,76, 1,73, 0,04), (0,681, 0,31, -0,04, 1,6, -0,64, 0,73, 1,83, 0,04), (0,692, 0,35, -0,03, 1,58, -0,59, 0,7, 1,93, 0,04), (0,702, 0,4, -0,03, 1,56, -0,51, 0,67, 2,05, 0,04), (0,706, 0,43, -0,03, 1,54, -0,43, 0,63, 2,13, 0,04), (0,71, 0,46, -0,03, 1,52, -0,35, 0,6, 2,21, 0,04), (0,715, 0,49, -0,03, 1,5, -0,26, 0,56, 2,29, 0,04), (0,719, 0,52, -0,03, 1,47, -0,16, 0,52, 2,35, 0,04), (0,723, 0,55, -0,03, 1,45, -0,05, 0,49, 2,4, 0,04), (0,727, 0,57, -0,03, 1,42, 0,07, 0,45, 2,44, 0,04), (0,731, 0,6, -0,03, 1,39, 0,18, 0,41, 2,47, 0,04), (0,735, 0,62, -0,03, 1,37, 0,28, 0,38, 2,49, 0,04), (0,742, 0,64, -0,04, 1,34, 0,4, 0,35, 2,49, 0,04), (0,748, 0,66, -0,04, 1,31, 0,51, 0,32, 2,49, 0,04), (0,754, 0,68, -0,04, 1,28, 0,63, 0,29, 2,47, 0,04), (0,76, 0,7, -0,04, 1,25, 0,74, 0,26, 2,45, 0,04), (0,767, 0,71, -0,04, 1,21, 0,86, 0,23, 2,41, 0,04), (0,771, 0,73, -0,05, 1,17, 1,01, 0,2, 2,35, 0,04), (0,775, 0,74, -0,05, 1,12, 1,16, 0,17, 2,27, 0,04), (0,779, 0,75, -0,05, 1,08, 1,3, 0,14, 2,18, 0,04), (0,783, 0,76, -0,05, 1,04, 1,43, 0,12, 2,07, 0,04), (0,788, 0,76, -0,06, 0,99, 1,54, 0,09, 1,95, 0,04), (0,792, 0,76, -0,06, 0,95, 1,64, 0,07, 1,81, 0,04), (0,796, 0,76, -0,06, 0,91, 1,73, 0,04, 1,68, 0,04), (0,8, 0,75, -0,07, 0,87, 1,8, 0,02, 1,53, 0,04), (0,808, 0,75, -0,07, 0,85, 1,84, 0,01, 1,42, 0,04), (0,819, 0,73, -0,04, 0,84, 1,87, 0,03, 1,3, 0,04), (0,827, 0,72, -0,03, 0,81, 1,9, 0,03, 1,19, 0,04), (0,835, 0,71, -0,03, 0,79, 1,92, 0,03, 1,05, 0,04), (0,84, 0,71, -0,03, 0,77, 1,93, 0,03, 0,95, 0,04), (0,846, 0,7, -0,03, 0,75, 1,94, 0,03, 0,81, 0,04), (0,85, 0,7, -0,03, 0,73, 1,93, 0,03, 0,71, 0,04), (0,856, 0,69, -0,03, 0,71, 1,92, 0,03, 0,57, 0,04), (0,862, 0,68, -0,04, 0,69, 1,89, 0,04, 0,43, 0,04), (0,869, 0,67, -0,04, 0,67, 1,86, 0,03, 0,33, 0,04), (0,885, 0,67, -0,04, 0,65, 1,84, 0, 0,22, 0,04), (0,906, 0,68, -0,05, 0,63, 1,81, -0,03, 0,12, 0,04), (0,96, 0,71, -0,07, 0,61, 1,87, -0,11, 0,17, 0,04), (0,973, 0,72, -0,07, 0,62, 1,91, -0,12, 0,28, 0,04), (0,981, 0,73, -0,07, 0,63, 1,95, -0,13, 0,4, 0,04), (0,987, 0,74, -0,08, 0,64, 1,97, -0,14, 0,5, 0,04), (0,994, 0,75, -0,08, 0,65, 1,98, -0,15, 0,6, 0,04), (1, 0,75, -0,09, 0,66, 1,99, -0,17, 0,7, 0,04), (1,01, 0,76, -0,09, 0,67, 1,99, -0,17, 0,8, 0,04), (1,021, 0,77, -0,09, 0,69, 1,98, -0,17, 0,9, 0,04), (1,031, 0,77, -0,09, 0,7, 1,97, -0,17, 1, 0,04), (1,038, 0,78, -0,1, 0,72, 1,95, -0,16, 1,11, 0,04), (1,044, 0,79, -0,12, 0,72, 1,92, -0,17, 1,22, 0,04), (1,05, 0,79, -0,13, 0,75, 1,87, -0,16, 1,35, 0,04), (1,054, 0,79, -0,13, 0,77, 1,83, -0,14, 1,44, 0,04), (1,06, 0,79, -0,13, 0,8, 1,76, -0,13, 1,57, 0,04), (1,067, 0,79, -0,13, 0,83, 1,68, -0,11, 1,69, 0,04), (1,075, 0,79, -0,13, 0,85, 1,62, -0,09, 1,77, 0,04), (1,085, 0,79, -0,13, 0,87, 1,53, -0,07, 1,86, 0,04), (1,094, 0,78, -0,14, 0,9, 1,46, -0,05, 1,93, 0,04), (1,102, 0,77, -0,14, 0,92, 1,36, -0,04, 2,01, 0,04), (1,106, 0,77, -0,14, 0,94, 1,28, -0,04, 2,07, 0,04), (1,113, 0,75, -0,15, 0,97, 1,16, -0,04, 2,14, 0,04), (1,119, 0,74, -0,15, 1,01, 1,03, -0,04, 2,21, 0,04), (1,125, 0,72, -0,16, 1,04, 0,9, -0,04, 2,26, 0,04), (1,131, 0,7, -0,16, 1,07, 0,77, -0,04, 2,3, 0,04), (1,14, 0,68, -0,16, 1,09, 0,67, -0,06, 2,33, 0,04), (1,15, 0,66, -0,17, 1,11, 0,57, -0,08, 2,35, 0,04), (1,163, 0,64, -0,18, 1,14, 0,46, -0,1, 2,36, 0,04), (1,171, 0,62, -0,19, 1,16, 0,37, -0,14, 2,38, 0,04), (1,179, 0,58, -0,21, 1,19, 0,25, -0,19, 2,39, 0,04), (1,188, 0,54, -0,22, 1,22, 0,13, -0,23, 2,39, 0,04), (1,196, 0,5, -0,24, 1,25, 0,01, -0,27, 2,38, 0,04), (1,204, 0,47, -0,25, 1,27, -0,09, -0,29, 2,37, 0,04), (1,219, 0,44, -0,26, 1,29, -0,19, -0,3, 2,35, 0,04), (1,233, 0,41, -0,27, 1,31, -0,29, -0,31, 2,33, 0,04), (1,242, 0,37, -0,27, 1,33, -0,39, -0,29, 2,31, 0,04), (1,25, 0,33, -0,28, 1,35, -0,49, -0,26, 2,28, 0,04), (1,26, 0,29, -0,29, 1,38, -0,6, -0,23, 2,24, 0,04), (1,273, 0,25, -0,29, 1,4, -0,69, -0,19, 2,21, 0,04), (1,298, 0,21, -0,29, 1,42, -0,78, -0,16, 2,16, 0,04), (1,325, 0,17, -0,29, 1,44, -0,86, -0,11, 2,12, 0,04), (1,383, 0,15, -0,3, 1,42, -0,8, -0,04, 2,17, 0,04), (1,408, 0,16, -0,31, 1,39, -0,71, -0,02, 2,23, 0,04), (1,435, 0,17, -0,31, 1,36, -0,61, -0,01, 2,27, 0,04), (1,45, 0,19, -0,32, 1,32, -0,5, -0,01, 2,3, 0,04), (1,465, 0,2, -0,31, 1,27, -0,39, 0,01, 2,32, 0,04), (1,492, 0,21, -0,31, 1,23, -0,29, 0,01, 2,32, 0,04), (1,513, 0,21, -0,31, 1,2, -0,19, -0,01, 2,33, 0,04), (1,529, 0,22, -0,3, 1,17, -0,09, -0,02, 2,33, 0,04), (1,563, 0,22, -0,3, 1,15, 0,01, -0,06, 2,35, 0,04), (1,587, 0,22, -0,3, 1,15, 0,08, -0,13, 2,37, 0,04), (1,625, 0,23, -0,29, 1,16, 0,15, -0,2, 2,39, 0,04), (1,66, 0,25, -0,28, 1,18, 0,17, -0,3, 2,42, 0,04); s 1,7 |  |  |  |  |  |  |  |  |  |  |  |  |  |
| held:FIGHTER:maul | bahn (0, 0,26, -0,25, 1,24, 0,21, -0,29, 2,12, 0, 0,22, -0,28, 1,97, 0,21, -0,29, 2,12, 0,02, 0,34, -0,3, 1,99, 0,33, -0,31, 2,1, 0,02, 0,33, -0,31, 2,1, 0,29, -0,3, 2,12, 0,02, 0,24, -0,28, 1,98, 0,34, -0,3, 1,99, 0,01, 0,2, -0,28, 1,98, 0,1, -0,26, 1,97, 0,01), (0,119, 0,27, -0,27, 1,19, 0,26, -0,36, 2,06, 0, 0,26, -0,34, 1,92, 0,26, -0,36, 2,06, 0,02, 0,38, -0,36, 1,93, 0,38, -0,37, 2,04, 0,02, 0,38, -0,37, 2,04, 0,34, -0,37, 2,06, 0,02, 0,28, -0,34, 1,93, 0,38, -0,36, 1,93, 0,01, 0,24, -0,34, 1,93, 0,14, -0,33, 1,93, 0,01), (0,175, 0,28, -0,28, 1,13, 0,31, -0,41, 2, 0, 0,31, -0,39, 1,85, 0,31, -0,41, 2, 0,02, 0,43, -0,41, 1,85, 0,43, -0,42, 1,97, 0,02, 0,43, -0,42, 1,97, 0,39, -0,42, 1,98, 0,02, 0,33, -0,39, 1,86, 0,43, -0,41, 1,85, 0,01, 0,29, -0,39, 1,86, 0,19, -0,38, 1,86, 0,01), (0,21, 0,29, -0,29, 1,07, 0,37, -0,46, 1,93, 0, 0,36, -0,43, 1,79, 0,37, -0,46, 1,93, 0,02, 0,47, -0,45, 1,78, 0,48, -0,47, 1,9, 0,02, 0,48, -0,47, 1,9, 0,45, -0,47, 1,92, 0,02, 0,38, -0,43, 1,8, 0,47, -0,45, 1,78, 0,01, 0,34, -0,43, 1,8, 0,24, -0,42, 1,81, 0,01), (0,237, 0,3, -0,29, 1,03, 0,42, -0,51, 1,88, 0, 0,4, -0,47, 1,73, 0,42, -0,51, 1,88, 0,02, 0,52, -0,49, 1,72, 0,54, -0,52, 1,83, 0,02, 0,54, -0,52, 1,83, 0,5, -0,52, 1,85, 0,02, 0,42, -0,48, 1,74, 0,52, -0,49, 1,72, 0,01, 0,38, -0,47, 1,74, 0,29, -0,46, 1,76, 0,01), (0,263, 0,32, -0,3, 0,98, 0,48, -0,57, 1,81, 0, 0,45, -0,52, 1,67, 0,48, -0,57, 1,81, 0,02, 0,57, -0,54, 1,65, 0,59, -0,58, 1,76, 0,02, 0,59, -0,58, 1,76, 0,55, -0,58, 1,78, 0,02, 0,47, -0,53, 1,67, 0,57, -0,54, 1,65, 0,01, 0,43, -0,52, 1,68, 0,34, -0,51, 1,71, 0,01), (0,281, 0,33, -0,31, 0,95, 0,52, -0,63, 1,74, 0, 0,49, -0,58, 1,61, 0,52, -0,63, 1,74, 0,02, 0,6, -0,6, 1,58, 0,63, -0,64, 1,69, 0,02, 0,63, -0,64, 1,69, 0,59, -0,64, 1,71, 0,02, 0,51, -0,58, 1,61, 0,6, -0,6, 1,58, 0,01, 0,47, -0,58, 1,62, 0,37, -0,56, 1,65, 0,01), (0,3, 0,34, -0,32, 0,91, 0,55, -0,7, 1,67, 0, 0,51, -0,64, 1,54, 0,55, -0,7, 1,67, 0,02, 0,63, -0,66, 1,51, 0,65, -0,71, 1,61, 0,02, 0,65, -0,71, 1,61, 0,62, -0,71, 1,64, 0,02, 0,53, -0,64, 1,54, 0,63, -0,66, 1,51, 0,01, 0,5, -0,64, 1,56, 0,4, -0,62, 1,59, 0,01), (0,315, 0,35, -0,33, 0,87, 0,58, -0,77, 1,6, 0, 0,54, -0,7, 1,48, 0,58, -0,77, 1,6, 0,02, 0,65, -0,72, 1,43, 0,68, -0,78, 1,53, 0,02, 0,68, -0,78, 1,53, 0,65, -0,78, 1,56, 0,02, 0,56, -0,7, 1,47, 0,65, -0,72, 1,43, 0,01, 0,53, -0,7, 1,49, 0,44, -0,68, 1,53, 0,01), (0,329, 0,36, -0,34, 0,84, 0,61, -0,84, 1,52, 0, 0,56, -0,75, 1,4, 0,61, -0,84, 1,52, 0,02, 0,67, -0,78, 1,36, 0,71, -0,84, 1,45, 0,02, 0,71, -0,84, 1,45, 0,68, -0,85, 1,48, 0,02, 0,58, -0,76, 1,4, 0,67, -0,78, 1,36, 0,01, 0,55, -0,75, 1,42, 0,46, -0,74, 1,46, 0,01), (0,342, 0,36, -0,34, 0,81, 0,63, -0,89, 1,44, 0, 0,59, -0,8, 1,34, 0,63, -0,89, 1,44, 0,02, 0,69, -0,83, 1,28, 0,73, -0,9, 1,36, 0,02, 0,73, -0,9, 1,36, 0,7, -0,9, 1,4, 0,02, 0,61, -0,81, 1,33, 0,69, -0,83, 1,28, 0,01, 0,57, -0,8, 1,35, 0,49, -0,79, 1,4, 0,01), (0,354, 0,37, -0,35, 0,78, 0,65, -0,95, 1,36, 0, 0,61, -0,85, 1,26, 0,65, -0,95, 1,36, 0,02, 0,71, -0,87, 1,2, 0,74, -0,95, 1,28, 0,02, 0,74, -0,95, 1,28, 0,72, -0,96, 1,31, 0,02, 0,63, -0,86, 1,26, 0,71, -0,87, 1,2, 0,01, 0,59, -0,85, 1,28, 0,51, -0,84, 1,33, 0,01), (0,367, 0,38, -0,35, 0,76, 0,67, -1, 1,28, 0, 0,62, -0,89, 1,19, 0,67, -1, 1,28, 0,02, 0,72, -0,91, 1,12, 0,76, -1, 1,19, 0,02, 0,76, -1, 1,19, 0,73, -1,01, 1,22, 0,02, 0,64, -0,9, 1,18, 0,72, -0,91, 1,12, 0,01, 0,61, -0,89, 1,21, 0,53, -0,88, 1,27, 0,01), (0,388, 0,4, -0,36, 0,75, 0,72, -1,04, 1,2, 0, 0,66, -0,93, 1,12, 0,72, -1,04, 1,2, 0,02, 0,75, -0,95, 1,04, 0,79, -1,04, 1,11, 0,02, 0,79, -1,04, 1,11, 0,77, -1,05, 1,14, 0,02, 0,68, -0,94, 1,11, 0,75, -0,95, 1,04, 0,01, 0,65, -0,93, 1,14, 0,58, -0,92, 1,21, 0,01), (0,442, 0,49, -0,39, 0,79, 0,76, -1,11, 1,21, 0, 0,72, -0,99, 1,14, 0,76, -1,11, 1,21, 0,02, 0,79, -1,03, 1,05, 0,83, -1,12, 1,11, 0,02, 0,83, -1,12, 1,11, 0,81, -1,13, 1,14, 0,02, 0,73, -1, 1,13, 0,79, -1,03, 1,05, 0,01, 0,71, -0,99, 1,16, 0,65, -0,97, 1,24, 0,01), (0,462, 0,53, -0,41, 0,84, 0,75, -1,13, 1,3, 0, 0,71, -1,01, 1,23, 0,75, -1,13, 1,3, 0,02, 0,79, -1,05, 1,14, 0,82, -1,14, 1,2, 0,02, 0,82, -1,14, 1,2, 0,8, -1,15, 1,24, 0,02, 0,73, -1,02, 1,21, 0,79, -1,05, 1,14, 0,01, 0,7, -1,01, 1,24, 0,64, -0,98, 1,32, 0,01), (0,477, 0,55, -0,43, 0,89, 0,71, -1,13, 1,4, 0, 0,68, -1,02, 1,31, 0,71, -1,13, 1,4, 0,02, 0,76, -1,06, 1,23, 0,79, -1,16, 1,3, 0,02, 0,79, -1,16, 1,3, 0,76, -1,15, 1,34, 0,02, 0,7, -1,03, 1,3, 0,76, -1,06, 1,23, 0,01, 0,67, -1,01, 1,33, 0,61, -0,98, 1,4, 0,01), (0,49, 0,57, -0,44, 0,94, 0,67, -1,13, 1,48, 0, 0,65, -1,01, 1,39, 0,67, -1,13, 1,48, 0,02, 0,74, -1,07, 1,32, 0,75, -1,16, 1,4, 0,02, 0,75, -1,16, 1,4, 0,73, -1,15, 1,43, 0,02, 0,67, -1,03, 1,38, 0,74, -1,07, 1,32, 0,01, 0,64, -1,01, 1,41, 0,57, -0,97, 1,47, 0,01), (0,502, 0,58, -0,46, 0,99, 0,62, -1,12, 1,57, 0, 0,62, -1,01, 1,48, 0,62, -1,12, 1,57, 0,02, 0,7, -1,06, 1,42, 0,71, -1,15, 1,49, 0,02, 0,71, -1,15, 1,49, 0,68, -1,15, 1,52, 0,02, 0,63, -1,02, 1,47, 0,7, -1,06, 1,42, 0,01, 0,6, -1, 1,49, 0,53, -0,96, 1,54, 0,01), (0,515, 0,59, -0,49, 1,04, 0,56, -1,1, 1,67, 0, 0,57, -1, 1,56, 0,56, -1,1, 1,67, 0,02, 0,66, -1,06, 1,51, 0,66, -1,14, 1,6, 0,02, 0,66, -1,14, 1,6, 0,63, -1,14, 1,63, 0,02, 0,58, -1,01, 1,56, 0,66, -1,06, 1,51, 0,01, 0,55, -1, 1,57, 0,48, -0,95, 1,62, 0,01), (0,525, 0,59, -0,49, 1,1, 0,51, -1,06, 1,76, 0, 0,52, -0,97, 1,65, 0,51, -1,06, 1,76, 0,02, 0,62, -1,03, 1,62, 0,61, -1,11, 1,71, 0,02, 0,61, -1,11, 1,71, 0,57, -1,1, 1,73, 0,02, 0,54, -0,98, 1,65, 0,62, -1,03, 1,62, 0,01, 0,51, -0,96, 1,66, 0,42, -0,91, 1,7, 0,01), (0,533, 0,58, -0,49, 1,14, 0,46, -1,02, 1,83, 0, 0,48, -0,93, 1,72, 0,46, -1,02, 1,83, 0,02, 0,58, -1, 1,69, 0,56, -1,07, 1,79, 0,02, 0,56, -1,07, 1,79, 0,53, -1,06, 1,81, 0,02, 0,5, -0,95, 1,72, 0,58, -1, 1,69, 0,01, 0,47, -0,93, 1,73, 0,38, -0,88, 1,75, 0,01), (0,542, 0,58, -0,48, 1,2, 0,4, -0,96, 1,92, 0, 0,43, -0,88, 1,8, 0,4, -0,96, 1,92, 0,02, 0,53, -0,95, 1,79, 0,51, -1,01, 1,88, 0,02, 0,51, -1,01, 1,88, 0,47, -1, 1,9, 0,02, 0,45, -0,9, 1,8, 0,53, -0,95, 1,79, 0,01, 0,41, -0,88, 1,8, 0,33, -0,83, 1,82, 0,01), (0,55, 0,57, -0,48, 1,25, 0,34, -0,9, 1,99, 0, 0,38, -0,83, 1,87, 0,34, -0,9, 1,99, 0,02, 0,48, -0,89, 1,87, 0,45, -0,95, 1,97, 0,02, 0,45, -0,95, 1,97, 0,41, -0,94, 1,98, 0,02, 0,39, -0,84, 1,87, 0,48, -0,89, 1,87, 0,01, 0,36, -0,82, 1,87, 0,27, -0,77, 1,88, 0,01), (0,558, 0,56, -0,47, 1,3, 0,27, -0,83, 2,06, 0, 0,32, -0,77, 1,93, 0,27, -0,83, 2,06, 0,02, 0,42, -0,83, 1,95, 0,39, -0,88, 2,05, 0,02, 0,39, -0,88, 2,05, 0,35, -0,87, 2,06, 0,02, 0,34, -0,78, 1,94, 0,42, -0,83, 1,95, 0,01, 0,3, -0,76, 1,93, 0,22, -0,71, 1,93, 0,01), (0,567, 0,54, -0,46, 1,35, 0,21, -0,76, 2,11, 0, 0,26, -0,71, 1,98, 0,21, -0,76, 2,11, 0,02, 0,36, -0,77, 2,01, 0,32, -0,81, 2,11, 0,02, 0,32, -0,81, 2,11, 0,28, -0,79, 2,12, 0,02, 0,28, -0,72, 1,99, 0,36, -0,77, 2,01, 0,01, 0,24, -0,7, 1,99, 0,16, -0,65, 1,97, 0,01), (0,575, 0,53, -0,45, 1,4, 0,14, -0,67, 2,16, 0, 0,21, -0,64, 2,03, 0,14, -0,67, 2,16, 0,02, 0,3, -0,69, 2,07, 0,25, -0,72, 2,18, 0,02, 0,25, -0,72, 2,18, 0,21, -0,71, 2,18, 0,02, 0,22, -0,65, 2,05, 0,3, -0,69, 2,07, 0,01, 0,19, -0,63, 2,03, 0,1, -0,58, 2, 0,01), (0,583, 0,51, -0,44, 1,45, 0,07, -0,59, 2,2, 0, 0,15, -0,56, 2,07, 0,07, -0,59, 2,2, 0,02, 0,24, -0,61, 2,13, 0,18, -0,63, 2,23, 0,02, 0,18, -0,63, 2,23, 0,14, -0,62, 2,22, 0,02, 0,16, -0,57, 2,09, 0,24, -0,61, 2,13, 0,01, 0,13, -0,55, 2,07, 0,04, -0,51, 2,03, 0,01), (0,592, 0,49, -0,42, 1,49, 0,01, -0,5, 2,22, 0, 0,09, -0,48, 2,1, 0,01, -0,5, 2,22, 0,02, 0,18, -0,53, 2,16, 0,11, -0,54, 2,26, 0,02, 0,11, -0,54, 2,26, 0,07, -0,53, 2,26, 0,02, 0,1, -0,49, 2,12, 0,18, -0,53, 2,16, 0,01, 0,07, -0,48, 2,1, -0,01, -0,44, 2,05, 0,01), (0,6, 0,47, -0,41, 1,53, -0,06, -0,4, 2,23, 0, 0,03, -0,4, 2,12, -0,06, -0,4, 2,23, 0,02, 0,11, -0,44, 2,19, 0,04, -0,44, 2,29, 0,02, 0,04, -0,44, 2,29, 0, -0,43, 2,28, 0,02, 0,04, -0,41, 2,14, 0,11, -0,44, 2,19, 0,01, 0,01, -0,4, 2,11, -0,07, -0,37, 2,05, 0,01), (0,608, 0,45, -0,4, 1,57, -0,12, -0,32, 2,24, 0, -0,02, -0,33, 2,12, -0,12, -0,32, 2,24, 0,02, 0,06, -0,36, 2,21, -0,02, -0,35, 2,3, 0,02, -0,02, -0,35, 2,3, -0,06, -0,34, 2,28, 0,02, -0,01, -0,34, 2,14, 0,06, -0,36, 2,21, 0,01, -0,04, -0,32, 2,12, -0,11, -0,3, 2,05, 0,01), (0,617, 0,44, -0,39, 1,61, -0,18, -0,23, 2,22, 0, -0,07, -0,26, 2,12, -0,18, -0,23, 2,22, 0,02, 0, -0,28, 2,21, -0,08, -0,26, 2,3, 0,02, -0,08, -0,26, 2,3, -0,12, -0,25, 2,28, 0,02, -0,07, -0,26, 2,14, 0, -0,28, 2,21, 0,01, -0,09, -0,25, 2,11, -0,16, -0,23, 2,04, 0,01), (0,625, 0,42, -0,38, 1,65, -0,23, -0,15, 2,2, 0, -0,12, -0,19, 2,11, -0,23, -0,15, 2,2, 0,02, -0,05, -0,21, 2,21, -0,14, -0,17, 2,28, 0,02, -0,14, -0,17, 2,28, -0,18, -0,16, 2,26, 0,02, -0,12, -0,19, 2,13, -0,05, -0,21, 2,21, 0,01, -0,14, -0,18, 2,1, -0,2, -0,16, 2,02, 0,01), (0,635, 0,39, -0,36, 1,69, -0,29, -0,05, 2,16, 0, -0,17, -0,1, 2,08, -0,29, -0,05, 2,16, 0,02, -0,11, -0,11, 2,19, -0,21, -0,07, 2,25, 0,02, -0,21, -0,07, 2,25, -0,24, -0,06, 2,23, 0,02, -0,17, -0,1, 2,11, -0,11, -0,11, 2,19, 0,01, -0,19, -0,1, 2,07, -0,24, -0,09, 1,99, 0,01), (0,646, 0,37, -0,35, 1,74, -0,33, 0,04, 2,11, 0, -0,21, -0,02, 2,05, -0,33, 0,04, 2,11, 0,02, -0,16, -0,03, 2,16, -0,25, 0,03, 2,21, 0,02, -0,25, 0,03, 2,21, -0,28, 0,03, 2,18, 0,02, -0,21, -0,02, 2,07, -0,16, -0,03, 2,16, 0,01, -0,22, -0,02, 2,04, -0,27, -0,02, 1,95, 0,01), (0,652, 0,35, -0,3, 1,75, -0,35, 0,13, 2,07, 0, -0,23, 0,06, 2,02, -0,35, 0,13, 2,07, 0,02, -0,19, 0,07, 2,13, -0,28, 0,12, 2,17, 0,02, -0,28, 0,12, 2,17, -0,31, 0,13, 2,14, 0,02, -0,23, 0,07, 2,04, -0,19, 0,07, 2,13, 0,01, -0,25, 0,07, 2, -0,29, 0,07, 1,91, 0,01), (0,66, 0,33, -0,28, 1,78, -0,37, 0,21, 2,01, 0, -0,25, 0,12, 1,97, -0,37, 0,21, 2,01, 0,02, -0,22, 0,13, 2,09, -0,31, 0,2, 2,12, 0,02, -0,31, 0,2, 2,12, -0,34, 0,21, 2,09, 0,02, -0,25, 0,13, 2, -0,22, 0,13, 2,09, 0,01, -0,27, 0,13, 1,96, -0,3, 0,12, 1,86, 0,01), (0,671, 0,3, -0,26, 1,81, -0,38, 0,28, 1,94, 0, -0,27, 0,19, 1,92, -0,38, 0,28, 1,94, 0,02, -0,24, 0,21, 2,03, -0,33, 0,28, 2,05, 0,02, -0,33, 0,28, 2,05, -0,36, 0,29, 2,02, 0,02, -0,27, 0,2, 1,94, -0,24, 0,21, 2,03, 0,01, -0,28, 0,19, 1,9, -0,31, 0,18, 1,81, 0,01), (0,681, 0,28, -0,23, 1,83, -0,39, 0,34, 1,87, 0, -0,28, 0,24, 1,86, -0,39, 0,34, 1,87, 0,02, -0,26, 0,27, 1,98, -0,35, 0,35, 1,98, 0,02, -0,35, 0,35, 1,98, -0,37, 0,35, 1,94, 0,02, -0,28, 0,25, 1,88, -0,26, 0,27, 1,98, 0,01, -0,29, 0,25, 1,84, -0,31, 0,23, 1,75, 0,01), (0,694, 0,25, -0,21, 1,86, -0,38, 0,4, 1,77, 0, -0,28, 0,3, 1,79, -0,38, 0,4, 1,77, 0,02, -0,27, 0,33, 1,9, -0,35, 0,42, 1,89, 0,02, -0,35, 0,42, 1,89, -0,37, 0,42, 1,85, 0,02, -0,28, 0,31, 1,81, -0,27, 0,33, 1,9, 0,01, -0,29, 0,3, 1,77, -0,3, 0,27, 1,67, 0,01), (0,708, 0,22, -0,18, 1,89, -0,37, 0,44, 1,68, 0, -0,27, 0,34, 1,71, -0,37, 0,44, 1,68, 0,02, -0,27, 0,39, 1,82, -0,35, 0,47, 1,79, 0,02, -0,35, 0,47, 1,79, -0,36, 0,47, 1,75, 0,02, -0,27, 0,35, 1,73, -0,27, 0,39, 1,82, 0,01, -0,28, 0,34, 1,69, -0,28, 0,3, 1,6, 0,01), (0,723, 0,19, -0,15, 1,91, -0,34, 0,46, 1,58, 0, -0,26, 0,36, 1,64, -0,34, 0,46, 1,58, 0,02, -0,27, 0,42, 1,74, -0,34, 0,5, 1,7, 0,02, -0,34, 0,5, 1,7, -0,34, 0,49, 1,66, 0,02, -0,26, 0,37, 1,65, -0,27, 0,42, 1,74, 0,01, -0,26, 0,36, 1,62, -0,25, 0,31, 1,53, 0,01), (0,742, 0,16, -0,13, 1,93, -0,32, 0,46, 1,49, 0, -0,24, 0,37, 1,56, -0,32, 0,46, 1,49, 0,02, -0,26, 0,43, 1,66, -0,32, 0,51, 1,6, 0,02, -0,32, 0,51, 1,6, -0,32, 0,5, 1,56, 0,02, -0,24, 0,38, 1,57, -0,26, 0,43, 1,66, 0,01, -0,24, 0,36, 1,54, -0,23, 0,31, 1,46, 0,01), (0,765, 0,12, -0,1, 1,96, -0,29, 0,44, 1,39, 0, -0,22, 0,35, 1,49, -0,29, 0,44, 1,39, 0,02, -0,25, 0,43, 1,57, -0,31, 0,5, 1,5, 0,02, -0,31, 0,5, 1,5, -0,31, 0,48, 1,46, 0,02, -0,23, 0,36, 1,5, -0,25, 0,43, 1,57, 0,01, -0,22, 0,34, 1,47, -0,2, 0,28, 1,39, 0,01), (0,798, 0,06, -0,08, 1,99, -0,35, 0,37, 1,36, 0, -0,29, 0,29, 1,47, -0,35, 0,37, 1,36, 0,02, -0,32, 0,38, 1,54, -0,38, 0,44, 1,46, 0,02, -0,38, 0,44, 1,46, -0,37, 0,42, 1,42, 0,02, -0,29, 0,31, 1,47, -0,32, 0,38, 1,54, 0,01, -0,28, 0,28, 1,45, -0,26, 0,21, 1,38, 0,01), (0,825, 0,01, -0,08, 2,02, -0,44, 0,33, 1,38, 0, -0,37, 0,26, 1,49, -0,44, 0,33, 1,38, 0,02, -0,4, 0,35, 1,56, -0,46, 0,41, 1,47, 0,02, -0,46, 0,41, 1,47, -0,46, 0,39, 1,44, 0,02, -0,38, 0,28, 1,49, -0,4, 0,35, 1,56, 0,01, -0,36, 0,25, 1,47, -0,34, 0,18, 1,4, 0,01), (0,85, -0,04, -0,07, 2,03, -0,53, 0,32, 1,42, 0, -0,45, 0,25, 1,52, -0,53, 0,32, 1,42, 0,02, -0,49, 0,34, 1,59, -0,55, 0,39, 1,51, 0,02, -0,55, 0,39, 1,51, -0,55, 0,37, 1,47, 0,02, -0,46, 0,27, 1,53, -0,49, 0,34, 1,59, 0,01, -0,45, 0,24, 1,5, -0,42, 0,17, 1,43, 0,01), (0,875, -0,08, -0,07, 2,04, -0,62, 0,31, 1,46, 0, -0,53, 0,25, 1,56, -0,62, 0,31, 1,46, 0,02, -0,57, 0,33, 1,63, -0,64, 0,38, 1,56, 0,02, -0,64, 0,38, 1,56, -0,64, 0,36, 1,52, 0,02, -0,54, 0,26, 1,57, -0,57, 0,33, 1,63, 0,01, -0,53, 0,24, 1,54, -0,5, 0,17, 1,47, 0,01), (0,904, -0,12, -0,07, 2,05, -0,71, 0,3, 1,5, 0, -0,62, 0,24, 1,59, -0,71, 0,3, 1,5, 0,02, -0,65, 0,32, 1,68, -0,73, 0,37, 1,6, 0,02, -0,73, 0,37, 1,6, -0,73, 0,35, 1,57, 0,02, -0,63, 0,25, 1,6, -0,65, 0,32, 1,68, 0,01, -0,61, 0,23, 1,58, -0,59, 0,16, 1,5, 0,01), (0,933, -0,17, -0,07, 2,04, -0,8, 0,27, 1,53, 0, -0,7, 0,21, 1,62, -0,8, 0,27, 1,53, 0,02, -0,73, 0,29, 1,7, -0,82, 0,33, 1,63, 0,02, -0,82, 0,33, 1,63, -0,82, 0,32, 1,6, 0,02, -0,71, 0,23, 1,63, -0,73, 0,29, 1,7, 0,01, -0,7, 0,2, 1,6, -0,67, 0,14, 1,52, 0,01), (0,965, -0,21, -0,07, 2,03, -0,88, 0,22, 1,54, 0, -0,77, 0,17, 1,62, -0,88, 0,22, 1,54, 0,02, -0,81, 0,24, 1,7, -0,9, 0,28, 1,64, 0,02, -0,9, 0,28, 1,64, -0,9, 0,26, 1,6, 0,02, -0,78, 0,18, 1,63, -0,81, 0,24, 1,7, 0,01, -0,77, 0,16, 1,6, -0,74, 0,1, 1,53, 0,01), (1, -0,25, -0,08, 2,02, -0,95, 0,14, 1,53, 0, -0,83, 0,11, 1,61, -0,95, 0,14, 1,53, 0,02, -0,88, 0,18, 1,7, -0,97, 0,21, 1,63, 0,02, -0,97, 0,21, 1,63, -0,97, 0,19, 1,59, 0,02, -0,85, 0,12, 1,62, -0,88, 0,18, 1,7, 0,01, -0,83, 0,1, 1,59, -0,8, 0,04, 1,52, 0,01), (1,04, -0,29, -0,06, 1,95, -1,01, 0,09, 1,47, 0, -0,89, 0,06, 1,55, -1,01, 0,09, 1,47, 0,02, -0,94, 0,14, 1,63, -1,03, 0,15, 1,57, 0,02, -1,03, 0,15, 1,57, -1,03, 0,13, 1,53, 0,02, -0,9, 0,07, 1,56, -0,94, 0,14, 1,63, 0,01, -0,89, 0,05, 1,53, -0,85, -0,01, 1,46, 0,01), (1,081, -0,31, -0,05, 1,87, -1,06, 0,01, 1,42, 0, -0,93, 0, 1,5, -1,06, 0,01, 1,42, 0,02, -0,98, 0,08, 1,58, -1,08, 0,09, 1,52, 0,02, -1,08, 0,09, 1,52, -1,08, 0,06, 1,48, 0,02, -0,95, 0,02, 1,51, -0,98, 0,08, 1,58, 0,01, -0,93, -0,01, 1,48, -0,9, -0,07, 1,41, 0,01), (1,127, -0,29, -0,06, 1,78, -1,1, -0,07, 1,43, 0, -0,96, -0,07, 1,49, -1,1, -0,07, 1,43, 0,02, -1,01, 0, 1,58, -1,12, -0,01, 1,53, 0,02, -1,12, -0,01, 1,53, -1,12, -0,03, 1,49, 0,02, -0,98, -0,06, 1,5, -1,01, 0, 1,58, 0,01, -0,96, -0,08, 1,47, -0,93, -0,14, 1,4, 0,01), (1,158, -0,23, -0,07, 1,73, -1,09, -0,12, 1,51, 0, -0,94, -0,12, 1,55, -1,09, -0,12, 1,51, 0,02, -0,98, -0,05, 1,64, -1,09, -0,06, 1,61, 0,02, -1,09, -0,06, 1,61, -1,1, -0,08, 1,58, 0,02, -0,96, -0,11, 1,56, -0,98, -0,05, 1,64, 0,01, -0,95, -0,13, 1,53, -0,92, -0,18, 1,45, 0,01), (1,177, -0,18, -0,08, 1,7, -1,05, -0,15, 1,59, 0, -0,91, -0,14, 1,61, -1,05, -0,15, 1,59, 0,02, -0,93, -0,08, 1,71, -1,05, -0,09, 1,7, 0,02, -1,05, -0,09, 1,7, -1,06, -0,11, 1,66, 0,02, -0,92, -0,13, 1,62, -0,93, -0,08, 1,71, 0,01, -0,91, -0,15, 1,59, -0,9, -0,2, 1,5, 0,01), (1,192, -0,13, -0,08, 1,67, -1, -0,17, 1,66, 0, -0,86, -0,16, 1,66, -1, -0,17, 1,66, 0,02, -0,87, -0,11, 1,77, -0,99, -0,12, 1,77, 0,02, -0,99, -0,12, 1,77, -1, -0,14, 1,74, 0,02, -0,87, -0,15, 1,68, -0,87, -0,11, 1,77, 0,01, -0,86, -0,17, 1,65, -0,86, -0,21, 1,56, 0,01), (1,204, -0,08, -0,08, 1,65, -0,95, -0,19, 1,73, 0, -0,8, -0,17, 1,72, -0,95, -0,19, 1,73, 0,02, -0,8, -0,12, 1,83, -0,92, -0,14, 1,84, 0,02, -0,92, -0,14, 1,84, -0,94, -0,16, 1,8, 0,02, -0,81, -0,16, 1,74, -0,8, -0,12, 1,83, 0,01, -0,81, -0,18, 1,7, -0,81, -0,22, 1,61, 0,01), (1,215, -0,02, -0,08, 1,63, -0,87, -0,2, 1,8, 0, -0,73, -0,18, 1,77, -0,87, -0,2, 1,8, 0,02, -0,72, -0,14, 1,88, -0,84, -0,15, 1,9, 0,02, -0,84, -0,15, 1,9, -0,86, -0,17, 1,87, 0,02, -0,74, -0,17, 1,79, -0,72, -0,14, 1,88, 0,01, -0,74, -0,19, 1,75, -0,76, -0,22, 1,66, 0,01), (1,225, 0,04, -0,08, 1,6, -0,79, -0,21, 1,86, 0, -0,65, -0,19, 1,82, -0,79, -0,21, 1,86, 0,02, -0,63, -0,15, 1,93, -0,74, -0,16, 1,96, 0,02, -0,74, -0,16, 1,96, -0,77, -0,18, 1,93, 0,02, -0,66, -0,18, 1,84, -0,63, -0,15, 1,93, 0,01, -0,67, -0,19, 1,8, -0,69, -0,23, 1,71, 0,01), (1,235, 0,1, -0,07, 1,57, -0,7, -0,21, 1,92, 0, -0,57, -0,19, 1,86, -0,7, -0,21, 1,92, 0,02, -0,53, -0,15, 1,97, -0,64, -0,17, 2,02, 0,02, -0,64, -0,17, 2,02, -0,66, -0,19, 1,99, 0,02, -0,57, -0,19, 1,88, -0,53, -0,15, 1,97, 0,01, -0,58, -0,2, 1,85, -0,61, -0,23, 1,76, 0,01), (1,244, 0,15, -0,08, 1,54, -0,6, -0,22, 1,97, 0, -0,48, -0,19, 1,9, -0,6, -0,22, 1,97, 0,02, -0,43, -0,16, 2, -0,53, -0,18, 2,06, 0,02, -0,53, -0,18, 2,06, -0,56, -0,19, 2,04, 0,02, -0,47, -0,19, 1,92, -0,43, -0,16, 2, 0,01, -0,49, -0,2, 1,88, -0,53, -0,23, 1,8, 0,01), (1,252, 0,21, -0,07, 1,5, -0,49, -0,22, 2,01, 0, -0,38, -0,19, 1,93, -0,49, -0,22, 2,01, 0,02, -0,32, -0,16, 2,03, -0,41, -0,18, 2,1, 0,02, -0,41, -0,18, 2,1, -0,45, -0,19, 2,07, 0,02, -0,37, -0,19, 1,95, -0,32, -0,16, 2,03, 0,01, -0,39, -0,2, 1,92, -0,45, -0,22, 1,84, 0,01), (1,26, 0,26, -0,07, 1,46, -0,38, -0,21, 2,05, 0, -0,27, -0,19, 1,95, -0,38, -0,21, 2,05, 0,02, -0,2, -0,16, 2,04, -0,29, -0,18, 2,12, 0,02, -0,29, -0,18, 2,12, -0,32, -0,19, 2,1, 0,02, -0,27, -0,19, 1,97, -0,2, -0,16, 2,04, 0,01, -0,29, -0,2, 1,94, -0,35, -0,22, 1,87, 0,01), (1,267, 0,29, -0,06, 1,43, -0,29, -0,21, 2,07, 0, -0,19, -0,19, 1,96, -0,29, -0,21, 2,07, 0,02, -0,11, -0,16, 2,05, -0,19, -0,18, 2,13, 0,02, -0,19, -0,18, 2,13, -0,23, -0,19, 2,12, 0,02, -0,18, -0,18, 1,98, -0,11, -0,16, 2,05, 0,01, -0,21, -0,19, 1,95, -0,28, -0,22, 1,88, 0,01), (1,273, 0,34, -0,07, 1,39, -0,17, -0,21, 2,09, 0, -0,09, -0,19, 1,97, -0,17, -0,21, 2,09, 0,02, 0, -0,16, 2,05, -0,07, -0,18, 2,15, 0,02, -0,07, -0,18, 2,15, -0,11, -0,19, 2,13, 0,02, -0,08, -0,18, 1,99, 0, -0,16, 2,05, 0,01, -0,11, -0,19, 1,97, -0,18, -0,21, 1,91, 0,01), (1,279, 0,38, -0,07, 1,35, -0,05, -0,21, 2,1, 0, 0,02, -0,19, 1,98, -0,05, -0,21, 2,1, 0,02, 0,12, -0,16, 2,05, 0,06, -0,18, 2,15, 0,02, 0,06, -0,18, 2,15, 0,02, -0,19, 2,14, 0,02, 0,03, -0,18, 2, 0,12, -0,16, 2,05, 0,01, 0, -0,19, 1,97, -0,08, -0,21, 1,92, 0,01), (1,285, 0,43, -0,07, 1,31, 0,07, -0,21, 2,11, 0, 0,13, -0,19, 1,97, 0,07, -0,21, 2,11, 0,02, 0,23, -0,17, 2,03, 0,19, -0,18, 2,14, 0,02, 0,19, -0,18, 2,14, 0,15, -0,19, 2,13, 0,02, 0,14, -0,18, 1,99, 0,23, -0,17, 2,03, 0,01, 0,11, -0,19, 1,97, 0,02, -0,21, 1,93, 0,01), (1,292, 0,46, -0,07, 1,27, 0,2, -0,21, 2,09, 0, 0,24, -0,18, 1,96, 0,2, -0,21, 2,09, 0,02, 0,35, -0,17, 2, 0,32, -0,19, 2,11, 0,02, 0,32, -0,19, 2,11, 0,27, -0,19, 2,11, 0,02, 0,26, -0,18, 1,97, 0,35, -0,17, 2, 0,01, 0,22, -0,19, 1,96, 0,13, -0,2, 1,92, 0,01), (1,298, 0,5, -0,07, 1,22, 0,32, -0,2, 2,07, 0, 0,35, -0,18, 1,93, 0,32, -0,2, 2,07, 0,02, 0,47, -0,17, 1,96, 0,44, -0,19, 2,07, 0,02, 0,44, -0,19, 2,07, 0,4, -0,19, 2,08, 0,02, 0,37, -0,18, 1,94, 0,47, -0,17, 1,96, 0,01, 0,33, -0,19, 1,93, 0,24, -0,2, 1,91, 0,01), (1,304, 0,53, -0,07, 1,17, 0,46, -0,2, 2,04, 0, 0,47, -0,18, 1,89, 0,46, -0,2, 2,04, 0,02, 0,59, -0,16, 1,91, 0,58, -0,18, 2,03, 0,02, 0,58, -0,18, 2,03, 0,54, -0,19, 2,04, 0,02, 0,49, -0,18, 1,9, 0,59, -0,16, 1,91, 0,01, 0,45, -0,18, 1,9, 0,35, -0,19, 1,89, 0,01), (1,31, 0,56, -0,07, 1,12, 0,6, -0,19, 1,99, 0, 0,59, -0,17, 1,84, 0,6, -0,19, 1,99, 0,02, 0,71, -0,16, 1,85, 0,72, -0,17, 1,96, 0,02, 0,72, -0,17, 1,96, 0,68, -0,18, 1,98, 0,02, 0,61, -0,17, 1,85, 0,71, -0,16, 1,85, 0,01, 0,57, -0,17, 1,85, 0,47, -0,18, 1,86, 0,01), (1,315, 0,58, -0,07, 1,08, 0,69, -0,18, 1,95, 0, 0,67, -0,17, 1,81, 0,69, -0,18, 1,95, 0,02, 0,79, -0,15, 1,8, 0,8, -0,17, 1,91, 0,02, 0,8, -0,17, 1,91, 0,77, -0,17, 1,93, 0,02, 0,69, -0,16, 1,81, 0,79, -0,15, 1,8, 0,01, 0,65, -0,17, 1,81, 0,55, -0,18, 1,83, 0,01), (1,321, 0,57, -0,04, 1,06, 0,78, -0,15, 1,91, 0, 0,75, -0,13, 1,77, 0,78, -0,15, 1,91, 0,02, 0,87, -0,12, 1,74, 0,89, -0,13, 1,86, 0,02, 0,89, -0,13, 1,86, 0,86, -0,14, 1,88, 0,02, 0,77, -0,13, 1,77, 0,87, -0,12, 1,74, 0,01, 0,73, -0,13, 1,78, 0,63, -0,14, 1,8, 0,01), (1,325, 0,58, -0,04, 1,03, 0,86, -0,14, 1,86, 0, 0,81, -0,12, 1,72, 0,86, -0,14, 1,86, 0,02, 0,93, -0,11, 1,69, 0,97, -0,12, 1,8, 0,02, 0,97, -0,12, 1,8, 0,93, -0,13, 1,83, 0,02, 0,83, -0,12, 1,72, 0,93, -0,11, 1,69, 0,01, 0,8, -0,12, 1,73, 0,7, -0,13, 1,76, 0,01), (1,331, 0,59, -0,03, 0,99, 0,97, -0,12, 1,78, 0, 0,9, -0,11, 1,64, 0,97, -0,12, 1,78, 0,02, 1,02, -0,1, 1,6, 1,07, -0,11, 1,71, 0,02, 1,07, -0,11, 1,71, 1,04, -0,12, 1,73, 0,02, 0,93, -0,11, 1,64, 1,02, -0,1, 1,6, 0,01, 0,89, -0,11, 1,66, 0,8, -0,11, 1,7, 0,01), (1,335, 0,6, -0,03, 0,96, 1,04, -0,1, 1,71, 0, 0,97, -0,09, 1,58, 1,04, -0,1, 1,71, 0,02, 1,08, -0,08, 1,53, 1,14, -0,09, 1,63, 0,02, 1,14, -0,09, 1,63, 1,11, -0,09, 1,66, 0,02, 0,99, -0,09, 1,58, 1,08, -0,08, 1,53, 0,01, 0,96, -0,09, 1,6, 0,87, -0,1, 1,65, 0,01), (1,34, 0,6, -0,02, 0,93, 1,12, -0,07, 1,63, 0, 1,04, -0,06, 1,52, 1,12, -0,07, 1,63, 0,02, 1,14, -0,05, 1,45, 1,21, -0,06, 1,55, 0,02, 1,21, -0,06, 1,55, 1,18, -0,06, 1,58, 0,02, 1,06, -0,06, 1,51, 1,14, -0,05, 1,45, 0,01, 1,02, -0,06, 1,53, 0,94, -0,07, 1,59, 0,01), (1,344, 0,61, -0,01, 0,9, 1,19, -0,04, 1,55, 0, 1,1, -0,03, 1,44, 1,19, -0,04, 1,55, 0,02, 1,19, -0,02, 1,37, 1,27, -0,03, 1,46, 0,02, 1,27, -0,03, 1,46, 1,25, -0,03, 1,49, 0,02, 1,12, -0,03, 1,43, 1,19, -0,02, 1,37, 0,01, 1,09, -0,04, 1,46, 1,01, -0,05, 1,53, 0,01), (1,348, 0,61, 0, 0,87, 1,26, -0,01, 1,46, 0, 1,15, -0,01, 1,37, 1,26, -0,01, 1,46, 0,02, 1,24, 0, 1,28, 1,32, 0, 1,36, 0,02, 1,32, 0, 1,36, 1,31, 0, 1,4, 0,02, 1,17, -0,01, 1,36, 1,24, 0, 1,28, 0,01, 1,14, -0,01, 1,38, 1,07, -0,03, 1,46, 0,01), (1,352, 0,61, 0, 0,84, 1,31, 0,01, 1,38, 0, 1,2, 0,01, 1,29, 1,31, 0,01, 1,38, 0,02, 1,27, 0,02, 1,2, 1,37, 0,02, 1,27, 0,02, 1,37, 0,02, 1,27, 1,35, 0,02, 1,31, 0,02, 1,21, 0,01, 1,28, 1,27, 0,02, 1,2, 0,01, 1,19, 0, 1,31, 1,13, -0,01, 1,39, 0,01), (1,356, 0,61, 0, 0,82, 1,36, 0,02, 1,29, 0, 1,23, 0,02, 1,21, 1,36, 0,02, 1,29, 0,02, 1,3, 0,03, 1,11, 1,4, 0,04, 1,17, 0,02, 1,4, 0,04, 1,17, 1,39, 0,03, 1,21, 0,02, 1,25, 0,02, 1,19, 1,3, 0,03, 1,11, 0,01, 1,23, 0,02, 1,23, 1,18, 0,01, 1,31, 0,01), (1,36, 0,61, 0, 0,79, 1,4, 0,04, 1,2, 0, 1,26, 0,03, 1,13, 1,4, 0,04, 1,2, 0,02, 1,33, 0,04, 1,03, 1,43, 0,04, 1,08, 0,02, 1,43, 0,04, 1,08, 1,43, 0,04, 1,12, 0,02, 1,28, 0,03, 1,12, 1,33, 0,04, 1,03, 0,01, 1,26, 0,03, 1,15, 1,22, 0,02, 1,24, 0,01), (1,367, 0,62, 0, 0,76, 1,44, 0,04, 1,07, 0, 1,3, 0,04, 1,02, 1,44, 0,04, 1,07, 0,02, 1,35, 0,04, 0,91, 1,46, 0,04, 0,95, 0,02, 1,46, 0,04, 0,95, 1,46, 0,04, 0,99, 0,02, 1,31, 0,04, 1, 1,35, 0,04, 0,91, 0,01, 1,3, 0,03, 1,04, 1,27, 0,03, 1,13, 0,01), (1,373, 0,61, 0,01, 0,72, 1,46, 0,05, 0,96, 0, 1,32, 0,04, 0,92, 1,46, 0,05, 0,96, 0,02, 1,36, 0,05, 0,8, 1,47, 0,05, 0,84, 0,02, 1,47, 0,05, 0,84, 1,48, 0,05, 0,88, 0,02, 1,33, 0,04, 0,9, 1,36, 0,05, 0,8, 0,01, 1,32, 0,04, 0,94, 1,29, 0,04, 1,03, 0,01), (1,379, 0,61, 0,01, 0,68, 1,47, 0,06, 0,84, 0, 1,33, 0,05, 0,81, 1,47, 0,06, 0,84, 0,02, 1,36, 0,06, 0,7, 1,47, 0,06, 0,72, 0,02, 1,47, 0,06, 0,72, 1,48, 0,06, 0,76, 0,02, 1,34, 0,05, 0,8, 1,36, 0,06, 0,7, 0,01, 1,33, 0,05, 0,84, 1,32, 0,04, 0,93, 0,01), (1,385, 0,6, 0,02, 0,65, 1,48, 0,06, 0,73, 0, 1,33, 0,06, 0,71, 1,48, 0,06, 0,73, 0,02, 1,35, 0,06, 0,59, 1,47, 0,07, 0,61, 0,02, 1,47, 0,07, 0,61, 1,48, 0,07, 0,65, 0,02, 1,34, 0,06, 0,69, 1,35, 0,06, 0,59, 0,01, 1,34, 0,05, 0,73, 1,33, 0,05, 0,83, 0,01), (1,392, 0,6, 0, 0,58, 1,48, 0,04, 0,59, 0, 1,33, 0,04, 0,58, 1,48, 0,04, 0,59, 0,02, 1,34, 0,04, 0,46, 1,46, 0,05, 0,47, 0,02, 1,46, 0,05, 0,47, 1,47, 0,05, 0,5, 0,02, 1,34, 0,04, 0,56, 1,34, 0,04, 0,46, 0,01, 1,34, 0,03, 0,6, 1,34, 0,03, 0,7, 0,01), (1,398, 0,59, 0, 0,55, 1,47, 0,05, 0,48, 0, 1,32, 0,04, 0,49, 1,47, 0,05, 0,48, 0,02, 1,32, 0,05, 0,37, 1,43, 0,05, 0,36, 0,02, 1,43, 0,05, 0,36, 1,45, 0,05, 0,4, 0,02, 1,33, 0,04, 0,47, 1,32, 0,05, 0,37, 0,01, 1,33, 0,04, 0,51, 1,34, 0,04, 0,61, 0,01), (1,408, 0,58, 0,01, 0,51, 1,44, 0,05, 0,37, 0, 1,3, 0,04, 0,4, 1,44, 0,05, 0,37, 0,02, 1,29, 0,05, 0,28, 1,4, 0,05, 0,26, 0,02, 1,4, 0,05, 0,26, 1,42, 0,05, 0,3, 0,02, 1,3, 0,04, 0,38, 1,29, 0,05, 0,28, 0,01, 1,31, 0,04, 0,42, 1,33, 0,04, 0,51, 0,01), (1,419, 0,56, 0,02, 0,48, 1,42, 0,05, 0,28, 0, 1,28, 0,04, 0,31, 1,42, 0,05, 0,28, 0,02, 1,26, 0,05, 0,2, 1,37, 0,06, 0,17, 0,02, 1,37, 0,06, 0,17, 1,39, 0,06, 0,2, 0,02, 1,28, 0,05, 0,29, 1,26, 0,05, 0,2, 0,01, 1,29, 0,04, 0,33, 1,31, 0,04, 0,43, 0,01), (1,431, 0,54, 0,03, 0,44, 1,38, 0,05, 0,17, 0, 1,24, 0,05, 0,22, 1,38, 0,05, 0,17, 0,02, 1,21, 0,06, 0,1, 1,32, 0,07, 0,07, 0,02, 1,32, 0,07, 0,07, 1,35, 0,06, 0,1, 0,02, 1,24, 0,05, 0,2, 1,21, 0,06, 0,1, 0,01, 1,25, 0,05, 0,23, 1,28, 0,04, 0,33, 0,01), (1,477, 0,53, 0,11, 0,38, 1,37, 0,12, 0,12, 0, 1,23, 0,11, 0,17, 1,37, 0,12, 0,12, 0,02, 1,2, 0,14, 0,05, 1,31, 0,14, 0,02, 0,02, 1,31, 0,14, 0,02, 1,34, 0,14, 0,05, 0,02, 1,23, 0,12, 0,15, 1,2, 0,14, 0,05, 0,01, 1,24, 0,11, 0,18, 1,27, 0,09, 0,28, 0,01), (1,498, 0,57, 0,13, 0,35, 1,43, 0,16, 0,19, 0, 1,29, 0,15, 0,22, 1,43, 0,16, 0,19, 0,02, 1,27, 0,18, 0,1, 1,39, 0,18, 0,08, 0,02, 1,39, 0,18, 0,08, 1,41, 0,18, 0,11, 0,02, 1,29, 0,16, 0,2, 1,27, 0,18, 0,1, 0,01, 1,3, 0,15, 0,23, 1,32, 0,12, 0,33, 0,01), (1,521, 0,59, 0,12, 0,37, 1,47, 0,13, 0,28, 0, 1,32, 0,13, 0,29, 1,47, 0,13, 0,28, 0,02, 1,32, 0,16, 0,18, 1,43, 0,16, 0,16, 0,02, 1,43, 0,16, 0,16, 1,45, 0,15, 0,2, 0,02, 1,33, 0,13, 0,27, 1,32, 0,16, 0,18, 0,01, 1,33, 0,12, 0,31, 1,34, 0,1, 0,41, 0,01), (1,542, 0,61, 0,11, 0,4, 1,49, 0,09, 0,37, 0, 1,35, 0,1, 0,37, 1,49, 0,09, 0,37, 0,02, 1,35, 0,13, 0,26, 1,47, 0,12, 0,25, 0,02, 1,47, 0,12, 0,25, 1,48, 0,11, 0,29, 0,02, 1,35, 0,1, 0,35, 1,35, 0,13, 0,26, 0,01, 1,35, 0,09, 0,39, 1,36, 0,07, 0,49, 0,01), (1,56, 0,63, 0,11, 0,43, 1,51, 0,07, 0,46, 0, 1,36, 0,07, 0,46, 1,51, 0,07, 0,46, 0,02, 1,38, 0,1, 0,34, 1,5, 0,1, 0,35, 0,02, 1,5, 0,1, 0,35, 1,51, 0,09, 0,38, 0,02, 1,37, 0,08, 0,44, 1,38, 0,1, 0,34, 0,01, 1,37, 0,07, 0,48, 1,37, 0,04, 0,57, 0,01), (1,577, 0,65, 0,1, 0,46, 1,52, 0,04, 0,56, 0, 1,38, 0,05, 0,54, 1,52, 0,04, 0,56, 0,02, 1,4, 0,09, 0,43, 1,51, 0,08, 0,44, 0,02, 1,51, 0,08, 0,44, 1,52, 0,07, 0,48, 0,02, 1,39, 0,06, 0,52, 1,4, 0,09, 0,43, 0,01, 1,38, 0,05, 0,56, 1,37, 0,02, 0,66, 0,01), (1,594, 0,66, 0,1, 0,49, 1,53, 0,03, 0,66, 0, 1,38, 0,04, 0,63, 1,53, 0,03, 0,66, 0,02, 1,41, 0,07, 0,52, 1,53, 0,06, 0,54, 0,02, 1,53, 0,06, 0,54, 1,54, 0,05, 0,58, 0,02, 1,39, 0,04, 0,61, 1,41, 0,07, 0,52, 0,01, 1,39, 0,03, 0,65, 1,36, 0,01, 0,74, 0,01), (1,61, 0,68, 0,09, 0,52, 1,52, 0,01, 0,76, 0, 1,38, 0,02, 0,72, 1,52, 0,01, 0,76, 0,02, 1,42, 0,05, 0,61, 1,54, 0,04, 0,64, 0,02, 1,54, 0,04, 0,64, 1,54, 0,03, 0,68, 0,02, 1,4, 0,03, 0,7, 1,42, 0,05, 0,61, 0,01, 1,38, 0,02, 0,74, 1,36, -0,01, 0,83, 0,01), (1,625, 0,69, 0,08, 0,55, 1,51, -0,01, 0,85, 0, 1,38, 0,01, 0,8, 1,51, -0,01, 0,85, 0,02, 1,43, 0,04, 0,7, 1,54, 0,03, 0,74, 0,02, 1,54, 0,03, 0,74, 1,54, 0,02, 0,78, 0,02, 1,39, 0,01, 0,79, 1,43, 0,04, 0,7, 0,01, 1,38, 0, 0,82, 1,34, -0,02, 0,91, 0,01), (1,64, 0,7, 0,08, 0,58, 1,5, -0,02, 0,95, 0, 1,37, 0, 0,89, 1,5, -0,02, 0,95, 0,02, 1,42, 0,03, 0,78, 1,53, 0,02, 0,83, 0,02, 1,53, 0,02, 0,83, 1,53, 0, 0,87, 0,02, 1,38, 0, 0,87, 1,42, 0,03, 0,78, 0,01, 1,37, -0,01, 0,91, 1,32, -0,03, 0,99, 0,01), (1,654, 0,71, 0,07, 0,62, 1,48, -0,03, 1,04, 0, 1,35, -0,01, 0,97, 1,48, -0,03, 1,04, 0,02, 1,42, 0,02, 0,87, 1,52, 0, 0,93, 0,02, 1,52, 0, 0,93, 1,51, -0,01, 0,97, 0,02, 1,37, -0,01, 0,95, 1,42, 0,02, 0,87, 0,01, 1,35, -0,02, 0,99, 1,3, -0,05, 1,07, 0,01), (1,671, 0,72, 0,07, 0,65, 1,45, -0,04, 1,14, 0, 1,32, -0,03, 1,06, 1,45, -0,04, 1,14, 0,02, 1,4, 0, 0,97, 1,5, -0,01, 1,04, 0,02, 1,5, -0,01, 1,04, 1,49, -0,02, 1,07, 0,02, 1,34, -0,02, 1,05, 1,4, 0, 0,97, 0,01, 1,32, -0,03, 1,08, 1,26, -0,06, 1,16, 0,01), (1,685, 0,73, 0,06, 0,69, 1,41, -0,06, 1,23, 0, 1,3, -0,04, 1,14, 1,41, -0,06, 1,23, 0,02, 1,38, -0,01, 1,05, 1,47, -0,02, 1,13, 0,02, 1,47, -0,02, 1,13, 1,46, -0,03, 1,16, 0,02, 1,31, -0,03, 1,13, 1,38, -0,01, 1,05, 0,01, 1,29, -0,04, 1,16, 1,23, -0,07, 1,23, 0,01), (1,7, 0,73, 0,05, 0,72, 1,37, -0,07, 1,31, 0, 1,26, -0,05, 1,21, 1,37, -0,07, 1,31, 0,02, 1,35, -0,02, 1,14, 1,44, -0,03, 1,22, 0,02, 1,44, -0,03, 1,22, 1,42, -0,05, 1,25, 0,02, 1,28, -0,04, 1,21, 1,35, -0,02, 1,14, 0,01, 1,25, -0,05, 1,23, 1,19, -0,08, 1,3, 0,01), (1,721, 0,74, 0,03, 0,74, 1,31, -0,1, 1,39, 0, 1,21, -0,08, 1,28, 1,31, -0,1, 1,39, 0,02, 1,31, -0,05, 1,22, 1,39, -0,06, 1,31, 0,02, 1,39, -0,06, 1,31, 1,37, -0,08, 1,34, 0,02, 1,23, -0,07, 1,28, 1,31, -0,05, 1,22, 0,01, 1,2, -0,08, 1,3, 1,13, -0,11, 1,36, 0,01), (1,738, 0,74, 0,02, 0,78, 1,25, -0,11, 1,48, 0, 1,17, -0,09, 1,37, 1,25, -0,11, 1,48, 0,02, 1,27, -0,05, 1,31, 1,33, -0,07, 1,4, 0,02, 1,33, -0,07, 1,4, 1,31, -0,08, 1,43, 0,02, 1,19, -0,08, 1,36, 1,27, -0,05, 1,31, 0,01, 1,15, -0,09, 1,38, 1,07, -0,12, 1,44, 0,01), (1,754, 0,73, 0,02, 0,83, 1,19, -0,11, 1,57, 0, 1,11, -0,09, 1,44, 1,19, -0,11, 1,57, 0,02, 1,22, -0,06, 1,39, 1,28, -0,08, 1,49, 0,02, 1,28, -0,08, 1,49, 1,25, -0,09, 1,52, 0,02, 1,13, -0,09, 1,44, 1,22, -0,06, 1,39, 0,01, 1,1, -0,1, 1,46, 1,02, -0,13, 1,51, 0,01), (1,769, 0,72, 0,01, 0,87, 1,13, -0,12, 1,63, 0, 1,06, -0,1, 1,51, 1,13, -0,12, 1,63, 0,02, 1,17, -0,06, 1,46, 1,22, -0,08, 1,57, 0,02, 1,22, -0,08, 1,57, 1,2, -0,1, 1,59, 0,02, 1,08, -0,09, 1,5, 1,17, -0,06, 1,46, 0,01, 1,05, -0,1, 1,52, 0,96, -0,13, 1,56, 0,01), (1,785, 0,71, 0,01, 0,91, 1,06, -0,13, 1,7, 0, 1, -0,1, 1,57, 1,06, -0,13, 1,7, 0,02, 1,11, -0,07, 1,54, 1,16, -0,09, 1,64, 0,02, 1,16, -0,09, 1,64, 1,13, -0,1, 1,67, 0,02, 1,03, -0,1, 1,57, 1,11, -0,07, 1,54, 0,01, 0,99, -0,11, 1,58, 0,9, -0,14, 1,62, 0,01), (1,804, 0,7, 0, 0,95, 0,98, -0,13, 1,78, 0, 0,94, -0,11, 1,64, 0,98, -0,13, 1,78, 0,02, 1,05, -0,08, 1,61, 1,09, -0,09, 1,72, 0,02, 1,09, -0,09, 1,72, 1,06, -0,11, 1,75, 0,02, 0,96, -0,1, 1,64, 1,05, -0,08, 1,61, 0,01, 0,92, -0,12, 1,65, 0,83, -0,15, 1,68, 0,01), (1,823, 0,68, 0, 1, 0,9, -0,14, 1,84, 0, 0,87, -0,12, 1,7, 0,9, -0,14, 1,84, 0,02, 0,98, -0,08, 1,68, 1,01, -0,1, 1,79, 0,02, 1,01, -0,1, 1,79, 0,98, -0,11, 1,81, 0,02, 0,89, -0,11, 1,7, 0,98, -0,08, 1,68, 0,01, 0,85, -0,12, 1,71, 0,76, -0,15, 1,73, 0,01), (1,842, 0,66, -0,01, 1,04, 0,82, -0,14, 1,89, 0, 0,8, -0,12, 1,75, 0,82, -0,14, 1,89, 0,02, 0,91, -0,09, 1,74, 0,93, -0,11, 1,86, 0,02, 0,93, -0,11, 1,86, 0,9, -0,12, 1,88, 0,02, 0,82, -0,12, 1,76, 0,91, -0,09, 1,74, 0,01, 0,78, -0,13, 1,76, 0,68, -0,16, 1,77, 0,01), (1,863, 0,64, -0,01, 1,08, 0,73, -0,15, 1,95, 0, 0,72, -0,13, 1,8, 0,73, -0,15, 1,95, 0,02, 0,83, -0,09, 1,8, 0,84, -0,11, 1,92, 0,02, 0,84, -0,11, 1,92, 0,81, -0,13, 1,94, 0,02, 0,74, -0,12, 1,81, 0,83, -0,09, 1,8, 0,01, 0,7, -0,13, 1,81, 0,6, -0,16, 1,82, 0,01), (1,883, 0,61, -0,02, 1,13, 0,65, -0,16, 1,99, 0, 0,64, -0,13, 1,85, 0,65, -0,16, 1,99, 0,02, 0,75, -0,1, 1,86, 0,76, -0,12, 1,97, 0,02, 0,76, -0,12, 1,97, 0,72, -0,13, 1,99, 0,02, 0,66, -0,13, 1,86, 0,75, -0,1, 1,86, 0,01, 0,62, -0,14, 1,86, 0,52, -0,17, 1,86, 0,01), (1,904, 0,58, -0,03, 1,17, 0,56, -0,16, 2,03, 0, 0,56, -0,14, 1,89, 0,56, -0,16, 2,03, 0,02, 0,68, -0,1, 1,91, 0,67, -0,12, 2,02, 0,02, 0,67, -0,12, 2,02, 0,64, -0,14, 2,03, 0,02, 0,58, -0,13, 1,9, 0,68, -0,1, 1,91, 0,01, 0,54, -0,15, 1,9, 0,45, -0,17, 1,89, 0,01), (1,927, 0,55, -0,03, 1,21, 0,47, -0,16, 2,07, 0, 0,49, -0,14, 1,93, 0,47, -0,16, 2,07, 0,02, 0,6, -0,11, 1,95, 0,59, -0,13, 2,07, 0,02, 0,59, -0,13, 2,07, 0,55, -0,14, 2,08, 0,02, 0,5, -0,14, 1,94, 0,6, -0,11, 1,95, 0,01, 0,47, -0,15, 1,93, 0,37, -0,18, 1,92, 0,01), (1,956, 0,51, -0,05, 1,25, 0,37, -0,17, 2,11, 0, 0,39, -0,15, 1,97, 0,37, -0,17, 2,11, 0,02, 0,51, -0,11, 2, 0,49, -0,13, 2,11, 0,02, 0,49, -0,13, 2,11, 0,45, -0,14, 2,12, 0,02, 0,41, -0,14, 1,98, 0,51, -0,11, 2, 0,01, 0,37, -0,15, 1,97, 0,28, -0,18, 1,95, 0,01), (1,988, 0,46, -0,06, 1,29, 0,28, -0,17, 2,14, 0, 0,31, -0,15, 2, 0,28, -0,17, 2,14, 0,02, 0,42, -0,12, 2,03, 0,39, -0,14, 2,15, 0,02, 0,39, -0,14, 2,15, 0,35, -0,15, 2,15, 0,02, 0,32, -0,15, 2,01, 0,42, -0,12, 2,03, 0,01, 0,29, -0,16, 2, 0,19, -0,19, 1,98, 0,01), (2,023, 0,42, -0,08, 1,32, 0,18, -0,17, 2,16, 0, 0,22, -0,16, 2,02, 0,18, -0,17, 2,16, 0,02, 0,33, -0,13, 2,06, 0,3, -0,14, 2,18, 0,02, 0,3, -0,14, 2,18, 0,26, -0,15, 2,18, 0,02, 0,24, -0,15, 2,04, 0,33, -0,13, 2,06, 0,01, 0,2, -0,16, 2,02, 0,11, -0,19, 2, 0,01), (2,075, 0,37, -0,11, 1,35, 0,09, -0,17, 2,18, 0, 0,13, -0,16, 2,04, 0,09, -0,17, 2,18, 0,02, 0,24, -0,14, 2,09, 0,2, -0,15, 2,2, 0,02, 0,2, -0,15, 2,2, 0,16, -0,16, 2,2, 0,02, 0,15, -0,16, 2,05, 0,24, -0,14, 2,09, 0,01, 0,11, -0,17, 2,04, 0,02, -0,19, 2,01, 0,01), (2,198, 0,32, -0,2, 1,32, 0,06, -0,21, 2,16, 0, 0,1, -0,21, 2,02, 0,06, -0,21, 2,16, 0,02, 0,22, -0,2, 2,06, 0,18, -0,2, 2,18, 0,02, 0,18, -0,2, 2,18, 0,14, -0,21, 2,18, 0,02, 0,12, -0,21, 2,03, 0,22, -0,2, 2,06, 0,01, 0,08, -0,21, 2,02, -0,01, -0,21, 1,99, 0,01); s 2,2 | bahn (0, 0,26, -0,25, 1,24, 0,19, -0,3, 2,12, 0, 0,21, -0,29, 1,97, 0,19, -0,3, 2,12, 0,02, 0,32, -0,31, 1,99, 0,31, -0,32, 2,1, 0,02, 0,31, -0,32, 2,1, 0,27, -0,31, 2,12, 0,02, 0,22, -0,29, 1,98, 0,32, -0,31, 1,99, 0,01, 0,19, -0,29, 1,98, 0,09, -0,27, 1,97, 0,01), (0,083, 0,24, -0,3, 1,2, 0,12, -0,36, 2,07, 0, 0,14, -0,35, 1,93, 0,12, -0,36, 2,07, 0,02, 0,26, -0,38, 1,95, 0,24, -0,38, 2,06, 0,02, 0,24, -0,38, 2,06, 0,2, -0,38, 2,07, 0,02, 0,16, -0,35, 1,94, 0,26, -0,38, 1,95, 0,01, 0,12, -0,35, 1,93, 0,02, -0,33, 1,92, 0,01), (0,146, 0,21, -0,32, 1,2, 0,03, -0,4, 2,05, 0, 0,06, -0,38, 1,91, 0,03, -0,4, 2,05, 0,02, 0,17, -0,42, 1,94, 0,15, -0,43, 2,05, 0,02, 0,15, -0,43, 2,05, 0,11, -0,42, 2,06, 0,02, 0,08, -0,39, 1,92, 0,17, -0,42, 1,94, 0,01, 0,04, -0,38, 1,92, -0,05, -0,35, 1,9, 0,01), (0,204, 0,18, -0,35, 1,17, -0,03, -0,46, 2,02, 0, 0, -0,44, 1,88, -0,03, -0,46, 2,02, 0,02, 0,11, -0,49, 1,9, 0,08, -0,51, 2,02, 0,02, 0,08, -0,51, 2,02, 0,04, -0,49, 2,03, 0,02, 0,02, -0,45, 1,89, 0,11, -0,49, 1,9, 0,01, -0,02, -0,44, 1,88, -0,11, -0,4, 1,86, 0,01), (0,229, 0,15, -0,37, 1,15, -0,07, -0,54, 1,99, 0, -0,04, -0,51, 1,85, -0,07, -0,54, 1,99, 0,02, 0,06, -0,58, 1,87, 0,03, -0,6, 1,98, 0,02, 0,03, -0,6, 1,98, 0, -0,58, 1,99, 0,02, -0,02, -0,52, 1,86, 0,06, -0,58, 1,87, 0,01, -0,05, -0,5, 1,85, -0,14, -0,45, 1,84, 0,01), (0,263, 0,12, -0,39, 1,14, -0,13, -0,6, 1,96, 0, -0,09, -0,56, 1,82, -0,13, -0,6, 1,96, 0,02, 0, -0,64, 1,84, -0,04, -0,67, 1,95, 0,02, -0,04, -0,67, 1,95, -0,07, -0,65, 1,96, 0,02, -0,08, -0,58, 1,83, 0, -0,64, 1,84, 0,01, -0,11, -0,55, 1,83, -0,18, -0,48, 1,82, 0,01), (0,281, 0,08, -0,41, 1,14, -0,22, -0,64, 1,94, 0, -0,17, -0,6, 1,8, -0,22, -0,64, 1,94, 0,02, -0,09, -0,69, 1,81, -0,14, -0,72, 1,92, 0,02, -0,14, -0,72, 1,92, -0,17, -0,69, 1,93, 0,02, -0,16, -0,61, 1,81, -0,09, -0,69, 1,81, 0,01, -0,19, -0,58, 1,81, -0,25, -0,51, 1,8, 0,01), (0,296, 0,05, -0,42, 1,14, -0,31, -0,65, 1,91, 0, -0,25, -0,62, 1,78, -0,31, -0,65, 1,91, 0,02, -0,19, -0,72, 1,79, -0,23, -0,75, 1,89, 0,02, -0,23, -0,75, 1,89, -0,26, -0,72, 1,91, 0,02, -0,24, -0,63, 1,79, -0,19, -0,72, 1,79, 0,01, -0,26, -0,6, 1,79, -0,32, -0,52, 1,79, 0,01), (0,315, 0,02, -0,43, 1,15, -0,4, -0,64, 1,9, 0, -0,33, -0,61, 1,77, -0,4, -0,64, 1,9, 0,02, -0,27, -0,72, 1,78, -0,33, -0,74, 1,88, 0,02, -0,33, -0,74, 1,88, -0,35, -0,71, 1,89, 0,02, -0,32, -0,63, 1,78, -0,27, -0,72, 1,78, 0,01, -0,34, -0,59, 1,78, -0,39, -0,51, 1,77, 0,01), (0,335, -0,02, -0,44, 1,16, -0,49, -0,61, 1,88, 0, -0,41, -0,58, 1,76, -0,49, -0,61, 1,88, 0,02, -0,37, -0,69, 1,77, -0,43, -0,71, 1,87, 0,02, -0,43, -0,71, 1,87, -0,46, -0,68, 1,88, 0,02, -0,41, -0,6, 1,77, -0,37, -0,69, 1,77, 0,01, -0,42, -0,56, 1,77, -0,46, -0,47, 1,76, 0,01), (0,346, -0,05, -0,44, 1,18, -0,58, -0,54, 1,87, 0, -0,49, -0,52, 1,76, -0,58, -0,54, 1,87, 0,02, -0,46, -0,64, 1,78, -0,53, -0,65, 1,87, 0,02, -0,53, -0,65, 1,87, -0,55, -0,62, 1,88, 0,02, -0,49, -0,54, 1,77, -0,46, -0,64, 1,78, 0,01, -0,5, -0,51, 1,76, -0,53, -0,41, 1,75, 0,01), (0,356, -0,08, -0,44, 1,2, -0,66, -0,46, 1,86, 0, -0,56, -0,46, 1,75, -0,66, -0,46, 1,86, 0,02, -0,54, -0,58, 1,77, -0,62, -0,58, 1,86, 0,02, -0,62, -0,58, 1,86, -0,64, -0,54, 1,87, 0,02, -0,56, -0,48, 1,76, -0,54, -0,58, 1,77, 0,01, -0,57, -0,44, 1,75, -0,59, -0,34, 1,74, 0,01), (0,365, -0,09, -0,4, 1,24, -0,71, -0,36, 1,87, 0, -0,6, -0,37, 1,76, -0,71, -0,36, 1,87, 0,02, -0,59, -0,49, 1,79, -0,67, -0,48, 1,88, 0,02, -0,67, -0,48, 1,88, -0,69, -0,44, 1,88, 0,02, -0,61, -0,39, 1,77, -0,59, -0,49, 1,79, 0,01, -0,61, -0,35, 1,76, -0,63, -0,25, 1,74, 0,01), (0,379, -0,11, -0,39, 1,26, -0,75, -0,27, 1,85, 0, -0,65, -0,29, 1,76, -0,75, -0,27, 1,85, 0,02, -0,64, -0,4, 1,79, -0,73, -0,39, 1,87, 0,02, -0,73, -0,39, 1,87, -0,74, -0,35, 1,87, 0,02, -0,65, -0,31, 1,77, -0,64, -0,4, 1,79, 0,01, -0,65, -0,27, 1,76, -0,66, -0,17, 1,73, 0,01), (0,394, -0,13, -0,38, 1,28, -0,78, -0,18, 1,84, 0, -0,67, -0,21, 1,75, -0,78, -0,18, 1,84, 0,02, -0,68, -0,32, 1,79, -0,77, -0,29, 1,86, 0,02, -0,77, -0,29, 1,86, -0,78, -0,25, 1,86, 0,02, -0,68, -0,23, 1,76, -0,68, -0,32, 1,79, 0,01, -0,68, -0,19, 1,74, -0,68, -0,09, 1,71, 0,01), (0,404, -0,15, -0,36, 1,3, -0,8, -0,08, 1,82, 0, -0,69, -0,13, 1,74, -0,8, -0,08, 1,82, 0,02, -0,7, -0,24, 1,79, -0,79, -0,2, 1,86, 0,02, -0,79, -0,2, 1,86, -0,8, -0,16, 1,85, 0,02, -0,7, -0,14, 1,75, -0,7, -0,24, 1,79, 0,01, -0,69, -0,11, 1,73, -0,69, -0,02, 1,69, 0,01), (0,412, -0,16, -0,34, 1,33, -0,81, 0,03, 1,8, 0, -0,7, -0,04, 1,72, -0,81, 0,03, 1,8, 0,02, -0,72, -0,13, 1,79, -0,81, -0,09, 1,85, 0,02, -0,81, -0,09, 1,85, -0,81, -0,05, 1,84, 0,02, -0,71, -0,05, 1,74, -0,72, -0,13, 1,79, 0,01, -0,7, -0,01, 1,72, -0,69, 0,07, 1,67, 0,01), (0,421, -0,18, -0,32, 1,35, -0,8, 0,13, 1,77, 0, -0,7, 0,06, 1,7, -0,8, 0,13, 1,77, 0,02, -0,73, -0,03, 1,77, -0,81, 0,03, 1,83, 0,02, -0,81, 0,03, 1,83, -0,81, 0,06, 1,82, 0,02, -0,71, 0,04, 1,72, -0,73, -0,03, 1,77, 0,01, -0,7, 0,08, 1,69, -0,68, 0,16, 1,64, 0,01), (0,429, -0,19, -0,3, 1,38, -0,79, 0,23, 1,73, 0, -0,69, 0,15, 1,67, -0,79, 0,23, 1,73, 0,02, -0,73, 0,06, 1,75, -0,81, 0,14, 1,8, 0,02, -0,81, 0,14, 1,8, -0,81, 0,17, 1,78, 0,02, -0,7, 0,14, 1,69, -0,73, 0,06, 1,75, 0,01, -0,69, 0,16, 1,66, -0,67, 0,24, 1,6, 0,01), (0,442, -0,2, -0,28, 1,4, -0,77, 0,33, 1,7, 0, -0,67, 0,23, 1,65, -0,77, 0,33, 1,7, 0,02, -0,71, 0,16, 1,74, -0,79, 0,24, 1,78, 0,02, -0,79, 0,24, 1,78, -0,79, 0,27, 1,75, 0,02, -0,69, 0,22, 1,66, -0,71, 0,16, 1,74, 0,01, -0,67, 0,24, 1,63, -0,64, 0,31, 1,56, 0,01), (0,46, -0,21, -0,25, 1,42, -0,73, 0,42, 1,66, 0, -0,64, 0,31, 1,62, -0,73, 0,42, 1,66, 0,02, -0,69, 0,25, 1,71, -0,76, 0,34, 1,74, 0,02, -0,76, 0,34, 1,74, -0,75, 0,37, 1,72, 0,02, -0,65, 0,3, 1,64, -0,69, 0,25, 1,71, 0,01, -0,64, 0,32, 1,6, -0,61, 0,38, 1,53, 0,01), (0,475, -0,21, -0,22, 1,45, -0,67, 0,51, 1,62, 0, -0,59, 0,39, 1,59, -0,67, 0,51, 1,62, 0,02, -0,64, 0,34, 1,69, -0,7, 0,44, 1,72, 0,02, -0,7, 0,44, 1,72, -0,7, 0,47, 1,68, 0,02, -0,61, 0,38, 1,61, -0,64, 0,34, 1,69, 0,01, -0,59, 0,4, 1,57, -0,56, 0,44, 1,49, 0,01), (0,485, -0,2, -0,2, 1,48, -0,62, 0,57, 1,58, 0, -0,55, 0,45, 1,56, -0,62, 0,57, 1,58, 0,02, -0,59, 0,42, 1,67, -0,65, 0,52, 1,68, 0,02, -0,65, 0,52, 1,68, -0,64, 0,54, 1,65, 0,02, -0,56, 0,45, 1,58, -0,59, 0,42, 1,67, 0,01, -0,54, 0,46, 1,54, -0,51, 0,49, 1,45, 0,01), (0,496, -0,2, -0,17, 1,5, -0,56, 0,63, 1,52, 0, -0,5, 0,5, 1,52, -0,56, 0,63, 1,52, 0,02, -0,54, 0,48, 1,63, -0,59, 0,59, 1,63, 0,02, -0,59, 0,59, 1,63, -0,59, 0,61, 1,59, 0,02, -0,51, 0,5, 1,53, -0,54, 0,48, 1,63, 0,01, -0,5, 0,51, 1,5, -0,46, 0,53, 1,41, 0,01), (0,515, -0,18, -0,14, 1,51, -0,5, 0,68, 1,47, 0, -0,45, 0,54, 1,47, -0,5, 0,68, 1,47, 0,02, -0,49, 0,54, 1,59, -0,53, 0,65, 1,58, 0,02, -0,53, 0,65, 1,58, -0,52, 0,67, 1,54, 0,02, -0,45, 0,55, 1,49, -0,49, 0,54, 1,59, 0,01, -0,44, 0,55, 1,46, -0,41, 0,56, 1,36, 0,01), (0,54, -0,16, -0,11, 1,53, -0,43, 0,72, 1,4, 0, -0,38, 0,58, 1,42, -0,43, 0,72, 1,4, 0,02, -0,41, 0,59, 1,54, -0,45, 0,71, 1,52, 0,02, -0,45, 0,71, 1,52, -0,45, 0,72, 1,48, 0,02, -0,39, 0,59, 1,44, -0,41, 0,59, 1,54, 0,01, -0,38, 0,58, 1,4, -0,36, 0,58, 1,31, 0,01), (0,558, -0,12, -0,07, 1,55, -0,37, 0,74, 1,33, 0, -0,33, 0,61, 1,37, -0,37, 0,74, 1,33, 0,02, -0,35, 0,64, 1,48, -0,38, 0,75, 1,45, 0,02, -0,38, 0,75, 1,45, -0,38, 0,75, 1,41, 0,02, -0,33, 0,62, 1,38, -0,35, 0,64, 1,48, 0,01, -0,33, 0,61, 1,35, -0,31, 0,59, 1,25, 0,01), (0,613, -0,03, -0,02, 1,58, -0,39, 0,72, 1,28, 0, -0,33, 0,6, 1,33, -0,39, 0,72, 1,28, 0,02, -0,34, 0,65, 1,44, -0,39, 0,75, 1,4, 0,02, -0,39, 0,75, 1,4, -0,39, 0,75, 1,36, 0,02, -0,34, 0,61, 1,35, -0,34, 0,65, 1,44, 0,01, -0,34, 0,6, 1,31, -0,34, 0,56, 1,22, 0,01), (0,635, 0,05, 0, 1,59, -0,46, 0,68, 1,35, 0, -0,37, 0,57, 1,39, -0,46, 0,68, 1,35, 0,02, -0,37, 0,62, 1,5, -0,43, 0,71, 1,47, 0,02, -0,43, 0,71, 1,47, -0,45, 0,71, 1,43, 0,02, -0,38, 0,58, 1,41, -0,37, 0,62, 1,5, 0,01, -0,38, 0,56, 1,37, -0,39, 0,52, 1,28, 0,01), (0,646, 0,1, 0, 1,59, -0,48, 0,65, 1,45, 0, -0,38, 0,54, 1,47, -0,48, 0,65, 1,45, 0,02, -0,36, 0,59, 1,58, -0,44, 0,68, 1,56, 0,02, -0,44, 0,68, 1,56, -0,46, 0,67, 1,52, 0,02, -0,38, 0,55, 1,49, -0,36, 0,59, 1,58, 0,01, -0,39, 0,54, 1,45, -0,41, 0,5, 1,36, 0,01), (0,658, 0,17, 0,01, 1,59, -0,47, 0,61, 1,56, 0, -0,36, 0,51, 1,57, -0,47, 0,61, 1,56, 0,02, -0,33, 0,56, 1,67, -0,42, 0,64, 1,67, 0,02, -0,42, 0,64, 1,67, -0,44, 0,64, 1,63, 0,02, -0,36, 0,52, 1,58, -0,33, 0,56, 1,67, 0,01, -0,37, 0,51, 1,55, -0,4, 0,47, 1,46, 0,01), (0,669, 0,23, 0,02, 1,58, -0,44, 0,58, 1,65, 0, -0,33, 0,49, 1,64, -0,44, 0,58, 1,65, 0,02, -0,29, 0,54, 1,74, -0,38, 0,61, 1,75, 0,02, -0,38, 0,61, 1,75, -0,4, 0,61, 1,72, 0,02, -0,33, 0,5, 1,66, -0,29, 0,54, 1,74, 0,01, -0,34, 0,48, 1,62, -0,38, 0,44, 1,54, 0,01), (0,681, 0,28, 0,02, 1,57, -0,4, 0,55, 1,74, 0, -0,29, 0,47, 1,71, -0,4, 0,55, 1,74, 0,02, -0,23, 0,51, 1,81, -0,33, 0,59, 1,83, 0,02, -0,33, 0,59, 1,83, -0,36, 0,58, 1,8, 0,02, -0,28, 0,48, 1,73, -0,23, 0,51, 1,81, 0,01, -0,3, 0,46, 1,7, -0,35, 0,42, 1,62, 0,01), (0,694, 0,32, 0,02, 1,56, -0,35, 0,53, 1,82, 0, -0,23, 0,44, 1,78, -0,35, 0,53, 1,82, 0,02, -0,17, 0,49, 1,87, -0,26, 0,56, 1,9, 0,02, -0,26, 0,56, 1,9, -0,29, 0,55, 1,88, 0,02, -0,23, 0,45, 1,79, -0,17, 0,49, 1,87, 0,01, -0,25, 0,44, 1,76, -0,31, 0,4, 1,69, 0,01), (0,702, 0,36, 0,02, 1,54, -0,28, 0,5, 1,89, 0, -0,18, 0,42, 1,83, -0,28, 0,5, 1,89, 0,02, -0,11, 0,47, 1,92, -0,19, 0,53, 1,96, 0,02, -0,19, 0,53, 1,96, -0,23, 0,53, 1,94, 0,02, -0,17, 0,43, 1,85, -0,11, 0,47, 1,92, 0,01, -0,19, 0,42, 1,82, -0,26, 0,38, 1,75, 0,01), (0,708, 0,41, 0,01, 1,52, -0,19, 0,47, 1,98, 0, -0,09, 0,39, 1,9, -0,19, 0,47, 1,98, 0,02, -0,01, 0,43, 1,98, -0,09, 0,49, 2,04, 0,02, -0,09, 0,49, 2,04, -0,12, 0,49, 2,03, 0,02, -0,08, 0,4, 1,92, -0,01, 0,43, 1,98, 0,01, -0,11, 0,39, 1,89, -0,18, 0,36, 1,83, 0,01), (0,715, 0,46, 0,01, 1,49, -0,08, 0,42, 2,05, 0, 0,01, 0,35, 1,96, -0,08, 0,42, 2,05, 0,02, 0,1, 0,39, 2,03, 0,03, 0,45, 2,11, 0,02, 0,03, 0,45, 2,11, -0,01, 0,44, 2,09, 0,02, 0,03, 0,36, 1,98, 0,1, 0,39, 2,03, 0,01, -0,01, 0,35, 1,95, -0,09, 0,33, 1,9, 0,01), (0,719, 0,49, 0, 1,47, 0,01, 0,4, 2,09, 0, 0,09, 0,33, 1,99, 0,01, 0,4, 2,09, 0,02, 0,18, 0,36, 2,05, 0,12, 0,42, 2,14, 0,02, 0,12, 0,42, 2,14, 0,08, 0,41, 2,13, 0,02, 0,1, 0,34, 2,01, 0,18, 0,36, 2,05, 0,01, 0,07, 0,33, 1,99, -0,02, 0,3, 1,94, 0,01), (0,723, 0,55, -0,03, 1,45, 0,12, 0,34, 2,13, 0, 0,19, 0,28, 2,01, 0,12, 0,34, 2,13, 0,02, 0,29, 0,31, 2,07, 0,24, 0,36, 2,16, 0,02, 0,24, 0,36, 2,16, 0,2, 0,35, 2,15, 0,02, 0,21, 0,28, 2,03, 0,29, 0,31, 2,07, 0,01, 0,17, 0,27, 2,01, 0,08, 0,25, 1,97, 0,01), (0,729, 0,59, -0,02, 1,41, 0,26, 0,3, 2,15, 0, 0,31, 0,24, 2,03, 0,26, 0,3, 2,15, 0,02, 0,42, 0,27, 2,07, 0,37, 0,32, 2,17, 0,02, 0,37, 0,32, 2,17, 0,33, 0,31, 2,17, 0,02, 0,33, 0,25, 2,04, 0,42, 0,27, 2,07, 0,01, 0,29, 0,24, 2,03, 0,2, 0,22, 2, 0,01), (0,733, 0,61, -0,02, 1,38, 0,35, 0,27, 2,16, 0, 0,39, 0,22, 2,03, 0,35, 0,27, 2,16, 0,02, 0,5, 0,25, 2,07, 0,47, 0,29, 2,17, 0,02, 0,47, 0,29, 2,17, 0,43, 0,29, 2,18, 0,02, 0,41, 0,23, 2,04, 0,5, 0,25, 2,07, 0,01, 0,37, 0,22, 2,03, 0,28, 0,2, 2,01, 0,01), (0,742, 0,64, -0,03, 1,34, 0,47, 0,24, 2,16, 0, 0,49, 0,2, 2,02, 0,47, 0,24, 2,16, 0,02, 0,61, 0,22, 2,05, 0,59, 0,26, 2,16, 0,02, 0,59, 0,26, 2,16, 0,55, 0,26, 2,16, 0,02, 0,51, 0,2, 2,03, 0,61, 0,22, 2,05, 0,01, 0,47, 0,2, 2,03, 0,38, 0,18, 2,01, 0,01), (0,75, 0,67, -0,03, 1,3, 0,58, 0,21, 2,14, 0, 0,6, 0,17, 2, 0,58, 0,21, 2,14, 0,02, 0,71, 0,19, 2,01, 0,7, 0,23, 2,13, 0,02, 0,7, 0,23, 2,13, 0,66, 0,22, 2,14, 0,02, 0,62, 0,18, 2,01, 0,71, 0,19, 2,01, 0,01, 0,58, 0,17, 2,01, 0,48, 0,15, 2, 0,01), (0,756, 0,69, -0,03, 1,27, 0,67, 0,19, 2,12, 0, 0,67, 0,15, 1,98, 0,67, 0,19, 2,12, 0,02, 0,79, 0,17, 1,98, 0,79, 0,2, 2,09, 0,02, 0,79, 0,2, 2,09, 0,75, 0,2, 2,11, 0,02, 0,69, 0,16, 1,98, 0,79, 0,17, 1,98, 0,01, 0,65, 0,15, 1,98, 0,55, 0,14, 1,99, 0,01), (0,762, 0,7, -0,04, 1,24, 0,76, 0,17, 2,09, 0, 0,75, 0,14, 1,95, 0,76, 0,17, 2,09, 0,02, 0,87, 0,16, 1,94, 0,87, 0,18, 2,06, 0,02, 0,87, 0,18, 2,06, 0,84, 0,18, 2,07, 0,02, 0,77, 0,14, 1,95, 0,87, 0,16, 1,94, 0,01, 0,73, 0,14, 1,96, 0,63, 0,12, 1,97, 0,01), (0,769, 0,72, -0,04, 1,19, 0,87, 0,15, 2,04, 0, 0,85, 0,12, 1,9, 0,87, 0,15, 2,04, 0,02, 0,96, 0,13, 1,88, 0,98, 0,16, 1,99, 0,02, 0,98, 0,16, 1,99, 0,95, 0,16, 2,02, 0,02, 0,87, 0,12, 1,9, 0,96, 0,13, 1,88, 0,01, 0,83, 0,12, 1,91, 0,73, 0,11, 1,93, 0,01), (0,773, 0,73, -0,04, 1,15, 0,98, 0,13, 1,97, 0, 0,94, 0,1, 1,84, 0,98, 0,13, 1,97, 0,02, 1,06, 0,12, 1,81, 1,09, 0,14, 1,92, 0,02, 1,09, 0,14, 1,92, 1,06, 0,14, 1,94, 0,02, 0,96, 0,1, 1,84, 1,06, 0,12, 1,81, 0,01, 0,92, 0,1, 1,85, 0,83, 0,09, 1,88, 0,01), (0,777, 0,75, -0,04, 1,1, 1,09, 0,11, 1,9, 0, 1,03, 0,08, 1,77, 1,09, 0,11, 1,9, 0,02, 1,14, 0,1, 1,72, 1,19, 0,12, 1,83, 0,02, 1,19, 0,12, 1,83, 1,16, 0,12, 1,86, 0,02, 1,05, 0,09, 1,76, 1,14, 0,1, 1,72, 0,01, 1,02, 0,08, 1,78, 0,92, 0,07, 1,82, 0,01), (0,781, 0,75, -0,04, 1,06, 1,18, 0,09, 1,81, 0, 1,11, 0,07, 1,69, 1,18, 0,09, 1,81, 0,02, 1,22, 0,08, 1,63, 1,28, 0,1, 1,73, 0,02, 1,28, 0,1, 1,73, 1,25, 0,1, 1,77, 0,02, 1,13, 0,07, 1,68, 1,22, 0,08, 1,63, 0,01, 1,1, 0,07, 1,7, 1,01, 0,06, 1,75, 0,01), (0,785, 0,74, -0,02, 1,04, 1,26, 0,1, 1,74, 0, 1,17, 0,08, 1,63, 1,26, 0,1, 1,74, 0,02, 1,27, 0,09, 1,56, 1,34, 0,11, 1,65, 0,02, 1,34, 0,11, 1,65, 1,32, 0,11, 1,69, 0,02, 1,19, 0,08, 1,62, 1,27, 0,09, 1,56, 0,01, 1,16, 0,08, 1,64, 1,08, 0,07, 1,7, 0,01), (0,79, 0,74, -0,02, 1, 1,33, 0,09, 1,64, 0, 1,24, 0,07, 1,54, 1,33, 0,09, 1,64, 0,02, 1,33, 0,08, 1,46, 1,41, 0,09, 1,55, 0,02, 1,41, 0,09, 1,55, 1,39, 0,09, 1,58, 0,02, 1,26, 0,07, 1,53, 1,33, 0,08, 1,46, 0,01, 1,23, 0,07, 1,55, 1,15, 0,06, 1,62, 0,01), (0,794, 0,74, -0,02, 0,96, 1,4, 0,07, 1,54, 0, 1,29, 0,05, 1,44, 1,4, 0,07, 1,54, 0,02, 1,38, 0,06, 1,35, 1,46, 0,07, 1,43, 0,02, 1,46, 0,07, 1,43, 1,45, 0,07, 1,47, 0,02, 1,31, 0,06, 1,43, 1,38, 0,06, 1,35, 0,01, 1,28, 0,05, 1,46, 1,22, 0,05, 1,54, 0,01), (0,798, 0,74, -0,03, 0,92, 1,46, 0,05, 1,43, 0, 1,34, 0,04, 1,34, 1,46, 0,05, 1,43, 0,02, 1,41, 0,05, 1,25, 1,51, 0,06, 1,32, 0,02, 1,51, 0,06, 1,32, 1,5, 0,06, 1,36, 0,02, 1,36, 0,04, 1,33, 1,41, 0,05, 1,25, 0,01, 1,33, 0,04, 1,36, 1,28, 0,04, 1,44, 0,01), (0,804, 0,74, -0,03, 0,89, 1,5, 0,04, 1,33, 0, 1,37, 0,03, 1,25, 1,5, 0,04, 1,33, 0,02, 1,44, 0,03, 1,15, 1,54, 0,04, 1,21, 0,02, 1,54, 0,04, 1,21, 1,53, 0,04, 1,25, 0,02, 1,39, 0,03, 1,24, 1,44, 0,03, 1,15, 0,01, 1,37, 0,03, 1,27, 1,32, 0,03, 1,36, 0,01), (0,815, 0,74, -0,03, 0,85, 1,54, 0,03, 1,21, 0, 1,4, 0,02, 1,15, 1,54, 0,03, 1,21, 0,02, 1,46, 0,03, 1,05, 1,56, 0,04, 1,1, 0,02, 1,56, 0,04, 1,1, 1,56, 0,04, 1,14, 0,02, 1,42, 0,03, 1,14, 1,46, 0,03, 1,05, 0,01, 1,4, 0,02, 1,18, 1,36, 0,02, 1,27, 0,01), (0,823, 0,73, -0,03, 0,83, 1,56, 0,03, 1,12, 0, 1,42, 0,02, 1,07, 1,56, 0,03, 1,12, 0,02, 1,47, 0,03, 0,96, 1,58, 0,04, 1, 0,02, 1,58, 0,04, 1, 1,58, 0,03, 1,05, 0,02, 1,43, 0,02, 1,06, 1,47, 0,03, 0,96, 0,01, 1,42, 0,02, 1,1, 1,39, 0,02, 1,19, 0,01), (0,831, 0,73, -0,06, 0,77, 1,58, 0, 1,01, 0, 1,44, -0,01, 0,97, 1,58, 0, 1,01, 0,02, 1,48, 0, 0,85, 1,59, 0,01, 0,89, 0,02, 1,59, 0,01, 0,89, 1,59, 0, 0,93, 0,02, 1,45, -0,01, 0,95, 1,48, 0, 0,85, 0,01, 1,44, -0,01, 0,99, 1,41, -0,01, 1,09, 0,01), (0,838, 0,73, -0,06, 0,75, 1,59, 0, 0,91, 0, 1,45, -0,01, 0,88, 1,59, 0, 0,91, 0,02, 1,48, 0, 0,77, 1,59, 0, 0,79, 0,02, 1,59, 0, 0,79, 1,6, 0, 0,83, 0,02, 1,46, -0,01, 0,86, 1,48, 0, 0,77, 0,01, 1,45, -0,01, 0,9, 1,43, -0,02, 1, 0,01), (0,844, 0,72, -0,06, 0,72, 1,6, 0, 0,8, 0, 1,45, -0,01, 0,78, 1,6, 0, 0,8, 0,02, 1,47, -0,01, 0,66, 1,58, 0, 0,67, 0,02, 1,58, 0, 0,67, 1,59, 0, 0,71, 0,02, 1,46, -0,01, 0,76, 1,47, -0,01, 0,66, 0,01, 1,45, -0,01, 0,8, 1,45, -0,02, 0,9, 0,01), (0,85, 0,71, -0,06, 0,7, 1,59, 0, 0,68, 0, 1,44, -0,01, 0,69, 1,59, 0, 0,68, 0,02, 1,45, -0,01, 0,57, 1,57, 0, 0,56, 0,02, 1,57, 0, 0,56, 1,58, 0, 0,6, 0,02, 1,45, -0,01, 0,66, 1,45, -0,01, 0,57, 0,01, 1,45, -0,01, 0,7, 1,45, -0,02, 0,8, 0,01), (0,856, 0,7, -0,06, 0,67, 1,58, 0, 0,57, 0, 1,43, -0,01, 0,59, 1,58, 0, 0,57, 0,02, 1,42, -0,01, 0,47, 1,54, 0, 0,46, 0,02, 1,54, 0, 0,46, 1,56, 0, 0,49, 0,02, 1,44, -0,01, 0,57, 1,42, -0,01, 0,47, 0,01, 1,44, -0,01, 0,61, 1,45, -0,02, 0,71, 0,01), (0,862, 0,7, -0,07, 0,65, 1,55, 0, 0,47, 0, 1,41, -0,01, 0,5, 1,55, 0, 0,47, 0,02, 1,39, -0,01, 0,38, 1,51, 0, 0,35, 0,02, 1,51, 0, 0,35, 1,53, 0, 0,39, 0,02, 1,41, -0,01, 0,48, 1,39, -0,01, 0,38, 0,01, 1,42, -0,02, 0,51, 1,44, -0,02, 0,61, 0,01), (0,873, 0,69, -0,07, 0,63, 1,53, -0,01, 0,37, 0, 1,39, -0,02, 0,41, 1,53, -0,01, 0,37, 0,02, 1,36, -0,02, 0,29, 1,47, -0,01, 0,26, 0,02, 1,47, -0,01, 0,26, 1,5, -0,01, 0,29, 0,02, 1,39, -0,02, 0,39, 1,36, -0,02, 0,29, 0,01, 1,4, -0,02, 0,43, 1,43, -0,03, 0,52, 0,01), (0,892, 0,69, -0,08, 0,6, 1,5, -0,04, 0,27, 0, 1,37, -0,05, 0,33, 1,5, -0,04, 0,27, 0,02, 1,33, -0,05, 0,22, 1,44, -0,04, 0,17, 0,02, 1,44, -0,04, 0,17, 1,47, -0,04, 0,2, 0,02, 1,37, -0,05, 0,31, 1,33, -0,05, 0,22, 0,01, 1,38, -0,05, 0,35, 1,42, -0,05, 0,44, 0,01), (0,927, 0,7, -0,09, 0,56, 1,5, -0,09, 0,18, 0, 1,36, -0,09, 0,25, 1,5, -0,09, 0,18, 0,02, 1,32, -0,09, 0,14, 1,42, -0,09, 0,09, 0,02, 1,42, -0,09, 0,09, 1,45, -0,09, 0,11, 0,02, 1,36, -0,09, 0,23, 1,32, -0,09, 0,14, 0,01, 1,38, -0,09, 0,26, 1,42, -0,09, 0,35, 0,01), (0,965, 0,72, -0,1, 0,56, 1,55, -0,12, 0,26, 0, 1,41, -0,12, 0,31, 1,55, -0,12, 0,26, 0,02, 1,38, -0,11, 0,19, 1,49, -0,11, 0,15, 0,02, 1,49, -0,11, 0,15, 1,52, -0,12, 0,19, 0,02, 1,41, -0,12, 0,29, 1,38, -0,11, 0,19, 0,01, 1,43, -0,12, 0,33, 1,46, -0,12, 0,42, 0,01), (0,977, 0,74, -0,1, 0,57, 1,59, -0,13, 0,38, 0, 1,45, -0,12, 0,41, 1,59, -0,13, 0,38, 0,02, 1,43, -0,11, 0,29, 1,54, -0,11, 0,26, 0,02, 1,54, -0,11, 0,26, 1,57, -0,12, 0,3, 0,02, 1,45, -0,12, 0,39, 1,43, -0,11, 0,29, 0,01, 1,46, -0,12, 0,43, 1,48, -0,13, 0,52, 0,01), (0,987, 0,75, -0,1, 0,59, 1,62, -0,14, 0,49, 0, 1,48, -0,13, 0,51, 1,62, -0,14, 0,49, 0,02, 1,47, -0,12, 0,39, 1,59, -0,12, 0,38, 0,02, 1,59, -0,12, 0,38, 1,61, -0,13, 0,41, 0,02, 1,48, -0,13, 0,49, 1,47, -0,12, 0,39, 0,01, 1,49, -0,13, 0,53, 1,5, -0,14, 0,63, 0,01), (0,996, 0,76, -0,08, 0,64, 1,64, -0,13, 0,63, 0, 1,49, -0,12, 0,63, 1,64, -0,13, 0,63, 0,02, 1,5, -0,11, 0,51, 1,62, -0,11, 0,51, 0,02, 1,62, -0,11, 0,51, 1,63, -0,12, 0,55, 0,02, 1,5, -0,12, 0,61, 1,5, -0,11, 0,51, 0,01, 1,5, -0,12, 0,65, 1,5, -0,14, 0,75, 0,01), (1,006, 0,77, -0,08, 0,66, 1,64, -0,13, 0,73, 0, 1,5, -0,13, 0,72, 1,64, -0,13, 0,73, 0,02, 1,52, -0,11, 0,6, 1,63, -0,12, 0,61, 0,02, 1,63, -0,12, 0,61, 1,64, -0,12, 0,65, 0,02, 1,51, -0,12, 0,7, 1,52, -0,11, 0,6, 0,01, 1,5, -0,13, 0,74, 1,5, -0,14, 0,83, 0,01), (1,021, 0,78, -0,08, 0,69, 1,64, -0,13, 0,84, 0, 1,5, -0,12, 0,81, 1,64, -0,13, 0,84, 0,02, 1,53, -0,1, 0,7, 1,64, -0,11, 0,72, 0,02, 1,64, -0,11, 0,72, 1,65, -0,12, 0,76, 0,02, 1,51, -0,12, 0,79, 1,53, -0,1, 0,7, 0,01, 1,5, -0,13, 0,83, 1,48, -0,14, 0,93, 0,01), (1,033, 0,78, -0,08, 0,71, 1,63, -0,13, 0,94, 0, 1,49, -0,12, 0,9, 1,63, -0,13, 0,94, 0,02, 1,53, -0,1, 0,79, 1,64, -0,11, 0,82, 0,02, 1,64, -0,11, 0,82, 1,64, -0,12, 0,86, 0,02, 1,5, -0,12, 0,88, 1,53, -0,1, 0,79, 0,01, 1,49, -0,13, 0,92, 1,46, -0,14, 1,01, 0,01), (1,04, 0,79, -0,08, 0,74, 1,61, -0,12, 1,05, 0, 1,47, -0,11, 1, 1,61, -0,12, 1,05, 0,02, 1,52, -0,09, 0,89, 1,63, -0,1, 0,93, 0,02, 1,63, -0,1, 0,93, 1,63, -0,1, 0,97, 0,02, 1,49, -0,11, 0,98, 1,52, -0,09, 0,89, 0,01, 1,47, -0,12, 1,02, 1,44, -0,13, 1,11, 0,01), (1,046, 0,79, -0,08, 0,78, 1,58, -0,1, 1,16, 0, 1,45, -0,1, 1,09, 1,58, -0,1, 1,16, 0,02, 1,51, -0,08, 0,99, 1,61, -0,08, 1,04, 0,02, 1,61, -0,08, 1,04, 1,61, -0,09, 1,08, 0,02, 1,46, -0,1, 1,08, 1,51, -0,08, 0,99, 0,01, 1,45, -0,1, 1,11, 1,4, -0,12, 1,2, 0,01), (1,052, 0,79, -0,08, 0,81, 1,54, -0,09, 1,26, 0, 1,42, -0,09, 1,19, 1,54, -0,09, 1,26, 0,02, 1,48, -0,07, 1,09, 1,58, -0,07, 1,15, 0,02, 1,58, -0,07, 1,15, 1,58, -0,08, 1,19, 0,02, 1,43, -0,09, 1,17, 1,48, -0,07, 1,09, 0,01, 1,41, -0,09, 1,21, 1,36, -0,11, 1,29, 0,01), (1,058, 0,79, -0,08, 0,84, 1,49, -0,08, 1,37, 0, 1,38, -0,08, 1,28, 1,49, -0,08, 1,37, 0,02, 1,45, -0,06, 1,19, 1,55, -0,06, 1,26, 0,02, 1,55, -0,06, 1,26, 1,53, -0,06, 1,3, 0,02, 1,39, -0,08, 1,27, 1,45, -0,06, 1,19, 0,01, 1,37, -0,09, 1,3, 1,31, -0,11, 1,38, 0,01), (1,065, 0,78, -0,09, 0,87, 1,44, -0,07, 1,46, 0, 1,33, -0,07, 1,36, 1,44, -0,07, 1,46, 0,02, 1,41, -0,05, 1,28, 1,5, -0,05, 1,36, 0,02, 1,5, -0,05, 1,36, 1,48, -0,05, 1,4, 0,02, 1,35, -0,07, 1,36, 1,41, -0,05, 1,28, 0,01, 1,32, -0,08, 1,38, 1,25, -0,1, 1,46, 0,01), (1,073, 0,78, -0,09, 0,9, 1,38, -0,06, 1,54, 0, 1,28, -0,06, 1,44, 1,38, -0,06, 1,54, 0,02, 1,37, -0,03, 1,36, 1,45, -0,03, 1,45, 0,02, 1,45, -0,03, 1,45, 1,43, -0,04, 1,48, 0,02, 1,3, -0,06, 1,43, 1,37, -0,03, 1,36, 0,01, 1,27, -0,07, 1,46, 1,2, -0,09, 1,52, 0,01), (1,083, 0,77, -0,09, 0,93, 1,31, -0,04, 1,62, 0, 1,22, -0,05, 1,51, 1,31, -0,04, 1,62, 0,02, 1,32, -0,02, 1,44, 1,39, -0,01, 1,53, 0,02, 1,39, -0,01, 1,53, 1,37, -0,02, 1,57, 0,02, 1,24, -0,04, 1,5, 1,32, -0,02, 1,44, 0,01, 1,21, -0,05, 1,52, 1,14, -0,07, 1,59, 0,01), (1,094, 0,76, -0,08, 0,96, 1,24, -0,02, 1,69, 0, 1,16, -0,03, 1,57, 1,24, -0,02, 1,69, 0,02, 1,26, 0, 1,51, 1,33, 0, 1,61, 0,02, 1,33, 0, 1,61, 1,3, 0, 1,64, 0,02, 1,18, -0,03, 1,57, 1,26, 0, 1,51, 0,01, 1,15, -0,04, 1,59, 1,07, -0,06, 1,64, 0,01), (1,104, 0,75, -0,09, 0,99, 1,14, -0,01, 1,78, 0, 1,07, -0,03, 1,65, 1,14, -0,01, 1,78, 0,02, 1,18, 0, 1,6, 1,23, 0,01, 1,71, 0,02, 1,23, 0,01, 1,71, 1,21, 0, 1,74, 0,02, 1,09, -0,02, 1,65, 1,18, 0, 1,6, 0,01, 1,06, -0,03, 1,66, 0,97, -0,05, 1,71, 0,01), (1,11, 0,73, -0,1, 1,02, 1,05, -0,02, 1,84, 0, 1, -0,03, 1,7, 1,05, -0,02, 1,84, 0,02, 1,11, 0, 1,67, 1,15, 0,01, 1,78, 0,02, 1,15, 0,01, 1,78, 1,12, 0, 1,8, 0,02, 1,02, -0,03, 1,7, 1,11, 0, 1,67, 0,01, 0,98, -0,04, 1,72, 0,89, -0,06, 1,76, 0,01), (1,117, 0,72, -0,1, 1,05, 0,95, -0,03, 1,89, 0, 0,91, -0,04, 1,75, 0,95, -0,03, 1,89, 0,02, 1,03, -0,01, 1,73, 1,06, 0, 1,84, 0,02, 1,06, 0, 1,84, 1,03, -0,01, 1,86, 0,02, 0,93, -0,03, 1,75, 1,03, -0,01, 1,73, 0,01, 0,9, -0,04, 1,77, 0,8, -0,07, 1,79, 0,01), (1,123, 0,7, -0,11, 1,08, 0,86, -0,03, 1,94, 0, 0,83, -0,04, 1,79, 0,86, -0,03, 1,94, 0,02, 0,95, -0,01, 1,78, 0,97, 0, 1,89, 0,02, 0,97, 0, 1,89, 0,93, -0,01, 1,91, 0,02, 0,85, -0,04, 1,8, 0,95, -0,01, 1,78, 0,01, 0,81, -0,05, 1,8, 0,72, -0,07, 1,82, 0,01), (1,129, 0,68, -0,12, 1,1, 0,76, -0,04, 1,97, 0, 0,74, -0,05, 1,83, 0,76, -0,04, 1,97, 0,02, 0,86, -0,02, 1,82, 0,87, -0,01, 1,94, 0,02, 0,87, -0,01, 1,94, 0,83, -0,02, 1,96, 0,02, 0,76, -0,04, 1,83, 0,86, -0,02, 1,82, 0,01, 0,73, -0,05, 1,84, 0,63, -0,08, 1,85, 0,01), (1,138, 0,66, -0,13, 1,12, 0,66, -0,05, 2, 0, 0,66, -0,06, 1,85, 0,66, -0,05, 2, 0,02, 0,78, -0,03, 1,86, 0,78, -0,02, 1,97, 0,02, 0,78, -0,02, 1,97, 0,74, -0,03, 1,99, 0,02, 0,68, -0,06, 1,86, 0,78, -0,03, 1,86, 0,01, 0,64, -0,07, 1,86, 0,55, -0,09, 1,86, 0,01), (1,152, 0,64, -0,14, 1,14, 0,57, -0,08, 2,02, 0, 0,58, -0,09, 1,87, 0,57, -0,08, 2,02, 0,02, 0,69, -0,06, 1,89, 0,68, -0,05, 2,01, 0,02, 0,68, -0,05, 2,01, 0,65, -0,06, 2,02, 0,02, 0,6, -0,08, 1,88, 0,69, -0,06, 1,89, 0,01, 0,56, -0,09, 1,88, 0,46, -0,12, 1,87, 0,01), (1,167, 0,63, -0,17, 1,15, 0,49, -0,13, 2,01, 0, 0,51, -0,13, 1,87, 0,49, -0,13, 2,01, 0,02, 0,62, -0,11, 1,89, 0,6, -0,1, 2,01, 0,02, 0,6, -0,1, 2,01, 0,56, -0,11, 2,02, 0,02, 0,53, -0,13, 1,88, 0,62, -0,11, 1,89, 0,01, 0,49, -0,14, 1,87, 0,39, -0,16, 1,86, 0,01), (1,175, 0,6, -0,19, 1,18, 0,39, -0,17, 2,03, 0, 0,43, -0,17, 1,89, 0,39, -0,17, 2,03, 0,02, 0,54, -0,16, 1,92, 0,51, -0,15, 2,04, 0,02, 0,51, -0,15, 2,04, 0,47, -0,16, 2,04, 0,02, 0,45, -0,17, 1,9, 0,54, -0,16, 1,92, 0,01, 0,41, -0,18, 1,89, 0,31, -0,19, 1,87, 0,01), (1,183, 0,56, -0,21, 1,2, 0,3, -0,21, 2,04, 0, 0,34, -0,21, 1,9, 0,3, -0,21, 2,04, 0,02, 0,46, -0,2, 1,95, 0,42, -0,2, 2,06, 0,02, 0,42, -0,2, 2,06, 0,38, -0,2, 2,06, 0,02, 0,36, -0,21, 1,92, 0,46, -0,2, 1,95, 0,01, 0,32, -0,21, 1,91, 0,23, -0,22, 1,88, 0,01), (1,192, 0,53, -0,23, 1,23, 0,2, -0,24, 2,05, 0, 0,26, -0,24, 1,91, 0,2, -0,24, 2,05, 0,02, 0,36, -0,24, 1,97, 0,32, -0,24, 2,07, 0,02, 0,32, -0,24, 2,07, 0,28, -0,24, 2,07, 0,02, 0,27, -0,24, 1,93, 0,36, -0,24, 1,97, 0,01, 0,23, -0,24, 1,91, 0,14, -0,25, 1,88, 0,01), (1,2, 0,49, -0,24, 1,26, 0,1, -0,27, 2,05, 0, 0,17, -0,27, 1,92, 0,1, -0,27, 2,05, 0,02, 0,27, -0,27, 1,98, 0,22, -0,28, 2,08, 0,02, 0,22, -0,28, 2,08, 0,18, -0,28, 2,08, 0,02, 0,18, -0,27, 1,93, 0,27, -0,27, 1,98, 0,01, 0,14, -0,27, 1,92, 0,05, -0,27, 1,87, 0,01), (1,217, 0,45, -0,25, 1,28, 0,01, -0,29, 2,05, 0, 0,08, -0,28, 1,92, 0,01, -0,29, 2,05, 0,02, 0,18, -0,29, 1,98, 0,12, -0,29, 2,09, 0,02, 0,12, -0,29, 2,09, 0,08, -0,29, 2,08, 0,02, 0,09, -0,28, 1,93, 0,18, -0,29, 1,98, 0,01, 0,06, -0,28, 1,92, -0,03, -0,27, 1,87, 0,01), (1,233, 0,41, -0,26, 1,31, -0,09, -0,3, 2,04, 0, 0, -0,29, 1,91, -0,09, -0,3, 2,04, 0,02, 0,09, -0,3, 1,99, 0,03, -0,31, 2,08, 0,02, 0,03, -0,31, 2,08, -0,02, -0,3, 2,07, 0,02, 0,01, -0,29, 1,93, 0,09, -0,3, 1,99, 0,01, -0,02, -0,29, 1,91, -0,11, -0,28, 1,85, 0,01), (1,244, 0,36, -0,27, 1,34, -0,19, -0,28, 2,02, 0, -0,09, -0,28, 1,91, -0,19, -0,28, 2,02, 0,02, -0,01, -0,3, 1,99, -0,08, -0,3, 2,08, 0,02, -0,08, -0,3, 2,08, -0,12, -0,29, 2,07, 0,02, -0,08, -0,28, 1,93, -0,01, -0,3, 1,99, 0,01, -0,11, -0,28, 1,9, -0,19, -0,26, 1,84, 0,01), (1,254, 0,32, -0,28, 1,36, -0,28, -0,26, 2,01, 0, -0,18, -0,26, 1,9, -0,28, -0,26, 2,01, 0,02, -0,1, -0,28, 1,99, -0,18, -0,28, 2,07, 0,02, -0,18, -0,28, 2,07, -0,22, -0,27, 2,06, 0,02, -0,17, -0,27, 1,92, -0,1, -0,28, 1,99, 0,01, -0,2, -0,26, 1,89, -0,28, -0,24, 1,82, 0,01), (1,265, 0,27, -0,29, 1,39, -0,38, -0,24, 1,98, 0, -0,27, -0,24, 1,88, -0,38, -0,24, 1,98, 0,02, -0,2, -0,27, 1,98, -0,28, -0,26, 2,06, 0,02, -0,28, -0,26, 2,06, -0,32, -0,25, 2,04, 0,02, -0,26, -0,25, 1,9, -0,2, -0,27, 1,98, 0,01, -0,29, -0,24, 1,87, -0,35, -0,22, 1,8, 0,01), (1,29, 0,22, -0,29, 1,41, -0,47, -0,21, 1,96, 0, -0,35, -0,22, 1,87, -0,47, -0,21, 1,96, 0,02, -0,29, -0,25, 1,96, -0,38, -0,23, 2,04, 0,02, -0,38, -0,23, 2,04, -0,41, -0,23, 2,01, 0,02, -0,34, -0,22, 1,89, -0,29, -0,25, 1,96, 0,01, -0,37, -0,22, 1,85, -0,43, -0,2, 1,78, 0,01), (1,319, 0,18, -0,29, 1,44, -0,54, -0,17, 1,93, 0, -0,42, -0,19, 1,85, -0,54, -0,17, 1,93, 0,02, -0,37, -0,22, 1,95, -0,46, -0,21, 2,02, 0,02, -0,46, -0,21, 2,02, -0,5, -0,19, 1,99, 0,02, -0,42, -0,2, 1,87, -0,37, -0,22, 1,95, 0,01, -0,44, -0,19, 1,84, -0,49, -0,16, 1,75, 0,01), (1,402, 0,16, -0,31, 1,4, -0,47, -0,11, 1,98, 0, -0,37, -0,14, 1,88, -0,47, -0,11, 1,98, 0,02, -0,3, -0,19, 1,97, -0,39, -0,16, 2,05, 0,02, -0,39, -0,16, 2,05, -0,42, -0,14, 2,03, 0,02, -0,36, -0,15, 1,9, -0,3, -0,19, 1,97, 0,01, -0,38, -0,13, 1,87, -0,44, -0,09, 1,8, 0,01), (1,435, 0,17, -0,31, 1,36, -0,38, -0,1, 2, 0, -0,29, -0,14, 1,9, -0,38, -0,1, 2, 0,02, -0,22, -0,18, 1,98, -0,29, -0,15, 2,07, 0,02, -0,29, -0,15, 2,07, -0,33, -0,14, 2,05, 0,02, -0,28, -0,14, 1,91, -0,22, -0,18, 1,98, 0,01, -0,31, -0,13, 1,89, -0,37, -0,08, 1,82, 0,01), (1,452, 0,19, -0,32, 1,31, -0,29, -0,1, 2,01, 0, -0,21, -0,13, 1,9, -0,29, -0,1, 2,01, 0,02, -0,13, -0,18, 1,97, -0,2, -0,15, 2,07, 0,02, -0,2, -0,15, 2,07, -0,23, -0,13, 2,06, 0,02, -0,2, -0,14, 1,91, -0,13, -0,18, 1,97, 0,01, -0,23, -0,12, 1,89, -0,3, -0,08, 1,83, 0,01), (1,469, 0,2, -0,31, 1,27, -0,2, -0,08, 2,01, 0, -0,14, -0,12, 1,89, -0,2, -0,08, 2,01, 0,02, -0,05, -0,17, 1,96, -0,1, -0,14, 2,06, 0,02, -0,1, -0,14, 2,06, -0,14, -0,12, 2,05, 0,02, -0,13, -0,13, 1,9, -0,05, -0,17, 1,96, 0,01, -0,16, -0,11, 1,88, -0,23, -0,07, 1,83, 0,01), (1,502, 0,21, -0,31, 1,22, -0,11, -0,08, 2, 0, -0,06, -0,12, 1,87, -0,11, -0,08, 2, 0,02, 0,04, -0,16, 1,93, -0,01, -0,13, 2,04, 0,02, -0,01, -0,13, 2,04, -0,04, -0,11, 2,03, 0,02, -0,05, -0,13, 1,89, 0,04, -0,16, 1,93, 0,01, -0,08, -0,11, 1,87, -0,16, -0,08, 1,83, 0,01), (1,527, 0,21, -0,26, 1,21, -0,02, -0,06, 2,04, 0, 0,02, -0,09, 1,9, -0,02, -0,06, 2,04, 0,02, 0,12, -0,12, 1,95, 0,09, -0,1, 2,06, 0,02, 0,09, -0,1, 2,06, 0,05, -0,08, 2,06, 0,02, 0,03, -0,1, 1,91, 0,12, -0,12, 1,95, 0,01, 0, -0,09, 1,9, -0,09, -0,06, 1,87, 0,01), (1,569, 0,21, -0,25, 1,21, 0,07, -0,08, 2,06, 0, 0,09, -0,11, 1,92, 0,07, -0,08, 2,06, 0,02, 0,21, -0,14, 1,95, 0,19, -0,12, 2,06, 0,02, 0,19, -0,12, 2,06, 0,15, -0,11, 2,07, 0,02, 0,11, -0,12, 1,93, 0,21, -0,14, 1,95, 0,01, 0,07, -0,11, 1,92, -0,02, -0,08, 1,9, 0,01), (1,598, 0,21, -0,25, 1,21, 0,14, -0,15, 2,08, 0, 0,15, -0,17, 1,94, 0,14, -0,15, 2,08, 0,02, 0,27, -0,2, 1,96, 0,26, -0,18, 2,08, 0,02, 0,26, -0,18, 2,08, 0,22, -0,17, 2,09, 0,02, 0,17, -0,17, 1,95, 0,27, -0,2, 1,96, 0,01, 0,13, -0,16, 1,94, 0,04, -0,14, 1,93, 0,01), (1,652, 0,24, -0,25, 1,23, 0,18, -0,24, 2,11, 0, 0,19, -0,24, 1,96, 0,18, -0,24, 2,11, 0,02, 0,31, -0,27, 1,97, 0,3, -0,26, 2,09, 0,02, 0,3, -0,26, 2,09, 0,26, -0,26, 2,1, 0,02, 0,21, -0,24, 1,97, 0,31, -0,27, 1,97, 0,01, 0,17, -0,24, 1,97, 0,07, -0,21, 1,96, 0,01); s 1,7 |  |  |  |  |  |  |  |  |  |  |  |  |  |
| Goblin:helm |  |  | bahn (0, -0,49, -0,4, 0,4, 0,13, -0,97, 0,36, 0, 0,47, 0,42, 0,33, 0,85, 0,09, 0,48, 0), (0,048, -0,53, -0,44, 0,44, 0,07, -1,03, 0,42, 0, 0,46, 0,4, 0,31, 0,84, 0,06, 0,42, 0), (0,073, -0,56, -0,49, 0,49, 0,04, -1,08, 0,51, 0, 0,47, 0,38, 0,3, 0,84, 0,03, 0,4, 0), (0,094, -0,6, -0,55, 0,57, 0,03, -1,11, 0,61, 0, 0,48, 0,36, 0,3, 0,85, 0, 0,39, 0), (0,11, -0,63, -0,59, 0,66, 0,01, -1,13, 0,71, 0, 0,51, 0,34, 0,32, 0,87, -0,03, 0,41, 0), (0,127, -0,66, -0,62, 0,76, -0,01, -1,14, 0,81, 0, 0,55, 0,31, 0,34, 0,89, -0,06, 0,44, 0), (0,14, -0,7, -0,62, 0,85, -0,05, -1,15, 0,91, 0, 0,58, 0,29, 0,36, 0,9, -0,09, 0,47, 0), (0,15, -0,73, -0,6, 0,94, -0,09, -1,15, 1,02, 0, 0,6, 0,28, 0,38, 0,92, -0,11, 0,51, 0), (0,16, -0,76, -0,57, 1,02, -0,14, -1,13, 1,14, 0, 0,63, 0,26, 0,4, 0,94, -0,13, 0,54, 0), (0,169, -0,78, -0,54, 1,08, -0,18, -1,11, 1,24, 0, 0,65, 0,25, 0,42, 0,95, -0,14, 0,58, 0), (0,173, -0,79, -0,51, 1,1, -0,22, -1,08, 1,33, 0, 0,66, 0,25, 0,43, 0,95, -0,14, 0,59, 0), (0,179, -0,82, -0,47, 1,13, -0,28, -1,03, 1,45, 0, 0,67, 0,24, 0,44, 0,96, -0,15, 0,61, 0), (0,185, -0,84, -0,43, 1,15, -0,33, -0,97, 1,56, 0, 0,68, 0,24, 0,45, 0,97, -0,15, 0,64, 0), (0,19, -0,85, -0,4, 1,17, -0,37, -0,91, 1,63, 0, 0,69, 0,24, 0,46, 0,97, -0,15, 0,65, 0), (0,194, -0,86, -0,37, 1,18, -0,41, -0,85, 1,7, 0, 0,7, 0,23, 0,47, 0,98, -0,15, 0,67, 0), (0,2, -0,87, -0,32, 1,2, -0,46, -0,75, 1,79, 0, 0,71, 0,23, 0,49, 0,98, -0,16, 0,69, 0), (0,206, -0,88, -0,29, 1,2, -0,5, -0,65, 1,86, 0, 0,71, 0,23, 0,49, 0,99, -0,16, 0,71, 0), (0,213, -0,89, -0,27, 1,2, -0,54, -0,55, 1,91, 0, 0,72, 0,23, 0,5, 0,99, -0,16, 0,72, 0), (0,219, -0,9, -0,24, 1,2, -0,59, -0,44, 1,95, 0, 0,73, 0,23, 0,51, 0,99, -0,16, 0,73, 0), (0,225, -0,9, -0,21, 1,2, -0,63, -0,33, 1,98, 0, 0,73, 0,23, 0,52, 1, -0,16, 0,75, 0), (0,231, -0,91, -0,19, 1,19, -0,67, -0,21, 2, 0, 0,74, 0,23, 0,53, 1, -0,15, 0,76, 0), (0,24, -0,89, -0,22, 1,2, -0,69, -0,1, 2,01, 0, 0,71, 0,29, 0,52, 1, -0,08, 0,74, 0), (0,248, -0,85, -0,27, 1,21, -0,7, -0,02, 2, 0, 0,68, 0,37, 0,5, 1, 0,02, 0,71, 0), (0,256, -0,82, -0,32, 1,23, -0,73, 0,04, 1,98, 0, 0,63, 0,45, 0,49, 0,98, 0,12, 0,68, 0), (0,267, -0,77, -0,37, 1,25, -0,79, 0,1, 1,94, 0, 0,56, 0,53, 0,49, 0,95, 0,23, 0,65, 0), (0,271, -0,71, -0,45, 1,26, -0,8, 0,04, 1,94, 0, 0,5, 0,59, 0,49, 0,92, 0,32, 0,63, 0), (0,277, -0,62, -0,55, 1,27, -0,81, -0,07, 1,93, 0, 0,4, 0,66, 0,49, 0,85, 0,44, 0,61, 0), (0,281, -0,54, -0,61, 1,28, -0,81, -0,15, 1,93, 0, 0,33, 0,71, 0,5, 0,8, 0,51, 0,59, 0), (0,288, -0,43, -0,68, 1,28, -0,79, -0,29, 1,92, 0, 0,22, 0,75, 0,52, 0,71, 0,61, 0,58, 0), (0,292, -0,34, -0,73, 1,27, -0,77, -0,39, 1,91, 0, 0,14, 0,77, 0,54, 0,65, 0,67, 0,58, 0), (0,296, -0,25, -0,76, 1,26, -0,74, -0,49, 1,89, 0, 0,07, 0,79, 0,56, 0,58, 0,72, 0,58, 0), (0,3, -0,17, -0,79, 1,25, -0,69, -0,6, 1,87, 0, 0, 0,79, 0,58, 0,51, 0,76, 0,59, 0), (0,302, -0,09, -0,81, 1,23, -0,62, -0,7, 1,87, 0, -0,04, 0,79, 0,59, 0,48, 0,77, 0,6, 0), (0,304, -0,02, -0,83, 1,2, -0,54, -0,81, 1,86, 0, -0,07, 0,79, 0,61, 0,45, 0,79, 0,61, 0), (0,306, 0,06, -0,84, 1,18, -0,45, -0,9, 1,85, 0, -0,1, 0,79, 0,62, 0,42, 0,8, 0,62, 0), (0,308, 0,13, -0,84, 1,15, -0,34, -0,99, 1,83, 0, -0,13, 0,79, 0,63, 0,39, 0,81, 0,63, 0), (0,31, 0,2, -0,83, 1,12, -0,23, -1,06, 1,81, 0, -0,16, 0,78, 0,65, 0,35, 0,82, 0,64, 0), (0,313, 0,28, -0,82, 1,1, -0,11, -1,12, 1,78, 0, -0,19, 0,77, 0,66, 0,32, 0,83, 0,65, 0), (0,315, 0,35, -0,8, 1,07, 0,01, -1,17, 1,74, 0, -0,22, 0,76, 0,68, 0,29, 0,83, 0,66, 0), (0,317, 0,42, -0,78, 1,04, 0,14, -1,21, 1,71, 0, -0,25, 0,75, 0,69, 0,26, 0,84, 0,67, 0), (0,319, 0,48, -0,75, 1,01, 0,27, -1,23, 1,66, 0, -0,28, 0,74, 0,7, 0,23, 0,84, 0,68, 0), (0,321, 0,54, -0,71, 0,98, 0,41, -1,24, 1,62, 0, -0,31, 0,72, 0,72, 0,2, 0,84, 0,7, 0), (0,323, 0,6, -0,67, 0,95, 0,54, -1,23, 1,57, 0, -0,33, 0,71, 0,73, 0,17, 0,84, 0,71, 0), (0,325, 0,66, -0,62, 0,92, 0,67, -1,21, 1,52, 0, -0,36, 0,69, 0,74, 0,14, 0,84, 0,72, 0), (0,327, 0,7, -0,57, 0,9, 0,8, -1,17, 1,47, 0, -0,38, 0,67, 0,76, 0,11, 0,83, 0,73, 0), (0,329, 0,75, -0,51, 0,87, 0,93, -1,12, 1,42, 0, -0,41, 0,65, 0,77, 0,08, 0,83, 0,74, 0), (0,331, 0,79, -0,45, 0,85, 1,05, -1,06, 1,36, 0, -0,43, 0,63, 0,78, 0,05, 0,82, 0,75, 0), (0,333, 0,82, -0,39, 0,82, 1,16, -0,98, 1,31, 0, -0,45, 0,61, 0,8, 0,03, 0,82, 0,76, 0), (0,335, 0,84, -0,34, 0,79, 1,25, -0,91, 1,24, 0, -0,47, 0,59, 0,8, 0, 0,81, 0,75, 0), (0,338, 0,85, -0,29, 0,76, 1,33, -0,84, 1,18, 0, -0,49, 0,58, 0,8, -0,03, 0,81, 0,75, 0), (0,34, 0,86, -0,25, 0,73, 1,41, -0,76, 1,11, 0, -0,51, 0,56, 0,8, -0,06, 0,81, 0,74, 0), (0,342, 0,87, -0,2, 0,7, 1,47, -0,67, 1,05, 0, -0,52, 0,54, 0,8, -0,09, 0,81, 0,74, 0), (0,344, 0,87, -0,15, 0,67, 1,53, -0,57, 0,98, 0, -0,54, 0,52, 0,81, -0,11, 0,8, 0,73, 0), (0,346, 0,87, -0,1, 0,64, 1,58, -0,47, 0,91, 0, -0,56, 0,5, 0,81, -0,14, 0,8, 0,73, 0), (0,348, 0,87, -0,05, 0,61, 1,61, -0,36, 0,85, 0, -0,57, 0,48, 0,81, -0,17, 0,79, 0,72, 0), (0,35, 0,86, 0, 0,59, 1,64, -0,25, 0,78, 0, -0,59, 0,45, 0,82, -0,2, 0,78, 0,72, 0), (0,352, 0,85, 0,05, 0,56, 1,66, -0,14, 0,72, 0, -0,6, 0,43, 0,82, -0,22, 0,77, 0,71, 0), (0,354, 0,84, 0,09, 0,54, 1,66, -0,03, 0,66, 0, -0,61, 0,41, 0,82, -0,25, 0,76, 0,71, 0), (0,356, 0,82, 0,14, 0,52, 1,66, 0,09, 0,6, 0, -0,63, 0,38, 0,82, -0,28, 0,75, 0,71, 0), (0,358, 0,8, 0,19, 0,5, 1,64, 0,21, 0,54, 0, -0,64, 0,36, 0,83, -0,3, 0,74, 0,7, 0), (0,36, 0,78, 0,23, 0,48, 1,61, 0,32, 0,48, 0, -0,65, 0,34, 0,83, -0,33, 0,72, 0,7, 0), (0,363, 0,75, 0,27, 0,46, 1,58, 0,44, 0,43, 0, -0,66, 0,31, 0,83, -0,35, 0,71, 0,7, 0), (0,365, 0,73, 0,31, 0,44, 1,53, 0,55, 0,39, 0, -0,66, 0,28, 0,84, -0,38, 0,69, 0,7, 0), (0,367, 0,7, 0,35, 0,43, 1,47, 0,66, 0,34, 0, -0,67, 0,26, 0,84, -0,4, 0,68, 0,7, 0), (0,371, 0,66, 0,39, 0,41, 1,4, 0,77, 0,3, 0, -0,69, 0,22, 0,84, -0,45, 0,65, 0,69, 0), (0,375, 0,62, 0,43, 0,39, 1,31, 0,88, 0,26, 0, -0,7, 0,18, 0,85, -0,5, 0,62, 0,68, 0), (0,379, 0,58, 0,46, 0,38, 1,22, 0,98, 0,23, 0, -0,71, 0,13, 0,85, -0,55, 0,59, 0,68, 0), (0,383, 0,54, 0,49, 0,36, 1,12, 1,08, 0,2, 0, -0,71, 0,09, 0,86, -0,59, 0,56, 0,67, 0), (0,388, 0,49, 0,52, 0,35, 1, 1,16, 0,17, 0, -0,72, 0,05, 0,86, -0,63, 0,52, 0,67, 0), (0,392, 0,44, 0,54, 0,34, 0,89, 1,23, 0,15, 0, -0,72, 0, 0,87, -0,67, 0,47, 0,67, 0), (0,396, 0,4, 0,56, 0,33, 0,76, 1,29, 0,14, 0, -0,72, -0,04, 0,88, -0,7, 0,43, 0,67, 0), (0,4, 0,35, 0,58, 0,32, 0,64, 1,34, 0,13, 0, -0,71, -0,09, 0,89, -0,74, 0,38, 0,67, 0), (0,408, 0,31, 0,59, 0,31, 0,54, 1,37, 0,12, 0, -0,7, -0,13, 0,89, -0,77, 0,33, 0,67, 0), (0,419, 0,26, 0,6, 0,3, 0,42, 1,4, 0,1, 0, -0,69, -0,18, 0,9, -0,81, 0,27, 0,68, 0), (0,429, 0,21, 0,6, 0,29, 0,3, 1,41, 0,1, 0, -0,67, -0,23, 0,92, -0,84, 0,2, 0,69, 0), (0,517, 0,25, 0,61, 0,32, 0,4, 1,41, 0,1, 0, -0,68, -0,21, 0,88, -0,86, 0,24, 0,68, 0), (0,542, 0,3, 0,6, 0,33, 0,5, 1,38, 0,11, 0, -0,7, -0,15, 0,86, -0,83, 0,31, 0,65, 0), (0,563, 0,34, 0,58, 0,35, 0,6, 1,35, 0,11, 0, -0,71, -0,09, 0,84, -0,79, 0,38, 0,64, 0), (0,581, 0,38, 0,56, 0,35, 0,7, 1,3, 0,12, 0, -0,71, -0,02, 0,82, -0,73, 0,46, 0,62, 0), (0,6, 0,42, 0,54, 0,36, 0,81, 1,25, 0,12, 0, -0,71, 0,05, 0,8, -0,66, 0,53, 0,61, 0), (0,613, 0,46, 0,52, 0,36, 0,9, 1,19, 0,13, 0, -0,71, 0,1, 0,78, -0,61, 0,58, 0,6, 0), (0,625, 0,5, 0,49, 0,37, 0,99, 1,13, 0,14, 0, -0,7, 0,16, 0,77, -0,56, 0,62, 0,59, 0), (0,635, 0,53, 0,47, 0,37, 1,08, 1,07, 0,16, 0, -0,69, 0,2, 0,75, -0,51, 0,66, 0,59, 0), (0,644, 0,57, 0,44, 0,37, 1,16, 1, 0,19, 0, -0,68, 0,24, 0,74, -0,47, 0,68, 0,58, 0), (0,652, 0,6, 0,41, 0,38, 1,25, 0,92, 0,22, 0, -0,66, 0,27, 0,73, -0,43, 0,71, 0,58, 0), (0,66, 0,63, 0,38, 0,39, 1,32, 0,84, 0,25, 0, -0,65, 0,31, 0,71, -0,39, 0,73, 0,57, 0), (0,669, 0,67, 0,34, 0,39, 1,4, 0,74, 0,3, 0, -0,63, 0,34, 0,7, -0,34, 0,75, 0,57, 0), (0,673, 0,69, 0,32, 0,4, 1,45, 0,66, 0,35, 0, -0,63, 0,36, 0,69, -0,32, 0,76, 0,57, 0), (0,679, 0,72, 0,28, 0,41, 1,52, 0,55, 0,42, 0, -0,61, 0,39, 0,67, -0,29, 0,78, 0,56, 0), (0,685, 0,75, 0,24, 0,42, 1,57, 0,43, 0,5, 0, -0,6, 0,41, 0,65, -0,25, 0,79, 0,56, 0), (0,692, 0,78, 0,19, 0,44, 1,6, 0,32, 0,59, 0, -0,58, 0,44, 0,64, -0,22, 0,81, 0,56, 0), (0,698, 0,81, 0,14, 0,45, 1,62, 0,2, 0,67, 0, -0,56, 0,47, 0,62, -0,18, 0,82, 0,56, 0), (0,704, 0,82, 0,1, 0,47, 1,61, 0,12, 0,75, 0, -0,54, 0,49, 0,61, -0,15, 0,83, 0,56, 0), (0,713, 0,84, 0,05, 0,49, 1,6, 0,04, 0,85, 0, -0,51, 0,52, 0,6, -0,1, 0,84, 0,57, 0), (0,721, 0,85, 0, 0,52, 1,57, -0,04, 0,94, 0, -0,48, 0,55, 0,58, -0,06, 0,85, 0,57, 0), (0,729, 0,85, -0,05, 0,54, 1,53, -0,1, 1,03, 0, -0,45, 0,58, 0,57, -0,01, 0,85, 0,58, 0), (0,74, 0,85, -0,1, 0,57, 1,48, -0,14, 1,12, 0, -0,41, 0,61, 0,56, 0,05, 0,86, 0,59, 0), (0,752, 0,84, -0,15, 0,59, 1,42, -0,15, 1,2, 0, -0,36, 0,64, 0,55, 0,11, 0,85, 0,61, 0), (0,767, 0,83, -0,21, 0,62, 1,34, -0,15, 1,28, 0, -0,3, 0,68, 0,55, 0,18, 0,85, 0,64, 0), (0,783, 0,8, -0,25, 0,62, 1,26, -0,08, 1,3, 0, -0,23, 0,71, 0,55, 0,26, 0,83, 0,67, 0), (0,798, 0,77, -0,28, 0,63, 1,18, -0,01, 1,31, 0, -0,16, 0,73, 0,56, 0,33, 0,8, 0,7, 0), (0,813, 0,74, -0,32, 0,63, 1,11, 0,08, 1,27, 0, -0,09, 0,74, 0,56, 0,4, 0,77, 0,73, 0), (0,825, 0,71, -0,35, 0,62, 1,04, 0,15, 1,21, 0, -0,03, 0,74, 0,57, 0,45, 0,73, 0,75, 0), (0,84, 0,64, -0,4, 0,58, 1, 0,15, 1,1, 0, 0,04, 0,74, 0,58, 0,52, 0,68, 0,77, 0), (0,85, 0,56, -0,44, 0,53, 0,99, 0,1, 1, 0, 0,1, 0,73, 0,57, 0,57, 0,64, 0,78, 0), (0,862, 0,46, -0,47, 0,47, 0,97, 0,04, 0,9, 0, 0,17, 0,71, 0,57, 0,62, 0,59, 0,8, 0), (0,875, 0,37, -0,51, 0,43, 0,94, -0,02, 0,81, 0, 0,24, 0,69, 0,57, 0,67, 0,53, 0,8, 0), (0,885, 0,3, -0,54, 0,42, 0,92, -0,07, 0,72, 0, 0,29, 0,66, 0,55, 0,71, 0,48, 0,79, 0), (0,896, 0,22, -0,56, 0,4, 0,89, -0,13, 0,64, 0, 0,33, 0,63, 0,54, 0,74, 0,43, 0,79, 0), (0,906, 0,14, -0,58, 0,39, 0,86, -0,2, 0,57, 0, 0,37, 0,6, 0,53, 0,77, 0,39, 0,78, 0), (0,917, 0,05, -0,6, 0,39, 0,82, -0,28, 0,5, 0, 0,4, 0,58, 0,51, 0,79, 0,35, 0,76, 0), (0,927, -0,03, -0,61, 0,39, 0,77, -0,36, 0,43, 0, 0,43, 0,55, 0,49, 0,81, 0,3, 0,74, 0), (0,938, -0,11, -0,61, 0,4, 0,71, -0,43, 0,38, 0, 0,45, 0,52, 0,47, 0,82, 0,26, 0,72, 0), (0,948, -0,19, -0,61, 0,4, 0,65, -0,52, 0,34, 0, 0,46, 0,5, 0,45, 0,84, 0,23, 0,69, 0), (0,958, -0,26, -0,59, 0,41, 0,57, -0,59, 0,31, 0, 0,47, 0,48, 0,43, 0,84, 0,2, 0,66, 0), (0,969, -0,32, -0,57, 0,42, 0,5, -0,66, 0,29, 0, 0,48, 0,46, 0,41, 0,85, 0,17, 0,63, 0), (0,983, -0,38, -0,54, 0,42, 0,42, -0,74, 0,29, 0, 0,49, 0,44, 0,39, 0,85, 0,14, 0,6, 0), (0,998, -0,43, -0,51, 0,43, 0,34, -0,81, 0,3, 0, 0,5, 0,42, 0,38, 0,86, 0,1, 0,57, 0), (1,021, -0,47, -0,47, 0,42, 0,26, -0,87, 0,32, 0, 0,5, 0,4, 0,36, 0,86, 0,07, 0,54, 0), (1,054, -0,5, -0,43, 0,42, 0,17, -0,93, 0,34, 0, 0,51, 0,39, 0,35, 0,85, 0,04, 0,51, 0); biss nein; leib (0, 0, -0,33, -0,06, -0,03, 0,45, 0,2), (-0,06, -0,03, 0,45, -0,03, -0,01, 0,57, 0,2), (-0,03, -0,01, 0,57, -0,02, 0, 0,66, 0,2), (-0,02, 0, 0,66, 0,05, 0,02, 0,75, 0,2), (0,05, 0,02, 0,75, 0,16, 0,09, 0,88, 0,11), (0,16, 0,09, 0,88, 0,21, 0,11, 0,92, 0,11), (-0,06, -0,03, 0,45, -0,08, 0,06, 0,47, 0,11), (-0,06, -0,03, 0,45, -0,03, -0,1, 0,48, 0,11); s 1,23; spitze (0,83, 0,08, 0,48, 1,61, 0,08, 0,8, 0), (1,63, 0, 0,77, 1,63, 0, 0,77, 0); t 0,71; winkel 5 | bahn (0, -0,62, 0,16, 0,92, -0,54, -0,27, 1,63, 0, -0,41, 0,1, 0,55, -0,13, 0,45, 0,81, 0), (0,017, -0,63, 0,23, 0,87, -0,6, -0,27, 1,55, 0, -0,4, 0,13, 0,53, -0,08, 0,47, 0,77, 0), (0,031, -0,62, 0,28, 0,82, -0,66, -0,26, 1,46, 0, -0,38, 0,16, 0,51, -0,03, 0,47, 0,73, 0), (0,046, -0,6, 0,34, 0,78, -0,67, -0,27, 1,35, 0, -0,35, 0,21, 0,48, 0,06, 0,46, 0,67, 0), (0,058, -0,58, 0,37, 0,74, -0,68, -0,29, 1,24, 0, -0,31, 0,24, 0,44, 0,14, 0,43, 0,62, 0), (0,071, -0,56, 0,4, 0,7, -0,66, -0,31, 1,14, 0, -0,26, 0,28, 0,41, 0,21, 0,4, 0,59, 0), (0,083, -0,53, 0,41, 0,69, -0,63, -0,34, 1,04, 0, -0,2, 0,31, 0,37, 0,28, 0,35, 0,56, 0), (0,096, -0,5, 0,42, 0,68, -0,6, -0,37, 0,93, 0, -0,13, 0,34, 0,33, 0,35, 0,3, 0,54, 0), (0,11, -0,45, 0,45, 0,67, -0,6, -0,36, 0,83, 0, -0,02, 0,36, 0,29, 0,42, 0,25, 0,53, 0), (0,125, -0,39, 0,48, 0,68, -0,62, -0,32, 0,74, 0, 0,09, 0,37, 0,26, 0,49, 0,18, 0,53, 0), (0,138, -0,3, 0,54, 0,66, -0,66, -0,22, 0,67, 0, 0,2, 0,36, 0,24, 0,54, 0,12, 0,55, 0), (0,144, -0,22, 0,59, 0,64, -0,71, -0,09, 0,65, 0, 0,27, 0,34, 0,23, 0,57, 0,07, 0,56, 0), (0,15, -0,14, 0,63, 0,62, -0,73, 0,04, 0,62, 0, 0,34, 0,31, 0,23, 0,6, 0,02, 0,57, 0), (0,156, -0,05, 0,66, 0,6, -0,73, 0,18, 0,58, 0, 0,4, 0,27, 0,23, 0,62, -0,03, 0,59, 0), (0,163, 0,05, 0,68, 0,58, -0,71, 0,32, 0,54, 0, 0,45, 0,22, 0,23, 0,63, -0,08, 0,61, 0), (0,169, 0,19, 0,7, 0,54, -0,63, 0,52, 0,49, 0, 0,48, 0,19, 0,2, 0,64, -0,13, 0,58, 0), (0,171, 0,26, 0,7, 0,52, -0,57, 0,64, 0,45, 0, 0,46, 0,19, 0,17, 0,64, -0,13, 0,54, 0), (0,173, 0,34, 0,7, 0,5, -0,5, 0,74, 0,42, 0, 0,45, 0,2, 0,15, 0,63, -0,14, 0,49, 0), (0,175, 0,42, 0,68, 0,48, -0,4, 0,83, 0,38, 0, 0,44, 0,2, 0,12, 0,63, -0,15, 0,45, 0), (0,177, 0,5, 0,66, 0,46, -0,29, 0,91, 0,34, 0, 0,43, 0,21, 0,1, 0,62, -0,15, 0,41, 0), (0,179, 0,57, 0,63, 0,45, -0,17, 0,98, 0,29, 0, 0,42, 0,23, 0,08, 0,62, -0,16, 0,37, 0), (0,181, 0,65, 0,59, 0,44, -0,04, 1,03, 0,25, 0, 0,41, 0,24, 0,06, 0,61, -0,16, 0,33, 0), (0,183, 0,72, 0,54, 0,43, 0,1, 1,06, 0,21, 0, 0,4, 0,25, 0,05, 0,6, -0,16, 0,29, 0), (0,185, 0,78, 0,49, 0,43, 0,24, 1,07, 0,18, 0, 0,39, 0,27, 0,03, 0,59, -0,15, 0,25, 0), (0,188, 0,85, 0,42, 0,43, 0,39, 1,07, 0,14, 0, 0,39, 0,29, 0,02, 0,58, -0,15, 0,22, 0), (0,19, 0,9, 0,35, 0,44, 0,55, 1,04, 0,11, 0, 0,39, 0,31, 0,01, 0,58, -0,14, 0,18, 0), (0,192, 0,95, 0,28, 0,45, 0,7, 1, 0,09, 0, 0,39, 0,33, 0, 0,57, -0,13, 0,15, 0), (0,194, 0,99, 0,2, 0,46, 0,85, 0,94, 0,08, 0, 0,39, 0,35, 0, 0,56, -0,12, 0,12, 0), (0,196, 1,02, 0,12, 0,48, 0,99, 0,85, 0,07, 0, 0,4, 0,37, 0, 0,56, -0,11, 0,09, 0), (0,198, 1,04, 0,04, 0,51, 1,12, 0,75, 0,08, 0, 0,41, 0,4, -0,01, 0,56, -0,1, 0,06, 0), (0,2, 1,05, -0,05, 0,54, 1,24, 0,64, 0,09, 0, 0,42, 0,42, 0, 0,56, -0,08, 0,04, 0), (0,202, 1,06, -0,12, 0,55, 1,33, 0,53, 0,08, 0, 0,42, 0,43, -0,01, 0,56, -0,07, 0,02, 0), (0,204, 1,05, -0,19, 0,56, 1,4, 0,41, 0,08, 0, 0,42, 0,45, -0,01, 0,56, -0,05, 0, 0), (0,206, 1,04, -0,26, 0,58, 1,47, 0,28, 0,09, 0, 0,43, 0,47, -0,01, 0,56, -0,03, -0,01, 0), (0,208, 1,02, -0,33, 0,6, 1,52, 0,14, 0,1, 0, 0,43, 0,48, 0, 0,57, -0,02, -0,03, 0), (0,21, 1, -0,39, 0,62, 1,55, 0, 0,12, 0, 0,44, 0,5, 0, 0,57, 0, -0,04, 0), (0,213, 0,97, -0,45, 0,64, 1,58, -0,14, 0,15, 0, 0,44, 0,52, 0, 0,58, 0,02, -0,06, 0), (0,215, 0,94, -0,51, 0,67, 1,58, -0,29, 0,18, 0, 0,45, 0,53, 0,01, 0,58, 0,04, -0,07, 0), (0,217, 0,9, -0,57, 0,7, 1,58, -0,43, 0,22, 0, 0,46, 0,55, 0,01, 0,59, 0,06, -0,08, 0), (0,219, 0,85, -0,62, 0,73, 1,56, -0,57, 0,27, 0, 0,46, 0,56, 0,02, 0,6, 0,07, -0,09, 0), (0,221, 0,81, -0,66, 0,76, 1,52, -0,71, 0,33, 0, 0,47, 0,58, 0,02, 0,61, 0,09, -0,1, 0), (0,223, 0,75, -0,7, 0,79, 1,47, -0,84, 0,39, 0, 0,48, 0,59, 0,03, 0,62, 0,11, -0,11, 0), (0,225, 0,7, -0,73, 0,83, 1,41, -0,97, 0,45, 0, 0,49, 0,6, 0,04, 0,63, 0,13, -0,11, 0), (0,227, 0,64, -0,76, 0,86, 1,33, -1,08, 0,52, 0, 0,5, 0,62, 0,05, 0,64, 0,15, -0,12, 0), (0,229, 0,58, -0,78, 0,89, 1,24, -1,19, 0,59, 0, 0,51, 0,63, 0,06, 0,65, 0,16, -0,12, 0), (0,231, 0,51, -0,79, 0,92, 1,14, -1,28, 0,67, 0, 0,52, 0,64, 0,07, 0,67, 0,18, -0,13, 0), (0,233, 0,45, -0,8, 0,95, 1,03, -1,36, 0,74, 0, 0,54, 0,65, 0,08, 0,68, 0,2, -0,13, 0), (0,237, 0,37, -0,8, 0,98, 0,89, -1,44, 0,81, 0, 0,54, 0,66, 0,08, 0,69, 0,21, -0,13, 0), (0,242, 0,3, -0,79, 1, 0,74, -1,49, 0,87, 0, 0,55, 0,66, 0,09, 0,71, 0,22, -0,13, 0), (0,246, 0,23, -0,77, 1,02, 0,59, -1,53, 0,94, 0, 0,56, 0,67, 0,09, 0,72, 0,23, -0,14, 0), (0,25, 0,15, -0,75, 1,04, 0,43, -1,54, 1, 0, 0,57, 0,67, 0,1, 0,73, 0,24, -0,14, 0), (0,254, 0,09, -0,72, 1,06, 0,26, -1,54, 1,05, 0, 0,58, 0,67, 0,11, 0,74, 0,25, -0,14, 0), (0,258, 0,02, -0,68, 1,07, 0,1, -1,52, 1,1, 0, 0,59, 0,68, 0,12, 0,76, 0,26, -0,14, 0), (0,263, -0,04, -0,64, 1,08, -0,06, -1,48, 1,15, 0, 0,6, 0,68, 0,12, 0,77, 0,27, -0,14, 0), (0,267, -0,1, -0,59, 1,08, -0,21, -1,42, 1,18, 0, 0,6, 0,68, 0,13, 0,79, 0,28, -0,13, 0), (0,277, -0,13, -0,57, 1,08, -0,3, -1,38, 1,2, 0, 0,62, 0,66, 0,12, 0,79, 0,25, -0,14, 0), (0,29, -0,17, -0,53, 1,08, -0,4, -1,33, 1,21, 0, 0,63, 0,64, 0,1, 0,8, 0,21, -0,15, 0), (0,306, -0,2, -0,5, 1,08, -0,49, -1,28, 1,22, 0, 0,64, 0,61, 0,09, 0,8, 0,18, -0,16, 0), (0,377, -0,24, -0,51, 1,04, -0,53, -1,29, 1,12, 0, 0,62, 0,59, 0,06, 0,77, 0,15, -0,18, 0); biss nein; leib (0, 0, -0,33, -0,01, -0,05, 0,45, 0,2), (-0,01, -0,05, 0,45, 0,07, -0,01, 0,54, 0,2), (0,07, -0,01, 0,54, 0,12, 0,01, 0,61, 0,2), (0,12, 0,01, 0,61, 0,22, 0,04, 0,64, 0,2), (0,22, 0,04, 0,64, 0,4, 0,08, 0,68, 0,11), (0,4, 0,08, 0,68, 0,47, 0,09, 0,69, 0,11), (-0,01, -0,05, 0,45, -0,02, 0,04, 0,46, 0,11), (-0,01, -0,05, 0,45, 0,03, -0,12, 0,47, 0,11); s 0,43; spitze (1, -0,39, 0,62, 1,55, 0, 0,12, 0); t 0,21; winkel 13,4 | bahn (0, -0,04, -0,33, 0,42, 0,65, -0,09, 0,83, 0, -0,02, 0,37, 0,36, 0,49, 0,27, 0,35, 0), (0,006, 0, -0,36, 0,41, 0,67, -0,01, 0,77, 0, 0, 0,4, 0,36, 0,51, 0,31, 0,37, 0), (0,013, 0,05, -0,38, 0,39, 0,68, 0,08, 0,71, 0, 0,01, 0,43, 0,37, 0,52, 0,35, 0,39, 0), (0,019, 0,11, -0,39, 0,37, 0,67, 0,17, 0,65, 0, 0,01, 0,46, 0,37, 0,52, 0,38, 0,41, 0), (0,025, 0,17, -0,38, 0,35, 0,65, 0,26, 0,6, 0, 0,01, 0,48, 0,38, 0,52, 0,41, 0,43, 0), (0,033, 0,25, -0,35, 0,31, 0,6, 0,37, 0,54, 0, 0,01, 0,51, 0,38, 0,52, 0,44, 0,46, 0), (0,042, 0,3, -0,26, 0,26, 0,54, 0,47, 0,6, 0, -0,01, 0,53, 0,38, 0,5, 0,46, 0,45, 0), (0,05, 0,33, -0,16, 0,22, 0,48, 0,53, 0,66, 0, -0,04, 0,54, 0,38, 0,47, 0,47, 0,44, 0), (0,058, 0,32, -0,07, 0,17, 0,42, 0,57, 0,71, 0, -0,07, 0,55, 0,37, 0,44, 0,47, 0,43, 0), (0,069, 0,3, 0,05, 0,12, 0,33, 0,61, 0,74, 0, -0,11, 0,54, 0,35, 0,4, 0,46, 0,4, 0), (0,075, 0,31, 0,14, 0,09, 0,22, 0,66, 0,74, 0, -0,14, 0,51, 0,33, 0,37, 0,44, 0,38, 0), (0,081, 0,29, 0,24, 0,06, 0,1, 0,69, 0,75, 0, -0,16, 0,49, 0,31, 0,35, 0,42, 0,37, 0), (0,087, 0,23, 0,34, 0,04, -0,02, 0,7, 0,76, 0, -0,18, 0,46, 0,29, 0,33, 0,4, 0,35, 0), (0,094, 0,15, 0,43, 0,04, -0,13, 0,68, 0,79, 0, -0,2, 0,43, 0,28, 0,31, 0,38, 0,34, 0), (0,1, 0,03, 0,5, 0,04, -0,23, 0,63, 0,82, 0, -0,22, 0,4, 0,26, 0,3, 0,36, 0,33, 0), (0,104, -0,03, 0,56, 0,06, -0,34, 0,59, 0,84, 0, -0,22, 0,38, 0,25, 0,29, 0,35, 0,33, 0), (0,108, -0,11, 0,6, 0,1, -0,43, 0,52, 0,87, 0, -0,22, 0,36, 0,24, 0,29, 0,34, 0,34, 0), (0,113, -0,19, 0,63, 0,15, -0,51, 0,44, 0,9, 0, -0,22, 0,34, 0,23, 0,29, 0,33, 0,34, 0), (0,117, -0,27, 0,65, 0,21, -0,58, 0,35, 0,93, 0, -0,22, 0,32, 0,22, 0,29, 0,32, 0,34, 0), (0,121, -0,34, 0,64, 0,27, -0,63, 0,26, 0,96, 0, -0,22, 0,3, 0,22, 0,29, 0,32, 0,34, 0), (0,125, -0,41, 0,62, 0,35, -0,65, 0,15, 1, 0, -0,22, 0,29, 0,21, 0,28, 0,31, 0,35, 0), (0,129, -0,47, 0,59, 0,43, -0,66, 0,04, 1,04, 0, -0,21, 0,27, 0,2, 0,28, 0,3, 0,35, 0), (0,133, -0,52, 0,54, 0,51, -0,65, -0,07, 1,08, 0, -0,21, 0,25, 0,2, 0,28, 0,3, 0,36, 0), (0,167, -0,51, 0,51, 0,56, -0,63, -0,15, 1,08, 0, -0,12, 0,28, 0,2, 0,35, 0,28, 0,43, 0), (0,175, -0,43, 0,56, 0,56, -0,66, -0,12, 1, 0, -0,02, 0,31, 0,19, 0,42, 0,23, 0,47, 0), (0,183, -0,35, 0,6, 0,56, -0,69, -0,08, 0,92, 0, 0,09, 0,32, 0,19, 0,47, 0,18, 0,51, 0), (0,192, -0,27, 0,62, 0,56, -0,71, -0,03, 0,83, 0, 0,2, 0,31, 0,21, 0,52, 0,12, 0,57, 0), (0,2, -0,18, 0,64, 0,57, -0,73, 0,03, 0,74, 0, 0,3, 0,28, 0,23, 0,55, 0,05, 0,62, 0), (0,204, -0,11, 0,67, 0,56, -0,74, 0,14, 0,71, 0, 0,31, 0,27, 0,2, 0,56, 0,02, 0,58, 0), (0,208, -0,03, 0,69, 0,57, -0,74, 0,26, 0,69, 0, 0,31, 0,25, 0,17, 0,57, -0,01, 0,54, 0), (0,213, 0,05, 0,7, 0,57, -0,72, 0,38, 0,66, 0, 0,32, 0,24, 0,15, 0,57, -0,05, 0,49, 0), (0,217, 0,13, 0,71, 0,58, -0,68, 0,49, 0,63, 0, 0,33, 0,24, 0,12, 0,57, -0,08, 0,45, 0), (0,221, 0,21, 0,7, 0,58, -0,63, 0,6, 0,6, 0, 0,34, 0,23, 0,1, 0,57, -0,11, 0,41, 0), (0,225, 0,28, 0,68, 0,6, -0,56, 0,7, 0,58, 0, 0,35, 0,23, 0,08, 0,57, -0,14, 0,37, 0), (0,229, 0,35, 0,66, 0,61, -0,48, 0,79, 0,55, 0, 0,36, 0,22, 0,06, 0,56, -0,17, 0,33, 0), (0,233, 0,42, 0,63, 0,63, -0,38, 0,87, 0,53, 0, 0,37, 0,22, 0,05, 0,55, -0,2, 0,3, 0), (0,235, 0,48, 0,61, 0,61, -0,28, 0,94, 0,5, 0, 0,36, 0,24, 0,03, 0,54, -0,19, 0,26, 0), (0,237, 0,54, 0,59, 0,59, -0,18, 1, 0,47, 0, 0,36, 0,26, 0,02, 0,54, -0,19, 0,22, 0), (0,24, 0,6, 0,56, 0,58, -0,07, 1,05, 0,44, 0, 0,35, 0,27, 0,01, 0,53, -0,18, 0,19, 0), (0,242, 0,66, 0,52, 0,56, 0,06, 1,08, 0,41, 0, 0,35, 0,29, 0, 0,53, -0,17, 0,15, 0), (0,244, 0,72, 0,48, 0,55, 0,18, 1,1, 0,38, 0, 0,34, 0,31, -0,01, 0,52, -0,16, 0,12, 0), (0,246, 0,77, 0,43, 0,54, 0,31, 1,11, 0,35, 0, 0,34, 0,34, -0,02, 0,52, -0,14, 0,09, 0), (0,248, 0,81, 0,38, 0,54, 0,45, 1,1, 0,32, 0, 0,34, 0,36, -0,03, 0,51, -0,13, 0,05, 0), (0,25, 0,86, 0,32, 0,54, 0,58, 1,07, 0,29, 0, 0,35, 0,38, -0,03, 0,51, -0,11, 0,03, 0), (0,252, 0,89, 0,26, 0,54, 0,71, 1,03, 0,27, 0, 0,35, 0,4, -0,03, 0,51, -0,09, 0, 0), (0,254, 0,92, 0,19, 0,54, 0,84, 0,97, 0,25, 0, 0,36, 0,43, -0,03, 0,51, -0,07, -0,03, 0), (0,256, 0,95, 0,12, 0,54, 0,96, 0,9, 0,23, 0, 0,37, 0,45, -0,03, 0,51, -0,05, -0,05, 0), (0,258, 0,97, 0,05, 0,55, 1,08, 0,81, 0,22, 0, 0,38, 0,47, -0,03, 0,52, -0,03, -0,07, 0), (0,26, 0,98, -0,02, 0,57, 1,19, 0,71, 0,22, 0, 0,39, 0,49, -0,02, 0,53, 0, -0,09, 0), (0,263, 0,98, -0,1, 0,58, 1,29, 0,6, 0,22, 0, 0,41, 0,51, -0,01, 0,53, 0,02, -0,11, 0), (0,265, 0,98, -0,17, 0,6, 1,38, 0,47, 0,23, 0, 0,42, 0,53, 0, 0,55, 0,04, -0,13, 0), (0,267, 0,97, -0,24, 0,62, 1,45, 0,34, 0,25, 0, 0,44, 0,55, 0,01, 0,56, 0,07, -0,14, 0), (0,269, 0,96, -0,33, 0,63, 1,51, 0,17, 0,24, 0, 0,45, 0,57, 0,01, 0,57, 0,1, -0,15, 0), (0,271, 0,93, -0,41, 0,63, 1,55, 0, 0,24, 0, 0,45, 0,59, 0,02, 0,58, 0,13, -0,16, 0), (0,273, 0,9, -0,49, 0,65, 1,57, -0,18, 0,25, 0, 0,45, 0,61, 0,03, 0,59, 0,16, -0,17, 0), (0,275, 0,85, -0,56, 0,66, 1,56, -0,36, 0,26, 0, 0,46, 0,63, 0,05, 0,6, 0,19, -0,18, 0), (0,277, 0,8, -0,62, 0,68, 1,53, -0,54, 0,28, 0, 0,47, 0,65, 0,06, 0,61, 0,22, -0,18, 0), (0,279, 0,74, -0,68, 0,7, 1,48, -0,72, 0,31, 0, 0,47, 0,67, 0,07, 0,62, 0,25, -0,19, 0), (0,281, 0,67, -0,73, 0,72, 1,41, -0,88, 0,34, 0, 0,48, 0,69, 0,09, 0,63, 0,28, -0,19, 0), (0,283, 0,6, -0,78, 0,74, 1,32, -1,04, 0,39, 0, 0,48, 0,7, 0,1, 0,64, 0,31, -0,19, 0), (0,285, 0,53, -0,81, 0,77, 1,2, -1,18, 0,43, 0, 0,49, 0,72, 0,12, 0,66, 0,33, -0,19, 0), (0,288, 0,45, -0,83, 0,79, 1,07, -1,3, 0,48, 0, 0,5, 0,73, 0,14, 0,67, 0,36, -0,18, 0), (0,29, 0,37, -0,84, 0,81, 0,93, -1,41, 0,54, 0, 0,51, 0,75, 0,15, 0,69, 0,39, -0,18, 0), (0,292, 0,29, -0,85, 0,84, 0,77, -1,49, 0,59, 0, 0,51, 0,76, 0,17, 0,7, 0,42, -0,17, 0), (0,294, 0,2, -0,84, 0,86, 0,6, -1,55, 0,65, 0, 0,52, 0,77, 0,19, 0,72, 0,45, -0,16, 0), (0,296, 0,12, -0,82, 0,88, 0,42, -1,59, 0,7, 0, 0,53, 0,78, 0,21, 0,74, 0,47, -0,15, 0), (0,298, 0,05, -0,79, 0,89, 0,25, -1,6, 0,75, 0, 0,53, 0,79, 0,23, 0,75, 0,5, -0,14, 0), (0,3, -0,03, -0,76, 0,91, 0,07, -1,59, 0,8, 0, 0,54, 0,79, 0,25, 0,77, 0,52, -0,12, 0), (0,304, -0,07, -0,73, 0,91, -0,04, -1,57, 0,81, 0, 0,54, 0,79, 0,24, 0,77, 0,51, -0,13, 0), (0,308, -0,11, -0,71, 0,91, -0,14, -1,54, 0,82, 0, 0,53, 0,78, 0,23, 0,76, 0,5, -0,14, 0), (0,313, -0,15, -0,68, 0,91, -0,24, -1,5, 0,82, 0, 0,53, 0,78, 0,22, 0,76, 0,5, -0,15, 0), (0,317, -0,19, -0,64, 0,91, -0,34, -1,46, 0,83, 0, 0,53, 0,77, 0,21, 0,76, 0,49, -0,16, 0), (0,321, -0,22, -0,61, 0,91, -0,44, -1,42, 0,82, 0, 0,52, 0,76, 0,2, 0,75, 0,48, -0,17, 0), (0,325, -0,25, -0,57, 0,91, -0,53, -1,36, 0,82, 0, 0,52, 0,76, 0,19, 0,75, 0,47, -0,17, 0), (0,329, -0,28, -0,53, 0,9, -0,61, -1,3, 0,81, 0, 0,52, 0,75, 0,18, 0,74, 0,46, -0,18, 0), (0,333, -0,31, -0,49, 0,89, -0,69, -1,24, 0,8, 0, 0,51, 0,75, 0,17, 0,74, 0,45, -0,19, 0), (0,36, -0,34, -0,45, 0,89, -0,77, -1,17, 0,81, 0, 0,51, 0,72, 0,14, 0,73, 0,41, -0,21, 0), (0,471, -0,38, -0,43, 0,86, -0,8, -1,15, 0,74, 0, 0,48, 0,69, 0,08, 0,68, 0,32, -0,23, 0), (0,531, -0,37, -0,48, 0,88, -0,73, -1,23, 0,74, 0, 0,49, 0,64, 0,07, 0,67, 0,24, -0,2, 0), (0,581, -0,36, -0,53, 0,9, -0,65, -1,3, 0,75, 0, 0,51, 0,59, 0,05, 0,67, 0,15, -0,18, 0), (0,633, -0,34, -0,57, 0,92, -0,57, -1,36, 0,74, 0, 0,53, 0,53, 0,04, 0,65, 0,07, -0,15, 0), (0,717, -0,32, -0,62, 0,93, -0,49, -1,41, 0,7, 0, 0,54, 0,49, 0,03, 0,64, 0, -0,12, 0), (0,819, -0,31, -0,64, 0,91, -0,42, -1,43, 0,63, 0, 0,54, 0,48, 0,04, 0,65, -0,01, -0,1, 0), (0,85, -0,3, -0,67, 0,89, -0,34, -1,44, 0,56, 0, 0,53, 0,49, 0,05, 0,65, 0, -0,08, 0), (0,871, -0,28, -0,69, 0,86, -0,25, -1,44, 0,48, 0, 0,52, 0,5, 0,06, 0,65, 0,01, -0,05, 0), (0,883, -0,26, -0,72, 0,84, -0,17, -1,43, 0,41, 0, 0,51, 0,51, 0,08, 0,66, 0,03, -0,02, 0), (0,896, -0,23, -0,73, 0,81, -0,09, -1,42, 0,35, 0, 0,5, 0,52, 0,1, 0,66, 0,04, 0,01, 0), (0,906, -0,21, -0,75, 0,79, -0,01, -1,39, 0,29, 0, 0,49, 0,53, 0,12, 0,67, 0,05, 0,04, 0), (0,917, -0,19, -0,76, 0,76, 0,09, -1,36, 0,24, 0, 0,48, 0,53, 0,14, 0,67, 0,06, 0,07, 0), (0,927, -0,16, -0,78, 0,74, 0,18, -1,31, 0,19, 0, 0,47, 0,54, 0,16, 0,68, 0,07, 0,1, 0), (0,938, -0,13, -0,78, 0,71, 0,27, -1,26, 0,15, 0, 0,46, 0,55, 0,18, 0,69, 0,08, 0,14, 0), (0,948, -0,1, -0,78, 0,69, 0,35, -1,2, 0,11, 0, 0,46, 0,55, 0,2, 0,69, 0,09, 0,18, 0), (0,958, -0,07, -0,78, 0,66, 0,44, -1,12, 0,09, 0, 0,45, 0,55, 0,22, 0,7, 0,1, 0,21, 0), (0,971, -0,04, -0,78, 0,64, 0,52, -1,03, 0,08, 0, 0,45, 0,55, 0,24, 0,71, 0,1, 0,26, 0), (0,983, -0,03, -0,76, 0,62, 0,58, -0,95, 0,07, 0, 0,45, 0,55, 0,26, 0,72, 0,11, 0,3, 0), (0,996, -0,01, -0,74, 0,6, 0,64, -0,87, 0,08, 0, 0,45, 0,54, 0,28, 0,74, 0,11, 0,35, 0), (1,01, 0,01, -0,72, 0,59, 0,68, -0,76, 0,08, 0, 0,5, 0,53, 0,34, 0,75, 0,1, 0,45, 0), (1,023, 0,01, -0,71, 0,57, 0,7, -0,66, 0,1, 0, 0,54, 0,52, 0,4, 0,76, 0,07, 0,55, 0), (1,035, 0,02, -0,69, 0,56, 0,72, -0,56, 0,12, 0, 0,57, 0,51, 0,46, 0,76, 0,06, 0,63, 0), (1,056, 0,01, -0,65, 0,54, 0,73, -0,46, 0,16, 0, 0,5, 0,54, 0,43, 0,78, 0,13, 0,61, 0), (1,079, 0, -0,62, 0,51, 0,74, -0,36, 0,2, 0, 0,42, 0,55, 0,39, 0,77, 0,21, 0,56, 0), (1,102, -0,01, -0,58, 0,49, 0,73, -0,27, 0,25, 0, 0,33, 0,53, 0,35, 0,75, 0,26, 0,5, 0), (1,133, -0,03, -0,52, 0,45, 0,72, -0,18, 0,3, 0, 0,26, 0,51, 0,34, 0,71, 0,29, 0,48, 0), (1,169, -0,05, -0,47, 0,41, 0,7, -0,1, 0,36, 0, 0,17, 0,47, 0,32, 0,65, 0,31, 0,42, 0), (1,208, -0,07, -0,41, 0,38, 0,68, -0,04, 0,39, 0, 0,08, 0,43, 0,3, 0,58, 0,3, 0,35, 0); biss nein; leib (0, 0, -0,33, -0,05, -0,05, 0,42, 0,2), (-0,05, -0,05, 0,42, 0,03, -0,02, 0,51, 0,2), (0,03, -0,02, 0,51, 0,08, 0, 0,58, 0,2), (0,08, 0, 0,58, 0,19, 0,01, 0,62, 0,2), (0,19, 0,01, 0,62, 0,36, 0,02, 0,67, 0,11), (0,36, 0,02, 0,67, 0,43, 0,02, 0,69, 0,11), (-0,05, -0,05, 0,42, -0,05, 0,04, 0,43, 0,11), (-0,05, -0,05, 0,42, -0,02, -0,13, 0,45, 0,11); s 1,27; spitze (0,93, -0,41, 0,63, 1,55, 0, 0,24, 0); t 0,27; winkel 10,8 | bahn (0, -0,04, -0,59, 0,95, 0,1, -0,14, 1,65, 0, 0,72, 0,18, 0,42, 0,88, -0,31, 0,5, 0), (0,027, -0,04, -0,59, 0,92, 0,18, -0,21, 1,63, 0, 0,74, 0,18, 0,44, 0,88, -0,31, 0,52, 0), (0,054, -0,05, -0,59, 0,88, 0,25, -0,27, 1,59, 0, 0,77, 0,19, 0,47, 0,88, -0,31, 0,55, 0), (0,079, -0,06, -0,59, 0,85, 0,33, -0,32, 1,55, 0, 0,79, 0,2, 0,5, 0,89, -0,3, 0,57, 0), (0,104, -0,07, -0,58, 0,83, 0,4, -0,36, 1,49, 0, 0,8, 0,23, 0,53, 0,9, -0,27, 0,6, 0), (0,127, -0,08, -0,56, 0,82, 0,48, -0,39, 1,42, 0, 0,81, 0,29, 0,56, 0,92, -0,21, 0,63, 0), (0,146, -0,09, -0,55, 0,82, 0,54, -0,43, 1,35, 0, 0,81, 0,34, 0,59, 0,94, -0,15, 0,66, 0), (0,167, -0,1, -0,54, 0,82, 0,6, -0,46, 1,27, 0, 0,8, 0,4, 0,63, 0,96, -0,09, 0,69, 0), (0,188, -0,07, -0,55, 0,82, 0,67, -0,5, 1,21, 0, 0,8, 0,44, 0,64, 0,96, -0,05, 0,72, 0), (0,208, -0,02, -0,57, 0,82, 0,75, -0,52, 1,15, 0, 0,8, 0,46, 0,64, 0,95, -0,03, 0,74, 0), (0,225, 0,08, -0,6, 0,82, 0,85, -0,51, 1,13, 0, 0,81, 0,46, 0,63, 0,93, -0,02, 0,77, 0), (0,24, 0,18, -0,62, 0,83, 0,96, -0,48, 1,11, 0, 0,81, 0,46, 0,62, 0,9, -0,02, 0,8, 0), (0,25, 0,28, -0,62, 0,83, 1,05, -0,44, 1,11, 0, 0,81, 0,45, 0,61, 0,86, -0,02, 0,82, 0), (0,26, 0,38, -0,61, 0,84, 1,15, -0,38, 1,1, 0, 0,8, 0,44, 0,61, 0,83, -0,02, 0,86, 0), (0,271, 0,48, -0,58, 0,84, 1,24, -0,32, 1,09, 0, 0,79, 0,43, 0,62, 0,79, -0,01, 0,89, 0), (0,281, 0,56, -0,55, 0,84, 1,32, -0,25, 1,06, 0, 0,78, 0,42, 0,63, 0,75, -0,01, 0,92, 0), (0,292, 0,64, -0,51, 0,84, 1,39, -0,18, 1,03, 0, 0,77, 0,41, 0,64, 0,7, 0, 0,95, 0), (0,3, 0,71, -0,46, 0,84, 1,45, -0,1, 1, 0, 0,75, 0,41, 0,65, 0,67, 0,01, 0,97, 0), (0,31, 0,75, -0,43, 0,81, 1,51, -0,07, 0,92, 0, 0,73, 0,4, 0,64, 0,63, 0, 0,97, 0), (0,323, 0,81, -0,39, 0,79, 1,57, -0,04, 0,84, 0, 0,71, 0,39, 0,64, 0,58, 0, 0,96, 0), (0,36, 0,77, -0,42, 0,81, 1,52, -0,06, 0,93, 0, 0,73, 0,4, 0,65, 0,62, 0,01, 0,97, 0), (0,375, 0,71, -0,47, 0,83, 1,45, -0,12, 0,99, 0, 0,75, 0,41, 0,64, 0,67, 0, 0,96, 0), (0,39, 0,62, -0,52, 0,84, 1,37, -0,19, 1,03, 0, 0,77, 0,41, 0,63, 0,72, 0, 0,94, 0), (0,402, 0,54, -0,55, 0,85, 1,29, -0,25, 1,07, 0, 0,78, 0,42, 0,63, 0,76, -0,01, 0,92, 0), (0,415, 0,45, -0,59, 0,84, 1,21, -0,33, 1,09, 0, 0,8, 0,43, 0,62, 0,8, -0,01, 0,88, 0), (0,427, 0,36, -0,61, 0,84, 1,12, -0,4, 1,11, 0, 0,81, 0,44, 0,62, 0,84, -0,02, 0,85, 0), (0,442, 0,25, -0,62, 0,83, 1,02, -0,46, 1,12, 0, 0,81, 0,45, 0,62, 0,88, -0,02, 0,82, 0), (0,456, 0,14, -0,62, 0,83, 0,92, -0,5, 1,12, 0, 0,81, 0,46, 0,62, 0,91, -0,02, 0,79, 0), (0,475, 0,04, -0,59, 0,82, 0,82, -0,52, 1,13, 0, 0,8, 0,47, 0,63, 0,93, -0,02, 0,76, 0), (0,496, -0,04, -0,56, 0,82, 0,72, -0,52, 1,16, 0, 0,8, 0,46, 0,64, 0,95, -0,03, 0,73, 0), (0,523, -0,08, -0,54, 0,82, 0,65, -0,48, 1,23, 0, 0,8, 0,43, 0,64, 0,96, -0,06, 0,71, 0), (0,55, -0,1, -0,54, 0,82, 0,58, -0,45, 1,3, 0, 0,8, 0,38, 0,62, 0,95, -0,11, 0,68, 0), (0,577, -0,09, -0,56, 0,82, 0,52, -0,42, 1,38, 0, 0,81, 0,33, 0,58, 0,94, -0,17, 0,65, 0), (0,602, -0,07, -0,57, 0,82, 0,45, -0,38, 1,45, 0, 0,81, 0,26, 0,55, 0,91, -0,24, 0,62, 0), (0,631, -0,06, -0,58, 0,84, 0,37, -0,34, 1,51, 0, 0,8, 0,22, 0,52, 0,89, -0,29, 0,59, 0), (0,663, -0,06, -0,59, 0,86, 0,3, -0,3, 1,57, 0, 0,78, 0,2, 0,49, 0,88, -0,31, 0,56, 0), (0,698, -0,05, -0,59, 0,9, 0,22, -0,24, 1,61, 0, 0,76, 0,19, 0,46, 0,88, -0,31, 0,54, 0), (0,727, -0,04, -0,59, 0,94, 0,14, -0,18, 1,64, 0, 0,73, 0,18, 0,43, 0,88, -0,31, 0,51, 0); biss nein; leib (0, 0, -0,33, 0,06, 0, 0,53, 0,2), (0,06, 0, 0,53, 0,11, 0,04, 0,64, 0,2), (0,11, 0,04, 0,64, 0,15, 0,05, 0,72, 0,2), (0,15, 0,05, 0,72, 0,2, 0,1, 0,8, 0,2), (0,2, 0,1, 0,8, 0,31, 0,16, 0,94, 0,11), (0,31, 0,16, 0,94, 0,36, 0,19, 0,99, 0,11), (0,06, 0, 0,53, 0,01, 0,08, 0,56, 0,11), (0,06, 0, 0,53, 0,13, -0,06, 0,54, 0,11); s 0,73; spitze (0,85, -0,35, 0,78, 1,61, 0, 0,78, 0); t 0,33; winkel 2,8 |  |  |  |  |  |  |  |  |  |
| Goblin:kappe |  |  | bahn (0, -0,35, -0,27, 0,34, 0,01, -0,56, 0,27, 0), (0,04, -0,4, -0,31, 0,38, -0,06, -0,63, 0,32, 0), (0,063, -0,43, -0,35, 0,42, -0,11, -0,69, 0,39, 0), (0,085, -0,47, -0,39, 0,48, -0,16, -0,74, 0,48, 0), (0,108, -0,51, -0,43, 0,55, -0,19, -0,77, 0,58, 0), (0,133, -0,54, -0,46, 0,65, -0,22, -0,79, 0,68, 0), (0,16, -0,58, -0,46, 0,75, -0,25, -0,78, 0,75, 0), (0,188, -0,6, -0,44, 0,82, -0,28, -0,77, 0,85, 0), (0,21, -0,62, -0,41, 0,87, -0,32, -0,75, 0,94, 0), (0,227, -0,64, -0,37, 0,9, -0,36, -0,72, 1,03, 0), (0,242, -0,65, -0,33, 0,92, -0,42, -0,68, 1,11, 0), (0,254, -0,67, -0,28, 0,93, -0,48, -0,63, 1,18, 0), (0,267, -0,67, -0,23, 0,95, -0,54, -0,56, 1,25, 0), (0,281, -0,63, -0,24, 0,97, -0,51, -0,51, 1,34, 0), (0,296, -0,59, -0,25, 1, -0,48, -0,43, 1,41, 0), (0,304, -0,53, -0,33, 1,01, -0,4, -0,46, 1,44, 0), (0,31, -0,44, -0,43, 1, -0,31, -0,52, 1,44, 0), (0,317, -0,33, -0,52, 0,98, -0,2, -0,57, 1,43, 0), (0,323, -0,21, -0,59, 0,96, -0,1, -0,62, 1,41, 0), (0,329, -0,08, -0,63, 0,92, 0,01, -0,65, 1,38, 0), (0,335, 0,06, -0,65, 0,87, 0,15, -0,7, 1,33, 0), (0,34, 0,17, -0,66, 0,82, 0,28, -0,75, 1,27, 0), (0,344, 0,28, -0,63, 0,77, 0,42, -0,76, 1,2, 0), (0,348, 0,38, -0,59, 0,72, 0,57, -0,74, 1,13, 0), (0,352, 0,47, -0,53, 0,68, 0,7, -0,69, 1,05, 0), (0,356, 0,55, -0,46, 0,63, 0,83, -0,61, 0,97, 0), (0,36, 0,61, -0,37, 0,59, 0,94, -0,5, 0,9, 0), (0,365, 0,66, -0,27, 0,56, 1,03, -0,36, 0,83, 0), (0,369, 0,69, -0,19, 0,53, 1,09, -0,24, 0,77, 0), (0,373, 0,69, -0,13, 0,5, 1,11, -0,13, 0,7, 0), (0,377, 0,7, -0,06, 0,48, 1,13, -0,03, 0,64, 0), (0,381, 0,69, 0, 0,45, 1,13, 0,08, 0,58, 0), (0,385, 0,68, 0,06, 0,43, 1,12, 0,2, 0,52, 0), (0,39, 0,66, 0,12, 0,41, 1,09, 0,31, 0,47, 0), (0,394, 0,64, 0,18, 0,39, 1,04, 0,41, 0,42, 0), (0,398, 0,61, 0,24, 0,37, 0,98, 0,52, 0,38, 0), (0,402, 0,58, 0,28, 0,36, 0,92, 0,6, 0,34, 0), (0,408, 0,54, 0,32, 0,34, 0,84, 0,68, 0,29, 0), (0,415, 0,5, 0,36, 0,32, 0,74, 0,76, 0,24, 0), (0,421, 0,46, 0,4, 0,3, 0,64, 0,82, 0,2, 0), (0,427, 0,41, 0,42, 0,28, 0,53, 0,86, 0,17, 0), (0,433, 0,36, 0,45, 0,26, 0,41, 0,9, 0,14, 0), (0,444, 0,31, 0,46, 0,25, 0,29, 0,91, 0,12, 0), (0,454, 0,26, 0,47, 0,23, 0,18, 0,91, 0,1, 0), (0,465, 0,21, 0,48, 0,22, 0,07, 0,9, 0,09, 0), (0,648, 0,25, 0,49, 0,25, 0,17, 0,92, 0,08, 0), (0,685, 0,3, 0,48, 0,26, 0,27, 0,92, 0,1, 0), (0,706, 0,35, 0,47, 0,28, 0,38, 0,91, 0,15, 0), (0,717, 0,39, 0,46, 0,29, 0,47, 0,91, 0,2, 0), (0,729, 0,43, 0,44, 0,31, 0,57, 0,88, 0,26, 0), (0,738, 0,47, 0,42, 0,33, 0,65, 0,85, 0,32, 0), (0,746, 0,52, 0,39, 0,35, 0,73, 0,8, 0,38, 0), (0,754, 0,56, 0,35, 0,37, 0,8, 0,75, 0,44, 0), (0,762, 0,59, 0,32, 0,39, 0,86, 0,68, 0,51, 0), (0,773, 0,63, 0,26, 0,42, 0,91, 0,6, 0,59, 0), (0,783, 0,67, 0,19, 0,45, 0,94, 0,51, 0,66, 0), (0,794, 0,7, 0,12, 0,49, 0,95, 0,43, 0,73, 0), (0,808, 0,72, 0,02, 0,53, 0,94, 0,35, 0,78, 0), (0,825, 0,72, -0,08, 0,58, 0,9, 0,29, 0,8, 0), (0,846, 0,7, -0,17, 0,62, 0,88, 0,24, 0,77, 0), (0,869, 0,67, -0,26, 0,65, 0,85, 0,17, 0,7, 0), (0,879, 0,63, -0,3, 0,6, 0,83, 0,12, 0,61, 0), (0,892, 0,58, -0,35, 0,54, 0,79, 0,07, 0,51, 0), (0,904, 0,52, -0,38, 0,48, 0,73, 0,04, 0,43, 0), (0,917, 0,43, -0,4, 0,41, 0,66, 0,01, 0,36, 0), (0,929, 0,34, -0,4, 0,35, 0,58, 0, 0,31, 0), (0,944, 0,24, -0,39, 0,31, 0,52, -0,02, 0,28, 0), (0,958, 0,14, -0,38, 0,28, 0,48, -0,05, 0,26, 0), (0,979, 0,05, -0,39, 0,29, 0,45, -0,15, 0,26, 0), (0,994, 0, -0,42, 0,31, 0,43, -0,25, 0,28, 0), (1,012, -0,08, -0,44, 0,33, 0,37, -0,34, 0,28, 0), (1,035, -0,17, -0,42, 0,34, 0,29, -0,42, 0,28, 0), (1,058, -0,24, -0,4, 0,35, 0,21, -0,48, 0,28, 0), (1,09, -0,31, -0,37, 0,36, 0,12, -0,53, 0,28, 0), (1,146, -0,37, -0,32, 0,37, 0,02, -0,56, 0,29, 0); biss nein; leib (0, 0, -0,35, -0,05, -0,03, 0,34, 0,2), (-0,05, -0,03, 0,34, -0,03, -0,01, 0,44, 0,2), (-0,03, -0,01, 0,44, -0,02, 0, 0,52, 0,2), (-0,02, 0, 0,52, 0,05, 0,03, 0,59, 0,2), (0,05, 0,03, 0,59, 0,15, 0,1, 0,7, 0,11), (0,15, 0,1, 0,7, 0,19, 0,13, 0,73, 0,11), (-0,05, -0,03, 0,34, -0,09, 0,04, 0,35, 0,11), (-0,05, -0,03, 0,34, -0,01, -0,1, 0,36, 0,11); s 1,37; spitze (0,7, -0,09, 0,49, 1,12, -0,08, 0,67, 0), (1,14, 0, 0,63, 1,14, 0, 0,63, 0); t 0,38; winkel 2,9 | bahn (0, -0,17, 0,45, 0,36, -0,37, 0,84, 0,54, 0), (0,006, -0,15, 0,48, 0,39, -0,36, 0,81, 0,65, 0), (0,013, -0,14, 0,5, 0,42, -0,36, 0,74, 0,75, 0), (0,019, -0,12, 0,51, 0,45, -0,37, 0,66, 0,82, 0), (0,025, -0,11, 0,52, 0,48, -0,38, 0,56, 0,86, 0), (0,031, -0,1, 0,52, 0,51, -0,39, 0,45, 0,87, 0), (0,04, -0,12, 0,51, 0,53, -0,41, 0,35, 0,85, 0), (0,05, -0,14, 0,5, 0,55, -0,42, 0,24, 0,82, 0), (0,06, -0,17, 0,49, 0,58, -0,41, 0,14, 0,78, 0), (0,073, -0,21, 0,47, 0,6, -0,4, 0,06, 0,72, 0), (0,094, -0,26, 0,43, 0,62, -0,37, -0,02, 0,65, 0), (0,119, -0,31, 0,38, 0,66, -0,33, -0,08, 0,57, 0), (0,142, -0,34, 0,29, 0,7, -0,28, -0,13, 0,51, 0), (0,156, -0,34, 0,19, 0,71, -0,22, -0,19, 0,46, 0), (0,171, -0,3, 0,35, 0,71, -0,36, -0,02, 0,43, 0), (0,173, -0,23, 0,45, 0,71, -0,4, 0,11, 0,44, 0), (0,175, -0,14, 0,53, 0,71, -0,41, 0,26, 0,44, 0), (0,177, -0,03, 0,6, 0,71, -0,36, 0,41, 0,45, 0), (0,179, 0,1, 0,63, 0,71, -0,28, 0,54, 0,45, 0), (0,181, 0,23, 0,62, 0,71, -0,15, 0,65, 0,44, 0), (0,183, 0,36, 0,59, 0,71, 0, 0,72, 0,44, 0), (0,185, 0,49, 0,52, 0,7, 0,18, 0,75, 0,44, 0), (0,188, 0,59, 0,43, 0,7, 0,36, 0,73, 0,43, 0), (0,19, 0,67, 0,3, 0,69, 0,53, 0,66, 0,42, 0), (0,192, 0,72, 0,17, 0,69, 0,69, 0,54, 0,41, 0), (0,194, 0,74, 0,02, 0,69, 0,82, 0,39, 0,41, 0), (0,196, 0,72, -0,12, 0,68, 0,9, 0,2, 0,4, 0), (0,198, 0,67, -0,26, 0,68, 0,93, 0, 0,39, 0), (0,2, 0,59, -0,38, 0,68, 0,91, -0,21, 0,38, 0), (0,204, 0,52, -0,47, 0,69, 0,86, -0,37, 0,38, 0), (0,208, 0,43, -0,54, 0,69, 0,79, -0,52, 0,39, 0), (0,213, 0,34, -0,6, 0,69, 0,69, -0,66, 0,39, 0), (0,217, 0,24, -0,64, 0,7, 0,56, -0,77, 0,39, 0), (0,221, 0,13, -0,66, 0,7, 0,42, -0,86, 0,39, 0), (0,225, 0,03, -0,67, 0,7, 0,26, -0,93, 0,4, 0), (0,229, -0,07, -0,66, 0,71, 0,1, -0,97, 0,4, 0), (0,233, -0,17, -0,64, 0,71, -0,07, -0,97, 0,4, 0), (0,24, -0,24, -0,61, 0,72, -0,19, -0,96, 0,41, 0), (0,246, -0,31, -0,58, 0,72, -0,31, -0,94, 0,42, 0), (0,252, -0,37, -0,54, 0,72, -0,42, -0,9, 0,42, 0), (0,258, -0,43, -0,5, 0,73, -0,53, -0,84, 0,43, 0), (0,265, -0,48, -0,45, 0,73, -0,63, -0,78, 0,44, 0), (0,273, -0,52, -0,39, 0,74, -0,72, -0,7, 0,45, 0), (0,281, -0,56, -0,33, 0,74, -0,79, -0,61, 0,45, 0), (0,29, -0,59, -0,27, 0,75, -0,85, -0,53, 0,46, 0), (0,298, -0,61, -0,21, 0,75, -0,9, -0,43, 0,46, 0), (0,315, -0,62, -0,15, 0,75, -0,93, -0,33, 0,46, 0), (0,335, -0,62, -0,08, 0,75, -0,95, -0,23, 0,46, 0), (0,354, -0,62, -0,01, 0,75, -0,96, -0,13, 0,45, 0); biss nein; leib (0, 0, -0,35, -0,01, 0,01, 0,37, 0,2), (-0,01, 0,01, 0,37, 0,02, 0,02, 0,47, 0,2), (0,02, 0,02, 0,47, 0,03, 0,02, 0,55, 0,2), (0,03, 0,02, 0,55, 0,07, 0,05, 0,64, 0,2), (0,07, 0,05, 0,64, 0,12, 0,11, 0,78, 0,11), (0,12, 0,11, 0,78, 0,15, 0,15, 0,82, 0,11), (-0,01, 0,01, 0,37, -0,04, 0,08, 0,39, 0,11), (-0,01, 0,01, 0,37, 0,03, -0,06, 0,39, 0,11); s 0,37; spitze (0,67, -0,26, 0,68, 0,93, 0, 0,39, 0); t 0,2; winkel -5,5 | bahn (0, 0,12, 0,36, 0,16, -0,16, 0,56, 0,47, 0), (0,038, 0,07, 0,4, 0,17, -0,25, 0,51, 0,5, 0), (0,065, 0,01, 0,44, 0,18, -0,32, 0,43, 0,51, 0), (0,079, -0,05, 0,46, 0,22, -0,36, 0,34, 0,55, 0), (0,096, -0,12, 0,48, 0,27, -0,38, 0,24, 0,57, 0), (0,11, -0,05, 0,54, 0,35, -0,35, 0,23, 0,53, 0), (0,121, 0,04, 0,57, 0,42, -0,3, 0,26, 0,48, 0), (0,131, 0,13, 0,58, 0,49, -0,24, 0,29, 0,42, 0), (0,135, 0,23, 0,56, 0,53, -0,15, 0,33, 0,38, 0), (0,14, 0,38, 0,48, 0,58, -0,01, 0,36, 0,36, 0), (0,144, 0,5, 0,37, 0,64, 0,14, 0,34, 0,35, 0), (0,148, 0,57, 0,25, 0,72, 0,27, 0,27, 0,36, 0), (0,152, 0,6, 0,12, 0,8, 0,38, 0,16, 0,39, 0), (0,156, 0,58, 0, 0,88, 0,44, 0,03, 0,44, 0), (0,16, 0,54, -0,09, 0,96, 0,44, -0,12, 0,5, 0), (0,165, 0,48, -0,16, 1,02, 0,41, -0,25, 0,57, 0), (0,171, 0,42, -0,21, 1,11, 0,43, -0,33, 0,66, 0), (0,175, 0,39, -0,24, 1,16, 0,49, -0,37, 0,73, 0), (0,181, 0,33, -0,27, 1,24, 0,53, -0,44, 0,86, 0), (0,185, 0,27, -0,29, 1,29, 0,54, -0,49, 0,96, 0), (0,19, 0,21, -0,3, 1,32, 0,51, -0,54, 1,06, 0), (0,194, 0,14, -0,3, 1,36, 0,47, -0,58, 1,17, 0), (0,198, 0,07, -0,29, 1,38, 0,39, -0,61, 1,28, 0), (0,202, 0, -0,28, 1,39, 0,3, -0,63, 1,37, 0), (0,206, -0,08, -0,27, 1,39, 0,2, -0,64, 1,43, 0), (0,21, -0,14, -0,25, 1,38, 0,09, -0,64, 1,48, 0), (0,215, -0,21, -0,23, 1,37, -0,03, -0,63, 1,52, 0), (0,219, -0,27, -0,2, 1,34, -0,15, -0,61, 1,54, 0), (0,223, -0,33, -0,17, 1,31, -0,28, -0,58, 1,54, 0), (0,227, -0,38, -0,14, 1,27, -0,4, -0,54, 1,52, 0), (0,231, -0,42, -0,11, 1,23, -0,52, -0,48, 1,48, 0), (0,235, -0,46, -0,08, 1,18, -0,61, -0,44, 1,43, 0), (0,24, -0,48, -0,06, 1,13, -0,69, -0,41, 1,37, 0), (0,244, -0,5, -0,04, 1,09, -0,75, -0,37, 1,3, 0), (0,248, -0,51, -0,02, 1,03, -0,81, -0,33, 1,22, 0), (0,252, -0,52, 0, 0,98, -0,85, -0,29, 1,13, 0), (0,256, -0,52, 0,02, 0,93, -0,88, -0,25, 1,04, 0), (0,26, -0,51, 0,03, 0,88, -0,9, -0,21, 0,95, 0), (0,265, -0,5, 0,05, 0,83, -0,91, -0,17, 0,85, 0), (0,271, -0,48, 0,06, 0,77, -0,9, -0,14, 0,74, 0), (0,277, -0,46, 0,07, 0,73, -0,88, -0,12, 0,64, 0), (0,285, -0,43, 0,08, 0,68, -0,83, -0,09, 0,52, 0), (0,292, -0,39, 0,09, 0,64, -0,78, -0,07, 0,43, 0), (0,3, -0,35, 0,1, 0,6, -0,7, -0,04, 0,33, 0), (0,325, -0,3, 0,12, 0,57, -0,63, 0, 0,26, 0), (0,377, -0,26, 0,16, 0,55, -0,56, 0,06, 0,21, 0), (0,475, -0,22, 0,19, 0,46, -0,52, 0,09, 0,12, 0); biss nein; leib (0, 0, -0,35, 0,01, 0, 0,51, 0,2), (0,01, 0, 0,51, 0,06, 0,01, 0,61, 0,2), (0,06, 0,01, 0,61, 0,08, 0,03, 0,68, 0,2), (0,08, 0,03, 0,68, 0,12, 0,04, 0,77, 0,2), (0,12, 0,04, 0,77, 0,22, 0,07, 0,9, 0,11), (0,22, 0,07, 0,9, 0,26, 0,08, 0,94, 0,11), (0,01, 0, 0,51, 0,03, 0,08, 0,51, 0,11), (0,01, 0, 0,51, 0,01, -0,07, 0,54, 0,11); s 0,6; spitze (0,58, 0, 0,88, 0,44, 0,03, 0,44, 0); t 0,16; winkel -6,9 | bahn (0, -0,05, -0,44, 0,73, 0,13, -0,2, 1,08, 0), (0,06, -0,08, -0,43, 0,67, 0,18, -0,27, 1,02, 0), (0,108, -0,1, -0,4, 0,64, 0,24, -0,31, 0,95, 0), (0,148, -0,11, -0,38, 0,64, 0,29, -0,35, 0,87, 0), (0,185, -0,1, -0,37, 0,64, 0,34, -0,39, 0,79, 0), (0,219, -0,02, -0,42, 0,65, 0,44, -0,41, 0,76, 0), (0,237, 0,08, -0,45, 0,66, 0,53, -0,41, 0,75, 0), (0,252, 0,18, -0,46, 0,67, 0,63, -0,38, 0,76, 0), (0,265, 0,28, -0,45, 0,68, 0,72, -0,34, 0,76, 0), (0,279, 0,37, -0,43, 0,69, 0,81, -0,29, 0,75, 0), (0,292, 0,45, -0,4, 0,69, 0,89, -0,23, 0,74, 0), (0,308, 0,54, -0,36, 0,68, 0,97, -0,17, 0,7, 0), (0,327, 0,61, -0,32, 0,66, 1,04, -0,13, 0,63, 0), (0,348, 0,68, -0,28, 0,64, 1,11, -0,11, 0,56, 0), (0,377, 0,76, -0,22, 0,62, 1,2, -0,09, 0,52, 0), (0,423, 0,82, -0,14, 0,58, 1,27, -0,01, 0,52, 0), (0,477, 0,8, -0,16, 0,59, 1,21, 0, 0,44, 0), (0,49, 0,78, -0,16, 0,59, 1,15, 0,04, 0,37, 0), (0,513, 0,74, -0,21, 0,61, 1,15, -0,02, 0,47, 0), (0,521, 0,73, -0,24, 0,63, 1,16, -0,09, 0,58, 0), (0,529, 0,71, -0,28, 0,64, 1,16, -0,18, 0,68, 0), (0,556, 0,64, -0,3, 0,65, 1,08, -0,12, 0,65, 0), (0,583, 0,57, -0,34, 0,68, 0,99, -0,14, 0,69, 0), (0,604, 0,49, -0,39, 0,69, 0,92, -0,21, 0,73, 0), (0,621, 0,4, -0,42, 0,69, 0,84, -0,27, 0,75, 0), (0,64, 0,3, -0,45, 0,68, 0,75, -0,33, 0,76, 0), (0,656, 0,2, -0,46, 0,67, 0,65, -0,38, 0,76, 0), (0,675, 0,1, -0,45, 0,66, 0,55, -0,41, 0,76, 0), (0,694, 0, -0,42, 0,65, 0,46, -0,42, 0,75, 0), (0,729, -0,09, -0,38, 0,64, 0,36, -0,4, 0,78, 0), (0,777, -0,11, -0,37, 0,64, 0,3, -0,36, 0,85, 0), (0,827, -0,1, -0,4, 0,64, 0,25, -0,32, 0,93, 0), (0,883, -0,08, -0,42, 0,66, 0,2, -0,28, 1,01, 0), (0,952, -0,06, -0,44, 0,71, 0,14, -0,22, 1,07, 0); biss nein; leib (0, 0, -0,35, 0,06, -0,01, 0,39, 0,2), (0,06, -0,01, 0,39, 0,12, 0,02, 0,48, 0,2), (0,12, 0,02, 0,48, 0,16, 0,03, 0,54, 0,2), (0,16, 0,03, 0,54, 0,22, 0,09, 0,6, 0,2), (0,22, 0,09, 0,6, 0,33, 0,18, 0,68, 0,11), (0,33, 0,18, 0,68, 0,38, 0,21, 0,71, 0,11), (0,06, -0,01, 0,39, 0,02, 0,05, 0,42, 0,11), (0,06, -0,01, 0,39, 0,13, -0,06, 0,39, 0,11); s 0,97; spitze (0,83, -0,14, 0,58, 1,27, 0, 0,51, 0); t 0,44; winkel -5,4 |  |  |  |  |  |  |  |  |  |
| Goblin:leder |  |  | bahn (0, -0,16, -0,32, 0,25, 0,61, -0,23, 0,38, 0), (0,017, -0,16, -0,31, 0,24, 0,62, -0,33, 0,33, 0), (0,033, -0,16, -0,31, 0,22, 0,61, -0,42, 0,28, 0), (0,042, -0,18, -0,29, 0,21, 0,57, -0,51, 0,25, 0), (0,05, -0,19, -0,28, 0,2, 0,52, -0,6, 0,22, 0), (0,06, -0,21, -0,27, 0,19, 0,44, -0,69, 0,18, 0), (0,069, -0,23, -0,25, 0,18, 0,36, -0,77, 0,15, 0), (0,075, -0,25, -0,24, 0,17, 0,26, -0,83, 0,12, 0), (0,081, -0,26, -0,22, 0,17, 0,15, -0,88, 0,1, 0), (0,087, -0,28, -0,21, 0,17, 0,04, -0,92, 0,09, 0), (0,094, -0,29, -0,2, 0,16, -0,08, -0,95, 0,08, 0), (0,1, -0,3, -0,19, 0,16, -0,2, -0,96, 0,08, 0), (0,106, -0,31, -0,18, 0,16, -0,33, -0,96, 0,09, 0), (0,113, -0,32, -0,17, 0,16, -0,46, -0,94, 0,1, 0), (0,119, -0,33, -0,17, 0,16, -0,59, -0,91, 0,13, 0), (0,125, -0,34, -0,16, 0,15, -0,7, -0,86, 0,16, 0), (0,131, -0,35, -0,16, 0,15, -0,81, -0,79, 0,2, 0), (0,138, -0,35, -0,17, 0,15, -0,89, -0,73, 0,24, 0), (0,146, -0,36, -0,18, 0,14, -0,97, -0,65, 0,29, 0), (0,154, -0,37, -0,2, 0,14, -1,04, -0,57, 0,33, 0), (0,163, -0,38, -0,22, 0,13, -1,08, -0,47, 0,37, 0), (0,173, -0,35, -0,34, 0,09, -1,02, -0,6, 0,4, 0), (0,177, -0,31, -0,41, 0,07, -0,95, -0,7, 0,41, 0), (0,181, -0,26, -0,48, 0,05, -0,88, -0,78, 0,42, 0), (0,185, -0,2, -0,54, 0,03, -0,8, -0,85, 0,44, 0), (0,192, -0,1, -0,62, 0,03, -0,68, -0,92, 0,45, 0), (0,198, 0,02, -0,68, 0,03, -0,57, -0,95, 0,46, 0), (0,202, 0,14, -0,7, 0,03, -0,46, -1,02, 0,41, 0), (0,204, 0,21, -0,69, 0,03, -0,38, -1,07, 0,37, 0), (0,206, 0,29, -0,68, 0,02, -0,29, -1,12, 0,33, 0), (0,208, 0,36, -0,66, 0,03, -0,19, -1,16, 0,29, 0), (0,21, 0,43, -0,64, 0,04, -0,08, -1,19, 0,26, 0), (0,213, 0,5, -0,61, 0,05, 0,02, -1,21, 0,23, 0), (0,215, 0,56, -0,58, 0,06, 0,14, -1,22, 0,21, 0), (0,217, 0,62, -0,54, 0,08, 0,25, -1,21, 0,2, 0), (0,219, 0,68, -0,49, 0,11, 0,37, -1,2, 0,19, 0), (0,221, 0,73, -0,45, 0,13, 0,48, -1,18, 0,19, 0), (0,223, 0,78, -0,4, 0,17, 0,59, -1,15, 0,2, 0), (0,225, 0,82, -0,34, 0,2, 0,7, -1,12, 0,22, 0), (0,227, 0,86, -0,29, 0,24, 0,81, -1,07, 0,24, 0), (0,229, 0,89, -0,23, 0,28, 0,91, -1,01, 0,27, 0), (0,231, 0,91, -0,17, 0,32, 1, -0,95, 0,31, 0), (0,233, 0,93, -0,11, 0,37, 1,08, -0,88, 0,36, 0), (0,235, 0,94, -0,05, 0,41, 1,16, -0,8, 0,41, 0), (0,237, 0,94, 0,01, 0,44, 1,23, -0,72, 0,46, 0), (0,24, 0,94, 0,07, 0,48, 1,3, -0,63, 0,52, 0), (0,242, 0,93, 0,12, 0,52, 1,35, -0,54, 0,58, 0), (0,244, 0,91, 0,18, 0,56, 1,38, -0,44, 0,65, 0), (0,246, 0,89, 0,23, 0,6, 1,41, -0,34, 0,72, 0), (0,248, 0,87, 0,28, 0,64, 1,42, -0,25, 0,8, 0), (0,25, 0,84, 0,33, 0,68, 1,42, -0,16, 0,88, 0), (0,252, 0,8, 0,37, 0,72, 1,41, -0,07, 0,96, 0), (0,254, 0,76, 0,41, 0,76, 1,38, 0,02, 1,04, 0), (0,256, 0,72, 0,44, 0,8, 1,35, 0,1, 1,12, 0), (0,258, 0,68, 0,47, 0,84, 1,3, 0,17, 1,21, 0), (0,26, 0,63, 0,5, 0,88, 1,24, 0,24, 1,29, 0), (0,263, 0,58, 0,52, 0,91, 1,18, 0,29, 1,37, 0), (0,265, 0,53, 0,54, 0,95, 1,1, 0,34, 1,44, 0), (0,267, 0,47, 0,55, 0,98, 1,02, 0,38, 1,51, 0), (0,271, 0,4, 0,57, 1,01, 0,9, 0,42, 1,59, 0), (0,275, 0,33, 0,58, 1,04, 0,78, 0,44, 1,66, 0), (0,279, 0,26, 0,58, 1,06, 0,66, 0,45, 1,73, 0), (0,283, 0,19, 0,57, 1,09, 0,53, 0,44, 1,78, 0), (0,288, 0,12, 0,56, 1,11, 0,41, 0,41, 1,82, 0), (0,292, 0,05, 0,54, 1,13, 0,29, 0,36, 1,85, 0), (0,296, -0,01, 0,52, 1,15, 0,17, 0,3, 1,88, 0), (0,3, -0,07, 0,49, 1,16, 0,07, 0,23, 1,89, 0), (0,317, -0,15, 0,46, 1,17, -0,01, 0,16, 1,88, 0), (0,333, -0,23, 0,43, 1,17, -0,07, 0,08, 1,85, 0), (0,36, -0,32, 0,39, 1,15, -0,13, 0,07, 1,84, 0), (0,388, -0,38, 0,36, 1,1, -0,23, 0,04, 1,8, 0); biss nein; leib (0, 0, -0,34, 0,01, -0,02, 0,36, 0,2), (0,01, -0,02, 0,36, 0,05, -0,03, 0,47, 0,2), (0,05, -0,03, 0,47, 0,08, -0,05, 0,55, 0,2), (0,08, -0,05, 0,55, 0,12, -0,03, 0,64, 0,2), (0,12, -0,03, 0,64, 0,18, -0,02, 0,81, 0,11), (0,18, -0,02, 0,81, 0,22, -0,01, 0,86, 0,11), (0,01, -0,02, 0,36, -0,04, 0,03, 0,41, 0,11), (0,01, -0,02, 0,36, 0,08, -0,07, 0,35, 0,11); s 0,4; spitze (0,84, 0,33, 0,68, 1,42, -0,16, 0,88, 0), (1,43, 0, 1,02, 1,43, 0, 1,02, 0); t 0,25; winkel -14,4 |  |  | bahn (0, -0,04, -0,59, 0,87, 0,16, -0,15, 1,49, 0), (0,029, -0,04, -0,59, 0,83, 0,24, -0,21, 1,46, 0), (0,06, -0,05, -0,58, 0,79, 0,31, -0,28, 1,42, 0), (0,087, -0,06, -0,58, 0,77, 0,38, -0,32, 1,36, 0), (0,113, -0,07, -0,57, 0,75, 0,45, -0,36, 1,29, 0), (0,135, -0,08, -0,55, 0,74, 0,51, -0,4, 1,22, 0), (0,156, -0,09, -0,54, 0,74, 0,57, -0,44, 1,14, 0), (0,181, -0,08, -0,54, 0,74, 0,63, -0,48, 1,06, 0), (0,204, -0,04, -0,56, 0,74, 0,7, -0,51, 0,99, 0), (0,223, 0,06, -0,6, 0,74, 0,8, -0,5, 0,97, 0), (0,237, 0,16, -0,62, 0,74, 0,9, -0,48, 0,95, 0), (0,25, 0,27, -0,62, 0,75, 1, -0,43, 0,95, 0), (0,26, 0,37, -0,61, 0,75, 1,09, -0,37, 0,95, 0), (0,271, 0,47, -0,59, 0,75, 1,18, -0,31, 0,93, 0), (0,283, 0,57, -0,55, 0,75, 1,27, -0,23, 0,9, 0), (0,294, 0,65, -0,5, 0,75, 1,34, -0,15, 0,88, 0), (0,306, 0,72, -0,45, 0,73, 1,41, -0,08, 0,82, 0), (0,319, 0,77, -0,41, 0,71, 1,46, -0,05, 0,73, 0), (0,333, 0,83, -0,36, 0,69, 1,52, 0, 0,66, 0), (0,352, 0,78, -0,41, 0,71, 1,47, -0,04, 0,74, 0), (0,369, 0,73, -0,45, 0,74, 1,41, -0,08, 0,83, 0), (0,383, 0,64, -0,5, 0,75, 1,34, -0,16, 0,87, 0), (0,398, 0,56, -0,55, 0,76, 1,25, -0,22, 0,9, 0), (0,41, 0,47, -0,58, 0,76, 1,18, -0,3, 0,93, 0), (0,423, 0,38, -0,61, 0,75, 1,1, -0,37, 0,94, 0), (0,438, 0,27, -0,62, 0,75, 1, -0,43, 0,96, 0), (0,452, 0,17, -0,62, 0,75, 0,91, -0,48, 0,96, 0), (0,467, 0,07, -0,6, 0,74, 0,82, -0,5, 0,96, 0), (0,49, -0,02, -0,57, 0,74, 0,72, -0,51, 0,99, 0), (0,519, -0,08, -0,54, 0,74, 0,64, -0,48, 1,05, 0), (0,548, -0,09, -0,54, 0,74, 0,58, -0,45, 1,13, 0), (0,575, -0,09, -0,55, 0,74, 0,52, -0,41, 1,2, 0), (0,602, -0,07, -0,57, 0,74, 0,46, -0,37, 1,28, 0), (0,633, -0,06, -0,58, 0,76, 0,39, -0,33, 1,35, 0), (0,669, -0,05, -0,58, 0,79, 0,32, -0,28, 1,41, 0), (0,706, -0,04, -0,59, 0,83, 0,25, -0,22, 1,46, 0); biss nein; leib (0, 0, -0,34, 0,05, 0, 0,47, 0,2), (0,05, 0, 0,47, 0,1, 0,03, 0,57, 0,2), (0,1, 0,03, 0,57, 0,14, 0,05, 0,64, 0,2), (0,14, 0,05, 0,64, 0,19, 0,1, 0,72, 0,2), (0,19, 0,1, 0,72, 0,29, 0,17, 0,84, 0,11), (0,29, 0,17, 0,84, 0,34, 0,2, 0,88, 0,11), (0,05, 0, 0,47, 0,01, 0,07, 0,49, 0,11), (0,05, 0, 0,47, 0,11, -0,06, 0,48, 0,11); s 0,73; spitze (0,83, -0,37, 0,69, 1,52, 0, 0,66, 0); t 0,34; winkel 1,5 |  |  |  |  |  |  |  |  |  |
| Grak |  |  | bahn (0, 0,33, 0, 1,14, 0,42, -0,63, 3,03, 0), (0,033, 0,32, -0,02, 1,21, 0,4, -0,59, 3,12, 0), (0,056, 0,31, -0,04, 1,3, 0,39, -0,55, 3,22, 0), (0,075, 0,3, -0,06, 1,37, 0,37, -0,51, 3,31, 0), (0,096, 0,29, -0,09, 1,45, 0,35, -0,47, 3,41, 0), (0,121, 0,29, -0,13, 1,54, 0,31, -0,43, 3,51, 0), (0,146, 0,3, -0,16, 1,6, 0,24, -0,41, 3,58, 0), (0,167, 0,32, -0,19, 1,65, 0,15, -0,39, 3,62, 0), (0,175, 0,33, -0,22, 1,69, 0,05, -0,4, 3,65, 0), (0,185, 0,35, -0,25, 1,74, -0,06, -0,39, 3,68, 0), (0,196, 0,37, -0,27, 1,78, -0,17, -0,38, 3,7, 0), (0,206, 0,38, -0,29, 1,82, -0,28, -0,36, 3,71, 0), (0,217, 0,38, -0,31, 1,86, -0,38, -0,33, 3,7, 0), (0,227, 0,39, -0,32, 1,9, -0,48, -0,3, 3,69, 0), (0,237, 0,39, -0,33, 1,94, -0,58, -0,26, 3,68, 0), (0,248, 0,39, -0,34, 1,97, -0,67, -0,22, 3,65, 0), (0,258, 0,39, -0,35, 2,01, -0,76, -0,18, 3,62, 0), (0,271, 0,39, -0,36, 2,04, -0,86, -0,14, 3,58, 0), (0,285, 0,39, -0,37, 2,08, -0,95, -0,09, 3,53, 0), (0,3, 0,38, -0,37, 2,12, -1,04, -0,05, 3,48, 0), (0,34, 0,38, -0,38, 2,17, -1,13, -0,02, 3,43, 0), (0,377, 0,38, -0,37, 2,16, -1,05, -0,05, 3,52, 0), (0,385, 0,38, -0,36, 2,13, -0,95, -0,08, 3,59, 0), (0,392, 0,38, -0,36, 2,1, -0,86, -0,1, 3,63, 0), (0,398, 0,39, -0,35, 2,07, -0,77, -0,12, 3,67, 0), (0,404, 0,39, -0,34, 2,04, -0,66, -0,15, 3,73, 0), (0,41, 0,39, -0,33, 2,02, -0,53, -0,17, 3,78, 0), (0,417, 0,4, -0,32, 1,99, -0,39, -0,2, 3,81, 0), (0,423, 0,4, -0,3, 1,95, -0,25, -0,22, 3,83, 0), (0,427, 0,4, -0,29, 1,92, -0,15, -0,24, 3,83, 0), (0,431, 0,41, -0,28, 1,89, -0,05, -0,25, 3,83, 0), (0,438, 0,4, -0,27, 1,86, 0,08, -0,27, 3,82, 0), (0,444, 0,4, -0,26, 1,84, 0,2, -0,28, 3,82, 0), (0,45, 0,4, -0,24, 1,81, 0,32, -0,3, 3,8, 0), (0,456, 0,39, -0,23, 1,78, 0,44, -0,31, 3,77, 0), (0,462, 0,38, -0,21, 1,74, 0,56, -0,32, 3,72, 0), (0,471, 0,38, -0,2, 1,71, 0,66, -0,32, 3,68, 0), (0,485, 0,37, -0,18, 1,68, 0,76, -0,3, 3,64, 0), (0,5, 0,37, -0,17, 1,66, 0,85, -0,28, 3,59, 0), (0,504, 0,36, -0,16, 1,66, 0,98, -0,32, 3,55, 0), (0,508, 0,35, -0,16, 1,65, 1,09, -0,36, 3,49, 0), (0,513, 0,33, -0,15, 1,64, 1,2, -0,39, 3,42, 0), (0,517, 0,31, -0,15, 1,63, 1,31, -0,42, 3,33, 0), (0,521, 0,29, -0,14, 1,61, 1,4, -0,44, 3,24, 0), (0,525, 0,26, -0,13, 1,59, 1,49, -0,45, 3,12, 0), (0,529, 0,23, -0,11, 1,56, 1,57, -0,46, 3, 0), (0,533, 0,2, -0,1, 1,53, 1,63, -0,46, 2,87, 0), (0,535, 0,19, -0,16, 1,59, 1,66, -0,64, 2,85, 0), (0,538, 0,18, -0,22, 1,64, 1,68, -0,8, 2,82, 0), (0,54, 0,18, -0,27, 1,69, 1,71, -0,96, 2,76, 0), (0,542, 0,17, -0,33, 1,73, 1,74, -1,1, 2,69, 0), (0,544, 0,17, -0,38, 1,76, 1,76, -1,22, 2,61, 0), (0,546, 0,16, -0,43, 1,8, 1,79, -1,33, 2,52, 0), (0,548, 0,16, -0,48, 1,82, 1,81, -1,42, 2,41, 0), (0,55, 0,15, -0,52, 1,85, 1,83, -1,49, 2,3, 0), (0,552, 0,15, -0,56, 1,87, 1,85, -1,54, 2,18, 0), (0,554, 0,14, -0,59, 1,88, 1,87, -1,57, 2,05, 0), (0,556, 0,13, -0,62, 1,9, 1,88, -1,58, 1,93, 0), (0,558, 0,13, -0,65, 1,91, 1,89, -1,57, 1,8, 0), (0,56, 0,12, -0,67, 1,92, 1,89, -1,54, 1,68, 0), (0,563, 0,11, -0,68, 1,93, 1,89, -1,49, 1,57, 0), (0,565, 0,1, -0,69, 1,94, 1,89, -1,42, 1,46, 0), (0,567, 0,09, -0,69, 1,96, 1,88, -1,33, 1,36, 0), (0,571, 0,08, -0,7, 1,98, 1,87, -1,23, 1,26, 0), (0,575, 0,08, -0,71, 2, 1,85, -1,1, 1,18, 0), (0,579, 0,07, -0,7, 2,02, 1,83, -0,96, 1,12, 0), (0,583, 0,06, -0,69, 2,05, 1,8, -0,8, 1,09, 0), (0,588, 0,05, -0,68, 2,08, 1,78, -0,62, 1,09, 0), (0,592, 0,04, -0,66, 2,12, 1,74, -0,44, 1,11, 0), (0,594, 0,03, -0,64, 2,14, 1,73, -0,34, 1,13, 0), (0,598, 0,02, -0,62, 2,18, 1,69, -0,16, 1,2, 0), (0,6, 0,01, -0,6, 2,21, 1,67, -0,06, 1,25, 0), (0,669, 0,01, -0,51, 2,07, 1,69, 0,19, 1,25, 0), (0,671, 0,03, -0,43, 1,98, 1,67, 0,44, 1,27, 0), (0,673, 0,04, -0,34, 1,9, 1,66, 0,67, 1,32, 0), (0,675, 0,05, -0,26, 1,82, 1,63, 0,88, 1,4, 0), (0,677, 0,06, -0,18, 1,76, 1,6, 1,05, 1,51, 0), (0,679, 0,07, -0,11, 1,71, 1,57, 1,19, 1,65, 0), (0,681, 0,07, -0,05, 1,67, 1,54, 1,29, 1,79, 0), (0,683, 0,08, 0, 1,63, 1,51, 1,35, 1,95, 0), (0,685, 0,09, 0,04, 1,6, 1,48, 1,37, 2,12, 0), (0,688, 0,09, 0,08, 1,57, 1,45, 1,35, 2,28, 0), (0,69, 0,1, 0,1, 1,54, 1,42, 1,29, 2,43, 0), (0,692, 0,1, 0,11, 1,51, 1,4, 1,19, 2,57, 0), (0,694, 0,11, 0,11, 1,48, 1,39, 1,05, 2,69, 0), (0,696, 0,12, 0,1, 1,45, 1,38, 0,88, 2,78, 0), (0,698, 0,13, 0,07, 1,41, 1,37, 0,69, 2,84, 0), (0,7, 0,14, 0,04, 1,37, 1,38, 0,47, 2,87, 0), (0,704, 0,15, 0,04, 1,35, 1,36, 0,36, 2,9, 0), (0,708, 0,17, 0,03, 1,33, 1,35, 0,25, 2,92, 0), (0,713, 0,18, 0,01, 1,31, 1,34, 0,13, 2,93, 0), (0,717, 0,2, 0, 1,29, 1,33, 0, 2,93, 0), (0,721, 0,21, -0,03, 1,26, 1,32, -0,14, 2,91, 0), (0,725, 0,23, -0,05, 1,22, 1,31, -0,28, 2,88, 0), (0,729, 0,24, -0,08, 1,19, 1,31, -0,42, 2,83, 0), (0,733, 0,26, -0,11, 1,15, 1,32, -0,56, 2,77, 0), (0,748, 0,27, -0,09, 1,17, 1,24, -0,59, 2,84, 0), (0,765, 0,29, -0,08, 1,19, 1,14, -0,63, 2,9, 0), (0,785, 0,29, -0,06, 1,21, 1,05, -0,65, 2,96, 0), (0,808, 0,29, -0,05, 1,22, 0,95, -0,66, 3, 0), (0,825, 0,3, -0,04, 1,2, 0,85, -0,66, 3,01, 0), (0,84, 0,3, -0,03, 1,19, 0,75, -0,66, 3,02, 0), (0,854, 0,31, -0,02, 1,17, 0,65, -0,65, 3,03, 0), (0,867, 0,32, -0,01, 1,16, 0,55, -0,65, 3,03, 0), (0,898, 0,32, 0, 1,15, 0,45, -0,64, 3,03, 0); s 0,92 |  |  |  |  |  |  |  |  |  |  |  |  |
| Kobold:fell |  |  | bahn (0, -0,33, -0,22, 0,79, -0,52, -0,48, 0,45, 0), (0,023, -0,31, -0,25, 0,77, -0,44, -0,54, 0,41, 0), (0,042, -0,3, -0,28, 0,75, -0,35, -0,58, 0,38, 0), (0,058, -0,28, -0,31, 0,72, -0,25, -0,6, 0,35, 0), (0,075, -0,26, -0,33, 0,7, -0,15, -0,6, 0,33, 0), (0,092, -0,24, -0,36, 0,67, -0,05, -0,58, 0,3, 0), (0,11, -0,22, -0,39, 0,63, 0,05, -0,55, 0,28, 0), (0,131, -0,2, -0,41, 0,59, 0,14, -0,49, 0,27, 0), (0,158, -0,17, -0,43, 0,54, 0,22, -0,43, 0,28, 0), (0,198, -0,16, -0,42, 0,47, 0,28, -0,36, 0,34, 0), (0,231, -0,2, -0,39, 0,43, 0,27, -0,36, 0,44, 0), (0,258, -0,24, -0,35, 0,41, 0,22, -0,37, 0,53, 0), (0,285, -0,28, -0,3, 0,41, 0,14, -0,37, 0,6, 0), (0,31, -0,32, -0,23, 0,41, 0,06, -0,35, 0,66, 0), (0,335, -0,36, -0,12, 0,41, -0,04, -0,33, 0,69, 0), (0,346, -0,37, -0,01, 0,39, -0,11, -0,32, 0,63, 0), (0,354, -0,36, 0,09, 0,38, -0,17, -0,3, 0,58, 0), (0,365, -0,31, 0,19, 0,37, -0,23, -0,24, 0,52, 0), (0,371, -0,24, 0,29, 0,36, -0,28, -0,17, 0,41, 0), (0,375, -0,17, 0,36, 0,37, -0,29, -0,09, 0,32, 0), (0,379, -0,08, 0,42, 0,39, -0,27, 0,01, 0,24, 0), (0,383, 0,01, 0,45, 0,41, -0,21, 0,11, 0,17, 0), (0,388, 0,11, 0,46, 0,45, -0,11, 0,19, 0,13, 0), (0,392, 0,2, 0,45, 0,49, 0,01, 0,26, 0,1, 0), (0,396, 0,29, 0,42, 0,54, 0,16, 0,29, 0,11, 0), (0,4, 0,37, 0,37, 0,6, 0,31, 0,28, 0,13, 0), (0,404, 0,43, 0,3, 0,65, 0,41, 0,28, 0,18, 0), (0,408, 0,47, 0,21, 0,7, 0,51, 0,24, 0,23, 0), (0,412, 0,49, 0,12, 0,75, 0,6, 0,18, 0,3, 0), (0,417, 0,49, 0,03, 0,8, 0,68, 0,08, 0,37, 0), (0,421, 0,46, -0,06, 0,84, 0,73, -0,04, 0,45, 0), (0,425, 0,41, -0,14, 0,88, 0,74, -0,17, 0,54, 0), (0,429, 0,35, -0,21, 0,91, 0,71, -0,31, 0,63, 0), (0,433, 0,27, -0,25, 0,94, 0,64, -0,45, 0,72, 0), (0,44, 0,19, -0,31, 0,93, 0,56, -0,55, 0,77, 0), (0,444, 0,13, -0,33, 0,92, 0,48, -0,62, 0,81, 0), (0,448, 0,07, -0,34, 0,91, 0,39, -0,68, 0,84, 0), (0,452, 0,02, -0,34, 0,89, 0,29, -0,73, 0,86, 0), (0,456, -0,04, -0,34, 0,88, 0,17, -0,76, 0,87, 0), (0,46, -0,08, -0,32, 0,86, 0,05, -0,77, 0,88, 0), (0,465, -0,12, -0,3, 0,84, -0,08, -0,77, 0,88, 0), (0,471, -0,15, -0,28, 0,82, -0,17, -0,75, 0,84, 0), (0,481, -0,19, -0,27, 0,8, -0,25, -0,73, 0,77, 0), (0,492, -0,22, -0,24, 0,77, -0,32, -0,7, 0,7, 0), (0,502, -0,24, -0,22, 0,74, -0,38, -0,66, 0,63, 0), (0,523, -0,26, -0,18, 0,72, -0,43, -0,59, 0,56, 0), (0,548, -0,28, -0,13, 0,7, -0,49, -0,51, 0,51, 0), (0,577, -0,3, -0,07, 0,68, -0,53, -0,42, 0,47, 0), (0,625, -0,31, -0,01, 0,67, -0,58, -0,33, 0,46, 0), (0,7, -0,32, -0,03, 0,67, -0,55, -0,41, 0,52, 0), (0,74, -0,32, -0,07, 0,68, -0,49, -0,49, 0,54, 0); biss nein; leib (0, 0, -0,22, 0,05, -0,02, 0,35, 0,2), (0,05, -0,02, 0,35, 0,05, 0, 0,44, 0,2), (0,05, 0, 0,44, 0,06, 0,01, 0,51, 0,2), (0,06, 0,01, 0,51, 0,07, 0,06, 0,58, 0,2), (0,07, 0,06, 0,58, 0,11, 0,13, 0,69, 0,11), (0,11, 0,13, 0,69, 0,13, 0,16, 0,73, 0,11), (0,05, -0,02, 0,35, -0,02, 0, 0,37, 0,11), (0,05, -0,02, 0,35, 0,11, -0,04, 0,36, 0,11); s 0,75; spitze (0,49, 0,03, 0,8, 0,68, 0,08, 0,37, 0), (0,59, 0, 0,77, 0,59, 0, 0,77, 0); t 0,42; winkel 44,6 |  | bahn (0, 0,12, 0,33, 0,29, -0,2, 0,44, 0,61, 0), (0,038, 0,07, 0,36, 0,3, -0,27, 0,37, 0,63, 0), (0,065, 0, 0,39, 0,3, -0,32, 0,28, 0,63, 0), (0,077, -0,06, 0,39, 0,33, -0,32, 0,18, 0,67, 0), (0,09, -0,13, 0,39, 0,38, -0,3, 0,07, 0,68, 0), (0,11, -0,1, 0,44, 0,48, -0,29, 0,03, 0,6, 0), (0,121, -0,02, 0,48, 0,54, -0,3, 0,1, 0,53, 0), (0,129, 0,05, 0,5, 0,6, -0,28, 0,18, 0,47, 0), (0,135, 0,17, 0,5, 0,64, -0,21, 0,31, 0,43, 0), (0,138, 0,26, 0,47, 0,66, -0,13, 0,37, 0,42, 0), (0,14, 0,34, 0,44, 0,68, -0,04, 0,43, 0,42, 0), (0,142, 0,41, 0,38, 0,72, 0,06, 0,46, 0,42, 0), (0,144, 0,47, 0,32, 0,76, 0,17, 0,48, 0,43, 0), (0,146, 0,51, 0,25, 0,81, 0,29, 0,47, 0,45, 0), (0,148, 0,53, 0,18, 0,86, 0,4, 0,44, 0,48, 0), (0,15, 0,53, 0,11, 0,91, 0,51, 0,39, 0,53, 0), (0,152, 0,52, 0,05, 0,97, 0,6, 0,32, 0,59, 0), (0,154, 0,49, 0, 1,03, 0,67, 0,24, 0,66, 0), (0,156, 0,45, -0,04, 1,08, 0,71, 0,16, 0,74, 0), (0,158, 0,41, -0,07, 1,13, 0,74, 0,07, 0,82, 0), (0,16, 0,35, -0,08, 1,17, 0,74, 0, 0,91, 0), (0,163, 0,3, -0,08, 1,21, 0,73, -0,07, 1, 0), (0,165, 0,25, -0,06, 1,24, 0,7, -0,12, 1,09, 0), (0,167, 0,21, -0,03, 1,26, 0,66, -0,15, 1,18, 0), (0,173, 0,17, -0,06, 1,27, 0,61, -0,23, 1,23, 0), (0,179, 0,13, -0,08, 1,28, 0,55, -0,3, 1,27, 0), (0,185, 0,08, -0,1, 1,28, 0,48, -0,36, 1,31, 0), (0,192, 0,03, -0,11, 1,28, 0,39, -0,41, 1,34, 0), (0,198, -0,02, -0,11, 1,27, 0,3, -0,45, 1,36, 0), (0,204, -0,08, -0,11, 1,25, 0,18, -0,47, 1,39, 0), (0,21, -0,14, -0,1, 1,22, 0,05, -0,49, 1,41, 0), (0,217, -0,2, -0,09, 1,18, -0,08, -0,49, 1,4, 0), (0,223, -0,24, -0,07, 1,14, -0,22, -0,48, 1,37, 0), (0,229, -0,28, -0,05, 1,09, -0,34, -0,45, 1,32, 0), (0,235, -0,3, -0,02, 1,03, -0,44, -0,42, 1,25, 0), (0,242, -0,31, -0,01, 0,99, -0,52, -0,4, 1,16, 0), (0,248, -0,31, 0, 0,94, -0,58, -0,36, 1,07, 0), (0,254, -0,31, 0,02, 0,89, -0,62, -0,33, 0,96, 0), (0,26, -0,29, 0,03, 0,84, -0,64, -0,29, 0,85, 0), (0,267, -0,27, 0,05, 0,8, -0,64, -0,25, 0,74, 0), (0,277, -0,25, 0,06, 0,77, -0,61, -0,22, 0,63, 0), (0,288, -0,22, 0,07, 0,74, -0,56, -0,18, 0,53, 0), (0,298, -0,18, 0,08, 0,71, -0,5, -0,14, 0,44, 0), (0,342, -0,15, 0,1, 0,7, -0,43, -0,09, 0,38, 0), (0,44, -0,14, 0,14, 0,65, -0,4, -0,03, 0,3, 0), (0,54, -0,15, 0,14, 0,56, -0,4, -0,04, 0,2, 0); biss nein; leib (0, 0, -0,22, 0,02, 0,01, 0,55, 0,2), (0,02, 0,01, 0,55, 0,06, 0,02, 0,64, 0,2), (0,06, 0,02, 0,64, 0,08, 0,03, 0,7, 0,2), (0,08, 0,03, 0,7, 0,11, 0,04, 0,78, 0,2), (0,11, 0,04, 0,78, 0,19, 0,06, 0,89, 0,11), (0,19, 0,06, 0,89, 0,22, 0,06, 0,93, 0,11), (0,02, 0,01, 0,55, 0,04, 0,07, 0,55, 0,11), (0,02, 0,01, 0,55, 0,01, -0,06, 0,58, 0,11); s 0,63; spitze (0,35, -0,08, 1,17, 0,74, 0, 0,91, 0); t 0,16; winkel 2,3 |  |  |  |  |  |  |  |  |  |  |
| Kobold:kappe |  |  | bahn (0, -0,18, -0,65, 0,33, 0,7, 0,65, 0,55, 0), (0,008, -0,07, -0,69, 0,36, 0,62, 0,73, 0,48, 0), (0,015, 0,02, -0,71, 0,38, 0,55, 0,79, 0,43, 0), (0,021, 0,12, -0,71, 0,4, 0,48, 0,83, 0,39, 0), (0,027, 0,21, -0,7, 0,41, 0,39, 0,87, 0,35, 0), (0,035, 0,35, -0,66, 0,41, 0,25, 0,92, 0,31, 0), (0,04, 0,45, -0,6, 0,42, 0,13, 0,94, 0,28, 0), (0,044, 0,54, -0,54, 0,41, 0,01, 0,95, 0,26, 0), (0,048, 0,62, -0,46, 0,4, -0,11, 0,94, 0,25, 0), (0,052, 0,68, -0,37, 0,39, -0,24, 0,91, 0,24, 0), (0,056, 0,73, -0,27, 0,37, -0,36, 0,87, 0,24, 0), (0,06, 0,77, -0,16, 0,34, -0,48, 0,82, 0,25, 0), (0,065, 0,78, -0,05, 0,32, -0,58, 0,75, 0,27, 0), (0,069, 0,78, 0,07, 0,29, -0,69, 0,66, 0,28, 0), (0,073, 0,77, 0,18, 0,26, -0,77, 0,55, 0,3, 0), (0,077, 0,73, 0,29, 0,23, -0,84, 0,42, 0,33, 0), (0,081, 0,68, 0,4, 0,2, -0,9, 0,29, 0,36, 0), (0,085, 0,61, 0,49, 0,18, -0,93, 0,16, 0,39, 0), (0,09, 0,52, 0,57, 0,15, -0,93, 0,02, 0,43, 0), (0,094, 0,43, 0,64, 0,12, -0,92, -0,11, 0,47, 0), (0,098, 0,32, 0,69, 0,1, -0,89, -0,24, 0,52, 0), (0,102, 0,23, 0,72, 0,08, -0,84, -0,34, 0,56, 0), (0,106, 0,14, 0,74, 0,07, -0,79, -0,43, 0,58, 0), (0,11, 0,06, 0,76, 0,07, -0,72, -0,51, 0,61, 0), (0,115, -0,03, 0,76, 0,07, -0,65, -0,58, 0,63, 0), (0,119, -0,11, 0,75, 0,07, -0,57, -0,64, 0,65, 0), (0,123, -0,2, 0,74, 0,07, -0,49, -0,7, 0,67, 0), (0,127, -0,28, 0,72, 0,07, -0,4, -0,74, 0,69, 0), (0,133, -0,39, 0,67, 0,09, -0,26, -0,78, 0,71, 0), (0,142, -0,46, 0,63, 0,09, -0,16, -0,78, 0,75, 0), (0,15, -0,52, 0,58, 0,09, -0,06, -0,77, 0,79, 0), (0,158, -0,58, 0,53, 0,09, 0,04, -0,74, 0,82, 0), (0,167, -0,63, 0,47, 0,1, 0,13, -0,7, 0,84, 0), (0,208, -0,54, 0,53, 0,11, 0,04, -0,73, 0,86, 0), (0,219, -0,47, 0,6, 0,13, -0,04, -0,77, 0,81, 0), (0,229, -0,39, 0,65, 0,15, -0,13, -0,79, 0,76, 0), (0,237, -0,28, 0,7, 0,16, -0,26, -0,78, 0,72, 0), (0,242, -0,21, 0,73, 0,16, -0,37, -0,76, 0,68, 0), (0,246, -0,13, 0,75, 0,17, -0,46, -0,72, 0,65, 0), (0,25, -0,05, 0,76, 0,18, -0,56, -0,67, 0,61, 0), (0,254, 0,03, 0,77, 0,19, -0,64, -0,61, 0,57, 0), (0,258, 0,11, 0,77, 0,2, -0,72, -0,54, 0,53, 0), (0,263, 0,19, 0,76, 0,22, -0,79, -0,46, 0,48, 0), (0,267, 0,26, 0,74, 0,24, -0,85, -0,37, 0,44, 0), (0,271, 0,37, 0,7, 0,25, -0,93, -0,19, 0,39, 0), (0,275, 0,48, 0,64, 0,26, -0,97, 0, 0,33, 0), (0,277, 0,53, 0,6, 0,27, -0,98, 0,1, 0,3, 0), (0,279, 0,57, 0,56, 0,29, -0,97, 0,21, 0,27, 0), (0,281, 0,61, 0,52, 0,3, -0,96, 0,31, 0,24, 0), (0,283, 0,64, 0,48, 0,31, -0,93, 0,41, 0,21, 0), (0,285, 0,68, 0,43, 0,33, -0,9, 0,51, 0,18, 0), (0,288, 0,7, 0,38, 0,35, -0,85, 0,6, 0,15, 0), (0,29, 0,72, 0,33, 0,37, -0,8, 0,69, 0,12, 0), (0,292, 0,74, 0,28, 0,38, -0,74, 0,78, 0,1, 0), (0,294, 0,75, 0,23, 0,4, -0,66, 0,86, 0,08, 0), (0,296, 0,76, 0,18, 0,42, -0,58, 0,93, 0,06, 0), (0,298, 0,76, 0,13, 0,44, -0,5, 1, 0,04, 0), (0,3, 0,76, 0,07, 0,46, -0,4, 1,06, 0,03, 0), (0,302, 0,75, 0,01, 0,48, -0,26, 1,13, 0,01, 0), (0,304, 0,73, -0,06, 0,5, -0,1, 1,19, -0,01, 0), (0,306, 0,7, -0,12, 0,52, 0,07, 1,23, -0,02, 0), (0,308, 0,67, -0,18, 0,53, 0,24, 1,24, -0,03, 0), (0,31, 0,62, -0,23, 0,55, 0,41, 1,23, -0,03, 0), (0,313, 0,58, -0,27, 0,57, 0,58, 1,2, -0,02, 0), (0,315, 0,52, -0,31, 0,58, 0,75, 1,15, 0, 0), (0,317, 0,47, -0,33, 0,59, 0,91, 1,08, 0,03, 0), (0,319, 0,41, -0,36, 0,6, 1,06, 0,99, 0,06, 0), (0,321, 0,35, -0,37, 0,61, 1,19, 0,88, 0,11, 0), (0,323, 0,3, -0,37, 0,62, 1,31, 0,76, 0,17, 0), (0,325, 0,24, -0,37, 0,62, 1,41, 0,62, 0,23, 0), (0,327, 0,18, -0,36, 0,62, 1,49, 0,47, 0,3, 0), (0,329, 0,13, -0,35, 0,61, 1,55, 0,32, 0,38, 0), (0,331, 0,09, -0,33, 0,6, 1,59, 0,16, 0,47, 0), (0,333, 0,04, -0,3, 0,59, 1,6, 0, 0,56, 0), (0,335, 0,02, -0,28, 0,6, 1,6, -0,1, 0,57, 0), (0,34, -0,01, -0,24, 0,6, 1,57, -0,29, 0,59, 0), (0,344, -0,04, -0,2, 0,6, 1,52, -0,47, 0,62, 0), (0,348, -0,07, -0,16, 0,59, 1,44, -0,65, 0,64, 0), (0,352, -0,08, -0,11, 0,59, 1,34, -0,81, 0,66, 0), (0,356, -0,09, -0,06, 0,59, 1,21, -0,96, 0,67, 0), (0,36, -0,09, -0,02, 0,58, 1,07, -1,08, 0,68, 0), (0,365, -0,09, 0,03, 0,58, 0,92, -1,19, 0,68, 0), (0,369, -0,08, 0,06, 0,58, 0,8, -1,25, 0,68, 0), (0,377, -0,08, 0,08, 0,58, 0,68, -1,3, 0,69, 0), (0,383, -0,07, 0,1, 0,58, 0,58, -1,33, 0,68, 0), (0,39, -0,07, 0,12, 0,58, 0,48, -1,36, 0,68, 0), (0,398, -0,06, 0,15, 0,58, 0,35, -1,38, 0,67, 0), (0,415, -0,05, 0,17, 0,58, 0,25, -1,39, 0,66, 0), (0,435, -0,05, 0,18, 0,58, 0,15, -1,39, 0,66, 0), (0,494, -0,05, 0,2, 0,57, 0,05, -1,38, 0,63, 0), (0,604, -0,07, 0,17, 0,58, 0,15, -1,39, 0,62, 0), (0,667, -0,1, 0,15, 0,58, 0,25, -1,4, 0,64, 0), (0,721, -0,12, 0,12, 0,6, 0,35, -1,39, 0,64, 0), (0,783, -0,14, 0,1, 0,62, 0,45, -1,38, 0,62, 0), (0,862, -0,15, 0,07, 0,64, 0,54, -1,36, 0,58, 0), (0,99, -0,17, 0,04, 0,67, 0,61, -1,33, 0,51, 0), (1,033, -0,18, 0,02, 0,69, 0,68, -1,29, 0,45, 0), (1,056, -0,19, -0,01, 0,71, 0,75, -1,24, 0,39, 0), (1,075, -0,2, -0,04, 0,73, 0,83, -1,18, 0,33, 0), (1,09, -0,21, -0,08, 0,74, 0,9, -1,12, 0,28, 0), (1,104, -0,21, -0,11, 0,75, 0,96, -1,04, 0,23, 0), (1,117, -0,21, -0,15, 0,76, 1,02, -0,96, 0,18, 0), (1,129, -0,21, -0,19, 0,76, 1,08, -0,87, 0,15, 0), (1,142, -0,21, -0,22, 0,76, 1,12, -0,78, 0,12, 0), (1,156, -0,21, -0,25, 0,76, 1,16, -0,69, 0,1, 0), (1,169, -0,2, -0,28, 0,76, 1,2, -0,59, 0,08, 0), (1,177, -0,2, -0,33, 0,75, 1,22, -0,47, 0,08, 0), (1,185, -0,2, -0,37, 0,74, 1,24, -0,35, 0,08, 0), (1,194, -0,19, -0,42, 0,73, 1,25, -0,23, 0,1, 0), (1,202, -0,18, -0,46, 0,72, 1,24, -0,13, 0,11, 0), (1,215, -0,17, -0,49, 0,72, 1,22, -0,03, 0,11, 0), (1,227, -0,16, -0,52, 0,71, 1,18, 0,07, 0,11, 0), (1,244, -0,14, -0,55, 0,71, 1,14, 0,17, 0,11, 0), (1,258, -0,12, -0,58, 0,7, 1,09, 0,26, 0,12, 0), (1,277, -0,11, -0,6, 0,68, 1,04, 0,35, 0,14, 0), (1,296, -0,1, -0,63, 0,65, 0,98, 0,43, 0,18, 0), (1,323, -0,1, -0,65, 0,61, 0,92, 0,5, 0,23, 0), (1,356, -0,11, -0,66, 0,56, 0,86, 0,56, 0,29, 0), (1,398, -0,13, -0,67, 0,49, 0,81, 0,6, 0,37, 0), (1,448, -0,15, -0,67, 0,41, 0,76, 0,63, 0,46, 0), (1,546, -0,17, -0,65, 0,33, 0,7, 0,65, 0,54, 0); biss nein; leib (0, 0, -0,25, -0,02, -0,05, 0,27, 0,2), (-0,02, -0,05, 0,27, 0,03, 0, 0,33, 0,2), (0,03, 0, 0,33, 0,05, 0,03, 0,38, 0,2), (0,05, 0,03, 0,38, 0,12, 0,07, 0,41, 0,2), (0,12, 0,07, 0,41, 0,22, 0,13, 0,46, 0,11), (0,22, 0,13, 0,46, 0,26, 0,16, 0,47, 0,11), (-0,02, -0,05, 0,27, -0,05, 0,01, 0,27, 0,11), (-0,02, -0,05, 0,27, 0,03, -0,1, 0,29, 0,11); s 1,58; spitze (0,04, -0,3, 0,59, 1,6, 0, 0,56, 0), (1,6, 0, 0,55, 1,6, 0, 0,55, 0); t 0,33; winkel 43,1 |  | bahn (0, -0,58, 0,19, 0,32, 0,27, -1,11, 0,62, 0), (0,04, -0,59, 0,19, 0,33, 0,19, -1,14, 0,69, 0), (0,063, -0,6, 0,18, 0,33, 0,13, -1,15, 0,78, 0), (0,081, -0,62, 0,16, 0,33, 0,1, -1,14, 0,88, 0), (0,1, -0,64, 0,13, 0,34, 0,09, -1,12, 0,99, 0), (0,121, -0,69, 0,1, 0,38, 0,12, -1,07, 1,08, 0), (0,148, -0,75, 0,08, 0,46, 0,17, -1,02, 1,13, 0), (0,175, -0,79, 0,1, 0,55, 0,21, -0,99, 1,13, 0), (0,213, -0,8, 0,12, 0,59, 0,2, -0,93, 1,22, 0), (0,231, -0,8, 0,13, 0,59, 0,17, -0,89, 1,31, 0), (0,246, -0,78, 0,15, 0,56, 0,11, -0,85, 1,41, 0), (0,258, -0,76, 0,17, 0,54, 0,05, -0,79, 1,5, 0), (0,269, -0,75, 0,18, 0,51, -0,01, -0,74, 1,57, 0), (0,277, -0,72, 0,19, 0,49, -0,07, -0,67, 1,65, 0), (0,285, -0,7, 0,19, 0,46, -0,13, -0,6, 1,71, 0), (0,294, -0,67, 0,18, 0,44, -0,17, -0,51, 1,77, 0), (0,302, -0,65, 0,17, 0,42, -0,22, -0,41, 1,82, 0), (0,308, -0,63, 0,14, 0,4, -0,23, -0,32, 1,87, 0), (0,315, -0,61, 0,11, 0,39, -0,24, -0,22, 1,9, 0), (0,321, -0,6, 0,07, 0,39, -0,23, -0,11, 1,92, 0), (0,327, -0,58, 0,04, 0,39, -0,2, 0, 1,93, 0), (0,333, -0,58, 0,01, 0,4, -0,16, 0,12, 1,92, 0), (0,34, -0,56, -0,13, 0,41, -0,16, 0,11, 1,92, 0), (0,346, -0,51, -0,25, 0,41, -0,19, 0,09, 1,92, 0), (0,352, -0,42, -0,35, 0,41, -0,22, 0,04, 1,92, 0), (0,358, -0,32, -0,43, 0,39, -0,25, -0,03, 1,92, 0), (0,365, -0,2, -0,48, 0,37, -0,26, -0,14, 1,91, 0), (0,369, -0,13, -0,48, 0,34, -0,23, -0,26, 1,91, 0), (0,373, -0,07, -0,46, 0,31, -0,15, -0,41, 1,89, 0), (0,377, -0,03, -0,44, 0,28, -0,03, -0,55, 1,86, 0), (0,381, 0,01, -0,4, 0,26, 0,11, -0,66, 1,82, 0), (0,385, 0,04, -0,37, 0,23, 0,27, -0,74, 1,76, 0), (0,39, 0,06, -0,33, 0,22, 0,44, -0,79, 1,69, 0), (0,394, 0,08, -0,3, 0,2, 0,61, -0,8, 1,61, 0), (0,396, 0,09, -0,28, 0,19, 0,7, -0,79, 1,56, 0), (0,398, 0,09, -0,26, 0,19, 0,79, -0,77, 1,52, 0), (0,402, 0,09, -0,23, 0,18, 0,95, -0,72, 1,42, 0), (0,406, 0,07, -0,21, 0,18, 1,09, -0,64, 1,32, 0), (0,408, 0,06, -0,21, 0,19, 1,16, -0,59, 1,26, 0), (0,412, 0,05, -0,2, 0,19, 1,27, -0,48, 1,15, 0), (0,417, 0,04, -0,19, 0,2, 1,37, -0,34, 1,05, 0), (0,419, 0,03, -0,19, 0,21, 1,4, -0,26, 0,99, 0), (0,423, 0,03, -0,2, 0,22, 1,46, -0,09, 0,89, 0), (0,425, 0,03, -0,2, 0,22, 1,47, 0, 0,84, 0), (0,429, 0,03, -0,21, 0,23, 1,47, 0,18, 0,75, 0), (0,433, 0,04, -0,23, 0,24, 1,44, 0,37, 0,67, 0), (0,438, 0,04, -0,24, 0,25, 1,41, 0,48, 0,58, 0), (0,442, 0,05, -0,25, 0,27, 1,37, 0,6, 0,5, 0), (0,446, 0,06, -0,26, 0,28, 1,31, 0,71, 0,42, 0), (0,45, 0,07, -0,27, 0,29, 1,23, 0,81, 0,34, 0), (0,454, 0,09, -0,28, 0,3, 1,14, 0,91, 0,27, 0), (0,458, 0,11, -0,29, 0,3, 1,03, 1, 0,21, 0), (0,462, 0,14, -0,29, 0,31, 0,92, 1,08, 0,16, 0), (0,467, 0,16, -0,3, 0,31, 0,79, 1,14, 0,11, 0), (0,471, 0,18, -0,3, 0,3, 0,7, 1,19, 0,1, 0), (0,475, 0,2, -0,29, 0,29, 0,6, 1,23, 0,1, 0), (0,479, 0,22, -0,29, 0,27, 0,5, 1,26, 0,1, 0), (0,483, 0,23, -0,29, 0,26, 0,4, 1,28, 0,11, 0), (0,49, 0,26, -0,28, 0,24, 0,26, 1,3, 0,12, 0), (0,494, 0,27, -0,27, 0,22, 0,16, 1,31, 0,14, 0), (0,5, 0,28, -0,26, 0,19, 0,03, 1,31, 0,16, 0), (0,671, 0,27, -0,24, 0,23, 0,12, 1,33, 0,11, 0), (0,721, 0,26, -0,25, 0,25, 0,22, 1,33, 0,09, 0), (0,754, 0,25, -0,26, 0,27, 0,32, 1,31, 0,09, 0), (0,773, 0,23, -0,27, 0,28, 0,43, 1,29, 0,09, 0), (0,785, 0,21, -0,27, 0,3, 0,54, 1,27, 0,09, 0), (0,798, 0,19, -0,27, 0,31, 0,65, 1,23, 0,1, 0), (0,806, 0,16, -0,26, 0,32, 0,77, 1,18, 0,12, 0), (0,813, 0,14, -0,26, 0,33, 0,87, 1,14, 0,14, 0), (0,819, 0,12, -0,25, 0,34, 0,96, 1,08, 0,17, 0), (0,825, 0,1, -0,24, 0,35, 1,05, 1,02, 0,2, 0), (0,831, 0,08, -0,23, 0,35, 1,13, 0,95, 0,23, 0), (0,838, 0,08, -0,22, 0,33, 1,21, 0,88, 0,34, 0), (0,842, 0,08, -0,22, 0,3, 1,25, 0,83, 0,44, 0), (0,846, 0,09, -0,22, 0,28, 1,28, 0,78, 0,53, 0), (0,85, 0,1, -0,23, 0,25, 1,3, 0,74, 0,63, 0), (0,854, 0,11, -0,23, 0,23, 1,3, 0,69, 0,73, 0), (0,858, 0,13, -0,23, 0,21, 1,3, 0,64, 0,82, 0), (0,862, 0,14, -0,24, 0,19, 1,28, 0,6, 0,91, 0), (0,867, 0,17, -0,25, 0,18, 1,26, 0,56, 1, 0), (0,877, 0,2, -0,3, 0,18, 1,19, 0,54, 1,1, 0), (0,89, 0,24, -0,37, 0,2, 1,11, 0,53, 1,18, 0), (0,902, 0,27, -0,44, 0,24, 1,02, 0,56, 1,22, 0), (0,917, 0,26, -0,52, 0,31, 0,98, 0,61, 1,15, 0), (0,931, 0,25, -0,6, 0,38, 0,95, 0,65, 1,06, 0), (0,944, 0,22, -0,64, 0,42, 0,95, 0,67, 0,95, 0), (0,956, 0,2, -0,68, 0,46, 0,93, 0,67, 0,84, 0), (0,969, 0,17, -0,71, 0,49, 0,91, 0,67, 0,74, 0), (0,985, 0,11, -0,73, 0,49, 0,91, 0,63, 0,64, 0), (1,008, 0, -0,74, 0,46, 0,92, 0,55, 0,57, 0), (1,021, -0,08, -0,73, 0,44, 0,96, 0,46, 0,55, 0), (1,035, -0,18, -0,7, 0,42, 0,99, 0,35, 0,53, 0), (1,048, -0,26, -0,67, 0,41, 1,02, 0,25, 0,53, 0), (1,06, -0,34, -0,63, 0,39, 1,04, 0,15, 0,52, 0), (1,073, -0,41, -0,58, 0,38, 1,04, 0,04, 0,52, 0), (1,083, -0,46, -0,53, 0,38, 1,04, -0,06, 0,52, 0), (1,094, -0,51, -0,49, 0,38, 1,03, -0,16, 0,52, 0), (1,104, -0,55, -0,43, 0,38, 1,02, -0,26, 0,52, 0), (1,117, -0,59, -0,37, 0,38, 0,99, -0,37, 0,52, 0), (1,127, -0,62, -0,31, 0,38, 0,95, -0,47, 0,53, 0), (1,14, -0,65, -0,25, 0,38, 0,9, -0,58, 0,53, 0), (1,15, -0,66, -0,2, 0,38, 0,84, -0,66, 0,54, 0), (1,163, -0,67, -0,13, 0,38, 0,77, -0,75, 0,55, 0), (1,177, -0,68, -0,08, 0,38, 0,7, -0,83, 0,56, 0), (1,194, -0,68, -0,02, 0,38, 0,62, -0,9, 0,57, 0), (1,215, -0,67, 0,03, 0,37, 0,54, -0,96, 0,59, 0), (1,24, -0,66, 0,08, 0,37, 0,46, -1,02, 0,6, 0), (1,273, -0,64, 0,13, 0,36, 0,37, -1,06, 0,62, 0), (1,344, -0,61, 0,18, 0,34, 0,27, -1,1, 0,63, 0); biss nein; leib (0, 0, -0,25, -0,05, -0,02, 0,3, 0,2), (-0,05, -0,02, 0,3, -0,03, -0,01, 0,39, 0,2), (-0,03, -0,01, 0,39, -0,02, 0, 0,45, 0,2), (-0,02, 0, 0,45, 0,03, 0,01, 0,52, 0,2), (0,03, 0,01, 0,52, 0,11, 0,04, 0,62, 0,11), (0,11, 0,04, 0,62, 0,14, 0,05, 0,65, 0,11), (-0,05, -0,02, 0,3, -0,07, 0,04, 0,31, 0,11), (-0,05, -0,02, 0,3, -0,02, -0,08, 0,32, 0,11); s 1,54; spitze (0,03, -0,2, 0,22, 1,47, 0, 0,84, 0); t 0,43; winkel -7,4 |  |  |  |  |  |  |  |  |  |  |
| Kobold:schild |  |  | bahn (0, -0,2, -0,65, 0,18, 0,69, 0,63, 0,48, 0), (0,008, -0,09, -0,68, 0,18, 0,65, 0,69, 0,47, 0), (0,017, 0,02, -0,7, 0,18, 0,6, 0,75, 0,47, 0), (0,025, 0,14, -0,69, 0,17, 0,54, 0,81, 0,48, 0), (0,033, 0,25, -0,66, 0,16, 0,47, 0,87, 0,51, 0), (0,038, 0,37, -0,63, 0,17, 0,36, 0,92, 0,49, 0), (0,042, 0,49, -0,58, 0,18, 0,24, 0,96, 0,48, 0), (0,046, 0,6, -0,5, 0,19, 0,11, 0,98, 0,47, 0), (0,05, 0,69, -0,41, 0,2, -0,02, 0,98, 0,47, 0), (0,054, 0,76, -0,3, 0,2, -0,16, 0,96, 0,47, 0), (0,058, 0,81, -0,17, 0,2, -0,29, 0,93, 0,48, 0), (0,063, 0,84, -0,04, 0,19, -0,42, 0,87, 0,5, 0), (0,067, 0,85, 0,1, 0,19, -0,54, 0,79, 0,52, 0), (0,071, 0,83, 0,24, 0,19, -0,65, 0,69, 0,53, 0), (0,075, 0,79, 0,37, 0,18, -0,74, 0,57, 0,54, 0), (0,079, 0,72, 0,49, 0,18, -0,81, 0,44, 0,56, 0), (0,083, 0,64, 0,6, 0,17, -0,86, 0,29, 0,58, 0), (0,087, 0,54, 0,7, 0,17, -0,88, 0,14, 0,6, 0), (0,092, 0,42, 0,78, 0,17, -0,88, -0,01, 0,63, 0), (0,096, 0,29, 0,83, 0,18, -0,84, -0,16, 0,66, 0), (0,1, 0,16, 0,87, 0,18, -0,78, -0,3, 0,69, 0), (0,104, 0,06, 0,88, 0,18, -0,73, -0,39, 0,7, 0), (0,108, -0,03, 0,88, 0,18, -0,67, -0,47, 0,71, 0), (0,115, -0,17, 0,86, 0,18, -0,56, -0,58, 0,73, 0), (0,119, -0,26, 0,83, 0,19, -0,48, -0,64, 0,74, 0), (0,125, -0,38, 0,78, 0,2, -0,34, -0,7, 0,76, 0), (0,131, -0,49, 0,71, 0,21, -0,2, -0,75, 0,77, 0), (0,142, -0,58, 0,64, 0,19, -0,1, -0,75, 0,79, 0), (0,154, -0,64, 0,56, 0,15, -0,03, -0,74, 0,81, 0), (0,167, -0,7, 0,47, 0,11, 0,04, -0,72, 0,84, 0), (0,194, -0,72, 0,41, 0,12, 0,1, -0,68, 0,91, 0), (0,219, -0,67, 0,48, 0,11, 0,01, -0,72, 0,89, 0), (0,235, -0,61, 0,55, 0,11, -0,09, -0,75, 0,85, 0), (0,246, -0,53, 0,62, 0,12, -0,18, -0,77, 0,8, 0), (0,256, -0,44, 0,68, 0,14, -0,28, -0,77, 0,75, 0), (0,267, -0,35, 0,74, 0,17, -0,38, -0,75, 0,7, 0), (0,273, -0,26, 0,78, 0,19, -0,49, -0,72, 0,67, 0), (0,279, -0,17, 0,8, 0,21, -0,59, -0,66, 0,63, 0), (0,285, -0,07, 0,82, 0,24, -0,68, -0,6, 0,59, 0), (0,292, 0,02, 0,83, 0,27, -0,76, -0,52, 0,55, 0), (0,298, 0,12, 0,82, 0,3, -0,83, -0,43, 0,51, 0), (0,302, 0,2, 0,81, 0,32, -0,9, -0,33, 0,48, 0), (0,306, 0,3, 0,78, 0,34, -0,96, -0,18, 0,44, 0), (0,31, 0,39, 0,74, 0,36, -1, -0,02, 0,4, 0), (0,315, 0,48, 0,69, 0,39, -1,01, 0,15, 0,36, 0), (0,319, 0,55, 0,63, 0,42, -1, 0,32, 0,32, 0), (0,323, 0,62, 0,57, 0,45, -0,96, 0,49, 0,29, 0), (0,327, 0,67, 0,49, 0,48, -0,89, 0,65, 0,26, 0), (0,331, 0,71, 0,41, 0,52, -0,8, 0,79, 0,24, 0), (0,335, 0,75, 0,31, 0,53, -0,65, 0,98, 0,22, 0), (0,338, 0,77, 0,25, 0,53, -0,54, 1,08, 0,21, 0), (0,34, 0,79, 0,18, 0,52, -0,41, 1,17, 0,19, 0), (0,342, 0,79, 0,11, 0,53, -0,27, 1,24, 0,18, 0), (0,344, 0,79, 0,05, 0,53, -0,12, 1,29, 0,16, 0), (0,346, 0,78, -0,02, 0,54, 0,04, 1,33, 0,15, 0), (0,348, 0,76, -0,08, 0,54, 0,2, 1,35, 0,14, 0), (0,35, 0,73, -0,13, 0,55, 0,37, 1,35, 0,13, 0), (0,352, 0,7, -0,19, 0,56, 0,54, 1,33, 0,13, 0), (0,354, 0,66, -0,24, 0,57, 0,7, 1,29, 0,14, 0), (0,356, 0,62, -0,28, 0,58, 0,86, 1,22, 0,15, 0), (0,358, 0,58, -0,32, 0,59, 1,02, 1,14, 0,16, 0), (0,36, 0,53, -0,35, 0,6, 1,16, 1,04, 0,19, 0), (0,363, 0,47, -0,37, 0,61, 1,29, 0,93, 0,22, 0), (0,365, 0,42, -0,39, 0,61, 1,41, 0,8, 0,26, 0), (0,367, 0,37, -0,4, 0,62, 1,51, 0,65, 0,3, 0), (0,369, 0,33, -0,4, 0,63, 1,56, 0,55, 0,31, 0), (0,371, 0,3, -0,4, 0,63, 1,6, 0,44, 0,32, 0), (0,373, 0,27, -0,4, 0,64, 1,64, 0,33, 0,33, 0), (0,375, 0,23, -0,39, 0,64, 1,66, 0,22, 0,34, 0), (0,377, 0,2, -0,39, 0,65, 1,68, 0,11, 0,36, 0), (0,379, 0,17, -0,38, 0,65, 1,69, -0,01, 0,37, 0), (0,381, 0,14, -0,36, 0,66, 1,69, -0,12, 0,39, 0), (0,383, 0,12, -0,35, 0,66, 1,68, -0,24, 0,41, 0), (0,385, 0,09, -0,33, 0,66, 1,66, -0,35, 0,44, 0), (0,388, 0,06, -0,32, 0,67, 1,63, -0,46, 0,46, 0), (0,39, 0,04, -0,3, 0,67, 1,59, -0,57, 0,48, 0), (0,392, 0,02, -0,28, 0,67, 1,55, -0,68, 0,51, 0), (0,394, 0, -0,25, 0,67, 1,49, -0,78, 0,53, 0), (0,396, -0,01, -0,23, 0,67, 1,43, -0,87, 0,56, 0), (0,398, -0,03, -0,21, 0,66, 1,36, -0,97, 0,58, 0), (0,4, -0,04, -0,18, 0,66, 1,28, -1,05, 0,61, 0), (0,404, -0,05, -0,16, 0,66, 1,2, -1,13, 0,62, 0), (0,408, -0,06, -0,14, 0,66, 1,11, -1,2, 0,63, 0), (0,412, -0,07, -0,11, 0,66, 1,02, -1,27, 0,64, 0), (0,417, -0,08, -0,09, 0,66, 0,92, -1,32, 0,65, 0), (0,421, -0,08, -0,06, 0,66, 0,81, -1,37, 0,65, 0), (0,425, -0,08, -0,04, 0,66, 0,71, -1,41, 0,65, 0), (0,429, -0,08, -0,02, 0,66, 0,6, -1,45, 0,66, 0), (0,433, -0,08, 0, 0,66, 0,49, -1,47, 0,65, 0), (0,448, -0,09, 0,02, 0,66, 0,39, -1,49, 0,68, 0), (0,46, -0,09, 0,04, 0,65, 0,29, -1,5, 0,7, 0), (0,483, -0,09, 0,06, 0,64, 0,19, -1,5, 0,73, 0), (0,529, -0,1, 0,07, 0,64, 0,09, -1,5, 0,74, 0), (0,656, -0,12, 0,05, 0,67, 0,17, -1,51, 0,68, 0), (0,717, -0,14, 0,02, 0,69, 0,27, -1,51, 0,66, 0), (0,773, -0,16, -0,01, 0,72, 0,37, -1,5, 0,65, 0), (0,829, -0,17, -0,04, 0,75, 0,47, -1,48, 0,63, 0), (0,898, -0,17, -0,07, 0,77, 0,56, -1,46, 0,59, 0), (0,998, -0,18, -0,1, 0,79, 0,65, -1,43, 0,54, 0), (1,117, -0,18, -0,13, 0,81, 0,71, -1,39, 0,47, 0), (1,167, -0,2, -0,16, 0,81, 0,78, -1,34, 0,41, 0), (1,19, -0,2, -0,19, 0,8, 0,85, -1,29, 0,34, 0), (1,208, -0,2, -0,22, 0,8, 0,92, -1,22, 0,28, 0), (1,221, -0,2, -0,25, 0,79, 0,98, -1,15, 0,23, 0), (1,235, -0,2, -0,29, 0,78, 1,04, -1,07, 0,19, 0), (1,248, -0,19, -0,32, 0,77, 1,1, -0,99, 0,15, 0), (1,263, -0,19, -0,35, 0,75, 1,16, -0,89, 0,12, 0), (1,275, -0,19, -0,38, 0,73, 1,21, -0,8, 0,09, 0), (1,288, -0,18, -0,42, 0,71, 1,25, -0,69, 0,08, 0), (1,3, -0,17, -0,45, 0,69, 1,28, -0,58, 0,07, 0), (1,306, -0,17, -0,48, 0,67, 1,3, -0,48, 0,07, 0), (1,315, -0,16, -0,53, 0,65, 1,31, -0,36, 0,07, 0), (1,321, -0,14, -0,56, 0,64, 1,31, -0,26, 0,08, 0), (1,329, -0,13, -0,6, 0,61, 1,3, -0,14, 0,1, 0), (1,34, -0,11, -0,62, 0,59, 1,28, -0,04, 0,11, 0), (1,354, -0,1, -0,64, 0,59, 1,24, 0,05, 0,09, 0), (1,371, -0,08, -0,66, 0,58, 1,19, 0,15, 0,08, 0), (1,39, -0,07, -0,68, 0,56, 1,13, 0,24, 0,09, 0), (1,41, -0,05, -0,7, 0,54, 1,07, 0,33, 0,1, 0), (1,433, -0,05, -0,71, 0,51, 1,01, 0,41, 0,13, 0), (1,462, -0,05, -0,72, 0,48, 0,94, 0,48, 0,16, 0), (1,496, -0,06, -0,72, 0,43, 0,87, 0,54, 0,22, 0), (1,55, -0,1, -0,71, 0,35, 0,81, 0,58, 0,29, 0), (1,606, -0,14, -0,69, 0,27, 0,75, 0,61, 0,37, 0), (1,694, -0,19, -0,65, 0,19, 0,7, 0,63, 0,45, 0); biss nein; leib (0, 0, -0,27, -0,01, -0,05, 0,3, 0,2), (-0,01, -0,05, 0,3, 0,03, 0, 0,36, 0,2), (0,03, 0, 0,36, 0,05, 0,03, 0,42, 0,2), (0,05, 0,03, 0,42, 0,1, 0,08, 0,45, 0,2), (0,1, 0,08, 0,45, 0,19, 0,16, 0,51, 0,11), (0,19, 0,16, 0,51, 0,23, 0,19, 0,52, 0,11), (-0,01, -0,05, 0,3, -0,05, 0,01, 0,3, 0,11), (-0,01, -0,05, 0,3, 0,04, -0,09, 0,32, 0,11); s 1,79; spitze (0,23, -0,39, 0,64, 1,66, 0,22, 0,34, 0), (1,7, 0, 0,55, 1,7, 0, 0,55, 0); t 0,38; winkel 47,3 | bahn (0, -0,21, -0,13, 0,24, -0,33, 1,44, 0,42, 0), (0,004, -0,18, -0,1, 0,19, -0,37, 1,42, 0,6, 0), (0,008, -0,15, -0,06, 0,14, -0,41, 1,37, 0,77, 0), (0,013, -0,11, -0,02, 0,09, -0,46, 1,29, 0,92, 0), (0,017, -0,07, 0,04, 0,06, -0,51, 1,19, 1,06, 0), (0,021, -0,03, 0,1, 0,03, -0,57, 1,06, 1,17, 0), (0,025, 0,01, 0,17, 0,01, -0,63, 0,93, 1,25, 0), (0,029, 0,05, 0,24, 0,01, -0,69, 0,78, 1,3, 0), (0,033, 0,1, 0,31, 0,02, -0,75, 0,62, 1,32, 0), (0,038, 0,09, 0,35, 0,02, -0,77, 0,51, 1,34, 0), (0,042, 0,09, 0,39, 0,03, -0,78, 0,4, 1,36, 0), (0,046, 0,08, 0,43, 0,05, -0,79, 0,28, 1,36, 0), (0,05, 0,07, 0,47, 0,07, -0,79, 0,17, 1,36, 0), (0,054, 0,06, 0,51, 0,09, -0,79, 0,05, 1,34, 0), (0,058, 0,05, 0,55, 0,11, -0,78, -0,06, 1,32, 0), (0,063, 0,03, 0,58, 0,14, -0,76, -0,16, 1,29, 0), (0,067, 0,01, 0,62, 0,17, -0,74, -0,27, 1,25, 0), (0,073, -0,03, 0,64, 0,19, -0,68, -0,37, 1,22, 0), (0,079, -0,08, 0,66, 0,22, -0,62, -0,47, 1,19, 0), (0,085, -0,13, 0,68, 0,25, -0,55, -0,56, 1,15, 0), (0,092, -0,18, 0,69, 0,28, -0,47, -0,63, 1,1, 0), (0,098, -0,23, 0,69, 0,32, -0,39, -0,7, 1,05, 0), (0,106, -0,27, 0,69, 0,35, -0,31, -0,76, 0,99, 0), (0,117, -0,33, 0,69, 0,4, -0,22, -0,8, 0,92, 0), (0,125, -0,37, 0,68, 0,44, -0,15, -0,83, 0,85, 0), (0,135, -0,41, 0,67, 0,48, -0,08, -0,85, 0,78, 0), (0,154, -0,45, 0,66, 0,54, -0,04, -0,86, 0,67, 0), (0,169, -0,49, 0,62, 0,6, 0,03, -0,87, 0,58, 0), (0,173, -0,51, 0,57, 0,63, 0,12, -0,88, 0,53, 0), (0,177, -0,54, 0,5, 0,66, 0,21, -0,88, 0,48, 0), (0,181, -0,56, 0,44, 0,69, 0,3, -0,87, 0,43, 0), (0,188, -0,57, 0,34, 0,73, 0,42, -0,84, 0,35, 0), (0,194, -0,57, 0,23, 0,76, 0,54, -0,79, 0,27, 0), (0,198, -0,57, 0,16, 0,77, 0,62, -0,74, 0,22, 0), (0,204, -0,54, 0,26, 0,78, 0,44, -0,85, 0,21, 0), (0,206, -0,51, 0,32, 0,78, 0,33, -0,9, 0,22, 0), (0,208, -0,48, 0,38, 0,78, 0,2, -0,93, 0,23, 0), (0,21, -0,44, 0,44, 0,78, 0,08, -0,95, 0,24, 0), (0,213, -0,4, 0,5, 0,77, -0,05, -0,96, 0,25, 0), (0,215, -0,35, 0,54, 0,77, -0,18, -0,94, 0,26, 0), (0,217, -0,29, 0,59, 0,77, -0,3, -0,91, 0,26, 0), (0,219, -0,23, 0,62, 0,77, -0,42, -0,87, 0,27, 0), (0,221, -0,17, 0,65, 0,76, -0,53, -0,81, 0,28, 0), (0,223, -0,1, 0,67, 0,76, -0,64, -0,74, 0,29, 0), (0,225, -0,03, 0,68, 0,76, -0,74, -0,66, 0,29, 0), (0,227, 0,04, 0,69, 0,75, -0,82, -0,56, 0,3, 0), (0,229, 0,11, 0,69, 0,75, -0,9, -0,45, 0,3, 0), (0,231, 0,18, 0,68, 0,75, -0,96, -0,34, 0,3, 0), (0,233, 0,25, 0,66, 0,75, -1, -0,21, 0,31, 0), (0,235, 0,34, 0,62, 0,74, -1,04, -0,04, 0,31, 0), (0,237, 0,42, 0,57, 0,74, -1,04, 0,14, 0,3, 0), (0,24, 0,49, 0,52, 0,74, -1,02, 0,32, 0,3, 0), (0,242, 0,56, 0,45, 0,74, -0,96, 0,49, 0,3, 0), (0,244, 0,62, 0,37, 0,73, -0,88, 0,65, 0,29, 0), (0,246, 0,66, 0,28, 0,73, -0,77, 0,8, 0,29, 0), (0,248, 0,69, 0,19, 0,73, -0,64, 0,93, 0,28, 0), (0,25, 0,71, 0,1, 0,73, -0,49, 1,03, 0,27, 0), (0,252, 0,71, 0,01, 0,73, -0,32, 1,12, 0,26, 0), (0,254, 0,7, -0,08, 0,73, -0,14, 1,17, 0,25, 0), (0,256, 0,68, -0,17, 0,73, 0,05, 1,19, 0,24, 0), (0,258, 0,65, -0,26, 0,74, 0,24, 1,19, 0,22, 0), (0,26, 0,6, -0,33, 0,74, 0,43, 1,15, 0,21, 0), (0,263, 0,55, -0,4, 0,74, 0,62, 1,08, 0,19, 0), (0,265, 0,48, -0,46, 0,74, 0,79, 0,98, 0,18, 0), (0,267, 0,42, -0,51, 0,75, 0,95, 0,86, 0,16, 0), (0,269, 0,36, -0,55, 0,75, 1,06, 0,74, 0,15, 0), (0,271, 0,3, -0,57, 0,76, 1,15, 0,61, 0,15, 0), (0,273, 0,23, -0,59, 0,77, 1,23, 0,47, 0,14, 0), (0,275, 0,17, -0,6, 0,77, 1,29, 0,32, 0,14, 0), (0,277, 0,11, -0,61, 0,78, 1,33, 0,17, 0,14, 0), (0,279, 0,05, -0,6, 0,78, 1,36, 0, 0,13, 0), (0,281, -0,01, -0,6, 0,79, 1,36, -0,16, 0,13, 0), (0,283, -0,07, -0,58, 0,79, 1,34, -0,33, 0,13, 0), (0,285, -0,13, -0,56, 0,8, 1,31, -0,49, 0,13, 0), (0,288, -0,18, -0,53, 0,8, 1,25, -0,65, 0,13, 0), (0,29, -0,22, -0,5, 0,81, 1,18, -0,8, 0,13, 0), (0,292, -0,26, -0,46, 0,81, 1,09, -0,94, 0,13, 0), (0,294, -0,3, -0,42, 0,81, 0,98, -1,07, 0,14, 0), (0,296, -0,33, -0,38, 0,82, 0,85, -1,19, 0,14, 0), (0,298, -0,35, -0,34, 0,82, 0,71, -1,29, 0,14, 0), (0,3, -0,37, -0,29, 0,83, 0,56, -1,38, 0,15, 0), (0,304, -0,39, -0,25, 0,83, 0,41, -1,44, 0,16, 0), (0,308, -0,41, -0,21, 0,83, 0,25, -1,48, 0,17, 0), (0,313, -0,42, -0,16, 0,83, 0,09, -1,51, 0,17, 0), (0,317, -0,42, -0,12, 0,84, -0,07, -1,52, 0,18, 0), (0,321, -0,42, -0,07, 0,84, -0,24, -1,51, 0,19, 0), (0,325, -0,41, -0,03, 0,84, -0,4, -1,48, 0,2, 0), (0,329, -0,4, 0,01, 0,85, -0,56, -1,43, 0,21, 0), (0,333, -0,39, 0,05, 0,85, -0,71, -1,37, 0,22, 0), (0,344, -0,38, 0,07, 0,85, -0,8, -1,32, 0,22, 0), (0,354, -0,38, 0,1, 0,85, -0,89, -1,26, 0,22, 0), (0,365, -0,37, 0,12, 0,86, -0,98, -1,2, 0,22, 0), (0,379, -0,35, 0,14, 0,86, -1,06, -1,12, 0,22, 0), (0,394, -0,34, 0,17, 0,86, -1,14, -1,04, 0,22, 0), (0,408, -0,32, 0,19, 0,86, -1,2, -0,95, 0,21, 0), (0,423, -0,3, 0,22, 0,86, -1,26, -0,86, 0,2, 0), (0,438, -0,28, 0,24, 0,86, -1,31, -0,77, 0,2, 0), (0,452, -0,26, 0,26, 0,86, -1,35, -0,67, 0,19, 0); biss nein; leib (0, 0, -0,27, 0, -0,01, 0,33, 0,2), (0, -0,01, 0,33, 0,02, -0,01, 0,42, 0,2), (0,02, -0,01, 0,42, 0,02, -0,01, 0,48, 0,2), (0,02, -0,01, 0,48, 0,04, 0, 0,56, 0,2), (0,04, 0, 0,56, 0,06, 0, 0,69, 0,11), (0,06, 0, 0,69, 0,1, 0,01, 0,73, 0,11), (0, -0,01, 0,33, -0,02, 0,05, 0,35, 0,11), (0, -0,01, 0,33, 0,02, -0,07, 0,35, 0,11); s 0,46; spitze (0,05, -0,6, 0,78, 1,36, 0, 0,13, 0); t 0,28; winkel 7,7 |  |  |  |  |  |  |  |  |  |  |  |
| held:FIGHTER:longsword |  |  | bahn (0, 0,34, -0,25, 1,14, 0,6, -0,76, 1,63, 0,03), (0,031, 0,33, -0,31, 1,18, 0,56, -0,86, 1,64, 0,03), (0,05, 0,31, -0,36, 1,23, 0,51, -0,95, 1,66, 0,03), (0,071, 0,27, -0,4, 1,29, 0,44, -1,02, 1,7, 0,03), (0,094, 0,23, -0,42, 1,34, 0,34, -1,05, 1,73, 0,03), (0,106, 0,2, -0,42, 1,37, 0,26, -1,04, 1,79, 0,03), (0,115, 0,18, -0,41, 1,39, 0,17, -1,01, 1,85, 0,03), (0,123, 0,15, -0,4, 1,41, 0,08, -0,98, 1,9, 0,03), (0,131, 0,12, -0,39, 1,43, -0,03, -0,94, 1,93, 0,03), (0,14, 0,09, -0,38, 1,45, -0,14, -0,89, 1,96, 0,03), (0,148, 0,06, -0,37, 1,46, -0,25, -0,83, 1,97, 0,03), (0,156, 0,03, -0,35, 1,47, -0,36, -0,77, 1,96, 0,03), (0,165, 0, -0,33, 1,48, -0,47, -0,7, 1,95, 0,03), (0,215, 0,03, -0,32, 1,48, -0,37, -0,72, 1,98, 0,03), (0,223, 0,06, -0,32, 1,48, -0,26, -0,75, 2,01, 0,03), (0,231, 0,1, -0,31, 1,48, -0,16, -0,76, 2,03, 0,03), (0,237, 0,13, -0,31, 1,48, -0,05, -0,78, 2,03, 0,03), (0,244, 0,17, -0,3, 1,47, 0,08, -0,8, 2,04, 0,03), (0,25, 0,2, -0,3, 1,47, 0,21, -0,8, 2,03, 0,03), (0,256, 0,24, -0,29, 1,46, 0,33, -0,79, 2,02, 0,03), (0,263, 0,27, -0,27, 1,46, 0,45, -0,77, 2, 0,03), (0,269, 0,3, -0,26, 1,46, 0,55, -0,76, 1,97, 0,03), (0,277, 0,32, -0,25, 1,49, 0,64, -0,79, 1,9, 0,03), (0,283, 0,34, -0,24, 1,51, 0,73, -0,79, 1,84, 0,03), (0,29, 0,35, -0,24, 1,52, 0,81, -0,78, 1,78, 0,03), (0,296, 0,37, -0,24, 1,53, 0,9, -0,74, 1,71, 0,03), (0,302, 0,4, -0,24, 1,54, 1, -0,68, 1,63, 0,03), (0,306, 0,42, -0,25, 1,53, 1,08, -0,61, 1,55, 0,03), (0,31, 0,45, -0,25, 1,51, 1,15, -0,53, 1,48, 0,03), (0,315, 0,48, -0,25, 1,49, 1,2, -0,43, 1,41, 0,03), (0,319, 0,5, -0,24, 1,47, 1,24, -0,31, 1,34, 0,03), (0,323, 0,53, -0,22, 1,44, 1,27, -0,18, 1,29, 0,03), (0,327, 0,56, -0,19, 1,41, 1,27, -0,03, 1,25, 0,03), (0,331, 0,57, -0,15, 1,38, 1,26, 0,11, 1,22, 0,03), (0,335, 0,59, -0,12, 1,36, 1,25, 0,21, 1,18, 0,03), (0,344, 0,62, -0,06, 1,32, 1,25, 0,27, 1,05, 0,03), (0,35, 0,64, -0,03, 1,28, 1,24, 0,3, 0,95, 0,03), (0,356, 0,66, 0, 1,23, 1,22, 0,31, 0,84, 0,03), (0,363, 0,66, 0,02, 1,18, 1,2, 0,3, 0,73, 0,03), (0,469, 0,66, 0,02, 1,14, 1,18, 0,26, 0,64, 0,03), (0,481, 0,65, -0,02, 1,13, 1,19, 0,16, 0,63, 0,03), (0,494, 0,64, -0,05, 1,13, 1,18, 0,06, 0,62, 0,03), (0,504, 0,63, -0,08, 1,13, 1,17, -0,04, 0,61, 0,03), (0,513, 0,61, -0,12, 1,13, 1,15, -0,15, 0,6, 0,03), (0,521, 0,59, -0,15, 1,13, 1,11, -0,26, 0,6, 0,03), (0,529, 0,56, -0,18, 1,13, 1,07, -0,36, 0,6, 0,03), (0,538, 0,54, -0,21, 1,13, 1,02, -0,45, 0,61, 0,03), (0,548, 0,51, -0,24, 1,13, 0,96, -0,55, 0,62, 0,03), (0,556, 0,48, -0,25, 1,14, 0,9, -0,63, 0,63, 0,03), (0,567, 0,45, -0,28, 1,14, 0,82, -0,71, 0,66, 0,03), (0,588, 0,43, -0,28, 1,15, 0,77, -0,79, 0,71, 0,03), (0,606, 0,41, -0,28, 1,15, 0,73, -0,85, 0,78, 0,03), (0,623, 0,4, -0,27, 1,16, 0,7, -0,9, 0,87, 0,03), (0,642, 0,39, -0,26, 1,16, 0,68, -0,94, 0,97, 0,03), (0,658, 0,38, -0,26, 1,16, 0,66, -0,95, 1,08, 0,03), (0,675, 0,38, -0,25, 1,16, 0,65, -0,96, 1,18, 0,03), (0,69, 0,37, -0,25, 1,16, 0,64, -0,94, 1,28, 0,03), (0,708, 0,36, -0,25, 1,16, 0,63, -0,91, 1,38, 0,03), (0,729, 0,36, -0,24, 1,15, 0,62, -0,87, 1,48, 0,03), (0,756, 0,35, -0,24, 1,15, 0,61, -0,81, 1,57, 0,03); s 0,8 |  |  |  | bahn (0, -0,16, 0,23, 1,12, -0,42, 0,94, 1,17, 0,03), (0,046, -0,18, 0,28, 1,07, -0,47, 0,98, 1,09, 0,03), (0,077, -0,22, 0,31, 1,01, -0,55, 0,99, 1,01, 0,03), (0,104, -0,27, 0,33, 0,94, -0,62, 0,99, 0,93, 0,03), (0,125, -0,31, 0,32, 0,88, -0,68, 0,98, 0,85, 0,03), (0,146, -0,35, 0,31, 0,82, -0,73, 0,96, 0,76, 0,03), (0,163, -0,39, 0,27, 0,78, -0,76, 0,92, 0,67, 0,03), (0,181, -0,43, 0,22, 0,75, -0,79, 0,86, 0,58, 0,03), (0,198, -0,46, 0,17, 0,73, -0,81, 0,79, 0,49, 0,03), (0,215, -0,49, 0,11, 0,74, -0,83, 0,7, 0,43, 0,03), (0,229, -0,51, 0,05, 0,75, -0,84, 0,61, 0,37, 0,03), (0,244, -0,53, -0,01, 0,78, -0,87, 0,51, 0,35, 0,03), (0,258, -0,56, -0,06, 0,82, -0,92, 0,41, 0,34, 0,03), (0,271, -0,58, -0,1, 0,86, -0,97, 0,32, 0,37, 0,03), (0,281, -0,6, -0,13, 0,92, -1,03, 0,25, 0,42, 0,03), (0,292, -0,62, -0,15, 0,97, -1,09, 0,18, 0,49, 0,03), (0,302, -0,63, -0,18, 1,04, -1,14, 0,12, 0,56, 0,03), (0,31, -0,64, -0,19, 1,1, -1,19, 0,09, 0,66, 0,03), (0,319, -0,64, -0,2, 1,16, -1,23, 0,06, 0,76, 0,03), (0,327, -0,64, -0,21, 1,22, -1,25, 0,03, 0,86, 0,03), (0,335, -0,63, -0,21, 1,28, -1,28, 0,01, 0,96, 0,03), (0,344, -0,62, -0,21, 1,35, -1,29, 0,01, 1,08, 0,03), (0,352, -0,6, -0,2, 1,42, -1,29, 0,01, 1,19, 0,03), (0,36, -0,57, -0,18, 1,48, -1,28, 0,02, 1,3, 0,03), (0,369, -0,55, -0,17, 1,54, -1,26, 0,03, 1,41, 0,03), (0,377, -0,51, -0,15, 1,6, -1,23, 0,05, 1,51, 0,03), (0,388, -0,47, -0,12, 1,66, -1,19, 0,09, 1,62, 0,03), (0,398, -0,42, -0,09, 1,72, -1,14, 0,13, 1,72, 0,03), (0,41, -0,36, -0,04, 1,77, -1,08, 0,18, 1,8, 0,03), (0,423, -0,3, 0, 1,82, -1,01, 0,24, 1,86, 0,03), (0,44, -0,23, 0,07, 1,86, -0,94, 0,3, 1,9, 0,03), (0,462, -0,15, 0,14, 1,88, -0,88, 0,33, 1,9, 0,03), (0,492, -0,09, 0,19, 1,89, -0,84, 0,27, 1,83, 0,03), (0,51, -0,01, 0,14, 1,93, -0,76, 0,2, 1,88, 0,03), (0,521, 0,07, 0,07, 1,96, -0,68, 0,15, 1,94, 0,03), (0,531, 0,15, 0,01, 1,97, -0,6, 0,11, 1,99, 0,03), (0,535, 0,23, -0,04, 1,97, -0,51, 0,06, 2,03, 0,03), (0,54, 0,37, -0,11, 1,94, -0,36, 0, 2,1, 0,03), (0,544, 0,51, -0,16, 1,9, -0,19, -0,06, 2,16, 0,03), (0,548, 0,65, -0,19, 1,84, -0,01, -0,09, 2,2, 0,03), (0,55, 0,72, -0,2, 1,8, 0,09, -0,1, 2,21, 0,03), (0,552, 0,78, -0,2, 1,76, 0,19, -0,11, 2,21, 0,03), (0,554, 0,85, -0,2, 1,71, 0,29, -0,1, 2,21, 0,03), (0,556, 0,91, -0,19, 1,66, 0,39, -0,1, 2,2, 0,03), (0,558, 0,96, -0,17, 1,61, 0,49, -0,08, 2,19, 0,03), (0,56, 1,02, -0,16, 1,56, 0,59, -0,06, 2,17, 0,03), (0,565, 1,11, -0,11, 1,44, 0,77, 0, 2,11, 0,03), (0,567, 1,14, -0,08, 1,38, 0,86, 0,04, 2,07, 0,03), (0,573, 1,16, -0,1, 1,28, 0,93, 0, 1,99, 0,03), (0,579, 1,17, -0,11, 1,17, 1, -0,03, 1,9, 0,03), (0,585, 1,16, -0,12, 1,06, 1,07, -0,05, 1,8, 0,03), (0,592, 1,15, -0,13, 0,94, 1,12, -0,06, 1,69, 0,03), (0,598, 1,12, -0,12, 0,82, 1,17, -0,06, 1,57, 0,03), (0,602, 1,09, -0,13, 0,74, 1,25, -0,07, 1,47, 0,03), (0,606, 1,07, -0,14, 0,65, 1,39, -0,11, 1,33, 0,03), (0,61, 1,03, -0,15, 0,56, 1,49, -0,14, 1,16, 0,03), (0,613, 1,01, -0,15, 0,52, 1,53, -0,15, 1,06, 0,03), (0,615, 0,98, -0,15, 0,48, 1,56, -0,17, 0,96, 0,03), (0,617, 0,95, -0,16, 0,44, 1,58, -0,18, 0,85, 0,03), (0,619, 0,92, -0,16, 0,41, 1,59, -0,19, 0,74, 0,03), (0,621, 0,89, -0,16, 0,37, 1,59, -0,2, 0,63, 0,03), (0,623, 0,85, -0,16, 0,34, 1,58, -0,21, 0,52, 0,03), (0,625, 0,82, -0,16, 0,31, 1,56, -0,21, 0,41, 0,03), (0,627, 0,78, -0,16, 0,28, 1,53, -0,22, 0,29, 0,03), (0,629, 0,74, -0,16, 0,26, 1,49, -0,22, 0,18, 0,03), (0,631, 0,7, -0,16, 0,23, 1,43, -0,22, 0,08, 0,03), (0,633, 0,66, -0,16, 0,21, 1,37, -0,22, -0,02, 0,03), (0,654, 0,61, -0,15, 0,18, 1,31, -0,18, -0,09, 0,03), (0,735, 0,55, -0,16, 0,19, 1,23, -0,12, -0,13, 0,03), (0,952, 0,5, -0,23, 0,19, 1,18, -0,21, -0,14, 0,03), (1,342, 0,5, -0,32, 0,24, 1,15, -0,21, -0,11, 0,03), (1,41, 0,5, -0,35, 0,33, 1,11, -0,14, -0,05, 0,03), (1,465, 0,48, -0,38, 0,42, 1,03, -0,09, 0, 0,03), (1,513, 0,45, -0,42, 0,49, 0,95, -0,06, 0,06, 0,03), (1,558, 0,42, -0,44, 0,56, 0,88, -0,04, 0,13, 0,03), (1,606, 0,38, -0,47, 0,63, 0,83, -0,03, 0,22, 0,03), (1,65, 0,34, -0,49, 0,68, 0,82, -0,04, 0,32, 0,03), (1,698, 0,28, -0,51, 0,73, 0,8, -0,08, 0,42, 0,03), (1,748, 0,19, -0,51, 0,77, 0,78, -0,12, 0,51, 0,03), (1,8, 0,11, -0,48, 0,8, 0,75, -0,15, 0,61, 0,03), (1,852, 0,04, -0,43, 0,82, 0,74, -0,18, 0,71, 0,03), (1,904, -0,01, -0,36, 0,83, 0,72, -0,19, 0,81, 0,03), (1,967, -0,04, -0,3, 0,83, 0,7, -0,21, 0,91, 0,03), (2,115, -0,05, -0,27, 0,83, 0,68, -0,26, 1, 0,03); s 2,33 | bahn (0, -0,01, -0,48, 1,4, -0,12, -0,06, 2, 0), (0,033, -0,01, -0,49, 1,39, -0,1, -0,07, 2,01, 0), (0,067, 0,01, -0,5, 1,38, -0,1, -0,1, 2,01, 0), (0,1, 0,04, -0,51, 1,36, -0,08, -0,14, 2,01, 0), (0,133, 0,08, -0,53, 1,35, -0,07, -0,2, 2,01, 0), (0,167, 0,16, -0,56, 1,35, -0,12, -0,27, 1,99, 0), (0,2, 0,26, -0,57, 1,35, -0,2, -0,38, 1,91, 0), (0,233, 0,44, -0,57, 1,31, -0,12, -0,66, 1,8, 0), (0,267, 0,75, -0,45, 1,21, 0,45, -1,04, 1,58, 0), (0,3, 0,97, -0,12, 1,05, 1,32, -0,78, 1,14, 0), (0,333, 0,92, 0,22, 0,92, 1,63, 0, 0,83, 0), (0,367, 0,75, 0,43, 0,84, 1,34, 0,88, 0,92, 0), (0,4, 0,59, 0,51, 0,78, 0,35, 1,18, 1,02, 0), (0,433, 0,48, 0,52, 0,75, -0,22, 0,77, 0,85, 0), (0,467, 0,43, 0,48, 0,71, -0,32, 0,52, 0,75, 0), (0,5, 0,42, 0,42, 0,67, -0,33, 0,51, 0,72, 0), (0,533, 0,48, 0,35, 0,65, -0,22, 0,64, 0,65, 0), (0,567, 0,62, 0,23, 0,65, 0,17, 0,81, 0,51, 0), (0,6, 0,74, 0,01, 0,72, 0,83, 0,72, 0,48, 0), (0,633, 0,73, -0,21, 0,82, 1,3, 0,26, 0,68, 0), (0,667, 0,67, -0,36, 0,91, 1,41, -0,29, 1,03, 0), (0,7, 0,58, -0,48, 0,98, 1,13, -0,8, 1,39, 0), (0,733, 0,47, -0,57, 1,05, 0,68, -1,05, 1,58, 0), (0,767, 0,36, -0,6, 1,09, 0,36, -1,08, 1,67, 0), (0,8, 0,28, -0,6, 1,12, 0,16, -1,02, 1,74, 0), (0,833, 0,2, -0,59, 1,17, 0, -0,89, 1,83, 0), (0,867, 0,14, -0,57, 1,24, -0,11, -0,73, 1,93, 0), (0,9, 0,08, -0,55, 1,3, -0,16, -0,55, 2,01, 0), (0,933, 0,04, -0,52, 1,34, -0,19, -0,38, 2,04, 0), (0,967, 0,02, -0,5, 1,37, -0,2, -0,26, 2,05, 0), (1, 0, -0,49, 1,39, -0,19, -0,18, 2,04, 0), (1,033, -0,01, -0,48, 1,39, -0,16, -0,12, 2,04, 0); s 1,03 | bahn (0, -0,06, -0,48, 1,39, -0,14, -0,06, 2,02, 0), (0,033, -0,06, -0,48, 1,39, -0,13, -0,08, 2,02, 0), (0,067, -0,05, -0,5, 1,33, -0,01, -0,2, 2,02, 0), (0,1, -0,05, -0,5, 1,27, 0,12, -0,34, 1,98, 0), (0,133, -0,04, -0,5, 1,21, 0,27, -0,46, 1,89, 0), (0,167, -0,04, -0,49, 1,17, 0,43, -0,53, 1,75, 0), (0,2, -0,03, -0,48, 1,15, 0,58, -0,56, 1,58, 0), (0,233, 0,03, -0,49, 1,14, 0,72, -0,58, 1,44, 0), (0,267, 0,21, -0,53, 1,12, 0,93, -0,54, 1,35, 0), (0,3, 0,5, -0,5, 1,11, 1,23, -0,4, 1,28, 0), (0,333, 0,74, -0,38, 1,07, 1,47, -0,19, 1,14, 0), (0,367, 0,88, -0,3, 1, 1,6, -0,14, 0,9, 0), (0,4, 0,98, -0,24, 0,94, 1,71, -0,16, 0,8, 0), (0,433, 1,07, -0,18, 0,92, 1,81, -0,07, 0,83, 0), (0,467, 1,1, -0,14, 0,88, 1,84, 0, 0,82, 0), (0,5, 1,1, -0,14, 0,84, 1,83, -0,01, 0,76, 0), (0,533, 1,07, -0,17, 0,81, 1,8, -0,04, 0,69, 0), (0,567, 1,01, -0,2, 0,79, 1,73, -0,05, 0,66, 0), (0,6, 0,94, -0,21, 0,81, 1,66, -0,02, 0,73, 0), (0,633, 0,86, -0,23, 0,87, 1,58, -0,02, 0,9, 0), (0,667, 0,75, -0,27, 0,93, 1,46, -0,06, 1,09, 0), (0,7, 0,61, -0,3, 1, 1,29, -0,11, 1,26, 0), (0,733, 0,48, -0,32, 1,05, 1,12, -0,17, 1,41, 0), (0,767, 0,36, -0,36, 1,09, 0,96, -0,24, 1,54, 0), (0,8, 0,25, -0,4, 1,13, 0,8, -0,31, 1,64, 0), (0,833, 0,15, -0,43, 1,17, 0,63, -0,35, 1,74, 0), (0,867, 0,09, -0,46, 1,21, 0,47, -0,35, 1,85, 0), (0,9, 0,04, -0,47, 1,26, 0,32, -0,31, 1,94, 0), (0,933, 0, -0,48, 1,3, 0,17, -0,25, 1,99, 0), (0,967, -0,03, -0,49, 1,34, 0,05, -0,17, 2,02, 0), (1, -0,04, -0,48, 1,37, -0,04, -0,1, 2,02, 0), (1,033, -0,06, -0,48, 1,4, -0,12, -0,04, 2, 0); s 1,03 | bahn (0, -0,21, -0,44, 1,4, -0,13, 0, 2, 0), (0,033, -0,21, -0,44, 1,4, -0,13, 0, 2, 0), (0,067, -0,22, -0,42, 1,41, -0,09, 0,07, 1,98, 0), (0,1, -0,24, -0,39, 1,43, -0,04, 0,13, 1,94, 0), (0,133, -0,23, -0,36, 1,45, 0,01, 0,21, 1,88, 0), (0,167, -0,19, -0,31, 1,48, 0,06, 0,34, 1,78, 0), (0,2, -0,12, -0,25, 1,5, 0,08, 0,46, 1,65, 0), (0,233, -0,05, -0,21, 1,51, 0,04, 0,53, 1,54, 0), (0,267, 0,03, -0,2, 1,53, -0,05, 0,55, 1,44, 0), (0,3, 0,12, -0,18, 1,54, -0,16, 0,5, 1,36, 0), (0,333, 0,22, -0,17, 1,56, -0,26, 0,36, 1,33, 0), (0,367, 0,35, -0,23, 1,61, -0,31, 0,11, 1,47, 0), (0,4, 0,59, -0,28, 1,65, -0,16, -0,16, 1,69, 0), (0,433, 0,9, -0,26, 1,58, 0,24, -0,26, 1,94, 0), (0,467, 1,17, -0,21, 1,31, 1,01, -0,19, 2,05, 0), (0,5, 1,23, -0,18, 0,93, 1,74, -0,04, 1,47, 0), (0,533, 1,12, -0,18, 0,67, 1,85, 0, 0,68, 0), (0,567, 1,03, -0,16, 0,56, 1,74, 0,01, 0,37, 0), (0,6, 0,99, -0,14, 0,5, 1,71, 0,01, 0,32, 0), (0,633, 0,99, -0,14, 0,5, 1,73, -0,08, 0,37, 0), (0,667, 1,02, -0,18, 0,54, 1,77, -0,18, 0,52, 0), (0,7, 1,04, -0,25, 0,62, 1,79, -0,31, 0,72, 0), (0,733, 1,04, -0,33, 0,72, 1,74, -0,43, 0,96, 0), (0,767, 0,99, -0,42, 0,84, 1,63, -0,5, 1,23, 0), (0,8, 0,89, -0,5, 0,97, 1,45, -0,51, 1,48, 0), (0,833, 0,78, -0,55, 1,09, 1,24, -0,48, 1,68, 0), (0,867, 0,65, -0,58, 1,19, 1,01, -0,47, 1,84, 0), (0,9, 0,51, -0,59, 1,27, 0,77, -0,44, 1,96, 0), (0,933, 0,37, -0,58, 1,33, 0,54, -0,38, 2,03, 0), (0,967, 0,23, -0,57, 1,37, 0,33, -0,32, 2,07, 0), (1, 0,1, -0,55, 1,39, 0,16, -0,24, 2,08, 0), (1,033, -0,01, -0,52, 1,41, 0,03, -0,16, 2,07, 0), (1,067, -0,08, -0,49, 1,42, -0,05, -0,09, 2,05, 0), (1,1, -0,14, -0,47, 1,42, -0,1, -0,05, 2,04, 0), (1,133, -0,17, -0,45, 1,42, -0,12, -0,01, 2,03, 0), (1,167, -0,19, -0,44, 1,41, -0,13, 0, 2,01, 0), (1,2, -0,21, -0,44, 1,4, -0,13, 0, 2, 0); s 1,2 | bahn (0, 0,23, -0,44, 1,21, 0,14, -0,37, 1,95, 0,03), (0,075, 0,33, -0,43, 1,22, 0,15, -0,45, 1,95, 0,03), (0,098, 0,43, -0,4, 1,22, 0,18, -0,55, 1,92, 0,03), (0,11, 0,5, -0,37, 1,23, 0,24, -0,63, 1,88, 0,03), (0,121, 0,57, -0,32, 1,23, 0,31, -0,7, 1,83, 0,03), (0,131, 0,62, -0,28, 1,23, 0,4, -0,75, 1,77, 0,03), (0,142, 0,66, -0,23, 1,23, 0,5, -0,78, 1,71, 0,03), (0,152, 0,69, -0,19, 1,22, 0,6, -0,8, 1,66, 0,03), (0,163, 0,72, -0,15, 1,21, 0,7, -0,79, 1,6, 0,03), (0,169, 0,74, -0,11, 1,2, 0,8, -0,77, 1,55, 0,03), (0,173, 0,75, -0,06, 1,19, 0,92, -0,72, 1,51, 0,03), (0,177, 0,76, -0,02, 1,17, 1,04, -0,66, 1,46, 0,03), (0,181, 0,77, 0,03, 1,16, 1,14, -0,58, 1,41, 0,03), (0,185, 0,77, 0,07, 1,15, 1,23, -0,49, 1,35, 0,03), (0,19, 0,77, 0,11, 1,14, 1,31, -0,39, 1,28, 0,03), (0,194, 0,77, 0,16, 1,12, 1,37, -0,28, 1,22, 0,03), (0,198, 0,76, 0,2, 1,11, 1,42, -0,17, 1,15, 0,03), (0,202, 0,75, 0,24, 1,09, 1,45, -0,05, 1,11, 0,03), (0,206, 0,73, 0,27, 1,07, 1,46, 0,07, 1,1, 0,03), (0,21, 0,71, 0,3, 1,04, 1,46, 0,2, 1,07, 0,03), (0,215, 0,69, 0,32, 1,02, 1,44, 0,31, 1,04, 0,03), (0,219, 0,67, 0,34, 0,99, 1,42, 0,43, 1, 0,03), (0,223, 0,64, 0,36, 0,97, 1,38, 0,53, 0,95, 0,03), (0,227, 0,62, 0,37, 0,94, 1,33, 0,62, 0,89, 0,03), (0,231, 0,6, 0,38, 0,92, 1,27, 0,71, 0,83, 0,03), (0,237, 0,58, 0,38, 0,89, 1,21, 0,78, 0,79, 0,03), (0,246, 0,57, 0,37, 0,87, 1,14, 0,85, 0,77, 0,03), (0,254, 0,56, 0,35, 0,84, 1,06, 0,91, 0,74, 0,03), (0,263, 0,55, 0,34, 0,82, 0,97, 0,95, 0,7, 0,03), (0,271, 0,56, 0,33, 0,81, 0,86, 1,01, 0,69, 0,03), (0,277, 0,57, 0,34, 0,8, 0,76, 1,06, 0,7, 0,03), (0,283, 0,58, 0,36, 0,8, 0,65, 1,1, 0,7, 0,03), (0,29, 0,59, 0,38, 0,8, 0,54, 1,12, 0,69, 0,03), (0,296, 0,59, 0,4, 0,8, 0,42, 1,12, 0,67, 0,03), (0,302, 0,59, 0,43, 0,81, 0,31, 1,11, 0,65, 0,03), (0,308, 0,57, 0,46, 0,81, 0,21, 1,1, 0,65, 0,03), (0,315, 0,55, 0,49, 0,82, 0,11, 1,08, 0,65, 0,03), (0,323, 0,51, 0,53, 0,82, -0,01, 1,04, 0,64, 0,03), (0,331, 0,48, 0,57, 0,83, -0,11, 0,99, 0,63, 0,03), (0,346, 0,44, 0,59, 0,84, -0,2, 0,93, 0,62, 0,03), (0,365, 0,39, 0,61, 0,84, -0,28, 0,86, 0,6, 0,03), (0,377, 0,34, 0,62, 0,83, -0,36, 0,79, 0,6, 0,03), (0,39, 0,28, 0,63, 0,83, -0,44, 0,71, 0,61, 0,03), (0,404, 0,23, 0,62, 0,82, -0,5, 0,63, 0,61, 0,03), (0,433, 0,17, 0,6, 0,8, -0,57, 0,56, 0,64, 0,03), (0,492, 0,2, 0,57, 0,75, -0,54, 0,66, 0,64, 0,03), (0,513, 0,24, 0,54, 0,74, -0,48, 0,74, 0,64, 0,03), (0,531, 0,29, 0,52, 0,73, -0,4, 0,82, 0,65, 0,03), (0,558, 0,33, 0,48, 0,72, -0,31, 0,87, 0,65, 0,03), (0,575, 0,38, 0,45, 0,71, -0,21, 0,92, 0,66, 0,03), (0,588, 0,42, 0,41, 0,71, -0,1, 0,95, 0,67, 0,03), (0,598, 0,45, 0,37, 0,7, 0, 0,97, 0,68, 0,03), (0,608, 0,48, 0,32, 0,7, 0,11, 0,98, 0,68, 0,03), (0,617, 0,5, 0,29, 0,7, 0,21, 0,98, 0,68, 0,03), (0,625, 0,52, 0,25, 0,71, 0,31, 0,97, 0,68, 0,03), (0,635, 0,54, 0,21, 0,71, 0,42, 0,95, 0,68, 0,03), (0,654, 0,55, 0,17, 0,72, 0,52, 0,92, 0,69, 0,03), (0,669, 0,56, 0,13, 0,72, 0,62, 0,88, 0,7, 0,03), (0,679, 0,57, 0,09, 0,73, 0,72, 0,83, 0,73, 0,03), (0,69, 0,58, 0,05, 0,74, 0,82, 0,76, 0,75, 0,03), (0,698, 0,58, 0,02, 0,75, 0,9, 0,7, 0,77, 0,03), (0,708, 0,58, -0,02, 0,77, 0,97, 0,63, 0,82, 0,03), (0,717, 0,59, -0,04, 0,78, 1,03, 0,56, 0,86, 0,03), (0,727, 0,58, -0,08, 0,79, 1,08, 0,47, 0,9, 0,03), (0,74, 0,58, -0,11, 0,8, 1,12, 0,39, 0,95, 0,03), (0,758, 0,57, -0,14, 0,82, 1,15, 0,31, 1,01, 0,03), (0,773, 0,56, -0,16, 0,84, 1,16, 0,23, 1,07, 0,03), (0,783, 0,55, -0,19, 0,85, 1,17, 0,15, 1,13, 0,03), (0,794, 0,54, -0,21, 0,87, 1,16, 0,07, 1,2, 0,03), (0,806, 0,53, -0,24, 0,89, 1,14, -0,02, 1,28, 0,03), (0,819, 0,51, -0,26, 0,92, 1,1, -0,09, 1,36, 0,03), (0,829, 0,5, -0,28, 0,94, 1,06, -0,16, 1,42, 0,03), (0,842, 0,48, -0,3, 0,96, 1,01, -0,22, 1,49, 0,03), (0,854, 0,46, -0,32, 0,99, 0,94, -0,28, 1,56, 0,03), (0,867, 0,43, -0,33, 1,01, 0,87, -0,33, 1,62, 0,03), (0,892, 0,41, -0,35, 1,03, 0,8, -0,37, 1,68, 0,03), (0,91, 0,39, -0,36, 1,05, 0,71, -0,4, 1,73, 0,03), (0,925, 0,36, -0,37, 1,08, 0,62, -0,43, 1,78, 0,03), (0,94, 0,34, -0,39, 1,1, 0,53, -0,44, 1,83, 0,03), (0,956, 0,31, -0,4, 1,13, 0,43, -0,45, 1,87, 0,03), (0,981, 0,29, -0,42, 1,16, 0,33, -0,44, 1,91, 0,03), (1,012, 0,26, -0,43, 1,19, 0,23, -0,41, 1,94, 0,03); s 1,03 | bahn (0, 0,23, -0,44, 1,21, 0,14, -0,37, 1,95, 0,03), (0,075, 0,18, -0,47, 1,25, 0,04, -0,37, 1,98, 0,03), (0,096, 0,14, -0,49, 1,29, -0,06, -0,35, 2, 0,03), (0,125, 0,1, -0,49, 1,33, -0,15, -0,3, 2,02, 0,03), (0,148, 0,06, -0,49, 1,38, -0,23, -0,23, 2,03, 0,03), (0,165, 0,03, -0,48, 1,43, -0,31, -0,16, 2,02, 0,03), (0,183, 0,02, -0,45, 1,48, -0,38, -0,08, 2,01, 0,03), (0,202, 0, -0,42, 1,53, -0,44, 0, 1,98, 0,03), (0,24, 0,01, -0,37, 1,58, -0,49, 0,08, 1,92, 0,03), (0,26, 0,03, -0,32, 1,63, -0,52, 0,15, 1,85, 0,03), (0,302, 0,08, -0,24, 1,67, -0,53, 0,19, 1,75, 0,03), (0,323, 0,15, -0,17, 1,71, -0,51, 0,21, 1,69, 0,03), (0,342, 0,21, -0,09, 1,72, -0,48, 0,19, 1,66, 0,03), (0,358, 0,29, -0,02, 1,73, -0,44, 0,16, 1,66, 0,03), (0,383, 0,37, 0,04, 1,72, -0,38, 0,11, 1,7, 0,03), (0,404, 0,46, 0,09, 1,7, -0,29, 0,07, 1,78, 0,03), (0,41, 0,51, 0,1, 1,69, -0,22, 0,04, 1,85, 0,03), (0,419, 0,58, 0,12, 1,66, -0,12, 0, 1,92, 0,03), (0,425, 0,63, 0,14, 1,63, -0,03, -0,02, 1,97, 0,03), (0,431, 0,67, 0,16, 1,6, 0,07, -0,03, 2, 0,03), (0,44, 0,72, 0,17, 1,56, 0,17, -0,04, 2,03, 0,03), (0,45, 0,76, 0,18, 1,52, 0,28, -0,05, 2,06, 0,03), (0,458, 0,79, 0,18, 1,49, 0,38, -0,06, 2,07, 0,03), (0,469, 0,84, 0,18, 1,43, 0,52, -0,06, 2,07, 0,03), (0,473, 0,87, 0,18, 1,38, 0,63, -0,04, 2,06, 0,03), (0,477, 0,89, 0,18, 1,34, 0,73, -0,03, 2,04, 0,03), (0,481, 0,9, 0,18, 1,29, 0,83, -0,01, 2,01, 0,03), (0,485, 0,92, 0,18, 1,24, 0,93, 0, 1,97, 0,03), (0,49, 0,93, 0,18, 1,18, 1,02, 0,01, 1,91, 0,03), (0,494, 0,93, 0,18, 1,13, 1,11, 0,01, 1,85, 0,03), (0,498, 0,93, 0,18, 1,08, 1,19, 0,02, 1,77, 0,03), (0,506, 0,92, 0,17, 1,03, 1,28, 0,04, 1,68, 0,03), (0,517, 0,91, 0,17, 0,98, 1,34, 0,07, 1,59, 0,03), (0,527, 0,9, 0,16, 0,93, 1,4, 0,1, 1,49, 0,03), (0,535, 0,88, 0,16, 0,89, 1,45, 0,12, 1,39, 0,03), (0,542, 0,86, 0,15, 0,84, 1,49, 0,16, 1,27, 0,03), (0,548, 0,84, 0,15, 0,8, 1,51, 0,19, 1,14, 0,03), (0,554, 0,82, 0,14, 0,77, 1,53, 0,21, 1,01, 0,03), (0,56, 0,79, 0,13, 0,74, 1,53, 0,22, 0,88, 0,03), (0,567, 0,77, 0,12, 0,71, 1,51, 0,22, 0,76, 0,03), (0,575, 0,74, 0,12, 0,68, 1,48, 0,24, 0,65, 0,03), (0,583, 0,71, 0,12, 0,65, 1,44, 0,25, 0,54, 0,03), (0,592, 0,68, 0,12, 0,62, 1,39, 0,27, 0,44, 0,03), (0,6, 0,65, 0,12, 0,6, 1,33, 0,28, 0,34, 0,03), (0,621, 0,6, 0,12, 0,57, 1,27, 0,29, 0,26, 0,03), (0,646, 0,55, 0,13, 0,54, 1,19, 0,32, 0,19, 0,03), (0,725, 0,53, 0,14, 0,52, 1,18, 0,4, 0,25, 0,03), (0,756, 0,56, 0,13, 0,54, 1,23, 0,4, 0,34, 0,03), (0,777, 0,59, 0,12, 0,57, 1,28, 0,4, 0,44, 0,03), (0,79, 0,62, 0,11, 0,6, 1,31, 0,4, 0,54, 0,03), (0,802, 0,64, 0,1, 0,63, 1,34, 0,4, 0,65, 0,03), (0,813, 0,67, 0,09, 0,66, 1,35, 0,39, 0,75, 0,03), (0,823, 0,68, 0,08, 0,7, 1,36, 0,38, 0,86, 0,03), (0,833, 0,7, 0,06, 0,73, 1,35, 0,37, 0,97, 0,03), (0,852, 0,72, 0,05, 0,77, 1,34, 0,35, 1,07, 0,03), (0,869, 0,73, 0,04, 0,81, 1,32, 0,33, 1,17, 0,03), (0,879, 0,74, 0,02, 0,85, 1,28, 0,31, 1,28, 0,03), (0,89, 0,74, 0, 0,89, 1,24, 0,28, 1,38, 0,03), (0,9, 0,75, -0,01, 0,93, 1,19, 0,26, 1,48, 0,03), (0,921, 0,74, -0,03, 0,97, 1,13, 0,23, 1,56, 0,03), (0,94, 0,74, -0,06, 1,02, 1,07, 0,19, 1,64, 0,03), (0,954, 0,72, -0,09, 1,07, 1,01, 0,15, 1,72, 0,03), (0,969, 0,7, -0,11, 1,11, 0,93, 0,12, 1,79, 0,03), (0,985, 0,66, -0,14, 1,15, 0,85, 0,07, 1,85, 0,03), (1,002, 0,63, -0,17, 1,19, 0,77, 0,03, 1,9, 0,03), (1,031, 0,59, -0,2, 1,21, 0,68, -0,01, 1,93, 0,03), (1,048, 0,55, -0,23, 1,23, 0,59, -0,05, 1,96, 0,03), (1,065, 0,51, -0,26, 1,24, 0,49, -0,1, 1,98, 0,03), (1,094, 0,46, -0,29, 1,24, 0,4, -0,15, 1,98, 0,03), (1,117, 0,4, -0,32, 1,24, 0,31, -0,21, 1,98, 0,03), (1,142, 0,34, -0,36, 1,23, 0,23, -0,27, 1,97, 0,03), (1,188, 0,26, -0,42, 1,21, 0,17, -0,34, 1,96, 0,03); s 1,2 | bahn (0, 0,23, -0,44, 1,21, 0,14, -0,37, 1,95, 0,03), (0,102, 0,19, -0,45, 1,25, 0,04, -0,4, 1,98, 0,03), (0,16, 0,19, -0,46, 1,27, -0,01, -0,49, 1,99, 0,03), (0,215, 0,25, -0,44, 1,27, 0,05, -0,57, 1,98, 0,03), (0,246, 0,31, -0,4, 1,26, 0,15, -0,6, 1,97, 0,03), (0,275, 0,36, -0,36, 1,25, 0,26, -0,61, 1,96, 0,03), (0,29, 0,41, -0,32, 1,25, 0,36, -0,59, 1,95, 0,03), (0,306, 0,44, -0,28, 1,24, 0,46, -0,57, 1,94, 0,03), (0,331, 0,47, -0,23, 1,24, 0,56, -0,52, 1,92, 0,03), (0,344, 0,49, -0,17, 1,23, 0,65, -0,47, 1,91, 0,03), (0,354, 0,51, -0,12, 1,23, 0,73, -0,4, 1,89, 0,03), (0,367, 0,52, -0,05, 1,23, 0,82, -0,31, 1,87, 0,03), (0,388, 0,52, 0,01, 1,23, 0,87, -0,22, 1,85, 0,03), (0,404, 0,51, 0,08, 1,23, 0,92, -0,11, 1,83, 0,03), (0,415, 0,49, 0,14, 1,23, 0,95, 0,01, 1,81, 0,03), (0,423, 0,47, 0,19, 1,23, 0,96, 0,11, 1,79, 0,03), (0,431, 0,45, 0,24, 1,23, 0,96, 0,21, 1,77, 0,03), (0,446, 0,42, 0,28, 1,22, 0,95, 0,32, 1,76, 0,03), (0,462, 0,39, 0,32, 1,22, 0,92, 0,42, 1,74, 0,03), (0,473, 0,36, 0,36, 1,2, 0,88, 0,53, 1,73, 0,03), (0,481, 0,33, 0,39, 1,19, 0,82, 0,63, 1,71, 0,03), (0,49, 0,3, 0,42, 1,18, 0,75, 0,72, 1,7, 0,03), (0,498, 0,26, 0,44, 1,16, 0,67, 0,81, 1,68, 0,03), (0,51, 0,24, 0,46, 1,15, 0,59, 0,87, 1,67, 0,03), (0,525, 0,21, 0,48, 1,13, 0,5, 0,92, 1,67, 0,03), (0,538, 0,19, 0,49, 1,11, 0,38, 0,96, 1,66, 0,03), (0,546, 0,17, 0,5, 1,09, 0,27, 0,99, 1,65, 0,03), (0,554, 0,15, 0,51, 1,07, 0,15, 1,01, 1,64, 0,03), (0,563, 0,13, 0,52, 1,06, 0,03, 1,01, 1,62, 0,03), (0,573, 0,11, 0,52, 1,04, -0,08, 1, 1,6, 0,03), (0,588, 0,1, 0,53, 1,03, -0,18, 0,97, 1,57, 0,03), (0,602, 0,1, 0,54, 1,01, -0,28, 0,93, 1,53, 0,03), (0,61, 0,09, 0,54, 1, -0,38, 0,88, 1,48, 0,03), (0,619, 0,09, 0,55, 0,99, -0,46, 0,83, 1,43, 0,03), (0,627, 0,08, 0,56, 0,97, -0,53, 0,76, 1,36, 0,03), (0,637, 0,08, 0,57, 0,96, -0,58, 0,7, 1,29, 0,03), (0,656, 0,08, 0,57, 0,95, -0,62, 0,64, 1,21, 0,03), (0,673, 0,08, 0,58, 0,93, -0,65, 0,59, 1,11, 0,03), (0,685, 0,09, 0,58, 0,91, -0,65, 0,54, 1,01, 0,03), (0,698, 0,1, 0,58, 0,89, -0,65, 0,5, 0,9, 0,03), (0,721, 0,13, 0,58, 0,87, -0,61, 0,47, 0,8, 0,03), (0,74, 0,18, 0,57, 0,85, -0,55, 0,46, 0,7, 0,03), (0,75, 0,23, 0,56, 0,84, -0,49, 0,47, 0,62, 0,03), (0,76, 0,28, 0,54, 0,83, -0,41, 0,46, 0,54, 0,03), (0,773, 0,34, 0,52, 0,82, -0,33, 0,46, 0,48, 0,03), (0,79, 0,4, 0,49, 0,81, -0,24, 0,48, 0,43, 0,03), (0,804, 0,48, 0,43, 0,81, -0,13, 0,51, 0,39, 0,03), (0,813, 0,56, 0,36, 0,82, -0,02, 0,55, 0,37, 0,03), (0,819, 0,6, 0,3, 0,83, 0,08, 0,56, 0,36, 0,03), (0,825, 0,64, 0,23, 0,84, 0,18, 0,56, 0,35, 0,03), (0,833, 0,67, 0,14, 0,86, 0,31, 0,54, 0,34, 0,03), (0,844, 0,69, 0,07, 0,87, 0,41, 0,55, 0,36, 0,03), (0,854, 0,69, 0,01, 0,88, 0,52, 0,54, 0,38, 0,03), (0,865, 0,69, -0,06, 0,9, 0,64, 0,52, 0,41, 0,03), (0,871, 0,68, -0,12, 0,91, 0,76, 0,49, 0,47, 0,03), (0,875, 0,67, -0,16, 0,91, 0,86, 0,45, 0,52, 0,03), (0,879, 0,65, -0,2, 0,92, 0,96, 0,39, 0,57, 0,03), (0,883, 0,63, -0,24, 0,93, 1,04, 0,31, 0,63, 0,03), (0,887, 0,61, -0,28, 0,93, 1,12, 0,22, 0,69, 0,03), (0,892, 0,58, -0,32, 0,94, 1,17, 0,11, 0,76, 0,03), (0,896, 0,55, -0,35, 0,94, 1,21, -0,02, 0,82, 0,03), (0,9, 0,51, -0,38, 0,94, 1,22, -0,15, 0,88, 0,03), (0,906, 0,49, -0,4, 0,95, 1,23, -0,25, 0,94, 0,03), (0,913, 0,47, -0,41, 0,96, 1,22, -0,35, 1,01, 0,03), (0,919, 0,45, -0,43, 0,96, 1,2, -0,46, 1,07, 0,03), (0,925, 0,43, -0,44, 0,97, 1,16, -0,56, 1,12, 0,03), (0,931, 0,41, -0,46, 0,97, 1,11, -0,66, 1,18, 0,03), (0,935, 0,39, -0,47, 0,98, 1,04, -0,75, 1,24, 0,03), (0,94, 0,38, -0,48, 0,99, 0,94, -0,85, 1,32, 0,03), (0,944, 0,36, -0,5, 1, 0,81, -0,95, 1,39, 0,03), (0,948, 0,33, -0,51, 1,01, 0,67, -1,02, 1,45, 0,03), (0,952, 0,31, -0,52, 1,02, 0,51, -1,08, 1,48, 0,03), (0,956, 0,28, -0,53, 1,03, 0,34, -1,12, 1,5, 0,03), (0,96, 0,25, -0,54, 1,04, 0,16, -1,13, 1,5, 0,03), (0,965, 0,22, -0,55, 1,05, -0,01, -1,13, 1,48, 0,03), (0,969, 0,19, -0,56, 1,06, -0,13, -1,1, 1,47, 0,03), (0,975, 0,17, -0,56, 1,07, -0,23, -1,07, 1,45, 0,03), (0,981, 0,15, -0,57, 1,08, -0,33, -1,03, 1,43, 0,03), (0,987, 0,13, -0,57, 1,09, -0,42, -0,98, 1,41, 0,03), (0,994, 0,11, -0,57, 1,09, -0,5, -0,92, 1,37, 0,03), (1, 0,08, -0,57, 1,1, -0,58, -0,86, 1,34, 0,03), (1,006, 0,04, -0,57, 1,11, -0,66, -0,76, 1,32, 0,03), (1,012, -0,01, -0,57, 1,12, -0,74, -0,66, 1,29, 0,03), (1,019, -0,05, -0,56, 1,13, -0,8, -0,54, 1,26, 0,03), (1,025, -0,1, -0,55, 1,14, -0,84, -0,42, 1,22, 0,03), (1,031, -0,15, -0,53, 1,15, -0,87, -0,3, 1,18, 0,03), (1,042, -0,19, -0,51, 1,16, -0,88, -0,2, 1,17, 0,03), (1,056, -0,23, -0,48, 1,17, -0,88, -0,09, 1,19, 0,03), (1,071, -0,28, -0,44, 1,18, -0,87, 0,02, 1,21, 0,03), (1,081, -0,31, -0,41, 1,2, -0,85, 0,12, 1,26, 0,03), (1,092, -0,35, -0,36, 1,21, -0,81, 0,22, 1,31, 0,03), (1,104, -0,37, -0,32, 1,23, -0,77, 0,3, 1,36, 0,03), (1,129, -0,39, -0,29, 1,24, -0,73, 0,37, 1,42, 0,03), (1,148, -0,41, -0,25, 1,25, -0,68, 0,41, 1,5, 0,03), (1,165, -0,43, -0,22, 1,27, -0,63, 0,44, 1,59, 0,03), (1,204, -0,44, -0,2, 1,29, -0,59, 0,42, 1,69, 0,03), (1,229, -0,41, -0,25, 1,3, -0,6, 0,33, 1,75, 0,03), (1,254, -0,38, -0,29, 1,3, -0,59, 0,24, 1,8, 0,03), (1,279, -0,34, -0,33, 1,3, -0,56, 0,15, 1,84, 0,03), (1,306, -0,3, -0,36, 1,3, -0,52, 0,06, 1,88, 0,03), (1,335, -0,25, -0,39, 1,3, -0,47, -0,02, 1,92, 0,03), (1,365, -0,19, -0,42, 1,29, -0,4, -0,09, 1,94, 0,03), (1,396, -0,13, -0,43, 1,29, -0,32, -0,15, 1,96, 0,03), (1,431, -0,05, -0,44, 1,28, -0,23, -0,2, 1,96, 0,03), (1,473, 0,03, -0,44, 1,26, -0,13, -0,22, 1,96, 0,03), (1,523, 0,12, -0,42, 1,25, -0,03, -0,21, 1,96, 0,03), (1,565, 0,2, -0,41, 1,22, 0,06, -0,25, 1,94, 0,03), (1,625, 0,25, -0,42, 1,21, 0,12, -0,33, 1,94, 0,03); s 1,7 | bahn (0, -0,05, -0,48, 1,39, -0,14, -0,07, 2,02, 0), (0,033, -0,04, -0,49, 1,38, -0,12, -0,09, 2,02, 0), (0,067, -0,04, -0,5, 1,32, 0,02, -0,23, 2,02, 0), (0,1, -0,03, -0,51, 1,24, 0,17, -0,39, 1,96, 0), (0,133, -0,03, -0,51, 1,17, 0,33, -0,53, 1,83, 0), (0,167, -0,03, -0,5, 1,12, 0,5, -0,6, 1,64, 0), (0,2, -0,01, -0,48, 1,09, 0,64, -0,61, 1,44, 0), (0,233, 0,05, -0,5, 1,08, 0,77, -0,6, 1,27, 0), (0,267, 0,23, -0,53, 1,06, 0,97, -0,55, 1,17, 0), (0,3, 0,51, -0,49, 1,03, 1,25, -0,38, 1,07, 0), (0,333, 0,74, -0,37, 0,98, 1,46, -0,17, 0,9, 0), (0,367, 0,87, -0,29, 0,91, 1,56, -0,13, 0,67, 0), (0,4, 0,97, -0,24, 0,86, 1,67, -0,16, 0,59, 0), (0,433, 1,06, -0,17, 0,83, 1,77, -0,07, 0,62, 0), (0,467, 1,09, -0,13, 0,79, 1,8, 0, 0,61, 0), (0,5, 1,08, -0,15, 0,75, 1,79, -0,02, 0,55, 0), (0,533, 1,04, -0,18, 0,72, 1,75, -0,05, 0,49, 0), (0,567, 0,98, -0,2, 0,71, 1,67, -0,06, 0,45, 0), (0,6, 0,9, -0,21, 0,73, 1,6, -0,02, 0,51, 0), (0,633, 0,83, -0,22, 0,78, 1,54, 0, 0,67, 0), (0,667, 0,73, -0,26, 0,85, 1,45, -0,04, 0,86, 0), (0,7, 0,6, -0,29, 0,92, 1,32, -0,09, 1,05, 0), (0,733, 0,48, -0,31, 0,98, 1,18, -0,16, 1,22, 0), (0,767, 0,37, -0,35, 1,02, 1,03, -0,25, 1,36, 0), (0,8, 0,26, -0,4, 1,07, 0,88, -0,34, 1,5, 0), (0,833, 0,17, -0,44, 1,12, 0,71, -0,39, 1,63, 0), (0,867, 0,1, -0,46, 1,17, 0,54, -0,39, 1,78, 0), (0,9, 0,06, -0,48, 1,22, 0,37, -0,35, 1,9, 0), (0,933, 0,02, -0,49, 1,28, 0,21, -0,28, 1,98, 0), (0,967, -0,01, -0,49, 1,33, 0,07, -0,19, 2,01, 0), (1, -0,03, -0,49, 1,37, -0,04, -0,11, 2,02, 0), (1,033, -0,05, -0,48, 1,4, -0,12, -0,05, 2, 0); s 1,03 | bahn (0, 0,34, -0,25, 1,14, 0,59, -0,77, 1,63, 0), (0,033, 0,32, -0,3, 1,13, 0,68, -0,78, 1,58, 0), (0,067, 0,24, -0,37, 1,09, 0,81, -0,79, 1,33, 0), (0,1, 0,16, -0,34, 1,06, 0,77, -0,74, 0,89, 0), (0,133, 0,12, -0,38, 1,23, 0,74, -0,37, 0,81, 0), (0,167, 0,03, -0,58, 1,22, 0,75, -0,47, 1,05, 0), (0,2, 0,06, -0,59, 1,21, 0,78, -0,47, 1,04, 0), (0,233, 0,3, -0,51, 1,22, 0,98, -0,3, 0,97, 0), (0,267, 0,66, -0,24, 1,2, 1,28, -0,06, 0,82, 0), (0,3, 0,78, -0,07, 1,19, 1,4, 0, 0,76, 0), (0,333, 0,78, -0,07, 1,19, 1,4, 0, 0,76, 0), (0,367, 0,78, -0,07, 1,19, 1,4, 0, 0,76, 0), (0,4, 0,76, -0,09, 1,18, 1,37, -0,14, 0,74, 0), (0,433, 0,71, -0,12, 1,15, 1,28, -0,41, 0,76, 0), (0,467, 0,63, -0,15, 1,14, 1,12, -0,67, 0,91, 0), (0,5, 0,53, -0,19, 1,14, 0,94, -0,83, 1,16, 0), (0,533, 0,44, -0,22, 1,14, 0,76, -0,85, 1,41, 0), (0,567, 0,37, -0,24, 1,14, 0,64, -0,8, 1,57, 0), (0,6, 0,34, -0,25, 1,14, 0,59, -0,77, 1,63, 0); s 0,6 |
| held:FIGHTER:rapier |  |  | bahn (0, 0,34, -0,25, 1,14, 0,6, -0,76, 1,63, 0,03), (0,031, 0,33, -0,31, 1,18, 0,56, -0,86, 1,64, 0,03), (0,05, 0,31, -0,36, 1,23, 0,51, -0,95, 1,66, 0,03), (0,071, 0,27, -0,4, 1,29, 0,44, -1,02, 1,7, 0,03), (0,094, 0,23, -0,42, 1,34, 0,34, -1,05, 1,73, 0,03), (0,106, 0,2, -0,42, 1,37, 0,26, -1,04, 1,79, 0,03), (0,115, 0,18, -0,41, 1,39, 0,17, -1,01, 1,85, 0,03), (0,123, 0,15, -0,4, 1,41, 0,08, -0,98, 1,9, 0,03), (0,131, 0,12, -0,39, 1,43, -0,03, -0,94, 1,93, 0,03), (0,14, 0,09, -0,38, 1,45, -0,14, -0,89, 1,96, 0,03), (0,148, 0,06, -0,37, 1,46, -0,25, -0,83, 1,97, 0,03), (0,156, 0,03, -0,35, 1,47, -0,36, -0,77, 1,96, 0,03), (0,165, 0, -0,33, 1,48, -0,47, -0,7, 1,95, 0,03), (0,215, 0,03, -0,32, 1,48, -0,37, -0,72, 1,98, 0,03), (0,223, 0,06, -0,32, 1,48, -0,26, -0,75, 2,01, 0,03), (0,231, 0,1, -0,31, 1,48, -0,16, -0,76, 2,03, 0,03), (0,237, 0,13, -0,31, 1,48, -0,05, -0,78, 2,03, 0,03), (0,244, 0,17, -0,3, 1,47, 0,08, -0,8, 2,04, 0,03), (0,25, 0,2, -0,3, 1,47, 0,21, -0,8, 2,03, 0,03), (0,256, 0,24, -0,29, 1,46, 0,33, -0,79, 2,02, 0,03), (0,263, 0,27, -0,27, 1,46, 0,45, -0,77, 2, 0,03), (0,269, 0,3, -0,26, 1,46, 0,55, -0,76, 1,97, 0,03), (0,277, 0,32, -0,25, 1,49, 0,64, -0,79, 1,9, 0,03), (0,283, 0,34, -0,24, 1,51, 0,73, -0,79, 1,84, 0,03), (0,29, 0,35, -0,24, 1,52, 0,81, -0,78, 1,78, 0,03), (0,296, 0,37, -0,24, 1,53, 0,9, -0,74, 1,71, 0,03), (0,302, 0,4, -0,24, 1,54, 1, -0,68, 1,63, 0,03), (0,306, 0,42, -0,25, 1,53, 1,08, -0,61, 1,55, 0,03), (0,31, 0,45, -0,25, 1,51, 1,15, -0,53, 1,48, 0,03), (0,315, 0,48, -0,25, 1,49, 1,2, -0,43, 1,41, 0,03), (0,319, 0,5, -0,24, 1,47, 1,24, -0,31, 1,34, 0,03), (0,323, 0,53, -0,22, 1,44, 1,27, -0,18, 1,29, 0,03), (0,327, 0,56, -0,19, 1,41, 1,27, -0,03, 1,25, 0,03), (0,331, 0,57, -0,15, 1,38, 1,26, 0,11, 1,22, 0,03), (0,335, 0,59, -0,12, 1,36, 1,25, 0,21, 1,18, 0,03), (0,344, 0,62, -0,06, 1,32, 1,25, 0,27, 1,05, 0,03), (0,35, 0,64, -0,03, 1,28, 1,24, 0,3, 0,95, 0,03), (0,356, 0,66, 0, 1,23, 1,22, 0,31, 0,84, 0,03), (0,363, 0,66, 0,02, 1,18, 1,2, 0,3, 0,73, 0,03), (0,469, 0,66, 0,02, 1,14, 1,18, 0,26, 0,64, 0,03), (0,481, 0,65, -0,02, 1,13, 1,19, 0,16, 0,63, 0,03), (0,494, 0,64, -0,05, 1,13, 1,18, 0,06, 0,62, 0,03), (0,504, 0,63, -0,08, 1,13, 1,17, -0,04, 0,61, 0,03), (0,513, 0,61, -0,12, 1,13, 1,15, -0,15, 0,6, 0,03), (0,521, 0,59, -0,15, 1,13, 1,11, -0,26, 0,6, 0,03), (0,529, 0,56, -0,18, 1,13, 1,07, -0,36, 0,6, 0,03), (0,538, 0,54, -0,21, 1,13, 1,02, -0,45, 0,61, 0,03), (0,548, 0,51, -0,24, 1,13, 0,96, -0,55, 0,62, 0,03), (0,556, 0,48, -0,25, 1,14, 0,9, -0,63, 0,63, 0,03), (0,567, 0,45, -0,28, 1,14, 0,82, -0,71, 0,66, 0,03), (0,588, 0,43, -0,28, 1,15, 0,77, -0,79, 0,71, 0,03), (0,606, 0,41, -0,28, 1,15, 0,73, -0,85, 0,78, 0,03), (0,623, 0,4, -0,27, 1,16, 0,7, -0,9, 0,87, 0,03), (0,642, 0,39, -0,26, 1,16, 0,68, -0,94, 0,97, 0,03), (0,658, 0,38, -0,26, 1,16, 0,66, -0,95, 1,08, 0,03), (0,675, 0,38, -0,25, 1,16, 0,65, -0,96, 1,18, 0,03), (0,69, 0,37, -0,25, 1,16, 0,64, -0,94, 1,28, 0,03), (0,708, 0,36, -0,25, 1,16, 0,63, -0,91, 1,38, 0,03), (0,729, 0,36, -0,24, 1,15, 0,62, -0,87, 1,48, 0,03), (0,756, 0,35, -0,24, 1,15, 0,61, -0,81, 1,57, 0,03); s 0,8 |  |  |  | bahn (0, -0,16, 0,23, 1,12, -0,42, 0,94, 1,17, 0,03), (0,046, -0,18, 0,28, 1,07, -0,47, 0,98, 1,09, 0,03), (0,077, -0,22, 0,31, 1,01, -0,55, 0,99, 1,01, 0,03), (0,104, -0,27, 0,33, 0,94, -0,62, 0,99, 0,93, 0,03), (0,125, -0,31, 0,32, 0,88, -0,68, 0,98, 0,85, 0,03), (0,146, -0,35, 0,31, 0,82, -0,73, 0,96, 0,76, 0,03), (0,163, -0,39, 0,27, 0,78, -0,76, 0,92, 0,67, 0,03), (0,181, -0,43, 0,22, 0,75, -0,79, 0,86, 0,58, 0,03), (0,198, -0,46, 0,17, 0,73, -0,81, 0,79, 0,49, 0,03), (0,215, -0,49, 0,11, 0,74, -0,83, 0,7, 0,43, 0,03), (0,229, -0,51, 0,05, 0,75, -0,84, 0,61, 0,37, 0,03), (0,244, -0,53, -0,01, 0,78, -0,87, 0,51, 0,35, 0,03), (0,258, -0,56, -0,06, 0,82, -0,92, 0,41, 0,34, 0,03), (0,271, -0,58, -0,1, 0,86, -0,97, 0,32, 0,37, 0,03), (0,281, -0,6, -0,13, 0,92, -1,03, 0,25, 0,42, 0,03), (0,292, -0,62, -0,15, 0,97, -1,09, 0,18, 0,49, 0,03), (0,302, -0,63, -0,18, 1,04, -1,14, 0,12, 0,56, 0,03), (0,31, -0,64, -0,19, 1,1, -1,19, 0,09, 0,66, 0,03), (0,319, -0,64, -0,2, 1,16, -1,23, 0,06, 0,76, 0,03), (0,327, -0,64, -0,21, 1,22, -1,25, 0,03, 0,86, 0,03), (0,335, -0,63, -0,21, 1,28, -1,28, 0,01, 0,96, 0,03), (0,344, -0,62, -0,21, 1,35, -1,29, 0,01, 1,08, 0,03), (0,352, -0,6, -0,2, 1,42, -1,29, 0,01, 1,19, 0,03), (0,36, -0,57, -0,18, 1,48, -1,28, 0,02, 1,3, 0,03), (0,369, -0,55, -0,17, 1,54, -1,26, 0,03, 1,41, 0,03), (0,377, -0,51, -0,15, 1,6, -1,23, 0,05, 1,51, 0,03), (0,388, -0,47, -0,12, 1,66, -1,19, 0,09, 1,62, 0,03), (0,398, -0,42, -0,09, 1,72, -1,14, 0,13, 1,72, 0,03), (0,41, -0,36, -0,04, 1,77, -1,08, 0,18, 1,8, 0,03), (0,423, -0,3, 0, 1,82, -1,01, 0,24, 1,86, 0,03), (0,44, -0,23, 0,07, 1,86, -0,94, 0,3, 1,9, 0,03), (0,462, -0,15, 0,14, 1,88, -0,88, 0,33, 1,9, 0,03), (0,492, -0,09, 0,19, 1,89, -0,84, 0,27, 1,83, 0,03), (0,51, -0,01, 0,14, 1,93, -0,76, 0,2, 1,88, 0,03), (0,521, 0,07, 0,07, 1,96, -0,68, 0,15, 1,94, 0,03), (0,531, 0,15, 0,01, 1,97, -0,6, 0,11, 1,99, 0,03), (0,535, 0,23, -0,04, 1,97, -0,51, 0,06, 2,03, 0,03), (0,54, 0,37, -0,11, 1,94, -0,36, 0, 2,1, 0,03), (0,544, 0,51, -0,16, 1,9, -0,19, -0,06, 2,16, 0,03), (0,548, 0,65, -0,19, 1,84, -0,01, -0,09, 2,2, 0,03), (0,55, 0,72, -0,2, 1,8, 0,09, -0,1, 2,21, 0,03), (0,552, 0,78, -0,2, 1,76, 0,19, -0,11, 2,21, 0,03), (0,554, 0,85, -0,2, 1,71, 0,29, -0,1, 2,21, 0,03), (0,556, 0,91, -0,19, 1,66, 0,39, -0,1, 2,2, 0,03), (0,558, 0,96, -0,17, 1,61, 0,49, -0,08, 2,19, 0,03), (0,56, 1,02, -0,16, 1,56, 0,59, -0,06, 2,17, 0,03), (0,565, 1,11, -0,11, 1,44, 0,77, 0, 2,11, 0,03), (0,567, 1,14, -0,08, 1,38, 0,86, 0,04, 2,07, 0,03), (0,573, 1,16, -0,1, 1,28, 0,93, 0, 1,99, 0,03), (0,579, 1,17, -0,11, 1,17, 1, -0,03, 1,9, 0,03), (0,585, 1,16, -0,12, 1,06, 1,07, -0,05, 1,8, 0,03), (0,592, 1,15, -0,13, 0,94, 1,12, -0,06, 1,69, 0,03), (0,598, 1,12, -0,12, 0,82, 1,17, -0,06, 1,57, 0,03), (0,602, 1,09, -0,13, 0,74, 1,25, -0,07, 1,47, 0,03), (0,606, 1,07, -0,14, 0,65, 1,39, -0,11, 1,33, 0,03), (0,61, 1,03, -0,15, 0,56, 1,49, -0,14, 1,16, 0,03), (0,613, 1,01, -0,15, 0,52, 1,53, -0,15, 1,06, 0,03), (0,615, 0,98, -0,15, 0,48, 1,56, -0,17, 0,96, 0,03), (0,617, 0,95, -0,16, 0,44, 1,58, -0,18, 0,85, 0,03), (0,619, 0,92, -0,16, 0,41, 1,59, -0,19, 0,74, 0,03), (0,621, 0,89, -0,16, 0,37, 1,59, -0,2, 0,63, 0,03), (0,623, 0,85, -0,16, 0,34, 1,58, -0,21, 0,52, 0,03), (0,625, 0,82, -0,16, 0,31, 1,56, -0,21, 0,41, 0,03), (0,627, 0,78, -0,16, 0,28, 1,53, -0,22, 0,29, 0,03), (0,629, 0,74, -0,16, 0,26, 1,49, -0,22, 0,18, 0,03), (0,631, 0,7, -0,16, 0,23, 1,43, -0,22, 0,08, 0,03), (0,633, 0,66, -0,16, 0,21, 1,37, -0,22, -0,02, 0,03), (0,654, 0,61, -0,15, 0,18, 1,31, -0,18, -0,09, 0,03), (0,735, 0,55, -0,16, 0,19, 1,23, -0,12, -0,13, 0,03), (0,952, 0,5, -0,23, 0,19, 1,18, -0,21, -0,14, 0,03), (1,342, 0,5, -0,32, 0,24, 1,15, -0,21, -0,11, 0,03), (1,41, 0,5, -0,35, 0,33, 1,11, -0,14, -0,05, 0,03), (1,465, 0,48, -0,38, 0,42, 1,03, -0,09, 0, 0,03), (1,513, 0,45, -0,42, 0,49, 0,95, -0,06, 0,06, 0,03), (1,558, 0,42, -0,44, 0,56, 0,88, -0,04, 0,13, 0,03), (1,606, 0,38, -0,47, 0,63, 0,83, -0,03, 0,22, 0,03), (1,65, 0,34, -0,49, 0,68, 0,82, -0,04, 0,32, 0,03), (1,698, 0,28, -0,51, 0,73, 0,8, -0,08, 0,42, 0,03), (1,748, 0,19, -0,51, 0,77, 0,78, -0,12, 0,51, 0,03), (1,8, 0,11, -0,48, 0,8, 0,75, -0,15, 0,61, 0,03), (1,852, 0,04, -0,43, 0,82, 0,74, -0,18, 0,71, 0,03), (1,904, -0,01, -0,36, 0,83, 0,72, -0,19, 0,81, 0,03), (1,967, -0,04, -0,3, 0,83, 0,7, -0,21, 0,91, 0,03), (2,115, -0,05, -0,27, 0,83, 0,68, -0,26, 1, 0,03); s 2,33 | bahn (0, 0,01, -0,48, 1,4, -0,15, 0,06, 2,17, 0), (0,033, 0,01, -0,49, 1,39, -0,13, 0,04, 2,18, 0), (0,067, 0,03, -0,5, 1,38, -0,13, 0,01, 2,18, 0), (0,1, 0,05, -0,51, 1,36, -0,1, -0,04, 2,19, 0), (0,133, 0,1, -0,53, 1,35, -0,11, -0,12, 2,19, 0), (0,167, 0,18, -0,55, 1,35, -0,19, -0,2, 2,17, 0), (0,2, 0,28, -0,56, 1,35, -0,31, -0,34, 2,07, 0), (0,233, 0,46, -0,56, 1,31, -0,26, -0,69, 1,94, 0), (0,267, 0,76, -0,43, 1,21, 0,41, -1,19, 1,68, 0), (0,3, 0,97, -0,09, 1,05, 1,45, -0,91, 1,16, 0), (0,333, 0,91, 0,26, 0,92, 1,83, 0, 0,8, 0), (0,367, 0,73, 0,45, 0,84, 1,47, 1,05, 0,95, 0), (0,4, 0,57, 0,53, 0,78, 0,24, 1,38, 1,08, 0), (0,433, 0,47, 0,54, 0,75, -0,44, 0,82, 0,88, 0), (0,467, 0,41, 0,5, 0,71, -0,55, 0,52, 0,76, 0), (0,5, 0,41, 0,43, 0,67, -0,55, 0,51, 0,73, 0), (0,533, 0,47, 0,37, 0,65, -0,43, 0,71, 0,65, 0), (0,567, 0,61, 0,25, 0,65, 0,01, 0,98, 0,48, 0), (0,6, 0,74, 0,03, 0,72, 0,82, 0,94, 0,42, 0), (0,633, 0,74, -0,19, 0,82, 1,44, 0,44, 0,65, 0), (0,667, 0,68, -0,34, 0,91, 1,62, -0,22, 1,07, 0), (0,7, 0,59, -0,46, 0,98, 1,31, -0,85, 1,5, 0), (0,733, 0,48, -0,55, 1,05, 0,78, -1,16, 1,73, 0), (0,767, 0,38, -0,59, 1,09, 0,4, -1,2, 1,82, 0), (0,8, 0,3, -0,59, 1,12, 0,16, -1,13, 1,91, 0), (0,833, 0,22, -0,58, 1,17, -0,02, -0,98, 2,01, 0), (0,867, 0,15, -0,57, 1,24, -0,15, -0,78, 2,12, 0), (0,9, 0,1, -0,54, 1,3, -0,21, -0,55, 2,21, 0), (0,933, 0,06, -0,52, 1,34, -0,24, -0,35, 2,24, 0), (0,967, 0,03, -0,5, 1,37, -0,25, -0,2, 2,23, 0), (1, 0,02, -0,49, 1,39, -0,24, -0,1, 2,22, 0), (1,033, 0,01, -0,48, 1,39, -0,2, -0,03, 2,21, 0); s 1,03 | bahn (0, -0,07, -0,48, 1,39, -0,16, 0,06, 2,19, 0), (0,033, -0,06, -0,48, 1,39, -0,15, 0,04, 2,19, 0), (0,067, -0,06, -0,5, 1,33, 0, -0,12, 2,21, 0), (0,1, -0,06, -0,5, 1,27, 0,16, -0,3, 2,18, 0), (0,133, -0,05, -0,5, 1,21, 0,35, -0,45, 2,08, 0), (0,167, -0,05, -0,49, 1,17, 0,55, -0,55, 1,91, 0), (0,2, -0,04, -0,48, 1,15, 0,74, -0,6, 1,7, 0), (0,233, 0,02, -0,49, 1,14, 0,89, -0,62, 1,52, 0), (0,267, 0,2, -0,53, 1,12, 1,12, -0,57, 1,42, 0), (0,3, 0,49, -0,51, 1,11, 1,42, -0,39, 1,33, 0), (0,333, 0,74, -0,39, 1,07, 1,67, -0,17, 1,15, 0), (0,367, 0,87, -0,31, 1, 1,8, -0,12, 0,87, 0), (0,4, 0,98, -0,26, 0,94, 1,91, -0,17, 0,76, 0), (0,433, 1,06, -0,2, 0,92, 2,01, -0,08, 0,81, 0), (0,467, 1,1, -0,16, 0,88, 2,04, 0, 0,8, 0), (0,5, 1,09, -0,16, 0,84, 2,04, -0,01, 0,73, 0), (0,533, 1,06, -0,19, 0,81, 2, -0,04, 0,66, 0), (0,567, 1,01, -0,22, 0,79, 1,93, -0,04, 0,62, 0), (0,6, 0,93, -0,23, 0,81, 1,86, 0, 0,71, 0), (0,633, 0,85, -0,24, 0,87, 1,78, 0,01, 0,91, 0), (0,667, 0,75, -0,28, 0,93, 1,65, -0,03, 1,13, 0), (0,7, 0,61, -0,31, 1, 1,48, -0,09, 1,33, 0), (0,733, 0,48, -0,33, 1,05, 1,3, -0,15, 1,51, 0), (0,767, 0,36, -0,36, 1,09, 1,12, -0,23, 1,66, 0), (0,8, 0,24, -0,4, 1,13, 0,94, -0,31, 1,78, 0), (0,833, 0,14, -0,44, 1,17, 0,76, -0,34, 1,9, 0), (0,867, 0,08, -0,46, 1,21, 0,58, -0,33, 2,02, 0), (0,9, 0,03, -0,47, 1,26, 0,39, -0,27, 2,12, 0), (0,933, -0,01, -0,48, 1,3, 0,22, -0,19, 2,18, 0), (0,967, -0,03, -0,49, 1,34, 0,07, -0,09, 2,21, 0), (1, -0,05, -0,48, 1,37, -0,04, 0, 2,2, 0), (1,033, -0,07, -0,48, 1,4, -0,14, 0,08, 2,17, 0); s 1,03 | bahn (0, -0,22, -0,43, 1,4, -0,11, 0,12, 2,17, 0), (0,033, -0,22, -0,43, 1,4, -0,11, 0,12, 2,17, 0), (0,067, -0,23, -0,41, 1,41, -0,05, 0,2, 2,13, 0), (0,1, -0,25, -0,39, 1,43, 0,02, 0,27, 2,08, 0), (0,133, -0,24, -0,35, 1,45, 0,09, 0,36, 2, 0), (0,167, -0,2, -0,3, 1,48, 0,14, 0,52, 1,86, 0), (0,2, -0,13, -0,24, 1,5, 0,15, 0,66, 1,68, 0), (0,233, -0,05, -0,21, 1,51, 0,09, 0,74, 1,55, 0), (0,267, 0,03, -0,2, 1,53, -0,05, 0,75, 1,41, 0), (0,3, 0,12, -0,18, 1,54, -0,22, 0,69, 1,3, 0), (0,333, 0,21, -0,18, 1,56, -0,38, 0,52, 1,26, 0), (0,367, 0,34, -0,23, 1,61, -0,49, 0,21, 1,43, 0), (0,4, 0,58, -0,29, 1,65, -0,36, -0,11, 1,7, 0), (0,433, 0,89, -0,29, 1,58, 0,05, -0,26, 2,05, 0), (0,467, 1,16, -0,24, 1,31, 0,96, -0,2, 2,25, 0), (0,5, 1,23, -0,21, 0,93, 1,89, -0,05, 1,61, 0), (0,533, 1,11, -0,21, 0,67, 2,05, 0, 0,68, 0), (0,567, 1,03, -0,19, 0,56, 1,93, 0,01, 0,32, 0), (0,6, 0,99, -0,16, 0,5, 1,91, 0, 0,27, 0), (0,633, 0,99, -0,16, 0,5, 1,93, -0,11, 0,33, 0), (0,667, 1,02, -0,2, 0,54, 1,98, -0,23, 0,51, 0), (0,7, 1,04, -0,27, 0,62, 1,98, -0,38, 0,75, 0), (0,733, 1,03, -0,35, 0,72, 1,93, -0,51, 1,03, 0), (0,767, 0,98, -0,44, 0,84, 1,79, -0,57, 1,33, 0), (0,8, 0,88, -0,52, 0,97, 1,58, -0,55, 1,62, 0), (0,833, 0,76, -0,57, 1,09, 1,35, -0,5, 1,84, 0), (0,867, 0,63, -0,59, 1,19, 1,1, -0,46, 2,01, 0), (0,9, 0,49, -0,6, 1,27, 0,83, -0,41, 2,15, 0), (0,933, 0,35, -0,59, 1,33, 0,58, -0,34, 2,23, 0), (0,967, 0,21, -0,57, 1,37, 0,36, -0,26, 2,26, 0), (1, 0,08, -0,55, 1,39, 0,17, -0,16, 2,26, 0), (1,033, -0,02, -0,52, 1,41, 0,04, -0,06, 2,25, 0), (1,067, -0,1, -0,49, 1,42, -0,05, 0,02, 2,23, 0), (1,1, -0,15, -0,47, 1,42, -0,09, 0,07, 2,21, 0), (1,133, -0,19, -0,45, 1,42, -0,11, 0,12, 2,19, 0), (1,167, -0,21, -0,44, 1,41, -0,11, 0,13, 2,18, 0), (1,2, -0,22, -0,43, 1,4, -0,11, 0,12, 2,17, 0); s 1,2 | bahn (0, 0,23, -0,44, 1,21, 0,14, -0,37, 1,95, 0,03), (0,075, 0,33, -0,43, 1,22, 0,15, -0,45, 1,95, 0,03), (0,098, 0,43, -0,4, 1,22, 0,18, -0,55, 1,92, 0,03), (0,11, 0,5, -0,37, 1,23, 0,24, -0,63, 1,88, 0,03), (0,121, 0,57, -0,32, 1,23, 0,31, -0,7, 1,83, 0,03), (0,131, 0,62, -0,28, 1,23, 0,4, -0,75, 1,77, 0,03), (0,142, 0,66, -0,23, 1,23, 0,5, -0,78, 1,71, 0,03), (0,152, 0,69, -0,19, 1,22, 0,6, -0,8, 1,66, 0,03), (0,163, 0,72, -0,15, 1,21, 0,7, -0,79, 1,6, 0,03), (0,169, 0,74, -0,11, 1,2, 0,8, -0,77, 1,55, 0,03), (0,173, 0,75, -0,06, 1,19, 0,92, -0,72, 1,51, 0,03), (0,177, 0,76, -0,02, 1,17, 1,04, -0,66, 1,46, 0,03), (0,181, 0,77, 0,03, 1,16, 1,14, -0,58, 1,41, 0,03), (0,185, 0,77, 0,07, 1,15, 1,23, -0,49, 1,35, 0,03), (0,19, 0,77, 0,11, 1,14, 1,31, -0,39, 1,28, 0,03), (0,194, 0,77, 0,16, 1,12, 1,37, -0,28, 1,22, 0,03), (0,198, 0,76, 0,2, 1,11, 1,42, -0,17, 1,15, 0,03), (0,202, 0,75, 0,24, 1,09, 1,45, -0,05, 1,11, 0,03), (0,206, 0,73, 0,27, 1,07, 1,46, 0,07, 1,1, 0,03), (0,21, 0,71, 0,3, 1,04, 1,46, 0,2, 1,07, 0,03), (0,215, 0,69, 0,32, 1,02, 1,44, 0,31, 1,04, 0,03), (0,219, 0,67, 0,34, 0,99, 1,42, 0,43, 1, 0,03), (0,223, 0,64, 0,36, 0,97, 1,38, 0,53, 0,95, 0,03), (0,227, 0,62, 0,37, 0,94, 1,33, 0,62, 0,89, 0,03), (0,231, 0,6, 0,38, 0,92, 1,27, 0,71, 0,83, 0,03), (0,237, 0,58, 0,38, 0,89, 1,21, 0,78, 0,79, 0,03), (0,246, 0,57, 0,37, 0,87, 1,14, 0,85, 0,77, 0,03), (0,254, 0,56, 0,35, 0,84, 1,06, 0,91, 0,74, 0,03), (0,263, 0,55, 0,34, 0,82, 0,97, 0,95, 0,7, 0,03), (0,271, 0,56, 0,33, 0,81, 0,86, 1,01, 0,69, 0,03), (0,277, 0,57, 0,34, 0,8, 0,76, 1,06, 0,7, 0,03), (0,283, 0,58, 0,36, 0,8, 0,65, 1,1, 0,7, 0,03), (0,29, 0,59, 0,38, 0,8, 0,54, 1,12, 0,69, 0,03), (0,296, 0,59, 0,4, 0,8, 0,42, 1,12, 0,67, 0,03), (0,302, 0,59, 0,43, 0,81, 0,31, 1,11, 0,65, 0,03), (0,308, 0,57, 0,46, 0,81, 0,21, 1,1, 0,65, 0,03), (0,315, 0,55, 0,49, 0,82, 0,11, 1,08, 0,65, 0,03), (0,323, 0,51, 0,53, 0,82, -0,01, 1,04, 0,64, 0,03), (0,331, 0,48, 0,57, 0,83, -0,11, 0,99, 0,63, 0,03), (0,346, 0,44, 0,59, 0,84, -0,2, 0,93, 0,62, 0,03), (0,365, 0,39, 0,61, 0,84, -0,28, 0,86, 0,6, 0,03), (0,377, 0,34, 0,62, 0,83, -0,36, 0,79, 0,6, 0,03), (0,39, 0,28, 0,63, 0,83, -0,44, 0,71, 0,61, 0,03), (0,404, 0,23, 0,62, 0,82, -0,5, 0,63, 0,61, 0,03), (0,433, 0,17, 0,6, 0,8, -0,57, 0,56, 0,64, 0,03), (0,492, 0,2, 0,57, 0,75, -0,54, 0,66, 0,64, 0,03), (0,513, 0,24, 0,54, 0,74, -0,48, 0,74, 0,64, 0,03), (0,531, 0,29, 0,52, 0,73, -0,4, 0,82, 0,65, 0,03), (0,558, 0,33, 0,48, 0,72, -0,31, 0,87, 0,65, 0,03), (0,575, 0,38, 0,45, 0,71, -0,21, 0,92, 0,66, 0,03), (0,588, 0,42, 0,41, 0,71, -0,1, 0,95, 0,67, 0,03), (0,598, 0,45, 0,37, 0,7, 0, 0,97, 0,68, 0,03), (0,608, 0,48, 0,32, 0,7, 0,11, 0,98, 0,68, 0,03), (0,617, 0,5, 0,29, 0,7, 0,21, 0,98, 0,68, 0,03), (0,625, 0,52, 0,25, 0,71, 0,31, 0,97, 0,68, 0,03), (0,635, 0,54, 0,21, 0,71, 0,42, 0,95, 0,68, 0,03), (0,654, 0,55, 0,17, 0,72, 0,52, 0,92, 0,69, 0,03), (0,669, 0,56, 0,13, 0,72, 0,62, 0,88, 0,7, 0,03), (0,679, 0,57, 0,09, 0,73, 0,72, 0,83, 0,73, 0,03), (0,69, 0,58, 0,05, 0,74, 0,82, 0,76, 0,75, 0,03), (0,698, 0,58, 0,02, 0,75, 0,9, 0,7, 0,77, 0,03), (0,708, 0,58, -0,02, 0,77, 0,97, 0,63, 0,82, 0,03), (0,717, 0,59, -0,04, 0,78, 1,03, 0,56, 0,86, 0,03), (0,727, 0,58, -0,08, 0,79, 1,08, 0,47, 0,9, 0,03), (0,74, 0,58, -0,11, 0,8, 1,12, 0,39, 0,95, 0,03), (0,758, 0,57, -0,14, 0,82, 1,15, 0,31, 1,01, 0,03), (0,773, 0,56, -0,16, 0,84, 1,16, 0,23, 1,07, 0,03), (0,783, 0,55, -0,19, 0,85, 1,17, 0,15, 1,13, 0,03), (0,794, 0,54, -0,21, 0,87, 1,16, 0,07, 1,2, 0,03), (0,806, 0,53, -0,24, 0,89, 1,14, -0,02, 1,28, 0,03), (0,819, 0,51, -0,26, 0,92, 1,1, -0,09, 1,36, 0,03), (0,829, 0,5, -0,28, 0,94, 1,06, -0,16, 1,42, 0,03), (0,842, 0,48, -0,3, 0,96, 1,01, -0,22, 1,49, 0,03), (0,854, 0,46, -0,32, 0,99, 0,94, -0,28, 1,56, 0,03), (0,867, 0,43, -0,33, 1,01, 0,87, -0,33, 1,62, 0,03), (0,892, 0,41, -0,35, 1,03, 0,8, -0,37, 1,68, 0,03), (0,91, 0,39, -0,36, 1,05, 0,71, -0,4, 1,73, 0,03), (0,925, 0,36, -0,37, 1,08, 0,62, -0,43, 1,78, 0,03), (0,94, 0,34, -0,39, 1,1, 0,53, -0,44, 1,83, 0,03), (0,956, 0,31, -0,4, 1,13, 0,43, -0,45, 1,87, 0,03), (0,981, 0,29, -0,42, 1,16, 0,33, -0,44, 1,91, 0,03), (1,012, 0,26, -0,43, 1,19, 0,23, -0,41, 1,94, 0,03); s 1,03 | bahn (0, 0,23, -0,44, 1,21, 0,14, -0,37, 1,95, 0,03), (0,075, 0,18, -0,47, 1,25, 0,04, -0,37, 1,98, 0,03), (0,096, 0,14, -0,49, 1,29, -0,06, -0,35, 2, 0,03), (0,125, 0,1, -0,49, 1,33, -0,15, -0,3, 2,02, 0,03), (0,148, 0,06, -0,49, 1,38, -0,23, -0,23, 2,03, 0,03), (0,165, 0,03, -0,48, 1,43, -0,31, -0,16, 2,02, 0,03), (0,183, 0,02, -0,45, 1,48, -0,38, -0,08, 2,01, 0,03), (0,202, 0, -0,42, 1,53, -0,44, 0, 1,98, 0,03), (0,24, 0,01, -0,37, 1,58, -0,49, 0,08, 1,92, 0,03), (0,26, 0,03, -0,32, 1,63, -0,52, 0,15, 1,85, 0,03), (0,302, 0,08, -0,24, 1,67, -0,53, 0,19, 1,75, 0,03), (0,323, 0,15, -0,17, 1,71, -0,51, 0,21, 1,69, 0,03), (0,342, 0,21, -0,09, 1,72, -0,48, 0,19, 1,66, 0,03), (0,358, 0,29, -0,02, 1,73, -0,44, 0,16, 1,66, 0,03), (0,383, 0,37, 0,04, 1,72, -0,38, 0,11, 1,7, 0,03), (0,404, 0,46, 0,09, 1,7, -0,29, 0,07, 1,78, 0,03), (0,41, 0,51, 0,1, 1,69, -0,22, 0,04, 1,85, 0,03), (0,419, 0,58, 0,12, 1,66, -0,12, 0, 1,92, 0,03), (0,425, 0,63, 0,14, 1,63, -0,03, -0,02, 1,97, 0,03), (0,431, 0,67, 0,16, 1,6, 0,07, -0,03, 2, 0,03), (0,44, 0,72, 0,17, 1,56, 0,17, -0,04, 2,03, 0,03), (0,45, 0,76, 0,18, 1,52, 0,28, -0,05, 2,06, 0,03), (0,458, 0,79, 0,18, 1,49, 0,38, -0,06, 2,07, 0,03), (0,469, 0,84, 0,18, 1,43, 0,52, -0,06, 2,07, 0,03), (0,473, 0,87, 0,18, 1,38, 0,63, -0,04, 2,06, 0,03), (0,477, 0,89, 0,18, 1,34, 0,73, -0,03, 2,04, 0,03), (0,481, 0,9, 0,18, 1,29, 0,83, -0,01, 2,01, 0,03), (0,485, 0,92, 0,18, 1,24, 0,93, 0, 1,97, 0,03), (0,49, 0,93, 0,18, 1,18, 1,02, 0,01, 1,91, 0,03), (0,494, 0,93, 0,18, 1,13, 1,11, 0,01, 1,85, 0,03), (0,498, 0,93, 0,18, 1,08, 1,19, 0,02, 1,77, 0,03), (0,506, 0,92, 0,17, 1,03, 1,28, 0,04, 1,68, 0,03), (0,517, 0,91, 0,17, 0,98, 1,34, 0,07, 1,59, 0,03), (0,527, 0,9, 0,16, 0,93, 1,4, 0,1, 1,49, 0,03), (0,535, 0,88, 0,16, 0,89, 1,45, 0,12, 1,39, 0,03), (0,542, 0,86, 0,15, 0,84, 1,49, 0,16, 1,27, 0,03), (0,548, 0,84, 0,15, 0,8, 1,51, 0,19, 1,14, 0,03), (0,554, 0,82, 0,14, 0,77, 1,53, 0,21, 1,01, 0,03), (0,56, 0,79, 0,13, 0,74, 1,53, 0,22, 0,88, 0,03), (0,567, 0,77, 0,12, 0,71, 1,51, 0,22, 0,76, 0,03), (0,575, 0,74, 0,12, 0,68, 1,48, 0,24, 0,65, 0,03), (0,583, 0,71, 0,12, 0,65, 1,44, 0,25, 0,54, 0,03), (0,592, 0,68, 0,12, 0,62, 1,39, 0,27, 0,44, 0,03), (0,6, 0,65, 0,12, 0,6, 1,33, 0,28, 0,34, 0,03), (0,621, 0,6, 0,12, 0,57, 1,27, 0,29, 0,26, 0,03), (0,646, 0,55, 0,13, 0,54, 1,19, 0,32, 0,19, 0,03), (0,725, 0,53, 0,14, 0,52, 1,18, 0,4, 0,25, 0,03), (0,756, 0,56, 0,13, 0,54, 1,23, 0,4, 0,34, 0,03), (0,777, 0,59, 0,12, 0,57, 1,28, 0,4, 0,44, 0,03), (0,79, 0,62, 0,11, 0,6, 1,31, 0,4, 0,54, 0,03), (0,802, 0,64, 0,1, 0,63, 1,34, 0,4, 0,65, 0,03), (0,813, 0,67, 0,09, 0,66, 1,35, 0,39, 0,75, 0,03), (0,823, 0,68, 0,08, 0,7, 1,36, 0,38, 0,86, 0,03), (0,833, 0,7, 0,06, 0,73, 1,35, 0,37, 0,97, 0,03), (0,852, 0,72, 0,05, 0,77, 1,34, 0,35, 1,07, 0,03), (0,869, 0,73, 0,04, 0,81, 1,32, 0,33, 1,17, 0,03), (0,879, 0,74, 0,02, 0,85, 1,28, 0,31, 1,28, 0,03), (0,89, 0,74, 0, 0,89, 1,24, 0,28, 1,38, 0,03), (0,9, 0,75, -0,01, 0,93, 1,19, 0,26, 1,48, 0,03), (0,921, 0,74, -0,03, 0,97, 1,13, 0,23, 1,56, 0,03), (0,94, 0,74, -0,06, 1,02, 1,07, 0,19, 1,64, 0,03), (0,954, 0,72, -0,09, 1,07, 1,01, 0,15, 1,72, 0,03), (0,969, 0,7, -0,11, 1,11, 0,93, 0,12, 1,79, 0,03), (0,985, 0,66, -0,14, 1,15, 0,85, 0,07, 1,85, 0,03), (1,002, 0,63, -0,17, 1,19, 0,77, 0,03, 1,9, 0,03), (1,031, 0,59, -0,2, 1,21, 0,68, -0,01, 1,93, 0,03), (1,048, 0,55, -0,23, 1,23, 0,59, -0,05, 1,96, 0,03), (1,065, 0,51, -0,26, 1,24, 0,49, -0,1, 1,98, 0,03), (1,094, 0,46, -0,29, 1,24, 0,4, -0,15, 1,98, 0,03), (1,117, 0,4, -0,32, 1,24, 0,31, -0,21, 1,98, 0,03), (1,142, 0,34, -0,36, 1,23, 0,23, -0,27, 1,97, 0,03), (1,188, 0,26, -0,42, 1,21, 0,17, -0,34, 1,96, 0,03); s 1,2 | bahn (0, 0,23, -0,44, 1,21, 0,14, -0,37, 1,95, 0,03), (0,102, 0,19, -0,45, 1,25, 0,04, -0,4, 1,98, 0,03), (0,16, 0,19, -0,46, 1,27, -0,01, -0,49, 1,99, 0,03), (0,215, 0,25, -0,44, 1,27, 0,05, -0,57, 1,98, 0,03), (0,246, 0,31, -0,4, 1,26, 0,15, -0,6, 1,97, 0,03), (0,275, 0,36, -0,36, 1,25, 0,26, -0,61, 1,96, 0,03), (0,29, 0,41, -0,32, 1,25, 0,36, -0,59, 1,95, 0,03), (0,306, 0,44, -0,28, 1,24, 0,46, -0,57, 1,94, 0,03), (0,331, 0,47, -0,23, 1,24, 0,56, -0,52, 1,92, 0,03), (0,344, 0,49, -0,17, 1,23, 0,65, -0,47, 1,91, 0,03), (0,354, 0,51, -0,12, 1,23, 0,73, -0,4, 1,89, 0,03), (0,367, 0,52, -0,05, 1,23, 0,82, -0,31, 1,87, 0,03), (0,388, 0,52, 0,01, 1,23, 0,87, -0,22, 1,85, 0,03), (0,404, 0,51, 0,08, 1,23, 0,92, -0,11, 1,83, 0,03), (0,415, 0,49, 0,14, 1,23, 0,95, 0,01, 1,81, 0,03), (0,423, 0,47, 0,19, 1,23, 0,96, 0,11, 1,79, 0,03), (0,431, 0,45, 0,24, 1,23, 0,96, 0,21, 1,77, 0,03), (0,446, 0,42, 0,28, 1,22, 0,95, 0,32, 1,76, 0,03), (0,462, 0,39, 0,32, 1,22, 0,92, 0,42, 1,74, 0,03), (0,473, 0,36, 0,36, 1,2, 0,88, 0,53, 1,73, 0,03), (0,481, 0,33, 0,39, 1,19, 0,82, 0,63, 1,71, 0,03), (0,49, 0,3, 0,42, 1,18, 0,75, 0,72, 1,7, 0,03), (0,498, 0,26, 0,44, 1,16, 0,67, 0,81, 1,68, 0,03), (0,51, 0,24, 0,46, 1,15, 0,59, 0,87, 1,67, 0,03), (0,525, 0,21, 0,48, 1,13, 0,5, 0,92, 1,67, 0,03), (0,538, 0,19, 0,49, 1,11, 0,38, 0,96, 1,66, 0,03), (0,546, 0,17, 0,5, 1,09, 0,27, 0,99, 1,65, 0,03), (0,554, 0,15, 0,51, 1,07, 0,15, 1,01, 1,64, 0,03), (0,563, 0,13, 0,52, 1,06, 0,03, 1,01, 1,62, 0,03), (0,573, 0,11, 0,52, 1,04, -0,08, 1, 1,6, 0,03), (0,588, 0,1, 0,53, 1,03, -0,18, 0,97, 1,57, 0,03), (0,602, 0,1, 0,54, 1,01, -0,28, 0,93, 1,53, 0,03), (0,61, 0,09, 0,54, 1, -0,38, 0,88, 1,48, 0,03), (0,619, 0,09, 0,55, 0,99, -0,46, 0,83, 1,43, 0,03), (0,627, 0,08, 0,56, 0,97, -0,53, 0,76, 1,36, 0,03), (0,637, 0,08, 0,57, 0,96, -0,58, 0,7, 1,29, 0,03), (0,656, 0,08, 0,57, 0,95, -0,62, 0,64, 1,21, 0,03), (0,673, 0,08, 0,58, 0,93, -0,65, 0,59, 1,11, 0,03), (0,685, 0,09, 0,58, 0,91, -0,65, 0,54, 1,01, 0,03), (0,698, 0,1, 0,58, 0,89, -0,65, 0,5, 0,9, 0,03), (0,721, 0,13, 0,58, 0,87, -0,61, 0,47, 0,8, 0,03), (0,74, 0,18, 0,57, 0,85, -0,55, 0,46, 0,7, 0,03), (0,75, 0,23, 0,56, 0,84, -0,49, 0,47, 0,62, 0,03), (0,76, 0,28, 0,54, 0,83, -0,41, 0,46, 0,54, 0,03), (0,773, 0,34, 0,52, 0,82, -0,33, 0,46, 0,48, 0,03), (0,79, 0,4, 0,49, 0,81, -0,24, 0,48, 0,43, 0,03), (0,804, 0,48, 0,43, 0,81, -0,13, 0,51, 0,39, 0,03), (0,813, 0,56, 0,36, 0,82, -0,02, 0,55, 0,37, 0,03), (0,819, 0,6, 0,3, 0,83, 0,08, 0,56, 0,36, 0,03), (0,825, 0,64, 0,23, 0,84, 0,18, 0,56, 0,35, 0,03), (0,833, 0,67, 0,14, 0,86, 0,31, 0,54, 0,34, 0,03), (0,844, 0,69, 0,07, 0,87, 0,41, 0,55, 0,36, 0,03), (0,854, 0,69, 0,01, 0,88, 0,52, 0,54, 0,38, 0,03), (0,865, 0,69, -0,06, 0,9, 0,64, 0,52, 0,41, 0,03), (0,871, 0,68, -0,12, 0,91, 0,76, 0,49, 0,47, 0,03), (0,875, 0,67, -0,16, 0,91, 0,86, 0,45, 0,52, 0,03), (0,879, 0,65, -0,2, 0,92, 0,96, 0,39, 0,57, 0,03), (0,883, 0,63, -0,24, 0,93, 1,04, 0,31, 0,63, 0,03), (0,887, 0,61, -0,28, 0,93, 1,12, 0,22, 0,69, 0,03), (0,892, 0,58, -0,32, 0,94, 1,17, 0,11, 0,76, 0,03), (0,896, 0,55, -0,35, 0,94, 1,21, -0,02, 0,82, 0,03), (0,9, 0,51, -0,38, 0,94, 1,22, -0,15, 0,88, 0,03), (0,906, 0,49, -0,4, 0,95, 1,23, -0,25, 0,94, 0,03), (0,913, 0,47, -0,41, 0,96, 1,22, -0,35, 1,01, 0,03), (0,919, 0,45, -0,43, 0,96, 1,2, -0,46, 1,07, 0,03), (0,925, 0,43, -0,44, 0,97, 1,16, -0,56, 1,12, 0,03), (0,931, 0,41, -0,46, 0,97, 1,11, -0,66, 1,18, 0,03), (0,935, 0,39, -0,47, 0,98, 1,04, -0,75, 1,24, 0,03), (0,94, 0,38, -0,48, 0,99, 0,94, -0,85, 1,32, 0,03), (0,944, 0,36, -0,5, 1, 0,81, -0,95, 1,39, 0,03), (0,948, 0,33, -0,51, 1,01, 0,67, -1,02, 1,45, 0,03), (0,952, 0,31, -0,52, 1,02, 0,51, -1,08, 1,48, 0,03), (0,956, 0,28, -0,53, 1,03, 0,34, -1,12, 1,5, 0,03), (0,96, 0,25, -0,54, 1,04, 0,16, -1,13, 1,5, 0,03), (0,965, 0,22, -0,55, 1,05, -0,01, -1,13, 1,48, 0,03), (0,969, 0,19, -0,56, 1,06, -0,13, -1,1, 1,47, 0,03), (0,975, 0,17, -0,56, 1,07, -0,23, -1,07, 1,45, 0,03), (0,981, 0,15, -0,57, 1,08, -0,33, -1,03, 1,43, 0,03), (0,987, 0,13, -0,57, 1,09, -0,42, -0,98, 1,41, 0,03), (0,994, 0,11, -0,57, 1,09, -0,5, -0,92, 1,37, 0,03), (1, 0,08, -0,57, 1,1, -0,58, -0,86, 1,34, 0,03), (1,006, 0,04, -0,57, 1,11, -0,66, -0,76, 1,32, 0,03), (1,012, -0,01, -0,57, 1,12, -0,74, -0,66, 1,29, 0,03), (1,019, -0,05, -0,56, 1,13, -0,8, -0,54, 1,26, 0,03), (1,025, -0,1, -0,55, 1,14, -0,84, -0,42, 1,22, 0,03), (1,031, -0,15, -0,53, 1,15, -0,87, -0,3, 1,18, 0,03), (1,042, -0,19, -0,51, 1,16, -0,88, -0,2, 1,17, 0,03), (1,056, -0,23, -0,48, 1,17, -0,88, -0,09, 1,19, 0,03), (1,071, -0,28, -0,44, 1,18, -0,87, 0,02, 1,21, 0,03), (1,081, -0,31, -0,41, 1,2, -0,85, 0,12, 1,26, 0,03), (1,092, -0,35, -0,36, 1,21, -0,81, 0,22, 1,31, 0,03), (1,104, -0,37, -0,32, 1,23, -0,77, 0,3, 1,36, 0,03), (1,129, -0,39, -0,29, 1,24, -0,73, 0,37, 1,42, 0,03), (1,148, -0,41, -0,25, 1,25, -0,68, 0,41, 1,5, 0,03), (1,165, -0,43, -0,22, 1,27, -0,63, 0,44, 1,59, 0,03), (1,204, -0,44, -0,2, 1,29, -0,59, 0,42, 1,69, 0,03), (1,229, -0,41, -0,25, 1,3, -0,6, 0,33, 1,75, 0,03), (1,254, -0,38, -0,29, 1,3, -0,59, 0,24, 1,8, 0,03), (1,279, -0,34, -0,33, 1,3, -0,56, 0,15, 1,84, 0,03), (1,306, -0,3, -0,36, 1,3, -0,52, 0,06, 1,88, 0,03), (1,335, -0,25, -0,39, 1,3, -0,47, -0,02, 1,92, 0,03), (1,365, -0,19, -0,42, 1,29, -0,4, -0,09, 1,94, 0,03), (1,396, -0,13, -0,43, 1,29, -0,32, -0,15, 1,96, 0,03), (1,431, -0,05, -0,44, 1,28, -0,23, -0,2, 1,96, 0,03), (1,473, 0,03, -0,44, 1,26, -0,13, -0,22, 1,96, 0,03), (1,523, 0,12, -0,42, 1,25, -0,03, -0,21, 1,96, 0,03), (1,565, 0,2, -0,41, 1,22, 0,06, -0,25, 1,94, 0,03), (1,625, 0,25, -0,42, 1,21, 0,12, -0,33, 1,94, 0,03); s 1,7 | bahn (0, -0,06, -0,48, 1,39, -0,16, 0,05, 2,19, 0), (0,033, -0,05, -0,49, 1,38, -0,14, 0,02, 2,19, 0), (0,067, -0,05, -0,5, 1,32, 0,03, -0,16, 2,21, 0), (0,1, -0,04, -0,51, 1,24, 0,22, -0,36, 2,15, 0), (0,133, -0,04, -0,51, 1,17, 0,42, -0,54, 2,01, 0), (0,167, -0,03, -0,5, 1,12, 0,64, -0,63, 1,79, 0), (0,2, -0,02, -0,48, 1,09, 0,81, -0,66, 1,53, 0), (0,233, 0,04, -0,5, 1,08, 0,95, -0,65, 1,33, 0), (0,267, 0,22, -0,53, 1,06, 1,17, -0,57, 1,2, 0), (0,3, 0,5, -0,5, 1,03, 1,45, -0,37, 1,08, 0), (0,333, 0,74, -0,38, 0,98, 1,66, -0,14, 0,88, 0), (0,367, 0,86, -0,3, 0,91, 1,75, -0,11, 0,61, 0), (0,4, 0,96, -0,26, 0,86, 1,86, -0,17, 0,51, 0), (0,433, 1,05, -0,19, 0,83, 1,97, -0,08, 0,56, 0), (0,467, 1,08, -0,15, 0,79, 2, 0, 0,56, 0), (0,5, 1,07, -0,16, 0,75, 1,99, -0,02, 0,5, 0), (0,533, 1,04, -0,19, 0,72, 1,94, -0,05, 0,42, 0), (0,567, 0,98, -0,22, 0,71, 1,86, -0,06, 0,38, 0), (0,6, 0,9, -0,23, 0,73, 1,79, 0, 0,45, 0), (0,633, 0,82, -0,24, 0,78, 1,74, 0,02, 0,64, 0), (0,667, 0,73, -0,27, 0,85, 1,65, -0,01, 0,87, 0), (0,7, 0,6, -0,3, 0,92, 1,51, -0,06, 1,09, 0), (0,733, 0,47, -0,32, 0,98, 1,37, -0,14, 1,29, 0), (0,767, 0,36, -0,36, 1,02, 1,21, -0,25, 1,46, 0), (0,8, 0,25, -0,4, 1,07, 1,04, -0,35, 1,61, 0), (0,833, 0,16, -0,44, 1,12, 0,85, -0,4, 1,78, 0), (0,867, 0,1, -0,46, 1,17, 0,66, -0,39, 1,94, 0), (0,9, 0,05, -0,48, 1,22, 0,45, -0,33, 2,08, 0), (0,933, 0,01, -0,49, 1,28, 0,26, -0,23, 2,17, 0), (0,967, -0,02, -0,49, 1,33, 0,09, -0,11, 2,2, 0), (1, -0,04, -0,48, 1,37, -0,04, 0, 2,2, 0), (1,033, -0,06, -0,48, 1,4, -0,14, 0,08, 2,17, 0); s 1,03 | bahn (0, 0,34, -0,25, 1,14, 0,65, -0,92, 1,76, 0), (0,033, 0,31, -0,3, 1,13, 0,77, -0,92, 1,71, 0), (0,067, 0,23, -0,37, 1,09, 0,96, -0,92, 1,4, 0), (0,1, 0,15, -0,34, 1,06, 0,93, -0,87, 0,84, 0), (0,133, 0,11, -0,38, 1,23, 0,91, -0,38, 0,69, 0), (0,167, 0,02, -0,58, 1,22, 0,95, -0,45, 1, 0), (0,2, 0,05, -0,59, 1,21, 0,98, -0,45, 1, 0), (0,233, 0,3, -0,52, 1,22, 1,17, -0,25, 0,91, 0), (0,267, 0,66, -0,25, 1,2, 1,46, -0,02, 0,72, 0), (0,3, 0,78, -0,08, 1,19, 1,57, 0, 0,64, 0), (0,333, 0,78, -0,08, 1,19, 1,57, 0, 0,64, 0), (0,367, 0,78, -0,08, 1,19, 1,57, -0,01, 0,64, 0), (0,4, 0,76, -0,1, 1,18, 1,54, -0,18, 0,62, 0), (0,433, 0,71, -0,13, 1,15, 1,43, -0,51, 0,65, 0), (0,467, 0,63, -0,16, 1,14, 1,25, -0,83, 0,84, 0), (0,5, 0,53, -0,2, 1,14, 1,03, -1,01, 1,17, 0), (0,533, 0,44, -0,23, 1,14, 0,83, -1,03, 1,49, 0), (0,567, 0,37, -0,25, 1,14, 0,7, -0,96, 1,69, 0), (0,6, 0,34, -0,25, 1,14, 0,65, -0,92, 1,76, 0); s 0,6 |
| held:FIGHTER:halberd | bahn (0, 0,26, -0,24, 1,26, 0,19, -0,3, 2,59, 0, 0,21, -0,28, 2,23, 0,19, -0,3, 2,59, 0,02, 0,38, -0,32, 2,26, 0,3, -0,3, 2,29, 0,01, 0,3, -0,3, 2,29, 0,41, -0,33, 2,4, 0,01, 0,41, -0,33, 2,4, 0,33, -0,32, 2,54, 0,01, 0,33, -0,32, 2,54, 0,39, -0,34, 2,58, 0,01, 0,22, -0,3, 2,4, 0,41, -0,33, 2,4, 0,01, 0,18, -0,29, 2,39, 0,03, -0,26, 2,39, 0,01), (0,106, 0,27, -0,26, 1,21, 0,24, -0,38, 2,55, 0, 0,25, -0,35, 2,19, 0,24, -0,38, 2,55, 0,02, 0,42, -0,37, 2,21, 0,34, -0,36, 2,25, 0,01, 0,34, -0,36, 2,25, 0,46, -0,39, 2,35, 0,01, 0,46, -0,39, 2,35, 0,38, -0,39, 2,5, 0,01, 0,38, -0,39, 2,5, 0,44, -0,41, 2,53, 0,01, 0,26, -0,36, 2,35, 0,46, -0,39, 2,35, 0,01, 0,22, -0,36, 2,35, 0,08, -0,34, 2,35, 0,01), (0,154, 0,28, -0,27, 1,17, 0,29, -0,44, 2,5, 0, 0,29, -0,4, 2,14, 0,29, -0,44, 2,5, 0,02, 0,47, -0,42, 2,15, 0,39, -0,42, 2,19, 0,01, 0,39, -0,42, 2,19, 0,51, -0,45, 2,29, 0,01, 0,51, -0,45, 2,29, 0,43, -0,45, 2,44, 0,01, 0,43, -0,45, 2,44, 0,5, -0,47, 2,47, 0,01, 0,31, -0,42, 2,3, 0,51, -0,45, 2,29, 0,01, 0,27, -0,41, 2,3, 0,12, -0,4, 2,3, 0,01), (0,188, 0,28, -0,28, 1,12, 0,35, -0,5, 2,44, 0, 0,33, -0,44, 2,09, 0,35, -0,5, 2,44, 0,02, 0,51, -0,46, 2,09, 0,44, -0,46, 2,13, 0,01, 0,44, -0,46, 2,13, 0,56, -0,49, 2,23, 0,01, 0,56, -0,49, 2,23, 0,49, -0,51, 2,38, 0,01, 0,49, -0,51, 2,38, 0,56, -0,52, 2,41, 0,01, 0,36, -0,47, 2,25, 0,56, -0,49, 2,23, 0,01, 0,32, -0,46, 2,25, 0,18, -0,44, 2,26, 0,01), (0,215, 0,29, -0,29, 1,08, 0,42, -0,56, 2,39, 0, 0,38, -0,48, 2,04, 0,42, -0,56, 2,39, 0,02, 0,56, -0,51, 2,03, 0,49, -0,51, 2,08, 0,01, 0,49, -0,51, 2,08, 0,62, -0,54, 2,17, 0,01, 0,62, -0,54, 2,17, 0,55, -0,56, 2,32, 0,01, 0,55, -0,56, 2,32, 0,62, -0,58, 2,35, 0,01, 0,42, -0,52, 2,19, 0,62, -0,54, 2,17, 0,01, 0,38, -0,51, 2,2, 0,24, -0,49, 2,22, 0,01), (0,235, 0,3, -0,29, 1,05, 0,48, -0,61, 2,34, 0, 0,43, -0,52, 1,99, 0,48, -0,61, 2,34, 0,02, 0,61, -0,55, 1,98, 0,53, -0,55, 2,03, 0,01, 0,53, -0,55, 2,03, 0,67, -0,59, 2,11, 0,01, 0,67, -0,59, 2,11, 0,61, -0,62, 2,26, 0,01, 0,61, -0,62, 2,26, 0,68, -0,63, 2,29, 0,01, 0,47, -0,57, 2,14, 0,67, -0,59, 2,11, 0,01, 0,43, -0,56, 2,15, 0,29, -0,54, 2,18, 0,01), (0,254, 0,31, -0,3, 1,02, 0,54, -0,67, 2,28, 0, 0,48, -0,57, 1,94, 0,54, -0,67, 2,28, 0,02, 0,65, -0,6, 1,92, 0,58, -0,6, 1,97, 0,01, 0,58, -0,6, 1,97, 0,72, -0,65, 2,05, 0,01, 0,72, -0,65, 2,05, 0,66, -0,68, 2,2, 0,01, 0,66, -0,68, 2,2, 0,74, -0,7, 2,22, 0,01, 0,52, -0,62, 2,09, 0,72, -0,65, 2,05, 0,01, 0,48, -0,62, 2,1, 0,34, -0,59, 2,13, 0,01), (0,271, 0,32, -0,3, 0,98, 0,59, -0,74, 2,22, 0, 0,52, -0,62, 1,89, 0,59, -0,74, 2,22, 0,02, 0,69, -0,66, 1,86, 0,62, -0,66, 1,91, 0,01, 0,62, -0,66, 1,91, 0,76, -0,71, 1,98, 0,01, 0,76, -0,71, 1,98, 0,71, -0,75, 2,14, 0,01, 0,71, -0,75, 2,14, 0,78, -0,77, 2,15, 0,01, 0,57, -0,68, 2,03, 0,76, -0,71, 1,98, 0,01, 0,53, -0,67, 2,04, 0,39, -0,65, 2,08, 0,01), (0,285, 0,33, -0,31, 0,95, 0,62, -0,82, 2,16, 0, 0,55, -0,68, 1,83, 0,62, -0,82, 2,16, 0,02, 0,72, -0,72, 1,8, 0,65, -0,72, 1,85, 0,01, 0,65, -0,72, 1,85, 0,79, -0,78, 1,91, 0,01, 0,79, -0,78, 1,91, 0,74, -0,82, 2,07, 0,01, 0,74, -0,82, 2,07, 0,82, -0,85, 2,08, 0,01, 0,6, -0,75, 1,97, 0,79, -0,78, 1,91, 0,01, 0,56, -0,74, 1,98, 0,43, -0,72, 2,03, 0,01), (0,298, 0,34, -0,32, 0,92, 0,65, -0,89, 2,1, 0, 0,57, -0,74, 1,78, 0,65, -0,89, 2,1, 0,02, 0,74, -0,77, 1,74, 0,67, -0,78, 1,79, 0,01, 0,67, -0,78, 1,79, 0,81, -0,84, 1,85, 0,01, 0,81, -0,84, 1,85, 0,77, -0,89, 2, 0,01, 0,77, -0,89, 2, 0,84, -0,92, 2,01, 0,01, 0,62, -0,81, 1,92, 0,81, -0,84, 1,85, 0,01, 0,59, -0,8, 1,93, 0,45, -0,78, 1,98, 0,01), (0,308, 0,34, -0,33, 0,9, 0,68, -0,96, 2,03, 0, 0,59, -0,79, 1,73, 0,68, -0,96, 2,03, 0,02, 0,76, -0,83, 1,68, 0,7, -0,83, 1,74, 0,01, 0,7, -0,83, 1,74, 0,83, -0,9, 1,78, 0,01, 0,83, -0,9, 1,78, 0,8, -0,96, 1,93, 0,01, 0,8, -0,96, 1,93, 0,87, -0,99, 1,94, 0,01, 0,65, -0,87, 1,86, 0,83, -0,9, 1,78, 0,01, 0,62, -0,86, 1,87, 0,48, -0,84, 1,93, 0,01), (0,319, 0,35, -0,33, 0,88, 0,71, -1,03, 1,96, 0, 0,62, -0,84, 1,67, 0,71, -1,03, 1,96, 0,02, 0,78, -0,88, 1,61, 0,72, -0,89, 1,67, 0,01, 0,72, -0,89, 1,67, 0,86, -0,97, 1,71, 0,01, 0,86, -0,97, 1,71, 0,82, -1,03, 1,86, 0,01, 0,82, -1,03, 1,86, 0,9, -1,06, 1,86, 0,01, 0,68, -0,93, 1,79, 0,86, -0,97, 1,71, 0,01, 0,64, -0,92, 1,81, 0,51, -0,9, 1,87, 0,01), (0,329, 0,36, -0,34, 0,85, 0,74, -1,1, 1,89, 0, 0,63, -0,89, 1,61, 0,74, -1,1, 1,89, 0,02, 0,8, -0,94, 1,54, 0,74, -0,94, 1,6, 0,01, 0,74, -0,94, 1,6, 0,87, -1,03, 1,63, 0,01, 0,87, -1,03, 1,63, 0,84, -1,09, 1,78, 0,01, 0,84, -1,09, 1,78, 0,91, -1,13, 1,78, 0,01, 0,7, -0,99, 1,72, 0,87, -1,03, 1,63, 0,01, 0,66, -0,98, 1,74, 0,53, -0,96, 1,81, 0,01), (0,34, 0,36, -0,34, 0,83, 0,76, -1,17, 1,8, 0, 0,65, -0,95, 1,54, 0,76, -1,17, 1,8, 0,02, 0,81, -0,99, 1,46, 0,76, -1, 1,53, 0,01, 0,76, -1, 1,53, 0,89, -1,09, 1,55, 0,01, 0,89, -1,09, 1,55, 0,87, -1,16, 1,69, 0,01, 0,87, -1,16, 1,69, 0,94, -1,2, 1,68, 0,01, 0,72, -1,05, 1,65, 0,89, -1,09, 1,55, 0,01, 0,69, -1,05, 1,67, 0,56, -1,02, 1,74, 0,01), (0,35, 0,37, -0,35, 0,8, 0,79, -1,24, 1,71, 0, 0,68, -1, 1,46, 0,79, -1,24, 1,71, 0,02, 0,83, -1,04, 1,38, 0,78, -1,05, 1,45, 0,01, 0,78, -1,05, 1,45, 0,91, -1,15, 1,46, 0,01, 0,91, -1,15, 1,46, 0,89, -1,23, 1,6, 0,01, 0,89, -1,23, 1,6, 0,96, -1,26, 1,58, 0,01, 0,74, -1,11, 1,56, 0,91, -1,15, 1,46, 0,01, 0,71, -1,11, 1,58, 0,59, -1,08, 1,66, 0,01), (0,36, 0,38, -0,35, 0,78, 0,81, -1,31, 1,61, 0, 0,69, -1,05, 1,39, 0,81, -1,31, 1,61, 0,02, 0,84, -1,09, 1,3, 0,79, -1,1, 1,36, 0,01, 0,79, -1,1, 1,36, 0,92, -1,2, 1,36, 0,01, 0,92, -1,2, 1,36, 0,9, -1,29, 1,5, 0,01, 0,9, -1,29, 1,5, 0,97, -1,33, 1,48, 0,01, 0,76, -1,17, 1,48, 0,92, -1,2, 1,36, 0,01, 0,73, -1,16, 1,5, 0,61, -1,14, 1,59, 0,01), (0,373, 0,39, -0,36, 0,76, 0,84, -1,36, 1,52, 0, 0,72, -1,09, 1,32, 0,84, -1,36, 1,52, 0,02, 0,86, -1,13, 1,21, 0,81, -1,15, 1,29, 0,01, 0,81, -1,15, 1,29, 0,94, -1,25, 1,27, 0,01, 0,94, -1,25, 1,27, 0,92, -1,34, 1,4, 0,01, 0,92, -1,34, 1,4, 0,99, -1,38, 1,38, 0,01, 0,78, -1,22, 1,4, 0,94, -1,25, 1,27, 0,01, 0,75, -1,21, 1,42, 0,64, -1,19, 1,52, 0,01), (0,388, 0,4, -0,36, 0,75, 0,87, -1,41, 1,45, 0, 0,75, -1,12, 1,26, 0,87, -1,41, 1,45, 0,02, 0,88, -1,16, 1,14, 0,84, -1,18, 1,22, 0,01, 0,84, -1,18, 1,22, 0,96, -1,28, 1,19, 0,01, 0,96, -1,28, 1,19, 0,95, -1,38, 1,32, 0,01, 0,95, -1,38, 1,32, 1,02, -1,42, 1,29, 0,01, 0,82, -1,25, 1,33, 0,96, -1,28, 1,19, 0,01, 0,79, -1,25, 1,36, 0,69, -1,23, 1,46, 0,01), (0,417, 0,44, -0,37, 0,76, 0,91, -1,47, 1,38, 0, 0,79, -1,17, 1,22, 0,91, -1,47, 1,38, 0,02, 0,9, -1,22, 1,09, 0,87, -1,23, 1,17, 0,01, 0,87, -1,23, 1,17, 0,98, -1,34, 1,12, 0,01, 0,98, -1,34, 1,12, 0,98, -1,45, 1,25, 0,01, 0,98, -1,45, 1,25, 1,03, -1,49, 1,22, 0,01, 0,85, -1,31, 1,28, 0,98, -1,34, 1,12, 0,01, 0,83, -1,3, 1,31, 0,74, -1,27, 1,42, 0,01), (0,45, 0,5, -0,4, 0,81, 0,88, -1,5, 1,48, 0, 0,78, -1,21, 1,3, 0,88, -1,5, 1,48, 0,02, 0,89, -1,27, 1,17, 0,86, -1,28, 1,25, 0,01, 0,86, -1,28, 1,25, 0,96, -1,4, 1,21, 0,01, 0,96, -1,4, 1,21, 0,95, -1,49, 1,35, 0,01, 0,95, -1,49, 1,35, 1, -1,54, 1,31, 0,01, 0,84, -1,35, 1,37, 0,96, -1,4, 1,21, 0,01, 0,81, -1,34, 1,4, 0,73, -1,3, 1,51, 0,01), (0,467, 0,53, -0,42, 0,86, 0,85, -1,51, 1,57, 0, 0,76, -1,22, 1,38, 0,85, -1,51, 1,57, 0,02, 0,88, -1,29, 1,26, 0,84, -1,29, 1,33, 0,01, 0,84, -1,29, 1,33, 0,94, -1,41, 1,3, 0,01, 0,94, -1,41, 1,3, 0,92, -1,51, 1,44, 0,01, 0,92, -1,51, 1,44, 0,97, -1,56, 1,41, 0,01, 0,81, -1,36, 1,45, 0,94, -1,41, 1,3, 0,01, 0,79, -1,34, 1,48, 0,7, -1,3, 1,58, 0,01), (0,477, 0,55, -0,43, 0,89, 0,79, -1,51, 1,66, 0, 0,72, -1,22, 1,46, 0,79, -1,51, 1,66, 0,02, 0,84, -1,29, 1,34, 0,8, -1,29, 1,42, 0,01, 0,8, -1,29, 1,42, 0,9, -1,42, 1,4, 0,01, 0,9, -1,42, 1,4, 0,87, -1,51, 1,54, 0,01, 0,87, -1,51, 1,54, 0,92, -1,56, 1,51, 0,01, 0,76, -1,35, 1,53, 0,9, -1,42, 1,4, 0,01, 0,74, -1,34, 1,56, 0,64, -1,29, 1,66, 0,01), (0,488, 0,56, -0,45, 0,93, 0,73, -1,5, 1,75, 0, 0,68, -1,21, 1,53, 0,73, -1,5, 1,75, 0,02, 0,81, -1,3, 1,43, 0,76, -1,29, 1,5, 0,01, 0,76, -1,29, 1,5, 0,85, -1,42, 1,49, 0,01, 0,85, -1,42, 1,49, 0,82, -1,51, 1,63, 0,01, 0,82, -1,51, 1,63, 0,87, -1,56, 1,61, 0,01, 0,72, -1,35, 1,62, 0,85, -1,42, 1,49, 0,01, 0,69, -1,33, 1,64, 0,59, -1,28, 1,73, 0,01), (0,498, 0,57, -0,46, 0,97, 0,67, -1,48, 1,83, 0, 0,64, -1,2, 1,6, 0,67, -1,48, 1,83, 0,02, 0,77, -1,29, 1,51, 0,72, -1,29, 1,58, 0,01, 0,72, -1,29, 1,58, 0,81, -1,42, 1,58, 0,01, 0,81, -1,42, 1,58, 0,76, -1,5, 1,72, 0,01, 0,76, -1,5, 1,72, 0,81, -1,55, 1,7, 0,01, 0,67, -1,34, 1,7, 0,81, -1,42, 1,58, 0,01, 0,64, -1,32, 1,72, 0,53, -1,26, 1,8, 0,01), (0,508, 0,58, -0,49, 1, 0,59, -1,46, 1,92, 0, 0,59, -1,2, 1,67, 0,59, -1,46, 1,92, 0,02, 0,72, -1,29, 1,6, 0,67, -1,28, 1,66, 0,01, 0,67, -1,28, 1,66, 0,76, -1,42, 1,68, 0,01, 0,76, -1,42, 1,68, 0,7, -1,49, 1,82, 0,01, 0,7, -1,49, 1,82, 0,75, -1,54, 1,81, 0,01, 0,61, -1,33, 1,78, 0,76, -1,42, 1,68, 0,01, 0,58, -1,31, 1,79, 0,47, -1,24, 1,87, 0,01), (0,517, 0,58, -0,49, 1,05, 0,53, -1,41, 2,02, 0, 0,54, -1,17, 1,76, 0,53, -1,41, 2,02, 0,02, 0,68, -1,27, 1,7, 0,62, -1,25, 1,76, 0,01, 0,62, -1,25, 1,76, 0,71, -1,38, 1,79, 0,01, 0,71, -1,38, 1,79, 0,64, -1,44, 1,92, 0,01, 0,64, -1,44, 1,92, 0,69, -1,5, 1,92, 0,01, 0,55, -1,29, 1,87, 0,71, -1,38, 1,79, 0,01, 0,52, -1,27, 1,88, 0,41, -1,2, 1,94, 0,01), (0,525, 0,58, -0,49, 1,1, 0,46, -1,36, 2,11, 0, 0,49, -1,13, 1,84, 0,46, -1,36, 2,11, 0,02, 0,64, -1,23, 1,79, 0,57, -1,21, 1,85, 0,01, 0,57, -1,21, 1,85, 0,65, -1,34, 1,89, 0,01, 0,65, -1,34, 1,89, 0,58, -1,4, 2,02, 0,01, 0,58, -1,4, 2,02, 0,63, -1,45, 2,03, 0,01, 0,49, -1,24, 1,95, 0,65, -1,34, 1,89, 0,01, 0,46, -1,22, 1,97, 0,34, -1,15, 2,01, 0,01), (0,533, 0,58, -0,49, 1,14, 0,39, -1,3, 2,19, 0, 0,44, -1,08, 1,91, 0,39, -1,3, 2,19, 0,02, 0,59, -1,19, 1,88, 0,52, -1,17, 1,93, 0,01, 0,52, -1,17, 1,93, 0,6, -1,3, 1,98, 0,01, 0,6, -1,3, 1,98, 0,51, -1,34, 2,12, 0,01, 0,51, -1,34, 2,12, 0,56, -1,4, 2,13, 0,01, 0,43, -1,19, 2,03, 0,6, -1,3, 1,98, 0,01, 0,4, -1,17, 2,04, 0,28, -1,1, 2,08, 0,01), (0,54, 0,58, -0,49, 1,18, 0,33, -1,24, 2,27, 0, 0,39, -1,04, 1,98, 0,33, -1,24, 2,27, 0,02, 0,54, -1,14, 1,96, 0,47, -1,12, 2, 0,01, 0,47, -1,12, 2, 0,55, -1,24, 2,07, 0,01, 0,55, -1,24, 2,07, 0,45, -1,28, 2,2, 0,01, 0,45, -1,28, 2,2, 0,5, -1,34, 2,22, 0,01, 0,38, -1,14, 2,1, 0,55, -1,24, 2,07, 0,01, 0,35, -1,12, 2,11, 0,22, -1,04, 2,14, 0,01), (0,546, 0,57, -0,49, 1,23, 0,26, -1,17, 2,34, 0, 0,34, -0,99, 2,04, 0,26, -1,17, 2,34, 0,02, 0,49, -1,09, 2,04, 0,41, -1,07, 2,07, 0,01, 0,41, -1,07, 2,07, 0,49, -1,18, 2,15, 0,01, 0,49, -1,18, 2,15, 0,39, -1,21, 2,28, 0,01, 0,39, -1,21, 2,28, 0,44, -1,27, 2,3, 0,01, 0,32, -1,08, 2,17, 0,49, -1,18, 2,15, 0,01, 0,29, -1,06, 2,17, 0,16, -0,98, 2,18, 0,01), (0,552, 0,56, -0,48, 1,27, 0,19, -1,1, 2,4, 0, 0,29, -0,93, 2,09, 0,19, -1,1, 2,4, 0,02, 0,44, -1,03, 2,11, 0,36, -1,01, 2,14, 0,01, 0,36, -1,01, 2,14, 0,43, -1,12, 2,23, 0,01, 0,43, -1,12, 2,23, 0,33, -1,14, 2,35, 0,01, 0,33, -1,14, 2,35, 0,38, -1,2, 2,38, 0,01, 0,26, -1,02, 2,23, 0,43, -1,12, 2,23, 0,01, 0,23, -0,99, 2,23, 0,1, -0,92, 2,23, 0,01), (0,558, 0,55, -0,47, 1,3, 0,12, -1,02, 2,45, 0, 0,24, -0,87, 2,14, 0,12, -1,02, 2,45, 0,02, 0,39, -0,97, 2,17, 0,31, -0,95, 2,19, 0,01, 0,31, -0,95, 2,19, 0,37, -1,05, 2,3, 0,01, 0,37, -1,05, 2,3, 0,26, -1,07, 2,41, 0,01, 0,26, -1,07, 2,41, 0,31, -1,12, 2,45, 0,01, 0,2, -0,95, 2,28, 0,37, -1,05, 2,3, 0,01, 0,17, -0,93, 2,28, 0,04, -0,86, 2,27, 0,01), (0,565, 0,54, -0,46, 1,34, 0,05, -0,94, 2,49, 0, 0,18, -0,81, 2,18, 0,05, -0,94, 2,49, 0,02, 0,33, -0,91, 2,23, 0,25, -0,88, 2,25, 0,01, 0,25, -0,88, 2,25, 0,31, -0,98, 2,36, 0,01, 0,31, -0,98, 2,36, 0,19, -0,99, 2,47, 0,01, 0,19, -0,99, 2,47, 0,24, -1,04, 2,51, 0,01, 0,14, -0,88, 2,33, 0,31, -0,98, 2,36, 0,01, 0,11, -0,86, 2,32, -0,02, -0,79, 2,3, 0,01), (0,571, 0,53, -0,46, 1,38, -0,02, -0,85, 2,53, 0, 0,13, -0,75, 2,22, -0,02, -0,85, 2,53, 0,02, 0,27, -0,84, 2,28, 0,19, -0,81, 2,29, 0,01, 0,19, -0,81, 2,29, 0,25, -0,9, 2,41, 0,01, 0,25, -0,9, 2,41, 0,12, -0,9, 2,52, 0,01, 0,12, -0,9, 2,52, 0,17, -0,95, 2,57, 0,01, 0,08, -0,8, 2,37, 0,25, -0,9, 2,41, 0,01, 0,04, -0,79, 2,36, -0,08, -0,72, 2,32, 0,01), (0,577, 0,52, -0,45, 1,41, -0,09, -0,76, 2,57, 0, 0,07, -0,68, 2,26, -0,09, -0,76, 2,57, 0,02, 0,22, -0,76, 2,33, 0,13, -0,73, 2,33, 0,01, 0,13, -0,73, 2,33, 0,18, -0,81, 2,47, 0,01, 0,18, -0,81, 2,47, 0,05, -0,81, 2,56, 0,01, 0,05, -0,81, 2,56, 0,09, -0,85, 2,62, 0,01, 0,02, -0,72, 2,4, 0,18, -0,81, 2,47, 0,01, -0,02, -0,7, 2,39, -0,14, -0,64, 2,34, 0,01), (0,583, 0,51, -0,44, 1,45, -0,16, -0,66, 2,59, 0, 0,02, -0,6, 2,28, -0,16, -0,66, 2,59, 0,02, 0,16, -0,68, 2,37, 0,07, -0,65, 2,37, 0,01, 0,07, -0,65, 2,37, 0,12, -0,72, 2,51, 0,01, 0,12, -0,72, 2,51, -0,02, -0,71, 2,6, 0,01, -0,02, -0,71, 2,6, 0,02, -0,75, 2,66, 0,01, -0,04, -0,64, 2,43, 0,12, -0,72, 2,51, 0,01, -0,08, -0,62, 2,41, -0,2, -0,56, 2,35, 0,01), (0,59, 0,49, -0,43, 1,48, -0,23, -0,56, 2,6, 0, -0,03, -0,53, 2,3, -0,23, -0,56, 2,6, 0,02, 0,1, -0,6, 2,4, 0,02, -0,57, 2,39, 0,01, 0,02, -0,57, 2,39, 0,05, -0,63, 2,54, 0,01, 0,05, -0,63, 2,54, -0,09, -0,61, 2,62, 0,01, -0,09, -0,61, 2,62, -0,05, -0,65, 2,68, 0,01, -0,11, -0,55, 2,45, 0,05, -0,63, 2,54, 0,01, -0,14, -0,54, 2,43, -0,25, -0,48, 2,36, 0,01), (0,596, 0,48, -0,42, 1,51, -0,3, -0,46, 2,6, 0, -0,09, -0,45, 2,31, -0,3, -0,46, 2,6, 0,02, 0,04, -0,52, 2,42, -0,04, -0,49, 2,41, 0,01, -0,04, -0,49, 2,41, -0,01, -0,54, 2,56, 0,01, -0,01, -0,54, 2,56, -0,16, -0,51, 2,63, 0,01, -0,16, -0,51, 2,63, -0,13, -0,54, 2,7, 0,01, -0,17, -0,47, 2,45, -0,01, -0,54, 2,56, 0,01, -0,2, -0,45, 2,43, -0,31, -0,4, 2,35, 0,01), (0,602, 0,46, -0,41, 1,54, -0,36, -0,37, 2,6, 0, -0,14, -0,38, 2,31, -0,36, -0,37, 2,6, 0,02, -0,02, -0,43, 2,44, -0,1, -0,41, 2,42, 0,01, -0,1, -0,41, 2,42, -0,08, -0,44, 2,57, 0,01, -0,08, -0,44, 2,57, -0,23, -0,41, 2,64, 0,01, -0,23, -0,41, 2,64, -0,2, -0,43, 2,71, 0,01, -0,23, -0,38, 2,45, -0,08, -0,44, 2,57, 0,01, -0,26, -0,37, 2,43, -0,36, -0,32, 2,34, 0,01), (0,608, 0,45, -0,4, 1,57, -0,42, -0,27, 2,58, 0, -0,19, -0,31, 2,31, -0,42, -0,27, 2,58, 0,02, -0,07, -0,36, 2,44, -0,15, -0,33, 2,42, 0,01, -0,15, -0,33, 2,42, -0,14, -0,35, 2,57, 0,01, -0,14, -0,35, 2,57, -0,29, -0,32, 2,63, 0,01, -0,29, -0,32, 2,63, -0,26, -0,33, 2,7, 0,01, -0,28, -0,3, 2,44, -0,14, -0,35, 2,57, 0,01, -0,31, -0,28, 2,42, -0,41, -0,24, 2,32, 0,01), (0,615, 0,44, -0,39, 1,6, -0,48, -0,18, 2,56, 0, -0,23, -0,23, 2,3, -0,48, -0,18, 2,56, 0,02, -0,13, -0,28, 2,44, -0,2, -0,25, 2,41, 0,01, -0,2, -0,25, 2,41, -0,2, -0,26, 2,57, 0,01, -0,2, -0,26, 2,57, -0,35, -0,22, 2,61, 0,01, -0,35, -0,22, 2,61, -0,33, -0,23, 2,69, 0,01, -0,33, -0,21, 2,43, -0,2, -0,26, 2,57, 0,01, -0,36, -0,2, 2,4, -0,46, -0,17, 2,3, 0,01), (0,621, 0,42, -0,39, 1,63, -0,53, -0,08, 2,52, 0, -0,28, -0,17, 2,28, -0,53, -0,08, 2,52, 0,02, -0,18, -0,2, 2,43, -0,25, -0,17, 2,39, 0,01, -0,25, -0,17, 2,39, -0,25, -0,17, 2,55, 0,01, -0,25, -0,17, 2,55, -0,41, -0,13, 2,59, 0,01, -0,41, -0,13, 2,59, -0,39, -0,13, 2,67, 0,01, -0,38, -0,13, 2,4, -0,25, -0,17, 2,55, 0,01, -0,4, -0,12, 2,37, -0,5, -0,09, 2,26, 0,01), (0,627, 0,41, -0,38, 1,66, -0,58, 0,01, 2,48, 0, -0,32, -0,1, 2,26, -0,58, 0,01, 2,48, 0,02, -0,22, -0,12, 2,41, -0,3, -0,1, 2,37, 0,01, -0,3, -0,1, 2,37, -0,31, -0,09, 2,53, 0,01, -0,31, -0,09, 2,53, -0,46, -0,03, 2,55, 0,01, -0,46, -0,03, 2,55, -0,45, -0,03, 2,63, 0,01, -0,42, -0,05, 2,37, -0,31, -0,09, 2,53, 0,01, -0,45, -0,05, 2,34, -0,53, -0,02, 2,22, 0,01), (0,633, 0,39, -0,37, 1,69, -0,63, 0,09, 2,43, 0, -0,35, -0,03, 2,23, -0,63, 0,09, 2,43, 0,02, -0,27, -0,05, 2,39, -0,34, -0,02, 2,34, 0,01, -0,34, -0,02, 2,34, -0,36, 0, 2,5, 0,01, -0,36, 0, 2,5, -0,51, 0,06, 2,51, 0,01, -0,51, 0,06, 2,51, -0,5, 0,06, 2,59, 0,01, -0,47, 0,02, 2,33, -0,36, 0, 2,5, 0,01, -0,49, 0,03, 2,3, -0,57, 0,04, 2,18, 0,01), (0,64, 0,37, -0,32, 1,71, -0,67, 0,21, 2,37, 0, -0,39, 0,07, 2,19, -0,67, 0,21, 2,37, 0,02, -0,31, 0,06, 2,35, -0,38, 0,08, 2,3, 0,01, -0,38, 0,08, 2,3, -0,4, 0,11, 2,46, 0,01, -0,4, 0,11, 2,46, -0,55, 0,18, 2,46, 0,01, -0,55, 0,18, 2,46, -0,55, 0,19, 2,54, 0,01, -0,5, 0,13, 2,29, -0,4, 0,11, 2,46, 0,01, -0,52, 0,14, 2,25, -0,6, 0,15, 2,13, 0,01), (0,646, 0,35, -0,31, 1,73, -0,69, 0,3, 2,3, 0, -0,41, 0,14, 2,15, -0,69, 0,3, 2,3, 0,02, -0,34, 0,13, 2,32, -0,41, 0,15, 2,26, 0,01, -0,41, 0,15, 2,26, -0,44, 0,2, 2,41, 0,01, -0,44, 0,2, 2,41, -0,59, 0,27, 2,4, 0,01, -0,59, 0,27, 2,4, -0,58, 0,28, 2,48, 0,01, -0,53, 0,21, 2,24, -0,44, 0,2, 2,41, 0,01, -0,55, 0,21, 2,2, -0,62, 0,22, 2,07, 0,01), (0,652, 0,34, -0,29, 1,75, -0,72, 0,38, 2,24, 0, -0,43, 0,2, 2,1, -0,72, 0,38, 2,24, 0,02, -0,37, 0,21, 2,27, -0,43, 0,22, 2,22, 0,01, -0,43, 0,22, 2,22, -0,47, 0,28, 2,36, 0,01, -0,47, 0,28, 2,36, -0,61, 0,35, 2,34, 0,01, -0,61, 0,35, 2,34, -0,61, 0,37, 2,42, 0,01, -0,55, 0,28, 2,18, -0,47, 0,28, 2,36, 0,01, -0,57, 0,28, 2,15, -0,63, 0,28, 2,01, 0,01), (0,658, 0,32, -0,28, 1,77, -0,73, 0,45, 2,16, 0, -0,45, 0,26, 2,06, -0,73, 0,45, 2,16, 0,02, -0,39, 0,27, 2,23, -0,45, 0,29, 2,16, 0,01, -0,45, 0,29, 2,16, -0,49, 0,35, 2,31, 0,01, -0,49, 0,35, 2,31, -0,63, 0,43, 2,28, 0,01, -0,63, 0,43, 2,28, -0,64, 0,45, 2,35, 0,01, -0,57, 0,34, 2,12, -0,49, 0,35, 2,31, 0,01, -0,58, 0,34, 2,09, -0,63, 0,34, 1,95, 0,01), (0,665, 0,31, -0,26, 1,79, -0,74, 0,52, 2,09, 0, -0,46, 0,31, 2, -0,74, 0,52, 2,09, 0,02, -0,41, 0,33, 2,18, -0,47, 0,35, 2,11, 0,01, -0,47, 0,35, 2,11, -0,51, 0,42, 2,25, 0,01, -0,51, 0,42, 2,25, -0,65, 0,5, 2,2, 0,01, -0,65, 0,5, 2,2, -0,65, 0,53, 2,28, 0,01, -0,58, 0,41, 2,06, -0,51, 0,42, 2,25, 0,01, -0,59, 0,4, 2,02, -0,64, 0,39, 1,88, 0,01), (0,671, 0,29, -0,25, 1,8, -0,74, 0,58, 2,01, 0, -0,46, 0,36, 1,95, -0,74, 0,58, 2,01, 0,02, -0,43, 0,39, 2,13, -0,48, 0,4, 2,06, 0,01, -0,48, 0,4, 2,06, -0,53, 0,48, 2,19, 0,01, -0,53, 0,48, 2,19, -0,66, 0,56, 2,13, 0,01, -0,66, 0,56, 2,13, -0,67, 0,59, 2,21, 0,01, -0,58, 0,46, 2, -0,53, 0,48, 2,19, 0,01, -0,59, 0,45, 1,96, -0,63, 0,44, 1,82, 0,01), (0,677, 0,28, -0,23, 1,82, -0,74, 0,63, 1,93, 0, -0,47, 0,4, 1,9, -0,74, 0,63, 1,93, 0,02, -0,44, 0,44, 2,07, -0,48, 0,45, 2, 0,01, -0,48, 0,45, 2, -0,54, 0,53, 2,12, 0,01, -0,54, 0,53, 2,12, -0,67, 0,61, 2,06, 0,01, -0,67, 0,61, 2,06, -0,68, 0,65, 2,13, 0,01, -0,59, 0,5, 1,93, -0,54, 0,53, 2,12, 0,01, -0,59, 0,5, 1,89, -0,63, 0,47, 1,75, 0,01), (0,685, 0,26, -0,22, 1,84, -0,73, 0,69, 1,83, 0, -0,46, 0,44, 1,83, -0,73, 0,69, 1,83, 0,02, -0,45, 0,49, 2, -0,49, 0,5, 1,93, 0,01, -0,49, 0,5, 1,93, -0,55, 0,6, 2,04, 0,01, -0,55, 0,6, 2,04, -0,67, 0,68, 1,96, 0,01, -0,67, 0,68, 1,96, -0,68, 0,72, 2,03, 0,01, -0,58, 0,56, 1,85, -0,55, 0,6, 2,04, 0,01, -0,59, 0,55, 1,81, -0,61, 0,52, 1,67, 0,01), (0,694, 0,24, -0,2, 1,86, -0,71, 0,74, 1,72, 0, -0,45, 0,48, 1,76, -0,71, 0,74, 1,72, 0,02, -0,45, 0,54, 1,93, -0,48, 0,55, 1,85, 0,01, -0,48, 0,55, 1,85, -0,54, 0,65, 1,95, 0,01, -0,54, 0,65, 1,95, -0,66, 0,73, 1,86, 0,01, -0,66, 0,73, 1,86, -0,67, 0,78, 1,93, 0,01, -0,57, 0,6, 1,76, -0,54, 0,65, 1,95, 0,01, -0,57, 0,59, 1,72, -0,59, 0,56, 1,58, 0,01), (0,702, 0,22, -0,18, 1,87, -0,68, 0,77, 1,62, 0, -0,44, 0,52, 1,69, -0,68, 0,77, 1,62, 0,02, -0,44, 0,59, 1,86, -0,47, 0,59, 1,77, 0,01, -0,47, 0,59, 1,77, -0,54, 0,7, 1,87, 0,01, -0,54, 0,7, 1,87, -0,64, 0,78, 1,77, 0,01, -0,64, 0,78, 1,77, -0,66, 0,83, 1,83, 0,01, -0,55, 0,64, 1,68, -0,54, 0,7, 1,87, 0,01, -0,55, 0,63, 1,64, -0,56, 0,58, 1,5, 0,01), (0,71, 0,21, -0,16, 1,88, -0,66, 0,79, 1,53, 0, -0,43, 0,53, 1,63, -0,66, 0,79, 1,53, 0,02, -0,44, 0,61, 1,79, -0,46, 0,61, 1,71, 0,01, -0,46, 0,61, 1,71, -0,53, 0,73, 1,79, 0,01, -0,53, 0,73, 1,79, -0,62, 0,8, 1,68, 0,01, -0,62, 0,8, 1,68, -0,65, 0,85, 1,73, 0,01, -0,53, 0,66, 1,6, -0,53, 0,73, 1,79, 0,01, -0,53, 0,64, 1,57, -0,54, 0,59, 1,43, 0,01), (0,721, 0,19, -0,15, 1,9, -0,63, 0,8, 1,42, 0, -0,41, 0,55, 1,55, -0,63, 0,8, 1,42, 0,02, -0,42, 0,64, 1,71, -0,44, 0,63, 1,62, 0,01, -0,44, 0,63, 1,62, -0,51, 0,76, 1,69, 0,01, -0,51, 0,76, 1,69, -0,6, 0,82, 1,57, 0,01, -0,6, 0,82, 1,57, -0,62, 0,88, 1,62, 0,01, -0,51, 0,67, 1,51, -0,51, 0,76, 1,69, 0,01, -0,51, 0,66, 1,48, -0,5, 0,59, 1,34, 0,01), (0,731, 0,17, -0,13, 1,91, -0,58, 0,81, 1,32, 0, -0,38, 0,56, 1,48, -0,58, 0,81, 1,32, 0,02, -0,41, 0,66, 1,63, -0,42, 0,64, 1,54, 0,01, -0,42, 0,64, 1,54, -0,49, 0,78, 1,6, 0,01, -0,49, 0,78, 1,6, -0,56, 0,84, 1,47, 0,01, -0,56, 0,84, 1,47, -0,59, 0,9, 1,51, 0,01, -0,47, 0,68, 1,43, -0,49, 0,78, 1,6, 0,01, -0,47, 0,66, 1,39, -0,46, 0,59, 1,26, 0,01), (0,744, 0,15, -0,11, 1,93, -0,55, 0,79, 1,23, 0, -0,36, 0,54, 1,41, -0,55, 0,79, 1,23, 0,02, -0,4, 0,65, 1,55, -0,41, 0,63, 1,47, 0,01, -0,41, 0,63, 1,47, -0,48, 0,77, 1,51, 0,01, -0,48, 0,77, 1,51, -0,54, 0,83, 1,37, 0,01, -0,54, 0,83, 1,37, -0,57, 0,89, 1,41, 0,01, -0,45, 0,66, 1,35, -0,48, 0,77, 1,51, 0,01, -0,45, 0,64, 1,31, -0,43, 0,56, 1,19, 0,01), (0,758, 0,13, -0,1, 1,94, -0,52, 0,75, 1,13, 0, -0,35, 0,52, 1,34, -0,52, 0,75, 1,13, 0,02, -0,39, 0,64, 1,47, -0,39, 0,62, 1,39, 0,01, -0,39, 0,62, 1,39, -0,46, 0,76, 1,42, 0,01, -0,46, 0,76, 1,42, -0,52, 0,8, 1,27, 0,01, -0,52, 0,8, 1,27, -0,55, 0,87, 1,3, 0,01, -0,43, 0,64, 1,26, -0,46, 0,76, 1,42, 0,01, -0,42, 0,61, 1,23, -0,39, 0,52, 1,12, 0,01), (0,777, 0,09, -0,08, 1,96, -0,52, 0,69, 1,05, 0, -0,36, 0,48, 1,3, -0,52, 0,69, 1,05, 0,02, -0,4, 0,61, 1,41, -0,4, 0,58, 1,33, 0,01, -0,4, 0,58, 1,33, -0,48, 0,72, 1,34, 0,01, -0,48, 0,72, 1,34, -0,53, 0,75, 1,19, 0,01, -0,53, 0,75, 1,19, -0,56, 0,82, 1,22, 0,01, -0,43, 0,59, 1,2, -0,48, 0,72, 1,34, 0,01, -0,42, 0,56, 1,17, -0,39, 0,47, 1,07, 0,01), (0,8, 0,05, -0,07, 1,98, -0,57, 0,62, 1,01, 0, -0,4, 0,43, 1,27, -0,57, 0,62, 1,01, 0,02, -0,46, 0,57, 1,38, -0,45, 0,53, 1,3, 0,01, -0,45, 0,53, 1,3, -0,53, 0,67, 1,3, 0,01, -0,53, 0,67, 1,3, -0,58, 0,69, 1,14, 0,01, -0,58, 0,69, 1,14, -0,61, 0,75, 1,16, 0,01, -0,48, 0,53, 1,17, -0,53, 0,67, 1,3, 0,01, -0,47, 0,5, 1,14, -0,43, 0,4, 1,05, 0,01), (0,821, 0,01, -0,07, 2, -0,65, 0,57, 1,03, 0, -0,48, 0,4, 1,29, -0,65, 0,57, 1,03, 0,02, -0,53, 0,54, 1,39, -0,53, 0,5, 1,32, 0,01, -0,53, 0,5, 1,32, -0,62, 0,63, 1,32, 0,01, -0,62, 0,63, 1,32, -0,66, 0,65, 1,16, 0,01, -0,66, 0,65, 1,16, -0,7, 0,71, 1,18, 0,01, -0,56, 0,49, 1,19, -0,62, 0,63, 1,32, 0,01, -0,55, 0,46, 1,16, -0,51, 0,36, 1,06, 0,01), (0,844, -0,03, -0,06, 2,02, -0,75, 0,54, 1,06, 0, -0,56, 0,38, 1,32, -0,75, 0,54, 1,06, 0,02, -0,62, 0,51, 1,43, -0,62, 0,47, 1,35, 0,01, -0,62, 0,47, 1,35, -0,71, 0,61, 1,35, 0,01, -0,71, 0,61, 1,35, -0,76, 0,62, 1,19, 0,01, -0,76, 0,62, 1,19, -0,8, 0,68, 1,22, 0,01, -0,65, 0,47, 1,22, -0,71, 0,61, 1,35, 0,01, -0,64, 0,44, 1,19, -0,6, 0,34, 1,1, 0,01), (0,862, -0,06, -0,06, 2,02, -0,84, 0,53, 1,11, 0, -0,63, 0,37, 1,36, -0,84, 0,53, 1,11, 0,02, -0,69, 0,5, 1,47, -0,69, 0,47, 1,39, 0,01, -0,69, 0,47, 1,39, -0,79, 0,6, 1,39, 0,01, -0,79, 0,6, 1,39, -0,85, 0,61, 1,24, 0,01, -0,85, 0,61, 1,24, -0,89, 0,67, 1,27, 0,01, -0,73, 0,46, 1,26, -0,79, 0,6, 1,39, 0,01, -0,72, 0,43, 1,23, -0,68, 0,33, 1,13, 0,01), (0,883, -0,1, -0,06, 2,03, -0,93, 0,52, 1,16, 0, -0,71, 0,37, 1,4, -0,93, 0,52, 1,16, 0,02, -0,77, 0,49, 1,51, -0,77, 0,46, 1,43, 0,01, -0,77, 0,46, 1,43, -0,87, 0,58, 1,44, 0,01, -0,87, 0,58, 1,44, -0,94, 0,59, 1,29, 0,01, -0,94, 0,59, 1,29, -0,98, 0,66, 1,32, 0,01, -0,81, 0,45, 1,3, -0,87, 0,58, 1,44, 0,01, -0,8, 0,42, 1,28, -0,77, 0,33, 1,17, 0,01), (0,904, -0,13, -0,06, 2,03, -1,02, 0,51, 1,21, 0, -0,78, 0,36, 1,43, -1,02, 0,51, 1,21, 0,02, -0,84, 0,48, 1,55, -0,84, 0,44, 1,47, 0,01, -0,84, 0,44, 1,47, -0,94, 0,57, 1,49, 0,01, -0,94, 0,57, 1,49, -1,02, 0,58, 1,34, 0,01, -1,02, 0,58, 1,34, -1,06, 0,64, 1,37, 0,01, -0,89, 0,44, 1,35, -0,94, 0,57, 1,49, 0,01, -0,88, 0,41, 1,32, -0,85, 0,32, 1,21, 0,01), (0,927, -0,16, -0,06, 2,03, -1,11, 0,48, 1,24, 0, -0,85, 0,33, 1,46, -1,11, 0,48, 1,24, 0,02, -0,91, 0,45, 1,58, -0,92, 0,42, 1,5, 0,01, -0,92, 0,42, 1,5, -1,03, 0,53, 1,52, 0,01, -1,03, 0,53, 1,52, -1,11, 0,54, 1,38, 0,01, -1,11, 0,54, 1,38, -1,15, 0,6, 1,41, 0,01, -0,97, 0,41, 1,38, -1,03, 0,53, 1,52, 0,01, -0,96, 0,38, 1,35, -0,92, 0,29, 1,24, 0,01), (0,95, -0,2, -0,06, 2,02, -1,19, 0,42, 1,26, 0, -0,92, 0,29, 1,47, -1,19, 0,42, 1,26, 0,02, -0,98, 0,41, 1,59, -0,99, 0,38, 1,51, 0,01, -0,99, 0,38, 1,51, -1,1, 0,49, 1,54, 0,01, -1,1, 0,49, 1,54, -1,18, 0,49, 1,4, 0,01, -1,18, 0,49, 1,4, -1,23, 0,55, 1,43, 0,01, -1,05, 0,37, 1,39, -1,1, 0,49, 1,54, 0,01, -1,03, 0,34, 1,36, -0,99, 0,25, 1,25, 0,01), (0,975, -0,23, -0,06, 2,01, -1,26, 0,36, 1,26, 0, -0,98, 0,25, 1,46, -1,26, 0,36, 1,26, 0,02, -1,05, 0,36, 1,59, -1,05, 0,33, 1,51, 0,01, -1,05, 0,33, 1,51, -1,17, 0,43, 1,54, 0,01, -1,17, 0,43, 1,54, -1,26, 0,43, 1,4, 0,01, -1,26, 0,43, 1,4, -1,31, 0,48, 1,43, 0,01, -1,11, 0,31, 1,39, -1,17, 0,43, 1,54, 0,01, -1,1, 0,29, 1,36, -1,06, 0,2, 1,25, 0,01), (1,004, -0,26, -0,07, 2,01, -1,32, 0,26, 1,27, 0, -1,03, 0,17, 1,47, -1,32, 0,26, 1,27, 0,02, -1,11, 0,29, 1,59, -1,11, 0,25, 1,51, 0,01, -1,11, 0,25, 1,51, -1,23, 0,35, 1,54, 0,01, -1,23, 0,35, 1,54, -1,32, 0,33, 1,4, 0,01, -1,32, 0,33, 1,4, -1,37, 0,39, 1,43, 0,01, -1,17, 0,22, 1,39, -1,23, 0,35, 1,54, 0,01, -1,16, 0,2, 1,37, -1,11, 0,11, 1,26, 0,01), (1,031, -0,28, -0,06, 1,97, -1,37, 0,2, 1,23, 0, -1,08, 0,13, 1,43, -1,37, 0,2, 1,23, 0,02, -1,15, 0,24, 1,55, -1,16, 0,2, 1,47, 0,01, -1,16, 0,2, 1,47, -1,28, 0,29, 1,5, 0,01, -1,28, 0,29, 1,5, -1,37, 0,27, 1,36, 0,01, -1,37, 0,27, 1,36, -1,43, 0,32, 1,39, 0,01, -1,22, 0,17, 1,35, -1,28, 0,29, 1,5, 0,01, -1,2, 0,15, 1,32, -1,15, 0,06, 1,22, 0,01), (1,063, -0,3, -0,05, 1,91, -1,42, 0,12, 1,19, 0, -1,12, 0,07, 1,38, -1,42, 0,12, 1,19, 0,02, -1,2, 0,19, 1,5, -1,2, 0,14, 1,42, 0,01, -1,2, 0,14, 1,42, -1,33, 0,23, 1,45, 0,01, -1,33, 0,23, 1,45, -1,42, 0,2, 1,32, 0,01, -1,42, 0,2, 1,32, -1,48, 0,25, 1,35, 0,01, -1,26, 0,11, 1,31, -1,33, 0,23, 1,45, 0,01, -1,25, 0,08, 1,28, -1,19, -0,01, 1,18, 0,01), (1,092, -0,31, -0,05, 1,85, -1,47, 0,03, 1,18, 0, -1,16, 0,01, 1,36, -1,47, 0,03, 1,18, 0,02, -1,24, 0,12, 1,48, -1,24, 0,08, 1,41, 0,01, -1,24, 0,08, 1,41, -1,38, 0,15, 1,44, 0,01, -1,38, 0,15, 1,44, -1,47, 0,12, 1,31, 0,01, -1,47, 0,12, 1,31, -1,53, 0,16, 1,34, 0,01, -1,3, 0,03, 1,3, -1,38, 0,15, 1,44, 0,01, -1,29, 0,01, 1,27, -1,24, -0,08, 1,16, 0,01), (1,119, -0,3, -0,06, 1,8, -1,51, -0,04, 1,23, 0, -1,18, -0,04, 1,38, -1,51, -0,04, 1,23, 0,02, -1,26, 0,06, 1,51, -1,27, 0,01, 1,43, 0,01, -1,27, 0,01, 1,43, -1,41, 0,09, 1,48, 0,01, -1,41, 0,09, 1,48, -1,51, 0,04, 1,36, 0,01, -1,51, 0,04, 1,36, -1,57, 0,08, 1,39, 0,01, -1,34, -0,03, 1,33, -1,41, 0,09, 1,48, 0,01, -1,33, -0,05, 1,3, -1,28, -0,14, 1,19, 0,01), (1,142, -0,27, -0,06, 1,75, -1,53, -0,1, 1,31, 0, -1,19, -0,09, 1,43, -1,53, -0,1, 1,31, 0,02, -1,26, 0,01, 1,56, -1,27, -0,03, 1,49, 0,01, -1,27, -0,03, 1,49, -1,41, 0,03, 1,55, 0,01, -1,41, 0,03, 1,55, -1,52, -0,02, 1,44, 0,01, -1,52, -0,02, 1,44, -1,58, 0,02, 1,48, 0,01, -1,35, -0,08, 1,39, -1,41, 0,03, 1,55, 0,01, -1,34, -0,1, 1,36, -1,3, -0,18, 1,24, 0,01), (1,158, -0,24, -0,07, 1,73, -1,53, -0,13, 1,4, 0, -1,18, -0,12, 1,49, -1,53, -0,13, 1,4, 0,02, -1,24, -0,02, 1,63, -1,26, -0,06, 1,56, 0,01, -1,26, -0,06, 1,56, -1,39, -0,01, 1,63, 0,01, -1,39, -0,01, 1,63, -1,51, -0,06, 1,53, 0,01, -1,51, -0,06, 1,53, -1,56, -0,02, 1,58, 0,01, -1,35, -0,11, 1,46, -1,39, -0,01, 1,63, 0,01, -1,34, -0,13, 1,43, -1,3, -0,21, 1,31, 0,01), (1,173, -0,2, -0,08, 1,7, -1,52, -0,16, 1,5, 0, -1,16, -0,14, 1,55, -1,52, -0,16, 1,5, 0,02, -1,21, -0,05, 1,7, -1,23, -0,09, 1,63, 0,01, -1,23, -0,09, 1,63, -1,36, -0,04, 1,72, 0,01, -1,36, -0,04, 1,72, -1,49, -0,09, 1,62, 0,01, -1,49, -0,09, 1,62, -1,54, -0,06, 1,68, 0,01, -1,33, -0,14, 1,54, -1,36, -0,04, 1,72, 0,01, -1,32, -0,16, 1,51, -1,3, -0,23, 1,39, 0,01), (1,183, -0,16, -0,08, 1,69, -1,49, -0,18, 1,59, 0, -1,13, -0,16, 1,61, -1,49, -0,18, 1,59, 0,02, -1,17, -0,07, 1,77, -1,2, -0,11, 1,7, 0,01, -1,2, -0,11, 1,7, -1,32, -0,07, 1,8, 0,01, -1,32, -0,07, 1,8, -1,45, -0,12, 1,71, 0,01, -1,45, -0,12, 1,71, -1,5, -0,09, 1,77, 0,01, -1,3, -0,16, 1,62, -1,32, -0,07, 1,8, 0,01, -1,29, -0,18, 1,58, -1,28, -0,25, 1,46, 0,01), (1,194, -0,12, -0,08, 1,67, -1,46, -0,21, 1,68, 0, -1,1, -0,17, 1,67, -1,46, -0,21, 1,68, 0,02, -1,12, -0,1, 1,84, -1,15, -0,14, 1,76, 0,01, -1,15, -0,14, 1,76, -1,27, -0,09, 1,87, 0,01, -1,27, -0,09, 1,87, -1,41, -0,14, 1,8, 0,01, -1,41, -0,14, 1,8, -1,45, -0,12, 1,87, 0,01, -1,26, -0,18, 1,69, -1,27, -0,09, 1,87, 0,01, -1,26, -0,2, 1,66, -1,25, -0,26, 1,52, 0,01), (1,204, -0,08, -0,08, 1,65, -1,4, -0,23, 1,77, 0, -1,05, -0,19, 1,74, -1,4, -0,23, 1,77, 0,02, -1,06, -0,12, 1,91, -1,1, -0,15, 1,84, 0,01, -1,1, -0,15, 1,84, -1,2, -0,12, 1,96, 0,01, -1,2, -0,12, 1,96, -1,34, -0,17, 1,9, 0,01, -1,34, -0,17, 1,9, -1,38, -0,14, 1,97, 0,01, -1,21, -0,2, 1,77, -1,2, -0,12, 1,96, 0,01, -1,21, -0,21, 1,74, -1,21, -0,27, 1,6, 0,01), (1,212, -0,03, -0,08, 1,63, -1,34, -0,24, 1,87, 0, -0,99, -0,2, 1,8, -1,34, -0,24, 1,87, 0,02, -0,99, -0,13, 1,97, -1,03, -0,17, 1,9, 0,01, -1,03, -0,17, 1,9, -1,12, -0,14, 2,03, 0,01, -1,12, -0,14, 2,03, -1,27, -0,18, 1,99, 0,01, -1,27, -0,18, 1,99, -1,3, -0,16, 2,06, 0,01, -1,15, -0,21, 1,85, -1,12, -0,14, 2,03, 0,01, -1,15, -0,22, 1,81, -1,17, -0,28, 1,68, 0,01), (1,221, 0,01, -0,08, 1,61, -1,27, -0,25, 1,95, 0, -0,92, -0,21, 1,86, -1,27, -0,25, 1,95, 0,02, -0,91, -0,15, 2,03, -0,96, -0,18, 1,97, 0,01, -0,96, -0,18, 1,97, -1,04, -0,15, 2,11, 0,01, -1,04, -0,15, 2,11, -1,19, -0,2, 2,07, 0,01, -1,19, -0,2, 2,07, -1,21, -0,18, 2,14, 0,01, -1,08, -0,22, 1,92, -1,04, -0,15, 2,11, 0,01, -1,08, -0,23, 1,89, -1,11, -0,28, 1,75, 0,01), (1,229, 0,06, -0,08, 1,59, -1,19, -0,27, 2,04, 0, -0,85, -0,21, 1,92, -1,19, -0,27, 2,04, 0,02, -0,82, -0,16, 2,09, -0,87, -0,19, 2,03, 0,01, -0,87, -0,19, 2,03, -0,94, -0,17, 2,17, 0,01, -0,94, -0,17, 2,17, -1,1, -0,21, 2,15, 0,01, -1,1, -0,21, 2,15, -1,11, -0,19, 2,22, 0,01, -1, -0,23, 1,99, -0,94, -0,17, 2,17, 0,01, -1,01, -0,24, 1,96, -1,05, -0,29, 1,82, 0,01), (1,235, 0,09, -0,08, 1,57, -1,12, -0,27, 2,11, 0, -0,79, -0,22, 1,96, -1,12, -0,27, 2,11, 0,02, -0,74, -0,17, 2,13, -0,8, -0,2, 2,07, 0,01, -0,8, -0,2, 2,07, -0,86, -0,18, 2,22, 0,01, -0,86, -0,18, 2,22, -1,02, -0,22, 2,21, 0,01, -1,02, -0,22, 2,21, -1,03, -0,21, 2,28, 0,01, -0,93, -0,24, 2,04, -0,86, -0,18, 2,22, 0,01, -0,94, -0,25, 2,01, -0,99, -0,29, 1,88, 0,01), (1,242, 0,14, -0,08, 1,54, -1,03, -0,28, 2,18, 0, -0,71, -0,22, 2,01, -1,03, -0,28, 2,18, 0,02, -0,66, -0,17, 2,17, -0,72, -0,2, 2,12, 0,01, -0,72, -0,2, 2,12, -0,76, -0,18, 2,27, 0,01, -0,76, -0,18, 2,27, -0,92, -0,23, 2,27, 0,01, -0,92, -0,23, 2,27, -0,92, -0,21, 2,35, 0,01, -0,85, -0,24, 2,1, -0,76, -0,18, 2,27, 0,01, -0,86, -0,25, 2,06, -0,93, -0,29, 1,94, 0,01), (1,248, 0,18, -0,08, 1,52, -0,93, -0,28, 2,24, 0, -0,63, -0,22, 2,05, -0,93, -0,28, 2,24, 0,02, -0,56, -0,18, 2,21, -0,63, -0,21, 2,16, 0,01, -0,63, -0,21, 2,16, -0,66, -0,19, 2,32, 0,01, -0,66, -0,19, 2,32, -0,82, -0,23, 2,33, 0,01, -0,82, -0,23, 2,33, -0,81, -0,22, 2,41, 0,01, -0,76, -0,24, 2,15, -0,66, -0,19, 2,32, 0,01, -0,78, -0,25, 2,12, -0,85, -0,29, 2, 0,01), (1,254, 0,22, -0,08, 1,49, -0,83, -0,28, 2,3, 0, -0,55, -0,23, 2,08, -0,83, -0,28, 2,3, 0,02, -0,46, -0,18, 2,24, -0,53, -0,21, 2,19, 0,01, -0,53, -0,21, 2,19, -0,55, -0,19, 2,35, 0,01, -0,55, -0,19, 2,35, -0,71, -0,24, 2,38, 0,01, -0,71, -0,24, 2,38, -0,7, -0,22, 2,46, 0,01, -0,66, -0,24, 2,2, -0,55, -0,19, 2,35, 0,01, -0,69, -0,25, 2,17, -0,77, -0,29, 2,05, 0,01), (1,26, 0,26, -0,07, 1,46, -0,72, -0,28, 2,36, 0, -0,46, -0,22, 2,11, -0,72, -0,28, 2,36, 0,02, -0,36, -0,18, 2,26, -0,43, -0,21, 2,22, 0,01, -0,43, -0,21, 2,22, -0,44, -0,2, 2,39, 0,01, -0,44, -0,2, 2,39, -0,59, -0,24, 2,42, 0,01, -0,59, -0,24, 2,42, -0,57, -0,23, 2,5, 0,01, -0,56, -0,24, 2,24, -0,44, -0,2, 2,39, 0,01, -0,59, -0,25, 2,21, -0,68, -0,29, 2,1, 0,01), (1,267, 0,29, -0,07, 1,43, -0,6, -0,28, 2,4, 0, -0,36, -0,22, 2,14, -0,6, -0,28, 2,4, 0,02, -0,25, -0,18, 2,28, -0,33, -0,21, 2,25, 0,01, -0,33, -0,21, 2,25, -0,31, -0,2, 2,41, 0,01, -0,31, -0,2, 2,41, -0,47, -0,24, 2,46, 0,01, -0,47, -0,24, 2,46, -0,44, -0,23, 2,53, 0,01, -0,45, -0,24, 2,27, -0,31, -0,2, 2,41, 0,01, -0,48, -0,25, 2,24, -0,58, -0,29, 2,14, 0,01), (1,271, 0,32, -0,07, 1,4, -0,5, -0,28, 2,44, 0, -0,28, -0,22, 2,16, -0,5, -0,28, 2,44, 0,02, -0,15, -0,19, 2,29, -0,24, -0,21, 2,27, 0,01, -0,24, -0,21, 2,27, -0,21, -0,2, 2,43, 0,01, -0,21, -0,2, 2,43, -0,36, -0,24, 2,49, 0,01, -0,36, -0,24, 2,49, -0,33, -0,23, 2,56, 0,01, -0,36, -0,24, 2,3, -0,21, -0,2, 2,43, 0,01, -0,39, -0,25, 2,27, -0,5, -0,28, 2,18, 0,01), (1,275, 0,35, -0,07, 1,38, -0,39, -0,28, 2,47, 0, -0,19, -0,22, 2,18, -0,39, -0,28, 2,47, 0,02, -0,06, -0,19, 2,3, -0,14, -0,21, 2,28, 0,01, -0,14, -0,21, 2,28, -0,11, -0,2, 2,44, 0,01, -0,11, -0,2, 2,44, -0,25, -0,24, 2,51, 0,01, -0,25, -0,24, 2,51, -0,22, -0,23, 2,58, 0,01, -0,27, -0,24, 2,32, -0,11, -0,2, 2,44, 0,01, -0,3, -0,25, 2,3, -0,41, -0,28, 2,21, 0,01), (1,279, 0,38, -0,08, 1,35, -0,29, -0,28, 2,5, 0, -0,11, -0,22, 2,19, -0,29, -0,28, 2,5, 0,02, 0,04, -0,19, 2,3, -0,05, -0,21, 2,29, 0,01, -0,05, -0,21, 2,29, 0, -0,21, 2,44, 0,01, 0, -0,21, 2,44, -0,14, -0,24, 2,52, 0,01, -0,14, -0,24, 2,52, -0,1, -0,24, 2,59, 0,01, -0,17, -0,24, 2,34, 0, -0,21, 2,44, 0,01, -0,2, -0,25, 2,32, -0,33, -0,28, 2,24, 0,01), (1,283, 0,41, -0,08, 1,33, -0,18, -0,28, 2,51, 0, -0,02, -0,22, 2,19, -0,18, -0,28, 2,51, 0,02, 0,13, -0,2, 2,29, 0,05, -0,22, 2,29, 0,01, 0,05, -0,22, 2,29, 0,1, -0,21, 2,44, 0,01, 0,1, -0,21, 2,44, -0,03, -0,25, 2,53, 0,01, -0,03, -0,25, 2,53, 0,02, -0,24, 2,59, 0,01, -0,07, -0,25, 2,35, 0,1, -0,21, 2,44, 0,01, -0,11, -0,25, 2,33, -0,23, -0,28, 2,26, 0,01), (1,288, 0,44, -0,08, 1,3, -0,06, -0,28, 2,52, 0, 0,07, -0,22, 2,19, -0,06, -0,28, 2,52, 0,02, 0,23, -0,2, 2,28, 0,14, -0,22, 2,28, 0,01, 0,14, -0,22, 2,28, 0,21, -0,22, 2,43, 0,01, 0,21, -0,22, 2,43, 0,09, -0,25, 2,53, 0,01, 0,09, -0,25, 2,53, 0,14, -0,24, 2,59, 0,01, 0,03, -0,25, 2,35, 0,21, -0,22, 2,43, 0,01, -0,01, -0,25, 2,34, -0,14, -0,27, 2,28, 0,01), (1,292, 0,46, -0,08, 1,27, 0,05, -0,28, 2,53, 0, 0,16, -0,22, 2,19, 0,05, -0,28, 2,53, 0,02, 0,33, -0,2, 2,26, 0,24, -0,22, 2,27, 0,01, 0,24, -0,22, 2,27, 0,32, -0,22, 2,41, 0,01, 0,32, -0,22, 2,41, 0,2, -0,25, 2,52, 0,01, 0,2, -0,25, 2,52, 0,26, -0,25, 2,58, 0,01, 0,13, -0,25, 2,35, 0,32, -0,22, 2,41, 0,01, 0,1, -0,25, 2,33, -0,04, -0,27, 2,29, 0,01), (1,296, 0,49, -0,08, 1,23, 0,17, -0,28, 2,52, 0, 0,26, -0,22, 2,18, 0,17, -0,28, 2,52, 0,02, 0,42, -0,2, 2,24, 0,34, -0,22, 2,25, 0,01, 0,34, -0,22, 2,25, 0,43, -0,22, 2,39, 0,01, 0,43, -0,22, 2,39, 0,32, -0,25, 2,5, 0,01, 0,32, -0,25, 2,5, 0,38, -0,25, 2,56, 0,01, 0,24, -0,25, 2,34, 0,43, -0,22, 2,39, 0,01, 0,2, -0,25, 2,33, 0,06, -0,27, 2,29, 0,01), (1,3, 0,51, -0,08, 1,2, 0,29, -0,28, 2,51, 0, 0,35, -0,22, 2,16, 0,29, -0,28, 2,51, 0,02, 0,52, -0,2, 2,21, 0,44, -0,22, 2,23, 0,01, 0,44, -0,22, 2,23, 0,54, -0,22, 2,35, 0,01, 0,54, -0,22, 2,35, 0,43, -0,25, 2,48, 0,01, 0,43, -0,25, 2,48, 0,5, -0,25, 2,53, 0,01, 0,34, -0,24, 2,32, 0,54, -0,22, 2,35, 0,01, 0,3, -0,25, 2,31, 0,16, -0,27, 2,28, 0,01), (1,304, 0,53, -0,08, 1,17, 0,42, -0,27, 2,49, 0, 0,45, -0,22, 2,13, 0,42, -0,27, 2,49, 0,02, 0,63, -0,2, 2,17, 0,54, -0,22, 2,2, 0,01, 0,54, -0,22, 2,2, 0,65, -0,22, 2,32, 0,01, 0,65, -0,22, 2,32, 0,56, -0,25, 2,45, 0,01, 0,56, -0,25, 2,45, 0,63, -0,24, 2,49, 0,01, 0,46, -0,24, 2,3, 0,65, -0,22, 2,32, 0,01, 0,42, -0,24, 2,29, 0,27, -0,26, 2,28, 0,01), (1,308, 0,55, -0,08, 1,14, 0,55, -0,26, 2,46, 0, 0,55, -0,21, 2,11, 0,55, -0,26, 2,46, 0,02, 0,73, -0,2, 2,13, 0,65, -0,21, 2,16, 0,01, 0,65, -0,21, 2,16, 0,77, -0,21, 2,27, 0,01, 0,77, -0,21, 2,27, 0,69, -0,24, 2,41, 0,01, 0,69, -0,24, 2,41, 0,76, -0,24, 2,45, 0,01, 0,57, -0,23, 2,27, 0,77, -0,21, 2,27, 0,01, 0,53, -0,24, 2,27, 0,39, -0,25, 2,26, 0,01), (1,313, 0,54, -0,05, 1,12, 0,65, -0,23, 2,45, 0, 0,62, -0,18, 2,09, 0,65, -0,23, 2,45, 0,02, 0,8, -0,17, 2,1, 0,73, -0,18, 2,14, 0,01, 0,73, -0,18, 2,14, 0,85, -0,19, 2,24, 0,01, 0,85, -0,19, 2,24, 0,79, -0,21, 2,38, 0,01, 0,79, -0,21, 2,38, 0,86, -0,21, 2,41, 0,01, 0,66, -0,2, 2,25, 0,85, -0,19, 2,24, 0,01, 0,62, -0,21, 2,25, 0,47, -0,22, 2,26, 0,01), (1,317, 0,55, -0,05, 1,09, 0,77, -0,22, 2,41, 0, 0,71, -0,18, 2,05, 0,77, -0,22, 2,41, 0,02, 0,89, -0,16, 2,04, 0,82, -0,17, 2,09, 0,01, 0,82, -0,17, 2,09, 0,96, -0,18, 2,18, 0,01, 0,96, -0,18, 2,18, 0,9, -0,2, 2,33, 0,01, 0,9, -0,2, 2,33, 0,98, -0,2, 2,36, 0,01, 0,76, -0,19, 2,21, 0,96, -0,18, 2,18, 0,01, 0,72, -0,2, 2,21, 0,58, -0,21, 2,24, 0,01), (1,321, 0,56, -0,05, 1,07, 0,89, -0,21, 2,36, 0, 0,8, -0,16, 2,01, 0,89, -0,21, 2,36, 0,02, 0,98, -0,15, 1,98, 0,91, -0,16, 2,04, 0,01, 0,91, -0,16, 2,04, 1,05, -0,17, 2,11, 0,01, 1,05, -0,17, 2,11, 1,01, -0,19, 2,27, 0,01, 1,01, -0,19, 2,27, 1,09, -0,19, 2,29, 0,01, 0,86, -0,18, 2,16, 1,05, -0,17, 2,11, 0,01, 0,82, -0,19, 2,17, 0,68, -0,2, 2,2, 0,01), (1,325, 0,57, -0,04, 1,04, 1, -0,2, 2,3, 0, 0,89, -0,15, 1,96, 1, -0,2, 2,3, 0,02, 1,06, -0,15, 1,92, 1, -0,15, 1,98, 0,01, 1, -0,15, 1,98, 1,15, -0,16, 2,04, 0,01, 1,15, -0,16, 2,04, 1,12, -0,18, 2,2, 0,01, 1,12, -0,18, 2,2, 1,2, -0,18, 2,21, 0,01, 0,96, -0,17, 2,1, 1,15, -0,16, 2,04, 0,01, 0,92, -0,17, 2,12, 0,78, -0,18, 2,16, 0,01), (1,329, 0,58, -0,04, 1,01, 1,11, -0,18, 2,23, 0, 0,97, -0,14, 1,9, 1,11, -0,18, 2,23, 0,02, 1,14, -0,14, 1,85, 1,08, -0,15, 1,91, 0,01, 1,08, -0,15, 1,91, 1,23, -0,15, 1,96, 0,01, 1,23, -0,15, 1,96, 1,22, -0,17, 2,13, 0,01, 1,22, -0,17, 2,13, 1,3, -0,17, 2,13, 0,01, 1,05, -0,16, 2,04, 1,23, -0,15, 1,96, 0,01, 1,01, -0,16, 2,06, 0,88, -0,17, 2,11, 0,01), (1,333, 0,59, -0,04, 0,98, 1,21, -0,17, 2,16, 0, 1,04, -0,13, 1,84, 1,21, -0,17, 2,16, 0,02, 1,21, -0,13, 1,77, 1,16, -0,14, 1,84, 0,01, 1,16, -0,14, 1,84, 1,31, -0,14, 1,88, 0,01, 1,31, -0,14, 1,88, 1,31, -0,16, 2,04, 0,01, 1,31, -0,16, 2,04, 1,39, -0,16, 2,04, 0,01, 1,14, -0,15, 1,97, 1,31, -0,14, 1,88, 0,01, 1,1, -0,15, 1,99, 0,97, -0,16, 2,06, 0,01), (1,337, 0,6, -0,03, 0,95, 1,34, -0,13, 2,06, 0, 1,14, -0,1, 1,76, 1,34, -0,13, 2,06, 0,02, 1,3, -0,09, 1,68, 1,25, -0,1, 1,75, 0,01, 1,25, -0,1, 1,75, 1,41, -0,1, 1,78, 0,01, 1,41, -0,1, 1,78, 1,42, -0,12, 1,94, 0,01, 1,42, -0,12, 1,94, 1,5, -0,12, 1,93, 0,01, 1,24, -0,11, 1,89, 1,41, -0,1, 1,78, 0,01, 1,21, -0,12, 1,91, 1,09, -0,13, 1,99, 0,01), (1,342, 0,6, -0,02, 0,92, 1,45, -0,09, 1,96, 0, 1,22, -0,07, 1,68, 1,45, -0,09, 1,96, 0,02, 1,37, -0,06, 1,58, 1,33, -0,07, 1,66, 0,01, 1,33, -0,07, 1,66, 1,49, -0,06, 1,66, 0,01, 1,49, -0,06, 1,66, 1,52, -0,08, 1,83, 0,01, 1,52, -0,08, 1,83, 1,6, -0,07, 1,81, 0,01, 1,34, -0,08, 1,79, 1,49, -0,06, 1,66, 0,01, 1,31, -0,08, 1,81, 1,2, -0,1, 1,91, 0,01), (1,346, 0,61, -0,01, 0,89, 1,55, -0,05, 1,84, 0, 1,3, -0,04, 1,58, 1,55, -0,05, 1,84, 0,02, 1,44, -0,02, 1,47, 1,41, -0,03, 1,55, 0,01, 1,41, -0,03, 1,55, 1,57, -0,02, 1,55, 0,01, 1,57, -0,02, 1,55, 1,61, -0,04, 1,7, 0,01, 1,61, -0,04, 1,7, 1,69, -0,03, 1,68, 0,01, 1,43, -0,05, 1,69, 1,57, -0,02, 1,55, 0,01, 1,4, -0,05, 1,71, 1,29, -0,06, 1,82, 0,01), (1,35, 0,61, -0,01, 0,86, 1,64, -0,02, 1,72, 0, 1,36, -0,02, 1,49, 1,64, -0,02, 1,72, 0,02, 1,49, 0, 1,36, 1,47, -0,01, 1,45, 0,01, 1,47, -0,01, 1,45, 1,63, 0,01, 1,43, 0,01, 1,63, 0,01, 1,43, 1,69, 0, 1,58, 0,01, 1,69, 0, 1,58, 1,76, 0, 1,55, 0,01, 1,5, -0,02, 1,58, 1,63, 0,01, 1,43, 0,01, 1,47, -0,02, 1,61, 1,38, -0,04, 1,72, 0,01), (1,354, 0,61, 0, 0,83, 1,71, 0,01, 1,6, 0, 1,42, 0, 1,39, 1,71, 0,01, 1,6, 0,02, 1,54, 0,02, 1,25, 1,52, 0,01, 1,34, 0,01, 1,52, 0,01, 1,34, 1,68, 0,03, 1,3, 0,01, 1,68, 0,03, 1,3, 1,75, 0,02, 1,45, 0,01, 1,75, 0,02, 1,45, 1,82, 0,03, 1,41, 0,01, 1,56, 0,01, 1,47, 1,68, 0,03, 1,3, 0,01, 1,54, 0, 1,5, 1,46, -0,01, 1,62, 0,01), (1,358, 0,62, 0, 0,81, 1,78, 0,03, 1,47, 0, 1,47, 0,02, 1,29, 1,78, 0,03, 1,47, 0,02, 1,57, 0,03, 1,15, 1,56, 0,03, 1,23, 0,01, 1,56, 0,03, 1,23, 1,71, 0,04, 1,18, 0,01, 1,71, 0,04, 1,18, 1,8, 0,04, 1,33, 0,01, 1,8, 0,04, 1,33, 1,87, 0,04, 1,28, 0,01, 1,62, 0,02, 1,36, 1,71, 0,04, 1,18, 0,01, 1,6, 0,02, 1,39, 1,52, 0,01, 1,52, 0,01), (1,363, 0,62, 0, 0,78, 1,83, 0,04, 1,35, 0, 1,5, 0,03, 1,2, 1,83, 0,04, 1,35, 0,02, 1,6, 0,04, 1,04, 1,59, 0,03, 1,13, 0,01, 1,59, 0,03, 1,13, 1,74, 0,04, 1,07, 0,01, 1,74, 0,04, 1,07, 1,84, 0,04, 1,2, 0,01, 1,84, 0,04, 1,2, 1,9, 0,05, 1,16, 0,01, 1,66, 0,03, 1,25, 1,74, 0,04, 1,07, 0,01, 1,64, 0,03, 1,29, 1,58, 0,02, 1,42, 0,01), (1,367, 0,62, -0,01, 0,76, 1,87, 0,04, 1,24, 0, 1,53, 0,03, 1,11, 1,87, 0,04, 1,24, 0,02, 1,61, 0,03, 0,95, 1,62, 0,03, 1,04, 0,01, 1,62, 0,03, 1,04, 1,76, 0,04, 0,96, 0,01, 1,76, 0,04, 0,96, 1,87, 0,04, 1,09, 0,01, 1,87, 0,04, 1,09, 1,93, 0,05, 1,04, 0,01, 1,69, 0,04, 1,15, 1,76, 0,04, 0,96, 0,01, 1,68, 0,03, 1,19, 1,63, 0,03, 1,32, 0,01), (1,371, 0,62, 0, 0,73, 1,9, 0,05, 1,13, 0, 1,55, 0,03, 1,03, 1,9, 0,05, 1,13, 0,02, 1,62, 0,04, 0,86, 1,63, 0,04, 0,95, 0,01, 1,63, 0,04, 0,95, 1,77, 0,05, 0,86, 0,01, 1,77, 0,05, 0,86, 1,89, 0,05, 0,98, 0,01, 1,89, 0,05, 0,98, 1,94, 0,05, 0,93, 0,01, 1,71, 0,04, 1,06, 1,77, 0,05, 0,86, 0,01, 1,7, 0,04, 1,09, 1,66, 0,04, 1,23, 0,01), (1,375, 0,61, 0, 0,71, 1,91, 0,05, 1,03, 0, 1,56, 0,04, 0,94, 1,91, 0,05, 1,03, 0,02, 1,63, 0,05, 0,77, 1,64, 0,05, 0,86, 0,01, 1,64, 0,05, 0,86, 1,77, 0,05, 0,77, 0,01, 1,77, 0,05, 0,77, 1,9, 0,06, 0,88, 0,01, 1,9, 0,06, 0,88, 1,95, 0,06, 0,82, 0,01, 1,73, 0,05, 0,96, 1,77, 0,05, 0,77, 0,01, 1,72, 0,05, 1, 1,68, 0,04, 1,14, 0,01), (1,379, 0,61, 0, 0,68, 1,93, 0,06, 0,92, 0, 1,57, 0,04, 0,86, 1,93, 0,06, 0,92, 0,02, 1,62, 0,05, 0,69, 1,65, 0,05, 0,77, 0,01, 1,65, 0,05, 0,77, 1,77, 0,06, 0,67, 0,01, 1,77, 0,06, 0,67, 1,9, 0,06, 0,78, 0,01, 1,9, 0,06, 0,78, 1,95, 0,07, 0,72, 0,01, 1,74, 0,05, 0,87, 1,77, 0,06, 0,67, 0,01, 1,73, 0,05, 0,91, 1,7, 0,04, 1,05, 0,01), (1,383, 0,61, 0,01, 0,66, 1,94, 0,06, 0,82, 0, 1,58, 0,05, 0,78, 1,94, 0,06, 0,82, 0,02, 1,62, 0,06, 0,6, 1,64, 0,05, 0,68, 0,01, 1,64, 0,05, 0,68, 1,77, 0,06, 0,58, 0,01, 1,77, 0,06, 0,58, 1,9, 0,07, 0,68, 0,01, 1,9, 0,07, 0,68, 1,94, 0,07, 0,61, 0,01, 1,74, 0,06, 0,78, 1,77, 0,06, 0,58, 0,01, 1,74, 0,05, 0,82, 1,72, 0,05, 0,96, 0,01), (1,388, 0,6, 0,01, 0,63, 1,94, 0,07, 0,72, 0, 1,58, 0,05, 0,7, 1,94, 0,07, 0,72, 0,02, 1,61, 0,06, 0,52, 1,64, 0,06, 0,6, 0,01, 1,64, 0,06, 0,6, 1,75, 0,07, 0,49, 0,01, 1,75, 0,07, 0,49, 1,89, 0,07, 0,57, 0,01, 1,89, 0,07, 0,57, 1,93, 0,07, 0,51, 0,01, 1,74, 0,06, 0,69, 1,75, 0,07, 0,49, 0,01, 1,74, 0,06, 0,73, 1,73, 0,05, 0,87, 0,01), (1,392, 0,6, -0,01, 0,58, 1,94, 0,04, 0,59, 0, 1,58, 0,03, 0,59, 1,94, 0,04, 0,59, 0,02, 1,6, 0,04, 0,41, 1,63, 0,04, 0,49, 0,01, 1,63, 0,04, 0,49, 1,74, 0,05, 0,37, 0,01, 1,74, 0,05, 0,37, 1,88, 0,05, 0,45, 0,01, 1,88, 0,05, 0,45, 1,92, 0,05, 0,38, 0,01, 1,74, 0,04, 0,57, 1,74, 0,05, 0,37, 0,01, 1,74, 0,04, 0,61, 1,74, 0,03, 0,75, 0,01), (1,396, 0,59, -0,01, 0,56, 1,93, 0,05, 0,49, 0, 1,57, 0,03, 0,51, 1,93, 0,05, 0,49, 0,02, 1,58, 0,04, 0,33, 1,62, 0,04, 0,41, 0,01, 1,62, 0,04, 0,41, 1,72, 0,05, 0,28, 0,01, 1,72, 0,05, 0,28, 1,87, 0,05, 0,35, 0,01, 1,87, 0,05, 0,35, 1,9, 0,06, 0,28, 0,01, 1,73, 0,04, 0,48, 1,72, 0,05, 0,28, 0,01, 1,73, 0,04, 0,52, 1,74, 0,03, 0,67, 0,01), (1,402, 0,58, 0, 0,54, 1,91, 0,05, 0,37, 0, 1,56, 0,04, 0,42, 1,91, 0,05, 0,37, 0,02, 1,55, 0,04, 0,24, 1,6, 0,04, 0,31, 0,01, 1,6, 0,04, 0,31, 1,69, 0,05, 0,18, 0,01, 1,69, 0,05, 0,18, 1,84, 0,05, 0,24, 0,01, 1,84, 0,05, 0,24, 1,87, 0,06, 0,17, 0,01, 1,71, 0,04, 0,38, 1,69, 0,05, 0,18, 0,01, 1,72, 0,04, 0,42, 1,74, 0,03, 0,56, 0,01), (1,41, 0,57, 0,01, 0,51, 1,89, 0,04, 0,28, 0, 1,54, 0,03, 0,34, 1,89, 0,04, 0,28, 0,02, 1,53, 0,04, 0,16, 1,57, 0,04, 0,23, 0,01, 1,57, 0,04, 0,23, 1,66, 0,05, 0,09, 0,01, 1,66, 0,05, 0,09, 1,82, 0,05, 0,15, 0,01, 1,82, 0,05, 0,15, 1,84, 0,06, 0,07, 0,01, 1,69, 0,04, 0,29, 1,66, 0,05, 0,09, 0,01, 1,7, 0,04, 0,33, 1,73, 0,03, 0,47, 0,01), (1,419, 0,56, 0,02, 0,48, 1,87, 0,04, 0,18, 0, 1,52, 0,03, 0,26, 1,87, 0,04, 0,18, 0,02, 1,49, 0,05, 0,08, 1,55, 0,04, 0,15, 0,01, 1,55, 0,04, 0,15, 1,63, 0,05, 0,01, 0,01, 1,63, 0,05, 0,01, 1,78, 0,05, 0,06, 0,01, 1,78, 0,05, 0,06, 1,8, 0,06, -0,02, 0,01, 1,67, 0,04, 0,2, 1,63, 0,05, 0,01, 0,01, 1,68, 0,04, 0,24, 1,71, 0,02, 0,39, 0,01), (1,427, 0,55, 0,02, 0,45, 1,84, 0,04, 0,08, 0, 1,49, 0,04, 0,18, 1,84, 0,04, 0,08, 0,02, 1,46, 0,05, 0, 1,51, 0,05, 0,07, 0,01, 1,51, 0,05, 0,07, 1,59, 0,06, -0,07, 0,01, 1,59, 0,06, -0,07, 1,75, 0,05, -0,04, 0,01, 1,75, 0,05, -0,04, 1,76, 0,06, -0,11, 0,01, 1,64, 0,04, 0,12, 1,59, 0,06, -0,07, 0,01, 1,65, 0,04, 0,16, 1,69, 0,02, 0,3, 0,01), (1,44, 0,53, 0,04, 0,41, 1,8, 0,05, -0,01, 0, 1,46, 0,04, 0,1, 1,8, 0,05, -0,01, 0,02, 1,42, 0,07, -0,07, 1,48, 0,06, -0,01, 0,01, 1,48, 0,06, -0,01, 1,54, 0,08, -0,15, 0,01, 1,54, 0,08, -0,15, 1,71, 0,07, -0,12, 0,01, 1,71, 0,07, -0,12, 1,72, 0,08, -0,2, 0,01, 1,61, 0,05, 0,03, 1,54, 0,08, -0,15, 0,01, 1,62, 0,04, 0,07, 1,67, 0,02, 0,21, 0,01), (1,483, 0,54, 0,11, 0,37, 1,84, 0,12, 0,02, 0, 1,49, 0,12, 0,11, 1,84, 0,12, 0,02, 0,02, 1,46, 0,16, -0,06, 1,52, 0,14, 0,01, 0,01, 1,52, 0,14, 0,01, 1,59, 0,17, -0,13, 0,01, 1,59, 0,17, -0,13, 1,75, 0,15, -0,1, 0,01, 1,75, 0,15, -0,1, 1,77, 0,17, -0,17, 0,01, 1,64, 0,12, 0,05, 1,59, 0,17, -0,13, 0,01, 1,65, 0,11, 0,09, 1,69, 0,08, 0,23, 0,01), (1,498, 0,58, 0,12, 0,35, 1,89, 0,15, 0,1, 0, 1,54, 0,14, 0,17, 1,89, 0,15, 0,1, 0,02, 1,52, 0,19, 0, 1,57, 0,17, 0,07, 0,01, 1,57, 0,17, 0,07, 1,66, 0,2, -0,07, 0,01, 1,66, 0,2, -0,07, 1,81, 0,18, -0,02, 0,01, 1,81, 0,18, -0,02, 1,83, 0,2, -0,09, 0,01, 1,69, 0,15, 0,12, 1,66, 0,2, -0,07, 0,01, 1,7, 0,14, 0,16, 1,73, 0,11, 0,3, 0,01), (1,515, 0,59, 0,12, 0,37, 1,92, 0,12, 0,19, 0, 1,56, 0,12, 0,24, 1,92, 0,12, 0,19, 0,02, 1,56, 0,17, 0,07, 1,61, 0,15, 0,14, 0,01, 1,61, 0,15, 0,14, 1,7, 0,18, 0,01, 0,01, 1,7, 0,18, 0,01, 1,85, 0,16, 0,07, 0,01, 1,85, 0,16, 0,07, 1,88, 0,18, 0, 0,01, 1,72, 0,13, 0,2, 1,7, 0,18, 0,01, 0,01, 1,73, 0,12, 0,24, 1,75, 0,08, 0,38, 0,01), (1,531, 0,61, 0,11, 0,39, 1,94, 0,08, 0,29, 0, 1,59, 0,09, 0,31, 1,94, 0,08, 0,29, 0,02, 1,59, 0,14, 0,14, 1,63, 0,12, 0,21, 0,01, 1,63, 0,12, 0,21, 1,73, 0,14, 0,09, 0,01, 1,73, 0,14, 0,09, 1,88, 0,12, 0,16, 0,01, 1,88, 0,12, 0,16, 1,91, 0,14, 0,09, 0,01, 1,75, 0,09, 0,28, 1,73, 0,14, 0,09, 0,01, 1,75, 0,08, 0,32, 1,76, 0,05, 0,46, 0,01), (1,548, 0,63, 0,11, 0,41, 1,96, 0,05, 0,4, 0, 1,6, 0,07, 0,4, 1,96, 0,05, 0,4, 0,02, 1,62, 0,11, 0,23, 1,66, 0,09, 0,3, 0,01, 1,66, 0,09, 0,3, 1,77, 0,11, 0,19, 0,01, 1,77, 0,11, 0,19, 1,91, 0,09, 0,26, 0,01, 1,91, 0,09, 0,26, 1,95, 0,1, 0,2, 0,01, 1,77, 0,06, 0,38, 1,77, 0,11, 0,19, 0,01, 1,77, 0,05, 0,42, 1,77, 0,02, 0,56, 0,01), (1,563, 0,64, 0,1, 0,43, 1,98, 0,02, 0,5, 0, 1,62, 0,04, 0,48, 1,98, 0,02, 0,5, 0,02, 1,65, 0,09, 0,31, 1,68, 0,06, 0,39, 0,01, 1,68, 0,06, 0,39, 1,79, 0,09, 0,28, 0,01, 1,79, 0,09, 0,28, 1,93, 0,06, 0,36, 0,01, 1,93, 0,06, 0,36, 1,97, 0,08, 0,3, 0,01, 1,78, 0,04, 0,47, 1,79, 0,09, 0,28, 0,01, 1,78, 0,03, 0,51, 1,77, -0,01, 0,65, 0,01), (1,575, 0,65, 0,1, 0,46, 1,98, 0, 0,6, 0, 1,62, 0,03, 0,56, 1,98, 0, 0,6, 0,02, 1,66, 0,07, 0,39, 1,69, 0,05, 0,47, 0,01, 1,69, 0,05, 0,47, 1,81, 0,07, 0,36, 0,01, 1,81, 0,07, 0,36, 1,94, 0,04, 0,46, 0,01, 1,94, 0,04, 0,46, 1,99, 0,06, 0,39, 0,01, 1,79, 0,02, 0,56, 1,81, 0,07, 0,36, 0,01, 1,78, 0,01, 0,59, 1,76, -0,03, 0,73, 0,01), (1,587, 0,66, 0,09, 0,48, 1,98, -0,02, 0,7, 0, 1,63, 0,01, 0,64, 1,98, -0,02, 0,7, 0,02, 1,68, 0,06, 0,47, 1,7, 0,03, 0,55, 0,01, 1,7, 0,03, 0,55, 1,83, 0,05, 0,46, 0,01, 1,83, 0,05, 0,46, 1,95, 0,02, 0,56, 0,01, 1,95, 0,02, 0,56, 2, 0,04, 0,5, 0,01, 1,79, 0, 0,65, 1,83, 0,05, 0,46, 0,01, 1,78, -0,01, 0,68, 1,76, -0,05, 0,82, 0,01), (1,6, 0,67, 0,09, 0,5, 1,98, -0,04, 0,8, 0, 1,63, 0, 0,72, 1,98, -0,04, 0,8, 0,02, 1,69, 0,04, 0,56, 1,7, 0,02, 0,64, 0,01, 1,7, 0,02, 0,64, 1,84, 0,04, 0,55, 0,01, 1,84, 0,04, 0,55, 1,96, 0, 0,66, 0,01, 1,96, 0, 0,66, 2,01, 0,02, 0,6, 0,01, 1,79, -0,02, 0,74, 1,84, 0,04, 0,55, 0,01, 1,78, -0,03, 0,77, 1,74, -0,06, 0,91, 0,01), (1,613, 0,69, 0,08, 0,53, 1,96, -0,05, 0,91, 0, 1,62, -0,02, 0,81, 1,96, -0,05, 0,91, 0,02, 1,69, 0,03, 0,65, 1,7, 0, 0,73, 0,01, 1,7, 0, 0,73, 1,84, 0,02, 0,65, 0,01, 1,84, 0,02, 0,65, 1,95, -0,01, 0,76, 0,01, 1,95, -0,01, 0,76, 2,01, 0, 0,71, 0,01, 1,78, -0,03, 0,83, 1,84, 0,02, 0,65, 0,01, 1,77, -0,04, 0,87, 1,73, -0,08, 1, 0,01), (1,625, 0,7, 0,08, 0,56, 1,95, -0,07, 1,02, 0, 1,61, -0,03, 0,89, 1,95, -0,07, 1,02, 0,02, 1,69, 0,02, 0,74, 1,7, -0,01, 0,82, 0,01, 1,7, -0,01, 0,82, 1,84, 0,01, 0,75, 0,01, 1,84, 0,01, 0,75, 1,95, -0,03, 0,87, 0,01, 1,95, -0,03, 0,87, 2,01, -0,01, 0,82, 0,01, 1,77, -0,04, 0,93, 1,84, 0,01, 0,75, 0,01, 1,75, -0,05, 0,97, 1,7, -0,09, 1,1, 0,01), (1,638, 0,71, 0,08, 0,59, 1,92, -0,08, 1,12, 0, 1,6, -0,04, 0,98, 1,92, -0,08, 1,12, 0,02, 1,69, 0, 0,83, 1,69, -0,02, 0,91, 0,01, 1,69, -0,02, 0,91, 1,83, 0, 0,85, 0,01, 1,83, 0, 0,85, 1,93, -0,04, 0,98, 0,01, 1,93, -0,04, 0,98, 1,99, -0,03, 0,93, 0,01, 1,75, -0,05, 1,03, 1,83, 0, 0,85, 0,01, 1,73, -0,06, 1,06, 1,67, -0,1, 1,19, 0,01), (1,648, 0,71, 0,07, 0,61, 1,9, -0,09, 1,21, 0, 1,58, -0,05, 1,05, 1,9, -0,09, 1,21, 0,02, 1,68, 0, 0,91, 1,67, -0,03, 0,99, 0,01, 1,67, -0,03, 0,99, 1,82, -0,01, 0,94, 0,01, 1,82, -0,01, 0,94, 1,91, -0,05, 1,07, 0,01, 1,91, -0,05, 1,07, 1,98, -0,04, 1,03, 0,01, 1,73, -0,06, 1,11, 1,82, -0,01, 0,94, 0,01, 1,71, -0,07, 1,14, 1,64, -0,11, 1,26, 0,01), (1,66, 0,72, 0,07, 0,64, 1,86, -0,11, 1,32, 0, 1,55, -0,06, 1,14, 1,86, -0,11, 1,32, 0,02, 1,66, -0,01, 1, 1,65, -0,04, 1,08, 0,01, 1,65, -0,04, 1,08, 1,81, -0,02, 1,04, 0,01, 1,81, -0,02, 1,04, 1,89, -0,06, 1,18, 0,01, 1,89, -0,06, 1,18, 1,95, -0,05, 1,14, 0,01, 1,7, -0,08, 1,2, 1,81, -0,02, 1,04, 0,01, 1,68, -0,09, 1,23, 1,6, -0,12, 1,35, 0,01), (1,673, 0,72, 0,06, 0,67, 1,82, -0,12, 1,42, 0, 1,52, -0,07, 1,22, 1,82, -0,12, 1,42, 0,02, 1,64, -0,02, 1,09, 1,63, -0,05, 1,17, 0,01, 1,63, -0,05, 1,17, 1,78, -0,03, 1,14, 0,01, 1,78, -0,03, 1,14, 1,85, -0,07, 1,28, 0,01, 1,85, -0,07, 1,28, 1,92, -0,06, 1,25, 0,01, 1,67, -0,09, 1,29, 1,78, -0,03, 1,14, 0,01, 1,64, -0,1, 1,32, 1,56, -0,14, 1,44, 0,01), (1,685, 0,73, 0,06, 0,7, 1,77, -0,13, 1,52, 0, 1,49, -0,08, 1,3, 1,77, -0,13, 1,52, 0,02, 1,62, -0,03, 1,18, 1,59, -0,06, 1,26, 0,01, 1,59, -0,06, 1,26, 1,75, -0,04, 1,24, 0,01, 1,75, -0,04, 1,24, 1,81, -0,09, 1,38, 0,01, 1,81, -0,09, 1,38, 1,89, -0,07, 1,35, 0,01, 1,63, -0,1, 1,38, 1,75, -0,04, 1,24, 0,01, 1,6, -0,11, 1,41, 1,51, -0,15, 1,52, 0,01), (1,698, 0,73, 0,05, 0,72, 1,71, -0,14, 1,62, 0, 1,45, -0,09, 1,38, 1,71, -0,14, 1,62, 0,02, 1,58, -0,04, 1,26, 1,56, -0,07, 1,34, 0,01, 1,56, -0,07, 1,34, 1,72, -0,05, 1,33, 0,01, 1,72, -0,05, 1,33, 1,77, -0,1, 1,48, 0,01, 1,77, -0,1, 1,48, 1,84, -0,08, 1,46, 0,01, 1,58, -0,11, 1,47, 1,72, -0,05, 1,33, 0,01, 1,55, -0,12, 1,5, 1,46, -0,16, 1,6, 0,01), (1,71, 0,73, 0,05, 0,75, 1,65, -0,15, 1,7, 0, 1,41, -0,1, 1,45, 1,65, -0,15, 1,7, 0,02, 1,55, -0,05, 1,35, 1,52, -0,08, 1,42, 0,01, 1,52, -0,08, 1,42, 1,68, -0,06, 1,42, 0,01, 1,68, -0,06, 1,42, 1,72, -0,11, 1,58, 0,01, 1,72, -0,11, 1,58, 1,79, -0,09, 1,56, 0,01, 1,53, -0,12, 1,55, 1,68, -0,06, 1,42, 0,01, 1,5, -0,13, 1,58, 1,4, -0,17, 1,67, 0,01), (1,723, 0,73, 0,04, 0,78, 1,59, -0,16, 1,79, 0, 1,36, -0,11, 1,52, 1,59, -0,16, 1,79, 0,02, 1,51, -0,06, 1,43, 1,47, -0,09, 1,5, 0,01, 1,47, -0,09, 1,5, 1,63, -0,07, 1,51, 0,01, 1,63, -0,07, 1,51, 1,66, -0,11, 1,67, 0,01, 1,66, -0,11, 1,67, 1,74, -0,1, 1,65, 0,01, 1,48, -0,13, 1,63, 1,63, -0,07, 1,51, 0,01, 1,45, -0,14, 1,65, 1,34, -0,18, 1,74, 0,01), (1,74, 0,73, 0,02, 0,79, 1,51, -0,19, 1,86, 0, 1,3, -0,13, 1,57, 1,51, -0,19, 1,86, 0,02, 1,46, -0,09, 1,49, 1,41, -0,11, 1,56, 0,01, 1,41, -0,11, 1,56, 1,57, -0,1, 1,59, 0,01, 1,57, -0,1, 1,59, 1,59, -0,14, 1,75, 0,01, 1,59, -0,14, 1,75, 1,67, -0,13, 1,74, 0,01, 1,41, -0,15, 1,69, 1,57, -0,1, 1,59, 0,01, 1,38, -0,16, 1,71, 1,26, -0,2, 1,79, 0,01), (1,752, 0,73, 0,01, 0,82, 1,44, -0,19, 1,94, 0, 1,25, -0,14, 1,64, 1,44, -0,19, 1,94, 0,02, 1,41, -0,09, 1,57, 1,36, -0,12, 1,64, 0,01, 1,36, -0,12, 1,64, 1,52, -0,1, 1,67, 0,01, 1,52, -0,1, 1,67, 1,53, -0,15, 1,83, 0,01, 1,53, -0,15, 1,83, 1,61, -0,13, 1,82, 0,01, 1,35, -0,16, 1,76, 1,52, -0,1, 1,67, 0,01, 1,32, -0,17, 1,78, 1,2, -0,21, 1,85, 0,01), (1,765, 0,73, 0,01, 0,85, 1,37, -0,2, 2,01, 0, 1,19, -0,14, 1,7, 1,37, -0,2, 2,01, 0,02, 1,36, -0,09, 1,64, 1,31, -0,12, 1,7, 0,01, 1,31, -0,12, 1,7, 1,46, -0,11, 1,75, 0,01, 1,46, -0,11, 1,75, 1,46, -0,15, 1,91, 0,01, 1,46, -0,15, 1,91, 1,54, -0,14, 1,91, 0,01, 1,29, -0,16, 1,83, 1,46, -0,11, 1,75, 0,01, 1,25, -0,17, 1,85, 1,13, -0,21, 1,91, 0,01), (1,777, 0,72, 0,01, 0,89, 1,29, -0,2, 2,08, 0, 1,14, -0,15, 1,76, 1,29, -0,2, 2,08, 0,02, 1,31, -0,1, 1,71, 1,25, -0,13, 1,77, 0,01, 1,25, -0,13, 1,77, 1,4, -0,11, 1,82, 0,01, 1,4, -0,11, 1,82, 1,39, -0,15, 1,98, 0,01, 1,39, -0,15, 1,98, 1,47, -0,14, 1,98, 0,01, 1,23, -0,17, 1,89, 1,4, -0,11, 1,82, 0,01, 1,19, -0,18, 1,91, 1,06, -0,22, 1,96, 0,01), (1,792, 0,71, 0, 0,92, 1,21, -0,21, 2,15, 0, 1,07, -0,15, 1,82, 1,21, -0,21, 2,15, 0,02, 1,24, -0,1, 1,78, 1,18, -0,13, 1,84, 0,01, 1,18, -0,13, 1,84, 1,33, -0,11, 1,9, 0,01, 1,33, -0,11, 1,9, 1,31, -0,16, 2,05, 0,01, 1,31, -0,16, 2,05, 1,39, -0,14, 2,07, 0,01, 1,15, -0,17, 1,96, 1,33, -0,11, 1,9, 0,01, 1,11, -0,18, 1,97, 0,98, -0,22, 2,02, 0,01), (1,806, 0,7, 0, 0,96, 1,12, -0,21, 2,21, 0, 1, -0,15, 1,88, 1,12, -0,21, 2,21, 0,02, 1,18, -0,11, 1,85, 1,11, -0,13, 1,9, 0,01, 1,11, -0,13, 1,9, 1,26, -0,12, 1,97, 0,01, 1,26, -0,12, 1,97, 1,23, -0,16, 2,13, 0,01, 1,23, -0,16, 2,13, 1,31, -0,15, 2,14, 0,01, 1,07, -0,17, 2,02, 1,26, -0,12, 1,97, 0,01, 1,04, -0,19, 2,03, 0,9, -0,23, 2,07, 0,01), (1,819, 0,69, 0, 0,99, 1,04, -0,21, 2,26, 0, 0,95, -0,16, 1,92, 1,04, -0,21, 2,26, 0,02, 1,12, -0,11, 1,9, 1,05, -0,14, 1,95, 0,01, 1,05, -0,14, 1,95, 1,2, -0,12, 2,03, 0,01, 1,2, -0,12, 2,03, 1,16, -0,17, 2,18, 0,01, 1,16, -0,17, 2,18, 1,23, -0,15, 2,2, 0,01, 1,01, -0,18, 2,07, 1,2, -0,12, 2,03, 0,01, 0,97, -0,19, 2,08, 0,83, -0,23, 2,11, 0,01), (1,833, 0,67, -0,01, 1,02, 0,95, -0,22, 2,31, 0, 0,88, -0,16, 1,97, 0,95, -0,22, 2,31, 0,02, 1,05, -0,11, 1,96, 0,98, -0,14, 2, 0,01, 0,98, -0,14, 2, 1,12, -0,12, 2,09, 0,01, 1,12, -0,12, 2,09, 1,07, -0,17, 2,24, 0,01, 1,07, -0,17, 2,24, 1,15, -0,16, 2,26, 0,01, 0,93, -0,18, 2,12, 1,12, -0,12, 2,09, 0,01, 0,89, -0,19, 2,13, 0,75, -0,24, 2,15, 0,01), (1,848, 0,65, -0,01, 1,05, 0,87, -0,22, 2,36, 0, 0,81, -0,17, 2,01, 0,87, -0,22, 2,36, 0,02, 0,98, -0,12, 2,01, 0,91, -0,15, 2,05, 0,01, 0,91, -0,15, 2,05, 1,05, -0,13, 2,14, 0,01, 1,05, -0,13, 2,14, 0,99, -0,17, 2,29, 0,01, 0,99, -0,17, 2,29, 1,06, -0,16, 2,32, 0,01, 0,86, -0,19, 2,16, 1,05, -0,13, 2,14, 0,01, 0,82, -0,2, 2,17, 0,68, -0,24, 2,18, 0,01), (1,865, 0,63, -0,02, 1,09, 0,77, -0,23, 2,41, 0, 0,73, -0,17, 2,05, 0,77, -0,23, 2,41, 0,02, 0,91, -0,12, 2,06, 0,83, -0,15, 2,1, 0,01, 0,83, -0,15, 2,1, 0,96, -0,13, 2,2, 0,01, 0,96, -0,13, 2,2, 0,9, -0,18, 2,35, 0,01, 0,9, -0,18, 2,35, 0,97, -0,16, 2,38, 0,01, 0,77, -0,19, 2,21, 0,96, -0,13, 2,2, 0,01, 0,73, -0,2, 2,21, 0,59, -0,24, 2,22, 0,01), (1,881, 0,61, -0,02, 1,12, 0,67, -0,23, 2,44, 0, 0,66, -0,17, 2,09, 0,67, -0,23, 2,44, 0,02, 0,83, -0,12, 2,11, 0,76, -0,15, 2,14, 0,01, 0,76, -0,15, 2,14, 0,88, -0,14, 2,25, 0,01, 0,88, -0,14, 2,25, 0,81, -0,18, 2,39, 0,01, 0,81, -0,18, 2,39, 0,87, -0,17, 2,43, 0,01, 0,68, -0,19, 2,25, 0,88, -0,14, 2,25, 0,01, 0,65, -0,2, 2,25, 0,51, -0,25, 2,25, 0,01), (1,9, 0,59, -0,03, 1,16, 0,57, -0,23, 2,48, 0, 0,57, -0,18, 2,13, 0,57, -0,23, 2,48, 0,02, 0,75, -0,13, 2,15, 0,67, -0,16, 2,19, 0,01, 0,67, -0,16, 2,19, 0,78, -0,14, 2,3, 0,01, 0,78, -0,14, 2,3, 0,7, -0,18, 2,44, 0,01, 0,7, -0,18, 2,44, 0,77, -0,17, 2,48, 0,01, 0,59, -0,2, 2,29, 0,78, -0,14, 2,3, 0,01, 0,55, -0,21, 2,28, 0,41, -0,25, 2,28, 0,01), (1,921, 0,56, -0,03, 1,19, 0,46, -0,23, 2,52, 0, 0,49, -0,18, 2,16, 0,46, -0,23, 2,52, 0,02, 0,66, -0,13, 2,2, 0,58, -0,16, 2,23, 0,01, 0,58, -0,16, 2,23, 0,69, -0,14, 2,35, 0,01, 0,69, -0,14, 2,35, 0,6, -0,18, 2,48, 0,01, 0,6, -0,18, 2,48, 0,67, -0,17, 2,52, 0,01, 0,5, -0,2, 2,32, 0,69, -0,14, 2,35, 0,01, 0,46, -0,21, 2,32, 0,32, -0,25, 2,3, 0,01), (1,94, 0,53, -0,04, 1,23, 0,37, -0,23, 2,54, 0, 0,42, -0,18, 2,19, 0,37, -0,23, 2,54, 0,02, 0,58, -0,13, 2,23, 0,5, -0,16, 2,26, 0,01, 0,5, -0,16, 2,26, 0,61, -0,14, 2,38, 0,01, 0,61, -0,14, 2,38, 0,51, -0,18, 2,51, 0,01, 0,51, -0,18, 2,51, 0,57, -0,17, 2,56, 0,01, 0,42, -0,2, 2,35, 0,61, -0,14, 2,38, 0,01, 0,38, -0,21, 2,34, 0,24, -0,25, 2,32, 0,01), (1,962, 0,5, -0,05, 1,26, 0,27, -0,23, 2,57, 0, 0,33, -0,18, 2,22, 0,27, -0,23, 2,57, 0,02, 0,5, -0,13, 2,27, 0,42, -0,16, 2,29, 0,01, 0,42, -0,16, 2,29, 0,51, -0,14, 2,42, 0,01, 0,51, -0,14, 2,42, 0,41, -0,18, 2,54, 0,01, 0,41, -0,18, 2,54, 0,47, -0,17, 2,59, 0,01, 0,33, -0,2, 2,38, 0,51, -0,14, 2,42, 0,01, 0,29, -0,21, 2,37, 0,15, -0,25, 2,34, 0,01), (1,99, 0,46, -0,07, 1,29, 0,17, -0,23, 2,59, 0, 0,25, -0,18, 2,24, 0,17, -0,23, 2,59, 0,02, 0,41, -0,14, 2,3, 0,33, -0,16, 2,32, 0,01, 0,33, -0,16, 2,32, 0,42, -0,14, 2,45, 0,01, 0,42, -0,14, 2,45, 0,31, -0,18, 2,57, 0,01, 0,31, -0,18, 2,57, 0,37, -0,17, 2,62, 0,01, 0,23, -0,2, 2,4, 0,42, -0,14, 2,45, 0,01, 0,19, -0,21, 2,39, 0,06, -0,25, 2,36, 0,01), (2,019, 0,43, -0,08, 1,32, 0,07, -0,22, 2,6, 0, 0,17, -0,18, 2,26, 0,07, -0,22, 2,6, 0,02, 0,33, -0,14, 2,33, 0,25, -0,16, 2,34, 0,01, 0,25, -0,16, 2,34, 0,33, -0,15, 2,47, 0,01, 0,33, -0,15, 2,47, 0,22, -0,18, 2,59, 0,01, 0,22, -0,18, 2,59, 0,27, -0,17, 2,64, 0,01, 0,14, -0,2, 2,42, 0,33, -0,15, 2,47, 0,01, 0,11, -0,21, 2,41, -0,03, -0,24, 2,37, 0,01), (2,054, 0,39, -0,1, 1,34, -0,02, -0,21, 2,61, 0, 0,09, -0,18, 2,27, -0,02, -0,21, 2,61, 0,02, 0,25, -0,14, 2,34, 0,16, -0,17, 2,35, 0,01, 0,16, -0,17, 2,35, 0,24, -0,15, 2,49, 0,01, 0,24, -0,15, 2,49, 0,12, -0,18, 2,6, 0,01, 0,12, -0,18, 2,6, 0,18, -0,16, 2,66, 0,01, 0,06, -0,19, 2,43, 0,24, -0,15, 2,49, 0,01, 0,02, -0,2, 2,42, -0,11, -0,24, 2,37, 0,01), (2,129, 0,34, -0,15, 1,35, -0,12, -0,2, 2,61, 0, 0,01, -0,18, 2,27, -0,12, -0,2, 2,61, 0,02, 0,17, -0,16, 2,35, 0,08, -0,17, 2,35, 0,01, 0,08, -0,17, 2,35, 0,16, -0,16, 2,5, 0,01, 0,16, -0,16, 2,5, 0,03, -0,18, 2,6, 0,01, 0,03, -0,18, 2,6, 0,09, -0,17, 2,66, 0,01, -0,03, -0,19, 2,43, 0,16, -0,16, 2,5, 0,01, -0,07, -0,19, 2,41, -0,2, -0,21, 2,36, 0,01); s 2,2 | bahn (0, 0,26, -0,24, 1,25, 0,16, -0,31, 2,59, 0, 0,18, -0,3, 2,23, 0,16, -0,31, 2,59, 0,02, 0,36, -0,33, 2,26, 0,28, -0,31, 2,29, 0,01, 0,28, -0,31, 2,29, 0,39, -0,34, 2,41, 0,01, 0,39, -0,34, 2,41, 0,3, -0,33, 2,54, 0,01, 0,3, -0,33, 2,54, 0,36, -0,35, 2,59, 0,01, 0,19, -0,31, 2,39, 0,39, -0,34, 2,41, 0,01, 0,15, -0,3, 2,39, 0,01, -0,28, 2,38, 0,01), (0,077, 0,23, -0,27, 1,25, 0,07, -0,36, 2,57, 0, 0,11, -0,33, 2,22, 0,07, -0,36, 2,57, 0,02, 0,29, -0,37, 2,25, 0,21, -0,36, 2,28, 0,01, 0,21, -0,36, 2,28, 0,31, -0,39, 2,4, 0,01, 0,31, -0,39, 2,4, 0,21, -0,38, 2,54, 0,01, 0,21, -0,38, 2,54, 0,28, -0,4, 2,58, 0,01, 0,11, -0,35, 2,38, 0,31, -0,39, 2,4, 0,01, 0,08, -0,34, 2,38, -0,07, -0,31, 2,36, 0,01), (0,117, 0,22, -0,31, 1,2, -0,01, -0,41, 2,52, 0, 0,05, -0,39, 2,16, -0,01, -0,41, 2,52, 0,02, 0,22, -0,43, 2,21, 0,14, -0,41, 2,23, 0,01, 0,14, -0,41, 2,23, 0,23, -0,45, 2,36, 0,01, 0,23, -0,45, 2,36, 0,13, -0,44, 2,49, 0,01, 0,13, -0,44, 2,49, 0,19, -0,46, 2,53, 0,01, 0,04, -0,4, 2,33, 0,23, -0,45, 2,36, 0,01, 0, -0,39, 2,32, -0,14, -0,36, 2,3, 0,01), (0,163, 0,2, -0,33, 1,19, -0,1, -0,46, 2,49, 0, -0,02, -0,42, 2,14, -0,1, -0,46, 2,49, 0,02, 0,15, -0,48, 2,19, 0,06, -0,46, 2,21, 0,01, 0,06, -0,46, 2,21, 0,15, -0,5, 2,34, 0,01, 0,15, -0,5, 2,34, 0,05, -0,49, 2,46, 0,01, 0,05, -0,49, 2,46, 0,1, -0,52, 2,51, 0,01, -0,03, -0,44, 2,3, 0,15, -0,5, 2,34, 0,01, -0,07, -0,43, 2,29, -0,21, -0,39, 2,27, 0,01), (0,206, 0,18, -0,35, 1,17, -0,15, -0,53, 2,46, 0, -0,06, -0,48, 2,11, -0,15, -0,53, 2,46, 0,02, 0,1, -0,56, 2,16, 0,02, -0,53, 2,18, 0,01, 0,02, -0,53, 2,18, 0,1, -0,59, 2,3, 0,01, 0,1, -0,59, 2,3, -0,01, -0,58, 2,43, 0,01, -0,01, -0,58, 2,43, 0,05, -0,61, 2,48, 0,01, -0,08, -0,51, 2,27, 0,1, -0,59, 2,3, 0,01, -0,12, -0,49, 2,26, -0,25, -0,43, 2,24, 0,01), (0,223, 0,16, -0,37, 1,16, -0,18, -0,6, 2,43, 0, -0,09, -0,54, 2,09, -0,18, -0,6, 2,43, 0,02, 0,06, -0,63, 2,13, -0,02, -0,6, 2,15, 0,01, -0,02, -0,6, 2,15, 0,06, -0,68, 2,27, 0,01, 0,06, -0,68, 2,27, -0,05, -0,66, 2,4, 0,01, -0,05, -0,66, 2,4, 0, -0,7, 2,44, 0,01, -0,11, -0,57, 2,25, 0,06, -0,68, 2,27, 0,01, -0,15, -0,55, 2,24, -0,27, -0,48, 2,22, 0,01), (0,244, 0,13, -0,38, 1,15, -0,23, -0,66, 2,41, 0, -0,13, -0,59, 2,07, -0,23, -0,66, 2,41, 0,02, 0,01, -0,7, 2,1, -0,07, -0,66, 2,13, 0,01, -0,07, -0,66, 2,13, 0, -0,75, 2,24, 0,01, 0, -0,75, 2,24, -0,1, -0,74, 2,37, 0,01, -0,1, -0,74, 2,37, -0,06, -0,78, 2,41, 0,01, -0,16, -0,63, 2,22, 0, -0,75, 2,24, 0,01, -0,19, -0,61, 2,22, -0,31, -0,52, 2,2, 0,01), (0,269, 0,11, -0,4, 1,14, -0,3, -0,72, 2,38, 0, -0,19, -0,63, 2,04, -0,3, -0,72, 2,38, 0,02, -0,06, -0,76, 2,07, -0,13, -0,71, 2,1, 0,01, -0,13, -0,71, 2,1, -0,08, -0,82, 2,21, 0,01, -0,08, -0,82, 2,21, -0,18, -0,8, 2,34, 0,01, -0,18, -0,8, 2,34, -0,14, -0,86, 2,37, 0,01, -0,22, -0,68, 2,2, -0,08, -0,82, 2,21, 0,01, -0,25, -0,65, 2,19, -0,36, -0,55, 2,18, 0,01), (0,279, 0,09, -0,41, 1,14, -0,37, -0,74, 2,35, 0, -0,25, -0,65, 2,03, -0,37, -0,74, 2,35, 0,02, -0,14, -0,79, 2,05, -0,2, -0,74, 2,08, 0,01, -0,2, -0,74, 2,08, -0,16, -0,86, 2,18, 0,01, -0,16, -0,86, 2,18, -0,26, -0,84, 2,31, 0,01, -0,26, -0,84, 2,31, -0,23, -0,9, 2,35, 0,01, -0,29, -0,71, 2,18, -0,16, -0,86, 2,18, 0,01, -0,32, -0,68, 2,17, -0,41, -0,57, 2,17, 0,01), (0,292, 0,06, -0,42, 1,14, -0,47, -0,77, 2,32, 0, -0,33, -0,67, 2,01, -0,47, -0,77, 2,32, 0,02, -0,23, -0,82, 2,03, -0,29, -0,77, 2,06, 0,01, -0,29, -0,77, 2,06, -0,26, -0,89, 2,15, 0,01, -0,26, -0,89, 2,15, -0,37, -0,87, 2,28, 0,01, -0,37, -0,87, 2,28, -0,34, -0,93, 2,31, 0,01, -0,38, -0,73, 2,15, -0,26, -0,89, 2,15, 0,01, -0,4, -0,7, 2,15, -0,49, -0,58, 2,15, 0,01), (0,304, 0,03, -0,43, 1,14, -0,56, -0,77, 2,3, 0, -0,4, -0,68, 1,99, -0,56, -0,77, 2,3, 0,02, -0,32, -0,83, 2,01, -0,38, -0,78, 2,04, 0,01, -0,38, -0,78, 2,04, -0,36, -0,91, 2,13, 0,01, -0,36, -0,91, 2,13, -0,47, -0,87, 2,25, 0,01, -0,47, -0,87, 2,25, -0,45, -0,94, 2,29, 0,01, -0,46, -0,73, 2,13, -0,36, -0,91, 2,13, 0,01, -0,49, -0,7, 2,13, -0,56, -0,57, 2,12, 0,01), (0,321, 0, -0,44, 1,15, -0,65, -0,74, 2,28, 0, -0,48, -0,66, 1,97, -0,65, -0,74, 2,28, 0,02, -0,4, -0,82, 1,99, -0,46, -0,76, 2,02, 0,01, -0,46, -0,76, 2,02, -0,46, -0,89, 2,12, 0,01, -0,46, -0,89, 2,12, -0,56, -0,85, 2,24, 0,01, -0,56, -0,85, 2,24, -0,55, -0,92, 2,27, 0,01, -0,55, -0,71, 2,11, -0,46, -0,89, 2,12, 0,01, -0,57, -0,68, 2,11, -0,63, -0,55, 2,11, 0,01), (0,335, -0,02, -0,44, 1,16, -0,75, -0,69, 2,26, 0, -0,55, -0,62, 1,96, -0,75, -0,69, 2,26, 0,02, -0,49, -0,79, 1,99, -0,54, -0,73, 2,01, 0,01, -0,54, -0,73, 2,01, -0,55, -0,86, 2,11, 0,01, -0,55, -0,86, 2,11, -0,66, -0,81, 2,22, 0,01, -0,66, -0,81, 2,22, -0,65, -0,88, 2,25, 0,01, -0,63, -0,67, 2,1, -0,55, -0,86, 2,11, 0,01, -0,65, -0,64, 2,1, -0,7, -0,5, 2,09, 0,01), (0,342, -0,04, -0,44, 1,17, -0,82, -0,63, 2,25, 0, -0,61, -0,58, 1,96, -0,82, -0,63, 2,25, 0,02, -0,56, -0,75, 1,99, -0,61, -0,68, 2,01, 0,01, -0,61, -0,68, 2,01, -0,63, -0,81, 2,1, 0,01, -0,63, -0,81, 2,1, -0,74, -0,75, 2,21, 0,01, -0,74, -0,75, 2,21, -0,74, -0,82, 2,25, 0,01, -0,7, -0,62, 2,09, -0,63, -0,81, 2,1, 0,01, -0,71, -0,58, 2,09, -0,76, -0,45, 2,07, 0,01), (0,348, -0,06, -0,44, 1,18, -0,89, -0,56, 2,23, 0, -0,66, -0,53, 1,95, -0,89, -0,56, 2,23, 0,02, -0,62, -0,7, 1,98, -0,67, -0,63, 2, 0,01, -0,67, -0,63, 2, -0,7, -0,75, 2,1, 0,01, -0,7, -0,75, 2,1, -0,81, -0,69, 2,2, 0,01, -0,81, -0,69, 2,2, -0,82, -0,76, 2,24, 0,01, -0,76, -0,56, 2,08, -0,7, -0,75, 2,1, 0,01, -0,77, -0,53, 2,07, -0,81, -0,39, 2,06, 0,01), (0,354, -0,07, -0,41, 1,22, -0,94, -0,46, 2,24, 0, -0,71, -0,45, 1,96, -0,94, -0,46, 2,24, 0,02, -0,68, -0,62, 2, -0,72, -0,55, 2,02, 0,01, -0,72, -0,55, 2,02, -0,76, -0,66, 2,12, 0,01, -0,76, -0,66, 2,12, -0,87, -0,59, 2,22, 0,01, -0,87, -0,59, 2,22, -0,88, -0,66, 2,25, 0,01, -0,81, -0,47, 2,09, -0,76, -0,66, 2,12, 0,01, -0,82, -0,43, 2,08, -0,85, -0,29, 2,06, 0,01), (0,36, -0,08, -0,4, 1,24, -1, -0,38, 2,22, 0, -0,75, -0,39, 1,95, -1, -0,38, 2,22, 0,02, -0,73, -0,56, 2, -0,77, -0,48, 2,01, 0,01, -0,77, -0,48, 2,01, -0,83, -0,6, 2,11, 0,01, -0,83, -0,6, 2,11, -0,94, -0,52, 2,2, 0,01, -0,94, -0,52, 2,2, -0,95, -0,59, 2,24, 0,01, -0,86, -0,41, 2,07, -0,83, -0,6, 2,11, 0,01, -0,87, -0,37, 2,07, -0,89, -0,22, 2,04, 0,01), (0,367, -0,1, -0,4, 1,25, -1,05, -0,3, 2,19, 0, -0,79, -0,33, 1,94, -1,05, -0,3, 2,19, 0,02, -0,79, -0,5, 1,99, -0,82, -0,42, 2, 0,01, -0,82, -0,42, 2, -0,88, -0,53, 2,1, 0,01, -0,88, -0,53, 2,1, -0,99, -0,44, 2,18, 0,01, -0,99, -0,44, 2,18, -1,01, -0,51, 2,22, 0,01, -0,91, -0,34, 2,06, -0,88, -0,53, 2,1, 0,01, -0,91, -0,3, 2,05, -0,93, -0,15, 2,02, 0,01), (0,377, -0,12, -0,39, 1,26, -1,08, -0,21, 2,17, 0, -0,82, -0,26, 1,93, -1,08, -0,21, 2,17, 0,02, -0,82, -0,43, 1,99, -0,85, -0,35, 1,99, 0,01, -0,85, -0,35, 1,99, -0,92, -0,45, 2,09, 0,01, -0,92, -0,45, 2,09, -1,03, -0,35, 2,17, 0,01, -1,03, -0,35, 2,17, -1,06, -0,41, 2,21, 0,01, -0,94, -0,25, 2,04, -0,92, -0,45, 2,09, 0,01, -0,94, -0,21, 2,03, -0,95, -0,07, 2, 0,01), (0,388, -0,13, -0,38, 1,28, -1,11, -0,11, 2,15, 0, -0,85, -0,18, 1,91, -1,11, -0,11, 2,15, 0,02, -0,86, -0,35, 1,98, -0,88, -0,27, 1,98, 0,01, -0,88, -0,27, 1,98, -0,96, -0,36, 2,09, 0,01, -0,96, -0,36, 2,09, -1,07, -0,26, 2,16, 0,01, -1,07, -0,26, 2,16, -1,09, -0,32, 2,2, 0,01, -0,96, -0,17, 2,03, -0,96, -0,36, 2,09, 0,01, -0,96, -0,13, 2,01, -0,97, 0,01, 1,97, 0,01), (0,398, -0,14, -0,37, 1,29, -1,13, -0,02, 2,12, 0, -0,87, -0,11, 1,9, -1,13, -0,02, 2,12, 0,02, -0,89, -0,28, 1,97, -0,91, -0,19, 1,97, 0,01, -0,91, -0,19, 1,97, -0,99, -0,28, 2,08, 0,01, -0,99, -0,28, 2,08, -1,1, -0,16, 2,14, 0,01, -1,1, -0,16, 2,14, -1,13, -0,22, 2,18, 0,01, -0,99, -0,09, 2,01, -0,99, -0,28, 2,08, 0,01, -0,98, -0,05, 1,99, -0,98, 0,09, 1,94, 0,01), (0,404, -0,15, -0,36, 1,31, -1,14, 0,08, 2,1, 0, -0,87, -0,04, 1,89, -1,14, 0,08, 2,1, 0,02, -0,9, -0,19, 1,97, -0,92, -0,11, 1,96, 0,01, -0,92, -0,11, 1,96, -1,01, -0,18, 2,07, 0,01, -1,01, -0,18, 2,07, -1,11, -0,06, 2,12, 0,01, -1,11, -0,06, 2,12, -1,14, -0,12, 2,17, 0,01, -0,99, 0, 1,99, -1,01, -0,18, 2,07, 0,01, -0,99, 0,03, 1,97, -0,98, 0,17, 1,91, 0,01), (0,41, -0,16, -0,34, 1,33, -1,14, 0,2, 2,07, 0, -0,88, 0,05, 1,87, -1,14, 0,2, 2,07, 0,02, -0,91, -0,1, 1,96, -0,93, -0,01, 1,94, 0,01, -0,93, -0,01, 1,94, -1,02, -0,07, 2,06, 0,01, -1,02, -0,07, 2,06, -1,12, 0,06, 2,1, 0,01, -1,12, 0,06, 2,1, -1,15, 0,01, 2,15, 0,01, -1, 0,1, 1,97, -1,02, -0,07, 2,06, 0,01, -0,99, 0,14, 1,95, -0,97, 0,26, 1,88, 0,01), (0,417, -0,17, -0,33, 1,34, -1,13, 0,31, 2,02, 0, -0,88, 0,14, 1,84, -1,13, 0,31, 2,02, 0,02, -0,92, 0, 1,95, -0,93, 0,08, 1,92, 0,01, -0,93, 0,08, 1,92, -1,03, 0,04, 2,04, 0,01, -1,03, 0,04, 2,04, -1,12, 0,17, 2,07, 0,01, -1,12, 0,17, 2,07, -1,16, 0,13, 2,13, 0,01, -0,99, 0,2, 1,93, -1,03, 0,04, 2,04, 0,01, -0,99, 0,24, 1,91, -0,96, 0,36, 1,83, 0,01), (0,423, -0,18, -0,31, 1,36, -1,12, 0,43, 1,98, 0, -0,87, 0,23, 1,81, -1,12, 0,43, 1,98, 0,02, -0,92, 0,1, 1,93, -0,93, 0,18, 1,9, 0,01, -0,93, 0,18, 1,9, -1,03, 0,15, 2,02, 0,01, -1,03, 0,15, 2,02, -1,11, 0,29, 2,04, 0,01, -1,11, 0,29, 2,04, -1,15, 0,25, 2,09, 0,01, -0,99, 0,3, 1,9, -1,03, 0,15, 2,02, 0,01, -0,98, 0,33, 1,87, -0,95, 0,44, 1,79, 0,01), (0,429, -0,19, -0,29, 1,38, -1,1, 0,53, 1,92, 0, -0,86, 0,31, 1,78, -1,1, 0,53, 1,92, 0,02, -0,91, 0,19, 1,9, -0,92, 0,27, 1,86, 0,01, -0,92, 0,27, 1,86, -1,02, 0,25, 1,99, 0,01, -1,02, 0,25, 1,99, -1,1, 0,4, 1,99, 0,01, -1,1, 0,4, 1,99, -1,14, 0,37, 2,05, 0,01, -0,97, 0,4, 1,85, -1,02, 0,25, 1,99, 0,01, -0,96, 0,42, 1,83, -0,92, 0,53, 1,73, 0,01), (0,435, -0,2, -0,28, 1,39, -1,08, 0,62, 1,88, 0, -0,84, 0,38, 1,75, -1,08, 0,62, 1,88, 0,02, -0,9, 0,27, 1,88, -0,91, 0,35, 1,83, 0,01, -0,91, 0,35, 1,83, -1,01, 0,34, 1,96, 0,01, -1,01, 0,34, 1,96, -1,08, 0,49, 1,95, 0,01, -1,08, 0,49, 1,95, -1,13, 0,46, 2,01, 0,01, -0,95, 0,47, 1,82, -1,01, 0,34, 1,96, 0,01, -0,94, 0,5, 1,79, -0,9, 0,59, 1,69, 0,01), (0,448, -0,21, -0,26, 1,41, -1,04, 0,7, 1,83, 0, -0,81, 0,45, 1,72, -1,04, 0,7, 1,83, 0,02, -0,88, 0,35, 1,86, -0,88, 0,42, 1,81, 0,01, -0,88, 0,42, 1,81, -0,98, 0,43, 1,93, 0,01, -0,98, 0,43, 1,93, -1,05, 0,58, 1,92, 0,01, -1,05, 0,58, 1,92, -1,09, 0,57, 1,98, 0,01, -0,92, 0,55, 1,78, -0,98, 0,43, 1,93, 0,01, -0,91, 0,57, 1,75, -0,86, 0,66, 1,65, 0,01), (0,46, -0,21, -0,24, 1,43, -0,99, 0,79, 1,78, 0, -0,78, 0,51, 1,68, -0,99, 0,79, 1,78, 0,02, -0,85, 0,43, 1,83, -0,85, 0,5, 1,78, 0,01, -0,85, 0,5, 1,78, -0,95, 0,52, 1,9, 0,01, -0,95, 0,52, 1,9, -1,01, 0,67, 1,87, 0,01, -1,01, 0,67, 1,87, -1,05, 0,66, 1,94, 0,01, -0,88, 0,63, 1,74, -0,95, 0,52, 1,9, 0,01, -0,87, 0,65, 1,71, -0,82, 0,72, 1,6, 0,01), (0,471, -0,21, -0,22, 1,44, -0,94, 0,87, 1,73, 0, -0,74, 0,58, 1,65, -0,94, 0,87, 1,73, 0,02, -0,81, 0,51, 1,8, -0,8, 0,57, 1,75, 0,01, -0,8, 0,57, 1,75, -0,9, 0,61, 1,87, 0,01, -0,9, 0,61, 1,87, -0,95, 0,76, 1,83, 0,01, -0,95, 0,76, 1,83, -1, 0,76, 1,9, 0,01, -0,84, 0,7, 1,7, -0,9, 0,61, 1,87, 0,01, -0,82, 0,72, 1,67, -0,77, 0,78, 1,55, 0,01), (0,479, -0,21, -0,2, 1,46, -0,87, 0,94, 1,68, 0, -0,69, 0,64, 1,62, -0,87, 0,94, 1,68, 0,02, -0,76, 0,59, 1,78, -0,75, 0,65, 1,71, 0,01, -0,75, 0,65, 1,71, -0,85, 0,7, 1,84, 0,01, -0,85, 0,7, 1,84, -0,89, 0,85, 1,79, 0,01, -0,89, 0,85, 1,79, -0,93, 0,85, 1,86, 0,01, -0,78, 0,77, 1,66, -0,85, 0,7, 1,84, 0,01, -0,76, 0,78, 1,63, -0,71, 0,84, 1,5, 0,01), (0,488, -0,2, -0,18, 1,48, -0,8, 1,01, 1,61, 0, -0,64, 0,69, 1,57, -0,8, 1,01, 1,61, 0,02, -0,71, 0,66, 1,74, -0,7, 0,71, 1,67, 0,01, -0,7, 0,71, 1,67, -0,79, 0,78, 1,79, 0,01, -0,79, 0,78, 1,79, -0,83, 0,93, 1,73, 0,01, -0,83, 0,93, 1,73, -0,87, 0,94, 1,8, 0,01, -0,72, 0,83, 1,61, -0,79, 0,78, 1,79, 0,01, -0,71, 0,84, 1,57, -0,66, 0,88, 1,44, 0,01), (0,496, -0,2, -0,16, 1,5, -0,73, 1,07, 1,53, 0, -0,59, 0,74, 1,52, -0,73, 1,07, 1,53, 0,02, -0,66, 0,72, 1,69, -0,65, 0,77, 1,62, 0,01, -0,65, 0,77, 1,62, -0,73, 0,85, 1,73, 0,01, -0,73, 0,85, 1,73, -0,76, 1, 1,66, 0,01, -0,76, 1, 1,66, -0,8, 1,02, 1,73, 0,01, -0,66, 0,89, 1,54, -0,73, 0,85, 1,73, 0,01, -0,65, 0,89, 1,51, -0,6, 0,92, 1,37, 0,01), (0,508, -0,19, -0,14, 1,51, -0,67, 1,11, 1,46, 0, -0,54, 0,78, 1,47, -0,67, 1,11, 1,46, 0,02, -0,6, 0,78, 1,64, -0,59, 0,82, 1,57, 0,01, -0,59, 0,82, 1,57, -0,67, 0,91, 1,68, 0,01, -0,67, 0,91, 1,68, -0,7, 1,05, 1,6, 0,01, -0,7, 1,05, 1,6, -0,73, 1,08, 1,66, 0,01, -0,6, 0,93, 1,49, -0,67, 0,91, 1,68, 0,01, -0,59, 0,93, 1,45, -0,54, 0,94, 1,31, 0,01), (0,525, -0,17, -0,12, 1,52, -0,61, 1,15, 1,4, 0, -0,49, 0,81, 1,43, -0,61, 1,15, 1,4, 0,02, -0,55, 0,82, 1,6, -0,54, 0,86, 1,52, 0,01, -0,54, 0,86, 1,52, -0,61, 0,96, 1,63, 0,01, -0,61, 0,96, 1,63, -0,63, 1,09, 1,54, 0,01, -0,63, 1,09, 1,54, -0,66, 1,13, 1,6, 0,01, -0,55, 0,96, 1,44, -0,61, 0,96, 1,63, 0,01, -0,54, 0,96, 1,4, -0,49, 0,96, 1,26, 0,01), (0,542, -0,15, -0,09, 1,53, -0,54, 1,17, 1,32, 0, -0,44, 0,83, 1,38, -0,54, 1,17, 1,32, 0,02, -0,48, 0,87, 1,55, -0,48, 0,89, 1,47, 0,01, -0,48, 0,89, 1,47, -0,54, 1, 1,57, 0,01, -0,54, 1, 1,57, -0,56, 1,13, 1,47, 0,01, -0,56, 1,13, 1,47, -0,59, 1,17, 1,53, 0,01, -0,49, 0,99, 1,37, -0,54, 1, 1,57, 0,01, -0,48, 0,98, 1,33, -0,45, 0,97, 1,19, 0,01), (0,554, -0,13, -0,07, 1,54, -0,5, 1,19, 1,24, 0, -0,4, 0,85, 1,32, -0,5, 1,19, 1,24, 0,02, -0,43, 0,9, 1,49, -0,43, 0,92, 1,41, 0,01, -0,43, 0,92, 1,41, -0,48, 1,04, 1,5, 0,01, -0,48, 1,04, 1,5, -0,5, 1,16, 1,39, 0,01, -0,5, 1,16, 1,39, -0,53, 1,21, 1,45, 0,01, -0,44, 1,01, 1,31, -0,48, 1,04, 1,5, 0,01, -0,44, 1, 1,27, -0,41, 0,97, 1,13, 0,01), (0,567, -0,1, -0,04, 1,54, -0,45, 1,2, 1,15, 0, -0,35, 0,86, 1,25, -0,45, 1,2, 1,15, 0,02, -0,38, 0,93, 1,42, -0,38, 0,94, 1,33, 0,01, -0,38, 0,94, 1,33, -0,42, 1,07, 1,41, 0,01, -0,42, 1,07, 1,41, -0,45, 1,18, 1,3, 0,01, -0,45, 1,18, 1,3, -0,47, 1,24, 1,35, 0,01, -0,4, 1,02, 1,22, -0,42, 1,07, 1,41, 0,01, -0,39, 1,01, 1,19, -0,38, 0,97, 1,05, 0,01), (0,608, -0,04, -0,01, 1,56, -0,54, 1,15, 1,11, 0, -0,41, 0,84, 1,23, -0,54, 1,15, 1,11, 0,02, -0,42, 0,92, 1,4, -0,43, 0,92, 1,31, 0,01, -0,43, 0,92, 1,31, -0,47, 1,06, 1,38, 0,01, -0,47, 1,06, 1,38, -0,52, 1,15, 1,26, 0,01, -0,52, 1,15, 1,26, -0,54, 1,21, 1,31, 0,01, -0,47, 0,98, 1,2, -0,47, 1,06, 1,38, 0,01, -0,47, 0,97, 1,16, -0,47, 0,92, 1,02, 0,01), (0,621, -0,01, 0, 1,57, -0,63, 1,11, 1,14, 0, -0,46, 0,81, 1,26, -0,63, 1,11, 1,14, 0,02, -0,46, 0,89, 1,42, -0,48, 0,89, 1,34, 0,01, -0,48, 0,89, 1,34, -0,53, 1,03, 1,41, 0,01, -0,53, 1,03, 1,41, -0,6, 1,12, 1,29, 0,01, -0,6, 1,12, 1,29, -0,61, 1,17, 1,35, 0,01, -0,53, 0,95, 1,23, -0,53, 1,03, 1,41, 0,01, -0,53, 0,94, 1,19, -0,54, 0,88, 1,05, 0,01), (0,635, 0,04, 0,01, 1,58, -0,71, 1,06, 1,21, 0, -0,51, 0,78, 1,31, -0,71, 1,06, 1,21, 0,02, -0,5, 0,86, 1,47, -0,53, 0,86, 1,39, 0,01, -0,53, 0,86, 1,39, -0,58, 0,99, 1,47, 0,01, -0,58, 0,99, 1,47, -0,67, 1,07, 1,36, 0,01, -0,67, 1,07, 1,36, -0,68, 1,13, 1,41, 0,01, -0,6, 0,91, 1,29, -0,58, 0,99, 1,47, 0,01, -0,6, 0,89, 1,25, -0,62, 0,84, 1,12, 0,01), (0,642, 0,08, 0,01, 1,59, -0,75, 1,03, 1,3, 0, -0,53, 0,76, 1,38, -0,75, 1,03, 1,3, 0,02, -0,51, 0,84, 1,54, -0,55, 0,84, 1,46, 0,01, -0,55, 0,84, 1,46, -0,59, 0,96, 1,54, 0,01, -0,59, 0,96, 1,54, -0,7, 1,04, 1,44, 0,01, -0,7, 1,04, 1,44, -0,71, 1,1, 1,5, 0,01, -0,62, 0,89, 1,36, -0,59, 0,96, 1,54, 0,01, -0,63, 0,87, 1,32, -0,65, 0,82, 1,19, 0,01), (0,65, 0,12, 0,02, 1,59, -0,79, 0,99, 1,42, 0, -0,54, 0,73, 1,46, -0,79, 0,99, 1,42, 0,02, -0,51, 0,81, 1,62, -0,55, 0,8, 1,55, 0,01, -0,55, 0,8, 1,55, -0,6, 0,93, 1,64, 0,01, -0,6, 0,93, 1,64, -0,72, 1, 1,55, 0,01, -0,72, 1, 1,55, -0,72, 1,06, 1,61, 0,01, -0,65, 0,85, 1,46, -0,6, 0,93, 1,64, 0,01, -0,66, 0,84, 1,43, -0,69, 0,78, 1,3, 0,01), (0,658, 0,17, 0,02, 1,58, -0,8, 0,95, 1,54, 0, -0,54, 0,7, 1,55, -0,8, 0,95, 1,54, 0,02, -0,5, 0,78, 1,71, -0,55, 0,77, 1,64, 0,01, -0,55, 0,77, 1,64, -0,59, 0,89, 1,74, 0,01, -0,59, 0,89, 1,74, -0,72, 0,96, 1,66, 0,01, -0,72, 0,96, 1,66, -0,72, 1,01, 1,72, 0,01, -0,65, 0,82, 1,56, -0,59, 0,89, 1,74, 0,01, -0,66, 0,8, 1,53, -0,71, 0,75, 1,4, 0,01), (0,667, 0,22, 0,03, 1,58, -0,8, 0,9, 1,66, 0, -0,52, 0,67, 1,64, -0,8, 0,9, 1,66, 0,02, -0,47, 0,75, 1,79, -0,52, 0,74, 1,72, 0,01, -0,52, 0,74, 1,72, -0,56, 0,86, 1,83, 0,01, -0,56, 0,86, 1,83, -0,7, 0,92, 1,77, 0,01, -0,7, 0,92, 1,77, -0,7, 0,97, 1,83, 0,01, -0,64, 0,78, 1,66, -0,56, 0,86, 1,83, 0,01, -0,65, 0,77, 1,63, -0,71, 0,71, 1,51, 0,01), (0,677, 0,25, 0,03, 1,57, -0,77, 0,87, 1,77, 0, -0,49, 0,64, 1,72, -0,77, 0,87, 1,77, 0,02, -0,42, 0,72, 1,87, -0,49, 0,72, 1,81, 0,01, -0,49, 0,72, 1,81, -0,51, 0,83, 1,92, 0,01, -0,51, 0,83, 1,92, -0,66, 0,89, 1,88, 0,01, -0,66, 0,89, 1,88, -0,66, 0,94, 1,94, 0,01, -0,61, 0,75, 1,76, -0,51, 0,83, 1,92, 0,01, -0,63, 0,74, 1,73, -0,69, 0,68, 1,61, 0,01), (0,688, 0,29, 0,03, 1,56, -0,73, 0,84, 1,89, 0, -0,45, 0,62, 1,8, -0,73, 0,84, 1,89, 0,02, -0,37, 0,69, 1,94, -0,44, 0,69, 1,89, 0,01, -0,44, 0,69, 1,89, -0,46, 0,8, 2,01, 0,01, -0,46, 0,8, 2,01, -0,61, 0,85, 1,98, 0,01, -0,61, 0,85, 1,98, -0,6, 0,9, 2,04, 0,01, -0,57, 0,72, 1,85, -0,46, 0,8, 2,01, 0,01, -0,59, 0,71, 1,82, -0,66, 0,66, 1,71, 0,01), (0,698, 0,33, 0,03, 1,55, -0,67, 0,8, 1,99, 0, -0,4, 0,59, 1,87, -0,67, 0,8, 1,99, 0,02, -0,31, 0,67, 2,01, -0,38, 0,66, 1,96, 0,01, -0,38, 0,66, 1,96, -0,39, 0,76, 2,09, 0,01, -0,39, 0,76, 2,09, -0,55, 0,82, 2,08, 0,01, -0,55, 0,82, 2,08, -0,53, 0,86, 2,14, 0,01, -0,51, 0,69, 1,94, -0,39, 0,76, 2,09, 0,01, -0,53, 0,68, 1,91, -0,62, 0,63, 1,81, 0,01), (0,704, 0,37, 0,02, 1,54, -0,58, 0,76, 2,12, 0, -0,33, 0,56, 1,96, -0,58, 0,76, 2,12, 0,02, -0,22, 0,63, 2,09, -0,3, 0,62, 2,05, 0,01, -0,3, 0,62, 2,05, -0,3, 0,72, 2,18, 0,01, -0,3, 0,72, 2,18, -0,45, 0,77, 2,19, 0,01, -0,45, 0,77, 2,19, -0,43, 0,82, 2,25, 0,01, -0,43, 0,66, 2,05, -0,3, 0,72, 2,18, 0,01, -0,46, 0,64, 2,02, -0,55, 0,6, 1,92, 0,01), (0,708, 0,4, 0,02, 1,52, -0,5, 0,72, 2,22, 0, -0,26, 0,53, 2,03, -0,5, 0,72, 2,22, 0,02, -0,14, 0,59, 2,15, -0,22, 0,59, 2,12, 0,01, -0,22, 0,59, 2,12, -0,21, 0,68, 2,25, 0,01, -0,21, 0,68, 2,25, -0,36, 0,73, 2,28, 0,01, -0,36, 0,73, 2,28, -0,34, 0,77, 2,34, 0,01, -0,35, 0,62, 2,13, -0,21, 0,68, 2,25, 0,01, -0,38, 0,61, 2,1, -0,49, 0,57, 2,01, 0,01), (0,713, 0,43, 0,01, 1,5, -0,41, 0,68, 2,31, 0, -0,18, 0,5, 2,09, -0,41, 0,68, 2,31, 0,02, -0,05, 0,56, 2,21, -0,14, 0,55, 2,18, 0,01, -0,14, 0,55, 2,18, -0,11, 0,64, 2,31, 0,01, -0,11, 0,64, 2,31, -0,27, 0,69, 2,35, 0,01, -0,27, 0,69, 2,35, -0,23, 0,73, 2,42, 0,01, -0,27, 0,59, 2,2, -0,11, 0,64, 2,31, 0,01, -0,3, 0,58, 2,18, -0,41, 0,54, 2,09, 0,01), (0,717, 0,47, 0,01, 1,48, -0,3, 0,64, 2,38, 0, -0,1, 0,47, 2,14, -0,3, 0,64, 2,38, 0,02, 0,04, 0,52, 2,25, -0,05, 0,52, 2,23, 0,01, -0,05, 0,52, 2,23, -0,01, 0,6, 2,37, 0,01, -0,01, 0,6, 2,37, -0,16, 0,65, 2,42, 0,01, -0,16, 0,65, 2,42, -0,12, 0,68, 2,48, 0,01, -0,17, 0,55, 2,26, -0,01, 0,6, 2,37, 0,01, -0,21, 0,54, 2,24, -0,32, 0,5, 2,17, 0,01), (0,721, 0,5, 0,01, 1,46, -0,19, 0,59, 2,45, 0, 0, 0,43, 2,19, -0,19, 0,59, 2,45, 0,02, 0,14, 0,48, 2,28, 0,05, 0,48, 2,27, 0,01, 0,05, 0,48, 2,27, 0,1, 0,56, 2,41, 0,01, 0,1, 0,56, 2,41, -0,04, 0,6, 2,48, 0,01, -0,04, 0,6, 2,48, 0, 0,63, 2,54, 0,01, -0,07, 0,51, 2,32, 0,1, 0,56, 2,41, 0,01, -0,11, 0,5, 2,3, -0,23, 0,46, 2,23, 0,01), (0,725, 0,53, 0, 1,44, -0,07, 0,54, 2,51, 0, 0,09, 0,4, 2,22, -0,07, 0,54, 2,51, 0,02, 0,24, 0,45, 2,3, 0,16, 0,44, 2,3, 0,01, 0,16, 0,44, 2,3, 0,22, 0,51, 2,44, 0,01, 0,22, 0,51, 2,44, 0,08, 0,55, 2,52, 0,01, 0,08, 0,55, 2,52, 0,13, 0,58, 2,58, 0,01, 0,04, 0,47, 2,36, 0,22, 0,51, 2,44, 0,01, 0, 0,46, 2,34, -0,13, 0,43, 2,29, 0,01), (0,729, 0,56, 0, 1,41, 0,06, 0,5, 2,55, 0, 0,19, 0,36, 2,25, 0,06, 0,5, 2,55, 0,02, 0,35, 0,41, 2,32, 0,27, 0,41, 2,32, 0,01, 0,27, 0,41, 2,32, 0,34, 0,47, 2,45, 0,01, 0,34, 0,47, 2,45, 0,21, 0,51, 2,55, 0,01, 0,21, 0,51, 2,55, 0,26, 0,54, 2,6, 0,01, 0,15, 0,43, 2,39, 0,34, 0,47, 2,45, 0,01, 0,11, 0,42, 2,38, -0,02, 0,39, 2,33, 0,01), (0,733, 0,61, -0,03, 1,38, 0,22, 0,42, 2,57, 0, 0,32, 0,3, 2,25, 0,22, 0,42, 2,57, 0,02, 0,49, 0,34, 2,31, 0,4, 0,34, 2,32, 0,01, 0,4, 0,34, 2,32, 0,48, 0,4, 2,45, 0,01, 0,48, 0,4, 2,45, 0,37, 0,43, 2,56, 0,01, 0,37, 0,43, 2,56, 0,42, 0,46, 2,61, 0,01, 0,29, 0,36, 2,4, 0,48, 0,4, 2,45, 0,01, 0,26, 0,35, 2,39, 0,12, 0,32, 2,36, 0,01), (0,74, 0,61, -0,01, 1,36, 0,31, 0,42, 2,6, 0, 0,39, 0,3, 2,26, 0,31, 0,42, 2,6, 0,02, 0,56, 0,34, 2,31, 0,48, 0,34, 2,33, 0,01, 0,48, 0,34, 2,33, 0,57, 0,4, 2,45, 0,01, 0,57, 0,4, 2,45, 0,46, 0,43, 2,57, 0,01, 0,46, 0,43, 2,57, 0,52, 0,45, 2,61, 0,01, 0,37, 0,36, 2,42, 0,57, 0,4, 2,45, 0,01, 0,34, 0,35, 2,41, 0,19, 0,32, 2,38, 0,01), (0,746, 0,63, -0,01, 1,33, 0,43, 0,39, 2,6, 0, 0,49, 0,28, 2,26, 0,43, 0,39, 2,6, 0,02, 0,66, 0,31, 2,29, 0,58, 0,31, 2,32, 0,01, 0,58, 0,31, 2,32, 0,68, 0,36, 2,43, 0,01, 0,68, 0,36, 2,43, 0,58, 0,39, 2,56, 0,01, 0,58, 0,39, 2,56, 0,64, 0,41, 2,6, 0,01, 0,48, 0,33, 2,41, 0,68, 0,36, 2,43, 0,01, 0,44, 0,32, 2,41, 0,3, 0,3, 2,39, 0,01), (0,752, 0,65, -0,01, 1,3, 0,56, 0,35, 2,59, 0, 0,58, 0,26, 2,24, 0,56, 0,35, 2,59, 0,02, 0,76, 0,29, 2,27, 0,68, 0,28, 2,3, 0,01, 0,68, 0,28, 2,3, 0,79, 0,33, 2,41, 0,01, 0,79, 0,33, 2,41, 0,7, 0,36, 2,54, 0,01, 0,7, 0,36, 2,54, 0,77, 0,38, 2,58, 0,01, 0,59, 0,3, 2,4, 0,79, 0,33, 2,41, 0,01, 0,55, 0,3, 2,4, 0,41, 0,28, 2,4, 0,01), (0,758, 0,67, -0,01, 1,27, 0,68, 0,32, 2,57, 0, 0,68, 0,23, 2,22, 0,68, 0,32, 2,57, 0,02, 0,85, 0,26, 2,23, 0,78, 0,26, 2,27, 0,01, 0,78, 0,26, 2,27, 0,9, 0,3, 2,37, 0,01, 0,9, 0,3, 2,37, 0,82, 0,33, 2,51, 0,01, 0,82, 0,33, 2,51, 0,89, 0,35, 2,54, 0,01, 0,7, 0,28, 2,38, 0,9, 0,3, 2,37, 0,01, 0,66, 0,27, 2,38, 0,51, 0,25, 2,39, 0,01), (0,765, 0,68, -0,02, 1,24, 0,8, 0,29, 2,54, 0, 0,77, 0,21, 2,19, 0,8, 0,29, 2,54, 0,02, 0,95, 0,23, 2,19, 0,87, 0,23, 2,23, 0,01, 0,87, 0,23, 2,23, 1, 0,27, 2,32, 0,01, 1, 0,27, 2,32, 0,94, 0,3, 2,47, 0,01, 0,94, 0,3, 2,47, 1,01, 0,31, 2,5, 0,01, 0,81, 0,25, 2,35, 1, 0,27, 2,32, 0,01, 0,77, 0,24, 2,35, 0,62, 0,23, 2,37, 0,01), (0,769, 0,7, -0,02, 1,21, 0,93, 0,27, 2,5, 0, 0,87, 0,19, 2,15, 0,93, 0,27, 2,5, 0,02, 1,04, 0,21, 2,14, 0,97, 0,21, 2,19, 0,01, 0,97, 0,21, 2,19, 1,11, 0,25, 2,27, 0,01, 1,11, 0,25, 2,27, 1,06, 0,27, 2,42, 0,01, 1,06, 0,27, 2,42, 1,13, 0,28, 2,44, 0,01, 0,91, 0,23, 2,31, 1,11, 0,25, 2,27, 0,01, 0,87, 0,22, 2,31, 0,73, 0,21, 2,34, 0,01), (0,773, 0,71, -0,02, 1,17, 1,09, 0,23, 2,43, 0, 0,99, 0,17, 2,09, 1,09, 0,23, 2,43, 0,02, 1,17, 0,19, 2,05, 1,1, 0,19, 2,11, 0,01, 1,1, 0,19, 2,11, 1,24, 0,22, 2,18, 0,01, 1,24, 0,22, 2,18, 1,21, 0,24, 2,34, 0,01, 1,21, 0,24, 2,34, 1,29, 0,25, 2,35, 0,01, 1,06, 0,2, 2,24, 1,24, 0,22, 2,18, 0,01, 1,02, 0,19, 2,25, 0,88, 0,18, 2,29, 0,01), (0,777, 0,72, -0,02, 1,13, 1,25, 0,2, 2,34, 0, 1,11, 0,14, 2,02, 1,25, 0,2, 2,34, 0,02, 1,28, 0,16, 1,96, 1,22, 0,16, 2,02, 0,01, 1,22, 0,16, 2,02, 1,37, 0,19, 2,07, 0,01, 1,37, 0,19, 2,07, 1,35, 0,21, 2,24, 0,01, 1,35, 0,21, 2,24, 1,43, 0,22, 2,24, 0,01, 1,19, 0,17, 2,15, 1,37, 0,19, 2,07, 0,01, 1,15, 0,17, 2,17, 1,02, 0,15, 2,23, 0,01), (0,781, 0,73, -0,02, 1,09, 1,39, 0,17, 2,24, 0, 1,22, 0,12, 1,93, 1,39, 0,17, 2,24, 0,02, 1,38, 0,14, 1,85, 1,33, 0,14, 1,92, 0,01, 1,33, 0,14, 1,92, 1,48, 0,16, 1,95, 0,01, 1,48, 0,16, 1,95, 1,49, 0,18, 2,12, 0,01, 1,49, 0,18, 2,12, 1,56, 0,19, 2,11, 0,01, 1,31, 0,15, 2,06, 1,48, 0,16, 1,95, 0,01, 1,28, 0,14, 2,08, 1,15, 0,13, 2,15, 0,01), (0,785, 0,74, -0,02, 1,04, 1,53, 0,15, 2,12, 0, 1,31, 0,1, 1,83, 1,53, 0,15, 2,12, 0,02, 1,47, 0,12, 1,74, 1,43, 0,12, 1,81, 0,01, 1,43, 0,12, 1,81, 1,58, 0,14, 1,83, 0,01, 1,58, 0,14, 1,83, 1,61, 0,15, 1,99, 0,01, 1,61, 0,15, 1,99, 1,68, 0,16, 1,98, 0,01, 1,42, 0,12, 1,95, 1,58, 0,14, 1,83, 0,01, 1,39, 0,12, 1,97, 1,28, 0,11, 2,06, 0,01), (0,788, 0,74, -0,03, 1,02, 1,59, 0,14, 2,05, 0, 1,36, 0,09, 1,78, 1,59, 0,14, 2,05, 0,02, 1,51, 0,11, 1,67, 1,47, 0,11, 1,75, 0,01, 1,47, 0,11, 1,75, 1,63, 0,13, 1,76, 0,01, 1,63, 0,13, 1,76, 1,66, 0,14, 1,92, 0,01, 1,66, 0,14, 1,92, 1,74, 0,15, 1,9, 0,01, 1,48, 0,11, 1,89, 1,63, 0,13, 1,76, 0,01, 1,45, 0,11, 1,91, 1,33, 0,1, 2,01, 0,01), (0,792, 0,74, -0,03, 0,98, 1,7, 0,11, 1,91, 0, 1,44, 0,07, 1,66, 1,7, 0,11, 1,91, 0,02, 1,58, 0,09, 1,55, 1,55, 0,08, 1,63, 0,01, 1,55, 0,08, 1,63, 1,71, 0,1, 1,62, 0,01, 1,71, 0,1, 1,62, 1,76, 0,11, 1,78, 0,01, 1,76, 0,11, 1,78, 1,83, 0,12, 1,75, 0,01, 1,57, 0,09, 1,76, 1,71, 0,1, 1,62, 0,01, 1,54, 0,09, 1,79, 1,44, 0,08, 1,9, 0,01), (0,796, 0,74, -0,03, 0,94, 1,79, 0,08, 1,77, 0, 1,51, 0,05, 1,55, 1,79, 0,08, 1,77, 0,02, 1,63, 0,06, 1,42, 1,61, 0,06, 1,5, 0,01, 1,61, 0,06, 1,5, 1,77, 0,08, 1,47, 0,01, 1,77, 0,08, 1,47, 1,84, 0,09, 1,63, 0,01, 1,84, 0,09, 1,63, 1,91, 0,09, 1,59, 0,01, 1,65, 0,07, 1,63, 1,77, 0,08, 1,47, 0,01, 1,62, 0,07, 1,66, 1,53, 0,06, 1,78, 0,01), (0,8, 0,74, -0,03, 0,91, 1,87, 0,06, 1,62, 0, 1,57, 0,03, 1,43, 1,87, 0,06, 1,62, 0,02, 1,68, 0,04, 1,28, 1,67, 0,04, 1,37, 0,01, 1,67, 0,04, 1,37, 1,82, 0,05, 1,33, 0,01, 1,82, 0,05, 1,33, 1,9, 0,06, 1,47, 0,01, 1,9, 0,06, 1,47, 1,97, 0,06, 1,43, 0,01, 1,71, 0,04, 1,49, 1,82, 0,05, 1,33, 0,01, 1,69, 0,04, 1,53, 1,62, 0,04, 1,65, 0,01), (0,806, 0,74, -0,04, 0,88, 1,91, 0,05, 1,53, 0, 1,6, 0,03, 1,35, 1,91, 0,05, 1,53, 0,02, 1,7, 0,03, 1,21, 1,69, 0,03, 1,29, 0,01, 1,69, 0,03, 1,29, 1,84, 0,04, 1,24, 0,01, 1,84, 0,04, 1,24, 1,93, 0,05, 1,38, 0,01, 1,93, 0,05, 1,38, 2, 0,06, 1,33, 0,01, 1,75, 0,04, 1,41, 1,84, 0,04, 1,24, 0,01, 1,73, 0,04, 1,45, 1,66, 0,03, 1,58, 0,01), (0,815, 0,74, -0,04, 0,86, 1,96, 0,04, 1,41, 0, 1,63, 0,02, 1,26, 1,96, 0,04, 1,41, 0,02, 1,72, 0,03, 1,1, 1,72, 0,03, 1,19, 0,01, 1,72, 0,03, 1,19, 1,86, 0,04, 1,12, 0,01, 1,86, 0,04, 1,12, 1,96, 0,04, 1,26, 0,01, 1,96, 0,04, 1,26, 2,02, 0,05, 1,21, 0,01, 1,78, 0,03, 1,31, 1,86, 0,04, 1,12, 0,01, 1,77, 0,03, 1,34, 1,71, 0,02, 1,48, 0,01), (0,821, 0,73, -0,04, 0,84, 1,98, 0,04, 1,31, 0, 1,65, 0,02, 1,18, 1,98, 0,04, 1,31, 0,02, 1,73, 0,03, 1,02, 1,73, 0,02, 1,11, 0,01, 1,73, 0,02, 1,11, 1,88, 0,04, 1,04, 0,01, 1,88, 0,04, 1,04, 1,98, 0,04, 1,16, 0,01, 1,98, 0,04, 1,16, 2,04, 0,05, 1,11, 0,01, 1,8, 0,03, 1,22, 1,88, 0,04, 1,04, 0,01, 1,79, 0,03, 1,26, 1,74, 0,02, 1,4, 0,01), (0,827, 0,73, -0,04, 0,82, 2,01, 0,03, 1,22, 0, 1,66, 0,01, 1,11, 2,01, 0,03, 1,22, 0,02, 1,73, 0,02, 0,94, 1,74, 0,02, 1,03, 0,01, 1,74, 0,02, 1,03, 1,88, 0,03, 0,95, 0,01, 1,88, 0,03, 0,95, 2, 0,04, 1,07, 0,01, 2, 0,04, 1,07, 2,05, 0,04, 1,01, 0,01, 1,82, 0,02, 1,14, 1,88, 0,03, 0,95, 0,01, 1,81, 0,02, 1,18, 1,77, 0,01, 1,32, 0,01), (0,835, 0,72, -0,04, 0,79, 2,03, 0,03, 1,07, 0, 1,68, 0,01, 1, 2,03, 0,03, 1,07, 0,02, 1,74, 0,02, 0,82, 1,75, 0,02, 0,91, 0,01, 1,75, 0,02, 0,91, 1,88, 0,03, 0,82, 0,01, 1,88, 0,03, 0,82, 2,01, 0,03, 0,92, 0,01, 2,01, 0,03, 0,92, 2,06, 0,04, 0,86, 0,01, 1,84, 0,02, 1,01, 1,88, 0,03, 0,82, 0,01, 1,83, 0,02, 1,05, 1,8, 0,01, 1,19, 0,01), (0,84, 0,72, -0,07, 0,74, 2,05, 0, 0,94, 0, 1,69, -0,02, 0,89, 2,05, 0, 0,94, 0,02, 1,74, -0,01, 0,71, 1,76, -0,01, 0,79, 0,01, 1,76, -0,01, 0,79, 1,88, 0, 0,69, 0,01, 1,88, 0, 0,69, 2,01, 0, 0,79, 0,01, 2,01, 0, 0,79, 2,06, 0,01, 0,73, 0,01, 1,85, -0,01, 0,89, 1,88, 0, 0,69, 0,01, 1,85, -0,01, 0,93, 1,83, -0,02, 1,07, 0,01), (0,844, 0,72, -0,07, 0,72, 2,05, 0, 0,83, 0, 1,69, -0,02, 0,8, 2,05, 0, 0,83, 0,02, 1,73, -0,01, 0,63, 1,76, -0,01, 0,71, 0,01, 1,76, -0,01, 0,71, 1,87, 0, 0,6, 0,01, 1,87, 0, 0,6, 2,01, 0, 0,69, 0,01, 2,01, 0, 0,69, 2,05, 0,01, 0,62, 0,01, 1,86, -0,01, 0,8, 1,87, 0, 0,6, 0,01, 1,85, -0,01, 0,84, 1,84, -0,02, 0,98, 0,01), (0,848, 0,71, -0,07, 0,7, 2,05, 0, 0,73, 0, 1,69, -0,02, 0,72, 2,05, 0, 0,73, 0,02, 1,71, -0,01, 0,54, 1,75, -0,01, 0,62, 0,01, 1,75, -0,01, 0,62, 1,86, 0, 0,51, 0,01, 1,86, 0, 0,51, 2, 0, 0,59, 0,01, 2, 0, 0,59, 2,04, 0,01, 0,52, 0,01, 1,85, -0,01, 0,7, 1,86, 0, 0,51, 0,01, 1,85, -0,01, 0,74, 1,85, -0,02, 0,89, 0,01), (0,852, 0,71, -0,07, 0,69, 2,04, 0, 0,62, 0, 1,69, -0,02, 0,64, 2,04, 0, 0,62, 0,02, 1,69, -0,01, 0,46, 1,73, -0,01, 0,54, 0,01, 1,73, -0,01, 0,54, 1,84, 0, 0,41, 0,01, 1,84, 0, 0,41, 1,98, 0, 0,49, 0,01, 1,98, 0, 0,49, 2,02, 0,01, 0,42, 0,01, 1,85, -0,01, 0,61, 1,84, 0, 0,41, 0,01, 1,85, -0,01, 0,65, 1,86, -0,02, 0,8, 0,01), (0,856, 0,7, -0,07, 0,67, 2,03, 0, 0,52, 0, 1,67, -0,02, 0,56, 2,03, 0, 0,52, 0,02, 1,67, -0,01, 0,38, 1,72, -0,01, 0,46, 0,01, 1,72, -0,01, 0,46, 1,81, 0, 0,33, 0,01, 1,81, 0, 0,33, 1,96, 0, 0,39, 0,01, 1,96, 0, 0,39, 1,99, 0,01, 0,32, 0,01, 1,83, -0,01, 0,52, 1,81, 0, 0,33, 0,01, 1,84, -0,01, 0,56, 1,85, -0,02, 0,71, 0,01), (0,86, 0,7, -0,07, 0,66, 2,01, 0, 0,42, 0, 1,66, -0,02, 0,48, 2,01, 0, 0,42, 0,02, 1,65, -0,01, 0,3, 1,7, -0,01, 0,38, 0,01, 1,7, -0,01, 0,38, 1,78, 0, 0,24, 0,01, 1,78, 0, 0,24, 1,94, 0, 0,29, 0,01, 1,94, 0, 0,29, 1,96, 0,01, 0,22, 0,01, 1,82, -0,01, 0,44, 1,78, 0, 0,24, 0,01, 1,82, -0,01, 0,48, 1,85, -0,02, 0,62, 0,01), (0,865, 0,69, -0,08, 0,64, 1,99, 0, 0,32, 0, 1,64, -0,02, 0,41, 1,99, 0, 0,32, 0,02, 1,61, -0,01, 0,23, 1,67, -0,01, 0,3, 0,01, 1,67, -0,01, 0,3, 1,75, 0, 0,16, 0,01, 1,75, 0, 0,16, 1,9, 0, 0,2, 0,01, 1,9, 0, 0,2, 1,92, 0,01, 0,12, 0,01, 1,79, -0,01, 0,35, 1,75, 0, 0,16, 0,01, 1,8, -0,01, 0,39, 1,84, -0,02, 0,53, 0,01), (0,875, 0,69, -0,08, 0,62, 1,96, -0,02, 0,22, 0, 1,62, -0,03, 0,33, 1,96, -0,02, 0,22, 0,02, 1,58, -0,03, 0,15, 1,64, -0,03, 0,21, 0,01, 1,64, -0,03, 0,21, 1,71, -0,02, 0,07, 0,01, 1,71, -0,02, 0,07, 1,87, -0,01, 0,1, 0,01, 1,87, -0,01, 0,1, 1,88, -0,01, 0,02, 0,01, 1,77, -0,03, 0,26, 1,71, -0,02, 0,07, 0,01, 1,78, -0,03, 0,3, 1,82, -0,03, 0,43, 0,01), (0,89, 0,69, -0,09, 0,61, 1,93, -0,05, 0,12, 0, 1,6, -0,06, 0,25, 1,93, -0,05, 0,12, 0,02, 1,55, -0,05, 0,07, 1,61, -0,05, 0,14, 0,01, 1,61, -0,05, 0,14, 1,67, -0,05, -0,02, 0,01, 1,67, -0,05, -0,02, 1,83, -0,04, 0,01, 0,01, 1,83, -0,04, 0,01, 1,84, -0,04, -0,07, 0,01, 1,74, -0,05, 0,17, 1,67, -0,05, -0,02, 0,01, 1,76, -0,05, 0,21, 1,81, -0,05, 0,34, 0,01), (0,908, 0,69, -0,09, 0,58, 1,91, -0,08, 0,03, 0, 1,58, -0,08, 0,18, 1,91, -0,08, 0,03, 0,02, 1,52, -0,08, 0,01, 1,59, -0,08, 0,06, 0,01, 1,59, -0,08, 0,06, 1,64, -0,08, -0,09, 0,01, 1,64, -0,08, -0,09, 1,8, -0,08, -0,08, 0,01, 1,8, -0,08, -0,08, 1,81, -0,08, -0,15, 0,01, 1,72, -0,08, 0,09, 1,64, -0,08, -0,09, 0,01, 1,74, -0,08, 0,13, 1,8, -0,08, 0,26, 0,01), (0,958, 0,72, -0,11, 0,56, 1,97, -0,15, 0,08, 0, 1,63, -0,14, 0,21, 1,97, -0,15, 0,08, 0,02, 1,58, -0,13, 0,03, 1,65, -0,14, 0,09, 0,01, 1,65, -0,14, 0,09, 1,7, -0,13, -0,06, 0,01, 1,7, -0,13, -0,06, 1,87, -0,14, -0,03, 0,01, 1,87, -0,14, -0,03, 1,88, -0,14, -0,11, 0,01, 1,78, -0,14, 0,13, 1,7, -0,13, -0,06, 0,01, 1,79, -0,14, 0,17, 1,84, -0,15, 0,3, 0,01), (0,971, 0,73, -0,11, 0,56, 2,01, -0,16, 0,17, 0, 1,66, -0,15, 0,28, 2,01, -0,16, 0,17, 0,02, 1,63, -0,14, 0,1, 1,69, -0,14, 0,17, 0,01, 1,69, -0,14, 0,17, 1,76, -0,14, 0,02, 0,01, 1,76, -0,14, 0,02, 1,92, -0,15, 0,06, 0,01, 1,92, -0,15, 0,06, 1,93, -0,15, -0,02, 0,01, 1,81, -0,15, 0,21, 1,76, -0,14, 0,02, 0,01, 1,82, -0,15, 0,25, 1,87, -0,16, 0,39, 0,01), (0,977, 0,73, -0,11, 0,57, 2,04, -0,16, 0,27, 0, 1,69, -0,15, 0,35, 2,04, -0,16, 0,27, 0,02, 1,67, -0,14, 0,17, 1,72, -0,14, 0,24, 0,01, 1,72, -0,14, 0,24, 1,8, -0,14, 0,1, 0,01, 1,8, -0,14, 0,1, 1,96, -0,15, 0,15, 0,01, 1,96, -0,15, 0,15, 1,97, -0,15, 0,07, 0,01, 1,84, -0,15, 0,3, 1,8, -0,14, 0,1, 0,01, 1,85, -0,16, 0,34, 1,88, -0,17, 0,48, 0,01), (0,983, 0,74, -0,11, 0,58, 2,06, -0,17, 0,37, 0, 1,71, -0,16, 0,43, 2,06, -0,17, 0,37, 0,02, 1,7, -0,14, 0,25, 1,75, -0,15, 0,32, 0,01, 1,75, -0,15, 0,32, 1,83, -0,14, 0,19, 0,01, 1,83, -0,14, 0,19, 1,99, -0,16, 0,24, 0,01, 1,99, -0,16, 0,24, 2,01, -0,15, 0,17, 0,01, 1,87, -0,16, 0,38, 1,83, -0,14, 0,19, 0,01, 1,87, -0,17, 0,42, 1,89, -0,18, 0,57, 0,01), (0,99, 0,75, -0,11, 0,6, 2,08, -0,19, 0,48, 0, 1,72, -0,17, 0,51, 2,08, -0,19, 0,48, 0,02, 1,73, -0,15, 0,33, 1,77, -0,16, 0,41, 0,01, 1,77, -0,16, 0,41, 1,87, -0,15, 0,28, 0,01, 1,87, -0,15, 0,28, 2,02, -0,17, 0,34, 0,01, 2,02, -0,17, 0,34, 2,05, -0,16, 0,27, 0,01, 1,88, -0,17, 0,48, 1,87, -0,15, 0,28, 0,01, 1,89, -0,18, 0,52, 1,9, -0,19, 0,66, 0,01), (0,996, 0,76, -0,12, 0,61, 2,1, -0,2, 0,59, 0, 1,74, -0,18, 0,59, 2,1, -0,2, 0,59, 0,02, 1,75, -0,16, 0,41, 1,79, -0,17, 0,49, 0,01, 1,79, -0,17, 0,49, 1,9, -0,16, 0,37, 0,01, 1,9, -0,16, 0,37, 2,04, -0,18, 0,45, 0,01, 2,04, -0,18, 0,45, 2,08, -0,17, 0,38, 0,01, 1,9, -0,19, 0,57, 1,9, -0,16, 0,37, 0,01, 1,9, -0,19, 0,61, 1,9, -0,21, 0,75, 0,01), (1, 0,77, -0,09, 0,65, 2,1, -0,19, 0,69, 0, 1,74, -0,16, 0,68, 2,1, -0,19, 0,69, 0,02, 1,77, -0,14, 0,51, 1,8, -0,16, 0,59, 0,01, 1,8, -0,16, 0,59, 1,91, -0,15, 0,47, 0,01, 1,91, -0,15, 0,47, 2,05, -0,17, 0,55, 0,01, 2,05, -0,17, 0,55, 2,09, -0,16, 0,49, 0,01, 1,9, -0,17, 0,67, 1,91, -0,15, 0,47, 0,01, 1,9, -0,18, 0,71, 1,9, -0,2, 0,85, 0,01), (1,01, 0,77, -0,09, 0,67, 2,1, -0,18, 0,81, 0, 1,74, -0,16, 0,77, 2,1, -0,18, 0,81, 0,02, 1,78, -0,14, 0,59, 1,81, -0,15, 0,68, 0,01, 1,81, -0,15, 0,68, 1,93, -0,14, 0,57, 0,01, 1,93, -0,14, 0,57, 2,06, -0,16, 0,66, 0,01, 2,06, -0,16, 0,66, 2,11, -0,15, 0,6, 0,01, 1,91, -0,17, 0,77, 1,93, -0,14, 0,57, 0,01, 1,9, -0,17, 0,81, 1,89, -0,2, 0,95, 0,01), (1,021, 0,78, -0,09, 0,69, 2,09, -0,18, 0,92, 0, 1,74, -0,16, 0,86, 2,09, -0,18, 0,92, 0,02, 1,79, -0,13, 0,69, 1,81, -0,15, 0,77, 0,01, 1,81, -0,15, 0,77, 1,94, -0,13, 0,67, 0,01, 1,94, -0,13, 0,67, 2,07, -0,16, 0,77, 0,01, 2,07, -0,16, 0,77, 2,11, -0,15, 0,71, 0,01, 1,9, -0,17, 0,87, 1,94, -0,13, 0,67, 0,01, 1,9, -0,17, 0,9, 1,87, -0,19, 1,05, 0,01), (1,031, 0,78, -0,09, 0,71, 2,08, -0,18, 1,03, 0, 1,73, -0,16, 0,95, 2,08, -0,18, 1,03, 0,02, 1,79, -0,13, 0,78, 1,81, -0,14, 0,86, 0,01, 1,81, -0,14, 0,86, 1,94, -0,13, 0,77, 0,01, 1,94, -0,13, 0,77, 2,06, -0,15, 0,89, 0,01, 2,06, -0,15, 0,89, 2,11, -0,15, 0,83, 0,01, 1,89, -0,16, 0,97, 1,94, -0,13, 0,77, 0,01, 1,88, -0,17, 1, 1,85, -0,19, 1,14, 0,01), (1,038, 0,79, -0,09, 0,74, 2,05, -0,17, 1,16, 0, 1,71, -0,15, 1,05, 2,05, -0,17, 1,16, 0,02, 1,79, -0,12, 0,88, 1,8, -0,13, 0,97, 0,01, 1,8, -0,13, 0,97, 1,94, -0,12, 0,89, 0,01, 1,94, -0,12, 0,89, 2,05, -0,14, 1,01, 0,01, 2,05, -0,14, 1,01, 2,1, -0,13, 0,96, 0,01, 1,87, -0,15, 1,08, 1,94, -0,12, 0,89, 0,01, 1,86, -0,16, 1,11, 1,81, -0,18, 1,25, 0,01), (1,042, 0,79, -0,09, 0,76, 2,03, -0,15, 1,26, 0, 1,69, -0,13, 1,13, 2,03, -0,15, 1,26, 0,02, 1,78, -0,1, 0,97, 1,78, -0,12, 1,05, 0,01, 1,78, -0,12, 1,05, 1,93, -0,1, 0,99, 0,01, 1,93, -0,1, 0,99, 2,03, -0,12, 1,11, 0,01, 2,03, -0,12, 1,11, 2,09, -0,11, 1,06, 0,01, 1,85, -0,14, 1,17, 1,93, -0,1, 0,99, 0,01, 1,84, -0,15, 1,2, 1,78, -0,17, 1,34, 0,01), (1,046, 0,79, -0,09, 0,78, 2, -0,14, 1,36, 0, 1,67, -0,12, 1,2, 2, -0,14, 1,36, 0,02, 1,77, -0,09, 1,05, 1,76, -0,11, 1,14, 0,01, 1,76, -0,11, 1,14, 1,91, -0,09, 1,08, 0,01, 1,91, -0,09, 1,08, 2,01, -0,11, 1,21, 0,01, 2,01, -0,11, 1,21, 2,07, -0,1, 1,17, 0,01, 1,83, -0,13, 1,26, 1,91, -0,09, 1,08, 0,01, 1,81, -0,13, 1,29, 1,75, -0,16, 1,42, 0,01), (1,05, 0,79, -0,09, 0,8, 1,96, -0,12, 1,46, 0, 1,64, -0,11, 1,28, 1,96, -0,12, 1,46, 0,02, 1,75, -0,08, 1,14, 1,74, -0,1, 1,22, 0,01, 1,74, -0,1, 1,22, 1,89, -0,08, 1,17, 0,01, 1,89, -0,08, 1,17, 1,98, -0,1, 1,31, 0,01, 1,98, -0,1, 1,31, 2,04, -0,08, 1,27, 0,01, 1,79, -0,11, 1,35, 1,89, -0,08, 1,17, 0,01, 1,77, -0,12, 1,38, 1,7, -0,15, 1,5, 0,01), (1,054, 0,79, -0,09, 0,83, 1,91, -0,11, 1,56, 0, 1,61, -0,1, 1,36, 1,91, -0,11, 1,56, 0,02, 1,72, -0,07, 1,22, 1,71, -0,09, 1,31, 0,01, 1,71, -0,09, 1,31, 1,86, -0,06, 1,27, 0,01, 1,86, -0,06, 1,27, 1,94, -0,08, 1,41, 0,01, 1,94, -0,08, 1,41, 2,01, -0,07, 1,37, 0,01, 1,76, -0,1, 1,43, 1,86, -0,06, 1,27, 0,01, 1,74, -0,11, 1,46, 1,66, -0,14, 1,58, 0,01), (1,058, 0,79, -0,09, 0,85, 1,86, -0,1, 1,65, 0, 1,57, -0,1, 1,43, 1,86, -0,1, 1,65, 0,02, 1,69, -0,06, 1,3, 1,68, -0,08, 1,39, 0,01, 1,68, -0,08, 1,39, 1,83, -0,05, 1,36, 0,01, 1,83, -0,05, 1,36, 1,9, -0,07, 1,51, 0,01, 1,9, -0,07, 1,51, 1,97, -0,06, 1,47, 0,01, 1,72, -0,09, 1,51, 1,83, -0,05, 1,36, 0,01, 1,69, -0,1, 1,55, 1,61, -0,13, 1,66, 0,01), (1,063, 0,79, -0,09, 0,87, 1,81, -0,08, 1,74, 0, 1,53, -0,09, 1,5, 1,81, -0,08, 1,74, 0,02, 1,66, -0,05, 1,38, 1,64, -0,07, 1,46, 0,01, 1,64, -0,07, 1,46, 1,79, -0,04, 1,45, 0,01, 1,79, -0,04, 1,45, 1,85, -0,06, 1,6, 0,01, 1,85, -0,06, 1,6, 1,93, -0,04, 1,57, 0,01, 1,67, -0,08, 1,59, 1,79, -0,04, 1,45, 0,01, 1,64, -0,09, 1,62, 1,55, -0,12, 1,73, 0,01), (1,067, 0,78, -0,09, 0,89, 1,74, -0,07, 1,82, 0, 1,49, -0,08, 1,57, 1,74, -0,07, 1,82, 0,02, 1,62, -0,04, 1,46, 1,59, -0,06, 1,54, 0,01, 1,59, -0,06, 1,54, 1,75, -0,03, 1,53, 0,01, 1,75, -0,03, 1,53, 1,8, -0,04, 1,69, 0,01, 1,8, -0,04, 1,69, 1,87, -0,03, 1,66, 0,01, 1,62, -0,07, 1,67, 1,75, -0,03, 1,53, 0,01, 1,59, -0,08, 1,7, 1,49, -0,11, 1,8, 0,01), (1,075, 0,78, -0,09, 0,92, 1,67, -0,05, 1,91, 0, 1,43, -0,06, 1,64, 1,67, -0,05, 1,91, 0,02, 1,57, -0,02, 1,54, 1,54, -0,04, 1,62, 0,01, 1,54, -0,04, 1,62, 1,7, -0,01, 1,62, 0,01, 1,7, -0,01, 1,62, 1,74, -0,02, 1,78, 0,01, 1,74, -0,02, 1,78, 1,81, -0,01, 1,76, 0,01, 1,56, -0,05, 1,75, 1,7, -0,01, 1,62, 0,01, 1,53, -0,06, 1,78, 1,42, -0,09, 1,87, 0,01), (1,083, 0,77, -0,09, 0,94, 1,6, -0,03, 1,99, 0, 1,37, -0,04, 1,71, 1,6, -0,03, 1,99, 0,02, 1,52, 0, 1,62, 1,48, -0,02, 1,69, 0,01, 1,48, -0,02, 1,69, 1,64, 0,01, 1,7, 0,01, 1,64, 0,01, 1,7, 1,67, 0, 1,87, 0,01, 1,67, 0, 1,87, 1,75, 0,02, 1,85, 0,01, 1,49, -0,03, 1,83, 1,64, 0,01, 1,7, 0,01, 1,46, -0,04, 1,85, 1,35, -0,07, 1,94, 0,01), (1,092, 0,76, -0,09, 0,96, 1,51, 0, 2,07, 0, 1,31, -0,03, 1,77, 1,51, 0, 2,07, 0,02, 1,47, 0,01, 1,69, 1,42, 0, 1,76, 0,01, 1,42, 0, 1,76, 1,58, 0,03, 1,78, 0,01, 1,58, 0,03, 1,78, 1,6, 0,02, 1,95, 0,01, 1,6, 0,02, 1,95, 1,67, 0,04, 1,94, 0,01, 1,42, -0,01, 1,9, 1,58, 0,03, 1,78, 0,01, 1,39, -0,02, 1,92, 1,27, -0,05, 2, 0,01), (1,1, 0,76, -0,09, 0,99, 1,43, 0,02, 2,14, 0, 1,25, -0,01, 1,83, 1,43, 0,02, 2,14, 0,02, 1,41, 0,03, 1,76, 1,36, 0,02, 1,83, 0,01, 1,36, 0,02, 1,83, 1,51, 0,05, 1,86, 0,01, 1,51, 0,05, 1,86, 1,52, 0,05, 2,02, 0,01, 1,52, 0,05, 2,02, 1,59, 0,06, 2,02, 0,01, 1,34, 0,01, 1,96, 1,51, 0,05, 1,86, 0,01, 1,31, 0, 1,98, 1,19, -0,03, 2,05, 0,01), (1,104, 0,75, -0,09, 1,01, 1,34, 0,02, 2,2, 0, 1,18, -0,01, 1,88, 1,34, 0,02, 2,2, 0,02, 1,35, 0,03, 1,81, 1,29, 0,01, 1,88, 0,01, 1,29, 0,01, 1,88, 1,44, 0,05, 1,93, 0,01, 1,44, 0,05, 1,93, 1,44, 0,04, 2,09, 0,01, 1,44, 0,04, 2,09, 1,52, 0,06, 2,09, 0,01, 1,27, 0,01, 2,02, 1,44, 0,05, 1,93, 0,01, 1,24, 0, 2,03, 1,11, -0,04, 2,1, 0,01), (1,108, 0,74, -0,1, 1,02, 1,25, 0,01, 2,26, 0, 1,12, -0,01, 1,92, 1,25, 0,01, 2,26, 0,02, 1,28, 0,03, 1,87, 1,23, 0,01, 1,93, 0,01, 1,23, 0,01, 1,93, 1,37, 0,05, 1,99, 0,01, 1,37, 0,05, 1,99, 1,36, 0,04, 2,15, 0,01, 1,36, 0,04, 2,15, 1,43, 0,06, 2,16, 0,01, 1,2, 0, 2,07, 1,37, 0,05, 1,99, 0,01, 1,16, -0,01, 2,08, 1,03, -0,04, 2,14, 0,01), (1,113, 0,73, -0,1, 1,04, 1,17, 0,01, 2,3, 0, 1,05, -0,02, 1,96, 1,17, 0,01, 2,3, 0,02, 1,22, 0,02, 1,92, 1,16, 0,01, 1,98, 0,01, 1,16, 0,01, 1,98, 1,3, 0,05, 2,04, 0,01, 1,3, 0,05, 2,04, 1,28, 0,04, 2,21, 0,01, 1,28, 0,04, 2,21, 1,35, 0,06, 2,22, 0,01, 1,12, 0, 2,11, 1,3, 0,05, 2,04, 0,01, 1,08, -0,01, 2,12, 0,95, -0,04, 2,17, 0,01), (1,117, 0,71, -0,1, 1,06, 1,07, 0,01, 2,35, 0, 0,98, -0,02, 2, 1,07, 0,01, 2,35, 0,02, 1,15, 0,02, 1,97, 1,08, 0,01, 2,02, 0,01, 1,08, 0,01, 2,02, 1,23, 0,04, 2,09, 0,01, 1,23, 0,04, 2,09, 1,19, 0,04, 2,26, 0,01, 1,19, 0,04, 2,26, 1,26, 0,06, 2,27, 0,01, 1,04, 0, 2,15, 1,23, 0,04, 2,09, 0,01, 1, -0,01, 2,16, 0,87, -0,04, 2,2, 0,01), (1,123, 0,7, -0,11, 1,09, 0,93, 0,01, 2,4, 0, 0,87, -0,02, 2,05, 0,93, 0,01, 2,4, 0,02, 1,04, 0,02, 2,03, 0,97, 0, 2,08, 0,01, 0,97, 0, 2,08, 1,11, 0,04, 2,16, 0,01, 1,11, 0,04, 2,16, 1,06, 0,04, 2,32, 0,01, 1,06, 0,04, 2,32, 1,13, 0,06, 2,34, 0,01, 0,92, 0, 2,2, 1,11, 0,04, 2,16, 0,01, 0,88, -0,01, 2,21, 0,74, -0,05, 2,24, 0,01), (1,129, 0,68, -0,12, 1,11, 0,79, 0,01, 2,44, 0, 0,76, -0,03, 2,08, 0,79, 0,01, 2,44, 0,02, 0,94, 0,02, 2,08, 0,86, 0, 2,13, 0,01, 0,86, 0, 2,13, 0,99, 0,04, 2,22, 0,01, 0,99, 0,04, 2,22, 0,92, 0,03, 2,37, 0,01, 0,92, 0,03, 2,37, 0,99, 0,06, 2,4, 0,01, 0,79, -0,01, 2,24, 0,99, 0,04, 2,22, 0,01, 0,75, -0,02, 2,25, 0,61, -0,05, 2,26, 0,01), (1,135, 0,66, -0,12, 1,13, 0,68, 0, 2,46, 0, 0,67, -0,03, 2,1, 0,68, 0, 2,46, 0,02, 0,85, 0,01, 2,12, 0,77, 0, 2,15, 0,01, 0,77, 0, 2,15, 0,89, 0,03, 2,26, 0,01, 0,89, 0,03, 2,26, 0,81, 0,03, 2,4, 0,01, 0,81, 0,03, 2,4, 0,88, 0,05, 2,44, 0,01, 0,69, -0,01, 2,27, 0,89, 0,03, 2,26, 0,01, 0,65, -0,02, 2,27, 0,51, -0,06, 2,27, 0,01), (1,146, 0,64, -0,13, 1,15, 0,58, -0,03, 2,48, 0, 0,6, -0,06, 2,12, 0,58, -0,03, 2,48, 0,02, 0,77, -0,01, 2,14, 0,69, -0,03, 2,18, 0,01, 0,69, -0,03, 2,18, 0,8, 0,01, 2,29, 0,01, 0,8, 0,01, 2,29, 0,72, 0, 2,43, 0,01, 0,72, 0, 2,43, 0,78, 0,02, 2,47, 0,01, 0,61, -0,04, 2,28, 0,8, 0,01, 2,29, 0,01, 0,57, -0,05, 2,28, 0,43, -0,08, 2,28, 0,01), (1,156, 0,63, -0,14, 1,16, 0,48, -0,05, 2,49, 0, 0,52, -0,08, 2,13, 0,48, -0,05, 2,49, 0,02, 0,69, -0,04, 2,17, 0,61, -0,05, 2,2, 0,01, 0,61, -0,05, 2,2, 0,72, -0,02, 2,31, 0,01, 0,72, -0,02, 2,31, 0,62, -0,03, 2,45, 0,01, 0,62, -0,03, 2,45, 0,69, -0,01, 2,49, 0,01, 0,52, -0,06, 2,3, 0,72, -0,02, 2,31, 0,01, 0,48, -0,07, 2,29, 0,34, -0,1, 2,28, 0,01), (1,167, 0,61, -0,15, 1,18, 0,38, -0,08, 2,5, 0, 0,44, -0,1, 2,14, 0,38, -0,08, 2,5, 0,02, 0,61, -0,06, 2,19, 0,53, -0,07, 2,21, 0,01, 0,53, -0,07, 2,21, 0,63, -0,04, 2,33, 0,01, 0,63, -0,04, 2,33, 0,53, -0,05, 2,46, 0,01, 0,53, -0,05, 2,46, 0,59, -0,04, 2,51, 0,01, 0,44, -0,08, 2,3, 0,63, -0,04, 2,33, 0,01, 0,4, -0,09, 2,3, 0,25, -0,12, 2,27, 0,01), (1,173, 0,61, -0,19, 1,17, 0,32, -0,15, 2,48, 0, 0,39, -0,16, 2,12, 0,32, -0,15, 2,48, 0,02, 0,56, -0,13, 2,18, 0,48, -0,14, 2,2, 0,01, 0,48, -0,14, 2,2, 0,57, -0,12, 2,33, 0,01, 0,57, -0,12, 2,33, 0,46, -0,13, 2,45, 0,01, 0,46, -0,13, 2,45, 0,52, -0,11, 2,5, 0,01, 0,38, -0,15, 2,29, 0,57, -0,12, 2,33, 0,01, 0,34, -0,16, 2,28, 0,2, -0,18, 2,25, 0,01), (1,179, 0,58, -0,21, 1,19, 0,22, -0,19, 2,48, 0, 0,32, -0,19, 2,13, 0,22, -0,19, 2,48, 0,02, 0,49, -0,17, 2,2, 0,4, -0,18, 2,21, 0,01, 0,4, -0,18, 2,21, 0,49, -0,16, 2,35, 0,01, 0,49, -0,16, 2,35, 0,37, -0,17, 2,47, 0,01, 0,37, -0,17, 2,47, 0,43, -0,16, 2,52, 0,01, 0,3, -0,19, 2,3, 0,49, -0,16, 2,35, 0,01, 0,26, -0,19, 2,29, 0,12, -0,21, 2,25, 0,01), (1,185, 0,55, -0,22, 1,21, 0,13, -0,22, 2,48, 0, 0,24, -0,22, 2,14, 0,13, -0,22, 2,48, 0,02, 0,41, -0,21, 2,22, 0,32, -0,21, 2,22, 0,01, 0,32, -0,21, 2,22, 0,4, -0,21, 2,36, 0,01, 0,4, -0,21, 2,36, 0,28, -0,21, 2,48, 0,01, 0,28, -0,21, 2,48, 0,33, -0,21, 2,53, 0,01, 0,21, -0,22, 2,3, 0,4, -0,21, 2,36, 0,01, 0,17, -0,22, 2,29, 0,03, -0,23, 2,24, 0,01), (1,192, 0,52, -0,23, 1,23, 0,03, -0,25, 2,48, 0, 0,16, -0,25, 2,14, 0,03, -0,25, 2,48, 0,02, 0,32, -0,24, 2,23, 0,24, -0,25, 2,23, 0,01, 0,24, -0,25, 2,23, 0,31, -0,24, 2,38, 0,01, 0,31, -0,24, 2,38, 0,18, -0,25, 2,48, 0,01, 0,18, -0,25, 2,48, 0,23, -0,25, 2,54, 0,01, 0,12, -0,25, 2,3, 0,31, -0,24, 2,38, 0,01, 0,08, -0,25, 2,29, -0,05, -0,25, 2,23, 0,01), (1,198, 0,49, -0,24, 1,25, -0,07, -0,28, 2,47, 0, 0,08, -0,27, 2,14, -0,07, -0,28, 2,47, 0,02, 0,24, -0,27, 2,23, 0,15, -0,27, 2,23, 0,01, 0,15, -0,27, 2,23, 0,21, -0,28, 2,38, 0,01, 0,21, -0,28, 2,38, 0,08, -0,28, 2,48, 0,01, 0,08, -0,28, 2,48, 0,13, -0,28, 2,54, 0,01, 0,03, -0,28, 2,3, 0,21, -0,28, 2,38, 0,01, 0, -0,27, 2,28, -0,14, -0,27, 2,22, 0,01), (1,208, 0,46, -0,25, 1,27, -0,16, -0,3, 2,46, 0, 0,01, -0,28, 2,14, -0,16, -0,3, 2,46, 0,02, 0,16, -0,29, 2,24, 0,07, -0,29, 2,23, 0,01, 0,07, -0,29, 2,23, 0,12, -0,3, 2,38, 0,01, 0,12, -0,3, 2,38, -0,01, -0,3, 2,47, 0,01, -0,01, -0,3, 2,47, 0,03, -0,31, 2,54, 0,01, -0,05, -0,29, 2,29, 0,12, -0,3, 2,38, 0,01, -0,09, -0,29, 2,27, -0,22, -0,28, 2,2, 0,01), (1,221, 0,44, -0,26, 1,29, -0,26, -0,3, 2,44, 0, -0,07, -0,29, 2,13, -0,26, -0,3, 2,44, 0,02, 0,08, -0,31, 2,24, -0,01, -0,3, 2,23, 0,01, -0,01, -0,3, 2,23, 0,04, -0,32, 2,38, 0,01, 0,04, -0,32, 2,38, -0,11, -0,31, 2,46, 0,01, -0,11, -0,31, 2,46, -0,07, -0,32, 2,53, 0,01, -0,14, -0,3, 2,28, 0,04, -0,32, 2,38, 0,01, -0,17, -0,3, 2,26, -0,3, -0,29, 2,18, 0,01), (1,235, 0,4, -0,27, 1,31, -0,37, -0,31, 2,41, 0, -0,17, -0,3, 2,11, -0,37, -0,31, 2,41, 0,02, -0,03, -0,32, 2,23, -0,12, -0,31, 2,22, 0,01, -0,12, -0,31, 2,22, -0,08, -0,33, 2,37, 0,01, -0,08, -0,33, 2,37, -0,23, -0,32, 2,44, 0,01, -0,23, -0,32, 2,44, -0,19, -0,33, 2,51, 0,01, -0,24, -0,3, 2,26, -0,08, -0,33, 2,37, 0,01, -0,28, -0,3, 2,24, -0,39, -0,28, 2,15, 0,01), (1,244, 0,36, -0,28, 1,34, -0,48, -0,28, 2,38, 0, -0,25, -0,28, 2,1, -0,48, -0,28, 2,38, 0,02, -0,12, -0,31, 2,23, -0,21, -0,3, 2,21, 0,01, -0,21, -0,3, 2,21, -0,18, -0,31, 2,36, 0,01, -0,18, -0,31, 2,36, -0,33, -0,3, 2,43, 0,01, -0,33, -0,3, 2,43, -0,3, -0,31, 2,5, 0,01, -0,34, -0,28, 2,24, -0,18, -0,31, 2,36, 0,01, -0,37, -0,28, 2,22, -0,48, -0,26, 2,12, 0,01), (1,252, 0,32, -0,28, 1,36, -0,58, -0,25, 2,35, 0, -0,33, -0,26, 2,08, -0,58, -0,25, 2,35, 0,02, -0,21, -0,29, 2,22, -0,3, -0,28, 2,19, 0,01, -0,3, -0,28, 2,19, -0,28, -0,29, 2,35, 0,01, -0,28, -0,29, 2,35, -0,44, -0,28, 2,4, 0,01, -0,44, -0,28, 2,4, -0,41, -0,29, 2,48, 0,01, -0,43, -0,26, 2,22, -0,28, -0,29, 2,35, 0,01, -0,46, -0,25, 2,19, -0,56, -0,23, 2,09, 0,01), (1,26, 0,29, -0,29, 1,38, -0,67, -0,22, 2,31, 0, -0,41, -0,24, 2,06, -0,67, -0,22, 2,31, 0,02, -0,3, -0,27, 2,2, -0,38, -0,26, 2,17, 0,01, -0,38, -0,26, 2,17, -0,38, -0,27, 2,33, 0,01, -0,38, -0,27, 2,33, -0,54, -0,25, 2,38, 0,01, -0,54, -0,25, 2,38, -0,52, -0,26, 2,45, 0,01, -0,52, -0,24, 2,19, -0,38, -0,27, 2,33, 0,01, -0,54, -0,23, 2,16, -0,64, -0,2, 2,06, 0,01), (1,271, 0,25, -0,29, 1,4, -0,76, -0,19, 2,28, 0, -0,49, -0,22, 2,04, -0,76, -0,19, 2,28, 0,02, -0,39, -0,25, 2,19, -0,46, -0,23, 2,15, 0,01, -0,46, -0,23, 2,15, -0,47, -0,25, 2,31, 0,01, -0,47, -0,25, 2,31, -0,63, -0,22, 2,34, 0,01, -0,63, -0,22, 2,34, -0,61, -0,23, 2,42, 0,01, -0,6, -0,21, 2,16, -0,47, -0,25, 2,31, 0,01, -0,62, -0,2, 2,13, -0,71, -0,17, 2,02, 0,01), (1,294, 0,21, -0,29, 1,42, -0,84, -0,15, 2,23, 0, -0,56, -0,19, 2,01, -0,84, -0,15, 2,23, 0,02, -0,47, -0,23, 2,16, -0,54, -0,21, 2,12, 0,01, -0,54, -0,21, 2,12, -0,56, -0,22, 2,28, 0,01, -0,56, -0,22, 2,28, -0,72, -0,19, 2,31, 0,01, -0,72, -0,19, 2,31, -0,71, -0,2, 2,38, 0,01, -0,67, -0,18, 2,13, -0,56, -0,22, 2,28, 0,01, -0,7, -0,17, 2,09, -0,78, -0,14, 1,98, 0,01), (1,319, 0,18, -0,29, 1,44, -0,92, -0,11, 2,19, 0, -0,63, -0,16, 1,99, -0,92, -0,11, 2,19, 0,02, -0,55, -0,2, 2,14, -0,62, -0,17, 2,1, 0,01, -0,62, -0,17, 2,1, -0,64, -0,19, 2,26, 0,01, -0,64, -0,19, 2,26, -0,8, -0,15, 2,27, 0,01, -0,8, -0,15, 2,27, -0,8, -0,16, 2,35, 0,01, -0,75, -0,14, 2,09, -0,64, -0,19, 2,26, 0,01, -0,77, -0,13, 2,06, -0,84, -0,1, 1,94, 0,01), (1,381, 0,15, -0,3, 1,42, -0,88, -0,02, 2,22, 0, -0,61, -0,1, 2,01, -0,88, -0,02, 2,22, 0,02, -0,53, -0,15, 2,16, -0,6, -0,12, 2,12, 0,01, -0,6, -0,12, 2,12, -0,62, -0,14, 2,28, 0,01, -0,62, -0,14, 2,28, -0,77, -0,08, 2,3, 0,01, -0,77, -0,08, 2,3, -0,76, -0,1, 2,38, 0,01, -0,72, -0,07, 2,12, -0,62, -0,14, 2,28, 0,01, -0,74, -0,06, 2,09, -0,82, -0,01, 1,97, 0,01), (1,402, 0,16, -0,31, 1,4, -0,8, 0, 2,28, 0, -0,54, -0,08, 2,04, -0,8, 0, 2,28, 0,02, -0,46, -0,15, 2,19, -0,53, -0,11, 2,15, 0,01, -0,53, -0,11, 2,15, -0,54, -0,13, 2,31, 0,01, -0,54, -0,13, 2,31, -0,69, -0,07, 2,35, 0,01, -0,69, -0,07, 2,35, -0,67, -0,09, 2,42, 0,01, -0,65, -0,06, 2,16, -0,54, -0,13, 2,31, 0,01, -0,67, -0,04, 2,14, -0,75, 0,02, 2,03, 0,01), (1,427, 0,17, -0,31, 1,37, -0,71, 0,01, 2,33, 0, -0,48, -0,08, 2,07, -0,71, 0,01, 2,33, 0,02, -0,38, -0,15, 2,21, -0,45, -0,1, 2,18, 0,01, -0,45, -0,1, 2,18, -0,45, -0,13, 2,34, 0,01, -0,45, -0,13, 2,34, -0,59, -0,06, 2,38, 0,01, -0,59, -0,06, 2,38, -0,58, -0,08, 2,46, 0,01, -0,57, -0,05, 2,2, -0,45, -0,13, 2,34, 0,01, -0,59, -0,03, 2,17, -0,68, 0,03, 2,07, 0,01), (1,442, 0,18, -0,32, 1,34, -0,63, 0,02, 2,36, 0, -0,41, -0,07, 2,08, -0,63, 0,02, 2,36, 0,02, -0,3, -0,14, 2,21, -0,38, -0,1, 2,19, 0,01, -0,38, -0,1, 2,19, -0,37, -0,12, 2,35, 0,01, -0,37, -0,12, 2,35, -0,5, -0,06, 2,41, 0,01, -0,5, -0,06, 2,41, -0,48, -0,08, 2,48, 0,01, -0,49, -0,04, 2,22, -0,37, -0,12, 2,35, 0,01, -0,52, -0,03, 2,2, -0,61, 0,04, 2,1, 0,01), (1,454, 0,19, -0,32, 1,31, -0,53, 0,02, 2,39, 0, -0,33, -0,07, 2,09, -0,53, 0,02, 2,39, 0,02, -0,22, -0,14, 2,22, -0,29, -0,09, 2,2, 0,01, -0,29, -0,09, 2,2, -0,27, -0,12, 2,36, 0,01, -0,27, -0,12, 2,36, -0,4, -0,05, 2,42, 0,01, -0,4, -0,05, 2,42, -0,37, -0,07, 2,49, 0,01, -0,41, -0,04, 2,24, -0,27, -0,12, 2,36, 0,01, -0,43, -0,02, 2,21, -0,54, 0,04, 2,13, 0,01), (1,467, 0,2, -0,31, 1,27, -0,42, 0,04, 2,4, 0, -0,26, -0,06, 2,1, -0,42, 0,04, 2,4, 0,02, -0,13, -0,12, 2,21, -0,21, -0,08, 2,2, 0,01, -0,21, -0,08, 2,2, -0,17, -0,1, 2,35, 0,01, -0,17, -0,1, 2,35, -0,29, -0,03, 2,43, 0,01, -0,29, -0,03, 2,43, -0,26, -0,05, 2,5, 0,01, -0,32, -0,02, 2,24, -0,17, -0,1, 2,35, 0,01, -0,35, -0,01, 2,22, -0,46, 0,05, 2,14, 0,01), (1,49, 0,2, -0,28, 1,26, -0,35, 0,07, 2,44, 0, -0,2, -0,02, 2,12, -0,35, 0,07, 2,44, 0,02, -0,06, -0,08, 2,22, -0,14, -0,05, 2,22, 0,01, -0,14, -0,05, 2,22, -0,09, -0,06, 2,37, 0,01, -0,09, -0,06, 2,37, -0,21, 0,01, 2,46, 0,01, -0,21, 0,01, 2,46, -0,17, -0,01, 2,52, 0,01, -0,25, 0,01, 2,27, -0,09, -0,06, 2,37, 0,01, -0,28, 0,03, 2,25, -0,4, 0,08, 2,18, 0,01), (1,508, 0,2, -0,26, 1,24, -0,26, 0,07, 2,46, 0, -0,13, -0,02, 2,13, -0,26, 0,07, 2,46, 0,02, 0,01, -0,08, 2,22, -0,07, -0,04, 2,22, 0,01, -0,07, -0,04, 2,22, 0, -0,05, 2,37, 0,01, 0, -0,05, 2,37, -0,12, 0,01, 2,47, 0,01, -0,12, 0,01, 2,47, -0,07, -0,01, 2,53, 0,01, -0,17, 0,01, 2,29, 0, -0,05, 2,37, 0,01, -0,21, 0,03, 2,27, -0,33, 0,07, 2,21, 0,01), (1,525, 0,2, -0,25, 1,23, -0,16, 0,06, 2,48, 0, -0,06, -0,03, 2,14, -0,16, 0,06, 2,48, 0,02, 0,1, -0,07, 2,22, 0,01, -0,04, 2,23, 0,01, 0,01, -0,04, 2,23, 0,09, -0,05, 2,37, 0,01, 0,09, -0,05, 2,37, -0,02, 0, 2,48, 0,01, -0,02, 0, 2,48, 0,04, -0,01, 2,53, 0,01, -0,09, 0,01, 2,3, 0,09, -0,05, 2,37, 0,01, -0,12, 0,02, 2,29, -0,25, 0,06, 2,24, 0,01), (1,548, 0,2, -0,24, 1,22, -0,06, 0,04, 2,5, 0, 0,01, -0,04, 2,16, -0,06, 0,04, 2,5, 0,02, 0,17, -0,08, 2,22, 0,09, -0,05, 2,23, 0,01, 0,09, -0,05, 2,23, 0,18, -0,06, 2,37, 0,01, 0,18, -0,06, 2,37, 0,08, -0,01, 2,49, 0,01, 0,08, -0,01, 2,49, 0,13, -0,02, 2,54, 0,01, -0,01, -0,01, 2,32, 0,18, -0,06, 2,37, 0,01, -0,04, 0, 2,31, -0,18, 0,04, 2,27, 0,01), (1,575, 0,21, -0,24, 1,22, 0,02, -0,01, 2,53, 0, 0,07, -0,07, 2,18, 0,02, -0,01, 2,53, 0,02, 0,24, -0,11, 2,23, 0,16, -0,09, 2,25, 0,01, 0,16, -0,09, 2,25, 0,26, -0,1, 2,37, 0,01, 0,26, -0,1, 2,37, 0,16, -0,06, 2,5, 0,01, 0,16, -0,06, 2,5, 0,22, -0,07, 2,55, 0,01, 0,07, -0,05, 2,34, 0,26, -0,1, 2,37, 0,01, 0,03, -0,04, 2,33, -0,11, 0, 2,31, 0,01), (1,596, 0,21, -0,24, 1,23, 0,09, -0,08, 2,55, 0, 0,12, -0,13, 2,2, 0,09, -0,08, 2,55, 0,02, 0,29, -0,17, 2,23, 0,21, -0,14, 2,26, 0,01, 0,21, -0,14, 2,26, 0,32, -0,16, 2,38, 0,01, 0,32, -0,16, 2,38, 0,23, -0,13, 2,52, 0,01, 0,23, -0,13, 2,52, 0,29, -0,14, 2,56, 0,01, 0,13, -0,11, 2,36, 0,32, -0,16, 2,38, 0,01, 0,09, -0,1, 2,35, -0,05, -0,07, 2,34, 0,01), (1,635, 0,22, -0,24, 1,24, 0,14, -0,17, 2,57, 0, 0,16, -0,18, 2,21, 0,14, -0,17, 2,57, 0,02, 0,33, -0,23, 2,24, 0,25, -0,2, 2,27, 0,01, 0,25, -0,2, 2,27, 0,36, -0,23, 2,39, 0,01, 0,36, -0,23, 2,39, 0,28, -0,2, 2,53, 0,01, 0,28, -0,2, 2,53, 0,34, -0,22, 2,57, 0,01, 0,17, -0,18, 2,38, 0,36, -0,23, 2,39, 0,01, 0,13, -0,17, 2,37, -0,01, -0,14, 2,36, 0,01), (1,665, 0,24, -0,24, 1,25, 0,16, -0,27, 2,58, 0, 0,18, -0,26, 2,22, 0,16, -0,27, 2,58, 0,02, 0,36, -0,3, 2,25, 0,28, -0,28, 2,28, 0,01, 0,28, -0,28, 2,28, 0,39, -0,31, 2,4, 0,01, 0,39, -0,31, 2,4, 0,3, -0,3, 2,54, 0,01, 0,3, -0,3, 2,54, 0,37, -0,31, 2,58, 0,01, 0,19, -0,27, 2,39, 0,39, -0,31, 2,4, 0,01, 0,15, -0,26, 2,39, 0,01, -0,23, 2,38, 0,01); s 1,7 |  |  |  |  |  |  |  |  |  |  |  |  |  |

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

Gelesen in: `regeln/arena.gd`

| Eintrag | treffer | weiteste | stand |
|---|---|---|---|
| Hieb | 1,03 | 1,17 | 0,32 |

#### arena.reichweite_je_angriff.Kobold

Gelesen in: `regeln/arena.gd`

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

#### arena.reichweite_je_angriff.held:FIGHTER:rapier

| Eintrag | treffer | weiteste |
|---|---|---|
| Hieb | 0,87 | 0,94 |
| Stich | 1,07 | 1,07 |
| SS_SwordAttack1 | 0,92 | 1,14 |
| SS_SwordAttack2 | 1,02 | 1,21 |
| SS_SwordAttack3 | -0,13 | 0,92 |

### arena.vorstoss

Gelesen in: `regeln/arena.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `reicht_grad` | 10 | Oldenburg (9) 169 B: Raster der Richtung zum Ziel (Grad) und des Abstands (reicht_m), je Feld rechnet die Ebene einmal, ob ein Hieb des Helden den Körper erreicht (ebene.gd _reicht_hier) | – |
| `reicht_m` | 0,1 | – | – |
| `sture_beisser` | ja | – | – |
| `schild_naehe_gleich_m` | 0,02 | – | – |
| `schild_steil_grad` | 45 | – | – |
| `ziel_grad` | 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6, -6 | – | – |
| `seit_m` | 0,04, -0,04, 0,08, -0,08, 0,12, -0,12, 0,16, -0,16, 0,2, -0,2 | – | – |
| `max_m` | 1 | – | – |
| `suche_m` | 0,02 | – | – |
| `ersatz_hoehe` | 0,5 | – | – |

| Eintrag | spear | luft_m | nur_eng | eng_seit_m |
|---|---|---|---|---|
| stoss | neig_grad -40, 25; tief_m 0,25; ziel_anteil 0,9; rueck_m 0; zitter_m 0,01 |  |  |  |
| schwung |  | 0,05 | Stich | 0,05, -0,05, 0,1, -0,1, 0,15, -0,15, 0,2, -0,2 |

#### arena.vorstoss.biss

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `im_umriss` | ja | Chef 12.12., 22:50 „Ja zu 1“ (Frage: im Biss darf die Körpermitte in den Umriss, der Körper selbst bleibt draußen); ändert die Regel vom 25.11. nur für den Biss | – |
| `tief` | 0,01 | – | – |
| `luft` | 0,05 | – | – |
| `daneben` | 0,3 | – | – |
| `daneben_klein` | 0,12 | – | – |
| `klein_m` | 0,7 | – | – |

| Eintrag | arten | ein_s | da_s | halt_s | los_s | maul | stelle | schritt_m | biss_tief |
|---|---|---|---|---|---|---|---|---|---|
| ohne_schild | Wolf, Grimmzahn | 0,3 | 0,04 | 0,3 | 0,2 | 0,6, 0,75, 0,9 | 0,25, 0,5 | 0,35, 0,3 | 0,35 |

#### arena.vorstoss.hieb

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `tief` | 0,02 | – | – |
| `luft` | 0,02 | – | – |
| `daneben` | 0,3 | – | – |
| `rueck_m` | 0,4 | – | – |
| `niedrig_m` | 0,8 | Chef 14.12., 20:04 (gegen bodennahe Gegner von oben nach unten schlagen); Zahl wie 595 vom 11.11. (figur.gd NIEDRIG_M: Egel 0,27, Ratte 0,56, Schnecke 0,69 m) | – |
| `nur_niedrig` | Dolch_oben | Oldenburg (9) 170, Chef 16.12., 16:37 „169b und 170.“: der Schlag von oben (UAL2 Sword_Heavy_D, dolch_kampf.py) nur gegen niedrige Ziele; reicht er, nennt die Ebene unter niedrig nur ihn | – |
| `nur_niedrig_waffen` | dagger, longsword | Neuss 196 (Chef 17.12., 20:44 „196 ja“): wer den Schlag von oben (nur_niedrig) führt, nach Waffe; das Langschwert kam mit seinen Schwerthieben nur bis 0,21 m über den Boden, der Hundertfüßer ist 0,26–0,28 m hoch (/mnt/project-files/neuss/fehleranalyse.md); gemessen in godot/tests/mass_2188.gd | – |

| Eintrag | rueck_m | griff_m | eng_m | luft_m |
|---|---|---|---|---|
| zweihand | 0,6 | 0,74 | 0,1 | 0,06 |

### arena.form_je_art

Gelesen in: `regeln/arena.gd`

#### arena.form_je_art.held:FIGHTER:greataxe

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (0,19, 0,07, 0,55, 0,13, 0,16, 0,1, 0,06), (-0,09, -0,22, 0,51, -0,24, -0,07, 0,1, 0,06), (-0,01, -0,2, 1,38, -0,08, -0,32, 1,17, 0,06), (-0,08, -0,32, 1,17, 0,16, -0,3, 1,16, 0,05), (0,24, 0,14, 1,36, 0,29, 0,08, 1,12, 0,06), (0,29, 0,08, 1,12, 0,27, -0,15, 1,04, 0,05) | – | – |
| `haltung` | P2_IdleCombat | – | – |
| `koerper` | (-0,05, 0, 0,89, 0, 0, 1,25, 0,17), (0, 0, 1,25, 0,04, -0,01, 1,46, 0,14), (0,04, -0,01, 1,46, 0,07, -0,03, 1,54, 0,08), (0,07, -0,03, 1,64, 0,07, -0,03, 1,64, 0,11), (-0,05, 0,09, 0,91, 0,19, 0,07, 0,55, 0,08), (-0,05, -0,09, 0,91, -0,09, -0,22, 0,51, 0,08) | – | `regeln/arena.gd` |

| Eintrag | schild | waffe |
|---|---|---|
| kampf | – | (0,26, -0,24, 1,26, 0,43, -0,33, 2,25, 0,07) |

#### arena.form_je_art.held:FIGHTER:greataxe.angriffe

Gelesen in: `regeln/arena.gd`

| Eintrag | biss | leib | spitze | t | tief | winkel |
|---|---|---|---|---|---|---|
| Stab_sprung | nein | (-0,08, 0,15, 0,62, 0,04, 0,15, 0,97, 0,17), (0,04, 0,15, 0,97, 0,16, 0,17, 1,15, 0,14), (0,22, 0,17, 1,3, 0,22, 0,17, 1,3, 0,11), (-0,09, 0,23, 0,65, 0,32, 0,19, 0,53, 0,08), (-0,06, 0,06, 0,64, -0,11, -0,29, 0,4, 0,08) | (0,63, -0,04, 0,71, 1,55, 0, 1,06, 0), (1,21, -0,02, 0,93, 1,55, 0, 1,06, 0,02), (1,31, -0,01, 0,72, 1,3, -0,01, 0,84, 0,01), (1,3, -0,01, 0,84, 1,49, 0, 0,76, 0,01), (1,49, 0, 0,76, 1,55, 0, 0,91, 0,01), (1,55, 0, 0,91, 1,62, 0,01, 0,83, 0,01), (1,4, -0,01, 0,98, 1,49, 0, 0,76, 0,01), (1,36, -0,01, 1,01, 1,31, -0,01, 1,12, 0,01) | 1,37 | leib (0, 0,2, 0,62, 0,26, 0,18, 0,87, 0,17), (0,26, 0,18, 0,87, 0,46, 0,2, 0,95, 0,14), (0,54, 0,21, 1,07, 0,54, 0,21, 1,07, 0,11), (-0,01, 0,28, 0,67, 0,4, 0,24, 0,55, 0,08), (0,03, 0,12, 0,6, -0,07, -0,19, 0,33, 0,08); spitze (0,56, 0,09, 0,29, 1,52, 0,12, 0,12, 0), (1,17, 0,11, 0,18, 1,52, 0,12, 0,12, 0,02), (1,14, 0,17, -0,04, 1,2, 0,14, 0,05, 0,01), (1,2, 0,14, 0,05, 1,31, 0,18, -0,1, 0,01), (1,31, 0,18, -0,1, 1,44, 0,15, -0,01, 0,01), (1,44, 0,15, -0,01, 1,46, 0,18, -0,11, 0,01), (1,36, 0,12, 0,12, 1,31, 0,18, -0,1, 0,01), (1,33, 0,11, 0,17, 1,35, 0,08, 0,29, 0,01); t 1,5 | -1,8 |
| Stab_vor | nein | (0,09, 0,06, 0,76, 0,24, 0,1, 1,09, 0,17), (0,24, 0,1, 1,09, 0,36, 0,17, 1,26, 0,14), (0,41, 0,19, 1,42, 0,41, 0,19, 1,42, 0,11), (0,1, 0,15, 0,78, 0,43, 0,04, 0,54, 0,08), (0,11, -0,03, 0,78, -0,12, -0,11, 0,42, 0,08) | (0,73, -0,06, 0,77, 1,68, 0, 1,01, 0), (1,33, -0,02, 0,92, 1,68, 0, 1,01, 0,02), (1,41, -0,01, 0,7, 1,41, -0,01, 0,82, 0,01), (1,41, -0,01, 0,82, 1,59, 0, 0,72, 0,01), (1,59, 0, 0,72, 1,66, 0, 0,86, 0,01), (1,66, 0, 0,86, 1,72, 0,01, 0,77, 0,01), (1,53, -0,01, 0,95, 1,59, 0, 0,72, 0,01), (1,48, -0,01, 0,98, 1,45, -0,02, 1,1, 0,01) | 0,83 | leib (0,12, 0,06, 0,75, 0,32, 0,08, 1,06, 0,17), (0,32, 0,08, 1,06, 0,46, 0,13, 1,22, 0,14), (0,52, 0,14, 1,37, 0,52, 0,14, 1,37, 0,11), (0,12, 0,15, 0,78, 0,46, 0,02, 0,56, 0,08), (0,15, -0,03, 0,76, -0,09, -0,11, 0,41, 0,08); spitze (0,69, -0,08, 0,59, 1,58, -0,06, 0,19, 0), (1,25, -0,07, 0,34, 1,58, -0,06, 0,19, 0,02), (1,18, -0,07, 0,12, 1,25, -0,07, 0,21, 0,01), (1,25, -0,07, 0,21, 1,33, -0,06, 0,02, 0,01), (1,33, -0,06, 0,02, 1,48, -0,06, 0,09, 0,01), (1,48, -0,06, 0,09, 1,47, -0,06, -0,02, 0,01), (1,43, -0,07, 0,24, 1,33, -0,06, 0,02, 0,01), (1,41, -0,07, 0,29, 1,46, -0,07, 0,41, 0,01); t 0,9 | -14,6 |

#### arena.form_je_art.held:FIGHTER:maul

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (0,19, 0,07, 0,55, 0,13, 0,16, 0,1, 0,06), (-0,09, -0,22, 0,51, -0,24, -0,07, 0,1, 0,06), (-0,01, -0,2, 1,38, -0,08, -0,32, 1,17, 0,06), (-0,08, -0,32, 1,17, 0,16, -0,3, 1,16, 0,05), (0,24, 0,14, 1,36, 0,29, 0,08, 1,12, 0,06), (0,29, 0,08, 1,12, 0,27, -0,15, 1,04, 0,05) | – | – |
| `haltung` | P2_IdleCombat | – | – |
| `koerper` | (-0,05, 0, 0,89, 0, 0, 1,25, 0,17), (0, 0, 1,25, 0,04, -0,01, 1,46, 0,14), (0,04, -0,01, 1,46, 0,07, -0,03, 1,54, 0,08), (0,07, -0,03, 1,64, 0,07, -0,03, 1,64, 0,11), (-0,05, 0,09, 0,91, 0,19, 0,07, 0,55, 0,08), (-0,05, -0,09, 0,91, -0,09, -0,22, 0,51, 0,08) | – | `regeln/arena.gd` |
| `stelle_s` | 0 | – | – |

| Eintrag | schild | waffe |
|---|---|---|
| kampf | – | (0,26, -0,25, 1,24, 0,2, -0,29, 2,12, 0,06) |

#### arena.form_je_art.held:FIGHTER:maul.angriffe

Gelesen in: `regeln/arena.gd`

| Eintrag | biss | leib | spitze | t | tief | winkel |
|---|---|---|---|---|---|---|
| Stab_sprung | nein | (-0,08, 0,14, 0,62, 0,04, 0,15, 0,97, 0,17), (0,04, 0,15, 0,97, 0,16, 0,17, 1,15, 0,14), (0,22, 0,17, 1,3, 0,22, 0,17, 1,3, 0,11), (-0,09, 0,23, 0,65, 0,32, 0,19, 0,53, 0,08), (-0,06, 0,06, 0,64, -0,11, -0,29, 0,4, 0,08) | (0,63, -0,04, 0,71, 1,45, 0, 1,02, 0), (1,32, -0,01, 0,97, 1,45, 0, 1,02, 0,02), (1,37, 0, 0,86, 1,48, 0, 0,9, 0,02), (1,48, 0, 0,9, 1,48, 0, 0,94, 0,02), (1,33, -0,01, 0,95, 1,37, 0, 0,86, 0,01), (1,32, -0,01, 0,99, 1,28, -0,01, 1,08, 0,01) | 1,37 | leib (-0,01, 0,2, 0,62, 0,26, 0,18, 0,87, 0,17), (0,26, 0,18, 0,87, 0,46, 0,2, 0,95, 0,14), (0,54, 0,21, 1,07, 0,54, 0,21, 1,07, 0,11), (-0,01, 0,28, 0,67, 0,4, 0,24, 0,55, 0,08), (0,03, 0,12, 0,6, -0,07, -0,19, 0,33, 0,08); spitze (0,56, 0,09, 0,29, 1,42, 0,12, 0,13, 0), (1,28, 0,12, 0,16, 1,42, 0,12, 0,13, 0,02), (1,26, 0,15, 0,04, 1,38, 0,15, 0,02, 0,02), (1,38, 0,15, 0,02, 1,4, 0,14, 0,06, 0,02), (1,28, 0,12, 0,14, 1,26, 0,15, 0,04, 0,01), (1,29, 0,11, 0,18, 1,31, 0,09, 0,27, 0,01); t 1,5 | -1,6 |
| Stab_vor | nein | (0,09, 0,06, 0,76, 0,24, 0,1, 1,09, 0,17), (0,24, 0,1, 1,09, 0,36, 0,17, 1,26, 0,14), (0,41, 0,19, 1,42, 0,41, 0,19, 1,42, 0,11), (0,1, 0,15, 0,78, 0,43, 0,04, 0,54, 0,08), (0,11, -0,03, 0,78, -0,12, -0,11, 0,42, 0,08) | (0,73, -0,06, 0,77, 1,58, 0, 0,98, 0), (1,44, -0,01, 0,95, 1,58, 0, 0,98, 0,02), (1,48, 0, 0,83, 1,59, 0, 0,86, 0,02), (1,59, 0, 0,86, 1,6, 0, 0,9, 0,02), (1,45, -0,01, 0,93, 1,48, 0, 0,83, 0,01), (1,44, -0,01, 0,97, 1,42, -0,02, 1,07, 0,01) | 0,83 | leib (0,14, 0,06, 0,75, 0,35, 0,06, 1,05, 0,17), (0,35, 0,06, 1,05, 0,5, 0,1, 1,2, 0,14), (0,57, 0,11, 1,35, 0,57, 0,11, 1,35, 0,11), (0,14, 0,14, 0,78, 0,48, 0,01, 0,56, 0,08), (0,16, -0,03, 0,75, -0,09, -0,1, 0,41, 0,08); spitze (0,7, -0,1, 0,56, 1,5, -0,11, 0,17, 0), (1,36, -0,11, 0,24, 1,5, -0,11, 0,17, 0,02), (1,32, -0,1, 0,13, 1,42, -0,11, 0,07, 0,02), (1,42, -0,11, 0,07, 1,45, -0,11, 0,1, 0,02), (1,36, -0,11, 0,21, 1,32, -0,1, 0,13, 0,01), (1,38, -0,11, 0,25, 1,42, -0,11, 0,34, 0,01); t 0,93 | -14,4 |

#### arena.form_je_art.held:FIGHTER:greatsword

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (0,19, 0,07, 0,55, 0,13, 0,16, 0,1, 0,06), (-0,09, -0,22, 0,51, -0,24, -0,07, 0,1, 0,06), (-0,01, -0,2, 1,38, -0,08, -0,32, 1,17, 0,06), (-0,08, -0,32, 1,17, 0,16, -0,3, 1,16, 0,05), (0,24, 0,14, 1,36, 0,29, 0,08, 1,12, 0,06), (0,29, 0,08, 1,12, 0,27, -0,15, 1,04, 0,05) | – | – |
| `haltung` | P2_IdleCombat | – | – |
| `koerper` | (-0,05, 0, 0,89, 0, 0, 1,25, 0,17), (0, 0, 1,25, 0,04, -0,01, 1,46, 0,14), (0,04, -0,01, 1,46, 0,07, -0,03, 1,54, 0,08), (0,07, -0,03, 1,64, 0,07, -0,03, 1,64, 0,11), (-0,05, 0,09, 0,91, 0,19, 0,07, 0,55, 0,08), (-0,05, -0,09, 0,91, -0,09, -0,22, 0,51, 0,08) | – | `regeln/arena.gd` |
| `stelle_s` | 0 | – | – |

| Eintrag | schild | waffe |
|---|---|---|
| kampf | – | (0,27, -0,28, 1,19, 0,19, -0,34, 2,43, 0,04) |

#### arena.form_je_art.held:FIGHTER:greatsword.angriffe

Gelesen in: `regeln/arena.gd`

| Eintrag | biss | leib | spitze | t | tief | winkel |
|---|---|---|---|---|---|---|
| Stab_sprung | nein | (-0,07, 0,16, 0,62, 0,09, 0,15, 0,95, 0,17), (0,09, 0,15, 0,95, 0,23, 0,16, 1,11, 0,14), (0,3, 0,17, 1,26, 0,3, 0,17, 1,26, 0,11), (-0,08, 0,25, 0,65, 0,33, 0,2, 0,54, 0,08), (-0,05, 0,07, 0,63, -0,11, -0,27, 0,38, 0,08) | (0,59, -0,02, 0,54, 1,82, 0, 0,41, 0) | 1,4 | leib (-0,07, 0,17, 0,62, 0,13, 0,15, 0,93, 0,17), (0,13, 0,15, 0,93, 0,3, 0,16, 1,06, 0,14), (0,37, 0,17, 1,2, 0,37, 0,17, 1,2, 0,11), (-0,08, 0,25, 0,66, 0,33, 0,21, 0,55, 0,08), (-0,03, 0,08, 0,62, -0,1, -0,25, 0,36, 0,08); spitze (0,54, 0,02, 0,43, 1,71, 0, 0,04, 0); t 1,43 | -3,7 |
| Stab_vor | nein | (0,09, 0,06, 0,76, 0,24, 0,1, 1,09, 0,17), (0,24, 0,1, 1,09, 0,36, 0,17, 1,26, 0,14), (0,41, 0,19, 1,42, 0,41, 0,19, 1,42, 0,11), (0,1, 0,15, 0,78, 0,43, 0,04, 0,54, 0,08), (0,11, -0,03, 0,78, -0,12, -0,11, 0,42, 0,08) | (0,73, -0,06, 0,77, 1,93, 0, 1,07, 0) | 0,83 | leib (0,14, 0,05, 0,75, 0,35, 0,06, 1,05, 0,17), (0,35, 0,06, 1,05, 0,5, 0,09, 1,2, 0,14), (0,57, 0,1, 1,35, 0,57, 0,1, 1,35, 0,11), (0,14, 0,14, 0,78, 0,48, 0,01, 0,56, 0,08), (0,16, -0,04, 0,75, -0,09, -0,1, 0,41, 0,08); spitze (0,7, -0,11, 0,56, 1,82, -0,13, 0,01, 0); t 0,93 | -15,1 |

#### arena.form_je_art.Goblin

Gelesen in: `regeln/arena.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0, 0, -0,34, -0,06, 0, 0,5, 0,2), (-0,06, 0, 0,5, -0,04, 0, 0,62, 0,2), (-0,04, 0, 0,62, -0,03, 0, 0,7, 0,2), (-0,03, 0, 0,7, 0, -0,02, 0,8, 0,2), (0, -0,02, 0,8, 0,05, -0,06, 0,96, 0,11), (0,05, -0,06, 0,96, 0,19, -0,12, 1,16, 0,11), (-0,06, 0, 0,5, -0,04, 0,08, 0,52, 0,11), (-0,06, 0, 0,5, -0,07, -0,08, 0,52, 0,11) | – | `regeln/arena.gd` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0, 0, -0,34, 0,02, -0,02, 0,37, 0,2), (0,02, -0,02, 0,37, 0,06, -0,04, 0,47, 0,2), (0,06, -0,04, 0,47, 0,09, -0,06, 0,55, 0,2), (0,09, -0,06, 0,55, 0,15, -0,04, 0,63, 0,2), (0,15, -0,04, 0,63, 0,24, -0,04, 0,78, 0,11), (0,24, -0,04, 0,78, 0,29, -0,03, 0,83, 0,11), (0,02, -0,02, 0,37, -0,02, 0,04, 0,42, 0,11), (0,02, -0,02, 0,37, 0,07, -0,08, 0,35, 0,11); spitze (0,93, -0,11, 0,37, 1,08, -0,88, 0,36, 0), (1,43, 0, 1,02, 1,43, 0, 1,02, 0); t 0,23 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Goblin-Schamane

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0, 0, -0,33, -0,06, 0, 0,49, 0,2), (-0,06, 0, 0,49, -0,04, 0, 0,6, 0,2), (-0,04, 0, 0,6, -0,03, 0, 0,68, 0,2), (-0,03, 0, 0,68, 0,01, -0,01, 0,77, 0,2), (0,01, -0,01, 0,77, 0,08, -0,03, 0,93, 0,11), (0,08, -0,03, 0,93, 0,2, -0,06, 1,12, 0,11), (-0,06, 0, 0,49, -0,04, 0,08, 0,51, 0,11), (-0,06, 0, 0,49, -0,07, -0,08, 0,51, 0,11) | – | `regeln/arena.gd` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0, 0, -0,33, 0,07, 0,05, 0,31, 0,2), (0,07, 0,05, 0,31, 0,13, 0,05, 0,4, 0,2), (0,13, 0,05, 0,4, 0,17, 0,05, 0,48, 0,2), (0,17, 0,05, 0,48, 0,23, -0,01, 0,54, 0,2), (0,23, -0,01, 0,54, 0,36, -0,09, 0,6, 0,11), (0,36, -0,09, 0,6, 0,4, -0,14, 0,61, 0,11), (0,07, 0,05, 0,31, 0,14, 0,09, 0,29, 0,11), (0,07, 0,05, 0,31, 0,02, 0,01, 0,36, 0,11); spitze (0,23, -0,5, 0,05, 1,47, 0,05, 0,99, 0), (1,47, 0, 1,03, 1,47, 0, 1,03, 0); t 0,17 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Goblin-Späher

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0, 0, -0,31, -0,06, 0, 0,53, 0,2), (-0,06, 0, 0,53, -0,04, 0, 0,64, 0,2), (-0,04, 0, 0,64, -0,03, 0, 0,72, 0,2), (-0,03, 0, 0,72, -0,01, -0,01, 0,83, 0,2), (-0,01, -0,01, 0,83, 0,04, -0,02, 0,99, 0,11), (0,04, -0,02, 0,99, 0,15, -0,05, 1,19, 0,11), (-0,06, 0, 0,53, -0,04, 0,08, 0,55, 0,11), (-0,06, 0, 0,53, -0,08, -0,08, 0,55, 0,11) | – | `regeln/arena.gd` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib –; spitze (0,74, 0, 0,94, 0,74, 0, 0,94, 0); t 0,5 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Grabhund

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,02, 0, 0,4, -0,16, 0, 0,62, 0,18), (-0,18, 0, 0,65, -0,18, 0,13, 0,65, 0,25), (-0,18, 0,17, 0,65, -0,16, 0,18, 0,39, 0,18), (-0,17, 0,17, 0,37, -0,25, 0,14, 0,24, 0,08), (-0,26, 0,14, 0,22, -0,22, 0,16, 0,11, 0,05), (-0,18, 0, 0,65, -0,18, -0,14, 0,65, 0,23), (-0,18, -0,17, 0,65, -0,16, -0,18, 0,39, 0,18), (-0,16, -0,18, 0,38, -0,26, -0,14, 0,23, 0,08), (-0,26, -0,14, 0,21, -0,21, -0,16, 0,11, 0,05), (-0,14, 0, 0,65, -0,08, 0, 0,66, 0,38), (-0,06, 0, 0,66, 0,09, 0, 0,67, 0,35), (0,1, 0, 0,67, 0,24, 0, 0,68, 0,3), (0,24, 0, 0,68, 0,36, 0, 0,69, 0,25), (0,43, 0,04, 0,74, 0,49, 0,13, 0,84, 0,24), (0,49, 0,13, 0,84, 0,57, 0,2, 0,64, 0,2), (0,57, 0,21, 0,63, 0,42, 0,29, 0,43, 0,22), (0,41, 0,29, 0,43, 0,44, 0,27, 0,21, 0,07), (0,44, 0,26, 0,2, 0,46, 0,25, 0,13, 0,05), (0,61, 0, 0,73, 0,66, 0, 0,74, 0,14), (0,67, 0, 0,74, 0,77, 0, 0,73, 0,24), (0,78, 0, 0,73, 0,86, 0, 0,71, 0,23), (0,43, -0,05, 0,75, 0,49, -0,13, 0,84, 0,29), (0,49, -0,13, 0,84, 0,57, -0,2, 0,65, 0,22), (0,57, -0,21, 0,63, 0,42, -0,29, 0,43, 0,2), (0,41, -0,29, 0,42, 0,44, -0,27, 0,25, 0,08), (0,45, -0,26, 0,17, 0,46, -0,25, 0,12, 0,05) | – | `regeln/arena.gd` |

#### arena.form_je_art.Grabhund.angriffe

Gelesen in: `regeln/arena.gd`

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
| `koerper` | (0, 0, 0, -0,12, 0,01, 1,32, 0,2), (-0,12, 0,01, 1,32, -0,08, 0, 1,51, 0,21), (-0,08, 0, 1,51, -0,09, 0, 1,66, 0,21), (-0,09, 0, 1,66, -0,06, -0,01, 1,86, 0,21), (-0,06, -0,01, 1,86, -0,04, -0,01, 2,17, 0,15), (-0,04, -0,01, 2,17, 0, -0,02, 2,28, 0,11), (-0,12, 0,01, 1,32, -0,08, 0,13, 1,36, 0,11), (-0,12, 0,01, 1,32, -0,14, -0,12, 1,36, 0,11) | – | `regeln/arena.gd` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0, 0, 0, -0,12, 0,02, 1,32, 0,2), (-0,12, 0,02, 1,32, -0,08, 0,01, 1,51, 0,21), (-0,08, 0,01, 1,51, -0,03, 0, 1,65, 0,21), (-0,03, 0, 1,65, 0,05, -0,01, 1,83, 0,21), (0,05, -0,01, 1,83, 0,17, -0,02, 2,12, 0,15), (0,17, -0,02, 2,12, 0,21, -0,03, 2,23, 0,11), (-0,12, 0,02, 1,32, -0,07, 0,14, 1,36, 0,11), (-0,12, 0,02, 1,32, -0,15, -0,11, 1,36, 0,11); spitze (1,58, -0,15, 1,6, 2,2, -0,17, 1,66, 0,03), (1,66, -0,15, 1,14, 1,72, -0,16, 1,14, 0,02), (1,72, -0,16, 1,14, 1,84, -0,16, 1,16, 0,02), (1,84, -0,16, 1,16, 1,9, -0,16, 1,17, 0,02), (1,9, -0,16, 1,17, 1,96, -0,16, 1,21, 0,02), (1,96, -0,16, 1,21, 2,03, -0,16, 1,17, 0,02), (2,03, -0,16, 1,17, 2,08, -0,17, 1,24, 0,02), (1,68, -0,15, 1,58, 1,72, -0,16, 1,14, 0,01), (1,67, -0,15, 1,64, 1,63, -0,15, 2,08, 0,01), (1,52, 0, 1,33, 1,52, 0, 1,33, 0); t 0,57 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Grimmzahn

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,5, 0, 0,98, -0,7, 0, 1,39, 0,42), (-0,88, 0,02, 1,74, -0,97, 0,26, 1,52, 0,36), (-0,97, 0,26, 1,51, -0,85, 0,28, 1,19, 0,29), (-0,87, 0,28, 1,14, -1,16, 0,24, 0,67, 0,19), (-1,16, 0,24, 0,65, -1,09, 0,29, 0,13, 0,09), (-1,08, 0,29, 0,12, -0,98, 0,29, 0,01, 0,17), (-0,88, -0,02, 1,74, -0,97, -0,26, 1,52, 0,35), (-0,97, -0,26, 1,51, -0,85, -0,28, 1,19, 0,26), (-0,87, -0,28, 1,14, -1,16, -0,24, 0,67, 0,19), (-1,16, -0,24, 0,65, -1,09, -0,29, 0,13, 0,09), (-1,08, -0,29, 0,12, -0,98, -0,29, 0,01, 0,17), (-0,87, 0, 1,75, -0,53, 0, 1,74, 0,44), (-0,51, 0, 1,74, -0,16, 0, 1,72, 0,44), (-0,15, 0, 1,72, 0,09, 0, 1,7, 0,51), (0,22, 0, 1,69, 0,53, 0, 1,71, 0,47), (0,59, 0, 1,71, 0,83, 0, 1,72, 0,5), (1,1, 0, 1,79, 1,15, 0, 1,81, 0,46), (1,23, 0, 1,84, 1,43, 0, 1,96, 0,38), (1,44, 0, 1,97, 1,63, 0, 2,09, 0,37), (1,72, 0, 2,1, 1,96, 0, 2,06, 0,28), (1,97, 0, 2,06, 2,34, 0, 1,94, 0,09), (1,97, 0, 2,05, 1,99, 0, 2,04, 0,06), (2, 0, 2,03, 2,09, 0, 2,02, 0,12), (2,1, 0, 2,02, 2,18, 0, 2, 0,12), (1,66, 0, 2,11, 2,07, 0, 2,46, 0,26), (2,07, 0, 2,46, 1,89, 0,16, 2,5, 0,22), (1,9, 0,18, 2,52, 1,93, 0,22, 2,58, 0,11), (2,07, 0, 2,46, 1,89, -0,16, 2,5, 0,22), (1,9, -0,18, 2,52, 1,93, -0,22, 2,58, 0,11), (0,94, 0,23, 1,7, 1,05, 0,3, 1,47, 0,31), (1,04, 0,3, 1,45, 0,82, 0,29, 1,1, 0,31), (0,82, 0,29, 1,1, 0,82, 0,27, 0,36, 0,14), (0,82, 0,27, 0,35, 0,85, 0,27, 0,1, 0,13), (0,94, -0,23, 1,7, 1,05, -0,3, 1,47, 0,31), (1,04, -0,3, 1,44, 0,88, -0,29, 1,08, 0,32), (0,87, -0,29, 1,06, 1,01, -0,27, 0,34, 0,14), (1,01, -0,27, 0,33, 1,11, -0,27, 0,1, 0,13) | – | `regeln/arena.gd` |

| Eintrag | Biss | schild | waffe |
|---|---|---|---|
| angriffe | biss ja; leib (-0,03, 0, 0,01, -0,61, -0,04, 1,55, 0,21), (-0,61, -0,04, 1,55, -0,24, -0,04, 1,55, 0,21), (-0,24, -0,04, 1,55, 0,12, -0,03, 1,55, 0,21), (0,12, -0,03, 1,55, 0,48, -0,03, 1,52, 0,21), (0,48, -0,03, 1,52, 0,84, -0,04, 1,51, 0,21), (0,84, -0,04, 1,51, 1,2, -0,03, 1,51, 0,21); spitze (1,74, -0,02, 1,62, 1,99, 0, 1,69, 0,13), (1,99, 0, 1,69, 2,3, 0,01, 1,7, 0,05), (2,3, 0,01, 1,7, 2,69, 0, 1,64, 0,05), (2,3, 0,01, 1,7, 2,34, 0,01, 1,68, 0,02), (2,34, 0,01, 1,68, 2,44, 0,01, 1,68, 0,02), (2,44, 0,01, 1,68, 2,53, 0,01, 1,67, 0,02), (1,99, 0, 1,69, 2,33, 0,13, 2,1, 0,11), (2,78, 0,04, 1,81, 2,78, 0,04, 1,81, 0), (1,6, 0,03, 1,91, 1,8, 0,08, 2,07, 0,13), (1,8, 0,08, 2,07, 2,11, 0,08, 2,14, 0,05), (2,11, 0,08, 2,14, 2,48, 0, 2,05, 0,05), (2,11, 0,08, 2,14, 2,14, 0,07, 2,12, 0,02), (2,14, 0,07, 2,12, 2,24, 0,06, 2,11, 0,02), (2,24, 0,06, 2,11, 2,33, 0,04, 2,09, 0,02), (1,8, 0,08, 2,07, 2,07, 0,28, 2,51, 0,11), (1,72, 0, 1,69, 1,96, 0,03, 1,8, 0,13), (1,96, 0,03, 1,8, 2,27, 0,04, 1,81, 0,05), (2,27, 0,04, 1,81, 2,66, 0, 1,75, 0,05), (2,27, 0,04, 1,81, 2,3, 0,03, 1,79, 0,02), (2,3, 0,03, 1,79, 2,41, 0,02, 1,79, 0,02), (2,41, 0,02, 1,79, 2,5, 0,02, 1,78, 0,02), (1,96, 0,03, 1,8, 2,3, 0,2, 2,19, 0,11), (1,74, -0,01, 1,65, 1,98, 0,01, 1,73, 0,13), (1,98, 0,01, 1,73, 2,3, 0,02, 1,74, 0,05), (2,3, 0,02, 1,74, 2,69, 0, 1,67, 0,05), (2,3, 0,02, 1,74, 2,33, 0,01, 1,71, 0,02), (2,33, 0,01, 1,71, 2,44, 0,02, 1,71, 0,02), (2,44, 0,02, 1,71, 2,52, 0,01, 1,7, 0,02), (1,98, 0,01, 1,73, 2,33, 0,16, 2,12, 0,11), (1,74, -0,02, 1,63, 1,99, 0, 1,7, 0,13), (1,99, 0, 1,7, 2,3, 0,01, 1,72, 0,05), (2,3, 0,01, 1,72, 2,69, 0, 1,66, 0,05), (2,3, 0,01, 1,72, 2,33, 0,01, 1,7, 0,02), (2,33, 0,01, 1,7, 2,44, 0,01, 1,7, 0,02), (2,44, 0,01, 1,7, 2,53, 0,01, 1,68, 0,02), (1,99, 0, 1,7, 2,33, 0,14, 2,11, 0,11), (1,69, -0,01, 1,59, 1,94, 0, 1,65, 0,13), (1,94, 0, 1,65, 2,26, 0,01, 1,64, 0,05), (2,26, 0,01, 1,64, 2,64, 0, 1,54, 0,05), (2,26, 0,01, 1,64, 2,29, 0,01, 1,61, 0,02), (2,29, 0,01, 1,61, 2,4, 0,01, 1,6, 0,02), (2,4, 0,01, 1,6, 2,48, 0,01, 1,58, 0,02), (1,94, 0, 1,65, 2,32, 0,1, 2,03, 0,11), (1,61, 0, 1,59, 1,86, 0,01, 1,67, 0,13), (1,86, 0,01, 1,67, 2,17, 0,01, 1,63, 0,05), (2,17, 0,01, 1,63, 2,54, 0,01, 1,5, 0,05), (2,17, 0,01, 1,63, 2,19, 0,01, 1,6, 0,02), (2,19, 0,01, 1,6, 2,3, 0,01, 1,58, 0,02), (2,3, 0,01, 1,58, 2,39, 0,01, 1,55, 0,02), (1,86, 0,01, 1,67, 2,27, 0,07, 2,02, 0,11), (1,43, 0,01, 1,84, 1,67, 0, 1,97, 0,13), (1,67, 0, 1,97, 1,96, 0, 1,87, 0,05), (1,96, 0, 1,87, 2,27, 0, 1,61, 0,05), (1,96, 0, 1,87, 1,98, 0, 1,83, 0,02), (1,98, 0, 1,83, 2,06, 0, 1,81, 0,02), (2,06, 0, 1,81, 2,13, 0, 1,73, 0,02), (1,67, 0, 1,97, 2,14, -0,01, 2,24, 0,11), (1,43, 0,03, 1,9, 1,67, 0,03, 2,02, 0,13), (1,67, 0,03, 2,02, 1,96, 0,03, 1,91, 0,05), (1,96, 0,03, 1,91, 2,25, 0,03, 1,64, 0,05), (1,96, 0,03, 1,91, 1,97, 0,03, 1,87, 0,02), (1,97, 0,03, 1,87, 2,06, 0,03, 1,85, 0,02), (2,06, 0,03, 1,85, 2,12, 0,03, 1,76, 0,02), (1,67, 0,03, 2,02, 2,16, 0,03, 2,27, 0,11), (1,43, 0,02, 1,85, 1,67, 0,02, 1,98, 0,13), (1,67, 0,02, 1,98, 1,96, 0,03, 1,88, 0,05), (1,96, 0,03, 1,88, 2,26, 0,03, 1,62, 0,05), (1,96, 0,03, 1,88, 1,98, 0,03, 1,84, 0,02), (1,98, 0,03, 1,84, 2,06, 0,03, 1,82, 0,02), (2,06, 0,03, 1,82, 2,13, 0,03, 1,74, 0,02), (1,67, 0,02, 1,98, 2,14, 0,03, 2,25, 0,11), (1,43, -0,02, 1,92, 1,67, -0,01, 2,04, 0,13), (1,67, -0,01, 2,04, 1,96, -0,01, 1,92, 0,05), (1,96, -0,01, 1,92, 2,25, -0,01, 1,65, 0,05), (1,96, -0,01, 1,92, 1,97, -0,01, 1,89, 0,02), (1,97, -0,01, 1,89, 2,06, -0,01, 1,86, 0,02), (2,06, -0,01, 1,86, 2,13, -0,01, 1,78, 0,02), (1,67, -0,01, 2,04, 2,16, -0,01, 2,29, 0,11); t 1 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Kobold

Gelesen in: `regeln/arena.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0, 0, -0,25, -0,06, 0,03, 0,35, 0,2), (-0,06, 0,03, 0,35, -0,06, 0,03, 0,44, 0,2), (-0,06, 0,03, 0,44, -0,07, 0,03, 0,5, 0,2), (-0,07, 0,03, 0,5, -0,04, 0,01, 0,57, 0,2), (-0,04, 0,01, 0,57, 0,02, -0,02, 0,69, 0,11), (0,02, -0,02, 0,69, 0,1, -0,08, 0,82, 0,11), (-0,06, 0,03, 0,35, -0,03, 0,09, 0,36, 0,11), (-0,06, 0,03, 0,35, -0,09, -0,03, 0,36, 0,11) | – | `regeln/arena.gd` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0, 0, -0,25, -0,02, -0,05, 0,27, 0,2), (-0,02, -0,05, 0,27, 0,03, 0, 0,33, 0,2), (0,03, 0, 0,33, 0,05, 0,03, 0,38, 0,2), (0,05, 0,03, 0,38, 0,12, 0,07, 0,41, 0,2), (0,12, 0,07, 0,41, 0,22, 0,13, 0,46, 0,11), (0,22, 0,13, 0,46, 0,26, 0,16, 0,47, 0,11), (-0,02, -0,05, 0,27, -0,05, 0,01, 0,27, 0,11), (-0,02, -0,05, 0,27, 0,03, -0,1, 0,29, 0,11); spitze (0,04, -0,3, 0,59, 1,6, 0, 0,56, 0), (1,6, 0, 0,55, 1,6, 0, 0,55, 0); t 0,33 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Krogg

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0, 0, 0, -0,15, 0,01, 1,41, 0,2), (-0,15, 0,01, 1,41, -0,1, 0, 1,6, 0,21), (-0,1, 0, 1,6, -0,08, -0,01, 1,77, 0,21), (-0,08, -0,01, 1,77, -0,01, -0,03, 1,96, 0,21), (-0,01, -0,03, 1,96, 0,07, -0,04, 2,29, 0,15), (0,07, -0,04, 2,29, 0,15, -0,06, 2,4, 0,11), (-0,15, 0,01, 1,41, -0,09, 0,14, 1,44, 0,11), (-0,15, 0,01, 1,41, -0,15, -0,14, 1,44, 0,11) | – | `regeln/arena.gd` |

#### arena.form_je_art.Krogg.angriffe

Gelesen in: `regeln/arena.gd`

| Eintrag | biss | leib | spitze | t |
|---|---|---|---|---|
| Hieb | nein | (0, 0, 0, -0,15, -0,03, 1,05, 0,2), (-0,15, -0,03, 1,05, -0,08, -0,02, 1,24, 0,21), (-0,08, -0,02, 1,24, -0,04, -0,02, 1,4, 0,21), (-0,04, -0,02, 1,4, 0,11, 0, 1,54, 0,21), (0,11, 0, 1,54, 0,37, 0,03, 1,76, 0,15), (0,37, 0,03, 1,76, 0,47, 0,07, 1,84, 0,11), (-0,15, -0,03, 1,05, -0,11, 0,11, 1,07, 0,11), (-0,15, -0,03, 1,05, -0,11, -0,17, 1,09, 0,11) | (1,55, 0,25, 1,13, 2,48, -0,05, 1,19, 0,03), (2,11, -0,07, 1,27, 2,19, -0,12, 1,29, 0,02), (2,19, -0,12, 1,29, 2,28, -0,16, 1,3, 0,02), (2,28, -0,16, 1,3, 2,39, -0,15, 1,28, 0,02), (2,33, -0,02, 1,19, 2,28, -0,16, 1,3, 0,01), (2,35, 0,02, 1,16, 2,4, 0,15, 1,06, 0,01), (2,3, 0, 1,15, 2,3, 0, 1,15, 0) | 0,33 |
| Prankenhieb | nein | (0, 0, 0, -0,15, 0,02, 1,16, 0,2), (-0,15, 0,02, 1,16, -0,1, -0,01, 1,36, 0,21), (-0,1, -0,01, 1,36, -0,07, -0,02, 1,52, 0,21), (-0,07, -0,02, 1,52, 0,07, -0,03, 1,67, 0,21), (0,07, -0,03, 1,67, 0,31, -0,07, 1,91, 0,15), (0,31, -0,07, 1,91, 0,41, -0,1, 1,99, 0,11), (-0,15, 0,02, 1,16, -0,09, 0,15, 1,21, 0,11), (-0,15, 0,02, 1,16, -0,14, -0,13, 1,19, 0,11) | (0,03, -0,75, 1,42, 0,88, -0,8, 1,9, 0,03), (0,53, -0,66, 1,84, 0,61, -0,65, 1,9, 0,02), (0,61, -0,65, 1,9, 0,69, -0,64, 1,95, 0,02), (0,69, -0,64, 1,95, 0,79, -0,68, 1,97, 0,02), (0,74, -0,77, 1,85, 0,69, -0,64, 1,95, 0,01), (0,76, -0,81, 1,81, 0,81, -0,94, 1,71, 0,01), (1,59, 0, 1,49, 1,59, 0, 1,49, 0) | 0,43 |

#### arena.form_je_art.Krogg.kampf

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schild` | – | – | – |
| `waffe` | – | – | – |

#### arena.form_je_art.Riesen-Hundertfüßer

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,39, 0, 0,07, -0,39, 0, 0,07, 0,02), (-0,4, 0,04, 0,1, -0,42, 0,07, 0,13, 0,03), (-0,43, 0,09, 0,13, -0,51, 0,15, 0,14, 0,16), (-0,38, -0,04, 0,07, -0,38, -0,05, 0,07, 0,02), (-0,38, -0,06, 0,08, -0,41, -0,11, 0,12, 0,02), (-0,42, -0,12, 0,12, -0,5, -0,18, 0,13, 0,02), (-0,33, -0,02, 0,06, -0,3, -0,02, 0,05, 0,06), (-0,26, 0,01, 0,04, -0,26, 0,01, 0,04, 0,01), (-0,26, 0,03, 0,05, -0,27, 0,08, 0,1, 0,04), (-0,27, 0,08, 0,1, -0,32, 0,15, 0,11, 0,02), (-0,27, -0,04, 0,04, -0,27, -0,06, 0,04, 0,04), (-0,28, -0,08, 0,06, -0,28, -0,09, 0,08, 0,04), (-0,29, -0,11, 0,1, -0,33, -0,18, 0,11, 0,02), (-0,21, -0,01, 0,04, -0,18, -0,01, 0,04, 0,05), (-0,15, 0,01, 0,04, -0,15, 0,02, 0,04, 0,04), (-0,15, 0,06, 0,07, -0,15, 0,07, 0,1, 0,04), (-0,16, 0,09, 0,1, -0,17, 0,15, 0,12, 0,02), (-0,15, -0,04, 0,04, -0,15, -0,05, 0,04, 0,05), (-0,15, -0,07, 0,05, -0,16, -0,1, 0,09, 0,05), (-0,16, -0,12, 0,1, -0,17, -0,19, 0,11, 0,02), (-0,1, -0,01, 0,04, -0,07, -0,02, 0,04, 0,05), (-0,05, 0, 0,04, -0,05, 0,02, 0,05, 0,05), (-0,05, 0,05, 0,05, -0,06, 0,07, 0,09, 0,04), (-0,06, 0,09, 0,11, -0,06, 0,15, 0,12, 0,02), (-0,04, -0,05, 0,04, -0,04, -0,05, 0,04, 0,05), (-0,04, -0,09, 0,06, -0,04, -0,11, 0,09, 0,04), (-0,04, -0,13, 0,1, -0,04, -0,19, 0,11, 0,02), (0,02, -0,02, 0,06, 0,04, -0,02, 0,06, 0,05), (0,06, -0,01, 0,07, 0,06, 0,04, 0,07, 0,04), (0,06, 0,05, 0,08, 0,06, 0,09, 0,11, 0,03), (0,06, 0,1, 0,12, 0,08, 0,18, 0,12, 0,02), (0,07, -0,04, 0,06, 0,07, -0,07, 0,06, 0,05), (0,07, -0,09, 0,07, 0,07, -0,12, 0,1, 0,04), (0,08, -0,14, 0,11, 0,09, -0,2, 0,11, 0,02), (0,13, -0,03, 0,08, 0,15, -0,03, 0,09, 0,05), (0,17, -0,02, 0,09, 0,17, 0,01, 0,1, 0,04), (0,19, 0,08, 0,11, 0,19, 0,08, 0,11, 0,01), (0,19, 0,09, 0,11, 0,23, 0,16, 0,1, 0,02), (0,17, -0,05, 0,09, 0,17, -0,08, 0,09, 0,05), (0,18, -0,1, 0,09, 0,19, -0,14, 0,12, 0,03), (0,19, -0,14, 0,12, 0,22, -0,21, 0,12, 0,02), (0,24, -0,03, 0,12, 0,27, -0,03, 0,13, 0,05), (0,27, -0,01, 0,13, 0,27, 0,02, 0,14, 0,04), (0,27, 0,03, 0,14, 0,27, 0,04, 0,14, 0,03), (0,29, 0,1, 0,15, 0,31, 0,17, 0,15, 0,02), (0,27, -0,05, 0,13, 0,27, -0,06, 0,12, 0,05), (0,32, -0,12, 0,17, 0,35, -0,18, 0,14, 0,02), (0,38, 0, 0,15, 0,38, 0,03, 0,15, 0,04), (0,38, 0,04, 0,15, 0,4, 0,09, 0,16, 0,04), (0,4, 0,1, 0,16, 0,43, 0,16, 0,13, 0,02), (0,38, -0,03, 0,15, 0,38, -0,06, 0,15, 0,04), (0,39, -0,09, 0,16, 0,42, -0,13, 0,17, 0,03), (0,43, -0,13, 0,17, 0,47, -0,18, 0,15, 0,02), (0,45, -0,01, 0,16, 0,45, -0,01, 0,16, 0,04), (0,5, 0, 0,14, 0,52, 0,01, 0,12, 0,03), (0,54, 0,02, 0,1, 0,6, 0,03, 0,13, 0,01), (0,51, -0,02, 0,13, 0,53, -0,03, 0,1, 0,03), (0,54, -0,03, 0,1, 0,6, -0,04, 0,13, 0,01), (0,5, 0,05, 0,16, 0,53, 0,11, 0,15, 0,03), (0,53, 0,11, 0,15, 0,59, 0,19, 0,12, 0,2), (0,49, -0,01, 0,16, 0,49, -0,04, 0,16, 0,01), (0,49, -0,05, 0,16, 0,52, -0,12, 0,16, 0,04), (0,53, -0,13, 0,16, 0,58, -0,22, 0,14, 0,01), (-0,42, -0,01, 0,08, -0,44, 0, 0,1, 0,03), (-0,53, 0,01, 0,13, -0,53, 0,01, 0,13, 0,01), (-0,41, -0,04, 0,08, -0,43, -0,06, 0,1, 0,04), (-0,51, -0,1, 0,13, -0,51, -0,1, 0,13, 0,01) | – | `regeln/arena.gd` |

| Eintrag | Biss | schild | waffe |
|---|---|---|---|
| angriffe | biss ja; leib (-0,33, -0,1, 0,05, -0,33, -0,1, 0,05, 0,16), (-0,21, -0,06, 0,05, -0,21, -0,06, 0,05, 0,16), (-0,11, -0,03, 0,06, -0,11, -0,03, 0,06, 0,16), (0, -0,01, 0,06, 0, -0,01, 0,06, 0,16), (0,11, 0,01, 0,07, 0,11, 0,01, 0,07, 0,16), (0,21, 0,02, 0,1, 0,21, 0,02, 0,1, 0,16), (0,31, 0,08, 0,1, 0,31, 0,08, 0,1, 0,16), (0,4, 0,11, 0,14, 0,4, 0,11, 0,14, 0,16); spitze (0,5, 0,15, 0,17, 0,53, 0,18, 0,1, 0,08), (0,53, 0,18, 0,1, 0,58, 0,22, 0,13, 0,08), (0,5, 0,15, 0,17, 0,54, 0,13, 0,11, 0,08), (0,54, 0,13, 0,11, 0,61, 0,16, 0,14, 0,08), (0,84, 0, 0,08, 0,84, 0, 0,08, 0), (0,39, 0,09, 0,32, 0,46, 0,12, 0,3, 0,08), (0,46, 0,12, 0,3, 0,53, 0,13, 0,34, 0,08), (0,39, 0,09, 0,32, 0,47, 0,07, 0,29, 0,08), (0,47, 0,07, 0,29, 0,51, 0,05, 0,35, 0,08), (0,47, 0,18, 0,18, 0,53, 0,23, 0,17, 0,08), (0,53, 0,23, 0,17, 0,49, 0,22, 0,23, 0,08), (0,47, 0,18, 0,18, 0,54, 0,19, 0,16, 0,08), (0,54, 0,19, 0,16, 0,56, 0,18, 0,24, 0,08), (0,49, 0,19, 0,14, 0,54, 0,17, 0,08, 0,08), (0,54, 0,17, 0,08, 0,55, 0,24, 0,1, 0,08), (0,49, 0,19, 0,14, 0,56, 0,15, 0,12, 0,08), (0,56, 0,15, 0,12, 0,6, 0,21, 0,14, 0,08), (0,5, 0,17, 0,14, 0,53, 0,18, 0,07, 0,08), (0,53, 0,18, 0,07, 0,57, 0,23, 0,1, 0,08), (0,5, 0,17, 0,14, 0,55, 0,14, 0,08, 0,08), (0,55, 0,14, 0,08, 0,6, 0,18, 0,12, 0,08), (0,49, 0,12, 0,22, 0,52, 0,16, 0,16, 0,08), (0,52, 0,16, 0,16, 0,58, 0,2, 0,18, 0,08), (0,49, 0,12, 0,22, 0,53, 0,12, 0,16, 0,08), (0,53, 0,12, 0,16, 0,6, 0,13, 0,19, 0,08), (0,43, 0,09, 0,33, 0,48, 0,13, 0,29, 0,08), (0,48, 0,13, 0,29, 0,55, 0,15, 0,31, 0,08), (0,43, 0,09, 0,33, 0,49, 0,08, 0,27, 0,08), (0,49, 0,08, 0,27, 0,55, 0,07, 0,32, 0,08), (0,4, 0,08, 0,36, 0,46, 0,12, 0,33, 0,08), (0,46, 0,12, 0,33, 0,53, 0,13, 0,36, 0,08), (0,4, 0,08, 0,36, 0,46, 0,07, 0,31, 0,08), (0,46, 0,07, 0,31, 0,52, 0,05, 0,36, 0,08), (0,53, 0,11, 0,09, 0,6, 0,15, 0,09, 0,08), (0,6, 0,15, 0,09, 0,66, 0,19, 0,08, 0,08), (0,53, 0,11, 0,09, 0,61, 0,11, 0,09, 0,08), (0,61, 0,11, 0,09, 0,68, 0,12, 0,12, 0,08), (0,53, 0,09, 0,05, 0,59, 0,14, 0,05, 0,08), (0,59, 0,14, 0,05, 0,64, 0,19, 0,05, 0,08), (0,53, 0,09, 0,05, 0,61, 0,1, 0,06, 0,08), (0,61, 0,1, 0,06, 0,68, 0,11, 0,07, 0,08), (0,54, 0,08, 0,09, 0,61, 0,13, 0,09, 0,08), (0,61, 0,13, 0,09, 0,65, 0,17, 0,12, 0,08), (0,54, 0,08, 0,09, 0,62, 0,08, 0,09, 0,08), (0,62, 0,08, 0,09, 0,69, 0,06, 0,08, 0,08), (0,53, 0,11, 0,06, 0,6, 0,14, 0,06, 0,08), (0,6, 0,14, 0,06, 0,67, 0,17, 0,07, 0,08), (0,53, 0,11, 0,06, 0,6, 0,09, 0,05, 0,08), (0,6, 0,09, 0,05, 0,68, 0,08, 0,05, 0,08); t 0,77 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Riesenegel

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0,29, 0, 0,14, 0,14, 0, 0,14, 0,24), (0,13, 0, 0,14, -0,12, -0,04, 0,13, 0,23), (0,38, 0, 0,15, 0,32, 0, 0,17, 0,07), (0,38, 0, 0,15, 0,32, 0,02, 0,14, 0,13), (0,38, 0, 0,15, 0,32, -0,02, 0,14, 0,13) | – | `regeln/arena.gd` |

| Eintrag | Biss | schild | waffe |
|---|---|---|---|
| angriffe | biss ja; leib –; ohne_weg ja; spitze (0,6, -0,07, 0,12, 0,6, 0,07, 0,12, 0); t 0,43 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Riesenfledermaus

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,06, 0, 0,38, -0,07, 0, 0,41, 0,05), (-0,07, 0, 0,44, -0,05, 0, 0,52, 0,08), (-0,05, 0, 0,52, 0, 0, 0,65, 0,09), (0,02, 0, 0,7, 0,04, 0, 0,74, 0,09), (0,04, 0, 0,74, 0,07, 0, 0,78, 0,07), (0,1, 0, 0,78, 0,15, 0, 0,77, 0,07), (0,08, 0,01, 0,8, 0,12, 0,05, 0,89, 0,06), (0,08, -0,01, 0,8, 0,12, -0,05, 0,89, 0,07), (0,11, 0, 0,81, 0,14, 0, 0,82, 0,03), (0,01, 0, 0,67, 0,03, 0,06, 0,7, 0,09), (0,03, 0,06, 0,7, -0,05, 0,25, 0,72, 0,08), (-0,04, 0,28, 0,72, 0,03, 0,52, 0,72, 0,09), (0,04, 0,54, 0,72, 0,04, 0,55, 0,72, 0,01), (0,04, 0,54, 0,72, 0,04, 0,56, 0,72, 0,01), (0,04, 0,56, 0,72, 0,04, 0,65, 0,72, 0,06), (0,03, 0,56, 0,72, 0,02, 0,69, 0,67, 0,01), (0,04, 0,56, 0,72, -0,02, 0,62, 0,57, 0,02), (0,04, 0,56, 0,72, -0,01, 0,51, 0,56, 0,01), (0,01, 0, 0,67, 0,03, -0,06, 0,7, 0,08), (0,03, -0,06, 0,7, -0,05, -0,25, 0,72, 0,07), (-0,04, -0,27, 0,72, 0,03, -0,52, 0,72, 0,09), (0,04, -0,54, 0,72, 0,04, -0,55, 0,72, 0,01), (0,04, -0,54, 0,72, 0,04, -0,56, 0,72, 0,01), (0,04, -0,56, 0,72, 0,04, -0,65, 0,72, 0,06), (0,03, -0,56, 0,72, 0,02, -0,69, 0,67, 0,02), (0,03, -0,56, 0,72, -0,02, -0,62, 0,57, 0,02), (0,03, -0,55, 0,72, -0,01, -0,51, 0,56, 0,01), (-0,07, 0,01, 0,43, -0,07, 0,04, 0,45, 0,06), (-0,08, 0,05, 0,45, -0,12, 0,08, 0,38, 0,04), (-0,12, 0,09, 0,37, -0,11, 0,09, 0,29, 0,02), (-0,07, -0,01, 0,43, -0,07, -0,05, 0,45, 0,06), (-0,08, -0,05, 0,45, -0,12, -0,08, 0,38, 0,04), (-0,12, -0,09, 0,37, -0,11, -0,09, 0,3, 0,02) | – | `regeln/arena.gd` |

| Eintrag | Biss | schild | waffe |
|---|---|---|---|
| angriffe | biss ja; leib –; spitze (0,1, -0,01, 0,61, 0,12, -0,01, 0,67, 0,1), (0,12, -0,01, 0,67, 0,17, -0,02, 0,73, 0,05), (0,33, 0, 0,76, 0,33, 0, 0,76, 0), (0,04, 0, 0,74, 0,07, -0,01, 0,79, 0,1), (0,07, -0,01, 0,79, 0,13, -0,02, 0,84, 0,05), (0,04, 0, 0,76, 0,07, -0,01, 0,81, 0,1), (0,07, -0,01, 0,81, 0,13, -0,02, 0,86, 0,05), (0,04, 0, 0,79, 0,07, -0,01, 0,84, 0,1), (0,07, -0,01, 0,84, 0,14, -0,02, 0,88, 0,05), (0,09, -0,01, 0,65, 0,1, -0,01, 0,7, 0,1), (0,1, -0,01, 0,7, 0,16, -0,02, 0,76, 0,05), (0,06, -0,01, 0,71, 0,08, -0,01, 0,76, 0,1), (0,08, -0,01, 0,76, 0,15, -0,02, 0,81, 0,05), (0,04, -0,01, 0,74, 0,07, -0,01, 0,78, 0,1), (0,07, -0,01, 0,78, 0,14, -0,02, 0,83, 0,05), (-0,19, 0,02, 0,72, -0,17, 0,02, 0,77, 0,1), (-0,17, 0,02, 0,77, -0,1, 0,01, 0,81, 0,05), (-0,19, 0,02, 0,75, -0,17, 0,02, 0,8, 0,1), (-0,17, 0,02, 0,8, -0,1, 0,01, 0,85, 0,05), (-0,17, 0,02, 0,77, -0,1, 0,01, 0,82, 0,05), (-0,19, 0,02, 0,68, -0,17, 0,02, 0,73, 0,1), (-0,17, 0,02, 0,73, -0,1, 0,01, 0,77, 0,05); t 0,3 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Riesenratte

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0,03, -0,11, 0,07, -0,08, -0,11, 0,28, 0,15), (-0,13, -0,07, 0,39, -0,13, -0,02, 0,39, 0,24), (-0,13, 0, 0,37, -0,09, 0,12, 0,13, 0,15), (-0,09, 0,13, 0,13, -0,27, 0,11, 0,16, 0,14), (-0,28, 0,11, 0,15, -0,26, 0,14, 0,08, 0,04), (-0,13, -0,11, 0,39, -0,13, -0,2, 0,39, 0,24), (-0,13, -0,22, 0,37, -0,09, -0,34, 0,13, 0,17), (-0,09, -0,34, 0,13, -0,28, -0,33, 0,17, 0,14), (-0,28, -0,33, 0,16, -0,26, -0,36, 0,08, 0,05), (-0,1, -0,11, 0,38, -0,03, -0,11, 0,36, 0,16), (0,07, -0,11, 0,35, 0,25, -0,11, 0,34, 0,18), (0,33, -0,1, 0,33, 0,4, -0,09, 0,33, 0,14), (0,45, -0,03, 0,31, 0,45, 0,02, 0,29, 0,13), (0,45, 0,03, 0,29, 0,35, 0,1, 0,12, 0,15), (0,34, 0,1, 0,11, 0,5, 0,13, 0,08, 0,05), (0,33, -0,12, 0,33, 0,4, -0,13, 0,33, 0,14), (0,45, -0,16, 0,32, 0,45, -0,24, 0,3, 0,21), (0,45, -0,25, 0,28, 0,34, -0,32, 0,11, 0,16), (0,35, -0,32, 0,11, 0,5, -0,35, 0,08, 0,05), (0,32, -0,11, 0,34, 0,47, -0,11, 0,34, 0,16), (0,55, -0,11, 0,35, 0,66, -0,11, 0,4, 0,2), (0,03, -0,04, 0,06, 0,03, 0,19, 0,06, 0,15) | – | `regeln/arena.gd` |

#### arena.form_je_art.Riesenratte.angriffe

Gelesen in: `regeln/arena.gd`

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
| `koerper` | (-0,01, 0, 0,14, -0,03, 0, 0,21, 0,06), (-0,05, 0, 0,25, -0,09, 0, 0,24, 0,07), (-0,13, 0, 0,24, -0,22, 0, 0,26, 0,14), (-0,28, 0, 0,26, -0,28, 0, 0,26, 0,18), (-0,36, 0, 0,26, -0,46, 0,03, 0,24, 0,13), (-0,36, 0, 0,26, -0,45, -0,03, 0,24, 0,15), (-0,04, 0, 0,25, -0,04, 0, 0,25, 0,07), (-0,01, 0, 0,25, 0,07, 0, 0,25, 0,1), (0,09, 0, 0,25, 0,19, 0,01, 0,24, 0,09), (0,1, 0, 0,24, 0,19, -0,02, 0,24, 0,08), (0,13, 0,07, 0,23, 0,16, 0,11, 0,22, 0,03), (0,19, 0,13, 0,25, 0,3, 0,19, 0,44, 0,03), (0,3, 0,19, 0,44, 0,43, 0,23, 0,43, 0,02), (0,43, 0,23, 0,43, 0,63, 0,29, 0,36, 0,02), (0,09, 0,06, 0,23, 0,11, 0,15, 0,21, 0,06), (0,11, 0,15, 0,22, 0,22, 0,31, 0,41, 0,03), (0,22, 0,31, 0,41, 0,29, 0,41, 0,35, 0,02), (0,29, 0,41, 0,35, 0,38, 0,54, 0,21, 0,02), (0,06, 0,03, 0,24, 0,03, 0,16, 0,21, 0,1), (0,03, 0,16, 0,22, 0,03, 0,35, 0,41, 0,03), (0,03, 0,35, 0,41, 0,03, 0,47, 0,35, 0,02), (0,03, 0,47, 0,35, 0,03, 0,64, 0,21, 0,02), (0,04, 0,04, 0,24, -0,05, 0,12, 0,21, 0,06), (-0,05, 0,12, 0,21, -0,22, 0,22, 0,41, 0,1), (-0,22, 0,22, 0,41, -0,33, 0,28, 0,38, 0,03), (-0,33, 0,28, 0,38, -0,49, 0,38, 0,27, 0,03), (0,13, -0,07, 0,23, 0,16, -0,11, 0,22, 0,03), (0,17, -0,11, 0,22, 0,28, -0,24, 0,43, 0,03), (0,28, -0,24, 0,43, 0,38, -0,32, 0,41, 0,02), (0,38, -0,32, 0,41, 0,54, -0,44, 0,32, 0,02), (0,09, -0,06, 0,23, 0,11, -0,15, 0,21, 0,06), (0,11, -0,15, 0,22, 0,22, -0,31, 0,41, 0,03), (0,22, -0,31, 0,41, 0,29, -0,41, 0,35, 0,02), (0,29, -0,41, 0,35, 0,38, -0,54, 0,21, 0,02), (0,06, -0,03, 0,24, 0,03, -0,16, 0,21, 0,1), (0,03, -0,16, 0,22, 0,03, -0,35, 0,41, 0,03), (0,03, -0,35, 0,41, 0,03, -0,47, 0,35, 0,02), (0,03, -0,47, 0,35, 0,03, -0,64, 0,21, 0,02), (0,04, -0,04, 0,24, -0,05, -0,12, 0,22, 0,06), (-0,05, -0,12, 0,21, -0,21, -0,23, 0,41, 0,08), (-0,21, -0,23, 0,41, -0,32, -0,29, 0,38, 0,03), (-0,32, -0,29, 0,38, -0,48, -0,39, 0,27, 0,02), (0,11, 0,02, 0,24, 0,2, 0,06, 0,21, 0,05), (0,2, 0,06, 0,22, 0,24, 0,08, 0,25, 0,11), (0,24, 0,08, 0,25, 0,31, 0,11, 0,26, 0,1), (0,11, -0,02, 0,24, 0,2, -0,06, 0,21, 0,04), (0,2, -0,06, 0,22, 0,24, -0,08, 0,25, 0,11), (0,24, -0,08, 0,25, 0,31, -0,12, 0,27, 0,1) | – | `regeln/arena.gd` |

#### arena.form_je_art.Riesenspinne.angriffe

Gelesen in: `regeln/arena.gd`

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

#### arena.form_je_art.Tiefwaldspinne

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,014, 0, 0,189, -0,041, 0, 0,284, 0,081), (-0,068, 0, 0,338, -0,121, 0, 0,324, 0,095), (-0,176, 0, 0,324, -0,297, 0, 0,351, 0,189), (-0,378, 0, 0,351, -0,378, 0, 0,351, 0,243), (-0,486, 0, 0,351, -0,621, 0,041, 0,324, 0,176), (-0,486, 0, 0,351, -0,608, -0,041, 0,324, 0,203), (-0,054, 0, 0,338, -0,054, 0, 0,338, 0,095), (-0,014, 0, 0,338, 0,095, 0, 0,338, 0,135), (0,121, 0, 0,338, 0,257, 0,014, 0,324, 0,121), (0,135, 0, 0,324, 0,257, -0,027, 0,324, 0,108), (0,176, 0,095, 0,311, 0,216, 0,149, 0,297, 0,041), (0,257, 0,176, 0,338, 0,405, 0,257, 0,594, 0,041), (0,405, 0,257, 0,594, 0,581, 0,311, 0,581, 0,027), (0,581, 0,311, 0,581, 0,851, 0,392, 0,486, 0,027), (0,121, 0,081, 0,311, 0,149, 0,203, 0,284, 0,081), (0,149, 0,203, 0,297, 0,297, 0,419, 0,553, 0,041), (0,297, 0,419, 0,553, 0,392, 0,553, 0,472, 0,027), (0,392, 0,553, 0,472, 0,513, 0,729, 0,284, 0,027), (0,081, 0,041, 0,324, 0,041, 0,216, 0,284, 0,135), (0,041, 0,216, 0,297, 0,041, 0,472, 0,553, 0,041), (0,041, 0,472, 0,553, 0,041, 0,634, 0,472, 0,027), (0,041, 0,634, 0,472, 0,041, 0,864, 0,284, 0,027), (0,054, 0,054, 0,324, -0,068, 0,162, 0,284, 0,081), (-0,068, 0,162, 0,284, -0,297, 0,297, 0,553, 0,135), (-0,297, 0,297, 0,553, -0,446, 0,378, 0,513, 0,041), (-0,446, 0,378, 0,513, -0,661, 0,513, 0,365, 0,041), (0,176, -0,095, 0,311, 0,216, -0,149, 0,297, 0,041), (0,23, -0,149, 0,297, 0,378, -0,324, 0,581, 0,041), (0,378, -0,324, 0,581, 0,513, -0,432, 0,553, 0,027), (0,513, -0,432, 0,553, 0,729, -0,594, 0,432, 0,027), (0,121, -0,081, 0,311, 0,149, -0,203, 0,284, 0,081), (0,149, -0,203, 0,297, 0,297, -0,419, 0,553, 0,041), (0,297, -0,419, 0,553, 0,392, -0,553, 0,472, 0,027), (0,392, -0,553, 0,472, 0,513, -0,729, 0,284, 0,027), (0,081, -0,041, 0,324, 0,041, -0,216, 0,284, 0,135), (0,041, -0,216, 0,297, 0,041, -0,472, 0,553, 0,041), (0,041, -0,472, 0,553, 0,041, -0,634, 0,472, 0,027), (0,041, -0,634, 0,472, 0,041, -0,864, 0,284, 0,027), (0,054, -0,054, 0,324, -0,068, -0,162, 0,297, 0,081), (-0,068, -0,162, 0,284, -0,284, -0,311, 0,553, 0,108), (-0,284, -0,311, 0,553, -0,432, -0,392, 0,513, 0,041), (-0,432, -0,392, 0,513, -0,648, -0,527, 0,365, 0,027), (0,149, 0,027, 0,324, 0,27, 0,081, 0,284, 0,068), (0,27, 0,081, 0,297, 0,324, 0,108, 0,338, 0,149), (0,324, 0,108, 0,338, 0,419, 0,149, 0,351, 0,135), (0,149, -0,027, 0,324, 0,27, -0,081, 0,284, 0,054), (0,27, -0,081, 0,297, 0,324, -0,108, 0,338, 0,149), (0,324, -0,108, 0,338, 0,419, -0,162, 0,365, 0,135) | – | `regeln/arena.gd` |

#### arena.form_je_art.Tiefwaldspinne.angriffe

Gelesen in: `regeln/arena.gd`

| Eintrag | biss | leib | ohne_weg | spitze | t |
|---|---|---|---|---|---|
| Biss | ja | – | ja | (0,851, -0,203, 0,324, 0,851, 0,203, 0,324, 0) | 0,4 |
| Bisskette | ja | – | ja | (0,851, -0,203, 0,324, 0,851, 0,203, 0,324, 0) | 1,4 |
| Sprungbiss | ja | – | ja | (0,648, -0,176, 0,648, 0,648, 0,176, 0,648, 0) | 0,53 |

#### arena.form_je_art.Tiefwaldspinne.kampf

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schild` | – | – | – |
| `waffe` | – | – | – |

#### arena.form_je_art.Skelett:schild

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (-0,05, 0,05, 1,21, -0,06, 0,07, 0,61, 0,11), (-0,06, -0,17, 1,21, -0,05, -0,19, 0,61, 0,11), (-0,06, 0,07, 0,61, -0,11, 0,09, 0,14, 0,08), (-0,05, -0,19, 0,61, -0,09, -0,2, 0,14, 0,08) | – | – |
| `haltung` | Stehen | – | – |
| `koerper` | (-0,06, -0,07, 1,21, -0,06, -0,07, 1,21, 0,08), (-0,06, -0,07, 1,21, -0,05, 0,05, 1,21, 0,08), (-0,06, -0,07, 1,21, -0,06, -0,18, 1,21, 0,08), (-0,06, -0,07, 1,21, -0,06, -0,07, 1,34, 0,07), (-0,06, -0,07, 1,34, -0,06, -0,06, 1,53, 0,04), (-0,06, -0,06, 1,53, -0,06, -0,07, 1,72, 0,12), (-0,06, -0,07, 1,72, -0,06, -0,07, 1,91, 0,17), (-0,06, -0,07, 1,91, -0,04, -0,07, 1,99, 0,09), (-0,04, -0,07, 1,99, -0,04, -0,07, 2,07, 0,13) | – | `regeln/arena.gd` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0,06, -0,01, 1,18, 0,07, -0,01, 1,31, 0,21), (0,07, -0,01, 1,31, 0,1, 0,03, 1,49, 0,21), (0,1, 0,03, 1,49, 0,13, 0,08, 1,68, 0,21); spitze (1,61, 0, 1,48, 1,61, 0, 1,48, 0); t 0,53 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Skelett:schwert

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (-0,05, 0,05, 1,24, -0,06, 0,07, 0,62, 0,11), (-0,06, -0,18, 1,24, -0,05, -0,19, 0,62, 0,11), (-0,06, 0,07, 0,62, -0,11, 0,09, 0,14, 0,08), (-0,05, -0,19, 0,62, -0,09, -0,2, 0,14, 0,08) | – | – |
| `haltung` | Stehen | – | – |
| `koerper` | (-0,06, -0,07, 1,24, -0,06, -0,07, 1,24, 0,08), (-0,06, -0,07, 1,24, -0,05, 0,05, 1,24, 0,08), (-0,06, -0,07, 1,24, -0,06, -0,18, 1,24, 0,08), (-0,06, -0,07, 1,24, -0,06, -0,07, 1,37, 0,07), (-0,06, -0,07, 1,37, -0,06, -0,06, 1,56, 0,04), (-0,06, -0,06, 1,56, -0,06, -0,07, 1,76, 0,12), (-0,06, -0,07, 1,76, -0,06, -0,07, 1,96, 0,17), (-0,06, -0,07, 1,96, -0,04, -0,07, 2,04, 0,09), (-0,04, -0,07, 2,04, -0,04, -0,07, 2,12, 0,13) | – | `regeln/arena.gd` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0,06, -0,02, 1,21, 0,07, -0,01, 1,34, 0,21), (0,07, -0,01, 1,34, 0,1, 0,03, 1,53, 0,21), (0,1, 0,03, 1,53, 0,14, 0,08, 1,71, 0,21); spitze (1,65, 0, 1,5, 1,65, 0, 1,5, 0); t 0,53 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Skelett:speer

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (-0,05, 0,14, 1,26, -0,06, 0,16, 0,63, 0,11), (-0,06, -0,09, 1,26, -0,05, -0,1, 0,63, 0,11), (-0,06, 0,16, 0,63, -0,12, 0,18, 0,14, 0,08), (-0,05, -0,1, 0,63, -0,09, -0,11, 0,14, 0,08) | – | – |
| `haltung` | Stehen | – | – |
| `koerper` | (-0,06, 0,03, 1,26, -0,06, 0,03, 1,26, 0,08), (-0,06, 0,03, 1,26, -0,05, 0,14, 1,26, 0,08), (-0,06, 0,03, 1,26, -0,06, -0,09, 1,26, 0,08), (-0,06, 0,03, 1,26, -0,06, 0,03, 1,39, 0,07), (-0,06, 0,03, 1,39, -0,06, 0,03, 1,59, 0,04), (-0,06, 0,03, 1,59, -0,06, 0,03, 1,79, 0,12), (-0,06, 0,03, 1,79, -0,06, 0,03, 1,99, 0,17), (-0,06, 0,03, 1,99, -0,04, 0,02, 2,07, 0,09), (-0,04, 0,02, 2,07, -0,03, 0,02, 2,15, 0,13) | – | `regeln/arena.gd` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0,03, 0,07, 1,23, 0,04, 0,07, 1,36, 0,21), (0,04, 0,07, 1,36, 0,08, 0,12, 1,55, 0,21), (0,08, 0,12, 1,55, 0,12, 0,16, 1,74, 0,21); spitze (1,74, 0, 1,57, 1,74, 0, 1,57, 0); t 0,53 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Säureschnecke

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (0,18, 0, 0,05, 0,18, 0, 0,18, 0,33), (0,41, 0, 0,3, 0,52, 0, 0,3, 0,34), (0,53, 0, 0,3, 0,63, 0, 0,3, 0,31), (0,64, 0, 0,3, 0,72, 0, 0,31, 0,24), (0,77, 0, 0,31, 0,78, 0, 0,31, 0,17), (0,9, 0,14, 0,23, 0,91, 0,17, 0,22, 0,2), (0,91, 0,1, 0,33, 0,93, 0,15, 0,35, 0,17), (0,93, 0,05, 0,39, 0,97, 0,07, 0,44, 0,1), (0,9, -0,14, 0,23, 0,91, -0,17, 0,22, 0,2), (0,91, -0,1, 0,33, 0,93, -0,15, 0,35, 0,17), (0,93, -0,05, 0,39, 0,97, -0,07, 0,44, 0,11), (0,89, 0, 0,26, 0,94, 0, 0,15, 0,05), (0,94, 0, 0,14, 1, 0, 0,11, 0,07), (1,01, 0, 0,1, 1,07, 0, 0,07, 0,09), (1, 0,08, 0,33, 1,02, 0,09, 0,33, 0,05), (0,93, 0,05, 0,28, 0,99, 0,1, 0,26, 0,05), (0,91, 0,04, 0,27, 0,98, 0,11, 0,18, 0,05), (0,91, 0,05, 0,23, 0,96, 0,12, 0,14, 0,22), (1, -0,08, 0,33, 1,02, -0,09, 0,33, 0,05), (0,93, -0,05, 0,29, 0,99, -0,1, 0,26, 0,05), (0,91, -0,04, 0,27, 0,98, -0,11, 0,18, 0,05), (0,91, -0,05, 0,23, 0,96, -0,12, 0,14, 0,22), (0,95, 0, 0,31, 1, 0, 0,3, 0,04), (1,02, 0, 0,3, 1,16, 0, 0,32, 0,06), (1,16, 0, 0,32, 1,26, 0, 0,33, 0,03), (1,27, 0, 0,33, 1,37, 0, 0,34, 0,03), (1,38, 0, 0,34, 1,47, 0, 0,35, 0,03), (1,47, 0, 0,35, 1,55, 0, 0,36, 0,03), (1,56, 0, 0,36, 1,63, 0, 0,38, 0,03), (1,47, 0, 0,35, 1,55, 0,02, 0,35, 0,03), (1,56, 0,02, 0,34, 1,62, 0,03, 0,33, 0,03), (1,62, 0,03, 0,33, 1,68, 0,04, 0,32, 0,03), (1,48, 0, 0,35, 1,55, -0,02, 0,35, 0,04), (1,56, -0,02, 0,34, 1,62, -0,03, 0,33, 0,03), (1,62, -0,03, 0,33, 1,68, -0,04, 0,32, 0,04), (0,32, 0,1, 0,37, 0,35, 0,23, 0,45, 0,25), (0,32, -0,1, 0,37, 0,35, -0,23, 0,45, 0,25), (0,25, 0,1, 0,55, 0,25, 0,11, 0,57, 0,09), (0,25, 0,11, 0,57, 0,24, 0,12, 0,62, 0,06), (0,23, -0,08, 0,51, 0,25, -0,11, 0,57, 0,11), (0,25, -0,11, 0,57, 0,24, -0,12, 0,62, 0,06), (0,06, 0, 0,3, 0,02, 0, 0,3, 0,27), (0,01, 0, 0,3, -0,15, 0, 0,28, 0,27), (-0,16, 0, 0,28, -0,32, 0, 0,26, 0,36), (-0,33, 0, 0,26, -0,48, 0, 0,24, 0,31), (-0,5, 0, 0,24, -0,65, 0, 0,21, 0,28), (-0,66, 0, 0,21, -0,82, 0, 0,18, 0,23), (0,12, 0,07, 0,42, 0,08, 0,14, 0,53, 0,21), (0,07, 0,14, 0,53, 0,06, 0,16, 0,58, 0,07), (0,12, -0,07, 0,42, 0,08, -0,14, 0,53, 0,21), (0,07, -0,14, 0,53, 0,06, -0,16, 0,58, 0,07) | – | `regeln/arena.gd` |

| Eintrag | Biss | schild | waffe |
|---|---|---|---|
| angriffe | biss ja; leib –; spitze (0,76, 0,03, 0,4, 0,88, 0,03, 0,4, 0,08), (0,88, 0,03, 0,4, 0,95, 0,04, 0,22, 0,04), (0,95, 0,04, 0,22, 1, 0,04, 0,17, 0,04), (1, 0,04, 0,17, 1,04, 0,04, 0,11, 0,04), (0,88, 0,03, 0,4, 1,02, 0,04, 0,39, 0,02), (1,02, 0,04, 0,39, 1,17, 0,05, 0,45, 0,02), (1,17, 0,05, 0,45, 1,28, 0,05, 0,49, 0,02), (1,28, 0,05, 0,49, 1,4, 0,05, 0,53, 0,02), (1,4, 0,05, 0,53, 1,5, 0,06, 0,57, 0,02), (1,5, 0,06, 0,57, 1,6, 0,06, 0,61, 0,02), (1,6, 0,06, 0,61, 1,69, 0,06, 0,65, 0,02), (1,5, 0,06, 0,57, 1,6, 0,08, 0,59, 0,02), (1,6, 0,08, 0,59, 1,67, 0,1, 0,6, 0,02), (1,67, 0,1, 0,6, 1,75, 0,11, 0,6, 0,02), (1,5, 0,06, 0,57, 1,6, 0,04, 0,59, 0,02), (1,6, 0,04, 0,59, 1,67, 0,03, 0,6, 0,02), (1,67, 0,03, 0,6, 1,75, 0,02, 0,6, 0,02), (1,87, -0,07, 0,6, 1,87, -0,07, 0,6, 0), (0,75, 0,03, 0,31, 0,87, 0,03, 0,31, 0,08), (0,87, 0,03, 0,31, 0,94, 0,04, 0,14, 0,04), (0,94, 0,04, 0,14, 1,01, 0,04, 0,1, 0,04), (1,01, 0,04, 0,1, 1,07, 0,04, 0,07, 0,04), (0,87, 0,03, 0,31, 1,01, 0,04, 0,3, 0,02), (1,01, 0,04, 0,3, 1,16, 0,04, 0,32, 0,02), (1,16, 0,04, 0,32, 1,26, 0,05, 0,33, 0,02), (1,26, 0,05, 0,33, 1,37, 0,05, 0,34, 0,02), (1,37, 0,05, 0,34, 1,47, 0,06, 0,35, 0,02), (1,47, 0,06, 0,35, 1,56, 0,06, 0,36, 0,02), (1,56, 0,06, 0,36, 1,64, 0,06, 0,38, 0,02), (1,47, 0,06, 0,35, 1,55, 0,08, 0,35, 0,02), (1,55, 0,08, 0,35, 1,61, 0,09, 0,33, 0,02), (1,61, 0,09, 0,33, 1,68, 0,11, 0,32, 0,02), (1,47, 0,06, 0,35, 1,56, 0,04, 0,35, 0,02), (1,56, 0,04, 0,35, 1,62, 0,03, 0,33, 0,02), (1,62, 0,03, 0,33, 1,68, 0,02, 0,32, 0,02), (0,97, 0,04, 0,44, 1,14, 0,05, 0,44, 0,08), (1,14, 0,05, 0,44, 1,21, 0,05, 0,27, 0,04), (1,21, 0,05, 0,27, 1,23, 0,05, 0,2, 0,04), (1,23, 0,05, 0,2, 1,21, 0,05, 0,13, 0,04), (1,14, 0,05, 0,44, 1,28, 0,05, 0,43, 0,02), (1,28, 0,05, 0,43, 1,57, 0,06, 0,79, 0,02), (1,57, 0,06, 0,79, 1,46, 0,06, 1,08, 0,02), (1,46, 0,06, 1,08, 1,13, 0,04, 1,13, 0,02), (1,13, 0,04, 1,13, 0,97, 0,04, 0,88, 0,02), (0,97, 0,04, 0,88, 1,12, 0,04, 0,64, 0,02), (1,12, 0,04, 0,64, 1,38, 0,05, 0,6, 0,02), (0,97, 0,04, 0,88, 1,07, 0,1, 0,62, 0,02), (1,07, 0,1, 0,62, 1,24, 0,14, 0,56, 0,02), (1,24, 0,14, 0,56, 1,45, 0,18, 0,6, 0,02), (0,97, 0,04, 0,88, 1,07, -0,02, 0,62, 0,02), (1,07, -0,02, 0,62, 1,25, -0,04, 0,56, 0,02), (1,25, -0,04, 0,56, 1,46, -0,07, 0,6, 0,02), (1,21, 0,05, 0,27, 1,23, 0,05, 0,19, 0,04), (1,23, 0,05, 0,19, 1,22, 0,05, 0,13, 0,04), (1,14, 0,05, 0,44, 1,29, 0,05, 0,43, 0,02), (1,29, 0,05, 0,43, 1,61, 0,06, 0,76, 0,02), (1,61, 0,06, 0,76, 1,59, 0,06, 1,06, 0,02), (1,59, 0,06, 1,06, 1,28, 0,05, 1,21, 0,02), (1,28, 0,05, 1,21, 1,05, 0,04, 1,02, 0,02), (1,05, 0,04, 1,02, 1,17, 0,05, 0,77, 0,02), (1,17, 0,05, 0,77, 1,43, 0,06, 0,78, 0,02), (1,05, 0,04, 1,02, 1,11, 0,11, 0,76, 0,02), (1,11, 0,11, 0,76, 1,3, 0,14, 0,72, 0,02), (1,3, 0,14, 0,72, 1,47, 0,19, 0,85, 0,02), (1,05, 0,04, 1,02, 1,12, -0,02, 0,76, 0,02), (1,12, -0,02, 0,76, 1,31, -0,04, 0,72, 0,02), (1,31, -0,04, 0,72, 1,48, -0,07, 0,84, 0,02), (0,95, 0,04, 0,44, 1,12, 0,04, 0,44, 0,08), (1,12, 0,04, 0,44, 1,2, 0,05, 0,27, 0,04), (1,2, 0,05, 0,27, 1,21, 0,05, 0,19, 0,04), (1,21, 0,05, 0,19, 1,2, 0,05, 0,13, 0,04), (1,12, 0,04, 0,44, 1,27, 0,05, 0,43, 0,02), (1,27, 0,05, 0,43, 1,56, 0,06, 0,79, 0,02), (1,56, 0,06, 0,79, 1,57, 0,06, 1,1, 0,02), (1,57, 0,06, 1,1, 1,33, 0,05, 1,34, 0,02), (1,33, 0,05, 1,34, 1,03, 0,04, 1,31, 0,02), (1,03, 0,04, 1,31, 0,99, 0,04, 1,03, 0,02), (0,99, 0,04, 1,03, 1,22, 0,05, 0,92, 0,02), (1,03, 0,04, 1,31, 0,93, 0,1, 1,05, 0,02), (0,93, 0,1, 1,05, 1,07, 0,13, 0,92, 0,02), (1,07, 0,13, 0,92, 1,26, 0,18, 1,02, 0,02), (1,03, 0,04, 1,31, 0,94, -0,02, 1,05, 0,02), (0,94, -0,02, 1,05, 1,08, -0,05, 0,92, 0,02), (1,08, -0,05, 0,92, 1,27, -0,08, 1,02, 0,02), (0,77, 0,03, 0,43, 0,89, 0,03, 0,43, 0,08), (0,89, 0,03, 0,43, 0,96, 0,04, 0,26, 0,04), (0,96, 0,04, 0,26, 1,01, 0,04, 0,2, 0,04), (1,01, 0,04, 0,2, 1,04, 0,04, 0,14, 0,04), (0,89, 0,03, 0,43, 0,98, 0,04, 0,4, 0,02), (0,98, 0,04, 0,4, 1,13, 0,04, 0,54, 0,02), (1,13, 0,04, 0,54, 1,22, 0,05, 0,64, 0,02), (1,22, 0,05, 0,64, 1,32, 0,05, 0,76, 0,02), (1,32, 0,05, 0,76, 1,41, 0,05, 0,86, 0,02), (1,41, 0,05, 0,86, 1,49, 0,06, 0,96, 0,02), (1,49, 0,06, 0,96, 1,57, 0,06, 1,05, 0,02), (1,41, 0,05, 0,86, 1,51, 0,09, 0,94, 0,02), (1,51, 0,09, 0,94, 1,58, 0,1, 0,98, 0,02), (1,58, 0,1, 0,98, 1,66, 0,12, 1,03, 0,02), (1,41, 0,05, 0,86, 1,51, 0,03, 0,94, 0,02), (1,51, 0,03, 0,94, 1,58, 0,02, 0,98, 0,02), (1,58, 0,02, 0,98, 1,67, 0,01, 1,03, 0,02), (0,76, 0,03, 0,39, 0,87, 0,03, 0,39, 0,08), (0,87, 0,03, 0,39, 0,95, 0,04, 0,22, 0,04), (1, 0,04, 0,17, 1,05, 0,04, 0,12, 0,04), (0,87, 0,03, 0,39, 0,99, 0,04, 0,37, 0,02), (0,99, 0,04, 0,37, 1,15, 0,04, 0,44, 0,02), (1,15, 0,04, 0,44, 1,26, 0,05, 0,48, 0,02), (1,26, 0,05, 0,48, 1,38, 0,05, 0,52, 0,02), (1,38, 0,05, 0,52, 1,48, 0,06, 0,56, 0,02), (1,48, 0,06, 0,56, 1,58, 0,06, 0,6, 0,02), (1,58, 0,06, 0,6, 1,67, 0,06, 0,64, 0,02), (1,48, 0,06, 0,56, 1,58, 0,08, 0,58, 0,02), (1,58, 0,08, 0,58, 1,65, 0,1, 0,58, 0,02), (1,65, 0,1, 0,58, 1,73, 0,11, 0,59, 0,02), (1,48, 0,06, 0,56, 1,59, 0,04, 0,58, 0,02), (1,59, 0,04, 0,58, 1,66, 0,03, 0,58, 0,02), (1,66, 0,03, 0,58, 1,74, 0,02, 0,59, 0,02), (0,75, 0,03, 0,33, 0,87, 0,03, 0,33, 0,08), (0,87, 0,03, 0,33, 0,94, 0,04, 0,16, 0,04), (0,94, 0,04, 0,16, 1,01, 0,04, 0,12, 0,04), (1,01, 0,04, 0,12, 1,06, 0,04, 0,08, 0,04), (0,87, 0,03, 0,33, 1,01, 0,04, 0,32, 0,02), (1,01, 0,04, 0,32, 1,16, 0,04, 0,35, 0,02), (1,16, 0,04, 0,35, 1,26, 0,05, 0,36, 0,02), (1,26, 0,05, 0,36, 1,37, 0,05, 0,37, 0,02), (1,37, 0,05, 0,37, 1,47, 0,06, 0,38, 0,02), (1,47, 0,06, 0,38, 1,56, 0,06, 0,4, 0,02), (1,56, 0,06, 0,4, 1,64, 0,06, 0,41, 0,02), (1,47, 0,06, 0,38, 1,56, 0,08, 0,38, 0,02), (1,56, 0,08, 0,38, 1,62, 0,09, 0,37, 0,02), (1,62, 0,09, 0,37, 1,69, 0,11, 0,35, 0,02), (1,47, 0,06, 0,38, 1,56, 0,04, 0,38, 0,02), (1,56, 0,04, 0,38, 1,62, 0,03, 0,37, 0,02), (1,62, 0,03, 0,37, 1,69, 0,02, 0,35, 0,02), (0,9, 0,03, 0,31, 1,04, 0,04, 0,31, 0,08), (1,04, 0,04, 0,31, 1,12, 0,04, 0,14, 0,04), (1,12, 0,04, 0,14, 1,18, 0,05, 0,1, 0,04), (1,18, 0,05, 0,1, 1,24, 0,05, 0,07, 0,04), (1,04, 0,04, 0,31, 1,19, 0,05, 0,3, 0,02), (1,19, 0,05, 0,3, 1,33, 0,05, 0,32, 0,02), (1,33, 0,05, 0,32, 1,43, 0,06, 0,33, 0,02), (1,43, 0,06, 0,33, 1,54, 0,06, 0,34, 0,02), (1,54, 0,06, 0,34, 1,64, 0,06, 0,35, 0,02), (1,64, 0,06, 0,35, 1,73, 0,07, 0,36, 0,02), (1,73, 0,07, 0,36, 1,81, 0,07, 0,37, 0,02), (1,64, 0,06, 0,35, 1,73, 0,09, 0,34, 0,02), (1,73, 0,09, 0,34, 1,79, 0,1, 0,33, 0,02), (1,79, 0,1, 0,33, 1,85, 0,11, 0,31, 0,02), (1,64, 0,06, 0,35, 1,73, 0,05, 0,34, 0,02), (1,73, 0,05, 0,34, 1,79, 0,04, 0,33, 0,02), (1,79, 0,04, 0,33, 1,86, 0,03, 0,31, 0,02), (1,07, 0,04, 0,31, 1,24, 0,05, 0,31, 0,08), (1,24, 0,05, 0,31, 1,32, 0,05, 0,14, 0,04), (1,32, 0,05, 0,14, 1,38, 0,05, 0,1, 0,04), (1,38, 0,05, 0,1, 1,44, 0,06, 0,07, 0,04), (1,24, 0,05, 0,31, 1,39, 0,06, 0,3, 0,02), (1,39, 0,06, 0,3, 1,54, 0,06, 0,32, 0,02), (1,54, 0,06, 0,32, 1,63, 0,07, 0,33, 0,02), (1,63, 0,07, 0,33, 1,74, 0,07, 0,33, 0,02), (1,74, 0,07, 0,33, 1,84, 0,07, 0,35, 0,02), (1,84, 0,07, 0,35, 1,93, 0,08, 0,36, 0,02), (1,93, 0,08, 0,36, 2,02, 0,08, 0,37, 0,02), (1,84, 0,07, 0,35, 1,93, 0,1, 0,34, 0,02), (1,93, 0,1, 0,34, 1,99, 0,11, 0,33, 0,02), (1,99, 0,11, 0,33, 2,06, 0,12, 0,31, 0,02), (1,84, 0,07, 0,35, 1,93, 0,06, 0,34, 0,02), (1,93, 0,06, 0,34, 1,99, 0,05, 0,33, 0,02), (1,99, 0,05, 0,33, 2,06, 0,04, 0,31, 0,02), (0,91, 0,04, 0,31, 1,06, 0,04, 0,31, 0,08), (1,06, 0,04, 0,31, 1,13, 0,04, 0,14, 0,04), (1,13, 0,04, 0,14, 1,2, 0,05, 0,1, 0,04), (1,2, 0,05, 0,1, 1,26, 0,05, 0,07, 0,04), (1,06, 0,04, 0,31, 1,21, 0,05, 0,3, 0,02), (1,21, 0,05, 0,3, 1,35, 0,05, 0,32, 0,02), (1,35, 0,05, 0,32, 1,45, 0,06, 0,33, 0,02), (1,45, 0,06, 0,33, 1,56, 0,06, 0,34, 0,02), (1,56, 0,06, 0,34, 1,66, 0,07, 0,35, 0,02), (1,66, 0,07, 0,35, 1,75, 0,07, 0,36, 0,02), (1,75, 0,07, 0,36, 1,83, 0,07, 0,37, 0,02), (1,66, 0,07, 0,35, 1,75, 0,09, 0,34, 0,02), (1,75, 0,09, 0,34, 1,81, 0,1, 0,33, 0,02), (1,81, 0,1, 0,33, 1,87, 0,12, 0,31, 0,02), (1,66, 0,07, 0,35, 1,75, 0,05, 0,34, 0,02), (1,75, 0,05, 0,34, 1,81, 0,04, 0,33, 0,02), (1,81, 0,04, 0,33, 1,88, 0,03, 0,31, 0,02); t 0,07 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Wiedergänger:hemd

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (-0,16, 0,12, 1,12, 0,18, 0,26, 0,65, 0,11), (-0,22, -0,07, 1,12, -0,17, -0,31, 0,58, 0,11), (0,18, 0,26, 0,65, 0,07, 0,3, 0,11, 0,08), (-0,17, -0,31, 0,58, -0,43, -0,18, 0,11, 0,08) | – | – |
| `haltung` | Stehen | – | – |
| `koerper` | (-0,18, 0,02, 1,22, -0,22, 0,03, 1,37, 0,21), (-0,22, 0,03, 1,37, -0,23, 0,04, 1,53, 0,21), (-0,23, 0,04, 1,53, -0,13, 0,02, 1,67, 0,21), (-0,13, 0,02, 1,67, 0,01, -0,02, 1,83, 0,15), (0,01, -0,02, 1,83, 0,08, -0,03, 1,9, 0,13), (-0,18, 0,02, 1,22, -0,16, 0,12, 1,12, 0,11), (-0,16, 0,12, 1,12, 0,02, 0,2, 0,87, 0,11), (-0,18, 0,02, 1,22, -0,22, -0,07, 1,12, 0,11), (-0,22, -0,07, 1,12, -0,19, -0,2, 0,83, 0,11) | – | `regeln/arena.gd` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0,15, 0,05, 1,22, 0,14, 0,04, 1,38, 0,21), (0,14, 0,04, 1,38, 0,15, 0,01, 1,53, 0,21), (0,15, 0,01, 1,53, 0,19, -0,08, 1,66, 0,21); spitze (1,72, 0, 1,48, 1,72, 0, 1,48, 0); t 0,37 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Wiedergänger:kette

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (-0,16, 0,11, 1,1, 0,18, 0,24, 0,65, 0,11), (-0,21, -0,08, 1,1, -0,16, -0,31, 0,57, 0,11), (0,18, 0,24, 0,65, 0,07, 0,28, 0,12, 0,08), (-0,16, -0,31, 0,57, -0,42, -0,18, 0,12, 0,08) | – | – |
| `haltung` | Stehen | – | – |
| `koerper` | (-0,17, 0,01, 1,2, -0,21, 0,03, 1,35, 0,21), (-0,21, 0,03, 1,35, -0,22, 0,03, 1,5, 0,21), (-0,22, 0,03, 1,5, -0,13, 0,01, 1,63, 0,21), (-0,13, 0,01, 1,63, 0,01, -0,02, 1,79, 0,15), (0,01, -0,02, 1,79, 0,08, -0,04, 1,86, 0,13), (-0,17, 0,01, 1,2, -0,16, 0,11, 1,1, 0,11), (-0,16, 0,11, 1,1, 0,02, 0,18, 0,86, 0,11), (-0,17, 0,01, 1,2, -0,21, -0,08, 1,1, 0,11), (-0,21, -0,08, 1,1, -0,18, -0,2, 0,82, 0,11) | – | `regeln/arena.gd` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0,15, 0,04, 1,19, 0,14, 0,04, 1,34, 0,21), (0,14, 0,04, 1,34, 0,15, 0, 1,49, 0,21), (0,15, 0, 1,49, 0,19, -0,09, 1,62, 0,21); spitze (1,68, 0, 1,44, 1,68, 0, 1,44, 0); t 0,37 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Wiedergänger:lumpen

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (-0,17, 0,13, 1,15, 0,19, 0,26, 0,66, 0,11), (-0,23, -0,08, 1,15, -0,17, -0,32, 0,58, 0,11), (0,19, 0,26, 0,66, 0,08, 0,31, 0,1, 0,08), (-0,17, -0,32, 0,58, -0,45, -0,18, 0,1, 0,08) | – | – |
| `haltung` | Stehen | – | – |
| `koerper` | (-0,18, 0,02, 1,25, -0,23, 0,03, 1,41, 0,21), (-0,23, 0,03, 1,41, -0,23, 0,04, 1,57, 0,21), (-0,23, 0,04, 1,57, -0,14, 0,02, 1,71, 0,21), (-0,14, 0,02, 1,71, 0,01, -0,02, 1,88, 0,15), (0,01, -0,02, 1,88, 0,08, -0,03, 1,95, 0,13), (-0,18, 0,02, 1,25, -0,17, 0,13, 1,15, 0,11), (-0,17, 0,13, 1,15, 0,02, 0,2, 0,89, 0,11), (-0,18, 0,02, 1,25, -0,23, -0,08, 1,15, 0,11), (-0,23, -0,08, 1,15, -0,2, -0,21, 0,84, 0,11) | – | `regeln/arena.gd` |

| Eintrag | Hieb | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (0,16, 0,05, 1,25, 0,15, 0,04, 1,42, 0,21), (0,15, 0,04, 1,42, 0,15, 0,01, 1,57, 0,21), (0,15, 0,01, 1,57, 0,19, -0,09, 1,71, 0,21); spitze (1,78, 0, 1,53, 1,78, 0, 1,53, 0); t 0,37 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Wildschwein

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,33, -0,05, 0,3, -0,48, -0,05, 0,53, 0,18), (-0,58, -0,04, 0,69, -0,58, 0,07, 0,59, 0,22), (-0,59, 0,07, 0,58, -0,66, 0,06, 0,28, 0,12), (-0,67, 0,06, 0,27, -0,61, 0,07, 0,08, 0,05), (-0,61, 0,07, 0,07, -0,61, 0,07, 0,05, 0,04), (-0,61, 0,07, 0,05, -0,59, 0,07, 0, 0,04), (-0,58, -0,05, 0,69, -0,58, -0,16, 0,59, 0,22), (-0,58, -0,16, 0,58, -0,66, -0,15, 0,28, 0,14), (-0,66, -0,15, 0,27, -0,61, -0,16, 0,08, 0,05), (-0,61, -0,16, 0,07, -0,61, -0,16, 0,05, 0,04), (-0,61, -0,16, 0,05, -0,59, -0,16, 0, 0,04), (-0,54, -0,04, 0,69, -0,44, -0,04, 0,68, 0,24), (-0,43, -0,04, 0,68, -0,33, -0,04, 0,68, 0,26), (-0,27, -0,04, 0,68, -0,19, -0,03, 0,67, 0,25), (-0,11, -0,03, 0,68, -0,04, -0,03, 0,68, 0,26), (-0,02, -0,03, 0,68, 0,06, -0,03, 0,69, 0,27), (0,11, 0,01, 0,69, 0,11, 0,06, 0,69, 0,25), (0,1, 0,07, 0,67, 0,1, 0,07, 0,65, 0,14), (0,1, 0,09, 0,55, 0,12, 0,08, 0,25, 0,18), (0,12, 0,08, 0,24, 0,1, 0,08, 0,07, 0,04), (0,1, 0,08, 0,06, 0,1, 0,08, 0,06, 0,04), (0,11, 0,08, 0,05, 0,13, 0,08, 0,02, 0,05), (0,16, -0,02, 0,68, 0,19, -0,02, 0,67, 0,26), (0,25, -0,02, 0,67, 0,33, -0,01, 0,68, 0,19), (0,34, -0,01, 0,68, 0,42, 0,01, 0,69, 0,16), (0,45, 0,01, 0,68, 0,54, 0,03, 0,64, 0,15), (0,45, 0,01, 0,71, 0,53, 0,03, 0,8, 0,14), (0,55, 0,06, 0,86, 0,46, 0,12, 0,83, 0,11), (0,45, 0,12, 0,83, 0,44, 0,19, 0,88, 0,07), (0,59, 0,05, 0,85, 0,73, 0,07, 0,66, 0,11), (0,58, 0,04, 0,86, 0,49, -0,07, 0,84, 0,11), (0,49, -0,08, 0,84, 0,51, -0,14, 0,89, 0,08), (0,11, -0,03, 0,69, 0,11, -0,11, 0,69, 0,25), (0,11, -0,12, 0,67, 0,11, -0,12, 0,65, 0,14), (0,11, -0,14, 0,57, 0,11, -0,16, 0,25, 0,17), (0,11, -0,16, 0,24, 0,1, -0,17, 0,07, 0,04), (0,1, -0,17, 0,06, 0,1, -0,17, 0,06, 0,04), (0,11, -0,17, 0,05, 0,14, -0,17, 0, 0,04) | – | `regeln/arena.gd` |

| Eintrag | Hauer | schild | waffe |
|---|---|---|---|
| angriffe | biss nein; leib (-0,13, -0,05, 0, -0,58, -0,05, 0,68, 0,16), (-0,58, -0,05, 0,68, -0,44, -0,05, 0,67, 0,16), (-0,44, -0,05, 0,67, -0,31, -0,05, 0,67, 0,16), (-0,31, -0,05, 0,67, -0,17, -0,05, 0,66, 0,16), (-0,17, -0,05, 0,66, -0,03, -0,05, 0,65, 0,16), (-0,03, -0,05, 0,65, 0,11, -0,05, 0,64, 0,16); spitze (0,42, -0,06, 0,55, 0,49, -0,09, 0,45, 0,04), (0,42, -0,06, 0,55, 0,64, -0,06, 0,62, 0,08); t 0,13 |  |  |
| kampf |  | – | – |

#### arena.form_je_art.Wolf

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `haltung` | Stehen | – | – |
| `koerper` | (-0,28, 0, 0,55, -0,4, 0, 0,79, 0,3), (-0,51, 0,01, 0,99, -0,55, 0,15, 0,87, 0,21), (-0,55, 0,15, 0,86, -0,48, 0,16, 0,68, 0,17), (-0,5, 0,16, 0,65, -0,66, 0,14, 0,39, 0,11), (-0,66, 0,14, 0,37, -0,62, 0,16, 0,08, 0,05), (-0,62, 0,16, 0,07, -0,56, 0,16, 0, 0,1), (-0,51, -0,01, 0,99, -0,55, -0,15, 0,87, 0,2), (-0,55, -0,15, 0,86, -0,48, -0,16, 0,68, 0,18), (-0,5, -0,16, 0,65, -0,66, -0,14, 0,39, 0,11), (-0,66, -0,14, 0,37, -0,62, -0,16, 0,08, 0,05), (-0,62, -0,16, 0,07, -0,56, -0,16, 0, 0,1), (-0,5, 0, 1, -0,3, 0, 0,99, 0,25), (-0,29, 0, 0,99, -0,1, 0, 0,99, 0,25), (-0,09, 0, 0,99, 0,05, 0, 0,98, 0,27), (0,13, 0, 0,97, 0,31, 0, 0,98, 0,29), (0,34, 0, 0,98, 0,47, 0, 0,98, 0,29), (0,58, 0, 1, 0,68, 0, 1,04, 0,3), (0,69, 0, 1,05, 0,83, 0, 1,09, 0,22), (0,84, 0, 1,09, 0,96, 0, 1,13, 0,2), (1,01, 0, 1,11, 1,14, 0, 1,06, 0,16), (1,15, 0, 1,06, 1,3, 0, 0,96, 0,05), (1,15, 0, 1,06, 1,15, 0, 1,04, 0,03), (1,16, 0, 1,04, 1,21, 0, 1,02, 0,07), (1,21, 0, 1,02, 1,25, 0, 0,99, 0,07), (0,98, 0, 1,13, 1,14, 0, 1,21, 0,15), (1,24, 0,02, 1,28, 1,19, 0,07, 1,3, 0,12), (1,17, 0,1, 1,33, 1,2, 0,13, 1,35, 0,06), (1,24, -0,02, 1,28, 1,19, -0,07, 1,3, 0,13), (1,17, -0,1, 1,33, 1,2, -0,12, 1,35, 0,06), (0,54, 0,13, 0,97, 0,6, 0,17, 0,84, 0,17), (0,6, 0,17, 0,83, 0,47, 0,17, 0,63, 0,17), (0,47, 0,17, 0,63, 0,47, 0,15, 0,21, 0,08), (0,47, 0,15, 0,2, 0,49, 0,15, 0,05, 0,08), (0,54, -0,13, 0,97, 0,6, -0,17, 0,84, 0,17), (0,6, -0,17, 0,83, 0,5, -0,17, 0,62, 0,2), (0,5, -0,17, 0,61, 0,58, -0,15, 0,19, 0,08), (0,58, -0,15, 0,19, 0,63, -0,15, 0,06, 0,07) | – | `regeln/arena.gd` |
| `stelle_s` | 0 | – | – |

#### arena.form_je_art.Wolf.angriffe

Gelesen in: `regeln/arena.gd`

| Eintrag | biss | leib | spitze | t |
|---|---|---|---|---|
| Biss | ja | (-0,01, 0, 0, -0,35, -0,02, 0,89, 0,21), (-0,35, -0,02, 0,89, -0,14, -0,02, 0,88, 0,21), (-0,14, -0,02, 0,88, 0,07, -0,02, 0,88, 0,21), (0,07, -0,02, 0,88, 0,27, -0,02, 0,87, 0,21), (0,27, -0,02, 0,87, 0,48, -0,02, 0,87, 0,21), (0,48, -0,02, 0,87, 0,69, -0,02, 0,86, 0,21) | (0,99, -0,01, 0,92, 1,14, 0, 0,96, 0,13), (1,14, 0, 0,96, 1,32, 0,01, 0,97, 0,05), (1,32, 0,01, 0,97, 1,54, 0, 0,94, 0,05), (1,32, 0,01, 0,97, 1,33, 0, 0,96, 0,02), (1,33, 0, 0,96, 1,4, 0, 0,96, 0,02), (1,4, 0, 0,96, 1,45, 0, 0,95, 0,02), (1,14, 0, 0,96, 1,33, 0,08, 1,2, 0,11), (0,82, 0, 1,12, 0,95, 0, 1,2, 0,13), (0,95, 0, 1,2, 1,12, 0,01, 1,18, 0,05), (1,12, 0,01, 1,18, 1,34, 0,01, 1,11, 0,05), (1,12, 0,01, 1,18, 1,14, 0,01, 1,16, 0,02), (1,14, 0,01, 1,16, 1,2, 0,01, 1,15, 0,02), (1,2, 0,01, 1,15, 1,25, 0,01, 1,14, 0,02), (0,95, 0, 1,2, 1,18, 0,01, 1,4, 0,11), (0,8, 0, 1,03, 0,94, -0,01, 1,1, 0,13), (0,94, -0,01, 1,1, 1,11, 0, 1,08, 0,05), (1,11, 0, 1,08, 1,33, 0, 1,01, 0,05), (1,11, 0, 1,08, 1,13, 0, 1,06, 0,02), (1,13, 0, 1,06, 1,19, 0, 1,06, 0,02), (1,19, 0, 1,06, 1,24, 0, 1,04, 0,02), (0,94, -0,01, 1,1, 1,17, 0, 1,31, 0,11), (0,77, -0,02, 0,86, 0,91, -0,03, 0,91, 0,13), (0,91, -0,03, 0,91, 1,09, -0,02, 0,87, 0,05), (1,09, -0,02, 0,87, 1,3, 0, 0,8, 0,05), (1,09, -0,02, 0,87, 1,1, -0,02, 0,86, 0,02), (1,1, -0,02, 0,86, 1,16, -0,01, 0,85, 0,02), (1,16, -0,01, 0,85, 1,21, -0,01, 0,83, 0,02), (0,91, -0,03, 0,91, 1,16, -0,03, 1,1, 0,11), (0,84, 0,01, 1,09, 0,95, 0,03, 1,19, 0,13), (0,95, 0,03, 1,19, 1,13, 0,03, 1,22, 0,05), (1,13, 0,03, 1,22, 1,34, 0, 1,14, 0,05), (1,13, 0,03, 1,22, 1,14, 0,03, 1,21, 0,02), (1,14, 0,03, 1,21, 1,2, 0,02, 1,19, 0,02), (1,2, 0,02, 1,19, 1,25, 0,02, 1,18, 0,02), (0,95, 0,03, 1,19, 1,12, 0,11, 1,44, 0,11), (0,98, 0, 0,97, 1,12, 0,02, 1,03, 0,13), (1,12, 0,02, 1,03, 1,3, 0,02, 1,04, 0,05), (1,3, 0,02, 1,04, 1,52, 0, 1, 0,05), (1,3, 0,02, 1,04, 1,32, 0,01, 1,02, 0,02), (1,32, 0,01, 1,02, 1,38, 0,01, 1,02, 0,02), (1,38, 0,01, 1,02, 1,43, 0,01, 1,02, 0,02), (1,12, 0,02, 1,03, 1,32, 0,12, 1,25, 0,11), (0,99, -0,01, 0,93, 1,14, 0, 0,98, 0,13), (1,14, 0, 0,98, 1,32, 0,01, 0,99, 0,05), (1,32, 0,01, 0,99, 1,54, 0, 0,95, 0,05), (1,32, 0,01, 0,99, 1,33, 0,01, 0,97, 0,02), (1,33, 0,01, 0,97, 1,39, 0,01, 0,97, 0,02), (1,39, 0,01, 0,97, 1,45, 0, 0,97, 0,02), (1,14, 0, 0,98, 1,33, 0,08, 1,21, 0,11), (0,95, 0, 0,9, 1,09, 0, 0,94, 0,13), (1,09, 0, 0,94, 1,27, 0,01, 0,92, 0,05), (1,27, 0,01, 0,92, 1,49, 0, 0,86, 0,05), (1,27, 0,01, 0,92, 1,29, 0, 0,91, 0,02), (1,29, 0, 0,91, 1,35, 0,01, 0,9, 0,02), (1,35, 0,01, 0,9, 1,4, 0, 0,89, 0,02), (1,09, 0, 0,94, 1,32, 0,05, 1,15, 0,11), (0,87, 0, 1, 1, 0,01, 1,07, 0,13), (1, 0,01, 1,07, 1,18, 0,01, 1,04, 0,05), (1,18, 0,01, 1,04, 1,39, 0,01, 0,97, 0,05), (1,18, 0,01, 1,04, 1,2, 0,01, 1,03, 0,02), (1,2, 0,01, 1,03, 1,26, 0,01, 1,02, 0,02), (1,26, 0,01, 1,02, 1,31, 0,01, 1, 0,02), (1, 0,01, 1,07, 1,24, 0,02, 1,27, 0,11), (0,82, 0, 1,05, 0,95, 0, 1,12, 0,13), (0,95, 0, 1,12, 1,12, 0, 1,07, 0,05), (1,12, 0, 1,07, 1,29, 0, 0,92, 0,05), (1,12, 0, 1,07, 1,13, 0, 1,05, 0,02), (1,13, 0, 1,05, 1,18, 0, 1,03, 0,02), (1,18, 0, 1,03, 1,22, 0, 0,99, 0,02), (0,95, 0, 1,12, 1,22, 0, 1,28, 0,11), (0,82, 0,02, 1,09, 0,95, 0,02, 1,16, 0,13), (0,95, 0,02, 1,16, 1,12, 0,02, 1,09, 0,05), (1,12, 0,02, 1,09, 1,29, 0,02, 0,94, 0,05), (1,12, 0,02, 1,09, 1,13, 0,02, 1,07, 0,02), (1,13, 0,02, 1,07, 1,18, 0,02, 1,05, 0,02), (1,18, 0,02, 1,05, 1,21, 0,02, 1,01, 0,02), (0,95, 0,02, 1,16, 1,23, 0,02, 1,3, 0,11), (0,82, 0,01, 1,06, 0,95, 0,01, 1,13, 0,13), (0,95, 0,01, 1,13, 1,12, 0,01, 1,07, 0,05), (1,12, 0,01, 1,07, 1,29, 0,02, 0,93, 0,05), (1,12, 0,01, 1,07, 1,13, 0,01, 1,05, 0,02), (1,13, 0,01, 1,05, 1,18, 0,02, 1,04, 0,02), (1,18, 0,02, 1,04, 1,22, 0,02, 0,99, 0,02), (0,95, 0,01, 1,13, 1,22, 0,02, 1,28, 0,11), (0,82, -0,01, 1,1, 0,95, -0,01, 1,16, 0,13), (0,95, -0,01, 1,16, 1,12, -0,01, 1,1, 0,05), (1,12, -0,01, 1,1, 1,29, -0,01, 0,95, 0,05), (1,12, -0,01, 1,1, 1,13, -0,01, 1,08, 0,02), (1,13, -0,01, 1,08, 1,18, -0,01, 1,06, 0,02), (1,18, -0,01, 1,06, 1,21, -0,01, 1,02, 0,02), (0,95, -0,01, 1,16, 1,23, -0,01, 1,31, 0,11) | 1 |

#### arena.form_je_art.Wolf.kampf

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schild` | – | – | – |
| `waffe` | – | – | – |

#### arena.form_je_art.Wolf.haltungen

Gelesen in: `regeln/arena.gd`

| Eintrag | haltung | koerper | stelle_s |
|---|---|---|---|
| POUNCE | Hocke | (-0,27, 0, 0,39, -0,43, 0, 0,65, 0,24), (-0,56, 0,01, 0,83, -0,61, 0,15, 0,71, 0,21), (-0,61, 0,15, 0,7, -0,44, 0,17, 0,64, 0,13), (-0,43, 0,17, 0,63, -0,66, 0,14, 0,38, 0,11), (-0,66, 0,14, 0,38, -0,62, 0,16, 0,08, 0,05), (-0,62, 0,16, 0,07, -0,56, 0,16, 0, 0,1), (-0,56, -0,01, 0,83, -0,61, -0,15, 0,71, 0,2), (-0,58, -0,15, 0,69, -0,44, -0,17, 0,63, 0,14), (-0,43, -0,17, 0,63, -0,66, -0,14, 0,38, 0,1), (-0,66, -0,14, 0,38, -0,62, -0,16, 0,08, 0,06), (-0,62, -0,16, 0,07, -0,56, -0,16, 0, 0,1), (-0,56, 0, 0,84, -0,36, 0, 0,83, 0,25), (-0,29, 0, 0,83, -0,16, 0, 0,83, 0,26), (-0,15, 0, 0,83, -0,01, 0, 0,82, 0,26), (0,11, 0, 0,81, 0,24, 0, 0,82, 0,27), (0,28, 0, 0,82, 0,42, 0, 0,82, 0,29), (0,53, 0, 0,85, 0,63, 0, 0,88, 0,3), (0,65, 0, 0,89, 0,78, 0, 0,9, 0,22), (0,78, 0, 0,9, 0,91, 0, 0,93, 0,2), (0,96, 0, 0,91, 1,08, 0, 0,84, 0,16), (1,09, 0, 0,83, 1,23, 0, 0,71, 0,05), (1,08, 0, 0,83, 1,09, 0, 0,82, 0,03), (1,09, 0, 0,81, 1,14, 0, 0,79, 0,07), (1,14, 0, 0,78, 1,18, 0, 0,75, 0,06), (0,93, 0, 0,93, 1,1, 0, 0,98, 0,15), (1,21, 0,02, 1,04, 1,16, 0,07, 1,07, 0,12), (1,15, 0,1, 1,09, 1,18, 0,13, 1,12, 0,06), (1,2, -0,02, 1,04, 1,17, -0,07, 1,06, 0,13), (1,15, -0,1, 1,09, 1,18, -0,12, 1,11, 0,06), (0,48, 0,13, 0,81, 0,5, 0,15, 0,76, 0,17), (0,52, 0,17, 0,67, 0,31, 0,17, 0,59, 0,13), (0,31, 0,17, 0,58, 0,47, 0,15, 0,21, 0,11), (0,47, 0,15, 0,2, 0,49, 0,15, 0,05, 0,08), (0,48, -0,13, 0,81, 0,54, -0,17, 0,68, 0,17), (0,54, -0,17, 0,68, 0,34, -0,17, 0,54, 0,15), (0,34, -0,17, 0,53, 0,57, -0,15, 0,2, 0,14), (0,58, -0,15, 0,19, 0,63, -0,15, 0,06, 0,07) | 0 |

#### arena.form_je_art.held:FIGHTER:longsword

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (0,17, 0,08, 0,53, 0,04, 0,18, 0,1, 0,06), (-0,1, -0,29, 0,52, -0,3, -0,17, 0,12, 0,06), (0,02, -0,25, 1,31, -0,08, -0,33, 1,09, 0,06), (-0,08, -0,33, 1,09, 0,12, -0,44, 1,17, 0,05) | – | – |
| `haltung` | SS_IdleCombat | – | – |
| `koerper` | (-0,05, 0, 0,87, 0,03, -0,04, 1,23, 0,17), (0,03, -0,04, 1,23, 0,11, -0,1, 1,42, 0,14), (0,11, -0,1, 1,42, 0,15, -0,12, 1,49, 0,08), (0,15, -0,12, 1,59, 0,15, -0,12, 1,59, 0,11), (-0,05, 0,09, 0,9, 0,17, 0,08, 0,53, 0,08), (-0,05, -0,09, 0,9, -0,1, -0,29, 0,52, 0,08) | – | `regeln/arena.gd` |

| Eintrag | schild | tief | waffe |
|---|---|---|---|
| abwehr | (0,04, -0,47, 1,17, 0,39, 0, 1,29, 0,07), (0,38, -0,3, 1,01, 0,05, -0,17, 1,45, 0,07), (0,2, -0,54, 0,95, 0,23, 0,06, 1,51, 0,07), (-0,12, -0,41, 1,39, 0,55, -0,07, 1,07, 0,07) | glieder (0,09, 0,06, 0,52, 0,04, 0,18, 0,08, 0,06), (-0,15, -0,34, 0,51, -0,31, -0,16, 0,12, 0,06), (-0,19, -0,3, 1,32, -0,25, -0,46, 1,13, 0,06), (-0,25, -0,46, 1,13, -0,04, -0,55, 1,1, 0,05); waffe (0, -0,48, 1,02, 0,55, -0,88, 0,69, 0,03) | (0,04, -0,52, 1,3, -0,11, -0,31, 2,01, 0,03) |
| kampf | (0,55, -0,33, 1, 0,62, 0,24, 1,18, 0,07), (0,72, 0,01, 0,85, 0,45, -0,11, 1,33, 0,07), (0,68, -0,27, 0,76, 0,49, 0,18, 1,42, 0,07), (0,42, -0,39, 1,24, 0,75, 0,3, 0,93, 0,07) | glieder (0,17, 0,08, 0,53, 0,04, 0,18, 0,1, 0,06), (-0,1, -0,29, 0,52, -0,3, -0,17, 0,12, 0,06), (0,02, -0,25, 1,31, -0,08, -0,33, 1,09, 0,06), (-0,08, -0,33, 1,09, 0,12, -0,43, 1,01, 0,05); waffe (0,14, -0,36, 0,92, 0,59, -0,77, 0,47, 0,03) | (0,23, -0,44, 1,21, 0,14, -0,37, 1,95, 0,03) |

#### arena.form_je_art.held:FIGHTER:longsword.angriffe

Gelesen in: `regeln/arena.gd`

| Eintrag | biss | leib | spitze | t | tief | winkel | stich |
|---|---|---|---|---|---|---|---|
| Dolch_oben | nein | (-0,04, -0,33, 0,74, 0,25, -0,15, 0,86, 0,17), (0,25, -0,15, 0,86, 0,43, -0,04, 0,9, 0,14), (0,5, 0,01, 1,01, 0,5, 0,01, 1,01, 0,11), (-0,08, -0,25, 0,76, -0,26, 0,03, 0,48, 0,08), (0,04, -0,39, 0,73, 0,29, -0,11, 0,52, 0,08), (-0,35, -0,15, 1,4, 0,17, 0,12, 1,25, 0,07), (0,04, -0,14, 1,55, -0,22, 0,1, 1,11, 0,07), (-0,22, -0,27, 1,62, 0,04, 0,24, 1,03, 0,07), (-0,48, -0,03, 1,18, 0,3, 0, 1,47, 0,07) | (0,66, -0,16, 0,21, 1,37, -0,22, -0,02, 0) | 0,63 | leib (-0,05, -0,35, 0,73, 0,24, -0,16, 0,85, 0,17), (0,24, -0,16, 0,85, 0,42, -0,06, 0,91, 0,14), (0,49, -0,02, 1,02, 0,49, -0,02, 1,02, 0,11), (-0,1, -0,27, 0,75, -0,28, -0,01, 0,46, 0,08), (0,03, -0,4, 0,72, 0,28, -0,11, 0,53, 0,08), (-0,42, -0,15, 1,19, 0,14, 0,06, 1,25, 0,07), (-0,12, -0,19, 1,46, -0,16, 0,1, 0,98, 0,07), (-0,4, -0,29, 1,43, 0,12, 0,2, 1,01, 0,07), (-0,44, 0, 0,94, 0,16, -0,09, 1,5, 0,07); spitze (0,47, -0,28, 0,17, 1,15, -0,29, -0,16, 0); t 1,23 |  |  |
| Hieb | nein | (0,02, 0, 0,77, 0,05, 0, 1,14, 0,17), (0,05, 0, 1,14, 0,09, 0,01, 1,35, 0,14), (0,09, 0,01, 1,53, 0,09, 0,01, 1,53, 0,11), (0,03, 0,09, 0,8, 0,41, 0,16, 0,63, 0,08), (0,01, -0,09, 0,8, 0,17, -0,18, 0,41, 0,08), (-0,07, 0,34, 0,78, 0,08, 0,55, 1,32, 0,07), (-0,23, 0,6, 1,05, 0,24, 0,28, 1,05, 0,07), (-0,3, 0,5, 0,78, 0,31, 0,39, 1,32, 0,07), (0,16, 0,18, 0,78, -0,16, 0,71, 1,32, 0,07) | (0,58, -0,13, 1,37, 1,24, 0,19, 1,21, 0) | 0,33 | leib (0, 0, 0,78, 0,04, 0, 1,15, 0,17), (0,04, 0, 1,15, 0,07, 0, 1,36, 0,14), (0,07, 0, 1,54, 0,07, 0, 1,54, 0,11), (0,01, 0,09, 0,81, 0,39, 0,16, 0,63, 0,08), (0, -0,09, 0,81, 0,16, -0,18, 0,42, 0,08), (-0,05, 0,33, 0,78, 0,09, 0,54, 1,32, 0,07), (-0,21, 0,6, 1,05, 0,24, 0,27, 1,06, 0,07), (-0,28, 0,5, 0,77, 0,31, 0,38, 1,33, 0,07), (0,17, 0,17, 0,79, -0,14, 0,71, 1,32, 0,07); spitze (0,55, -0,2, 1,13, 1,05, -0,41, 0,6, 0); t 0,53 |  |  |
| P1_AttackA | nein | (0,14, 0, 0,91, 0,31, 0,07, 1,23, 0,17), (0,31, 0,07, 1,23, 0,44, 0,13, 1,39, 0,14), (0,49, 0,14, 1,55, 0,49, 0,14, 1,55, 0,11), (0,08, 0,06, 0,94, 0,29, 0,06, 0,57, 0,08), (0,22, -0,05, 0,91, 0,05, -0,08, 0,52, 0,08) | (0,92, 0,22, 0,92, 1,63, 0, 0,83, 0) | 0,33 | leib (0,14, 0, 0,91, 0,31, 0,07, 1,23, 0,17), (0,31, 0,07, 1,23, 0,44, 0,13, 1,39, 0,14), (0,49, 0,14, 1,55, 0,49, 0,14, 1,55, 0,11), (0,08, 0,06, 0,94, 0,29, 0,06, 0,57, 0,08), (0,22, -0,05, 0,91, 0,05, -0,08, 0,52, 0,08); spitze (0,92, 0,22, 0,92, 1,63, 0, 0,83, 0); t 0,33 | 4,6 |  |
| P1_AttackB | nein | (0,15, -0,01, 0,8, 0,36, 0,11, 1,07, 0,17), (0,36, 0,11, 1,07, 0,52, 0,23, 1,15, 0,14), (0,58, 0,26, 1,3, 0,58, 0,26, 1,3, 0,11), (0,09, 0,05, 0,84, 0,42, 0,06, 0,56, 0,08), (0,23, -0,06, 0,8, 0, -0,1, 0,44, 0,08) | (1,69, -0,03, 0,83, 1,84, 0, 0,82, 0) | 0,47 | leib (0,16, 0,01, 0,8, 0,39, 0,11, 1,06, 0,17), (0,39, 0,11, 1,06, 0,55, 0,22, 1,15, 0,14), (0,61, 0,25, 1,3, 0,61, 0,25, 1,3, 0,11), (0,11, 0,07, 0,84, 0,44, 0,06, 0,56, 0,08), (0,24, -0,05, 0,8, 0,03, -0,11, 0,43, 0,08); spitze (1,59, -0,08, 0,69, 1,73, -0,05, 0,66, 0); t 0,57 | -1,2 | ja |
| P1_AttackC | nein | (0,26, -0,05, 0,88, 0,53, -0,03, 1,13, 0,17), (0,53, -0,03, 1,13, 0,72, 0, 1,23, 0,14), (0,79, 0,01, 1,37, 0,79, 0,01, 1,37, 0,11), (0,23, 0,02, 0,93, 0,45, -0,06, 0,57, 0,08), (0,33, -0,12, 0,86, 0,11, -0,1, 0,49, 0,08) | (1,12, -0,18, 0,67, 1,85, 0, 0,68, 0) | 0,53 | leib (0,28, -0,05, 0,87, 0,56, -0,04, 1,11, 0,17), (0,56, -0,04, 1,11, 0,76, -0,01, 1,19, 0,14), (0,83, 0, 1,33, 0,83, 0, 1,33, 0,11), (0,25, 0,02, 0,93, 0,48, -0,07, 0,57, 0,08), (0,35, -0,11, 0,84, 0,12, -0,1, 0,48, 0,08); spitze (0,99, -0,14, 0,5, 1,71, 0,01, 0,32, 0); t 0,6 | -19,4 |  |
| SS_SwordAttack1 | nein | (-0,05, 0,02, 0,86, 0,08, 0,09, 1,19, 0,17), (0,08, 0,09, 1,19, 0,19, 0,15, 1,37, 0,14), (0,23, 0,17, 1,54, 0,23, 0,17, 1,54, 0,11), (-0,1, 0,09, 0,89, 0,16, 0,1, 0,55, 0,08), (0,02, -0,05, 0,87, -0,08, -0,18, 0,48, 0,08), (0,44, 0,24, 0,79, 0,14, 0,7, 1,05, 0,07), (0,24, 0,58, 0,66, 0,33, 0,36, 1,17, 0,07), (0,39, 0,35, 0,54, 0,18, 0,58, 1,3, 0,07), (0,48, 0,13, 1,05, 0,09, 0,81, 0,79, 0,07) | (0,76, 0,22, 1,1, 1,44, -0,11, 1,12, 0) | 0,2 | leib (-0,05, -0,01, 0,86, 0,09, 0,1, 1,18, 0,17), (0,09, 0,1, 1,18, 0,19, 0,22, 1,33, 0,14), (0,23, 0,25, 1,49, 0,23, 0,25, 1,49, 0,11), (-0,12, 0,04, 0,89, 0,16, 0,07, 0,57, 0,08), (0,03, -0,05, 0,86, -0,08, -0,16, 0,46, 0,08), (0,26, 0,31, 0,7, -0,1, 0,67, 1,01, 0,07), (-0,04, 0,57, 0,62, 0,21, 0,41, 1,1, 0,07), (0,14, 0,39, 0,46, 0,02, 0,59, 1,25, 0,07), (0,39, 0,23, 0,94, -0,23, 0,75, 0,77, 0,07); spitze (0,59, 0,42, 0,81, 0,34, 1,11, 0,65, 0); t 0,3 |  |  |
| SS_SwordAttack2 | nein | (-0,06, 0,11, 0,85, 0,13, 0,26, 1,13, 0,17), (0,13, 0,26, 1,13, 0,26, 0,39, 1,24, 0,14), (0,31, 0,44, 1,38, 0,31, 0,44, 1,38, 0,11), (-0,13, 0,17, 0,9, 0,17, 0,19, 0,59, 0,08), (0,02, 0,08, 0,85, -0,07, -0,08, 0,46, 0,08), (0,38, 0,53, 0,73, -0,17, 0,73, 0,88, 0,07), (0,02, 0,61, 0,54, 0,19, 0,65, 1,07, 0,07), (0,29, 0,51, 0,46, -0,08, 0,75, 1,15, 0,07), (0,46, 0,56, 0,99, -0,25, 0,71, 0,61, 0,07) | (0,77, 0,12, 0,71, 1,51, 0,22, 0,76, 0) | 0,57 | leib (-0,05, 0,12, 0,86, 0,17, 0,27, 1,1, 0,17), (0,17, 0,27, 1,1, 0,31, 0,41, 1,19, 0,14), (0,37, 0,46, 1,33, 0,37, 0,46, 1,33, 0,11), (-0,11, 0,17, 0,91, 0,17, 0,2, 0,59, 0,08), (0,03, 0,09, 0,84, -0,06, -0,06, 0,45, 0,08), (0,31, 0,61, 0,66, -0,2, 0,73, 0,95, 0,07), (-0,09, 0,65, 0,56, 0,19, 0,69, 1,05, 0,07), (0,17, 0,59, 0,42, -0,06, 0,75, 1,19, 0,07), (0,45, 0,63, 0,91, -0,34, 0,71, 0,7, 0,07); spitze (0,51, 0,13, 0,51, 1,14, 0,36, 0,15, 0); t 0,67 |  |  |
| SS_SwordAttack3 | nein | (-0,05, 0,01, 0,79, 0,03, 0,1, 1,14, 0,17), (0,03, 0,1, 1,14, 0,11, 0,17, 1,33, 0,14), (0,15, 0,18, 1,5, 0,15, 0,18, 1,5, 0,11), (-0,11, 0,08, 0,81, 0,21, 0,05, 0,53, 0,08), (0,02, -0,04, 0,82, -0,07, -0,19, 0,43, 0,08), (0,31, 0,24, 0,74, 0,06, 0,72, 1,01, 0,07), (0,13, 0,59, 0,63, 0,24, 0,36, 1,13, 0,07), (0,26, 0,36, 0,49, 0,12, 0,6, 1,26, 0,07), (0,37, 0,13, 0,99, 0,01, 0,83, 0,76, 0,07) | (0,51, -0,38, 0,94, 1,22, -0,15, 0,88, 0) | 0,9 | leib (-0,05, -0,03, 0,77, 0,02, 0,06, 1,11, 0,17), (0,02, 0,06, 1,11, 0,09, 0,17, 1,29, 0,14), (0,13, 0,2, 1,46, 0,13, 0,2, 1,46, 0,11), (-0,13, 0,02, 0,79, 0,22, 0,04, 0,53, 0,08), (0,03, -0,07, 0,79, -0,09, -0,17, 0,39, 0,08), (0,2, 0,29, 0,7, -0,17, 0,65, 1, 0,07), (-0,09, 0,57, 0,61, 0,12, 0,38, 1,09, 0,07), (0,09, 0,39, 0,46, -0,07, 0,56, 1,25, 0,07), (0,31, 0,2, 0,94, -0,28, 0,75, 0,76, 0,07); spitze (0,67, 0,14, 0,86, 0,31, 0,54, 0,34, 0); t 0,83 |  |  |
| P1_AttackB_tief | nein | (0,15, -0,01, 0,8, 0,38, 0,13, 1,04, 0,17), (0,38, 0,13, 1,04, 0,54, 0,26, 1,09, 0,14), (0,6, 0,29, 1,24, 0,6, 0,29, 1,24, 0,11), (0,09, 0,05, 0,84, 0,42, 0,07, 0,56, 0,08), (0,23, -0,06, 0,8, 0, -0,1, 0,44, 0,08) | (1,66, -0,03, 0,64, 1,8, 0, 0,61, 0) | 0,47 | leib (0,16, 0,01, 0,8, 0,4, 0,13, 1,04, 0,17), (0,4, 0,13, 1,04, 0,57, 0,24, 1,09, 0,14), (0,64, 0,27, 1,24, 0,64, 0,27, 1,24, 0,11), (0,11, 0,08, 0,84, 0,44, 0,07, 0,56, 0,08), (0,24, -0,05, 0,8, 0,03, -0,11, 0,43, 0,08); spitze (1,53, -0,09, 0,5, 1,67, -0,06, 0,45, 0); t 0,57 | -0,2 | ja |
| P1_Stich_kurz | nein | (0,11, 0, 0,72, 0,2, 0,02, 1,07, 0,17), (0,2, 0,02, 1,07, 0,29, 0,04, 1,26, 0,14), (0,31, 0,05, 1,44, 0,31, 0,05, 1,44, 0,11), (0,11, 0,09, 0,74, 0,5, 0,15, 0,57, 0,08), (0,1, -0,09, 0,74, 0,22, -0,19, 0,34, 0,08) | (1,28, -0,01, 0,84, 1,4, 0, 0,76, 0) | 0,3 | leib (0,09, 0, 0,73, 0,18, 0,01, 1,08, 0,17), (0,18, 0,01, 1,08, 0,28, 0,04, 1,27, 0,14), (0,29, 0,04, 1,45, 0,29, 0,04, 1,45, 0,11), (0,1, 0,09, 0,75, 0,5, 0,15, 0,6, 0,08), (0,09, -0,09, 0,75, 0,22, -0,19, 0,35, 0,08); spitze (1,25, -0,13, 0,83, 1,37, -0,14, 0,74, 0); t 0,4 | -0,5 | ja |

#### arena.form_je_art.held:FIGHTER:longsword.wehr

| Eintrag | glieder | koerper | schild | t | tief | waffe |
|---|---|---|---|---|---|---|
| SS_BlockHeavy1 | (0,13, 0,07, 0,55, 0,07, 0,18, 0,11, 0,06), (-0,1, -0,32, 0,58, -0,28, -0,2, 0,18, 0,06), (-0,21, -0,27, 1,34, -0,2, -0,46, 1,18, 0,06), (-0,2, -0,46, 1,18, -0,03, -0,55, 1,32, 0,05) | (-0,02, -0,05, 0,93, -0,1, -0,06, 1,29, 0,17), (-0,1, -0,06, 1,29, -0,18, -0,11, 1,48, 0,14), (-0,18, -0,11, 1,48, -0,2, -0,14, 1,56, 0,08), (-0,2, -0,14, 1,66, -0,2, -0,14, 1,66, 0,11), (-0,01, 0,05, 0,95, 0,13, 0,07, 0,55, 0,08), (-0,03, -0,13, 0,96, -0,1, -0,32, 0,58, 0,08) | (0,09, -0,44, 1,21, 0,38, -0,07, 1,58, 0,07), (0,48, -0,34, 1,28, -0,01, -0,17, 1,51, 0,07), (0,33, -0,52, 1,1, 0,13, 0,02, 1,69, 0,07), (-0,16, -0,35, 1,32, 0,63, -0,15, 1,47, 0,07) | 0,233 | glieder (0,13, 0,07, 0,55, 0,07, 0,18, 0,11, 0,06), (-0,1, -0,32, 0,58, -0,28, -0,2, 0,18, 0,06), (-0,21, -0,27, 1,34, -0,2, -0,46, 1,18, 0,06), (-0,2, -0,46, 1,18, 0,01, -0,58, 1,17, 0,05); waffe (0,05, -0,52, 1,08, 0,49, -1,04, 0,74, 0,03) | (0,08, -0,55, 1,38, -0,12, -0,41, 2,09, 0,03) |
| SS_BlockHeavy2 | (0,16, 0,07, 0,51, 0,03, 0,18, 0,09, 0,06), (-0,1, -0,31, 0,51, -0,31, -0,17, 0,13, 0,06), (-0,16, -0,29, 1,31, -0,15, -0,48, 1,15, 0,06), (-0,15, -0,48, 1,15, 0,02, -0,49, 1,31, 0,05) | (-0,04, -0,05, 0,87, -0,1, -0,07, 1,23, 0,17), (-0,1, -0,07, 1,23, -0,17, -0,11, 1,43, 0,14), (-0,17, -0,11, 1,43, -0,19, -0,13, 1,51, 0,08), (-0,19, -0,13, 1,61, -0,19, -0,13, 1,61, 0,11), (-0,04, 0,04, 0,89, 0,16, 0,07, 0,51, 0,08), (-0,04, -0,14, 0,9, -0,1, -0,31, 0,51, 0,08) | (0,28, -0,43, 1,42, 0,43, 0,13, 1,55, 0,07), (0,59, -0,18, 1,33, 0,12, -0,12, 1,64, 0,07), (0,52, -0,46, 1,27, 0,2, 0,16, 1,7, 0,07), (0,05, -0,41, 1,57, 0,67, 0,11, 1,4, 0,07) | 0,267 | glieder (0,16, 0,07, 0,51, 0,03, 0,18, 0,09, 0,06), (-0,1, -0,31, 0,51, -0,31, -0,17, 0,13, 0,06), (-0,16, -0,29, 1,31, -0,15, -0,48, 1,15, 0,06), (-0,15, -0,48, 1,15, 0,08, -0,53, 1,17, 0,05); waffe (0,13, -0,46, 1,09, 0,6, -0,92, 0,73, 0,03) | (0,12, -0,45, 1,37, -0,13, -0,45, 2,08, 0,03) |
| SS_BlockLight | (0,16, 0,08, 0,52, 0,03, 0,18, 0,09, 0,06), (-0,09, -0,3, 0,51, -0,3, -0,17, 0,13, 0,06), (-0,09, -0,29, 1,31, -0,12, -0,43, 1,11, 0,06), (-0,12, -0,43, 1,11, 0,07, -0,5, 1,24, 0,05) | (-0,04, -0,04, 0,88, -0,07, -0,06, 1,24, 0,17), (-0,07, -0,06, 1,24, -0,1, -0,11, 1,45, 0,14), (-0,1, -0,11, 1,45, -0,1, -0,13, 1,53, 0,08), (-0,1, -0,13, 1,63, -0,1, -0,13, 1,63, 0,11), (-0,05, 0,05, 0,9, 0,16, 0,08, 0,52, 0,08), (-0,04, -0,13, 0,9, -0,09, -0,3, 0,51, 0,08) | (0,34, -0,44, 1,39, 0,5, 0,13, 1,49, 0,07), (0,65, -0,2, 1,28, 0,18, -0,12, 1,59, 0,07), (0,57, -0,48, 1,23, 0,27, 0,17, 1,64, 0,07), (0,1, -0,4, 1,54, 0,73, 0,09, 1,33, 0,07) | 0,167 | glieder (0,16, 0,08, 0,52, 0,03, 0,18, 0,09, 0,06), (-0,09, -0,3, 0,51, -0,3, -0,17, 0,13, 0,06), (-0,09, -0,29, 1,31, -0,12, -0,43, 1,11, 0,06), (-0,12, -0,43, 1,11, 0,1, -0,52, 1,08, 0,05); waffe (0,12, -0,46, 0,98, 0,65, -0,89, 0,65, 0,03) | (0,17, -0,49, 1,3, -0,08, -0,42, 2,01, 0,03) |
| SS_BlockMedium1 | (0,12, 0,07, 0,53, 0,04, 0,18, 0,09, 0,06), (-0,12, -0,32, 0,53, -0,3, -0,18, 0,13, 0,06), (-0,11, -0,29, 1,35, -0,16, -0,41, 1,14, 0,06), (-0,16, -0,41, 1,14, 0,04, -0,48, 1,25, 0,05) | (-0,08, -0,05, 0,89, -0,08, -0,07, 1,26, 0,17), (-0,08, -0,07, 1,26, -0,08, -0,11, 1,47, 0,14), (-0,08, -0,11, 1,47, -0,06, -0,14, 1,54, 0,08), (-0,06, -0,14, 1,64, -0,06, -0,14, 1,64, 0,11), (-0,07, 0,04, 0,91, 0,12, 0,07, 0,53, 0,08), (-0,08, -0,14, 0,92, -0,12, -0,32, 0,53, 0,08) | (0,11, -0,45, 1,19, 0,45, 0,03, 1,26, 0,07), (0,41, -0,27, 0,98, 0,15, -0,15, 1,47, 0,07), (0,24, -0,51, 0,95, 0,32, 0,09, 1,5, 0,07), (-0,02, -0,39, 1,43, 0,58, -0,02, 1,02, 0,07) | 0,267 | glieder (0,12, 0,07, 0,53, 0,04, 0,18, 0,09, 0,06), (-0,12, -0,32, 0,53, -0,3, -0,18, 0,13, 0,06), (-0,11, -0,29, 1,35, -0,16, -0,41, 1,14, 0,06), (-0,16, -0,41, 1,14, 0,06, -0,49, 1,1, 0,05); waffe (0,09, -0,41, 1,02, 0,67, -0,71, 0,65, 0,03) | (0,16, -0,46, 1,28, 0,09, -0,24, 2, 0,03) |
| SS_BlockMedium2 | (0,16, 0,09, 0,53, 0,04, 0,18, 0,1, 0,06), (-0,09, -0,29, 0,52, -0,3, -0,17, 0,13, 0,06), (-0,01, -0,27, 1,33, -0,12, -0,36, 1,12, 0,06), (-0,12, -0,36, 1,12, 0,08, -0,46, 1,19, 0,05) | (-0,05, -0,01, 0,88, 0, -0,05, 1,24, 0,17), (0, -0,05, 1,24, 0,05, -0,11, 1,44, 0,14), (0,05, -0,11, 1,44, 0,08, -0,14, 1,51, 0,08), (0,08, -0,14, 1,61, 0,08, -0,14, 1,61, 0,11), (-0,04, 0,08, 0,9, 0,16, 0,09, 0,53, 0,08), (-0,04, -0,11, 0,9, -0,09, -0,29, 0,52, 0,08) | (0,17, -0,38, 1,13, 0,54, 0,09, 1,13, 0,07), (0,4, -0,19, 0,85, 0,3, -0,11, 1,4, 0,07), (0,22, -0,42, 0,85, 0,49, 0,13, 1,4, 0,07), (0,12, -0,34, 1,4, 0,59, 0,05, 0,85, 0,07) | 0,133 | glieder (0,16, 0,09, 0,53, 0,04, 0,18, 0,1, 0,06), (-0,09, -0,29, 0,52, -0,3, -0,17, 0,13, 0,06), (-0,01, -0,27, 1,33, -0,12, -0,36, 1,12, 0,06), (-0,12, -0,36, 1,12, 0,08, -0,45, 1,03, 0,05); waffe (0,1, -0,37, 0,95, 0,56, -0,74, 0,48, 0,03) | (0,2, -0,46, 1,23, 0,13, -0,39, 1,98, 0,03) |
| SS_ParryHigh1 | (0,17, 0,08, 0,52, 0,04, 0,19, 0,09, 0,06), (-0,11, -0,3, 0,52, -0,3, -0,18, 0,12, 0,06), (-0,07, -0,29, 1,3, -0,18, -0,4, 1,11, 0,06), (-0,18, -0,4, 1,11, 0,02, -0,5, 1,19, 0,05) | (-0,04, 0, 0,87, -0,02, -0,06, 1,23, 0,17), (-0,02, -0,06, 1,23, 0, -0,15, 1,42, 0,14), (0, -0,15, 1,42, 0,03, -0,18, 1,5, 0,08), (0,03, -0,18, 1,6, 0,03, -0,18, 1,6, 0,11), (-0,04, 0,09, 0,9, 0,17, 0,08, 0,52, 0,08), (-0,04, -0,09, 0,89, -0,11, -0,3, 0,52, 0,08) | (0,59, -0,42, 1,28, 0,57, 0,09, 1,61, 0,07), (0,85, -0,11, 1,37, 0,31, -0,22, 1,51, 0,07), (0,86, -0,36, 1,21, 0,3, 0,03, 1,68, 0,07), (0,32, -0,47, 1,35, 0,84, 0,14, 1,54, 0,07) | 0,233 | glieder (0,17, 0,08, 0,52, 0,04, 0,19, 0,09, 0,06), (-0,11, -0,3, 0,52, -0,3, -0,18, 0,12, 0,06), (-0,07, -0,29, 1,3, -0,18, -0,4, 1,11, 0,06), (-0,18, -0,4, 1,11, 0,03, -0,51, 1,04, 0,05); waffe (0,08, -0,43, 0,96, 0,53, -0,87, 0,56, 0,03) | (0,14, -0,5, 1,23, 0,07, -0,35, 1,97, 0,03) |
| SS_ParryHigh2 | (0,19, 0,08, 0,51, 0,04, 0,19, 0,09, 0,06), (-0,07, -0,31, 0,56, -0,27, -0,2, 0,16, 0,06), (-0,06, -0,26, 1,3, -0,09, -0,39, 1,09, 0,06), (-0,09, -0,39, 1,09, 0,05, -0,48, 1,25, 0,05) | (0,03, -0,01, 0,89, 0,01, -0,05, 1,25, 0,17), (0,01, -0,05, 1,25, -0,03, -0,12, 1,45, 0,14), (-0,03, -0,12, 1,45, -0,03, -0,15, 1,53, 0,08), (-0,03, -0,15, 1,63, -0,03, -0,15, 1,63, 0,11), (0,05, 0,08, 0,92, 0,19, 0,08, 0,51, 0,08), (0,02, -0,1, 0,92, -0,07, -0,31, 0,56, 0,08) | (0,66, -0,4, 1,74, 0,35, 0,1, 1,86, 0,07), (0,74, -0,04, 1,91, 0,28, -0,27, 1,68, 0,07), (0,89, -0,29, 1,85, 0,12, -0,02, 1,74, 0,07), (0,43, -0,52, 1,62, 0,58, 0,21, 1,97, 0,07) | 0,267 | glieder (0,19, 0,08, 0,51, 0,04, 0,19, 0,09, 0,06), (-0,07, -0,31, 0,56, -0,27, -0,2, 0,16, 0,06), (-0,06, -0,26, 1,3, -0,09, -0,39, 1,09, 0,06), (-0,09, -0,39, 1,09, 0,1, -0,53, 1,11, 0,05); waffe (0,16, -0,5, 1,01, 0,55, -1,12, 0,84, 0,03) | (0,14, -0,48, 1,33, -0,21, -0,27, 1,97, 0,03) |
| SS_ParryLeft | (0,19, 0,1, 0,54, 0,04, 0,14, 0,11, 0,06), (0, -0,23, 0,52, -0,27, -0,16, 0,15, 0,06), (0,26, -0,12, 1,4, 0,2, -0,33, 1,27, 0,06), (0,2, -0,33, 1,27, 0,43, -0,3, 1,34, 0,05) | (0,04, -0,07, 0,9, 0,14, 0,01, 1,24, 0,17), (0,14, 0,01, 1,24, 0,21, 0,07, 1,44, 0,14), (0,21, 0,07, 1,44, 0,26, 0,09, 1,5, 0,08), (0,26, 0,09, 1,6, 0,26, 0,09, 1,6, 0,11), (0, 0,01, 0,92, 0,19, 0,1, 0,54, 0,08), (0,09, -0,15, 0,93, 0, -0,23, 0,52, 0,08) | (0,71, 0,57, 1,45, 0,23, 0,63, 1,08, 0,07), (0,62, 0,77, 1,1, 0,32, 0,43, 1,44, 0,07), (0,86, 0,74, 1,28, 0,08, 0,46, 1,26, 0,07), (0,55, 0,41, 1,62, 0,39, 0,79, 0,91, 0,07) | 0,333 | glieder (0,19, 0,1, 0,54, 0,04, 0,14, 0,11, 0,06), (0, -0,23, 0,52, -0,27, -0,16, 0,15, 0,06), (0,26, -0,12, 1,4, 0,2, -0,33, 1,27, 0,06), (0,2, -0,33, 1,27, 0,42, -0,3, 1,18, 0,05); waffe (0,37, -0,23, 1,1, 0,94, 0,06, 0,71, 0,03) | (0,53, -0,24, 1,36, 0,41, 0,06, 2,04, 0,03) |
| SS_ParryRight | (0,21, 0,12, 0,54, 0,08, 0,26, 0,12, 0,06), (-0,09, -0,15, 0,55, -0,25, -0,24, 0,13, 0,06), (-0,07, -0,21, 1,19, -0,2, -0,16, 0,98, 0,06), (-0,2, -0,16, 0,98, -0,15, -0,38, 1,06, 0,05) | (0,09, 0,13, 0,91, 0,1, -0,06, 1,23, 0,17), (0,1, -0,06, 1,23, 0,06, -0,22, 1,36, 0,14), (0,06, -0,22, 1,36, 0,06, -0,29, 1,41, 0,08), (0,06, -0,29, 1,51, 0,06, -0,29, 1,51, 0,11), (0,14, 0,2, 0,96, 0,21, 0,12, 0,54, 0,08), (0,05, 0,05, 0,91, -0,09, -0,15, 0,55, 0,08) | (0,28, -0,38, 0,74, 0,46, -0,64, 1,24, 0,07), (0,55, -0,66, 0,85, 0,18, -0,36, 1,14, 0,07), (0,47, -0,52, 0,59, 0,27, -0,49, 1,39, 0,07), (0,09, -0,23, 0,88, 0,64, -0,79, 1,1, 0,07) | 0,4 | glieder (0,21, 0,12, 0,54, 0,08, 0,26, 0,12, 0,06), (-0,09, -0,15, 0,55, -0,25, -0,24, 0,13, 0,06), (-0,07, -0,21, 1,19, -0,2, -0,16, 0,98, 0,06), (-0,2, -0,16, 0,98, -0,15, -0,38, 0,9, 0,05); waffe (-0,06, -0,38, 0,82, -0,26, -0,95, 0,37, 0,03) | (-0,08, -0,47, 1,1, -0,16, -0,36, 1,84, 0,03) |

#### arena.form_je_art.held:ROGUE:dagger

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (0,23, 0,15, 0,54, 0,12, 0,17, 0,1, 0,06), (0,09, -0,17, 0,48, -0,15, -0,18, 0,09, 0,06), (-0,09, -0,22, 1,38, -0,01, -0,3, 1,15, 0,06), (-0,01, -0,3, 1,15, 0,23, -0,28, 1,12, 0,05), (0,04, 0,2, 1,37, 0,27, 0,29, 1,31, 0,06), (0,27, 0,29, 1,31, 0,29, 0,22, 1,08, 0,05) | – | – |
| `haltung` | Kampfstehen | – | – |
| `koerper` | (-0,07, 0, 0,84, -0,05, -0,01, 1,21, 0,17), (-0,05, -0,01, 1,21, -0,04, 0, 1,42, 0,14), (-0,04, 0, 1,42, -0,04, 0, 1,51, 0,08), (-0,04, 0, 1,61, -0,04, 0, 1,61, 0,11), (-0,05, 0,09, 0,87, 0,23, 0,15, 0,54, 0,08), (-0,08, -0,09, 0,87, 0,09, -0,17, 0,48, 0,08) | – | `regeln/arena.gd` |

| Eintrag | schild | waffe |
|---|---|---|
| kampf | – | (0,34, -0,25, 1,14, 0,45, -0,46, 1,34, 0,03) |

#### arena.form_je_art.held:ROGUE:dagger.angriffe

Gelesen in: `regeln/arena.gd`

| Eintrag | biss | leib | spitze | t | tief | winkel |
|---|---|---|---|---|---|---|
| Dolch_oben | nein | (0,22, -0,18, 0,78, 0,43, 0, 1,02, 0,17), (0,43, 0, 1,02, 0,52, 0,17, 1,11, 0,14), (0,57, 0,23, 1,25, 0,57, 0,23, 1,25, 0,11), (0,21, -0,09, 0,77, 0,13, 0,11, 0,4, 0,08), (0,26, -0,26, 0,83, 0,57, -0,18, 0,54, 0,08) | (1,18, 0,03, 1,3, 1,08, 0,12, 1,58, 0) | 0,57 | leib (-0,04, -0,35, 0,74, 0,22, -0,11, 0,83, 0,17), (0,22, -0,11, 0,83, 0,37, 0,04, 0,85, 0,14), (0,43, 0,1, 0,95, 0,43, 0,1, 0,95, 0,11), (-0,09, -0,27, 0,76, -0,3, -0,02, 0,48, 0,08), (0,04, -0,4, 0,74, 0,25, -0,1, 0,52, 0,08); spitze (0,54, -0,15, 0,16, 0,82, -0,12, 0,03, 0); t 0,7 |  |
| Hieb | nein | (0,05, 0, 0,76, 0,09, 0, 1,13, 0,17), (0,09, 0, 1,13, 0,12, 0,01, 1,34, 0,14), (0,13, 0,01, 1,52, 0,13, 0,01, 1,52, 0,11), (0,05, 0,09, 0,79, 0,42, 0,15, 0,57, 0,08), (0,04, -0,09, 0,79, 0,19, -0,18, 0,39, 0,08) | (0,67, 0,02, 1,14, 0,87, 0,13, 0,94, 0) | 0,37 | leib (0, 0, 0,78, 0,04, 0, 1,15, 0,17), (0,04, 0, 1,15, 0,07, 0, 1,36, 0,14), (0,07, 0, 1,54, 0,07, 0, 1,54, 0,11), (0,01, 0,09, 0,81, 0,39, 0,16, 0,63, 0,08), (0, -0,09, 0,81, 0,16, -0,18, 0,42, 0,08); spitze (0,55, -0,2, 1,13, 0,75, -0,28, 0,92, 0); t 0,53 |  |
| P1_AttackA | nein | (0,14, -0,02, 0,91, 0,28, 0, 1,25, 0,17), (0,28, 0, 1,25, 0,38, 0,02, 1,44, 0,14), (0,42, 0,02, 1,61, 0,42, 0,02, 1,61, 0,11), (0,09, 0,05, 0,94, 0,3, 0,02, 0,57, 0,08), (0,21, -0,08, 0,91, 0,04, -0,09, 0,52, 0,08) | (0,98, 0,13, 1,18, 1,26, 0, 1,21, 0) | 0,33 | leib (0,14, -0,02, 0,91, 0,28, 0, 1,25, 0,17), (0,28, 0, 1,25, 0,38, 0,02, 1,44, 0,14), (0,42, 0,02, 1,61, 0,42, 0,02, 1,61, 0,11), (0,09, 0,05, 0,94, 0,3, 0,02, 0,57, 0,08), (0,21, -0,08, 0,91, 0,04, -0,09, 0,52, 0,08); spitze (0,98, 0,13, 1,18, 1,26, 0, 1,21, 0); t 0,33 | -3,1 |
| P1_AttackB | nein | (0,16, 0, 0,79, 0,35, 0,11, 1,08, 0,17), (0,35, 0,11, 1,08, 0,49, 0,22, 1,21, 0,14), (0,54, 0,25, 1,36, 0,54, 0,25, 1,36, 0,11), (0,1, 0,06, 0,83, 0,43, 0,08, 0,56, 0,08), (0,24, -0,05, 0,79, 0,02, -0,1, 0,43, 0,08) | (1,27, -0,03, 1,05, 1,42, 0, 1,08, 0) | 0,5 | leib (0,16, 0,02, 0,8, 0,35, 0,12, 1,09, 0,17), (0,35, 0,12, 1,09, 0,49, 0,21, 1,23, 0,14), (0,55, 0,24, 1,38, 0,55, 0,24, 1,38, 0,11), (0,11, 0,08, 0,84, 0,44, 0,08, 0,56, 0,08), (0,24, -0,04, 0,8, 0,03, -0,11, 0,43, 0,08); spitze (1,21, -0,07, 1, 1,36, -0,03, 1,03, 0); t 0,57 | 1,8 |
| P1_AttackC | nein | (0,25, -0,03, 0,88, 0,5, 0,01, 1,15, 0,17), (0,5, 0,01, 1,15, 0,68, 0,05, 1,26, 0,14), (0,74, 0,07, 1,41, 0,74, 0,07, 1,41, 0,11), (0,22, 0,04, 0,93, 0,44, -0,02, 0,57, 0,08), (0,32, -0,1, 0,86, 0,11, -0,1, 0,49, 0,08) | (1,24, -0,07, 0,93, 1,44, 0, 1,15, 0) | 0,5 | leib (0,29, -0,02, 0,87, 0,56, 0,01, 1,11, 0,17), (0,56, 0,01, 1,11, 0,76, 0,05, 1,19, 0,14), (0,83, 0,07, 1,33, 0,83, 0,07, 1,33, 0,11), (0,25, 0,04, 0,93, 0,48, -0,03, 0,57, 0,08), (0,35, -0,08, 0,84, 0,13, -0,09, 0,48, 0,08); spitze (1, -0,05, 0,5, 1,29, 0,03, 0,43, 0); t 0,6 | -14,6 |
| SS_SwordAttack1 | nein | (-0,05, 0,02, 0,86, 0,08, 0,09, 1,19, 0,17), (0,08, 0,09, 1,19, 0,19, 0,15, 1,37, 0,14), (0,23, 0,17, 1,54, 0,23, 0,17, 1,54, 0,11), (-0,1, 0,09, 0,89, 0,16, 0,1, 0,55, 0,08), (0,02, -0,05, 0,87, -0,08, -0,18, 0,48, 0,08) | (0,76, 0,22, 1,1, 1,03, 0,09, 1,11, 0) | 0,2 | leib (-0,05, -0,01, 0,78, 0,08, 0,11, 1,1, 0,17), (0,08, 0,11, 1,1, 0,16, 0,25, 1,24, 0,14), (0,2, 0,29, 1,4, 0,2, 0,29, 1,4, 0,11), (-0,12, 0,03, 0,82, 0,21, 0,11, 0,55, 0,08), (0,04, -0,04, 0,78, -0,07, -0,15, 0,38, 0,08); spitze (0,34, 0,47, 0,72, 0,09, 0,64, 0,69, 0); t 0,57 |  |
| SS_SwordAttack2 | nein | (-0,07, 0,1, 0,85, 0,11, 0,24, 1,14, 0,17), (0,11, 0,24, 1,14, 0,24, 0,37, 1,26, 0,14), (0,29, 0,42, 1,41, 0,29, 0,42, 1,41, 0,11), (-0,13, 0,16, 0,89, 0,17, 0,18, 0,58, 0,08), (0,02, 0,07, 0,85, -0,07, -0,1, 0,47, 0,08) | (0,89, 0,16, 0,9, 1,11, 0,14, 1,12, 0) | 0,53 | leib (-0,05, 0,12, 0,86, 0,17, 0,27, 1,1, 0,17), (0,17, 0,27, 1,1, 0,31, 0,41, 1,19, 0,14), (0,37, 0,46, 1,33, 0,37, 0,46, 1,33, 0,11), (-0,11, 0,17, 0,91, 0,17, 0,2, 0,59, 0,08), (0,03, 0,09, 0,84, -0,06, -0,06, 0,45, 0,08); spitze (0,51, 0,13, 0,51, 0,76, 0,23, 0,37, 0); t 0,67 |  |
| SS_SwordAttack3 | nein | (-0,05, 0,01, 0,79, 0,03, 0,1, 1,14, 0,17), (0,03, 0,1, 1,14, 0,11, 0,17, 1,33, 0,14), (0,15, 0,18, 1,5, 0,15, 0,18, 1,5, 0,11), (-0,11, 0,08, 0,81, 0,21, 0,05, 0,53, 0,08), (0,02, -0,04, 0,82, -0,07, -0,19, 0,43, 0,08) | (0,51, -0,38, 0,94, 0,8, -0,29, 0,92, 0) | 0,9 | leib (-0,05, -0,06, 0,76, 0,02, 0,04, 1,11, 0,17), (0,02, 0,04, 1,11, 0,07, 0,16, 1,28, 0,14), (0,11, 0,2, 1,44, 0,11, 0,2, 1,44, 0,11), (-0,13, -0,03, 0,79, 0,21, 0,04, 0,54, 0,08), (0,04, -0,08, 0,78, -0,08, -0,15, 0,37, 0,08); spitze (0,44, 0,46, 0,81, 0,19, 0,47, 0,65, 0); t 0,8 |  |

#### arena.form_je_art.held:ROGUE:shortbow

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (0,14, 0,16, 0,56, 0,07, 0,15, 0,1, 0,06), (0,03, -0,13, 0,53, -0,12, -0,06, 0,1, 0,06), (0,02, -0,23, 1,4, -0,01, -0,21, 1,15, 0,06), (-0,01, -0,21, 1,15, 0,13, -0,01, 1,17, 0,05), (0,2, 0,16, 1,38, 0,19, 0,3, 1,16, 0,06), (0,19, 0,3, 1,16, 0,39, 0,17, 1,19, 0,05) | – | – |
| `haltung` | Bogen_ruhe_pfeil | – | – |
| `koerper` | (-0,05, 0, 0,92, 0, 0, 1,28, 0,17), (0, 0, 1,28, 0,07, -0,02, 1,49, 0,14), (0,07, -0,02, 1,49, 0,11, -0,03, 1,56, 0,08), (0,11, -0,03, 1,66, 0,11, -0,03, 1,66, 0,11), (-0,03, 0,09, 0,94, 0,14, 0,16, 0,56, 0,08), (-0,06, -0,09, 0,94, 0,03, -0,13, 0,53, 0,08) | – | `regeln/arena.gd` |

| Eintrag | schild | waffe |
|---|---|---|
| kampf | – | – |

#### arena.form_je_art.held:ROGUE:shortbow.angriffe

Gelesen in: `regeln/arena.gd`

| Eintrag | biss | leib | spitze | t | tief |
|---|---|---|---|---|---|
| Hieb | nein | (-0,06, 0, 0,83, -0,04, -0,01, 1,2, 0,17), (-0,04, -0,01, 1,2, -0,03, 0, 1,41, 0,14), (-0,02, 0, 1,59, -0,02, 0, 1,59, 0,11), (-0,05, 0,09, 0,85, 0,31, 0,16, 0,62, 0,08), (-0,07, -0,09, 0,85, 0,11, -0,17, 0,47, 0,08) | (0,2, 0,21, 0,95, 0,41, -0,1, 0,95, 0,02), (0,4, -0,09, 0,97, 0,41, -0,08, 1,11, 0,01), (0,2, 0,21, 0,95, 0,41, -0,1, 0,95, 0,02) | 0,7 | leib (-0,12, 0, 0,78, -0,09, -0,01, 1,14, 0,17), (-0,09, -0,01, 1,14, -0,07, -0,02, 1,35, 0,14), (-0,06, -0,02, 1,54, -0,06, -0,02, 1,54, 0,11), (-0,09, 0,08, 0,8, 0,25, 0,15, 0,55, 0,08), (-0,15, -0,09, 0,8, 0,12, -0,17, 0,47, 0,08); spitze (0,02, 0,24, 0,92, 0,33, 0,04, 0,81, 0,02), (0,32, 0,05, 0,83, 0,37, 0,05, 0,96, 0,01), (0,02, 0,24, 0,92, 0,33, 0,04, 0,81, 0,02); t 0,2 |
| SS_SwordAttack1 | nein | (0, 0,07, 0,86, 0,15, 0,07, 1,19, 0,17), (0,15, 0,07, 1,19, 0,29, 0,08, 1,35, 0,14), (0,34, 0,08, 1,52, 0,34, 0,08, 1,52, 0,11), (-0,02, 0,16, 0,88, 0,22, 0,09, 0,53, 0,08), (0,04, -0,01, 0,87, -0,04, -0,23, 0,51, 0,08) | (0,53, 0,13, 0,9, 0,64, -0,06, 1,21, 0,02), (0,63, -0,03, 1,2, 0,57, 0,06, 1,28, 0,01), (0,53, 0,13, 0,9, 0,64, -0,06, 1,21, 0,02) | 0,8 | leib (-0,05, -0,01, 0,78, 0,08, 0,11, 1,1, 0,17), (0,08, 0,11, 1,1, 0,16, 0,25, 1,24, 0,14), (0,2, 0,29, 1,4, 0,2, 0,29, 1,4, 0,11), (-0,12, 0,03, 0,82, 0,21, 0,11, 0,55, 0,08), (0,04, -0,04, 0,78, -0,07, -0,15, 0,38, 0,08); spitze (0,11, 0,3, 0,78, 0,37, 0,27, 1,05, 0,02), (0,35, 0,27, 1,05, 0,26, 0,31, 1,15, 0,01), (0,11, 0,3, 0,78, 0,38, 0,27, 1,05, 0,02); t 0,57 |
| SS_SwordAttack2 | nein | (0,03, 0,09, 0,92, 0,2, 0,14, 1,24, 0,17), (0,2, 0,14, 1,24, 0,35, 0,19, 1,39, 0,14), (0,4, 0,21, 1,55, 0,4, 0,21, 1,55, 0,11), (-0,01, 0,17, 0,95, 0,2, 0,13, 0,57, 0,08), (0,08, 0,02, 0,93, -0,03, -0,18, 0,56, 0,08) | (0,62, 0,24, 1,03, 0,69, 0,2, 1,4, 0,02), (0,67, 0,21, 1,38, 0,57, 0,3, 1,41, 0,01), (0,62, 0,24, 1,03, 0,69, 0,2, 1,4, 0,02) | 0,97 | leib (-0,05, 0,12, 0,86, 0,18, 0,27, 1,1, 0,17), (0,18, 0,27, 1,1, 0,32, 0,41, 1,19, 0,14), (0,38, 0,45, 1,33, 0,38, 0,45, 1,33, 0,11), (-0,11, 0,17, 0,91, 0,17, 0,2, 0,59, 0,08), (0,04, 0,09, 0,84, -0,05, -0,07, 0,45, 0,08); spitze (0,25, 0,6, 0,86, 0,46, 0,65, 1,17, 0,02), (0,44, 0,65, 1,17, 0,33, 0,63, 1,25, 0,01), (0,25, 0,6, 0,86, 0,46, 0,66, 1,17, 0,02); t 0,7 |
| SS_SwordAttack3 | nein | (-0,05, 0,08, 0,88, 0,05, 0,06, 1,23, 0,17), (0,05, 0,06, 1,23, 0,11, 0,01, 1,43, 0,14), (0,15, -0,02, 1,6, 0,15, -0,02, 1,6, 0,11), (-0,04, 0,17, 0,89, 0,15, 0,1, 0,52, 0,08), (-0,05, -0,01, 0,91, -0,13, -0,24, 0,55, 0,08) | (0,61, -0,03, 1,07, 0,53, -0,3, 1,32, 0,02), (0,52, -0,27, 1,32, 0,45, -0,18, 1,39, 0,01), (0,61, -0,03, 1,07, 0,52, -0,3, 1,32, 0,02) | 1,27 | leib (-0,05, -0,06, 0,76, 0,02, 0,04, 1,11, 0,17), (0,02, 0,04, 1,11, 0,07, 0,16, 1,28, 0,14), (0,11, 0,2, 1,44, 0,11, 0,2, 1,44, 0,11), (-0,13, -0,03, 0,79, 0,21, 0,04, 0,54, 0,08), (0,04, -0,08, 0,78, -0,08, -0,15, 0,37, 0,08); spitze (0,04, 0,31, 0,9, 0,26, 0,22, 1,19, 0,02), (0,23, 0,22, 1,19, 0,12, 0,23, 1,27, 0,01), (0,04, 0,31, 0,9, 0,26, 0,22, 1,19, 0,02); t 0,8 |

#### arena.form_je_art.held:WIZARD:quarterstaff

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (0,23, 0,15, 0,54, 0,12, 0,17, 0,1, 0,06), (0,09, -0,17, 0,48, -0,15, -0,18, 0,09, 0,06), (-0,09, -0,22, 1,38, -0,01, -0,3, 1,15, 0,06), (-0,01, -0,3, 1,15, 0,23, -0,28, 1,12, 0,05), (0,04, 0,2, 1,37, 0,27, 0,29, 1,31, 0,06), (0,27, 0,29, 1,31, 0,29, 0,22, 1,08, 0,05) | – | – |
| `haltung` | Kampfstehen | – | – |
| `koerper` | (-0,07, 0, 0,84, -0,05, -0,01, 1,21, 0,17), (-0,05, -0,01, 1,21, -0,04, 0, 1,42, 0,14), (-0,04, 0, 1,42, -0,04, 0, 1,51, 0,08), (-0,04, 0, 1,61, -0,04, 0, 1,61, 0,11), (-0,05, 0,09, 0,87, 0,23, 0,15, 0,54, 0,08), (-0,08, -0,09, 0,87, 0,09, -0,17, 0,48, 0,08) | – | `regeln/arena.gd` |

| Eintrag | schild | waffe |
|---|---|---|
| kampf | – | (0,01, 0,43, 0,52, 0,59, -0,73, 1,61, 0) |

#### arena.form_je_art.held:WIZARD:quarterstaff.angriffe

Gelesen in: `regeln/arena.gd`

| Eintrag | biss | leib | spitze | t | tief |
|---|---|---|---|---|---|
| Stab_sprung | nein | (0,01, 0,2, 0,64, 0,27, 0,18, 0,9, 0,17), (0,27, 0,18, 0,9, 0,46, 0,21, 0,99, 0,14), (0,54, 0,22, 1,12, 0,54, 0,22, 1,12, 0,11), (0, 0,28, 0,69, 0,41, 0,25, 0,55, 0,08), (0,05, 0,12, 0,62, -0,06, -0,19, 0,34, 0,08) | (0,28, 0,11, 0,34, 1,96, -0,03, 0,58, 0) | 1,57 | leib (-0,08, 0,17, 0,63, 0,16, 0,16, 0,91, 0,17), (0,16, 0,16, 0,91, 0,34, 0,19, 1,02, 0,14), (0,42, 0,21, 1,15, 0,42, 0,21, 1,15, 0,11), (-0,09, 0,25, 0,67, 0,32, 0,24, 0,56, 0,08), (-0,03, 0,09, 0,62, -0,07, -0,24, 0,34, 0,08); spitze (0,17, 0,1, 0,46, 1,81, 0,04, 0,01, 0); t 1,47 |
| Stab_vor | nein | (0,13, 0,08, 0,75, 0,34, 0,12, 1,05, 0,17), (0,34, 0,12, 1,05, 0,48, 0,18, 1,2, 0,14), (0,54, 0,2, 1,35, 0,54, 0,2, 1,35, 0,11), (0,12, 0,17, 0,78, 0,48, 0,11, 0,56, 0,08), (0,17, 0, 0,76, -0,07, -0,12, 0,42, 0,08) | (0,43, 0,03, 0,59, 2,11, 0,23, 0,78, 0) | 1 | leib (0,12, 0,09, 0,75, 0,32, 0,15, 1,05, 0,17), (0,32, 0,15, 1,05, 0,46, 0,22, 1,2, 0,14), (0,52, 0,25, 1,35, 0,52, 0,25, 1,35, 0,11), (0,1, 0,17, 0,78, 0,47, 0,13, 0,56, 0,08), (0,17, 0,01, 0,75, -0,06, -0,12, 0,41, 0,08); spitze (0,4, 0,02, 0,69, 1,95, 0,33, 0,08, 0); t 0,93 |

#### arena.form_je_art.held:FIGHTER:rapier

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (0,17, 0,08, 0,53, 0,04, 0,18, 0,1, 0,06), (-0,1, -0,29, 0,52, -0,3, -0,17, 0,12, 0,06), (0,02, -0,25, 1,31, -0,08, -0,33, 1,09, 0,06), (-0,08, -0,33, 1,09, 0,12, -0,44, 1,17, 0,05) | – | – |
| `haltung` | SS_IdleCombat | – | – |
| `koerper` | (-0,05, 0, 0,87, 0,03, -0,04, 1,23, 0,17), (0,03, -0,04, 1,23, 0,11, -0,1, 1,42, 0,14), (0,11, -0,1, 1,42, 0,15, -0,12, 1,49, 0,08), (0,15, -0,12, 1,59, 0,15, -0,12, 1,59, 0,11), (-0,05, 0,09, 0,9, 0,17, 0,08, 0,53, 0,08), (-0,05, -0,09, 0,9, -0,1, -0,29, 0,52, 0,08) | – | `regeln/arena.gd` |

| Eintrag | schild | tief | waffe |
|---|---|---|---|
| abwehr | (0,04, -0,47, 1,17, 0,39, 0, 1,29, 0,07), (0,38, -0,3, 1,01, 0,05, -0,17, 1,45, 0,07), (0,2, -0,54, 0,95, 0,23, 0,06, 1,51, 0,07), (-0,12, -0,41, 1,39, 0,55, -0,07, 1,07, 0,07) | glieder (0,09, 0,06, 0,52, 0,04, 0,18, 0,08, 0,06), (-0,15, -0,34, 0,51, -0,31, -0,16, 0,12, 0,06), (-0,19, -0,3, 1,32, -0,25, -0,46, 1,13, 0,06), (-0,25, -0,46, 1,13, -0,04, -0,55, 1,1, 0,05); waffe (0, -0,48, 1,02, 0,55, -0,88, 0,69, 0,03) | (0,04, -0,52, 1,3, -0,11, -0,31, 2,01, 0,03) |
| kampf | (0,55, -0,33, 1, 0,62, 0,24, 1,18, 0,07), (0,72, 0,01, 0,85, 0,45, -0,11, 1,33, 0,07), (0,68, -0,27, 0,76, 0,49, 0,18, 1,42, 0,07), (0,42, -0,39, 1,24, 0,75, 0,3, 0,93, 0,07) | glieder (0,17, 0,08, 0,53, 0,04, 0,18, 0,1, 0,06), (-0,1, -0,29, 0,52, -0,3, -0,17, 0,12, 0,06), (0,02, -0,25, 1,31, -0,08, -0,33, 1,09, 0,06), (-0,08, -0,33, 1,09, 0,12, -0,43, 1,01, 0,05); waffe (0,14, -0,36, 0,92, 0,59, -0,77, 0,47, 0,03) | (0,23, -0,44, 1,21, 0,14, -0,37, 1,95, 0,03) |

#### arena.form_je_art.held:FIGHTER:rapier.angriffe

Gelesen in: `regeln/arena.gd`

| Eintrag | biss | leib | spitze | t | tief | winkel | stich |
|---|---|---|---|---|---|---|---|
| Dolch_oben | nein | (-0,04, -0,33, 0,74, 0,25, -0,15, 0,86, 0,17), (0,25, -0,15, 0,86, 0,43, -0,04, 0,9, 0,14), (0,5, 0,01, 1,01, 0,5, 0,01, 1,01, 0,11), (-0,08, -0,25, 0,76, -0,26, 0,03, 0,48, 0,08), (0,04, -0,39, 0,73, 0,29, -0,11, 0,52, 0,08), (-0,35, -0,15, 1,4, 0,17, 0,12, 1,25, 0,07), (0,04, -0,14, 1,55, -0,22, 0,1, 1,11, 0,07), (-0,22, -0,27, 1,62, 0,04, 0,24, 1,03, 0,07), (-0,48, -0,03, 1,18, 0,3, 0, 1,47, 0,07) | (0,66, -0,16, 0,21, 1,37, -0,22, -0,02, 0) | 0,63 | leib (-0,05, -0,35, 0,73, 0,24, -0,16, 0,85, 0,17), (0,24, -0,16, 0,85, 0,42, -0,06, 0,91, 0,14), (0,49, -0,02, 1,02, 0,49, -0,02, 1,02, 0,11), (-0,1, -0,27, 0,75, -0,28, -0,01, 0,46, 0,08), (0,03, -0,4, 0,72, 0,28, -0,11, 0,53, 0,08), (-0,42, -0,15, 1,19, 0,14, 0,06, 1,25, 0,07), (-0,12, -0,19, 1,46, -0,16, 0,1, 0,98, 0,07), (-0,4, -0,29, 1,43, 0,12, 0,2, 1,01, 0,07), (-0,44, 0, 0,94, 0,16, -0,09, 1,5, 0,07); spitze (0,47, -0,28, 0,17, 1,15, -0,29, -0,16, 0); t 1,23 |  |  |
| Hieb | nein | (0,02, 0, 0,77, 0,05, 0, 1,14, 0,17), (0,05, 0, 1,14, 0,09, 0,01, 1,35, 0,14), (0,09, 0,01, 1,53, 0,09, 0,01, 1,53, 0,11), (0,03, 0,09, 0,8, 0,41, 0,16, 0,63, 0,08), (0,01, -0,09, 0,8, 0,17, -0,18, 0,41, 0,08), (-0,07, 0,34, 0,78, 0,08, 0,55, 1,32, 0,07), (-0,23, 0,6, 1,05, 0,24, 0,28, 1,05, 0,07), (-0,3, 0,5, 0,78, 0,31, 0,39, 1,32, 0,07), (0,16, 0,18, 0,78, -0,16, 0,71, 1,32, 0,07) | (0,58, -0,13, 1,37, 1,24, 0,19, 1,21, 0) | 0,33 | leib (0, 0, 0,78, 0,04, 0, 1,15, 0,17), (0,04, 0, 1,15, 0,07, 0, 1,36, 0,14), (0,07, 0, 1,54, 0,07, 0, 1,54, 0,11), (0,01, 0,09, 0,81, 0,39, 0,16, 0,63, 0,08), (0, -0,09, 0,81, 0,16, -0,18, 0,42, 0,08), (-0,05, 0,33, 0,78, 0,09, 0,54, 1,32, 0,07), (-0,21, 0,6, 1,05, 0,24, 0,27, 1,06, 0,07), (-0,28, 0,5, 0,77, 0,31, 0,38, 1,33, 0,07), (0,17, 0,17, 0,79, -0,14, 0,71, 1,32, 0,07); spitze (0,55, -0,2, 1,13, 1,05, -0,41, 0,6, 0); t 0,53 |  |  |
| P1_AttackA | nein | (0,14, 0,01, 0,91, 0,3, 0,08, 1,23, 0,17), (0,3, 0,08, 1,23, 0,43, 0,14, 1,39, 0,14), (0,48, 0,16, 1,55, 0,48, 0,16, 1,55, 0,11), (0,08, 0,07, 0,94, 0,29, 0,07, 0,57, 0,08), (0,22, -0,04, 0,91, 0,05, -0,08, 0,52, 0,08) | (0,91, 0,26, 0,92, 1,83, 0, 0,8, 0) | 0,33 | leib (0,14, 0,01, 0,91, 0,3, 0,08, 1,23, 0,17), (0,3, 0,08, 1,23, 0,43, 0,14, 1,39, 0,14), (0,48, 0,16, 1,55, 0,48, 0,16, 1,55, 0,11), (0,08, 0,07, 0,94, 0,29, 0,07, 0,57, 0,08), (0,22, -0,04, 0,91, 0,05, -0,08, 0,52, 0,08); spitze (0,91, 0,26, 0,92, 1,83, 0, 0,8, 0); t 0,33 | 6,5 |  |
| P1_AttackB | nein | (0,15, -0,02, 0,8, 0,37, 0,1, 1,07, 0,17), (0,37, 0,1, 1,07, 0,53, 0,22, 1,15, 0,14), (0,59, 0,25, 1,3, 0,59, 0,25, 1,3, 0,11), (0,1, 0,05, 0,84, 0,42, 0,05, 0,56, 0,08), (0,23, -0,07, 0,8, 0, -0,1, 0,44, 0,08) | (1,89, -0,02, 0,81, 2,04, 0, 0,8, 0) | 0,47 | leib (0,17, 0, 0,8, 0,39, 0,11, 1,06, 0,17), (0,39, 0,11, 1,06, 0,56, 0,21, 1,15, 0,14), (0,62, 0,23, 1,3, 0,62, 0,23, 1,3, 0,11), (0,11, 0,07, 0,84, 0,44, 0,05, 0,56, 0,08), (0,24, -0,05, 0,8, 0,02, -0,11, 0,43, 0,08); spitze (1,79, -0,07, 0,65, 1,93, -0,04, 0,62, 0); t 0,57 | -2,3 | ja |
| P1_AttackC | nein | (0,26, -0,06, 0,88, 0,53, -0,05, 1,13, 0,17), (0,53, -0,05, 1,13, 0,72, -0,02, 1,23, 0,14), (0,79, -0,01, 1,37, 0,79, -0,01, 1,37, 0,11), (0,23, 0,01, 0,93, 0,45, -0,07, 0,57, 0,08), (0,33, -0,13, 0,86, 0,1, -0,1, 0,49, 0,08) | (1,11, -0,21, 0,67, 2,05, 0, 0,68, 0) | 0,53 | leib (0,28, -0,06, 0,87, 0,56, -0,05, 1,11, 0,17), (0,56, -0,05, 1,11, 0,76, -0,03, 1,19, 0,14), (0,83, -0,02, 1,33, 0,83, -0,02, 1,33, 0,11), (0,25, 0,01, 0,93, 0,48, -0,08, 0,57, 0,08), (0,34, -0,12, 0,84, 0,12, -0,1, 0,48, 0,08); spitze (0,99, -0,16, 0,5, 1,91, 0, 0,27, 0); t 0,6 | -20,8 |  |
| SS_SwordAttack1 | nein | (-0,05, 0,02, 0,86, 0,08, 0,09, 1,19, 0,17), (0,08, 0,09, 1,19, 0,19, 0,15, 1,37, 0,14), (0,23, 0,17, 1,54, 0,23, 0,17, 1,54, 0,11), (-0,1, 0,09, 0,89, 0,16, 0,1, 0,55, 0,08), (0,02, -0,05, 0,87, -0,08, -0,18, 0,48, 0,08), (0,44, 0,24, 0,79, 0,14, 0,7, 1,05, 0,07), (0,24, 0,58, 0,66, 0,33, 0,36, 1,17, 0,07), (0,39, 0,35, 0,54, 0,18, 0,58, 1,3, 0,07), (0,48, 0,13, 1,05, 0,09, 0,81, 0,79, 0,07) | (0,76, 0,22, 1,1, 1,44, -0,11, 1,12, 0) | 0,2 | leib (-0,05, -0,01, 0,86, 0,09, 0,1, 1,18, 0,17), (0,09, 0,1, 1,18, 0,19, 0,22, 1,33, 0,14), (0,23, 0,25, 1,49, 0,23, 0,25, 1,49, 0,11), (-0,12, 0,04, 0,89, 0,16, 0,07, 0,57, 0,08), (0,03, -0,05, 0,86, -0,08, -0,16, 0,46, 0,08), (0,26, 0,31, 0,7, -0,1, 0,67, 1,01, 0,07), (-0,04, 0,57, 0,62, 0,21, 0,41, 1,1, 0,07), (0,14, 0,39, 0,46, 0,02, 0,59, 1,25, 0,07), (0,39, 0,23, 0,94, -0,23, 0,75, 0,77, 0,07); spitze (0,59, 0,42, 0,81, 0,34, 1,11, 0,65, 0); t 0,3 |  |  |
| SS_SwordAttack2 | nein | (-0,06, 0,11, 0,85, 0,13, 0,26, 1,13, 0,17), (0,13, 0,26, 1,13, 0,26, 0,39, 1,24, 0,14), (0,31, 0,44, 1,38, 0,31, 0,44, 1,38, 0,11), (-0,13, 0,17, 0,9, 0,17, 0,19, 0,59, 0,08), (0,02, 0,08, 0,85, -0,07, -0,08, 0,46, 0,08), (0,38, 0,53, 0,73, -0,17, 0,73, 0,88, 0,07), (0,02, 0,61, 0,54, 0,19, 0,65, 1,07, 0,07), (0,29, 0,51, 0,46, -0,08, 0,75, 1,15, 0,07), (0,46, 0,56, 0,99, -0,25, 0,71, 0,61, 0,07) | (0,77, 0,12, 0,71, 1,51, 0,22, 0,76, 0) | 0,57 | leib (-0,05, 0,12, 0,86, 0,17, 0,27, 1,1, 0,17), (0,17, 0,27, 1,1, 0,31, 0,41, 1,19, 0,14), (0,37, 0,46, 1,33, 0,37, 0,46, 1,33, 0,11), (-0,11, 0,17, 0,91, 0,17, 0,2, 0,59, 0,08), (0,03, 0,09, 0,84, -0,06, -0,06, 0,45, 0,08), (0,31, 0,61, 0,66, -0,2, 0,73, 0,95, 0,07), (-0,09, 0,65, 0,56, 0,19, 0,69, 1,05, 0,07), (0,17, 0,59, 0,42, -0,06, 0,75, 1,19, 0,07), (0,45, 0,63, 0,91, -0,34, 0,71, 0,7, 0,07); spitze (0,51, 0,13, 0,51, 1,14, 0,36, 0,15, 0); t 0,67 |  |  |
| SS_SwordAttack3 | nein | (-0,05, 0,01, 0,79, 0,03, 0,1, 1,14, 0,17), (0,03, 0,1, 1,14, 0,11, 0,17, 1,33, 0,14), (0,15, 0,18, 1,5, 0,15, 0,18, 1,5, 0,11), (-0,11, 0,08, 0,81, 0,21, 0,05, 0,53, 0,08), (0,02, -0,04, 0,82, -0,07, -0,19, 0,43, 0,08), (0,31, 0,24, 0,74, 0,06, 0,72, 1,01, 0,07), (0,13, 0,59, 0,63, 0,24, 0,36, 1,13, 0,07), (0,26, 0,36, 0,49, 0,12, 0,6, 1,26, 0,07), (0,37, 0,13, 0,99, 0,01, 0,83, 0,76, 0,07) | (0,51, -0,38, 0,94, 1,22, -0,15, 0,88, 0) | 0,9 | leib (-0,05, -0,03, 0,77, 0,02, 0,06, 1,11, 0,17), (0,02, 0,06, 1,11, 0,09, 0,17, 1,29, 0,14), (0,13, 0,2, 1,46, 0,13, 0,2, 1,46, 0,11), (-0,13, 0,02, 0,79, 0,22, 0,04, 0,53, 0,08), (0,03, -0,07, 0,79, -0,09, -0,17, 0,39, 0,08), (0,2, 0,29, 0,7, -0,17, 0,65, 1, 0,07), (-0,09, 0,57, 0,61, 0,12, 0,38, 1,09, 0,07), (0,09, 0,39, 0,46, -0,07, 0,56, 1,25, 0,07), (0,31, 0,2, 0,94, -0,28, 0,75, 0,76, 0,07); spitze (0,67, 0,14, 0,86, 0,31, 0,54, 0,34, 0); t 0,83 |  |  |
| P1_AttackB_tief | nein | (0,15, -0,01, 0,8, 0,38, 0,12, 1,04, 0,17), (0,38, 0,12, 1,04, 0,54, 0,25, 1,09, 0,14), (0,6, 0,28, 1,24, 0,6, 0,28, 1,24, 0,11), (0,09, 0,05, 0,84, 0,42, 0,06, 0,56, 0,08), (0,23, -0,06, 0,8, 0, -0,1, 0,44, 0,08) | (1,86, -0,02, 0,59, 2, 0, 0,56, 0) | 0,47 | leib (0,16, 0,01, 0,8, 0,4, 0,12, 1,04, 0,17), (0,4, 0,12, 1,04, 0,58, 0,23, 1,09, 0,14), (0,64, 0,26, 1,24, 0,64, 0,26, 1,24, 0,11), (0,11, 0,07, 0,84, 0,44, 0,06, 0,56, 0,08), (0,24, -0,05, 0,8, 0,03, -0,11, 0,43, 0,08); spitze (1,72, -0,08, 0,43, 1,86, -0,06, 0,38, 0); t 0,57 | -1,3 | ja |
| P1_Stich_kurz | nein | (0,11, -0,01, 0,72, 0,2, 0,01, 1,07, 0,17), (0,2, 0,01, 1,07, 0,29, 0,04, 1,26, 0,14), (0,31, 0,04, 1,44, 0,31, 0,04, 1,44, 0,11), (0,12, 0,08, 0,74, 0,5, 0,14, 0,57, 0,08), (0,1, -0,1, 0,74, 0,22, -0,19, 0,34, 0,08) | (1,44, -0,01, 0,73, 1,57, 0, 0,64, 0) | 0,33 | leib (0,09, -0,01, 0,73, 0,18, 0,01, 1,08, 0,17), (0,18, 0,01, 1,08, 0,28, 0,03, 1,27, 0,14), (0,29, 0,04, 1,45, 0,29, 0,04, 1,45, 0,11), (0,1, 0,08, 0,75, 0,5, 0,14, 0,6, 0,08), (0,09, -0,1, 0,75, 0,21, -0,19, 0,35, 0,08); spitze (1,42, -0,16, 0,71, 1,54, -0,18, 0,62, 0); t 0,4 | -1,3 | ja |

#### arena.form_je_art.held:FIGHTER:rapier.wehr

| Eintrag | glieder | koerper | schild | t | tief | waffe |
|---|---|---|---|---|---|---|
| SS_BlockHeavy1 | (0,13, 0,07, 0,55, 0,07, 0,18, 0,11, 0,06), (-0,1, -0,32, 0,58, -0,28, -0,2, 0,18, 0,06), (-0,21, -0,27, 1,34, -0,2, -0,46, 1,18, 0,06), (-0,2, -0,46, 1,18, -0,03, -0,55, 1,32, 0,05) | (-0,02, -0,05, 0,93, -0,1, -0,06, 1,29, 0,17), (-0,1, -0,06, 1,29, -0,18, -0,11, 1,48, 0,14), (-0,18, -0,11, 1,48, -0,2, -0,14, 1,56, 0,08), (-0,2, -0,14, 1,66, -0,2, -0,14, 1,66, 0,11), (-0,01, 0,05, 0,95, 0,13, 0,07, 0,55, 0,08), (-0,03, -0,13, 0,96, -0,1, -0,32, 0,58, 0,08) | (0,09, -0,44, 1,21, 0,38, -0,07, 1,58, 0,07), (0,48, -0,34, 1,28, -0,01, -0,17, 1,51, 0,07), (0,33, -0,52, 1,1, 0,13, 0,02, 1,69, 0,07), (-0,16, -0,35, 1,32, 0,63, -0,15, 1,47, 0,07) | 0,233 | glieder (0,13, 0,07, 0,55, 0,07, 0,18, 0,11, 0,06), (-0,1, -0,32, 0,58, -0,28, -0,2, 0,18, 0,06), (-0,21, -0,27, 1,34, -0,2, -0,46, 1,18, 0,06), (-0,2, -0,46, 1,18, 0,01, -0,58, 1,17, 0,05); waffe (0,05, -0,52, 1,08, 0,49, -1,04, 0,74, 0,03) | (0,08, -0,55, 1,38, -0,12, -0,41, 2,09, 0,03) |
| SS_BlockHeavy2 | (0,16, 0,07, 0,51, 0,03, 0,18, 0,09, 0,06), (-0,1, -0,31, 0,51, -0,31, -0,17, 0,13, 0,06), (-0,16, -0,29, 1,31, -0,15, -0,48, 1,15, 0,06), (-0,15, -0,48, 1,15, 0,02, -0,49, 1,31, 0,05) | (-0,04, -0,05, 0,87, -0,1, -0,07, 1,23, 0,17), (-0,1, -0,07, 1,23, -0,17, -0,11, 1,43, 0,14), (-0,17, -0,11, 1,43, -0,19, -0,13, 1,51, 0,08), (-0,19, -0,13, 1,61, -0,19, -0,13, 1,61, 0,11), (-0,04, 0,04, 0,89, 0,16, 0,07, 0,51, 0,08), (-0,04, -0,14, 0,9, -0,1, -0,31, 0,51, 0,08) | (0,28, -0,43, 1,42, 0,43, 0,13, 1,55, 0,07), (0,59, -0,18, 1,33, 0,12, -0,12, 1,64, 0,07), (0,52, -0,46, 1,27, 0,2, 0,16, 1,7, 0,07), (0,05, -0,41, 1,57, 0,67, 0,11, 1,4, 0,07) | 0,267 | glieder (0,16, 0,07, 0,51, 0,03, 0,18, 0,09, 0,06), (-0,1, -0,31, 0,51, -0,31, -0,17, 0,13, 0,06), (-0,16, -0,29, 1,31, -0,15, -0,48, 1,15, 0,06), (-0,15, -0,48, 1,15, 0,08, -0,53, 1,17, 0,05); waffe (0,13, -0,46, 1,09, 0,6, -0,92, 0,73, 0,03) | (0,12, -0,45, 1,37, -0,13, -0,45, 2,08, 0,03) |
| SS_BlockLight | (0,16, 0,08, 0,52, 0,03, 0,18, 0,09, 0,06), (-0,09, -0,3, 0,51, -0,3, -0,17, 0,13, 0,06), (-0,09, -0,29, 1,31, -0,12, -0,43, 1,11, 0,06), (-0,12, -0,43, 1,11, 0,07, -0,5, 1,24, 0,05) | (-0,04, -0,04, 0,88, -0,07, -0,06, 1,24, 0,17), (-0,07, -0,06, 1,24, -0,1, -0,11, 1,45, 0,14), (-0,1, -0,11, 1,45, -0,1, -0,13, 1,53, 0,08), (-0,1, -0,13, 1,63, -0,1, -0,13, 1,63, 0,11), (-0,05, 0,05, 0,9, 0,16, 0,08, 0,52, 0,08), (-0,04, -0,13, 0,9, -0,09, -0,3, 0,51, 0,08) | (0,34, -0,44, 1,39, 0,5, 0,13, 1,49, 0,07), (0,65, -0,2, 1,28, 0,18, -0,12, 1,59, 0,07), (0,57, -0,48, 1,23, 0,27, 0,17, 1,64, 0,07), (0,1, -0,4, 1,54, 0,73, 0,09, 1,33, 0,07) | 0,167 | glieder (0,16, 0,08, 0,52, 0,03, 0,18, 0,09, 0,06), (-0,09, -0,3, 0,51, -0,3, -0,17, 0,13, 0,06), (-0,09, -0,29, 1,31, -0,12, -0,43, 1,11, 0,06), (-0,12, -0,43, 1,11, 0,1, -0,52, 1,08, 0,05); waffe (0,12, -0,46, 0,98, 0,65, -0,89, 0,65, 0,03) | (0,17, -0,49, 1,3, -0,08, -0,42, 2,01, 0,03) |
| SS_BlockMedium1 | (0,12, 0,07, 0,53, 0,04, 0,18, 0,09, 0,06), (-0,12, -0,32, 0,53, -0,3, -0,18, 0,13, 0,06), (-0,11, -0,29, 1,35, -0,16, -0,41, 1,14, 0,06), (-0,16, -0,41, 1,14, 0,04, -0,48, 1,25, 0,05) | (-0,08, -0,05, 0,89, -0,08, -0,07, 1,26, 0,17), (-0,08, -0,07, 1,26, -0,08, -0,11, 1,47, 0,14), (-0,08, -0,11, 1,47, -0,06, -0,14, 1,54, 0,08), (-0,06, -0,14, 1,64, -0,06, -0,14, 1,64, 0,11), (-0,07, 0,04, 0,91, 0,12, 0,07, 0,53, 0,08), (-0,08, -0,14, 0,92, -0,12, -0,32, 0,53, 0,08) | (0,11, -0,45, 1,19, 0,45, 0,03, 1,26, 0,07), (0,41, -0,27, 0,98, 0,15, -0,15, 1,47, 0,07), (0,24, -0,51, 0,95, 0,32, 0,09, 1,5, 0,07), (-0,02, -0,39, 1,43, 0,58, -0,02, 1,02, 0,07) | 0,267 | glieder (0,12, 0,07, 0,53, 0,04, 0,18, 0,09, 0,06), (-0,12, -0,32, 0,53, -0,3, -0,18, 0,13, 0,06), (-0,11, -0,29, 1,35, -0,16, -0,41, 1,14, 0,06), (-0,16, -0,41, 1,14, 0,06, -0,49, 1,1, 0,05); waffe (0,09, -0,41, 1,02, 0,67, -0,71, 0,65, 0,03) | (0,16, -0,46, 1,28, 0,09, -0,24, 2, 0,03) |
| SS_BlockMedium2 | (0,16, 0,09, 0,53, 0,04, 0,18, 0,1, 0,06), (-0,09, -0,29, 0,52, -0,3, -0,17, 0,13, 0,06), (-0,01, -0,27, 1,33, -0,12, -0,36, 1,12, 0,06), (-0,12, -0,36, 1,12, 0,08, -0,46, 1,19, 0,05) | (-0,05, -0,01, 0,88, 0, -0,05, 1,24, 0,17), (0, -0,05, 1,24, 0,05, -0,11, 1,44, 0,14), (0,05, -0,11, 1,44, 0,08, -0,14, 1,51, 0,08), (0,08, -0,14, 1,61, 0,08, -0,14, 1,61, 0,11), (-0,04, 0,08, 0,9, 0,16, 0,09, 0,53, 0,08), (-0,04, -0,11, 0,9, -0,09, -0,29, 0,52, 0,08) | (0,17, -0,38, 1,13, 0,54, 0,09, 1,13, 0,07), (0,4, -0,19, 0,85, 0,3, -0,11, 1,4, 0,07), (0,22, -0,42, 0,85, 0,49, 0,13, 1,4, 0,07), (0,12, -0,34, 1,4, 0,59, 0,05, 0,85, 0,07) | 0,133 | glieder (0,16, 0,09, 0,53, 0,04, 0,18, 0,1, 0,06), (-0,09, -0,29, 0,52, -0,3, -0,17, 0,13, 0,06), (-0,01, -0,27, 1,33, -0,12, -0,36, 1,12, 0,06), (-0,12, -0,36, 1,12, 0,08, -0,45, 1,03, 0,05); waffe (0,1, -0,37, 0,95, 0,56, -0,74, 0,48, 0,03) | (0,2, -0,46, 1,23, 0,13, -0,39, 1,98, 0,03) |
| SS_ParryHigh1 | (0,17, 0,08, 0,52, 0,04, 0,19, 0,09, 0,06), (-0,11, -0,3, 0,52, -0,3, -0,18, 0,12, 0,06), (-0,07, -0,29, 1,3, -0,18, -0,4, 1,11, 0,06), (-0,18, -0,4, 1,11, 0,02, -0,5, 1,19, 0,05) | (-0,04, 0, 0,87, -0,02, -0,06, 1,23, 0,17), (-0,02, -0,06, 1,23, 0, -0,15, 1,42, 0,14), (0, -0,15, 1,42, 0,03, -0,18, 1,5, 0,08), (0,03, -0,18, 1,6, 0,03, -0,18, 1,6, 0,11), (-0,04, 0,09, 0,9, 0,17, 0,08, 0,52, 0,08), (-0,04, -0,09, 0,89, -0,11, -0,3, 0,52, 0,08) | (0,59, -0,42, 1,28, 0,57, 0,09, 1,61, 0,07), (0,85, -0,11, 1,37, 0,31, -0,22, 1,51, 0,07), (0,86, -0,36, 1,21, 0,3, 0,03, 1,68, 0,07), (0,32, -0,47, 1,35, 0,84, 0,14, 1,54, 0,07) | 0,233 | glieder (0,17, 0,08, 0,52, 0,04, 0,19, 0,09, 0,06), (-0,11, -0,3, 0,52, -0,3, -0,18, 0,12, 0,06), (-0,07, -0,29, 1,3, -0,18, -0,4, 1,11, 0,06), (-0,18, -0,4, 1,11, 0,03, -0,51, 1,04, 0,05); waffe (0,08, -0,43, 0,96, 0,53, -0,87, 0,56, 0,03) | (0,14, -0,5, 1,23, 0,07, -0,35, 1,97, 0,03) |
| SS_ParryHigh2 | (0,19, 0,08, 0,51, 0,04, 0,19, 0,09, 0,06), (-0,07, -0,31, 0,56, -0,27, -0,2, 0,16, 0,06), (-0,06, -0,26, 1,3, -0,09, -0,39, 1,09, 0,06), (-0,09, -0,39, 1,09, 0,05, -0,48, 1,25, 0,05) | (0,03, -0,01, 0,89, 0,01, -0,05, 1,25, 0,17), (0,01, -0,05, 1,25, -0,03, -0,12, 1,45, 0,14), (-0,03, -0,12, 1,45, -0,03, -0,15, 1,53, 0,08), (-0,03, -0,15, 1,63, -0,03, -0,15, 1,63, 0,11), (0,05, 0,08, 0,92, 0,19, 0,08, 0,51, 0,08), (0,02, -0,1, 0,92, -0,07, -0,31, 0,56, 0,08) | (0,66, -0,4, 1,74, 0,35, 0,1, 1,86, 0,07), (0,74, -0,04, 1,91, 0,28, -0,27, 1,68, 0,07), (0,89, -0,29, 1,85, 0,12, -0,02, 1,74, 0,07), (0,43, -0,52, 1,62, 0,58, 0,21, 1,97, 0,07) | 0,267 | glieder (0,19, 0,08, 0,51, 0,04, 0,19, 0,09, 0,06), (-0,07, -0,31, 0,56, -0,27, -0,2, 0,16, 0,06), (-0,06, -0,26, 1,3, -0,09, -0,39, 1,09, 0,06), (-0,09, -0,39, 1,09, 0,1, -0,53, 1,11, 0,05); waffe (0,16, -0,5, 1,01, 0,55, -1,12, 0,84, 0,03) | (0,14, -0,48, 1,33, -0,21, -0,27, 1,97, 0,03) |
| SS_ParryLeft | (0,19, 0,1, 0,54, 0,04, 0,14, 0,11, 0,06), (0, -0,23, 0,52, -0,27, -0,16, 0,15, 0,06), (0,26, -0,12, 1,4, 0,2, -0,33, 1,27, 0,06), (0,2, -0,33, 1,27, 0,43, -0,3, 1,34, 0,05) | (0,04, -0,07, 0,9, 0,14, 0,01, 1,24, 0,17), (0,14, 0,01, 1,24, 0,21, 0,07, 1,44, 0,14), (0,21, 0,07, 1,44, 0,26, 0,09, 1,5, 0,08), (0,26, 0,09, 1,6, 0,26, 0,09, 1,6, 0,11), (0, 0,01, 0,92, 0,19, 0,1, 0,54, 0,08), (0,09, -0,15, 0,93, 0, -0,23, 0,52, 0,08) | (0,71, 0,57, 1,45, 0,23, 0,63, 1,08, 0,07), (0,62, 0,77, 1,1, 0,32, 0,43, 1,44, 0,07), (0,86, 0,74, 1,28, 0,08, 0,46, 1,26, 0,07), (0,55, 0,41, 1,62, 0,39, 0,79, 0,91, 0,07) | 0,333 | glieder (0,19, 0,1, 0,54, 0,04, 0,14, 0,11, 0,06), (0, -0,23, 0,52, -0,27, -0,16, 0,15, 0,06), (0,26, -0,12, 1,4, 0,2, -0,33, 1,27, 0,06), (0,2, -0,33, 1,27, 0,42, -0,3, 1,18, 0,05); waffe (0,37, -0,23, 1,1, 0,94, 0,06, 0,71, 0,03) | (0,53, -0,24, 1,36, 0,41, 0,06, 2,04, 0,03) |
| SS_ParryRight | (0,21, 0,12, 0,54, 0,08, 0,26, 0,12, 0,06), (-0,09, -0,15, 0,55, -0,25, -0,24, 0,13, 0,06), (-0,07, -0,21, 1,19, -0,2, -0,16, 0,98, 0,06), (-0,2, -0,16, 0,98, -0,15, -0,38, 1,06, 0,05) | (0,09, 0,13, 0,91, 0,1, -0,06, 1,23, 0,17), (0,1, -0,06, 1,23, 0,06, -0,22, 1,36, 0,14), (0,06, -0,22, 1,36, 0,06, -0,29, 1,41, 0,08), (0,06, -0,29, 1,51, 0,06, -0,29, 1,51, 0,11), (0,14, 0,2, 0,96, 0,21, 0,12, 0,54, 0,08), (0,05, 0,05, 0,91, -0,09, -0,15, 0,55, 0,08) | (0,28, -0,38, 0,74, 0,46, -0,64, 1,24, 0,07), (0,55, -0,66, 0,85, 0,18, -0,36, 1,14, 0,07), (0,47, -0,52, 0,59, 0,27, -0,49, 1,39, 0,07), (0,09, -0,23, 0,88, 0,64, -0,79, 1,1, 0,07) | 0,4 | glieder (0,21, 0,12, 0,54, 0,08, 0,26, 0,12, 0,06), (-0,09, -0,15, 0,55, -0,25, -0,24, 0,13, 0,06), (-0,07, -0,21, 1,19, -0,2, -0,16, 0,98, 0,06), (-0,2, -0,16, 0,98, -0,15, -0,38, 0,9, 0,05); waffe (-0,06, -0,38, 0,82, -0,26, -0,95, 0,37, 0,03) | (-0,08, -0,47, 1,1, -0,16, -0,36, 1,84, 0,03) |

#### arena.form_je_art.held:FIGHTER:spear

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (0,17, 0,08, 0,53, 0,04, 0,18, 0,1, 0,06), (-0,1, -0,29, 0,52, -0,3, -0,17, 0,12, 0,06), (0,02, -0,25, 1,31, -0,08, -0,33, 1,09, 0,06), (-0,08, -0,33, 1,09, 0,12, -0,44, 1,17, 0,05) | – | – |
| `haltung` | SS_IdleCombat | – | – |
| `koerper` | (-0,05, 0, 0,87, 0,03, -0,04, 1,23, 0,17), (0,03, -0,04, 1,23, 0,11, -0,1, 1,42, 0,14), (0,11, -0,1, 1,42, 0,15, -0,13, 1,49, 0,08), (0,15, -0,13, 1,59, 0,15, -0,13, 1,59, 0,11), (-0,05, 0,09, 0,9, 0,17, 0,08, 0,53, 0,08), (-0,05, -0,09, 0,9, -0,1, -0,29, 0,52, 0,08) | – | `regeln/arena.gd` |

#### arena.form_je_art.held:FIGHTER:spear.abwehr

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schild` | (0,05, -0,48, 1,17, 0,38, 0,01, 1,28, 0,07), (0,37, -0,29, 1, 0,06, -0,19, 1,46, 0,07), (0,21, -0,53, 0,94, 0,23, 0,06, 1,52, 0,07), (-0,1, -0,43, 1,4, 0,54, -0,04, 1,05, 0,07) | – | – |
| `waffe` | (0,04, -0,52, 1,3, -0,28, -0,09, 2,79, 0,04) | – | – |

#### arena.form_je_art.held:FIGHTER:spear.angriffe

Gelesen in: `regeln/arena.gd`

| Eintrag | biss | dreh | leib | spitze | t | winkel |
|---|---|---|---|---|---|---|
| P1_AttackB | nein | 0,63, 0,07, 1,06 | (0,15, -0,02, 0,8, 0,37, 0,09, 1,07, 0,17), (0,37, 0,09, 1,07, 0,53, 0,2, 1,15, 0,14), (0,59, 0,23, 1,3, 0,59, 0,23, 1,3, 0,11), (0,1, 0,04, 0,84, 0,42, 0,04, 0,56, 0,08), (0,23, -0,07, 0,8, 0, -0,1, 0,44, 0,08) | (1,09, -0,2, 0,88, 2,65, 0, 0,75, 0) | 0,47 | -4,5 |
| P1_AttackB_tief | nein | 0,64, 0,09, 1 | (0,15, -0,02, 0,8, 0,38, 0,11, 1,04, 0,17), (0,38, 0,11, 1,04, 0,55, 0,23, 1,09, 0,14), (0,61, 0,26, 1,24, 0,61, 0,26, 1,24, 0,11), (0,1, 0,04, 0,84, 0,42, 0,04, 0,56, 0,08), (0,23, -0,07, 0,8, 0, -0,1, 0,44, 0,08) | (1,08, -0,19, 0,79, 2,6, 0, 0,41, 0) | 0,47 | -3,5 |
| P1_Stich_kurz | nein | 0,34, -0,18, 1,2 | (0,11, -0,01, 0,72, 0,2, 0,01, 1,07, 0,17), (0,2, 0,01, 1,07, 0,3, 0,03, 1,26, 0,14), (0,31, 0,03, 1,44, 0,31, 0,03, 1,44, 0,11), (0,12, 0,08, 0,74, 0,51, 0,13, 0,57, 0,08), (0,1, -0,1, 0,74, 0,21, -0,2, 0,34, 0,08) | (0,78, -0,1, 1,19, 2,08, 0, 0,29, 0) | 0,33 | -2,8 |

#### arena.form_je_art.held:FIGHTER:spear.kampf

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schild` | (0,57, -0,33, 1, 0,6, 0,24, 1,17, 0,07), (0,7, 0,02, 0,84, 0,47, -0,11, 1,33, 0,07), (0,68, -0,26, 0,75, 0,49, 0,18, 1,42, 0,07), (0,45, -0,4, 1,25, 0,72, 0,31, 0,92, 0,07) | – | – |
| `waffe` | (0,23, -0,44, 1,21, 0,04, -0,29, 2,77, 0,04) | – | – |

#### arena.form_je_art.held:FIGHTER:spear.wehr

| Eintrag | glieder | koerper | schild | t | waffe |
|---|---|---|---|---|---|
| SS_BlockHeavy1 | (0,13, 0,07, 0,55, 0,07, 0,18, 0,11, 0,06), (-0,1, -0,32, 0,58, -0,28, -0,2, 0,18, 0,06), (-0,21, -0,27, 1,34, -0,2, -0,46, 1,18, 0,06), (-0,2, -0,46, 1,18, -0,03, -0,55, 1,32, 0,05) | (-0,02, -0,05, 0,93, -0,1, -0,06, 1,29, 0,17), (-0,1, -0,06, 1,29, -0,18, -0,11, 1,48, 0,14), (-0,18, -0,11, 1,48, -0,2, -0,14, 1,56, 0,08), (-0,2, -0,14, 1,66, -0,2, -0,14, 1,66, 0,11), (-0,01, 0,05, 0,95, 0,13, 0,07, 0,55, 0,08), (-0,03, -0,13, 0,96, -0,1, -0,32, 0,58, 0,08) | (0,1, -0,45, 1,22, 0,38, -0,05, 1,57, 0,07), (0,48, -0,32, 1,27, -0,01, -0,18, 1,52, 0,07), (0,34, -0,51, 1,1, 0,13, 0,01, 1,69, 0,07), (-0,15, -0,38, 1,34, 0,62, -0,12, 1,45, 0,07) | 0,233 | (0,08, -0,55, 1,38, -0,33, -0,25, 2,87, 0,04) |
| SS_BlockHeavy2 | (0,16, 0,07, 0,51, 0,03, 0,18, 0,09, 0,06), (-0,1, -0,31, 0,51, -0,31, -0,17, 0,13, 0,06), (-0,16, -0,29, 1,31, -0,15, -0,48, 1,15, 0,06), (-0,15, -0,48, 1,15, 0,02, -0,49, 1,31, 0,05) | (-0,04, -0,05, 0,87, -0,1, -0,07, 1,23, 0,17), (-0,1, -0,07, 1,23, -0,17, -0,11, 1,43, 0,14), (-0,17, -0,11, 1,43, -0,19, -0,13, 1,51, 0,08), (-0,19, -0,13, 1,61, -0,19, -0,13, 1,61, 0,11), (-0,04, 0,04, 0,89, 0,16, 0,07, 0,51, 0,08), (-0,04, -0,14, 0,9, -0,1, -0,31, 0,51, 0,08) | (0,3, -0,44, 1,43, 0,42, 0,14, 1,54, 0,07), (0,59, -0,17, 1,32, 0,13, -0,13, 1,65, 0,07), (0,52, -0,45, 1,26, 0,2, 0,16, 1,71, 0,07), (0,07, -0,42, 1,59, 0,65, 0,12, 1,37, 0,07) | 0,267 | (0,12, -0,45, 1,37, -0,4, -0,44, 2,86, 0,04) |
| SS_BlockLight | (0,16, 0,08, 0,52, 0,03, 0,18, 0,09, 0,06), (-0,09, -0,3, 0,51, -0,3, -0,17, 0,13, 0,06), (-0,09, -0,29, 1,31, -0,12, -0,43, 1,11, 0,06), (-0,12, -0,43, 1,11, 0,07, -0,5, 1,24, 0,05) | (-0,04, -0,04, 0,88, -0,07, -0,06, 1,24, 0,17), (-0,07, -0,06, 1,24, -0,1, -0,11, 1,45, 0,14), (-0,1, -0,11, 1,45, -0,1, -0,13, 1,53, 0,08), (-0,1, -0,13, 1,63, -0,1, -0,13, 1,63, 0,11), (-0,05, 0,05, 0,9, 0,16, 0,08, 0,52, 0,08), (-0,04, -0,13, 0,9, -0,09, -0,3, 0,51, 0,08) | (0,35, -0,44, 1,39, 0,49, 0,13, 1,47, 0,07), (0,64, -0,19, 1,27, 0,2, -0,12, 1,6, 0,07), (0,57, -0,47, 1,22, 0,27, 0,17, 1,64, 0,07), (0,12, -0,41, 1,56, 0,72, 0,1, 1,31, 0,07) | 0,167 | (0,17, -0,49, 1,3, -0,35, -0,35, 2,79, 0,04) |
| SS_BlockMedium1 | (0,12, 0,07, 0,53, 0,04, 0,18, 0,09, 0,06), (-0,12, -0,32, 0,53, -0,3, -0,18, 0,13, 0,06), (-0,11, -0,29, 1,35, -0,16, -0,41, 1,14, 0,06), (-0,16, -0,41, 1,14, 0,04, -0,48, 1,25, 0,05) | (-0,08, -0,05, 0,89, -0,08, -0,07, 1,26, 0,17), (-0,08, -0,07, 1,26, -0,08, -0,11, 1,47, 0,14), (-0,08, -0,11, 1,47, -0,06, -0,14, 1,54, 0,08), (-0,06, -0,14, 1,64, -0,06, -0,14, 1,64, 0,11), (-0,07, 0,04, 0,91, 0,12, 0,07, 0,53, 0,08), (-0,08, -0,14, 0,92, -0,12, -0,32, 0,53, 0,08) | (0,12, -0,46, 1,19, 0,44, 0,05, 1,25, 0,07), (0,4, -0,25, 0,97, 0,16, -0,16, 1,47, 0,07), (0,24, -0,5, 0,94, 0,32, 0,09, 1,51, 0,07), (0, -0,41, 1,44, 0,56, 0, 1, 0,07) | 0,267 | (0,16, -0,46, 1,28, 0,02, 0,01, 2,78, 0,04) |
| SS_BlockMedium2 | (0,16, 0,09, 0,53, 0,04, 0,18, 0,1, 0,06), (-0,09, -0,29, 0,52, -0,3, -0,17, 0,13, 0,06), (-0,01, -0,27, 1,33, -0,12, -0,36, 1,12, 0,06), (-0,12, -0,36, 1,12, 0,08, -0,46, 1,19, 0,05) | (-0,05, -0,01, 0,88, 0, -0,05, 1,24, 0,17), (0, -0,05, 1,24, 0,05, -0,11, 1,44, 0,14), (0,05, -0,11, 1,44, 0,08, -0,14, 1,51, 0,08), (0,08, -0,14, 1,61, 0,08, -0,14, 1,61, 0,11), (-0,04, 0,08, 0,9, 0,16, 0,09, 0,53, 0,08), (-0,04, -0,11, 0,9, -0,09, -0,29, 0,52, 0,08) | (0,18, -0,39, 1,12, 0,52, 0,1, 1,12, 0,07), (0,39, -0,17, 0,85, 0,32, -0,12, 1,4, 0,07), (0,22, -0,41, 0,85, 0,49, 0,13, 1,4, 0,07), (0,14, -0,36, 1,4, 0,56, 0,08, 0,85, 0,07) | 0,133 | (0,2, -0,46, 1,23, 0,06, -0,32, 2,8, 0,04) |
| SS_ParryHigh1 | (0,17, 0,08, 0,52, 0,04, 0,19, 0,09, 0,06), (-0,11, -0,3, 0,52, -0,3, -0,18, 0,12, 0,06), (-0,07, -0,29, 1,3, -0,18, -0,4, 1,11, 0,06), (-0,18, -0,4, 1,11, 0,02, -0,5, 1,19, 0,05) | (-0,04, 0, 0,87, -0,02, -0,06, 1,23, 0,17), (-0,02, -0,06, 1,23, 0, -0,15, 1,43, 0,14), (0, -0,15, 1,43, 0,03, -0,18, 1,5, 0,08), (0,03, -0,18, 1,6, 0,03, -0,18, 1,6, 0,11), (-0,04, 0,09, 0,9, 0,17, 0,08, 0,52, 0,08), (-0,04, -0,09, 0,89, -0,11, -0,3, 0,52, 0,08) | (0,6, -0,42, 1,29, 0,56, 0,1, 1,59, 0,07), (0,84, -0,09, 1,36, 0,32, -0,23, 1,53, 0,07), (0,86, -0,35, 1,2, 0,3, 0,03, 1,68, 0,07), (0,34, -0,49, 1,38, 0,82, 0,17, 1,51, 0,07) | 0,233 | (0,14, -0,5, 1,23, -0,01, -0,18, 2,77, 0,04) |
| SS_ParryHigh2 | (0,19, 0,08, 0,51, 0,04, 0,19, 0,09, 0,06), (-0,07, -0,31, 0,56, -0,27, -0,2, 0,16, 0,06), (-0,06, -0,26, 1,3, -0,09, -0,39, 1,09, 0,06), (-0,09, -0,39, 1,09, 0,05, -0,48, 1,25, 0,05) | (0,03, -0,01, 0,89, 0,01, -0,05, 1,25, 0,17), (0,01, -0,05, 1,25, -0,03, -0,12, 1,45, 0,14), (-0,03, -0,12, 1,45, -0,03, -0,15, 1,53, 0,08), (-0,03, -0,15, 1,63, -0,03, -0,15, 1,63, 0,11), (0,05, 0,08, 0,92, 0,19, 0,08, 0,51, 0,08), (0,02, -0,1, 0,92, -0,07, -0,31, 0,56, 0,08) | (0,67, -0,4, 1,75, 0,35, 0,1, 1,84, 0,07), (0,74, -0,02, 1,9, 0,28, -0,28, 1,7, 0,07), (0,9, -0,28, 1,85, 0,12, -0,02, 1,75, 0,07), (0,43, -0,53, 1,66, 0,59, 0,23, 1,94, 0,07) | 0,267 | (0,14, -0,48, 1,33, -0,59, -0,04, 2,66, 0,04) |
| SS_ParryLeft | (0,19, 0,1, 0,54, 0,04, 0,14, 0,11, 0,06), (0, -0,23, 0,52, -0,27, -0,16, 0,15, 0,06), (0,26, -0,12, 1,4, 0,2, -0,33, 1,27, 0,06), (0,2, -0,33, 1,27, 0,43, -0,3, 1,34, 0,05) | (0,04, -0,07, 0,9, 0,14, 0,01, 1,24, 0,17), (0,14, 0,01, 1,24, 0,21, 0,07, 1,44, 0,14), (0,21, 0,07, 1,44, 0,26, 0,09, 1,5, 0,08), (0,26, 0,09, 1,6, 0,26, 0,09, 1,6, 0,11), (0, 0,01, 0,92, 0,19, 0,1, 0,54, 0,08), (0,09, -0,15, 0,93, 0, -0,23, 0,52, 0,08) | (0,7, 0,59, 1,45, 0,24, 0,61, 1,08, 0,07), (0,63, 0,75, 1,08, 0,32, 0,45, 1,45, 0,07), (0,86, 0,74, 1,27, 0,08, 0,46, 1,26, 0,07), (0,55, 0,44, 1,63, 0,39, 0,76, 0,89, 0,07) | 0,333 | (0,53, -0,24, 1,36, 0,27, 0,39, 2,79, 0,04) |
| SS_ParryRight | (0,21, 0,12, 0,54, 0,08, 0,26, 0,12, 0,06), (-0,09, -0,15, 0,55, -0,25, -0,24, 0,13, 0,06), (-0,07, -0,21, 1,19, -0,2, -0,16, 0,98, 0,06), (-0,2, -0,16, 0,98, -0,15, -0,38, 1,06, 0,05) | (0,09, 0,13, 0,91, 0,1, -0,06, 1,23, 0,17), (0,1, -0,06, 1,23, 0,06, -0,22, 1,36, 0,14), (0,06, -0,22, 1,36, 0,06, -0,29, 1,41, 0,08), (0,06, -0,29, 1,51, 0,06, -0,29, 1,51, 0,11), (0,14, 0,2, 0,96, 0,21, 0,12, 0,54, 0,08), (0,05, 0,05, 0,91, -0,09, -0,15, 0,55, 0,08) | (0,27, -0,39, 0,74, 0,47, -0,63, 1,25, 0,07), (0,57, -0,65, 0,85, 0,17, -0,37, 1,13, 0,07), (0,48, -0,53, 0,6, 0,26, -0,5, 1,39, 0,07), (0,07, -0,25, 0,88, 0,67, -0,77, 1,11, 0,07) | 0,4 | (-0,08, -0,47, 1,1, -0,25, -0,24, 2,66, 0,04) |

#### arena.form_je_art.held:FIGHTER:halberd

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `glieder` | (0,19, 0,07, 0,55, 0,13, 0,16, 0,1, 0,06), (-0,09, -0,22, 0,51, -0,24, -0,07, 0,1, 0,06), (-0,01, -0,2, 1,38, -0,08, -0,32, 1,17, 0,06), (-0,08, -0,32, 1,17, 0,16, -0,3, 1,16, 0,05), (0,24, 0,14, 1,36, 0,29, 0,08, 1,12, 0,06), (0,29, 0,08, 1,12, 0,27, -0,15, 1,04, 0,05) | – | – |
| `haltung` | P2_IdleCombat | – | – |
| `koerper` | (-0,05, 0, 0,89, 0, 0, 1,25, 0,17), (0, 0, 1,25, 0,04, -0,01, 1,46, 0,14), (0,04, -0,01, 1,46, 0,07, -0,03, 1,54, 0,08), (0,07, -0,03, 1,64, 0,07, -0,03, 1,64, 0,11), (-0,05, 0,09, 0,91, 0,19, 0,07, 0,55, 0,08), (-0,05, -0,09, 0,91, -0,09, -0,22, 0,51, 0,08) | – | `regeln/arena.gd` |
| `stelle_s` | 0 | – | – |

| Eintrag | schild | waffe |
|---|---|---|
| kampf | – | (0,26, -0,24, 1,26, 0,15, -0,32, 2,88, 0,03) |

#### arena.form_je_art.held:FIGHTER:halberd.angriffe

Gelesen in: `regeln/arena.gd`

| Eintrag | biss | leib | spitze | t | tief | winkel |
|---|---|---|---|---|---|---|
| Stab_sprung | nein | (-0,08, 0,15, 0,62, 0,04, 0,15, 0,97, 0,17), (0,04, 0,15, 0,97, 0,16, 0,17, 1,15, 0,14), (0,22, 0,17, 1,3, 0,22, 0,17, 1,3, 0,11), (-0,09, 0,23, 0,65, 0,32, 0,19, 0,53, 0,08), (-0,06, 0,06, 0,64, -0,11, -0,29, 0,4, 0,08) | (0,63, -0,05, 0,71, 1,88, 0, 1,19, 0), (1,55, -0,01, 1,06, 1,88, 0, 1,19, 0,02), (1,63, -0,01, 0,9, 1,63, -0,01, 0,98, 0,01), (1,63, -0,01, 0,98, 1,78, 0, 0,91, 0,01), (1,78, 0, 0,91, 1,88, 0, 1,04, 0,01), (1,88, 0, 1,04, 1,94, 0, 0,98, 0,01), (1,71, -0,01, 1,1, 1,78, 0, 0,91, 0,01), (1,69, -0,01, 1,13, 1,64, -0,01, 1,27, 0,01) | 1,37 | leib (-0,07, 0,17, 0,62, 0,13, 0,16, 0,93, 0,17), (0,13, 0,16, 0,93, 0,29, 0,17, 1,06, 0,14), (0,36, 0,18, 1,2, 0,36, 0,18, 1,2, 0,11), (-0,09, 0,25, 0,66, 0,33, 0,22, 0,55, 0,08), (-0,04, 0,08, 0,62, -0,09, -0,25, 0,36, 0,08); spitze (0,54, 0,03, 0,43, 1,81, 0,04, 0,01, 0), (1,47, 0,04, 0,12, 1,81, 0,04, 0,01, 0,02), (1,43, 0,06, -0,05, 1,49, 0,05, 0,01, 0,01), (1,49, 0,05, 0,01, 1,55, 0,06, -0,13, 0,01), (1,55, 0,06, -0,13, 1,71, 0,06, -0,1, 0,01), (1,71, 0,06, -0,1, 1,73, 0,06, -0,18, 0,01), (1,61, 0,04, 0,05, 1,55, 0,06, -0,13, 0,01), (1,63, 0,04, 0,09, 1,67, 0,02, 0,23, 0,01); t 1,43 | -2,3 |
| Stab_vor | nein | (0,09, 0,06, 0,76, 0,25, 0,1, 1,09, 0,17), (0,25, 0,1, 1,09, 0,36, 0,17, 1,26, 0,14), (0,41, 0,18, 1,42, 0,41, 0,18, 1,42, 0,11), (0,1, 0,15, 0,78, 0,43, 0,04, 0,54, 0,08), (0,11, -0,03, 0,78, -0,12, -0,11, 0,42, 0,08) | (0,73, -0,07, 0,77, 2,03, 0, 1,1, 0), (1,68, -0,02, 1,01, 2,03, 0, 1,1, 0,02), (1,74, -0,01, 0,84, 1,76, -0,01, 0,93, 0,01), (1,76, -0,01, 0,93, 1,89, 0, 0,84, 0,01), (1,89, 0, 0,84, 2,01, 0, 0,95, 0,01), (2,01, 0, 0,95, 2,06, 0,01, 0,89, 0,01), (1,84, -0,01, 1,03, 1,89, 0, 0,84, 0,01), (1,83, -0,01, 1,07, 1,8, -0,02, 1,21, 0,01) | 0,83 | leib (0,12, 0,06, 0,75, 0,32, 0,08, 1,06, 0,17), (0,32, 0,08, 1,06, 0,46, 0,12, 1,22, 0,14), (0,52, 0,14, 1,37, 0,52, 0,14, 1,37, 0,11), (0,13, 0,15, 0,78, 0,46, 0,02, 0,56, 0,08), (0,15, -0,03, 0,76, -0,09, -0,11, 0,41, 0,08); spitze (0,69, -0,09, 0,59, 1,91, -0,07, 0,05, 0), (1,58, -0,08, 0,19, 1,91, -0,07, 0,05, 0,02), (1,52, -0,08, 0,02, 1,59, -0,08, 0,08, 0,01), (1,59, -0,08, 0,08, 1,64, -0,07, -0,07, 0,01), (1,64, -0,07, -0,07, 1,8, -0,07, -0,06, 0,01), (1,8, -0,07, -0,06, 1,81, -0,07, -0,14, 0,01), (1,72, -0,08, 0,11, 1,64, -0,07, -0,07, 0,01), (1,74, -0,08, 0,15, 1,8, -0,08, 0,28, 0,01); t 0,9 | -15,2 |

## merkmale

- **Herkunft der Zahlen:** 427.1 (Jerry 02.11.): aus dem alten Spiel umgerechnet (core Packs.kt, Battle.kt, Monsters.kt), A; 1 Punkt W20 = 5 % = 10 Punkte Angriff (trefferchance_je_punkt 0,5)
- **Gelesen von:** `regeln/brs.gd`, `regeln/brs_kampf.gd`, `regeln/kerbe.gd`, `regeln/lohn.gd`, `regeln/mars.gd`, `tools/sim444/sim.py`, `tools/sim444/handlungen.py`

### merkmale.exemplar

Herkunft: 1488 (1411b A, Chef 16.11., 20:59; Werte wie Rechnung 1411.1, merkmale_1411.py): je Exemplar hoechstens ein Merkmal, Bosse fest, Säureschnecke ohne; klein (geringer Schaden) nur das Leben der Tiermerkmale (Annahme 1488)

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `gewoehnlich` | 0,5 | – | `regeln/mars.gd`, Sim. |

#### merkmale.exemplar.gruppen

Gelesen in: `regeln/mars.gd`, Sim.

#### merkmale.exemplar.gruppen.tier

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arten` | Wolf, Jungwolf, Wildschwein, Riesen-Hundertfüßer, Riesenspinne, Tiefwaldspinne, Riesenegel | – | `regeln/kerbe.gd`, `regeln/mars.gd`, Sim. |

| Eintrag | jung | alt | kräftig | angeschlagen |
|---|---|---|---|---|
| merkmale | leben 0,85; angriff 0,9; abwehr 1,1 | leben 0,9; angriff 0,9 | leben 1,15; schaden 1,15 | leben 0,7 |

#### merkmale.exemplar.gruppen.klein

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arten` | Riesenratte, Riesenfledermaus | – | `regeln/kerbe.gd`, `regeln/mars.gd`, Sim. |

| Eintrag | jung | alt | kräftig | angeschlagen |
|---|---|---|---|---|
| merkmale | leben 0,85 | leben 0,9 | leben 1,15 | leben 0,7 |

#### merkmale.exemplar.gruppen.waffe

Gelesen in: `regeln/brs_kampf.gd`, `regeln/kerbe.gd`, +1, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arten` | Skelett, Wiedergänger, Grabhund, Goblin, Goblin-Späher, Goblin-Schamane, Kobold | – | `regeln/kerbe.gd`, `regeln/mars.gd`, Sim. |

| Eintrag | rostige Waffe | gute Waffe | brüchig | zäh |
|---|---|---|---|---|
| merkmale | schaden 0,75 | schaden 1,2 | leben 0,8 | leben 1,2 |

### merkmale.rudel

Gelesen in: `regeln/brs.gd`, `regeln/brs_kampf.gd`, +3, Sim.

- **info:** A: Begleiter stehen hinter dem Anfuehrer, jeder greift je Runde nach ihm mit 'chance' an, nicht angreifbar (angreifbar: false; Jungwolf im Spiel angreifbar), fliehen, wenn er faellt (wie im alten Spiel). Angriff = Anfuehrer + angriff_verschiebung, Schaden = Anfuehrer x schaden_anteil

#### merkmale.rudel.Leibwache

Herkunft: Packs.kt guard: 2 Woelfe, 55 %, -1 auf W20, 1W4 gegen 2W6+1 des Leitwolfs

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `anzahl` | 2 | – | Sim. |
| `chance` | 0,55 | – | `regeln/brs.gd`, `regeln/brs_kampf.gd`, +2, Sim. |
| `angriff_verschiebung` | -10 | – | `regeln/brs.gd`, Sim. |
| `schaden_anteil` | 0,31 | – | `regeln/brs.gd`, `regeln/mars.gd`, Sim. |
| `koerper` | Wolf | – | `regeln/brs.gd`, `regeln/kerbe.gd`, +1 |
| `leben_anteil` | 1 | – | `regeln/brs.gd` |
| `angreifbar` | nein | – | `regeln/brs.gd`, `regeln/mars.gd` |
| `erfahrung_anteil` | 0,25 | vorlaeufig (870.5): wie alt Packs.kt xpShare 0,25 je Wolf der Leibwache; Werte-Vorlage an den Chef vor B1 | `regeln/lohn.gd` |

#### merkmale.rudel.Jungwolf

Herkunft: A (870.3): Packs.kt cubs, 399.2a: 1-2 Jungwoelfe hinter dem Wolf, 50 %, -1 auf W20, 1W3 gegen 2W4+2 des Wolfs, halbe Leben; im Spiel angreifbar; seit 870c 3 A rechnet die Simulation sie als Monster 'Rudel' (Wolf mit 1-2 Jungwoelfen, nicht angreifbar, fliehen mit ihm); Werte bleiben: Wanderer Stufe 1 gegen das Rudel im echten Kampf 69 % (Ziel etwa 70)

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `anzahl` | 1, 2 | – | Sim. |
| `chance` | 0,5 | – | `regeln/brs.gd`, `regeln/brs_kampf.gd`, +2, Sim. |
| `angriff_verschiebung` | -10 | – | `regeln/brs.gd`, Sim. |
| `schaden_anteil` | 0,29 | – | `regeln/brs.gd`, `regeln/mars.gd`, Sim. |
| `koerper` | Wolf | – | `regeln/brs.gd`, `regeln/kerbe.gd`, +1 |
| `leben_anteil` | 0,5 | – | `regeln/brs.gd` |
| `angreifbar` | ja | – | `regeln/brs.gd`, `regeln/mars.gd` |
| `erfahrung_anteil` | 0,3 | vorlaeufig (870.5): wie alt Packs.kt xpShare 0,3 je Jungwolf; Werte-Vorlage an den Chef vor B1 | `regeln/lohn.gd` |

### merkmale.umreissen

Herkunft: Monsters.kt KNOCKDOWN: bei Treffer Rettungswurf Staerke 11 (etwa die Haelfte), sonst liegt der Held, sein naechster Angriff mit Nachteil

Gelesen in: `regeln/brs.gd`, `regeln/brs_kampf.gd`, +1, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `chance_bei_treffer` | 0,5 | – | `regeln/kerbe.gd`, Sim. |
| `naechster_angriff_treffer` | -25 | – | `regeln/brs_kampf.gd`, `regeln/kerbe.gd`, Sim. |

### merkmale.ueberfall

Herkunft: Monsters.kt SURPRISE_ATTACK, Battle.kt: erster Treffer +2W6 (zu 2W8+2 also x1,6) und betaeubt (Konstitution 12, etwa die Haelfte) fuer einen Zug; Sokrates 02.11., 19:0x: Held beginnt im Nachteil (Gegner zuerst); Morwens Rauch (D4.1): der erste Hieb geht fehl

Gelesen in: `regeln/kerbe.gd`, `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `gegner_zuerst` | ja | – | `regeln/kerbe.gd`, `regeln/mars.gd`, Sim. |
| `erster_treffer_faktor` | 1,6 | – | `regeln/kerbe.gd`, `regeln/mars.gd`, Sim. |
| `betaeubt_chance` | 0,5 | – | `regeln/kerbe.gd`, `regeln/mars.gd`, Sim. |
| `betaeubt_zuege` | 1 | – | `regeln/kerbe.gd`, `regeln/mars.gd`, Sim. |

## wirtschaft

- **Regel** (`DESIGN-BRS.md` „8. Die Welt“): Tiere beruhigen: Ein feindliches Tier lässt sich vor dem Kampf beruhigen
- **Regel** (`DESIGN-BRS.md` „10. Herstellen und Sammeln“): Fleisch, Fell, Knochen, Sehnen, Zähne – erlegte Tiere – Jagd (Zerlegen nach dem Sieg; ohne Jagd weniger und schlechtere Teile, nie nichts)
- **Regel** (`DESIGN-BRS.md` „11. Ausrüstung: Seltenheit, Abnutzung und Reparatur“): am Kampfende verliert jedes angelegte Stück, das laut Katalog abnutzt, 4 Punkte × Stufenfaktor (stärkster Gegner) × Güte (Schlecht 1,5, Normal 1, Gut 0,75, Meisterhaft 0,5): Normal gegen gleich Starke Beschädigt nach 13, Defekt nach 25 Kämpfen.
- **Herkunft der Zahlen:** Stufe 3 (447.3): N 8 Tiere beruhigen, N 10 Zerlegen, N 11 Abnutzung und Reparatur; Gold, Beute, Preise, Startausruestung aus der alten Fassung (Monsters.kt, Items.kt, Rules.kt; Katalog 458 'alt'); alles Uebrige A
- **Gelesen von:** `regeln/abnutzung.gd`, `regeln/ansehen.gd`, `regeln/flicken.gd`, `regeln/reparatur.gd`, `skripte/spiel.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `punkte_variante` | ja | gerechnet mit 21 Punkten (Entscheidung 77), also den Herkuenften mit plus_variante | Sim. |
| `startgold` | 20 | alt: 15 bis 25 Gold, 1 bis 3 Heiltraenke je Klasse; hier Mittel. K1-090 (Chef Daumen 454514405): Herumtreiber startet mit 2 Dietrichen, alle anderen mit 0 | `skripte/spiel.gd`, Sim. |
| `start_heiltraenke` | 2 | – | `skripte/spiel.gd`, Sim. |
| `verkauf_anteil` | 0,5 | alt: Haendler zahlt den halben Ladenpreis (Game.kt sellPrice) | Sim. |
| `dorf_alle_kaempfe` | 8 | A: der Held geht alle 8 Kaempfe ins Dorf, frueher, sobald ein Stueck 'Beschaedigt' ist (Warnung, N 11); dort verkaufen, reparieren, Traenke kaufen | Sim. |

| Eintrag | Herumtreiber |
|---|---|
| start_dietriche | 2 |

### wirtschaft.kennung

Herkunft: 161 Schritt 1 (Salzwedel 17.12.): Preise stehen im Gegenstandskatalog (tools/gegenstaende/gegenstaende.json, Feld preis); diese Namen der Simulation (beute, kampftraenke) zeigen auf die Kennung; faellt in 161 Schritt 2/7 weg

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Heiltrank` | potion | – | Sim. |
| `Großer Heiltrank` | greater_potion | – | Sim. |
| `Verband` | bandage | – | Sim. |
| `Alchemistenfeuer` | alchemist_fire | – | Sim. |
| `Weihwasser` | holy_water | – | – |
| `Steinhaut` | stoneskin_potion | – | Sim. |
| `Berserkertrank` | berserker_potion | – | Sim. |

### wirtschaft.zerlegen

Herkunft: N 10, Teile nach Bestiarium 'Zerlegen (Vorschlag)'; Formel A: das erste Teil immer ('nie nichts'), jedes weitere mit Chance = Ausbeute; Erloes x Ausbeute (Guete); Ausbeute = min + (1 - min) x Jagd / jagd_voll; Teile als Kennung des Gegenstandskatalogs (161)

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ausbeute_min` | 0,4 | – | Sim. |
| `jagd_voll` | 49 | – | Sim. |

### wirtschaft.tiere_beruhigen

Herkunft: N 8 und Entscheidung 58: vor dem Kampf, gelingt es, dreht das Tier ab, Erfahrung wie fuer einen Sieg; je hoeher der Rang, desto staerkere Tiere; misslingt es, schlaegt das Tier zuerst. Chance wie alle Proben ohne Grundwert (proben tiere_beruhigen_basis, 1084, 1051 A; vorher 50 + 0,5 je Punkt gegen die Wachsamkeit des Tiers)

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arten` | Riesenratte, Wolf, Wildschwein, Riesenfledermaus | – | `skripte/spiel.gd`, Sim. |
| `rang_bis_tierstufe` | (24, 2), (49, 4) | Anfaenger (bis 24) beruhigt Tiere bis Stufe 2, Geselle (bis 49) bis Stufe 4 | Sim. |

### wirtschaft.abnutzung

Herkunft: N 11: Zustaende Makellos, Benutzt, Beschaedigt, Defekt; Leistung sinkt; defekt wirkt nicht; gegen viel schwaechere Gegner kaum Abnutzung. Zahlen A

Gelesen in: `regeln/abnutzung.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `waffe_je_treffer` | 1 | – | Sim. |
| `ruestung_je_treffer` | 1 | – | Sim. |
| `schild_je_abwehr` | 1 | – | – |
| `faktor_teiler` | 5 | x (1 + (Gegnerstufe - Heldenstufe) / 5), 0,05 bis 1,5 | `regeln/abnutzung.gd`, Sim. |
| `faktor_min` | 0,05 | – | `regeln/abnutzung.gd`, Sim. |
| `faktor_max` | 1,5 | – | `regeln/abnutzung.gd`, Sim. |
| `je_kampf` | 4 | Zustandspunkte (von 100) je eigenem Treffer (Waffe), je erlittenem Treffer (Ruestung, Schild), je Abwehr mit dem Schild 3.5 (Chef 06.12.: Ja zu Vorschlag 21:56 mit 4 Punkten): am Kampfende verliert jedes angelegte Stueck, das laut Katalog (Spalte zustand) abnutzt, je_kampf x Stufenfaktor (Gegnerstufe = staerkster Gegner) x guete; Warnung beim Wechsel nach Beschaedigt und unter warnung_unter; im Spiel gilt je_kampf, die Werte je Treffer rechnet nur sim.py | `regeln/abnutzung.gd`, Sim. |
| `warnung_unter` | 10 | – | `regeln/abnutzung.gd` |

#### wirtschaft.abnutzung.zustand_ab

Gelesen in: `regeln/abnutzung.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Makellos` | 90 | – | `regeln/abnutzung.gd`, Sim. |
| `Benutzt` | 50 | – | `regeln/abnutzung.gd`, Sim. |
| `Beschädigt` | 1 | – | `regeln/abnutzung.gd`, Sim. |
| `Defekt` | 0 | – | `regeln/abnutzung.gd`, Sim. |

#### wirtschaft.abnutzung.ersatz_punkte

Gelesen in: `regeln/flicken.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Makellos` | 100 | – | `regeln/abnutzung.gd`, Sim. |
| `Benutzt` | 70 | – | `regeln/abnutzung.gd`, Sim. |
| `Beschädigt` | 30 | – | `regeln/abnutzung.gd`, Sim. |
| `Defekt` | 0 | – | `regeln/abnutzung.gd`, Sim. |

#### wirtschaft.abnutzung.leistung

Gelesen in: `regeln/abnutzung.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Makellos` | 1 | – | `regeln/abnutzung.gd`, Sim. |
| `Benutzt` | 0,95 | – | `regeln/abnutzung.gd`, Sim. |
| `Beschädigt` | 0,75 | – | `regeln/abnutzung.gd`, Sim. |
| `Defekt` | 0 | – | `regeln/abnutzung.gd`, Sim. |

#### wirtschaft.abnutzung.guete

Gelesen in: `regeln/abnutzung.gd`, `skripte/spiel.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Schlecht` | 1,5 | – | `regeln/abnutzung.gd` |
| `Normal` | 1 | – | `regeln/abnutzung.gd` |
| `Gut` | 0,75 | – | `regeln/abnutzung.gd` |
| `Meisterhaft` | 0,5 | – | `regeln/abnutzung.gd` |

### wirtschaft.ruf

Herkunft: 3.3 Ruf je Person (DESIGN-BRS.md 9; Regel fortschritt-und-handwerk.md 3); godot/regeln/ansehen.gd

Gelesen in: `regeln/ansehen.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `stufen` | Fremd, Bekannt, Geschätzt, Vertraut | Chef 23.12. (ueber Sokrates): „B, wie in den Daten“ | `regeln/ansehen.gd`, `skripte/spiel.gd`, Sim. |
| `je_auftrag` | 1 | Chef 23.12. (ueber Sokrates, „Nummer 4. Ja.“): jeder abgegebene Auftrag hebt die Stufe bei seinem Geber um eins | `regeln/ansehen.gd` |

| Eintrag | Fremd | Bekannt | Geschätzt | Vertraut |
|---|---|---|---|---|
| rabatt | 0 | 0,1 | 0,2 | 0,3 |

### wirtschaft.reparatur

Herkunft: N 11: beim Handwerker gegen Gold (Ruf nicht gerechnet), selbst mit Material und Rang; Zahlen A

Gelesen in: `regeln/reparatur.gd`, `skripte/spiel.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `handwerker_anteil` | 0,3 | von 0 auf 100 kostet 30 % des Ladenpreises (beute.gd preis), anteilig (Chef 06.12.: Borin 30 %, vorher 0,5) | `regeln/reparatur.gd`, Sim. |
| `nicht_magisch` | EPIC, DIVINE | 3.5 (Chef 06.12.): Borin repariert nichts Magisches (episch, goettlich) | `regeln/reparatur.gd` |
| `set_plus` | 25 | 3.5 Reparaturset (Chef 06.12.): +set_plus Zustandspunkte, hoechstens bis set_bis; Preis im Gegenstandskatalog (10 Gold), Laden Thessa | `regeln/reparatur.gd` |
| `set_bis` | 50 | – | `regeln/reparatur.gd` |
| `set_id` | repair_kit | – | `regeln/reparatur.gd` |
| `selbst_anteil` | 0,2 | Material: ein Fuenftel des Ladenpreises, anteilig; braucht die Fertigkeit des Materials mit Rang wie N 11 | Sim. |

| Eintrag | Anfänger | Geselle | Meister |
|---|---|---|---|
| rang_ab | 1 | 25 | 50 |

### wirtschaft.ausruestung

Herkunft: Startausruestung je Waffen- und Ruestungsart: Gegenstand als Kennung (Name und Ladenpreis aus dem Gegenstandskatalog, 161 Schritt 1), Material und Reparaturrang nach N 11 (A)

Gelesen in: `regeln/flicken.gd`, `skripte/spiel.gd`, Sim.

- **flicken:** K1-075: Zweihänder, Stangenwaffen, Wurfwaffen und Schwere Rüstung für den Amboss (flicken.gd), Ränge nach DESIGN-BRS.md 11
- **holz:** A: Boegen repariert der Schmied (Geselle), N 11 nennt Boegen beim Gesellen ohne Werkstoff

#### wirtschaft.ausruestung.Einhänder

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `kennung` | longsword | – | Sim. |
| `material` | Metall | – | `regeln/flicken.gd`, Sim. |
| `rang` | Geselle | – | `regeln/flicken.gd`, Sim. |

#### wirtschaft.ausruestung.Bogen

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `kennung` | shortbow | – | Sim. |
| `material` | Holz | – | `regeln/flicken.gd`, Sim. |
| `rang` | Geselle | – | `regeln/flicken.gd`, Sim. |

#### wirtschaft.ausruestung.Dolche

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `kennung` | dagger | – | Sim. |
| `material` | Metall | – | `regeln/flicken.gd`, Sim. |
| `rang` | Anfänger | – | `regeln/flicken.gd`, Sim. |

#### wirtschaft.ausruestung.Stumpfe Waffen

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `kennung` | mace | – | Sim. |
| `material` | Metall | – | `regeln/flicken.gd`, Sim. |
| `rang` | Anfänger | – | `regeln/flicken.gd`, Sim. |

#### wirtschaft.ausruestung.Mittlere Rüstung

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `kennung` | chain_shirt | – | Sim. |
| `material` | Metall | – | `regeln/flicken.gd`, Sim. |
| `rang` | Geselle | – | `regeln/flicken.gd`, Sim. |

#### wirtschaft.ausruestung.Leichte Rüstung

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `kennung` | leather | – | Sim. |
| `material` | Leder | – | `regeln/flicken.gd`, Sim. |
| `rang` | Anfänger | – | `regeln/flicken.gd`, Sim. |

#### wirtschaft.ausruestung.Schild

Gelesen in: `regeln/flicken.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `kennung` | shield | – | Sim. |
| `material` | Metall | – | `regeln/flicken.gd`, Sim. |
| `rang` | Geselle | – | `regeln/flicken.gd`, Sim. |

#### wirtschaft.ausruestung.Zweihänder

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `material` | Metall | – | `regeln/flicken.gd`, Sim. |
| `rang` | Geselle | – | `regeln/flicken.gd`, Sim. |

#### wirtschaft.ausruestung.Stangenwaffen

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `material` | Metall | – | `regeln/flicken.gd`, Sim. |
| `rang` | Geselle | – | `regeln/flicken.gd`, Sim. |

#### wirtschaft.ausruestung.Wurfwaffen

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `material` | Metall | – | `regeln/flicken.gd`, Sim. |
| `rang` | Anfänger | – | `regeln/flicken.gd`, Sim. |

#### wirtschaft.ausruestung.Schwere Rüstung

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `material` | Metall | – | `regeln/flicken.gd`, Sim. |
| `rang` | Meister | – | `regeln/flicken.gd`, Sim. |

#### wirtschaft.ausruestung.material_fertigkeit

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Metall` | Schmieden | – | `regeln/flicken.gd` |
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
- **Gelesen von:** `regeln/brs_fertigkeit.gd`, `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, `regeln/mars.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `grundwerte` | kraft, gewandtheit, zaehigkeit, verstand, wille, wahrnehmung | – | `regeln/brs_held.gd`, `regeln/brs_kampf.gd` |
| `start` | 1 | – | `regeln/brs_held.gd` |
| `punkte` | 21 | E 77: jeder Grundwert beginnt bei 1, 21 Punkte, danach jeder zwischen 3 und 8 (12 gebunden, 9 frei) | `regeln/brs_held.gd`, `regeln/mars.gd` |
| `volk_max` | 9 | E 78: das Volk hebt bis 9; 933 A (Chef 11.11., 13:07): senkt bis 2 (vorher nie unter 3) | `regeln/brs_held.gd` |
| `volk_min` | 2 | – | `regeln/brs_held.gd` |
| `wanderer_fertigkeiten` | 2 | – | `regeln/brs_held.gd` |
| `nicht_waehlbar` | Bergbau, Illusion, Beschwörung, Fallen entschärfen, Tiere beruhigen, Angeln, Jagd, Schmieden, Schneidern, Runenkunde | Chef 28.12.2026, 15:29: Ja zu „Soll alles, was noch nichts bewirkt, bis dahin grau und nicht wählbar sein?“: alle Fertigkeiten aus „ohne_wirkung“, sichtbar, wieder wählbar, sobald sie wirken; gilt nur für die eigene Wahl, nicht für die feste Ausstattung der Herkünfte und nicht für Spielstände. Vorher 984.1 (Chef 11.11., 20:12 „984 A“): Illusion und Beschwörung in Kapitel 1 nicht zur Wahl wie Bergbau (461c) | `regeln/brs_held.gd` |
| `im_menue_verborgen` | Bergbau, Illusion, Beschwörung | Was das Heldenmenü (Reiter „Fertigkeiten“) unter den ungeübten nicht nennt; Stand vor dem 28.12., als es dafür „nicht_waehlbar“ las | `skripte/menue.gd` |
| `verborgen` | Bergbau | 461c: Bergbau zeigt sich erst ab Kapitel 2; die übrigen nicht wählbaren stehen bei der Erschaffung matt da (984.1, Fund t278.38) | `regeln/brs_held.gd` |
| `ohne_wirkung` | Fallen entschärfen, Illusion, Beschwörung, Tiere beruhigen, Bergbau, Angeln, Jagd, Schmieden, Schneidern, Runenkunde | Release-Plan Block C (Chef 28.12.2026, 15:29: grau und nicht wählbar, bis es wirkt, siehe „nicht_waehlbar“): was in Kapitel 1 nichts bewirkt und in der Erschaffung den Satz [954.1.spaeter] trägt; vorher im Code (erschaffung_brs.gd OHNE_WIRKUNG). Am Code belegt 24.12.: keine Stelle liest den Wert dieser Fertigkeiten, Illusion und Beschwörung haben keinen Zauber. Aus der alten Liste entfallen, weil sie wirken: Überreden (Probe bei Pim), Einschüchtern (Späher verjagen), Heilkunde (Verband), Spähen (Gegner lesen). Neu: Bergbau. 28.12.: Wurfwaffen entfallen, es gibt Wurfmesser (Chef 28.12., 15:46). Schleichen wirkt seit dem 28.12. (welt „schleichen“), das Hügelvolk seit dem 29.12. (voelker „neue_wuerfe_je_kampf“), Schlösser knacken seit K1-090 (welt „knacken“, 4 verschlossene Truhen ohne Fallen) | `skripte/erschaffung_brs.gd` |

### erschaffung.voelker

Gelesen in: `regeln/brs_held.gd`, `regeln/mars.gd`

- **voelker:** E 72: Mensch +1 frei und eine Startfertigkeit mehr (Wandelbar); sonst je +1, +1, -1 und ein Merkmal. neue_wuerfe_je_kampf (Glückskind, Chef 29.12.2026, 08:54): so viele Fehlschläge des Helden je Kampf werden neu gewürfelt, der erste zuerst, das zweite Ergebnis gilt; Angriff, Zauber, Kampfhandlung und Antwort zählen, volle Deckung nicht

| Eintrag | plus | frei | fertigkeit_extra | merkmal | neue_wuerfe_je_kampf |
|---|---|---|---|---|---|
| Mensch | – | 1 | 1 | Wandelbar |  |
| Elf | gewandtheit 1; wahrnehmung 1; zaehigkeit -1 |  |  | Wachsame Sinne |  |
| Zwerg | zaehigkeit 1; verstand 1; gewandtheit -1 |  |  | Steinblut |  |
| Hügelvolk | gewandtheit 1; wille 1; kraft -1 |  |  | Glückskind | 1 |
| Orkblütiger | kraft 1; zaehigkeit 1; wille -1 |  |  | Letzter Atemzug |  |

### erschaffung.fertigkeiten

Gelesen in: `regeln/brs_fertigkeit.gd`, `regeln/brs_held.gd`, +1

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
- **Gelesen von:** `kampf/vorbereiten.gd`, `regeln/kerbe.gd`, `regeln/mars.gd`

- **bedingungen:** netz (1589.2, DESIGN-GEGNER.md 4 Rollenwechsel): die Spinne ist in der Rolle Fernkampf, ihr Ziel steht weder nah noch im Netz (arena.gd rolle_jetzt); rudel: zwei Woelfe stehen, keiner kreist schon, der Held hat gewaehlt, angreifbar; reihe: ein Gegner deckt einen anderen; nicht_versteckt: der Spaeher steht nicht im Schatten; ruf: Grak hat noch keinen gerufen und es ist ein Platz frei; halbes_leben: unter der Haelfte des Lebens

### absichten.je_art

Gelesen in: `kampf/vorbereiten.gd`, `regeln/kerbe.gd`, +1

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `giant_rat` | (bite, 1) | – | `regeln/mars.gd` |
| `giant_bat` | (bite, 1) | – | `regeln/mars.gd` |
| `ghoul` | (bite, 1) | – | – |
| `zombie` | (claw, 1) | – | `regeln/mars.gd` |
| `wolf` | (pounce, 2), (circle, 1, rudel) | – | `regeln/mars.gd` |
| `dire_wolf` | wolf | – | `regeln/mars.gd` |
| `great_spider` | giant_spider | – | – |
| `giant_spider` | (venom, 1), (web, 1, netz) | – | `regeln/mars.gd` |
| `goblin_archer` | (aim, 1), (aim, 1, nicht_versteckt), (shadow, 1, nicht_versteckt) | – | `regeln/mars.gd` |
| `goblin` | (slash, 2), (flank, 1, reihe) | – | `regeln/mars.gd` |
| `goblin_shaman` | goblin | – | `regeln/mars.gd` |
| `hobgoblin_captain` | (heavy, 2), (breakthrough, 1, reihe), (call, 1, ruf), (gather, 1, halbes_leben) | – | `regeln/mars.gd` |
| `bugbear` | (morningstar, 2), (paw, 1) | – | `regeln/mars.gd` |
| `boar` | (tusks, 1) | – | `regeln/mars.gd` |
| `giant_centipede` | (poison_claws, 1) | – | – |
| `stirge` | (sucker, 1) | – | `regeln/mars.gd` |
| `ochre_jelly` | (tongue, 1) | – | `regeln/mars.gd` |
| `kobold` | (stab, 1) | – | `regeln/mars.gd` |
| `skeleton` | (stab, 1) | – | – |

- **1603:** 1603 (Fund Perikles 17.11.): Grundangriffe je Art nach Homer 1057, Kroggs Prankenhieb [1069.ansage.prankenhieb] im Los 2 : 1 wie Wolf, Goblin, Grak; Kobold und Skelett stechen wirklich; _sonst seitdem leer

### absichten.grund_je_art

Herkunft: Chef 14.12., 16:51 „Heap bei Wölfen ist ja eh falsch“: der einfache Angriff je Art im Kerbenkampf (kerbe.gd _absicht); Namen wie je_art (Homer 1057), Wolf beißt; ohne Eintrag bleibt „Hieb“

Gelesen in: `regeln/kerbe.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wolf` | bite | – | `regeln/mars.gd` |
| `dire_wolf` | bite | – | `regeln/mars.gd` |
| `giant_rat` | bite | – | `regeln/mars.gd` |
| `giant_bat` | bite | – | `regeln/mars.gd` |
| `ghoul` | bite | – | – |
| `zombie` | claw | – | `regeln/mars.gd` |
| `bugbear` | morningstar | – | `regeln/mars.gd` |
| `boar` | tusks | – | `regeln/mars.gd` |
| `giant_centipede` | poison_claws | – | – |
| `giant_spider` | poison_claws | – | `regeln/mars.gd` |
| `great_spider` | poison_claws | – | – |
| `stirge` | sucker | – | `regeln/mars.gd` |
| `ochre_jelly` | tongue | – | `regeln/mars.gd` |
| `kobold` | stab | – | `regeln/mars.gd` |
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
| `heilen_unter` | 0,5 | A: vor einem Kampf heilt der Held, wenn Leben oder Mana unter der Haelfte: R1 erst Verband, dann Braten, dann Langes Ausruhen, wenn heute noch nicht; alt Kurze Erholungen bis Leben voll | `regeln/kerbe.gd`, Sim. |
| `verband_vorrat` | 3 | A: im Dorf nach den Heiltraenken Verbaende bis 3 im Beutel (Preis wirtschaft preise Verband, Wirkung welt verband) | Sim. |
| `fleisch_essen` | ja | A: das erste Teil von Ratte, Wolf, Wildschwein ist Fleisch; der Held behaelt es als Braten (heilt welt heilung roast_meat) statt es zu verkaufen; der Erloes von 1 bis 2 Gold je Stueck bleibt in der Rechnung | Sim. |

## kampftraenke

- **Herkunft der Zahlen:** 481.1 (Jerry 02.11.): Vorschlag Sokrates (Zu 481, Chat 18:58): Kampftraenke mit Preis, je ein Zug, Wirkung nach Kraeuterkunde statt Sperre; seit 876 (857a A, Chef 10.11.) nach Alchemie; Chef 18:55 'zwei Runden unverwundbar'. Alle Zahlen A
- **Gelesen von:** `regeln/mars.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wirkung_grund` | 0,5 | A: Wirkung = 0,5 + 0,05 x Alchemie (857a A), hoechstens 2: ohne Alchemie 0,5 (halbe Wirkung statt Gift), Startwert 10 = 1, Decke Kapitel 1 (24) = 1,7, ab 30 = 2 | `regeln/mars.gd`, Sim. |
| `wirkung_je_alchemie` | 0,05 | – | `regeln/mars.gd`, Sim. |
| `wirkung_max` | 2 | – | `regeln/mars.gd`, Sim. |
| `heiltraenke` | 2 | – | Sim. |
| `proben_alchemie` | 10, 24, 30 | – | Sim. |
| `alchemie_decke` | 24 | Spalte 'Alch. 24': wer mit Alchemie beginnt, hat sie bis zur Decke von Kapitel 1 geuebt (Sammeln ist nicht gerechnet) | Sim. |

### kampftraenke.satz

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Steinhaut` | 1 | – | `regeln/mars.gd`, Sim. |
| `Berserkertrank` | 1 | – | `regeln/mars.gd`, Sim. |
| `Alchemistenfeuer` | 2 | – | Sim. |

### kampftraenke.proben

Gelesen in: `regeln/mars.gd`, Sim.

| Eintrag | Steinhaut | Berserkertrank | Alchemistenfeuer |
|---|---|---|---|
| Satz wie oben | 1 | 1 | 2 |
| 2 Steinhaut, 1 Berserker, 4 Feuer | 2 | 1 | 4 |
| 6 Feuer |  |  | 6 |

### kampftraenke.Steinhaut

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `runden` | 2 | – | `regeln/mars.gd`, Sim. |
| `schutz` | 0,5 | – | `regeln/mars.gd`, Sim. |

- **steinhaut:** A: zwei Runden kommt Schaden x (1 - 0,5 x Wirkung) an; Wirkung 2 = unverwundbar (Chef 18:55)

### kampftraenke.Berserkertrank

Gelesen in: `regeln/mars.gd`, Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `runden` | 3 | – | `regeln/mars.gd`, Sim. |
| `schaden_plus` | 0,5 | – | `regeln/mars.gd`, Sim. |

- **berserker:** A: drei Runden Waffenschaden x (1 + 0,5 x Wirkung); nicht fuer Zauber

### kampftraenke.Alchemistenfeuer

Gelesen in: Sim.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schaden` | 10 | – | `regeln/mars.gd`, Sim. |
| `fertigkeit` | Wurfwaffen | – | `regeln/mars.gd`, Sim. |
| `typ` | feuer | – | `regeln/mars.gd`, Sim. |

- **feuer:** A: geworfen (Treffer mit Wurfwaffen und Wahrnehmung), Grundschaden 10 x Wirkung, Feuer; Preis aus 'wirtschaft'; geworfen, wenn sein Grundschaden den der Waffe oder des Zaubers uebersteigt

### kampftraenke.Weihwasser

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schaden` | 10 | – | `regeln/mars.gd`, Sim. |
| `fertigkeit` | Wurfwaffen | – | `regeln/mars.gd`, Sim. |
| `typ` | licht | – | `regeln/mars.gd`, Sim. |
| `nur_untote` | ja | – | `regeln/mars.gd` |

- **weih:** 870.6 A: wie Alchemistenfeuer (alt beide 2W6), Licht, wirkt nur gegen Untote (Homer 870.15); Preis aus 'wirtschaft'

## welt

- **Herkunft der Zahlen:** 870.4 (Tom 11.11., LISTE-UMZUG-BRS.md Schritt 4): die Welt nach dem BRS statt nach dem SRD (Heldwerte entfallen). Alle Zahlen A als Uebergang, so gewaehlt, dass sich wenig aendert (Leben nach BRS sind auf Stufe 1 etwa doppelt so gross wie die alten TP); Vorentscheid Sokrates erbeten (783 W5), Messung 444, Vorlage an den Chef vor B1
- **Gelesen von:** `regeln/brs_held.gd`, `regeln/mars.gd`, `tools/sim444/sim.py`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `essen_je_kochen` | 0,2 | A: eine Mahlzeit heilt dazu 0,2 Leben je Punkt Kochen (alt: Modifikator Konstitution) | `skripte/laden.gd` |
| `handeln_je_punkt` | 0,002 | A: kaufen je Punkt Handeln 0,2 % billiger, verkaufen 0,2 % teurer (Handeln 100: 20 %, wie alt hoechstens Charisma +4); Ruf spaeter | `skripte/laden.gd` |
| `brauen_je_alchemie` | 0,01 | A: Chance auf einen Trank mehr bei Morwens Sud je Punkt Alchemie 1 % (alt 10 % je Punkt Mod(INT)) | `skripte/laden.gd` |
| `kraut_je_kraeutersammeln` | 0,01 | A: Chance auf ein Kraut mehr: 1 % je Punkt Kraeutersammeln (875) und 5 % je Punkt Wahrnehmung ueber 3, darunter 5 % weniger (933: Volk senkt bis 2; alt 15 % je Punkt Mod(WEI)) | `skripte/laden.gd` |
| `kraut_je_wahrnehmung` | 0,05 | – | `skripte/laden.gd` |
| `kraut_wahrnehmung_ab` | 3 | – | `skripte/laden.gd` |
| `bemerken_felder` | 4 | – | `regeln/brs_held.gd`, `skripte/herde.gd` |
| `bemerken_je_gewandtheit` | 0,2 | – | `regeln/brs_held.gd` |
| `bemerken_min` | 2 | – | `regeln/brs_held.gd` |
| `hinterhalt_je_wahrnehmung` | 0,075 | – | `regeln/brs_held.gd` |
| `hinterhalt_min` | 0,4 | – | `regeln/brs_held.gd` |
| `sinne_ab` | 3 | A: Monster bemerken den Helden aus bemerken_felder, je Punkt Gewandtheit ueber sinne_ab ein Fuenftelfeld spaeter (abgerundet, Gewandtheit 8: ein Feld), mindestens bemerken_min (alt je zwei Punkte Mod(GES) ein Feld); Hinterhalt je Punkt Wahrnehmung ueber sinne_ab 7,5 % seltener, hoechstens bis 40 %; unter sinne_ab (Volk senkt bis 2, 933) je Punkt 7,5 % haeufiger, Bemerken bleibt durch das Abrunden gleich (alt 15 % je Punkt Mod(WEI)) | `regeln/brs_held.gd`, `skripte/nebel.gd` |
| `wissen_verstand_ab` | 6 | 870d Vorentscheid Sokrates (11.11., 02:00): Schwaechen und Staerken der Gegner vorher sehen ab Verstand 6 (alt INT 12) | `regeln/brs_held.gd`, `regeln/mars.gd`, +1 |
| `wissen_siege_min` | 1 | Gedaechtnis je Held (Chef 10.12., 13:23: angewandt, wirksam und Kampf gewonnen; Karte 13:27 Variante 1 Verstand): eine Schwaeche oder Staerke einer Gegnerart ist gelernt nach (wissen_verstand_ab - Verstand) gewonnenen Kaempfen, in denen sie wirkte, mindestens wissen_siege_min (Verstand 5: 1, 4: 2, 3: 3); Staerken und Treffer der Gefaehrten zaehlen mit, Verstand unter 3 rechnet weiter (2: 4); der Ziel-Tipp zeigt nur Bekanntes, ohne ? (Chef 13:35 Ja zu 1, 2, 3, 4; 13:53); Flaggen im Spielstand | `regeln/mars.gd`, `skripte/bestiarium.gd` |
| `leiden_zaehigkeit_ab` | 5 | A: Gift und Blutung aus einem Kampf klingen je Punkt Zaehigkeit ueber 5 eine Runde frueher ab (alt Mod(KON)) | `skripte/spiel.gd` |

### welt.heilung

Gelesen in: `regeln/mars.gd`, Sim.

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

### welt.braten

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `rang` | 0 | – | Sim. |
| `ring_ms` | 900 | – | – |
| `ring_je_kochen` | 46 | – | – |
| `fenster_ms` | 100 | – | – |
| `fenster_je_kochen` | 9 | – | – |
| `uebung` | 1 | – | Sim. |
| `verlust` | 1 | – | – |
| `leicht_s` | 1,5 | – | – |
| `urteil_s` | 0,6 | – | – |

### welt.flicken

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `herkunft` | Schmiedelehrling | – | `regeln/brs_held.gd` |
| `tipp_dp` | 36 | – | – |
| `metall` | Eisen, Platte, Kette, Schuppe, Schiene | – | – |
| `holz` | quarterstaff, staff, wand | – | – |
| `meisterwerk_guete` | 2 | – | – |
| `meisterwerk_rang` | Meister | – | – |
| `schlaege` | 0, 3, 3, 3 | – | – |
| `uebung` | 1, 2, 3 | – | Sim. |
| `ring_ms` | 700 | – | – |
| `ring_je_schmieden` | 20 | – | – |
| `fenster_ms` | 95 | – | – |
| `fenster_je_schmieden` | 4,5 | – | – |
| `geh_max_s` | 4 | – | – |
| `leicht_s` | 0,7 | – | – |
| `urteil_s` | 0,6 | – | – |

#### welt.flicken.gewicht

Gelesen in: `regeln/brs_held.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `MEDIUM` | Mittlere Rüstung | – | `regeln/brs_held.gd` |
| `HEAVY` | Schwere Rüstung | – | `regeln/brs_held.gd` |

- **sonst:** Leichte Rüstung

### welt.ausdauer

Gelesen in: `regeln/brs_held.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `sekunden` | 6 | – | `regeln/brs_held.gd` |
| `je_punkt` | 0,5 | – | `regeln/brs_held.gd`, `regeln/mars.gd` |
| `mitte` | 10 | – | `regeln/brs_held.gd` |
| `je_zwei_stufen` | 1 | – | `regeln/brs_held.gd` |
| `min` | 2 | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `schwer_kraft` | 7 | – | `regeln/brs_held.gd` |

### welt.gebiet

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `forest` | Wald | – | – |
| `deep_forest` | Tiefer Wald | – | – |
| `cave` | Höhle | – | – |

### welt.start_waffe

Gelesen in: `regeln/brs_held.gd`

| Eintrag | Einhänder | Bogen | Dolche | Stangenwaffen | Stumpfe Waffen | Wurfwaffen |
|---|---|---|---|---|---|---|
| Wanderer | shortsword | shortbow | dagger | spear | quarterstaff | throwing_knife |

### welt.start

Gelesen in: `regeln/brs_held.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `Wachsoldat` | longsword, chain_shirt, round_shield, wraps, boots, cloak | – | Sim. |
| `Jägerkind` | shortbow, throwing_knife, leather, hood, gloves, boots | – | – |
| `Zauberlehrling` | quarterstaff, robe, leggings | – | – |
| `Klosterschüler` | quarterstaff, novice_habit, wraps, leggings | – | – |
| `Kräutersammler` | dagger, forager_shirt, wraps, leggings | – | Sim. |
| `Schmiedelehrling` | quarterstaff, smith_shirt, wraps, leggings | – | Sim. |
| `Herumtreiber` | dagger, leather, gloves, boots | – | – |
| `Wanderer` | shortsword, wayfarer_shirt, wraps, leggings | – | `regeln/brs_held.gd` |

### welt.sud

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ringe` | 2 | – | – |
| `wechsel_s` | 0,2 | – | – |
| `ring_ms` | 850 | – | – |
| `ring_je_alchemie` | 25 | – | – |
| `fenster_ms` | 110 | – | – |
| `fenster_je_alchemie` | 5 | – | – |
| `perfekt_ms` | 90 | – | – |
| `perfekt_zweiter` | 0,25 | – | – |
| `kessel_felder` | 3 | – | – |
| `geh_max_s` | 4 | – | – |
| `leicht_s` | 1,5 | – | – |
| `urteil_s` | 0,6 | – | – |

| Eintrag | potion | remedy | greater_potion | alchemist_fire |
|---|---|---|---|---|
| rezepte | rang 0; uebung 1 | rang 0; uebung 1 | rang 1; uebung 2 | rang 1; uebung 2 |

### welt.knacken

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Schlösser knacken | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `dietrich_id` | lockpick | – | – |
| `ring_je_knacken` | 5 | – | – |
| `schneller_bis` | 10 | – | – |
| `schneller_unter` | 25 | – | – |
| `fenster_je_knacken` | 1 | – | – |
| `fenster_je_gewandtheit` | 2 | – | – |
| `gewandtheit_ab` | 3 | – | – |
| `leicht_uebung_faktor` | 0,1 | – | – |
| `fehlversuch_uebung_faktor` | 0,5 | – | – |
| `urteil_s` | 0,6 | – | – |
| `wechsel_s` | 0,2 | – | – |
| `kraft_laerm_felder` | 25 | – | – |

| Eintrag | 1 | 2 |
|---|---|---|
| stufen | ringe 1; ring_ms 950; schneller_ms 200; fenster_ms 130; uebung 1; kraft_ab 5 | ringe 2; ring_ms 800; schneller_ms 170; fenster_ms 110; uebung 2; kraft_ab 7 |

### welt.schleichen

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `tempo` | 0,6 | – | – |
| `ducken_ab` | 1,2 | – | – |
| `vorn` | 1 | – | – |
| `seite` | 0,95 | – | – |
| `hinten` | 0,65 | – | – |
| `vorn_grad` | 60 | – | – |
| `hinten_grad` | 120 | – | – |
| `je_fertigkeit` | 0,0033 | – | – |
| `still` | 0,55 | – | – |
| `vor_der_nase` | 1,9 | – | – |
| `lauerer_felder` | 2 | – | – |
| `sicht_proben_je_feld` | 4 | – | – |
| `aufmerksam` | 0,75, 1,25 | – | – |
| `nacht` | 0,75 | – | – |
| `schein` | 1,25 | – | – |
| `nachtsicht` | wolf, goblin, goblin_archer, goblin_shaman, kobold, giant_rat, giant_bat, giant_spider, great_spider, skeleton, zombie, ghoul | – | – |
| `verdeckt` | TREE, WALL, CAVE_WALL, ROOF, ROOF_BLUE, GATE, SHELF | – | – |
| `vorn_eile` | 6 | – | – |
| `verdacht_ms` | 600 | – | – |
| `verdacht_je_fertigkeit_ms` | 0 | – | – |
| `vergessen` | 0,5 | – | – |
| `horchen_ms` | 400 | – | – |
| `zeichen_blass` | 0,45 | – | – |
| `herzschlag_ms` | 950 | – | – |
| `herzschlag_pegel` | 0,8 | – | – |
| `schritt_pegel` | 0,45 | – | – |
| `boden_ms` | 1000 | – | – |
| `rock_bein` | 0,6 | – | – |
| `wende_grad_je_s` | 200 | – | – |
| `wende_takt` | 1,7 | – | – |
| `uebung` | 3 | – | Sim. |
| `uebung_bemerkt` | 1 | – | – |
| `wachsam` | dire_wolf, bugbear, hobgoblin_captain | – | – |

- **liesmich:** A, Vorschlag Schleichen (Chef 28.12., 15:46), Abnahme offen: geduckt geht der Held mit tempo mal Gehen; aus dem Rennen duckt er sich erst, wenn er hoechstens ducken_ab mal so schnell ist. Ein Gegner sieht ihn aus bemerken_felder (Leuchtfunke wie immer, die Gewandtheit zaehlt nur aufrecht; ein Lauerer aus lauerer_felder), mal einem Wert aus der Spanne aufmerksam, den jeder Gegner beim Erscheinen einmal zieht und behaelt, mal vorn, seite oder hinten, je nach Winkel zu seinem Blick (vorn bis vorn_grad, hinten ab hinten_grad), mal 1 - je_fertigkeit x Schleichen, im Stehen mal still; so nah (Felder) wie vor_der_nase sieht er ihn von vorn immer, nie weiter als aufrecht. volk, statur: so auffaellig ist der Koerper (Chef 16.12., 11:15). nacht: im Dunkeln ohne Fackel und Funke sieht so viel weniger weit, wer nicht in nachtsicht steht. schein (Vorschlag Bello 29.12., Zahl nimmt der Chef ab): im Schein einer angezuendeten Wandfackel sieht so viel weiter, wer den Helden sieht, geduckt wie aufrecht, auch mit Nachtsicht und im Rudel; nicht Bosse (wachsam); aufrecht auf ganze Felder aufgerundet. verdeckt: Kacheln, hinter denen er ungesehen bleibt, geprueft an sicht_proben_je_feld Stellen je Feld. Sieht er ihn, horcht er erst auf: er bleibt stehen, dreht sich hin, das Herz schlaegt (herzschlag_ms, herzschlag_pegel), mindestens horchen_ms lang; das Zeichen beginnt mit der Deckkraft zeichen_blass. Erst nach verdacht_ms + verdacht_je_fertigkeit_ms x Schleichen jagt er, von vorn vorn_eile mal so schnell; sieht er ihn solange nicht, vergisst er mit vergessen mal so schnell, auch wenn der Held aufrecht geht und ihn niemand aus dem Rudel sieht. boden_ms: so lange haelt das Aufrichten die Fuesse noch am Boden. rock_bein: so weit vom Knoechel zum Knie bleibt unter einer Robe das Bein. wende_grad_je_s: so schnell wendet er sich geduckt im Stand. wende_takt: so viel schneller als im Gang tritt er dabei. schritt_pegel: so viel leiser klingt ein geduckter Schritt. Wer angreift, bevor er gejagt wird, beginnt den Kampf. wachsam: Bosse, die nur wie bisher bemerken und sich nicht ueberraschen lassen. volk_gewinn: so viel von jedem Punkt Schleichen kommt bei diesem Volk an (fehlt es: 1). uebung: Benutzungen, die ein gelungenes Anschleichen zaehlt, uebung_bemerkt: die ein Fehlschlag zaehlt (Chef 28.12., 22:40); beides sofort, jeder Gegner einmal, bis er neu erscheint

| Eintrag | Hügelvolk | Zwerg | Elf | Orkblütiger | schlank | kraeftig |
|---|---|---|---|---|---|---|
| volk | 0,94 | 0,97 | 0,96 | 1,16 |  |  |
| volk_gewinn | 1,1 | 1,05 | 1,05 | 0,7 |  |  |
| statur |  |  |  |  | 0,95 | 1,05 |

### welt.verfolgen

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `aufgeben_ms` | 1600 | – | – |
| `ans_feuer_ms` | 10000 | – | – |
| `am_feuer_ms` | 1100 | – | – |
| `rand_felder` | 2 | – | – |
| `laut_pegel` | 0,8 | – | – |
| `sicht_blende_ms` | 400 | – | – |
| `sicht_rudel_ms` | 2000 | – | – |

- **liesmich:** A (Chef 29.12.: Tiere drehten einfach um, fuer den Spieler nicht nachvollziehbar), abgenommen am Film (Chef 29.12., Daumen 454514380): entkommt der Held, bleibt das Tier aufgeben_ms stehen, sieht ihm nach und gibt mit laut_pegel seinen Ruhelaut (leiser mit der Entfernung), dann geht es heim. Steht der Held an einem Schutzort, an dem ihn jemand abschirmt (Garrick, Morwen), folgt es hoechstens ans_feuer_ms bis rand_felder vor den Kreis, wird dort abgewehrt und haelt am_feuer_ms inne, waehrend die Fackel aus dem Feuer kommt. sicht_blende_ms (Bello 29.12.): so lange blendet ein Monster am Rand der Sicht ein und aus. sicht_rudel_ms (Bello 29.12.): hoechstens so lange nach dem letzten eigenen Blick bleibt eines zu sehen, weil ein anderes seines Rudels noch in Sicht ist

### welt.spaehen

Herkunft: K1-050 (DESIGN-BRS.md 7 'Spaehen durch Verweilen'): im Wald und in Hoehlen schaut sich der Held beim Stehenbleiben nach warte_max_s (Spaehen 1) bis warte_min_s (Spaehen 100, linear ueber warte_spanne) im Radius basis_radius + floor((Spaehen + Wahrnehmung) / teiler) und Kegel +-blick_grad (160 Grad) um (Kopfschwenk +-kopf_grad je kopf_schritt_s); danach alle wieder_s. Funde: offene Kraeuter < kraut_von (50 %), verborgene Kraeuter kraut_von..kraut_bis-1 (Chef 30.12., 23:45 „ich finde nie irgendwo irgendwas“, 23:50 „Ja, das Spähen so erweitern“: 25 % aller f-Kacheln, im Mittel gut fuenf statt knapp drei je Wald und Tag), dunkle Wandfackeln, Lauerer; dazu ungeoeffnete Truhen und Gegner in Sicht bis Umkreis mal sicht_mal, Gegner mit Namen, ab Spaehen stufe_ab auch mit Stufe; je Fund uebung, Marke marke_s, Raschelklang raschel_pegel/raschel_tempo.

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `fertigkeit` | Spähen | – | `regeln/brs_held.gd`, `regeln/mars.gd`, Sim. |
| `warte_max_s` | 3 | – | – |
| `warte_min_s` | 1 | – | – |
| `warte_spanne` | 99 | – | – |
| `wieder_s` | 2 | – | – |
| `basis_radius` | 3 | – | – |
| `teiler` | 10 | – | – |
| `sicht_mal` | 2 | – | – |
| `stufe_ab` | 15 | – | – |
| `blick_grad` | 80 | – | – |
| `uebung` | 1 | – | Sim. |
| `marke_s` | 3 | – | – |
| `kraut_von` | 50 | – | – |
| `kraut_bis` | 75 | – | – |
| `kopf_grad` | 70 | – | – |
| `kopf_schritt_s` | 0,85 | – | – |
| `raschel_pegel` | 0,35 | – | – |
| `raschel_tempo` | 0,9 | – | – |

## zustaende

- **Herkunft der Zahlen:** 870.6 (Zu 870.6 von Tom 11.11., 02:13; Sokrates 20:05): was im Kampf noch in Wuerfeln der alten Fassung rechnete (Gift, Brand, Blutung, Schwaechung, Saettigung, Sammeln des Schamanen, Untotenzaehigkeit) nach dem BRS, ohne Massstab der alten Trefferpunkte. Alle Zahlen A, bis 444 sie misst (dann Chef)
- **Gelesen von:** `regeln/mars.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `sammeln_anteil` | 0,28 | A: Grak heilt sich beim Sammeln um diesen Anteil seines vollen Lebens (alt 2W10 gegen 6W10+6 Trefferpunkte, im Mittel 11 von 39 = 28 %; 0,5 nahm 444 bis 11 Punkte bei Stufe 5, 870.6 Tuffy 11.11.) | `regeln/kerbe.gd`, `regeln/mars.gd` |

### zustaende.schaden_anteil

Gelesen in: `regeln/mars.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `POISON` | 0,08 | – | `regeln/mars.gd` |
| `BURN` | 0,1 | – | `regeln/mars.gd` |
| `BLEED` | 0,06 | – | `regeln/mars.gd` |

### zustaende.treffer

Gelesen in: `regeln/mars.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `SLOW` | -10 | – | `regeln/mars.gd` |
| `WEAK` | -10 | – | `regeln/mars.gd` |
| `satt` | 5 | – | `regeln/mars.gd` |

### zustaende.schaden_faktor

Gelesen in: `regeln/mars.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `WEAK` | 0,8 | – | `regeln/mars.gd` |
| `satt` | 1,1 | – | `regeln/mars.gd` |

### zustaende.untot_zaeh

Gelesen in: `regeln/mars.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `basis` | 95 | – | `regeln/mars.gd` |
| `je_prozent` | 1,1 | – | `regeln/mars.gd` |

## gegenstaende

- **Regel** (`DESIGN-BRS.md` „11. Ausrüstung: Seltenheit, Abnutzung und Reparatur“): Seltenheitsdecke je Kapitel (644 C2): in Kapitel 1 als Beute höchstens ungewöhnlich, Bosse und besondere Funde höchstens selten
- **Herkunft der Zahlen:** 870.6 (N 11, 870a 6 A, 644 B und C): was beim Fund gewuerfelt wird (godot/skripte/beute.gd). Seltenheiten, Gewichte, Decken, Mindeststufen, Preisfaktoren: Startwerte der alten Fassung (Loot.kt, beute.gd); Guete, Werte und Deckel der Zusatzeigenschaften, Gewichtung nach Fertigkeiten: A, bis 444 sie misst (dann Chef)
- **Gelesen von:** `regeln/brs_held.gd`, `skripte/beute.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `seltenheiten` | COMMON, UNCOMMON, RARE, VERY_RARE, EPIC, DIVINE | – | – |
| `kapitel1_ungewoehnlich_ab_stufe` | 2 | – | `skripte/beute.gd` |
| `kapitel1_ungewoehnlich_promille` | 150 | – | `skripte/beute.gd` |
| `beute_chance` | 0,38 | Chance, dass ein gewoehnlicher Gegner ein Stueck fallen laesst (Loot.drops); Bosse eins der Decke 'besonders' ab selten und 0 bis 2 weitere, Elite eins ab ungewoehnlich | `skripte/beute.gd` |
| `preis_grund_plus` | 10 | – | `skripte/beute.gd` |
| `preis_je_stufe` | 0,2 | – | `skripte/beute.gd` |
| `guete` | Normal, Gut, Meisterhaft | A: Guete beim Fund (-1 Schlecht mit guete_schlecht_*, 0 Normal, 1 Gut, 2 Meisterhaft); in Kapitel 1 als gewoehnliche Beute hoechstens Gut; Bosse ohne Schlecht; Haendler verkaufen Normal; Einzelstuecke fest. Alt 'plus' (+1 ab selten) geht in Guete auf (870a 6 A) | `regeln/brs_held.gd`, `skripte/beute.gd` |
| `guete_faktor` | 1, 1,15, 1,3 | A: Faktor auf den Grundschaden der Waffe und den Schutzwert von Ruestung und Schild (N 11 'hebt die Werte der Grundform') | `regeln/brs_held.gd`, `regeln/brs_kampf.gd`, +1 |
| `guete_schlecht_faktor` | 0,85 | – | `skripte/beute.gd` |
| `guete_preis` | 1, 1,5, 2,5 | – | `skripte/beute.gd` |
| `guete_schlecht_preis` | 0,5 | – | `skripte/beute.gd` |
| `guete_gewicht_beute` | 70, 12, 3 | – | `skripte/beute.gd` |
| `guete_schlecht_gewicht_beute` | 15 | – | `skripte/beute.gd` |
| `guete_gewicht_besonders` | 50, 35, 15 | – | `skripte/beute.gd` |
| `guete_schlecht_gewicht_besonders` | 0 | – | `skripte/beute.gd` |
| `guete_decke_kapitel1` | Gut | – | `skripte/beute.gd` |
| `zusatz_schritt_stufen` | 3 | – | `skripte/beute.gd` |
| `zusatz_gewicht` | 2 | 644a D: beim Fund wuerfeln Grundwerte als Zusatzeigenschaft mit halbem Gewicht (zusatz_gewicht x grundwert_gewicht) gegenueber den uebrigen (zusatz_gewicht) | `skripte/beute.gd` |
| `grundwert_gewicht` | 0,5 | – | `skripte/beute.gd` |
| `beute_stufe_ueber_held` | 1 | 644a A: Beute eines Kampfs in der Stufe des staerksten Gegners, hoechstens Heldenstufe + beute_stufe_ueber_held (beute.gd beute_stufe); Gaben ebenso (beute.gd gabe_stufe) | `skripte/beute.gd` |
| `laden_grundwert_ab_kapitel` | 2 | 644a D (N 11 'Kein Deckel'): Haendler verkaufen erst ab diesem Kapitel Stuecke mit einem Grundwert als Zusatzeigenschaft (beute.gd laden_ohne_grundwert) | `skripte/beute.gd` |
| `fertigkeit_grund` | 10 | A (870a 6, kein Klassenfilter): Beute nach den Fertigkeiten des Helden gewichtet: Gewicht je Grundform = fertigkeit_grund + Wert der Fertigkeit, die sie braucht (Waffengruppe, Ruestung, Schild); ohne Fertigkeit fertigkeit_grund + fertigkeit_grund | `skripte/beute.gd` |

- **spanne:** 644a A mit Spanne (Chef 12.11., 08:21; DESIGN-BRS.md 11 'Gegenstandsstufe'): die Gegenstandsstufe hebt die Zusatzeigenschaften in Schritten von zusatz_schritt_stufen Stufen (1-3 einmal, 4-6 doppelt, 7-9 dreifach ...); 'spanne' [von, bis] mal Schritt, beim Fund gewuerfelt, am Stueck steht die Zahl, die wirkt; Schutzwert 'wert' mal Schritt; Grundwert je Stueck immer +1; Fertigkeit (episch) +1, ab Stufe 6 +2. Rechnung tools/sim444/stufe644a.py
- **einzelstuecke:** 161 Schritt 1 (Salzwedel 17.12.): die Werte je Einzelstueck stehen im Gegenstandskatalog, Feld einzel {seltenheit, guete, zusatz}, Grundform im Feld grundform. Frueher hier: 870.6 (870a 6 A: alt „+1“ wird Meisterhaft, Zusatzeigenschaften nur aus N 11): Werte A nach den alten Stuecken (Uniques.kt; Strahlen-, Feuer-, Blutungs- und Schadenswerte durch kritisch, Zauberschaden, Leben ersetzt); Namen und Texte im Gegenstandskatalog; Fluesterklinge als Dolch (Homer 870.14); vier neue Stuecke der Truhe cave_3 (STORY-BRS-HELD.md); Wurfwaffen: Elstern, Grundform throwing_knife (28.12.)

### gegenstaende.zusatzzahl

Gelesen in: `skripte/beute.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `COMMON` | 0 | – | `regeln/brs_held.gd`, `skripte/beute.gd` |
| `UNCOMMON` | 1 | – | `skripte/beute.gd` |
| `RARE` | 2 | – | `skripte/beute.gd` |
| `VERY_RARE` | 3 | – | `skripte/beute.gd` |
| `EPIC` | 4 | – | `skripte/beute.gd` |
| `DIVINE` | 5 | – | `skripte/beute.gd` |

### gegenstaende.gewicht

Gelesen in: `regeln/brs_held.gd`, `skripte/beute.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `COMMON` | 560 | – | `regeln/brs_held.gd`, `skripte/beute.gd` |
| `UNCOMMON` | 270 | – | `skripte/beute.gd` |
| `RARE` | 115 | – | `skripte/beute.gd` |
| `VERY_RARE` | 40 | – | `skripte/beute.gd` |
| `EPIC` | 12 | – | `skripte/beute.gd` |
| `DIVINE` | 3 | – | `skripte/beute.gd` |

### gegenstaende.mindeststufe

Gelesen in: `skripte/beute.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `EPIC` | 3 | – | `skripte/beute.gd` |
| `DIVINE` | 5 | – | `skripte/beute.gd` |

### gegenstaende.decke_beute

Gelesen in: `skripte/beute.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `1` | UNCOMMON | – | – |
| `2` | RARE | – | – |
| `3` | VERY_RARE | – | – |
| `sonst` | EPIC | – | `skripte/beute.gd` |

### gegenstaende.decke_besonders

Gelesen in: `skripte/beute.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `1` | RARE | – | – |
| `2` | VERY_RARE | – | – |
| `3` | EPIC | – | – |
| `4` | EPIC | – | – |
| `sonst` | DIVINE | – | `skripte/beute.gd` |

### gegenstaende.preis_faktor

Gelesen in: `skripte/beute.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `COMMON` | 1 | – | `regeln/brs_held.gd`, `skripte/beute.gd` |
| `UNCOMMON` | 3 | – | `skripte/beute.gd` |
| `RARE` | 8 | – | `skripte/beute.gd` |
| `VERY_RARE` | 20 | – | `skripte/beute.gd` |
| `EPIC` | 50 | – | `skripte/beute.gd` |
| `DIVINE` | 150 | – | `skripte/beute.gd` |

### gegenstaende.zusatz

Gelesen in: `regeln/brs_held.gd`, `skripte/beute.gd`

#### gegenstaende.zusatz.STR

Gelesen in: `regeln/brs_held.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd`, `skripte/beute.gd` |
| `grundwert` | kraft | – | `regeln/brs_held.gd`, `skripte/beute.gd` |

#### gegenstaende.zusatz.DEX

Gelesen in: `regeln/brs_held.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd`, `skripte/beute.gd` |
| `grundwert` | gewandtheit | – | `regeln/brs_held.gd`, `skripte/beute.gd` |

#### gegenstaende.zusatz.CON

Gelesen in: `regeln/brs_held.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd`, `skripte/beute.gd` |
| `grundwert` | zaehigkeit | – | `regeln/brs_held.gd`, `skripte/beute.gd` |

#### gegenstaende.zusatz.INT

Gelesen in: `regeln/brs_held.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd`, `skripte/beute.gd` |
| `grundwert` | verstand | – | `regeln/brs_held.gd`, `skripte/beute.gd` |

#### gegenstaende.zusatz.WIS

Gelesen in: `regeln/brs_held.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd`, `skripte/beute.gd` |
| `grundwert` | wahrnehmung | – | `regeln/brs_held.gd`, `skripte/beute.gd` |

#### gegenstaende.zusatz.CHA

Gelesen in: `regeln/brs_held.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd`, `skripte/beute.gd` |
| `grundwert` | wille | – | `regeln/brs_held.gd`, `skripte/beute.gd` |

#### gegenstaende.zusatz.AC

Gelesen in: `regeln/brs_held.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd`, `skripte/beute.gd` |
| `je_schritt` | ja | – | `skripte/beute.gd` |
| `gewicht` | 0,5 | – | `regeln/brs_held.gd`, `skripte/beute.gd` |

#### gegenstaende.zusatz.HP

Gelesen in: `regeln/brs_held.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `spanne` | 4, 6 | – | `skripte/beute.gd` |

#### gegenstaende.zusatz.SP

Gelesen in: `regeln/brs_held.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `spanne` | 4, 6 | – | `skripte/beute.gd` |

#### gegenstaende.zusatz.CRIT

Gelesen in: `regeln/brs_held.gd`, `skripte/beute.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `spanne` | 2, 4 | – | `skripte/beute.gd` |
| `prozent` | ja | – | `regeln/brs_held.gd`, `skripte/beute.gd` |

#### gegenstaende.zusatz.SPELL

Gelesen in: `regeln/brs_held.gd`, `skripte/beute.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `spanne` | 8, 12 | – | `skripte/beute.gd` |
| `prozent` | ja | – | `regeln/brs_held.gd`, `skripte/beute.gd` |

#### gegenstaende.zusatz.TENACITY

Gelesen in: `regeln/brs_held.gd`, `skripte/beute.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `spanne` | 4, 6 | – | `skripte/beute.gd` |
| `prozent` | ja | – | `regeln/brs_held.gd`, `skripte/beute.gd` |

#### gegenstaende.zusatz.SKILL

Gelesen in: `regeln/brs_held.gd`, `skripte/beute.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `wert` | 1 | – | `regeln/brs_held.gd`, `skripte/beute.gd` |
| `wert2_ab_stufe` | 6 | – | `skripte/beute.gd` |
| `ab_seltenheit` | EPIC | – | `skripte/beute.gd` |

### gegenstaende.deckel

Gelesen in: `regeln/brs_held.gd`

### gegenstaende.erlaubt

Gelesen in: `skripte/beute.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `WAFFE` | STR, DEX, CRIT | – | `skripte/beute.gd` |
| `FERNWAFFE` | DEX, WIS, CRIT | – | `skripte/beute.gd` |
| `FOKUS` | CHA, INT, SPELL, SP, CRIT | – | `skripte/beute.gd` |
| `SHIELD` | AC, HP, CON, STR, TENACITY | – | `regeln/brs_held.gd`, `skripte/beute.gd` |
| `HEAD` | STR, DEX, CON, INT, WIS, CHA, AC, HP, SP, SPELL, TENACITY | – | `skripte/beute.gd` |
| `CHEST` | AC, HP, STR, DEX, CON, TENACITY | – | `regeln/brs_held.gd`, `skripte/beute.gd` |
| `ARMS` | STR, DEX, CRIT, AC | – | `skripte/beute.gd` |
| `LEGS` | DEX, CON, AC, HP, TENACITY | – | `skripte/beute.gd` |
| `CLOAK` | AC, TENACITY, DEX, CHA, HP | – | `skripte/beute.gd` |
| `AMULET` | STR, DEX, CON, INT, WIS, CHA, SPELL, HP, SP, TENACITY | – | `skripte/beute.gd` |
| `RING` | STR, DEX, CON, INT, WIS, CHA, CRIT, SPELL, SP | – | `skripte/beute.gd` |

## tragkraft

- **Regel** (`DESIGN-BRS.md` „10. Herstellen und Sammeln“): Tragkraft: Kraft bestimmt, wie viel der Held trägt.
- **Herkunft der Zahlen:** 2.9 Tragkraft (DESIGN-BRS.md 10, E 41; Chef 06.12., 22:3x: Ja zu Vorschlag Ausruestung 21:56 und Nachrechnung 22:30 mit den Lasten von Sokrates 22:31). Grenze = grund + je_kraft x Kraft (Wert mit Uebung und Ausruestung), mit Nimmersatt-Beutel + nimmersatt. Ueber der Grenze unterwegs (Gehen und Rennen) Tempo x Grenze / Last, mindestens tempo_min; im Kampf ohne Wirkung; aufnehmen geht immer
- **Gelesen von:** `regeln/tragkraft.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `grund` | 25 | – | `regeln/tragkraft.gd` |
| `je_kraft` | 5 | – | `regeln/tragkraft.gd` |
| `nimmersatt` | 25 | – | `regeln/tragkraft.gd` |
| `nimmersatt_id` | bottomless_bag | – | `regeln/tragkraft.gd`, `skripte/ladenschirm.gd` |
| `tempo_min` | 0,5 | – | `regeln/tragkraft.gd`, `skripte/begleiter.gd`, +2 |
| `gang` | schwer | Chef 10.12., 06:12 (Rennen unter Last wie Zeitlupe): wie er ueber der Grenze laeuft (held.gd last_art). heute: wie bisher; tempo: Bewegung nach dem wahren Tempo (unter der Rennschwelle ohne Last geht er); schwer: wie tempo, dazu bei tempo_min um beuge_grad vorgebeugt, Atem sichtbar (atem_last) und hoerbar (keuchen_pegel): Abstand keuchen_s von, bis; nach keuchen_folge Zuegen Pause keuchen_pause_s von, bis; deckel: die Last deckelt nur das Hoechsttempo (Rennen x Grenze / Last), Gehen bleibt. Chef 10.12., 07:33: bei Last nehmen wir B (schwer) | `regeln/tragkraft.gd` |
| `beuge_grad` | 16 | – | `skripte/held.gd` |
| `atem_last` | 0,8 | – | `skripte/held.gd` |
| `keuchen_s` | 2,4, 4,2 | – | `skripte/held.gd` |
| `keuchen_folge` | 4 | – | `skripte/held.gd` |
| `keuchen_pause_s` | 8, 14 | – | `skripte/held.gd` |
| `keuchen_pegel` | 0,3 | – | `skripte/held.gd` |

### tragkraft.last_ruestung

Gelesen in: `regeln/tragkraft.gd`

| Eintrag | CLOTH | LIGHT | MEDIUM | HEAVY |
|---|---|---|---|---|
| oberkoerper | 2 | 5 | 10 | 15 |
| teil | 1 | 1 | 2 | 3 |

### tragkraft.last_art

Gelesen in: `regeln/tragkraft.gd`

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

Gelesen in: `regeln/tragkraft.gd`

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

## anzeige

- **Herkunft der Zahlen:** Anzeige am Handy, keine Spielregel. schrift_hoechstens: bis zu dieser Schriftgroesse des Handys (Einstellungen, Anzeige) waechst die Schrift des Spiels mit, darueber bleibt sie stehen (Chef im Chat 28.12.: Ja, Deckel ist bei 1,3-fach; davor: man kann jetzt nicht fuer jeden eine Sonderregel einbauen). Gelesen an einer Stelle: skripte/stil.gd schrift_vom_handy. meldung_ms, meldung_lang_ms: so lange steht die kurze Meldung oben auf der Karte, in einer Zeile wie bisher, umgebrochen laenger (Bello 29.12., 10:29); hinweis_zeichen_ms: so lange steht der Hinweis zu den Ausrufezeichen beim ersten Schleichen, meldung_lang_ms davon muss er gestanden haben, sonst kommt er beim naechsten Schleichen wieder (Bello 29.12.; skripte/spiel.gd schleichen_um); meldung_abstand_dp: so weit unter der Kopfleiste, die mit der Schrift waechst (Bello 29.12., 10:40; bei Schrift 1,0 wie bisher 72 dp unter dem Rand); skripte/steuerung.gd kurz
- **Gelesen von:** `skripte/spiel.gd`, `skripte/steuerung.gd`, `skripte/stil.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `schrift_hoechstens` | 1,3 | – | `skripte/stil.gd` |
| `meldung_ms` | 1800 | – | `skripte/spiel.gd`, `skripte/steuerung.gd` |
| `meldung_lang_ms` | 3000 | – | `skripte/spiel.gd`, `skripte/steuerung.gd` |
| `hinweis_zeichen_ms` | 6000 | – | `skripte/spiel.gd` |
| `meldung_abstand_dp` | 8,917 | – | `skripte/steuerung.gd` |

## schwierigkeit

- **Herkunft der Zahlen:** 39 Schwierigkeit (Vorgang 39.1, Chef 16.10.: '39.1 A, Build nach 38', drei Stufen; Chef 25.12. im Chat: Leicht 0,8, Schwer 'Faktor 1,2 fuer alle'; Chef 27.12.: 'Das ist schon entschieden.'). Je Stufe: gegner_leben und gegner_schaden als Faktor auf Leben und Schaden jedes Gegners, wenn er fuer den Kampf gebaut wird (brs.gd nach_schwierigkeit ueber brs_kampf.gd gegner); ziel_sofort_gold: das Ziel eines angenommenen Aushangs steht gleich auf der Karte (kartenreiter.gd). Nicht betroffen: Ring, Erfahrung, Beute, Tempo der Bewegungen, Goldverlust, Verschleiss. Die Wahl gilt je Held (zustand.gd schwierigkeit), ohne Wahl gilt voreinstellung; der Kampf nimmt die Stufe beim Aufruf, Umstellen wirkt ab dem naechsten Kampf
- **Gelesen von:** `regeln/schwierigkeit.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `voreinstellung` | normal | – | `regeln/schwierigkeit.gd` |
| `reihenfolge` | leicht, normal, schwer | – | `regeln/schwierigkeit.gd` |

| Eintrag | leicht | normal | schwer |
|---|---|---|---|
| stufen | gegner_leben 0,8; gegner_schaden 0,8; ziel_sofort_gold ja | gegner_leben 1; gegner_schaden 1; ziel_sofort_gold nein | gegner_leben 1,2; gegner_schaden 1,2; ziel_sofort_gold nein |

## rueckenschild

- **Herkunft der Zahlen:** Chef 11.12., 08:22 (Build 318, Ausrüstung: Schild schwebt in der Luft, nicht direkt am Rücken): der Rückenschild rückt an Körper und Kleidung heran, bis er an der nächsten Stelle so weit (Meter, Ruhehaltung Stehen; heldfigur.gd anlegen_ruecken, Xanthippe) frei steht; negativ: er drückt so tief in Umhang und Stoff (bei 0,005 blieb er am Umhang über den Schulterblättern hängen; bei -0,02 im Bild nichts durchgestochen). rumpf_hoechstens (K1-041, Turmschild): auf dem Rücken ist ein Schild höchstens so viele Rumpflängen (Schulter bis Hüfte) hoch, höhere werden dort kleiner; Rund- und Drachenschild liegen an allen Körpern darunter (höchstens 1,56, Drachenschild an der Orkblütigen)
- **Gelesen von:** `skripte/heldfigur.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `luft` | -0,02 | – | `skripte/heldfigur.gd` |
| `rumpf_hoechstens` | 1,57 | – | `skripte/heldfigur.gd` |

## schild_block

- **Herkunft der Zahlen:** K1-041 (Bello 31.12.: der Turmschild lag in der Parade quer wie ein Brett): ein Schild, der mindestens hoch_ab mal so hoch wie breit ist, bleibt bei Block und Parade aufrecht mit der Fläche nach vorn (figur.gd _aufrecht_bild); Rundschild 0,94, Drachenschild 1,13, Turmschild 2,18. dreh_grad: so weit geht er höchstens mit der Drehung des Rumpfs mit; ein_s, aus_s: Sekunden in diese Haltung und zurück. Beim Ausweichen geht er mit dem Rumpf ganz mit und steht ausweichen_offen_grad weiter zur Schildseite (ohne geht das Schwert hindurch, gemessen), ausweichen_ein_s, ausweichen_aus_s: Sekunden dorthin und zurück
- **Gelesen von:** `kampf/figur.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `hoch_ab` | 1,5 | – | `kampf/figur.gd` |
| `dreh_grad` | 30 | – | `kampf/figur.gd`, `skripte/leute.gd` |
| `ein_s` | 0,12 | – | `kampf/figur.gd` |
| `aus_s` | 0,2 | – | `kampf/figur.gd` |
| `ausweichen_offen_grad` | 45 | – | `kampf/figur.gd` |
| `ausweichen_ein_s` | 0,05 | – | `kampf/figur.gd` |
| `ausweichen_aus_s` | 0,5 | – | `kampf/figur.gd` |

## gang_schulter

- **Herkunft der Zahlen:** Chef 02.01., 14:51 (Hohlbrust beim Gehen mit Schwert und Schild; K1-146): heldfigur.gd gang_schultern, Gehen und Rennen mit Waffe auf der Karte. anteil: so weit stehen die Schultern wie beim Gang ohne Waffe (1 ganz, 0 wie im Waffenpaket; ganz zurück streift bei Jägerkind und Wanderer der Umhang mit Schild den Körper); hand_mit: diesen Teil des Wegs der Schulter geht die Hand mit; hand_aus: so weit rückt sie nach außen, weg von Hüfte und Gürtel (Anteil der Armlänge); haende: Waffengang, in dem beide Hände die Waffe fassen: sie rücken stattdessen zusammen um [links, hoch, vor] im Brustrahmen (Anteil der Armlänge), damit der querende Unterarm vor dem Rumpf bleibt; arm_hoechstens: so weit ist der Arm höchstens gestreckt (Anteil seiner Länge), bei beiden Händen an der Waffe bleibt die Schulter sonst so weit vorn, wie der Arm braucht
- **Gelesen von:** `skripte/heldfigur.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `anteil` | 0,85 | – | `skripte/heldfigur.gd` |
| `hand_mit` | 0,3 | – | `skripte/heldfigur.gd` |
| `hand_aus` | 0,15 | – | `skripte/heldfigur.gd` |
| `arm_hoechstens` | 0,98 | – | `skripte/heldfigur.gd` |

| Eintrag | axt |
|---|---|
| haende | 0,25, 0,3, 0,15 |

## gang_volk

- **Herkunft der Zahlen:** Chef 10.12., 06:12 (Zwerg geht staksig): Fassungen des Gangs je Volk (heldfigur.gd gang_volk); wahl = gueltige Fassung, Vorgabe heute, bis der Chef waehlt. weit: der Oberschenkel schwingt so viel weiter (laengerer Schritt, weniger Schritte je Sekunde); tempo: Anteil am Tempo unterwegs (Gehen und Rennen)
- **Gelesen von:** `skripte/heldfigur.gd`

| Eintrag | wahl | heute | weit | gemach | beides |
|---|---|---|---|---|---|
| DWARF | gemach | – | weit 1,35 | tempo 0,8 | weit 1,2; tempo 0,88 |
| HALFLING | gemach | – |  | tempo 0,8 |  |

## zweihand_haltung

- **Herkunft der Zahlen:** K1-037, K1-038 (Chef 31.12., 13:29 „Die Waffen gehören im Gegenstandskatalog mit allen Werten“): so führt der Held jede Waffe, die im Gegenstandskatalog grip_l_lokal hat (kampf/zwei_stuetzhand.gd). ruhe, gehen_vor, rennen_vor, hiebe: Bewegungen; pol_*: Richtung des linken Ellbogens (vorn, links, oben); max_arm_anteil: so weit streckt sich der Arm höchstens; schluesselbein_max_grad, einziehen_reserve_m: Hilfe bei kurzen Armen; ik_schritte: Durchgänge der Stützhand
- **Gelesen von:** `kampf/zwei_stuetzhand.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `ruhe` | P2_IdleCombat | – | – |
| `gehen_vor` | Gehen_axt | – | `kampf/figur.gd` |
| `rennen_vor` | Rennen_axt | – | – |
| `hiebe` | Stab_vor, Stab_sprung | – | – |
| `pol_vorn` | -0,55 | – | `kampf/zwei_stuetzhand.gd` |
| `pol_links` | 0,6 | – | `kampf/zwei_stuetzhand.gd` |
| `pol_oben` | -0,55 | – | `kampf/zwei_stuetzhand.gd` |
| `max_arm_anteil` | 0,9 | – | `kampf/figur.gd`, `kampf/zwei_stuetzhand.gd`, +1 |
| `schluesselbein_max_grad` | 18 | – | `kampf/zwei_stuetzhand.gd` |
| `einziehen_reserve_m` | 0,04 | – | `kampf/zwei_stuetzhand.gd` |
| `ik_schritte` | 6 | – | `kampf/zwei_stuetzhand.gd` |

## sammeln_haltung

- **Herkunft der Zahlen:** Mainz 23.12. (Bello 21:50; Chef: beim Sammeln ist die Hand nicht am Ding; Messung tests/sammeln_hand_568.gd, Gemini korrektur/): je Volk und Bewegung (daten/sammeln.json) Schritte fuer heldfigur.gd beuge_daempfen (art kippen: fuss_kippen, knochen Fuss -> Spitze, der Fuss kippt im Knoechel, bis die Spitze nicht tiefer als min_m gegenueber dem ersten Bild liegt): die Drehung der Knochen weicht nur k-mal so weit vom ersten Bild ab, k so gross wie moeglich, bis messen (hand: tiefste Fingerspitze rechts ueber dem Boden; fuss: Fussspitzen gegenueber dem ersten Bild) nirgends unter min_m liegt. proben_je_s, teilungen: Messung und Suche von k. pruefung: Grenzen des Tests fuer alle zehn Koerper (Fuss: der Halbling tritt mit der Kaufbewegung 4,9 cm hinein, so bleibt er; hand_am_kraut_m: Greifmitte waagrecht vom Kraut im Moment hand_s, das Kraut ist 38 cm breit)
- **Gelesen von:** `skripte/heldfigur.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `proben_je_s` | 30 | – | `skripte/heldfigur.gd` |
| `teilungen` | 12 | – | `skripte/heldfigur.gd` |

| Eintrag | hand_ueber_boden_m | fuss_unter_stehen_m | hand_am_kraut_m |
|---|---|---|---|
| pruefung | 0 | 0,05 | 0,08 |

### sammeln_haltung.DWARF

Gelesen in: `skripte/heldfigur.gd`

## absicht_zusatz

- **Herkunft der Zahlen:** 870.6: Zusatzschaden einer Absicht als Anteil am Schaden des Gegners (alt Wuerfel der Absicht durch Schaden des Monsters: Grak 2W6 bzw. 1W6 zu 1W10+3, Spinne 2W6 zu 1W8+3, Spaeher 1W6 zu 1W6+2)
- **Gelesen von:** `regeln/mars.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `heavy` | 0,82 | – | `regeln/mars.gd` |
| `paw` | 0,3 | 1603 C (Sokrates 24.11., 00:07): Zusatz 0,3, Maß Ringannahme halb gut, Grenze 10 Punkte (tools/sim444/rechnung_1603_ergebnis.md) | `regeln/mars.gd` |
| `breakthrough` | 0,41 | – | `regeln/mars.gd` |
| `venom` | 0,93 | – | `regeln/mars.gd` |
| `aim` | 0,64 | – | `regeln/mars.gd` |

## fx

- **Herkunft der Zahlen:** 623.2 (623 E, 623.8 A Szene 2 Wolfskampf): je Anlass der Effekt im Kampf, Zuordnung LISTE-EFFEKTE.md; Pakete nur im Bau (godot.yml, Lizenz: nie ins Repo), fehlt eines, bleibt es wie bisher. art: teilchen (Szene des Pakets), spur (Trail3D-Stil, R3), geschoss (R2). Gedämpft (623.8 A): glanz = Faktor auf emission_energy, grau = Anteil Richtung ton (Helligkeit bleibt), hell = Faktor auf die Farbe, lichter false = Punktlichter weg (am Handy je Licht teuer), weg = Knoten weg; groesse in m je 1,8 m Körperhöhe
- **Gelesen von:** `kampf/treffer_fx.gd`

### fx.anlass

Gelesen in: `kampf/treffer_fx.gd`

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
| `herbeirufen` | herbeirufen | – | – |

### fx.waffengruppe

Gelesen in: `kampf/treffer_fx.gd`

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

Gelesen in: `kampf/treffer_fx.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `MISSILES` | arkan | – | – |
| `BOMB_SMOKE` | rauch | – | – |
| `FIREBALL` | feuerball | – | – |
| `FIRE_BOLT` | feuerbolzen | – | – |

### fx.zustand

Gelesen in: `kampf/treffer_fx.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `BURN` | brennend | – | – |
| `POISON` | vergiftet | – | – |
| `BLEED` | blutend | – | – |
| `STUN` | betaeubt | – | – |
| `SLOW` | verlangsamt | – | – |

### fx.monster

Gelesen in: `kampf/treffer_fx.gd`

#### fx.monster.wolf

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `sprung` | staubschlag | – | – |

#### fx.monster.dire_wolf

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `sprung` | staubschlag | – | – |

#### fx.monster.hobgoblin_captain

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `hieb` | axtspur | – | – |

### fx.effekte

Gelesen in: `kampf/treffer_fx.gd`

| Eintrag | art | pfad | farbe | energie | breite | shader | glanz | grau | ton | lichter | groesse | weg |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| klingenspur | spur | res://addons/reeboo_trails/presets/steel_slash.tres | 0,86, 0,84, 0,78, 0,85 | 0,9 | 1 | body_alpha 0,7; edge_width 0,06 |  |  |  |  |  |  |
| luftzug | spur | res://addons/reeboo_trails/presets/dash_wind.tres | 0,7, 0,7, 0,66, 0,3 | 0,35 | 0,5 |  |  |  |  |  |  |  |
| pfeilspur | spur | res://addons/reeboo_trails/presets/arrow_streak.tres | 0,8, 0,77, 0,7, 0,55 | 0,55 |  |  |  |  |  |  |  |  |
| kritisch | teilchen | res://addons/reeboo_vfx/effects/critical_hit.tscn |  |  |  |  | 0,3 | 0,55 | 0,85, 0,62, 0,3 | nein | 0,55 |  |
| parade | teilchen | res://addons/reeboo_vfx/effects/parry_block.tscn |  |  |  |  | 0,3 | 0,75 | 0,9, 0,74, 0,45 | nein | 0,25 | Flash, Ring, Arc, Shield |
| rauch | teilchen | res://addons/reeboo_vfx/effects/smoke_poof.tscn, res://addons/reeboo_vfx/pack3_effects/smoke_poof.tscn |  |  |  |  |  |  |  |  |  |  |
| brennend | teilchen | res://addons/reeboo_vfx/effects/burning.tscn |  |  |  |  |  |  |  |  |  |  |
| vergiftet | teilchen | res://addons/reeboo_vfx/status_effects/poisoned.tscn |  |  |  |  |  |  |  |  |  |  |
| blutend | teilchen | res://addons/reeboo_vfx/status_effects/bleeding.tscn |  |  |  |  |  |  |  |  |  |  |
| betaeubt | teilchen | res://addons/reeboo_vfx/status_effects/shocked.tscn |  |  |  |  |  |  |  |  |  |  |
| verlangsamt | teilchen | res://addons/reeboo_vfx/status_effects/chilled.tscn |  |  |  |  |  |  |  |  |  |  |

#### fx.effekte.blut

Gelesen in: `kampf/treffer_fx.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | 438a Teil 2 (zwei Prüfer zu Film 33: leuchtend rote Scheiben und Bänder an den Wölfen; Sokrates 13.12., 10:48: bekommt das Aussehen des Bisses, nur Gold, Feuer, Magie glänzen): Tropfen, matt, dunkel wie biss_blut; etwas heller und größer, weil die Tropfen mit dessen Werten am schwarzen Fell nicht zu sehen waren (Film 34, Bild 74 bis 84, 1262 bis 1272). Richard 14.12. (Sokrates 16:52 zu 322.9: Blut der Treffer wie das neue Bissblut): dieselben Werte wie biss_blut | – |
| `blut` | ja | – | `kampf/treffer_fx.gd` |
| `pfad` | res://addons/reeboo_vfx/pack3_effects/blood_hit.tscn | – | `kampf/treffer_fx.gd` |
| `glanz` | 0,3 | – | `kampf/treffer_fx.gd` |
| `grau` | 0,3 | – | `kampf/treffer_fx.gd` |
| `ton` | 0,5, 0,02, 0,03 | – | `kampf/treffer_fx.gd` |
| `hell` | 0,8 | – | `kampf/treffer_fx.gd` |
| `groesse` | 1 | – | `kampf/treffer_fx.gd` |
| `weg` | Splash, Mist, Blobs | – | `kampf/treffer_fx.gd` |

| Eintrag | Droplets |
|---|---|
| teile | anzahl 50; masse 0,08, 0,12; groesse 0,3, 1,9; tempo 1,5, 4,5; streuung_grad 70; fall 9,8; ballung 1; kugel_m 0,05 |

#### fx.effekte.biss_blut

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | 438a Teil 2 (zwei Prüfer zu Film 25, Sokrates 13.12., 00:00: Blut am Getroffenen, keine flachen Scheiben): Blut des Bisses ohne die flache Scheibe (Splash) und die runden Kleckse (Blobs); hängt am Gebissenen. Sokrates 13.12., 08:30 (Film 29: „flache, glatte rote Fläche … nicht wie Spritzer“; Tropfen und Spritzer, die kurz fliegen und fallen, mattes dunkles Rot): ohne die rote Wolke (Mist), die runden Kleckse blieben hellrot und flach (Probe 13.12.); teile = je Knoten des Effekts Zahl, Maße des Vierecks (m), Größe (von, bis), Tempo (m/s von, bis), Streuung, Fall (m/s²), Ballung (1 = alle zugleich), Kugel des Beginns (m). Richard 14.12. (Chef 16:07 zu 322.9: „ich nehme Schaden, aber Blut gibt es keins mehr“; gemessen tests/blut_sichtbar_3229.gd: 0 rote Bildpunkte um den Helden): Tropfen heller, größer, mehr, weiter matt (glanz) | – |
| `blut` | ja | – | `kampf/treffer_fx.gd` |
| `pfad` | res://addons/reeboo_vfx/pack3_effects/blood_hit.tscn | – | `kampf/treffer_fx.gd` |
| `glanz` | 0,3 | – | `kampf/treffer_fx.gd` |
| `grau` | 0,3 | – | `kampf/treffer_fx.gd` |
| `ton` | 0,5, 0,02, 0,03 | – | `kampf/treffer_fx.gd` |
| `hell` | 0,8 | – | `kampf/treffer_fx.gd` |
| `groesse` | 1 | – | `kampf/treffer_fx.gd` |
| `weg` | Splash, Mist, Blobs | – | `kampf/treffer_fx.gd` |

| Eintrag | Droplets |
|---|---|
| teile | anzahl 50; masse 0,08, 0,12; groesse 0,3, 1,9; tempo 1,5, 4,5; streuung_grad 70; fall 9,8; ballung 1; kugel_m 0,05 |

#### fx.effekte.parade_waffe

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | (10) Parade mit der Waffe ohne Schild, kleiner als am Schild (Chef 15.12., 18:18 „gerne mit kleinerem Blitz“) | – |
| `pfad` | res://addons/reeboo_vfx/effects/parry_block.tscn | – | `kampf/treffer_fx.gd` |
| `glanz` | 0,15 | – | `kampf/treffer_fx.gd` |
| `grau` | 0,75 | – | `kampf/treffer_fx.gd` |
| `ton` | 0,9, 0,74, 0,45 | – | `kampf/treffer_fx.gd` |
| `lichter` | nein | – | `kampf/treffer_fx.gd` |
| `weg` | Flash, Ring, Arc, Shield | – | `kampf/treffer_fx.gd` |
| `groesse` | 0,12 | – | `kampf/treffer_fx.gd` |

#### fx.effekte.funken

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | – | – |
| `pfad` | res://addons/reeboo_vfx/effects/parry_block.tscn | – | `kampf/treffer_fx.gd` |
| `glanz` | 0,3 | – | `kampf/treffer_fx.gd` |
| `grau` | 0,75 | – | `kampf/treffer_fx.gd` |
| `ton` | 0,9, 0,74, 0,45 | – | `kampf/treffer_fx.gd` |
| `lichter` | nein | – | `kampf/treffer_fx.gd` |
| `weg` | Flash, Ring, Arc, Shield, Clang, Glint | – | `kampf/treffer_fx.gd` |
| `groesse` | 0,12 | – | `kampf/treffer_fx.gd` |
| `mitte_y` | 1,2 | – | `kampf/treffer_fx.gd` |

- **funken:** 438a Streifer (11.12.): nur Sparks und Metal der Parade; mit Clang und Glint leuchtete der Effekt golden über die Szene (Film 11, Bild 750)

#### fx.effekte.goldspur

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | spur | Ignaz 16.12. (Vorauswahl 7, Chef 06:44): Spur epischer und göttlicher Waffen, Gold darf glänzen; Farbe gedämpft wie die Stahlspur | – |
| `pfad` | res://addons/reeboo_trails/presets/holy_edge.tres | – | `kampf/treffer_fx.gd` |
| `farbe` | 0,85, 0,66, 0,3, 0,8 | – | `kampf/treffer_fx.gd` |
| `energie` | 0,9 | – | `kampf/treffer_fx.gd` |
| `breite` | 1 | – | `kampf/treffer_fx.gd` |

| Eintrag | body_alpha | edge_width |
|---|---|---|
| shader | 0,7 | 0,06 |

#### fx.effekte.axtspur

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | spur | K1-024 (Chef 31.12., 18:09, 454514446): matter, stahlgrauer Schweif für die Äxte des Helden und Graks Axt; der Staub bleibt | – |
| `pfad` | res://addons/reeboo_trails/presets/steel_slash.tres | – | `kampf/treffer_fx.gd` |
| `farbe` | 0,58, 0,61, 0,65, 0,85 | – | `kampf/treffer_fx.gd` |
| `energie` | 0,65 | – | `kampf/treffer_fx.gd` |
| `breite` | 1 | – | `kampf/treffer_fx.gd` |

| Eintrag | body_alpha | edge_width |
|---|---|---|
| shader | 0,7 | 0,06 |

#### fx.effekte.stich

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | Ignaz 16.12. (Vorauswahl 25, Chef 06:44): nur beim Stich aus dem Hinterhalt | – |
| `pfad` | res://addons/reeboo_combat/effects/impacts/hit_stab.tscn | – | `kampf/treffer_fx.gd` |
| `lichter` | nein | – | `kampf/treffer_fx.gd` |
| `groesse` | 0,5 | – | `kampf/treffer_fx.gd` |

| Eintrag | staerke |
|---|---|
| kampf | 0,8 |

#### fx.effekte.feuerball

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | geschoss | Ignaz 15.12. (Vorauswahl 51): Glutkugel fliegt als Feuerball, Feuer darf glänzen | – |
| `pfad` | res://addons/reeboo_combat/effects/projectiles/projectile_fireball.tscn | – | `kampf/treffer_fx.gd` |
| `lichter` | nein | – | `kampf/treffer_fx.gd` |
| `groesse` | 0,6 | – | `kampf/treffer_fx.gd` |

| Eintrag | staerke |
|---|---|
| kampf | 0,8 |

#### fx.effekte.feuerbolzen

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | geschoss | Ignaz 15.12. (Vorauswahl 41): Funkenpfeil fliegt als Feuerbolzen; K1-137 (Chef 01.01., 20:34): in der Größe und Stärke des Pakets, mit dessen Licht | – |
| `pfad` | res://addons/reeboo_combat/effects/projectiles/projectile_fire_bolt.tscn | – | `kampf/treffer_fx.gd` |
| `lichter` | ja | – | `kampf/treffer_fx.gd` |
| `groesse` | 1 | – | `kampf/treffer_fx.gd` |

#### fx.effekte.parade_funken

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | Ignaz 15.12. (Chef 14:10 Vorauswahl 22): Funkenschauer Klinge auf Klinge, Combat Mega R1; Abwechslung zur Parade (fx.alternativen) | – |
| `pfad` | res://addons/reeboo_combat/effects/impacts/hit_parry_sparks.tscn | – | `kampf/treffer_fx.gd` |
| `lichter` | nein | – | `kampf/treffer_fx.gd` |
| `groesse` | 0,5 | – | `kampf/treffer_fx.gd` |

| Eintrag | staerke |
|---|---|
| kampf | 0,8 |

#### fx.effekte.klirren

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | Ignaz 15.12. (Vorauswahl 21): Rüstung klirrt, Abwechslung zum Streifer-Funken | – |
| `pfad` | res://addons/reeboo_combat/effects/impacts/hit_armor_clang.tscn | – | `kampf/treffer_fx.gd` |
| `lichter` | nein | – | `kampf/treffer_fx.gd` |
| `groesse` | 0,5 | – | `kampf/treffer_fx.gd` |
| `mitte_y` | 1,2 | – | `kampf/treffer_fx.gd` |

| Eintrag | staerke |
|---|---|
| kampf | 0,7 |

#### fx.effekte.krit_funken

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | Ignaz 15.12. (Vorauswahl 31): Funkenfächer in Gold, Abwechslung zum Goldstern | – |
| `pfad` | res://addons/reeboo_combat/effects/impacts/hit_critical.tscn | – | `kampf/treffer_fx.gd` |
| `lichter` | nein | – | `kampf/treffer_fx.gd` |
| `groesse` | 0,5 | – | `kampf/treffer_fx.gd` |

| Eintrag | farben | staerke |
|---|---|---|
| kampf | (1, 0,86, 0,55), (0,85, 0,62, 0,3), (0,4, 0,2, 0,08) | 0,8 |

#### fx.effekte.wuchtschlag

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | Ignaz 15.12. (Vorauswahl 26): Keule, Hammer; Abwechslung zum Staubschlag | – |
| `pfad` | res://addons/reeboo_combat/effects/impacts/hit_heavy_smash.tscn | – | `kampf/treffer_fx.gd` |
| `lichter` | nein | – | `kampf/treffer_fx.gd` |
| `groesse` | 0,45 | – | `kampf/treffer_fx.gd` |

| Eintrag | staerke |
|---|---|
| kampf | 0,6 |

#### fx.effekte.staubschlag

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | – | – |
| `pfad` | res://addons/reeboo_vfx/effects/dust_impact.tscn | – | `kampf/treffer_fx.gd` |
| `glanz` | 0,55 | – | `kampf/treffer_fx.gd` |
| `grau` | 0,5 | – | `kampf/treffer_fx.gd` |
| `ton` | 0,42, 0,37, 0,3 | – | `kampf/treffer_fx.gd` |
| `hell` | 1 | – | `kampf/treffer_fx.gd` |
| `lichter` | nein | – | `kampf/treffer_fx.gd` |
| `weg` | Flash, Ring, Wave, Specks | – | `kampf/treffer_fx.gd` |
| `groesse` | 0,3 | – | `kampf/treffer_fx.gd` |

| Eintrag | alpha_scale | softness | erosion_edge | puff_shading | Roll | Plume |
|---|---|---|---|---|---|---|
| schader | 1 | 0,85 | 0,25 | 0,4 |  |  |
| teile |  |  |  |  | anzahl 22; groesse 0,5, 0,9 | groesse 0,7, 1,1 |

#### fx.effekte.arkan

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | geschoss | K1-139 (Chef 01.01., 17:37: statt der lila Blase „so dieses goldene, rötliche, funkelnde“; 19:27: „Farblich ging es mir darum“): das Paket bleibt in Form, Größe, Bewegung und Dauer, nur die Farben sind Gold, Glutorange und Dunkelrot wie bei Glutstrahlen und Flammenfächer. farben = Kern, Mitte, Rand; teile nennt Ausnahmen je „Szene/Knoten“; rauchspur ist das einzige neue Teil | – |
| `pfad` | res://addons/reeboo_projectiles/elements/arcane/arcane_projectile.tscn | – | `kampf/treffer_fx.gd` |
| `farben` | (1, 0,72, 0,3), (1, 0,42, 0,08), (0,7, 0,12, 0,03) | – | `kampf/treffer_fx.gd` |

| Eintrag | ArcaneProjectile/Halo | ArcaneProjectile/Wake | ArcaneImpact/Shell | ArcaneImpact/Ring | vorlage | schader_pfad | breite_m | dauer_s | punkte | rang | breite_verlauf | stellen | farben | schader |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| teile | farben (1, 0,38, 0,07), (1, 0,38, 0,07), (1, 0,38, 0,07) | farben (1, 0,25, 0,04), (0,8, 0,12, 0,02), (0,5, 0,04, 0,02) | farben (1, 0,62, 0,2), (0,95, 0,24, 0,04), (0,7, 0,12, 0,03) | farben (1, 0,45, 0,1), (0,85, 0,13, 0,03), (0,7, 0,12, 0,03) |  |  |  |  |  |  |  |  |  |  |
| rauchspur |  |  |  |  | Wake | res://addons/reeboo_projectiles/shaders/sp_trail_mix.gdshader | 0,55 | 0,9 | 120 | -1 | 0,3, 0,6, 0,85, 1 | 0, 0,04, 0,45, 1 | (0,3, 0,14, 0,06, 0), (0,2, 0,13, 0,09, 0,85), (0,18, 0,15, 0,13, 0,58), (0,16, 0,14, 0,13, 0) | style 3; emission_energy 1; breakup 0,7; noise_along 4; scroll_speed 0,25 |

#### fx.effekte.herbeirufen

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | teilchen | K1-149 (Chef 02.01., 454514526 zur Tafel Runde 2): Beschwörungskreis für alle gerufenen Zweibeiner (Figur.ZWEI, keine Tiere), gedämpft auf das warme Bernstein der Glutstrahlen, ohne Punktlichter (Höhle bleibt dunkel); zeige_ms = wann der Gerufene im Kreis sichtbar wird, dauer_ms = wann der Effekt ausläuft und freigegeben wird | – |
| `pfad` | res://addons/reeboo_vfx/pack3_effects/summon_circle.tscn | – | `kampf/treffer_fx.gd` |
| `lichter` | nein | – | `kampf/treffer_fx.gd` |
| `weg` | Flash, Shock, Pillar | – | `kampf/treffer_fx.gd` |
| `grau` | 1 | – | `kampf/treffer_fx.gd` |
| `ton` | 1, 0,88, 0,62 | – | `kampf/treffer_fx.gd` |
| `hell` | 0,85 | – | `kampf/treffer_fx.gd` |
| `glanz` | 0,38 | – | `kampf/treffer_fx.gd` |
| `groesse` | 0,68 | – | `kampf/treffer_fx.gd` |
| `zeige_ms` | 2000 | – | – |
| `dauer_ms` | 3600 | – | `kampf/treffer_fx.gd` |

| Eintrag | Smoke |
|---|---|
| teile | anzahl 20; groesse 0,9, 1,4 |

### fx.waffe

Gelesen in: `kampf/treffer_fx.gd`

| Eintrag | hieb |
|---|---|
| handaxe | axtspur |
| battleaxe | axtspur |
| greataxe | axtspur |

### fx.spur_selten

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `EPIC` | goldspur | Ignaz 16.12.: Spur der Waffe nach Seltenheit (kampfort.gd _fx_szene2); sonst die der Waffengruppe | – |
| `DIVINE` | goldspur | – | – |

### fx.alternativen

Gelesen in: `kampf/treffer_fx.gd`

| Eintrag | mit | anteil |
|---|---|---|
| kritisch | krit_funken | 0,5 |
| parade | parade_funken | 0,5 |
| parade_waffe | parade_funken | 0,5 |
| funken | klirren | 0,5 |
| Stumpfe Waffen/treffer | wuchtschlag | 0,5 |

## pfeile

- **Herkunft der Zahlen:** K1-120 (Chef 30.12., 18:02 bis 18:57: Pfeile werden gezählt, fünf Arten, die Hälfte der normalen kommt zurück). Alle Zahlen VORLÄUFIG, Chef-Abnahme offen; Vorschlag und Rechnung vom 31.12. Preise im Gegenstandskatalog (Preis des Bündels)
- **Gelesen von:** `regeln/pfeile.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `hoechstens` | 50 | – | `regeln/pfeile.gd` |
| `zurueck_anteil` | 0,5 | – | `regeln/pfeile.gd` |
| `ersatz` | arrow_wood, arrow_whittled, arrow_steel, arrow_fire, arrow_poison | ist die gewählte Art verschossen, nimmt der Held die nächste aus dieser Folge | `regeln/pfeile.gd` |

### pfeile.alter_stand

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arrow_wood` | 20 | – | – |

### pfeile.schnitzen

Gelesen in: `regeln/pfeile.gd`

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `art` | arrow_whittled | – | – |
| `minuten` | 120 | – | – |
| `grund` | 5 | – | `regeln/pfeile.gd` |
| `jagd_je` | 10 | – | `regeln/pfeile.gd` |
| `hoechstens` | 10 | – | `regeln/pfeile.gd` |

### pfeile.probekampf

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arrow_wood` | 14 | – | – |
| `arrow_steel` | 6 | – | – |
| `arrow_fire` | 5 | – | – |
| `bolt_wood` | 14 | – | – |
| `bolt_steel` | 6 | – | – |
| `bolt_fire` | 5 | – | – |

### pfeile.start

| Eintrag | arrow_wood |
|---|---|
| Jägerkind | 20 |

### pfeile.beute

Gelesen in: `regeln/pfeile.gd`

#### pfeile.beute.goblin_archer

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `arrow_wood` | 0,5, 3 | – | – |

#### pfeile.beute.goblin

| Wert | heute | Formel, Erläuterung | wirkt in |
|---|---|---|---|
| `bolt_wood` | 0,5, 3 | – | – |

### pfeile.arten

Gelesen in: `regeln/pfeile.gd`

| Eintrag | gruppe | schaden | ruestung | zurueck | buendel | zustand | runden | wie |
|---|---|---|---|---|---|---|---|---|
| arrow_whittled | Bogen | 0,8 | 1 | ja |  |  |  |  |
| arrow_wood | Bogen | 1 | 1 | ja | 20 |  |  |  |
| arrow_steel | Bogen | 1,15 | 0,5 | ja | 10 |  |  |  |
| arrow_poison | Bogen | 1 | 1 | nein | 5 | POISON | 3 |  |
| arrow_fire | Bogen | 1 | 1 | nein | 5 | BURN | 2 |  |
| bolt_whittled | Armbrust |  |  |  |  |  |  | arrow_whittled |
| bolt_wood | Armbrust |  |  |  |  |  |  | arrow_wood |
| bolt_steel | Armbrust |  |  |  |  |  |  | arrow_steel |
| bolt_poison | Armbrust |  |  |  |  |  |  | arrow_poison |
| bolt_fire | Armbrust |  |  |  |  |  |  | arrow_fire |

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
| Tiefwaldspinne | Instinkt | fern, nah |  | 5 | 56 | 2 | 8 | 28 | 27 | 45 | nah | Tiefer Wald | feuer 1,5; gift 0,5 |  |  |  |  |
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
| `stufe` | 6 | – | `regeln/brs.gd`, Sim. |
| `leben` | 60 | 870c 1 A (Vorentscheid Sokrates 10.11.): 75 -> 60, Wachsoldat Stufe 6 ohne Ring etwa 85 % im echten Kampf (ruft hoechstens einen Goblin) | `regeln/brs.gd`, Sim. |
| `ruestung` | 2 | – | Sim. |
| `schaden` | 7 | – | `regeln/brs.gd`, Sim. |
| `angriff` | 25 | – | `regeln/brs.gd`, Sim. |
| `abwehr` | 38 | – | Sim. |
| `wachsamkeit` | 90 | – | – |
| `art` | nah | – | `regeln/brs.gd`, Sim. |
| `gebiet` | Höhle | – | `regeln/brs.gd` |
| `boss` | ja | – | `regeln/brs.gd`, Sim. |

## kennungen

- **Regel** (`DESIGN-BRS.md` „12. Namen“): Stirge, Ockergallerte, Grottenschrat (Krogg), Hobgoblin (Grak) – Riesenegel, Säureschnecke, Bärenschrat, Goblin-Hauptmann (Zwischennamen Blutflügler, Ockerschleim entfallen; 348.12c A, 1473 [1473.namen])
- **Herkunft der Zahlen:** 870.3 (649a Schritt 1): Kennung im Spiel -> Art (Zeile in 'monster'), Anzeigename (DESIGN-BRS.md 12, STORY-BRS-OBERFLAECHE.md [870.15.namen.monster]), Gruppe; interne Kennungen bleiben. Modell und Bewegung: Figurenkatalog 649.2. 1385 (649b A Build 1): die übrigen Felder spiegeln Listen im Code (kartengruppe, jaeger, lauerer, ruhe, sitz: streuner.gd GRUPPE, JAEGER, LAUERER, RUHE_KARTE, SITZ_KARTE; vierbeiner, felle, kopf, schatten, groesse_modell: figur.gd VIERBEINER, ERSATZ_FELLE, ERSATZ_KOPF, ERSATZ_SCHATTEN, ART_GROESSE; groesse_kampfort: kampfort.gd ART_SIZE); der Code liest sie noch nicht (Build 2), tools/figurenpruefung.py hält beide gleich
- **Gelesen von:** `regeln/brs.gd`, `regeln/tabellen.gd`, `skripte/testmodus.gd`

| Eintrag | art | de | en | gruppe | kartengruppe | ruhe | vierbeiner | felle | kopf | schatten | groesse_modell | groesse_kampfort | jaeger | sitz | lauerer | spinnentier | netz | platz_frei_nachbarn |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| giant_rat | Riesenratte | Riesenratte | Giant Rat | Tier | RATTE | Lefzen | ja | braun, grau, schwarz | 0,4 | 0,3, 0,85, -0,08 | 2 | 0,7576 |  |  |  |  |  |  |
| kobold | Kobold | Kobold | Kobold | Kobold | KOBOLDS |  |  |  |  |  |  |  | ja |  |  |  |  |  |
| stirge | Riesenegel | Riesenegel | Giant Leech | Tier | LEECHES | Umsehen | ja |  |  |  |  |  |  |  |  |  |  |  |
| wolf | Wolf | Wolf | Wolf | Tier | RUDEL | Lefzen, UmsehenL, UmsehenR, Scharren, Hecheln, Knurren | ja |  |  |  |  |  | ja | HockeUmsehenL, HockeUmsehenR, HockeHecheln, HockeKnurren |  |  |  |  |
| boar | Wildschwein | Wildschwein | Boar | Tier | BOARS | Fressen | ja | dunkel, grau, rost |  |  |  | 1,0526 | ja |  |  |  |  |  |
| giant_centipede | Riesen-Hundertfüßer | Riesen-Hundertfüßer | Giant Centipede | Tier | CENTIPEDES |  | ja |  |  |  |  |  |  |  |  |  |  |  |
| goblin | Goblin | Goblin | Goblin | Goblin | GOBLINS |  |  |  |  |  |  |  | ja |  |  |  |  |  |
| goblin_archer | Goblin-Späher | Goblin-Späher | Goblin Scout | Goblin | SCOUTS |  |  |  |  |  |  |  | ja |  |  |  |  |  |
| skeleton | Skelett | Skelett | Skeleton | Untoter | SKELETT |  |  |  |  |  |  |  | ja |  |  |  |  |  |
| zombie | Wiedergänger | Wiedergänger | Revenant | Untoter | WIEDERGAENGER | Lauern |  |  |  |  |  |  | ja |  |  |  |  |  |
| giant_bat | Riesenfledermaus | Riesenfledermaus | Giant Bat | Tier | FLEDERMAUS | Lefzen | ja | braun, schwarz, grau | 0,98 | 0,9, 0,5, -0,04 |  | 0,7576 |  |  | ja |  |  |  |
| goblin_shaman | Goblin-Schamane | Goblin-Schamane | Goblin Shaman | Goblin | SHAMANS |  |  |  |  |  |  |  | ja |  |  |  |  |  |
| giant_spider | Riesenspinne | Riesenspinne | Giant Spider | Tier | SPINNE | Lefzen |  |  |  |  |  |  |  |  | ja | ja | ja |  |
| great_spider | Tiefwaldspinne | Tiefwaldspinne | Deepwood Spider | Tier | SPINNE2 | Lefzen |  |  |  |  |  |  |  |  | ja | ja | ja | ja |
| ghoul | Grabhund | Grabhund | Grave Hound | Untoter | GRABHUND | Lefzen, Umsehen |  |  |  |  |  |  | ja |  |  |  |  |  |
| ochre_jelly | Säureschnecke | Säureschnecke | Acid Slug | Tier | SLUGS | Umsehen | ja |  |  |  |  |  |  |  | ja |  |  |  |
| bugbear | Krogg | Krogg der Grobian | Krogg the Brute | Bärenschrat | KROGG |  |  |  |  |  |  |  |  |  |  |  |  |  |
| dire_wolf | Grimmzahn | Grimmzahn, der Leitwolf | Grimfang, the Pack Leader | Tier | GRIMM | Lefzen, UmsehenL, UmsehenR, Scharren, Hecheln, Knurren |  |  |  |  | 1,75 |  |  | HockeUmsehenL, HockeUmsehenR, HockeHecheln, HockeKnurren |  |  |  |  |
| hobgoblin_captain | Grak | Hauptmann Grak | Captain Grak | Goblin-Hauptmann | GRAK |  |  |  |  |  |  |  |  |  |  |  |  |  |

## monsterregeln

- **Herkunft der Zahlen:** 870.6 (LISTE-UMZUG-BRS.md 3: tabellen.json geloescht): was das Spiel je Kennung ausser den Werten (monster) braucht: Sonderregel im Kampf (MARS), Schadensart des Angriffs (Schnitt blutet, Wucht betaeubt bei kritisch), Gift im Verhaeltnis zum ueblichen (alt 1W4 gegen 1W6), immun gegen Zustaende, Gold nur, wo 'wirtschaft' 'beute' keins nennt (Bosse; Wurf gleichverteilt min bis max), Beute als Kennung der Dinge mit Chance (alt Monsters.kt; Spinnseide 870.6, A). Tierteile bleiben Beute, bis es Zerlegen im Spiel gibt; 'einzelstueck' [[Kennung, Chance]]: Einzelstueck dieser Gegnerart als Beute (633, alt Monsters.kt loot; beute.gd kampfbeute)
- **Gelesen von:** `regeln/tabellen.gd`

| Eintrag | sonder | typ | gift | immun |
|---|---|---|---|---|
| wolf | KNOCKDOWN | stich |  |  |
| hobgoblin_captain | NONE | schnitt |  |  |
| goblin | NONE | schnitt |  |  |
| goblin_archer | NONE | stich |  |  |
| giant_spider | POISON | stich | 1 |  |
| great_spider | POISON | stich | 1 |  |
| dire_wolf | KNOCKDOWN | stich |  |  |
| giant_rat | NONE | stich |  |  |
| giant_bat | EVASIVE | stich |  |  |
| kobold | NONE | stich |  |  |
| goblin_shaman | SHAMAN | wucht |  |  |
| boar | NONE | schnitt |  |  |
| giant_centipede | POISON | stich | 0,71 |  |
| bugbear | SURPRISE_ATTACK | stich |  |  |
| stirge | BLOOD_DRAIN | stich |  |  |
| ochre_jelly | ACID | wucht |  | BLEED, STUN, BLIND |
| skeleton | NONE | stich |  | POISON, BLEED |
| zombie | UNDEAD_FORTITUDE | wucht |  | POISON, BLEED |
| ghoul | PARALYZE | schnitt |  | POISON |

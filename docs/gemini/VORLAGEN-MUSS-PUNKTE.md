# Entscheidungsvorlagen & Bestandsprüfung: Muss-Punkte (9), (7b)–(7d), (8)

**Stand:** 21.12.2026, 17:42 (Berliner Zeit) · **Prüfbasis:** `origin/main` (`1675e0997c`), Abschnitt „Abschluss Kampf auf der Ebene fertig“ in `docs/PROJEKTPLAN.md` · **Erstellt von:** Gemini (rein lesend & rechnend, kein Spielcode, kein Prototyp)

---

## 1. (9) Treffer am Körper mit Treffertest, der `main` sperrt

### Erledigt
- **Regel auf `main`:** „Treffer am Körper, Fehlangriff an Schild oder Waffe“ (Chef 11.12., 08:26/08:28/08:30) inkl. Biss-Nachtrag (12.12., 22:50) steht vollständig in `docs/regeln/2188-regelseite.md:31`.
- **Test im Kerntest und sperrend:** `treffer_koerper_438a` steht in `godot/tests/logik.txt` (läuft im Job `kerntest-main` nach jedem Merge auf `main`, `.github/workflows/godot.yml:61-75`) sowie als eigener sperrender Schritt im vollen Lauf (`.github/workflows/godot.yml:1061`, `# … sperrt`). Er steht **nicht** in `tools/godot/meldend.txt:1-15`. Bei `fehl > 0` oder `not ungemessen.is_empty()` beendet er mit `quit(1)` (`godot/tests/treffer_koerper_438a.gd:142`).
- **Wildschwein wird gemessen:** `Wildschwein` hat in `tools/sim444/werte.json:398` die Angriffsform `Hauer` samt `spitze`-Kapseln (`godot/tests/mass_2188.gd` kennt `Hauer` in `FORM_ANGRIFFE`). Zudem sperrt `treffer_koerper_438a.gd:133-135` jede Paarung ohne gemessenen Treffer (`NICHT GEMESSEN`); nur Arten ohne Nahangriff (`Goblin-Späher`) werden ausgenommen (`Z. 130-132`).
- **Abgenommene Fixes auf `main` (`docs/PROJEKTPLAN.md:70`):** Herantreten im Schlag (Oldenburg `2fdf65b`), Tier-Ziele aus Netz (152/160), kein Wurf ohne reichenden Hieb (169 B), `Dolch_oben` (170), `Stab_vor` + `Stab_sprung` gekürzt (Paderborn `fae7bfae`, Build 331.1/.2 ✓), Langschwert `Dolch_oben` + echte Klingendicke (Neuss `e4e336e4`, 👍 17.12., 22:07).

### Offen
- **Held und Söldner als Angreifer nicht im sperrenden Test:** `treffer_koerper_438a.gd:36-37` überspringt ausdrücklich `if art.begins_with("held:"): continue` (obwohl Chef 16.12., 11:44 „137, ja“ entschied, dass Held/Söldner als Angreifer zu (9) gehören, `PROJEKTPLAN.md:70`). Heldenwaffen außer Langschwert, Dolch, Kurzbogen, Stab haben noch keine Form (`PROJEKTPLAN.md:70`).
- **Fehlschlag-Teil meldet nur (Chefwort 11.12., 12:06):** `treffer_koerper_438a.gd:139-141` bricht bei Fehlschlag-Fehlern (`d_fehl`, zuletzt 177/1224) bewusst nicht ab (`quit` prüft nur `fehl` und `ungemessen`), bis die Ebene das Ausweichen rechnet.
- **Restlücken laut Plan (`PROJEKTPLAN.md:70`):** 2 alte Lagen, in die der Gegner tritt (`Langschwert/Hundertfüßer 30°`, `Dolch/Grimmzahn 0°`); Handaxt/Krummsäbel behalten Kastendicke; `Dolch_oben` mit Langschwert rechnerisch 0,16 m unter Boden; Bild = Ebene (`wolf_mess_438`) steht noch in `tools/godot/meldend.txt:13`.
- **Kein neues Chef-Abnahmewort nach Neuss-Film-Rüge (17.12., 20:24):** Der Gesamt-Haken (9) wurde nach der Rüge nicht neu abgenommen (`PROJEKTPLAN.md:70`).

**Kann der Chef den Haken (9) setzen?** **Nein** – zwar sperrt `treffer_koerper_438a` im Kerntest/CI, misst das Wildschwein und die Regel steht auf `main`, aber `treffer_koerper_438a.gd:36-37` prüft gegen Chef-Entscheid 137 (16.12.) weiterhin **keinen** Held/Söldner als Angreifer (und die Gesamt-Abnahme nach der Film-Rüge 17.12. fehlt).

---

## 2. (7b) Armbrust für Held und Söldner

### Bestand
- **Plan (`docs/PROJEKTPLAN.md:65`):** Aus (7) herausgenommen (Sokrates 15.12., 15:13), **kein Chefwort**, kein Auftrag, kein Thread.
- **Gebaut (`godot/kampf/schuss_held.gd:1-98`, `godot/regeln/schuss_held.json:4-12`):** Held und Söldner spielen ausschließlich die gekaufte Bogen-Animation `Schuss_ganz` (aus *Bow & Arrow*). `godot/kampf/figur.gd:4001-4009` (`origin/main`) schließt Armbrüste explizit aus (`if … String(w.id).contains("crossbow"): return`, Z. `4009`); die Armbrust fällt dadurch auf die alte Aushol-Bewegung zurück.
- **3D-Modell & Daten (berichtigt 21.12., 17:55):** **Ein fertiges Eigenbau-3D-Modell der Armbrust ist vorhanden** (`C:\Bornim\probe_umhang\paeckchen\waffen4\waffen_armbrust.glb` v2 mit 512×512 UV-Atlas + `docs/gemini/waffen/modelle/waffen_armbrust.glb` v1, Marker `Grip_L`/`Grip_R`/`Tip`, siehe `docs/gemini/BESTAND-EIGENBAU.md`), ist aber **noch nicht ins Spiel eingebaut** (`godot/kampf/figur.gd:693-698` auf `origin/main` erwartet `res://kampf/daten/light_crossbow.bin`). *(Code-Fund auf `origin/main`: `figur.gd:702-704` `_waffenhand()` prüft `contains("bow")`, wodurch `light_crossbow` fälschlich in die linke Hand statt rechts/beidhändig käme.)* Katalog (`tools/gegenstaende/gegenstaende.json:2017, 2751`): `light_crossbow`, `crossbow_nightwatch`. Regeln (`tools/sim444/werte.json:195, 237, 331, 810`): Schaden `8` fest (`grundwert: null`), `Durchschlag` ab 25, Schussweite `18 m`, Geschoss `pfeilspur`.
- **Was wirklich fehlt:** (1) Einbau des vorhandenen Modells (`waffen_armbrust.glb` → `light_crossbow.bin`) + Fix `_waffenhand()` (`figur.gd:702-704`); (2) eigene Armbrust-Schussbewegung (Anlegen/Abdrücken statt Bogen-`Schuss_ganz`) + Aufhebung des Ausschlusses in `figur.gd:4009` (optional Bolzen statt Pfeil); (3) Regelentscheid zu Frage 155 (`PROJEKTPLAN.md:66`, Nachladen +1 Kerbe, fester Schaden, kleiner Treffervorteil).

### Entscheidungsvorlage an den Chef (Ja / Nein)
1. Soll die Armbrust für Held und Söldner noch **vor** „Kapitel 1 fertig“ (als Muss-Punkt 7b) eingebaut werden, statt sie auf Kapitel 2 zu verschieben? **(Ja / Nein)**
2. Falls Ja: Soll zum vorhandenen Eigenbau-Modell `waffen_armbrust.glb` auch eine eigene Armbrust-Schuss-Animation (Anlegen/Schuss statt Bogen-Ausholen) gebaut werden? **(Ja / Nein)**
3. Soll die Armbrust regeltechnisch wie in Frage 155 umgesetzt werden (höherer fester Schaden, +5 Treffervorteil, Nachladen +1 Kerbe bis hoher Fertigkeit)? **(Ja / Nein)**

**Rat (1 Satz):** Da das 3D-Modell `waffen_armbrust.glb` bereits fertig vorliegt, aber noch eigene Schuss-Animation und Regelentscheid (Frage 155) fehlen, (7b) nur dann vor Kapitel 1 einbauen, wenn Frage 155 direkt mit (7c) mitgezogen wird – sonst sauber nach Kapitel 1.

---

## 3. (7c) Gegenschlag mit Fernwaffe & Regelrechnung Entfernung

### Wie das Spiel heute rechnet
- **Grundformel (`godot/regeln/brs.gd:84-87`, `tools/sim444/werte.json:83-86`):**
  `Chance = clamp(70 + (Fertigkeit − Abwehr) × 0,5 + Bonus, 5, 95) %`
- **Fernkampf-Bonus (`godot/regeln/kerbe.gd:1530-1531`, `werte.json:100`):** `+ Wahrnehmung × 1` (für alle Waffen mit `art == "fern"`).
- **Größe & Deckung (`godot/regeln/ebene.gd:2153-2191`, `kerbe.gd:1544-1551, 1586-1587`):** sichtbare Fläche (`_groesse_in`) + Deckung (`_deckung_in`; volle Deckung = `0 %`).
- **Heute NICHT gerechnet:**
  1. **Entfernung** fehlt sowohl in `kerbe.gd:1519-1539` (`treff_bonus`) als auch in `ebene.gd:2153-2166` (`treffer_lage`). Ein Schuss auf 18 m trifft genau so gut wie auf 3 m.
  2. **Nahkampf-Ungunst (`fern_nah_ungunst = -25`, `werte.json:306`):** `Arena.ungunst()` (`godot/regeln/arena.gd:388-394`) existiert, wird aber außerhalb von Tests nirgends aufgerufen (`docs/regeln/2188-regelseite.md:77`).
- **Gegenschlag/Wachschuss (`kerbe.gd:1734-1759, 1784-1807`):** Code trennt noch `GEGENSCHLAG` (Nahkampf) und `WACHSCHUSS` (Fernkampf); `_gegner_stueck` löst `WACHSCHUSS` in jedem Wegstück innerhalb `18 m` aus, solange Kerben da sind.

### Vorschlag mit Zahlen (Vorlage für den Chef, kein Beschluss)
- **Entfernungsstufen** in Dritteln der Waffenschussweite (beide aktuell `18 m`, `werte.json:331`; Namen „kurz / mittel / weit“ nach Chef 16.12., 13:42 zu 145; Abzüge nach Nürnberg-Vorschlag `PROJEKTPLAN.md:66`):
  - **Bedrängt (Gegner nah, `arena.gd:388`):** **−25** (ersetzt „kurz“ im Handgemenge)
  - **kurz (`≤ 6 m`):** **0** · **mittel (`> 6–12 m`):** **−10** · **weit (`> 12–18 m`):** **−20**
  - **Armbrust-Zielvorteil** (Vorschlag aus Frage 155, Chef 16.12., 14:21): **+5** auf alle Entfernungen (Ausgleich: Nachladen +1 Kerbe).

**Beispiel-Trefferchancen (%)** *(ohne Deckung/Größe, gegen Ziel mit Abwehr 10 wie Goblin/Wolf, Wahrnehmung 5 → +5, mit heutigem Faktor `0,5` je Fertigkeitspunkt)*:

| Schütze (Fert / Wahrn) | Waffe | Bedrängt (nah, −25) | Kurz (≤ 6 m, 0) | Mittel (6–12 m, −10) | Weit (12–18 m, −20) |
|---|---|---:|---:|---:|---:|
| **Anfänger** (10 / 5) | Bogen | 50 % | 75 % | 65 % | 55 % |
| **Anfänger** (10 / 5) | Armbrust (+5) | 55 % | 80 % | 70 % | 60 % |
| **Geselle** (30 / 5) | Bogen | 60 % | 85 % | 75 % | 65 % |
| **Geselle** (30 / 5) | Armbrust (+5) | 65 % | 90 % | 80 % | 70 % |
| **Meister** (50 / 6) | Bogen | 71 % | 95 % | 86 % | 76 % |
| **Meister** (50 / 6) | Armbrust (+5) | 76 % | 95 % | 91 % | 81 % |

*(Hinweis zu offener Frage 151 / Nürnberg Variante A: Mit `trefferchance_je_punkt = 1,0` statt `0,5` erhält ein Geselle (30) +20 statt +10 Punkte und gleicht auf „weit“ den −20-Abzug exakt aus → 75 % Bogen / 80 % Armbrust; muss vor Beschluss in `sim444` gegen die Siegquoten geprüft werden.)*

### Was dann wegfällt
- **„Höchstens ein Schuss je Reaktion“** (Rat Sokrates 16.12., 11:56, `PROJEKTPLAN.md:66`) **fällt weg:** Kerbenkosten + Entfernungsabzug (und bei Armbrust ggf. Nachladen) begrenzen das Schießen natürlich, ohne künstliche Deckelung.
- **Eigene Haltung `WACHSCHUSS`** (`kerbe.gd:1121-1126, 1734-1743`) **fällt weg:** Es gibt nur noch **eine** Reaktion **Gegenschlag**, deren Reichweite und Kosten an der Waffe hängen (Chef 16.12., 11:51–11:53 & 12:30).

---

## 4. (7d) „Kulisse spielt mit“ (`DESIGN-KAMPF.md` Baustein 3)

### Bestand
- **Vorgesehen (`docs/DESIGN-KAMPF.md:161-177`):** Je Kampfort 1–2 benutzbare Objekte als eigene Zeile „Umgebung“ (einmal pro Kampf oder gegnerspezifisch): **Lagerfeuer** (Glut werfen → Brennend, Untote scheuen Nähe), **Fass** (umstoßen → Gegner rutscht, verliert Zug), **Wasser** (Feuer löschen, langsam), **Lockere Decke** (Höhle, einmal einstürzen), **Laterne** (nachts ausblasen). Erstausbau-Rat dort: Feuer und Wasser zuerst (`Z. 175`).
- **Plan (`docs/PROJEKTPLAN.md:67`):** Aus (7) herausgenommen (Sokrates 15.12., 15:13), **kein Chefwort**, kein Auftrag, kein Thread.
- **Heutiger Bestand in den 11 Kampforten (`godot/regeln/kampforte.json`, erzeugt durch `tools/sim444/kampfort_daten.py:100-129`):**
  - Es gibt ausschließlich statische Weg-/Deckungshindernisse (`weg`, `schuss`, `deckung`, `versteck`, `hoehe`): `stamm` (6 Waldorte), `busch` (`waldrand`, `steinkreis`), `fels` (`wald:felsen`, `hoehle:lager`), `ding` (3× `hoehle:gang`).
  - **0× Feuer, 0× Fass, 0× Laterne, 0× Decke, 0× Wasser-Hindernis** in `kampforte.json` (`kampfort_daten.py:111-129` kennt zwar `wasser`, in den Teich-Orten `wald:teich` und `hoehle:teich` bildet Wasser aber nur den begehbaren Außenrand).
  - Visuell existieren in `godot/kampf/kampfort.gd:829, 894, 918` nur Punktlichter (`fackel`/`feuer` aus `hoehle-info-*.json`) und die dekorative Fläche `teichwasser` – keine interaktiven Objekte, kein Menüpunkt, keine Regelanbindung.
- **Fehlendes Chefwort:** Ob Baustein 3 überhaupt Muss für Kapitel 1 bleibt und wenn ja, in welchem Mindestumfang (nur Feuer + Wasser oder alle 5).

### Entscheidungsvorlage an den Chef (Ja / Nein)
1. Bleibt „Kulisse spielt mit“ (Baustein 3) ein **Muss** für Kapitel 1, oder verschieben wir es auf nach Kapitel 1? **(Ja = Muss K1 / Nein = später)**
2. Falls Ja: Reichen für Kapitel 1 die zwei Hauptobjekte **Lagerfeuer** (Glut werfen) und **Wasser** (löschen/verlangsamen) in den passenden Orten (`lager`, `teich`)? **(Ja / Nein)**
3. Soll die Benutzung als normale Kampfhandlung über Kerben (1 Kerbe, 1× pro Kampf) und über denselben Tipp/Vorschau-Ablauf wie Angriffe laufen? **(Ja / Nein)**

**Rat (1 Satz):** Da in `kampforte.json` bisher null interaktive Kulissenobjekte existieren und (7) ohne Kulisse abgeschlossen wurde, Baustein 3 entweder strikt auf Feuer + Wasser (1 Kerbe, 1×/Kampf) begrenzen oder sauber nach Kapitel 1 verschieben.

---

## 5. (8) Kamera „Schütze am Rand“ (1402)

### Bestand
- **Regel (`docs/regeln/draufsicht-und-kamera.md:27-31`):** „Kamera rahmt Held, Gefährten und die wichtigen Gegner, zoomt beim Schlag, **ferner Schütze mit Pfeil am Bildrand**; die ganze Fläche zeigt die Draufsicht; löst 2071 B ab; Prüfstein Standbild in Handygröße, beide Kameras nebeneinander.“
- **Plan (`docs/PROJEKTPLAN.md:68-69`):** Teil 1 („nah, weit, frei drehbar“, Martin, `main` `4982a8af`) ist im Build 329 bestanden (`325.1–.3 ✓`, Chef 15.12.). Offen ist nur noch **„Schütze am Rand“** (und das Chef-Urteil zum Gesamthaken (8)).
- **Gebaut (`godot/kampf/kampfort.gd:1204-1260, 1370-1455`, `godot/kampf/kampfblick.gd:1-48`, `godot/daten/kampfkamera.json:1-28`):**
  - Im Zug des Spielers zieht `_rand_kamera()` (`kampfort.gd:1204-1260`) die Kamera bis `RAND_Z_MIN = 0.8` (`Z. 601`) auf, um **alle** sichtbaren Figuren ins Bild zu pressen – auch einen 14–18 m entfernten Schützen (was das Geschehen klein macht).
  - Bei einer Handlung zoomt `_fokus_kamera()` / `_fokus_ziel()` (`kampfort.gd:1393-1455`) auf `fokus = [actor, target]` (bis `zoom_max = 2.2`, `kampfkamera.json:8`) und dreht per `kampfblick.gd` frei um Hindernisse (`±45°`).
  - **Was „Schütze am Rand“ genau heißt:** Steht ein ferner Gegner (Schütze/Schamane) weit abseits vom Nahkampf-Kern, zwingt er die Kamera nicht mehr zum extremen Herauszoomen; stattdessen bleibt der Rahmen dicht an Held, Gefährten und nahen Gegnern, und für den Gegner außerhalb des Bildrands zeigt ein **Richtungspfeil am Bildrand** (mit Namen/Absicht), woher der Schuss droht.

### Vorschlag in 5 Zeilen (kein Prototyp)
1. **Rahmung im Spielerzug (`kampfort.gd:1204`):** `_rand_kamera()` rahmt standardmäßig Held, Gefährten und alle Gegner innerhalb eines Kernradius (z. B. `≤ 6 m`, Wert in `daten/kampfkamera.json`) statt jeden fernen Schützen ins Bild zu zwingen.
2. **Rand-Pfeil im UI (`kampf_ui.gd`):** Für jeden stehenden Gegner, dessen Bildschirmprojektion (`screen_of`) außerhalb von `scene_rect()` liegt, wird am Schnittpunkt mit dem Rand ein dezenter Bornim-Pfeil (dunkler Grund, goldener/roter Rand, Kurzname + Entfernung/Absicht) gezeichnet.
3. **Antippbar:** Ein Tipp auf den Rand-Pfeil wählt den fernen Schützen direkt als Ziel (zeigt Vorschau wie gewohnt) oder öffnet/zentriert kurz die Sicht auf ihn.
4. **Beim Schuss:** Feuert der ferne Schütze, setzt `_fokus_setzen()` (`kampfort.gd:1370`) wie heute kurz auf `[Schütze, Ziel]` (bzw. folgt dem Pfeil), sodass der Schuss klar lesbar bleibt.
5. **Prüfstein vor Bau-Abnahme:** Erst nach Chef-Go bauen, dann das geforderte Handy-Standbild („beide Kameras nebeneinander“, `draufsicht-und-kamera.md:29`) vorlegen.

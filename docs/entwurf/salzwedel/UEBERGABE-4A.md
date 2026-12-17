# Übergabe 161 Schritt 4a (Salzwedel → neuer Thread, 17.12., 12:5x)

## Stand
- Zweig `claude/project-thread-yl4ev4` im Repo androidapp_rpg_bornim, Spitze **a406b01e60** (gepusht; Schritt 3 = cecb97ecd8). Nicht auf main (wartet auf 181).
- Plan: `docs/entwurf/salzwedel/UMBAUPLAN-KATALOG-161.md` (Fassung 5, Abschnitte „Stand Bau“ und „Chefworte“), Kopie /mnt/project-files/salzwedel/umbauplan-katalog-161.md (älter, Zweig gilt). Prüfungen: `docs/entwurf/salzwedel/PRUEFUNG-161.md`, /mnt/project-files/salzwedel/pruefung-schritt-0-1.md.
- Fertig: Schritt 0 (Abzug), 1a–1m (Gegenstände in tools/gegenstaende/gegenstaende.json), 2 (Beute je Kennung in tools/figuren/figuren.json „beute“, Simulation wie Spiel), 3 (Dorftiere in Handquelle „dorftiere“). Kerntest 229/0 bis Schritt 2; Schritt 3 nur Teiltests (ausweichen_test, ziege_4162, flucht_591, figurenkatalog_442 gut) → **vor main voller Kerntest**.

## 4a: Monster ohne Kampfdateien
Ziel: Monsterwerte nur im Figurenkatalog (Handquelle tools/figuren/figuren.json, je Kennung), Regeln bleiben in werte.json.
- Heute in tools/sim444/werte.json: „monster“ (je Art-Name, z. B. „Wolf“: Stufe, Leben, Rüstung, Angriff, Abwehr, Schaden, Wachsamkeit, Denkweise, Rolle, schwaeche …), „kennungen“ (Kennung → art, de/en, gruppe, ruhe, sitz …), „monsterregeln“ (Kennung → sonder, typ, gift, immun; Beute schon weg).
- Leser: godot/regeln/brs.gd (Brs.monster, Brs.kennung, Brs.begleiter mit merkmale.rudel), godot/regeln/tabellen.gd, godot/skripte/spiel.gd, bestiarium.gd, Klang; tools/figuren.py, figurenpruefung.py, draufsicht_2188.py; Simulation tools/sim444/sim.py und sim.lade()-Nutzer (abstand_2170*, glut, glut2, handgemenge, handlungen, rechnung_1050/1603, stufe644a); Tests brs_473, spur_1753 (liest werte.json direkt), karten_regeln, hoehle_492, wald_491, fx_623, film_tritt_1040, abstand_2170_code.
- Rat: Lesepfade gleich halten (Muster der Schritte 1–3): Brs.lade() bzw. sim.lade() füllen „monster“/„kennungen“/„monsterregeln“ aus dem Katalog, dann bleiben kerbe.gd und alle Kampfdateien unberührt.

## Fallen
- **Kampfdateien vor „Kampf fertig“ nur lesen** (godot/kampf/*, ebene.gd, arena.gd, mars.gd, kerbe.gd, brs_kampf.gd, stab/klinge/halt.json, werte.json arena/kerbe). treffer_fx.gd (godot/kampf) liest „monster“ → Lesepfad muss gleich bleiben.
- **Ulm** (Zweig claude/project-thread-yxjaj4): werte.json „kampf“ parade_anteil_gegner/parade_gegner und godot/regeln/parade_gegner.json nicht verschieben, ohne Ulm Bescheid zu geben.
- Schlüssel gemischt: „monster“ nach Art-Name (deutsch), „kennungen“/„monsterregeln“ nach Kennung; Art ↔ Kennung ist heute 1:1 (18 Arten).
- Godot liest nur godot/daten (gitignoriert, Bau kopiert): vor lokalen Tests `cp tools/sim444/werte.json godot/daten/; cp tools/gegenstaende/gegenstaende.json godot/daten/; python3 tools/figuren.py --katalog godot/daten/figuren.json`.
- Handquelle tools/figuren/figuren.json ist reines `json.dumps(indent=1, ensure_ascii=False)+"\n"` → per Python schreiben geht; gegenstaende.json ist handformatiert → nur Zeilen einfügen.
- Typen: JSON-Zahlen kommen in Godot als float; Abzug vergleicht typstreng.
- Keine neuen Tests in die Läufe (Chef 14.12., 17:19); Spieltexte nie erfinden (Texte 183 warten auf Chef-Ja: /mnt/project-files/salzwedel/texte-183.md).

## Prüfwerkzeuge
- Abzug: `python3 tools/abzug_161.py <vorher> <nachher|.>` (~50 s, Exit 1 bei Unterschied, schreibt abzug-*.json ins Arbeitsverzeichnis → löschen). Jede Abweichung muss beabsichtigt sein.
- Simulation: vorher/nachher byte-gleich prüfen (`python3 tools/sim444/sim.py` voll ~70 s; `--nur-wirtschaft --laeufe 20`, `--nur-rast --laeufe 20`, `--nur-traenke --kaempfe 50`, `--pruefen`), ebenso stufe644a.py.
- `python3 tools/figurenpruefung.py --pruefen`, `python3 tools/gegenstaende.py --daten`, `tools/t logik [Muster]`, voller Kerntest `tools/t logik` (~9,5 min).

## Danach (nicht 4a)
- 4b und 5 erst nach Chefwort „Kampf fertig“ (5 mit 182 A: halt.json eigene Messdatei, Leser Katalog; figuren_gemessen.json). welt.heilung (liest mars.gd) mit 4b. 6 Held/Söldner, 7 Aufräumen.

## Offene Chef-Fragen
- 181: Ja zu main für 161 Schritt 0–2 (bei Ja: Zweig mit main zusammenführen, voller Kerntest, nach main; Schritt 3 ist auf demselben Zweig dabei und braucht vorher den vollen Kerntest).
- 183: Texte (Entwurf liegt vor, Einbau erst nach Ja zur Liste).
- 186, 187: bei Sokrates (Wortlaut dort).

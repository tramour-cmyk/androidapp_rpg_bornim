# One-Pager: Steuerung, 3 Quellen & Harte Mechanik (v2, gehärtet)

**Ziel:** Ordnung, die **Komprimierung, Neustarts und parallele Arbeit** übersteht — durch **ein Prüfskript und echte Sperren statt Gedächtnis**. *(Erst scharf nach den 3 Chef-Entscheiden in Abschnitt 5.)*

## 1. Genau 3 lebende Steuerdateien (keine 4. Liste, kein Überschreiben)

| # | Quelle (wird editiert) | Zweck | Schreibrecht |
|---|---|---|---|
| 1 | `docs/PROJEKTPLAN.md` | **Nur** grobe Meilensteine & Kapitel 2+ (keine Kap.-1-Tagesbugs!) | Bello (Test `projektplan_test.py` bleibt grün) |
| 2 | `release-plan-k1/stand/stand_daten.json` | **Einzige** Release-Liste K1 (stabile IDs, `runde`, `commit_main`, `beleg`, `pruefer`) | **Add:** beide · **Close:** nur Vier-Augen über `stand_tool.py` |
| 3 | `C:\Bornim\AUSTAUSCH.md` *(Deckel: 300 Z.!)* | `0a` Haupttafel/Slots/Cursor · `0b` Eil-Überholspur · `4` Kurzmeldungen | `0a` Leitung · `0b` Bello · alle mit `austausch.lock` |

- **Bauprodukt statt Handedit:** `stand.py` wird zum reinen Generator (`Path(__file__)`), der `stand.md` + `stand.html` mit `<!-- GENERIERT -->` erzeugt. Niemand editiert `stand.md` direkt.
- **Erst umhängen, dann archivieren:** Hooks `uhrzeit.ps1` + `zeit-pruefen.ps1` auf `AUSTAUSCH.md` `0a/0b` + `check_steuerung.py` umstellen; Daumen-/Austausch-Cursor + Feste Grenzen nach `0a`, Strichliste in `STRICHLISTE.md` (nur Fehlerzähler, keine Aufgaben). **Erst danach** `LAGE.md` und `CHECKLISTE-KAPITEL-1.md` nach `_archiv/` schieben (`docs/LUECKEN.md` existiert nicht).

## 2. Rollen, Agenten-Limit & Eil-Überholspur

- **Steuer-Leitung** *(Gemini-Leitung nach Chef-Ja, sonst Bello)*: pflegt `0a`, priorisiert `stand_daten.json` (**erst Angefangenes fertig, dann Neues**). Schreibt **0 Code** und führt selbst **0 Git/WSL/Blender/Godot** aus (Git-Prüfung über Flash-Worker/Hook).
- **Bau- & Grafik-Worker:** Gemini-Worker bauen Modelle, Figuren, Bewegung, Shader und zugewiesene Code-Zweige im eigenen Worktree; Bello/Claude-Helfer bauen Code, steuern Bauserver, `main` und den **einzigen Telegram-Kanal**.
- **Slot-Limit:** Feste Slot-Tabelle in `0a` (`Slot | task_id | KI/Modell | Zweig | Sperrdateien | Start | R=x/2`). **Deckel:** *[Chef entscheidet: 2+2 oder 3+3]* + max. 2 Prüfer. Routine auf `flash`/Haiku; `pro`/Opus nur für Kernlogik & 3D.
- **Eil-Spur `0b` (wenn Gemini schläft + schneller Chef-Telegram-Entscheid):** Bello ändert `0a` **nie**, hängt bei echtem Chefwort/Daumen-ID 1 Zeile in `0b` an und legt los — **nur ohne Dateikollision** zu `0a`. Bei Kollision setzt Bello `STOPP-FLAG: <task_id>`. Nächster Gemini-Takt zieht `0b` nach `0a` + `stand_daten.json` und leert `0b`.
- **Ausfall- & Online-Regel:** Herzschlag > 2 Std. überfällig → Bello übernimmt als `[INTERIM BELLO]` in `0b`. Online-Sitzungen (Linux ohne PowerShell-Hooks) erhalten `task_id`, `Bleibt gleich`, `Fertig, wenn` und Sperren fest im Startprompt; Merge läuft lokal durch alle Haken.

## 3. Fünf harte Mechaniken (statt frommer Wünsche)

1. **Einziger `STARTBLOCK.txt` (12 Zeilen):** byte-identisch am Kopf von `CLAUDE.md`, `GEMINI.md` und eingelesen von `gemini_start_conv.py`. Widersprüchliche Alt-Zeilen dort werden gelöscht (`CLAUDE.md:23,24`, `GEMINI.md:15`).
2. **Ein Wächter-Skript `check_steuerung.py` (Exit 1 bei Bruch):** prüft bei jedem Takt (`--fast`), jedem Merge und vor jedem Testbuild (`--full`): (a) Startblock gleich, (b) keine 4. Liste außerhalb `_archiv/`, (c) `stand.md` generiert & frisch, (d) `AUSTAUSCH.md` ≤ 300 Zeilen (sonst rotieren in `_ARCHIV`) + `0a` aktuell + keine doppelten Dateisperren, (e) jedes `ERL` hat `commit_main` + `beleg` + `pruefer != autor`, (f) Zweige ≤ 5, (g) `R=2`-Stopp & `FACH-OK`-Tor (Pflicht-Fachdateien im Auftrag genannt).
3. **Allgemeine Fachregel-Bremse ohne Einzelregeln im Startblock:** Keine Spielregeln in `STARTBLOCK.txt` kopieren (sonst wächst er wieder zu). Stattdessen nennt **jeder** Auftrag in `0a`/`0b` verpflichtend die **1–2 zuständigen Fachdateien** seines Bereichs (z. B. Kampf, Stil, Werte, UI) + `Bleibt gleich:` + `Fertig, wenn:`. Vor dem Start prüft der andere in 3 Zeilen gegen genau diese Fachdateien (`FACH-OK`). Hartes Merge-Tor: > 150 Nettozeilen im Code ohne `FACH-OK` blockt `check_steuerung.py`. Bei Klärungsbedarf läuft eine freie Grafik-/Messaufgabe nebenher – kein Stillstand.
4. **2-Runden-Stopp mit Zähler (für alle Bereiche):** `runde` je `task_id` in `stand_daten.json` + `0a`. Bei 2. Rückläufer (`R=2`) sperrt `check_steuerung.py` jeden 3. Flick → Grundsatz-Klärung gegen die genannten Fachdateien zwischen beiden Leitungen.
5. **Zweig-Hygiene ohne Datenverlust** *(nach Chef-Ja zu `CLAUDE.md:28` + Haken `vor-main-schieben.ps1`)*:
   - **Klasse A (in `origin/main`):** Ref löschen (Haken prüft `merge-base --is-ancestor`).
   - **Klasse B (verworfen/überholt):** erst Tag `archiv/<zweig>` (volle Historie, 0 CI-Lauf!), dann Ref löschen.
   - **Klasse C (offene Vorlagen, z. B. 11 aus `urteile.md`):** erst als Zeile in `stand_daten.json`, dann `archiv/vorlage-*`.
   - `GEPRUEFT.md` zählt **nur** als Tip-Commit (`[skip ci]`). `docs/ZWEIGE-GEPRUEFT.md` einfrieren. Ziel: **≤ 5 aktive `refs/heads/claude/*`**. Kein blindes Löschen nach Datum!

## 4. Automatische 5-Zeilen-Bilanz (vor jedem Testbuild & bei jedem Takt)

`check_steuerung.py --full` gibt die Bilanz **deterministisch** aus (kein Zählen aus dem Gedächtnis):
1. **Release-Liste:** offen X (`+rein / −abgehakt`, `belegfrei=0`).
2. **Aktive Zweige:** Y / 5 (ungetaggte, nicht in `main`, ohne Tip-`GEPRUEFT.md`).
3. **Stopps & Vetos:** `R=2`-Stopps / offene `FACH-OK` / `STOPP-FLAG`.
4. **Technik-Tore:** Startblock · 4. Liste · `stand.md`-Drift · `AUSTAUSCH`-Zeilen/300 · Herzschlag.
5. **Nächste 3 Prioritäten** nach `stand_daten.json` (**Angefangenes vor Neuem**).

## 5. Drei Ja/Nein-Entscheidungen des Chefs (vor dem Einschalten)

1. **Verteilung & `stand_daten.json`-Priorität endgültig an Gemini-Leitung** (Bello baut, mergt, Telegram, `0b`-Eilspur)?
2. **Zweig-Löschverbot (`CLAUDE.md:28` + Haken) eng lockern:** gemergte Zweige löschen, verworfene erst als `archiv/*`-Tag sichern?
3. **Paralleles Limit:** **2+2** (konservativ) oder **3+3** (wie 30.12., 11:21)?

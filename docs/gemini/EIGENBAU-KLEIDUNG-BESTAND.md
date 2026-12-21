# Bestandsliste: Selbstgebaute Kleidung & Trachten im Spiel

**Stand:** 21.12.2026, 09:28 (Berliner Zeit) · **Status:** Bestandsaufnahme für unseren eigenen To-Do-Zettel (noch zurückgestellt, kein Eingriff ins Spielrepo, kein Claude-Austausch).  
**Quellen (belegt):** `tools/blender348/v3/held_klassen.py`, `tools/blender348/v3/leute.json`, `tools/blender348/v3/trachten.json`, `tools/blender348/v3/kauf_kleid.py`, `docs/LISTE-NETZE.md`, `docs/LISTE-GEGENSTAENDE.md`, `godot/figuren/QUELLE.txt`.

---

## 1. Kern-Befund (Warum sich Oberteile & Umhänge ziehen)
Alle selbstgebauten Kleidungsstücke am Menschen-/Völkerkörper entstehen über dieselbe Kette: **`held3.py`** erzeugt die Netze (`chain`, `sleeves`, `tabard`, `robe`, `belt`, `buckle`, `cuff`, `clasp`, `cloak`, `pants`, `apron`/`schuerze`) und **`kauf_kleid.py`** überträgt sie als einzelnes Mesh (`Kleid`) auf den gekauften Quaternius-Körper.
- Genau dort liegen die bekannten **Achsel-, Ärmel- und Umhang-Probleme** (sichtbar an `held_WACHE_M.glb` in `P1_IdleCombat` und belegt in `leute.json` bei `bram`, `garrick`, `borin`: gezogene Dreiecke unter der Achsel, `achsel`-Sonderregeln `naht: 0`, Umhang reißt mit dem Arm).
- Die **gekauften Quaternius-Outfits** (`Ranger`, `Knight_Cloth`, `Peasant`) verformen sich dagegen sauber.

---

## 2. Helden & Gefährten / Söldner (`held_klassen.py:45-66`, je Mann & Frau + Völker)

| Tracht | Herkunft / Klasse | Quelle Kleidung | Selbstgebaute Teile | Gekaufte Teile |
|---|---|---|---|---|
| **`WACHE`** | `WACHSOLDAT` (`FIGHTER`) | **SELBSTGEBAUT** (`held3.py` + `kauf_kleid.py`) | **Kettenhemd, Ärmel, roter Wappenrock, Gürtel, Umhang** (1 Mesh `Kleid`) | Körper (`RegularMale`/`Female`), Kopf, Stiefel (`Ranger`) |
| **`ROBE`** | `ZAUBERLEHRLING` (`WIZARD`) | **SELBSTGEBAUT** (`trachten.json: held_wizard` + `kauf_kleid.py`) | **Lange Robe, Kittel-Oberteil, Ärmel, Gürtel** | Körper, Kopf, Stiefel (auf `0,18 m` gekürzt) |
| **`KLOSTER`** | `KLOSTERSCHUELER` (`CLERIC`) | Gekauft (Quaternius) | keine | `Knight_Cloth` (ohne Hörner) |
| **`WALD`** | `JAEGERKIND`, `HERUMTREIBER` (`ROGUE`) | Gekauft (Quaternius) | keine | `Ranger` (mit/ohne `Head_Hood`) |
| **`BAUER`** | `KRAEUTERSAMMLER`, `SCHMIEDELEHRLING`, `WANDERER` | Gekauft (Quaternius) | keine *(Schürze für Schmiedelehrling fehlt noch)* | `Peasant` |

*(Hinweis: Im Repo liegen zudem unter `godot/figuren/` CC0-MakeHuman-Teile: `mh_kutte_M.glb`, `mh_kutte_W.glb`, `helm_templer.glb`, `haar_mh01.glb`, `bart_wikinger.glb`, `zopf_zwergin.glb`.)*

---

## 3. Alle 13 Dorf-NPCs (`tools/blender348/v3/leute.json`)
**Alle 13 NPCs** tragen aktuell **selbstgebaute Kleidung** aus `held3.py` + `kauf_kleid.py` auf dem Kaufkörper:

| NPC | Geschlecht / Statur | Selbstgebautes Oberteil | Selbstgebauter Rock / Robe | Umhang / Schürze (Eigenbau) | Kopf (Eigenbau) | Bekannte Achsel-Notlösung (`leute.json`) |
|---|---|---|---|---|---|---|
| **`jorin`** (Wachhauptmann) | M · kräftig | Kettenhemd (`kette`) | Wappenrock (`wappen`) | – | Helm (`helm`) | – |
| **`pim`** | M · schlank | Kittel (`kittel`) | Kittel-Rock (`kittel`) | – | Haare | – |
| **`bram`** | M · kräftig | Kittel (`kittel`) | – (`keiner`) | – | Haare | `feld_teile: sleeves,robe` (Hemd zog 14 Dreiecke) |
| **`liska`** | W · schlank | Kittel (`kittel`) | Lange Robe (`robe`) | – | Kopftuch (`tuch`) | – |
| **`gwenna`** | W · mittel | Kittel (`kittel`) | Lange Robe (`robe`) | Umhang (`4A4434`) | Haare | – |
| **`rowena`** (Wirtin) | W · kräftig | Kittel (`kittel`) | Lange Robe (`robe`) | Schürze (`9A8A70`) | Haare | – |
| **`thessa`** (Händlerin) | W · mittel | Kittel (`kittel`) | – (`keiner`) | Umhang (`5A3A26`) | Haare | – |
| **`aldric`** | M · schlank | Kittel (`kittel`) | Lange Robe (`robe`) | Umhang (`3A3040`) | Haare | – |
| **`osric`** (Bruder Osric) | M · mittel | Kittel (`kittel`) | Lange Robe (`robe`) | – | Glatze | *(KISS-Robe bereits als Werkstatt-Entwurf `tempel_robe_b4.mp4` vorhanden)* |
| **`lyra`** (Schwester Lyra) | W · schlank | Kittel (`kittel`) | Lange Robe (`robe`) | – | Haare | – |
| **`morwen`** | W · schlank | Kittel (`kittel`) | Lange Robe (`robe`) | Umhang (`3E4A30`) | Kapuze (`kapuze`) | – |
| **`garrick`** | M · kräftig | Kittel (`kittel`) | – (`keiner`) | Umhang (`36402A`) | Kapuze (`kapuze`) | `naht: 0` (mit Naht Gurt im Körper / 31 Ecken Durchstich) |
| **`borin`** (Schmied) | M · Zwerg | Kittel (`kittel`) | – (`keiner`) | Schürze (`4A3424`) | Haare | `naht: 0` (beim Trinken 25–32 Dreiecke gezogen) |

**Summe NPCs:** 13× Kittel/Kettenhemd, 7× Lange Robe, 1× Wappenrock, 1× Kittel-Rock, 5× Umhang, 2× Schürze, 4× Kopf-Eigenbauten (Helm, Tuch, 2× Kapuze).

---

## 4. Ausrüstungs-Katalog (`docs/LISTE-GEGENSTAENDE.md` & `docs/LISTE-NETZE.md`)
- **Aktuell selbstgebaut (`unser Netz auf dem Kaufkörper`):**
  1. `robe` (Robe) — Oberkörper
  2. `chain_shirt` (Kettenhemd) — Oberkörper
  3. `chain_mail` (Kettenpanzer) — Oberkörper
  4. `scale_mail` (Schuppenpanzer) — Oberkörper
  5. `cloak` (Umhang) — Umhang *(Hinweis: alter Umhang wird laut Chef 20.12. nicht mehr angefasst; neuer Umhang-Baukasten liegt unter `docs/gemini/umhang/`)*
- **Im Katalog noch als `Eigenbau, fehlt` markiert:**
  1. `leather_cap` (Lederkappe) — Kopf *(Werkstatt-Entwurf in Päckchen 3 vorhanden, noch auf 512×512-UV-Referenz-Niveau zu heben)*
  2. `mantle` (Mantel mit Fellkragen) — Umhang *(noch nicht gebaut)*
  3. *(Optional)* `chain_leggings` (Kettenbeinlinge) — Beine, nur falls Kette auf Quaternius-Beinen nicht trägt.

---

## 5. Vorgemerktes Vorgehen (wenn der Chef diesen To-Do-Punkt freigibt)
1. **Zuerst ein gemeinsames Grund-Problem lösen:** Sauberes Rigging/Skinning der **Oberteile & Ärmel** (`WACHE`-Kettenhemd + `kittel`-Oberteil, harte Trennung Arm- vs. Rumpf-Gewichte, kein Achsel-Blähen) auf dem neuen **Quaternius-Referenz-Niveau** (512×512 UV-Textur, 5/5 Selbstprüfung).
2. **Roben-Baukasten** (bereits abgenommene KISS-v5-Basis) auf alle 7 Roben-NPCs + `ROBE`-Held (M/W) ausrollen.
3. **Schürzen (`rowena`, `borin`), Wappenrock (`jorin`), Umhang (neuer Baukasten) & fehlender `mantle`** nach demselben Standard.

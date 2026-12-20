# Ausrüstungs-Katalog-Vorschlag (R&D-Werkstatt → `gegenstaende.json`)

**Stand:** 20.12.2026 (Berliner Zeit) · **Status:** Entwurf / Ablage (noch **kein** Einbau ins Spiel)
**Werkstatt:** `C:\Bornim\probe_umhang` (`build_rd_ausruestung.py`, `rd_showcase.gd`, `set_farben.json`)
**Bezug:** [LISTE-GEGENSTAENDE.md](../LISTE-GEGENSTAENDE.md), [AUSRUESTUNG-UND-SETS.md](AUSRUESTUNG-UND-SETS.md), [umhang/LIESMICH.md](umhang/LIESMICH.md)

## 1. Neu gebaute, eigenständige R&D-Teile (ohne Kaufware exportiert)
In `C:\Bornim\probe_umhang\eigen_rd\` liegen 3 schlanke GLBs (nur eigene Teile + Gerüst, `export_materials="NONE"`):
- `rd_dorfwacht.glb` (~455 KB, 16 Objekte): `wache`-Cape + **`leather_cap`** (`Cap_Lederkappe`, `Cap_Krempe`) + **Dorfwacht-Schulterplatten** (`Pauldron_Wache_L/R`, `Pauldron_Borte_L/R`) + Basis-Gear (Fibel, Riemen, Gürteltasche, Trinkschlauch).
- `rd_spaeher.glb` (~348 KB, 27 Objekte): `reise`-Cape + **Späher-Schulterkappen** (`Pauldron_Spaeher_L/R`) + **Pfeilköcher mit 5 Pfeilen & Federn** (`Back_Koecher`, `Back_Koecher_Ring`, `Back_Pfeil_0..4`, `Back_Feder_0..4`) + **Dolchscheide am Gürtel** (`Gear_Dolchscheide`, `Gear_Dolch_Parierstange`, `Gear_Dolch_Griff`) + Basis-Gear.
- `rd_pilger.glb` (~377 KB, 20 Objekte): `dieb`-Cape + **`leather_cap`** + **Reise-Rucksack mit Deckenrolle** (`Back_Rucksack`, `Back_Rucksack_Klappe`, `Back_Deckenrolle`, `Back_Rucksack_Riemen_L/R`) + **Dolchscheide** + Basis-Gear.

## 2. Abgleich mit dem Gegenstandskatalog (`gegenstaende.json`)

| ID (Vorschlag) | Name | Slot | Quelle / Modell | Set (optional) | Anmerkung |
|---|---|---|---|---|---|
| `leather_cap` | Lederkappe | `kopf` | `Cap_Lederkappe` + `Cap_Krempe` | `dorfwacht` / `schilfrode` | **Echte Katalog-Lücke** (`LISTE-GEGENSTAENDE.md:49`: „Eigenbau, fehlt“) |
| `pauldron_watch` | Wacht-Schulterplatten | `schultern` | `Pauldron_Wache_L/R` + `Borte` | `dorfwacht` | Eisenbesetzte Lederplatte, große Silhouette |
| `pauldron_scout` | Späher-Schulterkappen | `schultern` | `Pauldron_Spaeher_L/R` | `spaeher` | Schlichte Leder-Kappen |
| `back_quiver` | Pfeilköcher | `ruecken` | `Back_Koecher` + 5 Pfeile | `spaeher` | Statt Rückenschild oder frei über Cape |
| `back_pack` | Reise-Rucksack | `ruecken` | `Back_Rucksack` + `Deckenrolle` | `schilfrode` | Große Silhouette für Pilger/Überleben |
| `belt_dagger` | Dolchscheide | `gürtel` (Optik) | `Gear_Dolchscheide` + Griff | `spaeher` / `schilfrode` | Links-vorne am Gürtel, kollisionsfrei mit Trinkschlauch |
| `mantle` / `cloak` | Mantel / Umhang | `umhang` | `docs/gemini/umhang/modelle/cape_*.glb` | je nach Preset | 5 Schnitte × 6 Texturen = **30 Optiken** |

## 3. Vier Set-Farb-Presets (`set_farben.json`)
Statt zig Mini-Formen für Fibel, Riemen, Tasche und Trinkschlauch gibt es **1 saubere Grundform** mit **4 matten Farb-Presets** (alle Werte in `C:\Bornim\probe_umhang\godot_test\set_farben.json`, **keine Zahlen im Code**):

| Set-ID | Name | Cape-Schnitt | Cape-Textur | Leder / Metall |
|---|---|---|---|---|
| `dorfwacht` | Bornimer Dorfwacht | `wache` | `tex_wache_schiefer.png` | Dunkelbraun / Altbronze |
| `spaeher` | Flüsterwald-Späher | `reise` | `tex_reise_moor.png` | Olivbraun / Matt-Eisen |
| `schilfrode` | Schilfrode Ölhaut | `dieb` | `tex_oelhaut_schilf.png` | Schlammbraun / Messing |
| `aschen` | Aschenkult-Gewand | `asche` | `tex_asche_russ.png` | Verkohlt / Altmessing |

## 4. Schlankes JSON-Schema für den späteren Einbau
```json
{
  "sets": {
    "dorfwacht": { "name": "Bornimer Dorfwacht", "boni": { "2": { "schutz": 1 }, "3": { "schild_abwehr": 2 } } },
    "spaeher":   { "name": "Flüsterwald-Späher", "boni": { "2": { "ausweichen": 1 }, "3": { "erstschuss": 2 } } },
    "schilfrode":{ "name": "Schilfrode Ölhaut",  "boni": { "2": { "gift_schutz": 2 }, "3": { "ausdauer_regen": 1 } } },
    "aschen":    { "name": "Aschenkult-Gewand",  "boni": { "2": { "feuer_schutz": 2 }, "3": { "erstzauber": 2 } } }
  },
  "item_beispiel": {
    "id": "leather_cap",
    "set": "dorfwacht",
    "cape_schnitt": "wache",
    "cape_textur": "tex_wache_schiefer.png",
    "farb_preset": "dorfwacht"
  }
}
```
*(Alle Bonus-Zahlen sind Erst-Vorschläge fürs spätere Balancing.)*

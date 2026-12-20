# Konzept: Ausrüstungs-Baukasten & Sets (Entwurf für *Chroniken von Bornim*)

**Stand:** 19.12.2026, 21:23 (Berliner Zeit) · **Status:** Reiner Konzeptentwurf (nichts im Spielcode geändert)
**Bezug:** [LISTE-GEGENSTAENDE.md](../LISTE-GEGENSTAENDE.md), [LISTE-FIGUREN.md](../LISTE-FIGUREN.md), [KURZ-SIGNATUR.md](../KURZ-SIGNATUR.md), [UMHANG-UND-AUSRUESTUNG.md](UMHANG-UND-AUSRUESTUNG.md)

## Ziel
Sichtbare und spielerisch spürbare Ausrüstungs-Vielfalt ohne teure neue Einzel-Vollkörper:
- **Optik:** Einheitlicher Baukasten aus vorhandenen Quaternius-Outfits + **5 modularen Rücken-Cape-Schnitten** (`wache`, `reise`, `soeldner`, `dieb`, `asche`) + **6 matten Bornim-Wolltexturen** (`tex_wache_schiefer`, `tex_reise_moor`, `tex_soeldner_rost`, `tex_orden_ochsenblut`, `tex_oelhaut_schilf`, `tex_asche_russ`).
- **Spielgefühl:** 2-/3-Teile-Sets belohnen gezieltes Sammeln und passen zu den Regionen und Fraktionen aus Kapitel 1 & 2.
- **Technik (KISS):** Rein datengetrieben in `tools/gegenstaende/gegenstaende.json` (und exportiert nach `godot/daten/gegenstaende.json`) – **keine Set-Zahlen im Code**.

---

## 1. Vier konkrete Bornim-Sets (alle mit vorhandenen Gegenständen)

> [!NOTE]
> Alle Zahlenwerte unten sind **Erst-Vorschläge** zur Abstimmung durch den Chef / Balancing (nicht verbindlich).

### Set 1: **Bornimer Dorfwacht** *(Schutz, Kapitel 1)*
- **Stimmung & Look:** Kaltes Schiefergrau, Alt-Messing-Borte (`var_wache.glb` + `tex_wache_schiefer.png`), Dorfblau wie Wache Jorin (`LISTE-FIGUREN.md:19`).
- **Teile:** `helmet` (Helm), `chain_shirt` (Kettenhemd), `shield` (Schild), `mantle` (Mantel – *Wachmantel*).
- **2 Teile:** Schutz `+1` (oder leichter Ausdauer-Sparvorteil bei Schildblock).
- **3 Teile:** Zusätzlicher Bonus auf **Schild-Abwehr** gegen Nahkampf und Pfeile.

### Set 2: **Flüsterwald-Späher** *(Waldläufer, Kapitel 1)*
- **Stimmung & Look:** Gedämpftes Moorgrün (aufgehellt für kalte Schatten), warmes Leder (`var_reise.glb` + `tex_reise_moor.png`), passend zu Jäger Garrick und Kräuterfrau Morwen (`LISTE-FIGUREN.md:22-23`).
- **Teile:** `hood` (Kapuze), `leather` (Lederrüstung) oder `forager_shirt`, `cloak` (Umhang – *Reise-Cape*), `shortbow` (Kurzbogen).
- **2 Teile:** Ausweichen leicht erhöht (agile Bewegung im Wald).
- **3 Teile:** Erster Schuss / Angriff aus der Deckung mit kleinem Trefferbonus.

### Set 3: **Schilfrode Ölhaut** *(Überleben, Kapitel 2)*
- **Stimmung & Look:** Gewachstes, **mattes** Dunkelbraun-Oliv mit Schlammkante (`var_reise.glb` oder `var_dieb.glb` + `tex_oelhaut_schilf.png`), Erkennungsmerkmal der Leute aus Schilfrode (`LISTE-FIGUREN.md:43`).
- **Teile:** `pilgrims_trousers` (Pilgerhose), `boots` (Lederstiefel), `cloak` (Ölhaut-Umhang, neuer Eintrag auf Basis von `cloak`).
- **2 Teile:** Widerstand gegen Gift / Säure (Graumoor-Region).
- **3 Teile:** Geringere Ausdauer-Strafe in schlechtem Wetter / Sumpf.

### Set 4: **Aschenkult-Gewand** *(Magie & Beute, Kapitel 2)*
- **Stimmung & Look:** Verwittertes Aschgrau mit verkohltem Saum (`var_asche.glb` + `tex_asche_russ.png`), passend zum Aschenpriester (`LISTE-FIGUREN.md:60`).
- **Teile:** `robe` (Robe) oder `mage_jacket`, `circlet` (Stirnreif), `staff` (Magierstab), `cloak` (Aschfurt-Mantel, neuer Eintrag auf Basis von `cloak`).
- **2 Teile:** Kleiner Bonus auf Feuer-Widerstand (oder Zauberkraft).
- **3 Teile:** Spürbarer Bonus auf den ersten Feuer-/Kultzauber im Kampf (klassisches Risiko-Belohnungs-Set).

### Bonus-Optik für Einzelstücke (ohne eigenes Set nötig)
- `cloak_thessa` (**Thessas Pelzumhang**): `var_wache.glb` + `tex_soeldner_rost.png` (Rost und Ocker laut `LISTE-FIGUREN.md:20`).
- `var_dieb.glb` + `tex_wache_schiefer.png` / `tex_soeldner_rost.png`: kurzes, schnelles Schulter-Cape für Diebe/Schurken/Späher.
- `tex_orden_ochsenblut.png`: dunkles Ochsenblut mit matter Messingborte für Hauptmann Grak / Ordensleute.

---

## 2. Schlanke Datenstruktur (Vorschlag für `gegenstaende.json`)

```json
{
  "sets": {
    "dorfwacht": {
      "name": "Bornimer Dorfwacht",
      "boni": {
        "2": { "schutz": 1 },
        "3": { "schild_abwehr": 2 }
      }
    }
  }
}
```
Und am jeweiligen Gegenstand nur **ein** neues optionales Feld:
```json
"set": "dorfwacht"
```
Für die **Optik am Umhang** zwei optionale Felder (keine neuen Modelle pro Farbe!):
```json
"cape_schnitt": "wache",
"cape_textur": "tex_wache_schiefer.png"
```

---

## 3. Was beim nächsten Katalog-Lauf noch lohnen würde
*(Aktuell nur aus den Markdown-Listen `LISTE-GEGENSTAENDE.md` / `LISTE-FIGUREN.md` abgeleitet; die gerenderten Katalogbilder selbst wurden in dieser Sitzung noch nicht einzeln gesichtet.)*
- In `LISTE-GEGENSTAENDE.md` sind **30 von 118 Gegenständen** noch ohne Modell/Netz markiert (u. a. `mantle`, `spear`, `mace`, `longbow`, `great_helm`-Ergänzungen, `orb`, `tome`, `holy_symbol`).
- Mit den **5 fertigen Cape-Schnitten × 6 Texturen = 30 optische Umhang-Varianten** lässt sich ein großer Teil der Ausrüstungs-Optik sofort ohne neue teure Einkäufe abdecken.

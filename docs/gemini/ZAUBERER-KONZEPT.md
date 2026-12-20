# Konzept-Parkplatz: Klassischer Magiekundiger (Optik, Robe, Animationen & Arena)

**Stand:** 20.12.2026, 16:41 (Berliner Zeit) · **Status:** Vorgemerkt (wartet auf Chef-Go nach W1–W4 / Kampf-Audit).
**Maßstäbe:** `docs/DESIGN-STIL.md` (Signatur 1–3 `Z. 46–48`, 3-Varianten `Z. 67`, Prüfpunkt `B4` Kleidung geschlossen / keine Knie durch die Robe `Z. 109`), `docs/DESIGN-KAMPF.md` (`F6` Seitenschritt bei Kegel/Strahl).

---

## 1. Ist-Stand im Spiel (`origin/main` `0b7ad01c81`)
- **Zauber-Bestand (`godot/regeln/mars.gd:248-249`):**
  - **Magier (Angriff/Fläche):** `FIRE_BOLT` (Funkenpfeil), `MISSILES` (Arkanpfeil), `RAYS` (Glutstrahlen), `BURNING_HANDS` (Flammenfächer), `FIREBALL` (Glutkugel).
  - **Schutz/Segen/Heil (Magier & Kleriker):** `Z_HAUT` / `Z_BANN` / `Z_BEISTAND` (`BLESS`), `HEAL`, `SACRED_FLAME`.
- **Zauber-Animation beim Helden (`godot/kampf/figur.gd:4110-4116`):**
  - Spielt aktuell bei *jedem* Zauber für 0,6 s den alten Eigenbau `"Ausholen"`.
  - Das gekaufte **`ANIMSET WIZARD.unitypackage`** (170 MB in `C:\Bornim\Kaufmodelle`) wird für den Helden bisher noch gar nicht genutzt.
- **Optik / Robe (`tools/blender348/v3/held_klassen.py:5, 47`):**
  - Die gekaufte Wizard-Robe wurde verworfen („Kasperlanzug / Clownsschuhe“); der Eigenbau aus `held3.py` wirkt laut Chef (20.12., 16:40) noch teils wie ein **Flickenteppich**.
- **Effekte (`tools/sim444/werte.json:790-797, 817`):**
  - `FIREBALL` und `FIRE_BOLT` nutzen 3D-Geschosse (`R1`), `MISSILES` nutzt `R2 arkan`, `RAYS` und `BURNING_HANDS` sind noch 2D gemalt (`godot/kampf/zauber.gd`).

---

## 2. Werkstatt-Plan (3 Bausteine, außerhalb des Spielrepos in `C:\Bornim\probe_umhang\` bzw. eigener Probe)

### Baustein A: Ordentliche, erwachsene Magier-Robe (Priorität!)
- **Chef-Anforderung (20.12., 16:40):** Kein Flickenteppich, kein bunter Spitzhut-Kasper – eine glaubwürdige, geschlossene, schwere Stoffrobe für unsere Figuren (Mann/Frau/Völker), sauber gegen `B4` (`DESIGN-STIL.md:109`: keine Löcher, keine durchstechenden Knie beim Gehen/Rennen/Zaubern).
- **Stil (Signatur 3, `DESIGN-STIL.md:48`):** Matte, schwere Woll-/Leinenrobe in dunklen Bornim-Tönen (Schiefer, Asche, Nachtblau, Moos), breiter Ledergürtel mit Pergamentrolle/Beutel, optional Schulterumhang oder Gugel (`kopf_gugel`), knorriger/gedrechselter Magierstab (`waffen_stab`) mit dezenter goldener Fassung.
- **Kontrast:** Figur und Kleidung bleiben 100 % matt – **nur** im Moment des Wirkens flammt an der Stabspitze (`cast_point()`) scharfes Feuer- oder gedämpftes Goldlicht auf.

### Baustein B: Animationen aus `ANIMSET WIZARD` (3-Varianten-Pflicht)
- Sichtung von `ANIMSET WIZARD.unitypackage` und Zuordnung auf 3 klare Zauber-Kategorien (+ Kampfhaltung):
  1. **Magier-Kampfhaltung (Idle):** Stab schräg/bereit, nicht steif in `"Stehen"`.
  2. **Geschoss (`FIRE_BOLT`, `MISSILES`):** 3 Varianten – Stab vorstoßen / Handstoß mit klarem Abschussmoment an der Stabspitze.
  3. **Fläche / Kegel (`BURNING_HANDS`, `FIREBALL`, `RAYS`):** 3 Varianten – kurzes Sammeln/Kanalisieren, dann weiter Schwung mit spürbarem Gewicht.
  4. **Schutz / Segen / Heilung (`Z_HAUT`, `BLESS`, `HEAL`):** Stab aufstoßen oder heben, ruhiger goldener Schimmer.

### Baustein C: Spielerisches Konzept für die Kampfarena
- **Rolle:** Steht hinten (`aufruf.gd:245`), hält Abstand; klare Zauber-Telegraphie (kurzes Aufladen an der Stabspitze + Seitenschritt `F6` bei Kegel/Strahl, `kampf_ui.gd:2464`).
- **Nahkampf-Notwehr:** Stabschläge (`stab_kampf.py`) / Zurückdrängen oder Schutzzauber als aktive Reaktion statt Schildblock.
- **Licht-Feedback:** Dosiertes, kurzes Aufleuchten der Umgebung nur bei Feuer/Magie (`kampf_ui.gd:2104-2105`), keine bunten Dauer-Auren.

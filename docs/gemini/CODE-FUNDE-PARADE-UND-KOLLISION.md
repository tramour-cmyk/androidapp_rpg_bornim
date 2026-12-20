# Code-Funde & konkrete Fixes (Parade `P1_Blocked` & Kampf-Kollision)

**Stand:** 19.12.2026, 20:56 (Berliner Zeit) · **Rolle:** Unabhängiger Zweitprüfer (nur dokumentiert, nichts am Spielcode geändert)
**Verwandte Berichte:** [PARADE-PRUEFUNG.md](PARADE-PRUEFUNG.md), [KOLLISION-UND-TREFFERSTOPP.md](KOLLISION-UND-TREFFERSTOPP.md)

Diese Datei bündelt alle beim Prüfen gefundenen Code-Schwächen samt konkretem Lösungsvorschlag, damit Claude sie gezielt und ohne Nebeneffekte abarbeiten kann.

---

## 1. Schild des Gegners wird bei Heldenhieben ignoriert
- **Beleg:** `godot/kampf/figur.gd:5910-5922` vs. `figur.gd:5930` und `figur.gd:3329`
- **Problem:** `hieb_plan()` unterstützt den Parameter `hindernis` (z. B. gegnerischer Schild), und `_bite_plan` (Z. 3329) nutzt ihn bereits. `_hieb_plan_merk()` (Z. 5921) übergibt `hindernis` aber gar nicht – der Held plant seinen Hieb gegen Schildträger also ohne deren Schild.
- **Konkreter Fix:** `_hieb_plan_merk()` um `hindernis: Array = []` erweitern, in den Cache-`key` aufnehmen und an `hieb_plan()` durchreichen:
  ```gdscript
  func _hieb_plan_merk(hn: String, other, ziel: Array, to: Vector3, d: Vector3, soll: float, seit := 0.0, hindernis: Array = []) -> Array:
      ...
      key += "|%.2f|%d" % [seit, hindernis.size()]
      if not hieb_plaene.has(key):
          var to_s: Vector3 = to - Basis(Vector3.UP, atan2(d.x, d.z)) * Vector3(seit, 0.0, 0.0)
          hieb_plaene[key] = hieb_plan(_hieb_bahn(hn), ziel, to_s, d, soll, HIEB_KOERPER_LUFT, hindernis)
      return hieb_plaene[key]
  ```
  Beim Aufruf in `_held_schlag()` (Z. 4979, 4991) bei Schildträgern `other.schild_kapseln()` übergeben (analog `_bite_plan`, Z. 3329).
  *(Hinweis: `hindernis.size()` im Key ist das Minimum; noch sauberer ist eine kurze Kennung, ob Schild aktiv/oben ist.)*

---

## 2. Stummer Fehler im CI-Bau-Protokoll
- **Beleg:** `.github/workflows/godot.yml:360`
- **Problem:** Der Filter `grep -E "^KAMPF|^SS (GRIFF|TEMPO)|^ohne Sword" held_kampf.log` schneidet sowohl `PARADE KONTAKT` als auch `FEHLER PARADE` ab. Ein fehlgeschlagener Import von `P1_Blocked` oder eine falsche Kontaktzeit fällt im Bau-Log also nicht auf.
- **Konkreter Fix:**
  ```bash
  grep -E "^KAMPF|^SS (GRIFF|TEMPO)|^PARADE|^FEHLER PARADE|^ohne Sword" held_kampf.log
  ```

---

## 3. Widerspruch Kommentar ↔ Code & fehlende Kamera in `film_parade_10.gd`
- **Beleg:** `godot/tests/film_parade_10.gd:2-3` vs. `Z. 53` (und gesamte Datei Z. 1-77)
- **Problem:**
  1. Der Kommentar (Z. 2-3) sagt „der Held greift nicht an (wartet), damit die Gegner oft zuschlagen“, Zeile 53 setzt aber `f.auto = true`.
  2. Der Prüfauftrag fordert Ansichten „seitlich und von oben“, das Skript hat aber keinen Schalter dafür.
- **Konkreter Fix:**
  - Prüfen, ob `f.auto = true` entfernt werden kann (oder den Kommentar in Z. 2-3 korrigieren, falls Auto-Kampf gewollt ist).
  - Für den Abnahme-Film einen optionalen Umgebungsschalter (z. B. `KAMERA=seite|oben`) ergänzen, der vor dem Start die Kamera setzt.

---

## 4. Versteckte Doppel-Quelle für Parade-Kontaktzeiten
- **Beleg:** `godot/kampf/figur.gd:6663`
- **Problem:** `parade_gegner.json["kontakt"]` überschreibt stillschweigend `kampf_info["kontakt"]` aus `kampf-bewegungen.json`. Wird derselbe Animationsname an beiden Stellen gepflegt, gewinnt ohne Warnung nur der erste Wert.
- **Konkreter Fix:**
  - `parade_gegner.json["kontakt"]` nur für gegner-spezifische Namen (z. B. `"Parade"`) nutzen, `P1_*`/`P2_*` ausschließlich über `kampf-bewegungen.json`.
  - Optional beim Laden / in `pariert()` eine kurze `push_warning()` ausgeben, falls ein Schlüssel in beiden Dateien vorkommt.

---

## 5. Gefährlicher Import-Seiteneffekt in `kaufratte.py` *(nicht sofort anfassen!)*
- **Beleg:** `tools/blender348/kaufratte.py:34-35`
- **Problem:** `os.makedirs(OUT, exist_ok=True)` läuft sofort beim `import` auf Modul-Ebene. Wer `kaufratte` importiert (z. B. für `biped_flicken()`), legt ungefragt einen Ordner mit dem Wert von `OUT` an (in `zauber385.py` ist `OUT` ein `.glb`-Dateiname).
- **Konkreter Fix:** `os.makedirs(OUT, exist_ok=True)` in die `main`-Ausführung (`if __name__ == '__main__':`) verschieben.
- **Wichtig (Cache-Warnung):** **Nicht** im Rahmen von `P1_Blocked` ändern, sonst ändert sich der Datei-Hash von `kaufratte.py` und damit der Cache-Block `kampf` (`.github/workflows/godot.yml:488, 519`, `tools/godot/kauf_cache.py:59, 213-234, 266`). Erst beim nächsten ohnehin fälligen Umbau an `kampf` mitnehmen.

---

## Struktureller Hinweis (kein Sofort-Fix nötig)
- `godot/kampf/figur.gd` umfasst aktuell **7.801 Zeilen**. Änderungen an `anim.pause()`, `speed_scale`, `tween` und `_idle_wenn_frei()` sollten deshalb immer nur klein und gezielt gegen alle Wechselwirkungen geprüft werden (siehe auch [KOLLISION-UND-TREFFERSTOPP.md](KOLLISION-UND-TREFFERSTOPP.md)).

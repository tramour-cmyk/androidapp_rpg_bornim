# Vorab-Fallen-Check für `claude/hiebe-1h` (Trennung mit / ohne Schild)

**Stand:** 20.12.2026, 15:02 (Berliner Zeit) · **Nur lesend geprüft** (nichts am Spielcode geändert).

## 1. Wie die Trennung heute funktioniert
- **`godot/regeln/ebene.gd`:** Hat tatsächlich **nur eine Form je Figur** (`form.angriffe`), egal ob mit oder ohne Schild.
- **`godot/kampf/figur.gd:4674-4677` (`_ebene_angriff()`):** Die Trennung passiert **erst im Bild** über das Präfix **`SS_`**:
  ```gdscript
  if not reicht.is_empty() and not nm in reicht:
      var eigene: Array = reicht.filter(func(x: Variant) -> bool: return String(x).begins_with("SS_") == _ss())
      var aus: Array = eigene if not eigene.is_empty() else reicht
      nm = String(aus[randi() % aus.size()])
  ```

## 2. Drei konkrete Fallen beim Einbau von `P1_AttackA/B/C` (inkl. Fix)

1. **Schildkämpfer rücken anders heran (`godot/regeln/ebene.gd:688`):**
   - `ebene.gd:688` nimmt über `maxf(l, ...)` die **schlechteste (kürzeste) Reichweite aller** Bewegungen in `form.angriffe` (*„die Bewegung, die am wenigsten reicht, entscheidet“*).
   - Ist auch nur einer von `P1_AttackA/B/C` kürzer als `SS_SwordAttack1/2/3`, **verschiebt das den Standplatz auch für Schildkämpfer!**
   - **Fix:** Vorher Reichweite von `P1_AttackA/B/C` gegen `SS_SwordAttack1/2/3` prüfen – oder in `ebene.gd:688` (wo der Abstand gerechnet wird) nach Schild-Flag filtern (`SS_` vs. `P1_`).

2. **Altes `"Hieb"` mischt sich wieder rein (`godot/kampf/figur.gd:4675`):**
   - Wenn `not _ss()`, liefert `String(x).begins_with("SS_") == false` sowohl `P1_Attack*` **als auch** das alte `"Hieb"`, solange `"Hieb"` in `reicht` steht.
   - **Fix:** In `figur.gd:4657-4661` ohne Schild direkt aus `["P1_AttackA", "P1_AttackB", "P1_AttackC"]` wählen **und** in `figur.gd:4675` bei `not _ss()` `"Hieb"` ausschließen (sobald `P1_AttackA` existiert).

3. **Mit Schild bleibt alles sauber, wenn Präfix `P1_` gilt:**
   - Weil `P1_AttackA/B/C` **nicht** mit `SS_` beginnen, schließt `figur.gd:4675` (`begins_with("SS_") == true`) sie im Schildkampf automatisch aus.
   - Einzige Bedingung: `P1_AttackA/B/C` **nie** mit `SS_` benennen und Falle 1 (`ebene.gd:688`) beachten.

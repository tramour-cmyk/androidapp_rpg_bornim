# W3: Effekte roh gegen gedämpft (Messung & Vergleich)

**Stand:** 20.12.2026, 17:13 (Berliner Zeit) · **Filme:** `C:\Bornim\probe_kampf\w3\w3_effekte_vergleich.mp4` (11,80 s, Telegram `5900`) + **Mittelweg Nacht & Tag:** `C:\Bornim\probe_kampf\w3\w3_mittelweg_nacht_tag.mp4` (9,60 s) · **Status:** Aktualisiert nach 0d (nicht abgenommen).

## Messweg
- **Szene & Skript:** `C:\Bornim\probe_kampf\godot_proj\w3_film.gd` (Godot 4.7.2, Vulkan Forward+, Kamera `z = 4,2 m`, `FOV = 38°` → `0,536 cm/px`).
- **Punktlichter:** Alle `Light3D`-Knoten beim Laden der Roh-Szenen direkt per `find_children("*", "Light3D", true, false)` ausgelesen (`C:\Bornim\probe_kampf\w3\w3_messung.json`).
- **Sichtbare Funkengröße:** Bounding-Box aller Pixel mit Luminanz `> 0,12` im Peak-Bild oberhalb des Bodens (`y = 60..360`), multipliziert mit `0,536 cm/px` (Python/PIL-Nachmessung direkt auf `w3\peaks\parade_waffe.png` und `parade_funken.png`).

## 1. Punktlichter (`Light3D`) in den 7 Szenen

| Effekt | Szene | Knotenname / Pfad | Typ | `light_energy` | `omni_range` |
|---|---|---|---|---:|---:|
| `brennend` | `reeboo_vfx/effects/burning.tscn` | `Light` | `OmniLight3D` | 1,80 | 4,00 m |
| `vergiftet` | `reeboo_vfx/status_effects/poisoned.tscn` | `Light` | `OmniLight3D` | 0,80 | 3,00 m |
| `betaeubt` | `reeboo_vfx/status_effects/shocked.tscn` | `Light` | `OmniLight3D` | 1,60 | 3,50 m |
| `blutend` | `reeboo_vfx/status_effects/bleeding.tscn` | *(keins)* | – | – | – |
| `verlangsamt` | `reeboo_vfx/status_effects/chilled.tscn` | *(keins)* | – | – | – |
| `parade_waffe` | `reeboo_vfx/effects/parry_block.tscn` | `Light` *(im Spiel schon entfernt)* | `OmniLight3D` | 7,00 | 5,00 m |
| `parade_funken` | `reeboo_combat/effects/impacts/hit_parry_sparks.tscn` | `Light` *(im Spiel schon entfernt)* | `OmniLight3D` | 0,00 *(animiert)* | 1,79 m |

## 2. Sichtbare Größe der Parade-Funken (in cm, Peak-Bild)

| Effekt | Heute (`werte.json`) | Gedämpft (Vorschlag) | Visuelle Sichtung |
|---|---|---|---|
| `parade_waffe` (`groesse: 0.12`) | **117,9 × 117,9 cm** *(Glint-Stern)* | *(unverändert, `96,5 × 96,5 cm` bei anderer Stern-Drehung)* | Großer weicher Lichtstern um den Funkenkern |
| `parade_funken` (`groesse: 0.5` → `0.22`) | **85,8 × 89,0 cm** | **38,1 × 34,8 cm** | **Korrektur meines Audits:** `parade_funken` heute ist visuell **kleiner** als `parade_waffe` (nicht 4× größer); bei `0.22` entsteht ein knackiger, kompakter 38-cm-Funkenschauer |

## 3. Visuelle Sichtung der Peak-Bilder (`C:\Bornim\probe_kampf\w3\peaks\`)
- **`vergiftet`:** Größter Stil-Gewinn! Links grelles Neon-Grün mit grünem Boden-Lichtschein; rechts düsteres, mattes Moosgrün ohne Boden-Lichthof.
- **`klingenspur`:** Links (`energie: 0.9`, `body_alpha: 0.7`) hell-weiß flächig; rechts (`energie: 0.35`, `body_alpha: 0.35`) dezenter, matter Stahl-/Lufthauch (Signatur 3).
- **`parade_waffe` / `parade_funken`:** Beide klar lesbar; `parade_funken` mit `groesse: 0.22` wirkt erwachsen und dezent.

## 4. Fertiger Vorschlag für `tools/sim444/werte.json` *(nicht selbst eingetragen)*

```json
"klingenspur": {"art": "spur", "pfad": "res://addons/reeboo_trails/presets/steel_slash.tres", "farbe": [0.75, 0.74, 0.70, 0.45], "energie": 0.35, "breite": 0.85, "shader": {"body_alpha": 0.35, "edge_width": 0.05}},
"parade_waffe_funken": {"art": "teilchen", "pfad": "res://addons/reeboo_combat/effects/impacts/hit_parry_sparks.tscn", "lichter": false, "groesse": 0.22, "kampf": {"staerke": 0.55}},
"brennend":    {"art": "teilchen", "pfad": "res://addons/reeboo_vfx/effects/burning.tscn", "lichter": false, "glanz": 0.65, "grau": 0.2, "ton": [0.85, 0.35, 0.12], "hell": 0.85},
"vergiftet":   {"art": "teilchen", "pfad": "res://addons/reeboo_vfx/status_effects/poisoned.tscn", "lichter": false, "glanz": 0.55, "grau": 0.35, "ton": [0.35, 0.58, 0.20], "hell": 0.90},
"blutend":     {"art": "teilchen", "pfad": "res://addons/reeboo_vfx/status_effects/bleeding.tscn", "lichter": false, "glanz": 0.55, "grau": 0.25, "ton": [0.65, 0.06, 0.06], "hell": 0.95},
"betaeubt":    {"art": "teilchen", "pfad": "res://addons/reeboo_vfx/status_effects/shocked.tscn", "lichter": false, "glanz": 0.35, "grau": 0.55, "ton": [0.78, 0.70, 0.45], "hell": 0.75},
"verlangsamt": {"art": "teilchen", "pfad": "res://addons/reeboo_vfx/status_effects/chilled.tscn", "lichter": false, "glanz": 0.55, "grau": 0.30, "ton": [0.55, 0.72, 0.88], "hell": 0.95}
```
*(Hinweis: Damit die 5 Zustands-Dämpfungen im Spiel greifen, muss `godot/kampf/kampf_ui.gd:2786` `_paket_an()` nach `instantiate()` `TrefferFx._daempfe()` bzw. einen öffentlichen Wrapper aufrufen.)*

## Was nicht geprüft ist
- Echte Handy-Framerate mit/ohne die 3 `OmniLight3D` der Zustände, sowie die Wirkung der gedämpften Effekte bei hellem Tageslicht (Lichtung) – hier nur dunkle Testszene.

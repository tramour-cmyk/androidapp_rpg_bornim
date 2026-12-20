# W1: Treffer ohne Schild (Messung & Vergleich)

**Stand:** 20.12.2026, 16:48 (Berliner Zeit) · **Film:** `C:\Bornim\probe_kampf\w1\w1_treffer_vergleich.mp4` (12,47 s, 30 fps, 960×540, `tusche_licht.gdshader`, seitlich auf Hüfthöhe, Klinge & Füße im Bild) · **Status:** Bereit zur Sichtung (nicht abgenommen).

## Messweg
- **Übertragung:** `C:\Bornim\probe_kampf\w1\w1_build_and_measure.py` (Blender 5.2.3, 30 fps), FBX-Import mit `biped_flicken()` und `zauber385.py`-Logik (`BECKEN=bein`) auf `UAL1.glb` → Export `C:\Bornim\probe_kampf\w1\w1_treffer.glb`.
- **Messung (`C:\Bornim\probe_kampf\w1\w1_messung.json`):** Weltkoordinaten der Pose-Bone-Heads auf dem UAL1-Gerüst. Hände (`hand_l`, `hand_r`) am ersten und letzten Bild gegen `P1_IdleCombat` Bild 1; Beckenweg = max. 3D-/XY-Abstand zum Startbild; Fußgleiten = max. horizontale Drift eines Fußes während Bodenkontakt (`z <= min_z + 0,04 m`), Schwelle `> 3,0 cm` = ja.

## Messtabelle (alle 10 Bewegungen gegen `P1_IdleCombat`)

| Bewegung | Länge | Beckenweg XY / 3D | Hände Anfang (cm) | Hände Ende (cm) | Füße gleiten (cm) |
|---|---:|---:|---:|---:|---|
| **`P1_GetHitLightFront`** | 0,80 s (25 B.) | 0,074 / 0,075 m | **0,0** | **0,0** | nein (2,2 cm) |
| **`P1_GetHitLightLeft`** | 1,00 s (31 B.) | 0,147 / 0,148 m | **0,0** | **0,0** | leicht (3,4 cm) |
| **`P1_GetHitLightRight`** | 1,00 s (31 B.) | 0,103 / 0,103 m | **0,0** | **0,0** | leicht (4,2 cm) |
| **`P1_GetHitHeavyFront`** | 1,17 s (36 B.) | 0,082 / 0,086 m | **0,0** | **0,0** | ja (29,8 cm, Taumelschritt) |
| **`P2_GetHitLightFront`** | 1,00 s (31 B.) | 0,052 / 0,054 m | 40,5 *(2H-Haltung)* | 41,2 *(2H-Haltung)* | nein (2,7 cm) |
| **`P2_GetHitLightLeft`** | 1,17 s (36 B.) | 0,122 / 0,142 m | 40,6 *(2H-Haltung)* | 40,6 *(2H-Haltung)* | leicht (3,1 cm) |
| **`P2_GetHitLightRight`** | 1,00 s (31 B.) | 0,081 / 0,087 m | 40,6 *(2H-Haltung)* | 40,6 *(2H-Haltung)* | nein (2,8 cm) |
| `Pro_Hit_Chest` | 0,33 s (11 B.) | 0,027 / 0,034 m | 53,5 | 64,1 | nein (0,0 cm) |
| `Pro_Hit_Head` | 0,43 s (14 B.) | 0,026 / 0,026 m | 59,5 | 64,1 | nein (0,0 cm) |
| `Pro_Hit_Stomach` | 0,67 s (21 B.) | 0,190 / 0,195 m | 69,2 | 64,1 | nein (0,0 cm) |

## Visuelle Sichtung (Peak-Bilder in `C:\Bornim\probe_kampf\w1\peaks\`)
- **`P1_GetHitLightFront` (Bild 7), `P1_GetHitLightRight` (Bild 19):** Glaubhaftes Zurück-/Seitzucken, Klinge bleibt frei vom Körper, Füße stehen fest am Bodenkreuz, nahtloser 0,0-cm-Anschluss an `P1_IdleCombat`.
- **`P2_GetHitLightFront` (Bild 19):** Beide Hände liegen sauber zusammen am Griff (echte Zweihand-Haltung), Anfang/Ende in sich konsistent (`40,5–41,2 cm` gegen 1H-Idle).
- **`Pro_Hit_Chest/Head/Stomach`:** Unbewaffnete Haltung, Hände springen 53–69 cm weit weg von `P1_IdleCombat` → für bewaffneten 1H/2H-Kampf klar unterlegen.

## Empfehlung (je 3 Varianten)
- **Einhand ohne Schild (leicht, 3 Varianten):** `P1_GetHitLightFront`, `P1_GetHitLightLeft`, `P1_GetHitLightRight` (+ optional `P1_GetHitHeavyFront` für schwere Treffer, wenn der 30-cm-Taumelschritt auf der Ebene geprüft wird).
- **Zweihand (3 Varianten):** `P2_GetHitLightFront`, `P2_GetHitLightLeft`, `P2_GetHitLightRight`.
- **`Pro_Hit_Chest/Head/Stomach`:** Nicht für 1H/2H-Waffen nutzen (höchstens unbewaffnet).

## Was nicht geprüft ist
- Handgriff mit echter Zweihandwaffe (Axt/Zweihänder) im Film (hier `longsword.glb`), Kollision gegen angreifende Gegner-Kapseln auf der Ebene (`ebene.gd`), sowie `P2_GetHit*` gemessen gegen `P2_IdleCombat` statt `P1_IdleCombat`.

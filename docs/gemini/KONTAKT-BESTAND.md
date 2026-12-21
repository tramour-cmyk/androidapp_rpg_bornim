# G1: Bestandsliste Bewegungen, Waffen & Schilde für allgemeine Kontaktprüfung

**Stand:** 20.12.2026, 21:18 (Berliner Zeit) · **Quellen:** `tools/sim444/werte.json` (`arena.form_je_art`), `godot/regeln/parade_gegner.json`, `C:\Bornim\probe_kampf\eingang\kampf-bewegungen.json`, `godot/kampf/figur.gd` (`koerper()` Z. 5581, `schild_kapseln()` Z. 5800, `stab_kapseln()` Z. 5816, `klingen_kapseln()` Z. 5833, `_waffe_kapseln()` Z. 6887).

---

## 1. Wie Objekte im Code erfasst werden (`figur.gd`)
- **Körper/Glieder (`koerper()`, `figur.gd:5581`):** `kapseln()` aus den Skelett-Knochen jeder Figur (gilt für alle Arten, auch Tiere ohne Waffe).
- **Klingen (`klingen_kapseln()`, `figur.gd:5833-5856`):** `BoneAttachment3D` mit `meta("was")` ≠ Schild/Bogen/Stab/`waffe-im-modell` (Strecke Griff → Spitze aus `klinge_halt()`, Halbmesser aus `regeln/klinge.json` `halbmesser_m` oder zweitkleinster AABB-Achse).
- **Stäbe (`stab_kapseln()`, `figur.gd:5816-5829`):** `BoneAttachment3D` mit `was in STAFFS` oder `was.begins_with("staff")` (Strecke längs Netzkasten-AABB; in `klingen_kapseln()` ausgespart).
- **Schilde (`schild_kapseln()`, `figur.gd:5800-5810`):** `BoneAttachment3D` mit `was.contains("shield")` → Kreuz aus 2 gekreuzten Strecken durch die Scheibenmitte (`_strecke(..., flach=true)`).
- **Waffen im Modell (`was == "waffe-im-modell"` bzw. feste Gegner-Meshes):** `klinge_halt()` gibt `{}` zurück (`figur.gd:5865`); sie werden über `_waffe_kapseln()` (Gegner-Ast) bzw. beim Bau über die Waffen-Meshes/Knochen in `form_je_art` (`schwung`) erfasst.

---

## 2. Bestandsliste je Figur / Art (26 Einträge in `werte.json` `form_je_art`)

### A. Held & Söldner (mit wechselbarer Ausrüstung, `kampf-bewegungen.json`)

| Art / Ausrüstung | Angriffe (gespielt) | Abwehr / Parade / Schild | Treffer | Ausweichen | Waffe / Schild (Knoten) |
|---|---|---|---|---|---|
| **Held 1H + Schild** (`FIGHTER`/`CLERIC`: `longsword`, `mace`, `axe` + `shield`) | `SS_SwordAttack1/2/3`, `SS_ShieldAttack1/2/3`, `Dolch_oben` (gegen niedrig), `Hieb` | `SS_IdleCombat`, `SS_BlockLight`, `SS_BlockMedium1/2`, `SS_BlockHeavy1/2`, `SS_ParryHigh1/2`, `SS_ParryLow`, `SS_ParryLeft/Right` | `SS_GetHitLightFront/Left/Right`, `SS_GetHitHeavyFront` | `Ausweichen` *(Eigenbau)* | `hand_r`: `BoneAttachment3D` (`Waffe` → `klingen_kapseln`); `hand_l`/`lowerarm_l`: `BoneAttachment3D` (`Schild` → `schild_kapseln`) |
| **Held 1H ohne Schild** (`longsword`, `dagger`) | `P1_AttackA/B/C`, `Dolch_oben`, `Hieb` | `P1_IdleCombat`, `P1_Blocked`, `P1_BlockedTief`, `P1_IdleBlock` | `Pro_Hit_Chest/Head/Stomach` *(neu nach W1: `P1_GetHitLight*`)* | `Ausweichen` *(W2 offen)* | `hand_r`: `BoneAttachment3D` (`Waffe` → `klingen_kapseln`); kein Schild |
| **Held 2H** (`greatsword`, `greataxe`, `maul`) | 2H-Hiebe / `Hieb` | `P2_Blocked`, `P2_IdleBlock`, `P2_ParryFront/Left/Right` | `Pro_Hit_*` *(neu nach W1: `P2_GetHitLight*`)* | `Ausweichen` *(W2: `P2_DodgeBackwards`)* | `hand_r`: `BoneAttachment3D` (`Waffe` → `klingen_kapseln`); kein Schild |
| **Held Stab** (`WIZARD`: `quarterstaff`) | `Stab_vor`, `Stab_sprung` | `P2_ParryFront/Left/Right` / `Abwehr` | `Pro_Hit_*` / `Treffer` | `Ausweichen` *(W2-Nachtrag 2: `Wiz_DodgeLeft/Right`)* | `hand_r` (bzw. `hand_l` im Wizard-Set): `BoneAttachment3D` (`stab_kapseln`) |
| **Held Bogen** (`ROGUE`: `shortbow`) | Fernkampf (`Pfeil`); Nahkampf-Fallback `Hieb`/`SS_SwordAttack*` | `Kampfstehen` | `Treffer` | `Ausweichen` | `hand_l`: `BoneAttachment3D` (`bow`, keine Nahkampf-Kapsel) |

### B. Bewaffnete Zweibeiner-Gegner (`parade_gegner.json` & `werte.json`)

| Art / Kit | Angriffe | Parade / Schildblock (`parade_gegner.json`) | Treffer | Ausweichen | Waffe / Schild |
|---|---|---|---|---|---|
| **Goblin (`leder`)** | `Hieb`, `Stich` *(nur eng, `d1d1b8b025`)* | **Schild:** `SS_BlockLight`, `SS_BlockMedium1/2` | `Treffer`, `Treffer2` | `Ausweichen` / `Abwehr` | Krummsäbel (`hand_r`, `klingen_kapseln`) + Holzschild (`hand_l`/`lowerarm_l`, `schild_kapseln`) |
| **Goblin (`helm`)** | `Hieb`, `Stich` *(nur eng)* | **Waffe:** `Abwehr` | `Treffer`, `Treffer2` | `Ausweichen` | **2 Klingen** (`hand_r` + `hand_l`, beide `klingen_kapseln`); kein Schild |
| **Goblin (`kappe`)** | `Hieb`, `Stich` *(nur eng)* | **Waffe:** `P1_IdleBlock` | `Treffer`, `Treffer2` | `Ausweichen` | Handbeil (`hand_r`, `klingen_kapseln`); kein Schild |
| **Goblin-Späher** (`kapuze`/`kappe`/`fell`) | Fernkampf (`Kurzbogen`); Nahkampf `Hieb` | – *(kein Eintrag in `parade_gegner.json`)* | `Treffer` | `Ausweichen` | Kurzbogen (`hand_l`, kein Schild, keine Nahkampf-Klinge) |
| **Goblin-Schamane** (`robe`/`fell`/`beides`) | `Hieb`, Zauber | **Waffe:** `P2_ParryFront`, `P2_Blocked` | `Treffer` | `Ausweichen` | Schamanen-Stab (`hand_l`, `stab_kapseln`) |
| **Kobold (`schild`)** | `Hieb` | **Schild:** `SS_BlockLight`, `SS_BlockMedium1/2` | `Treffer`, `Treffer2` | `Ausweichen` | Waffe (`hand_r`) + Schild (`hand_l`, `schild_kapseln`) |
| **Kobold (`kappe` / `fell`)** | `Hieb` | **Waffe:** `Abwehr` (`kappe`) / `P1_IdleBlock` (`fell`) | `Treffer`, `Treffer2` | `Ausweichen` | Speer/Waffe (`hand_r`, `klingen_kapseln`); kein Schild |
| **Skelett (`schild`)** | `Hieb` | **Schild:** `Abwehr` (ShieldBlock) | `Treffer` | `Ausweichen` | Schwert + Schild (`waffe-im-modell` / Modell-Meshes im Skelett) |
| **Skelett (`schwert` / `speer`)** | `Hieb` | **Waffe:** `Parade` (`kontakt: 0,3 s`) | `Treffer` | `Ausweichen` | Schwert bzw. Speer (`waffe-im-modell` / Modell-Meshes im Skelett) |
| **Hobgoblin-Hauptmann** (`hobgoblin_captain`) | `Hieb` | **Waffe:** `P2_ParryFront`, `P2_Blocked` | `Treffer` | `Ausweichen` | Zweihand-Waffe (`hand_r`); kein Schild |
| **Grottenschrat / Bugbear** (`bugbear`) | `Hieb` | **Waffe:** `P1_IdleBlock` | `Treffer` | `Ausweichen` | Nahkampfwaffe (`hand_r`); kein Schild |
| **Grak (Boss)** | `Hieb` (`greataxe-grak`) | – | `Treffer` | `Zurück` (`Jog_Bwd`) | Großaxt (`hand_r` + `hand_l`, `klingen_kapseln`) |
| **Krogg (Boss)** | `Hieb` (Morgenstern), `Prankenhieb` (linke Pranke, unbewaffnet) | – | `Treffer` | `Ausweichen` | Morgenstern (`hand_r`), Pranke = `koerper()`-Glied |

### C. Unbewaffnete Arten (keine Waffe, kein Schild – nur `koerper()` / Biss / Klaue / Hauer)
Alle diese Arten liefern **nur Körper-/Glied-Kapseln** (`koerper()`), keine `klingen_kapseln()`/`schild_kapseln()`:
- **Wiedergänger (`hemd`/`kette`/`lumpen`):** `Hieb` (Krallen), `Treffer`, `Ausweichen`.
- **Wolf & Grimmzahn:** `Biss`, `Treffer`, `Ausweichen` (`Ausweichen zurück`/`links`).
- **Grabhund (`ghoul`) & Riesenratte (`giant_rat`):** `Biss`, `Sprungbiss`, `Treffer`, `Ausweichen` (`dodgeBackwards` bei Ratte).
- **Riesenspinne (`giant_spider`):** `Biss`, `Bisskette`, `Sprungbiss`, `Treffer`, `Ausweichen`.
- **Wildschwein:** `Hauer`, `Treffer`, `Ausweichen`.
- **Riesen-Hundertfüßer, Riesenegel, Riesenfledermaus, Säureschnecke:** `Biss`, `Treffer` (Schnecke ohne Ausweichweg, Zungen-Angriff `ZUNGE`).

---

## 3. Wichtige Lücken für C1 (Bahnen-Export)
1. **Abwehr-Bahnen fehlen noch in `werte.json`:** `P1_Blocked`, `P1_BlockedTief`, `P1_IdleBlock`, `P2_ParryFront`, `P2_Blocked`, `SS_Block*`, `SS_Parry*`, `Abwehr`, `Parade` – erst wenn C1 deren Objekt-Kapseln (Klinge/Schild) als Bahnen exportiert, kann die Ebene auch **Waffe gegen Waffe** (`parade`) ohne `_stopp_suche` rechnen.
2. **Skelett (`waffe-im-modell`):** Da `klinge_halt()` für `waffe-im-modell` leer ist (`figur.gd:5865`), muss C1 beim Skelett die Schwert-/Speer-/Schild-Kapseln explizit aus den Modell-Meshes/Knochen exportieren.
3. **Goblin `helm` (2 Klingen):** Beide Klingen (`hand_r` und `hand_l`) müssen als 2 Objekte in der Objektliste landen, sonst prüft die Ebene nur die rechte Hand.

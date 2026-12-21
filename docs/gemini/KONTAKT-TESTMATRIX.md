# G2: Allgemeine Testmatrix für `godot/tests/kontakt_matrix.gd`

**Stand:** 20.12.2026, 21:18 (Berliner Zeit) · **Zweck:** Ein schneller, allgemeiner Headless-Matrix-Test in der Ebene (`ebene.gd`), der viele Objekt-Paarungen prüft statt Einzel-Filme je Spezialfall.
**Einziges Prüfkriterium (Chefwort 20.12. & `DESIGN-KAMPF.md` `E3`):** Nach Anwendung von `stopp_p` / `stopp_winkel` / `kontakt_t` darf in **keinem** geprüften Zeitschritt (`dt = 0,015 s`) irgendein fremdes Objekt-Paar (Körper, Waffe, Schild) tiefer als **`2 cm` (`0,02 m`)** ineinander stecken. Keine Feinjustierung unter 2 cm!

---

## 1. Kern-Matrix (Dimensionen & Paarungen)

| Block | Figur A (aktiv) | Bewegung A | Figur B (Ziel / Nachbar) | Haltung B | Abstände / Lagen | Ziel-Paarungen |
|---|---|---|---|---|---|---:|
| **M1: Dreierlage Goblin** *(Pflichtlage Chef 20.12.)* | Goblin `helm`, `leder`, `kappe` (in der Mitte) | `Hieb`, `Stich` | Held `FIGHTER` (vorn) + 2 Nachbar-Goblins (links & rechts) | Held: `SS_IdleCombat`, `SS_BlockMedium1`, `P1_Blocked`; Nachbarn: `Kampfstehen` | Nachbar-Abstand `0,85 / 1,00 / 1,15 m`; Ziel-Abstand `0,90 / 1,10 m` | 36 |
| **M2: Held mit Söldner nebeneinander** | Held `FIGHTER` (`longsword`+Schild), `FIGHTER` (1H ohne Schild), `WIZARD` (`quarterstaff`) | `SS_SwordAttack1..3`, `P1_AttackA..C`, `Stab_vor` | Gegner vorn (Goblin / Skelett / Wolf) + Söldner links/rechts daneben | Ziel: `Kampfstehen`, `Abwehr`, `Parade`, `SS_BlockMedium1`; Söldner: `SS_IdleCombat` | Söldner-Abstand `0,85 / 1,05 m`; Ziel `0,95 / 1,20 m` | 48 |
| **M3: Schild gegen Schild & Klinge gegen Schild** | Held `FIGHTER` (Schild), Goblin `leder`, Kobold `schild`, Skelett `schild` | `SS_SwordAttack1`, `SS_ShieldAttack1`, `Hieb`, `Stich` | Held `FIGHTER` (Schild), Goblin `leder`, Skelett `schild` | `SS_BlockLight`, `SS_BlockMedium1`, `SS_BlockHeavy1`, `Abwehr` | Abstand `0,80 / 1,00 / 1,20 m` | 36 |
| **M4: Waffe gegen Waffe (Parade)** | Held 1H/2H, Goblin `helm`/`kappe`, Skelett `schwert`/`speer`, `hobgoblin_captain` | `P1_AttackA/B`, `Hieb`, `Stich` | Held 1H/2H, Goblin `kappe`, Skelett `schwert`, `hobgoblin_captain` | `P1_Blocked`, `P1_BlockedTief`, `P1_IdleBlock`, `P2_ParryFront`, `Parade` | Abstand `0,90 / 1,10 m` | 30 |
| **M5: Groß & Klein / Unbewaffnet (Biss, Pranke, Niedrig)** | Wolf, Riesenratte, Riesenspinne, Riesenegel, Grak, Krogg | `Biss`, `Sprungbiss`, `Hieb`, `Prankenhieb` | Held `FIGHTER` (mit & ohne Schild), Söldner | `SS_IdleCombat`, `P1_IdleCombat`, `P1_BlockedTief` | Abstand `0,75 / 1,00 / 1,30 m`; auch 2 Wölfe nebeneinander (`0,85 m`) | 24 |
| **M6: Körper gegen Körper (Schritt, Vorstoß, Ausweichen, Drehung)** | Held, Goblin, Wolf, Grak | Vorstoß (`heran`), Rückweg, Ausweichen, Drehung um `±90°` | Nachbar-Figur in Weg-Richtung | stehend (`Kampfstehen`) | Start-Abstand `0,60 / 0,80 / 1,00 m` | 16 |

**Gesamtumfang:** ~**190 Paarungen** (deckt alle 5 Objekt-Kombinationen ab: `Waffe/Waffe`, `Waffe/Schild`, `Schild/Schild`, `Waffe/Körper`, `Körper/Körper`).

---

## 2. Prüf-Ablauf & Ausgabeformat
1. **Reiner Ebenen-Durchlauf (headless, ohne 3D-Rendering):** Läuft direkt auf `ebene.gd` + `werte.json`.
2. **Laufzeit-Ziel:** **< 5 Sekunden** gesamt für alle ~190 Paarungen (auf CI und lokal).
3. **Ausgabe:**
   - Zusammenfassung: `KONTAKT_MATRIX: <ok>/<gesamt> bestanden, max_tief=<x.x> cm (Grenze 2.0 cm), Dauer=<s.s> s`.
   - Bei Verstoß (`tief > 0.02 m`): exakt eine Zeile pro Fall: `FAIL <Block> <ArtA>:<BewA> gegen <ArtB>:<HaltB> d=<m> -> <ObjA>/<ObjB> bei t=<s.sss> tief=<cm>`.
4. **Sichtprobe nach grünem Matrix-Test:** Nur **ein** kurzer Kontrollfilm (G4: Dreierlage Goblin + Held/Söldner + Schildblock, ≤ 15 s) als Beweis, dass das 3D-Bild den Stopp der Ebene 1:1 zeigt.

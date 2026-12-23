# Arenakampf-Inventur: Spielersicht → Design-Stil → Technik

**Stand:** 21.12.2026, 18:02 (Berliner Zeit) · **Prüfbasis:** `origin/main` (`1675e0997c`) · **Modus:** Rein lesend · **Maßstab:** `docs/DESIGN-STIL.md` (Signatur 1–3, Richtung, 3-Varianten-Pflicht, A–D, Klang) & `docs/DESIGN-KAMPF.md`.

---

## 1. Lücken-Check aus Spielersicht (erste 10 Sekunden Arenakampf)
- **Stark umgesetzt:** Düstere Bornim-Signatur (`tusche_licht.gdshader`, Licht aus Quellen, matter Stahl/Leder), lebendige Kulisse (`kampf_effekte.gd` Bodennebel `mist.gdshader` + gedämpfte Lichtschächte `dust_motes`, `emission_energy = 0.14`), saubere 3-stufige Blut-Option (`werte.json:805`: Aus / Dezent `0,6 / 0,4` / Deutlich `1,35 / 1,8`), keine bunten Pokémon-Blitze (alle Paket-VFX gedämpft und ohne teure Punktlichter, `treffer_fx.gd:7-8`).
- **Spürbare Lücken in den ersten 10 Sekunden:**
  1. **Durchschwingen auf `main` noch nicht für Schild & Treffer aktiv:** In `godot/regeln/waffen_stopp.json` (auf `origin/main`) ist aktuell **nur `parade`** eingetragen (`an: "klinge"`). Bei Schildblock und Körpertreffer schwingen Waffen auf `main` noch durch (der fertige Umbau `schild`/`treffer` liegt erst auf `claude/kontakt-ebene`).
  2. **Monotonie bei Schuss, Treffer & Gegner-Paraden:** Held mit Bogen hat genau **1** Schussbewegung (`schuss_held.json:6`: `Schuss_ganz`), `Treffer` wechselt teils nur zwischen 2 Fassungen (`figur.gd:483`), und mehrere Gegner-Kits haben nur **1** Parade-Clip (`parade_gegner.json`: `goblin:helm/kappe`, `kobold:kappe/fell`, `bugbear`, `skeleton`).
  3. **Schild-Parade-Varianz gegen Bosse:** Selbst auf `claude/kontakt-ebene` wählt der Held gegen Grak fast immer `SS_ParryLeft` (wenig optische Abwechslung).
  4. **Kleine Treffer-Wucht-Lücke:** Kein kurzer **Hitstop** (30–50 ms Freeze-Frame bei schwerem/kritischem Treffer) und kein dezenter **Kameraruck** bei kritischen Treffern / Boss-Schlägen; Blut-Tropfen (`blood_hit`) sind sauber gedämpft, aber Wucht-Treffer (Keule/Hammer) und Axt-Schläge haben noch nicht alle ihre abgenommenen Varianten aktiv.
  5. **Ferne Schützen drücken Kamera klein:** `_rand_kamera()` (`kampfort.gd:1204-1260`) zoomt im Spielerzug bis `0,8` heraus, um ferne Schützen ins Bild zu pressen (Muss-Punkt (8) offen).

---

## 2. Animationen: Ist-Zustand vs. Kauf-Bestand & 3-Varianten-Pflicht (`DESIGN-STIL.md:67`)

| Bereich | Ist-Zustand im Code (`held_kampf.py`, `parade_gegner.json`, `schuss_held.json`) | 3-Varianten-Pflicht (`DESIGN-STIL.md:67`) |
|---|---|---|
| **Held 1H mit Schild (Angriff)** | `SS_SwordAttack1..3` (`held_kampf.py:129`) | **Erfüllt (3)** |
| **Held 1H ohne Schild (Angriff)** | `P1_AttackA..C` (`held_kampf.py:245`) | **Erfüllt (3)** |
| **Held Schildblock / Parade** | `SS_BlockLight/Medium1/2/Heavy1/2`, `SS_ParryHigh1/2/Low/Left/Right` (`held_kampf.py:127-128`) | **Erfüllt (>3)** |
| **Held 1H Parade ohne Schild** | `P1_Blocked`, `P1_BlockedTief` (`held_kampf.py:245, 383`) | **Nur 2** (hoch/tief; keine 3. Variante) |
| **Held Treffer (ohne Schild)** | `Pro_Hit_Chest`, `Pro_Hit_Head`, `Pro_Hit_Stomach` (`held_kampf.py:24`) – im Code teils `Treffer`/`Treffer2` (`figur.gd:483`) | **Bestand da (3)**, im Code teils nur 2 aktiv |
| **Held Ausweichen** | `Pro_Dodge_Left`, `Pro_Dodge_Right` (`held_kampf.py:25`) | **Nur 2** (links/rechts; kein 3. Ausweichen z. B. zurück) |
| **Held Tod** | `Pro_Death01`, `Pro_Death02` (`held_kampf.py:24`) | **Nur 2** (3. Sterbe-Variante fehlt) |
| **Held Bogen-Schuss** | `Schuss_ganz` (`schuss_held.json:6`) | **Nur 1** (fällt bei mehreren Schüssen sofort auf) |
| **Held Stab-Angriff** | `Stab_vor`, `Stab_sprung` (`mass_2188.gd`, `PROJEKTPLAN.md:70`) | **Nur 2** (3. Variante fehlt) |
| **Gegner-Paraden (`parade_gegner.json`)** | `goblin:leder` & `kobold:schild` (3× `SS_Block*`); `goblin:helm`, `goblin:kappe`, `kobold:kappe`, `kobold:fell`, `bugbear`, `skeleton:*` (**nur 1!**); `grak`/`shaman` (2× `P2_*`) | **Lücke:** 6 Gegner-Kits haben nur **1** Parade-Clip (`P1_IdleBlock` / `Abwehr` / `Parade`) |

*(Hinweis Kaufbestand `C:\Bornim\Kaufmodelle`: `ANIMSET 1 HANDED MELEE WEAPON`, `ANIMSET 2 HANDED MELEE WEAPON`, `ANIMSET BOW ARROW`, `ANIMSET WIZARD`, `UAL Pro` & `UAL2` liegen alle lokal vor – z. B. bereits getestete `W1`-Treffer, `W2`-Ausweichen inkl. `DodgeLeft/RightWizard` und `Magier Baustein B` warten auf Übernahme nach „Kampf fertig“.)*

---

## 3. Effekte (VFX) & Klang – dosiert nach `DESIGN-STIL.md`

### Tatsächlich verbaut (`werte.json:776-820`, `treffer_fx.gd`, `kampf_effekte.gd`)
- **Spuren (R3 `Weapon_Motion_Trails`):** `klingenspur` (`steel_slash`, gedämpft `[0.86, 0.84, 0.78]`), `pfeilspur` (`arrow_streak`), `luftzug` (`dash_wind`), `goldspur` nur für `EPIC`/`DIVINE` (`werte.json:812` – **100 % Signatur 3**!).
- **Treffer / Parade / Krit (R1 `Combat Mega` + R4/R7 `REEBOO`):** `blut`/`biss_blut` (nur matte dunkle `Droplets`, `Splash`/`Mist`/`Blobs` entfernt, `werte.json:782-783`), `parade`/`parade_funken`, `funken`/`klirren`, `kritisch`/`krit_funken`, `staubschlag`/`wuchtschlag` (50 % Variation via `fx.alternativen`, `werte.json:813-816`).
- **Zustände (`werte.json:799-803`):** `burning`, `poisoned`, `bleeding`, `shocked`, `chilled`.
- **Atmosphäre (`kampf_effekte.gd`):** 4-Lagen-Bodennebel `mist.gdshader` + `dust_motes` (ohne Lichter, `emission_energy = 0.14`).
- **Klang:** Echte CC0-Aufnahmen, 3-Varianten-Pflicht + Raumhall je Kampfort (`DESIGN-STIL.md:261-271`), aber Stahl-auf-Stahl-Paradeklang (Werkstatt `W4-KLANG-STAHL-AUF-STAHL.md`) noch nicht ins Spiel übernommen.

### Sinnvolle, zurückhaltende Ergänzungen aus `Kaufmodelle`
1. **Abgenommene Axt-Spur (16, `slash_heavy_crescent` in Stahlgrau umgefärbt, `LISTE-EFFEKTE.md:107, 111`):** Steht als abgenommen in der Liste, fehlt noch in `werte.json`. Passt zu Graks schwerer Kriegsaxt ohne Grelligkeit.
2. **Gedämpfter Aufprall-Staub bei Boss-Schlägen (Krogg/Grak) & Wildschwein-Ansturm (`R7 footstep_dust` / `dust_impact`):** Unterstreicht Gewicht rein über erdigen Staub (matt, keine leuchtenden Ringe).
3. **Echter Stahl-auf-Stahl-Paradeklang (`W4`):** Schärft das Treffer-/Parade-Gefühl sofort ohne jedes FPS-Risiko.

### Bewusst weglassen („zu Pokémon / Arcade“, Verstoß gegen `DESIGN-STIL.md:48, 53`)
- Alle bunten/neonfarbenen `Stylized_VFX_Pack_3`- & `Combat_Mega`-Säulen, Regenbogen-/Anime-Hiebe, Wirbel-/Kreuzhiebe (`LISTE-EFFEKTE.md:109`).
- `stun_stars` (Cartoon-Sterne über dem Kopf → bei `shocked` bleiben).
- Jegliche zusätzlichen Punktlichter in VFX-Szenen (bleiben wegen A56-Bildrate strikt entfernt, `treffer_fx.gd:7-8`).
- Flächen-Telegraphs („rote Boden-Kreise wie im MMO“) bei Gegner-Schlägen (widerspricht realistisch-düsterer Lesbarkeit über Haltung/Ausholen).

---

## 4. Treffen, Blocken, Kollision (`waffen_stopp.json`, `figur.gd`, `ebene.gd`)
- **Auf `origin/main`:** `waffen_stopp.json` stoppt **nur** bei `parade` (`an: "klinge"` gegen `P1_Blocked` / `P1_BlockedTief`). Bei **Schildblock** und **Treffer** fehlt der Eintrag auf `main` noch (auf `claude/kontakt-ebene` bereits gelöst & für Grak abgenommen).
- **Bekannte offene Reste (belegt in `AUSTAUSCH.md:14, 16, 17`):**
  1. Nach dem Heldenhieb steht die Klinge 1 Bild (17 ms) 10–18 cm im Goblin (Überblendung links → Grundhaltung rechts).
  2. `schwung_2012` auf `claude/kontakt-ebene`: `Goblin:helm` „Stich“ schneidet in 8/36 engen Dreier-Lagen 2–3 cm in einen Kumpel (`ebene.gd:1582` Fallback `[best]`).
  3. **D6 (`DESIGN-STIL.md:132`, kein Durcheinanderlaufen):** Auf der Ebene durch `ebene.gd` Kollision/Umgehen sauber geregelt (`ablesen_2188` grün).

---

## 5. Top 5 Hebel (sortiert nach Wirkung / Aufwand, KISS)

| Rang | Hebel | Fundstelle | Konkreter Fix-Vorschlag | Stil-Check (`DESIGN-STIL.md`) |
|---|---|---|---|---|
| **1** | **Live-Kontakt-Stopp (`schild` + `treffer`) auf `main` bringen** | `godot/regeln/waffen_stopp.json` (`origin/main`: nur `parade`) | Den abgenommenen Stand von `claude/kontakt-ebene` (nach Klärung `schwung_2012`) mergen + 17-ms-Rückblend-Durchstich nach Heldenhieb fixen (`figur.gd`). | **100 % Kern-Stil:** macht jeden Block & Treffer sofort greifbar, null Arcade-Blinken. |
| **2** | **3-Varianten-Lücken bei Gegner-Paraden & Bogen schließen** | `godot/regeln/parade_gegner.json` (6 Kits mit nur 1 Clip), `godot/regeln/schuss_held.json:6` (nur 1 Clip) | Aus `ANIMSET 1H/2H` & `BOW ARROW` je 2 weitere Clips (z. B. `P1_Blocked` + `P1_IdleBlock` + `Abwehr`; 2. Bogen-Schuss/Tempo-Variante) eintragen. | **Pflicht (`Z. 67`):** bricht sofort die sichtbare Wiederholung im Kampf. |
| **3** | **Kurzer Hitstop (35 ms) + Stahl-auf-Stahl-Klang (`W4`)** | `godot/kampf/figur.gd` (Aufschlag-Moment), `docs/gemini/W4-KLANG-STAHL-AUF-STAHL.md` | Bei kritischem Treffer & schwerer Parade 30–40 ms Animations-Halt + `W4`-Stahlklang-Varianten einbinden (0 FPS-Kosten). | **Erwachsen & wuchtig:** spürbares Gewicht ohne bunte Effekte (`Z. 53, 263`). |
| **4** | **Stahlgraue Axt-Spur (16) & Boss-Aufprallstaub nachziehen** | `tools/sim444/werte.json:807-819`, `docs/LISTE-EFFEKTE.md:107, 111` | Bereits abgenommene Axt-Spur `slash_heavy_crescent` (stahlgrau entfärbt, matt) + `staubschlag` bei Krogg/Grak/Wildschwein in `werte.json` `fx` eintragen. | **Signatur 3 konform:** matt/erdig, kein Glanz außer Gold/Feuer/Magie (`Z. 48`). |
| **5** | **Kamera „Schütze am Rand“ (Muss-Punkt 8)** | `godot/kampf/kampfort.gd:1204-1260` (`_rand_kamera`) | Kernrahmung (≤ 6 m) + antippbarer Rand-Pfeil statt auf `0,8` herauszuzoomen (Vorlage bereits in `VORLAGEN-MUSS-PUNKTE.md` Punkt 5). | **Lesbarkeit & Tiefe:** Figuren bleiben groß und bedrohlich im Bild (`Z. 54, 57`). |

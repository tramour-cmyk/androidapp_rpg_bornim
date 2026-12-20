# Kampf-Audit: Arenakampf-Inventur (Spielersicht → Design-Stil → Technik)

**Stand:** 20.12.2026, 16:32 (Berliner Zeit) · **Geprüfter Stand:** `origin/main` (`3d484c40aa`) · **Status:** Verifiziert (jeder Fund mit Datei + Zeile belegt).
**Maßstäbe:** `docs/DESIGN-STIL.md`, `docs/DESIGN-KAMPF.md`, `CLAUDE.md`.

---

## 1. Lücken-Check aus Spielersicht (erste 10 Sekunden)
- **Wucht & Durchschwingen:** Beim Schildblock und bei Körpertreffern schwingen Waffen noch sichtbar durch Schild und Körper durch, weil `waffe_stoppt()` bisher nur für Kobold/Goblin gegen Helden-1H-Parade konfiguriert ist (`godot/regeln/waffen_stopp.json:4`).
- **Abwechslung:** Mit Schild (`SS_`) sind 3 Schwerthiebe da; **ohne Schild** (1H/2H) schlägt der Held noch mit dem alten Eigenbau `"Hieb"`, zuckt bei Treffern einförmig (`SS_GetHitLightFront` bzw. `"Treffer"`) und weicht im Ebenen-Modus immer identisch am Ort aus (`"Ausweichen"`).
- **Lesbarkeit & Klang:** Kamera (`godot/daten/kampfkamera.json`) und Blut-Stufen (`Aus / Dezent / Deutlich`, `tools/sim444/werte.json:805`, `godot/kampf/treffer_fx.gd:147-153`) sind sauber umgesetzt. Eine Waffenparade klingt aber noch wie ein Schildblock (`block`), ohne eigenen Stahl-auf-Stahl-Klang (`godot/daten/klang/kampfklang.json:47`).
- **Atmosphäre / „kein Pokémon“:** Licht, Bodennebel und Lichtschächte (`godot/kampf/kampf_effekte.gd`) passen zur Signatur. Die 5 Zustands-VFX (`brennend`, `vergiftet`, `blutend`, `betaeubt`, `verlangsamt`) werden jedoch in `godot/kampf/kampf_ui.gd:2786` **roh und ungedämpft** instanziiert (weder `lichter: false` noch `TrefferFx._daempfe()`), was bunte Arcade-Optik und Handy-FPS-Verlust riskiert.

---

## 2. Animationen: Ist-Zustand vs. Kauf-Bestand (3-Varianten-Pflicht, `DESIGN-STIL.md:67`)

| Bereich | Läuft aktuell (`origin/main`) | Eigenbau / Kauf-Lücke | 3-Varianten? |
|---|---|---|---|
| **Held Angriff (Schild)** | `SS_SwordAttack1–3` (`figur.gd:4678-4681`) | Kaufpaket (`SWORD&SHIELD`) | **Ja (3)** |
| **Held Angriff (1H o. Schild / 2H)** | Fallback `"Hieb"` (`figur.gd:4674`), gegen flache Gegner `Dolch_oben` (`dolch_kampf.py:11`) | Alter Eigenbau (`held_kampf.py:23`); `1HANDED`/`2HANDED`-Hiebe ungenutzt *(1H-Hiebe in Arbeit auf `claude/hiebe-1h`)* | **Nein (1)** |
| **Held Angriff (Stab)** | `Stab_vor`, `Stab_sprung` (`stab_kampf.py:16`, `figur.gd:4701-4706`) | Kaufpaket (`2HANDED`), nur 2 statt 3 | **Nein (2)** |
| **Held Parade (ohne Schild)** | 1H: `P1_Blocked` / `P1_BlockedTief`; 2H: `P2_ParryFront/Left/Right` + `P2_Blocked` (`figur.gd:6578-6588`) | 1H nur 1 Variante je Höhe | **Nein (1H: 1, 2H: 2)** |
| **Held Treffer (`hurt()`)** | Schild: `SS_GetHitLightFront` / `SS_GetHitHeavyFront` (`figur.gd:6861`); o. Schild: `"Treffer"` (`figur.gd:6900`) | `SS_GetHitLightLeft/Right` & `Pro_Hit_Chest/Head/Stomach` sind in `held_kampf.py:24,128` gebacken und in `figur.gd:533-534` live geladen, aber **nie aufgerufen** | **Nein (1)** |
| **Held Ausweichen (`dodge()`)** | Ebenen-Modus: immer `"Ausweichen"` (`figur.gd:6926-6941`) | Alter Eigenbau; `Pro_Dodge_Left`/`Pro_Dodge_Right` (`held_kampf.py:25`) bereits geladen, ungenutzt | **Nein (1)** |
| **Held Tod (`die()`)** | Immer `"Tod"` (`figur.gd:7304-7324`, `Tod2..4` nur für `side == "FOES"`) | Alter Eigenbau; `Pro_Death01/02` (`held_kampf.py:24`) & `Sturz_*` (`sturz_kampf.py:16-20`) vorhanden | **Nein (1)** |
| **Gegner Angriff / Treffer** | Zweibeiner meist `"Hieb"` (`figur.gd:4722`); Treffer max. 2 (`Treffer`/`Treffer2`, `figur.gd:6900-6903`); Tod bis 4 + Ragdoll (`figur.gd:7306-7326`) | Zweibeiner-Hiebe & Treffer unter 3 Varianten | **Teils** |

---

## 3. Effekte (VFX) & Klang – dosiert nach `DESIGN-STIL.md`
- **Gut gelöst:** `blut` / `biss_blut` (mattes Dunkelrot, ohne Scheiben, `Aus/Dezent/Deutlich`), `staubschlag`, `parade`, `parade_waffe`, `funken`, `nebel`, `staub` (gedämpft, ohne Punktlichter). Alle Kampfklänge (`arrow`, `bite`, `block`, `hit_*`, `miss`, `swing*`) haben **3 Varianten × 4 Raumhall-Fassungen**.
- **Lücken:**
  1. **Zustands-VFX ungedämpft:** `werte.json:797-803` hat kein `lichter: false` / keine Dämpfung, **und** `kampf_ui.gd:2786` instanziiert Zustandsszenen roh ohne `TrefferFx._daempfe()`.
  2. **Stahl-Signatur (`DESIGN-STIL.md:48`):** `klingenspur` (`werte.json:779`: `energie: 0.9`, `body_alpha: 0.7`) leuchtet zu stark für matten Stahl; `parade_waffe` (`groesse: 0.12`, `werte.json:786`) wird per `alternativen` (`werte.json:815`) zu 50 % durch `parade_funken` (`groesse: 0.5`, 4× größer) ersetzt.
  3. **Sinnvoll ergänzen:** Gedämpfter `R7 footstep_dust` bei schwerem Ansturm (Keiler, Grak, Krogg) + eigener **Metall-Paradeklang** (3 Varianten).
  4. **Bewusst weglassen („zu Pokémon/arcade“):** Anime-/Regenbogen-Trails, Wirbel-/Kreuzhiebe, Frost-/Gift-/Heilig-Säulen, `stun_stars`, grelle AoE-Bodenringe.

---

## 4. Treffen, Blocken, Kollision (`ebene.gd`, `figur.gd`, `waffen_stopp.json`, D6)
- `kampfort.gd:2438, 2455, 2463` ruft `waffe_stoppt()` für `"treffer"`, `"schild"` und `"parade"` auf, aber `waffen_stopp.json:4` enthält nur `"parade"` für `kobold`/`goblin` gegen `P1_Blocked`/`P1_BlockedTief`.
- **Verifizierter Bug in `_stopp_suche()` (`figur.gd:6782`):** Nutzt `z.klingen_kapseln()`, das laut `figur.gd:6840` Gegnerwaffen **nicht kennt** (liefert `[]`). Bei gegnerischer Parade (z. B. Skelett pariert Helden) greift der Stopp daher nie, selbst wenn `"held"` in `waffen_stopp.json` steht.
- **Prüfpunkt D6 (`DESIGN-STIL.md:132`):** Auf 2D-Ebene (`ebene.gd:365-402`, `frei_fuer`/`stellung_frei`, 4 Zwischenstufen) sauber eingehalten; offenes Durchdringungsrisiko liegt im 3D-Waffenschwung bei Schildblock, Treffer und Gegnerparade.

---

## 5. Top 5 Hebel (Wirkung/Aufwand, verifiziert inkl. Fix & Stil-Check)

1. **`waffe_stoppt()` für Schildblock, Treffer & Gegner-Parade freischalten (+ Bugfix `figur.gd:6782`)**
   - **Fund:** `godot/regeln/waffen_stopp.json:4` + `godot/kampf/figur.gd:6782` (`z.klingen_kapseln()`).
   - **Fix:** In `figur.gd:6782` `z._waffe_kapseln()` statt `z.klingen_kapseln()` aufrufen. In `waffen_stopp.json` `"parade"` um `"P2_ParryFront/Left/Right"`, `"P2_Blocked"` und `"held"`/`"skelett"` erweitern; `"schild"` (`an: "schild"`, `halt_s: 0.08`, Rückprall) und `"treffer"` (`an: "koerper"`, kurzer Hitstop `halt_s: 0.05`) ergänzen.
   - **Stil-Check:** Erfüllt `E3` (`DESIGN-KAMPF.md:21`), sofort mehr Wucht ohne neue Effekte.

2. **Zustands-VFX über `TrefferFx` dämpfen & Punktlichter abschalten**
   - **Fund:** `tools/sim444/werte.json:797-803` + `godot/kampf/kampf_ui.gd:2786` (instanziiert roh ohne `_daempfe()`).
   - **Fix:** In `werte.json:797-803` `"lichter": false` sowie Dämpfung (`glanz: 0.25–0.35`, `grau: 0.5–0.7`, gedeckte `ton`-Werte) setzen; in `kampf_ui.gd:2786` nach `instantiate()` `TrefferFx._daempfe(zname, fx, TrefferFx.eintrag(zname))` aufrufen (bzw. öffentliche Wrapper-Methode `TrefferFx.daempfe()`).
   - **Stil-Check:** Konform zu `DESIGN-STIL.md:48, 53, 85` (düster, matt, Handy-FPS).

3. **Bereits geladene Treffer- & Ausweich-Varianten des Helden anschließen (0 Blender-Aufwand)**
   - **Fund:** `godot/kampf/figur.gd:6861, 6900, 6927` (und Sperr-Check `figur.gd:2141`); Animationen `SS_GetHitLightLeft/Right`, `Pro_Hit_Chest/Head/Stomach`, `Pro_Dodge_Left/Right` sind via `held_kampf.py:24-25, 128` und `figur.gd:533-534` bereits im `AnimationPlayer`.
   - **Fix:** In `hurt()` (`figur.gd:6861`) für leichte Schild-Treffer aus `["SS_GetHitLightFront", "SS_GetHitLightLeft", "SS_GetHitLightRight"]` rotieren; ohne Schild (`figur.gd:6900`) aus `["Pro_Hit_Chest", "Pro_Hit_Head", "Pro_Hit_Stomach"]` (Fallback `"Treffer"`) und in `figur.gd:2141` `or String(anim.current_animation).begins_with("Pro_Hit_")` ergänzen. In `dodge()` (`figur.gd:6927`) für den Helden aus `["Pro_Dodge_Left", "Pro_Dodge_Right", "Ausweichen"]` rotieren.
   - **Stil-Check:** Erfüllt `DESIGN-STIL.md:67` (3-Varianten-Pflicht) ohne neue Assets.

4. **Stahl-Klingenspur & Waffen-Paradefunken auf Signatur 3 zügeln**
   - **Fund:** `tools/sim444/werte.json:779` (`klingenspur`: `energie: 0.9`, `body_alpha: 0.7`) und `werte.json:786, 815` (`parade_waffe` 0.12 vs. Alternative `parade_funken` 0.5).
   - **Fix:** `klingenspur` auf `energie: 0.35`, `body_alpha: 0.35`, `farbe: [0.75, 0.74, 0.70, 0.45]` dämpfen. Für `parade_waffe` eine eigene kleine Alternative `parade_waffe_funken` (`groesse: 0.22`, `staerke: 0.5`) statt `parade_funken` (`0.5`) eintragen.
   - **Stil-Check:** Wahrt `DESIGN-STIL.md:48` (Stahl bleibt matt; nur Gold/Feuer/Magie leuchten).

5. **Waffen-Parade-Klang (Stahl auf Stahl) in 3 Varianten ergänzen**
   - **Fund:** `godot/daten/klang/kampfklang.json:47` kennt nur `BLOCK -> block` (Schild), keinen eigenen Paradeklang.
   - **Fix:** 3 echte Metall-auf-Metall-Aufnahmen (`parry_1..3.wav`, inkl. Raumhall `cave/hall/room/tavern`), in `kampfklang.json` als `"PARRY": "parry"` eintragen und bei Waffenparade statt `block` auslösen.
   - **Stil-Check:** Erfüllt `DESIGN-STIL.md:263-270` (echte Aufnahmen, 3 Varianten, Raumklang).

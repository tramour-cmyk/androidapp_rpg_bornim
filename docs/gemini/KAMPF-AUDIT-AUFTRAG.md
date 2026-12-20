# Prüfauftrag: Arenakampf-Inventur (Spielersicht → Design-Stil → Technik)

**Stand:** 20.12.2026, 15:39 (Berliner Zeit) · **Modus:** **Rein lesend** (kein Konflikt mit Claude / Spielcode!).
**Empfohlenes Modell:** **Gemini Neon Medium** in einer **neuen Conversation**.
**Verbindliche Maßstäbe:** [docs/DESIGN-STIL.md](../DESIGN-STIL.md) (besonders Signatur `Z. 46–48`, Richtung `Z. 52–58`, 3-Varianten `Z. 60–72`, Effekte `Z. 84–85`, A–D `Z. 91–133`, Klang `Z. 261–274`), `docs/DESIGN-KAMPF.md`, `CLAUDE.md`.

---

## Oberste Prämisse (Chef 20.12., 15:37)
- **Erwachsene, etwas düstere Fantasy – kein Nintendo, kein Pokémon!**
- **Nicht bunt und grell**, sondern **dosiert** die richtigen Effekte an der richtigen Stelle (Stahl, Leder, Stein bleiben matt; **nur** Gold, Feuer und Magie glänzen/leuchten).
- Gekaufte VFX-Pakete (`Godot_Combat_VFX_Mega_Pack`, `Weapon_Motion_Trails_Godot`, `REEBOO_Stylized_VFX`, `Stylized_Status_Effects_VFX`) **nur** vorschlagen, wenn sie gedämpft, realistisch-düster und Handy-tauglich sind (Bildrate vorher bedenken, `DESIGN-STIL.md:85`).

---

## Prüfschritte (in genau dieser Reihenfolge!)

### 1. Lücken-Check aus Spielersicht (zuerst!)
- Was fällt einem Spieler in den ersten 10 Sekunden eines Arenakampfs auf?
- Prüfpunkte: Wucht & Treffer-Feedback, Lesbarkeit von Angriff/Parade/Block, Durchschwingen, Abwechslung, Kamera, Tempo, Blut-Stufe (`Aus / Dezent / Deutlich`), Atmosphäre/Licht.

### 2. Animationen: Ist-Zustand vs. Kauf-Bestand
- Welche Angriffe, Paraden, Treffer, Ausweich- und Sterbebewegungen laufen *wirklich* im Code (Held **und** Gegner)?
- Wo stecken noch alte Eigenbauten statt unserer **62 gekauften `ANIMSET`-Bewegungen**?
- Wo ist die **3-Varianten-Pflicht** (`DESIGN-STIL.md:67`) erfüllt – und wo fehlt sie?

### 3. Effekte (VFX) & Klang – dosiert nach `DESIGN-STIL.md`
- Was ist im Kampf heute *tatsächlich* verbaut (Funken, Blut, Staub, Trails, Trefferblitze, Zauber, Klänge)?
- Welche **zurückhaltenden, erwachsenen** Effekte aus `C:\Bornim\Kaufmodelle` würden ein konkretes Gefühl verbessern (ohne bunte Grelligkeit!)?
- Welche gekauften Effekte sollte man **bewusst weglassen** („zu Pokémon/arcade“)?

### 4. Treffen, Blocken, Kollision (`ebene.gd`, `figur.gd`, `waffen_stopp.json`)
- Wo greift `waffe_stoppt()` heute (Parade / Schildblock / Treffer)?
- Wo schwingen Waffen noch sichtbar durch Körper oder Schilde?
- Prüfen gegen Prüfpunkt `D6` (`DESIGN-STIL.md:132`: Figuren laufen nicht durcheinander).

### 5. Ergebnis (kurz & umsetzbar, KISS!)
- **Bericht unter `docs/gemini/KAMPF-AUDIT-ERGEBNIS.md`** – keine Textwüste!
- **Top 5 Hebel** nach Wirkung/Aufwand sortiert, **jeder Fund mit Datei + Zeile + konkretem Fix-Vorschlag** und kurzem Stil-Check („passt zu `DESIGN-STIL.md`?“).

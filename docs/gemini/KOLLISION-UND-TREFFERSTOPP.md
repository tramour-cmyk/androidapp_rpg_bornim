# Konzept & Stabilitätsprüfung: Sichtbarer Waffenkontakt, Trefferstopp & Abprall

**Stand:** 19.12.2026, 20:53 (Berliner Zeit) · **Rolle:** Zweitprüfer-Entwurf für Claude (noch nichts umgesetzt, keine Code-Änderungen)

## Kurzfassung
Die 2D-Regeln im Kampf bleiben unangetastet. Trotzdem müssen Klingen weder bei einem Treffer durch den Körper noch bei Block/Parade durch Schild oder Parierklinge schwingen. Ein großer Teil der Grundlage existiert bereits in `godot/kampf/figur.gd` – es fehlt vor allem die **visuelle Reaktion auf der Angreifer-Seite** ab dem ohnehin bekannten Aufschlag-Zeitpunkt `lands`.

---

## 1. Ist-Zustand im Code (Belege)
- **Kapseln sind schon vorhanden:**
  - `kapseln()` (`godot/kampf/figur.gd:5534`)
  - `schild_kapseln()` (`godot/kampf/figur.gd:5800`)
  - `stab_kapseln()` (`godot/kampf/figur.gd:5816`)
  - `klingen_kapseln()` (`godot/kampf/figur.gd:5833`)
- **Abstandsplanung läuft nur vorab gegen ein stilles Ziel:**
  - `hieb_plan()` (`godot/kampf/figur.gd:5930`) berechnet vor dem Schlag den Standabstand (`HIEB_TIEF = 0.02`, Z. 4894; `HIEB_KOERPER_LUFT = 0.02`, Z. 4895).
  - `_hieb_plan_merk()` (`godot/kampf/figur.gd:5910-5922`) merkt sich diesen Plan gegen das Ziel in Ruhe und übergibt an Z. 5921 den Parameter `hindernis` **nicht** (anders als `_bite_plan` in Z. 3329, das `hind` bereits übergibt).
- **Ausgang ist vor dem Aufschlag bekannt:**
  - `godot/kampf/kampfort.gd:2437, 2451, 2454` kennt bereits `lands` und unterscheidet sauber zwischen `hurt()` (Treffer), `abwehr()` (Schildblock), `pariert()` (Waffenparade) und `dodge()` (Ausweichen).
- **Vorhandene Effekte & Techniken:**
  - Funken an Rüstung/Waffe: `TrefferFx.fuer_anlass("streifer")` (`godot/kampf/kampfort.gd:2913, 2927`).
  - Rückwärtsspielen per negativer Geschwindigkeit: bereits genutzt in `godot/kampf/figur.gd:5161, 7109`.
  - Gezieltes `anim.pause()`: bereits genutzt in `godot/kampf/figur.gd:6531, 6715`.

---

## 2. Vorgeschlagene Lösung (3 Stufen, KISS)

Alle Zeitwerte gehören in eine Datendatei unter `godot/regeln/` (keine festen Zahlen im Code, gemäß `CLAUDE.md`).

### Stufe 1: Bei **Treffer** – kurzer Trefferstopp + Rückzug statt Durchschwung
- Beim Kontakt (`lands`) die Angriffs-Animation des Angreifers kurz anhalten (`anim.pause()` für `hitstop_s`, z. B. 0,06–0,09 s).
- Danach die restliche Durchschwung-Bahn **nicht** bis zum Ende durch den Körper ziehen, sondern mit kurzer Überblendung in `Kampfstehen` / `_back_home` zurückführen.
- Optional: nur wenn `dies == false`, einen noch kürzeren Stopp am Ziel **vor** der Trefferreaktion – bei Tod/Sturz niemals verzögern.

### Stufe 2: Bei **Block oder Parade** – Stopp + Rückwärts-Abprall
- Beim Kontakt (`lands`) die Angriffs-Animation kurz einfrieren (`abprall_halt_s`, z. B. 0,05 s) – zusammen mit dem bestehenden Funken-/Klangpunkt (`TrefferFx`, `kampfort.gd:2913, 2927`).
- Danach die Angriffs-Animation **rückwärts** (`custom_speed < 0`, analog `figur.gd:5161, 7109`) für `abprall_s` zurückspielen und weich in `Kampfstehen`/`SS_IdleCombat` bzw. `_back_home` überblenden.
- Ergänzend prüfen, ob `_hieb_plan_merk()` (`figur.gd:5921`) bei Block/Schild den bereits existierenden Parameter `hindernis` (`hieb_plan()`, Z. 5930) mitgeben sollte.

### Stufe 3 (optional später): Live-Kapsel-Kontaktpunkt
- Falls Einzelbilder nach Stufe 1–2 bei bestimmten Waffen noch sichtbaren Verschnitt zeigen, die schon vorhandenen `klingen_kapseln()` gegen `schild_kapseln()`/`kapseln()` im kurzen Fenster um `lands` prüfen, um den exakten Einfrier-Moment zu bestimmen (statt nur `lands` zu verwenden).

---

## 3. Verträglichkeits- und Stabilitätsprüfung

| Bereich | Risiko / Konflikt | Lösung / Grenze |
|---|---|---|
| **2D-Kampfregeln** | Keine Änderung an Trefferchance, Schaden, KI oder Rundenfolge. | Rein visuell auf dem `AnimationPlayer` der Figur. |
| **Globale Zeit (`Engine.time_scale`)** | Würde Kamera, UI, Audio, Partikel und andere Kämpfer mit einfrieren. | **Nicht verwenden** – nur gezielt `anim.pause()` / `anim.play()` am Angreifer. |
| **`_held_schlag()`-Tween (`figur.gd:5132-5141`)** | **Kritische Stelle:** `tween.tween_interval(bl)` läuft fest über die *volle* Animationslänge `bl`; `_back_home()` und `busy_ms` hängen daran. | Wenn die Animation beim Kontakt pausiert, rückwärts gespielt oder gekürzt wird, muss der Übergang zu `_back_home()` daran angepasst werden (sonst friert die Figur zu lange ein oder läuft vorzeitig los). |
| **Bestehende `anim.pause()`-Stellen (`figur.gd:6531, 6715`)** | Kollision, wenn gleichzeitig `abwehr()` (`halte_ms`) oder `_biss_halt` pausiert/fortsetzt. | Hitstop/Abprall primär auf der **Angreifer-Seite** halten; Wachen gegen `down`, `liegt_lage != ""` und laufende Wechsel (`String(anim.current_animation) == hn_spiel`). |
| **`speed_scale`-Resets (`figur.gd:1321, 1379`)** | `_play()` setzt `anim.speed_scale = 1.0`. | Rückwärts-Abprall über `custom_speed` in `anim.play(nm, blend, -faktor)` lösen (wie Z. 5161, 7109), nicht über `speed_scale`. |
| **Grafik-Signatur (`docs/KURZ-SIGNATUR.md`)** | Kein Licht ohne Quelle, kein Glanz außer Gold/Feuer/Magie, Tuschelinie mitgezeichnet. | Voll verträglich; nur vorhandene Funken (`TrefferFx`) nutzen, kein Shader-/Filter-Eingriff. |
| **Zusammenspiel mit `P1_Blocked`** | Wenn `P1_Blocked` erst beim Kontakt zurückfedert, muss auch der Angreifer dort stoppen. | Beide passen exakt zusammen: `P1_Blocked` = Verteidiger-Seite, Stufe 1–2 = Angreifer-Seite. |

---

## 4. Bekannte Lücken / Vor Umsetzung prüfen
1. **Schlägt die Klinge *vor* `lands` schon in den Schild/Körper?** Wenn ja, reicht Einfrieren ab `lands` allein nicht – dann braucht es vorher `hieb_plan(..., hindernis)` oder Stufe 3.
2. **Einzelbild-Nachweis nötig:** Mindestens ein Film für (a) Treffer, (b) Schildblock und (c) `P1_Blocked`-Parade, mit Standbild exakt bei `lands` und 0,1 s danach.
3. **Sonderfall `ohne_hieb` / `SS_WalkBackwards` / Gegner-Hiebe:** Diese Lösung gilt zuerst für `_held_schlag()` (Held); für Gegner-Nahkampf (`_gob_schlag` u. ä.) nach demselben Muster prüfen.

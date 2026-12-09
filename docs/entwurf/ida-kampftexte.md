# Ida Kampftexte: Bestand und Plan (2188.4)

Ida, 09.12., 17:10. Auftrag: Chef 09.12., 17:03 (Thread „Ida Kampftexte“), Funde (1) (3) (5) (6) (8) bei „Kampf lesbar“ in PROJEKTPLAN 2.3. Stand: `main` b86697d. Nichts geändert außer dieser Datei.

## Was die Arena heute tut (Beleg im Code)

- **Reihen gibt es weiter.** Jede Figur hat einen Platz vorn oder hinten (`place.x`), die Startpunkte kommen aus diesen Plätzen (`arena.gd` `start_punkt`). Hinten ist gedeckt, solange vorn ein Freund steht (`mars.gd` 1015 `_covers`, 1711). Ungunst von hinten an einem Freund vorbei, außer Stangenwaffe (`mars.gd` 1717, 1732), und die Bogenregel vorn (`mars.gd` 1714) gelten weiter. „Wechsel“ bietet die andere Reihe an (`kampf_ui.gd` 1178–1204); der Tausch tauscht auch die Punkte in der Ebene (`mars.gd` 1552–1558).
- **Neu ist die Reichweite.** Nahkampf erreicht jeden Gegner, zu dem der Weg frei ist; versperrt ist er, wenn ein anderer Gegner auf der Strecke steht (`arena.gd` 280–300 `frei`, `erreichbar`). Dann meldet der Kampfbericht `[kl.nicht_heran]` (`kerbbild.gd` 741). „Nur die vordere Reihe“ gilt nicht mehr.
- **Schüsse:** zusätzlich Ungunst, wenn ein Gegner nah beim Schützen steht (`arena.gd` 376–381); kein Tipp nennt das.

## Bestand je Fund

**(1) Handbuch „zwei Reihen“.** Quelle `STORY-BRS-ANLEITUNG.md` 45 `[1267.handbuch.kampf]`: „Gekämpft wird in zwei Reihen, vorn und hinten; jeder Gegner steht nah, mittel oder fern.“ Im Spiel steht der Absatz noch nicht (siehe (5)). Urteil: Der Satz stimmt zum Code (Reihen, Deckung, Wechsel). Es fehlt, dass ein anderer Gegner den Weg versperren kann; der Absatz sagt nur „mit einer Nahkampfwaffe geht er dazu heran“.

**(3) Tipps Angriff und Wechsel.**
- Im Spiel heute auch mit Kerben die alten Tipps: Angriff `Tips.ATTACK` (`marstips.gd` 6, `[870.14.tip.angriff]`, ohne Ring-Satz), Wechsel `Tips.PLACE` (`marstips.gd` 12) „Ein halber Zug: danach bleibt noch ein Schlag.“, das ist mit Kerben falsch (`kampf_ui.gd` 1135, 1139).
- `[1267.tip.angriff]` (`STORY-BRS-KAMPF.md` 215): „Nahkampf erreicht nur die vordere Reihe, solange dort jemand steht“ ist in der Arena falsch (siehe oben). Der Rest stimmt: Ungunst von hinten, Bogenregel, „Ein Tipp auf den Gegner genügt …“, Ring.
- `[1267.tip.wechsel]` (`STORY-BRS-KAMPF.md` 214) stimmt zum Code: andere Reihe, Tausch mit Freund, hinten gedeckt, Platztausch kostet den freien Schritt (`kerbe.gd` 910–917), Waffenwechsel nichts (`kerbe.gd` 931).

**(5) Handbuch mit Kerben nicht im Spiel.** `godot/daten/texte.json` „anleitung“ „teile“ Nr. 6 ist `[870.15.kampf]` (alter Kampf: „Wechsel … ein halber Zug“, „Abwehr“). `[1267.handbuch.kampf]` und `[1267.handbuch.kerben]` fehlen; laut Quelle ersetzen sie `[870.15.kampf]` „mit dem Schalter des Kerbensystems“. Der Satz in Klammern „[Wie viel du davon siehst, hängt an deiner Wahrnehmung und am Spähen.]“ darf rein: Ansage lesen ist gebaut (`kerbe.gd` 118 `lesestufe`, genutzt in `kampf_ui.gd` 745). Platzhalter `{arena.kerbe_weg_schritte}` (3), `{kerbe.gold_ab_stufe}` (4), `{kerbe.gold_unter_leben|prozent}` (50 %) löst `menue.gd` 1978 `platzhalter` schon.

**(6) schalter_1001.** Heute 4 Fehler, nicht nur einer (Ausgabe unten). Zwei Ursachen, beide im Test:
1. Das Erklärfenster des ersten Kampfs mit Kerben (Kampf lesbar E2, `kampf_ui.gd` 358–360, bleibt bis zum Tipp) steht von Anfang an; solange es steht, sind die Schalter weg. Der Test wartet darauf vergeblich.
2. Zeile 64 `ui.tip.visible = false` schließt seit 785.15 nichts mehr (`kampf_ui.gd` 354), Urteil b in `tests-sichtung.md` 61.
Probe am Rechner mit beidem behoben (Fenster mit `ui.tip_schliessen()` schließen wie `kampf_lesbar.gd` 153; Zeile 64 `ui.tip_schliessen()`): alle 7 Prüfungen ok, keine gestrichen.

**(8) Prüfliste.** `docs/entwurf/t313-kerben.md` 17: „Wie 313.3, aber vorher die Haltung Wehr wählen“. Seit Chef 09.12., 12:47 heißt der Oberbegriff „Reaktion“. `godot/daten/pruefliste.json` wird daraus gebaut, nicht im Repo.

**tips_536** (Fund melden): auf `main` schon angepasst (`tips_536.gd` 83 `ui.tip_schliessen()`, 6783c42) und grün (`TIPS_536 0 Fehler`). Er erwartet aber beim langen Druck auf Angriff `Tips.ATTACK`; wird (3) gebaut, muss er den neuen Text erwarten.

**Neuer Fund (melden, nicht beheben):** `[870.15.tasche]` im Handbuch (Teil 34) „Ein Trank im Kampf kostet den Zug.“ ist mit Kerben falsch (`[1267.tip.tasche]`: eine Kerbe, nicht den Zug).

## Plan

1. **(8)** Ein Wort: „die Haltung Wehr“ → „die Reaktion Wehr“. Nur Doku.
2. **(6)** Test schalter_1001: Erklärfenster schließen, dann Zeile 64 `ui.tip_schliessen()`. Alle Prüfungen bleiben.
3. **(1) und (3) Texte**, als Bild alt/neu an den Chef, Einbau erst nach Abnahme:
   - `[1267.tip.angriff]`, nur der erste Satzteil neu. Vorschlag: „Nahkampf erreicht jeden Gegner, zu dem der Weg frei ist, und hat von hinten an einem Freund vorbei Ungunst, außer mit Stangenwaffen.“ / EN „Melee reaches any foe with a clear way to it, and from the back past a friend it is at disfavor, except with polearms.“
   - `[1267.handbuch.kampf]`, ein Satzteil dazu. Vorschlag: „… mit einer Nahkampfwaffe geht er dazu heran, wenn kein anderer Gegner im Weg steht.“ / EN „… closing in first with a melee weapon, unless another foe stands in the way.“ „Zwei Reihen“ bleibt, weil es stimmt.
   - `[1267.tip.wechsel]` unverändert aus der Quelle.
4. **(5) und (3) Einbau:** in `texte.json` „anleitung“ statt Teil 6 mit Kerben die zwei Absätze `[1267.handbuch.kampf]` und `[1267.handbuch.kerben]`, ohne Kerben `[870.15.kampf]` wie heute (Feld je Teil, Auswahl in `menue.gd` `anleitung_teile`). Tipps Angriff und Wechsel mit Kerben aus `texte.json` „kerben“ wie schon die Tasche (`kampf_ui.gd` 1135, 1139). tips_536 erwartet dann den neuen Angriffstext. Quelle `STORY-BRS-*` mit Abnahme nachtragen.
5. `tools/t logik` mit Ausgabe, Projektplan je Fund, nach Wort des Chefs auf `main`.

Nicht angefasst: `figur.gd`, `kampfort.gd`, `ebene.gd`, Lagetests, `logik.txt` (Emil). `kampf_ui.gd` ändere ich nur an den zwei Knöpfen.

## Ausgabe

```
$ godot --headless -s res://tests/schalter_1001.gd   (main b86697d)
FEHLER Schalter stehen, wenn nichts wartet
ok     Ring offen: Würfel, Tempo weg
FEHLER Ring zu: Schalter wieder da
ok     Urteil des Rings steht: Schalter weg
FEHLER Urteil weg: Schalter wieder da
ok     Hinweis steht: Schalter weg
FEHLER Hinweis weg: Schalter wieder da
Schalter 1001: 4 Fehler

Probe (Kopie, Fenster geschlossen, tip_schliessen):
tip offen: true | Jeder Zug gibt dir drei Kerben, drei leere Plätze
ok ×7, Schalter 1001: alles richtig

$ godot --headless -s res://tests/tips_536.gd   (main b86697d)
TIPS_536 0 Fehler
```

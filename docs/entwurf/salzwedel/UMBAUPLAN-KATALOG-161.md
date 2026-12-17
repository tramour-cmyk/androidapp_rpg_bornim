# Umbauplan 161: zwei Kataloge als einzige Quelle (Salzwedel, 17.12.)

Auftrag 174 (Chef 17.12., 07:27 „dann mach das doch“; 08:03 „Erledige jetzt 174“). Ziel (Chef 16.12., 17:02): „am Schluss haben wir halt einen Katalog für Dinge, die leben und einen Katalog für Dinge, die nicht leben“. Nur gelesen, nichts umgebaut. Grundlage: Ökonom 13.12. (`docs/entwurf/oekonom/DATEN-EINE-STELLE.md`), Rostock 16.12. (`/mnt/project-files/rostock/bericht.md`); Zeilen am Stand main f8478f3 nachgesehen.

## Ziel in einem Satz
`figuren.json` (lebt) und `gegenstaende.json` (lebt nicht) werden von Hand gepflegte Quellen, ein Eintrag je Kennung. Regeln für alle bleiben in `werte.json`. Spiel, Bestiarium, Laden, Beute, Simulation und Tests lesen nur über zwei Leser: `Katalog` (`skripte/katalog.gd`) und `FigurenKatalog` (`regeln/figurenkatalog.gd`). Beute bei Figuren steht nur als Kennung, die auf `gegenstaende.json` zeigt. Gemessene Maße hängen als eigene Datei am Figurenkatalog (nur das Messwerkzeug schreibt sie).

## Leser und ihre Umstellung

### A. Gegenstände (`gegenstaende.json`, Leser `Katalog`)
Heute liest `Katalog` nur Preis, Stufe, Last, Zustand (Leser in brs_held, tragkraft, abnutzung, beute, laden, halt, heldfigur, sprache, spiel).

| Leser heute | Wert | Umstellung |
|---|---|---|
| `sprache.gd:75` DINGE (Code) + `texte.json` dinge | Name, Text | Name/Text aus Katalog; vorher Katalognamen auf Homers sichtbare Fassung setzen (Healing Potion, Kostbarer Heiltrank, Brandflasche, Marke 870.15). DINGE löschen. |
| `tabellen.gd` items() aus `texte.json` dinge | Dinge für Kampf/Beute | aus Katalog |
| `held.json` grundformen (Flags, preis/ab_stufe) | Regelflags | alle Felder samt `grundform_reihe` in den Katalog (siehe Schritt 1); `BrsHeld.daten().grundformen` bleibt bis 4b als Hülle, aus dem Katalog befüllt (aufruf.gd:177 liest sie) |
| `brs_held.gd:498` WAFFE_GRUPPE (Code) | Waffengruppe | Feld `gruppe` je Waffe; WAFFE_GRUPPE bleibt bis 4b als Hülle aus dem Katalog (kampfort.gd:2923 liest sie) |
| `geschichte.gd:61–63` SHOP_STOCK, OSRIC_STOCK, HERBALIST_STOCK | Ladenbestand | aus Katalog `bezug` (gleicher Inhalt, Ökonom geprüft); vorher figuren.py:467 und Tests reparatur_35, knopf_bild_842, pim_verband_842 auf `bezug` umstellen, dann Konstanten löschen |
| `spiel.gd:735` KAMPF_TASCHE + `werte.json` kampftasche | Kampftasche | Feld `kampftasche` je Ding; Regelteil (Wirkung für alle) bleibt in werte.json |
| `werte.json` tragkraft.last_art | Last | Feld `last` je Ding (Regel Tragkraft bleibt) |
| `tragen.gd:14,16`, `ladenschirm.gd:565` | Tragart, Wirkungstext | Felder je Ding |
| `werte.json` wirtschaft.preise, zerlegen.teile (deutsche Namen) | Preise Simulation, Tierteile | Kennungen statt Namen; `sim444/sim.py` liest Preise aus dem Katalog; „Spinnendrüse“/„Giftdrüse“ dabei klären |

### B. Figuren (`figuren.json`, Leser `FigurenKatalog`)
Heute erzeugt `tools/figuren.py --katalog` die Datei im Bau aus den alten Stellen; das Spiel liest nur Name, Gruppe, Hintergrund, Gebiet (Bestiarium). Umstellung schrittweise (Schritt 0): Handquelle `tools/figuren/figuren.json`; der Bau erzeugt die Spieldatei weiter aus Handquelle plus noch nicht umgezogenen alten Quellen; je Schritt wechseln Felder von „erzeugt“ zu „gepflegt“; reines Kopieren erst in Schritt 7.

| Leser heute | Wert | Umstellung |
|---|---|---|
| `brs.gd` monster(), kennung() aus `werte.json` monster/kennungen (Schlüssel `Wolf`/`wolf`) | Stufe, Leben, Schutz, Angriff, Schaden, Name, Gruppe | `Brs.monster()` liest aus `FigurenKatalog`, Schlüssel nur Kennung `wolf`; Aufrufer bleiben gleich |
| `tabellen.gd:28–45` monsters() aus monsterregeln + wirtschaft.beute | Sonder, Typ, Immun, Gold, Beute | aus Katalog `beute` (siehe unten) |
| `beute.gd` kampfbeute() monsterregeln.einzelstueck | Einzelstücke | aus Katalog `beute.einzelstueck` |
| `lohn.gd:97` m.loot | Beute fällt | bleibt, Quelle ist tabellen.gd |
| `aufruf.gd:131–150` JUNGWOLF, LEIBWACHE (Code-Ersatz) | Begleiter | nur Katalog, Ersatz löschen |
| `streuner.gd:17–23`, `figur.gd:47, 64`, `kampfort.gd:54` | Jäger/Lauerer, Vierbeiner, Maßstab im Modell (ART_GROESSE dire_wolf 1,75 = Faktor gegen den Wolf, gleich `kaufwolf.py:28` GROESSE; ergibt 2,45 m in arena.hoehe_je_art, kein Widerspruch) | Feld `massstab` je Figur, Bau und Spiel lesen es; Code-Tabellen löschen; Größe bleibt wie heute (Chef 16.12., 15:14 „den lassen wir so, wie er ist. Das ist jetzt unser Grimmzahn.“) |
| `figur.gd:31–91` Kits/Felle, godot.yml:475–486, `<art>-info.json` | Varianten | Katalog `varianten`; Bau liest dort |
| `kampfklang.json` stimme/monster_fx/ruhelaut + `figur.gd:1621` RUHE_LAUT, `klang.gd:1074` TIERLAUT | Klang | Verweise im Katalog; Code-Listen löschen |
| `mars.gd` WISSEN_GEGEN (Zeile 3258), Sonderwirkungen in mars.gd | Vorsicht, Sonder | Text als Textmarke im Katalog; Wirkung bleibt Regel |
| `leute.json`, `kartenblatt.json` leute, `leute.gd:152–166` DORFTIERE | Leute, Dorftiere | Katalog Reiter leute/dorftiere; Bau-Cache (`kauf_cache.py:68`) auf den Katalog |
| `ebene.gd:274`, `arena.gd:109/119` arena.hoehe/kapsel/form_je_art | Maße der Ebene | Gemessenes als Anhang des Figurenkatalogs (eigene Datei `figuren_gemessen.json`, nur vom Werkzeug geschrieben, mit Herkunft), gelesen über `FigurenKatalog.mass()`; `form_je_art` fehlt im Katalog heute ganz (Rostock) |
| `figur.gd:12–13` HERO_R/HERO_REACH, `arena.gd:14–21` = `kampfort.gd:27–49` | doppelte Maße | einmal in werte.json arena (Regel), Code liest dort |
| Held/Söldner: `held.json` Völker, arena.hoehe_volk, `testmodus.gd:270` = `tabellen.gd:17` = `probe.gd:13` Namen | Held je Volk/Herkunft/Statur | eigener Reiter `held` (je Volk, Herkunft), Söldnernamen einmal; Schurke-Herkunft (figur.gd:4755 Herumtreiber gegen brs_kampf.gd:20 Jägerkind) dabei entscheiden |

Simulation (`tools/sim444/sim.py`) und Tests lesen dieselben Kataloge, sonst läuft die Rechnung wieder auseinander.

## Reihenfolge (Fassung 4, 17.12.; Funde in PRUEFUNG-161.md)
Für jeden Schritt gilt:
- Vorher/nachher-Abzug der Werte als JSON (Tabellen.lade, Brs.monster, Brs.begleiter je Kennung, Läden, Felder, die das Bestiarium liest) muss gleich sein; dazu Kerntest und spielstand_test.
- Prüfer und Erzeuger (`figuren.py`, `figurenpruefung.py`, `gegenstaende.py`, commit-pruefung.py) und betroffene Tests im selben Commit mitziehen, sonst wird Bau oder Commit-Haken rot.
- Kennungen bleiben unverändert (Spielstand speichert sie).
- Kampfdateien = `godot/kampf/*` (figur.gd, kampfort.gd, aufruf.gd …), `godot/regeln/ebene.gd`, `arena.gd`, `mars.gd`, werte.json arena/kerbe: vor „Kampf fertig“ nicht anfassen, außer Lesepfad bleibt gleich.

0. **Grundlage.** Abzugswerkzeug bauen (Godot headless) und Vorher-Abzug ziehen. Handquelle `tools/figuren/figuren.json` wird die Figurenquelle; der Bau erzeugt die Spieldatei weiter daraus plus alten Quellen (kein Einfrieren auf einmal, sonst fehlen dem Bestiarium schwaeche/staerke/gebiete/rolle). `tools/figurenbilder.sh:27` mitziehen. `figuren.py` und `figurenpruefung.py` zu einem Prüfer zusammenlegen.
1. **Gegenstände** (Tabelle A, dazu kampftraenke, wirtschaft.ausruestung, welt.heilung, einzelstuecke, rezepte; held.json grundformen mit allen Feldern und `grundform_reihe`). Vorher fehlende Tierteile anlegen, Preise klären (Chef), `gegenstaende.py` neue Spalten erlauben. WAFFE_GRUPPE und `daten().grundformen` bleiben bis 4b als Hülle aus dem Katalog; `mars.gd` liest kampftraenke weiter auf demselben Weg. Werkzeuge mit grundformen/Preisen mitziehen (tools/sim444/*, `tools/draufsicht_2188.py`).
2a. **Beute im Spiel**: Feld `beute` im Figurenkatalog (Kennungen), Spiel liest dort, Simulation bleibt alt. Abzug gleich.
2b. **Beute in der Simulation**: erst nach Chefwort zum Beute-Widerspruch; gewollte Wertänderung, neuer Ausgleich.
3. **Leute und Dorftiere.** `leute.json` bleibt Bauquelle der Modelle (Bau-Cache `kauf_cache.py:68`), der Katalog verweist nur darauf.
4a. **Monster ohne Kampfdateien**: brs.gd (monster, kennung, begleiter mit merkmale.rudel), tabellen.gd, Klang; Simulationswerkzeuge (sim, glut, glut2, handgemenge, abstand_2170 …) mit.
— nach „Kampf fertig“ —
4b. **Monster in Kampfdateien**: figur.gd (Kits, VIERBEINER, ART_GROESSE als Feld `massstab`, RUHE_LAUT), kampfort.gd ART_SIZE, aufruf.gd JUNGWOLF/LEIBWACHE, mars.gd WISSEN_GEGEN und Sonderwirkungen, streuner.gd, Kit-Bau; Hüllen WAFFE_GRUPPE und grundformen auflösen. Grimmzahn bleibt so groß wie heute (Chef 16.12., 15:14).
5. **Gemessenes und Tabellen je Art**: arena (hoehe, kapsel, form, angriffe, gang, fern, reichweite, schussweite), kerbe.tempo_gegner/lesen, absichten.je_art und grund_je_art, fx.monster → nach Kennung; Test katalog_kampf_2188 mit.
6. **Held und Söldner.**
7. **Aufräumen**: Bau kopiert die Figurenquelle nur noch; Zuordnung Name→Kennung (kennungen.art) erst entfernen, wenn grep keinen Zugriff über den deutschen Namen mehr zeigt.

Größe (Vermutung, nicht gemessen): 0–2 je ein mittlerer Thread, 3, 4a, 4b je ein großer, 5 groß und riskant.

## Widerspruch Beute: Spiel gegen Simulation
- **Spiel**: Gold aus `werte.json` wirtschaft.beute nach Art (`tabellen.gd:37`), Dinge aus monsterregeln.beute nach Kennung (`tabellen.gd:44`): Wolf Heiltrank 0,12, Fleisch 0,6, Wolfsfell 0,45; dazu Funde nach Stufe und Einzelstücke (`beute.gd`). Alle 18 Beute-Kennungen gibt es in `gegenstaende.json` (geprüft).
- **Simulation**: liest nur wirtschaft.beute (`sim.py:850`): Gold und Tränke, „Tierteile nur noch über Zerlegen“; Tierteile über wirtschaft.zerlegen mit deutschen Namen und Formel „nie nichts, Ausbeute nach Jagd“ (`sim.py:865`).
- **Regel**: `docs/regeln/fortschritt-und-handwerk.md` 23 „Jagd zerlegt nach dem Sieg (ohne Jagd weniger, nie nichts)“. Zerlegen ist im Spiel nicht gebaut (grep, nur Text).
- **Folge**: Die Simulation rechnet Gold und Verkaufserlös anders, als das Spiel verteilt; Wirtschaftsausgleich stimmt nicht.
- **Rat (Sokrates/Chef entscheidet)**: ein Feld `beute` je Figur im Figurenkatalog: `gold [min,max]`, `dinge [[kennung, chance]]`, `einzelstueck`, `zerlegen [kennung …]`. Bis Zerlegen gebaut ist, gilt der Spielstand (Tierteile fallen); die Simulation liest denselben Eintrag. Wenn Zerlegen kommt (Plan 3.4), wandern die Tierteile aus `dinge` nach `zerlegen`, an einer Stelle. Für: Spiel bleibt gleich, Rechnung stimmt sofort. Wider: Wirtschaftszahlen der Simulation ändern sich, Ausgleich (Preise, Gold) muss neu gerechnet werden.

## Chefworte
- 176 entfällt (Chef 17.12., 08:39 „Gibt gar keinen Streit, sind unterschiedliche Sachen. Sehe ich das richtig?“, bestätigt 09:00): Spinnendrüse `spider_gland` 30 (im Katalog falsch „Giftdrüse“ benannt, Name in Schritt 1 berichtigen); Giftdrüse des Hundertfüßers 20, neu als Kennung (`venom_gland`, Bild da). Ebenso neu: `small_pelt`, `teeth`, `bone`, `hide`, `chitin_plates`, `acid` (Bilder da, Preise aus wirtschaft.preise).
- 177 (Chef 17.12., 08:59 „Simulationen wie Spiel. Wie Spiel.“): Die Simulation rechnet die Beute wie das Spiel (Fleisch, Felle aus `beute.dinge`), bis Zerlegen gebaut ist. Schritt 2b damit entschieden.
- Grimmzahn bleibt (Chef 16.12., 15:14).
- Umbau beginnt erst nach Freigabe des Chefs.

## Lücken der Grundlage
- Ökonom-Zeilen stammen vom 13.12.; Zeilennummern oben am 17.12. stichprobenhaft nachgesehen (katalog.gd, brs_held.gd, geschichte.gd, spiel.gd, tabellen.gd, beute.gd, lohn.gd, sim.py), nicht alle.
- Fassung 2 von zwei Prüfern (Lücken, Ablauf) geprüft, Fassung 3 von zwei weiteren (offene Frage, Ablauf); deren Funde sind in Fassung 4 eingearbeitet, Fassung 4 selbst ist nicht noch einmal geprüft.

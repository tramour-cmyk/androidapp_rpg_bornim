# Umbauplan 161: zwei Kataloge als einzige Quelle (Salzwedel, 17.12.)

Auftrag 174 (Chef 17.12., 07:27 „dann mach das doch“; 08:03 „Erledige jetzt 174“). Ziel (Chef 16.12., 17:02): „am Schluss haben wir halt einen Katalog für Dinge, die leben und einen Katalog für Dinge, die nicht leben“. Nur gelesen, nichts umgebaut. Grundlage: Ökonom 13.12. (`docs/entwurf/oekonom/DATEN-EINE-STELLE.md`), Rostock 16.12. (`/mnt/project-files/rostock/bericht.md`); Zeilen am Stand main f8478f3 nachgesehen.

## Ziel in einem Satz
`figuren.json` (lebt) und `gegenstaende.json` (lebt nicht) werden von Hand gepflegte Quellen, ein Eintrag je Kennung. Regeln für alle bleiben in `werte.json`. Spiel, Bestiarium, Laden, Beute, Simulation und Tests lesen nur über zwei Leser: `Katalog` (`skripte/katalog.gd`) und `FigurenKatalog` (`regeln/figurenkatalog.gd`). Beute bei Figuren steht nur als Kennung, die auf `gegenstaende.json` zeigt.

## Leser und ihre Umstellung

### A. Gegenstände (`gegenstaende.json`, Leser `Katalog`)
Heute liest `Katalog` nur Preis, Stufe, Last, Zustand (Leser in brs_held, tragkraft, abnutzung, beute, laden, halt, heldfigur, sprache, spiel).

| Leser heute | Wert | Umstellung |
|---|---|---|
| `sprache.gd:75` DINGE (Code) + `texte.json` dinge | Name, Text | Name/Text aus Katalog; vorher Katalognamen auf Homers sichtbare Fassung setzen (Healing Potion, Kostbarer Heiltrank, Brandflasche, Marke 870.15). DINGE löschen. |
| `tabellen.gd` items() aus `texte.json` dinge | Dinge für Kampf/Beute | aus Katalog |
| `held.json` grundformen (Flags, preis/ab_stufe) | Regelflags | Flags in den Katalog, `brs_held.gd:55–57` liest alles dort; grundformen in held.json löschen |
| `brs_held.gd:498` WAFFE_GRUPPE (Code) | Waffengruppe | Feld `gruppe` je Waffe |
| `geschichte.gd:61–63` SHOP_STOCK, OSRIC_STOCK, HERBALIST_STOCK | Ladenbestand | aus Katalog `bezug` (gleicher Inhalt, Ökonom geprüft); Konstanten löschen |
| `spiel.gd:735` KAMPF_TASCHE + `werte.json` kampftasche | Kampftasche | Feld `kampftasche` je Ding; Regelteil (Wirkung für alle) bleibt in werte.json |
| `werte.json` tragkraft.last_art | Last | Feld `last` je Ding (Regel Tragkraft bleibt) |
| `tragen.gd:14,16`, `ladenschirm.gd:565` | Tragart, Wirkungstext | Felder je Ding |
| `werte.json` wirtschaft.preise, zerlegen.teile (deutsche Namen) | Preise Simulation, Tierteile | Kennungen statt Namen; `sim444/sim.py` liest Preise aus dem Katalog; „Spinnendrüse“/„Giftdrüse“ dabei klären |

### B. Figuren (`figuren.json`, Leser `FigurenKatalog`)
Heute erzeugt `tools/figuren.py --katalog` die Datei im Bau aus den alten Stellen; das Spiel liest nur Name, Gruppe, Hintergrund, Gebiet (Bestiarium). Umstellung: die erzeugte Datei einmal einfrieren, ab dann von Hand pflegen; `figuren.py` wird Prüfer statt Erzeuger.

| Leser heute | Wert | Umstellung |
|---|---|---|
| `brs.gd` monster(), kennung() aus `werte.json` monster/kennungen (Schlüssel `Wolf`/`wolf`) | Stufe, Leben, Schutz, Angriff, Schaden, Name, Gruppe | `Brs.monster()` liest aus `FigurenKatalog`, Schlüssel nur Kennung `wolf`; Aufrufer bleiben gleich |
| `tabellen.gd:28–45` monsters() aus monsterregeln + wirtschaft.beute | Sonder, Typ, Immun, Gold, Beute | aus Katalog `beute` (siehe unten) |
| `beute.gd` kampfbeute() monsterregeln.einzelstueck | Einzelstücke | aus Katalog `beute.einzelstueck` |
| `lohn.gd:97` m.loot | Beute fällt | bleibt, Quelle ist tabellen.gd |
| `aufruf.gd:131–150` JUNGWOLF, LEIBWACHE (Code-Ersatz) | Begleiter | nur Katalog, Ersatz löschen |
| `streuner.gd:17–23`, `figur.gd:47, 64`, `kampfort.gd:54` | Jäger/Lauerer, Vierbeiner, Größe (ART_GROESSE dire_wolf 1,75 gegen 2,45) | Felder je Figur; Code-Tabellen löschen; Größe einmal entscheiden |
| `figur.gd:31–91` Kits/Felle, godot.yml:475–486, `<art>-info.json` | Varianten | Katalog `varianten`; Bau liest dort |
| `kampfklang.json` stimme/monster_fx/ruhelaut + `figur.gd:1469` RUHE_LAUT, `klang.gd:1062` TIERLAUT | Klang | Verweise im Katalog; Code-Listen löschen |
| `mars.gd:2900` WISSEN_GEGEN, `mars.gd:2974–3004` Sonderwirkungen | Vorsicht, Sonder | Text als Textmarke im Katalog; Wirkung bleibt Regel |
| `leute.json`, `kartenblatt.json` leute, `leute.gd:152–166` DORFTIERE | Leute, Dorftiere | Katalog Reiter leute/dorftiere; Bau-Cache (`kauf_cache.py:68`) auf den Katalog |
| `ebene.gd:274`, `arena.gd:109/119` arena.hoehe/kapsel/form_je_art | Maße der Ebene | Gemessenes in eigene Datei `figuren_gemessen.json` (nur Werkzeug, mit Herkunft), über `FigurenKatalog.mass()`; `form_je_art` fehlt im Katalog heute ganz (Rostock) |
| `figur.gd:12–13` HERO_R/HERO_REACH, `arena.gd:14–21` = `kampfort.gd:27–49` | doppelte Maße | einmal in werte.json arena (Regel), Code liest dort |
| Held/Söldner: `held.json` Völker, arena.hoehe_volk, `testmodus.gd:270` = `tabellen.gd:17` = `probe.gd:13` Namen | Held je Volk/Herkunft/Statur | eigener Reiter `held` (je Volk, Herkunft), Söldnernamen einmal; Schurke-Herkunft (figur.gd:4755 Herumtreiber gegen brs_kampf.gd:20 Jägerkind) dabei entscheiden |

Simulation (`tools/sim444/sim.py`) und Tests lesen dieselben Kataloge, sonst läuft die Rechnung wieder auseinander.

## Reihenfolge
Jeder Schritt allein, vorher und nachher gleiche Testergebnisse (Kerntest, Ebene gleicher Seed), keine Spieländerung außer den genannten Entscheidungen.

1. **Gegenstände** (Tabelle A). Berührt keine Kampfdatei außer werte.json-Zeilen außerhalb `arena`. Kann sofort, stört den Kampf nicht.
2. **Beute** (Widerspruch unten auflösen, Kennungen). Klein, danach liest jede Beute nur Kennungen.
3. **Leute und Dorftiere**. Mit dem Passform-Bau (heldfigur.gd, kauf_cache.py) abstimmen.
4. **Monster, Regelteil** (brs.gd, tabellen, aufruf, streuner, Klang, Kits; Simulation mit).
5. **Gemessenes** (arena-Maße, form_je_art, halt.json). Kern von ebene.gd/figur.gd, darum nach „Kampf fertig“ oder in einer Kampfpause.
6. **Held und Söldner**.
7. **Aufräumen**: `figuren.py` wird Prüfer und Sperre gegen neue Dopplung; Spiegel in werte.json kennungen entfällt.

Größe (Vermutung, nicht gemessen): 1–2 je ein mittlerer Thread, 3–4 je ein großer, 5 groß und riskant. Rund 90 Tests und Werkzeuge lesen werte.json; jeder Schritt zieht seine Tests mit.

## Widerspruch Beute: Spiel gegen Simulation
- **Spiel**: Gold aus `werte.json` wirtschaft.beute nach Art (`tabellen.gd:37`), Dinge aus monsterregeln.beute nach Kennung (`tabellen.gd:44`): Wolf Heiltrank 0,12, Fleisch 0,6, Wolfsfell 0,45; dazu Funde nach Stufe und Einzelstücke (`beute.gd`). Alle 18 Beute-Kennungen gibt es in `gegenstaende.json` (geprüft).
- **Simulation**: liest nur wirtschaft.beute (`sim.py:850`): Gold und Tränke, „Tierteile nur noch über Zerlegen“; Tierteile über wirtschaft.zerlegen mit deutschen Namen und Formel „nie nichts, Ausbeute nach Jagd“ (`sim.py:865`).
- **Regel**: `docs/regeln/fortschritt-und-handwerk.md` 23 „Jagd zerlegt nach dem Sieg (ohne Jagd weniger, nie nichts)“. Zerlegen ist im Spiel nicht gebaut (grep, nur Text).
- **Folge**: Die Simulation rechnet Gold und Verkaufserlös anders, als das Spiel verteilt; Wirtschaftsausgleich stimmt nicht.
- **Rat (Sokrates/Chef entscheidet)**: ein Feld `beute` je Figur im Figurenkatalog: `gold [min,max]`, `dinge [[kennung, chance]]`, `einzelstueck`, `zerlegen [kennung …]`. Bis Zerlegen gebaut ist, gilt der Spielstand (Tierteile fallen); die Simulation liest denselben Eintrag. Wenn Zerlegen kommt (Plan 3.4), wandern die Tierteile aus `dinge` nach `zerlegen`, an einer Stelle. Für: Spiel bleibt gleich, Rechnung stimmt sofort. Wider: Wirtschaftszahlen der Simulation ändern sich, Ausgleich (Preise, Gold) muss neu gerechnet werden.

## Lücken der Grundlage
- Ökonom-Zeilen stammen vom 13.12.; Zeilennummern oben am 17.12. stichprobenhaft nachgesehen (katalog.gd, brs_held.gd, geschichte.gd, spiel.gd, tabellen.gd, beute.gd, lohn.gd, sim.py), nicht alle.
- Nicht gegengeprüft (kein Prüfer beauftragt).

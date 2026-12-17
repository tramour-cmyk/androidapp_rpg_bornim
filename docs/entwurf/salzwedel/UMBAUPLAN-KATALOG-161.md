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
| `streuner.gd:17–23`, `figur.gd:47, 64`, `kampfort.gd:54` | Jäger/Lauerer, Vierbeiner, Maßstab im Modell (ART_GROESSE dire_wolf 1,75 = Faktor gegen den Wolf, gleich `kaufwolf.py:28` GROESSE; ergibt 2,45 m in arena.hoehe_je_art, kein Widerspruch) | Feld `massstab` je Figur, Bau und Spiel lesen es; Code-Tabellen löschen; Größe bleibt wie heute (Chef 16.12., 15:14 „den lassen wir so, wie er ist. Das ist jetzt unser Grimmzahn.“) |
| `figur.gd:31–91` Kits/Felle, godot.yml:475–486, `<art>-info.json` | Varianten | Katalog `varianten`; Bau liest dort |
| `kampfklang.json` stimme/monster_fx/ruhelaut + `figur.gd:1469` RUHE_LAUT, `klang.gd:1062` TIERLAUT | Klang | Verweise im Katalog; Code-Listen löschen |
| `mars.gd:2900` WISSEN_GEGEN, `mars.gd:2974–3004` Sonderwirkungen | Vorsicht, Sonder | Text als Textmarke im Katalog; Wirkung bleibt Regel |
| `leute.json`, `kartenblatt.json` leute, `leute.gd:152–166` DORFTIERE | Leute, Dorftiere | Katalog Reiter leute/dorftiere; Bau-Cache (`kauf_cache.py:68`) auf den Katalog |
| `ebene.gd:274`, `arena.gd:109/119` arena.hoehe/kapsel/form_je_art | Maße der Ebene | Gemessenes in eigene Datei `figuren_gemessen.json` (nur Werkzeug, mit Herkunft), über `FigurenKatalog.mass()`; `form_je_art` fehlt im Katalog heute ganz (Rostock) |
| `figur.gd:12–13` HERO_R/HERO_REACH, `arena.gd:14–21` = `kampfort.gd:27–49` | doppelte Maße | einmal in werte.json arena (Regel), Code liest dort |
| Held/Söldner: `held.json` Völker, arena.hoehe_volk, `testmodus.gd:270` = `tabellen.gd:17` = `probe.gd:13` Namen | Held je Volk/Herkunft/Statur | eigener Reiter `held` (je Volk, Herkunft), Söldnernamen einmal; Schurke-Herkunft (figur.gd:4755 Herumtreiber gegen brs_kampf.gd:20 Jägerkind) dabei entscheiden |

Simulation (`tools/sim444/sim.py`) und Tests lesen dieselben Kataloge, sonst läuft die Rechnung wieder auseinander.

## Reihenfolge (Fassung 2 nach Prüfung 17.12., 08:21; Funde in PRUEFUNG-161.md; Fassung 3 17.12., 08:25: Grimmzahn)
Maßstab je Schritt: Abzug der Werte als JSON vorher/nachher (Tabellen.lade, Brs.monster, Brs.begleiter je Kennung, Läden, Katalog ohne abgeleitete Felder) muss gleich sein, dazu Kerntest und spielstand_test. Kennungen bleiben unverändert (Spielstand). Zeilenangaben oben sind teils veraltet; beim Bau nach Konstantennamen suchen.

0. **Figurenkatalog einfrieren.** Quelle wird `tools/figuren/figuren.json` (heute schon Handquelle), aus der erzeugten Datei nur gepflegte Felder übernehmen; abgeleitete (masse, klangdateien, sonder_im_code, erfahrung_basis, beute_dinge …) prüft nur das Werkzeug. Bau kopiert nur noch (godot.yml:122 wie :125). `figuren.py` und `figurenpruefung.py` werden ein Prüfer. Tests figurenkatalog_442, katalog_test mitziehen.
1. **Gegenstände** (Tabelle A, dazu kampftraenke, wirtschaft.ausruestung, welt.heilung, einzelstuecke, rezepte, held.json grundformen mit allen Feldern und grundform_reihe). Vorher fehlende Tierteile anlegen; Preisabweichungen (Giftdrüse 20/30) dem Chef vorlegen. Alle Werkzeuge in tools/sim444 mit grundformen/Preisen mitziehen.
2. **Beute** (Feld `beute` im Figurenkatalog, Widerspruch unten).
3. **Leute und Dorftiere.**
4a. **Monster ohne Kampfdateien**: brs.gd, tabellen, aufruf, Klang, mars; Simulationswerkzeuge (sim, glut, glut2, handgemenge, abstand_2170 …) mit.
— nach „Kampf fertig“ —
4b. **Monster in Kampfdateien**: figur.gd (Kits, VIERBEINER, ART_GROESSE, RUHE_LAUT), kampfort.gd ART_SIZE, streuner.gd, Kit-Bau. Grimmzahn bleibt so groß wie heute (Chef 16.12., 15:14).
5. **Gemessenes und Tabellen je Art**: arena (hoehe, kapsel, form, angriffe, gang, fern, reichweite, schussweite), kerbe.tempo_gegner/lesen, absichten.je_art, fx.monster → nach Kennung, Gemessenes in eigene Datei mit Herkunft.
6. **Held und Söldner.**
7. **Aufräumen**: Zuordnung Name→Kennung (kennungen.art) erst entfernen, wenn grep keinen Zugriff über den deutschen Namen mehr zeigt.

Größe (Vermutung, nicht gemessen): 0–2 je ein mittlerer Thread, 3, 4a, 4b je ein großer, 5 groß und riskant.

## Widerspruch Beute: Spiel gegen Simulation
- **Spiel**: Gold aus `werte.json` wirtschaft.beute nach Art (`tabellen.gd:37`), Dinge aus monsterregeln.beute nach Kennung (`tabellen.gd:44`): Wolf Heiltrank 0,12, Fleisch 0,6, Wolfsfell 0,45; dazu Funde nach Stufe und Einzelstücke (`beute.gd`). Alle 18 Beute-Kennungen gibt es in `gegenstaende.json` (geprüft).
- **Simulation**: liest nur wirtschaft.beute (`sim.py:850`): Gold und Tränke, „Tierteile nur noch über Zerlegen“; Tierteile über wirtschaft.zerlegen mit deutschen Namen und Formel „nie nichts, Ausbeute nach Jagd“ (`sim.py:865`).
- **Regel**: `docs/regeln/fortschritt-und-handwerk.md` 23 „Jagd zerlegt nach dem Sieg (ohne Jagd weniger, nie nichts)“. Zerlegen ist im Spiel nicht gebaut (grep, nur Text).
- **Folge**: Die Simulation rechnet Gold und Verkaufserlös anders, als das Spiel verteilt; Wirtschaftsausgleich stimmt nicht.
- **Rat (Sokrates/Chef entscheidet)**: ein Feld `beute` je Figur im Figurenkatalog: `gold [min,max]`, `dinge [[kennung, chance]]`, `einzelstueck`, `zerlegen [kennung …]`. Bis Zerlegen gebaut ist, gilt der Spielstand (Tierteile fallen); die Simulation liest denselben Eintrag. Wenn Zerlegen kommt (Plan 3.4), wandern die Tierteile aus `dinge` nach `zerlegen`, an einer Stelle. Für: Spiel bleibt gleich, Rechnung stimmt sofort. Wider: Wirtschaftszahlen der Simulation ändern sich, Ausgleich (Preise, Gold) muss neu gerechnet werden.

## Lücken der Grundlage
- Ökonom-Zeilen stammen vom 13.12.; Zeilennummern oben am 17.12. stichprobenhaft nachgesehen (katalog.gd, brs_held.gd, geschichte.gd, spiel.gd, tabellen.gd, beute.gd, lohn.gd, sim.py), nicht alle.
- Gegengeprüft 17.12. von zwei unabhängigen Prüfern (Lücken, Ablauf), Funde in PRUEFUNG-161.md eingearbeitet; die Fassung 2 selbst ist nicht noch einmal geprüft.

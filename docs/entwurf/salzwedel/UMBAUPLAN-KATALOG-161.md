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
| `spiel.gd:735` KAMPF_TASCHE + `werte.json` kampftasche | Kampftasche | Feld `kampftasche` je Ding (Name, Preis, Stufe im Katalog); Wirkung der Kampftränke bleibt Regel in werte.json (mars.gd liest sie dort) |
| `werte.json` tragkraft.last_art | Last | bleibt Regel (je Art/Stoff); Ausnahme je Stück ist die Katalog-Spalte `last` (Stand Bau 17.12.) |
| `tragen.gd:14,16`, `ladenschirm.gd:565` | Tragart, Wirkungstext | Felder je Ding |
| `werte.json` wirtschaft.preise, zerlegen.teile (deutsche Namen) | Preise Simulation, Tierteile | Kennungen statt Namen; `sim444/sim.py` liest Preise aus dem Katalog; `spider_gland` heißt „Spinnendrüse“ (176 entschieden), 7 neue Kennungen (venom_gland, small_pelt, teeth, bone, hide, chitin_plates, acid) |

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

## Reihenfolge (Fassung 5, 17.12., 10:5x; Funde in PRUEFUNG-161.md 1–42)
Für jeden Schritt gilt:
- Abzug vorher/nachher gleich (`tools/abzug_161.py`, Schritt 0), dazu `figurenkatalog_442`, `katalog_kampf_2188`, `spielstand_test` grün. Der Abzug ist Werkzeug am Rechner, kein neuer Test im Bau (Chef 14.12., 17:19).
- Erzeuger und Prüfer (`figuren.py`, `figurenpruefung.py`, `gegenstaende.py`, `commit-pruefung.py`) und betroffene Tests im selben Commit mitziehen.
- Kennungen bleiben unverändert (Spielstand speichert sie).
- Kampfdateien = `godot/kampf/*`, `godot/regeln/ebene.gd`, `arena.gd`, `mars.gd`, `kerbe.gd`, `brs_kampf.gd`, `stab.json`, `klinge.json`, `halt.json`, werte.json `arena`/`kerbe`: vor „Kampf fertig“ nur lesen, Lesepfade bleiben gleich. „Kampf fertig“ stellt der Chef fest. Neue Kampffelder (z. B. Gegnerparaden) kommen erst danach dran.
- Mess- und Regeldateien der Waffen bleiben bis Schritt 5 eigene Dateien. Nur `halt.json` ist nach Gegenstand-Kennung geordnet (12 Waffen und Schilde, gemessen von `tests/halt_653.gd --aus`); `stab.json`, `klinge.json`, `schuss_held.json` sind Regeln je Bewegung (berichtigt 17.12. nach zwei Prüfern, `/mnt/project-files/salzwedel/waffenmasse-in-katalog-pruefung.md`). `gegenstaende.py` gleicht seit Schritt 1 die Kennungen in `halt.json` und `klinge.json` (waffen, schilde) gegen den Katalog ab. **182 A (Chef 17.12., 12:46 „Oder 82a.“, Spracherkennung, über Sokrates):** `halt.json` bekommt in Schritt 5 (nach „Kampf fertig“) eine eigene Messdatei unter der Gegenstand-Kennung (nur vom Messwerkzeug geschrieben, mit Herkunft) und wird nur über den Katalog gelesen (`Katalog.halt(id)`), gleich gebaut wie `figuren_gemessen.json`.

0. **Grundlage, ändert keine Daten.** `figurenpruefung.py --stand` (7 behobene Befunde austragen). Abzugswerkzeug `tools/abzug_161.py` + `godot/tests/abzug_161.gd`: baut einen Commit in einem eigenen Arbeitsbaum wie der Bau (werte.json, `figuren.py --katalog`, gegenstaende.json), zieht per Godot headless Tabellen.lade, Brs.monster je Kennung, Brs.begleiter nur echte Paare, Läden, dazu `figuren.json` sortiert, vergleicht zwei Commits. Feldliste unten festgeschrieben. `figurenbilder.sh` bleibt unverändert.
1. **Gegenstände** (Tabelle A, dazu wirtschaft.ausruestung, welt.heilung, einzelstuecke, rezepte; held.json grundformen mit allen Feldern und `grundform_reihe`). 7 neue Tierteil-Kennungen, `spider_gland` umbenennen. `WAFFE_GRUPPE` wird `static var` aus dem Katalog (kampfort.gd liest weiter dort), `daten().grundformen` bleibt als Hülle bis 4b. Läden: Abzug und `figuren.py` vorher auf `bezug` umstellen, dann `*_STOCK` löschen. `gegenstaende.py` neue Spalten erlauben. Werkzeuge mit grundformen/Preisen mitziehen (tools/sim444/*, `tools/draufsicht_2188.py`).
2. **Beute** in Spiel und Simulation zugleich (177 „wie Spiel“): Feld `beute` im Figurenkatalog (Kennungen), Spiel und `sim.py` lesen dort. Abzug des Spiels gleich; Simulationszahlen ändern sich gewollt.
3. **Leute und Dorftiere.** `leute.json` bleibt Bauquelle der Modelle (Bau-Cache `kauf_cache.py:68`), der Katalog verweist nur darauf.
4a. **Monster ohne Kampfdateien**: brs.gd (monster, kennung, begleiter mit merkmale.rudel; Lesepfad für kerbe.gd gleich), tabellen.gd, Klang; Simulationswerkzeuge (sim, glut, glut2, handgemenge, abstand_2170 …) mit.
— nach „Kampf fertig“ (Chefwort) —
4b. **Monster in Kampfdateien**: figur.gd (Kits, VIERBEINER, ART_GROESSE als Feld `massstab`, RUHE_LAUT, STAFFS als Tragart „stab“), kampfort.gd ART_SIZE, aufruf.gd JUNGWOLF/LEIBWACHE, mars.gd WISSEN_GEGEN und Sonderwirkungen, streuner.gd, Kit-Bau; Hüllen WAFFE_GRUPPE und grundformen auflösen. Grimmzahn bleibt (Chef 16.12., 15:14).
5. **Gemessenes und Tabellen je Art**: arena (hoehe, kapsel, form, angriffe, gang, fern, reichweite, schussweite), kerbe.tempo_gegner/lesen, absichten.je_art und grund_je_art, fx.monster → nach Kennung; doppelte Maße HERO_R/HERO_REACH und arena.gd = kampfort.gd auf werte.json arena. Schlüssel für Paare `<figur>:<klasse>:<gegenstand>`; Test katalog_kampf_2188 und mass_2188 mit.
6. **Held und Söldner** (auch die Paare `held:*`, `soeldner:*` aus arena).
7. **Aufräumen**: Bau kopiert die Figurenquelle nur noch; `figurenpruefung.py` in `figuren.py` als eigene Option (nicht `--pruefen`, das prüft LISTE-FIGUREN.md), Commit-Haken ruft nur den Prüfteil, nie `katalog()`; Zuordnung Name→Kennung (kennungen.art) erst entfernen, wenn grep keinen Zugriff über den deutschen Namen mehr zeigt.

### Feldliste Figurenkatalog (Schritt 0; heute alle Felder erzeugt außer den markierten)
| Feld (Reiter monster) | Quelle heute | wird gepflegt in Schritt |
|---|---|---|
| hintergrund, vorsicht (wo nicht WISSEN_GEGEN), gruppen, anzeige, erste_begegnung | `tools/figuren/figuren.json` (schon gepflegt) | – |
| name, gruppe, sortname, einmalig | werte.json kennungen | 4a |
| stufe, leben, schutz, angriff, abwehr, schaden, kampfart, schwaeche/staerke/immun, verhalten, merkmale | werte.json monster/merkmale | 4a |
| sonder, schadensart, immun_zustand | werte.json monsterregeln | 4a |
| beute, einzelstueck, gold | monsterregeln, wirtschaft.beute | 2 |
| beute_dinge, zerlegen, beruhigbar | wirtschaft | 2 (zerlegen mit Kennungen) |
| stimme, stimme_tempo, klaenge, trefferklang | kampfklang.json | 4a |
| kartengruppe, bewegungen_karte | kennungen / streuner.gd | 4b |
| modell, begleiter, vorsicht aus WISSEN_GEGEN | figur.gd, aufruf.gd, mars.gd | 4b |
| masse, fx | werte.json arena, fx.monster | 5 |
| **abgeleitet, bleiben erzeugt:** gebiet, gebiete (Karten), handlungen, handlungen_aus (kerbe.gd), sonder_im_code, klangdateien (Dateien), erfahrung_basis (Formel) | – | nie |

Leute: hintergrund/besonderheiten gepflegt; name, rolle, orte, auftritt, tagesablauf, taetigkeiten (karten, kartenblatt), koerper, kleidung, modell (leute.json), laden (Schritt 1), stimme → Schritt 3; gebiet(e), klangdateien bleiben erzeugt. Dorftiere: alles Schritt 3 außer gebiet(e), klangdateien.

Größe (Vermutung, nicht gemessen): 0 klein, 1–2 je ein mittlerer Thread, 3, 4a, 4b je ein großer, 5 groß und riskant.

## Widerspruch Beute: Spiel gegen Simulation
- **Spiel**: Gold aus `werte.json` wirtschaft.beute nach Art (`tabellen.gd:37`), Dinge aus monsterregeln.beute nach Kennung (`tabellen.gd:44`): Wolf Heiltrank 0,12, Fleisch 0,6, Wolfsfell 0,45; dazu Funde nach Stufe und Einzelstücke (`beute.gd`). Alle 18 Beute-Kennungen gibt es in `gegenstaende.json` (geprüft).
- **Simulation**: liest nur wirtschaft.beute (`sim.py:850`): Gold und Tränke, „Tierteile nur noch über Zerlegen“; Tierteile über wirtschaft.zerlegen mit deutschen Namen und Formel „nie nichts, Ausbeute nach Jagd“ (`sim.py:865`).
- **Regel**: `docs/regeln/fortschritt-und-handwerk.md` 23 „Jagd zerlegt nach dem Sieg (ohne Jagd weniger, nie nichts)“. Zerlegen ist im Spiel nicht gebaut (grep, nur Text).
- **Folge**: Die Simulation rechnet Gold und Verkaufserlös anders, als das Spiel verteilt; Wirtschaftsausgleich stimmt nicht.
- **Entschieden (177, Chef 17.12., 08:59 „wie Spiel“)**: ein Feld `beute` je Figur im Figurenkatalog: `gold [min,max]`, `dinge [[kennung, chance]]`, `einzelstueck`, `zerlegen [kennung …]`. Bis Zerlegen gebaut ist, gilt der Spielstand (Tierteile fallen); die Simulation liest denselben Eintrag. Wenn Zerlegen kommt (Plan 3.4), wandern die Tierteile aus `dinge` nach `zerlegen`, an einer Stelle. Für: Spiel bleibt gleich, Rechnung stimmt sofort. Wider: Wirtschaftszahlen der Simulation ändern sich, Ausgleich (Preise, Gold) muss neu gerechnet werden.

## Stand Bau (17.12., 13:3x; Schritte 0–3 Zweig claude/project-thread-yl4ev4, 4a Zweig claude/project-thread-xssmfj)
- Schritt 0 fertig (2b65a41561): `python3 tools/abzug_161.py <vorher> <nachher|.>`.
- Schritt 1 zum großen Teil fertig, jeweils Abzug 0 Unterschiede: 1a Läden (9c5b392527), 1b Waffengruppe (24fc241db7), 1c Kampftasche (7bc5e22160), 1d Dinge mit Name/Text/Art (a48c1ab83a; 20 abgelöste Katalogtexte in `abgeloeste-katalogtexte-161.json`), 1e Grundformen (2eac197e6b), 1f Wirkungszeile und Tragart (6ea8214387). Kerntest 228 gut, 1 rot (funke_kampf las die alte Konstante im Quelltext, nachgezogen, grün).
- 1g 7 Tierteile (d091c490ad; Texte null, englische Namen Arbeitsnamen des Koordinators, offen für Story), 1h Simulation liest Preise aus dem Katalog, Zerlegen mit Kennungen (40d69de68b; Simulation byte-gleich), Abzug typstreng (75a52852f2), 1i Prüfer gleicht halt.json/klinge.json und Folgen ab (4efb7415a7). Prüfung Schritt 0+1 durch zwei unabhängige Prüfer 17.12.: nichts liest die alten Listen, Abzug ohne verdeckende Lücke.
- 1k Einzelstücke (Feld `einzel`; werte.json einzelstuecke und toter Rückfall texte.json einzelstuecke weg), 1l Rezepte (Bezug herstellen mit folge; texte.json rezepte weg), 1m Startausrüstung der Simulation als Kennung. Abzug je 0, Kerntest 229/0.
- Schritt 1 offen mit Grund: `welt.heilung` liest mars.gd (Kampfdatei) → mit 4b; Steinhaut/Berserkertrank (nur Simulation) brauchen Spieltexte für einen Katalogeintrag.
- Schritt 2 Beute: `tools/figuren/figuren.json` „beute“ je Kennung {gold, dinge, einzelstueck, zerlegen}; werte.json monsterregeln gold/beute/einzelstueck, wirtschaft.beute und zerlegen.teile weg. Spiel liest über FigurenKatalog (tabellen.gd, Beute.einzel_beute), Abzug des Spiels 0; erzeugte figuren.json: Feld beute verschachtelt (gold/einzelstueck/beute_dinge/zerlegen oben weg). Simulation wie Spiel (177): Tierteile fallen und werden verkauft, Fleisch für den Braten in der Rast, kein Zerlegen; Vergleich `/mnt/project-files/salzwedel/sim-beute-wie-spiel.md`.
- Schritt 3: Dorftiere (Plätze, Pause, Fressen, Flucht; früher Konstanten in leute.gd) in der Handquelle „dorftiere“, leute.gd liest über FigurenKatalog; Abzug: nur TIERPAUSE.rind fällt weg (Rind ist nirgends gestellt, Chef 28.10., 16:12), erzeugte figuren.json bekommt flieht/stellen. Leute: keine Dopplung gefunden (Name/Rolle nur kartenblatt.json, Plätze und Tagesablauf nur karten.json, Körper nur leute.json); sie bleiben dort, der Katalog verweist darauf (Lesart Schritt 3 „leute.json bleibt Bauquelle … der Katalog verweist nur darauf“; Tabelle Feldliste Zeile „Leute … → Schritt 3“ damit nur für Dorftiere umgesetzt).
- 17.12., 12:5x: 4a geht an einen neuen Thread (Sokrates 12:48, Kosten); Übergabe /mnt/project-files/salzwedel/uebergabe-4a.md.
- Schritt 4a (Trier, 17.12., Zweig claude/project-thread-xssmfj): werte.json „monster“, „kennungen“, „monsterregeln“ stehen ganz und unverändert in der Handquelle (`werte` je Kennung, `kennungen`, `monsterregeln`); `tools/monsterwerte.py` baut die alte Form (monster je Art über kennungen.art) für Simulation und Werkzeuge, `figuren.py --katalog` legt sie als `monsterwerte` in daten/figuren.json, `Brs.lade()` trägt sie ein. Nur Brs.lade() trägt ein, kein anderer Leser und keine Kampfdatei geändert, Lesepfade gleich; Schlüssel von „monster“ bleiben Art-Namen (Plan Tabelle B „nur Kennung“ erst mit 4b/5). Abzug (jetzt mit den drei Blöcken ganz, Namen, Erfahrungstopf) 0 Unterschiede; Simulation (voll, Wirtschaft, Rast, Tränke, --pruefen), stufe644a, LISTE-FIGUREN-Abschnitt, Figurenprüfung byte-gleich.
- Bewusst nicht in 4a (Prüferfunde 17.12.): `merkmale` (rudel, exemplar, ueberfall, umreissen) sind Regeln je Art und werden von Kampfdateien direkt gelesen (mars.gd, kerbe.gd, brs_kampf.gd, lohn.gd) → bleiben in werte.json, Schlüssel nach Art erst mit 5. Klang (kampfklang.json stimme, monster_fx, ruhelaut) ist eine Exportdatei, gelesen von klang.gd und figur.gd → mit 4b. Feldnamen bleiben wie in werte.json (ruestung, art, typ); Umbenennen (schutz, kampfart, schadensart) erst, wenn die Leser umgestellt sind (4b/5).
- Last bleibt Regel (werte.json tragkraft je Art/Stoff); Ausnahme je Stück ist schon Katalog-Spalte `last`.
- **Offen aus Schritt 1** (Stand 13:3x; preise, zerlegen, einzelstuecke, rezepte, ausruestung sind seit 1g–1m erledigt): englische Namen/Texte der 7 neuen Tierteile und „Spinnendrüse“ (Texte 183 beim Chef), welt.heilung (liest mars.gd → 4b), Steinhaut/Berserkertrank (Texte). Rind fällt aus TIERPAUSE (Schritt 3, nirgends gestellt).
- Querprüfung 181 (17.12., zwei Prüfer über 0–4a): Abzug main→Zweig 129 Unterschiede, alle beabsichtigt (Form der erzeugten figuren.json Beute, Beute aus monsterregeln weg, 7 neue Tierteile, Dorftier-Felder, Rind); keine Lücke im Abzug, kein Leser alter Orte, keine Kampfdatei geändert, Ulm ohne Konflikt. Eingearbeitet: veraltete Kommentare, godot.yml löst bei tools/monsterwerte.py aus, dieser Absatz.

## Chefworte
- 176 entfällt (Chef 17.12., 08:39 „Gibt gar keinen Streit, sind unterschiedliche Sachen. Sehe ich das richtig?“, bestätigt 09:00): Spinnendrüse `spider_gland` 30 (im Katalog falsch „Giftdrüse“ benannt, Name in Schritt 1 berichtigen); Giftdrüse des Hundertfüßers 20, neu als Kennung (`venom_gland`, Bild da). Ebenso neu: `small_pelt`, `teeth`, `bone`, `hide`, `chitin_plates`, `acid` (Bilder da, Preise aus wirtschaft.preise).
- 177 (Chef 17.12., 08:59 „Simulationen wie Spiel. Wie Spiel.“): Die Simulation rechnet die Beute wie das Spiel (Fleisch, Felle aus `beute.dinge`), bis Zerlegen gebaut ist. Schritt 2b damit entschieden.
- 182 A (Chef 17.12., 12:46 „Oder 82a.“): gemessene Waffenmaße (halt.json) als eigene Messdatei unter der Kennung, gelesen nur über den Katalog, in Schritt 5 nach „Kampf fertig“. stab/klinge/schuss_held bleiben Regeln.
- Grimmzahn bleibt (Chef 16.12., 15:14).
- Umbau beginnt erst nach Freigabe des Chefs.

## Lücken der Grundlage
- Ökonom-Zeilen stammen vom 13.12.; Zeilennummern oben am 17.12. stichprobenhaft nachgesehen (katalog.gd, brs_held.gd, geschichte.gd, spiel.gd, tabellen.gd, beute.gd, lohn.gd, sim.py), nicht alle.
- Geprüft: Fassung 2, 3 und 4 je von zwei unabhängigen Prüfern (Funde 1–42 in PRUEFUNG-161.md). Fassung 5 enthält die Funde zu Fassung 4 und ist selbst nicht noch einmal geprüft. Umbau freigegeben (Chef 17.12., 09:51 „Da warten wir jetzt, bis der Stabkampf noch fertig ist … Und dann ja.“); Stab auf main 53a72383.

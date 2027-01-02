# 348.7 (Umzug Godot): der Kampfort von MARS. Vorgabe ist der heutige Kampfschirm (app SkirmishScreen.kt, core FightCamera.kt):
# eine Kamera aus 25° von oben, die Kampflinie 30° nach rechts, die Helden vorn links, die Gegner hinten rechts in zwei
# Reihen; darunter Kampfbericht, Lebensbalken und Knöpfe; der Ring beim angesagten Schlag. Die Regeln laufen in einem
# eigenen Faden (wie ProbeRun), der Schirm spielt ihre Meldungen nacheinander ab.
# Aufruf: Kampfort.new(party, foes, tables, potions, rueckkehr) als Kind eines Knotens; rueckkehr(outcome) am Ende, nach
# einem Sieg steht in [reward] der Lohn (regeln/lohn.gd), den die Welt dem Helden gutschreibt. Ein Held ohne LP kommt nie
# in den Kampf: setup gibt dann false, der Kampfort beendet sich mit "NONE" (Test 89.2 b).
extends Node3D

const Mars = preload("res://regeln/mars.gd")
const Arena = preload("res://regeln/arena.gd")
const Lohn = preload("res://regeln/lohn.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Ui = preload("res://kampf/kampf_ui.gd")
const Figur = preload("res://kampf/figur.gd")
const Wucht = preload("res://regeln/trefferwucht.gd")
const Zauber = preload("res://kampf/zauber.gd")
const WurfmesserFx = preload("res://kampf/wurfmesser_fx.gd")
const NetzFx = preload("res://kampf/netz_fx.gd")
const Signatur = preload("res://kampf/signatur.gd")

# FightCamera.kt
const PITCH := 25.0
const LENS := 1.5
const MID := 0.64
## 2071 B: um so viel zieht die Grundstellung der Kampfkamera auf (_fit_camera)
const AUFZUG := 1.65
const AXIS := 30.0
const FRONT_M := 1.4
const BACK_M := 2.9
const HALF_M := 0.9
const FOE_HALF_M := 1.2         # Wölfe sind lang: mit 0,9 klebten sie aneinander, Balken lag auf dem Nachbarn (Prüfer Runde 7)
const NEAR_M := 1.0
const ALONE_HERO_B := 0.35
const BACK_GAP_A := 2.4          # 0,8 wie alt; der Wolf hinten stand im Rumpf des vorderen (Prüfer Runde 7); 1,6: Pfoten im Bild auf dem Ohr des rechten vorderen (Prüfer 25.10. Runde 10; Tiefe wirkt im Bild wenig, 2,4 m: 16 px Luft)
const BACK_GAP_B := -2.0         # 567 (Chef 04.11., Build 257): mit −1,0 stand der hintere im Bild genau hinter dem rechten vorderen, jetzt mittig dahinter (tests/abstand_567.gd)
# einer vorn, zwei hinten (Grimmzahn Runde 7): vorn 0,3 m nach rechts, hinten 1 m zurück, 0,45 m weiter auseinander und 0,85 m
# nach links (Grimmzahn hinten rechts lief sonst über den Bildrand); gemessen: Deckung der Wache 36 % → 1 %
const SOLO_BACK_A := 0.6       # 438: einer vorn, einer hinten: hinten 0,6 m weiter zurück und 1,3 m zur Seite
# 567 (Chef 04.11., 17:00–17:15, Build 257: zwei Goblins, zwei Wölfe „fast übereinander“): −1,3 nach links hob die Schräge der
# 30°-Linie auf, der hintere stand im Bild 10 dp neben dem vorderen, Füße auf dessen Kopfhöhe (72 % Deckung). Jetzt der vordere
# 0,7 m nach links, der hintere 0,6 m nach rechts: wieder 1,3 m quer (438, Wölfe nicht ineinander), im Bild 126 dp, 6–9 %
const SOLO_BACK_B := 0.6
const SOLO_FRONT_B := -0.7
const PAIR_FRONT_B := 0.3
const PAIR_BACK_A := 1.0
const PAIR_BACK_B := 0.45
const PAIR_BACK_SHIFT := -0.85
const FOE_LEFT_BACK_M := 0.55
const FOE_LEFT_OUT_M := 0.45
const FOE_SIZE := 1.5
## 348.9: Größe gegen den Wolf wie im alten Bild (BeastArt.size: Wolf 76, Wildschwein 90, Ratte 39), geteilt durch das Maß der Modelle (Schulter 0,8 / 0,9 / 0,3 m)
## Ratte Runde 11 (Chef 25.10., 18:32 „deutlich größer“): Modell 0,6 m Schulter (figur.gd ART_GROESSE), in echter Größe gegen den Wolf
## Chef 25.10., 19:05 („die Riesenratten jetzt so groß von der Risthöhe wie die Helden … übertrieben“): Ratte in echter Größe gegen
## die Helden (0,6 m), ohne die Bildvergrößerung FOE_SIZE·WOLF_SIZE der Gegner
const ART_SIZE := {"boar": 90.0 / 76.0 * 0.8 / 0.9, "giant_rat": 1.0 / (FOE_SIZE * WOLF_SIZE),
		"giant_bat": 1.0 / (FOE_SIZE * WOLF_SIZE)}     # 348.7 Riesenfledermaus: echte Größe (fledermaus.py, Abnahmeliste)
const WOLF_SIZE := 0.88         # 1,08 nach Messung (Schulter/Held alt 0,64, neu 0,52) wirkte im Bild „wie Kälber“ (Prüfer Lauf 14); zurück
# SkirmishScreen.kt
const SAY_MS := 1100
## 930.7: so lange zeigt sich ein Stichwort des Kerbensystems ohne Zeile (Haltung gesetzt, Verstreichen, Vertiefen, Antwort); die Antwort
## flammt im Augenblick des Schlags auf, ohne eigenen Weg (DESIGN-AKTIONSPUNKTE.md „Bild“ 3)
const KERBE_MS := {"KERBE_HALTUNG_GEGENSCHLAG": 350, "KERBE_HALTUNG_WACHSCHUSS": 350, "KERBE_HALTUNG_WEHR": 350, "KERBE_VERSTREICHT": 450,
	"KERBE_VERTIEFEN": 400, "KERBE_GEGENSCHLAG": 120, "KERBE_WACHSCHUSS": 120, "KERBE_WEHR": 120, "KERBE_GOLD": 500, "KERBE_LOESEN": 300, "KERBE_ZURUECK": 150, "KERBE_GEHEN": 150}
const AUSWEICH_VOR_MS := 250     # 438: Ausweichen beginnt so viel vor dem Aufschlag
const TODESZEILE_ANTEIL := 0.6     # 438: Todeszeile nach diesem Anteil der Sterbebewegung
const NACHTRAG_MS := 150     # 438: Meldung, deren Zeile schon mit der Bewegung stand
const RING_MS := 1100
const PERFECT_MS := 90
const GOOD_MS := 260
## 930.7 (DESIGN-GLUT.md 3 Regel 7): in Wehr läuft der Ring gegen große Schläge langsamer, die Fenster wachsen mit (werte.json „kerbe“
## „wehr_ring_faktor“, die Absicht trägt ihn: kerbe.gd auf_held); sonst 1
var ring_faktor := 1.0
## 249: Blut wie im alten Spiel, Stufe 1 (wenige kleine Tropfen) ist dort die Vorgabe; 0 aus, 2 mehr mit Flecken am Boden.
## Der Schalter im Menü kommt mit Toms Systemmenü.

var mars: Variant
var tables: Dictionary
var on_end: Callable
## Starts the same fight anew ("Nochmal").
var again_fn: Callable
var zurueck_text: Array = []     # 1020.2 B: Text des Knopfs „Zurück“ [de, en], leer: „Zurück“
## 1034 (Chef 12.11., 15:04): Probekampf mit dem Testhelden, nichts geht in den Spielstand; das Siegfenster sagt es, Geschichtsgegenstände
## (Schlüsseldinge wie Graks Schlüssel, der versiegelte Brief) sind keine Probebeute
var ohne_folgen := false
## 1034: Probekampf mit dem Spielhelden: nach einer Niederlage kein „Nochmal“ (sie zählt wie im Spiel)
var again_nicht_nach_niederlage := false
var cam: Camera3D
var ui
var figures := {}          # id -> Figur
var fx_zahl := {}          # 494: wie oft je Art ein Effekt flog (Test spinne_494: Netz statt Pfeil)
var shown := {}            # the last message played: hp, places, intents, queue, sp
## 296.2: the hero's experience before the fight, how far above the place he stands, the level cap (null: chapter's)
var progress := {}
var verhuellt := false     # 402: die Blende vor dem Kampf steht noch (Kampfblende.gd)
var messpause := false     # 806: „Kampf messen“ (Bausteine806) hält die Meldungen an, bis jeder Baustein gemessen ist
## 296.2: what the won fight brings ({xp, gold, items, level, levels, xp_total, lines}), empty otherwise
var reward := {}
## 399.2 (aufruf.gd): Kampfort und Tageszeit aus dem Aufruf; heute gibt es nur den Wald, die Tageszeit dämpft das Licht
var ort := "wald"
var tageszeit := "tag"
## 493: welcher Kampfort im Wald (kampfort_wald.py SPOT): lichtung, waldrand, teich, baum, felsen, steinkreis; fehlt sein Modell im
## Bau, die Lichtung
var platz := "lichtung"
var lichtlage = null     # K1-132 (Chef 01.01., 19:25): was in der Welt um den Helden leuchtet (Hoehlenlicht.lage, aufruf.gd); null = ohne Welt, das Licht des Orts
## 836 (Homer 830): Flaggen des Spielstands (Zustand.flaggen, dasselbe Dictionary; aufruf.gd aus lage „flaggen“); Hinweise, die einmal
## je Spielstand kommen, merken sich hier, dass sie gezeigt sind. Proben und Tests: leer, je Kampf neu
var flaggen := {}
## 527: Tempo aus dem Menue System (Bedienung.tempo_faktor; aufruf.gd setzt es, Proben und Tests bleiben bei 1): alle Bewegungen,
## Wartezeiten und Zeilen des Kampfs laufen über Engine.time_scale so viel mal so lang, die Blende davor und der Reaktionsring nicht
## (der Ring misst in Echtzeit)
var tempo := 1.0
var _tempo_an := false
## 600 (Chef 05.11., t266: „Beschleunigungsknopf einbauen (analog Würfelergebnis oder Raster)“): im Spiel (aufruf.gd) ein Knopf neben
## Würfel und Raster, der das Tempo aus dem Menü weiterschaltet; nicht in Proben und Tests (die setzen die Zeit selbst)
var tempo_knopf := false
const PLAETZE := ["lichtung", "waldrand", "teich", "baum", "felsen", "steinkreis"]


## 493 wie alt (BattleScene.spotFor): was um die Kachel [t] auf [karte] steht: Wasser bis 4 Kacheln → Teich, stehende Steine bis 3 →
## Steinkreis, ein liegender Stamm bis 3 → Baum, Felsen bis 3 → Felsen; sonst mit 8 Bäumen in 5 × 5 der Waldrand, sonst die Lichtung
static func platz_fuer(karte, t: Vector2i) -> String:
	if karte == null:
		return "lichtung"
	var art := func(c: Vector2i) -> String:
		var z: String = karte.zeichen(c)
		return String(karte.kacheln.get(z, {}).get("name", ""))
	var nah := func(name_: String, r: int) -> bool:
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if art.call(t + Vector2i(dx, dy)) == name_:
					return true
		return false
	if nah.call("WATER", 4): return "teich"
	if nah.call("MENHIR", 3): return "steinkreis"
	if nah.call("LOG", 3): return "baum"
	if nah.call("ROCK", 3): return "felsen"
	var baeume := 0
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			if art.call(t + Vector2i(dx, dy)) == "TREE": baeume += 1
	return "waldrand" if baeume >= 8 else "lichtung"


## 507 (Jerry, Perikles 03.11., Orte O10): Kampforte der Höhle wie alt (CaveScene.spotFor): Ausgang oder Eingang bis 3 Kacheln →
## Eingang, Lagerfeuer, Kiste oder Schlaflager bis 3 → Lager, Wasser bis 3 → Teich, ein Stützbalken bis 1 → Gang; sonst mit weniger als
## 13 begehbaren Kacheln in 5 × 5 der Gang, sonst die Halle
const HOEHLENPLAETZE := ["eingang", "gang", "halle", "teich", "lager"]
static func hoehlenplatz_fuer(karte, t: Vector2i) -> String:
	if karte == null:
		return "halle"
	var kachel := func(c: Vector2i) -> Dictionary:
		return karte.kacheln.get(String(karte.zeichen(c)), {})
	var nah := func(namen: Array, r: int) -> bool:
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if String(kachel.call(t + Vector2i(dx, dy)).get("name", "")) in namen:
					return true
		return false
	if nah.call(["CAVE_EXIT", "CAVE_ENTRANCE"], 3): return "eingang"
	if nah.call(["CAMPFIRE", "CRATE", "BEDROLL"], 3): return "lager"
	if nah.call(["WATER"], 3): return "teich"
	if nah.call(["SUPPORT"], 1): return "gang"
	var offen := 0
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			if bool(kachel.call(t + Vector2i(dx, dy)).get("begehbar", false)): offen += 1
	return "gang" if offen < 13 else "halle"


## 493: Dateiname des Kampforts im Bau („kampfort-wald“, „-teich“ …), auf die Lichtung zurück, wenn er fehlt
func _platz_datei(name_: String, endung: String) -> String:
	var p := "res://kampf/daten/%s-%s.%s" % [name_, platz, endung]
	if platz != "lichtung" and FileAccess.file_exists(p):
		return p
	return "res://kampf/daten/%s.%s" % [name_, endung]
var lang := 0 if Sprache.aktiv() == "de" else 1     # K1-130: Sprache des Spiels, einmal je Kampf; mars und ui bekommen sie von hier

# the rules' thread and its beats (ProbeRun)
var worker: Thread
var beats: Array = []
var beats_lock := Mutex.new()
var ring_sem := Semaphore.new()
var ring_answer := Mars.NONE
var busy := false
var playing := false
var ring_open := false
var ring_start := 0
var ring_for := ""
## 249: Uhr der Kampfeffekte in ms, läuft mit Engine.time_scale (Probe im Zeitraffer)
var clock_ms := 0.0
## 249: der kritische oder tödliche Schlag, der die Szene heranrückt und rucken lässt: {by, on, w, t0}
var hit := {}
var cam_z := 1.0                 # 438: Zoom und Mitte, wie _hit_camera sie zuletzt gesetzt hat (ein neuer Schlag beginnt dort)
var cam_p := Vector2.ZERO
var base_size := 1.0
var base_off := Vector2.ZERO


func setup(party: Array, foes: Array, p_tables: Dictionary, potions: Dictionary, p_on_end: Callable, seed := -1, p_progress := {}) -> bool:
	tables = p_tables
	on_end = p_on_end
	progress = p_progress
	if not Mars.can_fight(party):
		return false
	var dice = Wuerfel.new(null if seed < 0 else seed)
	var words: Wuerfel = Wuerfel.new(null if seed < 0 else seed + 279)
	# 399.2: aus der Welt atemlos (Skirmish winded: Initiative mit Nachteil), satt (+1 auf Angriffe und Schaden), Eröffnung (Opening:
	# NORMAL, AMBUSHED Gegner zuerst, HERO_FIRST Held zuerst)
	mars = Mars.new(party, foes, tables, dice, words, lang, bool(p_progress.get("atemlos", false)), String(p_progress.get("eroeffnung", "NORMAL")))
	mars.fed = bool(p_progress.get("satt", false))
	mars.kampfort = "%s:%s" % [ort, platz]     # Raum und Flucht Schritt 3: Rand, Ausgänge, Hindernisse der Ebene (regeln/kampforte.json)
	mars._ebene()     # stellt am vermessenen Ort gleich auf (ebene.gd aufstellen_am_ort), bevor das Bild die Plätze liest
	mars.gesehen = flaggen     # 840: Eingebungen einmal je Spielstand (836: Zustand.flaggen, aufruf.gd setzt flaggen vor setup)
	_merke_begegnung()     # Gedächtnis je Held: welche Gegnerarten er kennt
	mars.smoke = int(p_progress.get("rauch", 0))     # D4.1, 494: Morwens Rauchbündel gegen Krogg (aufruf.gd lage „rauch“)
	for k in potions:
		mars.potions[k] = int(potions[k])
	mars.listener = func(e): _post({"say": _mit_waffen(e)})
	return true


func _ready() -> void:
	if mars == null:
		_refused.call_deferred()
		return
	_setup_world()
	# Richard 11.12. (A56, Build 318: 3D in 75 % spart 17 ms): Faktor „aufloesung_kampf“ aus daten/kampfort_licht.json;
	# Ärger 2, 13.12. (Build 321, Halle: 75 % spart 11 ms): auch in der Höhle, eigene Zahl dort
	var faktor := aufloesung_kampf(ort)
	if faktor < 1.0:
		_aufl_vorher = get_tree().root.scaling_3d_scale
		get_tree().root.scaling_3d_scale = _aufl_vorher * faktor
	ui = Ui.new()
	ui.kampfort = self
	ui.lang = lang
	add_child(ui)
	for f in mars.fighters():
		var fig := Figur.new()
		fig.setup(f, self)
		add_child(fig)
		figures[f.id] = fig
		ebene_platz[f.id] = f.place     # wechsel_950 mit Kerben: der Tausch kann die erste Meldung mit Plätzen sein, das Bild kennt den Platz vom Aufbau
	shown = _state_now()
	for fig in figures.values():
		fig.snap_to(_spot_pos(fig.fighter, shown.places[fig.fighter.id]))
	# 2188.4 Teil 2 (Chef 05.12., 21:40: „A“): wo das Bild die Figuren aufstellt, beginnt die Ebene (bis 2188.5)
	if mars._ebene_an():
		for fig: Variant in figures.values():
			mars.arena_punkte[fig.fighter.id] = stelle_fest[fig.fighter.id][1]
	fern_bereit(figures.values())
	_umriss_messen.call_deferred()
	get_viewport().size_changed.connect(_fit_camera)
	_fit_camera()
	# Richard 11.12. (A56 Build 320: ohne ferne Kulisse +0 ms, ohne ferne Bäume −11 ms): vorher wurde vor _fit_camera getrennt, der Wald
	# rückte danach um d0 nach hinten; so kamen nur Dreiecke ab etwa 40 m ins Bild (tests/fern_zaehlen.gd)
	if _fern_wurzel != null and _fernen.is_empty():
		_ferne_abtrennen(_fern_wurzel)
	_kulisse_backen.call_deferred()
	ui.refresh()
	# 402: die Blende vor dem Kampf wie alt (progress „blende“: aus der Welt, nicht in Proben und Tests)
	if bool(progress.get("blende", false)):
		var ebene := CanvasLayer.new()
		ebene.layer = 100
		add_child(ebene)
		var zufall := RandomNumberGenerator.new()
		zufall.randomize()
		var kb := Kampfblende.new(String(progress.get("eroeffnung", "NORMAL")), Kampfblende.lage(mars), zufall)
		verhuellt = true
		kb.geht.connect(func():
			verhuellt = false
			_geheul_beim_erscheinen()     # 939: wie alt, wenn die Blende fort ist
			_tempo_setzen())
		ebene.add_child(kb)
	else:
		_geheul_beim_erscheinen()
		_tempo_setzen()
	# 841: mit einem Goblin-Späher wartet der Kampf auf „Kämpfen“ oder „Verjag den Späher (Einschüchtern)“ (kampf_ui.gd); nur aus dem
	# Spiel (progress „verjagen“, spiel.gd), nicht in kampf/probe.gd und dessen Tests
	if bool(progress.get("verjagen", false)) and mars.spaeher_zum_verjagen() != null:
		tor = "einschuechtern"
		ui.refresh()
		return
	# 785.10 (259, alt SkirmishScreen.kt 1395–1404): im leichten Kampf (mars.easy: Held mindestens leicht_ab Stufen über dem
	# stärksten Gegner, kein Boss) wartet der Kampf auf „Kämpfen“ oder „Schnell“ (kampf_ui.gd); auch mit Kerben (Chef 15.12., 11:17
	# „57, ja, unbedingt“)
	if mars.easy():
		tor = "leicht"
		ui.refresh()
		return
	_run(func(): mars.start(_react))


## K1-045: Netze der Figuren für den Einschlag von Pfeil und Bolzen ([Mesh, Skin] → Figur._fern_netz), gleiche Gegner teilen sie. Das Lesen
## dauert am Handy spürbar: darum beim Aufstellen (vor dem Kampf hinter der Blende), nur gegen wen jemand schießt oder nach einem
## Waffenwechsel schießen kann; wer später dazukommt, bei seinem Aufstellen
var fern_netze := {}
func fern_bereit(neue: Array) -> void:
	for fig: Variant in figures.values():
		var f: Variant = fig.fighter
		if not (_schiesst(f, f.weapon()) or _schiesst(f, f.spare())):
			continue
		for ziel: Variant in figures.values():
			if ziel.fighter.side != f.side and (ziel in neue or fig in neue):
				ziel.fern_netze_lesen()


## Pfeil oder Bolzen aus dieser Waffe (wie _fx_of „ARROW“), nicht Wurfmesser und nicht das Netz der Spinne
func _schiesst(f: Variant, w: Variant) -> bool:
	if Mars.hat_merkmal(f.monster, "netz") or (w is Dictionary and w.has("wuerfe")):
		return false
	return bool(w.ranged) if w != null else f.ranged()


## 841: die Wahl zu Kampfbeginn; [verjagen] wahr: erst die Probe auf Einschüchtern (Mars.start), sonst gleich der Kampf
var tor := ""
func tor_wahl(verjagen: bool) -> void:
	if tor == "":
		return
	tor = ""
	_run(func(): mars.start(_react, verjagen))


## 785.10 (259, alt SkirmishScreen.kt 749–767 quick): „Schnell“ spielt den leichten Kampf mit der Automatik in einem Rutsch ohne
## Bilder (mars.quick, quick_run: keine Beats); danach ein Bild mit dem Stand (Gefallene fallen, Leisten), hält er unter einem
## Drittel Leben an, sagt es [259T.halt] und der Held übernimmt. schnell_verlust: wer wie viel Leben verlor ([259T.tafel])
const SCHNELL_HALT := ["Schnell hält an: {0} ist unter einem Drittel des Lebens. Du übernimmst.", "Quick stops: {0} is below a third of their life. You take over."]   # [259T.halt]
var schnell_verlust := {}
func schnell() -> void:
	if mars.outcome != "ONGOING" or not mars.easy() or (busy and tor == ""):
		return
	tor = ""
	if mars.kerbe:
		NetzFx.loese_kerbe(self)
	_run(func() -> void:
		var r: Dictionary = mars.quick(_react)
		schnell_verlust = r.get("lost", {})
		var halt: String = String(SCHNELL_HALT[mars.lang]).replace("{0}", mars.all[0].name(mars.lang)) if r.get("stopped", false) else ""
		mars._say(halt))


## 600: Ruhig, Normal, Schnell wie im Menü (Bedienung.tempo), gilt sofort, bleibt gespeichert; während der Blende erst, wenn sie geht
func tempo_wechseln() -> void:
	Bedienung.tempo = (Bedienung.tempo + 1) % (4 if Testmodus.ist_an() else 3)     # 1020.2 C: im Testmodus auch „sehr schnell“
	Bedienung.speichere()
	tempo = Bedienung.tempo_faktor()
	if verhuellt:
		return
	Engine.time_scale = 1.0 / tempo
	_tempo_an = true


func _tempo_setzen() -> void:
	if is_equal_approx(tempo, 1.0) or tempo <= 0.0:
		return
	Engine.time_scale = 1.0 / tempo
	_tempo_an = true


const SCHATTENKARTE := 2048     # 806; Projekt 4096

## 1645: im Kampfort höchstens die halbe Karte (806), nie mehr als die Grafikstufe (Niedrig 1024)
static func schattenkarte() -> int: return mini(SCHATTENKARTE, Grafik.sonne_px())

var _aufl_vorher := -1.0

func _exit_tree() -> void:
	if _aufl_vorher > 0.0:
		get_tree().root.scaling_3d_scale = _aufl_vorher
	RenderingServer.directional_shadow_atlas_set_size(Grafik.sonne_px(), true)     # 806, 1645: zurück auf die Grafikstufe, nicht fest 4096
	if _tempo_an:
		Engine.time_scale = 1.0
		_tempo_an = false
	if worker and worker.is_started():
		ring_sem.post()
		worker.wait_to_finish()
	if mars != null:
		mars.listener = Callable()
		mars.ebene = null


# ---------------------------------------------------------------- world: ground, light, camera, ink
func _setup_world() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	# Prüfer Lauf 14: obere Bildhälfte dunkel (Mittel 16–54 gegen alt 33–87); Waldinneres heller grün, Ferne wie alt oben (32/42/26)
	env.background_color = Color(0.13, 0.17, 0.10)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.66, 0.75)     # wie Toms licht.gd am Tag
	# heller als im Dorf: der alte Kampfort ist im Mittel 78 hell, neu mit Dorflicht 54, so 72 (Prüfer Stand 7: Wald zu dunkel)
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.8
	env.adjustment_contrast = 1.06
	Licht.setze_gluehen(env)     # 1270.4 ab Grafikstufe Hoch
	env.fog_enabled = true
	env.fog_light_color = Color(0.09, 0.14, 0.15)         # Waldinneres (ForestCam #14221A); Stand 9: oben doppelt so hell wie alt, grau; Runde 4: gelbstichig, kühler
	# Ferne heller im Dunst (Prüfer Lauf 14: Wald oben dunkel), aber nach Tiefe: erst ab 16 m (Gruppe 13 m, Gegner 15–17 m)
	# (Prüfer Stand 9: Gras dunstig; vorher 40 % Dunst über den Kämpfern)
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 16.0
	env.fog_depth_end = 70.0     # Runde 5: Wald oben flach (Streuung 23 gegen 34)
	env.fog_depth_curve = 0.4
	env.fog_density = 1.0
	var we := WorldEnvironment.new()
	we.environment = env
	_welt_env = env
	we.add_to_group("grafik_gluehen")     # 1270.4: Grafik.setze schaltet das Glühen mit
	add_child(we)
	var sun := DirectionalLight3D.new()
	# höher und von vorn als im Dorf (licht.gd -50, 25): sonst liegt der Schatten der Bäume auf der Lichtung (Lauf 11:
	# Wölfe schwarz, grauer Wolf Helligkeit 8, ohne Baumschatten 43); mit Tusche nach Licht −45, 55 (Chef 28.10., 08:09, r9 ja);
	# Schlagschatten weich, nicht schwarz (Prüfer Stand 7). 457.2: Werte in signatur.gd, damit Proben mit eigener Bühne gleich zeichnen
	Signatur.sonne_wie_kampf(sun, tusche() == "licht")
	# 806: im Kampfort werfen nur die Figuren Schatten (wenige Meter), dafür reicht die halbe Schattenkarte (am Rechner etwa so viel
	# gespart wie ohne Baumschatten); beim Verlassen wieder die des Projekts (Dorf, Tom)
	if OS.get_environment("ALT_806") == "":
		RenderingServer.directional_shadow_atlas_set_size(schattenkarte(), true)
	if ort != "hoehle":
		_licht_aus_daten(env, sun)
	if tageszeit == "abend":     # 399.2: nur Funktion, Feinschliff auf der Feintuning-Liste
		sun.light_energy *= 0.75
		sun.light_color = Color(1.0, 0.74, 0.52)
		env.ambient_light_energy *= 0.8
	elif tageszeit == "nacht":
		sun.light_energy *= 0.3
		sun.light_color = Color(0.62, 0.7, 1.0)
		env.ambient_light_color = Color(0.4, 0.46, 0.62)
		env.ambient_light_energy *= 0.5
	if ort == "hoehle":     # 507: die Höhle lebt von ihren Lampen (CaveScene setLights); die Sonne nur schwach für Tusche und Schatten
		# Lauf 234 (Prüfer: Halle und Teich fast schwarz, Figuren verschwinden): Szene im Mittel 2 bis 9 von 255, der Boden 0;
		# Umgebung und Sonne heller (Sonne: Toon-Stufen und Schatten an den Figuren), Messlauf HOEHLE_LICHT=<Faktor>
		env.background_color = Color(0.015, 0.015, 0.02)
		env.ambient_light_color = HOEHLE_UMGEBUNG.get(platz, Color(0.32, 0.30, 0.36))
		env.ambient_light_energy = 1.0 * hoehle_licht()
		env.fog_light_color = Color(0.02, 0.02, 0.025)
		env.fog_depth_begin = 24.0
		env.fog_depth_end = 45.0
		# Lauf 287 (Prüfer: Halle oben fast schwarz): die Kurve 0,4 des Walds legte schon 2 m hinter dem Beginn 40 % Dunst auf die
		# Rückwand (26 m); jetzt gleichmäßig von 28 bis 55 m. Messlauf HOEHLE_NEBEL=alt: wie vorher
		if OS.get_environment("HOEHLE_NEBEL") != "alt":
			env.fog_depth_begin = 28.0
			env.fog_depth_end = 55.0
			env.fog_depth_curve = 1.0
		sun.light_energy *= (0.45 if platz != "eingang" else 0.7) * sqrt(hoehle_licht())
		sun.light_color = Color(0.85, 0.82, 0.78)
	add_child(sun)
	if ort == "hoehle":
		_build_cave()
		Hoehlenlicht.baue(self, env, sun)     # Chef 01.01., 19:25: es leuchtet nur, was in der Welt leuchtet (daten/hoehlenlicht.json)
	else:
		_build_forest()
	Kampfwasser.baue(forest, "hoehle" if ort == "hoehle" else "wald", _picture("erde", Color(0.42, 0.34, 0.24)))
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_FRUSTUM
	cam.near = 0.1
	cam.far = 120.0
	add_child(cam)
	# Tusche wie Toms kamera.gd: Welt (Schablone 0) und Gruppe mit Waffen (Schablone 2, feiner; Probe Build 12)
	var tu: Shader = load("res://kampf/tusche.gdshader")
	var tu_held := Signatur.schablone(tu, 2)
	_sun = sun
	if tusche() == "licht":     # 348.13 Probe (Tom): Tusche nach Licht wie kamera.gd; Welt, Gruppe, Gegner (signatur.gd)
		_ink_mats.append_array(Signatur.tusche_licht(cam))
		if ort != "hoehle" and not licht_daten().get("ferne_ohne_tusche", true):     # Richard 10.12.: ferne Bäume ohne Linie nach der Tiefe statt Schablone
			for m: ShaderMaterial in _ink_mats: m.set_shader_parameter("fern_ab", licht_daten().get("tusche_fern_ab", 10000.0)); m.set_shader_parameter("fern_weich", licht_daten().get("tusche_fern_weich", 2.0))
	elif tusche() != "0":     # Prüflauf: TUSCHE=0 misst, was die Linie ausmacht
		_ink(tu, 1.3, 1.25)
		_ink(tu_held, 0.8, 1.0)


## Richard (Chef 10.12., 19:51, „Kampfort düster und flüssig“): Licht des Walds bei Tag aus daten/kampfort_licht.json; Umgebung
## KAMPF_LICHT=<Probe> legt eine Variante darüber (Bildvergleich). Abend und Nacht rechnen danach wie bisher darauf
static var _licht_daten := {}
static var _licht_fuer := "-"
## Testmenü Welt „Kampfort-Licht“: Probe aus kampfort_licht.json („“ = wie in den Daten), gilt ab dem nächsten Kampf
static var licht_wahl := ""
static func licht_daten() -> Dictionary:
	var probe := OS.get_environment("KAMPF_LICHT") if OS.get_environment("KAMPF_LICHT") != "" else licht_wahl
	if _licht_fuer == probe: return _licht_daten
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://daten/kampfort_licht.json"))
	if not j is Dictionary: return {}
	var d: Dictionary = (j.get("wald", {}) as Dictionary).duplicate()
	if probe != "": d.merge(j.get("proben", {}).get(probe, {}), true)
	_licht_daten = d
	_licht_fuer = probe
	return d

## Faktor auf die 3D-Auflösung im Kampf je Ort (daten/kampfort_licht.json: Wald samt Probe, Höhle eigener Eintrag)
static func aufloesung_kampf(o: String) -> float:
	if o != "hoehle": return float(licht_daten().get("aufloesung_kampf", 1.0))
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://daten/kampfort_licht.json"))
	if not j is Dictionary: return 1.0
	return float((j.get("hoehle", {}) as Dictionary).get("aufloesung_kampf", 1.0))

## Testmenü: nächste Probe im Wechsel (Daten, dann die Proben der Datei)
static func licht_wechseln() -> void:
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://daten/kampfort_licht.json"))
	var folge: Array = [""]
	if j is Dictionary: folge.append_array((j.get("proben", {}) as Dictionary).keys())
	licht_wahl = folge[(folge.find(licht_wahl) + 1) % folge.size()]

func _licht_aus_daten(env: Environment, sun: DirectionalLight3D) -> void:
	var d := licht_daten()
	if d.is_empty(): return
	var farbe := func(k: String) -> Color: return Color(d[k][0], d[k][1], d[k][2])
	env.background_color = farbe.call("hintergrund")
	env.ambient_light_color = farbe.call("umgebung")
	env.ambient_light_energy = d.umgebung_staerke
	env.adjustment_saturation = d.saettigung
	env.adjustment_contrast = d.kontrast
	env.fog_light_color = farbe.call("dunst")
	sun.light_color = farbe.call("sonne")
	sun.light_energy = d.sonne_staerke


func _ink(sh: Shader, width: float, thick: float) -> void:
	_ink_mats.append(Signatur.quad(cam, sh, width, thick))

var _sun: DirectionalLight3D
## 348.13a (Chef 28.10., 08:09, Archiv: r9 ja): Tusche nach Licht ist Vorgabe; TUSCHE=alt die alte Tusche, TUSCHE=0 ohne
## 457.2: OHNE_SIGNATUR=1 wie TUSCHE=0 (und ohne Schatten, signatur.gd)
static func tusche() -> String:
	if Signatur.aus():
		return "0"
	return OS.get_environment("TUSCHE") if OS.has_environment("TUSCHE") else "licht"
var _ink_mats: Array[ShaderMaterial] = []
## 457.2: Mitte des Bildinhalts für die Tusche (Welt) mit der Kamera, die gerade zeichnet; null = Kampfmitte mit [cam]; nur Proben (probe.gd NAH)
var ink_ziel = null
func _ink_licht() -> void:
	if tusche() != "licht" or _ink_mats.is_empty(): return
	if OS.get_environment("TUSCHE_DBG") != "" and Engine.get_process_frames() % 30 == 0:     # 348.13a: Sonne am Schirm (wie sl im Shader)
		var lv := cam.global_transform.basis.inverse() * _sun.global_transform.basis.z
		print("Sonne Schirm ", Vector2(lv.x, -lv.y).normalized(), " Laenge ", Vector2(lv.x, lv.y).length())
	# 457.2: Bildbreite und Tiefe der breiten Linie aus der Kamera, die gerade zeichnet, und der Kampfmitte (im Spiel wie
	# vorher: Tiefe d0, Breite mit dem Zoom); Proben mit eigener Kamera oder Nähe setzen [ink_ziel] auf ihr Bildziel
	var c := cam
	var wo: Vector3 = to_global(_ground(0, 0))
	if ink_ziel != null:
		wo = ink_ziel
		if get_viewport().get_camera_3d() != null:
			c = get_viewport().get_camera_3d()
	Signatur.nachfuehren(_ink_mats, c, _sun, wo, get_viewport().get_visible_rect().size)


## Die Lichtung (tools/blender348/kampfort_wald.py): Bäume, Büsche, Steine, Boden mit Weg und Sonnentupfen, Grasbüschel.
## Der Wald-Knoten liegt in der Kampfmitte, um 60° gedreht: örtlich x = zu den Gegnern (a), z = quer nach rechts (b).
var forest: Node3D

func _build_forest() -> void:
	forest = Node3D.new()
	forest.rotation.y = deg_to_rad(90.0 - AXIS)
	add_child(forest)
	var p := _platz_datei("kampfort-wald", "bin")     # 493
	if FileAccess.file_exists(p):
		var n := ModellSpeicher.kopie(p)     # 1270.2: einmal je Spielstart gebaut, danach Kopie
		if n != null:
			_toon_all(n)
			# die nahe Eiche vorn links (kampfort_wald.py „Rahmen“) wirft keinen Schlagschatten: ihre Krone liegt außerhalb des
			# Schattenausschnitts, der Schatten kam abgeschnitten mit geraden Kanten (Prüfer Boden 2); die Maske malt ihn weich.
			# 806 (278.19 am Handy: Schatten 27 ms von 61; am Rechner Baumschatten etwa ein Viertel davon): kein Baum wirft einen
			# Schlagschatten, die Maske (B, kampfort_wald.py) malt die Schatten der Bäume auf den Boden; Figuren werfen weiter
			for mi in n.find_children("*" if OS.get_environment("ALT_806") == "" else "Rahmen*", "MeshInstance3D", true, false):     # ALT_806=1: wie vorher (Vergleichsbild)
				(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			forest.add_child(n)
			_fern_wurzel = n     # getrennt wird erst nach _fit_camera, wenn der Wald an seinem Platz steht
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(140, 140)
	pm.subdivide_width = 8
	pm.subdivide_depth = 8
	ground.mesh = pm
	var gm := ShaderMaterial.new()
	gm.shader = load("res://kampf/wald_boden.gdshader")
	gm.set_shader_parameter("maske", _picture(_platz_datei("wald-maske", "bild").get_file().get_basename(), Color(0, 0, 0, 0)))     # 493
	gm.set_shader_parameter("gras", _picture("gras", Color(0.30, 0.38, 0.20)))
	gm.set_shader_parameter("erde", _picture("erde", Color(0.42, 0.34, 0.24)))
	ground.material_override = gm
	ground.position.y = -0.01
	forest.add_child(ground)
	_grass()
	_lichtung_806()


## 806: zwei Lichtschächte mit Staub (R7) hinter den Kämpfern, von der Kamera aus gesehen (wie _grass: 15 m Abstand, Blick örtlich
## (0,866, −0,5)); Paket fehlt oder Grafikstufe aus: nichts
func _lichtung_806() -> void:
	if OS.get_environment("EFFEKTE_806") == "0":     # Vergleich und Bilder/s vorher
		return
	# Kein Bodennebel mehr (Archiv „806, Lichtung mit Nebel“, 11.11., 12:06: mit Nebel nur, wenn die Bilder/s nicht sinken, sonst ohne):
	# Test 277 (Chef 20:27/20:30) 13 Bilder/s mit, 17 ohne, und „den Nebel habe ich wirklich nicht gesehen“; vier Lagen über den
	# ganzen Schirm kosteten am Handy etwa 18 ms je Bild. NEBEL_806=1 zeigt ihn noch zum Vergleich (Bildpaar am Rechner)
	if OS.get_environment("NEBEL_806") == "1":
		KampfEffekte.nebel(self, 0.45, 0.28)
	# Chef 28.12., 21:16 („Sollen die goldenen Strahlen nachts weg?“ Ja): so stark wie das Tageslicht, das der Kampf schon hat (daten/funke.json
	# kampf_dunkel: Tag voll, Abend halb, Nacht aus); die Tageszeit steht mit dem Kampfbeginn fest, es springt nichts um
	var tag := 1.0 - Funke.kampf_dunkel(ort, tageszeit)
	if tag <= 0.0:
		return
	var cam_l := Vector2(-0.866 * 15.0, 0.5 * 15.0)
	for quer: float in [-5.5, 4.5]:
		var q := cam_l + Vector2(0.866, -0.5) * 22.0 + Vector2(0.5, 0.866) * quer
		var fx := KampfEffekte.staub(forest, Vector3(q.x, 0.0, q.y), 1.6, tag)
		if fx: _schacht_licht(fx)


## Richard 10.12. (Signatur: Licht aus sichtbarer Quelle, darin warm): ein Kegel warmen Lichts längs des Lichtschachts auf den
## Boden, ohne Schatten; Zahlen „schacht_licht“ in daten/kampfort_licht.json, fehlt der Eintrag, kein Licht
func _schacht_licht(fx: Node3D) -> void:
	var d: Dictionary = licht_daten().get("schacht_licht", {})
	var schacht := fx.get_node_or_null("Shaft") as MeshInstance3D
	if d.is_empty() or schacht == null or not schacht.mesh is CylinderMesh:
		return
	var cm := schacht.mesh as CylinderMesh
	var gb := schacht.global_transform.basis
	var achse := gb.y.normalized()
	var oben := schacht.global_position + gb.y * cm.height * 0.5
	var lang: float = gb.y.length() * cm.height
	var breit: float = gb.x.length() * cm.top_radius
	var l := SpotLight3D.new()
	l.name = "Schachtlicht"
	l.light_color = Color(d.farbe[0], d.farbe[1], d.farbe[2])
	l.light_energy = d.staerke
	l.shadow_enabled = false
	l.spot_range = lang * d.reichweite
	l.spot_angle = rad_to_deg(atan(breit * d.weite / lang))
	l.spot_attenuation = d.get("abfall", 1.0)
	add_child(l)
	l.global_position = oben
	l.look_at(oben - achse, Vector3.FORWARD if absf(achse.dot(Vector3.UP)) > 0.99 else Vector3.UP)


## Richard 11.12. (A56, Build 319 „Kampf messen“: ohne ferne Bäume 32 → 18 ms Grafik): die fernen Bäume (Stoffe „…_fern“, über
## 24 m vor der Kamera, kampfort_wald.py FERN) werden einmal in ein Bild gerechnet und als Kulisse gezeigt. Die Kamera steht fest,
## Zoom und Ruck verschieben nur den Ausschnitt; darum stimmt eine Fläche in fester Tiefe vor der Kamera. Zahlen „ferne_kulisse“ in
## daten/kampfort_licht.json (tiefe hinter fern_ab der Tusche, rand für Zoom und Ruck, aufloesung des Bilds)
const KULISSE_EBENE := 1 << 19
const RAND_Z_MIN := 0.8     # _rand_kamera zieht höchstens so weit auf; die Kulisse deckt das ab
const SONNE_EBENE := 1 << 18
var _fernen: Array[MeshInstance3D] = []
var _fern_wurzel: Node = null
var _kulisse: MeshInstance3D = null
var _kulisse_sv: SubViewport = null
var _kulisse_stand := Vector4.ZERO     # gerechnet für: Linsengröße, Versatz x, y, Augenhöhe
var _kulisse_asp := 1.0                # gerechnet für: Seitenverhältnis des Bilds
static var kulisse_mal := 0             # Gerätedaten: wie oft die Kulisse gerechnet wurde (seit dem Start)
var _kulisse_laeuft := false
var _welt_env: Environment = null

func _ferne_abtrennen(wurzel: Node) -> void:
	var d: Dictionary = licht_daten().get("ferne_kulisse", {})
	if d.is_empty():
		return
	# nur Dreiecke ganz hinter der Kulisse; was davor liegt (auch ein Stein mit „_fern“-Stoff), bleibt echt (Kamera blickt längs −z)
	var grenze: float = float(licht_daten().get("tusche_fern_ab", 24.0)) + float(d.get("tiefe", 2.5))
	for mi: MeshInstance3D in wurzel.find_children("*", "MeshInstance3D", true, false) + ([wurzel] if wurzel is MeshInstance3D else []):
		if not mi.mesh is ArrayMesh:
			continue
		var alt := mi.mesh as ArrayMesh
		var welt := cam.global_transform.affine_inverse() * mi.global_transform     # Tiefe ab der Kamera
		var nah := ArrayMesh.new()
		var fern := ArrayMesh.new()
		var nah_stoffe: Array[Material] = []
		var fern_stoffe: Array[Material] = []
		for i: int in alt.get_surface_count():
			var q: Material = alt.surface_get_material(i)
			var a: Array = alt.surface_get_arrays(i)
			var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var vorn := PackedInt32Array()
			var hinten := PackedInt32Array()
			if q != null and String(q.resource_name).ends_with("_fern") and not idx.is_empty() and alt.surface_get_primitive_type(i) == Mesh.PRIMITIVE_TRIANGLES:
				var pos: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
				for t: int in range(0, idx.size(), 3):
					var z: float = maxf(maxf((welt * pos[idx[t]]).z, (welt * pos[idx[t + 1]]).z), (welt * pos[idx[t + 2]]).z)
					(hinten if -z > grenze else vorn).append_array(idx.slice(t, t + 3))
			else:
				vorn = idx
			for teil: Array in [[nah, nah_stoffe, vorn], [fern, fern_stoffe, hinten]]:
				var ziel: ArrayMesh = teil[0]
				var ix: PackedInt32Array = teil[2]
				if ix.is_empty() and not (teil[0] == nah and idx.is_empty()):
					continue
				var b := a.duplicate()
				if not idx.is_empty(): b[Mesh.ARRAY_INDEX] = ix
				ziel.add_surface_from_arrays(alt.surface_get_primitive_type(i), b)
				ziel.surface_set_material(ziel.get_surface_count() - 1, q)
				(teil[1] as Array[Material]).append(mi.get_surface_override_material(i))
		if fern.get_surface_count() == 0:
			continue
		mi.mesh = nah
		for i: int in nah_stoffe.size():
			mi.set_surface_override_material(i, nah_stoffe[i])
		var f := MeshInstance3D.new()
		f.name = "FerneBaeume"
		f.layers = KULISSE_EBENE
		f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f.mesh = fern
		for i: int in fern_stoffe.size():
			f.set_surface_override_material(i, fern_stoffe[i])
		mi.add_child(f)
		_fernen.append(f)


func _kulisse_backen() -> void:
	var d: Dictionary = licht_daten().get("ferne_kulisse", {})
	if _fernen.is_empty() or _kulisse_laeuft or cam == null or d.is_empty():
		return
	var rand: float = float(d.get("rand", 1.6))
	if _kulisse != null and _kulisse_deckt(float(d.get("hoehe_spiel", 0.3))):
		return
	_kulisse_laeuft = true
	var vs := get_viewport().get_visible_rect().size
	# das Bild bleibt auf der Grafik (Viewport rechnet nur auf Anstoß): kein Zurückholen, das den Augenblick anhielte
	if _kulisse_sv == null:
		_kulisse_sv = SubViewport.new()
		_kulisse_sv.name = "KulissenBild"
		_kulisse_sv.transparent_bg = true
		_kulisse_sv.use_hdr_2d = true     # dunkle Töne sonst in 8 Bit linear gestuft
		_kulisse_sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
		_kulisse_sv.msaa_3d = get_viewport().msaa_3d
		var k := Camera3D.new()
		k.projection = Camera3D.PROJECTION_FRUSTUM
		k.cull_mask = KULISSE_EBENE | SONNE_EBENE
		if _sun != null: _sun.layers |= SONNE_EBENE     # die Sonne hat selbst Ebenen: ohne gemeinsame Ebene rechnet die Kulisse nur mit Umgebungslicht
		_kulisse_sv.add_child(k)
		add_child(_kulisse_sv)
		k.current = true
	var sv := _kulisse_sv
	var k := sv.get_child(0) as Camera3D
	sv.size = Vector2i((vs * rand * float(d.get("aufloesung", 0.75))).round())
	k.near = cam.near
	k.far = cam.far
	k.size = base_size * rand
	k.frustum_offset = base_off
	k.global_transform = global_transform * Transform3D(Basis(), Vector3(0, eye, 0))     # Teil 2: immer für die ungedrehte Kamera
	# Licht und Dunst ins Bild, Farbverlauf (Tonwerte, Sättigung, Kontrast) und Glühen erst im Hauptbild, sonst doppelt
	if _welt_env != null:
		var e := _welt_env.duplicate() as Environment
		e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
		e.tonemap_exposure = 1.0
		e.adjustment_enabled = false
		e.glow_enabled = false
		k.environment = e
	for f: MeshInstance3D in _fernen: f.visible = true
	# Prüfer 13.12.: der Stand des Bilds gilt für den Augenblick des Anstoßes, nicht für den nach dem Warten
	var stand := Vector4(base_size * rand, base_off.x, base_off.y, cam.position.y)
	var asp := vs.x / vs.y
	sv.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	if not is_inside_tree():
		return
	_kulisse_stand = stand
	_kulisse_asp = asp
	for f: MeshInstance3D in _fernen: f.visible = false
	cam.cull_mask &= ~KULISSE_EBENE     # erst jetzt: bis das Bild da ist, zeigt die Hauptkamera die echten Bäume
	# Fläche in Kameramaß: Ecken des Kulissenbilds in der Tiefe, wo die Tusche schon aufgehört hat
	var tiefe: float = float(licht_daten().get("tusche_fern_ab", 24.0)) + float(d.get("tiefe", 2.5))
	var hoch: float = k.size * tiefe / k.near
	var groesse := Vector2(hoch * float(sv.size.x) / float(sv.size.y), hoch)
	var mitte := k.frustum_offset * tiefe / k.near
	if _kulisse == null:
		_kulisse = MeshInstance3D.new()
		_kulisse.name = "FerneKulisse"
		_kulisse.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_kulisse.mesh = QuadMesh.new()
		var m := ShaderMaterial.new()
		m.shader = load("res://kampf/kulisse.gdshader")
		m.render_priority = Material.RENDER_PRIORITY_MIN     # vor allem Durchscheinenden (Lichtschächte, Staub) gezeichnet
		m.set_shader_parameter("bild", sv.get_texture())
		m.set_shader_parameter("schwelle", float(d.get("schwelle", 0.5)))
		_kulisse.material_override = m
		cam.add_child(_kulisse)
	(_kulisse.mesh as QuadMesh).size = groesse
	_kulisse.position = Vector3(mitte.x, mitte.y, -tiefe)
	_kulisse.visible = true
	_kulisse_gedreht = false     # Teil 2: _drehen_anwenden schaltet im nächsten Bild wieder auf die echten Bäume, wenn gedreht
	_kulisse_laeuft = false
	kulisse_mal += 1
	if not _kulisse_deckt(float(d.get("hoehe_spiel", 0.3))):     # Kasten oder Fenster änderten sich während des Rechnens
		_kulisse_backen.call_deferred()


## Deckt das Kulissenbild noch alles, was die Linse zeigen kann (Grundstellung, ganz aufgezogen bis rand_z 0,8 um die Szenenmitte,
## dazu der Ruck)? Und steht die Kamera noch fast gleich hoch? Sonst neu rechnen (_fit_camera nach einem größeren Kasten).
func _kulisse_deckt(hoehe_spiel: float) -> bool:
	if absf(cam.position.y - _kulisse_stand.w) > hoehe_spiel:
		return false
	var vs := get_viewport().get_visible_rect().size
	var asp := vs.x / vs.y
	var c := scene_rect().size / 2.0
	var per := base_size / vs.y
	var rp := Vector2(base_off.x + (c.x - vs.x / 2.0) * per, base_off.y - (c.y - vs.y / 2.0) * per)
	var weit := base_size / RAND_Z_MIN * (1.0 + float(licht_daten().get("ferne_kulisse", {}).get("ruck_rand", 0.05)))     # ganz aufgezogen, dazu der Ruck
	var mitte := rp + (base_off - rp) / RAND_Z_MIN
	var halb_noetig := Vector2(weit * asp, weit) / 2.0
	var halb_da := Vector2(_kulisse_stand.x * _kulisse_asp, _kulisse_stand.x) / 2.0
	var mitte_da := Vector2(_kulisse_stand.y, _kulisse_stand.z)
	for m: Vector2 in [mitte, base_off]:
		if absf(m.x - mitte_da.x) + halb_noetig.x > halb_da.x or absf(m.y - mitte_da.y) + halb_noetig.y > halb_da.y:
			return false
	return true


## Siegmund 14.12. (Chef 19:46, A56 Build 326, Halle: ohne Bäume und Boden Grafik 27 → 10 ms): die Bilder aus dem glTF (Fels, Erde,
## Balken je 512–1024 px, Rinde, Laub) kamen ohne Mipmaps an; ferner Boden und Wände lasen so je Bildpunkt quer durch das ganze Bild.
## Weg A (Bello 27.12., 17:09): Mipmaps in dasselbe ImageTexture (set_image statt create_from_image, wie gebiet.gd:344 f146f5c5b1),
## damit das Originalbild nicht doppelt im Grafikspeicher bleibt (kein Meta-Zyklus).
var mip_tausch: Array = []     # [ShaderMaterial, Bild ohne, Bild mit Mipmaps] (leer bei in-place ImageTexture)
static func mit_mipmaps(t: Texture2D) -> Texture2D:
	if t == null: return null
	if t.has_meta("mit_mip"): return t.get_meta("mit_mip")
	var img := t.get_image()
	if img == null or img.has_mipmaps() or img.is_compressed() or img.get_width() < 16:
		return t
	var r := t as ImageTexture
	if r:
		img.generate_mipmaps()
		r.set_image(img)
		return r
	img = img.duplicate()
	img.generate_mipmaps()
	var neu := ImageTexture.create_from_image(img)
	neu.resource_name = t.resource_name
	t.set_meta("mit_mip", neu)
	return neu


func _toon_all(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			var m := ShaderMaterial.new()
			var rn: String = src.resource_name if src else ""
			# ferne Bäume ohne Tuschelinie: Schablone 1 wie Blüten (kampfort_wald.py FERN)
			# Richard 10.12.: die Schablone kostete am A56 fast die ganze Zeit der Bäume (daten/kampfort_licht.json „ferne_ohne_tusche“)
			m.shader = _inkless_toon() if rn.ends_with("_fern") and licht_daten().get("ferne_ohne_tusche", true) else load("res://kampf/toon.gdshader")
			if src is BaseMaterial3D and (src as BaseMaterial3D).albedo_texture:
				var alt: Texture2D = (src as BaseMaterial3D).albedo_texture
				var neu := mit_mipmaps(alt)
				m.set_shader_parameter("tex", neu)
				if neu != alt: mip_tausch.append([m, alt, neu])
			else:
				m.set_shader_parameter("tex", _plain(Color.WHITE))
			if rn.begins_with("laub"):
				m.set_shader_parameter("sway", 1.0)
			var fels_stoff: Dictionary = FELS_STOFF_LAGER if platz == "lager" else FELS_STOFF
			if ort == "hoehle" and fels_stoff.has(rn):     # vor Hoehlenlicht, das die Tönung darauflegt
				Gebiet.fels(m, fels_stoff[rn])
				m.set_shader_parameter("fels_versatz", Gebiet._fels_daten["kampf_versatz"][platz])     # Risse je Ort woanders
			mi.set_surface_override_material(i, m)
	for c in n.get_children():
		_toon_all(c)


## Fels im Höhlenkampf (Probe 28.12., Abnahme des Chefs offen): Bilder des Felspakets wie auf der Karte, eigene Rechnung kampf/fels.gdshaderinc;
## Stoff → Teil in daten/hoehle_fels.json (Lager getrennt, damit Halle/Stollen/Teich/Eingang unverändert bleiben). Fehlt das Paket, bleibt das gemalte Bild
const FELS_STOFF := {"feldstein": "kampf_wand", "erde": "kampf_grund", "boden": "kampf_grund"}     # boden: neue Netze (Gemini)
const FELS_STOFF_LAGER := {"feldstein": "kampf_lager_wand", "erde": "kampf_lager_grund", "boden": "kampf_lager_grund"}
var _ohne_dunst: Shader = null
## 507 Lauf 287: Toon wie überall, aber ohne den Dunst der Höhle (der lag ab 24 m fast schwarz auf draußen)
func _toon_ohne_dunst() -> Shader:
	if _ohne_dunst == null:
		_ohne_dunst = Shader.new()
		var code: String = (load("res://kampf/toon.gdshader") as Shader).code
		_ohne_dunst.code = code.replace("render_mode cull_disabled, specular_disabled;", "render_mode cull_disabled, specular_disabled, fog_disabled;")
	return _ohne_dunst


var _inkless: Shader = null
func _inkless_toon() -> Shader:
	if _inkless == null:
		_inkless = Shader.new()
		var code: String = (load("res://kampf/toon.gdshader") as Shader).code
		_inkless.code = code.replace("render_mode cull_disabled, specular_disabled;", "render_mode cull_disabled, specular_disabled;\nstencil_mode write, compare_always, 1;")
	return _inkless


## 507 (Jerry, Perikles 03.11., Orte O10): der Kampfort in der Höhle (tools/blender348/kampfort_hoehle.py, Ort nach
## hoehlenplatz_fuer). Wie CaveScene lebt er vom Licht: die Lampen aus hoehle-info-<ort>.json als Punktlichter, Fackel und Feuer
## flackern; Flamme, Glut, Himmel und Pilze leuchten von selbst. Kein Gras, kein Bodenbild: der Boden ist Teil des Netzes.
## Umgebungslicht je Ort wie CaveScene ambient (dunkel, Glühen bläulich, Lager warm)
const HOEHLE_UMGEBUNG := {"eingang": Color(0.40, 0.40, 0.42), "gang": Color(0.34, 0.30, 0.32), "halle": Color(0.26, 0.34, 0.40),
	"teich": Color(0.24, 0.34, 0.40), "lager": Color(0.36, 0.30, 0.28)}
const LEUCHTEN := {"flamme": Color(1.0, 0.62, 0.22), "glut": Color(0.9, 0.32, 0.08),
	"pilz": Color(0.48, 0.94, 0.88)}
## 507 Lauf 287 (Prüfer: „grelle weiße Pilze“): die Pilze leuchteten mit Stärke 1 einfarbig; jetzt schwach, Licht und Tusche bleiben
const LEUCHT_STAERKE := {"pilz": 0.35}
## 507 Lauf 287 (Prüfer: draußen „flache Flächen ohne Textur und Tusche“, 457): draußen ist ein eigenes Netz „Draussen“ im Toon-Licht
## der Sonne (Bilder gras, laub, rinde), auf eigener Lichtebene: die Lampen der Höhle (Ebene 1) und ihr Dunst erreichen es nicht
const LICHTEBENE_DRAUSSEN := 2
var _flackern: Array = []     # [OmniLight3D, Grundstärke, Versatz]
## 507 Lauf 247 (Prüfer: Eingang „grüner Block statt Tageslicht“, oben weiße Zacken): Himmel leuchtete mit glow 1 und die Lampe am
## Mund (Stärke 8) färbte Bäume und Wiese mit ihrer Moosbildtextur hell; der Dunst der Höhle (ab 24 m fast schwarz) lag darauf.
## Draußen zeichnet darum ohne Licht und ohne Dunst seine Eckfarbe (CaveScene: glow(x, y, col, 1.0)); Tusche bleibt (Tiefe)
const DRAUSSEN := ["himmel"]
var _draussen: ShaderMaterial
func _draussen_mat() -> ShaderMaterial:
	if _draussen == null:
		var sh := Shader.new()
		sh.code = "shader_type spatial;\nrender_mode unshaded, fog_disabled, cull_disabled;\nvoid fragment() { ALBEDO = COLOR.rgb; }\n"
		_draussen = ShaderMaterial.new()
		_draussen.shader = sh
	return _draussen
## 507 Messlauf (probe.gd HELL): Faktor auf Umgebung und Lampen der Höhle. Vorgabe 3 nach Messlauf 242: bei 1 Halle, Teich, Lager
## Mittel 6–7 von 255, Held innen 26, Wölfe 8–10 (Prüfer 234 „fast schwarz“); bei 3 Held innen 40–54, Wölfe 16–22, Fackeln
## nicht ausgebrannt (97–129), Szene im Mittel 10–22 (Lichtung 91): düster, Figuren lesbar
## Lauf 287: mit der Tönung statt doppelter Farbe (kampfort_hoehle.py) ist die Höhle heller. Messlauf 293 (bild=nein): bei 1
## Szene im Mittel 77–102 wie die Lichtung (91), bei 0,5 54–75, fast schwarz 13–16 % (vorher 44 %), Held innen 64–84, Boden
## neben den Wölfen 34–76; Vorgabe 0,5
static func hoehle_licht() -> float:
	return float(OS.get_environment("HOEHLE_LICHT")) if OS.get_environment("HOEHLE_LICHT") != "" else 0.5

func _build_cave() -> void:
	if not platz in HOEHLENPLAETZE:
		platz = "halle"
	forest = Node3D.new()     # wie der Wald-Knoten: örtlich x = zu den Gegnern, z = quer nach rechts
	forest.rotation.y = deg_to_rad(90.0 - AXIS)
	add_child(forest)
	var p := "res://kampf/daten/kampfort-hoehle-%s.bin" % platz
	if FileAccess.file_exists(p):
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_buffer(FileAccess.get_file_as_bytes(p), "", st) == OK:
			var n := doc.generate_scene(st) as Node3D
			_toon_all(n)
			for knoten in n.find_children("*", "MeshInstance3D", true, false):
				var mi := knoten as MeshInstance3D
				# Wand und Decke werfen keinen Schatten: sonst läge der ganze Kampf im Schatten der Decke; unter den Figuren bleibt er
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				var draussen := String(mi.name).begins_with("Draussen")
				if draussen:
					mi.layers = LICHTEBENE_DRAUSSEN
				for i in mi.mesh.get_surface_count():
					var src := mi.mesh.surface_get_material(i)
					var rn: String = src.resource_name if src else ""
					if rn in DRAUSSEN:     # Lauf 247 (Eingang: grüner Block, weiße Zacken): Himmel ohne Licht, Verlauf wie CaveScene
						mi.set_surface_override_material(i, _draussen_mat())
					elif draussen:
						(mi.get_surface_override_material(i) as ShaderMaterial).shader = _toon_ohne_dunst()
					elif LEUCHTEN.has(rn):
						var m := mi.get_surface_override_material(i) as ShaderMaterial
						m.set_shader_parameter("glow", LEUCHT_STAERKE.get(rn, 1.0))
						m.set_shader_parameter("glow_col", LEUCHTEN[rn])
					elif rn == "teichwasser":     # Lauf 234 (Teich ohne Wasser): matter Schimmer der Pilze auf dem Wasser
						var m := mi.get_surface_override_material(i) as ShaderMaterial
						m.set_shader_parameter("glow", 0.15)
						m.set_shader_parameter("glow_col", Color(0.16, 0.36, 0.4))
					elif rn == "dunkel":
						(mi.get_surface_override_material(i) as ShaderMaterial).shader = _inkless_toon()
			forest.add_child(n)
	var ip := "res://kampf/daten/hoehle-info-%s.json" % platz
	if not FileAccess.file_exists(ip):
		return
	var info = JSON.parse_string(FileAccess.get_file_as_string(ip))
	if not info is Dictionary:
		return
	var k := 0
	for l in info.get("lampen", []):
		var o := OmniLight3D.new()
		o.position = Vector3(l.pos[0], l.pos[1], l.pos[2])
		o.light_color = Color.html("#" + String(l.farbe))
		o.omni_range = float(l.reichweite)
		o.light_energy = float(l.staerke) * 1.5 * hoehle_licht()
		o.omni_attenuation = 1.2
		o.shadow_enabled = false     # Handy: Schatten nur von der Sonne (Signatur A4)
		o.light_cull_mask = 0xFFFFF & ~LICHTEBENE_DRAUSSEN     # Lauf 287: draußen nur die Sonne
		forest.add_child(o)
		if String(l.art) in ["fackel", "feuer"]:
			_flackern.append([o, o.light_energy, k * 1.7])
		k += 1


func _flackern_jetzt() -> void:
	var t := clock_ms / 1000.0
	for f in _flackern:
		(f[0] as OmniLight3D).light_energy = f[1] * (0.88 + 0.08 * sin(t * 9.0 + f[2]) + 0.05 * sin(t * 23.0 + f[2] * 2.3))


## A painted picture from tex.py (or the mask), stored as .bild so Godot does not import it.
func _picture(name: String, fallback: Color) -> Texture2D:
	var p := "res://kampf/daten/%s.bild" % name
	if FileAccess.file_exists(p):
		var img := Image.new()
		if img.load_png_from_buffer(FileAccess.get_file_as_bytes(p)) == OK:
			img.generate_mipmaps()
			return ImageTexture.create_from_image(img)
	return _plain(fallback)


## Ein Büschel bei [q], wenn dort Wiese ist (kein Weg, kein Stein, Flecken mit weniger Gras)
func _halm(q: Vector2, rng: RandomNumberGenerator, mask: Image, xf: Array[Transform3D], cu: Array[Color]) -> void:
	var mpx: float = mask.get_width() / 140.0     # Maske 140 m (kampfort_wald.py PX)
	var px := mask.get_pixel(clampi(int((q.x + 70.0) * mpx), 0, mask.get_width() - 1), clampi(int((q.y + 70.0) * mpx), 0, mask.get_height() - 1))
	# Prüfer Boden 1: „gleichmäßig wie ein Tapetenmuster“: Dichte schwankt in Flecken von einigen Metern
	if sin(q.x * 0.9 + sin(q.y * 0.6) * 2.0) * sin(q.y * 0.7 + sin(q.x * 0.5) * 1.7) < rng.randf_range(-0.6, 0.6):
		return
	if px.g > 0.3:     # Steine (kampfort_wald.py STEIN_ORTE)
		return
	if px.r > 0.65 or (px.r > 0.3 and rng.randf() < 0.5):     # Rand: einzelne Büschel im Weg (ausgefranst)
		return
	var s := rng.randf_range(0.16, 0.34)
	var b := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.75, 1.2), s))
	xf.append(Transform3D(b, Vector3(q.x, 0.0, q.y)))
	var g := rng.randf_range(0.85, 1.2) * (1.0 - px.b * 0.4)
	cu.append(Color(0.95 * g, 1.0 * g, 0.85 * g, 1))


## Grasbüschel wie Toms gebiet.gd (halm.gdshader), nicht auf dem Weg: erst der Keil der Ausgangskamera, dann rundum (K1-145), wohin
## die Kamera drehen kann.
func _grass() -> void:
	if OS.get_environment("HALME") == "0":     # Prüflauf: ohne Büschel
		return
	var mask := Image.new()
	var mp := _platz_datei("wald-maske", "bild")     # 493
	if not FileAccess.file_exists(mp) or mask.load_png_from_buffer(FileAccess.get_file_as_bytes(mp)) != OK:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 3487
	var xf: Array[Transform3D] = []
	var cu: Array[Color] = []
	var d := 15.0
	var cam_l := Vector2(-0.866 * d, 0.5 * d)
	var view := Vector2(0.866, -0.5)
	var side := Vector2(0.5, 0.866)
	var fwd := 8.0
	while fwd < 60.0:
		var half := 0.22 * fwd + 1.0
		var per := 11 if fwd < 30 else 4     # Chef 19:05: „bisschen mehr richtige Wiese“ (vorher 5 und 2)
		for k in int(half * 2.0 * per * 0.5):
			var q := cam_l + view * (fwd + rng.randf() * 0.5) + side * rng.randf_range(-half, half)
			_halm(q, rng, mask, xf, cu)
		fwd += 0.5
	var im_keil := xf.size()
	var u: Dictionary = Kampfwiese.daten()["rundum"]
	for q in Kampfwiese.rundum(u, func(p: Vector2) -> bool:
			var v := (p - cam_l).dot(view)
			return v >= 8.0 and v < 60.0 and absf((p - cam_l).dot(side)) <= 0.22 * v + 1.0, rng):
		_halm(q, rng, mask, xf, cu)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for a: float in [0.0, PI * 0.5]:
		var r := Vector3(cos(a), 0, sin(a)) * 0.5
		var quad := [-r, r, r + Vector3.UP, -r + Vector3.UP]
		var uv := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
		for k in [0, 1, 2, 0, 2, 3]:
			st.set_normal(Vector3.UP)
			st.set_uv(uv[k])
			st.add_vertex(quad[k])
	var halm_netz := st.commit()
	halme = xf
	var hm := ShaderMaterial.new()
	hm.shader = load("res://kampf/halm.gdshader")
	hm.set_shader_parameter("tex", _picture("halme", Color(0.34, 0.39, 0.24)))
	var je_feld := GrasBausatz.felder(xf, u["feld"])
	for z: Vector2i in je_feld:
		var nummern: Array = je_feld[z]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = halm_netz
		mm.instance_count = nummern.size()
		for i in nummern.size():
			mm.set_instance_transform(i, xf[nummern[i]])
			mm.set_instance_custom_data(i, cu[nummern[i]])
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.material_override = hm
		forest.add_child(mmi)
	halm_mat = hm
	# 806 (Chef 09.11., 21:12: Kampforte mit den Paketen schöner): Gras und Blumen des Kits wie im Dorf (804, GrasBausatz) an den
	# Stellen unserer Büschel, unser Gras dann aus; fehlt das Kit oder ist der Schalter aus (698), bleibt halm.gdshader
	if GrasBausatz.aktiv():
		# Chef 10.11., 08:58: „Vielleicht ein bisschen mehr Gras“, die Blumen sah er kaum: jede zweite Stelle trägt einen zweiten
		# Büschel daneben (der Bausatz nimmt jede dritte, so 1,5-mal so viele), und in Flecken von einigen Metern Blumenwiese (Bausatz:
		# dort 30 % Blumen statt 1,5 %), damit sie als Gruppen zu sehen sind statt einzeln verstreut
		var stellen: Array[Vector3] = []
		var aussen: Array[Vector3] = []     # K1-145: rundum, eigens geordnet, damit die Blumen des Ausgangsblicks bleiben
		var rb := RandomNumberGenerator.new()
		rb.seed = 806
		for i in xf.size():
			var o: Vector3 = xf[i].origin
			if i >= im_keil and Vector2(o.x, o.z).length() > float(u["bausatz_bis"]): continue     # weit weg genügen unsere Halme
			var wohin := stellen if i < im_keil else aussen
			wohin.append(o)
			if i % 2 == 0:
				wohin.append(o + Vector3(rb.randf_range(-0.35, 0.35), 0.0, rb.randf_range(-0.35, 0.35)))
		var gegner: Array[Vector2] = []
		if mars != null:
			for f in mars.fighters():
				if f.side == "FOES": gegner.append(Arena.punkt(mars, f))
		var wiese := Kampfwiese.ordne(platz, _fern_wurzel as Node3D, stellen, gegner, cam_l)
		stellen = wiese[0]
		var art: PackedByteArray = wiese[1]
		wiese = Kampfwiese.ordne(platz, _fern_wurzel as Node3D, aussen, gegner, cam_l)
		stellen.append_array(wiese[0])
		art.append_array(wiese[1])
		kit_gras = GrasBausatz.baue(forest, stellen, art, false, false, u["feld"])
		# Standbild 10.11. (Jerry, vor der Vorlage): ohne unser Gras lag zwischen den Büscheln kahler Boden, und die hellen Spitzen der
		# Büschel standen wie Stroh im Bild: unser Gras bleibt als Grund, die Spitzen dunkler (Lichtung im Wald, nicht Sommerwiese)
		var dunkel := {}     # je Stoff eine dunklere Fassung für alle Felder
		for k in kit_gras:
			var m := k.material_override as ShaderMaterial
			if m == null or k.name.begins_with("Gras_flower"):
				continue
			if not dunkel.has(m):
				var neu := m.duplicate() as ShaderMaterial
				for f in ["tip_color", "dry_tip_color"]:
					var c = neu.get_shader_parameter(f)
					if c is Color:
						neu.set_shader_parameter(f, (c as Color).darkened(0.35))
				dunkel[m] = neu
			k.material_override = dunkel[m]


var kit_gras: Array[MultiMeshInstance3D] = []
var halme: Array[Transform3D] = []     # K1-145: Lagen unserer Büschel, für tests/wiese_rundum_k1_145.gd
## 806: die Kämpfer schieben das Gras des Kits beiseite (Kit: höchstens vier Schieber), die Gruppe zuerst
func _kit_schieber() -> void:
	if kit_gras.is_empty():
		return
	var n := 0
	for side in ["PARTY", "FOES"]:
		for fig in figures.values():
			if fig.fighter.side != side or not fig.visible:
				continue
			if n >= 4:
				return
			GrasBausatz.schieber(fig)
			n += 1


var halm_mat: ShaderMaterial = null
func _grass_spots() -> void:
	_kit_schieber()
	if halm_mat == null:
		return
	var sp: Array[Vector3] = []
	for fig in figures.values():
		if fig.visible and sp.size() < 8:
			sp.append(fig.grass_spot())
	var n := sp.size()
	while sp.size() < 8:
		sp.append(Vector3.ZERO)
	halm_mat.set_shader_parameter("spots", sp)
	halm_mat.set_shader_parameter("spot_n", n)


func _plain(c: Color) -> ImageTexture:
	var img := Image.create(4, 4, false, Image.FORMAT_RGB8)
	img.fill(c)
	return ImageTexture.create_from_image(img)


## The scene above the orders, in viewport pixels.
func scene_rect() -> Rect2:
	var vs := get_viewport().get_visible_rect().size
	# 992 (kamera_992, Wölfe Zug 2: der Kasten war ein Bild lang 1207 statt 849 px hoch, bevor er sich neu ordnete; _rand_kamera nahm
	# die Linse darum für die halbe Szene zurück, 4 % in einem Bild, und kam langsam wieder): die Szene ist die, für die die Kamera
	# zuletzt gepasst wurde (kampf_ui.fitted_h), nicht der Kasten in diesem Augenblick
	var below: float = ui.panel_height() if ui else vs.y * 0.33
	if ui and ui.fitted_h > 0.0 and ui.panel:
		below = ui.fitted_h - ui.panel.offset_bottom
	return Rect2(0, 0, vs.x, maxf(vs.y - below, vs.y * 0.4))


# FightCamera: f from the old lens, the middle of the fight at MID of the scene, the horizon f·tan(PITCH) above it;
# a level camera with shifted lens, so upright things stay upright.
var f_px := 1.0
var d0 := 14.0
var eye := 6.0
var horizon_y := 0.0

func _fit_camera() -> void:
	var g_alt := _ground(0, 0)     # 494 (Prüfer 512b, 573): Tote rücken nur mit dem Boden, nie auf ihren Platz
	var vs := get_viewport().get_visible_rect().size
	var sr := scene_rect()
	var w := sr.size.x
	var h := sr.size.y
	var u := w / 412.0
	f_px = (h * 0.72 - h * 0.40) / tan(deg_to_rad(15.0)) * LENS
	var mid_y := h * MID
	horizon_y = mid_y - f_px * tan(deg_to_rad(PITCH))
	var per_m0 := 120.0 * u / 1.75
	d0 = f_px / per_m0
	eye = d0 * tan(deg_to_rad(PITCH))
	cam.position = Vector3(0, eye, 0)
	cam.rotation = Vector3.ZERO
	cam.size = cam.near * vs.y / f_px
	cam.frustum_offset = Vector2(0, (horizon_y - vs.y / 2.0) * cam.near / f_px)
	# 2071 B (Chef 29.11., 17:53: „Die Kamera zieht so weit auf, dass die ganze Arena im Bild ist“; vorläufig bis 1402): die Grundstellung
	# zieht um die Mitte der Szene auf (wie _rand_anwenden mit rand_z = 1 / AUFZUG); Maß aus probe/aufzug_2071.gd, docs/entwurf/2071-beleg.md
	var per := cam.size / vs.y
	var mitte := Vector2(cam.frustum_offset.x + (w / 2.0 - vs.x / 2.0) * per, cam.frustum_offset.y - (h / 2.0 - vs.y / 2.0) * per)
	cam.size *= AUFZUG
	cam.frustum_offset = mitte + (cam.frustum_offset - mitte) * AUFZUG
	base_size = cam.size
	base_off = cam.frustum_offset
	if not _fernen.is_empty() and _kulisse != null:
		_kulisse_backen.call_deferred()
	if forest:
		forest.position = _ground(0, 0)
	for fig in figures.values():
		if fig.dead_at >= 0:     # 573: wer gefallen ist, bleibt liegen, wo er fiel (Krogg sprang am Ende 1,5 m, Grak 2,9 m)
			fig.snap_to(fig.position + _ground(0, 0) - g_alt)
		elif zuege == 0 and not busy:
			fig.snap_to(_spot_pos(fig.fighter, shown.places[fig.fighter.id]))
		else:
			# 864 (Chef 10.11., 13:26 und 11.11., 07:08: „Beam-Schritt … in die Ausgangsgegnerlage zurück“, beam_864): wächst der Kasten zu
			# Beginn des Heldenzugs („…“ → Knöpfe), passt die Kamera neu; wer nach seinem Angriff beim Helden stehen blieb (717.1, rückt
			# erst im eigenen Zug in die Reihe), sprang hier auf seinen Platz. Jetzt rückt jeder nur mit dem Boden, der Abstand zum Platz bleibt
			var platz := _spot_pos(fig.fighter, shown.places[fig.fighter.id])
			fig.snap_to(fig.position + platz - fig.home)
			fig.home = platz
	# 992 (Chef 11.11., 20:29, Test 277: „der Bildschirm springt am Anfang zwei, dreimal … das Bild zuckt einfach ab und zu“; kamera_992:
	# Linse ein Bild lang auf Grundstellung, dann zurück, weil hier cam.size gesetzt wurde, während _rand_kamera sie zurückgenommen hatte
	# oder ein Schlag heranzoomte): die Linse bleibt im selben Bild, wo sie war, nur um die neue Grundstellung
	if not hit.is_empty():
		_hit_camera()
	elif rand_z < 1.0:
		_rand_anwenden()
	# Sprungschutz (aus Ruhe 1 M1): Nahlinse/Kamerafahrt und Drehung im selben Bild wieder anwenden (kein 1-Bild-Snap beim Zugwechsel)
	_fokus_kamera(0.0)


## 249: Zoom und Ruck des Schlags in [hit] wie im alten MARS: in 110 ms (tödlich 220) heran, so lange der Halt dauert
## (tödlich 900 ms), in 450 ms (700) zurück; Mitte ist der Fußpunkt des Getroffenen. Über Größe und Versatz der Linse, so
## folgen Ansagen, Balken und Ring, die über screen_of gezeichnet werden, von selbst.
func _hit_camera() -> void:
	if hit.is_empty() or cam == null:
		return
	var w: String = hit.w
	var kill := w == Wucht.KILL
	var el: float = clock_ms - hit.t0
	var hk: Dictionary = ruhe_daten().get("hit_kamera", {})
	var kill_t_in: float = float(hk.get("kill_t_in_ms", 220.0)) * maxf(Engine.time_scale, 1.0)
	var t_in := kill_t_in if kill else 110.0
	var hold := 900.0 if kill else float(Wucht.STOP_MS[w])
	var t_out := 700.0 if kill else 450.0
	var on = figures.get(hit.on)
	if on == null or (el >= t_in + hold + t_out and el >= Wucht.jolt_ms(w)):
		hit = {}
		cam.size = base_size
		cam.frustum_offset = base_off
		cam_z = 1.0
		return
	var by = figures.get(hit.by, on)
	var hz := 1.0
	if el < t_in:
		hz = _soft(el / t_in)
	elif el > t_in + hold:
		hz = 1.0 - _soft(minf((el - t_in - hold) / t_out, 1.0))
	var jp_scale: float = float(hk.get("kill_jolt_anteil", 1.0)) if kill else 1.0
	var jp := Wucht.jolt(el / Wucht.jolt_ms(w)) * jp_scale
	hit["hz"] = hz     # Fassung A: Gewicht des Schlagzooms (0 bis 1) für den Schwenk der Fahrt zum Getroffenen (_fokus_kamera)
	var z := 1.0 + hz * (0.10 if kill else Wucht.zoom(w)) + 0.03 * jp
	if not hit.has("pivot"):
		hit["pivot"] = _pivot(_near_of(on.position), 1.0 + (0.10 if kill else Wucht.zoom(w)) + 0.03 * jp_scale)
	# 1453 (wolf_mess_438 Seed 7, FIGHTER 83,5 s, am Rechner mit Kaufwolf): stetige Bisektion statt 1%-Stufen (Parameter in ruhe_bewegung.json)
	var zmax: float = hit.get("zmax", INF)
	var min_z: float = float(hk.get("min_z", 1.005))
	var schritte: int = int(hk.get("bisektion_schritte", 12))
	if z > min_z and (z > zmax or not _pivot_passt(hit.pivot, z)):
		var hi_z: float = minf(z, zmax)
		if hi_z <= min_z or not _pivot_passt(hit.pivot, min_z):
			z = min_z
		elif _pivot_passt(hit.pivot, hi_z):
			z = hi_z
		else:
			var lo_z: float = min_z
			for _i: int in schritte:
				var mid_z: float = 0.5 * (lo_z + hi_z)
				if _pivot_passt(hit.pivot, mid_z):
					lo_z = mid_z
				else:
					hi_z = mid_z
			z = lo_z
	hit["zmax"] = minf(zmax, maxf(z, 1.0))
	var p: Vector2 = hit.pivot
	var z0: float = hit.get("z0", 1.0)
	if absf(z0 - 1.0) > 0.0001 and el < t_in:     # 438: vom Stand des vorigen Schlags weich zum neuen (992: auch aus dem Rückzug von _rand_kamera)
		var s := _soft(el / t_in)
		z = lerpf(z0, z, s)
		p = (hit.p0 as Vector2).lerp(p, s)
	cam_z = z
	cam_p = p
	cam.size = base_size / z
	var off := p + (base_off - p) / z
	# der Ruck: die Szene ein Stück vom Schlagenden zum Getroffenen hin (am Schirm, in dp)
	var dir := p - _near_of(by.position)
	if dir.length() > 0.0001:
		var vs := get_viewport().get_visible_rect().size
		off -= dir.normalized() * jp * Wucht.jolt_dp(w) * (vs.x / 412.0) * cam.size / vs.y
	cam.frustum_offset = off


## 438 (Prüfer Film r2: Wolf rechts halb abgeschnitten, 42,6 s; wolf_mess_438: ein Wolf auf dem Umweg um den Nachbarn bis 175 px
## aus dem Bild): läuft eine Figur über den Rand der Szene, geht die Linse weich ein Stück zurück (um die Mitte der Szene), bis alle
## im Bild sind, und danach langsam wieder heran. Während eines Schlags (hit) führt _hit_camera.
const RUHE_REGEL := "res://regeln/ruhe_bewegung.json"
static var _ruhe: Variant = null

static func ruhe_daten() -> Dictionary:
	if _ruhe == null:
		if FileAccess.file_exists(RUHE_REGEL):
			var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(RUHE_REGEL))
			_ruhe = j if j is Dictionary else {}
		else:
			_ruhe = {}
	return _ruhe as Dictionary

var rand_z := 1.0
# Sprungschutz (aus Ruhe 1 M2): Zeitkonstanten und Einrast-Schwelle aus regeln/ruhe_bewegung.json (dt-normiert)
func _rand_kamera(dt: float) -> void:
	var rk: Dictionary = ruhe_daten().get("rand_kamera", {})
	if cam == null or rk.is_empty():
		return
	var eps: float = float(rk["snap_eps"])
	var dt_s: float = maxf(dt, 0.0)
	if not hit.is_empty():
		var hit_tau: float = float(rk["hit_rein_s"])
		rand_z = lerpf(rand_z, 1.0, 1.0 - exp(-dt_s / hit_tau) if hit_tau > 0.0 else 1.0)
		if absf(rand_z - 1.0) < eps:
			rand_z = 1.0
		return
	var vs := get_viewport().get_visible_rect().size
	var sr := scene_rect()
	var c := sr.size / 2.0
	var m := 8.0 * vs.x / 412.0
	var need := 1.0
	for fig in figures.values():
		if not _kamera_zaehlt(fig) or fig.dead_at >= 0:
			continue
		# 438 (wolf_mess_438: Wolf 1 lief nach dem Fehlbiss an den Rand, die Linse kam erst nach): wer unterwegs ist, zählt
		# auch an den Ecken seiner Bahn, so geht die Linse schon zurück, bevor er ankommt
		var vers: Array = [Vector3.ZERO]
		if fig.unterwegs():
			for bp in fig.bahn:
				vers.append(Vector3(bp.x - fig.position.x, 0.0, bp.z - fig.position.z))
		for k in fig.kapseln():
			for v in vers:
				for q0 in [k[0], k[1]]:
					var q: Vector3 = q0 + v
					var s0: Vector2 = c + (screen_of(q) - c) / rand_z     # wo der Punkt ohne Rückzug läge
					var d: Vector2 = s0 - c
					# 438 (wolf_mess_438, Lauf 153: Wolf 1 bis 56 px draußen): mit der Dicke der Kapsel, nicht nur ihrer Achse
					var r0: float = k[2] / m_per_dp(q) * (sr.size.x / 412.0) / rand_z
					if absf(d.x) > 1.0:
						need = minf(need, (c.x - m) / (absf(d.x) + r0))
					if absf(d.y) > 1.0:
						need = minf(need, (c.y - m) / (absf(d.y) + r0))
		# 415 r4 (Lauf 181, G1): auch Waffe und Schild ganz im Bild
		for q in fig.waffen_punkte():
			var dw: Vector2 = (screen_of(q) - c) / rand_z
			if absf(dw.x) > 1.0:
				need = minf(need, (c.x - m) / absf(dw.x))
			if absf(dw.y) > 1.0:
				need = minf(need, (c.y - m) / absf(dw.y))
		# 988 (wolf_mess_438 Lauf 369: CLERIC neigte sich beim Ausweichen auf der Stelle 11 px über den Rand): eine Bewegung auf
		# der Stelle zählt mit allen Haltungen, die sie noch nimmt (Figur.reichweite), nicht nur mit der jetzigen
		var rw: Array = fig.reichweite.get(String(fig.anim.current_animation), []) if fig.anim else []
		for e in rw:
			var q: Vector3 = fig.global_transform * (e[0] as Vector3)
			var d3: Vector2 = (screen_of(q) - c) / rand_z
			var r3: float = float(e[1]) / m_per_dp(q) * (sr.size.x / 412.0) / rand_z
			if absf(d3.x) > 1.0:
				need = minf(need, (c.x - m) / (absf(d3.x) + r3))
			if absf(d3.y) > 1.0:
				need = minf(need, (c.y - m) / (absf(d3.y) + r3))
		# 438 (wolf_mess_438: Wolf 1 drehte am Rand auf der Stelle, der Kopf schwang 45 px hinaus): wer gerade läuft oder dreht,
		# zählt mit dem ganzen Kreis, den sein Körper beim Drehen überstreicht
		if fig.tween and fig.tween.is_running():
			var rr := 0.0
			for k in fig.kapseln():
				for q0 in [k[0], k[1]]:
					rr = maxf(rr, Vector2(q0.x - fig.position.x, q0.z - fig.position.z).length() + k[2])
			for v in vers:
				for dv in [Vector3(rr, 0, 0), Vector3(-rr, 0, 0), Vector3(0, 0, rr), Vector3(0, 0, -rr)]:
					var d2: Vector2 = (screen_of(fig.position + v + dv) - c) / rand_z
					if absf(d2.x) > 1.0:
						need = minf(need, (c.x - m) / absf(d2.x))
		for qp: Vector3 in _herbeirufen_punkte(fig):
			var d_hb: Vector2 = (screen_of(qp) - c) / rand_z
			if absf(d_hb.x) > 1.0:
				need = minf(need, (c.x - m) / absf(d_hb.x))
			if absf(d_hb.y) > 1.0:
				need = minf(need, (c.y - m) / absf(d_hb.y))
	need = clampf(need, RAND_Z_MIN, 1.0)
	var tau: float = float(rk["raus_s"] if need < rand_z else rk["rein_s"])
	rand_z = lerpf(rand_z, need, 1.0 - exp(-dt_s / tau) if tau > 0.0 else 1.0)
	if absf(rand_z - 1.0) < eps:
		rand_z = 1.0
	_rand_anwenden()


## 992: die Linse nach rand_z um die Mitte der Szene (aus _rand_kamera und _fit_camera); rand_p ist diese Mitte (ein Schlag beginnt dort)
var rand_p := Vector2.ZERO
func _rand_anwenden() -> void:
	var vs := get_viewport().get_visible_rect().size
	var c := scene_rect().size / 2.0
	var per := base_size / vs.y
	rand_p = Vector2(base_off.x + (c.x - vs.x / 2.0) * per, base_off.y - (c.y - vs.y / 2.0) * per)
	cam.size = base_size / rand_z
	cam.frustum_offset = rand_p + (base_off - rand_p) / rand_z


## 348.7 (Helfer Lauf 126: Heldin am Rand angeschnitten): die Mitte des Zooms so nah an [p] wie möglich, aber so, dass bei
## [z] jede stehende Figur ganz in der Szene bleibt (über dem Bedienfeld, 8 dp Rand); geht das nicht, bleibt es bei [p].
func _pivot(p: Vector2, z: float) -> Vector2:
	var vs := get_viewport().get_visible_rect().size
	var per_px := base_size / vs.y
	var half := Vector2(vs.x, vs.y) * per_px / 2.0
	var m := 8.0 * (vs.x / 412.0) * per_px
	var below := (vs.y - scene_rect().size.y) * per_px
	var lo := Vector2(base_off.x - half.x + m, base_off.y - half.y + below + m)
	var hi := Vector2(base_off.x + half.x - m, base_off.y + half.y - m)
	var k := 1.0 - 1.0 / z
	var c := p
	# erst alle; passt das nicht, wenigstens die Gruppe und der Getroffene (Helfer: Mira am linken Rand halb abgeschnitten)
	for only_party in [false, true]:
		var r := _pivot_range(p, z, k, lo, hi, only_party)
		if r[0].x <= r[1].x and r[0].y <= r[1].y:
			c.x = clampf(p.x, r[0].x, r[1].x)
			c.y = clampf(p.y, r[0].y, r[1].y)
			break
	return c


## 1453: bleibt bei Zoom [z] um die Mitte [c] jede stehende Figur ganz in der Szene (wie _pivot)?
func _pivot_passt(c: Vector2, z: float) -> bool:
	var vs := get_viewport().get_visible_rect().size
	var per_px := base_size / vs.y
	var half := Vector2(vs.x, vs.y) * per_px / 2.0
	var m := 8.0 * (vs.x / 412.0) * per_px
	var below := (vs.y - scene_rect().size.y) * per_px
	var lo := Vector2(base_off.x - half.x + m, base_off.y - half.y + below + m)
	var hi := Vector2(base_off.x + half.x - m, base_off.y + half.y - m)
	var r := _pivot_range(c, z, 1.0 - 1.0 / z, lo, hi, false)
	return c.x >= r[0].x - 1e-6 and c.x <= r[1].x + 1e-6 and c.y >= r[0].y - 1e-6 and c.y <= r[1].y + 1e-6


func _pivot_range(p: Vector2, z: float, k: float, lo: Vector2, hi: Vector2, only_party: bool) -> Array:
	var mn := Vector2(-INF, -INF)
	var mx := Vector2(INF, INF)
	for fig in figures.values():
		if not _kamera_zaehlt(fig) or fig.down:
			continue
		if only_party and fig.fighter.side != "PARTY" and fig != figures.get(hit.get("on", "")):
			continue
		var foot := _near_of(fig.position)
		var top := _near_of(fig.head())
		var wolf: bool = Figur.vier(fig.fighter)
		var w: float = (top.y - foot.y) * (0.8 if wolf else 0.45)
		var qs: Array = [Vector2(foot.x - w, foot.y), Vector2(foot.x + w, top.y)]
		# 1453 (wolf_mess_438 Seed 7, FIGHTER 83,5 s: der Kaufwolf schräg in der Hocke ist breiter als 0,8 seiner Höhe, 33 px draußen):
		# dazu die Kapseln des Körpers mit ihrer Dicke, wie _rand_kamera und wolf_mess_438 messen
		for kp: Array in fig.kapseln():
			for e: Vector3 in [kp[0], kp[1]]:
				var ne := _near_of(e)
				var rr: float = float(kp[2]) * cam.near / maxf(_tiefe(e), 0.01)
				qs.append(ne - Vector2(rr, rr))
				qs.append(ne + Vector2(rr, rr))
		for qp: Vector3 in _herbeirufen_punkte(fig):
			qs.append(_near_of(qp))
		for q in qs:
			# sichtbar bei Zoom z um c: lo ≤ c + (q - c)·z … umgestellt nach c
			mx.x = minf(mx.x, (q.x - lo.x / z) / k)
			mn.x = maxf(mn.x, (q.x - hi.x / z) / k)
			mx.y = minf(mx.y, (q.y - lo.y / z) / k)
			mn.y = maxf(mn.y, (q.y - hi.y / z) / k)
	return [mn, mx]


## Kampfkamera nah und weit (Thread Martin; Chef 14.12., 13:50: „die Kamera einfach deutlich näher ranzoomen … will die Action
## sehen. Und wenn ich dran bin, kann die Kamera ruhig weiter weggehen … Überblick … dafür hätte ich ja eigentlich meine 2D-Planung“):
## jede Meldung mit Handelndem stellt den Blick auf Handelnden und Ziel (nah); ist der Spieler dran (_done), fährt sie weit. Die Nahlinse
## liegt als letzter Faktor über Schlagzoom (_hit_camera) und Randrückzug (_rand_kamera): die rechnen weiter gegen die Grundstellung,
## vor ihnen nimmt _fokus_zuruecknehmen die Nahlinse des letzten Bilds zurück. Zahlen: daten/kampfkamera.json; KAMPFKAMERA=aus schaltet ab.
const Kampfblick = preload("res://kampf/kampfblick.gd")
var fokus: Array = []     # Kennungen, auf die die Kamera heranfährt; leer = weit
var fokus_z := 1.0     # jetziger Zoom der Nahlinse über der Grundstellung (1 = weit)
var fokus_c := Vector2.INF     # Punkt der Nahebene, der jetzt in der Mitte der Szene steht
var _fokus_roh: Array = []     # [Größe, Versatz] vor der Nahlinse, [Größe, Versatz] danach
var _fokus_leer_rest := 0.0
var _fokus_einzel_ziel: Array = []
var _fokus_einzel_rest := 0.0
var _fahrt_atmen_s := 0.0
var _akzent_el := -1.0
var _akzent_zoom := 0.0
var _akzent_ids: Array = []
var _cam_prev_size := 0.0
var _cam_prev_off := Vector2.ZERO
var _cam_prev_ok := false
static var _kk: Variant = null


static func kamera_daten() -> Dictionary:
	if _kk == null:
		var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://daten/kampfkamera.json"))
		_kk = j if j is Dictionary else {}
	var d: Dictionary = (_kk as Dictionary).duplicate(true)
	if OS.get_environment("KAMPFKAMERA") == "aus":
		d["an"] = false
	return d


func _fokus_setzen(e: Dictionary) -> void:
	var ids: Array = []
	for id: Variant in [e.get("actor"), e.get("target")]:
		if id != null and figures.has(id) and not ids.has(id):
			ids.append(id)
	if ids.is_empty():
		return
	if not is_nan(_vor_marke):     # eine Handlung beginnt: der Tipp auf die Randmarke galt nur für diesen Zug
		spieler_z = _vor_marke
		_vor_marke = NAN
	# Fokus-Glättung (aus Ruhe 2 M7): leere KERBE_*-Meldungen erzeugen kein Kamera-Jo-Jo
	if String(e.get("text", "")) == "" and e.get("cue") != null and String(e.get("cue")).begins_with("KERBE_"):
		return
	var fg: Dictionary = ruhe_daten().get("fokus_glaettung", {})
	var einzel_s: float = float(fg.get("einzel_warte_s", 0.0)) * maxf(Engine.time_scale, 1.0)
	_fokus_leer_rest = 0.0
	if ids.size() == 1 and einzel_s > 0.0 and ids != fokus:
		_fokus_einzel_ziel = ids
		_fokus_einzel_rest = einzel_s
		return
	_fokus_einzel_ziel = []
	_fokus_einzel_rest = 0.0
	if ids != fokus:
		dreh_auto = _blick_waehlen(ids)
		kamera_faehrt = true     # Charlotte 15.12. (rand_2071): ab dem Wechsel fährt sie, nicht erst ein Bild später (_fokus_kamera)
	fokus = ids


## Kamera v3: löst den weichen Kamera-Akzent bei schweren Momenten aus (Werte aus regeln/ruhe_bewegung.json).
func _akzent_pruefen(e: Dictionary) -> void:
	var kf: Dictionary = ruhe_daten().get("kamera_fahrt", {})
	if not bool(kf.get("an", false)) or not bool(kf.get("akzent_an", false)):
		return
	var actor: Variant = e.get("actor")
	var target: Variant = e.get("target")
	var cue_v: Variant = e.get("cue")
	var cue_s: String = String(cue_v) if (cue_v is String or cue_v is StringName) else ""
	var z_plus := 0.0
	var ids: Array = []
	var cues: Array = kf.get("akzent_cues", [])
	if cues.has(cue_s):
		z_plus = maxf(z_plus, float(kf.get("akzent_zoom_tod", 0.0)))
	if target != null and actor != null and int(e.get("damage", 0)) > 0:
		var tg: Variant = mars.find(target) if mars != null else null
		if tg != null:
			var w := Wucht.of(_crit(e), int(e.get("damage", 0)), int(tg.max_hp), int(e.get("hp", {}).get(target, 1)) <= 0)
			if w == Wucht.KILL:
				z_plus = maxf(z_plus, float(kf.get("akzent_zoom_tod", 0.0)))
			elif w == Wucht.CRIT:
				z_plus = maxf(z_plus, float(kf.get("akzent_zoom_krit", 0.0)))
			elif w == Wucht.HARD:
				z_plus = maxf(z_plus, float(kf.get("akzent_zoom_schwer", 0.0)))
	var wucht_v: Variant = e.get("wucht")
	if (wucht_v is String or wucht_v is StringName) and String(wucht_v) == "schwer":
		z_plus = maxf(z_plus, float(kf.get("akzent_zoom_schwer", 0.0)))
	if actor != null and figures.has(actor):
		var fa: Figur = figures[actor]
		var ist_schwer: bool = fa.ausgeholt() or fa.schlag_kommt
		if not ist_schwer and fa.angesagt != null and String(fa.angesagt.get("id", "")) == "heavy":
			ist_schwer = true
		if e.get("intents", {}).has(actor) and String((e.intents[actor][0] as Dictionary).get("id", "")) == "heavy":
			ist_schwer = true
		if ist_schwer and (int(e.get("damage", 0)) > 0 or cue_s == "FOE_STRIKES" or e.get("roll") != null):
			z_plus = maxf(z_plus, float(kf.get("akzent_zoom_schwer", 0.0)))
	if actor == null and target != null and figures.has(target):
		var ft: Figur = figures[target]
		if ft.ausgeholt() or (ft.angesagt != null and String(ft.angesagt.get("id", "")) == "heavy"):
			z_plus = maxf(z_plus, float(kf.get("akzent_zoom_schwer", 0.0)))
	if z_plus <= 0.0:
		return
	for fid: Variant in [actor, target]:
		if fid != null and figures.has(fid) and not ids.has(fid):
			ids.append(fid)
	if ids.is_empty():
		ids = fokus.duplicate()
	_akzent_el = 0.0
	_akzent_zoom = maxf(_akzent_zoom, z_plus)
	_akzent_ids = ids
	kamera_faehrt = true


func _akzent_gewicht(kf: Dictionary) -> float:
	if _akzent_el < 0.0:
		return 0.0
	var t_in: float = maxf(float(kf.get("akzent_rein_s", 0.5)), 0.01)
	var t_hold: float = maxf(float(kf.get("akzent_halte_s", 0.0)), 0.0)
	var t_out: float = maxf(float(kf.get("akzent_raus_s", 0.8)), 0.01)
	if _akzent_el < t_in:
		return _soft(_akzent_el / t_in)
	if _akzent_el < t_in + t_hold:
		return 1.0
	if _akzent_el < t_in + t_hold + t_out:
		return 1.0 - _soft((_akzent_el - t_in - t_hold) / t_out)
	return 0.0


func _fahrt_box(ids: Array, mit_waffen: bool) -> Dictionary:
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	var liste: Array = ids if not ids.is_empty() else figures.keys()
	for id: Variant in liste:
		var fig: Figur = figures.get(id)
		if fig == null or not _kamera_zaehlt(fig) or fig.dead_at >= 0:
			continue
		var qs: Array = [_near_of(fig.global_position), _near_of(fig.head())]
		for kp: Array in fig.kapseln():
			for e: Vector3 in [kp[0], kp[1]]:
				var ne := _near_of(e)
				var rr: float = float(kp[2]) * cam.near / maxf(_tiefe(e), 0.01)
				qs.append(ne - Vector2(rr, rr))
				qs.append(ne + Vector2(rr, rr))
		if mit_waffen:
			for wp: Vector3 in fig.waffen_punkte():
				qs.append(_near_of(wp))
		for qp: Vector3 in _herbeirufen_punkte(fig, true):
			qs.append(_near_of(qp))
		for q: Vector2 in qs:
			mn = mn.min(q)
			mx = mx.max(q)
	if mn.x == INF:
		return {}
	return {"mn": mn, "mx": mx}


func _partei_boden_box(kf: Dictionary) -> Dictionary:
	if not bool(kf.get("partei_boden_zeichen_an", false)) or mars == null or not mars.kerbe:
		return {}
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	var cam_l: Vector3 = to_local(cam.global_position)
	var ring_m: float = float(kf.get("partei_boden_ring_m", 0.0))
	var ring_vier_m: float = float(kf.get("partei_boden_ring_vier_m", ring_m))
	var vor_m: float = float(kf.get("partei_boden_vor_m", 0.0))
	var spreiz: float = deg_to_rad(float(kf.get("partei_boden_spreiz_grad", 0.0)))
	var n: int = maxi(int(kf.get("partei_boden_anzahl", 1)), 1)
	for fig: Figur in figures.values():
		if fig == null or not fig.visible or fig.dead_at >= 0 or fig.fighter == null or fig.fighter.side != "PARTY":
			continue
		var r: float = (ring_vier_m if Figur.vier(fig.fighter) else ring_m) + vor_m
		var d := Vector3(cam_l.x - fig.position.x, 0.0, cam_l.z - fig.position.z)
		d = d.normalized() if d.length() > 0.01 else Vector3.BACK
		for i: int in n:
			var a: float = spreiz * (float(i) - (n - 1) * 0.5)
			var q: Vector2 = _near_of(to_global(fig.position + d.rotated(Vector3.UP, a) * r))
			mn = mn.min(q)
			mx = mx.max(q)
	if mn.x == INF:
		return {}
	return {"mn": mn, "mx": mx}


## Kamera nah (Chef 28.12., 14:20: „die Grundansicht ist halt schon sehr weit weg … alle stehen in einem Haufen und die Kamera ist so
## weit weg, dass ich eigentlich primär Umgebung sehe“): wen die Fahrt im Bild hält. Mit nah_an derselbe Kreis wie im eigenen Zug
## (alle außer denen, die die Kern-Rahmung draußen lässt), dazu immer die Handelnden; ohne nah_an alle Figuren wie in Fassung 3.
func _fahrt_kreis(kf: Dictionary, dabei: Array) -> Array:
	if not bool(kf.get("nah_an", false)):
		return []
	var ids: Array = []
	for id: Variant in figures:
		if dabei.has(id) or not kern_draussen.has(id):
			ids.append(id)
	return ids


func _fahrt_ziel(kf: Dictionary, sc: Vector2, sz: Vector2, per: float, vs: Vector2, akz_w: float) -> Array:
	var nah_an: bool = bool(kf.get("nah_an", false))
	var dabei: Array = (_akzent_ids if akz_w > 0.0 and not _akzent_ids.is_empty() else fokus) + _fokus_einzel_ziel
	var alle := _fahrt_box(_fahrt_kreis(kf, dabei), bool(kf.get("alle_waffen_einbeziehen", false)))
	if alle.is_empty():
		return [1.0, sc]
	var dp_px := vs.x / 412.0
	var oben_dp: float = lerpf(float(kf.get("rahmen_oben_dp", 0.0)), float(kf.get("akzent_oben_dp", kf.get("rahmen_oben_dp", 0.0))), akz_w)
	var unten_dp: float = lerpf(float(kf.get("rahmen_unten_dp", 0.0)), float(kf.get("akzent_unten_dp", kf.get("rahmen_unten_dp", 0.0))), akz_w)
	var seite_dp: float = float(kf.get("rahmen_seite_dp", 0.0))
	var pad_mn := Vector2(seite_dp, unten_dp) * dp_px * per
	var pad_mx := Vector2(seite_dp, oben_dp) * dp_px * per
	var a_mn: Vector2 = (alle.mn as Vector2) - pad_mn
	var a_mx: Vector2 = (alle.mx as Vector2) + pad_mx
	var a_box := (a_mx - a_mn).max(Vector2(0.0001, 0.0001))
	var a_mid := (a_mn + a_mx) * 0.5
	var zbox := _partei_boden_box(kf)
	var pad_z_u := 0.0
	var pad_z_s := 0.0
	if not zbox.is_empty():
		var fg: Dictionary = ruhe_daten().get("fokus_glaettung", {})
		var rand_u_dp: float = float(fg.get("partei_unten_rand_dp", 0.0))
		var rand_s_dp: float = float(kf.get("partei_boden_seite_rand_dp", 0.0))
		pad_z_u = (float(kf.get("partei_boden_unten_dp", 0.0)) + rand_u_dp) * dp_px * per
		pad_z_s = (float(kf.get("partei_boden_seite_dp", 0.0)) + rand_s_dp) * dp_px * per
	var z_basis: float = float(kf.get("grund_zoom", 1.0))
	var z_ziel: float = z_basis
	var ziel_ids: Array = _akzent_ids if akz_w > 0.0 and not _akzent_ids.is_empty() else fokus
	var w_fokus: float = 0.0
	var c_ziel := a_mid
	if not ziel_ids.is_empty():
		var f_box_d := _fahrt_box(ziel_ids, true)
		if f_box_d.is_empty() and nah_an:     # K1-143 (Chef 01.01., 21:15): der Akzent gilt einem Gefallenen, der zählt nicht mehr; die Linse fuhr dann ganz hinaus
			f_box_d = _fahrt_box(fokus, true)
			if f_box_d.is_empty():
				f_box_d = alle
		if not f_box_d.is_empty():
			var f_mn: Vector2 = f_box_d.mn
			var f_mx: Vector2 = f_box_d.mx
			var f_size := (f_mx - f_mn).max(Vector2(0.0001, 0.0001))
			var z_min: float = float(kf.get("zug_zoom_min", z_basis))
			var z_max: float = float(kf.get("nah_zoom_max" if nah_an else "zug_zoom_max", z_basis))
			if nah_an and not alle.is_empty():
				# nah heran, aber Schlag, Waffe und Geschoss der Handelnden bleiben im Bild: ihr Kasten mit Waffen zählt zum Rahmen
				alle = {"mn": (alle.mn as Vector2).min(f_mn), "mx": (alle.mx as Vector2).max(f_mx)}
				a_mn = (alle.mn as Vector2) - pad_mn
				a_mx = (alle.mx as Vector2) + pad_mx
				a_box = (a_mx - a_mn).max(Vector2(0.0001, 0.0001))
				a_mid = (a_mn + a_mx) * 0.5
			var z_pair := clampf(minf(sz.x / f_size.x, sz.y / f_size.y), z_min, z_max)
			z_ziel = lerpf(z_min, z_pair, 0.5) if z_pair <= z_min else z_pair
			w_fokus = lerpf(float(kf.get("fokus_gewicht", 0.0)), float(kf.get("akzent_fokus_gewicht", kf.get("fokus_gewicht", 0.0))), akz_w)
			c_ziel = a_mid.lerp((f_mn + f_mx) * 0.5, w_fokus)
	if akz_w > 0.0:
		# nah: der Akzent zieht die Linse nie hinaus (seine Obergrenze stammt aus der weiten Fahrt)
		z_ziel = minf(z_ziel + _akzent_zoom * akz_w, maxf(float(kf.get("akzent_max_fokus_z", z_ziel + _akzent_zoom)), z_ziel if nah_an else 0.0))
	if bool(kf.get("atmen_an", false)):
		var t_atm: float = maxf(float(kf.get("atmen_zeit_s", 1.0)), 0.1)
		var ph := _fahrt_atmen_s * TAU / t_atm
		z_ziel += sin(ph) * float(kf.get("atmen_zoom", 0.0))
		var pan_p := float(kf.get("atmen_pan_dp", 0.0)) * dp_px * per
		c_ziel += Vector2(sin(ph * 0.7), cos(ph)) * pan_p
	var eff_rand := minf(rand_z, 1.0) if bool(kf.get("pan_spiel_aus_rand", false)) else 1.0
	var z_eff_safe := minf(sz.x / a_box.x, sz.y / a_box.y)
	if not zbox.is_empty():
		var zm: Vector2 = zbox.mn
		var zx: Vector2 = zbox.mx
		var alle_mx: Vector2 = alle.mx
		var alle_mn: Vector2 = alle.mn
		if sz.y > pad_mx.y + pad_mn.y:
			z_eff_safe = minf(z_eff_safe, (sz.y - pad_mx.y - pad_mn.y) / maxf(alle_mx.y - alle_mn.y, 0.0001))
		if sz.y > pad_mx.y + pad_z_u:
			z_eff_safe = minf(z_eff_safe, (sz.y - pad_mx.y - pad_z_u) / maxf(alle_mx.y - zm.y, 0.0001))
		if sz.x > pad_z_s:
			z_eff_safe = minf(z_eff_safe, (sz.x - pad_z_s) / maxf(a_mx.x - zm.x, 0.0001))
			z_eff_safe = minf(z_eff_safe, (sz.x - pad_z_s) / maxf(zx.x - a_mn.x, 0.0001))
		if sz.x > 2.0 * pad_z_s:
			z_eff_safe = minf(z_eff_safe, (sz.x - 2.0 * pad_z_s) / maxf(zx.x - zm.x, 0.0001))
	var z_safe_fokus := z_eff_safe / maxf(eff_rand, 0.01)
	z_ziel = clampf(z_ziel, minf(z_basis, maxf(z_safe_fokus, 1.0)), maxf(z_safe_fokus, 1.0))
	if nah_an:
		# das Kneifen des Spielers gilt auch bei den Angriffen, in denselben Grenzen wie im eigenen Zug (_eigen_ziel)
		var sp: Dictionary = kamera_daten().get("spieler", {})
		z_ziel = clampf(z_ziel * spieler_z, float(sp.get("zoom_min", 0.8)), maxf(float(sp.get("zoom_max", 2.0)), z_ziel))
	var z_eff_ziel := eff_rand * z_ziel
	if not zbox.is_empty():
		var inv_z := 1.0 / maxf(z_eff_ziel, 0.01)
		var z_pad := Vector2(pad_z_s, pad_z_u) * inv_z
		a_mx = Vector2(a_mx.x, (alle.mx as Vector2).y + pad_mx.y * inv_z)
		a_mn = Vector2(a_mn.x, (alle.mn as Vector2).y - pad_mn.y * inv_z)
		a_mn = a_mn.min((zbox.mn as Vector2) - z_pad)
		a_mx = a_mx.max((zbox.mx as Vector2) + Vector2(z_pad.x, 0.0))
		a_mid = (a_mn + a_mx) * 0.5
	var half := sz / (2.0 * maxf(z_eff_ziel, 0.01))
	var c_lo := a_mx - half
	var c_hi := a_mn + half
	if c_lo.x <= c_hi.x:
		c_ziel.x = clampf(c_ziel.x, c_lo.x, c_hi.x)
	else:
		c_ziel.x = a_mid.x
	if c_lo.y <= c_hi.y:
		c_ziel.y = clampf(c_ziel.y, c_lo.y, c_hi.y)
	else:
		c_ziel.y = a_mid.y
	return [z_ziel, c_ziel]


func _fahrt_dreh_ziel(kf: Dictionary, akz_w: float) -> float:
	if not bool(kf.get("dreh_an", false)):
		return _dreh_klemmen(dreh_spieler if fokus.is_empty() else dreh_auto)
	if bool(kf.get("dreh_nur_ohne_kulisse", true)) and _kulisse != null:
		return _dreh_klemmen(dreh_spieler if fokus.is_empty() else dreh_auto)
	var ziel := float(kf.get("dreh_grund_grad", 0.0)) + dreh_spieler
	var ids: Array = _akzent_ids if akz_w > 0.0 and not _akzent_ids.is_empty() else fokus
	if not ids.is_empty():
		var lead := String(ids[0])
		var fig: Figur = figures.get(lead)
		if fig != null and fig.fighter != null:
			if fig.fighter.side == "FOES":
				ziel = float(kf.get("dreh_foe_grad", 0.0)) + dreh_spieler
			elif lead == "merc":
				ziel = float(kf.get("dreh_merc_grad", 0.0)) + dreh_spieler
			else:
				ziel = float(kf.get("dreh_hero_grad", 0.0)) + dreh_spieler
	if akz_w > 0.0:
		ziel += float(kf.get("akzent_dreh_plus_grad", 0.0)) * akz_w
	var basis_ziel := ziel
	if bool(kf.get("atmen_an", false)):
		var t_atm: float = maxf(float(kf.get("atmen_zeit_s", 1.0)), 0.1)
		ziel += sin(_fahrt_atmen_s * TAU / t_atm * 0.5) * float(kf.get("atmen_dreh_grad", 0.0))
	if not ids.is_empty():
		var mit_hind: bool = ort != "hoehle"
		if ids != _ausweich_ids:
			_ausweich_ids = ids.duplicate()
			_ausweich_winkel = NAN
		if not is_nan(_ausweich_winkel):
			return _dreh_klemmen(_ausweich_winkel)
		if _blick_verdeckt(basis_ziel, ids, mit_hind):
			_ausweich_winkel = _dreh_klemmen(_minimal_ausweichen(basis_ziel, ids, mit_hind))
			return _ausweich_winkel
	return _dreh_klemmen(ziel)


## die Linse des letzten Bilds ohne Nahlinse (nur wenn seitdem niemand sonst die Linse gesetzt hat, etwa _fit_camera)
func _fokus_zuruecknehmen() -> void:
	if _fokus_roh.is_empty() or cam == null:
		return
	if is_equal_approx(cam.size, float(_fokus_roh[2])) and cam.frustum_offset.is_equal_approx(_fokus_roh[3]):
		cam.size = _fokus_roh[0]
		cam.frustum_offset = _fokus_roh[1]
	_fokus_roh = []


## Ziel der Nahlinse: [Zoom, Mitte auf der Nahebene], aus den Körpern (Kapseln mit Dicke), Köpfen und Waffen der Figuren im Fokus
func _fokus_ziel(d: Dictionary, sc: Vector2) -> Array:
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	for id: Variant in fokus:
		var fig: Figur = figures.get(id)
		if fig == null or not _kamera_zaehlt(fig):
			continue
		var qs: Array = [_near_of(fig.position), _near_of(fig.head())]
		for kp: Array in fig.kapseln():
			for e: Vector3 in [kp[0], kp[1]]:
				var ne := _near_of(e)
				var rr: float = float(kp[2]) * cam.near / maxf(_tiefe(e), 0.01)
				qs.append(ne - Vector2(rr, rr))
				qs.append(ne + Vector2(rr, rr))
		for w: Vector3 in fig.waffen_punkte():
			qs.append(_near_of(w))
		for qp: Vector3 in _herbeirufen_punkte(fig):
			qs.append(_near_of(qp))
		for q: Vector2 in qs:
			mn = mn.min(q)
			mx = mx.max(q)
	if mn.x == INF:
		return [1.0, sc]
	var vs := get_viewport().get_visible_rect().size
	var per := base_size / vs.y
	var sz := scene_rect().size * per
	var box := (mx - mn).max(Vector2(0.0001, 0.0001))
	var z := minf(float(d.get("rahmen_hoehe", 0.6)) * sz.y / box.y, float(d.get("rahmen_breite", 0.8)) * sz.x / box.x)
	z = clampf(z, 1.0, float(d.get("zoom_max", 2.0)))
	# über den Köpfen Platz für Ansagen und Namen (ansage_536): oben_dp am Schirm, beim Zoom z in Maß der Nahebene
	var oben: float = float(d.get("oben_dp", 0.0)) * (vs.x / 412.0) * per / z
	if oben > 0.0:
		mx.y += oben
		box = (mx - mn).max(Vector2(0.0001, 0.0001))
		z = clampf(minf(float(d.get("rahmen_hoehe", 0.6)) * sz.y / box.y, float(d.get("rahmen_breite", 0.8)) * sz.x / box.x), 1.0, float(d.get("zoom_max", 2.0)))
	var fg: Dictionary = ruhe_daten().get("fokus_glaettung", {})
	if bool(fg.get("partei_unten_schutz", false)):
		var rand_u: float = float(fg.get("partei_unten_rand_dp", 0.0)) * (vs.x / 412.0) * per
		var erweitert := false
		for fid: Variant in figures:
			var pfig: Figur = figures[fid]
			if pfig == null or not pfig.visible or pfig.dead_at >= 0 or pfig.fighter == null or pfig.fighter.side != "PARTY":
				continue
			var fy: float = _near_of(pfig.position).y - rand_u
			if fy < mn.y:
				mn.y = fy
				erweitert = true
		if erweitert:
			box = (mx - mn).max(Vector2(0.0001, 0.0001))
			z = clampf(minf(float(d.get("rahmen_hoehe", 0.6)) * sz.y / box.y, float(d.get("rahmen_breite", 0.8)) * sz.x / box.x), 1.0, float(d.get("zoom_max", 2.0)))
	var c := (mn + mx) / 2.0
	c.y += box.y * float(d.get("mitte_hoch", 0.0))
	return [z, c]


## Kampfkamera im eigenen Zug (Chef 25.12., 10:21, Daumen auf „Kampfkamera im eigenen Zug, links heute, rechts Vorschau“): ist der
## Spieler dran (kein Fokus), rahmt die Linse den Kern statt der ganzen Arena: Held, Gefährten und alle Gegner; draußen bleiben darf
## nur, wer die Rolle draussen_rolle hat und mehr als kern_m weiter weg steht als der nächste Gegner. Der Kernkasten (Kapseln mit
## Dicke, Fuß, Scheitel) füllt höchstens rahmen_breite der Szene, seine Oberkante liegt unter Namensleiste und Ansage, seine
## Unterkante über „unten“. Nie weiter als die Grundstellung. Zahlen: daten/kampfkamera.json „eigen“. Gibt [Zoom, Mitte Nahebene].
var kern_z := 1.0     # Zoom der Kern-Rahmung über der Grundstellung
var kern_draussen: Array = []     # Kennungen, die die Kern-Rahmung draußen lässt (Tests: sie dürfen im eigenen Zug über den Rand ragen)
var weit_z := 1.0     # Ziel-Zoom, wenn die Kamera weit steht (Kern-Rahmung mal Kneifen des Spielers)
var _kern: Array = []

func _eigen_ziel(d: Dictionary, sc: Vector2) -> Array:
	var e: Dictionary = d.get("eigen", {})
	var sp: Dictionary = d.get("spieler", {})
	var held: Figur = figures.get("hero")
	if not bool(e.get("an", false)) or held == null or not held.visible or held.dead_at >= 0:
		kern_z = 1.0
		kern_draussen = []
		_kern = []
		return [spieler_z, sc]
	# die Rahmung gilt weiter, solange die neu gerechnete um weniger als ruhe_anteil abweicht (Zoom, Mitte in Szenenbreiten): wer auf
	# der Stelle atmet oder sich umsieht, bewegt die Linse nicht
	var neu := _kern_rechnen(e, held, sc)
	var ruhe: float = float(e.get("ruhe_anteil", 0.0))
	var breite: float = scene_rect().size.x * base_size / get_viewport().get_visible_rect().size.y
	if _kern.is_empty() or neu[2] != _kern[2] or absf(float(neu[0]) / float(_kern[0]) - 1.0) > ruhe or (neu[1] as Vector2).distance_to(_kern[1]) > ruhe * breite:
		_kern = neu
	kern_z = float(_kern[0])
	kern_draussen = _kern[2]
	var z := clampf(kern_z * spieler_z, float(sp.get("zoom_min", 0.8)), maxf(float(sp.get("zoom_max", 2.0)), kern_z))
	return [z, _kern[1]]


func _kern_rechnen(e: Dictionary, held: Figur, sc: Vector2) -> Array:
	var d_nah := INF
	for fig: Figur in figures.values():
		if _kamera_zaehlt(fig) and fig.dead_at < 0 and fig.fighter.side != "PARTY":
			d_nah = minf(d_nah, Vector2(fig.position.x - held.position.x, fig.position.z - held.position.z).length())
	var vs := get_viewport().get_visible_rect().size
	var per := base_size / vs.y
	var mn := Vector2(INF, INF)
	var mx := Vector2(-INF, -INF)
	var raus: Array = []
	var zahl := 0
	for id: Variant in figures:
		var fig: Figur = figures[id]
		if not _kamera_zaehlt(fig) or fig.dead_at >= 0:
			continue
		zahl += 1
		var ab: float = Vector2(fig.position.x - held.position.x, fig.position.z - held.position.z).length()
		if fig.fighter.side != "PARTY" and not _im_herbeirufen(fig) and ab > d_nah + float(e.get("kern_m", INF)) and Arena.rollen(fig.fighter).has(String(e.get("draussen_rolle", ""))):
			raus.append(id)
			continue
		var qs: Array = [_near_of(fig.position), _near_of(Vector3(fig.position.x, fig.head().y, fig.position.z))]
		var kaps: Array = fig.kapseln()
		if kaps.is_empty():     # Ersatzfigur ohne Gerüst (Bau ohne Kaufmodelle): Breite als Anteil der Höhe, wie abstand_567 den Körper misst
			var halb: float = (qs[1].y - qs[0].y) * float(e.get("ohne_kapseln_vier" if Figur.vier(fig.fighter) else "ohne_kapseln", 0.0))
			qs.append(qs[0] - Vector2(halb, 0.0))
			qs.append(qs[0] + Vector2(halb, 0.0))
		for kp: Array in kaps:
			for q: Vector3 in [kp[0], kp[1]]:
				var nq := _near_of(q)
				# Dicke im Maß des Bildrands (m_per_dp, wie _rand_kamera und rand_2071), so wie die abgenommene Vorschau gemessen hat
				var rr: float = float(kp[2]) / m_per_dp(q) * (vs.x / 412.0) * per
				qs.append(nq - Vector2(rr, rr))
				qs.append(nq + Vector2(rr, rr))
		for qp: Vector3 in _herbeirufen_punkte(fig):
			qs.append(_near_of(qp))
		for q2: Vector2 in qs:
			mn = mn.min(q2)
			mx = mx.max(q2)
	var sz := scene_rect().size * per
	var box := (mx - mn).max(Vector2(0.0001, 0.0001))
	# Platz oben (dp am Schirm): Namensleiste, ab leiste_zwei_ab Figuren zweizeilig, und die Ansage mit Balken über dem obersten Scheitel
	var leiste: float = float(e.get("leiste_zwei_dp", 0.0)) if zahl >= int(e.get("leiste_zwei_ab", 99)) else float(e.get("leiste_dp", 0.0))
	var oben: float = (leiste + float(e.get("ansage_dp", 0.0))) * (vs.x / 412.0) * per
	var z_frei := maxf(minf(float(e.get("rahmen_breite", 1.0)) * sz.x / box.x, (float(e.get("unten", 1.0)) * sz.y - oben) / box.y), 1.0)
	# stehen alle dicht beieinander, bleibt die Linse bei zoom_max (nicht näher als die abgenommene Vorschau); der Kasten rückt dann
	# um die halbe frei gewordene Höhe tiefer
	var z := minf(z_frei, maxf(float(e.get("zoom_max", INF)), 1.0))
	oben += box.y * (z_frei - z) / 2.0
	# waagerecht mittig, die Oberkante des Kastens genau unter dem Platz oben (auf der Nahebene liegt oben bei größerem y)
	return [z, Vector2((mn.x + mx.x) / 2.0, mx.y - (sz.y / 2.0 - oben) / z) if z > 1.0 else sc, raus]


func _fokus_kamera(dt: float) -> void:
	if cam == null:
		return
	var dt_s: float = maxf(dt, 0.0)
	var kf_cfg: Dictionary = ruhe_daten().get("kamera_fahrt", {})
	var fahrt_an: bool = bool(kf_cfg.get("an", false))
	if dt_s > 0.0:
		if _fokus_leer_rest > 0.0:
			_fokus_leer_rest -= dt_s
			if _fokus_leer_rest <= 0.0:
				_fokus_leer_rest = 0.0
				fokus = []
		if not _fokus_einzel_ziel.is_empty() and _fokus_einzel_rest > 0.0:
			_fokus_einzel_rest -= dt_s
			if _fokus_einzel_rest <= 0.0:
				var ez: Array = _fokus_einzel_ziel
				_fokus_einzel_ziel = []
				_fokus_einzel_rest = 0.0
				if ez != fokus:
					dreh_auto = _blick_waehlen(ez)
					kamera_faehrt = true
				fokus = ez
		if fahrt_an:
			_fahrt_atmen_s += dt_s
			if _akzent_el >= 0.0:
				_akzent_el += dt_s
				var gesamt: float = float(kf_cfg.get("akzent_rein_s", 0.5)) + float(kf_cfg.get("akzent_halte_s", 0.0)) + float(kf_cfg.get("akzent_raus_s", 0.8))
				if _akzent_el >= gesamt:
					_akzent_el = -1.0
					_akzent_zoom = 0.0
					_akzent_ids = []
	var d: Dictionary = kamera_daten()
	var vs := get_viewport().get_visible_rect().size
	var sr := scene_rect()
	var per := base_size / vs.y
	var sz := sr.size * per
	var c0 := sr.size / 2.0
	var sc := Vector2(base_off.x + (c0.x - vs.x / 2.0) * per, base_off.y - (c0.y - vs.y / 2.0) * per)     # Mitte der Szene, Nahebene
	if fokus_c == Vector2.INF:
		fokus_c = sc
	var an := bool(d.get("an", true))
	if not fokus.is_empty() and not is_nan(_vor_marke):     # eine Handlung beginnt: der Tipp auf die Randmarke galt nur für diesen Zug
		spieler_z = _vor_marke
		_vor_marke = NAN
	var nah: Dictionary = d.get("nah", {})
	var dr: Dictionary = d.get("dreh", {})
	var akz_w := _akzent_gewicht(kf_cfg) if fahrt_an else 0.0
	# Fassung A (Chef 28.12., 12:27: „Der Kampfkamera, ja … am Schluss … Kamerafahrten, die nicht springen“): die Fahrt gilt für die
	# Angriffe (Fokus oder Akzent); im eigenen Zug steht die Linse wie ohne Fahrt nah am Kern (_eigen_ziel), ohne Atmen, mit Kneifen,
	# Randmarke und Einrasten. Dazwischen führen dieselben Federn; klingt ein Akzent im eigenen Zug aus, wandert das Ziel mit seinem
	# Gewicht stetig von der Fahrt zur Kern-Rahmung. Steht die Linse dort, gelten für die Hand des Spielers die Zeiten ohne Fahrt.
	# nah: wartet eine Einzelmeldung auf ihren Fokus (einzel_warte_s), fährt die Linse schon zu ihr hin, damit eine Figur, die die
	# Kern-Rahmung draußen ließ, im Bild ist, wenn ihre Handlung beginnt
	var kommt: bool = bool(kf_cfg.get("nah_an", false)) and not _fokus_einzel_ziel.is_empty()
	var eigen: bool = not fahrt_an or (fokus.is_empty() and akz_w <= 0.0 and not kommt)
	if eigen and fokus.is_empty() and akz_w <= 0.0:
		_ausweich_ids = []
		_ausweich_winkel = NAN
	if not eigen or not fokus.is_empty():
		_eigen_steht = false
	var dreh_ziel := 0.0
	if an:
		dreh_ziel = dreh_spieler if fokus.is_empty() else dreh_auto
		if fahrt_an and not eigen:
			var dreh_f := _fahrt_dreh_ziel(kf_cfg, akz_w)
			dreh_ziel = dreh_f if not fokus.is_empty() else dreh_spieler + rad_to_deg(angle_difference(deg_to_rad(dreh_spieler), deg_to_rad(dreh_f))) * akz_w
		dreh_ziel = _dreh_klemmen(dreh_ziel)
	var td_base: float = float(kf_cfg.get("dreh_zeit_s", dr.get("zeit_s", 0.5))) if fahrt_an and not _eigen_steht else float(dr.get("zeit_s", 0.5))
	var td := td_base * 0.5
	var dreh_snap: float = float(kf_cfg.get("dreh_snap_grad", 0.2)) if fahrt_an else 0.2
	var nutze_wisch: bool = eigen and fokus.is_empty() and _dreh_max() <= 0.0 and not is_nan(_dreh_wisch_ziel) and is_equal_approx(_dreh_wisch_wrap, dreh_spieler)
	if not nutze_wisch:
		_dreh_wisch_ziel = NAN
		_dreh_wisch_wrap = NAN
	if dt_s > 0.0:
		var dz := _dreh_wisch_ziel if nutze_wisch else (dreh_jetzt + rad_to_deg(angle_difference(deg_to_rad(dreh_jetzt), deg_to_rad(dreh_ziel))))
		if is_nan(_g_dreh) or (fokus.is_empty() and is_equal_approx(dreh_jetzt, dreh_ziel) and eigen and not nutze_wisch):
			_g_dreh = dreh_jetzt
		var g := _feder(_g_dreh, dz, _vg_dreh, td, dt_s)
		_g_dreh = g[0]
		_vg_dreh = g[1]
		var r := _feder(dreh_jetzt, _g_dreh, _v_dreh, td, dt_s)
		dreh_jetzt = wrapf(r[0], -180.0, 180.0)
		var shift: float = dreh_jetzt - float(r[0])
		if shift != 0.0:
			_g_dreh += shift
			if nutze_wisch:
				_dreh_wisch_ziel += shift
		_v_dreh = r[1]
		var dreh_err_deg := absf(_dreh_wisch_ziel - dreh_jetzt) if nutze_wisch else rad_to_deg(absf(angle_difference(deg_to_rad(dreh_jetzt), deg_to_rad(dreh_ziel))))
		if eigen and dreh_err_deg < dreh_snap:
			dreh_jetzt = dreh_ziel
			_v_dreh = 0.0
			_g_dreh = dreh_ziel
			_vg_dreh = 0.0
			_dreh_wisch_ziel = NAN
			_dreh_wisch_wrap = NAN
	_drehen_anwenden()
	var ziel: Array = _eigen_ziel(d, sc) if an else [1.0, sc]
	weit_z = float(ziel[0])
	if fahrt_an and an:
		# wie ohne Fahrt verlässt die Linse im eigenen Zug den Ausschnitt der Grundstellung nie (sonst endet die Kulisse); dort klemmt
		# erst das Anwenden, hier schon das Ziel, weil die Fahrt beim Anwenden nicht klemmt
		var ez: float = float(ziel[0])
		var frei := (Vector2((base_size - base_size / ez) * vs.x / vs.y, base_size - base_size / ez) / 2.0).abs()
		var rest := (sc - base_off) / ez
		ziel[1] = ((ziel[1] as Vector2) - rest).clamp(base_off - frei, base_off + frei) + rest
		if not eigen and not verhuellt:
			var fz: Array = _fahrt_ziel(kf_cfg, sc, sz, per, vs, akz_w)
			ziel = fz if not fokus.is_empty() or kommt else [lerpf(float(ziel[0]), float(fz[0]), akz_w), (ziel[1] as Vector2).lerp(fz[1], akz_w)]
	elif an and not fokus.is_empty() and not verhuellt:
		ziel = _fokus_ziel(nah, sc)
	var tau: float = 0.5
	if fahrt_an and not _eigen_steht:
		tau = float(kf_cfg.get("hin_s", 0.72) if not eigen else kf_cfg.get("zurueck_s", 0.85))
	else:
		tau = float(nah.get("hin_s", 0.35) if not fokus.is_empty() else nah.get("zurueck_s", 0.6))
	tau *= 0.5     # zwei Federn hintereinander (wie beim Drehen)
	var snap_z: float = float(kf_cfg.get("snap_z_eps", 0.002)) if fahrt_an else 0.002
	var snap_v: float = float(kf_cfg.get("snap_v_eps", 0.01)) if fahrt_an else 0.01
	if is_nan(_g_z):
		_g_z = fokus_z
		_g_c = fokus_c
	if dt_s > 0.0:
		var gz := _feder(_g_z, float(ziel[0]), _vg_z, tau, dt_s)
		_g_z = gz[0]
		_vg_z = gz[1]
		var cz0: Vector2 = ziel[1]
		var gx := _feder(_g_c.x, cz0.x, _vg_c.x, tau, dt_s)
		var gy := _feder(_g_c.y, cz0.y, _vg_c.y, tau, dt_s)
		_g_c = Vector2(gx[0], gy[0])
		_vg_c = Vector2(gx[1], gy[1])
		var rz := _feder(fokus_z, _g_z, _v_z, tau, dt_s)
		fokus_z = rz[0]
		_v_z = rz[1]
		var cz: Vector2 = _g_c
		var rx := _feder(fokus_c.x, cz.x, _v_c.x, tau, dt_s)
		var ry := _feder(fokus_c.y, cz.y, _v_c.y, tau, dt_s)
		fokus_c = Vector2(rx[0], ry[0])
		_v_c = Vector2(rx[1], ry[1])
		# die Rückfahrt ist zu Ende, sobald der Zoom angekommen ist; die Mitte wiegt mit den Figuren (Krogg, Saat 7: das Ziel der
		# Kern-Rahmung wechselt etwa jede Sekunde um einige Pixel) und fängt sich mit den Zeiten ohne Fahrt wie auf main
		if eigen and fokus.is_empty() and absf(fokus_z - float(ziel[0])) < snap_z * float(ziel[0]) and absf(_v_z) < snap_v:
			_eigen_steht = true
		if eigen and fokus.is_empty() and absf(fokus_z - float(ziel[0])) < snap_z * float(ziel[0]) and absf(_v_z) < snap_v and fokus_c.distance_to(ziel[1]) < per:
			fokus_z = float(ziel[0])
			fokus_c = ziel[1]
			_v_z = 0.0
			_v_c = Vector2.ZERO
			_g_z = fokus_z
			_g_c = fokus_c
			_vg_z = 0.0
			_vg_c = Vector2.ZERO
	var stand := Vector4(fokus_z, fokus_c.x, fokus_c.y, dreh_jetzt)
	var wisch_aktiv: bool = eigen and fokus.is_empty() and _dreh_max() <= 0.0 and not is_nan(_dreh_wisch_ziel) and is_equal_approx(_dreh_wisch_wrap, dreh_spieler)
	var am_ziel_dreh: bool = (absf(_dreh_wisch_ziel - dreh_jetzt) < dreh_snap) if wisch_aktiv else (absf(angle_difference(deg_to_rad(dreh_jetzt), deg_to_rad(dreh_ziel))) < deg_to_rad(dreh_snap))
	var am_ziel: bool = absf(fokus_z - float(ziel[0])) < snap_z * float(ziel[0]) and fokus_c.distance_to(ziel[1]) < per \
		and am_ziel_dreh
	kamera_faehrt = _fokus_leer_rest > 0.0 or not stand.is_equal_approx(_stand_vor) or not am_ziel
	if fahrt_an and an and not eigen and not verhuellt:
		# bei den Angriffen atmet die Linse und erreicht ihr Ziel nie genau: „steht“ heißt dort, sie liegt innerhalb der Atemgrenzen
		# um ihr Ziel und kein Akzent läuft (sonst messen rand_2071, wolf_mess_438 und zustaende_563 bei den Angriffen nichts mehr);
		# dazu ruhe_anteil für das Wiegen der Figuren, wie in der Kern-Rahmung. Die Ansagen gleiten dann wieder (kampf_ui._gleiten)
		var wieg: float = float((d.get("eigen", {}) as Dictionary).get("ruhe_anteil", 0.0))
		var pan: float = float(kf_cfg.get("atmen_pan_dp", 0.0)) * vs.x / 412.0 * per + sz.x * wieg
		var ab: Vector2 = (fokus_c - (ziel[1] as Vector2)).abs()
		kamera_faehrt = _fokus_leer_rest > 0.0 or akz_w > 0.0 or absf(fokus_z / float(ziel[0]) - 1.0) > float(kf_cfg.get("atmen_zoom", 0.0)) + wieg or ab.x > pan or ab.y > pan \
			or absf(angle_difference(deg_to_rad(dreh_jetzt), deg_to_rad(dreh_ziel))) > deg_to_rad(float(kf_cfg.get("atmen_dreh_grad", 0.0)))
	_stand_vor = stand
	if absf(fokus_z - 1.0) < 0.0001 and fokus_c.is_equal_approx(sc):
		if dt_s > 0.0:
			_cam_prev_size = cam.size
			_cam_prev_off = cam.frustum_offset
			_cam_prev_ok = true
		return
	var roh := [cam.size, cam.frustum_offset]
	var off := Vector2.ZERO
	if fahrt_an and bool(kf_cfg.get("pan_spiel_aus_rand", false)):
		var hit_aktiv: bool = not hit.is_empty()
		var hit_z_raw: float = (base_size / maxf(cam.size, 0.001)) if hit_aktiv else 1.0
		var hit_off_ohne_jolt: Vector2 = (cam_p + (base_off - cam_p) / maxf(cam_z, 0.001)) if hit_aktiv else base_off
		var hit_jolt: Vector2 = (cam.frustum_offset - hit_off_ohne_jolt) if hit_aktiv else Vector2.ZERO
		var z_basis_eff: float = minf(rand_z, 1.0) * fokus_z
		var z_eff_ziel: float = z_basis_eff
		var c_eff_ziel: Vector2 = fokus_c
		if hit_aktiv and hit_z_raw > 1.0001:
			var alle_h: Dictionary = _fahrt_box(_fahrt_kreis(kf_cfg, fokus), false)
			var dp_px_h: float = vs.x / 412.0
			var pad_s_h: float = float(kf_cfg.get("rahmen_seite_dp", 0.0)) * dp_px_h * per
			var pad_o_h: float = float(kf_cfg.get("akzent_oben_dp", kf_cfg.get("rahmen_oben_dp", 0.0))) * dp_px_h * per
			var pad_u_h: float = float(kf_cfg.get("akzent_unten_dp", kf_cfg.get("rahmen_unten_dp", 0.0))) * dp_px_h * per
			z_eff_ziel = z_basis_eff * hit_z_raw
			if not alle_h.is_empty():
				var a_mn_h: Vector2 = (alle_h.mn as Vector2) - Vector2(pad_s_h, pad_u_h)
				var a_mx_h: Vector2 = (alle_h.mx as Vector2) + Vector2(pad_s_h, pad_o_h)
				var a_box_h: Vector2 = (a_mx_h - a_mn_h).max(Vector2(0.0001, 0.0001))
				var z_lim_h: float = maxf(minf(sz.x / a_box_h.x, sz.y / a_box_h.y), 0.1)
				# nah: die Linse steht schon am Rahmen (oder der Spieler hat näher gekniffen); der Schlag zieht sie dann nicht hinaus
				z_eff_ziel = minf(z_eff_ziel, maxf(z_lim_h, z_basis_eff))
			var hit_frac: float = clampf((z_eff_ziel - z_basis_eff) / maxf(z_basis_eff * (hit_z_raw - 1.0), 0.0001), 0.0, 1.0)
			# Fassung A: der Schwenk zum Getroffenen kommt und geht mit dem Schlagzoom (hz); vorher hielt er voll bis zum letzten Bild
			# des Schlags und sprang dann zurück (gemessen Späher, Saat 7: 25 px in einem Bild)
			c_eff_ziel = fokus_c.lerp(cam_p, hit_frac * float(hit.get("hz", 1.0)) * float(kf_cfg.get("hit_fokus_anteil", 0.5)))
			if not alle_h.is_empty():
				var half_h: Vector2 = sz / (2.0 * maxf(z_eff_ziel, 0.01))
				var c_lo_h: Vector2 = ((alle_h.mx as Vector2) + Vector2(pad_s_h, pad_o_h)) - half_h
				var c_hi_h: Vector2 = ((alle_h.mn as Vector2) - Vector2(pad_s_h, pad_u_h)) + half_h
				var mid_h: Vector2 = ((alle_h.mn as Vector2) + (alle_h.mx as Vector2)) * 0.5
				# nah: das Klemmen auf den Rahmen kommt und geht mit dem Schlagzoom (hz); steht die Linse schon am Rahmen, sprang die
				# Mitte sonst im ersten Bild des Schlags auf die Kastenmitte (gemessen Späher, Saat 7: 31 px in einem Bild)
				var klemm := Vector2(clampf(c_eff_ziel.x, c_lo_h.x, c_hi_h.x) if c_lo_h.x <= c_hi_h.x else mid_h.x,
					clampf(c_eff_ziel.y, c_lo_h.y, c_hi_h.y) if c_lo_h.y <= c_hi_h.y else mid_h.y)
				c_eff_ziel = c_eff_ziel.lerp(klemm, float(hit.get("hz", 1.0)))
		var size_neu: float = base_size / maxf(z_eff_ziel, 0.01)
		off = c_eff_ziel - (sc - base_off) / maxf(z_eff_ziel, 0.01) + hit_jolt
		if dt_s > 0.0 and _cam_prev_ok:
			var max_ds: float = float(kf_cfg.get("max_dsize_je_bild_pct", 0.0)) / 100.0
			if max_ds > 0.0 and _cam_prev_size > 0.0:
				var lo_s: float = _cam_prev_size * (1.0 - max_ds)
				var hi_s: float = _cam_prev_size * (1.0 + max_ds)
				size_neu = clampf(size_neu, lo_s, hi_s)
				var z_clamped: float = base_size / maxf(size_neu, 0.001)
				if not hit_aktiv:
					fokus_z = z_clamped / maxf(minf(rand_z, 1.0), 0.01)
				off = c_eff_ziel - (sc - base_off) / maxf(z_clamped, 0.01) + hit_jolt
			var max_doff: float = float(kf_cfg.get("max_doff_je_bild_px", 0.0))
			if max_doff > 0.0:
				var px_scale: float = sr.size.y / maxf(size_neu, 0.001)
				var dfo: Vector2 = off - _cam_prev_off
				var l1_px: float = (absf(dfo.x) + absf(dfo.y)) * px_scale
				if l1_px > max_doff:
					off = _cam_prev_off + dfo * (max_doff / l1_px)
		cam.size = size_neu
		cam.frustum_offset = off
	else:
		var s := base_size / fokus_z
		off = fokus_c - (sc - base_off) / fokus_z
		var asp := vs.x / vs.y
		var spiel := Vector2((base_size - s) * asp, base_size - s) / 2.0
		off = off.clamp(base_off - spiel.abs(), base_off + spiel.abs()) if fokus_z >= 1.0 else base_off + (off - base_off).clamp(-spiel.abs(), spiel.abs())
		cam.size = cam.size / fokus_z
		cam.frustum_offset = off + (cam.frustum_offset - base_off) / fokus_z
	_fokus_roh = [roh[0], roh[1], cam.size, cam.frustum_offset]
	if dt_s > 0.0:
		_cam_prev_size = cam.size
		_cam_prev_off = cam.frustum_offset
		_cam_prev_ok = true


## Teil 2: Drehwinkel (Grad) um die Hochachse durch die Mitte der Arena; [dreh_spieler] stellt der Spieler in seinem Zug (zwei
## Finger drehen und kneifen wie auf der Geländekarte, ein Finger wischt), [dreh_auto] rechnet _blick_waehlen bei jeder Handlung
var dreh_spieler := 0.0
var dreh_auto := 0.0
var dreh_jetzt := 0.0
var _ausweich_ids: Array = []
var _ausweich_winkel := NAN
var spieler_z := 1.0
var kamera_faehrt := false
var _eigen_steht := false     # Fassung A: die Rückfahrt in den eigenen Zug ist zu Ende, der Zoom der Kern-Rahmung erreicht (bis zur nächsten Handlung)
var _stand_vor := Vector4.ZERO
var _v_dreh := 0.0
var _g_dreh := NAN
var _vg_dreh := 0.0
var _dreh_wisch_ziel := NAN
var _dreh_wisch_wrap := NAN
var _g_z := NAN
var _g_c := Vector2.ZERO
var _vg_z := 0.0
var _vg_c := Vector2.ZERO
var _v_z := 0.0
var _v_c := Vector2.ZERO


## gedämpfte Feder ohne Überschwingen: [x] zum Ziel [z] mit Geschwindigkeit [v], Zeit [t] (s) für den Großteil des Wegs; gibt [x, v]
static func _feder(x: float, z: float, v: float, t: float, dt: float) -> Array:
	var om := 2.0 / maxf(t, 0.001)
	var k := om * dt
	var e := 1.0 / (1.0 + k + 0.48 * k * k + 0.235 * k * k * k)
	var ch := x - z
	var tmp := (v + om * ch) * dt
	return [z + (ch + tmp) * e, (v - om * tmp) * e]
var _kulisse_gedreht := false
var _hoehlenlicht: Hoehlenlicht = null
var _hoehlenlicht_forest: Node3D = null


## die Kamera um die Mitte der Arena gedreht (die Grundstellung aus _fit_camera ist ungedreht: Auge über (0, 0), Blick längs −z)
func _drehen_anwenden() -> void:
	var t0 := Transform3D(Basis(), Vector3(0, eye, 0))
	var m := _ground(0, 0)
	m.y = 0.0
	var b := Basis(Vector3.UP, deg_to_rad(dreh_jetzt))
	cam.transform = Transform3D(b, m + b * (t0.origin - m))
	if ort == "hoehle" and forest != null:
		if _hoehlenlicht_forest != forest or not is_instance_valid(_hoehlenlicht):
			_hoehlenlicht_forest = forest
			_hoehlenlicht = forest.get_node_or_null("Hoehlenlicht") as Hoehlenlicht
		if _hoehlenlicht != null:
			var k_pts: Array[Vector3] = []
			for fig: Figur in figures.values():
				if fig != null and fig.visible and fig.dead_at < 0:
					k_pts.append(fig.global_position)
			_hoehlenlicht.wand_schnitt(dreh_jetzt, cam.position, m, k_pts)
	# die ferne Kulisse ist ein Bild für die ungedrehte Kamera: gedreht zeigt die Kamera die echten fernen Bäume
	var gedreht := absf(dreh_jetzt) > 0.01
	if gedreht != _kulisse_gedreht and _kulisse != null and not _kulisse_laeuft:
		_kulisse_gedreht = gedreht
		_kulisse.visible = not gedreht
		for f: MeshInstance3D in _fernen:
			f.visible = gedreht
		if gedreht:
			cam.cull_mask |= KULISSE_EBENE
		else:
			cam.cull_mask &= ~KULISSE_EBENE


## Kamera im Grundriss der Ebene beim Winkel [w] (Grad)
func _kamera_auf_ebene(w: float) -> Vector2:
	var m := _ground(0, 0)
	m.y = 0.0
	var b := Basis(Vector3.UP, deg_to_rad(w))
	return _arena(m + b * (Vector3(0, 0, 0) - m))


## Teil 2 (b): der Winkel, aus dem die Figuren [ids] frei zu sehen sind (kampfblick.gd auf der Ebene), nahe beim Winkel des Spielers
func _blick_waehlen(ids: Array) -> float:
	var g := _dreh_max()
	var basis_w := _dreh_klemmen(dreh_spieler)
	var d: Dictionary = kamera_daten().get("dreh", {})
	if mars == null or not mars._ebene_an():
		return basis_w
	var e: Variant = mars._ebene()
	var ziele: Array = []
	var andere: Array = []
	var punkte: Dictionary = mars.arena_punkte
	for f: Variant in mars.fighters():
		var p_v: Variant = punkte.get(f.id)
		if p_v == null:
			continue
		var p: Vector2 = p_v
		if ids.has(f.id):
			ziele.append(p)
		elif f.standing():
			andere.append([p, float(d.get("figur_radius_m", 0.45))])
	if ziele.is_empty():
		return basis_w
	var kand: Array = []
	var mx: float = float(d.get("auto_max_grad", 60.0))
	var st: float = maxf(float(d.get("auto_schritt_grad", 15.0)), 1.0)
	var w := -mx
	while w <= mx + 0.001:
		var cand := dreh_spieler + w
		if g <= 0.0 or absf(cand) <= g + 0.0001:
			kand.append(cand)
		w += st
	if kand.is_empty():
		return basis_w
	return _dreh_klemmen(Kampfblick.waehle(kand, _kamera_auf_ebene, ziele, andere, e.hindernisse, float(d.get("hindernis_hoehe_m", 1.0)), basis_w))


func _minimal_ausweichen(basis_w: float, ids: Array, mit_hindernissen := true) -> float:
	var g := _dreh_max()
	var d: Dictionary = kamera_daten().get("dreh", {})
	var mx: float = float(d.get("auto_max_grad", 45.0))
	var st: float = maxf(float(d.get("ausweich_schritt_grad", 2.0)), 0.5)
	var off := st
	while off <= mx + 0.001:
		for sgn: float in [1.0, -1.0]:
			var cand := basis_w + sgn * off
			if g > 0.0 and absf(cand) > g + 0.0001:
				continue
			if not _blick_verdeckt(cand, ids, mit_hindernissen):
				return _dreh_klemmen(cand)
		off += st
	return _dreh_klemmen(basis_w)


func _blick_verdeckt(w: float, ids: Array, mit_hindernissen := true) -> bool:
	if mars == null or not mars._ebene_an() or ids.is_empty():
		return false
	var d: Dictionary = kamera_daten().get("dreh", {})
	var e: Variant = mars._ebene()
	var ziele: Array = []
	var andere: Array = []
	var punkte: Dictionary = mars.arena_punkte
	for f: Variant in mars.fighters():
		var p_v: Variant = punkte.get(f.id)
		if p_v == null:
			continue
		var p: Vector2 = p_v
		if ids.has(f.id):
			ziele.append(p)
		elif f.standing():
			andere.append([p, float(d.get("figur_radius_m", 0.45))])
	if ziele.is_empty():
		return false
	var c: Vector2 = _kamera_auf_ebene(w)
	var h_min: float = float(d.get("hindernis_hoehe_m", 1.0))
	var hind: Array = e.hindernisse if mit_hindernissen else []
	for z: Vector2 in ziele:
		if Kampfblick.verdeckt(c, z, andere, hind, h_min):
			return true
	return false


## Teil 2 (a): Bedienung im Zug des Spielers (kampf_ui.gd): drehen um [grad], kneifen mit [faktor] (> 1 = Finger auseinander = näher)
func spieler_dran() -> bool:
	return not busy and not playing and beats.is_empty() and not verhuellt and not ring_open


var _dreh_grenze_fuer := ""
var _dreh_grenze := 0.0

func _dreh_max() -> float:
	if ort != "hoehle":
		return 0.0
	if _dreh_grenze_fuer != platz:
		_dreh_grenze_fuer = platz
		_dreh_grenze = float(Hoehlenlicht.daten().get("orte", {}).get(platz, {}).get("dreh_max_grad", 0.0))
	return _dreh_grenze


func _dreh_klemmen(w: float) -> float:
	var g := _dreh_max()
	return clampf(w, -g, g) if g > 0.0 else w


func kamera_drehen(grad: float) -> void:
	var g := _dreh_max()
	if g > 0.0:
		_dreh_wisch_ziel = NAN
		_dreh_wisch_wrap = NAN
		dreh_spieler = clampf(dreh_spieler + grad, -g, g)
		return
	var vorher := dreh_spieler
	dreh_spieler = wrapf(dreh_spieler + grad, -180.0, 180.0)
	if is_nan(_dreh_wisch_ziel) or not is_equal_approx(_dreh_wisch_wrap, vorher):
		_dreh_wisch_ziel = dreh_jetzt + rad_to_deg(angle_difference(deg_to_rad(dreh_jetzt), deg_to_rad(vorher)))
	_dreh_wisch_ziel += grad
	_dreh_wisch_wrap = dreh_spieler


func kamera_kneifen(faktor: float) -> void:
	_vor_marke = NAN     # von Hand gekniffen: der Wille des Spielers gilt weiter, nichts wird zurückgestellt
	var sp: Dictionary = kamera_daten().get("spieler", {})
	# die Grenzen gelten für den Zoom über der Grundstellung, also samt der Kern-Rahmung des eigenen Zugs (kern_z)
	spieler_z = clampf(spieler_z * faktor, float(sp.get("zoom_min", 0.8)) / kern_z, maxf(float(sp.get("zoom_max", 2.0)) / kern_z, 1.0))


## Tipp auf eine Randmarke (kampf_ui): die Linse fährt auf die Grundstellung auf, dort steht jede Figur im Bild. Das gilt nur für
## den laufenden Zug: mit der nächsten Handlung stellt _fokus_kamera den Zoom des Spielers von vorher wieder her, der nächste
## eigene Zug rahmt wieder den Kern. Kneift der Spieler danach von Hand, bleibt sein Zoom (kamera_kneifen).
var _vor_marke := NAN
func kamera_auf_marke() -> void:
	var vorher := spieler_z if is_nan(_vor_marke) else _vor_marke     # Doppeltipp: der Zoom vor dem ersten Tipp bleibt gemerkt
	kamera_kneifen(1.0 / maxf(weit_z, 0.0001))
	_vor_marke = vorher


## steht die Kamera still (kein Heranfahren, kein Drehen)? Für Tests und Filme, die erst dann tippen
func kamera_ruht() -> bool:
	return fokus.is_empty() and _fokus_leer_rest <= 0.0 and is_nan(_dreh_wisch_ziel) and is_equal_approx(dreh_jetzt, dreh_spieler) and is_equal_approx(fokus_z, weit_z if bool(kamera_daten().get("an", true)) else 1.0)


## Wo [q] (Welt) auf der Nahebene der Kamera liegt, in deren Maß (wie frustum_offset).
func _near_of(q: Vector3) -> Vector2:
	var rel := cam.transform.affine_inverse() * q     # Kampfkamera Teil 2: im Maß der Kamera, auch wenn sie gedreht ist
	return Vector2(rel.x, rel.y) * cam.near / maxf(-rel.z, 0.01)


static func _soft(x: float) -> float:
	return 0.5 - 0.5 * cos(PI * clampf(x, 0.0, 1.0))


## 1284: liegt [q] (Welt) im Bild hinter einer der Kapseln [kapseln] ([a, b, Radius, …], Welt), also von ihr verdeckt? [rand]
## macht jede Kapsel so viel dicker (Planung: das Ziel bewegt sich noch, getroffen oder abwehrend)
func verdeckt_von(q: Vector3, kapseln: Array, rand := 0.0) -> bool:
	var sq: Vector2 = screen_of(q)
	var dq: float = _tiefe(q)
	var px: float = get_viewport().get_visible_rect().size.x / 412.0
	for c: Array in kapseln:
		var a: Vector3 = c[0]
		var b: Vector3 = c[1]
		var sa: Vector2 = screen_of(a)
		var sb: Vector2 = screen_of(b)
		var k := Geometry2D.get_closest_point_to_segment(sq, sa, sb)
		var t := clampf((k - sa).length() / maxf((sb - sa).length(), 0.001), 0.0, 1.0)
		var e: Vector3 = a.lerp(b, t)
		var rp: float = (float(c[2]) + rand) / maxf(m_per_dp(e), 0.0001) * px
		if sq.distance_to(k) < rp and dq > _tiefe(e) + float(c[2]):
			return true
	return false


## Meter je dp an der Stelle [q] ohne Zoom (für das Zittern des Getroffenen).
func m_per_dp(q: Vector3) -> float:
	var vs := get_viewport().get_visible_rect().size
	return (vs.x / 412.0) * maxf(_tiefe(q), 0.1) / f_px


## Tiefe von [q] (Welt) vor der Kamera, längs ihrer Blickrichtung (Kampfkamera Teil 2: auch gedreht)
func _tiefe(q: Vector3) -> float:
	return -(cam.transform.affine_inverse() * q).z


## Where (a, b) lies: a metres along the fight towards the foes, b across to the right (FightCamera.ground).
func _ground(a: float, b: float) -> Vector3:
	var ax := sin(deg_to_rad(AXIS))
	var ad := cos(deg_to_rad(AXIS))
	return Vector3(a * ax + b * ad, 0, -(d0 + a * ad - b * ax))


## 2147: Umkehrung von _ground: wo der Weltpunkt [p] in der Arena liegt (a längs, b quer, Meter)
func _arena(p: Vector3) -> Vector2:
	var ax := sin(deg_to_rad(AXIS))
	var ad := cos(deg_to_rad(AXIS))
	var t := -p.z - d0
	return Vector2(p.x * ax + t * ad, p.x * ad - t * ax)


## The way a figure of [foe] faces, in the world.
func facing(foe: bool) -> Vector3:
	var ax := sin(deg_to_rad(AXIS))
	var ad := cos(deg_to_rad(AXIS))
	var d := Vector3(ax, 0, -ad)
	return -d if foe else d


## FightCamera.stand
func _stand(foe: bool, back: bool, slot: int, alone: bool) -> Vector2:
	var row := BACK_M if back else FRONT_M
	if not foe and back and not alone:
		return Vector2(-row - NEAR_M + 0.6, 0.6 + (-0.7 if slot == 0 else 0.7))
	var half := FOE_HALF_M if foe else HALF_M
	var b := (0.0 if foe else ALONE_HERO_B) if alone else (-half if slot == 0 else half)
	# Gegner vorn links ein Stück weiter weg: sonst stand der Kopf des Söldners zwischen seinen Vorderläufen (Prüfer Runde 8)
	if foe and not back and not alone and slot == 0:
		row += FOE_LEFT_BACK_M
		b -= FOE_LEFT_OUT_M
	return Vector2(row, b) if foe else Vector2(-row - NEAR_M, b)


## 973 (930a A, Chef 11.11., 16:09, F3: „Angriff, Treffer, Tod; die Übrigen bleiben stehen“): die Stelle jeder Figur je Platz der
## Regeln, einmal gerechnet; ein Tod ändert sie nicht mehr (vorher rechnete _spot_ab mit den Lebenden neu: „allein vorn“, „Paar
## hinten“, und die Übrigen rückten nach, stehen_973). Neu gerechnet wird nur, wenn der eigene Platz wechselt (Platztausch, Sprung
## nach vorn) und einmal, wenn die Umrisse gemessen sind (_umriss_messen); id → [Platz, Stelle (a, b)]. Wer den Platz wechselt,
## geht an die Stelle, die dieser Platz schon hat (beim Tausch die des anderen, nach vorn die des Gefallenen; stelle_platz,
## Seite|Platz → Stelle), sonst lagen zwei auf einer Stelle (umweg_399)
var stelle_fest := {}
var flucht_schritte := {}     # (5a) Kennung → Schritte der Ebene der Flucht als Gehen (für wen kein Rennen hat)
var flucht_pfad := {}     # Kennung → Weltpunkte der Fluchtschritte der Ebene (Schritt 3), für figur.gd flee_off
var stelle_platz := {}
## 2188.4 Teil 2 (Chef 05.12.: „Ebene rechnet, 3D spielt nur ab“): der Platz einer Figur ist ihr Punkt der Regeln (Arena.punkt: die
## Ebene schreibt ihn, vor ihrem ersten Schritt der Startpunkt), nicht ein Stellplatz des Bilds
func _spot_pos(f, spot: Vector2i) -> Vector3:
	var p := Arena.punkt(mars, f)
	stelle_fest[f.id] = [spot, p]
	return _ground(p.x, p.y)


## 2188.4 Teil 2: Punkt der Ebene in der Welt und Blick der Ebene (Winkel, 0 = zum Gegner) als Drehung rotation.y der Figur
## (7) Teil A: Hub eines Fliegers über einem niedrigen Hindernis, in m (ebene.gd flughub; die Ebene rechnet, das Bild zeigt nur)
func flughub(fig: Node3D) -> float:
	if mars == null or not mars._ebene_an() or fig.get("fighter") == null or fig.fighter.monster == null:
		return 0.0
	return float(mars._ebene().flughub(String(fig.fighter.id), _arena(fig.global_position)))


## (7) Teil A: ist die Figur ein Flieger (werte.json arena.flieger)?
func fliegt(fig: Node3D) -> bool:
	if mars == null or not mars._ebene_an() or fig.get("fighter") == null or fig.fighter.monster == null:
		return false
	return bool(mars._ebene().fliegt(mars._ebene().finde(String(fig.fighter.id))))


func ebene_welt(p: Vector2) -> Vector3:
	return _ground(p.x, p.y)


func ebene_yaw(b: float) -> float:
	var d := _ground(cos(b), sin(b)) - _ground(0, 0)
	return atan2(d.x, d.z)


## 1072 Schritt 2 (1349; Chef 13.11., 23:24: „es wird ja die Angriffsposition eingehalten und vielleicht nur ein Hops zurück“;
## sollbild_784 Seed 7: nach jedem Biss ging der Wolf 2,5 m zurück auf den vorderen Platz, beim Reihentausch der vordere 3,4–8 m
## nach hinten, Runde 19,5 s statt 14,6): wer am Gegner steht, bleibt dort (Platz am Gegner); kommt er dabei in die hintere Reihe,
## macht er nur Platz (ein ruhiger Schritt vom Gegner weg); wer so einen eigenen Platz hält, geht nie zurück auf den Platz der Aufstellung
const KONTAKT_M := 3.0          # Rand des nächsten Gegners bis zur eigenen Mitte: am Gegner (t293.1: der Kaufwolf setzt mit „Ausweichen zurück“ bis 2,9 m ab)
var platz_eigen := {}           # Kennung → Reihe, in der er seinen eigenen Platz (am Gegner, Platz gemacht) hält
var frei_platz := {}            # 1589.4 (1526): Kennung → frei gewordener Platz dessen, mit dem er nach hinten tauscht
func _platz_am_gegner(f: Variant, spot: Vector2i) -> Vector3:
	var fig: Variant = figures[f.id]
	var formation := _spot_pos(f, spot)
	if frei_platz.has(f.id):
		platz_eigen[f.id] = spot.x
		return Vector3(frei_platz[f.id].x, formation.y, frei_platz[f.id].z)
	if f.side != "FOES" or fig.fighter.monster == null or not fig.bleibt_am_gegner():
		if OS.get_environment("SCHAU_1072") != "" and f.side == "FOES":
			print("1072 Platz %s: bleibt nicht (bleib %s, Gehen %s)" % [f.id, fig._bleib_717(), fig.weg.has("Gehen")])
		platz_eigen.erase(f.id)
		return formation
	var p: Vector3 = fig.ort_nach_zug()
	var nah: Variant = null
	var rand := INF
	for o: Variant in figures.values():
		if o.fighter.side != f.side and o.visible and not o.down and o.dead_at < 0:
			var c: float = o.clearance(p)
			if c < rand:
				rand = c
				nah = o
	var vorher: Variant = platz_eigen.get(f.id, null)
	if OS.get_environment("SCHAU_1072") != "":
		print("1072 Platz %s Reihe %d: Rand %.2f an %s, vorher %s" % [f.id, spot.x, rand, nah.fighter.id if nah != null else "-", vorher])
	if nah != null and rand <= KONTAKT_M * fig._scale():
		# 1589.4 (1526): nach hinten getauscht ohne einen, der nach vorn kommt (frei_platz): er bleibt, wo er steht (alt: 1,3 m vom
		# Gegner weg, gesucht im Bild)
		platz_eigen[f.id] = spot.x
		return Vector3(p.x, formation.y, p.z)
	if vorher != null:     # hält schon einen eigenen Platz (Platz gemacht): bleibt dort, auch wenn er wieder nach vorn kommt
		platz_eigen[f.id] = spot.x
		return Vector3(p.x, formation.y, p.z)
	platz_eigen.erase(f.id)
	return formation


## 973: wo ein anderer wirklich steht (seine festgehaltene Stelle), nicht wo er nach den Lebenden stünde
func _stelle_ab(o, spot: Vector2i) -> Vector2:
	var fo: Array = stelle_fest.get(o.id, [])
	return fo[1] if not fo.is_empty() and fo[0] == spot else _spot_ab(o, spot)


const AUSWEICH_LUFT := 0.08     # 587: Meter zwischen den Umrissen
## 587: rückt ab (a in die Tiefe, b zur Seite) so weit, dass der Umriss von f am Boden (wie groesse_587: Kasten im Raum) keinen
## vorderen Gegner deckt: zur Seite oder nach hinten, je nachdem, was weniger weit ist
func _ausweichen(f, ab: Vector2) -> Vector2:
	var b := _umriss(f)
	if b.size == Vector2.ZERO:
		return ab
	var vorn := []
	for o in mars.fighters():
		if o != f and o.side == "FOES" and shown.places.has(o.id) and shown.places[o.id].x == Mars.FRONT and _present(o):
			var a := _umriss(o)
			if a.size != Vector2.ZERO:
				var ao := _stelle_ab(o, shown.places[o.id])
				var g := _ground(ao.x, ao.y)
				vorn.append(Rect2(a.position + Vector2(g.x, g.z), a.size).grow(AUSWEICH_LUFT / 2.0))
	if vorn.is_empty():
		return ab
	var frei := func(q: Vector2) -> bool:
		var g := _ground(q.x, q.y)
		var r := Rect2(b.position + Vector2(g.x, g.z), b.size).grow(AUSWEICH_LUFT / 2.0)
		for v in vorn:
			if r.intersects(v):
				return false
		return true
	if frei.call(ab):
		return ab
	var w := 0.05
	while w <= 4.0:
		for q in [ab + Vector2(0.0, w), ab + Vector2(0.0, -w), ab + Vector2(w, 0.0)]:
			if frei.call(q):
				return q
		w += 0.05
	return ab


## 587: nach den ersten Bildern die Umrisse der Gegner messen (dann stimmen sie, wie groesse_587 und wolf_mess_438 sie lesen) und
## wer hinten steht und noch daheim ist, an die Stelle setzen, die den vorderen ausweicht
const UMRISS_NACH := 10
func _umriss_messen() -> void:
	for i in UMRISS_NACH:
		await get_tree().process_frame
		if not is_inside_tree():
			return
	for fig in figures.values():
		if fig.fighter.side == "FOES" and fig.visible:
			fig.footprint()
	stelle_fest.clear()     # 973: mit den Umrissen einmal neu (vor dem ersten Zug)
	platz_eigen.clear()
	stelle_platz.clear()
	for fig in figures.values():
		var f = fig.fighter
		if f.side == "FOES" and shown.places.has(f.id) and shown.places[f.id].x == Mars.BACK and fig.position.distance_to(fig.home) < 0.01:
			fig.snap_to(_spot_pos(f, shown.places[f.id]))


## 587: Umriss einer Figur am Boden als Kasten im Raum um ihren Ursprung (x, z; figur.gd footprint, wie groesse_587), leer ohne Figur
func _umriss(f) -> Rect2:
	# Lauf 284 (Kaufwölfe 15,6 m „ineinander“): früh gefragt, vor dem ersten Bild, merkt sich die Figur einen falschen Umriss;
	# darum nur, wenn er schon da ist (_umriss_messen)
	if f == null or not figures.has(f.id) or not figures[f.id].is_inside_tree() or not figures[f.id]._foot_ok:
		return Rect2()
	var fig = figures[f.id]
	var bb: AABB = Transform3D(fig.global_transform.basis, Vector3.ZERO) * fig.footprint()
	return Rect2(bb.position.x, bb.position.z, bb.size.x, bb.size.z)


func _spot_ab(f, spot: Vector2i) -> Vector2:
	var alone := _alone(f, spot.x)
	var ab := _stand(f.side == "FOES", spot.x == Mars.BACK, spot.y, alone)
	# a foe alone in the back behind two in front stands between and behind them, not hidden behind the right one
	# (SkirmishScreen.kt BACK_GAP_A, BACK_GAP_B, Build 89)
	if f.side == "FOES" and spot.x == Mars.BACK and alone and not _alone(null, Mars.FRONT, "FOES"):
		ab = Vector2(ab.x + BACK_GAP_A, BACK_GAP_B)
	# 438 (Chef 31.10., 23:31, Film 403: Wölfe „wieder aneinander vorbeigehen“; tests/wolf_mess_438.gd): einer allein vorn, einer
	# allein hinten standen genau hintereinander, 1,5 m Mitte zu Mitte, der Kaufwolf ist 2,3 m lang: 0,5 m ineinander. Hinten
	# dann schräg versetzt wie das Paar hinten (PAIR_BACK_*), um eine Wolfslänge
	elif f.side == "FOES" and spot.x == Mars.BACK and alone and _count(Mars.FRONT, "FOES") == 1:
		ab = Vector2(ab.x + SOLO_BACK_A, SOLO_BACK_B)
	elif f.side == "FOES" and spot.x == Mars.FRONT and alone and _count(Mars.BACK, "FOES") == 1:
		ab.y += SOLO_FRONT_B
	# 348.7 Grimmzahn Runde 7 (Prüfer Runde 6: „Wolf auf Wolf“, „zweiköpfiger Wolf“): einer allein vorn vor zweien hinten stand
	# im Bild genau vor dem linken hinteren (37 % verdeckt); vorn ein Stück nach rechts, hinten weiter auseinander und zurück
	if f.side == "FOES" and _alone(null, Mars.FRONT, "FOES") and not _alone(null, Mars.BACK, "FOES") and _count(Mars.FRONT, "FOES") == 1:
		if spot.x == Mars.FRONT:
			ab.y += PAIR_FRONT_B
		else:
			ab.x += PAIR_BACK_A
			ab.y += PAIR_BACK_B * (-1.0 if spot.y == 0 else 1.0)
			ab.y += PAIR_BACK_SHIFT
	if f.side == "FOES":
		ab = _naeher(f, ab, spot.x == Mars.BACK)
	return ab


## 506.1 (Chef 10.11., 12:25, Film 506: „der dritte Wiedergänger … steht ja so weit hinten … läuft ja allein schon eine halbe
## Stunde … cool, dass die so langsam gehen. Aber die müssen irgendwie dann näher am Gegner sein“): wer langsam geht (Anmarsch
## unter LANGSAM_MPS, gemessen am Wurzelweg seines Modells: Wiedergänger 0,82–0,88 m/s, Skelett rund 1,6), steht in der
## Nahaufstellung: vorn NAH_VORN_M (Tiefe) vor dem Helden, hinten NAH_REIHE_M dahinter; sein Gang bleibt langsam. Die übrigen
## Gegner (Wölfe, Goblins, Skelette) stehen wie abgenommen. Nur näher, nie weiter weg
const LANGSAM_MPS := 1.2
const NAH_VORN_M := 3.0       # vordere Reihe: Mitte zu Mitte in der Tiefe zum Helden (vorher 3,8–4,35 m)
const NAH_REIHE_M := 1.6       # hintere Reihe so weit hinter der vorderen (anmarsch_506_1: Deckung im Bild 32 %, bei 1,3 m 35 %)
## 567: allein hinter zweien vorn stand er mit BACK_GAP_B −2,0 bei 3,6 m Tiefe hinter der Mitte der beiden (−0,22) im Bild mittig:
## je Meter Tiefe 0,49 m nach links
const NAH_SCHRAEG := -(-0.22 - BACK_GAP_B) / (BACK_M + BACK_GAP_A - (FRONT_M + FOE_LEFT_BACK_M + FRONT_M) / 2.0)
func _naeher(f, ab: Vector2, hinten: bool) -> Vector2:
	if not _langsam(f):
		return ab
	var held_a := -(FRONT_M + NEAR_M)
	if not hinten:
		return Vector2(minf(ab.x, held_a + NAH_VORN_M), ab.y)
	var a := minf(ab.x, held_a + NAH_VORN_M + NAH_REIHE_M)
	# allein hinter zweien vorn (BACK_GAP_B: im Bild mittig dahinter): die Tiefe verschiebt im Bild zur Seite (Achse 30°), darum
	# mit der kürzeren Tiefe weniger weit nach links, so dass er im Bild zwischen den beiden bleibt
	var vorn := []
	for o in mars.fighters():
		if o != f and o.side == "FOES" and shown.places.has(o.id) and shown.places[o.id].x == Mars.FRONT and _present(o):
			vorn.append(_stelle_ab(o, shown.places[o.id]))
	if vorn.size() == 2 and _alone(f, Mars.BACK):
		var mitte: Vector2 = (vorn[0] + vorn[1]) / 2.0
		return Vector2(a, mitte.y + NAH_SCHRAEG * (a - mitte.x))
	return Vector2(a, ab.y)


func _langsam(f) -> bool:
	if not figures.has(f.id) or f.ranged():
		return false
	# 844: Goblins und Kobolde haben jetzt einen Wurzelweg (Kobold 1,03 m/s); sie stehen weiter wie abgenommen (oben)
	if f.monster != null and Mars.koerper_of(f.monster) in [Mars.CALLED, Mars.SCOUT]:
		return false
	var v: float = figures[f.id].anmarsch_mps()
	return v > 0.0 and v < LANGSAM_MPS


func _alone(f, row: int, side := "") -> bool:
	var sd: String = f.side if f != null else side
	var n := 0
	for o in mars.fighters():
		if o != f and o.side == sd and shown.places.has(o.id) and shown.places[o.id].x == row and _present(o):
			n += 1
	return n == 0 if f != null else n <= 1


func _count(row: int, side: String) -> int:
	var n := 0
	for o in mars.fighters():
		if o.side == side and shown.places.has(o.id) and shown.places[o.id].x == row and _present(o):
			n += 1
	return n


func _present(f) -> bool:
	return shown.hp.get(f.id, f.hp) > 0 or figures.has(f.id) and figures[f.id].falling()


## Screen point of a world position (for names, signs, the ring).
func screen_of(p: Vector3) -> Vector2:
	return cam.unproject_position(p)


func foe_scale(f) -> float:
	if f.monster == null:
		return 1.0
	# 399.2a: der Jungwolf halb so groß wie der Wolf (Packs.kt cubs 0,55)
	return _foe_scale(f) * float(f.monster.get("scale", 1.0))


func _foe_scale(f) -> float:
	if Figur.vier(f):
		if Figur.ersatz().begins_with("kauf_"):     # 387: gekaufte Tiere (kauftier.py) in echter Größe wie im Kauf
			return 1.0
		return FOE_SIZE * WOLF_SIZE * ART_SIZE.get(Figur.ersatz(), 1.0)
	if Figur.eigene_haut(f):
		return 1.0     # 494 Riesenspinne (kaufspinne.py, Spannweite 1,69 m wie LISTE-FIGUREN): echte Größe wie die Kauftiere, nicht 1,5-fach
	if Mars.koerper_of(f.monster) in Figur.ZWEI:     # 348.7: Goblin in echter Größe (goblin.py), im Bild wie FoeArt (PX 0,66 wie BeastArt, Held 0,75); 348.12 Grak ebenso
		return FOE_SIZE * WOLF_SIZE
	return FOE_SIZE


# ---------------------------------------------------------------- the rules' thread (ProbeRun)
func _post(b: Dictionary) -> void:
	beats_lock.lock()
	beats.append(b)
	beats_lock.unlock()


func _react(t, intent) -> String:
	_post({"ring": t.id, "intent": intent})
	ring_sem.wait()
	return ring_answer


func _run(block: Callable) -> void:
	busy = true
	# 399.2 (Test 133, Chef 16:4x: „gar keine Option, eine Tasche oder Flucht oder Abwehr zu klicken … kann anscheinend nur noch
	# kämpfen“; Foto: nur „WOLF 6/12“ und „ZURÜCK“): nach einem Befehl wieder die Hauptauswahl wie SkirmishScreen.order (pick =
	# Pick.Main); bisher erst, wenn ein Gegner den Helden angriff (ring_open), sonst blieb die Zielwahl stehen
	ui.pick = "main"
	ui.pick_arg = null
	ui.refresh()
	if worker and worker.is_started():
		worker.wait_to_finish()
	worker = Thread.new()
	worker.start(func():
		block.call()
		_post({"done": true}))


func order(o: Array) -> void:
	if busy or mars.outcome != "ONGOING":
		return
	if mars.kerbe and (o.is_empty() or not (String(o[0]) in ["drink", "swap", "draw", "arrow", "nebenhand"])):
		var cur: Variant = mars.current()
		if cur != null:
			NetzFx.loese_kerbe(self, String(cur.id))
	_run(func(): mars.act(o, _react))


func go_on() -> void:
	if tor != "":     # 841: weiter (Autopilot, Tests) heißt an der Wahl zu Beginn „Kämpfen“
		tor_wahl(false)
		return
	if busy or mars.outcome != "ONGOING":
		return
	if mars.kerbe and mars.pilot_next() and not (mars.autopilot and mars.autopilot_blocked() != null):
		var cur: Variant = mars.current()
		if cur != null:
			NetzFx.loese_kerbe(self, String(cur.id))
	_run(func(): mars.proceed(_react))


## 272 (Testmodus): gewinnen oder verlieren sofort; läuft der Kampf noch, gilt es, sobald er wartet (SkirmishScreen endAsked).
## 545 (Chef 05.11., 19:2x: „der Knopf erst greift, wenn Held am Zug -> muss vorher wirken“): läuft der Kampf, überspringt er den
## Rest (_skip_beats), statt jeden Zug der Gegner abzuspielen; so gilt der Knopf gleich, auch wenn der Held nicht am Zug ist
var end_asked = null
func test_end(win: bool) -> void:
	if mars.outcome != "ONGOING":
		return
	if busy:
		end_asked = win
		if mars.ebene != null:
			mars.ebene.set("eilt", true)     # 438a Teil 2: der Rest des Zugs läuft ohne Bild, die Ebene rechnet keinen Vorstoß mehr
		if ring_open:
			_answer_ring(Mars.GOOD)
		return
	end_asked = null
	_run(func(): mars.test_end(win))


## 545: der Rest des laufenden Zugs ohne Bild: Worte fallen weg, Ringe gelten als gut (der Held fällt dabei nicht unnötig),
## am Ende („done“) wirkt der Knopf (_done)
func _skip_beats() -> void:
	if mars != null and mars.kerbe:
		NetzFx.loese_kerbe(self)
	beats_lock.lock()
	var rest := beats.duplicate()
	beats.clear()
	beats_lock.unlock()
	for x in rest:
		if x.has("ring"):
			ring_answer = Mars.GOOD
			ring_sem.post()
		elif x.has("done"):
			_done()
			return


func tap() -> void:
	if not ring_open:
		return
	var off := absi(_ring_uhr() - (ring_start + int(RING_MS * ring_faktor)))
	_answer_ring(Mars.PERFECT if off <= PERFECT_MS * ring_faktor else (Mars.GOOD if off <= GOOD_MS * ring_faktor else Mars.NONE))


## 949 (Lauf 438): der Ring läuft nach derselben Uhr wie sein Bild (kampf_ui.uhr, 1039; im Spiel die echte Zeit). Im Film
## (--write-movie, 6 % Echtzeit) schloss er sonst nach echter Zeit nach 3 Bildern als verpasst, nie perfekt
func _ring_uhr() -> int:
	return int(ui.uhr.call()) if ui != null else Time.get_ticks_msec()


func _answer_ring(r: String) -> void:
	if not ring_open:
		return
	ring_open = false
	ring_answer = r
	ui.ring_verdict(r)
	var klang = get_node_or_null("/root/Klang")
	if klang != null and r != Mars.NONE:
		klang.effekt("block", 0.8 if r == Mars.PERFECT else 0.5)     # 939 (alt SkirmishScreen 726): Block bei perfekt, leiser bei gut
	elif klang != null and mars.kerbe:     # 1266 (DESIGN-GLUT.md 8): im Kerbensystem klingt der Ring daneben dumpf, sonst stumm
		klang.effekt("ring_daneben", 0.7)
	ring_sem.post()


## 999: welche Waffe jeder der Gruppe gerade führt (Fighter.drawn), mit der Meldung, wie sie gesagt wurde; die Figur zeigt sie, wenn
## die Meldung dran ist (Wechsel ohne Zugverlust, mars.gd „draw“, „swap“ mit Waffe)
func _mit_waffen(e: Dictionary) -> Dictionary:
	var d := {}
	for f in mars.fighters():
		if f.hero != null:
			d[f.id] = f.drawn
	e["drawn"] = d
	return e


func _state_now() -> Dictionary:
	var hp := {}
	var places := {}
	var sp := {}
	for f in mars.fighters():
		hp[f.id] = f.hp
		places[f.id] = f.place
		sp[f.id] = f.sp
	var st := {"hp": hp, "places": places, "intents": mars.intents.duplicate(), "queue": mars.queue(), "sp": sp, "status": mars._statuses(), "gute": mars._gute_effekte(), "hidden": mars._hidden()}
	if mars.kerbe and mars.gk != null:     # 930.7
		st["gl"] = mars.gk.bild()
	return st


# ---------------------------------------------------------------- playing the beats one after another
func _process(_dt: float) -> void:
	_ink_licht()
	clock_ms += _dt * 1000.0
	_fokus_zuruecknehmen()
	_hit_camera()
	_rand_kamera(_dt)
	_fokus_kamera(_dt)
	_grass_spots()
	if not _flackern.is_empty():
		_flackern_jetzt()
	if ring_open and _ring_uhr() > ring_start + int((RING_MS + GOOD_MS) * ring_faktor) + 60:
		_answer_ring(Mars.NONE)
	if playing or verhuellt or messpause:     # 402: unter der Blende warten Worte und Züge; 806: ebenso beim Messen
		return
	if end_asked != null:
		_skip_beats()
		return
	beats_lock.lock()
	var b = beats.pop_front() if not beats.is_empty() else null
	beats_lock.unlock()
	if b == null:
		return
	playing = true
	if b.has("say"):
		_blicke_setzen(b.say)
		await _play_say(b.say)
	elif b.has("ring"):
		await _play_ring(b.ring, b.intent)
	elif b.has("done"):
		_done()
	playing = false


## 2.3 (Chef 09.12., 17:56): wohin die Gruppe nach dieser Meldung schaut, steht in der Meldung (ebene.gd); das Bild dreht dorthin
func _blicke_setzen(e: Dictionary) -> void:
	var gesperrt: Array = e.get("blicke_gesperrt", [])
	for id: Variant in e.get("blicke", {}):
		if figures.has(id):     # (5a, Chef 14.12., 15:00 „die Ebene berechnet das“): auch die Gegner (Schritt 4)
			var fig: Figur = figures[id]
			fig.ebene_blick = ebene_yaw(float(e.blicke[id]))
			fig.ebene_gesperrt = String(id) in gesperrt
			fig.ebene_gesperrt_ort = fig.position
			fig.ebene_gesperrt_gen = fig.dreh_gen


## 322.5 (Chef 14.12., 20:14 „322.5, ja“ zum Rat: kein eigenes Warnschild, dafür lauert er sichtbar): wer lauert (KERBE_LAUERT), holt
## aus und hält die Waffe oben; sein Schlag aus dem Lauern beginnt dort (figur.gd _hieb); mit seiner nächsten eigenen Meldung senkt er sie
func _lauern_zeigen(e: Dictionary) -> void:
	var actor = e.get("actor")
	if actor == null or not figures.has(actor):
		return
	var fl = figures[actor]
	if e.cue == "KERBE_LAUERT":
		fl.lauernd = true
		fl.ausholen(true)
	elif e.cue == "KERBE_LAUERN":
		fl.lauer_schlag = true     # die nächste Meldung ist sein Schlag: er beginnt oben (figur.gd _hieb nimmt die Lage ab)
	elif fl.lauer_schlag:
		fl.lauer_schlag = false
		fl.lauernd = false
	elif fl.lauernd:
		fl.lauernd = false
		# schlägt er mit dieser Meldung schon aus der gehaltenen Lage (figur.gd _hieb hat sie fest genommen), bleibt die Waffe oben:
		# sonst begann der Hieb unten, der Aufschlag war aber von oben gerechnet, und die Axt kam nie an (gemessen 22.12., 00:20)
		if not fl.schlag_kommt and not (fl.ausholer != null and fl.ausholer.fest):
			fl.ausholen(false)


var ebene_platz := {}     # 2188.4 Teil 2: Kennung → Platz der Regeln, wie ihn das Bild zuletzt sah (Platztausch)
var wege_offen := {}     # 2188.4 Teil 2: Kennung → Schritte der Ebene, die das Bild noch spielt
func _play_say(e: Dictionary) -> void:
	_fokus_setzen(e)
	_akzent_pruefen(e)
	var before: Dictionary = shown.hp
	if OS.get_environment("DBGPL") != "" and absf(clock_ms / 1000.0 - float(OS.get_environment("DBGPL"))) < 4.0:
		print("PL %.1f actor %s cue %s text %s places %s" % [clock_ms / 1000.0, e.actor, e.cue, String(e.text).left(50), e.places])
	var vor_gl: Dictionary = shown.get("gl", {}) if shown is Dictionary else {}
	var vor_hp: Dictionary = e.duplicate()
	vor_hp["hp"] = before
	shown = vor_hp
	if ui != null:
		ui.ring_folge(e)     # 785.12: „Gut“ allein bei Fehlschlag, Antwort der Klasse unter dem Urteil
	# 930.7 (DESIGN-GLUT.md 8): Kerben der Meldung (Blitz, Verstreichen, Vertiefen); die Stichworte des Kerbensystems ohne Zeile
	# halten den Kampf nur so lange an, wie ihr Bild dauert (F9: Rundenzeit nicht länger als heute), nicht SAY_MS
	if ui != null and ui.kerbe != null:
		ui.kerbe.meldung(vor_gl, e)
	if mars != null and mars.kerbe and e.actor != null and e.text != "":
		var af_st: Variant = mars.find(String(e.actor))
		if af_st != null and e.text == mars.fmt(mars.ST_STUNNED, mars.lang, [af_st.name(mars.lang)]):
			NetzFx.loese_kerbe(self, String(e.actor))
	if e.text == "" and e.cue != null and String(e.cue).begins_with("KERBE_"):
		shown = e
		ui.refresh()
		# 2188.4 (C, Testbuild 306.1: die Wiedergänger schlugen von ihrem Startplatz aus): die Schritte der Ebene, die mit einem
		# Stichwort des Kerbensystems kommen, spielt das Bild jetzt (vorher fielen sie hier weg, die Figur blieb stehen)
		# ausholen_1000 mit Kerben (Chef 09.12., 07:4x): auch die Meldung ohne Zeile trägt die Ansage; wer „Schwerer Hieb“ angesagt
		# hat, holt mit ihr aus wie mit jeder anderen Meldung (unten, 1000), sonst blieb die Axt bis zur nächsten Zeile unten
		for id: Variant in e.get("intents", {}):
			# Charlotte 15.12. (dreh_1072: Grak drehte mit dem Blick dieser Meldung zum neuen Ziel, die Ansage im Bild zeigte bis zur
			# nächsten Zeile das alte): auch die Meldung ohne Zeile setzt die Ansage, wie sie die Blicke setzt (_blicke_setzen)
			var aimed: Array = e.intents[id][1]
			if figures.has(id):
				figures[id].announce(e.intents[id][0], figures.get(aimed[0]) if aimed.size() > 0 else null)
			if figures.has(id) and String((e.intents[id][0] as Dictionary).get("id", "")) == "heavy":
				figures[id].ausholen(true)
		_lauern_zeigen(e)
		var warte_ms := int(KERBE_MS.get(String(e.cue), 150))
		for id: Variant in e.get("wege", {}):
			var w: Array = wege_offen.get(id, []) + e.wege[id]
			wege_offen.erase(id)
			if figures.has(id) and not figures[id].down and w.any(func(x: Dictionary) -> bool: return String(x.h) in Figur.EBENE_SPIELT):
				_weg_spielen(id, w, e)
				warte_ms = maxi(warte_ms, figures[id].busy_ms)
		await get_tree().create_timer(warte_ms / 1000.0).timeout
		return
	# 566: wer im Schatten steht, ist nur schwach zu sehen (figur.gd im_schatten)
	var im_schatten: Dictionary = e.get("hidden", {})
	for id in figures:
		figures[id].im_schatten(im_schatten.has(id))
	for id in e.get("drawn", {}):     # 999
		if figures.has(id):
			figures[id].waffe_ziehen(bool(e.drawn[id]))
	var rufen_ms: int = 0
	for f in mars.fighters():
		# called to the fight (Hilfe rufen); the rules' thread may already hold one this message does not know yet
		if not figures.has(f.id) and e.places.has(f.id):
			var fig := Figur.new()
			fig.setup(f, self)
			add_child(fig)
			figures[f.id] = fig
			fig.snap_to(_spot_pos(f, e.places[f.id]))     # 2188.4 Teil 2: am Punkt der Regeln (Einlauf rechnet später die Ebene)
			# 2188.4 Sichtung (ablesen_2188 SLUGS S5: der abgespaltene Schleim stand 0,84 m neben seinem Punkt): mit der Ebene auf ihrem Punkt
			if mars._ebene_an():
				var pk: Vector2 = (e.punkte.get(f.id, Arena.punkt(mars, f)) as Vector2) if e.has("punkte") else Arena.punkt(mars, f)
				fig.snap_to(_ground(pk.x, pk.y))
			# mit dem Blick der Ebene (wege_15894: die gerufene Schnecke stand 85° daneben, ihr Heck lag im Weg der anderen)
			if mars._ebene_an():
				var ef: Variant = mars._ebene().finde(String(f.id))
				fig.rotation.y = ebene_yaw(ef.blick if ef != null else (PI if f.side == "FOES" else 0.0))
			fern_bereit([fig])
			rufen_ms = maxi(rufen_ms, _herbeirufen_fx(f, fig))
	var actor = e.actor
	var target = e.target
	var by = mars.find(actor) if actor != null else null
	var tg = mars.find(target) if target != null else null
	var across: bool = by != null and tg != null and actor != target and by.side != tg.side
	var lunge_ms := 0
	var busy_ms := 0
	# 2188.4 Teil 2 (Chef 05.12.: „Ebene rechnet, 3D spielt nur ab“): die Schritte der Ebene je Figur, bis sie gespielt sind (eine Zeile
	# des Rings kann vor der des Angriffs kommen); ein Weg mit Angriff spielt mit der Zeile des Angriffs (strike), ein Weg ohne sofort
	for id: Variant in e.get("wege", {}):
		var alt: Array = wege_offen.get(id, [])
		wege_offen[id] = (alt if not alt.any(func(x: Dictionary) -> bool: return String(x.h) == "angriff") else []) + e.wege[id]
	# 2188.4 (C): im Kerbensystem kommt der Weg ohne Zeile „angriff“ mit dem Schlag; erst gehen, dann schlagen
	# 2188.4 Sichtung (dreh_1072, Schnecke): ebenso Schuss und Zauber: erst die Schritte der Ebene (Seitschritt, Drehung zum Ziel), dann der Schuss
	if across and wege_offen.has(actor) and not (wege_offen[actor] as Array).any(func(x: Dictionary) -> bool: return String(x.h) == "angriff") \
			and figures.has(actor) and not figures[actor].down:
		# 2.3 (ausholen_1000): die Ansage der Meldung gilt ab ihrer Zeile, nicht erst nach dem Weg des Handelnden (Hilde ging 2,4 s,
		# Grak hielt die Axt so lange unten)
		for id: Variant in e.intents:
			if figures.has(id) and String((e.intents[id][0] as Dictionary).get("id", "")) == "heavy":
				figures[id].ausholen(true)
		_weg_spielen(actor, wege_offen[actor], e)
		wege_offen.erase(actor)
		await get_tree().create_timer(figures[actor].busy_ms / 1000.0).timeout
		# 2.3 (punkte_2147 KOBOLDS: der Held stand 0,10 m vor seinem Punkt): die Uhr läuft ein Bild vor dem Weg; der Schlag brach den
		# Weg dann ab. Erst schlagen, wenn der Weg zu Ende gespielt ist (höchstens 30 Bilder)
		var bilder := 0
		while bilder < 30 and figures.has(actor) and figures[actor].tween != null and figures[actor].tween.is_running():
			await get_tree().process_frame
			bilder += 1
	if across and (e.roll != null or e.spell != null or e.cue == "DUCKED"):
		var ew := e
		# Schuss und Zauber spielen ihren Weg (Seitschritt) nicht selbst: der bleibt für unten
		if wege_offen.has(actor) and (wege_offen[actor] as Array).any(func(x: Dictionary) -> bool: return String(x.h) == "angriff"):
			ew = e.duplicate()
			ew["wege"] = {actor: wege_offen[actor]}
			wege_offen.erase(actor)
		if e.intents.has(actor) and figures.has(actor):
			var intent_pre: Dictionary = e.intents[actor][0] as Dictionary
			var aimed_pre: Array = e.intents[actor][1] as Array
			# 2024: Bei RING=PERFECT kommt EVADED direkt ohne vorherige GOOD-Meldung; die Ansage (v. a. Kroggs „paw“)
			# muss vor strike() gesetzt sein, sonst wählt figur.gd:4905 mit ang==null bzw. alter Ansage „Hieb“ statt „Prankenhieb“.
			if String(intent_pre.get("id", "")) == "paw" or figures[actor].angesagt == null:
				figures[actor].announce(intent_pre, figures.get(aimed_pre[0]) if aimed_pre.size() > 0 else null)
		lunge_ms = figures[actor].strike(figures[target], ew)
		busy_ms = figures[actor].busy_ms
	for id: Variant in wege_offen.keys():
		var w: Array = wege_offen[id]
		if not figures.has(id) or figures[id].down or w.any(func(x: Dictionary) -> bool: return String(x.h) in ["flucht", "fort"]):
			# Raum und Flucht Schritt 3: wer flieht, läuft den Weg der Ebene (um Hindernisse, durch den Ausgang; figur.gd flee_off)
			if figures.has(id) and not figures[id].down:
				flucht_pfad[id] = w.filter(func(x: Dictionary) -> bool: return String(x.h) in ["flucht", "ausweichen"]).map(func(x: Dictionary) -> Vector3: return ebene_welt(x.p))
				# (5a): wer kein Rennen hat (der Held), geht denselben Weg der Ebene Schritt für Schritt (figur.gd ebene_spielen)
				flucht_schritte[id] = w.filter(func(x: Dictionary) -> bool: return String(x.h) in ["flucht", "ausweichen"]).map(func(x: Dictionary) -> Dictionary: return {"h": "gehen", "p": x.p, "b": x.b})
			wege_offen.erase(id)     # wer fällt oder flieht, spielt seinen Weg nicht (flee_off)
		elif not w.any(func(x: Dictionary) -> bool: return String(x.h) == "angriff"):
			var nur_drehen := w.all(func(x: Dictionary) -> bool: return String(x.h) == "drehen")
			if nur_drehen and id != actor and actor != null and figures.has(actor):
				# 2188.4 Sichtung (wege_15894 durch: der Grabhund drehte sich zum Helden, während der im Hieb vorstieß): wer sich nur dreht,
				# dreht, wenn der am Zug wieder steht
				figures[id].drehen_nach(w, figures[actor])
			elif w.any(func(x: Dictionary) -> bool: return String(x.h) in Figur.EBENE_SPIELT):
				_weg_spielen(id, w, e)
			wege_offen.erase(id)
			if id == actor or e.cue == "EBENE_WEG":     # die Meldung des Wegs ohne Angriff (ohne Handelnden) wartet, bis er gegangen ist
				busy_ms = maxi(busy_ms, figures[id].busy_ms)
	# 717.1 A (Chef 09.11., 09:03/09:06; F8): Zurechtrücken beginnt im Zug der Gegner und darf in den Zug des Helden hinein auslaufen,
	# nie erst dort anfangen: was im Zug des Helden umgestellt wurde (glide_to merkt es vor), rückt mit dem nächsten Zug der Gegner
	if by != null and by.side == "FOES":
		for fid in figures:
			if fid != actor or lunge_ms == 0:
				figures[fid].zurueck_in_reihe()
	for id in e.intents:
		var aimed: Array = e.intents[id][1]
		figures[id].announce(e.intents[id][0], figures.get(aimed[0]) if aimed.size() > 0 else null)
		if String(e.intents[id][0].get("id", "")) == "heavy":
			figures[id].ausholen(true)     # 1000: ab der Ansage holt er aus und hält die Axt oben
	for id in figures:
		if not e.intents.has(id):
			# 2065 (dreh_1072 Flanke, dreh_2065: „X setzt … ein“ kam ohne seine Ansage, das Ziel war weg, er drehte daheim zur Achse
			# des Kampforts, Rumpf bis 132° neben dem, den er eben angriff; jede Art): die Meldung ohne Ansage nimmt das Ziel nicht,
			# solange es steht; die nächste Ansage setzt das neue
			var alt = figures[id].aim
			figures[id].announce(null, alt if alt != null and is_instance_valid(alt) and not alt.down and alt.dead_at < 0 else null)
			# 1000: „Schwerer Hieb!“ nimmt die Ansage weg, die Axt bleibt oben bis zum Hieb (auch über den Ring); ist die Ansage
			# ohne Hieb weg (aus dem Tritt), senkt er sie
			if figures[id].ausgeholt():
				if e.cue == "FOE_STRIKES" and e.actor == id:
					figures[id].schlag_kommt = true
				elif not figures[id].schlag_kommt and not figures[id].lauernd:
					figures[id].ausholen(false)
	# 322.5 (Chef 14.12., 20:14 „322.5, ja“ zum Rat: kein eigenes Warnschild, dafür lauert er sichtbar): wer lauert, holt aus und hält
	# die Waffe oben; sein Schlag aus dem Lauern beginnt dort (figur.gd _hieb), wieder am Zug senkt er sie
	_lauern_zeigen(e)
	# 439 (Chef 31.10., 23:31: „beim Helden einmal die Treffer-Animation, bevor der Angriff richtig da war“; tests/wolf_mess_438.gd):
	# „wirft sich auf …“ (POUNCED) kommt als eigene Meldung nach dem Sprungbiss, wenn der Wolf schon wieder daheim steht; der Held fiel
	# dann ohne Wolf. Jetzt fällt er beim Aufprall des Sprungs (mars.gd: ein Sprung, der trifft und ihn stehen lässt, wirft ihn um),
	# und die Meldung danach zeigt nur noch den Text.
	# 438a (Chef 11.12., 06:16: „Grimmzahn beißt irgendwo hin … Dann fällt der Held um“; sturz_kampf_438a: unter den Kerben-Regeln ist
	# der Schlag, der umreißt, kein Sprung, der Held fiel erst mit der Meldung danach, 0,7 s nach dem Biss, als der Wolf schon
	# zurückwich): er fällt beim Aufschlag jedes Angriffs, nach dem die Regeln ihn umreißen (POUNCED steht an), nicht nur beim Sprung
	var wirft: bool = lunge_ms > 0 and actor != null and target != null and _kommt("POUNCED", String(target), String(actor))
	if lunge_ms > 0 and actor != null and target != null and (figures[actor].letzter_sprung and e.damage > 0 or wirft) \
			and e.hp.get(target, 1) > 0 and figures.has(target):
		var opfer = figures[target]
		opfer.sturz_vorweg = true
		var von_wo: Vector3 = figures[actor].global_position     # 438a: er fällt vom Angreifer weg
		if wirft:     # der nächste Schritt wartet, bis er wieder steht
			busy_ms = maxi(busy_ms, int(lunge_ms * 0.42) + opfer.sturz_dauer_ms(von_wo))
		get_tree().create_timer(int(lunge_ms * 0.42) / 1000.0).timeout.connect(func() -> void: if is_instance_valid(opfer): opfer.knocked_down(von_wo, wirft))
	if e.cue == "POUNCED" and target != null:
		if figures[target].sturz_vorweg:
			figures[target].sturz_vorweg = false
		else:
			figures[target].knocked_down(figures[actor].global_position if actor != null and figures.has(actor) else Vector3.INF)
	elif e.cue == "RISES" and actor != null:
		busy_ms = maxi(busy_ms, figures[actor].rise())     # 438a: der nächste Schritt wartet, bis er steht
	elif e.cue == "CIRCLE" and actor != null:
		figures[actor].howl()
	elif e.cue == "HELD_FLIEHT" and target != null and figures.has(target) and not figures[target].kann_rennen() and not (flucht_schritte.get(target, []) as Array).is_empty():
		var fs: Array = flucht_schritte[target]     # (5a) der Held geht den Weg der Ebene hinaus, dann weiter aus dem Bild
		var gang_ms: int = figures[target].ebene_spielen(fs, null)
		var p_vor: Vector2 = fs[-2]["p"] if fs.size() > 1 else Vector2(Arena.punkt(mars, figures[target].fighter))
		figures[target].flucht_hinaus_nach(gang_ms, ebene_welt(fs[-1]["p"]) - ebene_welt(p_vor))
		busy_ms = maxi(busy_ms, gang_ms)
	elif e.cue == "DRINK" and target != null and figures.has(target):
		# Samuel 14.12. (Chef 19:30): er trinkt sichtbar (figur.gd trinke); der nächste Schritt wartet, bis die Flasche weg ist
		var trank := String(e.item) if e.get("item") != null else ""
		var fig: Figur = figures[target]
		busy_ms = maxi(busy_ms, fig.trinke(trank))
		if bool(mars.items.get(trank, {}).get("licht", false)):     # Chef 14.12., 18:05: Leuchtfunke getrunken (mars.gd _drink)
			var auf := func() -> void:     # nach dem Zug (trinken.json klang_heil_s), wie die Heilung
				if not is_instance_valid(fig): return
				var neu: bool = fig.funke == null
				fig._funke_kampf()
				if neu and fig.funke != null:     # „Ein Funke steigt auf“ (sparkDrunk): von der Schulter über den Kopf (funke.gd hoch)
					fig.funke.hoch = 0.0
			get_tree().create_timer(Feuerhaende.tz("klang_heil_s", 2.2) if fig.trinkhaende != null else 0.0).timeout.connect(auf)
	elif (e.cue == "FOE_FLEES" or e.cue == "HELD_FLIEHT") and target != null and figures.has(target):     # 399.2a: die Jungwölfe laufen nach hinten davon
		figures[target].flee_off(-facing(true))
	var lands := int(lunge_ms * 0.42)
	# 348.7 (Rest aus 249, BattleFxLayer): Zauber und Pfeile fliegen sichtbar, auch daneben; der Treffer fällt, wenn sie ankommen
	var fx = _fx_of(e, by, tg, across)
	var pfeil_los := 0
	var wm_einstich: Array = [Vector3.INF]
	if fx != null:
		fx_zahl[fx] = int(fx_zahl.get(fx, 0)) + 1
		var los: float = maxf(0.0, float(figures[actor].netz_los_ms)) if fx == "WEB" else 0.0     # 494: das Netz fliegt mitten im Netzwurf los
		if fx in Zauber.BOMBS or fx == "THROWING_KNIFE":     # 935: die Flasche / das Wurfmesser fliegt los, wenn der Arm über dem Kopf nach vorn geht
			los = maxf(0.0, float(figures[actor].wurf_los_ms))
		elif fx != "WEB":     # 2199-Ü10 (1): Zauber erst nach der Wende der Partei (figur.gd strike, vordreh_ms)
			los += float(figures[actor].vordreh_ms)
		if fx == "ARROW" and figures[actor].schuss != null:     # 601: der Pfeil fliegt beim Lösen der Sehne (schuss.gd LOS)
			los = float(lunge_ms)
		elif figures[actor].zauber_los_ms >= 0:     # Offenbach (10) C: der Zauber des Schamanen geht, wenn die Stabspitze vorn ist
			los = float(figures[actor].zauber_los_ms)
		ui.einstich_ziel = wm_einstich     # K1-045: der Pfeil trägt ein, wo er steckt
		ui.deckung_ziel = _deckung_welt(e)     # (7) Teil A: der Pfeil endet in der Deckung
		ui.abwehr_ziel = _fern_abwehr(e, actor, target) if across else null     # Quakenbrück (10): am Schild oder an der Waffe, die abwehrt
		var wm_deckung: Vector3 = ui.deckung_ziel
		var wm_abwehr: Node3D = ui.abwehr_ziel
		var step: float = 0.0
		var arrives_ms: float = Zauber.arrives(fx)
		if fx == "WEB" and OS.get_environment("FX_AUS") == "":
			ui.abwehr_ziel = null
			NetzFx.spawn_wurf(self, figures[actor], figures[target], _missed(e) or e.cue == "DUCKED", los, _crit(e), String(actor), String(target), bool(mars != null and mars.kerbe))
			arrives_ms = NetzFx.arrives_ms()
		else:
			step = ui.cast(fx, actor, target, _crit(e), _missed(e) or e.cue == "DUCKED", los)
			if fx == "THROWING_KNIFE" and OS.get_environment("FX_AUS") == "":
				_start_wurfmesser_fx(actor, target, e, step + los, wm_deckung, wm_abwehr, wm_einstich)
		if figures[actor].zauber_los_ms >= 0:
			var zd: Dictionary = Figur.zauber_cast_daten(fx)
			if not zd.is_empty():
				arrives_ms = float(zd["dauer_s"]) * float(zd["arrive_share"]) * 1000.0
		lands = int(step + los + arrives_ms)
		if fx == "ARROW":     # Chef 10.12., 21:57: der Klang des Schusses kam vor dem Pfeil; er klingt, wenn der Pfeil die Sehne verlässt
			pfeil_los = int(step + los)
		elif not figures[actor].zauber_bewegung(fx).is_empty() and Figur.zauber_cast_daten(fx).is_empty():
			pfeil_los = int(step + los)     # K1-137: ebenso der Klang des Zaubers, wenn er die Hand verlässt (zauber_cast.json „standard“)
		busy_ms = maxi(busy_ms, figures[actor].busy_ms)     # 348.7b: Seitenschritt hin und zurück
	# 438 (Prüfer Film 08:18: Würfelzeile, Schaden und Leiste 0:07,9, der Wolf trifft den Helden erst 0:09,7): Meldung, Würfel,
	# Lebensleisten und Bedienfeld erst beim Aufschlag (DESIGN-ABNAHME: „Bewegung zuerst, dann eine einzige Textzeile mit Ausgang
	# und Schaden“); bis dahin zeigt shown die Leben von vorher
	var akt_kontakt: bool = target != null and actor != null and across and lunge_ms > 0 and fx == null and figures.has(actor) and figures.has(target) \
			and int(e.hp.get(target, before.get(target, 0))) < int(before.get(target, 0)) and figures[actor].wirkung_bei_kontakt()
	var zeige_cb: Callable = Callable()
	var spaeter: bool = lands > 0 and (lunge_ms > 0 or fx != null)
	if spaeter:
		var vorher := e.duplicate()
		vorher.hp = before
		shown = vorher
		var sturz: bool = target != null and figures.has(target) and figures[target].sturz_vorweg
		zeige_cb = func() -> void:
			if is_same(shown, vorher):
				shown = e
			_zeigen(e)
			# 438 (Prüfer Film r2: „prallt gegen Ansgar“ 3,7 s nach dem Biss): die Meldung zum Sturz (POUNCED) kommt von den Regeln
			# erst nach dem Sprungbiss, gespielt, wenn der Wolf daheim ist; der Held fällt aber beim Aufprall. Jetzt steht sie mit dem Biss
			if sturz and actor != null:
				_vorweg("POUNCED", String(target), String(actor))
		if not akt_kontakt:
			get_tree().create_timer(lands / 1000.0).timeout.connect(zeige_cb)
	else:
		shown = e
		_zeigen(e)
	# 399.3: Klang der Meldung wie MarsSound.kt, der Treffer, wenn er im Bild landet (nur mit dem Autoload Klang der Spielfassung)
	var klang = get_node_or_null("/root/Klang")
	var klang_cb := Callable()
	var schwung_cb := Callable()
	if klang != null and not e.get("klang_vorweg", false):     # 296.3: schon mit der Zeile vorweg gespielt
		if "pfeil_los_ms" in klang:
			klang.pfeil_los_ms = pfeil_los
		if "treffer_wartet" in klang:     # Treffer-Zeit: der Klang des Treffers kommt mit der Berührung, wie Zucken und Zahl
			klang.treffer_wartet = akt_kontakt
		klang.kampf(e, mars, lands if lunge_ms > 0 or fx != null else -1)
		if "treffer_ruf" in klang:
			klang_cb = klang.treffer_ruf
		if "schwung_ruf" in klang:
			schwung_cb = klang.schwung_ruf
	for id in e.hp:
		if not figures.has(id):
			continue
		var was: int = before.get(id, e.hp[id])
		# 406: wer mit Schild kämpft, wehrt ab, bevor der Angriff ankommt (Figur.abwehr); welche Abwehr, sagt die Art des Angriffs
		var art := ""
		if target == id and across and actor != null and figures.has(actor):
			art = "sprung" if figures[actor].letzter_sprung and lunge_ms > 0 else ("fern" if fx != null else "nah")
		if e.hp[id] < was:
			var mx: int = mars.find(id).max_hp if mars.find(id) != null else 1
			if e.hp[id] <= 0:
				# 1215: der tödliche Treffer für das physikalische Sterben: woher, womit, wie stark. Ohne Angreifer (Gift, Blutung,
				# Feuer über Zeit) kein Stoß; Pfeil klein und punktuell, Zauber als Druck, Anspringen wirft um
				var tt := {"art": "still", "anteil": float(was - e.hp[id]) / maxf(mx, 1), "kritisch": _crit(e)}
				var taeter = figures.get(actor) if actor != null else null
				if target == id and across and taeter != null:
					tt.art = "sprung" if art == "sprung" else ("pfeil" if fx in ["ARROW", "THROWING_KNIFE"] else ("zauber" if fx != null else "nah"))
					if tt.art == "nah" and e.get("wucht") in ["schwer", "schild"]:     # 1333: Wuchtschlag, Zweihänder, Schildstoß (mars.gd wucht)
						tt.art = String(e.wucht)
					tt.von = to_global(taeter.angriff_von) if taeter.angriff_von != Vector3.INF else taeter.global_position
				figures[id].tod_treffer = tt
			# 438a (Chef 11.12., 08:26: „da muss ein sichtbarer Treffer sein“): nennt die Ebene zum Treffer eine Abwehr, an der der Angriff
			# vorbeikommt (der Schild zu hoch für den Wolf, zu tief für Grimmzahn), spielt der Getroffene sie vor dem Aufschlag
			var wt: Array = figures[actor].ebene_wehr if art in ["nah", "sprung"] and figures.has(actor) else []
			if wt.size() >= 2 and String(wt[0]) != "" and e.hp[id] > 0 and figures[id].blockt():
				figures[id].wehr_gegen = figures[actor]
				var von_w: Vector3 = to_global(figures[actor].angriff_von) if figures[actor].angriff_von != Vector3.INF else figures[actor].global_position
				figures[id].abwehr(lands, art, von_w, false, false, String(wt[0]), figures[actor].vorstoss_ab_ms)
			if OS.get_environment("SCHAU_FEHL") != "" and target == id:
				print("TREFFER %s -> %s: %d Schaden%s, Bild %d + %d ms" % [actor, id, was - e.hp[id], ", Streifer" if bool(e.get("streif", false)) else "", Engine.get_frames_drawn(), lands])
			# Teil 2: beißt ein Tier einen Helden, ruckt der vom Beißer weg (sturz.json biss_ruck)
			if target == id and across and figures.has(actor) and figures[id].fighter.monster == null and _ist_biss(actor, target, lunge_ms, fx):
				figures[id].ruckt_vom_biss(lands, figures[actor].global_position, figures[actor])
			if target == id and art == "nah":
				figures[actor].waffe_stoppt("treffer", figures[id], lands)
			var von_pos: Vector3 = (to_global(figures[actor].angriff_von) if figures[actor].angriff_von != Vector3.INF else figures[actor].global_position) if art != "" else Vector3.INF     # 2071: das Zittern nie zum Angreifer
			if akt_kontakt and target == id:
				if zeige_cb.is_valid():
					figures[actor].kontakt_rufen(zeige_cb)
				if klang_cb.is_valid():
					figures[actor].kontakt_rufen(klang_cb)
				if schwung_cb.is_valid():
					figures[actor].schwung_rufen(schwung_cb)
				var ziel_fig: Variant = figures[id]
				var dies_treffer: bool = e.hp[id] <= 0
				var schwer_treffer: bool = (was - e.hp[id]) * 4 >= mx
				figures[actor].kontakt_rufen(func() -> void:
					if is_instance_valid(ziel_fig):
						ziel_fig.hurt(0, dies_treffer, schwer_treffer, art, von_pos))
			else:
				figures[id].hurt(lands, e.hp[id] <= 0, (was - e.hp[id]) * 4 >= mx, art, von_pos)
		elif target == id and _missed(e) and _an_deckung(e):
			# (7) Teil A (Chef 11.12., 10:57: „dann schlage ich ja die Deckung“): der Angriff endet an der Deckung, das Ziel bleibt stehen
			if OS.get_environment("SCHAU_FEHL") != "":
				print("FEHLWURF %s -> %s: Deckung %s, Bild %d + %d ms" % [actor, id, e["deckung"].get("name", ""), Engine.get_frames_drawn(), lands])
		elif target == id and _missed(e) and across and figures[id].blockt() and e.cue != "EVADED" and _fehl_art(actor) != "Ausweichen":     # 949: perfekter Ring weicht aus; 438a: wer nach der Regel ausweicht, pariert nicht
			# 406.2: gelungene Abwehr nach der Seite des Angreifers, gegen tiefe Gegner tief
			var af = figures.get(actor)
			var von := Vector3.INF     # 662: vom Platz, an dem der Angriff ankommt, nicht von dort, wo er losläuft
			if af != null:
				von = to_global(af.angriff_von) if af.angriff_von != Vector3.INF else af.global_position
			var wd: Array = af.ebene_wehr if af != null else []     # 438a: die Abwehr, deren Schild den Angriff nach der Ebene fängt
			figures[id].wehr_gegen = af
			figures[id].abwehr(lands, art, von, true, af != null and af.niedrig(), String(wd[1]) if wd.size() >= 2 else "", af.vorstoss_ab_ms if af != null else -1)
			if af != null and art == "nah":
				af.waffe_stoppt("schild", figures[id], lands)
			if OS.get_environment("SCHAU_FEHL") != "":
				print("FEHLWURF %s -> %s: Abwehr, Bild %d + %d ms" % [actor, id, Engine.get_frames_drawn(), lands])
		elif target == id and _missed(e) and across and e.cue != "EVADED" and _pariert_art(actor, id) and figures[id].pariert(lands,
				(to_global(figures[actor].angriff_von) if figures[actor].angriff_von != Vector3.INF else figures[actor].global_position) if figures.has(actor) else Vector3.INF,
				figures[actor].schlag_hoehe() if figures.has(actor) else INF):
			# (10) Parade ohne Schild (Chef 11.12., 10:56; 14.12., 07:23): sagt die Regel „Waffe“, pariert er mit der Waffe (figur.gd pariert)
			if figures.has(actor):
				figures[actor].waffe_stoppt("parade", figures[id], lands)
			if OS.get_environment("SCHAU_FEHL") != "":
				print("FEHLWURF %s -> %s: Parade, Bild %d + %d ms" % [actor, id, Engine.get_frames_drawn(), lands])
		elif target == id and _missed(e) and across:
			# 438 (Prüfer Film r2: Klinge durch Wolf 2 ohne Treffer): wer ausweicht, ist schon weg, wenn der Hieb ankommt
			var af_d: Variant = figures.get(actor) if actor != null else null
			var von_d: Vector3 = (to_global(af_d.angriff_von) if af_d.angriff_von != Vector3.INF else af_d.global_position) if af_d != null else Vector3.INF
			figures[id].dodge(maxi(0, lands - AUSWEICH_VOR_MS) if (lunge_ms > 0 and fx == null) or fx == "THROWING_KNIFE" else lands, "", von_d)
			if figures.has(actor) and art == "nah":
				figures[actor].waffe_stoppt("ausweichen", figures[id], lands)
			if OS.get_environment("SCHAU_FEHL") != "":
				print("FEHLWURF %s -> %s: Ausweichen, Bild %d + %d ms" % [actor, id, Engine.get_frames_drawn(), lands])
		elif target == id and across and art in ["nah", "sprung"] and figures.has(actor) and bool(e.get("ruestung", false)):     # die Rüstung fängt alles ab: getroffen ohne Schaden, die Waffe hält am Körper, der Getroffene wehrt/ruckt wie beim Treffer
			var wt: Array = figures[actor].ebene_wehr
			if wt.size() >= 2 and String(wt[0]) != "" and e.hp[id] > 0 and figures[id].blockt():
				figures[id].wehr_gegen = figures[actor]
				var von_w: Vector3 = to_global(figures[actor].angriff_von) if figures[actor].angriff_von != Vector3.INF else figures[actor].global_position
				figures[id].abwehr(lands, art, von_w, false, false, String(wt[0]), figures[actor].vorstoss_ab_ms)
			if figures[id].fighter.monster == null and _ist_biss(actor, target, lunge_ms, fx):
				figures[id].ruckt_vom_biss(lands, figures[actor].global_position, figures[actor])
			if art == "nah":
				figures[actor].waffe_stoppt("ruestung", figures[id], lands)
	_fx_szene2(e, actor, target, by, tg, across, lands, lunge_ms, fx, akt_kontakt, wm_einstich)
	# 249 (wie im alten MARS, SkirmishScreen.kt): beim Aufschlag rückt ein kritischer oder tödlicher Schlag die Szene heran
	# und ruckt sie in Schlagrichtung; ein Hieb, Biss oder Schuss, der trifft, lässt Blut spritzen, weg vom Schlagenden
	if target != null and actor != null and e.damage > 0 and figures.has(target) and tg != null:
		var crit := _crit(e)
		var w := Wucht.of(crit, e.damage, tg.max_hp, e.hp.get(target, 1) <= 0)
		var gore := 1.0 - float(e.hp.get(target, 0)) / maxi(tg.max_hp, 1)
		var wound: bool = e.wound and blood_level() > 0
		# 438a (Chef 11.12., 06:58: „die Wölfe müssen den Helden treffen, weil wenn sie nicht treffen, kann ich nicht bluten“): beißt
		# ein Tier einen Helden, spritzt Blut nur, wenn die Schnauze den Körper erreicht hat (gemessen kurz vor und beim Aufschlag);
		# endet der Biss am Schild, bleibt es beim Ruck
		var biss: bool = wound and _ist_biss(actor, target, lunge_ms, fx)
		if biss:
			_blut_bei_kontakt(actor, target, lands, func() -> void:
				ui.bleed(actor, target, w == Wucht.CRIT or (w == Wucht.KILL and crit), gore, "")
				# Film 25: die gemalten runden Tropfen lagen als Scheiben über Held und Söldnerin; mit dem Effekt am Körper bleiben sie weg
				if TrefferFx.aktiv() and TrefferFx.fuer_anlass("biss") != "" and TrefferFx.szene(TrefferFx.fuer_anlass("biss")) != null:
					ui.bleeding["ohne_bild"] = true
				_fx_biss(actor, target, true, bool(e.get("streif", false))))     # endet der Biss am Schild: kein Effekt (der der Parade leuchtet dort golden über die halbe Szene, Probebild 11.12.)
		# Auftrag 34: das gemalte Blut wie der Effekt an der Stelle und im Bild der Berührung (figur.gd blut_rufen), einmal je Treffer
		var blut_mal := [0]
		var blut_cb: Callable = func(stelle := Vector3.INF) -> void:
			if blut_mal[0] == 0:
				ui.bleed(actor, target, w == Wucht.CRIT or (w == Wucht.KILL and crit), gore, tg.monster.id if tg.monster != null else "",
						to_local(stelle) if stelle != Vector3.INF else Vector3.INF)
			blut_mal[0] += 1
		var blut_an_klinge: bool = wound and not biss and lunge_ms > 0 and across and figures.has(actor) and figures[actor].blut_rufen(blut_cb, figures[target])
		var treffer_fx_cb: Callable = func() -> void:
			var blutet: bool = wound and not biss and not blut_an_klinge
			if Wucht.jolt_dp(w) > 0.0:
				# 438 (Prüfer Film 08:18: Kamera zoomt 0:38 ruckartig): kam der Schlag, während der vorige noch heranrückte,
				# sprang die Linse auf Grundstellung und von dort neu heran; jetzt beginnt er, wo die Linse gerade steht
				# 992 (kamera_992: hatte _rand_kamera die Linse zurückgenommen, sprang sie beim Schlag in einem Bild auf Grundstellung): von dort
				var z0_: float = cam_z if not hit.is_empty() or rand_z >= 1.0 else rand_z
				var p0_: Vector2 = cam_p if not hit.is_empty() or rand_z >= 1.0 else rand_p
				hit = {"by": actor, "on": target, "w": w, "t0": clock_ms, "z0": z0_, "p0": p0_}
			if blutet:
				var blut_ort: Vector3 = Vector3.INF
				if not wm_einstich.is_empty() and wm_einstich[0] != Vector3.INF:
					blut_ort = wm_einstich[0]
				ui.bleed(actor, target, w == Wucht.CRIT or (w == Wucht.KILL and crit), gore, tg.monster.id if tg.monster != null else "", blut_ort)
		if akt_kontakt:
			figures[actor].kontakt_rufen(treffer_fx_cb)
		else:
			get_tree().create_timer(lands / 1000.0).timeout.connect(treffer_fx_cb)
	# 399.2 (Chef 28.10., 16:10: „wenn nur noch zwei Wölfe da sind und die dann in einer Linie stehen, dann läuft der hintere Wolf
	# durch den vorderen“; umweg_399 Lauf 168): greift einer von hinten an, tauscht er mit dem vorderen den Platz (mars.gd
	# _leap_forward); beide liefen zugleich auf derselben Linie gegeneinander. Wer Platz macht, geht erst, wenn der Angreifer vorbei ist
	# 438 (Prüfer Film 08:18: Platztausch 1/3, während Wolf 3 angreift): wer Platz macht, geht erst nach dem Biss (Angriff, Treffer,
	# dann Neuformation wie 439), nicht schon, wenn der Angreifer anläuft
	var warte_ms: int = lands + 200 if lunge_ms > 0 and actor != null and figures.has(actor) else 0
	# 439 (Chef 31.10., 23:31: „Neuformation der Wölfe beginnt, bevor der getroffene Wolf stirbt“): fällt in dieser Meldung ein
	# Gegner, rücken die anderen erst auf, wenn er gestürzt ist und gelegen hat (Figur.sterbe_ms, LIEGT_MS); erst Angriff, Treffer,
	# Tod, dann die Neuformation. Die nächste Meldung wartet so lange.
	var tot_ms := -1
	for id in e.hp:
		if figures.has(id) and e.hp[id] <= 0 and before.get(id, 1) > 0 and figures[id].fighter.side == "FOES":
			tot_ms = maxi(tot_ms, lands + figures[id].sterbe_ms() + Figur.LIEGT_MS)
	if tot_ms > 0:
		# 438 (Prüfer Film 08:18: Todesmeldung 0,7 s nach dem Verschwinden): „… bricht zusammen“ (FOE_FALLS, die nächste Meldung
		# der Regeln) steht in der Zeile, sobald er gefallen ist, nicht erst nach Liegen und Ausblenden
		var fall_ms := -1
		for id in e.hp:
			if figures.has(id) and e.hp[id] <= 0 and before.get(id, 1) > 0 and figures[id].fighter.side == "FOES":
				# 438 (Prüfer Film r2: „sackt zusammen“ 1 s nach dem Liegen): die Zeile, während er zusammensackt (Rumpf erreicht den
				# Boden bei gut 0,8 der Bewegung „Tod“, wolf_mess_438), nicht erst, wenn die Bewegung zu Ende ist
				fall_ms = maxi(fall_ms, lands + int(figures[id].sterbe_ms() * TODESZEILE_ANTEIL))
		await get_tree().create_timer(fall_ms / 1000.0).timeout
		_todesmeldung_vorweg(e)
		await get_tree().create_timer(maxi(0, tot_ms - fall_ms) / 1000.0).timeout
		warte_ms = 0
	# 1589.4 (1526, DESIGN-GEGNER.md 5, Sokrates 24.11., 21:50 (b)): tauscht ein vorderer Gegner mit einem hinteren, weicht der vordere
	# nur so weit, dass der Nachrücker vorbeikommt (Arena.platz_machen, beiseite), nicht ganz nach hinten; Untote und Krogg bleiben
	frei_platz.clear()
	var ebene_bild: bool = mars._ebene_an()     # 2188.4 Teil 2: die Plätze sind die Punkte der Ebene, das Bild wählt keine
	var nach_hinten := []
	var nach_vorn := []
	for f in mars.fighters():
		var alt: Array = stelle_fest.get(f.id, [])
		if f.side == "FOES" and e.places.has(f.id) and not alt.is_empty() and figures.has(f.id):
			if alt[0].x == Mars.FRONT and e.places[f.id].x == Mars.BACK:
				nach_hinten.append(f.id)
			elif alt[0].x == Mars.BACK and e.places[f.id].x == Mars.FRONT:
				nach_vorn.append(f.id)
	if not ebene_bild and nach_hinten.size() == 1 and nach_vorn.size() == 1 and Arena.setzt_ab(String(mars.find(nach_hinten[0]).monster.get("id", ""))):
		var q: Vector3 = figures[nach_hinten[0]].position
		var p2 := Arena.platz_machen(Vector2(q.x, q.z))
		frei_platz[nach_hinten[0]] = Vector3(p2.x, q.y, p2.y)
		if OS.get_environment("SCHAU_1526") != "":
			print("1526 %s macht Platz für %s: nach %s (steht %s)" % [nach_hinten[0], nach_vorn[0], frei_platz[nach_hinten[0]], figures[nach_hinten[0]].position])
	# 717.1 A (F8): neu gestellt wird das Rudel nur im Zug der Gegner; im Zug des Helden bleibt jeder, wo er hin will
	var rudel := {} if ebene_bild else _rudel_plaetze(by == null or by.side != "FOES" or tot_ms > 0 or mars.fighters().any(func(x: Variant) -> bool: return x.side == "FOES" and x.hp <= 0), e.places)
	for f in mars.fighters():
		# 573 (Chef 04.11., 20:33: „wenn jemand tot ist, bitte nicht mehr die Position verändern“; der letzte Jungwolf wurde nach dem
		# Haken „ich gewinne“ tot in die Mitte gezogen, tote_573): wer keine Trefferpunkte mehr hat, bleibt liegen, wo er fiel
		if figures.has(f.id) and e.places.has(f.id) and not f.fled and f.hp > 0:     # 399.2a: wer flieht, kommt nicht an seinen Platz zurück
			if ebene_bild:
				var pk := Arena.punkt(mars, f) if not e.has("punkte") else (e.punkte.get(f.id, Arena.punkt(mars, f)) as Vector2)
				var zp := _ground(pk.x, pk.y)
				var alt_platz: Variant = ebene_platz.get(f.id, e.places[f.id])
				ebene_platz[f.id] = e.places[f.id]
				# Platztausch (wechsel_950, tausch_1041): neuer Platz ohne Schritte der Ebene, das Bild geht hin (_wechsel_gehen)
				if alt_platz != e.places[f.id] and not e.get("wege", {}).has(f.id):
					figures[f.id].glide_to(zp, by != null and by.side == "FOES")
				else:
					figures[f.id].home = zp
				continue
			var ziel: Vector3 = rudel[f.id] if rudel.has(f.id) else _platz_am_gegner(f, e.places[f.id])
			if warte_ms > 0 and f.id != actor and not figures[f.id].home.is_equal_approx(ziel):
				get_tree().create_timer(warte_ms / 1000.0).timeout.connect(figures[f.id].glide_to.bind(ziel, by != null and by.side == "FOES"))
			else:
				figures[f.id].glide_to(ziel, by != null and by.side == "FOES")
	# 717 C: beim Platztausch kommt der neue Platz des einen vor dem des anderen; erst wenn alle Plätze dieser Meldung stehen, rücken
	# die Vorgemerkten (im Zug der Gegner)
	if by != null and by.side == "FOES":
		for fid in figures:
			figures[fid].zurueck_in_reihe()
	busy_ms = maxi(busy_ms, rufen_ms)
	if tot_ms > 0:
		await get_tree().create_timer(maxi(SAY_MS, maxi(lunge_ms, busy_ms) - tot_ms) / 1000.0).timeout
		return
	# 751 (Chef 09.11., 14:00: „manchmal verschwindet das einfach alles“; haenger_751: je Biss 8 s „…“): lunge_ms ist die Zeit bis zum
	# Treffer geteilt durch 0,42 und wuchs mit dem Anlauf weit über die Bewegung hinaus; ein Gegner meldet seine wirkliche Dauer
	# (busy_ms, ohne das Zurechtrücken, das in den Zug des Helden auslaufen darf, F8)
	var dauer := busy_ms if busy_ms > 0 and by != null and by.side == "FOES" else maxi(lunge_ms, busy_ms)
	await get_tree().create_timer(maxi(NACHTRAG_MS if _nur_nachtrag(e) else SAY_MS, dauer) / 1000.0).timeout


## K1-149: gemeinsame Regel für alle gerufenen Zweibeiner (Figur.ZWEI, keine Tiere).
## Der Gerufene bleibt bis zeige_ms im gedämpften Beschwörungskreis unsichtbar; fehlt der Effekt, erscheint er sofort.
## Solange der Beschwörungskreis läuft, zählt ihn die Kamera samt Kreisradius mit, damit der Kreis von Anfang an ganz im Bild liegt.
var _herbeirufen_aktiv: Dictionary = {}     # fig_id -> {"fx": WeakRef, "pos": Vector3, "r": float}

func _herbeirufen_eintrag(fig: Figur) -> Dictionary:
	if fig == null or fig.fighter == null:
		return {}
	var id: String = String(fig.fighter.id)
	if not _herbeirufen_aktiv.has(id):
		return {}
	var d: Dictionary = _herbeirufen_aktiv[id]
	var w: Variant = d.get("fx")
	var obj: Variant = (w as WeakRef).get_ref() if w is WeakRef else null
	if obj == null or not is_instance_valid(obj):
		_herbeirufen_aktiv.erase(id)
		return {}
	return d


func _im_herbeirufen(fig: Figur) -> bool:
	return not _herbeirufen_eintrag(fig).is_empty()


func _kamera_zaehlt(fig: Figur) -> bool:
	return fig != null and (fig.visible or _im_herbeirufen(fig))


func _herbeirufen_radius(fx_node: Node3D) -> float:
	if fx_node == null:
		return 0.0
	var sc: float = maxf(absf(fx_node.scale.x), absf(fx_node.scale.z))
	var kreis: GPUParticles3D = fx_node.find_child("Circle", true, false) as GPUParticles3D
	if kreis != null and kreis.draw_pass_1 is PlaneMesh:
		var s: Vector2 = (kreis.draw_pass_1 as PlaneMesh).size
		return maxf(s.x, s.y) * 0.5 * sc
	var r: float = 0.0
	for p: Node in fx_node.find_children("*", "GPUParticles3D", true, false):
		var gp: GPUParticles3D = p as GPUParticles3D
		if gp.draw_pass_1 is PlaneMesh:
			var s2: Vector2 = (gp.draw_pass_1 as PlaneMesh).size
			r = maxf(r, maxf(s2.x, s2.y) * 0.5 * sc)
	return r


func _herbeirufen_punkte(fig: Figur, global := false) -> Array[Vector3]:
	var d: Dictionary = _herbeirufen_eintrag(fig)
	var r: float = float(d.get("r", 0.0))
	if r <= 0.0:
		return []
	var c: Vector3 = d.get("pos", fig.position)
	if global:
		c = to_global(c)
	return [c + Vector3(r, 0.0, 0.0), c + Vector3(-r, 0.0, 0.0), c + Vector3(0.0, 0.0, r), c + Vector3(0.0, 0.0, -r)]


func _herbeirufen_fx(f: Mars.Fighter, fig: Figur) -> int:
	if not f.called_in or f.monster == null or not (Mars.koerper_of(f.monster) in Figur.ZWEI):
		return 0
	var fx_name: String = TrefferFx.fuer_anlass("herbeirufen")
	if fx_name == "":
		return 0
	var hoehe: float = fig.gob_h if fig.gob_h > 0.0 else maxf(fig.head().y - fig.position.y, 0.5)
	var fx_node: Node3D = TrefferFx.zeige(fx_name, self, fig.position, hoehe)
	if fx_node == null:
		return 0
	var e_fx: Dictionary = TrefferFx.eintrag(fx_name)
	var zeige_ms: int = int(e_fx.get("zeige_ms", 0))
	var dauer_ms: int = int(e_fx.get("dauer_ms", 3000))
	_herbeirufen_aktiv[String(f.id)] = {"fx": weakref(fx_node), "pos": fig.position, "r": _herbeirufen_radius(fx_node)}
	if zeige_ms > 0:
		fig.visible = false
		var wf: WeakRef = weakref(fig)
		get_tree().create_timer(zeige_ms / 1000.0).timeout.connect(func() -> void:
			var g: Variant = wf.get_ref()
			if g != null and is_instance_valid(g):
				(g as Node3D).visible = true)
	return dauer_ms


## 1589.4 Rudel (DESIGN-GEGNER.md 4; Chef 26.11., 10:29 „wie weit hinten will denn der eine Wolf noch stehen? Der geht ja dann sogar
## zurück, wenn ein anderer angreift“): wer im Rudel kämpft (Arena.rolle_jetzt „rudel“), wartet an seinem Angriffsplatz um sein Ziel
## mit eigener Gasse (Arena.rudel_platz), nicht auf dem Platz der Reihe; wer schon näher steht, wählt zuerst; wer höchstens einen
## halben Schritt (Figur.ZUR_SEITE_M) neben seinem Abstand steht, bleibt. Kennung → Platz (Welt)
## [halten]: einer fiel (973, F3 „Angriff, Treffer, Tod; die Übrigen bleiben stehen“, wolf_mess_438: nach einem Tod rückt keiner ohne
## neuen Platz der Regeln): wer seinen Platz in [plaetze] behält, bleibt, wo er ist
var rudel_reihe := {}     # Kennung → Platz der Regeln, als sein Rudelplatz zuletzt gerechnet wurde
func _rudel_plaetze(halten := false, plaetze := {}) -> Dictionary:
	var aus := {}
	var rudel := []
	for f: Variant in mars.fighters():
		if f.side != "FOES" or f.hp <= 0 or f.fled or f.monster == null or not figures.has(f.id):
			continue
		var t: Variant = Arena.ziel(mars, f)
		if t == null:
			var fe: Array = mars.feinde(f)
			t = fe[0] if not fe.is_empty() else null
		if t != null and figures.has(t.id) and Arena.rolle_jetzt(mars, f, t) == "rudel":
			rudel.append([f.id, figures[t.id]])
	rudel.sort_custom(func(x: Array, y: Array) -> bool: return figures[x[0]].position.distance_to(x[1].position) < figures[y[0]].position.distance_to(y[1].position))
	var ids := rudel.map(func(x: Array) -> String: return x[0])
	var andere := figures.values().filter(func(o: Variant) -> bool: return o.visible and not o.down and o.dead_at < 0 and not o.fighter.id in ids)
	var gassen := []
	for x: Array in rudel:
		var fig: Variant = figures[x[0]]
		var t: Variant = x[1]
		if halten and rudel_reihe.has(x[0]) and rudel_reihe.get(x[0], null) == plaetze.get(x[0], null):
			aus[x[0]] = fig.home
			gassen.append(Arena.weg_kapsel(Vector2(fig.home.x, fig.home.z), Vector2(t.position.x, t.position.z), fig.weg_laenge(), fig.umriss_r()))
			continue
		rudel_reihe[x[0]] = plaetze.get(x[0], null)
		var weit: float = fig.angriffsplatz_m(t)
		if weit == INF:
			continue
		var kaps: Array = andere.filter(func(o: Variant) -> bool: return o != t).map(func(o: Variant) -> Array: return o.umriss_kapsel())
		# wartet ein neuer Platz auf seinen Zug (platz_neu, 717.1 A), von dort aus, sonst wiche sein Platz wieder von dem ab, auf den
		# der Held zielt (wolf_mess_438: Hieb auf den alten Platz, Wolf 0,17 m im Helden); sonst von dort, wo er steht
		var von: Vector3 = fig.home if fig.platz_neu else fig.position
		var pg: Array = Arena.rudel_platz(Vector2(t.position.x, t.position.z), Vector2(von.x, von.z), weit,
				fig.angriffsplatz_m(t, false), fig.weg_laenge(), fig.umriss_r(), kaps, gassen, Figur.ZUR_SEITE_M * fig._scale())
		if (pg[1] as Array).is_empty():
			continue
		gassen.append(pg[1])
		aus[x[0]] = Vector3(pg[0].x, fig.position.y, pg[0].y)
		if OS.get_environment("SCHAU_RUDEL") != "":
			print("RUDEL %s an %s: Platz %s (%.2f m), steht %s" % [x[0], t.fighter.id, aus[x[0]], weit, fig.position])
	return aus


## Zeile, Bedienfeld und Würfel einer Meldung (438: beim Aufschlag, sonst sofort); vorweg Gezeigtes nicht noch einmal
func _zeigen(e: Dictionary) -> void:
	if e.text != "" and not e.get("vorweg", false):
		ui.log_line(e.text, e.get("cue") in ["EINGEBUNG", "RING_ERSTER"])     # 840: Eingebung in eigener Farbe; 785.12 wie sie (219T)
	ui.refresh()
	ui.show_roll(e)


## 438: die Meldung „fällt“ zu den Gegnern, die in [e] gefallen sind, wartet schon (die Regeln sagen sie gleich nach dem Schlag);
## jetzt in die Zeile, ihr Schlag zeigt dann nur noch den Rest
func _todesmeldung_vorweg(e: Dictionary) -> void:
	beats_lock.lock()
	for b in beats:
		if b.has("say") and b.say.get("cue") == "FOE_FALLS" and e.hp.get(b.say.get("target"), 1) <= 0 and not b.say.get("vorweg", false):
			b.say["vorweg"] = true
			ui.log_line(b.say.text)
			# 296.3 (Chef 08.11., 21:28, t270.11: Geheul „3 Sekunden zu spät“): Klang der Zeile (Sturz, Todesschrei) mit ihr, nicht
			# erst, wenn die Meldung nach dem Liegen dran ist
			var klang = get_node_or_null("/root/Klang")
			if klang != null:
				b.say["klang_vorweg"] = true
				klang.kampf(b.say, mars)
	beats_lock.unlock()


## 438: die nächste wartende Meldung [cue] an [target] jetzt in die Zeile (die Bewegung dazu ist schon zu sehen)
## 438a: steht eine Meldung mit [cue] für [target] schon an?
## 438a (Chef 11.12., 06:58): Blut eines Bisses erst, wenn die Schnauze den Körper erreicht (frühestens beim Aufschlag nach
## [lands_ms], spätestens blut_nachlauf_ms danach); erreicht sie ihn nicht, spritzt nichts
func _ist_biss(actor: Variant, target: Variant, lunge_ms: int, fx: Variant) -> bool:
	return lunge_ms > 0 and fx == null and actor != null and target != null and figures.has(actor) and figures.has(target) \
			and figures[actor].fighter.monster != null and not figures[actor]._zweibeiner() and figures[target].fighter.monster == null \
			and figures[actor].schnauze_luecke(figures[target]) < INF


## der gekaufte Effekt zum Biss: am Körper der Treffer (Blut), sonst der Aufprall am Schild wie bei der Parade
func _fx_biss(actor: Variant, target: Variant, am_koerper: bool, streif := false) -> void:
	if not TrefferFx.aktiv() or not figures.has(actor) or not figures.has(target):
		return
	var af: Variant = figures[actor]
	var tf: Variant = figures[target]
	var richt: Vector3 = (tf.position - af.position) * Vector3(1, 0, 1)
	richt = richt.normalized() if richt.length() > 0.01 else Vector3.FORWARD
	var hoehe: float = tf.head().y - tf.position.y
	if am_koerper:
		# 438a (Prüfer zu Film 14): Blut und Funken dort, wo die Schnauze den Körper berührt, nicht auf fester Brusthöhe
		var ort: Vector3 = tf.position + Vector3.UP * hoehe * 0.55 - richt * ui._girth(tf) * 0.6
		var kp: Vector3 = af.schnauze_kontakt(tf)[1] if af.has_method("schnauze_kontakt") else Vector3.INF
		if kp != Vector3.INF:
			ort = to_local(kp)
		# zwei Prüfer zu Film 29 bis 31: das Blut sitzt an der Spitze der Schnauze (dort sind die Zähne im Bild am Körper)
		var sp: Vector3 = af.schnauze_spitze(to_global(af.position + richt) - to_global(af.position)) if af.has_method("schnauze_spitze") else Vector3.INF
		if sp != Vector3.INF:
			ort = to_local(sp)
		# Film 24 (zwei Prüfer: das Blut saß im Bild an der Schnauze des Wolfs, der gelbe Stern des Streifers las sich als Abwehr): das
		# Blut spritzt vom Angreifer weg über den Gebissenen; Zähne schlagen keine Funken, der Streifer zeigt nur Blut
		# Film 25 (zwei Prüfer: das Blut hing an der Schnauze, als der Held schon fiel; flache rote Scheiben): der Effekt des Bisses hängt
		# am Gebissenen und geht mit ihm; ohne eigenen Eintrag (fx.anlass.biss) wie bisher
		var bb := TrefferFx.fuer_anlass("biss")
		if bb != "" and tf is Node3D:
			# der Effekt bleibt Kind des Kampforts (im Baum der Figur zählte sein Netz in ihren Umriss) und folgt ihr Bild für Bild
			# Film 26 (Tafel 06: das Blut des Wolfsbisses spritzte hinten aus dem Rücken): es spritzt nach oben, nur leicht vom Angreifer weg
			var hoch := float(Figur.sturz_regel.get("blut_hoch", 0.0))
			# Film 28 (Bild 1502: nach oben sprühte das Blut Grimmzahn über das Gesicht): es sprüht vom Maul weg, nach oben, wenn der
			# Kopf des Beißers tiefer ist als der des Gebissenen (Wolf), sonst nach unten (Grimmzahn beißt von oben)
			var auf := 1.0 if af.head().y <= tf.head().y else -1.0
			# Film 28 (zwei Prüfer, Bild 1176: das Blut lag über dem Kopf des Wolfs und las sich als Treffer des Helden, die Menge wie
			# ein voller Biss; Sokrates 13.12., 02:28: „das Blut spritzt zum Helden hin“): beißt der Kleinere, spritzt es mehr vom
			# Angreifer weg (blut_hoch_klein), der Streifer blutet weniger (blut_streif_anteil)
			if auf > 0.0:
				hoch = float(Figur.sturz_regel.get("blut_hoch_klein", hoch))
			if streif:
				hoehe *= float(Figur.sturz_regel.get("blut_streif_anteil", 1.0))
			var fx := TrefferFx.zeige(bb, self, ort, hoehe, (-Vector3.UP * hoch * auf - richt * (1.0 - hoch)).normalized())     # der Effekt sprüht gegen seine Blickrichtung (Film 27: mit +UP hing das Blut als Band nach unten)
			if fx != null:
				_folge(fx, (tf.model if tf.model != null else tf) as Node3D, float(Figur.sturz_regel.get("blut_folgt_s", 0.0)), tf)
		else:
			TrefferFx.zeige(TrefferFx.fuer_anlass("treffer"), self, ort, hoehe, -richt)
		return
	var schild := tf.model.find_child("Schild", true, false) as Node3D if tf.model != null else null
	if schild == null or not schild.visible:
		return
	TrefferFx.zeige(TrefferFx.fuer_anlass("parade"), self, to_local(schild.global_position) - richt * 0.1, 1.8, -richt)



## 438a: [fx] geht [dauer_s] lang mit [mit] mit (der Gebissene fällt, sein Blut bleibt an ihm)
## [steht]: die Figur dazu; hält sie nach dem Biss ihre Abwehr und ruckt nur vom Beißer weg (figur.gd _biss_halt), bleibt das Blut an
## der Schnauze stehen (zwei Prüfer zu Film 29 bis 31: es wanderte mit dem Ruck 18 cm von der Bissstelle weg an den Bauch)
func _folge(fx: Node3D, mit: Node3D, dauer_s: float, steht: Variant = null) -> void:
	var ab: Vector3 = fx.global_position - mit.global_position
	var t := 0.0
	while t < dauer_s:
		await get_tree().process_frame
		if not is_instance_valid(fx) or not is_instance_valid(mit):
			return
		t += get_process_delta_time()
		if steht != null and is_instance_valid(steht) and bool(steht.get("_biss_halt")):
			ab = fx.global_position - mit.global_position
			continue
		fx.global_position = mit.global_position + ab


func _blut_bei_kontakt(actor: Variant, target: Variant, lands_ms: int, blut: Callable, sonst := Callable()) -> void:
	var kontakt_m := float(Figur.sturz_regel.get("blut_kontakt_m", 0.05))
	var ende := float(lands_ms) + float(Figur.sturz_regel.get("blut_nachlauf_ms", 0.0))
	var t := 0.0
	var beruehrt := false
	while t <= ende:
		await get_tree().process_frame
		t += get_process_delta_time() * 1000.0
		if not figures.has(actor) or not figures.has(target):
			return
		if not beruehrt and figures[actor].schnauze_luecke(figures[target]) <= kontakt_m:
			beruehrt = true
		if beruehrt and t >= float(lands_ms):
			blut.call()
			return
	if sonst.is_valid():
		sonst.call()


## K1-093 (Chef 31.12., 11:14 „Wenn er sich auf mich zubewegt, dann kann er den letzten Satz springen“): spielt den Weg [w] von [id]; hat
## er „Anspringen“ angesagt und folgt auf den Weg gleich sein Schlag, endet der Weg im Bild um den letzten Satz früher (figur.gd satz_ziel)
func _weg_spielen(id: String, w: Array, e: Dictionary) -> void:
	var fig: Variant = figures[id]
	var z := _springt_auf(id, e) if fig.fighter.monster != null and Mars.wolfig(fig.fighter.monster) and (fig.pouncing or fig.sprung_bereit) else ""
	fig.satz_ziel = figures.get(z)
	fig.ebene_spielen(w, null)
	fig.satz_ziel = null


## wen [id] mit der Meldung [e] oder der nächsten, die ihn angeht, angreift; leer, wenn vorher etwas anderes geschieht (Gegenschlag)
func _springt_auf(id: String, e: Dictionary) -> String:
	if str(e.get("cue")) == "KERBE_GEGENSCHLAG":
		return ""
	if e.get("actor") == id and e.get("target") != null and (e.get("roll") != null or str(e.get("cue")) == "FOE_STRIKES"):
		return String(e.target)
	var z := ""
	beats_lock.lock()
	for b: Dictionary in beats:
		if b.has("ring"):
			z = String(b.ring)
			break
		if not b.has("say"):
			continue
		var s: Dictionary = b.say
		if s.get("actor") == id and s.get("target") != null and (s.get("roll") != null or str(s.get("cue")) == "FOE_STRIKES"):
			z = String(s.target)
			break
		if s.get("target") == id or s.get("roll") != null or str(s.get("cue")) == "KERBE_GEGENSCHLAG":
			break
	beats_lock.unlock()
	return z


func _kommt(cue: String, target: String, actor_id := "") -> bool:
	var ja: bool = false
	beats_lock.lock()
	for b: Dictionary in beats:
		if b.has("say") and b.say.get("cue") == cue and b.say.get("target") == target and (actor_id == "" or String(b.say.get("actor", "")) == actor_id):
			ja = true
			break
	beats_lock.unlock()
	return ja


func _vorweg(cue: String, target: String, actor_id := "") -> void:
	beats_lock.lock()
	for b in beats:
		if b.has("say") and b.say.get("cue") == cue and b.say.get("target") == target and (actor_id == "" or String(b.say.get("actor", "")) == actor_id) and not b.say.get("vorweg", false):
			b.say["vorweg"] = true
			ui.log_line(b.say.text)
			break
	beats_lock.unlock()


## 438 (Prüfer Film r2: 18 von 48 s ohne Bewegung): eine Meldung, deren Zeile schon vorweg stand und zu der nichts mehr geschieht,
## hält den Kampf nicht noch einmal SAY_MS auf
func _nur_nachtrag(e: Dictionary) -> bool:
	return e.get("vorweg", false) and e.cue in ["POUNCED", "FOE_FALLS"]


## 348.7: warmes Licht am Ziel eines Feuerzaubers, ab seiner Ankunft, flackernd verlöschend
func fire_light(id: String, after_ms: float, ms: float, big: bool) -> void:
	var fig = figures.get(id)
	if fig == null:
		return
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.62, 0.3)
	l.omni_range = 4.0 if big else 2.5
	l.light_energy = 0.0
	add_child(l)
	l.position = fig.position + Vector3(0, 0.7, 0)
	var tw := create_tween()
	tw.tween_interval(after_ms / 1000.0)
	tw.tween_property(l, "light_energy", 3.0 if big else 2.0, 0.05)
	tw.tween_property(l, "light_energy", 0.0, ms / 1000.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.tween_callback(l.queue_free)


## Daneben: ein Angriff, der nicht trifft, oder ein Rettungswurf, der alles abwehrt (roll[4] heißt beim Angriff „trifft“,
## beim Rettungswurf „gerettet“; bisher galt eine gerettete Heilige Flamme als Treffer ohne Ausweichen)
## 438a: Ausgang des Fehlschlags von [actor] nach Regel und Ebene (figur.gd ebene_wehr[2]): Schild, Waffe, Ausweichen; "" ohne Angabe
## (7) Teil A: die Meldung nennt den Ausgang „Deckung im Weg“ (mars.gd _say „fehl“: Deckung, dazu „deckung“ mit Punkt und Höhe)
func _an_deckung(e: Dictionary) -> bool:
	return e.get("fehl") != null and String(e.get("fehl")) == "Deckung" and e.get("deckung") is Dictionary


## der Punkt im Raum, an dem der Angriff die Deckung trifft (zwei Drittel ihrer Höhe); Vector3.INF ohne Deckung
func _deckung_welt(e: Dictionary) -> Vector3:
	if not _an_deckung(e):
		return Vector3.INF
	var d: Dictionary = e["deckung"]
	return ebene_welt(d["p"]) + Vector3.UP * float(d.get("hoehe", 1.0)) * 0.66


## (10) 2b: das Ziel pariert mit der Waffe oder, als Gegner mit Schild (Chef 17.12., 11:38), blockt mit dem Schild (figur.gd pariert)
func _pariert_art(actor: Variant, ziel: Variant) -> bool:
	var fa := _fehl_art(actor)
	return fa == "Waffe" or (fa == "Schild" and figures.has(ziel) and figures[ziel].fighter.monster != null)


func _fehl_art(actor: Variant) -> String:
	if actor == null or not figures.has(actor):
		return ""
	var w: Array = figures[actor].ebene_wehr
	# Quakenbrück (10): Fernangriffe gehen nicht durch _ebene_angriff (ebene_wehr leer); dann gilt die Meldung der Regel („fehl“)
	return String(w[2]) if w.size() >= 3 else String(figures[actor].fehl_art)


## Quakenbrück (10) (Fund Offenbach 17.12.: Feuerbolzen und Pfeil schlugen neben dem Helden in den Boden, während er mit dem Schild
## abwehrte): der Knoten, an dem ein Fernangriff endet, den das Ziel nach der Regel mit Schild oder Waffe abwehrt; dieselben
## Bedingungen wie die Abwehr im Bild (_play_say und _fx_szene2: Schild, dann Parade); null, wenn es ausweicht oder getroffen wird
func _fern_abwehr(e: Dictionary, actor: Variant, target: Variant) -> Node3D:
	if target == null or not figures.has(target) or not _missed(e) or e.cue == "EVADED" or e.cue == "DUCKED" or _an_deckung(e):
		return null
	var tf: Figur = figures[target]
	if tf.model == null:
		return null
	var nm := ""
	if tf.blockt() and _fehl_art(actor) != "Ausweichen":
		nm = "Schild"
	elif _pariert_art(actor, target) and not tf.parade_liste(Vector3.INF).is_empty():
		nm = "Schild" if _fehl_art(actor) == "Schild" else "Waffe"
	var n := tf.model.find_child(nm, true, false) as Node3D if nm != "" else null
	return n if n != null and n.is_visible_in_tree() else null


func _missed(e: Dictionary) -> bool:
	if e.roll == null:
		return false
	if e.roll[0] == "SAVE":
		return e.roll[4] and e.damage == 0
	return not e.roll[4]


## 623.2 (623.8 A Szene 2 Wolfskampf; werte.json fx, TrefferFx): Klingenspur beim Hieb, Blut und kritischer Treffer am Getroffenen,
## Parade am Schild, Luftzug beim Ausweichen, Staub beim Aufprall des Sprungs; alles zum Aufschlag [lands]. Ohne Paket oder unter
## Grafikstufe Mittel nichts (TrefferFx.aktiv)
const FX_SPUR_VOR_MS := 320     # die Klingenspur zeichnet so lange vor dem Aufschlag (der Schwung) …
const FX_SPUR_NACH_MS := 90     # … und so lange danach
const FX_LUFTZUG_MS := 450

func _fx_szene2(e: Dictionary, actor: Variant, target: Variant, by: Variant, tg: Variant, across: bool, lands: int, lunge_ms: int, fx: Variant, akt_kontakt := false, wm_einstich: Array = []) -> void:
	if not TrefferFx.aktiv() or actor == null or target == null or not across or not figures.has(actor) or not figures.has(target):
		return
	var af: Variant = figures[actor]
	var tf: Variant = figures[target]
	var gruppe := fx_waffengruppe(by)
	if lunge_ms > 0 and fx == null and af.model != null:
		var name := TrefferFx.fuer_monster(String(by.monster.id), "hieb") if by.monster != null else TrefferFx.fuer_waffe(gruppe, "hieb", String(by.weapon().id) if by.weapon() != null else "")
		# Ignaz 16.12. (Chef 06:44 „Goldspur nur für epische und göttliche Waffen“): fx.spur_selten nennt die Spur je Seltenheit der Waffe
		if by.monster == null and name != "":
			name = String((TrefferFx.tabelle().get("spur_selten", {}) as Dictionary).get(String(by.b.get("seltenheit", "COMMON")), name))
		var w := af.model.find_child("Waffe", true, false) as Node3D
		if name != "" and w != null and w.visible:
			var kl := TrefferFx.klinge(w)
			if kl.size() == 2:
				# Band zur Kamera hinter der Spitze (R3 steel_slash als Band): als Klinge (Fläche zwischen Griff und Spitze) lag die
				# Spur bei Stich und Hieb von oben oft auf der Kante zur Kamera, nur ein Strich war zu sehen (Probebild 17.11.)
				var spitze := Node3D.new()
				spitze.name = "Spitze623"
				spitze.position = (kl[0] as Vector3).lerp(kl[1], 0.85)
				w.add_child(spitze)
				var ab_s := maxi(0, lands - FX_SPUR_VOR_MS) / 1000.0
				var dauer_s := (FX_SPUR_VOR_MS + FX_SPUR_NACH_MS) / 1000.0
				af.klingenspur = TrefferFx.spur(name, self, spitze, ab_s, dauer_s)
				if af.klingenspur == null:
					spitze.queue_free()
				else:
					get_tree().create_timer(ab_s + dauer_s + 0.2).timeout.connect(func() -> void: if is_instance_valid(spitze): spitze.queue_free())
	var richt: Vector3 = (tf.position - af.position) * Vector3(1, 0, 1)
	richt = richt.normalized() if richt.length() > 0.01 else Vector3.FORWARD
	var hoehe: float = tf.head().y - tf.position.y
	var sprung: bool = lunge_ms > 0 and af.letzter_sprung and by.monster != null
	var wann := lands / 1000.0
	if sprung:
		var staub := TrefferFx.fuer_monster(String(by.monster.id), "sprung")
		var boden: Vector3 = tf.position - richt * ui._girth(tf)
		get_tree().create_timer(wann).timeout.connect(func() -> void: TrefferFx.zeige(staub, self, boden, af.head().y - af.position.y))
	if e.damage > 0:
		var brust: Vector3 = tf.position + Vector3.UP * hoehe * 0.55 - richt * ui._girth(tf) * 0.6
		if fliegt(tf):     # (7) Teil A: der Flieger fliegt höher als die geschätzte Brust, über einem Hindernis noch mehr (kampf_ui _aim_point)
			brust = ui._aim_point(tf, richt)
		var namen := []
		if e.wound and blood_level() > 0 and not _ist_biss(actor, target, lunge_ms, fx):     # 438a: beim Biss erst bei Kontakt (_fx_biss)
			namen.append(TrefferFx.fuer_anlass("treffer"))
		if _crit(e):
			namen.append(TrefferFx.fuer_anlass("kritisch"))
		if bool(e.get("hinterhalt", false)):     # Ignaz 16.12.: Stich aus dem Hinterhalt (Schleicher), Chef 06:44
			namen.append(TrefferFx.fuer_anlass("hinterhalt"))
		if bool(e.get("streif", false)) and not _ist_biss(actor, target, lunge_ms, fx):     # 438a Streifer: die Rüstung schluckt die volle Hälfte, Funken zum Blut (beim Biss bei Kontakt, _fx_biss)
			namen.append(TrefferFx.fuer_anlass("streifer"))
			if OS.get_environment("SCHAU_FEHL") != "":
				print("STREIFER %s -> %s: %d Schaden" % [actor, target, e.damage])
		if by.monster == null and fx == null:
			namen.append(TrefferFx.fuer_waffe(gruppe, "treffer"))
		# Auftrag 34 (Chef 24.12.: „sollte das Blut halt da kommen, wo man getroffen wird“): trifft eine Waffe im Bild, sitzt der Effekt an
		# der Stelle, an der die Klinge den Körper berührt, und kommt in dem Bild (figur.gd blut_rufen); die Brust nur als Rückfall.
		# Berührt nach der ersten eine zweite Waffe (Nebenhand, dann Hauptwaffe), dort noch einmal nur das Blut
		var blut_name := TrefferFx.fuer_anlass("treffer")
		var mal := [0]
		var fx_cb: Callable = func(stelle := Vector3.INF) -> void:
			var ort: Vector3 = brust
			if stelle != Vector3.INF:
				ort = to_local(stelle)
			elif not wm_einstich.is_empty() and wm_einstich[0] != Vector3.INF:
				ort = wm_einstich[0]
			for n: String in namen:
				if mal[0] == 0 or n == blut_name:
					var fx_n: Variant = TrefferFx.zeige(n, self, ort, hoehe, richt)
					if not wm_einstich.is_empty() and fx_n is Node3D:
						wm_einstich.append(fx_n)     # für einstich_nach
						if fx == "ARROW" and n == blut_name:
							_tropfen_mit(fx_n)
			mal[0] += 1
		if lunge_ms > 0 and fx == null and not _ist_biss(actor, target, lunge_ms, fx) and af.blut_rufen(fx_cb, tf):
			pass
		elif akt_kontakt:
			af.kontakt_rufen(fx_cb)
		else:
			get_tree().create_timer(wann).timeout.connect(fx_cb)
	elif bool(e.get("ruestung", false)):     # (10) Rüstung fängt ab (Regel 22, Chef 15.12., 13:51): nur Funken an der Rüstung, kein Blut
		var brust2: Vector3 = ui._aim_point(tf, richt) if fliegt(tf) else tf.position + Vector3.UP * hoehe * 0.55 - richt * ui._girth(tf) * 0.6
		var funken := TrefferFx.fuer_anlass("streifer")
		get_tree().create_timer(wann).timeout.connect(func() -> void: TrefferFx.zeige(funken, self, brust2, hoehe, richt))
		if OS.get_environment("SCHAU_FEHL") != "":
			print("RUESTUNG %s -> %s: ganz abgefangen" % [actor, target])
	elif _missed(e) and _an_deckung(e):
		if fx != "ARROW" and fx != "THROWING_KNIFE":     # (7) Teil A: der Pfeil / das Wurfmesser steckt in der Deckung; jeder andere Angriff schlägt dort Funken
			var dp := _deckung_welt(e)
			get_tree().create_timer(wann).timeout.connect(func() -> void: TrefferFx.zeige(TrefferFx.fuer_anlass("parade"), self, dp, 1.8, -richt))
	elif _missed(e) and tf.blockt() and e.cue != "EVADED" and _fehl_art(actor) != "Ausweichen":
		if fx != "THROWING_KNIFE":     # Wurfmesser zeigt eigene kleine matte Funken in wurfmesser_fx.gd (kein gelber Parade-Blitz)
			var schild := tf.model.find_child("Schild", true, false) as Node3D if tf.model != null else null
			var at: Vector3 = to_local(schild.global_position) if schild != null and schild.visible else tf.position + Vector3.UP * hoehe * 0.55 - richt * ui._girth(tf)
			at -= richt * 0.1     # vor dem Schild, auf der Seite des Angreifers
			get_tree().create_timer(wann).timeout.connect(func() -> void: TrefferFx.zeige(TrefferFx.fuer_anlass("parade"), self, at, 1.8, -richt))
	elif _missed(e) and e.cue != "EVADED" and _pariert_art(actor, target) and not tf.parade_liste(Vector3.INF).is_empty():
		if fx != "THROWING_KNIFE":     # Wurfmesser zeigt eigene kleine matte Funken in wurfmesser_fx.gd (kein gelber Parade-Blitz)
			# (10) Parade: Funken an der Waffe des Ziels (wie am Schild)
			var wf := tf.model.find_child("Schild" if _fehl_art(actor) == "Schild" else "Waffe", true, false) as Node3D if tf.model != null else null
			var at2: Vector3 = to_local(wf.global_position) if wf != null and wf.visible else tf.position + Vector3.UP * hoehe * 0.6 - richt * ui._girth(tf)
			at2 -= richt * 0.1
			var anlass := "parade" if _fehl_art(actor) == "Schild" else "parade_waffe"     # (10) 2b: Gegner mit Schild wie der Held mit Schild
			get_tree().create_timer(wann).timeout.connect(func() -> void: TrefferFx.zeige(TrefferFx.fuer_anlass(anlass), self, at2, 1.8, -richt))
	elif _missed(e):
		var ab: int = maxi(0, lands - AUSWEICH_VOR_MS) if (lunge_ms > 0 and fx == null) or fx == "THROWING_KNIFE" else lands
		var halter := Node3D.new()
		halter.name = "Luftzug"
		halter.position = Vector3.UP * hoehe * 0.5
		tf.add_child(halter)
		if TrefferFx.spur(TrefferFx.fuer_anlass("ausweichen"), self, halter, ab / 1000.0, FX_LUFTZUG_MS / 1000.0) == null:
			halter.queue_free()
		else:
			get_tree().create_timer(ab / 1000.0 + FX_LUFTZUG_MS / 1000.0 + 1.6).timeout.connect(func() -> void: if is_instance_valid(halter): halter.queue_free())


## K1-045: der Einstich eines Pfeils (wm_einstich: Ort, danach die Effekte) liegt jetzt bei [welt]; Blut und Treffereffekt gehen mit,
## ob sie schon da sind oder erst kommen
func einstich_nach(einstich: Array, welt: Vector3) -> void:
	var alt: Vector3 = einstich[0]
	var neu := to_local(welt)
	einstich[0] = neu
	if ui.bleeding.get("ort", Vector3.INF) == alt:
		ui.bleeding["ort"] = neu
	for n: Variant in einstich.slice(1):
		if is_instance_valid(n):
			n.position += neu - alt


## K1-045: die Tropfen von [fx] gehen mit ihm, wenn er versetzt wird (sonst blieben sie in der Luft stehen, wo sie austraten); Tempo,
## Fall und Größe bleiben wie in Weltlage
static func _tropfen_mit(fx: Node3D) -> void:
	for p: GPUParticles3D in fx.find_children("*", "GPUParticles3D", true, false):
		var m := p.process_material as ParticleProcessMaterial
		if m == null or p.local_coords:
			continue
		m = m.duplicate() as ParticleProcessMaterial
		var b := p.global_basis
		m.gravity = b.inverse() * m.gravity
		m.scale_min /= b.get_scale().y
		m.scale_max /= b.get_scale().y
		p.process_material = m
		p.local_coords = true


## 623.2: Waffengruppe des BRS (werte.json „waffen“) der Waffe in der Hand; "" bei Gegnern
func fx_waffengruppe(f: Variant) -> String:
	if f == null or f.hero == null:
		return ""
	var w: Variant = f.weapon()
	if w == null or String(w.id) == "":
		return "Faustkampf"
	return String(preload("res://regeln/brs_held.gd").WAFFE_GRUPPE.get(String(w.id), "Bogen" if bool(w.ranged) else "Einhänder"))


## Kritisch nur bei einem Angriff mit der 20 (eine 20 beim Rettungswurf zählte bisher auch)
func _crit(e: Dictionary) -> bool:
	return Mars.ist_krit(e.roll)     # 478: auch nach dem BRS


## Welcher Effekt zu einer Meldung gehört (BattleFx.kt FLYING, Battle.kt weaponFx): der Zauber, der gerade wirkt, auf sein Ziel;
## ein Schuss mit einer Fernwaffe als Pfeil; sonst keiner (Hieb und Biss zeigen Zittern und Blut)
func _fx_of(e: Dictionary, by, tg, across: bool):
	if by == null or tg == null:
		return null
	if e.spell != null and (across or e.spell in ["HEAL", "BLESS"]):
		return e.spell
	if across and e.roll != null and Mars.hat_merkmal(by.monster, "netz"):
		var fs = figures.get(String(by.id))     # 494: nur der Netzwurf fliegt (Figur.strike), sonst beißt sie
		return "WEB" if fs != null and fs.netz_los_ms >= 0 else null
	# 601 (Chef 05.11., Build 266: „Bei Fehlschuss mit Bogen ist gar kein Pfeil zu sehen“): duckt sich das Ziel (MSG130_DUCKS, ohne
	# Wurf), schoss der Späher (Figur.strike) ohne Pfeil; jetzt fliegt er daneben wie alt (BattleFx, DUCKED als Fehlschuss)
	if across and (e.roll != null or e.cue == "DUCKED") and by.ranged():
		var bw: Variant = by.weapon()
		if bw != null and bw is Dictionary and bw.has("wuerfe"):
			return "THROWING_KNIFE"
		return "ARROW"
	# Offenbach (10) C (Sokrates 17.12., 21:06): der Schamane greift in den Regeln aus der Ferne an (kerbe.gd); im Bild fliegt sein
	# Zauber (regeln/zauber_gegner.json)
	if across and e.roll != null and figures.has(String(by.id)) and figures[String(by.id)].fern_zauber() != "":
		return figures[String(by.id)].fern_zauber()
	return null


## Wurfmesser-3D-Flug (wurfmesser_fx.gd): startet im Loslass-Augenblick (wurf_los_ms) aus der rechten Faust.
func _start_wurfmesser_fx(actor: String, target: String, e: Dictionary, delay_ms: float, deckung_p: Vector3, abwehr_node: Node3D, wm_einstich: Array = []) -> void:
	if not figures.has(actor) or not figures.has(target):
		return
	var af: Variant = figures[actor]
	var tf: Variant = figures[target]
	var modell_id: String = af.wurfmesser_modell_id() if af.has_method("wurfmesser_modell_id") else "throwing_knife"
	var missed: bool = _missed(e) or e.cue == "DUCKED"
	var art := "treffer"
	if missed:
		if deckung_p != Vector3.INF:
			art = "deckung"
		elif abwehr_node != null:
			art = "abwehr"
		else:
			art = "fehl"
	var seite_sign := 1.0 if int(fx_zahl.get("THROWING_KNIFE", 0)) % 2 == 0 else -1.0
	var spawne := func() -> void:
		if not is_instance_valid(self) or not is_instance_valid(af) or not is_instance_valid(tf):
			return
		var hw: Variant = af.hand_welt("hand_r")
		var start_p: Vector3 = to_local(hw) if hw != null else af.position + Vector3.UP * 1.45
		var ziel_p: Vector3 = WurfmesserFx.berechne_ziel(self, start_p, tf, art, deckung_p, abwehr_node)
		if art == "treffer" and not wm_einstich.is_empty():
			wm_einstich[0] = ziel_p
		var fx_node := WurfmesserFx.new()
		fx_node.name = "WurfmesserFx"
		add_child(fx_node)
		fx_node.starten(start_p, ziel_p, modell_id, art, tf if (art == "treffer" or art == "abwehr") else null, seite_sign, abwehr_node)
	if delay_ms > 0.0:
		get_tree().create_timer(delay_ms / 1000.0).timeout.connect(spawne)
	else:
		spawne.call()


func _play_ring(target_id: String, intent: Dictionary) -> void:
	ring_for = target_id
	ring_faktor = float(intent.get("ring_faktor", 1.0))
	ring_start = _ring_uhr()
	ring_open = true
	if ui != null:
		ui.roll_shown = null
	ui.ring_open(target_id, intent)
	var klang = get_node_or_null("/root/Klang")
	if klang != null:
		klang.effekt("swing_heavy", 0.6)     # 939 (alt SkirmishScreen 713): schwerer Schwung, wenn der Ring aufgeht
	while ring_open:
		await get_tree().process_frame
	await get_tree().create_timer(0.3).timeout
	ui.ring_close()


func _refused() -> void:
	if on_end.is_valid():
		on_end.call("NONE")
	queue_free()


var zuege := 0     # 709: fertige Züge (kampf_ui.panel_passt)
func _done() -> void:
	shown.queue = mars.queue()
	busy = false
	if ui != null:
		ui.roll_shown = null
	if not fokus.is_empty():
		kamera_faehrt = true     # Charlotte 15.12. (rand_2071: ein Bild stand die Linse noch nah, der Merker schon auf „steht“)
	# Fokus-Glättung (aus Ruhe 2 M7): Fokus kurz halten (leer_halte_s), damit sofort anschließende Züge kein Jo-Jo erzeugen
	_fokus_einzel_ziel = []
	_fokus_einzel_rest = 0.0
	var fg_done: Dictionary = ruhe_daten().get("fokus_glaettung", {})
	var halte_s: float = float(fg_done.get("leer_halte_s", 0.0)) * maxf(Engine.time_scale, 1.0)
	if not fokus.is_empty() and halte_s > 0.0 and mars.outcome == "ONGOING":
		_fokus_leer_rest = halte_s
	else:
		_fokus_leer_rest = 0.0
		fokus = []     # Kampfkamera: der Spieler ist dran, die Kamera fährt weit (Überblick)
	if worker and worker.is_started():
		worker.wait_to_finish()     # 2147: „done“ kommt als Letztes aus dem Hintergrund, der Zug ist gerechnet
	zuege += 1
	if mars.ebene != null:
		mars.ebene.set("eilt", false)
	if end_asked != null and mars.outcome == "ONGOING":
		test_end(bool(end_asked))
		return
	end_asked = null     # 545: schon vorher entschieden (Held fiel im übersprungenen Rest)
	if mars.outcome == "WON" and reward.is_empty():
		# 399.2: Ausrüstung als Beute (Loot.drops) würfelt die Welt, die Held und Tasche kennt (progress „beute“, aufruf.gd)
		var beute: Callable = progress.get("beute", Callable())
		# 870.5: Heldenstufe nach BRS (progress „stand“, Brs.neuer_stand) und Gebiet für den Erfahrungstopf (progress „gebiet“)
		reward = Lohn.reward(mars, progress.get("stand", {}), mars.dice, String(progress.get("gebiet", "")),
			beute.call(mars) if beute.is_valid() else [], ohne_folgen)     # 644a A, 633: die Welt liest Stufe und Boss der besiegten Gegner
		reward["stufe"] = _stufen_zeilen()
		_abnutzung_zeilen()
		_sieg_klang()
	if mars.outcome == "ONGOING" and mars.pilot_next():
		go_on()
	ui.refresh()
	ui.panel_passt.call_deferred()     # 709: was während des Zugs an der Höhe des Kastens geschah


## K1-088: Nummern der Lohnzeilen, die einen Stufenaufstieg melden (lohn.gd LEVEL_UP); kampf_ui.gd _ende_833 hebt sie hervor
func _stufen_zeilen() -> Array:
	var zeilen: Array = reward.get("lines", [])
	var nr: Array = []
	for i in int(reward.get("levels", 0)):
		var z := zeilen.find(Lohn._f(Lohn.LEVEL_UP, mars.lang, [mars.all[0].name(mars.lang), int(reward.level) - i]))
		if z >= 0:     # im Probekampf mit dem Testhelden stehen sie nicht da (1096)
			nr.append(z)
	return nr


## 3.5 Ausrüstung (Chef 07.12. über Sokrates): was dieser Kampf an Abnutzung bringt, je eine eigene Zeile unter der Beute; Abnutzung
## (regeln/abnutzung.gd) kommt mit dem Zweig Ausrüstung, bis dahin nichts; der Held nach BRS ist spiel.gd „werte“
func _abnutzung_zeilen() -> void:
	if not ResourceLoader.exists("res://regeln/abnutzung.gd") or not is_inside_tree():
		return
	var sc := get_tree().current_scene
	var hw: Variant = sc.get("werte") if sc != null else null
	if hw == null:
		return
	if not reward.has("lines"):
		reward["lines"] = []
	for z: Variant in load("res://regeln/abnutzung.gd").sieg_zeilen(hw):
		reward["lines"].append(Sprache.t(z))


## 939 (alt BattleScreen 523, 587): zum Lohn epische Beute (ab EPIC), sonst Beute, sonst Münzen; ein Stufenaufstieg danach wie
## alt beim Weiterblättern zum Feld mit der Stufe (hier alles in einem Fenster, darum kurz nach dem Lohn)
const STUFE_KLANG_MS := 1400
func _sieg_klang() -> void:
	var klang = get_node_or_null("/root/Klang")
	if klang == null or reward.is_empty():
		return
	var episch: bool = (reward.get("gear", []) as Array).any(func(g): return Beute.SELTENHEIT.find(String(g.get("rarity", "COMMON"))) >= Beute.SELTENHEIT.find("EPIC"))
	var beute: bool = not (reward.get("items", []) as Array).is_empty() or not (reward.get("gear", []) as Array).is_empty()
	klang.effekt("loot_epic" if episch else ("loot" if beute else "coins"))
	if int(reward.get("levels", 0)) > 0:
		get_tree().create_timer(STUFE_KLANG_MS / 1000.0, true, false, true).timeout.connect(func(): if is_instance_valid(klang): klang.effekt("level_up"))


## 939 (alt SkirmishScreen 548, „256: wolves now and then howl as they appear“): Wölfe heulen beim Erscheinen, halb so oft
func _geheul_beim_erscheinen() -> void:
	var klang = get_node_or_null("/root/Klang")
	if klang == null or not mars.all.any(func(f): return f.side == "FOES" and f.monster != null and String(f.monster.get("id", "")) in [Mars.WOLF, Mars.DIRE_WOLF]):
		return
	if randf() < 0.5:
		klang.effekt("howl")


## Gedächtnis je Held (Chef 10.12., 12:42, Punkt 2; wie die Chronik als Flaggen im Spielstand, ein Held je Spielstand):
## „gesehen:<art>“ ab dem ersten Kampf gegen die Art, „besiegt:<art>“ nach einem gewonnenen Kampf, und je gewonnenem Kampf, in dem
## eine Schwäche oder Stärke wirkte (Mars.schwaeche_gesagt), „gelernt:<art>|<schadensart>#<n>“, n = 1, 2, … (Chef 10.12., 13:23: „ich
## habe etwas versucht und es war effektiv und ich habe den Kampf gewonnen“). Wie viele Siege es braucht, sagt der Verstand (Mars.wissen).
const MERK_GESEHEN := "gesehen:"
const MERK_BESIEGT := "besiegt:"
const MERK_GELERNT := "gelernt:"
var _gemerkt := false

func _gegnerarten() -> Array:
	var l := []
	for f in mars.all:
		var art := Mars.art_of(f.monster)
		if f.side == "FOES" and art != "" and not art in l:
			l.append(art)
	return l

func _merke_begegnung() -> void:
	for art in _gegnerarten():
		flaggen[MERK_GESEHEN + art] = true

func _merke_wissen() -> void:
	if mars == null or _gemerkt:
		return
	_gemerkt = true
	_merke_begegnung()     # auch wer erst im Kampf dazukam (Grak ruft Hilfe)
	if mars.outcome != "WON":
		return
	for art in _gegnerarten():
		flaggen[MERK_BESIEGT + art] = true
	for k in mars.schwaeche_gesagt:
		if String(k).begins_with("gegen|"):     # Gegenwirkung (Blutflügler), keine Schwäche der Art
			continue
		var n := 1
		while flaggen.has(MERK_GELERNT + String(k) + "#" + str(n)):
			n += 1
		flaggen[MERK_GELERNT + String(k) + "#" + str(n)] = true


func again() -> void:
	_merke_wissen()
	var fn := again_fn
	queue_free()
	if fn.is_valid():
		fn.call()


func finish() -> void:
	if mars == null:
		return
	_merke_wissen()
	if on_end.is_valid():
		on_end.call(mars.outcome)
	queue_free()


## 399.2: wie viel Blut (Menü System „Blut“: Aus, Dezent, Deutlich; MarsLayout bloodLevel)
func blood_level() -> int:
	return Bedienung.blut_stufe()

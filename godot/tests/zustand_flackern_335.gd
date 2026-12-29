# Altes Aufflackern je Runde (Chef 29.12., Testbuild 335: „als ich vergiftet wurde, sind noch diese ganz alten Giftblasen“):
# hat ein Zustand einen eigenen Effekt (WirkungsVfx.hat), malt kampf_ui.gd beim Schaden der Runde kein altes Aufflackern
# (zustandsbild.gd flare: Giftringe, Glutquadrate, Bluttropfen) mehr darüber. Der Schaden kommt aus der Regel selbst (mars.gd
# _tick); die Meldung trägt weiter Zahl, Leben und Klang, der neue Effekt hängt weiter an der Figur, auch bei Blutstufe „Aus“
# erscheint nichts Altes. Ein Zustand ohne eigenen Effekt flackert weiter auf.
# Aufruf: im Ordner godot --headless --fixed-fps 30 -s res://tests/zustand_flackern_335.gd (braucht daten/ und kampf/daten/ wie im Bau)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Zustandsbild = preload("res://kampf/zustandsbild.gd")
const RUHE_BILDER := 1800

var fehler := 0
var kf: Variant = null


func _initialize() -> void:
	_lauf.call_deferred()


func _ok(b: bool, was: String) -> void:
	if not b:
		fehler += 1
	print(("gut    " if b else "FEHLER ") + was)


func _ruhe() -> bool:
	var n := 0
	while (kf.verhuellt or kf.busy or kf.playing or not kf.beats.is_empty()) and n < RUHE_BILDER:
		await process_frame
		n += 1
	return n < RUHE_BILDER


## Eine Schadensrunde des Zustands [st] am Helden: der Kampfort spielt die Meldung der Regel selbst ab wie im Spiel; mit [alt]
## danach dieselbe Meldung noch einmal ohne die Kennung des Zustands (nur über den Text erkannt), beobachtet wird dann diese
func _runde(st: String, alt := false) -> Dictionary:
	var h: Mars.Fighter = kf.mars.by_id("hero")
	h.hp = h.max_hp
	h.status = {st: 3}
	kf.shown["status"] = kf.mars._statuses()
	await process_frame
	var vor: int = h.hp
	kf.mars._log.clear()
	kf.mars._tick(h)
	var e: Dictionary = {}
	for x: Dictionary in kf.mars._log:
		if String(x.get("status_id", "")) == st and String(x.get("status_art", "")) == "tick":
			e = x.duplicate()
	kf.mars._log.clear()
	if alt:
		await _ruhe()
		e.erase("status_id")
		e.erase("status_art")
		kf.shown = e
	var flackert := 0
	var ecken := 0
	var bis: float = kf.clock_ms + Zustandsbild.FLARE_MS * 2.0
	while kf.clock_ms < bis or kf.playing or not kf.beats.is_empty():
		await process_frame
		flackert = maxi(flackert, kf.ui.flares.size())
		if kf.ui.tafel != null:
			ecken = maxi(ecken, int(kf.ui.tafel.verts))
	return {"e": e, "weniger": vor - h.hp, "flackert": flackert, "ecken": ecken, "effekt": kf.ui._paket_fx.has("hero|" + st)}


## Die letzte Runde: mars.gd _tick nimmt den Zustand weg, bevor es den Schaden meldet; der eigene Effekt verblasst also gerade
## beim letzten Schaden. Er muss mit der Meldung noch zu sehen sein und so lange nachklingen, wie das alte Aufflackern dauerte
## (Zustandsbild.FLARE_MS), und danach verschwinden
func _letzte_runde(st: String, stufe: int) -> void:
	var wo := "%s, Blut %d, letzte Runde" % [st, stufe]
	var h: Mars.Fighter = kf.mars.by_id("hero")
	h.hp = h.max_hp
	h.status = {st: 1}
	kf.shown["status"] = kf.mars._statuses()
	var regel: Dictionary = WirkungsVfx.zustand_regel(st)
	var bis: float = kf.clock_ms + float(regel["fade_in_s"]) * 2000.0
	while kf.clock_ms < bis:
		await process_frame
	var fx: Variant = kf.ui._paket_fx.get("hero|" + st)
	if st == "BLEED" and stufe <= 0:
		_ok(fx == null, "%s: kein Effekt" % wo)
	else:
		_ok(fx is WirkungsVfx and is_equal_approx(fx.fade, 1.0), "%s: Effekt vor dem Schaden voll da" % wo)
	kf.mars._log.clear()
	kf.mars._tick(h)
	kf.mars._log.clear()
	_ok(not h.status.has(st), "%s: Zustand ist mit dem Schaden vorbei" % wo)
	var n := 0
	while String(kf.shown.get("status_art", "")) != "tick" and n < RUHE_BILDER:
		await process_frame
		n += 1
	await process_frame
	_ok(String(kf.shown.get("status_id", "")) == st, "%s: letzter Schaden gemeldet (%s)" % [wo, kf.shown.get("text", "")])
	if fx != null:
		var da: bool = is_instance_valid(fx)
		_ok(da and fx.is_visible_in_tree() and not fx.is_done(), "%s: Effekt beim Schaden zu sehen (Stärke %.2f)" % [wo, fx.fade if da else 0.0])
		bis = kf.clock_ms + Zustandsbild.FLARE_MS
		while kf.clock_ms < bis:
			await process_frame
		da = is_instance_valid(fx)
		_ok(da and not fx.is_done(), "%s: klingt nach dem Schaden aus (nach %d ms Stärke %.2f)" % [wo, int(Zustandsbild.FLARE_MS), fx.fade if da else 0.0])
	await _ruhe()
	bis = kf.clock_ms + float(regel["fade_out_s"]) * 1000.0
	while kf.clock_ms < bis:
		await process_frame
	_ok(not is_instance_valid(fx), "%s: danach ist der Effekt fort" % wo)
	_ok(kf.ui.flares.is_empty(), "%s: kein altes Aufflackern" % wo)


func _lauf() -> void:
	seed(7)
	var p := Probe.new()
	p.hero_cls = "FIGHTER"
	p.foe = "SPINNE"
	p.ohne_soeldner = true
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 4:
		await process_frame
	kf = p.fight
	_ok(await _ruhe(), "der Kampf wartet auf den Helden")
	var blut_vor: int = Bedienung.blut
	for stufe: int in [2, 0]:
		Bedienung.blut = stufe
		for st: String in Mars.ST_HURTS:
			_ok(WirkungsVfx.hat(st), "%s hat einen eigenen Effekt" % st)
			for alt: bool in [false, true]:
				var r: Dictionary = await _runde(st, alt)
				var wo := "%s, Blut %d%s" % [st, stufe, ", nur Text" if alt else ""]
				_ok(int(r.flackert) == 0, "%s: kein altes Aufflackern (%d)" % [wo, r.flackert])
				_ok(int(r.ecken) == 0, "%s: nichts Altes gemalt (%d Ecken)" % [wo, r.ecken])
				_ok(bool(r.effekt) == (st != "BLEED" or stufe > 0), "%s: neuer Effekt an der Figur %s" % [wo, r.effekt])
				var e: Dictionary = r.e
				var zahl := int(e.get("damage", 0))
				_ok(zahl > 0 and zahl == int(r.weniger) and int((e.hp as Dictionary)["hero"]) == kf.mars.by_id("hero").hp
						and str(zahl) in String(e.text), "%s: Schaden steht in der Meldung (%s)" % [wo, e.get("text", "")])
			await _letzte_runde(st, stufe)
	Bedienung.blut = blut_vor
	for st: String in Mars.ST_HURTS:
		_ok(String(WirkungsVfx.klang_regel(st).get("tick", "")) != "", "%s: Klang je Runde" % st)
	# ohne eigenen Effekt bleibt das Aufflackern der einzige Hinweis im Bild
	var alle: Dictionary = WirkungsVfx.regel()["zustaende"]
	var weg: Dictionary = alle["POISON"]
	alle.erase("POISON")
	var r2: Dictionary = await _runde("POISON")
	alle["POISON"] = weg
	_ok(int(r2.flackert) == 1, "Zustand ohne eigenen Effekt flackert auf (%d)" % r2.flackert)
	print("ZUSTANDFLACKERN %d Fehler" % fehler)
	quit(fehler)

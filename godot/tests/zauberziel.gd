extends SceneTree
# Zauber wählen, dann das Ziel antippen (Chef 31.12., 11:55 und 11:59: nach Funkenpfeil oder Arkanpfeil machte der Tipp auf die Spinne
# daraus den Waffenschlag, der Magier lief hin und schlug mit dem Stab). Echte Knöpfe und Tipps im Probekampf, Magier mit Söldner:
#  1. ein Gegner: Zauber wählen stellt die Vorschau auf ihn, ohne Mana zu nehmen; ein Tipp auf ihn zaubert, der Magier bleibt stehen.
#  2. mehrere Gegner: ein Tipp auf eine Figur bei offener Zielliste wählt sie; ein Tipp auf eine andere wechselt das Ziel und behält den
#     Zauber; erst der zweite Tipp auf dieselbe zaubert, auf genau diese.
#  3. ohne Zauber und nach „Abbrechen“ meint der Tipp auf den Gegner wie bisher die Waffe.
# Run: godot --headless --path godot --fixed-fps 30 -s res://tests/zauberziel.gd   -> „ZAUBERZIEL 0 Fehler“

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const FPS := 30.0

var kf: Variant
var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func ok(bed: bool, was: String) -> void:
	if not bed:
		fehler += 1
	print("%s %s" % ["gut" if bed else "FEHLER", was])


func _warte(k: int) -> void:
	for i in k:
		await process_frame


func _tipp(g: Variant) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.position = kf.ui.kerbe._mitte_mass(g)[0]
	ev.pressed = true
	kf.ui._scene_input(ev)
	await _warte(3)
	var ev2 := ev.duplicate()
	ev2.pressed = false
	kf.ui._scene_input(ev2)
	await _warte(3)


func _knopf(anfang: String) -> void:
	for b: Button in kf.ui.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.disabled and b.text.to_upper().begins_with(anfang.to_upper()):
			b.pressed.emit()
			await _warte(5)
			return
	ok(false, "Knopf „%s“ fehlt" % anfang)


func _kampf(gegner: String) -> Variant:
	var p: Variant = Probe.new()
	p.hero_cls = "WIZARD"
	p.merc_cls = "FIGHTER"
	p.foe = gegner
	root.add_child(p)
	await process_frame
	p._start(7)
	await _warte(4)
	kf = p.fight
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	kf.ui.lang = 0
	for i in 1200:
		await process_frame
		var f: Variant = kf.ui.kerbe.waehlender()
		if f != null and kf.beats.is_empty() and not kf.verhuellt:
			if f.id == "hero":
				break
			await _knopf("Zug beenden")
			await _knopf("Bestätigen")
	kf.ui.tip_schliessen()
	kf.ui.refresh()
	await _warte(20)
	return p


## was der Kampf bekommt, solange [tun] läuft: [Mana, das er nahm, Meter, die der Magier ging]
func _danach(f: Variant, mana: int, ort: Vector2) -> Array:
	await _warte(5)
	return [mana - f.sp, kf.mars.arena_punkte.get(f.id).distance_to(ort)]


func _ende(p: Variant) -> void:
	p.queue_free()
	await _warte(5)


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(540, 1170))
	root.size = Vector2i(540, 1170)
	OS.set_environment("PLATZ", "lichtung")
	for z: Array in [["Funkenpfeil", "Z_FUNKEN"], ["Arkanpfeil", "Z_ARKAN"]]:
		var p: Variant = await _kampf("SPINNE2")
		var vs: Variant = kf.ui.kerbe.vs
		var f: Variant = kf.ui.kerbe.waehlender()
		var g: Variant = kf.mars.gk.gegner()[0]
		var mana: int = f.sp
		var ort: Vector2 = kf.mars.arena_punkte.get(f.id)
		await _knopf("Können")
		await _knopf(z[0])
		ok(vs.marke == g.id and f.sp == mana, "1 %s gewählt: Ziel ist die Spinne, noch nichts bezahlt" % z[0])
		await _tipp(g)
		var d: Array = await _danach(f, mana, ort)
		ok(d[0] > 0 and d[1] < 0.01, "1 %s, Tipp auf die Spinne: Mana −%d, %.2f m gelaufen" % [z[0], d[0], d[1]])
		await _ende(p)
	for z: Array in [["Funkenpfeil", "Z_FUNKEN"], ["Arkanpfeil", "Z_ARKAN"]]:
		var p: Variant = await _kampf("WOLVES")
		var vs: Variant = kf.ui.kerbe.vs
		var f: Variant = kf.ui.kerbe.waehlender()
		var w: Array = kf.mars.gk.gegner().filter(func(x: Variant) -> bool: return x.standing() and kf.ui.kerbe._am_finger(kf.mars.gk.gegner(), kf.ui.kerbe._mitte_mass(x)[0]) == x)
		ok(w.size() >= 2, "2 mindestens zwei Wölfe einzeln zu treffen (%d)" % w.size())
		if w.size() < 2:
			await _ende(p)
			continue
		var mana: int = f.sp
		var ort: Vector2 = kf.mars.arena_punkte.get(f.id)
		await _tipp(w[0])
		ok(vs.marke == w[0].id and String(vs.plan.get("tun", "")) == "waffe", "3 ohne Zauber meint der Tipp die Waffe")
		await _knopf("Abbrechen")
		await _knopf("Können")
		await _knopf(z[0])
		ok(kf.ui.pick == "skill_at", "2 %s mit mehreren Gegnern: das Spiel fragt nach dem Ziel" % z[0])
		await _tipp(w[0])
		ok(vs.zielt() and vs.marke == w[0].id and vs.plan["order"] == ["use", z[1], w[0].id] and f.sp == mana, "2 Tipp auf den ersten Wolf wählt ihn")
		await _tipp(w[1])
		ok(vs.zielt() and vs.marke == w[1].id and vs.plan["order"] == ["use", z[1], w[1].id] and f.sp == mana, "2 Tipp auf den zweiten wechselt das Ziel, der Zauber bleibt")
		await _knopf("Abbrechen")
		await _tipp(w[1])
		ok(String(vs.plan.get("tun", "")) == "waffe", "3 nach „Abbrechen“ meint der Tipp wieder die Waffe")
		await _knopf("Abbrechen")
		await _knopf("Können")
		await _knopf(z[0])
		await _tipp(w[1])
		await _tipp(w[1])
		var d: Array = await _danach(f, mana, ort)
		ok(d[0] > 0 and d[1] < 0.01, "2 zweiter Tipp auf denselben zaubert: Mana −%d, %.2f m gelaufen" % d)
		await _ende(p)
	print("ZAUBERZIEL %d Fehler" % fehler)
	quit(1 if fehler else 0)

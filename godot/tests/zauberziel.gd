extends SceneTree
# Zauber wählen, dann das Ziel antippen (Chef 31.12., 11:55 und 11:59: nach Funkenpfeil oder Arkanpfeil machte der Tipp auf die Spinne
# daraus den Waffenschlag, der Magier lief hin und schlug mit dem Stab). Echte Knöpfe und Tipps im Probekampf, Magier mit Söldner:
#  1. ein Gegner: Zauber wählen stellt die Vorschau auf ihn, ohne Mana zu nehmen; ein Tipp auf ihn zaubert, der Magier bleibt stehen.
#  2. mehrere Gegner: ein Tipp auf eine Figur bei offener Zielliste wählt sie; ein Tipp auf eine andere wechselt das Ziel und behält den
#     Zauber; erst der zweite Tipp auf dieselbe zaubert, auf genau diese.
#  4. Jägerkind (Chef 31.12., 12:02: „dann wechsle ich wieder auf Bogen, aber mache anscheinend mit dem Messer weiter“): Kurzbogen und
#     Wurfmesser wechseln gleich beim Tipp, und der Tipp auf den Gegner nimmt die Waffe, die er jetzt führt, hin und im nächsten Zug zurück.
#  5. Wachschuss ist grau und nicht wählbar, wenn alle Gegner schon nah stehen (er bringt dann nichts), sonst wählbar.
#  3. ohne Zauber und nach „Abbrechen“ meint der Tipp auf den Gegner wie bisher die Waffe.
# Run: godot --headless --path godot --fixed-fps 30 -s res://tests/zauberziel.gd   -> „ZAUBERZIEL 0 Fehler“

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Arena = preload("res://regeln/arena.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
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
	await _jaegerkind()
	print("ZAUBERZIEL %d Fehler" % fehler)
	quit(1 if fehler else 0)


func _bis_dran() -> Variant:
	for i in 1500:
		await process_frame
		var f: Variant = kf.ui.kerbe.waehlender()
		if f != null and f.id == "hero" and kf.beats.is_empty() and not kf.verhuellt:
			return f
	return null


func _jaegerkind() -> void:
	var a := Aufruf.new()
	root.add_child(a)
	a.starte("GOBLINS", Testmodus.probeheld("Jägerkind", 5), null, "wald", "tag", 2, -1, -1, 7, Callable(), {"flaggen": {Mars.GESEHEN_RING: true}})
	kf = a.kampf
	await _warte(4)
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	kf.ui.lang = 0
	for x: Variant in kf.mars.all:
		x.max_hp = 900
		x.hp = 900
	var f: Variant = await _bis_dran()
	ok(f != null and f.weapon().id == "shortbow", "4 das Jägerkind beginnt mit dem Kurzbogen")
	if f == null:
		return
	kf.ui.tip_schliessen()
	for soll: String in ["throwing_knife", "shortbow"]:
		f = await _bis_dran()
		var vor: int = f.wuerfe_von(f.second, true)
		await _knopf("Wechsel")
		await _knopf("Waffe:")
		f = await _bis_dran()
		ok(f.weapon().id == soll and kf.figures["hero"].gezogen == f.zweite(), "4 Wechsel gilt gleich, in den Regeln und im Bild: %s" % soll)
		var g: Variant = kf.mars.gk.gegner()[0]
		kf.ui.kerbe.gewaehlt = true
		kf.ui.kerbe.haltung = Kerbe.WEHR     # sonst fliegen die übrigen Messer als Wachschuss
		kf.ui.kerbe.vs.tipp(f, kf.ui.kerbe.plan(f, g.id), g.id)
		await _knopf("Bestätigen")
		f = await _bis_dran()
		var weg: int = vor - f.wuerfe_von(f.second, true)
		ok(weg == (1 if soll == "throwing_knife" else 0), "4 mit %s angegriffen: %d Messer geworfen" % [soll, weg])
	var kb: Variant = kf.ui.kerbe
	var ph: Vector2 = Arena.punkt(kf.mars, f)
	var i := 0
	for g: Variant in kf.mars.gk.gegner():
		kf.mars.arena_punkte[g.id] = ph + Vector2.from_angle(i * 1.2) * 0.9
		i += 1
	ok(kf.mars.gk.gegner().all(func(g: Variant) -> bool: return kf.mars.gk.ab(g, f) <= Kerbe.NAH), "5 alle Gegner stehen nah")
	kb.haltung = Kerbe.WEHR
	kb._symbol(f, Kerbe.WACHSCHUSS)
	ok(kb.gesperrt(f, Kerbe.WACHSCHUSS) and kb.haltung == Kerbe.WEHR, "5 dann ist der Wachschuss gesperrt")
	kf.mars.arena_punkte[kf.mars.gk.gegner()[0].id] = ph + Vector2(5.0, 0.0)
	kb._symbol(f, Kerbe.WACHSCHUSS)
	ok(not kb.gesperrt(f, Kerbe.WACHSCHUSS) and kb.haltung == Kerbe.WACHSCHUSS, "5 steht einer fern, ist er wählbar")
	a.queue_free()
	await _warte(5)

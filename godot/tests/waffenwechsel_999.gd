# 999 (alt 72.10a.11, 268; Skirmish.looks): nach „Waffe wechseln“ hält der Held im Kampfort die andere Waffe; eine zweihändige
# nimmt den Schild weg, zurück kommt er mit der ersten; ein Bogen steht in der linken Faust, die Armbrust (K1-045)
# in der rechten. Ohne Bild, mit dem Helden, den der Bau hat (Kaufheld oder held.bin).
# Run: godot --headless --path godot -s res://tests/waffenwechsel_999.gd   (exit code 0 = alles richtig)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const BOGEN := {"id": "shortbow", "de": "Kurzbogen", "en": "Shortbow", "atk": 3, "dmg": [1, 6, 1], "ranged": true, "reach": false,
	"two": true, "type": "PIERCING"}

var fails := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String) -> void:
	print(("ok     " if ok else "FEHLER ") + what)
	if not ok:
		fails += 1


## was an den Knochen der Figur hängt: [[was, Knochen, Knotenname] …]
func _teile(fig) -> Array:
	var out := []
	for at in fig.model.find_children("*", "BoneAttachment3D", true, false):
		if at.has_meta("was"):
			var n: Node = at.get_child(0) if at.get_child_count() > 0 else null
			out.append([String(at.get_meta("was")), String(at.bone_name), String(n.name) if n else ""])
	return out


func _was(fig) -> Array:
	return _teile(fig).map(func(t): return t[0])


## [fall]: Herkunft, Hauptwaffe, Zweitwaffe, Messer erst ziehen, was nach dem dritten Wurf in der Hand liegt ("" die Faust)
func _letztes_messer(fall: Array) -> void:
	var was := "%s, %s und %s" % [fall[0], fall[1], fall[2] if fall[2] != "" else "nichts"]
	var stueck := func(base: String) -> Dictionary: return {"uid": 9900 + base.length(), "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null}
	var h: BrsHeld = Testmodus.probeheld(fall[0], 3, "Mensch")
	h.ausruestung["MAIN_HAND"] = stueck.call(fall[1])
	h.zweite = stueck.call(fall[2]) if fall[2] != "" else null
	var a := Aufruf.new()
	root.add_child(a)
	_check(a.starte("GOBLINS", h, null, "wald", "tag", 0, -1, -1, 1, Callable(), {"eroeffnung": "HERO_FIRST", "blende": false, "kampfort": "wald:lichtung", "flaggen": {Mars.GESEHEN_RING: true}}), was + ": Kampf beginnt")
	var kf = a.kampf
	var held = kf.mars.find("hero")
	held.max_hp = 9999
	held.hp = 9999
	for x in kf.mars.all:
		if x.side == "FOES":
			x.max_hp = 9999
			x.hp = 9999
	await _dran(kf)
	var fig = kf.figures["hero"]
	if fall[3]:
		kf.order(["draw"])
		await _dran(kf)
	_check("throwing_knife" in _was(fig), was + ": Messer in der Hand (%s)" % [_was(fig)])
	for i in 12:
		if held.weapon() == null or not held.weapon().has("wuerfe") or held.wuerfe() == 0:
			break
		var ziel = kf.mars.targets(held)[0]
		kf.order(["KERBE", {"tun": Kerbe.WAFFE, "ziel": ziel.id, "haltung": Kerbe.WEHR}])
		await _dran(kf)
	_check(kf.mars.current() == held and not kf.busy, was + ": wieder am Zug")
	var in_hand: Array = fig.model.find_children("*", "BoneAttachment3D", true, false).filter(func(at): return at.has_meta("was") and at.visible).map(func(at): return String(at.get_meta("was"))) \
		.filter(func(x): return x in ["throwing_knife", "longsword", "shortbow"])     # das geworfene Messer hängt unsichtbar noch da
	_check(in_hand == ([fall[4]] if fall[4] != "" else []), was + ": nach dem dritten Messer am Zug, noch vor der Wahl, %s in der Hand (%s)" % [fall[4] if fall[4] != "" else "nichts", in_hand])
	var haltung := func() -> bool: return String(fig.anim.current_animation) in fig.PARTEI_GRUND
	for i in 60:     # am Zugbeginn endet manchmal noch seine Drehung zum Gegner
		if haltung.call():
			break
		await process_frame
	_check(haltung.call(), was + ": steht in der Kampfhaltung (%s)" % fig.anim.current_animation)
	if fall[4] == "shortbow":     # der Bogen richtet sich in der Ruhelage aus: davon ist im Bild nichts zu sehen (vorher sprang die Hand 0,5 m)
		var sk := fig.model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var hand := func() -> Vector3: return sk.global_transform * sk.get_bone_global_pose(sk.find_bone("hand_l")).origin
		var tempo := Engine.time_scale
		Engine.time_scale = 0.001
		await process_frame
		var vor: Vector3 = hand.call()
		kf.ui._waffe_nachziehen(fig, not fig.gezogen)
		await process_frame
		await process_frame
		_check(vor.distance_to(hand.call()) < 0.02, was + ": die Hand springt beim Wechsel nicht (%.3f m)" % vor.distance_to(hand.call()))
		kf.ui._waffe_nachziehen(fig, not fig.gezogen)
		Engine.time_scale = tempo
	if fall[4] != "":     # der Satz im Bericht kommt mit der nächsten Handlung, einmal
		var satz := Mars.fmt(Mars.X.MSG72_DRAWS, kf.mars.lang, [held.name(kf.mars.lang), held.weapon()[["de", "en"][kf.mars.lang]]])
		for i in 2:
			if kf.mars.outcome == "ONGOING":
				kf.order(["KERBE", {"tun": Kerbe.WARTEN, "haltung": Kerbe.WEHR}])
				await _dran(kf)
		var n: int = kf.ui.lines.filter(func(z): return satz in str(z)).size()
		_check(n == 1, was + ": „%s“ steht einmal im Bericht (%d)" % [satz, n])
	a.queue_free()
	await process_frame


## bis der Held ruhig am Zug ist
func _dran(kf) -> void:
	await process_frame
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 40000 and kf.mars.outcome == "ONGOING" and (kf.busy or kf.playing or not kf.beats.is_empty() or kf.mars.current().id != "hero"):
		if kf.ring_open:
			kf.tap()
		await process_frame
	for i in 3:
		await process_frame


func _run() -> void:
	if not FileAccess.file_exists("res://kampf/daten/longsword.bin") or not FileAccess.file_exists("res://kampf/daten/shortbow.bin"):
		print("Waffenwechsel 999: ohne Waffenmodelle (godot/kampf/daten), nichts zu prüfen")
		quit(0)
		return
	Engine.time_scale = 20.0
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "FIGHTER"
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 4:
		await process_frame
	var kf = p.fight
	var fig = kf.figures.get("hero")
	_check(fig != null, "Held im Kampfort")
	if fig == null:
		quit(1)
		return
	print("Held: %s, Schild %s" % ["Kaufheld" if fig.kauf else "held.bin", fig._schild()])
	var schild: String = fig._schild()
	_check("longsword" in _was(fig) and (schild == "" or schild in _was(fig)), "Anfang: Langschwert und Schild (%s)" % [_was(fig)])
	var anfang: int = _teile(fig).size()

	# die Armbrust (K1-045): Schwert und Schild weg, sie liegt allein in der rechten Hand
	fig.waffe_ziehen(true)
	await process_frame
	var arm: Array = _teile(fig)
	_check(arm.size() == 1 and arm[0][0] == "light_crossbow", "Armbrust (zweihändig) in der Hand, sonst nichts (%s)" % [_was(fig)])
	if arm.size() == 1:
		_check(arm[0][1] == "hand_r" and arm[0][2] == "Waffe", "Armbrust rechts, heißt Waffe (%s)" % [arm[0]])
	if fig.schild_faust != null:
		_check(not fig.schild_faust.active, "Armbrust: Schildfaust aus")
	fig.waffe_ziehen(false)
	await process_frame
	_check(_was(fig).count("longsword") == 1 and _teile(fig).size() == anfang, "zurück: Langschwert und Schild wieder da, nichts doppelt (%s)" % [_was(fig)])

	# ein Bogen als zweite Waffe: links, als Waffe, ohne Schild
	fig.fighter.second = BOGEN
	fig.waffe_ziehen(true)
	await process_frame
	var t: Array = _teile(fig)
	_check(t.size() == 1 and t[0][0] == "shortbow", "Bogen in der Hand, sonst nichts (%s)" % [_was(fig)])
	if t.size() == 1:
		_check(t[0][1].to_lower().ends_with("l"), "Bogen links (Knochen %s)" % t[0][1])
		_check(t[0][2] == "Waffe", "Bogen heißt Waffe (Pfeil vom Bogen, cast_point): %s" % t[0][2])
		var bogen := fig.model.find_child("Waffe", true, false) as Node3D
		var oben: float = bogen.global_transform.basis.y.normalized().dot(Vector3.UP) if bogen else 0.0
		# Tests sichten (Chef 08.12., 23:02: „Abnahme 4.4.1 (4) vom 06.12. gilt“): im Kampfstehen liegt der Bogen waagrecht in der linken
		# Faust auf Hüfthöhe wie auf dem Blatt linke_hand_blatt_441 (kampf_hero_stehen); vorher „aufrecht“ (> 0,7)
		_check(absf(oben) < 0.3, "Bogen waagrecht in der linken Faust wie abgenommen (%.2f)" % oben)
	fig.waffe_ziehen(false)
	await process_frame
	_check(_was(fig).count("longsword") == 1 and _teile(fig).size() == anfang, "zurück vom Bogen: Langschwert und Schild (%s)" % [_was(fig)])

	# über die Regeln: „Waffe wechseln“, wenn der Held dran ist; die Meldung bringt den Wechsel ins Bild
	kf.mars.find("merc").auto = true     # der Söldner kämpft selbst, bis der Held dran ist
	var t0 := Time.get_ticks_msec()
	var bereit := func() -> bool:
		return not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.current().id == "hero" and kf.mars.can_draw(kf.mars.current())
	while Time.get_ticks_msec() - t0 < 60000 and kf.mars.outcome == "ONGOING" and not bereit.call():
		if not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.current().id == "hero":
			kf.order(["wait"])     # aufgestanden (halber Zug weg): diesen Zug abwehren, im nächsten wechseln
		elif kf.ring_open:
			kf.tap()     # der Ring eines Gegners wartet auf ein Tippen
		elif not kf.busy and not kf.playing and kf.beats.is_empty() and kf.mars.outcome == "ONGOING":
			kf.go_on()
		await process_frame
	_check(kf.mars.current().id == "hero" and kf.mars.can_draw(kf.mars.current()), "Held am Zug und kann wechseln (am Zug: %s, %s, moved %s, spare %s, busy %s, %d ms)" % [kf.mars.current().id,
		kf.mars.outcome, kf.mars.current().moved, kf.mars.current().spare() != null, kf.busy, Time.get_ticks_msec() - t0])
	if kf.mars.current().id == "hero":
		kf.order(["draw"])
		t0 = Time.get_ticks_msec()
		while Time.get_ticks_msec() - t0 < 20000 and (kf.busy or kf.playing or not kf.beats.is_empty()) and not kf.ring_open:
			await process_frame
		_check(kf.mars.find("hero").drawn and fig.gezogen, "nach „Waffe wechseln“ führt die Figur den Bogen (Regel %s, Bild %s)" % [kf.mars.find("hero").drawn, fig.gezogen])
		_check(_was(fig) == ["shortbow"], "im Bild nur der Bogen (%s)" % [_was(fig)])
	p.queue_free()
	await process_frame
	# Fund 29.12.: nach dem letzten Wurfmesser stand der Held in seinem Zug mit leerer Hand da, bis er die nächste Aktion bestätigte
	Engine.time_scale = 5.0     # bei 20 endet eine Drehung (Drehen_R) in einem Bild und die Figur bleibt darin stehen (figur.gd _partei_blick)
	for fall: Array in [["Wachsoldat", "throwing_knife", "longsword", false, "longsword"], ["Jägerkind", "shortbow", "throwing_knife", true, "shortbow"], ["Wachsoldat", "throwing_knife", "", false, ""]]:
		await _letztes_messer(fall)
	print("Waffenwechsel 999: %s" % ("alles richtig" if fails == 0 else "%d Fehler" % fails))
	quit(0 if fails == 0 else 1)

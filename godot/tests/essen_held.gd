extends SceneTree
# Essbewegung (Chef 28.12., 21:08: „Ja, Essbewegung bauen lassen und als Film zeigen“): aus der Tasche in der Welt und im Rastfeld am Feuer
# führt der Held das gebratene Fleisch zum Mund; Losgehen und ein Tipp brechen ab, danach ist die Hand leer und die Waffe zurück; nichts
# wird doppelt abgezogen; das Trinken läuft wie vorher. Braucht die Kaufkörper.
# Aufruf im Ordner godot: --fixed-fps 30 -s res://tests/essen_held.gd -> „ESSENHELD n Fehler“
const NAH_M := 0.03          # so nah kommt das obere Ende des Fleischs dem Mund
const RUCK_M := 0.06         # so weit rückt das Becken in einem Bild (1/30 s) höchstens
var fehler := 0
var spiel
var h
var fh

func pruefe(was: String, ist: Variant, soll: Variant) -> void:
	if ist != soll:
		fehler += 1
		print("FEHLER ", was, ": ", ist, " statt ", soll)

func _initialize() -> void: _lauf.call_deferred()

func sk() -> Skeleton3D: return Gebiet.finde(h.modell, "Skeleton3D") as Skeleton3D
func waffe_in_hand() -> bool:
	return sk().get_children().filter(func(t: Node) -> bool: return t is Tragen and t.seite == "r" and t.waffe != null).all(func(t: Node) -> bool: return t.active)
func fleisch_da() -> bool: return "bissen" in fh and fh.bissen != null and fh.bissen.visible

## Abstand des oberen Endes des Fleischs vom Mund (Welt)
func abstand() -> float:
	if not fleisch_da(): return INF
	var s := sk()
	var m: float = (s.get_bone_global_pose(s.find_bone("lowerarm_r")).origin - s.get_bone_global_pose(s.find_bone("upperarm_r")).origin).length() / float(Leute.ruhe_daten()["arme"]["oberarm_m"])
	var oben: Vector3 = fh.bissen.global_transform * Vector3(0.0, float(Leute.ruhe_daten()["arme"]["essen_fleisch_m"]) * 0.5, 0.0)
	return (s.global_transform * fh._mund(s, m).origin).distance_to(oben)

## Bilder laufen lassen: [kleinster Abstand am Mund, größter Ruck des Beckens, war das Fleisch zu sehen]
func schau(bilder: int, ende := Callable()) -> Array:
	var nah := INF
	var ruck := 0.0
	var gesehen := false
	var vor := INF
	# auf der fertigen Haltung messen: ausserhalb des Signals fehlen Aufrichten und Kopfneigung (feuerhaende.gd)
	var mess := [INF]
	var s_mess := sk()
	var lies := func() -> void: mess[0] = minf(mess[0], abstand())
	s_mess.skeleton_updated.connect(lies)
	for i in bilder:
		await process_frame
		var s := sk()
		var b := (s.global_transform * s.get_bone_global_pose(s.find_bone("pelvis")).origin).y
		if vor != INF: ruck = maxf(ruck, absf(b - vor))
		vor = b
		gesehen = gesehen or fleisch_da()
		if ende.is_valid() and ende.call(): break
	if is_instance_valid(s_mess): s_mess.skeleton_updated.disconnect(lies)
	nah = mess[0]
	return [nah, ruck, gesehen]

func isst_am_feuer() -> bool: return "ess_flaeche" in spiel and spiel.ess_flaeche != null

func _lauf() -> void:
	if HeldFigur.lade_info().is_empty() or not HeldFigur.da("Wachsoldat"):
		print("ESSENHELD ohne Daten (Kaufkoerper fehlen)")
		quit(0)
		return
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	for volk: String in ["HUMAN", "HALFLING", "DWARF"]: await _volk(volk)
	print("ESSENHELD %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _volk(volk: String) -> void:
	var b := BrsHeld.neu(String(HeldFigur.VOLK_MODELL.find_key(volk)), "Wachsoldat")
	b.ausstatten()
	spiel.werte = b
	spiel.zustand.dazu("roast_meat", 5 - spiel.zustand.anzahl("roast_meat"))
	spiel.betrete("forest", Vector2i(10, 9), "RIGHT")
	h = spiel.held
	h.neu_figur({"herkunft": "Wachsoldat", "volk": volk, "aussehen": HeldFigur.vorgabe("Wachsoldat", "m", volk), "ausruestung": b.ausruestung})
	h.setze(Vector2i(10, 9), "RIGHT")
	if spiel.herde: spiel.herde.aus = true
	fh = h.feuerhaende
	for i in 15: await process_frame
	pruefe(volk + " Waffe vorher in der Hand", waffe_in_hand(), true)
	# in der Welt, aus der Tasche: zwei Stück gegessen, eine Bewegung
	spiel.oeffne_menue("tasche")
	await process_frame
	var m := root.find_children("*", "Menue", true, false)[0] as Menue
	b.leben = 1
	m.benutze_mit_klang("roast_meat", "FOOD")
	b.leben = 1
	m.benutze_mit_klang("roast_meat", "FOOD")
	pruefe(volk + " Tasche zieht je Stueck eins ab", spiel.zustand.anzahl("roast_meat"), 3)
	m.zu.emit()
	h = spiel.held; fh = h.feuerhaende
	var a: Array = await schau(75)
	pruefe(volk + " Welt: Fleisch am Mund (%.3f m)" % a[0], a[0] < NAH_M, true)
	pruefe(volk + " Welt: Waffe nicht in der Hand", waffe_in_hand(), false)
	await schau(45)
	pruefe(volk + " Welt: danach leer, Waffe zurueck", [fleisch_da(), fh.pose, waffe_in_hand()], [false, "", true])
	# losgehen bricht ab
	if h.has_method("iss"): h.iss()
	a = await schau(20)
	pruefe(volk + " isst vor dem Losgehen", a[2], true)
	h.richtung = Vector3.LEFT
	await schau(2)
	pruefe(volk + " Losgehen: Waffe zurueck", [fh.pose, waffe_in_hand()], ["", true])
	await schau(15)
	pruefe(volk + " Losgehen: Fleisch weg", fleisch_da(), false)
	h.richtung = Vector3.ZERO
	h.setze(Vector2i(10, 9), "RIGHT")
	await schau(15)
	# am Feuer: in der Hocke, ohne Ruck
	var zoom: float = spiel.kamera.zoom
	spiel.oeffne_rast("feuer")
	b.leben = 1
	spiel._rast_wahl("essen")
	spiel._rast_wahl("essen")   # ein zweiter Ruf währenddessen zählt nicht
	pruefe(volk + " Feuer zieht eins ab", spiel.zustand.anzahl("roast_meat"), 2)
	a = await schau(240, func() -> bool: return not isst_am_feuer())
	pruefe(volk + " Feuer: Fleisch am Mund (%.3f m)" % a[0], a[0] < NAH_M, true)
	pruefe(volk + " Feuer: kein Ruck (%.3f m)" % a[1], a[1] < RUCK_M, true)
	pruefe(volk + " Feuer: das Rastfeld ist wieder da", [isst_am_feuer(), spiel.rast_feld != null], [false, true])
	# gleich noch einmal, noch im Aufstehen; ein Tipp bricht ab
	b.leben = 1
	spiel._rast_wahl("essen")
	await schau(8)
	pruefe(volk + " zweites Stueck", [isst_am_feuer(), spiel.zustand.anzahl("roast_meat")], [true, 1])
	if isst_am_feuer():
		var t := InputEventMouseButton.new()
		t.button_index = MOUSE_BUTTON_LEFT
		t.pressed = true
		spiel.ess_flaeche.gui_input.emit(t)
	await schau(3)
	pruefe(volk + " Tipp bricht ab", isst_am_feuer(), false)
	spiel._rast_wahl("")
	await schau(90)
	pruefe(volk + " nach dem Feuer: Hand leer, Waffe und Blick zurueck", [fleisch_da(), waffe_in_hand(), is_equal_approx(spiel.kamera.zoom, zoom), spiel.kamera.ziel == h], [false, true, true, true])
	# das Trinken wie vorher
	var tz := Feuerhaende.trinken_daten()
	pruefe(volk + " Trinken dauert", h.trinke("potion"), float(tz["dauer_s"]) / float(tz["tempo"]))
	pruefe(volk + " Trinken: Haltung, Waffe am Guertel", [fh.pose, fh.guertel != null, waffe_in_hand()], ["trinken_hand", true, false])
	await schau(20)
	pruefe(volk + " Trinken: kein Fleisch", [fh.becher != null, fleisch_da()], [true, false])
	await schau(100)
	pruefe(volk + " Trinken fertig", [fh.pose, fh.guertel == null, waffe_in_hand()], ["", true, true])

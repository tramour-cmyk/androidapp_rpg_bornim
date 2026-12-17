extends SceneTree
# 1753: Streicherspur vor dem nahenden Jäger (klang/spur.gd). Über alle Kennungen in „kennungen“ (Figurenkatalog, 161): nur wer nach
# Streuner.temper() Jäger ist, gibt Nähe und Bemerken; über alle Karten in karten.json: Wald und Höhle tragen die Spur, Dorf und
# Häuser nie. Dazu Nähe 0 ab 8 Feldern bis 1 an der Bemerkgrenze, Abdrehen (Spur fällt in 2 s, gewählt 4 s), Bemerken (Musik und
# Spur 0 in 0,4 s), nie zweimal dieselbe Spur, und im Klang: Spur über den Bus „Musik“, Ortsmusik leiser und dumpfer.
# Aufruf: im Ordner godot mit -s res://tests/spur_1753.gd (Exit 0 = alles gut)

const KlangS = preload("res://klang/klang.gd")
const SpurS = preload("res://klang/spur.gd")

var fehler := 0


func _initialize() -> void:
	_alles.call_deferred()


func _pruef(was: String, gut: bool, info := "") -> void:
	print(("gut " if gut else "FALSCH ") + was + ("" if info == "" else ": " + info))
	if not gut:
		fehler += 1


func _jaeger(dist := 5, jagt := false) -> Array:
	return [{"temper": "JAEGER", "dist": dist, "jagt": jagt}]


func _alles() -> void:
	# alle Kennungen
	var w: Dictionary = Brs.lade()["kennungen"]     # 161 Schritt 4a: kennungen aus dem Figurenkatalog
	var kennungen := w.keys().filter(func(x): return not String(x).begins_with("_"))
	var jaeger := 0
	var falsch := []
	for id in kennungen:
		var s := Streuner.new()
		s.art = String(id)
		var t := s.temper()
		s.free()
		var m := [{"temper": t, "dist": 5}]
		var n: float = SpurS.lage(m, 3, "FOREST").naehe
		var b: bool = SpurS.lage([{"temper": t, "dist": 2, "jagt": true}], 3, "FOREST").bemerkt
		if t == "JAEGER":
			jaeger += 1
			if not (n > 0.0 and b): falsch.append(id)
		elif n != 0.0 or b:
			falsch.append(id)
	_pruef("Kennungen: nur Jäger geben Nähe und Bemerken", falsch.is_empty() and jaeger > 0,
		"%d Kennungen, %d Jäger, falsch %s" % [kennungen.size(), jaeger, str(falsch)])
	# alle Karten und Ortsarten
	var karten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))["karten"]
	var arten := {}
	var kfalsch := []
	for id in karten:
		var art := String(karten[id].get("art", ""))
		var sz := KlangS.szene_von(art)
		var n: float = SpurS.lage(_jaeger(), 3, sz).naehe
		var soll := art in ["FOREST", "CAVE"]
		arten[art] = soll
		if (n > 0.0) != soll: kfalsch.append(id)
	_pruef("Karten: Wald und Höhle ja, Dorf und Häuser nein", kfalsch.is_empty() and arten.get("FOREST", false) and arten.get("CAVE", false)
		and arten.has("TOWN"), "%d Karten, %d Ortsarten %s, falsch %s" % [karten.size(), arten.size(), str(arten), str(kfalsch)])
	# Nähe
	_pruef("Nähe 0 ab 8 Feldern", SpurS.naehe(8, 3) == 0.0 and SpurS.naehe(12, 3) == 0.0)
	_pruef("Nähe 1 an der Bemerkgrenze", SpurS.naehe(3, 3) == 1.0 and SpurS.naehe(2, 3) == 1.0)
	_pruef("Nähe wächst beim Nähern", range(3, 8).all(func(d): return SpurS.naehe(d, 3) > SpurS.naehe(d + 1, 3)))
	_pruef("nur das nächste zählt", is_equal_approx(SpurS.lage(_jaeger(7) + _jaeger(4), 3, "CAVE").naehe, SpurS.naehe(4, 3)))
	for fall in [["ruhig", {"ruhig": true}], ["Heimweg", {"heimweg": true}]]:
		var m: Dictionary = _jaeger()[0].merged(fall[1], true)
		_pruef(fall[0] + " zählt nicht", SpurS.lage([m], 3, "FOREST").naehe == 0.0)
	_pruef("starker Held, Schutzort, Herde still zählen nicht", SpurS.lage(_jaeger(), 3, "FOREST", true).naehe == 0.0
		and SpurS.lage(_jaeger(), 3, "FOREST", false, true).naehe == 0.0 and SpurS.lage(_jaeger(), 3, "FOREST", false, false, true).naehe == 0.0)
	# Mischer: Nähern, Abdrehen, wiederkommen, Bemerken
	var sp = SpurS.new()
	for i in 30: sp.schritt(100.0, SpurS.lage(_jaeger(3), 3, "FOREST"))
	_pruef("genaht: Spur voll, Musik 45 %, dumpf", sp.name != "" and is_equal_approx(sp.spur, 1.0) and is_equal_approx(sp.musik, 0.45)
		and sp.dumpf == 1.0, "Spur %s %.2f, Musik %.2f, Tiefpass %d Hz" % [sp.name, sp.spur, sp.musik, SpurS.grenze_hz(sp.dumpf)])
	var erste: String = sp.name
	for i in 10: sp.schritt(100.0, SpurS.KEINE)
	var halb: float = sp.spur
	for i in 10: sp.schritt(100.0, SpurS.KEINE)
	_pruef("abgedreht: Spur fällt in 2 s", halb > 0.4 and halb < 0.6 and sp.spur == 0.0 and sp.musik == 1.0 and sp.dumpf == 0.0, "nach 1 s %.2f" % halb)
	_pruef("Spur bleibt 4 s gewählt", sp.name == erste)
	for i in 25: sp.schritt(100.0, SpurS.KEINE)
	_pruef("danach frei", sp.name == "")
	var andere := true
	for r in 12:
		var vor: String = sp._zuletzt
		sp.schritt(100.0, SpurS.lage(_jaeger(4), 3, "FOREST"))
		andere = andere and sp.name != vor and sp.name in SpurS.SPUREN
		for i in 50: sp.schritt(100.0, SpurS.KEINE)
	_pruef("nächste Spur nie dieselbe", andere)
	for i in 30: sp.schritt(100.0, SpurS.lage(_jaeger(3), 3, "FOREST"))
	var t := 0.0
	while t < 400.0 and (sp.musik > 0.0 or sp.spur > 0.0):
		sp.schritt(20.0, SpurS.lage(_jaeger(1, true), 3, "FOREST"))
		t += 20.0
	_pruef("bemerkt: Musik und Spur 0 in 0,4 s", sp.musik == 0.0 and sp.spur == 0.0, "%d ms" % t)
	# im Klang: Spur über den Bus Musik, Ortsmusik leiser und dumpfer, Kampf schweigt sie
	var k = KlangS.new()
	root.add_child(k)
	await process_frame
	k.set_process(false)
	k.szene = "FOREST"
	k.spur_lage = SpurS.lage(_jaeger(3), 3, "FOREST")
	for i in 30: k._spur_takt(100.0)
	var st: Dictionary = k.spur_stand()
	var ob := AudioServer.get_bus_index("Ortsmusik")
	_pruef("Klang: Spur spielt über Musik", st.spielt and k._spur.bus == "Musik" and absf(st.pegel - KlangS.PEGEL) < 0.01, str(st))
	_pruef("Klang: Ortsmusik leiser und dumpf", ob >= 0 and AudioServer.get_bus_send(ob) == "Musik"
		and absf(AudioServer.get_bus_volume_db(ob) - linear_to_db(0.45)) < 0.1 and AudioServer.is_bus_effect_enabled(ob, 0)
		and k._spieler.all(func(p): return p.bus == "Ortsmusik"), "%.1f dB, %d Hz" % [AudioServer.get_bus_volume_db(ob), st.hz])
	k.stelle("music", 0)
	_pruef("Klang: Musikregler 0 schweigt die Spur", AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Musik")) < -60.0)
	k.stelle("music", 100)
	k.szene = "VILLAGE"
	k._spur_takt(100.0)
	_pruef("Klang: im Dorf keine Spur", not k._spur.playing)
	print("SPUR1753 %s, %d Fehler" % ["gut" if fehler == 0 else "FALSCH", fehler])
	quit(1 if fehler else 0)

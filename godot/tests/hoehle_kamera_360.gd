extends SceneTree
# Höhlen-Kampfkamera (B1.5 + F29):
# (A) ±180°-Sprungfreiheit: _fokus_kamera darf bei wrapf(±180°) keinen 360°-Sprung auslösen (_g_dreh wird mitverschoben).
# (B) Fels-/Balken-Ausschnitt (Bayer 4x4, ohne Schatten): datengetrieben in hoehlenlicht.json „wand_schnitt“,
#     nur für feldstein und balken (Hauptnetz & Stueck_*), NIE für erde/boden oder Schattenwerfer, im Ausgangsblick (0°) aus.
# (C) F29-Verdeckung durch eigene Kämpfer: fokussierte Ziele bleiben in _blick_waehlen auch beim Todesstoß (hp <= 0) erhalten;
#     _fahrt_dreh_ziel weicht bei verdeckter Sichtlinie auch ohne _kulisse auf dreh_auto aus (in lager weiter auf ±85° begrenzt).
# Zeilen „HOEHLEKAMERA …“, Exit 1 bei Fehler.
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/hoehle_kamera_360.gd

const KampfortS = preload("res://kampf/kampfort.gd")
const Kampfblick = preload("res://kampf/kampfblick.gd")
const Probe = preload("res://kampf/probe.gd")
const EPS := 0.01

var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	print("HOEHLEKAMERA %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _warte(n: int) -> void:
	for i in n:
		await process_frame


func _test_wrap_sprung(kf: Variant) -> void:
	kf.ort = "hoehle"
	kf.platz = "halle"
	kf._dreh_grenze_fuer = ""
	var dt := 1.0 / 60.0
	var faelle: Array = [
		["langsam +1°/f", 160.0, 1.0, 60, 120],
		["negativ -4°/f", -160.0, -4.0, 30, 120],
		["wisch 160°->-170°", 160.0, 3.0, 10, 120],
	]
	for fall: Array in faelle:
		var lbl: String = fall[0]
		var start_w: float = fall[1]
		var step_w: float = fall[2]
		var drag_f: int = fall[3]
		var hold_f: int = fall[4]
		kf.fokus = []
		kf._akzent_el = -1.0
		kf._akzent_zoom = 0.0
		kf._akzent_ids = []
		kf._fokus_einzel_ziel = []
		kf._fokus_einzel_rest = 0.0
		kf.dreh_spieler = start_w
		kf.dreh_jetzt = start_w
		kf._g_dreh = start_w
		kf._v_dreh = 0.0
		kf._vg_dreh = 0.0
		kf._eigen_steht = true
		var max_step := 0.0
		var max_gap := 0.0
		var crossed := false
		var prev_w := start_w
		for i in (drag_f + hold_f):
			if i < drag_f:
				kf.kamera_drehen(step_w)
			kf._fokus_kamera(dt)
			var cur_w: float = kf.dreh_jetzt
			if signf(prev_w) != 0.0 and signf(cur_w) != 0.0 and signf(prev_w) != signf(cur_w) and absf(prev_w) > 90.0:
				crossed = true
			var d_step := absf(rad_to_deg(angle_difference(deg_to_rad(prev_w), deg_to_rad(cur_w))))
			var d_gap := absf(float(kf._g_dreh) - cur_w)
			max_step = maxf(max_step, d_step)
			max_gap = maxf(max_gap, d_gap)
			prev_w = cur_w
		var lim_step := maxf(absf(step_w) * 1.5, 4.0)
		_pruef(crossed and max_step <= lim_step and max_gap < 60.0,
			"Wrap %s: crossed=%s max_d=%.2f°/f (<= %.2f°), max|_g-jetzt|=%.2f° (< 60°)" % [lbl, str(crossed), max_step, lim_step, max_gap])


func _test_wand_schnitt_daten() -> void:
	var hl: Dictionary = Hoehlenlicht.daten()
	_pruef(hl.has("wand_schnitt"), "hoehlenlicht.json hat wand_schnitt")
	var ws: Dictionary = hl.get("wand_schnitt", {})
	var stoffe: Dictionary = ws.get("stoffe", {})
	_pruef(stoffe.has("feldstein") and stoffe.has("balken") and not stoffe.has("erde") and not stoffe.has("boden"),
		"wand_schnitt.stoffe enthaelt genau feldstein+balken (%s)" % str(stoffe.keys()))


func _test_wand_schnitt_3d() -> void:
	if not FileAccess.file_exists("res://kampf/daten/kampfort-hoehle-halle.bin"):
		print("HOEHLEKAMERA ohne Hoehlen-Daten (kampf/daten fehlt) — 3D-Teil uebersprungen")
		return
	for o: String in KampfortS.HOEHLENPLAETZE:
		var kf: Variant = KampfortS.new()
		kf.ort = "hoehle"
		kf.platz = o
		kf.cam = Camera3D.new()
		kf.add_child(kf.cam)
		kf.d0 = 15.625
		kf.eye = 7.286
		root.add_child(kf)
		kf._build_cave()
		var sonne := DirectionalLight3D.new()
		kf.add_child(sonne)
		Hoehlenlicht.baue(kf, Environment.new(), sonne)
		var hl: Variant = kf.forest.get_node_or_null("Hoehlenlicht")
		_pruef(hl != null, "%s: Hoehlenlicht gebaut" % o)
		if hl == null:
			kf.free()
			continue

		# 1) Ausgangsblick 0°: nichts darf im Cutout-Shader laufen
		kf.dreh_jetzt = 0.0
		kf._drehen_anwenden()
		var cut_bei_0 := 0
		var erde_mit_cut := 0
		var schatten_ok := true
		var feld_n := 0
		var balken_n := 0
		for mi: MeshInstance3D in kf.forest.find_children("*", "MeshInstance3D", true, false):
			if mi.mesh == null:
				continue
			if mi.name == "Schattenwerfer":
				schatten_ok = (mi.material_override is StandardMaterial3D) and mi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				continue
			for i in mi.mesh.get_surface_count():
				var sm := mi.get_active_material(i) as ShaderMaterial
				if sm == null:
					continue
				var src := mi.mesh.surface_get_material(i)
				var rn := String(mi.get_meta("stoff", src.resource_name if src else ""))
				if rn == "feldstein":
					feld_n += 1
				elif rn == "balken":
					balken_n += 1
				var has_cut := sm.shader.code.contains("wall_cut_cam")
				if has_cut:
					if rn in ["erde", "boden", "pilz", "flamme", "glut", "teichwasser", "holz", "eisen", "sackleinen", "rinde"]:
						erde_mit_cut += 1
					if float(sm.get_shader_parameter("wall_cut_on")) > 0.5:
						cut_bei_0 += 1
		_pruef(cut_bei_0 == 0, "%s @ 0° (Ausgangsblick): wall_cut aktiv=%d (erwartet 0)" % [o, cut_bei_0])
		_pruef(erde_mit_cut == 0, "%s: erde/boden/sonstige ohne wall_cut (%d)" % [o, erde_mit_cut])
		_pruef(schatten_ok, "%s: Schattenwerfer bleibt StandardMaterial3D SHADOWS_ONLY" % o)

		# 2) Gedreht: 85° im Lager (Grenze respektieren!), 180° in allen anderen 4 Orten
		var test_w := 85.0 if o == "lager" else 180.0
		kf.dreh_jetzt = test_w
		kf._drehen_anwenden()
		var feld_cut_ok := 0
		var balken_cut_ok := 0
		var falsch_cut := 0
		var schatten_guard_ok := true
		for mi: MeshInstance3D in kf.forest.find_children("*", "MeshInstance3D", true, false):
			if mi.mesh == null or mi.name == "Schattenwerfer":
				continue
			for i in mi.mesh.get_surface_count():
				var sm := mi.get_active_material(i) as ShaderMaterial
				if sm == null:
					continue
				var src := mi.mesh.surface_get_material(i)
				var rn := String(mi.get_meta("stoff", src.resource_name if src else ""))
				var code: String = sm.shader.code
				var is_cut := code.contains("wall_cut_cam") and float(sm.get_shader_parameter("wall_cut_on")) > 0.5
				if rn == "feldstein":
					if is_cut:
						feld_cut_ok += 1
						if not code.contains("!IN_SHADOW_PASS && wall_cut_on"):
							schatten_guard_ok = false
				elif rn == "balken":
					if is_cut:
						balken_cut_ok += 1
						if not code.contains("!IN_SHADOW_PASS && wall_cut_on"):
							schatten_guard_ok = false
				elif code.contains("wall_cut_cam"):
					falsch_cut += 1
		_pruef(feld_n > 0 and feld_cut_ok == feld_n, "%s @ %.0f°: feldstein cutout %d/%d" % [o, test_w, feld_cut_ok, feld_n])
		if o == "gang":
			_pruef(balken_n > 0 and balken_cut_ok == balken_n, "%s @ %.0f°: balken cutout %d/%d" % [o, test_w, balken_cut_ok, balken_n])
		elif balken_n > 0:
			_pruef(balken_cut_ok == balken_n, "%s @ %.0f°: balken cutout %d/%d" % [o, test_w, balken_cut_ok, balken_n])
		_pruef(falsch_cut == 0, "%s @ %.0f°: kein anderer Stoff mit wall_cut (%d)" % [o, test_w, falsch_cut])
		_pruef(schatten_guard_ok, "%s @ %.0f°: Schatten durch !IN_SHADOW_PASS geschuetzt" % [o, test_w])
		kf.free()
		await process_frame


func _test_f29_und_lager() -> void:
	DisplayServer.window_set_size(Vector2i(1080, 2340))
	root.size = Vector2i(1080, 2340)
	OS.set_environment("ORT", "wald")
	OS.set_environment("PLATZ", "lichtung")
	OS.set_environment("EROEFFNUNG", "HERO_FIRST")

	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "GOBLINS"
	p.kerbe_an = true
	root.add_child(p)
	await process_frame
	p._start(2)
	await _warte(10)
	var kf: Variant = p.fight
	var n := 0
	while n < 30 * 60 and (kf.verhuellt or not kf.spieler_dran()):
		await _warte(1)
		n += 1
	_pruef(kf.mars != null and kf.mars._ebene_an(), "F29: Ebene aktiv")

	# Stelle die exakt gemessene GOBLINS/2-Konstellation nach:
	# hero steht direkt vor gob1 auf der Sichtlinie c0 -> gob1; merc schlaegt gob1.
	var g1: Variant = kf.mars.find("gob1")
	var hero: Variant = kf.mars.find("hero")
	var merc: Variant = kf.mars.find("merc")
	_pruef(g1 != null and hero != null and merc != null, "F29: hero, merc, gob1 gefunden")
	if g1 != null and hero != null and merc != null:
		kf.mars.arena_punkte["gob1"] = Vector2(3.65, -1.65)
		kf.mars.arena_punkte["hero"] = Vector2(2.14, -1.21)
		kf.mars.arena_punkte["merc"] = Vector2(2.44, -2.18)
		kf.dreh_spieler = 0.0
		kf.dreh_jetzt = 0.0
		var kf_cfg: Dictionary = KampfortS.ruhe_daten().get("kamera_fahrt", {})

		# C1: lebendes Ziel gob1, hero verdeckt -> _blick_waehlen & _fahrt_dreh_ziel (auch ohne _kulisse!) muessen ausweichen
		kf._kulisse = null
		g1.hp = 10
		var blick_leb: float = kf._blick_waehlen(["merc", "gob1"])
		kf.fokus = ["merc", "gob1"]
		kf.dreh_auto = blick_leb
		var fahrt_leb: float = kf._fahrt_dreh_ziel(kf_cfg, 0.0)
		_pruef(absf(blick_leb) >= 15.0, "F29 lebendes Ziel: _blick_waehlen=%.1f° (|w|>=15°)" % blick_leb)
		_pruef(absf(fahrt_leb) >= 15.0, "F29 ohne Kulisse (lebend): _fahrt_dreh_ziel=%.1f° (|w|>=15°)" % fahrt_leb)

		# C2: Todesstoss auf gob1 (mars hat gob1.hp=0 bereits gerechnet!) -> gob1 darf nicht aus ziele fallen!
		g1.hp = 0
		var blick_tot: float = kf._blick_waehlen(["merc", "gob1"])
		kf.dreh_auto = blick_tot
		var fahrt_tot: float = kf._fahrt_dreh_ziel(kf_cfg, 0.0)
		_pruef(absf(blick_tot) >= 15.0, "F29 Todesstoss (hp=0): _blick_waehlen=%.1f° (|w|>=15°)" % blick_tot)
		_pruef(absf(fahrt_tot) >= 15.0, "F29 ohne Kulisse (Todesstoss): _fahrt_dreh_ziel=%.1f° (|w|>=15°)" % fahrt_tot)

		# C3: Lager Krogg bleibt trotz F29-Fix strikt in [-85°, +85°]
		kf.ort = "hoehle"
		kf.platz = "lager"
		kf._dreh_grenze_fuer = ""
		kf.dreh_spieler = 85.0
		g1.hp = 10
		var blick_l: float = kf._blick_waehlen(["merc", "gob1"])
		kf.dreh_auto = blick_l
		var fahrt_l: float = kf._fahrt_dreh_ziel(kf_cfg, 1.0)
		_pruef(absf(blick_l) <= 85.0 + EPS and absf(fahrt_l) <= 85.0 + EPS,
			"Lager Krogg Grenze unveraendert: blick=%.2f° fahrt=%.2f° in [-85°, +85°]" % [blick_l, fahrt_l])

		# C4: Ohne Verdeckung (hero weit daneben) bleibt der bisherige Fahrt-Winkel unveraendert!
		kf.ort = "wald"
		kf.platz = "lichtung"
		kf._dreh_grenze_fuer = ""
		kf.dreh_spieler = 0.0
		kf.mars.arena_punkte["hero"] = Vector2(-2.0, 4.0)
		kf.mars.arena_punkte["merc"] = Vector2(-1.0, 1.0)
		kf.mars.arena_punkte["gob1"] = Vector2(3.65, -1.65)
		var blick_frei: float = kf._blick_waehlen(["merc", "gob1"])
		kf.dreh_auto = blick_frei
		var fahrt_frei: float = kf._fahrt_dreh_ziel(kf_cfg, 0.0)
		var soll_merc: float = float(kf_cfg.get("dreh_merc_grad", -6.0))
		_pruef(is_equal_approx(blick_frei, 0.0) and absf(fahrt_frei - soll_merc) < 1.5,
			"Freie Sicht unveraendert: blick=%.1f° fahrt=%.2f° (soll ~%.1f°)" % [blick_frei, fahrt_frei, soll_merc])

	# C1..C4 + Wrap-Test auf echtem Kampf
	await _test_wrap_sprung(kf)

	p.queue_free()
	if is_instance_valid(kf):
		kf.queue_free()
	await _warte(2)


func _lauf() -> void:
	_test_wand_schnitt_daten()
	await _test_wand_schnitt_3d()
	await _test_f29_und_lager()
	print("HOEHLEKAMERA %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

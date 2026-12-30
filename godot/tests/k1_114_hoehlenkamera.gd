extends SceneTree
# K1-114 Höhlenkamera-Nacharbeit:
# (a) Pfosten weich ausblenden (wall_cut_pf_fade via Bayer 4x4, pfosten_r_in/out in hoehlenlicht.json)
# (b) Balkenreste unten bereinigen (unten_y_faktor=0.0 für balken, 1.0 für feldstein)
# (c) vorwaerm_frames zählt echt herunter (_vorwaerm_rest); max_punkte ohne feste 12 im Shadertext
# (d) Fast-Swipe ab 450–1080 °/s (inkl. ±540 °/s und +360°-Ein-Frame-Wisch) dreht nie falsch herum zurück
# Zeilen „K1_114_HOEHLENKAMERA …“, Exit 1 bei Fehler.
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/k1_114_hoehlenkamera.gd

const KampfortS = preload("res://kampf/kampfort.gd")
const Probe = preload("res://kampf/probe.gd")

var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	print("K1_114_HOEHLENKAMERA %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _test_daten_und_shader() -> void:
	var hl_d: Dictionary = Hoehlenlicht.daten()
	var ws: Dictionary = hl_d.get("wand_schnitt", {})
	var stoffe: Dictionary = ws.get("stoffe", {})
	var kf_cfg: Dictionary = ws.get("kaempfer", {})
	_pruef(stoffe.has("balken") and is_equal_approx(float(stoffe["balken"].get("unten_y_faktor", -1.0)), 0.0),
		"balken.unten_y_faktor == 0.0")
	_pruef(stoffe.has("feldstein") and is_equal_approx(float(stoffe["feldstein"].get("unten_y_faktor", -1.0)), 1.0),
		"feldstein.unten_y_faktor == 1.0")
	_pruef(not kf_cfg.has("pfosten_weg_r") and float(kf_cfg.get("pfosten_r_in", 0.0)) > 0.0 and float(kf_cfg.get("pfosten_r_out", 0.0)) > float(kf_cfg.get("pfosten_r_in", 0.0)),
		"pfosten_r_in (%.2f) < pfosten_r_out (%.2f), kein binaeres pfosten_weg_r" % [float(kf_cfg.get("pfosten_r_in", 0.0)), float(kf_cfg.get("pfosten_r_out", 0.0))])
	_pruef(int(kf_cfg.get("max_punkte", 0)) >= 1, "max_punkte gesetzt (%d)" % int(kf_cfg.get("max_punkte", 0)))

	var src := FileAccess.get_file_as_string("res://kampf/hoehlenlicht.gd")
	_pruef(not src.contains("wall_cut_pts[12]") and not src.contains("i < 12") and src.contains("__MAX_PUNKTE__"),
		"hoehlenlicht.gd enthaelt keine feste 12 im Shadertext")
	_pruef(src.contains("wall_cut_pf_fade") and src.contains("wall_cut_unten_y"),
		"hoehlenlicht.gd enthaelt wall_cut_pf_fade und wall_cut_unten_y")

	var base_sh := load("res://kampf/toon.gdshader") as Shader
	var sh7: Shader = Hoehlenlicht._wand_cut_shader(base_sh, 7)
	var sh12: Shader = Hoehlenlicht._wand_cut_shader(base_sh, 12)
	_pruef(sh7 != null and sh7.code.contains("wall_cut_pts[7]") and sh7.code.contains("i < 7") and not sh7.code.contains("__MAX_PUNKTE__"),
		"_wand_cut_shader(7) erzeugt exakt wall_cut_pts[7] und i < 7")
	_pruef(sh12 != null and sh12.code.contains("wall_cut_pts[12]") and sh12.code.contains("i < 12") and sh7 != sh12,
		"_wand_cut_shader(12) getrennt gecacht von (7)")


func _test_vorwaerm_frames() -> void:
	var base_sh := load("res://kampf/toon.gdshader") as Shader
	var ws: Dictionary = Hoehlenlicht.daten().get("wand_schnitt", {})
	for n_frames: int in [0, 1, 3]:
		var hl := Hoehlenlicht.new()
		var sm := ShaderMaterial.new()
		sm.shader = base_sh
		hl.wand_schnitt_daten = ws.duplicate(true)
		hl.wand_schnitt_daten["vorwaerm_frames"] = n_frames
		hl._vorwaerm_rest = n_frames
		hl._merke_wand(sm, "feldstein")
		var cut_sh: Shader = hl._wand_mats[0]["cut"]
		hl.wand_schnitt(0.0, Vector3(0.0, 7.0, 15.0), Vector3.ZERO, [])
		if n_frames == 0:
			_pruef(sm.shader == base_sh and not hl._vorwaerm_verbunden, "vorwaerm_frames=0: bleibt auf normalem Shader")
		else:
			var blieb_cut := true
			for k in n_frames - 1:
				if RenderingServer.frame_post_draw.is_connected(hl._nach_vorwaerm_draw):
					RenderingServer.frame_post_draw.disconnect(hl._nach_vorwaerm_draw)
				hl._nach_vorwaerm_draw()
				if sm.shader != cut_sh or hl._vorwaerm_rest != n_frames - 1 - k or not hl._vorwaerm_verbunden:
					blieb_cut = false
			if RenderingServer.frame_post_draw.is_connected(hl._nach_vorwaerm_draw):
				RenderingServer.frame_post_draw.disconnect(hl._nach_vorwaerm_draw)
			hl._nach_vorwaerm_draw()
			_pruef(blieb_cut and sm.shader == base_sh and hl._vorwaerm_rest == 0 and not hl._vorwaerm_verbunden,
				"vorwaerm_frames=%d: exakt %d Draws cut, danach normal" % [n_frames, n_frames])
		hl.free()


func _make_kf() -> Variant:
	var kf: Variant = KampfortS.new()
	kf.ort = "hoehle"
	kf.platz = "halle"
	kf.cam = Camera3D.new()
	kf.add_child(kf.cam)
	kf.d0 = 15.625
	kf.eye = 7.286
	kf.base_size = 0.2
	kf.base_off = Vector2.ZERO
	root.add_child(kf)
	return kf


func _reset_dreh(kf: Variant, start_w: float) -> void:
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
	kf._dreh_wisch_ziel = NAN
	kf._dreh_wisch_wrap = NAN
	kf._eigen_steht = true


func _test_fast_swipe() -> void:
	DisplayServer.window_set_size(Vector2i(540, 1170))
	root.size = Vector2i(540, 1170)
	var kf: Variant = _make_kf()
	var dt := 1.0 / 30.0
	var faelle: Array = [
		[450.0, 20],
		[540.0, 20],
		[720.0, 20],
		[1080.0, 20],
		[-540.0, 20],
		[-720.0, 20],
	]
	for fall: Array in faelle:
		var spd: float = float(fall[0])
		var drag_f: int = int(fall[1])
		var step: float = spd * dt
		var soll_total: float = step * float(drag_f)
		var soll_final: float = wrapf(soll_total, -180.0, 180.0)
		_reset_dreh(kf, 0.0)
		var prev_w := 0.0
		var wrong_steps := 0
		var total_signed := 0.0
		var sgn := signf(spd)
		for i in (drag_f + 60):
			if i < drag_f:
				kf.kamera_drehen(step)
			kf._fokus_kamera(dt)
			var cur_w: float = kf.dreh_jetzt
			var dw := rad_to_deg(angle_difference(deg_to_rad(prev_w), deg_to_rad(cur_w)))
			total_signed += dw
			if dw * sgn < -0.1:
				wrong_steps += 1
			prev_w = cur_w
		var err_total := absf(total_signed - soll_total)
		var err_final := absf(rad_to_deg(angle_difference(deg_to_rad(kf.dreh_jetzt), deg_to_rad(soll_final))))
		_pruef(wrong_steps == 0 and err_total < 2.0 and err_final < 1.0,
			"Fast-Swipe %.0f°/s: total=%.1f° (soll %.1f°), wrong_steps=%d, final=%.1f° (soll %.1f°)" % [spd, total_signed, soll_total, wrong_steps, kf.dreh_jetzt, soll_final])

	# Ein-Frame-Wisch +360° darf nicht sofort auf 0° einrasten
	_reset_dreh(kf, 0.0)
	kf.kamera_drehen(360.0)
	_pruef(not kf.kamera_ruht(), "Ein-Frame-Wisch +360°: kamera_ruht()==false vor Ablauf")
	var prev1 := 0.0
	var wrong1 := 0
	var tot1 := 0.0
	for i in 80:
		kf._fokus_kamera(dt)
		var dw1 := rad_to_deg(angle_difference(deg_to_rad(prev1), deg_to_rad(kf.dreh_jetzt)))
		tot1 += dw1
		if dw1 < -0.1:
			wrong1 += 1
		prev1 = kf.dreh_jetzt
	_pruef(wrong1 == 0 and absf(tot1 - 360.0) < 2.0, "Ein-Frame-Wisch +360°: total=%.1f° wrong=%d" % [tot1, wrong1])

	# Direktes Setzen von dreh_spieler verwirft _dreh_wisch_ziel
	_reset_dreh(kf, 0.0)
	kf.kamera_drehen(200.0)
	kf.dreh_spieler = 10.0
	kf._fokus_kamera(dt)
	_pruef(is_nan(kf._dreh_wisch_ziel), "Direktes dreh_spieler-Setzen loescht _dreh_wisch_ziel")

	# Lager bleibt strikt in [-85, +85]
	kf.platz = "lager"
	kf._dreh_grenze_fuer = ""
	_reset_dreh(kf, 0.0)
	kf.kamera_drehen(500.0)
	_pruef(is_equal_approx(kf.dreh_spieler, 85.0) and is_nan(kf._dreh_wisch_ziel), "Lager klemmt weiter bei +85° ohne _dreh_wisch_ziel")
	kf.kamera_drehen(-500.0)
	_pruef(is_equal_approx(kf.dreh_spieler, -85.0) and is_nan(kf._dreh_wisch_ziel), "Lager klemmt weiter bei -85° ohne _dreh_wisch_ziel")

	kf.free()
	await process_frame


func _test_gang_3d() -> void:
	if not FileAccess.file_exists("res://kampf/daten/kampfort-hoehle-gang.bin"):
		print("K1_114_HOEHLENKAMERA ohne Hoehlen-Daten — 3D-Teil uebersprungen")
		return
	DisplayServer.window_set_size(Vector2i(540, 1170))
	root.size = Vector2i(540, 1170)
	OS.set_environment("ORT", "hoehle")
	OS.set_environment("PLATZ", "gang")
	OS.set_environment("EROEFFNUNG", "HERO_FIRST")
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "SPIDER"
	p.kerbe_an = true
	root.add_child(p)
	await process_frame
	p._start(7)
	var n := 0
	var kf: Variant = p.fight
	while n < 400 and (kf == null or kf.verhuellt or not kf.spieler_dran() or kf.figures.size() < 3):
		await process_frame
		kf = p.fight
		n += 1
	await process_frame
	var hl: Hoehlenlicht = kf.forest.get_node_or_null("Hoehlenlicht")
	_pruef(hl != null and hl._pfosten.size() >= 1, "gang 3D: Hoehlenlicht + Pfosten vorhanden")
	if hl != null and hl._pfosten.size() >= 1:
		var pe: Dictionary = hl._pfosten[0]
		var kn: Node3D = pe["node"]
		var pf_mats: Array = pe["mats"]
		_pruef(not pf_mats.is_empty(), "gang 3D: Pfosten-ShaderMaterial registriert")
		var soft_mid_seen := false
		var hidden_seen := false
		var full_at_0 := false
		var full_at_12 := false
		for deg_f: float in [0.0, 12.0, 48.0, 50.0, 74.0, 115.0, 120.0]:
			kf.dreh_jetzt = deg_f
			kf._drehen_anwenden()
			var fv := float((pf_mats[0] as ShaderMaterial).get_shader_parameter("wall_cut_pf_fade"))
			if is_equal_approx(deg_f, 0.0):
				full_at_0 = is_equal_approx(fv, 0.0) and kn.visible
			elif is_equal_approx(deg_f, 12.0):
				full_at_12 = is_equal_approx(fv, 0.0) and kn.visible
			elif fv > 0.05 and fv < 0.95 and kn.visible:
				soft_mid_seen = true
			elif fv >= 0.999 and not kn.visible:
				hidden_seen = true
		_pruef(full_at_0 and full_at_12, "gang 3D: Pfosten bei 0° und 12° voll sichtbar (fade=0.0)")
		_pruef(soft_mid_seen, "gang 3D: Pfosten zeigt weichen Zwischenwert (0.05 < pf_fade < 0.95, visible=true)")
		_pruef(hidden_seen, "gang 3D: Pfosten bei Verdeckung voll ausgeblendet (pf_fade=1.0, visible=false)")

		var balken_ok := 0
		var feld_ok := 0
		for e: Dictionary in hl._wand_mats:
			var sm: ShaderMaterial = e["mat"]
			var uy := float(sm.get_shader_parameter("wall_cut_unten_y"))
			if String(e["stoff"]) == "balken" and is_equal_approx(uy, 0.0):
				balken_ok += 1
			elif String(e["stoff"]) == "feldstein" and is_equal_approx(uy, 1.0):
				feld_ok += 1
		_pruef(balken_ok >= 1 and feld_ok >= 1, "gang 3D: wall_cut_unten_y balken=0.0 (%d), feldstein=1.0 (%d)" % [balken_ok, feld_ok])
	p.queue_free()
	if is_instance_valid(kf):
		kf.queue_free()
	await process_frame


func _lauf() -> void:
	_test_daten_und_shader()
	_test_vorwaerm_frames()
	await _test_fast_swipe()
	await _test_gang_3d()
	print("K1_114_HOEHLENKAMERA %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

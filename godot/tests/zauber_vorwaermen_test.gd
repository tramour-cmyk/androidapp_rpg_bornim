# Zauber-Vorwaermen (Bello 27.12., 14:50 (5), Fassung B aus vorschlag_vorwaermen.md):
# Prueft, dass die im Kampf verfuegbaren Zauber gestaffelt unter kampfort.verhuellt (Kampfblende)
# vorgewaermt werden, dass MISSILES (R2) auf allen drei Szenen ohne Light3D gedaempft ist (0 SCRIPT ERROR),
# und dass beim 1. Wurf von BANN_1, ARKAN_1, BLESS_1, RAYS_1 und BURNING_HANDS_1:
#   - headless (Dummy-Renderer, CI ohne GPU): Plan, Ablauf, Blenden-Sperre, Aufraeumen und Daempfung stimmen
#     (Pipeline-Kompilierungen und echte GPU-Framezeiten lassen sich headless NICHT messen!).
#   - unter GPU/Vulkan (--rendering-driver vulkan --rendering-method mobile):
#     * Kampfblende bleibt bis vorwaerm_fertig() blickdicht schwarz (edge_px == 0 ausserhalb Textspalte)
#     * 1. Wurf jedes Zaubers bleibt <= Bildzeit.DECKEL_MS (50,0 ms, res://skripte/bildzeit.gd)
#     * 0 SURFACE-Pipeline-Kompilierungen beim 1. Wurf aller 5 Zauber (plus FIRE_BOLT_1)
#     * 0 SPECIALIZATION-Kompilierungen bei BANN_1, ARKAN_1 (R2), BLESS_1; omni == 0 bei ARKAN_1 (R2)
# Aufruf headless: im Ordner godot mit --headless -s res://tests/zauber_vorwaermen_test.gd
# Aufruf Vulkan:   --rendering-driver vulkan --rendering-method mobile --resolution 1080x2340 -s res://tests/zauber_vorwaermen_test.gd [-- --zweiter-kampf]
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const KampfUi = preload("res://kampf/kampf_ui.gd")
const Grafik = preload("res://skripte/grafik.gd")

const ARTEN := ["CANVAS", "MESH", "SURFACE", "DRAW", "SPECIALIZATION"]
const SCHWELLE_MS: float = Bildzeit.DECKEL_MS
const ZAEHL_ZAUBER := ["BANN_1", "ARKAN_1", "BLESS_1", "RAYS_1", "BURNING_HANDS_1"]

var fehler := 0
var hat_gpu := false
var zweiter_kampf := false
var save_dir := ""


func _initialize() -> void:
	_lauf.call_deferred()


func _gut(ok: bool, text: String) -> void:
	print(("gut    " if ok else "FEHLER ") + text)
	if not ok:
		fehler += 1


func _pipe_zaehler() -> Dictionary:
	var z := {}
	for a: String in ARTEN:
		var c: int = ClassDB.class_get_integer_constant("Performance", "PIPELINE_COMPILATIONS_" + a)
		z[a] = int(Performance.get_monitor(c))
	return z


func _pipe_diff(a: Dictionary, b: Dictionary) -> Dictionary:
	var d := {}
	for k: String in ARTEN:
		d[k] = int(b[k]) - int(a[k])
	return d


func _pipe_str(d: Dictionary) -> String:
	var out := PackedStringArray()
	for k: String in ARTEN:
		var v: int = int(d.get(k, 0))
		if v != 0:
			out.append("%s+%d" % [k, v])
	return ",".join(out) if not out.is_empty() else "-"


func _count_omni(n: Node) -> int:
	var c := 0
	for l: Node in n.find_children("*", "OmniLight3D", true, false):
		if l is Node3D and (l as Node3D).is_visible_in_tree():
			c += 1
	return c


func _count_gp(n: Node) -> int:
	var c := 0
	for p: Node in n.find_children("*", "GPUParticles3D", true, false):
		if p is Node3D and (p as Node3D).is_visible_in_tree():
			c += 1
	return c


func _find_blende(kf: Node) -> Control:
	for n: Node in kf.find_children("*", "Control", true, false):
		if n is Kampfblende:
			return n as Control
	return null


func _check_blende_pixels(tag: String) -> Dictionary:
	var img: Image = root.get_texture().get_image()
	if img == null or img.is_empty():
		return {"ok": false, "edge_px": -1, "max_edge": -1}
	var w: int = img.get_width()
	var h: int = img.get_height()
	var edge_px := 0
	var max_edge := 0
	for y: int in range(0, h, 4):
		var in_band: bool = (y >= int(float(h) * 0.36) and y <= int(float(h) * 0.64))
		if in_band:
			continue
		for x: int in range(0, w, 4):
			var c: Color = img.get_pixel(x, y)
			var m: int = int(roundf(maxf(c.r, maxf(c.g, c.b)) * 255.0))
			if m > 0:
				edge_px += 1
				if m > max_edge:
					max_edge = m
	if save_dir != "":
		img.save_png(save_dir.path_join(tag + ".png"))
	return {"ok": edge_px == 0, "edge_px": edge_px, "max_edge": max_edge}


func _messen_frames(kf: Node, pfx: String, label: String, n_frames: int) -> Dictionary:
	var t_prev: int = Time.get_ticks_usec()
	var z_start: Dictionary = _pipe_zaehler()
	var z_prev: Dictionary = z_start
	var max_ms := 0.0
	var max_f := -1
	var over := 0
	var max_omni := 0
	var max_gp := 0
	var spikes := PackedStringArray()
	for f: int in n_frames:
		await process_frame
		var t_now: int = Time.get_ticks_usec()
		var ms: float = float(t_now - t_prev) / 1000.0
		t_prev = t_now
		var z_now: Dictionary = _pipe_zaehler()
		var fd: Dictionary = _pipe_diff(z_prev, z_now)
		z_prev = z_now
		var ol: int = _count_omni(kf)
		var gp: int = _count_gp(kf)
		max_omni = maxi(max_omni, ol)
		max_gp = maxi(max_gp, gp)
		if ms > max_ms:
			max_ms = ms
			max_f = f
		if ms > SCHWELLE_MS:
			over += 1
		var p_s: String = _pipe_str(fd)
		if ms > SCHWELLE_MS or p_s != "-":
			spikes.append("f%d=%.1f(%s)" % [f, ms, p_s])
	var tot: Dictionary = _pipe_diff(z_start, z_prev)
	print("%sSPELL %-16s max=%7.2f ms (f%02d) over%.0f=%d pipe=%-26s omni=%d gp=%2d spikes=[%s]" % [
		pfx, label, max_ms, max_f, SCHWELLE_MS, over, _pipe_str(tot), max_omni, max_gp, ", ".join(spikes)
	])
	return {"max_ms": max_ms, "max_f": max_f, "over": over, "pipe": tot, "omni": max_omni, "gp": max_gp}


func _pruefe_arkan_daempfung(ui: Node) -> void:
	var r2: PackedScene = KampfUi.arkan_r2()
	if r2 == null:
		print("  ARKAN_DAEMPFE uebersprungen: kein R2-Paket")
		return
	var tmp_root := Node3D.new()
	root.add_child(tmp_root)
	var p: Node = r2.instantiate()
	var cast_sz: Variant = p.get("cast_scene") if "cast_scene" in p else null
	var imp_sz: Variant = p.get("impact_scene") if "impact_scene" in p else null
	ui.call("_arkan_daempfen", p)
	_gut(p.find_children("*", "Light3D", true, false).is_empty(), "ARKAN projectile nach Daempfung: 0 Light3D")
	p.free()
	if cast_sz is PackedScene:
		var cfx: Node = (cast_sz as PackedScene).instantiate()
		ui.call("_arkan_daempfen", cfx)
		_gut(cfx.find_children("*", "Light3D", true, false).is_empty(), "ARKAN cast_scene nach Daempfung: 0 Light3D")
		cfx.free()
	if imp_sz is PackedScene:
		var imp: Node = (imp_sz as PackedScene).instantiate()
		if "autoplay" in imp:
			imp.set("autoplay", false)
		if "auto_free" in imp:
			imp.set("auto_free", false)
		tmp_root.add_child(imp)
		await process_frame
		# Nach _ready() enthaelt _light_energy bei StylizedProjectileFX die Light3D-Referenzen
		ui.call("_arkan_daempfen", imp)
		_gut(imp.find_children("*", "Light3D", true, false).is_empty(), "ARKAN impact_scene nach _ready()+Daempfung: 0 Light3D")
		var le_ok := true
		if "_light_energy" in imp:
			le_ok = (imp.get("_light_energy") as Dictionary).is_empty()
		_gut(le_ok, "ARKAN impact_scene _light_energy geleert vor play()")
		if imp.has_method("play"):
			imp.call("play")
			await process_frame
		imp.queue_free()
	tmp_root.queue_free()
	await process_frame


func _ein_kampf(pfx: String, pruefen: bool) -> void:
	seed(7)
	var tables: Dictionary = Tabellen.lade()
	var dice: Variant = Wuerfel.new(8)
	var skills := {}
	for s: Variant in tables.skills:
		skills[s.id] = s
	var monsters := {}
	for m: Variant in tables.monsters:
		monsters[m.id] = m
	var hs: Dictionary = tables.probe["FIGHTER"].hero
	var ms: Dictionary = tables.probe["WIZARD"].merc
	var party: Array = [
		Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hs.hero, int(hs.hp), hs.hero.second, skills),
		Mars.hero_fighter("merc", "PARTY", Vector2i(Mars.BACK, 0), ms.hero, int(ms.hp), ms.hero.second, skills),
	]
	var foes: Array = Aufruf.gegner("WOLVES", monsters, dice)
	var kf: Node = Kampfort.new()
	var t_setup0: int = Time.get_ticks_usec()
	if not kf.setup(party, foes, tables, {"potion": 2}, func(_o: Variant) -> void: pass, 7, {"blende": true, "eroeffnung": "NORMAL"}):
		_gut(false, pfx + "kf.setup fehlgeschlagen")
		return
	var wiz: Variant = kf.mars.fighters().filter(func(x: Variant) -> bool: return x.side == "PARTY" and x.hero != null and x.hero.cls == "WIZARD")[0]
	var foe: Variant = kf.mars.fighters().filter(func(x: Variant) -> bool: return x.side == "FOES")[0]
	for zid: String in ["Z_STRAHLEN", "Z_FAECHER", "Z_BEISTAND"]:
		if not (zid in wiz.zauber):
			wiz.zauber.append(zid)

	var z_before: Dictionary = _pipe_zaehler()
	root.add_child(kf)
	var ui: Node = kf.ui
	var hat_vorwaerm: bool = ui != null and ui.has_method("vorwaerm_fertig") and "vorwaerm_frames" in ui and "vorwaerm_ms" in ui and "vorwaerm_detail" in ui
	if pruefen:
		_gut(hat_vorwaerm, pfx + "kampf_ui stellt gestaffeltes Vorwaermen bereit")

	var kb_art := ""
	var offen_vor_fertig := false
	var pixel_ok := true
	var f_idx := 0
	var blende_frames := 0
	while kf.verhuellt and f_idx < 160:
		await process_frame
		f_idx += 1
		var kb: Control = _find_blende(kf)
		if kb != null:
			kb_art = String(kb.art_name)
			if hat_vorwaerm and not bool(ui.call("vorwaerm_fertig")):
				if kb.modulate.a < 0.999 or kb.gegangen:
					offen_vor_fertig = true
			if hat_gpu and pfx == "" and f_idx in [2, 3, 5]:
				var px: Dictionary = _check_blende_pixels("test_blende_f%02d" % f_idx)
				print("  PIXEL_CHECK f=%02d: %s" % [f_idx, str(px)])
				if not bool(px["ok"]):
					pixel_ok = false
		if kf.verhuellt:
			blende_frames += 1
		var fertig_jetzt: bool = (not hat_vorwaerm) or bool(ui.call("vorwaerm_fertig"))
		if kb != null and kf.verhuellt and fertig_jetzt and f_idx >= 12:
			kb.tippt = true

	var setup_bis_offen_ms: float = float(Time.get_ticks_usec() - t_setup0) / 1000.0
	var pipe_blende: Dictionary = _pipe_diff(z_before, _pipe_zaehler())
	var vw_ms: float = float(ui.get("vorwaerm_ms")) if hat_vorwaerm else -1.0
	var vw_f: int = int(ui.get("vorwaerm_frames")) if hat_vorwaerm else -1
	var vw_det: String = String(ui.get("vorwaerm_detail")) if hat_vorwaerm else ""
	print("%sBLENDE_LADEZEIT art=%s blende_frames=%d setup_bis_offen_ms=%.2f vorwaerm_ms=%.2f vorwaerm_frames=%d detail=[%s] pipe=[%s]" % [
		pfx, kb_art, blende_frames, setup_bis_offen_ms, vw_ms, vw_f, vw_det, _pipe_str(pipe_blende)
	])
	if pruefen and hat_vorwaerm:
		_gut(not offen_vor_fertig, pfx + "Kampfblende bleibt bis vorwaerm_fertig() blickdicht")
		_gut(bool(ui.call("vorwaerm_fertig")) and vw_f >= 1, pfx + "Vorwaermen unter Blende abgeschlossen (%d Frames)" % vw_f)
		_gut(vw_det.contains("TAFEL"), pfx + "Plan enthaelt TAFEL")
		_gut(vw_det.contains("WARD"), pfx + "Plan enthaelt WARD")
		if KampfUi.arkan_r2() != null:
			_gut(vw_det.contains("MISSILES_R2_PROJ") and vw_det.contains("PAUSE") and vw_det.contains("MISSILES_R2_SUB"), pfx + "Plan enthaelt gestaffelte MISSILES_R2-Schritte mit PAUSE")
		var wfig: Node = kf.figures[wiz.id]
		if OS.get_environment("FX_AUS") == "":
			if wfig.kann_zauber_cast("RAYS"):
				_gut(vw_det.contains("VFX_RAYS"), pfx + "Plan enthaelt VFX_RAYS")
			if wfig.kann_zauber_cast("BURNING_HANDS"):
				_gut(vw_det.contains("VFX_BURNING_HANDS"), pfx + "Plan enthaelt VFX_BURNING_HANDS")
		if hat_gpu and pfx == "":
			_gut(pixel_ok, pfx + "0 Aufblitzen unter Kampfblende (edge_px == 0)")
		if ui.has_method("_arkan_daempfen"):
			await _pruefe_arkan_daempfung(ui)

	kf.playing = true
	kf.busy = false
	for _i: int in 12:
		await process_frame

	var r2_da: bool = KampfUi.arkan_r2() != null
	print("%sINFO r2=%s RAYS_3d=%s BH_3d=%s grafik=%s TrefferFx=%s" % [
		pfx, str(r2_da),
		str(kf.figures[wiz.id].kann_zauber_cast("RAYS")),
		str(kf.figures[wiz.id].kann_zauber_cast("BURNING_HANDS")),
		Grafik.name_stufe(Grafik.aktiv, true), str(TrefferFx.aktiv())
	])

	var res: Dictionary = {}
	kf.shown.gute[wiz.id] = ["WARD"]
	res["BANN_1"] = await _messen_frames(kf, pfx, "BANN_1", 20)
	kf.shown.gute.erase(wiz.id)
	for _i: int in 10:
		await process_frame

	ui.call("cast", "MISSILES", wiz.id, foe.id, false, false)
	res["ARKAN_1"] = await _messen_frames(kf, pfx, "ARKAN_1", 45)
	for _i: int in 15:
		await process_frame

	ui.call("cast", "BLESS", wiz.id, wiz.id, false, false)
	res["BLESS_1"] = await _messen_frames(kf, pfx, "BLESS_1", 36)
	for _i: int in 12:
		await process_frame

	ui.call("cast", "FIRE_BOLT", wiz.id, foe.id, false, false)
	res["FIRE_BOLT_1"] = await _messen_frames(kf, pfx, "FIRE_BOLT_1", 36)
	for _i: int in 12:
		await process_frame

	ui.call("cast", "RAYS", wiz.id, foe.id, false, false)
	res["RAYS_1"] = await _messen_frames(kf, pfx, "RAYS_1", 36)
	for _i: int in 12:
		await process_frame

	ui.call("cast", "BURNING_HANDS", wiz.id, foe.id, false, false)
	res["BURNING_HANDS_1"] = await _messen_frames(kf, pfx, "BURNING_HANDS_1", 36)
	for _i: int in 12:
		await process_frame

	if pruefen and hat_gpu:
		for name: String in ZAEHL_ZAUBER:
			var r: Dictionary = res[name]
			var ms_max: float = float(r["max_ms"])
			var surf: int = int((r["pipe"] as Dictionary).get("SURFACE", 0))
			var spec: int = int((r["pipe"] as Dictionary).get("SPECIALIZATION", 0))
			var ol: int = int(r["omni"])
			_gut(ms_max <= SCHWELLE_MS, "%s%s max %.2f ms <= %.1f ms (Bildzeit.DECKEL_MS)" % [pfx, name, ms_max, SCHWELLE_MS])
			_gut(surf == 0, "%s%s SURFACE-Kompilierungen == 0 (ist %d)" % [pfx, name, surf])
			if name in ["BANN_1", "BLESS_1"] or (name == "ARKAN_1" and r2_da):
				_gut(spec == 0, "%s%s SPEC-Kompilierungen == 0 (ist %d)" % [pfx, name, spec])
			if name == "ARKAN_1" and r2_da:
				_gut(ol == 0, "%sARKAN_1 OmniLight3D == 0 (ist %d)" % [pfx, ol])
		var fb: Dictionary = res["FIRE_BOLT_1"]
		_gut(int((fb["pipe"] as Dictionary).get("SURFACE", 0)) == 0, "%sFIRE_BOLT_1 SURFACE-Kompilierungen == 0 (ist %d)" % [pfx, int((fb["pipe"] as Dictionary).get("SURFACE", 0))])

	if is_instance_valid(kf):
		kf.queue_free()
	for _i: int in 8:
		await process_frame


func _lauf() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a == "--zweiter-kampf":
			zweiter_kampf = true
	save_dir = OS.get_environment("SAVE_DIR")
	Grafik.zwang = Grafik.NIEDRIG
	Grafik.aktiv = Grafik.NIEDRIG
	var win_sz := Vector2i(1080, 2340)
	DisplayServer.window_set_size(win_sz)
	root.size = win_sz
	hat_gpu = DisplayServer.get_name() != "headless" and RenderingServer.get_rendering_device() != null
	if hat_gpu:
		print("ZAUBERVORWAERMEN GPU: %s / %s" % [RenderingServer.get_video_adapter_name(), DisplayServer.get_name()])
	else:
		print("ZAUBERVORWAERMEN HINWEIS: headless (ohne GPU/Vulkan) — prueft Plan, Ablauf, Blenden-Sperre und Daempfung; Pipeline-Kompilierungen und Framezeiten nur unter GPU/Vulkan aussagekraeftig")
	print("ZAUBERVORWAERMEN user_data_dir=%s pipeline_ablage=[%s]" % [OS.get_user_data_dir(), PipelineAblage.befund()])

	await _ein_kampf("", true)
	if zweiter_kampf:
		print("ZAUBERVORWAERMEN === ZWEITER KAMPF (WARM, SELBE SITZUNG) ===")
		print("ZAUBERVORWAERMEN pipeline_ablage_vor_2=[%s]" % PipelineAblage.befund())
		await _ein_kampf("KAMPF2_", true)

	print("ZAUBERVORWAERMEN %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

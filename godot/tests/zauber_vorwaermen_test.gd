# Weg B: Zauber-Vorwaermen im Gebiets-Ladebild (Bello 28.12., 08:19):
# Prueft:
#   - kampfblende.gd besitzt KEIN warte_auf (+0,00 s in der Kampfblende, Tippen sofort frei).
#   - Reine Nahkampf-Gruppe (Wachsoldat ohne Magier-Soeldner) erzeugt 0 Vorwaerm-Schritte (+0,00 s).
#   - Zauber-Gruppe (Zauberlehrling / FIGHTER+WIZARD) waermt gestaffelt im Ladebild (SubViewport,
#     1 kleines Stueck je Bild, Ladeglut aktiv); zweiter Aufruf in derselben Sitzung = 0 Schritte.
#   - Spielstand-Laden mitten im Gebiet (waerme_spielstand) deckt den direkten Kampfeinstieg ab.
#   - Arkanpfeil (MISSILES R2) behaelt in allen 3 Szenen seine OmniLight3D wie auf origin/main.
#   - Unter GPU/Vulkan (--rendering-driver vulkan --rendering-method mobile):
#     * 1. Wurf von BANN_1, ARKAN_1, BLESS_1, RAYS_1, BURNING_HANDS_1 <= Bildzeit.DECKEL_MS (50,0 ms)
#     * 0 SURFACE-Kompilierungen beim 1. Wurf (inkl. FIRE_BOLT_1)
#     * 0 SPECIALIZATION-Kompilierungen bei BANN_1, ARKAN_1 (R2), BLESS_1; omni >= 1 bei ARKAN_1 (R2)
# Aufruf headless: im Ordner godot mit --headless -s res://tests/zauber_vorwaermen_test.gd
# Aufruf Vulkan:   --rendering-driver vulkan --rendering-method mobile --resolution 1080x1920 -s res://tests/zauber_vorwaermen_test.gd
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const KampfUi = preload("res://kampf/kampf_ui.gd")
const Figur = preload("res://kampf/figur.gd")
const Grafik = preload("res://skripte/grafik.gd")
const ZauberVorwaermer = preload("res://kampf/zauber_vorwaermer.gd")

const ARTEN := ["CANVAS", "MESH", "SURFACE", "DRAW", "SPECIALIZATION"]
const SCHWELLE_MS: float = Bildzeit.DECKEL_MS
const ZAEHL_ZAUBER := ["BANN_1", "ARKAN_1", "BLESS_1", "RAYS_1", "BURNING_HANDS_1"]
const TEST_PLATZ := 4

var fehler := 0
var hat_gpu := false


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


func _messen_frames(kf: Node, label: String, n_frames: int) -> Dictionary:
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
	print("SPELL %-16s max=%7.2f ms (f%02d) over%.0f=%d pipe=%-26s omni=%d gp=%2d spikes=[%s]" % [
		label, max_ms, max_f, SCHWELLE_MS, over, _pipe_str(tot), max_omni, max_gp, ", ".join(spikes)
	])
	return {"max_ms": max_ms, "max_f": max_f, "over": over, "pipe": tot, "omni": max_omni, "gp": max_gp}


func _pruefe_arkan_lichter() -> void:
	var r2: PackedScene = KampfUi.arkan_r2()
	if r2 == null:
		print("  ARKAN_LICHTER uebersprungen: kein R2-Paket")
		return
	var tmp_root := Node3D.new()
	root.add_child(tmp_root)
	var p: Node = r2.instantiate()
	var cast_sz: Variant = p.get("cast_scene") if "cast_scene" in p else null
	var imp_sz: Variant = p.get("impact_scene") if "impact_scene" in p else null
	_gut(not p.find_children("*", "OmniLight3D", true, false).is_empty(), "ARKAN projectile behaelt OmniLight3D (wie main)")
	p.free()
	if cast_sz is PackedScene:
		var cfx: Node = (cast_sz as PackedScene).instantiate()
		_gut(not cfx.find_children("*", "OmniLight3D", true, false).is_empty(), "ARKAN cast_scene behaelt OmniLight3D (wie main)")
		cfx.free()
	if imp_sz is PackedScene:
		var imp: Node = (imp_sz as PackedScene).instantiate()
		if "autoplay" in imp:
			imp.set("autoplay", false)
		if "auto_free" in imp:
			imp.set("auto_free", false)
		tmp_root.add_child(imp)
		await process_frame
		_gut(not imp.find_children("*", "OmniLight3D", true, false).is_empty(), "ARKAN impact_scene behaelt OmniLight3D (wie main)")
		if imp.has_method("play"):
			imp.call("play")
			await process_frame
		imp.queue_free()
	tmp_root.queue_free()
	await process_frame


func _lauf() -> void:
	Grafik.zwang = Grafik.NIEDRIG
	Grafik.aktiv = Grafik.NIEDRIG
	var win_sz := Vector2i(1080, 1920)
	DisplayServer.window_set_size(win_sz)
	root.size = win_sz
	hat_gpu = DisplayServer.get_name() != "headless" and RenderingServer.get_rendering_device() != null
	if hat_gpu:
		print("ZAUBERVORWAERMEN GPU: %s / %s" % [RenderingServer.get_video_adapter_name(), DisplayServer.get_name()])
	else:
		print("ZAUBERVORWAERMEN HINWEIS: headless (ohne GPU/Vulkan) — prueft Plan, Ablauf, 0 warte_auf, Nahkampf-Skip, Spielstand-Laden und Licht-Erhalt")
	print("ZAUBERVORWAERMEN user_data_dir=%s pipeline_ablage=[%s]" % [OS.get_user_data_dir(), PipelineAblage.befund()])

	ZauberVorwaermer.reset_cache()
	var lb_arr: Array = Ladebild.blende("Flüsterwald", "")
	var lb: Control = lb_arr[0] as Control
	root.add_child(lb)
	await process_frame

	# 1. Reine Nahkampf-Gruppe ohne Magier -> 0 Schritte (+0,00 s)
	var krieger: BrsHeld = BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat")
	krieger.voll()
	await ZauberVorwaermer.waerme_held(lb, krieger)
	_gut(ZauberVorwaermer.letzte_schritte == 0 and ZauberVorwaermer.letzter_plan == "", "Nahkampf-Gruppe (Wachsoldat) erzeugt 0 Vorwaerm-Schritte")

	# 2. Spielstand-Laden mitten im Gebiet (Magier) -> waermt im Ladebild vor
	var z_save := Zustand.new()
	var magier_save: BrsHeld = BrsHeld.fuer_spiel("Maren", "Mensch", "Zauberlehrling")
	magier_save.voll()
	Spielstand.platz = TEST_PLATZ
	Spielstand.speichere(z_save, magier_save, {"karte": "forest", "x": 9, "y": 29, "blick": "UP"})
	var z_vw0: Dictionary = _pipe_zaehler()
	await ZauberVorwaermer.waerme_spielstand(lb, TEST_PLATZ)
	var z_vw1: Dictionary = _pipe_zaehler()
	Spielstand.loesche(TEST_PLATZ)
	print("LADEBILD_VW_SAVE schritte=%d ms=%.2f max_frame_ms=%.2f plan=[%s] pipe=[%s]" % [
		ZauberVorwaermer.letzte_schritte, ZauberVorwaermer.letzte_ms, ZauberVorwaermer.letztes_max_ms,
		ZauberVorwaermer.letzter_plan, _pipe_str(_pipe_diff(z_vw0, z_vw1))
	])
	_gut(ZauberVorwaermer.letzte_schritte >= 1, "Spielstand-Laden mit Zauberlehrling waermt im Ladebild vor (%d Schritte)" % ZauberVorwaermer.letzte_schritte)
	_gut(ZauberVorwaermer.letzter_plan.contains("TAFEL"), "Plan (Spielstand) enthaelt TAFEL")
	_gut(ZauberVorwaermer.letzter_plan.contains("WARD"), "Plan (Spielstand) enthaelt WARD")
	if KampfUi.arkan_r2() != null:
		_gut(ZauberVorwaermer.letzter_plan.contains("arcane_projectile#") and ZauberVorwaermer.letzter_plan.contains("PAUSE") and ZauberVorwaermer.letzter_plan.contains("M_L1:"), "Plan (Spielstand) enthaelt gestaffelte R2-Einzelstuecke, PAUSE und M_L1")

	# 3. Zweites Laden derselben Gruppe -> 0 Schritte (Sitzungs-Cache)
	await ZauberVorwaermer.waerme_held(lb, magier_save)
	_gut(ZauberVorwaermer.letzte_schritte == 0, "Zweites Ladebild mit denselben Zaubern erzeugt 0 Schritte (Cache)")

	# 4. Zusaetzliche Zauber fuer vollen Kampftest (inkl. RAYS, BURNING_HANDS, BLESS) vorwaermen
	var extra_z: Array[String] = ["Z_BANN", "Z_FUNKEN", "Z_ARKAN", "Z_STRAHLEN", "Z_FAECHER", "Z_BEISTAND"]
	var z_vw2: Dictionary = _pipe_zaehler()
	await ZauberVorwaermer.waerme_zauber_liste(lb, extra_z)
	var z_vw3: Dictionary = _pipe_zaehler()
	print("LADEBILD_VW_EXTRA schritte=%d ms=%.2f max_frame_ms=%.2f plan=[%s] pipe=[%s]" % [
		ZauberVorwaermer.letzte_schritte, ZauberVorwaermer.letzte_ms, ZauberVorwaermer.letztes_max_ms,
		ZauberVorwaermer.letzter_plan, _pipe_str(_pipe_diff(z_vw2, z_vw3))
	])
	_gut(not ZauberVorwaermer.letzter_plan.contains("TAFEL") and not ZauberVorwaermer.letzter_plan.contains("WARD"), "Plan (Extra) ueberspringt bereits gewaermte TAFEL/WARD (Cache)")
	if OS.get_environment("FX_AUS") == "":
		if not Figur.zauber_cast_daten("RAYS").is_empty():
			_gut(ZauberVorwaermer.letzter_plan.contains("VFX_RAYS"), "Plan (Extra) enthaelt VFX_RAYS")
		if not Figur.zauber_cast_daten("BURNING_HANDS").is_empty():
			_gut(ZauberVorwaermer.letzter_plan.contains("VFX_BURNING_HANDS"), "Plan (Extra) enthaelt VFX_BURNING_HANDS")

	lb.queue_free()
	await process_frame

	# 5. Kampftest nach Ladebild-Vorwaermen (ohne warte_auf in Kampfblende)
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
	if not kf.setup(party, foes, tables, {"potion": 2}, func(_o: Variant) -> void: pass, 7, {"blende": true, "eroeffnung": "NORMAL"}):
		_gut(false, "kf.setup fehlgeschlagen")
		quit(1)
		return
	var wiz: Variant = kf.mars.fighters().filter(func(x: Variant) -> bool: return x.side == "PARTY" and x.hero != null and x.hero.cls == "WIZARD")[0]
	var foe: Variant = kf.mars.fighters().filter(func(x: Variant) -> bool: return x.side == "FOES")[0]
	for zid: String in ["Z_STRAHLEN", "Z_FAECHER", "Z_BEISTAND"]:
		if not (zid in wiz.zauber):
			wiz.zauber.append(zid)

	root.add_child(kf)
	var ui: Node = kf.ui
	await process_frame
	var kb: Control = _find_blende(kf)
	_gut(kb != null and not ("warte_auf" in kb), "Kampfblende hat KEIN warte_auf (Tippen bleibt sofort frei)")
	if kb != null:
		kb.tippt = true
	var f_idx := 0
	while kf.verhuellt and f_idx < 120:
		await process_frame
		f_idx += 1
	_gut(not kf.verhuellt, "Kampfblende oeffnet nach Tippen sofort (%d Frames)" % f_idx)
	await _pruefe_arkan_lichter()

	kf.playing = true
	kf.busy = false
	for _i: int in 12:
		await process_frame

	var r2_da: bool = KampfUi.arkan_r2() != null
	print("INFO r2=%s RAYS_3d=%s BH_3d=%s grafik=%s TrefferFx=%s" % [
		str(r2_da),
		str(kf.figures[wiz.id].kann_zauber_cast("RAYS")),
		str(kf.figures[wiz.id].kann_zauber_cast("BURNING_HANDS")),
		Grafik.name_stufe(Grafik.aktiv, true), str(TrefferFx.aktiv())
	])

	var res: Dictionary = {}
	kf.shown.gute[wiz.id] = ["WARD"]
	res["BANN_1"] = await _messen_frames(kf, "BANN_1", 20)
	kf.shown.gute.erase(wiz.id)
	for _i: int in 10:
		await process_frame

	ui.call("cast", "MISSILES", wiz.id, foe.id, false, false)
	res["ARKAN_1"] = await _messen_frames(kf, "ARKAN_1", 45)
	for _i: int in 15:
		await process_frame

	ui.call("cast", "BLESS", wiz.id, wiz.id, false, false)
	res["BLESS_1"] = await _messen_frames(kf, "BLESS_1", 36)
	for _i: int in 12:
		await process_frame

	ui.call("cast", "FIRE_BOLT", wiz.id, foe.id, false, false)
	res["FIRE_BOLT_1"] = await _messen_frames(kf, "FIRE_BOLT_1", 36)
	for _i: int in 12:
		await process_frame

	ui.call("cast", "RAYS", wiz.id, foe.id, false, false)
	res["RAYS_1"] = await _messen_frames(kf, "RAYS_1", 36)
	for _i: int in 12:
		await process_frame

	ui.call("cast", "BURNING_HANDS", wiz.id, foe.id, false, false)
	res["BURNING_HANDS_1"] = await _messen_frames(kf, "BURNING_HANDS_1", 36)
	for _i: int in 12:
		await process_frame

	if hat_gpu:
		for name: String in ZAEHL_ZAUBER:
			var r: Dictionary = res[name]
			var ms_max: float = float(r["max_ms"])
			var surf: int = int((r["pipe"] as Dictionary).get("SURFACE", 0))
			var spec: int = int((r["pipe"] as Dictionary).get("SPECIALIZATION", 0))
			var ol: int = int(r["omni"])
			_gut(ms_max <= SCHWELLE_MS, "%s max %.2f ms <= %.1f ms (Bildzeit.DECKEL_MS)" % [name, ms_max, SCHWELLE_MS])
			_gut(surf == 0, "%s SURFACE-Kompilierungen == 0 (ist %d)" % [name, surf])
			if name in ["BANN_1", "BLESS_1"] or (name == "ARKAN_1" and r2_da):
				_gut(spec == 0, "%s SPEC-Kompilierungen == 0 (ist %d)" % [name, spec])
			if name == "ARKAN_1" and r2_da:
				_gut(ol >= 1, "ARKAN_1 OmniLight3D aktiv >= 1 (ist %d)" % ol)
		var fb: Dictionary = res["FIRE_BOLT_1"]
		_gut(int((fb["pipe"] as Dictionary).get("SURFACE", 0)) == 0, "FIRE_BOLT_1 SURFACE-Kompilierungen == 0 (ist %d)" % int((fb["pipe"] as Dictionary).get("SURFACE", 0)))

	if is_instance_valid(kf):
		kf.queue_free()
	for _i: int in 8:
		await process_frame

	print("ZAUBERVORWAERMEN %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

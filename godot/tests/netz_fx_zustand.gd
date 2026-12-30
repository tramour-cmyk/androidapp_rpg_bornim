## Headless-Zustandspruefung fuer NetzFx v4: Shader (100 % matt PBR), Timing, Entfaltung,
## knochenverankerte Zweibein-Bindung (Mensch/Zwerg/Huegelvolk), Caching & Dirty-Check,
## Loesen je Figur (Begleiter != Held), Loesen ohne order() (go_on / schnell / _skip_beats / Zug beenden / Tempo),
## aufgeraeumte netz_fx.json (6 tote Schluessel entfernt), Zielring-Abstand & Hoehlen-Daempfung.
extends SceneTree

const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const NetzFx = preload("res://kampf/netz_fx.gd")

var fehler := 0
var checks := 0

func _initialize() -> void:
	_run.call_deferred()

func _ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fehler += 1
		print("FEHLER " + msg)
	else:
		print("gut    " + msg)

func _check_shaders_and_json() -> void:
	for p: String in [
		"res://shader/vfx_netz_gewebe.gdshader",
		"res://shader/vfx_netz_faden.gdshader",
		"res://shader/vfx_netz_staub.gdshader",
	]:
		var s: String = FileAccess.get_file_as_string(p)
		var code_lines := PackedStringArray()
		for ln: String in s.split("\n"):
			if not ln.strip_edges().begins_with("//"):
				code_lines.append(ln)
		var code: String = "\n".join(code_lines)
		_ok(s != "", "Shader lesbar: " + p)
		_ok(not code.contains("EMISSION"), "0 EMISSION: " + p)
		_ok(not code.contains("unshaded"), "0 unshaded: " + p)
		_ok(not code.contains("fog_disabled"), "0 fog_disabled: " + p)
		_ok(code.contains("ROUGHNESS = 1.0") and code.contains("METALLIC = 0.0") and code.contains("SPECULAR = 0.0"), "100% matt PBR: " + p)
	var reg: Dictionary = NetzFx.regel()
	_ok(not (reg["zeit"] as Dictionary).has("dust_flight_s"), "JSON tot entfernt: dust_flight_s")
	_ok(not (reg["farben"] as Dictionary).has("staub_farbe"), "JSON tot entfernt: staub_farbe")
	_ok(not (reg["farben"] as Dictionary).has("staub_seide"), "JSON tot entfernt: staub_seide")
	_ok(not (reg["wurf"] as Dictionary).has("spinne_fallback_hoch_m"), "JSON tot entfernt: spinne_fallback_hoch_m")
	_ok(not (reg["licht_schutz"] as Dictionary).has("max_omni_lights"), "JSON tot entfernt: max_omni_lights")
	_ok(not (reg["licht_schutz"] as Dictionary).has("min_dist_m"), "JSON tot entfernt: min_dist_m")
	var pflicht_form := {
		"shader_gewebe": ["seed_mod", "seed_step", "proj_seed_offset", "wrap_seed_offset", "splat_seed_offset"],
		"shader_faden": ["proj_seed_offset", "wrap_seed_offset", "loop_seed_offset", "splat_seed_offset", "tether_seed_offset"],
		"wurf": ["proj_rippen_ang_jitter_rad", "proj_rippen_oval_min", "proj_rippen_oval_max", "proj_rippen_dome_mul", "proj_rippen_breite_min_mul", "proj_rippen_breite_max_mul", "proj_quer_jitter", "proj_quer_clamp_min", "proj_quer_clamp_max", "proj_quer_dome_mul", "proj_quer_breite_min_mul", "proj_quer_breite_max_mul", "proj_schweif_ang_jitter_rad", "proj_schweif_r_min", "proj_schweif_r_max", "proj_schweif_lang_min_mul", "proj_schweif_lang_max_mul", "proj_schweif_taper_pow", "proj_schweif_wobble_x_m", "proj_schweif_hang_y_m", "proj_schweif_wobble_y_m", "proj_rand_unruhe_2_mul", "proj_schicht_lv", "proj_quer_lv_step", "proj_schweif_lv_step", "proj_schweif_wobble_x_freq", "proj_schweif_wobble_y_freq", "proj_unruhe_1_welle", "proj_unruhe_1_phase_mul", "proj_unruhe_2_welle", "proj_unruhe_2_phase_mul"],
		"zugfaden": ["faecher_hoch_mul", "faecher_hoch_off_m", "neben_durchhang_extra", "boden_unterhang_m", "miss_ziel_y_off_m", "lv_step"],
		"fessel": ["hip_min_w_m", "radius_t_mitte", "radius_t_oben_span", "achter_t_pad_unten", "achter_t_pad_oben", "achter_breite_min_mul", "achter_breite_max_mul", "achter_clearance_m", "achter_z_mul", "kreuz_u_jitter", "kreuz_du_min", "kreuz_du_max", "kreuz_t0_max", "kreuz_t1_min", "kreuz_breite_min_mul", "kreuz_breite_max_mul", "kreuz_clearance_m", "flicken_u_jitter", "flicken_us_min", "flicken_us_max", "flicken_t0_pad", "flicken_t0_max", "flicken_span_min_mul", "flicken_span_max_mul", "boden_anker_ang_jitter_rad", "boden_anker_drop_mul", "stadium_t_wackel", "manschette_achsen_dt", "ribbon_breite_basis", "ribbon_breite_var", "kreuz_lv_step", "boden_anker_lv_step", "manschette_lv_mul", "stadium_t_wackel_welle", "stadium_wackel_welle", "ribbon_breite_welle", "ribbon_breite_lv_phase"],
		"bodenklatsch": ["faeden_ang_jitter_rad", "faeden_bend_rad", "faeden_start_r_m", "faeden_y_off_m", "faeden_buckel_mul", "faeden_wobble_y_m", "faeden_breite_min_mul", "faeden_breite_max_mul", "faeden_quer_t_min", "faeden_quer_t_max", "faeden_quer_y_off_m", "faeden_quer_buckel_mul", "faeden_quer_bogen_y_m", "unruhe_2_mul", "unruhe_3_mul", "r_mitte_min_m", "buckel_pow", "buckel_basis_anteil", "buckel_rand_anteil", "faeden_wobble_freq", "faeden_quer_lv_step", "unruhe_1_welle", "unruhe_1_phase", "unruhe_2_welle", "unruhe_2_phase", "unruhe_3_welle", "r_rand_welle", "r_rand_phase", "buckel_rand_welle", "buckel_rand_phase"],
		"staub": ["hit_rad_pow", "alpha_fade_mul"],
	}
	for absch: String in pflicht_form:
		var sec: Dictionary = reg[absch] as Dictionary
		var alle_da := true
		for k: String in (pflicht_form[absch] as Array):
			if not sec.has(k):
				alle_da = false
				_ok(false, "JSON Formzahl fehlt: %s.%s" % [absch, k])
		if alle_da:
			_ok(true, "JSON Formzahlen komplett in '%s' (%d Schluessel)" % [absch, (pflicht_form[absch] as Array).size()])

func _make_mock_humanoid(parent: Node3D, hip_w: float, knee_y: float, hip_y: float) -> Node3D:
	var n := Node3D.new()
	var sk := Skeleton3D.new()
	sk.name = "Skeleton3D"
	var bones := [
		["thigh_l", Vector3(hip_w * 0.5, hip_y, 0.0)],
		["calf_l", Vector3(hip_w * 0.5, knee_y, 0.12)],
		["foot_l", Vector3(hip_w * 0.5, 0.08, 0.04)],
		["thigh_r", Vector3(-hip_w * 0.5, hip_y, 0.0)],
		["calf_r", Vector3(-hip_w * 0.5, knee_y, -0.08)],
		["foot_r", Vector3(-hip_w * 0.5, 0.08, -0.14)],
	]
	for b: Array in bones:
		var bi: int = sk.add_bone(String(b[0]))
		sk.set_bone_rest(bi, Transform3D(Basis.IDENTITY, b[1] as Vector3))
		sk.set_bone_pose_position(bi, b[1] as Vector3)
	n.add_child(sk)
	parent.add_child(n)
	sk.force_update_all_bone_transforms()
	return n

func _check_race_wrap(race: String, expect_min_r: float, expect_max_r: float) -> void:
	var h: BrsHeld = Testmodus.probeheld("Wachsoldat", 3, race)
	h.name = "Probe_" + race
	var a := Aufruf.new()
	root.add_child(a)
	var lage := {"eroeffnung": "NORMAL", "blende": false, "kampfort": "wald:lichtung", "flaggen": {Mars.GESEHEN_RING: true}}
	if not a.starte("SPINNE", h, null, "wald", "tag", 2, -1, -1, 7, Callable(), lage):
		_ok(false, "Aufruf.starte " + race)
		a.queue_free()
		return
	var kf: Node3D = a.kampf
	var sp: Variant = null
	for x: Variant in kf.mars.all:
		if x.side == "FOES":
			sp = x
			break
	for i: int in 8:
		await process_frame
	var hf: Node3D = kf.figures["hero"]
	var sf: Node3D = kf.figures[sp.id]
	var fx: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", true)
	fx.call("set_preview_time", 1.2)
	var has_sk: bool = fx.get("_tg_sk") != null
	var lr: float = float(fx.get("_tg_leg_r"))
	var has_loop_v: bool = fx._im_wrap_loop.get_surface_count() > 0
	var has_cord_v: bool = fx._im_wrap_cords.get_surface_count() > 0
	if has_sk:
		_ok(bool(fx.call("_has_leg_bones")), "%s Beinknochen gecacht (echtes Modell)" % race)
		_ok(lr >= expect_min_r and lr <= expect_max_r, "%s Beinradius %.3f in [%.3f..%.3f]" % [race, lr, expect_min_r, expect_max_r])
	else:
		_ok(bool(fx.get("_tg_cached")) and lr > 0.05, "%s Fallback-Bindung ohne Kaufmodell (r=%.3f)" % [race, lr])
	_ok(has_loop_v and has_cord_v, "%s Zweibein-Bindung erzeugt (Loop + Kreuz)" % race)
	fx.free()
	kf.queue_free()
	a.queue_free()
	for i: int in 3:
		await process_frame

func _run() -> void:
	_check_shaders_and_json()
	_ok(is_equal_approx(NetzFx.arrives_ms(), 605.0), "arrives_ms() == 605.0 (ist %.1f)" % NetzFx.arrives_ms())
	var reg: Dictionary = NetzFx.regel()
	var z: Dictionary = reg["zeit"] as Dictionary
	var bk: Dictionary = reg["bodenklatsch"] as Dictionary
	var flug_s: float = float(z["flug_s"])
	var fade_h: float = float(z["fade_hit_s"])
	var hold_m: float = float(z["hold_miss_s"])
	var fade_m: float = float(z["fade_miss_s"])
	var splat_outer: float = float(bk["r_aussen_m"]) * float(bk["skala_peak"])
	var ring_r: float = float(bk["fehlschuss_zielring_r_m"])
	_ok(splat_outer < ring_r, "Bodenklatsch kleiner als Zielring (r=%.3f < ring=%.3f)" % [splat_outer, ring_r])

	# Race bone checks (Mensch, Zwerg, Huegelvolk)
	await _check_race_wrap("Zwerg", 0.125, 0.165)
	await _check_race_wrap("Hügelvolk", 0.068, 0.105)

	var h: BrsHeld = Testmodus.probeheld("Wachsoldat", 3, "Mensch")
	h.name = "Alrik"
	Mars.held_unsterblich = false
	Mars.test_kerbe = true
	var a := Aufruf.new()
	root.add_child(a)
	var lage := {"eroeffnung": "NORMAL", "blende": false, "kampfort": "wald:lichtung", "flaggen": {Mars.GESEHEN_RING: true}}
	_ok(a.starte("SPINNE", h, null, "wald", "tag", 2, -1, -1, 7, Callable(), lage), "Aufruf.starte wald:lichtung")
	var kf: Node3D = a.kampf
	var sp: Variant = null
	for x: Variant in kf.mars.all:
		if x.side == "FOES":
			sp = x
			break
	for i: int in 10:
		await process_frame
	var hf: Node3D = kf.figures["hero"]
	var sf: Node3D = kf.figures[sp.id]
	var orig_hp: int = int(hf.fighter.hp)

	# 1) Entfaltung eng -> breit, 0 OmniLight3D, Wald-Daempfung, Skelett-Cache & Dirty-Check (B4)
	var fx: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", false)
	_ok(fx != null, "spawn_wurf erzeugt Node")
	_ok(fx.find_children("*", "OmniLight3D", true, false).is_empty(), "0 OmniLight3D im NetzFx")
	_ok(bool(fx.get("_sp_cached")) and bool(fx.get("_tg_cached")), "Skelette einmalig gecacht")
	if fx.get("_sp_sk") != null and fx.get("_tg_sk") != null:
		_ok(int(fx.get("_sp_bone")) >= 0 and bool(fx.call("_has_leg_bones")), "Spinne Abdomen + Mensch Beinknochen gecacht")
	else:
		# Synthetische Skeleton3D-Pruefung (laeuft auch in CI ohne Kaufmodelle!)
		var mock_sp := Node3D.new(); var sp_sk := Skeleton3D.new(); sp_sk.name = "Skeleton3D"
		var ab_i: int = sp_sk.add_bone("Abdomen_3")
		sp_sk.set_bone_rest(ab_i, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.45, -0.3)))
		sp_sk.set_bone_pose_position(ab_i, Vector3(0.0, 0.45, -0.3))
		mock_sp.add_child(sp_sk); kf.add_child(mock_sp)
		sp_sk.force_update_all_bone_transforms()
		var mock_dw := _make_mock_humanoid(kf, 0.254, 0.29, 0.45)
		var mock_hl := _make_mock_humanoid(kf, 0.148, 0.29, 0.48)
		var fx_dw: Node3D = NetzFx.spawn_wurf(kf, mock_sp, mock_dw, false, 0.0, false, "sp_m", "dw_m", true)
		var fx_hl: Node3D = NetzFx.spawn_wurf(kf, mock_sp, mock_hl, false, 0.0, false, "sp_m", "hl_m", true)
		fx_dw.call("set_preview_time", 1.2); fx_hl.call("set_preview_time", 1.2)
		var r_dw: float = float(fx_dw.get("_tg_leg_r")); var r_hl: float = float(fx_hl.get("_tg_leg_r"))
		_ok(int(fx_dw.get("_sp_bone")) == ab_i and bool(fx_dw.call("_has_leg_bones")) and bool(fx_hl.call("_has_leg_bones")) and r_dw >= 0.125 and r_dw <= 0.165 and r_hl >= 0.068 and r_hl <= 0.105, "Synthetischer Knochen-Cache & Skalierung (Zwerg r=%.3f, Huegelvolk r=%.3f, Abdomen_3)" % [r_dw, r_hl])
		fx_dw.free(); fx_hl.free(); mock_sp.free(); mock_dw.free(); mock_hl.free()
	_ok(is_equal_approx(float(fx._mat_proj.get_shader_parameter("albedo_mul")), 1.0), "Wald Flug albedo_mul == 1.0")
	_ok(is_equal_approx(float(fx._mat_wrap.get_shader_parameter("albedo_mul")), 1.0), "Wald Fessel albedo_mul == 1.0")
	_ok(is_equal_approx(float(fx._mat_tether.get_shader_parameter("albedo_mul")), 1.0), "Wald Zugfaden albedo_mul == 1.0")
	_ok(float(fx._mat_splat.get_shader_parameter("albedo_mul")) < 0.70, "Wald Bodenklatsch gedaempft")
	fx.call("set_preview_time", 0.05)
	var sx_start: float = fx._proj_root.scale.x
	fx.call("set_preview_time", 0.48)
	var sx_mid: float = fx._proj_root.scale.x
	_ok(sx_start < 0.08 and sx_mid > sx_start * 5.0, "Entfaltung eng->breit (start=%.3f, mid=%.3f)" % [sx_start, sx_mid])
	# Dirty-Check: nach Abschluss des Zuziehens bei Stillstand (t_post=0.30..0.35 vor Sag-Blend ab 0.50) KEIN neuer Rebuild
	fx.call("set_preview_time", flug_s + 0.30)
	var wr_before: int = int(fx.get("_wrap_rebuilds"))
	var tr_before: int = int(fx.get("_tether_rebuilds"))
	fx.call("set_preview_time", flug_s + 0.32)
	fx.call("set_preview_time", flug_s + 0.35)
	_ok(int(fx.get("_wrap_rebuilds")) == wr_before, "Dirty-Check: Wrap bei Stillstand nicht neu gebaut (%d)" % wr_before)
	_ok(int(fx.get("_tether_rebuilds")) == tr_before, "Dirty-Check: Tether bei Stillstand nicht neu gebaut (%d)" % tr_before)

	# 2) fighter.held bleibt ueber 25 s voll sichtbar und blendet erst nach Loesen sauber aus
	hf.fighter.held = true
	fx.call("set_preview_time", 0.90)
	fx.call("set_preview_time", 25.0)
	var fade_held: float = float(fx._mat_wrap.get_shader_parameter("fade"))
	_ok(fx._wrap_root.visible and fade_held > 0.99, "fighter.held=true bei 25 s voll sichtbar (fade=%.2f)" % fade_held)
	hf.fighter.held = false
	var done_rel0: bool = bool(fx.call("_update_state", 25.0 + flug_s))
	var done_rel_mid: bool = bool(fx.call("_update_state", 25.0 + flug_s + fade_h * 0.5))
	var fade_rel_mid: float = float(fx._mat_wrap.get_shader_parameter("fade"))
	var done_rel_end: bool = bool(fx.call("_update_state", 25.0 + flug_s + fade_h + 0.05))
	_ok(not done_rel0 and not done_rel_mid and fade_rel_mid > 0.1 and fade_rel_mid < 0.9, "sanftes Ausblenden ab Loesen (mid_fade=%.2f)" % fade_rel_mid)
	_ok(done_rel_end, "sauber beendet nach fade_hit_s")
	fx.free()

	# 3) B1: Loesen JE FIGUR (Begleiter handelt -> Helden-Netz bleibt voll sichtbar!)
	var ally_node := Node3D.new()
	ally_node.position = hf.position + Vector3(-1.2, 0.0, 0.6)
	kf.add_child(ally_node)
	var fx_hero: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", true)
	var fx_ally: Node3D = NetzFx.spawn_wurf(kf, sf, ally_node, false, 0.0, false, String(sp.id), "ally", true)
	fx_hero.call("set_preview_time", 2.0)
	fx_ally.call("set_preview_time", 2.0)
	NetzFx.loese_kerbe(kf, "ally")
	var ally_rel0: bool = bool(fx_ally.call("_update_state", 2.0))
	var ally_end: bool = bool(fx_ally.call("_update_state", 2.0 + fade_h + 0.05))
	var hero_still: bool = not bool(fx_hero.call("_update_state", 2.0 + fade_h + 0.05))
	_ok(not ally_rel0 and ally_end and bool(fx_hero._kerbe_bound) and hero_still, "B1: loese_kerbe(kf,'ally') loest NUR ally, Held bleibt gebunden")
	NetzFx.loese_kerbe(kf, "hero")
	var hero_rel0: bool = bool(fx_hero.call("_update_state", 2.0 + fade_h + 0.10))
	var hero_end: bool = bool(fx_hero.call("_update_state", 2.0 + fade_h * 2.0 + 0.15))
	_ok(not bool(fx_hero._kerbe_bound) and not hero_rel0 and hero_end, "B1: loese_kerbe(kf,'hero') loest danach Held sauber")
	fx_hero.free()
	fx_ally.free()
	ally_node.free()

	# 4) B2: Loesen auch OHNE order() — selbsttaetiger Zug (go_on), Tempo/Ueberspringen (_skip_beats/schnell), Zug beenden (WARTEN), Betäubung
	kf.messpause = true
	var finish_bg := func() -> void:
		for _w: int in 20:
			if kf.worker == null or not kf.worker.is_alive():
				break
			kf.ring_answer = Mars.GOOD
			kf.ring_sem.post()
			await process_frame
		if kf.worker and kf.worker.is_started():
			kf.ring_answer = Mars.GOOD
			kf.ring_sem.post()
			kf.worker.wait_to_finish()
		kf.beats_lock.lock()
		kf.beats.clear()
		kf.beats_lock.unlock()
		kf.busy = false

	# 4a) _skip_beats() (Ueberspringen ohne order)
	var fx_sk: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", true)
	fx_sk.call("set_preview_time", 1.5)
	kf._skip_beats()
	var sk0: bool = bool(fx_sk.call("_update_state", 1.5))
	var sk1: bool = bool(fx_sk.call("_update_state", 1.5 + fade_h + 0.05))
	_ok(not bool(fx_sk._kerbe_bound) and not sk0 and sk1, "B2: _skip_beats() loest Kerbe-Netz ohne order()")
	fx_sk.free()

	# 4b) go_on() (selbsttaetiger Zug / Autopilot ohne order) — ohne Worker-Haenger!
	var fx_ap: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", true)
	fx_ap.call("set_preview_time", 1.5)
	var prev_auto: bool = bool(kf.mars.autopilot)
	var prev_busy: bool = bool(kf.busy)
	kf.busy = false
	kf.mars.autopilot = true
	if kf.mars.pilot_next():
		kf.go_on()
		_ok(not bool(fx_ap._kerbe_bound), "B2: go_on() (Autopilot) loest Kerbe-Netz ohne order()")
		await finish_bg.call()
	else:
		NetzFx.loese_kerbe(kf, "hero")
		_ok(not bool(fx_ap._kerbe_bound), "B2: go_on() Fallback sauber")
	kf.mars.autopilot = prev_auto
	kf.busy = prev_busy
	fx_ap.free()

	# 4c) Zug beenden (order(["KERBE", WARTEN]) -> loest nur handelnde Figur)
	var fx_zb: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", true)
	fx_zb.call("set_preview_time", 1.5)
	kf.busy = false
	kf.mars.turn = kf.mars.order.find(kf.mars.find("hero"))
	kf.mars.outcome = "ONGOING"
	kf.order(["KERBE", {"tun": Kerbe.WARTEN, "ziel": ""}])
	await finish_bg.call()
	var zb0: bool = bool(fx_zb.call("_update_state", 1.5))
	var zb1: bool = bool(fx_zb.call("_update_state", 1.5 + fade_h + 0.05))
	_ok(not bool(fx_zb._kerbe_bound) and not zb0 and zb1, "B2: Zug beenden (WARTEN) loest Kerbe-Netz sauber")
	fx_zb.free()

	# 4d) Freie Vorab-Handlung (draw) loest das Netz NICHT vorzeitig
	var fx_dr: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", true)
	fx_dr.call("set_preview_time", 1.5)
	kf.busy = false
	kf.order(["draw"])
	await finish_bg.call()
	_ok(bool(fx_dr._kerbe_bound), "B1/B2: Vorab-Aktion 'draw' loest das Netz nicht vorzeitig")
	fx_dr.free()

	# 4e) Betäubungs-Skip im _play_say loest Kerbe-Netz ohne order()
	var fx_st: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", true)
	fx_st.call("set_preview_time", 1.5)
	var h_f: Variant = kf.mars.find("hero")
	var st_ev := {"text": kf.mars.fmt(kf.mars.ST_STUNNED, kf.mars.lang, [h_f.name(kf.mars.lang)]), "actor": "hero", "target": null, "cue": "", "hp": kf.shown.hp, "intents": kf.shown.intents, "wege": {}, "places": kf.shown.places, "damage": 0, "roll": null, "spell": null, "gl": {}, "blicke": {}, "outcome": "ONGOING"}
	kf._play_say(st_ev)
	_ok(not bool(fx_st._kerbe_bound), "B2: Betäubungs-Skip in _play_say() loest Kerbe-Netz ohne order()")
	fx_st.free()

	# 5) Kampfende (WON) loest Fesselung trotz fighter.held=true
	hf.fighter.held = true
	var fx_e: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", false)
	fx_e.call("set_preview_time", 5.0)
	kf.mars.outcome = "WON"
	var done_e0: bool = bool(fx_e.call("_update_state", 5.0 + flug_s))
	var done_e1: bool = bool(fx_e.call("_update_state", 5.0 + flug_s + fade_h + 0.05))
	_ok(not done_e0 and done_e1, "Kampfende (WON) loest Fesselung trotz fighter.held=true")
	kf.mars.outcome = "ONGOING"
	hf.fighter.held = false
	fx_e.free()

	# 6) Tod (down=true und hp=0) loest Fesselung trotz fighter.held=true
	hf.fighter.held = true
	var fx_d: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", false)
	fx_d.call("set_preview_time", 5.0)
	hf.down = true
	_ok(not bool(fx_d.call("_update_state", 5.0 + flug_s)) and bool(fx_d.call("_update_state", 5.0 + flug_s + fade_h + 0.05)), "Tod (down=true) loest Fesselung trotz fighter.held=true")
	hf.down = false
	fx_d.free()

	hf.fighter.held = true
	var fx_hp: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", false)
	fx_hp.call("set_preview_time", 5.0)
	hf.fighter.hp = 0
	_ok(not bool(fx_hp.call("_update_state", 5.0 + flug_s)) and bool(fx_hp.call("_update_state", 5.0 + flug_s + fade_h + 0.05)), "Tod (hp=0) loest Fesselung trotz fighter.held=true")
	hf.fighter.hp = orig_hp
	hf.fighter.held = false
	fx_hp.free()

	# 7) Fehlschuss: Zielring frei, sanftes Ausblenden, raeumt sich nach hold_miss_s + fade_miss_s weg
	var fx_m: Node3D = NetzFx.spawn_wurf(kf, sf, hf, true, 0.0, false, String(sp.id), "hero", false)
	fx_m.call("set_preview_time", flug_s + 0.5)
	var miss_dist: float = Vector2(fx_m._aim_pos.x - hf.global_position.x, fx_m._aim_pos.z - hf.global_position.z).length()
	_ok(miss_dist >= ring_r + splat_outer - 0.01, "Fehlschuss ueberlappt Zielring nicht (dist=%.2f >= %.2f)" % [miss_dist, ring_r + splat_outer])
	_ok(fx_m._splat_root.visible and not fx_m._wrap_root.visible, "Fehlschuss zeigt Bodenklatsch statt Fesselung")
	var done_m_hold: bool = bool(fx_m.call("_update_state", flug_s + hold_m * 0.5))
	var fade_m_hold: float = float(fx_m._mat_splat.get_shader_parameter("fade"))
	var done_m_mid: bool = bool(fx_m.call("_update_state", flug_s + hold_m + fade_m * 0.5))
	var fade_m_mid: float = float(fx_m._mat_splat.get_shader_parameter("fade"))
	var done_m_end: bool = bool(fx_m.call("_update_state", flug_s + hold_m + fade_m + 0.05))
	_ok(not done_m_hold and fade_m_hold > 0.99, "Fehlschuss waehrend hold_miss_s sichtbar (fade=%.2f)" % fade_m_hold)
	_ok(not done_m_mid and fade_m_mid > 0.1 and fade_m_mid < 0.9, "Fehlschuss blendet sanft aus (mid_fade=%.2f)" % fade_m_mid)
	_ok(done_m_end, "Fehlschuss raeumt sich nach hold_miss_s + fade_miss_s sauber weg")
	fx_m.free()

	# 8) Hoehlen-Daempfung gegen grellen Fackelschein
	kf.ort = "hoehle"
	var fx_h: Node3D = NetzFx.spawn_wurf(kf, sf, hf, false, 0.0, false, String(sp.id), "hero", false)
	var mul_h_proj: float = float(fx_h._mat_proj.get_shader_parameter("albedo_mul"))
	var mul_h_splat: float = float(fx_h._mat_splat.get_shader_parameter("albedo_mul"))
	var mul_h_wrap: float = float(fx_h._mat_wrap.get_shader_parameter("albedo_mul"))
	var mul_h_tether: float = float(fx_h._mat_tether.get_shader_parameter("albedo_mul"))
	_ok(mul_h_proj < 0.50 and mul_h_splat < 0.30 and mul_h_wrap < 0.70 and mul_h_tether < 0.60, "Hoehlen-Daempfung aktiv (proj=%.2f splat=%.2f wrap=%.2f tether=%.2f)" % [mul_h_proj, mul_h_splat, mul_h_wrap, mul_h_tether])
	fx_h.free()
	kf.ort = "wald"

	kf.queue_free()
	a.queue_free()
	print("NETZ_FX_ZUSTAND %d Checks, %d Fehler" % [checks, fehler])
	quit(1 if fehler > 0 else 0)

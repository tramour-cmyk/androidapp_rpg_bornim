# Prueft die eingebauten sichtbaren Kampfwirkungen (WirkungsVfx, regeln/wirkungen_vfx.json,
# oeffentliche TrefferFx.daempfe, Klang-Zuordnung aus daten/klang/sfx, BLIND A/B-Umschaltung,
# SLOW-Fernstaerke, 0 OmniLight3D, Overlay-Aufraeumen und ZustandModifier-Cache-Schluessel).
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/wirkungen_vfx_test.gd
extends SceneTree

const EXPECTED := ["POISON", "STUN", "BURN", "BLEED", "SLOW", "WEAK", "DRUNK", "BLIND", "STEINHAUT", "BERSERKER", "WARD"]
const Probe = preload("res://kampf/probe.gd")
const Bedienung = preload("res://skripte/bedienung.gd")
const KlangS = preload("res://klang/klang.gd")

var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _pruefe(ok: bool, msg: String) -> void:
	if ok:
		print("gut  ", msg)
	else:
		print("FEHLER WIRKUNGVFX ", msg)
		fehler += 1


func _count_lights(n: Node) -> int:
	var c := 0
	for ch: Node in n.find_children("*", "", true, false):
		if ch is Light3D:
			c += 1
	return c


func _sfx_exists(id: String) -> bool:
	var d := DirAccess.open("res://daten/klang/sfx")
	if d == null:
		return false
	for fn: String in d.get_files():
		var base := fn.trim_suffix(".remap")
		if base.begins_with(id + "_") and (base.ends_with(".ogg") or base.ends_with(".wav")):
			return true
	return false


func _lauf() -> void:
	# 1) Regeldatei vollstaendig, alle Shader und SFX vorhanden
	var reg: Dictionary = WirkungsVfx.regel()
	_pruefe(not reg.is_empty(), "wirkungen_vfx.json geladen")
	for st: String in EXPECTED:
		_pruefe(WirkungsVfx.hat(st), "Zustand %s in wirkungen_vfx.json" % st)
		var cfg: Dictionary = WirkungsVfx.zustand_regel(st)
		var shs: Dictionary = cfg.get("shader", {}) as Dictionary
		_pruefe(not shs.is_empty(), "%s hat Shader-Zuordnung" % st)
		for slot: Variant in shs.keys():
			var sp: String = String(shs[slot])
			_pruefe(ResourceLoader.exists(sp), "%s shader %s existiert (%s)" % [st, String(slot), sp])
			var src := FileAccess.get_file_as_string(sp)
			_pruefe(not ("blend_add" in src) and not ("EMISSION" in src), "%s shader %s matt ohne EMISSION/blend_add" % [st, String(slot)])
		var km: Dictionary = WirkungsVfx.klang_regel(st)
		var sfx_on := String(km.get("on", ""))
		_pruefe(sfx_on != "" and _sfx_exists(sfx_on), "%s klang.on=%s existiert im Bestand" % [st, sfx_on])
		var sfx_tick := String(km.get("tick", ""))
		if sfx_tick != "":
			_pruefe(_sfx_exists(sfx_tick), "%s klang.tick=%s existiert im Bestand" % [st, sfx_tick])

	# 2) Verbindliche Varianten (STUN = B/stun_trail, BLIND = A mit 1-Zeilen-Umschaltung, WARD unveraendert)
	_pruefe(String(WirkungsVfx.zustand_regel("STUN").get("typ", "")) == "stun_trail", "STUN ist Fassung B (stun_trail)")
	_pruefe(String(WirkungsVfx.zustand_regel("BLIND").get("variante", "")) == "A", "BLIND Standard ist Fassung A")

	# 3) SLOW am fernen Gegner kraeftiger als nah
	var slow_cfg: Dictionary = WirkungsVfx.zustand_regel("SLOW")
	_pruefe(float((slow_cfg["sc_far"] as Array)[1]) > float((slow_cfg["sc_far"] as Array)[0]) + 0.4, "SLOW sc_far deutlich > nah")
	_pruefe(float((slow_cfg["ground_int_far"] as Array)[1]) > 1.5, "SLOW ground_int_far > 1.5")
	_pruefe(float((slow_cfg["smoke_dichte"] as Array)[1]) > 1.9, "SLOW smoke_dichte fern > 1.9")

	# 4) Oeffentliche TrefferFx.daempfe() aufrufbar
	var dummy := Node3D.new()
	var om := OmniLight3D.new()
	dummy.add_child(om)
	TrefferFx.daempfe("test", dummy, {"lichter": false})
	_pruefe(_count_lights(dummy) == 0, "TrefferFx.daempfe() oeffentlich und entfernt Light3D")
	dummy.free()

	# 5) Alle 11 Effekte instanzieren, 0 Light3D, sauberes Fade-Out, BLIND A vs B, BLEED blood_level=0
	var root3d := Node3D.new()
	root.add_child(root3d)
	var blut_alt: int = Bedienung.blut
	for st: String in EXPECTED:
		var v := WirkungsVfx.new()
		root3d.add_child(v)
		v.setup(st, 1.8, 0.35, 0.45, false, 42, 0.0, 13.6, root3d, null, 2)
		v.step_visual(0.05)
		_pruefe(_count_lights(v) == 0, "%s erzeugt 0 OmniLight3D" % st)
		v.stop_soft()
		for _i: int in 60:
			if v.is_done():
				break
			v.step_visual(0.05)
		_pruefe(v.is_done(), "%s blendet weich aus (is_done=true)" % st)
		v.queue_free()

	# BLEED bei blood_level=0 leer
	var v_bl0 := WirkungsVfx.new()
	root3d.add_child(v_bl0)
	v_bl0.setup("BLEED", 1.8, 0.35, 0.45, false, 7, 0.0, 8.2, root3d, null, 0)
	_pruefe(v_bl0.get_child_count() == 0, "BLEED bei blood_level=0 erzeugt keine Kinder")
	v_bl0.queue_free()

	# BLIND Fassung A vs Fassung B (Umschaltung nur ueber Regeldatei-Feld variante)
	var blind_reg: Dictionary = WirkungsVfx.zustand_regel("BLIND")
	var v_ba := WirkungsVfx.new()
	root3d.add_child(v_ba)
	v_ba.setup("BLIND", 1.8, 0.35, 0.45, false, 7, 0.0, 8.2, root3d, null, 2)
	var ch_a: int = v_ba.get_child_count()
	v_ba.queue_free()
	blind_reg["variante"] = "B"
	var v_bb := WirkungsVfx.new()
	root3d.add_child(v_bb)
	v_bb.setup("BLIND", 1.8, 0.35, 0.45, false, 7, 0.0, 8.2, root3d, null, 2)
	var ch_b: int = v_bb.get_child_count()
	v_bb.queue_free()
	blind_reg["variante"] = "A"
	_pruefe(ch_a == 1 and ch_b == 3, "BLIND A=1 Band (%d), B=2 Lagen+Flocken (%d)" % [ch_a, ch_b])

	# 6) Klang.zustand_klang() laedt Regeldatei ohne Fehler
	var kl := KlangS.new()
	root.add_child(kl)
	kl.zustand_klang("POISON", "on")
	_pruefe(not kl._wirkung_klang_cfg.is_empty(), "Klang laedt wirkungen_vfx.json")
	kl.queue_free()

	# 7) ZustandModifier auf echtem synthetischen Skeleton3D (funktioniert mit und ohne Kaufmodelle!)
	var sk_root := Node3D.new()
	var sk := Skeleton3D.new()
	sk_root.add_child(sk)
	root3d.add_child(sk_root)
	var b_names: Array[String] = ["spine_01", "spine_02", "spine_03", "neck_01", "Head", "clavicle_l", "clavicle_r", "upperarm_l", "lowerarm_l", "hand_l"]
	for bi: int in b_names.size():
		sk.add_bone(b_names[bi])
		if bi > 0 and b_names[bi] in ["spine_02", "spine_03", "neck_01", "Head"]:
			sk.set_bone_parent(bi, bi - 1)
		elif b_names[bi] == "upperarm_l":
			sk.set_bone_parent(bi, sk.find_bone("clavicle_l"))
		elif b_names[bi] == "lowerarm_l":
			sk.set_bone_parent(bi, sk.find_bone("upperarm_l"))
		elif b_names[bi] == "hand_l":
			sk.set_bone_parent(bi, sk.find_bone("lowerarm_l"))
		sk.set_bone_rest(bi, Transform3D(Basis.IDENTITY, Vector3(0.0, float(bi) * 0.15, 0.0)))
	var zm := WirkungsVfx.ZustandModifier.new()
	sk.add_child(zm)
	zm.setup_bones(sk, sk_root, false)
	for st_m: String in ["stun", "weak", "drunk", "blind"]:
		zm.set_state_active(st_m, true, "A" if st_m == "blind" else "")
		zm.step_dt(0.35)
		var cs_m: Array = zm.cache_schluessel()
		_pruefe(zm.active and cs_m.has(st_m), "ZustandModifier %s aktiv mit cache_schluessel" % st_m)
		zm.set_state_active(st_m, false)
		for _j: int in 30:
			zm.step_dt(0.05)
	_pruefe(not zm.active, "ZustandModifier deaktiviert sich nach Fade-Out sauber")

	# 7b) BLIND A Schild-Ausnahme: Schildtraeger hebt den Schildarm NICHT ueber/hinter den Kopf, sondern duckt sich
	var sh_at := BoneAttachment3D.new()
	sh_at.bone_name = "hand_l"
	sh_at.set_meta("was", "round_shield")
	sk.add_child(sh_at)
	sk.reset_bone_poses()
	zm.set_state_active("blind", true, "A")
	zm.step_dt(0.45)
	zm._process_modification()
	var ua_sh: Vector3 = sk.get_bone_global_pose(sk.find_bone("upperarm_l")).origin
	var la_sh: Vector3 = sk.get_bone_global_pose(sk.find_bone("lowerarm_l")).origin
	var ha_sh: Vector3 = sk.get_bone_global_pose(sk.find_bone("hand_l")).origin
	var sp2_sh: Quaternion = sk.get_bone_pose_rotation(sk.find_bone("spine_02"))
	var cs_sh: Array = zm.cache_schluessel()
	_pruefe(la_sh.y < ua_sh.y and ha_sh.y < la_sh.y, "BLIND A Schildtraeger haelt Schildarm niedrig (ua_y=%.3f la_y=%.3f ha_y=%.3f)" % [ua_sh.y, la_sh.y, ha_sh.y])
	_pruefe(not sp2_sh.is_equal_approx(Quaternion.IDENTITY), "BLIND A Schildtraeger duckt Oberkoerper (spine_02 rotiert)")
	_pruefe(cs_sh.has(true), "BLIND A cache_schluessel enthaelt Schild-Status")
	sk.remove_child(sh_at)
	sh_at.free()
	sk.reset_bone_poses()
	zm._process_modification()
	var la_no: Vector3 = sk.get_bone_global_pose(sk.find_bone("lowerarm_l")).origin
	var ua_no: Vector3 = sk.get_bone_global_pose(sk.find_bone("upperarm_l")).origin
	_pruefe(la_no.y > ua_no.y, "BLIND A ohne Schild behaelt gehobene Arm-Abwehrgeste (ua_y=%.3f la_y=%.3f)" % [ua_no.y, la_no.y])
	zm.set_state_active("blind", false)
	for _k: int in 30:
		zm.step_dt(0.05)

	# 7c) Review-Fix 2: Weiches Aus- und Einblenden in 0.15 s bei bedroht() (kein harter Sprung!)
	var fig_t: Node3D = _ThreatFig.new()
	var sk_t := Skeleton3D.new()
	fig_t.add_child(sk_t)
	root3d.add_child(fig_t)
	for bi: int in b_names.size():
		sk_t.add_bone(b_names[bi])
		if bi > 0 and b_names[bi] in ["spine_02", "spine_03", "neck_01", "Head"]:
			sk_t.set_bone_parent(bi, bi - 1)
		elif b_names[bi] == "upperarm_l":
			sk_t.set_bone_parent(bi, sk_t.find_bone("clavicle_l"))
		elif b_names[bi] == "lowerarm_l":
			sk_t.set_bone_parent(bi, sk_t.find_bone("upperarm_l"))
		elif b_names[bi] == "hand_l":
			sk_t.set_bone_parent(bi, sk_t.find_bone("lowerarm_l"))
		sk_t.set_bone_rest(bi, Transform3D(Basis.IDENTITY, Vector3(0.0, float(bi) * 0.15, 0.0)))
	var zmt := WirkungsVfx.ZustandModifier.new()
	zmt.name = "ZustandMod"
	sk_t.add_child(zmt)
	zmt.setup_bones(sk_t, fig_t, false)
	zmt.set_state_active("blind", true, "A", 11)
	zmt.step_dt(0.35)
	_pruefe(is_equal_approx(zmt._suppress_w, 1.0), "bedroht=false -> _suppress_w=1.0")
	fig_t.set("is_threat", true)
	zmt.step_dt(0.05)
	_pruefe(zmt._suppress_w > 0.5 and zmt._suppress_w < 0.85, "bedroht=true blendet weich aus (0.05 s -> %.3f)" % zmt._suppress_w)
	zmt.step_dt(0.15)
	_pruefe(zmt._suppress_w <= 0.001 and zmt.active, "bedroht=true erreicht _suppress_w=0.0 und bleibt aktiv fuer Wiedereinblenden")
	fig_t.set("is_threat", false)
	zmt.step_dt(0.05)
	_pruefe(zmt._suppress_w > 0.15 and zmt._suppress_w < 0.5, "bedroht=false blendet weich wieder ein (0.05 s -> %.3f)" % zmt._suppress_w)
	zmt.step_dt(0.15)
	_pruefe(is_equal_approx(zmt._suppress_w, 1.0), "bedroht=false erreicht _suppress_w=1.0")

	# 7d) Review-Fix 3: Eigener Angriff (_stab_zwei / lunging / Bewegung / pausierte Zauber-Haltephase)
	fig_t.set("_stab_zwei", true)
	zmt.step_dt(0.05)
	_pruefe(zmt._suppress_w > 0.5 and zmt._suppress_w < 0.85, "Stab_vor (_stab_zwei) blendet weich aus (0.05 s -> %.3f)" % zmt._suppress_w)
	zmt.step_dt(0.15)
	sk_t.reset_bone_poses()
	var la_rest: Vector3 = sk_t.get_bone_global_pose(sk_t.find_bone("lowerarm_l")).origin
	var ua_rest: Vector3 = sk_t.get_bone_global_pose(sk_t.find_bone("upperarm_l")).origin
	zmt._process_modification()
	var la_atk: Vector3 = sk_t.get_bone_global_pose(sk_t.find_bone("lowerarm_l")).origin
	var ua_atk: Vector3 = sk_t.get_bone_global_pose(sk_t.find_bone("upperarm_l")).origin
	var hd_atk: Quaternion = sk_t.get_bone_pose_rotation(sk_t.find_bone("Head"))
	_pruefe(zmt._suppress_w <= 0.001 and hd_atk.is_equal_approx(Quaternion.IDENTITY) and la_atk.is_equal_approx(la_rest) and ua_atk.is_equal_approx(ua_rest), "Stab_vor (_stab_zwei): BLIND-Geste komplett aus")
	fig_t.set("_stab_zwei", false)
	zmt.step_dt(0.25)
	_pruefe(is_equal_approx(zmt._suppress_w, 1.0), "nach Stab_vor blendet BLIND-Geste wieder ein")

	# 7d-2) lunging() und AnimationPlayer (laufend, pausierte Haltephase & Ruhe/Drehen)
	fig_t.set("is_lunge", true)
	zmt.step_dt(0.25)
	_pruefe(zmt._suppress_w <= 0.001, "lunging() blendet BLIND-Geste komplett aus")
	fig_t.set("is_lunge", false)
	zmt.step_dt(0.25)
	_pruefe(is_equal_approx(zmt._suppress_w, 1.0), "nach lunging() blendet BLIND-Geste wieder ein")

	var ap_t := AnimationPlayer.new()
	var lib_t := AnimationLibrary.new()
	for anim_nm: String in ["Kampfstehen", "Drehen_L", "Gehen", "Wiz_Cast_Hold"]:
		var a_clip := Animation.new()
		a_clip.length = 1.0
		lib_t.add_animation(anim_nm, a_clip)
	ap_t.add_animation_library("", lib_t)
	fig_t.add_child(ap_t)
	fig_t.set("anim", ap_t)
	ap_t.play("Kampfstehen")
	zmt.step_dt(0.25)
	_pruefe(is_equal_approx(zmt._suppress_w, 1.0), "Ruhe-Anim Kampfstehen unterdrueckt BLIND-Geste nicht")
	ap_t.play("Drehen_L")
	zmt.step_dt(0.25)
	_pruefe(is_equal_approx(zmt._suppress_w, 1.0), "Drehen-Praefix unterdrueckt BLIND-Geste nicht")
	ap_t.play("Gehen")
	zmt.step_dt(0.25)
	_pruefe(zmt._suppress_w <= 0.001, "Bewegung (Gehen) blendet BLIND-Geste aus")
	ap_t.play("Kampfstehen")
	zmt.step_dt(0.25)
	_pruefe(is_equal_approx(zmt._suppress_w, 1.0), "zurueck in Kampfstehen blendet BLIND-Geste wieder ein")
	# Pausierte Zauber-Haltephase wie figur.gd:5579 (current_animation == "", assigned_animation == "Wiz_Cast_Hold")
	ap_t.play("Wiz_Cast_Hold")
	ap_t.seek(0.25, true)
	ap_t.pause()
	_pruefe(String(ap_t.current_animation) == "" and String(ap_t.assigned_animation) == "Wiz_Cast_Hold", "Testaufbau: pausierte Zauber-Haltephase hat leeres current_animation + gesetztes assigned_animation")
	zmt.step_dt(0.25)
	_pruefe(zmt._suppress_w <= 0.001, "pausierte Zauber-Haltephase (assigned_animation) haelt BLIND-Geste komplett aus")
	ap_t.play("Kampfstehen")
	ap_t.pause()
	zmt.step_dt(0.25)
	_pruefe(is_equal_approx(zmt._suppress_w, 1.0), "pausierte Ruhe-Anim unterdrueckt BLIND-Geste nicht")
	fig_t.set("anim", null)
	ap_t.free()

	# 7e) Review-Fix 4: Altes _exit_tree() schaltet den gemeinsamen Modifier bei Wiederkehr NICHT ab
	var v_old := WirkungsVfx.new()
	fig_t.add_child(v_old)
	v_old.setup("BLIND", 1.8, 0.35, 0.45, false, 1, 0.0, 8.2, fig_t, null, 2)
	v_old.stop_soft()
	var v_new := WirkungsVfx.new()
	fig_t.add_child(v_new)
	v_new.setup("BLIND", 1.8, 0.35, 0.45, false, 2, 0.0, 8.2, fig_t, null, 2)
	zmt.set_state_active("blind", false, "", 11)
	v_old.free()  # loest sofort _exit_tree() aus!
	_pruefe(bool(zmt._active.get("blind", false)) and zmt.active, "altes _exit_tree() laesst neuen BLIND-Modifier aktiv")
	v_new.free()
	_pruefe(not bool(zmt._active.get("blind", false)), "nach Ende auch des neuen BLIND ist Modifier deaktiviert")
	fig_t.queue_free()

	# 8) Echter Probekampf: gute Effekte (STEINHAUT, BERSERKER, WARD) + STUN + Overlay-Vorrang & 0 Rest
	seed(7)
	var p := Probe.new()
	p.hero_cls = "WIZARD"
	p.merc_cls = "FIGHTER"
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(7)
	for _i: int in 4:
		await process_frame
	var kf: Variant = p.fight
	while kf.verhuellt:
		await process_frame
	var hero_f: Variant = kf.mars.find("hero")
	hero_f.trank["Steinhaut"] = {"runden": 3, "wirkung": 1.0}
	hero_f.trank["Berserkertrank"] = {"runden": 3, "wirkung": 1.0}
	hero_f.bann_genutzt = true
	var gute: Dictionary = kf.mars._gute_effekte()
	var hg: Array = gute.get("hero", []) as Array
	_pruefe(hg.has("STEINHAUT") and hg.has("BERSERKER") and hg.has("WARD"), "mars._gute_effekte liefert STEINHAUT/BERSERKER/WARD (%s)" % str(hg))
	var e_gute: Dictionary = kf.shown.duplicate()
	e_gute["gute"] = gute
	e_gute["status"] = {"hero": {"STUN": 2}}
	kf.shown = e_gute
	for _i: int in 4:
		await process_frame
	var ui: Variant = kf.ui
	_pruefe(ui._paket_fx.has("hero|STEINHAUT") and ui._paket_fx.has("hero|BERSERKER") and ui._paket_fx.has("hero|WARD") and ui._paket_fx.has("hero|STUN"),
		"kampf_ui haengt alle 3 gute Effekte + STUN an hero (%s)" % str(ui._paket_fx.keys()))

	# Review-Fix 1: synthetischer Overlay-Stack-Test (funktioniert mit UND ohne Kaufmodelle!)
	var ov_root := Node3D.new()
	var ov_mi := MeshInstance3D.new()
	var ov_box := BoxMesh.new()
	ov_box.size = Vector3(0.5, 1.8, 0.5)
	ov_mi.mesh = ov_box
	ov_mi.skin = Skin.new()
	ov_root.add_child(ov_mi)
	root3d.add_child(ov_root)
	var v_st := WirkungsVfx.new()
	var v_be := WirkungsVfx.new()
	var v_wa := WirkungsVfx.new()
	ov_root.add_child(v_st)
	ov_root.add_child(v_be)
	ov_root.add_child(v_wa)
	v_st.setup("STEINHAUT", 1.8, 0.35, 0.45, false, 1, 0.0, 8.2, ov_root, null, 2)
	v_be.setup("BERSERKER", 1.8, 0.35, 0.45, false, 2, 0.0, 8.2, ov_root, null, 2)
	v_wa.setup("WARD", 1.8, 0.35, 0.45, false, 3, 0.0, 8.2, ov_root, null, 2)
	for _s: int in 12:
		v_st.step_visual(0.05); v_be.step_visual(0.05); v_wa.step_visual(0.05)
	var sh_wa: String = (ov_mi.material_overlay as ShaderMaterial).shader.resource_path if ov_mi.material_overlay is ShaderMaterial else ""
	_pruefe(sh_wa.ends_with("vfx_bann_haut.gdshader"), "Overlay-Prioritaet (ST->BE->WA): WARD gewinnt (%s)" % sh_wa)
	v_wa.stop_soft()
	var fade_wa_mid: float = float((ov_mi.material_overlay as ShaderMaterial).get_shader_parameter("fade")) if ov_mi.material_overlay is ShaderMaterial else -1.0
	_pruefe(fade_wa_mid > 0.9, "Nach WARD-Stopp bleibt WARD fuer weiches Ausblenden (kein harter Sprung, fade=%.3f)" % fade_wa_mid)
	for _s2: int in 10:
		v_st.step_visual(0.05); v_be.step_visual(0.05); v_wa.step_visual(0.05)
	var sh_be: String = (ov_mi.material_overlay as ShaderMaterial).shader.resource_path if ov_mi.material_overlay is ShaderMaterial else ""
	_pruefe(sh_be.ends_with("vfx_berserker_haut.gdshader"), "Nach weichem WARD-Ausblenden greift BERSERKER (%s)" % sh_be)
	v_be.stop_soft()
	for _s3: int in 10:
		v_st.step_visual(0.05); v_be.step_visual(0.05); v_wa.step_visual(0.05)
	var sh_st: String = (ov_mi.material_overlay as ShaderMaterial).shader.resource_path if ov_mi.material_overlay is ShaderMaterial else ""
	_pruefe(sh_st.ends_with("vfx_stein_haut.gdshader"), "Nach weichem BERSERKER-Ausblenden greift STEINHAUT (%s)" % sh_st)
	v_st.stop_soft()
	for _r: int in 40:
		v_wa.step_visual(0.05); v_be.step_visual(0.05); v_st.step_visual(0.05)
	_pruefe(ov_mi.material_overlay == null and not WirkungsVfx._overlay_stacks.has(ov_mi.get_instance_id()), "Nach Ende aller 3 Wirkungen material_overlay == null und 0 Rest-Stack")

	# Umgekehrte Anlegereihenfolge (WARD -> BERSERKER -> STEINHAUT): WARD muss trotzdem gewinnen!
	v_wa.queue_free(); v_be.queue_free(); v_st.queue_free()
	var v_wa_rev := WirkungsVfx.new()
	var v_be_rev := WirkungsVfx.new()
	var v_st_rev := WirkungsVfx.new()
	ov_root.add_child(v_wa_rev); ov_root.add_child(v_be_rev); ov_root.add_child(v_st_rev)
	v_wa_rev.setup("WARD", 1.8, 0.35, 0.45, false, 11, 0.0, 8.2, ov_root, null, 2)
	v_be_rev.setup("BERSERKER", 1.8, 0.35, 0.45, false, 12, 0.0, 8.2, ov_root, null, 2)
	v_st_rev.setup("STEINHAUT", 1.8, 0.35, 0.45, false, 13, 0.0, 8.2, ov_root, null, 2)
	v_wa_rev.step_visual(0.2); v_be_rev.step_visual(0.2); v_st_rev.step_visual(0.2)
	var sh_rev_wa: String = (ov_mi.material_overlay as ShaderMaterial).shader.resource_path if ov_mi.material_overlay is ShaderMaterial else ""
	_pruefe(sh_rev_wa.ends_with("vfx_bann_haut.gdshader"), "Overlay-Prioritaet umgekehrt (WA->BE->ST): WARD gewinnt (%s)" % sh_rev_wa)
	v_wa_rev.stop_soft()
	for _sr: int in 10:
		v_wa_rev.step_visual(0.05); v_be_rev.step_visual(0.05); v_st_rev.step_visual(0.05)
	var sh_rev_be: String = (ov_mi.material_overlay as ShaderMaterial).shader.resource_path if ov_mi.material_overlay is ShaderMaterial else ""
	_pruefe(sh_rev_be.ends_with("vfx_berserker_haut.gdshader"), "Umgekehrt nach WARD-Ende greift BERSERKER (%s)" % sh_rev_be)
	v_be_rev.stop_soft()
	for _sr2: int in 10:
		v_wa_rev.step_visual(0.05); v_be_rev.step_visual(0.05); v_st_rev.step_visual(0.05)
	var sh_rev_st: String = (ov_mi.material_overlay as ShaderMaterial).shader.resource_path if ov_mi.material_overlay is ShaderMaterial else ""
	_pruefe(sh_rev_st.ends_with("vfx_stein_haut.gdshader"), "Umgekehrt nach BERSERKER-Ende greift STEINHAUT (%s)" % sh_rev_st)
	v_st_rev.stop_soft()
	for _sr3: int in 40:
		v_wa_rev.step_visual(0.05); v_be_rev.step_visual(0.05); v_st_rev.step_visual(0.05)
	_pruefe(ov_mi.material_overlay == null and not WirkungsVfx._overlay_stacks.has(ov_mi.get_instance_id()), "Umgekehrt nach Ende aller 3: 0 Rest-Stack")

	# Weicher Wechsel wenn STEINHAUT voll aktiv (fade=1.0) und WARD spaeter hinzukommt
	v_wa_rev.queue_free(); v_be_rev.queue_free(); v_st_rev.queue_free()
	var v_st_sw := WirkungsVfx.new()
	var v_wa_sw := WirkungsVfx.new()
	ov_root.add_child(v_st_sw)
	v_st_sw.setup("STEINHAUT", 1.8, 0.35, 0.45, false, 21, 0.0, 8.2, ov_root, null, 2)
	for _sw1: int in 12:
		v_st_sw.step_visual(0.05)
	ov_root.add_child(v_wa_sw)
	v_wa_sw.setup("WARD", 1.8, 0.35, 0.45, false, 22, 0.0, 8.2, ov_root, null, 2)
	v_st_sw.step_visual(0.05); v_wa_sw.step_visual(0.05)
	var sh_sw_mid: String = (ov_mi.material_overlay as ShaderMaterial).shader.resource_path if ov_mi.material_overlay is ShaderMaterial else ""
	var f_sw_mid: float = float((ov_mi.material_overlay as ShaderMaterial).get_shader_parameter("fade")) if ov_mi.material_overlay is ShaderMaterial else -1.0
	_pruefe(sh_sw_mid.ends_with("vfx_stein_haut.gdshader") and f_sw_mid > 0.2 and f_sw_mid < 0.95, "Spaetes WARD blendet STEINHAUT erst weich aus (sh=%s fade=%.3f)" % [sh_sw_mid, f_sw_mid])
	for _sw2: int in 12:
		v_st_sw.step_visual(0.05); v_wa_sw.step_visual(0.05)
	var sh_sw_end: String = (ov_mi.material_overlay as ShaderMaterial).shader.resource_path if ov_mi.material_overlay is ShaderMaterial else ""
	var f_sw_end: float = float((ov_mi.material_overlay as ShaderMaterial).get_shader_parameter("fade")) if ov_mi.material_overlay is ShaderMaterial else -1.0
	_pruefe(sh_sw_end.ends_with("vfx_bann_haut.gdshader") and f_sw_end > 0.9, "Danach blendet WARD weich auf voll ein (sh=%s fade=%.3f)" % [sh_sw_end, f_sw_end])
	v_st_sw.stop_soft(); v_wa_sw.stop_soft()
	for _sw3: int in 40:
		v_st_sw.step_visual(0.05); v_wa_sw.step_visual(0.05)
	v_st_sw.queue_free(); v_wa_sw.queue_free()

	# Auch bei gegenlaeufiger Ausblend-Reihenfolge (STEINHAUT -> BERSERKER -> WARD): 0 Rest!
	var v_st2 := WirkungsVfx.new()
	var v_be2 := WirkungsVfx.new()
	var v_wa2 := WirkungsVfx.new()
	ov_root.add_child(v_st2); ov_root.add_child(v_be2); ov_root.add_child(v_wa2)
	v_st2.setup("STEINHAUT", 1.8, 0.35, 0.45, false, 4, 0.0, 8.2, ov_root, null, 2)
	v_be2.setup("BERSERKER", 1.8, 0.35, 0.45, false, 5, 0.0, 8.2, ov_root, null, 2)
	v_wa2.setup("WARD", 1.8, 0.35, 0.45, false, 6, 0.0, 8.2, ov_root, null, 2)
	v_st2.stop_soft(); v_be2.stop_soft(); v_wa2.stop_soft()
	for _r2: int in 40:
		v_st2.step_visual(0.05); v_be2.step_visual(0.05); v_wa2.step_visual(0.05)
	_pruefe(ov_mi.material_overlay == null and not WirkungsVfx._overlay_stacks.has(ov_mi.get_instance_id()), "Auch bei gleichzeitiger Beendigung aller 3 Wirkungen: 0 Rest-Material")
	ov_root.queue_free()

	e_gute = kf.shown.duplicate()
	e_gute["gute"] = {}
	e_gute["status"] = {}
	kf.shown = e_gute
	await process_frame
	await process_frame
	_pruefe(ui._paket_fx.is_empty(), "nach Ende aller Effekte _paket_fx leer")
	Bedienung.blut = blut_alt
	root3d.queue_free()
	p.queue_free()
	print("WIRKUNGVFX %d Fehler" % fehler)
	quit(fehler)


class _ThreatFig extends Node3D:
	var is_threat: bool = false
	var is_lunge: bool = false
	var _stab_zwei: bool = false
	var down: bool = false
	var anim: AnimationPlayer = null
	func bedroht() -> bool:
		return is_threat
	func lunging() -> bool:
		return is_lunge

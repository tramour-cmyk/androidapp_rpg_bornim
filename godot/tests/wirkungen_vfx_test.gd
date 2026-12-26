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

	# 8) Echter Probekampf: gute Effekte (STEINHAUT, BERSERKER, WARD) + STUN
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

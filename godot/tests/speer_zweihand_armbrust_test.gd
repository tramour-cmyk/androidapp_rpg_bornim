# Test vorab ROT -> Fix -> GRUEN: Speer, Zweihand-Waffen (greatsword, greataxe, maul, halberd) und Armbrust (light_crossbow)
# Aufruf (im Ordner _staging/godot):
#   godot --headless --path . -s res://tests/speer_zweihand_armbrust_test.gd
#   -> „SPEERZWEIARMBRUST n Fehler“ (Exit 0 bei 0, Exit 1 bei > 0)
extends SceneTree

const Arena = preload("res://regeln/arena.gd")
const BrsHeld = preload("res://regeln/brs_held.gd")
const Figur = preload("res://kampf/figur.gd")
const Mars = preload("res://regeln/mars.gd")
const Tabellen = preload("res://regeln/tabellen.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")

const SPEER_STOESSE := ["Stich", "P1_Stich_kurz", "P1_AttackB", "P1_AttackB_tief"]
const ZWEI_WAFFEN := ["greatsword", "greataxe", "maul", "halberd"]
const ZWEI_HIEBE := ["Stab_vor", "Stab_sprung"]
const GRIP_L_OFFSET := {
	"spear": Vector3(0.0, -0.30, 0.0),
	"greatsword": Vector3(0.0, -0.14, 0.0),
	"greataxe": Vector3(0.0, -0.26, 0.0),
	"maul": Vector3(0.0, -0.24, 0.0),
	"halberd": Vector3(0.0, -0.26, 0.0),
	"light_crossbow": Vector3(0.0, 0.26, -0.026),
}

class DummyOrt extends RefCounted:
	var ort := "wald:lichtung"
	var tageszeit := "tag"
	var verhuellt := false
	var LICHTEBENE_DRAUSSEN := 0
	var figures := {}
	var mars = null
	var _sun: DirectionalLight3D = null
	func foe_scale(_f) -> float:
		return 1.0
	func facing(_is_foe: bool) -> Vector3:
		return Vector3.BACK
	func ebene_welt(v: Vector2) -> Vector3:
		return Vector3(v.x, 0.0, v.y)


var fehler := 0
var _tab: Dictionary = {}
var _skills: Dictionary = {}
var _monsters: Dictionary = {}
var _ort := DummyOrt.new()


func _initialize() -> void:
	_lauf.call_deferred()


func pruefe(ok: bool, msg: String) -> void:
	if ok:
		print("gut    ", msg)
	else:
		fehler += 1
		print("FEHLER SPEERZWEIARMBRUST ", msg)


func _baue_held(wid: String, schild: String, two: bool, ranged: bool, dmg_type: String, reach: bool) -> Mars.Fighter:
	var h: Dictionary = ((_tab["probe"] as Dictionary)["FIGHTER"]["hero"]["hero"] as Dictionary).duplicate(true)
	h["main"] = {
		"id": wid, "de": wid, "en": wid, "atk": 0, "dmg": [1, 8, 0],
		"ranged": ranged, "reach": reach, "two": two, "type": dmg_type
	}
	h["second"] = null
	h["schild"] = "" if two else schild
	var f := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), h, 50, null, _skills)
	f.hp = 50
	return f


func _baue_goblin() -> Mars.Fighter:
	return Mars.monster_fighter("gob1", Vector2i(Mars.FRONT, 0), (_monsters["goblin"] as Dictionary).duplicate(true), 1)


func _baue_figur(f: Mars.Fighter, pos: Vector3 = Vector3.ZERO, yaw: float = 0.0) -> Node3D:
	var fg: Node3D = Figur.new()
	root.add_child(fg)
	fg.setup(f, _ort)
	fg.position = pos
	fg.rotation.y = yaw
	return fg


func _warte_frames(n: int) -> void:
	for _i in n:
		await process_frame


func _waffe_node(fg: Node3D, wid: String) -> Node3D:
	for at in fg.find_children("*", "BoneAttachment3D", true, false):
		if at.has_meta("was") and String(at.get_meta("was")) == wid and at.get_child_count() > 0:
			return at.get_child(0) as Node3D
	return null


func _hand_l_zentrum(fg: Node3D) -> Vector3:
	var sk := fg.find_child("Skeleton3D", true, false) as Skeleton3D
	if sk == null:
		return Vector3.INF
	var ih := sk.find_bone("hand_l")
	var im := sk.find_bone("middle_01_l")
	if ih < 0 or im < 0:
		return Vector3.INF
	var p_h := sk.global_transform * sk.get_bone_global_pose(ih).origin
	var p_m := sk.global_transform * sk.get_bone_global_pose(im).origin
	return p_h.lerp(p_m, 0.7)


func _lauf() -> void:
	Sprache.lade()
	_tab = Tabellen.lade()
	for s: Dictionary in (_tab["skills"] as Array):
		_skills[String(s["id"])] = s
	for mo: Dictionary in (_tab["monsters"] as Array):
		_monsters[String(mo["id"])] = mo

	print("=== DIAGNOSE Arena.modell / Arena.reichweite (nur Messung, keine Aenderung) ===")
	for spec: Array in [
		["longsword", "round_shield", false, false, "SLASHING", false],
		["spear", "round_shield", false, false, "PIERCING", true],
		["greatsword", "", true, false, "SLASHING", false],
		["greataxe", "", true, false, "SLASHING", false],
		["maul", "", true, false, "BLUDGEONING", false],
		["halberd", "", true, false, "SLASHING", true],
		["light_crossbow", "", true, true, "PIERCING", false],
	]:
		var hf_d := _baue_held(spec[0], spec[1], spec[2], spec[3], spec[4], spec[5])
		print("  ARENA %-15s modell='%s' reichweite=%.2f m" % [spec[0], Arena.modell(hf_d), Arena.reichweite(hf_d)])

	# =========================================================================
	# 1. SPEER (mit und ohne Schild)
	# =========================================================================
	print("\n=== 1. SPEER ===")
	var gob_f := _baue_goblin()
	var gob_fg := _baue_figur(gob_f, Vector3(0.0, 0.0, 0.0), PI)
	await _warte_frames(5)

	var ka_spear: float = Figur._klinge_ab("spear")
	print("  MEASURE klinge_ab['spear'] = %.3f" % ka_spear)
	pruefe(ka_spear <= 0.25, "Speer klinge_ab=%.3f <= 0.25 (Schaft wird beim Waffenstopp mitgeprueft)" % ka_spear)

	for schild: String in ["round_shield", ""]:
		var label := "mit Schild" if schild != "" else "ohne Schild"
		var sp_f := _baue_held("spear", schild, false, false, "PIERCING", true)
		var sp_fg := _baue_figur(sp_f, Vector3(0.0, 0.0, -1.0), 0.0)
		await _warte_frames(6)
		var sk := sp_fg.find_child("Skeleton3D", true, false) as Skeleton3D
		var wn := _waffe_node(sp_fg, "spear")
		pruefe(wn != null, "Speer (%s): Modell haengt an der Hand" % label)
		pruefe(sk != null and sk.has_node("FesteFaust"), "Speer (%s): FesteFaust aktiv" % label)

		var idle_nm := String(sp_fg.anim.current_animation) if sp_fg.anim else ""
		var shaft_tilt_deg := -1.0
		if wn != null:
			var sy := (wn.global_basis.y).normalized()
			shaft_tilt_deg = rad_to_deg(acos(clampf(absf(sy.y), 0.0, 1.0)))
			var fwd_dot := sy.dot(Vector3(0.0, 0.0, 1.0))
			print("  MEASURE Speer (%s) idle='%s' shaft_y=(%.2f, %.2f, %.2f) tilt=%.1f deg fwd=%.2f" % [label, idle_nm, sy.x, sy.y, sy.z, shaft_tilt_deg, fwd_dot])
		if schild == "":
			pruefe(idle_nm != "Kampfstehen", "Speer (%s): kein altes 'Kampfstehen' (ist '%s')" % [label, idle_nm])
		pruefe(shaft_tilt_deg >= 18.0, "Speer (%s): Ruhelage nach vorn geneigt (%.1f deg >= 18.0 deg)" % [label, shaft_tilt_deg])

		# Angriffswahl: 8x nur Stossbewegungen (nie SS_SwordAttack*, nie Hieb!)
		var gewaehlt := {}
		var fremd: Array = []
		for _i in 8:
			if sp_fg.tween != null and sp_fg.tween.is_valid():
				sp_fg.tween.kill()
			sp_fg.tween = sp_fg.create_tween()
			sp_fg._ebene_angriff(gob_fg, false, Vector3(0.0, 0.0, -1.0), false, {}, 0.0)
			var sn := String(sp_fg.schlag_name)
			gewaehlt[sn] = int(gewaehlt.get(sn, 0)) + 1
			if not (sn in SPEER_STOESSE):
				fremd.append(sn)
		print("  MEASURE Speer (%s) Angriffe: %s" % [label, str(gewaehlt)])
		pruefe(fremd.is_empty(), "Speer (%s): nur Stoss-Bewegungen, keine Hiebe (fremd=%s)" % [label, str(fremd)])

		# 3D-Kapselpruefung (Schaft + Spitze statt nur letzte 24 %!)
		if sp_fg.tween != null and sp_fg.tween.is_valid():
			sp_fg.tween.kill()
		sp_fg.anim.play("P1_AttackB_tief", 0.0)
		sp_fg.anim.seek(0.45, true, true)
		await _warte_frames(2)
		var ks_full: Array = sp_fg._waffe_kapseln(false)
		var ks_stopp: Array = sp_fg._waffe_kapseln(true)
		var len_full := 0.0
		var len_stopp := 0.0
		for k: Array in ks_full:
			len_full = maxf(len_full, (k[0] as Vector3).distance_to(k[1] as Vector3))
		for k: Array in ks_stopp:
			len_stopp = maxf(len_stopp, (k[0] as Vector3).distance_to(k[1] as Vector3))
		print("  MEASURE Speer (%s) Kapsel voll=%.3f m, stopp=%.3f m" % [label, len_full, len_stopp])
		pruefe(len_stopp >= 1.25, "Speer (%s): _waffe_kapseln(true) deckt Schaft+Spitze ab (%.3f m >= 1.25 m)" % [label, len_stopp])

		# Echte 3D-Schaft-Durchdringungsprobe: Ziel steht genau am Schaft (bei 45 % zwischen Faust und Spitze), Hoehe passt an Goblin-Brust
		if not ks_full.is_empty() and not ks_stopp.is_empty():
			var a0: Vector3 = ks_full[0][0]
			var b0: Vector3 = ks_full[0][1]
			var mid_shaft: Vector3 = a0.lerp(b0, 0.45)
			gob_fg.position = Vector3(mid_shaft.x, mid_shaft.y - 0.55, mid_shaft.z)
			await _warte_frames(2)
			var luecke_full: float = Figur._stopp_luecke(sp_fg._waffe_kapseln(false), gob_fg.koerper(), 0)
			var luecke_stopp: float = Figur._stopp_luecke(sp_fg._waffe_kapseln(true), gob_fg.koerper(), 0)
			print("  MEASURE Speer (%s) Schaft-Durchstichprobe (mid_y=%.2f): voll=%.3f m, stopp=%.3f m" % [label, mid_shaft.y, luecke_full, luecke_stopp])
			pruefe(luecke_stopp <= 0.05, "Speer (%s): Schaft-Kontakt am Ziel wird erkannt (%.3f m <= 0.05 m)" % [label, luecke_stopp])
			gob_fg.position = Vector3.ZERO

		sp_fg.queue_free()
		await _warte_frames(2)

	# =========================================================================
	# 2. ZWEIHAND-WAFFEN
	# =========================================================================
	print("\n=== 2. ZWEIHAND-WAFFEN ===")
	for wid: String in ZWEI_WAFFEN:
		var dt := "BLUDGEONING" if wid == "maul" else "SLASHING"
		var zw_f := _baue_held(wid, "", true, false, dt, wid == "halberd")
		var zw_fg := _baue_figur(zw_f, Vector3(0.0, 0.0, -1.6), 0.0)
		await _warte_frames(6)
		var sk := zw_fg.find_child("Skeleton3D", true, false) as Skeleton3D
		var wn := _waffe_node(zw_fg, wid)
		pruefe(wn != null, "Zweihand %s: Modell haengt an der Hand" % wid)
		pruefe(sk != null and sk.has_node("FesteFaust"), "Zweihand %s: FesteFaust aktiv" % wid)
		var idle_nm := String(zw_fg.anim.current_animation) if zw_fg.anim else ""
		print("  MEASURE Zweihand %-11s idle='%s'" % [wid, idle_nm])
		pruefe(idle_nm != "Kampfstehen" and idle_nm != "", "Zweihand %s: kein altes 'Kampfstehen' (ist '%s')" % [wid, idle_nm])

		var gewaehlt := {}
		var fremd: Array = []
		for _i in 4:
			if zw_fg.tween != null and zw_fg.tween.is_valid():
				zw_fg.tween.kill()
			zw_fg.tween = zw_fg.create_tween()
			zw_fg._ebene_angriff(gob_fg, false, Vector3(0.0, 0.0, -1.6), false, {}, 0.0)
			var sn := String(zw_fg.schlag_name)
			gewaehlt[sn] = int(gewaehlt.get(sn, 0)) + 1
			if not (sn in ZWEI_HIEBE):
				fremd.append(sn)
		print("  MEASURE Zweihand %-11s Angriffe: %s" % [wid, str(gewaehlt)])
		pruefe(fremd.is_empty(), "Zweihand %s: nutzt Zweihand-Bewegungen %s (fremd=%s)" % [wid, str(ZWEI_HIEBE), str(fremd)])

		# Zurueck in Idle (Blend vollstaendig abklingen lassen) -> linke Stuetzhand an Grip_L messen
		if zw_fg.tween != null and zw_fg.tween.is_valid():
			zw_fg.tween.kill()
		zw_fg._idle()
		zw_fg.anim.play("P2_IdleBlock", 0.0)
		zw_fg.anim.seek(0.3, true)
		await _warte_frames(5)
		var grip_d := INF
		if wn != null:
			var gl_node := wn.find_child("Grip_L", true, false) as Node3D
			var gl_world := gl_node.global_position if gl_node != null else wn.global_transform * (GRIP_L_OFFSET[wid] as Vector3)
			var hl_world := _hand_l_zentrum(zw_fg)
			grip_d = gl_world.distance_to(hl_world)
			print("  DEBUG %-11s idle='%s' pos=%.2f gl=%s hl=%s w_pos=%s" % [wid, String(zw_fg.anim.current_animation), zw_fg.anim.current_animation_position, gl_world.snapped(Vector3(0.01,0.01,0.01)), hl_world.snapped(Vector3(0.01,0.01,0.01)), wn.global_position.snapped(Vector3(0.01,0.01,0.01))])
		print("  MEASURE Zweihand %-11s hand_l -> Grip_L = %.3f m" % [wid, grip_d])
		pruefe(grip_d <= 0.08, "Zweihand %s: linke Stuetzhand an Grip_L (%.3f m <= 0.08 m)" % [wid, grip_d])

		var ks_z: Array = zw_fg._waffe_kapseln(true)
		pruefe(not ks_z.is_empty(), "Zweihand %s: _waffe_kapseln(true) nicht leer" % wid)

		zw_fg.queue_free()
		await _warte_frames(2)

	# =========================================================================
	# 3. ARMBRUST
	# =========================================================================
	print("\n=== 3. ARMBRUST ===")
	var ws_txt := FileAccess.get_file_as_string("res://regeln/waffen_stopp.json")
	var ws_j: Variant = JSON.parse_string(ws_txt)
	var has_cb_ws: bool = ws_j is Dictionary and ((ws_j as Dictionary).get("klinge_ab", {}) as Dictionary).has("light_crossbow")
	pruefe(has_cb_ws, "waffen_stopp.json dokumentiert 'light_crossbow' in klinge_ab")

	var cb_f := _baue_held("light_crossbow", "", true, true, "PIERCING", false)
	var cb_fg := _baue_figur(cb_f, Vector3(0.0, 0.0, -2.5), 0.0)
	await _warte_frames(6)
	var sk_cb := cb_fg.find_child("Skeleton3D", true, false) as Skeleton3D
	var wn_cb := _waffe_node(cb_fg, "light_crossbow")
	pruefe(cb_fg._waffenhand() == "R", "Armbrust: _waffenhand() == 'R' (Pistolengriff rechts)")
	pruefe(wn_cb != null, "Armbrust: Modell haengt an der rechten Hand")
	pruefe(sk_cb != null and sk_cb.has_node("FesteFaust"), "Armbrust: FesteFaust aktiv")
	var has_cb_anim: bool = cb_fg.anim != null and cb_fg.anim.has_animation("Armbrust_Schuss")
	print("  MEASURE Armbrust has_anim=%s idle='%s'" % [str(has_cb_anim), String(cb_fg.anim.current_animation) if cb_fg.anim else ""])
	pruefe(has_cb_anim, "Armbrust: Animation 'Armbrust_Schuss' geladen")
	var cb_idle := String(cb_fg.anim.current_animation) if cb_fg.anim else ""
	pruefe(cb_idle != "Kampfstehen" and cb_idle != "", "Armbrust: kein altes 'Kampfstehen' (ist '%s')" % cb_idle)
	cb_fg._schuss_waehlen(false, true)
	pruefe(cb_fg.schuss != null, "Armbrust: _schuss_waehlen(false, true) aktiviert Schuss-Ablauf (nicht null)")
	var cb_grip_d := INF
	if wn_cb != null:
		var gl_cb_n := wn_cb.find_child("Grip_L", true, false) as Node3D
		var gl_cb := gl_cb_n.global_position if gl_cb_n != null else wn_cb.global_transform * (GRIP_L_OFFSET["light_crossbow"] as Vector3)
		var hl_cb := _hand_l_zentrum(cb_fg)
		cb_grip_d = gl_cb.distance_to(hl_cb)
		print("  DEBUG Armbrust gl=%s hl=%s tip=%s top=%s" % [gl_cb.snapped(Vector3(0.01,0.01,0.01)), hl_cb.snapped(Vector3(0.01,0.01,0.01)), wn_cb.global_basis.y.normalized().snapped(Vector3(0.01,0.01,0.01)), (-wn_cb.global_basis.z).normalized().snapped(Vector3(0.01,0.01,0.01))])
	print("  MEASURE Armbrust hand_l -> Grip_L = %.3f m" % cb_grip_d)
	pruefe(cb_grip_d <= 0.08, "Armbrust: linke Stuetzhand an Grip_L in READY (%.3f m <= 0.08 m)" % cb_grip_d)

	cb_fg.queue_free()
	gob_fg.queue_free()
	await _warte_frames(2)

	print("\nSPEERZWEIARMBRUST %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

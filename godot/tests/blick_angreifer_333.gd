# Testbuild 333 (VORRANG 3): Ausrichtung zum aktuellen Angreifer & Ausweichrichtung
# 1. Ebene: Nach eigenem Angriff auf Gegner A richtet blicke_jetzt() den Helden zum aktuellen Angreifer B aus
#    (auch wenn A naeher steht als B; Winkel <= 30°).
# 2. Ausweichen (Kampfort): Greift Gegner B aus >= 60° seitlich an und der Held weicht aus,
#    dreht sich der Rumpf <= 30° zu B und das Becken (pelvis) wandert nicht zu B hin
#    (max_t dot(pelvis_xz(t) - pelvis_xz(t0), norm(B_xz - Held_xz)) <= 0.05 m).
# 3. Abwehr (Kampfort mit Schild): Bei Angriff von B aus >= 60° dreht sich der Rumpf <= 30° zu B.
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/blick_angreifer_333.gd
extends SceneTree

const Tabellen = preload("res://regeln/tabellen.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Mars = preload("res://regeln/mars.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const BrsHeld = preload("res://regeln/brs_held.gd")

const BLICK_MAX := 30.0
const VOR_MAX_M := 0.05

var fehler := 0


func _initialize() -> void:
	_run.call_deferred()


func _pruefe(ok: bool, msg: String) -> void:
	if ok:
		print("gut  ", msg)
	else:
		print("FEHLER BLICK333 ", msg)
		fehler += 1


func _winkel_grad(yaw: float, von: Vector3, zu: Vector3) -> float:
	var vor := Vector3(sin(yaw), 0.0, cos(yaw))
	var d := Vector3(zu.x - von.x, 0.0, zu.z - von.z)
	if d.length() < 0.001:
		return 0.0
	return rad_to_deg(absf(vor.signed_angle_to(d, Vector3.UP)))


func _pelvis_xz(fig: Variant) -> Vector2:
	if fig == null or fig.model == null:
		return Vector2(fig.global_position.x, fig.global_position.z)
	var sk: Skeleton3D = fig._find(fig.model, "Skeleton3D") as Skeleton3D
	if sk == null:
		return Vector2(fig.global_position.x, fig.global_position.z)
	var bi := sk.find_bone("pelvis")
	if bi < 0:
		return Vector2(fig.global_position.x, fig.global_position.z)
	var gp: Vector3 = sk.global_transform * sk.get_bone_global_pose(bi).origin
	return Vector2(gp.x, gp.z)


func _baue_kampfort(mit_schild: bool, seed_val: int) -> Kampfort:
	var tables: Dictionary = Tabellen.lade()
	var skills := {}
	for s: Dictionary in tables["skills"]:
		skills[s["id"]] = s
	var dice := Wuerfel.new(seed_val)
	var hw := BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat")
	hw.stufe = 3
	hw.voll()
	hw.ausruestung["MAIN_HAND"] = {"uid": 1, "base": "longsword", "rarity": "COMMON", "ilvl": 3, "guete": 0, "rolls": [], "unique": ""}
	if mit_schild:
		hw.ausruestung["OFF_HAND"] = {"uid": 2, "base": "round_shield", "rarity": "COMMON", "ilvl": 3, "guete": 0, "rolls": [], "unique": ""}
	else:
		hw.ausruestung.erase("OFF_HAND")
	var blatt: Dictionary = Aufruf.blatt(hw, null)
	blatt["brs"] = hw.kampfblatt(hw.stufe, hw.getragen(), hw.geuebt)
	var hero := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), blatt, int(hw.max_leben()), null, skills)
	hero.hp = int(hw.max_leben())
	var monsters := {}
	for mo: Dictionary in tables["monsters"]:
		monsters[mo["id"]] = mo
	var foes: Array = Aufruf.gegner("GOBLINS", monsters, dice)
	var kf := Kampfort.new()
	kf.ort = "wald"
	kf.platz = "lichtung"
	kf.tageszeit = "tag"
	kf.tempo = 1.0
	kf.setup([hero], foes, tables, {"potion": 2}, func(_o: Variant) -> void: pass, seed_val, {})
	kf.mars.kerbe = true
	kf.mars.arena_an = true
	root.add_child(kf)
	return kf


func _run() -> void:
	seed(7)
	# --- 1) Ebene: nach eigenem Angriff auf A (naeher) greift B (weiter, 90°) an ---
	var kf_eb := _baue_kampfort(false, 7)
	for _i in 6:
		await process_frame
	kf_eb.verhuellt = false
	var e: Variant = kf_eb.mars._ebene()
	var hero: Mars.Fighter = kf_eb.mars.find("hero")
	var g1: Mars.Fighter = kf_eb.mars.find("gob1") # A (naeher, 0°)
	var g2: Mars.Fighter = kf_eb.mars.find("gob2") # B (weiter, 90°)
	var g3: Mars.Fighter = kf_eb.mars.find("gob3")
	kf_eb.mars.arena_punkte["hero"] = Vector2(0.0, 0.0)
	kf_eb.mars.arena_punkte["gob1"] = Vector2(1.4, 0.0)
	kf_eb.mars.arena_punkte["gob2"] = Vector2(0.0, -2.0)
	if g3 != null:
		kf_eb.mars.arena_punkte["gob3"] = Vector2(4.0, 2.0)
	e._sync()
	var _s1: Dictionary = e.schlag(hero, g1) # eigener Angriff auf A
	var _s2: Dictionary = e.schlag(g2, hero) # Angriff von B (weiter weg als A!)
	var bl: Dictionary = e.blicke_jetzt(true)
	var soll_b := Vector2(0.0, -2.0).angle()
	var diff_b := rad_to_deg(absf(angle_difference(float(bl.get("hero", 0.0)), soll_b)))
	_pruefe(diff_b <= BLICK_MAX, "Ebene blicke_jetzt nach Angriff von B (weiter als A): %.1f° zu B (<= %.0f°)" % [diff_b, BLICK_MAX])
	kf_eb.queue_free()
	for _i in 3:
		await process_frame

	# --- 2) Live-Kampfort Ausweichen: Held schaut auf A (0°), B greift aus 90° an (EVADED) ---
	var kf_d := _baue_kampfort(false, 7)
	for _i in 10:
		await process_frame
	kf_d.verhuellt = false
	for _i in 10:
		await process_frame
	var hfig: Variant = kf_d.figures.get("hero")
	var fig_a: Variant = kf_d.figures.get("gob1")
	var fig_b: Variant = kf_d.figures.get("gob2")
	var fig_c: Variant = kf_d.figures.get("gob3")
	kf_d.mars.arena_punkte["hero"] = Vector2(0.0, 0.0)
	kf_d.mars.arena_punkte["gob1"] = Vector2(1.4, 0.0)
	kf_d.mars.arena_punkte["gob2"] = Vector2(0.0, -1.8)
	if kf_d.mars.find("gob3") != null:
		kf_d.mars.arena_punkte["gob3"] = Vector2(3.5, 2.0)
	kf_d.mars._ebene()._sync()
	hfig.snap_to(kf_d.ebene_welt(Vector2(0.0, 0.0)))
	hfig.rotation.y = kf_d.ebene_yaw(0.0)
	hfig.ebene_blick = kf_d.ebene_yaw(0.0)
	fig_a.snap_to(kf_d.ebene_welt(Vector2(1.4, 0.0)))
	fig_b.snap_to(kf_d.ebene_welt(Vector2(0.0, -1.8)))
	if fig_c != null:
		fig_c.snap_to(kf_d.ebene_welt(Vector2(3.5, 2.0)))
	if hfig.tween and hfig.tween.is_running():
		hfig.tween.kill()
	hfig._play("P1_IdleCombat", 0.0)
	await process_frame

	var b_pos: Vector3 = fig_b.global_position
	var h_pos0: Vector3 = hfig.global_position
	var dir_to_b := Vector2(b_pos.x - h_pos0.x, b_pos.z - h_pos0.z).normalized()
	var hp_snap := {}
	var places_snap := {}
	var sp_snap := {}
	for f: Mars.Fighter in kf_d.mars.all:
		hp_snap[f.id] = f.hp
		places_snap[f.id] = f.place
		sp_snap[f.id] = f.sp
	var sch_b: Dictionary = kf_d.mars._ebene().schlag(kf_d.mars.find("gob2"), kf_d.mars.find("hero"))
	var bl_b: Dictionary = kf_d.mars._ebene().blicke_jetzt(true)
	var ev_dodge := {
		"text": "",
		"actor": "gob2",
		"target": "hero",
		"damage": 0,
		"hp": hp_snap,
		"places": places_snap,
		"intents": {},
		"roll": ["BRS", 85, 0, 50, false, 0, false, false],
		"queue": kf_d.mars.queue(),
		"sp": sp_snap,
		"answer": false,
		"wound": false,
		"spell": null,
		"cue": "EVADED",
		"fehl": "Ausweichen",
		"status": {},
		"hidden": {},
		"wucht": null,
		"schlag": sch_b,
		"punkte": kf_d.mars.arena_punkte.duplicate(),
		"blicke": bl_b,
		"gl": {}
	}
	# Wait cleanly until dodge completes while tracking torso angle & pelvis XZ motion
	kf_d._play_say(ev_dodge)
	var p0: Vector2 = _pelvis_xz(hfig)
	var max_toward := -INF
	var angle_at_dodge := 999.0
	var dodge_seen := false
	var dodge_anim := ""
	for _fr in 60:
		await process_frame
		var ca := String(hfig.anim.current_animation) if hfig.anim != null else ""
		if ca == "Ausweichen" or ca.begins_with("Pro_Dodge"):
			if not dodge_seen:
				dodge_seen = true
				dodge_anim = ca
				p0 = _pelvis_xz(hfig)
				angle_at_dodge = _winkel_grad(hfig.rotation.y, hfig.global_position, b_pos)
			var cur_p: Vector2 = _pelvis_xz(hfig)
			max_toward = maxf(max_toward, (cur_p - p0).dot(dir_to_b))
	if not dodge_seen:
		# Fallback if animations weren't present (CI without purchase models): check ebene_blick directly
		var eb_ang := _winkel_grad(kf_d.ebene_yaw(float(bl_b.get("hero", 0.0))), h_pos0, b_pos)
		_pruefe(eb_ang <= BLICK_MAX, "Ausweichen (ohne Kaufmodelle) Ebene-Blick zu B: %.1f° (<= %.0f°)" % [eb_ang, BLICK_MAX])
	else:
		_pruefe(angle_at_dodge <= BLICK_MAX, "Ausweichen (%s) Rumpf zu Angreifer B: %.1f° (<= %.0f°)" % [dodge_anim, angle_at_dodge, BLICK_MAX])
		_pruefe(max_toward <= VOR_MAX_M, "Ausweichen (%s) pelvis Bewegung zu B hin: %.3f m (<= %.2f m)" % [dodge_anim, max_toward, VOR_MAX_M])
	kf_d.queue_free()
	for _i in 3:
		await process_frame

	# --- 3) Live-Kampfort Abwehr (mit Schild): Held schaut auf A (0°), B greift aus 90° an ---
	var kf_a := _baue_kampfort(true, 7)
	for _i in 10:
		await process_frame
	kf_a.verhuellt = false
	for _i in 10:
		await process_frame
	var hfig_a: Variant = kf_a.figures.get("hero")
	var fig_ab: Variant = kf_a.figures.get("gob2")
	kf_a.mars.arena_punkte["hero"] = Vector2(0.0, 0.0)
	kf_a.mars.arena_punkte["gob1"] = Vector2(1.4, 0.0)
	kf_a.mars.arena_punkte["gob2"] = Vector2(0.0, -1.8)
	kf_a.mars._ebene()._sync()
	hfig_a.snap_to(kf_a.ebene_welt(Vector2(0.0, 0.0)))
	hfig_a.rotation.y = kf_a.ebene_yaw(0.0)
	hfig_a.ebene_blick = kf_a.ebene_yaw(0.0)
	fig_ab.snap_to(kf_a.ebene_welt(Vector2(0.0, -1.8)))
	if hfig_a.tween and hfig_a.tween.is_running():
		hfig_a.tween.kill()
	await process_frame
	var b_pos_a: Vector3 = fig_ab.global_position
	hfig_a.abwehr(800, "nah", b_pos_a, true, false, "SS_BlockMedium1", 600)
	for _fr in 25:
		await process_frame
	if hfig_a._ss():
		var ang_abw := _winkel_grad(hfig_a.rotation.y, hfig_a.global_position, b_pos_a)
		_pruefe(ang_abw <= BLICK_MAX, "Abwehr (mit Schild) Rumpf zu Angreifer B: %.1f° (<= %.0f°)" % [ang_abw, BLICK_MAX])
	kf_a.queue_free()
	for _i in 3:
		await process_frame

	print("BLICK333 %s" % ("gut (0 Fehler)" if fehler == 0 else "%d Fehler" % fehler))
	quit(1 if fehler > 0 else 0)

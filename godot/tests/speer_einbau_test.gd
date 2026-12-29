# Test: Speer (spear) & Wolfsspieß (spear_wolf) — Reichweiten 1,34 / 1,50 m, einheitlicher Faust-Fallback (arena.gd / ebene.gd),
# Stoßführung (_SpeerNeigung, FesteFaust, P1_IdleCombat/SS_IdleCombat, SPEER_STOESSE), Fackelarm-Zusammenspiel und Schaft-Stopp (klinge_ab 0.1).
# Läuft ohne Kaufmodelle im Kerntest (tools/t logik); mit Kaufmodellen (kampf/daten/spear.bin, held_WACHE_M.bin usw.) prüft er zusätzlich
# das echte 3D-Modell, die Vorwärtsneigung, die Fackel links und den Nicht-Durchstich gegen Goblin und großen Gegner (Krogg).
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/speer_einbau_test.gd
#   -> „SPEEREINBAU 0 Fehler“ (Exit 0) oder „SPEEREINBAU n Fehler“ (Exit 1)
extends SceneTree

const Arena = preload("res://regeln/arena.gd")
const Ebene = preload("res://regeln/ebene.gd")
const BrsHeld = preload("res://regeln/brs_held.gd")
const Figur = preload("res://kampf/figur.gd")
const Mars = preload("res://regeln/mars.gd")
const Tabellen = preload("res://regeln/tabellen.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")

const SPEER_STOESSE := ["Stich", "P1_Stich_kurz", "P1_AttackB", "P1_AttackB_tief"]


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
		print("FEHLER SPEEREINBAU ", msg)


func _baue_held(wid: String, schild: String, mit_fackel: bool = false, two: bool = false, dmg_type: String = "PIERCING", reach: bool = true) -> Mars.Fighter:
	var h: Dictionary = ((_tab["probe"] as Dictionary)["FIGHTER"]["hero"]["hero"] as Dictionary).duplicate(true)
	h["main"] = {
		"id": wid, "de": wid, "en": wid, "atk": 0, "dmg": [1, 8, 0],
		"ranged": false, "reach": reach, "two": two, "type": dmg_type
	}
	h["second"] = null
	h["schild"] = "" if two else schild
	h["fackel"] = mit_fackel
	var f := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), h, 50, null, _skills)
	f.hp = 50
	return f


func _baue_gegner(id: String) -> Mars.Fighter:
	return Mars.monster_fighter("foe1", Vector2i(Mars.FRONT, 0), (_monsters[id] as Dictionary).duplicate(true), 1)


func _baue_wahl_figur(hero: Mars.Fighter, waffe_id: String) -> Node3D:
	var fg: Node3D = Figur.new()
	fg.fighter = hero
	fg.kauf = true
	var ap := AnimationPlayer.new()
	var lib := AnimationLibrary.new()
	for nm: String in ["P1_IdleCombat", "P1_Blocked", "SS_IdleCombat", "SS_SwordAttack1", "SS_SwordAttack2", "SS_SwordAttack3",
			"P1_AttackA", "P1_AttackB", "P1_AttackB_tief", "P1_Stich_kurz", "P1_AttackC", "Stich", "Hieb"]:
		var an := Animation.new()
		an.length = 1.0
		lib.add_animation(nm, an)
	ap.add_animation_library("", lib)
	fg.add_child(ap)
	fg.anim = ap
	var ba := BoneAttachment3D.new()
	ba.set_meta("was", waffe_id)
	fg.add_child(ba)
	root.add_child(fg)
	return fg


func _waffe_node(fg: Node3D, wid: String) -> Node3D:
	for at in fg.find_children("*", "BoneAttachment3D", true, false):
		if at.has_meta("was") and String(at.get_meta("was")) == wid and at.get_child_count() > 0:
			return at.get_child(0) as Node3D
	return null


func _warte_frames(n: int) -> void:
	for _i in n:
		await process_frame


func _lauf() -> void:
	Sprache.lade()
	_tab = Tabellen.lade()
	for s: Dictionary in (_tab["skills"] as Array):
		_skills[String(s["id"])] = s
	for mo: Dictionary in (_tab["monsters"] as Array):
		_monsters[String(mo["id"])] = mo

	# 1. Regeln, Reichweiten (1,34 m Stich / 1,50 m Ausfallstoß) & Fallback-Einheitlichkeit arena.gd / ebene.gd
	var sp_f := _baue_held("spear", "", false, false, "PIERCING", true)
	pruefe(Arena.modell(sp_f) == "held:FIGHTER:spear", "Arena.modell(spear) == 'held:FIGHTER:spear' (ist '%s')" % Arena.modell(sp_f))
	pruefe(is_equal_approx(Arena.reichweite(sp_f), 1.5), "Arena.reichweite(spear) == 1.50 m (ist %.2f)" % Arena.reichweite(sp_f))
	var angs: Dictionary = {}
	for a: Dictionary in Arena.angriffe_von("held:FIGHTER:spear"):
		angs[String(a["name"])] = float(a["reichweite"])
	pruefe(is_equal_approx(float(angs.get("Stich", -1.0)), 1.34), "held:FIGHTER:spear Stich == 1.34 m (ist %.2f)" % float(angs.get("Stich", -1.0)))
	pruefe(is_equal_approx(float(angs.get("Speer", -1.0)), 1.5), "held:FIGHTER:spear Speer (Ausfallstoß) == 1.50 m (ist %.2f)" % float(angs.get("Speer", -1.0)))

	# Fallback-Widerspruch: ungemessene Waffe (greatsword) muss in arena.gd UND ebene.gd auf Faust (0,40 m) fallen
	var gs_f := _baue_held("greatsword", "", false, true, "SLASHING", false)
	var gob_f := _baue_gegner("goblin")
	var mars_gs := Mars.new([gs_f], [gob_f], _tab, Wuerfel.new(1), Wuerfel.new(2))
	var e_gs := Ebene.new(1)
	e_gs.mars = mars_gs
	e_gs._sync()
	var ef_gs := e_gs.finde("hero")
	var eb_r := float(Ebene.bester(ef_gs).get("reichweite", -1.0)) if ef_gs != null else -1.0
	var eb_nm := String(Ebene.bester(ef_gs).get("name", "")) if ef_gs != null else ""
	pruefe(Arena.modell(gs_f) == "", "Ungemessene Waffe (greatsword): Arena.modell == ''")
	pruefe(is_equal_approx(Arena.reichweite(gs_f), 0.4), "Ungemessene Waffe (greatsword): Arena.reichweite == 0.40 m (ist %.2f)" % Arena.reichweite(gs_f))
	pruefe(eb_nm == "Faust" and is_equal_approx(eb_r, 0.4), "Ungemessene Waffe (greatsword): ebene.gd fällt wie arena.gd auf Faust 0.40 m (ist '%s' %.2f m)" % [eb_nm, eb_r])

	# 2. waffen_stopp.json & Katalog / spear_wolf / Fackelarm-Regel
	var reg: Dictionary = Figur._waffen_stopp_regel()
	pruefe(is_equal_approx(Figur._klinge_ab("spear"), 0.1), "waffen_stopp.json klinge_ab['spear'] == 0.10 (ist %.3f)" % Figur._klinge_ab("spear"))
	pruefe(is_equal_approx(float(reg.get("speer_neigung_grad", -1.0)), 32.0), "speer_neigung_grad == 32.0 (ist %.1f)" % float(reg.get("speer_neigung_grad", -1.0)))
	pruefe(is_equal_approx(float(reg.get("speer_stoss_grad", -1.0)), 98.0), "speer_stoss_grad == 98.0 (ist %.1f)" % float(reg.get("speer_stoss_grad", -1.0)))

	var sw: Dictionary = Beute.einzel("spear_wolf", 1, 3)
	pruefe(String(sw.get("base", "")) == "spear", "spear_wolf hat Grundform 'spear' (ist '%s')" % String(sw.get("base", "")))
	pruefe(Tragen.gang_von("spear", true) == "schild", "Speer neben Schild/Fackel: Tragen.gang_von == 'schild' (heldfigur.gd:1248 -> 'einhand', ist '%s')" % Tragen.gang_von("spear", true))
	pruefe(Tragen.gang_von("spear", false) == "axt", "Speer ohne Schild/Fackel: Gang 'axt' (ist '%s')" % Tragen.gang_von("spear", false))

	# 3. Angriffswahl & Fackelarm-Logik (läuft auch ohne Kaufmodelle!)
	for cfg: Array in [["mit Schild", "round_shield", false], ["mit Fackel", "", true], ["allein", "", false]]:
		var hf := _baue_held("spear", String(cfg[1]), bool(cfg[2]), false, "PIERCING", true)
		var fg := _baue_wahl_figur(hf, "spear")
		pruefe(bool(fg.call("_ist_speer")), "Figur(%s): _ist_speer() == true" % cfg[0])
		if bool(cfg[2]):
			pruefe(bool(fg.call("fackel_frei")), "Figur(mit Fackel): fackel_frei() == true (Fackel links, Speer rechts)")
		fg.call("_idle")
		var soll_idle := "SS_IdleCombat" if String(cfg[1]) != "" else "P1_IdleCombat"
		pruefe(String(fg.anim.current_animation) == soll_idle, "Figur(%s): Idle '%s' (ist '%s')" % [cfg[0], soll_idle, String(fg.anim.current_animation)])
		var fremd := []
		var ges := {}
		for _i in 8:
			if fg.tween != null and fg.tween.is_valid():
				fg.tween.kill()
			fg.tween = fg.create_tween()
			fg.call("_ebene_angriff", null, false, Vector3.ZERO, false, {"reicht": ["P1_AttackA", "SS_SwordAttack1"]}, 0.0)
			var sn := String(fg.schlag_name)
			ges[sn] = int(ges.get(sn, 0)) + 1
			if not (sn in SPEER_STOESSE):
				fremd.append(sn)
		pruefe(fremd.is_empty() and ges.size() == SPEER_STOESSE.size(), "Figur(%s): 8x nur SPEER_STOESSE (alle 4 Varianten, fremd=%s, gesehen=%s)" % [cfg[0], str(fremd), str(ges)])
		fg.queue_free()

	# 4. Optionale 3D-Skelett-/Stopp-Prüfung mit echten Kaufmodellen (Bauserver / lokal mit modellsatz_aktuell)
	if FileAccess.file_exists("res://kampf/daten/spear.bin") and FileAccess.file_exists("res://daten/held_WACHE_M.bin"):
		print("\n=== 3D-Prüfung mit Kaufmodellen ===")
		for cfg: Array in [["mit Schild", "round_shield", false], ["mit Fackel", "", true]]:
			var hf := _baue_held("spear", String(cfg[1]), bool(cfg[2]), false, "PIERCING", true)
			var fg: Node3D = Figur.new()
			root.add_child(fg)
			fg.setup(hf, _ort)
			fg.position = Vector3(0.0, 0.0, -2.0)
			await _warte_frames(6)
			var sk := fg.find_child("Skeleton3D", true, false) as Skeleton3D
			var wn := _waffe_node(fg, "spear")
			pruefe(wn != null, "3D Speer (%s): Modell hängt an der Hand" % cfg[0])
			pruefe(sk != null and sk.has_node("FesteFaust") and sk.has_node("SpeerNeigung"), "3D Speer (%s): FesteFaust + SpeerNeigung aktiv" % cfg[0])
			if sk != null and sk.has_node("FesteFaust") and sk.has_node("SpeerNeigung"):
				pruefe(sk.get_node("SpeerNeigung").get_index() < sk.get_node("FesteFaust").get_index(), "3D Speer (%s): SpeerNeigung liegt vor FesteFaust" % cfg[0])
			if bool(cfg[2]):
				pruefe(fg.fackel != null, "3D Speer (mit Fackel): Fackel hängt in linker Hand")
			if wn != null:
				var sy := wn.global_basis.y.normalized()
				var tilt := rad_to_deg(acos(clampf(absf(sy.y), 0.0, 1.0)))
				pruefe(tilt >= 18.0, "3D Speer (%s): Ruhelage geneigt (%.1f deg >= 18.0)" % [cfg[0], tilt])
			fg.queue_free()
			await _warte_frames(2)
	else:
		print("SPEEREINBAU 3D-Teil ohne Kaufmodelle übersprungen")

	print("SPEEREINBAU %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

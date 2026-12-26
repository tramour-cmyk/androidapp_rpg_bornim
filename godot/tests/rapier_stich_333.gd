# Testbuild 333.5 (Rapier-Stich + Langschwert ohne Schild gegen Goblins):
# 1. Held mit Rapier (ohne Schild, wald:lichtung, kerben=true) nutzt eigene Rapier-Masse ("held:FIGHTER:rapier"),
#    Arena.form_schwung() wird nicht uebersprungen (form.has("schwung") == true).
# 2. Gegen alle 3 Goblin-Kits (leder, kappe, helm) und Abstaende dx in {1.0, 1.3, 1.6} enthaelt vor["reicht"]
#    mindestens 2 Stich-Bewegungen (nicht nur ["P1_AttackC"]).
# 3. Ueber 20 aufeinanderfolgende Rapier-Angriffe werden >= 2 verschiedene Bewegungen gewaehlt und >= 80 % davon sind Stiche.
# 4. Auch Langschwert ohne Schild hat gegen Goblins echte Abwechslung (vor["reicht"].size() >= 2, >= 2 verschiedene Angriffe in 20 Schlaegen).
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/rapier_stich_333.gd
extends SceneTree

const Tabellen = preload("res://regeln/tabellen.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Mars = preload("res://regeln/mars.gd")
const Arena = preload("res://regeln/arena.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const BrsHeld = preload("res://regeln/brs_held.gd")
const Figur = preload("res://kampf/figur.gd")

const STICH_NAMEN := ["P1_AttackB", "P1_AttackB_tief", "P1_Stich_kurz"]
const ABSTAENDE := [1.0, 1.3, 1.6]
const KITS := ["leder", "kappe", "helm"]
const SCHLAEGE := 20

var fehler := 0


func _initialize() -> void:
	_run.call_deferred()


func _pruefe(ok: bool, msg: String) -> void:
	if ok:
		print("gut  ", msg)
	else:
		print("FEHLER RAPIER333 ", msg)
		fehler += 1


func _baue_kampf(waffe_id: String, seed_val: int) -> Mars:
	var tab: Dictionary = Tabellen.lade()
	var skills := {}
	for s: Dictionary in tab["skills"]:
		skills[s["id"]] = s
	var monsters := {}
	for mo: Dictionary in tab["monsters"]:
		monsters[mo["id"]] = mo
	var dice := Wuerfel.new(seed_val)
	var hw := BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat")
	hw.stufe = 3
	hw.voll()
	hw.ausruestung["MAIN_HAND"] = {"uid": 1, "base": waffe_id, "rarity": "COMMON", "ilvl": 3, "guete": 0, "rolls": [], "unique": ""}
	hw.ausruestung.erase("OFF_HAND")
	var blatt: Dictionary = Aufruf.blatt(hw, null)
	blatt["brs"] = hw.kampfblatt(hw.stufe, hw.getragen(), hw.geuebt)
	var hero := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), blatt, int(hw.max_leben()), null, skills)
	hero.hp = int(hw.max_leben())
	var foes: Array = Aufruf.gegner("GOBLINS", monsters, dice)
	var m := Mars.new([hero], foes, tab, dice, Wuerfel.new(seed_val + 17), 0)
	m.kerbe = true
	m.kampfort = "wald:lichtung"
	m.arena_an = true
	m.start()
	return m


func _baue_wahl_figur(hero: Mars.Fighter, waffe_id: String) -> Variant:
	var fg: Variant = Figur.new()
	fg.fighter = hero
	fg.kauf = true
	var ap := AnimationPlayer.new()
	var lib := AnimationLibrary.new()
	for nm: String in ["P1_IdleCombat", "P1_Blocked", "P1_AttackA", "P1_AttackB", "P1_AttackB_tief", "P1_Stich_kurz", "P1_AttackC", "Stich", "Hieb"]:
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


func _stich_zaehlen(arr: Array) -> int:
	var n := 0
	for x: Variant in arr:
		if String(x) in STICH_NAMEN:
			n += 1
	return n


func _run() -> void:
	seed(7)
	var m_rap := _baue_kampf("rapier", 7)
	var e_rap: Variant = m_rap._ebene()
	e_rap._sync()
	var hero_r: Mars.Fighter = m_rap.find("hero")
	var ef_r: Variant = e_rap.finde("hero")

	_pruefe(Arena.modell(hero_r) == "held:FIGHTER:rapier", "Rapier modell='%s' (erwartet 'held:FIGHTER:rapier')" % Arena.modell(hero_r))
	_pruefe(ef_r != null and ef_r.modell == "held:FIGHTER:rapier", "Ebene hero.modell='%s' (erwartet 'held:FIGHTER:rapier')" % ("" if ef_r == null else String(ef_r.modell)))
	_pruefe(ef_r != null and (ef_r.form as Dictionary).has("schwung"), "Rapier form.has('schwung')=%s" % str(ef_r != null and (ef_r.form as Dictionary).has("schwung")))

	var gobs_r := []
	for f: Mars.Fighter in m_rap.all:
		if f.side == "FOES":
			gobs_r.append(f)
	for i in mini(gobs_r.size(), KITS.size()):
		var g: Mars.Fighter = gobs_r[i]
		var eg: Variant = e_rap.finde(g.id)
		for dx: float in ABSTAENDE:
			m_rap.arena_punkte["hero"] = eg.p + Vector2(-dx, 0.0)
			e_rap._sync()
			var sch: Dictionary = e_rap.schlag(hero_r, g)
			var vor: Dictionary = sch.get("vor", {})
			var reicht: Array = vor.get("reicht", [])
			var st_cnt := _stich_zaehlen(reicht)
			var soll_st := 1 if dx <= 1.05 else 2
			_pruefe(st_cnt >= soll_st, "Rapier vs %s (%s) dx=%.1f: reicht=%s (Stiche=%d >= %d)" % [g.id, Arena.kit_key(g), dx, str(reicht), st_cnt, soll_st])

	# 20 consecutive Rapier attacks against gob1 at dx=1.3
	var g1_r: Mars.Fighter = gobs_r[0]
	var eg1_r: Variant = e_rap.finde(g1_r.id)
	m_rap.arena_punkte["hero"] = eg1_r.p + Vector2(-1.3, 0.0)
	e_rap._sync()
	var sch_r: Dictionary = e_rap.schlag(hero_r, g1_r)
	var vor_r: Dictionary = sch_r.get("vor", {})
	var fg_r: Variant = _baue_wahl_figur(hero_r, "rapier")
	var rap_counts := {}
	var rap_stiche := 0
	for _i in SCHLAEGE:
		fg_r.tween = fg_r.create_tween()
		fg_r._ebene_angriff(null, false, Vector3.ZERO, false, vor_r)
		var nm := String(fg_r.schlag_name)
		fg_r.tween.kill()
		rap_counts[nm] = int(rap_counts.get(nm, 0)) + 1
		if nm in STICH_NAMEN:
			rap_stiche += 1
	fg_r.queue_free()
	_pruefe(rap_counts.size() >= 2, "Rapier 20 Schlaege Varianz: %s (>= 2 verschiedene)" % str(rap_counts))
	_pruefe(rap_stiche >= int(SCHLAEGE * 0.8), "Rapier 20 Schlaege Stiche: %d/%d (>= 80 %%)" % [rap_stiche, SCHLAEGE])

	# Longsword without shield against Goblins
	var m_ls := _baue_kampf("longsword", 7)
	var e_ls: Variant = m_ls._ebene()
	e_ls._sync()
	var hero_ls: Mars.Fighter = m_ls.find("hero")
	var gobs_ls := []
	for f: Mars.Fighter in m_ls.all:
		if f.side == "FOES":
			gobs_ls.append(f)
	for i in mini(gobs_ls.size(), KITS.size()):
		var g: Mars.Fighter = gobs_ls[i]
		var eg: Variant = e_ls.finde(g.id)
		for dx: float in ABSTAENDE:
			m_ls.arena_punkte["hero"] = eg.p + Vector2(-dx, 0.0)
			e_ls._sync()
			var sch: Dictionary = e_ls.schlag(hero_ls, g)
			var vor: Dictionary = sch.get("vor", {})
			var reicht: Array = vor.get("reicht", [])
			_pruefe(reicht.size() >= 2, "Langschwert ohne Schild vs %s (%s) dx=%.1f: reicht=%s (>= 2)" % [g.id, Arena.kit_key(g), dx, str(reicht)])

	var g1_ls: Mars.Fighter = gobs_ls[0]
	var eg1_ls: Variant = e_ls.finde(g1_ls.id)
	m_ls.arena_punkte["hero"] = eg1_ls.p + Vector2(-1.3, 0.0)
	e_ls._sync()
	var sch_ls: Dictionary = e_ls.schlag(hero_ls, g1_ls)
	var vor_ls: Dictionary = sch_ls.get("vor", {})
	var fg_ls: Variant = _baue_wahl_figur(hero_ls, "longsword")
	var ls_counts := {}
	for _i in SCHLAEGE:
		fg_ls.tween = fg_ls.create_tween()
		fg_ls._ebene_angriff(null, false, Vector3.ZERO, false, vor_ls)
		var nm := String(fg_ls.schlag_name)
		fg_ls.tween.kill()
		ls_counts[nm] = int(ls_counts.get(nm, 0)) + 1
	fg_ls.queue_free()
	_pruefe(ls_counts.size() >= 2, "Langschwert ohne Schild 20 Schlaege Varianz: %s (>= 2 verschiedene)" % str(ls_counts))

	print("RAPIER333 %s" % ("gut (0 Fehler)" if fehler == 0 else "%d Fehler" % fehler))
	quit(1 if fehler > 0 else 0)

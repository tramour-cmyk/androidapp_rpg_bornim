extends SceneTree
# K1-014: Stich mit Schwert (Langschwert, Kurzschwert) und Rapier auch mit Schild.
#
# Teil A (laeuft immer, auch im Kerntest ohne Kaufmodelle):
#   1. Prueft daten/stich_schild.json (Waffenlisten, Stiche, Schildarm, Blenden).
#   2. Prueft Arena.form_hand mit & ohne Schild (ohne Schild unveraendert; mit Schild behalten
#      longsword & rapier P1_AttackB + P1_AttackB_tief, dagger/axe bleiben ohne Stich).
#   3. Prueft Ebene.vorstoss & Figur._ebene_angriff Wahl fuer longsword, shortsword & rapier mit Schild.
# Teil B (sperrend im CI mit Kaufmodellen; ohne Modelle nur bei KERNTEST=1 ueberspringbar):
#   1. Alle 5 Voelker (HUMAN, ELF, DWARF, HALFLING, HALF_ORC) mit longsword+round_shield & rapier+round_shield
#      sowie HUMAN mit shortsword+round_shield & longsword+shield:
#      SS_IdleCombat -> P1_AttackB / P1_AttackB_tief -> SS_IdleCombat bei 30 fps ohne Clipping
#      (Schild-Koerper >= 0, Schild-Waffe >= 0, Schild-Schwertarm >= 0) und ohne Hand-Sprung.
#   2. Echter Kampfort (longsword+round_shield vs SKELETT, rapier+round_shield vs GOBLINS):
#      Stich loest im Kampf aus, ohne Schild-Clipping und ohne Skriptfehler.
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/stich_schild_k1_014.gd -> "STICH_SCHILD_K1_014 0 Fehler ..."

const Arena = preload("res://regeln/arena.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Figur = preload("res://kampf/figur.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Mars = preload("res://regeln/mars.gd")
const Tabellen = preload("res://regeln/tabellen.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")

const VOELKER := ["HUMAN", "ELF", "DWARF", "HALFLING", "HALF_ORC"]
const STICHE := ["P1_AttackB", "P1_AttackB_tief"]
const SS_HIEBE := ["SS_SwordAttack1", "SS_SwordAttack2", "SS_SwordAttack3"]

var fehler := 0
var fehler_a := 0
var fehler_b := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _pruefe(ok: bool, was: String, teil := "A") -> void:
	if not ok:
		fehler += 1
		if teil == "A":
			fehler_a += 1
		else:
			fehler_b += 1
		print("FEHLER K1_014 [%s] %s" % [teil, was])


func _baue_kampf(waffe: String, schild: String, gegner: String, saat := 7) -> Mars:
	var tab: Dictionary = Tabellen.lade()
	var skills := {}
	for s: Dictionary in tab["skills"]:
		skills[s["id"]] = s
	var monsters := {}
	for mo: Dictionary in tab["monsters"]:
		monsters[mo["id"]] = mo
	var dice := Wuerfel.new(saat)
	var hw := BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat")
	hw.stufe = 3
	hw.voll()
	hw.ausruestung["MAIN_HAND"] = {"uid": 1, "base": waffe, "rarity": "COMMON", "ilvl": 3, "guete": 0, "rolls": [], "unique": ""}
	if schild == "":
		hw.ausruestung.erase("OFF_HAND")
	else:
		hw.ausruestung["OFF_HAND"] = {"uid": 2, "base": schild, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": ""}
	var blatt: Dictionary = Aufruf.blatt(hw, null)
	blatt["brs"] = hw.kampfblatt(hw.stufe, hw.getragen(), hw.geuebt)
	var hero := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), blatt, int(hw.max_leben()), null, skills)
	hero.hp = int(hw.max_leben())
	var foes: Array = Aufruf.gegner(gegner, monsters, dice)
	var m := Mars.new([hero], foes, tab, dice, Wuerfel.new(saat + 17), 0)
	m.kerbe = true
	m.kampfort = "wald:lichtung"
	m.arena_an = true
	m.start()
	return m


func _baue_wahl_figur(hero: Mars.Fighter, waffe: String) -> Variant:
	var fg: Variant = Figur.new()
	fg.fighter = hero
	fg.kauf = true
	var ap := AnimationPlayer.new()
	var lib := AnimationLibrary.new()
	for nm: String in ["SS_IdleCombat", "P1_IdleCombat", "P1_Blocked", "P1_AttackA", "P1_AttackB", "P1_AttackB_tief", "P1_Stich_kurz", "P1_AttackC", "SS_SwordAttack1", "SS_SwordAttack2", "SS_SwordAttack3", "Stich", "Hieb"]:
		var an := Animation.new()
		an.length = 1.0
		lib.add_animation(nm, an)
	ap.add_animation_library("", lib)
	fg.add_child(ap)
	fg.anim = ap
	var ba := BoneAttachment3D.new()
	ba.set_meta("was", waffe)
	fg.add_child(ba)
	root.add_child(fg)
	return fg


func _teil_a() -> void:
	var sd := Arena.stich_schild_daten()
	_pruefe(not sd.is_empty(), "daten/stich_schild.json fehlt oder ist leer")
	_pruefe("longsword" in (sd.get("waffen_stich", []) as Array), "stich_schild.json waffen_stich braucht longsword")
	_pruefe("rapier" in (sd.get("waffen_nur_stich", []) as Array) and "shortsword" in (sd.get("waffen_nur_stich", []) as Array), "stich_schild.json waffen_nur_stich braucht rapier & shortsword")
	_pruefe((sd.get("stiche", []) as Array) == STICHE, "stich_schild.json stiche unerwartet: %s" % str(sd.get("stiche", [])))
	_pruefe(float(sd.get("aus_blende_s", 0.0)) > 0.0 and float(sd.get("mindest_blende_s", 0.0)) > 0.0, "stich_schild.json Blenden ungueltig")

	# Arena.form_hand mit & ohne Schild
	for wk: String in ["held:FIGHTER:longsword", "held:FIGHTER:rapier"]:
		var base_form: Dictionary = Arena.form_von(wk)
		var mit_sch: Dictionary = Arena.form_hand(wk, base_form, true)
		var ohne_sch: Dictionary = Arena.form_hand(wk, base_form, false)
		var an_mit: Dictionary = mit_sch.get("angriffe", {})
		var an_ohne: Dictionary = ohne_sch.get("angriffe", {})
		for st: String in STICHE:
			_pruefe(an_mit.has(st), "%s mit Schild braucht %s in form_hand" % [wk, st])
			_pruefe(an_ohne.has(st), "%s ohne Schild braucht %s in form_hand" % [wk, st])
		for ss: String in SS_HIEBE:
			_pruefe(an_mit.has(ss), "%s mit Schild braucht %s" % [wk, ss])
			_pruefe(not an_ohne.has(ss), "%s ohne Schild darf kein %s enthalten" % [wk, ss])
		_pruefe(not an_mit.has("P1_AttackA") and not an_mit.has("P1_AttackC") and not an_mit.has("P1_Stich_kurz"),
			"%s mit Schild darf keine ungeschuetzten P1-Hiebe enthalten: %s" % [wk, str(an_mit.keys())])
		_pruefe(an_ohne.has("P1_AttackA") and an_ohne.has("P1_AttackC") and an_ohne.has("P1_Stich_kurz"),
			"%s ohne Schild muss unveraendert P1_AttackA/C/P1_Stich_kurz behalten" % wk)

	var dag_sch: Dictionary = Arena.form_hand("held:ROGUE:dagger", Arena.form_von("held:ROGUE:dagger"), true)
	_pruefe(not (dag_sch.get("angriffe", {}) as Dictionary).has("P1_AttackB"), "Dolch mit Schild darf kein P1_AttackB erhalten")

	# Ebene.vorstoss & Figur._ebene_angriff mit Schild gegen Skelett
	seed(7)
	for w_id: String in ["rapier", "shortsword", "longsword"]:
		var m := _baue_kampf(w_id, "round_shield", "SKELETT", 7)
		var e: Variant = m._ebene()
		e._sync()
		var hero: Mars.Fighter = m.find("hero")
		var skel: Mars.Fighter = m.feinde(hero)[0]
		var es: Variant = e.finde(skel.id)
		var dx_test := 1.6 if w_id == "rapier" else 1.3
		m.arena_punkte["hero"] = es.p + Vector2(-dx_test, 0.0)
		e._sync()
		var sch: Dictionary = e.schlag(hero, skel)
		var vor: Dictionary = sch.get("vor", {})
		var reicht: Array = vor.get("reicht", [])
		_pruefe(vor.has("P1_AttackB") and vor.has("P1_AttackB_tief"), "%s+round_shield vorstoss braucht P1_AttackB/tief (keys=%s)" % [w_id, str(vor.keys())])
		_pruefe(reicht.has("P1_AttackB") or reicht.has("P1_AttackB_tief"), "%s+round_shield reicht vs Skelett braucht Stich (%s)" % [w_id, str(reicht)])

		var fg: Variant = _baue_wahl_figur(hero, w_id)
		var counts := {}
		var st_n := 0
		var n_schlaege := 30 if w_id == "longsword" else 20
		for _i in n_schlaege:
			fg.tween = fg.create_tween()
			fg._ebene_angriff(null, false, Vector3.ZERO, false, vor)
			var nm := String(fg.schlag_name)
			fg.tween.kill()
			counts[nm] = int(counts.get(nm, 0)) + 1
			if nm in STICHE:
				st_n += 1
		fg.queue_free()
		if w_id in ["rapier", "shortsword"]:
			_pruefe(st_n >= int(n_schlaege * 0.9), "%s+round_shield sollte vorrangig stechen (%d/%d: %s)" % [w_id, st_n, n_schlaege, str(counts)])
			_pruefe(counts.size() >= 2, "%s+round_shield braucht >= 2 Stichvarianten (%s)" % [w_id, str(counts)])
		else:
			_pruefe(st_n >= 1 and (int(counts.get("SS_SwordAttack1", 0)) + int(counts.get("SS_SwordAttack2", 0)) + int(counts.get("SS_SwordAttack3", 0))) >= 1,
				"longsword+round_shield braucht Mischung aus SS_Hieben und Stichen (%s)" % str(counts))


func _messen_abstaende(fig: Variant) -> Dictionary:
	var sk := fig._find(fig.model, "Skeleton3D") as Skeleton3D
	var sch: Array = fig.schild_kapseln()
	var wk: Array = fig._waffe_kapseln(false)
	var koerper: Array = fig._koerper_ohne_arme()
	var min_sk := INF
	for s: Array in sch:
		for c: Array in koerper:
			var pq := Geometry3D.get_closest_points_between_segments(s[0], s[1], c[0], c[1])
			min_sk = minf(min_sk, pq[0].distance_to(pq[1]) - float(s[2]) - float(c[2]))
	var min_sw := INF
	if not sch.is_empty() and not wk.is_empty():
		min_sw = Figur._stopp_luecke(wk, sch, sch.size())
		if min_sw == -INF:
			min_sw = -0.999
	var min_sr := INF
	for rb: Array in [["upperarm_r", "lowerarm_r", 0.05], ["lowerarm_r", "hand_r", 0.04], ["hand_r", "middle_01_r", 0.04]]:
		var i0 := sk.find_bone(rb[0])
		var i1 := sk.find_bone(rb[1])
		if i0 < 0 or i1 < 0:
			continue
		var a := sk.global_transform * sk.get_bone_global_pose(i0).origin
		var b := sk.global_transform * sk.get_bone_global_pose(i1).origin
		for s: Array in sch:
			var pq := Geometry3D.get_closest_points_between_segments(a, b, s[0], s[1])
			min_sr = minf(min_sr, pq[0].distance_to(pq[1]) - float(rb[2]) - float(s[2]))
	var hl := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("hand_l")).origin
	return {"sk": min_sk, "sw": min_sw, "sr": min_sr, "hl": hl}


func _baue_fig_szene(volk: String, waffe: String, schild: String, gegner := "SKELETT") -> Array:
	var tab: Dictionary = Tabellen.lade()
	var skills := {}
	for s: Dictionary in tab["skills"]:
		skills[s["id"]] = s
	var monsters := {}
	for m: Dictionary in tab["monsters"]:
		monsters[m["id"]] = m
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	hw.stufe = 3
	hw.voll()
	hw.ausruestung["MAIN_HAND"] = {"uid": 1, "base": waffe, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
	hw.ausruestung["OFF_HAND"] = {"uid": 2, "base": schild, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
	var b: Dictionary = Aufruf.blatt(hw, null)
	b["race"] = volk
	var hero := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), b, 4000, null, skills)
	hero.hero = hero.hero.duplicate()
	hero.hero["kleid"] = hw.ausruestung
	var foes: Array = Aufruf.gegner(gegner, monsters, Wuerfel.new(8))
	var kf: Variant = Kampfort.new()
	kf.setup([hero], foes.slice(0, 1), tab, {}, func(_o: Variant) -> void: pass, 7, {})
	for f: Mars.Fighter in kf.mars.all:
		f.max_hp = 4000
		f.hp = 4000
	root.add_child(kf)
	for _i in 15:
		await process_frame
	return [kf, kf.figures["hero"]]


func _pruefe_stich_verlauf(fig: Variant, tag: String, nm: String) -> void:
	fig._play("SS_IdleCombat", 0.0)
	var base_sk := 0.0
	var base_sw := 0.0
	var base_sr := 0.0
	var m0 := {}
	for _i in 35:
		await process_frame
		m0 = _messen_abstaende(fig)
		base_sk = minf(base_sk, float(m0["sk"]))
		base_sw = minf(base_sw, float(m0["sw"]))
		base_sr = minf(base_sr, float(m0["sr"]))
	var prev_hl: Vector3 = m0["hl"]
	fig._play(nm, 0.08)
	_pruefe(fig._stich_schild_haelt, "%s %s: _stich_schild_haelt muss aktiv sein" % [tag, nm], "B")
	_pruefe(fig.schild_halt != null and fig.schild_halt.active, "%s %s: schild_halt muss aktiv sein" % [tag, nm], "B")
	var min_sk := INF
	var min_sw := INF
	var min_sr := INF
	var max_start_jump := 0.0
	var max_end_jump := 0.0
	var anim_len: float = fig.anim.get_animation(nm).length
	var frames := int(ceil(anim_len * 30.0)) + 2
	for fi in frames:
		await process_frame
		var m := _messen_abstaende(fig)
		min_sk = minf(min_sk, float(m["sk"]))
		min_sw = minf(min_sw, float(m["sw"]))
		min_sr = minf(min_sr, float(m["sr"]))
		if fi == 0:
			max_start_jump = (m["hl"] as Vector3).distance_to(prev_hl)
		prev_hl = m["hl"]
	fig._play("SS_IdleCombat", 0.2)
	_pruefe(not fig._stich_schild_haelt, "%s %s: _stich_schild_haelt muss bei SS_IdleCombat enden" % [tag, nm], "B")
	for fi2 in 10:
		await process_frame
		var m := _messen_abstaende(fig)
		min_sk = minf(min_sk, float(m["sk"]))
		min_sw = minf(min_sw, float(m["sw"]))
		min_sr = minf(min_sr, float(m["sr"]))
		if fi2 == 0:
			max_end_jump = (m["hl"] as Vector3).distance_to(prev_hl)
		prev_hl = m["hl"]
	_pruefe(min_sk >= base_sk - 0.005, "%s %s: Schild-Koerper Clipping %.3f m < Basis %.3f m" % [tag, nm, min_sk, base_sk], "B")
	_pruefe(min_sw >= base_sw - 0.005, "%s %s: Schild-Waffe Clipping %.3f m < Basis %.3f m" % [tag, nm, min_sw, base_sw], "B")
	_pruefe(min_sr >= base_sr - 0.005, "%s %s: Schild-Schwertarm Clipping %.3f m < Basis %.3f m" % [tag, nm, min_sr, base_sr], "B")
	_pruefe(max_start_jump <= 0.11 and max_end_jump <= 0.06, "%s %s: hand_l Uebergangssprung start=%.3f ende=%.3f m" % [tag, nm, max_start_jump, max_end_jump], "B")


func _teil_b() -> void:
	# 1. Alle 5 Voelker + Waffen/Schild-Kombos
	var faelle := []
	for v: String in VOELKER:
		faelle.append([v, "longsword", "round_shield"])
		faelle.append([v, "rapier", "round_shield"])
	faelle.append(["HUMAN", "shortsword", "round_shield"])
	faelle.append(["HUMAN", "longsword", "shield"])
	for v: String in VOELKER:     # K1-041 Turmschild
		faelle.append([v, "longsword", "tower_shield"])

	for f_cfg: Array in faelle:
		var res := await _baue_fig_szene(String(f_cfg[0]), String(f_cfg[1]), String(f_cfg[2]))
		var kf: Variant = res[0]
		var fig: Variant = res[1]
		var tag := "%s/%s+%s" % [f_cfg[0], f_cfg[1], f_cfg[2]]
		_pruefe(fig.kauf and fig._ss(), "%s: Kaufheld mit _ss() erwartet" % tag, "B")
		for nm: String in STICHE:
			await _pruefe_stich_verlauf(fig, tag, nm)
		kf.queue_free()
		for _j in 4:
			await process_frame

	# 2. Echter Kampfort: Rapier+Rundschild vs Goblin & Langschwert+Rundschild vs Skelett
	for kampf_cfg: Array in [["rapier", "round_shield", "GOBLINS"], ["longsword", "round_shield", "SKELETT"]]:
		var res := await _baue_fig_szene("HUMAN", String(kampf_cfg[0]), String(kampf_cfg[1]), String(kampf_cfg[2]))
		var kf: Variant = res[0]
		var fig: Variant = res[1]
		var sah_stich := false
		var min_sk := INF
		var min_sw := INF
		for _b in 900:
			await process_frame
			if not kf.busy and not kf.playing and kf.beats.is_empty():
				var cur: Variant = kf.mars.current()
				if cur != null and cur.id == "hero":
					var ts: Array = kf.mars.targets(cur)
					if not ts.is_empty():
						kf.order(["attack", ts[0].id])
					else:
						kf.order(["wait"])
				else:
					kf.go_on()
			if fig.schlag_name in STICHE and fig.lunging():
				sah_stich = true
				var m := _messen_abstaende(fig)
				min_sk = minf(min_sk, float(m["sk"]))
				min_sw = minf(min_sw, float(m["sw"]))
			if sah_stich and not fig.lunging() and String(fig.anim.current_animation) == "SS_IdleCombat":
				break
		_pruefe(sah_stich, "Echter Kampf %s+%s vs %s: kein Stich ausgefuehrt" % [kampf_cfg[0], kampf_cfg[1], kampf_cfg[2]], "B")
		_pruefe(min_sk >= 0.0 and min_sw >= 0.0, "Echter Kampf %s+%s: Clipping (sk=%.3f sw=%.3f)" % [kampf_cfg[0], kampf_cfg[1], min_sk, min_sw], "B")
		kf.queue_free()
		for _j in 4:
			await process_frame


func _lauf() -> void:
	_teil_a()
	var hat_modelle := FileAccess.file_exists("res://daten/kampf-bewegungen.bin") and FileAccess.file_exists("res://daten/held_WACHE_M.bin")
	if hat_modelle:
		await _teil_b()
	elif OS.get_environment("KERNTEST") == "1":
		print("STICH_SCHILD_K1_014 Teil B uebersprungen (KERNTEST=1, ohne Kaufmodelle)")
	else:
		_pruefe(false, "Kaufmodelle fehlen (kampf-bewegungen.bin / held_WACHE_M.bin)", "B")
	print("STICH_SCHILD_K1_014 %d Fehler (Teil A %d, Teil B %d)" % [fehler, fehler_a, fehler_b])
	quit(1 if fehler > 0 else 0)

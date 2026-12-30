# Test: Speer (spear) & Wolfsspieß (spear_wolf) — Reichweiten 1,34 / 1,50 m, einheitlicher Faust-Fallback (arena.gd / ebene.gd),
# Stoßführung (_SpeerNeigung, FesteFaust, P1_IdleCombat/SS_IdleCombat, SPEER_STOESSE), Fackelarm-Zusammenspiel, echte Stahlklinge (klinge_ab 0.759),
# Eindringtiefe der Stahlspitze in Brust/Rumpf (Goblin, Kobold, Wolf, Krogg) und Nicht-Durchstich des Holzschafts.
# Läuft ohne Kaufmodelle im Kerntest (tools/t logik); mit Kaufmodellen (kampf/daten/spear.bin, held_WACHE_M.bin usw.) prüft er zusätzlich
# das echte 3D-Modell, die Vorwärtsneigung, die Fackel links und den Nicht-Durchstich gegen Goblin und großen Gegner (Krogg).
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/speer_einbau_test.gd
#   -> „SPEEREINBAU 0 Fehler“ (Exit 0) oder „SPEEREINBAU n Fehler“ (Exit 1)
extends SceneTree

const Arena = preload("res://regeln/arena.gd")
const Ebene = preload("res://regeln/ebene.gd")
const BrsHeld = preload("res://regeln/brs_held.gd")
const Figur = preload("res://kampf/figur.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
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

	# Befund 2 (Bello 21:48): ungemessene Nahwaffen unverändert lassen (ebene.gd _sync wie origin/main: Stand-Reichweite 0,80 m, nicht Faust 0,40 m)
	var gob_f := _baue_gegner("goblin")
	for uw: String in ["mace", "battleaxe", "warhammer", "handaxe", "shortsword", "greatsword"]:
		var uw_f := _baue_held(uw, "", false, uw == "greatsword", "SLASHING", false)
		var mars_uw := Mars.new([uw_f], [gob_f], _tab, Wuerfel.new(1), Wuerfel.new(2))
		var e_uw := Ebene.new(1)
		e_uw.mars = mars_uw
		e_uw._sync()
		var ef_uw := e_uw.finde("hero")
		var tf_uw := e_uw.finde(gob_f.id)
		var eb_r := float(Ebene.bester(ef_uw).get("reichweite", -1.0)) if ef_uw != null else -1.0
		var d08_uw := float(ef_uw.k["vorn"]) + float(tf_uw.k["vorn"]) + 0.8 if ef_uw != null and tf_uw != null else 0.0
		var nah08_uw: bool = e_uw.nah(uw_f, gob_f, Vector2.ZERO, Vector2(d08_uw, 0.0))
		pruefe(Arena.modell(uw_f) == "", "Ungemessene Waffe (%s): Arena.modell == ''" % uw)
		pruefe(is_equal_approx(Arena.reichweite(uw_f), 0.4), "Ungemessene Waffe (%s): Arena.reichweite bleibt 0.40 m (ist %.2f)" % [uw, Arena.reichweite(uw_f)])
		pruefe(is_equal_approx(eb_r, 0.8) and nah08_uw, "Ungemessene Waffe (%s): ebene.gd behält 0.80 m Stand-Reichweite (ist %.2f m, nah@0.8=%s)" % [uw, eb_r, nah08_uw])

	# 2. waffen_stopp.json & Katalog / spear_wolf / Fackelarm-Regel
	var reg: Dictionary = Figur._waffen_stopp_regel()
	var sp_ka := Figur._klinge_ab("spear")
	pruefe(is_equal_approx(sp_ka, 0.759) and sp_ka >= 0.75 and sp_ka <= 0.80, "waffen_stopp.json klinge_ab['spear'] == 0.759 (Stahlklinge, ist %.3f)" % sp_ka)
	pruefe(is_equal_approx(float(reg.get("speer_neigung_grad", -1.0)), 32.0), "speer_neigung_grad == 32.0 (ist %.1f)" % float(reg.get("speer_neigung_grad", -1.0)))
	var sp_st: Dictionary = reg.get("speer_stich", {}) as Dictionary
	pruefe(reg.has("speer_stich") and float(sp_st.get("eindring_soll_m", 0.0)) >= 0.08, "waffen_stopp.json speer_stich vorhanden (eindring_soll_m >= 0.08 m)")
	pruefe((sp_st.get("tier_r_faktor", {}) as Dictionary).is_empty(), "waffen_stopp.json tier_r_faktor leer (echtes Netz statt aufgeblähter Kapseln)")
	var pflicht_keys := ["plan_budget_ms", "plan_max_seeks_je_bild", "plan_max_mesh_evals_je_bild", "plan_cold_verts_je_bild",
		"plan_prep_budget_anteil", "plan_mesh_budget_anteil", "mesh_cluster_pad_m", "mesh_through_min_m", "mesh_chord_min_m",
		"frei_pen_tol_m", "fallback_vorbei_min_pen_m", "tp_ende_tol_s", "sofort_min_chord_m", "vorfilter_tip_m",
		"tiefe_duenn_max_floor_m", "tiefe_duenn_min_floor_m", "tiefe_duenn_min_anteil", "tiefe_duenn_soll_anteil", "tiefe_min_von_soll_anteil",
		"auszug_s", "auszug_extra_m", "auszug_min_m", "auszug_max_m", "aufricht_s", "aufricht_blende_s", "plan_ab_vor_s",
		"mesh_eindring_min_m", "mesh_eindring_max_m", "mesh_tier_min_m", "mesh_tier_max_m", "mesh_chord_anteil", "mesh_min_grazing",
		"mesh_shaft_frei_m", "mesh_tier_shaft_frei_m", "stoss_neig_blend_s", "ruhe_neig_blend_s", "z_move_replan_m", "speer_score"]
	var fehl_keys := []
	for pk_nm: String in pflicht_keys:
		if not sp_st.has(pk_nm):
			fehl_keys.append(pk_nm)
	pruefe(fehl_keys.is_empty(), "waffen_stopp.json alle Plan-/Mesh-Schlüssel ausgelagert (fehlend=%s)" % str(fehl_keys))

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

	# 3b. Schild+Speer-Ebenen-Abgleich & Chef-Regel 0,3 m (29.12., 20:24 & 20:38: kein Stoß bei zu nah, kein kostenloses Zurücktreten, Wand->Waffenwechsel)
	var sp_form_raw: Dictionary = Arena.form_von("held:FIGHTER:spear")
	var sp_form_oh: Array = (Arena.form_hand("held:FIGHTER:spear", sp_form_raw, false).get("angriffe", {}) as Dictionary).keys()
	var sp_form_sh: Array = (Arena.form_hand("held:FIGHTER:spear", sp_form_raw, true).get("angriffe", {}) as Dictionary).keys()
	sp_form_oh.sort()
	sp_form_sh.sort()
	var nur_stoesse: bool = (not sp_form_sh.is_empty()) and sp_form_sh.all(func(n: Variant) -> bool: return String(n) in SPEER_STOESSE)
	pruefe(sp_form_oh == sp_form_sh and nur_stoesse, "Schild+Speer-Ebenen-Abgleich: mit/ohne Schild identisch & nur SPEER_STOESSE (ohne=%s, mit=%s)" % [str(sp_form_oh), str(sp_form_sh)])
	for mit_sh: bool in [false, true]:
		for fall_cfg: Array in [["Bogen->Speer", "shortbow", "spear", true], ["Speer in der Hand", "spear", "", false]]:
			var hw_n := BrsHeld.fuer_spiel("Probe", "Mensch", "Jägerkind")
			hw_n.ausruestung["MAIN_HAND"] = {"uid": 1, "base": String(fall_cfg[1]), "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
			if mit_sh:
				hw_n.ausruestung["OFF_HAND"] = {"uid": 2, "base": "round_shield", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
			hw_n.zweite = {"uid": 3, "base": String(fall_cfg[2]), "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0} if String(fall_cfg[2]) != "" else null
			var bl_n: Dictionary = Aufruf.blatt(hw_n, hw_n.zweite)
			var h_n := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), bl_n, 100000, bl_n.second, _skills)
			var foes_n: Array = Aufruf.gegner("SKELETT", _monsters, Wuerfel.new(28))
			var m_n := Mars.new([h_n], foes_n, _tab, Wuerfel.new(28), Wuerfel.new(12))
			m_n.brs_einrichten()
			m_n.kerbe = true
			m_n.chosen = true
			m_n.start(func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT)
			h_n.max_hp = 100000; h_n.hp = 100000
			foes_n[0].max_hp = 100000; foes_n[0].hp = 100000
			if bool(fall_cfg[3]):
				m_n.act(["draw"], func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT)
			var e_n: Variant = m_n._ebene()
			e_n._sync()
			var d03 := float(e_n.finde(h_n.id).k["vorn"]) + float(e_n.finde(foes_n[0].id).k["vorn"]) + 0.3
			m_n.arena_punkte[h_n.id] = Vector2.ZERO
			m_n.arena_punkte[foes_n[0].id] = Vector2(d03, 0.0)
			e_n.blicke[h_n.id] = 0.0
			e_n.blicke[foes_n[0].id] = PI
			e_n._sync()
			var k_vor := int(h_n.gl.kerben)
			var rech_n: Dictionary = m_n.gk.rechnung(h_n, {"tun": m_n.gk.WAFFE, "ziel": foes_n[0].id, "haltung": m_n.gk.AUTO})
			var v_n: Dictionary = m_n.gk.vorschlag(h_n)
			var vr_n: Dictionary = m_n.gk.rechnung(h_n, v_n)
			var hp_n0: int = foes_n[0].hp
			var log_n: Array = m_n.act(["KERBE", {"tun": m_n.gk.WAFFE, "ziel": foes_n[0].id, "haltung": m_n.gk.WEHR}], func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT)
			var cues_n: Array = log_n.map(func(e: Dictionary) -> String: return "" if e.get("cue") == null else str(e.get("cue")))
			var mv_n := Arena.punkt(m_n, h_n).length()
			pruefe(not e_n.nah(h_n, foes_n[0]) and e_n.zu_nah(h_n, foes_n[0]) and not bool(rech_n.get("reicht", true)) and bool(rech_n.get("zu_nah", false))
					and int(rech_n.get("weg_kerben", -1)) == 0 and int(rech_n.get("frei", -1)) == 0 and int(rech_n.get("tun", -1)) == 0
					and int(rech_n.get("halt", -1)) == k_vor and mv_n <= Arena.GLEICH and foes_n[0].hp == hp_n0
					and not cues_n.is_empty() and String(cues_n[0]) == "KERBE_HALTUNG_WEHR" and not ("KERBE_GEHEN" in cues_n),
				"Chef-Regel 0,3 m %s (schild=%s): nah=false, gesperrt ohne Kerben-/Schrittverlust, mv=%.2f m, hp=%d->%d" % [fall_cfg[0], mit_sh, mv_n, hp_n0, foes_n[0].hp])
			pruefe(v_n.has("hin") and bool(vr_n.get("reicht", false)) and int(vr_n.get("tun", 0)) == 1,
				"Chef-Regel 0,3 m %s (schild=%s): Vorschlag weicht zurück und greift an (%s)" % [fall_cfg[0], mit_sh, str(v_n)])
			if m_n.ebene != null:
				m_n.ebene.mars = null
				m_n.ebene = null
	# 3c. Enge Ecke (weder nach hinten noch rundum Platz) -> Autopilot/Vorschlag wechselt Waffe; ohne Wechsel-Möglichkeit Warten ohne Kerbenverlust
	for w_cfg: Array in [["spear", "longsword", false, "draw"], ["spear", "shortbow", false, "draw"], ["shortbow", "spear", true, "KERBE"], ["spear", "spear", false, "KERBE"]]:
		var hw_w := BrsHeld.fuer_spiel("Probe", "Mensch", "Jägerkind")
		hw_w.ausruestung["MAIN_HAND"] = {"uid": 1, "base": String(w_cfg[0]), "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
		hw_w.zweite = {"uid": 2, "base": String(w_cfg[1]), "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
		var bl_w: Dictionary = Aufruf.blatt(hw_w, hw_w.zweite)
		var h_w := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), bl_w, 100000, bl_w.second, _skills)
		var foes_w: Array = Aufruf.gegner("SKELETT", _monsters, Wuerfel.new(28))
		var m_w := Mars.new([h_w], foes_w, _tab, Wuerfel.new(28), Wuerfel.new(12))
		m_w.kampfort = ""
		m_w.brs_einrichten()
		m_w.kerbe = true
		m_w.chosen = true
		m_w.start(func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT)
		h_w.max_hp = 100000; h_w.hp = 100000
		foes_w[0].max_hp = 100000; foes_w[0].hp = 100000
		if bool(w_cfg[2]):
			m_w.act(["draw"], func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT)
		var e_w: Variant = m_w._ebene()
		e_w.rand = PackedVector2Array([Vector2(-0.5, -0.5), Vector2(3.0, -0.5), Vector2(3.0, 0.5), Vector2(-0.5, 0.5)])
		e_w.ausgaenge = []
		e_w._sync()
		var d03_w := float(e_w.finde(h_w.id).k["vorn"]) + float(e_w.finde(foes_w[0].id).k["vorn"]) + 0.3
		m_w.arena_punkte[h_w.id] = Vector2.ZERO
		m_w.arena_punkte[foes_w[0].id] = Vector2(d03_w, 0.0)
		e_w.blicke[h_w.id] = 0.0
		e_w.blicke[foes_w[0].id] = PI
		e_w._sync()
		var ao_w: Array = m_w._auto_order(h_w)
		pruefe(String(ao_w[0]) == String(w_cfg[3]), "Enge Ecke (%s/%s, gewechselt=%s): Autopilot=%s (erwartet %s)" % [w_cfg[0], w_cfg[1], w_cfg[2], str(ao_w), w_cfg[3]])
		if String(ao_w[0]) == "draw":
			m_w.act(ao_w, func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT)
			var ao_w2: Array = m_w._auto_order(h_w)
			var hp_w0: int = foes_w[0].hp
			m_w.act(ao_w2, func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT)
			pruefe(foes_w[0].hp < hp_w0, "Enge Ecke (%s->%s): nach Wechsel Treffer (%d->%d)" % [w_cfg[0], w_cfg[1], hp_w0, foes_w[0].hp])
		else:
			pruefe(String((ao_w[1] as Dictionary).get("tun", "")) == m_w.gk.WARTEN, "Enge Ecke (%s/%s, gewechselt=%s): wartet ohne Kerbenverlust (%s)" % [w_cfg[0], w_cfg[1], w_cfg[2], str(ao_w)])
		if m_w.ebene != null:
			m_w.ebene.mars = null
			m_w.ebene = null

	# 3d. Befund 1 (Bello 21:48): Rand-Autopilot auf wald:lichtung (Speer ohne Zweitwaffe gegen Skelett, 4 Saaten) + _reicht_merk-Bucket-Schutz
	for sd: int in [1, 2, 3, 4]:
		var hw_r := BrsHeld.fuer_spiel("Probe", "Mensch", "Jägerkind")
		hw_r.ausruestung["MAIN_HAND"] = {"uid": 1, "base": "spear", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
		hw_r.zweite = null
		var bl_r: Dictionary = Aufruf.blatt(hw_r, null)
		var h_r := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), bl_r, 100000, null, _skills)
		var d_r := Wuerfel.new(sd)
		var foes_r: Array = Aufruf.gegner("SKELETT", _monsters, d_r)
		var m_r := Mars.new([h_r], foes_r, _tab, d_r, Wuerfel.new(sd + 100))
		m_r.kampfort = "wald:lichtung"
		m_r.brs_einrichten()
		m_r.kerbe = true
		m_r.chosen = true
		m_r.start(func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT)
		h_r.max_hp = 100000; h_r.hp = 100000
		foes_r[0].max_hp = 100000; foes_r[0].hp = 100000
		var waits_r := 0
		for _z: int in 36:
			var ao_r: Array = m_r._auto_order(h_r)
			if String(ao_r[0]) == "KERBE" and String((ao_r[1] as Dictionary).get("tun", "")) == m_r.gk.WARTEN and not (ao_r[1] as Dictionary).has("hin"):
				waits_r += 1
			m_r.act(ao_r, func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT)
		pruefe(waits_r == 0, "Rand-Autopilot wald:lichtung (seed=%d): 0x reines Warten in 36 Zügen (ist %d)" % [sd, waits_r])
		if m_r.ebene != null:
			m_r.ebene.mars = null
			m_r.ebene = null

	# _reicht_merk darf bei Speer nicht über 0,1-m-Buckets entscheiden (Vorbelegen mit Nachbarabstand)
	var hw_mk := BrsHeld.fuer_spiel("Probe", "Mensch", "Jägerkind")
	hw_mk.ausruestung["MAIN_HAND"] = {"uid": 1, "base": "spear", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
	var bl_mk: Dictionary = Aufruf.blatt(hw_mk, null)
	var h_mk := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), bl_mk, 100000, null, _skills)
	var foes_mk: Array = Aufruf.gegner("SKELETT", _monsters, Wuerfel.new(1))
	var m_mk := Mars.new([h_mk], foes_mk, _tab, Wuerfel.new(1), Wuerfel.new(10))
	m_mk.kampfort = ""; m_mk.brs_einrichten(); m_mk.kerbe = true; m_mk.chosen = true
	m_mk.start(func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT)
	var e_mk: Variant = m_mk._ebene()
	e_mk._sync()
	var bd_mk := float(e_mk.finde(h_mk.id).k["vorn"]) + float(e_mk.finde(foes_mk[0].id).k["vorn"])
	Ebene._reicht_merk.clear()
	e_mk.nah(h_mk, foes_mk[0], Vector2.ZERO, Vector2(bd_mk + 0.90, 0.0))
	var nh_96_after_lo: bool = e_mk.nah(h_mk, foes_mk[0], Vector2.ZERO, Vector2(bd_mk + 0.96, 0.0))
	var zn_96_after_lo: bool = e_mk.zu_nah(h_mk, foes_mk[0], Vector2.ZERO, Vector2(bd_mk + 0.96, 0.0))
	Ebene._reicht_merk.clear()
	var nh_96_fresh: bool = e_mk.nah(h_mk, foes_mk[0], Vector2.ZERO, Vector2(bd_mk + 0.96, 0.0))
	var zn_96_fresh: bool = e_mk.zu_nah(h_mk, foes_mk[0], Vector2.ZERO, Vector2(bd_mk + 0.96, 0.0))
	pruefe(nh_96_after_lo == nh_96_fresh and zn_96_after_lo == zn_96_fresh and nh_96_fresh != zn_96_fresh,
		"_reicht_merk-Schutz Speer (gap=0,96 nach 0,90): nah=%s/%s zu_nah=%s/%s" % [nh_96_after_lo, nh_96_fresh, zn_96_after_lo, zn_96_fresh])
	if m_mk.ebene != null:
		m_mk.ebene.mars = null
		m_mk.ebene = null

	# 3e. Befund 3 (Bello 21:48): Alle 7 Tiere bei 0,0 m und 0,3 m (mit/ohne Schild) — keine Ausnahme, kein freies rueck_m!
	for tier_cfg: Array in [["Wolf", "WOLVES"], ["Grimmzahn", "GRIMM"], ["Keiler", "BOARS"], ["Spinne", "SPINNE"],
			["Ratte", "RATTE"], ["Hundertfüßer", "CENTIPEDES"], ["Grabhund", "GRABHUND"]]:
		for mit_sh_t: bool in [false, true]:
			for gap_t: float in [0.0, 0.3]:
				var hw_t := BrsHeld.fuer_spiel("Probe", "Mensch", "Jägerkind")
				hw_t.ausruestung["MAIN_HAND"] = {"uid": 1, "base": "spear", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
				if mit_sh_t:
					hw_t.ausruestung["OFF_HAND"] = {"uid": 2, "base": "round_shield", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
				var bl_t: Dictionary = Aufruf.blatt(hw_t, null)
				var h_t := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), bl_t, 100000, null, _skills)
				var foes_t: Array = Aufruf.gegner(String(tier_cfg[1]), _monsters, Wuerfel.new(28))
				var m_t := Mars.new([h_t], foes_t, _tab, Wuerfel.new(28), Wuerfel.new(12))
				m_t.kampfort = ""; m_t.brs_einrichten(); m_t.kerbe = true; m_t.chosen = true
				m_t.start(func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT)
				h_t.max_hp = 100000; h_t.hp = 100000
				var f0_t: Mars.Fighter = foes_t[0]
				f0_t.max_hp = 100000; f0_t.hp = 100000
				var e_t: Variant = m_t._ebene()
				e_t._sync()
				var d_t := float(e_t.finde(h_t.id).k["vorn"]) + float(e_t.finde(f0_t.id).k["vorn"]) + gap_t
				m_t.arena_punkte[h_t.id] = Vector2.ZERO
				m_t.arena_punkte[f0_t.id] = Vector2(d_t, 0.0)
				e_t.blicke[h_t.id] = 0.0
				e_t.blicke[f0_t.id] = PI
				e_t._sync()
				var k_vor_t := int(h_t.gl.kerben)
				var r_t: Dictionary = m_t.gk.rechnung(h_t, {"tun": m_t.gk.WAFFE, "ziel": f0_t.id, "haltung": m_t.gk.AUTO})
				var v_t: Dictionary = m_t.gk.vorschlag(h_t)
				var hp_t0: int = f0_t.hp
				var log_t: Array = m_t.act(["KERBE", {"tun": m_t.gk.WAFFE, "ziel": f0_t.id, "haltung": m_t.gk.WEHR}], func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT)
				var mv_t := Arena.punkt(m_t, h_t).length()
				var cues_t: Array = log_t.map(func(e: Dictionary) -> String: return "" if e.get("cue") == null else str(e.get("cue")))
				pruefe(not e_t.nah(h_t, f0_t) and e_t.zu_nah(h_t, f0_t) and not bool(r_t.get("reicht", true)) and bool(r_t.get("zu_nah", false))
						and int(r_t.get("tun", -1)) == 0 and int(r_t.get("weg_kerben", -1)) == 0 and int(r_t.get("halt", -1)) == k_vor_t
						and mv_t <= Arena.GLEICH and f0_t.hp == hp_t0 and not cues_t.is_empty() and String(cues_t[0]) == "KERBE_HALTUNG_WEHR"
						and not ("KERBE_GEHEN" in cues_t) and v_t.has("hin"),
					"Tier-Sperre %s %.1f m (schild=%s): zu_nah=true, kein Stoß/Schritt, Vorschlag weicht zurück (%s)" % [tier_cfg[0], gap_t, mit_sh_t, str(v_t)])
				if m_t.ebene != null:
					m_t.ebene.mars = null
					m_t.ebene = null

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

		# 5. Echte Eindringtiefe der Stahlspitze + freier Holzschaft gegen alle 3 Zweibeiner (Goblin, Kobold, Krogg)
		# und alle 7 Tiere (Wolf, Grimmzahn, Keiler, Spinne, Ratte, Hundertfüßer, Grabhund).
		var gegner_zwei := [
			["goblin", "Goblin", ""],
			[Mars.CALLED, "Kobold", "kobold"],
			["bugbear", "Krogg", ""],
		]
		var sp_k: Dictionary = Arena.kapsel_von("held:FIGHTER:spear")
		var sp_cfg: Dictionary = reg.get("speer_stich", {})
		var blade_y0 := float(sp_cfg.get("klinge_ab_m", 1.20))
		var tip_y1 := float(sp_cfg.get("spitze_lokal_m", 1.58))
		var sp_sr := float(sp_cfg.get("schaft_r_m", 0.015))
		var sp_t_schr := int(sp_cfg.get("tier_klinge_schritte", 20))
		var min_pen := 0.02
		var max_pen := float(sp_cfg.get("eindring_max_m", 0.24))
		var min_shaft := 0.02
		for fe: Array in gegner_zwei:
			var fid := String(fe[0])
			var fkey := String(fe[1])
			Figur.ersatz_art = String(fe[2])
			var fo_k: Dictionary = Arena.kapsel_von(fkey)
			var cases := [["Stich", 1.34, 0.37], ["P1_AttackB", 1.50, 0.43]]
			for cs: Array in cases:
				var cnm := String(cs[0])
				var reach_m := float(cs[1])
				var auf_s := float(cs[2])
				var dist := float(sp_k["vorn"]) + reach_m + float(fo_k["vorn"])
				var hf := _baue_held("spear", "round_shield", false, false, "PIERCING", true)
				var ff := _baue_gegner(fid)
				var h_fg: Node3D = Figur.new()
				var f_fg: Node3D = Figur.new()
				root.add_child(h_fg)
				root.add_child(f_fg)
				h_fg.setup(hf, _ort)
				f_fg.setup(ff, _ort)
				Figur.speer_mesh_vorladen(f_fg)
				h_fg.position = Vector3(-dist * 0.5, 0.0, 0.0)
				h_fg.rotation.y = PI * 0.5
				f_fg.position = Vector3(dist * 0.5, 0.0, 0.0)
				f_fg.rotation.y = -PI * 0.5
				await _warte_frames(6)
				var wn := _waffe_node(h_fg, "spear")
				var rumpf := _rumpf_kapseln(f_fg)
				var clen: float = h_fg.anim.get_animation(cnm).length if h_fg.anim.has_animation(cnm) else 1.0
				if h_fg.tween != null and h_fg.tween.is_valid():
					h_fg.tween.kill()
				h_fg.gang = ""
				var lunge_z := 0.35 if cnm == "Stich" else 0.32
				h_fg._vor_basis = h_fg.position
				h_fg._vor_ziel = h_fg.position + Vector3(lunge_z, 0.0, 0.0)
				h_fg._vor_aktiv = true
				h_fg._vor_halt_lock = false
				h_fg._vor_zur_aktiv = false
				h_fg._vor_u = 0.0
				h_fg._speer_akt_off = Vector3.ZERO
				h_fg.tween = h_fg.create_tween()
				h_fg.tween.tween_method(h_fg._vor_setzen_hin, 0.0, 1.0, maxf(0.28, auf_s * 0.9)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				h_fg.tween.tween_interval(clen + 0.5)
				h_fg.schlag_name = cnm
				h_fg.anim.speed_scale = 1.0
				h_fg._play(cnm, 0.08)
				h_fg.waffe_stoppt("treffer", f_fg, roundi(auf_s * 1000.0))
				var halt_gesehen := false
				var max_pen_m := -INF
				var shaft_at_peak := INF
				var min_shaft_m := INF
				var l_mc_z := Figur._speer_mesh_ctx_erstellen(f_fg, sp_cfg)
				var halt_mr_z: Dictionary = {}
				var sim_z := 0.0
				var f_z := 0
				while sim_z < 1.35 and f_z < 400:
					await _warte_frames(1)
					sim_z += h_fg.get_process_delta_time()
					f_z += 1
					if wn == null or rumpf.is_empty():
						continue
					var grip_w: Vector3 = wn.global_transform * Vector3.ZERO
					var blade_w: Vector3 = wn.global_transform * Vector3(0.0, blade_y0, 0.0)
					var tip_w: Vector3 = wn.global_transform * Vector3(0.0, tip_y1, 0.0)
					var d_tip := _punkt_luecke(tip_w, rumpf)
					var d_shaft := float(Figur._stopp_stelle([[grip_w, blade_w, sp_sr]], rumpf)[0])
					min_shaft_m = minf(min_shaft_m, d_shaft)
					var phase := String(h_fg._stopp.get("phase", ""))
					if phase == "halt":
						if not halt_gesehen and not l_mc_z.is_empty():
							var pts_z: Array = h_fg._speer_punkte_live()
							if pts_z.size() == 3:
								Figur._speer_mesh_ctx_refresh(l_mc_z)
								halt_mr_z = Figur._speer_mesh_strahl_ctx(l_mc_z, pts_z[0], pts_z[1], pts_z[2], sp_cfg, true)
						halt_gesehen = true
					if -d_tip > max_pen_m:
						max_pen_m = -d_tip
						shaft_at_peak = d_shaft
				var lbl := "3D Stich %s/%s (dist=%.2f m)" % [fkey, cnm, dist]
				pruefe(halt_gesehen, "%s: Treffer-Stopp erreicht ('halt')" % lbl)
				var mesh_ok_z := false
				if not halt_mr_z.is_empty():
					var tg_z: Array = Figur._speer_tiefe_grenzen(false, float(halt_mr_z.get("chord_m", 0.0)), sp_cfg)
					var mp_z := float(halt_mr_z.get("pen_m", -1.0))
					var min_ok_z := maxf(0.002, minf(0.01, float(halt_mr_z.get("chord_m", 0.0)) * 0.40))
					mesh_ok_z = bool(halt_mr_z.get("hit", false)) and bool(halt_mr_z.get("tip_in", false)) and not bool(halt_mr_z.get("through", false)) and mp_z >= maxf(min_ok_z, float(tg_z[0]) - 0.02) and mp_z <= float(tg_z[2]) + 0.04
					pruefe(mesh_ok_z, "%s: Spitze steckt sichtbar im Netz '%s' (%.1f cm, tip_in=%s, through=%s, chord=%.1f cm; rumpf_kapsel=%.1f cm)" % [lbl, String(halt_mr_z.get("hit_bone", "")), mp_z * 100.0, str(halt_mr_z.get("tip_in", false)), str(halt_mr_z.get("through", false)), float(halt_mr_z.get("chord_m", 0.0)) * 100.0, max_pen_m * 100.0])
				else:
					pruefe(max_pen_m >= min_pen and max_pen_m <= max_pen + 0.04, "%s: Stahlspitze dringt in Rumpf ein (%.1f cm, Soll %.1f..%.1f cm)" % [lbl, max_pen_m * 100.0, min_pen * 100.0, (max_pen + 0.04) * 100.0])
				pruefe(shaft_at_peak >= min_shaft and min_shaft_m >= 0.0, "%s: Holzschaft bleibt frei vor Rumpf (bei Peak %.1f cm, min %.1f cm)" % [lbl, shaft_at_peak * 100.0, min_shaft_m * 100.0])
				h_fg.queue_free()
				f_fg.queue_free()
				await _warte_frames(2)

		# 5b. Alle 7 Tiere: Erster-Kontakt-Eindringtiefe (inkl. Kopf/Schnauze/Kiefer/Hals/Beine) + Schaft/Tülle frei!
		# Verschärft (Bello 30.12., 00:47): echte Eindringtiefe strikt 4..13 cm (kein 0,0-cm-Luftstopp!), inkl.
		# Wolf 1c/1d (t=3.00/3.52, dist=2.98 m, mit/ohne Schild), Wolf 1b (t=1.17, dist=3.08 m, Kopf zur Seite),
		# der 3 misses aus diag_live_7_v6.log (Grimmzahn/P1_Stich_kurz, Keiler/Stich, Ratte/P1_Stich_kurz)
		# sowie Keiler/P1_Stich_kurz und Spinne/P1_AttackB_tief.
		var t_min_pen := float(sp_cfg.get("tier_eindring_min_m", 0.04))
		var t_max_pen := float(sp_cfg.get("tier_eindring_max_m", 0.13))
		var t_min_shaft := float(sp_cfg.get("tier_schaft_frei_m", 0.06))
		var t_max_plan_ms := 4.0
		var worst_plan_ms := 0.0
		var worst_plan_lbl := ""
		var tiere_7 := [
			["Wolf", "WOLVES"], ["Grimmzahn", "GRIMM"], ["Keiler", "BOARS"],
			["Spinne", "SPINNE"], ["Ratte", "RATTE"], ["Hundertfüßer", "CENTIPEDES"], ["Grabhund", "GRABHUND"],
		]
		for te: Array in tiere_7:
			var tlbl := String(te[0])
			var tenc := String(te[1])
			var h_r := _baue_held("spear", "round_shield", false, false, "PIERCING", true)
			var foes_r: Array = Aufruf.gegner(tenc, _monsters, Wuerfel.new(28))
			var m_r := Mars.new([h_r], foes_r, _tab, Wuerfel.new(28), Wuerfel.new(12))
			m_r.kampfort = ""; m_r.brs_einrichten(); m_r.kerbe = true; m_r.chosen = true
			m_r.start(func(_t: Variant, _i: Variant) -> String: return Mars.PERFECT)
			h_r.max_hp = 100000; h_r.hp = 100000; foes_r[0].max_hp = 100000; foes_r[0].hp = 100000
			var e_r: Variant = m_r._ebene()
			e_r._sync()
			var d03_t := float(e_r.finde(h_r.id).k["vorn"]) + float(e_r.finde(foes_r[0].id).k["vorn"]) + 0.30
			m_r.arena_punkte[h_r.id] = Vector2.ZERO
			m_r.arena_punkte[foes_r[0].id] = Vector2(d03_t, 0.0)
			e_r.blicke[h_r.id] = 0.0; e_r.blicke[foes_r[0].id] = PI
			e_r._sync()
			var v_r: Dictionary = m_r.gk.vorschlag(h_r)
			var dist_t := (v_r["hin"] as Vector2).distance_to(Vector2(d03_t, 0.0)) if v_r.has("hin") else d03_t
			if m_r.ebene != null:
				m_r.ebene.mars = null; m_r.ebene = null
			# [clip, auf_s, dist, mit_schild, foe_t (-1 = laufendes Idle), zusatz_label]
			var tier_cases := [["P1_AttackB", 0.43, dist_t, true, -1.0, ""]]
			if tlbl == "Wolf":
				var wolf_abstand := float(sp_k["vorn"]) + float(Arena.kapsel_von("Wolf")["vorn"]) + 0.90
				tier_cases.append(["Stich", 0.37, float(sp_k["vorn"]) + float(Arena.kapsel_von("Wolf")["vorn"]) + 0.75, true, -1.0, ""])
				tier_cases.append(["P1_AttackB", 0.43, wolf_abstand, true, 3.00, "1c_t300"])
				tier_cases.append(["P1_AttackB", 0.43, wolf_abstand, true, 3.52, "1c_t352"])
				tier_cases.append(["P1_AttackB", 0.43, wolf_abstand, false, 3.00, "1d_t300"])
				tier_cases.append(["P1_AttackB", 0.43, wolf_abstand, false, 3.52, "1d_t352"])
				tier_cases.append(["P1_AttackB", 0.43, dist_t, true, 1.17, "1b_t117"])
				tier_cases.append(["P1_AttackB", 0.43, dist_t, true, 0.00, "idle_t000"])
				tier_cases.append(["P1_AttackB", 0.43, dist_t, true, 1.76, "idle_t176"])
				tier_cases.append(["P1_AttackB", 0.43, 3.08, true, 0.00, "2b_t000"])
				tier_cases.append(["P1_AttackB", 0.43, 3.08, true, 1.76, "2b_t176"])
			elif tlbl == "Grimmzahn":
				tier_cases.append(["P1_Stich_kurz", 0.37, dist_t, true, -1.0, "miss_v6"])
			elif tlbl == "Keiler":
				tier_cases.append(["Stich", 0.37, dist_t, true, -1.0, "miss_v6"])
				tier_cases.append(["P1_Stich_kurz", 0.37, dist_t, true, -1.0, "null_v6"])
			elif tlbl == "Spinne":
				tier_cases.append(["P1_AttackB_tief", 0.43, dist_t, true, -1.0, "null_v6"])
			elif tlbl == "Ratte":
				tier_cases.append(["P1_Stich_kurz", 0.37, dist_t, true, -1.0, "miss_v6"])
			elif tlbl == "Hundertfüßer":
				# Beide Posen fest prüfen: t=0.0 (Bello 30.12., 07:37 wieder aufgenommen!) und t=1.0 (Panzer CATHub9)
				tier_cases = [["P1_AttackB", 0.43, dist_t, true, 0.0, "idle_t000"], ["P1_AttackB", 0.43, dist_t, true, 1.0, "panzer_t100"]]
			for tcs: Array in tier_cases:
				var cnm_t := String(tcs[0])
				var auf_t := float(tcs[1])
				var d_use := float(tcs[2])
				var mit_sh_t := bool(tcs[3])
				var foe_t := float(tcs[4])
				var tag_t := String(tcs[5])
				var foes_v: Array = Aufruf.gegner(tenc, _monsters, Wuerfel.new(28))
				var h_v := _baue_held("spear", "round_shield" if mit_sh_t else "", false, false, "PIERCING", true)
				var h_fg: Node3D = Figur.new()
				var f_fg: Node3D = Figur.new()
				root.add_child(h_fg); root.add_child(f_fg)
				h_fg.setup(h_v, _ort); f_fg.setup(foes_v[0], _ort)
				Figur.speer_mesh_vorladen(f_fg)
				h_fg.position = Vector3(-d_use * 0.5, 0.0, 0.0); h_fg.rotation.y = PI * 0.5
				f_fg.position = Vector3(d_use * 0.5, 0.0, 0.0); f_fg.rotation.y = -PI * 0.5
				await _warte_frames(6)
				if foe_t >= 0.0 and f_fg.anim != null:
					f_fg.anim.seek(foe_t, true, false)
					f_fg.anim.speed_scale = 0.0
					await _warte_frames(2)
				var clen_t: float = h_fg.anim.get_animation(cnm_t).length if h_fg.anim.has_animation(cnm_t) else 1.0
				if h_fg.tween != null and h_fg.tween.is_valid(): h_fg.tween.kill()
				h_fg.gang = ""
				var lunge_t := 0.42 if tlbl == "Grimmzahn" else (0.25 if (tlbl == "Spinne" and cnm_t == "P1_AttackB_tief") else 0.0)
				if lunge_t > 0.01:
					h_fg._vor_basis = h_fg.position
					h_fg._vor_ziel = h_fg.position + Vector3(lunge_t, 0.0, 0.0)
					h_fg._vor_aktiv = true
					h_fg._vor_halt_lock = false
					h_fg._vor_zur_aktiv = false
					h_fg._vor_u = 0.0
					h_fg._speer_akt_off = Vector3.ZERO
					h_fg.tween = h_fg.create_tween()
					h_fg.tween.tween_method(h_fg._vor_setzen_hin, 0.0, 1.0, maxf(0.28, auf_t * 0.9)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
					h_fg.tween.tween_interval(clen_t + 0.5)
				else:
					h_fg.tween = h_fg.create_tween(); h_fg.tween.tween_interval(clen_t + 0.5)
				h_fg.schlag_name = cnm_t; h_fg.anim.speed_scale = 1.0
				h_fg._play(cnm_t, 0.08)
				h_fg.waffe_stoppt("treffer", f_fg, roundi(auf_t * 1000.0))
				# Planungszeit je Einzelbild (Schrittgrenzen + relativ zur Vergleichsrechnung, nicht starr rechnerabhaengig!)
				var ref_ms := _kalibriere_ref_ms()
				var max_seeks_cfg := int(sp_cfg.get("plan_max_seeks_je_bild", 2))
				var max_mesh_cfg := int(sp_cfg.get("plan_max_mesh_evals_je_bild", 4))
				var plan_ms := -1.0
				var max_seeks_obs := 0
				var max_mesh_obs := 0
				var halt_t := false
				var mesh_ok_t := false
				var mesh_pen_cm := -1.0
				var mesh_thru_t := false
				var hit_nm_t := ""
				var sh_halt_t := INF
				var l_mc := Figur._speer_mesh_ctx_erstellen(f_fg, sp_cfg)
				var sim_t := 0.0
				var f_t := 0
				while sim_t < 1.50 and f_t < 450:
					await _warte_frames(1)
					sim_t += h_fg.get_process_delta_time()
					f_t += 1
					if h_fg._stopp.has("speer_plan_ms"):
						plan_ms = maxf(plan_ms, float(h_fg._stopp["speer_plan_ms"]))
					if h_fg._stopp.has("speer_plan_seeks_max"):
						max_seeks_obs = maxi(max_seeks_obs, int(h_fg._stopp["speer_plan_seeks_max"]))
					if h_fg._stopp.has("speer_plan_mesh_max"):
						max_mesh_obs = maxi(max_mesh_obs, int(h_fg._stopp["speer_plan_mesh_max"]))
					if String(h_fg._stopp.get("phase", "")) == "halt" and not halt_t:
						halt_t = true
						var pts_t: Array = h_fg._speer_punkte_live()
						if pts_t.size() == 3 and not l_mc.is_empty():
							Figur._speer_mesh_ctx_refresh(l_mc)
							var mr_t: Dictionary = Figur._speer_mesh_strahl_ctx(l_mc, pts_t[0], pts_t[1], pts_t[2], sp_cfg, true)
							hit_nm_t = String(mr_t.get("hit_bone", ""))
							mesh_pen_cm = float(mr_t.get("pen_m", -1.0)) * 100.0
							mesh_thru_t = bool(mr_t.get("through", false))
							sh_halt_t = float(mr_t.get("shaft_min_m", INF))
							var tg_t: Array = Figur._speer_tiefe_grenzen(true, float(mr_t.get("chord_m", 0.0)), sp_cfg)
							mesh_ok_t = bool(mr_t.get("hit", false)) and bool(mr_t.get("tip_in", false)) and not mesh_thru_t and float(mr_t.get("pen_m", -1.0)) >= maxf(0.01, float(tg_t[0]) - 0.02) and float(mr_t.get("pen_m", -1.0)) <= float(tg_t[2]) + 0.02
				var extra := (" " + tag_t) if tag_t != "" else ""
				var lbl_t := "3D Tier %s/%s%s (dist=%.2f m, schild=%s)" % [tlbl, cnm_t, extra, d_use, mit_sh_t]
				if plan_ms > worst_plan_ms:
					worst_plan_ms = plan_ms
					worst_plan_lbl = lbl_t
				pruefe(halt_t, "%s: Treffer-Stopp erreicht ('halt')" % lbl_t)
				pruefe(mesh_ok_t, "%s: Spitze steckt sichtbar im Netz '%s' (%.1f cm, through=%s)" % [lbl_t, hit_nm_t, mesh_pen_cm, mesh_thru_t])
				pruefe(sh_halt_t >= float(sp_cfg.get("mesh_tier_shaft_frei_m", 0.045)), "%s: Schaft & Tülle frei am Netz (%.1f cm)" % [lbl_t, sh_halt_t * 100.0])
				# Rechnerunabhaengige Schrittgrenzen (Bello 30.12., 03:43): seeks/mesh pro Bild hart geprueft, ms gegen ref_ms mitgeprotokolliert
				var ms_note_t := (" [OS-Spitze?]" if plan_ms > maxf(4.0, ref_ms * 10.0) else "")
				pruefe(max_seeks_obs <= max_seeks_cfg and max_mesh_obs <= max_mesh_cfg, "%s: Planungsbudget seeks=%d/%d mesh=%d/%d %.2f ms (ref=%.2f ms)%s" % [lbl_t, max_seeks_obs, max_seeks_cfg, max_mesh_obs, max_mesh_cfg, plan_ms, ref_ms, ms_note_t])
				h_fg.queue_free(); f_fg.queue_free()
				Figur.ersatz_art = ""
				await _warte_frames(2)

			# Worst-Case-Stresstest je Tier (budgetierter Schritt, nie ungebudgetierter Rest-Spike!)
			var ref_wc_ms := _kalibriere_ref_ms()
			var foes_wc: Array = Aufruf.gegner(tenc, _monsters, Wuerfel.new(28))
			var h_wc := _baue_held("spear", "round_shield", false, false, "PIERCING", true)
			var h_wfg: Node3D = Figur.new()
			var f_wfg: Node3D = Figur.new()
			root.add_child(h_wfg); root.add_child(f_wfg)
			h_wfg.setup(h_wc, _ort); f_wfg.setup(foes_wc[0], _ort)
			Figur.speer_mesh_vorladen(f_wfg)
			h_wfg.position = Vector3(-2.5, 0.0, 0.0); h_wfg.rotation.y = PI * 0.5
			f_wfg.position = Vector3(2.5, 0.0, 0.0); f_wfg.rotation.y = -PI * 0.5
			await _warte_frames(6)
			h_wfg.gang = ""
			h_wfg.schlag_name = "P1_Stich_kurz"; h_wfg.anim.speed_scale = 1.0
			h_wfg._play("P1_Stich_kurz", 0.08)
			h_wfg.waffe_stoppt("treffer", f_wfg, 370)
			var wc_b_us := maxi(1, roundi(float(sp_cfg.get("plan_budget_ms", 1.2)) * 1000.0))
			var t_wc0 := Time.get_ticks_usec()
			h_wfg._speer_ausgleich_planen(wc_b_us)
			var wc_ms := float(Time.get_ticks_usec() - t_wc0) / 1000.0
			var wc_seeks := int(h_wfg._stopp.get("speer_plan_seeks_max", 0))
			var wc_mesh := int(h_wfg._stopp.get("speer_plan_mesh_max", 0))
			var wc_lbl := "3D Tier %s/WorstCase (budgetiert)" % tlbl
			if wc_ms > worst_plan_ms:
				worst_plan_ms = wc_ms
				worst_plan_lbl = wc_lbl
			var ms_note_wc := (" [OS-Spitze?]" if wc_ms > maxf(4.0, ref_wc_ms * 10.0) else "")
			pruefe(wc_seeks <= int(sp_cfg.get("plan_max_seeks_je_bild", 2)) and wc_mesh <= int(sp_cfg.get("plan_max_mesh_evals_je_bild", 4)), "%s: seeks=%d mesh=%d %.2f ms (ref=%.2f ms)%s" % [wc_lbl, wc_seeks, wc_mesh, wc_ms, ref_wc_ms, ms_note_wc])
			h_wfg.queue_free(); f_wfg.queue_free()
			Figur.ersatz_art = ""
			await _warte_frames(2)
		print("SPEER_PLAN_MAX %.2f ms (%s)" % [worst_plan_ms, worst_plan_lbl])

		# 5c. ECHTER kampfort.gd mit Autopilot: ALLE 5 Gegner, mehrere Startwerte, Gefährte (mit/ohne Schild), Spitzenweg beim Herausziehen!
		print("\n=== 5c: Echter kampfort.gd mit Autopilot (F1/F2/F3/Netz/Spinne/Gefährte/Herausziehen) ===")
		var ref_k_ms := _kalibriere_ref_ms()
		for kcfg: Array in [
			["Goblin", "GOBLINS", [28], false, true],
			["Skelette", "SKELETT", [1, 14, 28], true, false],
			["Krogg", "KROGG", [1, 14, 28], true, false],
			["Spinne", "SPINNE", [1, 14, 28], false, true],
			["Wolf", "WOLVES", [14, 28], false, true],
		]:
			for sd_k: int in (kcfg[2] as Array):
				await _pruefe_kampfort_speer(String(kcfg[0]), String(kcfg[1]), sd_k, bool(kcfg[3]), bool(kcfg[4]), sp_cfg, ref_k_ms)
		Figur.ersatz_art = ""
	else:
		print("SPEEREINBAU 3D-Teil ohne Kaufmodelle übersprungen")

	print("SPEEREINBAU %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)


func _rumpf_kapseln(fg: Node3D) -> Array:
	var leib: Array = fg.koerper()
	var keys := ["spine_03", "spine_02", "chest", "thorax", "spine_top", "spine_04", "spine_01", "belly", "waist", "torso", "body", "neck"]
	var out := []
	for c: Array in leib:
		var nm := String(c[3]).to_lower() if c.size() > 3 else ""
		for w: String in keys:
			if nm.contains(w):
				out.append(c)
				break
	return out if not out.is_empty() else leib


func _punkt_luecke(p: Vector3, caps: Array) -> float:
	var best := INF
	for c: Array in caps:
		var q: Vector3 = Geometry3D.get_closest_point_to_segment(p, c[0], c[1])
		best = minf(best, p.distance_to(q) - float(c[2]))
	return best


## Hardware-unabhängige Referenzrechnung (ms) zum Skalieren der Planungszeit-Obergrenze.
func _kalibriere_ref_ms() -> float:
	var t0 := Time.get_ticks_usec()
	var acc := Vector3(1.0, 0.2, 0.3)
	for i in 2500:
		acc = acc.cross(Vector3(0.31, float((i % 7) + 1) * 0.13, 0.77)).normalized() + Vector3(0.05, 0.02, 0.01)
	var ms := float(Time.get_ticks_usec() - t0) / 1000.0
	return maxf(0.1, ms + acc.length() * 0.0)


func _pruefe_kampfort_speer(label: String, enc: String, seed_i: int, mit_merc: bool, hero_schild: bool, sp_cfg: Dictionary, ref_ms: float) -> void:
	var hw := BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat")
	hw.stufe = 3; hw.voll()
	hw.ausruestung["MAIN_HAND"] = {"uid": 1, "base": "spear", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
	if hero_schild:
		hw.ausruestung["OFF_HAND"] = {"uid": 2, "base": "round_shield", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
	hw.zweite = null
	var sheet: Dictionary = Aufruf.blatt(hw, null)
	sheet["kleid"] = hw.ausruestung.duplicate(true)
	sheet["brs"] = hw.kampfblatt(hw.stufe, hw.getragen(), hw.geuebt)
	var hf := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, 100000, null, _skills)
	hf.hp = 100000
	var party := [hf]
	var actors := ["hero"]
	if mit_merc:
		var mw := BrsHeld.fuer_spiel("Bera", "Mensch", "Wachsoldat")
		mw.stufe = 3; mw.voll()
		mw.ausruestung["MAIN_HAND"] = {"uid": 11, "base": "spear", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
		mw.zweite = null
		var ms: Dictionary = Aufruf.blatt(mw, null)
		ms["kleid"] = mw.ausruestung.duplicate(true)
		ms["brs"] = mw.kampfblatt(mw.stufe, mw.getragen(), mw.geuebt)
		var mf := Mars.hero_fighter("merc", "PARTY", Vector2i(Mars.FRONT, 1), ms, 100000, null, _skills)
		mf.hp = 100000
		party.append(mf)
		actors.append("merc")
	var foes: Array = Aufruf.gegner(enc, _monsters, Wuerfel.new(seed_i))
	for f: Mars.Fighter in foes:
		f.max_hp = 100000; f.hp = 100000
	var kf := Kampfort.new()
	kf.ort = "wald"; kf.platz = "lichtung"; kf.tageszeit = "tag"; kf.tempo = 1.0; kf.tempo_knopf = false
	kf.flaggen = {Mars.GESEHEN_RING: true, Mars.GESEHEN_RING_JETZT: true, Mars.GESEHEN_GEGEN_WOLF: true, "kampf_hinweis_reihe": true, "kampf_hinweis_kerben": true}
	var lbl_full := "%s(s=%d%s)" % [label, seed_i, "+merc" if mit_merc else ""]
	if not kf.setup(party, foes, _tab, {"potion": 2}, func(_o): pass, seed_i, {}):
		pruefe(false, "Kampfort %s: setup fehlgeschlagen" % lbl_full)
		return
	kf.mars.kerbe = true; kf.mars.arena_an = true
	root.add_child(kf)
	await _warte_frames(8)
	kf.verhuellt = false
	var mcs := {}
	for fid: String in kf.figures:
		if not (fid in actors):
			mcs[fid] = Figur._speer_mesh_ctx_erstellen(kf.figures[fid], sp_cfg)
	var max_seeks_cfg := int(sp_cfg.get("plan_max_seeks_je_bild", 2))
	var max_mesh_cfg := int(sp_cfg.get("plan_max_mesh_evals_je_bild", 4))
	var max_plan_ms := 0.0
	var max_seeks := 0
	var max_mesh := 0
	var max_drift_idle := 0.0
	var max_stoss_snap := 0.0
	var max_wd_tip_cm := 0.0
	var max_wd_ang_deg := 0.0
	var max_wd_lat_cm := 0.0
	var min_wd_frames := 999
	var max_raise_tip_cm := 0.0
	var halted_hits := 0
	var tip_in_hits := 0
	var miss_or_thru_hits := 0
	var over_max_hits := 0
	var st_map := {}
	for aid: String in actors:
		st_map[aid] = {
			"in": false, "halt": false, "prev_dir": Vector3.ZERO, "prev_anim": "", "prev_tip": Vector3.ZERO,
			"wd_on": false, "wd_f": 0, "wd_axis": Vector3.ZERO, "wd_origin": Vector3.ZERO, "raise_f": 0, "strikes": 0,
		}
	var strikes := 0
	var frames := 0
	var sim_k := 0.0
	var orders := 0
	var ziel_strikes := 6 if mit_merc else 3
	while sim_k < 115.0 and frames < 18000 and strikes < ziel_strikes:
		frames += 1
		await process_frame
		sim_k += kf.get_process_delta_time()
		if kf.ring_open:
			kf._answer_ring(Mars.PERFECT)
		elif not kf.busy and not kf.playing and kf.mars.outcome == "ONGOING":
			for f_k: Mars.Fighter in kf.mars.fighters():
				if f_k.hp > 0 and f_k.max_hp < 100000:
					f_k.max_hp = 100000
					f_k.hp = 100000
			var cur: Variant = kf.mars.current()
			if cur != null and String(cur.id) in actors:
				if orders >= 24:
					break
				orders += 1
				kf.order(kf.mars._auto_order(cur))
			else:
				kf.go_on()
		for aid: String in actors:
			var h_fg: Node3D = kf.figures.get(aid)
			if h_fg == null:
				continue
			var st_a: Dictionary = st_map[aid]
			var anm := String(h_fg.anim.current_animation) if h_fg.anim != null else ""
			var pts: Array = h_fg._speer_punkte_live()
			var tip_w: Vector3 = pts[2] as Vector3 if pts.size() == 3 else Vector3.ZERO
			var sd: Vector3 = ((pts[2] as Vector3) - (pts[0] as Vector3)).normalized() if pts.size() == 3 else Vector3.ZERO
			var prev_dir: Vector3 = st_a["prev_dir"] as Vector3
			var prev_tip: Vector3 = st_a["prev_tip"] as Vector3
			var ang_d := rad_to_deg(acos(clampf(prev_dir.dot(sd), -1.0, 1.0))) if (pts.size() == 3 and prev_dir.length() > 0.5) else 0.0
			var tip_d_cm := tip_w.distance_to(prev_tip) * 100.0 if (pts.size() == 3 and prev_dir.length() > 0.5) else 0.0
			if pts.size() == 3 and prev_dir.length() > 0.5 and (anm in SPEER_STOESSE) and (String(st_a["prev_anim"]) in SPEER_STOESSE):
				max_stoss_snap = maxf(max_stoss_snap, ang_d)
			var ph := String(h_fg._stopp.get("phase", "")) if not h_fg._stopp.is_empty() else ""
			if bool(st_a["wd_on"]):
				if ph == "zurueck" and String(h_fg._stopp.get("speer_z_phase", "")) == "auszug":
					st_a["wd_f"] = int(st_a["wd_f"]) + 1
					max_wd_tip_cm = maxf(max_wd_tip_cm, tip_d_cm)
					max_wd_ang_deg = maxf(max_wd_ang_deg, ang_d)
					var w_ax: Vector3 = st_a["wd_axis"] as Vector3
					var w_o: Vector3 = st_a["wd_origin"] as Vector3
					var rel: Vector3 = tip_w - w_o
					var lat_cm: float = (rel - w_ax * rel.dot(w_ax)).length() * 100.0
					max_wd_lat_cm = maxf(max_wd_lat_cm, lat_cm)
				elif ph == "zurueck" and not h_fg._stopp.has("speer_z_phase"):
					# Altes Herausziehen ohne Auszug-Subphase (macht erst ROT sichtbar!)
					st_a["wd_f"] = int(st_a["wd_f"]) + 1
					max_wd_tip_cm = maxf(max_wd_tip_cm, tip_d_cm)
					max_wd_ang_deg = maxf(max_wd_ang_deg, ang_d)
					var w_ax2: Vector3 = st_a["wd_axis"] as Vector3
					var w_o2: Vector3 = st_a["wd_origin"] as Vector3
					var rel2: Vector3 = tip_w - w_o2
					max_wd_lat_cm = maxf(max_wd_lat_cm, (rel2 - w_ax2 * rel2.dot(w_ax2)).length() * 100.0)
				else:
					if int(st_a["wd_f"]) > 0:
						min_wd_frames = mini(min_wd_frames, int(st_a["wd_f"]))
					st_a["wd_on"] = false
					st_a["raise_f"] = 12
			if int(st_a["raise_f"]) > 0:
				if tip_d_cm > 28.0:
					print("  RAISE_SPIKE %s %s rf=%d anim=%s t=%.3f tip_d=%.1fcm ang=%.1fdeg" % [lbl_full, aid, int(st_a["raise_f"]), anm, float(h_fg.anim.current_animation_position) if h_fg.anim else 0.0, tip_d_cm, ang_d])
				max_raise_tip_cm = maxf(max_raise_tip_cm, tip_d_cm)
				st_a["raise_f"] = int(st_a["raise_f"]) - 1
			st_a["prev_dir"] = sd
			st_a["prev_tip"] = tip_w
			st_a["prev_anim"] = anm
			if not kf.busy and not kf.playing and int(st_a["strikes"]) > 0:
				var rp: Vector2 = Arena.punkt(kf.mars, kf.mars.find(aid))
				var rw: Vector3 = kf.ebene_welt(rp)
				max_drift_idle = maxf(max_drift_idle, Vector2(h_fg.position.x - rw.x, h_fg.position.z - rw.z).length())
			if not h_fg._stopp.is_empty() and String(h_fg._stopp.get("anlass", "")) in ["treffer", "ruestung"]:
				if not bool(st_a["in"]):
					st_a["in"] = true; st_a["halt"] = false
				if h_fg._stopp.has("speer_plan_ms"):
					max_plan_ms = maxf(max_plan_ms, float(h_fg._stopp["speer_plan_ms"]))
				if h_fg._stopp.has("speer_plan_seeks_max"):
					max_seeks = maxi(max_seeks, int(h_fg._stopp["speer_plan_seeks_max"]))
				if h_fg._stopp.has("speer_plan_mesh_max"):
					max_mesh = maxi(max_mesh, int(h_fg._stopp["speer_plan_mesh_max"]))
				if ph == "halt" and not bool(st_a["halt"]):
					st_a["halt"] = true
					var z: Variant = h_fg._stopp.get("ziel", null)
					if z != null and is_instance_valid(z) and pts.size() == 3:
						var zid := String(z.fighter.id)
						if bool(z.down):
							print("  5c %s %s->%s %s [RAGDOLL/down]" % [lbl_full, aid, zid, h_fg.schlag_name])
						elif mcs.has(zid) and not (mcs[zid] as Dictionary).is_empty():
							halted_hits += 1
							Figur._speer_mesh_ctx_refresh(mcs[zid])
							var mr: Dictionary = Figur._speer_mesh_strahl_ctx(mcs[zid], pts[0], pts[1], pts[2], sp_cfg, true)
							var tg: Array = Figur._speer_tiefe_grenzen(Figur._ist_tier_ziel(z), float(mr.get("chord_m", 0.0)), sp_cfg)
							var hit_ok := bool(mr.get("hit", false)) and bool(mr.get("tip_in", false)) and not bool(mr.get("through", false))
							print("  5c %s %s->%s %s hit=%s tip=%s thru=%s pen=%.1fcm ch=%.1fcm max=%.1fcm bone=%s h=%.3f" % [lbl_full, aid, zid, h_fg.schlag_name, str(mr.get("hit", false)), str(mr.get("tip_in", false)), str(mr.get("through", false)), float(mr.get("pen_m", -1.0)) * 100.0, float(mr.get("chord_m", 0.0)) * 100.0, float(tg[2]) * 100.0, String(mr.get("hit_bone", "")), float(h_fg._stopp.get("speer_akt_hoch", 0.0))])
							if hit_ok:
								tip_in_hits += 1
							else:
								miss_or_thru_hits += 1
							if bool(mr.get("hit", false)) and float(mr.get("pen_m", 0.0)) > float(tg[2]) + 0.04:
								over_max_hits += 1
							st_a["wd_axis"] = sd
							st_a["wd_origin"] = tip_w
				if ph == "zurueck" and bool(st_a["halt"]) and not bool(st_a["wd_on"]) and int(st_a["wd_f"]) == 0 and pts.size() == 3:
					st_a["wd_on"] = true
					# Messbasis exakt am ersten Bild des geraden Auszugs (nach Halt-Einpendeln/Clamping)
					st_a["wd_axis"] = sd
					st_a["wd_origin"] = tip_w
			elif bool(st_a["in"]):
				st_a["in"] = false
				st_a["strikes"] = int(st_a["strikes"]) + 1
				strikes += 1
				st_a["wd_f"] = 0
	pruefe(max_drift_idle <= 0.02, "Kampfort %s: Held landet exakt auf Regelplatz (drift_idle=%.3f m <= 0.02 m)" % [lbl_full, max_drift_idle])
	pruefe(max_stoss_snap <= 45.0, "Kampfort %s: kein 1-Bild-Speer-Sprung im Stoß (max=%.1f deg <= 45)" % [lbl_full, max_stoss_snap])
	var ms_note_k := (" [OS-Spitze?]" if max_plan_ms > maxf(4.0, ref_ms * 10.0) else "")
	pruefe(max_seeks <= max_seeks_cfg and max_mesh <= max_mesh_cfg, "Kampfort %s: Planungsbudget seeks=%d/%d mesh=%d/%d %.2f ms (ref=%.2f ms)%s" % [lbl_full, max_seeks, max_seeks_cfg, max_mesh, max_mesh_cfg, max_plan_ms, ref_ms, ms_note_k])
	pruefe(over_max_hits == 0, "Kampfort %s: keine übertiefen Stöße am Netz (over=%d)" % [lbl_full, over_max_hits])
	# Scharfgestellt (Bello 30.12., 07:37): echte Treffer im sichtbaren Netz fuer ALLE Gegner (kein Ausweichen bei hit=false / Spinne / Skelette)!
	pruefe(halted_hits >= 1 and miss_or_thru_hits == 0 and tip_in_hits == halted_hits, "Kampfort %s: ALLE Halt-Treffer stecken sichtbar im Netz (%d/%d, miss/thru=%d)" % [lbl_full, tip_in_hits, halted_hits, miss_or_thru_hits])
	# Scharfgestellt (Bello 30.12., 07:22): Spitzenweg beim geraden Herausziehen & weichen Aufrichten!
	if halted_hits >= 1:
		pruefe(min_wd_frames >= 4 and max_wd_tip_cm <= 12.0 and max_wd_ang_deg <= 2.0 and max_wd_lat_cm <= 1.5,
			"Kampfort %s: gerades Herausziehen (frames>=%d, tip<=%.1fcm/B, ang<=%.1fdeg/B, lat<=%.1fcm)" % [lbl_full, min_wd_frames if min_wd_frames < 999 else 0, max_wd_tip_cm, max_wd_ang_deg, max_wd_lat_cm])
		pruefe(max_raise_tip_cm <= 28.0, "Kampfort %s: weiches Aufrichten ohne Spitzen-Peitsche (max=%.1fcm/B <= 28 cm)" % [lbl_full, max_raise_tip_cm])
	kf.set_process(false); kf.busy = true; kf.playing = false; kf.ring_open = false
	if kf.worker and kf.worker.is_started():
		kf.end_asked = "QUIT"; kf.ring_sem.post(); kf.worker.wait_to_finish()
	kf.queue_free()
	await _warte_frames(3)

extends SceneTree
# K1-039: Zweihandhammer (maul; greataxe, greataxe_grak, greatsword, warhammer unveraendert):
#   Teil A (laeuft immer, auch in logik.txt mit KERNTEST=1 ohne Kaufmodelle):
#     1. daten/zweihand_hammer.json vollstaendig, "maul" + P2_IdleBlock + Stab_vor/Stab_sprung + grip_l_lokal [0, -0.24, 0];
#        daten/zweihand_schwert.json (greatsword) und daten/zweihand_grossaxt.json (greataxe) unveraendert.
#     2. Katalog ("maul" -> eigenbau_waffe.py maul, "warhammer" -> eigenbau_waffe.py warhammer, "greataxe" -> eigenbau_waffe.py greataxe, "greataxe_grak" -> waffen.py greataxe-grak).
#     3. Ebene (ebene.gd): Arena.modell == "held:FIGHTER:maul", form_von hat Stab_vor/Stab_sprung (+ tief),
#        reichweite > 1.2 m, ebene.vorstoss liefert reicht/niedrig in der Ebene.
#     4. Figur._zweihand_schwert/_idle/_ebene_angriff mit Mock-Animationen (waehlt P2_IdleBlock und Stab_*, nie P1_/SS_).
#   Teil B (sperrend im CI mit Kaufmodellen; bei KERNTEST=1 uebersprungen):
#     1. maul.bin in daten/waffen/ und kampf/daten/ vorhanden.
#     2. Alle 5 Voelker x 2 Geschlechter (HUMAN, ELF, DWARF, HALFLING, HALF_ORC):
#        ZweiStuetzhand vor FesteFaust, beide Haende am Griff in Bereitschaft (P2_IdleBlock),
#        Schritt (Gehen_axt, Rennen_axt, Drehen_L), Hieb (Stab_vor, Stab_sprung), Parade (P2_ParryFront)
#        und Treffer (hr <= 0.005 m, hl <= 0.030 m), 0 Durchdringung am Koerper/Boden.
#     3. Echter Kampf mit maul gegen GOBLINS und RATS + Waffenwechsel entfernt ZweiStuetzhand.
#
# Aufruf im Ordner godot: --headless --path . --fixed-fps 30 -s res://tests/zweihandhammer_k1_039.gd -> "ZWEIHANDHAMMER_K1_039 0 Fehler"

const Aufruf = preload("res://kampf/aufruf.gd")
const Figur = preload("res://kampf/figur.gd")
const Arena = preload("res://regeln/arena.gd")
const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const ZweiStuetzhand = preload("res://kampf/zwei_stuetzhand.gd")

const GRIP_L := Vector3(0.0, -0.24, 0.0)
const SPITZE_LOKAL := Vector3(0.0, 0.88, 0.0)
const KOPF_L_LOKAL := Vector3(-0.12, 0.81, 0.0)
const KOPF_R_LOKAL := Vector3(0.12, 0.81, 0.0)
const SCHUH_LOKAL := Vector3(0.0, -0.42, 0.0)
const VOELKER := [
	["Mensch", "m"], ["Mensch", "w"],
	["Elf", "m"], ["Elf", "w"],
	["Zwerg", "m"], ["Zwerg", "w"],
	["Hügelvolk", "m"], ["Hügelvolk", "w"],
	["Orkblütiger", "m"], ["Orkblütiger", "w"],
]

var falsch := 0


func _initialize() -> void:
	_lauf.call_deferred()


func pruefe(ok: bool, was: String) -> void:
	if not ok:
		falsch += 1
		print("FEHLER ", was)


func _maul_stueck() -> Dictionary:
	return {"uid": 9839, "base": "maul", "rarity": "COMMON", "ilvl": 4, "guete": 0, "rolls": [], "unique": null}


func _pruefe_teil_a() -> void:
	pruefe(FileAccess.file_exists(ZweiStuetzhand.REGEL_PFAD_HAMMER), "zweihand_hammer.json fehlt")
	var cfg := ZweiStuetzhand.lade_regel(ZweiStuetzhand.REGEL_PFAD_HAMMER)
	pruefe(not cfg.is_empty(), "zweihand_hammer.json leer/ungueltig")
	for k: String in ["waffen", "ruhe", "gehen_vor", "rennen_vor", "hiebe", "grip_l_lokal", "pol_vorn", "pol_links", "pol_oben", "max_arm_anteil", "schluesselbein_max_grad", "einziehen_reserve_m", "ik_schritte"]:
		pruefe(cfg.has(k), "zweihand_hammer.json Schluessel fehlt: " + k)
	pruefe("maul" in (cfg.get("waffen", []) as Array), "maul fehlt in zweihand_hammer.json waffen")
	pruefe(String(cfg.get("ruhe", "")) == "P2_IdleBlock", "zweihand_hammer.json ruhe != P2_IdleBlock")
	pruefe(String(cfg.get("gehen_vor", "")) == "Gehen_axt", "zweihand_hammer.json gehen_vor != Gehen_axt")
	pruefe(String(cfg.get("rennen_vor", "")) == "Rennen_axt", "zweihand_hammer.json rennen_vor != Rennen_axt")
	pruefe(str(cfg.get("hiebe", [])) == str(["Stab_vor", "Stab_sprung"]), "zweihand_hammer.json hiebe != [Stab_vor, Stab_sprung]")
	var gl_arr: Array = cfg.get("grip_l_lokal", [])
	pruefe(gl_arr.size() >= 3 and is_equal_approx(float(gl_arr[1]), -0.24), "zweihand_hammer.json grip_l_lokal != [0, -0.24, 0]")

	var gs_cfg := ZweiStuetzhand.lade_regel()
	pruefe("greatsword" in (gs_cfg.get("waffen", []) as Array), "greatsword fehlt in zweihand_schwert.json")
	var ga_cfg := ZweiStuetzhand.lade_regel(ZweiStuetzhand.REGEL_PFAD_AXT)
	pruefe("greataxe" in (ga_cfg.get("waffen", []) as Array), "greataxe fehlt in zweihand_grossaxt.json")

	var ke: Dictionary = Katalog.eintrag("maul")
	pruefe(not ke.is_empty(), "Katalog.eintrag fehlt: maul")
	pruefe(String(ke.get("netz", "")) == "eigenbau_waffe.py maul", "maul netz != eigenbau_waffe.py maul (%s)" % ke.get("netz", ""))
	pruefe(String(Katalog.eintrag("warhammer").get("netz", "")) == "eigenbau_waffe.py warhammer", "warhammer netz veraendert")
	pruefe(String(Katalog.eintrag("greataxe").get("netz", "")) == "eigenbau_waffe.py greataxe", "greataxe netz veraendert")
	pruefe(String(Katalog.eintrag("greataxe_grak").get("netz", "")) == "waffen.py greataxe-grak", "greataxe_grak netz veraendert")

	var form := Arena.form_von("held:FIGHTER:maul")
	pruefe(not form.is_empty(), "Arena.form_von(held:FIGHTER:maul) fehlt")
	pruefe(String(form.get("haltung", "")) == "P2_IdleBlock", "form.haltung != P2_IdleBlock")
	var ang: Dictionary = form.get("angriffe", {})
	pruefe(ang.has("Stab_vor") and ang.has("Stab_sprung"), "form.angriffe fehlt Stab_vor/Stab_sprung")
	pruefe(ang.get("Stab_vor", {}).has("tief") and ang.get("Stab_sprung", {}).has("tief"), "Stab_vor/Stab_sprung ohne tief")
	pruefe(Arena.reichweite_von("held:FIGHTER:maul") > 1.2, "Arena.reichweite_von(held:FIGHTER:maul) <= 1.2")

	var tab := Tabellen.lade()
	var skills := {}
	for s: Dictionary in tab["skills"]:
		skills[s["id"]] = s
	var monsters := {}
	for m: Dictionary in tab["monsters"]:
		monsters[m["id"]] = m
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	hw.stufe = 4
	hw.voll()
	hw.ausruestung["MAIN_HAND"] = _maul_stueck()
	hw.ausruestung.erase("OFF_HAND")
	var blatt := Aufruf.blatt(hw, null)
	var hf := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), blatt, 120, null, skills)
	pruefe(Arena.modell(hf) == "held:FIGHTER:maul", "Arena.modell(maul) != held:FIGHTER:maul")

	var rats := Aufruf.gegner("RATTE", monsters, Wuerfel.new(7))
	var mars := Mars.new([hf], rats, tab, Wuerfel.new(7), Wuerfel.new(11))
	mars.arena_an = true
	mars.brs_einrichten()
	mars.start(func(_t: Variant, _i: Variant) -> String: return Mars.GOOD)
	var eb: RefCounted = mars._ebene()
	eb._sync()
	var ef: Variant = eb.finde("hero")
	var et: Variant = eb.finde(rats[0].id)
	ef.p = Vector2(-0.5, 0.0)
	et.p = Vector2(0.7, 0.0)
	var vor: Dictionary = eb.vorstoss(ef, et, 0.0)
	var n_reicht: Array = (vor.get("niedrig", {}) as Dictionary).get("reicht", [])
	pruefe("Stab_vor" in n_reicht or "Stab_sprung" in n_reicht, "Ebene.vorstoss niedrig reicht ohne Stab_*: " + str(vor))
	mars.ebene.mars = null
	mars.ebene = null

	var zs := ZweiStuetzhand.new()
	pruefe(zs.cache_schluessel() is Array and not zs.cache_schluessel().is_empty(), "ZweiStuetzhand.cache_schluessel leer")
	zs.free()

	# Mock-Figur-Check ohne Kaufmodelle
	var mf := Figur.new()
	var ap := AnimationPlayer.new()
	var lib := AnimationLibrary.new()
	for an_nm: String in ["P2_IdleBlock", "P1_IdleCombat", "P1_Blocked", "Stab_vor", "Stab_sprung", "P1_AttackA", "Gehen", "Gehen_axt"]:
		var a := Animation.new()
		a.length = 1.7
		lib.add_animation(an_nm, a)
	ap.add_animation_library("", lib)
	var dummy := Node3D.new()
	dummy.add_child(ap)
	mf.add_child(dummy)
	mf.fighter = hf
	mf.kauf = true
	mf.anim = ap
	mf.model = dummy
	root.add_child(mf)
	pruefe(mf._zweihand_schwert(), "Figur._zweihand_schwert() == false mit maul Mock")
	mf._idle(0.0)
	pruefe(String(ap.assigned_animation) == "P2_IdleBlock", "Mock _idle != P2_IdleBlock (%s)" % ap.assigned_animation)
	mf.tween = mf.create_tween()
	var w1 := mf._ebene_angriff(null, false, Vector3.INF, false, vor)
	pruefe(mf.schlag_name in ["Stab_vor", "Stab_sprung"], "Mock _ebene_angriff waehlte %s statt Stab_vor/Stab_sprung" % mf.schlag_name)
	pruefe(w1.size() >= 2 and float(w1[1]) > 0.5, "Mock Aufschlagzeit ungueltig: " + str(w1))
	if mf.tween != null and mf.tween.is_running():
		mf.tween.kill()
	mf.queue_free()
	await process_frame


func _miss_pose(hero: Node, sk: Skeleton3D, w_node: Node3D, label: String, anim_nm: String, seek_t: float, check_clip := true) -> void:
	var cap := {"done": false}
	var fn := func() -> void:
		if cap["done"]:
			return
		var T_r := Tragen.faust_waffe(sk, "r", "einhand")
		var T_l := Tragen.faust_waffe(sk, "l", "einhand")
		var w_sk: Transform3D = sk.get_bone_global_pose(sk.find_bone("hand_r")) * w_node.transform
		var gl_sk: Vector3 = T_r * GRIP_L
		cap["hr"] = T_r.origin.distance_to(w_sk.origin)
		cap["hl"] = T_l.origin.distance_to(gl_sk)
		var g0: Vector3 = hero.global_transform * sk.transform * w_sk.origin
		var tip: Vector3 = hero.global_transform * sk.transform * (w_sk * SPITZE_LOKAL)
		var kl: Vector3 = hero.global_transform * sk.transform * (w_sk * KOPF_L_LOKAL)
		var kr: Vector3 = hero.global_transform * sk.transform * (w_sk * KOPF_R_LOKAL)
		var schuh: Vector3 = hero.global_transform * sk.transform * (w_sk * SCHUH_LOKAL)
		var min_y: float = minf(minf(tip.y, schuh.y), minf(kl.y, kr.y)) - hero.global_position.y
		cap["tip_y"] = min_y
		var min_k := INF
		if check_clip:
			for c in hero.kapseln():
				var cn := String(c[3]).to_lower() if c.size() > 3 else ""
				if cn.contains("hand") or cn.contains("finger") or cn.contains("thumb") or cn.contains("index") or cn.contains("middle") or cn.contains("ring") or cn.contains("pinky"):
					continue
				var a := c[0] as Vector3
				var b := c[1] as Vector3
				var r := float(c[2])
				for si in range(3, 11):
					var p := g0.lerp(tip, float(si) / 10.0)
					var d := Geometry3D.get_closest_point_to_segment(p, a, b).distance_to(p) - r
					min_k = minf(min_k, d)
				for ki in range(0, 5):
					var pk := kl.lerp(kr, float(ki) / 4.0)
					var dk := Geometry3D.get_closest_point_to_segment(pk, a, b).distance_to(pk) - r
					min_k = minf(min_k, dk)
		cap["clip_d"] = min_k
		cap["done"] = true

	hero.anim.play(anim_nm, 0.0)
	hero.anim.seek(seek_t, true)
	sk.skeleton_updated.connect(fn)
	for _i in 3:
		if cap["done"]:
			break
		await process_frame
	if sk.skeleton_updated.is_connected(fn):
		sk.skeleton_updated.disconnect(fn)
	if not cap["done"]:
		pruefe(false, "%s %s: skeleton_updated nicht ausgeloest" % [label, anim_nm])
		return
	pruefe(float(cap["hr"]) <= 0.005, "%s %s: rechte Hand hr=%.4f m > 0.005" % [label, anim_nm, float(cap["hr"])])
	pruefe(float(cap["hl"]) <= 0.030, "%s %s: linke Hand hl=%.4f m > 0.030" % [label, anim_nm, float(cap["hl"])])
	pruefe(float(cap["tip_y"]) >= -0.04, "%s %s: Hammer unter Boden (min_y=%.3f m)" % [label, anim_nm, float(cap["tip_y"])])
	if check_clip:
		pruefe(float(cap["clip_d"]) >= -0.005, "%s %s: Hammer-Clipping am Koerper (dist=%.4f m)" % [label, anim_nm, float(cap["clip_d"])])


func _pruefe_teil_b() -> void:
	pruefe(FileAccess.file_exists("res://kampf/daten/maul.bin"), "kampf/daten/maul.bin fehlt")
	pruefe(FileAccess.file_exists("res://daten/waffen/maul.bin"), "daten/waffen/maul.bin fehlt")

	for i in VOELKER.size():
		var volk: String = VOELKER[i][0]
		var geschl: String = VOELKER[i][1]
		var label := "%s_%s" % [volk, geschl]
		var h := BrsHeld.fuer_spiel("Probe", volk, "Wachsoldat")
		h.stufe = 4
		h.ablegen("OFF_HAND")
		h.anlegen(_maul_stueck())
		h.voll()
		var a := Aufruf.new()
		root.add_child(a)
		var v_id := String(HeldFigur.VOLK_MODELL.get(volk, "HUMAN"))
		var lage := {"aussehen": HeldFigur.vorgabe("Wachsoldat", geschl, v_id), "platz": "lichtung", "blende": false, "eroeffnung": "HERO_FIRST"}
		var ok := a.starte("GOBLINS", h, null, "wald", "tag", 0, -1, -1, 7, Callable(), lage)
		pruefe(ok, label + ": Aufruf.starte fehlgeschlagen")
		if not ok:
			a.queue_free()
			continue
		for _f in 8:
			await process_frame
		var kf: Variant = a.kampf
		var g := 0
		while kf != null and (kf.verhuellt or kf.busy) and g < 150:
			await process_frame
			g += 1
		var hero: Node = kf.figures.get("hero") if kf else null
		pruefe(hero != null and hero.model != null, label + ": Held im Kampf fehlt")
		if hero == null or hero.model == null:
			a.queue_free()
			continue
		var sk := hero.model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		var zs := sk.get_node_or_null("ZweiStuetzhand") as SkeletonModifier3D
		var ff := sk.get_node_or_null("FesteFaust") as SkeletonModifier3D
		pruefe(zs != null and zs.active, label + ": ZweiStuetzhand fehlt oder inaktiv")
		pruefe(ff != null and ff.active, label + ": FesteFaust fehlt oder inaktiv")
		if zs == null or ff == null:
			a.queue_free()
			continue
		pruefe(zs.get_index() < ff.get_index(), label + ": ZweiStuetzhand liegt nicht vor FesteFaust")
		pruefe(String(hero.anim.current_animation) == "P2_IdleBlock", label + ": Ruhehaltung != P2_IdleBlock (%s)" % hero.anim.current_animation)
		var w_node := zs.get("waffe") as Node3D
		pruefe(w_node != null, label + ": ZweiStuetzhand.waffe == null")
		if w_node != null:
			await _miss_pose(hero, sk, w_node, label, "P2_IdleBlock", 0.0)
			await _miss_pose(hero, sk, w_node, label, "Gehen_axt", 0.35)
			await _miss_pose(hero, sk, w_node, label, "Rennen_axt", 0.25)
			await _miss_pose(hero, sk, w_node, label, "Stab_vor", 1.00)
			await _miss_pose(hero, sk, w_node, label, "Stab_sprung", 1.60)
			await _miss_pose(hero, sk, w_node, label, "P2_ParryFront", 0.25)
			hero._schild_halten(true, true, hero.WAFFEN_ARME, hero._zwei_ruhe())
			await _miss_pose(hero, sk, w_node, label, "Treffer", 0.20)
			await _miss_pose(hero, sk, w_node, label, "Drehen_L", 0.25)
			hero._schild_halten(false)

		# Beim Menschen: echter Angriff + Waffenwechsel entfernt ZweiStuetzhand
		if volk == "Mensch" and geschl == "m":
			var enemy: Node = null
			for fig: Node in kf.figures.values():
				if fig.fighter.side == "FOES":
					enemy = fig
					break
			if enemy != null:
				hero.strike(enemy, {"spell": null, "hit": true})
				for _f in 4:
					await process_frame
				pruefe(hero.schlag_name in ["Stab_vor", "Stab_sprung"], "Kampfangriff waehlte %s statt Stab_vor/Stab_sprung" % hero.schlag_name)
			hero.fighter.hero["main"] = {"id": "longsword", "de": "Langschwert", "en": "Longsword", "ranged": false, "reach": false, "two": false, "type": "SLASHING"}
			hero.fighter.hero["off"] = {"id": "shield", "de": "Schild", "en": "Shield"}
			hero.waffe_ziehen(false)
			await process_frame
			hero.waffe_ziehen(true)
			await process_frame
			pruefe(sk.get_node_or_null("ZweiStuetzhand") == null, "Nach Wechsel auf Langschwert+Schild bleibt ZweiStuetzhand")
		a.queue_free()
		for _f in 3:
			await process_frame

	# Tiefer Hieb gegen RATS (Ebene niedrig / tief)
	var hr := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	hr.stufe = 4
	hr.ablegen("OFF_HAND")
	hr.anlegen(_maul_stueck())
	hr.voll()
	var ar := Aufruf.new()
	root.add_child(ar)
	var lr := {"aussehen": HeldFigur.vorgabe("Wachsoldat", "m", "HUMAN"), "platz": "lichtung", "blende": false, "eroeffnung": "HERO_FIRST"}
	if ar.starte("RATS", hr, null, "wald", "tag", 0, -1, -1, 7, Callable(), lr):
		for _f in 8:
			await process_frame
		var kfr: Variant = ar.kampf
		var gr := 0
		while kfr != null and (kfr.verhuellt or kfr.busy) and gr < 150:
			await process_frame
			gr += 1
		var heror: Node = kfr.figures.get("hero") if kfr else null
		var rat: Node = null
		if kfr:
			for fig: Node in kfr.figures.values():
				if fig.fighter.side == "FOES":
					rat = fig
					break
		if heror != null and rat != null:
			var eb: RefCounted = kfr.mars._ebene()
			eb._sync()
			var ef_r: Variant = eb.finde("hero")
			var et_r: Variant = eb.finde(rat.fighter.id)
			ef_r.p = Vector2(-0.5, 0.0)
			et_r.p = Vector2(0.7, 0.0)
			var vor_r: Dictionary = eb.vorstoss(ef_r, et_r, 0.0)
			var t_dict: Dictionary = (vor_r.get("niedrig", {}) as Dictionary).get("t", {})
			pruefe(t_dict.has("Stab_vor") or t_dict.has("Stab_sprung"), "RATS vorstoss niedrig ohne Stab_*: " + str(vor_r))
			heror.strike(rat, {"spell": null, "hit": true})
			for _f in 4:
				await process_frame
			pruefe(heror.schlag_name in ["Stab_vor", "Stab_sprung"], "RATS Kampfangriff waehlte %s statt Stab_*" % heror.schlag_name)
	ar.queue_free()
	for _f in 3:
		await process_frame


func _lauf() -> void:
	Spr_init()
	await _pruefe_teil_a()
	var hat_modelle := FileAccess.file_exists("res://daten/held.bin") and FileAccess.file_exists("res://daten/kampf-bewegungen.bin")
	if hat_modelle and OS.get_environment("KERNTEST") != "1":
		await _pruefe_teil_b()
	elif OS.get_environment("KERNTEST") == "1":
		print("ZWEIHANDHAMMER_K1_039 Teil B uebersprungen (KERNTEST=1)")
	else:
		pruefe(false, "Kaufmodelle fehlen (held.bin / kampf-bewegungen.bin)")
	print("ZWEIHANDHAMMER_K1_039 %d Fehler" % falsch)
	quit(1 if falsch > 0 else 0)


func Spr_init() -> void:
	Sprache.setze("de")
	Sprache.lade()

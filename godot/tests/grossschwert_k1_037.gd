extends SceneTree
# K1-037: Zweihand-Grossschwert (+ "Die Namenlose" aus der Truhe cave_3):
#   Teil A (laeuft immer, auch in logik.txt mit KERNTEST=1 ohne Kaufmodelle):
#     1. daten/zweihand_schwert.json vollstaendig, "greatsword" + P2_IdleBlock + Stab_vor/Stab_sprung.
#     2. Katalog ("greatsword" und "greatsword_nameless" -> eigenbau_waffe.py greatsword),
#        Geschichte.truhen_waffe -> "greatsword_nameless" -> Beute.einzel base "greatsword".
#     3. Ebene (ebene.gd): Arena.modell == "held:FIGHTER:greatsword", form_von hat Stab_vor/Stab_sprung (+ tief),
#        reichweite > 1.5 m, ebene.vorstoss liefert reicht/niedrig in der Ebene.
#     4. Figur._zweihand_schwert/_idle/_ebene_angriff mit Mock-Animationen (waehlt P2_IdleBlock und Stab_*, nie P1_/SS_).
#   Teil B (sperrend im CI mit Kaufmodellen; bei KERNTEST=1 oder ohne held.bin uebersprungen):
#     1. greatsword.bin in daten/waffen/ und kampf/daten/ vorhanden.
#     2. Alle 5 Voelker x 2 Geschlechter (HUMAN, ELF, DWARF, HALFLING, HALF_ORC):
#        ZweiStuetzhand vor FesteFaust, beide Haende am Griff in Bereitschaft (P2_IdleBlock),
#        Schritt (Gehen_axt, Rennen_axt, Drehen_L), Hieb (Stab_vor, Stab_sprung), Parade (P2_ParryFront)
#        und Treffer (hr <= 0.005 m, hl <= 0.030 m), 0 Klingen-Durchdringung am Koerper/Boden.
#     3. Echter Kampf mit "Die Namenlose" gegen GOBLINS und RATS + Waffenwechsel entfernt ZweiStuetzhand.
#
# Aufruf im Ordner godot: --headless --path . --fixed-fps 30 -s res://tests/grossschwert_k1_037.gd -> "GROSSSCHWERT_K1_037 0 Fehler"

const Aufruf = preload("res://kampf/aufruf.gd")
const Figur = preload("res://kampf/figur.gd")
const Arena = preload("res://regeln/arena.gd")
const Ebene = preload("res://regeln/ebene.gd")
const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const ZweiStuetzhand = preload("res://kampf/zwei_stuetzhand.gd")

const GRIP_L := Vector3(0.0, -0.14, 0.0)
const SPITZE_LOKAL := Vector3(0.0, 1.24, 0.0)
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


func _gs_stueck() -> Dictionary:
	return {"uid": 9801, "base": "greatsword", "rarity": "COMMON", "ilvl": 3, "guete": 0, "rolls": [], "unique": null}


func _pruefe_teil_a() -> void:
	pruefe(FileAccess.file_exists(ZweiStuetzhand.REGEL_PFAD), "zweihand_schwert.json fehlt")
	var cfg := ZweiStuetzhand.lade_regel()
	pruefe(not cfg.is_empty(), "zweihand_schwert.json leer/ungueltig")
	for k: String in ["waffen", "ruhe", "gehen_vor", "rennen_vor", "hiebe", "grip_l_lokal", "pol_vorn", "pol_links", "pol_oben", "max_arm_anteil", "schluesselbein_max_grad", "einziehen_reserve_m", "ik_schritte"]:
		pruefe(cfg.has(k), "zweihand_schwert.json Schluessel fehlt: " + k)
	pruefe("greatsword" in (cfg.get("waffen", []) as Array), "greatsword fehlt in zweihand_schwert.json waffen")
	pruefe(String(cfg.get("ruhe", "")) == "P2_IdleBlock", "zweihand_schwert.json ruhe != P2_IdleBlock")
	pruefe(String(cfg.get("gehen_vor", "")) == "Gehen_axt", "zweihand_schwert.json gehen_vor != Gehen_axt")
	pruefe(String(cfg.get("rennen_vor", "")) == "Rennen_axt", "zweihand_schwert.json rennen_vor != Rennen_axt")
	pruefe(str(cfg.get("hiebe", [])) == str(["Stab_vor", "Stab_sprung"]), "zweihand_schwert.json hiebe != [Stab_vor, Stab_sprung]")

	for wid: String in ["greatsword", "greatsword_nameless"]:
		var ke: Dictionary = Katalog.eintrag(wid)
		pruefe(not ke.is_empty(), "Katalog.eintrag fehlt: " + wid)
		pruefe(String(ke.get("netz", "")) == "eigenbau_waffe.py greatsword", "%s netz != eigenbau_waffe.py greatsword (%s)" % [wid, ke.get("netz", "")])

	var truhe_id := Geschichte.truhen_waffe({"Zweihänder": 3, "Einhänder": 1})
	pruefe(truhe_id == "greatsword_nameless", "Geschichte.truhen_waffe(Zweihaender) -> " + truhe_id)
	var nameless := Beute.einzel("greatsword_nameless", 9802, 3)
	pruefe(String(nameless.get("base", "")) == "greatsword", "Die Namenlose base != greatsword")
	pruefe(String(nameless.get("unique", "")) == "greatsword_nameless", "Die Namenlose unique != greatsword_nameless")

	var form := Arena.form_von("held:FIGHTER:greatsword")
	pruefe(not form.is_empty(), "Arena.form_von(held:FIGHTER:greatsword) fehlt")
	pruefe(String(form.get("haltung", "")) == "P2_IdleBlock", "form.haltung != P2_IdleBlock")
	var ang: Dictionary = form.get("angriffe", {})
	pruefe(ang.has("Stab_vor") and ang.has("Stab_sprung"), "form.angriffe fehlt Stab_vor/Stab_sprung")
	pruefe(ang.get("Stab_vor", {}).has("tief") and ang.get("Stab_sprung", {}).has("tief"), "Stab_vor/Stab_sprung ohne tief")
	pruefe(Arena.reichweite_von("held:FIGHTER:greatsword") > 1.5, "Arena.reichweite_von(held:FIGHTER:greatsword) <= 1.5")

	var tab := Tabellen.lade()
	var skills := {}
	for s: Dictionary in tab["skills"]:
		skills[s["id"]] = s
	var monsters := {}
	for m: Dictionary in tab["monsters"]:
		monsters[m["id"]] = m
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	hw.stufe = 3
	hw.voll()
	hw.ausruestung["MAIN_HAND"] = nameless
	hw.ausruestung.erase("OFF_HAND")
	var blatt := Aufruf.blatt(hw, null)
	var hf := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), blatt, 120, null, skills)
	pruefe(Arena.modell(hf) == "held:FIGHTER:greatsword", "Arena.modell(Die Namenlose) != held:FIGHTER:greatsword")

	var rats := Aufruf.gegner("RATTE", monsters, Wuerfel.new(7))
	var mars := Mars.new([hf], rats, tab, Wuerfel.new(7), Wuerfel.new(11))
	mars.arena_an = true
	mars.brs_einrichten()
	mars.start(func(_t: Variant, _i: Variant) -> String: return Mars.GOOD)
	var eb: RefCounted = mars._ebene()
	eb._sync()
	var ef: Variant = eb.finde("hero")
	var et: Variant = eb.finde(rats[0].id)
	ef.p = Vector2(-0.6, 0.0)
	et.p = Vector2(0.8, 0.0)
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
	pruefe(mf._zweihand_schwert(), "Figur._zweihand_schwert() == false mit Mock")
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
		cap["tip_y"] = tip.y - hero.global_position.y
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
	pruefe(float(cap["tip_y"]) >= -0.04, "%s %s: Spitze unter Boden (tip_y=%.3f m)" % [label, anim_nm, float(cap["tip_y"])])
	if check_clip:
		pruefe(float(cap["clip_d"]) >= -0.005, "%s %s: Klingen-Clipping am Koerper (dist=%.4f m)" % [label, anim_nm, float(cap["clip_d"])])


func _pruefe_teil_b() -> void:
	pruefe(FileAccess.file_exists("res://kampf/daten/greatsword.bin"), "kampf/daten/greatsword.bin fehlt")
	pruefe(FileAccess.file_exists("res://daten/waffen/greatsword.bin"), "daten/waffen/greatsword.bin fehlt")

	for i in VOELKER.size():
		var volk: String = VOELKER[i][0]
		var geschl: String = VOELKER[i][1]
		var label := "%s_%s" % [volk, geschl]
		var h := BrsHeld.fuer_spiel("Probe", volk, "Wachsoldat")
		h.stufe = 3
		h.ablegen("OFF_HAND")
		h.anlegen(Beute.einzel("greatsword_nameless", 9802, 3) if i % 2 == 0 else _gs_stueck())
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

		# Beim Menschen: Waffenwechsel entfernt ZweiStuetzhand + echter Angriffswurf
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


func _lauf() -> void:
	Spr_init()
	await _pruefe_teil_a()
	var hat_modelle := FileAccess.file_exists("res://daten/held.bin") and FileAccess.file_exists("res://daten/kampf-bewegungen.bin")
	if hat_modelle and OS.get_environment("KERNTEST") != "1":
		await _pruefe_teil_b()
	elif OS.get_environment("KERNTEST") == "1":
		print("GROSSSCHWERT_K1_037 Teil B uebersprungen (KERNTEST=1)")
	else:
		pruefe(false, "Kaufmodelle fehlen (held.bin / kampf-bewegungen.bin)")
	print("GROSSSCHWERT_K1_037 %d Fehler" % falsch)
	quit(1 if falsch > 0 else 0)


func Spr_init() -> void:
	Sprache.setze("de")
	Sprache.lade()

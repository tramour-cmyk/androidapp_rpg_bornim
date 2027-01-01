extends SceneTree
# K1-122: Linker Faustschluss & Fackelsitz im Hoehlenkampf (P1_IdleCombat + Schritt/Hieb/Rueckkehr + Waffenwechsel).
#
# Teil A (laeuft immer, auch in logik.txt mit KERNTEST=1 ohne Kaufmodelle):
#   prueft daten/fackel_hand.json, faust_stab.json und SchildFaust-Fackel-Schnittstelle.
# Teil B (sperrend im CI mit Kaufmodellen; ohne Modelle nur bei KERNTEST=1 uebersprungen):
#   1. Hoehlenkampf (hoehle/halle, nacht, held_WACHE_M mit Langschwert + Fackel):
#      FackelFaust vorhanden, Fackellicht wie in der Welt (kraft=2.2 mal hoehlenlicht.json mass.handfackel, light_specular=0.0, sichtbar).
#   2. P1_IdleCombat: Fackelschaft exakt in der geschlossenen linken Handflaeche (< 2 mm Abstand, < 1 Grad zur Faustachse),
#      alle 5 Finger (index/middle/ring/pinky/thumb_03_l) eng um den Schaft (< 4.5 cm), Armgelenk-Position unveraendert.
#   3. Schritt + Hieb + Rueckkehr zu P1_IdleCombat: kein Konflikt, Schaft bleibt sauber in der geschlossenen Faust.
#   4. Waffenwechsel auf Zweihaender -> Fackel & FackelFaust weg; zurueck auf Langschwert -> wieder da.
#   5. Zwerg (DWARF) mit Fackel in P1_IdleCombat: Schaft in der geschlossenen Faust (< 3 mm, < 1 Grad).
#
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/fackel_hand_k1_122.gd -> "FACKEL_HAND_K1_122 0 Fehler"

const Aufruf = preload("res://kampf/aufruf.gd")
const Figur = preload("res://kampf/figur.gd")

var falsch := 0


func _initialize() -> void:
	_lauf.call_deferred()


func pruefe(ok: bool, was: String) -> void:
	if not ok:
		falsch += 1
		print("FEHLER ", was)


func _stueck(base: String) -> Dictionary:
	return {"uid": 9700 + base.length(), "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null}


func _pruefe_teil_a() -> void:
	pruefe(FileAccess.file_exists(Figur.FACKEL_HAND_DATEI), "fackel_hand.json fehlt")
	var cfg := Figur._fackel_hand_daten()
	pruefe(not cfg.is_empty(), "fackel_hand.json nicht ladbar")
	for k in ["faust", "aufricht_anteil", "unterarm_dreht", "unterarm_max_grad", "min_x_laenge", "min_achse_laenge"]:
		pruefe(cfg.has(k), "fackel_hand.json Schluessel fehlt: " + k)
	var faust_name := String(cfg.get("faust", ""))
	pruefe(faust_name != "" and not Tragen.faust_daten(faust_name).is_empty(), "Faustdaten fehlen fuer: " + faust_name)
	var sf := Figur.SchildFaust.new()
	pruefe(sf.has_method("_richte_fackel"), "SchildFaust._richte_fackel fehlt")
	sf.free()


func _miss_hand(sk: Skeleton3D, fk: Fackel, faust_name: String) -> Dictionary:
	var cap := {}
	var fn := func() -> void:
		var tw := sk.global_transform * Tragen.faust_waffe(sk, "l", faust_name)
		var f_pos := fk.global_position
		var f_y := fk.global_basis.y.normalized()
		var t_y := tw.basis.y.normalized()
		var max_f := 0.0
		for n in ["index_03_l", "middle_03_l", "ring_03_l", "pinky_03_l", "thumb_03_l"]:
			var bi := sk.find_bone(n)
			if bi >= 0:
				var p := sk.global_transform * sk.get_bone_global_pose(bi).origin
				var v := p - f_pos
				var d := (v - f_y * v.dot(f_y)).length()
				max_f = maxf(max_f, d)
		var ang := rad_to_deg(f_y.angle_to(t_y))
		cap["dist_pos"] = f_pos.distance_to(tw.origin)
		cap["ang"] = minf(ang, 180.0 - ang)
		cap["max_finger"] = max_f
		cap["hand_l"] = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("hand_l")).origin
	sk.skeleton_updated.connect(fn)
	await process_frame
	await process_frame
	if sk.skeleton_updated.is_connected(fn):
		sk.skeleton_updated.disconnect(fn)
	return cap


func _starte_hoehle(volk: String) -> Dictionary:
	var h := BrsHeld.fuer_spiel("Probe", "Zwerg" if volk == "DWARF" else "Mensch", "Wachsoldat")
	h.stufe = 5
	h.ablegen("OFF_HAND")
	h.anlegen(_stueck("torch"))
	h.voll()
	var a := Aufruf.new()
	root.add_child(a)
	var lage := {"aussehen": HeldFigur.vorgabe("Wachsoldat", "m", volk), "platz": "halle", "blende": false, "eroeffnung": "HERO_FIRST"}
	var ok := a.starte("GOBLINS", h, null, "hoehle", "nacht", 2, -1, -1, 7, Callable(), lage)
	pruefe(ok, volk + ": Aufruf.starte fehlgeschlagen")
	if not ok:
		a.queue_free()
		return {}
	for _i in 10:
		await process_frame
	var kf: Variant = a.kampf
	var guard := 0
	while kf != null and (kf.verhuellt or kf.busy) and guard < 180:
		await process_frame
		guard += 1
	for _i in 8:
		await process_frame
	return {"a": a, "kf": kf, "hero": kf.figures.get("hero") if kf else null}


func _pruefe_teil_b() -> void:
	var cfg := Figur._fackel_hand_daten()
	var faust_name := String(cfg.get("faust", "stab"))

	# 1. Mensch Wachsoldat im Hoehlenkampf
	var s := await _starte_hoehle("HUMAN")
	var a: Node = s.get("a")
	var kf: Variant = s.get("kf")
	var hero: Variant = s.get("hero")
	if hero == null or hero.model == null:
		pruefe(false, "HUMAN: Held fehlt")
		if a: a.queue_free()
		return
	var sk := hero.model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var ff := sk.get_node_or_null("FackelFaust")
	pruefe(hero.fackel != null, "HUMAN: Fackel fehlt")
	pruefe(ff != null, "HUMAN: FackelFaust fehlt")
	if hero.fackel == null or ff == null:
		a.queue_free()
		return
	pruefe(hero.fackel.licht != null and hero.fackel.licht.visible, "HUMAN: Fackellicht nicht sichtbar")
	pruefe(hero.fackel.licht != null and is_zero_approx(hero.fackel.licht.light_specular), "HUMAN: Fackellicht light_specular != 0.0")
	# K1-132 (Chef 01.01., 19:25: im Höhlenkampf nicht heller als in der Welt): die 2,2 der Welt mal dem gemessenen Maß der Handfackel
	var mass: float = float(Hoehlenlicht.daten()["welt"]["mass"]["handfackel"]) * Licht.HOEHLE_BELICHTUNG
	pruefe(mass > 0.0 and is_equal_approx(hero.fackel.kraft, 2.2 * mass), "HUMAN: Fackel kraft %.3f != 2.2 x Maß der Höhle %.3f" % [hero.fackel.kraft, mass])

	# 2. P1_IdleCombat Messung + Vergleich hand_l Position gegen deaktivierten Modifier
	var idle := await _miss_hand(sk, hero.fackel, faust_name)
	pruefe(float(idle.get("dist_pos", 9.0)) < 0.002, "HUMAN Idle: Schaft nicht in Faustmitte (%.4f m)" % float(idle.get("dist_pos", 9.0)))
	pruefe(float(idle.get("ang", 99.0)) < 1.0, "HUMAN Idle: Schaftwinkel zur Faustachse zu gross (%.2f Grad)" % float(idle.get("ang", 99.0)))
	pruefe(float(idle.get("max_finger", 9.0)) < 0.045, "HUMAN Idle: Finger nicht um Schaft geschlossen (max %.4f m)" % float(idle.get("max_finger", 9.0)))

	ff.active = false
	var ohne := await _miss_hand(sk, hero.fackel, faust_name)
	ff.active = true
	var hand_versatz: float = (idle["hand_l"] as Vector3).distance_to(ohne["hand_l"] as Vector3)
	pruefe(hand_versatz < 0.002, "HUMAN Idle: Handgelenk-Position gegen Bewegung verschoben (%.4f m)" % hand_versatz)

	# 3. Schritt + Hieb + Rueckkehr nach P1_IdleCombat
	var foes: Array = kf.figures.values().filter(func(x: Variant) -> bool: return x.fighter.monster != null)
	if not foes.is_empty():
		var ziel: Variant = foes[0]
		var p_heim: Vector2 = kf._arena(hero.home)
		var p_ziel: Vector2 = kf._arena(ziel.position)
		var d2 := (p_ziel - p_heim).normalized()
		var p_angriff := p_heim + d2 * minf(1.35, maxf(0.5, p_heim.distance_to(p_ziel) - 1.45))
		var blick: float = (p_ziel - p_heim).angle()
		hero.strike(ziel, {"spell": null, "wege": {"hero": [
			{"h": "heranruecken", "p": p_angriff, "b": blick},
			{"h": "angriff", "p": p_angriff, "b": blick},
			{"h": "zurueck", "p": p_heim, "b": blick},
		]}})
		var sah_aktion := false
		var zurueck_idle := false
		var max_dist_aktion := 0.0
		var max_finger_aktion := 0.0
		var mess_aktion := func() -> void:
			if hero.fackel != null:
				var tw := sk.global_transform * Tragen.faust_waffe(sk, "l", faust_name)
				max_dist_aktion = maxf(max_dist_aktion, (hero.fackel as Fackel).global_position.distance_to(tw.origin))
				var fy: Vector3 = (hero.fackel as Fackel).global_basis.y.normalized()
				for n in ["index_03_l", "middle_03_l", "ring_03_l", "pinky_03_l", "thumb_03_l"]:
					var bi := sk.find_bone(n)
					if bi >= 0:
						var p := sk.global_transform * sk.get_bone_global_pose(bi).origin
						var v: Vector3 = p - (hero.fackel as Fackel).global_position
						max_finger_aktion = maxf(max_finger_aktion, (v - fy * v.dot(fy)).length())
		sk.skeleton_updated.connect(mess_aktion)
		for _i in 180:
			await process_frame
			var cur := String(hero.anim.current_animation) if hero.anim != null else ""
			if cur != "P1_IdleCombat" or String(hero.gang) != "":
				sah_aktion = true
			if sah_aktion and cur == "P1_IdleCombat" and (hero.tween == null or not hero.tween.is_running()) and String(hero.gang) == "":
				zurueck_idle = true
				break
		if sk.skeleton_updated.is_connected(mess_aktion):
			sk.skeleton_updated.disconnect(mess_aktion)
		pruefe(sah_aktion, "HUMAN Kampf: Schritt/Hieb nicht angelaufen")
		pruefe(zurueck_idle, "HUMAN Kampf: nicht zu P1_IdleCombat zurueckgekehrt")
		pruefe(max_dist_aktion < 0.005, "HUMAN Kampf: Schaft wich waehrend Schritt/Hieb aus Faust (%.4f m)" % max_dist_aktion)
		pruefe(max_finger_aktion < 0.048, "HUMAN Kampf: Finger oeffneten sich waehrend Schritt/Hieb (%.4f m)" % max_finger_aktion)
		var nach := await _miss_hand(sk, hero.fackel, faust_name)
		pruefe(float(nach.get("dist_pos", 9.0)) < 0.002 and float(nach.get("max_finger", 9.0)) < 0.045, "HUMAN nach Hieb: P1_IdleCombat-Faust nicht sauber")

	# 4. Waffenwechsel auf Zweihaender und zurueck
	var orig_main = hero.fighter.hero.main
	hero.fighter.hero.main = {"id": "greataxe", "de": "Zweihandaxt", "en": "Greataxe", "ranged": false, "reach": false, "two": true, "type": "SLASHING"}
	hero.waffe_ziehen(false)
	hero.waffe_ziehen(true)
	await process_frame
	pruefe(hero.fackel == null and sk.get_node_or_null("FackelFaust") == null, "Zweihaender: Fackel/FackelFaust nicht abgebaut")
	hero.fighter.hero.main = orig_main
	hero.waffe_ziehen(false)
	hero.waffe_ziehen(true)
	await process_frame
	pruefe(hero.fackel != null and sk.get_node_or_null("FackelFaust") != null, "Rueckwechsel Langschwert: Fackel/FackelFaust fehlt")

	a.queue_free()
	await process_frame

	# 5. Zwerg in P1_IdleCombat
	var sd := await _starte_hoehle("DWARF")
	var ad: Node = sd.get("a")
	var hd_fig: Variant = sd.get("hero")
	if hd_fig != null and hd_fig.model != null and hd_fig.fackel != null:
		var skd := hd_fig.model.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
		pruefe(skd.get_node_or_null("FackelFaust") != null, "DWARF: FackelFaust fehlt")
		var d_idle := await _miss_hand(skd, hd_fig.fackel, faust_name)
		pruefe(float(d_idle.get("dist_pos", 9.0)) < 0.003, "DWARF Idle: Schaft nicht in Faustmitte (%.4f m)" % float(d_idle.get("dist_pos", 9.0)))
		pruefe(float(d_idle.get("ang", 99.0)) < 1.0, "DWARF Idle: Schaftwinkel zu gross (%.2f Grad)" % float(d_idle.get("ang", 99.0)))
	else:
		pruefe(false, "DWARF: Held oder Fackel fehlt")
	if ad:
		ad.queue_free()
	await process_frame


func _lauf() -> void:
	_pruefe_teil_a()
	var hat_modelle := FileAccess.file_exists("res://daten/held_WALD_M.bin") and FileAccess.file_exists("res://daten/kampf-bewegungen.bin")
	if hat_modelle:
		await _pruefe_teil_b()
	elif OS.get_environment("KERNTEST") == "1":
		print("FACKEL_HAND_K1_122 Teil B uebersprungen (KERNTEST=1, ohne Kaufmodelle)")
	else:
		pruefe(false, "Kaufmodelle fehlen (held_WALD_M.bin / kampf-bewegungen.bin)")
	print("FACKEL_HAND_K1_122 %d Fehler" % falsch)
	quit(0 if falsch == 0 else 1)

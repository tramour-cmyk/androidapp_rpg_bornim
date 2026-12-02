extends SceneTree
# 1694 (Auftrag 30.11., 09:20): nur Langschwert Stufe 5, freie Sicht auf die Hand (Strahl Kamera → middle_01_r trifft nichts außer
# dem Held; sonst nächste Drehung aus DREHUNGEN, fest im Skript, alt und neu gleich). Früher: 1694 D, Prüfbild Langschwert Stufe 5, 11, Großaxt Stufe 1 im Dorf wie der Dorffilm 458.3 (spiel.tscn, Spielkamera nah, Spielshader),
# Held in „Stehen“ an fester Stelle der Bewegung; je Waffe die Spielkamera (ganzes Bild) und die rechte Hand nah von vorn und von der
# Seite (eigene Kamera in derselben Welt, gleicher Shader). Bilder nach BILDER=<ordner>/<waffe>-<stufe>-{spiel,vorn,seite}.png.
#   BILDER=/tmp/x xvfb-run -a godot --rendering-driver opengl3 --path . --resolution 540x1170 -s res://tests/bild_faust_1694.gd -- bild1694
#   (ohne Argument hinter „--“ liegt das Hauptmenü über der Welt, spiel.gd Z. 105; Lauf 30.11., 06:38)
const WAFFEN := [["longsword", 5, "UNCOMMON"]]
# 1694 Teil 2 (Auftrag 30.11., 19:32; Sokrates 02.12., 01:22): ALLE=1 je Art aus daten/waffen/staffel.json die erste Form (ihre Stufe),
# BEW=Stehen oder BEW=Gehen (Gehen_<gang> wie tragen.gd), Bewegung bei 0,3 angehalten; NAME=<Kennung> statt Art-Stufe
func _waffen() -> Array:
	if OS.get_environment("ALLE") == "" and OS.get_environment("NUR_ART") == "": return WAFFEN
	var aus := []
	var w: Dictionary = Staffel.daten().get("waffen", {})
	for a in w:
		if OS.get_environment("NUR_ART") != "" and String(a) != OS.get_environment("NUR_ART"): continue
		var stufe := int(OS.get_environment("STUFE")) if OS.get_environment("STUFE") != "" else int(w[a][0]["ab"])
		aus.append([String(a), stufe, "COMMON"])
	return aus
const DREHUNGEN := [50.0, 80.0, 20.0, 110.0, 0.0, 140.0, 170.0, 200.0, 230.0, 260.0, 290.0, 320.0]

# Erster Treffer auf der Strecke von a nach b an allen sichtbaren Netzen außer unter „ohne“ (gezeichnet, nicht Kollision;
# der Dachfirst hat keinen Körper) und an Physikkörpern; Ergebnis [Name, Abstand von a in m] oder [] wenn frei
func _treffer(a: Vector3, b: Vector3, ohne: Node) -> Array:
	var best := []
	var stapel: Array[Node] = [root]
	while stapel:
		var n: Node = stapel.pop_back()
		if n == ohne or n is Camera3D: continue   # Tusche-Fläche hängt an der Kamera (kamera.gd)
		stapel.append_array(n.get_children())
		if not (n is MeshInstance3D) or not (n as MeshInstance3D).is_visible_in_tree(): continue
		var mi := n as MeshInstance3D
		if mi.mesh == null: continue
		var inv := mi.global_transform.affine_inverse()
		var la := inv * a
		var lb := inv * b
		if not mi.mesh.get_aabb().grow(0.01).intersects_segment(la, lb): continue
		var tm := mi.mesh.generate_triangle_mesh()
		if tm == null: continue
		var r: Dictionary = tm.intersect_segment(la, lb)
		if r.is_empty(): continue
		var d := a.distance_to(mi.global_transform * (r["position"] as Vector3))
		if best.is_empty() or d < best[1]: best = [str(mi.get_path()), d]
	var q := PhysicsRayQueryParameters3D.create(a, b)
	var h := root.get_world_3d().direct_space_state.intersect_ray(q)
	if h and not ohne.is_ancestor_of(h["collider"]) and h["collider"] != ohne:
		var d := a.distance_to(h["position"])
		if best.is_empty() or d < best[1]: best = ["Körper " + str(h["collider"].get_path()), d]
	return best

func _initialize() -> void:
	_lauf.call_deferred()

func _bild(pfad: String) -> void:
	if OS.get_environment("TROCKEN") != "":   # Messlauf headless: nur Sicht und Lage, kein Bild
		await process_frame
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(pfad)

# 1694-Ü96 (Sokrates 02.12., 02:27, zweiter Bildlauf nur fürs Bild): ALLE=1 an einem freien Ort (ORT=x,y), Leute und Herde aus,
# Drehung so, dass Kopf, Brust, Becken, Füße und Faust frei sind (Strahlen an gezeichneten Netzen); je Art eine eigene Nahkamera auf
# die Faust von außen-vorn (FOV 30°, 1 m). DREH=<Grad> und NAH=x,y,z,zx,zy,zz legen Drehung und Nahkamera fest (alt gegen neu: gleiche
# Kamera, gleiche Pose). Bilder <art>-<stufe>-spiel.png und -nah.png; Zeilen BILD1694 mit Bildlage der Faust und Kamera.
const KOERPER := ["head", "neck_01", "spine_03", "spine_01", "pelvis", "upperarm_l", "upperarm_r", "lowerarm_l", "lowerarm_r", "hand_l", "thigh_l", "thigh_r", "calf_l", "calf_r", "foot_l", "foot_r"]

func _vec(t: String) -> Array:
	var a := []
	for x in t.split(","): a.append(float(x))
	return a

func _lauf_alle() -> void:
	var ordner := OS.get_environment("BILDER")
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 15 * 60
	var ort := _vec(OS.get_environment("ORT")) if OS.get_environment("ORT") != "" else [17.0, 5.0]
	spiel.betrete("village", Vector2i(int(ort[0]), int(ort[1])), "UP")
	for i in 5: await process_frame
	spiel.licht.ziel = 0.0
	spiel.licht.stelle(0.0)
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	var hw = spiel.held_werte()
	hw.ausruestung.erase("OFF_HAND")
	var nah := Camera3D.new()
	nah.fov = 30.0
	root.add_child(nah)
	var liste := _waffen()
	var gier_fest: float = spiel.kamera.gieren_ziel   # Drehung gegen die Ausgangslage am Ort, nicht gegen die vorige Waffe
	var drehungen: Array = [0.0, 20.0, -20.0, 40.0, -40.0, 60.0, -60.0, 90.0, -90.0, 180.0] if OS.get_environment("DREH") == "" else [float(OS.get_environment("DREH"))]
	for i in liste.size():
		var e: Array = liste[i]
		hw.ausruestung["MAIN_HAND"] = {"uid": 9100 + i, "base": e[0], "rarity": e[2], "ilvl": e[1], "guete": 0, "rolls": [], "unique": null, "name_seed": 1}
		spiel.held_figur_neu("")
		spiel.held.richtung = Vector3.ZERO
		if spiel.leute: spiel.leute.visible = false
		if spiel.herde: spiel.herde.visible = false
		spiel.kamera.zoom = spiel.kamera.NAH
		spiel.kamera.springe()
		var gier0 := gier_fest
		var ap := Gebiet.finde(spiel.held.modell, "AnimationPlayer") as AnimationPlayer
		var sk := Gebiet.finde(spiel.held.modell, "Skeleton3D") as Skeleton3D
		var tag := "%s-%d" % [e[0], e[1]]
		var kam: Camera3D = null
		var hand := Vector3.ZERO
		var frei := false
		var dg_frei := 0.0
		var seite := "r"
		for dg in drehungen:
			spiel.kamera.gieren_ziel = gier0 + dg
			spiel.kamera.springe()
			for f in 40: await process_frame
			var bew := "Stehen"
			if OS.get_environment("BEW") == "Gehen":
				var tg: Tragen = null
				for c in sk.get_children(): if c is Tragen and c.gang != "schildarm": tg = c
				bew = ("Gehen_" + tg.gang) if tg and tg.gang != "" else "Gehen"
			ap.speed_scale = 1.0
			ap.play(bew, 0.0)
			ap.seek(ap.current_animation_length * 0.3, true)
			ap.speed_scale = 0.0
			for f in 5: await process_frame
			kam = root.get_viewport().get_camera_3d()
			hand = sk.global_transform * (sk.get_bone_global_pose(sk.find_bone("hand_r")).origin)
			for c in sk.get_children():
				if c is Tragen and c.gang != "schildarm" and c.get("faust_welt") != null:
					hand = c.get("faust_welt"); seite = String(c.get("seite"))
			var zu := []
			for b in KOERPER:
				var bi := sk.find_bone(b)
				if bi >= 0: zu.append([b, sk.global_transform * sk.get_bone_global_pose(bi).origin])
			zu.append(["Faust", hand])
			var verdeckt := ""
			for z in zu:
				var t := _treffer(kam.global_position, z[1], spiel.held)
				if not t.is_empty(): verdeckt += " %s: %s" % [z[0], t[0]]
			if verdeckt == "":
				print("SICHT1694 %s Drehung %+.0f°: Körper und Faust frei (%d Strahlen)" % [tag, dg, zu.size()])
				frei = true
				dg_frei = dg
				if OS.get_environment("ALLE_DREH") == "": break
			print("SICHT1694 %s Drehung %+.0f°: verdeckt%s" % [tag, dg, verdeckt])
		if not frei:
			print("SICHT1694 %s keine freie Drehung, kein Bild" % tag)
			continue
		await _bild("%s/%s-spiel.png" % [ordner, tag])
		var px := kam.unproject_position(hand)
		var vp := kam.get_viewport().get_visible_rect().size   # unproject in Ansichtspunkten; das Bild hat Texturpunkte
		var tx := Vector2(root.get_texture().get_size())
		px = px * tx / vp
		print("BILD1694 %s Hand im Spielbild bei %d, %d, Drehung %+.0f (Ansicht %dx%d, Bild %dx%d)" % [tag, int(px.x), int(px.y), dg_frei, int(vp.x), int(vp.y), int(tx.x), int(tx.y)])
		# Nahkamera: von außen (Becken → Faust, waagrecht) und vorn, etwas von oben; NAH= fest für alt gegen neu
		var pos: Vector3
		var ziel := hand
		if OS.get_environment("NAH") != "":
			var v := _vec(OS.get_environment("NAH"))
			pos = Vector3(v[0], v[1], v[2]); ziel = Vector3(v[3], v[4], v[5])
		else:
			var becken := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("pelvis")).origin
			var aussen := Vector3(hand.x - becken.x, 0.0, hand.z - becken.z).normalized()
			var vorn: Vector3 = (spiel.held.modell.global_basis * Vector3.BACK).normalized()
			pos = hand + (aussen + vorn * 0.8 + Vector3.UP * 0.35).normalized() * 1.0
		nah.global_position = pos
		nah.look_at(ziel, Vector3.UP)
		nah.make_current()
		for f in 2: await process_frame
		var tn := _treffer(pos, ziel, spiel.held)
		await _bild("%s/%s-nah.png" % [ordner, tag])
		print("BILD1694 %s nah Seite %s NAH=%.4f,%.4f,%.4f,%.4f,%.4f,%.4f Treffer %s" % [tag, seite, pos.x, pos.y, pos.z, ziel.x, ziel.y, ziel.z, "nein" if tn.is_empty() else str(tn)])
		kam.make_current()
	quit(0)

func _lauf() -> void:
	if OS.get_environment("ALLE") != "" or OS.get_environment("NUR_ART") != "":
		await _lauf_alle()
		return
	var ordner := OS.get_environment("BILDER")
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 15 * 60
	spiel.betrete("village", Vector2i(17, 5), "UP")
	for i in 5: await process_frame
	spiel.licht.ziel = 0.0
	spiel.licht.stelle(0.0)
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	var hw = spiel.held_werte()
	hw.ausruestung.erase("OFF_HAND")
	var nah := Camera3D.new()
	nah.fov = 20.0
	root.add_child(nah)
	var liste := _waffen()
	for i in liste.size():
		var e: Array = liste[i]
		hw.ausruestung["MAIN_HAND"] = {"uid": 9100 + i, "base": e[0], "rarity": e[2], "ilvl": e[1], "guete": 0, "rolls": [], "unique": null, "name_seed": 1}
		spiel.held_figur_neu("")
		spiel.held.richtung = Vector3.ZERO
		spiel.kamera.zoom = spiel.kamera.NAH
		spiel.kamera.springe()
		var gier0: float = spiel.kamera.gieren_ziel
		var ap := Gebiet.finde(spiel.held.modell, "AnimationPlayer") as AnimationPlayer
		var sk := Gebiet.finde(spiel.held.modell, "Skeleton3D") as Skeleton3D
		var tag := "%s-%d" % [e[0], e[1]]
		var kam := root.get_viewport().get_camera_3d()
		var hand := Vector3.ZERO
		var frei := false
		for dg in DREHUNGEN:
			spiel.kamera.gieren_ziel = gier0 + dg
			spiel.kamera.springe()
			for f in 40: await process_frame
			var bew := "Stehen"
			if OS.get_environment("BEW") == "Gehen":
				var tg: Tragen = null
				for c in sk.get_children(): if c is Tragen and c.gang != "schildarm": tg = c
				bew = ("Gehen_" + tg.gang) if tg and tg.gang != "" else "Gehen"
			ap.speed_scale = 1.0
			ap.play(bew, 0.0)
			if OS.get_environment("ALLE") != "": ap.seek(ap.current_animation_length * 0.3, true)
			else: ap.seek(0.5, true)
			ap.speed_scale = 0.0
			for f in 5: await process_frame
			kam = root.get_viewport().get_camera_3d()
			hand = sk.global_transform * (sk.get_bone_global_pose(sk.find_bone("middle_01_r")).origin)
			if OS.get_environment("ALLE") != "":   # 1694 Teil 2: Mitte der Faust, wie Tragen sie stellt (Endpose), Seite der Waffe
				for c in sk.get_children(): if c is Tragen and c.gang != "schildarm": hand = (c as Tragen).faust_welt
			var t := _treffer(kam.global_position, hand, spiel.held)
			var abst := kam.global_position.distance_to(hand) * 100.0
			if t.is_empty():
				print("SICHT1694 %s Drehung %+.0f°: Treffer nein, Kamera–Hand %.1f cm" % [tag, dg, abst])
				frei = true
				break
			print("SICHT1694 %s Drehung %+.0f°: Treffer ja (%s) bei %.1f cm von der Kamera, %.1f cm vor der Hand" % [tag, dg, t[0], t[1] * 100.0, abst - t[1] * 100.0])
		if not frei:
			print("SICHT1694 %s keine freie Drehung, kein Bild" % tag)
			continue
		await _bild("%s/%s-spiel.png" % [ordner, tag])
		# Markierung im Spielbild: Lage der Hand in Bildpunkten
		var px := kam.unproject_position(hand)
		print("BILD1694 %s Hand im Spielbild bei %d, %d" % [tag, int(px.x), int(px.y)])
		var vorn: Vector3 = spiel.held.modell.global_basis * Vector3.BACK
		var links: Vector3 = spiel.held.modell.global_basis * Vector3.RIGHT
		for blick in [["vorn", vorn], ["seite", -links]]:
			nah.global_position = hand + (blick[1] as Vector3).normalized() * 0.55 + Vector3.UP * 0.05
			nah.look_at(hand, Vector3.UP)
			nah.make_current()
			for f in 2: await process_frame
			await _bild("%s/%s-%s.png" % [ordner, tag, blick[0]])
			var pn := nah.unproject_position(hand)
			print("BILD1694 %s %s Hand bei %d, %d" % [tag, blick[0], int(pn.x), int(pn.y)])
		kam.make_current()
	quit(0)

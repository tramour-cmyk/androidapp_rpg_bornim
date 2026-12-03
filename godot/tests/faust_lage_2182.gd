extends SceneTree
# Lage und Kamera der Prüfbilder 2182 ohne Bild (Probe der Abläufe, Sicht „nichts davor“); die Bilder macht bild_faust_2182.gd, das
# von hier erbt und nur _bild füllt.
# 2182 (Chef 02.12., 07:31; Auftrag 07:51): Prüfbilder der Faust je Waffenart, Haltehand von ihrer Seite (rechte Hand von rechts, Bogen
# und Armbrust von links), Spielkamera in Handygröße und Nahkamera auf die Haltehand, nichts davor.
#   BEW=Stehen|Gehen: Welt (spiel.tscn, Dorf, ORT, DREH wie 1694-Ü96); der Held dreht sich, bis die Haltehand zur Spielkamera zeigt.
#   BEW=Hieb: Kampfort (Probe, Wachsoldat ohne Schild, Waffe ARTEN), Hieb beim Aufschlag angehalten (Bogen: Schuss vor dem Lösen).
# ARTEN=a,b,… (leer: alle aus staffel.json), je Art die erste Form. KAMERA=<json> legt die Nahkamera fest (alt gegen neu: gleiche
# Kamera); ohne KAMERA schreibt der Lauf <BILDER>/kamera-<BEW>.json. Bilder <BILDER>/<art>-<BEW>-{spiel,nah}.png, Zeilen BILD2182.
#   BILDER=/tmp/x BEW=Stehen xvfb-run -a godot --rendering-driver opengl3 --path . --resolution 540x1170 -s res://tests/bild_faust_2182.gd -- bild2182
const Probe = preload("res://kampf/probe.gd")
const KOERPER := ["head", "spine_03", "pelvis", "foot_l", "foot_r"]
var ordner := OS.get_environment("BILDER")
var bew := OS.get_environment("BEW") if OS.get_environment("BEW") != "" else "Stehen"
var kamera := {}
var fest := false

func _initialize() -> void:
	_lauf.call_deferred()

func _arten() -> Array:
	var aus := []
	var w: Dictionary = Staffel.daten().get("waffen", {})
	var nur := OS.get_environment("ARTEN").split(",", false)
	for a in w:
		if nur.is_empty() or String(a) in nur: aus.append([String(a), int(w[a][0]["ab"]), String(w[a][0]["datei"])])
	return aus

func _bild(_pfad: String) -> void:   # hier ohne Bild
	await process_frame

# erster Treffer der Strecke a→b an sichtbaren Netzen außer unter „ohne“ (wie bild_faust_1694.gd)
func _treffer(a: Vector3, b: Vector3, ohne: Node) -> String:
	var stapel: Array[Node] = [root]
	while stapel:
		var n: Node = stapel.pop_back()
		if n == ohne or n is Camera3D: continue
		stapel.append_array(n.get_children())
		if not (n is MeshInstance3D) or not (n as MeshInstance3D).is_visible_in_tree(): continue
		var mi := n as MeshInstance3D
		if mi.mesh == null: continue
		var inv := mi.global_transform.affine_inverse()
		if not mi.mesh.get_aabb().grow(0.01).intersects_segment(inv * a, inv * b): continue
		var tm := mi.mesh.generate_triangle_mesh()
		if tm and not tm.intersect_segment(inv * a, inv * b).is_empty(): return str(mi.get_path())
	return ""

# Spielbild und drei Nahblicke von der Seite der Haltehand: A quer von der Seite, B von der Seite schräg längs des Griffs (vom Daumen
# her), C von der Seite schräg von vorn auf die Finger (Handgelenk → Knöchel). [von]: zur Seite der Haltehand, [schaft]: Griffachse,
# [finger]: Handgelenk → Mittelfingerknöchel (Welt)
func _nah(nah: Camera3D, kam: Camera3D, tag: String, hand: Vector3, von: Vector3, schaft: Vector3, finger: Vector3, seite: String, ohne: Node, zusatz := "") -> void:
	var px := kam.unproject_position(hand)
	var vp := kam.get_viewport().get_visible_rect().size
	var tx := Vector2(root.size)
	px = px * tx / vp
	await _bild("%s/%s-%s-spiel.png" % [ordner, tag, bew])
	var vn := von.normalized()
	var blicke := {"A": vn, "B": (vn * 0.6 + schaft.normalized() * 0.8).normalized(), "C": (vn * 0.6 + finger.normalized() * 0.8).normalized()}
	var davor := ""
	for b in blicke:
		var pos: Vector3 = hand + (blicke[b] as Vector3) * 0.9
		var ziel := hand
		var key := "%s-%s" % [tag, b]
		if fest and kamera.has(key):
			var v: Array = kamera[key]
			pos = Vector3(v[0], v[1], v[2]); ziel = Vector3(v[3], v[4], v[5])
		else: kamera[key] = [pos.x, pos.y, pos.z, ziel.x, ziel.y, ziel.z]
		nah.global_position = pos
		nah.look_at(ziel, Vector3.UP if absf((ziel - pos).normalized().y) < 0.95 else Vector3.FORWARD)
		nah.make_current()
		for f in 2: await process_frame
		var tn := _treffer(pos, pos.lerp(ziel, 0.85), ohne)
		davor += " %s=%s" % [b, "nichts" if tn == "" else tn]
		await _bild("%s/%s-%s-nah%s.png" % [ordner, tag, bew, b])
	kam.make_current()
	print("BILD2182 %s %s seite=%s px=%d,%d tex=%dx%d davor%s%s" % [tag, bew, seite, int(px.x), int(px.y), int(tx.x), int(tx.y), davor, zusatz])

func _lauf() -> void:
	if OS.get_environment("KAMERA") != "":
		kamera = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("KAMERA"))); fest = true
	if bew == "Hieb": await _kampf()
	else: await _welt()
	if not fest:
		var f := FileAccess.open("%s/kamera-%s.json" % [ordner, bew], FileAccess.WRITE)
		f.store_string(JSON.stringify(kamera)); f.close()
	quit(0)

func _welt() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 15 * 60
	var ort := (OS.get_environment("ORT") if OS.get_environment("ORT") != "" else "20,9").split_floats(",")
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
	var gier: float = spiel.kamera.gieren_ziel + (float(OS.get_environment("DREH")) if OS.get_environment("DREH") != "" else 40.0)
	var liste := _arten()
	for i in liste.size():
		var e: Array = liste[i]
		hw.ausruestung["MAIN_HAND"] = {"uid": 9100 + i, "base": e[0], "rarity": "COMMON", "ilvl": e[1], "guete": 0, "rolls": [], "unique": null, "name_seed": 1}
		spiel.held_figur_neu("")
		spiel.held.richtung = Vector3.ZERO
		if spiel.leute: spiel.leute.visible = false
		if spiel.herde: spiel.herde.visible = false
		spiel.kamera.zoom = spiel.kamera.NAH
		spiel.kamera.gieren_ziel = gier
		spiel.kamera.springe()
		for f in 30: await process_frame
		var ap := Gebiet.finde(spiel.held.modell, "AnimationPlayer") as AnimationPlayer
		var sk := Gebiet.finde(spiel.held.modell, "Skeleton3D") as Skeleton3D
		var tg: Tragen = null
		for c in sk.get_children(): if c is Tragen and c.gang != "schildarm": tg = c
		if tg == null:
			print("BILD2182 %s %s FEHLER: keine Waffe in der Hand" % [e[0], bew]); continue
		var kam := root.get_viewport().get_camera_3d()
		# Held drehen: die Haltehand (rechts: -X der Figur, links: +X) zur Spielkamera, etwas von vorn
		var c3: Vector3 = kam.global_position - spiel.held.global_position
		var w := atan2(c3.x, c3.z) + deg_to_rad(70.0) * (1.0 if tg.seite == "r" else -1.0)
		spiel.held.rotation.y = w
		var b := ("Gehen_" + tg.gang) if bew == "Gehen" and tg.gang != "" else bew
		ap.speed_scale = 1.0
		ap.play(b, 0.0)
		for f in 30: await process_frame   # der Stab setzt seinen Fuß, die Faust rechnet einmal
		ap.seek(ap.current_animation_length * 0.3, true)
		ap.speed_scale = 0.0
		for f in 6: await process_frame
		var hand: Vector3 = tg.faust_welt
		var davor := ""
		for kn in KOERPER + ["Faust"]:
			if kn != "Faust" and sk.find_bone(kn) < 0: continue
			var z := hand if kn == "Faust" else sk.global_transform * sk.get_bone_global_pose(sk.find_bone(kn)).origin
			var t := _treffer(kam.global_position, kam.global_position.lerp(z, 0.97), spiel.held)
			if t != "": davor += " %s:%s" % [kn, t]
		var von := Vector3(c3.x, 0.0, c3.z).normalized() + Vector3.UP * 0.25
		var fi := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("middle_01_" + tg.seite)).origin - sk.global_transform * sk.get_bone_global_pose(sk.find_bone("hand_" + tg.seite)).origin
		await _nah(nah, kam, e[0], hand, von, tg.schaft_welt, fi, tg.seite, spiel.held, " form=%s stufe=%d spiel_davor=%s" % [e[2], e[1], "nichts" if davor == "" else davor])

func _kampf() -> void:
	var nah := Camera3D.new()
	nah.fov = 30.0
	root.add_child(nah)
	var p = Probe.new()
	p.hero_cls = "FIGHTER"; p.merc_cls = "CLERIC"; p.foe = "WOLVES"; p.ohne_soeldner = true
	root.add_child(p)
	await process_frame
	p.tables = p.tables.duplicate(true)
	var blatt: Dictionary = p.tables.probe["FIGHTER"].hero.hero
	blatt["second"] = null; blatt["schild"] = ""
	p._start(7)
	for i in 4: await process_frame
	var kf = p.fight
	var n := 0
	while (kf.verhuellt or kf.busy) and n < 30 * 40:
		await process_frame
		n += 1
	print("STAND2182 Kampf steht nach %d Bildern" % n)
	kf.set_process(false)   # kein Zug der Gegner während der Bilder
	for i in 20: await process_frame
	var fig = kf.figures["hero"]
	var sk := Gebiet.finde(fig.model, "Skeleton3D") as Skeleton3D
	for e in _arten():
		await _waffe_wechsel(fig, sk, e[0])
		var s := "l" if fig._waffenhand() == "L" else "r"
		var was := "Hieb"
		# Fernwaffe: der Held schießt mit „Ausholen“ (figur.gd strike: schuss.gd hat nur der Späher), Mitte der Bewegung
		if fig.fighter.ranged() and fig.anim.has_animation("Ausholen"):
			was = "Ausholen"
			fig.anim.play("Ausholen", 0.0)
			fig.anim.seek(0.3, true)
		else:
			fig.anim.play("Hieb", 0.0)
			fig.anim.seek(fig.HELD_AUFSCHLAG, true)
		Engine.time_scale = 0.0
		for i in 6: await process_frame
		var hand := sk.global_transform * ((sk.get_bone_global_pose(sk.find_bone("index_01_" + s)).origin + sk.get_bone_global_pose(sk.find_bone("pinky_01_" + s)).origin) * 0.5)
		var becken := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("pelvis")).origin
		var aussen := Vector3(hand.x - becken.x, 0.0, hand.z - becken.z)
		var rechts: Vector3 = fig.model.global_basis * (Vector3.LEFT if s == "r" else Vector3.RIGHT)   # +X der Figur ist links
		var von := (Vector3(rechts.x, 0.0, rechts.z).normalized() + aussen.normalized() * 0.3 + Vector3.UP * 0.2)
		var traegt := ""
		var schaft := Vector3.UP
		for at in sk.find_children("*", "BoneAttachment3D", true, false):
			if not at.has_meta("was") or at.is_queued_for_deletion(): continue
			traegt += String(at.get_meta("was")) + " "
			if String(at.get_meta("was")) == e[0] and at.get_child_count() > 0: schaft = (at.get_child(0) as Node3D).global_basis.y.normalized()
		var fi := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("middle_01_" + s)).origin - sk.global_transform * sk.get_bone_global_pose(sk.find_bone("hand_" + s)).origin
		await _nah(nah, kf.cam, e[0], hand, von, schaft, fi, s, fig, " bewegung=%s waffe_im_kampf=%s" % [was, traegt.strip_edges() if traegt != "" else "KEINE"])
		Engine.time_scale = 1.0
		for i in 3: await process_frame

# Waffe der Kampffigur wechseln wie figur.gd waffe_ziehen (ein Kampfaufbau für alle Arten: der Aufbau kostet am Rechner Minuten)
func _waffe_wechsel(fig, sk: Skeleton3D, art: String) -> void:
	var d: Dictionary = BrsHeld.daten()["grundformen"][art]
	fig.fighter.hero["main"] = {"id": art, "de": String(d.get("de", "")), "en": String(d.get("en", "")), "ranged": bool(d.get("fern", false)),
		"reach": bool(d.get("reichweite", false)), "two": bool(d.get("zweihaendig", false)), "type": String(d.get("schadensart", "BLUDGEONING"))}
	for at in sk.find_children("*", "BoneAttachment3D", true, false):
		if at.has_meta("was") and String(at.get_meta("was")) != "waffe-im-modell":
			at.get_parent().remove_child(at)
			at.queue_free()
	fig.hieb_bahn.clear()
	fig._arm_kauf(true)
	for i in 8: await process_frame

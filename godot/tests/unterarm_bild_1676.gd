extends SceneTree
# 1676: Prüfbild rechter Unterarm unter dem Umhang in der Spielkamera der Welt (Handy 540x1170, Spielshader, Tusche, Schatten wie im
# Spiel), je Aufruf ein Bild, Wachsoldat (M/W) mit Umhang:
#   schank: im Schankraum (inn), Ausrüstung der Tracht (innen ohne Waffe, Schild bleibt; wie t299.4), Gehen, rechte Seite zur Kamera
#   axt:    im Dorf, Zweihänder ohne Nebenhand (wie umhang_1570 Welt, Bild 1621), Gehen_axt, rechte Seite zur Kamera
#   hinten: im Dorf, Ausrüstung der Tracht ohne Waffen, Gehen, Rücken zur Kamera (Breite des Umhangs)
# Die Bewegung steht im Bild --bild von 6 (wie unterarm_1676; Bild 3: dort lag der rechte Unterarm an main am meisten unter dem Umhang).
# Ausgabe: WELT1676 (Fall, Bewegung, Netz des Umhangs, Karte), STELLE1676 <fall> x y (rechter Unterarm, Bildpunkt); Markieren und
# Zusammensetzen macht der Aufrufer (tools/pruef348/unterarm_1676_lauf.sh).
# Aufruf: PROBE=1676 xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 540x1170 --fixed-fps 30
#   -s res://tests/unterarm_bild_1676.gd -- --fall=schank|axt|hinten --g=m|w --bild=3 --aus=<datei.png>
var fall := "schank"
var aus := ""
var g := "m"
var bild_nr := 3

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--fall="): fall = a.substr(7)
		if a.begins_with("--aus="): aus = a.substr(6)
		if a.begins_with("--g="): g = a.substr(4)
		if a.begins_with("--bild="): bild_nr = int(a.substr(7))
	_welt.call_deferred()

func _bilder(n: int) -> void:
	for i in n: await process_frame

func _knochen(sk: Skeleton3D, n: String) -> Vector3:
	return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(n)).origin

func _welt() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	await _bilder(5)
	spiel.zustand.minuten = 12 * 60
	spiel.licht.ziel = 0.0
	spiel.licht.stelle(0.0)
	var w := BrsHeld.fuer_spiel("Test", "Mensch", "Wachsoldat")
	spiel.werte = w
	spiel.zustand.aussehen = HeldFigur.vorgabe("Wachsoldat", g)
	w.ausruestung["CLOAK"] = {"base": "cloak"}
	if fall == "axt":
		w.ausruestung["MAIN_HAND"] = {"base": "greatsword"}
		w.ausruestung.erase("OFF_HAND")
	elif fall == "hinten":
		w.ausruestung.erase("MAIN_HAND")
		w.ausruestung.erase("OFF_HAND")
	if fall == "schank":
		spiel.betrete("inn", Vector2i(5, 4), "DOWN")
		await _bilder(10)
	spiel.held_figur_neu("")
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	if spiel.herde:
		spiel.herde.aus = true
		spiel.herde.process_mode = Node.PROCESS_MODE_DISABLED
	var h = spiel.held
	# freier Platz ohne Hausdach (19,15, wie umhang_bild_1570 nach dem Fehler vom 29.11.)
	if fall != "schank":
		h.setze(Vector2i(19, 15), "DOWN")
	spiel.kamera.nah = true
	spiel.kamera.zoom = spiel.kamera.NAH
	spiel.kamera.springe()
	await _bilder(20)
	var cam := root.get_camera_3d()
	var f := -cam.global_transform.basis.z
	f.y = 0.0
	f = f.normalized()
	# Rücken: Blick wie die Kamera; Seite: rechte Seite (Figur -X) zur Kamera
	var d: Vector3 = f if fall == "hinten" else Vector3(-f.z, 0.0, f.x)
	h.rotation.y = atan2(d.x, d.z)
	spiel.kamera.springe()
	await _bilder(30)
	var ap := Gebiet.finde(h, "AnimationPlayer") as AnimationPlayer
	var bew := "Gehen_axt" if fall == "axt" else "Gehen"
	if ap == null or not ap.has_animation(bew):
		print("FEHLER1676 Bewegung %s fehlt" % bew)
		quit(1)
		return
	h.process_mode = Node.PROCESS_MODE_DISABLED
	ap.play(bew, 0.0)
	ap.seek(ap.get_animation(bew).length * float(bild_nr) / 6.0, true)
	ap.pause()
	await _bilder(3)
	var sk := Gebiet.finde(h, "Skeleton3D") as Skeleton3D
	var netze := []
	for me in sk.find_children("*", "MeshInstance3D", true, false):
		if (me as MeshInstance3D).is_visible_in_tree() and String(me.name).begins_with("Kleid_CLOAK"): netze.append(String(me.name))
	print("WELT1676 Wachsoldat %s %s Bewegung %s Bild %d/6 (%.3f s), Umhang %s, Waffe %s, Schild %s, Karte %s" % [g, fall, ap.current_animation, bild_nr,
		ap.current_animation_position, netze, w.ausruestung.get("MAIN_HAND", {}).get("base", "-"), w.ausruestung.get("OFF_HAND", {}).get("base", "-"), spiel.karte.id])
	var stelle := cam.unproject_position((_knochen(sk, "lowerarm_r") + _knochen(sk, "hand_r")) * 0.5)
	await RenderingServer.frame_post_draw
	var bild := root.get_texture().get_image()
	bild.save_png(aus)
	stelle *= Vector2(bild.get_size()) / root.get_visible_rect().size
	print("STELLE1676 %s %d %d" % [fall, int(stelle.x), int(stelle.y)])
	print("BILD ", aus)
	quit(0)

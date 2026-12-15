extends SceneTree
# Heinrich (14.12., Umhangfilm; aus passform_bild.gd): Einzelbilder für einen Film, --teile=Gehen:60,Rennen:90,Hieb:60 (Bewegung:Drehung),
# --je=38 Bilder je Teil, 15 Bilder je Sekunde; Kampfbewegungen wie kampf/figur.gd aus kampf-bewegungen.bin. Kein Test.
# Berta (12.12., Ursachenanalyse): Belegbilder zum Messwerkzeug passform_mess.gd, der Held im Dorf wie im Spiel (nah), in einer festen
# Bewegung und Zeit, von vorn (0), von der Seite (90) oder von hinten (180). Kein Test.
# Aufruf im Ordner godot, mit Kaufmodellen:
#   xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/passform_bild.gd --
#     --aus=<ordner> --name=<datei> --volk=DWARF --herkunft=Wanderer --stuecke=hood,chain_mail,cloak,shield --statur=normal
#     --bew=Stehen --zeit=0.4 --dreh=180 [--g=w] [--eigen=1 --weit=2.4 --blick=0.9]
func _arg(n: String, vor: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--" + n + "="): return a.substr(n.length() + 3)
	return vor

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	if not HauptmenueHelden.da():
		print("PASSBILD ohne Kaufmodelle"); quit(0); return
	var aus := _arg("aus", "/tmp")
	Beute.plaetze_aus_probe = [] if _arg("umhang", "1") == "1" else null   # Belegbild mit dem ruhenden Umhang; --umhang=0 zeigt den Spielstand
	DirAccess.make_dir_recursive_absolute(aus)
	var volk := _arg("volk", "HUMAN")
	var herkunft := _arg("herkunft", "Wanderer")
	Hauptmenue.vorspann_gezeigt = true
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 12 * 60
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	var hw := BrsHeld.fuer_spiel("Test", String(HeldFigur.VOLK_MODELL.find_key(volk)), herkunft)
	var ausr: Dictionary = hw.ausruestung.duplicate()
	var platz := {"hood": "HEAD", "chain_mail": "CHEST", "cloak": "CLOAK", "shield": "OFF_HAND"}
	for s in _arg("stuecke", "").split(",", false):   # „CHEST:robe“ legt das Stück an den genannten Platz
		if s.contains(":"): ausr[s.get_slice(":", 0)] = {"base": s.get_slice(":", 1)}
		else: ausr[String(platz.get(s, "MAIN_HAND"))] = {"base": s}
	var a := HeldFigur.vorgabe(herkunft, _arg("g", "m"), volk)   # Emil 13.12.: --g=w für die Frau
	a["statur"] = _arg("statur", "normal")
	spiel.held.neu_figur({"herkunft": herkunft, "volk": volk, "aussehen": a, "ausruestung": ausr})
	for i in 5: await process_frame
	spiel.held.global_position += Vector3(-1.0, 0.0, 2.0)
	spiel.held.rotation.y = deg_to_rad(float(_arg("dreh", "180")))
	spiel.held.set_process(false)
	spiel.held.set_physics_process(false)
	var ap := Gebiet.finde(spiel.held, "AnimationPlayer") as AnimationPlayer
	var sk := Gebiet.finde(spiel.held, "Skeleton3D") as Skeleton3D
	if FileAccess.file_exists("res://daten/kampf-bewegungen.bin"):
		var sc := Gebiet.lade_glb("res://daten/kampf-bewegungen.bin")
		var ap0 := Gebiet.finde(sc, "AnimationPlayer") as AnimationPlayer
		var f := sk.get_bone_rest(sk.find_bone("pelvis")).origin.length() / HeldFigur.bew_becken
		var pfad := str(HeldFigur._pfad(Gebiet.finde(spiel.held, "AnimationPlayer").get_parent(), sk))
		var lib := ap.get_animation_library("")
		for n in ap0.get_animation_list():
			var an := ap0.get_animation(n).duplicate(true) as Animation
			for t in range(an.get_track_count() - 1, -1, -1):
				var bn := String(an.track_get_path(t)).get_slice(":", 1)
				an.track_set_path(t, NodePath("%s:%s" % [pfad, bn]))
				var ty := an.track_get_type(t)
				if ty == Animation.TYPE_SCALE_3D or (ty == Animation.TYPE_POSITION_3D and bn not in ["pelvis", "root"]) or sk.find_bone(bn) < 0: an.remove_track(t)
				elif ty == Animation.TYPE_POSITION_3D:
					for i in an.track_get_key_count(t): an.track_set_key_value(t, i, an.track_get_key_value(t, i) * f)
			if not lib.has_animation(n): lib.add_animation(n, an)
		sc.free()
	print("FILMBEW ", ap.get_animation_list())
	ap.speed_scale = 0.0
	var k: Kamera = spiel.kamera
	k.nah = true
	k.zoom = Kamera.NAH
	k.gieren_ziel = 0.0
	k.springe()
	if _arg("eigen", "0") == "1":   # eigene Kamera auf Augenhöhe, 2,4 m vor der Figur (Beleg, nicht Spielbild)
		var c := Camera3D.new()
		c.fov = 38.0
		root.add_child(c)
		var z: Vector3 = spiel.held.global_position + Vector3(0.0, float(_arg("blick", "0.9")), 0.0)
		c.global_position = z + Vector3(0.0, 0.25, float(_arg("weit", "2.4")))
		c.look_at(z)
		c.make_current()
	var nr := 0
	var je := int(_arg("je", "38"))
	for teil in _arg("teile", "Gehen:60").split(","):
		var bew := teil.get_slice(":", 0)
		if not ap.has_animation(bew):
			print("FILM fehlt ", bew); continue
		spiel.held.rotation.y = deg_to_rad(float(teil.get_slice(":", 1)))
		var lang := ap.get_animation(bew).length
		for b in je:
			ap.play(bew, 0.0)
			ap.seek(fmod(float(b) / float(_arg("fps", "15")), lang), true)
			for i in 2: await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("%s/%04d.png" % [aus, nr])
			nr += 1
	print("FILM ", nr, " Bilder")
	quit(0)

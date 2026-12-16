extends SceneTree
# Aachen 15.12. (Chef 17:16 „86 und 87 ja“): Bild des Helden mit Kaufkleidung je Seltenheit (heldfigur.gd teil_fassung), Abwandlung von
# passform_bild.gd. Stueck als PLATZ:base[:SELTENHEIT]; Schrankteil ohne Gegenstand (Adel, Magier) als PLATZ:@TEIL[:SELTENHEIT]
# (nur fuer das Bild als Probestueck im Katalog). Kein Test.
# Aufruf im Ordner godot, mit Kaufmodellen:
#   xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/passform_bild.gd --
#     --aus=<ordner> --name=<datei> --volk=DWARF --herkunft=Wanderer --stuecke=CHEST:forager_shirt:RARE,LEGS:@NOBLE_LEGS --statur=normal
#     --bew=Stehen --zeit=0.4 --dreh=180 [--g=w] [--eigen=1 --weit=2.4 --blick=0.9]
func _arg(n: String, vor: String) -> String:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--" + n + "="): return a.substr(n.length() + 3)
	return vor

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	if not HauptmenueHelden.da():
		print("KLEIDBILD ohne Kaufmodelle"); quit(0); return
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
	for s in _arg("stuecke", "").split(",", false):
		var t := s.split(":")
		var b := t[1]
		if b.begins_with("@"):
			Katalog.lade()
			b = "probe_" + b.substr(1).to_lower()
			Katalog.alle[b] = {"id": b, "teil": [t[1].substr(1)]}
		ausr[t[0]] = {"base": b, "rarity": t[2] if t.size() > 2 else "COMMON"}
	var a := HeldFigur.vorgabe(herkunft, _arg("g", "m"), volk)   # Emil 13.12.: --g=w für die Frau
	a["statur"] = _arg("statur", "normal")
	spiel.held.neu_figur({"herkunft": herkunft, "volk": volk, "aussehen": a, "ausruestung": ausr})
	for i in 5: await process_frame
	spiel.held.global_position += Vector3(-1.0, 0.0, 2.0)
	spiel.held.rotation.y = deg_to_rad(float(_arg("dreh", "180")))
	spiel.held.set_process(false)
	spiel.held.set_physics_process(false)
	var ap := Gebiet.finde(spiel.held, "AnimationPlayer") as AnimationPlayer
	if ap:
		ap.speed_scale = 0.0
		ap.play(_arg("bew", "Stehen"), 0.0)
		ap.seek(float(_arg("zeit", "0.4")), true)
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
	for i in 10: await process_frame
	await RenderingServer.frame_post_draw
	var p := "%s/%s.png" % [aus, _arg("name", "bild")]
	root.get_texture().get_image().save_png(p)
	print("KLEIDBILD ", p)
	quit(0)

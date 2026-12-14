extends SceneTree
# Leuchtfunke im Kampf (Chef 14.12., 10:28): Standbild Kampfort, mit FUNKE=1 schwebt der Funke über dem Helden und leuchtet nach dem
# Grad der Dunkelheit (TAGESZEIT=nacht). Kampfkamera und Oberfläche wie im Spiel. Mit Bild: BILD=<pfad.png> (dazu -held.png, Ausschnitt).
# Aufruf: FUNKE=1 TAGESZEIT=nacht godot --path godot --resolution 540x1170 -s res://tests/bild_funke_kampf.gd

const Probe = preload("res://kampf/probe.gd")
const Signatur = preload("res://kampf/signatur.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var film := DisplayServer.get_name() != "headless"
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 4:
		await process_frame
	var kf = p.fight
	if film and not Signatur.wache(kf, self, "Funke im Kampf"):
		quit(1)
		return
	var n := 0
	while (kf.verhuellt or kf.busy) and n < 30 * 40:
		await process_frame
		n += 1
	for i in 30:
		await process_frame
	if kf.ui != null and kf.ui.tip_offen: kf.ui.tip_schliessen()     # Erklärfenster der Kerben verdeckt sonst den Kampfort
	for i in 3:
		await process_frame
	var fig = kf.figures["hero"]
	var f = fig.funke
	print("BILDFUNKE Funke: %s, Licht %s, Stärke %.2f, Tageszeit %s, Kaufheld %s" % [f != null, f != null and f.licht.visible,
		f.licht.light_energy if f != null else 0.0, kf.tageszeit, fig.kauf])
	if film and OS.get_environment("BILD") != "":
		var img: Image = root.get_texture().get_image()
		img.save_png(OS.get_environment("BILD"))
		var sp: Vector2 = kf.cam.unproject_position(fig.global_position + Vector3.UP * 1.1) * (Vector2(img.get_size()) / root.get_visible_rect().size)
		var r := Rect2i(Vector2i(sp) - Vector2i(110, 170), Vector2i(220, 300)).intersection(Rect2i(Vector2i.ZERO, img.get_size()))
		var aus := img.get_region(r)
		aus.resize(r.size.x * 3, r.size.y * 3, Image.INTERPOLATE_LANCZOS)
		aus.save_png(OS.get_environment("BILD").replace(".png", "-held.png"))
	quit(0 if (f != null) == (OS.get_environment("FUNKE") != "") else 1)

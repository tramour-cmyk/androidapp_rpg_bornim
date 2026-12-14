extends SceneTree
# Samuel 14.12. (Chef 19:30: „Unter Kotlin hatten wir eine Trinkbewegung von allen Tränken“): kurzer Film am Rechner, kein Lauftest.
#   -- welt: Dorf, Spielkamera; der Held trinkt einen Heiltrank aus dem Menü (Menue benutzen, Schließen -> held.gd trinke)
#   -- welt nacht: dasselbe um 22 Uhr mit der Fackel in der linken Hand
#   -- welt [nacht] nah: Nahaufnahme frontal, Kopf bis Brust, halbe Geschwindigkeit (Chef 14.12., 20:26)
#   -- kampf: Kampfort Wald; der Held trinkt einen Heiltrank aus der Tasche (figur.gd trinke, linke Hand)
# Aufruf im Ordner godot:
#   xvfb-run -a godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 --fixed-fps 30 \
#     --write-movie <x.avi> -s res://tests/film_trinken.gd -- welt|kampf

const Aufruf = preload("res://kampf/aufruf.gd")

func _initialize() -> void:
	_lauf.call_deferred()

func warte(s: float) -> void:
	for i in int(s * 30.0):
		await process_frame

func _lauf() -> void:
	if "kampf" in OS.get_cmdline_user_args():
		await _kampf()
	else:
		await _welt()
	quit(0)

func _welt() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	var nacht := "nacht" in OS.get_cmdline_user_args()
	spiel.zustand.minuten = (22 if nacht else 17) * 60
	if nacht:
		spiel.held_werte().ausruestung["OFF_HAND"] = Beute.fackel(9991)
	spiel.betrete("village", Vector2i(17, 7), "DOWN")
	for i in 5: await process_frame
	for n in ["mess", "oben", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	if nacht:
		spiel.held_figur_neu("")
		spiel.fackel_neu()
		spiel.licht.ziel = 0.95
		spiel.licht.stelle(0.95)
	spiel.kamera.springe()
	await warte(2.0)
	var hw = spiel.held_werte()
	hw.leben = maxi(1, hw.max_leben() / 2)
	spiel.zustand.dazu("potion", 1)
	spiel.oeffne_menue("tasche")
	await warte(1.0)
	var m := _finde_menue(root)
	print("FILMTRINKEN Menue %s" % (m != null))
	if m == null: return
	m.benutze_mit_klang("potion", "POTION")
	print("FILMTRINKEN getrunken %s" % m.getrunken)
	await warte(1.0)
	m.zu.emit()
	if "nah" in OS.get_cmdline_user_args():
		for n in ["leiste"]:
			var k = spiel.ui.get(n)
			if k: k.visible = false
		var h = spiel.held
		var cam := Camera3D.new()
		h.add_child(cam)
		cam.fov = 35.0
		var hr: float = spiel.held.rotation.y
		var hp: Vector3 = spiel.held.global_position
		var vorn := Vector3(sin(hr), 0.0, cos(hr))
		var brust: Vector3 = hp + Vector3.UP * 1.45
		cam.global_position = brust + vorn * 1.6 + Vector3.UP * 0.1
		cam.look_at(brust, Vector3.UP)
		cam.current = true
		Engine.time_scale = 0.5
	print("FILMTRINKEN trinkt %s" % (spiel.held.trinken_bis > 0.0))
	await warte(8.0 if "nah" in OS.get_cmdline_user_args() else 4.0)

func _finde_menue(n: Node) -> Node:
	if n is Menue: return n
	for c in n.get_children():
		var f := _finde_menue(c)
		if f: return f
	return null

func _kampf() -> void:
	var a = Aufruf.new()
	root.add_child(a)
	var tab: Dictionary = Tabellen.lade()
	if not a.starte("WOLVES", BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat"), tab.probe.CLERIC.merc.hero, "wald", "tag", 2, 6,
			int(tab.probe.CLERIC.merc.hp), 7, Callable(), {"eroeffnung": "HERO_FIRST", "tasche": {"potion": 2}}):
		print("FILMTRINKEN Kampf nicht gestartet")
		return
	var k = a.kampf
	var n := 0
	while (k.verhuellt or k.busy or k.playing) and n < 30 * 30:
		await process_frame
		n += 1
	k.flaggen[preload("res://kampf/kampf_ui.gd").HINWEIS_KERBEN] = true
	await warte(1.0)
	if k.ui != null and k.ui.tip_offen: k.ui.tip_schliessen()
	await warte(1.0)
	k.mars.by_id("hero").hp = 10     # verwundet, damit der Trank heilt
	print("FILMTRINKEN am Zug %s" % k.mars.current().id)
	k.order(["drink", "potion", "hero"])
	await warte(5.0)
	print("FILMTRINKEN Flasche %s" % (k.figures["hero"].trinkhaende != null))

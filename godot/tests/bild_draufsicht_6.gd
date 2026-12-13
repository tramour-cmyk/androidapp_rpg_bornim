# (6) Raum und Flucht Schritt 4, Standbilder zur Vorlage (kein Test): Probekampf am Kampfort PLATZ (Standard felsen), der Held am Zug.
# Vier Bilder nach NACH (Ordner): 1 normale Sicht mit Vorschau auf einen Platz (Geisterfigur, Weg, Kosten), 2 dieselbe Vorschau in der
# Draufsicht, 3 Draufsicht: vom Geisterplatz ein Gegner angetippt (hingehen und zuschlagen), 4 normale Sicht: Vorschau der Flucht.
# HIN="x,y" (Meter der Ebene) setzt den Geisterplatz. Aufruf im Ordner godot (Renderer wie am Handy):
#   NACH=/tmp/d6 xvfb-run -a ~/godot/godot --path . --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 \
#     -s res://tests/bild_draufsicht_6.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Kerbbild = preload("res://kampf/kerbbild.gd")


func _initialize() -> void:
	_lauf.call_deferred()


func _warte(n: int) -> void:
	for i in n:
		await process_frame


func _bild(name: String) -> void:
	await RenderingServer.frame_post_draw
	var nach := OS.get_environment("NACH") if OS.get_environment("NACH") != "" else "/tmp/d6"
	DirAccess.make_dir_recursive_absolute(nach)
	root.get_texture().get_image().save_png(nach.path_join(name))
	print("BILD6 %s" % nach.path_join(name))


func _lauf() -> void:
	root.size = Vector2i(540, 1170)
	Kerbbild.zeige_entwurf = true
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.ohne_soeldner = OS.get_environment("SOELDNER") == ""
	p.foe = OS.get_environment("GEGNER") if OS.get_environment("GEGNER") != "" else "WOLVES"
	if OS.get_environment("PLATZ") == "":
		OS.set_environment("PLATZ", "felsen")
	root.add_child(p)
	await process_frame
	p._start(7)
	await _warte(4)
	var kf: Variant = p.fight
	if kf == null:
		print("BILD6 FEHLER: kein Kampf")
		quit(1)
		return
	while kf.verhuellt:
		await process_frame
	var kb: Variant = kf.ui.kerbe
	var f: Variant = null
	for i in 30 * 60:
		await process_frame
		f = kb.waehlender() if kb != null else null
		if f != null:
			break
	if f == null:
		print("BILD6 FEHLER: der Held kommt nicht an die Wahl")
		quit(1)
		return
	await _warte(30)
	kf.ui.tip_schliessen()     # die Erklärung des ersten Kampfs (Kampf lesbar) liegt sonst über der Szene
	var m: Variant = kf.mars
	var e: Variant = m._ebene()
	for x: Variant in e.figuren:
		print("BILD6 steht %s %s" % [x.id, x.p])
	var hin := Vector2(0.1, -2.6)     # hinter dem Felsblock (Wald, Felsen), von den Wölfen aus
	if OS.get_environment("HIN") != "":
		var xy := OS.get_environment("HIN").split_floats(",")
		hin = Vector2(xy[0], xy[1])
	var pp: Dictionary = kb.plan(f, "", Kerbbild.Kerbe.WARTEN)
	pp["hin"] = hin
	kb.vs.setzen(f, pp, "platz")
	print("BILD6 Platz %s: %s" % [hin, kb.vs.r])
	await _warte(20)
	await _bild("1-sicht-platz.png")
	kb.vs.karte = true
	kf.ui.refresh()
	await _warte(20)
	await _bild("2-draufsicht-platz.png")
	var ziele: Array = kb.vs.r.get("ziele", [])
	var g_id := String(ziele[0]) if not ziele.is_empty() else ""
	if g_id == "":
		for g: Variant in m.gk.gegner():
			if g.standing():
				g_id = g.id
				break
	var pg: Dictionary = kb.plan(f, g_id)
	if not ziele.is_empty():
		pg["hin"] = hin
	kb.vs.setzen(f, pg, g_id)
	print("BILD6 Gegner %s: %s" % [g_id, kb.vs.r])
	await _warte(20)
	await _bild("3-draufsicht-gegner.png")
	kb.vs.karte = false
	kb.vs.setzen(f, {"tun": Kerbbild.Kerbe.FLIEHEN}, "flucht")
	print("BILD6 Flucht: %s" % kb.vs.r)
	await _warte(20)
	await _bild("4-sicht-flucht.png")
	quit(0)

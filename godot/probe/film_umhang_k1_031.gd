extends SceneTree
# K1-031 (Chef 31.12.: „Ja, bau die vier Umhänge jetzt ein“): die Schnitte des Rücken-Umhangs (daten/umhang.json „schnitte“) im Spiel.
# Film (Vorgabe): Dorf am Tag, Spielkamera und Spiellicht, Hochformat; je Schnitt geht der Held seitlich, rennt von der Kamera weg und
#   schleicht, der Name (Arbeitstitel aus docs/gemini/UMHANG-UND-AUSRUESTUNG.md) steht unten. NUR=<schnitt>, VOLK, G, HERKUNFT, SCHILD=1 (Rückenschild), BOGEN=1 (Köcher auf dem Rücken), OHNE=1 (ohne Umhang, Vergleich).
#   BILDER=<ordner>: alle 6 Bilder ein Einzelbild.
#   godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 --fixed-fps 30 --write-movie x.avi -s res://probe/film_umhang_k1_031.gd -- --umhang
# Tafel (TAFEL=<datei.png>): heutiger Umhang und alle Schnitte von hinten an Mensch, Zwerg und Hügelvolk; HERKUNFT, G, WINKEL (Grad,
#   Vorgabe 180: von hinten), BEW (Bewegung, z. B. Stehen_Schleichen), SCHILD=1. Nur mit Fenster und Kaufdaten.
const NAMEN := {"": "Umhang (heute)", "reise": "Reise-Cape", "soeldner": "Söldner-Umhang", "dieb": "Späher-Cape", "asche": "Aschenpriester-Mantel"}
## Im Dorf beendet das Spiel das Schleichen sofort (kein Gegner, spiel.gd _schleichen_takt); für den Film hält er den Helden geduckt.
## Läuft als erstes Kind nach spiel.gd und vor dem Helden
class Halter extends Node:
	var held: Node
	var an := false
	func _process(_d: float) -> void:
		if an: held.schleicht = true

const TAFEL_VOELKER := [["HUMAN", "Mensch"], ["DWARF", "Zwerg"], ["HALFLING", "Hügelvolk"]]

func _initialize() -> void:
	(_tafel if OS.get_environment("TAFEL") != "" else _film).call_deferred()

func _env(n: String, sonst: String) -> String: return OS.get_environment(n) if OS.get_environment(n) != "" else sonst

func _schrift(gross: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", gross)
	l.add_theme_color_override("font_color", Color(0.96, 0.93, 0.85))
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 8)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func _ausruestung(volk: String, hk: String) -> Dictionary:
	var a: Dictionary = BrsHeld.fuer_spiel("Test", String(HeldFigur.VOLK_MODELL.find_key(volk)), hk).ausruestung.duplicate()
	a["CLOAK"] = {"uid": 9001, "base": "cloak", "rarity": "COMMON", "ilvl": 1, "rolls": []}
	a.erase("MAIN_HAND"); a.erase("OFF_HAND")
	if OS.get_environment("OHNE") != "": a.erase("CLOAK")
	if OS.get_environment("BOGEN") != "": a["MAIN_HAND"] = {"uid": 9002, "base": "longbow", "rarity": "COMMON", "ilvl": 1, "rolls": []}
	if OS.get_environment("SCHILD") != "": a["OFF_HAND"] = {"uid": 9003, "base": "round_shield", "rarity": "COMMON", "ilvl": 1, "rolls": []}
	return a

# ------------------------------------------------------------------------------------------------------------------ Tafel
func _tafel() -> void:
	Beute.plaetze_aus_probe = []
	var hk := _env("HERKUNFT", "Wachsoldat")
	var zelle := Vector2i(300, 470)
	var gr := Vector2i(zelle.x * NAMEN.size(), zelle.y * TAFEL_VOELKER.size() + 60)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var v := SubViewport.new()
	v.size = gr
	v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(v)
	var bg := ColorRect.new()
	bg.color = Color(0.36, 0.38, 0.40)
	bg.size = gr
	v.add_child(bg)
	var x := 0
	for s: String in NAMEN:
		var kopf := _schrift(24)
		kopf.text = NAMEN[s]
		kopf.position = Vector2(x * zelle.x, 14); kopf.size = Vector2(zelle.x, 40)
		v.add_child(kopf)
		for y in TAFEL_VOELKER.size():
			var volk: String = TAFEL_VOELKER[y][0]
			Umhang.schnitt_probe = s
			var d := Drehteller.new({"herkunft": hk, "volk": volk, "aussehen": {"geschlecht": _env("G", "m")}, "ausruestung": _ausruestung(volk, hk)}, 1.6, false)
			d.position = Vector2(x * zelle.x, 60 + y * zelle.y)
			v.add_child(d)
			d.custom_minimum_size = Vector2.ZERO
			d.size = zelle
			if d.teller: d.teller.rotation.y = deg_to_rad(float(_env("WINKEL", "180")))
			var ap := Gebiet.finde(d.teller, "AnimationPlayer") as AnimationPlayer if d.teller and _env("BEW", "") != "" else null
			if ap and ap.has_animation(_env("BEW", "")): ap.play(_env("BEW", ""))
			if x == 0:
				var l := _schrift(20)
				l.text = TAFEL_VOELKER[y][1]
				l.position = Vector2(8, 60 + y * zelle.y)
				v.add_child(l)
		x += 1
	Umhang.schnitt_probe = ""
	for k in 90: await process_frame
	await RenderingServer.frame_post_draw
	v.get_texture().get_image().save_png(OS.get_environment("TAFEL"))
	print("TAFEL ", OS.get_environment("TAFEL"))
	quit(0)

# ------------------------------------------------------------------------------------------------------------------- Film
var spiel
var b0 := 0

func _gehe(richtung: Vector3, rennen: bool, s: float) -> void:
	spiel.laufen_will = rennen
	for n in int(s * 30.0):
		spiel.held.richtung = richtung
		spiel.zustand.ausdauer = 1.0; spiel.zustand.atemlos = false
		await _bild()
	spiel.held.richtung = Vector3.ZERO
	spiel.laufen_will = false

func _bild() -> void:
	await process_frame
	var n := Engine.get_process_frames() - b0
	if OS.get_environment("BILDER") != "" and n % 6 == 0:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s_%04d.png" % [OS.get_environment("BILDER"), Umhang.schnitt_probe, n])

func _film() -> void:
	var volk := _env("VOLK", "HUMAN"); var g := _env("G", "m"); var hk := _env("HERKUNFT", "Wachsoldat")
	Beute.plaetze_aus_probe = []
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 12 * 60
	var start := Vector2i(20, 23)
	spiel.betrete("village", start, "LEFT")
	var b := BrsHeld.neu(String(HeldFigur.VOLK_MODELL.find_key(volk)), hk)
	b.ausstatten()
	b.ausruestung = _ausruestung(volk, hk)
	b.name = spiel.zustand.name
	b.leben = b.max_leben(); b.mana = b.max_mana()
	spiel.werte = b
	spiel.zustand.aussehen = HeldFigur.vorgabe(hk, g, volk)
	var ebene := CanvasLayer.new()
	ebene.layer = 60
	root.add_child(ebene)
	var schwarz := ColorRect.new()
	schwarz.color = Color.BLACK
	schwarz.set_anchors_preset(Control.PRESET_FULL_RECT)
	ebene.add_child(schwarz)
	var titel := _schrift(64)
	titel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	titel.offset_top = -230; titel.offset_bottom = -130
	ebene.add_child(titel)
	var kl = root.get_node_or_null("Klang")
	for i in 150:
		await process_frame
		if i > 45 and (kl == null or kl.schleier_pegel() >= 1.0): break
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	var k: Kamera = spiel.kamera
	k.nah = true
	k.zoom = Kamera.NAH * 1.1
	var halter := Halter.new()
	halter.held = spiel.held
	spiel.add_child(halter)
	spiel.move_child(halter, 0)
	b0 = Engine.get_process_frames()
	for s: String in NAMEN:
		if s == "" or (OS.get_environment("NUR") != "" and s != OS.get_environment("NUR")): continue
		schwarz.visible = true
		Umhang.schnitt_probe = s
		titel.text = NAMEN[s]
		var w: Dictionary = spiel.figur_wahl()
		w["aussehen"] = spiel.zustand.aussehen
		w["volk"] = volk
		spiel.held.neu_figur(w)
		spiel.held.setze(start, "LEFT")
		k.springe()
		for i in 6: await process_frame   # das Tuch hängt sich aus
		schwarz.visible = false
		print("FILMK1031 %s Bild %d" % [s, Engine.get_process_frames() - b0])
		await _gehe(Vector3(-1, 0, 0), false, 1.0)
		await _gehe(Vector3(0, 0, -1), true, 1.3)
		halter.an = true
		await _gehe(Vector3(-1, 0, 0), false, 1.1)
		halter.an = false
		spiel.held.schleicht = false
	halter.queue_free()
	print("FILMK1031 fertig Bild %d" % (Engine.get_process_frames() - b0))
	quit(0)

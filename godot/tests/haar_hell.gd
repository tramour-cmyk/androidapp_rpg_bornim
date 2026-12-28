extends SceneTree
# Helles Haar (Fund 28.12., Elf am Lagerfeuer; DESIGN-STIL „nur Gold, Feuer und Magie glänzen oder leuchten“): kein Haar überstrahlt.
# Jede Haarfarbe der Auswahl an jedem Ort, dazu Leute und Kampf, gemessen am fertigen Bild nur in den Bildpunkten des Haars: Helligkeit
# und Schein um das Haar (Rand um das Haar mit Glühen heller als ohne). Mit Bild (Bauserver: xvfb-run).
# Aufruf im Ordner godot: --resolution 540x1170 --fixed-fps 30 -s res://tests/haar_hell.gd -- --film=haar --glow1270=1 (--film: sonst liegt das Hauptmenü davor)
# Umgebung: AUS (Ordner für Bilder), ORTE (Namen mit Komma, dazu Frisuren, Leute, Kampf), VOELKER (Kennungen mit Komma)
const HELL := 0.92         # höchstens so hell ist das Haar draußen und im Dorf (99 % der Bildpunkte); reines Weiß kommt dort mit 0,93 an
const SCHEIN := 0.012      # höchstens so viel heller macht das Glühen den Rand
const SCHEIN_HOEHLE := 0.08   # in der Höhle leuchtet die Fackel in der Hand auch Haut und Kleid aus (Schein bei schwarzem Haar 0,010)
const DORF := {"village": ["pim", "liska", "gwenna"], "elder": ["aldric"], "deep_forest": ["morwen"]}   # Leute mit hellem Haar
const ORTE := [["Tag", "forest", Vector2i(12, 25), 720, false], ["Abend", "forest", Vector2i(12, 25), 1200, false],
	["Nacht", "forest", Vector2i(12, 25), 0, false], ["Nacht Fackel", "forest", Vector2i(12, 25), 0, true],
	["Feuer Tag", "forest", Vector2i(10, 9), 720, false], ["Feuer 18 Uhr", "forest", Vector2i(10, 9), 1080, false],
	["Feuer Nacht", "forest", Vector2i(10, 9), 0, false], ["Hoehle Fackel", "cave", Vector2i(10, 12), 720, true]]
const DORF_PLATZ := {"village": Vector2i(15, 14), "elder": Vector2i(6, 5), "deep_forest": Vector2i(20, 32)}
var fehler := 0
var zahl := 0
var spiel

func _initialize() -> void: _lauf.call_deferred()

func _bild() -> Image:
	await process_frame
	await RenderingServer.frame_post_draw
	var b := root.get_texture().get_image()
	b.convert(Image.FORMAT_RGB8)
	return b

static func haar_stoffe(m: Node) -> Array:
	var l := []
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		if not (mi as MeshInstance3D).is_visible_in_tree() or String(mi.name).begins_with("Eyebrows"): continue
		if (mi as MeshInstance3D).mesh == null: continue
		for i in (mi as MeshInstance3D).mesh.get_surface_count():
			var src := (mi as MeshInstance3D).mesh.surface_get_material(i)
			var sm := (mi as MeshInstance3D).get_surface_override_material(i) as ShaderMaterial
			var rn := String(src.resource_name) if src else ""
			if sm and (rn.contains("Hair") or rn.begins_with("Mat_Haar")): l.append(sm)   # Mat_Haar: fertige Dorfleute, Haar im Bild gemalt
	return l

## [hellster Punkt (99 %), Schein am Rand, Haarpunkte, Bild, Mitte]
func miss(figur: Node, umwelt: Environment) -> Array:
	Engine.time_scale = 0.0
	var mit := await _bild()
	var war := umwelt.glow_enabled
	if not war:
		print("FEHLER ohne Nachleuchten gemessen (--glow1270=1 fehlt)")
		fehler += 1
	umwelt.glow_enabled = false
	var ohne := await _bild()
	var alt := []
	for sm: ShaderMaterial in haar_stoffe(figur):
		alt.append([sm, sm.get_shader_parameter("glow"), sm.get_shader_parameter("glow_col"), sm.get_shader_parameter("toenung")])
		sm.set_shader_parameter("glow", 0.0); sm.set_shader_parameter("glow_col", Color.WHITE); sm.set_shader_parameter("toenung", Vector3.ZERO)
	var dunkel := await _bild()
	for a: Array in alt: (a[0] as ShaderMaterial).set_shader_parameter("glow", 1.0)
	var maske := await _bild()
	for a: Array in alt:
		(a[0] as ShaderMaterial).set_shader_parameter("glow", a[1] if a[1] != null else 0.0); (a[0] as ShaderMaterial).set_shader_parameter("glow_col", a[2]); (a[0] as ShaderMaterial).set_shader_parameter("toenung", a[3])
	umwelt.glow_enabled = war
	Engine.time_scale = 1.0
	if OS.get_environment("MASKE") != "": maske.save_png(OS.get_environment("MASKE")); mit.save_png(OS.get_environment("MASKE") + "_mit.png")
	var hell := []
	var drin := {}
	var mitte := Vector2.ZERO
	for y in mit.get_height():
		for x in mit.get_width():
			if maske.get_pixel(x, y).get_luminance() - dunkel.get_pixel(x, y).get_luminance() > 0.3:
				drin[Vector2i(x, y)] = true
				mitte += Vector2(x, y)
				hell.append(mit.get_pixel(x, y).get_luminance())
	if hell.is_empty(): return [0.0, 0.0, 0, mit, Vector2.ZERO]
	var summe := 0.0
	var rand := 0
	for q: Vector2i in drin:
		for d: Vector2i in [Vector2i(9, 0), Vector2i(-9, 0), Vector2i(0, 9), Vector2i(0, -9)]:
			var r := q + d
			if drin.has(r) or not Rect2i(Vector2i.ZERO, mit.get_size()).has_point(r): continue
			summe += mit.get_pixelv(r).get_luminance() - ohne.get_pixelv(r).get_luminance()
			rand += 1
	hell.sort()
	return [hell[int(hell.size() * 0.99)], summe / maxi(rand, 1), hell.size(), mit, mitte / hell.size()]

func urteil(ort: String, wer: String, w: Array) -> void:
	zahl += 1
	var hoehle := ort.begins_with("Hoehle")
	var rot: bool = (w[0] > HELL and not hoehle and ort != "Kampf") or w[1] > (SCHEIN_HOEHLE if hoehle else SCHEIN) or w[2] < 100
	if rot: fehler += 1
	print("%s %s | %s: hell %.2f, Schein %.3f, Punkte %d" % ["FEHLER" if rot else "gut", ort, wer, w[0], w[1], w[2]])
	if OS.get_environment("AUS") != "":
		var g: Image = (w[3] as Image).get_region(Rect2i(Vector2i(w[4]) - Vector2i(130, 110), Vector2i(260, 260)).intersection(Rect2i(Vector2i.ZERO, (w[3] as Image).get_size())))
		g.save_png("%s/%s_%s.png" % [OS.get_environment("AUS"), ort.replace(" ", "-"), wer.replace(" ", "-")])

func nah(figur: Node3D, bilder: int) -> void:
	var k: Kamera = spiel.kamera
	k.rand_weit = 0.0
	for i in bilder:
		k.zoom = 1.3; k.size = 1.3
		var sk := Gebiet.finde(figur, "Skeleton3D") as Skeleton3D
		var ab: Vector3 = k.global_basis.inverse() * (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head")).origin - k.global_position)
		k.h_offset = ab.x; k.v_offset = ab.y
		await process_frame

func _lauf() -> void:
	if HeldFigur.lade_info().is_empty():
		print("HAARHELL ohne Daten (Kaufkoerper fehlen)")
		quit(0)
		return
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	if spiel.ui.get("mess"): spiel.ui.mess.visible = false
	var orte := OS.get_environment("ORTE").split(",", false)
	var voelker := OS.get_environment("VOELKER").split(",", false)
	for o: Array in ORTE:
		if not orte.is_empty() and not o[0] in orte: continue
		spiel.zustand.minuten = o[3]
		spiel.betrete(o[1], o[2], "RIGHT" if String(o[0]).begins_with("Feuer") else "DOWN")
		var k: float = 1.0 - spiel.tageslicht(o[3])   # licht_nach_uhr gilt nur ohne Startargumente
		spiel.licht.ziel = k
		spiel.licht.stelle(k)
		for x in spiel.leute_liste(): x.visible = false; x.da = false
		if spiel.herde: spiel.herde.aus = true
		for i in 60: await process_frame
		for volk: String in ["HUMAN", "ELF", "DWARF", "HALF_ORC"]:
			if not voelker.is_empty() and not volk in voelker: continue
			var l := HeldFigur.toene_liste(volk, "haar")
			for n in l.size():
				var a := HeldFigur.vorgabe("Wachsoldat", "w", volk)
				a["haarfarbe"] = n
				a["frisur"] = "Hair_Long"
				var h: Held = spiel.held
				h.neu_figur({"herkunft": "Wachsoldat", "volk": volk, "aussehen": a, "ausruestung": {}})
				h.fackel_neu(o[4], false, o[1] == "cave")
				h.setze(o[2], "RIGHT" if String(o[0]).begins_with("Feuer") else "DOWN")
				await nah(h, 12)
				urteil(o[0], "%s %s" % [volk, String(l[n]["name"]["de"])], await miss(h.modell, spiel.licht.env))
	if (orte.is_empty() or "Frisuren" in orte): await _frisuren()
	if (orte.is_empty() or "Leute" in orte): await _leute()
	if (orte.is_empty() or "Kampf" in orte): await _kampf()
	print("HAARHELL %d Fehler in %d Faellen" % [fehler, zahl])
	quit(1 if fehler else 0)

## jede wählbare Frisur und jeder Bart in der hellsten Farbe des Volks, am Tag
func _frisuren() -> void:
	spiel.zustand.minuten = 720
	spiel.betrete("forest", Vector2i(12, 25), "DOWN")
	spiel.licht.stelle(0.0)
	for i in 60: await process_frame
	for volk: String in ["HUMAN", "ELF", "DWARF", "HALF_ORC"]:
		var l := HeldFigur.toene_liste(volk, "haar")
		var hell := 0
		for i in l.size():
			if Color.html(String(l[i]["rgb"])).get_luminance() > Color.html(String(l[hell]["rgb"])).get_luminance(): hell = i
		for g: String in ["m", "w"]:
			var wahl := []
			for f: String in HeldFigur.frisuren(g, volk): if f != "": wahl.append([f, ""])
			for b: String in HeldFigur.baerte(g, volk): if b != "": wahl.append([String(HeldFigur.frisuren(g, volk)[0]), b])
			for x: Array in wahl:
				var a := HeldFigur.vorgabe("Wachsoldat", g, volk)
				a["haarfarbe"] = hell
				a["frisur"] = x[0]
				a["bart"] = x[1]
				spiel.held.neu_figur({"herkunft": "Wachsoldat", "volk": volk, "aussehen": a, "ausruestung": {}})
				await nah(spiel.held, 12)
				urteil("Frisur", "%s %s %s %s" % [volk, g, x[0], String(x[1]).replace(",", "+")], await miss(spiel.held.modell, spiel.licht.env))

func _leute() -> void:
	spiel.licht.stelle(0.0)
	for ort: String in DORF:
		spiel.zustand.minuten = 720
		spiel.betrete(ort, DORF_PLATZ[ort], "DOWN")
		spiel.licht.stelle(0.0)
		for i in 60: await process_frame
		for id: String in DORF[ort]:
			var l: Leute = null
			for x in spiel.leute.get_children(): if x is Leute and String(x.daten["id"]) == id: l = x
			if l == null: urteil("Leute", id, [0.0, 0.0, 0, Image.create(1, 1, false, Image.FORMAT_RGB8), Vector2.ZERO]); continue
			spiel.held.visible = false
			l.process_mode = Node.PROCESS_MODE_DISABLED
			var m := l.modell   # allein am Messplatz, gleich wohin die Uhr ihn schickt
			m.reparent(spiel)
			m.global_position = spiel.held.global_position
			m.visible = true
			await nah(m, 12)
			urteil("Leute", id, await miss(m, spiel.licht.env))
			m.queue_free()

func _kampf() -> void:
	spiel.queue_free()
	await process_frame
	var p: Node = load("res://kampf/probe.gd").new()
	p.set("foe", "WOLVES")
	root.add_child(p)
	await process_frame
	var a := HeldFigur.vorgabe("Wachsoldat", "w", "ELF")
	a["frisur"] = "Hair_Long"
	var h: Dictionary = p.get("tables").probe["FIGHTER"].hero.hero
	h["race"] = "ELF"
	h["look"] = a
	p.call("_start", 7)
	for i in 4: await process_frame
	var kf: Node = p.get("fight")
	var n := 0
	while (kf.get("verhuellt") or kf.get("busy")) and n < 1200:
		await process_frame
		n += 1
	if kf.get("ui").tip_offen: kf.get("ui").tip_schliessen()
	for i in 5: await process_frame
	var f: Node3D = kf.get("figures")["hero"]
	for i in HeldFigur.toene_liste("ELF", "haar").size():
		a["haarfarbe"] = i
		HeldFigur.toene(f, a, "ELF")
		urteil("Kampf", "ELF " + String(HeldFigur.toene_liste("ELF", "haar")[i]["name"]["de"]), await miss(f, root.get_world_3d().environment))

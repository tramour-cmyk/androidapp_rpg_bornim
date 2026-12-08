extends SceneTree
# 2045 Beleg: Kutte MH_KUTTE fest an novice_habit, alt gegen neu, Renderer wie am Handy (mobile), Bildschirm 540x1170 (aus 2031).
#   <fall>_spiel.png: die echte Erschaffung (ErschaffungBrs), Klosterschueler, Held angehalten (Drehung 25 Grad, „Stehen“ 0,4 s)
#   <fall>_vorn.png, _seite.png, _hieb.png: Ganzfigur (Spielfigur, Toon-Licht, Tusche, Schatten); _stehen2.png: Ruhe „Stehen_2“
#   (Bild 1/6, meiste gezogene Dreiecke in durchstich_1631), _umhang.png: mit Umhang von hinten seitlich („Stehen_2“ 3/6)
#   MARKE-Zeilen: Mitte des Stuecks im Bildschirm (Pfeil neben der Figur, kutte_bild_2045.sh), DREIECKE-Zeilen: sichtbare Dreiecke
# kutte_alt: Mensch Mann, Rueckfall wie ohne Datei (HeldFigur.mh_fehlt) = Novizenkutte wie main; kutte_neu: Mensch Mann, Kutte;
# traeger_<volk>_<g>: 5 Voelker x Mann/Frau mit Kutte, vorn
# NUR=umhang (Pruefer 29.11., 18:45): nur Mensch Mann und Frau, alt und Kutte, mit Umhang hinten seitlich und nah am Ruecken
#   (Guertelhoehe, Strick), ohne Erschaffung; fuer 2045-kutte-umhang.png (kutte_umhang_2045.sh); NUR=alle: beides in einem Lauf
#   (Sokrates 30.11., 08:27: beide Bilder am selben Commit)
# Aufruf: [NUR=umhang] AUS=<ordner> godot --path . --rendering-method mobile --resolution 540x1170 -s res://tests/kutte_bild_2045.gd
const DREH := 25.0
const ZEIT := 0.4
const Pruef = preload("res://tests/kutte_2045.gd")
var aus := OS.get_environment("AUS")

func _initialize() -> void: _lauf.call_deferred()

func faelle() -> Array:
	var l := []
	var nur := OS.get_environment("NUR")
	if nur in ["umhang", "alle"]:
		for g in ["m", "w"]:
			for wie in [["alt", true], ["neu", false]]:
				l.append({"name": "umhang_%s_%s" % [wie[0], g], "volk": "Mensch", "g": g, "ohne": wie[1], "ansichten": ["umhang", "umhangnah"], "nur": true})
		if nur == "umhang": return l
	for wie in [["alt", true], ["neu", false]]:
		l.append({"name": "kutte_" + wie[0], "volk": "Mensch", "g": "m", "ohne": wie[1], "ansichten": ["vorn", "seite", "hieb", "stehen2", "umhang"], "marke": "spine_02"})
	for v in [["Mensch", "HUMAN"], ["Elf", "ELF"], ["Zwerg", "DWARF"], ["Hügelvolk", "HALFLING"], ["Orkblütiger", "HALF_ORC"]]:
		for g in ["m", "w"]:
			l.append({"name": "traeger_%s_%s" % [v[1], g], "volk": v[0], "g": g, "ohne": false, "ansichten": ["vorn"], "marke": "spine_02"})
	return l

func _lauf() -> void:
	if aus == "" or not HeldFigur.da():
		print("KBILD2045 ohne AUS oder ohne Kaufmodelle"); quit(0); return
	DirAccess.make_dir_recursive_absolute(aus)
	Sprache.lang = "de"
	for f in faelle():
		_schalter(f)
		if f.get("nur", false):
			var wn := {"herkunft": "Klosterschüler", "volk": {"Mensch": "HUMAN"}[f["volk"]], "aussehen": {"geschlecht": f["g"]},
				"ausruestung": BrsHeld.fuer_spiel("Test", "Mensch", "Klosterschüler").ausruestung.duplicate(true)}
			for ansicht in f["ansichten"]:
				await _ausschnitt(wn, f, ansicht)
			HeldFigur.mh_fehlt = false
			continue
		var e := ErschaffungBrs.new()
		root.add_child(e)
		await process_frame
		e.volk_waehlen(String(f["volk"]))
		e.herkunft_waehlen("Klosterschüler")
		e.geschlecht_waehlen(String(f["g"]))
		for i in 2: await process_frame
		var w: Dictionary = e.wahl_jetzt().duplicate(true)
		e.teller.zeige(w)
		for i in 3: await process_frame
		var t := e.teller
		t.dreht = false
		t.teller.rotation.y = deg_to_rad(DREH)
		_pose(t.teller)
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		var p := aus.path_join("%s_spiel.png" % f["name"])
		root.get_texture().get_image().save_png(p)
		var held := t.teller.get_child(0) as Node3D
		_marke(p, t, String(f["marke"]))
		print("BILD ", p, " Modell ", held.get_meta("tracht", "-"), " Teile ", _teile(held))
		print("DREIECKE %s %d" % [f["name"], _dreiecke(held)])
		e.queue_free()
		await process_frame
		for ansicht in f["ansichten"]:
			await _ausschnitt(w, f, ansicht)
		HeldFigur.mh_fehlt = false
	print("KBILD2045 fertig")
	quit(0)

func _schalter(f: Dictionary) -> void:
	HeldFigur.mh_fehlt = bool(f.get("ohne", false))

func _teile(m: Node) -> String:
	var l := []
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		if (mi as MeshInstance3D).is_visible_in_tree(): l.append(String(mi.name))
	return ",".join(l)

# sichtbare Dreiecke der Figur (alle sichtbaren Netze)
static func _dreiecke(m: Node) -> int:
	var n := 0
	for x in m.find_children("*", "MeshInstance3D", true, false):
		var mi := x as MeshInstance3D
		if not mi.is_visible_in_tree() or mi.mesh == null: continue
		for s in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(s)
			n += (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3 if a[Mesh.ARRAY_INDEX] != null else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return n

func _marke(p: String, t: Drehteller, knochen: String) -> void:
	var held := t.teller.get_child(0) as Node3D
	var sk := Gebiet.finde(held, "Skeleton3D") as Skeleton3D
	var vp := t.get_child(0) as SubViewport
	var cam := vp.get_camera_3d()
	var tf := t.get_viewport().get_final_transform() * t.get_global_transform_with_canvas()
	var f := t.size / Vector2(vp.size)
	var o := (sk.global_transform * sk.get_bone_global_pose(sk.find_bone(knochen))).origin
	var k := tf * (cam.unproject_position(o) * f)
	print("MARKE %s %d %d" % [p.get_file(), k.x, k.y])

func _pose(n: Node) -> void:
	for ap in n.find_children("*", "AnimationPlayer", true, false):
		var a := ap as AnimationPlayer
		if a.current_animation == "": continue
		a.seek(ZEIT, true)
		a.pause()

# Ganzfigur bzw. Gesicht: Spielfigur mit Toon-Licht, Tusche und Schatten am Boden (wie kopfteil_bild_2029 _ausschnitt)
func _ausschnitt(w: Dictionary, f: Dictionary, ansicht: String) -> void:
	var sv := SubViewport.new()
	sv.size = Vector2i(400, 600)
	sv.own_world_3d = true
	sv.msaa_3d = Viewport.MSAA_4X
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	var welt := WorldEnvironment.new()
	welt.environment = Environment.new()
	welt.environment.background_mode = Environment.BG_COLOR
	welt.environment.background_color = Color(0.05, 0.045, 0.04)
	welt.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	welt.environment.ambient_light_color = Color(0.55, 0.5, 0.45)
	sv.add_child(welt)
	var sonne := DirectionalLight3D.new()
	sonne.light_color = Color(1.0, 0.92, 0.8)
	sonne.rotation_degrees = Vector3(-40, -30 + (60.0 if ansicht == "seite" else 0.0), 0)
	sonne.shadow_enabled = true
	sv.add_child(sonne)
	var boden := MeshInstance3D.new()   # Schatten unter dem Koerper
	var pm := PlaneMesh.new(); pm.size = Vector2(4, 4)
	boden.mesh = pm
	var bm := StandardMaterial3D.new(); bm.albedo_color = Color(0.22, 0.2, 0.17)
	boden.material_override = bm
	sv.add_child(boden)
	_schalter(f)
	var mats := []
	var nah := ansicht == "umhangnah"
	if nah: ansicht = "umhang"
	if ansicht == "umhang":   # durchstich_1631 misst Kutte mit Umhang: gleicher Umhang, von hinten seitlich
		w = w.duplicate(true)
		w["ausruestung"]["CLOAK"] = {"base": "cloak"}
	var m := HeldFigur.baue(w, mats)
	for x in mats:
		(x as ShaderMaterial).set_shader_parameter("metall", 1.0)
		(x as ShaderMaterial).set_shader_parameter("licht_dir", Basis.from_euler(sonne.rotation).z)
	var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
	var hieb := ansicht == "hieb"
	if hieb: Pruef.hieb_dazu(m)
	if ap:
		if hieb and ap.has_animation("Hieb"): ap.play("Hieb")
		elif ansicht in ["stehen2", "umhang"] and ap.has_animation("Stehen_2"): ap.play("Stehen_2")
		elif ap.has_animation("Stehen"): ap.play("Stehen")
	sv.add_child(m)
	if ansicht == "seite": m.rotation.y = PI / 2.0   # Blick nach rechts im Bild
	if hieb or ansicht == "stehen2": m.rotation.y = deg_to_rad(35.0)
	if ansicht == "umhang": m.rotation.y = deg_to_rad(145.0)
	for k in 3: await process_frame
	if hieb and ap and ap.has_animation("Hieb"):
		ap.seek(ap.get_animation("Hieb").length * 0.999, true)
		ap.pause()
	elif ansicht in ["stehen2", "umhang"] and ap and ap.has_animation("Stehen_2"):   # Bild 1/6 bzw. 3/6 wie durchstich_1631 (meiste Zuege)
		ap.seek(ap.get_animation("Stehen_2").length * (1.0 if ansicht == "stehen2" else 3.0) / 6.0, true)
		ap.pause()
	else: _pose(sv)
	for k in 3: await process_frame
	var kam := Camera3D.new()
	var mitte := Vector3(0, 0.88, 0)
	kam.fov = 30.0
	kam.position = mitte + Vector3(0, 0.25, 4.2)
	if nah:   # Ruecken auf Guertelhoehe, gleiche Blickrichtung, naeher
		mitte = Vector3(0, 1.0, 0)
		kam.position = mitte + Vector3(0, 0.1, 1.5)
	sv.add_child(kam)
	kam.look_at(mitte, Vector3.UP)
	for k in 4: await process_frame
	await RenderingServer.frame_post_draw
	var p := aus.path_join("%s_%s.png" % [f["name"], "umhangnah" if nah else ansicht])
	sv.get_texture().get_image().save_png(p)
	print("BILD ", p)
	sv.queue_free()
	await process_frame

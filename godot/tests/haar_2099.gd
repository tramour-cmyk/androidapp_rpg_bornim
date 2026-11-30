extends SceneTree
# 2099: schwarzes Haar zeigt Zeichnung (Straehnen, hellere und dunklere Partien) wie die anderen Haarfarben, statt einer tiefschwarzen Flaeche.
# Im Spielbild (Dorf, Mittag, Spielkamera nah, Handy 540x1170, Spielshader und Tusche) je Fall: Held (Volk, M/W, Frisur, Haarfarbe) von
# hinten und vorn; Haarpunkte = Punkte der Frisur (zweites Bild mit der Frisur in Magenta, um 1 Punkt eingezogen gegen die Tusche).
# Gemessen wird die Helligkeit (sRGB, 0..255, Rec. 709) der Haarpunkte im Spielbild: Spanne = 90. minus 10. Perzentil.
# Fehler: Spanne des Schwarz unter der Haelfte der Spanne derselben Frisur (gleiches Geschlecht, gleiche Ansicht) in Braun (Auftrag 2099
# Punkt 5); Bezug Braun des Volks, sonst Mensch Braun (Elf, Orkbluetiger haben kein Braun). Dazu je anderer Haarfarbe ein Vergleich (ohne Urteil).
# Aufruf (Kaufmodelle in godot/daten, bau_am_rechner.py --cache --laden):
#   xvfb-run -a godot --path godot --rendering-driver vulkan --rendering-method mobile --resolution 540x1170 --fixed-fps 30 -s res://tests/haar_2099.gd -- --alle [--nur=HUMAN]
#   (Renderer des Handys, 1290; ohne Argument hinter "--" startet spiel.gd das Hauptmenue, dann fehlt der Held: Abbruch mit FEHLER)
# Ausgabe: HAAR2099 <Volk> <g> <Frisur> <Farbe> <Ansicht> Punkte n, Mittel m, P10 a, P90 b, Spanne s; am Ende HAAR2099 ERGEBNIS Faelle, Fehler

const VOELKER := {"HUMAN": "Mensch", "ELF": "Elf", "DWARF": "Zwerg", "HALFLING": "Hügelvolk", "HALF_ORC": "Orkblütiger"}
const ANSICHTEN := ["hinten", "vorn"]

var spiel
var nur := ""
var messung := {}   # "<volk> <g> <frisur> <farbe> <ansicht>" -> Spanne
var marke: StandardMaterial3D
var diag2 := false  # --diag2 (Sokrates 30.11., 12:38, Messlauf 2): nur Stufen (a)-(e) am Haar der Zauberlehrlingin, dann Ende
var diag3 := false  # --diag3 (Sokrates 30.11., 12:51, Messlauf 3): an Stufe (b) je einzeln (f)-(k)
var umgebung := -1.0
var diag := ""      # --diag=<ordner>: Ursache (je Stufe ohne Tusche, ohne Heldtusche, ohne Tonemapping) und Ausschnitte als PNG dorthin
const DIAG := [["HUMAN", "w", "Hair_Long"], ["HUMAN", "w", "Hair_Buns"], ["HUMAN", "m", "Hair_SlickBack"], ["HUMAN", "w", "Hair_Bob"]]

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nur="): nur = a.substr(6)
		if a.begins_with("--diag="): diag = a.substr(7)
		if a == "--diag2": diag2 = true
		if a == "--diag3": diag3 = true
	marke = StandardMaterial3D.new()
	marke.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	marke.albedo_color = Color(1, 0, 1)
	_lauf.call_deferred()

func _bilder(n: int) -> void:
	for i in n: await process_frame

func _bild() -> Image:
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

func _lauf() -> void:
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	await _bilder(5)
	spiel.zustand.minuten = 12 * 60
	spiel.licht.ziel = 0.0
	spiel.licht.stelle(0.0)
	for n in ["mess", "oben", "leiste", "textfeld"]:
		var k = spiel.ui.get(n)
		if k: k.visible = false
	if spiel.herde:
		spiel.herde.aus = true
		spiel.herde.process_mode = Node.PROCESS_MODE_DISABLED
	if spiel.held == null:
		print("HAAR2099 FEHLER kein Held (Hauptmenue? Argument hinter -- fehlt)")
		quit(1)
		return
	spiel.held.setze(Vector2i(19, 15), "DOWN")
	spiel.kamera.nah = true
	spiel.kamera.zoom = spiel.kamera.NAH
	spiel.kamera.springe()
	await _bilder(10)
	if diag3:
		for fa in ["Schwarz", "Braun"]:
			for st in ["b_weiss", "f_ohne_sonne", "g_ohne_umgebung", "h_ohne_schatten", "i_fill1", "j_normalen"]:
				await _miss("HUMAN", "w", "Hair_Long", fa, st)
				_stufe("normal")
			await _miss("DWARF", "w", "Zopf_Zwergin", fa, "k_zopf")
			_stufe("normal")
		quit(0)
		return
	if diag2:
		for fa in ["Schwarz", "Braun"]:
			for st in ["normal", "a_unbeleuchtet", "b_weiss", "c_metall0", "d_eckfarbe", "e_ohne_stimmung"]:
				await _miss("HUMAN", "w", "Hair_Long", fa, st)
				_stufe("normal")
		quit(0)
		return
	if diag != "":
		for d in DIAG:
			for fa in ["Schwarz", "Braun"]:
				for stufe in ["normal", "ohne_tusche", "ohne_heldtusche", "linear"]:
					await _miss(d[0], d[1], d[2], fa, stufe)
		_stufe("normal")
	var faelle := []   # [volk, g, frisur, farbe]
	for volk in VOELKER:
		if nur != "" and volk != nur: continue
		var farben: Array = HeldFigur.toene_liste(volk, "haar").map(func(t): return String(t["name"]["de"]))
		if not farben.has("Schwarz"): continue
		for g in ["m", "w"]:
			for fr in HeldFigur.frisuren(g, volk):
				if fr == "": continue
				faelle.append([volk, g, fr, "Schwarz"])
				var bezug: String = volk if farben.has("Braun") else "HUMAN"
				if bezug == volk or HeldFigur.frisuren(g, "HUMAN").has(fr): faelle.append([bezug, g, fr, "Braun"])
			# je andere Haarfarbe ein Vergleich, erste Frisur des Geschlechts
			for fa in farben:
				if fa != "Schwarz" and fa != "Braun": faelle.append([volk, g, HeldFigur.frisuren(g, volk)[0], fa])
	var gesehen := {}
	for f in faelle:
		var k := "%s %s %s %s" % f
		if gesehen.has(k): continue
		gesehen[k] = true
		await _miss(f[0], f[1], f[2], f[3])
	# Urteil
	var n := 0
	var fehler := 0
	for k in messung:
		var t := String(k).split(" ")
		if t[3] != "Schwarz": continue
		var volk := t[0]
		var farben: Array = HeldFigur.toene_liste(volk, "haar").map(func(x): return String(x["name"]["de"]))
		var bk := "%s %s %s Braun %s" % [volk if farben.has("Braun") else "HUMAN", t[1], t[2], t[4]]
		if not messung.has(bk): print("HAAR2099 OHNE BEZUG ", k); continue
		n += 1
		var s: float = messung[k]
		var b: float = messung[bk]
		var schlecht := s < 0.5 * b
		if schlecht: fehler += 1
		print("HAAR2099 %s %s: Spanne Schwarz %.1f, Braun %.1f, Verhaeltnis %.2f" % ["FEHLER" if schlecht else "gut", k, s, b, s / maxf(b, 0.01)])
	print("HAAR2099 ERGEBNIS %d Faelle, %d Fehler" % [n, fehler])
	quit(1 if fehler > 0 or n == 0 else 0)

# Stufe der Ursache: Tusche (beide Flaechen der Kamera, oder nur die des Helden, Schablone 2), Tonemapping und Farbkorrektur
func _stufe(st: String) -> void:
	var k = spiel.kamera
	for i in k.tusche_mats.size():
		for n in k.find_children("*", "MeshInstance3D", false, false):
			if (n as MeshInstance3D).material_override == k.tusche_mats[i]:
				n.visible = not (st == "ohne_tusche" or (st == "ohne_heldtusche" and i == 1))
	for n in spiel.licht.find_children("*", "ColorRect", true, false):
		if (n as ColorRect).material == spiel.licht.stimmung: n.visible = st != "e_ohne_stimmung"
	var env: Environment = spiel.licht.env
	if umgebung < 0.0: umgebung = env.ambient_light_energy
	spiel.licht.sonne.visible = st != "f_ohne_sonne"
	spiel.licht.sonne.shadow_enabled = st != "h_ohne_schatten"
	env.ambient_light_energy = 0.0 if st == "g_ohne_umgebung" else umgebung
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR if st == "linear" else Environment.TONE_MAPPER_FILMIC
	if st == "linear": env.adjustment_enabled = false
	else: env.adjustment_enabled = true

func _miss(volk: String, g: String, frisur: String, farbe: String, stufe := "") -> void:
	var w := BrsHeld.fuer_spiel("Test", VOELKER[volk], "Wanderer")
	spiel.werte = w
	var a := HeldFigur.vorgabe("Wanderer", g, volk)
	a["frisur"] = frisur
	a["bart"] = ""
	a["haarfarbe"] = HeldFigur.haar_nummer(volk, [farbe])
	spiel.zustand.aussehen = a
	var h = spiel.held
	h.process_mode = Node.PROCESS_MODE_INHERIT
	h.neu_figur(spiel.figur_wahl())
	await _bilder(4)
	var cam := root.get_camera_3d()
	var f := -cam.global_transform.basis.z
	f.y = 0.0
	f = f.normalized()
	var ap := Gebiet.finde(h, "AnimationPlayer") as AnimationPlayer
	if ap and ap.current_animation != "":
		ap.seek(0.0, true)
		ap.pause()
	h.process_mode = Node.PROCESS_MODE_DISABLED
	var haar := []
	for mi in h.find_children("*", "MeshInstance3D", true, false):
		if String(mi.name) == frisur or (frisur.begins_with("Zopf") and String(mi.name).begins_with("Zopf")): haar.append(mi)
	if haar.is_empty(): print("HAAR2099 FEHLT Netz %s %s %s" % [volk, g, frisur]); return
	if stufe != "": _stufe(stufe)
	var ueber: Material = null
	for mi in haar:
		var q := mi as MeshInstance3D
		_netz(q, stufe)
		if stufe == "j_normalen":   # (j) Normalen des Haarnetzes neu berechnet
			var alt := []
			for i in q.mesh.get_surface_count(): alt.append(q.get_surface_override_material(i))
			var neu := ArrayMesh.new()
			for i in q.mesh.get_surface_count():
				var st := SurfaceTool.new()
				st.create_from(q.mesh, i)
				st.generate_normals()
				st.commit(neu)
			q.mesh = neu
			for i in alt.size(): q.set_surface_override_material(i, alt[i])
			_netz(q, "j_neu")
		if stufe == "d_eckfarbe":   # (d) Haarnetz mit Eckfarbe weiss (das Kaufnetz hat keine)
			var alt := []
			for i in q.mesh.get_surface_count(): alt.append(q.get_surface_override_material(i))
			var neu := ArrayMesh.new()
			for i in q.mesh.get_surface_count():
				var arr := q.mesh.surface_get_arrays(i)
				var c := PackedColorArray()
				c.resize((arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
				c.fill(Color(1, 1, 1, 1))
				arr[Mesh.ARRAY_COLOR] = c
				neu.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			q.mesh = neu
			for i in alt.size(): q.set_surface_override_material(i, alt[i])
		for i in q.mesh.get_surface_count():
			var sm := q.get_surface_override_material(i) as ShaderMaterial
			if sm == null: continue
			if stufe in ["b_weiss", "f_ohne_sonne", "g_ohne_umgebung", "h_ohne_schatten", "i_fill1", "j_normalen", "k_zopf"]:   # (b) weisses Bild, Faktor toenung statt Bildhelligkeit
				sm.set_shader_parameter("tex", Gebiet.bild("weiss"))
				sm.set_shader_parameter("toen_hell", 0.0)
			if stufe == "c_metall0": sm.set_shader_parameter("metall", 0.0)
			if stufe == "i_fill1": sm.set_shader_parameter("fill", 1.0)
			print("HAAR2099 DIAGWERT %s %s %s/%d toenung %s toen_hell %s metall %s fill %s" % [stufe, farbe, q.name, i, sm.get_shader_parameter("toenung"),
				sm.get_shader_parameter("toen_hell"), sm.get_shader_parameter("metall"), sm.get_shader_parameter("fill")])
	if stufe == "a_unbeleuchtet":   # (a) ungeschattet in der Zielfarbe
		var um := StandardMaterial3D.new()
		um.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		um.albedo_color = HeldFigur.ton(volk, "haar", HeldFigur.haar_nummer(volk, [farbe]))
		ueber = um
		for mi in haar: (mi as MeshInstance3D).material_override = um
	for ans in ANSICHTEN:
		var d: Vector3 = f if ans == "hinten" else -f
		h.rotation.y = atan2(d.x, d.z)
		spiel.kamera.springe()
		await _bilder(6)
		var spielbild := await _bild()
		for mi in haar: (mi as MeshInstance3D).material_override = marke
		await _bilder(2)
		var maske := await _bild()
		for mi in haar: (mi as MeshInstance3D).material_override = ueber
		var werte := PackedFloat32Array()
		var kan := Vector3.ZERO
		var sw := spielbild.get_width(); var sh := spielbild.get_height()
		var kp := cam.unproject_position(_kopf(h)) * Vector2(sw, sh) / root.get_visible_rect().size
		var x0 := clampi(int(kp.x) - 110, 1, sw - 2); var x1 := clampi(int(kp.x) + 110, 1, sw - 2)
		var y0 := clampi(int(kp.y) - 110, 1, sh - 2); var y1 := clampi(int(kp.y) + 170, 1, sh - 2)
		for y in range(y0, y1):
			for x in range(x0, x1):
				if not (_magenta(maske, x, y) and _magenta(maske, x - 1, y) and _magenta(maske, x + 1, y) and _magenta(maske, x, y - 1) and _magenta(maske, x, y + 1)): continue
				var c := spielbild.get_pixel(x, y)
				werte.append(255.0 * (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b))
				kan += Vector3(c.r, c.g, c.b) * 255.0
		var k := "%s %s %s %s %s" % [volk, g, frisur, farbe, ans]
		if stufe != "":
			k = "DIAG %s %s" % [stufe, k]
			spielbild.get_region(Rect2i(x0, y0, x1 - x0, y1 - y0)).save_png(diag.path_join(k.replace(" ", "_") + ".png"))
		if werte.size() < 30: print("HAAR2099 ZU WENIG Punkte %s: %d" % [k, werte.size()]); continue
		werte.sort()
		var p10 := werte[int(0.1 * (werte.size() - 1))]
		var p90 := werte[int(0.9 * (werte.size() - 1))]
		var summe := 0.0
		for v in werte: summe += v
		var schwarz := 0
		for v in werte: if v < 5.0: schwarz += 1
		if stufe == "": messung[k] = p90 - p10
		print("HAAR2099 %s Punkte %d, Mittel %.1f, P10 %.1f, P90 %.1f, Spanne %.1f, unter 5: %.0f %%, RGB %s" % [k, werte.size(), summe / werte.size(), p10, p90, p90 - p10, 100.0 * schwarz / werte.size(), kan / werte.size()])

# Netzdaten ohne Bild: Format, Formschluessel, Laenge der Normalen, Lage zur Kamera (Messlauf 3)
func _netz(q: MeshInstance3D, stufe: String) -> void:
	for i in q.mesh.get_surface_count():
		var arr := q.mesh.surface_get_arrays(i)
		var nn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
		var lo := 9.0; var hi := 0.0; var null_n := 0
		for n in nn:
			var l := n.length()
			lo = minf(lo, l); hi = maxf(hi, l)
			if l < 0.5: null_n += 1
		var fmt: int = q.mesh.surface_get_format(i) if q.mesh is ArrayMesh else -1
		print("HAAR2099 NETZ %s %s/%d Ecken %d Normalen %d (Laenge %.3f bis %.3f, unter 0,5: %d) Format %d Formschluessel %d Tangenten %s Eckfarbe %s Klasse %s Skalierung %s" % [
			stufe, q.name, i, (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(), nn.size(), lo, hi, null_n, fmt,
			q.mesh.get_blend_shape_count() if q.mesh is ArrayMesh else -1, arr[Mesh.ARRAY_TANGENT] != null, arr[Mesh.ARRAY_COLOR] != null,
			q.mesh.get_class(), q.global_transform.basis.get_scale()])

func _kopf(h: Node3D) -> Vector3:
	var sk := Gebiet.finde(h, "Skeleton3D") as Skeleton3D
	for n in ["head", "Head"]:
		var i := sk.find_bone(n) if sk else -1
		if i >= 0: return sk.global_transform * sk.get_bone_global_pose(i).origin
	return h.global_position + Vector3(0, 1.6, 0)

func _magenta(b: Image, x: int, y: int) -> bool:
	var c := b.get_pixel(x, y)
	return c.r > 0.9 and c.g < 0.1 and c.b > 0.9

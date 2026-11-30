extends SceneTree
# 2099: schwarzes Haar zeigt Zeichnung (Straehnen, hellere und dunklere Partien) wie die anderen Haarfarben, statt einer tiefschwarzen Flaeche.
# Im Spielbild (Dorf, Mittag, Spielkamera nah, Handy 540x1170, Spielshader und Tusche) je Fall: Held (Volk, M/W, Frisur, Haarfarbe) von
# hinten und vorn; Haarpunkte = Punkte der Frisur (zweites Bild mit der Frisur in Magenta, um 1 Punkt eingezogen gegen die Tusche).
# Gemessen wird die Helligkeit (sRGB, 0..255, Rec. 709) der Haarpunkte im Spielbild: Spanne = 90. minus 10. Perzentil.
# Fehler: Spanne des Schwarz unter der Haelfte der Spanne derselben Frisur (gleiches Geschlecht, gleiche Ansicht) in Braun (Auftrag 2099
# Punkt 5); Bezug Braun des Volks, sonst Mensch Braun (Elf, Orkbluetiger haben kein Braun). Dazu je anderer Haarfarbe ein Vergleich (ohne Urteil).
# Aufruf (Kaufmodelle in godot/daten, bau_am_rechner.py --cache --laden):
#   xvfb-run -a godot --path godot --rendering-driver opengl3 --resolution 540x1170 --fixed-fps 30 -s res://tests/haar_2099.gd [-- --nur=HUMAN]
# Ausgabe: HAAR2099 <Volk> <g> <Frisur> <Farbe> <Ansicht> Punkte n, Mittel m, P10 a, P90 b, Spanne s; am Ende HAAR2099 ERGEBNIS Faelle, Fehler

const VOELKER := {"HUMAN": "Mensch", "ELF": "Elf", "DWARF": "Zwerg", "HALFLING": "Hügelvolk", "HALF_ORC": "Orkblütiger"}
const ANSICHTEN := ["hinten", "vorn"]

var spiel
var nur := ""
var messung := {}   # "<volk> <g> <frisur> <farbe> <ansicht>" -> Spanne
var marke: StandardMaterial3D
var diag := ""      # --diag=<ordner>: Ursache (je Stufe ohne Tusche, ohne Heldtusche, ohne Tonemapping) und Ausschnitte als PNG dorthin
const DIAG := [["HUMAN", "w", "Hair_Long"], ["HUMAN", "w", "Hair_Buns"], ["HUMAN", "m", "Hair_SlickBack"], ["HUMAN", "w", "Hair_Bob"]]

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nur="): nur = a.substr(6)
		if a.begins_with("--diag="): diag = a.substr(7)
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
	spiel.held.setze(Vector2i(19, 15), "DOWN")
	spiel.kamera.nah = true
	spiel.kamera.zoom = spiel.kamera.NAH
	spiel.kamera.springe()
	await _bilder(10)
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
	var env: Environment = spiel.licht.env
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
	for ans in ANSICHTEN:
		var d: Vector3 = f if ans == "hinten" else -f
		h.rotation.y = atan2(d.x, d.z)
		spiel.kamera.springe()
		await _bilder(6)
		var spielbild := await _bild()
		for mi in haar: (mi as MeshInstance3D).material_override = marke
		await _bilder(2)
		var maske := await _bild()
		for mi in haar: (mi as MeshInstance3D).material_override = null
		var werte := PackedFloat32Array()
		var sw := spielbild.get_width(); var sh := spielbild.get_height()
		var kp := cam.unproject_position(_kopf(h)) * Vector2(sw, sh) / root.get_visible_rect().size
		var x0 := clampi(int(kp.x) - 110, 1, sw - 2); var x1 := clampi(int(kp.x) + 110, 1, sw - 2)
		var y0 := clampi(int(kp.y) - 110, 1, sh - 2); var y1 := clampi(int(kp.y) + 170, 1, sh - 2)
		for y in range(y0, y1):
			for x in range(x0, x1):
				if not (_magenta(maske, x, y) and _magenta(maske, x - 1, y) and _magenta(maske, x + 1, y) and _magenta(maske, x, y - 1) and _magenta(maske, x, y + 1)): continue
				var c := spielbild.get_pixel(x, y)
				werte.append(255.0 * (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b))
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
		print("HAAR2099 %s Punkte %d, Mittel %.1f, P10 %.1f, P90 %.1f, Spanne %.1f, unter 5: %.0f %%" % [k, werte.size(), summe / werte.size(), p10, p90, p90 - p10, 100.0 * schwarz / werte.size()])

func _kopf(h: Node3D) -> Vector3:
	var sk := Gebiet.finde(h, "Skeleton3D") as Skeleton3D
	for n in ["head", "Head"]:
		var i := sk.find_bone(n) if sk else -1
		if i >= 0: return sk.global_transform * sk.get_bone_global_pose(i).origin
	return h.global_position + Vector3(0, 1.6, 0)

func _magenta(b: Image, x: int, y: int) -> bool:
	var c := b.get_pixel(x, y)
	return c.r > 0.9 and c.g < 0.1 and c.b > 0.9

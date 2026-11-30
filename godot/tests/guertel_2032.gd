# 2032 (Prüfer 25.11., 17:00 zu 2028-Ü5: Rowenas rechte Finger auf dem Gürtel fast schwarz, Lagen dort Kleid-Innenseite): Für alle Figuren
# mit Kaufkleid (Liste wie handgelenk_2028) in Stehen, Bild 0, mit Haltung: Strahlen der Spielkamera (orthogonal, 30 Grad von oben, von vorn,
# ein Strahl je Bildpunkt bei 3,4 m auf 1080 Punkte) über ein Feld um jedes Handgelenk. Gezählt werden Bildpunkte an Hand und Fingern
# (der Strahl trifft irgendwo Haut mit Hand- oder Fingerknochen), deren erster Treffer die Rückseite (Innenseite) eines Kleidstücks ist und
# die einen ebensolchen Nachbarn haben (Fläche). Ecken wie toon.gdshader vertex() mit rueck (heldfigur RUECK).
# Rot (Ende 1), wenn eine Figur mehr als GRENZE solche Bildpunkte hat. Ohne Kaufdateien: „ohne Kauf“, Ende 0.
# 2032 Fassung 3 (Sokrates 30.11., 08:45): UMKREIS2032 misst die gezeichnete Farbe, nicht die Geometrie. Mit Fenster (nicht headless)
# wird jede Figur mit der Spielsonne (Licht, Mittag, Schatten) von vorn wie die Spielkamera (orthogonal, 30 Grad, 3,4 m auf 1080
# Punkte) dreimal gezeichnet, alle Durchgänge mit dem Spielshader und denselben Ecken: (1) wie im Spiel, (2) Maske Kleid vorn blau,
# Kleid innen gelb, (3) Bildfarbe (Textur mal Eckfarbe) unbeleuchtet. Je Bildpunkt Licht = Spiel / Bildfarbe je Kanal; Bezug ist der
# Median über die Kleid-Vorderseite im Feld um beide Handgelenke. Gezählt wird Kleid-Innenseite, deren Licht in einem Kanal mehr als
# ABWEICH vom Bezug abweicht und die einen ebensolchen Nachbarn hat (Fläche): dort sieht der Spieler eine andersfarbige Innenseite.
# Headless: Zeile „UMKREIS2032 ohne Bild“, nur GUERTEL2032 zählt (godot.yml).
# Run: godot --headless --path godot -s res://tests/guertel_2032.gd [-- --nur=<Figur>]
#      xvfb-run -a godot --rendering-driver opengl3 --path godot --resolution 1080x2340 -s res://tests/guertel_2032.gd [-- --nur=<Figur>]
extends "res://tests/handgelenk_2028.gd"

const GRENZE_2032 := 4
var umkreis := {}   # 2032-Ü7 (Prüfer 25.11., 21:04): Innenseite im ganzen Feld um das Handgelenk (Faust, Gürtel daneben, Rockrand), Fläche
const ABWEICH := 0.35   # Licht der Innenseite gegen den Bezug der Vorderseite, je Kanal (dunkle Sprenkel: Licht unter 0,65 des Bezugs)
var bild_an := false
var kamera: Camera3D
var mess_shader: Shader
const FINGER := ["hand_", "thumb", "index", "middle", "ring", "pinky"]

func _messe() -> void:
	if not HauptmenueHelden.da():
		print("GUERTEL2032 ohne Kauf, 0 Fehler")
		quit(0)
		return
	var nur := ""
	bild_an = DisplayServer.get_name() != "headless"
	if bild_an: _buehne()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--nur="): nur = a.substr(6)
	for h in ["Wachsoldat", "Zauberlehrling", "Jägerkind", "Klosterschüler", "Wanderer"]:
		for g in ["m", "w"]:
			if not HeldFigur.da(h, g): continue
			var hw := BrsHeld.fuer_spiel("Test", "Mensch", h)
			var modell := String(HeldFigur.tracht({"herkunft": h, "aussehen": {"geschlecht": g}})["modell"])
			var start_netze := ""
			for um in [false, true]:
				var aus := hw.ausruestung.duplicate()
				if um: aus["CLOAK"] = {"base": "cloak"}
				var name := modell + ("+Umhang" if um else "")
				if nur != "" and not name.begins_with(nur): continue
				var m := HeldFigur.baue({"herkunft": h, "volk": "HUMAN", "aussehen": {"geschlecht": g}, "ausruestung": aus}, [])
				if m == null: continue
				var sicht := ",".join(m.find_children("*", "MeshInstance3D", true, false).filter(func(x): return (x as MeshInstance3D).visible).map(func(x): return String(x.name)))
				if um and sicht == start_netze:
					m.free()
					continue
				start_netze = sicht
				await _guertel(name, m)
	var d := DirAccess.open("res://daten")
	if d:
		for f in d.get_files():
			if not (f.begins_with("held_L_") and f.ends_with(".bin")): continue
			var id := f.trim_prefix("held_L_").get_slice("_", 0)
			var name := "L_" + id
			if nur != "" and not name.begins_with(nur): continue
			var m := HeldFigur.person(id, [])
			if m == null: continue
			await _guertel(name, m)
	var rot := 0
	var summe := 0
	for k in ergebnis:
		summe += int(ergebnis[k])
		if int(ergebnis[k]) > GRENZE_2032:
			print("FEHLER %s: %d Bildpunkte an Hand und Fingern zeigen die Innenseite des Kleids (Grenze %d)" % [k, ergebnis[k], GRENZE_2032])
			rot += 1
	var rot_um := 0
	var summe_um := 0
	for k in umkreis:
		summe_um += int(umkreis[k])
		if int(umkreis[k]) > GRENZE_2032:
			print("FEHLER %s: %d Bildpunkte andersfarbige Kleid-Innenseite im Umkreis der Hand (Grenze %d)" % [k, umkreis[k], GRENZE_2032])
			rot_um += 1
	if bild_an: print("UMKREIS2032 %d Figuren, %d Bildpunkte andersfarbige Kleid-Innenseite im Umkreis, %d Fehler" % [umkreis.size(), summe_um, rot_um])
	else: print("UMKREIS2032 ohne Bild (headless), nicht gezählt")
	rot += rot_um
	print("GUERTEL2032 %d Figuren, %d Bildpunkte Kleid-Innenseite an der Hand, %d Fehler" % [ergebnis.size(), summe, rot])
	quit(1 if rot else 0)

func _guertel(name: String, m: Node3D) -> void:
	root.add_child(m)
	await process_frame
	var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
	var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if sk == null or ap == null or not ap.has_animation("Stehen"):
		m.queue_free()
		return
	var netz := _sammle(sk)
	if netz.is_empty():
		m.queue_free()
		return
	var haltung: Node = null
	for c in sk.get_children():
		if c is HeldFigur.Haltung: haltung = c
	ap.speed_scale = 0.0
	ap.play("Stehen", 0.0)
	ap.seek(0.0, true)
	if haltung:
		haltung.grund_w = -1.0; haltung.arm_w = -1.0; haltung.dame_w = -1.0
	sk.skeleton_updated.connect(_nach_update.bind(sk))
	_posen = []
	_warte = true
	await process_frame
	await process_frame
	sk.skeleton_updated.disconnect(_nach_update)
	if _posen.is_empty():
		m.queue_free()
		return
	var lage := _haut(netz, _posen)
	var V: PackedVector3Array = lage[0]; var N: PackedVector3Array = lage[1]
	var dir := Vector3(0, -sin(deg_to_rad(NEIGUNG)), -cos(deg_to_rad(NEIGUNG)))
	var rueck := float(HeldFigur.RUECK)
	for i in V.size(): V[i] += dir * rueck * smoothstep(0.0, 0.2, N[i].dot(dir))
	# je Ecke: Haut an Hand oder Fingern (Knochen mit dem größten Gewicht); je Lage: Kleid
	var hand := PackedByteArray(); hand.resize(V.size())
	for tl in netz["teile"]:
		var b0: int = tl[0]; var anz: int = tl[1]; var bs = tl[2]; var ws = tl[3]; var nn: int = tl[4]; var bb: PackedInt32Array = tl[5]
		for i in anz:
			var best := 0
			for q in nn:
				if ws[i * nn + q] > ws[i * nn + best]: best = q
			var kn := sk.get_bone_name(bb[bs[i * nn + best]]) if bb[bs[i * nn + best]] >= 0 else ""
			hand[b0 + i] = 1 if FINGER.any(func(x): return kn.begins_with(x)) else 0
	var kleid := {}
	for l in (netz["lname"] as Array).size():
		kleid[l] = String(netz["lname"][l]).begins_with("Kleid")
	var g := _gitter(V, netz["tri"])
	var quer := Vector3.RIGHT; var hoch := quer.cross(dir).normalized()
	var px := 3.4 / 1080.0 / maxf(m.scale.x, 0.01)
	var tri: PackedInt32Array = netz["tri"]
	var n := 0
	var je := []
	var mitten := []
	for bn in ["hand_l", "hand_r"]:
		var b := sk.find_bone(bn)
		if b < 0: continue
		var mitte: Vector3 = (_posen[b] as Transform3D).origin
		mitten.append([bn, sk.global_transform * mitte])
		var rs := {}
		var stueck := {}
		for iy in range(-HALB, HALB + 1):
			for ix in range(-HALB, HALB + 1):
				var von := mitte + quer * (ix * px) + hoch * (iy * px) - dir
				var alle := _alle(V, netz, g, von, dir, 2.0)
				if alle.is_empty(): continue
				var t: int = alle[0][1]
				var i0: int = tri[t]
				if not kleid[netz["lage"][i0]]: continue
				var fn := (V[tri[t + 1]] - V[i0]).cross(V[tri[t + 2]] - V[i0])
				if fn.dot(dir) > 0.0: continue   # Vorderseite (Wicklung der Kaufnetze: vorn zeigt längs des Blicks)
				var an_hand := false
				for e in alle:
					var tt: int = e[1]
					if not kleid[netz["lage"][tri[tt]]] and hand[tri[tt]] == 1: an_hand = true; break
				if not an_hand: continue
				rs[Vector2i(ix, iy)] = true
				var ln: String = netz["lname"][netz["lage"][i0]]
				stueck[ln] = stueck.get(ln, 0) + 1
		var nb := 0
		for q in rs:
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if rs.has(q + o):
					nb += 1
					break
		n += nb
		je.append("%s %d%s" % [bn, nb, (" " + str(stueck)) if nb > 0 else ""])
	ergebnis[name] = n
	if bild_an: await _farbe(name, m, mitten)
	print("GUERTEL2032 %s: %d Bildpunkte Kleid-Innenseite an der Hand (%s)" % [name, n, ", ".join(je)])
	m.queue_free()
	await process_frame

# Bühne: Spielsonne (Licht, Mittag, Schatten wie im Spiel), ohne Stimmungsfläche, Tonemapping linear (Durchgänge vergleichbar);
# Kamera orthogonal wie die Spielkamera (3,4 m auf 1080 Punkte Breite, 30 Grad von oben, von vorn)
func _buehne() -> void:
	var licht := Licht.new()
	root.add_child(licht)
	licht.setze_stand(Licht.Stand.MITTAG)
	licht.stelle(0.0)
	for c in licht.get_children():
		if c is CanvasLayer: (c as CanvasLayer).visible = false
	licht.env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	licht.env.adjustment_enabled = false
	licht.env.glow_enabled = false
	licht.env.background_color = Color(0, 0, 0)
	licht.set_process(false)
	kamera = Camera3D.new()
	kamera.projection = Camera3D.PROJECTION_ORTHOGONAL
	kamera.keep_aspect = Camera3D.KEEP_WIDTH
	kamera.size = 3.4
	kamera.near = 0.05
	kamera.far = 30.0
	root.add_child(kamera)
	kamera.current = true
	# Messshader: der Spielshader (Ecken gleich), am Ende von fragment() je nach mess2032: 1 Bildfarbe, 2 Maske Kleid, 3 Maske sonst
	var code: String = (load("res://shader/toon.gdshader") as Shader).code
	var li := code.find("void light()")
	var zu := code.rfind("}", li)
	code = code.substr(0, zu) + "\tif (mess2032 > 0.5) { vec3 a = ALBEDO; ALBEDO = vec3(0.0); EMISSION = mess2032 < 1.5 ? a : (mess2032 < 2.5 ? (FRONT_FACING ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 1.0, 0.0)) : vec3(0.0, 1.0, 0.0)); }\n" + code.substr(zu)
	code = code.replace("void vertex()", "uniform float mess2032 = 0.0;\nvoid vertex()")
	mess_shader = Shader.new()
	mess_shader.code = code

func _zeichne() -> Image:
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	return root.get_texture().get_image()

# gezeichnete Farbe der Kleid-Innenseite um die Handgelenke gegen die Kleid-Vorderseite (UMKREIS2032)
func _farbe(name: String, m: Node3D, mitten: Array) -> void:
	var dir := Vector3(0, -sin(deg_to_rad(NEIGUNG)), -cos(deg_to_rad(NEIGUNG)))
	var ziel := m.global_position + Vector3(0, 1.0 * m.scale.y, 0)
	kamera.look_at_from_position(ziel - dir * 8.0, ziel, Vector3.UP)
	var spiel := await _zeichne()
	var mats := []   # [Material, ist Kleid]
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var me := mi as MeshInstance3D
		for i in me.mesh.get_surface_count():
			var sm := me.get_active_material(i) as ShaderMaterial
			if sm == null: continue
			sm.shader = mess_shader
			mats.append([sm, String(me.name).begins_with("Kleid")])
	for x in mats: (x[0] as ShaderMaterial).set_shader_parameter("mess2032", 2.0 if x[1] else 3.0)
	var maske := await _zeichne()
	for x in mats: (x[0] as ShaderMaterial).set_shader_parameter("mess2032", 1.0)
	var farbe := await _zeichne()
	if spiel == null or maske == null or farbe == null:
		print("UMKREIS2032 %s: FEHLT Bild" % name)
		umkreis[name] = 999
		return
	var w := spiel.get_width(); var h := spiel.get_height()
	var felder := []   # [Name, Mitte im Bild]
	for e in mitten: felder.append([e[0], kamera.unproject_position(e[1])])
	var licht_von := func(x: int, y: int) -> Vector3:
		var c := spiel.get_pixel(x, y); var a := farbe.get_pixel(x, y)
		return Vector3(c.r / maxf(a.r, 0.03), c.g / maxf(a.g, 0.03), c.b / maxf(a.b, 0.03))
	var art := func(x: int, y: int) -> int:   # 1 Kleid vorn, 2 Kleid innen, 0 sonst
		var k := maske.get_pixel(x, y)
		if k.b > 0.6 and k.r < 0.35 and k.g < 0.35: return 1
		if k.r > 0.6 and k.g > 0.6 and k.b < 0.35: return 2
		return 0
	var vorn := [[], [], []]
	for f in felder:
		var p: Vector2 = f[1]
		for iy in range(-HALB, HALB + 1):
			for ix in range(-HALB, HALB + 1):
				var x := int(p.x) + ix; var y := int(p.y) + iy
				if x < 0 or y < 0 or x >= w or y >= h or art.call(x, y) != 1: continue
				var a := farbe.get_pixel(x, y)
				if a.r < 0.03 or a.g < 0.03 or a.b < 0.03: continue
				var l: Vector3 = licht_von.call(x, y)
				for k in 3: vorn[k].append(l[k])
	var bezug := Vector3.ONE
	for k in 3:
		if vorn[k].size() >= 10:
			vorn[k].sort()
			bezug[k] = vorn[k][vorn[k].size() / 2]
	var summe := 0
	var je := []
	for f in felder:
		var p: Vector2 = f[1]
		var ab := {}
		var innen := 0
		for iy in range(-HALB, HALB + 1):
			for ix in range(-HALB, HALB + 1):
				var x := int(p.x) + ix; var y := int(p.y) + iy
				if x < 0 or y < 0 or x >= w or y >= h or art.call(x, y) != 2: continue
				innen += 1
				var a := farbe.get_pixel(x, y)
				var l: Vector3 = licht_von.call(x, y)
				var d := 0.0
				for k in 3:
					if a[k] >= 0.03: d = maxf(d, absf(l[k] / maxf(bezug[k], 0.01) - 1.0))
				if d > ABWEICH: ab[Vector2i(ix, iy)] = true
		var nb := 0
		for q in ab:
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if ab.has(q + o):
					nb += 1
					break
		summe += nb
		je.append("%s %d von %d innen" % [f[0], nb, innen])
	umkreis[name] = summe
	print("UMKREIS2032 %s: %d Bildpunkte andersfarbige Kleid-Innenseite im Umkreis der Hand (%s; Bezug vorn %.2f/%.2f/%.2f aus %d)" % [name, summe, ", ".join(je), bezug.x, bezug.y, bezug.z, vorn[0].size()])

# alle Treffer längs dir (alle Lagen, beide Seiten), nach Abstand -> [[Abstand, Dreieck], ...]
func _alle(V: PackedVector3Array, netz: Dictionary, g: Dictionary, von: Vector3, dir: Vector3, weit: float) -> Array:
	var tri: PackedInt32Array = netz["tri"]
	var res := []
	var bis := von + dir * weit
	var gesehen := {}
	for q in int(weit / ZELLE) + 2:
		var c := _zelle(von + dir * (float(q) * ZELLE))
		for x in range(c.x - 1, c.x + 2):
			for y in range(c.y - 1, c.y + 2):
				for z in range(c.z - 1, c.z + 2):
					var k := Vector3i(x, y, z)
					if not g.has(k): continue
					for t in g[k]:
						if gesehen.has(t): continue
						gesehen[t] = true
						var hit = Geometry3D.segment_intersects_triangle(von, bis, V[tri[t]], V[tri[t + 1]], V[tri[t + 2]])
						if hit != null: res.append([von.distance_to(hit), t])
	res.sort_custom(func(a, b): return a[0] < b[0])
	return res

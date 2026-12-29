class_name Wandfackeln
extends RefCounted
# Dunkle Fackeln an der Höhlenwand, die der Held selbst anzündet (Chef 28.12., Daumen 454514324). Einmal angezündet, brennen sie
# weiter: Merker je Fackel im Spielstand. Licht, Flamme und Schatten sind die der festen Höhlenfackeln (raumlicht.gd „fackel“); Halter,
# Flamme und Licht gehen mit der hohen Wand. Zahlen und Orte daten/wandfackeln.json; Knopf, Bewegung und Speichern in spiel.gd.

const DATEI := "res://daten/wandfackeln.json"
static var _daten := {}

static func daten() -> Dictionary:
	if _daten.is_empty(): _daten = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	return _daten

## [karte] ohne Typ in an, brennt und brennende: der Klang hört auch auf Probekarten (klang.gd feuer_weit ebenso)
static func an(karte) -> Array: return daten()["orte"].get(karte.id, [])
static func kachel(a: Array) -> Vector2i: return Vector2i(int(a[0]), int(a[1]))
static func merker(f: Dictionary) -> String: return "wandfackel_" + String(f["id"])
static func brennt(karte, f: Dictionary) -> bool: return karte.flaggen.has(merker(f))

## die Fackel an Wandkachel [wand], von [vor] aus zu erreichen, dunkel (anzünden) oder brennend (löschen); {} ohne
static func bei(karte: Karte, wand: Vector2i, vor: Vector2i) -> Dictionary:
	for f: Dictionary in an(karte):
		if kachel(f["wand"]) == wand and kachel(f["vor"]) == vor: return f
	return {}

## wie bei, nur die dunkle
static func dunkel(karte: Karte, wand: Vector2i, vor: Vector2i) -> Dictionary:
	var f := bei(karte, wand, vor)
	return {} if f.is_empty() or brennt(karte, f) else f

## Steht, wer bei [p] steht, im Schein einer angezündeten Wandfackel? So weit, wie Boden und Figur sichtbar hell sind (schein), nicht durch Fels
static func im_schein(karte: Karte, p: Vector3) -> bool:
	for vor: Vector2i in brennende(karte):
		var von := karte.kachel_pos(vor)
		if Vector2(p.x - von.x, p.z - von.z).length() / Karte.TS <= float(daten()["schein"]) and not Schleichen.verdeckt(karte, von, p): return true
	return false

## Kacheln vor den brennenden Fackeln (klang.gd: Knistern)
static func brennende(karte) -> Array:
	return an(karte).filter(func(f: Dictionary) -> bool: return brennt(karte, f)).map(func(f: Dictionary) -> Vector2i: return kachel(f["vor"]))

## Halter an jede Wandfackel der Karte, die brennenden mit Flamme und Licht (beim Betreten)
static func baue(g: Gebiet) -> void:
	if g.raumlicht == null: return
	for f: Dictionary in an(g.karte):
		var h := _halter(g, f)
		if h != null and brennt(g.karte, f): entfache(g, f, false)
	entlaste(g)

static func halter(g: Gebiet, f: Dictionary) -> Node3D: return g.get_node_or_null("Wandfackel_" + String(f["id"])) as Node3D

static func flamme_ort(g: Gebiet, f: Dictionary) -> Vector3:
	var h := halter(g, f)
	return h.transform * _v(daten()["flamme"]) if h else Vector3.INF

## Höhe des Felsfußes vor dem Halter, [weit] m (waagerecht) vom Docht weg: der Boden steigt zur Wand hin an (gemessen in _halter)
static func boden(weit: float, g: Gebiet, f: Dictionary) -> float:
	var h := halter(g, f)
	var hoch: PackedFloat32Array = h.get_meta("boden", PackedFloat32Array()) if h else PackedFloat32Array()
	return 0.0 if hoch.is_empty() else hoch[clampi(roundi(weit / BODEN_SCHRITT), 0, hoch.size() - 1)]

const BODEN_SCHRITT := 0.05

static func _boden(g: Gebiet, h: Node3D, wand: MeshInstance3D) -> PackedFloat32Array:
	var netze: Array = [wand] + g.find_children("Grund_*", "MeshInstance3D", true, false)
	var docht := h.transform * _v(daten()["flamme"])
	var r := PackedFloat32Array()
	for i in int(Karte.TS / BODEN_SCHRITT):
		var p := docht + h.basis.z * i * BODEN_SCHRITT
		var y := 0.0
		for m: MeshInstance3D in netze:
			var lage := HeldFigur.im_raum(g, m).affine_inverse()
			var von := lage * Vector3(p.x, daten()["hoehe"], p.z)
			var bis := lage * Vector3(p.x, 0.0, p.z)
			if m.mesh == null or m.mesh.get_aabb().intersects_segment(von, bis) == null: continue
			var t := m.mesh.generate_triangle_mesh().intersect_segment(von, bis)
			if not t.is_empty(): y = maxf(y, (lage.affine_inverse() * (t["position"] as Vector3)).y)
		r.append(y)
	return r

static func _v(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])

static func _halter(g: Gebiet, f: Dictionary) -> Node3D:
	var wand := kachel(f["wand"])
	var vor := kachel(f["vor"])
	var n := Vector3(vor.x - wand.x, 0, vor.y - wand.y)
	var von: Vector3 = g.karte.kachel_pos(vor)
	von.y = daten()["hoehe"]
	var treffer := {}
	var an_der: Node3D
	for w: Array in g.raumlicht.waende:     # Felsfläche und Wandstück hinter der Fackel; das Relief baut Blender je Bau
		var m := w[0] as MeshInstance3D
		if m == null or (w[3] as Vector3).dot(n) < 0.9: continue
		var lage: Transform3D = g.global_transform.affine_inverse() * m.global_transform if m.is_inside_tree() else m.transform
		if (lage * m.mesh.get_aabb()).intersects_segment(von, von - n * Karte.TS * 1.5) == null: continue
		var t := m.mesh.generate_triangle_mesh().intersect_ray(lage.affine_inverse() * von, lage.basis.inverse() * -n)
		if t.is_empty(): continue
		var p: Vector3 = lage * (t["position"] as Vector3)
		if treffer.is_empty() or von.distance_to(p) < von.distance_to(treffer["p"]): treffer = {"p": p}; an_der = m
	if treffer.is_empty(): return null
	var h := (load(daten()["halter"]) as PackedScene).instantiate() as Node3D
	h.name = "Wandfackel_" + String(f["id"])
	h.basis = Basis(Vector3.UP, atan2(n.x, n.z))
	h.position = treffer["p"]
	h.set_meta("wand", String(an_der.name))
	h.set_meta("boden", _boden(g, h, an_der as MeshInstance3D))
	g.add_child(h)
	Gebiet.male(h, null)
	_dunkles_eisen(h)
	for m: MeshInstance3D in h.find_children("*", "MeshInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF     # sonst steht sein Schatten groß an der Wand
	_an_wand(g.raumlicht, String(an_der.name), [h])
	# die niedrigen Fassungen der Nachbarwände ragen hier als Sims aus dem Fels in den Raum: sie würfen unter der Fackel ein schwarzes Band
	# auf den Boden, schnitten dem Helden, der zum Anzünden herantritt, in 0,4 m Höhe die Beine ab und zögen eine Tuschelinie über die Wand.
	# Darum ohne Bild und Schatten; den Schatten wirft schon die hohe Fassung (raumlicht.gd schattenfels)
	var fuss := Vector3(h.position.x, float(daten()["sims_m"]), h.position.z)
	for w: Array in g.raumlicht.waende:
		var tief := w[1] as MeshInstance3D
		if tief == null or (w[3] as Vector3).dot(n) > 0.9 or not (tief.transform * tief.mesh.get_aabb()).has_point(fuss): continue
		tief.layers = 0
		tief.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return h

## Halter und Bänder matt und dunkel (daten „eisen“): neben der Flamme wurden sie fast weiß, der Chef will die Fackeln unauffällig
static func _dunkles_eisen(h: Node3D) -> void:
	for m: MeshInstance3D in h.find_children("*", "MeshInstance3D", true, false):
		for i: int in m.mesh.get_surface_count():
			var stoff := m.mesh.surface_get_material(i)
			if stoff and stoff.resource_name == "eisen": (m.get_surface_override_material(i) as ShaderMaterial).set_shader_parameter("toenung", Vector3.ONE * float(daten()["eisen"]))

static func _an_wand(r: Raumlicht, wand: String, teile: Array) -> void: r.an_wand[wand] = r.an_wand.get(wand, []) + teile

## Flamme und Licht an den Halter; [springt] = eben angezündet, beide wachsen
static func entfache(g: Gebiet, f: Dictionary, springt: bool) -> void:
	var h := halter(g, f)
	if h == null: return
	_weg(g, h)     # sie erlischt noch und wird schon wieder angezündet
	var l: Dictionary = daten()["licht"]
	var p := flamme_ort(g, f)
	var q: Vector3 = p + h.basis.z * float(l["vor_m"]) + Vector3(0, l["ueber_m"], 0)
	var r := g.raumlicht
	r.licht({"art": "fackel", "pos": [q.x, -q.z, q.y], "reich": l["reich"], "kraft": l["kraft"], "flammen": [[p.x, -p.z, p.y]], "wand": h.get_meta("wand")})
	var feuer: Array = r.feuer[-1]
	(feuer[0] as Node3D).set_meta("vor_wand", h.basis.z)
	h.set_meta("brand", {"feuer": feuer, "flamme": r.flammen[-1], "voll": feuer[1], "gross": (r.flammen[-1][0] as Node3D).scale})
	if not springt: return
	entlaste(g)
	(feuer[0] as OmniLight3D).light_energy = 0.0
	_stark(0.0, h)
	_blende(g, h, 0.0, 1.0, "anspringen_s").set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Flamme und Licht gehen weich aus, dann sind sie weg; der Halter bleibt
static func loesche(g: Gebiet, f: Dictionary) -> void:
	var h := halter(g, f)
	if h == null or not h.has_meta("brand"): return
	var b: Dictionary = h.get_meta("brand")
	var t := _blende(g, h, float(b["feuer"][1]) / float(b["voll"]), 0.0, "erloeschen_s")
	t.set_trans(Tween.TRANS_SINE)
	t.finished.connect(_weg.bind(g, h))

static func _blende(g: Gebiet, h: Node3D, von: float, bis: float, dauer: String) -> Tween:
	var b: Dictionary = h.get_meta("brand")
	if b.has("tween"): (b["tween"] as Tween).kill()
	var t := g.create_tween()
	b["tween"] = t
	t.tween_method(_stark.bind(h), von, bis, float(daten()[dauer]))
	return t

static func _stark(k: float, h: Node3D) -> void:
	var b: Dictionary = h.get_meta("brand")
	b["feuer"][1] = float(b["voll"]) * k
	(b["flamme"][0] as Node3D).scale = (b["gross"] as Vector3) * maxf(k, 0.05)

static func _weg(g: Gebiet, h: Node3D) -> void:
	if not h.has_meta("brand"): return
	var b: Dictionary = h.get_meta("brand")
	h.remove_meta("brand")
	if b.has("tween"): (b["tween"] as Tween).kill()
	var r := g.raumlicht
	r.feuer.erase(b["feuer"])
	r.flammen.erase(b["flamme"])
	for n: Node in [b["feuer"][0], b["flamme"][0]]:
		(r.an_wand[h.get_meta("wand")] as Array).erase(n)
		r.remove_child(n)     # sofort weg: entlaste zählt sie nicht mehr
		n.queue_free()

## Höchstens acht Punktlichter je Netz (daten „flaeche“): Lichter, die ein überladenes Netz nicht erreichen, lassen es aus. Zu sehen ist
## davon nichts, nur fällt kein nahes Licht mehr weg
static func entlaste(g: Gebiet) -> void:
	var z: Dictionary = daten()["flaeche"]
	var lichter: Array = g.raumlicht.find_children("*", "OmniLight3D", true, false)
	var ebenen: Array = z["ebenen"].duplicate()
	var eigene := 0     # von vorn: nach Löschen und neuem Anzünden sind womöglich andere Netze überladen
	for n: int in ebenen: eigene |= 1 << (n - 1)
	for l: OmniLight3D in lichter: l.light_cull_mask |= eigene
	for m: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false):
		if m.has_meta("ebene"):
			m.layers = m.get_meta("ebene")
			m.remove_meta("ebene")
		if m.mesh == null or m.layers == 0 or m.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY or m.layers == Gebiet.BODEN_SCHICHT: continue
		var kasten := m.global_transform * m.get_aabb()
		var nah := lichter.filter(func(l: OmniLight3D) -> bool: return _erreicht(l, kasten))
		if nah.size() <= int(z["fest_hoechstens"]) or ebenen.is_empty(): continue
		var ebene := 1 << (int(ebenen.pop_front()) - 1)
		m.set_meta("ebene", m.layers)
		m.layers = ebene
		var ecken := m.global_transform * m.mesh.get_faces()
		for l: OmniLight3D in nah:
			var trifft := false
			if not _hinter(l, kasten):
				for i: int in range(0, ecken.size(), 3):
					if _erreicht(l, AABB(ecken[i], Vector3.ZERO).expand(ecken[i + 1]).expand(ecken[i + 2])): trifft = true; break
			l.light_cull_mask = l.light_cull_mask | ebene if trifft else l.light_cull_mask & ~ebene

static func _erreicht(l: OmniLight3D, k: AABB) -> bool:
	return l.global_position.distance_to(l.global_position.clamp(k.position, k.end)) < l.omni_range

## liegt der ganze Kasten hinter der Wand, an der die Fackel hängt?
static func _hinter(l: OmniLight3D, k: AABB) -> bool:
	if not l.has_meta("vor_wand"): return false
	var n: Vector3 = l.get_meta("vor_wand")
	return (k.get_support(n) - l.global_position).dot(n) < -float(daten()["licht"]["vor_m"]) - (_v(daten()["flamme"]) as Vector3).z

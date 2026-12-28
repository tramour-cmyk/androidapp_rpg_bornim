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

static func an(karte: Karte) -> Array: return daten()["orte"].get(karte.id, [])
static func kachel(a: Array) -> Vector2i: return Vector2i(int(a[0]), int(a[1]))
static func merker(f: Dictionary) -> String: return "wandfackel_" + String(f["id"])
static func brennt(karte: Karte, f: Dictionary) -> bool: return karte.flaggen.has(merker(f))

## die dunkle Fackel an Wandkachel [wand], von [vor] aus zu erreichen; {} ohne
static func dunkel(karte: Karte, wand: Vector2i, vor: Vector2i) -> Dictionary:
	for f: Dictionary in an(karte):
		if kachel(f["wand"]) == wand and kachel(f["vor"]) == vor and not brennt(karte, f): return f
	return {}

## Kacheln vor den brennenden Fackeln (klang.gd: Knistern)
static func brennende(karte: Karte) -> Array:
	return an(karte).filter(func(f: Dictionary) -> bool: return brennt(karte, f)).map(func(f: Dictionary) -> Vector2i: return kachel(f["vor"]))

## Halter an jede Wandfackel der Karte, die brennenden mit Flamme und Licht (beim Betreten)
static func baue(g: Gebiet) -> void:
	if g.raumlicht == null: return
	for f: Dictionary in an(g.karte):
		var h := _halter(g, f)
		if h != null and brennt(g.karte, f): entfache(g, f, false)

static func halter(g: Gebiet, f: Dictionary) -> Node3D: return g.get_node_or_null("Wandfackel_" + String(f["id"])) as Node3D

static func flamme_ort(g: Gebiet, f: Dictionary) -> Vector3:
	var h := halter(g, f)
	return h.transform * _v(daten()["flamme"]) if h else Vector3.INF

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
	g.add_child(h)
	Gebiet.male(h, null)
	for m: MeshInstance3D in h.find_children("*", "MeshInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF     # sonst steht sein Schatten groß an der Wand
	_an_wand(g.raumlicht, String(an_der.name), [h])
	# die niedrige Fassung der Wand ragt als Sims in den Raum und würfe unter der Fackel ein schwarzes Band auf den Boden; den Schatten der
	# Wand wirft schon ihre hohe Fassung (raumlicht.gd schattenfels)
	var fuss := Vector3(h.position.x, 0, h.position.z)
	for w: Array in g.raumlicht.waende:
		var tief := w[1] as MeshInstance3D
		if tief and (tief.transform * tief.mesh.get_aabb()).intersects_segment(fuss + Vector3.UP * float(daten()["hoehe"]), fuss + n * Karte.TS) != null: tief.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return h

static func _an_wand(r: Raumlicht, wand: String, teile: Array) -> void: r.an_wand[wand] = r.an_wand.get(wand, []) + teile

## Flamme und Licht an den Halter; [springt] = eben angezündet, beide wachsen
static func entfache(g: Gebiet, f: Dictionary, springt: bool) -> void:
	var h := halter(g, f)
	if h == null: return
	var l: Dictionary = daten()["licht"]
	var p := flamme_ort(g, f)
	var q: Vector3 = p + h.basis.z * float(l["vor_m"]) + Vector3(0, l["ueber_m"], 0)
	var r := g.raumlicht
	r.licht({"art": "fackel", "pos": [q.x, -q.z, q.y], "reich": l["reich"], "kraft": l["kraft"], "flammen": [[p.x, -p.z, p.y]], "wand": h.get_meta("wand")})
	if not springt: return
	var feuer: Array = r.feuer[-1]
	var kern: Node3D = r.flammen[-1][0]
	var voll: float = feuer[1]
	var gross := kern.scale
	var wachse := func(k: float) -> void:
		feuer[1] = voll * k
		kern.scale = gross * maxf(k, 0.05)
	(feuer[0] as OmniLight3D).light_energy = 0.0
	wachse.call(0.0)
	g.create_tween().tween_method(wachse, 0.0, 1.0, daten()["anspringen_s"]).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

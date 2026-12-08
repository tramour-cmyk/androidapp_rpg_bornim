class_name Reifen
extends Node3D
# 4.3 Leute am Markt (Chef 07.12., LISTE-IDEEN „Dorfbewohner mit Taetigkeit“: Junge mit Reifen): Pims Eisenreifen und Haselstock,
# Eigenbau (in keinem Pack, geprueft 07.12.). Masse und Farben in karten.json „taetigkeiten“.reifen „ding“. Der Reifen rollt vor ihm,
# solange er laeuft, und der Stock treibt ihn oben an; haelt er, kippt der Reifen um (Bewegung aufheben: er hebt ihn auf) oder er
# faengt ihn mit der Linken. Jeder Wechsel gleitet in „wechsel_s“ in die neue Lage (Kippen, Aufheben, Loslaufen).

var p: Leute
var d: Dictionary
var ring: MeshInstance3D
var stock: MeshInstance3D
var sk: Skeleton3D
var hand_r := -1
var hand_l := -1
var lage := ""                         # rollt, liegt, hand
var von := Transform3D()
var t := 1.0                           # Wechsel 0..1
var dreh := 0.0                        # rad, gerollt
var liegt_bei := Transform3D()
var schlag := 0.0                      # s bis zum naechsten Stockschlag


static func baue(person: Leute, dd: Dictionary) -> Reifen:
	var r := Reifen.new()
	r.p = person
	r.d = dd
	r.name = "Reifen"
	r.top_level = true
	r.sk = Gebiet.finde(person.modell, "Skeleton3D") as Skeleton3D if person.modell else null
	if r.sk:
		r.hand_r = r.sk.find_bone(String(dd.get("hand_r", "hand_r")))
		r.hand_l = r.sk.find_bone(String(dd.get("hand_l", "hand_l")))
	var tm := TorusMesh.new()
	var rad := float(dd["radius_m"])
	tm.outer_radius = rad
	tm.inner_radius = rad - float(dd["dicke_m"])
	tm.rings = int(dd.get("ringe", 32))
	tm.ring_segments = 6
	tm.material = farbe(String(dd["farbe_reifen"]))
	r.ring = MeshInstance3D.new()
	r.ring.mesh = tm
	r.ring.top_level = true
	r.add_child(r.ring)
	var cm := CylinderMesh.new()
	cm.top_radius = float(dd["stock_dicke_m"]) * 0.5
	cm.bottom_radius = cm.top_radius * 0.8
	cm.height = float(dd["stock_m"])
	cm.radial_segments = 6
	cm.rings = 1
	cm.material = farbe(String(dd["farbe_stock"]))
	r.stock = MeshInstance3D.new()
	r.stock.mesh = cm
	r.stock.top_level = true
	r.add_child(r.stock)
	Gebiet.male(r, null, 2, person.mats)
	person.add_child(r)
	if person.anim: person.anim.mixer_applied.connect(r.richte)
	return r


static func farbe(html: String) -> StandardMaterial3D:
	var im := Image.create(1, 1, false, Image.FORMAT_RGB8)
	im.fill(Color.html(html))
	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(im)
	return m


func hand(b: int) -> Vector3:
	if sk == null or b < 0: return p.global_position + Vector3.UP
	return (sk.global_transform * sk.get_bone_global_pose(b)).origin


# Lage jetzt: rollt (laeuft), liegt (umgekippt, bis er ihn im Aufheben greift), sonst in der Linken
func soll_lage() -> String:
	if p.ziel.x >= 0: return "rollt"
	var auf := String(d.get("aufheben", ""))
	if p.anim and p.anim.current_animation == auf and p.anim.current_animation_position < p.anim.current_animation_length * float(d["greift_anteil"]): return "liegt"
	if p.pause == auf and (p.anim == null or p.anim.current_animation != auf): return "liegt"   # Ueberblendung noch nicht dort
	return "hand"


func richte() -> void:
	if not is_inside_tree(): return
	var dt := get_process_delta_time()
	var rad := float(d["radius_m"])
	var vorn := p.global_basis.z.normalized()
	var rechts := -p.global_basis.x.normalized()      # die Figur blickt nach +Z, ihre Rechte ist -X
	var boden := p.global_position.y
	var neu := soll_lage()
	if neu != lage:
		if lage == "rollt" and neu == "liegt":
			# kippt dort, wo er gerade rollt, zur Seite um
			var o := ring.global_position
			liegt_bei = Transform3D(Basis.IDENTITY, Vector3(o.x, boden + float(d["dicke_m"]), o.z))
		elif neu == "liegt":
			liegt_bei = Transform3D(Basis.IDENTITY, p.global_position + vorn * float(d["vor_m"]) + Vector3.UP * float(d["dicke_m"]))
		t = 0.0 if lage != "" else 1.0   # beim Bau gleich in der Lage
		lage = neu
		von = ring.global_transform
	var ziel: Transform3D
	var stock_ziel: Vector3
	var hr := hand(hand_r)
	if lage == "rollt":
		dreh -= p.tempo_jetzt * dt / rad
		var mitte := p.global_position + vorn * float(d["vor_m"]) + rechts * float(d["seite_m"]) + Vector3.UP * rad
		# Torus liegt in XZ (Achse Y): Achse quer zur Laufrichtung, gerollt um die Achse, leicht wackelnd
		var wackeln := deg_to_rad(float(d["wackeln_grad"])) * sin(dreh * 0.5)
		ziel = Transform3D(Basis(rechts, dreh) * Basis(vorn, wackeln) * achse_quer(vorn, rechts), mitte)
		stock_ziel = mitte + Vector3.UP * rad * 0.85 - vorn * rad * 0.45   # oben hinten am Reifen
		schlag -= dt
		if schlag <= 0.0:
			var s: Array = d["schlag_s"]
			schlag = randf_range(float(s[0]), float(s[1]))
			var k := get_node_or_null("/root/Klang")
			var kl: Array = d.get("schlag_klang", [])
			if k and kl.size() >= 3 and t >= 1.0: k.laut_bei(String(kl[0]), float(kl[1]), mitte, float(kl[2]))
	elif lage == "liegt":
		ziel = liegt_bei
		stock_ziel = hr + Vector3.DOWN * float(d["stock_m"])
	else:
		var hl := hand(hand_l)
		ziel = Transform3D(achse_quer(vorn, rechts), hl + Vector3.DOWN * rad * 0.92 + rechts * 0.02)
		stock_ziel = hr + (Vector3.DOWN * 0.9 + vorn * 0.3).normalized() * float(d["stock_m"])
	t = minf(1.0, t + dt / float(d["wechsel_s"]))
	var k2 := smoothstep(0.0, 1.0, t)
	ring.global_transform = Transform3D(von.basis.orthonormalized().slerp(ziel.basis.orthonormalized(), k2), von.origin.lerp(ziel.origin, k2)) if t < 1.0 else ziel
	# Stock: von der rechten Faust zum Ziel, so lang wie er ist
	var y := (stock_ziel - hr).normalized()
	if y.length() < 0.5: y = Vector3.DOWN
	var x := y.cross(vorn).normalized() if absf(y.dot(vorn)) < 0.95 else y.cross(rechts).normalized()
	stock.global_transform = Transform3D(Basis(x, y, x.cross(y)).orthonormalized(), hr + y * float(d["stock_m"]) * 0.5)


# Torus aufrecht, seine Achse (Y des Netzes) quer zur Laufrichtung
static func achse_quer(vorn: Vector3, rechts: Vector3) -> Basis:
	return Basis(vorn, rechts, vorn.cross(rechts)).orthonormalized()

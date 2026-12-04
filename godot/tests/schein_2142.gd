extends SceneTree
# 2142 (Prüfer Michael 2125, 30.11., 16:01: rotes Leuchten rechts an der Schulter des Helden in leute.png): Zustand wie bilder() vor
# leute.png (spiel.gd: fackel_neu(true, false), Held auf 16/17 Blick UP, Grundkamera NORD 45°, Neigung -30°). Gibt jedes sichtbare
# Teil am Helden aus, das selbst leuchtet (unshaded, additiv), und jedes Licht im Umkreis 1 m: Name, Art, Farbe, Lage zur Schulter,
# Seite im Bild, Tiefe zur Kamera. Rot: ein leuchtendes Teil liegt hinter dem Körper (von der Kamera aus), sein Träger (Stiel) auch,
# der Schein ragt aber über den Umriss hinaus (Licht ohne sichtbaren Träger).
# Aufruf: im Ordner godot --headless --path . -s res://tests/schein_2142.gd -> „SCHEIN2142 n Fehler“

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)

func _initialize() -> void: _lauf.call_deferred()

func farbe(n: Node) -> String:
	if n is Light3D: return "Licht " + str((n as Light3D).light_color)
	var g := n as GeometryInstance3D
	var m: Material = g.material_override
	if m is StandardMaterial3D: return "albedo " + str((m as StandardMaterial3D).albedo_color) + (" unshaded" if (m as StandardMaterial3D).shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED else "")
	if m is ShaderMaterial:
		var sm := m as ShaderMaterial
		return "%s aussen %s glanz %s" % [sm.shader.resource_path.get_file(), str(sm.get_shader_parameter("aussen")), str(sm.get_shader_parameter("glanz"))]
	return "-"

func leuchtet(n: Node) -> bool:
	if n is Light3D: return true
	if not n is GeometryInstance3D: return false
	var m: Material = (n as GeometryInstance3D).material_override
	if m is ShaderMaterial: return (m as ShaderMaterial).shader.resource_path.get_file() == "flamme.gdshader"
	if m is StandardMaterial3D: return (m as StandardMaterial3D).shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED
	return false

func sichtbar(n: Node3D) -> bool:
	return n.is_visible_in_tree()

func _lauf() -> void:
	Sprache.lade()
	var k := Karte.lade("village")
	var h := Held.new(k)
	root.add_child(h)
	var gb := Gebiet.new(k)
	root.add_child(gb)
	h.setze(Vector2i(16, 17), "UP")
	h.fackel_neu(true, false)
	var cam := Basis.from_euler(Vector3(deg_to_rad(-30.0), deg_to_rad(45.0), 0))   # kamera.gd NORD, neigung
	var zum_auge := cam.z   # Blick ist -z
	var kam := Camera3D.new()
	root.add_child(kam)
	kam.global_basis = cam
	kam.current = true
	for nk in [1.0, 0.0]:
		h.nacht(nk)
		for i in 60: h._process(1.0 / 30.0)
		var sk := Gebiet.finde(h.modell, "Skeleton3D") as Skeleton3D if h.modell else null
		if sk == null or h.fackel_teil == null:
			print("SCHEIN2142 0 Fehler, nicht geprüft: kein Heldmodell (daten/held, Kaufmodelle fehlen)"); quit(0); return
		var schulter := {}
		for b in sk.get_bone_count():
			var bn := sk.get_bone_name(b)
			if bn.to_lower().contains("sh") or bn.to_lower().contains("upperarm") or bn.to_lower().contains("clav"):
				schulter[bn] = sk.global_transform * sk.get_bone_global_pose(b).origin
		print("SCHEIN2142 nacht %.0f Schulterknochen %s" % [nk, str(schulter.keys())])
		var brust := h.global_position + Vector3(0, 1.3, 0)
		var traeger_vorn := false
		var schein_hinten: Array = []
		for n in h.find_children("*", "", true, false):
			if not (n is Node3D) or not leuchtet(n) or not sichtbar(n): continue
			var p: Vector3 = (n as Node3D).global_position
			if p.distance_to(brust) > 1.0 and not (n.get_parent() and n.get_parent().name == "Fackel"): continue
			var tiefe := (p - brust).dot(zum_auge)   # > 0 vor dem Körper (zur Kamera), < 0 dahinter
			var seite := (p - brust).dot(cam.x)       # > 0 rechts im Bild
			var nah := ""; var nd := 99.0
			for bn in schulter:
				var d: float = p.distance_to(schulter[bn])
				if d < nd: nd = d; nah = bn
			print("SCHEIN2142 nacht %.0f %s (%s) %s | %.2f m von %s | Bild %s %.2f m | %s Körper %.2f m" % [nk, n.get_path(), n.get_class(), farbe(n), nd, nah,
				"rechts" if seite > 0 else "links", absf(seite), "vor" if tiefe > 0 else "hinter", absf(tiefe)])
			if n is MeshInstance3D and (n as MeshInstance3D).mesh is QuadMesh:
				kam.global_position = h.global_position + Vector3(0, 1.2, 0) + zum_auge * 12.0
				var kp = ((n as MeshInstance3D).material_override as ShaderMaterial).get_shader_parameter("kraft")
				var kr: float = 1.0 if kp == null else float(kp)   # nie gesetzt: Standard 1,0
				print("SCHEIN2142 nacht %.0f Schein kraft %.2f" % [nk, kr])
				if kr < 0.05: continue   # ausgeblendet (2142 b)
			if n is MeshInstance3D and (n as MeshInstance3D).mesh is QuadMesh and tiefe < 0:
				schein_hinten.append("%s %.2f m hinter dem Körper, Bild %s, Fläche %s" % [n.name, -tiefe, "rechts" if seite > 0 else "links", str(((n as MeshInstance3D).mesh as QuadMesh).size)])
		var naechstes := 99.0
		for l in gb.find_children("*", "Light3D", true, false):
			var d: float = (l as Node3D).global_position.distance_to(brust)
			naechstes = minf(naechstes, d)
			if d <= 1.0: print("SCHEIN2142 nacht %.0f Ortslicht %s %s %.2f m" % [nk, l.get_path(), farbe(l), d])
		print("SCHEIN2142 nacht %.0f nächstes Ortslicht %.2f m vom Helden (%d Lichter im Gebiet)" % [nk, naechstes, gb.find_children("*", "Light3D", true, false).size()])
		var f := h.fackel_teil
		var stiel := f.get_child(0) as Node3D
		traeger_vorn = (stiel.global_position - brust).dot(zum_auge) > 0
		print("SCHEIN2142 nacht %.0f Stiel %s Körper, Fackel sichtbar %s" % [nk, "vor" if traeger_vorn else "hinter", f.is_visible_in_tree()])
		pruefe(schein_hinten.is_empty() or traeger_vorn, "nacht %.0f: Schein ohne sichtbaren Träger: %s" % [nk, ", ".join(schein_hinten)])
	h.rotation.y = atan2(zum_auge.x, zum_auge.z)
	h.nacht(1.0)
	for i in 30: h._process(1.0 / 30.0)
	var sch := h.fackel_teil.flamme.get_child(h.fackel_teil.flamme.get_child_count() - 1) as MeshInstance3D
	var kq = (sch.material_override as ShaderMaterial).get_shader_parameter("kraft")
	var kv: float = 1.0 if kq == null else float(kq)
	print("SCHEIN2142 zur Kamera: Schein kraft %.2f" % kv)
	pruefe(kv > 0.95, "zur Kamera: Schein ausgeblendet (%.2f), Flamme sichtbar" % kv)
	print("SCHEIN2142 %d Fehler" % fehler)
	quit(fehler)

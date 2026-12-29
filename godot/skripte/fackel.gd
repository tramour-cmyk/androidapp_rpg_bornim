class_name Fackel
extends Node3D
# 1140 (Chef 13.11., 14:26, Höhle: „eine Fackel ausgerüstet, die sah ich aber nicht an meinem Avatar … im Spiel in der Hand, aber
# nicht im Rahmen der Ausrüstung“): eine Fackel für Welt, Ausrüstung und Kampfort (999.1), bisher nur in held.gd gebaut. Stiel,
# Pechkopf, Flamme (flamme.gdshader) und Licht wie held.gd Runde 5 bis 5c; richte() hält den Stiel in der linken Faust halb
# aufgerichtet und die Flamme aufrecht. Alt: HeroFigure.kt torch (die Fackel am Helden auch im Menü).
# Welt: held.gd baut sie mit an() und ruft richte() nach jedem Schritt (Tempo, Zeit vom Helden). Menü und Kampfort: selbst = true,
# die Fackel richtet sich jedes Bild selbst und flackert im eigenen Takt.

const VOR := 0.25   # Licht 25 cm vor der Flamme in Blickrichtung (held.gd FACKEL_VOR)
const ZULETZT := 1000.0   # weiter als jede Sichtweite der Karte: im selben Rang als Letzte gezeichnet

static var nach_shader: Shader   # flamme.gdshader, nur wo eine durchsichtige Wand schon gemalt hat
static var nach_deckung: Shader   # flamme_deckung.gdshader, ebenso

var flamme: MeshInstance3D
var licht: OmniLight3D
var koerper: Node3D          # wessen Blickrichtung die Fackel folgt (der Held oder seine Figur)
var knochen := ""
var griff := Vector3.ZERO    # Knochenraum der Faust (HeldFigur.faust, held-info.json faust_L)
var achse := Vector3.ZERO
var tempo := 0.0             # m/s: die Flamme weht beim Laufen nach hinten
var zeit := 0.0
var selbst := false          # Menü, Kampfort: eigener Takt in _process
var kraft := 1.0             # Lichtstärke ohne Flackern (Welt: held.gd fackel_kraft)

## baut die Fackel an die Faust [kn] von [sk]: BoneAttachment3D mit Knoten „Fackel“ darunter; gibt die Fackel zurück
static func an(sk: Skeleton3D, kn: String, gr: Vector3, ac: Vector3, wer: Node3D) -> Fackel:
	var ba := BoneAttachment3D.new()
	ba.bone_name = kn
	sk.add_child(ba)
	var f := Fackel.new()
	f.name = "Fackel"
	f.knochen = kn; f.griff = gr; f.achse = ac; f.koerper = wer
	ba.add_child(f)
	teile(f)
	# hinter einer durchsichtigen Wand (gebiet.gd kette, Rang 1 und 2, schreibt Tiefe) fehlte die Flamme mit Rang 100 ganz: in der Hand
	# Rang 0 und darin zuletzt, also nach Gras und Wasser (beide ohne Tiefe) und vor der Wand. Liegt das Durchsichtige dicht hinter ihr
	# (Laub am Helden), übermalte es sie: ein zweiter Durchgang danach malt sie nur dort nach (Schablone 3 der Wand, Tiefe geprüft)
	if nach_shader == null:
		nach_shader = Shader.new()
		nach_shader.code = (load("res://shader/flamme.gdshader") as Shader).code.replace("stencil_mode write, compare_always, 1;", "stencil_mode read, compare_equal, 3;")
	for k: MeshInstance3D in f.flamme.get_children():
		var m := k.material_override as ShaderMaterial
		var nach := m.duplicate() as ShaderMaterial   # Rang 100 wie bisher
		nach.shader = nach_shader
		m.render_priority = 0
		m.next_pass = nach
		k.sorting_offset = ZULETZT
	decke(f)
	return f

## nur in der Hand: hinter jeder Lage der Flamme dunkelt eine gleich geformte den Hintergrund ab (flamme_deckung.gdshader), damit sie vor
## hellem Stoff nicht verschwindet. Kind der Lage: die Kinder der Flamme zählen (fackel_1140), der Schein bleibt das letzte.
## Reihenfolge wie die Flamme (an): im selben Rang nach Gras und Wasser, aber vor jeder Lage der Flamme; hinter einer durchsichtigen
## Wand ebenso ein zweiter Durchgang, einen Rang vor dem der Flamme
static func decke(f: Fackel) -> void:
	var staerke: float = JSON.parse_string(FileAccess.get_file_as_string("res://daten/fackel.json"))["deckung"]
	if nach_deckung == null:
		nach_deckung = Shader.new()
		nach_deckung.code = (load("res://shader/flamme_deckung.gdshader") as Shader).code.replace("shader_type spatial;", "shader_type spatial;\nstencil_mode read, compare_equal, 3;")
	for k in f.flamme.get_child_count() - 1:
		var lage := f.flamme.get_child(k) as MeshInstance3D
		var vorn := lage.material_override as ShaderMaterial
		var m := ShaderMaterial.new()
		m.shader = load("res://shader/flamme_deckung.gdshader")
		m.render_priority = vorn.render_priority
		m.set_shader_parameter("deckung", staerke)
		for w in ["hoehe", "saat"]: m.set_shader_parameter(w, vorn.get_shader_parameter(w))
		var nach := m.duplicate() as ShaderMaterial
		nach.shader = nach_deckung
		nach.render_priority = (vorn.next_pass as ShaderMaterial).render_priority - 1
		m.next_pass = nach
		var d := MeshInstance3D.new()
		d.mesh = lage.mesh
		d.material_override = m
		d.sorting_offset = lage.sorting_offset * 0.5   # nach Gras und Wasser, vor jeder Lage der Flamme
		d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lage.add_child(d)

## Stiel, Pechkopf, Flamme und Licht unter f (Stiel längs +Y); auch für Garricks Abwehr (abwehr.gd, 531), die die Fackel selbst führt
static func teile(f: Fackel) -> void:
	var t: Node3D = f
	var stiel := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.022; cm.bottom_radius = 0.016; cm.height = 0.42
	stiel.mesh = cm
	var wm := Licht.matt(StandardMaterial3D.new())   # 2127
	wm.albedo_color = Color(0.42, 0.28, 0.16)
	stiel.material_override = wm
	stiel.position = Vector3(0, 0.06, 0)
	stiel.layers = 2                                   # die eigene Flamme beleuchtet den Stiel nicht (sonst gluehte er, Licht vor der Flamme)
	t.add_child(stiel)
	# Runde 5b (Helfer: schwarzer Stummel im Flammenfuss, die Flamme deckt nicht): Pechkopf glimmt am Stielende
	var glut := MeshInstance3D.new()
	var gm := SphereMesh.new()
	gm.radius = 0.03; gm.height = 0.05
	glut.mesh = gm
	var glm := StandardMaterial3D.new()
	glm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glm.albedo_color = Color(0.85, 0.32, 0.08)
	glut.material_override = glm
	glut.position = Vector3(0, 0.27, 0)
	glut.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	t.add_child(glut)
	# Helfer: Flamme „wie Papier“ (ein blassgelber Kegel, flackert kaum): aussen orange, innen hell, beide flackern verschieden
	# Runde 5 (Helfer Runde 3: noch mattes Dreieck mit schwarzer Kontur): additiv leuchtend ohne Tusche (flamme.gdshader), mit Schein
	f.flamme = MeshInstance3D.new()
	f.flamme.position = Vector3(0, 0.36, 0)
	t.add_child(f.flamme)
	var fl: Shader = load("res://shader/flamme.gdshader")
	# Runde 5b (Helfer: glattes Dreieck „wie ein Papierwimpel“): Kern, Mantel und drei Zungen mit eigenem Takt; ueber dem Gras
	# (Gras ist durchsichtig und wurde davor gezeichnet), unter der Tusche
	var form := [[0.055, 0.24, 0.0, 0.0], [0.03, 0.14, 0.0, -0.04], [0.022, 0.15, 0.022, 0.05], [0.02, 0.13, -0.024, 0.04], [0.016, 0.11, 0.0, 0.07]]
	for k in 6:
		var kegel := MeshInstance3D.new()
		var m := ShaderMaterial.new()
		m.shader = fl
		m.render_priority = 100
		if k < 5:
			# Runde 5c (Helfer: „Eistuete“, harte Unterkante, breiteste Stelle unten): Tropfen aus einer Kugel, unten rund, oben spitz
			var fm := SphereMesh.new()
			fm.radius = form[k][0]; fm.height = form[k][1]
			fm.radial_segments = 14; fm.rings = 10
			kegel.mesh = fm
			m.set_shader_parameter("hoehe", fm.height)
			m.set_shader_parameter("saat", 2.3 * k)
			if k == 1: m.set_shader_parameter("aussen", Color(1.0, 0.7, 0.25))
			m.set_shader_parameter("kraft", 0.75 if k < 2 else 0.6)   # Runde 5b (Helfer: fast weiss, ueberbelichtet)
			kegel.position = Vector3(form[k][2], form[k][3], 0.01 * (k - 3) if k >= 2 else 0.0)
		else:
			var qm := QuadMesh.new()
			qm.size = Vector2(0.7, 0.7)
			kegel.mesh = qm
			m.set_shader_parameter("glanz", 1.0)
			kegel.position = Vector3(0, -0.02, 0)
		kegel.material_override = m
		kegel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		f.flamme.add_child(kegel)
	f.licht = OmniLight3D.new()
	f.licht.position = Vector3(0, 0.45, 0)
	f.licht.light_color = Color(1.0, 0.72, 0.38)
	f.licht.omni_range = 8.0
	f.licht.omni_attenuation = 2.0
	f.licht.light_cull_mask = 0xFFFFF & ~2
	t.add_child(f.licht)
	f.licht.set_meta("reich", 4.0)   # 348.13b: Tusche nach der Fackel (am Tag unsichtbar, zaehlt dann nicht)
	f.licht.set_meta("kraft", 1.0)
	f.licht.add_to_group("tuschelicht")

## Stiel quer durch die Faust, zu zwei Dritteln aufgerichtet; Flamme aufrecht, weht mit dem Tempo; Licht vor der Flamme
func richte() -> void:
	var ba := get_parent() as BoneAttachment3D
	if ba == null or koerper == null: return
	var sk := ba.get_parent() as Skeleton3D
	if sk == null: return
	var bi := sk.find_bone(ba.bone_name)
	if bi < 0: return
	var pose := sk.global_transform * sk.get_bone_global_pose(bi)
	var ac := (pose.basis * achse).normalized()
	if ac.y < 0.0: ac = -ac
	var y := ac.lerp(Vector3.UP, 0.65).normalized()
	var gb := koerper.global_basis
	var x := (gb.x - y * gb.x.dot(y)).normalized()
	global_basis = Basis(x, y, x.cross(y))
	global_position = pose * griff
	var blick := gb.z.normalized()
	var b := Basis(Vector3.UP, atan2(blick.x, blick.z))
	b = b.rotated(gb.x.normalized(), -minf(0.6, tempo * 0.12) + 0.1 * sin(zeit * 6.1))
	b = b.rotated(gb.z.normalized(), 0.1 * sin(zeit * 8.3))
	licht.global_position = flamme.global_position + blick * VOR
	flamme.global_basis = b * Basis.from_scale(Vector3(1.0 + 0.12 * sin(zeit * 9.3), 1.0 + 0.3 * sin(zeit * 13.0) * sin(zeit * 5.1), 1.0 + 0.12 * sin(zeit * 7.7)))
	schein_sicht()

## 2142 (Sokrates 04.12., 07:56, Wahl b): der Schein (Fläche 0,7 m, letztes Kind der Flamme) nur, wenn die Flamme sichtbar ist; steht sie
## von der Kamera aus hinter dem Körper, blendet er aus (sonst leuchtete er ohne sichtbaren Träger neben der Schulter)
func schein_sicht() -> void:
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null or koerper == null: return
	var d := flamme.global_position - koerper.global_position
	d.y = 0.0
	var hinter := -d.dot(cam.global_basis.z)            # > 0: weiter weg von der Kamera als die Körperachse
	var seit := absf(d.dot(cam.global_basis.x))         # Abstand zur Körperachse im Bild
	var weg := smoothstep(0.05, 0.15, hinter) * (1.0 - smoothstep(0.2, 0.3, seit))
	var m := flamme.get_child(flamme.get_child_count() - 1).get("material_override") as ShaderMaterial
	while m:   # beide Durchgänge (an)
		m.set_shader_parameter("kraft", 1.0 - weg)
		m = m.next_pass as ShaderMaterial

## Flackern von Licht und Kern (held.gd _process)
func flackern() -> void:
	licht.light_energy = kraft * (0.88 + 0.12 * sin(zeit * 17.0) * sin(zeit * 7.3))
	(flamme.get_child(1) as Node3D).scale = Vector3.ONE * (0.85 + 0.2 * sin(zeit * 17.0 + 1.3))

func _process(dt: float) -> void:
	if not selbst: return
	zeit += dt
	flackern()
	richte()

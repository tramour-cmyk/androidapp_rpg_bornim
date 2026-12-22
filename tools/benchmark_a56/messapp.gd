extends Node3D
## Mess-App A56 (Chef 22.12., 12:06 und 13:04): Geminis Waffen (Stufe 1–3) und Dorf-NPCs (Bilder 512² gegen 1024²) unter den
## Bedingungen des Spiels. Alle Werte der Darstellung sind aus dem Spiel abgelesen, die Fundstelle steht daneben. Shader und
## Bildteiler kommen unverändert aus godot/ (bau.sh). Eigene Festlegungen (Aufstellung, Waffenhaltung, Boden) stehen im Bericht.

# --- aus dem Spiel abgelesen
const FERN := 9.0                      # kamera.gd:6 Bildbreite in Metern
const NAH := 3.4                       # kamera.gd:7
const NEIGUNG := -30.0                 # kamera.gd:21
const GIEREN := 45.0                   # kamera.gd:9 NORD
const ABSTAND := 40.0                  # kamera.gd „40 m vor ihm auf der Blickachse“
const TUSCHE_WELT := [1.3, 1.7]        # kamera.gd:42 px, dick
const TUSCHE_HELD := [0.8, 1.5]        # kamera.gd:43
const TUSCHE_RANG := 126               # kamera.gd tusche_flaeche render_priority
const TAG_SONNE := 0.455               # licht.gd:27
const TAG_UMGEBUNG := 0.275            # licht.gd:28
const TAG_KONTRAST := 0.87             # licht.gd:29
const TAG_SAETTIGUNG := 0.95           # licht.gd:30
const SONNE_FARBE := Color(1.0, 0.94, 0.82)       # licht.gd stelle
const UMGEBUNG_FARBE := Color(0.62, 0.66, 0.75)   # licht.gd stelle
const HINTERGRUND := Color(0.36, 0.42, 0.34)      # licht.gd stelle
const MITTAG := [Vector2(0.35, -1.0), 0.6]        # licht.gd NATUR, Stand MITTAG: Schattenrichtung, Schattenlänge je Meter
const GLUEHEN_SCHWELLE := 0.9          # licht.gd:66
const GLUEHEN_KRAFT := 1.3             # licht.gd:67
const STIMMUNG_FARBE := Color8(0xFF, 0xFC, 0xF4)  # licht.gd toene(1.0)
const STIMMUNG_ANTEIL := 0.25          # licht.gd toene(1.0)
const STIMMUNG_RAND := 0.18            # licht.gd toene(1.0)
const RUECK := 0.04                    # heldfigur.gd:240
const NACH := 0.0                      # heldfigur.gd:241
const FILL_TAG := 0.42                 # leute.gd:644 am Tag
const MARKE_FIGUR := 2                 # heldfigur.gd baue, _haenge: Gebiet.male(…, 2, …)
# licht.gd STIMMUNG, wörtlich
const STIMMUNG := """shader_type canvas_item;
render_mode blend_mul, unshaded;
uniform vec3 toenung = vec3(1.0);
uniform float anteil = 0.0;
uniform float rand = 0.0;
void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float r2 = clamp(dot(d, d) / 2.0, 0.0, 1.0);
	float v = 1.0 - rand * smoothstep(0.0, 1.0, (r2 - 0.25) / 0.75);
	COLOR = vec4((vec3(1.0 - anteil) + anteil * toenung) * v, 1.0);
}
"""

# --- eigene Festlegungen der Mess-App
const MESS_SEK := 120                  # Auftrag: zwei Minuten je Einstellung
const RUHE_SEK := 5                    # nach dem Laden, bevor gezählt wird
const NAH_SEK := 12                    # Selbstlauf: so lange nah für das Standbild
const NPCS := ["aldric", "borin", "bram", "garrick", "gwenna", "jorin", "liska", "lyra", "morwen", "osric", "pim", "rowena", "thessa"]
const WAFFEN := {1: ["longsword", "handaxe", "shield"], 2: ["greatsword", "battleaxe", "tower_shield"], 3: ["greatsword", "battleaxe", "tower_shield"]}
const LAUF := [["A", 1, 8, "npc_handy"], ["A", 2, 8, "npc_handy"], ["A", 3, 8, "npc_handy"],
	["B", 0, 6, "npc_handy"], ["B", 0, 13, "npc_handy"], ["B", 0, 6, "npc_1024"], ["B", 0, 13, "npc_1024"]]
# Nachmessung 22.12.: Geminis neu gebaute NPCs (npc_stufe2) gegen die alte Fassung im selben Lauf
const LAUF_NEU := [["B", 0, 13, "npc_handy"], ["B", 0, 6, "npc_stufe2"], ["B", 0, 13, "npc_stufe2"]]
# Lauf 4, 22.12. abends: npc_handy ohne Relief (Anschluss an Lauf 3), dann mit Relief wie im Spiel (relief.gd) npc_handy,
# npc_stufe4_v2 und zuletzt npc_hybrid (Bilder bis 4096²: geht der Speicher aus, sind die anderen schon gemessen)
const LAUF_4 := [["B", 0, 13, "npc_handy"], ["B", 0, 13, "npc_handy", true], ["B", 0, 13, "npc_stufe4_v2", true], ["B", 0, 13, "npc_hybrid", true]]
const KURZ := {"npc_handy": "512", "npc_1024": "1024", "npc_stufe2": "stufe2", "npc_stufe4_v2": "stufe4v2", "npc_hybrid": "hybrid"}
const TITEL := {"npc_handy": "Bilder 512²", "npc_1024": "Bilder 1024²", "npc_stufe2": "neu gebaut (Stufe 2)", "npc_stufe4_v2": "Stufe 4 v2", "npc_hybrid": "npc_hybrid"}
const OHNE_ZUSATZ := ["npc_stufe2", "npc_stufe4_v2"]   # Dateien heißen <name>.glb statt <name>_hybrid.glb

var szene := "B"
var stufe := 2
var anzahl := 6
var bilder := "npc_handy"
var nah := false

var kamera: Camera3D
var tusche_mats: Array[ShaderMaterial] = []
var zur_sonne := Vector3.UP
var figuren: Node3D
var toon: Shader
var markiert := {}
var mipcache := {}
var weiss: ImageTexture
var clips := {}                        # Name -> Animation (Spuren noch an den Knochen der Quelle)
var bibliotheken := {}                 # Pfad zum Skelett -> AnimationLibrary
var anzeige: Label
var knoepfe: HFlowContainer
var lade_ms := 0
var netze := 0
var farben := {}                       # npc_stufe2: npc_farben.json, Name -> Stoffname -> toenung, toen_hell
var bilder_einzig := {}                # Kennung jedes Bildes, das ein Figurenstoff trägt (Beleg für den Bildteiler)
var lauf: Array = LAUF
var getoent := 0                       # Stoffe mit gesetzter toenung
var relief := false                    # Relief der Kaufmodelle wie gebiet.gd:485 (Relief.setze)
var mit_relief := 0                    # Stoffe, an denen ein Reliefbild hängt

var _sek_bilder := 0
var _sek_summe := 0.0
var _sek_max := 0.0
var _sek_start := 0
var _letzt := 0
var _zeile := {}
var mess_datei: FileAccess
var mess_rest := 0
var mess_sek := MESS_SEK
var lauf_i := -1
var standbild := ""
var _bilder_bis_bild := -1


func _ready() -> void:
	Engine.max_fps = 0   # frei messen (grafik.gd:164); das Spiel selbst läuft mit Takt 30 (testmodus.gd TAKT_SPIEL)
	toon = load("res://bau/shader/toon.gdshader")
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)   # gebiet.gd bild(): fehlt ein Bild, weiß mit Mipmaps
	img.fill(Color.WHITE)
	img.generate_mipmaps()
	weiss = ImageTexture.create_from_image(img)
	_licht()
	_kamera()
	_boden()
	figuren = Node3D.new()
	add_child(figuren)
	_schirm()
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	var selbst := false
	for a in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if a == "--selbstlauf": selbst = true
		elif a == "--nah": nah = true
		elif a.begins_with("--szene="): szene = a.substr(8)
		elif a.begins_with("--stufe="): stufe = int(a.substr(8))
		elif a.begins_with("--anzahl="): anzahl = int(a.substr(9))
		elif a.begins_with("--bilder="): bilder = a.substr(9)
		elif a == "--relief": relief = true
		elif a.begins_with("--sekunden="): mess_sek = int(a.substr(11))
		elif a.begins_with("--standbild="): standbild = a.substr(12)
	# Start von außen (messen.sh): die Start-Aktivität reicht keine Parameter durch, darum eine Datei in user://
	if FileAccess.file_exists("user://lauf.txt"):
		selbst = true
		var welcher := FileAccess.get_file_as_string("user://lauf.txt").strip_edges()
		if welcher == "neu": lauf = LAUF_NEU
		elif welcher == "4": lauf = LAUF_4
		DirAccess.remove_absolute("user://lauf.txt")
	_knoepfe()
	_letzt = Time.get_ticks_usec()
	_sek_start = _letzt
	if selbst: _selbstlauf()
	else:
		await baue()
		if standbild != "": _bilder_bis_bild = 90


# ---------------------------------------------------------------- Licht, Kamera, Boden wie im Dorf am Tag

func _licht() -> void:
	var sonne := DirectionalLight3D.new()   # licht.gd _ready
	sonne.shadow_enabled = true
	sonne.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sonne.directional_shadow_max_distance = 20.0
	sonne.shadow_blur = 1.5
	sonne.shadow_normal_bias = 1.2
	sonne.light_energy = TAG_SONNE
	sonne.light_color = SONNE_FARBE
	add_child(sonne)
	var h: Vector2 = (MITTAG[0] as Vector2).normalized()   # licht.gd setze_stand
	var e := atan(1.0 / float(MITTAG[1]))
	var fall := Vector3(h.x * cos(e), -sin(e), h.y * cos(e))
	zur_sonne = -fall
	sonne.look_at_from_position(Vector3.ZERO, fall, Vector3.UP)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = HINTERGRUND
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = UMGEBUNG_FARBE
	env.ambient_light_energy = TAG_UMGEBUNG
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.adjustment_enabled = true
	env.adjustment_saturation = TAG_SAETTIGUNG
	env.adjustment_contrast = TAG_KONTRAST
	env.adjustment_brightness = 1.0
	env.glow_enabled = true                 # licht.gd setze_gluehen, Grafikstufe Hoch (grafik.gd)
	env.glow_normalized = false
	for i in 7: env.set_glow_level(i, 1.0 if i in [1, 2, 3, 4] else 0.0)
	env.glow_intensity = GLUEHEN_KRAFT
	env.glow_strength = 1.0
	env.glow_bloom = 0.0
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.glow_hdr_threshold = GLUEHEN_SCHWELLE
	env.glow_hdr_scale = 2.0
	var welt := WorldEnvironment.new()
	welt.environment = env
	add_child(welt)
	var ebene := CanvasLayer.new()          # Stimmung über dem Bild (licht.gd _ready)
	ebene.layer = 0
	var flaeche := ColorRect.new()
	flaeche.set_anchors_preset(Control.PRESET_FULL_RECT)
	flaeche.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = STIMMUNG
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("toenung", Vector3(STIMMUNG_FARBE.r, STIMMUNG_FARBE.g, STIMMUNG_FARBE.b))
	sm.set_shader_parameter("anteil", STIMMUNG_ANTEIL)
	sm.set_shader_parameter("rand", STIMMUNG_RAND)
	flaeche.material = sm
	ebene.add_child(flaeche)
	add_child(ebene)


func _kamera() -> void:
	kamera = Camera3D.new()                 # kamera.gd _ready
	kamera.projection = Camera3D.PROJECTION_ORTHOGONAL
	kamera.keep_aspect = Camera3D.KEEP_WIDTH
	kamera.near = 0.5
	kamera.far = 120.0
	add_child(kamera)
	var tu: Shader = load("res://bau/shader/tusche.gdshader")
	var tu_held := Shader.new()
	tu_held.code = tu.code.replace("stencil_mode read, compare_equal, 0;", "stencil_mode read, compare_equal, 2;")
	_tusche_flaeche(tu, TUSCHE_WELT[0], TUSCHE_WELT[1])
	_tusche_flaeche(tu_held, TUSCHE_HELD[0], TUSCHE_HELD[1])
	_stelle_kamera()


func _tusche_flaeche(sh: Shader, breite: float, dick: float) -> void:   # kamera.gd tusche_flaeche
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(2, 2)
	q.mesh = qm
	q.extra_cull_margin = 16384.0
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = sh
	m.render_priority = TUSCHE_RANG
	m.set_shader_parameter("px", breite)
	m.set_shader_parameter("dick", dick)
	m.set_shader_parameter("richtung", 1.0)
	m.set_shader_parameter("licht_dir", zur_sonne)
	tusche_mats.append(m)
	q.material_override = m
	q.position = Vector3(0, 0, -1)
	kamera.add_child(q)


func _stelle_kamera() -> void:              # kamera.gd folge, _process, hinten_held
	kamera.size = NAH if nah else FERN
	kamera.rotation_degrees = Vector3(NEIGUNG, GIEREN, 0)
	kamera.position = Vector3(0, 0.9 if nah else 0.0, 0) + kamera.basis.z * ABSTAND
	for m in tusche_mats: m.set_shader_parameter("breite_m", kamera.size)
	tusche_mats[1].set_shader_parameter("hinten_ab", lerpf(0.05, 0.25, clampf((kamera.size - NAH) / (FERN - NAH), 0.0, 1.0)))


func _boden() -> void:                      # eigene Festlegung: ebene Fläche im Toon-Stoff, Farbe des Hintergrunds
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(80, 80)
	mi.mesh = pm
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	img.fill(HINTERGRUND)
	img.generate_mipmaps()
	var m := ShaderMaterial.new()
	m.shader = toon
	m.set_shader_parameter("tex", ImageTexture.create_from_image(img))
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


# ---------------------------------------------------------------- Laden und Bestoffen wie das Spiel

func _toon_mark(k: int) -> Shader:          # gebiet.gd toon_mark
	if not markiert.has(k):
		var sh := Shader.new()
		sh.code = toon.code.replace("render_mode cull_disabled, specular_disabled;", "render_mode cull_disabled, specular_disabled;\nstencil_mode write, compare_always, %d;" % k)
		markiert[k] = sh
	return markiert[k]


func _mip(t: Texture2D) -> Texture2D:       # gebiet.gd mip
	if t == null: return null
	var id := t.get_instance_id()
	if mipcache.has(id):
		var alt = (mipcache[id] as WeakRef).get_ref()
		if alt: return alt
	var img := t.get_image()
	if img == null: return t
	if img.is_compressed(): img.decompress()
	if not img.has_mipmaps(): img.generate_mipmaps()
	var r := ImageTexture.create_from_image(img)
	mipcache[id] = weakref(r)
	return r


func _lade(p: String) -> Node3D:            # modellspeicher.gd lade_neu
	if not FileAccess.file_exists(p):
		push_error("fehlt: %s" % p)
		return null
	var doc := GLTFDocument.new()
	var roh := FileAccess.get_file_as_bytes(p)
	BildTeiler.anmelden()
	var st := GLTFState.new()
	BildTeiler.an = true
	var ok := doc.append_from_buffer(roh, "", st)
	BildTeiler.an = false
	if ok != OK:
		push_error("glTF %s nicht lesbar" % p)
		return null
	BildTeiler.teile(st)
	return doc.generate_scene(st, 30.0, false, true) as Node3D


func _male(n: Node, aus: Array, ton := {}) -> void:    # gebiet.gd male ohne Gebiet, mark 2 (ohne Relief: daten/relief.json gehört zu den Kaufmodellen des Spiels)
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		netze += 1
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			var m := ShaderMaterial.new()
			m.shader = _toon_mark(MARKE_FIGUR)
			aus.append(m)
			var tex: Texture2D = null
			if src is BaseMaterial3D: tex = (src as BaseMaterial3D).albedo_texture
			var bild: Texture2D = _mip(tex) if tex else weiss
			bilder_einzig[bild.get_instance_id()] = true
			m.set_shader_parameter("tex", bild)
			if relief and tex:                # gebiet.gd:485; Zuordnung nach dem Namen des Farbbilds (relief.gd, daten/relief.json)
				Relief.setze(m, tex)
				if m.get_shader_parameter("relief") != null: mit_relief += 1
			# npc_stufe2: Farbe je Stoff als toenung wie heldfigur.gd:859, 873-874 (toen_hell 0: toon.gdshader „ALBEDO *= toenung“)
			var t: Dictionary = ton.get(String(src.resource_name) if src else "", {})
			if t.has("toenung"):
				var v: Array = t["toenung"]
				m.set_shader_parameter("toenung", Vector3(float(v[0]), float(v[1]), float(v[2])))
				m.set_shader_parameter("toen_hell", float(t.get("toen_hell", 0.0)))
				getoent += 1
			elif not ton.is_empty(): push_error("kein Farbwert für Stoff %s" % (String(src.resource_name) if src else "?"))
			if src is BaseMaterial3D and (src as BaseMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
				m.set_shader_parameter("schnitt", (src as BaseMaterial3D).alpha_scissor_threshold)
			mi.set_surface_override_material(i, m)
	for c in n.get_children(): _male(c, aus, ton)


func _finde(n: Node, cls: String) -> Node:
	if n.get_class() == cls: return n
	for c in n.get_children():
		var r := _finde(c, cls)
		if r: return r
	return null


func _lade_clips() -> void:
	if not clips.is_empty(): return
	var sz := _lade("res://bau/daten/anim/bornim_alltag_anims_v5.bin")
	if sz == null: return
	var ap := _finde(sz, "AnimationPlayer") as AnimationPlayer
	if ap:
		for n in ap.get_animation_list():
			if n != "RESET": clips[String(n)] = ap.get_animation(n).duplicate()
	sz.free()


## Ruhe-Clips an das Skelett der Figur gebunden: nur Spuren, deren Knochen es dort gibt (65), cape_* bleiben in Ruhe
func _bewege(m: Node3D, sk: Skeleton3D, i: int) -> void:
	_lade_clips()
	if clips.is_empty(): return
	var pfad := String(m.get_path_to(sk))
	if not bibliotheken.has(pfad):
		var lib := AnimationLibrary.new()
		for n in clips:
			var an: Animation = (clips[n] as Animation).duplicate()
			an.loop_mode = Animation.LOOP_LINEAR
			for t in range(an.get_track_count() - 1, -1, -1):
				var kn := String(an.track_get_path(t).get_concatenated_subnames())
				if kn == "" or sk.find_bone(kn) < 0: an.remove_track(t)
				else: an.track_set_path(t, NodePath(pfad + ":" + kn))
			lib.add_animation(n, an)
		bibliotheken[pfad] = lib
	var ap := AnimationPlayer.new()
	m.add_child(ap)
	ap.add_animation_library("", bibliotheken[pfad])
	var namen: Array = clips.keys()
	var n: String = namen[i % namen.size()]
	ap.play(n)
	ap.seek(fmod(i * 0.37, ap.current_animation_length), true)


## Waffe in die Hand (eigene Haltung der Mess-App: Klinge aufrecht, Schild mit der Vorderseite nach vorn)
func _halte(m: Node3D, sk: Skeleton3D, seite: String, p: String, _schild: bool) -> void:
	var bi := sk.find_bone("hand_" + seite)
	var w := _lade(p)
	if bi < 0 or w == null: return
	_male(w, [])
	var at := BoneAttachment3D.new()
	at.bone_name = sk.get_bone_name(bi)
	sk.add_child(at)
	at.add_child(w)
	var g := sk.get_bone_global_pose(bi)
	var griff := g.origin
	var mf := sk.find_bone("middle_01_" + seite)
	if mf >= 0: griff = g.origin.lerp(sk.get_bone_global_pose(mf).origin, 0.8)
	var figur := (m.global_transform.affine_inverse() * sk.global_transform).basis.orthonormalized()   # Skelett im Raum der Figur
	# aufrecht, Fläche zur Kamera (45° nach vorn zeigte bei 30° Blick von oben genau zur Kamera: Klinge verkürzt)
	w.transform = Transform3D(g.basis.orthonormalized().inverse() * figur.inverse(), g.affine_inverse() * griff)


func leere() -> void:
	for c in figuren.get_children(): c.free()
	bibliotheken.clear()
	mipcache.clear()
	BildTeiler._bilder.clear()


func baue() -> void:
	leere()
	_stelle_kamera()
	await get_tree().process_frame
	await get_tree().process_frame
	var t0 := Time.get_ticks_msec()
	netze = 0
	getoent = 0
	mit_relief = 0
	bilder_einzig.clear()
	if bilder == "npc_stufe2" and farben.is_empty():
		farben = JSON.parse_string(FileAccess.get_file_as_string("res://bau/daten/npc_stufe2/npc_farben.json"))["npcs"]
	var n := 8 if szene == "A" else anzahl
	var ordner := "npc_handy" if szene == "A" else bilder
	var rechts := kamera.basis.x
	var tief := Vector3(-kamera.basis.z.x, 0, -kamera.basis.z.z).normalized()   # ins Bild, waagrecht
	var spalten := 4
	var dx := 0.8 if szene == "A" else 1.8
	var dz := 3.6 if szene == "A" else 2.4
	var reihen := ceili(float(n) / spalten)
	var halter := []
	for i in n:
		var m := _lade("res://bau/daten/%s/%s%s.bin" % [ordner, NPCS[i], "" if ordner in OHNE_ZUSATZ else "_hybrid"])
		if m == null: continue
		figuren.add_child(m)
		@warning_ignore("integer_division")
		var r := i / spalten
		var in_reihe := mini(spalten, n - r * spalten)
		m.position = rechts * ((i % spalten) - (in_reihe - 1) * 0.5) * dx + tief * ((reihen - 1) * 0.5 - r) * dz
		m.rotation_degrees.y = GIEREN        # Gesicht zur Kamera
		var mats := []
		_male(m, mats, farben[NPCS[i]]["materialien"] if ordner == "npc_stufe2" else {})
		for x in mats:                        # heldfigur.gd baue, leute.gd:644
			(x as ShaderMaterial).set_shader_parameter("rueck", RUECK)
			(x as ShaderMaterial).set_shader_parameter("nach", NACH)
			(x as ShaderMaterial).set_shader_parameter("innen_hell", 1.0)
			(x as ShaderMaterial).set_shader_parameter("fill", FILL_TAG)
		var sk := _finde(m, "Skeleton3D") as Skeleton3D
		if sk == null: continue
		_bewege(m, sk, 0 if szene == "A" else i)   # Waffen: alle im ersten Ruhe-Clip, damit die Waffe frei bleibt
		if szene == "A": halter.append([m, sk, i % 3])
	if not halter.is_empty():
		# die Haltung des Clips muss im Skelett stehen, bevor die Waffe ausgerichtet wird (am A56 reichten zwei Bilder nicht:
		# Klingen zeigten zur Kamera)
		await get_tree().create_timer(0.5).timeout
		for h in halter:
			_halte(h[0], h[1], "l" if h[2] == 2 else "r", "res://bau/daten/stufe%d/%s.bin" % [stufe, WAFFEN[stufe][h[2]]], h[2] == 2)
	lade_ms = Time.get_ticks_msec() - t0
	print("MESS GEBAUT %s Laden %d ms, Netze %d, verschiedene Bilder %d, Stoffe mit toenung %d, Stoffe mit Relief %d" % [name_jetzt(), lade_ms, netze, bilder_einzig.size(), getoent, mit_relief])


func name_jetzt() -> String:
	return ("A_stufe%d" % stufe) if szene == "A" else "B_%d_%s%s" % [anzahl, KURZ[bilder], "_relief" if relief else ""]


# ---------------------------------------------------------------- Anzeige, Knöpfe

func _schirm() -> void:
	var ebene := CanvasLayer.new()
	ebene.layer = 1
	add_child(ebene)
	var hinter := ColorRect.new()
	hinter.color = Color(0, 0, 0, 0.6)
	hinter.set_anchors_preset(Control.PRESET_TOP_WIDE)
	hinter.custom_minimum_size = Vector2(0, 470)
	hinter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ebene.add_child(hinter)
	anzeige = Label.new()
	anzeige.set_anchors_preset(Control.PRESET_TOP_WIDE)
	anzeige.position = Vector2(24, 60)
	anzeige.add_theme_font_size_override("font_size", 40)
	ebene.add_child(anzeige)
	knoepfe = HFlowContainer.new()
	knoepfe.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	knoepfe.grow_vertical = Control.GROW_DIRECTION_BEGIN
	knoepfe.offset_bottom = -60
	knoepfe.offset_left = 16
	knoepfe.offset_right = -16
	ebene.add_child(knoepfe)
	_knoepfe()


func _knopf(text: String, tu: Callable, an := false) -> void:
	var b := Button.new()
	b.text = ("● " if an else "") + text
	b.add_theme_font_size_override("font_size", 38)
	b.custom_minimum_size = Vector2(0, 110)
	b.pressed.connect(tu)
	knoepfe.add_child(b)


func _knoepfe() -> void:
	for c in knoepfe.get_children(): c.free()
	_knopf("Waffen", _wahl.bind("szene", "A"), szene == "A")
	_knopf("Dorf", _wahl.bind("szene", "B"), szene == "B")
	if szene == "A":
		for s in [1, 2, 3]: _knopf("Stufe %d" % s, _wahl.bind("stufe", s), stufe == s)
	else:
		_knopf("6 NPCs", _wahl.bind("anzahl", 6), anzahl == 6)
		_knopf("13 NPCs", _wahl.bind("anzahl", 13), anzahl == 13)
		_knopf("512²", _wahl.bind("bilder", "npc_handy"), bilder == "npc_handy")
		_knopf("1024²", _wahl.bind("bilder", "npc_1024"), bilder == "npc_1024")
		_knopf("neu", _wahl.bind("bilder", "npc_stufe2"), bilder == "npc_stufe2")
		_knopf("4 v2", _wahl.bind("bilder", "npc_stufe4_v2"), bilder == "npc_stufe4_v2")
		_knopf("hybrid", _wahl.bind("bilder", "npc_hybrid"), bilder == "npc_hybrid")
		_knopf("Relief", _wahl.bind("relief", not relief), relief)
	_knopf("Nah" if not nah else "Fern", _nah_fern)
	_knopf("Messen", _messen_knopf)
	_knopf("Selbstlauf", _selbstlauf)


func _wahl(was: String, wert: Variant) -> void:
	if mess_rest > 0 or lauf_i >= 0: return
	set(was, wert)
	if was == "szene": nah = wert == "A"
	_knoepfe()
	baue()


func _nah_fern() -> void:
	nah = not nah
	_stelle_kamera()
	_knoepfe()


func _messen_knopf() -> void:
	if mess_rest > 0 or lauf_i >= 0: return
	messe()


# ---------------------------------------------------------------- Messen

const KOPF := "sek;fps;ms_mittel;ms_schlechtestes;grafik_cpu_ms;grafik_gpu_ms;zeichenaufrufe;dreiecke;zeichenaufrufe_bild;dreiecke_bild;zeichenaufrufe_schatten;dreiecke_schatten;objekte;bilder_mb;puffer_mb;grafikspeicher_mb;speicher_mb"

func messe() -> void:
	mess_datei = FileAccess.open("user://messung_%s.csv" % name_jetzt(), FileAccess.WRITE)
	if mess_datei:
		mess_datei.store_line("# %s; Laden %d ms; Netze %d; verschiedene Bilder %d; Stoffe mit toenung %d; Stoffe mit Relief %d; %s; Bildbreite %.1f m; %s" % [name_jetzt(), lade_ms, netze, bilder_einzig.size(), getoent, mit_relief,
			RenderingServer.get_current_rendering_method(), kamera.size, str(DisplayServer.window_get_size())])
		mess_datei.store_line(KOPF)
	print("MESS START %s" % name_jetzt())
	mess_rest = mess_sek
	await _fertig_gemessen
	print("MESS ENDE %s" % name_jetzt())

signal _fertig_gemessen


func _selbstlauf() -> void:
	if mess_rest > 0 or lauf_i >= 0: return
	for i in lauf.size():
		lauf_i = i
		szene = lauf[i][0]
		if szene == "A": stufe = lauf[i][1]
		anzahl = lauf[i][2]
		bilder = lauf[i][3]
		relief = lauf[i].size() > 4 and lauf[i][4]
		nah = szene == "A"
		_knoepfe()
		await baue()
		await get_tree().create_timer(RUHE_SEK).timeout
		await messe()
		nah = not nah                         # die andere Bildbreite für das Standbild
		_stelle_kamera()
		print("MESS BILD2 %s" % name_jetzt())
		await get_tree().create_timer(NAH_SEK).timeout
	lauf_i = -1
	var f := FileAccess.open("user://fertig.txt", FileAccess.WRITE)
	if f: f.store_line("fertig")
	print("MESS SELBSTLAUF FERTIG")
	anzeige.text = "Selbstlauf fertig"
	set_process(false)


func _process(_dt: float) -> void:
	var jetzt := Time.get_ticks_usec()
	var ms := (jetzt - _letzt) / 1000.0
	_letzt = jetzt
	_sek_bilder += 1
	_sek_summe += ms
	_sek_max = maxf(_sek_max, ms)
	if _bilder_bis_bild > 0:
		_bilder_bis_bild -= 1
		if _bilder_bis_bild == 0:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(standbild)
			print("MESS STANDBILD %s" % standbild)
			get_tree().quit()
	if jetzt - _sek_start < 1000000: return
	var dauer := (jetzt - _sek_start) / 1000000.0
	_sek_start = jetzt
	var vp := get_viewport().get_viewport_rid()
	var mb := 1.0 / (1024.0 * 1024.0)
	_zeile = {
		"fps": _sek_bilder / dauer, "mittel": _sek_summe / _sek_bilder, "max": _sek_max,
		"cpu": RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu(),
		"gpu": RenderingServer.viewport_get_measured_render_time_gpu(vp),
		"aufrufe": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		"dreiecke": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		"aufrufe_bild": RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME),
		"dreiecke_bild": RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME),
		"aufrufe_schatten": RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME),
		"dreiecke_schatten": RenderingServer.viewport_get_render_info(vp, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME),
		"objekte": int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		"bilder": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) * mb,
		"puffer": Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) * mb,
		"grafik": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) * mb,
		"speicher": Performance.get_monitor(Performance.MEMORY_STATIC) * mb,
	}
	_sek_bilder = 0
	_sek_summe = 0.0
	_sek_max = 0.0
	var z := _zeile
	var stand := ""
	if mess_rest > 0:
		var sek := mess_sek - mess_rest + 1
		var zeile := "%d;%.1f;%.2f;%.2f;%.2f;%.2f;%d;%d;%d;%d;%d;%d;%d;%.1f;%.1f;%.1f;%.1f" % [sek, z.fps, z.mittel, z.max, z.cpu, z.gpu, z.aufrufe,
			z.dreiecke, z.aufrufe_bild, z.dreiecke_bild, z.aufrufe_schatten, z.dreiecke_schatten, z.objekte, z.bilder, z.puffer, z.grafik, z.speicher]
		if mess_datei:
			mess_datei.store_line(zeile)
			mess_datei.flush()
		print("MESS %s;%s" % [name_jetzt(), zeile])
		stand = "Messung %d von %d s" % [sek, mess_sek]
		mess_rest -= 1
		if mess_rest == 0:
			if mess_datei: mess_datei.close()
			mess_datei = null
			_fertig_gemessen.emit()
	var kopf := ("Waffen, Stufe %d, 8 Figuren" % stufe) if szene == "A" else "Dorf, %d NPCs, %s%s" % [anzahl, TITEL[bilder], ", Relief" if relief else ""]
	anzeige.text = "%s, %s%s\nFPS %.1f   ms je Bild %.1f (schlechtestes %.1f)\nGrafikzeit CPU %.1f ms, GPU %.1f ms\nZeichenaufrufe %d (Bild %d, Schatten %d)\nDreiecke %s (Bild %s, Schatten %s)\nGrafikspeicher %.0f MB, davon Bilder %.0f MB\nNetze %d, Laden %.1f s   %s" % [
		kopf, "nah" if nah else "fern", ("   Lauf %d von %d" % [lauf_i + 1, lauf.size()]) if lauf_i >= 0 else "",
		z.fps, z.mittel, z.max, z.cpu, z.gpu, z.aufrufe, z.aufrufe_bild, z.aufrufe_schatten,
		_tsd(z.dreiecke), _tsd(z.dreiecke_bild), _tsd(z.dreiecke_schatten), z.grafik, z.bilder, netze, lade_ms / 1000.0, stand]


func _tsd(n: int) -> String:
	var s := str(n)
	var aus := ""
	while s.length() > 3:
		aus = "." + s.right(3) + aus
		s = s.left(s.length() - 3)
	return s + aus

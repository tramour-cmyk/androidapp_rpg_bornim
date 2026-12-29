class_name Kampfwasser
extends RefCounted
# Das gewählte Wasser („Teich klar“, water_kit, gebiet.gd 1155) auf den Teichen im Kampf (Bello 28.12., 19:00). Fehlt das Paket oder ist
# es eine andere Fassung, bleibt das gemalte Wasser. Der Shader des Pakets liest Tiefe und Grund aus dem Bild; die Teiche im Kampf sind
# flache Scheiben ohne Grund, und die Bildkopie kostet am Handy. Darum hier: Tiefe aus dem Abstand zum Ufer (Eckfarbe), längs des Blicks durchs Wasser, Grund aus einem
# Bild, vom Licht der Szene beleuchtet, deckend gezeichnet. Wellen, Farben, Lichtnetz und Uferschaum bleiben die des Pakets.
# Zahlen daten/kampfwasser.json.

const DATEI := "res://daten/kampfwasser.json"
const KNOTEN := "Kampfwasser"

# [Text im Shader des Pakets, Ersatz]; bis zum zweiten Text, wenn drei
const UMBAU := [
	['#include "water_common.gdshaderinc"', 'stencil_mode write, compare_always, 1;\n#include "res://addons/water_kit/shaders/water_common.gdshaderinc"'],
	["uniform sampler2D depth_texture : hint_depth_texture, filter_nearest;", "uniform float tiefe = 1.0;"],
	["uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;", "uniform sampler2D grund : source_color, filter_linear_mipmap, repeat_enable;\nuniform float grund_mass = 3.0;\nvarying float v_ufer;"],
	["v_world = (MODEL_MATRIX", "v_ufer = COLOR.r;\n\tv_world = (MODEL_MATRIX"],
	["float frag_d = -VERTEX.z;", "float thick0 = tiefe * v_ufer * (2.0 - v_ufer);\n\tvec2 ruv = v_world.xz + (N - up_view).xy * refraction_strength * 8.0 * thick0;\n\tfloat thick = thick0 / max(dot(up_view, VIEW), 0.1);", "float thick = max(scene_r - frag_d, 0.0);"],
	["wk_screen_linear(textureLod(screen_texture, ruv, 0.0).rgb)", "texture(grund, ruv / grund_mass).rgb"],
	["vec3 floor_w = ", "vec3 floor_w = vec3(ruv.x, 0.0, ruv.y);", "1.0)).xyz;"],
	["vec3 emis = refr * tr;", "albedo += refr * tr;\n\tvec3 emis = vec3(0.0);"],
	["ALPHA = 1.0;", ""],
]

static var _shader: Shader
static var _geprueft := false
static var _vorlage: ShaderMaterial     # Vorgabe des Pakets mit unserem Shader und Bildern mit Verkleinerungsstufen, einmal je Spielstart

static func shader() -> Shader:
	if _geprueft: return _shader
	_geprueft = true
	if not ResourceLoader.exists(Gebiet.KIT_SHADER) or not ResourceLoader.exists(Gebiet.KIT_VORGABE): return null
	var c := (load(Gebiet.KIT_SHADER) as Shader).code
	for u: Array in UMBAU:
		var von := c.find(u[0])
		if von < 0: return null
		var bis: int = von + (u[0] as String).length()
		if u.size() == 3:
			bis = c.find(u[2], von)
			if bis < 0: return null
			bis += (u[2] as String).length()
		c = c.substr(0, von) + String(u[1]) + c.substr(bis)
	_shader = Shader.new()
	_shader.code = c
	return _shader

## Legt das Wasser über die gemalte Fläche in [wurzel]; [art] „wald“ oder „hoehle“. Gibt den Knoten zurück, null ohne Teich oder Paket
static func baue(wurzel: Node3D, art: String, grund: Texture2D) -> MeshInstance3D:
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATEI))
	if wurzel == null or not j is Dictionary or shader() == null: return null
	var d: Dictionary = j[art]
	for n: MeshInstance3D in wurzel.find_children("*", "MeshInstance3D", true, false):
		if n.mesh == null: continue
		for i in n.mesh.get_surface_count():
			var stoff := n.mesh.surface_get_material(i)
			if stoff == null or stoff.resource_name != String(d["stoff"]): continue
			var neu := MeshInstance3D.new()
			neu.name = KNOTEN
			neu.mesh = _netz(n.mesh.surface_get_arrays(i))
			neu.material_override = _stoff(d, grund)
			neu.layers = n.layers
			neu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			neu.position.y = d["hebung"]
			n.add_child(neu)
			return neu
	return null

static func _stoff(d: Dictionary, grund: Texture2D) -> ShaderMaterial:
	if _vorlage == null:
		_vorlage = (load(Gebiet.KIT_VORGABE) as ShaderMaterial).duplicate() as ShaderMaterial
		_vorlage.shader = shader()
		# die Kamera blickt im Kampf flach und von weit her aufs Wasser: ohne Verkleinerungsstufen flimmern die feinen Wellen
		for k: String in ["normal_a", "normal_b", "caustics_texture", "foam_texture"]:
			_vorlage.set_shader_parameter(k, _mit_stufen(_vorlage.get_shader_parameter(k), k.begins_with("normal")))
	var m := _vorlage.duplicate() as ShaderMaterial
	m.set_shader_parameter("tiefe", d["tiefe"])
	m.set_shader_parameter("grund", grund)
	m.set_shader_parameter("grund_mass", d["grund_mass"])
	m.set_shader_parameter("refraction_tint", Color.html(d["grund_ton"]))
	for k: String in d["werte"]:
		var w: Variant = d["werte"][k]
		m.set_shader_parameter(k, Color.html(w) if w is String else w)
	return m

static func _mit_stufen(t: Texture2D, normale: bool) -> Texture2D:
	var bild := t.get_image()
	if bild == null or bild.is_empty() or bild.has_mipmaps(): return t
	if bild.is_compressed(): bild.decompress()
	bild.generate_mipmaps(normale)
	return ImageTexture.create_from_image(bild)

## Der Fächer der gemalten Fläche mit Eckfarbe 1 in der Mitte und 0 am Ufer, dazu Normalen und Tangenten für die Wellen
static func _netz(a: Array) -> ArrayMesh:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var kasten := AABB(v[0], Vector3.ZERO)
	for p in v: kasten = kasten.expand(p)
	var mitte := v[0]
	for p in v:
		if p.distance_squared_to(kasten.get_center()) < mitte.distance_squared_to(kasten.get_center()): mitte = p
	var farbe := PackedColorArray()
	var normale := PackedVector3Array()
	var tangente := PackedFloat32Array()
	for p in v:
		farbe.append(Color.WHITE if p.is_equal_approx(mitte) else Color.BLACK)
		normale.append(Vector3.UP)
		tangente.append_array([1.0, 0.0, 0.0, 1.0])
	var neu := []
	neu.resize(Mesh.ARRAY_MAX)
	neu[Mesh.ARRAY_VERTEX] = v
	neu[Mesh.ARRAY_NORMAL] = normale
	neu[Mesh.ARRAY_TANGENT] = tangente
	neu[Mesh.ARRAY_COLOR] = farbe
	# die gemalte Fläche ist beidseitig; das Wasser des Pakets zeigt nur die Vorderseite: die muss nach oben (Uhrzeigersinn von oben)
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX].duplicate()
	for k in range(0, ix.size(), 3):
		if (v[ix[k + 2]] - v[ix[k]]).cross(v[ix[k + 1]] - v[ix[k]]).y < 0.0:
			var t := ix[k + 1]
			ix[k + 1] = ix[k + 2]
			ix[k + 2] = t
	neu[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, neu)
	return m

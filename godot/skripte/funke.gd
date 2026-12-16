class_name Funke
extends Node3D
# Leuchtfunke (spark_potion, 84.5) für Welt und Kampfort, eine Quelle (wie Fackel, 1140). Bis 14.12. nur in held.gd gebaut; der
# Kampfort zeigte ihn nicht. Chef 14.12., 10:28: „dass der Leuchtschrank auch im Kampf auf jeden Fall leuchtet. Das ist elementar.“
# 677 (Chef 08.11., 15:54): wie alt (WorldScreen.kt 1443–1458, MapLight SPARK) schwebt der Funke über dem Kopf, treibt langsam im
# Kreis und wippt, kühles Weiß mit Hof; im Raum sinkt er klein und matt auf Schulterhöhe, draußen steigt er wieder (SparkRise); sein
# Licht kühl, schwächer und kürzer als die Fackel, zählt nur im Dunkeln. Hängt nicht am Körper: dreht sich nicht mit dem Helden.
# Zahlen in daten/funke.json. Welt: held.gd setzt im_raum, dunkel, zeit und ruft richte(). Kampfort: selbst = true, eigener Takt.

const DATEI := "res://daten/funke.json"
const R7 := "res://addons/reeboo_vfx/effects/rocket_trail.tscn"

var kern: MeshInstance3D
var hof: MeshInstance3D
var licht: OmniLight3D
var r7: Node3D
var koerper: Node3D           # wem der Funke folgt (Held in der Welt, seine Figur im Kampfort)
var grund := 0.0              # Lichtstärke im vollen Dunkel (vor Glanz); Film 1211 stellt sie um
var hoch := 1.0               # 0 im Raum (kleiner, matter), 1 draußen; Höhe aus funke.json; gleitet
var im_raum := false
var dunkel := 0.0             # 0 hell … 1 ganz dunkel (Welt: Höhle 1, sonst nacht_k; Kampfort: kampf_dunkel je Tageszeit)
var zeit := 0.0
var selbst := false           # Kampfort: eigener Takt in _process
var farbe := Color.WHITE
var _hd := 2.15
var _hr := 1.42

static var _daten := {}
static func daten() -> Dictionary:
	if _daten.is_empty():
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATEI)) if FileAccess.file_exists(DATEI) else null
		_daten = d if d is Dictionary else {}
	return _daten

static func _farbe(a) -> Color:
	return Color(float(a[0]), float(a[1]), float(a[2]))

## Grad der Dunkelheit im Kampfort ([ort] wie Kampfort.ort, [tageszeit] „tag“, „abend“, „nacht“), aus funke.json kampf_dunkel
static func kampf_dunkel(ort: String, tageszeit: String) -> float:
	var kd: Dictionary = daten().get("kampf_dunkel", {})
	if ort.begins_with("hoehle"):
		return float(kd.get("hoehle", 1.0))
	return float(kd.get(tageszeit, 0.0))

## baut den Funken (top_level) unter [eltern]; er folgt [wer]
static func neu(eltern: Node, wer: Node3D) -> Funke:
	var f := Funke.new()
	f.name = "Funke"
	f.top_level = true
	f.koerper = wer
	eltern.add_child(f)
	f._baue()
	return f

func _baue() -> void:
	var d := daten()
	farbe = _farbe(d.get("farbe", [0.863, 0.91, 1.0]))
	grund = float(d.get("staerke", 0.0))
	_hd = float(d.get("hoehe_draussen", _hd))
	_hr = float(d.get("hoehe_raum", _hr))
	kern = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.035; sm.height = 0.07; sm.radial_segments = 12; sm.rings = 6
	kern.mesh = sm
	var km := StandardMaterial3D.new()
	km.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	km.albedo_color = _farbe(d.get("kern", [0.957, 0.973, 1.0]))
	kern.material_override = km
	kern.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(kern)
	# Hof: weiche Scheibe zur Kamera, innen hell, außen durchsichtig (wie radialGradient alt)
	hof = MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(0.42, 0.42)
	hof.mesh = qm
	var hs := Shader.new()
	hs.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform vec4 farbe : source_color = vec4(0.863, 0.91, 1.0, 1.0);
uniform float staerke = 0.5;
void vertex() { MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment() {
	float r = length(UV - vec2(0.5)) * 2.0;
	float a = clamp(1.0 - r, 0.0, 1.0);
	ALBEDO = farbe.rgb * a * a * staerke;
}"""
	var hm := ShaderMaterial.new()
	hm.shader = hs
	hm.set_shader_parameter("farbe", farbe)
	hof.material_override = hm
	hof.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(hof)
	_r7()
	licht = OmniLight3D.new()
	licht.light_color = farbe
	licht.omni_range = float(d.get("reichweite", 8.0))
	licht.omni_attenuation = float(d.get("abfall", 1.0))
	add_child(licht)
	licht.set_meta("reich", float(d.get("tusche_reich", 0.0)))   # Tusche nach dem Licht wie die Fackel (348.13b)
	licht.set_meta("kraft", float(d.get("tusche_kraft", 0.0)))
	licht.add_to_group("tuschelicht")

func _farbe_zu(t: float, a: float) -> Color:
	return Color(lerpf(1.0, farbe.r, t), lerpf(1.0, farbe.g, t), lerpf(1.0, farbe.b, t), a)

static func _verlauf(farben: Array) -> GradientTexture1D:
	var g := Gradient.new()
	var off := PackedFloat32Array()
	var col := PackedColorArray()
	for i in farben.size():
		off.append(float(i) / float(farben.size() - 1))
		col.append(farben[i])
	g.offsets = off
	g.colors = col
	var t := GradientTexture1D.new()
	t.gradient = g
	return t

# 1211 (Chef 17.11., 22:17: 👎 = „rocket_trail kühl weiter“, gedämpft und kleiner): Leuchtkörper aus R7 rocket_trail statt Kern und
# Hof, kühl weiß, ohne Rauch und ohne eigenes Licht; das Licht bleibt licht (Tusche nach Licht). Nur mit dem Paket (Bau, nie im
# Repo) und ab Grafikstufe Mittel wie die anderen Kits (698); sonst Kern und Hof
func _r7() -> void:
	if not Grafik.kits() or not ResourceLoader.exists(R7) or not ResourceLoader.exists("res://addons/reeboo_vfx/vfx_effect.gd"): return
	var fx: Node3D = (load(R7) as PackedScene).instantiate()
	fx.set("auto_free", false)
	fx.scale = Vector3.ONE * 0.35
	for n in ["Light", "Smoke"]:
		var weg := fx.get_node_or_null(n)
		if weg: fx.remove_child(weg); weg.free()
	var teile := {   # Name: [Verlauf, Leuchtkraft, Anzahl (0 = wie im Paket)]
		"Core": [[_farbe_zu(0.3, 0.8), _farbe_zu(1.0, 0.8)], 0.5, 0],
		"Flare": [[_farbe_zu(0.5, 0.4), _farbe_zu(1.0, 0.0)], 0.5, 0],
		"Flames": [[_farbe_zu(0.2, 0.7), _farbe_zu(1.0, 0.5), Color(0.55, 0.62, 0.8, 0.25), Color(0.3, 0.35, 0.5, 0.0)], 0.5, 16],
		"Sparks": [[_farbe_zu(0.0, 0.9), _farbe_zu(1.0, 0.6), Color(0.5, 0.6, 0.9, 0.0)], 1.2, 4]}
	for n in teile:
		var p := fx.get_node_or_null(n) as GPUParticles3D
		if p == null: continue
		var pm := (p.process_material as ParticleProcessMaterial).duplicate() as ParticleProcessMaterial
		pm.color_ramp = _verlauf(teile[n][0])
		if n == "Sparks": pm.initial_velocity_min = 0.3; pm.initial_velocity_max = 0.9
		p.process_material = pm
		var mat := (p.material_override as ShaderMaterial).duplicate() as ShaderMaterial
		mat.set_shader_parameter("emission_energy", teile[n][1])
		if n == "Flames": mat.set_shader_parameter("edge_color", Color(0.45, 0.55, 0.9, 1))
		p.material_override = mat
		if teile[n][2] > 0: p.amount = teile[n][2]
	add_child(fx)
	r7 = fx
	kern.visible = false
	hof.visible = false

func _process(dt: float) -> void:
	if not selbst: return
	zeit += dt
	richte(dt)

## Lage, Glanz und Licht für dieses Bild (Welt: nach dem Schritt des Helden)
func richte(dt: float) -> void:
	if not visible or koerper == null: return
	hoch = move_toward(hoch, 0.0 if im_raum else 1.0, dt / 1.2)
	var up := hoch
	var drift := 0.35 + 0.65 * up
	var t := zeit
	var seite := (0.10 * sin(t / 0.9) + 0.035 * sin(t / 0.37)) * drift + (1.0 - up) * 0.09
	var tiefe := 0.10 * cos(t / 0.9) * drift
	var h := lerpf(_hr, _hd, up) + 0.04 * drift * sin(t / 0.62)
	global_position = koerper.global_position + Vector3(seite, h, tiefe)
	var glanz := (0.85 + 0.15 * sin(t / 0.16)) * (0.55 + 0.45 * up)
	kern.scale = Vector3.ONE * (0.6 + 0.4 * up)
	if r7 != null and is_instance_valid(r7): r7.scale = Vector3.ONE * 0.35 * (0.6 + 0.4 * up)   # im Raum kleiner wie der Kern
	# 1211 (Chef 17.11., 23:56: „an den Grad der Dunkelheit orientieren und nicht an der Uhrzeit“)
	(hof.material_override as ShaderMaterial).set_shader_parameter("staerke", glanz * (0.25 + 0.35 * dunkel) * (0.4 + 0.6 * up) * 2.0)
	hof.scale = Vector3.ONE * (0.55 + 0.45 * up)
	licht.light_energy = grund * dunkel * glanz
	licht.visible = dunkel > 0.02

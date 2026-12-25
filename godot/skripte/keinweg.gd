class_name KeinWeg
extends Control
# Kein Weg (Chef 25.12., 13:38: Rütteln heraus; Folgeauftrag Bello 25.12.): tippt der Spieler auf eine Stelle, zu der es nicht geht,
# steht am Tipp-Punkt kurz ein mattes graues Kreuz und es klingt leise. Farbe Stil.DIM (matt, kein Glanz: nur Gold, Feuer, Magie
# glänzen), dunkler Rand wie an den Bodenringen im Kampf. Zahlen in daten/keinweg.json.

const DATEI := "res://daten/keinweg.json"

var wo := Vector2.ZERO
var rest := 0.0          # s, die das Kreuz noch steht; 0 = aus

static var _daten := {}
static func daten() -> Dictionary:
	if _daten.is_empty():
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATEI)) if FileAccess.file_exists(DATEI) else null
		_daten = d if d is Dictionary else {}
	return _daten

static func zahl(k: String) -> float:
	return float(daten().get(k, 0.0))

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

## das Kreuz am Bildpunkt [sp] zeigen und den Klang spielen
func zeige(sp: Vector2) -> void:
	wo = sp
	rest = zahl("dauer_s")
	visible = rest > 0.0
	queue_redraw()
	var ton := String(daten().get("ton", ""))
	var k := get_node_or_null("/root/Klang")
	if k and ton != "": k.effekt(ton, zahl("pegel"), 1.0, int(zahl("ton_nr")))

func _process(dt: float) -> void:
	if rest <= 0.0: return
	rest = maxf(rest - dt, 0.0)
	visible = rest > 0.0
	queue_redraw()

func _draw() -> void:
	if rest <= 0.0: return
	var dp := AktionsKnopf.DP
	var blende := zahl("blende_s")
	var a := clampf(rest / blende, 0.0, 1.0) if blende > 0.0 else 1.0
	var farbe := Color(Stil.DIM, zahl("deckung") * a)
	var rand := Color(0, 0, 0, zahl("rand_deckung") * a)
	var striche := [[Vector2(1, 1), 1.0], [Vector2(1, -1), zahl("zweiter")]]
	for lage in [0, 1]:   # erst beide Ränder, dann beide Striche, damit kein Rand über einem Strich liegt
		for s in striche:
			var d: Vector2 = (s[0] as Vector2).normalized() * zahl("arm_dp") * dp * float(s[1])
			var b := zahl("breite_dp") * dp * float(s[1]) + (2.0 * zahl("rand_dp") * dp if lage == 0 else 0.0)
			var c := rand if lage == 0 else farbe
			draw_line(wo - d, wo + d, c, b, true)
			draw_circle(wo - d, b * 0.5, c)
			draw_circle(wo + d, b * 0.5, c)

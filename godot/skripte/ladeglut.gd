class_name Ladeglut
extends Control
# 4.1 „Weiter“ zeigt nichts (Chef 07.12., 17:43; Entwurf Hauptmenü): ein Stück Glut unter dem Ortsnamen, solange der Ort entsteht.
# Feuer darf glühen (DESIGN-STIL „Signatur“ 3); es atmet im eigenen, unregelmäßigen Takt (Signatur und Leben), nie im Gleichschritt.
# Steht der Ortsaufbau (ein langes Bild), steht auch die Glut; davor und danach glimmt sie.

const DP := AktionsKnopf.DP
const GROESSE_DP := 40.0
# Farben der Glut: Kern, Glühen, Rand, Kohle
const KERN := Color("ffd59a")
const GLUT := Color("f07a28")
const ROT := Color("a8321a")
const KOHLE := Color("1c120d")

var t := 0.0

func _init() -> void:
	custom_minimum_size = Vector2(GROESSE_DP, GROESSE_DP) * DP
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(dt: float) -> void:
	t += minf(dt, 0.1)
	queue_redraw()

## Stärke 0..1: drei Wellen mit krummen Takten, so wiederholt sich nichts erkennbar
func staerke() -> float:
	return clampf(0.62 + 0.20 * sin(t * 1.7) + 0.11 * sin(t * 4.3 + 1.1) + 0.07 * sin(t * 9.7 + 2.3), 0.0, 1.0)

func _draw() -> void:
	var m := size / 2
	var r := GROESSE_DP * DP / 2
	var k := staerke()
	# Glühen um die Kohle, in Ringen nach außen schwächer
	for i in range(8, 0, -1):
		var f := float(i) / 8.0
		draw_circle(m, r * (0.45 + 0.55 * f), Color(ROT, (0.10 + 0.12 * k) * (1.0 - f * 0.85)), true, -1.0, true)
	# die Kohle: schiefer Klumpen, von innen glühend; obenauf dunkle Kruste, darin ein heller Riss
	var kohle := _klumpen(m, r * 0.52, 0.0)
	draw_colored_polygon(kohle, Color(ROT.lerp(GLUT, 0.45 * k), 1.0))
	draw_colored_polygon(_klumpen(m + Vector2(0.02, 0.06) * r, r * 0.34, 1.3), Color(GLUT.lerp(KERN, 0.5 * k), 0.85))
	var kruste := PackedVector2Array([m + Vector2(-0.50, -0.06) * r, m + Vector2(-0.30, -0.30) * r, m + Vector2(0.05, -0.34) * r,
		m + Vector2(0.38, -0.24) * r, m + Vector2(0.50, -0.04) * r, m + Vector2(0.20, -0.10) * r, m + Vector2(-0.10, -0.02) * r])
	draw_colored_polygon(kruste, Color(KOHLE, 0.9))
	draw_polyline(PackedVector2Array([m + Vector2(-0.28, -0.16) * r, m + Vector2(-0.02, -0.20) * r, m + Vector2(0.24, -0.14) * r]),
		Color(KERN, 0.25 + 0.6 * k), 1.0 * DP, true)

## unregelmäßiger, flacher Umriss (Glut liegt), [phase] verschiebt die Buckel
static func _klumpen(m: Vector2, r: float, phase: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 13:
		var w := TAU * i / 13.0
		p.append(m + Vector2(cos(w), sin(w) * 0.6) * r * (1.0 + 0.12 * sin(i * 2.7 + phase)))
	return p

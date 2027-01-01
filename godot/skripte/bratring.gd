class_name Bratring
extends Control
# 966 (DESIGN-BRS.md 8: „ein Ring (wenden im richtigen Moment, etwa 3 s)“; Chef 28.12., 18:46): der Ring des Kampfs beim Braten am
# Lagerfeuer. Aussehen, Farben und Satz wie kampf_ui.gd (1039, 785.12): ein grosser Ring zieht sich um den kleinen zusammen, der im
# Fenster aufleuchtet; nach dem Tippen bleibt er stehen (1094). Tippen irgendwo auf dem Schirm.
# K1-140 (Chef 01.01., 👍 454514483): beim Kochen, Brauen und Schmieden liegt um den festen Ring ein Band, so breit wie die Toleranz:
# steht der bewegte Ring darin, sitzt der Tipp. Breit ist leicht, schmal ist schwer. Die Schlösser bleiben ohne Band.

signal getippt(gut: bool)

const DP := AktionsKnopf.DP
const LEUCHT := Color("#FFF2C8")   # kampf_ui.gd RING_LEUCHT
const RADIUS_DP := 54.0
# Chef 30.12., 23:18 („einmal Kreis rein und Kreis raus treffen“, „von innen nach außen“): beim Knacken waechst der zweite Ring von innen
const SATZ_AUSSEN := {"de": "Tippen, wenn der kleine Ring auf dem großen liegt", "en": "Tap when the small ring lies on the large one"}
const SATZ := {"de": "Tippen, wenn der große Ring auf dem kleinen liegt", "en": "Tap when the large ring lies on the small one"}

var halt := false       # der Ring steht im Bild (laeuft oder nach dem Tippen fest)
var laeuft := false
var nach_aussen := false   # der bewegte Ring waechst aus der Mitte auf den festen zu
var band := false          # K1-140: die Toleranz als Band um den festen Ring
var t_ms := 0.0
var ring_ms := 1.0
var fenster := 1.0
var ort := Vector3.INF  # Welt: die Feuerstelle
var satz: Label

func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP   # nichts dahinter ist zu erreichen
	Zurueck.melde(self, func() -> void: pass)   # die Android-Taste oeffnet hier kein Menue
	satz = Stil.zeile(Sprache.t(SATZ), 16, Stil.TEXT)
	satz.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	satz.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	satz.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	satz.offset_left = 28 * DP; satz.offset_right = -28 * DP
	satz.offset_bottom = -72 * DP
	satz.grow_vertical = Control.GROW_DIRECTION_BEGIN
	satz.visible = false
	add_child(satz)

## Ring auf, warten bis getippt oder vorbei; true, wenn der Tipp hoechstens fenster_ms neben dem Schluss lag.
## [ringe]: die Zeit eines Rings oder eine Liste (Brauen): abwechselnd hinein und hinaus, nach dem ersten Fehler ist Schluss.
## [aussen] nennen nur die Schlösser (spiel.gd _knacke_truhe), sie bekommen kein Band
func lauf(ringe: Variant, fenster_ms: float, ort_: Vector3, aussen: Variant = null) -> bool:
	band = aussen == null
	var liste: Array = ringe if ringe is Array else [ringe]
	for i in liste.size():
		if i > 0: await get_tree().create_timer(float(Laden.sud_werte()["wechsel_s"])).timeout
		starte(float(liste[i]), fenster_ms, ort_, aussen == true or i % 2 == 1)
		if not await getippt: return false
	return true

func starte(ring_ms_: float, fenster_ms: float, ort_: Vector3, aussen: bool) -> void:
	nach_aussen = aussen
	satz.text = Sprache.t(SATZ_AUSSEN if aussen else SATZ)
	ring_ms = ring_ms_; fenster = fenster_ms; ort = ort_
	t_ms = 0.0
	halt = true; laeuft = true
	satz.visible = true

## Halbmesser des bewegten Rings zur Zeit [ms]
func radius(ms: float) -> float:
	var k := _rest(ms)
	return RADIUS_DP * DP * (1.0 - k if nach_aussen else 1.0 + 1.6 * k)

func _rest(ms: float) -> float: return maxf(1.0 - ms / ring_ms, -0.25)

## innerer und aeusserer Rand des Bands: wo der bewegte Ring steht, wenn das Fenster auf- und zugeht
func band_radien() -> Vector2:
	var a := radius(ring_ms - fenster)
	var b := radius(ring_ms + fenster)
	return Vector2(minf(a, b), maxf(a, b))

func _process(dt: float) -> void:
	if not laeuft: return
	t_ms += minf(dt, 0.1) * 1000.0   # ein haengendes Bild (App im Hintergrund) laesst den Ring nicht durchlaufen
	if t_ms > ring_ms + fenster: _antwort(false)
	queue_redraw()

func tippe() -> void:
	if laeuft: _antwort(absf(t_ms - ring_ms) <= fenster)

func _antwort(gut: bool) -> void:
	laeuft = false
	satz.visible = false
	queue_redraw()
	getippt.emit(gut)

func _gui_input(e: InputEvent) -> void:
	if Spielstaende.tipp(e) and e.is_pressed(): tippe()

func _draw() -> void:
	if not halt: return
	var c := size * 0.5
	var kam := get_viewport().get_camera_3d()
	if kam and ort != Vector3.INF and not kam.is_position_behind(ort): c = kam.unproject_position(ort)
	var r0 := RADIUS_DP * DP
	var jetzt := clampf(1.0 - absf(t_ms - ring_ms) / fenster, 0.0, 1.0)
	var dick := (3.0 + 1.5 * jetzt) * DP
	if band:
		var b := band_radien()
		draw_arc(c, (b.x + b.y) * 0.5, 0, TAU, 64, Color(0, 0, 0, 0.45), b.y - b.x, true)
		draw_arc(c, (b.x + b.y) * 0.5, 0, TAU, 64, Color(Stil.GOLD, 0.35 + 0.2 * jetzt), b.y - b.x, true)
	draw_arc(c, r0, 0, TAU, 64, Color(0, 0, 0, 0.6), dick + 2.5 * DP, true)
	draw_arc(c, r0, 0, TAU, 64, Stil.BRIGHT.lerp(LEUCHT, jetzt), dick, true)
	var a := clampf(1.0 - absf(_rest(t_ms)) * 0.4, 0.3, 1.0)
	var gross := radius(t_ms)
	draw_arc(c, gross, 0, TAU, 64, Color(0, 0, 0, 0.5 * a), 6.0 * DP, true)
	draw_arc(c, gross, 0, TAU, 64, Color(Stil.GOLD, a), 4.0 * DP, true)

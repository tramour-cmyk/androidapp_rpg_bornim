class_name Zeichenknopf
extends Button
# 425 (Chef 31.10., 21:30 zu Build 143: alte Menues mit Zeichen „super klasse“, neue „viel zu viel Text“; DESIGN-STIL.md 426):
# ein Eintrag im Menue „System“ wie alt (MenuSigns.kt Sign, 326): 80 dp breit, oben ein Kreis von 48 dp mit duennem Goldrand, darin
# ein gezeichnetes Zeichen (24 dp, Raster 22, Linie 1,5) oder ein Buchstabe, darunter der Name und in Gold der Wert. Antippen tut
# den naechsten Schritt (mit Klick), Gedrueckthalten erklaert den Eintrag in einem Fenster ueber dem Menue (Menue.erklaere).
# Farben (Homer 10:18): gegeben Gold, offen (Erklaerung offen) hell mit 1,5 dp Rand, aus Gold zu 45 % und Rand Veil.rim, das Zeichen
# dazu durchgestrichen. Arten wie alt (G): SAVE, ABOUT, RULES, MENU, BLOOD, TEMPO, TEXT, MAP, CONTROLS, STICK, HAND, STEPS;
# RUN ist der Stiefel des Rennknopfs (AktionsKnopf.stiefel), kein eigenes Zeichen.

const DP := AktionsKnopf.DP
const HALTEN := 0.4                  # Compose: Gedrueckthalten nach 400 ms (ViewConfiguration.longPressTimeoutMillis)

static var offen := ""               # MenuExplain.shown: der Eintrag, dessen Erklaerung offen ist

var wort := ""                       # Name des Eintrags
var wert = null                      # was eingestellt ist, oder null
var erklaerung := ""                 # der Satz zum Gedrueckthalten
var an := true
var zeichen := ""                    # Art (oben) oder ""
var buchstabe := ""                  # statt eines Zeichens: „DE“, „?“, „M“
var tat: Callable
var lang: Callable                   # Gedrueckthalten: wort, erklaerung
var kreis: Control
var _uhr := 0.0
var _hell_gezeichnet := false
# Chef 27.12. („damit man sieht, dass man es gedrückt hat“): der eben getippte Eintrag bleibt kurz hell, auch über den Neuaufbau des
# Menüs hinweg (menue.gd _tue baut nach jedem Tipp neu), darum am Namen und für alle Knöpfe gemeinsam
# Gegenprüfung Gemini 27.12.: nur am Namen leuchtete ein zweiter Knopf desselben Namens mit; darum auch die Stelle (der neu
# gebaute Knopf steht dort, wo der getippte stand)
static var getippt := ""
static var getippt_ort := Vector2.INF
static var getippt_bis := 0

static func rueckmeldung() -> Dictionary: return Zwischenbild.daten().get("knopf", {})

## gedrückt oder eben getippt: Zeichen und Ring hell, der Kreis erhaben gefüllt
func hell() -> bool:
	return an and (button_pressed or is_pressed() or (getippt == wort and Time.get_ticks_msec() < getippt_bis
			and global_position.distance_to(getippt_ort) <= minf(size.x, size.y)))
var _gehalten := false
var _ab := Vector2.INF

func _init(wort_: String, wert_, erklaerung_: String, tat_: Callable, lang_: Callable, an_ := true, zeichen_ := "", buchstabe_ := "") -> void:
	wort = wort_; wert = wert_; erklaerung = erklaerung_; tat = tat_; lang = lang_; an = an_; zeichen = zeichen_; buchstabe = buchstabe_
	tooltip_text = wort
	flat = true
	focus_mode = Control.FOCUS_NONE
	for z in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]: add_theme_stylebox_override(z, StyleBoxEmpty.new())
	var spalte := VBoxContainer.new()
	spalte.add_theme_constant_override("separation", 0)
	spalte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spalte.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(spalte)
	kreis = Control.new()
	kreis.custom_minimum_size = Vector2(48, 48) * DP
	kreis.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	kreis.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kreis.draw.connect(_zeichne)
	spalte.add_child(kreis)
	if buchstabe != "":
		var b := Stil.zeile(buchstabe, 22 if buchstabe.length() == 1 else 15, _tinte(), 1.0)
		b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.name = "Buchstabe"
		kreis.add_child(b)
	var l4 := Stil.luecke(4)
	l4.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spalte.add_child(l4)
	for t in [[wort, Stil.TEXT]] + ([[String(wert), Stil.GOLD]] if wert != null else []):
		var l := Stil.zeile(String(t[0]), 13, t[1])   # 326 (Homer 10:18): gemischt geschrieben in voller Groesse, Versalien nur fuer Ueberschriften
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spalte.add_child(l)
	button_down.connect(func(): _uhr = HALTEN; neu_zeichnen())
	button_up.connect(func(): _uhr = 0.0; neu_zeichnen())
	pressed.connect(func():
		if _gehalten: _gehalten = false; return
		getippt = wort
		getippt_ort = global_position
		getippt_bis = Time.get_ticks_msec() + int(rueckmeldung().get("gedrueckt_ms", 0))
		neu_zeichnen()
		var k := get_node_or_null("/root/Klang") if is_inside_tree() else null   # LocalClick: Sound.CLICK zu 35 %
		if k: k.effekt("click", 0.35)
		tat.call())
	gui_input.connect(_eingabe)
	set_process(true)

# Column(Modifier.width(80.dp)): der Knopf so gross wie Kreis, Name und Wert (Button nimmt _get_minimum_size nicht)
func _ready() -> void:
	var s: Vector2 = get_child(0).get_combined_minimum_size()
	custom_minimum_size = Vector2(maxf(80 * DP, s.x), s.y)

# verschoben zum Rollen (ueber 12 dp) tut nichts, wie Compose ueber der Beruehrschwelle
func _eingabe(e: InputEvent) -> void:
	var wo: Vector2 = get_global_transform_with_canvas() * e.position if "position" in e else Vector2.ZERO   # 571: auf dem Schirm, die Liste rollt mit
	if (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed: _ab = wo; _gehalten = false
	elif (e is InputEventScreenDrag or e is InputEventMouseMotion) and _ab != Vector2.INF and wo.distance_to(_ab) > 12 * DP:
		_uhr = 0.0; _gehalten = true   # gerollt: weder Erklaerung noch Tippen

func _process(d: float) -> void:
	if _hell_gezeichnet != hell(): neu_zeichnen()   # die Rückmeldung erlischt nach gedrueckt_ms
	if _uhr <= 0.0: return
	_uhr -= d
	if _uhr > 0.0: return
	_uhr = 0.0
	if not button_pressed and not is_pressed(): return
	_gehalten = true
	lang.call(wort, erklaerung)

func _tinte() -> Color:
	if offen == wort or hell(): return Stil.BRIGHT
	return Stil.GOLD if an else Color(Stil.GOLD, 0.45)

func neu_zeichnen() -> void:
	kreis.queue_redraw()
	var b := kreis.get_node_or_null("Buchstabe")
	if b: (b as Label).add_theme_color_override("font_color", _tinte())

func _zeichne() -> void:
	_hell_gezeichnet = hell()
	var auf := offen == wort or _hell_gezeichnet
	var r := kreis.size.x / 2
	var breit := (1.5 if auf else 1.0) * DP
	if _hell_gezeichnet:
		kreis.draw_circle(kreis.size / 2, r, Stil.RAISED)
		if bool(rueckmeldung().get("linie", false)):
			var fein := float(rueckmeldung().get("linie_dp", 0.0)) * DP
			kreis.draw_arc(kreis.size / 2, r + breit + fein, 0, TAU, 64, Stil.GOLD, fein, true)
	kreis.draw_arc(kreis.size / 2, r - breit / 2, 0, TAU, 64, Stil.BRIGHT if auf else (Stil.GOLD if an else Stil.RIM), breit, true)
	var s := 24 * DP
	var o := (kreis.size - Vector2(s, s)) / 2
	# 991 (Chef 11.11., 20:24, t277: „Unsterblich ist auch aus … das fehlt dann da“): aus ist auch bei Buchstabe und Stiefel
	# durchgestrichen wie bei den Zeichen (glyphe), nicht nur matt
	var strich := func() -> void: kreis.draw_line(o + Vector2(3, 20) * s / 22.0, o + Vector2(19, 2) * s / 22.0, _tinte(), 1.5 * s / 22.0, true)
	if buchstabe != "":
		if not an: strich.call()
		return
	if zeichen == "RUN":
		AktionsKnopf.stiefel(kreis, o, s / 24.0, _tinte())
		if not an: strich.call()
		return
	if zeichen != "": Zeichenknopf.glyphe(kreis, zeichen, o, s / 22.0, _tinte(), an)

# MenuSigns.kt drawGlyph: Raster 22, Linie 1,5, runde Enden; gefuellt nur Punkte, das Dreieck des Textes und die Sohlen
static func glyphe(ci: CanvasItem, g: String, o: Vector2, u: float, c: Color, an_: bool) -> void:
	var w := 1.5 * u
	var P := func(x: float, y: float) -> Vector2: return o + Vector2(x, y) * u
	var linie := func(x1: float, y1: float, x2: float, y2: float) -> void: ci.draw_line(P.call(x1, y1), P.call(x2, y2), c, w, true)
	var zug := func(pkt: Array, zu := false) -> void:
		var q := PackedVector2Array()
		for p in pkt: q.append(P.call(p.x, p.y))
		if zu: q.append(q[0])
		ci.draw_polyline(q, c, w, true)
	var ring := func(m: Vector2, r: float) -> void: ci.draw_arc(P.call(m.x, m.y), r * u, 0, TAU, 48, c, w, true)
	var punkt := func(m: Vector2, r: float) -> void: ci.draw_circle(P.call(m.x, m.y), r * u, c)
	match g:
		"SAVE":   # ein Buch mit Lesezeichen
			zug.call([Vector2(5, 3), Vector2(17, 3), Vector2(17, 19), Vector2(5, 19)], true)
			linie.call(8, 3, 8, 19)
			zug.call([Vector2(12, 3), Vector2(12, 9), Vector2(13.5, 7.5), Vector2(15, 9), Vector2(15, 3)])
		"ABOUT":
			ring.call(Vector2(11, 11), 9); punkt.call(Vector2(11, 7), 1.1); linie.call(11, 10, 11, 15.5)
		"RULES":   # ein offenes Buch
			var p: Array = [Vector2(11, 6)]
			p += _quad(Vector2(11, 6), Vector2(7, 3.5), Vector2(2.5, 5))
			p.append(Vector2(2.5, 18))
			p += _quad(Vector2(2.5, 18), Vector2(7, 16.5), Vector2(11, 19))
			p += _quad(Vector2(11, 19), Vector2(15, 16.5), Vector2(19.5, 18))
			p.append(Vector2(19.5, 5))
			p += _quad(Vector2(19.5, 5), Vector2(15, 3.5), Vector2(11, 6))
			p.append(Vector2(11, 19))
			zug.call(p)
			linie.call(5, 9, 8.5, 9.5); linie.call(5, 12.5, 8.5, 13); linie.call(13.5, 9.5, 17, 9); linie.call(13.5, 13, 17, 12.5)
		"MENU":   # ein Turm mit drei Zinnen (Homer 10:18: kein Tor, das ist „Eintreten“)
			var k := 22.0 / 24.0
			var t: Array = []
			for q in [[8.5, 21], [8.5, 10], [6, 8], [6, 2.5], [8.8, 2.5], [8.8, 6], [10.6, 6], [10.6, 2.5], [13.4, 2.5], [13.4, 6], [15.2, 6],
					[15.2, 2.5], [18, 2.5], [18, 8], [15.5, 10], [15.5, 21]]:
				t.append(Vector2(q[0], q[1]) * k)
			zug.call(t)
			linie.call(4 * k, 21 * k, 20 * k, 21 * k)
		"BLOOD":   # ein Tropfen
			var p: Array = [Vector2(11, 3)]
			p += _kubisch(Vector2(11, 3), Vector2(13, 8), Vector2(17, 11), Vector2(17, 14))
			p += _kubisch(Vector2(17, 14), Vector2(17, 18), Vector2(14, 20), Vector2(11, 20))
			p += _kubisch(Vector2(11, 20), Vector2(8, 20), Vector2(5, 18), Vector2(5, 14))
			p += _kubisch(Vector2(5, 14), Vector2(5, 11), Vector2(9, 8), Vector2(11, 3))
			zug.call(p)
		"TEMPO":   # ein Metronom
			zug.call([Vector2(5, 19), Vector2(17, 19), Vector2(13.5, 3), Vector2(8.5, 3)], true)
			linie.call(11, 16, 16.5, 6); punkt.call(Vector2(14.6, 9.5), 1.2)
		"TEXT":
			linie.call(4, 6, 18, 6); linie.call(4, 11, 18, 11); linie.call(4, 16, 11, 16)
			ci.draw_colored_polygon(PackedVector2Array([P.call(14, 14), P.call(18, 16.5), P.call(14, 19)]), c)
		"MAP":   # eine Lupe mit Plus
			ring.call(Vector2(9, 9), 6); linie.call(13.5, 13.5, 19, 19); linie.call(9, 6.5, 9, 11.5); linie.call(6.5, 9, 11.5, 9)
		"CONTROLS":
			ring.call(Vector2(11, 11), 9); punkt.call(Vector2(13, 9), 3.5)
		"STICK":   # innerer Kreis, aussen der Ring gestrichelt (2 an, 2 aus)
			ring.call(Vector2(11, 11), 4)
			var n := int(round(TAU * 9 / 4.0))
			for i in n:
				var a0 := TAU * i / n
				ci.draw_arc(P.call(11, 11), 9 * u, a0, a0 + TAU / n / 2, 4, c, 1.0 * u, true)
		"HAND":   # ein Pfeil zur Seite, wo der Knopf sitzt
			linie.call(4, 11, 17, 11); zug.call([Vector2(13, 6.5), Vector2(17.5, 11), Vector2(13, 15.5)]); punkt.call(Vector2(17.5, 11), 2)
		"GFX":   # 698 Grafik: ein Bild im Rahmen, Berg und Sonne
			zug.call([Vector2(3, 5), Vector2(19, 5), Vector2(19, 17), Vector2(3, 17)], true)
			zug.call([Vector2(4.5, 15.5), Vector2(9, 10), Vector2(12, 13), Vector2(14, 11), Vector2(17.5, 15.5)])
			punkt.call(Vector2(15, 8.2), 1.4)
		"STEPS":   # zwei Sohlen mit Absatz, versetzt
			for ov in [[Vector2(6.5, 11.75), Vector2(2.5, 3.75)], [Vector2(6.5, 18.1), Vector2(1.9, 1.8)], [Vector2(15, 5.75), Vector2(2.5, 3.75)], [Vector2(15, 12.1), Vector2(1.9, 1.8)]]:
				var q := PackedVector2Array()
				for i in 24: q.append(P.call(ov[0].x + ov[1].x * cos(TAU * i / 24), ov[0].y + ov[1].y * sin(TAU * i / 24)))
				ci.draw_colored_polygon(q, c)
		# 425 Testmenue (Chef 31.10., 22:5x: „im Testmenü gerne auch sinnvolle Icons“), nach DESIGN-STIL „Zeichen“: Linie, nie gefuellt
		# ausser Punkten
		"FPS":   # ein Tacho: Bogen unten offen, Zeiger
			ci.draw_arc(P.call(11, 13), 8 * u, deg_to_rad(150), deg_to_rad(390), 32, c, w, true)
			linie.call(11, 13, 15.5, 7.5); punkt.call(Vector2(11, 13), 1.3)
			for a in [150.0, 210.0, 270.0, 330.0, 390.0]:
				var d := Vector2.from_angle(deg_to_rad(a))
				linie.call(11 + d.x * 6, 13 + d.y * 6, 11 + d.x * 7.6, 13 + d.y * 7.6)
		"PIN":   # eine Stecknadel auf der Karte
			var p: Array = [Vector2(11, 20)]
			p += _quad(Vector2(11, 20), Vector2(4, 12), Vector2(5, 8))
			p += _kubisch(Vector2(5, 8), Vector2(6, 2), Vector2(16, 2), Vector2(17, 8))
			p += _quad(Vector2(17, 8), Vector2(18, 12), Vector2(11, 20))
			zug.call(p); ring.call(Vector2(11, 8), 2.5)
		"COIN":   # zwei Muenzen, die vordere mit Rand
			ring.call(Vector2(9, 12), 6.5); ring.call(Vector2(9, 12), 4)
			ci.draw_arc(P.call(14, 9), 6.5 * u, deg_to_rad(-120), deg_to_rad(75), 24, c, w, true)
		"HEAL":   # ein Kreuz im Umriss
			zug.call([Vector2(8, 3), Vector2(14, 3), Vector2(14, 8), Vector2(19, 8), Vector2(19, 14), Vector2(14, 14), Vector2(14, 19),
				Vector2(8, 19), Vector2(8, 14), Vector2(3, 14), Vector2(3, 8), Vector2(8, 8)], true)
		"SUPPLY":   # eine Flasche mit Korken
			zug.call([Vector2(9, 3), Vector2(13, 3)]); zug.call([Vector2(9.5, 3), Vector2(9.5, 7.5)]); zug.call([Vector2(12.5, 3), Vector2(12.5, 7.5)])
			var p: Array = [Vector2(9.5, 7.5)]
			p += _quad(Vector2(9.5, 7.5), Vector2(4.5, 10), Vector2(4.5, 14))
			p += _kubisch(Vector2(4.5, 14), Vector2(4.5, 21), Vector2(17.5, 21), Vector2(17.5, 14))
			p += _quad(Vector2(17.5, 14), Vector2(17.5, 10), Vector2(12.5, 7.5))
			zug.call(p); linie.call(6, 14, 16, 14)
		"SWORD":   # ein Schwert schraeg, Spitze oben rechts; 425 (Pruefer 01.11.: „zu klein“): Klinge als Umriss ueber die ganze Diagonale
			zug.call([Vector2(9.4, 14.4), Vector2(19.1, 4.7), Vector2(20.4, 1.6), Vector2(17.3, 2.9), Vector2(7.6, 12.6)])
			linie.call(4.5, 9.5, 12.5, 17.5); linie.call(8.5, 13.5, 4, 18); punkt.call(Vector2(3, 19), 1.5)
		"SHIELD":   # ein Wappenschild
			var p: Array = [Vector2(4, 4), Vector2(18, 4), Vector2(18, 10)]
			p += _quad(Vector2(18, 10), Vector2(18, 17), Vector2(11, 20))
			p += _quad(Vector2(11, 20), Vector2(4, 17), Vector2(4, 10))
			zug.call(p, true); linie.call(11, 4, 11, 20)
		"CLOCK":   # eine Uhr mit Zeigern
			ring.call(Vector2(11, 11), 9); linie.call(11, 11, 11, 5.5); linie.call(11, 11, 15, 13); punkt.call(Vector2(11, 11), 1.1)
		"HOME":   # ein Haus mit Giebel und Tuer
			zug.call([Vector2(3, 11), Vector2(11, 3.5), Vector2(19, 11)]); zug.call([Vector2(5.5, 9), Vector2(5.5, 19.5), Vector2(16.5, 19.5), Vector2(16.5, 9)])
			zug.call([Vector2(9, 19.5), Vector2(9, 14), Vector2(13, 14), Vector2(13, 19.5)])
		"FLAG":   # eine Fahne am Ziel
			linie.call(5, 3, 5, 20); zug.call([Vector2(5, 4), Vector2(17, 4), Vector2(14, 8), Vector2(17, 12), Vector2(5, 12)]); linie.call(2.5, 20, 9, 20)
		"SKULL":   # ein Schaedel: Gegner
			var p: Array = [Vector2(6, 16)]
			p += _kubisch(Vector2(6, 16), Vector2(2, 12), Vector2(3, 3), Vector2(11, 3))
			p += _kubisch(Vector2(11, 3), Vector2(19, 3), Vector2(20, 12), Vector2(16, 16))
			p += [Vector2(16, 19.5), Vector2(6, 19.5), Vector2(6, 16)]
			zug.call(p); ring.call(Vector2(8, 11), 2); ring.call(Vector2(14, 11), 2); linie.call(11, 15, 11, 17); linie.call(9, 17, 9, 19.5); linie.call(13, 17, 13, 19.5)
		"GEM":   # ein geschliffener Stein: Beute
			zug.call([Vector2(6, 4), Vector2(16, 4), Vector2(20, 9), Vector2(11, 20), Vector2(2, 9)], true)
			linie.call(2, 9, 20, 9); zug.call([Vector2(6, 4), Vector2(8.5, 9), Vector2(11, 20)]); zug.call([Vector2(16, 4), Vector2(13.5, 9), Vector2(11, 20)])
			linie.call(8.5, 9, 11, 4); linie.call(11, 4, 13.5, 9)
		"MUSIC":   # 489 wie alt (App.kt SignGlyph): zwei Noten mit Balken, Köpfe gefüllt
			for m in [Vector2(5.75, 16.6), Vector2(15.25, 14.6)]:
				var q := PackedVector2Array()
				for i in 24: q.append(P.call(m.x + 2.75 * cos(TAU * i / 24), m.y + 2.1 * sin(TAU * i / 24)))
				ci.draw_colored_polygon(q, c)
			linie.call(8.2, 16.5, 8.2, 4.5); linie.call(17.7, 14.5, 17.7, 2.5)
			ci.draw_line(P.call(8.2, 4.5), P.call(17.7, 2.5), c, 2.2 * u, true)
		"SOUND":   # 489 wie alt: Lautsprecher, an mit zwei Wellen
			zug.call([Vector2(3, 8.5), Vector2(7, 8.5), Vector2(11.5, 4.5), Vector2(11.5, 17.5), Vector2(7, 13.5), Vector2(3, 13.5)], true)
			if an_:
				ci.draw_arc(P.call(13, 11), 4 * u, deg_to_rad(-45), deg_to_rad(45), 12, c, w, true)
				ci.draw_arc(P.call(14, 11), 7 * u, deg_to_rad(-50), deg_to_rad(50), 16, c, w, true)
		"DICE":   # ein Wuerfel mit drei Augen: Zufall, Eroeffnung
			zug.call([Vector2(4, 4), Vector2(18, 4), Vector2(18, 18), Vector2(4, 18)], true)
			punkt.call(Vector2(7.5, 7.5), 1.4); punkt.call(Vector2(11, 11), 1.4); punkt.call(Vector2(14.5, 14.5), 1.4)
	if not an_: linie.call(3, 20, 19, 2)

static func _quad(a: Vector2, b: Vector2, e: Vector2) -> Array:
	var r := []
	for i in range(1, 11):
		var t := i / 10.0
		r.append(a.lerp(b, t).lerp(b.lerp(e, t), t))
	return r

static func _kubisch(a: Vector2, b: Vector2, c: Vector2, e: Vector2) -> Array:
	var r := []
	for i in range(1, 13):
		var t := i / 12.0
		r.append(a.bezier_interpolate(b, c, e, t))
	return r

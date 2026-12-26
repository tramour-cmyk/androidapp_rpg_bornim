class_name Wirkzeichen
extends RefCounted
## Wirkung-Anzeige im Kampf (Chef 26.12.: „Nach dem Motto +3 und man tippt an und dann sieht man alles“; Daumen auf Telegram zur
## Zeile unten und einem kleinen Zeichen je Gegner): die Wirkungen einer Figur als Linienzeichen mit Restrunden statt als Wörter.
## Gute Wirkung: runder Kasten, kräftiger Rand in BRIGHT, erhabener Grund. Schlechte: zwei Ecken abgeschrägt, dünner Rand, schwarz;
## die Form trägt den Unterschied, nicht die Farbe allein (DESIGN-STIL „Zeichen“). Passt nicht alles in die Zeile, steht hinten „+N“.
## Eine Wirkung ist [Kennung, Restrunden, gut, Zeichen]; Maße, Rangfolge und der Abschalter der Gegnerzeichen: regeln/wirkanzeige.json.

const Mars := preload("res://regeln/mars.gd")
const DATEN := "res://regeln/wirkanzeige.json"
const MANGEL := Color("b08a80")      # wie Spielstaende.MANGEL
const ANGABE := Color("cfc3ab")      # wie Spielstaende.ANGABE
const RASTER := 24.0                 # die Zeichen sind im Raster 24 × 24 gezeichnet (DESIGN-STIL „Zeichen“)
const PLUS := "+"

static var _daten: Dictionary = {}


static func daten() -> Dictionary:
	if _daten.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATEN))
		if d is Dictionary:
			_daten = d
	return _daten


static func wert(name: String) -> float:
	return float(daten()[name])


## Zeichen an den Gegnern in der Arena (aus, sobald die sichtbaren Effekte an der Figur tragen)
static func gegner_zeichen() -> bool:
	return bool(daten().get("gegner_zeichen", true))


## das Linienzeichen eines Kampftranks nach seinem Regelnamen
static func trank_zeichen(regel: String) -> String:
	return String((daten().get("trank_zeichen", {}) as Dictionary).get(regel, "TRANK"))


## das Linienzeichen einer guten Wirkung aus Zauber oder Kampfhandlung (Z_BANN, Z_HAUT, Z_BEISTAND, H_SCHILDWALL)
static func segen_zeichen(was: String) -> String:
	return String((daten().get("segen_zeichen", {}) as Dictionary).get(was, "BANN"))


static func bogen(m: Vector2, r: float, von: float, bis: float, n := 16) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i: int in n + 1:
		var w := deg_to_rad(lerpf(von, bis, float(i) / n))
		p.append(m + Vector2(cos(w), sin(w)) * r)
	return p


static func kurve(a: Vector2, b: Vector2, c: Vector2, n := 12) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i: int in n + 1:
		var t := float(i) / n
		p.append(a.lerp(b, t).lerp(b.lerp(c, t), t))
	return p


## die Linien eines Zeichens im Raster 24 × 24: [Linien kräftig, Linien fein, Punkte]
static func zeichen(art: String) -> Array:
	match art:
		"BLEED":     # Tropfen
			var t := PackedVector2Array([Vector2(12, 2.5)])
			t.append_array(bogen(Vector2(12, 14.5), 6.5, -25, 205))
			t.append(Vector2(12, 2.5))
			return [[t], [], []]
		"POISON":     # Schädel
			var s := bogen(Vector2(12, 10), 7, 160, 380)
			s.append_array(PackedVector2Array([Vector2(16, 16), Vector2(16, 20.5), Vector2(8, 20.5), Vector2(8, 16), s[0]]))
			return [[s], [PackedVector2Array([Vector2(10.7, 17.5), Vector2(10.7, 20.5)]), PackedVector2Array([Vector2(13.3, 17.5), Vector2(13.3, 20.5)])],
				[Vector2(9.2, 10.5), Vector2(14.8, 10.5)]]
		"BURN":     # Flamme mit Zunge
			return [[PackedVector2Array([Vector2(12, 21), Vector2(7.5, 19), Vector2(6, 14.5), Vector2(7.5, 10.5), Vector2(9.5, 8), Vector2(10, 11.5), Vector2(12, 7.5),
				Vector2(13, 2.5), Vector2(16.5, 7.5), Vector2(18, 12), Vector2(17.5, 16.5), Vector2(15.5, 19.5), Vector2(12, 21)])],
				[PackedVector2Array([Vector2(12, 21), Vector2(10, 17.5), Vector2(12, 13.5), Vector2(14, 17.5), Vector2(12, 21)])], []]
		"BLIND":     # Auge, durchgestrichen
			var lid := kurve(Vector2(3, 12), Vector2(12, 2), Vector2(21, 12))
			lid.append_array(kurve(Vector2(21, 12), Vector2(12, 22), Vector2(3, 12)))
			return [[lid, bogen(Vector2(12, 12), 3.2, 0, 360), PackedVector2Array([Vector2(4.5, 20), Vector2(19.5, 4)])], [], []]
		"STUN":     # Wirbel über dem Kopf: Spirale mit zwei Funken
			var w := PackedVector2Array()
			for i: int in 29:
				var a := deg_to_rad(i * 26.0)
				w.append(Vector2(12, 13) + Vector2(cos(a), sin(a)) * (1.2 + i * 0.26))
			return [[w], [], [Vector2(5, 5), Vector2(19.5, 6)]]
		"SLOW":     # Sanduhr
			return [[PackedVector2Array([Vector2(6, 3.5), Vector2(18, 3.5)]), PackedVector2Array([Vector2(6, 20.5), Vector2(18, 20.5)]),
				PackedVector2Array([Vector2(7.5, 3.5), Vector2(7.5, 7), Vector2(12, 12), Vector2(16.5, 7), Vector2(16.5, 3.5)]),
				PackedVector2Array([Vector2(7.5, 20.5), Vector2(7.5, 17), Vector2(12, 12), Vector2(16.5, 17), Vector2(16.5, 20.5)])],
				[PackedVector2Array([Vector2(9.5, 18.5), Vector2(14.5, 18.5)])], [Vector2(12, 15.5)]]
		"DRUNK":     # Krug
			return [[PackedVector2Array([Vector2(5, 7), Vector2(5, 20.5), Vector2(15, 20.5), Vector2(15, 7), Vector2(5, 7)]), bogen(Vector2(15, 13.5), 4.5, -80, 80, 10)],
				[PackedVector2Array([Vector2(5, 10.5), Vector2(15, 10.5)])], [Vector2(8, 4.5), Vector2(11.5, 3.5)]]
		"WEAK":     # gebrochene Klinge
			return [[PackedVector2Array([Vector2(5, 20), Vector2(10.5, 14.5)]), PackedVector2Array([Vector2(7, 13), Vector2(12, 18)]),
				PackedVector2Array([Vector2(10.5, 14.5), Vector2(13.5, 11.5), Vector2(12.5, 9.5)]),
				PackedVector2Array([Vector2(15.5, 9.5), Vector2(20, 5), Vector2(20.5, 3.5), Vector2(19, 4), Vector2(14.5, 8.5)])], [], []]
		"STEIN":     # Felsbrocken: runder Rücken, flacher Fuß, Risse
			return [[PackedVector2Array([Vector2(2.5, 20), Vector2(3.5, 14.5), Vector2(6, 9.5), Vector2(10.5, 5.5), Vector2(15.5, 5), Vector2(19, 8), Vector2(21, 13.5),
				Vector2(21.5, 20), Vector2(2.5, 20)])],
				[PackedVector2Array([Vector2(10.5, 5.5), Vector2(12.5, 9.5), Vector2(10.5, 13), Vector2(12, 16)]), PackedVector2Array([Vector2(19, 8), Vector2(16.5, 11), Vector2(17.5, 14)]),
				PackedVector2Array([Vector2(3.5, 14.5), Vector2(6.5, 15.5)])], []]
		"BANN":     # Schild mit Bannkreis
			return [[PackedVector2Array([Vector2(4.5, 4), Vector2(19.5, 4), Vector2(19.5, 12), Vector2(17, 17), Vector2(12, 21), Vector2(7, 17), Vector2(4.5, 12), Vector2(4.5, 4)])],
				[bogen(Vector2(12, 10.5), 3.2, 0, 360)], []]
		"HAUT":     # Gestalt mit Hülle: Kopf und Schultern, darüber ein Bogen
			return [[bogen(Vector2(12, 9), 3.2, 0, 360), PackedVector2Array([Vector2(5.5, 21), Vector2(6.5, 16.5), Vector2(9.5, 14.5), Vector2(14.5, 14.5), Vector2(17.5, 16.5), Vector2(18.5, 21)])],
				[bogen(Vector2(12, 12), 9.5, 180, 360, 18)], []]
		"BEISTAND":     # Stern mit vier Strahlen
			return [[PackedVector2Array([Vector2(12, 2.5), Vector2(14, 10), Vector2(21.5, 12), Vector2(14, 14), Vector2(12, 21.5), Vector2(10, 14), Vector2(2.5, 12), Vector2(10, 10),
				Vector2(12, 2.5)])], [], []]
		"WALL":     # zwei Schilde nebeneinander
			return [[PackedVector2Array([Vector2(2.5, 5), Vector2(11, 5), Vector2(11, 13), Vector2(6.75, 19.5), Vector2(2.5, 13), Vector2(2.5, 5)]),
				PackedVector2Array([Vector2(13, 5), Vector2(21.5, 5), Vector2(21.5, 13), Vector2(17.25, 19.5), Vector2(13, 13), Vector2(13, 5)])], [], []]
		"SCHALE":     # dampfende Schale
			return [[PackedVector2Array([Vector2(3, 12), Vector2(21, 12)]), bogen(Vector2(12, 12), 8.5, 0, 180, 14), PackedVector2Array([Vector2(8.5, 20.5), Vector2(15.5, 20.5)])],
				[PackedVector2Array([Vector2(9, 9), Vector2(8, 7), Vector2(9.5, 5), Vector2(8.5, 3)]), PackedVector2Array([Vector2(14.5, 9), Vector2(13.5, 7), Vector2(15, 5), Vector2(14, 3)])], []]
		"AXT":     # Axt: Stiel schräg, Blatt oben
			return [[PackedVector2Array([Vector2(5, 21), Vector2(15.5, 7)]),
				PackedVector2Array([Vector2(11, 8), Vector2(11.5, 4), Vector2(14.5, 2.5), Vector2(18.5, 3.5), Vector2(21.5, 7), Vector2(22, 11.5), Vector2(20, 14.5), Vector2(18.5, 11),
				Vector2(15.5, 8.5), Vector2(11, 8)])], [], []]
		_:     # ein Trank ohne eigenes Zeichen: Flasche
			return [[PackedVector2Array([Vector2(10, 3), Vector2(14, 3)]), PackedVector2Array([Vector2(10.5, 3), Vector2(10.5, 9), Vector2(6, 16), Vector2(6, 20.5), Vector2(18, 20.5),
				Vector2(18, 16), Vector2(13.5, 9), Vector2(13.5, 3)])], [PackedVector2Array([Vector2(7, 15), Vector2(17, 15)])], []]


static func mal(c: CanvasItem, art: String, o: Vector2, gr: float, farbe: Color, dp: float) -> void:
	var z: Array = zeichen(art)
	var s := gr / RASTER
	for stufe: int in 2:
		for l: PackedVector2Array in z[stufe]:
			var q := PackedVector2Array()
			for p: Vector2 in l:
				q.append(o + p * s)
			c.draw_polyline(q, farbe, maxf((1.6 if stufe == 0 else 1.1) * s, 1.2 * dp), true)
	for p: Vector2 in z[2]:
		c.draw_circle(o + p * s, 1.4 * s, farbe)


static func schrift(ui: Variant) -> int:
	return int(ui.sp(wert("schrift_sp")))


## Höhe einer Zeile
static func hoch(ui: Variant) -> float:
	return maxf(wert("zeile_dp") * ui.dp, schrift(ui) * 1.25 + wert("rand_dp") * ui.dp)


## Breite eines Felds; eine dauerhafte Wirkung (Mars.LASTING) steht ohne Zahl, wie die Schilder bisher
static func breit(ui: Variant, e: Array) -> float:
	var dp: float = ui.dp
	var rand := wert("rand_dp") * dp
	var zw: float = ui.font.get_string_size(str(e[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, schrift(ui)).x
	if e[0] == PLUS:
		return zw + 2.0 * rand + 2.0 * dp
	if int(e[1]) >= Mars.LASTING:
		return rand + wert("zeichen_dp") * dp + rand
	return rand + wert("zeichen_dp") * dp + 2.0 * dp + zw + rand


static func _rang(e: Array) -> int:
	return int((daten().get("rang", {}) as Dictionary).get(e[0], daten().get("rang_sonst", 2)))


## das Wichtigste zuerst: was den Zug nimmt, dann was Leben kostet, dann die kürzeste Restdauer
static func wichtig(liste: Array) -> Array:
	var l: Array = liste.duplicate()
	l.sort_custom(func(a: Array, b: Array) -> bool: return _rang(a) < _rang(b) if _rang(a) != _rang(b) else int(a[1]) < int(b[1]))
	return l


## eine Zeile der Breite [max_b] mit höchstens [hoechst] Zeichen: so viele der wichtigsten wie passen (gute links), der Rest als „+N“.
## Rückgabe wie lage()
## ([nur_plus]: passt nicht einmal ein Zeichen mit „+N“, steht nur „+N“; sonst steht das erste Zeichen immer)
static func eine_zeile(ui: Variant, liste: Array, max_b: float, hoechst := 99, nur_plus := false) -> Array:
	var w: Array = wichtig(liste)
	var probe: Array = lage(ui, w, max_b, hoechst, nur_plus)
	var n: int = (probe[0] as Array).filter(func(f: Array) -> bool: return f[1][0] != PLUS).size()
	var vorn: Array = w.slice(0, n)
	vorn.sort_custom(func(a: Array, b: Array) -> bool: return a[2] and not b[2])
	return lage(ui, vorn + w.slice(n), max_b, n)


## Lage der Felder in einer Zeile: [[Vector2, Wirkung], …], Größe, Ort des Trennstrichs zwischen gut und schlecht (oder null)
static func lage(ui: Variant, liste: Array, max_b: float, hoechst: int, nur_plus := false) -> Array:
	var dp: float = ui.dp
	var luecke := wert("luecke_dp") * dp
	var zeigen: Array = liste.slice(0, hoechst)
	var rest: int = liste.size() - zeigen.size()
	# so breit wie die größte mögliche Zahl: „+9“ bis neun Wirkungen, darüber zweistellig (vorher lief „+11“ über)
	var plus_b := breit(ui, [PLUS, PLUS + "9".repeat(str(liste.size()).length()), false, ""])
	var felder: Array = []
	var x := 0.0
	var strich: Variant = null
	var war_gut: Variant = null
	var nr := -1
	for e: Array in zeigen:
		nr += 1
		var w := breit(ui, e)
		var wechsel: bool = war_gut != null and war_gut != e[2]
		var vor := (wert("wechsel_dp") * dp if wechsel else luecke) if x > 0.0 else 0.0
		var danach: float = plus_b + luecke if rest > 0 or nr < zeigen.size() - 1 else 0.0
		if x + vor + w + danach > max_b and (x > 0.0 or nur_plus):
			rest += zeigen.size() - nr
			break
		if wechsel and vor > 0.0:
			strich = Vector2(x + vor / 2.0, 0.0)
		x += vor
		felder.append([Vector2(x, 0.0), e])
		x += w
		war_gut = e[2]
	if rest > 0:
		var e2: Array = [PLUS, "+%d" % rest, false, ""]
		felder.append([Vector2(x + (luecke if x > 0.0 else 0.0), 0.0), e2])
		x += (luecke if x > 0.0 else 0.0) + breit(ui, e2)
	return [felder, Vector2(x, hoch(ui)), strich]


## ein Feld an [pos]
## ([h] die Höhe des Felds, ohne Angabe hoch(); im Kasten die Höhe der Namenszeile)
static func zelle(c: CanvasItem, ui: Variant, pos: Vector2, e: Array, h := -1.0) -> void:
	var dp: float = ui.dp
	var fs := schrift(ui)
	var rand := wert("rand_dp") * dp
	var gr := wert("zeichen_dp") * dp
	var r := Rect2(pos, Vector2(breit(ui, e), hoch(ui) if h < 0.0 else h))
	var grund := pos.y + r.size.y / 2.0 + fs * 0.34
	if e[0] == PLUS:     # „+2“: weitere Wirkungen, schlichter Kasten
		c.draw_rect(r, Color.BLACK)
		c.draw_rect(r, ui.RIM, false, dp)
		c.draw_string(ui.font, Vector2(pos.x + rand + dp, grund), str(e[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, ANGABE)
		return
	var farbe: Color = ui.BRIGHT if e[2] else MANGEL
	if e[2]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = ui.RAISED
		sb.border_color = farbe
		sb.set_border_width_all(roundi(1.5 * dp))
		sb.set_corner_radius_all(roundi(wert("rund_dp") * dp))
		sb.anti_aliasing = true
		c.draw_style_box(sb, r)
	else:
		var k := wert("ecke_dp") * dp
		var eck := PackedVector2Array([r.position, Vector2(r.end.x - k, r.position.y), Vector2(r.end.x, r.position.y + k), r.end, Vector2(r.position.x + k, r.end.y),
			Vector2(r.position.x, r.end.y - k), r.position])
		c.draw_colored_polygon(eck, Color.BLACK)
		c.draw_polyline(eck, farbe, dp, true)
	mal(c, String(e[3]), Vector2(pos.x + rand, pos.y + (r.size.y - gr) / 2.0), gr, farbe, dp)
	if int(e[1]) < Mars.LASTING:
		c.draw_string(ui.font, Vector2(pos.x + rand + gr + 2.0 * dp, grund), str(e[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, farbe if e[2] else ui.TEXT)


## zeichnet eine Lage aus lage() ab [pos]
static func male(c: CanvasItem, ui: Variant, pos: Vector2, l: Array, h := -1.0) -> void:
	var hh: float = hoch(ui) if h < 0.0 else h
	for f: Array in l[0]:
		zelle(c, ui, pos + (f[0] as Vector2), f[1], hh)
	if l[2] != null:
		var s: Vector2 = l[2]
		c.draw_line(pos + s + Vector2(0, 2.0 * ui.dp), pos + s + Vector2(0, hh - 2.0 * ui.dp), ui.RIM, maxf(1.0, 0.8 * ui.dp))


## die Zeichen im Kasten von Held und Gefährte. Bello 26.12., 18:07 (Weg B): der Kasten bleibt so hoch wie ohne Anzeige, damit die
## Kampfszene nicht kleiner wird (mit eigener Zeile von 24 dp schwang die Linse im laufenden Zug über die Ruhegrenze, randmarke_ansagen).
## Die Zeichen stehen darum rechts in der Namenszeile [kopf], so hoch wie sie, links davon bleibt der Name frei ([name_b] seine
## Breite). Der Name bleibt immer ganz (Bello 26.12., 18:23): reicht der Platz daneben nicht für ein Zeichen und „+N“ (große
## Schrift, langer Name), steht nur „+N“, der Tipp zeigt alles. [halter] hält den Platz der Zeichen in der Namenszeile. Die Fläche liegt über dem ganzen Kasten und nimmt selbst keinen Platz: nichts springt, wenn eine Wirkung kommt oder
## geht, und der ganze Kasten ist die Tippfläche, die alle Wirkungen erklärt
class Zeile extends Control:
	var ui: Variant
	var id: Variant
	var gezeigt: Array = []

	var kopf: Control
	var halter: Control
	var name_b := 0.0

	func _init(ui_: Variant, id_: Variant, kopf_: Control, halter_: Control, name_b_: float) -> void:
		ui = ui_
		id = id_
		kopf = kopf_
		halter = halter_
		name_b = name_b_
		mouse_filter = Control.MOUSE_FILTER_PASS
		resized.connect(_lege)

	## Breite für die Zeichen: rechts vom Namen
	func platz() -> float:
		return maxf(0.0, size.x - name_b)

	## was im Kasten steht: so viele Zeichen, wie neben dem Namen Platz haben, sonst nur „+N“
	func lage_im_kasten() -> Array:
		return Wirkzeichen.eine_zeile(ui, gezeigt, platz(), 99, true)

	## hält in der Namenszeile den Platz der Zeichen frei
	func _lege() -> void:
		var b: float = (lage_im_kasten()[1] as Vector2).x if not gezeigt.is_empty() else 0.0
		halter.custom_minimum_size.x = b
		queue_redraw()

	## Höhe der Felder: die Namenszeile, höchstens die übliche Feldhöhe
	func feld_h() -> float:
		return minf(Wirkzeichen.hoch(ui), kopf.size.y)

	func _process(_d: float) -> void:
		var jetzt: Array = ui.wirkungen(id)
		if jetzt != gezeigt:
			gezeigt = jetzt
			_lege()

	func _draw() -> void:
		if not gezeigt.is_empty():
			var l: Array = lage_im_kasten()
			var h := feld_h()
			Wirkzeichen.male(self, ui, Vector2(size.x - (l[1] as Vector2).x, kopf.position.y + (kopf.size.y - h) / 2.0), l, h)

	func _gui_input(ev: InputEvent) -> void:
		if gezeigt.is_empty():
			return
		if ui._pressed(ev):     # nur linke Taste oder Berührung, nie das nachgebildete Ereignis (kampf_ui._pressed)
			ui.show_tip(ui.wirk_text(id))
			accept_event()

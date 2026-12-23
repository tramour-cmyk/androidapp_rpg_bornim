extends RefCounted
# 630 (549a): Knoepfe ohne Kasten (Spielstaende.knopf, Woerter _seite_b, − und +) und alte Button gleich finden, lesen und antippen.
# In Tests: const KH := preload("res://tests/knopf_hilfe.gd")

# alle antippbaren Flaechen unter [n]: Button und PanelContainer, die Tippen annehmen und Text tragen
static func alle(n: Node, aus: Array = []) -> Array:
	if n is Button: aus.append(n)
	elif n is PanelContainer and (n as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE and text(n as Control) != "": aus.append(n)
	for c in n.get_children(): alle(c, aus)
	return aus

# Aufschrift: Button.text, sonst der erste Label darin („Text“ beim Knopf)
static func text(c: Control) -> String:
	if c is Button: return (c as Button).text
	var l := c.find_child("Text", true, false) as Label
	if l == null:
		var ls := c.find_children("*", "Label", true, false)
		if ls.is_empty(): return ""
		l = ls[0]
	return l.text

static func texte(n: Node) -> PackedStringArray:
	return PackedStringArray(alle(n).map(func(c): return text(c)))

# erste Flaeche, deren Aufschrift [t] ist (gross/klein egal; [anfang]: beginnt damit)
static func finde(n: Node, t: String, anfang := false) -> Control:
	var s := t.to_upper().replace("ß", "SS")
	for c in alle(n):
		var x := text(c).to_upper().replace("ß", "SS")
		if x == s or (anfang and x.begins_with(s)): return c
	return null

static func an(c: Control) -> bool:
	if c is Button: return not (c as Button).disabled
	return bool(c.get_meta("an", true))

static func gewaehlt(c: Control) -> bool:
	if c is Button: return (c as Button).get_theme_color("font_color") == Stil.BRIGHT
	return bool(c.get_meta("gewaehlt", false))

# antippen wie ein Finger: Button.pressed, sonst linke Maustaste druecken und in der Mitte loslassen (Spielstaende.tippbar)
static func tippe(c: Control) -> void:
	if c is Button:
		(c as Button).pressed.emit()
		return
	for gedrueckt in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = gedrueckt
		e.position = c.size / 2.0
		e.global_position = c.get_global_rect().get_center()
		c.gui_input.emit(e)

# Nacht 22.12. (Testmenue ohne Rahmen): passt die Aufschrift in den Knopf? Button wie bisher (Rand 12 dp), sonst der Label „Text“
# ganz im Knopf und sein Text in seiner Breite ohne Abschneiden (Woerter nur an Wortgrenzen); leer, wenn es passt
static func passt(c: Control) -> String:
	var l: Label = c.find_child("Text", true, false) as Label
	if l == null and not c is Button:
		var ls := c.find_children("*", "Label", true, false)
		if not ls.is_empty(): l = ls[0]
	if c is Button:
		var b := c as Button
		var f: Font = b.get_theme_font("font")
		var w := f.get_multiline_string_size(b.text, HORIZONTAL_ALIGNMENT_CENTER, b.size.x - 12 * AktionsKnopf.DP, b.get_theme_font_size("font_size"),
			-1, TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND if b.autowrap_mode != TextServer.AUTOWRAP_OFF else TextServer.BREAK_MANDATORY)
		return "" if w.x <= b.size.x - 12 * AktionsKnopf.DP + 1 and w.y <= b.size.y else "„%s“ %.0f×%.0f in %.0f×%.0f" % [b.text, w.x, w.y, b.size.x, b.size.y]
	if l == null: return "„%s“ ohne Text" % text(c)
	var r := c.get_global_rect().grow(1)
	if not r.encloses(l.get_global_rect()): return "„%s“ %s ragt aus %s" % [l.text, l.get_global_rect(), c.get_global_rect()]
	var fl: Font = l.get_theme_font("font")
	var wl := fl.get_multiline_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, l.size.x, l.get_theme_font_size("font_size"), -1,
		TextServer.BREAK_MANDATORY | TextServer.BREAK_WORD_BOUND if l.autowrap_mode != TextServer.AUTOWRAP_OFF else TextServer.BREAK_MANDATORY)
	return "" if wl.x <= l.size.x + 1 and wl.y <= l.size.y + 1 else "„%s“ %.0f×%.0f in %.0f×%.0f" % [l.text, wl.x, wl.y, l.size.x, l.size.y]

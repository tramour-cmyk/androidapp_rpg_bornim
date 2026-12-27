extends RefCounted
# Prüfer für „kein Wort abgeschnitten oder mitten im Wort umbrochen“ (Bello 27.12., 16:22; DESIGN-STIL.md „alles sichtbar“):
# gemeinsam für worte_hauptmenue.gd, worte_erschaffung.gd, worte_held.gd. Die Schirme stehen in einem Bild 1080 × 2340.

const BILD := Vector2i(1080, 2340)
const FAKTOREN: Array[float] = [1.0, 1.15, 1.3]   # Systemschrift des Handys (Stil.schriftfaktor)
const SPRACHEN: Array[String] = ["de", "en"]

## stellt die Systemschrift auf [faktor] (wie beim Start aus dem Gerät gelesen)
static func schrift(faktor: float) -> void:
	Stil.schriftfaktor = faktor
	Stil.SP = AktionsKnopf.DP * 1.04 * faktor
	Stil._varianten.clear()

## ein Bild in Handygröße, in dem [schirm] steht
static func bild(wurzel: Node) -> SubViewport:
	var sv := SubViewport.new()
	sv.size = BILD
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	wurzel.add_child(sv)
	return sv

static func _breite(c: Control, t: String) -> float:
	return c.get_theme_font("font").get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, c.get_theme_font_size("font_size")).x

## alle Verstöße unter [w]: Text ragt aus dem Bild, ist abgeschnitten (auch „…“) oder bricht mitten im Wort um
static func funde(w: Node) -> Array[String]:
	var r: Array[String] = []
	for n in w.find_children("*", "Control", true, false):
		var c := n as Control
		if not c.is_visible_in_tree() or not (c is Label or c is Button): continue
		var t := String(c.get("text"))
		if t.strip_edges() == "" or c.size.x <= 0.0: continue
		var feld := c.get_global_rect()
		if feld.position.x < -1.0 or feld.end.x > BILD.x + 1.0:
			r.append("„%s“ ragt aus dem Bild (%d bis %d)" % [t.left(40), int(feld.position.x), int(feld.end.x)])
		var platz := c.size.x
		if c is Button:
			var sb := c.get_theme_stylebox("normal")
			platz -= sb.get_margin(SIDE_LEFT) + sb.get_margin(SIDE_RIGHT)
		if c is Label and (c as Label).autowrap_mode != TextServer.AUTOWRAP_OFF:
			for wort in t.replace("\n", " ").replace("-", "- ").split(" ", false):     # nach dem Bindestrich darf die Zeile wechseln
				if _breite(c, wort) > platz + 1.0: r.append("„%s“ bricht mitten im Wort um: braucht %d, hat %d" % [wort, int(_breite(c, wort)), int(platz)])
		else:
			for zeile in t.split("\n"):
				if _breite(c, zeile) > platz + 1.0: r.append("„%s“ abgeschnitten: braucht %d, hat %d" % [zeile.left(40), int(_breite(c, zeile)), int(platz)])
	return r

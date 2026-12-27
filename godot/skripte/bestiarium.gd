class_name Bestiarium
# 4.4.2 Bestiarium (Chef 10.12., 11:58 „wen kennt er schon“, Reiter Monster und NPC, kleines Bild zum Nachschlagen; 12:38 neben der Chronik,
# auffindbar, nie endloses Scrollen; Entwurf Hannover 16.12., Chef 09:02 „117a … passt, machen“): nur was der Held kennt, keine leeren
# Kacheln und keine Anzahl; ein Gebiet erscheint erst mit seiner ersten bekannten Figur. Monster kennt er nach dem ersten Kampf
# („gesehen:<art>“, kampfort.gd _merke_begegnung), Leute nach dem ersten Gespräch („met_<id>“, spiel.gd sprich).
# Bilder fest im Spiel (Chef 16.12., 09:03 „Ja, zu 118 … fest ins Spiel“): daten/figurenbilder/<kennung>.bild (JPEG), neu mit
# tools/figurenbilder.sh. Texte nur aus dem Katalog (daten/figuren.json, freigegeben) und den Sätzen des Ziel-Tipps (mars.gd).

const Mars = preload("res://regeln/mars.gd")
const BILDER := "res://daten/figurenbilder/"
const NAME := {"de": "Begegnungen", "en": "Encounters"}   # Chef 27.12.: „Ja, es soll Begegnungen heißen“ (Monster und Leute); vorher Bestiarium
const REITER := {"monster": {"de": "Monster", "en": "Monsters"}, "leute": {"de": "Leute", "en": "People"}}
# Ruf bei den Leuten (Chef 27.12., Testbuild 334: „wo kann ich denn nachlesen, welchen Ruf ich bei wem habe?“). Worte nur aus der
# Quelle: „Ruf“ [447.4.ruf.auf], Stufen deutsch aus werte.json, englisch [447.4.ruf.stufen] (STORY-RUF-K1.md „Anzeige“)
const RUF := {"de": "Ruf", "en": "Reputation"}
const RUF_STUFE_EN := {"Fremd": "Stranger", "Bekannt": "Known", "Geschätzt": "Valued", "Vertraut": "Trusted"}
static var ruf_marken := false   # Entwurf B: zusätzlich vier Marken, gefüllt bis zur Stufe (Zeichen statt Text, Chef 31.10.); A ohne

static var _bilder := {}


static func bild(kennung: String) -> Texture2D:
	if _bilder.has(kennung):
		return _bilder[kennung]
	var t: Texture2D = null
	var b := FileAccess.get_file_as_bytes(BILDER + kennung + ".bild")
	var img := Image.new()
	if not b.is_empty() and img.load_jpg_from_buffer(b) == OK:
		t = ImageTexture.create_from_image(img)
	_bilder[kennung] = t
	return t


static func bekannt(z: Zustand, reiter: String, kennung: String) -> bool:
	if reiter == "monster":
		return z.has("gesehen:" + kennung)
	for k in FigurenKatalog.figur(reiter, kennung).get("kennungen", [kennung]):
		if z.has("met_" + String(k)):
			return true
	return false


## [{gebiet, name, figuren}] wie FigurenKatalog.nach_gebiet, nur Bekanntes; Gebiete ohne bekannte Figur fehlen
static func gebiete(z: Zustand, reiter: String, sprache: int) -> Array:
	var aus := []
	for g: Dictionary in FigurenKatalog.nach_gebiet(reiter, sprache):
		var ids: Array = g.figuren.filter(func(k: Variant) -> bool: return bekannt(z, reiter, String(k)))
		if not ids.is_empty():
			aus.append({"gebiet": g.gebiet, "name": g.name, "figuren": ids})
	return aus


## Sätze des Ziel-Tipps (mars.gd wissen, Chef 10.12., 13:23–13:53): nur was der Held weiß, ohne „?“ und ohne „unbekannt“
static func wissen(z: Zustand, hw: BrsHeld, kennung: String, sprache: int) -> Array:
	var m := FigurenKatalog.figur("monster", kennung)
	var alles := hw != null and hw.kennt_schwaechen()
	var welt: Dictionary = BrsHeld.welt()
	var verstand := hw.wert("verstand") if hw != null else 0
	var siege := maxi(int(welt.get("wissen_siege_min", 1)), int(welt.get("wissen_verstand_ab", 6)) - verstand)
	var kennt := func(ty: String) -> bool: return alles or z.has("gelernt:" + kennung + "|" + ty + "#" + str(siege))
	var name := func(ty: String) -> String: return String(Mars.SCHADENSART.get(ty, [ty, ty])[sprache])
	var schwach: Array = m.get("schwaeche", []).filter(kennt).map(name)
	var stark: Array = m.get("staerke", []).filter(kennt).map(name)
	var aus := []
	if not schwach.is_empty():
		aus.append(Mars.MSG960_VERWUNDBAR[sprache] % ", ".join(schwach))
	if not stark.is_empty():
		aus.append(Mars.MSG960_WIDERSTEHT[sprache] % ", ".join(stark))
	var gegen_bekannt := alles or (kennung == Mars.WOLF and z.has(Mars.GESEHEN_GEGEN_WOLF))
	if Mars.WISSEN_GEGEN.has(kennung) and gegen_bekannt:
		aus.append(Mars.MSG960_GEGEN[sprache] % Mars.WISSEN_GEGEN[kennung][sprache])
	return aus


## Rufstufe des Helden bei der Figur [k] (Ansehen.stufe); "" bei Monstern und bei Leuten ohne Ruf
static func ruf_stufe(z: Zustand, reiter: String, k: String) -> String:
	if reiter != "leute": return ""
	for wer in FigurenKatalog.figur(reiter, k).get("kennungen", [k]):
		if Ansehen.gilt(String(wer)): return Ansehen.stufe(z, String(wer))
	return ""

## Name der Stufe in der Sprache des Spiels
static func ruf_name(stufe: String) -> String:
	return stufe if Sprache.aktiv() == "de" else String(RUF_STUFE_EN.get(stufe, stufe))

## die Zeile der Einzelansicht „Ruf: <Stufe>“; "" ohne Stufe
static func ruf_text(stufe: String) -> String:
	return "" if stufe == "" else "%s: %s" % [Sprache.t(RUF), ruf_name(stufe)]

## so viele der Marken sind bei [stufe] gefüllt (erste Stufe eine, letzte alle)
static func ruf_gefuellt(stufe: String) -> int:
	return (Ansehen.w().get("stufen", []) as Array).find(stufe) + 1

## Entwurf B: je Stufe der Daten eine kleine Raute, gefüllt bis zur Stufe des Helden
static func _ruf_marken(stufe: String, dp: float) -> Control:
	var n := (Ansehen.w().get("stufen", []) as Array).size()
	var voll := ruf_gefuellt(stufe)
	var a := 4.5 * dp
	var schritt := 14.0 * dp
	var c := Control.new()
	c.name = "RufMarken"
	c.custom_minimum_size = Vector2(schritt * n, 14 * dp)
	c.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		for i in n:
			var mi := Vector2(schritt * (i + 0.5), c.size.y / 2)
			var p := PackedVector2Array([mi + Vector2(0, -a), mi + Vector2(a, 0), mi + Vector2(0, a), mi + Vector2(-a, 0), mi + Vector2(0, -a)])
			if i < voll: c.draw_colored_polygon(p, Stil.BRIGHT)
			else: c.draw_polyline(p, Stil.DIM, 1.2 * dp, true))
	return c

## Kennzeichnung in der Liste: die Stufe als Wort in Gold unter dem Namen, bei Entwurf B dazu die Marken; null ohne Ruf
static func _ruf_kenn(stufe: String, dp: float) -> Control:
	if stufe == "": return null
	var v := VBoxContainer.new()
	v.name = "RufKenn"
	v.set_meta("stufe", stufe)
	v.add_theme_constant_override("separation", int(2 * dp))
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := Stil.txt(ruf_name(stufe), 12, Stil.GOLD)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(l)
	if ruf_marken: v.add_child(_ruf_marken(stufe, dp))
	return v


static func _text(v: Variant, sprache: int) -> String:
	return String(v.get(["de", "en"][sprache], "")) if v is Dictionary else ""


## Inhalt des Schalters „Begegnungen“ der Chronik (menue.gd chronik); Zustand des Menüs in m.bestiar_*
static func baue(m: Node, inhalt: VBoxContainer) -> void:
	var sp := 0 if Sprache.aktiv() == "de" else 1
	var dp: float = m.DP
	if String(m.bestiar_figur) != "":
		_seite(m, inhalt, sp, dp)
		return
	var r := HBoxContainer.new()
	r.add_theme_constant_override("separation", int(6 * dp))
	for rt in REITER:
		r.add_child(Spielstaende.wahl(_text(REITER[rt], sp), func(): m.bestiar_reiter = rt; m.baue(), m.bestiar_reiter == rt))
	inhalt.add_child(r)
	inhalt.add_child(Stil.luecke(10))
	var reiter: String = m.bestiar_reiter
	for g: Dictionary in gebiete(m.z, reiter, sp):
		var zu: bool = m.bestiar_zu.has(reiter + "|" + String(g.gebiet))
		var h := HBoxContainer.new()
		h.custom_minimum_size.y = 48 * dp
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l := Stil.txt(String(g.name), 15, Stil.GOLD)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(l)
		h.add_child(_winkel(not zu, dp))
		var kopf := Spielstaende.tippbar(h, func():
			var k: String = reiter + "|" + String(g.gebiet)
			if m.bestiar_zu.has(k): m.bestiar_zu.erase(k)
			else: m.bestiar_zu[k] = true
			m.baue())
		inhalt.add_child(kopf)
		if zu:
			continue
		var gitter := GridContainer.new()
		gitter.columns = 3
		gitter.add_theme_constant_override("h_separation", int(10 * dp))
		gitter.add_theme_constant_override("v_separation", int(10 * dp))
		for k in g.figuren:
			gitter.add_child(_kachel(m, reiter, String(k), sp, dp))
		inhalt.add_child(gitter)
		inhalt.add_child(Stil.luecke(12))


static func _kachel(m: Node, reiter: String, k: String, sp: int, dp: float) -> Control:
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", int(4 * dp))
	var b := TextureRect.new()
	b.texture = bild(k)
	b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# Leute hochkant und ganz, nie am Kopf abgeschnitten (Chef 16.12., 09:11 „nicht am Kopf abgeschnitten“)
	b.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if reiter == "monster" else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	b.custom_minimum_size = Vector2(0, (104 if reiter == "monster" else 170) * dp)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(b)
	var l := Stil.txt(FigurenKatalog.name(reiter, k, sp), 13, Stil.TEXT, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(l)
	var kenn := _ruf_kenn(ruf_stufe(m.z, reiter, k), dp)
	if kenn != null: v.add_child(kenn)
	m.tippbar(v, func(): m.bestiar_figur = k; m.baue())
	return v


static func _seite(m: Node, inhalt: VBoxContainer, sp: int, dp: float) -> void:
	var reiter: String = m.bestiar_reiter
	var k: String = m.bestiar_figur
	var f := FigurenKatalog.figur(reiter, k)
	var zurueck := Stil.txt("‹ " + _text(NAME, sp), 15, Stil.GOLD)
	zurueck.custom_minimum_size.y = 48 * dp
	zurueck.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	inhalt.add_child(Spielstaende.tippbar(zurueck, func(): m.bestiar_figur = ""; m.baue()))
	inhalt.add_child(Stil.luecke(6))
	var b := TextureRect.new()
	b.texture = bild(k)
	b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	# Monster quer im Ausschnitt, Leute hochkant ganz (sonst grob vergrößert)
	b.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if reiter == "monster" else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	b.custom_minimum_size = Vector2(0, (300 if reiter == "monster" else 380) * dp)
	inhalt.add_child(b)
	inhalt.add_child(Stil.luecke(10))
	inhalt.add_child(Stil.txt(FigurenKatalog.name(reiter, k, sp), 20, Stil.BRIGHT, true))
	var gebiet := ""
	for g: Dictionary in FigurenKatalog.daten().get("gebiete", []):
		if g.id == f.get("gebiet", ""):
			gebiet = String(g[["de", "en"][sp]])
	var unter: String = _text(FigurenKatalog.daten().get("anzeige", {}).get("gruppe", {}).get(String(f.get("gruppe", "")), {}), sp) if reiter == "monster" else _text(f.get("rolle"), sp)
	inhalt.add_child(Stil.txt(" · ".join([unter, gebiet].filter(func(s: String) -> bool: return s != "")), 13, Stil.DIM))
	var stufe := ruf_stufe(m.z, reiter, k)
	if stufe != "":
		var rz := HBoxContainer.new()
		rz.add_theme_constant_override("separation", int(10 * dp))
		var rl := Stil.txt(ruf_text(stufe), 15, Stil.GOLD)
		rl.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN   # die Marken stehen gleich hinter dem Wort, nicht am rechten Rand
		rl.autowrap_mode = TextServer.AUTOWRAP_OFF
		rz.add_child(rl)
		if ruf_marken: rz.add_child(_ruf_marken(stufe, dp))
		inhalt.add_child(Stil.luecke(6))
		inhalt.add_child(rz)
	var saetze: Array = wissen(m.z, m.hw, k, sp) if reiter == "monster" else []
	if not saetze.is_empty():
		inhalt.add_child(Stil.luecke(10))
		for s in saetze:
			var l := Stil.txt(String(s), 15, Stil.TEXT)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			inhalt.add_child(l)
	for feld in ["hintergrund", "besonderheiten"]:
		var t := _text(f.get(feld), sp)
		if t != "":
			inhalt.add_child(Stil.luecke(12))
			var l := Stil.txt(t, 15, Stil.TEXT)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			inhalt.add_child(l)


## „›“ wie Spielstaende.pfeil, offen nach unten gezeichnet (ein Container setzt die Drehung eines Kindes beim Anordnen auf 0 zurück)
static func _winkel(offen: bool, dp: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(16 * dp, 16 * dp)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		var mi := c.size / 2
		var a := 4.0 * dp
		var p := [Vector2(-a * 0.55, -a * 1.5), Vector2(a * 0.75, 0), Vector2(-a * 0.55, a * 1.5)]
		if offen:
			p = p.map(func(v: Vector2) -> Vector2: return Vector2(-v.y, v.x))
		c.draw_polyline(PackedVector2Array(p.map(func(v: Vector2) -> Vector2: return mi + v)), Stil.GOLD, 1.8 * dp, true))
	return c

class_name Ladebild
# 4.1/4.5 Ladebild je Ort (Chef 07.12., 20:39–20:44; Auswahl 08.12., 15:04; Gestaltung D und 2a 16:24, über Sokrates): nach „Weiter“
# steht unter Name, Zierleiste und Glut ein Bild des Orts aus der Spielwelt, über die ganze Breite, ringsum weich ins Schwarz. Je Ort
# ein Vorrat für Tag und Nacht, zufällig, nie zweimal hintereinander dasselbe (auch nicht über einen Neustart: user://ladebild.cfg).
# Es bleibt in der Ortsblende danach stehen, bis sie geht; der Satz kommt unter die Zierleiste. Orte ohne Bild (Höhle bis 4.3,
# Laden, Ältester, Tempel) bleiben wie bisher. Zahlen und Listen: daten/ladebild.json.

const DATEN := "res://daten/ladebild.json"
const BILDER := "res://daten/ladebild/"
const MERKER := "user://ladebild.cfg"

static var _daten := {}
static var wahl := ""                # das Bild für „Weiter“, gewählt, sobald das Hauptmenü steht ("" = keins)
static var _bild := ["", null]       # [Pfad, Textur] des zuletzt gezeigten: die Ortsblende nach „Weiter“ nimmt es ohne zweites Laden
static var _roh: Image               # im Hintergrund gelesen (vorlade), damit das Tippen auf „Weiter“ nicht aufs Lesen wartet
static var _aufgabe := -1

static func daten() -> Dictionary:
	if _daten.is_empty() and FileAccess.file_exists(DATEN):
		var d = JSON.parse_string(FileAccess.get_file_as_string(DATEN))
		if d is Dictionary: _daten = d
	return _daten

## zeigt der Wechsel zu Fuß [von] -> [nach] ein Ladebild? Jeder in ein anderes Gebiet (Chef 26.12.), durch eine Haustür nur in die
## Orte der Liste „haustuer“ (Chef 29.12., 15:11: hinaus aus der Schenke das Ladebild, nicht erst lange Schwarz)
static func beim_wechsel(von: String, nach: String) -> bool:
	return not Ortsblende.haustuer(von, nach) or nach in daten().get("haustuer", [])

## wählt das Bild für den Ort, die Kachel und die Uhrzeit des Spielstands und liest es im Hintergrund; merkt die Wahl.
## 4.5 (Chef 10.12., 18:14 „Wir nehmen A.“): das Bild zeigt, wo man landet: die Ansichten des Orts, deren Kachel der Kachel des
## Spielstands am nächsten liegt (bis „teilort_spanne“ Kacheln weiter zählen mit, das gibt Blickwinkel); Abwechslung über Tag und Nacht
## und diese Blickwinkel, nie über das ganze Gebiet. Ohne Kachel alle Ansichten des Orts.
static func vorlade(karte: String, minuten: int, kachel := Vector2i(-1, -1)) -> void:
	warte()
	wahl = ""
	var d := daten()
	var tag := minuten >= int(d.get("tag_von", 420)) and minuten < int(d.get("tag_bis", 1140))
	var l := namen(d.get("orte", {}).get(karte, []), kachel, tag, float(d.get("teilort_spanne", 3)))
	if l.is_empty(): return
	var cfg := ConfigFile.new()
	cfg.load(MERKER)
	var z := RandomNumberGenerator.new()
	z.randomize()
	var name_: String = Ortsblende.waehle(l, cfg.get_value("zuletzt", karte, ""), z)
	var pfad := BILDER + name_ + ".bild"
	if not FileAccess.file_exists(pfad): return
	cfg.set_value("zuletzt", karte, name_)
	cfg.save(MERKER)
	wahl = pfad
	_roh = null
	_aufgabe = WorkerThreadPool.add_task(func():
		var b := FileAccess.get_file_as_bytes(pfad)
		var img := Image.new()
		if img.load_jpg_from_buffer(b) == OK or img.load_png_from_buffer(b) == OK: _roh = img)
	var baum := Engine.get_main_loop() as SceneTree
	if baum and not baum.root.tree_exiting.is_connected(warte): baum.root.tree_exiting.connect(warte)

## wartet auf das Lesen im Hintergrund. Auch beim Beenden, bevor der Baum abgebaut wird: eine Aufgabe, auf die niemand gewartet hat,
## lässt Godot beim Beenden abstürzen (Exit 139 unter Windows, 134 unter Linux; tests/beenden_mit_stand.gd). Betroffen war das Hauptmenü
## mit Spielstand: es liest das Bild für „Weiter“ vor, und wer dann „Spiel beenden“ wählte, holte es nie ab.
static func warte() -> void:
	if _aufgabe < 0: return
	WorkerThreadPool.wait_for_task_completion(_aufgabe)
	_aufgabe = -1

## die Namen der Bilder am Teilort: Ansichten {name, kachel, tag} des Orts, die nächsten zur Kachel; bei Tag „<name>_tag“, wo es eins gibt
static func namen(ansichten: Array, kachel: Vector2i, tag: bool, spanne: float) -> Array:
	var nah := INF
	if kachel.x >= 0:
		for a in ansichten: nah = minf(nah, Vector2(kachel).distance_to(Vector2(a["kachel"][0], a["kachel"][1])))
	var l := []
	for a in ansichten:
		if kachel.x >= 0 and Vector2(kachel).distance_to(Vector2(a["kachel"][0], a["kachel"][1])) > nah + spanne: continue
		l.append(String(a["name"]) + ("_tag" if tag and bool(a.get("tag", false)) else ""))
	return l

static func _textur(pfad: String) -> Texture2D:
	if _bild[0] == pfad: return _bild[1]
	if pfad == wahl and _aufgabe >= 0:
		WorkerThreadPool.wait_for_task_completion(_aufgabe)
		_aufgabe = -1
		if _roh: return ImageTexture.create_from_image(_roh)
	return Zwischenbild._lade(pfad)

## das Bild über die ganze Breite ab „oben“, weich ins Schwarz (null, wenn es nicht lädt)
static func flaeche(pfad: String) -> Control:
	var t := _textur(pfad)
	if t == null: return null
	_bild = [pfad, t]
	var d := daten()
	var b := TextureRect.new()
	b.texture = t
	b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	b.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = WEICH
	var r: Array = d.get("rand", [0.16, 0.2])
	m.set_shader_parameter("rand", Vector2(float(r[0]), float(r[1])))
	b.material = m
	var halter := Control.new()
	halter.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	halter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	halter.add_child(b)
	# volle Breite, Höhe nach dem Seitenverhältnis des Bilds, obere Kante bei „oben“ der Schirmhöhe
	halter.resized.connect(func():
		b.position = Vector2(0, halter.size.y * float(d.get("oben", 0.36)))
		b.size = Vector2(halter.size.x, halter.size.x * float(t.get_height()) / float(t.get_width())))
	return halter

## 4.1/4.5 die Ladeblende: Schwarz, darauf das Bild des Orts (wenn es lädt), Name, Zierleiste und Glut darüber; nimmt jedes Tippen.
## Gibt [Blende, Bild] zurück, Bild "" ohne Bild. Für „Weiter“, die Spielstände (hauptmenue.gd) und lange Ortswechsel im Spiel (spiel.gd)
static func blende(ort_name: String, bild: String) -> Array:
	var lb := Control.new()
	lb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lb.mouse_filter = Control.MOUSE_FILTER_STOP   # nichts dahinter nimmt ein Tippen
	lb.add_child(Ortsblende.schwarz())
	# 4.5 Ladebild (Chef 08.12., 16:24): das Bild des Orts unter Name und Glut; es bleibt in der Ortsblende danach (spiel.gd ortsworte)
	var f: Control = flaeche(bild) if bild != "" else null
	if f == null: bild = ""
	else: lb.add_child(f)
	var kopf := Ortsblende.kopf_mittig(Ortsblende.worte_spalte(ort_name, ""), Ladeglut.new())
	if bild != "": kopf_oben(kopf)
	lb.add_child(kopf)
	return [lb, bild]

## Name, Zierleiste (und Satz) in den Raum über dem Bild statt in die Mitte des Schirms
static func kopf_oben(kopf: Control) -> void:
	kopf.anchor_bottom = float(daten().get("oben", 0.36))
	kopf.offset_bottom = 0.0

## weicher Rand ringsum: die Helligkeit fällt zu allen vier Kanten ins Schwarz (Anteil der Breite, Höhe)
const WEICH := """
shader_type canvas_item;
uniform vec2 rand = vec2(0.16, 0.2);
void fragment() {
	vec2 a = smoothstep(vec2(0.0), rand, UV) * smoothstep(vec2(0.0), rand, 1.0 - UV);
	// COLOR ist hier schon Bild mal Deckkraft der Blende (Stuttgart 26.12.): vorher stand hier „COLOR = texture(TEXTURE, UV)“, damit
	// ging die Deckkraft verloren und das Bild stand voll über der schon sichtbaren Welt, bis die Blende wegfiel
	COLOR.rgb *= a.x * a.y;
}
"""

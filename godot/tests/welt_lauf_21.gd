extends SceneTree
# Plan 2.1 (Stufe 2, „Kollision 0 in jedem Ort“; Auftrag Offenbach 23.12., Wort des Chefs über Sokrates: „Ja, Offenbach darf die
# Welt-Tests bauen.“): ohne Bild, ohne Kaufmodelle, nur Karte und Held (held.gd _process) wie laterne_durchgang, aber in allen Orten
# aus karten.json. Je Ort:
#   - Joystick: der Held steht auf jeder begehbaren Kachel und drückt in jede der acht Richtungen, die auf etwas Gesperrtes oder den
#     Rand zeigt (RICHTUNG_S je Richtung), gegen das Hindernis und gleitet daran entlang;
#   - Tippen: von einem Eingang aus zu ZIELE zufälligen begehbaren Kacheln (fester SEED), wie spiel.gd mit geh_zu.
# Jedes Bild geprüft: Körpermitte nie im Fuß eines Dings (karte.gd frei_mitte), Kachel des Helden begehbar, held.kachel höchstens
# eine Kachel neben seiner wahren Lage, Held nicht außerhalb der Karte (außer auf einem Ausgang).
# Rot: einer dieser Verstöße; ein getipptes Ziel mit Weg wird nicht erreicht. Maßgeblich die Zeile WELTLAUF21.
# Aufruf im Ordner godot: --headless -s res://tests/welt_lauf_21.gd   (SEED=…, ORT=… nur ein Ort)
# GEGENPROBE=1 zählt zusätzlich die häufigste begehbare Kachelart jedes Orts als gesperrt (muss rot werden).
const SCHRITT := 1.0 / 30.0
const RICHTUNG_S := 1.5          # s je Richtung gegen das Hindernis (Fund village 22/27: erst nach gut 1 s Gleiten)
const ZIELE := 6                 # getippte Ziele je Ort
const ZIEL_S := 30.0             # s höchstens je getipptem Ziel
const RICHTUNGEN := [Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1),
		Vector3(1, 0, 1), Vector3(-1, 0, 1), Vector3(1, 0, -1), Vector3(-1, 0, -1)]

var fehler := 0
var gemeldet := {}               # je Ort, Art und Versuch eine Zeile (das erste Bild), höchstens 40, sonst flutet ein Fehler die Ausgabe
var verboten := ""               # Gegenprobe: diese Kachelart gilt als gesperrt
var bilder := 0

func _initialize() -> void: _lauf.call_deferred()

func melde(k: Karte, art: String, was: String, wie := "") -> void:
	fehler += 1
	var key := k.id + art + wie
	gemeldet[key] = int(gemeldet.get(key, 0)) + 1
	if gemeldet[key] == 1 and gemeldet.size() <= 40: print("FEHLER %s: %s" % [k.id, was])

func gesperrt(k: Karte, n: Vector2i) -> bool:
	return n.x < 0 or n.y < 0 or n.x >= k.breite or n.y >= k.hoehe or not k.begehbar(n)

# zeigt die Richtung d (eine der acht) von t aus auf etwas Gesperrtes (die Nachbarkachel, bei schräg auch eine der zwei daneben)?
func gegen(k: Karte, t: Vector2i, d: Vector2i) -> bool:
	if gesperrt(k, t + d): return true
	return d.x != 0 and d.y != 0 and (gesperrt(k, t + Vector2i(d.x, 0)) or gesperrt(k, t + Vector2i(0, d.y)))

# ein Bild des Helden geprüft
func pruefe_bild(k: Karte, h: Held, wie: String) -> void:
	bilder += 1
	var pk := k.pos_kachel(h.position)
	var draussen := pk.x < 0 or pk.y < 0 or pk.x >= k.breite or pk.y >= k.hoehe
	if draussen and k.ausgang(h.kachel).is_empty():
		melde(k, "rand", "%s: Held außerhalb der Karte bei %s (Kachel %s)" % [wie, h.position, h.kachel], wie); return
	if not k.frei_mitte(h.position): melde(k, "fuss", "%s: Körpermitte im Fuß eines Dings bei %s (Kachel %s)" % [wie, h.position.snapped(Vector3.ONE * 0.01), pk], wie)
	if not k.begehbar(h.kachel): melde(k, "kachel", "%s: Held auf gesperrter Kachel %s (%s)" % [wie, h.kachel, k.zeichen(h.kachel)], wie)
	if verboten != "" and k.zeichen(h.kachel) == verboten: melde(k, "gegen", "%s: Gegenprobe, Held auf %s (%s)" % [wie, h.kachel, verboten], wie)
	if not draussen and maxi(absi(pk.x - h.kachel.x), absi(pk.y - h.kachel.y)) > 1:
		melde(k, "lage", "%s: held.kachel %s, wahre Lage %s" % [wie, h.kachel, pk], wie)

func joystick(k: Karte) -> int:
	var n := 0
	var h := Held.new(k)
	root.add_child(h)
	for z in k.hoehe:
		for x in k.breite:
			var t := Vector2i(x, z)
			if not k.begehbar(t): continue
			for r in RICHTUNGEN:
				if not gegen(k, t, Vector2i(int(r.x), int(r.z))): continue
				h.setze(t, "DOWN")
				h.richtung = (r as Vector3).normalized()
				var s := 0.0
				while s < RICHTUNG_S:
					h._process(SCHRITT)
					s += SCHRITT
					pruefe_bild(k, h, "Joystick von %s nach %s" % [t, r])
				h.richtung = Vector3.ZERO
				n += 1
	h.free()
	return n

func tippen(k: Karte, start: Vector2i, rng: RandomNumberGenerator) -> int:
	var frei: Array[Vector2i] = []
	for z in k.hoehe:
		for x in k.breite:
			if k.begehbar(Vector2i(x, z)) and k.ausgang(Vector2i(x, z)).is_empty(): frei.append(Vector2i(x, z))
	var n := 0
	var h := Held.new(k)
	root.add_child(h)
	h.setze(start, "DOWN")
	for i in ZIELE:
		var ziel: Vector2i = frei[rng.randi_range(0, frei.size() - 1)]
		var von: Vector2i = h.kachel
		if k.weg(von, ziel).is_empty(): continue   # dahin führt kein Weg (abgeschlossener Teil): spiel.gd tut dann nichts, kein Fehler
		h.geh_zu(k.kachel_pos(ziel))
		var s := 0.0
		while s < ZIEL_S and h.kachel != ziel:
			h._process(SCHRITT)
			s += SCHRITT
			pruefe_bild(k, h, "Tipp von %s nach %s" % [von, ziel])
		for j in 30:   # ausschreiten lassen
			h._process(SCHRITT)
			pruefe_bild(k, h, "Tipp von %s nach %s" % [von, ziel])
		if h.kachel != ziel: melde(k, "ziel", "Tipp von %s nach %s: Held steht nach %.0f s auf %s" % [von, ziel, s, h.kachel])
		n += 1
	h.free()
	return n

func _lauf() -> void:
	var alle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))
	var rng := RandomNumberGenerator.new()
	rng.seed = int(OS.get_environment("SEED")) if OS.get_environment("SEED") != "" else 21
	var nur := OS.get_environment("ORT")
	var orte := 0
	for kid in alle["karten"]:
		if nur != "" and kid != nur: continue
		var k := Karte.lade(kid)
		verboten = ""
		if OS.get_environment("GEGENPROBE") == "1":
			var zahl := {}
			for z in k.hoehe:
				for x in k.breite:
					if k.begehbar(Vector2i(x, z)): zahl[k.zeichen(Vector2i(x, z))] = int(zahl.get(k.zeichen(Vector2i(x, z)), 0)) + 1
			for c in zahl:
				if verboten == "" or zahl[c] > zahl[verboten]: verboten = c
		var start := Vector2i(-1, -1)
		for k2 in alle["karten"]:
			for a in alle["karten"][k2].get("ausgaenge", []):
				if a["ziel"]["karte"] == kid and start.x < 0: start = Vector2i(int(a["ziel"]["x"]), int(a["ziel"]["y"]))
		if start.x < 0: melde(k, "ein", "kein Eingang"); continue
		var f0 := fehler
		var b0 := bilder
		var j := joystick(k)
		var t := tippen(k, start, rng)
		print("ORT %s: %d Stöße gegen Hindernisse, %d getippte Ziele, %d Bilder, %d Fehler" % [kid, j, t, bilder - b0, fehler - f0])
		orte += 1
	print("WELTLAUF21 %d Fehler in %d Orten%s" % [fehler, orte, " (Gegenprobe)" if verboten != "" else ""])
	quit(1 if fehler else 0)

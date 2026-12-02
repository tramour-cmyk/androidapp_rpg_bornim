# 1589.6 (Chef 29.11., 17:50: „Es gibt nur nah, mittel und fern. … Ich konnte eben den Wolf nicht angreifen, den einen, obwohl er an
# mir dran stand.“; DESIGN-GEGNER.md 1 und 3): wen ein Nahkämpfer erreicht, entscheidet die Arena (regeln/arena.gd erreichbar), keine
# Reihe. Geprüft je Art Kapitel 1 (Tabelle 9, alle 18) und in gemischten Gruppen wie im Spiel (aufruf.gd: Wolfsrudel, Goblin mit
# Späher, Grimmzahn mit Leibwache; Söldner und Magier dabei): jeder Gegner mit Lücke ≤ Reichweite und freiem Weg steht in
# targets(Held), gleich welche Reihe; ein versperrter nicht; dasselbe für Nahkämpfer der Gegner gegen die hintere Reihe der Gruppe.
# Fernkämpfer erreichen alle; arena_an false hält die alte Wahl (Beleg alt gegen neu).
# Run: godot --headless --path godot -s res://tests/nahziel_15896.gd   (Exit 0 = alles gut)
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const A = preload("res://regeln/arena.gd")
const Aufruf = preload("res://kampf/aufruf.gd")

## Tabelle 9 (DESIGN-GEGNER.md): alle Gegnerarten Kapitel 1, Kennung im Spiel
const ARTEN := ["giant_rat", "wolf", "dire_wolf", "boar", "giant_centipede", "giant_spider", "giant_bat", "stirge", "goblin",
	"goblin_archer", "kobold", "goblin_shaman", "zombie", "skeleton", "ghoul", "ochre_jelly", "bugbear", "hobgoblin_captain"]
## Gruppen wie im Spiel (aufruf.gd gegner)
const GRUPPEN := ["RUDEL", "WOLVES", "SCOUT", "GOBLINS", "GRIMM", "SKELETONS"]
## Winkel um den Helden (Grad): je zwei Nachbarn weit genug auseinander, dass keiner dem anderen den Weg versperrt
const RUND := [0.0, 72.0, -72.0, 144.0, -144.0]
const NAH := 0.5     # Lücke in Metern, unter der Reichweite des Helden (werte.json arena.reichweite_mensch 0,75)

var tables: Dictionary
var monsters := {}
var skills := {}
var fehler := 0
var faelle := 0


func _initialize() -> void:
	tables = Tabellen.lade()
	for m in tables.monsters:
		monsters[m.id] = m
	for s in tables.skills:
		skills[s.id] = s
	_je_art()
	_gruppen()
	_gegner_seite()
	_fern_und_schalter()
	print("NAHZIEL15896 %d Fälle, %d falsch" % [faelle, fehler])
	quit(1 if fehler > 0 else 0)


func _ok(bed: bool, was: String) -> void:
	faelle += 1
	if not bed:
		fehler += 1
		print("FALSCH " + was)


func _held(id: String, platz: Vector2i, fern := false):
	var sheet: Dictionary = (tables.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	if fern:
		sheet.main = (sheet.main as Dictionary).duplicate()
		sheet.main.ranged = true
	return Mars.hero_fighter(id, "PARTY", platz, sheet, 999, sheet.second, skills)


## Held vorn links, Söldner vorn rechts, Magier hinten
func _gruppe(fern := false) -> Array:
	return [_held("hero", Vector2i(Mars.FRONT, 0), fern), _held("merc", Vector2i(Mars.FRONT, 1)), _held("mage", Vector2i(Mars.BACK, 0))]


func _ids(l: Array) -> Array:
	return l.map(func(x): return x.id)


## Punkt von [t] mit Lücke [luecke] zu [f] in Richtung [grad] (0: geradeaus zum Gegner)
func _bei(m, f, t, grad: float, luecke: float) -> Vector2:
	var r: float = A.umriss(f) + A.umriss(t) + luecke
	return A.punkt(m, f) + Vector2(cos(deg_to_rad(grad)), sin(deg_to_rad(grad))) * r * (1.0 if f.side == "PARTY" else -1.0)


## Gruppe auf festen Punkten (Held in der Mitte, Söldner und Magier abseits), Gegner um [um] herum
func _setze(m, um) -> void:
	m.arena_punkte = {"hero": Vector2(0, 0), "merc": Vector2(0, 2.5), "mage": Vector2(-2.5, -1.5)}
	var i := 0
	for f in m.all:
		if f.side != um.side and f.standing():
			m.arena_punkte[f.id] = _bei(m, um, f, RUND[i % RUND.size()], NAH)
			i += 1


func _nah_und_frei(m, f, t) -> bool:
	return A.luecke(m, f, t) <= maxf(0.0, A.reichweite(f)) + 0.001 and A.frei(m, f, t)


# --- jede Art Kapitel 1 auf dem hinteren Platz, am Helden, mit einem Goblin vorn --------------------------------------------
func _je_art() -> void:
	for id in ARTEN:
		if not monsters.has(id):
			_ok(false, "%s fehlt in den Tabellen" % id)
			continue
		var foes := [Mars.monster_fighter("vorn", Vector2i(Mars.FRONT, 0), monsters["goblin"], 30),
			Mars.monster_fighter("art", Vector2i(Mars.BACK, 1), monsters[id], 30)]
		var m = Mars.new(_gruppe(), foes, tables, Wuerfel.new(5), Wuerfel.new(7))
		var held = m.by_id("hero")
		var art = m.by_id("art")
		_setze(m, held)
		_ok(_nah_und_frei(m, held, art), "%s: Aufbau, steht nah und frei am Helden" % id)
		_ok(A.abstand(m, held, art) == "nah", "%s: Abstand nah" % id)
		_ok(art in m.targets(held), "%s auf hinterem Platz am Helden: wählbar (targets %s)" % [id, _ids(m.targets(held))])
		_ok(m.by_id("vorn") in m.targets(held), "%s: der vordere Goblin bleibt wählbar" % id)
		# versperrt: der Goblin steht auf der Strecke zwischen Held und Art
		m.arena_punkte["vorn"] = Vector2(1.6, 0)
		m.arena_punkte["art"] = Vector2(3.4, 0)
		_ok(not A.frei(m, held, art), "%s: Aufbau versperrt" % id)
		_ok(not (art in m.targets(held)), "%s hinter dem Goblin versperrt: nicht wählbar (targets %s)" % [id, _ids(m.targets(held))])
		_ok(m.by_id("vorn") in m.targets(held), "%s versperrt: der Goblin davor bleibt wählbar" % id)


# --- gemischte Gruppen wie im Spiel, alle um den Helden ----------------------------------------------------------------------
func _gruppen() -> void:
	for g in GRUPPEN:
		var foes: Array = Aufruf.gegner(g, monsters, Wuerfel.new(11))
		var m = Mars.new(_gruppe(), foes, tables, Wuerfel.new(5), Wuerfel.new(7))
		var held = m.by_id("hero")
		_setze(m, held)
		var t: Array = m.targets(held)
		var hinten := 0
		for f in m.feinde(held):
			if f.place.x == Mars.BACK:
				hinten += 1
			_ok(_nah_und_frei(m, held, f), "%s: Aufbau %s nah und frei" % [g, f.id])
			_ok(f in t, "%s: %s (Platz %s) am Helden wählbar (targets %s)" % [g, f.id, f.place, _ids(t)])
		_ok(hinten > 0 or g == "GRIMM", "%s: mindestens einer auf hinterem Platz" % g)     # Grimmzahn: Leibwache greift, nur er angreifbar (870.5)
		# der Söldner erreicht dieselben, die frei vor ihm liegen (eine Regel für jeden Nahkämpfer der Gruppe)
		# (steht keiner frei, erreicht er alle: Arena.erreichbar „leer nie, solange einer steht“)
		var merc = m.by_id("merc")
		var keiner_frei: bool = not m.feinde(merc).any(func(f): return A.frei(m, merc, f))
		for f in m.feinde(merc):
			_ok((f in m.targets(merc)) == (A.frei(m, merc, f) or keiner_frei), "%s: Söldner gegen %s wie die Arena" % [g, f.id])


# --- Nahkämpfer der Gegner: die hintere Reihe der Gruppe am Gegner ------------------------------------------------------------
func _gegner_seite() -> void:
	for id in ["wolf", "goblin", "skeleton"]:
		var foes := [Mars.monster_fighter("g", Vector2i(Mars.FRONT, 0), monsters[id], 30)]
		var m = Mars.new(_gruppe(), foes, tables, Wuerfel.new(5), Wuerfel.new(7))
		var g = m.by_id("g")
		var mage = m.by_id("mage")
		m.arena_punkte = {"hero": Vector2(0, 0), "merc": Vector2(0, 2.5), "mage": Vector2(-2.5, -1.5)}
		m.arena_punkte["g"] = _bei(m, mage, g, 0.0, NAH)
		_ok(A.frei(m, g, mage), "%s am Magier: Aufbau frei" % id)
		_ok(mage in m.targets(g), "%s am Magier (hinterer Platz): erreicht ihn (targets %s)" % [id, _ids(m.targets(g))])
		# versperrt: der Held steht zwischen ihm und dem Magier
		m.arena_punkte["g"] = Vector2(2.0, 0)
		m.arena_punkte["mage"] = Vector2(-2.0, 0)
		_ok(not A.frei(m, g, mage), "%s: Aufbau Held davor" % id)
		_ok(not (mage in m.targets(g)), "%s: Magier hinter dem Held versperrt (targets %s)" % [id, _ids(m.targets(g))])


# --- Fernkampf, keiner leer, Schalter alt ------------------------------------------------------------------------------------
func _fern_und_schalter() -> void:
	var foes := [Mars.monster_fighter("vorn", Vector2i(Mars.FRONT, 0), monsters["goblin"], 30),
		Mars.monster_fighter("hinten", Vector2i(Mars.BACK, 0), monsters["goblin"], 30)]
	var m = Mars.new(_gruppe(true), foes, tables, Wuerfel.new(5), Wuerfel.new(7))
	var held = m.by_id("hero")
	m.arena_punkte = {"hero": Vector2(0, 0), "merc": Vector2(0, 2.5), "mage": Vector2(-2.5, -1.5), "vorn": Vector2(1.6, 0), "hinten": Vector2(3.4, 0)}
	_ok(m.targets(held).size() == 2, "Fernkampf erreicht auch den Versperrten (%s)" % [_ids(m.targets(held))])
	var n = Mars.new(_gruppe(), [Mars.monster_fighter("vorn", Vector2i(Mars.FRONT, 0), monsters["goblin"], 30),
		Mars.monster_fighter("hinten", Vector2i(Mars.BACK, 0), monsters["goblin"], 30)], tables, Wuerfel.new(5), Wuerfel.new(7))
	var h2 = n.by_id("hero")
	_setze(n, h2)
	n.arena_an = false
	_ok(_ids(n.targets(h2)) == ["vorn"], "arena_an false: alte Wahl, nur vordere Reihe (%s)" % [_ids(n.targets(h2))])
	n.arena_an = true
	n.by_id("vorn").hp = 0
	_ok(not n.targets(h2).is_empty(), "nie leer, solange einer steht")

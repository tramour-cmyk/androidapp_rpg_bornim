# Volksmerkmal „Wachsame Sinne“ (Chef 28.12.): der Grabhund lähmt jeden, auch den Elfen; dafür überrascht den Elfen kein Hinterhalt:
# die Eröffnung „Gegner zuerst“ (AMBUSHED) wird gegen ihn ein gewöhnlicher Beginn, auch in der Blende. Das Merkmal Überfall eines
# Gegners (Krogg, werte.json „merkmale“ „ueberfall“) ist kein Hinterhalt und bleibt für alle gleich. Prüfung ohne Kaufmodelle.
# Run: godot --headless --path godot -s res://tests/elf_grabhund.gd   (Exit 0 = alle gut)
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Brs = preload("res://regeln/brs.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const SAATEN := 40

var tab: Dictionary
var monsters := {}
var skills := {}
var gut := 0
var fehler := 0


func _initialize() -> void:
	_alle.call_deferred()


func _alle() -> void:
	tab = Tabellen.lade()
	for s in tab.skills: skills[s.id] = s
	for mo in tab.monsters: monsters[mo.id] = mo
	var k: Dictionary = Brs.lade()["kampf"]
	var vorher := [k.trefferchance_min, k.trefferchance_max]
	k.trefferchance_min = 100     # jeder Schlag trifft: geprüft wird die Regel, nicht das Würfelglück
	k.trefferchance_max = 100
	for volk in ["Mensch", "Elf"]:
		var n := _gelaehmt(volk)
		ok(n > 0 and n < SAATEN, "Grabhund lähmt: %s (%d von %d nach der Abwehrprobe)" % [volk, n, SAATEN])
	for kerben in [true, false]:
		var wie := "Kerben" if kerben else "alter Kampf"
		ok(_verlust("Mensch", "wolf", "AMBUSHED", kerben) > 0, "Hinterhalt trifft den Menschen vor seinem ersten Zug (%s)" % wie)
		ok(_verlust("Elf", "wolf", "AMBUSHED", kerben) == 0, "Hinterhalt: der Elf beginnt unverletzt (%s)" % wie)
	ok(_kampf("Elf", "wolf", "HERO_FIRST").opening == "HERO_FIRST", "der Elf überrascht weiter selbst")
	ok(_verlust("Elf", Mars.KROGG, "NORMAL", true) > 0, "Überfall (Krogg) schlägt auch gegen den Elfen zuerst")
	k.trefferchance_min = vorher[0]
	k.trefferchance_max = vorher[1]
	await _aufruf("Mensch", "AMBUSHED")
	await _aufruf("Elf", "NORMAL")
	print("ELFGRABHUND %s: %d gut, %d falsch" % ["gut" if fehler == 0 else "FALSCH", gut, fehler])
	quit(0 if fehler == 0 else 1)


func ok(bed: bool, was: String) -> void:
	if bed: gut += 1
	else: fehler += 1
	print("%s: %s" % ["gut" if bed else "FALSCH", was])


func _kampf(volk: String, gegner: String, eroeffnung: String, saat := 7) -> Mars:
	var h := BrsHeld.neu(volk, "Wachsoldat")
	var held := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), Aufruf.blatt(h), 500, null, skills)
	var foe := Mars.monster_fighter("g0", Vector2i(Mars.FRONT, 0), (monsters[gegner] as Dictionary).duplicate(true), 1)
	return Mars.new([held], [foe], tab, Wuerfel.new(saat), Wuerfel.new(8), 0, false, eroeffnung)


## wie viele Helden nach einem Treffer des Grabhunds gelähmt sind
func _gelaehmt(volk: String) -> int:
	var n := 0
	for i in SAATEN:
		var m := _kampf(volk, "ghoul", "NORMAL", 1 + i * 7919)
		m._foe_wounds(m.all[1], m.all[0])
		n += int(m.all[0].status.has("STUN"))
	return n


## Leben, das der Held vor seinem ersten Zug verliert, über alle Saaten; im alten Kampf entscheidet sonst die Initiative, dort zählt
## nur, was die Eröffnung dazutut: der Vergleich mit demselben Kampf ohne Hinterhalt
func _verlust(volk: String, gegner: String, eroeffnung: String, kerben: bool) -> int:
	var summe := 0
	for i in SAATEN:
		summe += _verloren(volk, gegner, eroeffnung, kerben, 1 + i * 7919)
		if not kerben: summe -= _verloren(volk, gegner, "NORMAL", kerben, 1 + i * 7919)
	return summe


func _verloren(volk: String, gegner: String, eroeffnung: String, kerben: bool, saat: int) -> int:
	var m := _kampf(volk, gegner, eroeffnung, saat)
	m.kerbe = kerben
	m.start(func(_t, _i): return Mars.NONE)
	return m.all[0].max_hp - m.all[0].hp


## der Weg aus der Welt (spiel.gd, aufruf.gd): Regel und Blende sagen dasselbe
func _aufruf(volk: String, soll: String) -> void:
	var a = Aufruf.new()
	root.add_child(a)
	var h := BrsHeld.neu(volk, "Wachsoldat")
	h.leben = h.max_leben()
	ok(a.starte("WOLVES", h, null, "wald", "tag", 2, -1, -1, 7, Callable(), {"eroeffnung": "AMBUSHED", "blende": true}), "Kampf beginnt (%s)" % volk)
	await process_frame
	await process_frame
	ok(a.kampf.mars.opening == soll, "Eröffnung %s: %s" % [volk, a.kampf.mars.opening])
	var kb: Array = a.kampf.find_children("*", "Kampfblende", true, false)
	ok(kb.size() == 1 and kb[0].hinterhalt == (soll == "AMBUSHED"), "Blende %s: Hinterhalt %s" % [volk, kb[0].hinterhalt if kb.size() == 1 else "fehlt"])
	a.kampf.queue_free()
	a.queue_free()
	await process_frame

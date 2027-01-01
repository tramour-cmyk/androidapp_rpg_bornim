extends SceneTree
# K1-136 (Chef 01.01., Testbuild 337): „unten in den Kerben steht aber frei, frei, frei. Macht ja keinen Sinn.“ Nach dem Bestätigen
# zeigen die Felder der Leiste, was bestätigt ist (Weg, Schlag, Schuss, Zauber, Wehr), im Zug der Gegner die Reaktion, die wartet.
# Echte Knöpfe und Tipps; in jedem Bild, in dem der Kampfort spielt, wird die Leiste gelesen und geprüft:
#   Plan     solange der Zug des Bestätigten läuft, stehen dort die Wörter der Vorschau (die Regeln führen hier jeden Plan ganz aus)
#   Marken   was die Regeln melden (kerbe.gd bild), steht auch da: wartende Reaktion mit ihrem Wort und hell, Verbrauchtes nie „frei“
# Lagen: Nahkampf mit Weg, Gefährte von Hand, Zauber, Bogen, Trank vorweg, Abbrechen, Platzwechsel, Gefährte auf Auto, Schnell, drei
# in der Gruppe. Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/kerbenfelder_k1_136.gd -> „KERBENFELDER 0 Fehler“

const Aufruf = preload("res://kampf/aufruf.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Mars = preload("res://regeln/mars.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Tabellen = preload("res://regeln/tabellen.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")

var kf: Variant
var fehler := 0
var lage := ""
var plan_von := ""          # wessen bestätigter Plan läuft
var plan_worte: Array = []
var bilder := {}            # Kennung -> Bilder im eigenen Zug mit Plan
var halt_bilder := 0        # Bilder im Zug der Gegner mit wartender Reaktion
var gemeldet := {}


func _initialize() -> void:
	_lauf.call_deferred()


func ok(bed: bool, was: String) -> void:
	if not bed:
		fehler += 1
	print("%s %s: %s" % ["ok" if bed else "FEHLER", lage, was])


func _einmal(was: String) -> void:
	if not gemeldet.has(lage + was):
		gemeldet[lage + was] = true
		ok(false, was)


func _felder() -> Array:
	return kf.ui.orders.find_children("*", "Button", true, false).filter(func(b: Node) -> bool: return b.has_meta("kerbfeld") and not b.is_queued_for_deletion())


func _worte() -> Array:
	return _felder().map(func(b: Button) -> String: return b.text)


func _pruefe_bild() -> void:
	if kf == null or not is_instance_valid(kf) or kf.ui == null or not kf.busy or kf.mars.outcome != "ONGOING":
		return
	if kf.ring_open:
		kf._answer_ring(Mars.GOOD)
	var fe := _felder()
	var f: Variant = kf.ui._naechster_eigener()
	if fe.is_empty() or f == null:
		return
	var worte := _worte()
	var reihe: Array = kf.shown.get("queue", [])
	var dran := String(reihe[0]) if not reihe.is_empty() else ""
	if dran != plan_von:
		plan_von = "" if plan_von != "" and bilder.get(plan_von, 0) > 0 else plan_von
	elif f.id == plan_von:
		bilder[plan_von] = int(bilder.get(plan_von, 0)) + 1
		if worte != plan_worte:
			_einmal("im Zug von %s steht %s statt %s" % [plan_von, worte, plan_worte])
	var gl: Dictionary = (kf.shown.get("gl", {}) as Dictionary).get(f.id, {})
	var marken: Array = gl.get("m", [])
	if f.id == plan_von or marken.is_empty():
		return
	var ab := marken.size() - worte.size()
	if ab < 0:
		_einmal("%d Felder für %d Kerben" % [worte.size(), marken.size()])
		return
	for i in worte.size():
		var wort: String = worte[i]
		if marken[ab + i] == Kerbe.M_HALT:
			halt_bilder += 1
			if wort != kf.ui.kerbe.text("name." + String(gl.h)):
				_einmal("Reaktion %s wartet, Feld sagt „%s“ (%s, dran %s, Marken %s, %s)" % [gl.h, wort, f.id, dran, marken, worte])
		elif marken[ab + i] != Kerbe.M_FREI and wort == "frei":
			_einmal("Kerbe %d ist %s, Feld sagt „frei“ (%s)" % [i, marken[ab + i], f.id])


func _warte(k: int) -> void:
	for i in k:
		await process_frame
		_pruefe_bild()


func _tipp(g: Variant) -> void:
	for an: bool in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.position = kf.ui.kerbe._mitte_mass(g)[0]
		ev.pressed = an
		kf.ui._scene_input(ev)
		await _warte(3)


func _knopf(anfang: String) -> void:
	for b: Button in kf.ui.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.disabled and not b.has_meta("kerbfeld") and b.text.to_upper().begins_with(anfang.to_upper()):
			b.pressed.emit()
			await _warte(3)
			return
	ok(false, "Knopf „%s“ fehlt" % anfang)


## bestätigt die stehende Vorschau und merkt sich, was sie zeigte
func _bestaetige(f: Variant) -> void:
	plan_worte = _worte()
	plan_von = f.id
	bilder[f.id] = 0
	print("   %s bestätigt %s" % [f.id, plan_worte])
	await _knopf("Bestätigen")


func _bis_wahl(id := "") -> Variant:
	for i in 2400:
		await _warte(1)
		if kf.mars.outcome != "ONGOING":
			return null
		var f: Variant = kf.ui.kerbe.waehlender()
		if f != null and not kf.busy and kf.beats.is_empty() and not kf.verhuellt:
			if id == "" or f.id == id:
				kf.ui.tip_schliessen()
				return f
			await _knopf("Zug beenden")
			await _bestaetige(f)
	ok(false, "keine Wahl für „%s“" % id)
	return null


func _kaempfer(a: Node, id: String, wer: String, platz: Vector2i, skills: Dictionary) -> Variant:
	return a._kaempfer(id, Testmodus.probeheld(wer, 6), -1, platz, skills)


func _kampf(name: String, gegner: String, wer: Array, auto := false) -> Variant:
	lage = name
	plan_von = ""
	bilder = {}
	halt_bilder = 0
	var a: Variant = Aufruf.new()
	root.add_child(a)
	a.tabellen = Tabellen.lade()
	var skills := {}
	for s: Dictionary in a.tabellen.skills:
		skills[s.id] = s
	var monsters := {}
	for m: Dictionary in a.tabellen.monsters:
		monsters[m.id] = m
	var gruppe := []
	var plaetze := [Vector2i(Mars.FRONT, 0), Vector2i(Mars.FRONT, 1), Vector2i(Mars.BACK, 0)]
	for i in wer.size():
		gruppe.append(_kaempfer(a, ["hero", "merc", "merc2"][i], wer[i], plaetze[i], skills))
	var foes: Array = a.gegner(gegner, monsters, Wuerfel.new(8), -1, true)
	kf = Kampfort.new()
	kf.ort = "hoehle"
	kf.platz = "halle"
	kf.flaggen = {Mars.GESEHEN_RING: true}
	kf.setup(gruppe, foes, a.tabellen, {"potion": 3}, Callable(), 7, {})
	root.add_child(kf)
	await _warte(4)
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / 30.0)
	kf.ui.lang = 0
	for x: Variant in gruppe + foes:
		x.max_hp = 900     # der Kampf soll nicht vorher enden
		x.hp = 900
		x.auto = auto and x.id == "merc"
	if kf.tor != "":
		kf.tor_wahl(false)
	return a


func _ende(a: Variant) -> void:
	if is_instance_valid(kf):
		kf.queue_free()
	kf = null
	a.queue_free()
	for i in 5:
		await process_frame


## ein ganzer Zug: Plan gezeigt, danach die Gegner bis zur nächsten Wahl
func _zug_pruefen(f: Variant, worte: Array = []) -> void:
	await _bestaetige(f)
	await _bis_wahl()
	ok(int(bilder.get(f.id, 0)) > 3, "%s: %d Bilder mit %s" % [f.id, int(bilder.get(f.id, 0)), plan_worte])
	for w: String in worte:
		ok(w in plan_worte, "%s ist dabei" % w)


func _ziel() -> Variant:
	var g: Array = kf.mars.gk.gegner().filter(func(x: Variant) -> bool: return x.standing())
	return g[0]


func _lauf() -> void:
	root.size = Vector2i(540, 1170)
	var a: Variant = await _kampf("Nahkampf", "SPINNE2", ["Wachsoldat", "Wachsoldat"])
	var f: Variant = await _bis_wahl("hero")
	await _tipp(_ziel())
	await _zug_pruefen(f, ["Schlag"])
	f = await _bis_wahl("merc")
	await _tipp(_ziel())
	await _zug_pruefen(f, ["Schlag"])
	await _ende(a)

	a = await _kampf("Zauber, Trank, Abbrechen", "SPINNE2", ["Zauberlehrling", "Wachsoldat"])
	f = await _bis_wahl("hero")
	f.hp = 500
	kf.shown.hp[f.id] = 500
	await _tipp(_ziel())
	await _knopf("Abbrechen")     # der Waffenplan gilt nicht mehr
	await _knopf("Können")
	await _knopf("Funkenpfeil")
	if not kf.ui.kerbe.vs.steht():
		await _tipp(_ziel())
	await _zug_pruefen(f, ["Funkenpfeil"])
	f = await _bis_wahl("hero")
	kf.ui._handlung(f, ["drink", "potion", f.id], "Heiltrank")
	await _bestaetige(f)
	f = await _bis_wahl("hero")
	ok(int(f.gl.kerben) == 2, "nach dem Trank bleiben zwei Kerben")
	kf.ui._handlung(f, ["use", "Z_FUNKEN", _ziel().id], "Funkenpfeil")
	await _zug_pruefen(f, ["Funkenpfeil"])
	await _ende(a)

	a = await _kampf("Bogen, Platzwechsel", "SPINNE2", ["Jägerkind", "Wachsoldat"])
	f = await _bis_wahl("hero")
	kf.ui._handlung(f, ["swap", Vector2i(Mars.FRONT, 1), false], "Wechsel")
	await _bestaetige(f)
	f = await _bis_wahl("hero")
	await _tipp(_ziel())
	await _zug_pruefen(f, ["Schuss", "Wehr"])
	await _bis_wahl("hero")
	ok(halt_bilder > 0, "wartende Reaktion im Zug der Gegner gelesen (%d)" % halt_bilder)
	await _ende(a)

	a = await _kampf("Gefährte auf Auto", "SPINNE2", ["Wachsoldat", "Wachsoldat"], true)
	for i in 3:
		f = await _bis_wahl("hero")
		if f == null:
			break
		await _tipp(_ziel())
		await _bestaetige(f)
	await _bis_wahl("hero")
	ok(not kf.ui.get("kerb_stand") == null and kf.ui.kerb_stand.get("merc", {}).get("w", []).any(func(e: Array) -> bool: return e[0] == "schlag"),
			"der Gefährte zeigt seinen Schlag")
	await _ende(a)

	a = await _kampf("Drei in der Gruppe", "SPINNE2", ["Wachsoldat", "Jägerkind", "Zauberlehrling"])
	for id: String in ["hero", "merc", "merc2"]:
		f = await _bis_wahl(id)
		await _tipp(_ziel())
		await _zug_pruefen(f)
	await _ende(a)

	a = await _kampf("Schnell", "SPINNE2", ["Wachsoldat", "Wachsoldat"])
	kf.mars.easy_gap = 4.0     # als leichter Kampf; die Ratten eines echten verletzen hier keinen
	f = await _bis_wahl("hero")
	await _tipp(_ziel())
	kf.mars.potions.clear()     # die Automatik soll sich nicht heilen
	f.uses["H_KRAFT"] = 0
	f.hp = 303     # unter einem Drittel (300) hält „Schnell“ an
	kf.shown.hp[f.id] = 303
	kf.schnell()
	await _warte(2)
	ok(not "Schlag" in _worte(), "„Schnell“ spielt nicht den Plan, der noch stand (%s)" % [_worte()])
	f = await _bis_wahl()
	ok(f != null, "„Schnell“ hält an, der Spieler wählt wieder (%s)" % kf.mars.outcome)
	if f != null:
		if kf.ui.kerbe.vs.steht():
			await _knopf("Abbrechen")
		await _tipp(_ziel())
		await _zug_pruefen(f)
	await _ende(a)

	print("KERBENFELDER %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

# Speicherleck-Test Mars<->Ebene (AUSTAUSCH.md:3004–3006, Bello 25.12.):
# Fährt N Kämpfe nacheinander OHNE manuelles Auflösen von mars.ebene.mars = null / mars.ebene = null
# und prüft, dass Performance.OBJECT_COUNT und Performance.OBJECT_ORPHAN_NODE_COUNT nicht pro Kampf anwachsen,
# sowie dass ebene.mars keine starke Referenz auf mars hält.
# Aufruf: im Ordner godot mit --headless --path . -s res://tests/mars_ebene_leck.gd
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")

const WARMUP := 2
const KAEMPFE := 20
const MAX_ZUWAHCS_OBJ := 8


func _initialize() -> void:
	_lauf.call_deferred()


func _ein_kampf(tables: Dictionary, monsters: Dictionary, skills: Dictionary, k: int) -> void:
	var dice := Wuerfel.new(9100 + k)
	var foes: Array = Aufruf.gegner("WOLVES", monsters, dice)
	var hs: Dictionary = (tables.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	hs.level = 1
	var party := [Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hs, int(tables.probe.FIGHTER.hero.hp), hs.second, skills)]
	var mars: RefCounted = Mars.new(party, foes, tables, dice, Wuerfel.new(77 + k))
	mars.brs_einrichten()
	mars.kampfort = "wald:lichtung"
	mars._ebene()
	mars.chosen = true
	var react := func(_t: Variant, _i: Variant) -> String: return Mars.NONE
	mars.start(react)
	var zuege := 0
	while mars.outcome == "ONGOING" and zuege < 200:
		zuege += 1
		mars.act(mars._auto_order(mars.current()), react)
	# bewusst KEIN mars.ebene.mars = null / mars.ebene = null — der Zyklus darf gar nicht erst existieren


func _baue_mit_ebene(tables: Dictionary, monsters: Dictionary, skills: Dictionary) -> Array:
	var dice0 := Wuerfel.new(123)
	var hs0: Dictionary = (tables.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	var m0: RefCounted = Mars.new([Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hs0, 40, hs0.second, skills)], Aufruf.gegner("RATTE", monsters, dice0), tables, dice0, Wuerfel.new(124))
	var e0: RefCounted = m0._ebene()
	var m0_ref: WeakRef = weakref(m0)
	var gleich := is_same(e0.mars, m0)
	return [e0, m0_ref, gleich]


func _lauf() -> void:
	var fehler := 0
	var tables: Dictionary = Tabellen.lade()
	var skills := {}
	for s: Dictionary in tables.skills:
		skills[s.id] = s
	var monsters := {}
	for m: Dictionary in tables.monsters:
		monsters[m.id] = m

	# 1. Direkte Lebensdauer-Prüfung: ebene.mars darf mars nicht am Leben halten
	var probe0: Array = _baue_mit_ebene(tables, monsters, skills)
	var e0: RefCounted = probe0[0]
	var m0_ref: WeakRef = probe0[1]
	if not bool(probe0[2]):
		fehler += 1
		print("FEHLER LECK: e0.mars verweist während des Kampfs nicht auf m0")
	if m0_ref.get_ref() != null or e0.mars != null:
		fehler += 1
		print("FEHLER LECK: ebene.mars hält mars stark fest (WeakRef noch lebendig)")
	e0 = null
	probe0.clear()

	# 2. Warmup (füllt einmalige Caches)
	for i in WARMUP:
		_ein_kampf(tables, monsters, skills, i)
	await process_frame
	var obj_vor := int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var orphan_vor := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))

	# 3. N Kämpfe ohne manuelles Brechen
	for i in KAEMPFE:
		_ein_kampf(tables, monsters, skills, WARMUP + i)
	await process_frame
	var obj_nach := int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var orphan_nach := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	var obj_diff := obj_nach - obj_vor
	var orphan_diff := orphan_nach - orphan_vor

	if obj_diff > MAX_ZUWAHCS_OBJ:
		fehler += 1
		print("FEHLER LECK OBJECT_COUNT +%d nach %d Kämpfen (vor=%d nach=%d)" % [obj_diff, KAEMPFE, obj_vor, obj_nach])
	if orphan_diff > 0:
		fehler += 1
		print("FEHLER LECK ORPHAN_NODE_COUNT +%d nach %d Kämpfen (vor=%d nach=%d)" % [orphan_diff, KAEMPFE, orphan_vor, orphan_nach])

	# 4. Quellcode-Prüfung spiel.gd: m.listener-Closure darf m nicht stark fangen
	var spiel_src := FileAccess.get_file_as_string("res://skripte/spiel.gd")
	if spiel_src.find("uebung.hoere(e, m, daten)") >= 0:
		fehler += 1
		print("FEHLER LECK spiel.gd: m.listener fängt m weiter stark statt über weakref")

	print("MARS_EBENE_LECK %s (N=%d, obj=%d->%d diff=%+d, orphan=%d->%d diff=%+d, %d Fehler)" % ["gut" if fehler == 0 else "FALSCH", KAEMPFE, obj_vor, obj_nach, obj_diff, orphan_vor, orphan_nach, orphan_diff, fehler])
	quit(1 if fehler > 0 else 0)

# Prueft, dass Klang nach dem Freigeben einer Szene (queue_free / Szenenwechsel wie spiel.gd:1573, :1707)
# keinen SCRIPT ERROR ('get_parent' on a previously freed instance) an klang.gd:1261, :1512, :1518, :1604, :1606 wirft
# und dass pausierte Ortsklang-Schleifen (lage == "STILL" mit gueltigem _held) weiter weich ausblenden (1750).
# Arbeitet ohne Kaufmodelle (nutzt wie klang_test.gd _Probekarte/_Probetier/_Probeperson).
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/klang_freigegeben_test.gd
extends SceneTree

const KlangS = preload("res://klang/klang.gd")

var fehler := 0


class _Probetier extends Node3D:
	var daten := {"tier": "ziege"}
	var pause := "Stehen"
	var kachel := Vector2i(2, 0)
	var ziel := Vector2i(-1, -1)
	var nah := false

	func nah_am_held(_t: Vector2i) -> bool:
		return nah


class _Probeperson extends Node3D:
	var daten := {"aussehen": "dwarf"}
	var pause := "Stehen"


class _Probekarte:
	var kacheln := {".": {"name": "GRASS"}, "c": {"name": "CAMPFIRE"}}
	var daten := {"art": "TOWN"}
	var breite := 4
	var hoehe := 2
	var zeilen := ["c...", "...."]
	var id := "probe_klang_frei"

	func zeichen(t: Vector2i) -> String:
		return String(zeilen[t.y][t.x])

	func pos_kachel(p: Vector3) -> Vector2i:
		return Vector2i(clampi(floori(p.x / 1.16), 0, breite - 1), clampi(floori(p.z / 1.16), 0, hoehe - 1))

	func kachel_pos(t: Vector2i) -> Vector3:
		return Vector3((t.x + 0.5) * 1.16, 0.0, (t.y + 0.5) * 1.16)


func _initialize() -> void:
	_lauf.call_deferred()


func _pruefe(ok: bool, was: String) -> void:
	if ok:
		print("gut  ", was)
	else:
		fehler += 1
		print("FEHLER KLANGFREI ", was)


func _lauf() -> void:
	# 1) Realer Autoload-Pfad (wie spiel.gd:1573 / :1707): Dorf betreten -> Szene queue_free() -> Klang._process laeuft weiter
	var auto_welt := Node3D.new()
	root.add_child(auto_welt)
	var auto_held := Node3D.new()
	auto_welt.add_child(auto_held)
	var auto_tier := _Probetier.new()
	auto_welt.add_child(auto_tier)
	var auto_karte := _Probekarte.new()
	var autoload_klang: Node = root.get_node("Klang")
	autoload_klang.call("ort", auto_karte, auto_held)
	for _i: int in 10:
		await process_frame
	_pruefe(String(autoload_klang.get("ortsart")) == "OUTSIDE" and is_instance_valid(autoload_klang.get("_held")),
		"Autoload Klang aktiv in OUTSIDE mit gueltigem _held")
	# Simuliert Szenenwechsel (queue_free auf der Spielszene, waehrend Autoload Klang weiterlaeuft)
	auto_welt.queue_free()
	for _i: int in 80:
		await process_frame
	_pruefe(not is_instance_valid(autoload_klang.get("_held")), "nach Szenen-queue_free() ist _held nicht mehr gueltig")
	_pruefe((autoload_klang.get("_tiere") as Dictionary).is_empty(), "Autoload Klang._tiere nach Szenen-queue_free() geleert")
	autoload_klang.set("_karte", null)
	autoload_klang.set("ortsart", "")

	# 2) Direkte Pruefung von _tierlaute, _leute_klang und _anwesend nach queue_free()
	var k: Node = KlangS.new()
	root.add_child(k)
	await process_frame
	var welt := Node3D.new()
	root.add_child(welt)
	var held := Node3D.new()
	welt.add_child(held)
	var ziege := _Probetier.new()
	ziege.position = Vector3(2.32, 0.0, 0.0)
	welt.add_child(ziege)
	var gast := _Probeperson.new()
	gast.position = Vector3(1.0, 0.0, 0.0)
	welt.add_child(gast)

	k.set("ortsart", "TAVERN")
	k.set("_held", held)
	k.set("_tiere_suche", 0.0)
	k.set("_leute_suche", 0.0)
	k.call("_tierlaute", 100.0, 1.0)
	k.call("_leute_klang", 100.0, 1.0)
	var anw_vor: Array = k.call("_anwesend")
	_pruefe(not anw_vor.is_empty(), "_anwesend findet Person vor queue_free()")
	_pruefe(not (k.get("_tiere") as Dictionary).is_empty(), "_tiere gefuellt vor queue_free()")
	_pruefe(not (k.get("_leute") as Dictionary).is_empty(), "_leute gefuellt vor queue_free()")

	welt.queue_free()
	await process_frame
	await process_frame
	k.set("_tiere_suche", 0.0)
	k.set("_leute_suche", 0.0)

	k.call("_tierlaute", 100.0, 0.0)
	_pruefe((k.get("_tiere") as Dictionary).is_empty(), "_tierlaute leert _tiere nach freigegebenem _held (klang.gd:1261)")

	k.call("_leute_klang", 100.0, 1.0)
	_pruefe((k.get("_leute") as Dictionary).is_empty(), "_leute_klang leert _leute nach freigegebenem _held (klang.gd:1512/:1518)")

	var anw_nach: Array = k.call("_anwesend")
	_pruefe(anw_nach.is_empty(), "_anwesend liefert [] nach freigegebenem _held (klang.gd:1604/:1606)")

	# 3) Einzeln freigegebenes Tier mit gueltigem _held
	var welt2 := Node3D.new()
	root.add_child(welt2)
	var held2 := Node3D.new()
	welt2.add_child(held2)
	var tier2 := _Probetier.new()
	welt2.add_child(tier2)
	k.set("_held", held2)
	k.set("ortsart", "OUTSIDE")
	k.set("_tiere_suche", 0.0)
	k.call("_tierlaute", 100.0, 1.0)
	tier2.queue_free()
	await process_frame
	await process_frame
	k.call("_tierlaute", 100.0, 1.0)
	_pruefe((k.get("_tiere") as Dictionary).is_empty(), "_tierlaute raeumt einzeln freigegebenes Tier sauber weg")

	# 4) Pause (lage == "STILL" mit gueltigem _held) blendet aktive Schleifen weiter aus (1750)
	var karte := _Probekarte.new()
	k.set("_karte", karte)
	k.set("ortsart", "OUTSIDE")
	held2.position = Vector3(0.58, 0.0, 0.58)
	for _i: int in 20:
		k.call("_ortsklang", 100.0)
	var schleifen_vor: Dictionary = k.get("_schleifen")
	var v_vor: float = float((schleifen_vor["bett"] as Dictionary)["v"]) if schleifen_vor.has("bett") else 0.0
	paused = true
	for _i: int in 30:
		k.call("_ortsklang", 100.0)
	paused = false
	var schleifen_nach: Dictionary = k.get("_schleifen")
	var v_nach: float = float((schleifen_nach["bett"] as Dictionary)["v"]) if schleifen_nach.has("bett") else 0.0
	_pruefe(v_vor > 0.0 and v_nach == 0.0, "STILL durch Pause blendet Ortsklang-Schleife aus (%.3f -> %.3f)" % [v_vor, v_nach])

	# 5) _ortsklang mit freigegebenem _held und aktivem Dorf-Zustand (OUTSIDE)
	welt2.queue_free()
	await process_frame
	await process_frame
	k.set("_tiere_suche", 0.0)
	k.call("_ortsklang", 100.0)
	var schleifen_weg: Dictionary = k.get("_schleifen")
	var v_weg: float = float((schleifen_weg["bett"] as Dictionary)["v"]) if schleifen_weg.has("bett") else 0.0
	_pruefe(v_weg == 0.0, "_ortsklang mit freigegebenem _held ohne Fehler und still")

	k.queue_free()
	await process_frame
	print("KLANGFREI %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

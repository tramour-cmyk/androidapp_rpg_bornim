extends SceneTree
# Dorf: Kleines wirft keinen Sonnenschatten (Bello 25.12.; dieselbe Regel wie im Wald, Rostock 24.12., 8dc9d93dab). dorf.py legt
# zusammenhängende Teile des Dorfnetzes unter klein_m (tools/blender348/v3/schatten.json „village“) in ein eigenes Netz Dorf_Klein in
# Zellen; gebiet.gd schaltet dessen Schattenwurf aus. Alles andere wirft weiter: das Dorfnetz, die Kulissen (Häuser, Stände, Brunnen,
# Laternen), der Held und die Leute.
# Braucht die Dorfdatei wie im Bau (godot/daten/dorf.bin aus dorf.py mit diesem Stand). Mit einer älteren Dorfdatei fehlt Dorf_Klein:
# der Test ist dann rot (so auch am Rechner vor dem ersten Bau, das ist die Gegenprobe).
# Ausgabe „DORFSCHATTEN n Fehler“, Ende 1 bei Fehlern.
#   ~/godot/godot --headless --path . -s res://tests/dorf_schatten.gd

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void:
	_lauf.call_deferred()

func wirft(n: Node) -> bool:
	return (n as GeometryInstance3D).cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _lauf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 10: await process_frame
	pruefe(spiel.karte.id == "village", "im Dorf: %s" % spiel.karte.id)
	var netz: Node = spiel.gebiet.find_child("Dorf_Netz", true, false)
	var netz_zellen: Array = netz.find_children("Dorf_Netz_Z*", "MeshInstance3D", true, false) if netz else []
	pruefe(not netz_zellen.is_empty(), "Dorfnetz in Zellen geladen: %d" % netz_zellen.size())
	var klein: Node = spiel.gebiet.find_child("Dorf_Klein", true, false)
	var klein_zellen: Array = klein.find_children("Dorf_Klein_Z*", "MeshInstance3D", true, false) if klein else []
	pruefe(not klein_zellen.is_empty(), "Netz des Kleinen (Dorf_Klein) in Zellen geladen: %d" % klein_zellen.size())
	pruefe(not klein_zellen.is_empty() and klein_zellen.all(func(z): return not wirft(z)), "Kleines wirft keinen Schatten")
	pruefe(not netz_zellen.is_empty() and netz_zellen.all(func(z): return wirft(z)), "Dorfnetz wirft Schatten")
	# das Kleine ist der kleinere Teil: das Dorfnetz behält die meisten Dreiecke (sonst griffe die Grenze zu weit)
	var dreiecke := func(zellen: Array) -> int:
		var n := 0
		for z in zellen:
			for s in z.mesh.get_surface_count(): n += z.mesh.surface_get_array_index_len(s) / 3
		return n
	var dk: int = dreiecke.call(klein_zellen)
	var dn: int = dreiecke.call(netz_zellen)
	pruefe(dk > 0 and dk < dn, "Kleines %d Dreiecke, Dorfnetz %d: das Dorfnetz behält den größeren Teil" % [dk, dn])
	# Kulissen, Held und Leute werfen weiter
	var kulissen: Array = spiel.gebiet.find_children("Gruppe_*", "MeshInstance3D", true, false).filter(func(m): return not String(m.name).ends_with("_Glas"))
	var ohne: Array = kulissen.filter(func(m): return not wirft(m))
	pruefe(not kulissen.is_empty() and ohne.is_empty(), "Kulissen (Häuser, Stände, Laternen) werfen Schatten: %d, ohne %s" % [kulissen.size(), ohne.slice(0, 4).map(func(m): return m.name)])
	var held_netze: Array = spiel.held.find_children("*", "MeshInstance3D", true, false).filter(func(m): return m.is_visible_in_tree())
	pruefe(held_netze.any(func(m): return wirft(m)), "der Held wirft Schatten")
	var leute: Array = spiel.leute.get_children().filter(func(l): return l is Leute)
	var stumm: Array = leute.filter(func(l): return not l.find_children("*", "MeshInstance3D", true, false).any(func(m): return wirft(m)))
	pruefe(not leute.is_empty() and stumm.is_empty(), "Leute und Tiere werfen Schatten: %d, ohne %s" % [leute.size(), stumm.map(func(l): return l.daten.get("id", "?"))])
	print("DORFSCHATTEN %d Fehler" % fehler)
	quit(1 if fehler else 0)

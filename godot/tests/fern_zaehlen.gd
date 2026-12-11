# Richard 11.12. (A56 Build 320: ohne ferne Kulisse +0 ms, ohne ferne Bäume −11 ms): wie viele „_fern“-Dreiecke bleiben echt, wie viele in der Kulisse, nach Tiefe.
# Run: godot --headless --path godot -s res://tests/fern_zaehlen.gd
extends SceneTree

const Probe = preload("res://kampf/probe.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1080, 2340)
	await process_frame
	seed(7)
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "KROGG"
	root.add_child(p)
	await process_frame
	p._start(7)
	for i in 4:
		await process_frame
	var kf = p.fight
	var stufen := [0.0, 8.0, 12.0, 16.0, 20.0, 24.0, 26.5, 30.0, 40.0, 1000.0]
	var zahl := {"echt": {}, "kulisse": {}, "anders": {}}
	for mi: MeshInstance3D in kf.forest.find_children("*", "MeshInstance3D", true, false):
		var welt: Transform3D = kf.cam.global_transform.affine_inverse() * mi.global_transform
		var art := "kulisse" if mi.name == "FerneBaeume" else "echt"
		for s: int in mi.mesh.get_surface_count():
			var q: Material = mi.mesh.surface_get_material(s)
			var a: Array = mi.mesh.surface_get_arrays(s)
			var pos: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var k: String = art if q != null and String(q.resource_name).ends_with("_fern") else "anders"
			for t: int in range(0, idx.size(), 3):
				var z: float = -maxf(maxf((welt * pos[idx[t]]).z, (welt * pos[idx[t + 1]]).z), (welt * pos[idx[t + 2]]).z)
				var st := 0
				while st < stufen.size() - 2 and z > stufen[st + 1]: st += 1
				zahl[k][st] = int(zahl[k].get(st, 0)) + 1
	print("Kamera ", kf.cam.global_transform.origin, " blickt ", -kf.cam.global_transform.basis.z)
	for k: String in zahl:
		var z: String = ""
		var summe := 0
		for st: int in stufen.size() - 1:
			var n: int = zahl[k].get(st, 0)
			summe += n
			z += "  %s–%s m: %d" % [stufen[st], stufen[st + 1], n]
		print("%s (%d Dreiecke):%s" % [k, summe, z])
	quit(0)

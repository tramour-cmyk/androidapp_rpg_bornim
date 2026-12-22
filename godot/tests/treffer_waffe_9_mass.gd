# (9) Treffertest, Messwerkzeug (Tübingen 22.12.; Auftrag Sokrates nach Chef 22.12., 11:00): gibt je Waffe im Kampf ihr Netz als
# Profil längs der Achse aus, im Raum des Waffenmodells (Ursprung = Griff, Schaft +Y; regeln/halt.json). Daraus sind Klingenbeginn,
# Kopf und Schneide in tests/treffer_waffe_9.json abgelesen. Nur Messung, kein Spielcode.
# Zeile MASS|<Waffe>|y|x von|x bis|z von|z bis|Punkte, je Höhe y (mm-genau). <Waffe>: Kennung des Helden (longsword) oder
# <Art>:<Kit>[:Nebenhand] des Gegners.
# Aufruf: godot --headless --path godot -s res://tests/treffer_waffe_9_mass.gd   (GEGNER=GRAK KLASSE=FIGHTER, mit gebauten Modellen)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var p: Variant = Probe.new()
	p.hero_cls = _umg("KLASSE", "FIGHTER")
	p.merc_cls = _umg("SOELDNER", "FIGHTER")
	p.foe = _umg("GEGNER", "GRAK")
	root.add_child(p)
	await process_frame
	p._start(1)
	for i in 12:
		await process_frame
	var gesehen := {}
	for id: String in p.fight.figures:
		var f: Variant = p.fight.figures[id]
		for at: Variant in f.find_children("*", "BoneAttachment3D", true, false):
			var was := String(at.get_meta("was", ""))
			for mm: Variant in at.find_children("*", "MeshInstance3D", true, false):
				var key := was
				if f.fighter.monster != null:
					if not (String(mm.name) in ["Waffe", "Nebenhand"]):
						continue
					key = "%s:%s%s" % [f._gob_art(), f._gob_kit(), ":Nebenhand" if String(mm.name) == "Nebenhand" else ""]
				elif was == "" or at.get_child_count() == 0:
					continue
				if gesehen.has(key):
					continue
				gesehen[key] = true
				# Held: Raum des angehängten Modells (wie Halt.gegenstand); Gegner: Raum des Netzes „Waffe“
				var rel: Transform3D = Transform3D.IDENTITY
				if f.fighter.monster == null:
					rel = (at.get_child(0) as Node3D).global_transform.affine_inverse() * mm.global_transform
				var hoehen := {}
				for si in mm.mesh.get_surface_count():
					for q: Vector3 in (mm.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
						var w: Vector3 = rel * q
						var k := roundi(w.y * 1000.0)
						if not hoehen.has(k):
							hoehen[k] = [INF, -INF, INF, -INF, 0]
						var h: Array = hoehen[k]
						h[0] = minf(h[0], w.x); h[1] = maxf(h[1], w.x); h[2] = minf(h[2], w.z); h[3] = maxf(h[3], w.z); h[4] += 1
				var ks := hoehen.keys()
				ks.sort()
				for k: int in ks:
					print("MASS|%s|%.3f|%.3f|%.3f|%.3f|%.3f|%d" % [key, k / 1000.0, hoehen[k][0], hoehen[k][1], hoehen[k][2], hoehen[k][3], hoehen[k][4]])
	quit(0)


func _umg(n: String, sonst: String) -> String:
	return OS.get_environment(n) if OS.get_environment(n) != "" else sonst

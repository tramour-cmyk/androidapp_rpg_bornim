extends SceneTree
# 2182 Messung: Querschnitt der Waffe je Höhe im Griffrahmen (Kasten x, z in cm)
func _initialize() -> void:
	for e in [["staff", 8, [-20, -10, 0, 10, 20]], ["greataxe", 1, [-34, -30, -25, -20, -15, -10, 0]], ["light_crossbow", 1, [-10, -5, 0, 5, 10]], ["light_crossbow", 8, [-5, 0, 5]], ["longbow", 1, [0]], ["staff", 1, [0]]]:
		var w: Dictionary = Staffel.daten()["waffen"]
		var datei := ""
		for f in w[e[0]]: if int(f["ab"]) <= e[1]: datei = String(f["datei"])
		var d := Staffel.lade(datei)
		var halt := Halt.gegenstand(datei)
		var hm := halt.duplicate(); hm["vorn"] = Vector3.RIGHT
		var gi := Halt.griff_rahmen(hm).affine_inverse()
		for c in e[2]:
			var lo := Vector2(INF, INF); var hi := -lo
			for mi in d.find_children("*", "MeshInstance3D", true, false) + ([d] if d is MeshInstance3D else []):
				var me := (mi as MeshInstance3D).mesh
				var tr := gi * HeldFigur.im_raum(d, mi)
				for su in me.get_surface_count():
					var ar := me.surface_get_arrays(su)
					var vs: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]
					var ix = ar[Mesh.ARRAY_INDEX]
					var n: int = ix.size()
					for t in range(0, n - 2, 3):
						var p: Array[Vector3] = []
						for k in 3: p.append(tr * vs[ix[t + k]])
						var y: float = float(c) * 0.01
						for k in 3:
							var u := p[k]; var v := p[(k + 1) % 3]
							if (u.y - y) * (v.y - y) > 0.0 or is_equal_approx(u.y, v.y): continue
							var q := u.lerp(v, (y - u.y) / (v.y - u.y))
							lo = lo.min(Vector2(q.x, q.z)); hi = hi.max(Vector2(q.x, q.z))
			print("SCHNITT2182 %s %d (%s) y %d cm: x %.1f..%.1f z %.1f..%.1f cm" % [e[0], e[1], datei, c, lo.x * 100, hi.x * 100, lo.y * 100, hi.y * 100])
	quit(0)

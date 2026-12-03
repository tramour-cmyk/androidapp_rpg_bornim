extends SceneTree
# 2182 Messung: Lage der Fäuste und des Schafts im Stehen/Gehen (Zweihand) gegen Becken und Oberschenkel
func _initialize() -> void: _lauf.call_deferred()
func _lauf() -> void:
	for wf in [["greataxe", 1], ["halberd", 1], ["spear", 1], ["greatsword", 1], ["staff", 8], ["shortbow", 1], ["light_crossbow", 1]]:
		var m := HeldFigur.baue({"klasse": "", "modell": "WACHE_M", "aussehen": {"geschlecht": "m"}, "volk": "HUMAN"}, [])
		root.add_child(m)
		var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
		var ap := Gebiet.finde(m, "AnimationPlayer") as AnimationPlayer
		HeldFigur.bewaffne(m, sk, {"MAIN_HAND": {"uid": 1, "base": wf[0], "rarity": "COMMON", "ilvl": wf[1], "guete": 0, "rolls": [], "unique": null, "name_seed": 1}})
		var tg: Tragen = null
		for c in sk.get_children(): if c is Tragen and c.gang != "schildarm": tg = c
		for bew in ["Stehen", ("Gehen_" + tg.gang) if tg.gang != "" else "Gehen"]:
			ap.play(bew, 0.0)
			for f in 12: await process_frame
			ap.seek(ap.current_animation_length * 0.3, true); ap.speed_scale = 0.0
			for f in 4: await process_frame
			var aus := []
			var cb := func():
				var r := Tragen.halt_punkt(sk, "r", 0.019).origin; var l := Tragen.halt_punkt(sk, "l", 0.019).origin
				var W := sk.global_transform.affine_inverse() * tg.waffe.global_transform * Halt.griff_rahmen(tg.halt)
				var t := []
				for b in ["pelvis", "thigh_r", "thigh_l", "calf_r", "spine_02"]:
					var p := sk.get_bone_global_pose(sk.find_bone(b)).origin - W.origin
					var d := W.basis.y.normalized()
					t.append("%s %.0f cm bei %.0f" % [b, 100.0 * (p - d * p.dot(d)).length(), 100.0 * p.dot(d)])
				var hm := tg.halt.duplicate(); hm["vorn"] = Vector3.RIGHT
				var W2 := tg.waffe.global_transform * Halt.griff_rahmen(hm)
				var c2 := W2 * Vector3(-0.0035, 0.0, -0.0385)
				var fq: Vector3 = tg.faust_welt - c2; var dq := W2.basis.y.normalized()
				if wf[0] == "staff": print("LAGE2182 Stab 8: Faustmitte zur Mitte des Holzes (Schnitt bei 0) %.1f cm" % (100.0 * (fq - dq * fq.dot(dq)).length()))
				aus.append("Fäuste Abstand %.0f cm, r %s l %s, Achse %s, unten %.2f laenge %.2f; Achse zu Knochen: %s" % [100.0 * r.distance_to(l), r.snapped(Vector3.ONE * 0.01), l.snapped(Vector3.ONE * 0.01), W.basis.y.normalized().snapped(Vector3.ONE * 0.01), float(tg.halt.get("unten", 0)), float(tg.halt.get("laenge", 0)), ", ".join(t)])
			sk.skeleton_updated.connect(cb)
			for f in 3: await process_frame
			sk.skeleton_updated.disconnect(cb)
			print("LAGE2182 %s %d %s gang=%s art=%s: %s" % [wf[0], wf[1], bew, tg.gang, tg.art, aus[-1] if aus.size() else "-"])
		m.queue_free(); await process_frame
	quit(0)

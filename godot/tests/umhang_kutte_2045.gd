# 2045 Messung (umhang_kutte_2045, ohne Grenze): Kleidung vor dem Umhang, wie die Kamera sieht: Kamera hinten seitlich (145 Grad wie Bild umhang, dazu 180 und 215), Strahlen
# im Gitter 2 cm; Treffer am Umhang und an der Kleidung (ohne Leib, Kopf, Haar): Kleidung naeher an der Kamera als der Umhang um
# mehr als 5 mm, unter Halshoehe - 0,1 m = Kleidung sticht vor (Punkte). ALT=1: Rueckfall (Novizenkutte). BEW=<Bewegungen,> statt Stehen,Stehen_2
# LISTE=1 (Pruefer 30.11., 08:25): alle 6 Bilder, Gitter 1 cm bis Halshoehe - 0,05 m, Grenze 3 mm; je Treffer die 3 naechsten Kleidungsecken
#   als „VORN <g> <Bewegung> <Bild> <Grad> <vor m> ruhe <Ruhelage>“ fuer tools/blender348/v3/kutte_umhang_liste.py
extends "res://tests/durchstich_1631.gd"
var welle := OS.get_environment("BEW")
var liste := OS.get_environment("LISTE") == "1"   # 2045: Ecken vor dem Umhang ausgeben (VORN, fuer kleid_mh_umhang.py LISTE)
func _lauf() -> void:
	var w3 := root.world_3d
	for g in ["m", "w"]:
		var hw := BrsHeld.fuer_spiel("Test", "Mensch", "Klosterschüler")
		var a := hw.ausruestung.duplicate(); a["CLOAK"] = {"base": "cloak"}
		HeldFigur.mh_fehlt = OS.get_environment("ALT") == "1"
		var m := HeldFigur.baue({"herkunft": "Klosterschüler", "volk": "HUMAN", "aussehen": {"geschlecht": g}, "ausruestung": a}, [])
		HeldFigur.mh_fehlt = false
		root.add_child(m)
		await process_frame
		var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
		var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
		var netz := _sammle(sk)
		netz_lage = netz["lage"]
		sk.skeleton_updated.connect(_nach_update.bind(sk))
		var haltung: Node = null
		for c in sk.get_children():
			if c is HeldFigur.Haltung: haltung = c
		ap.speed_scale = 0.0
		var tri: PackedInt32Array = netz["tri"]; var lage: PackedInt32Array = netz["lage"]
		var art := []   # 1 Umhang, 2 Kleidung, 0 sonst
		for ln in netz["lname"]:
			var s := String(ln)
			art.append(1 if s.begins_with("Teil_UMHANG") else (0 if (s.begins_with("Leib_") or s.contains("Regular") or s.contains("Eye") or s.contains("Hair") or s.contains("Head")) else 2))
		var zeilen := []
		for bew in (welle.split(",") if welle != "" else ["Stehen", "Stehen_2"]):
			var hoechst := 0
			for b in (range(6) if liste else [0, 2, 4]):
				ap.play(bew, 0.0); ap.seek(ap.get_animation(bew).length * float(b) / 6.0, true)
				if haltung: haltung.grund_w = -1.0; haltung.arm_w = -1.0; haltung.dame_w = -1.0
				_posen = []; _warte = true
				await process_frame; await process_frame
				var V: PackedVector3Array = _haut(netz, _posen)[0]
				var hals: Vector3 = (_posen[sk.find_bone("neck_01")] as Transform3D).origin
				var koerper := []
				var fti := PackedInt32Array()
				for k in [1, 2]:
					var f := PackedVector3Array()
					for t in range(0, tri.size(), 3):
						if art[lage[tri[t]]] == k:
							f.append_array([V[tri[t]], V[tri[t + 1]], V[tri[t + 2]]])
							if k == 2: fti.append(t)
					var sh := ConcavePolygonShape3D.new(); sh.backface_collision = true; sh.set_faces(f)
					var body := StaticBody3D.new(); body.collision_layer = k; var cs := CollisionShape3D.new(); cs.shape = sh; body.add_child(cs)
					root.add_child(body); koerper.append(body)
				await physics_frame; await physics_frame
				var zelle := {}
				for i in V.size():
					if art[lage[i]] != 2: continue
					var c := Vector3i((V[i] / 0.03).floor())
					if not zelle.has(c): zelle[c] = PackedInt32Array()
					zelle[c].append(i)
				var ds := w3.direct_space_state
				var n := 0
				for grad in [145.0, 180.0, 215.0]:
					var r := deg_to_rad(grad)
					var blick := Vector3(-sin(r), 0, -cos(r))   # Kamera hinter der Figur bei grad, Blick zur Figur
					var quer := Vector3(cos(r), 0, -sin(r))
					for iy in range(int((hals.y - (0.05 if liste else 0.1)) / 0.02)):
						for ix in range(-30, 31):
							for sub in (4 if liste else 1):
								var von := -blick * 2.0 + quer * (ix * 0.02 + (sub % 2) * 0.01) + Vector3(0, iy * 0.02 + 0.1 + (sub / 2) * 0.01, 0)
								var q1 := PhysicsRayQueryParameters3D.create(von, von + blick * 4.0, 1)
								var q2 := PhysicsRayQueryParameters3D.create(von, von + blick * 4.0, 2)
								var h1 := ds.intersect_ray(q1); var h2 := ds.intersect_ray(q2)
								if h1.is_empty() or h2.is_empty(): continue
								if von.distance_to(h2["position"]) < von.distance_to(h1["position"]) - (0.003 if liste else 0.005):
									n += 1
									if not liste: continue
									var hp: Vector3 = h2["position"]; var c0 := Vector3i((hp / 0.03).floor())
									var vor := von.distance_to(h1["position"]) - von.distance_to(h2["position"])
									var R0: PackedVector3Array = netz["V"]
									var nah := []
									for dx in [-1, 0, 1]:
										for dy in [-1, 0, 1]:
											for dz in [-1, 0, 1]:
												for i in zelle.get(c0 + Vector3i(dx, dy, dz), PackedInt32Array()):
													var dd := V[i].distance_to(hp)
													if dd < 0.03: nah.append([dd, i])
									nah.sort()
									for q in mini(3, nah.size()):
										print("VORN ", g, " ", bew, " ", b, " ", grad, " ", snappedf(vor, 0.001), " ruhe ", R0[nah[q][1]])
				for body in koerper: body.queue_free()
				await physics_frame
				hoechst = maxi(hoechst, n)
			zeilen.append("%s %d" % [bew, hoechst])
		print("UMHANGMESS ", g, " Kleidung vor dem Umhang (Punkte, 3 Ansichten): ", ", ".join(zeilen))
		sk.skeleton_updated.disconnect(_nach_update)
		m.queue_free(); await process_frame
	quit()

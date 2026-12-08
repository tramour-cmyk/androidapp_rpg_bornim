# 2045 (Projektplan 4.4, 08.12.): Bild zu durchstich_1631 am Klosterschüler: wo stechen die Ecken durch. Misst mit dem Code von
# durchstich_1631 (gleiche Strahlen, gleiche Grenzen; nichts daran geändert), je Mann/Frau, ohne/mit Umhang, je Bewegung das Bild mit
# den meisten Ecken, und zeichnet die Figur in dieser Pose (Spielfigur, Toon-Licht, Tusche, Schatten) mit einem roten Punkt je Ecke (auch durch die Figur hindurch zu sehen),
# aus der Richtung, aus der die meisten Punkte zu sehen sind (ANSICHT=alle: vorn, Seite, hinten). Zeile „STELLEN <Figur> <Bewegung>:
# durch <n> Bild <b>/6 Ansicht <Grad> <wo>“, Bild <AUS>/<Figur>_<Bewegung>[_<Grad>].png; OHNE_PUNKTE=1: gleiche Bilder ohne Punkte.
# DETAIL=1: Zeilen „STUECK …“ (Kasten je Stück) und „PAAR …“ (welches Stück durch welches, mittlerer Ort).
# ZUG=1: dazu Zeile „ZUGSTELLEN …“ (gezogene Dreiecke nach Lage und Höhe). KAM=<Höhe>,<Abstand>: Ausschnitt.
# ALT=1: Rückfall (Novizenkutte wie main). BEW=<Bewegungen,> statt Stehen,Stehen_2,Gehen,Hieb. NUR=m|w.
# Aufruf: AUS=<ordner> godot --path . --rendering-method mobile --resolution 540x1170 -s res://tests/kutte_stellen_2045.gd
extends "res://tests/durchstich_1631.gd"

const Pruef = preload("res://tests/kutte_2045.gd")
var aus := OS.get_environment("AUS")

func _lauf() -> void:
	if aus == "" or not HeldFigur.da():
		print("STELLEN2045 ohne AUS oder ohne Kaufmodelle"); quit(0); return
	DirAccess.make_dir_recursive_absolute(aus)
	var bew_l := Array((OS.get_environment("BEW") if OS.get_environment("BEW") != "" else "Stehen,Stehen_2,Gehen,Hieb").split(","))
	var alt_ := OS.get_environment("ALT") == "1"
	var alle := OS.get_environment("ANSICHT") == "alle"
	var punkte := OS.get_environment("OHNE_PUNKTE") != "1"
	for g in ["m", "w"]:
		if OS.get_environment("NUR") != "" and OS.get_environment("NUR") != g: continue
		for um in [false, true]:
			var hw := BrsHeld.fuer_spiel("Test", "Mensch", "Klosterschüler")
			var a := hw.ausruestung.duplicate(true)
			if um: a["CLOAK"] = {"base": "cloak"}
			HeldFigur.mh_fehlt = alt_
			var mats := []
			var m := HeldFigur.baue({"herkunft": "Klosterschüler", "volk": "HUMAN", "aussehen": {"geschlecht": g}, "ausruestung": a}, mats)
			HeldFigur.mh_fehlt = false
			if m == null: continue
			Pruef.hieb_dazu(m)
			var name := "KLOSTER_%s%s" % [g.to_upper(), "+Umhang" if um else ""]
			var sv := _buehne(mats)
			sv.add_child(m)
			await process_frame
			var sk := Gebiet.finde(m, "Skeleton3D") as Skeleton3D
			var ap := m.get_node_or_null("AnimationPlayer") as AnimationPlayer
			var netz := _sammle(sk)
			netz_lage = netz["lage"]
			var rest := []
			for i in sk.get_bone_count(): rest.append(sk.get_bone_global_rest(i))
			var lage0 := _haut(netz, rest)
			var V0: PackedVector3Array = lage0[0]
			var N0: PackedVector3Array = lage0[1]
			var gitter0 := _gitter(V0, netz["tri"])
			if OS.get_environment("DETAIL") == "1":   # Stücke: Ecken, Kasten in der Ruhelage
				var kasten := {}
				for i in V0.size():
					var l: int = netz["lage"][i]
					if not kasten.has(l): kasten[l] = [0, V0[i], V0[i]]
					kasten[l][0] += 1; kasten[l][1] = (kasten[l][1] as Vector3).min(V0[i]); kasten[l][2] = (kasten[l][2] as Vector3).max(V0[i])
				for l in kasten:
					if String(netz["lname"][l]).begins_with("Teil_"): print("STUECK %s %s: %d Ecken, %s bis %s" % [name, netz["lname"][l], kasten[l][0], kasten[l][1], kasten[l][2]])
			var deckt := {}
			var laengen := _kanten(V0, netz["tri"])
			var mit_zug := OS.get_environment("ZUG") == "1"
			for i in V0.size():
				var h := _strahl(V0, netz, gitter0, V0[i] + N0[i] * 0.001, N0[i], WEIT, netz["lage"][i], false)
				if h[0] >= 0: deckt[i] = h[1]
			sk.skeleton_updated.connect(_nach_update.bind(sk))
			var haltung: Node = null
			for c in sk.get_children():
				if c is HeldFigur.Haltung: haltung = c
			ap.speed_scale = 0.0
			for bew in bew_l:
				if not ap.has_animation(bew): continue
				var an := ap.get_animation(bew)
				var best := -1; var best_b := 0; var best_p := []; var best_n := []; var best_wo := {}
				var zug_best := -1; var zug_p := []; var zug_wo := {}
				var paar := {}   # DETAIL=1: je Paar Anzahl über alle Bilder, mittlerer Ort in der Pose und in der Ruhelage
				for b in BILDER:
					await _pose(ap, haltung, bew, an.length * float(b) / float(BILDER))
					if _posen.is_empty(): continue
					var lage := _haut(netz, _posen)
					var V: PackedVector3Array = lage[0]
					var N: PackedVector3Array = lage[1]
					var gitter := _gitter(V, netz["tri"])
					var rand := _rand_gitter(V, netz["rand"])
					var p := []; var nn := []; var wo := {}
					for i in deckt:
						var l: int = deckt[i]
						var h := _strahl(V, netz, gitter, V[i] - N[i] * 0.001, -N[i], DURCH_WEIT, l, true)
						if h[0] < 0 or h[2] < DURCH_MIN: continue
						if _nah_rand(rand, V, h[3], l): continue
						p.append(V[i]); nn.append(N[i])
						var k := "%s>%s" % [netz["lname"][netz["lage"][i]], netz["lname"][l]]
						wo[k] = wo.get(k, 0) + 1
						if not paar.has(k): paar[k] = [0, Vector3.ZERO, Vector3.ZERO]
						paar[k][0] += 1; paar[k][1] += V[i]; paar[k][2] += V0[i]
					if mit_zug:   # gezogene Dreiecke wie _zug (ZUG_FAKTOR, ZUG_LANG), Mitte je Dreieck
						var tri: PackedInt32Array = netz["tri"]
						var zp := []; var zw := {}
						for t in range(0, tri.size(), 3):
							var a3 := V[tri[t]]; var b3 := V[tri[t + 1]]; var c3 := V[tri[t + 2]]
							var lg := maxf(a3.distance_to(b3), maxf(b3.distance_to(c3), c3.distance_to(a3)))
							if lg > ZUG_LANG and lg > laengen[t / 3] * ZUG_FAKTOR:
								zp.append((a3 + b3 + c3) / 3.0)
								var zk := "%s %.1f m" % [netz["lname"][netz["lage"][tri[t]]], (a3.y + b3.y + c3.y) / 3.0]
								zw[zk] = zw.get(zk, 0) + 1
						if zp.size() > zug_best: zug_best = zp.size(); zug_p = zp; zug_wo = zw
						if b == BILDER - 1:
							var zo := zug_wo.keys(); zo.sort_custom(func(x, y): return zug_wo[x] > zug_wo[y])
							print("ZUGSTELLEN %s %s: Zug %d  %s" % [name, bew, zug_best, ", ".join(zo.slice(0, 8).map(func(x): return "%s: %d" % [x, zug_wo[x]]))])
					if p.size() > best:
						best = p.size(); best_b = b; best_p = p; best_n = nn; best_wo = wo
				# Pose des Bilds mit den meisten Ecken, Punkte am Skelett (Ecken stehen im Raum des Skeletts)
				await _pose(ap, haltung, bew, an.length * float(best_b) / float(BILDER))
				var halter := Node3D.new()
				sk.add_child(halter)
				if punkte:
					for q in best_p:
						var mi := MeshInstance3D.new()
						var s := SphereMesh.new(); s.radius = 0.014; s.height = 0.028; s.radial_segments = 8; s.rings = 4
						var mat := StandardMaterial3D.new(); mat.albedo_color = Color(1, 0, 0); mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mat.no_depth_test = true; mat.render_priority = 10
						s.material = mat
						mi.mesh = s; mi.position = q; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
						halter.add_child(mi)
				# Ansicht: Drehung der Figur, bei der die meisten Normalen der Ecken zur Kamera (+z) zeigen
				var grad_l := [0, 90, 180, 270]
				var wahl := 0; var meist := -1.0
				for gr in grad_l:
					var d := Vector3(0, 0, 1).rotated(Vector3.UP, -deg_to_rad(float(gr)))   # Kamerarichtung im Raum der Figur
					var su := 0.0
					for x in best_n: su += maxf(0.0, (sk.transform.basis * (x as Vector3)).dot(d))
					if su > meist: meist = su; wahl = gr
				var oben := best_wo.keys()
				oben.sort_custom(func(x, y): return best_wo[x] > best_wo[y])
				print("STELLEN %s %s: durch %d Bild %d/6 Ansicht %d  %s" % [name, bew, best, best_b, wahl, ", ".join(oben.slice(0, 5).map(func(x): return "%s: %d" % [x, best_wo[x]]))])
				if OS.get_environment("DETAIL") == "1":
					for k in paar:
						var q: Array = paar[k]
						print("PAAR %s %s %s: %d  Pose %s  Ruhe %s" % [name, bew, k, q[0], (q[1] as Vector3) / float(q[0]), (q[2] as Vector3) / float(q[0])])
				for gr in (grad_l if alle else [wahl]):
					m.rotation.y = deg_to_rad(float(gr))
					for k in 3: await process_frame
					await RenderingServer.frame_post_draw
					var datei := aus.path_join("%s_%s%s.png" % [name.replace("+", "_"), bew, ("_%d" % gr) if alle else ""])
					sv.get_texture().get_image().save_png(datei)
				m.rotation.y = 0.0
				halter.queue_free()
			sk.skeleton_updated.disconnect(_nach_update)
			sv.queue_free()
			await process_frame
	print("STELLEN2045 fertig")
	quit(0)

func _pose(ap: AnimationPlayer, haltung: Node, bew: String, t: float) -> void:
	ap.play(bew, 0.0)
	ap.seek(t, true)
	if haltung:
		haltung.grund_w = -1.0; haltung.arm_w = -1.0; haltung.dame_w = -1.0
	_posen = []
	_warte = true
	await process_frame
	await process_frame

# Bühne wie kutte_bild_2045 _ausschnitt: Toon-Licht, Boden für den Schatten, Kamera auf die ganze Figur
func _buehne(mats: Array) -> SubViewport:
	var sv := SubViewport.new()
	sv.size = Vector2i(400, 600)
	sv.own_world_3d = true
	sv.msaa_3d = Viewport.MSAA_4X
	sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(sv)
	var welt := WorldEnvironment.new()
	welt.environment = Environment.new()
	welt.environment.background_mode = Environment.BG_COLOR
	welt.environment.background_color = Color(0.05, 0.045, 0.04)
	welt.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	welt.environment.ambient_light_color = Color(0.55, 0.5, 0.45)
	sv.add_child(welt)
	var sonne := DirectionalLight3D.new()
	sonne.light_color = Color(1.0, 0.92, 0.8)
	sonne.rotation_degrees = Vector3(-40, -30, 0)
	sonne.shadow_enabled = true
	sv.add_child(sonne)
	var boden := MeshInstance3D.new()
	var pm := PlaneMesh.new(); pm.size = Vector2(4, 4)
	boden.mesh = pm
	var bm := StandardMaterial3D.new(); bm.albedo_color = Color(0.22, 0.2, 0.17)
	boden.material_override = bm
	sv.add_child(boden)
	for x in mats:
		(x as ShaderMaterial).set_shader_parameter("metall", 1.0)
		(x as ShaderMaterial).set_shader_parameter("licht_dir", Basis.from_euler(sonne.rotation).z)
	var kam := Camera3D.new()
	var mitte := Vector3(0, 0.88, 0)
	kam.fov = 30.0
	kam.position = mitte + Vector3(0, 0.25, 4.2)
	if OS.get_environment("KAM") != "":   # KAM=<Höhe der Mitte>,<Abstand>: Ausschnitt (Kopf: 1.55,1.3)
		mitte = Vector3(0, float(OS.get_environment("KAM").get_slice(",", 0)), 0)
		kam.position = mitte + Vector3(0, 0.05, float(OS.get_environment("KAM").get_slice(",", 1)))
	sv.add_child(kam)
	kam.look_at_from_position(kam.position, mitte, Vector3.UP)
	return sv

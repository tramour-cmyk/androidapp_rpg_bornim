extends SceneTree
# K1-112: Hoehlenwaende (auch innere Trennwaende), die den Helden oder den begehbaren Boden bis 3 m um ihn
# herum auf derselben Raumseite verdecken, senken sich auf ihre niedrige Bruestung (_tief) ab.
# Prueft alle 4 Stellen aus dem ROT-Befund (Gang 11,14, Halle 12,3, Teich 7,15, Kroggs Lager 15,11),
# den Rueckbau beim Weggehen, die unveraenderte Zahl der Lampen, aktive Schattenwerfer und den Nebel-Erhalt
# (nie Gesehenes bleibt schwarz).
# Aufruf: im Ordner godot mit -s res://tests/k1_112_felswaende.gd; massgeblich ist die Zeile K1_112.

var fehler := 0


func _initialize() -> void:
	_alles.call_deferred()


func _pruef(was: String, gut: bool, info := "") -> void:
	print(("gut " if gut else "FALSCH ") + was + ("" if info == "" else ": " + info))
	if not gut:
		fehler += 1


func _warte_blende(rl: Raumlicht, max_s := 1.5) -> void:
	var t0 := Time.get_ticks_msec()
	var rahmen := 0
	var kam := root.get_camera_3d()
	while Time.get_ticks_msec() - t0 < int(max_s * 1000.0):
		await process_frame
		rahmen += 1
		if rahmen < 3 or kam == null:
			continue
		var blick := -kam.global_basis.z
		blick.y = 0.0
		blick = blick.normalized()
		var aktiv := false
		for i in rl._wand_blend.size():
			var w: Array = rl.waende[i]
			var soll_hoch: bool = (w[3] as Vector3).dot(blick) < 0.3 and not (i < rl._verdeckt.size() and rl._verdeckt[i])
			var ziel := 0.0 if soll_hoch else 1.0
			if not is_equal_approx(rl._wand_blend[i], ziel):
				aktiv = true
				break
		if not aktiv:
			return


func _alles() -> void:
	if not FileAccess.file_exists("res://daten/cave-info.json") or not FileAccess.file_exists("res://daten/cave.bin"):
		if OS.get_environment("KERNTEST") == "1":
			print("K1_112 ohne Daten (cave.bin/cave-info.json fehlt), 0 Fehler")
			quit(0)
		else:
			print("FEHLER K1_112 ohne Daten (cave.bin/cave-info.json fehlt); ueberspringen darf nur der Kerntest (KERNTEST=1)")
			print("K1_112 FEHLER, 1 Fehler")
			quit(1)
		return

	Testmodus.alles_sichtbar = false
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for _i in 6:
		await process_frame

	spiel.werte = BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	spiel.werte.anlegen_nebenhand(Beute.fackel(-99))
	spiel.zustand.setze(Geschichte.GATE_OPEN)
	spiel.zustand.setze("cave_seen")
	spiel.zustand.minuten = 12 * 60
	spiel.betrete("cave", Vector2i(10, 18), "UP")
	if spiel.herde != null:
		spiel.remove_child(spiel.herde)
		spiel.herde.free()
		spiel.herde = null
	await process_frame
	await process_frame

	var g: Gebiet = spiel.gebiet
	var rl: Raumlicht = g.raumlicht
	var kam: Kamera = spiel.kamera
	_pruef("Raumlicht erkennt Hoehle", rl != null and rl.hoehle)
	if rl == null:
		print("K1_112 FEHLER, %d Fehler" % fehler)
		quit(1)
		return

	var lampen_start: int = rl.find_children("*", "Light3D", true, false).size()
	var schatten_start: int = g.find_children("*_Schatten", "MeshInstance3D", true, false).size()
	_pruef("Lampen vorhanden", lampen_start > 0, "%d" % lampen_start)
	_pruef("Schattenwerfer (schattenfels) vorhanden", schatten_start > 0, "%d" % schatten_start)

	# 0. Vorbau beim Laden: alle TriangleMeshes sofort vorhanden (nicht erst beim ersten Treffer im Lauf)
	var vorgebaut := 0
	var mit_netz := 0
	for i in rl.waende.size():
		var mi := rl.waende[i][0] as MeshInstance3D
		if mi != null and mi.mesh != null:
			mit_netz += 1
			if i < rl._wand_netze.size() and rl._wand_netze[i] != null and rl._wand_netze[i][2] is TriangleMesh:
				vorgebaut += 1
	_pruef("TriangleMeshes beim Laden vorgebaut", mit_netz > 0 and vorgebaut == mit_netz, "%d/%d" % [vorgebaut, mit_netz])

	# 0b. Weicher Blenden-Shader (wand_weg) auf allen hohen Hoehlenwaenden vorhanden
	var mit_blende := 0
	for i in rl._wand_mats.size():
		for m: ShaderMaterial in rl._wand_mats[i]:
			if m.shader != null and m.shader.code.contains("wand_weg"):
				mit_blende += 1
				break
	_pruef("Weiches Blenden (wand_weg) auf Hoehlenwaenden aktiv", mit_blende == mit_netz, "%d/%d" % [mit_blende, mit_netz])

	kam.nah = false
	kam.zoom = Kamera.FERN
	kam.gieren_ziel = Kamera.NORD

	var stellen := [
		["gang", Vector2i(11, 14)],
		["halle", Vector2i(12, 3)],
		["teich", Vector2i(7, 15)],
		["kroggs_lager", Vector2i(15, 11)],
	]

	var wand_netze: Array = []
	for w: Array in rl.waende:
		var mi := w[0] as MeshInstance3D
		wand_netze.append([mi, mi.mesh.generate_triangle_mesh() if mi and mi.mesh else null, mi.global_transform.affine_inverse() if mi else Transform3D.IDENTITY])

	for st in stellen:
		var nm: String = st[0]
		var pos: Vector2i = st[1]
		if spiel.nebel != null:
			spiel.nebel.vergiss()
		spiel.held.setze(pos, "UP")
		if spiel.nebel != null:
			spiel.nebel.neu = true
		kam.springe()
		await _warte_blende(rl, 1.5)
		await process_frame

		var hp: Vector3 = spiel.held.global_position
		var zur := kam.global_basis.z.normalized()
		var quer := kam.global_basis.x.normalized()

		# 1. Keine sichtbare _hoch-Wand darf den Helden oder begehbaren Boden bis 3 m (selbe Raumseite) verdecken
		var verdeckend: Array[String] = []
		for wn: Array in wand_netze:
			var mi := wn[0] as MeshInstance3D
			var tm := wn[1] as TriangleMesh
			if mi == null or not mi.visible or tm == null:
				continue
			var xf_inv: Transform3D = wn[2]
			var traf := false
			for h: float in Raumlicht.VERDECK_HOEHEN:
				for s: float in Raumlicht.VERDECK_BREITEN:
					var von: Vector3 = hp + Vector3(0.0, h, 0.0) + quer * s
					if not tm.intersect_segment(xf_inv * von, xf_inv * (von + zur * Raumlicht.VERDECK_STRAHL_M)).is_empty():
						traf = true
						break
				if traf:
					break
			if not traf:
				var rk := int(ceilf(Raumlicht.VERDECK_RADIUS_M / Karte.TS))
				for dy in range(-rk, rk + 1):
					for dx in range(-rk, rk + 1):
						var kt := pos + Vector2i(dx, dy)
						if not g.karte.begehbar(kt):
							continue
						var bp := g.karte.kachel_pos(kt)
						if Vector2(bp.x - hp.x, bp.z - hp.z).length() > Raumlicht.VERDECK_RADIUS_M:
							continue
						if not Raumlicht._freie_raumlinie(g.karte, pos, kt):
							continue
						var bvon := bp + Vector3(0.0, Raumlicht.VERDECK_BODEN_Y, 0.0)
						if not tm.intersect_segment(xf_inv * bvon, xf_inv * (bvon + zur * Raumlicht.VERDECK_STRAHL_M)).is_empty():
							traf = true
							break
					if traf:
						break
			if traf:
				verdeckend.append(String(mi.name))
		_pruef("%s (%d,%d): keine hohe Wand verdeckt Held oder 3m-Boden" % [nm, pos.x, pos.y], verdeckend.is_empty(), str(verdeckend))

		# 2. Mindestens eine hohe Rueckwand bleibt sichtbar (nicht alles pauschal ausgeblendet)
		var hoch_sichtbar := 0
		for w: Array in rl.waende:
			if w[0] != null and (w[0] as Node3D).visible:
				hoch_sichtbar += 1
		_pruef("%s (%d,%d): Rueckwaende bleiben hoch" % [nm, pos.x, pos.y], hoch_sichtbar > 0, "%d hoch" % hoch_sichtbar)

		# 3. Nie Gesehenes bleibt schwarz im Nebelbild
		var neb: Nebel = spiel.nebel
		_pruef("%s: Nebel aktiv" % nm, neb != null and neb.an)
		if neb != null and neb.an:
			# Waehle eine weit entfernte Kachel, die sicher nie gesehen wurde
			var fern_k := Vector2i(10, 1) if pos.y >= 10 else Vector2i(10, 18)
			var stufe := neb.nebel(fern_k.x, fern_k.y)
			var px := neb.bild.get_pixel(fern_k.x * Nebel.SUB + 1, fern_k.y * Nebel.SUB + 1).r
			_pruef("%s: nie gesehene Kachel (%d,%d) bleibt schwarz" % [nm, fern_k.x, fern_k.y], stufe == 0 and px >= 0.99, "stufe=%d px=%.3f" % [stufe, px])

	# 4. Weggehen vom Teich stellt die Trennwand weich (mit Haltezeit) wieder auf hoch
	spiel.held.setze(Vector2i(7, 15), "LEFT")
	kam.springe()
	await _warte_blende(rl, 1.5)
	var w0 := g.find_child("Gruppe_Wand_N_hoch_0", true, false) as Node3D
	var w43 := g.find_child("Gruppe_Wand_W_hoch_43", true, false) as Node3D
	_pruef("Teich (7,15): Trennwaende 0 & 43 abgesenkt", w0 != null and not w0.visible and w43 != null and not w43.visible)
	spiel.held.setze(Vector2i(3, 8), "UP")
	kam.springe()
	# Direkt nach dem Verlassen pruefen: Haltezeit + weiche Blende verhindern sofortiges Hart-Umschalten
	await process_frame
	await process_frame
	_pruef("Nach Weggehen (3,8) direkt: Trennwaende 0 & 43 bleiben waehrend Haltezeit/Blende noch unten", w0 != null and not w0.visible and w43 != null and not w43.visible)
	await _warte_blende(rl, 1.5)
	_pruef("Nach Weggehen (3,8) abgeklungen: Trennwaende 0 & 43 wieder hoch", w0 != null and w0.visible and w43 != null and w43.visible)

	# 4b. Weicher Uebergang beim Wieder-Absenken (0 < wand_weg < 1 sichtbar, _tief darunter aktiv)
	var i43 := -1
	for i in rl.waende.size():
		if rl.waende[i][0] == w43: i43 = i
	spiel.held.setze(Vector2i(7, 15), "LEFT")
	kam.springe()
	var sah_mitte := false
	for _f in 40:
		await process_frame
		if i43 >= 0 and rl._wand_blend[i43] > 0.05 and rl._wand_blend[i43] < 0.95:
			sah_mitte = w43.visible and (rl.waende[i43][1] as Node3D).visible
			break
	_pruef("Weiches Blenden zwischen 0 und 1 aktiv (hoch & tief zugleich)", sah_mitte, "blend=%.2f" % (rl._wand_blend[i43] if i43 >= 0 else -1.0))
	await _warte_blende(rl, 1.5)

	# 4c. Wandlicht bleibt AN, auch wenn die zugehoerige Wand weicht (Kamera gedreht + angezuendete Wandfackel)
	var gang_fackeln := Wandfackeln.an(g.karte).filter(func(fd: Dictionary) -> bool: return String(fd["id"]) == "gang")
	var erwartete_lampen := lampen_start
	if not gang_fackeln.is_empty():
		var gf: Dictionary = gang_fackeln[0]
		if Wandfackeln.halter(g, gf) != null and not Wandfackeln.brennt(g.karte, gf):
			Wandfackeln.entfache(g, gf, false)
			erwartete_lampen += 1
	var an_wand_lichter: Array = []
	for wn: String in rl.an_wand.keys():
		for t in rl.an_wand[wn]:
			if t is Light3D:
				an_wand_lichter.append([wn, t as Light3D])
	_pruef("Wandlichter in an_wand vorhanden", an_wand_lichter.size() >= 2, "%d" % an_wand_lichter.size())
	var aus_bei_weg := []
	var gewichen := 0
	for dreh in [45.0, 225.0]:
		kam.gieren_ziel = dreh
		kam.gieren = dreh
		kam.springe()
		await _warte_blende(rl, 1.5)
		for paar: Array in an_wand_lichter:
			var wn: String = paar[0]
			var li: Light3D = paar[1]
			var wnode := g.find_child(wn, true, false) as Node3D
			if wnode != null and not wnode.visible:
				gewichen += 1
				if not li.visible:
					aus_bei_weg.append(wn)
	_pruef("Mindestens eine Wand mit Licht beim Drehen gewichen", gewichen > 0, "%d" % gewichen)
	_pruef("Alle Wandlichter bleiben AN, wenn ihre Wand weicht", aus_bei_weg.is_empty(), str(aus_bei_weg))
	kam.gieren_ziel = Kamera.NORD
	kam.gieren = Kamera.NORD
	kam.springe()

	# 4d. Chef 30.12., 23:21 (Testbuild 336): dicht vor einer Wand (Held.RAND) bleibt sie stehen, von jeder Kachel und in jeder Drehung
	var gestellt := 0
	var falsch_weg: Array[String] = []
	for dreh in range(0, 360, 15):   # mit zwei Fingern steht die Kamera in jedem Winkel (Bild des Chefs: etwa 52 Grad)
		kam.gieren_ziel = float(dreh)
		kam.gieren = float(dreh)
		kam.springe()
		var blick := -kam.global_basis.z
		blick.y = 0.0
		blick = blick.normalized()
		for y in g.karte.hoehe:
			for x in g.karte.breite:
				var kt := Vector2i(x, y)
				if not g.karte.begehbar(kt): continue
				for i in rl.waende.size():
					var n := rl.waende[i][3] as Vector3
					if n.dot(blick) >= 0.3 or rl._wand_netze[i] == null: continue
					if not String(g.karte.kacheln.get(g.karte.zeichen(kt - Vector2i(roundi(n.x), roundi(n.z))), {}).get("name", "")) in Nebel.HOEHLENFELS: continue
					var box: AABB = rl._wand_netze[i][0]
					var am_rand: Vector3 = g.karte.kachel_pos(kt) - n * (Karte.TS * 0.5 - Held.RAND)
					# gehoert diese Wand zu dieser Kachel? Ihr Fels liegt unmittelbar hinter ihm
					var hinter: Vector3 = am_rand - n * Karte.TS * 0.75 + Vector3.UP * 0.5
					if not box.has_point(hinter): continue
					spiel.held.global_position = g.karte.kachel_pos(kt)
					rl._letzte_held_pos = Vector3.INF
					rl._verdeckt.fill(false)
					rl._aktualisiere_verdeckt(kam, blick)
					if rl._verdeckt[i]: continue   # verdeckt hier schon von der Kachelmitte aus begehbaren Boden
					for laengs: float in [-0.4, -0.2, 0.0, 0.2, 0.4]:   # die Buckel wechseln je Handbreit
						spiel.held.global_position = am_rand + n.cross(Vector3.UP) * laengs * (Karte.TS - 0.01)
						if g.karte.pos_kachel(spiel.held.global_position) != kt: continue
						rl._letzte_held_pos = Vector3.INF
						rl._verdeckt.fill(false)
						rl._aktualisiere_verdeckt(kam, blick)
						gestellt += 1
						if rl._verdeckt[i]: falsch_weg.append("%s %s %+.1f %d Grad" % [rl.waende[i][0].name, kt, laengs, int(dreh)])
	_pruef("Dicht vor der Wand bleibt sie stehen", gestellt > 0 and falsch_weg.is_empty(), "%d gestellt, %d weg, zuerst %s" % [gestellt, falsch_weg.size(), falsch_weg.slice(0, 6)])
	kam.gieren_ziel = Kamera.NORD
	kam.gieren = Kamera.NORD
	kam.springe()

	# 5. Zahl der Lampen und Schattenwerfer unveraendert
	var lampen_ende: int = rl.find_children("*", "Light3D", true, false).size()
	var schatten_ende: int = g.find_children("*_Schatten", "MeshInstance3D", true, false).size()
	_pruef("Zahl der Lampen unveraendert", lampen_ende == erwartete_lampen, "%d -> %d" % [erwartete_lampen, lampen_ende])
	_pruef("Schattenwerfer unveraendert", schatten_ende == schatten_start, "%d -> %d" % [schatten_start, schatten_ende])

	print("K1_112 %s, %d Fehler" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(1 if fehler else 0)

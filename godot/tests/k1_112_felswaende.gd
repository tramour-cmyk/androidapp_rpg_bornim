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


func _alles() -> void:
	if not FileAccess.file_exists("res://daten/cave-info.json") or not FileAccess.file_exists("res://daten/cave.bin"):
		print("K1_112 ohne Daten (cave.bin/cave-info.json fehlt), 0 Fehler")
		quit(0)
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
		for _f in 4:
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

	# 4. Weggehen vom Teich stellt die Trennwand wieder auf hoch
	spiel.held.setze(Vector2i(7, 15), "LEFT")
	kam.springe()
	for _f in 4:
		await process_frame
	var w0 := g.find_child("Gruppe_Wand_N_hoch_0", true, false) as Node3D
	var w43 := g.find_child("Gruppe_Wand_W_hoch_43", true, false) as Node3D
	_pruef("Teich (7,15): Trennwaende 0 & 43 abgesenkt", w0 != null and not w0.visible and w43 != null and not w43.visible)
	spiel.held.setze(Vector2i(3, 8), "UP")
	kam.springe()
	for _f in 4:
		await process_frame
	_pruef("Nach Weggehen (3,8): Trennwaende 0 & 43 wieder hoch", w0 != null and w0.visible and w43 != null and w43.visible)

	# 5. Zahl der Lampen und Schattenwerfer unveraendert
	var lampen_ende: int = rl.find_children("*", "Light3D", true, false).size()
	var schatten_ende: int = g.find_children("*_Schatten", "MeshInstance3D", true, false).size()
	_pruef("Zahl der Lampen unveraendert", lampen_ende == lampen_start, "%d -> %d" % [lampen_start, lampen_ende])
	_pruef("Schattenwerfer unveraendert", schatten_ende == schatten_start, "%d -> %d" % [schatten_start, schatten_ende])

	print("K1_112 %s, %d Fehler" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(1 if fehler else 0)

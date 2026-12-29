extends SceneTree
# Wandfackeln der Höhle (Chef 28.12., Daumen 454514324): zwei dunkle Fackeln, Gang und Teich, keine bei Krogg. Von der Kachel davor zeigt
# der Aktionsknopf LIGHT, von anderswo nicht; Anzünden braucht keinen Gegenstand, sie brennt weiter, steht im Spielstand und brennt
# nach Laden und Wiederkommen; ein alter Spielstand ohne Merker hat sie dunkel. Mit gebauten Karten auch Halter, Licht und Flamme.
# Aufruf: im Ordner godot mit -s res://tests/wandfackeln.gd; maßgeblich ist die Zeile WANDFACKELN.

var fehler := 0
var spiel

func pruefe(was: String, ist, soll) -> void:
	var ok: bool = ist == soll
	print(("gut   " if ok else "FEHLER ") + was + ("" if ok else ": %s statt %s" % [ist, soll]))
	if not ok: fehler += 1

func _initialize() -> void:
	_lauf.call_deferred()

func _hin(t: Vector2i, blick: String) -> void:
	spiel.betrete("cave", t, blick)
	for i in 3: await process_frame
	if spiel.herde != null:   # kein Tier neben dem Helden
		spiel.herde.aus = true
		for s in spiel.herde.liste: s.queue_free()
		spiel.herde.liste.clear()

func _lichter() -> int:
	return spiel.gebiet.raumlicht.feuer.size() if spiel.gebiet.raumlicht else 0

func _lauf() -> void:
	var stand := Spielstand.datei(Spielstand.platz)     # was vorher in diesem Platz lag, liegt danach wieder dort
	var lag := FileAccess.get_file_as_bytes(stand) if FileAccess.file_exists(stand) else PackedByteArray()
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	var z: Zustand = spiel.zustand
	z.setze("cave_seen")
	await _hin(Vector2i(10, 14), "LEFT")
	var alle := Wandfackeln.an(spiel.karte)
	pruefe("zwei Fackeln: Gang und Teich", alle.map(func(f): return f["id"]), ["gang", "teich"])
	var gebaut: bool = spiel.gebiet.raumlicht != null
	var fest := _lichter()     # Fackeln in Graks Halle, immer an
	for f: Dictionary in alle:
		var wand := Wandfackeln.kachel(f["wand"]); var vor := Wandfackeln.kachel(f["vor"])
		pruefe("%s: Wand gesperrt, davor begehbar" % f["id"], [spiel.karte.begehbar(wand), spiel.karte.begehbar(vor)], [false, true])
		pruefe("%s: weit weg von Krogg" % f["id"], vor.distance_to(Vector2i(16, 9)) > 6.0, true)
		if gebaut:
			var h := Wandfackeln.halter(spiel.gebiet, f)
			pruefe("%s: Halter hängt am Fels" % f["id"], h != null and h.position.distance_to(spiel.karte.kachel_pos(vor)) < 2.2, true)
			var eisen := {}     # Halter und Bänder abgedunkelt, Holz und Tuch nicht
			for m: MeshInstance3D in h.find_children("*", "MeshInstance3D", true, false):
				for i: int in m.mesh.get_surface_count(): eisen[m.mesh.surface_get_material(i).resource_name == "eisen"] = (m.get_surface_override_material(i) as ShaderMaterial).get_shader_parameter("toenung")
			pruefe("%s: nur das Eisen dunkel" % f["id"], eisen, {true: Vector3.ONE * float(Wandfackeln.daten()["eisen"]), false: null})
		for d: Vector2i in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0)]:     # auch von der anderen Seite der Wand nicht
			var t := wand + d
			if spiel.karte.begehbar(t): pruefe("%s: Knopf von %s" % [f["id"], t], Wandfackeln.dunkel(spiel.karte, wand, t).is_empty(), t != vor)
	for f: Dictionary in alle:
		var vor := Wandfackeln.kachel(f["vor"])
		var blick := "LEFT" if f["id"] == "gang" else "UP"
		await _hin(vor, blick)
		pruefe("%s: Knopf zeigt Anzünden" % f["id"], spiel.angebot(vor)[0], "LIGHT")
		var stumm = load("res://klang/klang.gd").feuer_weit(spiel.karte, vor, ["TORCH"], 4.0, true, Wandfackeln.brennende(spiel.karte))
		var gepaeck := z.taschen.duplicate(true)
		var vorher := _lichter()
		spiel._aktion()
		if spiel.held.sammelt(): pruefe("%s: erst mit der Hand an der Fackel" % f["id"], Wandfackeln.brennt(spiel.karte, f), false)
		for i in 100:
			if Wandfackeln.brennt(spiel.karte, f): break
			await create_timer(0.05).timeout
		pruefe("%s: brennt" % f["id"], Wandfackeln.brennt(spiel.karte, f), true)
		pruefe("%s: ohne Gegenstand" % f["id"], z.taschen, gepaeck)
		pruefe("%s: danach kein Anzünden mehr" % f["id"], spiel.angebot(vor)[0] == "LIGHT", false)
		pruefe("%s: knistert erst jetzt" % f["id"], [stumm, load("res://klang/klang.gd").feuer_weit(spiel.karte, vor, ["TORCH"], 4.0, true, Wandfackeln.brennende(spiel.karte))], [null, 1.0])
		pruefe("%s: lichtet das Dunkel" % f["id"], spiel.nebel.lichter.has(Wandfackeln.merker(f)), true)
		if gebaut: pruefe("%s: ein Licht mehr" % f["id"], _lichter(), vorher + 1)
	# der Renderer mobile rechnet je Netz nur 8 Punktlichter: feste höchstens 6, dazu Fackel und Leuchtfunke des Helden
	if gebaut:
		var zu_viel := []
		for m: MeshInstance3D in spiel.gebiet.find_children("*", "MeshInstance3D", true, false):
			if m.mesh == null or m.layers == Gebiet.BODEN_SCHICHT: continue     # die Platte ringsum ist schwarz, ohne Licht
			var k: AABB = m.global_transform * m.get_aabb()
			var n: int = spiel.gebiet.raumlicht.find_children("*", "OmniLight3D", true, false).filter(func(l): return (l.light_cull_mask & m.layers) != 0 and Wandfackeln._erreicht(l, k)).size()
			if n > 6: zu_viel.append([m.name, n])
		pruefe("beide brennen: je Netz höchstens 6 feste Lichter", zu_viel, [])
	# Laden: das Anzünden selbst hat gespeichert
	pruefe("gleicher Platz", Spielstand.datei(Spielstand.platz), stand)
	var neu := Zustand.aus_daten(Spielstand.lade(Spielstand.platz).get("zustand", {}))
	pruefe("im Spielstand", alle.all(func(f): return neu.has(Wandfackeln.merker(f))), true)
	spiel.zustand.flaggen = neu.flaggen
	await _hin(Vector2i(10, 16), "UP")
	pruefe("nach Laden und Wiederkommen brennen beide", [Wandfackeln.brennende(spiel.karte).size(), _lichter() if gebaut else fest + 2], [2, fest + 2])
	for f: Dictionary in alle: spiel.zustand.flaggen.erase(Wandfackeln.merker(f))
	await _hin(Vector2i(10, 16), "UP")
	pruefe("alter Spielstand: dunkel", [Wandfackeln.brennende(spiel.karte).size(), _lichter()], [0, fest])
	# mit dem Rücken zur Fackel: erst ganz umdrehen, dann zünden (Bello 28.12., 23:27: er stand seitlich zur Fackel)
	for f: Dictionary in alle:
		var weg := "RIGHT" if f["id"] == "gang" else "DOWN"
		await _hin(Wandfackeln.kachel(f["vor"]), weg)
		var hin: Vector3 = Vector3(Wandfackeln.kachel(f["wand"]).x - Wandfackeln.kachel(f["vor"]).x, 0, Wandfackeln.kachel(f["wand"]).y - Wandfackeln.kachel(f["vor"]).y)
		spiel.held.drehe_zu(atan2(hin.x, hin.z))     # wie spiel.gd _aktion, dort zählt aber, was vor ihm liegt
		spiel.zuende_an(f)
		for i in 200:
			if Wandfackeln.brennt(spiel.karte, f): break
			await create_timer(0.05).timeout
		pruefe("%s: aus der Gegenrichtung gezündet, Blick zur Fackel" % f["id"], [Wandfackeln.brennt(spiel.karte, f), absf(angle_difference(spiel.held.rotation.y, atan2(hin.x, hin.z))) < deg_to_rad(20.0)], [true, true])
		spiel.zustand.flaggen.erase(Wandfackeln.merker(f))
	# Essen, Trinken, Braten und Anzünden beenden einander: eine Haltung, Waffe wieder in der Hand (Bello 29.12., 00:00)
	var fg: Dictionary = alle[0]
	for erst: String in ["essen", "trinken"]:
		await _hin(Wandfackeln.kachel(fg["vor"]), "RIGHT")
		var h: Held = spiel.held
		if h.feuerhaende == null or h.anim == null: break
		if erst == "essen": h.iss()
		else: h.trinke("potion")
		await create_timer(0.6).timeout
		h.drehe_zu(-PI / 2)
		spiel.zuende_an(fg)
		pruefe("anzünden beendet %s" % erst, [h.essen_bis, h.trinken_bis, h.feuerhaende.abgelegt.size(), h.trage_weg], [-1.0, -1.0, 0, null])
		for i in 60:
			if h.feuerhaende.pose == "zuenden" or Wandfackeln.brennt(spiel.karte, fg): break
			await create_timer(0.05).timeout
		pruefe("nach %s: Hand geht zur Fackel" % erst, h.feuerhaende.pose, "zuenden")
		if erst == "essen": h.trinke("potion")     # und umgekehrt: mittendrin getrunken oder gehockt, die Fackel bleibt dunkel
		else: h.hocke(h.position + Vector3.LEFT, h.position + Vector3.LEFT)
		pruefe("Anzünden abgebrochen", [h.feuerhaende.pose, h.sammeln_bis], ["trinken_hand", -1.0] if erst == "essen" else ["braten", INF])
		if erst == "trinken": h.steh_auf(); h.nimm_auf()
		await create_timer(1.2).timeout
		pruefe("Fackel bleibt dunkel", Wandfackeln.brennt(spiel.karte, fg), false)
	# losgegangen, bevor die Hand da ist: bleibt dunkel
	await _hin(Vector2i(10, 13), "LEFT")
	spiel._aktion()
	if spiel.held.sammelt():
		spiel.held.sammeln_bis = -1.0
		await create_timer(1.0).timeout
		pruefe("losgegangen: bleibt dunkel", Wandfackeln.brennende(spiel.karte).size(), 0)
	# ein Kampf beginnt, bevor die Hand da ist (Fund Gemini 29.12.): Hand frei, die Fackel geht nicht im Kampf an. Zuletzt, der Kampf läuft noch
	await _hin(Wandfackeln.kachel(fg["vor"]), "LEFT")
	if spiel.held.feuerhaende and spiel.held.anim:
		spiel.zuende_an(fg)
		for i in 60:
			if spiel.held.feuerhaende.pose == "zuenden": break
			await create_timer(0.05).timeout
		pruefe("Kampfbeginn: Hand war an der Fackel", spiel.held.feuerhaende.pose, "zuenden")
		spiel._kampf_auf_karte("goblin", "", null)
		pruefe("Kampfbeginn: Hand frei", [spiel.im_kampf, spiel.held.feuerhaende.pose, spiel.held.sammeln_bis], [true, "", -1.0])
		await create_timer(1.5).timeout
		pruefe("Kampfbeginn: Fackel bleibt dunkel", Wandfackeln.brennt(spiel.karte, fg), false)
	if lag.is_empty(): DirAccess.remove_absolute(ProjectSettings.globalize_path(stand))
	else:
		var f := FileAccess.open(stand, FileAccess.WRITE)
		f.store_buffer(lag)
		f.close()
	print("WANDFACKELN %s%s, %d Fehler" % ["gut" if fehler == 0 else "FEHLER", "" if gebaut else " ohne Karten", fehler])
	quit(1 if fehler else 0)

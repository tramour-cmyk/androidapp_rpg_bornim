extends SceneTree
# 2124 (Fund Jana 30.11., 11:44: leute_gesichter.png auf dem Bauserver schwarz, nur die Namen): ohne Bild, weil am Rechner ohne Vulkan
# jedes Bild schwarz bleibt (2118). Stellt die Lage der Blaetter --leute und --gang nach: Held auf 25/9, eine Person auf 19/15, die Kamera
# dort. Seit dem Nebel im Dorf (505 Lauf 2, 6dc89c11ec) war die Person unsichtbar (nebel.zeigt) und die Nebelflaeche deckte 19/15.
# Prueft: nach blatt_ohne_nebel() ist die Person sichtbar und der Nebel aus; im Gesichterblatt (gesichter) bleibt nur die eine Person
# sichtbar, waehrend _process die Sicht je Bild neu setzt. Maßgeblich ist die Zeile SICHT2124.
# Run: godot --headless --path godot -s res://tests/sicht_2124.gd   (Exit 0 = gut)

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 12 * 60
	pruefe(spiel.nebel != null and spiel.nebel.an, "Dorf mit Nebel (505)")
	if spiel.has_method("blatt_ohne_nebel"): spiel.blatt_ohne_nebel()   # wie leute_blatt und gang_film
	spiel.held.setze(Vector2i(25, 9), "DOWN")
	var ids: Array = []
	for d in spiel.karte.daten.get("leute", []): ids.append(String(d["id"]))   # ohne Kaufdaten keine Figurdatei: Ersatzfigur
	for l in spiel.leute.get_children(): l.free()
	var alle: Array = []
	for i in mini(2, ids.size()):
		var l := Leute.new(spiel.karte, {"id": ids[i], "x": 19, "y": 15}, spiel.held)
		spiel.leute.add_child(l)
		l.set_process(false)
		alle.append(l)
	pruefe(alle.size() == 2, "zwei Personen auf 19/15 (%d)" % alle.size())
	if alle.size() < 2:
		print("SICHT2124 %d Fehler" % fehler); quit(1); return
	spiel.kamera.ziel = alle[0]
	spiel.kamera.springe()
	for i in 10: await process_frame
	pruefe(alle[0].visible and alle[1].visible, "Personen auf 19/15 sichtbar, Held auf 25/9 (%s, %s)" % [alle[0].visible, alle[1].visible])
	var ohne = spiel.nebel.mat.get_shader_parameter("ohne") if spiel.nebel.mat else 0.0
	pruefe(float(ohne) == 1.0, "Nebelflaeche aus (ohne %s)" % ohne)
	# Gesichterblatt: je Kachel nur die eine Person (gesichter: visible und da), auch nach einigen Bildern _process
	for x in alle: x.visible = x == alle[1]; x.da = x == alle[1]
	for i in 5: await process_frame
	pruefe(not alle[0].visible and alle[1].visible, "Gesichterblatt: nur die gewaehlte Person sichtbar (%s, %s)" % [alle[0].visible, alle[1].visible])
	# 2124 Lauf 2 (Pruefer 30.11., 16:20: Aldric nur Haar, Morwen nur Kapuze): gesichter() neigt die Kamera auf -12 Grad, knapp ueber
	# der Grenze 0,2 rad von kamera.am_rand (505c); der Kartenrand verkleinerte den Ausschnitt bis auf 0,3 x 0,55 m und schob den Blickpunkt.
	# Prueft die Kamera des Blatts (gesichter() selbst wartet auf frame_post_draw, das headless nie kommt): Ausschnitt GESICHT_BREITE, nie verkleinert
	var vorher = null
	if spiel.has_method("gesicht_kamera"): vorher = spiel.gesicht_kamera(1.0)
	else: spiel.kamera.neigung = -12.0; spiel.kamera.zoom = spiel.GESICHT_BREITE   # Stand vor der Behebung
	var mk := Node3D.new()
	spiel.leute.add_child(mk)
	mk.position = alle[1].position + Vector3.UP * 1.6
	spiel.kamera.ziel = mk
	spiel.kamera.springe()
	for i in 3: await process_frame
	spiel.kamera.springe()
	var gr: float = spiel.kamera.size
	pruefe(absf(gr - spiel.GESICHT_BREITE) < 0.01 and not spiel.kamera.rand_klein, "Gesichterblatt: Ausschnitt %.2f m (ist %.3f m, verkleinert %s)" % [spiel.GESICHT_BREITE, gr, spiel.kamera.rand_klein])
	if vorher != null: spiel.gesicht_kamera_zurueck(vorher)
	print("SICHT2124 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

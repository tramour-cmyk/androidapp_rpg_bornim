extends SceneTree
# Plan 2.1 (Stufe 2, „Tippen trifft, was gezeichnet ist“; Auftrag Offenbach 23.12., Wort des Chefs über Sokrates: „Ja, Offenbach darf
# die Welt-Tests bauen.“): ohne Bild, im ganzen Spiel (spiel.tscn). In jedem Ort mit Leuten, die etwas sagen (spiel.gd spricht_was),
# echte Tipps wie am Handy (ScreenTouch über root.push_input, Steuerung -> spiel.gd _tippen) auf das gezeichnete Bild jeder Person:
# Mitte, Kopf und Füße ihres Umrisses im Bild (umriss), mit Skelett je auf den nächsten Knochen gesetzt (stelle). Der Held steht dafür ein paar
# Kacheln entfernt (die Kamera steht danach still, ein offener Text ist weitergeschaltet), damit der Tipp sie anwählt (ziel_person)
# und nicht gleich anspricht. Geprüft wird, wer etwas zu sagen hat (Geschichte.gespraech) und zur Stunde da ist (vormittags). Dazu je Person ein Tipp deutlich neben ihren
# Umriss (weiter als spiel.gd TIPP_DP vom Rand): der darf sie nicht treffen.
# Rot: ein Tipp auf das gezeichnete Bild wählt nicht diese Person; ein Tipp neben ihr wählt sie; keine Person in einem Ort mit Leuten.
# Braucht godot/daten wie im Bau (Orte und Leute); ohne gebaute Leute „ohne Bau-Daten“ und Ende 0.
# Aufruf im Ordner godot: --headless -s res://tests/welt_tippen_21.gd; maßgeblich die Zeile WELTTIPPEN21.
# GEGENPROBE=1 erwartet umgekehrt den Treffer neben dem Umriss (muss rot werden).
const ABSTAND := [3, 4, 2, 5]   # Kacheln vom Helden zur Person, der Reihe nach versucht (weiter als spiel.gd REICHWEITE)
const RAND := 1.5               # neben dem Umriss: so viele TIPP_DP vom Rand entfernt
const KAMERA_BILDER := 240     # so lange höchstens warten, bis die Kamera nach dem Versetzen des Helden steht
const STELLEN := {"Mitte": 0.5, "Kopf": 0.1, "Füße": 0.92}   # Höhe im Umriss, von oben

var fehler := 0
var gegenprobe := false

func _initialize() -> void: _lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	if gegenprobe: ok = not ok
	if not ok: fehler += 1; print("FEHLER ", was)

func _warte(n: int) -> void:
	for i in n: await process_frame

func _netze(n: Node, aus: Array) -> void:
	if n is VisualInstance3D and n is GeometryInstance3D and (n as Node3D).is_visible_in_tree(): aus.append(n)
	for c in n.get_children(): _netze(c, aus)

# Umriss der Person im Bild: Rechteck um das, was jetzt gezeichnet ist. Mit Skelett die Knochen in der jetzigen Haltung, denn der
# Hüllquader eines Netzes mit Skelett ist der in Ruhe (Bauserver 24.12., Lauf 51572624873: Krogg, Leib in T-Haltung 3,65 m breit, der
# Tipp auf die Füße lag unter ihnen); ohne Skelett die Ecken der Hüllquader ihrer Netze, flache nicht (Bodenschatten, Grimmzahn 3,5 m
# lang: der Tipp auf die Füße lag im Gras vor ihm). Leeres Rect ohne beides
func umriss(l: Node3D, cam: Camera3D) -> Rect2:
	var punkte := knochen(l)
	if punkte.is_empty():
		var netze := []
		_netze(l, netze)
		for v in netze:
			var bb: AABB = (v as VisualInstance3D).get_aabb()
			if is_zero_approx(bb.size.y): continue
			for i in 8: punkte.append((v as Node3D).global_transform * bb.get_endpoint(i))
	var r := Rect2()
	var leer := true
	for p in punkte:
		if cam.is_position_behind(p): continue
		var s := cam.unproject_position(p)
		if leer: r = Rect2(s, Vector2.ZERO); leer = false
		else: r = r.expand(s)
	return r

# Knochen der Person in der jetzigen Haltung (Welt); leer ohne sichtbares Skelett
func knochen(l: Node3D) -> Array:
	var punkte := []
	for s in l.find_children("*", "Skeleton3D", true, false):
		var sk := s as Skeleton3D
		if not sk.is_visible_in_tree(): continue
		for b in sk.get_bone_count(): punkte.append(sk.global_transform * sk.get_bone_global_pose(b).origin)
	return punkte

# Tipp-Stelle auf dem gezeichneten Leib: mit Skelett der Knochen, der der Stelle im Umriss im Bild am nächsten liegt (Bauserver 24.12.:
# Grimmzahn ist lang, über der Mitte seines Umrisses ist oben Luft, Kopf und Schwanz liegen an den Rändern); ohne Skelett die Stelle selbst
func stelle(l: Node3D, cam: Camera3D, ziel: Vector2) -> Vector2:
	var best := ziel
	var best_d := INF
	for p in knochen(l):
		if cam.is_position_behind(p): continue
		var s := cam.unproject_position(p)
		if s.distance_to(ziel) < best_d: best_d = s.distance_to(ziel); best = s
	return best

func tipp(p: Vector2) -> void:
	for an in [true, false]:
		var e := InputEventScreenTouch.new()
		e.index = 0
		e.position = p
		e.pressed = an
		root.push_input(e, true)
		await _warte(2)

# eine begehbare Kachel ABSTAND weit von der Person, frei von anderen Leuten, von der aus sie im Bild ist
func stelle_held(spiel, l: Node3D) -> bool:
	var k: Karte = spiel.karte
	var t: Vector2i = l.kachel
	for a in ABSTAND:
		for d in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]:
			var h: Vector2i = t + d * a
			if not k.begehbar(h): continue
			if spiel.leute_liste().any(func(x): return x != l and x.kachel == h): continue
			spiel.held.setze(h, "UP")
			var cam: Camera3D = root.get_viewport().get_camera_3d()
			var war := Transform3D()
			for i in KAMERA_BILDER:   # die Kamera folgt dem Helden: warten, bis sie steht
				await process_frame
				if i > 2 and cam.global_transform.is_equal_approx(war): break
				war = cam.global_transform
			if not l.visible: continue   # Nebel: noch nicht gesehen
			var u := umriss(l, cam)
			if u.size.y > 0 and root.get_viewport().get_visible_rect().encloses(u): return true
	return false

# offener Text (Begrüßung beim Betreten) fängt jeden Tipp ab: weiterschalten wie der Spieler, bis er zu ist
func schliesse_text(spiel) -> void:
	for i in KAMERA_BILDER:
		if not spiel.ui.spricht(): return
		spiel.ui.weiter()
		await _warte(3)
	pruefe(not spiel.ui.spricht(), "Text lässt sich nicht schließen")

func _lauf() -> void:
	gegenprobe = OS.get_environment("GEGENPROBE") == "1"
	var alle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))
	if DirAccess.get_files_at("res://daten/leute").size() == 0 or not FileAccess.file_exists("res://daten/" + Gebiet.datei("village") + "-info.json"):
		print("WELTTIPPEN21 ohne Bau-Daten (gebaute Orte oder Leute fehlen), 0")
		quit(0); return
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	await _warte(10)
	Leute.uhr = func(): return 10 * 60   # vormittags: alle draußen (wie schieben_399)
	var rand_px: float = spiel.TIPP_DP * AktionsKnopf.DP * RAND
	var getippt := 0
	for kid in alle["karten"]:
		if alle["karten"][kid].get("leute", []).is_empty(): continue
		var ein: Array = []
		for k2 in alle["karten"]:
			for a in alle["karten"][k2].get("ausgaenge", []):
				if a["ziel"]["karte"] == kid and ein.is_empty(): ein = [Vector2i(int(a["ziel"]["x"]), int(a["ziel"]["y"])), String(a["ziel"].get("blick", "DOWN"))]
		if ein.is_empty(): pruefe(false, "%s: kein Eingang" % kid); continue
		spiel.betrete(kid, ein[0], ein[1])
		await _warte(30)
		await schliesse_text(spiel)
		var leute: Array = spiel.leute.get_children().filter(func(l): return l is Leute and l.da and not l.drinnen \
				and not Geschichte.gespraech(String(l.daten.get("id", "")), spiel.zustand).is_empty())
		print("ORT %s: %d Leute, die etwas sagen (%s)" % [kid, leute.size(), leute.map(func(l): return l.daten.get("id"))])
		for l in leute:
			if not await stelle_held(spiel, l):
				print("NICHT %s/%s: keine freie Kachel, von der sie ganz und sichtbar im Bild ist" % [kid, l.daten.get("id")])
				continue
			for x in spiel.leute_liste(): x.set_process(false)   # stehen still, solange getippt wird
			var cam: Camera3D = root.get_viewport().get_camera_3d()
			for s in ["Mitte", "Kopf", "Füße", "neben"]:
				await schliesse_text(spiel)
				var u := umriss(l, cam)   # je Tipp neu: die Kamera steht, aber sicher ist sicher
				var ziel := Vector2(u.get_center().x, u.position.y + u.size.y * STELLEN.get(s, 0.5))
				if s == "neben":
					ziel.x = u.end.x + rand_px
					if ziel.x > root.get_viewport().get_visible_rect().end.x: ziel.x = u.position.x - rand_px
				else: ziel = stelle(l, cam, ziel)
				spiel.ziel_person = null
				spiel.held.weg.clear()
				var vorher: Vector2i = spiel.held.kachel
				await tipp(ziel)
				var wer = spiel.ziel_person
				var hat: bool = wer == l
				print("TIPP %s/%s %s bei %s (Umriss %s): %s" % [kid, l.daten.get("id"), s, ziel.round(), u, wer.daten.get("id") if wer else "niemand"])
				if s == "neben": pruefe(not hat, "%s/%s: Tipp neben ihren Umriss wählt sie" % [kid, l.daten.get("id")])
				# Meldung mit Umriss, Tipp und Knoten im Bild: die Prüfzeile im Bau zeigt nur FEHLER-Zeilen (Bauserver 23.12.: Grimmzahn, Krogg, Grak)
				else: pruefe(hat, "%s/%s: Tipp auf %s trifft nicht sie, sondern %s (Tipp %s, Umriss %s, Knoten im Bild %s, Fangweite %.0f px)" \
						% [kid, l.daten.get("id"), s, wer.daten.get("id") if wer else "niemanden", ziel.round(), u, cam.unproject_position(l.position).round(), spiel.TIPP_DP * AktionsKnopf.DP])
				getippt += 1
				spiel.ziel_person = null
				spiel.held.setze(vorher, "UP")
				await _warte(2)
			for x in spiel.leute_liste(): x.set_process(true)
	if getippt == 0: fehler += 1; print("FEHLER niemand angetippt")
	print("WELTTIPPEN21 %d Fehler bei %d Tipps%s" % [fehler, getippt, " (Gegenprobe)" if gegenprobe else ""])
	quit(1 if fehler else 0)

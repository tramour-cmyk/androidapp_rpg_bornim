extends SceneTree
# Plan 2.1 (Stufe 2, „kein Schweben nach Start und Kartenwechsel“; Auftrag Offenbach 23.12., Wort des Chefs über Sokrates: „Ja,
# Offenbach darf die Welt-Tests bauen.“): ohne Bild, im ganzen Spiel (spiel.tscn). Nach dem Start und nach dem Betreten jedes Orts
# an jedem Eingang (Ziele aller Ausgänge aus karten.json, wie spiel.gd betrete beim Kartenwechsel) gemessen:
#   - Boden unter dem Helden: höchste Fläche des gebauten Orts (Netze von gebiet.gd) an seiner Stelle, die tiefer liegt als
#     karten.json fuss_hoehe[0] (darüber zählt etwas als Hindernis, nicht als Boden; fuesse.py);
#   - Knoten des Helden (held.position.y) gegen diesen Boden;
#   - tiefster Fußpunkt der Figur (Gelenke ball_l/ball_r, sonst foot_l/foot_r) gegen den Boden, sofort und nach STEHEN Bildern;
#   - dazu je Ort der Boden unter der Mitte jeder begehbaren Kachel (der Held steht immer auf Höhe 0, karte.gd kachel_pos).
# Rot: kein Boden unter dem Helden oder einer begehbaren Kachel; Boden mehr als LUFT unter oder über Höhe 0; Fußpunkt mehr als
# LUFT über dem Boden (schwebt) oder darunter (steckt); Held nach dem Eintritt nicht auf der Zielkachel oder auf gesperrter Kachel.
# Flache Dinge unter fuss_hoehe[0] auf begehbaren Kacheln (Herdplatte, Steine) werden nur gezählt (Zeilen HOCH), nicht rot.
# Grenzen: geprüft sind Knoten und Gelenke gegen die Netze des Orts. Ob die gezeichneten Sohlen aufliegen, zeigt erst der Bau mit
# Kaufmodellen auf dem Bauserver (Figur aus held.bin oder Kaufkörper, je nach Daten). Braucht godot/daten wie im Bau (Orte, Leute,
# Held); ohne gebaute Orte „ohne Bau-Daten“ und Ende 0. Aufruf im Ordner godot: --headless -s res://tests/welt_boden_21.gd
# Reliefboden (Bello 24.12. nach Bauserver 51572624873, cave 10/18; Relief bestellt vom Chef 08.12., 4.3): steht der Fuß auf dem Boden
# einer Höhle (Netze RELIEF_NETZ, wie gebiet.gd), darf er so tief stecken, wie das Relief bestellt ist (hoehle.json boden: relief_cm plus
# steine_cm) plus die Ruhelage des Gelenks; Dinge, Herd, Dorfnetze und alle Orte ohne Relief behalten LUFT.
# Auskunft, nicht sperrend: der Held auf jeder begehbaren Kachel jedes Orts (Zeilen „WELTBODEN21 AUSKUNFT“, Summe „WELTBODEN21 Auskunft“).
# Maßgeblich ist die Zeile WELTBODEN21 … Fehler. GEGENPROBE=1 rechnet den Boden um GEGENPROBE_HUB tiefer (der Held schwebt dann überall: muss rot werden).
const LUFT := 0.03     # m, Testwert (Bericht Offenbach 23.12.): gemessen 0,000 (Knoten) und höchstens 0,011 (Fußgelenk) über dem Boden;
                       # 0,03 ist die Höhe des Gelenks ball in der Ruhelage über der Sohle, mehr als das darüber oder darunter ist rot
const STEHEN := 30     # Bilder nach dem Eintritt, bis die Bewegung „Stehen“ sicher läuft
const GEGENPROBE_HUB := 0.1
const RELIEF_NETZ := "Grund_"   # Boden der Höhle (hoehle.py, gebiet.gd fels „grund“)
const RELIEF_DATEN := "res://../tools/blender348/v3/hoehle.json"

var fehler := 0
var tris := PackedVector3Array()      # Dreiecke des Orts, je drei Punkte, Weltlage
var raster := {}                      # Kachel -> Array der Dreiecksnummern, deren Umriss die Kachel berührt
var herkunft := []                    # je Dreieck sein Netz (für die Meldung)
var treffer: Node = null
var grenze_oben := 0.0
var hub := 0.0
var relief := 0.0                     # m: bestelltes Relief des Bodens im jetzigen Ort (0 ohne Relief)
var sperrend := true                  # falsch: Auskunft über alle Kacheln, zählt nicht als Fehler
var auskunft := 0
var alle_netze := false               # Auskunft: auch Netze, die der Nebel noch verbirgt
var raster_netze := []                # Netze, aus denen das Raster gebaut ist

func _initialize() -> void: _lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	if ok: return
	if sperrend: fehler += 1; print("FEHLER ", was)
	else: auskunft += 1; print("WELTBODEN21 AUSKUNFT ", was)

func _netze(n: Node, aus: Array) -> void:
	if n is MeshInstance3D and (n as MeshInstance3D).mesh != null and (alle_netze or (n as MeshInstance3D).is_visible_in_tree()): aus.append(n)
	for c in n.get_children(): _netze(c, aus)

func baue_raster(g: Node) -> void:
	tris = PackedVector3Array()
	raster = {}
	herkunft = []
	var netze := []
	_netze(g, netze)
	raster_netze = netze
	for mi in netze:
		var f: PackedVector3Array = (mi as MeshInstance3D).mesh.get_faces()
		var x: Transform3D = (mi as MeshInstance3D).global_transform
		for i in range(0, f.size(), 3):
			var a := x * f[i]; var b := x * f[i + 1]; var c := x * f[i + 2]
			if minf(a.y, minf(b.y, c.y)) >= grenze_oben: continue   # ganz über Fußhöhe: Hindernis oder Dach, nie Boden
			var nr := tris.size() / 3
			tris.append(a); tris.append(b); tris.append(c)
			herkunft.append(mi)
			var k0 := Vector2i(floori(minf(a.x, minf(b.x, c.x)) / Karte.TS), floori(minf(a.z, minf(b.z, c.z)) / Karte.TS))
			var k1 := Vector2i(floori(maxf(a.x, maxf(b.x, c.x)) / Karte.TS), floori(maxf(a.z, maxf(b.z, c.z)) / Karte.TS))
			for kx in range(k0.x, k1.x + 1):
				for kz in range(k0.y, k1.y + 1):
					var key := Vector2i(kx, kz)
					if not raster.has(key): raster[key] = []
					raster[key].append(nr)

# Raster neu, wenn der Ort Netze nachgeladen oder freigegeben hat (Wald, Dorf: Stücke um den Helden)
func raster_frisch(g: Node) -> void:
	var netze := []
	_netze(g, netze)
	if netze != raster_netze or raster_netze.any(func(m): return not is_instance_valid(m)): baue_raster(g)

# höchste Fläche unter grenze_oben an (x, z); null ohne Fläche
func boden(p: Vector3) -> Variant:
	var key := Vector2i(floori(p.x / Karte.TS), floori(p.z / Karte.TS))
	var best = null
	for nr in raster.get(key, []):
		var a := tris[nr * 3]; var b := tris[nr * 3 + 1]; var c := tris[nr * 3 + 2]
		var q = Geometry3D.ray_intersects_triangle(Vector3(p.x, grenze_oben, p.z), Vector3.DOWN, a, b, c)
		if q != null and (best == null or q.y > best): best = q.y; treffer = herkunft[nr]
	return null if best == null else float(best) + hub

# tiefstes Fußgelenk der Figur [Höhe, Lage, Höhe desselben Gelenks in der Ruhelage über dem Knoten des Helden, Name]: das Gelenk liegt über
# der Sohle, darum zählt der Abstand zum Boden gegen seine Höhe in der Ruhelage (Figur ungedreht auf dem Knoten)
func fusspunkt(h: Node3D) -> Variant:
	var sk := _skelett(h)
	if sk == null: return null
	for paar in [["ball_l", "ball_r"], ["foot_l", "foot_r"]]:
		var tief = null
		var lage := Vector3.ZERO
		var ruh := INF
		var name := ""
		for bn in paar:
			var i := sk.find_bone(bn)
			if i < 0: continue
			var p := (sk.global_transform * sk.get_bone_global_pose(i)).origin
			if tief == null or p.y < tief: tief = p.y; lage = p; name = bn
			ruh = minf(ruh, (sk.global_transform * sk.get_bone_global_rest(i)).origin.y - h.global_position.y)
		if tief != null: return [tief, lage, ruh, name]
	return null

# laufende Bewegung der Figur (AnimationPlayer), für die Meldung
func _bewegung(n: Node) -> String:
	if n is AnimationPlayer: return String((n as AnimationPlayer).current_animation)
	for c in n.get_children():
		var a := _bewegung(c)
		if a != "": return a
	return ""

func _skelett(n: Node) -> Skeleton3D:
	if n is Skeleton3D: return n
	for c in n.get_children():
		var s := _skelett(c)
		if s: return s
	return null

func miss(spiel, wo: String, ziel: Vector2i) -> void:
	var h: Node3D = spiel.held
	var k: Karte = spiel.karte
	pruefe(h.kachel == ziel, "%s: Held auf %s statt %s" % [wo, h.kachel, ziel])
	pruefe(k.begehbar(h.kachel), "%s: Held auf gesperrter Kachel %s" % [wo, h.kachel])
	var b = boden(h.position)
	var netz_held: String = treffer.name if b != null else ""
	if b == null: pruefe(false, "%s: kein Boden unter dem Helden (%s)" % [wo, h.position]); return
	var d: float = h.position.y - b
	print("BODEN %s: Knoten %.3f, Boden %.3f, Abstand %+.3f m" % [wo, h.position.y, b, d])
	pruefe(absf(d) <= LUFT, "%s: Held %+.3f m über dem Boden (Knoten %.3f, Boden %.3f aus %s)" % [wo, d, h.position.y, b, netz_held])
	var fp = fusspunkt(h)
	if fp == null: print("BODEN %s: Figur ohne Fußgelenke, nur der Knoten gemessen" % wo); return
	var bf = boden(fp[1])
	var netz_fuss: String = treffer.name if bf != null else netz_held
	if bf == null: bf = b
	var df: float = fp[0] - bf - fp[2]
	var tief: float = maxf(LUFT, relief + fp[2]) if netz_fuss.begins_with(RELIEF_NETZ) else LUFT   # Reliefboden: bestelltes Relief plus Ruhelage
	print("FUSS %s: tiefstes Fußgelenk %.3f, Boden %.3f, Gelenk in Ruhelage %.3f, Abweichung %+.3f m" % [wo, fp[0], bf, fp[2], df])
	# Meldung mit allen Werten: die Prüfzeile im Bau zeigt nur FEHLER-Zeilen (Bauserver 23.12., cave 10/18 ohne Ursache im Protokoll)
	pruefe(df <= LUFT and df >= -tief, "%s: Fuß %+.3f m über dem Boden (schwebt oder steckt; Gelenk %s %.3f bei %s, Ruhelage %.3f, Boden unter dem Fuß %.3f aus %s, unter dem Knoten %.3f aus %s, Bewegung %s)" \
			% [wo, df, fp[3], fp[0], Vector2(fp[1].x, fp[1].z), fp[2], bf, netz_fuss, b, netz_held, _bewegung(h)])

# Boden unter der Mitte jeder begehbaren Kachel: tiefer als LUFT unter Höhe 0 schwebt der Held dort (rot); höher als LUFT steht dort ein
# flaches Ding unter fuss_hoehe[0] (Herdplatte, Stein, Wurzel), das nach fuesse.py nicht sperrt: nur gezählt (HOCH), nicht rot
func pruefe_kacheln(k: Karte) -> void:
	var weg := 0
	var hoch := 0
	var tiefst := 0.0
	var hoechst := 0.0
	for z in k.hoehe:
		for x in k.breite:
			var t := Vector2i(x, z)
			if not k.begehbar(t): continue
			var b = boden(k.kachel_pos(t))
			if b == null:
				weg += 1
				print("FEHLER %s: kein Boden unter begehbarer Kachel %s" % [k.id, t])
				continue
			tiefst = minf(tiefst, b); hoechst = maxf(hoechst, b)
			if b < -LUFT:
				fehler += 1
				print("FEHLER %s: Boden der begehbaren Kachel %s %.3f m unter dem Helden (schwebt)" % [k.id, t, -b])
			elif b > LUFT:
				hoch += 1
				print("HOCH %s: Kachel %s, flaches Ding %+.3f m (%s)" % [k.id, t, b, treffer.name])
	fehler += weg
	print("KACHELN %s: Boden zwischen %+.3f und %+.3f m, ohne Boden %d, flache Dinge %d" % [k.id, tiefst, hoechst, weg, hoch])

func _lauf() -> void:
	if not FileAccess.file_exists("res://daten/" + Gebiet.datei("village") + "-info.json"):
		print("WELTBODEN21 ohne Bau-Daten (gebaute Orte fehlen), 0")
		quit(0); return
	var alle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))
	grenze_oben = float(alle["fuss_hoehe"][0])
	if OS.get_environment("GEGENPROBE") == "1": hub = -GEGENPROBE_HUB
	var rd = JSON.parse_string(FileAccess.get_file_as_string(RELIEF_DATEN)) if FileAccess.file_exists(RELIEF_DATEN) else null
	var relief_hoehle: float = (float(rd["boden"]["relief_cm"]) + float(rd["boden"]["steine_cm"])) / 100.0 if rd is Dictionary else 0.0
	print("RELIEF Höhle %.3f m (%s)" % [relief_hoehle, RELIEF_DATEN])
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in STEHEN: await process_frame
	relief = relief_hoehle if spiel.gebiet.info.get("hoehle", false) else 0.0
	baue_raster(spiel.gebiet)
	miss(spiel, "Start %s" % spiel.karte.id, spiel.held.kachel)
	# Eingänge: Ziel jedes Ausgangs jeder Karte (je Ort und Kachel einmal)
	var eingaenge := {}
	for kid in alle["karten"]:
		for a in alle["karten"][kid].get("ausgaenge", []):
			var z: Dictionary = a["ziel"]
			var key := "%s:%d:%d" % [z["karte"], int(z["x"]), int(z["y"])]
			if not eingaenge.has(key): eingaenge[key] = [String(z["karte"]), Vector2i(int(z["x"]), int(z["y"])), String(z.get("blick", "DOWN"))]
	var orte := {}
	for e in eingaenge.values():
		pruefe(alle["karten"].has(e[0]), "Ausgang führt in unbekannten Ort %s" % e[0])
		if not alle["karten"].has(e[0]): continue
		spiel.betrete(e[0], e[1], e[2])
		await process_frame
		relief = relief_hoehle if spiel.gebiet.info.get("hoehle", false) else 0.0
		if not orte.has(e[0]):
			baue_raster(spiel.gebiet)
			pruefe_kacheln(spiel.karte)
			orte[e[0]] = true
		else:
			baue_raster(spiel.gebiet)
		miss(spiel, "%s %s sofort" % [e[0], e[1]], e[1])
		for i in STEHEN: await process_frame
		miss(spiel, "%s %s nach %d Bildern" % [e[0], e[1], STEHEN], e[1])
	for kid in alle["karten"]:
		pruefe(orte.has(kid), "Ort %s hat keinen Eingang, nicht gemessen" % kid)
	# Auskunft (Bello 24.12.): der Held auf jeder begehbaren Kachel jedes Orts, nicht sperrend
	sperrend = false
	alle_netze = true
	var kacheln := 0
	for kid in orte:
		var e0: Array = eingaenge.values().filter(func(e): return e[0] == kid)[0]
		spiel.betrete(kid, e0[1], e0[2])
		for i in STEHEN: await process_frame
		relief = relief_hoehle if spiel.gebiet.info.get("hoehle", false) else 0.0
		baue_raster(spiel.gebiet)
		var k: Karte = spiel.karte
		for z in k.hoehe:
			for x in k.breite:
				var t := Vector2i(x, z)
				if not k.begehbar(t) or spiel.leute_liste().any(func(l): return l.kachel == t): continue
				spiel.held.setze(t, "DOWN")
				for i in 4: await process_frame
				raster_frisch(spiel.gebiet)
				miss(spiel, "%s %s" % [kid, t], t)
				kacheln += 1
	sperrend = true
	print("WELTBODEN21 Auskunft: %d Funde auf %d begehbaren Kacheln (nicht sperrend)" % [auskunft, kacheln])
	print("WELTBODEN21 %d Fehler in %d Orten, %d Eingängen" % [fehler, orte.size(), eingaenge.size()])
	quit(1 if fehler else 0)

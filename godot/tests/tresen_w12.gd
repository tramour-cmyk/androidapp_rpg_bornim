extends SceneTree
# W12 Schenken-Sync, Rowena (Bello 24.12.: „Hände, die 30 cm vor der Platte in der Luft wischen und ruhen, sind ein Fehler“): ohne
# Bild. Rowena steht auf ihrer Kachel an den Tresen gerückt (leute.json „steht“, leute.gd platz) und wischt ihn (daten/ruhe.json
# folgen.Wischen, Arme feuerhaende.gd „wischen“). Gemessen: Standplatz aus den Daten, Kachel bleibt, der Lappen liegt über die
# ganze Wischbewegung auf der Platte, im Wischbereich steht nichts (Chef 25.12. zu Testbuild 333: „wischt sie halt durch dort
# stehende Kerzen durch“), sie wischt nur am Tresen, der Klang steht in der Tafel. Nur mit gebauten Leuten (Bauserver).
# Aufruf: im Ordner godot mit -s res://tests/tresen_w12.gd -> „TRESENW12 n Fehler“
const HELD := Vector2i(6, 6)             # weiter weg als Leute.SCHAUT_KACHELN
# Maße der Theke aus tools/blender348/v3/raum.py theke (m): Platte oben, ihre Kanten aus der Kachelmitte (Wirtin, Gastraum)
const PLATTE_OBEN := 1.05
const PLATTE_KANTE := [-0.30, 0.36]
const AUF := 0.04                        # m: so hoch über der Platte darf die Mitte des Lappens liegen
const WISCH_S := 3.0                     # so lange wird die Bewegung verfolgt
const UEBER := 0.01                      # m: was höher über der Platte liegt, steht auf ihr (Kerze, Krug), nicht die Platte selbst

var fehler := 0
var spiel

func _initialize() -> void:
	_lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	print(("gut " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _ende() -> void:
	print("TRESENW12 %d Fehler" % fehler)
	quit(1 if fehler else 0)

## Kleinkram des Raums (raum.py Netze Klein_…: Kerzen, Krüge) über der Platte im Feld [von, bis] (Welt, x und z): Zahl der Ecken
## und ihr Bereich als Text
func kleinkram_im_feld(n: Node, von: Vector2, bis: Vector2, fund: Array) -> void:
	if n is MeshInstance3D and String(n.name).begins_with("Klein_"):
		var mi := n as MeshInstance3D
		for s in mi.mesh.get_surface_count():
			for p: Vector3 in mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				var q := mi.global_transform * p
				if q.y > PLATTE_OBEN + UEBER and q.x > von.x and q.x < bis.x and q.z > von.y and q.z < bis.y: fund.append(q)
	for c in n.get_children(): kleinkram_im_feld(c, von, bis, fund)

func _lauf() -> void:
	if HeldFigur.person_modell("rowena") == "":
		print("ohne gebaute Leute: nur auf dem Bauserver")
		_ende(); return
	var vor_cm := float(HeldFigur.person_daten("rowena").get("steht", {}).get("vor_cm", 0))
	pruefe(vor_cm > 0.0, "leute.json: Rowena steht %d cm an den Tresen gerückt" % int(vor_cm))
	var f: Dictionary = Leute.ruhe_daten().get("folgen", {}).get("Wischen", {})
	pruefe(String(f.get("vor_kachel", "")) == "COUNTER", "ruhe.json: Wischen nur vor der Kachel „%s“" % f.get("vor_kachel", ""))
	var tafel: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/klang/umgebung.json")).get("bewegung", {}).get("TAVERN", {})
	pruefe(not tafel.get("Wischen", []).is_empty(), "Klang zum Wischen steht in umgebung.json: %s" % [tafel.get("Wischen", [])])
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("inn", HELD, "UP")
	for i in 30: await physics_frame
	var r: Leute = null
	for l in spiel.leute.get_children():
		if l is Leute and String(l.daten.get("id", "")) == "rowena": r = l
	pruefe(r != null and r.feuerhaende != null, "Rowena ist da")
	if r == null or r.feuerhaende == null: _ende(); return
	var heim := Vector2i(int(r.daten["x"]), int(r.daten["y"]))
	var mitte: Vector3 = spiel.karte.kachel_pos(heim)
	pruefe(absf((r.position.z - mitte.z) - vor_cm / 100.0) < 0.01 and absf(r.position.x - mitte.x) < 0.01,
		"sie steht %.2f m aus der Kachelmitte zum Tresen" % (r.position.z - mitte.z))
	pruefe(r.kachel == heim and spiel.karte.pos_kachel(r.position) == heim, "ihre Kachel bleibt %s" % heim)
	pruefe(r.platz(heim + Vector2i(1, 0)) == spiel.karte.kachel_pos(heim + Vector2i(1, 0)), "auf einer anderen Kachel steht sie in der Mitte")
	pruefe(r.ruhe_hier(r.ruhe_liste).has("Wischen"), "am Tresen gehört Wischen zu ihrer Ruhe: %s" % [r.ruhe_hier(r.ruhe_liste)])
	# sie wischt: der Lappen liegt auf der Platte, die ganze Bewegung lang
	r.pause = "Wischen"; r.ruhe_bis = WISCH_S + 5.0; r.ruhe_folge = []
	for i in 90: await physics_frame
	var lp: MeshInstance3D = r.feuerhaende.lappen
	pruefe(lp != null and lp.visible and r.feuerhaende.pose == "wischen", "sie wischt: Arme „%s“, Lappen zu sehen" % r.feuerhaende.pose)
	if lp == null: _ende(); return
	var tresen: Vector3 = spiel.karte.kachel_pos(heim + Vector2i(0, 1))
	var z0 := INF; var z1 := -INF; var y0 := INF; var y1 := -INF; var x0 := INF; var x1 := -INF
	for i in int(WISCH_S * 60.0):
		await physics_frame
		var p := lp.global_position
		z0 = minf(z0, p.z); z1 = maxf(z1, p.z); y0 = minf(y0, p.y); y1 = maxf(y1, p.y); x0 = minf(x0, p.x); x1 = maxf(x1, p.x)
	pruefe(z0 > tresen.z + float(PLATTE_KANTE[0]) and z1 < tresen.z + float(PLATTE_KANTE[1]),
		"der Lappen bleibt über der Platte: %.2f bis %.2f m hinter ihrer Kante" % [z0 - tresen.z - float(PLATTE_KANTE[0]), z1 - tresen.z - float(PLATTE_KANTE[0])])
	pruefe(y0 >= PLATTE_OBEN and y1 <= PLATTE_OBEN + AUF, "der Lappen liegt auf der Platte: %.3f bis %.3f m (Platte %.2f m)" % [y0, y1, PLATTE_OBEN])
	pruefe(x1 - x0 > 0.15, "er wird hin und her geführt: %.2f m" % (x1 - x0))
	# im Feld, das der Lappen überstreicht (seine Mitte von bis, dazu seine halbe Größe), steht nichts auf der Platte
	var halb: Vector3 = (lp.mesh as BoxMesh).size * 0.5
	var fund: Array = []
	kleinkram_im_feld(spiel.gebiet, Vector2(x0 - halb.x, z0 - halb.z), Vector2(x1 + halb.x, z1 + halb.z), fund)
	var wo := ""
	if not fund.is_empty():
		var lo: Vector3 = fund[0]; var hi: Vector3 = fund[0]
		for q: Vector3 in fund: lo = lo.min(q); hi = hi.max(q)
		wo = ", %d Ecken von Kleinkram darin, x %.2f bis %.2f, z %.2f bis %.2f, bis %.2f m hoch" % [fund.size(), lo.x, hi.x, lo.z, hi.z, hi.y]
	pruefe(fund.is_empty(), "im Wischbereich (x %.2f bis %.2f, z %.2f bis %.2f) steht nichts auf der Platte%s" % [x0 - halb.x, x1 + halb.x, z0 - halb.z, z1 + halb.z, wo])
	# woanders wischt sie nicht
	r.kachel = heim + Vector2i(3, 0)
	pruefe(not r.ruhe_hier(r.ruhe_liste).has("Wischen"), "auf einer anderen Kachel gehört Wischen nicht zu ihrer Ruhe: %s" % [r.ruhe_hier(r.ruhe_liste)])
	r.kachel = heim
	_ende()

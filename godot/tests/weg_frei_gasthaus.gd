extends SceneTree
# 28.12. (Fund Bello: ein neuer Spieler kam vom Startplatz der Schenke per Tippen nicht an Borin vorbei zur Tür): ohne Bild.
# Teil 1 (ohne Modelle, Kerntest): in jedem Ort führt der Weg des Helden (Held.geh_zu, Schritt für Schritt) über die Kachel jedes
# Sitzenden (leute.json „sitzt“, er weicht nicht) und an ihr vorbei, mit Spielraum SPIEL_M zu seinem Sperrmaß; um eine Wache, die nicht
# zur Seite tritt („runde“), auf jedem Punkt ihrer Runde herum; dazu von jedem Startplatz
# (Rast.START, Wiederkehrort im Tempel, Ankunft durch jede Tür, Laden auf der Kachel des Sitzenden) bis vor jede Tür des Raums.
# Teil 2 (nur mit gebauten Leuten): im Spiel mit echtem Finger (ScreenTouch und ScreenDrag über root.push_input): in der Schenke
# vom Startplatz per Tipp auf Boden, Tür und Knopf ins Dorf, ebenso nach der Rast im Zimmer und nach dem Laden auf Borins Kachel; der Ring nach links führt an
# Borin vorbei.
# Aufruf im Ordner godot: --headless --path . --fixed-fps 30 -s res://tests/weg_frei_gasthaus.gd; maßgeblich die Zeile WEGFREI.
const SPIEL_M := 0.05                    # m: so viel Platz bleibt auf dem Weg mindestens zum Sperrmaß eines Sitzenden
const SITZ_RUECKT_M := 0.27              # m: so weit vor der Sitzmitte steht der Knoten eines Sitzenden (leute.gd setze_sitzen: Becken über dem Hocker); am Modell gemessen, Teil 2 prüft es
const RUECKT_GENAU := 0.02
const DT := 1.0 / 30.0
const HOECHSTENS := 1800                 # Bilder je Weg
const LEUTE_QUELLE := "res://../tools/blender348/v3/leute.json"
const RAEUME: Array[String] = ["inn", "elder", "shop", "temple"]

var fehler := 0
var gut := 0
var wachen := 0
var spiel: Variant

func _initialize() -> void: _lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	if ok: gut += 1
	else: fehler += 1; print("FEHLER ", was)

func _warte(n: int) -> void:
	for i in n: await process_frame

func xy(o: Dictionary) -> Vector2i: return Vector2i(int(o["x"]), int(o["y"]))

func richtung(n: Dictionary) -> Vector3:
	var b := float({"UP": PI, "DOWN": 0.0, "LEFT": -PI / 2, "RIGHT": PI / 2}.get(String(n.get("blick", "DOWN")), 0.0))
	return Vector3(sin(b), 0, cos(b))

# der Leib eines Sitzenden wie leute.gd setze_sitzen, ohne Figur
func sitzende(k: Karte) -> Array[Leute]:
	var aus: Array[Leute] = []
	for n: Dictionary in k.daten.get("leute", []):
		var st: Dictionary = HeldFigur.person_daten(String(n["id"])).get("sitzt", {})
		if st.is_empty(): continue
		var l := Leute.new(k, n, null)
		l.sitzt = st
		l.kachel = xy(n)
		l.leib = float(st.get("leib_cm", Leute.LEIB * 100.0)) / 100.0
		l.position = k.kachel_pos(xy(n)) + richtung(n) * (float(st.get("zum_tisch_cm", 0)) / 100.0 + SITZ_RUECKT_M)
		aus.append(l)
	return aus

# geht von a nach b; [Kachel am Ende, kleinster Abstand über das Sperrmaß hinaus]
func gang(k: Karte, sitz: Array[Leute], a: Vector2i, b: Vector2i) -> Array:
	var h := Held.new(k)
	h.leute = sitz
	h.setze(a)
	var luft := INF
	h.geh_zu(k.kachel_pos(b))
	for i in HOECHSTENS:
		h._process(DT)
		for l in sitz: luft = minf(luft, Vector2(l.position.x - h.position.x, l.position.z - h.position.z).length() - l.leib)
		if h.weg.is_empty(): break
	var ende := k.pos_kachel(h.position)
	h.free()
	return [ende, luft]

func ohne_modelle() -> void:
	var alle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))["karten"]
	var sitzer := 0
	for id: String in alle:
		var k := Karte.lade(id)
		var sitz := sitzende(k)
		sitzer += sitz.size()
		for l in sitz:
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					var a: Vector2i = l.kachel + Vector2i(dx, dy)
					for ey in [-1, 0, 1]:
						for ex in [-1, 0, 1]:
							var b: Vector2i = l.kachel + Vector2i(ex, ey)
							if a == b or k.weg_eck(a, b).is_empty(): continue
							var g := gang(k, sitz, a, b)
							pruefe(g[0] == b and g[1] >= SPIEL_M, "%s: Weg %s nach %s an %s vorbei endet auf %s, Platz %.2f m" % [id, a, b, l.daten["id"], g[0], g[1]])
		for n: Dictionary in k.daten.get("leute", []):
			for r: Array in n.get("runde", []): um_wache(k, n, Vector2i(int(r[0]), int(r[1])))
		if id in RAEUME:
			var plaetze: Array[Vector2i] = []
			if String(Rast.START["karte"]) == id: plaetze.append(xy(Rast.START))
			var wk := Zustand.new().wiederkehr
			if String(wk["karte"]) == id: plaetze.append(xy(wk))
			for a: Dictionary in alle["village"]["ausgaenge"]:
				if String(a["ziel"]["karte"]) == id: plaetze.append(xy(a["ziel"]))
			for l in sitz: plaetze.append(l.kachel)
			for p in plaetze:
				for t: Vector2i in k.ausgaenge:
					var g := gang(k, sitz, p, t + Vector2i(0, -1))
					pruefe(g[0] == t + Vector2i(0, -1), "%s: vom Startplatz %s zur Tür %s endet auf %s" % [id, p, t, g[0]])
		for l in sitz: l.free()
	pruefe(sitzer > 0, "niemand sitzt: nichts geprüft")
	pruefe(wachen > 0, "niemand auf Runde: nichts geprüft")

# die Wache steht auf p; der Held geht in jeder Richtung über p hinweg, wo es um p herum einen Weg gibt
func um_wache(k: Karte, n: Dictionary, p: Vector2i) -> void:
	var l := Leute.new(k, n, null)
	l.kachel = p
	l.position = k.kachel_pos(p)
	var fest: Array[Leute] = [l]
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
		if k.weg_eck(p - d, p + d).is_empty() or p in k.weg_eck_ohne(p - d, p + d, p): continue
		var g := gang(k, fest, p - d, p + d)
		wachen += 1
		pruefe(g[0] == p + d, "%s: Weg %s nach %s um %s auf %s herum endet auf %s" % [k.id, p - d, p + d, n["id"], p, g[0]])
	l.free()

func druck(p: Vector2, an: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.position = p; e.pressed = an; e.index = 0
	root.push_input(e, true)

func tipp(p: Vector2) -> void:
	druck(p, true); await _warte(2)
	druck(p, false); await _warte(1)

func texte_weg() -> void:
	for i in 40:
		if not spiel.ui.spricht(): return
		await tipp(Vector2(540, 2100)); await _warte(8)

func im_bild(t: Vector2i) -> Vector2:
	return root.get_viewport().get_camera_3d().unproject_position(spiel.karte.kachel_pos(t))

# tippt, bis die Tür im Bild ist, auf den Boden zur Tür hin, dann auf die Tür und nimmt sie mit dem Knopf
func per_tipp_hinaus(was: String) -> void:
	var tuer := Vector2i(4, 7)
	for i in 8:
		await _warte(20)
		var ziel := tuer
		if not Rect2(40, 300, 1000, 1500).has_point(im_bild(tuer)):
			for t: Vector2i in spiel.karte.weg_eck(spiel.held.kachel, tuer + Vector2i(0, -1)):
				if Rect2(40, 300, 1000, 1500).has_point(im_bild(t)) and spiel.person_bei(im_bild(t)) == null: ziel = t
		await tipp(im_bild(ziel))
		for j in 240:
			await process_frame
			if not spiel.held.geht(): break
		if spiel.held.kachel == tuer + Vector2i(0, -1): break
	pruefe(spiel.held.kachel == tuer + Vector2i(0, -1), "%s: per Tipp nicht vor der Tür, sondern auf %s" % [was, spiel.held.kachel])
	spiel._aktion()
	await _warte(60)
	pruefe(spiel.karte.id == "village", "%s: nicht im Dorf, sondern in %s" % [was, spiel.karte.id])

func ring(grad: float, bilder: int) -> void:
	var o := Vector2(540, 1700)
	druck(o, true); await _warte(1)
	for i in bilder:
		var e := InputEventScreenDrag.new()
		e.index = 0
		e.position = o + Vector2.RIGHT.rotated(deg_to_rad(grad)) * 170.0 * minf(1.0, (i + 1) / 5.0)
		root.push_input(e, true); await _warte(1)
	druck(o, false); await _warte(2)

func im_spiel() -> void:
	root.size = Vector2i(1080, 2340)
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel); await _warte(5)
	await spiel.starte({"platz": 4, "name": "Weg", "schnell": true, "brs": BrsHeld.neu("Mensch", "Wachsoldat").als_daten()})
	await _warte(60); await texte_weg()
	var start := xy(Rast.START)
	for soll in sitzende(spiel.karte):
		for l: Leute in spiel.leute.get_children():
			if l.name != soll.name: continue
			var ab := Vector2(l.position.x - soll.position.x, l.position.z - soll.position.z).length()
			pruefe(ab < RUECKT_GENAU and is_equal_approx(l.leib, soll.leib), "%s sitzt %.3f m neben der Annahme aus Teil 1, Sperrmaß %.2f statt %.2f" % [l.name, ab, l.leib, soll.leib])
		soll.free()
	await per_tipp_hinaus("Erwachen")
	# Rast im Zimmer: spiel.gd setzt den Helden auf den Ort aus Rast.ruhe
	spiel.betrete("inn", start, String(Rast.START["blick"])); await _warte(60); await texte_weg()
	await per_tipp_hinaus("nach der Rast")
	spiel.betrete("inn", Vector2i(7, 3), "DOWN"); await _warte(60); await texte_weg()
	await per_tipp_hinaus("Laden auf Borins Kachel")
	# der Ring: aus der Nische in die Richtung, in der der Weg liegt (links im Raum), ein Zug
	spiel.betrete("inn", Vector2i(8, 3), "LEFT"); await _warte(60); await texte_weg()
	var vorbei := []
	for grad in range(0, 360, 15):
		var r: Vector3 = spiel.kamera.richtung(Vector2.RIGHT.rotated(deg_to_rad(grad)))
		if r.dot(Vector3.LEFT) < cos(deg_to_rad(16.0)) or r.z > 0.01: continue   # schräg auf Borin zu bleibt er vor ihm stehen
		spiel.held.setze(Vector2i(8, 3), "LEFT"); await _warte(20)
		await ring(grad, 75)
		vorbei.append(grad)
		pruefe(spiel.held.kachel.x < 7, "Ring %d Grad nach links bleibt auf %s hängen" % [grad, spiel.held.kachel])
	pruefe(vorbei.size() >= 2, "Ring: nur %d Richtungen geprüft" % vorbei.size())

func _lauf() -> void:
	if HeldFigur.leute_liste.is_empty() and not FileAccess.file_exists(HeldFigur.LEUTE_LISTE):
		HeldFigur.leute_liste = JSON.parse_string(FileAccess.get_file_as_string(LEUTE_QUELLE))
	ohne_modelle()
	print("WEGFREI ohne Modelle %d gut, %d Fehler" % [gut, fehler])
	if HeldFigur.person_modell("borin") == "" or not FileAccess.file_exists("res://daten/inn.bin"): print("ohne gebaute Leute: Finger und Leute nur auf dem Bauserver")
	else: await im_spiel()
	print("WEGFREI %d gut, %d Fehler" % [gut, fehler])
	quit(1 if fehler else 0)

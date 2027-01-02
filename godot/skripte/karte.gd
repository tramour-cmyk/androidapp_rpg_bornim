class_name Karte
extends RefCounted
# 348.6: eine Karte aus dem Export von core (daten/karten.json, MapExport.kt): Kacheln, Begehbarkeit wie MapDef.walkable,
# Ausgaenge, Leute, Schilder; Kachel (spalte, zeile) liegt in Godot ab (spalte * ts, zeile * ts), Norden = -z.

const TS := 1.16                       # Meter je Kachel (Probe Build 11, Dorf alt/neu im Verhaeltnis zum Helden)

var id: String
var daten: Dictionary
static var tagesablauf := {}           # 390: Person -> [[ab, x, y, streifen, drinnen(, taetigkeit)], …] (VillageDay)
static var taetigkeiten := {}          # 4.3 Leute am Markt: Taetigkeit -> {blick, grund, schleifen, dazu} (karten.json)
static var staende := {}             # 4.3: Kachel -> Stand (obst, tuch, kraeuter) der zuletzt geladenen Karte, karten.json „staende“
static var namen := {}                 # Kennung -> Name {de, en} aller Karten, fuer das Schild am Aktionsknopf (actionPlace)
var kacheln: Dictionary                # Zeichen -> {name, begehbar}
var breite := 0
var hoehe := 0
var zeilen: PackedStringArray
var buesche := {}                      # Vector2i -> true: Baum als Busch, langsam begehbar (291)
var ausgaenge := {}                    # Vector2i -> Dictionary
var flaggen := {}                      # Spielstand, solange es keinen gibt (Schlagbaum, Tor)
var astar := AStarGrid2D.new()
var astar_eck := EckNetz.new()        # Paula 10.12.: der Held auch schraeg an freien Ecken vorbei (weg_eck)

# Paula 10.12.: Netz, das schraeg nur an einer freien Ecke vorbei darf (ecke_frei: Eckpunkt -> true; je Ecke gemessen, nicht je
# Kachel: das Fass am Obststand laesst die Ecke zur Laterne frei, die zum Stand nicht). Jede andere Schraege kostet so viel wie kein
# Weg ueber die Karte, und _weg verwirft einen Weg mit ihr
class EckNetz extends AStarGrid2D:
	var ecke_frei := {}
	var nie := 1.0
	func _compute_cost(von: Vector2i, nach: Vector2i) -> float:
		if von.x == nach.x or von.y == nach.y: return float(absi(nach.x - von.x) + absi(nach.y - von.y))
		return sqrt(2.0) if ecke_frei.has(Vector2i(maxi(von.x, nach.x), maxi(von.y, nach.y))) else nie

var gehen := 1.84                      # Kacheln je Sekunde auf Gras (FreeWalk.WALK)
var laufen := 3.68                     # FreeWalk.RUN
var busch_schritt := 1.5
var schlagbaum := {}                   # Anstossen am Schlagbaum (Game.barrier), {de, en}
# Paula 10.12. (Chef 18:03: an der Laterne am Markt „weder links … noch rechts an ihr vorbei“; 18:34: „dass halt eben ein kleiner
# Eimer nicht hier einen 3 Meter Radius sperrt“, grundsaetzlich): ein Kleinteil (kacheln „kleinteil“: Laterne, Fass, Eimer, Schild …)
# sperrt nur, was an ihm unter Kopfhoehe wirklich steht, gemessen am gebauten Ort (tools/blender348/v3/fuesse.py -> Karte „fuesse“:
# Kachel -> Bits je Zelle, fuss_raster mal fuss_raster), und den Leib darum („leib“). Sind die Ecken der Kachel frei, darf die
# Wegsuche des Helden (weg_eck) schraeg daran vorbei, nie hindurch. Leute und Tiere gehen weiter nach weg(): sie gehen im Bogen von
# Kachelmitte zu Kachelmitte und kaemen durch eine Ecke nicht (nacht_607: Liska, Gwenna blieben haengen). Ohne Messung sperrt die ganze Kachel wie bisher.
var fuesse_karte := {}                 # Vector2i -> PackedVector2Array: belegte Zellen (Karte „fuesse“, gemessen)
var zelle := TS                        # m: Seite einer Zelle der Fuesse (TS / fuss_raster)
var leib := 0.0                        # m: so weit bleibt die Koerpermitte vom Fuss eines Dings (karten.json „leib“)
var kopf := 0.0                        # m: Kopfhoehe eines Menschen (karten.json fuss_hoehe[1], fuesse.py KOPF); Tippen auf Leute (spiel.gd person_bei)

# flaggen: der Spielstand (Zustand.flaggen, geteilt), vor dem Wegnetz, damit offene Schlagbaeume und Tore darin begehbar sind
static func lade(karte_id: String, flaggen_: Dictionary = {}) -> Karte:
	var alle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))
	var k := Karte.new()
	k.id = karte_id
	k.flaggen = flaggen_
	k.kacheln = alle["kacheln"]
	k.gehen = float(alle["gehen"]); k.laufen = float(alle["laufen"]); k.busch_schritt = float(alle["busch_schritt"])
	k.schlagbaum = alle["schlagbaum"]
	k.kopf = float(alle["fuss_hoehe"][1])
	k.daten = alle["karten"][karte_id]
	for id in alle["karten"]: namen[id] = alle["karten"][id]["name"]
	tagesablauf = alle.get("tagesablauf", {})
	taetigkeiten = alle.get("taetigkeiten", {})
	staende = {}
	for art in k.daten.get("staende", {}):
		if art != "_":
			for p in k.daten["staende"][art]: staende[Vector2i(int(p[0]), int(p[1]))] = art
	k.breite = int(k.daten["breite"])
	k.hoehe = int(k.daten["hoehe"])
	k.zeilen = PackedStringArray(k.daten["zeilen"])
	for b in k.daten["buesche"]: k.buesche[Vector2i(int(b[0]), int(b[1]))] = true
	for a in k.daten["ausgaenge"]: k.ausgaenge[Vector2i(int(a["x"]), int(a["y"]))] = a
	k.leib = float(alle.get("leib", 0.0))
	var n := int(alle.get("fuss_raster", 1))
	k.zelle = TS / n
	for key in k.daten.get("fuesse", {}):
		if key == "_": continue
		var t := Vector2i(int(key.split(",")[0]), int(key.split(",")[1]))
		var bits := String(k.daten["fuesse"][key]).hex_decode()
		var zellen := PackedVector2Array()
		for i in n * n:
			if bits.size() > i / 8 and (bits[i / 8] >> (7 - i % 8)) & 1:
				zellen.append(Vector2((t.x + (i % n + 0.5) / n) * TS, (t.y + (i / n + 0.5) / n) * TS))
		k.fuesse_karte[t] = zellen
	k.baue_wege()
	return k

func name() -> String: return Sprache.t(daten["name"])

func zeichen(t: Vector2i) -> String:
	if t.x < 0 or t.y < 0 or t.x >= breite or t.y >= hoehe: return String(daten["rand"])
	return zeilen[t.y][t.x]

# wie MapDef.walkable ohne Leute: Kachel begehbar, Busch, offenes Tor oder offener Schlagbaum;
# ein Ausgang, der etwas braucht, sperrt wie in Game.move (ausser auf einer Tuer: dort klopft man mit dem Knopf)
func begehbar(t: Vector2i) -> bool:
	if t.x < 0 or t.y < 0 or t.x >= breite or t.y >= hoehe: return false
	if not sperrt(t).is_empty() or tuer(t): return false
	var c := zeichen(t)
	if bool(kacheln[c]["begehbar"]): return true
	if c == "T" and buesche.has(t): return true
	if c == "L" and flaggen.has("gate_open"): return true
	if c == "z" and flaggen.has("barrier_open"): return true
	return false

# wie lange ein Schritt auf t dauert, gemessen an Gras (Terrain.stepFactor): Weg schneller, hohes Gras, Busch langsamer
func schritt(t: Vector2i) -> float:
	if zeichen(t) == "T" and buesche.has(t): return busch_schritt
	return float(kacheln.get(zeichen(t), {}).get("schritt", 1.0))

# gemessene Fuesse der Dinge in Kachel t (Weltlage x, z der belegten Zellen), nur wo die Kachel nicht begehbar ist und gemessen wurde
func fuesse(t: Vector2i) -> PackedVector2Array:
	if not fuesse_karte.has(t) or begehbar(t): return PackedVector2Array()   # has zuerst: billig fern von Kleinteilen
	return fuesse_karte[t]

func gemessen(t: Vector2i) -> bool: return fuesse_karte.has(t) and not begehbar(t)

# K1-163: Ankunft auf [t]. Steht dort inzwischen ein Ding (alter Spielstand, neue Truhe), die naechste Kachel, von der er zu Fuss zu
# einem Ausgang kommt, zuerst davor (unten); nicht der Ausgang selbst, sonst ginge er von allein hinaus. Tueren bleiben, wie sie sind
func ankunft(t: Vector2i) -> Vector2i:
	if begehbar(t) or tuer(t): return t
	var best := t
	var nah := INF
	var offen: Array = ausgaenge.keys()
	var gesehen := {}
	for a: Vector2i in offen: gesehen[a] = true
	while not offen.is_empty():
		var von: Vector2i = offen.pop_back()
		for d: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var n := von + d
			if gesehen.has(n) or not begehbar(n): continue
			gesehen[n] = true
			offen.append(n)
			var weit := Vector2(n - t).length() - (0.5 if n == t + Vector2i.DOWN else 0.0)
			if weit < nah:
				nah = weit
				best = n
	return best

# naechste belegte Zelle der Kachel t, die naeher als der Leib an q liegt (Vector2.INF: keine)
func _stoesst(t: Vector2i, q: Vector2) -> Vector2:
	var best := Vector2.INF
	var nah := leib + zelle * 0.5
	for z in fuesse(t):
		var d := q.distance_to(z)
		if d < nah: nah = d; best = z
	return best

# Eckpunkt e (zwischen den Kacheln e-(1,1) … e) ist frei: jede der vier Kacheln begehbar oder gemessen, und kein Ding naeher als der Leib
func ecke_frei(e: Vector2i) -> bool:
	for d in [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 0)]:
		var t: Vector2i = e + d
		if not begehbar(t) and not gemessen(t): return false
		if _stoesst(t, Vector2(e.x * TS, e.y * TS)) != Vector2.INF: return false
	return true

# naechstes gemessenes Ding naeher als der Leib an q, in der Kachel von q und den acht darum (Vector2.INF: keins)
func _ding_nah(q: Vector2) -> Vector2:
	var t := Vector2i(floori(q.x / TS), floori(q.y / TS))
	var best := Vector2.INF
	for dy in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			var z := _stoesst(t + Vector2i(dx, dy), q)
			if z != Vector2.INF and (best == Vector2.INF or q.distance_to(z) < q.distance_to(best)): best = z
	return best

# darf die Mitte des Helden (oder einer Person) hier stehen? Begehbare oder gemessene Kachel, und kein gemessenes Ding naeher als der
# Leib (auch aus den Nachbarkacheln: ein Eimer am Rand der Nachbarkachel)
func frei_mitte(p: Vector3) -> bool:
	var t := pos_kachel(p)
	if not begehbar(t) and not gemessen(t): return false
	return _ding_nah(Vector2(p.x, p.z)) == Vector2.INF

# an einem Ding entlang gleiten: der Teil von step, der nicht auf das Ding zu fuehrt (p ist ihm zu nah), sonst ZERO
func um_fuss(p: Vector3, step: Vector3) -> Vector3:
	var t := pos_kachel(p)
	if not begehbar(t) and not gemessen(t): return Vector3.ZERO
	var z := _ding_nah(Vector2(p.x, p.z))
	if z == Vector2.INF: return Vector3.ZERO
	var n := Vector3(p.x - z.x, 0.0, p.z - z.y)
	if n.length() < 1e-4: return Vector3.ZERO
	n = n.normalized()
	if step.dot(n) >= 0.0: return Vector3.ZERO
	var quer := step - n * step.dot(n)
	quer.y = 0.0
	# nur, wer mehr quer als auf das Ding zu geht, gleitet; frontal bleibt er stehen wie an einer Wand (joystick_1285: sonst zitterte
	# er am Pfahl hin und her und fiel ins Gehen)
	return quer if quer.length() > absf(step.dot(n)) else Vector3.ZERO

func ausgang(t: Vector2i) -> Dictionary:
	return ausgaenge.get(t, {})

# Tuer mit Ausgang: in Godot Teil der Hauswand; man steht davor und nimmt sie mit dem Knopf (215); ebenso der Hoehlenmund im Wald
# (Game.door, 331, Chef 23.10.: „schaut eben aus, als ob er halb schon reingelaufen wäre“)
func tuer(t: Vector2i) -> bool:
	return zeichen(t) in ["D", "E"] and ausgaenge.has(t)

func sperrt(t: Vector2i) -> Dictionary:
	var a: Dictionary = ausgaenge.get(t, {})
	if a.is_empty() or zeichen(t) in ["D", "E"] or not a.has("braucht") or flaggen.has(a["braucht"]): return {}
	return a

func kachel_pos(t: Vector2i) -> Vector3:
	return Vector3((t.x + 0.5) * TS, 0.0, (t.y + 0.5) * TS)

func pos_kachel(p: Vector3) -> Vector2i:
	return Vector2i(floori(p.x / TS), floori(p.z / TS))

# Paula 10.12.: naechste begehbare Kachel um p (die eigene oder eine der acht darum), sonst `sonst`; fuer den Helden im Fuss einer Laterne
func begehbar_nah(p: Vector3, sonst: Vector2i) -> Vector2i:
	var t := pos_kachel(p)
	if begehbar(t): return t
	var best := sonst
	var bd := INF
	for dy in [-1, 0, 1]:
		for dx in [-1, 0, 1]:
			var n: Vector2i = t + Vector2i(dx, dy)
			var d := Vector2(p.x, p.z).distance_to(Vector2((n.x + 0.5) * TS, (n.y + 0.5) * TS))
			if begehbar(n) and d < bd: bd = d; best = n
	return best

func baue_wege() -> void:
	for g in [astar, astar_eck]:
		g.region = Rect2i(0, 0, breite, hoehe)
		g.cell_size = Vector2.ONE
		g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		g.update()
	astar_eck.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ALWAYS   # Schraegen entscheidet EckNetz._compute_cost
	astar_eck.update()
	# Paula 10.12.: Kacheln mit freien Ecken sind im Netz offen (schraeg vorbei), aber so teuer wie kein Weg ueber die Karte, und weg()
	# verwirft jeden Weg hindurch
	var nie := float(breite * hoehe)
	astar_eck.nie = nie
	astar_eck.ecke_frei.clear()
	for y in range(1, hoehe):
		for x in range(1, breite):
			if ecke_frei(Vector2i(x, y)): astar_eck.ecke_frei[Vector2i(x, y)] = true
	for y in hoehe:
		for x in breite:
			var t := Vector2i(x, y)
			var offen := begehbar(t)
			astar.set_point_solid(t, not offen)
			astar_eck.set_point_solid(t, not offen and not gemessen(t))
			if not offen and gemessen(t): astar_eck.set_point_weight_scale(t, nie)
			if buesche.has(t):
				astar.set_point_weight_scale(t, 3.0)
				astar_eck.set_point_weight_scale(t, 3.0)

# Weg von a nach b ueber Kachelmitten; leer, wenn b nicht erreichbar ist
func weg(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	return _weg(astar, a, b)

# Paula 10.12.: Weg des Helden, auch schraeg an freien Ecken vorbei (Laterne, Fass am Stand)
func weg_eck(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var r := _weg(astar_eck, a, b)
	return r if not r.is_empty() else weg(a, b)   # nimmt A* doch den teuren Weg hindurch: alte Regel

# 28.12.: weg_eck um die Kachel sperr herum (dort steht, wer nicht zur Seite tritt, etwa die Wache auf ihrer Runde); leer, wenn es
# so keinen Weg gibt
func weg_eck_ohne(a: Vector2i, b: Vector2i, sperr: Vector2i) -> Array[Vector2i]:
	if sperr == a or sperr == b or not begehbar(sperr): return weg_eck(a, b)
	for g: AStarGrid2D in [astar, astar_eck]: g.set_point_solid(sperr, true)
	var r := weg_eck(a, b)
	for g: AStarGrid2D in [astar, astar_eck]: g.set_point_solid(sperr, false)
	return r

func _weg(g: AStarGrid2D, a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	if not begehbar(a) or not begehbar(b): return r
	for p in g.get_id_path(a, b):
		if not begehbar(p): return [] as Array[Vector2i]   # nur an freien Ecken vorbei, nie hindurch
		if not r.is_empty() and p.x != r[-1].x and p.y != r[-1].y and g == astar_eck and not astar_eck.ecke_frei.has(Vector2i(maxi(p.x, r[-1].x), maxi(p.y, r[-1].y))):
			return [] as Array[Vector2i]
		r.append(p)
	return r

# 1674: Weg wie weg(), aber ohne die Kachel sperr (der Held steht dort); leer, wenn es so keinen gibt
func weg_ohne(a: Vector2i, b: Vector2i, sperr: Vector2i) -> Array[Vector2i]:
	if sperr == b or not astar.is_in_boundsv(sperr) or astar.is_point_solid(sperr): return weg(a, b)
	astar.set_point_solid(sperr, true)
	var r := weg(a, b)
	astar.set_point_solid(sperr, false)
	return r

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
var astar_held := AStarGrid2D.new()    # Paula 10.12.: fuer den Helden auch schraeg an freien Ecken vorbei (weg_held)
var gehen := 1.84                      # Kacheln je Sekunde auf Gras (FreeWalk.WALK)
var laufen := 3.68                     # FreeWalk.RUN
var busch_schritt := 1.5
var schlagbaum := {}                   # Anstossen am Schlagbaum (Game.barrier), {de, en}
# Paula 10.12. (Chef 18:03: an der Laterne am Markt „weder links … noch rechts an ihr vorbei“): ein Ding, das nur in der Mitte seiner
# Kachel steht (kacheln „fuss“: Laternenpfahl, Radius in m mit dem Leib des Helden), sperrt nur diesen Kreis; seine Ecken sind frei.
# Ebenso die Kacheln in „ecken_frei“ der Karte (Fass am Stand, zum Stand hin versetzt). Die Wegsuche darf schraeg an solchen Ecken
# vorbei (bisher nur zwischen zwei freien Kacheln), nie durch sie hindurch. Nur fuer den Helden (weg_held): Leute und Tiere gehen ihre
# Schritte im Bogen und blieben an der Ecke haengen (nacht_607: Liska kam vom Markt nicht heim)
var ecken_frei := {}                   # Vector2i -> true

# flaggen: der Spielstand (Zustand.flaggen, geteilt), vor dem Wegnetz, damit offene Schlagbaeume und Tore darin begehbar sind
static func lade(karte_id: String, flaggen_: Dictionary = {}) -> Karte:
	var alle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))
	var k := Karte.new()
	k.id = karte_id
	k.flaggen = flaggen_
	k.kacheln = alle["kacheln"]
	k.gehen = float(alle["gehen"]); k.laufen = float(alle["laufen"]); k.busch_schritt = float(alle["busch_schritt"])
	k.schlagbaum = alle["schlagbaum"]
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
	for e in k.daten.get("ecken_frei", {}).get("kacheln", []): k.ecken_frei[Vector2i(int(e[0]), int(e[1]))] = true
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

# Radius (m) des Fusses eines Dings, das nur die Mitte seiner Kachel sperrt; 0 = ganze Kachel oder begehbar
func fuss(t: Vector2i) -> float:
	if t.x < 0 or t.y < 0 or t.x >= breite or t.y >= hoehe or begehbar(t): return 0.0
	return float(kacheln.get(zeichen(t), {}).get("fuss", 0.0))

# die Ecken der Kachel sind frei: begehbar, ein Ding nur in der Mitte, oder in „ecken_frei“
func eckfrei(t: Vector2i) -> bool:
	return begehbar(t) or fuss(t) > 0.0 or ecken_frei.has(t)

# darf die Mitte des Helden hier stehen? Begehbare Kachel, oder ausserhalb des Fusses eines Dings in der Kachelmitte
func frei_mitte(p: Vector3) -> bool:
	var t := pos_kachel(p)
	if begehbar(t): return true
	var r := fuss(t)
	if r <= 0.0: return false
	var c := kachel_pos(t)
	return Vector2(p.x - c.x, p.z - c.z).length() >= r

# am Fuss eines Dings entlang gleiten: der Teil von step quer zur Richtung vom Ding zu p (p liegt im Fuss), sonst ZERO
func um_fuss(p: Vector3, step: Vector3) -> Vector3:
	var t := pos_kachel(p)
	var r := fuss(t)
	if r <= 0.0: return Vector3.ZERO
	var c := kachel_pos(t)
	var n := Vector3(p.x - c.x, 0.0, p.z - c.z)
	if n.length() >= r or n.length() < 1e-4: return Vector3.ZERO
	n = n.normalized()
	var quer := step - n * minf(0.0, step.dot(n))
	quer.y = 0.0
	return quer if quer.length() > 1e-4 else Vector3.ZERO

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

func baue_wege() -> void:
	for g in [astar, astar_held]:
		g.region = Rect2i(0, 0, breite, hoehe)
		g.cell_size = Vector2.ONE
		g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		g.update()
	# Paula 10.12.: Kacheln mit freien Ecken sind im Netz offen (schraeg vorbei), aber so teuer wie kein Weg ueber die Karte, und weg()
	# verwirft jeden Weg hindurch
	var nie := float(breite * hoehe)
	for y in hoehe:
		for x in breite:
			var t := Vector2i(x, y)
			var offen := begehbar(t)
			astar.set_point_solid(t, not offen)
			astar_held.set_point_solid(t, not offen and not eckfrei(t))
			if not offen and eckfrei(t): astar_held.set_point_weight_scale(t, nie)
			if buesche.has(t):
				astar.set_point_weight_scale(t, 3.0)
				astar_held.set_point_weight_scale(t, 3.0)

# Weg von a nach b ueber Kachelmitten; leer, wenn b nicht erreichbar ist
func weg(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	return _weg(astar, a, b)

# Paula 10.12.: Weg des Helden, auch schraeg an freien Ecken vorbei (Laterne, Fass am Stand)
func weg_held(a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	return _weg(astar_held, a, b)

func _weg(g: AStarGrid2D, a: Vector2i, b: Vector2i) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	if not begehbar(a) or not begehbar(b): return r
	for p in g.get_id_path(a, b):
		if not begehbar(p): return [] as Array[Vector2i]   # nur an freien Ecken vorbei, nie hindurch
		r.append(p)
	return r

# 1674: Weg wie weg(), aber ohne die Kachel sperr (der Held steht dort); leer, wenn es so keinen gibt
func weg_ohne(a: Vector2i, b: Vector2i, sperr: Vector2i) -> Array[Vector2i]:
	if sperr == b or not astar.is_in_boundsv(sperr) or astar.is_point_solid(sperr): return weg(a, b)
	astar.set_point_solid(sperr, true)
	var r := weg(a, b)
	astar.set_point_solid(sperr, false)
	return r

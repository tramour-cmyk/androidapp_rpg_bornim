# (10) Chef 20.12., 17:11 („Ja, beides“: Hiebe, die keinen Kumpel treffen; ein fester Test prüft jede Waffe gegen alle Figuren). Nur die
# Rechnung, ohne Kaufmodelle:
# 1. Die Ausrüstung je Nummer (werte.json arena.kit_je_nr) ist die, die das Bild verteilt (figur.gd GOBLIN_KITS, KOBOLD_KITS); jede hat
#    gemessene Hiebe, Arme und einen Schwung, der den Aufschlag enthält.
# 2. Ganze Kämpfe je Gruppe an den Kampforten des Spiels, allein und zu zweit: in jedem Hieb eines Gegners, den die Ebene dem Bild nennt („schwung“), bleibt die Waffe
#    im ganzen Schwung samt Vorstoß außerhalb jedes Kumpels. Hier eigens gerechnet (dicht zwischen den gemessenen Bildern), nicht mit
#    ebene.gd schwung_luecke.
# 3. Gegenprobe: ohne gemessenen Schwung (wie vor dem Umbau) findet dieselbe Prüfung Treffer am Kumpel.
# Waffen ohne gemessenen Schwung (Kaufmodelle fehlten bei der Messung) stehen als „offen“ da und gelten wie bisher.
# Aufruf im Ordner godot: godot --headless --path . -s res://tests/schwung_2012.gd   (Exit 0 = gut)
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Tabellen = preload("res://regeln/tabellen.gd")
const Arena = preload("res://regeln/arena.gd")
const Ebene = preload("res://regeln/ebene.gd")
const Figur = preload("res://kampf/figur.gd")

const GRUPPEN := ["GOBLINS", "KOBOLDS", "GRAK"]
const SAATEN := 5
const ZUEGE := 60
const RUNDEN_LEBEN := 400     # lange Kämpfe: alle halten viel aus
const DICHT := 4              # Zwischenbilder je Paar gemessener Bilder
const TIEF_M := 0.02          # Messgenauigkeit (gerundet auf 1 cm je Ende)

var fehler := 0
var geprueft := {}
var treffer := {}
var tiefst := INF
var mars: Variant = null
var alt_schwung := {}


func _initialize() -> void:
	_daten()
	for g: String in GRUPPEN:
		for zwei: bool in [false, true]:
			for s in SAATEN:
				_kampf(g, zwei, s)
	var namen := geprueft.keys()
	namen.sort()
	for n: String in namen:
		print("SCHWUNG2012 %s %s: %d Hiebe an einem Kumpel vorbei, %d hinein" % ["ok" if not treffer.has(n) else "FALSCH", n, geprueft[n], treffer.get(n, 0)])
	print("SCHWUNG2012 kleinste Lücke %.2f m" % tiefst)
	fehler += treffer.size()
	if geprueft.size() < 6:
		print("SCHWUNG2012 FALSCH nur %d Waffen geprüft" % geprueft.size())
		fehler += 1
	# Gegenprobe
	var W: Dictionary = Arena.w()
	alt_schwung = W["schwung_je_art"]
	W["schwung_je_art"] = {}
	treffer = {}
	for s in SAATEN:
		_kampf("GOBLINS", false, s)
	W["schwung_je_art"] = alt_schwung
	print("SCHWUNG2012 %s Gegenprobe ohne Schwung: %s" % ["ok" if not treffer.is_empty() else "FALSCH", treffer])
	fehler += 1 if treffer.is_empty() else 0
	print("SCHWUNG2012 %s" % ("gut" if fehler == 0 else "%d Fehler" % fehler))
	quit(1 if fehler > 0 else 0)


func _daten() -> void:
	var A: Dictionary = Arena.w()
	for p: Array in [["Goblin", Figur.GOBLIN_KITS], ["Kobold", Figur.KOBOLD_KITS]]:
		if A["kit_je_nr"].get(p[0], []) != p[1]:
			print("SCHWUNG2012 FALSCH Ausrüstung %s: Daten %s, Bild %s" % [p[0], A["kit_je_nr"].get(p[0]), p[1]])
			fehler += 1
		for nr in range(1, 8):     # je Nummer dieselbe Ausrüstung in Regeln und Bild
			var mo: Dictionary = {}
			for m: Dictionary in Tabellen.lade()["monsters"]:
				if Arena.modell(Mars.monster_fighter("x", Vector2i.ZERO, m, 1)) == p[0] and not m["id"] in ["goblin_archer", "goblin_shaman"]:
					mo = m
					break
			var fg: Variant = Figur.new()
			fg.fighter = Mars.monster_fighter("x%d" % nr, Vector2i.ZERO, mo, nr)
			if Arena.kit_key(fg.fighter) != "%s:%s" % [p[0], fg._gob_kit()]:
				print("SCHWUNG2012 FALSCH Ausrüstung Nr. %d: Regeln %s, Bild %s" % [nr, Arena.kit_key(fg.fighter), fg._gob_kit()])
				fehler += 1
			fg.free()
		for k: String in p[1]:
			var key := "%s:%s" % [p[0], k]
			var je: Dictionary = A["schwung_je_art"].get(key, {})
			if not je.has("Hieb") or (A["arme_je_art"].get(key, []) as Array).size() != 6:
				print("SCHWUNG2012 FALSCH %s: Hieb oder Arme fehlen" % key)
				fehler += 1
			for n: String in je:
				var h: Dictionary = je[n]
				if float(h["bahn"][0][0]) > 0.0 or float(h["bahn"].back()[0]) < float(h["t"]) or float(h["s"]) < float(h["bahn"].back()[0]):
					print("SCHWUNG2012 FALSCH %s %s: der Schwung enthält den Aufschlag nicht" % [key, n])
					fehler += 1
	for key: String in A["form_je_art"]:
		var an: Dictionary = (A["form_je_art"][key] as Dictionary).get("angriffe", {})
		if an.values().any(func(a: Dictionary) -> bool: return a.has("spitze") and not bool(a.get("biss", false))) \
				and not A["schwung_je_art"].keys().any(func(k: String) -> bool: return k == key or k.begins_with(key + ":")):
			print("SCHWUNG2012 offen %s: Schwung noch nicht gemessen" % key)


func _kampf(g: String, zwei: bool, saat: int) -> void:
	var tab: Dictionary = Tabellen.lade()
	var skills := {}
	for s: Dictionary in tab["skills"]:
		skills[s["id"]] = s
	var monsters := {}
	for m: Dictionary in tab["monsters"]:
		monsters[m["id"]] = m
	var helden := []
	for i in (2 if zwei else 1):
		var h: Dictionary = tab["probe"]["FIGHTER"]["hero"]
		var f: Variant = Mars.hero_fighter("hero" if i == 0 else "merc", "PARTY", Vector2i(Mars.FRONT, i), (h["hero"] as Dictionary).duplicate(true), RUNDEN_LEBEN, null, skills)
		f.auto = true
		helden.append(f)
	var foes: Array = Aufruf.gegner(g, monsters, Wuerfel.new(100 + saat))
	for f: Variant in foes:
		f.max_hp = RUNDEN_LEBEN
		f.hp = RUNDEN_LEBEN
	var react := func(_t: Variant, _i: Dictionary) -> String: return Mars.GOOD
	mars = Mars.new(helden, foes, tab, Wuerfel.new(200 + saat), Wuerfel.new(300 + saat), 0, false)
	mars.kerbe = true
	# jede Saat an einem anderen Kampfort mit Rand und Hindernissen wie im Spiel (ohne Ort plant die Ebene keine Umwege)
	var orte: Array = Ebene.orte().keys()
	orte.sort()
	mars.kampfort = orte[(saat + (SAATEN if zwei else 0)) % orte.size()]
	mars.listener = _meldung
	mars.start(react)
	var z := 0
	while mars.outcome == "ONGOING" and z < ZUEGE:
		z += 1
		mars.act(["KERBE", mars.gk.vorschlag(mars.current(), "S")], react)
	mars.listener = Callable()


func _meldung(e: Dictionary) -> void:
	if not e.has("schlag"):
		return
	var x: Variant = mars.find(e["actor"])
	if x == null or x.side != "FOES":
		return
	var f: Variant = mars.ebene.finde(x.id)
	var bahnen: Dictionary = (alt_schwung if not alt_schwung.is_empty() else Arena.w()["schwung_je_art"] as Dictionary).get(Arena.kit_key(x), {})
	var s: Dictionary = e["schlag"]
	var vor: Dictionary = s["vor"]
	for hn: String in vor.get("schwung", ["Hieb"]):
		if not bahnen.has(hn) or not vor.has(hn):
			continue
		for k: Variant in mars.ebene.figuren:
			if k == f or k.seite != "FOES" or k.fort:
				continue
			var l := INF
			var u := Vector2.from_angle(float(s["b"]))
			# beim engen Stich neben dem Kumpel geht das Bild den Versatz auch im Fehlschlag (ebene.gd „seit_immer“, figur.gd)
			var sf: Vector2 = (vor.get("seit", {}) as Dictionary).get(hn, Vector2.ZERO) if hn in (vor.get("seit_immer", []) as Array) else Vector2.ZERO
			for weg: Vector2 in [u * float(vor[hn][0]) + (vor.get("seit", {}) as Dictionary).get(hn, Vector2.ZERO), u * float(vor[hn][1]) + sf]:
				l = minf(l, _luecke(bahnen[hn], float(f.form["angriffe"][hn]["t"]), s["p"], float(s["b"]), weg, k))
			var n := "%s %s" % [Arena.kit_key(x), hn]
			geprueft[n] = int(geprueft.get(n, 0)) + 1
			if alt_schwung.is_empty():
				tiefst = minf(tiefst, l)
			if l < -TIEF_M:
				treffer[n] = int(treffer.get(n, 0)) + 1


## kleinste Lücke der Waffe zum Körper (mit Armen) von [k]; [weit] der Vorstoß wie im Bild: hin bis zum Aufschlag [auf], danach zurück
func _luecke(h: Dictionary, auf: float, p: Vector2, b: float, weit: Vector2, k: Variant) -> float:
	var arme: Array = Arena.w()["arme_je_art"].get(Arena.kit_key(mars.find(k.id)), [])
	var leib := _raum((k.form["koerper"] as Array) + arme, k.p, mars.ebene._bild_blick(k))
	var l := INF
	var bahn: Array = h["bahn"]
	for i in bahn.size() - 1:
		for j in DICHT:
			var a := float(j) / DICHT
			var t := lerpf(float(bahn[i][0]), float(bahn[i + 1][0]), a)
			var weg := weit * (sin(0.5 * PI * t / auf) if t < auf else 0.5 + 0.5 * cos(PI * minf((t - auf) / maxf(float(h["s"]) - auf, 0.01), 1.0)))
			var waffe := []
			for w in range(1, bahn[i].size()):
				waffe.append(range(7).map(func(n: int) -> float: return lerpf(float(bahn[i][w][n]), float(bahn[i + 1][w][n]), a)))
			for w: Array in _raum(waffe, p + weg, b):
				for c: Array in leib:
					var q := Geometry3D.get_closest_points_between_segments(w[0], w[1], c[0], c[1])
					l = minf(l, q[0].distance_to(q[1]) - w[2] - c[2])
	return l


## Kapseln [vor, seit, hoch, vor, seit, hoch, r] einer Figur an [p] mit Blick [b] in den Raum (x, Höhe, y der Ebene)
static func _raum(ks: Array, p: Vector2, b: float) -> Array:
	return ks.map(func(c: Array) -> Array:
		var e := []
		for i in [0, 3]:
			var q := p + Vector2(float(c[i]), -float(c[i + 1])).rotated(b)
			e.append(Vector3(q.x, float(c[i + 2]), q.y))
		return [e[0], e[1], float(c[6])])

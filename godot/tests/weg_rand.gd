# Wegsuche vom Rand (Bello 25.12.; Bericht ergebnisse/grimmzahn-festgefahren): Die Ebene lässt eine Figur nach ihrer Form stehen
# (ebene.gd im_rand), die Wegsuche rechnet mit Punkt und Breite. Stand der Punkt enger am Rand als die Breite, fand die Suche von
# dort gar keinen Weg, auch keinen für den Durchbruch: der Held war am Rand zwischen Grimmzahns Wölfen ohne Ausweg.
#  1. Wegsuche (regeln/weg.gd): vom Punkt am Rand findet sie in der leeren Arena einen Weg; der Weg führt nie näher an die Wand als
#     der Start und nie hindurch; ein Ziel in der Wand bleibt ohne Weg.
#  2. Ebene: eine Figur am Rand in der leeren Arena bekommt einen Pfad zu freien Plätzen.
#  3. Fester Fall (gemessen, wald:lichtung, Runde 7): Held am Rand, zwei Wölfe links und rechts, Grimmzahn dahinter. Die Rechnung
#     bietet auf Plätzen ringsum den Durchbruch an (Chance über 0, Sperrer genannt); „Gehen“ hat nicht null Plätze.
# Gegenprobe: WEG_RAND_GEGENPROBE=1 stellt die Ausnahme für Wände am Start ab (weg.gd wand_ab_start), der Test muss rot sein.
# Run: godot --headless --path godot -s res://tests/weg_rand.gd   (Exit 0 = alles gut)
extends SceneTree

const Ebene = preload("res://regeln/ebene.gd")
const Arena = preload("res://regeln/arena.gd")
const Weg = preload("res://regeln/weg.gd")
const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Brs = preload("res://regeln/brs.gd")
const EPS := 0.01     # Rechengenauigkeit in Metern, keine Spielzahl
const ORT_LEER := "test:rand"
const ORT_FALL := "wald:lichtung"
# gemessene Lage (laeufe/lage-301.log): Punkt, Blick in Grad
const HELD_P := Vector2(-6.649435, -2.387373)
const FALL := {"hero": [HELD_P, 68.0], "g0": [Vector2(-2.855383, -3.029992), 170.0], "g1": [Vector2(-5.85169, -0.659765), -115.0],
	"g2": [Vector2(-5.297379, -3.564814), 139.0]}
const FALL_WAFFE := "quarterstaff"     # der gemessene Held trug den Stab (Form held:WIZARD:quarterstaff)
const RICHTUNGEN := 16
const WEITEN := [1.0, 2.0, 3.0, 4.0]

var tab: Dictionary
var skills := {}
var monsters := {}
var fehler := 0
var gut := 0


func _initialize() -> void:
	Weg.wand_ab_start = OS.get_environment("WEG_RAND_GEGENPROBE") != "1"
	tab = Tabellen.lade()
	for s in tab.skills:
		skills[s.id] = s
	for mo in tab.monsters:
		monsters[mo.id] = mo
	Ebene.orte()[ORT_LEER] = {"rand": [[-7, -5], [7, -5], [7, 5], [-7, 5]], "ausgaenge": [1], "hindernisse": []}
	_suche()
	_ebene_leer()
	_fall()
	print("WEGRAND %d gut, %d falsch" % [gut, fehler])
	quit(1 if fehler > 0 else 0)


func ok(was: String, bed: bool, wie: String) -> void:
	if bed:
		gut += 1
		print("gut %s: %s" % [was, wie])
	else:
		fehler += 1
		print("FALSCH %s: %s" % [was, wie])


## [waffe]: Kennung der Waffe; sie bestimmt die Form der Figur in der Ebene (arena.gd modell)
func _figur(id: String, platz: Vector2i, waffe := "longsword") -> Mars.Fighter:
	var W := Brs.lade()
	var k := {"stufe": 2, "werte": {"kraft": 6, "gewandtheit": 4, "zaehigkeit": 5, "verstand": 3, "wille": 4, "wahrnehmung": 4},
		"fert": {"Einhänder": 10, "Ausweichen": 10}, "herkunft": "Wachsoldat", "ruestung": {"art": "keine"},
		"schild": {}, "faehigkeiten": [], "waffe": {"gruppe": "Einhänder", "art": W.waffen["Einhänder"].art}, "leben": 500, "mana": 40, "volk": "Mensch"}
	var sheet: Dictionary = (tab.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	sheet.main = {"id": waffe, "de": "x", "en": "x", "atk": 0, "dmg": [1, 4, 0], "ranged": false, "reach": false, "two": false, "type": "SLASHING"}
	sheet.second = null
	sheet.level = 2
	sheet.skills = []
	sheet.sp = 0
	sheet.sp_max = 0
	sheet.schild = ""
	sheet.brs = k
	return Mars.hero_fighter(id, "PARTY", platz, sheet, 500, null, skills)


## Kampf am Ort mit Kerben; [lage] Kennung → [Punkt, Blick in Grad]
func _kampf(h: Mars.Fighter, ids: Array, lage: Dictionary, ort: String) -> Mars:
	var foes := []
	for i in ids.size():
		var mo: Dictionary = (monsters[ids[i]] as Dictionary).duplicate(true)
		mo.erase("special")
		foes.append(Mars.monster_fighter("g%d" % i, Vector2i(i % 2, i / 2), mo, 999))
	var m := Mars.new([h], foes, tab, Wuerfel.new(7), Wuerfel.new(8), 0, false, "NORMAL")
	m.kampfort = ort
	m.kerbe = true
	m.gk = Kerbe.new(m)
	m.gk.react = func(_t, _i) -> String: return Mars.NONE
	m.gk._einrichten()
	m.gk.runde = 1
	var e: Ebene = m._ebene()
	for id: String in lage:
		m.arena_punkte[id] = lage[id][0]
		e.blicke[id] = deg_to_rad(float(lage[id][1]))
	for f: Variant in e.figuren:     # _sync nimmt den Blick der stehenden Figur, nicht den der Liste
		if lage.has(f.id):
			f.blick = deg_to_rad(float(lage[f.id][1]))
	return m


static func _wand_abstand(a: Vector2, b: Vector2, waende: Array) -> float:
	var mi := INF
	for w: Array in waende:
		mi = minf(mi, Weg.strecke_strecke(a, b, w[0], w[1]))
	return mi


## 1. die Wegsuche allein: Rechteck 14 × 10 m, Start am linken Rand, enger als die Breite
func _suche() -> void:
	var rand := PackedVector2Array([Vector2(-7, -5), Vector2(7, -5), Vector2(7, 5), Vector2(-7, 5)])
	var waende := []
	for i in rand.size():
		waende.append([rand[i], rand[(i + 1) % rand.size()]])
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf(h, ["wolf"], {"hero": [HELD_P, 0.0], "g0": [Vector2(5, 3), 180.0]}, ORT_LEER)
	var e: Ebene = m._ebene()
	e._sync()
	var r: float = e.breite(e.finde("hero"))
	var start := _wand_abstand(HELD_P, HELD_P, waende)
	ok("Lage", start < r - Weg.GLEICH and start > 0.0, "der Punkt liegt %.4f m vom Rand, die Breite ist %.4f m" % [start, r])
	var wege := 0
	var sauber := 0
	var ziele := [Vector2(-6.6, -4.4), Vector2(-6.6, -0.4), Vector2(-6.0, 2.0), Vector2(0, 0), Vector2(6, 4)]
	for z: Vector2 in ziele:
		var w := Weg.suche(HELD_P, PackedVector2Array([z]), r, rand, [], waende)
		if w.is_empty():
			continue
		wege += 1
		var gutw := w[w.size() - 1].distance_to(z) < EPS
		var a := HELD_P
		for q: Vector2 in w:
			gutw = gutw and Geometry2D.is_point_in_polygon(q, rand) and _wand_abstand(a, q, waende) >= start - EPS
			a = q
		if gutw:
			sauber += 1
	ok("Weg vom Rand", wege == ziele.size() and sauber == wege, "%d von %d Zielen mit Weg, %d davon ganz im Rand und nie näher an der Wand als der Start" % [wege, ziele.size(), sauber])
	var wand := Weg.suche(HELD_P, PackedVector2Array([Vector2(-6.95, -2.39)]), r, rand, [], waende)
	var raus := Weg.suche(HELD_P, PackedVector2Array([Vector2(-8, -2.39)]), r, rand, [], waende)
	ok("nicht in die Wand", wand.is_empty() and raus.is_empty(), "Ziel an der Wand: %d Punkte, Ziel hinter der Wand: %d Punkte" % [wand.size(), raus.size()])


## 2. die Ebene: Figur am Rand, leere Arena (ein Wolf weit weg)
func _ebene_leer() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0))
	var m := _kampf(h, ["wolf"], {"hero": [HELD_P, 0.0], "g0": [Vector2(5, 3), 180.0]}, ORT_LEER)
	var e: Ebene = m._ebene()
	var mit := 0
	var ziele := [Vector2(-6.5, -4.4), Vector2(-6.0, 2.0), Vector2(0, 0)]     # -6.5 (0,50 m vom Rand): Langschwert hat breite 0,45 m (-6.6 wäre 0,40 m)
	for z: Vector2 in ziele:
		if e.pfad(h, z).size() >= 2:
			mit += 1
	ok("Ebene am Rand", mit == ziele.size(), "Pfad zu %d von %d freien Plätzen" % [mit, ziele.size()])


static func _rand_abstand(e: Ebene, p: Vector2) -> float:
	return _wand_abstand(p, p, e.waende(false))


## 3. der gemessene Fall
func _fall() -> void:
	var h := _figur("hero", Vector2i(Mars.FRONT, 0), FALL_WAFFE)
	var m := _kampf(h, ["dire_wolf", "wolf", "wolf"], FALL, ORT_FALL)
	m.gk.zug_beginnen(h)
	var e: Ebene = m._ebene()
	e._sync()
	var hf: Variant = e.finde("hero")
	var steht: bool = e.im_rand(e.kapsel(hf)) and e.frei_fuer(hf, e.kapsel(hf))
	var wie := 0
	for x: Variant in e.figuren:
		if x.p.distance_to(FALL[x.id][0]) < EPS and absf(angle_difference(x.blick, deg_to_rad(float(FALL[x.id][1])))) < deg_to_rad(1.0):
			wie += 1
		print("  Figur %s %s: Punkt %s, Blick %.0f°" % [x.id, x.modell, x.p, rad_to_deg(x.blick)])
	var durch := 0
	var frei := 0
	var kein := 0
	var stimmt := 0
	var steht_n := 0
	for i in RICHTUNGEN:
		for weit: float in WEITEN:
			var hin: Vector2 = HELD_P + Vector2.RIGHT.rotated(TAU * float(i) / float(RICHTUNGEN)) * weit
			var r: Dictionary = m.gk.rechnung(h, {"tun": Kerbe.WARTEN, "hin": hin})
			if bool(r.get("durchbruch", false)):
				durch += 1
				var bv: Dictionary = m.befreien_vorschau(h, hin)
				if int(r["chance"]) > 0 and int(r["chance"]) == int(bv["chance"]) and not (r["sperrer"] as Array).is_empty() and bool(bv["moeglich"]):
					stimmt += 1
			elif bool(r["kein_weg"]):
				kein += 1
			else:
				var pf: PackedVector2Array = r["pfad"]
				var kam: float = pf[pf.size() - 1].distance_to(HELD_P) if pf.size() > 0 else 0.0
				if bool(r["reicht"]) and kam > EPS:     # frei zählt nur, wer wirklich vom Fleck kommt
					frei += 1
					print("  frei: Platz %s, Felder %s, kam %.2f m bis %s" % [hin, r["felder"], kam, pf[pf.size() - 1]])
				else:
					steht_n += 1
	var alle := RICHTUNGEN * WEITEN.size()
	ok("Fall wie gemessen", wie == FALL.size(), "%d von %d Figuren stehen an Punkt und Blick der Messung" % [wie, FALL.size()])
	ok("Fall steht", steht and e.breite(hf) > _rand_abstand(e, hf.p) + Weg.GLEICH, "der Held steht erlaubt am Rand (Form im Rand, frei von den Wölfen), Punkt %.4f m vom Rand, Breite %.4f m" % [_rand_abstand(e, hf.p), e.breite(hf)])
	ok("Durchbruch angeboten", durch > 0 and stimmt == durch, "%d von %d Plätzen mit Durchbruch, %d davon mit Chance über 0 wie der Plan und genanntem Sperrer" % [durch, alle, stimmt])
	ok("Gehen nicht null", durch + frei > 0, "%d Plätze frei begehbar, %d mit Durchbruch, %d ohne Weg, %d ohne Schritt" % [frei, durch, kein, steht_n])

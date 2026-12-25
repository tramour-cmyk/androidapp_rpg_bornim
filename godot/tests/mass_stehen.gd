# Gemeinsames Maß Stehen/Wegsuche (Bello 25.12., Punkt 4; Bericht ergebnisse/grimmzahn-festgefahren, 7b):
# im_rand(kapsel(f)) prüft die ganze Kapselstrecke [k[0], k[1]] mit Halbmesser k[2] gegen jede Wand. Die Wegsuche rechnet
# jetzt ab derselben Kapsel-Mitte mit k[2] als Wandmaß am Start, behält aber breite(f) für Hindernisse, Lücken und den
# weiteren Weg (damit quere Figuren wie Krogg oder Riesenfledermaus nicht durch zu enge Lücken geplant werden).
#  1. Auch ohne Wand-Ausnahme (Weg.wand_ab_start = false) findet jede Figur aus erlaubter Randlage einen Weg nach innen:
#     Stab-Held (gemessene Lage), Langschwert-Held (Rücken an Wand), Kleriker (quer, Rücken an Wand), Krogg (breit quer).
#  2. Illegale Randlage (im_rand == false, Kapsel in der Wand): weder weg_zum noch weg_hinaus starten von dort.
#  3. Lückenprüfung für quere Figuren bleibt auf breite(f) (nicht auf schmales k[2] verengt).
#  4. Einspringende Ecke: im_rand weist eine lange Kapsel ab, deren Mitte der Ecke näher liegt als k[2] - GLEICH.
#  5. Durchbruch im gemessenen Fall (wald:lichtung) wird auch ohne Weg.wand_ab_start angeboten.
# Gegenprobe: MASS_STEHEN_GEGENPROBE=1 stellt Ebene.weg_ab_kapsel ab (wie früher ab f.p ohne Stehen-Maß); der Test muss rot sein.
# Run: godot --headless --path godot -s res://tests/mass_stehen.gd   (Exit 0 = alles gut)
extends SceneTree

const Ebene = preload("res://regeln/ebene.gd")
const Arena = preload("res://regeln/arena.gd")
const Weg = preload("res://regeln/weg.gd")
const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Brs = preload("res://regeln/brs.gd")

const ORT_LEER := "test:mass_stehen"
const ORT_FALL := "wald:lichtung"
const HELD_P := Vector2(-6.649435, -2.387373)
const FALL := {"hero": [HELD_P, 68.0], "g0": [Vector2(-2.855383, -3.029992), 170.0], "g1": [Vector2(-5.85169, -0.659765), -115.0],
	"g2": [Vector2(-5.297379, -3.564814), 139.0]}

var tab: Dictionary
var skills: Dictionary = {}
var monsters: Dictionary = {}
var fehler: int = 0
var gut: int = 0


func _initialize() -> void:
	Ebene.weg_ab_kapsel = OS.get_environment("MASS_STEHEN_GEGENPROBE") != "1"
	Weg.wand_ab_start = false     # prüft gezielt das gemeinsame Maß ohne Rand-Notausnahme
	tab = Tabellen.lade()
	for s: Dictionary in tab.skills:
		skills[s.id] = s
	for mo: Dictionary in tab.monsters:
		monsters[mo.id] = mo
	Ebene.orte()[ORT_LEER] = {"rand": [[-7, -5], [7, -5], [7, 5], [-7, 5]], "ausgaenge": [1], "hindernisse": []}
	_rand_ohne_ausnahme()
	_luecke_quer()
	_einspringende_ecke()
	_fall_ohne_ausnahme()
	Ebene.orte().erase(ORT_LEER)
	Weg.wand_ab_start = true
	Ebene.weg_ab_kapsel = true
	print("MASSSTEHEN %d gut, %d falsch" % [gut, fehler])
	quit(1 if fehler > 0 else 0)


func ok(was: String, bed: bool, wie: String) -> void:
	if bed:
		gut += 1
		print("gut %s: %s" % [was, wie])
	else:
		fehler += 1
		print("FALSCH %s: %s" % [was, wie])


static func _rand_abstand(e: Ebene, p: Vector2) -> float:
	var mi: float = INF
	for w: Array in e.waende(false):
		mi = minf(mi, Weg.strecke_strecke(p, p, w[0], w[1]))
	return mi


func _rand_ohne_ausnahme() -> void:
	var faelle: Array = [
		["Stab-Held gemessen", "held:WIZARD:quarterstaff", HELD_P, 68.0],
		["Langschwert-Held Rücken an Wand", "held:FIGHTER:longsword", Vector2(-6.60, 0.0), 0.0],
		["Kleriker quer Rücken an Wand", "held:CLERIC:quarterstaff", Vector2(-6.78, 0.0), 0.0],
		["Krogg quer Rücken an Wand", "Krogg", Vector2(-6.36, 0.0), 0.0],
	]
	for eintrag: Array in faelle:
		var name_f: String = String(eintrag[0])
		var modell: String = String(eintrag[1])
		var pos: Vector2 = eintrag[2]
		var blick: float = deg_to_rad(float(eintrag[3]))
		var e := Ebene.new(1)
		e.ort_setzen(ORT_LEER)
		var f: Ebene.Figur = e.neu("f", "PARTY", modell, pos, blick)
		var k: Array = Ebene.kapsel(f)
		var km: Vector2 = Ebene.kapsel_mitte(k)
		var steht: bool = e.im_rand(k)
		var d_p: float = _rand_abstand(e, f.p)
		var d_km: float = _rand_abstand(e, km)
		var w_ein: PackedVector2Array = e.weg_zum(f, Vector2(0.0, 0.0))
		var w_aus: PackedVector2Array = e.weg_hinaus(f)
		var ok_fall: bool = steht and d_p < e.breite(f) - Ebene.GLEICH and d_km >= float(k[2]) - Ebene.GLEICH and not w_ein.is_empty() and not w_aus.is_empty()
		ok(name_f, ok_fall, "im_rand=%s d(p)=%.4f d(k_mitte)=%.4f r=%.4f breite=%.4f weg_zum=%d weg_hinaus=%d" % [steht, d_p, d_km, float(k[2]), e.breite(f), w_ein.size(), w_aus.size()])

	# Gegenfall: unerlaubt in der Wand -> weder im_rand noch Wegsuche lassen loslaufen
	var e_bad := Ebene.new(1)
	e_bad.ort_setzen(ORT_LEER)
	var fb: Ebene.Figur = e_bad.neu("fb", "PARTY", "held:CLERIC:quarterstaff", Vector2(-6.85, 0.0), 0.0)
	var kb: Array = Ebene.kapsel(fb)
	var wb: PackedVector2Array = e_bad.weg_zum(fb, Vector2(0.0, 0.0))
	ok("Illegale Wandlage gesperrt", not e_bad.im_rand(kb) and wb.is_empty(),
		"im_rand=%s d(k_mitte)=%.4f r=%.4f weg_zum=%d" % [e_bad.im_rand(kb), _rand_abstand(e_bad, Ebene.kapsel_mitte(kb)), float(kb[2]), wb.size()])


func _luecke_quer() -> void:
	# Zwei Riegel lassen mittig eine Lücke von 1,00 m (y in [-0.5, +0.5]):
	# Riesenfledermaus r=0.26 (Durchmesser 0.52 m) vs. breite=0.845 (1.69 m) -> darf NICHT durch die Lücke
	var e := Ebene.new(1)
	e.ort_setzen(ORT_LEER)
	e.hindernisse.append({"vieleck": PackedVector2Array([Vector2(-0.5, 0.5), Vector2(0.5, 0.5), Vector2(0.5, 5.0), Vector2(-0.5, 5.0)]), "weg": true})
	e.hindernisse.append({"vieleck": PackedVector2Array([Vector2(-0.5, -5.0), Vector2(0.5, -5.0), Vector2(0.5, -0.5), Vector2(-0.5, -0.5)]), "weg": true})
	var bat: Ebene.Figur = e.neu("bat", "FOES", "Riesenfledermaus", Vector2(-3.0, 0.0), 0.0)
	var w_bat: PackedVector2Array = e.weg_zum(bat, Vector2(3.0, 0.0))
	var k_bat: Array = Ebene.kapsel(bat)
	var w_schmal: PackedVector2Array = Weg.suche(Ebene.kapsel_mitte(k_bat), PackedVector2Array([Vector2(3.0, 0.0)]), float(k_bat[2]), e.rand, e.sperren(bat), e.waende(false))
	ok("Breite quer erhalten (Fledermaus)", w_bat.is_empty() and not w_schmal.is_empty(),
		"Lücke 1.00 m: mit breite=%.3f kein Weg (%d), nur mit r=%.3f ginge er hindurch (%d)" % [e.breite(bat), w_bat.size(), float(k_bat[2]), w_schmal.size()])

	# Krogg r=0.60 (1.20 m) vs. breite=1.095 (2.19 m) bei Lücke 1,60 m (y in [-0.8, +0.8])
	var e2 := Ebene.new(1)
	e2.ort_setzen(ORT_LEER)
	e2.hindernisse.append({"vieleck": PackedVector2Array([Vector2(-0.5, 0.8), Vector2(0.5, 0.8), Vector2(0.5, 5.0), Vector2(-0.5, 5.0)]), "weg": true})
	e2.hindernisse.append({"vieleck": PackedVector2Array([Vector2(-0.5, -5.0), Vector2(0.5, -5.0), Vector2(0.5, -0.8), Vector2(-0.5, -0.8)]), "weg": true})
	var krogg: Ebene.Figur = e2.neu("krogg", "FOES", "Krogg", Vector2(-3.0, 0.0), 0.0)
	var w_k: PackedVector2Array = e2.weg_zum(krogg, Vector2(3.0, 0.0))
	var k_k: Array = Ebene.kapsel(krogg)
	var w_k_schmal: PackedVector2Array = Weg.suche(Ebene.kapsel_mitte(k_k), PackedVector2Array([Vector2(3.0, 0.0)]), float(k_k[2]), e2.rand, e2.sperren(krogg), e2.waende(false))
	ok("Breite quer erhalten (Krogg)", w_k.is_empty() and not w_k_schmal.is_empty(),
		"Lücke 1.60 m: mit breite=%.3f kein Weg (%d), nur mit r=%.3f ginge er hindurch (%d)" % [e2.breite(krogg), w_k.size(), float(k_k[2]), w_k_schmal.size()])


func _einspringende_ecke() -> void:
	# Einspringende Spitze bei (0, 0): beide Enden von Grimmzahns Kapsel liegen >= 0.67 m entfernt, die Mitte nur 0.50 m
	var e := Ebene.new(1)
	e.rand = PackedVector2Array([Vector2(-6, -4), Vector2(6, -4), Vector2(6, 4), Vector2(0.01, 4), Vector2(0.0, 0.0), Vector2(-0.01, 4), Vector2(-6, 4)])
	var k: Array = [Vector2(-1.0, -0.5), Vector2(1.0, -0.5), 0.67]
	var d_a: float = (k[0] as Vector2).distance_to(Vector2.ZERO)
	var d_b: float = (k[1] as Vector2).distance_to(Vector2.ZERO)
	var d_m: float = Ebene.kapsel_mitte(k).distance_to(Vector2.ZERO)
	ok("Einspringende Ecke in im_rand", d_a >= 0.67 and d_b >= 0.67 and d_m < 0.67 and not e.im_rand(k),
		"d(k0)=%.2f d(k1)=%.2f d(mitte)=%.2f im_rand=%s" % [d_a, d_b, d_m, e.im_rand(k)])


func _figur(id: String, platz: Vector2i, waffe: String) -> Mars.Fighter:
	var W: Dictionary = Brs.lade()
	var k: Dictionary = {"stufe": 2, "werte": {"kraft": 6, "gewandtheit": 4, "zaehigkeit": 5, "verstand": 3, "wille": 4, "wahrnehmung": 4},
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


func _fall_ohne_ausnahme() -> void:
	var h: Mars.Fighter = _figur("hero", Vector2i(Mars.FRONT, 0), "quarterstaff")
	var foes: Array = []
	var ids: Array = ["dire_wolf", "wolf", "wolf"]
	for i: int in ids.size():
		var mo: Dictionary = (monsters[ids[i]] as Dictionary).duplicate(true)
		mo.erase("special")
		foes.append(Mars.monster_fighter("g%d" % i, Vector2i(i % 2, i / 2), mo, 999))
	var m := Mars.new([h], foes, tab, Wuerfel.new(7), Wuerfel.new(8), 0, false, "NORMAL")
	m.kampfort = ORT_FALL
	m.kerbe = true
	m.gk = Kerbe.new(m)
	m.gk.react = func(_t: Variant, _i: Variant) -> String: return Mars.NONE
	m.gk._einrichten()
	m.gk.runde = 1
	var e: Ebene = m._ebene()
	for id: String in FALL:
		m.arena_punkte[id] = FALL[id][0]
		e.blicke[id] = deg_to_rad(float(FALL[id][1]))
	for f: Variant in e.figuren:
		if FALL.has(f.id):
			f.blick = deg_to_rad(float(FALL[f.id][1]))
	m.gk.zug_beginnen(h)
	var durch: int = 0
	for i: int in 16:
		for weit: float in [1.0, 2.0, 3.0, 4.0]:
			var hin: Vector2 = HELD_P + Vector2.RIGHT.rotated(TAU * float(i) / 16.0) * weit
			var r: Dictionary = m.gk.rechnung(h, {"tun": Kerbe.WARTEN, "hin": hin})
			if bool(r.get("durchbruch", false)):
				durch += 1
	ok("Durchbruch ohne wand_ab_start", durch > 0, "%d von 64 Plätzen mit Durchbruch (Weg.wand_ab_start=false)" % durch)

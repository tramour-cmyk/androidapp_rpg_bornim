extends SceneTree
# Reichweite, Kapsel und Schwung richten sich nach der Waffe in der Hand (arena.gd modell; Fund 28.12.: wer den Bogen als Hauptwaffe trägt
# und die Zweitwaffe zieht, schlug nie zu, weil Arena die Hauptwaffe nahm). Jede Waffe des Katalogs als Haupt- und als Zweitwaffe:
# 1. Maße: nicht gezogen wie die Hauptwaffe, gezogen wie dieselbe Waffe als Hauptwaffe
# 2. Kampf, Ring immer perfekt: die Nahkampfwaffe in der Hand verwundet das Skelett, die Fernwaffe schießt schon aus der Ferne
# 3. Wechsel nah am Gegner: niemand springt, der nächste Schlag geht nicht ins Leere (Stoßwaffen: zu nah fällt kein Schlag, mit dem
#    Vorschlag der Bedienung trifft der Stoß nach dem Zurückweichen)
# 4. Ebene, Bogen als Haupt- und jede Nahkampfwaffe gezogen: Modell, Klingenform und Nahangriffe, nah(), vorstoss() und wehr_am_platz()
#    wie mit derselben Waffe als Hauptwaffe am selben Platz
# Aufruf im Ordner godot: --headless --path . -s res://tests/reichweite_hand.gd   (Ende 0 = gut)

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Arena = preload("res://regeln/arena.gd")

const LEBEN := 100000     # niemand fällt in der Prüfung
const ZUEGE := 12
const ABSTAND := 0.3     # Lücke in Metern bei 4., kürzer als jede Reichweite

var fehler := 0
var tab: Dictionary
var skills := {}
var monsters := {}

func _initialize() -> void: _lauf.call_deferred()

func pruefe(bed: bool, was: String) -> void:
	if not bed:
		fehler += 1
		print("FALSCH ", was)

func stueck(base: String) -> Dictionary:
	return {"uid": 1, "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}

func held(haupt: String, zweit: String) -> Mars.Fighter:
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Jägerkind")
	hw.ausruestung["MAIN_HAND"] = stueck(haupt)
	hw.zweite = stueck(zweit) if zweit != "" else null
	var b: Dictionary = Aufruf.blatt(hw, hw.zweite)
	return Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), b, LEBEN, b.second, skills)

func kampf(hero: Mars.Fighter) -> Mars:
	var dice := Wuerfel.new(28)
	var foes: Array = Aufruf.gegner("SKELETT", monsters, dice)
	var mars := Mars.new([hero], foes, tab, dice, Wuerfel.new(12))
	mars.brs_einrichten()
	mars.chosen = true
	mars.start(react)
	for f: Mars.Fighter in mars.all:
		f.max_hp = LEBEN
		f.hp = LEBEN
	return mars

func react(_t: Variant, _i: Variant) -> String: return Mars.PERFECT

func ende(mars: Mars) -> void:
	if mars.ebene != null:
		mars.ebene.mars = null
		mars.ebene = null

func feind_von(mars: Mars) -> Mars.Fighter:
	for f: Mars.Fighter in mars.all:
		if f.monster != null: return f
	return null

func masse(f: Mars.Fighter) -> String:
	return "%s %s %s" % [Arena.modell(f), Arena.reichweite(f), Arena.kapsel_figur(f)]

func punkte(mars: Mars) -> Dictionary:
	var out := {}
	for f: Mars.Fighter in mars.all: out[f.id] = Arena.punkt(mars, f)
	return out

## was die Ebene mit dem Helden an einem festen Platz vor dem Skelett rechnet
func ebene_werte(hero: Mars.Fighter, gezogen: bool) -> Dictionary:
	var mars := kampf(hero)
	if gezogen: mars.act(["draw"], react)
	var feind := feind_von(mars)
	var e: Variant = mars._ebene()
	e._sync()
	var f: Variant = e.finde(hero.id)
	var t: Variant = e.finde(feind.id)
	var von := Vector2.ZERO
	var nach := Vector2(float(f.k["vorn"]) + float(t.k["vorn"]) + ABSTAND, 0.0)
	var aus := {"modell": f.modell, "form": f.form, "angriffe": f.angriffe, "nah": e.nah(hero, feind, von, nach)}
	f = e.finde(hero.id)     # nah liest die Figuren neu
	t = e.finde(feind.id)
	f.p = von
	t.p = nach
	f.blick = 0.0
	t.blick = PI
	aus["vorstoss"] = e.vorstoss(f, t)
	aus["wehr_am_platz"] = e.wehr_am_platz(f, t)
	aus["zu_nah"] = e._zu_nah_fig(f, t)
	ende(mars)
	return aus

func _lauf() -> void:
	Sprache.setze("de")
	Sprache.lade()
	tab = Tabellen.lade()
	for s: Dictionary in tab.skills: skills[s.id] = s
	for m: Dictionary in tab.monsters: monsters[m.id] = m
	var waffen: Array = BrsHeld.WAFFE_GRUPPE.keys().filter(func(w: String) -> bool: return w != "")
	var gezaehlt := 0
	var allein := {}
	for w: String in waffen: allein[w] = masse(held(w, ""))
	for haupt: String in waffen:
		for zweit: String in waffen:
			var was := "Haupt %s, Zweit %s" % [haupt, zweit]
			for gezogen: bool in [false, true]:
				var hero := held(haupt, zweit)
				pruefe(hero.second != null, was + ": die Zweitwaffe kommt in den Kampf")
				var mars := kampf(hero)
				if gezogen: mars.act(["draw"], react)
				pruefe(hero.zweite() == gezogen, was + ": gezogen")
				var hand := zweit if gezogen else haupt
				var wie := "%s, in der Hand %s" % [was, hand]
				pruefe(masse(hero) == allein[hand], "%s: Maße %s statt %s" % [wie, masse(hero), allein[hand]])
				var feind: Mars.Fighter = feind_von(mars)
				var fern: bool = hero.weapon().ranged
				var zug := 0
				var nah := false
				while feind.hp == LEBEN and zug < ZUEGE:
					zug += 1
					nah = mars.gk.ab(feind, hero) == mars.gk.NAH
					if fern and nah: break
					mars.act(["attack", feind.id], react)
				pruefe(feind.hp < LEBEN, "%s: %s in %d Zügen" % [wie, "kein Schuss aus der Ferne" if fern else "kein Treffer im Nahkampf", zug])
				gezaehlt += 1
				ende(mars)
	# Wechsel nah am Gegner: erst mit der Hauptwaffe, bis er heran ist, dann ziehen
	for haupt: String in ["shortbow", "longbow", "light_crossbow", "longsword", "dagger"]:
		for zweit: String in waffen:
			var was := "Wechsel %s zu %s" % [haupt, zweit]
			var hero := held(haupt, zweit)
			var mars := kampf(hero)
			var feind: Mars.Fighter = feind_von(mars)
			var zug := 0
			while mars.gk.ab(feind, hero) != mars.gk.NAH and zug < ZUEGE:
				zug += 1
				mars.act(["wait"], react)
			pruefe(mars.gk.ab(feind, hero) == mars.gk.NAH, was + ": der Gegner kommt heran")
			var vorher := punkte(mars)
			mars.act(["draw"], react)
			pruefe(punkte(mars) == vorher, "%s: Sprung %s -> %s" % [was, vorher, punkte(mars)])
			if not bool(hero.weapon().ranged):
				var hp := feind.hp
				var ab := punkte(mars)
				# Stoßwaffen (werte.json arena.vorstoss.stoss; Chef 29.12.: „zu nah heißt kein Stoß, erst zurückweichen oder die Waffe
				# wechseln“, kein Ersatzschlag): steht der Held zu nah, fällt beim Angriff kein Schlag; mit dem Vorschlag der Bedienung
				# (zurückweichen und stoßen) trifft er in denselben drei Zügen
				var zu_nah: bool = not Arena.stoss_regel(Arena.modell(hero)).is_empty() and mars._ebene().zu_nah(hero, feind) > 0.0
				if zu_nah:
					mars.act(["attack", feind.id], react)
					pruefe(feind.hp == hp, was + ": zu nah und doch ein Treffer")
				for i in 3:
					if feind.hp == hp: mars.act(mars._auto_order(hero) if zu_nah else ["attack", feind.id], react)
				pruefe(feind.hp < hp, was + ": Schlag ins Leere")
				if zu_nah: pruefe(hero.zweite(), was + ": der Treffer kam nicht mit der gezogenen Waffe")
				if OS.get_environment("ZEIGE") == "1": print(was, " Weg Held ", ab["hero"].distance_to(punkte(mars)["hero"]), " Feind ", ab[feind.id].distance_to(punkte(mars)[feind.id]))
			ende(mars)
	for w: String in waffen:
		if bool(held(w, "").weapon().ranged): continue
		var soll := ebene_werte(held(w, ""), false)
		var ist := ebene_werte(held("shortbow", w), true)
		if Arena.stoss_regel(Arena.modell(held(w, ""))).is_empty():
			pruefe(bool(ist["nah"]), "Ebene, %s neben dem Bogen gezogen: nah() sagt nein" % w)
		else:     # Stoßwaffe: auf [ABSTAND] steht der Held zu nah; die Ebene sagt es und nennt den Weg zurück
			pruefe(not bool(ist["nah"]) and float(ist["zu_nah"]) > 0.0, "Ebene, %s neben dem Bogen gezogen: auf %.1f m weder nah noch zu nah" % [w, ABSTAND])
		pruefe(not (ist["form"].get("angriffe", {}) as Dictionary).is_empty(), "Ebene, %s: keine Klingenform" % w)
		pruefe(not (ist["vorstoss"] as Dictionary).is_empty(), "Ebene, %s: kein Vorstoß" % w)
		for was: String in soll:
			pruefe(str(ist[was]) == str(soll[was]), "Ebene, %s neben dem Bogen gezogen: %s anders als als Hauptwaffe" % [w, was])
		if OS.get_environment("ZEIGE") == "1": print("EBENE %s %s nah %s Hiebe %s reicht %s, am Platz %s" % [w, ist["modell"], ist["nah"], (ist["form"]["angriffe"] as Dictionary).keys(), ist["vorstoss"].get("reicht"), ist["wehr_am_platz"].get("reicht")])
	print("REICHWEITEHAND %d Kämpfe, %d Fehler" % [gezaehlt, fehler])
	quit(1 if fehler else 0)

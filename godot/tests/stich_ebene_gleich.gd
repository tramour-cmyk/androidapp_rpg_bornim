extends SceneTree
# Stoß in der Ebene (Chef 30.12.: „da gehören alle Waffen rein“): die anderen Waffen treffen und reichen genau wie vorher. Kämpfe des
# Helden mit Schwert, Axt, Dolch, Stab und Rapier (mit und ohne Schild) gegen acht Gegner, Automatik, fester Seed, Kerben und Ebene an;
# alle Meldungen des Kampfs (Würfel, Wege, Vorstoß der Ebene je Schlag) als Prüfsumme. Die Prüfsummen in tests/stich_ebene_gleich.json
# stammen vom Stand vor dem Umbau (origin/main 8092d66301, eingemischt 30.12., SCHREIBEN=1); jede Abweichung ist ein Fehler.
# Aufruf im Ordner godot: --headless --path . -s res://tests/stich_ebene_gleich.gd   -> „STICHGLEICH n Kämpfe, 0 Fehler“

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")

const DATEI := "res://tests/stich_ebene_gleich.json"
const WAFFEN := ["longsword", "handaxe", "battleaxe", "dagger", "quarterstaff", "rapier"]
const GEGNER := ["GOBLINS", "KOBOLDS", "WOLVES", "SPINNE", "CENTIPEDES", "RATTE", "KROGG", "SKELETT"]
const ZUEGE := 30
const LEBEN := 400     # der Kampf dauert, niemand hält die Automatik an

var tab: Dictionary
var skills := {}
var monsters := {}


func _initialize() -> void:
	_lauf.call_deferred()


func _kampf(waffe: String, schild: bool, gegner: String) -> String:
	seed(7)
	var hw := BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	hw.stufe = 3
	hw.voll()
	hw.ausruestung["MAIN_HAND"] = {"uid": 1, "base": waffe, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
	if not schild:
		hw.ausruestung.erase("OFF_HAND")
	var b: Dictionary = Aufruf.blatt(hw, null)
	var hero := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), b, LEBEN, null, skills)
	var dice := Wuerfel.new(28)
	var mars := Mars.new([hero], Aufruf.gegner(gegner, monsters, dice), tab, dice, Wuerfel.new(12))
	mars.kerbe = true
	mars.kampfort = "wald:lichtung"
	mars.arena_an = true
	mars.brs_einrichten()
	mars.chosen = true
	var gut := func(_t: Variant, _i: Variant) -> String: return Mars.GOOD
	var alles := [mars.start(gut)]
	for f: Mars.Fighter in mars.all:
		f.max_hp = LEBEN
		f.hp = LEBEN
	var n := 0
	while mars.outcome == "ONGOING" and n < ZUEGE:
		n += 1
		alles.append(mars.act(mars._auto_order(mars.current()), gut))
	if mars.ebene != null:
		mars.ebene.mars = null
		mars.ebene = null
	return "%d %d" % [n, str(alles).hash()]


func _lauf() -> void:
	Sprache.setze("de")
	Sprache.lade()
	tab = Tabellen.lade()
	for s: Dictionary in tab.skills:
		skills[s.id] = s
	for m: Dictionary in tab.monsters:
		monsters[m.id] = m
	var ist := {}
	for w: String in WAFFEN:
		for schild: bool in [false, true]:
			for g: String in GEGNER:
				ist["%s %s %s" % [w, "Schild" if schild else "frei", g]] = _kampf(w, schild, g)
	if OS.get_environment("SCHREIBEN") == "1":
		var d := FileAccess.open(DATEI, FileAccess.WRITE)
		d.store_string(JSON.stringify(ist, " ", true) + "\n")
		d.close()
		print("STICHGLEICH %d Kämpfe geschrieben" % ist.size())
		quit(0)
		return
	var soll: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(DATEI)) if FileAccess.file_exists(DATEI) else {}
	var fehler := 0
	for k: String in ist:
		if String(soll.get(k, "")) != String(ist[k]):
			fehler += 1
			print("FALSCH %s: %s statt %s" % [k, ist[k], soll.get(k, "fehlt")])
	if soll.size() != ist.size():
		fehler += 1
		print("FALSCH %d Kämpfe in der Datei, %d gerechnet" % [soll.size(), ist.size()])
	print("STICHGLEICH %d Kämpfe, %d Fehler" % [ist.size(), fehler])
	quit(1 if fehler else 0)

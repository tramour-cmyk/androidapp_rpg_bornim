# 2170 Stufe 2 (Abstände A, Chef 01.12., 11:42; DESIGN-GEGNER.md 1 Punkte 1–8): die eine Ableitung in regeln/arena.gd gegen die
# Rechnung tools/sim444/arena.py. Für jedes Paar aller gemessenen Modelle (Held und Söldner je Klasse und Waffe, jede Art und jedes
# Kit aus werte.json „arena“ kapsel_je_art, Arten mit Kits auch ohne Kit) und beide Sichten rechnet arena.gd je Kerben aus, Kerben an
# und gebunden eine Zeile wie `python3 tools/sim444/abstand_2170.py --paare` (tools/sim444/abstand_2170_paare.txt); jede Abweichung
# ist rot. Die Lücke rechnet arena.gd mit der Kapsel in der Ebene (luecke_kapsel), die Liste mit Punktabstand minus Vorderkanten.
# Dazu im MARS: gebunden je Zustand (Griff, Netz, Liegen; Egel ohne Zustand: Befund) gibt keinen Weg, und dasselbe Paar Held/Wolf
# hat aus beiden Sichten verschiedene Wörter, wo die Reichweiten verschieden sind.
# Run: godot --headless --path godot -s res://tests/abstand_2170_code.gd   (Exit 0 = alles gut)
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Brs = preload("res://regeln/brs.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const LISTE := "../tools/sim444/abstand_2170_paare.txt"
const RASTER_N := 40     # wie abstand_2170.py RASTER: 0,25 bis 10 m

var A = null
var fehler := 0
var faelle := 0


func _initialize() -> void:
	A = load("res://regeln/arena.gd")
	var liste := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join(LISTE))
	var soll := liste.strip_edges().split("\n")
	var ist := _zeilen()
	if ist.size() != soll.size():
		_falsch("Zeilen: arena.gd %d, abstand_2170.py %d" % [ist.size(), soll.size()])
	for i in mini(ist.size(), soll.size()):
		faelle += 1
		if ist[i] != soll[i]:
			_falsch("Zeile %d\n  arena.gd: %s\n  Liste:    %s" % [i + 1, ist[i], soll[i]])
	_mars()
	print("ABSTAND2170 %d Fälle, %d falsch" % [faelle, fehler])
	quit(1 if fehler > 0 else 0)


func _falsch(t: String) -> void:
	fehler += 1
	if fehler <= 20:
		print("FALSCH " + t)


func _modelle() -> Array:
	var ks: Array = Brs.lade()["arena"]["kapsel_je_art"].keys()
	var arten := {}
	for k: String in ks:
		if ":" in k and not k.begins_with("held:") and not k.begins_with("soeldner:"):
			arten[k.split(":")[0]] = true
	var a := arten.keys()
	a.sort()
	return ks + a


func _tempo_kerben(key: String) -> Array:
	var K: Dictionary = Brs.lade()["kerbe"]
	if key.begins_with("held:") or key.begins_with("soeldner:"):
		return ["normal", int(K["held"])]     # Frage 2170 (a): wie abstand_2170.py tempo_kerben
	var art := key.split(":")[0]
	var m: Variant = Brs.lade()["monster"].get(art, {})
	var boss: bool = m is Dictionary and bool(m.get("boss", false))
	return [String(K["tempo_gegner"].get(art, "normal")), int(K["boss" if boss else "gegner"])]


func _zeilen() -> Array:
	var ar: Dictionary = Brs.lade()["arena"]
	var s := float(ar["schritt_m"])
	var ms := _modelle()
	var out := []
	for f: String in ms:
		var tk := _tempo_kerben(f)
		var kf: Dictionary = A.kapsel_von(f)
		var r: float = A.reichweite_von(f)
		for t: String in ms:
			if t == f:
				continue
			var kt: Dictionary = A.kapsel_von(t)
			for modus: String in ["aus", "an", "gebunden"]:
				var weg: int = A.weg_schritte(tk[0], int(tk[1]) if modus == "an" else 0, modus == "gebunden")
				var bis := "nah_bis – mittel_bis –"
				if r >= 0.0:
					var vv := float(kf["vorn"]) + float(kt["vorn"])
					bis = "nah_bis %.2f mittel_bis %.2f" % [r + vv, r + weg * s + vv]
				var wo := ""
				for i in range(1, RASTER_N + 1):
					var l: float = A.luecke_kapsel(Vector2.ZERO, kf, Vector2(0.25 * i, 0.0), kt)
					wo += String(A.wort(r, weg, s, l))[0]
				out.append("PAAR %s -> %s | %s | R %s weg %d | %s | %s" % [f, t, modus, "–" if r < 0.0 else "%.2f" % r, weg, bis, wo])
	return out


## im MARS: Held (Langschwert) gegen Wolf an festen Punkten; gebunden je Zustand
func _mars() -> void:
	var tables := Tabellen.lade()
	var sheet: Dictionary = tables.probe.FIGHTER.hero.hero.duplicate(true)
	var skills := {}
	for s in tables.skills:
		skills[s.id] = s
	var held := Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, 99, sheet.second, skills)
	var wm := {}
	for x in tables.monsters:
		if x.id == "wolf":
			wm = x
	var wolf := Mars.monster_fighter("w1", Vector2i(Mars.FRONT, 0), wm, 30)
	var m := Mars.new([held], [wolf], tables, Wuerfel.new(3), Wuerfel.new(7))
	m.kerbe = false
	var kh: Dictionary = A.kapsel_figur(held)
	var kw: Dictionary = A.kapsel_figur(wolf)
	_ok(A.modell(held) == "held:FIGHTER:longsword" or A.modell(held).ends_with(":longsword"), "Held hat Modell nach Langschwert: %s" % A.modell(held))
	_ok(A.modell(wolf) == "Wolf", "Wolf hat Modell Wolf: %s" % A.modell(wolf))
	# Lücke 0,5 m: Held (1,1) nah, Wolf (0,4, schnell 9 Schritte) mittel
	var d := 0.5 + float(kh["vorn"]) + float(kw["vorn"])
	m.arena_punkte = {"hero": Vector2(0, 0), "w1": Vector2(d, 0)}
	_ok(A.abstand(m, held, wolf) == "nah", "Held sieht Wolf nah bei 0,5 m Lücke: %s" % A.abstand(m, held, wolf))
	_ok(A.abstand(m, wolf, held) == "mittel", "Wolf sieht Held mittel bei 0,5 m Lücke: %s" % A.abstand(m, wolf, held))
	# Lücke 6 m (2188.2, ohne Kerben weg_ohne_kerben_schritte): Held (normal 6 Schritte, 4,2 + 1,1 = 5,3 m) fern, Wolf (schnell 9,
	# 6,3 + 0,4 = 6,7 m) mittel
	d = 6.0 + float(kh["vorn"]) + float(kw["vorn"])
	m.arena_punkte = {"hero": Vector2(0, 0), "w1": Vector2(d, 0)}
	_ok(A.abstand(m, held, wolf) == "fern", "Held sieht Wolf fern bei 6 m: %s" % A.abstand(m, held, wolf))
	_ok(A.abstand(m, wolf, held) == "mittel", "Wolf sieht Held mittel bei 6 m: %s" % A.abstand(m, wolf, held))
	# gebunden je Zustand: kein Weg, aus Sicht des Gebundenen nie mittel
	for z: String in ["Griff", "Netz", "Liegen"]:
		wolf.gegriffen_von = "hero" if z == "Griff" else ""
		wolf.held = z == "Netz"
		wolf.prone = z == "Liegen"
		_ok(A.gebunden(wolf), "%s: gebunden" % z)
		_ok(A.abstand(m, wolf, held) == "fern", "%s: Wolf sieht Held bei 3 m fern (kein Weg): %s" % [z, A.abstand(m, wolf, held)])
	wolf.gegriffen_von = ""
	wolf.held = false
	wolf.prone = false
	_ok(not A.gebunden(wolf), "frei: nicht gebunden")
	print("BEFUND 2170: festgesaugter Egel hat im MARS keinen Zustand (mars.gd Fighter), gebunden() kennt ihn nicht")


func _ok(c: bool, t: String) -> void:
	faelle += 1
	if not c:
		_falsch(t)

extends SceneTree
## K1-117: Hoehlenlichter (raumlicht.gd) und Held-Fackel (fackel.gd) laufen in der Hoehle weich aus
## (light_specular == 0.0 wie hoehlenlicht.gd:537), waehrend Aussen- und andere Innenraeume unveraendert bleiben.

var fehler := 0

func _pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	# 1) Isolierte Pruefung Raumlicht.baue() mit hoehle=true vs hoehle=false
	var info_h := {
		"hoehle": true,
		"lichter": [
			{"art": "kamin", "pos": [1, 1, 1], "kraft": 0.6},
			{"art": "fackel", "pos": [2, 2, 1], "kraft": 0.6},
			{"art": "schein", "pos": [3, 3, 1], "kraft": 0.5, "farbe": "60E8D8"},
			{"art": "tageslicht", "pos": [4, 4, 3], "ziel": [4, 3, 0], "kraft": 0.7},
		],
	}
	var GebietMock := GDScript.new()
	GebietMock.source_code = "extends Node3D\nvar info: Dictionary = {}\n"
	GebietMock.reload()
	var geb_h := Node3D.new()
	geb_h.set_script(GebietMock)
	geb_h.set("info", info_h)
	var netz_h := Node3D.new()
	var rl_h: Raumlicht = Raumlicht.baue(geb_h, info_h, netz_h)
	var lichter_h: Array = rl_h.find_children("*", "Light3D", true, false)
	_pruefe(lichter_h.size() == 4, "Raumlicht Hoehle: 4 Lichter erzeugt (%d)" % lichter_h.size())
	_pruefe(lichter_h.all(func(l: Light3D) -> bool: return l.light_specular == 0.0), "Raumlicht Hoehle: alle Light3D haben light_specular == 0.0")

	var info_i := {
		"hoehle": false,
		"lichter": [
			{"art": "kamin", "pos": [1, 1, 1], "kraft": 0.6},
			{"art": "kerze", "pos": [2, 2, 1], "kraft": 0.5},
			{"art": "tageslicht", "pos": [4, 4, 3], "ziel": [4, 3, 0], "kraft": 0.7},
			{"art": "tuer", "pos": [5, 5, 2], "ziel": [5, 4, 0], "kraft": 0.5},
		],
	}
	var geb_i := Node3D.new()
	geb_i.set_script(GebietMock)
	geb_i.set("info", info_i)
	var netz_i := Node3D.new()
	var rl_i: Raumlicht = Raumlicht.baue(geb_i, info_i, netz_i)
	var lichter_i: Array = rl_i.find_children("*", "Light3D", true, false)
	_pruefe(lichter_i.size() == 4, "Raumlicht Innenraum: 4 Lichter erzeugt (%d)" % lichter_i.size())
	_pruefe(lichter_i.all(func(l: Light3D) -> bool: return is_equal_approx(l.light_specular, 0.5)), "Raumlicht Innenraum (nicht Hoehle): light_specular bleibt 0.5")

	for n in [rl_h, netz_h, geb_h, rl_i, netz_i, geb_i]:
		n.free()

	# 2) Isolierte Pruefung Fackel.an() mit Held (in_hoehle true/false) und neutralem Koerper
	var koerper_neu := Node3D.new()
	root.add_child(koerper_neu)
	var sk_neu := Skeleton3D.new()
	koerper_neu.add_child(sk_neu)
	var bi_neu := sk_neu.add_bone("foL-wrL")
	sk_neu.set_bone_rest(bi_neu, Transform3D(Basis.IDENTITY, Vector3.ZERO))
	sk_neu.reset_bone_poses()
	var f_neu := Fackel.an(sk_neu, "foL-wrL", Vector3.ZERO, Vector3.UP, koerper_neu)
	f_neu.licht.light_specular = 0.0
	f_neu.richte()
	_pruefe(f_neu.licht.light_specular == 0.0, "Fackel an fremdem Koerper (z.B. Kampfort) ueberschreibt light_specular nicht")
	koerper_neu.free()

	# 3) Echter Spiel-Durchlauf mit cave.bin / inn.bin falls vorhanden
	if not FileAccess.file_exists("res://daten/cave.bin"):
		print("K1_117_HOEHLE_GLANZ ohne Daten (nur Einheitentests), %d Fehler" % fehler)
		quit(1 if fehler > 0 else 0)
		return

	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.werte = BrsHeld.fuer_spiel("Probe", "Mensch", "Wachsoldat")
	spiel.werte.anlegen_nebenhand(Beute.fackel(-99))
	spiel.zustand.setze("cave_seen")
	spiel.zustand.setze(Geschichte.GATE_OPEN)

	spiel.betrete("cave", Vector2i(12, 3), "UP")
	for i in 4: await process_frame
	if spiel.herde: spiel.herde.aus = true

	var rl_cave: Raumlicht = spiel.gebiet.raumlicht
	_pruefe(rl_cave != null, "Hoehle hat Raumlicht")
	if rl_cave:
		var cave_lights: Array = rl_cave.find_children("*", "Light3D", true, false)
		_pruefe(cave_lights.size() >= 5, "Hoehle Raumlicht-Lampen vorhanden: %d" % cave_lights.size())
		_pruefe(cave_lights.all(func(l: Light3D) -> bool: return l.light_specular == 0.0), "Hoehle Raumlicht: alle Lampen (Fackel, Feuer, Pilze, Kristalle, Tageslicht) light_specular == 0.0")
		# Wandfackel entzuenden und danach erneut pruefen
		var alle_wf := Wandfackeln.an(spiel.karte)
		if not alle_wf.is_empty():
			Wandfackeln.entfache(spiel.gebiet, alle_wf[0], false)
			var cave_lights_nach: Array = rl_cave.find_children("*", "Light3D", true, false)
			_pruefe(cave_lights_nach.size() == cave_lights.size() + 1 and cave_lights_nach.all(func(l: Light3D) -> bool: return l.light_specular == 0.0), "Entzuendete Wandfackel in der Hoehle hat ebenfalls light_specular == 0.0")

	_pruefe(spiel.held != null and spiel.held.fackel != null and spiel.held.fackel.light_specular == 0.0, "Held-Fackel in der Hoehle hat light_specular == 0.0")

	# Gegenprobe Wald bei Nacht: Held-Fackel bleibt bei 0.5
	spiel.betrete("forest", Vector2i(10, 2), "DOWN")
	for i in 4: await process_frame
	if spiel.herde: spiel.herde.aus = true
	_pruefe(spiel.held != null and spiel.held.fackel != null and is_equal_approx(spiel.held.fackel.light_specular, 0.5), "Held-Fackel im Wald bleibt bei light_specular == 0.5")

	# Gegenprobe Innenraum (inn): Raumlichter bleiben bei 0.5
	if FileAccess.file_exists("res://daten/inn.bin"):
		spiel.betrete("inn", Vector2i(5, 5), "UP")
		for i in 4: await process_frame
		var rl_inn: Raumlicht = spiel.gebiet.raumlicht
		if rl_inn:
			var inn_lights: Array = rl_inn.find_children("*", "Light3D", true, false)
			_pruefe(inn_lights.size() >= 1 and inn_lights.all(func(l: Light3D) -> bool: return is_equal_approx(l.light_specular, 0.5)), "Gasthaus (inn): alle Raumlichter bleiben bei light_specular == 0.5")

	print("K1_117_HOEHLE_GLANZ %s, %d Fehler" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(1 if fehler > 0 else 0)

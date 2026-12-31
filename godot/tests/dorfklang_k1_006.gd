extends SceneTree
# K1-006 (Chef 31.12., 18:06): Die Fackeln im Dorf knistern, solange sie brennen, lauter zur Fackel hin; mehrere und ein Lagerfeuer
# daneben werden zusammen nicht lauter. Regen ist in jedem Haus gedämpft zu hören, in der Höhle und ohne Regen nicht. Geht über
# klang.gd _ortsklang wie im Spiel, auf den echten Karten, ohne Kaufmodelle (die Fackeln an den Pfosten des Schlagbaums gestellt).
# Aufruf: im Ordner godot mit -s res://tests/dorfklang_k1_006.gd -> „DORFKLANG_K1_006 0 Fehler“

var fehler := 0
var klang: Node
var held: Node3D
var welt: Node3D

func pruefe(ok: bool, was: String) -> void:
	if ok: return
	fehler += 1
	print("FEHLER ", was)

## [s] Sekunden Ortsklang, der Held auf Kachel [t]
func hoere(karte: Karte, t: Vector2i, s := 4.0) -> void:
	held.position = karte.kachel_pos(t)
	klang.ort(karte, held)
	for i in int(s * 10.0): klang._ortsklang(100.0)

func pegel(schleife: String) -> float:
	return float(klang._schleifen[schleife].v) if klang._schleifen.has(schleife) else 0.0

## Name der Aufnahme, die in der Schleife läuft (die Schleife spielt eine Kopie ohne Dateinamen, aber mit denselben Klangdaten)
func aufnahme(schleife: String) -> String:
	if not klang._schleifen.has(schleife): return ""
	for n: String in klang.liste["sfx"]:
		if not (n.begins_with("rain_") or n.begins_with("crackle_")): continue
		if klang._strom("sfx/" + n).packet_sequence == klang._schleifen[schleife].p.stream.packet_sequence: return n
	return "?"

func stelle_fackel(fx: DorfEffekte, t: Vector2i) -> void:
	var flamme := Node3D.new()
	var licht := OmniLight3D.new()
	licht.position = fx.gebiet.karte.kachel_pos(t) + Vector3(0.1, 1.6, 0.02)
	fx.add_child(flamme)
	fx.add_child(licht)
	fx.fackeln.append({"fx": flamme, "licht": licht, "ph": 0.0, "brennt": true})

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	klang = root.get_node_or_null("Klang")
	if klang == null:
		klang = preload("res://klang/klang.gd").new()
		klang.name = "Klang"
		root.add_child(klang)
	klang.effekte_an = true
	welt = Node3D.new()
	root.add_child(welt)
	held = Node3D.new()
	welt.add_child(held)
	fackeln()
	regen()
	Wetter.stand = 0.0
	welt.free()
	print("DORFKLANG_K1_006 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

func fackeln() -> void:
	var f: Dictionary = klang.umgebung["fackel"]
	var hoechst := float(f["hoechst"])
	var dorf := Karte.lade("village")
	var gebiet := Gebiet.new(dorf)
	var fx := DorfEffekte.new(gebiet)
	welt.add_child(fx)
	var pfosten: Array[Vector2i] = []
	for y in dorf.hoehe:
		for x in dorf.breite:
			var t := Vector2i(x, y)
			if dorf.zeichen(t) == "x" and "z" in [dorf.zeichen(t + Vector2i.LEFT), dorf.zeichen(t + Vector2i.RIGHT)]: pfosten.append(t)
	pruefe(pfosten.size() == 2, "zwei Pfosten am Schlagbaum: %s" % [pfosten])
	var vorn := pfosten[0] + Vector2i(1, 1)      # auf dem Weg vor dem linken Pfosten
	stelle_fackel(fx, pfosten[0])
	fx.nacht(1.0)
	hoere(dorf, vorn)
	var eine := pegel("fackel")
	pruefe(eine > hoechst * 0.8 and eine <= hoechst, "brennende Fackel nah: Pegel %.3f, höchstens %.2f" % [eine, hoechst])
	pruefe(aufnahme("fackel").begins_with("crackle_"), "Fackel klingt nach %s" % aufnahme("fackel"))
	hoere(dorf, vorn + Vector2i(0, 1))
	var weiter := pegel("fackel")
	pruefe(weiter > 0.0 and weiter < eine, "nicht leiser mit der Entfernung: %.3f gegen %.3f" % [weiter, eine])
	hoere(dorf, vorn + Vector2i(0, 6))
	pruefe(pegel("fackel") == 0.0, "Fackel aus der Ferne: %.3f" % pegel("fackel"))
	hoere(dorf, vorn)
	fx.nacht(0.0)
	hoere(dorf, vorn)
	pruefe(pegel("fackel") == 0.0, "gelöschte Fackel: %.3f" % pegel("fackel"))
	fx.nacht(1.0)
	hoere(dorf, vorn)
	pruefe(is_equal_approx(pegel("fackel"), eine), "abends angezündet, während der Held dasteht: %.3f" % pegel("fackel"))
	stelle_fackel(fx, pfosten[1])
	stelle_fackel(fx, pfosten[0])
	hoere(dorf, vorn)
	pruefe(is_equal_approx(pegel("fackel"), eine), "drei nahe Fackeln lauter als eine: %.3f gegen %.3f" % [pegel("fackel"), eine])
	klang._feuer_bei = vorn                       # ein Lagerfeuer daneben (im Dorf steht heute keins)
	klang._feuer_weit = 1.0
	hoere(dorf, vorn)
	pruefe(pegel("feuer") > hoechst and pegel("fackel") == 0.0, "Fackel und Lagerfeuer zusammen: %.3f und %.3f" % [pegel("fackel"), pegel("feuer")])
	klang._feuer_weit = null
	hoere(dorf, vorn)
	klang.effekte_an = false
	hoere(dorf, vorn, 0.2)
	pruefe(pegel("fackel") == 0.0, "Fackel trotz „Effekte aus“")
	klang.effekte_an = true
	print("DORFKLANG_K1_006 Fackel: nah %.3f, eine Kachel weiter %.3f" % [eine, weiter])
	fx.free()
	gebiet.free()

func regen() -> void:
	var dorf := Karte.lade("village")
	Wetter.stand = 1.0
	hoere(dorf, Vector2i(17, 8))
	var draussen := pegel("regen")
	pruefe(draussen > 0.0 and aufnahme("regen").trim_prefix("rain_").is_valid_int(), "Regen draußen: %s %.3f" % [aufnahme("regen"), draussen])
	for id in ["inn", "shop", "elder", "temple"]:
		var haus := Karte.lade(id)
		var t := Vector2i(haus.breite / 2, haus.hoehe / 2)
		Wetter.stand = 1.0
		hoere(haus, t, 0.1)
		var erst := pegel("regen")
		hoere(haus, t)
		var drin := pegel("regen")
		pruefe(drin > 0.0 and drin <= draussen and aufnahme("regen").begins_with("rain_indoor_"), "%s: Regen gedämpft: %s %.3f" % [id, aufnahme("regen"), drin])
		pruefe(erst > 0.0 and erst < drin * 0.25, "%s: Regen setzt hart ein: %.3f von %.3f" % [id, erst, drin])
		klang.effekte_an = false
		hoere(haus, t, 0.2)
		pruefe(pegel("regen") == 0.0, "%s: Regen trotz „Effekte aus“" % id)
		klang.effekte_an = true
		Wetter.stand = 0.0
		hoere(haus, t)
		pruefe(pegel("regen") == 0.0, "%s: Regen, obwohl es draußen trocken ist: %.3f" % [id, pegel("regen")])
	Wetter.stand = 1.0
	hoere(Karte.lade("cave"), Vector2i(11, 14))
	pruefe(pegel("regen") == 0.0, "Regen in der Höhle: %.3f" % pegel("regen"))
	Wetter.stand = 0.0
	hoere(dorf, Vector2i(17, 8))
	pruefe(pegel("regen") == 0.0, "Regen ohne Regen: %.3f" % pegel("regen"))
	print("DORFKLANG_K1_006 Regen: draußen %.3f" % draussen)

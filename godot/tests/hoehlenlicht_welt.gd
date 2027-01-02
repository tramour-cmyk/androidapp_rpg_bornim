extends SceneTree
# Chef 01.01., 19:25 (K1-132): „wenn der Held kein Licht mitnimmt, dann steht er in einer Höhle … im Dunkeln … Wenn ich die Fackel an der
# Wand nicht entzünde, dann stehe ich in der Kampfarena bitte auch im Dunkeln“, „die Fackeln sollen halt auch nicht heller sein, als sie
# draußen hell sind“. Im Gang: ohne Licht, Leuchtfunke, Handfackel, Wandfackel aus und an; dazu jede Kachel der Höhle und der Ausgang
# nachts. Gemessen an den Lichtern des fertigen Orts, ohne Bild. Aufruf im Ordner godot: -s res://tests/hoehlenlicht_welt.gd; es gilt
# die Zeile HOEHLENLICHTWELT.

const KampfortS = preload("res://kampf/kampfort.gd")
const Arena = preload("res://regeln/arena.gd")
const EPS := 0.001

var fehler := 0

func _initialize() -> void: _alles.call_deferred()

func _pruef(was: String, gut: bool, info := "") -> void:
	print(("gut " if gut else "FALSCH ") + was + ("" if info == "" else ": " + info))
	if not gut: fehler += 1

func _bau(platz: String, flaggen: Dictionary, lage = null, zeit := "tag") -> Node3D:
	var k = KampfortS.new()
	k.ort = "hoehle"
	k.platz = platz
	k.flaggen = flaggen
	k.tageszeit = zeit
	k.set("lichtlage", lage)
	root.add_child(k)
	k._build_cave()
	var sonne := DirectionalLight3D.new()
	k.add_child(sonne)
	var env := Environment.new()
	Hoehlenlicht.baue(k, env, sonne)
	k.set_meta("rest", env.ambient_light_color * env.ambient_light_energy)
	return k

func _in(x: float, g: Array) -> bool: return x >= float(g[0]) - EPS and x <= float(g[1]) + EPS

func _lichter(k: Node3D) -> Array: return k.forest.find_children("*", "Light3D", true, false)

func _alles() -> void:
	if not FileAccess.file_exists("res://kampf/daten/kampfort-hoehle-gang.bin") or not FileAccess.file_exists("res://daten/cave-info.json"):
		print("HOEHLENLICHTWELT ohne Daten, 0 Fehler")
		quit(0)
		return
	var fackel := Wandfackeln.daten()
	# ohne Licht: kein einziges Licht im Gang, nur der Rest der Welt; die dunkle Fackel hängt als Halter da
	var k := _bau("gang", {})
	_pruef("Gang ohne Licht: kein Licht im Kampf", _lichter(k).is_empty(), "%d Lichter" % _lichter(k).size())
	_pruef("Gang ohne Licht: der dunkle Halter hängt, keine Flamme", k.forest.get_node("Hoehlenlicht").get_children().filter(func(n: Node) -> bool: return String(n.name).begins_with("Halter")).size() == 1 and k.forest.get_node("Hoehlenlicht")._wand_flammen.is_empty())
	var l := Licht.new()
	var rest: Color = k.get_meta("rest")
	var welt_rest := l.hoehle_farbe * l.hoehle_umgebung * Licht.HOEHLE_BELICHTUNG
	l.free()
	_pruef("Gang ohne Licht: nicht heller als der Rest der Welt", rest.r <= welt_rest.r + EPS and rest.g <= welt_rest.g + EPS and rest.b <= welt_rest.b + EPS, "%s gegen %s" % [rest, welt_rest])
	# Leuchtfunke und Handfackel: das Licht der Welt, nicht mehr
	var funke := Funke.neu(k, k)
	var hand := Node3D.new()
	var f := Fackel.new()
	f.kraft = 2.2
	Fackel.teile(f)
	hand.add_child(f)
	k.add_child(hand)
	var hell := Licht.HOEHLE_BELICHTUNG
	# hoehlenlicht.gd richtet beide erst nach dem Einhängen (call_deferred); gleich danach gemessen, denn ohne Kampf räumt sich der Ort am Bildende weg
	var gemessen := {}
	(func() -> void: gemessen.merge({"funke": funke.grund, "reich": funke.licht.omni_range, "abfall": funke.licht.omni_attenuation, "hand": f.kraft})).call_deferred()
	while gemessen.is_empty(): await process_frame
	# beide Richtungen: am Boden 1 und 2,25 m vom Helden nicht heller als in der Welt und nicht viel dunkler (daten/hoehlenlicht.json
	# welt.grenzen, am fertigen Bild bestimmt)
	var grenzen: Dictionary = Hoehlenlicht.daten()["welt"].get("grenzen", {"funke": [1.0, 1.0], "handfackel": [1.0, 1.0], "tageslicht": [1.0, 1.0]})
	var fd := Funke.daten()
	_pruef("Leuchtfunke reicht so weit wie in der Welt", is_equal_approx(gemessen["reich"], float(fd["reichweite"])))
	for m: float in [1.0, 2.25]:
		var weg := Vector2(m, float(fd["hoehe_draussen"])).length()
		var anteil: float = gemessen["funke"] * pow(weg, -gemessen["abfall"]) / (float(fd["staerke"]) * hell * pow(weg, -float(fd["abfall"])))
		_pruef("Leuchtfunke, Boden bei %.2f m: weder heller noch viel dunkler als die Welt" % m, _in(anteil, grenzen["funke"]), "%.2f" % anteil)
	_pruef("Handfackel: weder heller noch viel dunkler als die Welt", _in(gemessen["hand"] / (2.2 * hell), grenzen["handfackel"]), "%.2f" % (gemessen["hand"] / (2.2 * hell)))
	if is_instance_valid(k): k.free()
	# Wandfackel an: genau ein Licht, das der Welt
	k = _bau("gang", {"wandfackel_gang": true})
	var an := _lichter(k)
	# Tageslicht: der Lichtfleck liegt so weit vom Startplatz des Helden wie in der Welt von ihm, und er ist weder heller noch viel dunkler
	var start: Array = Arena.w()["start_je_platz"]["PARTY:vorn:allein"]
	for o: Array in [["eingang", 10, 17], ["halle", 15, 9]]:
		var lage := Hoehlenlicht.lage(Karte.lade("cave"), Vector2i(o[1], o[2]))
		var t := _bau(o[0], {}, lage)
		var strahlen := _lichter(t).filter(func(x: Light3D) -> bool: return x is SpotLight3D)
		_pruef("%s: das Tageslicht der Welt ist da" % o[0], strahlen.size() == 1, str(strahlen.size()))
		for x: SpotLight3D in strahlen:
			var q: Dictionary = lage.filter(func(y: Dictionary) -> bool: return y["art"] == x.get_meta("welt"))[0]
			var fleck := x.position - x.basis.z * (x.position.y / x.basis.z.y)
			var ab := Vector2(fleck.x - start[0], fleck.z - start[1]).length()
			_pruef("%s: Lichtfleck so weit vom Helden wie in der Welt" % o[0], absf(ab - float(q["weit"])) < 0.05, "%.2f statt %.2f m" % [ab, q["weit"]])
			var w := Raumlicht.new()
			w.licht(q["licht"])
			w.nacht(0.0)
			var hin := Raumlicht.gpos(q["licht"]["pos"]) - Raumlicht.gpos(q["licht"]["ziel"])
			# am Boden: flacher Einfall gibt weniger Licht auf die Fläche
			var anteil: float = x.light_energy * x.basis.z.y / (w.find_children("*", "SpotLight3D", true, false)[0].light_energy * hell * hin.normalized().y)
			_pruef("%s: Tageslicht am Boden weder heller noch viel dunkler" % o[0], _in(anteil, grenzen["tageslicht"]), "%.2f" % anteil)
			w.free()
		t.free()
	_pruef("Gang, Wandfackel an: genau ein Licht", an.size() == 1, "%d" % an.size())
	if an.size() == 1:
		var r := Raumlicht.new()
		r.licht({"art": "fackel", "pos": [0, 0, 0], "reich": fackel["licht"]["reich"], "kraft": fackel["licht"]["kraft"]})
		var w: OmniLight3D = r.feuer[0][0]
		_pruef("Wandfackel nicht heller als in der Welt", an[0].light_energy > 0.0 and an[0].light_energy <= w.light_energy * hell + EPS, "%.2f gegen %.2f" % [an[0].light_energy, w.light_energy * hell])
		_pruef("Wandfackel reicht so weit wie in der Welt", is_equal_approx(an[0].omni_range, w.omni_range) and is_equal_approx(an[0].omni_attenuation, w.omni_attenuation) and an[0].light_color == w.light_color)
		r.free()
	k.free()
	# der Ausgang ist nachts dunkler als am Tag
	var tag_nacht := []
	for zeit: String in ["tag", "nacht"]:
		k = _bau("eingang", {}, null, zeit)
		tag_nacht.append(_lichter(k).reduce(func(s: float, x: Light3D) -> float: return s + x.light_energy, 0.0))
		k.free()
	_pruef("Ausgang nachts dunkler", tag_nacht[1] < tag_nacht[0], "%s" % [tag_nacht])
	# von jeder begehbaren Kachel aus: jede Quelle steht wirklich in der Welt, alle Wandfackeln an oder aus ändert nur Wandfackeln
	if Hoehlenlicht.new().has_method("_belege"):
		for flaggen: Dictionary in [{}, {"wandfackel_gang": true, "wandfackel_teich": true}]:
			var karte := Karte.lade("cave", flaggen)
			var orte := {}
			var zu_viel := []
			var dunkle_an := []     # Wandfackeln, die brennen, obwohl der Held sie nicht angezündet hat
			var fackel_abweich := []     # K1-164: Felder, auf denen brennende oder dunkle Fackeln im Kampf und in der Welt abweichen
			var felder := 0
			for y in karte.hoehe:
				for x in karte.breite:
					var t := Vector2i(x, y)
					if not karte.begehbar(t): continue
					felder += 1
					var platz: String = KampfortS.hoehlenplatz_fuer(karte, t)
					var welt_lage: Array = Hoehlenlicht.lage(karte, t)
					var h := Hoehlenlicht.new()
					h.ort = Hoehlenlicht.daten()["orte"][platz]
					h._belege(welt_lage)
					var welt_an := welt_lage.filter(func(q: Dictionary) -> bool: return q["art"] == "fackel" and q["an"]).size()
					var welt_dunkel := welt_lage.filter(func(q: Dictionary) -> bool: return q["art"] == "fackel" and not q["an"]).size()
					var kampf_an := h.belegt.filter(func(b: Array) -> bool: return b[1]["art"] == "fackel" and b[1]["an"]).size()
					var kampf_dunkel := h.belegt.filter(func(b: Array) -> bool: return b[1]["art"] == "fackel" and not b[1]["an"]).size()
					if welt_an != kampf_an or welt_dunkel != kampf_dunkel:
						fackel_abweich.append("%s %d/%d (Welt %d/%d, Kampf %d/%d)" % [platz, x, y, welt_an, welt_dunkel, kampf_an, kampf_dunkel])
					var arten := h.belegt.filter(func(b: Array) -> bool: return b[1]["an"]).map(func(b: Array) -> String: return b[1]["art"])
					if arten.size() + 2 > 8: zu_viel.append(t)
					if flaggen.is_empty() and h.belegt.any(func(b: Array) -> bool: return b[1]["an"] and b[1]["art"] == "fackel" and not b[1]["licht"].has("pos")): dunkle_an.append(t)
					for a: String in arten: orte[platz + " " + a] = orte.get(platz + " " + a, 0) + 1
					if arten.is_empty(): orte[platz + " dunkel"] = orte.get(platz + " dunkel", 0) + 1
					h.free()
			print("Kacheln je Ort und Licht, Wandfackeln %s (%d Felder): %s" % ["an" if flaggen.size() else "aus", felder, orte])
			_pruef("überall höchstens acht Punktlichter", zu_viel.is_empty(), str(zu_viel))
			_pruef("keine Wandfackel brennt, die der Held nicht angezündet hat", dunkle_an.is_empty(), str(dunkle_an))
			_pruef("überall gleich viele brennende und dunkle Fackeln im Kampf wie in der Welt (%d Felder)" % felder, fackel_abweich.is_empty(), str(fackel_abweich))
			_pruef("Lager immer mit dem Lagerfeuer", orte.get("lager kamin", 0) > 0 and not orte.has("lager dunkel"))
	# K1-164: Kroggs Lager am Rand (11/13): dunkler Halter ohne Licht, brennende Fackel mit Licht wie in der Welt; Mitte (16/14) ohne Halter
	var kl := _bau("lager", {}, Hoehlenlicht.lage(Karte.lade("cave", {}), Vector2i(11, 13)))
	var kl_h: Hoehlenlicht = kl.forest.get_node("Hoehlenlicht")
	_pruef("Lager 11/13, Wandfackel aus: genau das Lagerfeuer, dunkler Halter ohne Flamme", _lichter(kl).size() == 1 and kl_h.get_children().filter(func(n: Node) -> bool: return String(n.name).begins_with("Halter")).size() == 1 and kl_h._wand_flammen.is_empty(), "%d Lichter" % _lichter(kl).size())
	kl.free()
	kl = _bau("lager", {"wandfackel_gang": true, "wandfackel_teich": true}, Hoehlenlicht.lage(Karte.lade("cave", {"wandfackel_gang": true, "wandfackel_teich": true}), Vector2i(11, 13)))
	kl_h = kl.forest.get_node("Hoehlenlicht")
	var kl_fackel := _lichter(kl).filter(func(x: Light3D) -> bool: return String(x.get_meta("welt", "")) == "fackel")
	var rl := Raumlicht.new()
	rl.licht({"art": "fackel", "pos": [0, 0, 0], "reich": fackel["licht"]["reich"], "kraft": fackel["licht"]["kraft"]})
	var wf: OmniLight3D = rl.feuer[0][0]
	_pruef("Lager 11/13, Wandfackel an: Lagerfeuer und Wandfackel, Halter mit Flamme", _lichter(kl).size() == 2 and kl_fackel.size() == 1 and kl_h.get_children().filter(func(n: Node) -> bool: return String(n.name).begins_with("Halter")).size() == 1 and kl_h._wand_flammen.size() == 1, "%d Lichter" % _lichter(kl).size())
	if kl_fackel.size() == 1:
		_pruef("Lager 11/13, Wandfackel nicht heller als in der Welt", kl_fackel[0].light_energy > 0.0 and kl_fackel[0].light_energy <= wf.light_energy * hell + EPS, "%.2f gegen %.2f" % [kl_fackel[0].light_energy, wf.light_energy * hell])
	rl.free()
	kl.free()
	kl = _bau("lager", {"wandfackel_gang": true, "wandfackel_teich": true}, Hoehlenlicht.lage(Karte.lade("cave", {"wandfackel_gang": true, "wandfackel_teich": true}), Vector2i(16, 14)))
	kl_h = kl.forest.get_node("Hoehlenlicht")
	_pruef("Lager 16/14 (Mitte): kein Fackelhalter und keine Wandfackel-Flamme", kl_h.get_children().filter(func(n: Node) -> bool: return String(n.name).begins_with("Halter")).is_empty() and kl_h._wand_flammen.is_empty())
	kl.free()
	# die Welt übergibt ihre Lichtlage beim Kampfbeginn
	_pruef("spiel.gd übergibt die Lichtlage", FileAccess.get_file_as_string("res://skripte/spiel.gd").contains('lage["licht"] = Hoehlenlicht.lage(karte, held.kachel)') and FileAccess.get_file_as_string("res://kampf/aufruf.gd").contains('kampf.lichtlage = lage.get("licht")'))
	print("HOEHLENLICHTWELT %s, %d Fehler" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(1 if fehler else 0)

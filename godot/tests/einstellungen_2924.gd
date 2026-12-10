extends SceneTree
# 292.4 (Chef 10.12., 10:22: im Spiel „mit dem Regler die Musik runtergedreht oder die Gesamtlautstärke auf 0, dann kriege ich das auch
# nicht mehr eingeschaltet“): das Hauptmenü hat „Einstellungen“; dort stehen die Regler Gesamt, Musik, Effekte (und Helligkeit), und ein
# Regler über 0 macht wieder hörbar. Aufruf: im Ordner godot mit -s res://tests/einstellungen_2924.gd -> „EINSTELLUNGEN2924 n Fehler“.
# Der Klangstand vorher wird am Ende wiederhergestellt.

const KlangS = preload("res://klang/klang.gd")

var fehler := 0

func _initialize() -> void:
	_alles.call_deferred()

func _pruef(was: String, gut: bool, info := "") -> void:
	print(("gut " if gut else "FEHLER ") + was + ("" if info == "" else ": " + info))
	if not gut: fehler += 1

func _db(bus: String) -> float:
	return AudioServer.get_bus_volume_db(AudioServer.get_bus_index(bus))

func _alles() -> void:
	var k = get_root().get_node_or_null("Klang")
	if k == null:
		k = KlangS.new()
		k.name = "Klang"
		root.add_child(k)
	await process_frame
	var vorher: Dictionary = k.lautstaerke.duplicate()
	var an := [k.musik_an, k.effekte_an]
	k.stelle("all", 0)
	k.stelle("music", 0)
	_pruef("Ausgangslage: Gesamt und Musik auf 0, stumm", _db("Musik") < -70.0, "%.0f dB" % _db("Musik"))
	Hauptmenue.vorspann_gezeigt = true
	var hm := Hauptmenue.new(null)
	root.add_child(hm)
	await process_frame
	var knoepfe := hm.find_children("*", "Button", true, false).filter(func(b): return (b as Button).text == "EINSTELLUNGEN" or (b as Button).text == "SETTINGS")
	_pruef("Knopf „Einstellungen“ im Hauptmenü", knoepfe.size() == 1, str(knoepfe.size()))
	if knoepfe.size() == 1:
		(knoepfe[0] as Button).pressed.emit()
		await process_frame
	var regler := hm.find_children("*", "VBoxContainer", true, false).filter(func(r): return r is Menue.Regler)
	_pruef("vier Regler: Gesamt, Musik, Effekte, Helligkeit", regler.size() == 4, str(regler.size()))
	if regler.size() == 4:
		(regler[0] as Menue.Regler).aendert.call(50)
		(regler[1] as Menue.Regler).aendert.call(50)
		_pruef("Gesamt und Musik wieder über 0: Musik hörbar", k.musik_an and k.lautstaerke["all"] == 50 and k.lautstaerke["music"] == 50 and _db("Musik") > -70.0, "%.0f dB" % _db("Musik"))
	# Stand von vorher
	for r in vorher: k.stelle(r, int(vorher[r]))
	if k.musik_an != an[0]: k.schalte("music")
	if k.effekte_an != an[1]: k.schalte("fx")
	print("EINSTELLUNGEN2924 %d Fehler" % fehler)
	quit(1 if fehler else 0)

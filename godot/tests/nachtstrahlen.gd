extends SceneTree
# Goldene Lichtstrahlen im Waldkampf (Chef 28.12., 21:16): am Tag zwei wie bisher, abends schwächer mit weniger Staub, nachts keine.
# Aufruf: im Ordner godot mit -s res://tests/nachtstrahlen.gd; massgeblich ist die Zeile NACHTSTRAHLEN.

const KampfortS = preload("res://kampf/kampfort.gd")

var fehler := 0

func _initialize() -> void:
	_alles.call_deferred()

func _pruef(was: String, gut: bool, info := "") -> void:
	print(("gut " if gut else "FALSCH ") + was + ("" if info == "" else ": " + info))
	if not gut: fehler += 1

func _stand(zeit: String) -> Dictionary:
	var k = KampfortS.new()
	k.tageszeit = zeit
	root.add_child(k)     # ohne Kampf: _ready gibt ohne MARS gleich auf
	k.forest = Node3D.new()
	k.add_child(k.forest)
	k._lichtung_806()
	var aus := {"zahl": 0, "licht": 0.0, "staub": 0.0}
	for fx: Node in k.forest.get_children():
		if fx.get_node_or_null("Shaft") == null: continue
		aus["zahl"] += 1
		aus["licht"] = ((fx.get_node("Shaft") as MeshInstance3D).material_override as ShaderMaterial).get_shader_parameter("emission_energy")
		for p: GPUParticles3D in fx.find_children("*", "GPUParticles3D", true, false): aus["staub"] = p.amount_ratio
	k.free()
	return aus

func _alles() -> void:
	var paket := KampfEffekte.da_staub()
	var tag := _stand("tag")
	var abend := _stand("abend")
	var nacht := _stand("nacht")
	print("Paket %s, Tag %s, Abend %s, Nacht %s" % [paket, tag, abend, nacht])
	_pruef("nachts keine Strahlen", nacht["zahl"] == 0)
	_pruef("am Tag zwei Strahlen, volles Licht und voller Staub", not paket or (tag["zahl"] == 2 and is_equal_approx(tag["licht"], 0.14) and is_equal_approx(tag["staub"], 1.0)))
	_pruef("abends dazwischen", not paket or (abend["zahl"] == 2 and abend["licht"] > 0.0 and abend["licht"] < tag["licht"] and abend["staub"] > 0.0 and abend["staub"] < tag["staub"]))
	print("NACHTSTRAHLEN %s%s, %d Fehler" % ["gut" if fehler == 0 else "FEHLER", "" if paket else " ohne Paket", fehler])
	quit(1 if fehler else 0)

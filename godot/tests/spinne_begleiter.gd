extends SceneTree
# Tiefwaldspinne (Testbuild 336.9; Chef 31.12., 14:35, Daumen): mit Söldner kämpft eine Riesenspinne an ihrer Seite, allein nicht.
# Echter Kampf über Aufruf.starte: Gegner, Namen, unveränderte Werte beider Spinnen, eigener Platz im Kampfort und im Bild, beide kommen zum Zug.
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/spinne_begleiter.gd   -> „SPINNE_BEGLEITER 0 Fehler“
const Aufruf = preload("res://kampf/aufruf.gd")
const Arena = preload("res://regeln/arena.gd")

var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func ok(gut: bool, was: String) -> void:
	if not gut: fehler += 1
	print("%s %s" % ["gut" if gut else "FEHLER", was])


func _kampf(gegner: String, mit: bool, saat: int) -> Node:
	var a := Aufruf.new()
	root.add_child(a)
	var s: Variant = Testmodus.probeheld("Wachsoldat", 5) if mit else null
	ok(a.starte(gegner, Testmodus.probeheld("Zauberlehrling", 5), s, "wald", "tag", 2, -1, -1, saat), "%s %s beginnt" % [gegner, "mit Söldner" if mit else "allein"])
	return a


## Wert ohne das gewürfelte Merkmal des Tiers (mars.gd _merkmal_ziehen)
func _ohne(b: Dictionary, w: String) -> float:
	return float(b[w]) / float((b.get("merkmal_fak", {}) as Dictionary).get(w, 1.0))


func _gegner(a: Node) -> Array:
	return a.kampf.mars.all.filter(func(f: Variant) -> bool: return f.side == "FOES")


func _lauf() -> void:
	var a := _kampf("SPINNE", true, 7)
	ok(_gegner(a).size() == 1, "die Riesenspinne allein bekommt keine zweite")
	var klein: Dictionary = _gegner(a)[0].b.duplicate()
	a.queue_free()
	await process_frame
	for saat: int in [7, 8, 9]:
		a = _kampf("SPINNE2", false, saat)
		var allein: Array = _gegner(a)
		ok(allein.map(func(f: Variant) -> String: return f.monster.id) == ["great_spider"], "allein: nur die Tiefwaldspinne")
		var leben: int = allein[0].max_hp
		var werte: Dictionary = allein[0].b.duplicate()
		a.queue_free()
		await process_frame
		a = _kampf("SPINNE2", true, saat)
		var kf: Variant = a.kampf
		var g: Array = _gegner(a)
		ok(g.map(func(f: Variant) -> String: return f.monster.id) == ["great_spider", "giant_spider"], "mit Söldner: Tiefwaldspinne und Riesenspinne")
		ok(g[0].max_hp == leben, "gleicher Würfel, gleiches Leben der Tiefwaldspinne: %d und %d" % [leben, g[0].max_hp])
		for w: String in ["ruestung", "schaden", "angriff", "abwehr"]:
			ok(is_equal_approx(_ohne(g[0].b, w), _ohne(werte, w)) and is_equal_approx(_ohne(g[1].b, w), _ohne(klein, w)), "%s beider Spinnen wie sonst (%s und %s)" % [w, g[0].b[w], g[1].b[w]])
		ok(g[0].monster.de != g[1].monster.de, "Namen: %s, %s" % [g[0].monster.de, g[1].monster.de])
		for i in 1200:
			await process_frame
			if kf.ui.kerbe != null and kf.ui.kerbe.waehlender() != null and kf.beats.is_empty() and not kf.verhuellt: break
		var d: float = Arena.punkt(kf.mars, g[0]).distance_to(Arena.punkt(kf.mars, g[1]))
		var soll: float = Arena.umriss(g[0]) + Arena.umriss(g[1])
		ok(d >= soll, "Abstand der zwei Spinnen %.2f m, mindestens %.2f m" % [d, soll])
		ok(kf.figures.has(g[0].id) and kf.figures.has(g[1].id) and kf.figures[g[1].id].visible, "beide stehen im Bild")
		a.queue_free()
		await process_frame
	print("SPINNE_BEGLEITER %d Fehler" % fehler)
	quit(1 if fehler else 0)

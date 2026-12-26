# Schadensart ohne Wert vor dem Treffer (Bello 25.12.; Bericht ergebnisse/faktoren/feste-saat/skriptfehler-mars-3389.md): Arkanpfeil
# hat in werte.json „typ“: null (ohne Schadensart). mars.gd _vor_treffer las die Art beim Zombie trotzdem als Text; jeder Treffer mit
# Arkanpfeil auf einen Zombie gab einen Skriptfehler („Invalid call 'String' constructor“). Jetzt fragt die Zeile zuerst nach null,
# wie _schwaeche und _gegenwirkung daneben.
#  1. Zombie, Art null: kein Skriptfehler, der Zombie darf wieder aufstehen (kein_zaeh bleibt falsch).
#  2. Zombie, Feuer und Licht: er steht nicht wieder auf (kein_zaeh wahr), wie zuvor.
#  3. Zombie, Wucht: kein_zaeh bleibt falsch, wie zuvor.
#  4. Arkanpfeil hat in den Werten wirklich keine Schadensart (sonst prüft 1. nichts mehr aus dem Spiel).
# Die Fehler zählt ein eigener Logger (OS.add_logger): ein Skriptfehler bricht nur die eine Funktion ab, der Test liefe sonst grün.
# Run: godot --headless --path godot -s res://tests/vor_treffer_typ.gd   (Exit 0 = alles gut)
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const BrsKampf = preload("res://regeln/brs_kampf.gd")
const ZOMBIE := "zombie"
const ZAUBER := "Arkanpfeil"

class Zaehler extends Logger:
	var fehler := 0
	func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String, _editor_notify: bool,
			_error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		fehler += 1

var falsch := 0
var gut := 0


func ok(was: String, bed: bool, wie: String) -> void:
	if bed:
		gut += 1
		print("gut %s: %s" % [was, wie])
	else:
		falsch += 1
		print("FALSCH %s: %s" % [was, wie])


func _initialize() -> void:
	var tab: Dictionary = Tabellen.lade()
	var mo := {}
	for x in tab.monsters:
		if String(x.id) == ZOMBIE:
			mo = (x as Dictionary).duplicate(true)
	if mo.is_empty():
		print("FALSCH kein Monster %s in den Tabellen" % ZOMBIE)
		quit(1)
		return
	var z := Mars.monster_fighter("g0", Vector2i(0, 0), mo, 999)
	var vorn := Mars.monster_fighter("p0", Vector2i(0, 0), mo.duplicate(true), 999)     # der Kampf braucht jemanden auf der Seite des Helden
	vorn.side = "PARTY"
	var m := Mars.new([vorn], [z], tab, Wuerfel.new(7), Wuerfel.new(8), 0, false, "NORMAL")
	var log := Zaehler.new()
	OS.add_logger(log)
	m._vor_treffer(z, null)
	OS.remove_logger(log)
	ok("Zombie ohne Schadensart", log.fehler == 0 and not z.kein_zaeh, "%d Skriptfehler, kein_zaeh %s" % [log.fehler, z.kein_zaeh])
	m._vor_treffer(z, "wucht")
	ok("Zombie, Wucht", not z.kein_zaeh, "kein_zaeh %s" % z.kein_zaeh)
	for typ: String in ["feuer", "licht"]:
		z.kein_zaeh = false
		m._vor_treffer(z, typ)
		ok("Zombie, " + typ, z.kein_zaeh, "kein_zaeh %s" % z.kein_zaeh)
	var d: Dictionary = BrsKampf.w()["zauber"][ZAUBER]
	ok(ZAUBER + " ohne Schadensart in den Werten", d.has("typ") and d["typ"] == null, "typ %s" % [d.get("typ", "fehlt")])
	print("VORTREFFERTYP %d gut, %d falsch" % [gut, falsch])
	quit(1 if falsch > 0 else 0)

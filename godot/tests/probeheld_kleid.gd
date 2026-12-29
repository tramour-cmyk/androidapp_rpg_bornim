# Held und Söldner der Kampfproben (kampf/probe.gd) tragen die Startausrüstung ihrer Herkunft wie im Spiel, nicht die ganze Tracht mit
# altem Umhang (Chef 29.12., 14:03); wer mit einem Umhang beginnt, trägt den Rücken-Umhang (umhang.gd). Werte des Blatts bleiben gleich.
# Aufruf: godot --headless --path godot -s res://tests/probeheld_kleid.gd -> "PROBEHELDKLEID 0 Fehler"
extends SceneTree

const Probe = preload("res://kampf/probe.gd")

var fehler := 0

func _initialize() -> void: _lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	if ok: return
	fehler += 1
	print("FEHLER ", was)

func _lauf() -> void:
	var modelle := not HeldFigur.lade_info().is_empty()
	if not modelle and OS.get_environment("KERNTEST") != "1": pruefe(false, "die gebauten Modelle fehlen")
	var mit := 0
	for kl: String in Probe.CLASSES:
		var p := Probe.new()
		root.add_child(p)
		p.hero_cls = kl
		p.merc_cls = kl
		p._start(7)
		for i in 3: await process_frame
		for id: String in ["hero", "merc"]:
			var wer := "%s %s" % [kl, id]
			var f = p.fight.mars.find(id)
			var blatt: Dictionary = p.tables.probe[kl][id].hero
			var start: Array = BrsHeld.welt()["start"][String(blatt["herkunft"])]
			var kleid: Dictionary = f.hero.get("kleid", {})
			for platz: String in HeldFigur.KLEID_PLAETZE:
				var soll := start.filter(func(b: String) -> bool: return String(BrsHeld.daten()["grundformen"][b]["slot"]) == platz)
				var ist: Array = [kleid[platz]["base"]] if kleid.get(platz) is Dictionary else []
				pruefe(ist == soll, "%s %s: trägt %s statt %s" % [wer, platz, ist, soll])
			var rest: Dictionary = f.hero.duplicate()
			rest.erase("kleid")
			pruefe(rest == blatt and not blatt.has("kleid"), wer + ": das Blatt hat andere Werte als die Tabelle")
			var sk := Gebiet.finde(p.fig_of(id).model, "Skeleton3D") as Skeleton3D if modelle else null
			if sk == null:
				pruefe(not modelle, wer + ": keine Figur")
				continue
			var alt := sk.find_children("Kleid_CLOAK*", "MeshInstance3D", true, false).filter(func(m: MeshInstance3D) -> bool: return m.visible)
			pruefe(alt.is_empty(), wer + ": alter Umhang der Tracht zu sehen")
			pruefe(Umhang.traegt(sk) == start.has("cloak"), "%s: Rücken-Umhang %s" % [wer, Umhang.traegt(sk)])
			mit += int(Umhang.traegt(sk))
		p.fight.queue_free()
		p.queue_free()
		await process_frame
	pruefe(not modelle or mit > 0, "niemand trägt den Rücken-Umhang")
	print("PROBEHELDKLEID %d Fehler" % fehler)
	quit(1 if fehler else 0)

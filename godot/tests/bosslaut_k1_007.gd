extends SceneTree
# K1-007: Die Bosse der Höhle (karten.json „leute“ mit aussehen „monster:…“, heute Krogg und Grak) waren auf der Karte stumm. Prüft je
# Boss ohne Kaufmodelle, über Leute._process wie im Spiel: Laut in der Nähe (Held gerade vor ihm und seitlich), leiser mit der
# Entfernung, still in der Ferne, Pause dazwischen, still im Gespräch, im Kampf (die Welt ist unsichtbar) und nach seinem Tod; seine
# Laute liegen mit Höhlenhall vor. Grimmzahn im Wald gibt von hier keinen Laut (er knurrt über figur.gd, unverändert).
# Aufruf: im Ordner godot mit -s res://tests/bosslaut_k1_007.gd -> „BOSSLAUT_K1_007 0 Fehler“

const DT := 1.0 / 30.0
var fehler := 0
var klang: Node
var held: Node3D
var welt: Node3D

class Attrappe extends Node3D:
	var anim := AnimationPlayer.new()
	var kampfort := Streuner.Stub.new(null)
	func _init() -> void:
		add_child(anim)
		var b := AnimationLibrary.new()
		for g in ["Stehen", "Gehen"]:
			var a := Animation.new()
			a.length = 2.0
			a.loop_mode = Animation.LOOP_LINEAR
			b.add_animation(g, a)
		anim.add_animation_library("", b)
		anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL

func pruefe(ok: bool, was: String) -> void:
	if ok: return
	fehler += 1
	print("FEHLER ", was)

func boss(karte: Karte, d: Dictionary) -> Leute:
	var l := Leute.new(karte, d, held)
	welt.add_child(l)
	if l.modell: l.modell.free()     # das echte Modell, falls es im Bau liegt
	l.modell = Attrappe.new()
	l.add_child(l.modell)
	l.anim = l.modell.anim
	l.monster = true
	l.anim.play("Stehen")
	l.set_process(false)
	return l

## Laute des Bosses in [s] Sekunden, der Held [kacheln] weg; frisch: ohne Pause vom letzten Mal
func laute(l: Leute, kacheln: Vector2, s := 5.0, frisch := true) -> Array:
	held.position = l.position + Vector3(kacheln.x, 0.0, kacheln.y) * Karte.TS
	if frisch: l.set("laut_pause", 0.0)
	var alle: Array = []
	for i in int(s / DT):
		klang.protokoll.clear()
		Streuner.Figur.ruhe_laut_ms = -100000
		l._process(DT)
		l.anim.advance(DT)
		alle.append_array(klang.protokoll.filter(func(e): return String(e.was).begins_with("idle_")))
	return alle

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	klang = root.get_node_or_null("Klang")
	if klang == null:
		klang = preload("res://klang/klang.gd").new()
		klang.name = "Klang"
		root.add_child(klang)
	welt = Node3D.new()
	root.add_child(welt)
	held = Node3D.new()
	welt.add_child(held)
	var hoehle := Karte.lade("cave")
	var bosse: Array = hoehle.daten["leute"].filter(func(d): return String(d["aussehen"]).begins_with("monster:"))
	pruefe(bosse.size() >= 2, "Krogg und Grak fehlen in der Höhle: %s" % [bosse])
	var w: Dictionary = Streuner.laut_werte().get("bosse", {"voll_bis": 4, "still_ab": 10})
	var nah := float(w["voll_bis"])
	var fern := float(w["still_ab"])
	for d in bosse:
		var id := String(d["id"])
		var art := String(d["aussehen"]).trim_prefix("monster:")
		var stimme := "idle_%s_" % klang.kampftabelle["stimme"][art]["stimme"]
		var l := boss(hoehle, d)
		var vorn := laute(l, Vector2(0, 2))
		pruefe(vorn.size() == 1 and String(vorn[0].was).begins_with(stimme), "%s: Held gerade vor ihm, erwartet einen Laut %s: %s" % [id, stimme, vorn])
		pruefe(laute(l, Vector2(0, 2), 3.0).size() == 1 and laute(l, Vector2(0, 2), 0.5, false).is_empty(), "%s: Laut ohne Pause" % id)
		var seite := laute(l, Vector2(2, 0), 0.5)
		pruefe(seite.size() == 1, "%s: wendet sich zum Helden ohne Laut: %s" % [id, seite])
		var mitte := laute(l, Vector2(0, roundf((nah + fern) / 2.0)))
		pruefe(mitte.size() == 1 and vorn.size() == 1 and mitte[0].pegel > 0.0 and mitte[0].pegel < vorn[0].pegel * 0.75, "%s: nicht leiser mit der Entfernung: %s gegen %s" % [id, mitte, vorn])
		pruefe(laute(l, Vector2(0, fern)).is_empty(), "%s: Laut aus %d Kacheln" % [id, int(fern)])
		Leute.still = true
		pruefe(laute(l, Vector2(0, 2)).is_empty(), "%s: Ruhelaut im Gespräch" % id)
		Leute.still = false
		welt.visible = false
		pruefe(laute(l, Vector2(0, 2)).is_empty(), "%s: Ruhelaut der Karte im Kampf" % id)
		welt.visible = true
		pruefe(laute(l, Vector2(0, 2)).size() == 1, "%s: nach dem Kampf (geflohen) stumm" % id)
		l.zeige(false)
		pruefe(laute(l, Vector2(0, 2)).is_empty(), "%s: Ruhelaut nach dem Tod" % id)
		for n in [1, 2, 3]:
			pruefe(ResourceLoader.exists("res://daten/klang/raum/cave/%s%d.ogg" % [stimme, n]), "%s: %s%d ohne Höhlenhall" % [id, stimme, n])
		print("BOSSLAUT_K1_007 %s: nah %s" % [id, vorn.map(func(e): return "%s %.2f" % [e.was, e.pegel])])
		l.free()
	var wald := Karte.lade("deep_forest")
	for d in wald.daten["leute"].filter(func(x): return String(x["aussehen"]).begins_with("monster:")):
		var g := boss(wald, d)
		pruefe(laute(g, Vector2(0, 2)).is_empty() and not g.modell.kampfort.hoerer.is_finite(), "%s im Wald verändert" % d["id"])
		g.free()
	welt.free()
	print("BOSSLAUT_K1_007 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

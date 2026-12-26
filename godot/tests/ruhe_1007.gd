extends SceneTree
# 1007 (Tom 977): Monster der Karte (streuner.gd) stehen mit Streuner.Stub als Kampfort-Ersatz; dessen Uhr blieb bei 0,
# figur._ruhebewegung wartete darum ewig, im Stehen keine Ruhegeste. Prüft ohne Kaufmodelle: die Uhr des Ersatzes läuft (auch nach
# einer Zuweisung wie in leute.gd), der Ruhelaut ist wie alt nur nah zu hören (MonsterIdle.volume: voll bis 2 Kacheln, still ab 7).
# Mit Kaufmodell des Wolfs: ein Wolf der Karte spielt binnen 14 s eine Ruhegeste, und zeichne() bricht sie nicht ab.
# Aufruf: im Ordner godot mit -s res://tests/ruhe_1007.gd -> „RUHE1007 gut“ oder „RUHE1007 FEHLER …“ (Exit 1)

var fehler := 0
var klang: Node

## Figur ohne Modell: nur der Abspieler mit den Ruhegesten der Art und der Kampfort-Ersatz
class Attrappe extends Node3D:
	var anim := AnimationPlayer.new()
	var kampfort := Streuner.Stub.new(null)
	func _init(gesten: Array) -> void:
		add_child(anim)
		var b := AnimationLibrary.new()
		for g in gesten + ["Stehen"]:
			var a := Animation.new()
			a.length = 5.0
			b.add_animation(g, a)
		anim.add_animation_library("", b)

func monster(art: String, ort: String, gesten: Array) -> Streuner:
	var s := Streuner.new()
	s.art = art
	s.karte = Karte.lade(ort)
	root.add_child(s)
	if s.figur: s.figur.free()   # das echte Modell, falls es im Bau liegt
	s.position = Vector3.ZERO
	s.laut_ab = 1
	s.figur = Attrappe.new(gesten)
	s.figur.kampfort.hoerer = Vector3.ZERO
	s.add_child(s.figur)
	return s

## Laute (idle_…), wenn [s] zur Zeit [jetzt] eine Ruhegeste beginnt; frisch: die Sperre zwischen zwei Monstern ist vorbei
func laute(s: Streuner, geste: String, jetzt: int, frisch := true) -> Array:
	klang.protokoll.clear()
	if frisch: Streuner.Figur.ruhe_laut_ms = -100000
	s.laut_vor = ""
	if geste != "": s.figur.anim.play(geste)
	s._ruhelaut(jetzt)
	return klang.protokoll.filter(func(e): return String(e.was).begins_with("idle_"))

func _ruhelaut_karte() -> void:
	klang = root.get_node_or_null("Klang")
	if klang == null:
		klang = preload("res://klang/klang.gd").new()
		klang.name = "Klang"
		root.add_child(klang)
	var pause: Array = Streuner.laut_werte()["pause_ms"]
	var spaet := int(pause[1]) + 1
	var ratte := monster("giant_rat", "forest", ["Lefzen"])
	var goblin := monster("goblin", "forest", [])
	var hoehle := monster("goblin", "cave", [])
	var l := laute(ratte, "Lefzen", 10)
	pruefe(l.size() == 1 and String(l[0].was).begins_with("idle_giant_rat_") and is_equal_approx(float(l[0].pegel), 0.35), "Ratte lefzt ohne Laut: %s" % [l])
	pruefe(laute(ratte, "Lefzen", 20).is_empty(), "Ratte klingt ohne Pause noch einmal")
	ratte.jagt = true
	pruefe(laute(ratte, "Lefzen", 10 + spaet).is_empty(), "Ruhelaut auf der Jagd")
	ratte.jagt = false
	ratte.position = Vector3(Karte.TS * 7, 0, 0)
	pruefe(laute(ratte, "Lefzen", 10 + spaet).is_empty(), "Ruhelaut aus 7 Kacheln")
	ratte.position = Vector3.ZERO
	goblin.tritt_dreht = true
	hoehle.tritt_dreht = true
	pruefe(laute(ratte, "Lefzen", 10 + spaet).size() == 1 and laute(goblin, "", 10, false).is_empty(), "zwei Monster klingen zugleich")
	l = laute(goblin, "", 10)
	pruefe(l.size() == 1 and String(l[0].was).begins_with("idle_goblin_"), "Goblin sieht sich um ohne Laut: %s" % [l])
	pruefe(laute(hoehle, "", 10).is_empty(), "Ruhelaut in der Höhle (nicht Teil des Auftrags)")
	for s in [ratte, goblin, hoehle]: s.free()

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("RUHE1007 FEHLER ", was)

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	var st := Streuner.Stub.new(null)
	var a: float = st.clock_ms
	OS.delay_msec(250)
	var b: float = st.clock_ms
	pruefe(b - a >= 200.0, "Uhr des Kampfort-Ersatzes steht (%.0f -> %.0f ms)" % [a, b])
	st.clock_ms = 5.0                        # leute.gd (977) schreibt die Uhr: darf nichts zurückstellen
	pruefe(st.clock_ms >= b, "Uhr nach Zuweisung zurückgestellt (%.0f ms)" % st.clock_ms)
	pruefe(st.ruhe_pegel(Vector3(50, 0, 50)) == 1.0, "ohne Hörer nicht voll")
	var ts := Karte.TS
	for z in [[0, 1.0], [1, 1.0], [2, 1.0], [4, 0.6], [6, 0.2], [7, 0.0], [12, 0.0]]:
		st.hoerer = Vector3.ZERO
		var p: float = st.ruhe_pegel(Vector3(ts * z[0] * 0.5, 0, ts * z[0] * 0.5))
		pruefe(absf(p - float(z[1])) < 0.01, "Ruhelaut %d Kacheln: %.2f statt %.2f" % [z[0], p, z[1]])

	# 1012 (Lauf 373, wald_490): nach einer Ruhegeste fragt figur._idle -> _versatz_frei (1006) die Figuren des Kampforts ab; der
	# Ersatz hatte keine, das Skript brach ab
	var fz = Streuner.Figur.new()
	fz.kampfort = st
	pruefe(absf(float(fz._versatz_frei("Stehen", 1.0, 0.5)) - 0.5) < 0.001, "Versatz der Grundschleife mit dem Kampfort-Ersatz bricht ab")
	fz.free()

	_ruhelaut_karte()
	var s: Streuner = null
	if Streuner.da("wolf"):
		s = Streuner.aus_daten({"art": "wolf", "kachel": Vector2i(10, 10), "heim": Vector2i(10, 10), "blick": Vector2i(0, 1), "nr": 1},
			Karte.lade("deep_forest"))
		root.add_child(s)
		await process_frame
	if s == null or s.figur == null or s.figur.anim == null or not s.figur.anim.has_animation("Lefzen"):
		print("RUHE1007 Wolf übersprungen: ohne Ruhegesten (Bau ohne Kaufmodelle)")
	else:
		var gesehen := ""
		var dauer := 0.0
		var t0 := Time.get_ticks_msec()
		var jetzt := 0
		while Time.get_ticks_msec() - t0 < 14000:
			await process_frame
			jetzt += 16
			s.zeichne(jetzt, 0.016, Vector3(1000, 0, 1000))
			var an := String(s.figur.anim.current_animation)
			if gesehen == "" and an in Streuner.Figur.RUHE_GESTEN:
				gesehen = an
			elif gesehen != "" and an == gesehen:
				dauer += 0.016
			elif gesehen != "":
				break
		pruefe(gesehen != "", "Wolf der Karte binnen 14 s ohne Ruhegeste")
		pruefe(gesehen == "" or dauer > 0.3, "Ruhegeste %s nach %.2f s abgebrochen" % [gesehen, dauer])
		if gesehen != "": print("RUHE1007 Wolf: %s %.1f s" % [gesehen, dauer])
	if fehler == 0: print("RUHE1007 gut")
	quit(1 if fehler > 0 else 0)

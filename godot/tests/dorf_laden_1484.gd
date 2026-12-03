extends SceneTree
# 1484 (b) (Tablet Build 286: Dorf laden 10 638 ms kalt, A56 2852 ms): zerlegt das kalte Laden des Dorfs (erster Ortswechsel im Lauf,
# spiel.gd _ready) in Schritte nach Messung.schritt (betrete, Gebiet._ready) und dazu die ersten drei Bilder danach (Shader und
# Pipelines, die der Treiber erst beim Zeichnen baut; nicht in „Dorf laden“ des Geräts, aber der Spieler wartet darauf). Rot (Exit 1),
# wenn ein Schritt über die Hälfte der ganzen Wartezeit nimmt. Kalt wie am Gerät nach dem Einspielen: vor dem Lauf die Ablage des
# Treibers leeren (rm -rf ~/.cache/mesa_shader_cache); Godots eigene Shader-Ablage darf bleiben (am Gerät baut sie 1270.3 vor).
# Lavapipe rechnet auf dem Prozessor: die Anteile zählen, nicht die Zahl. Aufruf im Ordner godot, mit Kaufmodellen:
#   xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/dorf_laden_1484.gd -- --laden1484

func _initialize() -> void: _lauf.call_deferred()


func _lauf() -> void:
	if ResourceLoader.exists("res://skripte/grafik.gd"):
		var g = load("res://skripte/grafik.gd")
		g.zwang = g.NIEDRIG   # wie das Tablet (Automatisch wählt Niedrig)
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)   # betritt das Dorf am Brunnen, kalt
	var schritte: Dictionary = Messung.schritte.duplicate()
	var laden := float(Messung.laden.get("village", -1.0))
	var t := Time.get_ticks_usec()
	for i in 3: await process_frame
	var bilder := (Time.get_ticks_usec() - t) / 1000.0
	schritte["Erste 3 Bilder (Shader, Pipelines)"] = bilder
	var summe := 0.0
	for k in schritte: summe += float(schritte[k])
	var namen := schritte.keys()
	namen.sort_custom(func(a, b): return float(schritte[a]) > float(schritte[b]))
	for k in namen:
		print("LADEN1484 %-36s %7.0f ms  %4.1f %%" % [k, schritte[k], 100.0 * float(schritte[k]) / maxf(summe, 0.1)])
	print("LADEN1484 Wartezeit %.0f ms: Laden (Messung.laden, „Dorf laden“ am Gerät) %.0f ms, danach erste 3 Bilder %.0f ms" % [summe, laden, bilder])
	var teuer: String = namen[0] if not namen.is_empty() else ""
	var anteil := float(schritte.get(teuer, 0.0)) / maxf(summe, 0.1)
	var fehler := 1 if anteil > 0.5 or schritte.size() < 4 else 0
	print("LADEN1484 teuerster Schritt: %s (%.0f %%); %d Fehler" % [teuer, anteil * 100.0, fehler])
	quit(fehler)

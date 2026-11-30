extends SceneTree
# 2086 (a) (Fund Marta 29.11., 17:34: Leute, Tiere 1912 ms = 46 % von Messung.laden im Dorf): Bauzeit je Person, Dorftier und Held,
# zerlegt nach Messung.teil (Lesen, glTF-Bau, Kopie, Kleiden, Haltung und Stoffe, Haare, Form, Gesicht, Haltung, Bewegungen …).
# Erst das Dorf kalt (spiel.tscn wie tests/dorf_laden_1484.gd), dann jeder weitere Ort mit Leuten nacheinander (betrete; wie am
# Gerät nach dem Dorf: jede Person ist ein eigenes Modell, also kalt, die Bewegungsdatei ist schon gelesen). Rot (Exit 1), wenn im
# Dorf „Leute, Tiere“ über 25 % von Messung.laden liegt. Lavapipe rechnet auf dem Prozessor: nur das Verhältnis zählt.
# Aufruf im Ordner godot, mit Kaufmodellen:
#   xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/leute_laden_2086.gd -- --leute2086
#   (mit Argument hinter „--“, sonst öffnet spiel.gd das Hauptmenü statt des Dorfs)
const GRENZE := 0.25
const ORTE := ["inn", "shop", "elder", "temple", "forest", "deep_forest", "cave"]
const SPALTEN := ["Lesen", "glTF lesen", "glTF-Bau", "Kopie", "Kleiden", "Gesicht", "Haltung", "Bewegungen", "Sonst"]

func _initialize() -> void: _lauf.call_deferred()


func _spalten(t: Dictionary) -> Dictionary:
	var r := {}
	for s in SPALTEN: r[s] = 0.0
	for k in t:
		var ms := float(t[k])
		var s := "Sonst"
		if k in ["Lesen", "glTF lesen", "glTF-Bau", "Kopie", "Kleiden", "Gesicht"]: s = k
		elif k == "Lesen, glTF-Bau (Tier/alt)": s = "glTF-Bau"
		elif k in ["Haltung", "Haltung, Stoffe"]: s = "Haltung"
		elif String(k).begins_with("Bew."): s = "Bewegungen"
		r[s] += ms
	return r


func _tabelle(ort: String, figuren: Array, schritte: Dictionary, laden: float) -> float:
	var lt := float(schritte.get("Leute, Tiere", 0.0))
	var anteil := lt / maxf(laden, 0.1)
	print("LEUTE2086 == %s: Laden %.0f ms, Leute, Tiere %.0f ms = %.1f %%, Held %.0f ms" % [ort, laden, lt, anteil * 100.0, float(schritte.get("Held", 0.0))])
	print("LEUTE2086 %-14s %7s  %s" % ["Figur", "ganz", "  ".join(SPALTEN.map(func(s): return "%8s" % s.substr(0, 8)))])
	for f in figuren:
		var sp := _spalten(f[1])
		var ganz := 0.0
		for s in sp: ganz += float(sp[s])
		print("LEUTE2086 %-14s %7.0f  %s" % [f[0], ganz, "  ".join(SPALTEN.map(func(s): return "%8.0f" % float(sp[s])))])
		if "--roh" in OS.get_cmdline_user_args(): print("LEUTE2086ROH %s %s" % [f[0], JSON.stringify(f[1])])
	return anteil


func _lauf() -> void:
	if ResourceLoader.exists("res://skripte/grafik.gd"):
		var g = load("res://skripte/grafik.gd")
		g.zwang = g.NIEDRIG   # wie das Tablet
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)   # betritt das Dorf am Brunnen, kalt
	var anteil := _tabelle("village", Messung.figuren.duplicate(), Messung.schritte.duplicate(), float(Messung.laden.get("village", -1.0)))
	var personen := Messung.figuren.size()
	var orte := 1
	var karten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))["karten"]
	for ort in ORTE:
		var l: Array = karten[ort].get("leute", [])
		if l.is_empty(): continue
		Messung.figuren = []
		spiel.betrete(ort, Vector2i(int(l[0]["x"]), int(l[0]["y"]) + 1), "DOWN")
		_tabelle(ort, Messung.figuren.duplicate(), Messung.schritte.duplicate(), float(Messung.laden.get(ort, -1.0)))
		personen += Messung.figuren.size()
		orte += 1   # ohne Bild dazwischen: Lavapipe brauchte je Bild Minuten (Beleglauf 1: Zeitgrenze 580 s, Exit 124)
	var fehler := 1 if anteil > GRENZE or personen < 10 else 0
	print("LEUTE2086 %d Figuren (mit Held je Ort) an %d Orten; Dorf: Leute, Tiere %.1f %% von Messung.laden (Grenze %.0f %%); %d Fehler" % [personen, orte, anteil * 100.0, GRENZE * 100.0, fehler])
	quit(fehler)

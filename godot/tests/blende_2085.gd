extends SceneTree
# 2085 (a) (Fund 1484: Dorf kalt Wartezeit 12,5 s, davon die ersten 3 Bilder 8,2 s, Pipelines des Treibers erst beim Zeichnen): je Ort
# der Weg wie im Spiel unter der Blende, Dorf 23/7 (Fortsetzen aus dem Spielstand: Blende, betrete, Ortsworte), Wald 9/12 und Höhle
# 10/18 (Teleport: Blende, betrete, Ortsworte), Kampf Ratte Lichtung (Kampfblende). Gemessen ab dem Auslösen: Laden (Messung.laden),
# Vorwärmen (Messung.laden „vorwaermen:<Ort>“, fehlt ohne 2085), Blende auf, die ersten 3 Bilder danach, das längste Bild in den 2 s
# danach, Wartezeit gesamt (bis die 3 Bilder stehen) und die Pipeline-Zähler (Performance PIPELINE_COMPILATIONS_*) unter der Blende und
# danach. Zwei Läufe: --blende2085=kalt (vorher rm -rf ~/.cache/mesa_shader_cache) schreibt user://blende_2085_kalt.json;
# --blende2085=warm (Ablage des Treibers aus dem kalten Lauf) vergleicht: rot (Exit 1), wenn je Ort die ersten 3 Bilder nach der Blende
# kalt mehr als das 1,5-Fache von warm brauchen. Stufe Niedrig wie das Tablet. Lavapipe rechnet auf dem Prozessor: Verhältnisse zählen.
# Aufruf im Ordner godot mit Kaufmodellen (tools/messung_2085/beleglauf.sh):
#   xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170 -s res://tests/blende_2085.gd -- --blende2085=kalt

const FAKTOR := 1.5
const PLATZ := 4
const NAMEN := {"dorf": "Dorf 23/7", "tiefwald": "Wald 9/12", "hoehle": "Höhle 10/18", "kampf": "Kampf Ratte"}
const ARTEN := ["CANVAS", "MESH", "SURFACE", "DRAW", "SPECIALIZATION"]
var spiel
# 2097 (d): die Blende (Orts- oder Kampfblende) dieses Wechsels, je Bild unter ihr [Zeit ms, Deckkraft der Worte, Uhr der Blende]
var blende: Control = null
var bilder: Array = []
var knips := -1                     # 2097: Bildschirmfoto im zweiten Bild nach dem bisher längsten Bild unter der Blende
var knips_ort := ""
var knips_lang := 0.0
var art := "kalt"
var blende_art := ""
var blende_soll := -1.0


func _initialize() -> void:
	node_added.connect(func(n: Node):
		if n is Ortsblende or n is Kampfblende: blende = n)
	_lauf.call_deferred()


# 2097 (d): je Bild, solange die Blende steht; im zweiten Bild nach dem längsten Bild ein Foto (Handygröße wie der Aufruf)
func _bild_unter_blende() -> void:
	if blende == null or not is_instance_valid(blende): return
	var t := Time.get_ticks_usec() / 1000.0
	var w: Control = blende.worte
	blende_art = String(blende.art_name); blende_soll = maxf(float(blende.art["mind_ms"]), float(blende.lesen))
	bilder.append([t, float(w.modulate.a) if is_instance_valid(w) else 0.0, float(blende.ms)])
	var n := bilder.size()
	if n >= 2:
		var lang: float = bilder[n - 1][0] - bilder[n - 2][0]
		if lang > knips_lang:
			knips_lang = lang; knips = 2
		elif knips > 0:
			knips -= 1
			if knips == 0:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("user://blende_2097_%s_%s.png" % [art, knips_ort])


# 2097 (d): längstes Bild unter der Blende, Worte (Deckkraft > 0,5) in ms ab dem ersten fertigen Bild danach, Soll maxf(mind_ms, lesen)
func _worte(w: Dictionary) -> void:
	if bilder.size() < 2: w["worte_fehlt"] = true; return
	var lang := 0.0; var nach := 0
	for i in range(1, bilder.size()):
		var d: float = bilder[i][0] - bilder[i - 1][0]
		if d > lang: lang = d; nach = i
	var steht := 0.0
	for i in range(nach, bilder.size() - 1):
		if bilder[i][1] > 0.5: steht += bilder[i + 1][0] - bilder[i][0]
	w["um_langes"] = bilder.slice(maxi(0, nach - 3), nach + 4).map(func(b): return [roundf(b[0] - bilder[0][0]), snappedf(b[1], 0.01), roundf(b[2])])
	w["laengstes_in_blende_ms"] = roundf(lang)
	w["uhr_nach_langem_ms"] = roundf(bilder[nach][2])
	w["worte_ms"] = roundf(steht)
	w["soll_ms"] = roundf(blende_soll)
	w["blende_ms"] = roundf(bilder[-1][0] - bilder[0][0])
	w["art"] = blende_art


func _neu(ort: String) -> void:
	blende = null; bilder = []; knips = -1; knips_lang = 0.0; knips_ort = ort


static func zaehler() -> Dictionary:
	var z := {}
	for a in ARTEN:
		var c := ClassDB.class_get_integer_constant("Performance", "PIPELINE_COMPILATIONS_" + a)
		z[a] = int(Performance.get_monitor(c))
	return z


static func diff(a: Dictionary, b: Dictionary) -> Dictionary:
	var d := {}
	for k in a: d[k] = int(b[k]) - int(a[k])
	return d


# nach dem Aufgehen der Blende: die ersten 3 Bilder und das längste Bild in 2 s
func _danach(w: Dictionary, t0: int, z0: Dictionary) -> void:
	var auf := Time.get_ticks_usec()
	w["blende_auf_ms"] = roundf((auf - t0) / 1000.0)
	var z1 := zaehler()
	w["pipelines_unter_blende"] = diff(z0, z1)
	var t := auf
	for i in 3: await process_frame
	var n := Time.get_ticks_usec()
	w["bilder3_ms"] = roundf((n - auf) / 1000.0)
	w["wartezeit_ms"] = roundf((n - t0) / 1000.0)
	var laengste := 0.0
	t = n
	while n - auf < 2000000:
		await process_frame
		n = Time.get_ticks_usec()
		laengste = maxf(laengste, (n - t) / 1000.0)
		t = n
	w["laengste_2s_ms"] = roundf(laengste)
	w["pipelines_danach"] = diff(z1, zaehler())


func _ortswechsel(name: String, id: String, k: Vector2i) -> Dictionary:
	var w := {}
	_neu(name)
	var z0 := zaehler()
	var t0 := Time.get_ticks_usec()
	var g := Messung.gewechselt_ms
	if name == "dorf":
		root.add_child(spiel)   # starte: Blende schwarz, betrete, ortsworte (wie Fortsetzen am Gerät)
	else:
		spiel.test_tat("teleport", [id, k.x, k.y, "DOWN"])
	var lang := 0.0
	var tb := Time.get_ticks_usec()
	while Messung.gewechselt_ms == g:   # Messung.blende(false): die Blende ist auf
		await process_frame
		_bild_unter_blende()
		var nb := Time.get_ticks_usec()
		lang = maxf(lang, (nb - tb) / 1000.0); tb = nb
	_worte(w)
	w["laengstes_unter_blende_ms"] = roundf(lang)   # steht die Uhr der Ortsblende so lange, laufen ihre Worte in einem Bild ab
	w["laden_ms"] = roundf(float(Messung.laden.get(id, -1.0)))
	w["vorwaermen_ms"] = roundf(float(Messung.laden.get("vorwaermen:" + id, 0.0)))
	await _danach(w, t0, z0)
	if spiel.herde: spiel.herde.aus = true
	return w


func _lauf() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--blende2085="): art = a.get_slice("=", 1)
	if ResourceLoader.exists("res://skripte/grafik.gd"):
		var gr = load("res://skripte/grafik.gd")
		gr.zwang = gr.NIEDRIG   # wie das Tablet
	# Spielstand im Dorf 23/7, tagsüber, Einführung vorbei: das Spiel setzt dort fort (spiel.gd starte, laden)
	var z := Zustand.new()
	z.setze(Geschichte.INTRO_DONE)
	z.minuten = 10 * 60
	var hw := BrsHeld.neu()
	hw.voll()
	Spielstand.platz = PLATZ
	Spielstand.speichere(z, hw, {"karte": "village", "x": 23, "y": 7, "blick": "DOWN"})
	Herde.beachten_nicht = true
	spiel = load("res://spiel.tscn").instantiate()
	spiel.neu_brs = {"platz": PLATZ, "laden": true}
	var orte := {}
	orte["dorf"] = await _ortswechsel("dorf", "village", Vector2i(23, 7))
	orte["tiefwald"] = await _ortswechsel("tiefwald", "deep_forest", Vector2i(9, 12))
	orte["hoehle"] = await _ortswechsel("hoehle", "cave", Vector2i(10, 18))
	# Kampf Ratte auf der Lichtung (1484): erst in den Wald, dann der Kampf mit Kampfblende
	await _ortswechsel("wald", "forest", Vector2i(9, 29))
	var w := {}
	_neu("kampf")
	var z0 := zaehler()
	var t0 := Time.get_ticks_usec()
	spiel.kampf_im_wald(Vector2i(9, 29), "RATTE")   # ohne await
	var bis := Time.get_ticks_msec() + 90000
	var lang := 0.0
	var tb := Time.get_ticks_usec()
	while (spiel.kampf == null or spiel.kampf.verhuellt) and Time.get_ticks_msec() < bis:
		await process_frame
		_bild_unter_blende()
		var nb := Time.get_ticks_usec()
		lang = maxf(lang, (nb - tb) / 1000.0); tb = nb
	_worte(w)
	w["laengstes_unter_blende_ms"] = roundf(lang)
	if spiel.kampf == null: print("FEHLER BLENDE2085 kein Kampfort nach 90 s")
	else:
		w["laden_ms"] = roundf(Messung.kampf_ms)
		w["vorwaermen_ms"] = roundf(float(Messung.laden.get("vorwaermen:kampf", 0.0)))
		await _danach(w, t0, z0)
		orte["kampf"] = w
	for o in orte: print("BLENDE2085 %s %s %s" % [art, o, JSON.stringify(orte[o])])
	var f := FileAccess.open("user://blende_2085_%s.json" % art, FileAccess.WRITE)
	f.store_string(JSON.stringify(orte, "  "))
	f.close()
	if art != "warm":
		quit(0)
		return
	var kalt = JSON.parse_string(FileAccess.get_file_as_string("user://blende_2085_kalt.json"))
	var fehler := 0
	if not kalt is Dictionary:
		print("FEHLER BLENDE2085 kein kalter Lauf")
		quit(1)
		return
	for o in NAMEN:
		if not orte.has(o) or not kalt.has(o):
			print("BLENDE2085 %-12s fehlt" % NAMEN[o]); fehler += 1; continue
		var k := float(kalt[o]["bilder3_ms"]); var wa := float(orte[o]["bilder3_ms"])
		var rot := k > FAKTOR * maxf(wa, 1.0)
		if rot: fehler += 1
		print("BLENDE2085 %-12s erste 3 Bilder nach der Blende kalt %6.0f ms, warm %6.0f ms (%.1f-fach) %s; Wartezeit kalt %6.0f, warm %6.0f ms" % [NAMEN[o], k, wa, k / maxf(wa, 1.0), "ROT" if rot else "gut", float(kalt[o]["wartezeit_ms"]), float(orte[o]["wartezeit_ms"])])
	print("BLENDE2085 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

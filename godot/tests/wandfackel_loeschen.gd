extends SceneTree
# Brennende Wandfackeln löschen, und ihr Schein verrät den Helden (Chef 29.12., 16:17 und 16:21: „Wandfackeln ja mit Wirkung“). Löschen mit
# demselben Knopf, Flamme und Licht weich aus und weg, im Spielstand, wieder anzünden, Abbruch durch Losgehen und Kampf. Im Schein sehen
# Gegner weiter, geduckt wie aufrecht, auch mit Nachtsicht und im Rudel, und die nahende Musik passt dazu; Bosse, hinter Fels, ohne Fackel und andere Orte wie bisher.
# Aufruf: im Ordner godot mit -s res://tests/wandfackel_loeschen.gd; maßgeblich ist die Zeile WANDFACKELLOESCHEN.

var fehler := 0
var spiel
var h: Herde
var wf = load("res://skripte/wandfackeln.gd")

func pruefe(was: String, ist, soll) -> void:
	var ok: bool = ist == soll
	print(("gut   " if ok else "FEHLER ") + was + ("" if ok else ": %s statt %s" % [ist, soll]))
	if not ok: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

func _hin(id: String, t: Vector2i, blick: String) -> void:
	spiel.betrete(id, t, blick)
	for i in 3: await process_frame
	while spiel.ui.spricht(): spiel.ui.weiter()
	h = spiel.herde
	if h.kampf.is_connected(spiel._kampf_auf_karte): h.kampf.disconnect(spiel._kampf_auf_karte)
	for s in h.liste.duplicate(): h._raeume(s)
	h.liste.clear()
	Herde.bestand[id] = []
	h.schonzeit = 1 << 30
	h.aus = true

func _bis(f: Dictionary, an: bool) -> void:
	for i in 100:
		if wf.brennt(spiel.karte, f) == an: return
		await create_timer(0.05).timeout

func _fertig() -> void:
	while spiel.held.sammelt(): await process_frame

func _brand() -> Array:     # Lichter, Flammen und Knoten im Raumlicht
	var r = spiel.gebiet.raumlicht
	return [r.feuer.size(), r.flammen.size(), r.get_child_count()] if r else []

func _setze(f: Dictionary, an: bool) -> void:
	if an: spiel.zustand.setze(wf.merker(f))
	else: spiel.zustand.flaggen.erase(wf.merker(f))

func _im_stand(f: Dictionary) -> bool:
	return Zustand.aus_daten(Spielstand.lade(Spielstand.platz).get("zustand", {})).has(wf.merker(f))

func _lauf() -> void:
	var stand := Spielstand.datei(Spielstand.platz)     # was vorher in diesem Platz lag, liegt danach wieder dort
	var lag := FileAccess.get_file_as_bytes(stand) if FileAccess.file_exists(stand) else PackedByteArray()
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.setze("cave_seen")
	await _loeschen()
	await _ebenen()
	await _schein()
	await _anderswo()
	await _tippen()
	await _abbruch()
	if lag.is_empty(): DirAccess.remove_absolute(ProjectSettings.globalize_path(stand))
	else:
		var f := FileAccess.open(stand, FileAccess.WRITE)
		f.store_buffer(lag)
		f.close()
	print("WANDFACKELLOESCHEN %s, %d Fehler" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(1 if fehler else 0)

func _loeschen() -> void:
	await _hin("cave", Vector2i(10, 14), "UP")
	for f: Dictionary in wf.an(spiel.karte):
		var vor: Vector2i = wf.kachel(f["vor"])
		await _hin("cave", vor, "LEFT" if f["id"] == "gang" else "UP")
		var dunkel := _brand()
		spiel._aktion()
		await _bis(f, true)
		await _fertig()
		await create_timer(0.8).timeout
		var hell := _brand()
		pruefe("%s: Knopf zeigt Löschen" % f["id"], spiel.angebot(vor)[0], "DOUSE")
		if spiel.angebot(vor)[0] != "DOUSE": _setze(f, false); continue
		spiel._aktion()
		if spiel.held.sammelt(): pruefe("%s: erst mit der Hand an der Fackel" % f["id"], wf.brennt(spiel.karte, f), true)
		await _bis(f, false)
		pruefe("%s: gelöscht" % f["id"], wf.brennt(spiel.karte, f), false)
		if not dunkel.is_empty():
			pruefe("%s: geht weich aus, noch ist sie da" % f["id"], _brand(), hell)
			var k0: float = spiel.gebiet.raumlicht.feuer[-1][1]
			await create_timer(0.3).timeout
			var k1: float = spiel.gebiet.raumlicht.feuer[-1][1] if _brand() == hell else -1.0
			pruefe("%s: wird dabei schwächer (%.2f, %.2f)" % [f["id"], k0, k1], k1 > 0.0 and k1 < k0, true)
		await create_timer(0.8).timeout
		pruefe("%s: Licht und Flamme weg" % f["id"], _brand(), dunkel)
		pruefe("%s: lichtet das Dunkel nicht mehr" % f["id"], spiel.nebel.lichter.has(wf.merker(f)), false)
		pruefe("%s: knistert nicht mehr" % f["id"], wf.brennende(spiel.karte), [])
		pruefe("%s: im Spielstand gelöscht" % f["id"], _im_stand(f), false)
		await _fertig()
		await _hin("cave", vor, "LEFT" if f["id"] == "gang" else "UP")
		pruefe("%s: nach Wiederkommen dunkel, Knopf zeigt Anzünden" % f["id"], [_brand(), spiel.angebot(vor)[0]], [dunkel, "LIGHT"])
		spiel._aktion()
		await _bis(f, true)
		await create_timer(0.9).timeout
		pruefe("%s: brennt wieder wie vorher, auch im Spielstand" % f["id"], [wf.brennt(spiel.karte, f), _brand(), _im_stand(f)], [true, hell, true])
		await _fertig()
		if not dunkel.is_empty():     # mitten im Erlöschen wieder angezündet: ein Licht, volle Kraft
			var voll: float = spiel.gebiet.raumlicht.feuer[-1][1]
			wf.loesche(spiel.gebiet, f)
			await create_timer(0.2).timeout
			wf.entfache(spiel.gebiet, f, true)
			await create_timer(1.5).timeout
			pruefe("%s: im Erlöschen angezündet, ein Licht" % f["id"], [_brand(), is_equal_approx(spiel.gebiet.raumlicht.feuer[-1][1], voll)], [hell, true])
		_setze(f, false)

## Netze mit eigener Lichtebene werden bei jedem Anzünden neu bestimmt; keine zwei teilen sich eine
func _ebenen() -> void:
	if spiel.gebiet.raumlicht == null or not "loesche" in wf.get_script_method_list().map(func(m): return m["name"]): return
	var alle: Array = wf.an(spiel.karte)
	for f in alle: _setze(f, true)
	await _hin("cave", Vector2i(10, 14), "UP")
	for reihe: Array in [[0], [1], [0, 1], [1, 0]]:
		for f in alle: wf.loesche(spiel.gebiet, f)
		await create_timer(1.0).timeout
		for i: int in reihe: wf.entfache(spiel.gebiet, alle[i], true)
		await create_timer(1.0).timeout
		var netze := {}
		var zu_viel := []
		for m: MeshInstance3D in spiel.gebiet.find_children("*", "MeshInstance3D", true, false):
			if m.mesh == null or m.layers == Gebiet.BODEN_SCHICHT: continue
			for e in wf.daten()["flaeche"]["ebenen"]:
				if m.layers == 1 << (int(e) - 1): netze[int(e)] = int(netze.get(int(e), 0)) + 1
			var k: AABB = m.global_transform * m.get_aabb()
			var n: int = spiel.gebiet.raumlicht.find_children("*", "OmniLight3D", true, false).filter(func(l): return (l.light_cull_mask & m.layers) != 0 and wf._erreicht(l, k)).size()
			if n > 6: zu_viel.append([m.name, n])
		pruefe("neu angezündet %s: je Netz höchstens 6 Lichter, je Ebene ein Netz" % [reihe], [zu_viel, netze.values().all(func(n): return n == 1)], [[], true])
	for f in alle: _setze(f, false)

## ein Gegner auf [t], der Held auf [held]; er steht und blickt nach Süden zu ihm
func _stelle(art: String, t: Vector2i, held: Vector2i, begleiter := 0) -> Streuner:
	for s in h.liste.duplicate(): h._raeume(s)
	h.liste.clear()
	Herde.bestand[spiel.karte.id] = []
	h.aus = false
	h.frieden_bis = 0
	var d := {"art": art, "kachel": t, "heim": t, "blick": Vector2i(0, 1), "nr": 1, "begleiter": begleiter, "aufmerksam": 1.0}
	Herde.bestand[spiel.karte.id].append(d)
	var s: Streuner = h._zeige(d)
	s.verweilen_bis = 1 << 40; s.geste_ab = 1 << 40; s.naechst_ms = 0
	spiel.held.halt(); spiel.held.richtung = Vector3.ZERO
	spiel.held.setze(held, "DOWN")
	return s

func _schleiche(an: bool) -> void:
	if spiel.held.schleicht != an: spiel.schleichen_um()

## aufrecht: jagt er los?
func _jagt(art: String, t: Vector2i, held: Vector2i, begleiter := 0) -> bool:
	_schleiche(false)
	var s := _stelle(art, t, held, begleiter)
	for i in 10:
		h.schritt(0.05)
		if s.jagt: return true
	return false

## geduckt: stutzt er, wenn der Held [weit] Felder vor ihm geht?
func _stutzt(art: String, t: Vector2i, weit: float, begleiter := 0) -> bool:
	_schleiche(true)
	var s := _stelle(art, t, t + Vector2i(0, 3), begleiter)
	spiel.held.position = s.position + Vector3(0, 0, weit * Karte.TS)
	spiel.held.richtung = Vector3(0, 0, 1)
	h._horche(s, 0.05, spiel.held.position, true)
	spiel.held.richtung = Vector3.ZERO
	return s.stutzt

func _schein() -> void:
	var f: Dictionary = wf.an(spiel.karte)[0]
	await _hin("cave", Vector2i(10, 14), "UP")
	spiel.set_process(false)
	spiel.held_werte().verteilt["gewandtheit"] = 3
	var w := Schleichen.werte()
	var mal := float(w.get("schein", 1.0))
	pruefe("Faktor im Schein, klein", mal > 1.0 and mal <= 1.5, true)
	var r := h.reichweite()
	var held := Vector2i(10, 14)
	var kn := Schleichen.koennen(spiel.held_werte())
	var kp := Schleichen.koerper(spiel.held_werte().volk, String(spiel.zustand.aussehen.get("statur", "normal")))
	var g := Schleichen.reichweite(h.reichweite(true) * kp, 0.0, kn, true)     # so weit bisher, von vorn
	var l := Schleichen.reichweite(float(w["lauerer_felder"]) * kp, 0.0, kn, true)
	var t := Vector2i(10, 10)
	var lage := func() -> Dictionary: return {
		"nah": _jagt("goblin", held - Vector2i(0, r), held), "Goblin": _jagt("goblin", held - Vector2i(0, r + 1), held),
		"fern": _jagt("goblin", held - Vector2i(0, r + 3), held), "Rudel": _jagt("goblin", held - Vector2i(0, r + 1), held, 1),
		"Schütze": _jagt("goblin_archer", held - Vector2i(0, r + 1), held, 1), "Schamane": _jagt("goblin_shaman", held - Vector2i(0, r + 1), held, 1),
		"Boss": _jagt("bugbear", held - Vector2i(0, r + 1), held), "Lauerer": _jagt("giant_spider", held - Vector2i(0, 3), held),
		"geduckt": _stutzt("goblin", t, g * 1.1), "geduckt fern": _stutzt("goblin", t, g * 1.35), "geduckt Rudel": _stutzt("goblin", t, g * 1.1, 1),
		"geduckt Lauerer": _stutzt("giant_spider", t, l * 1.1), "geduckt ohne Nachtsicht": _stutzt("ochre_jelly", t, l * 1.1), "geduckt Wanderer": _stutzt("giant_rat", t, g * 1.1)}
	var ohne := {"nah": true, "Goblin": false, "fern": false, "Rudel": false, "Schütze": false, "Schamane": false, "Boss": false, "Lauerer": false, "geduckt": false, "geduckt fern": false, "geduckt Rudel": false,
		"geduckt Lauerer": false, "geduckt ohne Nachtsicht": false, "geduckt Wanderer": false}
	var mit := ohne.duplicate()
	for k in ["Goblin", "Rudel", "Schütze", "Schamane", "Lauerer", "geduckt", "geduckt Rudel", "geduckt Lauerer", "geduckt ohne Nachtsicht", "geduckt Wanderer"]: mit[k] = true
	_setze(f, false)
	pruefe("dunkel: wie bisher", lage.call(), ohne)
	_setze(f, true)
	pruefe("im Schein: weiter bemerkt, auch vom Rudel, Bosse wie bisher", lage.call(), mit)
	_setze(f, false)
	pruefe("gelöscht: wieder wie bisher", lage.call(), ohne)
	if mal > 1.0:
		_setze(f, true)
		_schleiche(false)
		spiel.zustand.funke = true
		var s := _stelle("goblin", held - Vector2i(0, 3), held)
		pruefe("mit Leuchtfunke höchstens so weit, wie er in der Jagd folgt", h.sieht_weit(s), maxi(7, h.reichweite()))
		spiel.zustand.funke = false
		pruefe("Schein im Gang, nicht hinter Fels, nicht in der Ferne", [Vector2i(10, 13), Vector2i(11, 15), Vector2i(7, 13), Vector2i(10, 17)].map(func(x): return wf.im_schein(spiel.karte, spiel.karte.kachel_pos(x))), [true, true, false, false])
		# die Musik vor einem Jäger: ein Feld weiter weg klingt im Schein so nah wie sonst (spur.gd)
		var spur = load("res://klang/spur.gd")
		_schleiche(false)
		_stelle("goblin", held - Vector2i(0, r + 1), held, 1)
		var fern: float = spur.aus_herde(h, "CAVE")["naehe"]
		_setze(f, false)
		var dunkel: float = spur.aus_herde(h, "CAVE")["naehe"]
		_stelle("goblin", held - Vector2i(0, r), held, 1)
		pruefe("Musik passt zur Sicht (%.2f, dunkel %.2f)" % [fern, dunkel], [fern > dunkel, is_equal_approx(fern, spur.aus_herde(h, "CAVE")["naehe"])], [true, true])
	_setze(f, false)
	spiel.set_process(true)

## andere Orte: auch mit den Merkern der Höhle im Spielstand alles wie ohne sie
func _anderswo() -> void:
	for id: String in ["forest", "deep_forest"]:
		var bild := []
		for an: bool in [false, true]:
			for f: Dictionary in wf.daten()["orte"]["cave"]: _setze(f, an)
			await _hin(id, Vector2i(16, 9), "DOWN")
			spiel.set_process(false)
			var reihe := []
			for d in range(1, h.reichweite() + 3):
				reihe.append(_jagt("goblin", Vector2i(15, 9), Vector2i(15, 9 + d)))
				reihe.append(_stutzt("wolf", Vector2i(15, 9), float(d)))
			bild.append(reihe)
			spiel.set_process(true)
		pruefe("%s: unverändert, und dort wird bemerkt" % id, [bild[1] == bild[0], true in bild[0], false in bild[0]], [true, true, true])
	for f: Dictionary in wf.daten()["orte"]["cave"]: _setze(f, false)

func _abbruch() -> void:
	_schleiche(false)
	var f: Dictionary = wf.daten()["orte"]["cave"][0]
	_setze(f, true)
	await _hin("cave", wf.kachel(f["vor"]), "LEFT")
	spiel._aktion()
	if not spiel.held.sammelt() and OS.get_environment("KERNTEST") == "1":     # ohne gebaute Figur löscht er sofort; nur der Kerntest darf das (logik.py)
		print("ohne gebaute Figur: Abbruch nicht geprüft")
		return
	pruefe("er greift hin", spiel.held.sammelt(), true)
	spiel.held.sammeln_bis = -1.0     # wie beim Losgehen
	await create_timer(1.5).timeout
	pruefe("losgegangen: brennt weiter", wf.brennt(spiel.karte, f), true)
	await _hin("cave", wf.kachel(f["vor"]), "LEFT")
	spiel._aktion()
	await create_timer(0.3).timeout
	spiel._kampf_auf_karte("goblin", "", null)
	pruefe("Kampfbeginn: Hand frei", [spiel.im_kampf, spiel.held.sammeln_bis], [true, -1.0])
	await create_timer(1.5).timeout
	pruefe("Kampfbeginn: brennt weiter", wf.brennt(spiel.karte, f), true)

## Tipp ins Bild: die brennende Fackel trifft nur, wer sie selbst antippt, der Boden im Umkreis der dunklen führt nicht mehr zu ihr
func _tippen() -> void:
	for f: Dictionary in wf.daten()["orte"]["cave"]:
		await _hin("cave", wf.kachel(f["vor"]), "DOWN")
		if wf.halter(spiel.gebiet, f) == null and OS.get_environment("KERNTEST") == "1":     # ohne gebaute Höhle hängt kein Halter; nur der Kerntest darf das (logik.py)
			print("ohne gebaute Höhle: Antippen nicht geprüft")
			return
		spiel.set_process(false)
		var kam: Kamera = spiel.kamera
		var fl: Vector3 = wf.flamme_ort(spiel.gebiet, f)
		var vorn: Vector2i = wf.kachel(f["vor"]) - wf.kachel(f["wand"])     # Felder hinter der Wand verdeckt sie
		var treffer := {}
		for an: bool in [false, true]:
			_setze(f, an)
			var auf := 0; var daneben := 0; var boden := 0
			for grad in range(0, 360, 45):
				kam.gieren = grad; kam.gieren_ziel = grad; kam.zoom = Kamera.FERN; kam.size = Kamera.FERN
				for i in 3: kam.folge(1.0)
				var p := kam.unproject_position(fl)
				if not spiel.wandfackel_bei(p).is_empty(): auf += 1
				if not spiel.wandfackel_bei(p + Vector2(20, 0) * AktionsKnopf.DP).is_empty(): daneben += 1
				for y in spiel.karte.hoehe:
					for x in spiel.karte.breite:
						if Vector2(Vector2i(x, y) - wf.kachel(f["wand"])).dot(vorn) > 0.0 and spiel.karte.begehbar(Vector2i(x, y)) and not spiel.wandfackel_bei(kam.unproject_position(spiel.karte.kachel_pos(Vector2i(x, y)))).is_empty(): boden += 1
			treffer[an] = [auf, daneben, boden]
		print("Tipp %s: dunkel %s, brennt %s [auf sie, 20 dp daneben, Feldmitten], je 8 Blicke" % [f["id"], treffer[false], treffer[true]])
		pruefe("dunkel wie bisher", treffer[false].slice(0, 2), [8, 8])
		pruefe("brennt: von vorn auf sie ja, daneben nein, kein Feld vor der Wand", [treffer[true][0] >= 3, treffer[true][1], treffer[true][2]], [true, 0, 0])
		_setze(f, false)
		spiel.set_process(true)

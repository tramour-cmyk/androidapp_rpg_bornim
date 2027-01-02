extends SceneTree
# 492 ohne Bild: Blutzahnhoehle begehbar wie alt (Story.kt:735). Aus dem Flüsterwald durch den Hoehlenmund (10, 0) in die Hoehle
# (Grundriss hoehle.py: innen, Raumlicht mit Fackeln, Feuer, Pilzen, Kristallen; Waende hoch und niedrig), beim ersten Mal die Zeile
# „Ein modriger Geruch …“; das Gitter (10/11, 5) verschlossen, mit dem rostigen Schluessel auf (Fluegel schwenken), dann begehbar;
# vor Graks Halle (Zeile 4) spricht Grak und kaempft (GRAK); Lyra (8, 1) angesprochen nach Grak: Ketten, Segen, Weihwasser, dann
# geht sie durch das Gitter bis (10, 7) und ist fort (LYRA_GONE); drei Truhen; Monster der Hoehle; zurueck in den Wald.
# Krogg (16, 9) und sein Kampf brauchen das Modell des Grottenschrats (494, Jerry): ohne Modell nur gemeldet.
# Braucht godot/daten wie im Bau (tools/godot/wald_daten.sh). Massgeblich ist die Zeile HOEHLE492.

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

# Shader-Parameter, nie gesetzt = 0
func par(m: ShaderMaterial, k: String) -> float:
	var v: Variant = m.get_shader_parameter(k)
	return 0.0 if v == null else float(v)

func _initialize() -> void:
	_lauf.call_deferred()

# wie am Handy: jede Zeile antippen, bis die Szene vorbei ist
func durch(spiel) -> void:
	for i in 80:
		if not spiel.ui.spricht() and spiel.szene.is_empty(): return
		spiel.ui.naechste()
		await process_frame

func person(spiel, id: String):
	for l in spiel.leute.get_children():
		if l is Leute and String(l.daten.get("id", "")) == id: return l
	return null

# 1261: jeder Streuner näher als r (Schachbrett) an mitte zieht samt Heim auf ein freies Feld mindestens r + 4 weg (streift 3 ums Heim)
func raeume(spiel, mitte: Vector2i, r: int) -> void:
	var h: Herde = spiel.herde
	if h == null: return
	var k: Karte = spiel.karte
	for s in h.liste:
		var d: Vector2i = s.kachel - mitte
		if maxi(absi(d.x), absi(d.y)) >= r + 4 and maxi(absi(s.heim.x - mitte.x), absi(s.heim.y - mitte.y)) >= r + 4: continue
		for y in k.hoehe:
			var gefunden := false
			for x in k.breite:
				var p := Vector2i(x, y)
				if maxi(absi(p.x - mitte.x), absi(p.y - mitte.y)) < r + 4 or not h.frei(p, s): continue
				s.kachel = p; s.heim = p; s.von = p
				s.gang = null; s.jagt = false; s.heimweg = false
				gefunden = true
				break
			if gefunden: break
	for s in h.liste:
		var d: Vector2i = s.kachel - mitte
		pruefe(maxi(absi(d.x), absi(d.y)) >= r, "Streuner fern von Gitter und Lyras Weg (1261): %s %s" % [s.art, s.kachel])

func _lauf() -> void:
	var spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.betrete("forest", Vector2i(10, 1), "UP")
	for i in 3: await process_frame
	var mund: Dictionary = spiel.karte.ausgang(Vector2i(10, 0))
	pruefe(String(mund.get("ziel", {}).get("karte", "")) == "cave" and spiel.karte.tuer(Vector2i(10, 0)), "Hoehlenmund (10, 0) im Wald fuehrt in die Hoehle")
	await spiel.geh_hinaus(mund)
	for i in 5: await process_frame
	# 1195 (Läufe 441, 442 rot, 437 auf demselben Stand grün): der Held wartet hier bis 30 s neben den Monstern der Höhle; griff eines
	# an (Herde, Hinterhalt), lief schon ein Kampf, der eigene Kampf unten bekam von der Sperre 1025 „NONE“ und die Welt war noch in
	# der Blende des fremden. Die Monster lassen den Helden hier in Ruhe (herde.aus wie die Bildläufe); den Kampf startet nur der Test
	if spiel.herde: spiel.herde.aus = true
	# 1261 (Lauf 480 rot): die Streuner stehen zufällig (herde.gd neu, ohne Seed); einer neben (10, 6) machte aus „Aufschließen“ FIGHT
	# (spiel.gd monster_vorn). Wer um Gitter und Lyras Weg steht, kommt mit seinem Heim weit weg; die Zahl bleibt
	raeume(spiel, Vector2i(10, 4), 4)
	pruefe(spiel.karte.id == "cave" and spiel.held.kachel == Vector2i(10, 18), "in der Hoehle am Eingang (10, 18): %s %s" % [spiel.karte.id, spiel.held.kachel])
	pruefe(spiel.gebiet.raumlicht != null and spiel.licht.innen and spiel.licht.hoehle, "Grundriss mit Raumlicht, Licht der Hoehle")
	var ca := spiel.licht.welt.camera_attributes as CameraAttributesPractical   # 1303: Belichtung statt Hebung nach dem Bild
	pruefe(ca != null and is_equal_approx(ca.exposure_multiplier, Licht.HOEHLE_BELICHTUNG) and is_equal_approx(spiel.licht.env.adjustment_brightness, 1.0), "1303 Hoehle: Belichtung x%s, keine Hebung nach dem Bild" % (ca.exposure_multiplier if ca else "-"))
	pruefe(spiel.ui.spricht(), "beim ersten Betreten spricht die Hoehle")
	await durch(spiel)
	pruefe(spiel.zustand.has("cave_seen"), "beim ersten Betreten: „Ein modriger Geruch …“ (cave_seen)")
	var rl: Raumlicht = spiel.gebiet.raumlicht
	var arten := {}
	for c in rl.get_children():
		if c is OmniLight3D: arten[String(c.get_meta("art", "schein"))] = arten.get(String(c.get_meta("art", "schein")), 0) + 1
	pruefe(arten.get("fackel", 0) == 2 and arten.get("kamin", 0) == 1, "zwei Fackeln, ein Lagerfeuer: %s" % arten)
	pruefe(rl.waende.size() > 20 and rl.waende.all(func(w): return w[0] != null and w[1] != null), "Waende hoch und niedrig je Lauf: %d" % rl.waende.size())
	# 1423 (Chef 16.11., 13:08, 13:32 „Zwischenwandproblem“): jede hohe Wand steht hoch, auch die duenne zwischen zwei Raeumen (vorher
	# 80 cm); verdeckt sie den Helden, wird sie als Ganzes halb durchsichtig (gebiet.gd Gruppe)
	var niedrig := []
	for w in rl.waende:
		var hm := w[0] as MeshInstance3D
		if hm and hm.get_aabb().size.y < 2.2: niedrig.append("%s %.2f m" % [hm.name, hm.get_aabb().size.y])
	pruefe(niedrig.is_empty(), "hohe Fassung jeder Wand mindestens 2,2 m: %s" % [niedrig])
	var wandgruppen: Array = spiel.gebiet.gruppen.keys().filter(func(k): return String(k).contains("Wand_"))
	pruefe(wandgruppen.size() > 10, "duenne Waende blenden durch (Gruppe): %d" % wandgruppen.size())
	spiel.held.setze(Vector2i(15, 11), "UP"); spiel.kamera.springe()
	for i in 6: await physics_frame
	var durch: Array = wandgruppen.filter(func(k): return float(spiel.gebiet.gruppen[k]["ziel"]) < 1.0)
	pruefe(durch.size() >= 1, "Held bei Krogg (15, 11) hinter der Wand zum Lager: durchsichtig %s" % [durch])
	await create_timer(0.5).timeout
	if durch.size() >= 1:   # 1423: Loch um den Helden (cut_on) statt halb durchsichtig (weg)
		var wm: ShaderMaterial = spiel.gebiet.gruppen[durch[0]]["mats"][0]["m"]
		var cp: Vector3 = wm.get_shader_parameter("cut_pos")
		pruefe(par(wm, "cut_on") > 0.5 and par(wm, "weg") < 0.5 and wm.next_pass != null
			and cp.distance_to(spiel.held.global_position) < 1.2, "Wand oeffnet ein Loch um den Helden (cut_on, Durchgaenge, cut_pos am Helden)")
	# 1423b (t296.1, Chef 17.11., 11:01: am Handy kein Loch, Held bis auf den Haaransatz hinter der Wand): Lage 296.1 (Westfluegel,
	# Kachel 2/11 nach rechts): jede Wand, die Brust oder Kopf zur Kamera hin verdeckt (Dreiecke beidseitig), oeffnet sich; vorher traf der
	# Strahl die einseitige Wand von hinten nicht (Gruppe_Wand_N_hoch_2)
	spiel.held.setze(Vector2i(2, 11), "RIGHT"); spiel.kamera.springe()
	for i in 6: await physics_frame
	var verdeckt := []
	var zur: Vector3 = spiel.kamera.global_basis.z
	for k in wandgruppen:
		var mi := spiel.gebiet.find_child(String(k), true, false) as MeshInstance3D
		if mi == null: continue
		var tm := mi.mesh.generate_triangle_mesh()
		var inv := mi.global_transform.affine_inverse()
		for h in [1.4, 1.7]:   # Brust und Kopf (nur die Huefte verdeckt: bleibt, wie beim Haus, gebiet.gd 4 von 9 Strahlen)
			var von: Vector3 = spiel.held.global_position + Vector3(0, h, 0)
			var t = tm.intersect_segment(inv * von, inv * (von + zur * 30.0)) if tm else null
			if t and t.size() > 0 and float(spiel.gebiet.gruppen[k]["ziel"]) >= 1.0: verdeckt.append("%s (%.2f m)" % [k, h]); break
	pruefe(verdeckt.is_empty(), "Lage 296.1 (2, 11): jede verdeckende Wand oeffnet sich: zu %s" % [verdeckt])
	spiel.held.setze(Vector2i(10, 18), "UP"); spiel.kamera.springe()
	for i in 6: await physics_frame
	durch = wandgruppen.filter(func(k): return float(spiel.gebiet.gruppen[k]["ziel"]) < 1.0)
	pruefe(durch.is_empty(), "am Eingang (10, 18) deckt jede Wand: %s" % [durch])
	await create_timer(0.5).timeout
	var offen: Array = wandgruppen.filter(func(k): return par(spiel.gebiet.gruppen[k]["mats"][0]["m"], "cut_on") > 0.5)
	pruefe(offen.is_empty(), "am Eingang kein Loch mehr: %s" % [offen])
	pruefe(spiel.held.fackel_kraft > 2.0,"Fackel des Helden brennt in der Hoehle auch am Tag: %.2f" % spiel.held.fackel_kraft)
	# Gitter
	var gl := spiel.gebiet.find_child("Gitter_L", true, false) as Node3D
	pruefe(gl != null and absf(gl.rotation.y) < 0.01, "Gitter zu (Gitter_L an der Angel)")
	pruefe(not spiel.karte.begehbar(Vector2i(10, 5)), "Gitter sperrt (10, 5)")
	var zu: Array = Geschichte.gitter(spiel.zustand)
	# seit 504 (main) haengt an jedem Satz mit Varianten ein Befehl „variante“: nur die gesagten Saetze zaehlen
	var gesagt := zu.filter(func(b): return String(b["art"]) == "sagen")
	pruefe(gesagt.size() == 1 and String(gesagt[0]["text"]["de"]).begins_with("Ein schweres Eisengitter") and not spiel.zustand.has(Geschichte.GATE_OPEN), "ohne Schluessel: „Ein schweres Eisengitter. Es ist verschlossen.“")
	spiel.zustand.dazu("rusty_key")
	spiel.held.setze(Vector2i(10, 6), "UP")
	pruefe(spiel.angebot(Vector2i(10, 6))[0] == "UNLOCK", "vor dem Gitter bietet der Knopf „Aufschließen“ (Navigation UNLOCK): %s" % [spiel.angebot(Vector2i(10, 6))])
	spiel._aktion()   # 492: mit dem Knopf, wie alt Game.gate
	await durch(spiel)
	for i in 3: await process_frame
	pruefe(spiel.zustand.has(Geschichte.GATE_OPEN) and spiel.zustand.anzahl("rusty_key") == 0, "mit dem rostigen Schluessel: Gitter offen, Schluessel weg")
	await create_timer(1.6).timeout
	pruefe(gl != null and gl.rotation.y > 1.5, "Fluegel aufgeschwenkt: %.2f" % (gl.rotation.y if gl else 0.0))
	pruefe(spiel.karte.begehbar(Vector2i(10, 5)) and spiel.karte.begehbar(Vector2i(11, 5)), "durch das offene Gitter")
	pruefe(spiel.angebot(Vector2i(10, 6))[0] != "UNLOCK", "offenes Gitter ohne „Aufschließen“")
	# Grak vor seiner Halle
	var vor: Array = Geschichte.ausloeser("cave", Vector2i(10, 4), spiel.zustand)
	var kampf: Array = vor.filter(func(c): return String(c["art"]) == "kampf")
	pruefe(kampf.size() == 1 and String(kampf[0]["monster"]) == "hobgoblin_captain" and Streuner.GRUPPE.get("hobgoblin_captain", "") == "GRAK", "vor der Halle: Grak spricht und kaempft (GRAK)")
	var grak = person(spiel, "grak")
	if Streuner.da("hobgoblin_captain"): pruefe(grak != null and grak.kachel == Vector2i(10, 2), "Grak (10, 2) mit Modell")
	else: print("Hinweis: ohne Modell hobgoblin_captain kein Grak auf der Karte (Jerry, godot-kampf.yml, abgeschaltet 16.12.)")
	# Lyra
	var lyra = person(spiel, "lyra_cave")
	pruefe(lyra != null and lyra.kachel == Vector2i(8, 1) and lyra.modell != null, "Lyra (8, 1) als Figur lyra")
	spiel.zustand.setze(Geschichte.GRAK_DEFEATED)
	spiel.zustand.dazu("grak_key")
	var ly: Array = Geschichte.gespraech("lyra_cave", spiel.zustand)
	pruefe(ly.any(func(c): return String(c["art"]) == "geben" or String(c.get("ding", "")) == "holy_water") or ly.size() > 6, "Lyra nach Grak: Ketten, Segen, Weihwasser (%d Befehle)" % ly.size())
	spiel.spiele(ly)
	await durch(spiel)
	pruefe(spiel.zustand.has(Geschichte.LYRA_RESCUED) and spiel.zustand.anzahl("holy_water") >= 2, "Lyra befreit, zwei Weihwasser")
	spiel.held.setze(Vector2i(4, 10), "UP")
	var t0 := Time.get_ticks_msec()
	while not spiel.zustand.has(Geschichte.LYRA_GONE) and Time.get_ticks_msec() - t0 < 30000: await process_frame
	pruefe(spiel.zustand.has(Geschichte.LYRA_GONE) and lyra != null and not lyra.visible, "Lyra geht durch das Gitter bis (10, 7) und ist fort (%d ms)" % (Time.get_ticks_msec() - t0))
	# Krogg
	if Streuner.da("bugbear"): pruefe(person(spiel, "krogg") != null, "Krogg (16, 9) mit Modell")
	else: print("Hinweis: ohne Modell bugbear (494, Jerry) kein Krogg und kein Schluessel")
	# Truhen, Monster
	var kisten := 0
	for t in [Vector2i(3, 8), Vector2i(18, 8), Vector2i(4, 14), Vector2i(9, 1)]:
		if not spiel.kiste(t).is_empty(): kisten += 1
	pruefe(kisten == 4, "vier Truhen: %d" % kisten)
	var h: Herde = spiel.herde
	pruefe(h != null and h.liste.size() >= 1 and h.liste.size() <= 6, "Monster der Hoehle (alt 6, ohne Modell weniger): %d" % (h.liste.size() if h else -1))
	# 1104 (Chef 13.11., 09:09, t281.11): ein Kampf in der Hoehle endet, danach ist die Welt wieder zu sehen (vorher brach
	# kampf_im_wald an lage["platz"] ab, die Welt blieb schwarz)
	pruefe(not spiel.kampf_laeuft, "vor dem Kampf laeuft kein anderer (1195)")
	var fertig := [false, "?"]
	var kf := func():
		fertig[1] = await spiel.kampf_im_wald(spiel.held.kachel, "WOLF")
		fertig[0] = true
	kf.call()
	var gestartet := false
	for i in 300:
		await process_frame
		var a: Array = spiel.get_children().filter(func(n): return n.has_method("_fertig") and n.get("kampf") != null)
		if not a.is_empty() and a[0].kampf.is_inside_tree():
			gestartet = true
			for j in 20: await process_frame
			a[0]._fertig("WON")
			break
	for i in 120:
		if fertig[0]: break
		await process_frame
	pruefe(gestartet and fertig[0] and String(fertig[1]) == "WON", "Kampf in der Hoehle endet: gestartet %s, zurueck %s mit %s" % [gestartet, fertig[0], fertig[1]])
	pruefe(spiel.visible and spiel.ui.visible and spiel.karte.id == "cave", "nach dem Kampf: Hoehle wieder zu sehen (Welt %s, Bedienung %s)" % [spiel.visible, spiel.ui.visible])
	for e: String in ["AGAIN", "FLED", "WON"]: await belichtung_im_kampf(spiel, e)
	# zurueck
	var raus: Dictionary = spiel.karte.ausgang(Vector2i(10, 19))
	pruefe(String(raus.get("ziel", {}).get("karte", "")) == "forest", "Ausgang (10, 19) in den Wald")
	await spiel.geh_hinaus(raus)
	for i in 5: await process_frame
	pruefe(spiel.karte.id == "forest" and spiel.held.kachel == Vector2i(10, 1), "zurueck im Flüsterwald (10, 1): %s %s" % [spiel.karte.id, spiel.held.kachel])
	# auch ohne Höhle kommt im Kampf nichts von der Welt zurück: Wald und Haus
	if spiel.herde: spiel.herde.aus = true
	await belichtung_im_kampf(spiel, "FLED")
	var haus: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))["karten"]["village"]
	for a in haus["ausgaenge"]:
		if String(a["ziel"]["karte"]) != "inn": continue
		spiel.betrete("inn", Vector2i(int(a["ziel"]["x"]), int(a["ziel"]["y"])), "UP")
		break
	for i in 5: await process_frame
	pruefe(spiel.karte.id == "inn" and spiel.licht.innen and not spiel.licht.hoehle, "in der Schenke: %s" % spiel.karte.id)
	await durch(spiel)
	await belichtung_im_kampf(spiel, "FLED")
	spiel.betrete("cave", Vector2i(10, 18), "UP")     # zuletzt: die Niederlage führt aus der Höhle fort
	if spiel.herde: spiel.herde.aus = true
	for i in 5: await process_frame
	await belichtung_im_kampf(spiel, "LOST")
	_ende()

# K1-132 (Chef, t337: in der Höhle „mit 2 Fackeln schon sehr hell“): ein Kampf am Ort mit dem Ausgang [ende], in der Abenddämmerung: im
# Kampf läuft die Uhr weiter und ändert das Ziellicht, trotzdem gelten weder Belichtung noch Umgebung der Welt; danach gelten wieder die
# des Orts, und das Licht passt beim ersten Bild der Welt zur neuen Uhrzeit
func belichtung_im_kampf(spiel, ende: String) -> void:
	var welt: WorldEnvironment = spiel.licht.welt
	spiel.zustand.minuten = 19 * 60 + 30
	spiel.zustand.uhr_rest = 0.0
	spiel.licht_nach_uhr(true)
	await process_frame
	var fall := "K1-132 %s %s" % [spiel.karte.id, ende]
	var vorher := welt.camera_attributes
	var umwelt := welt.environment
	pruefe((vorher != null) == spiel.licht.hoehle and umwelt != null, "%s: vor dem Kampf belichtet nur die Hoehle laenger" % fall)
	var fertig := [false]
	var kf := func():
		await spiel.kampf_im_wald(spiel.held.kachel, "WOLF")
		fertig[0] = true
	kf.call()
	var im_kampf := false
	var gewechselt := false
	for i in 300:
		await process_frame
		var a: Array = spiel.get_children().filter(func(n): return n.has_method("_fertig") and n.get("kampf") != null)
		if not a.is_empty() and a[0].kampf.is_inside_tree():
			im_kampf = true
			var ziel: float = spiel.licht.ziel
			var ab := Time.get_ticks_msec()
			while Time.get_ticks_msec() - ab < 3500:     # eine Spielminute dauert 1 s: mehrere Wechsel
				await process_frame
				im_kampf = im_kampf and welt.camera_attributes == null and welt.environment == null
			gewechselt = spiel.licht.ziel > ziel
			spiel.zustand.minuten += 45     # langer Kampf: danach ist es deutlich dunkler
			for j in 20:
				await process_frame
				im_kampf = im_kampf and welt.camera_attributes == null and welt.environment == null
			a[0]._fertig(ende)
			break
	pruefe(gewechselt, "%s: das Ziellicht wechselt waehrend des Kampfs" % fall)
	pruefe(im_kampf, "%s: im Kampf gelten weder Belichtung noch Umgebung der Welt (%s, %s)" % [fall, welt.camera_attributes, welt.environment])
	var erstes := -1.0     # Abstand des Lichts von der Uhr, sobald die Welt wieder zu sehen ist
	for i in 1200:
		if erstes < 0.0 and spiel.visible: erstes = absf(spiel.licht.nacht - Licht.nacht_um(spiel.zustand.minuten))
		if fertig[0]: break
		if spiel.ui.spricht(): spiel.ui.naechste()
		await process_frame
	pruefe(erstes >= 0.0 and erstes < 0.02, "%s: das Licht passt gleich nach dem Kampf zur Uhr (Abstand %.3f)" % [fall, erstes])
	pruefe(fertig[0] and welt.environment == umwelt and (welt.camera_attributes != null) == spiel.licht.hoehle, "%s: danach gilt wieder die Belichtung des Orts (%s, %s)" % [fall, spiel.karte.id, welt.camera_attributes])
	pruefe(spiel.licht.is_processing(), "%s: das Licht folgt wieder der Uhr" % fall)

func _ende() -> void:
	print("HOEHLE492 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

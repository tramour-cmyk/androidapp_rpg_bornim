# Kampf lesbar (PROJEKTPLAN 2.3 (i), Bau B, Chef 08.12., 15:04 über Sokrates): Vorzeichen und Erklärung der Kerben durch die echte
# Oberfläche. Wachsoldat und Heiler gegen zwei Wölfe (schnell), Kerbensystem an nur in diesem Lauf (probe.gd kerbe_an):
#   Zug 1: Tipp auf den Wolf (heran, danach nah)
#   Zug 2: Tipp auf den Helden, Tipp auf „zurück“: Planzeilen im Bericht mit der Warnung [1353.tip.loesen] (Wölfe setzen nach);
#          langer Druck auf Gegenschlag und auf die Kerben am Fuß: Tipps [1267.tip.*]; Tipp auf Wehr: die Warnung geht weg (Regel 3)
# Prüft: Warnung nur beim Lösen aus nah mit schnellem Gegner und nicht in Wehr; Namen am Daumen; Fenster im ersten Kampf (E2);
# Leiste verteilt genau die Kerben (keine Zeile „Lösen 1 · …“ mehr, Chef 15.12., 09:45); Tipps ohne offene Platzhalter (Texte abgenommen, Chef 08.12., 17:17).
# Zeilen „LESBAR …“, Exit 1 bei Fehler.
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/kampf_lesbar.gd  (SEED=7; BILDER=<Ordner> mit Bild)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Kerbbild = preload("res://kampf/kerbbild.gd")
const FPS := 30.0

var kf
var n := 0
var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d


func _warte(bilder: int) -> void:
	for i in bilder:
		await process_frame
		n += 1


func _pruef(ok: bool, was: String) -> void:
	print("LESBAR %s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _lauf() -> void:
	if DisplayServer.get_name() == "headless":
		DisplayServer.window_set_size(Vector2i(1080, 2340))
		root.size = Vector2i(1080, 2340)
	var entwurf := true     # alle Texte abgenommen; texte.json „kerben“ hat keinen Entwurf mehr
	var s := int(_env("SEED", "7"))
	seed(s)
	var p = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "CLERIC"
	p.foe = "WOLF2"
	p.kerbe_an = true
	root.add_child(p)
	await process_frame
	p._start(s)
	for i in 4:
		await process_frame
	kf = p.fight
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	kf.mars.find("merc").auto = true
	while kf.verhuellt:
		await _warte(1)
	var K = kf.ui.kerbe
	var zug := 0
	while n < int(FPS) * 240 and zug < 2:
		await _warte(1)
		_ring()
		if kf.mars.outcome != "ONGOING":
			break
		if kf.busy or kf.playing or not kf.beats.is_empty():
			continue
		var f = kf.mars.current()
		if f == null or f.id != "hero":
			continue
		zug += 1
		await _warte(6)
		var ziel = kf.mars.gk.vorschlag_ziel(f)
		if zug == 1:
			var erklaert: bool = kf.ui.tip_offen and K.text("erster_kampf") != "" and kf.ui.tip.text == K.text("erster_kampf")
			_pruef(erklaert == entwurf, "Erklärung im ersten Kampf als Fenster %s" % erklaert)
			if erklaert:
				var u_erst: float = kf.ui.tip.position.y + kf.ui.tip.get_combined_minimum_size().y
				kf.ui.show_tip("x")     # ein gewöhnliches Erklärfenster zum Vergleich: gleiche Unterkante (833 A, über Würfel und Raster)
				var u_tipp: float = kf.ui.tip.position.y + kf.ui.tip.get_combined_minimum_size().y
				kf.ui.show_tip(K.text("erster_kampf"), true)
				_pruef(absf(u_erst - u_tipp) < 2.0 and u_tipp > kf.ui.kampfort.scene_rect().size.y * 0.7,
					"Fenster unten wie jedes Erklärfenster (Unterkante %.0f, Tipp %.0f)" % [u_erst, u_tipp])
				await _warte(int(8 * FPS))     # keine Uhr: nach 8 s noch offen
				_pruef(kf.ui.tip_offen, "Fenster bleibt ohne Tipp")
				await _knips("1-erster-zug")
				var ev := InputEventMouseButton.new()
				ev.button_index = MOUSE_BUTTON_LEFT
				ev.pressed = true
				kf.ui.tip.gui_input.emit(ev)
				_pruef(not kf.ui.tip_offen, "ein Tipp schließt das Fenster")
				_pruef(kf.ui.kampfort.flaggen.has(kf.ui.HINWEIS_KERBEN), "Flagge im Spielstand gesetzt")
			await _tipp(_auf(kf.figures[ziel.id]))
			await _warte(3)
			await _tipp(_auf(kf.figures[ziel.id]))     # (6) Chef 13.12., 22:09: der zweite Tipp aufs selbe Ziel löst aus
			continue
		var nah: bool = kf.mars.gk.gegner().any(func(g): return g.standing() and kf.mars.gk.ab(g, f) == Kerbe.NAH)
		_pruef(nah, "Zug 2: der Held steht nah")
		# Chef 09.12., 11:49 („Ja zu Reaktion“): der Knopf erklärt sich in einem Satz; seit Chef 14.12., 18:26 (Kerbholz in der Leiste)
		# heißt er „Zug beenden“ (alle übrigen Kerben in die Reaktion, ausgelöst mit Bestätigen)
		var rk: Array = kf.ui.find_children("*", "Button", true, false).filter(func(x): return (x as Button).is_visible_in_tree() and (x as Button).text == "ZUG BEENDEN")
		var rt: Array = kf.ui._kerb_tip("tip.reaktion", [])
		_pruef(rk.size() == 1 and rt.size() == 2 and String(rt[0]) == "Du greifst nicht an, und deine Kerben warten bis zu deinem nächsten Zug auf den Gegner."
			and String(rt[1]).begins_with("You do not attack"), "Knopf ZUG BEENDEN mit Hilfetext (%d Knöpfe) %s" % [rk.size(), str(rt)])
		if rk.size() == 1:
			kf.ui.show_tip(String(rt[0]))
			await _warte(3)
			await _knips("0-reaktion")
			kf.ui.tip.visible = false
			kf.ui.tip_offen = false
			await _warte(2)
		_pruef(not _warnt(K), "ohne Lösen keine Warnung")
		await _tipp(_auf(kf.figures[f.id]))
		await _warte(3)
		_pruef(K.text("name.gegenschlag") == "Gegenschlag" and K.symbol_rects.has(Kerbe.GEGENSCHLAG), "Name am Zeichen Gegenschlag")
		# Chef 09.12., 13:42: die Ziffern der Schlagfolge erklären sich bei langem Druck ([1267.tip.ziffern])
		var ueber := 0
		for i in K.ziffer_rects.size():
			for j in range(i + 1, K.ziffer_rects.size()):
				if (K.ziffer_rects[i] as Rect2).intersects(K.ziffer_rects[j]): ueber += 1
		_pruef(ueber == 0 and K.ziffer_rects.size() >= 2, "Ziffern von %d Figuren überlappen sich nicht (%d Überlappungen)" % [K.ziffer_rects.size(), ueber])
		var tzf: String = K.tip_an(K.ziffer_rects[0].get_center()) if not K.ziffer_rects.is_empty() else ""
		_pruef(tzf == "So schlagen alle der Reihe nach zu, wenn du jetzt einen Gegner angreifst.", "langer Druck Ziffern (%d Felder): %s" % [K.ziffer_rects.size(), tzf])
		if tzf != "":
			kf.ui.show_tip(tzf)
			await _warte(3)
			await _knips("0b-tipp-ziffern")
			kf.ui.tip.visible = false
			kf.ui.tip_offen = false
			await _warte(2)
		await _tipp(_zeichen(Kerbbild.ZURUECK))
		await _warte(3)
		_pruef(_warnt(K), "Lösen aus nah gegen schnelle Wölfe, Gegenschlag: Warnung %s" % str(K.planzeilen()))
		# Chef 15.12., 09:45 („1 Nur unten“): keine Zeile „Lösen 1 · …“ mehr; die Felder der Leiste verteilen genau die Kerben
		var zeile: bool = K.planzeilen().any(func(z): return String(z[0]).contains(" · "))
		_pruef(not zeile, "keine Zeile „Lösen 1 · …“ neben der Leiste: %s" % str(K.planzeilen()))
		var fe: Array = K.felder(f)
		_pruef(fe.size() == int(f.gl.kerben), "Leiste zählt %d von %d Kerben %s" % [fe.size(), int(f.gl.kerben), str(fe)])
		var im_frei: bool = K.zurueck <= int(f.gl.get("frei", 0))     # R1: erst die freien Felder, dann je Feld eine Kerbe
		_pruef(im_frei == not fe.any(func(e): return e[0] == "weg"), "Weg in der Leiste nur über den freien Schritt hinaus (zurück %d, frei %d)" % [K.zurueck, int(f.gl.get("frei", 0))])
		await _knips("2-zurueck-warnung")
		var tz: String = kf.ui.scene_tip(_zeichen(Kerbbild.ZURUECK))
		_pruef(tz.begins_with("Du löst dich aus dem Nahkampf") and not tz.contains("{"), "langer Druck zurück: [1353.tip.loesen] neu, Platzhalter gefüllt")
		kf.ui.show_tip(tz)
		await _warte(3)
		await _knips("3b-tipp-zurueck")
		kf.ui.tip_schliessen()
		var tg: String = kf.ui.scene_tip(_zeichen(Kerbe.GEGENSCHLAG))
		_pruef(tg == K.text("tip.gegenschlag") and tg.begins_with("Kommt ein Gegner"), "langer Druck Gegenschlag: [1267.tip.gegenschlag]")
		kf.ui.show_tip(tg)
		await _warte(3)
		await _knips("3-tipp-gegenschlag")
		kf.ui.tip_schliessen()
		# Chef 15.12., 09:45 („1 Nur unten“): beim Planen keine Kerben am Fuß; ihre Erklärung hängt an den Kerbfeldern der Leiste
		_pruef(not K.holz_rects.has("hero"), "beim Planen keine Kerben am Fuß des Helden")
		var tk := ""
		for x in kf.ui.orders.find_children("*", "Button", true, false):
			if x.has_meta("kerbfeld") and not String(x.get_meta("kerbfeld")) in [Kerbe.GEGENSCHLAG, Kerbe.WACHSCHUSS, Kerbe.WEHR, Kerbbild.NACH]:
				tk = str((x.get_meta("tip", ["", ""]) as Array)[kf.ui.lang])
				break
		_pruef(tk.begins_with("Deine Kerben für diesen Zug") and tk.contains("das Lösen aus dem Nahkampf und je 3 Schritte"), "langer Druck Kerben: [1267.tip.kerben] neu")
		kf.ui.show_tip(tk)
		await _warte(3)
		await _knips("4-tipp-kerben")
		kf.ui.tip_schliessen()
		await _tipp(_zeichen(Kerbe.WEHR))
		await _warte(3)
		_pruef(not _warnt(K), "in Wehr setzt keiner nach: keine Warnung")
		await _knips("5-wehr")
		await _tipp(_auf(kf.figures[ziel.id]))
	_pruef(zug == 2, "zwei Züge gespielt")
	print("LESBAR %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)


func _warnt(K) -> bool:
	return K.planzeilen().any(func(z): return String(z[0]) == K.text("warnung"))


func _knips(name: String) -> void:
	var dir := _env("BILDER", "")
	if dir == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [dir, name])


var _ring_seit := -1
func _ring() -> void:
	if kf.ring_open:
		if _ring_seit < 0:
			_ring_seit = n
		elif n - _ring_seit >= int(kf.RING_MS * kf.ring_faktor / 1000.0 * FPS):
			kf._answer_ring(Mars.GOOD)
	else:
		_ring_seit = -1


func _auf(fig) -> Vector2:
	return kf.ui._foot(fig) - Vector2(0, kf.ui._tall(fig) * 0.45)


func _zeichen(art: String) -> Vector2:
	var r = kf.ui.kerbe.symbol_rects.get(art)
	if r == null:
		_pruef(false, "Zeichen %s nicht im Daumenmenü" % art)
		return Vector2(-100, -100)
	return (r as Rect2).get_center()


func _tipp(p: Vector2) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.position = p
	ev.pressed = true
	ev.device = 0
	kf.ui._scene_input(ev)
	await _warte(3)
	var ev2 := ev.duplicate()
	ev2.pressed = false
	kf.ui._scene_input(ev2)

extends SceneTree
# K1-088: Der Stufenaufstieg fällt im Siegfenster auf (kampf_ui.gd _ende_833): größer als die übrigen Zeilen und in Stil.BRIGHT, mit
# Luft darüber und darunter; Wortlaut und Reihenfolge der Zeilen bleiben die des Lohns (lohn.gd), alles bleibt im Bild.
# Echter Weg: aufruf.gd starte, Kampf als Sieg beendet (test_end), Lohn aus lohn.gd, dann die Zeilen im Fenster gelesen.
# Aufruf im Ordner godot: --headless --path . -s res://tests/aufstieg_siegfenster_k1_088.gd   (Ende 0 = alles richtig)
# Bilder: BILD=<Ordner> NAME=<alt|neu>, ohne --headless, --rendering-method mobile --resolution 1080x2340 (360 dp)
const Aufruf = preload("res://kampf/aufruf.gd")
const Lohn = preload("res://regeln/lohn.gd")

var fehler := 0

func _initialize() -> void: _lauf.call_deferred()

func pruefe(was: String, gut: bool, wie := "") -> void:
	if not gut: fehler += 1; print("FALSCH %s %s" % [was, wie])
	else: print("ok %s" % was)

func _beute(_mars) -> Array:
	return [{"gear": {"rarity": "RARE"}, "name": "Meisterhaftes Kettenhemd der unbeugsamen Wacht", "rarity": "Selten"},
		{"gear": {"rarity": "EPIC"}, "name": "Zweihändiges Großschwert des Blutzahn-Häuptlings", "rarity": "Episch"},
		{"gear": {"rarity": "UNCOMMON"}, "name": "Verstärkte Lederhandschuhe der Fährtenleser", "rarity": "Ungewöhnlich"}]

## [stufen]: wie viele Stufen der Sieg bringt; [lang]: Beute mit langen Namen, Verlust nach „Schnell“, Söldner bewusstlos
func _fall(name_: String, stufe: int, stufen: int, lang: bool, faktor: float) -> void:
	Stil.schriftfaktor = faktor
	Stil.SP = AktionsKnopf.DP * 1.04 * faktor
	var held: Dictionary = Tabellen.lade().probe.FIGHTER.hero
	var stand := Brs.neuer_stand()
	stand["stufe"] = stufe
	if stufen > 0: stand["ep"] = Brs.bedarf(stufe) - 1.0
	var a = Aufruf.new()
	root.add_child(a)
	if not a.starte("GRAK" if lang else "WOLVES", held.hero, null, "wald", "tag", 2, int(held.hp), -1, 7, _beute if lang else Callable(),
			{"eroeffnung": "HERO_FIRST", "stand": stand}):
		pruefe(name_ + ": Kampf kommt", false); return
	for i in 5: await process_frame
	var k = a.kampf
	if lang:
		k.schnell_verlust = {"hero": 17}
		k.mars.knockouts = 1
	pruefe(name_ + ": Siegfenster nach 833 A", k.ui._a833())
	k.test_end(true)
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 30000 and (k.reward.is_empty() or k.busy or k.playing or not k.beats.is_empty()): await process_frame
	for i in 5: await process_frame
	var zeilen: Array = k.reward.get("lines", [])
	pruefe(name_ + ": Aufstiege im Lohn", int(k.reward.get("levels", 0)) == stufen, str(zeilen))
	# die Zeilen des Lohns im Fenster, in ihrer Reihenfolge
	var labels: Array = []
	for l in k.ui.orders.find_children("*", "Label", true, false):
		if zeilen.has(l.text): labels.append(l)
	pruefe(name_ + ": Wortlaut und Reihenfolge wie im Lohn", labels.map(func(l): return l.text) == zeilen, str(labels.map(func(l): return l.text)))
	var auf: Array = []
	for n in range(int(k.reward.level) - int(k.reward.levels) + 1, int(k.reward.level) + 1):
		auf.append(Lohn._f(Lohn.LEVEL_UP, k.mars.lang, [k.mars.all[0].name(k.mars.lang), n]))
	var normal := 0
	for l in labels:
		if not auf.has(l.text): normal = maxi(normal, l.get_theme_font_size("font_size"))
	var gezeigt := 0
	for i in labels.size():
		var l: Label = labels[i]
		var farbe: Color = l.get_theme_color("font_color")
		if not auf.has(l.text):
			pruefe(name_ + ": nur der Aufstieg in BRIGHT", farbe != Stil.BRIGHT, l.text)
			continue
		gezeigt += 1
		var gr: int = l.get_theme_font_size("font_size")
		pruefe(name_ + ": Aufstieg größer als der Rest", gr > normal, "%d gegen %d" % [gr, normal])
		pruefe(name_ + ": Aufstieg in BRIGHT", farbe == Stil.BRIGHT, str(farbe))
		if i > 0 and not auf.has(labels[i - 1].text):
			pruefe(name_ + ": Luft über dem Aufstieg", l.global_position.y > labels[i - 1].get_global_rect().end.y + 1.0)
		if i + 1 < labels.size() and not auf.has(labels[i + 1].text):
			pruefe(name_ + ": Luft unter dem Aufstieg", labels[i + 1].global_position.y > l.get_global_rect().end.y + 1.0)
	pruefe(name_ + ": jeder Aufstieg steht da", gezeigt == stufen, "%d von %d" % [gezeigt, stufen])
	var schirm := Rect2(Vector2.ZERO, root.get_visible_rect().size)
	pruefe(name_ + ": ganz im Bild", schirm.encloses(k.ui.orders.get_global_rect()), "%s in %s" % [k.ui.orders.get_global_rect(), schirm])
	if OS.get_environment("BILD") != "":
		await create_timer(1.5).timeout
		var pfad := "%s/%s_%s.png" % [OS.get_environment("BILD"), OS.get_environment("NAME"), name_]
		print("Bild %s %s" % [pfad, error_string(root.get_texture().get_image().save_png(pfad))])
	k.queue_free()
	a.queue_free()
	for i in 3: await process_frame

func _lauf() -> void:
	root.size = Vector2i(1080, 2340)
	Sprache.setze("de")
	var f0: float = Stil.schriftfaktor
	var sp0: float = Stil.SP
	await _fall("ohne_aufstieg", 3, 0, false, 1.0)
	await _fall("aufstieg", 3, 1, false, 1.0)
	await _fall("lang", 5, 2, true, 1.3)
	Stil.schriftfaktor = f0
	Stil.SP = sp0
	print("AUFSTIEG_K1_088 %d Fehler" % fehler)
	quit(1 if fehler else 0)

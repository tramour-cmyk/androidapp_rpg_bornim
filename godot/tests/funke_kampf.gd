extends SceneTree
# Leuchtfunke im Kampf (Chef 14.12., 10:28: „dass der Leuchtschrank auch im Kampf auf jeden Fall leuchtet. Das ist elementar.“):
# brennt der Funke in der Welt (lage „funke“, spiel.gd), schwebt er im Kampfort über dem Helden (figur.gd _funke_kampf) mit denselben
# Werten wie in der Welt (skripte/funke.gd, daten/funke.json); Licht nach dem Grad der Dunkelheit (Nacht und Höhle voll, Tag aus).
# Ohne Funke kein Licht (Licht im Dunkeln ist Wahl des Spielers). Ohne Bild.
# Aufruf: im Ordner godot mit -s res://tests/funke_kampf.gd -> „FUNKEKAMPF n Fehler“

const Aufruf = preload("res://kampf/aufruf.gd")
var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)

func _initialize() -> void:
	_lauf.call_deferred()

## Kampf starten, Funke am Helden zurück (null ohne); der Aufruf bleibt bis _weg
func _funke_im_kampf(ort: String, zeit: String, funke: bool, mehr := {}) -> Array:
	var a = Aufruf.new()
	root.add_child(a)
	var h = BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat")
	var lage := {"eroeffnung": "HERO_FIRST"}
	if funke: lage["funke"] = true
	lage.merge(mehr)
	if not a.starte("WOLVES", h, null, ort, zeit, 2, -1, -1, 7, Callable(), lage):
		pruefe(false, "Kampf %s %s nicht gestartet" % [ort, zeit])
		return [a, null, null]
	for i in 3: await process_frame
	var k = a.kampf
	var fig = k.figures.get("hero") if k != null else null
	pruefe(fig != null, "keine Heldenfigur (%s %s)" % [ort, zeit])
	var f: Funke = null
	if fig != null:
		for n in fig.find_children("Funke", "", true, false):
			if n is Funke: f = n
	return [a, fig, f]

func _weg(a) -> void:
	if a.kampf: a.kampf.finish()
	await process_frame
	if is_instance_valid(a): a.queue_free()
	await process_frame

func _lauf() -> void:
	Sprache.lade()
	var d := Funke.daten()
	pruefe(not d.is_empty(), "daten/funke.json fehlt")
	# Welt: Held mit Funke, nachts (Vergleichswerte)
	var hw := Held.new(Karte.lade("village"))
	root.add_child(hw)
	hw.setze(Vector2i(19, 13), "RIGHT")
	hw.funke_neu(true)
	hw.nacht(1.0)
	await process_frame
	await process_frame
	var wl: OmniLight3D = hw.funke_licht
	# Kampfort Wald, Nacht, mit Funke
	var r: Array = await _funke_im_kampf("wald", "nacht", true)
	var fig = r[1]
	var f: Funke = r[2]
	pruefe(f != null and f.visible, "Wald Nacht: kein Funke am Helden im Kampf")
	if f != null and fig != null:
		for i in 3: await process_frame
		var hoehe: float = f.global_position.y - fig.global_position.y
		pruefe(absf(hoehe - float(d["hoehe_draussen"])) < 0.15, "Funke nicht über dem Kopf: %.2f m" % hoehe)
		pruefe(f.licht.visible and f.licht.light_energy > 0.5 * float(d["staerke"]), "Nacht: Licht aus oder zu schwach (%.2f)" % f.licht.light_energy)
		pruefe(f.licht.light_energy <= float(d["staerke"]) * 1.001, "Licht heller als die Daten")
		pruefe(f.selbst and f.zeit > 0.0, "Funke im Kampf ohne eigenen Takt")
		# gleiche Werte wie in der Welt
		pruefe(wl != null, "Welt: kein Funkenlicht")
		if wl != null:
			pruefe(is_equal_approx(f.licht.omni_range, wl.omni_range) and is_equal_approx(f.licht.omni_attenuation, wl.omni_attenuation),
				"Reichweite/Abfall Kampf %.2f/%.2f, Welt %.2f/%.2f" % [f.licht.omni_range, f.licht.omni_attenuation, wl.omni_range, wl.omni_attenuation])
			pruefe(f.licht.light_color.is_equal_approx(wl.light_color), "Farbe Kampf %s, Welt %s" % [f.licht.light_color, wl.light_color])
			pruefe(is_equal_approx(f.grund, hw.funke_grund), "Stärke Kampf %.3f, Welt %.3f" % [f.grund, hw.funke_grund])
			pruefe(is_equal_approx(float(f.licht.get_meta("reich")), float(wl.get_meta("reich"))), "Tusche nach Licht anders als in der Welt")
		pruefe(is_equal_approx(f.licht.omni_range, float(d["reichweite"])), "Reichweite nicht aus den Daten")
	await _weg(r[0])
	# ohne Funke: kein Licht
	r = await _funke_im_kampf("wald", "nacht", false)
	pruefe(r[1] != null and r[2] == null, "ohne Funke trotzdem ein Funke im Kampf")
	await _weg(r[0])
	# Tag: Funke sichtbar, Licht aus (zählt nur im Dunkeln, wie in der Welt)
	r = await _funke_im_kampf("wald", "tag", true)
	f = r[2]
	pruefe(f != null and f.visible, "Tag: kein Funke")
	if f != null: pruefe(not f.licht.visible, "Tag: Funkenlicht an")
	await _weg(r[0])
	# Höhle: immer dunkel
	r = await _funke_im_kampf("hoehle", "tag", true)
	f = r[2]
	pruefe(f != null and f.licht.visible and is_equal_approx(f.dunkel, float(d["kampf_dunkel"]["hoehle"])), "Höhle: Funkenlicht nicht voll")
	await _weg(r[0])
	# Abend: halb (wie die Fackel im Kampf)
	r = await _funke_im_kampf("wald", "abend", true)
	f = r[2]
	pruefe(f != null and f.licht.visible and is_equal_approx(f.dunkel, float(d["kampf_dunkel"]["abend"])), "Abend: Funkenlicht nicht halb")
	await _weg(r[0])
	# Söldner bekommt keinen Funken, auch wenn der Held einen hat
	var a = Aufruf.new()
	root.add_child(a)
	var tab: Dictionary = Tabellen.lade()
	if a.starte("WOLVES", BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat"), tab.probe.CLERIC.merc.hero, "wald", "nacht", 2, -1, int(tab.probe.CLERIC.merc.hp), 7, Callable(), {"funke": true, "eroeffnung": "HERO_FIRST"}):
		for i in 3: await process_frame
		var zahl := 0
		for n in a.kampf.find_children("Funke", "", true, false):
			if n is Funke: zahl += 1
		pruefe(zahl == 1 and a.kampf.figures.has("merc"), "mit Söldner %d Funken (erwartet 1)" % zahl)
	else:
		pruefe(false, "Kampf mit Söldner nicht gestartet")
	await _weg(a)
	# Dunkelheit aus der Welt (spiel.gd funke_dunkel = nacht_k) gilt vor der Tageszeit des Kampforts
	r = await _funke_im_kampf("wald", "abend", true, {"funke_dunkel": 0.8})
	f = r[2]
	pruefe(f != null and is_equal_approx(f.dunkel, 0.8), "Dunkelheit der Welt nicht übernommen (%s)" % (f.dunkel if f != null else -1.0))
	await _weg(r[0])
	r = await _funke_im_kampf("wald", "nacht", true, {"funke_dunkel": 0.0})
	f = r[2]
	pruefe(f != null and f.visible and not f.licht.visible, "Welt hell, im Kampf trotzdem Funkenlicht")
	await _weg(r[0])
	var sp := FileAccess.get_file_as_string("res://skripte/spiel.gd")
	# Chef 14.12., 18:05: im Kampf aus der Tasche trinken (eine Kerbe wie jeder Trank), dann leuchtet er
	a = Aufruf.new()
	root.add_child(a)
	if a.starte("WOLVES", BrsHeld.fuer_spiel("Alrik", "Mensch", "Wachsoldat"), tab.probe.CLERIC.merc.hero, "wald", "nacht", 2, -1, int(tab.probe.CLERIC.merc.hp), 7, Callable(),
			{"eroeffnung": "HERO_FIRST", "tasche": {"spark_potion": 1}, "funke_dunkel": 1.0}):
		for i in 3: await process_frame
		var k = a.kampf
		var t0 := Time.get_ticks_msec()
		while (k.verhuellt or k.busy or k.playing) and Time.get_ticks_msec() - t0 < 20000: await process_frame
		var m = k.mars
		var held_f = m.find("hero")
		pruefe("spark_potion" in m.bag(), "Leuchtfunke nicht in der Tasche des Kampfs: %s" % str(m.bag()))
		pruefe(m.drink_helps("spark_potion", held_f), "Held kann den Leuchtfunken nicht trinken")
		pruefe(not m.drink_helps("spark_potion", m.find("merc")), "Söldner kann den Leuchtfunken trinken")
		pruefe(k.figures["hero"].funke == null, "Funke schon vor dem Trinken")
		var kerben_vor := int(held_f.gl.kerben) if m.kerbe else -1
		if m.current() == held_f:
			k.order(["drink", "spark_potion", "hero"])
			t0 = Time.get_ticks_msec()
			while (k.busy or k.playing or not k.beats.is_empty()) and Time.get_ticks_msec() - t0 < 20000: await process_frame
			for i in 3: await process_frame
			pruefe(int(m.potions.get("spark_potion", 1)) == 0, "Fläschchen nicht verbraucht")
			pruefe(bool(held_f.hero.get("funke", false)), "Held ohne Funke nach dem Trinken")
			var fz = k.figures["hero"].funke
			pruefe(fz != null and fz.visible and fz.licht.visible, "nach dem Trinken kein leuchtender Funke im Kampfort")
			if m.kerbe: pruefe(int(held_f.gl.kerben) == kerben_vor - int(Brs.lade().get("kerbe", {}).get("trank", 1)), "Trank kostet nicht eine Kerbe (%d → %d)" % [kerben_vor, int(held_f.gl.kerben)])
			pruefe(not m.drink_helps("spark_potion", held_f), "zweiter Funke trinkbar")
			pruefe(fz != null and fz.hoch > 0.0 and fz.hoch < 1.0 or fz != null and fz.hoch == 1.0, "Funke steigt nicht")
		else:
			pruefe(false, "Held nicht am Zug (%s)" % m.current().id)
	else:
		pruefe(false, "Kampf mit Tasche nicht gestartet")
	await _weg(a)
	# 161 Schritt 1: die Kampftasche steht im Gegenstandskatalog (Feld kampftasche), spiel.gd liest Katalog.kampftasche_folge()
	pruefe(Katalog.kampftasche_folge().has("spark_potion") and sp.contains("Katalog.kampftasche_folge()") and sp.contains("zustand.funke = true"), "spiel.gd: Leuchtfunke nicht in der Kampftasche oder nicht zurück in die Welt")
	# Zahlen wie vor 14.12. in held.gd (1211, 1211 B, 348.13b, 677)
	pruefe(is_equal_approx(float(d["staerke"]), 2.2 * 1.05 / 1.35) and is_equal_approx(float(d["tusche_reich"]), 4.0 * 5.2 / 6.2)
		and is_equal_approx(float(d["tusche_kraft"]), 1.05 / 1.35) and is_equal_approx(float(d["hoehe_draussen"]), 2.15)
		and is_equal_approx(float(d["hoehe_raum"]), 2.15), "funke.json weicht von den Werten der Welt ab")
	# Welt nach dem Kampf: der Weltfunke bleibt an (die Kämpfe oben ändern ihn nicht)
	pruefe(hw.funke != null and hw.funke.visible and hw.funke_an, "Welt: Funke weg")
	# spiel.gd gibt den Funken aus dem Zustand in den Kampf (Quelltext; der volle Kampfstart aus der Welt braucht das Spiel)
	pruefe(sp.contains("\n\tlage[\"funke\"] = zustand.funke") and sp.contains("lage[\"funke_dunkel\"] = 1.0 if held.in_hoehle else held.nacht_k"),   # auch Probekampf (Chef 15.12., 09:43)
		"spiel.gd gibt den Funken oder die Dunkelheit nicht in den Kampf")
	print("FUNKEKAMPF %d Fehler" % fehler)
	quit(1 if fehler else 0)

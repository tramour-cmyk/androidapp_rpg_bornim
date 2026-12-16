extends SceneTree
# 677 (Chef 08.11., 15:54, t269.15: „Benutzen aus der Tasche tut nichts“): der Leuchtfunke wie alt (WorldScreen.kt 1443–1458):
# Benutzen aus der Tasche setzt den Funken, er schwebt ueber dem Kopf (draussen und im Raum etwa 2,15 m; Chef 15.12., 21:25 „Ja, zum Leuchtfunken in Räumen“, vorher im Raum Schulter), treibt und
# wippt, dreht sich nicht mit dem Helden; sein Licht nur im Dunkeln, kuehl und schwaecher als die Fackel; „Löschen“ und Rast nehmen ihn.
# Ohne Bildbefehl. Aufruf: im Ordner godot mit -s res://tests/funke_677.gd -> „FUNKE677 n Fehler“

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	Sprache.lade()
	var z := Zustand.new()
	z.dazu("spark_potion", 1)
	var hw := BrsHeld.fuer_spiel("Thora", "Mensch", "Wachsoldat", z.neue_uid)
	var satz := Menue.benutze(z, hw, "spark_potion", func(a, b): return 1)
	pruefe(z.funke, "Benutzen setzt den Funken nicht (%s)" % satz)
	pruefe(z.anzahl("spark_potion") == 0, "Fläschchen nicht verbraucht")
	var k := Karte.lade("village")
	var h := Held.new(k)
	root.add_child(h)
	h.setze(Vector2i(19, 13), "RIGHT")
	h.funke_neu(z.funke)
	pruefe(h.funke != null and h.funke.visible, "kein Funke am Helden")
	h.nacht(1.0)
	var hoehen := []
	for i in 90:
		h._process(1.0 / 30.0)
		hoehen.append(h.funke.global_position.y - h.global_position.y)
	var hmax: float = hoehen.max(); var hmin: float = hoehen.min()
	pruefe(hmin > 1.95 and hmax < 2.35, "draussen nicht über dem Kopf: %.2f–%.2f m" % [hmin, hmax])
	pruefe(hmax - hmin > 0.01, "wippt nicht")
	pruefe(h.funke_licht.visible and h.funke_licht.light_energy > 0.5, "nachts kein Licht: %.2f" % h.funke_licht.light_energy)
	pruefe(h.funke_licht.light_energy < 2.2 * 1.0, "heller als die Fackel")
	pruefe(h.funke_licht.light_color.b > h.funke_licht.light_color.r, "Licht nicht kühl")
	pruefe(is_equal_approx(h.funke_licht.omni_range, 8.0) and is_equal_approx(h.funke_licht.omni_attenuation, 1.0), "Licht nicht wie 1211 B (8 m, Abfall 1,0): %.1f m, %.1f" % [h.funke_licht.omni_range, h.funke_licht.omni_attenuation])
	# dreht sich der Held, bleibt der Funke, wo er ist (top_level)
	var p0 := h.funke.global_position
	h.rotation.y += PI / 2
	pruefe(h.funke.global_position.distance_to(p0) < 0.001, "Funke dreht sich mit dem Helden")
	# am Tag kein Licht
	h.nacht(0.0)
	h._process(1.0 / 30.0)
	pruefe(not h.funke_licht.visible, "am Tag Licht an")
	# 1211 (Chef 17.11., 23:56: „an den Grad der Dunkelheit … nicht an der Uhrzeit“): in der Höhle am Tag volles Licht wie die Fackel
	h.fackel_neu(false, false, true)
	h.nacht(0.0)
	h._process(1.0 / 30.0)
	var e_hoehle := h.funke_licht.light_energy
	pruefe(h.funke_licht.visible and e_hoehle > 0.5, "Höhle am Tag ohne Licht: %.2f" % e_hoehle)
	h.fackel_neu(false, false, false)
	h._process(1.0 / 30.0)
	pruefe(not h.funke_licht.visible, "draussen am Tag Licht an (nach der Höhle)")
	# im Raum über dem Kopf wie draußen (Chef 15.12., 21:25; vorher Schulter nach 255)
	h.fackel_neu(false, true)
	for i in 60: h._process(1.0 / 30.0)
	var hr := h.funke.global_position.y - h.global_position.y
	pruefe(hr > 1.95 and hr < 2.35, "im Raum nicht über dem Kopf: %.2f m" % hr)
	# Löschen und Rast nehmen ihn
	z.funke = false
	h.funke_neu(z.funke)
	pruefe(not h.funke.visible, "gelöscht noch sichtbar")
	# 1630: alle Lichtquellen der Höhle nach der Dunkelheit am Ort; die Tusche nach den Lampen bekommt in der Höhle immer „dunkel“
	pruefe(Licht.dunkel_am_ort("CAVE", 0.0) == 1.0 and Licht.dunkel_am_ort("OUTDOOR", 0.3) == 0.3 and Licht.dunkel_am_ort("INTERIOR", 0.0) == 0.0, "dunkel_am_ort falsch")
	var sp := FileAccess.get_file_as_string("res://skripte/spiel.gd")
	var nk := sp.substr(sp.find("func _nacht("), 400)
	pruefe(nk.contains("kamera.nacht = Licht.dunkel_am_ort("), "Kamera (Tusche nach Lampen) nicht nach der Dunkelheit am Ort")
	print("Funke 677: draussen %.2f–%.2f m, im Raum %.2f m" % [hmin, hmax, hr])
	print("FUNKE677 %d Fehler" % fehler)
	quit(1 if fehler else 0)

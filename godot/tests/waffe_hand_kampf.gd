extends SceneTree
# Chef 27.12. zu Testbuild 334, Zeile 334.5 (Kampfbild): „welche Waffe hat denn der Held in der Hand? Weil ich erkenne keine.“ und
# „Ich dachte, die hat Gemini alle nachgemalt. Wir haben alle Waffen.“ Ursache: die Kampffigur hängt nur an, wofür es
# kampf/daten/<kennung>.bin gibt (kampf/figur.gd _waffe_id); für Streitkolben, Streitaxt, Morgenstern und Speer baute der Bau keine.
# Je Waffe am echten Spiel: Lage wie 334.5 (Probekampf Goblins, Lichtung, Testheld Wachsoldat mit dieser Waffe); danach hängt an einer
# Hand des Helden ein sichtbares Modell dieser Waffe mit Netz und Größe.
# WAFFEN: schon vorher im Bau. ANSCHLUSS: die drei aus Geminis Stufe 2 (Auftrag Bello 27.12., 13:47), vor dem Anschluss je 3 Fehler.
# Braucht die gebauten Modelle (kampf/daten), läuft darum wie waffen_522 nur am Bauserver (godot.yml), nicht im Kerntest (logik.txt).
# EINZEL: Einzelstücke mit einer dieser Grundformen (Chef 27.12.: „alle Waffen müssen den gleichen qualitativen Stand haben“;
# „Morgenröte“ ist ein Fund in Kapitel 1): der Spielheld legt das Stück an, die Figur führt das Modell der Grundform.
# SPAETER (nur mit WAFFEHAND_SPAETER=1): Einzelstücke, deren Grundform Zweihandwaffe oder Armbrust ist (Gemini). Der Speer und sein
# Einzelstück sind seit 30.12. angeschlossen (Stoß über die Ebene, tests/stich_ebene.gd).
# Nicht geprüft: wie die Waffe aussieht und ob der Griff in der Faust sitzt (Kampfbilder), Zweihandwaffen, Hellebarde, Armbrust.
# Aufruf im Ordner godot: --headless -s res://tests/waffe_hand_kampf.gd -> „WAFFEHAND n Fehler“ (Exit 0 bei 0);
# WAFFEHAND_NUR=mace,spear schränkt ein.

const WAFFEN := ["longsword", "rapier", "warhammer"]
const ANSCHLUSS := ["mace", "battleaxe", "morningstar", "spear", "greatsword", "greataxe", "maul"]
const EINZEL := ["mace_of_dawn", "longsword_oakford", "spear_wolf", "greatsword_nameless"]     # Klinge von Bornim: Gegenprobe, Grundform mit altem Modell
const SPAETER := ["crossbow_nightwatch"]
const WARTEN_MS := 30000

var fehler := 0
var spiel


func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)
	else:
		print("gut ", was)


func _initialize() -> void: _lauf.call_deferred()


func _held_figur() -> Node:
	for c in root.find_children("*", "Node3D", true, false):
		if "fighter" in c and c.fighter != null and c.fighter.hero != null and c.has_method("_waffe_id"): return c
	return null


## was an den Händen des Helden hängt: Kennung -> [sichtbar, Zahl der Netze, größte Ausdehnung in m]
func _haengt(f: Node) -> Dictionary:
	var aus := {}
	for at in f.find_children("*", "BoneAttachment3D", true, false):
		if not at.has_meta("was"): continue
		var netze := at.find_children("*", "MeshInstance3D", true, false)
		var gross := 0.0
		for m in netze:
			var mi := m as MeshInstance3D
			var b: AABB = mi.global_transform * mi.get_aabb()
			gross = maxf(gross, b.get_longest_axis_size())
		aus[String(at.get_meta("was"))] = [(at as Node3D).is_visible_in_tree(), netze.size(), gross]
	return aus


func _lauf() -> void:
	Sprache.lade()
	Testmodus.an = true
	Testmodus.geladen = true
	var vorher := root.get_children()     # Autoloads
	var nur := OS.get_environment("WAFFEHAND_NUR").split(",", false)
	var alle: Array = WAFFEN + ANSCHLUSS + EINZEL + (SPAETER if OS.get_environment("WAFFEHAND_SPAETER") != "" else [])
	for stueck: String in alle:
		if not nur.is_empty() and not nur.has(stueck): continue
		var einzel := not Beute.einzelstueck(stueck).is_empty()
		var w := String(Beute.einzelstueck(stueck)["grundform"]) if einzel else stueck
		if (EINZEL + SPAETER).has(stueck) and stueck != "spear" and not einzel:
			pruefe(false, "%s: kein Einzelstück im Katalog" % stueck)
			continue
		var lage := {"probe": "GOBLINS", "kerben": "", "kampfort": "lichtung", "held": "spiel", "vorraete": ""} if einzel \
			else {"probe": "GOBLINS", "kerben": "", "kampfort": "lichtung", "held": "test", "herkunft": "Wachsoldat", "waffe": w, "vorraete": ""}
		var lf: Array = Testmodus.lage_fehler(lage)
		if not lf.is_empty():
			pruefe(false, "%s: Lage nicht herstellbar: %s" % [stueck, lf])
			continue
		# je Waffe ein frisches Spiel: im laufenden Kampf lässt sich keine zweite Lage herstellen; der Kampfort hängt neben dem Spiel
		for c in root.get_children():
			if not vorher.has(c): c.queue_free()
		for i in 10: await process_frame
		spiel = load("res://spiel.tscn").instantiate()
		root.add_child(spiel)
		for i in 10: await process_frame
		while spiel.ui.spricht():
			spiel.ui.naechste()
			await process_frame
		if einzel:
			spiel.werte.ablegen("MAIN_HAND")
			spiel.werte.ablegen("OFF_HAND")
			spiel.werte.anlegen(Beute.einzel(stueck, 1, spiel.werte.stufe))
		var ab := Time.get_ticks_msec()
		spiel.lage_herstellen(lage)     # kehrt erst nach dem Kampf zurück; gewartet wird auf die Figur
		var f: Node = null
		while Time.get_ticks_msec() - ab < WARTEN_MS:
			await process_frame
			f = _held_figur()
			if f != null and f.fighter.main_weapon() != null and String(f.fighter.main_weapon().id) == w and f.model != null: break
			f = null
		if f == null:
			pruefe(false, "%s: kein Held mit dieser Waffe im Kampf nach %d ms" % [stueck, WARTEN_MS])
			continue
		for i in 30: await process_frame
		var h := _haengt(f)
		pruefe(FileAccess.file_exists("res://kampf/daten/%s.bin" % w), "%s: Modell im Bau (kampf/daten/%s.bin)" % [stueck, w])
		pruefe(String(f._waffe_id()) == w, "%s: die Figur führt „%s“" % [stueck, f._waffe_id()])
		pruefe(h.has(w) and bool(h[w][0]) and int(h[w][1]) > 0 and float(h[w][2]) > 0.0, "%s: hängt sichtbar an der Hand (%s)" % [stueck, h.get(w, "nichts")])
	print("WAFFEHAND %d Fehler" % fehler)
	quit(1 if fehler else 0)

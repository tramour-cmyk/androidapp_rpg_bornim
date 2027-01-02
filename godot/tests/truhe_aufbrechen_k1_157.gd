extends SceneTree
# K1-157 (Chef 02.01., 17:20, 👍 454514519): Aufbrechen braucht Kraft, leichtes Schloss ab 5, mittleres ab 7 (werte.json „knacken“
# „stufen“ „kraft_ab“). Darunter steht der Knopf grau mit der nötigen Kraft da und tut nichts: Truhe zu, kein Lärm, die Wahl bleibt offen,
# „Nicht jetzt“ und der Dietrich gehen weiter. Aufbrechen klingt nach den drei Krach-Aufnahmen krach_1 bis krach_3 (nie dieselbe
# zweimal nacheinander) statt nach dem normalen Öffnen; fehlen sie, bleibt es bei chest. Alle fünf verschlossenen Truhen, echte Karten.
# Aufruf im Ordner godot: --headless -s res://tests/truhe_aufbrechen_k1_157.gd   -> „TRUHE_AUFBRECHEN_K1_157 gut, 0 Fehler“
# Bilder: BILD=<Ordner>, ohne --headless, --rendering-method mobile --resolution 540x1170, hinten „-- bild“ (kein Hauptmenü); Schrift 100 und 130 %

const TRUHEN := [["forest", "forest_1", 5], ["deep_forest", "deep_3", 7], ["deep_forest", "deep_4", 7], ["cave", "cave_2", 7], ["cave", "cave_4", 7]]
const OFFEN := {"de": "Aufbrechen (Kraft)", "en": "Force (Strength)"}
const GRAU := {"de": "Aufbrechen (ab Kraft %d)", "en": "Force (from Strength %d)"}

var fehler := 0
var spiel


func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1


func _initialize() -> void: _lauf.call_deferred()


func _lies() -> void:
	for i in 40:
		if not spiel.ui.spricht(): break
		spiel.knopf_offen = []
		spiel.ui.naechste()
		await process_frame


## der Held hat genau [n] Kraft
func _kraft(n: int) -> void:
	var h := BrsHeld.neu("Mensch", "Wachsoldat")
	h.mensch_frei = "wille"
	h.verteilt["kraft"] = n
	spiel.zustand.brs = h.als_daten()
	spiel.werte = null
	pruefe(spiel.held_werte().wert("kraft") == n, "Held mit Kraft %d" % n)


## die Wahlknöpfe im Textkasten: [Aufschrift, wählbar]
func _knoepfe() -> Array:
	return spiel.ui.text_knopf.find_children("*", "PanelContainer", true, false).filter(func(p: Node) -> bool:
		return String(p.get_meta("knopf", "")) == "haupt").map(func(p: Node) -> Array:
			return [(p.find_child("Text", true, false) as Label).text.replace("\u00a0", " "), bool(p.get_meta("an", true))])


func _lauf() -> void:
	Sprache.setze("de")
	Sprache.lade()
	if OS.get_environment("BILD") != "":
		await _bilder()
		quit(0)
		return
	await _spiel()
	var st: Dictionary = spiel.knacken_werte()["stufen"]
	pruefe(int(st["1"].get("kraft_ab", 0)) == 5 and int(st["2"].get("kraft_ab", 0)) == 7, "werte.json: leicht ab Kraft 5, mittel ab Kraft 7")
	var kl: Node = root.get_node("Klang")
	var bestand: Array = (kl.liste.get("sfx", []) as Array).filter(func(n: Variant) -> bool: return not String(n).begins_with("krach_"))
	for t: Array in TRUHEN: await _truhe(t[0], t[1], t[2])
	await _klang(kl, bestand)
	print("TRUHE_AUFBRECHEN_K1_157 %s, %d Fehler" % ["gut" if fehler == 0 else "FALSCH", fehler])
	quit(1 if fehler else 0)


func _spiel() -> void:
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	await _lies()
	spiel.zustand.setze("cave_seen")
	spiel.zustand.setze(Geschichte.GATE_OPEN)
	spiel.zustand.setze(Geschichte.GRAK_DEFEATED)


func _hin(karte: String, id: String) -> Dictionary:
	var karte_ := Karte.lade(karte)
	var k: Dictionary = (karte_.daten["kisten"] as Array).filter(func(o: Dictionary) -> bool: return String(o["id"]) == id)[0]
	var ort := Vector2i(int(k["x"]), int(k["y"]))
	var davor: Array = [Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP].filter(func(d: Vector2i) -> bool: return karte_.begehbar(ort + d))
	spiel.betrete(karte, ort + (davor[0] as Vector2i), "UP")
	for i in 5: await process_frame
	await _lies()
	spiel.set_process(false)
	spiel.herde.aus = false
	spiel.herde.frieden_bis = 0
	return k


func _truhe(karte: String, id: String, ab: int) -> void:
	var k := await _hin(karte, id)
	var ort := Vector2i(int(k["x"]), int(k["y"]))
	var flagge := "kiste:" + id
	# ein Jäger in der Nähe zeigt, ob es Lärm gab
	var h: Herde = spiel.herde
	for s: Streuner in h.liste: s.queue_free()
	h.liste.clear()
	var wolf := Streuner.new()
	wolf.karte = spiel.karte; wolf.art = "wolf"; wolf.kachel = ort + Vector2i(3, 0); wolf.heim = wolf.kachel; wolf.von = wolf.kachel
	h.liste.append(wolf)
	for kraft: int in [3, ab - 1, ab, 9]:
		for sprache: String in ["de", "en"]:
			Sprache.setze(sprache)
			_kraft(kraft)
			wolf.jagt = false
			spiel.zustand.flaggen.erase(flagge)
			spiel.zustand.taschen.erase("lockpick")
			spiel.szene.clear()
			spiel.oeffne_kiste(k)
			spiel.ui.text.visible_characters = -1
			var wer := "%s, Kraft %d, %s" % [id, kraft, sprache]
			var kn := _knoepfe()
			var soll := String(OFFEN[sprache]) if kraft >= ab else String(GRAU[sprache]) % ab
			if kn.size() < 2:
				pruefe(false, "%s: Knöpfe da %s" % [wer, kn])
				continue
			pruefe(kn[0][1] and kn[1] == [soll.to_upper(), kraft >= ab], "%s: %s" % [wer, kn])
			spiel.ui.knopf_im_text.emit(1)
			await process_frame
			if kraft >= ab: pruefe(spiel.zustand.has(flagge) and wolf.jagt, "%s: aufgebrochen, der Lärm weckt" % wer)
			else:
				pruefe(not spiel.zustand.has(flagge) and not wolf.jagt and spiel.knopf_offen.size() == kn.size() and spiel.ui.spricht(), "%s: Tipp auf Grau tut nichts, die Wahl bleibt" % wer)
				spiel.ui.knopf_aus.emit()
				pruefe(not spiel.ui.spricht() and spiel.knopf_offen.is_empty() and not spiel.zustand.has(flagge), "%s: „Nicht jetzt“ geht, Truhe bleibt zu" % wer)
				# mit Dietrich geht sie trotz schwacher Arme auf
				pruefe(not spiel.truhe_knacken_ergebnis(k, true).is_empty() and spiel.zustand.has(flagge), "%s: Dietrich geht weiter" % wer)
			await _lies()
			spiel.szene.clear()
	Sprache.setze("de")
	h.liste.erase(wolf)
	wolf.free()


func _klang(kl: Node, bestand: Array) -> void:
	var k := await _hin("deep_forest", "deep_3")
	_kraft(7)
	for mit: bool in [false, true]:
		kl.liste["sfx"] = bestand + (["krach_1", "krach_2", "krach_3"] if mit else [])
		var folge: Array = []
		for i in 12:
			kl.protokoll.clear()
			spiel.zustand.flaggen.erase("kiste:deep_3")
			spiel.truhe_aufbrechen_ergebnis(k)
			folge.append_array(kl.protokoll.map(func(p: Dictionary) -> String: return String(p["was"])).filter(func(n: String) -> bool: return n.begins_with("krach") or n.begins_with("chest")))
		if mit:
			var gleich := range(1, folge.size()).any(func(i: int) -> bool: return folge[i] == folge[i - 1])
			pruefe(folge.size() == 12 and folge.all(func(n: String) -> bool: return n.begins_with("krach_")) and not gleich, "Krach statt Öffnen, nie zweimal derselbe: %s" % [folge])
			pruefe(["krach_1", "krach_2", "krach_3"].all(func(n: String) -> bool: return folge.has(n)), "alle drei Fassungen kommen vor")
			kl.protokoll.clear()
			spiel.zustand.flaggen.erase("kiste:deep_3")
			spiel.truhe_knacken_ergebnis(k, true)
			pruefe(kl.protokoll.any(func(p: Dictionary) -> bool: return String(p["was"]).begins_with("chest")) and not kl.protokoll.any(func(p: Dictionary) -> bool: return String(p["was"]).begins_with("krach")), "Knacken klingt wie bisher")
		else:
			pruefe(folge.size() == 12 and folge.all(func(n: String) -> bool: return n.begins_with("chest")), "ohne Krach-Aufnahmen bleibt es beim heutigen Klang: %s" % [folge.slice(0, 3)])
	kl.liste["sfx"] = bestand


func _bilder() -> void:
	for f: float in [1.0, 1.3]:
		Stil.schriftfaktor = f
		Stil.SP = AktionsKnopf.DP * 1.04 * f
		await _spiel()
		for b: Array in [["forest", "forest_1", 4], ["forest", "forest_1", 5], ["cave", "cave_4", 6], ["cave", "cave_4", 7]]:
			for sprache: String in ["de", "en"]:
				if sprache == "en" and b[2] >= 5 and b[1] == "forest_1" or sprache == "en" and b[2] == 7: continue
				Sprache.setze(sprache)
				_kraft(b[2])
				spiel.held_werte().ausstatten(spiel.zustand.neue_uid)     # sonst steht er unbekleidet da
				var k := await _hin(b[0], b[1])
				spiel.herde.aus = true
				spiel.set_process(true)
				spiel.zustand.flaggen.erase("kiste:" + String(b[1]))
				spiel.szene.clear()
				for i in 40: await process_frame
				spiel.oeffne_kiste(k)
				for i in 120: await process_frame
				var name_ := "%s_kraft%d_%s_%d" % [b[1], b[2], sprache, int(f * 100)]
				print("Bild %s %s" % [name_, error_string(root.get_texture().get_image().save_png("%s/%s.png" % [OS.get_environment("BILD"), name_]))])
				await _lies()
		spiel.queue_free()
		await process_frame

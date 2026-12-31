extends SceneTree
# K1-130 (Chef 31.12., 18:04): Der Kampf folgt der Sprache des Spiels (kampfort.gd lang aus Sprache.aktiv); bisher blieb er im englischen
# Spiel deutsch. Probekampf (Magier, Söldner Kämpfer, Wölfe, Saat 7), je einmal mit Sprache en und de, echte Knöpfe. Gelesen wird jede
# sichtbare Beschriftung und jede Berichtzeile: eigener Zug, Erklärtexte der Figuren, Können, Tasche,
# Wechsel, Vorschau eines Zaubers, ein ganzer Zug, Siegfenster.
# (1) Regeln und Oberfläche bekommen die Sprache von selbst (niemand setzt hier lang).
# (2) en: kein Text trägt deutsche Wörter oder Umlaute, keiner steht wortgleich im deutschen Lauf (außer Namen und Wörtern, die in
#     beiden Sprachen gleich sind, WORT_IN_BEIDEN). (3) de: die Knöpfe heißen wie bisher.
# (4) Die Merkmale der Gegner (jung, rostige Waffe …) haben ein englisches Wort.
# Ohne Kaufmodelle überspringt nur der Kerntest (KERNTEST=1).
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/kampf_englisch_k1_130.gd   -> „KAMPF_ENGLISCH_K1_130 0 Fehler“
# Bilder: BILD=<Ordner>, ohne --headless und --fixed-fps, --rendering-method mobile (540 × 1170, nur Englisch)

const Probe = preload("res://kampf/probe.gd")
const KampfUi = preload("res://kampf/kampf_ui.gd")
const KNOEPFE := {"de": ["ANGRIFF", "KÖNNEN", "TASCHE", "WECHSEL", "FLUCHT"], "en": ["ATTACK", "ABILITIES", "BAG", "SWITCH", "RUN"]}
const SIEG := {"de": "SIEG", "en": "VICTORY"}
const WORT_IN_BEIDEN := ["elric", "brakka", "wolf", "mana", "gold", "auto"]

var fehler := 0
var kf: Variant
var deutsch := RegEx.create_from_string("(?i)[äöüß„]|\\b(der|die|das|dem|den|und|nicht|dein|deine|du|er|sie|ein|eine|einen|kein|keine|mit|auf|von|zu|zum|zur|ist|wird|im|vor|für|Zug|Runde|Leben|Kampf|Schaden|Ziel|Sieg|Schritt|Schritte|Treffer|trifft|Held|Zauber|Waffe|Erfahrung|Beute|Weg|frei|vorn|hinten|heilt|gegen|noch|Wirkung|Abwehr)\\b")
var wort := RegEx.create_from_string("[A-Za-zÄÖÜäöüß]{2,}")


func _initialize() -> void:
	_lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	print("%s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _warte(n: int) -> void:
	for i in n:
		await process_frame


## alle sichtbaren Beschriftungen der Oberfläche
func _texte() -> Array:
	var out := []
	for c: Node in kf.ui.find_children("*", "", true, false):
		var s := ""
		if c is Label or c is Button:
			s = c.text
		elif c is RichTextLabel:
			s = c.get_parsed_text()
		if s != "" and (c as Control).is_visible_in_tree():
			out.append(s)
	return out


func _knopf(i: int, spr: String) -> void:
	await _druecke(KNOEPFE[spr][i])


func _druecke(anfang: String) -> void:
	for b: Button in kf.ui.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.disabled and b.text.to_upper().begins_with(anfang.to_upper()):
			b.pressed.emit()
			await _warte(5)
			return
	_pruef(false, "Knopf „%s“ da und frei, es gibt %s" % [anfang, _texte()])


## bis der Held wählen darf; ist der Söldner dran, endet sein Zug
func _bis_dran() -> bool:
	var bis := Time.get_ticks_msec() + 120000
	var da := false
	while Time.get_ticks_msec() < bis and kf.mars.outcome == "ONGOING" and not da:
		await process_frame
		var f: Variant = kf.ui.kerbe.waehlender()
		if f != null and kf.beats.is_empty() and not kf.verhuellt:
			if f.id == "hero":
				da = true
			elif kf.ui.kerbe.vs.steht():
				kf.ui.kerbe.vs.bestaetigen(f)
			else:
				kf.ui.kerbe.zug_beenden(f)
	await _warte(5)
	return da


func _bild(name_: String) -> void:
	if OS.get_environment("BILD") == "":
		return
	await create_timer(1.2).timeout
	await RenderingServer.frame_post_draw
	print("Bild %s %s" % [name_, error_string(root.get_texture().get_image().save_png("%s/%s.png" % [OS.get_environment("BILD"), name_]))])


## (4) der Zusatz am Namen eines Gegners mit Merkmal (werte.json „exemplar“): en ohne Deutsch, de das Wort der Werte
func _merkmale() -> void:
	var gruppen: Dictionary = BrsHeld.lade()["merkmale"]["exemplar"]["gruppen"]
	for g: String in gruppen:
		for mk: String in gruppen[g]["merkmale"]:
			var fak: Dictionary = gruppen[g]["merkmale"][mk]
			var en: String = KampfUi.merkmal_zusatz(mk, fak, 3, 1)
			_pruef(deutsch.search(en) == null and not en.contains(mk), "en, Merkmal %s: „%s“" % [mk, en])
			_pruef(KampfUi.merkmal_zusatz(mk, fak, 2, 0) == " · " + mk, "de, Merkmal %s bleibt" % mk)


## ein Kampf in der Sprache [spr]: {Stelle: [Texte]}
func _kampf(spr: String) -> Dictionary:
	Sprache.lang = spr     # nicht setze(): das schriebe die Einstellungen
	var l := 0 if spr == "de" else 1
	var p: Variant = Probe.new()
	p.hero_cls = "WIZARD"
	p.merc_cls = "FIGHTER"
	p.foe = "WOLVES"
	root.add_child(p)
	await process_frame
	p._start(7)
	while p.fight == null:
		await process_frame
	kf = p.fight
	await _warte(4)
	if OS.get_environment("BILD") == "":     # ohne Bild rechnet der Lauf schneller als die Zeit; die Uhr des Rings zählt darum Bilder
		kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / 30.0)
	_pruef(kf.lang == l and kf.mars.lang == l and kf.ui.lang == l, "%s: Kampfort, Regeln und Oberfläche in der Sprache des Spiels (%d, %d, %d)" % [spr, kf.lang, kf.mars.lang, kf.ui.lang])
	var t := {}
	_pruef(await _bis_dran(), "%s: der Held kommt an den Zug" % spr)
	kf.ui.tip_schliessen()
	t["Zug"] = _texte()
	for w: String in KNOEPFE[spr]:
		_pruef(t["Zug"].has(w), "%s: Knopf „%s“ in %s" % [spr, w, t["Zug"]])
	await _bild("1_zug")
	# langer Druck auf Held und Gegner: der Text des Erklärkastens
	t["Erklärtexte"] = kf.mars.fighters().filter(func(x: Variant) -> bool: return x.standing()).map(func(x: Variant) -> String:
		return kf.ui.scene_tip(kf.ui._foot(kf.figures[x.id]) - Vector2(0, kf.ui._tall(kf.figures[x.id]) * 0.6)))
	for i: int in [1, 2, 3]:
		await _knopf(i, spr)
		t[KNOEPFE["de"][i]] = _texte()
		await _bild("%d_%s" % [i + 1, ["", "koennen", "tasche", "wechsel"][i]])
		kf.ui._set_pick("main")
		await _warte(3)
	var f: Variant = kf.ui.kerbe.waehlender()
	await _knopf(1, spr)
	await _druecke(kf.mars.ZAUBER_NAME["Z_FUNKEN"][l])
	kf.ui.ziel_gewaehlt(f, kf.ui._zauberziele(f, "Z_FUNKEN")[0].id)
	await _warte(3)
	t["Vorschau"] = _texte()
	await _bild("5_vorschau")
	kf.ui.kerbe.vs.bestaetigen(f)
	await _warte(5)
	_pruef(await _bis_dran(), "%s: nach Zauber, Söldner und Wölfen ist der Held wieder dran" % spr)
	t["Bericht"] = kf.ui.lines.map(func(z: Variant) -> String: return String(z[0]) if z is Array else String(z))
	_pruef(t["Bericht"].size() >= 4, "%s: der Zug steht im Bericht (%d Zeilen)" % [spr, t["Bericht"].size()])
	kf.test_end(true)
	var bis := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < bis and (kf.reward.is_empty() or kf.busy or kf.playing or not kf.beats.is_empty()):
		await process_frame
	await _warte(5)
	t["Siegfenster"] = _texte() + kf.reward.get("lines", [])
	_pruef(t["Siegfenster"].has(SIEG[spr]), "%s: Siegfenster „%s“ in %s" % [spr, SIEG[spr], t["Siegfenster"]])
	await _bild("6_sieg")
	p.queue_free()
	await _warte(5)
	t["Ende"] = []
	return t


func _lauf() -> void:
	if OS.get_environment("KERNTEST") == "1" and not FileAccess.file_exists("res://daten/kampf-bewegungen.bin"):
		print("KAMPF_ENGLISCH_K1_130 übersprungen (KERNTEST=1, ohne Kaufmodelle)")
		quit(0)
		return
	DisplayServer.window_set_size(Vector2i(540, 1170))
	root.size = Vector2i(540, 1170)
	OS.set_environment("PLATZ", "lichtung")
	var en: Dictionary = await _kampf("en")
	_pruef(en.has("Ende"), "en: der Lauf kommt bis zum Siegfenster")
	if OS.get_environment("BILD") == "":
		_merkmale()
		var de: Dictionary = await _kampf("de")
		_pruef(de.has("Ende"), "de: der Lauf kommt bis zum Siegfenster")
		var alle_de := {}
		for s: String in de:
			for x: String in de[s]:
				alle_de[x] = true
		for s: String in en:
			for x: String in en[s]:
				var eigen: bool = wort.search_all(x).any(func(w: RegExMatch) -> bool: return not WORT_IN_BEIDEN.has(w.get_string().to_lower()))
				_pruef(deutsch.search(x) == null and not (eigen and alle_de.has(x)), "en, %s: „%s“" % [s, x])
	print("KAMPF_ENGLISCH_K1_130 %d Fehler" % fehler)
	quit(1 if fehler else 0)

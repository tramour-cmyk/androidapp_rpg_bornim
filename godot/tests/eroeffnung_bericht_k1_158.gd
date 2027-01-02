extends SceneTree
# K1-158 (Chef 02.01., 17:21; Wortlaut 👍 454514520): Der erste Satz im Kampfbericht sagt, wer anfängt und warum (mars.gd EROEFFNUNG,
# Quelle docs/STORY-BRS-KAMPF.md „Wer anfängt“). Den Grund gibt die Welt (mars.eroeffnung_grund); der Hinterhalt folgt aus mars.opening.
# (1) Die vier Sätze wörtlich, de und en, genau einmal und als erste Zeile, mit und ohne Kerben, auch vor „außer Atem“ und „gut gestärkt“.
# (2) Keine neue Zeile: gewöhnlicher Kampf, Held zuerst ohne Grund (Reiter Test), Lauernder (sein Satz ist noch nicht abgenommen), Elf im
#     Hinterhalt (ihn überrascht keiner), Grund und Eröffnung passen nicht zusammen. (3) Auch bei „Schnell“ und „Verjag den Späher“.
# (4) Was der Satz sagt, geschieht: Überraschte setzen aus, im Hinterhalt schlagen die Gegner zuerst. (5) Im echten Kampf steht er oben im
#     Bericht. (6) Quelle und Spiel gleich.
# Aufruf im Ordner godot: --headless -s res://tests/eroeffnung_bericht_k1_158.gd   -> „EROEFFNUNG_BERICHT_K1_158 0 Fehler“
# Bilder: BILD=<Ordner>, ohne --headless, --rendering-method mobile --resolution 540x1170 (Schrift 100 und 130 %)

const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const SATZ := {
	"ANGESCHLICHEN": ["Du hast dich angeschlichen. Deine Gegner verlieren ihren ersten Zug.", "You sneaked up on them. Your foes lose their first turn."],
	"VON_HINTEN": ["Du kommst von hinten. Deine Gegner verlieren ihren ersten Zug.", "You come from behind. Your foes lose their first turn."],
	"BEMERKT": ["Du wurdest beim Schleichen bemerkt. Kein Vorteil.", "You were noticed while sneaking. No advantage."],
	"HINTERHALT": ["Du bist in einen Hinterhalt geraten. Deine Gegner schlagen zuerst.", "You have walked into an ambush. Your foes strike first."],
}
# [Grund aus der Welt, Eröffnung, erwarteter Satz ("" keiner)]
const FAELLE := [
	["ANGESCHLICHEN", "HERO_FIRST", "ANGESCHLICHEN"], ["VON_HINTEN", "HERO_FIRST", "VON_HINTEN"], ["BEMERKT", "NORMAL", "BEMERKT"],
	["", "AMBUSHED", "HINTERHALT"], ["BEMERKT", "AMBUSHED", "HINTERHALT"],
	["", "NORMAL", ""], ["", "HERO_FIRST", ""], ["LAUERER", "HERO_FIRST", ""], ["ANGESCHLICHEN", "NORMAL", ""], ["BEMERKT", "HERO_FIRST", ""],
]

var fehler := 0
var tab: Variant


func _initialize() -> void:
	_lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	print("%s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _mars(opening: String, grund: String, lang := 0, arten := ["wolf", "wolf"], stufe := 5, volk := "Mensch") -> Variant:
	var h: BrsHeld = Testmodus.probeheld("Wachsoldat", stufe, volk)
	var blatt: Dictionary = Aufruf.blatt(h, null)
	blatt["brs"] = h.kampfblatt(h.stufe, h.getragen(), h.geuebt)
	var skills := {}
	for s: Variant in tab.skills:
		skills[s.id] = s
	var foes := []
	for m: Variant in tab.monsters:
		for i in arten.size():
			if String(m.id) == arten[i]:
				foes.append(Mars.monster_fighter("f%d" % i, Mars.SPOTS[i], m, 40))
	if foes.size() != arten.size():
		_pruef(false, "Gegner da: %s" % [arten])
	var held: Variant = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), blatt, h.max_leben(), null, skills)
	var m := Mars.new([held], foes, tab, Wuerfel.new(5), Wuerfel.new(6), lang, false, opening)
	m.set("eroeffnung_grund", grund)
	return m


func _texte(log_: Array) -> Array:
	return log_.map(func(e: Dictionary) -> String: return e["text"]).filter(func(t: String) -> bool: return t != "")


## der Satz [soll] steht als erste Zeile und nur einmal; ohne ihn steht keiner der vier da
func _steht(zeilen: Array, soll: String, l: int, was: String) -> void:
	var alle: Array = SATZ.values().map(func(s: Array) -> String: return s[l])
	var da := zeilen.filter(func(t: String) -> bool: return t in alle)
	if soll == "":
		_pruef(da.is_empty(), "%s: keine neue Zeile %s" % [was, da])
	else:
		_pruef(da.size() == 1 and zeilen[0] == SATZ[soll][l], "%s: „%s“" % [was, zeilen[0] if not zeilen.is_empty() else ""])


func _regeln() -> void:
	for mit: bool in [true, false]:
		for l: int in 2:
			for f: Array in FAELLE:
				var m: Variant = _mars(f[1], f[0], l)
				m.kerbe = mit
				m.fed = true
				m.winded = true
				_steht(_texte(m.start()), f[2], l, "%s, %s, %s/%s" % ["Kerben" if mit else "alt", ["de", "en"][l], f[0], f[1]])
	# ein gewöhnlicher Kampf beginnt Zeile für Zeile wie einer, der den Grund gar nicht kennt
	_pruef(_texte(_mars("NORMAL", "").start()) == _texte(_mars("NORMAL", "UNBEKANNT").start()), "unbekannter Grund ändert nichts")


func _wahl() -> void:
	var s: Variant = _mars("HERO_FIRST", "ANGESCHLICHEN", 0, ["giant_rat"], 12)
	_pruef(s.easy(), "leichter Kampf für „Schnell“")
	if s.easy():
		_steht(_texte(s.quick()["events"]), "ANGESCHLICHEN", 0, "Schnell")
	var v: Variant = _mars("HERO_FIRST", "VON_HINTEN", 0, [Mars.SCOUT])
	_pruef(v.spaeher_zum_verjagen() != null, "Späher zum Verjagen")
	_steht(_texte(v.start(Callable(), true)), "VON_HINTEN", 0, "Verjag den Späher")


func _wirkung() -> void:
	var u: Variant = _mars("HERO_FIRST", "VON_HINTEN")
	_pruef(u.surprised.size() == 2, "von hinten: beide Gegner verlieren ihren ersten Zug")
	var vorher := func(m: Variant) -> int: return m.start().filter(func(x: Dictionary) -> bool: return str(x["actor"]).begins_with("f")).size()
	var n: Array = [vorher.call(_mars("AMBUSHED", "")), vorher.call(_mars("NORMAL", ""))]
	_pruef(n[0] > 0 and n[1] == 0, "Hinterhalt: die Gegner handeln vor dem ersten Zug des Helden, sonst nicht %s" % [n])
	var e: Variant = _mars("AMBUSHED", "", 0, ["wolf", "wolf"], 5, "Elf")
	_pruef(e.opening == "NORMAL", "ein Elf wird nicht überrascht")
	_steht(_texte(e.start()), "", 0, "Elf im Hinterhalt")


func _quelle() -> void:
	var t := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../docs/STORY-BRS-KAMPF.md"))
	for k: String in SATZ:
		_pruef(t.contains("%s / EN: %s" % SATZ[k]), "%s steht so in der Quelle" % k)


func _im_kampf(grund: String, opening: String, soll: String, l: int, name_ := "") -> void:
	Sprache.setze(["de", "en"][l])
	var a: Variant = Aufruf.new()
	root.add_child(a)
	a.starte("WOLVES", Testmodus.probeheld("Wachsoldat", 5), null, "wald", "tag", 2, -1, -1, 7, Callable(), {"eroeffnung": opening, "satt": true})
	a.kampf.mars.set("eroeffnung_grund", grund)     # wie spiel.gd: nach starte, vor dem ersten Bild
	var ui: Variant = null
	for i in 400:
		await process_frame
		ui = a.kampf.ui
		if ui != null and ui.lines.size() >= 2:
			break
	_steht(ui.lines if ui != null else [], soll, l, "im Kampf, %s/%s" % [grund, opening])
	if name_ != "":
		await create_timer(2.0).timeout
		await _bild(name_ + "_kampf")
		ui._show_full_log(true)
		await create_timer(0.5).timeout
		await _bild(name_ + "_bericht")
	while a.kampf.busy or a.kampf.playing:
		await process_frame
	a.kampf.queue_free()
	a.queue_free()
	await process_frame
	Sprache.setze("de")


func _bild(name_: String) -> void:
	await RenderingServer.frame_post_draw
	print("Bild %s %s" % [name_, error_string(root.get_texture().get_image().save_png("%s/%s.png" % [OS.get_environment("BILD"), name_]))])


func _lauf() -> void:
	tab = Tabellen.lade()
	if OS.get_environment("BILD") != "":
		for s: float in [1.0, 1.3]:
			Stil.schriftfaktor = s
			for f: Array in FAELLE.slice(0, 4) + [["", "NORMAL", ""]]:
				await _im_kampf(f[0], f[1], f[2], 0, "%s_%d" % [f[2].to_lower() if f[2] != "" else "gewoehnlich", roundi(s * 100)])
			await _im_kampf("ANGESCHLICHEN", "HERO_FIRST", "ANGESCHLICHEN", 1, "englisch_%d" % roundi(s * 100))
		quit(fehler)
		return
	_regeln()
	_wahl()
	_wirkung()
	_quelle()
	await _im_kampf("ANGESCHLICHEN", "HERO_FIRST", "ANGESCHLICHEN", 0)
	await _im_kampf("", "AMBUSHED", "HINTERHALT", 1)
	await _im_kampf("", "NORMAL", "", 0)
	print("EROEFFNUNG_BERICHT_K1_158 %d Fehler" % fehler)
	quit(1 if fehler else 0)

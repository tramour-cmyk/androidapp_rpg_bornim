extends SceneTree
# K1-018 (Chef 31.12., 18:26: 👍 zu den zwölf Sätzen): Ein kurzer Tipp auf einen grauen Knopf im Kampf zeigt seinen Grund im Erklärkasten,
# Deutsch und Englisch. Aufbau: C:/Bornim/ergebnisse/grauer_knopf/vorschlag.md, Texte docs/STORY-BRS-KAMPF.md „Graue Knöpfe“.
# Echte Knöpfe, getippt wie am Handy; die Lage (Waffe schon gewechselt, Leben voll …) ist von Hand gestellt.
# (1) Jeder der zwölf Sätze steht wörtlich da, dazu die alten Gründe (Mana, schon genutzt, Trank dieses Zugs), je de und en.
# (2) Der Tipp löst nichts aus: Mana, Leben, Kerben, Tasche, Plan, Menü bleiben. (3) Langer Druck sagt weiter, was der Knopf tut, Wegziehen nichts.
# (4) Aktive Knöpfe tun, was sie taten, ohne Kasten; im Gegnerzug sagt der graue Knopf weiter „… ist am Zug“.
# (5) Quelle und texte.json gleich. (6) Schrift 1,3: jeder Satz steht ganz im Kasten und im Bild.
# Ohne Kaufmodelle überspringt nur der Kerntest (KERNTEST=1).
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/grauer_knopf_k1_018.gd   -> „GRAUER_KNOPF_K1_018 0 Fehler“
# Bilder: BILD=<Ordner>, ohne --headless und --fixed-fps, --rendering-method mobile (540 × 1170)

const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const SPRACHEN := ["de", "en"]
const SATZ := {
	"plan": ["Erst bestätigen oder zurücknehmen.", "Confirm or take it back first."],
	"gewechselt": ["Die Waffe ist in diesem Zug schon gewechselt.", "The weapon has already been switched this turn."],
	"keine_zweite": ["Keine zweite Waffe dabei.", "No second weapon carried."],
	"platztausch": ["Der Platztausch geht in diesem Zug nicht mehr.", "Switching places is no longer possible this turn."],
	"tasche_leer": ["Nichts in der Tasche, was jetzt hilft.", "Nothing in the bag that helps now."],
	"leben_voll": ["Das Leben ist schon voll.", "Life is already full."],
	"nichts_gelernt": ["Noch keine Zauber und keine Kampfhandlungen gelernt.", "No spells or combat moves learned yet."],
	"wirkt_schon": ["Das wirkt schon auf den nächsten Schlag.", "This already applies to the next blow."],
	"kein_freund": ["Dafür muss ein Freund daneben stehen.", "This needs a friend standing alongside."],
	"messer": ["Dafür fehlen Wurfmesser.", "Not enough throwing knives for this."],
	"erster_schlag": ["Geht nur als erster Schlag oder gegen Überraschte.", "Only works as the first blow or against surprised foes."],
	"zu_nah": ["Der Gegner ist zu nah für diesen Stoß.", "The foe is too close for this thrust."],
}
const MANA := ["Nicht genug Mana.", "Not enough mana."]
const GENUTZT := ["In diesem Kampf schon genutzt.", "Already used in this battle."]
const WORT := {"angriff": ["ANGRIFF", "ATTACK"], "koennen": ["KÖNNEN", "ABILITIES"], "tasche": ["TASCHE", "BAG"], "wechsel": ["WECHSEL", "SWITCH"],
	"flucht": ["FLUCHT", "RUN"], "zurueck": ["ZURÜCK", "BACK"], "hinten": ["HINTEN", "REAR"], "ok": ["BESTÄTIGEN", "CONFIRM"]}

var kf: Variant
var ui: Variant
var f: Variant
var fehler := 0
var gesehen := {}


func _initialize() -> void:
	_lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	print("%s %s" % ["gut" if ok else "FEHLER", was])
	if not ok:
		fehler += 1


func _warte(n: int) -> void:
	for i in n:
		await process_frame


func _finger(p: Vector2, unten: bool) -> void:
	var t := InputEventScreenTouch.new()
	t.position = p
	t.pressed = unten
	root.push_input(t, true)
	var m := InputEventMouseButton.new()
	m.device = InputEvent.DEVICE_ID_EMULATION
	m.position = p
	m.global_position = p
	m.button_index = MOUSE_BUTTON_LEFT
	m.pressed = unten
	root.push_input(m, true)


func _knopf(wort: String) -> Button:
	for b: Button in ui.orders.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.text.to_upper().begins_with(wort.to_upper()):
			return b
	return null


func _stand() -> String:
	return str([f.sp, f.hp, f.uses, f.gl, f.moved, f.drawn, f.place, kf.mars.potions, ui.pick, ui.kerbe.vs.plan, kf.busy, ui.lines.size()])


## kurzer Tipp auf den Knopf [wort]; er muss grau sein, [soll] ([de, en], leer: kein Kasten) dastehen und nichts geschehen
func _fall(name_: String, pick: String, wort: Array, soll: Array, arg: Variant = null) -> void:
	for l: int in 2:
		ui.lang = l
		ui._set_pick(pick, arg)
		await _warte(2)
		var b := _knopf(wort[l])
		if b == null or not b.disabled:
			_pruef(false, "%s (%s): grauer Knopf „%s“ (%s)" % [name_, SPRACHEN[l], wort[l], "fehlt" if b == null else "ist aktiv"])
			continue
		ui.tip_schliessen()
		var vorher := _stand()
		var p := b.get_global_rect().get_center()
		_finger(p, true)
		await _warte(2)
		_finger(p, false)
		await _warte(3)
		var ist: String = ui.tip.text if ui.tip.visible else ""
		var s: String = soll[l] if not soll.is_empty() else ""
		_pruef(ist == s and _stand() == vorher, "%s (%s): „%s“%s" % [name_, SPRACHEN[l], ist, "" if ist == s else ", soll „%s“" % s])
		if ist == s and s != "":
			gesehen[s] = true
			var r: Rect2 = ui.tip.get_global_rect()
			_pruef(not ui.tip_rollt and ui.tip.get_visible_line_count() == ui.tip.get_line_count() and root.get_visible_rect().encloses(r), "%s (%s): Kasten ganz im Bild" % [name_, SPRACHEN[l]])
		await _bild("%s_%s" % [name_, SPRACHEN[l]])
		ui.tip_schliessen()
	ui.lang = 0


func _bild(name_: String) -> void:
	if OS.get_environment("BILD") == "" or not name_.get_slice("-", 0) in ["kurz", "lang", "schrift"]:
		return
	await create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	print("Bild %s %s" % [name_, error_string(root.get_texture().get_image().save_png("%s/%s.png" % [OS.get_environment("BILD"), name_]))])


func _kampf(waffe := "") -> Node:
	var a: Variant = Aufruf.new()
	root.add_child(a)
	var h: BrsHeld = Testmodus.probeheld("Jägerkind", 5)
	if waffe != "":
		h.ausruestung["MAIN_HAND"] = {"uid": 900, "base": waffe, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null}
	a.starte("GOBLINS", h, Testmodus.probeheld("Wachsoldat", 5), "wald", "tag", 2, -1, -1, 7, Callable(), {"flaggen": {Mars.GESEHEN_RING: true}, "eroeffnung": "HERO_FIRST"})
	kf = a.kampf
	await _warte(4)
	ui = kf.ui
	if OS.get_environment("BILD") == "":
		ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / 30.0)
	f = null
	var bis := Time.get_ticks_msec() + 60000
	while f == null and Time.get_ticks_msec() < bis:
		await process_frame
		var w: Variant = ui.kerbe.waehlender()
		if w == null or not kf.beats.is_empty() or kf.verhuellt:
			continue
		if w.id == "hero":
			f = w
		elif ui.kerbe.vs.steht():
			ui.kerbe.vs.bestaetigen(w)
		else:
			ui.kerbe.zug_beenden(w)
	_pruef(f != null, "der Held kommt an den Zug")
	ui.tip_schliessen()
	await _warte(20)
	return a


func _plan() -> void:
	var g: Variant = kf.mars.gk.gegner()[0]
	ui.kerbe.vs.tipp(f, ui.kerbe.plan(f, g.id), g.id)


## die Fälle; [art] stellt das Wort „kurz“ und „lang“ vor die Fälle, die ins Bild sollen
func _faelle() -> void:
	var m: Variant = kf.mars
	var merc: Variant = m.find("merc")
	# 1 ein Plan steht
	_plan()
	for w: String in ["angriff", "koennen", "tasche", "wechsel", "flucht"]:
		await _fall("plan-" + w, "main", WORT[w], SATZ.plan)
	ui.kerbe.abbrechen(f)
	ui.kerbe.vs.handlung(f, ["use", "H_KRAFT", f.id], "")
	await _fall("plan-zurueck", "main", WORT.zurueck, SATZ.plan)
	ui.kerbe.vs.leeren()
	# 2 bis 4 Wechsel
	var zweite: Variant = f.second
	var frei: Variant = f.gl.frei
	_pruef(zweite != null, "das Jägerkind hat eine zweite Waffe")
	f.gl["gewechselt"] = true
	f.gl.frei = 0
	await _fall("wechsel-gewechselt", "main", WORT.wechsel, SATZ.gewechselt)
	f.gl["gewechselt"] = false
	await _fall("menue-platz", "place", WORT.hinten if f.place.x == Mars.FRONT else ["VORN", "FRONT"], SATZ.platztausch)
	f.second = null
	await _fall("wechsel-platz", "main", WORT.wechsel, SATZ.platztausch)
	f.gl.frei = frei
	var mhp: int = merc.hp
	merc.hp = 0
	await _fall("kurz-keine_zweite", "main", WORT.wechsel, SATZ.keine_zweite)
	merc.hp = mhp
	f.second = zweite
	# 5 Tasche; dazu der Trank dieses Zugs (alter Satz)
	var potions: Dictionary = m.potions.duplicate()
	m.potions.clear()
	await _fall("tasche-leer", "main", WORT.tasche, SATZ.tasche_leer)
	m.potions.merge(potions)
	f.gl["trank_genommen"] = true
	await _fall("tasche-trank", "main", WORT.tasche, ui._kerb_tip("tip.tasche", []))
	f.gl["trank_genommen"] = false
	# 6 Leben voll
	f.hp = f.max_hp
	await _fall("trank-voll", "drink_at", [f.name(0).to_upper(), f.name(1).to_upper()], SATZ.leben_voll, "potion")
	# 7 nichts gelernt
	var zauber: Array = f.zauber
	var handlungen: Array = f.handlungen
	f.zauber = []
	f.handlungen = []
	await _fall("lang-nichts_gelernt", "main", WORT.koennen, SATZ.nichts_gelernt)
	# Handlungen und Zauber, je einzeln im Menü „Können“ (moves() nimmt „zauber“ ungeprüft)
	f.sp = 99
	await _koennen("H_KRAFT", SATZ.leben_voll)
	for x: Variant in m.all:
		if x.side == f.side:
			x.hp = x.max_hp
	await _koennen("Z_WUND", SATZ.leben_voll)
	f.naechster = 1.0
	await _koennen("H_FINTE", SATZ.wirkt_schon)
	await _koennen("H_RUHIG", SATZ.wirkt_schon)
	f.naechster = 0.0
	var platz: Vector2i = merc.place
	merc.place = Vector2i(Mars.BACK if f.place.x == Mars.FRONT else Mars.FRONT, platz.y)
	await _koennen("H_SCHILDWALL", SATZ.kein_freund)
	merc.place = platz
	f.drawn = true
	f.geworfen = [0, int(f.second.get("wuerfe", 1)) - 1]
	_pruef(f.wuerfe() == 1, "ein Wurfmesser übrig (%d)" % f.wuerfe())
	await _koennen("H_ZWEI", SATZ.messer)
	f.drawn = false
	f.geworfen = [0, 0]
	var ueberrascht: Variant = m.surprised.duplicate()
	m.surprised.clear()
	await _hinterhalt_ohne_ziel()
	f.geschlagen = true
	await _koennen("H_HINTERHALT", SATZ.erster_schlag)
	f.geschlagen = false
	for x: Variant in ueberrascht:
		m.surprised[x] = ueberrascht[x]
	f.bann_genutzt = true
	await _koennen("Z_BANN", GENUTZT)
	f.bann_genutzt = false
	f.uses["H_KRAFT"] = 0
	await _koennen("H_KRAFT", GENUTZT)
	f.uses["H_KRAFT"] = 1
	f.sp = 0
	await _koennen("Z_FUNKEN", MANA)
	f.zauber = zauber
	f.handlungen = handlungen


## ohne eigenen Schlag und ohne Gegner in Reichweite stimmt der alte Satz „Kein Ziel in Sicht.“
func _hinterhalt_ohne_ziel() -> void:
	var weg := {}
	for g: Variant in kf.mars.gk.gegner():
		weg[g] = g.hp
	for g: Variant in weg:
		g.hp = 0
	_pruef(ui._grund_koennen(f, "H_HINTERHALT") == Mars.X.MSG72_NOTARGET, "Hinterhalt ohne Ziel und ohne Schlag: %s" % [ui._grund_koennen(f, "H_HINTERHALT")])
	for g: Variant in weg:
		g.hp = weg[g]


func _koennen(s: String, soll: Array) -> void:
	f.zauber = [s]
	if not f.uses.has(s):
		f.uses[s] = 1
	await _fall("koennen-" + s, "skills", Mars.HANDLUNG_NAME.get(s, Mars.ZAUBER_NAME.get(s)), soll)


## 12 Stoß: der Gegner rückt an den Speerträger, bis er zu nah steht; „Bestätigen“ ist grau und sagt es
func _stoss() -> void:
	var m: Variant = kf.mars
	var g: Variant = m.gk.gegner()[0]
	var ph: Vector2 = m.arena_punkte[f.id]
	var weg: Vector2 = (m.arena_punkte[g.id] as Vector2 - ph).normalized()
	var d := 1.5
	while d > 0.3 and m._ebene().zu_nah(f, g) <= 0.0:
		m.arena_punkte[g.id] = ph + weg * d
		d -= 0.05
	_pruef(m._ebene().zu_nah(f, g) > 0.0, "der Gegner steht zu nah für den Speer (%.2f m)" % d)
	_plan()
	_pruef(bool(ui.kerbe.vs.r.get("zu_nah", false)), "die Vorschau kennt den Grund")
	await _fall("schrift-zu_nah" if Stil.schriftfaktor > 1.0 else "stoss", "main", WORT.ok, SATZ.zu_nah)
	# reichen nur die Kerben nicht, sagt es das Schild am Ziel; der Knopf bleibt stumm wie bisher
	ui.kerbe.vs.r["zu_nah"] = false
	ui.refresh()
	var b := _knopf(WORT.ok[0])
	_finger(b.get_global_rect().get_center(), true)
	await _warte(2)
	_finger(b.get_global_rect().get_center(), false)
	await _warte(2)
	_pruef(not ui.tip.visible, "Kerben reichen nicht: kein Kasten am Knopf")


## langer Druck, aktive Knöpfe, Gegnerzug: wie bisher
func _wie_bisher() -> void:
	ui.kerbe.vs.leeren()
	ui._set_pick("main")
	_plan()
	ui.refresh()
	await _warte(2)
	var b := _knopf(WORT.koennen[0])
	_finger(b.get_global_rect().get_center(), true)
	var bis := Time.get_ticks_msec() + 800     # der lange Druck misst echte Zeit nach Bildern (Zeitgeber) und nach der Uhr
	for i in 40:
		await process_frame
	while Time.get_ticks_msec() < bis and ui.tip.text != ui.Tips.SKILLS[0]:
		await process_frame
	_pruef(ui.tip.visible and ui.tip.text == ui.Tips.SKILLS[0], "langer Druck auf grau erklärt den Knopf: „%s“" % ui.tip.text.left(40))
	_finger(b.get_global_rect().get_center(), false)
	await _warte(2)
	_pruef(ui.tip.text == ui.Tips.SKILLS[0], "nach dem Loslassen bleibt die Erklärung stehen, kein Grund darüber")
	ui.tip_schliessen()
	_finger(b.get_global_rect().get_center(), true)
	await _warte(1)
	_pruef(not ui.tip.visible, "Finger liegt auf: noch kein Kasten")
	_finger(b.get_global_rect().get_center() - Vector2(0, 300), false)
	await _warte(2)
	_pruef(not ui.tip.visible, "weggezogen: kein Kasten")
	ui.kerbe.abbrechen(f)
	for i: int in 3:
		ui.refresh()
		ui.tip_schliessen()
		await _warte(2)
		var w: String = ["koennen", "tasche", "wechsel"][i]
		b = _knopf(WORT[w][0])
		_finger(b.get_global_rect().get_center(), true)
		await _warte(2)
		_finger(b.get_global_rect().get_center(), false)
		await _warte(3)
		_pruef(ui.pick == ["skills", "bag", "place"][i] and not ui.tip.visible, "aktiver Knopf „%s“ öffnet sein Menü ohne Kasten (%s)" % [w, ui.pick])
		ui._set_pick("main")
	kf.busy = true
	ui.refresh()
	b = _knopf(WORT.koennen[0])
	_finger(b.get_global_rect().get_center(), true)
	_pruef(ui.tip.visible and ui.tip.text == "%s ist am Zug" % ui._vorn().name(0), "zieht ein anderer: „%s“" % ui.tip.text)
	_finger(b.get_global_rect().get_center(), false)
	kf.busy = false
	ui.tip_schliessen()


func _quelle() -> void:
	var doku := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../docs/STORY-BRS-KAMPF.md"))
	for k: String in SATZ:
		var e: Dictionary = Sprache.texte["kerben"].get("grund." + k, {})
		_pruef(String(e.get("de", "")) == SATZ[k][0] and String(e.get("en", "")) == SATZ[k][1] and doku.contains("`[k1018.grund.%s]`" % k) and doku.contains("%s / EN: %s" % SATZ[k]),
			"Quelle und texte.json: %s" % k)


func _schrift(faktor: float) -> void:
	Stil.schriftfaktor = faktor
	Stil.SP = AktionsKnopf.DP * 1.04 * faktor


func _lauf() -> void:
	if OS.get_environment("KERNTEST") == "1" and not FileAccess.file_exists("res://daten/kampf-bewegungen.bin"):
		print("GRAUER_KNOPF_K1_018 übersprungen (KERNTEST=1, ohne Kaufmodelle)")
		quit(0)
		return
	Sprache.lade()
	DisplayServer.window_set_size(Vector2i(540, 1170))
	root.size = Vector2i(540, 1170)
	OS.set_environment("PLATZ", "lichtung")
	_quelle()
	var a: Node = await _kampf()
	if f != null:
		await _faelle()
		await _wie_bisher()
	a.queue_free()
	kf.queue_free()     # der Kampfort hängt an der Wurzel, nicht am Aufruf
	await _warte(5)
	_schrift(1.3)
	await _kampf("spear")
	if f != null:
		await _stoss()
	for k: String in SATZ:
		for l: int in 2:
			_pruef(gesehen.has(SATZ[k][l]), "Satz %s (%s) kam im Kampf vor" % [k, SPRACHEN[l]])
	print("GRAUER_KNOPF_K1_018 %d Fehler" % fehler)
	quit(1 if fehler else 0)

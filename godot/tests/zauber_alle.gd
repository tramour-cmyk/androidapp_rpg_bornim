extends SceneTree
# Jeder Zauber und jede Kampfhandlung mit derselben Bedienung (Chef 31.12., 11:55 „ich wähle einen Zauber, welchen auch immer …“ und
# 14:37 „dass nicht alle Zauber funktionieren“; K1-127). Die Liste kommt aus dem Spiel (Mars.ZAUBER, Mars.HANDLUNG), nicht aus dem Test:
# kommt etwas dazu, das hier keiner spielt, schlägt er an. Echte Knöpfe und Tipps im Kampf, Held und Söldner von Hand, gegen einen
# Gegner (SPINNE) und gegen mehrere (WOLVES), jede Fähigkeit auf beiden Wegen (Tipp aufs Ziel, „Bestätigen“):
#  Wahl      nimmt kein Mana; ein Ziel: es steht schon in der Vorschau, mehrere: das Spiel fragt
#  Ziel      ein Tipp wählt es, ein Tipp auf ein anderes wechselt, die Fähigkeit bleibt; ein Tipp auf jemanden, der kein Ziel sein
#            kann, macht aus ihr keinen Waffenschlag
#  Auslösen  nimmt genau die Kosten; gewürfelt (auch bei Fehlwurf) oder gewirkt wird auf genau die Getroffenen; ein Zauberer bleibt
#            stehen und schlägt nicht mit der Waffe
#  Abbrechen danach meint der Tipp auf den Gegner wieder die Waffe
# Die Kampfhandlungen spielt handlungen_alle.gd mit demselben Ablauf (zusammen über 2 Minuten).
# Run: godot --headless --path godot --fixed-fps 30 -s res://tests/zauber_alle.gd   -> „ZAUBERALLE 0 Fehler“

const Mars = preload("res://regeln/mars.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const FPS := 30.0
const LEBEN := 9000
const SCHNELL := 8.0     # so schnell laufen die Züge, deren Bild hier nicht zählt
const SCHULEN := {"Evokation": 60, "Heilmagie": 60, "Schutzmagie": 60}
const WAFFENSCHLAG := ["Stab_", "Hieb", "Stich", "Schlag"]     # Bewegungen, die ein Zauberer beim Zaubern nie spielt

var kf: Variant
var fehler := 0
var gut := 0
var mitschnitt: Array = []
var staende: Array = []     # zu jeder Meldung der Stand von Held und Söldner (_stand)
var gespielt := {}     # Kennung -> true
var tafel := {}        # „Kennung|Gegner|Weg“ -> Befund


func _initialize() -> void:
	_lauf.call_deferred()


func ok(bed: bool, was: String) -> bool:
	if bed:
		gut += 1
	else:
		fehler += 1
		print("FEHLER ", was)
	return bed


## was eine Fähigkeit ohne Gegner an [f] ändert
func _stand(f: Variant) -> Array:
	return [f.id, f.naechster, f.schildwall, f.schutz, f.beistand > 0]


func _warte(k: int) -> void:
	for i in k:
		await process_frame


func _tipp(g: Variant) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.position = kf.ui.kerbe._mitte_mass(g)[0]
	ev.pressed = true
	kf.ui._scene_input(ev)
	await _warte(2)
	var ev2 := ev.duplicate()
	ev2.pressed = false
	kf.ui._scene_input(ev2)
	await _warte(2)


func _knopf(anfang: String) -> bool:
	for b: Button in kf.ui.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.disabled and b.text.to_upper().begins_with(anfang.to_upper()):
			b.pressed.emit()
			await _warte(3)
			return true
	return false


## wer jetzt wählt (Held oder Söldner), null, wenn der Kampf hängt
func _dran() -> Variant:
	Engine.time_scale = SCHNELL
	for i in 2400:
		await process_frame
		var f: Variant = kf.ui.kerbe.waehlender()
		if f != null and kf.beats.is_empty() and not kf.verhuellt:
			Engine.time_scale = 1.0
			return f
	Engine.time_scale = 1.0
	return null


func _held(herkunft: String, waffe: String, neben: String, fert: Dictionary) -> Variant:
	Testmodus.probe_waffe = waffe
	Testmodus.probe_neben = neben
	var h: Variant = Testmodus.probeheld(herkunft, 6)
	if waffe != "*":
		Testmodus.probe_ausstatten(h)
	for k: String in fert:
		h.geuebt[k] = int(fert[k])
	Testmodus.probe_waffe = "*"
	Testmodus.probe_neben = "*"
	return h


func _kampf(gegner: String, held: Variant, soeldner: Variant) -> Node:
	var a: Variant = Aufruf.new()
	root.add_child(a)
	a.starte(gegner, held, soeldner, "wald", "tag", 2, -1, -1, 7, Callable(), {"flaggen": {Mars.GESEHEN_RING: true}})
	kf = a.kampf
	await _warte(4)
	kf.ui.uhr = func() -> int: return int(Engine.get_process_frames() * 1000.0 / FPS)
	kf.ui.lang = 0
	var zum_bild: Callable = kf.mars.listener
	kf.mars.listener = func(e: Variant) -> void:
		var gk: Variant = kf.mars.gk
		e["zug_von"] = String(gk._wartet[0].id) if not gk._wartet.is_empty() else ""     # leer: die Gegner sind dran
		mitschnitt.append(e)
		staende.append(kf.mars.all.filter(func(x: Variant) -> bool: return x.side == "PARTY").map(_stand))
		zum_bild.call(e)
	if kf.tor != "":
		kf.tor_wahl(false)
	var merc: Variant = kf.mars.find("merc")
	merc.auto = false
	return a


## gleicher Stand vor jedem Zug: genug Leben und Mana, nichts verbraucht, keine Zustände; Held und Söldner verletzt (Wundsegen, Kraft)
func _auffrischen() -> void:
	for x: Variant in kf.mars.all:
		x.max_hp = LEBEN
		x.hp = LEBEN if x.side == "FOES" else LEBEN / 2
		x.status.clear()
		kf.shown.hp[x.id] = x.hp
		if x.side == "PARTY":
			x.max_sp = 90
			x.sp = 90
			x.bann_genutzt = false
			x.haut_genutzt = false
			x.wund_genutzt = 0
			x.naechster = 0.0
			x.schildwall = false
			x.beistand = 0
			x.geschlagen = false
			x.geworfen = [0, 0]
			for s: String in x.uses:
				x.uses[s] = 1
	kf.ui.tip_schliessen()
	kf.ui.refresh()


## von [liste] die, die ein Tipp auf ihre Mitte auch meint (nicht verdeckt von anderen der Liste oder von dem, der wählt)
func _treffbar(f: Variant, liste: Array) -> Array:
	var kb: Variant = kf.ui.kerbe
	return liste.filter(func(x: Variant) -> bool:
		var p: Vector2 = kb._mitte_mass(x)[0]
		return kb._am_finger(liste, p) == x and (x == f or not kb._trifft_selbst(f, p) or kb._naehe(x, p) < kb._naehe(f, p)))


func _weiter() -> void:
	if kf.ui.kerbe.vs.steht():
		await _knopf("Abbrechen")
	await _knopf("Zug beenden")
	await _knopf("Bestätigen")


## Können öffnen und [s] wählen
func _waehle(s: String) -> bool:
	return await _knopf("Können") and await _knopf(kf.mars.skills[s].de)


## [s] einmal im Zug von [f] spielen; false: in diesem Zug nicht zu spielen (Ziel zu weit weg oder verdeckt), später noch einmal
func _spiele(f: Variant, s: String, gegner: String, weg: String) -> bool:
	var m: Variant = kf.mars
	var ui: Variant = kf.ui
	var vs: Variant = ui.kerbe.vs
	var wer := "%s %s, %s, %s" % [f.id, m.skills[s].de, gegner, weg]
	var art: String = Mars.ziel_von(s)
	if m.blocked(f, s) != null:
		return false
	var ziele: Array = ui._zauberziele(f, s)
	var frei := _treffbar(f, ziele)
	var feinde := _treffbar(f, m.gk.gegner().filter(func(x: Variant) -> bool: return x.standing()))
	if feinde.is_empty() or frei.size() < mini(2, ziele.size()):
		return false
	var fehler0 := fehler
	var mana: int = f.sp
	if not ok(await _waehle(s), wer + ": nicht wählbar"):
		return true
	var ziel: Variant = ziele[0]
	if ziele.size() == 1:
		ok(vs.steht() and vs.plan.get("order") == ["use", s, ziel.id], wer + ": ein Ziel, die Vorschau steht nicht darauf")
	else:
		ok(ui.pick == "skill_at" and not vs.steht(), wer + ": mehrere Ziele, das Spiel fragt nicht")
		await _tipp(frei[0])
		ok(vs.plan.get("order") == ["use", s, frei[0].id], wer + ": Tipp auf das erste Ziel wählt es nicht (%s)" % [vs.plan])
		ziel = frei[1]
		await _tipp(ziel)
		ok(not kf.busy and vs.plan.get("order") == ["use", s, ziel.id], wer + ": Tipp auf das zweite wechselt nicht (%s)" % [vs.plan])
	if m.ziel_von(s) in ["SELF", "ALLY"]:
		await _tipp(feinde[0])
		ok(not kf.busy and vs.plan.get("order") == ["use", s, ziel.id], wer + ": Tipp auf einen Gegner macht daraus etwas anderes (%s)" % [vs.plan])
	if not ok(f.sp == mana and not kf.busy, wer + ": schon vor dem Auslösen bezahlt"):
		return true
	if weg == "Bestätigen":     # hier auch das Abbrechen: danach meint der Tipp die Waffe, und die Wahl geht noch einmal
		await _knopf("Abbrechen")
		ok(not vs.steht() and f.sp == mana, wer + ": Abbrechen lässt etwas stehen")
		await _tipp(feinde[0])
		ok(String(vs.plan.get("tun", "")) == "waffe" and vs.marke == feinde[0].id, wer + ": nach Abbrechen meint der Tipp nicht die Waffe (%s)" % [vs.plan])
		await _knopf("Abbrechen")
		ok(await _waehle(s), wer + ": nach Abbrechen nicht wählbar")
		if ziele.size() > 1:
			await _tipp(ziel)
	if vs.plan.get("order") != ["use", s, ziel.id]:     # schon gemeldet: weiter über den Befehl, damit die Wirkung trotzdem geprüft ist
		vs.handlung(f, ["use", s, ziel.id], "")
	if bool(vs.r.get("zu_nah", false)):     # Stoß: zu nah heißt kein Stoß (Chef 29.12.); für den Test steht das Ziel gerade weit genug weg
		var von: Vector2 = m.arena_punkte[f.id]
		var hin: Vector2 = (m.arena_punkte[ziel.id] - von).normalized() * 0.1
		for i in 40:
			if m._ebene().zu_nah(f, ziel) <= 0.0:
				break
			m.arena_punkte[ziel.id] += hin
		vs.neu_rechnen(f)
		ui.refresh()
	if not Mars.ZAUBER.has(s) and int(vs.r.get("tun", 0)) == 0:     # Handlung mit der Waffe: diesmal kommt er nicht heran
		return false
	var soll: Array = m.getroffene(s, ziel).map(func(x: Variant) -> String: return x.id)
	var ort: Vector2 = m.arena_punkte.get(f.id)
	var leben: int = ziel.hp
	var vorher := _stand(f)
	mitschnitt.clear()
	staende.clear()
	if weg == "Tipp":
		await _tipp(ziel)
	else:
		await _knopf("Bestätigen")
	if not ok(kf.busy or not mitschnitt.is_empty(), wer + ": löst nicht aus (%s)" % [vs.plan]):
		return true
	var fig: Variant = kf.figures[f.id]
	var fig_ort: Vector3 = fig.position
	var zf_ort: Vector3 = kf.figures[ziel.id].position
	var geflogen: int = kf.fx_zahl.get(Mars.ZAUBER_FX.get(s), 0)
	var bild := {}     # was seine Figur in diesem Zug spielt
	var bild_m := 0.0     # so weit ging sie im Bild auf das Ziel zu
	var vorbei := false
	for i in 1200:
		if not kf.busy:
			break
		await process_frame
		var wer_jetzt: Variant = kf.shown.get("actor")
		vorbei = vorbei or (wer_jetzt != null and String(wer_jetzt) != f.id)
		Engine.time_scale = 1.0 if Mars.ZAUBER.has(s) and not vorbei else SCHNELL     # nur das Bild des Zaubers in echter Zeit
		if not vorbei:
			bild[String(fig.anim.current_animation)] = true
			bild_m = maxf(bild_m, fig_ort.distance_to(zf_ort) - fig.position.distance_to(zf_ort))
	Engine.time_scale = 1.0
	var eigene := mitschnitt.filter(func(e: Dictionary) -> bool: return e["zug_von"] == f.id)     # nur die Meldungen seines Zugs
	var genannt := eigene.any(func(e: Dictionary) -> bool: return m.skills[s].de in String(e.text))
	ok(genannt or s == "H_KRAFT", wer + ": der Kampf nennt sie nicht")
	var kosten: int = int(m.skills[s].amount) if m.skills[s].cost == "SPELL_POINTS" else 0
	var bezahlt: int = mana - int(eigene[-1].sp[f.id]) if not eigene.is_empty() else -1
	ok(bezahlt == kosten, wer + ": Mana −%d statt −%d" % [bezahlt, kosten])
	var wuerfe := eigene.filter(func(e: Dictionary) -> bool: return Mars.ist_angriff(e.roll))
	var auf := {}
	for e: Dictionary in wuerfe:
		auf[String(e.target)] = int(auf.get(String(e.target), 0)) + 1
	var trifft := wuerfe.filter(func(e: Dictionary) -> bool: return bool(e.roll[4])).size()
	if art in ["FOE", "ROW"]:
		var da := auf.keys()
		da.sort()
		soll.sort()
		ok(da == soll and auf.values().all(func(n: int) -> bool: return n == m.wuerfe_von(s)), wer + ": gewürfelt auf %s statt je %d auf %s" % [auf, m.wuerfe_von(s), soll])
	else:
		ok(wuerfe.is_empty(), wer + ": schlägt zu (%s)" % [auf])
		var danach: Array = staende.reduce(func(a: Array, x: Array) -> Array: return a + x, [_stand(f)])
		var wirkt: bool = danach.any(func(x: Array) -> bool: return x[0] == f.id and x != vorher) \
			or eigene.any(func(e: Dictionary) -> bool: return int(e.hp[ziel.id]) > leben)
		ok(wirkt, wer + ": keine Wirkung auf %s" % ziel.id)
	var meter := 0.0
	if Mars.ZAUBER.has(s):
		ok(wuerfe.all(func(e: Dictionary) -> bool: return e.spell != null), wer + ": schlägt mit der Waffe")
		for e: Dictionary in eigene:
			meter = maxf(meter, (e.punkte[f.id] as Vector2).distance_to(ort) if e.has("punkte") and e.punkte.has(f.id) else 0.0)
		ok(meter < 0.01, wer + ": läuft %.2f m" % meter)
		ok(bild_m < 0.1 or ziel == f, wer + ": läuft im Bild %.2f m auf das Ziel zu" % bild_m)
		ok(not bild.keys().any(func(b: String) -> bool: return WAFFENSCHLAG.any(func(w: String) -> bool: return b.begins_with(w))), wer + ": schlägt im Bild mit der Waffe (%s)" % [bild.keys()])
		geflogen = int(kf.fx_zahl.get(Mars.ZAUBER_FX.get(s), 0)) - geflogen
		ok(geflogen > 0 or art == "SELF", wer + ": kein Zauber im Bild")
	gespielt[s] = true
	tafel["%s|%s|%s|%s" % [m.skills[s].de, f.id, gegner, weg]] = "%s, Mana −%d, Ziel %s, %s, im Bild %.2f m heran" % ["gut" if fehler == fehler0 else "FEHLER", bezahlt, ziel.id,
		"%d Würfe, %d Treffer" % [wuerfe.size(), trifft] if art in ["FOE", "ROW"] else "gewirkt", bild_m]
	return true


## alle [offen] = [Kennung des Wählenden, Fähigkeit, Weg] in einem Kampf durchspielen
func _alle(gegner: String, held: Variant, soeldner: Variant, nur: Array) -> void:
	var a := await _kampf(gegner, held, soeldner)
	var offen: Array = []
	var f: Variant = await _dran()
	for x: Variant in [kf.mars.find("hero"), kf.mars.find("merc")]:
		for s: String in kf.mars.moves(x):
			if s in nur:
				for weg: String in ["Tipp", "Bestätigen"]:
					# beide Wege für jede Fähigkeit; was schon der Held auf beiden spielt, zaubert der Söldner nur mit dem Tipp
					if weg == "Tipp" or x.id == "hero" or not s in kf.mars.moves(kf.mars.find("hero")):
						offen.append([x.id, s, weg])
	for runde in offen.size() * 3 + 6:
		if offen.is_empty() or f == null:
			break
		_auffrischen()
		await _warte(2)
		var fertig: Variant = null
		for o: Array in offen:
			if o[0] == f.id:
				if await _spiele(f, o[1], gegner, o[2]):
					fertig = o
					break
				if kf.ui.kerbe.vs.steht():
					await _knopf("Abbrechen")
				_auffrischen()
		if fertig != null:
			offen.erase(fertig)
		if not kf.busy and kf.ui.kerbe.waehlender() == f:
			await _weiter()
		f = await _dran()
	ok(offen.is_empty(), "%s: nicht gespielt %s" % [gegner, offen])
	a.queue_free()
	await _warte(5)


func _lauf() -> void:
	DisplayServer.window_set_size(Vector2i(540, 1170))
	root.size = Vector2i(540, 1170)
	OS.set_environment("PLATZ", "lichtung")
	var soll: Array = await _teil()
	for s: String in soll:
		ok(gespielt.has(s), "%s: kein Kampf spielt sie" % s)
	for k: String in tafel:
		print("ZAUBERTAFEL %s: %s" % [k.replace("|", ", "), tafel[k]])
	print("%s %d Fehler, %d gut, %d Fähigkeiten" % [_name(), fehler, gut, gespielt.size()])
	quit(1 if fehler else 0)


func _name() -> String:
	return "ZAUBERALLE"


## spielt den Teil dieses Tests und gibt zurück, was gespielt sein muss
func _teil() -> Array:
	for gegner: String in ["SPINNE", "WOLVES"]:
		await _alle(gegner, _held("Zauberlehrling", "*", "*", SCHULEN), _held("Klosterschüler", "*", "*", SCHULEN), Mars.ZAUBER.keys())
	return Mars.ZAUBER.keys()

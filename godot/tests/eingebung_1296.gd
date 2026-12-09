extends SceneTree
# 1296 (t289.3 ✗, Chef 15.11., 20:47, Bildschirmfoto Kampfbericht Probekampf Wölfe): die goldene Eingebung „Er will springen …
# Wechsel, und mir bleibt noch ein halber Zug“ kam nach der Ansage von Wolf 3, danach sprangen Wolf 1 und Wolf 2, bevor der Held zog.
# Regeln ohne Bild: Held (Kämpfer) und Söldner gegen das Wolfsrudel, Züge wie „Held Auto“, viele Kämpfe; nach jeder Eingebung zu
# Anspringen oder Flanke darf kein Gegner anspringen oder flankieren, bevor der Held handelt; im nächsten Zug des Helden ist
# „Wechsel“ aktiv (Positivfall, t290.9 am Gerät nicht eingetreten: Chef 16.11., 12:59).
# Aufruf: im Ordner godot mit -s res://tests/eingebung_1296.gd (Exit 0 = gut)

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const Brs = preload("res://regeln/brs.gd")
const Tabellen = preload("res://regeln/tabellen.gd")

const KAEMPFE := 60
const RAT := ["Er will springen", "He means to leap"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var tables = Tabellen.lade()
	var skills := {}
	for s in tables.skills:
		skills[s.id] = s
	var monsters := {}
	for m in tables.monsters:
		monsters[m.id] = m
	var eingebungen := 0
	var wechsel_danach := 0     # Züge des Helden nach einer Eingebung, geprüft auf aktiven Wechsel
	var fehler := 0
	var kerbe_an := false
	for k in KAEMPFE:
		var dice := Wuerfel.new(12960 + k)
		var foes: Array = Aufruf.gegner("WOLVES", monsters, dice)
		var hs: Dictionary = (tables.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
		hs.level = 1
		var party := [Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hs, int(tables.probe.FIGHTER.hero.hp), hs.second, skills)]
		var mars = Mars.new(party, foes, tables, dice, Wuerfel.new(96 + k))
		mars.brs_einrichten()
		kerbe_an = mars.kerbe
		mars.chosen = true
		var log: Array = []
		var react := func(_t, _i) -> String: return Mars.NONE
		mars.start(react)
		log.append_array(mars._take_log())
		var zuege := 0
		var rat_offen := false     # Positivfall (Chef 16.11., 12:59, t290.9): nach der Eingebung ist im nächsten Zug des Helden „Wechsel“ aktiv
		while mars.outcome == "ONGOING" and zuege < 200:
			zuege += 1
			var c = mars.current()
			if rat_offen and c.id == "hero":
				rat_offen = false
				wechsel_danach += 1
				if not mars.can_swap(c):
					fehler += 1
					print("FALSCH Kampf %d: nach der Eingebung ist „Wechsel“ im Zug des Helden nicht aktiv" % k)
			var neu: Array = mars.act(mars._auto_order(c), react)
			if neu.any(func(e): return e.get("cue") == "EINGEBUNG" and RAT.any(func(r): return String(e.text).begins_with(r))):
				rat_offen = true
			log.append_array(neu)
		var offen := -1     # Index der letzten Eingebung, auf die noch kein Zug des Helden folgte
		for i in log.size():
			var e: Dictionary = log[i]
			if e.get("cue") == "EINGEBUNG" and RAT.any(func(r): return String(e.text).begins_with(r)):
				eingebungen += 1
				offen = i
			elif offen >= 0 and e.get("actor") == "hero":
				offen = -1
			elif offen >= 0 and e.get("cue") == "FOE_STRIKES" and String(e.text).contains("Anspringen"):
				fehler += 1
				print("FALSCH Kampf %d: nach der Eingebung „%s“ zuerst „%s“, bevor der Held zog" % [k, String(log[offen].text).left(40), e.text])
				offen = -1
	# Kerben an (Chef 08.12., 16:24 R2): der Kerbenweg kennt kein Anspringen und keine Flanke, also keine Eingebung zum Wechsel;
	# offen im Projektplan. Geprüft bleibt, dass nach einer Eingebung kein Gegner anspringt, bevor der Held zieht
	if kerbe_an:
		print("gut   Kerben an: Eingebung zum Wechsel offen (R2, nicht gebaut), gesehen %d" % eingebungen)
	else:
		print("gut  " if eingebungen > 0 else "FALSCH ", "Eingebungen zum Wechsel in %d Kämpfen: %d, danach Züge des Helden mit Wechsel geprüft: %d" % [KAEMPFE, eingebungen, wechsel_danach])
	if not kerbe_an and (eingebungen == 0 or wechsel_danach == 0):
		fehler += 1
	print("EINGEBUNG1296 %s" % ("gut" if fehler == 0 else "%d Fehler" % fehler))
	quit(1 if fehler > 0 else 0)

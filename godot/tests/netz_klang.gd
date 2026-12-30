extends SceneTree
# Netz der Riesenspinne (Testbuild 334, Fund „Netz-Treffer ist stumm“): im echten Kampf klingt netz_treffer genau einmal je haftendem
# Netz, und zwar wenn es ankommt (netz_fx.json zeit.flug_s), nicht beim Abwurf; ein Netz daneben klingt nicht so; ohne haftendes
# Netz nie. Dazu ein weicher Schwung (netz_wurf) genau einmal, wenn das Netz die Spinne verlässt, und nie die Glasflasche (throw). Statt des Autoloads Klang hört ein Zeuge mit, der wie klang.gd rechnet. Dazu: die Aufnahmen gibt es trocken und je Ort.
# Aufruf: im Ordner godot mit -s res://tests/netz_klang.gd
const KlangS = preload("res://klang/klang.gd")
const NetzFx = preload("res://kampf/netz_fx.gd")
const Probe = preload("res://kampf/probe.gd")
const TOLERANZ_MS := 120.0

class Zeuge extends KlangS:
	var spiel_ms := 0.0
	var netze: Array = []       # [Zeit der Meldung, Zeit des Aufschlags] je haftendem Netz
	var treffer: Array = []     # Zeiten von netz_treffer
	var wurf: Array = []        # Zeiten von netz_wurf
	var glas := 0               # throw
	var daneben := 0
	func _process(dt: float) -> void: spiel_ms += dt * 1000.0
	func effekt(id: String, _pegel := 0.8, _tempo := 1.0, _nr := -1) -> void:
		if id == "netz_treffer": treffer.append(spiel_ms)
		elif id == "netz_wurf": wurf.append(spiel_ms)
		elif id == "throw": glas += 1
	func kampf(e: Dictionary, m, ms := -1) -> void:
		if e.cue != null and String(e.cue) == "WEB": netze.append([spiel_ms, spiel_ms + ms, ms])
		elif e.roll != null and e.actor != null and int(e.damage) == 0 and ms > 0:
			var f = m.find(e.actor)
			if f != null and f.monster != null and String(f.monster.id) == "giant_spider": daneben += 1
		super.kampf(e, m, ms)

var fehler := 0

func _initialize() -> void: _lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER NETZKLANG " + was)

func _lauf() -> void:
	var alt := root.get_node_or_null("Klang")
	if alt != null:
		root.remove_child(alt)
		alt.queue_free()
	var z := Zeuge.new()
	z.name = "Klang"
	root.add_child(z)
	for kl in ["netz_wurf", "netz_treffer"]:
		pruefe(not (z.kampftabelle.get(kl, {}) as Dictionary).is_empty(), "kampfklang.json ohne " + kl)
		for ort in ["sfx", "raum/cave", "raum/hall", "raum/room", "raum/tavern"]:
			for i in [1, 2, 3]: pruefe(ResourceLoader.exists("res://daten/klang/%s/%s_%d.ogg" % [ort, kl, i]), "Aufnahme fehlt: %s %s %d" % [ort, kl, i])
	var saat := 1
	while saat <= 12 and (z.netze.size() < 3 or z.daneben < 1):
		await _kampf(saat, z)
		saat += 1
	print("NETZKLANG %d Netze haften, %d Würfe und Bisse ohne Schaden, netz_wurf %d-mal, netz_treffer %d-mal, throw %d-mal" % [z.netze.size(), z.daneben, z.wurf.size(), z.treffer.size(), z.glas])
	pruefe(z.netze.size() >= 3 and z.daneben >= 1, "zu wenig Würfe für die Prüfung")
	pruefe(z.treffer.size() == z.netze.size(), "netz_treffer %d-mal bei %d haftenden Netzen" % [z.treffer.size(), z.netze.size()])
	pruefe(z.wurf.size() == z.netze.size(), "netz_wurf %d-mal bei %d haftenden Netzen" % [z.wurf.size(), z.netze.size()])
	pruefe(z.glas == 0, "Glasflasche (throw) klingt %d-mal" % z.glas)
	for i in mini(z.wurf.size(), z.netze.size()):
		var ab: float = z.netze[i][1] - NetzFx.arrives_ms()
		pruefe(absf(z.wurf[i] - ab) <= TOLERANZ_MS, "Schwung %.0f ms neben dem Abflug" % (z.wurf[i] - ab))
	for i in mini(z.treffer.size(), z.netze.size()):
		pruefe(absf(z.treffer[i] - z.netze[i][1]) <= TOLERANZ_MS, "Klang %.0f ms neben dem Aufschlag" % (z.treffer[i] - z.netze[i][1]))
		pruefe(float(z.netze[i][2]) >= NetzFx.arrives_ms(), "Aufschlag nach %d ms, kürzer als der Flug" % z.netze[i][2])
	print("NETZKLANG %d Fehler" % fehler)
	quit(mini(fehler, 1))

func _kampf(saat: int, z: Zeuge) -> void:
	seed(saat)
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.foe = "SPINNE"
	p.ohne_soeldner = true
	p.kerbe_an = true
	p.tables = Tabellen.lade()
	root.add_child(p)
	await process_frame
	p._start(saat)
	for i in 4: await process_frame
	var kf = p.fight
	if kf == null:
		pruefe(false, "kein Kampfort")
		return
	for i in 6000:
		await process_frame
		if kf.busy or kf.playing or not kf.beats.is_empty(): continue
		if kf.mars.outcome != "ONGOING" or (z.netze.size() >= 3 and z.daneben >= 1): break
		if kf.mars.pilot_next():
			kf.go_on()
		else:     # der Held wartet: die Spinne wirft
			kf.order(["wait"])
	await create_timer(1.0).timeout
	p.queue_free()
	await process_frame

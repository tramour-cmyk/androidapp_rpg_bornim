extends SceneTree
# Chef 28.12., 14:10, zu Dorfhund und Gasthaus-Katze: „winselt die Katze und winselt der Hund, wenn man dagegen läuft zum Beispiel.
# Eine gute Sache, dass die dann weglaufen. Oder wenn man sich ruhig hält, dass die sich rankuschelt, die Katze oder der Hund. Und schnurrt.“
# Je Tier: (1) angerempelt klagt es einmal, läuft weg, nie auf Gesperrtes, hält den Helden nicht auf und geht danach wieder seinen
# Tagesablauf; (2) steht der Held ruhig, kommt es heran, setzt sich dicht zu ihm, ohne in ihm zu stecken, und bleibt zurück, wenn
# er geht. Ohne Kaufmodell läuft der Hund aus den Katalogdaten wie in hund_dorf_test.
# Aufruf: im Ordner godot mit -s res://tests/tiere_held_28.gd
const DT := 1.0 / 30.0
const GEHT := 2.1                 # m/s, etwa das Gehen des Helden
const STECKT := 0.35              # m: näher sind Held und Tier ineinander

var fehler := 0
var klang: Node


func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok: fehler += 1


func _initialize() -> void: _lauf.call_deferred()


func laute(anfang: String) -> int:
	var n := 0
	for e: Dictionary in klang.protokoll:
		if String(e.was).begins_with(anfang): n += int(e.n)
	return n


func flach(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()


## Held läuft von [ab] geradeaus durch das Tier bis [bis], wartet dort und das Tier geht weiter; t: Name, Tier, Schritt, Karte, Laut
func rempeln(n: String, tier: Node3D, schritt: Callable, k: Karte, held: Node3D, ab: Vector3, bis: Vector3, laut: String) -> void:
	klang.ort(k, held)
	klang.protokoll.clear()
	held.position = ab
	for _i in 5: schritt.call(DT)
	var start := tier.position
	var gesperrt := 0
	var halt := 0
	var weit := 0.0
	var schnell := 0.0
	var nah := INF
	for _i in int(6.0 / DT):
		var rest := bis - held.position
		rest.y = 0
		if rest.length() > 0.05:
			var np: Vector3 = held.position + rest.normalized() * minf(GEHT * DT, rest.length())
			if tier.has_method("sperrt") and tier.sperrt(np + rest.normalized() * Held.RAND): halt += 1
			else: held.position = np
		var vor := tier.position
		schritt.call(DT)
		schnell = maxf(schnell, flach(tier.position, vor) / DT)
		if not k.begehbar(k.pos_kachel(tier.position)): gesperrt += 1
		weit = maxf(weit, flach(tier.position, start))
		nah = minf(nah, flach(tier.position, held.position))
	pruefe(laute(laut) == 1, "%s angerempelt: %s einmal (%d)" % [n, laut, laute(laut)])
	pruefe(weit > 1.0, "%s läuft weg (%.2f m, bis %.2f m/s)" % [n, weit, schnell])
	pruefe(halt == 0 and flach(held.position, bis) < 0.1, "%s hält den Helden nicht auf (%d Bilder)" % [n, halt])
	pruefe(nah > STECKT, "%s kommt ihm aus dem Weg, auch wenn er weitergeht (%.2f m)" % [n, nah])
	pruefe(gesperrt == 0, "%s läuft nie auf Gesperrtes (%d Bilder)" % [n, gesperrt])


## Held steht bei [wo]; das Tier kommt heran und setzt sich; dann geht er fort
func zutrauen(n: String, tier: Node3D, schritt: Callable, k: Karte, held: Node3D, wo: Vector3, fort: Vector3) -> void:
	held.position = wo
	klang.ort(k, held)
	var kam := -1.0
	var nah := INF
	var sass := false
	for i in int(60.0 / DT):
		schritt.call(DT)
		nah = minf(nah, flach(tier.position, wo))
		if String(tier.pause) == "Sitzen" and flach(tier.position, wo) < 1.0 and tier.nah_am_held(tier.kachel):
			kam = i * DT
			sass = true
			break
	pruefe(sass, "%s kommt zum ruhigen Helden und setzt sich dicht zu ihm (nach %.0f s, %.2f m)" % [n, kam, flach(tier.position, wo)])
	pruefe(sass and nah > STECKT, "%s steckt nicht im Helden (%.2f m)" % [n, nah])
	var hin := atan2(wo.x - tier.position.x, wo.z - tier.position.z)
	pruefe(sass and absf(angle_difference(hin, tier.rotation.y)) < 0.5, "%s schaut zu ihm" % n)
	var ort := tier.position
	klang.protokoll.clear()
	for _i in int(3.0 / DT):
		var rest := fort - held.position
		if rest.length() > 0.05: held.position += rest.normalized() * minf(GEHT * DT, rest.length())
		schritt.call(DT)
	pruefe(sass and flach(tier.position, ort) < 0.05 and laute("dog_whine") + laute("cat_meow") == 0, "er geht: %s bleibt zurück und klagt nicht" % n)


func _lauf() -> void:
	Leute.still = false
	await process_frame
	klang = root.get_node("Klang")
	klang.effekte_an = true
	# --- Dorfhund
	var kd := Karte.lade("village")
	var held := Node3D.new()
	var welt := Node3D.new()
	root.add_child(welt)
	welt.add_child(held)
	var kat: Dictionary = FigurenKatalog.figur("dorftiere", "hund")
	var st: Array = kat["stellen"]["village"]
	var mach := func() -> Leute:
		var l := Leute.new(kd, {"id": "hund1", "x": int(st[0][0]), "y": int(st[0][1]), "blick": "DOWN", "streifen": 2, "tier": "hund", "fell": "braun",
			"datei": "res://daten/dorftiere/kauf_hund-braun.bin", "info": "res://daten/dorftiere/kauf_hund-info.json",
			"tier_runde": st, "tier_verhalten": kat["verhalten"]}, held)
		welt.add_child(l)
		l.set_process(false)
		return l
	var platz := kd.kachel_pos(Vector2i(int(st[0][0]), int(st[0][1])))
	held.position = platz + Vector3(-4, 0, 0)
	var hund: Leute = mach.call()
	rempeln("Hund (schläft)", hund, hund._process, kd, held, platz + Vector3(-4, 0, 0), platz + Vector3(4, 0, 0), "dog_whine")
	held.position = kd.kachel_pos(Vector2i(2, 24))
	var orte := {}
	for _i in int(120.0 / DT):
		hund._process(DT)
		if hund.pause == "Schlafen": orte[hund.kachel] = true
	pruefe(st.any(func(p: Array) -> bool: return orte.has(Vector2i(int(p[0]), int(p[1])))), "Hund: danach wieder im Tagesablauf, schläft an %s" % [orte.keys()])
	hund.queue_free()
	hund = mach.call()
	zutrauen("Hund", hund, hund._process, kd, held, platz + Vector3(-2.2, 0, 0.3), platz + Vector3(-6, 0, 0.3))
	# --- Katze
	var ki := Karte.lade("inn")
	var katze_da := ki.kachel_pos(Vector2i(5, 2))
	held.position = ki.kachel_pos(Vector2i(2, 2))
	var g := Gasthausleben.baue(ki, held)
	root.add_child(g)
	g.set_process(false)
	rempeln("Katze (schläft)", g, g.schritt, ki, held, ki.kachel_pos(Vector2i(2, 2)), ki.kachel_pos(Vector2i(6, 2)), "cat_meow")
	pruefe(g.kachel != Vector2i(4, 4), "Katze flieht nicht in den Hocker")
	held.position = ki.kachel_pos(Vector2i(1, 6)) + Vector3(-50, 0, 0)
	var lag := false
	for _i in int(90.0 / DT):
		g.schritt(DT)
		if g.zustand == Gasthausleben.Zustand.SCHLAFEN and g.kachel in g.plaetze: lag = true
	pruefe(lag, "Katze: danach wieder im Tagesablauf, schläft an %s" % g.kachel)
	g.free()
	g = Gasthausleben.baue(ki, held)
	root.add_child(g)
	g.set_process(false)
	zutrauen("Katze", g, g.schritt, ki, held, katze_da + Vector3(-2.2, 0, 0), ki.kachel_pos(Vector2i(2, 2)))
	print("TIEREHELD28 %s, %d Fehler" % ["gut" if fehler == 0 else "FALSCH", fehler])
	g.free()
	welt.queue_free()
	await process_frame
	ModellSpeicher.leeren()
	quit(1 if fehler > 0 else 0)

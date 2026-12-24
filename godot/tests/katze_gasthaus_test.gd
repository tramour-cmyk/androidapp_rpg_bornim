extends SceneTree
# Gasthaus-Katze: steht im Gasthaus („inn“) auf begehbarem Boden, wechselt ueber die drei Plaetze
# aus figuren/katze-info.json (Kamin, Fass, Raummitte), streckt sich vor dem Losgehen und laeuft
# dabei nie durch Tisch („Y“), Tresen („K“) oder andere unbegehbare Kacheln.
# Aufruf: im Ordner godot mit -s res://tests/katze_gasthaus_test.gd

var fehler := 0


func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok:
		fehler += 1


func _initialize() -> void:
	var k: Karte = Karte.lade("inn")
	var daten: Dictionary = Gasthausleben.lade_daten()
	pruefe(not daten.is_empty(), "katze-info.json geladen")
	var soll_plaetze: Array = daten.get("plaetze", [])
	pruefe(soll_plaetze.size() == 3, "drei Schlafplaetze in den Daten: %d" % soll_plaetze.size())

	var held := Node3D.new()
	held.position = k.kachel_pos(Vector2i(4, 7))
	var g: Gasthausleben = Gasthausleben.baue(k, held)
	root.add_child(g)
	g.set_process(false)

	pruefe(g.modell != null, "Katzenmodell gasthaus_katze_r4c.glb geladen")
	pruefe(g.anim != null and g.anim.has_animation("Schlafen") and g.anim.has_animation("Strecken") and g.anim.has_animation("Gehen") and g.anim.has_animation("Sitzen") and g.anim.has_animation("Stehen"), "alle 5 Katzen-Clips vorhanden")
	pruefe(g.plaetze.size() == 3, "alle 3 Schlafplaetze im Gasthaus begehbar")
	for p: Vector2i in g.plaetze:
		var z: String = k.zeichen(p)
		pruefe(k.begehbar(p) and z != "Y" and z != "K", "Platz %s begehbar (%s)" % [p, z])

	pruefe(g.zustand == Gasthausleben.Zustand.SCHLAFEN, "startet schlafend am ersten Platz %s" % g.kachel)
	pruefe(g.kachel == g.plaetze[0], "Startplatz ist Kamin %s" % g.plaetze[0])

	var besuchte_plaetze: Dictionary = {g.kachel: true}
	var gesehene_zustaende: Dictionary = {g.zustand: true}
	var unzulaessig: Array = []
	var spruenge := 0
	var vorher: Vector3 = g.position
	var max_schritt: float = g.gang * g.gehen_faktor * 0.05 + 0.02

	# Rund 240 s simulieren: deckt alle 3 Schlafplaetze + Rueckkehr zum Kamin sicher ab.
	for _i: int in 4800:
		g.schritt(0.05)
		gesehene_zustaende[g.zustand] = true
		var pos_k: Vector2i = k.pos_kachel(g.position)
		var zch: String = k.zeichen(pos_k)
		if not k.begehbar(pos_k) or zch == "Y" or zch == "K":
			unzulaessig.append([pos_k, zch])
		if g.position.distance_to(vorher) > max_schritt:
			spruenge += 1
		vorher = g.position
		if g.zustand == Gasthausleben.Zustand.SCHLAFEN and g.kachel in g.plaetze:
			besuchte_plaetze[g.kachel] = true

	pruefe(unzulaessig.is_empty(), "Katze betritt nie Tisch, Tresen oder Unbegehbares (Verstoesse: %d)" % unzulaessig.size())
	pruefe(spruenge == 0, "keine Teleport-Spruenge (%d)" % spruenge)
	pruefe(besuchte_plaetze.size() == 3, "alle 3 Schlafplaetze besucht: %s" % [besuchte_plaetze.keys()])
	pruefe(gesehene_zustaende.has(Gasthausleben.Zustand.STRECKEN) and gesehene_zustaende.has(Gasthausleben.Zustand.GEHEN) and gesehene_zustaende.has(Gasthausleben.Zustand.SITZEN), "Zustaende Strecken, Gehen, Sitzen durchlaufen")

	# Gegenprobe mit Held auf einer typischen Wegkachel (Teppich 4,5): weicht aus ohne Tisch/Tresen zu beruehren.
	held.position = k.kachel_pos(Vector2i(4, 5))
	var held_beruehrt := 0
	for _j: int in 1800:
		g.schritt(0.05)
		var pos_k2: Vector2i = k.pos_kachel(g.position)
		if not k.begehbar(pos_k2):
			unzulaessig.append([pos_k2, k.zeichen(pos_k2)])
		if pos_k2 == Vector2i(4, 5):
			held_beruehrt += 1
	pruefe(unzulaessig.is_empty() and held_beruehrt == 0, "weicht stehendem Helden aus ohne Unbegehbares zu betreten (Held %d, unzulaessig %d)" % [held_beruehrt, unzulaessig.size()])

	print("KATZEGASTHAUS %s, %d Fehler" % ["gut" if fehler == 0 else "FALSCH", fehler])
	g.queue_free()
	held.free()
	await process_frame
	ModellSpeicher.leeren()
	quit(1 if fehler > 0 else 0)

# Chef 21.12. (Fund 1: der Hieb des Goblins im Leder aus der gehaltenen Lage begann hinter seinem Aufschlag und ging am Helden vorbei):
# misst je Modell und Ausrüstung der Gegner, an welcher Stelle der Bewegung „Hieb“ die Waffe vor dem Aufschlag am höchsten ist. Dort
# hält ausholen.gd sie. Nur Messung, kein Spielcode. Modelle, deren Lage so gebaut ist (arena.ausholen_gebaut), misst es nicht.
# Zeile AUSHOLEN <Modell[:Kit]> <von> <bis> (s): die Bilder um den höchsten Punkt, in denen die Waffe höchstens OBEN_M darunter steht;
# steigt die Waffe bis in den Aufschlag, der Anfang des Hiebs (0)
# Eintragen: tools/sim444/ausholen_eintragen.py. Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/ausholen_mess.gd (mit Kaufmodellen)
extends SceneTree

const Probe = preload("res://kampf/probe.gd")
const Arena = preload("res://regeln/arena.gd")
const Mess = preload("res://tests/schwung_mess.gd")
const KAEMPFE := ["GOBLINS", "KOBOLDS", "SKELETONS", "WIEDERGAENGER3", "SHAMANS", "SCOUTS", "KROGG", "GRAK"]
const BILD_S := 1.0 / 120.0
const OBEN_M := 0.05     # so weit unter dem höchsten Punkt gilt die Waffe noch als oben
var gesehen := {}


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	for k: String in KAEMPFE:
		var p: Variant = Probe.new()
		p.hero_cls = "FIGHTER"
		p.merc_cls = "CLERIC"
		p.foe = k
		root.add_child(p)
		await process_frame
		p._start(7)
		for j in 21:
			await process_frame
		if p.fight != null:
			for o: Variant in p.fight.figures.values():
				_figur(o)
			p.fight.queue_free()
		p.queue_free()
		for j in 3:
			await process_frame
	print("AUSHOLENMESS %d Modelle" % gesehen.size())
	quit(0)


func _figur(o: Variant) -> void:
	if o.fighter.monster == null or o.anim == null or not o.kann_ausholen():
		return
	var key: String = Arena.kit_key(o.fighter)
	if gesehen.has(key) or (Arena.w().get("ausholen_gebaut", {}) as Dictionary).has(key):
		return
	gesehen[key] = true
	var sk := o._find(o.model, "Skeleton3D") as Skeleton3D
	var auf := float(o.hieb[1])     # Aufschlag, gemessen beim Bau des Modells (<art>-info.json)
	var hoch := []
	o.anim.play("Hieb", 0.0)
	for i in int(auf / BILD_S) + 1:
		o.anim.seek(i * BILD_S, true)
		sk.force_update_all_bone_transforms()
		var h := -INF
		for c: Array in Mess.waffen(o):
			h = maxf(h, maxf((c[0] as Vector3).y, (c[1] as Vector3).y))
		hoch.append(h)
	var oben: int = hoch.find(hoch.max())
	if hoch.is_empty() or hoch[oben] == -INF:
		print("OHNE WAFFE %s" % key)
		return
	var von := oben
	while von > 0 and hoch[von - 1] >= hoch[oben] - OBEN_M:
		von -= 1
	var bis := oben
	while bis < hoch.size() - 1 and hoch[bis + 1] >= hoch[oben] - OBEN_M:
		bis += 1
	# steigt die Waffe bis in den Aufschlag (Hieb von unten), gibt es davor keinen Punkt oben: die Lage ist der Anfang des Hiebs
	if bis == hoch.size() - 1:
		von = 0
		bis = 0
	print("AUSHOLEN %s %.3f %.3f" % [key, von * BILD_S, bis * BILD_S])
	print("AUSKUNFT %s Aufschlag %.3f s, Waffe oben %.2f m über dem Boden, am Anfang %.2f m" % [key, auf, hoch[oben] - o.global_position.y, hoch[0] - o.global_position.y])

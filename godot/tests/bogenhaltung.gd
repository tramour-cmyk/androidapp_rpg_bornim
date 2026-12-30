# Haltung mit Bogen (Chef zu Build 332: „sieht nicht nach Schütze aus“; Bewegung Bogen_ruhe seit 771665a9a7 im Bau): Held und Söldner
# mit Bogen stehen im Kampf zwischen den Handlungen in Bogen_ruhe, mit jeder anderen Waffe wie bisher. Probekampf mit jedem Volk, Mann
# und Frau, mit und ohne Umhang, Kurzbogen und Langbogen; ohne Bild gemessen:
# 1 Stehen: Bogen_ruhe, auch nach Drehung, Treffer, Ausweichen, Umstoßen, Schuss und Waffenwechsel; Klinge, Schild und Stab unverändert.
# 2 Bogen: hängt an der linken Hand, die Sehne liegt näher am Körper als der Griff.
# 3 Übergänge: keine Hand bewegt sich je Bild weiter als hand_je_bild_m, kein Fuß gleitet im Stehen weiter als fuss_steht_m.
# Grenzen: tests/bogenhaltung.json. FAELLE=<n>: nur die ersten n Fälle; MESS=1: Wert je Übergang.
# Aufruf: im Ordner godot mit --headless --fixed-fps 30 -s res://tests/bogenhaltung.gd   (Exit 0 = gut)
extends SceneTree

const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const REGEL := "res://tests/bogenhaltung.json"
const BOGEN := "Bogen_ruhe"

var fehler := 0
var regel := {}
var weit := {}     # Übergang -> größter Weg einer Hand je Bild (m)
var fuss_weit := 0.0


func _initialize() -> void:
	_lauf.call_deferred()


func _pruefe(ok: bool, text: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER %s" % text)


func _stueck(base: String) -> Dictionary:
	return {"uid": 9900 + base.length(), "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null}


func _held(volk: String, waffe: String, zweite: String, schild: String, umhang: bool) -> BrsHeld:
	var h: BrsHeld = Testmodus.probeheld("Jägerkind", 3, volk)
	h.ausruestung["MAIN_HAND"] = _stueck(waffe)
	h.ausruestung.erase("OFF_HAND")
	h.ausruestung.erase("CLOAK")
	if schild != "":
		h.ausruestung["OFF_HAND"] = _stueck(schild)
	if umhang:
		h.ausruestung["CLOAK"] = _stueck("cloak")
	h.zweite = _stueck(zweite) if zweite != "" else null
	return h


func _ort(fig: Variant, knochen: String) -> Vector3:
	var sk := fig._find(fig.model, "Skeleton3D") as Skeleton3D
	return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(knochen)).origin


## [n] Bilder laufen lassen und den Weg der Hände je Bild messen (gegen den Körper, ohne seinen Gang)
func _miss(fig: Variant, was: String, n: int) -> void:
	var vor := {}
	for i in n:
		for k: String in ["hand_l", "hand_r"]:
			var p: Vector3 = _ort(fig, k) - _ort(fig, "pelvis")
			if vor.has(k):
				var w := p.distance_to(vor[k])
				if w > float(weit.get(was, 0.0)):
					weit[was] = w
					if OS.get_environment("MESS") != "":
						print("BOGENHALTUNG MESS %s %s %.1f cm in Bild %d, %s bei %.2f s" % [was, k, w * 100.0, i, fig.anim.current_animation, fig.anim.current_animation_position if fig.anim.is_playing() else -1.0])
			vor[k] = p
		await process_frame


func _steht(fig: Variant, soll: String, was: String) -> void:
	for i in 90:
		if String(fig.anim.current_animation) == soll and not (fig.tween and fig.tween.is_running()):
			break
		await process_frame
	_pruefe(String(fig.anim.current_animation) == soll, "%s: steht in „%s“ statt „%s“" % [was, fig.anim.current_animation, soll])


func _bogen_pruefen(kf: Variant, fig: Variant, was: String) -> void:
	var wk: Node = null
	for at: Node in fig.model.find_children("*", "BoneAttachment3D", true, false):
		if at.has_meta("was") and String(at.get_meta("was")).contains("bow"):
			wk = at
	_pruefe(wk != null and String(wk.bone_name).ends_with("_l"), "%s: kein Bogen an der linken Hand" % was)
	if wk == null:
		return
	for mi: MeshInstance3D in wk.find_children("*", "MeshInstance3D", true, false):
		var e: Dictionary = kf.ui.bogen_ohne_sehne(mi.mesh)
		if e.is_empty():
			continue
		var sehne: Vector3 = mi.global_transform * ((e["oben"] + e["unten"]) * 0.5)
		var leib := _ort(fig, "spine_03")
		var griff := _ort(fig, "hand_l")
		var naeher := Vector2(griff.x - leib.x, griff.z - leib.z).length() - Vector2(sehne.x - leib.x, sehne.z - leib.z).length()
		if OS.get_environment("MESS") != "":
			print("BOGENHALTUNG MESS %s: Sehne %.1f cm näher am Körper als die Hand, Bogen %.0f° aus der Senkrechten" % [was, naeher * 100.0,
				rad_to_deg((mi.global_transform.basis * (e["oben"] - e["unten"])).normalized().angle_to(Vector3.UP))])
		_pruefe(naeher > 0.0, "%s: die Sehne zeigt vom Schützen weg (%.1f cm)" % [was, naeher * 100.0])


func _fall(volk: String, g: String, waffe: String, umhang: bool) -> void:
	var was := "%s %s %s%s" % [volk, g, waffe, " mit Umhang" if umhang else ""]
	var a := Aufruf.new()
	root.add_child(a)
	var lage := {"eroeffnung": "HERO_FIRST", "blende": false, "kampfort": "wald:lichtung", "flaggen": {Mars.GESEHEN_RING: true}, "aussehen": {"geschlecht": g}}
	if not a.starte("GOBLINS", _held(volk, waffe, "longsword", "", umhang), _held(volk, waffe, "", "", umhang), "wald", "tag", 0, -1, -1, 1, Callable(), lage):
		_pruefe(false, was + ": kein Kampf")
		a.queue_free()
		return
	var kf: Variant = a.kampf
	for i in 30:
		await process_frame
	var fig: Variant = kf.figures["hero"]
	for id: String in ["hero", "merc"]:
		await _steht(kf.figures[id], BOGEN, "%s, %s zu Beginn" % [was, id])
	_bogen_pruefen(kf, fig, was)
	var fuss := [_ort(fig, "foot_l"), _ort(fig, "foot_r")]
	for i in 45:
		await process_frame
	if String(fig.anim.current_animation) == BOGEN:
		for i in 2:
			fuss_weit = maxf(fuss_weit, fuss[i].distance_to(_ort(fig, ["foot_l", "foot_r"][i])))
	# Drehung vor dem Tun, ohne dass etwas folgt
	fig._drehe_vor(-fig.global_transform.basis.z, 1.0)
	await _miss(fig, "Drehung", 45)
	await _steht(fig, BOGEN, was + ", nach der Drehung")
	fig.hurt(0, false)
	await _miss(fig, "Treffer", 45)
	await _steht(fig, BOGEN, was + ", nach dem Treffer")
	fig.dodge(0)
	await _miss(fig, "Ausweichen", 60)
	await _steht(fig, BOGEN, was + ", nach dem Ausweichen")
	fig.knocked_down(fig.global_position + fig.global_transform.basis.z)
	for i in 45:
		await process_frame
	fig.rise()
	await _steht(fig, BOGEN, was + ", nach dem Umstoßen")
	var ziel: Variant = kf.figures.values().filter(func(f: Variant) -> bool: return f.fighter.monster != null)[0]
	fig.strike(ziel, {"spell": null})
	var stehen := false
	for i in 120:
		stehen = stehen or String(fig.anim.current_animation) == "Stehen"
		if fig.schuss_held != null and fig.schuss_held.t >= 0.0:
			break
		await process_frame
	_pruefe(not stehen, was + ": vor dem Schuss in „Stehen“ statt in der Bogenhaltung")
	_pruefe(String(fig.anim.current_animation) == "Schuss_ganz", "%s: kein Schuss („%s“)" % [was, fig.anim.current_animation])
	await _miss(fig, "Schuss", 100)
	await _steht(fig, BOGEN, was + ", nach dem Schuss")
	kf.ui._waffe_nachziehen(fig, true)
	await _miss(fig, "Klinge", 6)
	await _steht(fig, "P1_IdleCombat", was + ", mit der Klinge")
	kf.ui._waffe_nachziehen(fig, false)
	await _miss(fig, "Bogen", 20)
	await _steht(fig, BOGEN, was + ", wieder mit dem Bogen")
	kf.queue_free()     # hängt an root, nicht an a; sonst kämpfen alle Fälle weiter
	print("BOGENHALTUNG %s geprüft (%.0f s)" % [was, Time.get_ticks_msec() / 1000.0])
	a.queue_free()
	await process_frame


## andere Waffen wie bisher: [Waffe, Schild, Haltung]
func _andere(waffe: String, schild: String, soll: String) -> void:
	var a := Aufruf.new()
	root.add_child(a)
	a.starte("GOBLINS", _held("Mensch", waffe, "", schild, false), null, "wald", "tag", 0, -1, -1, 1, Callable(),
		{"eroeffnung": "HERO_FIRST", "blende": false, "kampfort": "wald:lichtung", "flaggen": {Mars.GESEHEN_RING: true}})
	for i in 30:
		await process_frame
	await _steht(a.kampf.figures["hero"], soll, "%s %s" % [waffe, schild])
	a.kampf.queue_free()
	a.queue_free()
	await process_frame


func _lauf() -> void:
	regel = JSON.parse_string(FileAccess.get_file_as_string(REGEL))
	if not FileAccess.file_exists("res://daten/schuss-bewegungen.bin") or not FileAccess.file_exists("res://kampf/daten/shortbow.bin"):
		print("übersprungen BOGENHALTUNG: ohne Kaufmodelle (daten/schuss-bewegungen.bin, kampf/daten/shortbow.bin)")
		quit(0)
		return
	var faelle := []
	for volk: String in ["Mensch", "Elf", "Zwerg", "Hügelvolk", "Orkblütiger"]:     # Bogen und Umhang wechseln von Volk zu Volk
		for g: String in ["m", "w"]:
			var kurz: bool = ((faelle.size() >> 1) % 2 == 0) == (g == "m")
			faelle.append([volk, g, "shortbow" if kurz else "longbow", g == "w"])
	if OS.get_environment("FAELLE") != "":
		faelle = faelle.slice(0, int(OS.get_environment("FAELLE")))
	for f: Array in faelle:
		await _fall(f[0], f[1], f[2], f[3])
	await _andere("longsword", "", "P1_IdleCombat")
	await _andere("longsword", "round_shield", "SS_IdleCombat")
	await _andere("quarterstaff", "", "Stehen")
	for w: String in weit:
		print("BOGENHALTUNG %s: Hand höchstens %.1f cm je Bild" % [w, float(weit[w]) * 100.0])
		_pruefe(float(weit[w]) <= float(regel["hand_je_bild_m"].get(w, 0.0)), "%s: Hand springt %.1f cm in einem Bild" % [w, float(weit[w]) * 100.0])
	print("BOGENHALTUNG Fuß im Stehen höchstens %.2f cm bewegt" % (fuss_weit * 100.0))
	_pruefe(fuss_weit <= float(regel["fuss_steht_m"]), "ein Fuß gleitet im Stehen")
	print("BOGENHALTUNG %d Fälle, %s" % [faelle.size(), "gut" if fehler == 0 else "FEHLER %d" % fehler])
	quit(1 if fehler else 0)

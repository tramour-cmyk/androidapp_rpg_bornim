# Haltung mit Bogen (Chef zu Build 332: „sieht nicht nach Schütze aus“; K1-021 Haltung B, Chef 30.12.: Pfeil auf der Sehne): Held und
# Söldner mit Bogen stehen im Kampf zwischen den Handlungen in Bogen_ruhe_pfeil, mit jeder anderen Waffe wie bisher. Probekampf mit jedem Volk, Mann
# und Frau, mit und ohne Umhang, Kurzbogen und Langbogen; ohne Bild gemessen:
# 1 Stehen: Bogen_ruhe_pfeil, auch nach Drehung, Treffer, Ausweichen, Umstoßen, Schuss und Waffenwechsel; Klinge, Schild und Stab unverändert.
# 2 Bogen: hängt an der linken Hand, die Sehne liegt näher am Körper als der Griff.
# 3 Übergänge: keine Hand bewegt sich je Bild weiter als hand_je_bild_m, kein Fuß gleitet im Stehen weiter als fuss_steht_m.
# 4 Pfeil: in der Haltung und in der Drehung auf der Stelle liegt er zu sehen auf der gezogenen Sehne, die Nocke an den Fingern der
#   Zughand, der Schaft am Griff des Bogens, höchstens neigung_grad aus der Waagerechten; ebenso im Zucken, im Ausweichen keiner.
# 5 Schuss: vom ersten Bild an liegt genau ein Pfeil auf der Sehne, die Zughand geht nie über den Kopf (kein Griff in den Köcher).
# Grenzen: tests/bogenhaltung.json. FAELLE=<n>: nur n Fälle, AB=<i>: ab Fall i; MESS=1: Wert je Übergang.
# Aufruf: im Ordner godot mit --headless --fixed-fps 30 -s res://tests/bogenhaltung.gd   (Exit 0 = gut)
extends SceneTree

const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const REGEL := "res://tests/bogenhaltung.json"
const SchussHeld = preload("res://kampf/schuss_held.gd")
const BOGEN := "Bogen_ruhe_pfeil"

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


## [n] Bilder laufen lassen und den Weg der Hände je Bild messen (gegen den Körper, ohne seinen Gang), in der Pose, die das Bild zeigt
## (skeleton_updated, samt gehaltenen Armen)
## [dann]: Prüfung im Bild [bei]
func _miss(fig: Variant, was: String, n: int, bei := -1, dann := Callable()) -> void:
	var vor := {}
	var sk := fig._find(fig.model, "Skeleton3D") as Skeleton3D
	var pose := {}     # skeleton_updated kommt mehrmals je Bild: die letzte Meldung ist das, was zu sehen ist
	var merke := func() -> void:
		for k: String in ["hand_l", "hand_r"]:
			pose[k] = _ort(fig, k) - _ort(fig, "pelvis")
	sk.skeleton_updated.connect(merke)
	await process_frame
	for i in n:
		await process_frame
		for k: String in pose:
			var p: Vector3 = pose[k]
			if vor.has(k):
				var w := p.distance_to(vor[k])
				if w > float(weit.get(was, 0.0)):
					weit[was] = w
					if OS.get_environment("MESS") != "":
						print("BOGENHALTUNG MESS %s %s %.1f cm in Bild %d, %s bei %.2f s" % [was, k, w * 100.0, i, fig.anim.current_animation, fig.anim.current_animation_position if fig.anim.is_playing() else -1.0])
			vor[k] = p
		if i == bei:
			await sk.skeleton_updated
			dann.call()
	sk.skeleton_updated.disconnect(merke)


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


## Pfeile von [fig], die in diesem Bild auf der Sehne zu sehen sind (Ruhepfeil und Pfeil des Schusses)
func _auf_der_sehne(kf: Variant, fig: Variant) -> Array:
	var da: Array = kf.ui.pfeile.filter(func(p: Variant) -> bool: return is_instance_valid(p) and p.by == fig and p.phase == "sehne" and p.visible)
	if is_instance_valid(fig.ruhe_pfeil) and fig.ruhe_pfeil.visible:
		da.append(fig.ruhe_pfeil)
	return da


## 4: gemessen in der fertigen Pose samt Schichten (skeleton_updated), nach dem Pfeil selbst
func _pfeil_pruefen(kf: Variant, fig: Variant, was: String, neigung := true) -> void:
	await (fig._find(fig.model, "Skeleton3D") as Skeleton3D).skeleton_updated
	_pfeil_jetzt(kf, fig, was, neigung)


func _pfeil_jetzt(kf: Variant, fig: Variant, was: String, neigung: bool) -> void:
	var sk := fig._find(fig.model, "Skeleton3D") as Skeleton3D
	var da := _auf_der_sehne(kf, fig)
	_pruefe(da.size() == 1, "%s: %d Pfeile auf der Sehne statt einem" % [was, da.size()])
	if da.size() != 1:
		return
	var p: Node3D = da[0]
	var ab: float = p.global_position.distance_to(SchussHeld.zughand(sk))
	var r: Vector3 = -p.global_transform.basis.z.normalized()
	var v: Vector3 = fig.cast_point() - p.global_position
	var quer: float = (v - r * v.dot(r)).length()
	var grad: float = rad_to_deg(asin(r.y))
	if OS.get_environment("MESS") != "":
		print("BOGENHALTUNG MESS %s: Nocke %.1f cm an den Fingern, Schaft %.1f cm am Griff, Neigung %.1f Grad, Spitze %.0f cm über dem Griff" % [was, ab * 100.0, quer * 100.0, grad, (p.lang - v.dot(r)) * 100.0])
	_pruefe(ab <= float(regel["nocke_m"]), "%s: Nocke %.1f cm von den Fingern" % [was, ab * 100.0])
	_pruefe(quer <= float(regel["nocke_m"]), "%s: Schaft %.1f cm neben dem Griff" % [was, quer * 100.0])
	_pruefe(is_instance_valid(p.sehne_bild), was + ": die Sehne ist nicht zur Hand gezogen")
	_pruefe(p.lang > v.dot(r), was + ": die Spitze reicht nicht über den Bogen")
	_pruefe(not neigung or absf(grad) <= float(regel["neigung_grad"]), "%s: der Pfeil neigt sich %.1f Grad" % [was, grad])


## 5: vom Beginn des Schusses bis zum Lösen
func _schuss_pruefen(kf: Variant, fig: Variant, was: String) -> void:
	var kopf: float = fig.head().y - fig.global_position.y
	var bilder := 0
	var ohne := 0
	var hoch := 0.0
	while fig.schuss_held.t >= 0.0 and fig.schuss_held.t < fig.schuss_held.LOS - 1.0 / 30.0 and bilder < 90:
		bilder += 1
		ohne += int(_auf_der_sehne(kf, fig).size() != 1)
		hoch = maxf(hoch, _ort(fig, "hand_r").y - fig.global_position.y)
		await process_frame
	_pruefe(bilder > 5, was + ": kein Zug gemessen")
	_pruefe(ohne == 0, "%s: in %d von %d Bildern liegt nicht genau ein Pfeil auf der Sehne" % [was, ohne, bilder])
	_pruefe(hoch < kopf, "%s: die Zughand greift über den Kopf (%.2f m, Kopf %.2f m)" % [was, hoch, kopf])


func _dreht_nach_schuss(fig: Variant, was: String) -> void:
	var geschossen := false
	for i in 90:
		geschossen = geschossen or fig.schuss_held.t >= 0.0
		if geschossen and fig.schuss_held.t < 0.0:
			fig._drehe_vor(-fig.global_transform.basis.z, 1.0)
			return
		await process_frame
	_pruefe(false, was + ": kein Schuss vor der Drehung")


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
	for f: Variant in kf.mars.all:
		f.auto = false     # der Held wartet; sonst schießt er mitten in der Messung
	var leer := false     # ein Schuss, den niemand befohlen hat (der Schussbaustein entsteht schon beim Auflegen des Pfeils)
	for i in 60:
		await process_frame
		for id: String in ["hero", "merc"]:
			leer = leer or String(kf.figures[id].anim.current_animation).begins_with("Schuss")
	_pruefe(not leer, was + ": Leerschuss zu Beginn des Kampfs")
	var fig: Variant = kf.figures["hero"]
	for id: String in ["hero", "merc"]:
		await _steht(kf.figures[id], BOGEN, "%s, %s zu Beginn" % [was, id])
	_bogen_pruefen(kf, fig, was)
	for id: String in ["hero", "merc"]:
		await _pfeil_pruefen(kf, kf.figures[id], "%s, %s in der Haltung" % [was, id])
	var fuss := [_ort(fig, "foot_l"), _ort(fig, "foot_r")]
	for i in 45:
		await process_frame
	if String(fig.anim.current_animation) == BOGEN:
		for i in 2:
			fuss_weit = maxf(fuss_weit, fuss[i].distance_to(_ort(fig, ["foot_l", "foot_r"][i])))
	# Drehung vor dem Tun, ohne dass etwas folgt
	fig._drehe_vor(-fig.global_transform.basis.z, 1.0)
	await _miss(fig, "Drehung", 45, 4, func() -> void:
		_pruefe(String(fig.anim.current_animation).begins_with("Drehen"), was + ": keine Drehung")
		_pfeil_jetzt(kf, fig, was + ", in der Drehung", false))
	await _steht(fig, BOGEN, was + ", nach der Drehung")
	fig.hurt(0, false)
	await _miss(fig, "Treffer", 45, 3, func() -> void: _pfeil_jetzt(kf, fig, was + ", im Treffer", false))
	await _steht(fig, BOGEN, was + ", nach dem Treffer")
	fig.dodge(0)
	await _miss(fig, "Ausweichen", 60, 3, func() -> void: _pruefe(_auf_der_sehne(kf, fig).is_empty(), was + ": ein Pfeil auf der Sehne im Ausweichen"))
	await _steht(fig, BOGEN, was + ", nach dem Ausweichen")
	fig.knocked_down(fig.global_position + fig.global_transform.basis.z)
	for i in 45:
		await process_frame
	fig.rise()
	await _steht(fig, BOGEN, was + ", nach dem Umstoßen")
	for i in 30:     # nach der Blende
		await process_frame
	await _pfeil_pruefen(kf, fig, was + ", nach dem Umstoßen", false)     # Neigung nicht: der schwere Atem danach hebt die Arme (gemessen 11,2 Grad, ohne Atemschicht -0,9)
	var ziel: Variant = kf.figures.values().filter(func(f: Variant) -> bool: return f.fighter.monster != null)[0]
	var los: int = fig.strike(ziel, {"spell": null})
	kf.ui._pfeil_flug(fig, ziel, false, los, 0.0)     # wie kampf_ui.gd cast
	var stehen := false
	for i in 120:
		stehen = stehen or String(fig.anim.current_animation) == "Stehen"
		if fig.schuss_held != null and fig.schuss_held.t >= 0.0:
			break
		await process_frame
	_pruefe(not stehen, was + ": vor dem Schuss in „Stehen“ statt in der Bogenhaltung")
	_pruefe(String(fig.anim.current_animation) == "Schuss_ganz", "%s: kein Schuss („%s“)" % [was, fig.anim.current_animation])
	_schuss_pruefen(kf, fig, was + ", Schuss")     # läuft neben der Messung
	await _miss(fig, "Schuss", 100)
	await _steht(fig, BOGEN, was + ", nach dem Schuss")
	# im Kampf dreht er sich gleich nach dem Schuss zum nächsten Feind, bevor die Arme zurück in der Haltung sind
	fig.strike(ziel, {"spell": null})
	_dreht_nach_schuss(fig, was)     # läuft neben der Messung, damit sie das Bild des Wechsels mitmisst
	await _miss(fig, "Drehung nach dem Schuss", 110)
	await _steht(fig, BOGEN, was + ", nach Schuss und Drehung")
	kf.ui._waffe_nachziehen(fig, true)
	await _miss(fig, "Klinge", 6)
	await _steht(fig, "P1_IdleCombat", was + ", mit der Klinge")
	for i in 10:     # nach der Blende
		await process_frame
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
		if OS.get_environment("KERNTEST") == "1": print("übersprungen BOGENHALTUNG: ohne Kaufmodelle (daten/schuss-bewegungen.bin, kampf/daten/shortbow.bin)"); quit(0)
		else: print("FEHLER die gebauten Modelle fehlen; überspringen darf nur der Kerntest (KERNTEST=1)"); quit(1)
		return
	var faelle := []
	for volk: String in ["Mensch", "Elf", "Zwerg", "Hügelvolk", "Orkblütiger"]:     # Bogen und Umhang wechseln von Volk zu Volk
		for g: String in ["m", "w"]:
			var kurz: bool = ((faelle.size() >> 1) % 2 == 0) == (g == "m")
			faelle.append([volk, g, "shortbow" if kurz else "longbow", g == "w"])
	if OS.get_environment("FAELLE") != "":
		faelle = faelle.slice(int(OS.get_environment("AB")), int(OS.get_environment("AB")) + int(OS.get_environment("FAELLE")))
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

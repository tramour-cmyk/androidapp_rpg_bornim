extends SceneTree
# K1-137 (Chef 01.01., 17:34 und 17:40, Testbuild 337): auf Grafikstufe Niedrig flog der Funkenpfeil nicht („es kann ja nicht sein, dass
# wir auf niedrig gar nichts mehr sehen, wenn ein Magier einen Angriff macht“): kampf_ui.gd cast nahm den Weg des Paketgeschosses, das
# Paket gab auf Niedrig keins her, und gemalt wurde auch nichts. Auf Niedrig und auf Hoch wirkt hier jeder Zauber und Wurf einmal; die
# Liste kommt aus dem Spiel (Mars.ZAUBER_FX, regeln/zauber_gegner.json, Zauber.BOMBS, Pfeil, Netz), nicht aus dem Test.
#   sichtbar  vom Loslassen bis zur Ankunft ist in mehreren Bildern etwas da, das gezeichnet wird: ein neuer Körper mit Netz oder
#             Teilchen im Kampfort oder gemalte Tafeln
#   vorab     ist das Paket da, baut vorbereiten.gd das Geschoss auch auf Niedrig vor dem Kampf (kein Stocken beim ersten Zauber)
# Ohne Paket wird gemalt, der Segen fehlt dann ganz; darum nur in godot.yml (sperrend, mit Paket), nicht in logik.txt.
# Aufruf im Ordner godot: --headless --fixed-fps 30 -s res://tests/zauber_stufen_k1_137.gd   -> „ZAUBERSTUFEN 0 Fehler“

const Probe = preload("res://kampf/probe.gd")
const Mars = preload("res://regeln/mars.gd")
const Zauber = preload("res://kampf/zauber.gd")
const NetzFx = preload("res://kampf/netz_fx.gd")
const Vorbereiten = preload("res://kampf/vorbereiten.gd")
const MIND_BILDER := 3     # so viele Bilder zwischen Loslassen und Ankunft zeigen etwas
const NACHLAUF := 45       # Bilder, bis der vorige Zauber weg ist

var fehler := 0


func _initialize() -> void:
	_lauf.call_deferred()


func pruefe(gut: bool, was: String) -> void:
	if not gut:
		fehler += 1
	print("%s %s" % ["ok" if gut else "FEHLER", was])


## alle Bilder, die ein Zauber oder Wurf im Spiel hat
func _arten() -> Array[String]:
	var out: Array[String] = []
	var gegner: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://regeln/zauber_gegner.json"))
	for a: Variant in Mars.ZAUBER_FX.values() + gegner.values().filter(func(x: Variant) -> bool: return x is Dictionary).map(
			func(x: Dictionary) -> Variant: return x["zauber"]) + Zauber.BOMBS + ["ARROW", "WEB"]:
		if not out.has(String(a)):
			out.append(String(a))
	return out


## was von [n] gerade gezeichnet wird: Netze und laufende Teilchen; Lichter zählen nicht
func _gezeichnet(n: Node) -> bool:
	for g: Node in [n] + n.find_children("*", "GeometryInstance3D", true, false):
		if g is GPUParticles3D:
			if (g as GPUParticles3D).is_visible_in_tree() and (g as GPUParticles3D).emitting:
				return true
		elif g is GeometryInstance3D and (g as GeometryInstance3D).is_visible_in_tree():
			return true
	return false


func _wirke(kf: Node3D, art: String, by: String, on: String) -> int:
	var vorher := {}
	for n: Node in kf.get_children():
		vorher[n.get_instance_id()] = true
	var t0: float = kf.clock_ms
	var an_ms: float = Zauber.arrives(art)
	if art == "WEB":
		NetzFx.spawn_wurf(kf, kf.figures[by], kf.figures[on], false, 0.0, false, by, on)
		an_ms = NetzFx.arrives_ms()
	else:
		t0 += kf.ui.cast(art, by, on, false, false)
	var bilder := 0
	while kf.clock_ms < t0 + an_ms:
		await process_frame
		if kf.clock_ms < t0:
			continue
		var gemalt: bool = kf.ui.tafel != null and kf.ui.tafel.verts > 0 and kf.ui.spells.any(func(s: Dictionary) -> bool: return s.kind == art)
		if gemalt or kf.get_children().any(func(n: Node) -> bool: return not vorher.has(n.get_instance_id()) and n != kf.ui and _gezeichnet(n)):
			bilder += 1
	for i: int in NACHLAUF:
		await process_frame
	return bilder


func _stufe(stufe: int) -> void:
	Grafik.zwang = stufe
	Grafik.setze(self, stufe)
	var name: String = Grafik.STUFE_NAME[stufe]
	var p: Variant = Probe.new()
	p.hero_cls = "FIGHTER"
	p.merc_cls = "WIZARD"
	p.foe = "SPINNE"
	root.add_child(p)
	await process_frame
	p._start(3)
	for i: int in 4:
		await process_frame
	var kf: Node3D = p.fight
	kf.messpause = true
	var held: Variant = kf.mars.fighters().filter(func(x: Variant) -> bool: return x.side == "PARTY" and x.hero.cls == "WIZARD")[0]
	var feind: Variant = kf.mars.fighters().filter(func(x: Variant) -> bool: return x.side == "FOES")[0]
	for art: String in _arten():
		var by: String = feind.id if art == "WEB" else held.id
		var on: String = held.id if art in ["WEB", "HEAL", "BLESS"] else feind.id
		var n: int = await _wirke(kf, art, by, on)
		pruefe(n >= MIND_BILDER, "%s: %s in %d Bildern bis zur Ankunft zu sehen" % [name, art, n])
	var pfeil: Node3D = TrefferFx.projektil(TrefferFx.fuer_zauber("FIRE_BOLT"))
	if pfeil != null:     # Chef 01.01., 20:34: in der Größe des Pakets, mit dessen Licht; die Lichter spart Niedrig wie bei allen Paketen
		var lichter: int = pfeil.find_children("*", "Light3D", true, false).size()
		pruefe(is_equal_approx(float(pfeil.get("effect_scale")), 1.0) and (lichter > 0) == (stufe > Grafik.NIEDRIG),
			"%s: Funkenpfeil in Paketgröße (%.1f) mit %d Lichtern" % [name, float(pfeil.get("effect_scale")), lichter])
		pfeil.free()
	for z: String in Mars.ZAUBER_FX:
		var fx := TrefferFx.fuer_zauber(String(Mars.ZAUBER_FX[z]))
		if fx == "" or String(Mars.ZAUBER_FX[z]) == "MISSILES" or TrefferFx.szene(fx) == null:
			continue
		var v: Node3D = Vorbereiten.new(kf.ui, kf)
		kf.add_child(v)
		v._zauber(z, kf.figures[held.id], kf.figures[feind.id])
		for i: int in 600:
			if v.fertig():
				break
			v.schritt()
			await process_frame
			OS.delay_msec(5)
		pruefe(v.fertig() and v.get_child_count() > 0, "%s: %s liegt vor dem Kampf bereit" % [name, fx])
		v.queue_free()
	kf.queue_free()
	p.queue_free()
	for i: int in 5:
		await process_frame


func _lauf() -> void:
	print("ZAUBERSTUFEN Paket R1 %s" % ("da" if TrefferFx.szene(TrefferFx.fuer_zauber("FIRE_BOLT")) != null else "nicht da"))
	for s: int in [Grafik.NIEDRIG, Grafik.HOCH]:
		await _stufe(s)
	print("ZAUBERSTUFEN %d Fehler" % fehler)
	quit(mini(fehler, 1))

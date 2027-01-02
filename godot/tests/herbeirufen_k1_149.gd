# K1-149 (Chef 02.01., 454514526 zur Tafel Runde 2): Beschwoerungskreis beim Herbeirufen.
# Prueft fuer alle gerufenen Zweibeiner (Figur.ZWEI, keine Tiere):
#   1. werte.json fx.effekte.herbeirufen + fx.anlass.herbeirufen mit den abgenommenen Bernstein-Werten
#      (0 Lichter, Flash/Shock/Pillar weg, Smoke 20 / [0.9, 1.4], zeige_ms 2000, dauer_ms 3600 > 3000)
#   2. TrefferFx.daempfe() entfernt alle Light3D und weg-Knoten und setzt Smoke-Anzahl/-Groesse
#   3. Kampfort._play_say() mit realem mars._summon(grak): Goblin anfangs unsichtbar im Kreis (0 Lichter),
#      nach zeige_ms sichtbar, Effekt lebt nach 3.0 s weiter (bis dauer_ms) und wird danach freigegeben
#   4. Gemeinsame Regel: zweiter gerufener Zweibeiner (skeleton, called_in=true) nutzt denselben Kreis;
#      gerufenes Tier (wolf, called_in=true), nicht gerufener Zweibeiner (called_in=false) und Rueckfall
#      (TrefferFx.an=false) erscheinen sofort sichtbar ohne Beschwoerungskreis.
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/herbeirufen_k1_149.gd
extends SceneTree

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kampfort = preload("res://kampf/kampfort.gd")
const Figur = preload("res://kampf/figur.gd")
const Aufruf = preload("res://kampf/aufruf.gd")

const ERWARTET_PFAD := "res://addons/reeboo_vfx/pack3_effects/summon_circle.tscn"
const ERWARTET_WEG: Array[String] = ["Flash", "Shock", "Pillar"]
const ERWARTET_TON: Array[float] = [1.0, 0.88, 0.62]
const ERWARTET_SMOKE_GROESSE: Array[float] = [0.9, 1.4]

var fehler := 0
var _nutzt_ersatz := false


func _initialize() -> void:
	_lauf.call_deferred()


func pruefe(gut: bool, was: String) -> void:
	if not gut:
		fehler += 1
	print("%s %s" % ["ok" if gut else "FEHLER", was])


func _baue_ersatz_szene() -> PackedScene:
	var wurzel := Node3D.new()
	wurzel.name = "SummonCircle"
	for ln: String in ["Light", "ArriveLight"]:
		var li := OmniLight3D.new()
		li.name = ln
		wurzel.add_child(li)
		li.owner = wurzel
	for kn: String in ["Circle", "Pool", "Flash", "Shock", "Pillar", "Burst", "Smoke"]:
		var gp := GPUParticles3D.new()
		gp.name = kn
		gp.one_shot = true
		gp.lifetime = 1.6 if kn == "Smoke" else 1.0
		var pm := ParticleProcessMaterial.new()
		pm.color = Color(0.65, 0.35, 1.0, 1.0)
		gp.process_material = pm
		gp.amount = 12 if kn == "Smoke" else 1
		wurzel.add_child(gp)
		gp.owner = wurzel
	var ps := PackedScene.new()
	ps.pack(wurzel)
	wurzel.free()
	return ps


func _zaehle_lichter(n: Node) -> int:
	var c := 0
	for ch: Node in n.find_children("*", "", true, false):
		if ch is Light3D:
			c += 1
	return c


func _neue_fx_knoten(fight: Node3D, vorher: Dictionary) -> Array[Node]:
	var neu: Array[Node] = []
	for ch: Node in fight.get_children():
		if not vorher.has(ch.get_instance_id()) and ch.name.begins_with("SummonCircle"):
			neu.append(ch)
	return neu


func _merke_kinder(fight: Node3D) -> Dictionary:
	var m := {}
	for ch: Node in fight.get_children():
		m[ch.get_instance_id()] = true
	return m


func _array_nahe(a: Variant, soll: Array[float]) -> bool:
	if not (a is Array):
		return false
	var arr: Array = a
	if arr.size() != soll.size():
		return false
	for i: int in soll.size():
		if not is_equal_approx(float(arr[i]), soll[i]):
			return false
	return true


func _array_text_gleich(a: Variant, soll: Array[String]) -> bool:
	if not (a is Array):
		return false
	var arr: Array = a
	if arr.size() != soll.size():
		return false
	for i: int in soll.size():
		if String(arr[i]) != soll[i]:
			return false
	return true


func _basis_meldung(fight: Node3D, actor_id: String, text: String) -> Dictionary:
	var hp := {}
	var places := {}
	var sp := {}
	for f: Variant in fight.mars.all:
		hp[f.id] = f.hp
		places[f.id] = f.place
		sp[f.id] = f.sp
	return {
		"text": text,
		"actor": actor_id,
		"target": null,
		"damage": 0,
		"hp": hp,
		"places": places,
		"intents": {},
		"roll": null,
		"queue": [],
		"sp": sp,
		"answer": false,
		"wound": false,
		"spell": null,
		"cue": null,
		"status": {},
		"gute": {},
		"hidden": {},
		"wucht": null,
	}


func _pruefe_daten() -> void:
	var fx_name: String = TrefferFx.fuer_anlass("herbeirufen")
	pruefe(fx_name == "herbeirufen", "fx.anlass.herbeirufen zeigt auf 'herbeirufen' (ist '%s')" % fx_name)
	var e: Dictionary = TrefferFx.eintrag("herbeirufen")
	pruefe(not e.is_empty(), "fx.effekte.herbeirufen ist in werte.json vorhanden")
	if e.is_empty():
		return
	pruefe(String(e.get("art", "")) == "teilchen", "herbeirufen art == teilchen")
	pruefe(String(e.get("pfad", "")) == ERWARTET_PFAD, "herbeirufen pfad == summon_circle.tscn")
	pruefe(e.has("lichter") and not bool(e.get("lichter", true)), "herbeirufen lichter == false (0 Zusatzlichter)")
	pruefe(_array_text_gleich(e.get("weg", []), ERWARTET_WEG), "herbeirufen weg == [Flash, Shock, Pillar]")
	pruefe(is_equal_approx(float(e.get("grau", -1.0)), 1.0), "herbeirufen grau == 1.0")
	pruefe(_array_nahe(e.get("ton", []), ERWARTET_TON), "herbeirufen ton == [1.0, 0.88, 0.62]")
	pruefe(is_equal_approx(float(e.get("hell", -1.0)), 0.85), "herbeirufen hell == 0.85")
	pruefe(is_equal_approx(float(e.get("glanz", -1.0)), 0.38), "herbeirufen glanz == 0.38")
	pruefe(is_equal_approx(float(e.get("groesse", -1.0)), 0.68), "herbeirufen groesse == 0.68")
	var teile: Dictionary = e.get("teile", {})
	var smoke: Dictionary = teile.get("Smoke", {})
	pruefe(int(smoke.get("anzahl", 0)) == 20, "herbeirufen Smoke anzahl == 20")
	pruefe(_array_nahe(smoke.get("groesse", []), ERWARTET_SMOKE_GROESSE), "herbeirufen Smoke groesse == [0.9, 1.4]")
	var zeige_ms: int = int(e.get("zeige_ms", 0))
	var dauer_ms: int = int(e.get("dauer_ms", 0))
	pruefe(zeige_ms == 2000, "herbeirufen zeige_ms == 2000 (ist %d)" % zeige_ms)
	pruefe(dauer_ms >= 3600, "herbeirufen dauer_ms >= 3600 gegen alten 3s-Abbruch (ist %d)" % dauer_ms)

	var sz: PackedScene = TrefferFx.szene("herbeirufen")
	if sz == null:
		sz = _baue_ersatz_szene()
		TrefferFx._szenen["herbeirufen"] = sz
		_nutzt_ersatz = true
		print("HINWEIS Ersatz-SummonCircle aktiv (Realszene im Bau vorhanden)")
	else:
		print("HINWEIS Reale summon_circle.tscn geladen")
	var inst: Node = sz.instantiate()
	TrefferFx.daempfe("herbeirufen", inst, e)
	pruefe(_zaehle_lichter(inst) == 0, "daempfe entfernt alle Light3D-Knoten")
	for kn: String in ERWARTET_WEG:
		pruefe(inst.find_child(kn, true, false) == null, "daempfe entfernt Knoten %s" % kn)
	var sm_node: GPUParticles3D = inst.find_child("Smoke", true, false) as GPUParticles3D
	pruefe(sm_node != null and sm_node.amount == 20, "daempfe setzt Smoke.amount == 20")
	var sm_pm: ParticleProcessMaterial = sm_node.process_material as ParticleProcessMaterial if sm_node != null else null
	pruefe(
		sm_pm != null and is_equal_approx(sm_pm.scale_min, 0.9) and is_equal_approx(sm_pm.scale_max, 1.4),
		"daempfe setzt Smoke scale [0.9, 1.4]"
	)
	inst.free()


func _warte_bilder(n: int) -> void:
	for _i: int in n:
		await process_frame


func _lauf() -> void:
	_pruefe_daten()

	var tables: Dictionary = Tabellen.lade()
	var dice := Wuerfel.new(149)
	var skills := {}
	for s: Dictionary in tables.skills:
		skills[s.id] = s
	var monsters := {}
	for m: Dictionary in tables.monsters:
		monsters[m.id] = m

	var hs: Dictionary = tables.probe["WIZARD"].hero
	var party := [
		Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), hs.hero, int(hs.hp), hs.hero.second, skills),
	]
	party[0].hero = party[0].hero.duplicate()
	party[0].hero["kleid"] = BrsHeld.fuer_spiel(String(party[0].hero["name"]), "Mensch", String(party[0].hero["herkunft"])).ausruestung

	var foes: Array = Aufruf.gegner("GRAK", monsters, dice, -1, false)
	var fight: Node3D = Kampfort.new()
	fight.ort = "hoehle"
	fight.platz = "halle"
	fight.messpause = true
	if not fight.setup(party, foes, tables, {"potion": 2}, func(_outcome: Variant) -> void: pass, 149, {}):
		pruefe(false, "fight.setup fehlgeschlagen")
		quit(1)
		return
	root.add_child(fight)
	await _warte_bilder(4)
	var warten := 0
	while fight.busy and warten < 120:
		warten += 1
		await process_frame
	fight.beats_lock.lock()
	fight.beats.clear()
	fight.beats_lock.unlock()

	# A: Echter Goblin-Ruf ueber mars._summon(grak) -> _play_say()
	var grak_f: Mars.Fighter = fight.mars.find("grak")
	pruefe(grak_f != null, "Grak im Kampf vorhanden")
	if grak_f == null:
		quit(1)
		return
	var alt_an: bool = TrefferFx.an
	TrefferFx.an = true
	Grafik.zwang = Grafik.HOCH
	Grafik.aktiv = Grafik.HOCH

	var vorher_a: Dictionary = _merke_kinder(fight)
	fight.mars._summon(grak_f)
	var ruf_beat: Dictionary = {}
	fight.beats_lock.lock()
	for b: Dictionary in fight.beats:
		if b.has("say") and String(b.say.get("actor", "")) == "gob1":
			ruf_beat = b.say
			break
	fight.beats.clear()
	fight.beats_lock.unlock()
	pruefe(not ruf_beat.is_empty(), "mars._summon erzeugte Meldung fuer gob1")
	if not ruf_beat.is_empty():
		fight._play_say(ruf_beat)
		var gob_fig: Figur = fight.figures.get("gob1")
		var fx_a: Array[Node] = _neue_fx_knoten(fight, vorher_a)
		pruefe(gob_fig != null, "gob1-Figur angelegt")
		pruefe(fx_a.size() == 1, "genau ein Beschwoerungskreis fuer gob1 erzeugt (ist %d)" % fx_a.size())
		if not fx_a.is_empty():
			var fx_node: Node = fx_a[0]
			var fx_ref: WeakRef = weakref(fx_node)
			pruefe(_zaehle_lichter(fx_node) == 0, "laufender Beschwoerungskreis hat 0 Light3D")
			pruefe(gob_fig != null and not gob_fig.visible, "gob1 ist sofort beim Start des Kreises unsichtbar")
			await _warte_bilder(30) # ~1.0 s bei 30 fps
			pruefe(gob_fig != null and not gob_fig.visible, "gob1 bleibt bei ~1.0 s noch unsichtbar")
			pruefe(fx_ref.get_ref() != null, "Beschwoerungskreis lebt bei ~1.0 s")
			await _warte_bilder(38) # ~2.27 s bei 30 fps
			pruefe(gob_fig != null and gob_fig.visible, "gob1 wird nach zeige_ms (2.0 s) sichtbar")
			pruefe(fx_ref.get_ref() != null, "Beschwoerungskreis klingt bei ~2.27 s noch aus")
			await _warte_bilder(26) # ~3.13 s bei 30 fps (> alte 3.0 s Grenze!)
			pruefe(fx_ref.get_ref() != null, "Beschwoerungskreis lebt bei ~3.13 s ueber alter 3.0s-Grenze")
			await _warte_bilder(28) # ~4.07 s bei 30 fps
			pruefe(fx_ref.get_ref() == null, "Beschwoerungskreis ist nach dauer_ms freigegeben")
		elif gob_fig != null:
			pruefe(false, "gob1 ist ohne Effekt nicht im Beschwoerungskreis verborgen")

	# B: Gemeinsame Regel fuer alle gerufenen Zweibeiner (skeleton, called_in = true)
	var skel_m: Dictionary = (monsters["skeleton"] as Dictionary).duplicate(true)
	var skel_f: Mars.Fighter = Mars.monster_fighter("skel_test", Vector2i(Mars.BACK, 0), skel_m, 10)
	skel_f.called_in = true
	fight.mars.all.append(skel_f)
	var vorher_b: Dictionary = _merke_kinder(fight)
	fight._play_say(_basis_meldung(fight, skel_f.id, "Test Skelett"))
	var skel_fig: Figur = fight.figures.get(skel_f.id)
	var fx_b: Array[Node] = _neue_fx_knoten(fight, vorher_b)
	pruefe(skel_fig != null and not skel_fig.visible, "gerufenes Skelett (Zweibeiner) startet unsichtbar")
	pruefe(fx_b.size() == 1, "gerufenes Skelett nutzt denselben Beschwoerungskreis (ist %d)" % fx_b.size())
	if not fx_b.is_empty():
		pruefe(_zaehle_lichter(fx_b[0]) == 0, "Kreis beim Skelett hat 0 Light3D")
		fx_b[0].queue_free()

	# C: Keine Tiere (wolf, called_in = true)
	var wolf_m: Dictionary = (monsters["wolf"] as Dictionary).duplicate(true)
	var wolf_f: Mars.Fighter = Mars.monster_fighter("wolf_test", Vector2i(Mars.BACK, 1), wolf_m, 10)
	wolf_f.called_in = true
	fight.mars.all.append(wolf_f)
	var vorher_c: Dictionary = _merke_kinder(fight)
	fight._play_say(_basis_meldung(fight, wolf_f.id, "Test Wolf"))
	var wolf_fig: Figur = fight.figures.get(wolf_f.id)
	var fx_c: Array[Node] = _neue_fx_knoten(fight, vorher_c)
	pruefe(wolf_fig != null and wolf_fig.visible, "gerufener Wolf (Tier) erscheint sofort sichtbar")
	pruefe(fx_c.is_empty(), "gerufener Wolf (Tier) bekommt keinen Beschwoerungskreis (ist %d)" % fx_c.size())

	# D: Nicht gerufener Zweibeiner (called_in = false)
	var gob_alt_m: Dictionary = (monsters["goblin"] as Dictionary).duplicate(true)
	var gob_alt_f: Mars.Fighter = Mars.monster_fighter("gob_nicht_gerufen", Vector2i(Mars.BACK, 0), gob_alt_m, 10)
	gob_alt_f.called_in = false
	fight.mars.all.append(gob_alt_f)
	var vorher_d: Dictionary = _merke_kinder(fight)
	fight._play_say(_basis_meldung(fight, gob_alt_f.id, "Test Goblin direkt"))
	var gob_alt_fig: Figur = fight.figures.get(gob_alt_f.id)
	var fx_d: Array[Node] = _neue_fx_knoten(fight, vorher_d)
	pruefe(gob_alt_fig != null and gob_alt_fig.visible, "nicht gerufener Zweibeiner erscheint sofort sichtbar")
	pruefe(fx_d.is_empty(), "nicht gerufener Zweibeiner bekommt keinen Beschwoerungskreis (ist %d)" % fx_d.size())

	# E: Rueckfall bei deaktivierten Effekten (TrefferFx.an = false)
	TrefferFx.an = false
	var gob_aus_m: Dictionary = (monsters["goblin"] as Dictionary).duplicate(true)
	var gob_aus_f: Mars.Fighter = Mars.monster_fighter("gob_fx_aus", Vector2i(Mars.BACK, 1), gob_aus_m, 10)
	gob_aus_f.called_in = true
	fight.mars.all.append(gob_aus_f)
	var vorher_e: Dictionary = _merke_kinder(fight)
	fight._play_say(_basis_meldung(fight, gob_aus_f.id, "Test FX aus"))
	var gob_aus_fig: Figur = fight.figures.get(gob_aus_f.id)
	var fx_e: Array[Node] = _neue_fx_knoten(fight, vorher_e)
	pruefe(gob_aus_fig != null and gob_aus_fig.visible, "bei TrefferFx.an=false bleibt gerufener Goblin sofort sichtbar")
	pruefe(fx_e.is_empty(), "bei TrefferFx.an=false wird kein Beschwoerungskreis erzeugt")

	TrefferFx.an = alt_an
	if _nutzt_ersatz:
		TrefferFx._szenen.erase("herbeirufen")
	Grafik.zwang = -1
	fight.queue_free()
	await _warte_bilder(2)
	print("HERBEIRUFEN_K1_149 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

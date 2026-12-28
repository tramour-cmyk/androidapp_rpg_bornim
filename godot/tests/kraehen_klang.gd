extends SceneTree
# Chef 28.12. (Entscheidung C): Krähen sind zu hören: Flügelschlag und Krächzen beim Auffliegen, ab und zu ein ferner Ruf. Krähen
# der Dorfkarte ohne Kaufmodelle; eine Unterklasse von klang.gd steht als /root/Klang und schreibt mit, was gestartet wird, und
# welche Datei wirklich im Spieler liegt. Erst ohne Rufdateien (nur Flügel, kein Eintrag „keine Aufnahme“), dann mit crow_caw_1–3 und
# crow_far_1–3: alle sechs sind da (tools/klang/kraehen.py), laden und kommen dran, nie zweimal dieselbe hintereinander.
# Braucht daten/klang/liste.json. Aufruf im Ordner godot: headless, -s res://tests/kraehen_klang.gd -> „KRAEHENKLANG …“

const HORCHER := """extends "res://klang/klang.gd"
var gehoert: Array = []
var ferne: Array = []
var dateien: Array = []   # Dateinamen, die in einen Spieler kamen, der Reihe nach
var lage := "KARTE"
func effekt(id: String, pegel := 0.8, tempo := 1.0, nr := -1) -> void:
	gehoert.append([id, pegel, tempo, nr])
	var vorher := _naechster
	super.effekt(id, pegel, tempo, nr)
	if _naechster != vorher: dateien.append(_effekte[vorher].stream.resource_path.get_file().get_basename())
func fern_effekt(id: String, pegel: float, s: float, nr := -1) -> void:
	ferne.append([id, pegel, s, nr])
	_fern.stream = null
	super.fern_effekt(id, pegel, s, nr)
	if _fern.stream: dateien.append(_fern.stream.resource_path.get_file().get_basename())
func _lage() -> String: return lage
"""

const RUFE := ["crow_caw_1", "crow_caw_2", "crow_caw_3", "crow_far_1", "crow_far_2", "crow_far_3"]
const NAH_HOECHST_S := 1.6    # nah: kurzer Schreck (Auftrag 28.12.: höchstens etwa 1,5 s)
const FERN_HOECHST_S := 4.0   # fern: mit Hall

var fehler := 0
var kl
var b: BodenLeben
var held: Node3D

func pruefe(ok: bool, was: String) -> void:
	print(("gut  " if ok else "FALSCH ") + was)
	if not ok: fehler += 1

func _initialize() -> void: _lauf.call_deferred()

func von(id: String) -> Array: return kl.gehoert.filter(func(g): return g[0] == id)

func setze_alle() -> void:
	for kr in b.kraehen:
		kr["zust"] = "sitzt"; kr["t"] = 1.0
		(kr["n"] as Node3D).position = kr["heim"]

## Held neben den Schwarm, ein Schritt der Krähen, dann warten, bis die versetzten Laute gestartet sind
func scheuche(nacht := 0.0) -> Array:
	kl.gehoert.clear()
	setze_alle()
	b._kraehen(0.01, nacht, held)
	var gleich: int = kl.gehoert.size()
	await create_timer(1.6).timeout
	return [gleich, kl.gehoert.size()]

func liste_mit(rufe: bool) -> void:
	var l: Array = kl.liste["sfx"].filter(func(n): return not String(n).begins_with("crow_"))
	if rufe: l.append_array(RUFE)
	kl.liste["sfx"] = l

func _lauf() -> void:
	var echt := root.get_node_or_null("Klang")
	if echt: root.remove_child(echt); echt.queue_free()
	var s := GDScript.new(); s.source_code = HORCHER; s.reload()
	kl = s.new(); kl.name = "Klang"; root.add_child(kl)
	held = Node3D.new(); root.add_child(held)
	var geb := Gebiet.new(Karte.lade("village"))   # nur Träger von Karte und Held, nicht im Baum: braucht keine Kaufmodelle
	geb.held = held
	b = BodenLeben.new(); b.gebiet = geb; root.add_child(b)
	b.baue_kraehen()
	pruefe(not b.kraehen.is_empty(), "Krähen im Dorf")
	if b.kraehen.is_empty(): _ende(); return
	var kd: Dictionary = BodenLeben.daten()["c"].get("kraehe_klang", {})
	pruefe(not kd.is_empty(), "Werte in daten/bodenleben.json")
	if kd.is_empty(): _ende(); return
	for n in RUFE:
		var st: AudioStream = kl._strom("sfx/" + n)
		var hoechst := NAH_HOECHST_S if n.begins_with("crow_caw") else FERN_HOECHST_S
		pruefe(kl.liste.get("sfx", []).has(n) and st != null and st.get_length() > 0.3 and st.get_length() <= hoechst, "%s ist da (%.2f s)" % [n, st.get_length() if st else 0.0])
	kl.effekte_an = true   # Einstellung des Rechners zählt hier nicht (wird nicht gespeichert)
	b.set_process(false); kl.set_process(false)   # nur der Test bewegt Krähen und Uhr
	kl._held = held; kl._ort_k = 1.0
	held.global_position = b.kraehen[0]["heim"] + Vector3(0.6, 0.0, 0.0)
	var n: int = b.kraehen.size()
	# ohne Rufdateien: nur Flügel
	liste_mit(false)
	var r: Array = await scheuche()
	pruefe(b.kraehen.all(func(kr): return kr["zust"] == "fliegt"), "alle %d fliegen auf" % n)
	pruefe(von("bird_flap").size() == n and kl.gehoert.size() == n, "ohne Rufdateien je Krähe ein Flügelschlag, sonst nichts (%s)" % [kl.gehoert])
	pruefe(r[0] == 1, "der erste Flügelschlag gleich, die übrigen versetzt (%d sofort)" % r[0])
	pruefe(von("bird_flap").all(func(g): return g[1] > 0.0), "Flügel hörbar")
	kl.dateien.clear()
	# nie zweimal dieselbe Aufnahme, auch über mehrere Schwärme; Rufe spielen von selbst mit
	liste_mit(true)
	var letzte := {}
	var doppelt := 0
	var rufe := 0
	var gewaehlt := {}
	var schwaerme := 0
	while schwaerme < 6 or (schwaerme < 20 and _menge("crow_caw").size() < 3):   # Zufall: meist reichen 6
		schwaerme += 1
		b.zeit += 60.0
		await scheuche()
		if von("crow_caw").is_empty(): rufe -= 100
		rufe += von("crow_caw").size()
		for g in kl.gehoert: gewaehlt["%s_%d" % [g[0], g[3] + 1]] = true
	pruefe(rufe >= schwaerme, "mit Rufdateien krächzt jeder Schwarm (%d Rufe bei %d)" % [rufe, schwaerme])
	pruefe(not gewaehlt.has("crow_caw_0") and not gewaehlt.has("bird_flap_0"), "Aufnahme bestimmt, nicht gewürfelt (%s)" % [gewaehlt.keys()])
	for id in ["bird_flap", "crow_caw", "crow_far"]:
		var menge := {}
		for i in 60:
			var nr: int = kl.naechste_aufnahme(id)
			if letzte.get(id, -1) == nr: doppelt += 1
			letzte[id] = nr; menge[nr] = true
		pruefe(menge.size() == 3 and not menge.has(-1), "%s: alle drei Aufnahmen kommen dran" % id)
	pruefe(doppelt == 0, "nie zweimal dieselbe Aufnahme hintereinander (%d)" % doppelt)
	_dateien("crow_caw", "beim Auffliegen")
	# leiser mit Abstand
	kl.gehoert.clear()
	var wo: Vector3 = held.global_position
	kl.laut_bei("bird_flap", 1.0, wo + Vector3(2.0, 0, 0) * Karte.TS)
	kl.laut_bei("bird_flap", 1.0, wo + Vector3(4.0, 0, 0) * Karte.TS)
	pruefe(kl.gehoert[0][1] > kl.gehoert[1][1] and kl.gehoert[1][1] > 0.0, "leiser mit Abstand (%.2f, %.2f)" % [kl.gehoert[0][1], kl.gehoert[1][1]])
	# nachts sind sie weg; im Kampf und im Menü bleibt es still
	await scheuche(1.0)
	pruefe(kl.gehoert.is_empty(), "nachts kein Laut")
	kl.lage = "KAMPF"
	await scheuche()
	pruefe(kl.gehoert.is_empty(), "im Kampf kein Laut")
	kl.lage = "KARTE"
	# ferner Ruf
	var f: Dictionary = kd["fern"]
	var lang: float = float(f["pause_s"][1]) * 20.0
	kl.dateien.clear()
	pruefe(_fern(lang, 0.0) > 5, "ferner Ruf ab und zu (%d in %.0f s)" % [kl.ferne.size(), lang])
	pruefe(kl.ferne.size() <= lang / float(f["pause_s"][0]) + 1.0, "selten")
	pruefe(kl.ferne.all(func(g): return g[0] == "crow_far" and g[1] > 0.0 and g[3] >= 0 and absf(g[2]) > 0.0), "von einer Seite, bestimmte Aufnahme")
	_dateien("crow_far", "in der Ferne")
	var hinter := 0
	for i in range(1, kl.ferne.size()): if kl.ferne[i][3] == kl.ferne[i - 1][3]: hinter += 1
	pruefe(hinter == 0, "ferne Rufe nie zweimal gleich hintereinander")
	pruefe(_fern(lang, 1.0) == 0, "nachts kein ferner Ruf")
	kl.lage = "KAMPF"
	pruefe(_fern(lang, 0.0) == 0, "im Kampf kein ferner Ruf")
	kl.lage = "KARTE"
	var stand := Wetter.stand
	Wetter.stand = 1.0
	pruefe(_fern(lang, 0.0) == 0, "im starken Regen kein ferner Ruf")
	Wetter.stand = stand
	liste_mit(false)
	pruefe(_fern(lang, 0.0) == 0, "ohne Rufdateien kein ferner Ruf")
	liste_mit(true)
	var alle: Array = b.kraehen
	b.kraehen = []
	pruefe(_fern(lang, 0.0) == 0, "ohne Krähen kein ferner Ruf")
	b.kraehen = alle
	_ende()

func _menge(id: String) -> Dictionary:
	var m := {}
	for n in kl.dateien: if String(n).begins_with(id + "_"): m[n] = true
	return m

## alle drei Dateien von [id] kamen wirklich in einen Spieler, nie dieselbe zweimal hintereinander
func _dateien(id: String, wo: String) -> void:
	var d: Array = kl.dateien.filter(func(n): return String(n).begins_with(id + "_"))
	var doppelt := 0
	for i in d.size():
		if i > 0 and d[i] == d[i - 1]: doppelt += 1
	pruefe(_menge(id).size() == 3 and doppelt == 0, "%s: alle drei Dateien gespielt, nie zweimal gleich (%d Rufe, %d doppelt)" % [wo, d.size(), doppelt])

func _fern(dauer: float, nacht: float) -> int:
	kl.ferne.clear()
	var t := 0.0
	while t < dauer:
		b._ferner_ruf(0.5, nacht)
		t += 0.5
	return kl.ferne.size()

func _ende() -> void:
	b.set_process(false); b.gebiet.free()
	print("KRAEHENKLANG %s" % ("gut" if fehler == 0 else "%d Fehler" % fehler))
	quit(1 if fehler > 0 else 0)

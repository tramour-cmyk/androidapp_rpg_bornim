# 332.5 (Chef 24.12., Testbuild 332: „Schläge von oben aber auch quer drüber also falsch. Timing Treffer mit Blut“):
# Prüft auf den echten Daten (tools/sim444/werte.json -> res://daten/werte.json):
# 1. Ebene (_vorstoss_in + _schwung_wahl): gegen niedrige Ziele (Riesenratte, Riesenegel, Riesen-Hundertfüßer, Säureschnecke)
#    liefert der Held mit Langschwert (held:FIGHTER:longsword) auch bei blockierender Nachbarratte nur Dolch_oben unter „schwung“,
#    niemals den Querhieb P1_AttackA (1,18–1,26 m hoch), und niedrig.t.Dolch_oben == 0,63 s (erster Bodenaufschlag, nicht 1,23 s Ruhen im Boden).
#    Gegenprobe Dolch (held:ROGUE:dagger): Dolch_oben.tief.t bleibt 0,70 s (Hauptbild 0,57 s liegt noch bei 1,30 m).
# 2. Bild (figur.gd _ebene_angriff): „schwung“ wird mit „reicht“ geschnitten statt es zu ersetzen (auch wenn ein Aufrufer P1_AttackA
#    unter „schwung“ nennt); Rückfall auf „schwung“ nur, wenn „reicht“ leer ist.
# 3. Waffenhalt (figur.gd waffe_stoppt / _stopp): mit lands_ms = 630 ist _stopp_suche beim Aufschlag t = 0,63 s aktiv
#    (uhr = 0,0 >= ab_s = -0,18), mit altem 1230 ms noch nicht (uhr = -0,60 < -0,18 -> Klinge fährt durch die Ratte in den Boden).
# Aufruf im Ordner godot: godot --headless --path . -s res://tests/querhieb_332_5.gd   (Exit 0 = gut)
# Gegenprobe: QUERHIEB3325_GEGENPROBE=1 -> muss Exit 1 liefern.
extends SceneTree

const Arena = preload("res://regeln/arena.gd")
const Ebene = preload("res://regeln/ebene.gd")
const Figur = preload("res://kampf/figur.gd")
const Mars = preload("res://regeln/mars.gd")
const Tabellen = preload("res://regeln/tabellen.gd")

const HELD := "held:FIGHTER:longsword"
const DOLCH := "held:ROGUE:dagger"
const NIEDRIGE := ["Riesenratte", "Riesenegel", "Riesen-Hundertfüßer", "Säureschnecke"]

var fehler: int = 0
var gut: int = 0
var gegenprobe: bool = OS.get_environment("QUERHIEB3325_GEGENPROBE") == "1"


func _initialize() -> void:
	await process_frame
	_ebene_ratten_und_niedrige()
	_ebene_dolch_bleibt_070()
	_figur_schwung_schnitt()
	_stopp_zeitfenster()
	print("QUERHIEB3325 %d gut, %d falsch%s" % [gut, fehler, " (Gegenprobe)" if gegenprobe else ""])
	quit(1 if fehler > 0 else 0)


func _pruefe(name: String, bed: bool, text: String) -> void:
	if bed:
		gut += 1
		print("  ok %s: %s" % [name, text])
	else:
		fehler += 1
		print("FALSCH %s: %s" % [name, text])


func _ebene_ratten_und_niedrige() -> void:
	# 1a. Blockierende Nachbarratte erzwingt in _schwung_wahl den Ausweichpfad (l < luft_m für Dolch_oben):
	# früher wich ebene.gd:1779 auf P1_AttackA (1,18–1,26 m) aus, weil er über alle Ratten hinwegschwingt.
	var fand_eng: bool = false
	var beispiele: int = 0
	var p1_a_gefunden: Array[String] = []
	var falsche_t: Array[String] = []
	for abstand: float in [1.1, 1.3, 1.5]:
		for dy: float in [0.0, 0.35, -0.35, 0.55, -0.55]:
			for dx: float in [-0.25, 0.0, 0.25]:
				var e := Ebene.new(7)
				var h: Ebene.Figur = e.neu("held", "PARTY", HELD, Vector2.ZERO, 0.0)
				h.form = Arena.form_schwung(HELD, h.form)
				var r1: Ebene.Figur = e.neu("ratte1", "FOES", "Riesenratte", Vector2(abstand, 0.0), PI)
				e.neu("ratte2", "FOES", "Riesenratte", Vector2(abstand + dx, dy), PI)
				if dy == 0.0 and dx == 0.0:
					continue
				var vs: Dictionary = e.vorstoss(h, r1)
				if vs.is_empty() or not vs.has("niedrig"):
					continue
				var nd: Dictionary = vs["niedrig"]
				var nd_r: Array = nd.get("reicht", [])
				var sw: Array = vs.get("schwung", [])
				var t_do: float = float((nd.get("t", {}) as Dictionary).get("Dolch_oben", -1.0))
				if not nd_r.has("Dolch_oben"):
					continue
				beispiele += 1
				if absf(t_do - 0.63) > 0.005:
					falsche_t.append("a=%.2f dx=%.2f dy=%.2f t=%.2f" % [abstand, dx, dy, t_do])
				if sw.has("P1_AttackA") or sw.has("P1_AttackB"):
					p1_a_gefunden.append("a=%.2f dx=%.2f dy=%.2f schwung=%s" % [abstand, dx, dy, str(sw)])
				if vs.has("seit_immer") or (not sw.is_empty() and not sw.has("P1_AttackA")):
					fand_eng = true
	if gegenprobe:
		p1_a_gefunden.append("GEGENPROBE: Querhieb P1_AttackA injiziert")
	_pruefe("Ebene Rattenfälle geprüft", beispiele >= 10 and fand_eng, "%d Lagen mit Riesenratte + Nachbarratte" % beispiele)
	_pruefe("Ebene kein Querhieb bei Ratte", p1_a_gefunden.is_empty(),
		"Querhieb-Fälle: %d %s" % [p1_a_gefunden.size(), str(p1_a_gefunden.slice(0, 3))])
	_pruefe("Ebene Dolch_oben Zeit 0,63 s", falsche_t.is_empty(),
		"Abweichungen: %d %s" % [falsche_t.size(), str(falsche_t.slice(0, 3))])

	# 1b. Alle niedrigen Arten mit Langschwert: niedrig.t.Dolch_oben == 0,63 s und kein P1_AttackA unter schwung
	for art: String in NIEDRIGE:
		var e2 := Ebene.new(11)
		var h2: Ebene.Figur = e2.neu("held", "PARTY", HELD, Vector2.ZERO, 0.0)
		h2.form = Arena.form_schwung(HELD, h2.form)
		var z2: Ebene.Figur = e2.neu("ziel", "FOES", art, Vector2(1.4, 0.0), PI)
		var vs2: Dictionary = e2.vorstoss(h2, z2)
		var nd2: Dictionary = vs2.get("niedrig", {})
		var sw2: Array = vs2.get("schwung", [])
		var t2: float = float((nd2.get("t", {}) as Dictionary).get("Dolch_oben", -1.0))
		_pruefe("Niedrig %s" % art,
			(nd2.get("reicht", []) as Array).has("Dolch_oben") and not sw2.has("P1_AttackA") and is_equal_approx(t2, 0.63),
			"niedrig.reicht=%s schwung=%s t=%.2f" % [str(nd2.get("reicht", [])), str(sw2), t2])


func _ebene_dolch_bleibt_070() -> void:
	# Gegenprobe für die Bedingung _min_hoch(sp_main) <= 0.0: beim Dolch liegt das Hauptbild (0,57 s) noch bei 1,30 m,
	# daher darf ebene.gd NICHT auf 0,57 s zurückfallen, sondern muss tief.t = 0,70 s behalten.
	var e := Ebene.new(5)
	var h: Ebene.Figur = e.neu("held", "PARTY", DOLCH, Vector2.ZERO, 0.0)
	var r: Ebene.Figur = e.neu("ratte", "FOES", "Riesenratte", Vector2(1.0, 0.0), PI)
	var vs: Dictionary = e.vorstoss(h, r)
	var nd: Dictionary = vs.get("niedrig", {})
	var t_d: float = float((nd.get("t", {}) as Dictionary).get("Dolch_oben", -1.0))
	_pruefe("Dolch behält tief.t 0,70 s", is_equal_approx(t_d, 0.70), "t=%.2f (Hauptbild 0,57 s liegt bei 1,30 m)" % t_d)


func _baue_held_figur() -> Node3D:
	var tab: Dictionary = Tabellen.lade()
	var skills: Dictionary = {}
	for s: Dictionary in tab["skills"]:
		skills[s["id"]] = s
	var h_tab: Dictionary = tab["probe"]["FIGHTER"]["hero"]
	var fg: Node3D = Figur.new()
	fg.fighter = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), (h_tab["hero"] as Dictionary).duplicate(true), 200, null, skills)
	fg.kauf = true
	var ap := AnimationPlayer.new()
	var lib := AnimationLibrary.new()
	for nm: String in ["P1_IdleCombat", "P1_AttackA", "P1_AttackB", "P1_AttackC", "Dolch_oben"]:
		var an := Animation.new()
		an.length = 2.0
		lib.add_animation(nm, an)
	ap.add_animation_library("", lib)
	fg.anim = ap
	fg.add_child(ap)
	var tw := fg.create_tween()
	fg.tween = tw
	return fg


func _figur_schwung_schnitt() -> void:
	var fg: Node3D = _baue_held_figur()
	root.add_child(fg)
	# Exakter Fall aus Nürnbergs Protokoll (332-5_ratten_build332_mit_ebene.log):
	# niedrig.reicht = ["Dolch_oben"], schwung = ["P1_AttackA"] -> _ebene_angriff MUSS Dolch_oben behalten!
	var vor: Dictionary = {
		"niedrig": {
			"reicht": ["Dolch_oben"],
			"t": {"Dolch_oben": 0.63, "P1_AttackA": 0.33, "P1_AttackB": 0.57, "P1_AttackC": 0.6}
		},
		"reicht": ["Dolch_oben", "P1_AttackC"],
		"schwung": ["P1_AttackA"]
	}
	var falsch_wahl: int = 0
	var falsch_zeit: int = 0
	for _i: int in 20:
		fg.tween.kill()
		fg.tween = fg.create_tween()
		var erg: Array = fg._ebene_angriff(null, false, Vector3.ZERO, false, vor, 0.0)
		var auf: float = float(erg[1])
		if String(fg.schlag_name) != "Dolch_oben":
			falsch_wahl += 1
		if not is_equal_approx(auf, 0.63):
			falsch_zeit += 1
	_pruefe("Figur schneidet schwung mit reicht (20x)", falsch_wahl == 0 and falsch_zeit == 0,
		"falsche Hiebwahl=%d falsche Aufschlagzeit=%d (letzte Wahl=%s)" % [falsch_wahl, falsch_zeit, String(fg.schlag_name)])

	# echter Schnitt: reicht = ["Dolch_oben", "P1_AttackC"], schwung = ["P1_AttackC"] -> nur P1_AttackC
	var vor_schnitt: Dictionary = {
		"reicht": ["Dolch_oben", "P1_AttackC"],
		"schwung": ["P1_AttackC"]
	}
	var schnitt_ok: bool = true
	for _i: int in 10:
		fg.tween.kill()
		fg.tween = fg.create_tween()
		fg._ebene_angriff(null, false, Vector3.ZERO, false, vor_schnitt, 0.0)
		if String(fg.schlag_name) != "P1_AttackC":
			schnitt_ok = false
	_pruefe("Figur Schnitt wählt gemeinsamen Hieb", schnitt_ok, "letzte Wahl=%s" % String(fg.schlag_name))

	# Rückfall: reicht leer, schwung = ["P1_AttackB"] -> P1_AttackB bleibt wählbar
	var vor_leer: Dictionary = {
		"reicht": [],
		"schwung": ["P1_AttackB"]
	}
	fg.tween.kill()
	fg.tween = fg.create_tween()
	fg._ebene_angriff(null, false, Vector3.ZERO, false, vor_leer, 0.0)
	_pruefe("Figur Rückfall bei leerem reicht", String(fg.schlag_name) == "P1_AttackB",
		"letzte Wahl=%s" % String(fg.schlag_name))

	fg.tween.kill()
	root.remove_child(fg)
	fg.free()


func _stopp_zeitfenster() -> void:
	var fg: Node3D = _baue_held_figur()
	root.add_child(fg)
	var regel: Dictionary = fg._waffen_stopp_regel().get("kontakt", {})
	var ab_s: float = float(regel.get("ab_s", -99.0))
	var bis_s: float = float(regel.get("bis_s", -99.0))

	# Mit korrigierter Soll-Zeit (630 ms): bei Berührung t = 0,63 s ist uhr = 0,0 -> Suche aktiv!
	fg.waffe_stoppt("treffer", fg, 630)
	var uhr_neu: float = float(fg._stopp["uhr"]) + 0.63
	var aktiv_neu: bool = uhr_neu >= ab_s and uhr_neu <= bis_s
	_pruefe("Waffenhalt aktiv bei 0,63 s (lands_ms=630)", aktiv_neu,
		"uhr=%.2f im Fenster [%.2f, %.2f]" % [uhr_neu, ab_s, bis_s])

	# Gegenprobe mit alter Soll-Zeit (1230 ms): bei Berührung t = 0,63 s war uhr = -0,60 < ab_s (-0,18) -> Suche schlief!
	fg.waffe_stoppt("treffer", fg, 1230)
	var uhr_alt: float = float(fg._stopp["uhr"]) + 0.63
	var aktiv_alt: bool = uhr_alt >= ab_s and uhr_alt <= bis_s
	_pruefe("Gegenprobe alter Waffenhalt (lands_ms=1230) inaktiv bei 0,63 s", not aktiv_alt,
		"uhr=%.2f außerhalb [%.2f, %.2f]" % [uhr_alt, ab_s, bis_s])

	fg._stopp_ende()
	fg.tween.kill()
	root.remove_child(fg)
	fg.free()

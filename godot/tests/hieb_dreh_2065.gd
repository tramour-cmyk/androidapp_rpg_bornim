# 2065 (d) (Bello 25.12.): prüft Betrag UND Richtung von figur.gd _hieb_dreh() gegen die Daten
# (res://regeln/waffen_stopp.json hieb_korrektur und werte.json form_je_art „winkel“) sowie die Abzugsrichtung in dreh_2065.gd.
# Läuft ohne Kaufmodelle im Logiksatz: im Ordner godot mit --headless --path . -s res://tests/hieb_dreh_2065.gd
extends SceneTree

const Figur = preload("res://kampf/figur.gd")
const Mars = preload("res://regeln/mars.gd")
const Arena = preload("res://regeln/arena.gd")
const EPS := 0.0001

var fehler := 0
var geprueft := 0


func _pruefe(was: String, gut: bool, info := "") -> void:
	geprueft += 1
	if not gut:
		fehler += 1
		print("FEHLER HIEBDREH2065 %s%s" % [was, " (" + info + ")" if info != "" else ""])


func _mache_figur(monster: Variant, hieb_arr: Array, pranke_arr: Array = []) -> Figur:
	var f: Figur = Figur.new()
	if monster == null:
		f.fighter = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), {"cls": "FIGHTER", "sp": 0, "skills": []}, 20, null, {})
	else:
		f.fighter = Mars.monster_fighter("t", Vector2i(Mars.FRONT, 0), monster, 20)
	f.hieb = hieb_arr.duplicate()
	f.pranke = pranke_arr.duplicate()
	f.anim = AnimationPlayer.new()
	f.add_child(f.anim)
	return f


func _dreh_winkel(yb: float, delta: float) -> float:
	var v0 := Vector3(sin(yb), 0.0, cos(yb))
	var v1 := Vector3(sin(yb + delta), 0.0, cos(yb + delta))
	return v0.signed_angle_to(v1, Vector3.UP)


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	var tab := Tabellen.lade()
	var monsters := {}
	for m: Dictionary in tab.monsters:
		monsters[String(m.id)] = m

	# 1. Ausnahmen: Held, Vierbeiner, Fernzauberer, zu kurzes hieb -> 0.0
	var f_held := _mache_figur(null, [1.0, 0.5, 22.0])
	_pruefe("Held ohne Monster = 0", is_zero_approx(f_held._hieb_dreh()), str(f_held._hieb_dreh()))
	f_held.free()

	var f_wolf := _mache_figur(monsters["wolf"], [1.0, 0.5, 22.0])
	_pruefe("Vierbeiner wolf = 0", is_zero_approx(f_wolf._hieb_dreh()), str(f_wolf._hieb_dreh()))
	f_wolf.free()

	var f_kurz := _mache_figur(monsters["goblin"], [1.0, 0.5])
	_pruefe("hieb.size() < 3 = 0", is_zero_approx(f_kurz._hieb_dreh()), str(f_kurz._hieb_dreh()))
	f_kurz.free()

	var f_schamane := _mache_figur(monsters["goblin_shaman"], [1.0, 0.5, 19.0])
	_pruefe("Fernzauberer goblin_shaman = 0", f_schamane.fern_zauber() == "" or is_zero_approx(f_schamane._hieb_dreh()), "fern=%s dreh=%s" % [f_schamane.fern_zauber(), f_schamane._hieb_dreh()])
	f_schamane.free()

	# 2. Betrag UND Richtung (+ links, - rechts in Godot yaw) für Zweibeiner
	for grad: float in [25.0, -13.6, 0.0]:
		var f_gob := _mache_figur(monsters["goblin"], [1.0, 0.4, grad])
		var soll := deg_to_rad(grad)
		var ist := f_gob._hieb_dreh()
		_pruefe("goblin hieb[2]=%.1f Betrag+Vorzeichen" % grad, absf(ist - soll) <= EPS, "ist=%.5f soll=%.5f" % [ist, soll])
		var rot_d := _dreh_winkel(0.4, ist)
		_pruefe("goblin hieb[2]=%.1f Drehrichtung (+ links)" % grad, absf(rot_d - soll) <= EPS, "rot=%.5f soll=%.5f" % [rot_d, soll])
		# Abzug wie in dreh_2065.gd: yb + _hieb_dreh() minus _hieb_dreh() = yb; falsches Vorzeichen erzeugt 2*|grad|
		if absf(grad) > 1.0:
			var rest_ok := absf(wrapf((0.4 + ist) - ist - 0.4, -PI, PI))
			var rest_falsch := absf(wrapf((0.4 - ist) - ist - 0.4, -PI, PI))
			_pruefe("Abzug gegen falsches Vorzeichen %.1f°" % grad, rest_ok <= EPS and absf(rest_falsch - 2.0 * absf(soll)) <= EPS, "ok=%.5f falsch=%.5f" % [rest_ok, rest_falsch])
		f_gob.free()

	# 3. Echte Korrekturdaten aus res://regeln/waffen_stopp.json („hieb_korrektur“)
	var stopp: Dictionary = Figur._waffen_stopp_regel()
	var hk_alle: Dictionary = stopp.get("hieb_korrektur", {})
	_pruefe("waffen_stopp.json hieb_korrektur nicht leer", not hk_alle.is_empty())
	for art_key: String in hk_alle:
		var hk: Array = hk_alle[art_key]
		_pruefe("hieb_korrektur %s hat 3 Werte" % art_key, hk.size() >= 3, str(hk))
		var m_data: Variant = monsters.get(art_key, null)
		if m_data == null or hk.size() < 3:
			_pruefe("hieb_korrektur Art %s existiert" % art_key, m_data != null)
			continue
		var f_hk := _mache_figur(m_data, [float(hk[0]), float(hk[1]), float(hk[2])])
		var soll_hk := deg_to_rad(float(hk[2]))
		var ist_hk := f_hk._hieb_dreh()
		_pruefe("hieb_korrektur %s Betrag+Richtung (%.1f°)" % [art_key, float(hk[2])], absf(ist_hk - soll_hk) <= EPS and absf(_dreh_winkel(0.0, ist_hk) - soll_hk) <= EPS, "ist=%.5f soll=%.5f" % [ist_hk, soll_hk])
		f_hk.free()

	# 4. Prankenhieb (bugbear / Krogg): nur mit Ansage „paw“ UND vorhandener Animation „Prankenhieb“
	var lib := AnimationLibrary.new()
	lib.add_animation("Prankenhieb", Animation.new())
	var f_krogg := _mache_figur(monsters["bugbear"], [1.2, 0.5, 11.0], [1.0, 0.45, -18.5])
	f_krogg.angesagt = {"id": "paw"}
	_pruefe("Prankenhieb ohne Animation fällt auf hieb[2]=11.0° zurück", absf(f_krogg._hieb_dreh() - deg_to_rad(11.0)) <= EPS, str(rad_to_deg(f_krogg._hieb_dreh())))
	f_krogg.anim.add_animation_library("", lib)
	_pruefe("Prankenhieb mit Animation nutzt pranke[2]=-18.5° (Betrag+Richtung)", absf(f_krogg._hieb_dreh() - deg_to_rad(-18.5)) <= EPS, str(rad_to_deg(f_krogg._hieb_dreh())))
	f_krogg.angesagt = {"id": "morningstar"}
	_pruefe("Andere Ansage nutzt hieb[2]=11.0°", absf(f_krogg._hieb_dreh() - deg_to_rad(11.0)) <= EPS, str(rad_to_deg(f_krogg._hieb_dreh())))
	f_krogg.free()

	# 5. Alle Einträge mit „winkel“ in werte.json arena.form_je_art prüfen (Betrag+Richtung gegen Daten)
	var werte_pfad := "res://daten/werte.json"
	if FileAccess.file_exists(werte_pfad):
		var wj: Variant = JSON.parse_string(FileAccess.get_file_as_string(werte_pfad))
		var fja: Dictionary = ((wj as Dictionary).get("arena", {}) as Dictionary).get("form_je_art", {}) if wj is Dictionary else {}
		var winkel_anz := 0
		for key: String in fja:
			var angr: Dictionary = (fja[key] as Dictionary).get("angriffe", {})
			for atk: String in angr:
				var e: Dictionary = angr[atk]
				if not e.has("winkel"):
					continue
				winkel_anz += 1
				var soll_w := deg_to_rad(float(e["winkel"]))
				var rot_w := _dreh_winkel(0.0, soll_w)
				_pruefe("werte.json %s.%s winkel=%.1f° gültig (+ links)" % [key, atk, float(e["winkel"])], is_finite(soll_w) and absf(rot_w - soll_w) <= EPS)
		_pruefe("werte.json enthält mindestens einen winkel-Eintrag", winkel_anz > 0, str(winkel_anz))
	else:
		_pruefe("res://daten/werte.json vorhanden", false)

	print("HIEBDREH2065 %s (%d Prüfungen, %d Fehler)" % ["gut" if fehler == 0 else "FALSCH", geprueft, fehler])
	quit(1 if fehler > 0 else 0)

# 333 (Krogg am Baumstamm, Bello 26.12., 10:50):
# Wenn drehen() in ebene._zuwenden() wegen eines blockierenden Hindernisses/Stamms im Schwenk scheitert (dz < 0),
# setzt _absetzen_zum_drehen() 1–2 kleine Ausweichschritte weg vom Hindernis bzw. quer zur Zielachse ab,
# statt die Figur 30–37° schief stehen zu lassen. blicke_jetzt() bleibt Schnappschuss; im engen Raum greift Rollback (438).
# Angepasst an Krogg v3e-Kapsel (r=0.84, laenge=0.55) mit legalen Startkoordinaten außerhalb des Stammes; Prüfmaß/Toleranzen unverändert.
# Aufruf: godot --headless --path godot --fixed-fps 30 -s res://tests/krogg_stamm_333.gd   (Exit 0 = gut)
extends SceneTree

const Ebene = preload("res://regeln/ebene.gd")
const Arena = preload("res://regeln/arena.gd")

var fehler := 0
var gut := 0


func _initialize() -> void:
	_run()


func _pruefe(ok: bool, text: String) -> void:
	if ok:
		gut += 1
		print("gut: %s" % text)
	else:
		fehler += 1
		print("FEHLER KROGG_STAMM333: %s" % text)


func _sauber_figur(e: Ebene, f: Ebene.Figur) -> bool:
	var kf: Array = Ebene.kapsel(f)
	return e.frei_fuer(f, kf) and e.im_rand(kf)


func _make_wald_ebene(seed_val: int) -> Ebene:
	var e := Ebene.new(seed_val)
	e.ort_setzen("wald:lichtung")
	e.fall = "kampf"
	return e


func _pruefe_fall(name_: String, k_pos: Vector2, k_blick_deg: float, h_pos: Vector2) -> void:
	var e := _make_wald_ebene(7)
	var h := e.neu("hero", "PARTY", "held:FIGHTER:longsword", h_pos, (k_pos - h_pos).angle())
	var k := e.neu("krogg", "FOES", "Krogg", k_pos, deg_to_rad(k_blick_deg))
	e._letztes_ziel["krogg"] = "hero"
	var p0: Vector2 = k.p
	var b0: float = k.blick
	var start_diff: float = absf(rad_to_deg(angle_difference(b0, (h.p - p0).angle())))
	var start_frei: bool = _sauber_figur(e, k)
	var dz_vor: int = e.drehen(k, (h.p - k.p).angle(), false, h)
	var b_snap: Dictionary = e.blicke_jetzt(false)
	var snap_gesp: bool = "krogg" in e.blicke_gesperrt
	var snap_moved: float = k.p.distance_to(p0)
	_pruefe(dz_vor < 0, "%s: drehen am Platz ist durch Stamm blockiert (dz=%d, Start %s, %.1f° schief)" % [name_, dz_vor, "frei" if start_frei else "streifend", start_diff])
	_pruefe(snap_gesp and snap_moved < Ebene.GLEICH, "%s: blicke_jetzt() bleibt Schnappschuss (gesp=%s, moved=%.3f)" % [name_, snap_gesp, snap_moved])

	e._zuwenden()
	var moved: float = k.p.distance_to(p0)
	var end_diff: float = absf(rad_to_deg(angle_difference(k.blick, (h.p - k.p).angle())))
	var end_frei: bool = _sauber_figur(e, k)
	var abgesetzt: int = e.protokoll.filter(func(z: String) -> bool: return "figur=krogg " in z and "handlung=absetzen" in z).size()
	var max_weg: float = float(Arena.w()["schritt_m"]) * float(Arena.w()["absetzen_schritte"]) + Ebene.GLEICH
	var b_snap_deg: float = rad_to_deg(float(b_snap.get("krogg", b0)))
	print("CASE %s: moved=%.3f m abgesetzt=%d start_off=%.1f° end_off=%.1f° snap=%.1f° frei=%s" % [name_, moved, abgesetzt, start_diff, end_diff, b_snap_deg, end_frei])
	_pruefe(moved > Ebene.GLEICH and moved <= max_weg, "%s: Krogg setzt minimal ab (moved=%.3f m, Schritte=%d, max=%.2f m)" % [name_, moved, abgesetzt, max_weg])
	_pruefe(end_diff < 1.0, "%s: Krogg schaut sauber auf hero (Rest=%.2f°, vorher %.1f°)" % [name_, end_diff, start_diff])
	_pruefe(end_frei, "%s: Krogg bleibt frei von Stamm/Hero und im Rand" % name_)


func _pruefe_eng_rollback() -> void:
	# Komplett umstellter Raum: acht Hindernisse dicht um Kroggs Startkapsel (v3e: r=0.84, laenge=0.55) sperren jeden Ausweichschritt -> Rollback (438) auf (p0, b0)
	var e := Ebene.new(7)
	e.fall = "kampf"
	var h := e.neu("hero", "PARTY", "held:FIGHTER:longsword", Vector2(0.0, 3.0), -PI * 0.5)
	var k := e.neu("krogg", "FOES", "Krogg", Vector2(0.0, 0.0), 0.0)
	for hp: Vector2 in [
		Vector2(-1.34, 0.0),
		Vector2(1.34, 0.0),
		Vector2(0.0, -1.62),
		Vector2(0.0, 1.62),
		Vector2(-1.05, -1.28),
		Vector2(1.05, -1.28),
		Vector2(-1.05, 1.28),
		Vector2(1.05, 1.28),
	]:
		e.hindernisse.append({"p": hp, "r": 0.45, "weg": true, "schuss": true, "deckung": true, "hoehe": 4.0})
	e._letztes_ziel["krogg"] = "hero"
	var p0: Vector2 = k.p
	var b0: float = k.blick
	var start_frei: bool = _sauber_figur(e, k)
	var dz_vor: int = e.drehen(k, (h.p - k.p).angle(), false, h)
	var prot_vor: int = e.protokoll.size()
	e._zuwenden()
	var moved: float = k.p.distance_to(p0)
	var b_diff: float = absf(rad_to_deg(angle_difference(k.blick, b0)))
	var prot_neu: int = e.protokoll.size() - prot_vor
	var wege_leer: bool = (e.wege.get("krogg", []) as Array).is_empty()
	print("CASE rollback_eng: start_frei=%s dz_vor=%d moved=%.3f b_diff=%.2f° prot_neu=%d" % [start_frei, dz_vor, moved, b_diff, prot_neu])
	_pruefe(start_frei and dz_vor < 0, "rollback_eng: Start frei und Drehen blockiert")
	_pruefe(moved < Ebene.GLEICH and b_diff < 0.01 and prot_neu == 0 and wege_leer, "rollback_eng: sauberer Rollback auf (p0, b0) ohne Restschritte (438)")


func _run() -> void:
	# 1) +90° am Stamm (-4.83, -1.38, r=0.43): exakte Geometrie aus krogg_bild_check (36,6° schief, Start d_stamm=0,000 m)
	_pruefe_fall("plus90", Vector2(-3.390399, -1.799187), 53.4, Vector2(-3.390399, 0.050925))
	# 2) -120° am Stamm: legale Startlage fuer Krogg-v3e-Kapsel (r=0.84, laenge=0.55) ausserhalb des Stammes (wie e0cbeb71)
	_pruefe_fall("minus120", Vector2(-4.830, -2.700), -95.0, Vector2(-3.750, -4.350))
	# 3) Komplett enger Raum: Rollback (Regel 438)
	_pruefe_eng_rollback()
	print("KROGG_STAMM333 %d gut, %d Fehler" % [gut, fehler])
	quit(1 if fehler > 0 else 0)

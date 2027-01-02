extends SceneTree
# Bildteil- & Logikprüfung für Wurfmesser (ohne Kaufmodelle lauffähig, Exit 0 = gut):
# 1. godot/regeln/wurf_held.json lesbar und plausibel (tempo, los_s, zeige_wieder_s, ende_s, flug)
# 2. Zauber.FLYING enthält THROWING_KNIFE; Zauber.arrives("THROWING_KNIFE") == WurfmesserFx.flug_dauer_ms()
# 3. kampfort._fx_of liefert "THROWING_KNIFE" für Wurfwaffen (über w.has("wuerfe"), nicht Namen) und weiter "ARROW" für Bogen
# 4. figur.gd Wurfzähler: 3 Würfe je Bündel, Messer verschwindet beim Wurf, nach dem 3. Wurf ist die Hand leer;
#    Elstern-Auswahl für MAIN_HAND (unique == "throwing_knife_magpies"); Zweitwaffe getrennt gezählt
# 5. wurfmesser_fx.gd durchläuft flug -> steckt (Treffer/Fehlwurf/Deckung) bzw. flug -> abprall (Abwehr) sauber ohne Fehler

const Mars = preload("res://regeln/mars.gd")
const Zauber = preload("res://kampf/zauber.gd")
const WurfmesserFx = preload("res://kampf/wurfmesser_fx.gd")
const Figur = preload("res://kampf/figur.gd")
const Aufruf = preload("res://kampf/aufruf.gd")
const TrefferFx = preload("res://kampf/treffer_fx.gd")

var fehler := 0

func _initialize() -> void:
	_lauf.call_deferred()

func pruefe(ok: bool, was: String) -> void:
	if ok:
		print("gut: ", was)
	else:
		fehler += 1
		print("FEHLER ", was)

func _lauf() -> void:
	var cfg := WurfmesserFx.lade_regel()
	pruefe(not cfg.is_empty() and cfg.has("bewegungen") and cfg.has("flug"), "wurf_held.json geladen")
	var b0: Dictionary = (cfg.get("bewegungen", []) as Array)[0]
	pruefe(String(b0.get("name", "")) == "Wurf_ueberkopf", "Bewegung Wurf_ueberkopf in wurf_held.json")
	pruefe(float(b0.get("los_s", 0.0)) > 0.1 and float(b0.get("los_s", 0.0)) < float(b0.get("zeige_wieder_s", 0.0)) and float(b0.get("zeige_wieder_s", 0.0)) < float(b0.get("ende_s", 0.0)), "Zeitfolge los_s < zeige_wieder_s < ende_s")

	pruefe("THROWING_KNIFE" in Zauber.FLYING, "THROWING_KNIFE in Zauber.FLYING")
	var flug_cfg: Dictionary = cfg.get("flug", {}) as Dictionary
	pruefe(is_equal_approx(Zauber.duration("THROWING_KNIFE"), float(flug_cfg.get("dauer_ms", -1.0))), "Zauber.duration liest einzige Quelle wurf_held.json dauer_ms (%.1f ms)" % Zauber.duration("THROWING_KNIFE"))
	pruefe(is_equal_approx(Zauber.arrives("THROWING_KNIFE"), WurfmesserFx.flug_dauer_ms()), "Zauber.arrives entspricht wurf_held.json dauer_ms (%.1f ms)" % Zauber.arrives("THROWING_KNIFE"))
	for req_k: String in ["min_flug_s", "min_dist_m", "fehl_bogen_faktor", "treff_radius_m", "abwehr_flaeche_m", "spitze_y_elstern_m", "einschlag_ausricht_ab", "tangente_du", "fade_min_s", "fade_alpha_schwelle", "abprall_min_dauer_s", "abprall_vy_faktor", "abprall_schwerkraft", "abprall_boden_y", "abprall_boden_daempfung", "abprall_boden_reibung", "abprall_boden_liege_s", "abprall_fade_s", "abprall_max_luft_s", "abprall_fade_ab", "boden_steckt_tiefe_m", "rumpf_knochen", "rumpf_knochen_teile", "treff_knochen_je_art", "steckt_tiefe_je_art", "tot_min_steckt_s", "tot_fade_s", "spur_dauer_s", "spur_nachkling_s", "spur_breite_min_anteil", "spur_kopf_ab", "spur_kopf_breite_anteil", "spur_kopf_alpha_anteil", "spur_alpha_basis", "funken_dauer_min_faktor", "funken_dauer_max_faktor", "funken_groesse_m", "funken_roughness", "funken_normal_min", "funken_normal_max", "funken_normal_zurueck", "funken_normal_hoch", "funken_streu_xz", "funken_vy_min", "funken_vy_max", "funken_schwerkraft", "funken_alpha", "funken_skala_min", "matt_roughness_min", "fallback_groesse_m", "fallback_offset_y_m", "fallback_roughness", "fallback_farbe", "fallback_farbe_elstern"]:
		pruefe(flug_cfg.has(req_k), "wurf_held.json flug.%s vorhanden" % req_k)
	pruefe(is_equal_approx(float(flug_cfg.get("skala", 0.0)), 1.2), "wurf_held.json flug.skala exakt 1.2 (ist %.3f)" % float(flug_cfg.get("skala", 0.0)))
	pruefe(is_equal_approx(Figur.wurf_skala(), 1.2) and is_equal_approx(Figur.wurf_skala(), float(flug_cfg.get("skala", 0.0))), "Hand-Skala Figur.wurf_skala()==%.3f entspricht flug.skala==%.3f" % [Figur.wurf_skala(), float(flug_cfg.get("skala", 0.0))])
	pruefe(cfg.has("nachschwung") and (cfg["nachschwung"] as Dictionary).has("hebung_grad"), "wurf_held.json nachschwung-Daempfung vorhanden")
	pruefe(not WurfmesserFx.debug_log, "WurfmesserFx.debug_log standardmäßig aus")

	# _fx_of Check (Wurfwaffe vs Bogen)
	var ko_script := load("res://kampf/kampfort.gd") as GDScript
	var ko = ko_script.new()
	var e := {"spell": null, "roll": [1, 10, 0, 10, true], "cue": "HIT"}
	var sheet_wm := {"id": "throwing_knife", "ranged": true, "two": false, "wuerfe": 3}
	var f_wm := Mars.Fighter.new()
	f_wm.id = "h"
	f_wm.hero = {"main": sheet_wm}
	f_wm.second = null
	f_wm.drawn = false
	var f_bow := Mars.Fighter.new()
	f_bow.id = "b"
	f_bow.hero = {"main": {"id": "shortbow", "ranged": true, "two": true}}
	f_bow.second = null
	f_bow.drawn = false
	var f_foe := Mars.Fighter.new()
	f_foe.id = "g0"
	pruefe(ko._fx_of(e, f_wm, f_foe, true) == "THROWING_KNIFE", "_fx_of liefert THROWING_KNIFE für w.has('wuerfe')")
	pruefe(ko._fx_of(e, f_bow, f_foe, true) == "ARROW", "_fx_of liefert weiter ARROW für Bogen")
	var f_wm_2 := Mars.Fighter.new()
	f_wm_2.id = "h2"
	f_wm_2.hero = {"main": {"id": "shortbow", "ranged": true, "two": true}}
	f_wm_2.second = sheet_wm
	f_wm_2.drawn = true
	pruefe(ko._fx_of(e, f_wm_2, f_foe, true) == "THROWING_KNIFE", "_fx_of liefert THROWING_KNIFE für Zweitwaffe")
	ko.free()

	# figur.gd Wurfzähler + Elstern-Erkennung (ohne 3D-Kaufmodell)
	var fig := Figur.new()
	var f_h := Mars.Fighter.new()
	f_h.id = "hero"
	f_h.hero = {"main": sheet_wm, "kleid": {"MAIN_HAND": {"base": "throwing_knife", "unique": "throwing_knife_magpies"}}}
	f_h.second = {"id": "throwing_knife", "ranged": true, "two": false, "wuerfe": 3}
	f_h.drawn = false
	fig.fighter = f_h
	fig.gezogen = false
	pruefe(fig._ist_wurfwaffe_hand(), "figur._ist_wurfwaffe_hand() wahr für Haupthand")
	pruefe(fig._wuerfe_rest_bild() == 3, "Wurfzähler startet bei 3")
	var wm_id := fig.wurfmesser_modell_id()
	var magpie_da := FileAccess.file_exists("res://kampf/daten/throwing_knife_magpies.bin")
	pruefe(wm_id == ("throwing_knife_magpies" if magpie_da else "throwing_knife"), "Elstern-Erkennung MAIN_HAND -> %s (bin=%s)" % [wm_id, str(magpie_da)])
	fig._wurf_gespielt_je["haupt"] = 2
	pruefe(fig._wuerfe_rest_bild() == 1, "Nach 2 Würfen noch 1 Messer in der Haupthand")
	fig.gezogen = true
	pruefe(fig._wuerfe_rest_bild() == 3, "Zweitwaffe zählt getrennt (3 übrig)")
	pruefe(fig.wurfmesser_modell_id() == "throwing_knife", "Zweitwaffe zeigt Grundform throwing_knife (kein MAIN_HAND-Elstern-Leck)")
	fig.gezogen = false
	fig._wurf_gespielt_je["haupt"] = 3
	pruefe(fig._wuerfe_rest_bild() == 0, "Nach 3. Wurf ist Rest == 0")
	pruefe(fig._waffe_id() == "", "Nach 3. Wurf ist _waffe_id() leer (leere Hand)")
	# unique: false (bool, wie aufruf.gd:185 für nicht-einzigartige Stücke liefert) darf nie zu "false" werden
	f_h.hero = {"main": sheet_wm, "kleid": {"MAIN_HAND": {"base": "throwing_knife", "unique": false}}}
	fig._wurf_gespielt_je["haupt"] = 0
	pruefe(fig.wurfmesser_modell_id() == "throwing_knife", "unique: false (bool) -> Grundform throwing_knife (kein 'false')")
	fig.free()

	# WurfmesserFx Phasen (Treffer, Fehlwurf, Deckung, Abprall) & Vorwärts-Salto-Richtung
	for art: String in ["treffer", "fehl", "deckung", "abwehr"]:
		var fx := WurfmesserFx.new()
		root.add_child(fx)
		fx.starten(Vector3(0, 1.5, 0), Vector3(3, 1.1, 0), "throwing_knife", art, null, 1.0)
		pruefe(fx.get_phase() == "flug", "WurfmesserFx (%s) startet in 'flug'" % art)
		if art == "treffer":
			pruefe(fx._modell.basis.determinant() > 0.0, "Flug-Basis rechtshändig (det=%.2f > 0, keine invertierten Flächen)" % fx._modell.basis.determinant())
			fx._setze_flug_pose(0.25 / fx._umdrehungen, Vector3(0.5, 1.5, 0))
			var tip_dir := fx._modell.basis.y.normalized()
			pruefe(tip_dir.y < -0.5, "Vorwärts-Salto kippt Spitze bei Vierteldrehung nach unten (y=%.2f)" % tip_dir.y)
		fx._process(0.55)
		var erw := "abprall" if art == "abwehr" else "steckt"
		pruefe(fx.get_phase() == erw, "WurfmesserFx (%s) wechselt nach Flug in '%s' (ist '%s')" % [art, erw, fx.get_phase()])
		fx.queue_free()

	# Einhand-Skala in Hand (Standard & Elstern) == Flug == Ziel == 1.2 (auch mit FesteFaust-Modifikator)
	for wm_test_id: String in ["throwing_knife", "throwing_knife_magpies"]:
		var fig_sk := Figur.new()
		var f_sk := Mars.Fighter.new()
		f_sk.id = "hero_sk"
		var uniq_val: Variant = "throwing_knife_magpies" if wm_test_id == "throwing_knife_magpies" else false
		f_sk.hero = {"main": sheet_wm, "kleid": {"MAIN_HAND": {"base": "throwing_knife", "unique": uniq_val}}}
		f_sk.second = null
		f_sk.drawn = false
		fig_sk.fighter = f_sk
		var hand_sk: float = Figur.wurf_skala() if fig_sk._ist_wurfwaffe_hand() else 1.0
		pruefe(is_equal_approx(hand_sk, 1.2), "Hand-Skala (%s) == 1.2 (ist %.3f)" % [wm_test_id, hand_sk])
		var ff_script := load("res://kampf/feste_faust.gd") as GDScript
		var ff_dummy = ff_script.new()
		ff_dummy.waffe_skala = hand_sk
		pruefe(is_equal_approx(float(ff_dummy.waffe_skala), 1.2), "FesteFaust.waffe_skala (%s) == 1.2 (ist %.3f)" % [wm_test_id, float(ff_dummy.waffe_skala)])
		ff_dummy.free()
		fig_sk.free()

		var fx_sk := WurfmesserFx.new()
		root.add_child(fx_sk)
		fx_sk.starten(Vector3(0.0, 1.5, 0.0), Vector3(3.0, 1.0, 0.0), wm_test_id, "treffer", null, 1.0)
		var flug_s_x: float = fx_sk._modell.global_basis.x.length()
		var flug_s_y: float = fx_sk._modell.global_basis.y.length()
		var flug_s_z: float = fx_sk._modell.global_basis.z.length()
		pruefe(is_equal_approx(flug_s_x, 1.2) and is_equal_approx(flug_s_y, 1.2) and is_equal_approx(flug_s_z, 1.2), "Flug-Skala (%s) == 1.2 (%.3f, %.3f, %.3f)" % [wm_test_id, flug_s_x, flug_s_y, flug_s_z])
		fx_sk._process(0.55)
		var ziel_s_x: float = fx_sk._modell.global_basis.x.length()
		var ziel_s_y: float = fx_sk._modell.global_basis.y.length()
		var ziel_s_z: float = fx_sk._modell.global_basis.z.length()
		pruefe(fx_sk.get_phase() == "steckt" and is_equal_approx(ziel_s_x, 1.2) and is_equal_approx(ziel_s_y, 1.2) and is_equal_approx(ziel_s_z, 1.2), "Ziel-Skala (%s) == 1.2 (%.3f, %.3f, %.3f)" % [wm_test_id, ziel_s_x, ziel_s_y, ziel_s_z])
		fx_sk.queue_free()

	# Steckendes Messer folgt Rumpfknochen NUR im Ort (nicht in Knochen-Drehung!), dreht aber mit ganzer Figur!
	var ziel_fig_sk := Node3D.new()
	var ziel_mdl := Node3D.new()
	var ziel_skel := Skeleton3D.new()
	ziel_skel.add_bone("root")
	ziel_skel.add_bone("spine_03")
	ziel_skel.set_bone_parent(1, 0)
	ziel_skel.set_bone_rest(0, Transform3D.IDENTITY)
	ziel_skel.set_bone_rest(1, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.8, 0.0)))
	ziel_skel.set_bone_pose_position(1, Vector3(0.0, 0.8, 0.0))
	ziel_skel.force_update_all_bone_transforms()
	ziel_mdl.add_child(ziel_skel)
	ziel_fig_sk.add_child(ziel_mdl)
	root.add_child(ziel_fig_sk)
	ziel_fig_sk.global_position = Vector3(3.0, 0.0, 0.0)
	ziel_fig_sk.rotation.y = 0.0
	var fx_bone := WurfmesserFx.new()
	root.add_child(fx_bone)
	fx_bone.starten(Vector3(0.0, 1.5, 0.0), Vector3(2.8, 0.8, 0.0), "throwing_knife", "treffer", ziel_fig_sk, 1.0)
	fx_bone._process(0.55)
	pruefe(fx_bone.get_phase() == "steckt" and fx_bone._ziel_bone_idx == 1, "Knochen-Test: bindet an spine_03 (idx=%d)" % fx_bone._ziel_bone_idx)
	var b_pos0: Vector3 = fx_bone.global_position
	var b_tip0: Vector3 = fx_bone._modell.global_basis.y.normalized()
	var delta_bone := Vector3(0.05, 0.01, 0.02)
	var bone_rot_y := deg_to_rad(70.0)
	ziel_skel.set_bone_pose_position(1, Vector3(0.0, 0.8, 0.0) + delta_bone)
	ziel_skel.set_bone_pose_rotation(1, Quaternion(Vector3.UP, bone_rot_y))
	ziel_skel.force_update_all_bone_transforms()
	fx_bone._process(0.05)
	var pos_abw_bone: float = fx_bone.global_position.distance_to(b_pos0 + delta_bone)
	var tip_abw_bone: float = fx_bone._modell.global_basis.y.normalized().distance_to(b_tip0)
	pruefe(pos_abw_bone < 0.005, "Knochen-Test (nur Ort): Position folgt spine_03-Delta (Abw=%.4f m)" % pos_abw_bone)
	pruefe(tip_abw_bone < 0.005, "Knochen-Test (keine Drehung): Richtung ignoriert 70-Grad-spine_03-Dreh (Abw=%.4f)" % tip_abw_bone)
	var rel_fig0: Vector3 = fx_bone.global_position - ziel_fig_sk.global_position
	var dreh_fig := PI * 0.5
	ziel_fig_sk.global_position = Vector3(5.0, 0.2, -1.5)
	ziel_fig_sk.rotation.y = dreh_fig
	ziel_skel.force_update_all_bone_transforms()
	fx_bone._process(0.05)
	var soll_fig_pos: Vector3 = ziel_fig_sk.global_position + Basis(Vector3.UP, dreh_fig) * rel_fig0
	var soll_fig_tip: Vector3 = (Basis(Vector3.UP, dreh_fig) * b_tip0).normalized()
	pruefe(fx_bone.global_position.distance_to(soll_fig_pos) < 0.005, "Knochen+Figur-Test: Position dreht mit ganzer Figur (Abw=%.4f m)" % fx_bone.global_position.distance_to(soll_fig_pos))
	pruefe(fx_bone._modell.global_basis.y.normalized().distance_to(soll_fig_tip) < 0.005, "Knochen+Figur-Test: Richtung dreht mit ganzer Figur (Abw=%.4f)" % fx_bone._modell.global_basis.y.normalized().distance_to(soll_fig_tip))
	fx_bone.queue_free()
	ziel_fig_sk.queue_free()

	# Steckendes Messer folgt Position UND Drehung des Ziels (Fallback ohne Skeleton3D)
	var ziel_dummy := Node3D.new()
	root.add_child(ziel_dummy)
	ziel_dummy.global_position = Vector3(3.0, 0.0, 0.0)
	ziel_dummy.rotation.y = 0.0
	var fx_rot := WurfmesserFx.new()
	root.add_child(fx_rot)
	fx_rot.starten(Vector3(0.0, 1.5, 0.0), Vector3(3.0, 1.1, 0.0), "throwing_knife", "treffer", ziel_dummy, 1.0)
	fx_rot._process(0.55)
	pruefe(fx_rot.get_phase() == "steckt", "Ziel-Dreh-Test: steckt nach Einschlag")
	var rel0: Vector3 = fx_rot.global_position - ziel_dummy.global_position
	var tip0: Vector3 = fx_rot._modell.global_basis.y.normalized()
	var dreh := PI * 0.5
	ziel_dummy.global_position = Vector3(5.0, 0.2, -1.5)
	ziel_dummy.rotation.y = dreh
	fx_rot._process(0.05)
	var soll_pos: Vector3 = ziel_dummy.global_position + Basis(Vector3.UP, dreh) * rel0
	var soll_tip: Vector3 = (Basis(Vector3.UP, dreh) * tip0).normalized()
	pruefe(fx_rot.get_phase() == "steckt", "Ziel-Dreh-Test: bleibt stecken (kein falsches dead_at=null)")
	pruefe(fx_rot.global_position.distance_to(soll_pos) < 0.005, "Ziel-Dreh-Test: Position dreht mit (Abw=%.4f m)" % fx_rot.global_position.distance_to(soll_pos))
	pruefe(fx_rot._modell.global_basis.y.normalized().distance_to(soll_tip) < 0.005, "Ziel-Dreh-Test: Messerrichtung dreht mit (Abw=%.4f)" % fx_rot._modell.global_basis.y.normalized().distance_to(soll_tip))
	fx_rot.queue_free()
	ziel_dummy.queue_free()

	# Einschlag-Geometrie (v4): Spitze durchdringt im Flug weder Körper noch Schild, kein Rückwärtssprung!
	for art_p: String in ["treffer", "abwehr"]:
		var fx_p := WurfmesserFx.new()
		root.add_child(fx_p)
		var st_p := Vector3(0.0, 1.5, 0.0)
		var tg_p := Vector3(2.5, 0.9, 0.0)
		fx_p.starten(st_p, tg_p, "throwing_knife", art_p, null, 1.0)
		var dir_x := (tg_p - st_p)
		dir_x.y = 0.0
		dir_x = dir_x.normalized()
		var max_ueber := -INF
		for u_chk: float in [0.80, 0.88, 0.94, 0.98, 0.999]:
			var gp := fx_p._bahn_punkt(u_chk)
			fx_p.global_position = gp
			fx_p._setze_flug_pose(u_chk, gp)
			var ueber := (fx_p.get_tip_world() - tg_p).dot(dir_x)
			max_ueber = maxf(max_ueber, ueber)
		pruefe(max_ueber <= 0.002, "Flug-Spitze (%s) bleibt vor Zieloberflaeche (max_ueber=%.4f m)" % [art_p, max_ueber])
		var vor_grip := fx_p.global_position
		var vor_tip_y := fx_p._modell.global_basis.y.normalized()
		fx_p._aufprall()
		var sprung_vor := (fx_p.global_position - vor_grip).dot(dir_x)
		var angle_diff := vor_tip_y.distance_to(fx_p._modell.global_basis.y.normalized())
		if art_p == "abwehr":
			pruefe(absf(sprung_vor) < 0.003, "Abprall-Einschlag: 0 m Sprung am Schild (dx=%.4f m)" % sprung_vor)
			fx_p._process(1.0 / 30.0)
			var nach1 := (fx_p.get_tip_world() - tg_p).dot(dir_x)
			pruefe(nach1 <= 0.002, "Abprall t+1 bleibt vor Schildflaeche (ueber=%.4f m)" % nach1)
		else:
			pruefe(sprung_vor >= -0.002 and sprung_vor <= float(flug_cfg["steckt_tiefe_m"]) + 0.005, "Treffer-Einschlag: kein Rueckwaertssprung (dx=%.4f m)" % sprung_vor)
			var steck_ueber := (fx_p.get_tip_world() - tg_p).dot(dir_x)
			pruefe(steck_ueber <= float(flug_cfg["steckt_tiefe_m"]) + 0.005, "Treffer-Spitze ragt nicht hinten raus (ueber=%.4f m)" % steck_ueber)
		pruefe(angle_diff < 0.03, "Einschlag-Ausrichtung (%s) ohne Winkelsprung (diff=%.4f)" % [art_p, angle_diff])
		fx_p.queue_free()

	# berechne_ziel nutzt Vorderseite (Schild-Abwehr & Fallback)
	var raum := Node3D.new()
	var sch_dummy := Node3D.new()
	raum.add_child(sch_dummy)
	root.add_child(raum)
	sch_dummy.position = Vector3(2.5, 0.7, 0.0)
	var zp_abw := WurfmesserFx.berechne_ziel(raum, Vector3(0.0, 1.5, 0.0), null, "abwehr", Vector3.INF, sch_dummy)
	pruefe(zp_abw.distance_to(sch_dummy.position) <= float(flug_cfg["abwehr_flaeche_m"]) + 0.002 and zp_abw.x <= sch_dummy.position.x + 0.001, "berechne_ziel(abwehr) liegt auf Schild-Vorderseite (x=%.3f <= %.3f)" % [zp_abw.x, sch_dummy.position.x])
	raum.queue_free()
	await process_frame

	# Taschenbild vorhanden
	pruefe(FileAccess.file_exists("res://daten/stueck-throwing_knife-COMMON.bild"), "Taschenbild stueck-throwing_knife-COMMON.bild vorhanden")

	# v6 A1: Abwehr fuehrt Schildort live waehrend des Flugs nach (trifft hochgehobenen Schild, nicht Ort beim Loslassen!)
	var raum_a1 := Node3D.new()
	var sch_a1 := Node3D.new()
	raum_a1.add_child(sch_a1)
	root.add_child(raum_a1)
	sch_a1.position = Vector3(2.5, 0.65, 0.0)
	var fx_a1 := WurfmesserFx.new()
	raum_a1.add_child(fx_a1)
	fx_a1.starten(Vector3(0.0, 1.5, 0.0), sch_a1.position, "throwing_knife", "abwehr", null, 1.0, sch_a1)
	fx_a1._process(0.10)
	var ziel_hoch := Vector3(2.45, 1.08, 0.28)
	sch_a1.position = ziel_hoch
	fx_a1._process(0.35)
	var tip_a1_abw: float = fx_a1._ziel.distance_to(WurfmesserFx.berechne_ziel(raum_a1, Vector3(0.0, 1.5, 0.0), null, "abwehr", Vector3.INF, sch_a1))
	pruefe(fx_a1.get_phase() == "abprall" and tip_a1_abw < 0.005, "v6 A1: Abwehr folgt hochgehobenem Schild live beim Aufprall (Abw=%.4f m)" % tip_a1_abw)
	# v6 B: Abprall bleibt in der Luft voll sichtbar (alpha == 1.0) und verblasst erst NACH Bodenkontakt + abprall_boden_liege_s
	var luft_alpha := 1.0
	var sah_luft := false
	for step_i: int in 60:
		fx_a1._process(1.0 / 30.0)
		if not fx_a1._abprall_auf_boden and fx_a1.global_position.y > float(flug_cfg["abprall_boden_y"]) + 0.02:
			sah_luft = true
			if not fx_a1._basis_mats.is_empty():
				luft_alpha = minf(luft_alpha, fx_a1._basis_mats[0].albedo_color.a)
		else:
			break
	pruefe(sah_luft and is_equal_approx(luft_alpha, 1.0), "v6 B: Abprall bleibt in der Luft 100%% deckend (min_alpha=%.3f)" % luft_alpha)
	var boden_alpha_start := fx_a1._basis_mats[0].albedo_color.a if not fx_a1._basis_mats.is_empty() else -1.0
	pruefe(fx_a1._abprall_auf_boden and is_equal_approx(boden_alpha_start, 1.0), "v6 B: Abprall liegt mit alpha=1.0 am Boden auf (y=%.3f)" % fx_a1.global_position.y)
	fx_a1._process(float(flug_cfg["abprall_boden_liege_s"]) + float(flug_cfg["abprall_fade_s"]) * 0.5)
	var boden_alpha_fade := fx_a1._basis_mats[0].albedo_color.a if not fx_a1._basis_mats.is_empty() else -1.0
	pruefe(boden_alpha_fade < 0.75 and boden_alpha_fade > 0.1, "v6 B: Abprall verblasst erst nach Liegezeit am Boden (alpha=%.3f)" % boden_alpha_fade)
	fx_a1.queue_free()
	raum_a1.queue_free()

	# v6 A2: Bei Tod des Ziels folgt das steckende Messer dem fallenden & drehenden Rumpfknochen (kein Schweben!)
	var tod_fig := Figur.new()
	var tod_mdl := Node3D.new()
	var tod_sk := Skeleton3D.new()
	tod_sk.add_bone("root")
	tod_sk.add_bone("spine_03")
	tod_sk.set_bone_parent(1, 0)
	tod_sk.set_bone_rest(0, Transform3D.IDENTITY)
	tod_sk.set_bone_rest(1, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.8, 0.0)))
	tod_sk.set_bone_pose_position(1, Vector3(0.0, 0.8, 0.0))
	tod_sk.force_update_all_bone_transforms()
	tod_mdl.add_child(tod_sk)
	tod_fig.model = tod_mdl
	tod_fig.add_child(tod_mdl)
	root.add_child(tod_fig)
	tod_fig.set_process(false)
	tod_fig.global_position = Vector3(3.0, 0.0, 0.0)
	var fx_tod := WurfmesserFx.new()
	root.add_child(fx_tod)
	fx_tod.starten(Vector3(0.0, 1.5, 0.0), Vector3(2.8, 0.8, 0.0), "throwing_knife", "treffer", tod_fig, 1.0)
	fx_tod._process(0.55)
	tod_fig.down = true
	tod_fig.dead_at = 100
	var xf_vor_fall: Transform3D = tod_sk.global_transform * tod_sk.get_bone_global_pose(1)
	var rel_pos_vor: Vector3 = xf_vor_fall.basis.orthonormalized().inverse() * (fx_tod.global_position - xf_vor_fall.origin)
	var rel_tip_vor: Vector3 = xf_vor_fall.basis.orthonormalized().inverse() * fx_tod._modell.global_basis.y.normalized()
	fx_tod._process(0.05) # Tod erkannt, Bindung gespeichert
	tod_sk.set_bone_pose_position(1, Vector3(0.45, 0.18, -0.10))
	tod_sk.set_bone_pose_rotation(1, Quaternion(Vector3.FORWARD, deg_to_rad(82.0)))
	tod_sk.force_update_all_bone_transforms()
	fx_tod._process(0.15)
	var xf_nach_fall: Transform3D = tod_sk.global_transform * tod_sk.get_bone_global_pose(1)
	var soll_tod_pos: Vector3 = xf_nach_fall.origin + xf_nach_fall.basis.orthonormalized() * rel_pos_vor
	var soll_tod_tip: Vector3 = (xf_nach_fall.basis.orthonormalized() * rel_tip_vor).normalized()
	var tod_pos_abw: float = fx_tod.global_position.distance_to(soll_tod_pos)
	var tod_tip_abw: float = fx_tod._modell.global_basis.y.normalized().distance_to(soll_tod_tip)
	var tod_alpha: float = fx_tod._basis_mats[0].albedo_color.a if not fx_tod._basis_mats.is_empty() else -1.0
	pruefe(tod_pos_abw < 0.005 and tod_tip_abw < 0.005, "v6 A2: Tod-Messer folgt fallendem Koerper in Ort+Drehung (pos=%.4f tip=%.4f)" % [tod_pos_abw, tod_tip_abw])
	pruefe(is_equal_approx(tod_alpha, 1.0), "v6 A2: Tod-Messer bleibt waehrend des Sturzes deckend (alpha=%.3f)" % tod_alpha)
	fx_tod.queue_free()
	tod_fig.queue_free()

	# v6 A3: Knochennamen aller K1-Tier-/Gegner-Rigs aus wurf_held.json + duenne steckt_tiefe_je_art
	var k1_rigs := {
		"giant_bat": ["root", "becken", "ruecken", "brust", "hals", "kopf"],
		"wolf": ["root", "becken", "ruecken", "brust", "hals", "kopf"],
		"giant_rat": ["ROOT_", "GIANT_RAT_ Pelvis", "GIANT_RAT_ Spine", "GIANT_RAT_ Spine1"],
		"kaufwolf": ["Wolf_MAINSHJnt", "Wolf_ROOTSHJnt", "Wolf_Spine_01SHJnt", "Wolf_Spine_02SHJnt", "Wolf_Spine_03SHJnt"],
		"giant_spider": ["DARKNESS_SPIDER_ROOT", "Abdomen_0", "Abdomen_1", "cephalothorax"],
		"kauf_keiler": ["WildBoar_MAINSHJnt", "WildBoar_Spine_01SHJnt", "WildBoar_Spine_03SHJnt"],
		"kauf_egel": ["Bone001", "Bone003", "Bone004", "Bone006"],
		"kauf_schnecke": ["root", "GiantSlug_BodyFront1", "GiantSlug_BodyFront2", "GiantSlug_BodyFront3"],
		"kauf_hundertfuesser": ["CATHub1", "CATHub1Spine", "CATHub4Spine"],
		"ghoul": ["ROOT_", "BARGHEST_ Pelvis", "BARGHEST_ Spine", "BARGHEST_ Spine2"],
		"skeleton": ["root", "SkeletonKnight_ Pelvis", "SkeletonKnight_ Spine", "SkeletonKnight_ Spine2"],
		"goblin": ["root", "pelvis", "spine_01", "spine_02", "spine_03"],
	}
	for rig_nm: String in k1_rigs.keys():
		var tf_rig := Node3D.new()
		var mdl_rig := Node3D.new()
		var sk_rig := Skeleton3D.new()
		var blist: Array = k1_rigs[rig_nm] as Array
		for bi: int in blist.size():
			sk_rig.add_bone(String(blist[bi]))
		mdl_rig.add_child(sk_rig)
		tf_rig.add_child(mdl_rig)
		var fx_r := WurfmesserFx.new()
		fx_r._finde_rumpf_knochen(tf_rig)
		var gefunden := fx_r._ziel_sk.get_bone_name(fx_r._ziel_bone_idx) if (fx_r._ziel_sk != null and fx_r._ziel_bone_idx >= 0) else ""
		pruefe(gefunden != "", "v6 A3: Rumpfknochen gefunden fuer %s -> '%s'" % [rig_nm, gefunden])
		fx_r.free()
		tf_rig.free()
	var je_art: Dictionary = flug_cfg.get("steckt_tiefe_je_art", {}) as Dictionary
	pruefe(float(je_art.get("giant_bat", 9.0)) <= 0.06 and float(je_art.get("giant_rat", 9.0)) <= 0.09 and float(je_art.get("wolf", 9.0)) <= 0.10 and float(je_art.get("kaufwolf", 9.0)) <= 0.10, "v6 A3: duenne Tiere haben begrenzte Eindringtiefe (bat=%.3f rat=%.3f wolf=%.3f kaufwolf=%.3f)" % [float(je_art.get("giant_bat", -1.0)), float(je_art.get("giant_rat", -1.0)), float(je_art.get("wolf", -1.0)), float(je_art.get("kaufwolf", -1.0))])

	# v7 1: Spurband 100% matt, kein EMISSION, kein unshaded, keine Doppelmultiplikation albedo*vertex_color, Nachklingzeit
	var fx_sp := WurfmesserFx.new()
	root.add_child(fx_sp)
	fx_sp.starten(Vector3(0.0, 1.5, 0.0), Vector3(3.0, 1.0, 0.0), "throwing_knife", "treffer", null, 1.0)
	var smat: StandardMaterial3D = fx_sp._spur_mat
	pruefe(smat != null and smat.albedo_color.is_equal_approx(Color(1.0, 1.0, 1.0, 1.0)), "v7 Spur: albedo_color=WHITE (0 Doppelmultiplikation mit vertex_color)")
	pruefe(smat != null and not smat.emission_enabled and smat.shading_mode == BaseMaterial3D.SHADING_MODE_PER_VERTEX, "v7 Spur: 0 EMISSION, SHADING_MODE_PER_VERTEX (kein unshaded-Glanz)")
	pruefe(smat != null and smat.roughness >= 0.99 and smat.metallic == 0.0 and smat.metallic_specular == 0.0, "v7 Spur: 100%% matt (roughness=%.2f metallic=%.2f spec=%.2f)" % [smat.roughness if smat else -1.0, smat.metallic if smat else -1.0, smat.metallic_specular if smat else -1.0])
	for st_i: int in 10:
		fx_sp._process(0.03)
	pruefe(fx_sp._spur_im.get_surface_count() > 0, "v7 Spur: waehrend Flug sichtbar (surfaces=%d)" % fx_sp._spur_im.get_surface_count())
	fx_sp._process(0.20)
	pruefe(fx_sp.get_phase() == "steckt" and fx_sp._spur_im.get_surface_count() > 0 and fx_sp._spur_nachkling >= 0.0, "v7 Spur: klingt nach Einschlag sichtbar aus (surfaces=%d nk=%.3f)" % [fx_sp._spur_im.get_surface_count(), fx_sp._spur_nachkling])
	fx_sp._process(float(flug_cfg.get("spur_nachkling_s", 0.14)) + 0.05)
	pruefe(fx_sp._spur_im.get_surface_count() == 0, "v7 Spur: nach spur_nachkling_s sauber geleert")
	fx_sp.queue_free()

	# v7 2: kampfort.gd schliesst THROWING_KNIFE bei blockt() und _pariert_art() von Parade-Blitz aus (Quellcode-Pruefung, andere Waffen unberuehrt)
	var ko_src := FileAccess.get_file_as_string("res://kampf/kampfort.gd")
	var idx_sz2 := ko_src.find("func _fx_szene2(")
	var idx_sz2_end := ko_src.find("func fx_waffengruppe(", maxi(0, idx_sz2))
	var sz2_txt := ko_src.substr(idx_sz2, idx_sz2_end - idx_sz2) if (idx_sz2 >= 0 and idx_sz2_end > idx_sz2) else ""
	var n_tk_guard := sz2_txt.count("if fx != \"THROWING_KNIFE\":")
	pruefe(n_tk_guard >= 2, "v7 Parade: _fx_szene2 hat %d THROWING_KNIFE-Schutzzweige (blockt + _pariert_art)" % n_tk_guard)

	# v8 1: 'becken' ist aus Figur.RUMPF_TEILE entfernt; 'brust', 'ruecken', 'bone00' bleiben
	pruefe(not ("becken" in Figur.RUMPF_TEILE), "v8 RUMPF_TEILE: 'becken' entfernt")
	for behalte: String in ["brust", "ruecken", "bone00"]:
		pruefe(behalte in Figur.RUMPF_TEILE, "v8 RUMPF_TEILE: '%s' bleibt erhalten" % behalte)

	# v8 1b: Fledermaus-Synthetiktest: tiefer Schuss < 0,8 m darf nicht auf root->becken-Kapsel nahe Boden einschlagen
	var bat_fig := Figur.new()
	var bat_f := Mars.Fighter.new()
	bat_f.id = "bat_t"
	bat_f.monster = {"id": "giant_bat", "koerper": "giant_bat"}
	bat_fig.fighter = bat_f
	var bat_mdl := Node3D.new()
	var bat_sk := Skeleton3D.new()
	bat_sk.add_bone("root")
	bat_sk.add_bone("becken")
	bat_sk.add_bone("ruecken")
	bat_sk.add_bone("brust")
	bat_sk.add_bone("hals")
	bat_sk.set_bone_parent(1, 0)
	bat_sk.set_bone_parent(2, 1)
	bat_sk.set_bone_parent(3, 2)
	bat_sk.set_bone_parent(4, 3)
	bat_sk.set_bone_rest(0, Transform3D.IDENTITY)
	bat_sk.set_bone_rest(1, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.85, 0.0)))
	bat_sk.set_bone_rest(2, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.15, 0.0)))
	bat_sk.set_bone_rest(3, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.15, 0.0)))
	bat_sk.set_bone_rest(4, Transform3D(Basis.IDENTITY, Vector3(0.0, 0.15, 0.0)))
	for bi_t: int in 5:
		bat_sk.set_bone_pose_position(bi_t, bat_sk.get_bone_rest(bi_t).origin)
	bat_sk.force_update_all_bone_transforms()
	bat_mdl.add_child(bat_sk)
	bat_fig.model = bat_mdl
	bat_fig.add_child(bat_mdl)
	root.add_child(bat_fig)
	bat_fig.set_process(false)
	var tp_unten := bat_fig.treffpunkt_fern(Vector3(0.0, 0.3, 2.0))
	pruefe(tp_unten != Vector3.INF and tp_unten.y >= 0.80, "v8 Fledermaus tiefer Schuss (y=0.3): Einschlag liegt am Rumpf (y=%.3f >= 0.80 m)" % tp_unten.y)
	bat_fig.queue_free()

	# v8 2: das Blut sitzt am Einstich bei Wurfmesser, Pfeil und Bolzen und bei keinem anderen Angriff (Chef 02.01., 10:31: „Spitze steckt im
	# Körper, Blut genau dort“, auch für Pfeil und Bolzen; bis dahin nur beim Wurfmesser). Gemessen im Kampf, _blut_im_kampf; dazu am
	# Quelltext: nur der Pfeil (kampf_ui.gd) und das treffende Wurfmesser tragen einen Einstich ein
	if OS.get_environment("KERNTEST") != "1":     # Kerntest ohne gebaute Kaufmodelle (tools/godot/logik.py)
		await _blut_im_kampf("Wurfmesser", "throwing_knife", "", "THROWING_KNIFE", 11)
		await _blut_im_kampf("Pfeil", "shortbow", "", "ARROW", 2)
		await _blut_im_kampf("Bolzen", "light_crossbow", "", "ARROW", 11)
		await _blut_im_kampf("Langschwert", "", "", "", 3)
		await _blut_im_kampf("Funkenpfeil", "", "Z_FUNKEN", "FIRE_BOLT", 7)
	pruefe(ko_src.count("wm_einstich[0] = ") == 1 and ko_src.count("einstich[0] = ") == 2, "v8 Blut: kampfort.gd trägt den Einstich nur beim Wurfmesser ein (sonst versetzt ihn nur einstich_nach)")
	pruefe(ko_src.count("einstich_nach(") == 1, "v8 Blut: nur der Pfeil ruft einstich_nach")
	pruefe(ko_src.contains("if art == \"treffer\" and not wm_einstich.is_empty():\n\t\t\twm_einstich[0] = ziel_p"), "v8 Blut: _start_wurfmesser_fx speichert realen berechne_ziel-Punkt bei treffer")

	# v8 3: wurfmesser_fx.gd nutzt spur_kopf_ab aus wurf_held.json (keine harte 0.75 im Code)
	var fx_src := FileAccess.get_file_as_string("res://kampf/wurfmesser_fx.gd")
	pruefe(not fx_src.contains("smoothstep(0.75") and fx_src.contains("_f(\"spur_kopf_ab\")"), "v8 Formwert: wurfmesser_fx.gd liest spur_kopf_ab aus wurf_held.json")
	await process_frame

	print("WURFMESSER_BILD_TEST fehler=%d" % fehler)
	quit(0 if fehler == 0 else 1)


## Ein Kampf, bis der Held zum ersten Mal Blut schlägt: [fx] Wurfmesser oder Pfeil: Blut (bleeding) und Bluteffekt genau am Einstich;
## jeder andere Angriff: kein Einstich
func _blut_im_kampf(was: String, waffe: String, zauber: String, fx: String, saat: int) -> void:
	if not FileAccess.file_exists("res://daten/held.bin"):
		pruefe(false, "v8 Blut %s: Kaufmodelle fehlen (held.bin)" % was)
		return
	var h := BrsHeld.fuer_spiel("Probe", "Mensch", "Magier" if zauber != "" else "Wachsoldat")
	h.stufe = 3
	if waffe != "":
		h.ablegen("OFF_HAND")
		h.anlegen({"uid": 9801, "base": waffe, "rarity": "COMMON", "ilvl": 3, "guete": 0, "rolls": [], "unique": null})
	h.voll()
	var a := Aufruf.new()
	root.add_child(a)
	a.starte("GOBLINS", h, null, "wald", "tag", 2, -1, -1, saat, Callable(), {"platz": "lichtung", "blende": false, "eroeffnung": "NORMAL"})
	for _i in 3:
		await process_frame
	var kf: Variant = a.kampf
	kf.flaggen[kf.ui.HINWEIS_KERBEN] = true
	kf.ui.tip_schliessen()
	for m: Variant in kf.mars.all:
		if m.side == "PARTY":
			m.auto = true
			if zauber != "":
				m.zauber = [zauber]
	var bis := Time.get_ticks_msec() + 25000
	var gesehen := 0
	while Time.get_ticks_msec() < bis and gesehen == 0:
		await process_frame
		var b: Dictionary = kf.ui.bleeding
		if not b.is_empty() and String(b["by"]) == "hero" and (fx == "" or kf.fx_zahl.has(fx)):
			gesehen = int(b["seed"])
			var ort: Vector3 = b["ort"]
			var stellen: Array = []
			if fx == "ARROW":
				stellen = kf.ui.pfeile.filter(func(x: Variant) -> bool: return is_instance_valid(x) and not x.missed).map(func(x: Variant) -> Vector3: return x.einstich[0])
			elif fx == "THROWING_KNIFE":
				stellen = kf.find_children("WurfmesserFx*", "", true, false).map(func(x: Variant) -> Vector3: return x._ziel)
			if fx in ["ARROW", "THROWING_KNIFE"]:
				pruefe(ort != Vector3.INF and stellen.any(func(x: Vector3) -> bool: return x.distance_to(ort) < 0.001), "v8 Blut %s: am Einstich (%s, Einstich %s)" % [was, ort, stellen])
				var effekt: Array = kf.get_children().filter(func(x: Node) -> bool: return x.scene_file_path == TrefferFx.pfad(TrefferFx.fuer_anlass("treffer")))
				var mitte := float(TrefferFx.eintrag(TrefferFx.fuer_anlass("treffer")).get("mitte_y", 0.0))
				pruefe(effekt.any(func(x: Node3D) -> bool: return (x.position + x.basis.y * mitte).distance_to(ort) < 0.001), "v8 Blut %s: der Bluteffekt sitzt am Einstich" % was)
			elif fx == "":     # die Klinge blutet, wo sie berührt (figur.gd blut_rufen), nie über einen Einstich
				pruefe(kf.fx_zahl.is_empty() and kf.ui.einstich_ziel.is_empty(), "v8 Blut %s: kein Einstich" % was)
			else:
				pruefe(ort == Vector3.INF and kf.ui.einstich_ziel[0] == Vector3.INF, "v8 Blut %s: kein Einstich (%s)" % [was, ort])
		if not (kf.busy or kf.playing or not kf.beats.is_empty() or kf.verhuellt):
			kf.go_on()
	pruefe(gesehen > 0, "v8 Blut %s: Treffer mit Blut gesehen" % was)
	a.queue_free()
	for _i in 3:
		await process_frame

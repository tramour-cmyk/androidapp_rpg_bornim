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
	for req_k: String in ["min_flug_s", "min_dist_m", "fehl_bogen_faktor", "treff_radius_m", "abwehr_flaeche_m", "spitze_y_elstern_m", "einschlag_ausricht_ab", "tangente_du", "fade_min_s", "fade_alpha_schwelle", "abprall_min_dauer_s", "abprall_vy_faktor", "abprall_schwerkraft", "abprall_boden_y", "abprall_boden_daempfung", "abprall_fade_ab", "spur_breite_min_anteil", "spur_alpha_basis", "funken_dauer_min_faktor", "funken_dauer_max_faktor", "funken_groesse_m", "funken_roughness", "funken_normal_min", "funken_normal_max", "funken_normal_zurueck", "funken_normal_hoch", "funken_streu_xz", "funken_vy_min", "funken_vy_max", "funken_schwerkraft", "funken_alpha", "funken_skala_min", "matt_roughness_min", "fallback_groesse_m", "fallback_offset_y_m", "fallback_roughness", "fallback_farbe", "fallback_farbe_elstern"]:
		pruefe(flug_cfg.has(req_k), "wurf_held.json flug.%s vorhanden" % req_k)
	pruefe(float(flug_cfg.get("skala", 0.0)) > 0.0 and float(flug_cfg.get("skala", 9.9)) <= 1.2, "Einheitliche Messergroesse skala=%.2f <= 1.2 (Hand=Flug=Ziel)" % float(flug_cfg.get("skala", 0.0)))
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

	# Steckendes Messer folgt Position UND Drehung des Ziels (Bello Punkt 3)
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

	print("WURFMESSER_BILD_TEST fehler=%d" % fehler)
	quit(0 if fehler == 0 else 1)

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
	pruefe(is_equal_approx(Zauber.arrives("THROWING_KNIFE"), WurfmesserFx.flug_dauer_ms()), "Zauber.arrives entspricht wurf_held.json dauer_ms (%.1f ms)" % Zauber.arrives("THROWING_KNIFE"))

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
	await process_frame

	# Taschenbild vorhanden
	pruefe(FileAccess.file_exists("res://daten/stueck-throwing_knife-COMMON.bild"), "Taschenbild stueck-throwing_knife-COMMON.bild vorhanden")

	print("WURFMESSER_BILD_TEST fehler=%d" % fehler)
	quit(0 if fehler == 0 else 1)

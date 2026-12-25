extends SceneTree
# 3.3 Probe mit Bild am Rechner (nicht im Bau): die Ruf-Texte im Gespraechsfeld des Spiels (Steuerung.sage, Notiz Steuerung.kurz), Zeilen
# aus den echten Befehlen (Geschichte.gespraech, Geschichte.reparatur_befehle, Auftraege.abgabe); die Welt dahinter fehlt am Rechner
# (ohne Dorfmodelle), Grund wie knopf_bild_842.gd.
# Aufruf: im Ordner godot, mit Fenster, -s res://tests/ruf_texte_bild_33.gd --resolution 480x1040; Bilder nach RUFTEXTE33_AUS

const HELD := "Thora"

func _initialize() -> void: _lauf.call_deferred()

func _bild(n: String) -> void:
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	var aus := OS.get_environment("RUFTEXTE33_AUS")
	if aus == "": aus = OS.get_user_data_dir()
	root.get_texture().get_image().save_png(aus + "/" + n + ".png")
	print("BILD ", aus + "/" + n + ".png")

## die erste Zeile mit [marke], wie spiel.gd weiter sie zeigt
func zeile(bef: Array, marke: String) -> Dictionary:
	for c: Dictionary in bef:
		if String(c["art"]) == "sagen" and String(c.get("marke", "")) == marke:
			var e := {"text": Sprache.t(c["text"]).replace("{name}", HELD)}
			if c.has("wer"): e["wer"] = Sprache.t(c["wer"])
			print("ZEILE ", marke, ": ", e["text"])
			return e
	print("FEHLT ", marke)
	return {"text": "?"}

func zeig(ui: Steuerung, e: Dictionary, n: String) -> void:
	ui.sage([e])
	ui.weiter()
	await _bild(n)

func _lauf() -> void:
	Sprache.lade()
	if Sprache.aktiv() != "de": Sprache.wechsle()
	var grund := ColorRect.new()
	grund.color = Color(0.45, 0.5, 0.42)
	grund.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(grund)
	var ui := Steuerung.new()
	root.add_child(ui)
	await process_frame
	# Thessa Bekannt (Felle abgegeben), Gwennas Ring angenommen: Gruss, Auskunft, Preissatz
	var z := Zustand.new()
	z.name = HELD
	for f in ["job_pelts_done", "job_ring"]: z.setze(f)
	var g := Geschichte.gespraech("thessa", z)
	await zeig(ui, zeile(g, "447.4.ruf.thessa.gruss"), "1_thessa_gruss")
	await zeig(ui, zeile(g, "447.4.ruf.thessa.preis"), "2_thessa_preis")
	await zeig(ui, zeile(g, "447.4.ruf.thessa.auskunft"), "4_thessa_auskunft")
	# Borin Bekannt (Hauer abgegeben), Langschwert auf 40: Preissatz beim Oeffnen der Reparatur
	var zb := Zustand.new()
	zb.name = HELD
	zb.setze("job_tusks_done")
	var hw := BrsHeld.fuer_spiel(HELD, "Mensch", "Wachsoldat")
	hw.ausruestung.clear()
	hw.ausruestung["MAIN_HAND"] = {"uid": 1, "base": "longsword", "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "haltbar": 40.0}
	await zeig(ui, zeile(Geschichte.reparatur_befehle(hw, zb), "447.4.ruf.borin.preis"), "3_borin_preis")
	# Meldung beim Aufstieg: Thessa dankt fuer die Felle, die Notiz steht oben
	var zt := Zustand.new()
	zt.name = HELD
	zt.setze("job_pelts")
	var j := Auftraege.von("pelts")
	zt.dazu(String(j["ding"]), int(j["anzahl"]))
	var ab := Auftraege.abgabe(zt, "thessa")
	var dank := {}
	for c: Dictionary in ab:
		if String(c["art"]) == "sagen" and c.get("wer") == j["geber_name"]: dank = {"text": Sprache.t(c["text"]).replace("{name}", HELD), "wer": Sprache.t(c["wer"])}
		if String(c["art"]) == "kurz":
			print("KURZ ", Sprache.t(c["text"]))
			ui.kurz(Sprache.t(c["text"]))
	await zeig(ui, dank, "5_meldung")
	quit(0)

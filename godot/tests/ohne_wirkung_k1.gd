extends SceneTree
# Release-Plan Block C „Tote Fertigkeiten in der Erschaffung“ (Chef: markieren, nicht sperren): die Liste ohne Wirkung steht in den
# Daten (werte.json „erschaffung“ „ohne_wirkung“), nicht im Code. Wer darin steht, traegt [954.1.spaeter]; wer im Code wirkt, nicht.
var fehler := 0

func pruefe(gut: bool, was: String) -> void:
	if not gut:
		fehler += 1
		print("FALSCH ", was)

func _initialize() -> void:
	Sprache.setze("de")
	var spaeter := Sprache.t(ErschaffungBrs.SPAETER)
	var liste: Array = BrsHeld.e().get("ohne_wirkung", [])
	pruefe(not liste.is_empty(), "werte.json erschaffung ohne_wirkung fehlt")
	pruefe(ErschaffungBrs.ohne_wirkung() == liste, "die Erschaffung liest die Liste aus den Daten")
	# jeder Eintrag ist ein Volk oder eine Fertigkeit der Daten
	var alle := []
	var fd: Dictionary = BrsHeld.e().get("fertigkeiten", {})
	for gr in BrsHeld.ohne_info(fd): alle.append_array(fd[gr])
	for x in liste: pruefe(alle.has(x) or BrsHeld.voelker().has(x), "unbekannter Eintrag: %s" % x)
	# markiert: alle der Liste, auch Bergbau (ohne eigenen Satz: nur die Markierung)
	for x in liste:
		var art := "volk" if BrsHeld.voelker().has(x) else "fert"
		pruefe(ErschaffungBrs.erklaerung(art, String(x)).ends_with(spaeter), "%s ohne Markierung" % x)
	pruefe(liste.has("Bergbau"), "Bergbau fehlt in der Liste")
	pruefe(ErschaffungBrs.erklaerung("fert", "Bergbau") == spaeter, "Bergbau: nur die Markierung, kein erfundener Satz")
	# nicht markiert: alle uebrigen Fertigkeiten
	for f in alle:
		if not liste.has(f): pruefe(not ErschaffungBrs.erklaerung("fert", String(f)).contains(spaeter), "%s wirkt, traegt aber die Markierung" % f)
	# Beleg am Code: diese vier standen in der alten Liste und wirken
	for f in ["Überreden", "Einschüchtern", "Heilkunde", "Spähen"]: pruefe(not liste.has(f), "%s wirkt, steht aber in der Liste" % f)
	pruefe(Geschichte.probe_chance("Überreden", 40, "Pim") > Geschichte.probe_chance("Überreden", 0, "Pim"), "Überreden hebt die Chance bei Pim")
	pruefe(Menue.verband_heilung(BrsHeld.neu("Mensch", "Klosterschüler")) > Menue.verband_heilung(BrsHeld.neu("Mensch", "Wachsoldat")), "Heilkunde hebt die Heilung des Verbands")
	var kerbe = load("res://regeln/kerbe.gd")
	pruefe(float(kerbe.lesewert({"fert": {"Spähen": 40}, "werte": {}})[0]) > float(kerbe.lesewert({"fert": {}, "werte": {}})[0]), "Spähen hebt den Lesewert")
	_herkunft.call_deferred()

# die Fertigkeiten der Herkunft stehen einzeln zum Gedrückthalten da: Bergbau (Schmiedelehrling) zeigt so seine Markierung
func _herkunft() -> void:
	var w := ErschaffungBrs.new()
	root.add_child(w)
	for i in 6: await process_frame
	w.herkunft_waehlen("Schmiedelehrling")
	for i in 6: await process_frame
	for f in w.b.herkunft_fertigkeiten():
		var da := false
		for l in w.find_children("*", "Label", true, false):
			var t := (l as Label).text
			if (t == ErschaffungBrs.fert_name(String(f)) or t == ErschaffungBrs.fert_name(String(f)) + ", ") and (l as Label).mouse_filter != Control.MOUSE_FILTER_IGNORE and (l as Label).gui_input.get_connections().size() > 0: da = true
		pruefe(da, "Herkunft: %s ist nicht zum Gedrückthalten" % f)
	pruefe(w.b.herkunft_fertigkeiten().has("Bergbau"), "Schmiedelehrling ohne Bergbau")
	print("OHNEWIRKUNGK1 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

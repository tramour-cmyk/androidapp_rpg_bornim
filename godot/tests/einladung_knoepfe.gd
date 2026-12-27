extends SceneTree
# Knöpfe der Lehrmeister-Einladung (Chef 27.12., Daumen 454514265–454514274, Wahl A; Bello 15:10): hat eine Wahl selbst eine
# ablehnende Antwort („Noch nicht.“), erscheint der Zusatzknopf „‹ Nicht jetzt“ nicht. Für alle Wahlen ohne eigenes Nein bleibt er
# (Chef 12.11., 20:31 „es gibt genau eins“). Das Kennzeichen steht am Knopf-Befehl („ablehnung“), seine Herkunft in werte.json
# „lehrmeister“ → „ablehnung“ (Marken der ablehnenden Antworten); kein Wortvergleich.
# Aufruf: godot --headless --path godot -s res://tests/einladung_knoepfe.gd   Maßgeblich ist die Zeile EINLADUNGKNOEPFE.

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FALSCH ", was)

func _initialize() -> void: _lauf.call_deferred()

## alle Knopf-Befehle in [bef], auch die in den Folgen eines Knopfs
func knoepfe(bef: Array) -> Array:
	var r: Array = []
	for c: Dictionary in bef:
		if String(c["art"]) != "knopf": continue
		r.append(c)
		r.append_array(knoepfe(c.get("dann", [])))
	return r

## die Knöpfe unter der ersten Zeile mit Knöpfen in [bef] (wie spiel.gd _knopf_danach)
func erste_wahl(bef: Array) -> Array:
	var r: Array = []
	for c: Dictionary in bef:
		if String(c["art"]) == "knopf": r.append(c)
		elif not r.is_empty() and String(c["art"]) != "variante": break
	return r

## zeigt die Wahl [wahl] wie spiel.gd (Steuerung.knoepfe_an) und zählt die Aufschriften im Textfeld
func aufschriften(ui: Steuerung, wahl: Array) -> Array:
	var e := {"text": "…"}
	Steuerung.knoepfe_an(e, wahl)
	ui.sage([e])
	ui.weiter()
	for i in 4: await process_frame
	var r: Array = []
	for l in ui.text_knopf.find_children("Text", "Label", true, false): r.append((l as Label).text)
	ui.schliesse_text()
	await process_frame
	return r

func _lauf() -> void:
	Sprache.setze("de")
	Sprache.lade()
	var w: Dictionary = Lehrmeister.w()
	var nein_marken: Array = w.get("ablehnung", [])
	pruefe(not nein_marken.is_empty(), "werte.json „lehrmeister“ ohne „ablehnung“")
	var nein_texte: Array = nein_marken.map(func(m) -> String: return String(Lehrmeister.text(String(m))["de"]))
	var e := int(w["einladung_wert"])
	var ui := Steuerung.new()
	root.add_child(ui)
	await process_frame
	var nicht_jetzt := String(Sprache.t({"de": "Nicht jetzt", "en": "Not now"})).to_upper()
	# Einladung (Frage), Nachfrage, Wechsel-Rückfrage: genau der ablehnende Knopf trägt das Kennzeichen, „Nicht jetzt“ fehlt
	for fall in [["frage", []], ["nachfrage", [Lehrmeister.eingeladen("waechter")]], ["wechsel", [Lehrmeister.anwaerter("magier")]]]:
		var z := Zustand.new()
		z.name = "Tom"
		z.fert = BrsFertigkeit.neuer_stand({"Schild": e, "Schwere Rüstung": e})
		for f in [Geschichte.QUEST_STARTED, Geschichte.BARRIER_OPEN] + fall[1]: z.setze(f)
		var g := Geschichte.gespraech("jorin", z)
		var alle := knoepfe(g)
		pruefe(alle.size() >= 2, "%s: Wahl fehlt" % fall[0])
		for k: Dictionary in alle:
			var ist_nein := nein_texte.has(String(k["knopf"]["de"]))
			pruefe(bool(k.get("ablehnung", false)) == ist_nein, "%s: Knopf „%s“ Kennzeichen %s" % [fall[0], k["knopf"]["de"], k.get("ablehnung", false)])
		pruefe(alle.filter(func(k: Dictionary) -> bool: return bool(k.get("ablehnung", false))).size() == (2 if fall[0] == "wechsel" else 1), "%s: Zahl der ablehnenden Knöpfe" % fall[0])
		var wahl := erste_wahl(g)
		var da: Array = await aufschriften(ui, wahl)
		pruefe(da.size() == wahl.size() and not da.has(nicht_jetzt), "%s: im Textfeld stehen %s" % [fall[0], da])
	# „Über den Pfad sprechen“ hat kein eigenes Nein: „Nicht jetzt“ bleibt
	var z2 := Zustand.new()
	z2.name = "Tom"
	z2.fert = BrsFertigkeit.neuer_stand({"Schild": e, "Schwere Rüstung": e})
	for f in [Geschichte.QUEST_STARTED, Geschichte.BARRIER_OPEN, Lehrmeister.eingeladen("waechter"), Lehrmeister.nachgefragt("waechter")]: z2.setze(f)
	var pfad := erste_wahl(Geschichte.gespraech("jorin", z2))
	pruefe(pfad.size() == 1 and not bool(pfad[0].get("ablehnung", false)), "„Über den Pfad sprechen“: eine Wahl ohne Kennzeichen")
	var da2: Array = await aufschriften(ui, pfad)
	pruefe(da2.count(nicht_jetzt) == 1 and da2.size() == 2, "„Über den Pfad sprechen“: im Textfeld stehen %s" % [da2])
	# jede andere Wahl bleibt wie heute (Chef 12.11.): Pim (zwei Wahlen) und Osric (Kaufen) mit genau einem „Nicht jetzt“
	for wer in ["pim", "osric"]:
		var z3 := Zustand.new()
		z3.name = "Tom"
		for f in [Geschichte.QUEST_STARTED, Geschichte.BARRIER_OPEN]: z3.setze(f)
		var w3 := erste_wahl(Geschichte.gespraech(wer, z3))
		pruefe(not w3.is_empty() and not w3.any(func(k: Dictionary) -> bool: return k.has("ablehnung")), "%s: Wahl ohne Kennzeichen (%d)" % [wer, w3.size()])
		var da3: Array = await aufschriften(ui, w3)
		pruefe(da3.count(nicht_jetzt) == 1 and da3.size() == w3.size() + 1, "%s: im Textfeld stehen %s" % [wer, da3])
	print("EINLADUNGKNOEPFE %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

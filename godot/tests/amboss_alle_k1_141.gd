extends SceneTree
# K1-141 (Chef 01.01., 19:26: „Jeder kann alles machen in diesem Spiel.“, 👍 454514487 und 454514490): jeder Held flickt am Amboss, sobald
# Borin ihm davon erzählt hat; vorher sieht er ihn nur an. Misslingt es, ist das Stück eine Stufe schlechter, und nur Borin richtet es noch.
# Erst die Regeln, dann der Weg im Spiel. Wortlaute stehen hier ausgeschrieben, damit sie niemand still ändert.
# Aufruf im Ordner godot: --headless --path . --fixed-fps 30 -s res://tests/amboss_alle_k1_141.gd -> „AMBOSS_ALLE_K1_141 n Fehler“
const LEHRLING := "Schmiedelehrling"
const ANSEHEN := [["Borins Amboss. Das Haus ist verbrannt, er nicht.", "Borin's anvil. The house burned down. The anvil didn't."],
	["Kaltes Eisen, voller Ruß. Borin wüsste, wie man darauf schlägt.", "Cold iron, thick with soot. Borin would know how to strike it."],
	["Der Amboss hat das Feuer überstanden. Borin lässt hier bestimmt nicht jeden ran.", "The anvil survived the fire. Borin surely won't let just anyone near it."]]
const BORIN := ["Hrmpf. Du willst selbst ran? Mein Amboss steht noch draußen vor der Schmiede. Verbeul ihn mir nicht.",
	"Hrmph. You want to do it yourself? My anvil's still out in front of the smithy. Don't dent it."]
const BORIN_LEHRLING := ["Hrmpf. Du hast das Handwerk gelernt? Mein Amboss steht noch draußen vor der Schmiede. Verbeul ihn mir nicht.",
	"Hrmph. You learned the trade? My anvil's still out in front of the smithy. Don't dent it."]
const DANEBEN := [["Der Hammer rutscht ab. Jetzt ist es schlimmer als vorher. Das kann nur noch Borin richten.", "The hammer slips. Now it's worse than before. Only Borin can put this right."],
	["Ein Schlag zu viel, das Eisen verzieht sich. Bring es zu Borin.", "One blow too many, and the iron warps. Take it to Borin."],
	["Daneben. Der Riss läuft weiter. Hier hilft nur noch Borin.", "A miss. The crack runs on. Only Borin can help now."]]
const GESPERRT := ["Daran hast du genug verdorben. Das muss Borin richten.", "You've ruined enough of this one. Borin has to put it right."]
const HINWEIS := ["Misslingt es, wird es schlimmer.", "If it fails, it gets worse."]
const NICHTS := "Der Amboss ist kalt. Du hast nichts, was ihn braucht."

var fehler := 0
var teile := 0

func pruefe(was: String, ist: Variant, soll: Variant) -> void:
	if ist == soll: return
	fehler += 1
	print("FEHLER ", was, ": ", ist, " statt ", soll)

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	Sprache.lade()
	sprich("de")
	borins_satz()
	misslungen()
	sperre_bleibt()
	borin_loest()
	alter_stand()
	uebung_bis_24()
	await im_spiel()
	pruefe("alle Teile bis zum Ende gelaufen", teile, 7)   # ein Skriptfehler bricht einen Teil still ab
	print("AMBOSS_ALLE_K1_141 %d Fehler" % fehler)
	quit(1 if fehler else 0)

func sprich(s: String) -> void:
	if Sprache.aktiv() != s: Sprache.wechsle()

func ding(z: Zustand, base: String, haltbar: float) -> Dictionary:
	return {"uid": z.neue_uid(), "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0, "haltbar": haltbar}

## ein Held dieser Herkunft mit leerer Ausrüstung (nur was der Test ihm gibt), wie im Spiel verbunden
func held(hk: String) -> Array:
	var z := Zustand.new()
	var hw := BrsHeld.fuer_spiel("Ida", "Mensch", hk, z.neue_uid)
	hw.ausruestung.clear()
	hw.zweite = null
	z.brs = hw.als_daten()
	z.brs["fertigkeiten"] = hw.fertigkeiten()
	hw.geuebt = z.fertigkeiten_stand()["werte"]
	return [z, hw]

func gesagt(bef: Array) -> Array: return bef.filter(func(c: Dictionary) -> bool: return String(c["art"]) == "sagen").map(func(c: Dictionary) -> String: return Sprache.t(c["text"]))
func borin(z: Zustand, hw: BrsHeld) -> Array: return gesagt(Geschichte.mit_amboss("borin", Geschichte.gespraech("borin", z), hw, z))

## die Zeilen der Liste am Amboss: frei oder grau
func zeilen(n: Node) -> Array:
	var a := [n] if n.has_meta("frei") and not n.is_queued_for_deletion() else []
	for k in n.get_children(): a += zeilen(k)
	return a

func liste(z: Zustand, hw: BrsHeld) -> Array:
	var rs := ReparaturSchirm.new(hw, z, "", true)
	root.add_child(rs)
	if rs.offen == null: rs.baue()
	var r := zeilen(rs).map(func(c: Node) -> bool: return bool(c.get_meta("frei")))
	rs.free()
	return r

func tippe(p: Control) -> void:
	for gedrueckt in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = gedrueckt
		e.position = p.size * 0.5
		e.global_position = p.global_position + e.position
		p.gui_input.emit(e)

## Spielstand wie gespeichert und geladen (JSON macht aus ganzen Zahlen Kommazahlen)
func geladen(z: Zustand, hw: BrsHeld) -> Array:
	var d: Dictionary = JSON.parse_string(JSON.stringify({"zustand": z.als_daten(), "held": hw.spiel_daten()}))
	var z2 := Zustand.aus_daten(d["zustand"])
	var h2 := BrsHeld.aus_spiel_daten(d["held"])
	h2.geuebt = z2.fertigkeiten_stand()["werte"]
	return [z2, h2]

# ---------------------------------------------------------------- Regeln
func borins_satz() -> void:
	for s: String in ["de", "en"]:
		sprich(s)
		var i := 0 if s == "de" else 1
		for hk: String in BrsHeld.herkuenfte():
			var n := held(hk)
			var z: Zustand = n[0]
			var hw: BrsHeld = n[1]
			var soll: String = (BORIN_LEHRLING if hk == LEHRLING else BORIN)[i]
			pruefe("%s %s: ohne Metall kein Satz zum Amboss" % [s, hk], borin(z, hw).has(soll), false)
			z.beutel.append(ding(z, "dagger", 70.0))
			pruefe("%s %s: vor Borins Satz darf nur der Lehrling" % [s, hk], Flicken.kann(hw, z), hk == LEHRLING)
			pruefe("%s %s: Borins Satz" % [s, hk], borin(z, hw), [soll])
			pruefe("%s %s: nur einmal" % [s, hk], borin(z, hw).has(soll), false)
			pruefe("%s %s: danach darf er" % [s, hk], Flicken.kann(hw, z), true)
			pruefe("%s %s: Dolch frei in der Liste" % [s, hk], liste(z, hw), [true])
			pruefe("%s %s: Ring nach seinem Schmieden" % [s, hk], [hw.fertigkeit("Schmieden"), Flicken.ring(hw), Flicken.fenster(hw)], [10, 900.0, 140.0] if hk == LEHRLING else [0, 700.0, 95.0])
			z.beutel.clear()
			pruefe("%s %s: nichts zu flicken" % [s, hk], Flicken.kann(hw, z), false)
	sprich("de")
	teile += 1

func misslungen() -> void:
	for hk: String in [BrsHeld.WANDERER, LEHRLING]:
		for s: String in ["de", "en"]:
			sprich(s)
			var n := held(hk)
			var z: Zustand = n[0]
			var saetze := DANEBEN.map(func(x: Array) -> String: return x[0 if s == "de" else 1])
			var vorher := ""
			var gehoert := {}
			for i in 15:
				var vor: float = [70.0, 40.0, 0.0][i % 3]
				var g := ding(z, "dagger", vor)
				z.beutel = [g]
				var t := Flicken.fertig(z, n[1], g, false)
				pruefe("%s %s misslungen: einer der drei Sätze (%s)" % [hk, s, t], saetze.has(t), true)
				pruefe("%s %s misslungen: nicht derselbe Satz wie eben" % [hk, s], t != vorher, true)
				pruefe("%s misslungen: eine Stufe schlechter als bei %d" % [hk, int(vor)], Abnutzung.stufe(g), mini(Abnutzung.stufe_von(vor) + 1, 3))
				pruefe("%s misslungen: das Stück ist noch da" % hk, [z.beutel.size(), is_same(z.beutel[0], g)], [1, true])
				pruefe("%s misslungen: gesperrt" % hk, liste(z, n[1]), [false])
				vorher = t
				gehoert[t] = true
			pruefe("%s %s misslungen: alle drei Sätze" % [hk, s], gehoert.size(), 3)
			pruefe("%s misslungen: übt nichts" % hk, float((z.fert["uebung"] as Dictionary).get("Schmieden", 0.0)), 0.0)
	sprich("de")
	teile += 1

func sperre_bleibt() -> void:
	var n := held(BrsHeld.WANDERER)
	var z: Zustand = n[0]
	var hw: BrsHeld = n[1]
	z.setze("amboss_gesagt")
	var a := ding(z, "dagger", 70.0)
	var b := ding(z, "dagger", 30.0)   # nach dem Misslingen sind beide gleich, bis auf die Sperre
	z.beutel = [a, b]
	Flicken.fertig(z, hw, a, false)
	pruefe("zwei gleiche Dolche: nur der verdorbene ist grau", [a["haltbar"] == b["haltbar"], liste(z, hw)], [true, [false, true]])
	n = geladen(z, hw)
	pruefe("gespeichert und geladen: derselbe ist grau", liste(n[0], n[1]), [false, true])
	# angelegt, als Zweitwaffe, wieder abgelegt
	hw.ausruestung["MAIN_HAND"] = a
	z.beutel = [b]
	pruefe("angelegt: weiter grau", liste(z, hw), [false, true])
	n = geladen(z, hw)
	pruefe("angelegt geladen: weiter grau", liste(n[0], n[1]), [false, true])
	hw.ausruestung.clear()
	hw.zweite = a
	n = geladen(z, hw)
	pruefe("Zweitwaffe geladen: weiter grau", liste(n[0], n[1]), [false, true])
	hw.zweite = null
	z.beutel = [a, b]
	# verkauft und zurückgekauft
	var laden := Laden.new([])
	laden.verkaufe_ausruestung(z, hw, 0)
	pruefe("verkauft: der andere bleibt frei", liste(z, hw), [true])
	z.gold = 1000
	laden.zurueck(z, 0)
	pruefe("zurückgekauft: wieder grau", liste(z, hw), [true, false])
	# ein Reparaturset richtet es nicht
	Reparatur.set_flicken(z, a)
	pruefe("Reparaturset: weiter grau", [Abnutzung.punkte(a), liste(z, hw)], [50.0, [true, false]])
	# ein Stück ohne Kennung sperrt kein anderes ohne Kennung
	var c := ding(z, "dagger", 70.0)
	var d := ding(z, "dagger", 70.0)
	c["uid"] = 0
	d["uid"] = 0
	z.beutel = [c, d]
	Flicken.fertig(z, hw, c, false)
	pruefe("ohne Kennung: nur das verdorbene", liste(z, hw), [false, true])
	teile += 1

func borin_loest() -> void:
	for alles: bool in [false, true]:
		var n := held(BrsHeld.WANDERER)
		var z: Zustand = n[0]
		var hw: BrsHeld = n[1]
		z.setze("amboss_gesagt")
		var a := ding(z, "dagger", 70.0)
		z.beutel = [a]
		Flicken.fertig(z, hw, a, false)
		pruefe("ohne Gold richtet Borin nichts", [Reparatur.alles(hw, z) if alles else Reparatur.einzeln(z, a), liste(z, hw)], [false, [false]])
		z.gold = 1000
		pruefe("Borin richtet es (alles %s)" % alles, [Reparatur.alles(hw, z) if alles else Reparatur.einzeln(z, a), Abnutzung.punkte(a)], [true, 100.0])
		a["haltbar"] = 70.0
		pruefe("danach wieder frei (alles %s)" % alles, liste(z, hw), [true])
		n = geladen(z, hw)
		pruefe("auch geladen wieder frei (alles %s)" % alles, liste(n[0], n[1]), [true])
	teile += 1

## Spielstand von vor K1-141: keine Sperre, beim Lehrling der alte eine Satz zum Misslingen gemerkt
func alter_stand() -> void:
	for hk: String in BrsHeld.herkuenfte():
		var n := held(hk)
		(n[0] as Zustand).beutel = [ding(n[0], "dagger", 70.0)]
		var d: Dictionary = JSON.parse_string(JSON.stringify({"zustand": (n[0] as Zustand).als_daten(), "held": (n[1] as BrsHeld).spiel_daten()}))
		if hk == LEHRLING:
			d["zustand"]["flaggen"] = ["amboss_gesagt"]
			d["zustand"]["varianten"] = {"954a.4.borin.daneben": [4, 0]}
		var z := Zustand.aus_daten(d["zustand"])
		var hw := BrsHeld.aus_spiel_daten(d["held"])
		hw.geuebt = z.fertigkeiten_stand()["werte"]
		pruefe("%s alter Stand: darf" % hk, Flicken.kann(hw, z), hk == LEHRLING)
		pruefe("%s alter Stand: Borin sagt es noch" % hk, borin(z, hw).has(BORIN[0]), hk != LEHRLING)
		pruefe("%s alter Stand: nichts gesperrt" % hk, liste(z, hw), [true])
		pruefe("%s alter Stand: neuer Satz beim Misslingen" % hk, DANEBEN.any(func(x: Array) -> bool: return x[0] == Flicken.fertig(z, hw, z.beutel[0], false)), true)
	teile += 1

## ohne Lehre von 0 bis 24, weiter nicht; was einen Gesellen verlangt, bleibt zu schwer
func uebung_bis_24() -> void:
	var n := held(BrsHeld.WANDERER)
	var z: Zustand = n[0]
	var hw: BrsHeld = n[1]
	z.setze("amboss_gesagt")
	var stuecke := 0
	for i in 300:
		var g := ding(z, "dagger", 70.0)
		z.beutel = [g]
		pruefe("Dolch %d zählt als Arbeit, nicht als leicht" % i, Flicken.leicht(hw, g), false)
		Flicken.fertig(z, hw, g, true)
		if i == 0: pruefe("gelungen: makellos, frei, eine Übung", [Abnutzung.punkte(g), float(z.fert["uebung"]["Schmieden"])], [100.0, 1.0])
		if hw.fertigkeit("Schmieden") < 24: stuecke = i + 2
	print("Schmieden 24 nach %d gelungenen Stücken" % stuecke)
	pruefe("Schmieden endet ohne Lehre bei 24", hw.fertigkeit("Schmieden"), 24)
	pruefe("Langschwert bleibt zu schwer", Flicken.zu_schwer(hw, ding(z, "longsword", 40.0)), true)
	teile += 1

# ---------------------------------------------------------------- im Spiel
func warte(bis: Callable, bilder := 400) -> void:
	for i in bilder:
		if bis.call(): return
		await process_frame

func im_spiel() -> void:
	var spiel: Node = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	var n := held(BrsHeld.WANDERER)
	var z: Zustand = spiel.zustand
	var hw: BrsHeld = n[1]
	spiel.werte = hw
	z.brs = (n[0] as Zustand).brs
	z.fert = (n[0] as Zustand).fert
	z.beutel = []
	spiel.szene = []
	var start := Vector2i(31, 16)
	spiel.betrete("village", start, "UP")
	for i in 5: await process_frame
	var f: Vector2i = spiel.amboss_ort()
	var davor := f + Vector2i(0, 1)
	var dolch := ding(z, "dagger", 70.0)
	z.beutel.append(dolch)
	spiel.ui.schliesse_text()
	# vor Borins Satz: nur ansehen, durch Antippen, kein Knopf
	pruefe("vor Borins Satz kein Knopf", spiel.angebot(davor), ["", ""])
	var vorher := ""
	var gesehen := {}
	for i in 8:
		spiel.held.setze(start, "UP")
		await tippe_amboss(spiel, f)
		await warte(func() -> bool: return spiel.ui.textfeld.visible)
		var t: String = spiel.ui.text.text
		pruefe("Ansehen: einer der drei Sätze (%s)" % t, ANSEHEN.any(func(x: Array) -> bool: return x[0] == t), true)
		pruefe("Ansehen: nicht derselbe wie eben", t != vorher, true)
		pruefe("Ansehen: keine Liste", spiel.reparatur_schirm, null)
		vorher = t
		gesehen[t] = true
		spiel.ui.schliesse_text()
	pruefe("Ansehen: alle drei", gesehen.size(), 3)
	sprich("en")
	spiel.held.setze(start, "UP")
	await tippe_amboss(spiel, f)
	await warte(func() -> bool: return spiel.ui.textfeld.visible)
	pruefe("Ansehen englisch (%s)" % spiel.ui.text.text, ANSEHEN.any(func(x: Array) -> bool: return x[1] == spiel.ui.text.text), true)
	spiel.ui.schliesse_text()
	sprich("de")
	# Borin in der Schenke, angesprochen wie im Spiel
	spiel.betrete("inn", Vector2i(6, 4), "UP")
	for i in 5: await process_frame
	spiel.szene = []   # Rowenas Begrüßung beim ersten Betreten
	spiel.ui.schliesse_text()
	var da: Array = spiel.leute.get_children().filter(func(l: Node) -> bool: return l is Leute and String(l.daten.get("id", "")) == "borin")
	if da.is_empty():   # im Kerntest stehen ohne Kaufmodelle keine Leute da; sonst ist das ein Fehler
		pruefe("Borin in der Schenke", OS.get_environment("KERNTEST"), "1")
		spiel.spricht_mit = "borin"
		spiel.spiele(Geschichte.mit_amboss("borin", Geschichte.gespraech("borin", z), hw, z))
	else: spiel.sprich(da[0])
	await warte(func() -> bool: return spiel.ui.textfeld.visible)
	pruefe("Borins Satz im Spiel", spiel.ui.text.text, BORIN[0])
	spiel.szene = []
	spiel.ui.schliesse_text()
	# Knopf, Liste, Hinweis, daneben
	spiel.betrete("village", start, "UP")
	for i in 5: await process_frame
	spiel.ui.schliesse_text()
	pruefe("nach Borins Satz der Knopf", spiel.angebot(davor), ["MEND", ""])
	spiel.held.setze(davor, "UP")
	spiel._aktion()
	for i in 3: await process_frame
	pruefe("Liste mit dem freien Dolch", spiel.reparatur_schirm != null and zeilen(spiel.reparatur_schirm).map(func(c: Node) -> bool: return bool(c.get_meta("frei"))) == [true], true)
	if spiel.reparatur_schirm != null:
		tippe(zeilen(spiel.reparatur_schirm)[0])
		var hinweis_bilder := 0
		var ring_satz := ""
		var gebucht := 0   # Bilder nach dem Fehlschlag, bis die Strafe im Spielstand steht; der Held steht dann noch am Amboss
		for i in 3000:
			if spiel.bratring == null: break
			if spiel.bratring.laeuft:
				ring_satz = spiel.bratring.satz.text
				spiel.bratring.tippe()   # viel zu früh: daneben
			elif ring_satz == "" and spiel.bratring.satz.visible and spiel.bratring.satz.text == HINWEIS[0]: hinweis_bilder += 1
			elif ring_satz != "" and gebucht == 0:
				var s0 := Spielstand.lade(Spielstand.platz)
				gebucht = 1 if not s0.is_empty() and Flicken.gesperrt(Zustand.aus_daten(s0["zustand"]), dolch) else -1
			await process_frame
		print("Hinweis vor dem ersten Schlag: %.1f s" % (hinweis_bilder / 30.0))
		pruefe("Hinweis steht so lange wie eine kurze Meldung, auch wenn er schon davor steht", hinweis_bilder / 30.0 >= float(Brs.lade()["anzeige"]["meldung_ms"]) / 1000.0 - 0.1, true)
		pruefe("beim Schlag der Satz des Rings", ring_satz, Sprache.t(Bratring.SATZ))
		pruefe("Strafe gespeichert, bevor der Hammer aufkommt", gebucht, 1)
		pruefe("misslungen: Satz", DANEBEN.any(func(x: Array) -> bool: return x[0] == spiel.ui.text.text), true)
		pruefe("misslungen: beschädigt", Abnutzung.stufe(dolch), 2)
		spiel.ui.schliesse_text()
		# gespeichert ist es schon, ein Neustart hilft nicht
		var stand := Spielstand.lade(Spielstand.platz)
		pruefe("gleich gespeichert", not stand.is_empty() and liste(Zustand.aus_daten(stand["zustand"]), BrsHeld.aus_spiel_daten(stand["held"])) == [false], true)
		spiel._aktion()
		for i in 3: await process_frame
		tippe(zeilen(spiel.reparatur_schirm)[0])
		for i in 3: await process_frame
		pruefe("graues Stück: Satz, kein Ring", [spiel.ui.text.text, spiel.bratring, spiel.reparatur_schirm], [GESPERRT[0], null, null])
		spiel.ui.schliesse_text()
		sprich("en")
		spiel._aktion()
		for i in 3: await process_frame
		tippe(zeilen(spiel.reparatur_schirm)[0])
		for i in 3: await process_frame
		pruefe("graues Stück englisch", spiel.ui.text.text, GESPERRT[1])
		spiel.ui.schliesse_text()
		z.beutel = [ding(z, "dagger", 70.0)]
		spiel.flicke_am_amboss(z.beutel[0])
		pruefe("Hinweis englisch", [spiel.bratring.satz.visible, spiel.bratring.satz.text], [true, HINWEIS[1]])
		await warte(func() -> bool:
			if spiel.bratring != null and spiel.bratring.laeuft: spiel.bratring.tippe()
			return spiel.bratring == null, 3000)
		spiel.ui.schliesse_text()
		sprich("de")
	# nach Borins Satz ohne etwas zu flicken: der alte Satz, kein Knopf
	z.beutel = []
	pruefe("nichts zu flicken: kein Knopf", spiel.angebot(davor), ["", ""])
	spiel.held.setze(start, "UP")
	await tippe_amboss(spiel, f)
	await warte(func() -> bool: return spiel.ui.textfeld.visible)
	pruefe("nichts zu flicken: der Satz", spiel.ui.text.text, NICHTS)
	spiel.ui.schliesse_text()
	spiel.queue_free()
	await process_frame
	teile += 1

func tippe_amboss(spiel: Node, f: Vector2i) -> void:
	spiel.kamera.springe()
	await process_frame
	spiel._tippen(spiel.kamera.unproject_position(spiel.held.get_parent().to_global(spiel.karte.kachel_pos(f)) + Vector3.UP * 0.6))

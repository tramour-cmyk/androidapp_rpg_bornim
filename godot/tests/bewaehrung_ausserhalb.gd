extends SceneTree
# Bewährungsproben außerhalb des Kampfs (Auftrag Fassung 4, Bello 27.12., 23:21; Chef 27.12., Daumen 454514263 und 454514266, dazu die
# Daumen zum Englischen und zu den „vier Dingen vor dem Bau“): steht Kräutersammeln, Heilkunde oder Handeln an der ersten Rangdecke,
# bietet Morwen, Osric oder Thessa eine kleine Aufgabe an; wer annimmt, sie erfüllt und abliefert, dessen Fertigkeit steigt weiter.
# Regel und Wortlaut: docs/STORY-LEHRMEISTER-K1.md („Bewährungsproben außerhalb des Kampfs“), Systemzeile docs/STORY-K1-RELEASE.md
# [k1r.probe.bestanden]. Mengen und Fertigkeiten: werte.json „lehrmeister“ „bewaehrung“. Der Test geht die Wege des Spiels
# (Geschichte.gespraech, Auftraege.abgabe, Laden, Menue.verband, Rast.fleisch_verkaufen) und spielt die Befehle wie spiel.gd weiter().
# Fälle, die Vorhandenes bewachen, heißen „Wächter“. Fehlt ein Teil des Baus, meldet der Test FALSCH und endet ohne Ladefehler.
# Aufruf: godot --headless --path godot -s res://tests/bewaehrung_ausserhalb.gd   Maßgeblich ist die Zeile BEWAEHRUNGAUSSERHALB.

const QUELLE := "../docs/STORY-LEHRMEISTER-K1.md"
const QUELLE_SYS := "../docs/STORY-K1-RELEASE.md"
const PERSONEN: Array[String] = ["morwen", "osric", "thessa"]
const FERT := {"morwen": "Kräutersammeln", "osric": "Heilkunde", "thessa": "Handeln"}   # Soll laut Auftrag („Ziel in einem Satz“)

var fehler := 0
var q := {}        # Marke -> [deutsch, englisch] aus der Quelle
var ja := ""
var nein := ""
var d0 := 0        # erste Rangdecke
var d1 := 0        # zweite Rangdecke

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FALSCH ", was)

func gleich(was: String, ist: Variant, soll: Variant) -> void:
	pruefe(ist == soll, "%s: ist „%s“, soll „%s“" % [was, ist, soll])

func nah(a: float, b: float) -> bool: return absf(a - b) < 0.001

func hat(pfad: String, name: String) -> bool:
	for m: Dictionary in (load(pfad) as Script).get_script_method_list():
		if String(m["name"]) == name: return true
	return false

func de(t: Variant) -> String: return String(t["de"]) if t is Dictionary else String(t)

## die Probe, die [wer] gibt (Eintrag in texte.json „auftraege“ mit dem Kennzeichen „probe“), oder leer
func job(wer: String) -> Dictionary:
	for j: Dictionary in Auftraege.alle():
		if bool(j.get("probe", false)) and String(j.get("geber", "")) == wer: return j
	return {}

## Daten der Probe von [wer] (werte.json „lehrmeister“ „bewaehrung“)
func daten(wer: String) -> Dictionary:
	var b: Variant = (Lehrmeister.w().get("bewaehrung", {}) as Dictionary).get(String(job(wer).get("id", "")), {})
	return b if b is Dictionary else {}

func menge(wer: String) -> int: return int(daten(wer).get("anzahl", 0))
func satz(wer: String, stelle: String) -> String: return String((q.get("k1r.bw.%s.%s" % [wer, stelle], ["", ""]) as Array)[0]).replace("{name}", "Tom")

func neu(werte: Dictionary) -> Zustand:
	var z := Zustand.new()
	z.name = "Tom"
	z.brs = BrsHeld.neu("Mensch", "Wachsoldat").als_daten()
	z.fert = BrsFertigkeit.neuer_stand(werte)
	z.brs_stufe = Brs.neuer_stand()
	z.gold = 100000
	for f: String in [Geschichte.QUEST_STARTED, Geschichte.BARRIER_OPEN]: z.setze(f)
	return z

func held(z: Zustand) -> BrsHeld:
	var hw := BrsHeld.aus_daten(z.brs)
	hw.name = z.name
	hw.geuebt = z.fert["werte"]
	hw.voll()
	return hw

func wert(z: Zustand, f: String) -> int: return BrsFertigkeit.wert(z.fertigkeiten_stand(), f)
func stand(z: Zustand, wer: String) -> int: return Auftraege.stand(z, job(wer))

## spielt [bef] wie spiel.gd weiter(): Zeilen, Wahlen (Knöpfe unter einer Zeile), Notizen; [wahl]: je Wahl die Aufschrift, die
## gedrückt wird („“ oder zu Ende: keine, das Gespräch läuft weiter)
func spiele(z: Zustand, bef: Array, wahl: Array = []) -> Dictionary:
	var r := {"zeilen": [], "marken": [], "wahlen": [], "notizen": [], "sonst": []}
	var s := bef.duplicate()
	var w := wahl.duplicate()
	while not s.is_empty():
		var c: Dictionary = s.pop_front()
		match String(c["art"]):
			"sagen":
				r["zeilen"].append(de(c["text"]).replace("{name}", z.name))
				r["marken"].append(String(c.get("marke", "")))
				var kn: Array = []
				var i := 0
				while i < s.size():
					var a := String(s[i]["art"])
					if a == "variante":
						i += 1
						continue
					if a != "knopf": break
					kn.append(s[i])
					s.remove_at(i)
				if kn.is_empty(): continue
				r["wahlen"].append(kn.map(func(k: Dictionary) -> String: return de(k["knopf"])))
				if w.is_empty(): continue
				var soll := String(w.pop_front())
				for k: Dictionary in kn:
					if de(k["knopf"]) != soll: continue
					var dann: Array = k.get("dann", [])
					for n in range(dann.size() - 1, -1, -1): s.push_front(dann[n])
					break
			"flagge": z.setze(String(c["flagge"]))
			"flagge_weg": z.flaggen.erase(String(c["flagge"]))
			"variante":
				var v: Array = z.varianten.get(String(c["marke"]), [0, -1])
				z.varianten[String(c["marke"])] = [int(v[0]) + 1, int(c["wahl"])]
			"nehmen": z.weg(String(c["ding"]), int(c["anzahl"]))
			"geben": z.dazu(String(c["ding"]), int(c["anzahl"]))
			"gold": z.gold += int(c["anzahl"])
			"kurz": r["notizen"].append(Sprache.t(c["text"]))
			"probe_bestanden": r["notizen"].append(String((load("res://skripte/auftraege.gd") as Script).call("probe_bestanden", z, c)))
			_: r["sonst"].append(String(c["art"]))
	return r

func rede(z: Zustand, wer: String, wahl: Array = []) -> Dictionary: return spiele(z, Geschichte.gespraech(wer, z), wahl)

## nimmt die Probe von [wer] an (das Angebot steht vorn im Gespräch)
func nimm_an(z: Zustand, wer: String) -> Dictionary: return rede(z, wer, [ja])

func verbinde(z: Zustand, hw: BrsHeld, verwundet := true) -> void:
	var vb := String(Katalog.laden("Osric")[0])
	z.dazu(vb, 1)
	hw.leben = 1 if verwundet else hw.max_leben()
	Menue.verband(z, hw, vb)
	if z.anzahl(vb) > 0: z.weg(vb, z.anzahl(vb))

## erfüllt die angenommene Probe von [wer] auf dem Weg des Spiels
func erfuelle(z: Zustand, wer: String) -> void:
	var hw := held(z)
	match wer:
		"morwen": z.dazu(String(job(wer)["ding"]), menge(wer) - z.anzahl(String(job(wer)["ding"])))
		"osric":
			for i in menge(wer): verbinde(z, hw)
		"thessa":
			z.dazu("wolf_pelt", menge(wer))
			Laden.new().verkaufe(z, hw, "wolf_pelt", menge(wer))

func texte(k: Node) -> Array:
	# Stil.txt setzt geschützte Leerzeichen (kein Umbruch nach kurzen Wörtern); verglichen wird mit gewöhnlichen
	return k.find_children("*", "Label", true, false).map(func(l: Node) -> String: return (l as Label).text.replace("\u00a0", " "))

func aufgabenbuch(z: Zustand, ebene: Node, erledigt := false) -> Array:
	var m := Menue.new(held(z), z)
	ebene.add_child(m)
	m.reiter = "chronik"
	m.erledigt_auf = erledigt
	m.baue()
	await process_frame
	var t := texte(m)
	m.free()
	return t

func lies_quelle() -> void:
	var basis := ProjectSettings.globalize_path("res://")
	for zl0: String in FileAccess.get_file_as_string(basis.path_join(QUELLE)).split("\n"):
		var zl := zl0.strip_edges()
		if not zl.begins_with("`[k1r.bw."): continue
		var rest := zl.substr(zl.find("` ") + 2)
		var i := rest.find(" / EN: ")
		q[zl.get_slice("`", 1).trim_prefix("[").trim_suffix("]")] = [rest.substr(0, i), rest.substr(i + 7)]

func ende() -> void:
	print("BEWAEHRUNGAUSSERHALB %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

func _initialize() -> void: _lauf.call_deferred()

func _lauf() -> void:
	Sprache.lade()
	Sprache.setze("de")
	lies_quelle()
	ja = String(Lehrmeister.text("447.4.wahl.ja")["de"])
	nein = String(Lehrmeister.text("447.4.wahl.nein")["de"])
	d0 = int(BrsFertigkeit.decken()[0])
	d1 = int(BrsFertigkeit.decken()[1])
	var ebene := CanvasLayer.new()
	root.add_child(ebene)
	gleich("Zeilen der Proben in der Quelle", q.size(), 18)

	# ------------------------------------------------------------------ 1 Angebot erst an der Decke, mit beiden Knöpfen
	for wer: String in PERSONEN:
		var f := String(FERT[wer])
		var z := neu({f: d0 - 1})
		var r := rede(z, wer)
		pruefe(not r["zeilen"].is_empty(), "%s spricht (Wächter)" % wer)
		pruefe(not (r["wahlen"] as Array).any(func(w: Array) -> bool: return w.has(ja)) and not (r["zeilen"] as Array).has(satz(wer, "angebot")), "1 %s: unter der Decke kein Angebot (Wächter)" % wer)
		z = neu({f: d0})
		r = rede(z, wer)
		gleich("1 %s: an der Decke steht das Angebot vorn" % wer, r["zeilen"][0] if not r["zeilen"].is_empty() else "", satz(wer, "angebot"))
		gleich("1 %s: Knöpfe unter dem Angebot" % wer, r["wahlen"][0] if not r["wahlen"].is_empty() else [], [ja, nein])

	# ------------------------------------------------------------------ 14 Osrics Heilkunde zählt für seine Einladung (Wächter)
	var ew := int(Lehrmeister.w()["einladung_wert"])
	pruefe(Lehrmeister.schwelle(neu({"Heilkunde": ew, "Heilmagie": ew}), "osric"), "14 Heilkunde und Heilmagie beim Wert der Einladung: Osric lädt ein (Wächter)")

	# ------------------------------------------------------------------ was der Bau bringen muss; fehlt etwas, endet der Test hier
	var fehlt: Array = []
	for wer: String in PERSONEN:
		if job(wer).is_empty(): fehlt.append("texte.json „auftraege“: Probe bei %s (Kennzeichen „probe“)" % wer)
		elif daten(wer).is_empty(): fehlt.append("werte.json „lehrmeister“ „bewaehrung“: Eintrag für %s" % wer)
	for p: Array in [["res://skripte/auftraege.gd", "probe_bestanden"], ["res://skripte/auftraege.gd", "zaehle"], ["res://skripte/zustand.gd", "probe_bestanden"],
			["res://regeln/brs_fertigkeit.gd", "probe_bestanden"], ["res://regeln/lehrmeister.gd", "bewaehrung"], ["res://skripte/spiel.gd", "probe_bestanden"]]:
		if not hat(String(p[0]), String(p[1])): fehlt.append("%s: Funktion %s" % [String(p[0]).get_file(), p[1]])
	for x: String in fehlt: pruefe(false, "fehlt: " + x)
	if not fehlt.is_empty():
		ende()
		return

	# ------------------------------------------------------------------ 17 Wortlaut aus der Quelle, Mengen in Text und Daten gleich
	var zahl := RegEx.new()
	zahl.compile("\\d+")
	var wl: Dictionary = Lehrmeister.wortlaute()
	for wer: String in PERSONEN:
		var j := job(wer)
		gleich("17 %s: Fertigkeit in den Daten" % wer, String(daten(wer).get("fertigkeit", "")), String(FERT[wer]))
		for paar: Array in [["titel", j["titel"]], ["buch", j["aushang"]], ["bringen", j["bringen"]], ["dank", j["dank"]]]:
			var m := "k1r.bw.%s.%s" % [wer, paar[0]]
			gleich("17 [%s] deutsch" % m, String(paar[1]["de"]), String(q[m][0]))
			gleich("17 [%s] englisch" % m, String(paar[1]["en"]), String(q[m][1]))
		for stelle: String in ["angebot", "ja"]:
			var m := "k1r.bw.%s.%s" % [wer, stelle]
			var t := Lehrmeister.text(m)
			gleich("17 [%s] deutsch" % m, String(t["de"]), String(q[m][0]))
			gleich("17 [%s] englisch" % m, String(t["en"]), String(q[m][1]))
		for stelle: String in ["angebot", "buch", "bringen"]:
			for sprache in 2:
				var tr := zahl.search(String(q["k1r.bw.%s.%s" % [wer, stelle]][sprache]))
				pruefe(tr != null and int(tr.get_string()) == menge(wer), "17 %s: Menge im Text „%s“ gleich der in den Daten (%d)" % [wer, stelle, menge(wer)])
		pruefe(not j.has("lohn") and not j.has("anzahl") and int(j["gold"]) == 0 and (j["gaben"] as Array).is_empty(), "17 %s: Eintrag ohne Lohn und Menge, Gold 0, keine Gaben" % wer)
		pruefe(j.has("ding") == (wer == "morwen"), "17 %s: Ding nur bei Morwen" % wer)
	var alle_j: Array = Auftraege.alle()
	pruefe(alle_j.slice(alle_j.size() - 3).all(func(j: Dictionary) -> bool: return bool(j.get("probe", false))) and not bool(alle_j[0].get("probe", false)), "17 die drei Proben stehen am Ende der Liste")

	# ------------------------------------------------------------------ 2 nie zwei Fragen im selben Gespräch, der Pfad zuerst
	var pfad_knopf := String(Lehrmeister.text("447.4.wahl.pfad")["de"])
	for wer: String in ["morwen", "osric"]:
		var p := Lehrmeister.person(wer)
		var werte := {String(FERT[wer]): d0}
		for k: String in (p.get("einladung_zaehlt", p.get("kernfertigkeiten", [])) as Array):
			if k != String(FERT[wer]): werte[k] = ew
		var ang := satz(wer, "angebot")
		var titel := String(job(wer)["titel"]["de"])
		var z := neu(werte)
		pruefe(Lehrmeister.schwelle(z, wer), "2 %s: Schwelle der Einladung erreicht" % wer)
		var r := rede(z, wer, [nein])
		pruefe((r["marken"] as Array).has(Lehrmeister.marke(wer, "frage")) and not (r["zeilen"] as Array).has(ang), "2 %s: offene Einladung, das Gespräch enthält nur die Frage zum Pfad" % wer)
		r = rede(z, wer, [nein])
		pruefe((r["marken"] as Array).has(Lehrmeister.marke(wer, "nachfrage")) and not (r["zeilen"] as Array).has(ang), "2 %s: offene Nachfrage, das Gespräch enthält nur die Frage zum Pfad" % wer)
		pruefe(not (r["wahlen"] as Array).any(func(w: Array) -> bool: return w.has(titel)), "2 %s: bei offener Nachfrage auch kein Knopf der Probe" % wer)
		r = rede(z, wer, [nein])
		gleich("2 %s: im nächsten Gespräch kommt das Angebot" % wer, r["zeilen"][0], ang)
		r = rede(z, wer)
		var beide: Array = (r["wahlen"] as Array).filter(func(w: Array) -> bool: return w.has(pfad_knopf))
		pruefe(beide.size() == 1 and (beide[0] as Array).has(titel) and (beide[0] as Array).find(pfad_knopf) < (beide[0] as Array).find(titel), "2 %s: beide bleibenden Knöpfe unter der ersten Zeile, der zum Pfad zuerst (%s)" % [wer, r["wahlen"]])
		z = neu(werte)
		r = rede(z, wer, [ja])
		pruefe(z.has(Lehrmeister.anwaerter(Lehrmeister.pfad(wer))) and not (r["zeilen"] as Array).has(ang), "2 %s: Einladung mit Ja, kein Angebot im selben Gespräch" % wer)
		r = rede(z, wer)
		pruefe((r["zeilen"] as Array).has(ang), "2 %s: nach dem Ja zum Pfad kommt das Angebot im nächsten Gespräch" % wer)

	# ------------------------------------------------------------------ 3 nach „Noch nicht.“
	for wer: String in PERSONEN:
		var z := neu({String(FERT[wer]): d0})
		var ang := satz(wer, "angebot")
		var titel := String(job(wer)["titel"]["de"])
		var worte: Array = (wl[Lehrmeister.marke(wer, "nein")] as Array).map(func(t: Array) -> String: return String(t[0]).replace("{name}", "Tom"))
		var r := rede(z, wer, [nein])
		gleich("3 %s: auf „Noch nicht.“ der erste Wortlaut" % wer, r["zeilen"][1], worte[0])
		pruefe(not Auftraege.angenommen(z, job(wer)), "3 %s: nicht angenommen" % wer)
		r = rede(z, wer)
		pruefe(not (r["zeilen"] as Array).has(ang), "3 %s: fragt im nächsten Gespräch nicht von selbst" % wer)
		pruefe(not r["wahlen"].is_empty() and (r["wahlen"][0] as Array).has(titel), "3 %s: der Knopf trägt den Titel der Probe (%s)" % [wer, r["wahlen"]])
		var gesehen := {}
		var letzter := 0
		for runde in 14:
			r = rede(z, wer, [titel, nein])
			var i: int = (r["zeilen"] as Array).find(ang)
			pruefe(i == 1 and r["wahlen"].size() > 1 and r["wahlen"][1] == [ja, nein], "3 %s: nach dem Druck steht das Angebot unverändert da, mit beiden Knöpfen" % wer)
			if i < 0: break
			var nr := worte.find(String(r["zeilen"][i + 1]))
			pruefe(nr >= 0 and nr != letzter, "3 %s: Runde %d, Wortlaut %d nach %d" % [wer, runde, nr, letzter])
			if runde == 0: pruefe(nr > 0, "3 %s: auf das zweite „Noch nicht.“ folgt Wortlaut 2 oder 3" % wer)
			gesehen[nr] = true
			letzter = nr
		pruefe(gesehen.has(1) and gesehen.has(2), "3 %s: die Wortlaute 2 und 3 kommen vor (%s)" % [wer, gesehen.keys()])

	# ------------------------------------------------------------------ 4 nach „Ja.“: Aufgabenbuch, nicht am Brett
	for wer: String in PERSONEN:
		var j := job(wer)
		var z := neu({String(FERT[wer]): d0})
		Auftraege.lies(z)
		pruefe(not Auftraege.frisch(z) and not Auftraege.am_brett(z).has(j), "4 %s: hängt nicht am Brett, kein neuer Aushang" % wer)
		var r := nimm_an(z, wer)
		gleich("4 %s: Zeile nach „Ja.“" % wer, r["zeilen"][1], satz(wer, "ja"))
		pruefe(Auftraege.angenommen(z, j) and Auftraege.getragen(z).has(j), "4 %s: angenommen" % wer)
		pruefe(not Auftraege.frisch(z) and not Auftraege.am_brett(z).has(j), "4 %s: auch angenommen nicht am Brett" % wer)
		pruefe(not (rede(z, wer)["zeilen"] as Array).has(satz(wer, "angebot")), "4 %s: angenommen, kein Angebot mehr" % wer)
		var hw := held(z)
		if wer == "osric":
			for i in 3: verbinde(z, hw)
		if wer == "thessa":
			z.dazu("wolf_pelt", 3)
			Laden.new().verkaufe(z, hw, "wolf_pelt", 3)
		var t: Array = await aufgabenbuch(z, ebene)
		pruefe(t.has(String(j["titel"]["de"])) and t.has(String(j["aushang"]["de"])), "4 %s: Titel und Text im Aufgabenbuch" % wer)
		var soll := "0 von %d · %s" % [menge(wer), Laden.name(String(j["ding"]))] if wer == "morwen" else "3 von %d" % menge(wer)
		pruefe(t.has(soll), "4 %s: Stand „%s“ (%s)" % [wer, soll, t.filter(func(x: String) -> bool: return x.contains(" von "))])
		pruefe(not t.any(func(x: String) -> bool: return x.begins_with("Lohn: ")), "4 %s: keine Zeile „Lohn“" % wer)

	# ------------------------------------------------------------------ 5 Morwen: Kräuter von vorher zählen, sie werden genommen
	var kraut := String(job("morwen")["ding"])
	var zm := neu({"Kräutersammeln": d0})
	zm.dazu(kraut, menge("morwen") - 1)
	nimm_an(zm, "morwen")
	gleich("5 Kräuter von vorher zählen", stand(zm, "morwen"), menge("morwen") - 1)
	pruefe(Auftraege.abgabe(zm, "morwen").is_empty(), "5 mit einem Kraut zu wenig keine Abgabe")
	zm.dazu(kraut, 3)
	gleich("5 der Stand endet bei der Menge", stand(zm, "morwen"), menge("morwen"))
	var ab_m := Auftraege.abgabe(zm, "morwen")
	pruefe(not ab_m.is_empty(), "5 mit der vollen Menge Abgabe")
	spiele(zm, ab_m)
	gleich("5 nach der Abgabe fehlen die Kräuter der Aufgabe", zm.anzahl(kraut), 2)

	# ------------------------------------------------------------------ 6 Osric: Verbände ab der Annahme, nur angelegte
	var zo := neu({"Heilkunde": d0})
	var ho := held(zo)
	rede(zo, "osric", [nein])
	for i in 2: verbinde(zo, ho)
	nimm_an_knopf(zo, "osric")
	gleich("6 Verbände vor der Annahme zählen nicht", stand(zo, "osric"), 0)
	verbinde(zo, ho, false)
	gleich("6 ein Verband bei vollem Leben ohne Blutung zählt nicht", stand(zo, "osric"), 0)
	for i in menge("osric") - 1: verbinde(zo, ho)
	pruefe(Auftraege.abgabe(zo, "osric").is_empty(), "6 mit einem Verband zu wenig keine Abgabe")
	verbinde(zo, ho)
	pruefe(not Auftraege.abgabe(zo, "osric").is_empty(), "6 nach dem letzten Verband Abgabe")
	for i in 3: verbinde(zo, ho)
	gleich("6 der Stand endet bei der Menge", stand(zo, "osric"), menge("osric"))

	# ------------------------------------------------------------------ 7 Thessa: je Stück, bei jedem Händler
	var zt := neu({"Handeln": d0})
	var ht := held(zt)
	var lt := Laden.new()
	nimm_an(zt, "thessa")
	zt.dazu("wolf_pelt", 4)
	lt.verkaufe(zt, ht, "wolf_pelt", 4)
	gleich("7 ein Stapel von vier zählt vier", stand(zt, "thessa"), 4)
	zt.dazu("boar_tusk", 2)
	var alt_stueck := {"base": String(Laden.ware(zt, ht).filter(func(g: Dictionary) -> bool: return String(g["base"]) != "torch")[0]["base"]), "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}
	var st := zt.ausruestung_dazu(alt_stueck)
	lt.verkaufe_alle(zt, ht, ["d:boar_tusk", "g:%d" % int(st["uid"])])
	gleich("7 „alles verkaufen“ zählt je Stück (zwei Hauer, ein Stück Ausrüstung)", stand(zt, "thessa"), 7)
	zt.dazu("raw_meat", 2)
	Rast.fleisch_verkaufen(zt, ht)
	gleich("7 Rowenas Fleischkauf zählt", stand(zt, "thessa"), 9)
	zt.ausruestung_dazu(alt_stueck)
	zt.ausruestung_dazu(alt_stueck)
	lt.verkaufe_gewoehnliches(zt, ht)
	gleich("7 „Gewöhnliche verkaufen“ zählt je Stück, der Stand endet bei der Menge", stand(zt, "thessa"), menge("thessa"))
	pruefe(not Auftraege.abgabe(zt, "thessa").is_empty(), "7 erfüllt: Abgabe")

	# ------------------------------------------------------------------ 8 Thessa: Gekauftes zählt nicht
	var ware := String(Katalog.laden("Thessa")[0])
	# 3 kaufen, 3 verkaufen: 0
	var z8 := neu({"Handeln": d0})
	var h8 := held(z8)
	var l8 := Laden.new()
	nimm_an(z8, "thessa")
	l8.kaufe(z8, h8, ware, 3)
	l8.verkaufe(z8, h8, ware, 3)
	gleich("8 3 kaufen, 3 verkaufen", stand(z8, "thessa"), 0)
	# ein Fell verkaufen, zurückkaufen, wieder verkaufen: 1
	z8.dazu("wolf_pelt", 1)
	l8.verkaufe(z8, h8, "wolf_pelt", 1)
	l8.zurueck(z8, 0)
	l8.verkaufe(z8, h8, "wolf_pelt", 1)
	gleich("8 ein Fell verkaufen, zurückkaufen, wieder verkaufen", stand(z8, "thessa"), 1)
	# 5 kaufen, 10 Felle verkaufen: 10 (hier schon 1)
	z8 = neu({"Handeln": d0})
	nimm_an(z8, "thessa")
	l8.kaufe(z8, h8, ware, 5)
	z8.dazu("wolf_pelt", menge("thessa"))
	l8.verkaufe(z8, h8, "wolf_pelt", menge("thessa"))
	gleich("8 5 kaufen, Felle in voller Menge verkaufen", stand(z8, "thessa"), menge("thessa"))
	# an der Decke kaufen, dann annehmen, dann verkaufen: 0
	z8 = neu({"Handeln": d0})
	l8.kaufe(z8, h8, ware, 10)
	nimm_an(z8, "thessa")
	l8.verkaufe(z8, h8, ware, 10)
	gleich("8 an der Decke 10 kaufen, annehmen, 10 verkaufen", stand(z8, "thessa"), 0)
	# unter der Decke kaufen, später an der Decke annehmen und verkaufen: zählt
	z8 = neu({"Handeln": d0 - 4})
	l8.kaufe(z8, h8, ware, 10)
	pruefe(wert(z8, "Handeln") < d0, "8 der Kauf unter der Decke hebt Handeln nicht an die Decke")
	z8.fert["werte"]["Handeln"] = d0
	nimm_an(z8, "thessa")
	l8.verkaufe(z8, h8, ware, 10)
	gleich("8 unter der Decke 10 kaufen, später annehmen und verkaufen", stand(z8, "thessa"), 10)
	# der Kauf, mit dem die Decke erreicht wird, ist schon gemerkt
	z8 = neu({"Handeln": d0 - 1})
	z8.fert["uebung"]["Handeln"] = BrsFertigkeit.bedarf(d0 - 1)
	l8.kaufe(z8, h8, ware, 2)
	gleich("8 der Kauf hebt Handeln an die Decke", wert(z8, "Handeln"), d0)
	nimm_an(z8, "thessa")
	l8.verkaufe(z8, h8, ware, 2)
	gleich("8 der Kauf, mit dem die Decke erreicht wird, zählt nicht", stand(z8, "thessa"), 0)
	# 3 kaufen, 2 verbrauchen, 1 verkaufen: 0; danach ist nichts mehr gemerkt
	z8 = neu({"Handeln": d0})
	nimm_an(z8, "thessa")
	l8.kaufe(z8, h8, ware, 3)
	z8.weg(ware, 2)
	l8.verkaufe(z8, h8, ware, 1)
	gleich("8 3 kaufen, 2 verbrauchen, 1 verkaufen", stand(z8, "thessa"), 0)
	z8.dazu(ware, 1)
	l8.verkaufe(z8, h8, ware, 1)
	gleich("8 danach ist nichts mehr gemerkt: ein erbeutetes Stück zählt", stand(z8, "thessa"), 1)
	# 3 kaufen, alle 3 verbrauchen, später 3 erbeuten und verkaufen: 3
	z8 = neu({"Handeln": d0})
	nimm_an(z8, "thessa")
	l8.kaufe(z8, h8, ware, 3)
	z8.weg(ware, 3)
	z8.dazu(ware, 3)
	l8.verkaufe(z8, h8, ware, 3)
	gleich("8 3 kaufen, 3 verbrauchen, 3 erbeuten und verkaufen", stand(z8, "thessa"), 3)
	# gekaufte und erbeutete im selben Stapel: der Verkauf verbraucht zuerst die Merkzahl
	z8 = neu({"Handeln": d0})
	nimm_an(z8, "thessa")
	l8.kaufe(z8, h8, ware, 3)
	z8.dazu(ware, 2)
	l8.verkaufe(z8, h8, ware, 2)
	gleich("8 3 gekauft, 2 erbeutet, 2 verkaufen", stand(z8, "thessa"), 0)
	l8.verkaufe_alle(z8, h8, ["d:" + ware])
	gleich("8 der Rest des Stapels (1 gekauft, 2 erbeutet) auf einmal", stand(z8, "thessa"), 2)
	# einen Trank brauen und verkaufen: 1
	z8 = neu({"Handeln": d0})
	nimm_an(z8, "thessa")
	var rz: Dictionary = Laden.rezepte()[0]
	for id: String in rz["zutaten"]: z8.dazu(id, int(rz["zutaten"][id]))
	Laden.new([], true).braue(z8, h8, rz, 1.0)
	l8.verkaufe(z8, h8, String(rz["ergebnis"]), 1)
	gleich("8 einen Trank brauen und verkaufen", stand(z8, "thessa"), 1)
	# ein Stück kaufen und wieder verkaufen: 0; das alte Stück derselben Art: 1
	var altes := z8.ausruestung_dazu(alt_stueck)
	var im_laden: Dictionary = Laden.ware(z8, h8).filter(func(g: Dictionary) -> bool: return String(g["base"]) == String(alt_stueck["base"]))[0]
	l8.kaufe_ausruestung(z8, h8, im_laden)
	var gekauft: Dictionary = z8.beutel[z8.beutel.size() - 1]
	pruefe(int(gekauft["uid"]) != int(altes["uid"]), "8 das gekaufte Stück hat eine eigene Kennung")
	l8.verkaufe_ausruestung(z8, h8, z8.beutel.find(gekauft))
	gleich("8 ein Stück kaufen und wieder verkaufen", stand(z8, "thessa"), 1)
	l8.zurueck(z8, 0)
	l8.verkaufe_ausruestung(z8, h8, z8.beutel.find(gekauft))
	gleich("8 das gekaufte Stück zurückkaufen und wieder verkaufen", stand(z8, "thessa"), 1)
	l8.verkaufe_ausruestung(z8, h8, z8.beutel.find(altes))
	gleich("8 das alte Stück derselben Art verkaufen", stand(z8, "thessa"), 2)
	l8.kaufe(z8, h8, ware, 4)
	gleich("8 der Zähler sinkt nie", stand(z8, "thessa"), 2)

	# ------------------------------------------------------------------ 9, 10, 11, 13 Abgabe: Decke, Erfahrung, Notiz, Ruf
	var e: Dictionary = BrsHeld.lade()["erfahrung"]
	var stufen: Array = Ansehen.w().get("stufen", [])
	var sys_q := ""
	for zl0: String in FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join(QUELLE_SYS)).split("\n"):
		if zl0.begins_with("`[k1r.probe.bestanden]`"): sys_q = zl0.strip_edges().trim_prefix("`[k1r.probe.bestanden]` ")
	pruefe(sys_q.contains("{weg}") and sys_q.contains(" / EN: "), "10 Systemzeile in der Quelle")
	for wer: String in PERSONEN:
		var f := String(FERT[wer])
		var j := job(wer)
		pruefe(Ansehen.gilt(wer), "13 %s hat einen Ruf" % wer)
		for sprache: String in ["de", "en"]:
			for puffer: bool in [false, true]:
				Sprache.setze("de")
				var z := neu({f: d0})
				z.setze("met_" + wer)
				var vor_ruf := Ansehen.stufe(z, wer)
				gleich("13 %s vorher" % wer, vor_ruf, String(stufen[0]))
				nimm_an(z, wer)
				erfuelle(z, wer)
				z.fert["uebung"][f] = float(BrsFertigkeit.u()["puffer_uebung"]) if puffer else 0.0
				pruefe(Ruf.neu(z, wer), "9 %s: erfüllt, über der Person steht das Ausrufezeichen" % wer)
				var ab := Auftraege.abgabe(z, wer)
				pruefe(not ab.is_empty() and not ab.any(func(c: Dictionary) -> bool: return String(c["art"]) == "kurz"), "9 %s: Abgabe ersetzt das Gespräch, ohne eigenes „kurz“" % wer)
				var gold := z.gold
				var stuecke := z.beutel.size()
				var taschen := z.taschen.duplicate()
				if j.has("ding"): taschen.erase(String(j["ding"]))   # genau die Menge der Aufgabe war in der Tasche, sie wird genommen
				var ep_vor := float(z.stufe_brs()["ep"])
				var soll: Dictionary = z.stufe_brs().duplicate(true)
				var probe_ep := float(Brs.gib_erfahrung(soll, float(e["probe_erfahrung_je_heldenstufe"]) * int(soll["stufe"]), "probe")["gegeben"])
				var soll_f: Dictionary = z.fert.duplicate(true)
				soll_f["decke"][f] = d1
				BrsFertigkeit.steige(soll_f, soll, f)
				Sprache.setze(sprache)
				var r := spiele(z, ab)
				Sprache.setze("de")
				gleich("9 %s: Zeilen der Abgabe" % wer, r["zeilen"], [satz(wer, "bringen"), satz(wer, "dank")])
				gleich("10 %s: Decke nach der Abgabe" % wer, BrsFertigkeit.decke(z.fert, f), d1)
				gleich("10 %s: Wert nach der Abgabe (Puffer %s)" % [wer, puffer], wert(z, f), BrsFertigkeit.wert(soll_f, f))
				pruefe((wert(z, f) > d0) == puffer, "10 %s: mit Puffer steigt die Fertigkeit über die Decke (%d)" % [wer, wert(z, f)])
				pruefe(nah(float(z.stufe_brs()["ep"]), float(soll["ep"])), "10 %s: Erfahrung %.1f statt %.1f" % [wer, float(z.stufe_brs()["ep"]), float(soll["ep"])])
				if not puffer: pruefe(nah(float(z.stufe_brs()["ep"]) - ep_vor, float(e["probe_erfahrung_je_heldenstufe"]) * z.stufe()) and nah(probe_ep, float(z.stufe_brs()["ep"]) - ep_vor), "10 %s: Erfahrung gleich Wert aus den Daten mal Heldenstufe" % wer)
				pruefe(z.gold == gold and z.beutel.size() == stuecke and z.taschen == taschen, "10 %s: kein Gold, kein Gegenstand" % wer)
				pruefe(Auftraege.erledigt(z, j) and not Auftraege.angenommen(z, j), "10 %s: erledigt" % wer)
				gleich("13 %s nachher" % wer, Ansehen.stufe(z, wer), String(stufen[1]))
				# 11 eine Notiz: Ruf, Systemzeile, dazu der Aufstieg der Fertigkeit
				gleich("11 %s: Zahl der Notizen" % wer, r["notizen"].size(), 1)
				var zeilen: PackedStringArray = String(r["notizen"][0]).split("\n") if not r["notizen"].is_empty() else PackedStringArray()
				var name_wer := String(Geschichte.ruf_wer(wer)[sprache])
				var f_name := f if sprache == "de" else String(ErschaffungBrs.FERT[f])
				var soll_z: Array = [("Ruf bei %s ↑" if sprache == "de" else "Reputation with %s ↑") % name_wer,
					sys_q.get_slice(" / EN: ", 0 if sprache == "de" else 1).replace("{weg}", f_name)]
				if puffer: soll_z.append("%s ↑ %d" % [f_name, wert(z, f)])
				gleich("11 %s: Notiz (%s, Puffer %s)" % [wer, sprache, puffer], Array(zeilen), soll_z)
				pruefe(name_wer != "", "13 %s: die Ruf-Meldung nennt den Namen" % wer)
				# danach: kein Angebot, kein Knopf, die Liste „Erledigt“
				var danach := rede(z, wer)
				pruefe(not (danach["zeilen"] as Array).has(satz(wer, "angebot")) and not (danach["wahlen"] as Array).any(func(w: Array) -> bool: return w.has(String(j["titel"]["de"]))), "10 %s: nach der Abgabe kein Angebot und kein Knopf" % wer)
				if sprache == "de" and puffer:
					var t: Array = await aufgabenbuch(z, ebene, true)
					pruefe(t.has("✓ %s · %s" % [j["titel"]["de"], j["geber_name"]["de"]]), "10 %s: steht unter „Erledigt“" % wer)
					pruefe(not BrsFertigkeit.probe_offen(z.fert, f), "10 %s: keine Probe mehr offen" % wer)
	gleich("10 Systemzeile deutsch mit Fertigkeit", sys_q.get_slice(" / EN: ", 0).replace("{weg}", "Kräutersammeln"), "Bewährungsprobe bestanden: Kräutersammeln.")
	gleich("10 Systemzeile englisch mit Fertigkeit", sys_q.get_slice(" / EN: ", 1).replace("{weg}", String(ErschaffungBrs.FERT["Kräutersammeln"])), "Proving passed: Foraging.")

	# ------------------------------------------------------------------ 13 Ruf: Osric ohne Nachlass und Gruß; zweite Stufe bei Morwen, Thessa
	var z13 := neu({"Heilkunde": d0})
	var vor_marken: Array = rede(z13, "osric")["marken"]
	z13.setze("job_%s_done" % job("osric")["id"])
	gleich("13 Osric nach der Probe", Ansehen.stufe(z13, "osric"), String(stufen[1]))
	var g13 := Geschichte.gespraech("osric", z13)
	pruefe(not (spiele(z13, g13)["marken"] as Array).any(func(m: String) -> bool: return m.begins_with("447.4.ruf.")), "13 Osric: kein Ruf-Gruß")
	var laeden: Array = []
	for c: Dictionary in g13:
		if String(c["art"]) == "knopf": laeden.append_array((c.get("dann", []) as Array).filter(func(x: Dictionary) -> bool: return String(x["art"]) == "laden"))
	pruefe(laeden.size() == 1 and nah(Ansehen.rabatt(z13, String(laeden[0].get("wer", ""))), 0.0), "13 Osric: sein Laden ohne Nachlass")
	pruefe(not vor_marken.is_empty(), "13 Osric spricht")
	var rab: Dictionary = Ansehen.w().get("rabatt", {})
	for paar: Array in [["morwen", "glands"], ["thessa", "pelts"]]:
		var wer := String(paar[0])
		var z := neu({String(FERT[wer]): d0})
		var hw := held(z)
		var ding := String(Katalog.laden("Morwen" if wer == "morwen" else "Thessa")[0])
		var verkauf := Laden.verkaufspreis(hw, ding)
		z.setze("job_%s_done" % paar[1])
		gleich("13 %s: nur der Auftrag vom Brett" % wer, Ansehen.stufe(z, wer), String(stufen[1]))
		var z_nur := neu({String(FERT[wer]): d0})
		z_nur.setze("job_%s_done" % job(wer)["id"])
		gleich("13 %s: nur die Probe" % wer, Ansehen.stufe(z_nur, wer), String(stufen[1]))
		pruefe(nah(Ansehen.rabatt(z_nur, wer), float(rab[stufen[1]])), "13 %s: mit einem von beiden der Nachlass der zweiten Stufe" % wer)
		var einer := Laden.kaufpreis(hw, ding, Ansehen.rabatt(z, wer))
		z.setze("job_%s_done" % job(wer)["id"])
		gleich("13 %s: Auftrag vom Brett und Probe" % wer, Ansehen.stufe(z, wer), String(stufen[2]))
		pruefe(nah(Ansehen.rabatt(z, wer), float(rab[stufen[2]])) and float(rab[stufen[2]]) > float(rab[stufen[1]]), "13 %s: Nachlass der dritten Stufe" % wer)
		gleich("13 %s: Kaufpreis mit beiden" % wer, Laden.kaufpreis(hw, ding, Ansehen.rabatt(z, wer)), Laden.buy_price(hw, Laden.preis(ding), float(rab[stufen[2]])))
		pruefe(Laden.kaufpreis(hw, ding, Ansehen.rabatt(z, wer)) <= einer, "13 %s: mit beiden nicht teurer als mit einem" % wer)
		gleich("13 %s: Verkaufspreis unverändert" % wer, Laden.verkaufspreis(hw, ding), verkauf)

	# ------------------------------------------------------------------ 12 Stufenaufstieg durch die Probe gilt sofort
	var sp: Variant = (load("res://skripte/spiel.gd") as GDScript).new()
	var z12 := neu({"Heilkunde": d0})
	z12.brs_stufe["ep"] = Brs.bedarf(1) - 1.0
	sp.zustand = z12
	sp.karte = Karte.lade("forest")
	gleich("12 Stufe des Helden vorher", sp.held_werte().stufe, 1)
	nimm_an(z12, "osric")
	erfuelle(z12, "osric")
	var bef12: Array = Auftraege.abgabe(z12, "osric").filter(func(c: Dictionary) -> bool: return String(c["art"]) == "probe_bestanden")
	gleich("12 Befehl „probe_bestanden“ in der Abgabe", bef12.size(), 1)
	if bef12.size() == 1:
		var notiz := String(sp.call("probe_bestanden", bef12[0]))
		pruefe(z12.stufe() == 2 and sp.held_werte().stufe == 2, "12 die neue Stufe gilt sofort (Stand %d, Held %d)" % [z12.stufe(), sp.held_werte().stufe])
		pruefe(notiz.contains("Bewährungsprobe bestanden: Heilkunde."), "12 das Spiel gibt die Notiz (%s)" % notiz.replace("\n", " | "))
	sp.free()

	# ------------------------------------------------------------------ 15 Speichern und Laden mitten in der Aufgabe
	var z15 := neu({"Handeln": d0})
	var h15 := held(z15)
	var l15 := Laden.new()
	nimm_an(z15, "thessa")
	z15.dazu("wolf_pelt", 4)
	l15.verkaufe(z15, h15, "wolf_pelt", 3)
	l15.kaufe(z15, h15, ware, 2)
	l15.kaufe_ausruestung(z15, h15, Laden.ware(z15, h15).filter(func(g: Dictionary) -> bool: return String(g["base"]) != "torch")[0])
	var uid15 := int(z15.beutel[z15.beutel.size() - 1]["uid"])
	var geladen := Zustand.aus_daten(JSON.parse_string(JSON.stringify(z15.als_daten())))
	var hg := held(geladen)
	gleich("15 der Zähler bleibt", stand(geladen, "thessa"), 3)
	l15.verkaufe(geladen, hg, ware, 2)
	gleich("15 die Merkzahl bleibt: Gekauftes zählt nach dem Laden nicht", stand(geladen, "thessa"), 3)
	var i15 := -1
	for i in geladen.beutel.size():
		if int(geladen.beutel[i]["uid"]) == uid15: i15 = i
	l15.verkaufe_ausruestung(geladen, hg, i15)
	gleich("15 ein gekauftes Stück, speichern, laden, verkaufen", stand(geladen, "thessa"), 3)
	l15.verkaufe(geladen, hg, "wolf_pelt", 1)
	gleich("15 Erbeutetes zählt nach dem Laden", stand(geladen, "thessa"), 4)
	var alt := neu({"Handeln": d0}).als_daten()
	(alt["flaggen"] as Array).append("job_%s" % job("thessa")["id"])
	var z_alt := Zustand.aus_daten(JSON.parse_string(JSON.stringify(alt)))
	gleich("15 ein Spielstand von vorher lädt, der Zähler ohne Schlüssel gilt als 0", stand(z_alt, "thessa"), 0)
	pruefe(Zustand.aus_daten({"name": "Alt"}).name == "Alt", "15 ein Spielstand ohne Fertigkeiten lädt")

	# ------------------------------------------------------------------ 16 Testmodus: Lage mit einem Auftrag ohne Ding
	var z16 := neu({"Heilkunde": d0})
	Testmodus.lage_auftraege({"auftrag": String(job("osric")["id"])}, z16)
	pruefe(Auftraege.angenommen(z16, job("osric")) and stand(z16, "osric") == 0, "16 Lage mit Osrics Probe: angenommen, Stand 0")

	# ------------------------------------------------------------------ Karte: Marken bei Morwen mit Brett-Auftrag und Probe (nur Auskunft)
	var zk := neu({"Kräutersammeln": d0})
	for f: String in ["met_morwen", "job_glands", "job_%s" % job("morwen")["id"]]: zk.setze(f)
	var kr := Kartenreiter.new(zk, {"karte": String(Kartenreiter._karten().keys()[0]), "x": 1, "y": 1}, 600.0, Callable())
	var marken: Array = kr.alle_zeichen().filter(func(m: Dictionary) -> bool: return String(m.get("wer", "")) == "morwen")
	print("AUSKUNFT Karte, Morwen mit Brett-Auftrag und Probe: %d Marken: %s" % [marken.size(), marken.map(func(m: Dictionary) -> String: return "%s „%s“" % [m["art"], String(m["text"]["de"]).replace("\n", " | ")])])
	kr.free()
	ende()

## nimmt die Probe über den bleibenden Knopf an (nach einem „Noch nicht.“)
func nimm_an_knopf(z: Zustand, wer: String) -> void:
	rede(z, wer, [String(job(wer)["titel"]["de"]), ja])

extends SceneTree
# K1-156: der Auszug aus dem laufenden Spiel (skripte/spielauszug.gd). Drei Helden (neu, mitten im Kapitel, Kapitel geschafft), deutsch
# und englisch. Der Name des Helden kommt nirgends hinein: ein eigener Name steht nicht im Text, und der Text bleibt Zeichen für Zeichen
# gleich, wenn der Held wie ein Wort des Spiels heißt („Kraft“ steht dann nur als Grundwert da). Nichts am Spielstand ändert sich.
# Aufruf: godot --headless --path godot -s res://tests/spielauszug.gd   Maßgeblich ist die Zeile SPIELAUSZUG.

const HOECHSTENS := 12000                         # Zeichen, Feld der Testerseite (Auftrag K1-156)
const EIGEN := "Xaverquint"
const WIE_WORT: Array[String] = ["Kraft", "Wolf", "Gold", "Normal", "Falk", "Ring", "Tag"]

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FALSCH ", was)

func held(z: Zustand) -> BrsHeld:
	var hw := BrsHeld.aus_daten(z.brs)
	hw.name = z.name
	if not z.fert.is_empty(): hw.geuebt = z.fert["werte"]
	hw.ausstatten(z.neue_uid)
	hw.voll()
	return hw

func neu(volk: String, herkunft: String) -> Zustand:
	var z := Zustand.new()
	z.name = EIGEN
	var hw := BrsHeld.neu(volk, herkunft)
	for f: String in ["Bogen", "Schleichen", "Heilkunde", "Handeln"]: hw.waehle(f)   # Wanderer und Mensch wählen selbst; zu viele nimmt waehle nicht
	z.brs = hw.als_daten()
	z.fertigkeiten_stand()
	z.stufe_brs()
	z.spiegle()
	return z

func mitte() -> Zustand:
	var z := neu("Zwerg", "Wachsoldat")
	z.brs_stufe["stufe"] = 3
	z.schwierigkeit = "schwer"
	z.gold = 137; z.tag = 4; z.siege = 21; z.gespielt_ms = 5 * 3600000 + 12 * 60000
	for f: String in [Geschichte.QUEST_STARTED, Geschichte.BARRIER_OPEN, Geschichte.HUNTER_MET, Geschichte.KROGG_HINT, "besucht:cave", "cave_seen",
		"job_pelts_seen", "job_ring_seen", "job_tusks_seen", "job_pelts", "job_ring", "job_ring_done"]: z.setze(f)
	z.dazu("wolf_pelt", 2)
	return z

func fertig() -> Zustand:
	var z := mitte()
	z.brs_stufe["stufe"] = Brs.hoechste_stufe()
	z.schwierigkeit = "leicht"
	for f: String in [Geschichte.KROGG_DEFEATED, Geschichte.SMOKE_GIVEN, Geschichte.GATE_OPEN, Geschichte.GRAK_DEFEATED, Geschichte.LYRA_RESCUED,
		Geschichte.CHAPTER1_DONE, Geschichte.GRIMFANG_DEFEATED, Geschichte.CAMP_TOLD]: z.setze(f)
	for j: Dictionary in Auftraege.alle():
		for s: String in ["job_%s", "job_%s_seen", "job_%s_done"]: z.setze(s % j["id"])
	return z

func titel(id: String) -> String: return Sprache.t(Auftraege.von(id)["titel"])

## die Zeilen unter der Überschrift [wort] bis zur nächsten Leerzeile
func abschnitt(t: String, wort: String) -> PackedStringArray:
	var i := t.find("\n" + Sprache.t(Spielauszug.WORT[wort]).to_upper() + "\n")
	return t.substr(i + 1).get_slice("\n\n", 0).split("\n").slice(1) if i >= 0 else PackedStringArray()

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	Sprache.lade()
	var faelle := {"neu": [neu("Mensch", "Wanderer"), "village"], "mitte": [mitte(), "cave"], "fertig": [fertig(), "temple"]}
	for lang: String in ["de", "en"]:
		Sprache.lang = lang
		for wer: String in faelle:
			var z: Zustand = faelle[wer][0]
			var karte := String(faelle[wer][1])
			var hw := held(z)
			var vorher := JSON.stringify([z.als_daten(), hw.als_daten()])
			var t := Spielauszug.text(hw, z, karte)
			var w := "%s %s: " % [lang, wer]
			if OS.get_cmdline_user_args().has("--zeigen"): print("--- ", w, "\n", t, "\n---")
			pruefe(vorher == JSON.stringify([z.als_daten(), hw.als_daten()]), w + "der Spielstand hat sich geändert")
			pruefe(t.length() > 0 and t.length() < HOECHSTENS, w + "Länge %d" % t.length())
			pruefe(not t.containsn(EIGEN), w + "Name des Helden im Text")
			for n: String in WIE_WORT:
				z.name = n; hw.name = n
				pruefe(Spielauszug.text(hw, z, karte) == t, w + "Text ändert sich mit dem Namen „%s“" % n)
			z.name = EIGEN; hw.name = EIGEN
			for s: String in ["{", "}", "%d", "%s", "res://", "user://", "null", "\\", OS.get_model_name(), str(Time.get_date_dict_from_system()["year"])]:
				pruefe(s == "" or not t.contains(s), w + "„%s“ im Text" % s)
			for s: String in [Schwierigkeit.name_stufe(z.schwierigkeit), ErschaffungBrs.volk_name(hw.volk), ErschaffungBrs.herkunft_name(hw.herkunft),
				ErschaffungBrs.heldenstufe(z.stufe()), "%s: %d" % [Sprache.u("gold"), z.gold], Spielstaende.gespielt(z.gespielt_ms, lang == "de"),
				Spielauszug._ortsname(karte), Sprache.t(Geschichte.ziel(z))]:
				pruefe(s != "" and t.contains(s), w + "„%s“ fehlt" % s)
			for g: String in BrsHeld.grundwerte():
				pruefe(t.contains("\n%s: %d\n" % [ErschaffungBrs.tx(ErschaffungBrs.GRUNDWERT[g]), hw.wert(g)]), w + "Grundwert %s fehlt" % g)
			var f: Dictionary = z.brs["fertigkeiten"]
			pruefe(not f.is_empty() and abschnitt(t, "fertigkeiten").size() == f.size(), w + "Fertigkeiten nicht vollständig")
			pruefe(hw.waffe() != null and t.contains(Beute.name(hw.waffe())), w + "Waffe fehlt")
		# die Aufträge des mittleren Helden: je einer erledigt, angenommen, gelesen; was er nicht gefunden hat, nur als Zahl
		var m: Zustand = faelle["mitte"][0]
		var tm := Spielauszug.text(held(m), m, "cave")
		pruefe(abschnitt(tm, "erledigt") == PackedStringArray([titel("ring")]), lang + ": erledigt ist " + str(abschnitt(tm, "erledigt")))
		var offen := abschnitt(tm, "offen")
		pruefe(offen.size() == 2 and offen[1].begins_with(titel("pelts") + ": 2 "), lang + ": offen ist " + str(offen))
		var liegt := abschnitt(tm, "liegt")
		pruefe(liegt.size() == 2 and liegt[0] == titel("tusks"), lang + ": nicht angenommen ist " + str(liegt))
		for j: Dictionary in Auftraege.alle():
			if not m.has("job_%s_seen" % j["id"]): pruefe(not tm.contains(Sprache.t(j["titel"])), lang + ": verrät „%s“" % Sprache.t(j["titel"]))
		for c: Dictionary in Chronik.auftraege():
			if not Chronik.gegeben(String(c["id"]), m): pruefe(not tm.contains(Sprache.t(c["titel"])), lang + ": verrät „%s“" % Sprache.t(c["titel"]))
		m.dazu("wolf_pelt", 1)
		pruefe(Spielauszug.text(held(m), m, "cave").contains(titel("pelts") + ": " + Sprache.t(Spielauszug.WORT["bereit"])), lang + ": bereit zur Abgabe fehlt")
		m.weg("wolf_pelt", 1)
		var z_f: Zustand = faelle["fertig"][0]
		pruefe(abschnitt(Spielauszug.text(held(z_f), z_f, "temple"), "liegt") == PackedStringArray([Sprache.t(Spielauszug.WORT["keine"])]), lang + ": am Ende liegt noch etwas")
	print("SPIELAUSZUG %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

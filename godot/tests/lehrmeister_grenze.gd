extends SceneTree
# 3.1 / 2.6 Lehrmeister-Kern, Grenze in Kapitel 1 (Auftrag Bello 28.12.; Chef 27.12., Daumen 454514284, Weg A: die Probe beim
# Lehrmeister kommt erst mit Kapitel 2, Kapitel 1 behält die Einladung). Regel docs/STORY-LEHRMEISTER-K1.md („Für Tom“, „Grenze in
# Kapitel 1“): Stehen alle Kernfertigkeiten des Anwärters am Ende von Geselle, sagt der Lehrmeister statt …hinweis die Zeile …grenze.
#  1 je Lehrmeister (Jorin, Garrick, Morwen, Osric): Kern auf dem Wert der Daten → …grenze statt …hinweis, einmal, vor dem Üblichen;
#    eine Kernfertigkeit darunter → alles wie bisher. 2 der Wert kommt aus werte.json „lehrmeister“ „probe_wert“. 3 Garrick: es zählt,
#    was laut Daten bei ihm in Kapitel 1 zählt (der Bogen). 4 nur der Anwärter hört sie; Thessa nie. 5 Wortlaut Zeichen für Zeichen
#    aus der Quelle, deutsch und englisch, alle drei Wortlaute. 6 Speichern.
# Ohne Bild, Ende 0 oder 1. Maßgeblich ist die Zeile LEHRMEISTERGRENZE.
# Aufruf: im Ordner godot mit -s res://tests/lehrmeister_grenze.gd (vorher werte.json, texte.json, karten.json in daten/)

const QUELLE := "../docs/STORY-LEHRMEISTER-K1.md"
const JA := "Ja."
const UEBLICH := [Geschichte.QUEST_STARTED, Geschichte.BARRIER_OPEN, Geschichte.HERBALIST_MET, Geschichte.HUNTER_MET, Geschichte.KROGG_DEFEATED]
const WORTLAUTE := 3   # 504: Zeile oben und zwei Varianten
const GESPRAECHE := 12   # so viele Gespräche, bis sicher jeder Wortlaut gefallen ist

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print(("gut    " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func gleich(was: String, ist: Variant, soll: Variant) -> void:
	pruefe(typeof(ist) == typeof(soll) and ist == soll, "%s (%s)" % [was, str(ist) if ist != soll else "wie erwartet"])

func held(werte: Dictionary, flaggen: Array = []) -> Zustand:
	var z := Zustand.new()
	z.name = "Tom"
	z.fert = BrsFertigkeit.neuer_stand(werte)
	for f: String in flaggen: z.setze(f)
	return z

## spielt das Gespräch mit [wer] wie spiel.gd, ohne einen Knopf zu wählen. Zurück: je Zeile [marke, deutsch, englisch, hat Sprecher]
func rede(z: Zustand, wer: String) -> Array:
	var zeilen: Array = []
	for c: Dictionary in Geschichte.gespraech(wer, z):
		match String(c["art"]):
			"flagge": z.setze(String(c["flagge"]))
			"variante":
				var v: Array = z.varianten.get(String(c["marke"]), [0, -1])
				z.varianten[String(c["marke"])] = [int(v[0]) + 1, int(c["wahl"])]
			"sagen": zeilen.append([String(c.get("marke", "")), String(c["text"]["de"]), String(c["text"]["en"]), c.has("wer")])
	return zeilen

func marken(zeilen: Array) -> Array: return zeilen.map(func(q: Array) -> String: return String(q[0]))

## die Wortlaute der Marke [m] aus der Quelle als [[deutsch, englisch], …]: die Zeile oben, dann „2. …“ und „3. …“ der Varianten
func aus_quelle(quelle: String, m: String) -> Array:
	var r: Array = []
	for zl: String in quelle.split("\n"):
		var kopf := "`[%s]` " % m
		if not zl.begins_with(kopf): continue
		for stueck: String in zl.strip_edges().trim_prefix(kopf.strip_edges()).strip_edges().split(" · "):
			var s := stueck
			for nr in range(2, WORTLAUTE + 1): s = s.trim_prefix("%d. " % nr)
			r.append([s.get_slice(" / EN: ", 0), s.get_slice(" / EN: ", 1)])
	return r

func _init() -> void:
	Sprache.setze("de")
	Sprache.lade()
	var w: Dictionary = BrsHeld.lade().get("lehrmeister", {})
	pruefe(w.has("probe_wert"), "werte.json „lehrmeister“ hat „probe_wert“")
	if not w.has("probe_wert"):
		print("LEHRMEISTERGRENZE %d Fehler" % fehler)
		quit(1)
		return
	var g := int(w["probe_wert"])
	gleich("der Wert ist das Ende von Geselle (zweite Rangdecke)", g, int(BrsFertigkeit.decken()[1]))
	var quelle := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join(QUELLE))
	pruefe(quelle != "", "die Quelle ist lesbar (docs/STORY-LEHRMEISTER-K1.md)")
	# je Lehrmeister: [Kernfertigkeiten, die zählen, Marke des Hinweises (leer: ruht), Marke seiner ersten üblichen Zeile]
	var wer_alle := {
		"jorin": [["Schild", "Schwere Rüstung"], "447.4.jorin.hinweis", "504.jorin.offen"],
		"garrick": [["Bogen"], "", "504.garrick.rast"],
		"morwen": [["Evokation", "Schutzmagie"], "447.4.morwen.magier.hinweis", "504.morwen.wieder"],
		"osric": [["Heilmagie", "Schutzmagie", "Heilkunde"], "447.4.osric.heiler.hinweis", "504.osric.gruss"]}
	# Osrics Bewährungsprobe (Heilkunde) ist bestanden: sonst böte er sie an der Decke zuerst an (eigener Test bewaehrung_ausserhalb)
	var bestanden := ["job_bw_osric", "job_bw_osric_done"]
	for wer: String in wer_alle:
		var kern: Array = wer_alle[wer][0]
		var hinweis := String(wer_alle[wer][1])
		var ueblich := String(wer_alle[wer][2])
		var m := "447.4.%s.grenze" % wer
		var p := String(w["personen"][wer]["pfad"])
		var soll := aus_quelle(quelle, m)
		gleich("%s: die Quelle führt drei Wortlaute, je deutsch und englisch" % wer, [soll.size(), soll.all(func(t: Array) -> bool: return String(t[0]) != "" and String(t[1]) != "")], [WORTLAUTE, true])
		var voll := {}
		for f: String in kern: voll[f] = g
		# ---------------------------------------------------------------- Kern auf dem Wert
		var z := held(voll, UEBLICH + bestanden + ["lehrmeister_%s_eingeladen" % p, "lehrmeister_%s_anwaerter" % p])
		var gehoert := {}
		for n in GESPRAECHE:
			var r := rede(z, wer)
			var ms := marken(r)
			if n == 0:
				gleich("%s, Kern auf %d: …grenze genau einmal, als Erstes, dann das Übliche" % [wer, g], [ms.count(m), ms.slice(0, 2)], [1, [m, ueblich]])
				pruefe(hinweis == "" or ms.count(hinweis) == 0, "%s, Kern auf %d: kein …hinweis daneben" % [wer, g])
				pruefe(not r.is_empty() and bool(r[0][3]), "%s: die Zeile spricht der Lehrmeister" % wer)
				if not soll.is_empty() and not r.is_empty(): gleich("%s: beim ersten Mal die Zeile oben, deutsch und englisch" % wer, [r[0][1], r[0][2]], soll[0])
			for q: Array in r:
				if String(q[0]) == m: gehoert[String(q[1])] = String(q[2])
		gleich("%s: alle Wortlaute fallen, Zeichen für Zeichen wie in der Quelle" % wer, gehoert, soll.reduce(func(d: Dictionary, t: Array) -> Dictionary:
			d[String(t[0])] = String(t[1])
			return d, {}))
		# ---------------------------------------------------------------- darüber gilt dasselbe
		for f: String in kern: voll[f] = g + 1
		z = held(voll, UEBLICH + bestanden + ["lehrmeister_%s_anwaerter" % p])
		gleich("%s, Kern über %d: …grenze" % [wer, g], marken(rede(z, wer)).count(m), 1)
		# ---------------------------------------------------------------- eine Kernfertigkeit darunter: alles wie bisher
		for i: int in kern.size():
			for f: String in kern: voll[f] = g
			voll[kern[i]] = g - 1
			z = held(voll, UEBLICH + bestanden + ["lehrmeister_%s_anwaerter" % p])
			var ms2 := marken(rede(z, wer))
			gleich("%s, %s eins unter %d: keine …grenze, wie bisher %s" % [wer, kern[i], g, "der Hinweis" if hinweis != "" else "nur das Übliche"],
				[ms2.count(m), ms2.slice(0, 2 if hinweis != "" else 1)], [0, [hinweis, ueblich] if hinweis != "" else [ueblich]])
		# ---------------------------------------------------------------- nur der Anwärter hört sie
		for f: String in kern: voll[f] = g
		z = held(voll, UEBLICH + bestanden)
		gleich("%s, Kern auf %d, kein Anwärter: keine …grenze" % [wer, g], marken(rede(z, wer)).count(m), 0)
		z = held(voll, UEBLICH + bestanden + ["lehrmeister_%s_eingeladen" % p, "lehrmeister_%s_nachgefragt" % p])
		gleich("%s, eingeladen und „Noch nicht.“: keine …grenze" % wer, marken(rede(z, wer)).count(m), 0)
		# ---------------------------------------------------------------- der Wert kommt aus den Daten
		w["probe_wert"] = g - 10
		for f: String in kern: voll[f] = g - 10
		z = held(voll, UEBLICH + bestanden + ["lehrmeister_%s_anwaerter" % p])
		gleich("%s: Wert in den Daten gesenkt, die Zeile folgt" % wer, marken(rede(z, wer)).count(m), 1)
		w["probe_wert"] = g + 10
		for f: String in kern: voll[f] = g + 9
		z = held(voll, UEBLICH + bestanden + ["lehrmeister_%s_anwaerter" % p])
		gleich("%s: Wert in den Daten gehoben, der alte reicht nicht mehr" % wer, marken(rede(z, wer)).count(m), 0)
		w["probe_wert"] = g
	# ------------------------------------------------------------------ Garrick: es zählt, was die Daten für Kapitel 1 nennen
	var gk: Dictionary = w["personen"]["garrick"]
	var z3 := held({"Bogen": g, "Tiere beruhigen": 10, "Jagd": 10}, UEBLICH + bestanden + ["lehrmeister_waldlaeufer_anwaerter"])
	gleich("Garrick: Bogen auf %d, Tiere beruhigen und Jagd niedrig: …grenze" % g, marken(rede(z3, "garrick")).count("447.4.garrick.grenze"), 1)
	var zaehlt: Array = gk["einladung_zaehlt"]
	gk.erase("einladung_zaehlt")
	gleich("Garrick ohne seine Ausnahme in den Daten: alle drei Kernfertigkeiten zählen", marken(rede(z3, "garrick")).count("447.4.garrick.grenze"), 0)
	gk["einladung_zaehlt"] = zaehlt
	# ------------------------------------------------------------------ Thessa lädt nicht ein und sagt die Zeile nie
	var z4 := held({"Schlösser knacken": g, "Fallen entschärfen": g, "Spähen": g}, UEBLICH + bestanden + ["lehrmeister_schatzjaeger_anwaerter"])
	pruefe(marken(rede(z4, "thessa")).all(func(x: String) -> bool: return not x.begins_with("447.4.thessa")), "Thessa: keine Zeile des Lehrmeisters, auch mit Kern auf %d" % g)
	# ------------------------------------------------------------------ Speichern
	var z5 := held({"Schild": g, "Schwere Rüstung": g}, UEBLICH + bestanden + ["lehrmeister_waechter_anwaerter"])
	rede(z5, "jorin")
	var z6 := Zustand.aus_daten(JSON.parse_string(JSON.stringify(z5.als_daten())))
	var r6 := rede(z6, "jorin")
	pruefe(marken(r6).count("447.4.jorin.grenze") == 1 and String(r6[0][1]) != String(aus_quelle(quelle, "447.4.jorin.grenze")[0][0]), "nach Speichern und Laden: …grenze, und nicht zweimal derselbe Wortlaut")
	print("LEHRMEISTERGRENZE %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

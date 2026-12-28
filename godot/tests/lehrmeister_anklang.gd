extends SceneTree
# 3.1 / 2.6 Lehrmeister-Kern, Anklang in Kapitel 1 (Auftrag Bello 28.12.: vorbereiten, Auslöser als benannter Wert in den Daten; den
# Wert entscheidet der Chef). Regel und Wortlaut docs/STORY-LEHRMEISTER-K1.md, Abschnitt „Anklang in Kapitel 1“ (Chef 26.12. „Frage 3
# klingt gut, so machen.“): Wer eine Fertigkeit übt, hört von dem, der sie später lehren könnte, einmal einen Satz, vor dessen
# üblicher Zeile. Kein Knopf, keine Wahl.
#  1 mit den Daten, wie sie im Spiel liegen (kein „wert“), fällt der Satz nie. 2 mit einem Wert in den Daten: darunter nichts, ab dem
#    Wert einmal, als Erstes, danach nie wieder (auch nach Speichern und Laden). 3 je Person eigener Wert. 4 wer eingeladen oder
#    Anwärter ist oder in diesem Gespräch eingeladen wird, hört ihn nicht. 5 Osric und Thessa haben keinen. 6 Wortlaut Zeichen für
#    Zeichen aus der Quelle, deutsch und englisch.
# Ohne Bild, Ende 0 oder 1. Maßgeblich ist die Zeile LEHRMEISTERANKLANG.
# Aufruf: im Ordner godot mit -s res://tests/lehrmeister_anklang.gd (vorher werte.json, texte.json, karten.json in daten/)

const QUELLE := "../docs/STORY-LEHRMEISTER-K1.md"
const UEBLICH := [Geschichte.QUEST_STARTED, Geschichte.BARRIER_OPEN, Geschichte.HERBALIST_MET, Geschichte.HUNTER_MET, Geschichte.KROGG_DEFEATED]
const PROBE := 17   # ein Auslöser nur für diesen Test, unter der Schwelle der Einladung; im Spiel steht keiner
const HOCH := 99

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

## spielt das Gespräch mit [wer] wie spiel.gd, ohne einen Knopf zu wählen. Zurück: je Zeile [marke, deutsch, englisch, hat Sprecher, Knöpfe darunter]
func rede(z: Zustand, wer: String) -> Array:
	var zeilen: Array = []
	for c: Dictionary in Geschichte.gespraech(wer, z):
		match String(c["art"]):
			"flagge": z.setze(String(c["flagge"]))
			"variante":
				var v: Array = z.varianten.get(String(c["marke"]), [0, -1])
				z.varianten[String(c["marke"])] = [int(v[0]) + 1, int(c["wahl"])]
			"sagen": zeilen.append([String(c.get("marke", "")), String(c["text"]["de"]), String(c["text"]["en"]), c.has("wer"), 0])
			"knopf":
				if not zeilen.is_empty(): zeilen[-1][4] += 1
	return zeilen

func marken(zeilen: Array) -> Array: return zeilen.map(func(q: Array) -> String: return String(q[0]))

## [deutsch, englisch] der Marke [m] aus der Quelle (hinter der Klammer mit der Fertigkeit)
func aus_quelle(quelle: String, m: String) -> Array:
	var kopf := "`[%s]` " % m
	for zl: String in quelle.split("\n"):
		if not zl.begins_with(kopf): continue
		var s := zl.strip_edges().substr(kopf.length())
		if s.begins_with("("): s = s.substr(s.find(") ") + 2)
		return [s.get_slice(" / EN: ", 0), s.get_slice(" / EN: ", 1)]
	return []

func _init() -> void:
	Sprache.setze("de")
	Sprache.lade()
	var w: Dictionary = BrsHeld.lade().get("lehrmeister", {})
	var a: Dictionary = w.get("anklang", {})
	var quelle := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join(QUELLE))
	pruefe(quelle != "", "die Quelle ist lesbar (docs/STORY-LEHRMEISTER-K1.md)")
	gleich("werte.json „lehrmeister“ „anklang“: Jorin Schild, Garrick Bogen, Morwen Evokation, sonst niemand",
		[a.keys(), String(a.get("jorin", {}).get("fertigkeit", "")), String(a.get("garrick", {}).get("fertigkeit", "")), String(a.get("morwen", {}).get("fertigkeit", ""))],
		[["jorin", "garrick", "morwen"], "Schild", "Bogen", "Evokation"])
	if a.size() != 3:
		print("LEHRMEISTERANKLANG %d Fehler" % maxi(fehler, 1))
		quit(1)
		return
	pruefe(a.values().all(func(d: Dictionary) -> bool: return not d.has("wert")), "im Spiel steht kein Auslöser: kein „wert“ (den entscheidet der Chef)")
	var ueblich := {"jorin": "504.jorin.offen", "garrick": "504.garrick.rast", "morwen": "504.morwen.wieder"}
	var e := int(w["einladung_wert"])
	for wer: String in a:
		var f := String(a[wer]["fertigkeit"])
		var m := "447.4.%s.anklang" % wer
		var p := String(w["personen"][wer]["pfad"])
		var soll := aus_quelle(quelle, m)
		pruefe(soll.size() == 2 and String(soll[0]) != "" and String(soll[1]) != "", "%s: die Quelle führt den Satz deutsch und englisch" % wer)
		# ---------------------------------------------------------------- 1 ohne Auslöser fällt er nie
		for wert: int in [e - 1, HOCH]:
			var z0 := held({f: wert}, UEBLICH)
			gleich("%s, %s auf %d, kein Auslöser in den Daten: kein Anklang" % [wer, f, wert], marken(rede(z0, wer)).count(m), 0)
		# ---------------------------------------------------------------- 2 mit Auslöser
		a[wer]["wert"] = PROBE
		var z := held({f: PROBE - 1}, UEBLICH)
		var vorher := marken(rede(z, wer))
		gleich("%s, eins unter dem Auslöser: kein Anklang, zuerst das Übliche" % wer, [vorher.count(m), vorher[0]], [0, ueblich[wer]])
		z = held({f: PROBE}, UEBLICH)
		var r := rede(z, wer)
		gleich("%s, auf dem Auslöser: der Satz einmal, als Erstes, dann das Übliche wie zuvor" % wer, [marken(r).count(m), marken(r)[0], marken(r).slice(1)], [1, m, vorher])
		if soll.size() == 2: gleich("%s: Wortlaut Zeichen für Zeichen aus der Quelle, deutsch und englisch" % wer, [r[0][1], r[0][2]], soll)
		pruefe(bool(r[0][3]) and int(r[0][4]) == 0, "%s: er spricht ihn selbst, kein Knopf darunter" % wer)
		gleich("%s: im nächsten Gespräch nicht noch einmal" % wer, marken(rede(z, wer)), vorher)
		var z2 := Zustand.aus_daten(JSON.parse_string(JSON.stringify(z.als_daten())))
		gleich("%s: auch nach Speichern und Laden nicht" % wer, marken(rede(z2, wer)).count(m), 0)
		# ---------------------------------------------------------------- 3 der Wert gilt je Person
		for anderer: String in a:
			if anderer == wer: continue
			z = held({String(a[anderer]["fertigkeit"]): HOCH}, UEBLICH)
			gleich("Auslöser nur bei %s: %s sagt nichts" % [wer, anderer], marken(rede(z, anderer)).count("447.4.%s.anklang" % anderer), 0)
		# ---------------------------------------------------------------- 4 nicht neben der Einladung
		z = held({f: PROBE}, UEBLICH + ["lehrmeister_%s_eingeladen" % p, "lehrmeister_%s_nachgefragt" % p])
		gleich("%s, schon eingeladen: kein Anklang" % wer, marken(rede(z, wer)).count(m), 0)
		z = held({f: PROBE}, UEBLICH + ["lehrmeister_%s_eingeladen" % p, "lehrmeister_%s_anwaerter" % p])
		gleich("%s, Anwärter: kein Anklang" % wer, marken(rede(z, wer)).count(m), 0)
		var voll := {}
		for k: String in w["personen"][wer]["kernfertigkeiten"]: voll[k] = e
		z = held(voll, UEBLICH)
		r = rede(z, wer)
		pruefe(marken(r).count(m) == 0 and z.has("lehrmeister_%s_eingeladen" % p), "%s, Schwelle der Einladung erreicht: er lädt ein, kein Anklang" % wer)
		a[wer].erase("wert")
	# ------------------------------------------------------------------ 5 Osric und Thessa haben keinen Satz
	var z5 := held({"Heilmagie": PROBE, "Heilkunde": PROBE, "Schlösser knacken": PROBE}, UEBLICH)
	for wer: String in ["osric", "thessa"]:
		pruefe(marken(rede(z5, wer)).all(func(x: String) -> bool: return not x.ends_with(".anklang")), "%s: kein Anklang" % wer)
	print("LEHRMEISTERANKLANG %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

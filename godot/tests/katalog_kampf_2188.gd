# 2188.1 (d) (Regelseite 2188 gebilligt Chef 02.12., 13:14; Chef 12:30, 12:55): Kampfteil im Figurenkatalog, werte.json „arena“.
# Geprüft: jeder Schlüssel aus kapsel_je_art hat Nahangriffe oder einen Fernangriff; jede genannte Angriffsart steht in
# angriffsarten; jeder Fernangriff hat eine Schussweite; jeder Gegner hat eine Höhe; jede Art aus Regelseite 3 „Jede Art aus
# Kapitel 1“ kommt vor (Skelett und Wiedergänger mit allen drei Kits und ohne Kit mit der Tabellenzeile, Reichweite 1,0 und 0,6, Kobold mit Kit Dolch und Fell über kit_wie), mit Angriff und Fernangriff wie dort; Reichweite je Figur
# Krogg 1,9, Grak 1,4 (Sokrates 15:48, 2188.1-Ü2); die Angriffsarten
# und Schussweiten wie Regelseite 3; Sichtfeld, Schritt, Weg ohne Kerben, Rand, Schuss über, Höhe je Volk wie Regelseite 1, 2, 4, 6.
# Aufruf: godot --headless --path godot -s res://tests/katalog_kampf_2188.gd -> „KATALOG2188 n Figuren, k Fehler“ (Exit 0 = gut)
extends SceneTree

const Arena = preload("res://regeln/arena.gd")

## Regelseite 3, Tabelle „Reichweite und Form je Angriffsart“: Reichweite, Form, von, bis, Treffer
const ARTEN := {"Biss": [0.4, "linie"], "Hauer": [0.4, "bogen", -30, 30, "anfang"], "Faust": [0.4, "linie"],
	"Klaue": [0.6, "bogen", -45, 45, "anfang"], "Dolch": [0.6, "linie"], "Schwerthieb": [1.0, "bogen", -60, 60, "anfang"],
	"Stich": [1.1, "linie"], "Stab": [1.0, "bogen", -60, 60, "anfang"], "Speer": [1.5, "linie"],
	"große Waffe": [1.5, "bogen", -90, 90, "ende"]}
## Regelseite 3, Tabelle „Jede Art aus Kapitel 1“ (Kits aus Spalte Angriff): Schlüssel wie kapsel_je_art, Angriffe, Fern (m)
const REGELSEITE := {"Riesenratte": [["Biss"], 0], "Wolf": [["Biss"], 0], "Grimmzahn": [["Biss"], 0],
	"Wildschwein": [["Hauer"], 0], "Riesen-Hundertfüßer": [["Biss"], 0], "Riesenspinne": [["Biss"], 6], "Tiefwaldspinne": [["Biss"], 6],
	"Riesenfledermaus": [["Biss"], 0], "Riesenegel": [["Biss"], 0], "Goblin": [["Schwerthieb"], 0], "Goblin-Späher": [[], 18],
	"Kobold": [["Speer"], 0], "Kobold:fell": [["Dolch"], 0], "Goblin-Schamane": [["Stab"], 18], "Wiedergänger:lumpen": [["Klaue"], 0],
	"Wiedergänger:hemd": [["Klaue"], 0], "Wiedergänger:kette": [["Klaue"], 0], "Skelett:schwert": [["Schwerthieb"], 0],
	"Skelett:schild": [["Schwerthieb"], 0], "Skelett:speer": [["Speer"], 0], "Grabhund": [["Biss"], 0],
	"Säureschnecke": [["Biss"], 4], "Krogg": [["große Waffe"], 0], "Grak": [["große Waffe"], 0]}
## Art ohne Kit (im Kampf unbekannt): die Tabellenzeile der Art, kein Median (Sokrates 02.12., 22:20, 2188.2-Ü2 b)
const OHNE_KIT := {"Skelett": [["Schwerthieb"], 1.29], "Wiedergänger": [["Klaue"], 1.12]}     # 2188.4: Median der gemessenen Kits; 438a (Chef 11.12., 11:10 👍 Telegram 5645, 11:35 „eigentlich keine Frage“): Wiedergänger nach der Messung am Bild des Aufschlags (aufschlag_438a) 1,08 bis 1,16 statt 0,39 bis 0,41
## Auftrag 2188.1 5(b): Held und Söldner nach Waffe
## Antwort Sokrates 15:48 (2188.1-Ü2) nach Chef 12:55: gemessene Reichweite je Figur statt Startwert
# 10.12. (Chef 22:19: aktuelle Werte für die neuen Goblins und Kobolde): Goblin, Kobold und Goblin-Schamane stehen auf gekauftem Körper mit
# gekauften Bewegungen; ihre Reichweiten sind neu gemessen (tools/sim444/mass_2188_mess.txt, ANGRIFF reichweite_treffer), die Tabelle folgt der Messung
const JE_FIGUR := {"held:FIGHTER:longsword": {"Schwerthieb": 0.6, "Stich": 0.8}, "held:FIGHTER:rapier": {"Schwerthieb": 0.6, "Stich": 0.8}, "held:FIGHTER:spear": {"Stich": 1.34, "Speer": 1.5}, "held:FIGHTER:greatsword": {"große Waffe": 1.43}, "held:FIGHTER:greataxe": {"große Waffe": 1.25}, "held:FIGHTER:maul": {"große Waffe": 1.1}, "held:FIGHTER:halberd": {"große Waffe": 1.82}, "soeldner:CLERIC:quarterstaff": {"Stab": 0.77}, "Riesenratte": {"Biss": 0.0}, "held:WIZARD:quarterstaff": {"Stab": 0.69}, "soeldner:WIZARD:quarterstaff": {"Stab": 0.69}, "held:CLERIC:quarterstaff": {"Stab": 0.77}, "soeldner:FIGHTER:longsword": {"Schwerthieb": 0.6, "Stich": 0.8}, "held:ROGUE:dagger": {"Dolch": 0.5}, "Wolf": {"Biss": 0.18}, "Grimmzahn": {"Biss": 0.31}, "Riesenspinne": {"Biss": 0.0}, "Tiefwaldspinne": {"Biss": 0.0}, "Goblin": {"Schwerthieb": 0.4}, "Kobold": {"Speer": 0.8}, "Goblin-Schamane": {"Stab": 0.89}, "Wildschwein": {"Hauer": 0.0}, "Riesen-Hundertfüßer": {"Biss": 0.0}, "Riesenegel": {"Biss": 0.0}, "Säureschnecke": {"Biss": 0.07}, "Riesenfledermaus": {"Biss": 0.0}, "Skelett": {"Schwerthieb": 1.29}, "Skelett:schild": {"Schwerthieb": 1.26}, "Skelett:schwert": {"Schwerthieb": 1.31}, "Skelett:speer": {"Speer": 1.45}, "Wiedergänger": {"Klaue": 1.12}, "Wiedergänger:hemd": {"Klaue": 1.12}, "Wiedergänger:kette": {"Klaue": 1.08}, "Wiedergänger:lumpen": {"Klaue": 1.16}, "Grabhund": {"Biss": 0.1}, "Krogg": {"große Waffe": 1.91}, "Grak": {"große Waffe": 1.67}}     # 2188.4: gemessen (mass_2188, Chef 05.12.); held:FIGHTER:rapier (333.5)
const WAFFE := {"longsword": [["Schwerthieb", "Stich"], 0], "rapier": [["Schwerthieb", "Stich"], 0], "spear": [["Stich", "Speer"], 0], "greatsword": [["große Waffe"], 0], "greataxe": [["große Waffe"], 0], "maul": [["große Waffe"], 0], "halberd": [["große Waffe"], 0], "quarterstaff": [["Stab"], 0], "dagger": [["Dolch"], 0], "shortbow": [[], 18]}

var fehler := 0


func _ok(b: bool, was: String) -> void:
	if not b:
		fehler += 1
		print("FEHLER ", was)


func _initialize() -> void:
	var a: Dictionary = Brs.lade().get("arena", {})
	var kap: Dictionary = a.get("kapsel_je_art", {})
	var ang: Dictionary = a.get("angriffe_je_art", {})
	var fern: Dictionary = a.get("fern_je_art", {})
	var hoch: Dictionary = a.get("hoehe_je_art", {})
	var sw: Dictionary = a.get("schussweite_je", {})
	var arten: Dictionary = a.get("angriffsarten", {})
	var kw: Dictionary = a.get("kit_wie", {})
	_ok(kw.size() == 1 and kw.get("Kobold:fell") == "Kobold", "kit_wie %s statt Kobold:fell wie Kobold" % kw)
	var figuren: Array = kap.keys() + kw.keys()
	_ok(kap.size() > 0, "kapsel_je_art leer")
	# Angriffsarten wie Regelseite 3
	for n in ARTEN:
		var s: Array = ARTEN[n]
		var e: Dictionary = arten.get(n, {})
		_ok(not e.is_empty(), "Angriffsart %s fehlt in angriffsarten" % n)
		if e.is_empty():
			continue
		_ok(is_equal_approx(float(e.get("reichweite", -1)), s[0]) and e.get("form") == s[1], "%s: %s statt %s" % [n, e, s])
		if s[1] == "bogen":
			_ok(int(e.get("von", 0)) == s[2] and int(e.get("bis", 0)) == s[3] and e.get("treffer") == s[4], "%s Bogen: %s statt %s" % [n, e, s])
	for n in arten:
		_ok(ARTEN.has(n), "Angriffsart %s nicht in Regelseite 3" % n)
	# je Figur
	for k: String in figuren:
		var al: Array = ang.get(k, [])
		_ok(ang.has(k), "%s ohne Eintrag in angriffe_je_art" % k)
		_ok(not al.is_empty() or fern.has(k), "%s ohne Nahangriff und ohne Fernangriff" % k)
		for x in al:
			_ok(arten.has(x), "%s: Angriffsart %s nicht in angriffsarten" % [k, x])
		if fern.has(k):
			_ok(sw.get(fern[k]) != null and float(sw[fern[k]]) > 0.0, "%s: Fernangriff %s ohne Schussweite" % [k, fern[k]])
		var held := k.begins_with("held:") or k.begins_with("soeldner:")
		var soll: Array = WAFFE.get(k.get_slice(":", 2), [null, 0]) if held else REGELSEITE.get(k, [null, 0])
		_ok(soll[0] != null, "%s nicht in Regelseite 3 (Gegner) oder ohne bekannte Waffe (Held, Söldner)" % k)
		if soll[0] != null:
			_ok(str(al) == str(soll[0]), "%s: Angriffe %s statt %s" % [k, al, soll[0]])
			var fw: float = float(sw.get(fern.get(k, ""), 0)) if fern.has(k) else 0.0
			_ok(is_equal_approx(fw, float(soll[1])), "%s: Schussweite %.1f statt %.1f" % [k, fw, float(soll[1])])
		if not held:
			_ok(float(hoch.get(kw.get(k, k), 0.0)) > 0.0, "%s ohne Höhe in hoehe_je_art" % k)
	for k in ang:
		_ok(kap.has(kw.get(k, k)) or OHNE_KIT.has(k), "angriffe_je_art %s ohne Form in kapsel_je_art" % k)
	for k in OHNE_KIT:
		_ok(str(ang.get(k)) == str(OHNE_KIT[k][0]), "%s ohne Kit: Angriffe %s statt %s" % [k, ang.get(k), OHNE_KIT[k][0]])
		_ok(is_equal_approx(Arena.reichweite_von(k), OHNE_KIT[k][1]), "%s ohne Kit: Reichweite %s statt %s" % [k, Arena.reichweite_von(k), OHNE_KIT[k][1]])
		_ok(not kap.keys().filter(func(x: String) -> bool: return x.begins_with(k + ":")).is_empty(), "%s ohne Kits in kapsel_je_art" % k)
	var jf: Dictionary = a.get("reichweite_je_figur", {})
	_ok(jf.size() == JE_FIGUR.size(), "reichweite_je_figur %s statt %s" % [jf, JE_FIGUR])
	for k in JE_FIGUR:
		for x in JE_FIGUR[k]:
			_ok(is_equal_approx(float(jf.get(k, {}).get(x, -1)), JE_FIGUR[k][x]), "%s %s: Reichweite je Figur %s statt %s" % [k, x, jf.get(k, {}).get(x), JE_FIGUR[k][x]])
			_ok(x in ang.get(k, []), "%s: Reichweite je Figur für %s, den sie nicht hat" % [k, x])
	for k in REGELSEITE:
		_ok(kap.has(kw.get(k, k)), "Art %s aus Regelseite 3 fehlt in kapsel_je_art" % k)
	# Regelzahlen (Regelseite 1, 2, 4, 6)
	_ok(int(a.get("sicht_grad", 0)) == 120 and int(a.get("kopf_drehen_grad", 0)) == 90, "Sichtfeld %s, Kopf drehen %s" % [a.get("sicht_grad"), a.get("kopf_drehen_grad")])
	_ok(is_equal_approx(float(a.get("schritt_m", 0)), 0.7), "Schritt %s statt 0,7" % a.get("schritt_m"))
	var wk: Dictionary = a.get("weg_ohne_kerben_schritte", {})
	_ok(int(wk.get("schnell", 0)) == 9 and int(wk.get("normal", 0)) == 6 and int(wk.get("langsam", 0)) == 3, "Weg ohne Kerben %s" % wk)
	var rd: Array = a.get("rand_m", [])
	# Chef 06.12. („Ja zu 1 bis 3“, DESIGN-GEGNER 11a): Rand 14 × 10, Schussweiten 18 / Wurf 10 / Netz 6 / Säure 4 (alt 10 × 8, 15 und 5)
	_ok(rd.size() == 2 and int(rd[0]) == 14 and int(rd[1]) == 10, "Rand %s" % [rd])
	_ok(is_equal_approx(float(a.get("schuss_ueber_m", 0)), 0.2), "Schuss über %s" % a.get("schuss_ueber_m"))
	var hv: Dictionary = a.get("hoehe_volk", {})
	_ok(hv.size() == 5 and is_equal_approx(float(hv.get("Mensch", 0)), 1.75) and is_equal_approx(float(a.get("frau_faktor", 0)), 0.93),
		"Höhe je Volk %s, Frauen %s" % [hv, a.get("frau_faktor")])
	print("KATALOG2188 %d Figuren, %d Fehler" % [figuren.size(), fehler])
	quit(1 if fehler > 0 else 0)

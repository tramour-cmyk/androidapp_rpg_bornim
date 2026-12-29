extends SceneTree
# Wurfmesser (Chef 28.12.2026, 15:44, 15:46), Messung, kein Test (nicht im Bau): Wurfmesser gegen Bogen gegen Nahkampf auf Heldenstufe
# 1 bis 6 im Kerbensystem, gespielt vom Vorschlag der Bedienung (kerbe.gd vorschlag), mit den mittleren Fertigkeiten der Rechnung 444.
#   ART=mess     Sieg %, Runden und Leben am Ende je Zelle; Fall mit „_u“: dazu Ungunst auf Bogen und Armbrust, solange ein Gegner
#                nah steht (arena.gd ungunst, fern_nah_ungunst; im Kerbensystem nicht gebaut, hier nur gerechnet)
#   ART=gleich   Gleichlauf: je Zelle eine Prüfsumme aller Meldungen und Leben, ohne Wurfmesser; vor und nach dem Bau vergleichen
# Aufruf im Ordner godot: ART=mess SIM=/pfad/sim.json [N=320] [NUR=KROGG] [FAELLE=a,b] godot --headless --path . -s res://tests/wurfmesser_mess.gd
# (SIM: tools/sim444/sim.py --ohne-wirtschaft --json /pfad/sim.json)

const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Brs = preload("res://regeln/brs.gd")
const Arena = preload("res://regeln/arena.gd")

const GEGNER := ["RUDEL", "KROGG", "GRIMM", "GRAK"]
## Fall -> [Herkunft, Hauptwaffe, zweite Waffe, Ungunst für Bogen und Armbrust, zieht nah die zweite Waffe und fern die erste]
const FAELLE := {
	"jk_bogen": ["Jägerkind", "shortbow", "", false, false], "jk_bogen_u": ["Jägerkind", "shortbow", "", true, false],
	"jk_dolch": ["Jägerkind", "dagger", "", false, false], "jk_messer": ["Jägerkind", "throwing_knife", "", false, false],
	"jk_messer_dolch": ["Jägerkind", "throwing_knife", "dagger", false, false],
	"jk_start": ["Jägerkind", "shortbow", "throwing_knife", false, true], "jk_start_u": ["Jägerkind", "shortbow", "throwing_knife", true, true],
	"ht_dolch": ["Herumtreiber", "dagger", "", false, false], "ht_messer_dolch": ["Herumtreiber", "throwing_knife", "dagger", false, false],
	"ws_schwert": ["Wachsoldat", "longsword", "", false, false], "ws_messer_schwert": ["Wachsoldat", "throwing_knife", "longsword", false, false]}
const HERKUENFTE := ["Wachsoldat", "Jägerkind", "Zauberlehrling", "Klosterschüler", "Kräutersammler", "Schmiedelehrling", "Herumtreiber"]


class KerbeUngunst extends "res://regeln/kerbe.gd":
	func treff_bonus(f: RefCounted, t: RefCounted, tun: String, antwort := false) -> Array:
		var r := super(f, t, tun, antwort)
		if String(r[0]) in ["Bogen", "Armbrust"]:
			r[1] = float(r[1]) + float(Arena.ungunst(m, f, t, true))
		return r


var tab: Dictionary
var skills := {}
var monsters := {}
var sim := {}


func _initialize() -> void:
	_lauf.call_deferred()


func _lauf() -> void:
	tab = Tabellen.lade()
	for s in tab.skills:
		skills[s.id] = s
	for mo in tab.monsters:
		monsters[mo.id] = mo
	var pfad := OS.get_environment("SIM")
	if pfad != "":
		sim = JSON.parse_string(FileAccess.get_file_as_string(pfad))["21"]
	var n := int(OS.get_environment("N")) if OS.get_environment("N") != "" else 320
	var nur := OS.get_environment("NUR")
	if OS.get_environment("ART") == "gleich":
		for hk in HERKUENFTE:
			for g in GEGNER:
				for zweite in ["", "dagger", "shortbow"]:
					var e := _messe([hk, "", zweite, false, zweite != ""], g, 3, n, true)
					print("GLEICH %s %s %s: %d Siege, %s" % [hk, g, zweite if zweite != "" else "-", e.siege, e.summe])
		quit(0)
		return
	var faelle: Array = Array(OS.get_environment("FAELLE").split(",", false)) if OS.get_environment("FAELLE") != "" else FAELLE.keys()
	print("je Zelle %d Kämpfe; Sieg %% · Runden bis Sieg · Leben am Ende %% der Siege; Ring wie werte.json kerbe rechnung" % n)
	for g in GEGNER:
		if nur != "" and g != nur:
			continue
		for fall in faelle:
			var zeile := "MESS %-6s %-18s" % [g, fall]
			var wuerfe := [0, 0]
			for s in range(1, 7):
				var e := _messe(FAELLE[fall], g, s, n, false)
				zeile += " | %3d · %4.1f · %3d" % [roundi(100.0 * e.siege / n), e.runden / maxf(1.0, e.siege), roundi(100.0 * e.leben / maxf(1.0, e.siege))]
				wuerfe = [wuerfe[0] + e.wuerfe, wuerfe[1] + e.weit]
			print(zeile + ("   Würfe %d, davon weiter als erlaubt %d" % wuerfe if wuerfe[0] > 0 else ""))
	quit(0)


func _stueck(base: String) -> Dictionary:
	return {"uid": 1, "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}


func _messe(fall: Array, g: String, s: int, n: int, summe: bool) -> Dictionary:
	var bh := BrsHeld.fuer_spiel("T", "Mensch", String(fall[0]))
	bh.zweite = null
	if String(fall[1]) != "":
		bh.anlegen(_stueck(String(fall[1])))
	if String(fall[2]) != "":
		bh.zweite = _stueck(String(fall[2]))
	var fert := {}
	if sim.has(fall[0]):
		var fb: Dictionary = sim[fall[0]]["fortschritt"]["fert_bei"]
		fert = (fb.get(str(s), {}) as Dictionary).duplicate()
		if fert.is_empty():
			fert = (fb[str(fb.keys().map(func(k): return int(k)).max())] as Dictionary).duplicate()
	if OS.get_environment("GLEICH_FERT") != "":     # der Rechnung fehlt die Übung mit der neuen Waffe: alle Waffen des Falls wie die Hauptwaffe der Herkunft
		var haupt := int(fert.get(String(Brs.lade()["herkuenfte"][fall[0]]["waffe"]), 0))
		for w in [fall[1], fall[2]]:
			if String(w) != "" and haupt > 0:
				fert[String(BrsHeld.WAFFE_GRUPPE.get(String(w), "Faustkampf"))] = haupt
	var ring: Array = Brs.lade()["kerbe"]["rechnung"]["ring"]
	var ring_wehr: Array = Brs.lade()["kerbe"]["rechnung"]["ring_wehr"]
	var spieler := RandomNumberGenerator.new()
	spieler.seed = hash([g, s])
	var react := func(_t, intent: Dictionary) -> String:
		var p: Array = ring_wehr if bool(intent.get("wehr", false)) else ring
		var r := spieler.randf()
		return Mars.PERFECT if r < float(p[0]) else (Mars.GOOD if r < float(p[0]) + float(p[1]) else Mars.NONE)
	var z := {"siege": 0, "runden": 0.0, "leben": 0.0, "summe": "", "wuerfe": 0, "weit": 0}
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_MD5)
	for i in n:
		var seed := s * 100003 + i * 7 + 1
		spieler.seed = seed
		var sheet: Dictionary = Aufruf.blatt(bh, bh.zweite)
		sheet.level = s
		sheet.brs = bh.kampfblatt(s, bh.getragen(), fert)
		var hero = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, int(sheet.brs.leben), sheet.second, skills)
		var mars = Mars.new([hero], Aufruf.gegner(g, monsters, Wuerfel.new(seed)), tab, Wuerfel.new(seed + 1), Wuerfel.new(seed + 2), 0, false)
		mars.kerbe = true
		var log: Array
		if bool(fall[3]):
			mars.gk = KerbeUngunst.new(mars)
			mars.gk.beginnen(react)
			log = mars._take_log()
		else:
			log = mars.start(react)
		var zuege := 0
		while mars.outcome == "ONGOING" and zuege < 200:
			zuege += 1
			if mars.has_method("leere_ablegen"):
				mars.leere_ablegen(hero)
			if bool(fall[4]) and mars.can_draw(hero):
				var nah: bool = mars.gk.gegner().any(func(x) -> bool: return mars.gk.ab(x, hero) == mars.gk.NAH)
				if nah != hero.drawn:
					log += mars.act(["draw"], react)
			var plan: Dictionary = mars.gk.vorschlag(mars.current())
			if String(plan.get("tun", "")) == mars.gk.WAFFE and hero.get("geworfen") != null and hero.wuerfe() > 0 and mars.by_id(String(plan.ziel)) != null:
				z.wuerfe += 1     # Abstand der eigenen Würfe gegen werte.json „schussweite_je“ „wurf“ (im Kerbensystem prüft das niemand)
				z.weit += int(Arena.luecke(mars, hero, mars.by_id(String(plan.ziel))) > float(Arena.w()["schussweite_je"]["wurf"]))
			log += mars.act(["KERBE", plan], react)
		if mars.outcome == "WON":
			z.siege += 1
			z.runden += mars.gk.runde
			z.leben += float(hero.hp) / maxf(1.0, hero.max_hp)
		if summe:
			ctx.update(("\n".join(log.map(func(e): return "%s|%s|%s" % [e.text, e.cue, str(e.roll)])) + "|%s|%d" % [mars.outcome, hero.hp]).to_utf8_buffer())
	z.summe = ctx.finish().hex_encode()
	return z

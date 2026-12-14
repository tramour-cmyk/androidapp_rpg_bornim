extends SceneTree
# Chef 14.12., 15:49 (Build 324: „in der 2D-Planung einen Weg angegeben, der wurde mir auch so angenommen, aber der Held läuft gar
# nicht so weit … nur 2/3 und dann geht er in Abwehr“): nimmt die Vorschau (kerbe.gd rechnung) einen Platz an, steht der Held nach dem
# Zug (held_zug) dort. Viele Plätze um drei Wölfe, je Platz Vorschau und Zug. GEHEN_ZIEL_GEGENPROBE=1: Soll umgekehrt (muss rot werden)
# Run: godot --headless --path godot -s res://tests/gehen_ziel.gd   (Exit 0 = alle gut)

const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Arena = preload("res://regeln/arena.gd")
const Brs = preload("res://regeln/brs.gd")

var tab: Dictionary
var skills := {}
var monsters := {}
var gegen := OS.get_environment("GEHEN_ZIEL_GEGENPROBE") != ""
const HERAN_LUFT := 0.1     # m, Rechengenauigkeit (siehe unten), keine Spielzahl


func _initialize() -> void:
	tab = Tabellen.lade()
	for s in tab.skills:
		skills[s.id] = s
	for mo in tab.monsters:
		monsters[mo.id] = mo
	var faelle := 0
	var schlecht := []
	for saat in range(1, 9):
		for i in 12:
			var m := _kampf(_held(), ["wolf", "wolf", "wolf"], saat)
			var h = m.all[0]
			m.gk.zug_beginnen(h)
			var a: Vector2 = Arena.punkt(m, h)
			var hin := a + Vector2.from_angle(TAU * i / 12.0 + saat) * (1.0 + 0.6 * (i % 6))
			var p := {"tun": Kerbe.WARTEN, "hin": hin, "haltung": Kerbe.WEHR}
			var r: Dictionary = m.gk.rechnung(h, p)
			if not bool(r["reicht"]) or bool(r.get("durchbruch", false)) or (r["pfad"] as PackedVector2Array).is_empty():
				continue
			var ziel: Vector2 = (r["pfad"] as PackedVector2Array)[-1]
			m.gk.held_zug(h, p)
			if not h.standing() or m.outcome != "ONGOING":
				continue
			faelle += 1
			var d := Arena.punkt(m, h).distance_to(ziel)
			if (d > 0.05) != gegen:
				schlecht.append("Saat %d Platz %d: Vorschau %s, steht %s (%.2f m daneben), Felder %d, Kerben vorher %d, Rest %d" % [saat, i, ziel, Arena.punkt(m, h), d, int(r["felder"]), int(r["weg_kerben"]) + int(r["halt"]), int(h.gl.bereit)])
	# 322.6 (Chef 15:44/15:49): Platz außer Reichweite, auch neben einem Gegner (mit Ziel): er geht so weit er kann, Vorschau = Endpunkt,
	# alle Kerben im Weg
	var weit_faelle := 0
	for saat in range(1, 9):
		for i in 6:
			var m := _kampf(_held(), ["wolf", "wolf", "wolf"], saat)
			var h = m.all[0]
			var g = m.all[1 + i % 3]
			m.gk.zug_beginnen(h)
			var k0 := int(h.gl.kerben)
			var mit_ziel := i >= 3
			# Plätze am fernen Rand (Arena 14 × 10 m, Held links) und hinter einem Gegner, mehr als freier Weg und alle Kerben
			var ecken := [Vector2(6.3, -4.2), Vector2(6.3, 4.2), Vector2(5.6, -0.4)]
			var hin: Vector2 = Arena.punkt(m, g) + Vector2(0.9, 0.25 * (i % 3 - 1)) if mit_ziel else ecken[i % 3] + Vector2(0.0, 0.1 * (saat % 3))
			var p := {"tun": Kerbe.WAFFE if mit_ziel else Kerbe.WARTEN, "hin": hin, "haltung": Kerbe.WEHR}
			if mit_ziel:
				p["ziel"] = g.id
			var r: Dictionary = m.gk.rechnung(h, p)
			if not bool(r.get("gekuerzt", false)) or bool(r.get("durchbruch", false)):
				continue
			var ziel: Vector2 = (r["pfad"] as PackedVector2Array)[-1]
			var ok_r := bool(r["reicht"]) and int(r["halt"]) == 0
			m.gk.held_zug(h, p)
			if not h.standing() or m.outcome != "ONGOING":
				continue
			faelle += 1
			weit_faelle += 1
			var d := Arena.punkt(m, h).distance_to(ziel)
			if (d > 0.05 or not ok_r or int(h.gl.bereit) != 0) != gegen:
				schlecht.append("Weit Saat %d Platz %d (Ziel %s): Vorschau %s reicht %s Rest %d, steht %s (%.2f m daneben), Kerben %d, Rest %d" % [saat, i, mit_ziel, ziel, r["reicht"], int(r["halt"]), Arena.punkt(m, h), d, k0, int(h.gl.bereit)])
	if weit_faelle < 10:
		schlecht.append("zu wenige Fälle außer Reichweite: %d" % weit_faelle)
	# Tipp auf einen Gegner (Heranrücken): die Vorschau zeichnet r.pfad; am Ende des Zugs steht er an dessen Ende
	for saat in range(1, 9):
		for gi in 3:
			var m := _kampf(_held(), ["wolf", "wolf", "wolf"], saat)
			var h = m.all[0]
			var g = m.all[1 + gi]
			m.gk.zug_beginnen(h)
			var p := {"tun": Kerbe.WAFFE, "ziel": g.id, "haltung": Kerbe.WEHR}
			var r: Dictionary = m.gk.rechnung(h, p)
			var pf: PackedVector2Array = r["pfad"]
			if pf.size() < 2:
				continue
			var ziel: Vector2 = pf[-1]
			m.gk.held_zug(h, p)
			if not h.standing() or m.outcome != "ONGOING":
				continue
			faelle += 1
			var d := Arena.punkt(m, h).distance_to(ziel)
			# Heranrücken rechnet die Vorschau mit ebene.gd heranruecken, der Zug je Feld (kerbe.gd _held_stueck); beide enden, wo er
			# trifft, gemessen bis 6 cm verschieden (Geist 0,45 m Halbmesser); erlaubt HERAN_LUFT
			if (d > HERAN_LUFT) != gegen:
				schlecht.append("Heran Saat %d Wolf %d: Vorschau %s, steht %s (%.2f m daneben), heran %s, Weg %d Kerben, Rest Vorschau %d, Rest %d" % [saat, gi, ziel, Arena.punkt(m, h), d, r.get("heran", true), int(r["weg_kerben"]), int(r["halt"]), int(h.gl.bereit)])
	for z in schlecht.slice(0, 12):
		print("FALSCH ", z)
	var gut := faelle >= 20 and schlecht.is_empty()
	print("GEHENZIEL %s: %d Plätze von der Vorschau angenommen, %d nicht erreicht" % ["gut" if gut else "FALSCH", faelle, schlecht.size() if not gegen else faelle - schlecht.size()])
	quit(0 if gut else 1)


func _react() -> Callable:
	return func(_t, _i) -> String: return Mars.NONE


func _held() -> Mars.Fighter:
	var W := Brs.lade()
	var k := {"stufe": 2, "werte": {"kraft": 5, "gewandtheit": 4, "zaehigkeit": 5, "verstand": 3, "wille": 4, "wahrnehmung": 4},
		"fert": {"Einhänder": 10, "Ausweichen": 10}, "herkunft": "Wachsoldat", "ruestung": {"art": "keine"},
		"schild": {}, "faehigkeiten": [], "waffe": {"gruppe": "Einhänder", "art": W.waffen["Einhänder"].art}, "leben": 500, "mana": 40, "volk": "Mensch"}
	var sheet: Dictionary = (tab.probe.FIGHTER.hero.hero as Dictionary).duplicate(true)
	sheet.main = {"id": "x", "de": "x", "en": "x", "atk": 0, "dmg": [1, 4, 0], "ranged": false, "reach": false, "two": false, "type": "SLASHING"}
	sheet.second = null
	sheet.level = 2
	sheet.skills = []
	sheet.sp = 0
	sheet.sp_max = 0
	sheet.schild = ""
	sheet.brs = k
	return Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), sheet, 500, null, skills)


func _kampf(h, ids: Array, saat: int) -> Mars:
	var foes := []
	for i in ids.size():
		var mo: Dictionary = (monsters[ids[i]] as Dictionary).duplicate(true)
		mo.erase("special")
		foes.append(Mars.monster_fighter("g%d" % i, Vector2i(i % 2, i / 2), mo, 1))
	var m := Mars.new([h], foes, tab, Wuerfel.new(saat), Wuerfel.new(8), 0, false, "NORMAL")
	m.kerbe = true
	m.gk = Kerbe.new(m)
	m.gk.react = _react()
	m.gk._einrichten()
	m.gk.runde = 1
	for f in foes:
		f.max_hp = 999
		f.hp = 999
	return m

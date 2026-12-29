extends SceneTree
# Schild bei Zweitwaffe (Chef 29.12., 12:49): der Schild zählt, solange die geführte Waffe nicht
# zweihändig ist, für Abwehr, Schutzwert und Schildwall, wie das Bild ihn am Arm zeigt (figur.gd _schild).
# Aufruf im Ordner godot: --headless --path . -s res://tests/schild_zweitwaffe.gd   (Ende 0 = alles richtig)

const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const BrsKampf = preload("res://regeln/brs_kampf.gd")
const Brs = preload("res://regeln/brs.gd")

## trifft immer, nie kritisch, mittlere Streuung
class Fest:
	extends "res://regeln/wuerfel.gd"
	func randf() -> float:
		return 0.5

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER ", was)

func _initialize() -> void: _lauf.call_deferred()

func _stueck(base: String) -> Dictionary:
	return {"uid": 1, "base": base, "rarity": "COMMON", "ilvl": 1, "guete": 0, "rolls": [], "unique": null, "name_seed": 0}

func _lauf() -> void:
	var tab: Dictionary = Tabellen.lade()
	var mon := {}
	for mo in tab.monsters: mon[mo.id] = mo
	# [zweite Waffe, gezogen, der Schild zählt]
	for fall: Array in [["dagger", false, true], ["dagger", true, true], ["throwing_knife", true, true], ["greatsword", false, true],
			["greatsword", true, false], ["shortbow", true, false]]:
		var bh := BrsHeld.fuer_spiel("T", "Mensch", "Wachsoldat")
		bh.zweite = _stueck(String(fall[0]))
		var blatt: Dictionary = Aufruf.blatt(bh, bh.zweite)
		blatt.brs = bh.kampfblatt(1, bh.getragen(), {})
		var f = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), blatt, int(blatt.brs.leben), blatt.second, {})
		var g = Mars.monster_fighter("g0", Vector2i(0, 0), (mon["wolf"] as Dictionary).duplicate(true), 1)
		var kampf := Mars.new([f], [g], tab, Wuerfel.new(7), Wuerfel.new(8), 0, false, "NORMAL")
		f.drawn = bool(fall[1])
		var was := "%s, %s" % [fall[0], "gezogen" if fall[1] else "nicht gezogen"]
		pruefe(bool(f.b.get("schild", false)), was + ": der Held trägt einen Schild")
		pruefe(f.schild_in_hand() == bool(fall[2]), was + ": Schild zählt %s" % f.schild_in_hand())
		pruefe(kampf._handlung_passt(f, "H_SCHILDWALL") == bool(fall[2]), was + ": Schildwall")
	# [[Hauptwaffe], [gezogene zweite Waffe]], je Abwehrwert und Schaden; Schildfertigkeit 40, die Chance ist auf ganze Prozent gerundet
	var dolch := _zahlen(tab, mon, "dagger")
	var zweih := _zahlen(tab, mon, "greatsword")
	print("SCHILDZWEIT Zahlen: Dolch %s, Zweihänder %s" % [dolch, zweih])
	pruefe(absf(float(dolch[1][0]) - 40.0) <= 1.0 and int(dolch[1][1]) == int(dolch[0][1]), "Dolch gezogen: Abwehr und Schaden nicht wie mit der Hauptwaffe")
	pruefe(float(zweih[1][0]) < 20.0 and int(zweih[1][1]) > int(zweih[0][1]), "Zweihänder gezogen: der Schild zählt noch")
	print("SCHILDZWEIT %d Fehler" % fehler)
	quit(1 if fehler else 0)


## Abwehr und Schutzwert an einem echten Treffer im Kerbenweg (auf_held): je Waffe [Abwehrwert aus der Trefferchance (Größe der
## Figur herausgerechnet), Schaden]; der Held wechselt nur die Waffe, der Wolf bleibt derselbe
func _zahlen(tab: Dictionary, mon: Dictionary, zweite: String) -> Array:
	var bh := BrsHeld.fuer_spiel("T", "Mensch", "Wachsoldat")
	bh.zweite = _stueck(zweite)
	var blatt: Dictionary = Aufruf.blatt(bh, bh.zweite)
	blatt.brs = bh.kampfblatt(1, bh.getragen(), {"Schild": 40.0})
	var f = Mars.hero_fighter("hero", "PARTY", Vector2i(Mars.FRONT, 0), blatt, 500, blatt.second, {})
	var g = Mars.monster_fighter("g0", Mars.SPOTS[0], (mon["wolf"] as Dictionary).duplicate(true), 500)
	var m := Mars.new([f], [g], tab, Fest.new(3), Wuerfel.new(8), 0, false, "NORMAL")
	m.gk = Kerbe.new(m)
	m.gk._einrichten()
	g.b.schaden = 200.0
	var aus := []
	for gezogen: bool in [false, true]:
		f.drawn = gezogen
		f.hp = 500
		var chance := []
		m.listener = func(e: Variant) -> void:
			if e.roll != null and chance.is_empty():
				chance.append(int(e.roll[3]))
		m.gk.auf_held(g, f, 1.0, false, 0.0, false)
		var ohne := Brs.trefferchance(float(g.b.angriff), 0.0, m.groesse_bonus(g, f))
		aus.append([(ohne * 100.0 - chance[0]) / float(BrsKampf.w()["kampf"]["trefferchance_je_punkt"]), 500 - int(f.hp)])
	m.listener = Callable()
	return aus

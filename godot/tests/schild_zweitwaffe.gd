extends SceneTree
# Vorschlag Schild bei Zweitwaffe (Bello 29.12., Abnahme beim Chef offen): der Schild zählt, solange die geführte Waffe nicht
# zweihändig ist, für Abwehr, Schutzwert und Schildwall, wie das Bild ihn am Arm zeigt (figur.gd _schild).
# Aufruf im Ordner godot: --headless --path . -s res://tests/schild_zweitwaffe.gd   (Ende 0 = alles richtig)

const Aufruf = preload("res://kampf/aufruf.gd")
const Mars = preload("res://regeln/mars.gd")
const Wuerfel = preload("res://regeln/wuerfel.gd")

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
	print("SCHILDZWEIT %d Fehler" % fehler)
	quit(1 if fehler else 0)

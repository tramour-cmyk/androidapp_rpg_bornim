extends "res://tests/zauber_alle.gd"
# Jede Kampfhandlung (Mars.HANDLUNG) mit derselben Bedienung wie die Zauber; Ablauf und Prüfungen in zauber_alle.gd. Held und Söldner
# tragen der Reihe nach die Waffen, die sie freigeben.
# Run: godot --headless --path godot --fixed-fps 30 -s res://tests/handlungen_alle.gd   -> „HANDLUNGENALLE 0 Fehler“

## Waffen, die zusammen alle Kampfhandlungen freigeben: [Waffe des Helden, seine andere Hand, Waffe des Söldners]
const PAARE := [["longsword", "shield", "dagger"], ["quarterstaff", "", "spear"], ["", "", "shortbow"], ["light_crossbow", "", "throwing_knife"],
	["greataxe", "", "longsword"]]


func _name() -> String:
	return "HANDLUNGENALLE"


func _teil() -> Array:
	var fert := {}
	for h: Variant in Mars.BrsKampf.w()["handlungen"].values():
		if h is Dictionary and h.get("fertigkeit") != null:
			fert[String(h["fertigkeit"])] = 60
	for gegner: String in ["SPINNE", "WOLVES"]:
		for p: Array in PAARE:
			await _alle(gegner, _held("Wachsoldat", p[0], p[1], fert), _held("Wachsoldat", p[2], "", fert),
				Mars.HANDLUNG.keys().filter(func(s: String) -> bool: return s != "H_KRAFT" or p[2] == "dagger"))     # Kraft schöpfen können alle: einmal genügt
	return Mars.HANDLUNG.keys()

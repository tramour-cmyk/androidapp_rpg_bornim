extends SceneTree
# E5 (App-Symbol im Store-Paket): Fehlt eine Bilddatei, nimmt Godot still den Godot-Kopf; der Bau bleibt grün. Prüft: (1) das
# Preset „Android Release“ nennt alle vier Ebenen, jede lässt sich laden und hat das Maß aus ihrem Namen; (2) der Hintergrund ist
# deckend, Vordergrund und einfarbige Ebene haben Durchsicht, und ihr Motiv liegt in der Schutzzone, die kein Handy beschneidet;
# (3) der Testbuild bleibt ohne Eintrag.
# Aufruf: im Ordner godot mit -s res://tests/symbol_622.gd -> „SYMBOL622 0 Fehler“ (Exit 0)

## Eintrag im Preset -> muss Durchsicht haben
const EBENEN := {"launcher_icons/main_192x192": false, "launcher_icons/adaptive_foreground_432x432": true,
	"launcher_icons/adaptive_background_432x432": false, "launcher_icons/adaptive_monochrome_432x432": true}
## Schutzzone laut Android: Kreis mit 66 von 108 dp Durchmesser
const SCHUTZ := 66.0 / 108.0

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	if not ok:
		fehler += 1
		print("FEHLER 622: ", was)

## größter Abstand eines sichtbaren Punktes von der Mitte, als Anteil der halben Kante
func reichweite(b: Image) -> float:
	var mitte := Vector2(b.get_size()) / 2.0
	var weit := 0.0
	for y in b.get_height():
		for x in b.get_width():
			if b.get_pixel(x, y).a > 0.1: weit = maxf(weit, (Vector2(x + 0.5, y + 0.5) - mitte).length())
	return weit / mitte.x

func _initialize() -> void:
	var c := ConfigFile.new()
	pruefe(c.load("res://export_presets.cfg") == OK, "export_presets.cfg lässt sich nicht lesen")
	for s in c.get_sections():
		if s.ends_with(".options"): continue
		var name := String(c.get_value(s, "name", ""))
		for k: String in EBENEN:
			var pfad := String(c.get_value(s + ".options", k, ""))
			if name != "Android Release":
				pruefe(pfad == "", "Preset „%s“ hat %s" % [name, k])
				continue
			var b := Image.new()
			if pfad == "" or b.load(ProjectSettings.globalize_path(pfad)) != OK:
				pruefe(false, "%s: „%s“ lässt sich nicht laden" % [k, pfad])
				continue
			var kante := k.get_slice("x", k.get_slice_count("x") - 1).to_int()
			pruefe(b.get_size() == Vector2i(kante, kante), "%s: %s statt %d" % [k, b.get_size(), kante])
			pruefe((b.detect_alpha() != Image.ALPHA_NONE) == EBENEN[k], "%s: Durchsicht falsch" % k)
			if EBENEN[k]:
				var w := reichweite(b)
				pruefe(w > 0.0 and w <= SCHUTZ, "%s: Motiv reicht bis %.2f, Schutzzone %.2f" % [k, w, SCHUTZ])
	print("SYMBOL622 %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

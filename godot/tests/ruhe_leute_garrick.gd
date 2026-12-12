extends SceneTree
# Garrick am Feuer (Chef 11.12., 06:29: „die ganze Zeit die Hand an seinen Kopf und macht sie wieder weg … Nonstop“): im echten Spiel
# je Ort alle stehenden Leute drei Minuten Spielzeit beobachten. Jede Ruhebewegung ausser Stehen muss nach ihrer Laenge zurueck ins
# Stehen (leute.gd 397, Gebiet.ruhe_naechste); Ursache war die Bedingung „pause beginnt mit Stehen“, die Ruhe_Trinken, Ruhe_Greifen,
# Gesten … nicht kannte. Gibt je Person die Folge aus (RUHE <id>: Bewegung Sekunden …), damit man sieht, wer was tut.
# Aufruf im Ordner godot (braucht die Kaufmodelle): godot --headless --fixed-fps 30 --path . -s res://tests/ruhe_leute_garrick.gd

const ORTE := [["forest", Vector2i(10, 10)], ["village", Vector2i(20, 12)], ["inn", Vector2i(-1, -1)], ["shop", Vector2i(-1, -1)],
	["elder", Vector2i(-1, -1)], ["temple", Vector2i(-1, -1)]]
const DAUER := 180.0   # s Spielzeit je Ort

var spiel
var fehler := 0
var nacht := false
var gesehen := {}

func _initialize() -> void:
	_lauf.call_deferred()

func _lauf() -> void:
	if not FileAccess.file_exists("res://daten/bewegungen.bin"):
		print("ohne Kaufmodelle (daten/bewegungen.bin)"); quit(0); return
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 10 * 60
	for o in ORTE:
		await ort(String(o[0]), o[1])
	# 11.12. nachts: Garrick sitzt auch am Boden (daten/ruhe.json nacht)
	spiel.licht.umschalten()
	spiel.zustand.minuten = 23 * 60
	nacht = true
	await ort("forest", Vector2i(10, 10))
	for n in ["Hocken", "Stehen_2"]:
		if not gesehen.has("forest/garrick/" + n): fehler += 1; print("FEHLER garrick tags ohne %s" % n)
	for n in ["Bodensitz_rein", "Bodensitz", "Bodensitz_raus"]:
		if not gesehen.has("forest-nacht/garrick/" + n): fehler += 1; print("FEHLER garrick nachts ohne %s" % n)
	print("RUHELEUTE %d Fehler" % fehler)
	quit(1 if fehler else 0)

func ort(id: String, t: Vector2i) -> void:
	if t.x < 0:
		var k := Karte.lade(id)
		for y in k.hoehe:
			for x in k.breite:
				if t.x < 0 and k.begehbar(Vector2i(x, y)): t = Vector2i(x, y)
	spiel.betrete(id, t, "DOWN")
	for i in 5: await process_frame
	if spiel.herde: spiel.herde.aus = true
	var leute: Array = spiel.leute.get_children().filter(func(l): return l is Leute and l.anim != null and not l.monster)
	var folge := {}      # id -> [[pause, s]]
	for l in leute: folge[l] = []
	var dt := 1.0 / 30.0
	for f in int(DAUER * 30.0):
		await process_frame
		for l in leute:
			if not l.visible or not l.sitzt.is_empty() or not l.taetig.is_empty() or l.ziel.x >= 0: continue
			var fo: Array = folge[l]
			if fo.is_empty() or fo[fo.size() - 1][0] != l.pause: fo.append([l.pause, 0.0])
			fo[fo.size() - 1][1] += dt
	for l in leute:
		var pid := String(l.daten.get("person", l.daten.get("id", "")))
		var fo: Array = folge[l]
		for e in fo: gesehen["%s%s/%s/%s" % [id, "-nacht" if nacht else "", pid, e[0]]] = true
		print("RUHE %s%s/%s: %s" % [id, "-nacht" if nacht else "", pid, " ".join(PackedStringArray(fo.map(func(e): return "%s %.1f" % [e[0], e[1]])))])
		for i in fo.size():
			var n := String(fo[i][0])
			if n == "Stehen" or not l.anim.has_animation(n) or i == fo.size() - 1: continue
			var soll: float = l.anim.get_animation(n).length * folge_mal(n)
			if float(fo[i][1]) > soll * 2.0 + 1.0:
				fehler += 1
				print("FEHLER %s: %s %.1f s statt %.1f s (haengt fest)" % [pid, n, fo[i][1], soll])
		var letzt: Array = fo[fo.size() - 1] if not fo.is_empty() else ["", 0.0]
		if letzt[0] != "Stehen" and l.anim.has_animation(String(letzt[0])) and float(letzt[1]) > l.anim.get_animation(String(letzt[0])).length * folge_mal(String(letzt[0])) * 2.0 + 1.0:
			fehler += 1
			print("FEHLER %s: endet in %s seit %.1f s (haengt fest)" % [pid, letzt[0], letzt[1]])

## Folgen (daten/ruhe.json) laufen ihre Schleife mehrmals: hoechstens so oft
func folge_mal(n: String) -> float:
	var f: Dictionary = Leute.ruhe_daten().get("folgen", {}).get(n, {})
	if f.is_empty(): return 1.0
	return maxf(float(f.get("schleifen", [1, 1])[1]), float(f.get("schleifen_nacht", [1, 1])[1]))

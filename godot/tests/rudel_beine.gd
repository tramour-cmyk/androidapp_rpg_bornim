extends "res://probe/rudel_ruhig_film.gd"
# Beine zum Weg (Chef 29.12., Testbuild 335; Prüfer am Film: ein Goblin ging auf der Stelle und glitt rückwärts): ein Rudel jeder Art geht
# mit seinem Anführer durch den Wald, mit Figuren. Gemessen je Begleiter und Bild: der wirkliche Weg gegen den, den seine Beine gehen
# (Bewegung mal ihr Tempo, längs des Leibs). Fehler, wenn er mehr als GLEIT je Gangmeter gleitet, länger als LEER am Stück geht, ohne
# voranzukommen, oder quer zum Leib läuft; und wenn ein Goblin oder Kobold im Stehen weder atmet noch den Kopf dreht.
# Aufruf: godot --headless --fixed-fps 30 -s res://tests/rudel_beine.gd; maßgeblich ist die Zeile RUDELBEINE.

const GLEIT := 0.12           # m je Meter Weg, die Beine und Weg auseinandergehen
const LEER := 0.35            # s
const QUER := 0.3             # s am Stück merklich schräger zum Leib als 45 Grad
const KOPF := 40.0            # Grad: wer keine eigene Ruhebewegung hat (Goblin, Kobold), atmet und sieht sich im Stehen um
const STAND := 2.5           # s: wer kürzer steht, muss sich noch nicht umgesehen haben
const SZENEN := [
	["goblin", "9 21", 5, 14.0, "6 18,6 19,6 20,6 21,5 22|5 22,6 21,6 20,7 19|7 19,6 19,6 20,6 21"],
	["wolf", "9 22", 5, 14.0, "10 25,9 25,8 25,7 24|7 24,8 24,9 24,10 24|10 24,10 25,9 26,8 26"],
	["goblin", "9 21", 8, 14.0, "7 24,8 24,9 24,10 24|10 24,9 24,8 24,7 24|7 24,8 25,9 25,10 25"],
	["wolf", "9 21", 8, 14.0, "6 18,6 19,6 20,6 21,5 22|5 22,6 21,6 20,7 19|7 19,6 19,6 20,6 21"],
	["kobold", "9 21", 3, 14.0, "6 18,6 19,6 20,6 21,5 22|5 22,6 21,6 20,7 19|7 19,6 19,6 20,6 21"]]
var fehler := 0

func _lauf() -> void:
	OS.set_environment("FILM", ";".join(SZENEN.map(func(s: Array) -> String: return "|".join(s.map(func(x: Variant) -> String: return str(x))))))
	await super()

func _schluss() -> void:
	print("RUDELBEINE %d Fehler" % fehler)
	quit(1 if fehler else 0)

func _spiele(art: String, sek: float, gaenge: Array) -> int:
	var s: Streuner = spiel.herde.liste[0]
	var akte := {}
	_fuehre(s, sek, gaenge)
	for i in int(sek * 30.0):
		await process_frame
		for b: Begleiter in s.gefolge:
			if not b.wach or b.figur == null: continue
			if not akte.has(b):
				akte[b] = {"ort": b.ort, "gleit": 0.0, "weg": 0.0, "leer": 0.0, "leer_max": 0.0, "quer": 0.0, "quer_max": 0.0, "wo": 0.0, "kopf": 0.0, "steht": 0.0, "steht_max": 0.0}
				continue
			var a: Dictionary = akte[b]
			if not b.is_visible_in_tree():      # ungesehen läuft nur der Weg weiter, die Bewegung ruht (begleiter.gd _bild)
				a.ort = b.ort
				a.leer = 0.0
				a.quer = 0.0
				a.steht = 0.0
				continue
			var v: Vector2 = (b.ort - a.ort) * 30.0
			a.ort = b.ort
			var nm := String(b.figur.anim.current_animation)
			var geht := nm in ["Gehen", "Rennen", "Zurück"]
			var bein: float = b.figur._mps(nm) * b.figur.anim.speed_scale * (-1.0 if nm == "Zurück" else 1.0) if geht and not b.tritt_dreht else 0.0
			a.steht = 0.0 if geht or not b.is_visible_in_tree() else a.steht + 1.0 / 30.0
			a.steht_max = maxf(a.steht_max, a.steht)
			a.kopf = maxf(a.kopf, absf(_kopf(b)))
			var laengs := v.dot(Begleiter.achse(b.gedreht))
			var g := absf(v.length() * (-1.0 if laengs < 0.0 else 1.0) - bein) / 30.0
			a.weg += v.length() / 30.0
			a.gleit += v.length() / 30.0 if b.tritt_dreht else g      # tritt er auf der Stelle, geht er nirgendwohin
			a.leer = a.leer + 1.0 / 30.0 if geht and not b.tritt_dreht and absf(bein) > 0.1 and v.length() < 0.05 else 0.0
			if a.leer > a.leer_max: a.leer_max = a.leer; a.wo = i / 30.0
			a.quer = a.quer + 1.0 / 30.0 if v.length() > 0.2 and absf(laengs) < v.length() * 0.7 else 0.0
			a.quer_max = maxf(a.quer_max, a.quer)
	for b: Begleiter in akte:
		var a: Dictionary = akte[b]
		var gut: bool = a.weg > 1.0 and a.gleit < GLEIT * a.weg and a.leer_max < LEER and a.quer_max < QUER and (b._gesten().size() > 0 or b.atem != null and (a.kopf > KOPF or a.steht_max < STAND))
		print("RUDELBEINE %s %s nr=%d: %.1f m, Beine und Weg %.2f m auseinander (unter %.2f), geht auf der Stelle höchstens %.2f s (unter %.2f, bei %.1f s), quer höchstens %.2f s (unter %.2f), steht bis %.1f s, Kopf dreht bis %.0f Grad%s" % [
			"gut   " if gut else "FEHLER", art, b.reihe, a.weg, a.gleit, GLEIT * a.weg, a.leer_max, LEER, a.wo, a.quer_max, QUER, a.steht_max, a.kopf, "" if b.atem == null else ", atmet"])
		if not gut: fehler += 1
	return 0

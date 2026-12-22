extends SceneTree
# Vergleichstest „mit Speicher gegen frisch“ für _mit_schichten() in figur.gd.
# Prüft während eines kompletten Kampfs jeden Cache-Treffer gegen eine frische Schichtauswertung;
# jede Abweichung > 1 mm (CACHE_DIFF) schlägt fehl. Nicht in logik.txt / CI (eigenständiger Prüflauf).
# Aufruf: godot --headless --path godot --fixed-fps 60 -s res://tests/schichten_cache_vergleich.gd
#   (KLASSE, SOELDNER, GEGNER, SAAT über Umgebungsvariablen wie treffer_waffe_9.gd)

const Probe = preload("res://kampf/probe.gd")
const Figur = preload("res://kampf/figur.gd")
const MAX_BILDER := 40000


func _initialize() -> void:
	_lauf.call_deferred()


func _env(n: String, vorgabe: String) -> String:
	var v: String = OS.get_environment(n)
	return v if v != "" else vorgabe


func _lauf() -> void:
	Figur.cache_pruefen = true
	Figur.cache_pruef_treffer = 0
	Figur.cache_pruef_neu = 0
	Figur.cache_pruef_ueber_1mm = 0
	Figur.cache_pruef_ueber_2cm = 0
	Figur.cache_pruef_max_m = 0.0

	var p: Node = Probe.new()
	p.set("hero_cls", _env("KLASSE", "FIGHTER"))
	var sld: String = OS.get_environment("SOELDNER")
	p.set("ohne_soeldner", sld == "")
	p.set("merc_cls", sld if sld != "" else "FIGHTER")
	p.set("foe", _env("GEGNER", "GRAK"))
	root.add_child(p)
	await process_frame
	p.call("_start", int(_env("SAAT", "1")))
	for i: int in 12:
		await process_frame

	var kf: Variant = p.get("fight")
	var m: Variant = kf.mars
	for f: Variant in m.all:
		if f.side == "PARTY":
			f.auto = true
	kf.flaggen[kf.ui.HINWEIS_KERBEN] = true
	kf.ui.tip_schliessen()

	var n: int = 0
	var zuege: int = 0
	while n < MAX_BILDER:
		await process_frame
		n += 1
		if kf.busy or kf.playing or not kf.beats.is_empty():
			continue
		if m.outcome != "ONGOING":
			break
		kf.go_on()
		zuege += 1

	var ok: bool = Figur.cache_pruef_treffer > 0 and Figur.cache_pruef_ueber_1mm == 0 and Figur.cache_pruef_ueber_2cm == 0
	print("CACHE_VERGLEICH|treffer=%d|neu=%d|ueber_1mm=%d|ueber_2cm=%d|max_m=%.7f|bilder=%d|zuege=%d|ausgang=%s" % [
		Figur.cache_pruef_treffer, Figur.cache_pruef_neu, Figur.cache_pruef_ueber_1mm,
		Figur.cache_pruef_ueber_2cm, Figur.cache_pruef_max_m, n, zuege, str(m.outcome)])
	quit(0 if ok else 1)

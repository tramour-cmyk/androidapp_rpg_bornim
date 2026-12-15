extends SceneTree
# Messwerkzeug am Rechner, nicht in den Läufen (Chef 14.12., 17:19). Chef 15.12., 21:14: Leuchtfunke im Tempel zu tief, draußen richtig;
# 21:25 „Ja, zum Leuchtfunken in Räumen“ (über dem Kopf wie draußen). Bild im Tempel 4/4 und vor dem Tempel im Dorf 28/21, morgens,
# Funke an. Gibt die Höhe des Funkens über den Füßen aus.
# Aufruf im Ordner godot: xvfb-run -a ~/godot/godot --rendering-driver vulkan --rendering-method mobile --path . --resolution 540x1170
#   -s res://tests/bild_funke_raum.gd -- <ordner>

const PLATZ := 4
var spiel

func _initialize() -> void:
	_lauf.call_deferred()

func _warte(n: int) -> void:
	for i in n: await process_frame

func _bild(name: String, ordner: String) -> void:
	await _warte(150)
	var h = spiel.held
	var hoehe: float = h.funke.global_position.y - h.global_position.y if h.funke else -1.0
	print("FUNKERAUM %s: im_raum %s, Funke sichtbar %s, Höhe über den Füßen %.2f m" % [name, h.im_raum, h.funke != null and h.funke.visible, hoehe])
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ordner.path_join(name + ".png"))

func _lauf() -> void:
	var a := OS.get_cmdline_user_args()
	var ordner: String = a[0] if a.size() > 0 else "user://"
	var z := Zustand.new()
	z.setze(Geschichte.INTRO_DONE)
	z.minuten = 6 * 60 + 41
	z.funke = true
	var hw := BrsHeld.neu()
	hw.voll()
	Spielstand.platz = PLATZ
	Spielstand.speichere(z, hw, {"karte": "temple", "x": 4, "y": 4, "blick": "DOWN"})
	Herde.beachten_nicht = true
	spiel = load("res://spiel.tscn").instantiate()
	spiel.neu_brs = {"platz": PLATZ, "laden": true}
	root.add_child(spiel)
	await _bild("tempel", ordner)
	await spiel.test_tat("teleport", ["village", 28, 21, "DOWN"])
	await _bild("draussen", ordner)
	quit(0)

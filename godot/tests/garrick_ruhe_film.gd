extends SceneTree
# Garrick am Feuer, Ruhebewegungen (Chef 11.12., 06:29: „genau eine Bewegung … Hand an Kopf“): Film zur Abnahme, Spielkamera nah auf
# Garrick, der Held steht abseits (sonst schaut Garrick her und steht auf). Die Folge ist fuer den Film vorgegeben und gekuerzt, damit
# alles in etwa 15 s passt; im Spiel waehlt der Zufall (leute.gd, daten/ruhe.json) und die Pausen im Stehen sind 5-10 s.
#   tag:   Stehen, Spaehen (Stehen_2), Hocken am Feuer, Greifen
#   nacht: Stehen, Hinsetzen am Boden, Sitzen, Aufstehen, Spaehen
# Aufruf im Ordner godot (braucht die Kaufmodelle):
#   VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a -s "-screen 0 540x1170x24" godot --rendering-driver vulkan
#   --rendering-method mobile --path . --resolution 540x1170 --write-movie <datei>.avi --fixed-fps 30 -s res://tests/garrick_ruhe_film.gd -- --tag|--nacht

var spiel
var g: Leute
var nacht := false

func _initialize() -> void:
	nacht = "--nacht" in OS.get_cmdline_user_args()
	_lauf.call_deferred()

func warte(s: float) -> void:
	for i in maxi(1, roundi(s * 30.0)):
		await process_frame
		if spiel.ui.textfeld: spiel.ui.textfeld.visible = false

## Garrick spielt n (eine Folge aus daten/ruhe.json mit rein und raus), die Schleife s Sekunden lang
func zeige(n: String, s: float) -> void:
	g.ruhe_folge.clear()
	g.ruhe_raus = ""
	g.pause = n
	g.folge_an()
	if g.ruhe_folge.is_empty():
		g.ruhe_bis = s if Leute.ruhe_daten().get("folgen", {}).has(n) else g.anim.get_animation(n).length
	else:
		g.ruhe_folge[0][1] = s
	var dauer: float = g.ruhe_bis
	for f in g.ruhe_folge: dauer += float(f[1])
	print("GARRICKRUHE %s %.1f s" % [n, dauer])
	await warte(dauer + 0.1)

func stehe(s: float) -> void:
	g.pause = "Stehen"
	g.ruhe_folge.clear()
	g.ruhe_bis = s + 1.0
	await warte(s)

func _lauf() -> void:
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 23 * 60 if nacht else 10 * 60
	if nacht: spiel.licht.umschalten()
	spiel.betrete("forest", Vector2i(14, 10), "LEFT")   # nachts sieht der Held nur 4 Kacheln weit (nebel.zeigt)
	for i in 5: await process_frame
	spiel.ui.visible = false
	if spiel.herde: spiel.herde.aus = true
	for l in spiel.leute.get_children():
		if l is Leute and String(l.daten.get("id", "")) == "garrick": g = l
	if g == null:
		print("GARRICKRUHE kein Garrick"); quit(1); return
	spiel.kamera.ziel = g
	if not spiel.kamera.nah: spiel.kamera.nah_fern()
	spiel.kamera.springe()
	await stehe(1.5)
	if nacht:
		await zeige("Bodensitz", 5.0)
		await stehe(1.5)
		await zeige("Stehen_2", 0.0)
	else:
		await zeige("Stehen_2", 0.0)
		await stehe(1.2)
		await zeige("Hocken", 4.5)
		await stehe(1.2)
		await zeige("Ruhe_Greifen", 0.0)
	await stehe(0.8)
	print("GARRICKRUHE fertig")
	quit(0)

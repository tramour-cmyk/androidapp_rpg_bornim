extends SceneTree
# Garrick am Feuer, Ruhebewegungen (Chef 11.12., 06:29 „genau eine Bewegung“; 07:34 „Eindüsen am Feuer, Erstocher dem Feuer … Was soll
# ich sehen?“): Film zur Abnahme, Spielkamera nah auf Garrick, der Held steht abseits (sonst schaut Garrick her und steht auf; nachts
# sieht der Held nur 4 Kacheln weit, nebel.zeigt). Jede Bewegung mit ihrem Namen im Bild (oben). Die Folge ist fuer den Film vorgegeben
# und gekuerzt; im Spiel waehlt der Zufall (leute.gd, daten/ruhe.json), dazwischen 5-10 s Stehen.
#   --tag:   Spaehen, Haende waermen, Greifen, Hocken mit Stochern, Trinken
#   --nacht: Hinsetzen, Sitzen und Einnicken, Aufstehen, Spaehen
#   --probe: Haende waermen A (Spell_Double_Idle) und B (Idle_Torch) nebeneinander in der Zeit
# Aufruf im Ordner godot (braucht die Kaufmodelle):
#   VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a -s "-screen 0 540x1170x24" godot --rendering-driver vulkan
#   --rendering-method mobile --path . --resolution 540x1170 --write-movie <datei>.avi --fixed-fps 30 -s res://tests/garrick_ruhe_film.gd -- --tag

const NAMEN := {"Stehen": "Stehen (Pause)", "Stehen_2": "Spähen, umsehen", "Waermen": "Hände am Feuer wärmen", "Waermen_2": "Hände wärmen B",
	"Ruhe_Greifen": "Zum Feuer greifen", "Ruhe_Trinken": "Trinken", "Hocken_rein": "Hinhocken", "Hocken": "Am Feuer hocken",
	"Schueren": "In der Glut stochern", "Hocken_raus": "Aufstehen", "Bodensitz_rein": "Hinsetzen", "Bodensitz": "Am Boden sitzen",
	"Bodensitz_raus": "Aufstehen"}

var spiel
var g: Leute
var art := "tag"
var schild: Label

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a in ["--tag", "--nacht", "--probe"]: art = a.substr(2)
	_lauf.call_deferred()

func warte(s: float) -> void:
	for i in maxi(1, roundi(s * 30.0)):
		await process_frame
		if spiel.ui.textfeld: spiel.ui.textfeld.visible = false
		var n := String(g.pause)
		var t: String = NAMEN.get(n, n)
		if n == "Bodensitz" and g.nick > 5.0: t = "Am Boden sitzen, nickt ein"
		schild.text = t

## spielt die Teile [[Bewegung, Sekunden]] nacheinander (wie eine Folge aus daten/ruhe.json), dann Stehen
func folge(teile: Array) -> void:
	var dauer := 0.0
	for t in teile: dauer += float(t[1])
	var erst: Array = teile[0]
	g.ruhe_folge = teile.slice(1)
	g.ruhe_raus = ""
	g.pause = erst[0]
	g.ruhe_bis = float(erst[1])
	g.nick_t = 0.0
	print("GARRICKRUHE %s %.1f s" % [" ".join(PackedStringArray(teile.map(func(x): return x[0]))), dauer])
	await warte(dauer + 0.05)

func lang(n: String) -> float:
	return g.anim.get_animation(n).length

func stehe(s: float) -> void:
	g.pause = "Stehen"
	g.ruhe_folge.clear()
	g.ruhe_bis = s + 1.0
	await warte(s)

func _lauf() -> void:
	spiel = load("res://spiel.tscn").instantiate()
	root.add_child(spiel)
	for i in 5: await process_frame
	spiel.zustand.minuten = 23 * 60 if art == "nacht" else 10 * 60
	if art == "nacht": spiel.licht.umschalten()
	spiel.betrete("forest", Vector2i(14, 10), "LEFT")
	for i in 5: await process_frame
	spiel.ui.visible = false
	if spiel.herde: spiel.herde.aus = true
	for l in spiel.leute.get_children():
		if l is Leute and String(l.daten.get("id", "")) == "garrick": g = l
	if g == null:
		print("GARRICKRUHE kein Garrick"); quit(1); return
	var cl := CanvasLayer.new()
	root.add_child(cl)
	schild = Label.new()
	var vg := root.get_visible_rect().size
	schild.position = Vector2(0, vg.y * 0.12)
	schild.size = Vector2(vg.x, vg.y * 0.06)
	schild.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	schild.add_theme_font_size_override("font_size", int(root.get_visible_rect().size.x / 13.0))
	schild.add_theme_color_override("font_color", Color("e9e1cf"))
	schild.add_theme_color_override("font_outline_color", Color.BLACK)
	schild.add_theme_constant_override("outline_size", 8)
	cl.add_child(schild)
	spiel.kamera.ziel = g
	if not spiel.kamera.nah: spiel.kamera.nah_fern()
	spiel.kamera.springe()
	await stehe(1.5)
	match art:
		"nacht":
			await folge([["Bodensitz_rein", lang("Bodensitz_rein")], ["Bodensitz", 16.0], ["Bodensitz_raus", lang("Bodensitz_raus")]])
			await stehe(1.2)
			await folge([["Stehen_2", lang("Stehen_2")]])
		"probe":
			await folge([["Waermen", 4.0]])
			await stehe(1.0)
			await folge([["Waermen_2", 4.0]])
		_:
			await folge([["Stehen_2", lang("Stehen_2")]])
			await stehe(1.0)
			await folge([["Waermen", 4.5]])
			await stehe(1.0)
			await folge([["Ruhe_Greifen", lang("Ruhe_Greifen")]])
			await stehe(1.0)
			await folge([["Hocken_rein", lang("Hocken_rein")], ["Hocken", 1.5], ["Schueren", lang("Schueren")], ["Hocken", 1.5],
				["Hocken_raus", lang("Hocken_raus")]])
			await stehe(1.0)
			await folge([["Ruhe_Trinken", lang("Ruhe_Trinken")]])
	await stehe(1.0)
	print("GARRICKRUHE fertig")
	quit(0)

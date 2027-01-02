extends SceneTree
# K1-145 (Chef 02.01., 14:16): Im Waldkampf wächst die Wiese rundum, wohin die Kamera drehen kann, ohne gerade Kante, nach außen dünner;
# der Keil der Ausgangskamera bleibt Büschel für Büschel wie vorher (KEIL: gezählt am Stand d6c2a51e5d). Baut das Gras von
# kampfort.gd _grass an allen sechs Waldorten ohne Bild.
# Aufruf: im Ordner godot mit -s res://tests/wiese_rundum_k1_145.gd; massgeblich ist die Zeile WIESERUNDUM.

const Kampfort = preload("res://kampf/kampfort.gd")
const KEIL := {"lichtung": 1764, "waldrand": 1672, "teich": 1754, "baum": 1783, "felsen": 1758, "steinkreis": 1780}
const RINGE := [[4.0, 12.0, 0.6], [12.0, 20.0, 0.4], [20.0, 32.0, 0.15]]     # von, bis (Meter), mindestens je Quadratmeter Wiese
const SEKTOREN := 12
const KAMERA := Vector2(-0.866, 0.5) * 15.0     # kampfort.gd _grass cam_l
const BLICK := Vector2(0.866, -0.5)

var fehler := 0

func _initialize() -> void:
	_alles.call_deferred()

func _pruef(was: String, gut: bool, info := "") -> void:
	print(("gut " if gut else "FALSCH ") + was + ("" if info == "" else ": " + info))
	if not gut: fehler += 1

## Anteil Wiese (kein Weg, kein Stein, Maske wie kampfort.gd _halm) in einem Sektor; im Westen liegt fast nur Erde
func _wiese(mask: Image, von: float, bis: float, s: int) -> float:
	var n := 0
	for i in 30:
		for j in 20:
			var p := Vector2.from_angle((s + (i + 0.5) / 30.0) * TAU / SEKTOREN) * sqrt(lerpf(von * von, bis * bis, (j + 0.5) / 20.0))
			var q := Vector2i((p + Vector2(70, 70)) * mask.get_width() / 140.0)
			var px := mask.get_pixelv(q)
			if px.g <= 0.3 and px.r <= 0.3: n += 1
	return n / 600.0

func _alles() -> void:
	if not FileAccess.file_exists("res://kampf/daten/kampfort-wald.bin"):
		print("WIESERUNDUM ohne Daten (kampf/daten fehlt), 0 Fehler")
		quit()
		return
	for o: String in KEIL:
		var k: Variant = Kampfort.new()
		k.ort = "wald"
		k.platz = o
		k.forest = Node3D.new()
		var t0 := Time.get_ticks_usec()
		k._grass()
		var ms := (Time.get_ticks_usec() - t0) / 1000.0
		# die Lagen aus k.halme: ohne Bild (--headless) gibt MultiMesh seine Lagen nicht zurück
		var stellen := PackedVector2Array()
		for t: Transform3D in k.halme: stellen.append(Vector2(t.origin.x, t.origin.z))
		var knoten: int = k.forest.find_children("*", "MultiMeshInstance3D", true, false).filter(func(m: Node) -> bool: return not String(m.name).begins_with("Gras_")).size()
		var im_keil := 0
		var zahl := {}
		for i in stellen.size():
			var p := stellen[i]
			var v := (p - KAMERA).dot(BLICK)
			if v >= 8.0 and v < 60.0 and absf((p - KAMERA).dot(Vector2(0.5, 0.866))) <= 0.22 * v + 1.0: im_keil += 1
			for r in RINGE.size():
				if p.length() >= RINGE[r][0] and p.length() < RINGE[r][1]:
					var s := Vector2i(r, int(fposmod(p.angle(), TAU) / TAU * SEKTOREN))
					zahl[s] = int(zahl.get(s, 0)) + 1
		print("%s: %d Stellen, %d im Keil, %d Knoten, %.0f ms" % [o, stellen.size(), im_keil, knoten, ms])
		var mask := Image.new()
		mask.load_png_from_buffer(FileAccess.get_file_as_bytes(k._platz_datei("wald-maske", "bild")))
		var je_ring: Array[float] = []
		for r in RINGE.size():
			var flaeche: float = PI * (pow(RINGE[r][1], 2) - pow(RINGE[r][0], 2)) / SEKTOREN
			var wenig := INF
			var alle := 0.0
			for s in SEKTOREN:
				var n: float = int(zahl.get(Vector2i(r, s), 0)) / flaeche
				var w := _wiese(mask, RINGE[r][0], RINGE[r][1], s)
				if w >= 0.2: wenig = minf(wenig, n / w)
				alle += n / SEKTOREN
			je_ring.append(alle)
			_pruef("%s: Gras in jeder Richtung, %d bis %d m" % [o, RINGE[r][0], RINGE[r][1]], wenig >= RINGE[r][2], "dünnster Sektor %.2f je m² Wiese, Mittel %.2f" % [wenig, alle])
		_pruef("%s: nach außen dünner" % o, je_ring[0] > je_ring[1] and je_ring[1] > je_ring[2])
		_pruef("%s: in Feldern gezeichnet" % o, knoten > 9, "%d Knoten" % knoten)
		_pruef("%s: Ausgangsblick unverändert" % o, im_keil == KEIL[o], "%d, vorher %d" % [im_keil, KEIL[o]])
		k.forest.free()
		k.free()
	print("WIESERUNDUM %s, %d Fehler" % ["gut" if fehler == 0 else "FEHLER", fehler])
	quit(1 if fehler else 0)

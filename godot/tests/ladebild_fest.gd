extends SceneTree
# Ladebild steht fest (Chef 27.12., im Chat: „… dann steht eben Bornim da mit dieser Zierleiste darunter und sobald der Zusatztext
# kommt, springt das Bornim einfach weiter nach oben. Und selbst das Bild verrutscht leicht.“). Am Handy mit Kamerarand stand die
# Ladeblende nach „Weiter“ im gerückten Hauptmenü, die Ortsblende danach über den ganzen Schirm: Name 0,82 × Rand, Bild 0,64 × Rand
# höher, genau wenn der Satz dazukam.
# Ohne Bildschirm, echter Weg: Hauptmenue.blende_und_laden baut die Ladeblende, danach Ortsblende.new(… steht, bild) in einer Ebene
# über den ganzen Schirm (so hängt sie im Spiel in der Steuerung, die später Hinzugefügtes nicht rückt). Für jeden Ort mit Ladebild
# (daten/ladebild.json, erste Ansicht) und seinen längsten Satz (intro.json blende.orte), bei drei Schirmverhältnissen, ohne und mit
# Kamerarand (zwei Höhen), mit großer Schrift: Name, Zierleiste und Bild liegen in jedem Bild der Ortsblende genau dort, wo sie in der Ladeblende
# lagen; der Satz beginnt unter der Zierleiste und endet bei gewöhnlicher Schrift über dem Bild (der Platz ist von Anfang an frei,
# auch für drei Zeilen).
# Nicht geprüft: das Handy selbst (sichere Fläche von Android), die Steuerung des Spiels (hier eine leere Ebene), der Einmess-Schirm
# beim ersten Start. Bei großer Schrift des Handys reicht der Satz ins Bild: das wird nur gemeldet (Zeile „MELDET“).
# Zeile „LADEBILDFEST n Fehler, …“, Exit 1 bei Fehler. Aufruf im Ordner godot: --headless -s res://tests/ladebild_fest.gd

const SCHIRME := [Vector2i(1080, 2340), Vector2i(1080, 2520), Vector2i(1080, 1920)]   # wie das Handy des Chefs, höher, gedrungener (dort wird die Fläche breiter: 1316 × 2340)
const LAGEN := [[0.0, 1.0], [92.0, 1.0], [120.0, 1.0], [120.0, 1.3]]   # Kamerarand (92: Handy des Chefs, Gerätebericht 27.12.), Schriftfaktor
const BILDER_ORTSBLENDE := 20
const GENAU := 0.5
var fehler := 0
var faelle := 0


func _initialize() -> void: _lauf.call_deferred()


func _pruef(ok: bool, was: String) -> void:
	if not ok:
		print("FEHLER ", was)
		fehler += 1


## Lage von Name, Zierleiste, Bild (und Satz) in einer Blende: [Name, Zier, Bild, Satz], fehlt etwas: Rect2()
func _lage(blende: Control) -> Array:
	var out := [Rect2(), Rect2(), Rect2(), Rect2()]
	var spalten := blende.find_children("*", "VBoxContainer", true, false)
	if not spalten.is_empty():
		var w: VBoxContainer = spalten[0]
		out[0] = (w.get_child(0) as Control).get_global_rect()
		out[1] = (w.get_child(Ortsblende.KOPF - 1) as Control).get_global_rect()
		if w.get_child_count() > Ortsblende.KOPF: out[3] = (w.get_child(w.get_child_count() - 1) as Control).get_global_rect()
	var bilder := blende.find_children("*", "TextureRect", true, false)
	if not bilder.is_empty(): out[2] = (bilder[0] as Control).get_global_rect()
	return out


func _gleich(a: Rect2, b: Rect2) -> bool:
	return a.position.distance_to(b.position) <= GENAU and a.size.distance_to(b.size) <= GENAU


func _lauf() -> void:
	var orte: Dictionary = Ladebild.daten().get("orte", {})
	var saetze: Dictionary = Ortsblende.daten().get("orte", {})
	var karten: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://daten/karten.json"))["karten"]
	Hauptmenue.vorspann_gezeigt = true
	var sp0 := Stil.SP
	var meldet := 0
	for schirm in SCHIRME:
		DisplayServer.window_set_size(schirm)
		root.size = schirm
		for lage in LAGEN:
			Rand.test_oben = lage[0]
			Stil.schriftfaktor = lage[1]
			Stil.SP = sp0 * float(lage[1])
			for karte in orte:
				var fall := "%s, Schirm %d×%d, Rand %d, Schrift %.1f" % [karte, schirm.x, schirm.y, int(lage[0]), lage[1]]
				var pfad: String = Ladebild.BILDER + String(orte[karte][0]["name"]) + ".bild"
				_pruef(FileAccess.file_exists(pfad), "%s: Bild %s fehlt" % [fall, pfad])
				var satz = null
				for s in saetze.get(karte, []):
					if satz == null or Sprache.t(s).length() > Sprache.t(satz).length(): satz = s
				_pruef(satz != null, "%s: kein Satz in intro.json" % fall)
				if satz == null or not FileAccess.file_exists(pfad): continue
				var name_: String = Sprache.t(karten[karte]["name"])
				# Ladeblende, wie „Weiter“ und „Laden“ sie bauen
				var hm := Hauptmenue.new(null)
				root.add_child(hm)
				for i in 3: await process_frame
				Ladebild.wahl = pfad
				hm.blende_und_laden(0, name_)
				for i in 3: await process_frame
				var vor := _lage(hm.ladeblende)
				_pruef(vor[0].size.y > 0.0 and vor[1].size.y > 0.0 and vor[2].size.y > 0.0, "%s: Ladeblende ohne Name, Zierleiste oder Bild %s" % [fall, vor])
				_pruef(vor[1].end.y <= vor[2].position.y, "%s: Zierleiste (bis %.0f) reicht ins Bild (ab %.0f)" % [fall, vor[1].end.y, vor[2].position.y])
				# Ortsblende danach, über den ganzen Schirm
				var ebene := CanvasLayer.new()
				root.add_child(ebene)
				var o := Ortsblende.new("FULL", name_, satz, true, pfad)
				ebene.add_child(o)
				hm.queue_free()
				var gemeldet := false
				for i in BILDER_ORTSBLENDE:
					await process_frame
					var nach := _lage(o)
					if gemeldet: continue
					for t in [[0, "Name"], [1, "Zierleiste"], [2, "Bild"]]:
						if not _gleich(vor[t[0]], nach[t[0]]):
							_pruef(false, "%s: %s springt in Bild %d der Ortsblende von y %.1f auf %.1f (Größe %s → %s)" % [fall, t[1], i, vor[t[0]].position.y, nach[t[0]].position.y, vor[t[0]].size, nach[t[0]].size])
							gemeldet = true
					if nach[3].size.y <= 0.0 or nach[3].position.y < nach[1].end.y - GENAU:
						_pruef(false, "%s: Satz fehlt oder beginnt über der Zierleiste (%s)" % [fall, nach[3]])
						gemeldet = true
					elif i == BILDER_ORTSBLENDE - 1 and nach[3].end.y > nach[2].position.y:
						if is_equal_approx(lage[1], 1.0):
							_pruef(false, "%s: Satz reicht bis %.0f, das Bild beginnt bei %.0f" % [fall, nach[3].end.y, nach[2].position.y])
							continue
						print("MELDET %s: Satz reicht bis %.0f, das Bild beginnt bei %.0f" % [fall, nach[3].end.y, nach[2].position.y])
						meldet += 1
				faelle += 1
				ebene.queue_free()
				await process_frame
	Rand.test_oben = -1.0
	Stil.schriftfaktor = 1.0
	Stil.SP = sp0
	Ladebild.warte()
	print("LADEBILDFEST %d Fehler, %d Fälle (%d Orte, %d Schirme, %d Lagen), %d meldend" % [fehler, faelle, orte.size(), SCHIRME.size(), LAGEN.size(), meldet])
	quit(1 if fehler > 0 else 0)

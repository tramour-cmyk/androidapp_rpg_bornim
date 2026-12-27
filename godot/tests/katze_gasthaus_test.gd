extends SceneTree
# Gasthaus-Katze: steht im Gasthaus („inn“) auf begehbarem Boden, wechselt ueber die drei Plaetze
# aus figuren/katze-info.json (Kamin, Fass, Raummitte), nutzt alle 9 Clips inkl.
# Sitzen -> Putzen -> Sitzen -> Hinlegen -> Schlafen -> Aufstehen -> Strecken -> Gehen + Hinsetzen, nutzt dieselbe
# Nacht-Fuellung und Tusche-Kontur wie Dorfbewohner, laeuft nie durch Tisch („Y“), Tresen („K“)
# oder Unbegehbares, und faellt bei fehlendem Wert in katze-info.json sofort durch.
# Aufruf: im Ordner godot mit -s res://tests/katze_gasthaus_test.gd

var fehler := 0


func pruefe(ok: bool, was: String) -> void:
	print(("gut   " if ok else "FEHLER ") + was)
	if not ok:
		fehler += 1


func _initialize() -> void:
	var k: Karte = Karte.lade("inn")
	var daten: Dictionary = Gasthausleben.lade_daten()
	pruefe(not daten.is_empty(), "katze-info.json geladen")
	pruefe(Gasthausleben.pruefe_daten(daten).is_empty(), "katze-info.json vollstaendig ohne fehlende Werte")
	var soll_plaetze: Array = daten.get("plaetze", [])
	pruefe(soll_plaetze.size() == 3, "drei Schlafplaetze in den Daten: %d" % soll_plaetze.size())

	var held := Node3D.new()
	held.position = k.kachel_pos(Vector2i(4, 7))
	var g: Gasthausleben = Gasthausleben.baue(k, held)
	root.add_child(g)
	g.set_process(false)

	pruefe(g.daten_ok, "Gasthausleben hat alle Daten sauber uebernommen")
	pruefe(g.modell != null, "Katzenmodell gasthaus_katze.bin geladen")
	# Chef 25.12. zu Testbuild 333 („Keine Katze“): das Modell wird als Rohdatei gelesen (modellspeicher.gd lade_neu). Ins Handy-Paket
	# kommt eine Rohdatei nur, wenn Godot sie nicht importiert (kein glb, gltf: davon bleibt im Paket nur die importierte Szene) und
	# wenn export_presets.cfg „include_filter“ sie nennt
	var rel: String = Gasthausleben.DATEI.trim_prefix("res://")
	var filter := ""
	for z in FileAccess.get_file_as_string("res://export_presets.cfg").split("\n"):
		if z.begins_with("include_filter="): filter = z.trim_prefix("include_filter=").strip_edges().trim_prefix("\"").trim_suffix("\"")
	var im_filter := false
	for m in filter.split(","):
		if rel.match(m.strip_edges()): im_filter = true
	pruefe(not rel.get_extension() in ["glb", "gltf"] and im_filter, "Katzenmodell %s kommt als Rohdatei ins Paket (include_filter: %s)" % [rel, filter])
	var alle_clips_da: bool = g.anim != null
	if alle_clips_da:
		for c: String in Gasthausleben.CLIPS:
			if not g.anim.has_animation(c):
				alle_clips_da = false
	pruefe(alle_clips_da, "alle 9 Katzen-Clips vorhanden")
	pruefe(g.plaetze.size() == 3, "alle 3 Schlafplaetze im Gasthaus begehbar")
	for p: Vector2i in g.plaetze:
		var z: String = k.zeichen(p)
		pruefe(k.begehbar(p) and z != "Y" and z != "K", "Platz %s begehbar (%s)" % [p, z])

	# Sichtbarkeit im Gasthaus: Nacht-Fuellung (wie leute.gd 0.42 * (1 - k)) und Tusche-Schablone 2 sofort gesetzt
	var fuell_tag_ok: bool = not g.mats.is_empty()
	var tusche_ok: bool = not g.mats.is_empty()
	for m: ShaderMaterial in g.mats:
		if not is_equal_approx(float(m.get_shader_parameter("fill")), float(daten["nacht_fuellung"])):
			fuell_tag_ok = false
		if not m.shader.code.contains("stencil_mode write, compare_always, 2;"):
			tusche_ok = false
	g.nacht(1.0)
	var fuell_nacht_ok: bool = not g.mats.is_empty()
	for m: ShaderMaterial in g.mats:
		if not is_equal_approx(float(m.get_shader_parameter("fill")), 0.0):
			fuell_nacht_ok = false
	g.nacht(0.0)
	pruefe(fuell_tag_ok and fuell_nacht_ok and tusche_ok, "Nacht-Fuellung (Tag/Nacht) und Tusche-Kontur (Schablone 2) wie Dorfbewohner")

	pruefe(g.zustand == Gasthausleben.Zustand.SCHLAFEN, "startet schlafend am ersten Platz %s" % g.kachel)
	pruefe(g.kachel == g.plaetze[0], "Startplatz ist Kamin %s" % g.plaetze[0])

	var besuchte_plaetze: Dictionary = {g.kachel: true}
	var gesehene_zustaende: Dictionary = {g.zustand: true}
	var uebergaenge: Array[String] = []
	var letzter_z: int = g.zustand
	var unzulaessig: Array = []
	var spruenge := 0
	var vorher: Vector3 = g.position
	var max_schritt: float = g.gang * g.gehen_faktor * 0.05 + 0.02
	# Chef 27.12. zu Testbuild 334.3 („Ösugwege sehr eckig“): die Katze geht, wohin sie schaut, und biegt im Bogen ab
	var grad_max: float = float(daten["laufrichtung_max_grad"])
	var schraeg := 0.0
	var knick := 0.0
	var richtung := INF
	# derselbe Satz des Chefs („ggf Kollisionslontrolöe mit Stuhl/Tisch“): auf der Kachel steht ein Hocker (raum.py)
	var hocker := Vector2i(4, 4)
	var im_hocker := 0
	# Abspieltempo je Zustand: beim Gehen wie der Körper, beim Putzen auf seine Dauer gestreckt, sonst 1
	var tempo_falsch := {}
	var putz_tempo := 1.0
	var gesehen_vorher: int = g.zustand

	# Rund 240 s simulieren: deckt alle 3 Schlafplaetze + Rueckkehr zum Kamin sicher ab.
	for _i: int in 4800:
		g.schritt(0.05)
		gesehene_zustaende[g.zustand] = true
		if g.zustand != letzter_z:
			uebergaenge.append("%d->%d" % [letzter_z, g.zustand])
			letzter_z = g.zustand
		var pos_k: Vector2i = k.pos_kachel(g.position)
		var zch: String = k.zeichen(pos_k)
		if not k.begehbar(pos_k) or zch == "Y" or zch == "K":
			unzulaessig.append([pos_k, zch])
		if pos_k == hocker:
			im_hocker += 1
		if g.zustand == Gasthausleben.Zustand.PUTZEN and gesehen_vorher != g.zustand:
			putz_tempo = float(daten["Putzen"]) / g.uhr
		gesehen_vorher = g.zustand
		var soll_tempo: float = {Gasthausleben.Zustand.GEHEN: g.gehen_faktor, Gasthausleben.Zustand.PUTZEN: putz_tempo}.get(g.zustand, 1.0)
		if absf(g.anim.get_playing_speed() - soll_tempo) > 0.01:
			tempo_falsch[g.spielt] = "%.2f statt %.2f" % [g.anim.get_playing_speed(), soll_tempo]
		if g.position.distance_to(vorher) > max_schritt:
			spruenge += 1
		var gang_m: Vector3 = g.position - vorher
		if Vector2(gang_m.x, gang_m.z).length() > 0.001:
			var r: float = atan2(gang_m.x, gang_m.z)
			schraeg = maxf(schraeg, absf(rad_to_deg(angle_difference(r, g.rotation.y))))
			if richtung != INF:
				knick = maxf(knick, absf(rad_to_deg(angle_difference(richtung, r))))
			richtung = r
		else:
			richtung = INF
		vorher = g.position
		if g.zustand == Gasthausleben.Zustand.SCHLAFEN and g.kachel in g.plaetze:
			besuchte_plaetze[g.kachel] = true

	pruefe(unzulaessig.is_empty(), "Katze betritt nie Tisch, Tresen oder Unbegehbares (Verstoesse: %d)" % unzulaessig.size())
	pruefe(spruenge == 0, "keine Teleport-Spruenge (%d)" % spruenge)
	pruefe(k.zeichen(hocker) == "J" and im_hocker == 0, "geht nie durch den Hocker auf %s (%d Schritte)" % [hocker, im_hocker])
	pruefe(k.begehbar(hocker) and not k.astar.is_point_solid(hocker), "der Hocker ist nur für die Katze gesperrt")
	pruefe(tempo_falsch.is_empty(), "jede Bewegung läuft in ihrem Tempo %s" % tempo_falsch)
	pruefe(schraeg <= grad_max, "geht, wohin sie schaut: Laufrichtung höchstens %.0f Grad neben dem Blick (%.0f Grad)" % [grad_max, schraeg])
	pruefe(knick <= grad_max, "biegt im Bogen ab: Laufrichtung springt je Schritt höchstens %.0f Grad (%.0f Grad)" % [grad_max, knick])
	pruefe(besuchte_plaetze.size() == 3, "alle 3 Schlafplaetze besucht: %s" % [besuchte_plaetze.keys()])
	var ablauf_ok: bool = (
		gesehene_zustaende.has(Gasthausleben.Zustand.SCHLAFEN)
		and gesehene_zustaende.has(Gasthausleben.Zustand.AUFSTEHEN)
		and gesehene_zustaende.has(Gasthausleben.Zustand.STRECKEN)
		and gesehene_zustaende.has(Gasthausleben.Zustand.GEHEN)
		and gesehene_zustaende.has(Gasthausleben.Zustand.HINSETZEN)
		and gesehene_zustaende.has(Gasthausleben.Zustand.SITZEN)
		and gesehene_zustaende.has(Gasthausleben.Zustand.PUTZEN)
		and gesehene_zustaende.has(Gasthausleben.Zustand.HINLEGEN)
	)
	pruefe(ablauf_ok, "alle Zustaende inkl. Aufstehen, Strecken, Hinsetzen, Sitzen, Putzen, Hinlegen, Schlafen durchlaufen")
	var erwartete_folge := [
		"%d->%d" % [Gasthausleben.Zustand.SCHLAFEN, Gasthausleben.Zustand.AUFSTEHEN],
		"%d->%d" % [Gasthausleben.Zustand.AUFSTEHEN, Gasthausleben.Zustand.STRECKEN],
		"%d->%d" % [Gasthausleben.Zustand.STRECKEN, Gasthausleben.Zustand.GEHEN],
		"%d->%d" % [Gasthausleben.Zustand.GEHEN, Gasthausleben.Zustand.HINSETZEN],
		"%d->%d" % [Gasthausleben.Zustand.HINSETZEN, Gasthausleben.Zustand.SITZEN],
		"%d->%d" % [Gasthausleben.Zustand.SITZEN, Gasthausleben.Zustand.PUTZEN],
		"%d->%d" % [Gasthausleben.Zustand.PUTZEN, Gasthausleben.Zustand.SITZEN],
		"%d->%d" % [Gasthausleben.Zustand.SITZEN, Gasthausleben.Zustand.HINLEGEN],
		"%d->%d" % [Gasthausleben.Zustand.HINLEGEN, Gasthausleben.Zustand.SCHLAFEN],
	]
	pruefe(erwartete_folge.all(func(u: String) -> bool: return u in uebergaenge), "Uebergangsfolge Sitzen->Putzen->Sitzen->Hinlegen->Schlafen->Aufstehen->Strecken->Gehen->Hinsetzen->Sitzen geprueft")

	# Gegenprobe mit Held auf einer typischen Wegkachel (Teppich 4,5): weicht aus ohne Tisch/Tresen zu beruehren.
	held.position = k.kachel_pos(Vector2i(4, 5))
	var held_beruehrt := 0
	for _j: int in 1800:
		g.schritt(0.05)
		var pos_k2: Vector2i = k.pos_kachel(g.position)
		if not k.begehbar(pos_k2):
			unzulaessig.append([pos_k2, k.zeichen(pos_k2)])
		if pos_k2 == Vector2i(4, 5):
			held_beruehrt += 1
	pruefe(unzulaessig.is_empty() and held_beruehrt == 0, "weicht stehendem Helden aus ohne Unbegehbares zu betreten (Held %d, unzulaessig %d)" % [held_beruehrt, unzulaessig.size()])

	# Steht der Held auf (5, 4), ist neben dem Hocker der einzige Durchgang zu: sie wartet, springt nicht, und geht weiter, sobald er weg ist
	held.position = k.kachel_pos(Vector2i(5, 4))
	var w: Gasthausleben = Gasthausleben.baue(k, held)
	var falsch := 0
	vorher = w.position
	for i: int in 2400:
		if i == 1200:
			pruefe(w.zustand == Gasthausleben.Zustand.STEHEN and w.kachel.y < 4, "Held im Durchgang (5, 4): die Katze wartet davor auf %s" % w.kachel)
			held.position = k.kachel_pos(Vector2i(4, 7))
		w.schritt(0.05)
		var pos_w: Vector2i = k.pos_kachel(w.position)
		if pos_w == hocker or (i < 1200 and pos_w == Vector2i(5, 4)) or w.position.distance_to(vorher) > max_schritt:
			falsch += 1
		vorher = w.position
		if i > 1200 and w.kachel == w.plaetze[1] and w.zustand == Gasthausleben.Zustand.SCHLAFEN:
			break
	pruefe(falsch == 0 and w.kachel == w.plaetze[1], "danach geht sie weiter zum Fass, ohne Sprung, nie durch Hocker oder Held (Verstöße %d, am Ende %s)" % [falsch, w.kachel])
	w.free()

	# Gegenprobe fehlender Zahlen in katze-info.json: fehlt irgendein Wert, muss Gasthausleben ablehnen.
	var pflicht_ohne_default := [
		"sperr_kacheln", "gehen_m_je_s", "gehen_faktor", "dreh_rad_je_s", "laufrichtung_max_grad", "schritt_blende_s",
		"nacht_fuellung", "warte_blockiert_s", "atem_seed", "schlaf_s", "sitz_s",
		"putz_s", "putz_chance", "tiefster_punkt_m", "Aufstehen", "Hinlegen", "Hinsetzen", "Putzen", "Strecken"
	]
	var fehl_abgewiesen := true
	for schluessel: String in pflicht_ohne_default:
		var kaputt: Dictionary = daten.duplicate(true)
		kaputt.erase(schluessel)
		if not (Gasthausleben.pruefe_daten(kaputt).size() > 0):
			fehl_abgewiesen = false
			break
	var bad: Gasthausleben = Gasthausleben.baue(k, held, {"tier": "katze"})
	pruefe(fehl_abgewiesen and not bad.daten_ok and bad.plaetze.is_empty(), "fehlender Wert in katze-info.json wird abgewiesen (keine Vorgabewerte im Code)")
	bad.free()

	print("KATZEGASTHAUS %s, %d Fehler" % ["gut" if fehler == 0 else "FALSCH", fehler])
	g.queue_free()
	held.free()
	await process_frame
	ModellSpeicher.leeren()
	quit(1 if fehler > 0 else 0)

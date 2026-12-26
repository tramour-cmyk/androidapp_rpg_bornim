class_name Gasthausleben
extends Node3D
# Gasthaus-Katze (docs/LISTE-ABGLEICH-ALT.md „Gasthaus“): die rote Katze aus figuren/gasthaus_katze.bin (glTF-Binärdatei; als .bin, damit sie roh ins Paket kommt, Chef 25.12. „Keine Katze“)
# schlaeft nacheinander an den in figuren/katze-info.json hinterlegten Plaetzen (Kamin, Fass, Raummitte),
# wacht auf, streckt sich, geht ueber begehbare Kacheln um Tresen und Tische zum naechsten Platz,
# setzt sich hin und legt sich neu. Alle Zahlen kommen ausschliesslich aus katze-info.json.

const DATEI := "res://figuren/gasthaus_katze.bin"
const INFO_DATEI := "res://figuren/katze-info.json"
const CLIPS: Array[String] = ["Stehen", "Gehen", "Hinsetzen", "Sitzen", "Putzen", "Hinlegen", "Schlafen", "Aufstehen", "Strecken"]
const SCHLEIFEN: Array[String] = ["Stehen", "Gehen", "Sitzen", "Schlafen"]
const EINMAL_CLIPS: Array[String] = ["Hinsetzen", "Putzen", "Hinlegen", "Aufstehen", "Strecken"]
const PFLICHT_FELDER: Array[String] = [
	"tier", "plaetze", "blick_plaetze", "gehen_m_je_s", "gehen_faktor",
	"dreh_rad_je_s", "schritt_blende_s", "nacht_fuellung", "warte_blockiert_s",
	"atem_seed", "schlaf_s", "sitz_s", "putz_s", "putz_chance", "tiefster_punkt_m"
]

enum Zustand { SCHLAFEN, AUFSTEHEN, STRECKEN, STEHEN, GEHEN, HINSETZEN, SITZEN, PUTZEN, HINLEGEN }

var karte: Karte
var held: Node3D
var daten: Dictionary = {}
var daten_ok := false
var modell: Node3D
var anim: AnimationPlayer
var mats: Array = []
var zufall := RandomNumberGenerator.new()

var plaetze: Array[Vector2i] = []
var blick_plaetze: Array[float] = []
var platz_idx := 0
var kachel := Vector2i.ZERO
var ziel_kachel := Vector2i(-1, -1)
var weg: Array[Vector2i] = []
var zustand: int = Zustand.SCHLAFEN
var pause := ""
var uhr := 0.0
var nacht_k := 0.0
var _nacht_war := -1.0
var gang := 0.0
var gehen_faktor := 0.0
var dreh_rad_je_s := 0.0
var blende_s := 0.0
var nacht_fuellung := 0.0
var warte_blockiert_s := 0.0
var tiefster: Dictionary = {}
var putz_chance := 0.0
var _geputzt_hier := false
var spielt := ""


static func lade_daten() -> Dictionary:
	if not FileAccess.file_exists(INFO_DATEI):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(INFO_DATEI))
	if parsed is Dictionary and parsed.get("rot") is Dictionary:
		return parsed["rot"]
	return {}


static func _ist_zahl(v: Variant) -> bool:
	return v is int or v is float


static func pruefe_daten(d: Dictionary) -> Array[String]:
	var fehlt: Array[String] = []
	if d.is_empty():
		fehlt.append("rot")
		return fehlt
	for k: String in PFLICHT_FELDER:
		if not d.has(k):
			fehlt.append(k)
	if not fehlt.is_empty():
		return fehlt
	if not (d["tier"] is String) or String(d["tier"]).is_empty():
		fehlt.append("tier")
	var pl: Variant = d["plaetze"]
	var bp: Variant = d["blick_plaetze"]
	if not (pl is Array) or (pl as Array).is_empty():
		fehlt.append("plaetze")
	elif not (bp is Array) or (bp as Array).size() != (pl as Array).size():
		fehlt.append("blick_plaetze")
	else:
		for p: Variant in (pl as Array):
			if not (p is Array) or (p as Array).size() < 2:
				fehlt.append("plaetze")
				break
	for k: String in ["gehen_m_je_s", "gehen_faktor", "dreh_rad_je_s", "warte_blockiert_s"]:
		if not _ist_zahl(d[k]) or float(d[k]) <= 0.0:
			fehlt.append(k)
	for k: String in ["schritt_blende_s", "nacht_fuellung"]:
		if not _ist_zahl(d[k]) or float(d[k]) < 0.0:
			fehlt.append(k)
	if not _ist_zahl(d["atem_seed"]):
		fehlt.append("atem_seed")
	if not _ist_zahl(d["putz_chance"]) or float(d["putz_chance"]) < 0.0 or float(d["putz_chance"]) > 1.0:
		fehlt.append("putz_chance")
	for k: String in ["schlaf_s", "sitz_s", "putz_s"]:
		var b: Variant = d[k]
		if not (b is Array) or (b as Array).size() < 2 or not _ist_zahl(b[0]) or not _ist_zahl(b[1]) or float(b[0]) <= 0.0 or float(b[1]) < float(b[0]):
			fehlt.append(k)
	var tp: Variant = d["tiefster_punkt_m"]
	if not (tp is Dictionary):
		fehlt.append("tiefster_punkt_m")
	else:
		for c: String in CLIPS:
			if not (tp as Dictionary).has(c) or not _ist_zahl((tp as Dictionary)[c]):
				fehlt.append("tiefster_punkt_m." + c)
			if not d.has(c) or not _ist_zahl(d[c]) or float(d[c]) <= 0.0:
				fehlt.append(c)
	return fehlt


static func baue(k: Karte, h: Node3D, daten_ersatz: Variant = null) -> Gasthausleben:
	var g := Gasthausleben.new()
	g.name = "Gasthausleben"
	g.karte = k
	g.held = h
	g._einrichten(daten_ersatz)
	return g


func _einrichten(daten_ersatz: Variant = null) -> void:
	daten_ok = false
	plaetze.clear()
	blick_plaetze.clear()
	daten = (daten_ersatz as Dictionary).duplicate(true) if daten_ersatz is Dictionary else lade_daten()
	var fehlt := pruefe_daten(daten)
	if not fehlt.is_empty():
		push_error("Gasthausleben: %s unvollstaendig (%s)" % [INFO_DATEI, ", ".join(fehlt)])
		return
	for p: Variant in daten["plaetze"]:
		var t := Vector2i(int(p[0]), int(p[1]))
		if karte and karte.begehbar(t):
			plaetze.append(t)
	if plaetze.size() != (daten["plaetze"] as Array).size():
		push_error("Gasthausleben: nicht alle Schlafplaetze in %s sind begehbar" % INFO_DATEI)
		plaetze.clear()
		return
	for b: Variant in daten["blick_plaetze"]:
		blick_plaetze.append(float(b))
	gang = float(daten["gehen_m_je_s"])
	gehen_faktor = float(daten["gehen_faktor"])
	dreh_rad_je_s = float(daten["dreh_rad_je_s"])
	blende_s = float(daten["schritt_blende_s"])
	nacht_fuellung = float(daten["nacht_fuellung"])
	warte_blockiert_s = float(daten["warte_blockiert_s"])
	putz_chance = float(daten["putz_chance"])
	tiefster = daten["tiefster_punkt_m"]
	var seed_wert: int = int(daten["atem_seed"])
	zufall.seed = seed_wert
	daten_ok = true

	if FileAccess.file_exists(DATEI):
		modell = ModellSpeicher.kopie(DATEI)
		if modell:
			add_child(modell)
			Gebiet.male(modell, null, 2, mats)
			anim = Gebiet.finde(modell, "AnimationPlayer") as AnimationPlayer
			if anim:
				Gebiet.bewegungen(anim, SCHLEIFEN)
			Gebiet.tier_atem_an(modell, seed_wert)

	nacht(nacht_k)
	platz_idx = 0
	kachel = plaetze[0]
	position = karte.kachel_pos(kachel)
	rotation.y = blick_plaetze[0]
	_setze_schlafen()


func nacht(k: float) -> void:
	nacht_k = k
	_nacht_war = k
	for m: ShaderMaterial in mats:
		m.set_shader_parameter("fill", nacht_fuellung * (1.0 - k))


func _blick_fuer(idx: int) -> float:
	return blick_plaetze[idx]


func _clip_laenge(name_clip: String) -> float:
	if anim and anim.has_animation(name_clip):
		return anim.get_animation(name_clip).length
	return float(daten[name_clip])


func _dauer_bereich(key: String) -> float:
	var bereich: Array = daten[key]
	return zufall.randf_range(float(bereich[0]), float(bereich[1]))


func _spiele(name_clip: String, tempo: float = 1.0) -> void:
	spielt = name_clip
	pause = name_clip
	if modell:
		modell.position.y = -float(tiefster[name_clip])
	if anim and anim.has_animation(name_clip):
		if name_clip in EINMAL_CLIPS:
			anim.play(name_clip, blende_s, tempo)
			if anim.current_animation == name_clip and anim.current_animation_position > 0.0:
				anim.seek(0.0, true)
		elif anim.current_animation != name_clip:
			anim.play(name_clip, blende_s, tempo)
		else:
			anim.speed_scale = tempo


func _setze_schlafen() -> void:
	zustand = Zustand.SCHLAFEN
	uhr = _dauer_bereich("schlaf_s")
	_spiele("Schlafen", 1.0)


func _setze_aufstehen() -> void:
	zustand = Zustand.AUFSTEHEN
	uhr = _clip_laenge("Aufstehen")
	_spiele("Aufstehen", 1.0)


func _setze_strecken() -> void:
	zustand = Zustand.STRECKEN
	uhr = _clip_laenge("Strecken")
	_spiele("Strecken", 1.0)


func _setze_hinsetzen() -> void:
	zustand = Zustand.HINSETZEN
	_geputzt_hier = false
	uhr = _clip_laenge("Hinsetzen")
	_spiele("Hinsetzen", 1.0)


func _setze_sitzen() -> void:
	zustand = Zustand.SITZEN
	uhr = _dauer_bereich("sitz_s")
	_spiele("Sitzen", 1.0)


func _setze_putzen() -> void:
	zustand = Zustand.PUTZEN
	_geputzt_hier = true
	var dauer: float = _dauer_bereich("putz_s")
	uhr = dauer
	_spiele("Putzen", _clip_laenge("Putzen") / dauer)


func _setze_hinlegen() -> void:
	zustand = Zustand.HINLEGEN
	uhr = _clip_laenge("Hinlegen")
	_spiele("Hinlegen", 1.0)


func _held_kachel() -> Vector2i:
	if held == null or not is_instance_valid(held) or karte == null:
		return Vector2i(-99, -99)
	return karte.pos_kachel(held.position)


func nah_am_held(t: Vector2i) -> bool:
	var h := _held_kachel()
	return absi(t.x - h.x) + absi(t.y - h.y) <= 1


func _plane_weg(nach: Vector2i) -> Array[Vector2i]:
	var w: Array[Vector2i] = karte.weg(kachel, nach)
	if w.size() > 1:
		w.pop_front()
	var hk: Vector2i = _held_kachel()
	if not w.is_empty() and w.has(hk):
		var ohne: Array[Vector2i] = karte.weg_ohne(kachel, nach, hk)
		if ohne.size() > 1:
			ohne.pop_front()
			return ohne
	return w


func _starte_naechsten_platz() -> void:
	if plaetze.size() <= 1:
		_setze_hinsetzen()
		return
	platz_idx = (platz_idx + 1) % plaetze.size()
	var ziel: Vector2i = plaetze[platz_idx]
	weg = _plane_weg(ziel)
	if weg.is_empty():
		zustand = Zustand.STEHEN
		uhr = warte_blockiert_s
		_spiele("Stehen", 1.0)
		return
	ziel_kachel = weg.pop_front()
	if ziel_kachel == _held_kachel():
		weg.push_front(ziel_kachel)
		ziel_kachel = Vector2i(-1, -1)
		zustand = Zustand.STEHEN
		uhr = warte_blockiert_s
		_spiele("Stehen", 1.0)
		return
	zustand = Zustand.GEHEN
	_spiele("Gehen", gehen_faktor)


func _process(dt: float) -> void:
	schritt(dt)


## Ein Schritt der Katzen-Logik um [dt] Sekunden (fuer Lauf und deterministische Tests).
func schritt(dt: float) -> void:
	if not daten_ok or karte == null or plaetze.is_empty() or dt <= 0.0:
		return
	if not mats.is_empty() and not is_equal_approx(_nacht_war, nacht_k):
		nacht(nacht_k)
	match zustand:
		Zustand.SCHLAFEN:
			uhr -= dt
			if uhr <= 0.0:
				_setze_aufstehen()
		Zustand.AUFSTEHEN:
			uhr -= dt
			if uhr <= 0.0:
				_setze_strecken()
		Zustand.STRECKEN:
			uhr -= dt
			if uhr <= 0.0:
				_starte_naechsten_platz()
		Zustand.STEHEN:
			uhr -= dt
			if uhr <= 0.0:
				var ziel: Vector2i = plaetze[platz_idx]
				if kachel == ziel:
					_setze_hinsetzen()
				else:
					weg = _plane_weg(ziel)
					if not weg.is_empty() and weg[0] != _held_kachel():
						ziel_kachel = weg.pop_front()
						zustand = Zustand.GEHEN
						_spiele("Gehen", gehen_faktor)
					else:
						uhr = warte_blockiert_s
		Zustand.GEHEN:
			_gehe(dt)
		Zustand.HINSETZEN:
			rotation.y = Leute.drehe(rotation.y, _blick_fuer(platz_idx), dreh_rad_je_s * dt)
			uhr -= dt
			if uhr <= 0.0:
				_setze_sitzen()
		Zustand.SITZEN:
			rotation.y = Leute.drehe(rotation.y, _blick_fuer(platz_idx), dreh_rad_je_s * dt)
			uhr -= dt
			if uhr <= 0.0:
				if not _geputzt_hier and zufall.randf() < putz_chance:
					_setze_putzen()
				else:
					_setze_hinlegen()
		Zustand.PUTZEN:
			rotation.y = Leute.drehe(rotation.y, _blick_fuer(platz_idx), dreh_rad_je_s * dt)
			uhr -= dt
			if uhr <= 0.0:
				_setze_sitzen()
		Zustand.HINLEGEN:
			rotation.y = Leute.drehe(rotation.y, _blick_fuer(platz_idx), dreh_rad_je_s * dt)
			uhr -= dt
			if uhr <= 0.0:
				_setze_schlafen()


func _gehe(dt: float) -> void:
	if ziel_kachel.x < 0 or not karte.begehbar(ziel_kachel):
		ziel_kachel = Vector2i(-1, -1)
		zustand = Zustand.STEHEN
		uhr = warte_blockiert_s
		_spiele("Stehen", 1.0)
		return
	if ziel_kachel == _held_kachel():
		var neu_weg: Array[Vector2i] = _plane_weg(plaetze[platz_idx])
		if not neu_weg.is_empty() and neu_weg[0] != _held_kachel():
			weg = neu_weg
			ziel_kachel = weg.pop_front()
		else:
			weg.push_front(ziel_kachel)
			ziel_kachel = Vector2i(-1, -1)
			zustand = Zustand.STEHEN
			uhr = warte_blockiert_s
			_spiele("Stehen", 1.0)
			return
	var zp: Vector3 = karte.kachel_pos(ziel_kachel)
	var to: Vector3 = zp - position
	to.y = 0.0
	var tempo: float = gang * gehen_faktor / karte.schritt(ziel_kachel)
	var dist: float = to.length()
	if dist > 0.001:
		var soll: float = atan2(to.x, to.z)
		rotation.y = Leute.drehe(rotation.y, soll, dreh_rad_je_s * dt)
	var step: float = tempo * dt
	if dist <= step:
		position = Vector3(zp.x, position.y, zp.z)
		kachel = ziel_kachel
		if not weg.is_empty():
			ziel_kachel = weg.pop_front()
		else:
			ziel_kachel = Vector2i(-1, -1)
			_setze_hinsetzen()
		return
	var neu: Vector3 = position + to.normalized() * step
	var nk: Vector2i = karte.pos_kachel(neu)
	if karte.begehbar(nk):
		position = neu
		kachel = nk
	_spiele("Gehen", tempo / gang)

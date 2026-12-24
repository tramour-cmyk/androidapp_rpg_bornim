class_name Gasthausleben
extends Node3D
# Gasthaus-Katze (docs/LISTE-ABGLEICH-ALT.md „Gasthaus“): die rote Katze aus figuren/gasthaus_katze_r4c.glb
# schlaeft nacheinander an den in figuren/katze-info.json hinterlegten Plaetzen (Kamin, Fass, Raummitte),
# wacht auf, streckt sich, geht ueber begehbare Kacheln um Tresen und Tische zum naechsten Platz und legt sich neu.

const DATEI := "res://figuren/gasthaus_katze_r4c.glb"
const INFO_DATEI := "res://figuren/katze-info.json"

enum Zustand { SCHLAFEN, STRECKEN, STEHEN, GEHEN, SITZEN }

var karte: Karte
var held: Node3D
var daten: Dictionary = {}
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
var uhr := 0.0
var nacht_k := 0.0
var _nacht_war := -1.0
var gang := 0.25
var gehen_faktor := 1.0
var dreh_rad_je_s := 3.0
var blende_s := 0.2
var nacht_fuellung := 0.42
var warte_blockiert_s := 0.4
var tiefster: Dictionary = {}
var spielt := ""


static func lade_daten() -> Dictionary:
	if not FileAccess.file_exists(INFO_DATEI):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(INFO_DATEI))
	if parsed is Dictionary and parsed.get("rot") is Dictionary:
		return parsed["rot"]
	return {}


static func baue(k: Karte, h: Node3D) -> Gasthausleben:
	var g := Gasthausleben.new()
	g.name = "Gasthausleben"
	g.karte = k
	g.held = h
	g._einrichten()
	return g


func _einrichten() -> void:
	daten = lade_daten()
	if daten.is_empty():
		push_error("Gasthausleben: %s fehlt oder ist ungueltig" % INFO_DATEI)
		return
	for p: Variant in daten.get("plaetze", []):
		if p is Array and p.size() >= 2:
			var t := Vector2i(int(p[0]), int(p[1]))
			if karte and karte.begehbar(t):
				plaetze.append(t)
	if plaetze.is_empty():
		push_error("Gasthausleben: keine begehbaren Schlafplaetze in %s" % INFO_DATEI)
		return
	for b: Variant in daten.get("blick_plaetze", []):
		blick_plaetze.append(float(b))
	gang = maxf(float(daten.get("gehen_m_je_s", 0.25)), 0.01)
	gehen_faktor = float(daten.get("gehen_faktor", 1.0))
	dreh_rad_je_s = float(daten.get("dreh_rad_je_s", 3.0))
	blende_s = float(daten.get("schritt_blende_s", 0.2))
	nacht_fuellung = float(daten.get("nacht_fuellung", 0.42))
	warte_blockiert_s = float(daten.get("warte_blockiert_s", 0.4))
	tiefster = daten.get("tiefster_punkt_m", {})
	zufall.seed = int(daten.get("atem_seed", 70))

	if FileAccess.file_exists(DATEI):
		modell = ModellSpeicher.kopie(DATEI)
		if modell:
			add_child(modell)
			Gebiet.male(modell, null, 2, mats)
			anim = Gebiet.finde(modell, "AnimationPlayer") as AnimationPlayer
			if anim:
				Gebiet.bewegungen(anim, ["Stehen", "Gehen", "Sitzen", "Schlafen"])
			Gebiet.tier_atem_an(modell, int(daten.get("atem_seed", 70)))

	platz_idx = 0
	kachel = plaetze[0]
	position = karte.kachel_pos(kachel)
	rotation.y = _blick_fuer(0)
	_setze_schlafen()


func _blick_fuer(idx: int) -> float:
	if idx >= 0 and idx < blick_plaetze.size():
		return blick_plaetze[idx]
	return 0.0


func _clip_laenge(name_clip: String, fallback: float) -> float:
	if anim and anim.has_animation(name_clip):
		return anim.get_animation(name_clip).length
	return float(daten.get(name_clip, fallback))


func _dauer_bereich(key: String, fallback_min: float, fallback_max: float) -> float:
	var bereich: Variant = daten.get(key, [fallback_min, fallback_max])
	if bereich is Array and bereich.size() >= 2:
		return zufall.randf_range(float(bereich[0]), float(bereich[1]))
	return fallback_min


func _spiele(name_clip: String, tempo: float = 1.0) -> void:
	spielt = name_clip
	if modell:
		modell.position.y = -float(tiefster.get(name_clip, 0.0))
	if anim and anim.has_animation(name_clip):
		if anim.current_animation != name_clip:
			anim.play(name_clip, blende_s, tempo)
		else:
			anim.speed_scale = tempo


func _setze_schlafen() -> void:
	zustand = Zustand.SCHLAFEN
	uhr = _dauer_bereich("schlaf_s", 10.0, 16.0)
	_spiele("Schlafen", 1.0)


func _setze_strecken() -> void:
	zustand = Zustand.STRECKEN
	uhr = _clip_laenge("Strecken", 3.0)
	_spiele("Strecken", 1.0)
	if anim and anim.has_animation("Strecken"):
		anim.seek(0.0, true)


func _setze_sitzen() -> void:
	zustand = Zustand.SITZEN
	uhr = _dauer_bereich("sitz_s", 2.0, 3.5)
	_spiele("Sitzen", 1.0)


func _held_kachel() -> Vector2i:
	if held == null or not is_instance_valid(held) or karte == null:
		return Vector2i(-99, -99)
	return karte.pos_kachel(held.position)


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
		_setze_schlafen()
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
	if karte == null or plaetze.is_empty() or dt <= 0.0:
		return
	if not mats.is_empty() and not is_equal_approx(_nacht_war, nacht_k):
		_nacht_war = nacht_k
		for m: ShaderMaterial in mats:
			m.set_shader_parameter("fill", nacht_fuellung * (1.0 - nacht_k))
	match zustand:
		Zustand.SCHLAFEN:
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
					_setze_sitzen()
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
		Zustand.SITZEN:
			var blick_ziel: float = _blick_fuer(platz_idx)
			rotation.y = Leute.drehe(rotation.y, blick_ziel, dreh_rad_je_s * dt)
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
			_setze_sitzen()
		return
	var neu: Vector3 = position + to.normalized() * step
	var nk: Vector2i = karte.pos_kachel(neu)
	if karte.begehbar(nk):
		position = neu
		kachel = nk
	_spiele("Gehen", tempo / gang)

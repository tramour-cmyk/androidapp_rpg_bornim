extends RefCounted
# 1753 (120, Chef 16.10. „120 ja“, Form Probe 1; 20.11., 14:43 „Nur Jäger Lücken füllen.“): Musik in Schichten wie alt
# Game.threat() und MusicDirector.shade (Kotlin 1aa01530c, App 565a669bc). Nähert sich ein Jäger (Streuner.temper() „JAEGER“),
# der den Helden noch nicht bemerkt hat, wächst eine dunkle Streicherspur, die Ortsmusik wird leiser (bis 45 %) und dumpfer
# (Tiefpass, Probe 1: 700 Hz); dreht er ab, weicht alles in 2 s, die Spur bleibt 4 s gewählt; bemerkt er den Helden, schweigen
# Musik und Spur in 0,4 s bis zum Kampf. Nur Wald und Höhle (Chef: im Dorf nicht). Spuren im Wechsel, nie zweimal dieselbe.
# lage() ist rein (Test ohne Szene); aus_herde() liest herde.gd nur.

const FERN := 8                  # 120: ab etwa 8 Feldern (Chef 16.10.); alt FAR_TILES 10
const DIM := 0.55                # MusicDirector.DIM: Musik bis 45 %
const BEMERKT_MS := 400.0        # NOTICE_FADE_MS
const ORT_MS := 2000.0           # PLACE_FADE_MS: Kommen und Weichen
const HALTEN_MS := 4000.0        # LAYER_HOLD_MS
const SPUREN := ["spur_cello", "spur_gedehnt", "spur_tief"]
const SZENEN := ["FOREST", "CAVE"]
const OFFEN_HZ := 20000.0
const DUMPF_HZ := 700.0          # Probe 1: Tiefpass bei 700 Hz

const KEINE := {"naehe": 0.0, "bemerkt": false}

var musik := 1.0                 # Faktor auf die Ortsmusik
var spur := 0.0                  # Pegel der Spur (1 = so laut wie die Musik)
var dumpf := 0.0                 # 0 offen, 1 Tiefpass bei 700 Hz (alt DARK 0,8 mit 24 dB je Oktave; Probe 1: 700 Hz)
var name := ""                   # gewählte Spur, leer: keine
var _zuletzt := ""
var _gesehen := -100000.0
var _uhr := 0.0
var zufall := RandomNumberGenerator.new()


## Nähe eines Jägers auf [dist] Feldern: 0 ab FERN, 1 an der Bemerkgrenze [reichweite]
static func naehe(dist: int, reichweite: int) -> float:
	if FERN <= reichweite:
		return 1.0 if dist <= FERN else 0.0
	return clampf(float(FERN - dist) / float(FERN - reichweite), 0.0, 1.0)


## Trägt die Musikszene [szene] (Klang.szene_von der Kartenart) die Spur? Wald und Höhle ja, Dorf und Häuser nie
static func mit_spur(szene: String) -> bool:
	return szene in SZENEN


## Die Lage für die Musik, rein: [monster] je {temper, dist, jagt, heimweg, ruhig}; [stark] Held 5 Stufen über der Karte (alle
## meiden ihn), [schutz] Held am Schutzort, [still] Herde aus oder beachtet ihn nicht. Nur Jäger zählen (Lauerer, Wanderer nie);
## einer, der jagt, hat den Helden bemerkt; ruhig oder auf dem Heimweg zählt nicht.
static func lage(monster: Array, reichweite: int, szene: String, stark := false, schutz := false, still := false) -> Dictionary:
	if not mit_spur(szene) or stark or schutz or still:
		return KEINE
	var n := 0.0
	var bemerkt := false
	for m in monster:
		if String(m.get("temper", "")) != "JAEGER" or bool(m.get("ruhig", false)):
			continue
		if bool(m.get("jagt", false)):
			bemerkt = true
			continue
		if bool(m.get("heimweg", false)):
			continue
		n = maxf(n, naehe(int(m.get("dist", 99)), int(m.get("weit", reichweite))))     # weit: so weit sieht dieser (im Schein einer Wandfackel weiter)
	return {"naehe": n, "bemerkt": bemerkt}


## Die Lage aus der Herde der Karte (herde.gd, nur lesen; Zahlen wie Herde.schritt)
static func aus_herde(herde, szene: String) -> Dictionary:
	if herde == null or not is_instance_valid(herde) or herde.spiel == null or herde.spiel.held == null:
		return KEINE
	var h: Vector2i = herde.spiel.held.kachel
	var hw = herde.spiel.held_werte()
	var stark: bool = hw.stufe >= int(herde.karte.daten.get("stufe", 1)) + 5
	var still: bool = herde.aus or Herde.beachten_nicht or herde.jetzt < herde.frieden_bis
	var l := []
	for s in herde.liste:
		l.append({"temper": s.temper(), "dist": absi(s.kachel.x - h.x) + absi(s.kachel.y - h.y), "jagt": s.jagt,
			"heimweg": s.heimweg, "ruhig": herde.jetzt < s.ruhig_bis, "weit": herde.sieht_weit(s)})
	return lage(l, herde.reichweite(), szene, stark, not herde.sicher(h).is_empty(), still)


## Ein Takt von [dt_ms]: Musik, Spur und Dumpfheit folgen der [lage]; bemerkt in 0,4 s, sonst in 2 s je ganzem Weg
func schritt(dt_ms: float, l: Dictionary) -> void:
	_uhr += dt_ms
	var n: float = clampf(float(l.get("naehe", 0.0)), 0.0, 1.0)
	var bemerkt: bool = l.get("bemerkt", false)
	if n > 0.0 or bemerkt:
		if name == "":
			var frei := SPUREN.filter(func(x): return x != _zuletzt)
			name = frei[zufall.randi_range(0, frei.size() - 1)]
			_zuletzt = name
		_gesehen = _uhr
	elif _uhr - _gesehen > HALTEN_MS:
		name = ""
	var ms := BEMERKT_MS if bemerkt else ORT_MS
	musik = _naeher(musik, 0.0 if bemerkt else 1.0 - DIM * n, dt_ms, ms)
	spur = _naeher(spur, 0.0 if bemerkt else n, dt_ms, ms)
	dumpf = _naeher(dumpf, n, dt_ms, ms)


## Außerhalb von Wald und Höhle (Kampf, Sieg, Dorf): alles sofort offen, keine Spur
func zuruecksetzen() -> void:
	musik = 1.0
	spur = 0.0
	dumpf = 0.0
	name = ""


## Grenzfrequenz des Tiefpasses für [d] (0 offen, 1 bei 700 Hz), geometrisch
static func grenze_hz(d: float) -> float:
	return OFFEN_HZ * pow(DUMPF_HZ / OFFEN_HZ, clampf(d, 0.0, 1.0))


static func _naeher(jetzt: float, soll: float, dt_ms: float, ms: float) -> float:
	var s := dt_ms / ms
	return minf(soll, jetzt + s) if soll > jetzt else maxf(soll, jetzt - s)

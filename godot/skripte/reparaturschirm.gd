class_name ReparaturSchirm
extends Control
# 3.5 Borin repariert (Chef 07.12. ueber Sokrates 11:28: Einzelreparatur): dieselbe Liste wie das Reparaturset („Was flicken?“, das
# Fenster 549a aus Menue.fenster): oben „Alles reparieren (n Gold)“, darunter jedes beschaedigte Stueck mit seinem Preis, einzeln
# antippbar; was das Gold nicht deckt, ausgegraut. Zu (Abbrechen, Android-Zurueck, daneben tippen, alles repariert): Signal zu.

signal zu(repariert: bool)
signal bezahlt
signal gewaehlt(g: Dictionary)   # K1-075: dieses Stueck will der Held selbst flicken (selbst); danach kein zu

const DP := AktionsKnopf.DP

var hw: BrsHeld
var z: Zustand
var wer := "borin"
var selbst := false   # K1-075: Metall fuer den Amboss (Flicken), ohne Gold
var repariert := false
var offen: Control = null
var _neu := false
var _fertig := false

signal zu_schwer   # K1-075: ein graues Stueck am Amboss angetippt
signal gesperrt    # K1-141: eines, das er schon verdorben hat

func _init(hw_: BrsHeld, z_: Zustand, wer_ := "borin", selbst_ := false) -> void:
	hw = hw_; z = z_; wer = wer_; selbst = selbst_
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _ready() -> void: baue()

func _bezahlt() -> void:
	repariert = true
	bezahlt.emit()

func baue() -> void:
	if offen != null and is_instance_valid(offen):
		_neu = true
		offen.queue_free()
		offen = null
	var a := {"stuecke": Flicken.stuecke(hw, z), "preis": 0} if selbst else Reparatur.angebot(hw, z, wer)
	if (a["stuecke"] as Array).is_empty():
		schliesse()
		return
	var de := Sprache.aktiv() == "de"
	var zeilen: Array = []
	var alles_preis := int(a["preis"])
	if not selbst: zeilen.append(zeile(Sprache.t(Geschichte.mit_gold(Geschichte.BORIN_REP["alles"], alles_preis)), "", z.gold >= alles_preis, Stil.BRIGHT, func():
		if Reparatur.alles(hw, z, wer): _bezahlt()
		schliesse()))
	for g: Dictionary in a["stuecke"]:
		if selbst:
			var verdorben := Flicken.gesperrt(z, g)
			zeilen.append(ReparaturSchirm.stueck_zeile(g, "", not verdorben and not Flicken.zu_schwer(hw, g), func():   # verdorben oder ueber seinem Rang: grau, der Tipp sagt warum
				_fertig = true
				gewaehlt.emit(g), func():
					_fertig = true
					if verdorben: gesperrt.emit()
					else: zu_schwer.emit()))
			continue
		var p := Reparatur.preis(g, wer, z)
		zeilen.append(ReparaturSchirm.stueck_zeile(g, "%d Gold" % p if de else "%d gold" % p, z.gold >= p, func():
			if Reparatur.einzeln(z, g, wer): _bezahlt()
			baue()))
	offen = Menue.fenster(self, Sprache.t(Menue.SET_TEXT["wahl"]), Stil.GOLD, zeilen, [[Sprache.t(Menue.ABBRECHEN), func(): pass]])
	for c: Control in zeilen: c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_neu = false
	# Fund 308 (Chef 07.12., 17:26): das alte Fenster geht erst nach dem Neuaufbau (queue_free) und schloss sonst den Schirm;
	# nur das jeweils offene Fenster schliesst ihn
	var dieses := offen
	offen.tree_exited.connect(func(): if dieses == offen and not _neu: schliesse())

## eine Zeile ueber die ganze Breite: links der Text, rechts der Preis und „›“; [frei] false: ausgegraut, ohne Wirkung
func zeile(text: String, preis: String, frei: bool, farbe: Color, tat: Callable) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", int(8 * DP))
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.custom_minimum_size.y = 48 * DP
	var grau := Color(Stil.DIM, 0.75)
	var l := Stil.txt(text, 15, farbe if frei else grau)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	if preis != "":
		var pl := Stil.txt(preis, 14, Spielstaende.ANGABE if frei else grau)
		pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pl.size_flags_horizontal = Control.SIZE_SHRINK_END
		pl.autowrap_mode = TextServer.AUTOWRAP_OFF
		pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		h.add_child(pl)
	h.add_child(Spielstaende.pfeil(Stil.GOLD if frei else grau, false))
	var p := Spielstaende.tippbar(h, func(): if frei: tat.call(), frei)
	p.set_meta("frei", frei)   # fuer den Test
	return p

## Zeile eines Stuecks (Chef 07.12. ueber Sokrates 13:03), bei Borin und im Reparaturset: Bild wie in Tasche und Laden (stueck_rahmen mit
## Zustandsbalken) · Name in der Farbe der Seltenheit, darunter das Zustandswort in seiner Farbe,
## darunter der Wert, den es so noch hat (Beute.kennwert, Chef 28.12.) · Preis ([preis] leer: keiner) · „›“
static func stueck_zeile(g: Dictionary, preis: String, frei: bool, tat: Callable, sonst := Callable()) -> Control:
	var de := Sprache.aktiv() == "de"
	var grau := Color(Stil.DIM, 0.75)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", int(10 * DP))
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.custom_minimum_size.y = 56 * DP
	var bild := Menue.stueck_rahmen(g, 42)
	if not frei: bild.modulate.a = 0.5
	h.add_child(bild)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", int(2 * DP))
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var farbe := Color(Menue.SELTEN.get(String(g["rarity"]), "e6ddcb"))
	var n := Stil.zeile(Beute.name(g), 15, farbe if frei else Color(farbe, 0.5))
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	n.custom_minimum_size.x = 60 * DP
	n.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(n)
	var zw := Stil.zeile(Menue.ZUSTAND[Menue.zustand_von(g)][0 if de else 1], 13, Menue.zustand_farbe(g) if frei else grau)
	zw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(zw)
	if Beute.kennwert(g) != "":
		var kw := Stil.zeile(Beute.kennwert(g), 13, Stil.DIM if frei else grau)
		kw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(kw)
	h.add_child(v)
	if preis != "":
		var pl := Stil.txt(preis, 14, Spielstaende.ANGABE if frei else grau)
		pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pl.autowrap_mode = TextServer.AUTOWRAP_OFF
		h.add_child(pl)
	h.add_child(Spielstaende.pfeil(Stil.GOLD if frei else grau, false))
	var p := Spielstaende.tippbar(h, func():
		if frei: tat.call()
		elif sonst.is_valid(): sonst.call(), frei or sonst.is_valid())
	p.set_meta("frei", frei)   # fuer den Test
	return p

func schliesse() -> void:
	if _fertig: return
	_fertig = true
	if offen != null and is_instance_valid(offen):
		_neu = true
		offen.queue_free()
	zu.emit(repariert)

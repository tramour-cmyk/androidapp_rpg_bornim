extends SceneTree
# 3.1 / 2.6 Lehrmeister-Kern, Zeichen bei Neuem (Auftrag Bello 28.12.; Chef im Chat 28.12.: „… dass die Spieler wissen, dass es was
# gibt, dass man da was verfolgen kann. Dazu müssen sie angesprochen werden. Dafür gibt es ja … dieses Ausrufungszeichen und Gesten
# auch, dass jemand halt was Neues zum Mitteilen hat.“). Das Zeichen gibt es (Vorgang 134, 399.1: goldenes „!“, gehobene Hand, Ruf
# ohne Worte; skripte/ruf.gd Ruf.neu, spiel.gd rufe_neu, leute.gd rufe). Hier steht fest, dass es beim Lehrmeister greift:
#  1 Anklang fällig (Wert der Daten erreicht, Satz noch nicht gehört): Zeichen; nach dem Gespräch weg. Nimmt man den Wert heraus, nie.
#  2 Einladung fällig (Schwelle erreicht, noch nicht eingeladen): Zeichen.
#  3 Grenze in Kapitel 1 fällig (Anwärter, Kern am Ende von Geselle): Zeichen; nach dem Gespräch weg, auch bei anderem Wortlaut.
#  4 bleibt: wer noch nie mit dem Lehrmeister sprach, sieht kein Zeichen (134: „Fremde nie“); ohne Neues kein Zeichen.
# Ohne Bild, Ende 0 oder 1. Maßgeblich ist die Zeile LEHRMEISTERZEICHEN.
# Aufruf: im Ordner godot mit -s res://tests/lehrmeister_zeichen.gd (vorher werte.json, texte.json, karten.json in daten/)

const UEBLICH := [Geschichte.QUEST_STARTED, Geschichte.BARRIER_OPEN, Geschichte.HERBALIST_MET, Geschichte.HUNTER_MET, Geschichte.KROGG_DEFEATED]
const NOCHMAL := 6  # so viele weitere Gespräche: ein anderer Wortlaut derselben Zeile ist nichts Neues

var fehler := 0

func pruefe(ok: bool, was: String) -> void:
	print(("gut    " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func held(werte: Dictionary, flaggen: Array = []) -> Zustand:
	var z := Zustand.new()
	z.name = "Tom"
	z.fert = BrsFertigkeit.neuer_stand(werte)
	for f: String in flaggen: z.setze(f)
	return z

## der Held spricht [wer] an und hört zu Ende, wie spiel.gd (met_, Ruf.gehoert davor und danach), ohne einen Knopf zu wählen.
## Zurück: die Marken der gesagten Zeilen
func spricht(z: Zustand, wer: String) -> Array:
	z.setze("met_" + wer)
	Ruf.gehoert(z, wer, false)
	var m: Array = []
	for c: Dictionary in Geschichte.gespraech(wer, z):
		match String(c["art"]):
			"flagge": z.setze(String(c["flagge"]))
			"variante":
				var v: Array = z.varianten.get(String(c["marke"]), [0, -1])
				z.varianten[String(c["marke"])] = [int(v[0]) + 1, int(c["wahl"])]
			"sagen": m.append(String(c.get("marke", "")))
	Ruf.gehoert(z, wer, true)
	return m

func kern(w: Dictionary, wer: String, wert: int) -> Dictionary:
	var p: Dictionary = w["personen"][wer]
	var r := {}
	for f: String in p.get("einladung_zaehlt", p["kernfertigkeiten"]): r[f] = wert
	return r

func _init() -> void:
	Sprache.setze("de")
	Sprache.lade()
	var w: Dictionary = BrsHeld.lade().get("lehrmeister", {})
	var a: Dictionary = w.get("anklang", {})
	var e := int(w["einladung_wert"])
	var ab := int(w["probe_wert"])
	pruefe(a.size() > 0 and (w["einladend"] as Array).size() > 0, "werte.json „lehrmeister“ führt Anklang und Einladende")
	# ------------------------------------------------------------------ 1 Anklang
	for wer: String in a:
		var f := String(a[wer]["fertigkeit"])
		var m := "447.4.%s.anklang" % wer
		var probe := int(a[wer].get("wert", -1))   # der Auslöser aus den Daten des Spiels
		pruefe(probe > 0, "1 %s: die Daten tragen einen Auslöser" % wer)
		a[wer].erase("wert")
		var z := held({f: e - 1}, UEBLICH)
		spricht(z, wer)
		pruefe(not Ruf.neu(z, wer), "1 %s, %s auf %d, kein Auslöser in den Daten: kein Zeichen" % [wer, f, e - 1])
		if probe > 0: a[wer]["wert"] = probe
		z = held({f: probe}, UEBLICH)
		pruefe(not Ruf.neu(z, wer), "4 %s, Anklang fällig, aber nie mit ihm gesprochen: kein Zeichen (Fremde nie)" % wer)
		z = held({f: probe - 1}, UEBLICH)
		spricht(z, wer)
		pruefe(not Ruf.neu(z, wer), "1 %s, eins unter dem Auslöser, nach dem Gespräch: kein Zeichen" % wer)
		z.fert = BrsFertigkeit.neuer_stand({f: probe})
		pruefe(Lehrmeister.anklang(z, wer) and Ruf.neu(z, wer), "1 %s, Anklang fällig: über ihm steht das Zeichen" % wer)
		pruefe(spricht(z, wer).has(m), "1 %s: angesprochen, sagt er den Satz" % wer)
		pruefe(not Ruf.neu(z, wer), "1 %s, Satz gehört: kein Zeichen mehr" % wer)
	# ------------------------------------------------------------------ 2 Einladung, 3 Grenze
	for wer: String in w["einladend"]:
		var p := String(w["personen"][wer]["pfad"])
		var frei := UEBLICH + ["job_bw_%s" % wer, "job_bw_%s_done" % wer]   # eine Bewährungsprobe steht nicht davor
		var z := held(kern(w, wer, e - 1), frei)
		spricht(z, wer)
		pruefe(not Ruf.neu(z, wer), "2 %s, Kern eins unter der Schwelle, nach dem Gespräch: kein Zeichen" % wer)
		z.fert = BrsFertigkeit.neuer_stand(kern(w, wer, e))
		pruefe(Ruf.neu(z, wer), "2 %s, Einladung fällig: über ihm steht das Zeichen" % wer)
		pruefe(spricht(z, wer).any(func(x: String) -> bool: return x.ends_with(".ruf")) and z.has(Lehrmeister.eingeladen(p)), "2 %s: angesprochen, lädt er ein" % wer)
		pruefe(not Ruf.neu(z, wer), "2 %s, Einladung gehört: kein Zeichen mehr" % wer)
		# 3 Grenze
		var an := frei + [Lehrmeister.eingeladen(p), Lehrmeister.anwaerter(p)]
		z = held(kern(w, wer, ab - 1), an)
		spricht(z, wer)
		pruefe(not Lehrmeister.grenze(z, wer) and not Ruf.neu(z, wer), "3 %s, Anwärter, Kern eins unter dem Ende von Geselle, nach dem Gespräch: kein Zeichen" % wer)
		z.fert = BrsFertigkeit.neuer_stand(kern(w, wer, ab))
		pruefe(Lehrmeister.grenze(z, wer) and Ruf.neu(z, wer), "3 %s, Grenze fällig: über ihm steht das Zeichen" % wer)
		pruefe(spricht(z, wer).any(func(x: String) -> bool: return x.ends_with(".grenze")), "3 %s: angesprochen, sagt er die Zeile" % wer)
		pruefe(not Ruf.neu(z, wer), "3 %s, Zeile gehört: kein Zeichen mehr" % wer)
		var ruhig := true
		for i in NOCHMAL:
			spricht(z, wer)
			ruhig = ruhig and not Ruf.neu(z, wer)
		pruefe(ruhig, "3 %s: auch nach %d weiteren Gesprächen (andere Wortlaute) kein Zeichen" % [wer, NOCHMAL])
	print("LEHRMEISTERZEICHEN %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

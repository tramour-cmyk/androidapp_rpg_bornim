extends SceneTree
# 3.1 / 2.6 Lehrmeister-Kern, Teil 2a (Release-Plan Kapitel 1 v3; Chef 25.12. Daumen 454514189, 454514190; Chef 27.12.: „Auch das
# mit den Lehrmeistern dachte ich, hätten wir schon entschieden.“): Einladung bei Jorin, Morwen, Osric und Garrick.
# Quelle der Regel und der Texte: docs/STORY-LEHRMEISTER-K1.md („Für Tom“, Wortlaute), Pfadnamen docs/STORY-HANDBUCH-2.md [423.pfad.liste].
#  1 Schwelle aus den Daten (werte.json „lehrmeister“), 2 „Ja.“, 3 „Noch nicht.“, 4 Karte, 5 Wechsel, 6 Thessa lädt nicht ein, Garrick
#  mit dem Bogen allein (Chef 27.12., Daumen 454514261; Liste und Bedingung stehen in den Daten), 7 Ruf-Gruß bleibt, 8 Speichern, 9 Wortlaut Zeichen für Zeichen aus der Quelle.
# Ohne Bild, Ende 0 oder 1. Maßgeblich ist die Zeile LEHRMEISTEREINLADUNG.
# Aufruf: im Ordner godot mit -s res://tests/lehrmeister_einladung.gd (vorher werte.json, texte.json, karten.json in daten/)

const MODUL := "res://regeln/lehrmeister.gd"
const QUELLE := "../docs/STORY-LEHRMEISTER-K1.md"
const HANDBUCH := "../docs/STORY-HANDBUCH-2.md"
const JA := "Ja."
const NEIN := "Noch nicht."
const PFAD := "Über den Pfad sprechen"

var fehler := 0
var lm: Object = null   # das Skript der Regel; fehlt es (vor dem Bau), sind die Prüfungen rot

func pruefe(ok: bool, was: String) -> void:
	print(("gut    " if ok else "FEHLER ") + was)
	if not ok: fehler += 1

func gleich(was: String, ist: Variant, soll: Variant) -> void:
	pruefe(typeof(ist) == typeof(soll) and ist == soll, "%s (%s)" % [was, str(ist) if ist != soll else "wie erwartet"])

## Held mit den Fertigkeitswerten [werte] und den Flaggen [flaggen]
func held(werte: Dictionary, flaggen: Array = []) -> Zustand:
	var z := Zustand.new()
	z.name = "Tom"
	z.fert = BrsFertigkeit.neuer_stand(werte)
	for f: String in flaggen: z.setze(f)
	return z

## spielt die Befehle [bef] wie spiel.gd (weiter, _knopf_danach, _knopf_gewaehlt): Flaggen und Varianten wirken auf [z]; steht unter
## einer Zeile ein Knopf mit dem nächsten Wort aus [wahl], wird er gewählt, sonst ausgelassen. Zurück: je Zeile [marke, deutsch, Knöpfe]
func spiele(z: Zustand, bef: Array, wahl: Array = []) -> Array:
	var szene := bef.duplicate()
	var offen := wahl.duplicate()
	var zeilen: Array = []
	while not szene.is_empty():
		var c: Dictionary = szene.pop_front()
		match String(c["art"]):
			"flagge": z.setze(String(c["flagge"]))
			"flagge_weg": z.flaggen.erase(String(c["flagge"]))
			"variante":
				var v: Array = z.varianten.get(String(c["marke"]), [0, -1])
				z.varianten[String(c["marke"])] = [int(v[0]) + 1, int(c["wahl"])]
			"sagen":
				var knoepfe: Array = []
				var i := 0
				while i < szene.size():
					var a := String(szene[i]["art"])
					if a == "variante":
						i += 1; continue
					if a != "knopf": break
					knoepfe.append(szene[i])
					szene.remove_at(i)
				zeilen.append([String(c.get("marke", "")), String(c["text"]["de"]), knoepfe.map(func(k: Dictionary) -> String: return String(k["knopf"]["de"])), String(c["text"]["en"]), c.has("wer")])
				if not knoepfe.is_empty() and not offen.is_empty():
					for k: Dictionary in knoepfe:
						if String(k["knopf"]["de"]) == String(offen[0]):
							offen.pop_front()
							var dann: Array = k.get("dann", [])
							for j in range(dann.size() - 1, -1, -1): szene.push_front(dann[j])
							break
	pruefe(offen.is_empty(), "alle gewollten Knöpfe standen da (%s übrig)" % str(offen))
	return zeilen

func marken(zeilen: Array) -> Array: return zeilen.map(func(q: Array) -> String: return String(q[0]))
func zahl(zeilen: Array, marke: String) -> int: return marken(zeilen).count(marke)
## Knöpfe unter den Zeilen mit [marke] (bei mehreren Sprechblasen stehen sie unter der letzten)
func knoepfe(zeilen: Array, marke: String) -> Array:
	var k: Array = []
	for q: Array in zeilen:
		if String(q[0]) == marke: k.append_array(q[2])
	return k
func text(zeilen: Array, marke: String, en := false) -> String:
	for q: Array in zeilen:
		if String(q[0]) == marke: return String(q[3 if en else 1])
	return ""

func rede(z: Zustand, wer: String, wahl: Array = []) -> Array: return spiele(z, Geschichte.gespraech(wer, z), wahl)

## Flaggen, mit denen [wer] ein übliches Gespräch führt (Schlagbaum offen, bekannt gemacht)
const UEBLICH := [Geschichte.QUEST_STARTED, Geschichte.BARRIER_OPEN, Geschichte.HERBALIST_MET, Geschichte.HUNTER_MET, Geschichte.KROGG_DEFEATED]

## bei [wer] bekannt (Ruf 3.3): ein Auftrag von ihm ist abgegeben
func bekannt(z: Zustand, wer: String) -> void:
	for j: Dictionary in Auftraege.alle():
		if String(j["geber"]) == wer:
			z.setze("job_%s" % j["id"]); z.setze("job_%s_done" % j["id"])

func _init() -> void:
	Sprache.setze("de")
	Sprache.lade()
	if ResourceLoader.exists(MODUL): lm = load(MODUL)
	pruefe(lm != null, "die Regel steht in " + MODUL)
	var w: Dictionary = BrsHeld.lade().get("lehrmeister", {})
	pruefe(not w.is_empty(), "werte.json hat den Block „lehrmeister“")
	if lm == null or w.is_empty():
		print("LEHRMEISTEREINLADUNG %d Fehler" % maxi(fehler, 1))
		quit(1)
		return
	# ------------------------------------------------------------------ Daten: Schwellen und Liste, nichts im Code
	gleich("einladung_wert aus der Quelle (erster Wert über der Rangdecke 24)", int(w["einladung_wert"]), 25)
	gleich("einladung_kernfertigkeiten", int(w["einladung_kernfertigkeiten"]), 2)
	gleich("probe_wert angelegt (Teil 2b)", int(w["probe_wert"]), 49)
	gleich("einladende Lehrmeister (Garrick: Chef 27.12., Daumen 454514261)", w["einladend"], ["jorin", "morwen", "osric", "garrick"])
	gleich("Jorin: Wächter mit Schild und Schwerer Rüstung", [w["personen"]["jorin"]["pfad"], w["personen"]["jorin"]["kernfertigkeiten"]], ["waechter", ["Schild", "Schwere Rüstung"]])
	gleich("Morwen: Magier mit Evokation und Schutzmagie", [w["personen"]["morwen"]["pfad"], w["personen"]["morwen"]["kernfertigkeiten"]], ["magier", ["Evokation", "Schutzmagie"]])
	gleich("Osric: Heiler mit Heilmagie, Schutzmagie, Heilkunde", [w["personen"]["osric"]["pfad"], w["personen"]["osric"]["kernfertigkeiten"]], ["heiler", ["Heilmagie", "Schutzmagie", "Heilkunde"]])
	var e := int(w["einladung_wert"])
	# ------------------------------------------------------------------ 1 Schwelle
	var z := held({"Schild": e - 1, "Schwere Rüstung": e - 1}, UEBLICH)
	pruefe(zahl(rede(z, "jorin"), "447.4.jorin.ruf") == 0 and not z.has(lm.call("eingeladen", "waechter")), "knapp unter der Schwelle: keine Einladung")
	z = held({"Schild": e + 20, "Schwere Rüstung": e - 1}, UEBLICH)
	pruefe(zahl(rede(z, "jorin"), "447.4.jorin.ruf") == 0, "nur eine Kernfertigkeit darüber: keine Einladung")
	z = held({"Schild": e, "Schwere Rüstung": e}, UEBLICH)
	var g := Geschichte.gespraech("jorin", z)
	pruefe(not z.has(lm.call("eingeladen", "waechter")), "ein Blick auf das Gespräch ändert nichts am Stand")
	var r := spiele(z, g)
	gleich("mit dem Wert: Ruf, Frage, dann das Übliche", marken(r).slice(0, 3), ["447.4.jorin.ruf", "447.4.jorin.frage", "504.jorin.offen"])
	gleich("unter der Frage: Ja. und Noch nicht.", knoepfe(r, "447.4.jorin.frage"), [JA, NEIN])
	pruefe(z.has(lm.call("eingeladen", "waechter")), "eingeladen ist gemerkt")
	w["einladung_wert"] = e + 5   # die Schwelle im geladenen Datenstand ändern: die Einladung folgt der neuen Zahl
	z = held({"Schild": e + 4, "Schwere Rüstung": e + 4}, UEBLICH)
	pruefe(zahl(rede(z, "jorin"), "447.4.jorin.ruf") == 0, "Schwelle in den Daten gehoben: der alte Wert reicht nicht mehr")
	z = held({"Schild": e + 5, "Schwere Rüstung": e + 5}, UEBLICH)
	pruefe(zahl(rede(z, "jorin"), "447.4.jorin.ruf") == 1, "Schwelle in den Daten gehoben: der neue Wert reicht")
	w["einladung_wert"] = e - 10
	z = held({"Schild": e - 10, "Schwere Rüstung": e - 10}, UEBLICH)
	pruefe(zahl(rede(z, "jorin"), "447.4.jorin.ruf") == 1, "Schwelle in den Daten gesenkt: die Einladung kommt früher")
	w["einladung_wert"] = e
	w["einladung_kernfertigkeiten"] = 1
	z = held({"Schild": e}, UEBLICH)
	pruefe(zahl(rede(z, "jorin"), "447.4.jorin.ruf") == 1, "Zahl der Kernfertigkeiten in den Daten gesenkt: eine genügt")
	w["einladung_kernfertigkeiten"] = 2
	# Osric: je zwei der drei genügen, Heilkunde zählt mit
	z = held({"Heilmagie": e, "Schutzmagie": e}, UEBLICH)
	pruefe(zahl(rede(z, "osric"), "447.4.osric.heiler.ruf") == 1, "Osric: Heilmagie und Schutzmagie")
	z = held({"Heilmagie": e, "Heilkunde": e}, UEBLICH)
	r = rede(z, "osric")
	pruefe(zahl(r, "447.4.osric.heiler.ruf") == 1 and zahl(r, "447.4.osric.heiler.frage") == 1, "Osric: Heilmagie und Heilkunde")
	gleich("Osric: nach der Einladung folgt sein üblicher Gruß", marken(r)[2], "504.osric.gruss")
	z = held({"Heilkunde": e}, UEBLICH)
	pruefe(zahl(rede(z, "osric"), "447.4.osric.heiler.ruf") == 0, "Osric: Heilkunde allein reicht nicht")
	z = held({"Evokation": e, "Schutzmagie": e}, UEBLICH)
	r = rede(z, "morwen")
	gleich("Morwen: Ruf, Frage, dann das Übliche", marken(r).slice(0, 3), ["447.4.morwen.magier.ruf", "447.4.morwen.magier.frage", "504.morwen.wieder"])
	# ------------------------------------------------------------------ 2 „Ja.“
	z = held({"Schild": e, "Schwere Rüstung": e}, UEBLICH)
	r = rede(z, "jorin", [JA])
	gleich("Ja: Ruf, Frage, Ja-Zeile, Systemzeile, dann das Übliche", marken(r).slice(0, 5), ["447.4.jorin.ruf", "447.4.jorin.frage", "447.4.jorin.ja", "447.4.sys.anwaerter", "504.jorin.offen"])
	gleich("Systemzeile nennt den Pfad", text(r, "447.4.sys.anwaerter"), "Du bist Anwärter: Wächter.")
	gleich("Systemzeile englisch", text(r, "447.4.sys.anwaerter", true), "You are an Aspirant: Warden.")
	pruefe(z.has(lm.call("anwaerter", "waechter")) and String(lm.call("anwaerter_pfad", z)) == "waechter", "Anwärter ist gemerkt")
	for n in 3:
		r = rede(z, "jorin")
		pruefe(zahl(r, "447.4.jorin.hinweis") == 1 and marken(r)[0] == "447.4.jorin.hinweis" and marken(r)[1] == "504.jorin.offen", "Anwärter, Gespräch %d: Hinweis genau einmal vor dem Üblichen" % (n + 1))
		pruefe(zahl(r, "447.4.jorin.ruf") + zahl(r, "447.4.jorin.frage") + zahl(r, "447.4.jorin.ja") == 0 and knoepfe(r, "504.jorin.offen").is_empty(), "Anwärter, Gespräch %d: keine Frage, keine Wahl mehr" % (n + 1))
	# ------------------------------------------------------------------ 3 „Noch nicht.“
	z = held({"Schild": e, "Schwere Rüstung": e}, UEBLICH)
	r = rede(z, "jorin", [NEIN])
	gleich("Noch nicht: Ruf, Frage, Nein-Zeile, dann das Übliche", marken(r).slice(0, 4), ["447.4.jorin.ruf", "447.4.jorin.frage", "447.4.jorin.nein", "504.jorin.offen"])
	pruefe(not z.has(lm.call("anwaerter", "waechter")) and z.has(lm.call("eingeladen", "waechter")), "Noch nicht: eingeladen, kein Anwärter")
	r = rede(z, "jorin", [NEIN])
	gleich("nächstes Gespräch: Nachfrage genau einmal, wieder Ja / Noch nicht", [marken(r).slice(0, 3), knoepfe(r, "447.4.jorin.nachfrage")], [["447.4.jorin.nachfrage", "447.4.jorin.nein", "504.jorin.offen"], [JA, NEIN]])
	pruefe(zahl(r, "447.4.jorin.ruf") + zahl(r, "447.4.jorin.frage") == 0, "Ruf und Frage hört man nur einmal")
	for n in 2:
		r = rede(z, "jorin")
		pruefe(zahl(r, "447.4.jorin.nachfrage") + zahl(r, "447.4.jorin.frage") + zahl(r, "447.4.jorin.wieder") == 0, "danach fragt er nicht von selbst (Gespräch %d)" % (n + 1))
		gleich("die Wahl „Über den Pfad sprechen“ bleibt (Gespräch %d)" % (n + 1), knoepfe(r, "504.jorin.offen"), [PFAD])
		pruefe(r[1][0] == "504.jorin.offen" and r[1][2] == [PFAD] and (r[0][2] as Array).is_empty(), "die Wahl steht unter der letzten Sprechblase seiner ersten Zeile (Gespräch %d)" % (n + 1))
	r = rede(z, "jorin", [PFAD, NEIN])
	gleich("Über den Pfad sprechen: Wieder-Zeile mit Ja / Noch nicht", [zahl(r, "447.4.jorin.wieder"), knoepfe(r, "447.4.jorin.wieder"), zahl(r, "447.4.jorin.nein")], [1, [JA, NEIN], 1])
	r = rede(z, "jorin", [PFAD, JA])
	pruefe(zahl(r, "447.4.jorin.ja") == 1 and zahl(r, "447.4.sys.anwaerter") == 1 and z.has(lm.call("anwaerter", "waechter")), "Über den Pfad sprechen, Ja: Anwärter")
	# wer die Frage weder mit Ja noch mit Noch nicht beantwortet (weitertippt), steht wie nach „Noch nicht.“
	z = held({"Schild": e, "Schwere Rüstung": e}, UEBLICH)
	rede(z, "jorin")
	r = rede(z, "jorin")
	pruefe(zahl(r, "447.4.jorin.nachfrage") == 1 and zahl(r, "447.4.jorin.ruf") == 0, "Frage ausgelassen: beim nächsten Gespräch die Nachfrage, kein zweiter Ruf")
	# ------------------------------------------------------------------ 5 Wechsel
	z = held({"Schild": e, "Schwere Rüstung": e, "Evokation": e, "Schutzmagie": e}, UEBLICH)
	rede(z, "jorin", [JA])
	r = rede(z, "morwen", [JA, JA])
	gleich("schon Anwärter bei Jorin, Einladung bei Morwen: Ruf, Wechsel, Frage, Systemzeile, Ja-Zeile, Anwärter", marken(r).slice(0, 6),
		["447.4.morwen.magier.ruf", "447.4.wechsel", "447.4.morwen.magier.frage", "447.4.sys.wechsel", "447.4.morwen.ja", "447.4.sys.anwaerter"])
	gleich("Wechsel-Systemzeile nennt den alten Pfad", text(r, "447.4.sys.wechsel"), "Du gibst den Pfad Wächter auf. Wirklich wechseln?")
	gleich("Wechsel-Systemzeile hat eine eigene Bestätigung", knoepfe(r, "447.4.sys.wechsel"), [JA, NEIN])
	pruefe(String(lm.call("anwaerter_pfad", z)) == "magier" and not z.has(lm.call("anwaerter", "waechter")), "nach Ja und Bestätigung: Anwärter des zweiten, nicht mehr des ersten")
	pruefe(zahl(rede(z, "jorin"), "447.4.jorin.hinweis") == 0, "der alte Lehrmeister gibt keinen Hinweis mehr")
	z = held({"Schild": e, "Schwere Rüstung": e, "Evokation": e, "Schutzmagie": e}, UEBLICH)
	rede(z, "jorin", [JA])
	r = rede(z, "morwen", [JA, NEIN])
	pruefe(String(lm.call("anwaerter_pfad", z)) == "waechter" and zahl(r, "447.4.morwen.ja") == 0 and zahl(r, "447.4.morwen.nein") == 1, "Wechsel nicht bestätigt: er bleibt Anwärter des ersten")
	r = rede(z, "morwen", [JA, JA])
	gleich("Nachfrage beim zweiten: Wechsel-Zeile davor", marken(r).slice(0, 2), ["447.4.wechsel", "447.4.morwen.nachfrage"])
	gleich("{weg} in der Nachfrage", text(r, "447.4.morwen.nachfrage"), "Du hast neulich gezögert. Einmal frag ich noch: Magier?")
	pruefe(zahl(r, "447.4.wechsel.selbst") == 0, "[447.4.wechsel.selbst] kommt nicht vor")
	# ------------------------------------------------------------------ 6 Thessa lädt nicht ein; Garrick mit dem Bogen allein; alles aus den Daten
	z = held({"Bogen": 60, "Tiere beruhigen": 60, "Jagd": 60, "Schlösser knacken": 60, "Fallen entschärfen": 60, "Spähen": 60}, UEBLICH)
	r = rede(z, "thessa")
	pruefe(marken(r).all(func(m: String) -> bool: return not m.begins_with("447.4.thessa")) and not z.has(lm.call("eingeladen", "schatzjaeger")), "Thessa lädt nicht ein, auch über der Schwelle")
	(w["einladend"] as Array).append("thessa")
	r = rede(z, "thessa")
	pruefe(zahl(r, "447.4.thessa.ruf") == 1 and zahl(r, "447.4.thessa.frage") == 1, "steht ein weiterer Lehrmeister in der Liste der Daten, lädt er ein")
	(w["einladend"] as Array).erase("thessa")
	pruefe(zahl(rede(z, "thessa"), "447.4.thessa.nachfrage") == 0, "aus der Liste genommen: sie fragt nicht nach")
	# Garrick (Chef 27.12., Daumen 454514261, Weg A): der Bogen allein genügt; Jagd und Tiere beruhigen zählen nicht; kein Hinweis
	var gk: Dictionary = w["personen"]["garrick"]
	gleich("Garrick: Bedingung als Daten", [gk["einladung_zaehlt"], int(gk["einladung_kernfertigkeiten"]), gk["hinweis"]], [["Bogen"], 1, false])
	z = held({"Bogen": e - 1, "Tiere beruhigen": 60, "Jagd": 60}, UEBLICH)
	pruefe(zahl(rede(z, "garrick"), "447.4.garrick.waldlaeufer.ruf") == 0, "Garrick: Bogen knapp darunter, Jagd und Tiere beruhigen hoch: keine Einladung")
	z = held({"Bogen": e}, UEBLICH)
	r = rede(z, "garrick", [JA])
	gleich("Garrick: Bogen allein: Ruf, Frage, Ja-Zeile, Systemzeile, dann das Übliche", marken(r).slice(0, 5), ["447.4.garrick.waldlaeufer.ruf", "447.4.garrick.waldlaeufer.frage", "447.4.garrick.ja", "447.4.sys.anwaerter", "504.garrick.rast"])
	gleich("Garrick: Systemzeile", text(r, "447.4.sys.anwaerter"), "Du bist Anwärter: Fährtenleser.")
	r = rede(z, "garrick")
	pruefe(zahl(r, "447.4.garrick.waldlaeufer.hinweis") == 0 and marken(r)[0] == "504.garrick.rast", "Garrick: als Anwärter kein Hinweis (ruht bis Kapitel 2), nur das Übliche")
	gk["hinweis"] = true
	pruefe(zahl(rede(z, "garrick"), "447.4.garrick.waldlaeufer.hinweis") == 1, "Garrick: stellen die Daten den Hinweis an, kommt er")
	gk["hinweis"] = false
	z = held({"Bogen": e}, UEBLICH)
	rede(z, "garrick", [NEIN])
	r = rede(z, "garrick", [NEIN])
	gleich("Garrick: {weg} in der Nachfrage", text(r, "447.4.garrick.nachfrage"), "Ich hab dich neulich was gefragt. Fährtenleser? Ich frag kein drittes Mal.")
	gk["einladung_kernfertigkeiten"] = 2; gk.erase("einladung_zaehlt")
	z = held({"Bogen": e}, UEBLICH)
	pruefe(zahl(rede(z, "garrick"), "447.4.garrick.waldlaeufer.ruf") == 0, "Garrick: ohne seine Ausnahme in den Daten gilt die Regel der zwei Kernfertigkeiten")
	gk["einladung_kernfertigkeiten"] = 1; gk["einladung_zaehlt"] = ["Bogen"]
	# ------------------------------------------------------------------ 7 Ruf
	z = held({"Schild": e, "Schwere Rüstung": e}, UEBLICH)
	bekannt(z, "jorin")
	pruefe(Ansehen.bekannt(z, "jorin"), "Jorin: Held ist bekannt")
	r = rede(z, "jorin", [JA])
	pruefe(zahl(r, "447.4.jorin.ruf") == 1 and zahl(r, "447.4.jorin.ja") == 1 and zahl(r, "447.4.ruf.jorin.gruss") == 1, "Jorin bekannt: Einladung und Ruf-Gruß")
	r = rede(z, "jorin")
	pruefe(zahl(r, "447.4.jorin.hinweis") == 1 and zahl(r, "447.4.ruf.jorin.gruss") == 1 and marken(r).find("447.4.jorin.hinweis") < marken(r).find("447.4.ruf.jorin.gruss"), "Jorin bekannt: Hinweis und Ruf-Gruß")
	z = held({"Evokation": e, "Schutzmagie": e}, UEBLICH)
	bekannt(z, "morwen")
	pruefe(Ansehen.bekannt(z, "morwen"), "Morwen: Held ist bekannt")
	r = rede(z, "morwen", [NEIN])
	pruefe(zahl(r, "447.4.morwen.magier.ruf") == 1 and zahl(r, "447.4.morwen.nein") == 1 and zahl(r, "447.4.ruf.morwen.gruss") == 1, "Morwen bekannt: Einladung und Ruf-Gruß")
	rede(z, "morwen")
	r = rede(z, "morwen")
	pruefe(zahl(r, "447.4.ruf.morwen.gruss") == 1 and knoepfe(r, "447.4.ruf.morwen.gruss") == [PFAD], "Morwen bekannt: die Wahl steht unter dem Ruf-Gruß")
	# ------------------------------------------------------------------ 8 Speichern
	z = held({"Schild": e, "Schwere Rüstung": e, "Heilmagie": e, "Schutzmagie": e}, UEBLICH)
	rede(z, "jorin", [JA])
	rede(z, "osric", [NEIN])
	var z2 := Zustand.aus_daten(JSON.parse_string(JSON.stringify(z.als_daten())))
	pruefe(z2.has(lm.call("anwaerter", "waechter")) and String(lm.call("anwaerter_pfad", z2)) == "waechter", "Anwärter übersteht Speichern und Laden")
	pruefe(z2.has(lm.call("eingeladen", "heiler")) and not z2.has(lm.call("anwaerter", "heiler")), "eingeladen und „Noch nicht“ überstehen Speichern und Laden")
	r = rede(z2, "osric")
	pruefe(zahl(r, "447.4.osric.nachfrage") == 1 and zahl(r, "447.4.wechsel") == 1, "nach dem Laden: Osric fragt einmal nach")
	gleich("{weg} bei Osric", text(r, "447.4.osric.nachfrage"), "Du warst neulich nicht bereit. Ein letztes Mal frage ich von mir aus: Heiler?")
	pruefe(zahl(rede(z2, "jorin"), "447.4.jorin.hinweis") == 1, "nach dem Laden: Jorin gibt den Hinweis")
	# ------------------------------------------------------------------ 4 Karte
	var kr := Kartenreiter.new(z, {"karte": String(Kartenreiter._karten().keys()[0]), "x": 1, "y": 1}, 600.0, Callable())
	z.setze("met_jorin"); z.setze("met_osric"); z.setze("met_morwen")
	var mk := kr.alle_zeichen()
	var je := {}
	for m: Dictionary in mk:
		if String(m["art"]) == "PERSON" and not je.has(String(m.get("wer", ""))): je[String(m["wer"])] = m
	pruefe(String(je["jorin"]["text"]["de"]).ends_with("\nLehrmeister: Wächter") and String(je["jorin"]["text"]["en"]).ends_with("\nMentor: Warden"), "Karte: zweite Zeile unter Jorin (%s)" % String(je["jorin"]["text"]["de"]).replace("\n", " | "))
	gleich("Karte: die zweite Zeile ist ein eigenes Feld", je["jorin"].get("lehrmeister", {}), {"de": "Lehrmeister: Wächter", "en": "Mentor: Warden"})
	pruefe(String(je["osric"]["text"]["de"]).ends_with("\nLehrmeister: Heiler"), "Karte: auch nach „Noch nicht.“ (Osric)")
	pruefe(not String(je["morwen"]["text"]["de"]).contains("Lehrmeister") and not (je["morwen"] as Dictionary).has("lehrmeister"), "Karte: ohne Einladung keine zweite Zeile (Morwen)")
	z.setze("job_stones")   # Jorins Auftrag angenommen: die Zeile unter dem Auftrag bleibt „– was“, ohne den Lehrmeister
	var auftrag := kr.alle_zeichen().filter(func(m: Dictionary) -> bool: return String(m["art"]) == "GIVER" and String(m.get("wer", "")) == "jorin")
	pruefe(not auftrag.is_empty() and auftrag.all(func(m: Dictionary) -> bool: return not String(m["text"]["de"]).contains("Lehrmeister") and String(m["text"]["de"]).ends_with("\n– " + String(je["jorin"]["text"]["de"]).get_slice("\n", 0).get_slice(" – ", 1))), "Karte: die Zeile unter Jorins Auftrag bleibt unverändert")
	kr.free()
	# ------------------------------------------------------------------ 9 Wortlaut aus der Quelle, deutsch und englisch
	var basis := ProjectSettings.globalize_path("res://")
	var quelle := FileAccess.get_file_as_string(basis.path_join(QUELLE))
	var handbuch := FileAccess.get_file_as_string(basis.path_join(HANDBUCH))
	pruefe(quelle != "" and handbuch != "", "die Quellen sind lesbar (docs/STORY-LEHRMEISTER-K1.md, docs/STORY-HANDBUCH-2.md)")
	var je_marke := {}   # Marke -> alle Zeilen der Quelle, die mit ihr beginnen
	for zl: String in quelle.split("\n"):
		if zl.begins_with("`[447.4."):
			var m := zl.get_slice("`", 1).trim_prefix("[").trim_suffix("]")
			je_marke[m] = String(je_marke.get(m, "")) + "\n" + zl.strip_edges() + "\n"
	var alle: Dictionary = lm.call("wortlaute")   # Marke -> [[deutsch, englisch], …]
	var soll := {"447.4.wahl.pfad": 1, "447.4.wahl.ja": 1, "447.4.wahl.nein": 1, "447.4.sys.anwaerter": 1, "447.4.sys.wechsel": 1, "447.4.wechsel": 3, "447.4.karte": 1,
		"447.4.jorin.ruf": 1, "447.4.jorin.frage": 1, "447.4.jorin.ja": 1, "447.4.jorin.hinweis": 3, "447.4.jorin.nein": 3, "447.4.jorin.nachfrage": 1, "447.4.jorin.wieder": 3,
		"447.4.morwen.magier.ruf": 1, "447.4.morwen.magier.frage": 1, "447.4.morwen.ja": 1, "447.4.morwen.magier.hinweis": 3, "447.4.morwen.nein": 3, "447.4.morwen.nachfrage": 1, "447.4.morwen.wieder": 3,
		"447.4.osric.heiler.ruf": 1, "447.4.osric.heiler.frage": 1, "447.4.osric.ja": 1, "447.4.osric.heiler.hinweis": 3, "447.4.osric.nein": 3, "447.4.osric.nachfrage": 1, "447.4.osric.wieder": 3,
		"447.4.garrick.waldlaeufer.ruf": 1, "447.4.garrick.waldlaeufer.frage": 1, "447.4.garrick.ja": 1, "447.4.garrick.nein": 3, "447.4.garrick.nachfrage": 1, "447.4.garrick.wieder": 3}
	for m: String in soll:
		gleich("Wortlaute von [%s]" % m, (alle.get(m, []) as Array).size(), int(soll[m]))
	var falsch := 0
	for m: String in alle:
		for t: Array in alle[m]:
			var stueck := "%s / EN: %s" % [t[0], t[1]]
			var q := String(je_marke.get(m, ""))
			var i := q.find(stueck)
			var davor := q.substr(0, i) if i >= 0 else ""
			var danach := q.substr(i + stueck.length()) if i >= 0 else ""
			var ok := i >= 0 and (davor.ends_with("` ") or davor.ends_with(") ") or davor.ends_with(". ")) and (danach.begins_with("\n") or danach.begins_with(" · ") or danach.begins_with(" ("))
			if not ok:
				falsch += 1
				print("FEHLER Wortlaut [%s] nicht Zeichen für Zeichen in der Quelle: %s" % [m, stueck])
	fehler += falsch
	pruefe(falsch == 0, "alle %d Marken stehen wortgleich in der Quelle, deutsch und englisch" % alle.size())
	var namen: Dictionary = lm.call("pfadnamen")
	for p: String in ["waechter", "magier", "heiler", "waldlaeufer"]:
		pruefe(handbuch.contains("**%s** (" % namen[p]["de"]) and handbuch.contains("**%s** (" % namen[p]["en"]), "Pfadname %s / %s steht in [423.pfad.liste]" % [namen[p]["de"], namen[p]["en"]])
	# gezeigte Zeilen: Sprecher und Erzähler, englisch, {name} bleibt für spiel.gd
	z = held({"Heilmagie": e, "Schutzmagie": e}, UEBLICH)
	r = rede(z, "osric", [JA])
	gleich("Osric Ruf deutsch", text(r, "447.4.osric.heiler.ruf"), "Ich habe gesehen, wie du Wunden versorgst. Du hast ein Gespür dafür, {name}.")
	gleich("Osric Ruf englisch", text(r, "447.4.osric.heiler.ruf", true), "I've seen how you tend wounds. You have a feel for it, {name}.")
	for q: Array in r:
		if String(q[0]).begins_with("447.4.sys."): pruefe(not bool(q[4]), "Systemzeile [%s] ist erzählt, ohne Sprecher" % q[0])
		elif String(q[0]).begins_with("447.4.osric"): pruefe(bool(q[4]), "[%s] spricht Osric" % q[0])
	var gehoert := {}
	for n in 12:
		for q: Array in rede(z, "osric"):
			if String(q[0]) == "447.4.osric.heiler.hinweis": gehoert[String(q[1])] = true
	gleich("Hinweis: alle drei Wortlaute kommen vor", gehoert.size(), 3)
	print("LEHRMEISTEREINLADUNG %d Fehler" % fehler)
	quit(1 if fehler > 0 else 0)

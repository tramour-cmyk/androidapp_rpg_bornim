class_name Lehrmeister
# 3.1 / 2.6 Lehrmeister-Kern, Teil 2a (Release-Plan Kapitel 1 v3: „1 Anwärter-Einladung + 1 Gesellen-Bewährungsprobe je Kernstil“; Chef
# 25.12. Daumen 454514189 und 454514190; Chef 27.12.: „Auch das mit den Lehrmeistern dachte ich, hätten wir schon entschieden.“):
# die Einladung. Regel und Wortlaut: docs/STORY-LEHRMEISTER-K1.md („Für Tom“), Regelwerk docs/DESIGN-BRS.md Abschnitt 5.
# Alle Zahlen und wer einlädt stehen in werte.json „lehrmeister“ (einladung_wert, einladung_kernfertigkeiten, einladend, je Person
# Pfad und Kernfertigkeiten); nichts hängt an den Rängen im Code. Gemerkt wird in Flaggen des Spielstands (kein neues Feld):
# eingeladen, nachgefragt, Anwärter. Das Gespräch bekommt die Zeilen in Geschichte.gespraech (einbauen), die Karte die zweite Zeile
# in kartenreiter.gd (karte). Teil 2b (Probe) baut hier weiter.

static func w() -> Dictionary:
	var b: Variant = BrsHeld.lade().get("lehrmeister", {})
	return b if b is Dictionary else {}

## Eintrag der Person [wer] (pfad, kernfertigkeiten) oder leer
static func person(wer: String) -> Dictionary:
	var p: Variant = (w().get("personen", {}) as Dictionary).get(wer, {})
	return p if p is Dictionary else {}

## Pfad, zu dem [wer] einlädt; leer, wenn er nicht in der Liste der einladenden Lehrmeister steht
static func pfad(wer: String) -> String:
	return String(person(wer).get("pfad", "")) if (w().get("einladend", []) as Array).has(wer) else ""

static func eingeladen(p: String) -> String: return "lehrmeister_%s_eingeladen" % p     # die Einladung ist ausgesprochen (auch nach „Noch nicht.“)
static func nachgefragt(p: String) -> String: return "lehrmeister_%s_nachgefragt" % p   # die eine Nachfrage ist gestellt
static func anwaerter(p: String) -> String: return "lehrmeister_%s_anwaerter" % p       # der Held ist Anwärter dieses Pfads

## der Pfad, dessen Anwärter der Held ist, oder leer
static func anwaerter_pfad(s: Zustand) -> String:
	for wer: String in (w().get("personen", {}) as Dictionary):
		var p := String(person(wer).get("pfad", ""))
		if p != "" and s.has(anwaerter(p)): return p
	return ""

## die Schwelle der Einladung: mindestens einladung_kernfertigkeiten Kernfertigkeiten des Pfads von [wer] stehen bei einladung_wert.
## Je Person können die Daten die Zahl (einladung_kernfertigkeiten) und die Fertigkeiten, die zählen (einladung_zaehlt), enger fassen
static func schwelle(s: Zustand, wer: String) -> bool:
	var fs := s.fertigkeiten_stand()
	if fs.is_empty() or pfad(wer) == "": return false
	var p := person(wer)
	var ab := int(w().get("einladung_wert", 0))
	var n := 0
	for f: String in (p.get("einladung_zaehlt", p.get("kernfertigkeiten", [])) as Array):
		if BrsFertigkeit.wert(fs, f) >= ab: n += 1
	return n >= int(p.get("einladung_kernfertigkeiten", w().get("einladung_kernfertigkeiten", 0)))

## Grenze in Kapitel 1 (docs/STORY-LEHRMEISTER-K1.md „Für Tom“; Chef 27.12., Daumen 454514284: die Probe kommt erst mit Kapitel 2):
## alle Kernfertigkeiten des Pfads von [wer] stehen am Ende von Geselle (probe_wert). Es zählen dieselben Fertigkeiten wie bei der
## Einladung (einladung_zaehlt, sonst kernfertigkeiten): bei Garrick in Kapitel 1 der Bogen
static func grenze(s: Zustand, wer: String) -> bool:
	var fs := s.fertigkeiten_stand()
	if fs.is_empty() or pfad(wer) == "" or not w().has("probe_wert"): return false
	var p := person(wer)
	var ab := int(w()["probe_wert"])
	var kern: Array = p.get("einladung_zaehlt", p.get("kernfertigkeiten", []))
	return not kern.is_empty() and kern.all(func(f: String) -> bool: return BrsFertigkeit.wert(fs, f) >= ab)

static func angeklungen(wer: String) -> String: return "lehrmeister_%s_angeklungen" % wer   # der Anklang-Satz ist gefallen

## Anklang in Kapitel 1 (docs/STORY-LEHRMEISTER-K1.md, Abschnitt dazu; Chef 26.12. „Frage 3 klingt gut, so machen.“): die Fertigkeit,
## die [wer] später lehren könnte, steht beim Wert der Daten (werte.json „lehrmeister“ „anklang“: je Person „fertigkeit“ und „wert“).
## Ohne „wert“ fällt der Satz nie: den Auslöser entscheidet der Chef
static func anklang(s: Zustand, wer: String) -> bool:
	var d: Variant = (w().get("anklang", {}) as Dictionary).get(wer, {})
	var fs := s.fertigkeiten_stand()
	if not (d is Dictionary) or not (d as Dictionary).has("wert") or fs.is_empty() or s.has(angeklungen(wer)): return false
	return BrsFertigkeit.wert(fs, String(d.get("fertigkeit", ""))) >= int(d["wert"])

## der Anklang-Satz von [wer], einmal, vor seinem üblichen Text; leer, wenn er nicht fällt
static func _anklang(wer: String, s: Zustand, sprecher: Dictionary) -> Array:
	if not anklang(s, wer): return []
	return [{"art": "flagge", "flagge": angeklungen(wer)}, _zeile(marke(wer, "anklang"), sprecher, pfad(wer))]

## Namen der Pfade für {weg} und {wege} ([423.pfad.liste], docs/STORY-HANDBUCH-2.md)
static func pfadnamen() -> Dictionary: return PFADE
static func wortlaute() -> Dictionary: return ZEILEN

static func _name(p: String) -> Dictionary:
	var n: Variant = PFADE.get(p, {})
	return n if n is Dictionary else {}

## Marke der Zeile [art] von [wer]: mit dem Pfad im Namen, wo die Quelle sie je Pfad führt (…ruf, …frage, …hinweis), sonst ohne
static func marke(wer: String, art: String) -> String:
	var m := "447.4.%s.%s.%s" % [wer, String(person(wer).get("pfad", "")), art]
	return m if ZEILEN.has(m) else "447.4.%s.%s" % [wer, art]

## Wortlaut [nr] der Marke [m] als {de, en}; {weg} und {wege} sind der Name des Pfads [p]
static func text(m: String, p := "", nr := 0) -> Dictionary:
	var t: Array = (ZEILEN.get(m, PROBEN.get(m, [])) as Array)[nr]
	var n := _name(p)
	var r := {}
	for i: int in SPRACHEN.size():
		var l: String = SPRACHEN[i]
		r[l] = String(t[i]).replace("{weg}", String(n.get(l, ""))).replace("{wege}", String(n.get(l, "")))
	return r

## eine Zeile mit einem Wortlaut; [sprecher] leer: erzählt (Systemzeile)
static func _zeile(m: String, sprecher: Dictionary, p := "") -> Dictionary:
	var c := {"art": "sagen", "text": text(m, p), "marke": m}
	if not sprecher.is_empty(): c["wer"] = sprecher
	return c

## eine Zeile mit mehreren Wortlauten (504: beim ersten Mal der erste, danach nie zweimal derselbe)
static func _variante(s: Zustand, m: String, sprecher: Dictionary, p: String) -> Array:
	var k := Skript.new()
	var alle: Array = []
	for nr: int in (ZEILEN.get(m, []) as Array).size():
		var t := text(m, p, nr)
		alle.append([[t["de"], t["en"]]])
	k.variante_eigen(s, m, sprecher, alle)
	return k.befehle

## der Knopf mit der Aufschrift [m]; ist [m] laut Daten („ablehnung“) das eigene Nein der Wahl, trägt er das Kennzeichen
## „ablehnung“ (Chef 27.12., Wahl A: dann entfällt „‹ Nicht jetzt“, Steuerung.knoepfe_an)
static func _knopf(m: String, dann: Array) -> Dictionary:
	var k := {"art": "knopf", "knopf": text(m), "dann": dann}
	if (w().get("ablehnung", []) as Array).has(m): k["ablehnung"] = true
	return k

## die Frage [art] (frage, nachfrage, wieder) von [wer] mit der Wahl „Ja.“ / „Noch nicht.“; wer schon Anwärter eines anderen Pfads
## ist, hört davor [447.4.wechsel] und bestätigt nach „Ja.“ die Systemzeile [447.4.sys.wechsel] eigens (Wechsel ohne Verlust)
static func _frage(s: Zustand, wer: String, art: String, sprecher: Dictionary) -> Array:
	var p := pfad(wer)
	var alt := anwaerter_pfad(s)
	var nein := _variante(s, marke(wer, "nein"), sprecher, p)
	var ja: Array = [{"art": "flagge", "flagge": anwaerter(p)}, _zeile(marke(wer, "ja"), sprecher, p), _zeile("447.4.sys.anwaerter", {}, p)]
	var bef: Array = []
	if alt != "":
		bef.append_array(_variante(s, "447.4.wechsel", sprecher, p))
		ja = [_zeile("447.4.sys.wechsel", {}, alt), _knopf("447.4.wahl.ja", [{"art": "flagge_weg", "flagge": anwaerter(alt)}] + ja), _knopf("447.4.wahl.nein", nein)]
	if art == "wieder": bef.append_array(_variante(s, marke(wer, art), sprecher, p))
	else: bef.append(_zeile(marke(wer, art), sprecher, p))
	bef.append(_knopf("447.4.wahl.ja", ja))
	bef.append(_knopf("447.4.wahl.nein", nein))
	return bef

## das Gespräch [bef] mit [wer] (Sprecher [sprecher]) mit den Zeilen des Lehrmeisters, je vor seinem üblichen Text:
## Unter der Schwelle, noch nicht eingeladen: einmal …anklang, sobald die Daten einen Auslöser nennen.
## Anwärter: einmal …hinweis, am Ende von Geselle stattdessen …grenze. Schwelle erreicht und noch nicht eingeladen: …ruf, …frage mit der Wahl. Eingeladen ohne Ja: beim
## nächsten Gespräch einmal …nachfrage mit der Wahl, danach nur noch die Wahl „Über den Pfad sprechen“ unter seiner ersten Zeile
## (führt zu …wieder). Wer nicht einlädt (Liste in den Daten), dessen Gespräch bleibt, wie es ist
static func einbauen(wer: String, s: Zustand, bef: Array, sprecher: Dictionary) -> Array:
	var p := pfad(wer)
	if p == "" or s == null: return bef
	if s.has(anwaerter(p)):   # der Hinweis entfällt, wo die Daten ihn abstellen („hinweis“: false)
		if grenze(s, wer): return _variante(s, marke(wer, "grenze"), sprecher, p) + bef
		return (_variante(s, marke(wer, "hinweis"), sprecher, p) if bool(person(wer).get("hinweis", true)) else []) + bef
	if not s.has(eingeladen(p)):
		if not schwelle(s, wer): return _anklang(wer, s, sprecher) + bef
		return [{"art": "flagge", "flagge": eingeladen(p)}, _zeile(marke(wer, "ruf"), sprecher, p)] + _frage(s, wer, "frage", sprecher) + bef
	if not s.has(nachgefragt(p)):
		return [{"art": "flagge", "flagge": nachgefragt(p)}] + _frage(s, wer, "nachfrage", sprecher) + bef
	var i := _nach_erster_zeile(bef)
	if i < 0: return bef
	return bef.slice(0, i) + [_knopf("447.4.wahl.pfad", _frage(s, wer, "wieder", sprecher))] + bef.slice(i)

## die Stelle unter der ersten Zeile des üblichen Texts [bef]: nach ihrer letzten Sprechblase und deren Buchführung („variante“);
## -1, wenn niemand spricht
static func _nach_erster_zeile(bef: Array) -> int:
	var i := 0
	while i < bef.size() and String(bef[i]["art"]) != "sagen": i += 1
	if i >= bef.size(): return -1
	var m := String(bef[i].get("marke", ""))
	i += 1
	while m != "" and i < bef.size() and String(bef[i]["art"]) == "sagen" and String(bef[i].get("marke", "")) == m: i += 1
	while i < bef.size() and String(bef[i]["art"]) == "variante": i += 1
	return i

## stellt [wer] in diesem Gespräch von sich aus seine Frage zum Pfad (Einladung oder die eine Nachfrage; einbauen)?
static func fragt(wer: String, s: Zustand) -> bool:
	var p := pfad(wer)
	if p == "" or s == null or s.has(anwaerter(p)): return false
	return schwelle(s, wer) if not s.has(eingeladen(p)) else not s.has(nachgefragt(p))

static func angeboten(id: String) -> String: return "lehrmeister_%s_angeboten" % id   # die Bewährungsprobe ist einmal angeboten

## Bewährungsprobe außerhalb des Kampfs (docs/STORY-LEHRMEISTER-K1.md, Abschnitt dazu; Chef 27.12., Daumen 454514263, 454514266):
## wartet die Fertigkeit der Probe, die [wer] gibt (texte.json „auftraege“ mit „probe“, werte.json „bewaehrung“), an der Decke, sagt
## er vor seinem üblichen Text [k1r.bw.<wer>.angebot] mit der Wahl „Ja.“ / „Noch nicht.“. Nach „Noch nicht.“ fragt er nicht von
## selbst wieder: unter seiner ersten Zeile bleibt ein Knopf mit dem Titel der Probe (nach dem zum Pfad), er führt zum unveränderten
## Angebot. Stellt er in diesem Gespräch seine Frage zum Pfad ([pfadfrage]), kommt das Angebot erst im nächsten
static func bewaehrung(wer: String, s: Zustand, bef: Array, sprecher: Dictionary, pfadfrage: bool) -> Array:
	if s == null or pfadfrage: return bef
	var j := Auftraege.probe_von(wer)
	var fs := s.fertigkeiten_stand()
	if j.is_empty() or fs.is_empty() or s.has("job_" + String(j["id"])) or Auftraege.erledigt(s, j): return bef
	if not BrsFertigkeit.probe_offen(fs, String(Auftraege.probe_daten(j).get("fertigkeit", ""))): return bef
	var angebot: Array = [_zeile("k1r.bw.%s.angebot" % wer, sprecher),
		_knopf("447.4.wahl.ja", [{"art": "flagge", "flagge": "job_" + String(j["id"])}, _zeile("k1r.bw.%s.ja" % wer, sprecher)]),
		_knopf("447.4.wahl.nein", _variante(s, marke(wer, "nein"), sprecher, pfad(wer)))]
	if not s.has(angeboten(String(j["id"]))): return [{"art": "flagge", "flagge": angeboten(String(j["id"]))}] + angebot + bef
	var i := _nach_erster_zeile(bef)
	if i < 0: return bef
	if i < bef.size() and String(bef[i]["art"]) == "knopf" and bef[i]["knopf"] == text("447.4.wahl.pfad"): i += 1   # der Knopf zum Pfad zuerst
	return bef.slice(0, i) + [{"art": "knopf", "knopf": j["titel"], "dann": angebot}] + bef.slice(i)

## [447.4.karte]: die zweite Zeile unter [wer] im Schalter „Leute“, sobald er eingeladen hat (auch nach „Noch nicht.“); sonst leer
static func karte(s: Zustand, wer: String) -> Dictionary:
	var p := pfad(wer)
	return text("447.4.karte", p) if p != "" and s != null and s.has(eingeladen(p)) else {}

const SPRACHEN: Array[String] = ["de", "en"]
const PFADE := {   # [423.pfad.liste]
	"waechter": {"de": "Wächter", "en": "Warden"}, "magier": {"de": "Magier", "en": "Mage"}, "heiler": {"de": "Heiler", "en": "Healer"},
	"waldlaeufer": {"de": "Fährtenleser", "en": "Tracker"}, "schatzjaeger": {"de": "Schatzjäger", "en": "Treasure Hunter"}}
## Wortlaute je Marke [deutsch, englisch], Zeichen für Zeichen aus docs/STORY-LEHRMEISTER-K1.md (Abschnitte „Wahl und Systemzeilen“,
## „Pfade (3.1)“, „Varianten (504)“); der erste ist die Zeile oben, die weiteren die Varianten. Thessa steht bereit, lädt aber
## nicht ein, solange sie nicht in werte.json „lehrmeister“ „einladend“ steht; Garricks Hinweis ruht nach den Daten bis Kapitel 2
const ZEILEN := {
	"447.4.wahl.pfad": [["Über den Pfad sprechen", "Talk about the path"]],
	"447.4.wahl.ja": [["Ja.", "Yes."]],
	"447.4.wahl.nein": [["Noch nicht.", "Not yet."]],
	"447.4.sys.anwaerter": [["Du bist Anwärter: {weg}.", "You are an Aspirant: {weg}."]],
	"447.4.sys.wechsel": [["Du gibst den Pfad {weg} auf. Wirklich wechseln?", "You're giving up the {weg} path. Switch?"]],
	"447.4.wechsel": [["Du gehst schon bei einem anderen in die Lehre. Ich nehme dich trotzdem, wenn du willst.", "You're already learning under someone else. I'll take you anyway, if you want."], ["Du lernst schon bei einem anderen. Mir soll's recht sein, wenn du zu mir willst.", "You're already learning under someone else. Fine by me, if you want to come to me."], ["Ein anderer hat dich schon. Und doch stehst du hier. Also?", "Someone else already has you. And yet here you stand. Well?"]],
	"447.4.karte": [["Lehrmeister: {wege}", "Mentor: {wege}"]],
	"447.4.jorin.anklang": [["Du stehst wie einer, der Schläge eingesteckt hat und nicht umgefallen ist. Das lernt man nicht in der Schänke. Hier am Schlagbaum lernst du nicht mehr. Komm zu mir, wenn du weiter draußen warst.", "You stand like someone who's taken blows and stayed standing. You don't learn that at the inn. There's nothing more for you to learn here at the barrier. Come to me once you've been further out."]],
	"447.4.jorin.ruf": [["Du stehst wie einer, der Schläge eingesteckt hat und nicht umgefallen ist. Das lernt man nicht in der Schänke.", "You stand like someone who's taken blows and stayed standing. You don't learn that at the inn."]],
	"447.4.jorin.frage": [["Ein Wächter weicht nicht. Er hält, damit die anderen leben. Willst du Wächter werden?", "A Warden doesn't give ground. A Warden holds, so the others live. Do you want to become a Warden?"]],
	"447.4.jorin.ja": [["Gut. Ab heute bist du mein Anwärter. Ich steh hier am Schlagbaum, Tag und Nacht.", "Good. From today you're my Aspirant. I'm here at the barrier, day and night."]],
	"447.4.jorin.hinweis": [["Lass sie zuschlagen und halt stand. Ein Schild, der nie getroffen wird, lehrt dich nichts.", "Let them strike and hold your ground. A shield that's never hit teaches you nothing."], ["Trag das schwere Eisen, auch wenn es drückt. Wer es gewohnt ist, steht länger.", "Wear the heavy iron, even when it chafes. Whoever's used to it stands longer."], ["Fang die Schläge mit dem Schild, nicht mit dem Kopf. Jeder Treffer darauf macht dich besser.", "Catch the blows on your shield, not your head. Every hit it takes makes you better."]],
	"447.4.jorin.grenze": [["Weiter geht es nicht, nicht in diesem Dorf. Wenn der Weg dich weiterführt, prüfe ich dich. Bis dahin: halt die Stellung.", "This is as far as it goes, not in this village. When the road takes you further, I'll test you. Until then: hold the line."], ["Mehr bringt dir hier keiner bei, ich auch nicht. Zieh weiter, dann prüf ich dich.", "No one here can teach you more, not even me. Move on, then I'll test you."], ["Du hältst, was ein Dorf von dir verlangen kann. Für die Prüfung musst du weiter hinaus.", "You hold what a village can ask of you. For the trial you have to go further out."]],
	"447.4.jorin.nein": [["Auch recht. Ich steh hier, falls du es dir anders überlegst.", "Fair enough. I'm here if you change your mind."], ["Gut. Der Schlagbaum steht, und ich auch.", "Good. The barrier stands, and so do I."], ["Deine Sache. Ich lauf nicht weg.", "Your call. I'm not going anywhere."]],
	"447.4.jorin.nachfrage": [["Neulich hast du gezögert. Ich frag noch einmal, dann lass ich's: Wächter?", "You hesitated the other day. I'll ask once more, then I'll let it be: Warden?"]],
	"447.4.jorin.wieder": [["Also doch? Ja oder nein, {name}.", "So you've come round? Yes or no, {name}."], ["Du willst über den Schild reden. Dann sag mir: Wächter, ja oder nein?", "You want to talk about the shield. Then tell me: Warden, yes or no?"], ["Ein Wächter entscheidet schnell. Also?", "A Warden decides quickly. Well?"]],
	"447.4.osric.heiler.ruf": [["Ich habe gesehen, wie du Wunden versorgst. Du hast ein Gespür dafür, {name}.", "I've seen how you tend wounds. You have a feel for it, {name}."]],
	"447.4.osric.heiler.frage": [["Willst du Heiler werden? Es ist ein stiller Weg. Dank bekommt man selten.", "Do you want to become a Healer? It's a quiet path. Thanks are rare."]],
	"447.4.osric.ja": [["Dann sei willkommen, Anwärter. Der Tempel steht dir offen, bei Tag und bei Nacht.", "Then be welcome, Aspirant. The temple is open to you, by day and by night."]],
	"447.4.osric.heiler.hinweis": [["Heile, wo es nötig ist, und schütze, bevor es nötig wird. Und lerne, eine Wunde auch ohne Gebet zu verbinden.", "Heal where it's needed, and shield before it's needed. And learn to bind a wound without a prayer."], ["Ein Verband zur rechten Zeit spart ein Gebet. Übe beides.", "A bandage at the right time saves a prayer. Practise both."], ["Leg den Schutz, bevor der Schlag fällt, nicht danach. Und versorg die Wunde, solange sie frisch ist.", "Lay the ward before the blow falls, not after. And tend the wound while it's fresh."]],
	"447.4.osric.grenze": [["Weiter kann ich dich hier noch nicht führen. Wenn die Zeit reif ist, prüfe ich dich. Das Licht hat Geduld; hab sie auch.", "I can't lead you further yet. When the time is right, I'll test you. The light is patient; be patient too."], ["Was ich dir hier geben kann, hast du. Den Rest prüft der Weg, und danach ich.", "What I can give you here, you have. The road will test the rest, and then I will."], ["Du bist so weit gekommen, wie dieses Dorf dich tragen kann. Für die Prüfung musst du hinaus.", "You've come as far as this village can carry you. For the trial you must go out."]],
	"447.4.osric.nein": [["Das Licht drängt niemanden. Komm wieder, wenn du bereit bist.", "The light rushes no one. Come back when you're ready."], ["Dann bete ich für dich, bis du so weit bist.", "Then I'll pray for you until you're ready."], ["Nicht jeder Weg beginnt am ersten Tag. Geh in Frieden.", "Not every path begins on the first day. Go in peace."]],
	"447.4.osric.nachfrage": [["Du warst neulich nicht bereit. Ein letztes Mal frage ich von mir aus: {weg}?", "You weren't ready the other day. One last time I'll ask of my own accord: {weg}?"]],
	"447.4.osric.wieder": [["Du kommst darauf zurück. Das freut mich. Sag mir, wie du dich entschieden hast.", "You come back to it. That gladdens me. Tell me what you've decided."], ["Hast du in dich gehört, {name}? Dann sprich.", "Have you listened within, {name}? Then speak."], ["Das Licht hat Geduld, aber die Frage bleibt dieselbe: {weg}?", "The light is patient, but the question stays the same: {weg}?"]],
	"447.4.morwen.anklang": [["Na sieh an. Du rufst, und es kommt. Ich weiß mehr davon, als ich im Dorf erzähle. Noch ist es zu früh. Aber üb weiter; eines Tages reden wir.", "Well, well. You call, and it comes. I know more of this than I tell in the village. It's too soon yet. But keep practicing; one day we'll talk."]],
	"447.4.morwen.magier.ruf": [["Na sieh an. Du rufst, und es kommt. Und nicht nur auf eine Weise.", "Well, well. You call, and it comes. And not in just one way."]],
	"447.4.morwen.magier.frage": [["Ich weiß mehr davon, als ich im Dorf erzähle. Willst du Magier werden?", "I know more of this than I tell in the village. Do you want to become a Mage?"]],
	"447.4.morwen.ja": [["Gut. Dann komm ans Feuer, Anwärter. Hier draußen hört uns keiner.", "Good. Then come to the fire, Aspirant. No one hears us out here."]],
	"447.4.morwen.magier.hinweis": [["Übe beide Künste, nicht nur die bequeme. Und zieh aus, was klirrt, wenn du aus der Luft schöpfen willst.", "Practise both arts, not just the easy one. And take off whatever clinks if you want to draw from the air."], ["Eine Kunst allein ist ein halbes Lied. Übe die andere auch, und lass das Eisen im Dorf.", "One art alone is half a song. Practise the other too, and leave the iron in the village."], ["Schöpf langsam, nicht gierig. Und trag Stoff, kein Kettenhemd.", "Draw slowly, not greedily. And wear cloth, not mail."]],
	"447.4.morwen.grenze": [["Noch nicht. Erst musst du draußen etwas gesehen haben; dann prüfe ich dich.", "Not yet. First you have to see something out there; then I'll test you."], ["Was der Wald dich lehren kann, weißt du. Bring mir etwas von draußen mit; dann prüfe ich dich.", "What the forest can teach you, you know. Bring me something from out there; then I'll test you."], ["Hier kommst du nicht weiter, nicht bei mir. Erst die Welt, dann die Prüfung.", "You won't get further here, not with me. First the world, then the trial."]],
	"447.4.morwen.nein": [["Wie du willst. Der Wald wartet. Ich auch.", "As you wish. The forest waits. So do I."], ["Wie du willst. Der Kessel kocht auch ohne dich.", "Your call. The cauldron boils without you too."], ["Wie du meinst. Ich bin geduldiger als die Kräuter.", "As you like. I'm more patient than the herbs."]],
	"447.4.morwen.nachfrage": [["Du hast neulich gezögert. Einmal frag ich noch: {weg}?", "You hesitated the other day. I'll ask once more: {weg}?"]],
	"447.4.morwen.wieder": [["Also doch. Ich hab's gerochen. Sag, welchen Weg.", "So, after all. I could smell it. Tell me which way."], ["Die Kräuter warten nicht, und ich nicht ewig. {weg}?", "The herbs don't wait, and I won't wait forever. {weg}?"], ["Du bist zurück, weil es dich nicht loslässt. Also?", "You're back because it won't let you go. Well?"]],
	"447.4.garrick.anklang": [["Du triffst, bevor sie dich sehen. Das kann kaum einer. Bleib beim Bogen. Wenn du mehr gesehen hast als diesen Wald, zeig ich dir den Rest.", "You hit them before they see you. Hardly anyone can. Stick with the bow. Once you've seen more than these woods, I'll show you the rest."]],
	"447.4.garrick.waldlaeufer.ruf": [["Ich hab dich im Wald gesehen. Du weißt, was du tust.", "I've watched you in the woods. You know what you're doing."]],
	"447.4.garrick.waldlaeufer.frage": [["Willst du Fährtenleser werden? Sag es, wenn es dir ernst ist.", "Do you want to be a Tracker? Say so if you're serious."]],
	"447.4.garrick.ja": [["Gut. Am Feuer ist Platz.", "Good. There's room by the fire."]],
	"447.4.garrick.waldlaeufer.hinweis": [["Nicht jedes Tier muss sterben. Sprich mit ihm, bevor du den Bogen spannst. Und was du erlegst, zerleg sauber.", "Not every beast has to die. Talk to it before you draw the bow. And whatever you kill, butcher it cleanly."], ["Lauf leise und lies die Spuren. Ein Wolf, den du beruhigst, beißt dich nicht.", "Walk quietly and read the tracks. A wolf you calm won't bite you."], ["Üb den Bogen jeden Tag. Und wenn ein Tier dich anknurrt: erst reden, dann schießen.", "Practise the bow every day. And when a beast snarls at you: talk first, shoot after."]],
	"447.4.garrick.grenze": [["Mehr geht hier nicht. Wenn du weiter draußen warst als dieser Wald, prüf ich dich.", "This is as far as it goes here. Once you've been further out than these woods, I'll test you."], ["Der Wald hat dir gezeigt, was er kann. Den Rest findest du draußen; dann prüf ich dich.", "The woods have shown you what they can. You'll find the rest out there; then I'll test you."], ["Mehr kann ich dir hier nicht beibringen. Komm wieder, wenn du fremdes Land gesehen hast; dann prüf ich dich.", "I can't teach you more here. Come back once you've seen strange country; then I'll test you."]],
	"447.4.garrick.nein": [["Auch gut. Das Feuer brennt trotzdem.", "That's fine too. The fire burns all the same."], ["Wie du meinst. Du weißt, wo mein Feuer ist.", "As you like. You know where my fire is."], ["Dann eben ein andermal.", "Another time, then."]],
	"447.4.garrick.nachfrage": [["Ich hab dich neulich was gefragt. {weg}? Ich frag kein drittes Mal.", "I asked you something the other day. {weg}? I won't ask a third time."]],
	"447.4.garrick.wieder": [["Also doch? Dann sag, was du willst.", "So, after all? Then say what you want."], ["Hast du drüber nachgedacht? Gut. {weg}?", "Thought it over? Good. {weg}?"], ["Setz dich. Und dann raus damit.", "Sit down. Then out with it."]],
	"447.4.thessa.ruf": [["Flinke Finger und wache Augen, {name}. Das gefällt mir.", "Nimble fingers and sharp eyes, {name}. I like that."]],
	"447.4.thessa.frage": [["Ich frage nicht, woher. Ich frage, ob du mehr willst. Willst du Schatzjäger werden?", "I don't ask where from. I ask if you want more. Do you want to become a Treasure Hunter?"]],
	"447.4.thessa.ja": [["Abgemacht. Du bist mein Anwärter, und kein Wort davon am Brunnen. Liska hört alles.", "Deal. You're my Aspirant, and not a word of it at the well. Liska hears everything."]],
	"447.4.thessa.hinweis": [["Schau dich um, bevor du eine Truhe anfasst. Fallen beißen nur die Eiligen. Und nimm gute Dietriche; billige brechen.", "Look around before you touch a chest. Traps only bite the hasty. And use good lockpicks; cheap ones break."], ["Erst schauen, dann tasten, dann öffnen. In dieser Reihenfolge, immer.", "First look, then feel, then open. In that order, always."], ["Ein Draht über der Schwelle, ein Stift im Schloss: übe an beiden. Und zähl dein Gold erst, wenn du draußen bist.", "A wire across the threshold, a pin in the lock: practise on both. And count your gold only once you're outside."]],
	"447.4.thessa.nein": [["Schade. Mein Laden steht dir trotzdem offen. Meistens.", "Pity. My shop is still open to you. Mostly."], ["Wie du willst. Wer flinke Finger hat, den vergesse ich nicht.", "As you like. I never forget anyone with nimble fingers."], ["Schon gut. Liska erfährt nichts davon, von mir jedenfalls nicht.", "All right. Liska won't hear of it, not from me anyway."]],
	"447.4.thessa.nachfrage": [["Mein Angebot von neulich gilt noch. Einmal frag ich noch: Schatzjäger?", "My offer from the other day still stands. I'll ask once more: Treasure Hunter?"]],
	"447.4.thessa.wieder": [["Na? Hast du es dir überlegt?", "Well? Thought it over?"], ["Du willst also reden. Leise, bitte. Schatzjäger, ja oder nein?", "So you want to talk. Quietly, please. Treasure Hunter, yes or no?"], ["Ich wusste, dass du wiederkommst. Also?", "I knew you'd come back. Well?"]],
}
## Bewährungsproben außerhalb des Kampfs (Abschnitt dazu in docs/STORY-LEHRMEISTER-K1.md, Zeichen für Zeichen): Angebot und die
## Zeile nach „Ja.“; Titel, Text fürs Aufgabenbuch und die Sätze beim Abliefern stehen in texte.json „auftraege“
const PROBEN := {
	"k1r.bw.morwen.angebot": [["Du bringst mehr Kraut aus dem Wald als die meisten, und weniger davon zertreten. Willst du zeigen, dass das kein Zufall ist? Bring mir 10 Heilkräuter, selbst gepflückt.", "You bring more herbs out of the woods than most, and fewer of them trampled. Want to show that's no accident? Bring me 10 healing herbs, picked by your own hand."]],
	"k1r.bw.morwen.ja": [["Gut. Die hellgrünen, du kennst sie. Lass die Wurzeln im Boden.", "Good. The light green ones, you know them. Leave the roots in the ground."]],
	"k1r.bw.osric.angebot": [["Du verbindest deine Wunden selbst, {name}. Ich sehe es an den Knoten. Willst du dich darin beweisen? Lege 5 Verbände an, wenn du verwundet bist, und komm dann zu mir.", "You bind your own wounds, {name}. I can tell by the knots. Do you want to prove yourself in it? Dress your wounds with 5 bandages, then come to me."]],
	"k1r.bw.osric.ja": [["Gut. Nimm dir Zeit dabei. Eine Wunde verzeiht keine Eile.", "Good. Take your time with it. A wound forgives no haste."]],
	"k1r.bw.thessa.angebot": [["Du handelst nicht schlecht, {name}. Aber von nicht schlecht wird hier keiner satt. Willst du zeigen, was du kannst? Verkauf 10 Stücke Beute, egal bei wem, und komm wieder.", "You're not bad at trading, {name}. But “not bad” never filled a belly here. Want to show what you can do? Sell 10 pieces of loot, to whoever you like, and come back."]],
	"k1r.bw.thessa.ja": [["Abgemacht. Und lass dich nicht übers Ohr hauen. Das fällt auf mich zurück.", "Deal. And don't let them fleece you. That reflects on me."]],
}

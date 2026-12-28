class_name Auftraege
extends RefCounted
# 399.1 Anschlagbrett vor der Schenke wie alt (Jobs.kt, 29): jeder Aushang frei zu nehmen oder zu lassen (33); angenommen steht er
# in der Chronik mit dem Stand, aufgeben legt ihn zurueck ans Brett; abgegeben wird beim Auftraggeber. Alles in Flaggen wie alt:
# „job_<id>“ angenommen, „job_<id>_done“ erledigt, „job_<id>_seen“ am Brett gelesen. Aushaenge mit „nach“ haengen erst, wenn die
# Flagge gesetzt ist (Wellen, 29g). Texte wortgleich aus core (TextExport „auftraege“).
# 542: Gwennas Ring in der Truhe der Hoehle (Jobs.ringIn) und der Fetzen am Steinkreis (Jobs.findAt) wie alt.

const HELD := {"de": "{name}", "en": "{name}"}   # Jobs.HERO
const RING := "gwenna_ring"                      # Jobs.RING, liegt in der Truhe RING_CHEST
const RING_CHEST := "cave_3"
const RAG := "grey_rag"                          # Jobs.RAG, am Steinkreis der Karte RAG_MAP
const RAG_MAP := "forest"
const MENHIR := "I"                              # Tile.MENHIR
const RING_FUND := {"de": "Unter Lumpen und Knochen am Boden der Truhe: ein schmaler Ring aus angelaufenem Silber.", "en": "Under rags and bones at the bottom of the chest: a slim ring of tarnished silver."}
const RAG_FUND := {"de": "Zwischen den Steinen: kalte Asche, Stiefelspuren, die nach Norden führen. Am Fuß eines Steins hängt ein Fetzen grauen Tuchs, ein offenes Auge ist hineingestickt.",
	"en": "Between the stones: cold ashes, boot prints leading north. At the foot of a stone hangs a scrap of gray cloth, an open eye stitched into it."}

static func alle() -> Array: return Sprache.texte.get("auftraege", [])

static func von(id: String) -> Dictionary:
	for j in alle():
		if String(j["id"]) == id: return j
	return {}

static func angenommen(z: Zustand, j: Dictionary) -> bool: return z.has("job_" + String(j["id"])) and not erledigt(z, j)
static func erledigt(z: Zustand, j: Dictionary) -> bool: return z.has("job_%s_done" % j["id"])
static func haengt(z: Zustand, j: Dictionary) -> bool: return not j.has("nach") or z.has(String(j["nach"]))

# Bewaehrungsproben ausserhalb des Kampfs (Chef 27.12., Daumen 454514263, 454514266; docs/STORY-LEHRMEISTER-K1.md): Eintraege mit
# dem Kennzeichen „probe“ bietet die Person im Gespraech an (Lehrmeister.bewaehrung), sie haengen nie am Brett. Fertigkeit, Menge
# und was zaehlt stehen in werte.json „lehrmeister“ „bewaehrung“; ohne „ding“ zaehlt ein Zaehler im Spielstand (Zustand.BW_ZAEHLER)
static func ist_probe(j: Dictionary) -> bool: return bool(j.get("probe", false))
static func probe_daten(j: Dictionary) -> Dictionary:
	var d: Variant = (Lehrmeister.w().get("bewaehrung", {}) as Dictionary).get(String(j.get("id", "")), {})
	return d if d is Dictionary else {}
## die Probe, die [wer] gibt, oder leer
static func probe_von(wer: String) -> Dictionary:
	for j: Dictionary in alle():
		if ist_probe(j) and String(j["geber"]) == wer: return j
	return {}
## wie viel der Auftrag [j] verlangt: bei den Proben aus werte.json
static func anzahl(j: Dictionary) -> int: return int(probe_daten(j).get("anzahl", 0)) if ist_probe(j) else int(j["anzahl"])

## [n] Mal ist geschehen, was die Proben der Art [art] zaehlen (verband, verkauf): der Zaehler jeder angenommenen steigt, er sinkt nie
static func zaehle(z: Zustand, art: String, n: int) -> void:
	if n < 1: return
	for j: Dictionary in alle():
		if ist_probe(j) and String(probe_daten(j).get("zaehlt", "")) == art and angenommen(z, j):
			z.merke(Zustand.BW_ZAEHLER, String(j["id"]), z.gemerkt(Zustand.BW_ZAEHLER, String(j["id"])) + n)

## wird gemerkt, was der Held kauft? Sobald die Fertigkeit einer Probe der Art [art] an der Decke auf die Probe wartet (auch vor
## der Annahme), bis sie bestanden ist: Gekauftes zaehlt beim Verkaufen nicht
static func merkt(z: Zustand, art: String) -> bool:
	var fs := z.fertigkeiten_stand()
	if fs.is_empty(): return false
	return alle().any(func(j: Dictionary) -> bool:
		return ist_probe(j) and String(probe_daten(j).get("zaehlt", "")) == art and not erledigt(z, j) and BrsFertigkeit.probe_offen(fs, String(probe_daten(j).get("fertigkeit", ""))))

## [k1r.probe.bestanden] (docs/STORY-K1-RELEASE.md Abschnitt 3), {weg} ist hier der Name der Fertigkeit, wie er im Spiel heisst
const PROBE_BESTANDEN := {"de": "Bewährungsprobe bestanden: {weg}.", "en": "Proving passed: {weg}."}

## Befehl „probe_bestanden“ (abgabe; spiel.gd): die Decke der Fertigkeit steigt, es gibt Erfahrung, der Puffer wird umgesetzt
## (Zustand.probe_bestanden); zurueck kommt eine Notiz: Ruf-Meldung, Systemzeile, dazu ein Aufstieg der Fertigkeit („Handeln ↑ 25“)
static func probe_bestanden(z: Zustand, c: Dictionary) -> String:
	var f := String(c["fert"])
	z.probe_bestanden(f)
	var zeilen: Array = []
	if bool(c.get("ruf", false)): zeilen.append(Sprache.t(Geschichte.ruf_auf(String(c["wer"]))))   # 3.3 [447.4.ruf.auf]
	zeilen.append(String(Sprache.t(PROBE_BESTANDEN)).replace("{weg}", ErschaffungBrs.fert_name(f)))
	var auf := z.fert_notiz()
	if auf != "": zeilen.append(auf)
	return "\n".join(zeilen)

static func am_brett(z: Zustand) -> Array: return alle().filter(func(j): return not ist_probe(j) and haengt(z, j) and not erledigt(z, j))
static func frisch(z: Zustand) -> bool: return am_brett(z).any(func(j): return not z.has("job_%s_seen" % j["id"]))
static func lies(z: Zustand) -> void:
	for j in am_brett(z): z.setze("job_%s_seen" % j["id"])
static func getragen(z: Zustand) -> Array: return alle().filter(func(j): return angenommen(z, j))
static func stand(z: Zustand, j: Dictionary) -> int:
	return mini(z.anzahl(String(j["ding"])) if j.has("ding") else z.gemerkt(Zustand.BW_ZAEHLER, String(j["id"])), anzahl(j))

static func nimm(z: Zustand, j: Dictionary) -> void:
	if not erledigt(z, j): z.setze("job_" + String(j["id"]))

# Jobs.ringIn: liegt Gwennas Ring in [kiste]? Ihr Auftrag angenommen, der Ring weder in der Tasche noch abgegeben (auch in einer
# Truhe, die schon leer war)
static func ring_in(z: Zustand, kiste: String) -> bool:
	return kiste == RING_CHEST and angenommen(z, von("ring")) and z.anzahl(RING) == 0

# Jobs.findAt: was der Held am Stein [zeichen] auf [karte] findet, solange Jorins Auftrag angenommen ist; [] = nichts
static func fund_bei(z: Zustand, karte: String, zeichen: String) -> Array:
	if karte != RAG_MAP or zeichen != MENHIR or not angenommen(z, von("stones")) or z.anzahl(RAG) > 0: return []
	return [{"art": "sagen", "text": RAG_FUND}, {"art": "geben", "ding": RAG, "anzahl": 1}]

# Jobs.handIn: was der Auftraggeber sagt, wenn der Held bringt, was ein angenommener Aushang will; [] = wie immer reden
static func abgabe(z: Zustand, wer: String) -> Array:
	for j in alle():
		if String(j["geber"]) == wer and angenommen(z, j) and stand(z, j) >= anzahl(j):
			var c := [{"art": "sagen", "wer": HELD, "text": j["bringen"]}, {"art": "sagen", "wer": j["geber_name"], "text": j["dank"]}]
			if j.has("ding"): c.append({"art": "nehmen", "ding": String(j["ding"]), "anzahl": anzahl(j)})
			c.append({"art": "flagge", "flagge": "job_%s_done" % j["id"]})
			if ist_probe(j):   # eine Notiz fuer Ruf und Probe (zwei „kurz“ nacheinander ersetzten einander)
				c.append({"art": "probe_bestanden", "wer": wer, "fert": String(probe_daten(j).get("fertigkeit", "")), "ruf": Ansehen.steigt(z, wer)})
			elif Ansehen.steigt(z, wer): c.append({"art": "kurz", "text": Geschichte.ruf_auf(wer)})   # 3.3 [447.4.ruf.auf]
			if int(j["gold"]) > 0: c.append({"art": "gold", "anzahl": int(j["gold"])})
			for g in j["gaben"]: c.append({"art": "geben", "ding": String(g["ding"]), "anzahl": int(g["anzahl"])})
			return c
	return []

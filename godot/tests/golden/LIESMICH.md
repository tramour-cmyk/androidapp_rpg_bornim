# Alte Spielstände für die Tests

Echte Spielstände aus älteren Ständen des Spiels. Nicht von Hand ändern: sie sind der Beleg, dass ein Update alte Stände richtig behandelt.

| Datei | Version | Geschrieben mit | Geprüft von | Soll |
|---|---|---|---|---|
| `spielstand_v1.json` | 1 (SRD-Zeit) | Build 275, `main` 11.11. | `tests/spielstand_test.gd` (870.8) | lädt nicht mehr, Liste zeigt Hinweis und Löschen |
| `spielstand_v2_1111.json` | 2 | Code von Commit `33f22e9539` (11.11., 17:26), am 24.12. am Rechner | `tests/spielstand_update.gd` | lädt, nichts geht verloren |

## So entstand `spielstand_v2_1111.json`

Commit `33f22e9539` ist der erste Stand, der ohne den früheren Kotlin-Bau läuft, und liegt vor 875 (Kräuterkunde heißt
Kräutersammeln), 870.6 (Güte statt „plus“), 505 (erkundet) und 3.5 (haltbar). In einem eigenen Arbeitsordner auf diesem Commit:
`tools/sim444/werte.json` und `tools/gegenstaende/gegenstaende.json` nach `godot/daten/` kopiert (wie `godot.yml` dort), Godot 4.7.2
`--headless --import`, dann dieses Skript mit `-s`. Gespeichert hat `Spielstand.speichere` des alten Codes; die Datei ist seine Ausgabe, unverändert.

```gdscript
extends SceneTree
func _initialize() -> void:
	var z := Zustand.new()
	z.name = "Brann"
	z.brs = BrsHeld.neu("Zwerg", "Kräutersammler").als_daten()
	var hw := BrsHeld.aus_daten(z.brs)
	hw.name = z.name
	hw.ausstatten(z.neue_uid)
	var wi: Dictionary = BrsHeld.lade().get("wirtschaft", {})
	z.gold = int(wi.get("startgold", 20))
	z.dazu("potion", int(wi.get("start_heiltraenke", 2)))
	hw.voll()
	for f in [Geschichte.INTRO_DONE, Geschichte.QUEST_STARTED, Geschichte.HUNTER_MET, "met_jorin"]: z.setze(f)
	z.dazu("herbs", 4); z.dazu("remedy", 1)
	for i in 6: z.uebe("Kräuterkunde")
	z.gold += 86; z.siege = 3; z.schritte = 1240; z.tag = 2; z.minuten = 615; z.gespielt_ms = 2710000
	z.met = 1; z.satt = true; z.lange_rast_tag = 1
	z.gepflueckt["forest:5:7"] = 2
	z.laden_verkauft["shop:7"] = true
	z.ausruestung_dazu(Beute.wuerfle(0, "dagger", 2, "UNCOMMON", KotlinZufall.new(7)))
	hw.leben -= 4
	Spielstand.platz = 1
	Spielstand.speichere(z, hw, {"karte": "village", "x": 12, "y": 9, "blick": "DOWN"})
	quit()
```

Grenze: Der Stand ist mit altem Code am Rechner erzeugt, nicht auf einem Handy erspielt. Einen erspielten Stand eines alten
Testbuilds kann man später daneben legen und in `spielstand_update.gd` als zweite Datei prüfen.

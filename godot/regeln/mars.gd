# 348.7 (Umzug Godot): MARS, the new fight, ported line for line from core Skirmish.kt (main, Build 88).
# Same rules, same order of dice, same lines: godot/tests/mars_golden.gd replays fights recorded in the Kotlin core
# and compares every message. What a figure brings comes as a sheet (the hero's derived numbers, a monster's id);
# working those numbers out of race, class and gear is the hero's part of the port, not the fight's.
# Comments name the Vorgänge as in Skirmish.kt; the reasons stand there.
extends RefCounted

const Wuerfel = preload("res://regeln/wuerfel.gd")
const X = preload("res://regeln/mars_texte.gd")
const Zustaende = preload("res://regeln/zustaende.gd")
const BrsKampf = preload("res://regeln/brs_kampf.gd")
const Kerbe = preload("res://regeln/kerbe.gd")
const Arena = preload("res://regeln/arena.gd")
## 555 Testmenue „Kampfhilfen“ wie alt (Battle.heroCritsAlways, foesFailSaves), dazu „unsterblich“: der Held faellt nie unter 1 TP;
## von Hand an, sonst immer aus (die Gegenproben laufen ohne sie)
static var held_immer_krit := false
static var gegner_ohne_rettung := false
static var held_unsterblich := false
## 1020.2 C (Chef 12.11., 08:09; Vorlage 1020 C, nur Reiter Test): der nächste passende Gegnerzug wird erzwungen, dann gilt wieder
## der Zufall: „pounce“ Anspringen (Wölfe), „heavy“ Schwerer Hieb (Grak), „reihe“ ein Gegner der hinteren Reihe tauscht nach vorn,
## „flucht“ alle Gegner fliehen; [test_ausweichen]: der nächste Angriff auf den Helden geht fehl, er weicht aus (mit Schild: Abwehr)
static var test_gegnerzug := ""
static var test_kerbe := false     # 2188.4 (C): Lage „kerben“ im Reiter Test schaltet die Kerben für den Probekampf ein (spiel.gd)
static var test_ausweichen := false
static var test_erzwungen: Array = []     # was davon wirklich kam (tests/probekampf_1020.gd)
## The lines by name, for the ones picked in several wordings.
## 399.2b (Homer [399.2b.knurrt]): die Zeile im Zug, wenn ein Jungwolf nur knurrt; gibt es im alten MARS nicht, darum nicht in mars_texte.gd
## Battle.kt Msg.fed (399.2, satt)
const MSG399_FED := ["{0} ist gut gestärkt: trifft leichter und schlägt härter.", "{0} is well fed: lands blows more easily and hits harder."]     # [870.14.satt]
## K1-158 (Chef 02.01., 👍 454514520; docs/STORY-BRS-KAMPF.md „Wer anfängt“): erster Satz im Bericht, [Eröffnung, zu der er gehört, Satz]
const EROEFFNUNG := {
	"ANGESCHLICHEN": ["HERO_FIRST", ["Du hast dich angeschlichen. Deine Gegner verlieren ihren ersten Zug.", "You sneaked up on them. Your foes lose their first turn."]],     # [k1158.angeschlichen]
	"VON_HINTEN": ["HERO_FIRST", ["Du kommst von hinten. Deine Gegner verlieren ihren ersten Zug.", "You come from behind. Your foes lose their first turn."]],     # [k1158.von_hinten]
	"LAUERER": ["HERO_FIRST", ["Du hast das Versteck entdeckt. Deine Gegner verlieren ihren ersten Zug.", "You found the hiding place. Your foes lose their first turn."]],     # [k1158.lauerer]
	"BEMERKT": ["NORMAL", ["Du wurdest beim Schleichen bemerkt. Kein Vorteil.", "You were noticed while sneaking. No advantage."]],     # [k1158.bemerkt]
	"HINTERHALT": ["AMBUSHED", ["Du bist in einen Hinterhalt geraten. Deine Gegner schlagen zuerst.", "You have walked into an ambush. Your foes strike first."]],     # [k1158.hinterhalt]
}
## 870.5 (870a 8 A): Schadensarten und die Zeilen beim ersten Treffer (Homer STORY-BRS-HELD.md [870.14.schwach], [870.14.stark],
## [870.14.immun]; Namen [870.14.namen], englisch im Satz klein)
const SCHADENSART := {"schnitt": ["Schnitt", "slash"], "stich": ["Stich", "pierce"], "wucht": ["Wucht", "crush"], "feuer": ["Feuer", "fire"],
	"gift": ["Gift", "poison"], "saeure": ["Säure", "acid"], "licht": ["Licht", "sunfire"]}
const MSG870_SCHWACH := ["{0} ist verwundbar gegen {1}!", "{0} is vulnerable to {1}!"]
const MSG870_STARK := ["{1} richtet bei {0} wenig aus.", "{1} does little against {0}."]
const MSG870_IMMUN := ["{1} prallt an {0} ab.", "{1} has no effect on {0}."]
## 870.5 (870a 8 A): Gegenwirkungen beim ersten Mal (Homer STORY-BRS-HELD.md [870.14.gegen.*])
## 915 (Homer, STORY-BRS-KAMPF.md „Wolf vor dem Feuer“, 705a B): [915.wolf.flucht] jedes Mal, Einzahl, wenn nur einer flieht; gleich
## danach [915.wolf.erstmals] einmal je Spielstand (Flagge GESEHEN_GEGEN_WOLF in gesehen, wie die Eingebungen 840)
const MSG915_FLUCHT := [["Die Wölfe weichen vor dem Feuer zurück, dann sind sie zwischen den Bäumen fort.",
	"The wolves shy from the fire, then they are gone among the trees."],
	["Der Wolf weicht vor dem Feuer zurück, dann ist er zwischen den Bäumen fort.", "The wolf shies from the fire, then it is gone among the trees."]]
const MSG915_ERSTMALS := ["Feuer verjagt Wölfe, sobald ihr Leitwolf halb tot ist, und mit ihnen gehen Beute und Erfahrung.",
	"Fire drives wolves off once their leader is half dead, and with them go loot and experience."]
const GESEHEN_GEGEN_WOLF := "gegen_wolf"
const MSG870_GEGEN_SCHWEIN := ["Das Feuer macht {0} rasend.", "The fire drives {0} into a frenzy."]
const MSG870_GEGEN_SPINNE := ["Die Seide der Spinne verbrennt zu Asche.", "The spider's silk burns to ash."]     # [870.14.gegen.spinne]
const MSG870_GEGEN_FLUEGER := ["{0} wittert dein Blut und saugt gieriger.", "{0} smells your blood and feeds more greedily."]
const MSG870_GEGEN_ZOMBIE := ["{0} zerfällt. Diesmal steht er nicht wieder auf.", "{0} crumbles. This time it does not rise again."]
const MSG870_GEGEN_SCHLEIM := ["Der Schleim teilt sich.", "The slime splits in two."]
## [870.14.kraft.schoepfen]
const MSG870_KRAFT := ["{0} schöpft Kraft: +{1} Leben.", "{0} draws strength: +{1} Life."]
## 840 (830 A, Chef 10.11., 11:00; 210 B): Eingebung des Helden beim ersten Auftreten einer Ansage, einmal je Spielstand (gesehen),
## im Kampfbericht direkt nach der Ansage; Wolfssprung [830.sprung]. 986 (Homer, STORY-BRS-KAMPF.md „Eingebungen der Ansagen (986)“):
## heavy, call, shadow im Wortlaut [210T.*.eingebung] (STORY-SPIEL.md), die übrigen [986.*]; bite und claw ohne Eingebung.
## Knurren hat keine Ansage (_say_announce): seine Eingebung steht nach der ersten Zeile MSG399_GROWLS (_foe_turn)
const EINGEBUNG := {"pounce": ["Er will springen. Stehe ich nicht mehr dort, wohin er springt, schnappt er ins Leere. Wechsel, das kostet nur meinen freien Schritt.",
	"It means to leap. If I no longer stand where it leaps, it snaps at nothing. Switch; it costs only my free step."],
	"heavy": ["Er holt zu weit aus. Treffe ich ihn jetzt hart, kommt er aus dem Tritt.",     # [210T.heavy.eingebung]
		"He winds up too far. If I hit him hard now, he loses his footing."],
	"call": ["Er ruft Hilfe. Die halte ich nicht auf, aber ihn kann ich treffen, solange er brüllt.",     # [210T.call.eingebung]
		"He calls for help. That I cannot stop, but I can hit him while he roars."],
	"shadow": ["Er sucht das Dunkel. Ein Kratzer jetzt, und er bleibt sichtbar.",     # [210T.shadow.eingebung]
		"He seeks the dark. A scratch now, and he stays in sight."],
	"stab": ["Nur ein Stich. Meist lohnt mein eigener Schlag mehr als die Wehr.",     # [986.stab]
		"Just a stab. My own blow is usually worth more than Guard."],
	"slash": ["Nur ein Hieb. Meist lohnt mein eigener Schlag mehr als die Wehr.",     # [986.hieb]
		"Just a slash. My own blow is usually worth more than Guard."],
	"flank": ["Er will hintenrum. Ein Kratzer hält ihn auf, ein Wechsel der Reihe auch.",     # [986.flank]
		"He means to go around. A scratch stops him, and so does switching rows."],
	"circle": ["Der da ruft das Rudel zusammen. Den treffen, egal wie leicht.",     # [986.circle]
		"That one calls the pack together. Hit it, however lightly."],
	"growl": ["Der hier hält sich zurück. Erst den Leitwolf treffen.",     # [986.growl]
		"This one holds back. Hit the pack leader first."],
	"web": ["Das Netz fliegt langsam. Nur wer den Moment genau trifft, bleibt frei. Sonst zieht es zu ihr heran und kostet eine Kerbe.",     # [986.web] (27.12.)
		"The web flies slowly. Only perfect timing keeps you free. Otherwise it drags you to her and costs a notch."],
	"gather": ["Er holt Luft. Jetzt nachsetzen, sonst kommt er wieder zu Kräften.",     # [986.gather]
		"He is catching his breath. Press now, or he regains his strength."],
	"breakthrough": ["Er will durch die Reihe. Tritt der Bedrohte vorher selbst nach vorn, bleibt Grak nur ein einfacher Schlag.",     # [986.breakthrough]
		"He means to break the line. If the threatened one steps forward first, Grak is left with a plain blow."],
	"paw": ["Er holt mit der Pranke aus. Treffe ich den Ring, fange ich den Hieb ab.",     # [1069.prankenhieb] (1603)
		"He draws back his paw. If I meet the ring, I catch the blow."],
	"venom": ["Gegen den Giftbiss hilft kein Ring. Treffe ich sie vorher hart, versiegt das Gift.",     # [986.venom]
		"No ring helps against the venom bite. If I hit her hard first, the venom dries up."],
	"aim": ["Er legt an. Steht der Anvisierte ganz hinter Deckung, kommt der Pfeil nicht durch. Sonst helfen Wehr oder der Ring.",     # [jena.aim] (ersetzt [986.aim], Chef 16.12., 10:45 „130 ja“)
		"He takes aim. If the one in his sights stands fully behind cover, the arrow cannot get through. Otherwise Guard or the ring will help."],
	"offen": ["Ich wollte ihm zuvorkommen und stand gegen seinen großen Schlag offen. Gegen große Schläge bin ich in Wehr besser dran.",     # [1367.offen], Kerbensystem (1366)
		"I meant to strike first and was left open to his big blow. Against big blows, I am better off on Guard."]}
## [219T.erster] (STORY-SPIEL.md „Der Ring erklärt“), Flagge GESEHEN_RING; [219T.jetzt] über dem ersten Ring (kampf_ui, GESEHEN_RING_JETZT)
const MSG219_ERSTER := ["Das Zeichen ◯ heißt: dieser Schlag kommt mit Ring; um deine Figur zieht sich ein großer Ring auf einen kleinen zusammen; tippe, wenn er genau auf ihm liegt: knapp daneben nimmst du halben Schaden, genau getroffen gar keinen.",
	"The sign ◯ means: this blow comes with a ring; a large ring closes around your figure onto a small one; tap when it lies exactly on it: just off, you take half damage, exactly, none at all."]
const GESEHEN_RING := "ring_erster"
const GESEHEN_RING_JETZT := "ring_jetzt"
const GESEHEN_EINGEBUNG := "eingebung_"     # + Ansage, Flagge im Spielstand (Zustand.flaggen über Kampfort.flaggen, 836)
## 836, 840: Flaggen des Spielstands (dasselbe Dictionary wie Zustand.flaggen; Proben leer, je Kampf neu)
var gesehen := {}
const MSG399_GROWLS := [["{0} knurrt, wagt aber keinen Biss.", "{0} snarls but dares no bite."],
	["{0} duckt sich und fletscht die Zähne, kommt aber nicht heran.", "{0} crouches and bares its teeth, but does not come in."],
	["{0} knurrt und hält Abstand.", "{0} growls and keeps its distance."]]
var TX: Dictionary = load("res://regeln/mars_texte.gd").get_script_constant_map().merged({"MSG399_GROWLS": MSG399_GROWLS, "MSG547_AUF": MSG547_AUF, "MSG547_STOSS": MSG547_STOSS,
	"MSG702_AUF": MSG702_AUF, "MSG702_RISES": MSG702_RISES})
## 547 (Chef 04.11., 00:01; 05.11., 19:2x: „Held geht zu Boden (Text) -> keine entsprechende Animation“): solange der Sturz 438a
## eingefroren ist und das Bild nur zusammenzuckt, Homers Zwischenfassungen [547.auf] und [547.wolf.sprung.stoss] (STORY-SPIEL.md)
## statt „steht wieder auf“ und „geht zu Boden“; danach sturz_zwischentext = false (die alten Zeilen, wie mars_golden)
const MSG547_AUF := [["{0} fängt sich wieder: Zug verloren.", "{0} recovers: turn lost."],
	["{0} atmet durch und steht wieder fest: Zug verloren.", "{0} draws a breath and stands firm again: turn lost."],
	["{0} schüttelt den Stoß ab: Zug verloren.", "{0} shakes off the impact: turn lost."]]
const MSG547_STOSS := [["{0} springt {1} an. {1} wird zurückgestoßen.", "{0} leaps at {1}. {1} is shoved back."],
	["{0} prallt gegen {1}. {1} kommt aus dem Gleichgewicht.", "{0} slams into {1}. {1} is knocked off balance."],
	["{0} wirft sich auf {1}. {1} hält dem Gewicht kaum stand.", "{0} throws itself at {1}. {1} barely withstands the weight."]]
var sturz_zwischentext := true
## 702 C: Aufstehen ohne Zugverlust, Homers Zeilen [702.auf] und [702.auf.sturz] (STORY-SPIEL.md, 712)
const MSG702_AUF := [["{0} fängt sich wieder.", "{0} recovers."],
	["{0} atmet durch und steht wieder fest.", "{0} draws a breath and stands firm again."],
	["{0} schüttelt den Stoß ab, ohne einen Schritt zu weichen.", "{0} shakes off the impact without giving ground."]]
const MSG702_RISES := [["{0} stützt sich ab und kommt wieder hoch.", "{0} pushes up and gets back to their feet."],
	["{0} atmet durch und steht wieder auf.", "{0} draws a breath and gets up again."],
	["{0} rappelt sich auf, an Ort und Stelle.", "{0} scrambles up where they fell."]]

const FRONT := 0
const BACK := 1
const SPOTS := [Vector2i(FRONT, 0), Vector2i(FRONT, 1), Vector2i(BACK, 0), Vector2i(BACK, 1)]

const GRAK := "hobgoblin_captain"
const CALLED := "goblin"
const SCOUT := "goblin_archer"
const WOLF := "wolf"
const DIRE_WOLF := "dire_wolf"     # 533: Grimmzahn, Art eigen, Regeln des Rudels wie der Wolf
const SPIDER := "giant_spider"
## 535 (Abgleich 512, Sokrates): Arten mit eigenen Regeln im Körper einer anderen (aufruf.gd ART): Ratte und Fledermaus bewegen
## sich als Wolf, Kobold und Schamane als Goblin. 577 (Chef 04.11., 21:00: „Wie wär's denn, wenn die Dinger die Kennung kriegen, die
## sie verdienen?“): die id ist die eigene Art (Regeln, Texte, Klang, Lohn), „koerper“ nur Modell und Bewegung (koerper_of)
const RAT := "giant_rat"
const BAT := "giant_bat"
const KOBOLD := "kobold"
const SHAMAN := "goblin_shaman"
## 535 (alt Battle.kt Msg.flutters, EVASIVE): die Riesenfledermaus weicht einem Nahkampfhieb zu 20 % flatternd aus
const MSG535_FLUTTERS = ["{0} flattert davon – daneben!", "{0} flutters away – a miss!"]
const FLUTTER := 0.2
## 534 (Abgleich 512, Sokrates: im alten Weltkampf Battle.kt, in MARS fehlend): Lebensraub und Schadensminderung der
## Ausrüstung, Unerbittlichkeit der Orkblütigen, Einschüchtern zu Kampfbeginn (Perks.cowChance); Wortlaut aus Battle.kt Msg
const MSG534_RELENTLESS = ["Letzter Atemzug: {0} bleibt stehen!", "Last Breath: {0} stays standing!"]     # [870.14.letzter.atemzug]
const MSG534_COWED = ["{0} zögert, eingeschüchtert von {1}!", "{0} hesitates, cowed by {1}!"]
## 506 (alt Battle.kt Msg.fortitude, Msg.elfImmune): Untotenzähigkeit des Wiedergängers (UNDEAD_FORTITUDE: ein tödlicher Schlag
## ohne Krit und ohne Gegenwirkung, dann bleibt er nach der Probe der Regelwerte mit 1 Leben stehen) und die Lähmung des Grabhunds
## (PARALYZE: jeder Treffer betäubt eine Runde nach Abwehrprobe; seit Chef 28.12. jeden, auch den Elfen)
const MSG506_FORTITUDE = ["{0} weigert sich zu fallen!", "{0} refuses to fall!"]
const COW_PER_CHA := 0.08
const BREAK_SHARE := 5
## 296.2: the lines of the old fight, the same words in MARS (Skirmish.kt Msg296, Zweig claude/build-89).
const MSG296_STILLSURPRISED = ["{0} ist noch überrascht und kann nicht reagieren!", "{0} is still caught off guard!"]
const MSG296_FLED = ["{0} ist entkommen!", "{0} gets away!"]     # [870.14.flucht]
const MSG296_CANTFLEE = ["Die Flucht misslingt!", "The escape fails!"]
## 296.2: the statuses of the old fight (core Status.kt): name, short sign, colour of the sign.
const STATUS := {
	"POISON": [["Vergiftet", "Poisoned"], ["Gift", "Psn"], Color("6FB83A")],
	"BURN": [["Brennend", "Burning"], ["Brand", "Brn"], Color("E8701A")],
	"BLEED": [["Blutend", "Bleeding"], ["Blut", "Bld"], Color("C8283A")],
	"STUN": [["Betäubt", "Stunned"], ["Betäubt", "Stun"], Color("E0B020")],
	"SLOW": [["Verlangsamt", "Slowed"], ["Langsam", "Slow"], Color("4A90D8")],
	"WEAK": [["Geschwächt", "Weakened"], ["Schwach", "Weak"], Color("8A58C8")],
	"BLIND": [["Geblendet", "Blinded"], ["Blind", "Blind"], Color("6A6A7A")],
	# 532 (Metrausch wie alt, Battle.drunk, Status.DRUNK): aus der Welt bis zur Rast (aufruf.gd lage „betrunken“), endet nie im Kampf
	"DRUNK": [["Betrunken", "Drunk"], ["Betrunken", "Drunk"], Color("C89A3A")],
}
## 536: was ein Zustand bewirkt, wortgetreu aus Status.kt desc (der Tipp auf ein Zustandsschild im Kampf)
const STATUS_DESC := {
	"POISON": ["Schaden zu Beginn jeder Runde. Abwehr mit Zähigkeit.", "Damage at the start of each round. Resisted with Toughness."],     # [870.14.zustand.*]
	"BURN": ["Starker Schaden zu Beginn jeder Runde.", "Heavy damage at the start of each round."],
	"BLEED": ["Schaden jede Runde.", "Damage each round."],
	"STUN": ["Setzt die nächste Runde aus.", "Loses the next turn."],
	"SLOW": ["Trifft schlechter und weicht schlechter aus.", "Hits less often and dodges less well."],
	"WEAK": ["Trifft schlechter und macht weniger Schaden.", "Hits less often and deals less damage."],
	"BLIND": ["Angriffe mit Ungunst.", "Attacks at disfavor."],
	"DRUNK": ["Angriffe und Flucht mit Ungunst, bis zur nächsten Rast.", "Attacks and fleeing at disfavor, until your next rest."],
}
## A status that does not wear off by itself (Status.LASTING).
const LASTING := 99
## The lines of the old fight (Battle.kt StatusLines), the same words in MARS.
const ST_GAINED := {
	"POISON": ["{0} ist vergiftet!", "{0} is poisoned!"],
	"BURN": ["{0} fängt Feuer!", "{0} catches fire!"],
	"BLEED": ["{0} blutet!", "{0} is bleeding!"],
	"STUN": ["{0} ist betäubt!", "{0} is stunned!"],
	"SLOW": ["{0} ist verlangsamt!", "{0} is slowed!"],
	"WEAK": ["{0} ist geschwächt!", "{0} is weakened!"],
	"BLIND": ["{0} ist geblendet!", "{0} is blinded!"],
}
const ST_HURTS := {
	"POISON": ["Das Gift zehrt an {0}.", "The poison eats at {0}."],
	"BURN": ["{0} brennt!", "{0} burns!"],
	"BLEED": ["{0} verliert Blut.", "{0} loses blood."],
}
const ST_STUNNED := ["{0} ist betäubt und kann nicht handeln!", "{0} is stunned and can't act!"]
const ST_ENDS := ["{0} ist nicht mehr {1}.", "{0} is no longer {1}."]
const ST_SHRUGS := ["{0} widersteht der Wirkung!", "{0} resists the effect!"]
const ST_STEADFAST := ["{0} bleibt standhaft!", "{0} stands firm!"]
const GLUECKSKIND := ["Glück gehabt! Neuer Wurf!", "Lucky! Reroll!"]     # [870.14.glueckskind]
const ST_DWARF := ["Steinblut: {0} widersteht dem Gift!", "Stoneblood: {0} resists the poison!"]     # [870.14.steinblut]
const ST_SHAKES := ["{0} schüttelt die Betäubung ab!", "{0} shrugs off the stun!"]
const MSG296_DAMAGE := ["{0} Schaden.", "{0} damage."]
## 296.2: the kinds whose specials MARS plays through their own intents, not the old fight's.
const OWN_INTENTS := [GRAK, CALLED, SCOUT, WOLF, DIRE_WOLF]     # ohne Riesenspinne: ihr Biss vergiftet (Chef 28.12., 14:45 „vergiften auf jeden Fall“)
const CALL_MAX := 1     # 870c 1 A: Grak ruft höchstens einen Goblin
const PROBE_LEVEL := 3

## Reaction: how well the attacked figure met the ring (72.11), with its share of the damage.
const NONE := "NONE"
const GOOD := "GOOD"
const PERFECT := "PERFECT"
const SHARE := {"NONE": 1.0, "GOOD": 0.5, "PERFECT": 0.0}

## Whom a move is aimed at (72.10a.3): 870.5 nur noch Zauber (ZAUBER_ZIEL) und Kampfhandlungen (HANDLUNG_ZIEL), ziel_von.

## 870.5 (870a 3 A, DESIGN-BRS.md 7): Kampfhandlungen hängen an Fertigkeiten (werte.json „handlungen“, Zahlen dort, A mit 444 Teil 7);
## frei ab dem Rang in „ab“, Kraft schöpfen für alle; Waffenhandlungen nur mit einer Waffe ihrer Gruppe in der Hand, Schildwall nur
## mit Schild. Kennung -> Name in werte.json; Namen im Spiel Homer [870.14.hand.*] (STORY-BRS-KOENNEN.md). Wehrhaltung ist nicht
## frei (444 Teil 7 ohne Wirkung, Chef entscheidet). Extra-Angriff, Doppelzug (ACTION_SURGE), Zweiwaffenkampf und die übrigen Klassenfähigkeiten
## entfallen.
const HANDLUNG := {
	"H_KRAFT": "Kraft schöpfen", "H_FINTE": "Finte", "H_HINTERHALT": "Stich aus dem Hinterhalt", "H_WUCHT": "Wuchtschlag",
	"H_ABSTAND": "Auf Abstand", "H_SCHAEDEL": "Schädelstoß", "H_GRIFF": "Griff", "H_SCHILDWALL": "Schildwall",
	"H_RUHIG": "Ruhige Hand", "H_DURCH": "Durchschlag", "H_ZWEI": "Zwei auf einmal",
}
const HANDLUNG_NAME := {
	"H_KRAFT": ["Kraft schöpfen", "Draw Strength"], "H_FINTE": ["Finte", "Feint"], "H_HINTERHALT": ["Stich aus dem Hinterhalt", "Ambush Stab"],
	"H_WUCHT": ["Wuchtschlag", "Crushing Swing"], "H_ABSTAND": ["Auf Abstand", "Hold at Bay"], "H_SCHAEDEL": ["Schädelstoß", "Skull Knock"],
	"H_GRIFF": ["Griff", "Clinch"], "H_SCHILDWALL": ["Schildwall", "Shield Wall"], "H_RUHIG": ["Ruhige Hand", "Steady Hand"],
	"H_DURCH": ["Durchschlag", "Punch Through"], "H_ZWEI": ["Zwei auf einmal", "Double Throw"],
}
## 870.5 (DESIGN-BRS.md 4, 12): Zauber nach dem BRS (werte.json „zauber“): Fertigkeit der Schule, Grundwert Wille, Kosten in Mana;
## bekannt sind die des Kampfblatts (Herkunft) und die, deren Schule „ab“ erreicht. Namen Homer [870.14.zauber.*]. Die alten Zauber
## der Klassen entfallen. FX: das Bild des alten Zaubers (zauber.gd), bis es eigene gibt.
const ZAUBER := {
	"Z_FUNKEN": "Funkenpfeil", "Z_ARKAN": "Arkanpfeil", "Z_STRAHLEN": "Glutstrahlen", "Z_FAECHER": "Flammenfächer", "Z_GLUT": "Glutkugel",
	"Z_HAUT": "Arkanhaut", "Z_BANN": "Bannschild", "Z_WUND": "Wundsegen", "Z_GLEISS": "Gleißstrahl", "Z_BEISTAND": "Beistand",
}
const ZAUBER_NAME := {
	"Z_FUNKEN": ["Funkenpfeil", "Spark Bolt"], "Z_ARKAN": ["Arkanpfeil", "Arcane Dart"], "Z_STRAHLEN": ["Glutstrahlen", "Ember Rays"],
	"Z_FAECHER": ["Flammenfächer", "Flame Fan"], "Z_GLUT": ["Glutkugel", "Ember Orb"], "Z_HAUT": ["Arkanhaut", "Arcane Skin"],
	"Z_BANN": ["Bannschild", "Ward"], "Z_WUND": ["Wundsegen", "Woundmend"], "Z_GLEISS": ["Gleißstrahl", "Glare Ray"], "Z_BEISTAND": ["Beistand", "Succor"],
}
const ZAUBER_ZIEL := {
	"Z_FUNKEN": "FOE", "Z_ARKAN": "FOE", "Z_STRAHLEN": "FOE", "Z_FAECHER": "ROW", "Z_GLUT": "ROW", "Z_HAUT": "SELF", "Z_BANN": "SELF",
	"Z_WUND": "ALLY", "Z_GLEISS": "FOE", "Z_BEISTAND": "SELF",
}
const ZAUBER_FX := {
	"Z_FUNKEN": "FIRE_BOLT", "Z_ARKAN": "MISSILES", "Z_STRAHLEN": "RAYS", "Z_FAECHER": "BURNING_HANDS", "Z_GLUT": "FIREBALL",
	"Z_HAUT": "BLESS", "Z_BANN": "BLESS", "Z_WUND": "HEAL", "Z_GLEISS": "SACRED_FLAME", "Z_BEISTAND": "BLESS",
}
const HANDLUNG_ZIEL := {
	"H_KRAFT": "SELF", "H_FINTE": "SELF", "H_RUHIG": "SELF", "H_SCHILDWALL": "SELF", "H_HINTERHALT": "FOE", "H_WUCHT": "FOE",
	"H_ABSTAND": "FOE", "H_SCHAEDEL": "FOE", "H_GRIFF": "FOE", "H_DURCH": "FOE", "H_ZWEI": "FOE",
}


static func _intent(id: String, de: String, en: String, kind := "STRIKE", extra = null, strong := false, ring := true,
		breakable := false, effect := "", break_any := false) -> Dictionary:
	return {"id": id, "name": [de, en], "kind": kind, "extra": extra, "strong": strong, "ring": ring,
		"breakable": breakable, "effect": effect, "break_any": break_any}


var I_HEAVY := _intent("heavy", "Schwerer Hieb", "Heavy blow", "STRIKE", [2, 6, 0], true, true, true)
var I_CALL := _intent("call", "Hilfe rufen", "Call for help", "CALL", null, false, false)     # Homer 899 [870.14.ansage.call]
var I_GATHER := _intent("gather", "Kraft sammeln", "Gather strength", "GATHER", null, false, false, true)
var I_STAB := _intent("stab", "Stich", "Stab", "STRIKE", null, false, false)
## 348.12 (Chef 27.10., 09:49; Homer [210T.hieb]): Goblin mit Krummsäbel oder Beil sagt „Hieb“ an; gewollte Abweichung vom alten MARS
var I_SLASH := _intent("slash", "Hieb", "Slash", "STRIKE", null, false, false)
## 535 (alt Monsters.kt giant_rat, giant_bat: Angriff „Biss“): Ratte und Fledermaus beißen nur, ohne Sprung und Einkreisen
var I_BITE := _intent("bite", "Biss", "Bite", "STRIKE", null, false, false)
## 506 (STORY-BLENDE.md „Wiedergänger“: Angriff Klauen / Claws; „Grabhund“: Biss / Bite)
var I_CLAW := _intent("claw", "Klauen", "Claws", "STRIKE", null, false, false)
## 1603 (Homer [1057.ansage.*], STORY-BRS-KAMPF.md): Grundangriff je Art statt „Stich“, einfacher Schlag ohne Ring; Wirkung wie bisher in _foe_wounds
var I_MORNINGSTAR := _intent("morningstar", "Morgenstern", "Morningstar", "STRIKE", null, false, false)
var I_TUSKS := _intent("tusks", "Hauer", "Tusks", "STRIKE", null, false, false)
var I_POISON_CLAWS := _intent("poison_claws", "Giftklauen", "Poison claws", "STRIKE", null, false, false)
var I_SUCKER := _intent("sucker", "Saugmaul", "Sucker", "STRIKE", null, false, false)
var I_TONGUE := _intent("tongue", "Zunge", "Tongue", "STRIKE", null, false, false)
## 1603 (Homer [1069.ansage.prankenhieb], Hauptfassung ohne Bruchschwelle): Kroggs großer Schlag wie der Schwere Hieb, stark, mit Ring, nicht brechbar
var I_PAW := _intent("paw", "Prankenhieb", "Paw swipe", "STRIKE", [2, 6, 0], true, true, false)
var I_POUNCE := _intent("pounce", "Anspringen", "Pounce", "STRIKE", null, false, false, false, "POUNCE")
## 399.2b: ein Jungwolf knurrt nur, kein Angriff (Homer [210T.growl])
var I_GROWL := _intent("growl", "Knurren", "Growl", "WAIT", null, false, false, false, "GROWL")
## 15.12. (Chef 10:17 „Kobolde sollten nicht knurren“): der Kobold lauert mit der Waffe bereit (kerbe.gd „lauern“); Wirkung wie Knurren, nur der Name
var I_LURK := _intent("lurk", "Lauern", "Lurk", "WAIT", null, false, false, false, "GROWL")
var I_CIRCLE := _intent("circle", "Einkreisen", "Circle", "GATHER", null, false, false, false, "CIRCLE", true)
var I_VENOM := _intent("venom", "Gift sammeln", "Gather venom", "STRIKE", [2, 6, 0], true, false, true)
var I_WEB := _intent("web", "Netz werfen", "Throw web", "STRIKE", null, false, true, false, "WEB")     # 986 (4): EN wie [870.14.ansage.web]
var I_AIM := _intent("aim", "Anlegen", "Take aim", "STRIKE", [1, 6, 0], false, false, false, "AIM")
## Jena 16.12. (Chef 10:45 „130 ja“): der einfache Schuss des Schützen im Kerbenkampf (kerbe.gd _absicht), vorher „Hieb“; [jena.ansage.shot]
var I_SHOT := _intent("shot", "Schuss", "Shot", "STRIKE", null, false, false)
var I_SHADOW := _intent("shadow", "In den Schatten", "Into the shadows", "GATHER", null, false, false, false, "SHADOW", true)
var I_BREAKTHROUGH := _intent("breakthrough", "Durchbrechen", "Break through", "STRIKE", [1, 6, 0], false, true, true, "BREAKTHROUGH")
var I_FLANK := _intent("flank", "Flanke", "Flank", "STRIKE", null, false, false, false, "FLANK", true)
## 1589.2: Flucht angesagt, nach dem nächsten Zug fort (DESIGN-GEGNER.md 6; [1601.ansage.flee])
var I_FLEE := _intent("flee", "Flucht", "Flee", "FLEE", null, false, false, false, "FLEE")

const NO_REAIM := ["BREAKTHROUGH", "FLANK", "CIRCLE", "POUNCE"]
const AT_TARGET := ["POUNCE", "AIM", "BREAKTHROUGH", "FLANK"]


## One figure: the hero, a Söldner or a foe. [hero] is the hero's sheet, [monster] the monster's table entry.
class Fighter:
	var id: String
	var side: String
	var place: Vector2i
	var hero = null
	var monster = null
	var max_hp: int
	var hp: int
	var initiative := 0
	var second = null
	var drawn := false
	var zweite_benutzt := false     # 3.5: hat mit der Zweitwaffe geschlagen (Abnutzung.zweite_benutzt)
	var cover_from: Array = []
	var auto := false
	var taken_since_announce := 0
	var sp := 0
	var uses := {}
	var sneaked := false
	## 870.5: die freien Kampfhandlungen (Kennungen aus HANDLUNG); Bonus des nächsten Schlags (Finte, Ruhige Hand); Haltungen bis zum
	## eigenen nächsten Zug (Auf Abstand, Schildwall); wer ihn im Griff hält; hat in diesem Kampf schon geschlagen (Hinterhalt)
	var handlungen: Array = []
	## 870.5: Zauber nach dem BRS (Kennungen aus ZAUBER), Mana höchstens (sp ist das Mana im Kampf), Mana der alten Rechnung zum
	## Zurückrechnen nach dem Kampf; Schutz aus Bannschild und Arkanhaut (Abzug), Runden mit Beistand, Bannschild schon gewirkt
	var zauber: Array = []
	var max_sp := 0
	var mana_vorher := -1
	var schutz := 0.0
	var beistand := 0
	var trank := {}     # 2.3c: wirkende Kampftränke (Steinhaut, Berserkertrank): Regel aus werte.json „kampftraenke“ -> {runden, wirkung}
	var bann_genutzt := false
	var haut_genutzt := false     # Arkanhaut wirkt je Kampf einmal (werte.json: „bis Kampfende Rüstung +2“)
	var wund_genutzt := 0     # 1292 A: so oft hat er in diesem Kampf Wundsegen gesprochen oder als Gebet geheilt
	var gewirkt := {}     # Zauber ohne Wurf, die in diesem Kampf gewirkt haben: Kennung -> wie oft (kampfuebung.gd: Übung der Schule)
	var naechster := 0.0
	var naechster_schaden := 1.0     # K1-017 (Chef 31.12.): Faktor auf den Schaden desselben Schlags
	var abstand := false
	var schildwall := false
	var gegner_schild := false     # (10) 2b (Chef 17.12., 11:38): der Gegner trägt einen Schild und blockt damit (figur.gd setzt es nach dem Kit)
	var gegriffen_von := ""
	var geschlagen := false
	## 870.5 Gegenwirkungen: rasend (Wildschwein nach Feuer), steht nicht wieder auf (Zombie nach Feuer oder Licht), hat sich geteilt
	var rasend := false
	var kein_zaeh := false
	var geteilt := false
	var seide_weg := false     # 870.6: Gegenwirkung Riesenspinne, Feuer verbrannte die Spinnseide (Beute)
	var held := false
	var prone := false
	var waited := false
	var hidden := false
	var moved := false
	var nr := 0
	## 296.2: the statuses with the turns they still last, in the order they came; the poison's die; turns after a
	## stun in which no new one takes hold; the statuses have acted this turn; has landed a blow in this fight.
	var status := {}
	var gift := 1.0     # 870.6: Stärke des Gifts, das auf ihm wirkt (werte.json „monsterregeln“ „gift“)
	var zustand_d := {}     # 956: Zustand -> Stufenunterschied D seines Verursachers zu ihm (Stufenfaktor wie beim Schaden)
	var stun_guard := 0
	var ticked := false
	var has_hit := false
	## 296.2: came running in the fight (Grak's call): worth nothing at the end, as in the old fight that had none
	var called_in := false
	## 399.2a: the leader this one follows (a young wolf its wolf, Packs.kt); it flees when the leader falls
	var follows := ""
	var fled := false
	var von_selbst := false     # 1589.2 Lohn A: von selbst geflohen (Abschnitt 6): volle Erfahrung, halbe Beute (lohn.gd)
	var vor_feuer := false     # 915: vor dem Feuer geflohen (870c 3 A): bringt weder Beute noch Erfahrung (lohn.gd, spiel.gd beute)
	var verjagt := false     # 841: vor dem Kampf eingeschüchtert und geflohen (lohn.gd: keine Beute von ihm)
	## 478: was er nach dem BRS ist (brs_kampf.gd held, gegner)
	var b := {}
	## 930.6: sein Stand im Kerbensystem (kerbe.gd: Kerben, Haltung, Abstand, Ansage …), leer im alten Kampf
	var gl := {}
	## 478: seine Leben vor dem Umrechnen

	func standing() -> bool:
		return hp > 0 and not fled

	func main_weapon():
		if hero == null or str(hero.main.id) == "":
			return null
		return hero.main

	func weapon():
		if drawn and second != null:
			return second
		return main_weapon()

	func spare():
		return main_weapon() if drawn else second

	## führt er gerade die zweite Waffe? Nach [drawn], nicht nach dem Vergleich der Waffen: zwei Waffen gleicher Grundform
	## (edles und schlichtes Langschwert) sind dem Inhalt nach gleich und galten sonst beide als Hauptwaffe
	func zweite() -> bool:
		return drawn and second != null

	## Schild bei Zweitwaffe (Chef 29.12., 12:49): der Schild zählt, solange die geführte Waffe nicht zweihändig ist, so wie die Figur ihn am Arm
	## zeigt (figur.gd _schild). Ob der Held einen Schild trägt, sagt b.schild
	func schild_in_hand() -> bool:
		var w = weapon()
		return w == null or not bool(w.get("two", false))

	## K1-165 Nebenhand aus der Tasche (aufruf.gd nebenhand_auf): der Held, wie er jetzt ausgerüstet ist (BrsHeld, eine Abschrift; null:
	## Söldner, Gegner, Probeblatt), und die Stücke für die Nebenhand in seinem Beutel. Beides wird beim Griff ersetzt, nie geändert:
	## Regeln und Bild lesen in zwei Fäden. Die Welt liest danach, was zuletzt in der Hand war (spiel.gd nebenhand_aus_kampf)
	var traeger = null
	var beutel: Array = []

	func nebenhand() -> Variant:
		return traeger.ding("OFF_HAND") if traeger != null else null

	func beutelstueck(uid: int) -> Variant:
		for g: Dictionary in beutel:
			if int(g["uid"]) == uid:
				return g
		return null

	## [[Stück, wie viele davon], …]: Fackel, Schilde, Fokus; was sich in nichts unterscheidet, steht zusammen
	func nebenhand_stuecke() -> Array:
		var aus := []
		var schon := {}
		for art: String in ["LIGHT", "SHIELD", "FOCUS"] if traeger != null else []:
			for g: Dictionary in beutel:
				if String(Beute.grundform(String(g["base"]))["art"]) != art:
					continue
				var k := str([g["base"], g["rarity"], int(g["ilvl"]), Beute.guete_von(g), g.get("rolls", []), Beute.name(g), Abnutzung.punkte(g)])
				if schon.has(k):
					schon[k][1] += 1
				else:
					schon[k] = [g, 1]
					aus.append(schon[k])
		return aus

	## Wurfwaffen (Chef 28.12., 15:46): [geworfen] je Hauptwaffe und zweiter Waffe in diesem Kampf; der Spielstand kennt nur das
	## Bündel, darum sind nach Sieg, Flucht und Niederlage alle wieder da. wuerfe: wie viele die Waffe in der Hand noch hat, -1: keine Wurfwaffe
	var geworfen := [0, 0]
	var wechsel_sagen := false

	## K1-120 Pfeile (regeln/pfeile.gd): Vorrat im Köcher je Art (null: ohne Zählen, Gegner und Söldner), die gewählte Art,
	## was in diesem Kampf verschossen ist, und der Wechsel der Art, den act noch ansagt ([alt, neu]; neu "": Köcher leer)
	## K1-121: Bolzen liegen im selben Vorrat; [pfeil] merkt je Waffe eine Wahl, eine neue ersetzt nur die ihrer Waffe (Pfeile.waehle)
	var pfeile: Variant = null
	var pfeil := "":
		set(id): pfeil = Pfeile.waehle(pfeil, id)
	var verschossen := {}
	var pfeil_sagen: Array = []

	func nutzt_pfeile(w: Variant, als_zweite: bool) -> bool:
		return pfeile != null and w is Dictionary and String(w.id) != "" and Pfeile.braucht(BrsKampf.waffe_held(b, w, als_zweite))

	## die Pfeilart des nächsten Schusses mit der Waffe in der Hand; "" ohne gezählte Pfeile
	func pfeilart() -> String:
		return Pfeile.aktuelle(pfeile, pfeil, BrsKampf.waffe_held(b, weapon(), zweite())) if nutzt_pfeile(weapon(), zweite()) else ""

	## K1-135: so oft trifft die Wahl „Angriff“ noch: beim Bogen die Pfeile der eingelegten Art, sonst wie wuerfe (-1: wird nicht gezählt)
	func schuss_zahl() -> int:
		var id := pfeilart()
		return int(pfeile[id]) if id != "" else wuerfe()

	## K1-135: die Pfeilarten, die jetzt im Köcher liegen und zur Waffe in der Hand passen; leer ohne gezählte Pfeile
	func pfeilarten() -> Array:
		return Pfeile.vorhanden(pfeile, BrsKampf.waffe_held(b, weapon(), zweite())) if nutzt_pfeile(weapon(), zweite()) else []

	## Ein Schuss oder Wurf verbraucht ein Stück; zurück die Regel der Pfeilart (werte.json „pfeile“), {} bei allem anderen
	func verbrauche(als_zweite: bool) -> Dictionary:
		if wuerfe() <= 0:
			return {}
		var id := pfeilart()
		if id == "":
			geworfen[int(als_zweite)] += 1
			return {}
		pfeile[id] = int(pfeile[id]) - 1
		verschossen[id] = int(verschossen.get(id, 0)) + 1
		pfeil = id
		if int(pfeile[id]) == 0:
			pfeil_sagen = [id, pfeilart()]
		return Pfeile.art(id)

	## K1-121: führt er in diesem Kampf eine Waffe der Gruppe [gruppe], auch wenn sie leer weggelegt ist (leere_ablegen)?
	var abgelegt: Array = []
	func fuehrt(gruppe: String) -> bool:
		return gruppe in abgelegt or main_weapon() != null and BrsKampf.waffe_held(b, main_weapon()) == gruppe or second != null and BrsKampf.waffe_held(b, second, true) == gruppe

	## hat die andere Waffe etwas zu verschießen (oder braucht nichts)?
	func kann_ziehen() -> bool:
		return spare() != null and wuerfe_von(spare(), not drawn) != 0

	func wuerfe() -> int:
		return wuerfe_von(weapon(), zweite())

	## K1-120: beim Bogen die Pfeile, die zu ihm passen (alle Arten zusammen)
	func wuerfe_von(w: Variant, als_zweite: bool) -> int:
		if nutzt_pfeile(w, als_zweite):
			return Pfeile.summe(pfeile, BrsKampf.waffe_held(b, w, als_zweite))
		return maxi(0, int(w.wuerfe) - int(geworfen[int(als_zweite)])) if w != null and w.has("wuerfe") else -1

	func ranged() -> bool:
		var w = weapon()
		return (w != null and w.ranged) or (monster != null and (monster.id == "goblin_archer" or bool(Brs.kennung(String(monster.id)).get("netz", false))))

	func reach() -> bool:
		var w = weapon()
		return w != null and w.reach

	func boss() -> bool:
		return monster != null and monster.boss

	## 870.5: Grimmzahns Leibwache steht hinter ihm und ist nicht angreifbar (werte.json „rudel“ „angreifbar“, wie alt Packs.kt guard)
	func angreifbar() -> bool:
		return bool(b.get("angreifbar", true))

	func has(skill: String) -> bool:
		return hero != null and (skill in hero.skills or skill in handlungen)

	func level() -> int:
		return int(hero.level)

	func name(lang: int) -> String:
		if hero != null:
			return str(hero.name)
		return str([monster.de, monster.en][lang]) + (" %d" % nr if nr > 0 else "")


var lang := 0
var dice
var words
var winded := false
## 399.2 (Tom 17:15): satt vom Essen (Zustand.satt, GameState.wellFed): +1 auf Angriffe und Schaden des Helden in diesem Kampf
## (Battle.fedBonus, Items roast_meat „Stärkt für den nächsten Kampf: +1 auf Angriffe und Schaden“; im alten MARS fehlte es)
var fed := false
var monsters := {}
var items := {}
var skills := {}

## Kämpferliste und Zugfolge: die Regeln rechnen im Faden (kampfort.gd _run), das Bild liest beide zugleich (wie ebene.gd _liste_schutz).
## Darum nie an Ort und Stelle ändern: neue Liste bauen und zuweisen (_einreihen, _streichen; tests/mars_faden.gd)
var _liste_schutz := Mutex.new()
var all: Array = []:
	get:
		_liste_schutz.lock()
		var liste := all
		_liste_schutz.unlock()
		return liste
	set(neu):
		_liste_schutz.lock()
		all = neu
		_liste_schutz.unlock()
var last_wording := {}
var numbered := {}
var easy_gap = null
var quick_run := false
var started := false
var hp_start := {}     # 1567: Leben je Gefährte zu Kampfbeginn (_opening), für [259T.tafel] nach „Schnell ›“ mitten im Kampf
var knockouts := 0
var outcome := "ONGOING"
## 296.2: who strikes first, as on the map: "AMBUSHED" the foes before the party, "HERO_FIRST" the party first and the
## foes lose their first turn, else "NORMAL".
var opening := "NORMAL"
## K1-158: warum der Kampf so beginnt, aus der Welt (Schlüssel von EROEFFNUNG, spiel.gd setzt ihn vor dem Start); "" unbekannt, dann sagt der
## Bericht nichts. Der Hinterhalt folgt aus opening und braucht keinen
var eroeffnung_grund := ""
var _eroeffnung_gesagt := false
## 534: wer seine Unerbittlichkeit in diesem Kampf schon gebraucht hat (alt Battle.relentlessUsed)
var relentless_used := {}
## 870.5: welche Schwäche oder Stärke (Gegnerart|Schadensart) schon genannt ist
var schwaeche_gesagt := {}
## 870.5 Gegenwirkung Wolf: das Rudel floh vor dem Feuer, der Kampf bringt keine Beute und keine Erfahrung (lohn.gd)
var kein_lohn := false
## 506: der laufende Schlag des Helden ist ein Krit (Untotenzähigkeit hält dann nicht); vor _hurt gesetzt, danach zurück
var krit_jetzt := false
var surprised := {}
var intents := {}
var autopilot := false
var order: Array = []:
	get:
		_liste_schutz.lock()
		var liste := order
		_liste_schutz.unlock()
		return liste
	set(neu):
		_liste_schutz.lock()
		order = neu
		_liste_schutz.unlock()
var turn := 0
var _log: Array = []
## Hears every message as it is said: func(event: Dictionary).
var listener: Callable
## 296.2: the statuses of the old fight (off for the replays of the Kotlin MARS on main, which has none).
var statuses := true
var potions := {}
## D4.1, 494: Morwens Rauchbündel im Gepäck (Kampfort setup „rauch“); wie Battle.smokeBundle fliegt eins, sobald Krogg auftaucht,
## ohne den Zug des Helden, und sein erster Schlag geht fehl (mit ihm der Überraschungsschlag); nach dem Kampf: was übrig ist
var smoke := 0
var smoke_thrown := false
var smoke_spent := false
const KROGG := "bugbear"
const THROWS := ["{0} wirft {1}!", "{0} throws {1}!"]     # Battle.kt Msg.throws
const MSG532_CURED := ["{0} fühlt sich wieder gesund.", "{0} feels healthy again."]     # Battle.kt Msg.cured; 1319 (Homer): Wortlaut wie draußen (texte.json benutzen.cured), Rausch bleibt
const SMOKE_BUNDLE := ["Rauchbündel", "Smoke Bundle"]     # Items.kt smoke_bundle
const MSG1232_RAUCH := ["{0} hat beißenden Rauch in den Augen. Sein Schlag geht ins Leere.", "{0} has stinging smoke in his eyes. His blow goes astray."]     # [1232.rauch.krogg]
var aim_spot := {}
var retargeted := {}
## 1589.2 (DESIGN-GEGNER.md 1–3, 6): die Arena wählt Ziel und Flucht (arena.gd); arena_an false: alte Wahl (Beleglauf alt gegen neu);
## gesetzte Punkte (Tests, ab Stufe 3 die Wege), das Ziel je Gegner aus seiner letzten Ansage (Trägheit), der Grund seiner Flucht
var arena_an := true
## Punkte: der Faden der Regeln schreibt, das Bild liest zugleich (wie all): nie an Ort und Stelle ändern, nur über punkte_setzen
var arena_punkte := {}:
	get:
		_liste_schutz.lock()
		var punkte := arena_punkte
		_liste_schutz.unlock()
		return punkte
	set(neu):
		_liste_schutz.lock()
		arena_punkte = neu
		_liste_schutz.unlock()
var arena_ziel := {}
var flucht_grund := {}
## 2188.2 (d): die Ebene (regeln/ebene.gd) rückt heran, schießt und flieht im Zug der Figur und schreibt arena_punkte; aus, solange
## das Kerbensystem an ist (kerbe.gd setzt seine Punkte selbst)
var ebene: RefCounted = null
## Raum und Flucht Schritt 3: Kennung des Kampforts („wald:teich“, regeln/kampforte.json) für Rand, Ausgänge und Hindernisse der
## Ebene; "" (Proben, Tests): Rechteck rand_m, ganz Ausgang. Setzt kampf/kampfort.gd setup vor dem ersten Zug
var kampfort := ""
## 2188.4: wer im Zug schon vor dem Ring herangerückt ist und in Reichweite steht (_strike rückt dann nicht noch einmal)
var ebene_vorab := {}
## 1589.2 (Prüfer 22.11., 19:42; DESIGN-GEGNER.md 6 „einen Zug vorher“): je Fliehendem der Zählerstand der Ansage und wer der Gruppe
## seither noch nicht am Zug war; fort erst, wenn jeder Stehende der Gruppe nach der Ansage einen Zug hatte (zuege zählt jedes Zugende)
var flucht_offen := {}
var zuege := 0
## [1601.flucht.ansage], [1601.flucht.fort], [1601.flucht.rudel], [1601.flucht.grak] (STORY-BRS-KAMPF.md, Homer 1601)
const MSG1601_ANSAGE := ["{0} weicht zurück und sucht einen Ausweg.", "{0} backs away, looking for a way out."]
const MSG1601_FORT := ["{0} ist fort.", "{0} is gone."]
const MSG1601_RUDEL := ["Das Rudel zerstreut sich zwischen den Bäumen.", "The pack scatters among the trees."]
const MSG1601_GRAK := ["Die Goblins sehen ihren Hauptmann fallen und laufen.", "The goblins see their captain fall, and run."]
var chosen := false
var called := 0
var casting = null
var zauber_treffer := ""     # Kennung des Zaubers, dessen Treffer gerade gemeldet wird (kerbe.gd _schlag: dort ist casting schon weg); "" sonst
# 1333 (aus 1215, 930 Regel 5): wie der laufende Schlag trifft, fuer das Sterben mit Physik (kampf/ragdoll.gd STOSS): „schwer“ bei
# Wuchtschlag, Schaedelstoss, Durchschlag und Zweihaender oder stumpfer Waffe, „schild“ beim Schildstoss; steht in der Meldung („wucht“)
var wucht := ""
## Ignaz 16.12. (Chef 06:44 „Stich nur bei Hinterhalt“): der laufende Schlag ist der Stich aus dem Hinterhalt (Meldung e.hinterhalt)
var hinterhalt_jetzt := false
const HANDLUNG_WUCHT := {"H_WUCHT": "schwer", "H_SCHAEDEL": "schwer", "H_DURCH": "schwer", "H_SCHILDSTOSS": "schild"}
const WAFFEN_SCHWER := ["Zweihänder", "Stumpfe Waffen"]


## [party] and [foes] are Fighters; [tables] the monsters, items and skills (870.6: regeln/tabellen.gd Tabellen.lade(), nach BRS).
func _init(party: Array, foes: Array, tables: Dictionary, p_dice, p_words, p_lang := 0, p_winded := false, p_opening := "NORMAL") -> void:
	opening = p_opening
	dice = p_dice
	words = p_words
	lang = p_lang
	winded = p_winded
	for m in tables.monsters:
		monsters[m.id] = m
	for it in tables.items:
		items[it.id] = it
	for s in tables.skills:
		skills[s.id] = s
	all = party + foes
	# Wachsame Sinne (Chef 28.12.): „Ihn überrascht kein Hinterhalt“; es zählt der Held, der hineinläuft, nicht der Gefährte. Das Merkmal
	# Überfall eines Gegners (_ueberfall) ist kein Hinterhalt und bleibt
	if opening == "AMBUSHED" and _volk(party[0]) == "Elf":
		opening = "NORMAL"
	var kinds := {}
	for f in foes:
		# 399.2a: nach Art und Name, damit Wolf und Jungwölfe (beide „wolf“) je für sich zählen; sonst gleich wie nach Art
		var k = (str(f.monster.id) + "|" + str(f.monster.de)) if f.monster != null else null
		if not kinds.has(k):
			kinds[k] = []
		kinds[k].append(f)
	for kin in kinds.values():
		if kin.size() > 1:
			for i in kin.size():
				kin[i].nr = i + 1
			if kin[0].monster != null:
				numbered[kin[0].monster.id] = kin.size()
	var lv = party[0].hero.level if party[0].hero != null else null
	if lv != null and not foes.is_empty() and not foes.any(func(f): return f.boss()):
		var top := 0.0
		for f in foes:     # 870.6: nach der Stufe des BRS (werte.json „monster“), nicht nach dem Herausforderungsgrad
			top = maxf(top, float(BrsKampf.gegner(f.monster).get("stufe", 1)))
		var gap: float = float(lv) - top
		if gap >= float(BrsKampf.w()["kampf"].get("leicht_ab", 4)):
			easy_gap = gap
	for f: Fighter in foes:     # 39: die Stufe, die die Gegner aus dem Aufruf mitbringen
		if f.monster != null and f.monster.has("schwierigkeit"):
			schwierigkeit = String(f.monster["schwierigkeit"])
	brs_einrichten()     # 870.5: immer; vor der Initiative, die nach dem BRS rechnet
	for f in all:
		f.initiative = _initiative(f, winded and f == party[0])
	var idx := {}
	for i in all.size():
		idx[all[i]] = i
	var folge := all.duplicate()
	folge.sort_custom(func(a, b):
		if a.initiative != b.initiative:
			return a.initiative > b.initiative
		if a.side != b.side:
			return a.side == "PARTY"
		return idx[a] < idx[b])
	order = folge
	if opening == "AMBUSHED":
		order = order.filter(func(x): return x.side == "FOES") + order.filter(func(x): return x.side != "FOES")
	elif opening == "HERO_FIRST":
		order = order.filter(func(x): return x.side == "PARTY") + order.filter(func(x): return x.side != "PARTY")
		for f in foes:
			surprised[f.id] = true
	elif bool(_ueberfall().get("gegner_zuerst", false)):     # 870.5: Überfall (Krogg) schlägt vor dem Helden (werte.json „merkmale“ „ueberfall“, 444)
		order = order.filter(func(x): return x.side == "FOES" and bool(x.b.get("ueberfall", false))) + order.filter(func(x): return not (x.side == "FOES" and bool(x.b.get("ueberfall", false))))
	for f in foes:
		announce(f)


## 478, 870.5: ein Angriffswurf nach dem BRS: ["BRS", Wurf 1–100, 0, Chance, Treffer, Lage, von hinten, kritisch]
static func ist_angriff(roll) -> bool:
	return roll != null and roll[0] == "BRS"

static func ist_krit(roll) -> bool:
	return ist_angriff(roll) and roll[4] and roll.size() > 7 and bool(roll[7])


## 702 C (Chef 09.11., 06:56, Archiv „702 C, Anspringen: aufstehen und handeln“; Messung tests/anspringen_702.gd): wer
## angesprungen am Boden liegt, steht in seinem Zug auf und handelt gleich; das Aufstehen kostet nur den Platzwechsel (kein
## Ausweichen, kein Waffenwechsel in diesem Zug), der Sprung macht weiter Schaden und hält ihn am Platz. "" wie Skirmish.kt
## (Aufstehen kostet den ganzen Zug), nur für mars_golden und die Messung.
var anspringen := "handeln"

## 478, 870.5: der Kampf rechnet nur nach dem BRS (Modell D, brs_kampf.gd); Leben der Gruppe im selben Anteil wie vorher, Gegner nach
## dem Bestiarium (daten/werte.json); true, sobald der Kampf eingerichtet ist (aufruf.gd liest es)
var brs := false
## 39: Schwierigkeit dieses Kampfes (werte.json „schwierigkeit“ „stufen“; leer: die Voreinstellung). Die Gegner bringen sie mit
## (regeln/schwierigkeit.gd trage, aufruf.gd aus der Lage, Zustand.schwierigkeit_stufe); sie bleibt bis zum Ende, auch für später gerufene Gegner
var schwierigkeit := ""

## 930.6 (DESIGN-GLUT.md, Bauplan 10 Stufe 1): Schalter des Kerbensystems (werte.json „kerbe“ „an“, Tests setzen ihn vor start); aus:
## der alte Kampf bis zur Abnahme. An: start, act, _auto_order gehen an den Regelkern kerbe.gd (gk); act nimmt ["KERBE", Plan]
var kerbe: bool = Kerbe.an() or test_kerbe
var gk: Variant = null

func brs_einrichten() -> void:
	assert(BrsKampf.an(), "870.5: daten/werte.json fehlt (tools/sim444/werte.json)")
	if brs:     # nur einmal umrechnen (start ruft es, manche Tests vorher)
		return
	brs = true
	for f in all:
		_brs_kaempfer(f)


func _brs_kaempfer(f: Fighter) -> void:
	if f.hero != null:
		f.b = BrsKampf.held(f.hero)     # 870.2: mit Kampfblatt „brs“ (aufruf.gd starte)
		var mx := BrsKampf.leben_held(f.b)
		f.hp = clampi(roundi(float(f.hp) * mx / maxf(1.0, f.max_hp)), 1 if f.hp > 0 else 0, mx)
		f.max_hp = mx
		_brs_handlungen(f)
	elif f.monster != null:
		f.b = BrsKampf.gegner(f.monster, monsters.get(String(f.monster.id), {}), schwierigkeit)
		assert(not f.b.is_empty(), "870.5: kein Gegner %s in werte.json" % String(f.monster.id))
		if f.b.is_empty():
			return
		_merkmal_ziehen(f)
		var mx := int(f.b.leben)
		f.hp = clampi(roundi(float(f.hp) * mx / maxf(1.0, f.max_hp)), 1 if f.hp > 0 else 0, mx)
		f.max_hp = mx


## 1488 (1411b A, Chef 16.11., 20:59; DESIGN-BRS.md „Merkmale je Exemplar“): Art des Gegners [f] (Begleiter nach ihrem Körper)
func merkmal_art(f: Fighter) -> String:
	if f.monster == null:
		return ""
	if f.monster.has("rudel"):
		return String(BrsKampf.w().get("merkmale", {}).get("rudel", {}).get(String(f.monster.rudel), {}).get("koerper", ""))
	return String(Brs.kennung(String(f.monster.get("id", ""))).get("art", ""))


## 1488: beim Kampfbeginn je Exemplar höchstens ein Merkmal ziehen (werte.json „merkmale“ „exemplar“: etwa die Hälfte gewöhnlich,
## Bosse fest, Ockerschleim ohne, kleine Gegner nur Lebensmerkmale); es bleibt den Kampf über und wirkt auf Leben, Angriff, Abwehr
## und Schaden in f.b. Eigene Würfel aus der Saat des Kampfs und der Kennung, damit die Würfe des Kampfs dieselben bleiben; vom Band
## (mars_golden) nie
func _merkmal_ziehen(f: Fighter) -> void:
	var E: Dictionary = BrsKampf.w().get("merkmale", {}).get("exemplar", {})
	if E.is_empty() or dice == null or dice.tape != null or bool(f.b.get("boss", false)):
		return
	var art := merkmal_art(f)
	var gruppe: Dictionary = {}
	for g: String in E.get("gruppen", {}):
		if art in E.gruppen[g].get("arten", []):
			gruppe = E.gruppen[g]
	if gruppe.is_empty():
		return
	var r := RandomNumberGenerator.new()
	r.seed = hash([dice.rng.seed, f.id, art])
	if r.randf() < float(E.get("gewoehnlich", 0.5)):
		return
	var namen: Array = (gruppe.merkmale as Dictionary).keys()
	namen.sort()
	var nm: String = namen[r.randi_range(0, namen.size() - 1)]
	var fak: Dictionary = gruppe.merkmale[nm]
	f.b["merkmal"] = nm
	f.b["merkmal_fak"] = fak
	for k: String in ["leben", "angriff", "abwehr", "schaden"]:
		if fak.has(k) and f.b.has(k):
			f.b[k] = float(f.b[k]) * float(fak[k])
	f.b["leben"] = maxi(1, roundi(float(f.b.leben)))


## 870.5: von den Klassenfähigkeiten bleiben nur die Zauber (bis zu ihrem Teil); dazu die Kampfhandlungen, die seine Fertigkeiten
## freigeben (werte.json „handlungen“: „alle“ oder Fertigkeit ab „ab“); Kraft schöpfen „je_kampf“ mal
func _brs_handlungen(f: Fighter) -> void:
	f.hero = (f.hero as Dictionary).duplicate()
	f.hero.skills = []     # 870.5: keine Klassenfähigkeiten und alten Zauber mehr
	f.uses.clear()
	_brs_zauber_kennen(f)
	var H: Dictionary = BrsKampf.w().get("handlungen", {})
	f.handlungen = []
	for id in HANDLUNG:
		var h = H.get(HANDLUNG[id])
		if not (h is Dictionary):
			continue
		var frei: bool = bool(h.get("alle", false)) or (h.get("fertigkeit") != null and int(f.b.fert.get(String(h.fertigkeit), 0)) >= int(h.get("ab", 0)))
		if frei:
			f.handlungen.append(id)
			if h.has("je_kampf"):
				f.uses[id] = int(h.je_kampf)
	for id in ZAUBER:
		if not skills.has(id):
			var zw: Dictionary = BrsKampf.w()["zauber"].get(ZAUBER[id], {})
			skills[id] = {"id": id, "de": ZAUBER_NAME[id][0], "en": ZAUBER_NAME[id][1], "cost": "SPELL_POINTS", "amount": int(zw.get("kosten", 0)),
				"cls": "", "level": 0}
	for id in HANDLUNG:
		if not skills.has(id):
			var cost := "PER_BATTLE" if id == "H_KRAFT" else "HANDLUNG"
			skills[id] = {"id": id, "de": HANDLUNG_NAME[id][0], "en": HANDLUNG_NAME[id][1], "cost": cost, "amount": 1, "cls": "", "level": 0}


## 870.5 (870a 5 A): Grundwert für Proben; Gegner ohne Grundwerte zählen mit „gegner_grundwert“ (werte.json „proben“)
func _proben() -> Dictionary:
	return BrsKampf.w().get("proben", {})


func _grundwert(f: Fighter, name: String) -> float:
	var P := _proben()
	var w = f.b.get("werte", {}) if name != "" else {}
	if w.has(name):
		return float(w[name])
	return float(P.get("gegner_grundwert", 5))


## Chance in Prozent: [f] mit [wert] gegen [g] mit [gegen] (leer: gegner_grundwert), Stufe dazu
## [begrenzt] false: ohne die Grenzen min/max (der Durchbruch begrenzt erst die Summe)
func _probe_chance(f: Fighter, wert: String, g: Fighter, gegen: String, bonus := 0.0, begrenzt := true) -> float:
	var P := _proben()
	var c := float(P.get("basis", 50)) + float(P.get("je_punkt", 5)) * (_grundwert(f, wert) - _grundwert(g, gegen)) \
			+ float(P.get("je_stufe", 5)) * float(int(f.b.get("stufe", 1)) - int(g.b.get("stufe", 1))) + bonus
	return clampf(c, float(P.get("min", 5)), float(P.get("max", 95))) if begrenzt else c


func _probe(f: Fighter, wert: String, g: Fighter, gegen: String, bonus := 0.0) -> bool:
	return dice.next_int(0, 100) < roundi(_probe_chance(f, wert, g, gegen, bonus))


func _staerkster_gegner(t: Fighter):
	var best = null
	for x in all:
		if x.side != t.side and x.standing() and (best == null or int(x.b.get("stufe", 1)) > int(best.b.get("stufe", 1))):
			best = x
	return best


## Reihenfolge (werte.json „proben“ „_initiative“); Zufall vom Würfel (0 bis Streuung), so spielt ein Band in Tests mit
func _initiative(f: Fighter, atemlos := false) -> int:
	var P := _proben()
	var n := float(P.get("je_punkt", 5)) * _grundwert(f, "gewandtheit") + float(P.get("je_stufe", 5)) * float(int(f.b.get("stufe", 1)))
	n += float(dice.next_int(0, int(P.get("initiative_streuung", 100))))
	if atemlos:
		n -= float(P.get("initiative_atemlos", 25))
	return roundi(n)


## 506 Untotenzähigkeit als Prozent (870.6: nach dem Schaden in Prozent seines vollen Lebens, werte.json „zustaende“ „untot_zaeh“)
func _zaeh_haelt(t: Fighter, dmg: int) -> bool:
	var z: Dictionary = _zw().get("untot_zaeh", {})
	var c := float(z.get("basis", 95)) - float(z.get("je_prozent", 1.1)) * 100.0 * float(dmg) / maxf(1.0, float(t.max_hp))
	return dice.next_int(0, 100) < clampi(roundi(c), 0, 100)


const METALL_RUESTUNG := ["Mittlere Rüstung", "Schwere Rüstung"]     # wie BrsHeld.metall
const METALL_SPERRT := ["Evokation", "Illusion", "Beschwörung"]

## 870.5: welche Zauber [f] kennt (Kampfblatt, sonst Herkunft; dazu jeder mit „ab“, den die Fertigkeit der Schule erreicht) und sein
## Mana (held mana_basis + mana_je_wille × Wille); das Mana der Welt kommt im selben Anteil herein (sp von sp_max), ohne Angabe voll
func _brs_zauber_kennen(f: Fighter) -> void:
	var W := BrsKampf.w()
	f.zauber = []
	# 870.4 (DESIGN-BRS.md 7, Entscheidung 80; [870.14.ding.metall], Fremdprüfung Homer 14:15): in mittlerer und schwerer
	# Rüstung (Metall) gehen Evokation, Illusion und Beschwörung nicht; Heil- und Schutzmagie auch in Metall
	var metall := String(f.b.get("ruestung", "keine")) in METALL_RUESTUNG
	for id in ZAUBER:
		var z: Dictionary = W["zauber"].get(ZAUBER[id], {})
		if z.is_empty():
			continue
		if metall and String(z.get("schule", "")) in METALL_SPERRT:
			continue
		var kennt: bool = ZAUBER[id] in f.b.get("zauber", []) or (z.has("ab") and int(f.b.fert.get(String(z.schule), 0)) >= int(z.ab))
		if kennt:
			f.zauber.append(id)
	var h: Dictionary = W["held"]
	f.max_sp = int(f.b.get("mana", 0)) if int(f.b.get("mana", 0)) > 0 else int(h.get("mana_basis", 10)) + int(h.get("mana_je_wille", 5)) * int(f.b.werte.get("wille", 0))     # 870.6: aus dem Kampfblatt (mit Mana der Ausrüstung)
	var alt_max := int(f.hero.get("sp_max", 0))
	f.mana_vorher = f.sp if alt_max > 0 else -1
	f.sp = clampi(roundi(float(f.max_sp) * f.sp / alt_max), 0, f.max_sp) if alt_max > 0 else f.max_sp


## 870.5: das Mana nach dem Kampf in der Rechnung der Welt (870.4: BrsHeld, dieselbe Zahl), im selben Anteil; ohne Angabe unverändert
static func sp_nach(f) -> int:
	var alt_max := int(f.hero.get("sp_max", 0)) if f.hero != null else 0
	if alt_max <= 0 or f.max_sp <= 0:
		return f.mana_vorher if f.mana_vorher >= 0 else f.sp
	return clampi(roundi(float(alt_max) * f.sp / f.max_sp), 0, alt_max)


## 870.5: das Volk nach dem BRS (Kampfblatt „volk“), sonst aus dem alten Blatt; Merkmale Steinblut, Letzter Atemzug, Wachsame Sinne (DESIGN-BRS.md 2)
const VOLK_ALT := {"HUMAN": "Mensch", "ELF": "Elf", "DWARF": "Zwerg", "HALFLING": "Hügelvolk", "HALF_ORC": "Orkblütiger"}

func _volk(f: Fighter) -> String:
	if f.hero == null:
		return ""
	if f.b is Dictionary and String(f.b.get("volk", "")) != "":
		return String(f.b.volk)
	var k = f.hero.get("brs")
	if k is Dictionary and String(k.get("volk", "")) != "":
		return String(k.volk)
	return String(VOLK_ALT.get(String(f.hero.get("race", "")), ""))


## Glückskind des Hügelvolks (werte.json „voelker“ „neue_wuerfe_je_kampf“; Chef 29.12., 08:54): so viele Fehlschläge hat der Held in
## diesem Kampf schon neu gewürfelt. Wie „relentless_used“ nur im Kampf: gespeichert wird mitten im Kampf nichts davon
var glueck_genutzt := {}


## Der Wurf von [f] ging mit [chance] fehl: ob er neu würfelt, nur der Held. Verbraucht das Glück und sagt es vor dem Schlag; den
## ersten Wurf zeigt das Bild nicht, darum gibt es nur eine Bewegung
func glueck_nimmt(f: Fighter, chance: float) -> bool:
	if chance <= 0.0 or f != lead():     # volle Deckung: da hilft kein neuer Wurf
		return false
	var genutzt := int(glueck_genutzt.get(f.id, 0))
	if genutzt >= int(BrsKampf.w()["erschaffung"]["voelker"].get(_volk(f), {}).get("neue_wuerfe_je_kampf", 0)):
		return false
	glueck_genutzt[f.id] = genutzt + 1
	var zauber: Variant = casting     # die Zeile trägt den Zauber nicht, sonst zeigte ihn das Bild schon hier
	casting = null
	_say(GLUECKSKIND[lang], f.id)
	casting = zauber
	return true


static func ziel_von(s: String) -> String:
	return HANDLUNG_ZIEL.get(s, ZAUBER_ZIEL.get(s, ""))


## 870.5: Werte einer Kampfhandlung (werte.json „handlungen“)
func _hw(id: String) -> Dictionary:
	return BrsKampf.w().get("handlungen", {}).get(HANDLUNG.get(id, ""), {})


## 870.5: die Handlung passt zu dem, was [f] in der Hand hat (Waffengruppe, Schild)
func _handlung_passt(f: Fighter, id: String) -> bool:
	var fert = _hw(id).get("fertigkeit")
	if fert == null:
		return true
	if fert == "Schild":
		return bool(f.b.get("schild", false)) and f.schild_in_hand()
	var w = f.weapon()
	return BrsKampf.waffe_held(f.b, w if w != null else f.hero.main, f.zweite()) == String(fert)


## 870.6: was früher in Würfeln rechnete (Zustände, Sammeln, Untotenzähigkeit, Schwächung, Sättigung), nach den Regelwerten
## (werte.json „zustaende“, A bis 444); der Maßstab der alten Trefferpunkte entfällt
func _zw() -> Dictionary:
	return BrsKampf.w().get("zustaende", {})


## Anteil [anteil] am vollen Leben von [t], gerundet, mindestens 1
func _anteil(t: Fighter, anteil: float) -> int:
	return maxi(1, roundi(float(t.max_hp) * anteil))


## A figure on a hero sheet; [second] the second weapon's sheet or null.
static func hero_fighter(id: String, side: String, place: Vector2i, sheet: Dictionary, hp: int, second, skill_table: Dictionary) -> Fighter:
	var f := Fighter.new()
	f.id = id
	f.side = side
	f.place = place
	f.hero = sheet
	f.max_hp = hp
	f.hp = hp
	f.second = second
	f.sp = int(sheet.sp)
	for s in skill_table.values():
		if s.id in sheet.skills and (s.cost == "PER_BATTLE" or s.cost == "PER_REST"):
			f.uses[s.id] = int(s.amount)
	return f


static func monster_fighter(id: String, place: Vector2i, m: Dictionary, hp: int) -> Fighter:
	var f := Fighter.new()
	f.id = id
	f.side = "FOES"
	f.place = place
	f.monster = m
	f.max_hp = hp
	f.hp = hp
	return f


func easy() -> bool:
	return easy_gap != null


func quick_harm() -> float:
	if easy_gap == null:
		return 1.0
	var k: Dictionary = BrsKampf.w()["kampf"]
	return 1.0 if easy_gap < float(k.get("leicht_halb_ab", 7)) else (0.5 if easy_gap < float(k.get("leicht_null_ab", 10)) else 0.0)


func fighters() -> Array:
	return all


# 279: a wording of [key] at random, never the one it had last time.
func pick(key: String) -> Array:
	var l: Array = TX[key]
	var i := 0
	if l.size() >= 2:
		var free := []
		for n in l.size():
			if not last_wording.has(key) or n != last_wording[key]:
				free.append(n)
		i = words.pick(free)
	last_wording[key] = i
	return l[i]


## 533: Wolf oder Grimmzahn (beide kämpfen als Rudel: Anspringen, Einkreisen, Wolfszeilen)
static func wolfig(m) -> bool:
	return m != null and String(m.id) in [WOLF, DIRE_WOLF]


## 535, 577: die Art, nach der die Regeln eine Figur behandeln: ihre id
static func art_of(m) -> String:
	return "" if m == null else String(m.id)


## 577: der Körper, dessen Modell und Bewegungen eine Figur trägt (ohne „koerper“ ihre id)
static func koerper_of(m) -> String:
	return "" if m == null else String(m.get("koerper", m.id))


static func hat_merkmal(m, merkmal: String) -> bool:
	return m != null and bool(Brs.kennung(art_of(m)).get(merkmal, false))


func wolf(f: Fighter, own: String, general: String) -> Array:
	return pick(own if wolfig(f.monster) else general)


static func fmt(t: Array, lang_i: int, args: Array) -> String:
	var s: String = t[lang_i]
	for i in args.size():
		s = s.replace("{%d}" % i, str(args[i]))
	return s


func _next_turn() -> void:
	if order[turn].side == "PARTY":     # 1589.2: ein Zug der Gruppe nach der Ansage einer Flucht
		for k: String in flucht_offen:
			if zuege > int(flucht_offen[k][0]):
				flucht_offen[k][1].erase(order[turn].id)
	zuege += 1
	order[turn].moved = false
	order[turn].ticked = false
	turn = (turn + 1) % order.size()


func standing_of(side: String) -> Array:
	return all.filter(func(f): return f.side == side and f.standing())


# 301: a blow announced on one who stepped out of reach goes to one in reach, with disadvantage.
func reaim() -> Array:
	var out := []
	for id in intents.keys():
		var plan: Array = intents[id]
		var intent: Dictionary = plan[0]
		var aimed: Array = plan[1]
		if intent.kind != "STRIKE" or intent.effect in NO_REAIM:
			continue
		var foe = find(id)
		if foe == null or not foe.standing():
			continue
		var r := targets(foe)
		if r.is_empty() or r.any(func(x): return x.id in aimed):
			continue
		if not aimed.any(func(a): return all.any(func(x): return x.id == a and x.standing())):
			continue
		var now: Fighter = r[0]
		intents[id] = [intent, [now.id]]
		aim_spot[id] = now.place
		retargeted[id] = true
		out.append([foe, now])
	return out


func current() -> Fighter:
	return order[turn]


func find(id: String):
	for f in all:
		if f.id == id:
			return f
	return null


func by_id(id: String) -> Fighter:
	return find(id)


## The standing figures in the order of turns, the one acting now first (72.10a.4).
func queue() -> Array:
	var folge := order
	var n := folge.size()
	var out := []
	for i in n:
		var f: Fighter = folge[(turn + i) % n]
		if f.standing():
			out.append(f.id)
	return out


## The abilities and spells [f] can use in this fight (72.10a.1).
func moves(f: Fighter) -> Array:
	if f.hero == null:
		return []
	var out := []
	out.append_array(f.zauber)     # 870.5
	for s in f.handlungen:
		if _handlung_passt(f, s):
			out.append(s)
	return out


## Why [f] cannot use [s] now ([de, en]), or null.
func blocked(f: Fighter, s: String):
	var sk: Dictionary = skills[s]
	if sk.cost == "SPELL_POINTS" and f.sp < int(sk.amount):
		return X.MSG72_NOSP
	if sk.cost == "PER_BATTLE" and f.uses.get(s, 0) <= 0:
		return X.MSG72_NOBATTLE
	if sk.cost == "PER_REST" and f.uses.get(s, 0) <= 0:
		return X.MSG72_NOREST
	if s == "Z_WUND" and wund_rest(f) <= 0:     # 1292 A
		return X.MSG72_NOBATTLE
	if s == "H_ZWEI" and f.wuerfe() >= 0 and f.wuerfe() < int(_hw(s).get("wuerfe", 2)):     # zu wenige Messer für zwei Würfe
		return X.MSG72_NOBATTLE
	if aim_at(f, s).is_empty():
		return X.MSG72_NOTARGET
	return null


## 1292 A (Chef 16.11., 11:49: „1292 A“; Rechnung klosterschueler_1292.py: ohne Grenze gewann der Klosterschüler jeden Kampf, auch
## wartend): Wundsegen höchstens werte.json zauber.Wundsegen.je_kampf mal je Kampf, das Gebet aus dem Ring (Heilung ohne Mana) zählt mit
static func wund_je_kampf() -> int:
	return int(BrsKampf.w()["zauber"]["Wundsegen"].get("je_kampf", 99))

func wund_rest(f: Fighter) -> int:
	return maxi(0, wund_je_kampf() - f.wund_genutzt)


func aim_at(f: Fighter, s: String) -> Array:
	if s == "H_HINTERHALT":     # 870.5: nur der erste eigene Schlag oder gegen einen Überraschten
		return targets(f).filter(func(x): return not f.geschlagen or surprised.has(x.id))
	if HANDLUNG_ZIEL.get(s) == "FOE":
		return targets(f)
	if (s == "Z_BANN" and f.bann_genutzt) or (s == "Z_HAUT" and f.haut_genutzt):     # einmal je Kampf
		return []
	# Chef 28.12.: was keine Wirkung hat, ist nicht wählbar. Volles Leben, der Zuschlag wartet schon, kein Gefährte daneben (_strike)
	if (s == "H_KRAFT" and f.hp >= f.max_hp) or ((s == "H_FINTE" or s == "H_RUHIG") and f.naechster > 0.0) \
			or (s == "H_SCHILDWALL" and not all.any(func(x: Fighter) -> bool: return x.side == f.side and x.standing() and x.place.x == f.place.x and absi(x.place.y - f.place.y) == 1)):
		return []
	if s == "Z_WUND":     # nur, wer nicht voll ist
		return all.filter(func(x): return x.side == f.side and x.standing() and x.hp < x.max_hp)
	match ziel_von(s):
		"FOE":
			if (s == "FEINT" or s == "ACTION_SURGE") and not _feints_past(f, s):
				return targets(f)
			return feinde(f)
		"ROW":
			return feinde(f)
		"SELF":
			return [f]
		"ALLY":
			return all.filter(func(x): return x.side == f.side and x.standing())
	return []


func _feints_past(f: Fighter, s: String) -> bool:
	return s == "FEINT" and _covers(f)


func _covers(f: Fighter) -> bool:
	return f.place.x == BACK and all.any(func(x): return x.side == f.side and x.standing() and x.place.x == FRONT)


## The announced blows [f] can draw onto himself by covering (72.10a.9).
func guardable(f: Fighter) -> Array:
	if f.hero == null or String(f.hero.get("cls", "")) != "FIGHTER" or f.place.x != FRONT or not f.standing():     # 870.4: der Held nach BRS hat keine Klasse
		return []
	var out := []
	for id in intents:
		if intents[id][1].any(func(a): return a != f.id):
			out.append(id)
	return out


## Was sich trinken lässt (Heiltränke, Kräutertrank; tabellen.json „kind“ POTION); 532: Wurfmittel wirft man (935).
func drinkable() -> Array:
	return potions.keys().filter(func(k): return potions[k] > 0 and String(items.get(k, {}).get("kind", "POTION")) == "POTION" \
			and (not (bool(items.get(k, {}).get("licht", false)) or not _trank_dauer(k).is_empty()) or all.any(func(t): return t.side == "PARTY" and t.standing() and drink_helps(k, t))))     # Leuchtfunke nur, solange keiner brennt; 2.3c: Steinhaut, Berserkertrank nur, solange sie nicht wirken


## 532, 935: die Tasche im Kampf, alles, was sich jetzt benutzen lässt (trinken, werfen)
func bag() -> Array:
	return drinkable() + throwable()


## 935 (alt Battle.useItem BOMB): Wurfmittel (tabellen.json „kind“ BOMB), die jetzt ein Ziel haben
func throwable() -> Array:
	return potions.keys().filter(func(k): return potions[k] > 0 and String(items.get(k, {}).get("kind", "")) == "BOMB" \
			and not throw_targets(k).is_empty())


## 935: wen ein Wurf erreicht: jeden stehenden Gegner, Weihwasser nur Untote (alt Battle.blockedItem NOT_UNDEAD; werte.json
## „kampftraenke“ „nur_untote“)
func throw_targets(item: String) -> Array:
	var d: Dictionary = BrsKampf.w().get("kampftraenke", {}).get(String(items.get(item, {}).get("brs", "")), {})
	return all.filter(func(x): return x.side != "PARTY" and x.standing() and x.monster != null \
			and (not bool(d.get("nur_untote", false)) or bool(x.monster.get("undead", false))))


## 532 (alt Battle.blockedItem ALREADY_FULL): ob [item] [t] etwas bringt: Leben fehlt, oder der Kräutertrank hat Zustände zu
## heilen (der Rausch bleibt)
func drink_helps(item: String, t: Fighter) -> bool:
	if bool(items.get(item, {}).get("licht", false)):     # Leuchtfunke: nur der Held, nur ohne brennenden Funken (wie menue.gd sparkAlready)
		return t.id == "hero" and t == current() and t.hero != null and not bool(t.hero.get("funke", false))     # nur selbst (sparkDrunk „Du trinkst“)
	if not _trank_dauer(item).is_empty():     # 2.3c: nur wer am Zug ist („deine Haut“, „schlägst du“), nicht doppelt (sim.py)
		return t == current() and not t.trank.has(String(items[item].brs))
	return t.hp < t.max_hp or (bool(items.get(item, {}).get("cures", false)) and t.status.keys().any(func(k): return k != "DRUNK"))


# 72.13: heal a friend below half, else a cantrip, else the weapon.
func _auto_order(f: Fighter) -> Array:
	leere_ablegen(f)
	if kerbe and gk != null:     # 930.6: Vorschlag der Bedienung (DESIGN-GLUT.md 7.1, 7.6)
		var plan: Dictionary = gk.vorschlag(f)
		if bool(plan.get("wechsel", false)) and gk.kann_wechseln(f):     # Stoß (Chef 29.12.): zu nah und kein Platz zum Zurückweichen
			return ["draw"]
		return ["KERBE", plan]
	var friend = null
	for x in all:
		if x.side == f.side and x.standing() and x.hp * 2 < x.max_hp:
			if friend == null or float(x.hp) / x.max_hp < float(friend.hp) / friend.max_hp:
				friend = x
	var can := moves(f)
	var kraft := _hw("H_KRAFT")
	if "H_KRAFT" in can and blocked(f, "H_KRAFT") == null and f.hp < f.max_hp * float(kraft.get("unter", 0.5)):     # 870.5
		return ["use", "H_KRAFT", f.id]
	if friend != null and "Z_WUND" in can and blocked(f, "Z_WUND") == null and friend in aim_at(f, "Z_WUND"):
		return ["use", "Z_WUND", friend.id]
	var foes := feinde(f)
	# 705a B (Chef 11.11., 09:42): gegen Wölfe geht der Autopilot auf den vollen Lohn wie ein umsichtiger Spieler: kein Feuer (es
	# verjagt das Rudel samt Beute und Erfahrung, 870c 3 A), nur in Not (unter halbem Leben) das sichere Mittel
	var scheu := f.hp * 2 >= f.max_hp and foes.any(func(x): return x.monster != null and art_of(x.monster) == WOLF)
	# 705 (Sokrates 10.11., 11:47, Chef „829 A, ein Zauberer zaubert“): ein Flächenzauber auf eine Reihe mit zwei stehenden Gegnern,
	# mit derselben Rücklage für Wundsegen
	for c in ["Z_GLUT", "Z_FAECHER"]:
		if c in can and blocked(f, c) == null and not (scheu and _feuer(c)) \
				and (f.b.is_empty() or not "Z_WUND" in can or (int(f.sp) - int(skills[c].amount)) * 2 >= f.max_sp):
			var reihe = _reihe_fuer(c, foes)
			if reihe != null:
				return ["use", c, reihe.id]
	var cantrip = null
	for c in ["Z_FUNKEN", "Z_ARKAN", "Z_GLEISS"]:     # 870.5: solange das Mana reicht
		if c in can and blocked(f, c) == null and not (scheu and _feuer(c)):
			cantrip = c
			break
	if cantrip != null and not foes.is_empty():
		var ziel = _anfuehrer(foes)     # 705: fällt der Anführer, flieht sein Gefolge (399.2a); in Not treibt Feuer auf ihn das Rudel fort
		if ziel == null:
			ziel = _min_hp(foes)
		# 705 (Sokrates 10.11., 23:16, wie 444 Teil 6): ein Zauber nur, wenn er mehr bringt als die Waffe, und das Mana für die Heilung bleibt
		var bleibt: int = int(f.sp) - int(skills[cantrip].amount)
		var heil_vorrat: bool = f.b.is_empty() or not "Z_WUND" in can or bleibt * 2 >= f.max_sp     # die Hälfte bleibt für Wundsegen
		var w_ziel = _min_hp(targets(f))
		if f.b.is_empty() or (heil_vorrat and (w_ziel == null or _erwartet_zauber(f, ziel, cantrip) > _erwartet_waffe(f, w_ziel))):
			return ["use", cantrip, ziel.id]
	if can_draw(f) and f.place.x == FRONT and f.weapon() != null and f.weapon().ranged and f.spare() != null and not f.spare().ranged:
		return ["draw"]
	var t = _anfuehrer(targets(f))     # 705: wie beim Zauber zuerst der Anführer
	if t == null:
		t = _min_hp(targets(f))
	return ["attack", t.id] if t != null else ["wait"]


## 705: ob Zauber [c] Feuer ist (werte.json „zauber“ „typ“); ohne BRS nach dem alten Zauber (Funkenpfeil, Flammenfächer, Glutkugel)
func _feuer(c: String) -> bool:
	if BrsKampf.an():
		return _typ(BrsKampf.w()["zauber"].get(ZAUBER.get(c, ""), {})) == "feuer"
	return c in ["Z_FUNKEN", "Z_FAECHER", "Z_GLUT", "Z_STRAHLEN"]


## 705: ein Gegner in der Reihe, die Zauber [c] mit mindestens zwei stehenden Gegnern trifft (Flammenfächer die vordere, solange dort
## einer steht, wie use; Glutkugel die vollere), sonst null
func _reihe_fuer(c: String, foes: Array):
	var reihen: Array = [FRONT] if c == "Z_FAECHER" and foes.any(func(x): return x.place.x == FRONT) else [FRONT, BACK]
	var best = null
	var n_best := 1
	for r in reihen:
		var in_reihe := foes.filter(func(x): return x.place.x == r)
		if in_reihe.size() > n_best:
			n_best = in_reihe.size()
			best = _min_hp(in_reihe)
	return best


## 705: der Anführer unter [list], dem noch ein Stehender folgt (Leitwolf mit Jungwölfen), sonst null
func _anfuehrer(list: Array):
	for x in list:
		if x.follows == "" and all.any(func(y): return y.side == x.side and y.standing() and y.follows == x.id):
			return x
	return null


## 705: erwarteter Schaden je Zug nach dem BRS (Trefferchance × Schaden nach Fertigkeit und Schwäche, minus Rüstung), ohne Würfel
func _erwartet_zauber(f: Fighter, t: Fighter, id: String) -> float:
	var z: Dictionary = BrsKampf.w()["zauber"][ZAUBER[id]]
	var fert := float(f.b.fert.get(String(z["schule"]), 0))
	var grund := (float(z["schaden"]) + float(f.b.werte.get(BrsKampf.zauber_grundwert(String(z["schule"])), 0))) * (1.0 + fert / 100.0) * _zauber_faktor(f)     # 952 D
	var schw := float(t.b.get("schwaeche", {}).get(_typ(z), 1.0))
	return BrsKampf.Brs.trefferchance(fert, float(t.b.abwehr)) * maxf(0.0, grund * schw - float(t.b.ruestung))


## 870.6: Zauberschaden der Zusatzeigenschaften (Prozent) als Faktor
func _zauber_faktor(f: Fighter) -> float:
	return 1.0 + float(f.b.get("zusatz", {}).get("zauber", 0)) / 100.0


## 904 (sim444_870, Zauberlehrling gegen Grak und Grimmzahn): Arkanpfeil hat in werte.json „typ“: null (ohne Schadensart);
## String(null) brach _auto_order ab, der Autopilot nahm dann die Waffe
func _typ(d: Dictionary) -> String:
	var x = d.get("typ")
	return "" if x == null else String(x)


func _erwartet_waffe(f: Fighter, t: Fighter) -> float:
	var W := BrsKampf.w()
	var w = f.weapon()
	var gruppe := BrsKampf.waffe_held(f.b, w if w != null else f.hero.main, f.zweite())
	var wd: Dictionary = W["waffen"].get(gruppe, W["waffen"]["Faustkampf"])
	var gw = wd.get("grundwert")
	var fert := float(f.b.fert.get(gruppe, 0))
	var grund := (float(wd["schaden"]) + (float(f.b.werte.get(gw, 0)) if gw != null else 0.0)) * (1.0 + fert / 100.0) * f.naechster_schaden     # K1-017
	var schw := float(t.b.get("schwaeche", {}).get(_typ(wd), 1.0))
	return BrsKampf.Brs.trefferchance(fert, float(t.b.abwehr), f.naechster) * maxf(0.0, grund * schw - float(t.b.ruestung))


func _min_hp(list: Array):
	var best = null
	for x in list:
		if best == null or x.hp < best.hp:
			best = x
	return best


## 870.5: wen [f] überhaupt treffen kann: die stehenden Gegner ohne Grimmzahns Leibwache (Fighter.angreifbar)
func feinde(f: Fighter) -> Array:
	return all.filter(func(x): return x.side != f.side and x.standing() and x.angreifbar())


## Whom [f] can strike. 1589.6 (Chef 29.11., 17:50; DESIGN-GEGNER.md 1, 3): im Kampf keine Reihe, die Arena entscheidet (wer frei
## steht, Fernkampf alle; Arena.erreichbar). arena_an false: alte Wahl, Nahkampf nur vordere Reihe, solange dort einer steht (72.11).
func targets(f: Fighter) -> Array:
	if arena_an:
		return Arena.erreichbar(self, f)
	var other := feinde(f)
	if f.ranged():
		return other
	var front := other.filter(func(x): return x.place.x == FRONT)
	return front if not front.is_empty() else other


func lead() -> Fighter:
	for f in all:
		if f.side == "PARTY":
			return f
	return null


## Why the autopilot cannot run now ([de, en]), or null (72p.1).
func autopilot_blocked(hp = null):
	var l := lead()
	var h: int = l.hp if hp == null else int(hp)
	if all.any(func(x): return x.side == "FOES" and x.boss()):
		return ["Nicht gegen Bosse.", "Not against bosses."]
	if h * 3 < l.max_hp:
		return ["Unter einem Drittel seines Lebens.", "Below a third of its Life."]
	# R1 (Chef 08.12., 16:24, docs/regeln/raum-flucht.md): mit Kerben sperrt eine angesagte starke Absicht nicht, nur Boss und Leben
	if not kerbe and not easy() and intents.values().any(func(p): return p[0].strong):
		return ["Starke Absicht angekündigt.", "Strong intent announced."]
	return null


## 1275 (DESIGN-GLUT Regel 5, 10): im Kerbensystem kostet der Platztausch den freien Schritt, die Waffe wechselt einmal je Zug frei;
## beides beendet den Zug nicht (kerbe.gd tausch_vorweg, waffe_vorweg)
func can_swap(f: Fighter) -> bool:
	if kerbe and gk != null and not f.gl.is_empty():
		return gk.kann_tauschen(f)
	return not f.moved


func can_draw(f: Fighter) -> bool:
	if kerbe and gk != null and not f.gl.is_empty():
		return gk.kann_wechseln(f)
	return not f.moved and f.kann_ziehen()


func _piloted(f: Fighter) -> bool:
	return autopilot and f == lead()


## An automatic party turn is up, so the screen plays on (241.1).
func pilot_next() -> bool:
	var c := current()
	return outcome == "ONGOING" and c.standing() and (_piloted(c) or (c.side == "PARTY" and c.auto))


func set_autopilot(on: bool, hp = null) -> bool:
	autopilot = on and autopilot_blocked(hp) == null
	return autopilot


## K1-166: was die Gegner für die neue Runde vorhaben, steht fest, wenn die Gruppe wählt. Trug es noch keine Meldung, zeigte das Bild die
## Ansage von vorher („Hieb“ statt „Schwerer Hieb“); dann geht es mit einem Stichwort ohne Zeile an das Bild
var _ansagen_gezeigt: Variant = null

func _take_log() -> Array:
	if kerbe and outcome == "ONGOING" and listener.is_valid() and not quick_run and _ansagen_gezeigt != intents:
		_say("", null, null, 0, null, false, false, "KERBE_ANSAGE")
	var out := _log
	_log = []
	return out


## Plays the party figure's [o] (["attack", id], ["swap", Vector2i, draw], ["draw"], ["wait"], ["guard"],
## ["use", skill, target or null], ["drink", item, target], ["arrow", kind],
## ["nebenhand", uid]), then on until a party figure must choose again.
## [react] func(Fighter, intent) -> reaction gives the ring for a party figure hit by an intent.
func act(o: Array, react: Callable = Callable()) -> Array:
	assert(outcome == "ONGOING")
	var f := current()
	assert(f.side == "PARTY" and f.standing())
	chosen = true
	leere_ablegen(f)
	pfeil_ansagen(f)
	if f.wechsel_sagen:
		f.wechsel_sagen = false
		_say(fmt(X.MSG72_DRAWS, lang, [f.name(lang), f.weapon()[["de", "en"][lang]]]), f.id)
	if kerbe and o[0] == "drink":     # 1266 (Regel 10): Trank aus der Tasche, der Zug geht weiter (kerbe.gd trank_vorweg)
		gk.trank_vorweg(f, String(o[1]), by_id(String(o[2])) if o.size() > 2 and o[2] != null else f)
		return _take_log()
	if kerbe and o[0] == "arrow":     # K1-135: Pfeilart wechseln, der Zug geht weiter (kerbe.gd pfeil_vorweg)
		gk.pfeil_vorweg(f, String(o[1]))
		return _take_log()
	if kerbe and o[0] == "nebenhand":     # K1-165: Stück [uid] aus dem Beutel in die Nebenhand, der Zug geht weiter (kerbe.gd nebenhand_vorweg)
		gk.nebenhand_vorweg(f, int(o[1]))
		return _take_log()
	if kerbe and (o[0] == "swap" or o[0] == "draw"):     # 1275 (Regel 5, 10): Platztausch und Waffe wechseln, der Zug geht weiter
		if o[0] == "swap":
			gk.tausch_vorweg(f, o[1], o.size() > 2 and bool(o[2]))
		else:
			gk.waffe_vorweg(f)
		return _take_log()
	if kerbe:     # 930.6: ["KERBE", Plan] (kerbe.gd held_zug); die Befehle des alten Kampfs übersetzt kerbe.gd plan_aus
		gk.handeln(f, o[1] if o[0] == "KERBE" else gk.plan_aus(f, o))
		return _take_log()
	_perform(f, o)
	if o[0] == "swap" or o[0] == "draw":
		f.moved = true
	else:
		_advance(react)
	return _take_log()


func proceed(react: Callable = Callable()) -> Array:
	assert(outcome == "ONGOING")
	if kerbe:     # 930.6: der Regelkern hält an jeder Wahl der Gruppe; Autopilot und Söldner spielen den Vorschlag
		# Chef 16.12., 08:37 „113 A“ (docs/regeln/kerben.md 6): Held Auto hält bei wenig Leben an, wie _skip_to_choice ohne Kerben
		if autopilot and _piloted(current()) and autopilot_blocked() != null:
			autopilot = false
			_say(X.MSG72_AUTOPILOTSTOPS[lang])
			return _take_log()
		if pilot_next():
			return act(_auto_order(current()), react)
		return _take_log()
	_skip_to_choice(react)
	return _take_log()


## 272 (test mode only): ends the fight at once.
func test_end(win: bool) -> Array:
	chosen = true
	if win:
		for f in all.filter(func(x): return x.side == "FOES" and x.standing()):
			f.hp = 0
			intents.erase(f.id)
			_say(fmt(wolf(f, "MSG279_WOLFFALLS", "MSG72_FALLS"), lang, [f.name(lang)]), null, f.id, 0, null, false, false, "FOE_FALLS")
		outcome = "WON"
	else:
		var h: Fighter = all[0]
		h.hp = 0
		_say(fmt(pick("MSG72_HEROFALLS"), lang, [h.name(lang)]), null, h.id, 0, null, false, false, "HERO_FALLS")
		outcome = "LOST"
	return _take_log()


## 296.2 (Test 89.2 b): a hero with no life points left never goes into a fight; the world asks before it starts one.
static func can_fight(party: Array) -> bool:
	return not party.is_empty() and party[0].hp > 0


func start(react: Callable = Callable(), verjagen := false) -> Array:
	# never play a fight without its hero: the foes would wait for a target forever (the old game ran out of memory)
	if not lead().standing():
		started = true
		outcome = "LOST"
		return _take_log()
	if verjagen and spaeher_zum_verjagen() != null:
		_eroeffnungssatz()
		_einschuechtern()
		if outcome != "ONGOING":
			started = true
			return _take_log()
	if kerbe:     # 930.6
		gk = Kerbe.new(self)
		gk.beginnen(react)
		return _take_log()
	_opening()
	_skip_to_choice(react)
	return _take_log()


func _opening() -> void:
	_eroeffnung_zeilen()
	_smoke_bundle()
	_cow()
	eroeffnung = true
	for foe in intents.keys():
		_say_announce(by_id(foe))
	eroeffnung = false


## K1-158: wer anfängt und warum, einmal je Kampf ganz oben im Bericht; nur, wenn Grund und Eröffnung zusammenpassen
func _eroeffnungssatz() -> void:
	var satz: Array = EROEFFNUNG.get("HINTERHALT" if opening == "AMBUSHED" else eroeffnung_grund, [])
	if _eroeffnung_gesagt or satz.is_empty() or satz[0] != opening:
		return
	_eroeffnung_gesagt = true
	_say(satz[1][lang])


## Beginn in beiden Wegen (_opening, kerbe.gd beginnen): Leben zu Kampfbeginn (1567), Zeilen „außer Atem“ und „gut gestärkt“
func _eroeffnung_zeilen() -> void:
	started = true
	_eroeffnungssatz()
	for p in all:
		if p.side == "PARTY":
			hp_start[p.id] = p.hp
	if winded:
		_say(fmt(X.MSG72_WINDED, lang, [lead().name(lang)]))
	if fed:
		_say(fmt(MSG399_FED, lang, [lead().name(lang)]))


## D4.1 (Battle.smokeBundle): the hero throws Morwen's smoke bundle as soon as Krogg shows up, by itself, before an ambush too.
func _smoke_bundle() -> void:
	if smoke <= 0 or not foes_of_kind(KROGG):
		return
	smoke -= 1
	smoke_thrown = true
	casting = "BOMB_SMOKE"     # 1222: am Kampfort fliegt das Bündel und platzt an Krogg (zauber.gd _smoke_bundle)
	_say(fmt(THROWS, lang, [lead().name(lang), SMOKE_BUNDLE[lang]]), lead().id, foes_of_kind(KROGG)[0].id, 0, null, false, false, "THROW")
	casting = null


## 1222: geht der nächste Schlag von [foe] in Morwens Rauch fehl (Krogg, Bündel geworfen, Rauch noch nicht verbraucht)?
func _verraucht(foe: Fighter) -> bool:
	return foe.monster != null and str(foe.monster.id) == KROGG and smoke_thrown and not smoke_spent


func foes_of_kind(id: String) -> Array:
	return fighters().filter(func(f): return f.side == "FOES" and f.monster != null and str(f.monster.id) == id)


## 841 (807 A, 807a A; STORY-K1-FERTIGKEITEN.md „Einschüchtern: Goblin-Späher“): zu Kampfbeginn steht neben „Kämpfen“ die Wahl,
## den Späher zu verjagen, wenn unter den Gegnern ein Goblin-Späher ist, nie gegen Krogg, Grak. Der erste stehende Späher, sonst null.
func spaeher_zum_verjagen():
	if started or outcome != "ONGOING" or not foes_of_kind(KROGG).is_empty() or not foes_of_kind(GRAK).is_empty():
		return null
	for f in all:
		if f.side == "FOES" and f.standing() and f.monster != null and str(f.monster.id) == SCOUT and not f.called_in:
			return f
	return null


## 841, 1084 (1051 A): Chance in Prozent wie alle Proben ohne Grundwert (werte.json „proben“ „_ohne_grundwert“): einschuechtern_basis
## + einschuechtern_je_punkt × Einschüchtern + je_stufe × (eigene Stufe − Stufe des Spähers), begrenzt auf min bis max
func einschuechtern_chance(h: Fighter, s: Fighter) -> float:
	var P := _proben()
	var c := float(P.get("einschuechtern_basis", 30)) + float(P.get("einschuechtern_je_punkt", 0.6)) * float(h.b.get("fert", {}).get("Einschüchtern", 0)) \
			+ float(P.get("je_stufe", 5)) * float(int(h.b.get("stufe", 1)) - int(s.b.get("stufe", 1)))
	return clampf(c, float(P.get("min", 5)), float(P.get("max", 95)))


## 841: gelingt es, flieht der Späher (Erfahrung wie für einen Sieg über ihn, lohn.gd zählt ihn mit; keine Beute von ihm); war er allein,
## ist der Kampf gewonnen, sonst beginnt er ohne ihn. Misslingt es, beginnt der Kampf mit allen. Der Versuch übt Einschüchtern
## (Kampfuebung hört „INTIMIDATE“), gelungen oder nicht.
const MSG841_JA := [["Der Späher starrt dich an. Dann reißt er aus und ist fort.", "The scout stares at you. Then he bolts and is gone."],     # [807.spaeher.ja]
	["Der Späher weicht zurück, Schritt um Schritt, und rennt.", "The scout backs away, step by step, and runs."],
	["Ein Blick in dein Gesicht genügt. Der Späher lässt den Bogen sinken und flieht.", "One look at your face is enough. The scout lowers his bow and flees."]]
const MSG841_NEIN := [["Der Späher bleckt die Zähne. Er bleibt.", "The scout bares his teeth. He stays."],     # [807.spaeher.nein]
	["Ein kehliges Lachen. Der Goblin legt einen Pfeil auf.", "A throaty laugh. The goblin nocks an arrow."],
	["Er duckt sich, aber er flieht nicht.", "He crouches, but he doesn't run."]]
func _einschuechtern() -> void:
	var h := lead()
	var s = spaeher_zum_verjagen()
	var gelingt: bool = dice.next_int(0, 100) < roundi(einschuechtern_chance(h, s))
	_say("", h.id, s.id, 0, null, false, false, "INTIMIDATE")
	if not gelingt:
		_say(words.pick(MSG841_NEIN)[lang], s.id, h.id)
		return
	s.fled = true
	s.verjagt = true
	intents.erase(s.id)
	_say(words.pick(MSG841_JA)[lang], null, s.id, 0, null, false, false, "FOE_FLEES")
	if not all.any(func(x): return x.side == "FOES" and x.standing()):
		outcome = "WON"


## 534 (alt Battle.init, Perks.cowChance): wer Charisma hat, schüchtert zu Kampfbeginn einen gewöhnlichen Gegner ein (8 % je
## Punkt), der dann seinen ersten Zug verliert; nie im Hinterhalt, nie einen Boss. Alt gab es einen Gegner, hier den ersten im Zug.
func _cow() -> void:
	var h := lead()
	var cow := COW_PER_CHA * maxi(0, int(h.hero.get("cha", 0))) if h.hero != null else 0.0
	if opening == "AMBUSHED" or cow <= 0.0:
		return
	var foe = null
	for f in order:
		if f.side == "FOES" and f.standing() and not f.boss() and not surprised.has(f.id):
			foe = f
			break
	if foe != null and dice.chance(cow):
		surprised[foe.id] = true
		_say(fmt(MSG534_COWED, lang, [foe.name(lang), h.name(lang)]), foe.id, h.id)


## 259: plays a light fight through in one go. Returns {lost, stopped, events}.
## [react]: der Ring, wenn Schnell anhält und der Held übernimmt (im Kerbenweg behält der Regelkern ihn, kerbe.gd react)
func quick(react: Callable = Callable()) -> Dictionary:
	assert(easy() and outcome == "ONGOING")
	var party := all.filter(func(x): return x.side == "PARTY")
	var before := {}
	var was_auto := {}
	for p in party:
		before[p.id] = p.hp
		was_auto[p.id] = p.auto
	var events := []
	quick_run = true
	var good := func(_t, _i): return GOOD
	if kerbe and not started:     # Chef 15.12., 11:17 „57, ja, unbedingt“: auch mit Kerben, Beginn wie Mars.start (kerbe.gd beginnen)
		gk = Kerbe.new(self)
		gk.beginnen(react)     # die Gruppe spielt mit der Automatik, ihr Ring ist dabei „gut“ (kerbe.gd, R1)
	elif not started:
		_opening()
	chosen = true
	autopilot = autopilot_blocked() == null
	for i in range(1, party.size()):
		party[i].auto = true
	while outcome == "ONGOING" and autopilot:
		if kerbe:     # der Regelkern hält an jeder Wahl der Gruppe (proceed): Automatik und Gefährten spielen den Vorschlag
			if autopilot_blocked() != null:     # wie _skip_to_choice: unter einem Drittel Leben hält er an
				autopilot = false
				_say(X.MSG72_AUTOPILOTSTOPS[lang])
			elif pilot_next():
				events += act(_auto_order(current()), good)
				continue
			else:
				break
		else:
			_skip_to_choice(good)
		events += _log
		_log = []
	quick_run = false
	for p in party:
		p.auto = was_auto[p.id]
	events += _log
	_log = []
	var stopped := outcome == "ONGOING"
	autopilot = false
	# 1567 (Chef 17.11., 14:54, Build 296: „Alrik –0 Leben“, Leiste 97/109): seit „Schnell ›“ auch mitten im Kampf geht (785.10)
	# zählt der Verlust ab Kampfbeginn, nicht erst ab dem Knopf (alt Skirmish.kt quick nur zu Beginn, dort gleich)
	var lost := {}
	for p in party:
		lost[p.id] = int(hp_start.get(p.id, before[p.id])) - p.hp
	return {"lost": lost, "stopped": stopped, "events": events}


func _advance(react: Callable) -> void:
	_next_turn()
	_skip_to_choice(react)


func _skip_to_choice(react: Callable) -> void:
	while outcome == "ONGOING":
		var f := current()
		if not f.standing():
			_next_turn()
		elif statuses and not f.ticked and (not f.status.is_empty() or f.stun_guard > 0):
			# 296.2: poison, burning and bleeding hurt at the start of the turn, a stun costs it
			f.ticked = true
			if _tick(f):
				_next_turn()
		elif f.held:
			f.held = false
			if f.prone and anspringen == "handeln":
				_say(fmt(pick("MSG702_AUF" if sturz_zwischentext else "MSG702_RISES"), lang, [f.name(lang)]), f.id, null, 0, null, false, false, "RISES")
				f.prone = false
				f.moved = true
				continue
			_say(fmt(pick(("MSG547_AUF" if sturz_zwischentext else "MSG279_RISES") if f.prone else "MSG130_LOSES"), lang, [f.name(lang)]), f.id, null, 0, null, false, false, "RISES" if f.prone else "")
			f.prone = false
			_next_turn()
		elif f.side == "FOES" and surprised.has(f.id):
			surprised.erase(f.id)
			_say(fmt(MSG296_STILLSURPRISED, lang, [f.name(lang)]), f.id)
			_next_turn()
		elif f.side == "FOES":
			_foe_turn(f, react)
			_next_turn()
		elif autopilot and autopilot_blocked() != null:
			autopilot = false
			_say(X.MSG72_AUTOPILOTSTOPS[lang])
			return
		elif (_piloted(f) or f.auto) and not _log.is_empty():
			return
		elif _piloted(f) or f.auto:
			var o := _auto_order(f)
			_perform(f, o)
			if o[0] == "draw" and outcome == "ONGOING":
				f.moved = true
				_perform(f, _auto_order(f))
			_next_turn()
		else:
			return


var haltung_bleibt := false


func _perform(f: Fighter, o: Array) -> void:
	f.waited = o[0] == "wait"
	f.cover_from = []
	if not haltung_bleibt:     # der Tausch vorweg im Kerbenweg ist kein eigener Zug (kerbe.gd tausch_vorweg, handeln)
		_haltungen_enden(f)
	if not (kerbe and gk != null):     # 2.3c: ohne Kerben beginnt der Zug hier (mit Kerben: kerbe.gd zug_beginnen)
		_traenke_zaehlen(f)
	match o[0]:
		"wait":
			_say(fmt(pick("MSG72_WAITS"), lang, [f.name(lang)]), f.id)
		"guard":
			var drawn := guardable(f)
			assert(not drawn.is_empty())
			f.cover_from = drawn.duplicate()
			for id in drawn:
				intents[id] = [intents[id][0], [f.id]]
				aim_spot[id] = f.place
			_say(fmt(X.MSG72_COVERS, lang, [f.name(lang)]), f.id)
		"swap":
			var to: Vector2i = o[1]
			assert(not f.moved and to != f.place)
			var mit: Fighter = null
			for x in all:
				if x.side == f.side and x.place == to and x != f:
					x.place = f.place
					mit = x
					break
			f.place = to
			if _ebene_an():     # 2188.4 Teil 2: der Tausch tauscht die Punkte der Ebene; auf einen leeren Platz an dessen Startpunkt
				var pf: Variant = arena_punkte.get(f.id, null)
				if mit != null and pf != null and arena_punkte.has(mit.id):
					punkte_setzen({f.id: arena_punkte[mit.id], mit.id: pf})
				else:
					var ohne := arena_punkte.duplicate()
					ohne.erase(f.id)
					arena_punkte = ohne
				_ebene().tausch()     # 2.3 (Chef 09.12., 17:56): die Ebene liest die getauschten Punkte sofort
			var aimed_anew := reaim()
			_say(fmt(pick("MSG72_SWAPS"), lang, [f.name(lang)]), f.id)
			for pair in aimed_anew:
				_say(fmt(pick("MSG301_REAIMS"), lang, [pair[0].name(lang), pair[1].name(lang)]), pair[0].id, pair[1].id)
			if o.size() > 2 and o[2]:
				_draw(f)
		"draw":
			assert(can_draw(f))
			_draw(f)
		"attack":
			var t := by_id(o[1])
			assert(t in targets(f))
			_attack_action(f, t)
		"use":
			assert(blocked(f, o[1]) == null)
			var t = by_id(o[2]) if o.size() > 2 and o[2] != null else null
			_use_skill(f, o[1], t)
		"drink":
			_drink(f, o[1], by_id(o[2]))
		"throw":
			_throw(f, o[1], by_id(o[2]))
		"flee":
			_flee(f)


## 870.5: Haltungen und Griff halten bis zum eigenen nächsten Zug; Beistand zählt die eigenen Züge (auch im Kerbenweg, kerbe.gd handeln)
func _haltungen_enden(f: Fighter) -> void:
	if f.beistand > 0:
		f.beistand -= 1
	f.abstand = false
	f.schildwall = false
	for x in all:
		if x.gegriffen_von == f.id:
			x.gegriffen_von = ""


func _again(f: Fighter, t: Fighter, weapon: bool):
	if t.standing():
		return t
	var l := targets(f) if weapon else feinde(f)
	return l[0] if not l.is_empty() else null


func _use_skill(f: Fighter, s: String, t) -> void:
	var sk: Dictionary = skills[s]
	match sk.cost:
		"SPELL_POINTS":
			f.sp -= int(sk.amount)
		"PER_BATTLE", "PER_REST":
			f.uses[s] = f.uses[s] - 1
	var spell: bool = sk.cost == "SPELL_POINTS" or sk.cost == "NONE"     # Kampfhandlungen (870.5): „setzt … ein“ wie Fähigkeiten
	if s != "H_KRAFT":     # [870.14.kraft.schoepfen]: eine Zeile statt zwei
		_say(fmt(X.MSG72_CASTS if spell else X.MSG72_USES, lang, [f.name(lang), [sk.de, sk.en][lang]]), f.id)
	casting = ZAUBER_FX.get(s)
	_cast(f, s, t)
	casting = null


func _cast(f: Fighter, s: String, t) -> void:
	if HANDLUNG.has(s):
		_handlung(f, s, t)
		return
	if ZAUBER.has(s):
		_brs_wirke(f, s, t)
		return

## wen [s] trifft, wenn [t] gewählt ist: Flammenfächer und Glutkugel eine Reihe, der Flammenfächer die vordere, solange dort einer steht;
## Zauber und Vorschau (kerbe.gd aussicht) nehmen dieselben Ziele
func getroffene(s: String, t: Fighter) -> Array:
	if ziel_von(s) != "ROW":
		return [t]
	var row: int = FRONT if s == "Z_FAECHER" and all.any(func(x: Fighter) -> bool: return x.side == t.side and x.standing() and x.place.x == FRONT) else t.place.x
	return all.filter(func(x: Fighter) -> bool: return x.side == t.side and x.standing() and x.angreifbar() and x.place.x == row)


## wie oft [s] je Ziel würfelt: Glutstrahlen drei Strahlen, „Zwei auf einmal“ nach werte.json, sonst einmal
func wuerfe_von(s: String) -> int:
	match s:
		"Z_STRAHLEN":
			return 3
		"H_ZWEI":
			return int(_hw(s).get("wuerfe", 2))
	return 1


## Zuschläge einer Kampfhandlung auf ihren Schlag (werte.json „handlungen“); leer, wenn sie nicht schlägt
func handlung_mod(s: String, h: Dictionary) -> Dictionary:
	match s:
		"H_HINTERHALT", "H_ZWEI":
			return {"schaden": float(h.get("schaden_faktor", 1.0))}
		"H_WUCHT":
			return {"treffer": float(h.get("treffer", 0)), "schaden": float(h.get("schaden_faktor", 1.0))}
		"H_ABSTAND", "H_SCHAEDEL":
			return {"treffer": float(h.get("treffer", 0))}
		"H_GRIFF":
			return {"schaden": 0.5}
		"H_DURCH":
			return {"ruestung": float(h.get("ruestung_anteil", 1.0))}
	return {}


## 870.5: ein Zauber nach dem BRS (werte.json „zauber“, wie tools/sim444/handlungen.py duell und sim.py kampf)
func _brs_wirke(f: Fighter, s: String, t) -> void:
	var W := BrsKampf.w()
	var z: Dictionary = W["zauber"][ZAUBER[s]]
	var k: Dictionary = W["kampf"]
	var fert := float(f.b.fert.get(String(z.schule), 0))
	match s:
		"Z_FUNKEN", "Z_ARKAN", "Z_GLEISS":
			_brs_zauber(f, t, z)
		"Z_STRAHLEN":
			var tt = t
			for i in wuerfe_von(s):
				tt = _again(f, tt, false) if tt != null else null
				if outcome == "ONGOING" and tt != null:
					_brs_zauber(f, tt, z)
		"Z_FAECHER", "Z_GLUT":
			for g in getroffene(s, t):
				if outcome == "ONGOING":
					_brs_zauber(f, g, z)
		"Z_WUND":
			f.wund_genutzt += 1     # 1292 A
			# 1478 (1411 A, Chef 16.11., 19:32): Heilung gestreut wie der Waffenschaden (kampf.streuung, 0,8–1,2)
			var st := float(BrsKampf.w()["kampf"].get("streuung", 0.0))
			var streu: float = (1.0 - st) + 2.0 * st * float(dice.randf()) if st > 0.0 and dice != null else 1.0
			var n := mini(t.max_hp - t.hp, roundi((float(z.heilung) + float(f.b.werte.get("wille", 0))) * (1.0 + fert / 100.0) * streu))
			t.hp += n
			if n > 0:     # Übung nur, wenn er heilt
				f.gewirkt[s] = int(f.gewirkt.get(s, 0)) + 1
			if f == t:
				_say(fmt(X.MSG72_HEALSSELF, lang, [f.name(lang), n]), f.id, t.id, 0, null, false, false, "HEAL")
			else:
				_say(fmt(X.MSG72_HEALS, lang, [f.name(lang), t.name(lang), n]), f.id, t.id, 0, null, false, false, "HEAL")
		"Z_HAUT", "Z_BANN":
			var erstmal: bool = not (f.bann_genutzt if s == "Z_BANN" else f.haut_genutzt)     # Bannschild und Arkanhaut zählen nur einmal je Kampf (aim_at): ein zweiter zählt nichts dazu und übt nicht
			if erstmal:
				f.schutz += float(z.ruestung) * (1.0 + fert * float(k["ruestungsfertigkeit_im_abzug_je_punkt"]))
				f.gewirkt[s] = int(f.gewirkt.get(s, 0)) + 1
			if s == "Z_BANN":
				f.bann_genutzt = true
			else:
				f.haut_genutzt = true
		"Z_BEISTAND":
			if not f.gewirkt.has(s):     # Übung nur beim ersten Mal im Kampf
				f.gewirkt[s] = 1
			f.beistand = int(z.get("runden", 4))
			_say(fmt(X.MSG72_BLESSED, lang, [f.name(lang)]), f.id, f.id)


## 870.5: eine Kampfhandlung (werte.json „handlungen“, wie tools/sim444/handlungen.py duell)
func _handlung(f: Fighter, s: String, t) -> void:
	var h := _hw(s)
	wucht = String(HANDLUNG_WUCHT.get(s, ""))
	_handlung_tun(f, s, t, h)
	wucht = ""


func _handlung_tun(f: Fighter, s: String, t: Variant, h: Dictionary) -> void:
	match s:
		"H_KRAFT":
			var n := mini(f.max_hp - f.hp, roundi(f.max_hp * float(h.get("heilung_anteil", 0.25))))
			f.hp += n
			_say(fmt(MSG870_KRAFT, lang, [f.name(lang), n]), f.id, f.id, 0, null, false, false, "HEAL")
		"H_FINTE", "H_RUHIG":
			f.naechster = float(h.get("naechster_treffer", 0))
			f.naechster_schaden = float(h.get("naechster_schaden_faktor", 1.0))
		"H_SCHILDWALL":
			f.schildwall = true
		"H_HINTERHALT":
			hinterhalt_jetzt = true
			_weapon_attack(f, t, false, true, null, handlung_mod(s, h))
			hinterhalt_jetzt = false
		"H_WUCHT":
			_weapon_attack(f, t, false, true, null, handlung_mod(s, h))
		"H_ABSTAND":
			f.abstand = true
			_weapon_attack(f, t, false, true, null, handlung_mod(s, h))
		"H_SCHAEDEL":
			var hp0: int = t.hp
			_weapon_attack(f, t, false, true, null, handlung_mod(s, h))
			if t.hp < hp0 and outcome == "ONGOING" and t.standing() and dice.chance(float(h.get("betaeubt_chance", 0))):
				_inflict(t, "STUN", int(h.get("betaeubt_zuege", 1)))
		"H_GRIFF":
			t.gegriffen_von = f.id
			_weapon_attack(f, t, false, true, null, handlung_mod(s, h))
		"H_DURCH":
			_weapon_attack(f, t, false, true, null, handlung_mod(s, h))
		"H_ZWEI":
			var tt = t
			for i in wuerfe_von(s):
				if outcome == "ONGOING" and tt != null:
					_weapon_attack(f, tt, false, true, null, handlung_mod(s, h))
					tt = _again(f, tt, true)


# 72.10a.7, 223, 203, 208: what the rows and stances do to an attack roll.
func _row_mode(f: Fighter, t: Fighter, weapon: bool, extra := 0, cover := true) -> int:
	var dis := 0
	if cover and t.place.x == BACK and all.any(func(x): return x.side == t.side and x.standing() and x.place.x == FRONT):
		dis += 1
	# 870c 2 A: der Schütze der Gruppe schießt allein vorn ohne Nachteil; erst mit einem Gefährten neben ihm gilt die Regel
	if weapon and f.ranged() and f.place.x == FRONT and t.place.x == FRONT \
			and (f.side != "PARTY" or all.any(func(x): return x != f and x.side == f.side and x.standing() and x.place.x == FRONT)):
		dis += 1
	if weapon and cover and from_back(f):
		dis += 1
	if t.waited:
		dis += 1
	if t.hidden:
		dis += 1
	# 296.2: blinded, attacks at a disadvantage (as in the old fight)
	if f.status.has("BLIND"):
		dis += 1
	# 532 (alt Battle.kt 462: Blind und betrunken je eins): betrunken, Angriffe mit Nachteil
	if f.status.has("DRUNK"):
		dis += 1
	return clampi(extra - dis, -1, 1)


func from_back(f: Fighter) -> bool:
	return not f.ranged() and not f.reach() and _covers(f)


## Battle.fedBonus: +1, wenn der Held satt in den Kampf ging (nur der Held, nicht der Söldner)
func _fed(f: Fighter) -> int:
	return 1 if fed and f == lead() else 0


## K1-120: ist die eingelegte Pfeilart aus, sagt der Bericht es einmal: zu Beginn des nächsten Zugs (act), beim Wachschuss gleich (K1-166)
func pfeil_ansagen(f: Fighter) -> void:
	if f.pfeil_sagen.is_empty():
		return
	var alt := String(f.pfeil_sagen[0])
	var neu := String(f.pfeil_sagen[1])
	f.pfeil_sagen = []
	_say(X.MSG120_LEER[lang] if neu == "" else fmt(X.MSG120_ART, lang, [Pfeile.name_form(alt, "keine", lang), Pfeile.name_form(neu, "mit", lang)]), f.id)


## Wurfwaffen: ist die letzte geworfen, greift [f] zu Beginn seines nächsten Zugs zur anderen Waffe, ohne sie zu den Fäusten; das
## ist kein Waffenwechsel des Spielers (kostet nichts, kerbe.gd „gewechselt“ bleibt). Erst dann und nicht gleich beim Wurf: die Regeln
## rechnen dem Bild voraus, das Bild fragt beim letzten Wurf noch nach der Waffe (figur.gd ranged). Mehrfach aufrufbar: das Bedienfeld
## fragt vor der Wahl (kampf_ui.gd), act vor jedem Befehl; act sagt den Wechsel an
func leere_ablegen(f: Fighter) -> void:
	if f == null or f.hero == null:
		return
	while f.wuerfe() == 0:
		f.abgelegt.append(BrsKampf.waffe_held(f.b, f.weapon(), f.zweite()))
		if f.nutzt_pfeile(f.weapon(), f.zweite()) and f.kann_ziehen():     # K1-120: der Bogen bleibt sein Bogen, nur der Köcher ist leer
			f.drawn = not f.drawn
		elif f.zweite():
			f.second = null
			f.drawn = false
		else:
			f.hero = f.hero.duplicate()
			f.hero.main = {"id": "", "de": "", "en": "", "ranged": false, "reach": false, "two": false, "type": "BLUDGEONING"}
			f.b = f.b.duplicate()
			f.b.waffe = "Faustkampf"
			f.b.waffe_faktor = 1.0     # Güte und Zustand der Messer gelten nicht für die Fäuste
			f.drawn = f.second != null
		f.wechsel_sagen = f.weapon() != null


## K1-165: der Held [f] mit [g] in der Nebenhand, ohne Wirkung: {traeger, hero, b}. Nur was die Nebenhand ändert, ist neu; die Waffe im
## Kampfblatt bleibt, wie sie ist (leere_ablegen setzt Faustkampf)
func nebenhand_neu(f: Fighter, g: Dictionary) -> Dictionary:
	var tr = f.traeger.mit_nebenhand(g)
	var h: Dictionary = (f.hero as Dictionary).duplicate()
	h.merge(tr.nebenhand_blatt(), true)
	h["kleid"] = tr.ausruestung.duplicate(true)
	h["sp_max"] = tr.max_mana()     # sp_nach rechnet das Mana nach dem Kampf daran
	h["brs"] = tr.mein_kampfblatt()
	var b: Dictionary = BrsKampf.held(h)
	b["waffe"] = f.b.waffe
	b["waffe_faktor"] = f.b.waffe_faktor
	return {"traeger": tr, "hero": h, "b": b}


## Schutzwert jetzt und mit [g] in der Nebenhand, gerundet wie im Heldenbogen; leer ohne Stück
func nebenhand_schutz(f: Fighter, g: Variant) -> Array:
	if f.traeger == null or g == null:
		return []
	return [Brs.runde(BrsKampf.held_abzug(f.b, f.schild_in_hand())), Brs.runde(BrsKampf.held_abzug(nebenhand_neu(f, g).b, f.schild_in_hand()))]


## K1-165: [g] aus dem Beutel in die Nebenhand, das Alte in den Beutel; die eine Stelle, an der Kampfblatt, Leben, Mana, Handlungen und
## Beutel sich ändern. Das Bild folgt mit der Meldung (figur.gd waffe_ziehen). Leben und Mana steigen dabei nie, sie fallen höchstens auf
## das neue Höchstmaß; was je Kampf gezählt wird (uses), zählt weiter
var nebenhand_jetzt := ""
func nebenhand_nehmen(f: Fighter, g: Dictionary) -> void:
	var altes: Variant = f.nebenhand()
	var rest: Array = f.beutel.filter(func(x: Dictionary) -> bool: return int(x["uid"]) != int(g["uid"]))
	if altes != null:
		rest.append(altes)
	var neu := nebenhand_neu(f, g)
	f.beutel = rest
	f.traeger = neu.traeger
	f.hero = neu.hero
	f.max_hp += BrsKampf.leben_held(neu.b) - BrsKampf.leben_held(f.b)
	f.b = neu.b
	f.hp = mini(f.hp, f.max_hp)
	var sp := f.sp
	var mana_vorher := f.mana_vorher
	var uses: Dictionary = f.uses.duplicate()
	_brs_handlungen(f)
	f.uses.merge(uses, true)
	f.sp = clampi(sp, 0, f.max_sp)
	f.mana_vorher = mana_vorher
	if not f.b.schild:
		f.schildwall = false
	nebenhand_jetzt = String(g["base"])
	_say(fmt(X.MSG165_NIMMT, lang, [f.name(lang), Beute.name(g, ["de", "en"][lang])]), f.id, null, 0, null, false, false, "KERBE_NEBENHAND")


func _draw(f: Fighter) -> void:
	assert(f.spare() != null)
	f.drawn = not f.drawn
	_say(fmt(X.MSG72_DRAWS, lang, [f.name(lang), f.weapon()[["de", "en"][lang]]]), f.id)


## 296.2: the party can try to get away: a hero of the party, no boss among the foes (as in the old fight).
func can_flee(f: Fighter) -> bool:
	return f.side == "PARTY" and f.hero != null and not all.any(func(x): return x.side == "FOES" and x.standing() and x.boss())


## 870.5 (870a 5 A): Flucht als Probe in Prozent, Gewandtheit gegen den schnellsten stehenden Gegner (werte.json „proben“); vorher
## 296.2: on success the fight ends as "FLED".
## (6) Vorschau der Flucht (Raum und Flucht Schritt 4): die Chance der Probe von _flee in Prozent, ohne Würfel (100: kein Gegner)
func flucht_chance(f: Fighter) -> int:
	var schnell = null
	for x in all:
		if x.side == "FOES" and x.standing() and (schnell == null or _grundwert(x, "gewandtheit") > _grundwert(schnell, "gewandtheit")):
			schnell = x
	if schnell == null:     # kein Gegner steht mehr: sicher (Prozent, keine Spielzahl)
		return 100
	# 532 (alt Battle.kt 616): betrunken flieht er mit Ungunst
	var bonus := -absf(BrsKampf.nachteil()) if f.status.has("DRUNK") else 0.0
	return roundi(_probe_chance(f, "gewandtheit", schnell, "gewandtheit", bonus))


func _flee(f: Fighter) -> void:
	assert(can_flee(f))
	var schnell = null
	for x in all:
		if x.side == "FOES" and x.standing() and (schnell == null or _grundwert(x, "gewandtheit") > _grundwert(schnell, "gewandtheit")):
			schnell = x
	if _ebene_an():     # (5a): mit Ebene flieht der Held den Weg hinaus (Regelseite Frage 3, Chef 08.12., 10:20), notfalls per Durchbruch
		if _flucht_mit_weg(f):
			_say(fmt(MSG296_FLED, lang, [f.name(lang)]), null, f.id, 0, null, false, false, "HELD_FLIEHT")
			outcome = "FLED"
		elif f.standing() and not durchbruch_gesagt:     # (5a, Chef 15.12., 21:46 „97 ja“): die Zeile des Durchbruchs nennt schon den Grund
			_say(fmt(MSG296_CANTFLEE, lang, []), f.id)
		return
	if schnell == null or dice.next_int(0, 100) < flucht_chance(f):     # (6): dieselbe Chance zeigt die Vorschau
		_say(fmt(MSG296_FLED, lang, [f.name(lang)]), f.id)
		outcome = "FLED"
	else:
		_say(fmt(MSG296_CANTFLEE, lang, []), f.id)


## (5a) Durchbruch statt Sperre (Chef 13.12., 22:05/22:08; raum-flucht.md R3; eine Regel für alle, Chef 14.12., 07:24): Chance in
## Prozent, dass [f] nach dem Plan [plan] (ebene.gd flucht_plan) durchbricht: Probe des Grundwerts (arena.durchbruch.grundwert) gegen
## den des Sperrers, Stufe, Größe (je_verdopplung je Verdopplung der Fläche von vorn), gegen den schwersten Sperrer, je weiterem minus
## je_weiterer_sperrer, begrenzt wie jede Probe. Freier Weg: die Fluchtprobe (Held) bzw. 100 (Gegner fliehen ohne Probe); kein
## Durchkommen (kein Platz zum Beiseitestoßen, Wand): 0
func durchbruch_chance(f: Fighter, plan: Dictionary) -> int:
	if bool(plan.get("frei", false)):
		return flucht_chance(f) if f.side == "PARTY" else 100
	if not bool(plan.get("moeglich", false)):
		return 0
	var D: Dictionary = Arena.w().get("durchbruch", {})
	var P := _proben()
	var sp := _sperrer_probe(f, plan)
	if int(sp[1]) == 0:
		return 0
	var c := float(sp[0]) - float(D.get("je_weiterer_sperrer", 0.0)) * float(int(sp[1]) - 1)
	return roundi(clampf(c, float(P.get("min", 5)), float(P.get("max", 95))))


## (5a) die Probe gegen den schwersten Sperrer des Plans: [Chance gegen ihn (ohne Grenzen), Zahl der Sperrer, der schwerste (Fighter
## oder null)]; der Bericht nennt ihn (Dortmund, Chef 15.12., 21:46 „97 ja“: nur den stärksten Gegner nennen)
func _sperrer_probe(f: Fighter, plan: Dictionary) -> Array:
	var D: Dictionary = Arena.w().get("durchbruch", {})
	var gw := String(D.get("grundwert", ""))
	var schwer := INF
	var wer: Fighter = null
	var n := 0
	for id: String in plan.get("sperrer", []):
		var s := by_id(id)
		if s == null:
			continue
		n += 1
		var fl: Array = plan["flaeche"].get(id, [1.0, 1.0])
		var groesse := float(D.get("je_verdopplung", 0.0)) * log(maxf(float(fl[0]), 0.001) / maxf(float(fl[1]), 0.001)) / log(2.0)
		var c := _probe_chance(f, gw, s, gw, groesse, false)
		if c < schwer:
			schwer = c
			wer = s
	return [schwer, n, wer]


## (5a) Zeile des Durchbruchs im Kampfbericht (Chef 15.12., 20:18 „das muss irgendwie besser kommentiert sein im Text“; 21:46 „96 ja“:
## drei Fassungen im Wechsel): [art] versuch, gelingt, haelt (Sperrer hält stand), kein_raum (kein Platz zum Beiseitestoßen);
## Texte daten/texte.json kerben „bericht.durchbruch.<art>“ (Quelle STORY-BRS-KAMPF.md). Gibt true, wenn eine Zeile kam
func _durchbruch_sagen(art: String, f: Fighter, plan: Dictionary) -> bool:
	var s: Fighter = _sperrer_probe(f, plan)[2]
	if s == null:
		return false
	Sprache.lade()
	var e: Variant = (Sprache.texte.get("kerben", {}) as Dictionary).get("bericht.durchbruch." + art)
	if not e is Dictionary:
		return false
	var de: Array = e.get("de", [])
	var en: Array = e.get("en", [])
	if de.is_empty() or de.size() != en.size():
		return false
	var key := "DURCHBRUCH_" + art
	var frei := []
	for i in de.size():
		if not last_wording.has(key) or i != last_wording[key]:
			frei.append(i)
	var i: int = words.pick(frei)
	last_wording[key] = i
	_say(fmt([de[i], en[i]], lang, [f.name(lang), s.name(lang)]), f.id)     # nur Text, keine Handlung im Bild
	return true


## (5a) Vorschau der Flucht: Plan und Chance, ohne zu würfeln und ohne den Würfel der Ebene zu verbrauchen
func flucht_vorschau(f: Fighter) -> Dictionary:
	if not _ebene_an():
		return {"chance": flucht_chance(f), "frei": true, "moeglich": true, "sperrer": [], "schlaeger": []}
	var plan: Dictionary = _ebene().flucht_plan(f, false)
	plan["chance"] = durchbruch_chance(f, plan)
	return plan


## (5a) Vorschau des Befreiens zum Platz [hin]: Plan und Chance, ohne zu würfeln
func befreien_vorschau(f: Fighter, hin: Vector2) -> Dictionary:
	var plan: Dictionary = _ebene().durchbruch_plan(f, hin, false)
	plan["chance"] = durchbruch_chance(f, plan) if not bool(plan["frei"]) else 100
	return plan


## (5a) Flucht von [f] auf dem Weg der Ebene: freier Weg (Held: Fluchtprobe vorher, Regelseite Frage 3) oder Durchbruch (Probe
## durchbruch_chance; die Sperrer schlagen vorher frei, auch beim Scheitern, wenn arena.durchbruch.freischlag_beim_scheitern), dann
## unterwegs der Freischlag jedes Feinds, in dessen Reichweite er kommt (Chef 13.12., 16:39, beide Seiten), einmal je Flucht. Gibt true,
## wenn er hinaus ist. freigeschlagen: wer in dieser Flucht schon frei geschlagen hat (Nachsetzen nach Regel 13 nicht doppelt)
var freigeschlagen := {}
func _flucht_mit_weg(f: Fighter) -> bool:
	freigeschlagen = {}
	durchbruch_gesagt = false
	var plan: Dictionary = _ebene().flucht_plan(f, true)
	if not bool(plan["moeglich"]):
		durchbruch_gesagt = _durchbruch_sagen("kein_raum", f, plan)
		return false
	if bool(plan["frei"]):
		if f.side == "PARTY" and dice.next_int(0, 100) >= flucht_chance(f):
			return false
		return _durchbruch_gehen(f, plan, true)
	return _durchbruch_gehen(f, plan, true, true)


## (5a) Befreien (Chef 14.12., 14:20: „wenn ich umzingelt bin und in der 2D-Ansicht auf einen freien Platz drücke … dann versucht er da
## hinzukommen, also bricht er durch“): Durchbruch zum Platz [hin] nach derselben Rechnung wie die Flucht; gelingt er, steht [f] dort und
## bleibt im Kampf. Gibt true, wenn er dort steht
func befreien(f: Fighter, hin: Vector2) -> bool:
	freigeschlagen = {}
	var plan: Dictionary = _ebene().durchbruch_plan(f, hin, true)
	if not bool(plan["moeglich"]) or bool(plan["frei"]):
		return false
	return _durchbruch_gehen(f, plan, false, true)


## (5a) die Probe des Durchbruchs ([probe]) mit den Freischlägen der Sperrer, dann der Weg mit den Freischlägen unterwegs;
## [flucht]: am Ende hinaus (fort), sonst steht er am Ziel des Wegs
var letzter_durchbruch := {}
var durchbruch_gesagt := false     # (5a) das Ergebnis des Durchbruchs steht schon im Bericht (_flee sagt dann nicht noch „misslingt“)
func _durchbruch_gehen(f: Fighter, plan: Dictionary, flucht: bool, probe := false) -> bool:
	var D: Dictionary = Arena.w().get("durchbruch", {})
	if probe:
		var wurf: int = dice.next_int(0, 100)
		var ch := durchbruch_chance(f, plan)
		letzter_durchbruch = {"wurf": wurf, "chance": ch}     # für Prüfung und Anzeige: der Wurf gegen die Chance
		var gelingt: bool = wurf < ch
		_durchbruch_sagen("versuch", f, plan)     # Bericht: Versuch, dann die Freischläge, dann das Ergebnis
		if gelingt or bool(D.get("freischlag_beim_scheitern", true)):
			for s0: Dictionary in plan["schlaeger"]:
				if int(s0["i"]) == 0 and String(s0["id"]) in plan["sperrer"]:
					_freischlag(by_id(String(s0["id"])), f)
					if not f.standing() or outcome != "ONGOING":
						return false
		durchbruch_gesagt = _durchbruch_sagen("gelingt" if gelingt else "haelt", f, plan)
		if not gelingt:
			return false
	var i0 := 0
	var reihe: Array = (plan["schlaeger"] as Array).filter(func(s0: Dictionary) -> bool: return not freigeschlagen.has(String(s0["id"])))
	reihe.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["i"]) < int(b["i"]))
	for s0: Dictionary in reihe:
		var s := by_id(String(s0["id"]))
		if s == null or not s.standing():
			continue
		if int(s0["i"]) > i0:
			_ebene().flucht_gehen(f, plan, i0, int(s0["i"]), false)
			i0 = int(s0["i"])
		_freischlag(s, f)
		if not f.standing() or outcome != "ONGOING":
			return false
	if flucht:
		return _ebene().flucht_gehen(f, plan, i0, -1, true)
	_ebene().flucht_gehen(f, plan, i0, -1, false)
	return f.standing()


## (5a) Freischlag von [s] auf [f]: ein Schlag ohne Kerben, nie kritisch (wie eine Antwort), Schaden mal freischlag_faktor; die Ausgänge
## wie bei jedem Schlag (Abwehr, Ausweichen, Treffer …). Ohne Kerbensystem kein Freischlag
func _freischlag(s: Fighter, f: Fighter) -> void:
	if s == null or not s.standing() or not f.standing() or gk == null or freigeschlagen.has(s.id):
		return
	freigeschlagen[s.id] = true
	var faktor := float(Arena.w().get("durchbruch", {}).get("freischlag_faktor", 1.0))
	if s.side == "PARTY":
		if String(gk._waffe(s).get("art", "")) != "fern":     # mit Nahwaffe (ein Zauber wie Funkenpfeil zählt nicht)
			gk.held_schlag(s, f, gk.WAFFE, 0.0, faktor, true)
	else:
		gk.auf_held(s, f, faktor)


var trank_jetzt := ""     # Samuel 14.12.: der Trank der Meldung „DRINK“ (_say legt ihn als „item“ ins Ereignis)

func _drink(f: Fighter, item: String, t: Fighter) -> void:
	assert(potions.get(item, 0) > 0 and t.standing() and t.side == f.side)
	potions[item] -= 1
	var def: Dictionary = items[item]
	trank_jetzt = item
	# Chef 14.12., 18:05 („im Kampf … aus der Tasche den Trank nehme und einen Leuchtfunken aktiviere“): der Funke steigt auf wie in der
	# Welt (menue.gd sparkDrunk); der Kampfort baut ihn beim Abspielen (kampfort.gd DRINK → figur.gd _funke_kampf), danach brennt er in der Welt
	if bool(def.get("licht", false)):
		if t.hero != null: t.hero["funke"] = true
		Sprache.lade()
		_say(String(Sprache.texte.get("benutzen", {}).get("sparkDrunk", {}).get(["de", "en"][lang], "")), f.id, t.id, 0, null, false, false, "DRINK")
		return
	# 2.3c (Chefwort 187): Steinhaut und Berserkertrank wirken „runden“ eigene Züge lang, Wirkung nach Alchemie des Trinkers (sim.py);
	# die Meldung nennt, wer trinkt (X.MSG23C_TRINKT, Chef 25.12.); ohne Satz zur Regel bleibt der Text des Tranks aus dem Gegenstandskatalog
	var dauer := _trank_dauer(item)
	if not dauer.is_empty():
		var regel: String = String(def.brs)
		var wirkt: Dictionary = {"runden": int(dauer.runden), "wirkung": _trank_wirkung(f)}
		_trank_schloss.lock()     # in der Sperre nur die Zuweisung: bräche hier etwas ab, bliebe sie zu und das Bild hinge
		t.trank[regel] = wirkt
		_trank_schloss.unlock()
		if X.MSG23C_TRINKT.has(String(def.brs)):
			_say(fmt(X.MSG23C_TRINKT[String(def.brs)], lang, [t.name(lang), [def.de, def.en][lang]]), f.id, t.id, 0, null, false, false, "DRINK")
			return
		Sprache.lade()
		_say(String(Sprache.texte.get("dinge", {}).get(item, {}).get("info", {}).get(["de", "en"][lang], "")), f.id, t.id, 0, null, false, false, "DRINK")
		return
	# 532 (alt Battle.useItem: curable vor dem Heilen): der Kräutertrank nimmt alle Zustände, nur der Rausch bleibt bis zur Rast
	var heilt: bool = bool(def.get("cures", false)) and t.status.keys().any(func(k): return k != "DRUNK")
	if heilt:
		var rausch: bool = t.status.has("DRUNK")
		t.status.clear()
		if rausch:
			t.status["DRUNK"] = LASTING
	var n := maxi(0, mini(t.max_hp - t.hp, _heilung(t, item, def)))     # 478, 870.4
	t.hp += n
	var nm: String = [def.de, def.en][lang]
	if f == t:
		_say(fmt(X.MSG72_DRINKS, lang, [f.name(lang), nm, n]), f.id, t.id, 0, null, false, false, "DRINK")
	else:
		_say(fmt(X.MSG72_GIVES, lang, [f.name(lang), t.name(lang), nm, n]), f.id, t.id, 0, null, false, false, "DRINK")
	if heilt:
		_say(fmt(MSG532_CURED, lang, [t.name(lang)]), f.id, t.id, 0, null, false, false, "STATUS")


## 2.3c: Wirkung eines Kampftranks nach Alchemie dessen, der ihn trinkt oder wirft (werte.json „kampftraenke“, wie sim.py wirkung)
func _trank_wirkung(f: Fighter) -> float:
	var kt: Dictionary = BrsKampf.w().get("kampftraenke", {})
	var alch := float(f.b.get("fert", {}).get("Alchemie", 0)) if f.b is Dictionary else 0.0
	return clampf(float(kt.get("wirkung_grund", 1.0)) + float(kt.get("wirkung_je_alchemie", 0.0)) * alch, 0.0, float(kt.get("wirkung_max", 2.0)))


## 2.3c: die Regel eines Tranks, der Runden lang wirkt (werte.json „kampftraenke“ mit „runden“: Steinhaut, Berserkertrank); sonst leer
func _trank_dauer(item: String) -> Dictionary:
	var d: Dictionary = BrsKampf.w().get("kampftraenke", {}).get(String(items.get(item, {}).get("brs", "")), {})
	return d if d.has("runden") else {}


## 2.3c: Steinhaut: von [n] Schaden eines Treffers auf [t] kommt × (1 − schutz × Wirkung) an (sim.py auf_held, nach der Rüstung)
func steinhaut_schaden(t: Fighter, n: int) -> int:
	if not t.trank.has("Steinhaut"):
		return n
	return roundi(n * maxf(0.0, 1.0 - float(BrsKampf.w()["kampftraenke"]["Steinhaut"]["schutz"]) * float(t.trank["Steinhaut"].wirkung)))


## 2.3c: Berserkertrank: Faktor auf den Grundschaden der Waffe von [f], nicht für Zauber (sim.py: grund × (1 + schaden_plus × Wirkung))
func berserker_faktor(f: Fighter) -> float:
	if not f.trank.has("Berserkertrank"):
		return 1.0
	return 1.0 + float(BrsKampf.w()["kampftraenke"]["Berserkertrank"]["schaden_plus"]) * float(f.trank["Berserkertrank"].wirkung)


## die Regeln rechnen in einem eigenen Faden (kampfort.gd _run), die Anzeige liest die Tränke in jedem Bild (kampf_ui.gd _traenke): lief
## ein Trank genau dazwischen aus, fehlten ihr die Zeichen, im schlimmsten Fall stürzte das Spiel ab (wirkung_anzeige, 29.12.)
var _trank_schloss := Mutex.new()


## für die Anzeige: die wirkenden Tränke von [f] als eigener Stand, den der Faden der Regeln nicht mehr ändert
func trank_stand(f: Fighter) -> Dictionary:
	_trank_schloss.lock()
	var stand: Dictionary = f.trank.duplicate(true)
	_trank_schloss.unlock()
	return stand


## 2.3c: zu Beginn des eigenen Zugs zählt jeder wirkende Trank eine Runde herunter (kerbe.gd zug_beginnen; ohne Kerben _perform)
func _traenke_zaehlen(f: Fighter) -> void:
	for regel in f.trank.keys():
		var stand: Dictionary = f.trank[regel]
		var rest: int = int(stand.runden) - 1
		var endet: bool = rest <= 0
		_trank_schloss.lock()
		if endet:
			f.trank.erase(regel)
		else:
			stand["runden"] = rest
		_trank_schloss.unlock()
		if endet and X.MSG23C_ENDET.has(String(regel)):
			_say(fmt(X.MSG23C_ENDET[String(regel)], lang, [f.name(lang)]), f.id, f.id, 0, null, false, false, "STATUS")


## 935 (alt Battle.useItem BOMB; gegenstaende.json: „ein Wurfgeschoss, das immer trifft“): der Wurf trifft immer; Schaden nach dem
## BRS aus werte.json „kampftraenke“ (Grundschaden × Wirkung nach Alchemie des Werfers, Schwäche nach der Schadensart, Rüstung
## ab), Gegenwirkung wie bei Zaubern (Wölfe fliehen vor Feuer, 915); Alchemistenfeuer setzt zwei Züge in Brand. Fliegt sichtbar wie
## Funkenpfeil bzw. Gleißstrahl (vorhandene Effekte, LISTE-EFFEKTE.md); 935 (Chef 11.11., 20:34): seitdem als Flasche im Bogen
func _throw(f: Fighter, item: String, t: Fighter) -> void:
	assert(potions.get(item, 0) > 0 and t in throw_targets(item))
	potions[item] -= 1
	var def: Dictionary = items[item]
	_say(fmt(THROWS, lang, [f.name(lang), [def.de, def.en][lang]]), f.id, t.id, 0, null, false, false, "THROW")
	var kt: Dictionary = BrsKampf.w().get("kampftraenke", {})
	var d: Dictionary = kt.get(String(def.get("brs", "")), {})
	# 935: Wirkung nach Alchemie wie in der Simulation 444 (sim.py wirkung, 857a A, 876); „Kräuterkunde“ gibt es seit 875 nicht mehr,
	# so blieb jeder Wurf bei der halben Wirkung (wirkung_grund 0,5)
	var wirkung := _trank_wirkung(f)
	var info := ["BRS", 0, 0, 100.0, true, 0, false, false]
	var typ = d.get("typ")
	var schw := _schwaeche(f, t, typ, info)
	var n := maxi(0, roundi(float(d.get("schaden", 0)) * wirkung * schw) - int(roundf(float(t.b.get("ruestung", 0)))))
	casting = "BOMB_HOLY" if String(typ) == "licht" else "BOMB_FIRE"     # 935: fliegt als Flasche im Bogen (zauber.gd _flask), wie alt
	_vor_treffer(t, typ)
	_hurt(t, n, f.id, treffer_zeile(f, t, n), info)
	casting = null
	_gegenwirkung(f, t, typ)
	if item == "alchemist_fire" and statuses and outcome == "ONGOING" and t.standing():
		_inflict(t, "BURN", 2, null, null, f)


## 870.4: ein Trank heilt fest wie in der Welt (werte.json „welt“ „heilung“, Leben nach BRS); 870.6: für jeden, ohne Würfel
func _heilung(_t: Fighter, item: String, _def: Dictionary) -> int:
	return int(BrsKampf.w().get("welt", {}).get("heilung", {}).get(item, 0))


## The Attack action: one blow (870.5: Extra-Angriff und Zweiwaffenkampf entfallen, 870a 3 A). Returns whom to strike next.
func _attack_action(f: Fighter, t: Fighter, advantage := false, cover := true):
	if f.side == "PARTY" and _ebene_an():     # 2188.2 (d): Held und Gefährten beim Angriff
		# 2188.4 (Chef 05.12., 18:32): gewürfelt wird nur, wenn die Ebene das Ziel in Reichweite brachte; sonst nur der Weg
		if not _ebene().zug(f, t):
			_say("", f.id, null, 0, null, false, false, "EBENE_WEG")
			return _again(f, t, true)
	_weapon_attack(f, t, advantage, cover)
	return _again(f, t, true)


## 870.5: ein Schlag mit der Waffe nur nach dem BRS (_brs_waffe); [mod] einer Kampfhandlung: treffer (Prozentpunkte), schaden
## (Faktor), ruestung (Anteil der Rüstung des Ziels)
func _weapon_attack(f: Fighter, t: Fighter, advantage := false, cover := true, with_weapon = null, mod := {}) -> void:
	var vorher := wucht
	if wucht == "" and _waffe_schwer(f, with_weapon):
		wucht = "schwer"
	_brs_waffe(f, t, advantage, cover, with_weapon, mod)
	wucht = vorher


## 1333: Zweihaender oder stumpfe Waffe (Gruppe wie in _brs_waffe)
func _waffe_schwer(f: Fighter, with_weapon: Variant) -> bool:
	if f.b.is_empty():
		return false
	var w: Variant = with_weapon if with_weapon != null else f.weapon()
	var wsheet: Variant = w if w != null else (f.hero.main if f.hero != null else null)
	if wsheet == null:
		return false
	return BrsKampf.waffe_held(f.b, wsheet, f.zweite() if with_weapon == null else w != f.main_weapon()) in WAFFEN_SCHWER


## 296.2: a status on [t] for [turns] of its turns, as in the old fight: a hero may resist with a save, his tenacity or
## a dwarf's toughness against poison; a foe immune to it takes none, a boss shakes off a stun half the time.
## [save]: [ability, DC] or null.
func _inflict(t: Fighter, st: String, turns: int, save: Variant = null, die: Variant = null, quelle: Variant = null) -> bool:
	if outcome != "ONGOING" or not t.standing():
		return false
	if st == "STUN" and t.stun_guard > 0:
		return false
	var who := t.name(lang)
	var h = t.hero
	if h != null:
		if save != null:     # 870.5: Abwehrprobe in Prozent gegen den stärksten stehenden Gegner (werte.json „proben“)
			var P := _proben()
			var gegen = _staerkster_gegner(t)
			var schwere := (int(save[1]) - int(P.get("abwehr_mitte", 11))) * float(P.get("je_punkt", 5))
			if gegen != null and _probe(t, String(save[0]), gegen, "", -schwere + float(t.b.get("zusatz", {}).get("abwehr", 0))):     # 870.6: Abwehrprobe der Ausrüstung
				_say(fmt(ST_SHRUGS, lang, [who]), null, t.id)
				return false
		var ten := int(t.b.get("zusatz", {}).get("abwehr", 0)) if save == null else 0     # 870.6: Abwehrprobe der Ausrüstung (alt Standhaftigkeit)
		if ten > 0 and dice.chance(ten / 100.0):
			_say(fmt(ST_STEADFAST, lang, [who]), null, t.id)
			return false
		if st == "POISON" and _volk(t) == "Zwerg" and dice.chance(0.5):     # Steinblut (Wirkung wie bisher, bis 444)
			_say(fmt(ST_DWARF, lang, [who]), null, t.id)
			return false
	else:
		if Zustaende.immune(t.monster, st):     # 390: wie Status.immune im alten Kampf (Skelett, Wiedergänger, Säureschnecke bluten nicht)
			return false
		if t.boss() and st == "STUN" and dice.chance(0.5):
			_say(fmt(ST_SHAKES, lang, [who]), null, t.id)
			return false
	t.status[st] = maxi(int(t.status.get(st, 0)), turns)
	if quelle != null:     # 956 (870.6a 2 A, Chef 11.11., 13:55): D des Verursachers, der neueste gilt
		t.zustand_d[st] = float(int(quelle.b.get("stufe", 1)) - int(t.b.get("stufe", 1)))
	else:
		t.zustand_d.erase(st)
	if st == "POISON" and die != null:
		t.gift = float(die)
	if st == "STUN":
		t.stun_guard = 3
	_say(fmt(ST_GAINED[st], lang, [who]), null, t.id, 0, null, false, false, "STATUS", st, "on")
	return true


## 296.2: the start of [f]'s turn, as in the old fight: poison, burning and bleeding hurt, then every status counts
## down a turn. True when the turn is lost (stunned).
func _tick(f: Fighter) -> bool:
	if f.stun_guard > 0:
		f.stun_guard -= 1
	var who := f.name(lang)
	# counted down first, so the lines that follow show the turns now left
	var hurting := ["POISON", "BURN", "BLEED"].filter(func(st): return f.status.has(st))
	var stunned := f.status.has("STUN")
	var ended := []
	for st in f.status.keys():
		var left := int(f.status[st])
		if left >= LASTING:
			continue
		if left <= 1:
			f.status.erase(st)
			ended.append(st)
		else:
			f.status[st] = left - 1
	for st in hurting:
		if outcome != "ONGOING" or not f.standing():
			break
		if f.monster != null and Zustaende.immune(f.monster, st):
			continue
		# 870.6: Anteil am vollen Leben (werte.json „zustaende“ „schaden_anteil“), ein schwächeres Gift nach seiner Stärke
		var anteil := float(_zw().get("schaden_anteil", {}).get(st, 0.08))
		if st == "POISON":
			anteil *= f.gift
			if _volk(f) == "Zwerg":
				anteil *= 0.5
		# 956 (870.6a 2 A, Chef 11.11., 13:55; DESIGN-BRS 7, Entscheidung 73): mit dem Stufenfaktor D des Verursachers wie beim
		# Schaden; ohne Verursacher Faktor 1; Faktor 0 (D bis −10) schadet nicht, sonst mindestens 1
		var faktor := BrsKampf.Brs.stufenfaktor(float(f.zustand_d.get(st, 0.0)))
		if faktor <= 0.0:
			continue
		var dmg: int = _anteil(f, anteil * faktor)
		_hurt(f, dmg, "", fmt(ST_HURTS[st], lang, [who]) + " " + fmt(MSG296_DAMAGE, lang, [dmg]), null, false, st, "tick")
	if outcome != "ONGOING" or not f.standing():
		return false
	if stunned:
		_say(fmt(ST_STUNNED, lang, [who]), f.id, null, 0, null, false, false, "STATUS", "STUN", "tick")
	for st in ended:
		if st != "STUN":
			_say(fmt(ST_ENDS, lang, [who, STATUS[st][0][lang].to_lower()]), null, f.id)
	return stunned


## 296.2: what a foe's landed blow does besides the damage: its kind's own special (unless MARS gives it intents of its own).
## 870.6a 3 A (Chef 11.11., 13:55): Gegner treffen nach dem BRS nie kritisch; Blutung und Betäubung nur über Sonderregeln.
func _foe_wounds(foe: Fighter, t: Fighter) -> void:
	var m: Dictionary = foe.monster
	var first := not foe.has_hit
	foe.has_hit = true
	if art_of(m) in OWN_INTENTS:
		return
	match str(m.get("special", "NONE")):
		"POISON":
			_inflict(t, "POISON", 3, ["zaehigkeit", 11], float(m.get("gift", 1.0)), foe)
		"SURPRISE_ATTACK":
			if first:
				_inflict(t, "STUN", 1, ["zaehigkeit", 12])
		"EVASIVE":
			if dice.chance(0.2):
				_inflict(t, "BLIND", 2, ["zaehigkeit", 10])
		"BLOOD_DRAIN":
			if dice.chance(0.3):
				_inflict(t, "BLEED", 2, null, null, foe)
		"PARALYZE":     # 506: Grabhund
			_inflict(t, "STUN", 1, ["zaehigkeit", 10])


func _foe_turn(foe: Fighter, react: Callable) -> void:
	if not intents.has(foe.id):
		announce(foe)
		_say_announce(foe)
		return
	var plan: Array = intents[foe.id]
	intents.erase(foe.id)
	var intent: Dictionary = plan[0]
	var aimed: Array = plan[1]
	foe.hidden = false
	if _test_zug(foe):     # 1020.2 C
		return
	if intent.effect == "FLEE":     # 1589.2: fort erst, wenn die Gruppe seit der Ansage gehandelt hat; bis dahin bleibt die Ansage
		if _flucht_bereit(foe):
			_fort(foe)
			if foe.standing() and not foe.fled:     # Schritt 3: kein Weg hinaus (Sackgasse): er bleibt und behält die Ansage
				intents[foe.id] = plan
		else:
			intents[foe.id] = plan
		return
	if intent.effect == "GROWL":     # 399.2b: knurrt nur (Homer [399.2b.knurrt])
		_say(fmt(pick("MSG399_GROWLS"), lang, [foe.name(lang)]), foe.id, null, 0, null, false, false, "GROWLS")
		_eingebung("growl")     # 986 (1): Knurren hat keine Ansage im Bericht
		announce(foe)
		_say_announce(foe)
		return
	var cue := ""
	if intent.effect == "CIRCLE":
		cue = "CIRCLE"
	elif intent.kind == "STRIKE":
		cue = "FOE_STRIKES"
	_say(fmt(X.MSG72_FOEUSES, lang, [foe.name(lang), intent.name[lang]]), foe.id, null, 0, null, false, false, cue)
	if intent.effect == "SHADOW":
		foe.hidden = true
		_say(fmt(pick("MSG130_GONE"), lang, [foe.name(lang)]), foe.id)
		announce(foe)
		_say_announce(foe)
		return
	match intent.kind:
		"CALL":
			_summon(foe)
		"GATHER":
			if intent.effect != "CIRCLE":
				var heal := mini(foe.max_hp - foe.hp, _anteil(foe, float(_zw().get("sammeln_anteil", 0.5))))     # 870.6: Anteil seines Lebens
				foe.hp += heal
				_say(fmt(X.MSG72_GATHERS, lang, [foe.name(lang), heal]), foe.id, foe.id, 0, null, false, false, "GATHER")
	var r := targets(foe)
	var first_aimed = null
	for x in r:
		if x.id in aimed:
			first_aimed = x
			break
	if first_aimed == null and arena_an and not aimed.is_empty():     # 1589.2: durch eine Lücke erreicht, auch hinter der Reihe
		var a: Fighter = find(aimed[0])
		if a != null and a in Arena.erreichbar(self, foe):
			first_aimed = a
	if first_aimed == null and not r.is_empty():
		first_aimed = r[0]
	var hit := []
	if intent.kind == "STRIKE" and first_aimed != null:
		hit = [first_aimed]
	if intent.effect == "CIRCLE":
		var t = first_aimed
		if t != null:
			_say(fmt(pick("MSG130_CIRCLECLOSED"), lang, [foe.name(lang)]), foe.id)
			for w in all.filter(func(x): return x.side == "FOES" and x.standing() and wolfig(x.monster)):
				if outcome != "ONGOING" or not t.standing():
					break
				_strike(w, t, I_STAB, NONE)
	if intent.effect == "BREAKTHROUGH" or intent.effect == "FLANK":
		_lineup_attack(foe, intent, aimed, react)
		if outcome != "ONGOING":
			return
		announce(foe)
		_say_announce(foe)
		return
	for t in hit:
		if intent.effect == "POUNCE" and t.place != aim_spot.get(foe.id):
			_say(fmt(pick("MSG130_POUNCEEMPTY"), lang, [foe.name(lang)]), foe.id)
			continue
		if intent.effect == "AIM" and t.waited:
			_say(fmt(pick("MSG130_DUCKS"), lang, [foe.name(lang), t.name(lang)]), foe.id, t.id, 0, null, false, false, "DUCKED")
			continue
		# 2188.4 (Chef 05.12., 18:32): die Ebene rückt vor dem Ring heran; nur in Reichweite gibt es Ring und Wurf (_strike nimmt den
		# Zug aus ebene_vorab)
		if _ebene_an():
			if not _ebene().zug(foe, t):
				_vor_beim_gehen(foe, intent)
				_say("", foe.id, null, 0, null, false, false, "EBENE_WEG")
				continue
			ebene_vorab[foe.id] = true
		var re := NONE
		if _verraucht(foe):     # 1222 ([1232.rauch.krogg], Homer): der verrauchte Schlag geht ohnehin ins Leere, kein Ring
			re = NONE
		elif not intent.ring and not (foe.id in t.cover_from):
			re = NONE
		elif _piloted(t) or t.auto:
			re = GOOD
		else:
			re = _ring(react, t, intent)
		_strike(foe, t, intent, re, true, retargeted.has(foe.id))
		if outcome != "ONGOING":
			return
	announce(foe)
	_say_announce(foe)


func _ring(react: Callable, t: Fighter, intent: Dictionary) -> String:
	return GOOD if not react.is_valid() else react.call(t, intent)


func _lineup_attack(foe: Fighter, intent: Dictionary, aimed: Array, react: Callable) -> void:
	var t = find(aimed[0]) if not aimed.is_empty() else null
	if t != null and not t.standing():
		t = null
	if t == null:
		var r := targets(foe)
		if not r.is_empty():
			_strike(foe, r[0], I_STAB, NONE)
		return
	if foe.id in t.cover_from:
		var re := NONE if _verraucht(foe) else (GOOD if _piloted(t) or t.auto else _ring(react, t, intent))     # 1222: kein Ring
		_strike(foe, t, intent, re, false)
		return
	if intent.effect == "FLANK":
		if t.place != aim_spot.get(foe.id):
			_say(fmt(X.MSG72_FLANKEMPTY, lang, [foe.name(lang), t.name(lang)]), foe.id, t.id)
		else:
			_strike(foe, t, intent, NONE, false)
		return
	if t.place.x == FRONT:
		_say(fmt(X.MSG72_BRACED, lang, [foe.name(lang), t.name(lang)]), foe.id, t.id)
		_strike(foe, t, I_STAB, NONE)
		return
	var front := all.filter(func(x): return x.side == t.side and x.standing() and x.place.x == FRONT)
	var shoved = null
	for x in front:
		if x.place.y == t.place.y:
			shoved = x
			break
	if shoved == null and not front.is_empty():
		shoved = front[0]
	if shoved != null:
		var spot: Vector2i = shoved.place
		shoved.place = t.place
		t.place = spot
		_say(fmt(X.MSG72_BREAKSTHROUGH, lang, [foe.name(lang), shoved.name(lang)]), foe.id, shoved.id)
	var re2 := GOOD if _piloted(t) or t.auto else _ring(react, t, intent)
	_strike(foe, t, intent, re2)


func _strike(foe: Fighter, t: Fighter, intent: Dictionary, re: String, cover := true, retarget := false) -> void:
	if _ebene_an():     # 2188.2 (d): der Gegner rückt zu seinem Ziel (Arena.ziel) heran oder schießt
		# 2188.4 (Chef 05.12., 18:32): ohne Reichweite kein Wurf, nur der Weg
		var in_reichweite: bool = ebene_vorab.has(foe.id) or _ebene().zug(foe, t)
		ebene_vorab.erase(foe.id)
		if not in_reichweite:
			_vor_beim_gehen(foe, intent)
			_say("", foe.id, null, 0, null, false, false, "EBENE_WEG")
			return
	var m: Dictionary = foe.monster
	# 870.5 Schildwall: ein Gefährte daneben mit Schildwall fängt den Schlag (einmal, mit seiner Abwehr)
	for x in all:
		if x != t and x.side == t.side and x.standing() and x.schildwall and x.place.x == t.place.x and absi(x.place.y - t.place.y) == 1:
			x.schildwall = false
			t = x
			break
	# 870.5 Auf Abstand: wer ihn im Nahkampf angreift, läuft zuerst in die Spitze
	if _abstand_gegenstoss(foe, t):
		return
	var mode := _row_mode(foe, t, true, -1 if retarget else 0, cover)
	var e := _brs_auf_held(foe, t, intent, mode)     # 870.5: nur nach dem BRS
	var success: bool = e.treffer
	var info := ["BRS", e.wurf, 0, e.chance, success, mode, cover and from_back(foe), bool(e.kritisch)]
	if test_ausweichen and t.id == "hero":     # 1020.2 C: der Held weicht aus
		test_ausweichen = false
		test_erzwungen.append("ausweichen")
		success = false
		info[4] = false
	var verraucht := _verraucht(foe)
	if verraucht:
		# D4.1: der Rauch brennt in den Augen, der erste Schlag geht fehl, mit ihm der Überraschungsschlag (Battle.enemyAttack)
		smoke_spent = true
		foe.has_hit = true
		success = false
		info[4] = false
	# 863 (Chef 10.11., 13:19, t274.15: „bei den Wölfen … tauscht er mit einem den Platz, der in der vorderen Reihe steht … Machen die
	# Ratten jetzt aber anscheinend nicht“; platztausch_863): jeder Nahkämpfer, der aus der hinteren Reihe angreift, tauscht wie das
	# Anspringen (285) mit dem vorderen, statt nach vorn und wieder ganz zurück zu laufen; Fernkampf und Zauber bleiben hinten
	if intent.effect == "POUNCE" or (foe.side == "FOES" and String(foe.b.get("art", "nah")) == "nah"):
		_leap_forward(foe)
	if verraucht:     # 1222 (Chef 13.11., 20:39: Rauchbündel „ohne sichtbare Wirkung“): eigene Zeile statt „verfehlt“ ([1232.rauch.krogg])
		_say(fmt(MSG1232_RAUCH, lang, [foe.name(lang)]), foe.id, t.id, 0, info)
		return
	if re == PERFECT:
		_perfect_answer(t, foe, info)
		return
	if not success:
		_say(fehl_text(foe, t, info), foe.id, t.id, 0, info)
		return
	var dmg := roundi(int(e.schaden) * _gegenwirkung_schaden(foe, t))
	if re != NONE:
		_say(fmt(pick("MSG72_EVADES" if re == PERFECT else "MSG72_GOOD"), lang, [t.name(lang)]), t.id)
	dmg = int(dmg * SHARE[re])
	if dmg > 0:     # 478: kein Mindestschaden (Modell D: ein Kratzer kann 0 sein)
		dmg = roundi(dmg * _schaden_faktor(foe))     # 870.6: Schwächung als Faktor
	dmg = steinhaut_schaden(t, dmg)     # 2.3c
	if intent.id == "venom":
		_say(fmt(pick("MSG130_VENOMHITS"), lang, [foe.name(lang), t.name(lang)]), foe.id, t.id, 0, null, false, false, "VENOM")
	# 1305 (Chef 15.11., 17:18; reihe_1305 Seed 7): ein Treffer ohne Schaden (Modell D, 478) blieb ohne Meldung; der hintere Wolf
	# tauschte beim Einkreisen in den Regeln nach vorn (863), im Bild biss er nie und blieb hinten stehen, der Held schlug ihn dort.
	# Jetzt meldet auch ein Treffer mit 0 Schaden (wie beim Helden); nur nach Ausweichen oder Abwehr am Ring sagt das die Zeile davor
	if dmg > 0 or re == NONE:
		_hurt(t, dmg, foe.id, treffer_zeile(foe, t, dmg), info, true)
	if outcome != "ONGOING" or not t.standing():
		return
	if statuses:
		_foe_wounds(foe, t)
		if outcome != "ONGOING" or not t.standing():
			return
	match intent.effect:
		"POUNCE":
			t.held = true
			t.prone = true
			_say(fmt(pick("MSG547_STOSS" if sturz_zwischentext else "MSG130_POUNCEHITS"), lang, [foe.name(lang), t.name(lang)]), foe.id, t.id, 0, null, false, false, "POUNCED")
		"WEB":
			t.held = true
			_say(fmt(pick("MSG130_WEBHOLDS"), lang, [foe.name(lang), t.name(lang)]), foe.id, t.id, 0, null, false, false, "WEB")


## 870.5 Auf Abstand: wer [t] im Nahkampf angreift, läuft zuerst in die Spitze; true: der Angriff von [foe] ist damit zu Ende
## (gefallen oder Kampf aus). Beide Wege (_strike, kerbe.gd auf_held)
func _abstand_gegenstoss(foe: Fighter, t: Fighter) -> bool:
	if not (t.abstand and t.standing() and t.hero != null and String(foe.b.get("art", "nah")) == "nah"):
		return false
	_weapon_attack(t, foe, false, false, null, {"schaden": float(_hw("H_ABSTAND").get("gegenstoss_faktor", 0.5))})
	return outcome != "ONGOING" or not foe.standing()


## 870.5 Gegenwirkungen im Schaden eines Gegnertreffers als Faktor: rasend (Wildschwein nach Feuer), Blutflügler gegen Blutende
## (Zeile beim ersten Mal). Beide Wege (_strike, kerbe.gd auf_held)
func _gegenwirkung_schaden(foe: Fighter, t: Fighter) -> float:
	var G: Dictionary = BrsKampf.w().get("gegenwirkung", {})
	var x := 1.0
	if foe.rasend:     # 870.5 Gegenwirkung Wildschwein
		x *= float(G.get("rasend_schaden", 1.5))
	if art_of(foe.monster) == "stirge" and t.status.has("BLEED"):     # 870.5 Gegenwirkung Blutflügler
		x *= float(G.get("blut_schaden", 1.5))
		if not schwaeche_gesagt.has("gegen|stirge"):
			schwaeche_gesagt["gegen|stirge"] = true
			_say(fmt(MSG870_GEGEN_FLUEGER, lang, [foe.name(lang)]), foe.id, t.id)
	return x


# 72.10a.9, 219.3, 219.4, 336: what a perfect ring gives besides the blow caught. 870.5 (870a 3 A, ohne Klassen): nach dem, was
# er kann, in dieser Folge: Zauberer der Evokation ohne Nahkampfwaffe flammt zurück (Funkenpfeil, ohne Mana), mit Dolch tritt er
# hinter den Gegner, wer Wundsegen kennt, betet (Wundsegen ohne Mana), mit Nahkampfwaffe schlägt er zurück; sonst nur ausweichen.
func _perfect_answer(t: Fighter, foe: Fighter, info: Array) -> void:
	var art := ""
	if t.hero != null:
		var w = t.weapon()
		var gruppe := BrsKampf.waffe_held(t.b, w if w != null else t.hero.main, t.zweite())
		var nah := String(BrsKampf.w()["waffen"].get(gruppe, {}).get("art", "nah")) == "nah" and gruppe != "Faustkampf"
		if not nah and ("Z_FUNKEN" in t.zauber or "Z_ARKAN" in t.zauber):
			art = "FLAMMEN"
		elif gruppe == "Dolche":
			art = "HINTER"
		elif "Z_WUND" in t.zauber and wund_rest(t) > 0:     # 1292 A: nach dem letzten Segen schlägt er zurück oder weicht nur aus
			art = "GEBET"
		elif nah:
			art = "SCHLAG"
	# 949 (Chef 11.11., 13:44; wiederholt 13.11., 14:38: „es gab keinen Angriff, es gab den Ring. Und dann habe ich gekontert. Aber ich
	# bin dem Angriff nicht ausgewichen“): die Antwort kam als Meldung des Helden, der Schlag des Gegners nie; Grak stand still, während
	# „weicht dem Schlag aus“ in der Zeile stand. Jetzt zuerst der Schlag als eigene Meldung, daneben (der Ring hat ihn ausgehebelt, auch
	# wenn der Wurf getroffen hätte): der Gegner schlägt sichtbar, der Held weicht sichtbar aus (kampfort.gd dodge), dann die Zeile
	# und die Antwort. Ohne Antwort trägt der Schlag die Zeile selbst (wie bisher, nur jetzt auch sichtbar daneben). „EVADED“: der Held
	# weicht aus, auch mit Schild (sonst pariert der Kampfort jeden Fehlschlag gegen einen Schildträger, die Zeile sagt aber „weicht aus“).
	var vorbei := info.duplicate()
	if vorbei.size() > 4:
		vorbei[4] = false
	if art == "":
		_say(fmt(pick("MSG72_EVADES"), lang, [t.name(lang)]), foe.id, t.id, 0, vorbei, false, false, "EVADED")
		return
	_say("", foe.id, t.id, 0, vorbei, false, false, "EVADED")
	match art:
		"SCHLAG":
			_say(fmt(X.MSG72_STRIKESBACK, lang, [t.name(lang), foe.name(lang)]), t.id, foe.id, 0, null, true)
			_weapon_attack(t, foe)
		"HINTER":
			_say(fmt(X.MSG72_STEPSBEHIND, lang, [t.name(lang), foe.name(lang)]), t.id, foe.id, 0, null, true, false, "BEHIND")
			_weapon_attack(t, foe, true, false)
		"GEBET":
			_say(fmt(X.MSG72_PRAYS, lang, [t.name(lang)]), t.id, null, 0, null, true)
			var z: Dictionary = BrsKampf.w()["zauber"]["Wundsegen"]
			t.wund_genutzt += 1     # 1292 A
			var n := mini(t.max_hp - t.hp, roundi((float(z.heilung) + float(t.b.werte.get("wille", 0))) * (1.0 + float(t.b.fert.get(String(z.schule), 0)) / 100.0)))
			t.hp += n
			_say(fmt(X.MSG72_HEALSSELF, lang, [t.name(lang), n]), t.id, t.id, 0, null, false, false, "HEAL")
		"FLAMMEN":
			_say(fmt(X.MSG72_FLAMESBACK, lang, [t.name(lang), foe.name(lang)]), t.id, foe.id, 0, null, true)
			casting = "FIRE_BOLT"
			_brs_zauber(t, foe, BrsKampf.w()["zauber"]["Funkenpfeil"])
			casting = null


## 1020.2 C: erzwungene Gegnerzüge aus dem Reiter Test, die nicht über die Ansage gehen. „reihe“: ein Nahkämpfer der hinteren Reihe
## tauscht vor diesem Zug nach vorn (wie 863 _leap_forward; der Kampfort lässt ihn im Zug der Gegner hinübergehen); „flucht“: alle
## Gegner fliehen wie das Rudel vor dem Feuer (870c 3 A), ohne Lohn. Gibt true zurück, wenn der Zug damit zu Ende ist.
func _test_zug(foe: Fighter) -> bool:
	if test_gegnerzug == "reihe":
		var hinten := all.filter(func(x): return x.side == "FOES" and x.standing() and x.place.x == BACK and x.gegriffen_von == "" and String(x.b.get("art", "nah")) == "nah")
		if not hinten.is_empty() and all.any(func(x): return x.side == "FOES" and x.standing() and x.place.x == FRONT):
			test_gegnerzug = ""
			var vorher: Vector2i = hinten[0].place
			_leap_forward(hinten[0])
			if hinten[0].place != vorher:
				test_erzwungen.append("reihe")
	elif test_gegnerzug == "flucht":
		test_gegnerzug = ""
		var erst := true
		for x in all.filter(func(x): return x.side == "FOES" and x.standing()):
			x.fled = true
			intents.erase(x.id)
			_say(MSG1020_FLIEHEN[lang] if erst else "", null, x.id, 0, null, false, false, "FOE_FLEES")
			erst = false
		kein_lohn = true
		outcome = "WON"
		test_erzwungen.append("flucht")
		return true
	return false

const MSG1020_FLIEHEN := ["Test: alle Gegner fliehen.", "Test: every foe flees."]     # Zeile des Testmodus, kein Spieltext

## The foe picks its next move and its target (72.11).
func announce(foe: Fighter) -> void:
	if not foe.standing() or outcome != "ONGOING":
		return
	if arena_an and (_flieht(foe) or _flucht_ansagen(foe)):     # 1589.2: die Ansage der Flucht bleibt bis zu seinem Zug
		return
	# 399.2b (Chef 28.10., 15:32, Archiv: Jungwölfe beißen wie im alten Spiel nur zu 50 % je Runde; Packs.kt chance; Chefsache 3992b
	# „knurrt nur und kündigt keinen Biss an“): wer einem Leittier folgt, sagt nur mit seiner Chance einen Angriff an, sonst Knurren
	if foe.follows != "" and foe.monster.has("chance") and not dice.chance(float(foe.monster.chance)):
		foe.taken_since_announce = 0
		intents[foe.id] = [I_GROWL, []]
		retargeted.erase(foe.id)
		return
	# 1589.2: das Ziel wählt die Arena nach der Denkweise (vor der Absicht: die Spinne wechselt die Rolle nach ihm); Plan wie bisher
	var z: Fighter = Arena.ziel(self, foe, String(arena_ziel.get(foe.id, ""))) if arena_an else null
	if z != null:
		arena_ziel[foe.id] = z.id
	var intent := _pick_intent(foe)
	var linie: bool = intent.effect == "BREAKTHROUGH" or intent.effect == "FLANK"
	var r := _covered() if linie else targets(foe)
	var aimed := []
	if not ((intent.kind != "STRIKE" and intent.effect != "CIRCLE") or r.is_empty()):
		aimed = [z.id] if z != null and not linie else [dice.pick(r).id]
	foe.taken_since_announce = 0
	intents[foe.id] = [intent, aimed]
	retargeted.erase(foe.id)
	if not aimed.is_empty():
		aim_spot[foe.id] = by_id(aimed[0]).place


func _covered() -> Array:
	var party := all.filter(func(x): return x.side == "PARTY" and x.standing())
	if not party.any(func(x): return x.place.x == FRONT):
		return []
	return party.filter(func(x): return x.place.x == BACK)


# 285: a pounce from the back row ends in front; the friend leapt over steps back into its place.
## 2188.4 Teil 2 (Chef 06.12.: „1a“): wer aus der hinteren Reihe zum Nahangriff losgeht, tauscht sofort nach vorn, auch ohne Wurf (863)
func _vor_beim_gehen(foe: Fighter, intent: Dictionary) -> void:
	if intent.get("effect", "") == "POUNCE" or (foe.side == "FOES" and String(foe.b.get("art", "nah")) == "nah"):
		_leap_forward(foe)


func _leap_forward(foe: Fighter) -> void:
	if foe.gegriffen_von != "":     # 870.5 Griff: kommt nicht vom Fleck
		return
	if foe.place.x != BACK:
		return
	var ahead := all.filter(func(x): return x.side == foe.side and x != foe and x.standing() and x.place.x == FRONT)
	var over = null
	for x in ahead:
		if x.place.y == foe.place.y:
			over = x
			break
	if over == null and not ahead.is_empty():
		over = ahead[0]
	var to = null
	if over != null:
		to = over.place
	else:
		var s := Vector2i(FRONT, foe.place.y)
		if not all.any(func(x): return x.side == foe.side and x.place == s and x.standing()):
			to = s
		else:
			for sp in SPOTS:
				if sp.x == FRONT and not all.any(func(x): return x.side == foe.side and x.place == sp and x.standing()):
					to = sp
					break
	if to == null:
		return
	for x in all:
		if x.side == foe.side and x != foe and x != over and x.place == to:
			x.place = foe.place
			break
	if over != null:
		over.place = foe.place
	foe.place = to


func _free_foe_spot(back := false):
	var free := []
	for s in SPOTS:
		if not all.any(func(x): return x.side == "FOES" and x.place == s and x.standing()):
			free.append(s)
	if back:
		for s in free:
			if s.x == BACK:
				return s
	return free[0] if not free.is_empty() else null


## 1049 (Sokrates 12.11.: jede Art ohne eigenen Zweig fiel auf „Stich“ zurück): die Absichten je Art stehen in werte.json
## „absichten“ „je_art“ als Liste [Kennung, Anzahl, Bedingung?] (Kennung = I_<KENNUNG>), eine Zeichenkette verweist auf eine andere
## Art, „_sonst“ gilt für den Rest. Gewürfelt wird nur, wenn mehr als eine Absicht in Frage kommt (wie bisher). Die erzwungenen Züge
## des Probekampfs (1020.2 C) bleiben hier.
func _pick_intent(foe: Fighter) -> Dictionary:
	var id := art_of(foe.monster)
	if not kerbe and (id == WOLF or id == DIRE_WOLF) and test_gegnerzug == "pounce":     # 1020.2 C; mit Kerben in kerbe.gd planen
		test_gegnerzug = ""
		test_erzwungen.append("pounce")
		return I_POUNCE
	if not kerbe and id == GRAK and test_gegnerzug == "heavy":     # 1020.2 C; mit Kerben in kerbe.gd planen (sonst verbraucht die alte Ansage das Erzwingen vor der ersten Runde, RING949 Filmuhr)
		test_gegnerzug = ""
		test_erzwungen.append("heavy")
		return I_HEAVY
	if not kerbe and id == KROGG and test_gegnerzug == "paw":     # 1603: Beleg Kroggs Prankenhieb (Bild und Film), wie 1020.2 C
		test_gegnerzug = ""
		test_erzwungen.append("paw")
		return I_PAW
	var T: Dictionary = BrsKampf.w().get("absichten", {}).get("je_art", {})
	var e = T.get(id, T.get("_sonst", [["stab", 1]]))
	for i in 4:     # Verweis auf eine andere Art (Schamane wie Goblin)
		if e is String:
			e = T.get(e, T.get("_sonst", [["stab", 1]]))
	var can := []
	for x in e:
		if (x as Array).size() > 2 and not _absicht_gilt(foe, String(x[2])):
			continue
		var a = get("I_" + String(x[0]).to_upper())
		if a == null:
			continue
		for n in int(x[1]):
			can.append(a)
	if can.is_empty():
		return I_STAB
	return can[0] if can.size() == 1 else dice.pick(can)


## 1049: Bedingungen der Absichtstabelle (werte.json „absichten“ „_bedingungen“)
func _absicht_gilt(foe: Fighter, b: String) -> bool:
	match b:
		"rudel":     # zwei Wölfe stehen, keiner kreist schon, der Held hat gewählt; die Leibwache (nicht angreifbar) kreist nicht (986 (3))
			var others := all.filter(func(x): return x.side == "FOES" and x.standing() and wolfig(x.monster)).size()
			var circling := intents.values().any(func(p): return p[0].effect == "CIRCLE")
			return others >= 2 and not circling and chosen and foe.angreifbar()
		"reihe":
			return not _covered().is_empty()
		"nicht_versteckt":
			return not foe.hidden
		"ruf":
			return called < CALL_MAX and _free_foe_spot() != null
		"halbes_leben":
			return foe.hp * 2 < foe.max_hp
		"netz":     # 1589.2 Rollenwechsel (DESIGN-GEGNER.md 4): Netz nur in der Rolle Fernkampf
			var t: Fighter = find(String(arena_ziel.get(foe.id, "")))
			return not arena_an or t == null or Arena.rolle_jetzt(self, foe, t) == "fern"
	return false


func _say_announce(foe: Fighter) -> void:
	if not intents.has(foe.id):
		return
	var intent: Dictionary = intents[foe.id][0]
	if intent.effect == "GROWL" or intent.effect == "FLEE":     # 1589.2: die Flucht sagt _flucht_ansagen an
		return
	var aimed: Array = intents[foe.id][1]
	var target: String = by_id(aimed[0]).name(lang) if not aimed.is_empty() else ""
	var nm: String = intent.name[lang]
	if intent.effect in AT_TARGET:
		nm = nm + " " + fmt(X.MSG130_AT, lang, [target])
	_say(fmt(X.MSG72_ANNOUNCES, lang, [foe.name(lang), nm]), foe.id)
	var key := "MSG130_SIGN_" + str(intent.id).to_upper()
	if TX.has(key):
		_say(fmt(pick(key), lang, [foe.name(lang), "", target]), foe.id)
	# 1296 (Chef 15.11., 14:48, Build 287: „was der Hinweis soll, wenn ich ja eh nicht wechseln kann“): die Eingebung zu Anspringen
	# und Flanke rät dem Helden zum Wechsel. Am Rechner nachgestellt: die erste Ansage kam zu Beginn, die Wölfe sprangen, bevor der
	# Held einen Zug hatte. Jetzt nur, wenn der Held vor dem Ansager noch am Zug ist und wechseln kann (nicht angesprungen am Boden,
	# nicht im Netz: Aufstehen kostet den halben Zug); sonst wartet sie auf eine Ansage, bei der der Wechsel geht
	# 785.12 (alt SkirmishScreen 582–585, MarsTips firstRing): die erste Ansage mit Ring gegen eine Figur, die der Spieler steuert,
	# erklärt das Zeichen einmal je Spielstand im Bericht, vor dem Schlag und vor der Eingebung (STORY-BRS-KAMPF.md 1048: „zuerst
	# [219T.erster], in der nächsten Zeile [830.sprung]“)
	if intent.ring and not gesehen.has(GESEHEN_RING) and aimed.any(_selbst_gesteuert):
		gesehen[GESEHEN_RING] = true
		_say(MSG219_ERSTER[lang], null, null, 0, null, false, false, "RING_ERSTER")
	if str(intent.id) in WECHSEL_RAT and not _held_kann_vorher_wechseln(foe):
		return
	_eingebung(str(intent.id))


## 785.12: eine Figur der Gruppe, die der Spieler selbst steuert (ihr Ring wird gefragt, _foe_turn)
func _selbst_gesteuert(id) -> bool:
	var a = find(String(id))
	return a != null and a.side == "PARTY" and not a.auto and not _piloted(a)


## 1296: Eingebungen, die zum Wechsel raten
const WECHSEL_RAT := ["pounce", "flank"]
var eroeffnung := false    # 1296: Ansagen zu Beginn, noch niemand hat gezogen

## 1296: kommt der Held vor dem nächsten Zug von [foe] noch dran, und kann er dann wechseln?
func _held_kann_vorher_wechseln(foe: Fighter) -> bool:
	var held_f: Variant = find("hero")
	if held_f == null or not held_f.standing() or held_f.held or order.is_empty():
		return false
	var n := order.size()
	# sagt der an, der gerade gezogen hat, kommt er erst nach einer Runde wieder; zu Beginn hat noch niemand gezogen
	var ab := turn + 1 if order[turn % n] == foe and not eroeffnung else turn
	for i in n:
		var f: Fighter = order[(ab + i) % n]
		if f == foe:
			return false
		if f == held_f:
			return true
		# 1296 (t289.3 ✗, Chef 15.11., 20:47: Eingebung nach der Ansage von Wolf 3, dann sprangen Wolf 1 und Wolf 2, bevor der Held
		# zog): springt vor dem Zug des Helden noch ein anderer Gegner mit angesagtem Sprung oder Flanke, kommt sie erst bei dessen
		# Ansage, unmittelbar vor dem Zug des Helden
		if f != foe and f.side != held_f.side and f.standing() and intents.has(f.id) and str(intents[f.id][0].id) in WECHSEL_RAT:
			return false
	return false


## 840, 986: Eingebung des Helden zu einer Ansage, einmal je Spielstand, gleich nach ihrer ersten Zeile im Bericht
func _eingebung(id: String) -> void:
	var nr := GESEHEN_EINGEBUNG + id
	if EINGEBUNG.has(id) and not gesehen.has(nr):
		gesehen[nr] = true
		_say(EINGEBUNG[id][lang], null, null, 0, null, false, false, "EINGEBUNG")


## [neu]: Kennung → Punkt; der einzige Weg, Punkte zu ändern: die gelesenen bleiben, die neuen gelten ab sofort (tests/mars_faden.gd)
func punkte_setzen(neu: Dictionary) -> void:
	arena_punkte = arena_punkte.merged(neu, true)


## [g] kommt in den Kampf, am Zug gleich nach [nach]
func _einreihen(g: Fighter, nach: Fighter) -> void:
	all = all + [g]
	var folge := order.duplicate()
	folge.insert(folge.find(nach) + 1, g)
	order = folge


## [weg] (gefallen) verlässt Kämpferliste und Zugfolge, sein Platz wird neu besetzt
func _streichen(weg: Fighter) -> void:
	var alle := all.duplicate()
	alle.erase(weg)
	var folge := order.duplicate()
	if folge.find(weg) < turn:
		turn -= 1
	folge.erase(weg)
	all = alle
	order = folge


func _summon(by: Fighter) -> void:
	var scout := called >= 1
	var spot = _free_foe_spot(scout)
	if spot == null:
		return
	for gone in all:
		if gone.side == "FOES" and gone.place == spot:
			_streichen(gone)
			break
	var m: Dictionary = monsters[SCOUT if scout else CALLED]
	called += 1
	var g := monster_fighter("gob%d" % called, spot, m, dice.roll_expr(m.hp))
	_brs_kaempfer(g)     # 478
	g.initiative = _initiative(g)
	g.called_in = true
	var kin := all.filter(func(x): return x.monster != null and x.monster.id == m.id)
	if not kin.is_empty():
		var top := 0
		for k in kin:
			if k.nr == 0:
				k.nr = 1
		for k in kin:
			top = maxi(top, k.nr)
		g.nr = maxi(numbered.get(m.id, 0), top) + 1
	numbered[m.id] = maxi(numbered.get(m.id, 0), g.nr)
	_einreihen(g, by)
	_say(fmt(X.MSG72_ANSWERS, lang, [[m.de, m.en][lang]]), g.id)
	if kerbe and gk != null:     # im Kerbenweg plant der Gerufene mit der nächsten Runde (kerbe.gd aufnehmen)
		gk.aufnehmen(g)
		return
	announce(g)
	_say_announce(g)     # 986 (2): auch der Gerufene sagt im Bericht an (und bringt so seine Eingebung)


func _hurt(t: Fighter, full: int, by: String, text: String, roll = null, wound := false, status_id := "", status_art := "") -> void:
	var dmg := int(full * quick_harm()) if quick_run and t.side == "PARTY" else full
	var floor_hp := 1 if (not chosen and t.side == "PARTY" and t.hp > 0) or (held_unsterblich and t == lead()) else 0
	# 534 (alt Battle.hitHero, Rasse Orkblütig): einmal je Kampf bleibt er mit 1 TP stehen
	var unerbittlich := floor_hp == 0 and t.side == "PARTY" and _volk(t) == "Orkblütiger" \
			and t.hp > 0 and t.hp <= dmg and not relentless_used.has(t.id)
	if unerbittlich:
		relentless_used[t.id] = true
		floor_hp = 1
	# 506 (alt Battle.dealDamage): Untotenzähigkeit des Wiedergängers
	var zaeh: bool = floor_hp == 0 and t.side == "FOES" and t.monster != null and str(t.monster.get("special", "")) == "UNDEAD_FORTITUDE" and not t.kein_zaeh \
			and t.hp > 0 and t.hp <= dmg and by != "" and not krit_jetzt \
			and _zaeh_haelt(t, dmg)
	if zaeh:
		floor_hp = 1
	t.hp = maxi(t.hp - dmg, floor_hp)
	_say(text, by if by != "" else null, t.id, dmg, roll, false, wound, "", status_id, status_art)
	if unerbittlich:
		_say(fmt(MSG534_RELENTLESS, lang, [t.name(lang)]), t.id)
	if zaeh:
		_say(fmt(MSG506_FORTITUDE, lang, [t.name(lang)]), t.id)
	if t.standing():
		# Regel 19 Taumeln (1352a A): im Kerbensystem bricht jeder Schaden seit der Ansage den großen Schlag (kerbe.gd taumeln); die
		# alte Regel unten gilt dort nicht (kerbe.gd _absicht: nie brechbar über das alte Feld)
		if kerbe and gk != null and t.side == "FOES" and not t.gl.is_empty():
			gk.taumeln(t, dmg)
			return
		# 296.2: no one's blow (a status hurting at the turn's start) breaks no intent
		if by == "" or not intents.has(t.id):
			return
		var plan: Array = intents[t.id]
		t.taken_since_announce += dmg
		if (plan[0].breakable and t.taken_since_announce * BREAK_SHARE >= t.max_hp) or (plan[0].break_any and dmg > 0):
			intents.erase(t.id)
			_say(fmt(pick("MSG72_BROKEN"), lang, [t.name(lang), plan[0].name[lang]]), null, t.id)
		return
	if t.side == "FOES":
		intents.erase(t.id)
		_say(fmt(wolf(t, "MSG279_WOLFFALLS", "MSG72_FALLS"), lang, [t.name(lang)]), null, t.id, 0, null, false, false, "FOE_FALLS")
		if t.kein_zaeh:     # 870.5 Gegenwirkung Zombie
			_say(fmt(MSG870_GEGEN_ZOMBIE, lang, [t.name(lang)]), null, t.id)
		_pack_flees(t)
		if arena_an:     # 1589.2 Abschnitt 6: wer jetzt flieht, sagt es an
			for x: Fighter in all.filter(func(y: Fighter) -> bool: return y.side == "FOES" and y.standing()):
				_flucht_ansagen(x)
	elif t == all[0]:
		_say(fmt(pick("MSG72_HEROFALLS"), lang, [t.name(lang)]), null, t.id, 0, null, false, false, "HERO_FALLS")
		outcome = "LOST"
		return
	else:
		knockouts += 1
		_say(fmt(pick("MSG72_KNOCKEDOUT"), lang, [t.name(lang)]), null, t.id, 0, null, false, false, "KNOCKED_OUT")
	if not all.any(func(x): return x.side == "FOES" and x.standing()):
		outcome = "WON"


## 399.2a: when [leader] falls, those who follow it run (Packs.kt flee: one line for all, as in the old fight)
## 1589.2 (DESIGN-GEGNER.md 6): das Rudel flieht erst, wenn auch die Hälfte besiegt ist, angesagt (_flucht_ansagen); sofort wie bisher
## nur, wer nicht angreifbar ist (Grimmzahns Leibwache: sonst stünde sie nach seinem Fall unbesiegbar da)
func _pack_flees(leader: Fighter) -> void:
	var first := true
	for f: Fighter in all.filter(func(x: Fighter) -> bool: return x.side == "FOES" and x.standing() and x.follows == leader.id and x.gegriffen_von == "" and (not arena_an or not x.angreifbar())):     # 870.5 Griff
		f.fled = true
		intents.erase(f.id)
		_say(str(f.monster.flee[lang]) if first and f.monster.has("flee") else "", null, f.id, 0, null, false, false, "FOE_FLEES")
		first = false


## 1589.2: hat [foe] die Flucht schon angesagt?
func _flieht(foe: Fighter) -> bool:
	return intents.has(foe.id) and intents[foe.id][0].effect == "FLEE"


## 1589.2 (DESIGN-GEGNER.md 6): flieht [foe] jetzt (arena.gd flucht_grund), sagt er es einen Zug vorher an; true, wenn angesagt
func _flucht_ansagen(foe: Fighter) -> bool:
	if _flieht(foe) or foe.gegriffen_von != "":
		return _flieht(foe)
	var grund := Arena.flucht_grund(self, foe)
	if grund == "":
		return false
	flucht_grund[foe.id] = grund
	flucht_offen[foe.id] = [zuege, standing_of("PARTY").map(func(x: Fighter) -> String: return x.id)]
	intents[foe.id] = [I_FLEE, []]
	retargeted.erase(foe.id)
	_say(fmt(X.MSG72_ANNOUNCES, lang, [foe.name(lang), I_FLEE.name[lang]]), foe.id)
	if grund == "allein" or grund == "ratte":
		_say(fmt(MSG1601_ANSAGE, lang, [foe.name(lang)]), foe.id)
	return true


func _ebene_an() -> bool:     # 2188.4 (C, Chef 06.12.): auch mit Kerben; die Kerben geben die Felder, die Ebene geht sie
	return arena_an


func _ebene() -> RefCounted:
	if ebene == null:
		ebene = load("res://regeln/ebene.gd").fuer(self)
	return ebene


## 1589.2: hatte jeder Stehende der Gruppe seit der Ansage von [foe] einen Zug?
func _flucht_bereit(foe: Fighter) -> bool:
	return not flucht_offen.has(foe.id) or not flucht_offen[foe.id][1].any(func(id: String) -> bool: return find(id) != null and find(id).standing())


## 1589.2: nach seinem Zug ist er fort; wer aus demselben Grund (Rudel, Grak) angesagt hat und bereit ist, läuft mit, eine Zeile für alle
func _fort(foe: Fighter) -> void:
	var grund := String(flucht_grund.get(foe.id, ""))
	var mit := [foe]
	if grund == "rudel" or grund == "grak":
		mit = all.filter(func(x: Fighter) -> bool: return x.side == "FOES" and x.standing() and _flieht(x) and _flucht_bereit(x) and String(flucht_grund.get(x.id, "")) == grund)
		if not foe in mit:
			mit.append(foe)
	var zeile := fmt(MSG1601_RUDEL if grund == "rudel" else (MSG1601_GRAK if grund == "grak" else MSG1601_FORT), lang, [foe.name(lang)])
	var erst := true
	for x: Fighter in mit:
		# 2188.2 (d): Flucht bis zum Rand. Schritt 3 (R3; Chef 08.12., 10:20 Frage 5): nur durch einen Ausgang; wer keinen Weg
		# dorthin hat (Sackgasse), bleibt und behält die Ansage (er versucht es im nächsten Zug wieder)
		# (5a): kein freier Weg: Durchbruch (Chef 14.12., 07:24 „Eine Regel für alle“); unterwegs Freischläge der Gruppe
		if _ebene_an() and not _flucht_mit_weg(x):
			if x != foe or not x.standing():
				continue
			return
		if not x.standing():
			continue
		x.fled = true
		x.von_selbst = true
		intents.erase(x.id)
		_say(zeile if erst else "", null, x.id, 0, null, false, false, "FOE_FLEES")
		erst = false
	if not all.any(func(x: Fighter) -> bool: return x.side == "FOES" and x.standing()):
		outcome = "WON"


## Größe beim Treffen (Chef 10.12., 07:38: „ob unsere natürliche Größe halt auch beeinflusst, wie leicht ich getroffen werden kann“,
## auch mit Hindernissen und Deckung; kein Extra-Ausgleich): Prozentpunkte auf die Trefferchance von [f] gegen [t] nach der Fläche,
## die [f] vom Ziel sieht (ebene.gd groesse_punkte). Ohne Ebene oder solange arena.groesse.wirkung 0 ist (Stärke entscheidet der Chef): 0
## (7) Teil A (Chef 11.12., 10:57 „dann schlage ich ja die Deckung“; 14.12., 22:13, 42 A: volle Deckung schützt ganz): die Deckung
## des Ziels zum Angriff, der gerade gewürfelt wird (ebene.gd deckung, dazu von und auf); {} ohne. _say und fehl_text lesen sie
var deck_letzt := {}


## die Trefferchance (0..1) von [f] gegen [t] hinter seiner Deckung: bei voller Deckung 0; merkt die Deckung für die Meldung
func deckung_chance(f: Fighter, t: Fighter, chance: float) -> float:
	deck_letzt = {}
	if f == null or t == null or not _ebene_an():
		return chance
	var d: Dictionary = _ebene().deckung(f, t)
	if d.is_empty():
		return chance
	d["von"] = f.id
	d["auf"] = t.id
	deck_letzt = d
	return 0.0 if bool(d["voll"]) else chance


## ein gewürfelter Schlag (BrsKampf.schlag) hinter voller Deckung trifft nicht
func _deckung_schlag(f: Fighter, t: Fighter, e: Dictionary) -> Dictionary:
	if deckung_chance(f, t, 1.0) == 0.0:
		e["treffer"] = false
		e["chance"] = 0
		e["kritisch"] = false
		e["glueck"] = false
		e["schaden"] = 0.0
	return e


## Ausgang „Deckung im Weg“: der Fehlwurf [roll] von [von] auf [auf] ging an die Deckung, wenn sie voll war oder der Wurf ohne
## ihren Abzug getroffen hätte (Ableitung wie fehl_art, ohne neue Zahl)
func deckung_fehl(von: Variant, auf: Variant, roll: Variant) -> bool:
	if deck_letzt.is_empty() or von == null or auf == null or String(deck_letzt["von"]) != String(von) or String(deck_letzt["auf"]) != String(auf):
		return false
	if not (roll is Array) or (roll as Array).size() <= 4 or String(roll[0]) != "BRS" or bool(roll[4]):
		return false
	return bool(deck_letzt["voll"]) or float(roll[1]) <= float(roll[3]) + float(deck_letzt["punkte"])


func groesse_bonus(f: Fighter, t: Fighter) -> float:
	if f == null or t == null or not _ebene_an() or float(Arena.w().get("groesse", {}).get("wirkung", 0.0)) == 0.0:
		return 0.0
	return _ebene().groesse_punkte(f, t)


## One message with the state right after it, for the screen (SkirmishEvent).
func _say(text: String, actor = null, target = null, damage := 0, roll = null, answer := false, wound := false, cue := "", status_id := "", status_art := "") -> void:
	var hp := {}
	var places := {}
	var sp := {}
	for f in all:
		hp[f.id] = f.hp
		places[f.id] = f.place
		sp[f.id] = f.sp
	var e := {
		"text": text, "actor": actor, "target": target, "damage": damage, "hp": hp, "places": places,
		"intents": intents.duplicate(), "roll": roll, "queue": queue(), "sp": sp, "answer": answer, "wound": wound,
		"spell": casting, "cue": cue if cue != "" else null,
		"status": _statuses(), "gute": _gute_effekte(), "hidden": _hidden(), "wucht": wucht if wucht != "" else null,
	}
	if hinterhalt_jetzt:
		e["hinterhalt"] = true
	if zauber_treffer != "":     # kampfuebung.gd: der Treffer übt die Schule des Zaubers, nicht die Waffe
		e["zauber"] = zauber_treffer
	if cue == "DRINK" and trank_jetzt != "":     # Samuel 14.12.: welcher Trank (das Bild zeigt die Flasche in seiner Farbe)
		e["item"] = trank_jetzt
	if cue == "KERBE_NEBENHAND":     # K1-165: was er jetzt hält (das Feld der Kerbe nennt es)
		e["item"] = nebenhand_jetzt
	if status_id != "":
		e["status_id"] = status_id
		if status_art != "":
			e["status_art"] = status_art
	# 438a, F10 (Chef 13.12., 12:20: kein „daneben“): ein Fehlwurf gegen einen Helden nennt seinen Ausgang (fehl_art): Ausweichen,
	# wenn er auch ohne Abwehr verfehlt hätte, sonst Schild oder Waffe nach dem besten Wert der Regel (abwehr_name)
	if ist_angriff(roll) and casting == null and target != null and (abwehr_name(String(target)) != "" or gegner_pariert(String(target))):     # (10) 2b: auch bewaffnete Gegner
		var fa2 := fehl_art(String(target), roll, cue, angriffsart(find(String(actor)) if actor != null else null))
		if fa2 != "":
			e["fehl"] = fa2
	if deckung_fehl(actor, target, roll):     # (7) Teil A: der Angriff ging an die Deckung, das Ziel wehrt nicht ab und weicht nicht aus
		e["fehl"] = "Deckung"
		e["deckung"] = {"p": deck_letzt["p"], "hoehe": deck_letzt["hoehe"], "name": deck_letzt["name"]}
	if ist_angriff(roll) and bool(roll[4]) and BrsKampf.Brs.letzter_abgefangen:     # (10) Rüstung fängt ab: Funken, kein Blut (Regel 22)
		e["ruestung"] = true
		e["wound"] = false
		BrsKampf.Brs.letzter_abgefangen = false
	if ist_angriff(roll) and damage > 0 and wound:
		if BrsKampf.Brs.letzter_streif:
			e["streif"] = true
		BrsKampf.Brs.letzter_streif = false
	if ebene != null:     # 2188.4: die Schritte der Ebene seit der letzten Meldung und die Punkte danach, das Bild spielt sie ab
		# Vorstoß B (Chef 10.12., 06:09): ein Schlag ohne Zug der Ebene (Kerbensystem) bekommt Punkt, Blick und Vorstoß aus der Ebene
		# nur, wenn ein Bild zuhört (brs_kampf_478 lief ohne Bild 548 s statt 163 s)
		if _ebene_an() and listener.is_valid() and not quick_run and ist_angriff(roll) and casting == null and actor != null and target != null:
			var fa: Variant = find(actor)
			var ft: Variant = find(target)
			if fa != null and ft != null and fa.side != ft.side:
				var sg: Dictionary = ebene.schlag(fa, ft)
				if not sg.is_empty():
					e["schlag"] = sg
		var w: Dictionary = ebene.wege_nehmen()
		if not w.is_empty():
			e["wege"] = w
		e["punkte"] = arena_punkte.duplicate()
		if _ebene_an():     # 2.3: wohin jeder nach dieser Meldung schaut; das Bild der Gruppe dreht dorthin (kampfort.gd _blicke_setzen)
			e["blicke"] = ebene.blicke_jetzt(true)
			if not ebene.blicke_gesperrt.is_empty():
				e["blicke_gesperrt"] = ebene.blicke_gesperrt.duplicate()
			if not ebene.angreifer_von.is_empty():
				e["angreifer_von"] = ebene.angreifer_von.duplicate()
	if kerbe and gk != null:     # 930.7: die Kerben der Gruppe, wie sie mit dieser Meldung stehen (kampf/kerbbild.gd)
		e["gl"] = gk.bild()
	_log.append(e)
	if not quick_run and listener.is_valid():
		_ansagen_gezeigt = e.intents
		listener.call(e)


## 566: who stands in the shadows now (hidden until its next turn), for the figure seen only dimly.
func _hidden() -> Dictionary:
	var out := {}
	for f in all:
		if f.hidden:
			out[f.id] = true
	return out


## 296.2: the statuses of each figure that has any, with the turns left, for their signs on the screen.
func _statuses() -> Dictionary:
	var out := {}
	for f in all:
		if not f.status.is_empty():
			out[f.id] = f.status.duplicate()
	return out


func _gute_effekte() -> Dictionary:
	var out: Dictionary = {}
	for f: Fighter in all:
		var lst: Array[String] = []
		if f.trank.has("Steinhaut"):
			lst.append("STEINHAUT")
		if f.trank.has("Berserkertrank"):
			lst.append("BERSERKER")
		if f.bann_genutzt or f.haut_genutzt or f.schutz > 0.0:
			lst.append("WARD")
		if not lst.is_empty():
			out[f.id] = lst
	return out


# ---------------------------------------------------------------- 478: Schläge nach dem BRS (Modell D, brs_kampf.gd)

## 438a (Chef 11.12., 10:56): womit die Figur [id] einen Nahangriff nach der Regel abwehrt: der beste Wert aus Ausweichen, Schild und
## halber Waffenfertigkeit (BrsKampf.held_abwehr) als „Ausweichen“, „Schild“ oder „Waffe“; "" für Gegner (ihre Abwehr ist nur eine Zahl)
## 438a, F10 (Chef 13.12., 12:20: „Danebenbisse gibt es nicht. Ein Danebenbiss würde heißen, dass er abgewehrt wird oder der Held
## ausweicht … Also muss es eine Reaktion auf der anderen Seite geben“; DESIGN-KAMPF.md F10, 25.11.: nie ein Schlag, Biss oder Stich
## ins Leere, für alle Angreifer): der Ausgang eines Fehlwurfs gegen [id], „Ausweichen“, „Schild“ oder „Waffe“; „“ ohne Fehlwurf.
## Hätte der Wurf auch ohne Abwehr verfehlt (Wurf über Chance + Abwehrwert × trefferchance_je_punkt; Ableitung Sokrates 11.12., 11:27,
## ohne neue Zahl), weicht das Ziel aus, sonst wehrt es mit dem ab, was die Regel als besten Wert nimmt (abwehr_name). Der perfekte
## Ring („EVADED“) ist Ausweichen. Monster weichen aus (Chef 13.12., 16:57 „4 Ja“)
## [art]: die Art des Angriffs („nah“, „fern“, „zauber“; angriffsart). Gegen einen Helden gibt es die Parade mit der Waffe nur im
## Nahkampf (BrsKampf.held_abwehr); ein Fehlschuss ist Ausweichen oder Schild (Fund Homer 27.12.)
func fehl_art(id: String, roll: Variant, cue := "", art := "nah") -> String:
	if not (roll is Array) or (roll as Array).size() <= 4 or String(roll[0]) != "BRS" or bool(roll[4]):
		return ""
	var an := abwehr_name(id, art)
	if cue == "EVADED":
		return "Ausweichen"
	if gegner_pariert(id):     # (10) 2b: bewaffnete Gegner parieren den knappen Teil des Fehlbereichs (Anteil aus werte.json)
		var ug := (float(roll[1]) - float(roll[3]) - 1.0) / maxf(1.0, 100.0 - float(roll[3]))
		if ug >= float(BrsKampf.w()["kampf"].get("parade_anteil_gegner", 0.0)):
			return "Ausweichen"
		if art != "nah" and not find(id).gegner_schild:     # wie beim Helden: die Waffe pariert nur den Nahangriff
			return "Ausweichen"
		return "Schild" if find(id).gegner_schild else "Waffe"     # Chef 17.12., 11:38: wer einen Schild hat, wehrt mit dem Schild ab
	if an == "":
		return "Ausweichen"
	var ft2: Variant = find(id)
	var wt2: Variant = ft2.weapon()
	var tw2 := BrsKampf.waffe_held(ft2.b, wt2 if wt2 != null else ft2.hero.main, ft2.zweite())
	if an != "Schild":     # Regel 23 (Chef 15.12., 19:16 „90b.“): der Fehlschlag wird im Verhältnis Ausweichwert zu Paradewert aufgeteilt
		if art != "nah":     # kein Nahangriff: die Waffe pariert nicht
			return "Ausweichen"
		var ws2: Variant = wt2 if wt2 != null else ft2.hero.main
		var pw := BrsKampf.parade_bild_wert(ft2.b, tw2, String(ws2.get("id", "")) if ws2 is Dictionary else "")
		if pw <= 0.0:
			return "Ausweichen"
		var aw := maxf(0.0, BrsKampf.ausweich_wert(ft2.b))
		var u := (float(roll[1]) - float(roll[3]) - 1.0) / maxf(1.0, 100.0 - float(roll[3]))     # Lage im Fehlbereich, 0 = knapp verfehlt
		return "Waffe" if u < pw / (pw + aw) else "Ausweichen"     # knapp verfehlt = pariert; kein neuer Wurf, die Trefferchance bleibt
	var wert := float(BrsKampf.held_abwehr(ft2.b, art, tw2, ft2.schild_in_hand())[1])
	var ohne := float(roll[3]) + wert * float(BrsKampf.w()["kampf"]["trefferchance_je_punkt"])
	return "Ausweichen" if float(roll[1]) > ohne else an


## F10: die Zeile im Kampfbericht zu einem Fehlangriff von [f] auf [t]; sie nennt denselben Ausgang, den das Bild zeigt (fehl_art)
const FEHL_ZEILE := {"Schild": "SCHILD", "Waffe": "WAFFE"}
func fehl_text(f: Fighter, t: Fighter, roll: Variant) -> String:
	if deckung_fehl(f.id, t.id, roll):
		return fmt(pick("MSG279_FEHL_DECKUNG"), lang, [f.name(lang), t.name(lang)])
	var z: String = FEHL_ZEILE.get(fehl_art(t.id, roll, "", angriffsart(f)), "AUS")
	return fmt(wolf(f, "MSG279_WOLFFEHL_" + z, "MSG279_FEHL_" + z), lang, [f.name(lang), t.name(lang)])


## (10) die Zeile zum Treffer von [f] auf [t] mit [n] Schaden: „Rüstung fängt ab“ (Regel 22, [279.ruestung]), Streifer ([279.streif],
## Chef 15.12., 13:50 „68 ja.“) oder der gewöhnliche Treffer; liest, was Brs.endschaden zuletzt gerechnet hat
func treffer_zeile(f: Fighter, t: Fighter, n: int) -> String:
	if BrsKampf.Brs.letzter_abgefangen:
		return fmt(pick("MSG279_RUESTUNG"), lang, [f.name(lang), t.name(lang)])
	if BrsKampf.Brs.letzter_streif and n > 0:
		return fmt(wolf(f, "MSG279_WOLFSTREIF", "MSG279_STREIF"), lang, [f.name(lang), t.name(lang), n])
	return fmt(wolf(f, "MSG279_WOLFHITS", "MSG72_HITS"), lang, [f.name(lang), t.name(lang), n])


## (10) 2b (Chef 15.12., 13:48; 17.12., 10:21 „für die Parade brauche ich natürlich die Waffen“): ob der Gegner [id] mit einer
## Nahkampfwaffe pariert (werte.json kampf „parade_gegner“, nach der Art, nicht dem Körper: Schamane und Späher tragen den Goblinkörper)
func gegner_pariert(id: String) -> bool:
	var t: Variant = find(id)
	if t == null or t.monster == null:
		return false
	var arten: Array = BrsKampf.w()["kampf"].get("parade_gegner", [])
	return art_of(t.monster) in arten


## die Art des Angriffs von [f], wie die Rechnung sie nimmt (kerbe.gd auf_held): bei Gegnern aus dem Regelblatt, beim Helden nach
## der Waffe in der Hand (Fernwaffe: „fern“), sonst „nah“
func angriffsart(f: Variant) -> String:
	if f == null:
		return "nah"
	if f.monster == null:
		var w = f.weapon()
		return "fern" if w != null and bool(w.ranged) else "nah"
	return String(f.b.get("art", "nah")) if not (f.b as Dictionary).is_empty() else "nah"


func abwehr_name(id: String, art := "nah") -> String:
	var t: Variant = find(id)
	if t == null or t.hero == null or (t.b as Dictionary).is_empty():
		return ""
	var wt = t.weapon()
	var tw := BrsKampf.waffe_held(t.b, wt if wt != null else t.hero.main, t.zweite())
	var nm := String(BrsKampf.held_abwehr(t.b, art, tw, t.schild_in_hand())[0])
	var ws: Variant = wt if wt != null else t.hero.main
	if art == "nah" and nm == "Ausweichen" and BrsKampf.parade_bild_wert(t.b, tw, String(ws.get("id", "")) if ws is Dictionary else "") > 0.0:     # Regel 23: wer eine Nahkampfwaffe führt, pariert anteilig (fehl_art)
		return "Waffe"
	return nm if nm in ["Ausweichen", "Schild"] else "Waffe"


## Vorteil und Nachteil des MARS (mode −1..1) und Segen, Sättigung, Schwächung als Prozentpunkte der Trefferchance
func _brs_bonus(mode: int, prozent: float) -> float:
	return float(mode) * absf(BrsKampf.nachteil()) + prozent


## 870.6: Prozentpunkte auf die Trefferchance aus Verlangsamt, Geschwächt, Sättigung (werte.json „zustaende“ „treffer“)
func _treffer_mod(f: Fighter, nur_satt := false) -> float:
	var t: Dictionary = _zw().get("treffer", {})
	var p := float(t.get("satt", 5)) if _fed(f) > 0 else 0.0
	if not nur_satt:
		for st in ["SLOW", "WEAK"]:
			if f.status.has(st):
				p += float(t.get(st, -10))
	return p


## 870.6: Faktor auf den Schaden aus Geschwächt und Sättigung (werte.json „zustaende“ „schaden_faktor“)
func _schaden_faktor(f: Fighter) -> float:
	var s: Dictionary = _zw().get("schaden_faktor", {})
	var x := 1.0
	if f.status.has("WEAK"):
		x *= float(s.get("WEAK", 0.8))
	if _fed(f) > 0:
		x *= float(s.get("satt", 1.1))
	return x


## ob die Fledermaus [t] einem Schlag mit [wsheet] noch ausweichen kann (FLUTTER, nach dem Treffer gewürfelt)
func flattert_vor(t: Fighter, wsheet: Dictionary) -> bool:
	return t.monster != null and art_of(t.monster) == BAT and not bool(wsheet.get("ranged", false))


## Zuschläge auf die Trefferchance eines Waffenschlags, ohne Größe, ohne Wirkung und ohne Würfel: Wurf (_brs_waffe) und Vorschau
## (kerbe.gd aussicht) rechnen hier
func waffe_bonus(f: Fighter, mode: int, wd: Dictionary, mod: Dictionary) -> float:
	var bonus := _brs_bonus(mode, _treffer_mod(f))
	if String(wd.get("art", "nah")) == "fern":
		bonus += float(BrsKampf.w()["kampf"]["fernkampf_treffer_je_wahrnehmung"]) * float(f.b.werte.get("wahrnehmung", 0))
	bonus += float(mod.get("treffer", 0.0)) + f.naechster + _beistand(f)     # 870.5: Kampfhandlung, Finte, Ruhige Hand, Beistand
	return bonus


## dasselbe für einen Zauber mit Angriff: Wurf (_brs_zauber) und Vorschau (kerbe.gd aussicht)
func zauber_bonus(f: Fighter, mode: int) -> float:
	return _brs_bonus(mode, _treffer_mod(f, true)) + _beistand(f)


## K1-138 (Chef 01.01.: „klar muss da stehen, was ankommt“): der Schaden eines Schlags in zwei Teilen, vor den Würfeln (Grund) und
## nach Streuung und Rüstung (Ende). Wurf (_brs_waffe, _brs_zauber, kerbe.gd held_schlag) und Anzeige (kerbe.gd spanne) rechnen hier.
## Grund einer Waffe: Waffe × Güte und Abnutzung + Grundwert (870.6), dann Berserkertrank (2.3c), Finte und Ruhige Hand (K1-017),
## Kampfhandlung [mod] und Pfeilart (K1-120)
func waffe_grund(f: Fighter, wd: Dictionary, zweite: bool, pfeil: Dictionary, mod := {}) -> float:
	var gw = wd.get("grundwert")
	return (float(wd["schaden"]) * BrsKampf.faktor_held(f.b, zweite) + (float(f.b.werte.get(gw, 0)) if gw != null else 0.0)) \
			* berserker_faktor(f) * f.naechster_schaden * float(mod.get("schaden", 1.0)) * float(pfeil.get("schaden", 1.0))


## Grund eines Zaubers [z] (werte.json): Zauber + Grundwert der Schule (952 D), mal Zauberschaden der Ausrüstung (870.6)
func zauber_grund(f: Fighter, z: Dictionary) -> float:
	return (float(z["schaden"]) + float(f.b.werte.get(BrsKampf.zauber_grundwert(String(z["schule"])), 0))) * _zauber_faktor(f)


## Ende einer Kampfhandlung: Schwäche [schw], dann Schwächung und Sättigung als Faktor (870.6)
func waffe_ende(f: Fighter, schaden: float, schw: float) -> int:
	var n := roundi(schaden * schw)
	return maxi(0, roundi(n * _schaden_faktor(f)) if schw > 0.0 else n)


func zauber_ende(f: Fighter, schaden: float, schw: float) -> int:
	return maxi(0, roundi(schaden * schw * (_schaden_faktor(f) if schw > 0.0 else 1.0)))


## Held oder Söldner schlägt mit der Waffe: Fertigkeit der Waffengruppe gegen die Abwehr des Gegners, Schaden (Waffe + Grundwert)
## × (1 + Fertigkeit/100) × Stufenfaktor, kritisch nach zweitem Grundwert und Fertigkeit (952 D), minus Rüstung (sim.py kampf, Held handelt)
func _brs_waffe(f: Fighter, t: Fighter, advantage: bool, cover: bool, with_weapon, mod := {}) -> void:
	var mode := _row_mode(f, t, true, 1 if advantage else 0, cover)
	var w = with_weapon if with_weapon != null else f.weapon()
	var wsheet: Dictionary = w if w != null else f.hero.main
	var W := BrsKampf.w()
	var k: Dictionary = W["kampf"]
	var zweite: bool = f.zweite() if with_weapon == null else w != f.main_weapon()
	var gruppe := BrsKampf.waffe_held(f.b, wsheet, zweite)     # 870.2: Haupt- aus dem Kampfblatt
	var wd: Dictionary = W["waffen"].get(gruppe, W["waffen"]["Faustkampf"])
	var pfeil := f.verbrauche(zweite)
	var grund := waffe_grund(f, wd, zweite, pfeil, mod)
	var bonus := waffe_bonus(f, mode, wd, mod)
	f.naechster = 0.0
	f.naechster_schaden = 1.0
	f.zweite_benutzt = f.zweite_benutzt or zweite     # 3.5: dann nutzt sie ab
	f.geschlagen = true
	var e := {}
	var hit := false
	var flattert := false
	while true:     # ein zweites Mal nur mit Glückskind
		e = BrsKampf.schlag(dice, float(f.b.fert.get(gruppe, 0)), float(t.b.abwehr), grund, float(int(f.b.stufe) - int(t.b.stufe)),
				float(t.b.ruestung) * float(mod.get("ruestung", 1.0)) * float(pfeil.get("ruestung", 1.0)), bonus + groesse_bonus(f, t), BrsKampf.krit_prozent(f.b.werte, gruppe, float(f.b.fert.get(gruppe, 0)))
				+ float(f.b.get("zusatz", {}).get("krit", 0)))     # 870.6: kritisch der Zusatzeigenschaften
		e = _deckung_schlag(f, t, e)
		if held_immer_krit and f == lead() and e.treffer and not e.kritisch:     # Testmenü „Kritisch“
			e.kritisch = true
			e.schaden = float(BrsKampf.Brs.runde(float(e.schaden) * float(k["kritisch_faktor"])))
		hit = e.treffer
		flattert = hit and flattert_vor(t, wsheet) and dice.chance(FLUTTER)
		if flattert:
			hit = false
		if hit or not glueck_nimmt(f, float(e.chance)):
			break
	var info := ["BRS", e.wurf, 0, e.chance, hit, mode, cover and from_back(f), e.kritisch]
	if flattert:
		_say(fmt(MSG535_FLUTTERS, lang, [t.name(lang)]), f.id, t.id, 0, info)
		return
	if not hit:
		_say(fehl_text(f, t, info), f.id, t.id, 0, info)
		return
	var schw := _schwaeche(f, t, wd.get("typ"), info)     # 870.5 (870a 8 A)
	var n := waffe_ende(f, float(e.schaden), schw)
	_vor_treffer(t, wd.get("typ"))
	_hurt(t, n, f.id, treffer_zeile(f, t, n), info, true)
	_gegenwirkung(f, t, wd.get("typ"))
	pfeil_wirkung(f, t, pfeil)
	if not statuses or outcome != "ONGOING" or not t.standing():
		return
	if e.kritisch:
		_krit_folgen(f, t, wsheet)


## K1-120: was die Pfeilart [pfeil] beim Treffer außer dem Schaden tut: ein vorhandener Zustand mit seiner Stärke (werte.json
## „zustaende“); ein neuer Treffer erneuert ihn, wer immun ist, bekommt ihn nicht (_inflict). Beide Wege wie _krit_folgen
func pfeil_wirkung(f: Fighter, t: Fighter, pfeil: Dictionary) -> void:
	if statuses and outcome == "ONGOING" and t.standing() and pfeil.has("zustand"):
		_inflict(t, String(pfeil["zustand"]), int(pfeil["runden"]), null, 1.0, f)


## 296.2: was ein kritischer Waffentreffer außer dem Schaden tut: Klinge blutet, Wucht betäubt die Hälfte der Male (werte.json
## „monsterregeln“ _quelle). Beide Wege (_brs_waffe, kerbe.gd held_schlag)
func _krit_folgen(f: Fighter, t: Fighter, wsheet: Dictionary) -> void:
	if not statuses or outcome != "ONGOING" or not t.standing():
		return
	var type := str(wsheet.get("type", "BLUDGEONING"))
	if type == "SLASHING":
		_inflict(t, "BLEED", 3, null, null, f)
	if type == "BLUDGEONING" and dice.chance(0.5):
		_inflict(t, "STUN", 1)


## 870.5: Zauber mit Angriff nach dem BRS: Fertigkeit der Schule gegen die Abwehr des Ziels, Grundschaden des Zaubers + Grundwert
## der Schule (952 D: Evokation Verstand, Heilmagie Wille), kritisch nach Wille und Schule (Heil- und Schutzmagie nie),
## Schwäche nach der Schadensart (ohne Art keine), Beistand und Sättigung dazu (sim.py, handlungen.py schlag)
func _brs_zauber(f: Fighter, t: Fighter, z: Dictionary) -> void:
	var mode := _row_mode(f, t, false)
	var schule := String(z["schule"])
	var fert := float(f.b.fert.get(schule, 0))
	var grund := zauber_grund(f, z)
	var e := {}
	for i in 30:     # Testmenü „Rettung nie“: Gegner wehren keinen Zauber ab
		e = BrsKampf.schlag(dice, fert, float(t.b.abwehr), grund,
				float(int(f.b.stufe) - int(t.b.stufe)), float(t.b.ruestung), zauber_bonus(f, mode) + groesse_bonus(f, t),
				BrsKampf.krit_prozent(f.b.werte, schule, fert))     # 952 D
		e = _deckung_schlag(f, t, e)
		if e.treffer or not (gegner_ohne_rettung and t.side == "FOES" or glueck_nimmt(f, float(e.chance))):
			break
	var info := ["BRS", e.wurf, 0, e.chance, e.treffer, mode, false, bool(e.kritisch)]
	if not e.treffer:
		_say(fehl_text(f, t, info), f.id, t.id, 0, info)
		return
	var schw := _schwaeche(f, t, z.get("typ"), info)     # 870.5 (870a 8 A)
	var n := zauber_ende(f, float(e.schaden), schw)
	_vor_treffer(t, z.get("typ"))
	_hurt(t, n, f.id, treffer_zeile(f, t, n), info)
	_gegenwirkung(f, t, z.get("typ"))


## 870.5 (870a 8 A, LISTE-BESTIARIUM.md): Faktor der Schadensart [typ] gegen [t] (Schwäche 1,5, Stärke 0,5, immun 0, werte.json
## „schwaeche“); beim ersten Treffer dieser Art auf diese Gegnerart eine Zeile (Homer [870.14.schwach] …), im Kasten ein Wort
func _schwaeche(f: Fighter, t: Fighter, typ, info: Array) -> float:
	if typ == null or String(typ) == "":
		return 1.0
	var x := float(t.b.get("schwaeche", {}).get(String(typ), 1.0))
	if x == 1.0:
		return x
	info.append(x)
	var k := art_of(t.monster) + "|" + String(typ)
	if not schwaeche_gesagt.has(k):
		schwaeche_gesagt[k] = true
		var name: Array = SCHADENSART.get(String(typ), [String(typ), String(typ)])
		var satz: Array = MSG870_SCHWACH if x > 1.0 else (MSG870_STARK if x > 0.0 else MSG870_IMMUN)
		_say(fmt(satz, lang, [t.name(lang), name[lang]]), f.id, t.id)
	return x


## 960 (Homer 954.1; 870d gebilligt 11.11., 07:51: ab Verstand 6 sieht der Held Schwäche, Stärke und Gegenwirkung vorher): die Zeile
## des Ziel-Tipps (langes Drücken auf einen Gegner) nach [870.14.wissen], [870.14.wissen.gegen], [870.14.wissen.unbekannt]
## (STORY-BRS-HELD.md); ohne Verstand 6 erst, wenn in diesem Kampf eine Schwäche oder Stärke der Art genannt wurde oder der Held sie
## aus früheren Kämpfen kennt (Gedächtnis je Held, Flaggen im Spielstand). Ein Bestiarium-Menü gibt es noch nicht.
const MSG960_WISSEN := ["Verwundbar: %s. Widersteht: %s.", "Vulnerable: %s. Resists: %s."]
const MSG960_GEGEN := ["Vorsicht: %s.", "Beware: %s."]
## die beiden Hälften von [870.14.wissen] einzeln, wenn der Held nur einen Teil kennt (Gedächtnis je Held, Chef 10.12., 13:53)
const MSG960_VERWUNDBAR := ["Verwundbar: %s.", "Vulnerable: %s."]
const MSG960_WIDERSTEHT := ["Widersteht: %s.", "Resists: %s."]
const MSG960_UNBEKANNT := ["Schwächen: unbekannt.", "Weaknesses: unknown."]
const WISSEN_GEGEN := {
	"wolf": ["Feuer vertreibt das Rudel samt Beute und Erfahrung, sobald sein Leitwolf halb tot ist", "fire drives off the pack, loot, experience and all, once its leader is half dead"],
	"boar": ["Feuer macht es rasend", "fire sends it into a frenzy"],
	"giant_spider": ["Feuer verbrennt die Seide", "fire burns the silk"],
	"stirge": ["Blut lockt ihn", "blood draws it"],
	"zombie": ["Feuer und Licht halten ihn liegen", "fire and sunfire keep it down"],
	"ochre_jelly": ["Schnitt und Wucht teilen ihn", "slash and crush split it"],
}


func kennt_schwaechen() -> bool:
	var h: Fighter = find("hero")
	if h == null or not (h.b.get("werte") is Dictionary):
		return false
	return int(h.b["werte"].get("verstand", 0)) >= int(BrsKampf.w().get("welt", {}).get("wissen_verstand_ab", 6))


## kennt der Held, wie die Gegnerart von [t] die Schadensart [ty] verträgt? Tipp (wissen) und Schadensspanne (kerbe.gd spanne, Chef
## 01.01., 19:53: „eine unbekannte Schwäche darf sich natürlich nicht in den Zahlen auswirken“) fragen hier
func kennt_art(t: Fighter, ty: String) -> bool:
	# Gedächtnis je Held (Chef 10.12., 13:23, Karte 13:27 „1: Verstand“, 13:35 „Ja zu 1, 2, 3, 4“): ohne Verstand 6 kennt der Held je
	# Schadensart, was in diesem Kampf genannt wurde oder was er gelernt hat: so viele gewonnene Kämpfe, in denen es wirkte (Flaggen
	# „gelernt:<art>|<typ>#<n>“, Kampfort._merke_wissen; Stärke und Treffer der Gefährten zählen mit), wie dem Verstand bis
	# „wissen_verstand_ab“ fehlt, mindestens „wissen_siege_min“ (werte.json welt). Der Tipp zeigt nur Bekanntes (13:53).
	var welt: Dictionary = BrsKampf.w().get("welt", {})
	var h: Fighter = find("hero")
	var verstand := int(h.b["werte"].get("verstand", 0)) if h != null and h.b.get("werte") is Dictionary else 0
	var siege := maxi(int(welt.get("wissen_siege_min", 1)), int(welt.get("wissen_verstand_ab", 6)) - verstand)
	var art := art_of(t.monster)
	return kennt_schwaechen() or schwaeche_gesagt.has(art + "|" + ty) or self.gesehen.has("gelernt:" + art + "|" + ty + "#" + str(siege))


func wissen(t: Fighter, sprache: int) -> String:
	if t == null or t.monster == null:
		return ""
	var art := art_of(t.monster)
	var alles := kennt_schwaechen()
	var schwach := []
	var stark := []
	var sw: Dictionary = t.b.get("schwaeche", {}) if t.b.get("schwaeche") is Dictionary else {}
	for ty in sw:
		if not kennt_art(t, String(ty)):
			continue
		var n: String = SCHADENSART.get(String(ty), [String(ty), String(ty)])[sprache]
		if float(sw[ty]) > 1.0:
			schwach.append(n)
		elif float(sw[ty]) < 1.0:
			stark.append(n)
	if not alles and schwach.is_empty() and stark.is_empty():
		return MSG960_UNBEKANNT[sprache]
	var s: String
	if alles:
		s = MSG960_WISSEN[sprache] % [", ".join(schwach) if not schwach.is_empty() else "–", ", ".join(stark) if not stark.is_empty() else "–"]
	else:     # Chef 10.12., 13:53: nur Bekanntes, kein „?“ und kein „–“ („woher weiß ich denn, dass er noch einer Sache widersteht?“)
		var teile := []
		if not schwach.is_empty():
			teile.append(MSG960_VERWUNDBAR[sprache] % ", ".join(schwach))
		if not stark.is_empty():
			teile.append(MSG960_WIDERSTEHT[sprache] % ", ".join(stark))
		s = " ".join(teile)
	var gegen_bekannt := alles or (art == WOLF and self.gesehen.has(GESEHEN_GEGEN_WOLF)) or schwaeche_gesagt.has("gegen|" + art)
	var wt: Array = WISSEN_GEGEN.get(art, [])
	if wt.is_empty() and hat_merkmal(t.monster, "netz"):
		var vs: Dictionary = FigurenKatalog.figur("monster", art).get("vorsicht", {})
		if vs.has("de") and vs.has("en"):
			wt = [String(vs["de"]), String(vs["en"])]
	if not wt.is_empty() and gegen_bekannt:
		s += " " + MSG960_GEGEN[sprache] % wt[sprache]
	return s


## 870.5 Gegenwirkung, die vor dem Schaden greift: Zombie nach Feuer oder Licht steht nicht wieder auf
func _vor_treffer(t: Fighter, typ) -> void:
	if t.monster != null and typ != null and art_of(t.monster) == "zombie" and String(typ) in ["feuer", "licht"]:
		t.kein_zaeh = true


## 870.5 (870a 8 A, LISTE-BESTIARIUM.md): das falsche Mittel stärkt den Gegner oder kostet etwas, nie tödlich, beim ersten Mal sichtbar
## (Zahlen werte.json „gegenwirkung“, A). 870.6: Feuer auf die Riesenspinne verbrennt ihre Spinnseide (lohn.gd lässt sie weg).
func _gegenwirkung(f: Fighter, t: Fighter, typ) -> void:
	if t.monster == null or typ == null or outcome != "ONGOING":
		return
	var art := art_of(t.monster)
	var ty := String(typ)
	if art == WOLF and ty == "feuer":
		# 870c 3 A: Feuer vertreibt das Rudel erst, wenn sein Leitwolf (dem t folgt, sonst t selbst) unter halbem Leben ist
		# 915 (Prüfer zu 705): fiel der Leitwolf, ist sein Rudel schon nach 399.2a fort (_pack_flees); wer noch im Griff steht, bleibt,
		# sonst kamen zwei Fluchtzeilen und kein Lohn, obwohl der Leitwolf erlegt war
		var leit = by_id(t.follows) if t.follows != "" else t
		if leit == null or not leit.standing() or leit.hp * 2 >= leit.max_hp:
			return
		var rudel := all.filter(func(x): return x.side == "FOES" and x.standing() and x.monster != null and art_of(x.monster) == WOLF)
		var erst := true
		for x in rudel:     # eine Zeile für alle, jeder läuft (wie _pack_flees)
			x.fled = true
			x.vor_feuer = true
			intents.erase(x.id)
			_say(MSG915_FLUCHT[1 if rudel.size() == 1 else 0][lang] if erst else "", null, x.id, 0, null, false, false, "FOE_FLEES")
			erst = false
		if not gesehen.has(GESEHEN_GEGEN_WOLF):
			gesehen[GESEHEN_GEGEN_WOLF] = true
			_say(MSG915_ERSTMALS[lang])
		# 915: ohne Lohn nur, wenn keiner erlegt wurde; neben anderen Gegnern (Grimmzahn) bringen die Geflohenen nichts, der Rest zählt
		if not all.any(func(x): return x.side == "FOES" and x.standing()):
			kein_lohn = all.all(func(x): return x.side != "FOES" or x.called_in or x.vor_feuer)
			outcome = "WON"
	elif hat_merkmal(t.monster, "netz") and ty == "feuer" and kerbe and gk != null and gk.netz_verbrennt(f, t):
		pass     # 1541 (Regel 19): im Kerbensystem verbrennt Feuer das angesagte Netz, die Zeile der Seide sagt brechen()
	elif hat_merkmal(t.monster, "netz") and ty == "feuer" and not t.seide_weg:
		t.seide_weg = true
		_say(MSG870_GEGEN_SPINNE[lang], f.id, t.id)
	elif art == "boar" and ty == "feuer" and t.standing() and not t.rasend:
		t.rasend = true
		_say(fmt(MSG870_GEGEN_SCHWEIN, lang, [t.name(lang)]), f.id, t.id)
	elif art == "ochre_jelly" and ty in ["schnitt", "wucht"] and t.standing() and not t.geteilt and t.hp >= 2:
		var spot = _free_foe_spot()
		if spot == null:
			return
		t.geteilt = true
		for gone in all:
			if gone.side == "FOES" and gone.place == spot:
				_streichen(gone)
		var g := monster_fighter(t.id + "b", spot, t.monster, 1)
		g.b = t.b
		g.max_hp = t.max_hp
		g.hp = int(t.hp * float(BrsKampf.w().get("gegenwirkung", {}).get("teilen_leben", 0.5)))
		t.hp -= g.hp
		g.geteilt = true
		g.initiative = t.initiative
		var top := 0
		for x in all:
			if x.monster != null and art_of(x.monster) == art:
				top = maxi(top, x.nr)
		if t.nr == 0:
			t.nr = 1
		g.nr = maxi(top, t.nr) + 1
		_einreihen(g, t)
		if _ebene_an() and not arena_punkte.has(g.id):     # 2188.4 Sichtung (ablesen_2188 SLUGS S5): sein Punkt steht ab jetzt fest
			punkte_setzen({g.id: Arena.punkt(self, g)})
		_say(MSG870_GEGEN_SCHLEIM[lang], t.id, g.id)
		if kerbe and gk != null:     # im Kerbenweg plant er mit der nächsten Runde (kerbe.gd aufnehmen)
			gk.aufnehmen(g)
			return
		announce(g)
		_say_announce(g)     # 986 (2): auch der abgespaltene Schleim sagt im Bericht an


## 870.5: Beistand: Prozentpunkte auf die eigene Trefferchance, solange er wirkt
func _beistand(f: Fighter) -> float:
	return float(BrsKampf.w()["zauber"].get("Beistand", {}).get("treffer", 0)) if f.beistand > 0 else 0.0


## Ein Gegner schlägt den Helden oder Söldner (sim.py auf_held): Angriff gegen die beste Abwehr (Ausweichen, Schild, Parieren), Schaden
## Grundschaden × (1 + Angriff/100) × Stufenfaktor, minus Rüstung und Schild; die Stärke der Ansage (Schwerer Hieb …) im Verhältnis
## ihres Würfels zum Biss der Art
## 870.5: Merkmal Überfall nach dem BRS (werte.json „merkmale“ „ueberfall“: Gegner zuerst, erster Treffer stärker; betäubt wie bisher
## über die Abwehrprobe in _foe_wounds)
func _ueberfall() -> Dictionary:
	return BrsKampf.w().get("merkmale", {}).get("ueberfall", {})


func _brs_auf_held(foe: Fighter, t: Fighter, intent: Dictionary, mode: int) -> Dictionary:
	var m: Dictionary = foe.monster
	var wt = t.weapon()
	var tw := BrsKampf.waffe_held(t.b, wt if wt != null else t.hero.main, t.zweite())     # 870.2
	var in_hand: bool = t.schild_in_hand()
	var abw: Array = BrsKampf.held_abwehr(t.b, String(foe.b.get("art", "nah")), tw, in_hand)
	var faktor := 1.0
	if intent.extra != null:     # 870.6: Zusatzschaden der Absicht als Anteil am Schaden (werte.json „absicht_zusatz“)
		faktor += float(BrsKampf.w().get("absicht_zusatz", {}).get(String(intent.id), 0.0))
	if bool(foe.b.get("ueberfall", false)) and not foe.has_hit:     # 870.5: der erste Treffer des Überfalls mit Wucht (444 „erster_treffer_faktor“)
		faktor *= float(_ueberfall().get("erster_treffer_faktor", 1.0))
	return _deckung_schlag(foe, t, BrsKampf.schlag(dice, float(foe.b.angriff), float(abw[1]), float(foe.b.schaden) * faktor,
			float(int(foe.b.stufe) - int(t.b.stufe)), BrsKampf.held_abzug(t.b, in_hand) + t.schutz, _brs_bonus(mode, _treffer_mod(foe)) + groesse_bonus(foe, t)))     # 870.5: Bannschild, Arkanhaut

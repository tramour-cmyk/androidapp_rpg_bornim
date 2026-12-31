class_name Geschichte
# 390 (Gespraeche und Quests): Kapitel 1 wie Story.kt, Texte wortgleich (Entwurf maschinell aus Story.kt, dann von Hand;
# Pruefung tools/pruef348/story_texte.py: jeder Text aus Story.kt steht hier). Was jemand sagt, haengt nur am Zustand
# (Flaggen, Taschen, Stufe); die Befehle fuehrt spiel.gd aus wie Game.runQueue.

const INTRO_DONE := "intro_done"
const QUEST_STARTED := "quest_started"
const HUNTER_MET := "hunter_met"
const KROGG_DEFEATED := "krogg_defeated"
const GATE_OPEN := "gate_open"
const BARRIER_OPEN := "barrier_open"
const GRAK_DEFEATED := "grak_defeated"
const LYRA_RESCUED := "lyra_rescued"
const LYRA_GONE := "lyra_gone"
const CHAPTER1_DONE := "chapter1_done"
const TEMPLE_SEEN := "temple_seen"
const CAMP_TOLD := "camp_told"
const GRIMFANG_DEFEATED := "grimfang_defeated"
const HERBALIST_MET := "hedda_met"
const KROGG_HINT := "krogg_hint"
const SMOKE_GIVEN := "smoke_given"
const KROGG_WARN_BELOW := 3
const LOCKED := "locked_forever"
const CHAPTER2_STARTED := "chapter2_started"
const CHAPTER1_LEVEL_CAP := 6
const SMOKE_BUNDLE := "smoke_bundle"
const SMOKE_DUE := "smoke_due"   # 1160, 427.2a: gegen Krogg mit Rauch verloren, Morwen bindet beim nächsten Besuch ein neues Bündel
const CLASS_WEAPON := "@class_weapon"
## 632, 870.4 (STORY-BRS-HELD.md „Die Truhe in der Blutzahnhöhle“): die Truhe cave_3 gibt die Waffe zur stärksten Waffenfertigkeit
## des Helden, eine Magieschule darüber den Glutstab oder Morgenröte; bei Gleichstand gewinnt, was in TRUHE_FOLGE zuerst kommt.
## Gruppen ohne eigenes Stück geben die nächststärkere mit Stück.
const TRUHE_FOLGE := ["Einhänder", "Zweihänder", "Stangenwaffen", "Stumpfe Waffen", "Dolche", "Bogen", "Armbrust", "Wurfwaffen",
	"Evokation", "Heilmagie", "Schutzmagie", "Illusion", "Beschwörung"]
const TRUHE_STUECK := {"Einhänder": "longsword_oakford", "Dolche": "rapier_whisper", "Stumpfe Waffen": "mace_of_dawn",
	"Zweihänder": "greatsword_nameless", "Stangenwaffen": "spear_wolf", "Bogen": "longbow_blackyew", "Armbrust": "crossbow_nightwatch",   # 870.6
	"Wurfwaffen": "throwing_knife_magpies",   # [870.14.truhe.wurf]
	"Heilmagie": "mace_of_dawn", "Schutzmagie": "mace_of_dawn", "Evokation": "staff_of_embers", "Illusion": "staff_of_embers",
	"Beschwörung": "staff_of_embers"}
static func truhen_waffe(fert: Dictionary) -> String:
	var best := ""
	for f in TRUHE_FOLGE:
		if not TRUHE_STUECK.has(f): continue
		if best == "" or int(fert.get(f, 0)) > int(fert.get(best, 0)): best = f
	return String(TRUHE_STUECK[best])

const rowena := {"de": "Rowena", "en": "Rowena"}
const borin := {"de": "Borin", "en": "Borin"}
const aldric := {"de": "Ältester Aldric", "en": "Elder Aldric"}
const thessa := {"de": "Thessa", "en": "Thessa"}
const osric := {"de": "Bruder Osric", "en": "Brother Osric"}
const lyra := {"de": "Lyra", "en": "Lyra"}
const jorin := {"de": "Wache Jorin", "en": "Guard Jorin"}
const pim := {"de": "Pim", "en": "Pim"}
const gwenna := {"de": "Gwenna", "en": "Gwenna"}
const bram := {"de": "Bauer Bram", "en": "Farmer Bram"}
const liska := {"de": "Liska", "en": "Liska"}
const garrick := {"de": "Jäger Garrick", "en": "Hunter Garrick"}
const krogg := {"de": "Krogg", "en": "Krogg"}
const grak := {"de": "Grak", "en": "Grak"}
const morwen := {"de": "Kräuterfrau Morwen", "en": "Morwen the Herbalist"}
## 3.3 Ruf-Texte, Wortlaut aus docs/STORY-RUF-K1.md „Ruf (3.3)“ (Chef 24.12. ueber Bello: „Ja, die passen, die Ruftexte.“): je Person
## gruss und preis in drei Wortlauten [de, en] ([447.4.ruf.<person>.gruss|preis], Varianten 504), auskunft einmal ([…auskunft]); die
## Bedingung der Auskunft steht in ruf_auskunft_gilt
const RUF_AUF := {"de": "Ruf bei {person} ↑", "en": "Reputation with {person} ↑"}   # [447.4.ruf.auf]
const RUF := {
	"thessa": {"gruss": [["Ah, {name}! Meine liebste Kundschaft.", "Ah, {name}! My favourite customer."], ["Da ist ja {name}. Für dich hab ich immer etwas zurückgelegt.", "There's {name}. I always keep something back for you."], ["Komm rein, komm rein. Liska muss nicht wissen, dass du hier bist.", "Come in, come in. Liska needn't know you're here."]], "preis": [["Für dich mach ich's billiger. Sag's nicht weiter.", "For you I'll make it cheaper. Don't spread it around."], ["Dir mach ich einen Freundschaftspreis. Nur dir.", "A friend's price for you. Only for you."], ["Für dich ein bisschen weniger. Erzähl's bloß nicht am Brunnen.", "A little less for you. Just don't tell them at the well."]], "auskunft": ["Gwennas Mann trug ihren Ring, als die Goblins ihn holten. Was sie rauben, landet in ihren Truhen; eine steht im Südwesten ihrer Höhle, heißt es. Wenn er auftaucht: Gwenna zahlt mehr als ich.", "Gwenna's husband wore her ring when the goblins took him. Whatever they steal ends up in their chests; there's one in the southwest of their cave, they say. If it turns up: Gwenna will pay more than I would."]},   # Auskunft: Gwennas Ring angenommen, nicht abgegeben
	"borin": {"gruss": [["Hrmpf. Da bist du ja. Der Stuhl ist frei.", "Hrmph. There you are. The chair's free."], ["Wieder da? Setz dich, wenn du willst.", "Back again? Sit down, if you like."], ["Na. Ein bekanntes Gesicht. Was hast du kaputt gemacht?", "Well. A familiar face. What have you broken?"]], "preis": [["Für dich flick ich's für weniger. Erzähl's nicht in der ganzen Schänke.", "For you I'll mend it for less. Don't tell the whole inn."], ["Hrmpf. Für dich weniger. Weil du dein Zeug nicht ganz verkommen lässt.", "Hrmph. Less for you. Because you don't let your gear go completely to ruin."], ["Gib her. Für dich mach ich's billiger; du bringst mir wenigstens was zu tun.", "Hand it over. Cheaper for you; at least you bring me work."]], "auskunft": ["Lass dein Zeug nicht so weit kommen, dass es gar nicht mehr taugt. Was defekt ist, wirkt nicht. Bring's mir vorher.", "Don't let your gear get to where it's no good at all. What's broken does nothing. Bring it to me before that happens."]},   # Auskunft: ein Stück Ausrüstung Beschädigt
	"gwenna": {"gruss": [["Du bist es. Bleib einen Moment, wenn du willst.", "It's you. Stay a moment, if you like."], ["Ach, {name}. Schön, dass du vorbeischaust.", "Oh, {name}. Good of you to stop by."], ["Du kommst gerade recht. Hier ist es so still geworden.", "You've come at just the right time. It's grown so quiet here."]], "auskunft": ["Nachts am Fluss sehe ich manchmal Licht zwischen den Bäumen, dort, wo die alten Steine stehen. Goblins machen da kein Feuer.", "At night by the river I sometimes see a light among the trees, where the old stones stand. Goblins don't light fires there."]},   # Auskunft: Feuer am Steinkreis offen
	"morwen": {"gruss": [["Du schon wieder. Gut. Das Feuer kennt dich.", "You again. Good. The fire knows you."], ["Ich hab dich schon im Unterholz gehört. Setz dich.", "I heard you coming through the undergrowth. Sit."], ["Ah. Du. Das Wasser kocht gerade.", "Ah. You. The water's just boiling."]], "preis": [["Für dich weniger. Frag nicht, warum.", "Less, for you. Don't ask why."], ["Für dich ein paar Münzen weniger. Der Wald mag dich.", "A few coins less for you. The forest likes you."], ["Wer mir Kräuter bringt, zahlt bei mir nicht wie ein Fremder.", "Whoever brings me herbs doesn't pay like a stranger here."]], "auskunft": ["Grimmzahn geht nie allein. Zwei aus seinem Rudel halten ihm den Rücken.", "Grimfang never goes alone. Two of his pack guard his back."]},   # Auskunft: Grimmzahn lebt
	"jorin": {"gruss": [["{name}. Du kommst und gehst, wie du willst; das hast du dir verdient.", "{name}. You come and go as you please; you've earned that."], ["{name}. Alles ruhig am Schlagbaum, seit du hier bist.", "{name}. All quiet at the barrier since you've been around."], ["Ah, du. Geh nur durch.", "Ah, you. Go on through."]], "auskunft": ["Grak ruft seine Leute, wenn es eng wird. Fäll ihn, bevor sie kommen.", "Grak calls his men when things get tight. Bring him down before they come."]},   # Auskunft: Grak lebt
}
## Marken der ueblichen Begruessung, deren erste Zeile ab der zweiten Stufe der Ruf-Gruss ersetzt
const RUF_GRUSS_STATT := {"thessa": ["504.thessa.gruss"], "borin": ["504.borin"], "gwenna": ["504.gwenna.vor", "504.gwenna.danach"],
	"morwen": ["504.morwen.wieder", "504.morwen.wieder.danach"], "jorin": ["504.jorin.vor", "504.jorin.offen", "504.jorin.danach"]}
## Nach dem Kapitelende steht der Ruf-Gruss vor diesen Zeilen und ersetzt sie nicht (Chef 25.12., Daumen 454514207)
const RUF_GRUSS_DAVOR := ["504.gwenna.danach", "504.jorin.danach"]
const HERBALIST_HERBS := {"de": "Auf den Blumenwiesen im Wald wachsen Heilkräuter – achte auf die hellgrünen Pflanzen und nimm mit, was du findest. Bis zum nächsten Tag ist es nachgewachsen. Bring sie mir, dann braue ich dir Tränke für ein paar Münzen. Fledermausflügel und Spinnendrüsen nehme ich auch.", "en": "Healing herbs grow in the flower meadows of the forest – look for the light green plants and take what you find. By the next day it will have grown back. Bring them to me and I'll brew you potions for a few coins. I'll take bat wings and spider glands too."}
## 161 Schritt 1: Ladenvorräte (früher Konstanten *_STOCK) stehen im Gegenstandskatalog „bezug“ (Katalog.laden)
const ALDRIC_AUGE := ["Ein graues Auge … wie auf dem Fetzen, den Jorin mir vom Steinkreis brachte. Dann war er schon hier, ganz nah bei Bornim.", "A gray eye… like the one on the rag Jorin brought me from the standing stones. Then he was already here, right on Bornim's doorstep."]   # [41.aldric.auge]
const GWENNA_RING := ["Ich trag den Ring jetzt an einer Schnur. An meiner Hand ist er mir zu kalt.", "I wear the ring on a cord now. On my hand it feels too cold."]   # [k1r.gwenna.ring]
const CHAPTER_END_TEXT := {"de": "Bornim feiert bis tief in die Nacht. Das Sonnenamulett ist zurück in Bornim, und Schwester Lyra ist in Sicherheit.\n\nDoch der Brief mit dem grauen Siegel lässt dich nicht los. Wer ist der Graue Prophet? Und was ist der Tag der Asche?\n\nENDE VON KAPITEL 1\n\nDu kannst weiterspielen. Dein Held und dein Spielstand gehen mit in Kapitel 2, wenn sich der Weg nach Süden öffnet.", "en": "Bornim celebrates late into the night. The Sun Amulet is back in Bornim, and Sister Lyra is safe.\n\nBut the letter with the gray seal won't leave your mind. Who is the Gray Prophet? And what is the Day of Ashes?\n\nEND OF CHAPTER 1\n\nYou can keep playing. Your hero and your saved game will carry over into Chapter 2, once the road south opens."}

## 3.1: wer die Zeilen des Lehrmeisters spricht (Name wie in den Gesprächen)
const LEHRMEISTER_WER := {"jorin": jorin, "morwen": morwen, "osric": osric, "garrick": garrick, "thessa": thessa}

static func gespraech(id: String, s: Zustand) -> Array:
	var k := Skript.new()
	match id:
		"jorin":
			if not s.has(QUEST_STARTED):
				k.variante(s, "504.jorin.vor", jorin, [["Halt! Der Flüsterwald ist zu gefährlich geworden.", "Halt! The Whisperwood has become too dangerous."], ["Ohne Erlaubnis des Ältesten lasse ich niemanden hinaus.", "I'm not letting anyone out without the Elder's permission."]])
			elif not s.has(BARRIER_OPEN):
				k.say(jorin, "Der Älteste hat mir Bescheid gegeben. Dann wollen wir mal.", "The Elder told me about you. Well then, let's go.")
				k.flag(BARRIER_OPEN)
				k.narrate("Jorin löst das Seil, und der Schlagbaum schwingt knarrend nach oben. Der Weg nach Norden ist frei.", "Jorin releases the rope and the barrier swings up with a creak. The road north is open.")
				k.say(jorin, "Viel Glück da draußen, {name}. Im hohen Gras lauern Wölfe und Schlimmeres. Bleib auf dem Weg, wenn du verletzt bist.", "Good luck out there, {name}. Wolves and worse lurk in the tall grass. Stay on the path when you're hurt.")
			elif not s.has(CHAPTER1_DONE):
				k.variante(s, "504.jorin.offen", jorin, [["Der Älteste hat mir Bescheid gegeben. Viel Glück da draußen, {name}!", "The Elder told me about you. Good luck out there, {name}!"], ["Im hohen Gras lauern Wölfe und Schlimmeres. Bleib auf dem Weg, wenn du verletzt bist.", "Wolves and worse lurk in the tall grass. Stay on the path when you're hurt."]])
			else:
				k.variante(s, "504.jorin.danach", jorin, [["Grak ist tot, und der Nordweg ist still. Ich trau der Stille nicht. Danke trotzdem, {name}.", "Grak is dead, and the north road is quiet. I don't trust the quiet. Thanks all the same, {name}."]])
		"pim":
			if not s.has(CHAPTER1_DONE) and not pim_daheim(s):
				k.variante(s, "504.pim.vor", pim, [["Papa sagt, Goblins haben Angst vor Feuer! Stimmt das?", "Dad says goblins are scared of fire! Is that true?"], ["Thessa verkauft Brandflaschen. Damit kann man sogar zaubern, ohne Magier zu sein!", "Thessa sells firebottles. You can do magic with them without even being a wizard!"]])
				if pim_fragbar(s): pim_probe(k, s)
			elif pim_daheim(s) and not s.has(CHAPTER1_DONE):   # 1108 [1108.pim.huette]: daheim bei seiner Huette statt [504.pim.vor]
				k.variante(s, "1108.pim.huette", pim, PIM_HUETTE[0], PIM_HUETTE.slice(1))
			else:
				k.variante(s, "504.pim.danach", pim, [["Wenn ich groß bin, werde ich auch ein Held! Genau wie du!", "When I grow up I'll be a hero too! Just like you!"]])
		"bram":
			if not s.has(CHAPTER1_DONE):
				k.variante(s, "504.bram.vor", bram, [["Das Korn steht gut dieses Jahr. Wenn nur die Wölfe nicht wären – letzte Woche haben sie mir zwei Hühner geholt.", "The grain is doing well this year. If only it weren't for the wolves – last week they took two of my hens."], ["Wenn du im Wald Fleisch erbeutest: Brat es am Lagerfeuer. Dann bringt es dich wieder auf die Beine.", "If you get meat in the forest, roast it over a campfire. It will put you back on your feet."]])
			else:
				k.variante(s, "504.bram.danach", bram, [["Die Goblins sind fort. Ich schlaf trotzdem mit der Axt neben dem Bett.", "The goblins are gone. I still sleep with the axe beside the bed."]])
		"liska":
			if not s.has(CHAPTER1_DONE):
				k.variante(s, "504.liska.vor", liska, [["Bei dem Wetter trocknet die Wäsche im Nu. Hast du schon Thessas neue Ware gesehen?", "In this weather the laundry dries in no time. Have you seen Thessa's new goods yet?"], ["Auf dem Markt am Brunnen gibt es frisches Obst. Und die Kräuterstände riechen herrlich.", "There's fresh fruit at the market by the well. And the herb stalls smell wonderful."]])
			else:
				k.variante(s, "504.liska.danach", liska, [["Ganz Bornim spricht von dir. Die Hälfte davon stimmt nicht, und die andere Hälfte will keiner glauben.", "All of Bornim is talking about you. Half of it isn't true, and nobody wants to believe the other half."]])
		"gwenna":
			if not s.has(CHAPTER1_DONE):
				k.variante(s, "504.gwenna.vor", gwenna, [["Früher konnte man nachts in Ruhe fischen. Jetzt liegt das Boot meines Mannes am Ufer, und die Wölfe heulen bis zum Morgengrauen.", "We used to fish here in peace at night. Now my husband's boat lies on the bank, and the wolves howl until dawn."]])
				# [k1r.gwenna.ring]: ist der Ring abgegeben, ersetzt der Ruf-Gruß (ruf_einbauen) die Zeile davor; die Ring-Zeile folgt als eigene Zeile
				if Auftraege.erledigt(s, Auftraege.von("ring")): k.say(gwenna, GWENNA_RING[0], GWENNA_RING[1])
			else:
				k.variante(s, "504.gwenna.danach", gwenna, [["Grak ist tot, sagen sie. Das bringt mir meinen Mann nicht zurück. Aber es kommt kein anderer mehr so ums Leben.", "Grak is dead, they say. That won't bring my husband back. But no one else will die the way he did."]])
		"rowena":
			if not s.has(QUEST_STARTED):
				k.variante(s, "504.rowena.vor", rowena, [["Ältester Aldric wartet auf dich. Sein Haus liegt am Südende des Dorfplatzes, auf unserer Seite.", "Elder Aldric is waiting for you. His house is at the south end of the village square, on our side."]])
				counter(k, s)
			elif not s.has(CHAPTER1_DONE):
				k.variante(s, "504.rowena.unterwegs", rowena, [["Pass auf dich auf, {name}. Wenn du verletzt bist: Bruder Osric im Tempel heilt jeden, der darum bittet.", "Take care, {name}. If you're hurt, Brother Osric at the temple heals anyone who asks."]])
				counter(k, s)
			# [68.rowena.lager]
			elif s.has(CAMP_TOLD):
				k.variante(s, "504.rowena.lager", rowena, [["Ein Lager im Süden? Die Fuhrleute meiden die Südstraße seit dem Frühjahr. Jetzt weiß ich vielleicht, warum.", "A camp in the south? The carters have avoided the south road since spring. Now I may know why."]])
				counter(k, s)
			else:
				k.variante(s, "504.rowena.held", rowena, [["Dein Bier geht heute aufs Haus, {name}. Trink. Ob es was zu feiern gibt, weiß ich noch nicht.", "Your beer's on the house today, {name}. Drink. Whether there's anything to celebrate, I don't know yet."]])
				counter(k, s)
		"borin":
			k.variante(s, "504.borin", borin, [["Hrmpf. Ein Zwerg weiß so etwas: Skelette hassen Wuchtwaffen!", "Hrmph. A dwarf knows these things: skeletons hate blunt weapons!"], ["Streitkolben, Hammer, sogar ein Stab – das zerschmettert ihre Knochen. Und heiliges Licht verbrennt alles Untote.", "Mace, hammer, even a staff will shatter their bones. And holy light burns all undead."]])
			k.knopf(BORIN_REP["antwort"], [{"art": "reparatur", "wer": "borin"}])   # 3.5: Borin repariert am Tisch
		"thessa":
			k.variante(s, "504.thessa.gruss", thessa, [["Willkommen in Thessas Kramladen! Was darf's sein?", "Welcome to Thessa's General Store! What can I get you?"]])
			k.shop(Katalog.laden("Thessa"), false, "thessa")
			k.variante(s, "504.thessa.abschied", thessa, [["Komm bald wieder!", "Come again soon!"]])
		"aldric":
			elder_talk(k, s)
		"osric":
			if not s.has(LYRA_RESCUED):
				k.variante(s, "504.osric.gruss", osric, [["Willkommen im Tempel des Morgenlichts. Lass mich deine Wunden versorgen.", "Welcome to the Temple of the Dawnlight. Let me tend to your wounds."]])
			else:
				k.variante(s, "504.osric.gruss.danach", osric, [["Gesegnet seist du, {name}. Lass mich deine Wunden versorgen.", "Blessings upon you, {name}. Let me tend to your wounds."]])
			k.rest()
			k.variante(s, "504.osric.heilung", {}, [["Ein warmes Licht umhüllt dich. Die Wunden schließen sich, und die Kraft kehrt zurück.", "A warm light surrounds you. Your wounds close, and your strength returns."]])
			# 842/1088 (Homer 13.11.): Osric bietet die Verbände an, vor und nach Lyras Rettung, unmittelbar vor „Kaufen ›“
			k.variante(s, "504.osric.verband", osric, [["Mein Licht reicht nicht bis in den Wald. Aber für den Weg habe ich Verbände.", "My light doesn't reach into the forest. But for the road, I have bandages."]])
			var laden := Skript.new()   # 842: Verbände kaufen, nur auf den Knopf (Heilen bleibt ein Tippen)
			laden.shop_nur(Katalog.laden("Osric"))
			Sprache.lade()
			k.knopf(Sprache.texte.get("ui", {}).get("buy", {"de": "Kaufen", "en": "Buy"}), laden.befehle)
			if not s.has(LYRA_RESCUED):
				k.variante(s, "504.osric.bitte", osric, [["Bitte … finde Schwester Lyra. Ohne sie und das Amulett ist dieser Tempel nur ein kalter Steinhaufen.", "Please… find Sister Lyra. Without her and the amulet, this temple is just a cold pile of stones."]])
		"lyra_temple":
			if not s.has(CHAPTER1_DONE):
				k.variante(s, "504.lyra.tempel", lyra, [["Danke, dass du mich gerettet hast, {name}. Bitte bring das Amulett zu Ältestem Aldric!", "Thank you for rescuing me, {name}. Please take the amulet to Elder Aldric!"]])
			elif not s.has(CAMP_TOLD):
				# the morning was cut short (the game closed during the scene) or the chapter ended before 68: Lyra tells it now
				camp_lines(k, s)
			else:
				k.variante(s, "504.lyra.tempel.danach", lyra, [["Der Graue Prophet … Ich habe seine Stimme in meinen Träumen gehört. Wir müssen vorbereitet sein.", "The Gray Prophet… I've heard his voice in my dreams. We must be prepared."]])
		"garrick":
			if not s.has(HUNTER_MET):
				k.say(garrick, "Ein Abenteurer? Setz dich ans Feuer. Ich bin Garrick, Jäger aus Bornim.", "An adventurer? Sit by the fire. I'm Garrick, a hunter from Bornim.")
				k.say(garrick, "Im hohen Gras lauern Riesenratten, Wölfe und Goblin-Späher. Auf dem Weg bist du sicherer.", "Giant rats, wolves and goblin scouts lurk in the tall grass. You're safer on the path.")
				k.say(garrick, "An einem Lagerfeuer kannst du rasten; wer lange ruht, steht heil wieder auf. Und hier, nimm das.", "You can rest at a campfire; rest long, and you get up whole again. And here, take these.")
				k.give("potion", 2)
				k.flag(HUNTER_MET)
				# D23.2 (Homer 17.10.): the Krogg part follows at once, so a single talk is enough
				if not s.has(KROGG_DEFEATED): krogg_tip(k, s)
			elif not s.has(KROGG_DEFEATED):
				krogg_tip(k, s)
			else:
				k.variante(s, "504.garrick.rast", garrick, [["Du siehst aus, als könntest du eine Rast gebrauchen. Das Feuer brennt noch.", "You look like you could use a rest. The fire's still burning."]])
		"morwen":
			if not s.has(HERBALIST_MET):
				k.say(morwen, "Na sieh an, jemand wagt sich so tief in den Wald. Ich bin Morwen, ich sammle hier Kräuter.", "Well, well, someone dares to come this deep into the woods. I'm Morwen, I gather herbs here.")
				k.say(morwen, "Am Feuer bist du sicher: Der Rauch meiner Kräuter hält die Biester fern.", "You're safe by the fire: the smoke of my herbs keeps the beasts away.")
				k.say(morwen, "Im Norden haust Grimmzahn, der Leitwolf. Groß wie ein Pony und doppelt so bösartig. Nimm das hier mit.", "In the north lives Grimfang, the alpha wolf. Big as a pony and twice as vicious. Take this with you.")
				k.give("remedy", 1)
				k.flag(HERBALIST_MET)
				smoke_against_krogg(k, s)
				k.variante(s, "504.morwen.kraeuter", morwen, [[HERBALIST_HERBS["de"], HERBALIST_HERBS["en"]]])
				k.shop(Katalog.laden("Morwen"), true, "morwen")
			elif wants_smoke(s):
				smoke_against_krogg(k, s)
				k.variante(s, "504.morwen.kraeuter", morwen, [[HERBALIST_HERBS["de"], HERBALIST_HERBS["en"]]])
				k.shop(Katalog.laden("Morwen"), true, "morwen")
			else:
				if smoke_due(s): smoke_again(k, s)   # 1160, 427.2a: vor ihrem üblichen Gruß
				if s.has(GRIMFANG_DEFEATED): k.variante(s, "504.morwen.wieder.danach", morwen, [["Ohne Grimmzahn ist der Wald ruhiger geworden. Brauchst du Tränke?", "The woods are quieter without Grimfang. Need potions?"]])
				else: k.variante(s, "504.morwen.wieder", morwen, [["Brauchst du Tränke? Für Grimmzahn wirst du sie brauchen.", "Need potions? You'll need them for Grimfang."]])
				k.variante(s, "504.morwen.kraeuter", morwen, [[HERBALIST_HERBS["de"], HERBALIST_HERBS["en"]]])
				k.shop(Katalog.laden("Morwen"), true, "morwen")
		"grimfang":
			k.variante(s, "504.grimmzahn", {}, [["Ein gewaltiger Wolf mit narbigem Fell tritt aus dem Schatten. Seine Augen glühen rot.", "A huge wolf with a scarred coat steps out of the shadows. Its eyes glow red."]])
			k.fight("dire_wolf", GRIMFANG_DEFEATED)
			k.narrate("Grimmzahn bricht zusammen. Für einen Moment wird es ganz still im Wald.", "Grimfang collapses. For a moment the forest falls completely silent.")
			# 2.9 [2.9.beutel.fund] (Chef 06.12.: keine Kiste bei Grimmzahn, also seine Beute; 07.12.: Ja zum Entwurf)
			k.give("bottomless_bag")   # vor dem Fundsatz: die Szene endet erzaehlt (wald_491)
			k.narrate("Zwischen den Knochen liegt ein Beutel aus dunklem Leder. Du steckst einen Stein hinein, dann zehn. Er wird nicht voller.", "Among the bones lies a bag of dark leather. You drop a stone in, then ten. It gets no fuller.")
		"krogg":
			k.variante(s, "504.krogg", krogg, [["WER STÖRT KROGG? Krogg zermalmt dich!", "WHO DISTURBS KROGG? Krogg will crush you!"], ["Schlüssel gehört Krogg! Grak sagt: niemand kommt durch!", "Key belongs to Krogg! Grak says: nobody gets through!"]])
			k.fight("bugbear", KROGG_DEFEATED)
			k.narrate("Krogg sinkt zu Boden. Ein rostiger Schlüssel fällt aus seinem Gürtel.", "Krogg sinks to the ground. A rusty key falls from his belt.")
		"grak":
			grak_talk(k, s)
		"lyra_cave":
			if s.has(LYRA_RESCUED): pass
			elif not s.has(GRAK_DEFEATED): grak_talk(k, s)
			else:
				# [356.ketten]; a game saved between Grak and Lyra has no key: the chains open all the same
				if s.anzahl("grak_key") > 0: k.take("grak_key")
				k.ereignis("ketten")   # 1144: mit der Zeile klirren die Ketten, Lyra reibt die Handgelenke, die Arme sinken
				k.narrate("Der Schlüssel dreht sich schwer. Die Ketten fallen klirrend zu Boden.", "The key turns stiffly. The chains fall clattering to the floor.")
				k.say(lyra, "Du hast Grak besiegt … Dich kenne ich nicht. Ich bin Lyra, Priesterin im Tempel des Morgenlichts in Bornim.", "You defeated Grak… I don't know your face. I'm Lyra, priestess at the Temple of the Dawnlight in Bornim.")
				k.say(lyra, "Sie wollten mich und das Amulett zu jemandem bringen … zum »Grauen Propheten«.", "They were going to take me and the amulet to someone… to the “Gray Prophet”.")
				k.say(lyra, "Ich kehre sofort zum Tempel zurück. Bitte bring das Amulett zu Ältestem Aldric!", "I'll return to the temple at once. Please take the amulet to Elder Aldric!")
				k.say(lyra, "Nimm dieses Weihwasser. Gegen Untote wirkt es Wunder.", "Take this holy water. It works wonders against the undead.")
				k.give("holy_water", 2)
				# [356.lyra.segen]: heals fully; then she walks to the hall's way out (the closing line is gone: one sees it)
				k.narrate("Lyra legt dir die Hand auf die Stirn. Warmes Licht fließt durch dich.", "Lyra lays her hand on your brow. Warm light flows through you.")
				k.say(lyra, "Das Morgenlicht vergisst niemanden, der ihm dient.", "The Dawnlight forgets no one who serves it.")
				k.heal()
				k.flag(LYRA_RESCUED)
	# 3.3 Ruf-Gruss, Auskunft, Preissatz; 3.1 davor die Zeilen des Lehrmeisters (Einladung, Nachfrage, Hinweis; regeln/lehrmeister.gd)
	# danach das Angebot der Bewaehrungsprobe ausserhalb des Kampfs (nie im selben Gespraech wie die Frage zum Pfad)
	var pfadfrage := Lehrmeister.fragt(id, s)
	return Lehrmeister.bewaehrung(id, s, Lehrmeister.einbauen(id, s, ruf_einbauen(id, s, k.befehle), LEHRMEISTER_WER.get(id, {})), LEHRMEISTER_WER.get(id, {}), pfadfrage)

## 3.3: Flagge, dass [wer] seine Ruf-Auskunft gegeben hat (einmal)
static func ruf_auskunft_flagge(wer: String) -> String: return "ruf_%s_auskunft" % wer

## 3.3: wer spricht die Ruf-Saetze von [wer] (Name wie in den Gespraechen)
static func ruf_wer(wer: String) -> Dictionary:
	match wer:
		"thessa": return thessa
		"borin": return borin
		"gwenna": return gwenna
		"morwen": return morwen
		"jorin": return jorin
		"osric": return osric   # Ruf durch seine Bewaehrungsprobe; keine Ruf-Saetze, kein Nachlass
	return {}

## 3.3: Meldung „Ruf bei {person} ↑“ fuer [wer]
static func ruf_auf(wer: String) -> Dictionary:
	var n := ruf_wer(wer)
	return {"de": String(RUF_AUF["de"]).replace("{person}", String(n.get("de", ""))), "en": String(RUF_AUF["en"]).replace("{person}", String(n.get("en", "")))}

## 3.3: Ruf-Satz [art] (gruss, preis) von [wer] als Befehle, einer der drei Wortlaute (Skript.variante_eigen)
static func ruf_zeilen(s: Zustand, wer: String, art: String) -> Array:
	var k := Skript.new()
	k.variante_eigen(s, "447.4.ruf.%s.%s" % [wer, art], ruf_wer(wer), (RUF[wer][art] as Array).map(func(t: Array) -> Array: return [t]))
	return k.befehle

## 3.3: gilt die Bedingung der Auskunft von [wer] (STORY-RUF-K1.md, in Klammern vor dem Satz); Borin braucht die Ausruestung [hw]
static func ruf_auskunft_gilt(wer: String, s: Zustand, hw: BrsHeld = null) -> bool:
	match wer:
		"thessa": return Auftraege.angenommen(s, Auftraege.von("ring"))   # Gwennas Ring angenommen, nicht abgegeben
		"gwenna": return not Auftraege.erledigt(s, Auftraege.von("stones"))   # Feuer am Steinkreis offen
		"morwen": return not s.has(GRIMFANG_DEFEATED)   # Grimmzahn lebt
		"jorin": return not s.has(GRAK_DEFEATED)   # Grak lebt
		"borin":   # ein Stueck Ausruestung Beschaedigt
			var b := Abnutzung.STUFEN.find("Beschädigt")
			return hw != null and Reparatur.alle_stuecke(hw, s).any(func(g: Dictionary) -> bool: return Abnutzung.nutzt_ab(g) and Abnutzung.stufe(g) == b)
	return false

## 3.3: die Auskunft von [wer] als Befehle, ab der zweiten Stufe einmal, solange ihre Bedingung gilt; sonst []
static func ruf_auskunft(s: Zustand, wer: String, hw: BrsHeld = null) -> Array:
	if not RUF.has(wer) or not Ansehen.bekannt(s, wer) or s.has(ruf_auskunft_flagge(wer)) or not ruf_auskunft_gilt(wer, s, hw): return []
	var t: Array = RUF[wer]["auskunft"]
	return [{"art": "sagen", "wer": ruf_wer(wer), "text": {"de": String(t[0]), "en": String(t[1])}, "marke": "447.4.ruf.%s.auskunft" % wer},
		{"art": "flagge", "flagge": ruf_auskunft_flagge(wer)}]

## 3.3: ab der zweiten Stufe bei [id] ersetzt der Ruf-Gruss die erste Zeile der ueblichen Begruessung (Ausnahme RUF_GRUSS_DAVOR), danach die Auskunft;
## der Preissatz steht vor dem Laden. Unter der ersten Stufe bleibt das Gespraech, wie es ist
static func ruf_einbauen(id: String, s: Zustand, bef: Array) -> Array:
	if not RUF.has(id) or not Ansehen.bekannt(s, id): return bef
	var r := bef
	for i in r.size():
		if String(r[i]["art"]) == "sagen" and String(r[i].get("marke", "")) in RUF_GRUSS_STATT[id]:
			r = r.slice(0, i) + ruf_zeilen(s, id, "gruss") + ruf_auskunft(s, id) + r.slice(i if String(r[i]["marke"]) in RUF_GRUSS_DAVOR else i + 1)
			break
	if (RUF[id] as Dictionary).has("preis"):
		for i in r.size():
			if String(r[i]["art"]) == "laden" and String(r[i].get("wer", "")) == id:
				r = r.slice(0, i) + ruf_zeilen(s, id, "preis") + r.slice(i)
				break
	return r

# [139.rowena.fleisch] vor der Theke, wenn der Held rohes Fleisch traegt
static func counter(k: Skript, s: Zustand) -> void:
	if s.anzahl("raw_meat") > 0: k.variante(s, "504.rowena.fleisch", rowena, [["Frisches Fleisch aus dem Wald? Gib her, daraus wird morgen der Eintopf im Greif.", "Fresh meat from the woods? Hand it over – it'll be tomorrow's stew at the Griffin."]])
	k.tavern()

# wer zu sehen ist (Npc.visible in Story.kt); Lyras Abgang aus der Halle (Leave 10/7 -> LYRA_GONE) folgt mit der Hoehle
# ---------------------------------------------------------------- 842 Pim heimschicken (807 A, STORY-K1-FERTIGKEITEN.md „Überreden“)
# tagsueber im Gespraech nach [504.pim.vor] ein Knopf mit Probe auf Ueberreden, ein Versuch je Tag; gelingt es, geht Pim fuer den Rest
# des Tages heim (1108: fuer immer, Leute.daheim) und die Mutter dankt beim naechsten Klopfen am Tag einmal ([807.pim.dank], Flagge PIM_DANK fuer
# den Ruf je Person, DESIGN-BRS 9, sobald es ihn gibt: 447.4.1)
const PIM_HEIM := "pim_sent_home"          # einmal gelungen
const PIM_DANK := "pim_mother_thanked"     # die Mutter hat gedankt
const PIM_WAHL := {"de": "Schick Pim heim (Überreden)", "en": "Send Pim home (Persuasion)"}   # [807.pim.wahl]
const PIM_JA := [   # [807.pim.ja]
	[["Na gut. Aber nur, weil du es bist.", "Fine. But only because it's you."], ["Pim trottet heim, mit einem letzten Blick zum Schlagbaum.", "Pim trudges home, with one more glance back at the barrier.", true]],
	[["Mama schimpft bestimmt …", "Mom's going to scold me…"], ["Erzählst du mir morgen von den Goblins? Versprochen?", "Will you tell me about the goblins tomorrow? Promise?"]],
	[["Wenn du es sagst, {name}.", "If you say so, {name}."], ["Er rennt los, als wären die Wölfe schon hinter ihm.", "He runs off as if the wolves were already behind him.", true]]]
const PIM_NEIN := [   # [807.pim.nein]
	[["Ich bin doch schon groß! Und Jorin hält eh Wache.", "I'm big already! And Jorin's keeping watch anyway."]],
	[["Nur noch ein bisschen. Ich will sehen, ob ein Goblin kommt.", "Just a little longer. I want to see if a goblin comes."]],
	[["Du klingst wie Mama.", "You sound like Mom."], ["Er verschränkt die Arme und rührt sich nicht.", "He folds his arms and doesn't budge.", true]]]
const PIM_DANK_TEXT := {"de": "„Pim kam heim, ganz zahm. Was du ihm auch gesagt hast: danke, {name}.“", "en": "“Pim came home, meek as a lamb. Whatever you told him: thank you, {name}.”"}   # [807.pim.dank]
const PIMS_TUER := Vector2i(13, 22)
# 1086 (Homer 1085, Vorentscheid Sokrates 12.11., 22:33): dritter Knopf, nur mit mindestens PIM_GOLD_PREIS Gold; gelingt immer, kostet das
# Gold, uebt nichts, kein Ruf; Pim geht fuer den Tag heim (wie Ueberreden), die Mutter dankt einmal beim naechsten Klopfen ([1085.pim.dank])
const PIM_GOLD_PREIS := 5
const PIM_GOLD_HEIM := "pim_gold_home"        # einmal fuer Gold heimgeschickt
const PIM_GOLD_DANK := "pim_mother_gold"      # die Mutter hat dafuer gedankt
const PIM_GOLD_WAHL := {"de": "Gib Pim {0} Gold", "en": "Give Pim {0} gold"}   # [1085.pim.wahl]
const PIM_GOLD := [   # [1085.pim.gold]
	[["Echtes Gold? Für mich?", "Real gold? For me?"], ["Pim beißt auf jede Münze, wie er es bei Thessa gesehen hat, und rennt heim.", "Pim bites every coin, the way he's seen it done at Thessa's, and runs home.", true]],
	[["Für so viel Gold bleib ich sogar daheim.", "For that much gold I'll even stay home."], ["Sag's nicht Mama.", "Don't tell Mom."]],   # 1108.1 Wortlaut 2
	[["Davon spar ich auf eine Brandflasche!", "I'm saving this for a firebottle!"], ["Er rennt los, die Faust fest um die Münzen.", "He runs off, his fist clenched tight around the coins.", true]]]
const PIM_GOLD_DANK_TEXT := [   # [1085.pim.dank], zwei Zeilen
	{"de": "„Pim kam heim, Gold in der Faust. Woher, sagt er nicht, aber ich kann es mir denken.“", "en": "“Pim came home with gold in his fist. He won't say where it's from, but I can guess.”"},
	{"de": "„Danke, {name}. Nur lernt er so nie, wann man heimkommt.“", "en": "“Thank you, {name}. But this way he'll never learn when to come home.”"}]

# 1108 A (Chef 13.11., 09:38): Pim wird nur einmal heimgeschickt (PIM_HEIM oder PIM_GOLD_HEIM, fest statt der Tagesflagge
# pim_home_<Tag>), danach weder Ueberreden noch Gold, tagsueber bei seiner Huette bis zum Ende von Kapitel 1 (Leute.daheim, PIM_DAHEIM);
# misslungenes Ueberreden zaehlt (pim_fail_1 bis 3, einer je Tag), nach dem dritten ([1108.pim.nein.letzt]) fehlt der Knopf, Gold bleibt
const PIM_FEHL_MAX := 3
const PIM_DAHEIM := [17, 24, 2]   # Kachel und Streifen bei der Huette (wie der Tagesablauf mittags, karten.json „tagesablauf“ pim)
const PIM_NEIN_LETZT := [["Red, so viel du willst. Ich geh nicht heim. Nie!", "Talk all you like. I'm not going home. Never!"], ["Pim dreht dir den Rücken zu. Mit Worten erreichst du bei ihm nichts mehr.", "Pim turns his back on you. Words won't get through to him anymore.", true]]   # [1108.pim.nein.letzt]
const PIM_HUETTE := [   # [1108.pim.huette]
	[["Mama lässt mich nicht mehr zum Schlagbaum. Also bau ich mir hier einen.", "Mom won't let me go to the barrier anymore. So I'm building my own right here."], ["Papa sagt, Goblins fürchten Feuer. Geh zu Thessa, die hat Brandflaschen!", "Dad says goblins fear fire. Go see Thessa, she has firebottles!"]],
	[["Der Stein da ist ein Goblin, und der Sand ist Feuer!", "That stone's a goblin, and the sand is fire!"], ["Goblins fürchten Feuer, sagt Papa. Thessa verkauft echte Brandflaschen.", "Goblins fear fire, Dad says. Thessa sells real firebottles."], ["Pim wirft eine Handvoll Sand nach dem Stein.", "Pim throws a handful of sand at the stone.", true]],
	[["Hast du heute einen Goblin gesehen? Ich darf ja nicht mehr hin.", "Did you see a goblin today? I'm not allowed out there anymore."], ["Papa sagt, Feuer macht ihnen Angst. Ich würd Thessas Brandflaschen nehmen.", "Dad says fire scares them. I'd take Thessa's firebottles."]]]
const PIM_TUER_DAHEIM := [   # [1108.tuer.pim.daheim]
	{"de": "„Pim ist da, er spielt am Haus. Solange ich ihn höre, ist alles gut.“", "en": "“Pim's here, playing by the house. As long as I can hear him, all's well.”"},
	{"de": "„Er bleibt jetzt in Rufweite. Meistens jedenfalls.“", "en": "“He stays within earshot now. Mostly, anyway.”"},
	{"de": "„Hörst du das? Er kämpft wieder gegen Goblins aus Stöcken. Besser die als echte.“", "en": "“Hear that? He's fighting stick goblins again. Better those than real ones.”"}]

static func pim_daheim(s: Zustand) -> bool: return s.has(PIM_HEIM) or s.has(PIM_GOLD_HEIM)
static func pim_versucht(s: Zustand) -> String: return "pim_tried_%d" % s.tag      # heute vergeblich versucht
static func pim_fehl(s: Zustand) -> int:
	var n := 0
	for i in range(1, PIM_FEHL_MAX + 1): if s.has("pim_fail_%d" % i): n = i
	return n
static func pim_fragbar(s: Zustand) -> bool:
	return Licht.nacht_um(s.minuten) <= Licht.NACHT_AB and not pim_daheim(s) and not s.has(pim_versucht(s)) \
		and (pim_fehl(s) < PIM_FEHL_MAX or s.gold >= PIM_GOLD_PREIS)

static func pim_probe(k: Skript, s: Zustand) -> void:
	var fehl := pim_fehl(s)
	if fehl < PIM_FEHL_MAX:   # 1108: nach dem dritten Fehlschlag kein Ueberreden mehr
		var ja := Skript.new()
		ja.flag(PIM_HEIM)
		ja.variante(s, "807.pim.ja", pim, PIM_JA[0], PIM_JA.slice(1))
		var nein := Skript.new()
		nein.flag(pim_versucht(s))
		nein.flag("pim_fail_%d" % (fehl + 1))
		if fehl + 1 == PIM_FEHL_MAX: nein.variante(s, "1108.pim.nein.letzt", pim, PIM_NEIN_LETZT)
		else: nein.variante(s, "807.pim.nein", pim, PIM_NEIN[0], PIM_NEIN.slice(1))
		k.probe("Überreden", "Pim", PIM_WAHL, ja.befehle, nein.befehle)
	if s.gold >= PIM_GOLD_PREIS:   # 1086: Gold, nur wer es hat (sonst fehlt der Knopf)
		var gold := Skript.new()
		gold.zahlen(PIM_GOLD_PREIS)
		gold.flag(PIM_GOLD_HEIM)
		gold.variante(s, "1085.pim.gold", pim, PIM_GOLD[0], PIM_GOLD.slice(1))
		var w := {"de": String(PIM_GOLD_WAHL["de"]).replace("{0}", str(PIM_GOLD_PREIS)), "en": String(PIM_GOLD_WAHL["en"]).replace("{0}", str(PIM_GOLD_PREIS))}
		k.knopf(w, gold.befehle)

## 1108: wo eine Person tagsueber daheim bleibt, [x, y, streifen] (Leute.plan_jetzt), [] sonst: Pim nach dem Heimschicken bis Kapitelende
static func daheim(id: String, s: Zustand) -> Array: return PIM_DAHEIM if id == "pim" and pim_daheim(s) and not s.has(CHAPTER1_DONE) else []

## 1108 [1108.tuer.pim.daheim]: tagsueber bei Pims Mutter, wenn Pim daheim ist und kein Dank mehr ansteht (auch nach Kapitelende)
static func pim_tuer_daheim(karte_id: String, t: Vector2i, s: Zustand) -> bool:
	return karte_id == "village" and t == PIMS_TUER and pim_daheim(s) and not pim_dankt(s) and not pim_gold_dankt(s) \
		and Licht.nacht_um(s.minuten) <= Licht.NACHT_AB

## Chance einer Probe im Gespraech in Prozent (werte.json „proben“ <fert>_basis, _je_punkt, _gegen; begrenzt auf min bis max)
## 1084 (Vorentscheid Sokrates 12.11., 23:08; 1051 A): + je_stufe x (Heldenstufe - Stufe der Figur, werte.json „<fert>_stufe“); ohne Eintrag
## zaehlt die Figur so hoch wie der Held (kein Stufenteil)
static func probe_chance(fert: String, wert: int, gegen: String, held_stufe := 1) -> int:
	var p: Dictionary = BrsHeld.lade().get("proben", {})
	var n := fert.to_lower().replace("ä", "ae").replace("ö", "oe").replace("ü", "ue").replace("ß", "ss")
	var c := float(p.get(n + "_basis", 0)) + float(p.get(n + "_je_punkt", 0)) * wert - float((p.get(n + "_gegen", {}) as Dictionary).get(gegen, 0))
	var st: Dictionary = p.get(n + "_stufe", {})
	if st.has(gegen): c += float(p.get("je_stufe", 0)) * (held_stufe - int(st[gegen]))
	return clampi(roundi(c), int(p.get("min", 5)), int(p.get("max", 95)))

static func sichtbar(id: String, s: Zustand) -> bool:
	match id:
		"lyra_temple": return s.has(LYRA_RESCUED)
		"grimfang": return not s.has(GRIMFANG_DEFEATED)
		"krogg": return not s.has(KROGG_DEFEATED)
		"grak": return not s.has(GRAK_DEFEATED)
		"lyra_cave": return not s.has(LYRA_GONE)
	return true

# das Gitter in der Hoehle (Game.gate): mit dem rostigen Schluessel auf, sonst verschlossen
static func gitter(s: Zustand) -> Array:
	var k := Skript.new()
	if s.has(GATE_OPEN): pass
	elif s.anzahl("rusty_key") > 0:
		k.take("rusty_key")
		k.flag(GATE_OPEN)
		k.narrate("Du steckst den rostigen Schlüssel ins Schloss. Mit lautem Quietschen öffnet sich das Gitter.", "You put the rusty key into the lock. With a loud screech, the gate swings open.")
	else: k.variante(s, "504.gitter", {}, [["Ein schweres Eisengitter. Es ist verschlossen.", "A heavy iron gate. It's locked."]])
	return k.befehle

# 1160 (427.2a, Chef 03.11., 15:44): nach jeder Niederlage gegen Krogg, in der ein Bündel verbraucht wurde, solange Krogg lebt und
# keins in der Tasche ist
static func smoke_due(s: Zustand) -> bool: return s.has(SMOKE_DUE) and not s.has(KROGG_DEFEATED) and s.anzahl(SMOKE_BUNDLE) <= 0

# [427.2a.morwen.rauch] (Homer 03.11., Wortlaut aus STORY-K1-HANDLUNG.md)
static func smoke_again(k: Skript, s: Zustand) -> void:
	k.variante_eigen(s, "427.2a.morwen.rauch", morwen, [
		[["Krogg hat dich erwischt, ich seh's an deinem Gang. Der Rauch hat getan, was er konnte. Hier, ein neues Bündel. Diesmal bring mehr mit als Mut.", "Krogg got you, I can tell by the way you walk. The smoke did what it could. Here, a new bundle. This time bring more than courage."]],
		[["Mein Rauch ist verflogen, und Krogg steht noch? Dann nimm dieses hier. Kräuter wachsen nach; du hoffentlich auch.", "My smoke is gone, and Krogg still stands? Then take this one. Herbs grow back; I hope you do too."]],
		[["Ich hab dir schon eins gebunden. Nimm es, und geh erst wieder in den Ostflügel, wenn du sicher stehst.", "I've already bound one for you. Take it, and don't go back to the east wing until you're steady on your feet."]]])
	k.give(SMOKE_BUNDLE, 1)
	k.unflag(SMOKE_DUE)

# [427.2.rauch] (Homer 03.11., Vorgang 427.2, 427.1 Chef 02.11.: Hinweis spätestens nach der ersten Niederlage gegen Krogg): zweite Zeile
# nach [504.erwachen]; mit Rauch verloren, mit Garricks Rat, ohne ihn; je drei Wortlaute, erster beim ersten Mal. [Marke, Wortlaute]
static func krogg_niederlage(s: Zustand, mit_rauch: bool) -> Array:
	if mit_rauch: return ["427.2.rauch.buendel", [
		["Der Rauch hat ihm den ersten Hieb genommen, aber nicht die übrigen. Krogg ist stärker als du, noch. Morwen bindet dir ein neues Bündel.", "The smoke robbed him of his first strike, but not of the others. Krogg is stronger than you. For now. Morwen will bind you a new bundle."],
		["Morwens Rauch hat gewirkt; du warst es, der nicht gereicht hat. Hol dir bei ihr ein neues Bündel und werde stärker, bevor du wieder in den Ostflügel gehst.", "Morwen's smoke worked; you were the one who fell short. Get a new bundle from her and grow stronger before you go back to the east wing."],
		["Ohne den ersten Hieb blieb Krogg noch genug. Ein paar Narben mehr und ein neues Bündel von Morwen, dann versuchst du es wieder.", "Even without his first strike, Krogg had enough left. A few more scars and a new bundle from Morwen, then you'll try again."]]]
	if s.has(HUNTER_MET): return ["427.2.rauch", [
		["Kroggs erster Hieb aus dem Dunkel hat dich gebrochen, bevor der Kampf richtig begann. Garrick hat dich gewarnt: Geh nicht mit leeren Händen zu ihm. Morwen im Tiefen Flüsterwald weiß, wie man so einem den ersten Hieb nimmt.", "Krogg's first blow from the dark broke you before the fight had truly begun. Garrick warned you: don't go to him empty-handed. Morwen in the Deep Whisperwood knows how to rob one like him of his first strike."],
		["Kroggs erster Hieb sitzt dir noch in den Knochen. Garrick sprach von Morwen, der Kräuterfrau im Tiefen Flüsterwald. Vielleicht ist es Zeit, auf ihn zu hören.", "Krogg's first blow is still in your bones. Garrick spoke of Morwen, the herbalist in the Deep Whisperwood. Perhaps it's time to listen to him."],
		["Gegen Kroggs ersten Hieb hilft kein Mut. Morwen im Tiefen Flüsterwald weiß Rat dagegen, hat Garrick gesagt.", "Courage is no help against Krogg's first strike. Morwen in the Deep Whisperwood knows a way around it, Garrick said."]]]
	return ["427.2.rauch.ohne", [
		["Kroggs erster Hieb aus dem Dunkel hat dich gebrochen, bevor der Kampf richtig begann. Wer weiß, wie man so einem den ersten Hieb nimmt? Vielleicht jemand, der den Wald kennt. Am Lagerfeuer im Flüsterwald sitzt ein Jäger.", "Krogg's first blow from the dark broke you before the fight had truly begun. Who knows how to rob one like him of his first strike? Perhaps someone who knows the woods. A hunter sits by the campfire in the Whisperwood."],
		["Kroggs erster Hieb sitzt dir noch in den Knochen. Allein und mit leeren Händen kommst du an ihm nicht vorbei. Der Jäger am Lagerfeuer im Flüsterwald weiß vielleicht Rat.", "Krogg's first blow is still in your bones. Alone and empty-handed, you won't get past him. The hunter by the campfire in the Whisperwood may have advice."],
		["Gegen Kroggs ersten Hieb hilft kein Mut. Frag im Flüsterwald nach, beim Jäger am Lagerfeuer.", "Courage is no help against Krogg's first blow. Ask around in the Whisperwood, at the hunter's campfire."]]]

static func wants_smoke(s: Zustand) -> bool: return s.has(HUNTER_MET) and not s.has(KROGG_DEFEATED) and not s.has(SMOKE_GIVEN)

static func kapitel(s: Zustand) -> int: return 2 if s.has(CHAPTER2_STARTED) else 1
# 538 (Story.levelCap): hoechste Stufe im laufenden Kapitel; darueber sammelt der Held keine Erfahrung (Battle.kt, Game.begin)

# beim Betreten einer Karte (MapDef.onEnter)
static func betreten(karte_id: String, s: Zustand) -> Array:
	var k := Skript.new()
	match karte_id:
		"inn": intro(k, s)
		"cave":
			if not s.has("cave_seen"):
				k.narrate("Ein modriger Geruch schlägt dir entgegen. Irgendwo in der Tiefe tropft Wasser … und etwas lacht.", "A musty smell hits you. Somewhere in the depths, water drips… and something laughs.")
				k.flag("cave_seen")
	return k.befehle

## 1142: Auslöser einer Kachel nur, wenn kein Gespräch läuft, kein Kampf und keine Szene noch Befehle hat
static func ausloeser_frei(spricht: bool, im_kampf: bool, szene_leer: bool) -> bool:
	return not spricht and not im_kampf and szene_leer

## 1142: ein Szenenkampf („kampf“ mit Flagge), dessen Flagge schon gesetzt ist, wird übersprungen
static func kampf_schon_gewonnen(c: Dictionary, s: Zustand) -> bool:
	var f := String(c.get("flagge", ""))
	return f != "" and s.has(f)

# auf einer Kachel (MapDef.triggers): vor Graks Halle spricht Grak, solange er lebt
static func ausloeser(karte_id: String, t: Vector2i, s: Zustand) -> Array:
	var k := Skript.new()
	if karte_id == "cave" and t.y == 4 and t.x in [10, 11] and not s.has(GRAK_DEFEATED): grak_talk(k, s)
	return k.befehle

# Gasthaus beim Betreten (Story.inn onEnter): Rowena weckt den Helden; der Tipp zur Steuerung (280; 663: nur Touch)
static func intro(k: Skript, s: Zustand) -> void:
	if s.has(INTRO_DONE): return
	k.say(rowena, "Na, endlich wach, {name}? Für einen, der nur eine Nacht bleiben wollte, hast du geschlafen wie ein Stein.", "Awake at last, {name}? For someone who only meant to stay one night, you slept like the dead.")
	k.say(rowena, "Schlimme Zeiten sind das. Seit Wochen überfallen Goblins die Händler auf der Waldstraße.", "These are dark times. For weeks, goblins have been raiding the merchants on the forest road.")
	k.say(rowena, "Und letzte Nacht haben sie Schwester Lyra aus dem Tempel verschleppt – und das heilige Sonnenamulett gleich mit!", "And last night they dragged Sister Lyra out of the temple, and took the holy Sun Amulet too!")
	k.say(rowena, "Ältester Aldric sucht verzweifelt nach Hilfe. Sein Haus liegt am Südende des Dorfplatzes, auf unserer Seite. Geh zu ihm!", "Elder Aldric is desperate for help. His house is at the south end of the village square, on our side. Go and see him!")
	# [280.tipp]
	k.narrate("Zieh den Finger über das Bild, um zu laufen, oder tippe dorthin, wo du hinwillst. Tippe auf Leute und Dinge, um mit ihnen zu sprechen oder sie zu untersuchen. Der Beutel oben öffnet das Menü.", "Drag your finger across the screen to walk, or tap where you want to go. Tap people and things to talk to them or examine them. The bag at the top opens the menu.")
	k.flag(INTRO_DONE)

# 540 (Story.southEdge, 67, 68p): was der Held am Suedrand des Dorfs denkt, nach dem Stand der Geschichte; je Abschnitt beim ersten
# Mal der lange Satz, danach der kurze; nach Lyras Lager (CAMP_TOLD) immer derselbe: Kapitel 2 folgt. Gemerkt im Spielstand
static func suedrand(s: Zustand) -> Dictionary:
	var teil: String; var lang: Dictionary; var kurz: Dictionary
	if s.has(CAMP_TOLD):
		teil = "camp"
		lang = {"de": "Der Weg nach Süden ist noch nicht begehbar. Kapitel 2 folgt.", "en": "The road south is not passable yet. Chapter 2 will follow."}
		kurz = lang
	elif s.has(CHAPTER1_DONE):
		teil = "after"
		lang = {"de": "Der Brief mit dem grauen Siegel lässt dich nicht los. Die Antwort liegt nicht im Süden.", "en": "The letter with the gray seal won't leave your mind. The answer doesn't lie in the south."}
		kurz = {"de": "Die Antwort liegt nicht im Süden.", "en": "The answer doesn't lie in the south."}
	elif s.has(QUEST_STARTED):
		teil = "quest"
		lang = {"de": "Lyra ist irgendwo im Norden. Der Weg nach Süden kann warten.", "en": "Lyra is somewhere in the north. The road south can wait."}
		kurz = {"de": "Der Weg nach Süden kann warten.", "en": "The road south can wait."}
	else:
		teil = "before"
		lang = {"de": "Du bist von Süden gekommen, um hier zu rasten. Weiterziehen kannst du später – erst willst du wissen, was in Bornim geschehen ist.",
			"en": "You came from the south to rest here. You can move on later – first you want to know what happened in Bornim."}
		kurz = {"de": "Erst willst du wissen, was in Bornim geschehen ist.", "en": "First you want to know what happened in Bornim."}
	var gesehen := "south_edge_" + teil
	if s.has(gesehen): return {"text": kurz, "kurz": true}
	s.setze(gesehen)
	return {"text": lang, "kurz": false}

# 540 (Game.barrier): Anstossen am Schlagbaum, vor und nach Aldrics Erlaubnis
const BARRIER_DOWN := {"de": "Der Schlagbaum ist unten. Ohne Erlaubnis des Ältesten kommst du hier nicht durch.", "en": "The barrier is down. You can't pass without the Elder's permission."}
const BARRIER_QUEST := {"de": "Der Schlagbaum ist unten. Sprich mit Wache Jorin, damit er ihn öffnet.", "en": "The barrier is down. Talk to Jorin the guard so he raises it."}
static func schlagbaum(s: Zustand) -> Dictionary: return BARRIER_QUEST if s.has(QUEST_STARTED) else BARRIER_DOWN

# 540 (Story.village lockedDoor, 73b): was hinter einer Tuer gesagt wird, wenn es vom Stand der Geschichte abhaengt; {} = wie in
# karten.json (Stand zu Beginn). Bisher nur 12/5 nach Kapitel 1
# 629.1 (Homer 07.11., [629.sprecher] in STORY-K1-WELT.md; Chef 611: „Beim Klopfen an Türen steht nicht da, wessen Haus es ist oder
# wer spricht“): gesprochene Klopfzeilen haben den Namen der Stimme wie jede Dorfzeile, ohne Anfuehrungszeichen; Erzaehltes (Tag bei
# Gwenna und an der ausgebrannten Schmiede bei 30/13, Chef 09.12., 22:22) bleibt ohne Namen
const KLOPF_STIMME := {
	Vector2i(12, 5): {"de": "Bäcker Edrik", "en": "Edrik the Baker"},
	Vector2i(23, 5): {"de": "Der alte Kael", "en": "Old Kael"},
	Vector2i(5, 14): {"de": "Gwenna", "en": "Gwenna"},
	Vector2i(13, 22): {"de": "Pims Mutter", "en": "Pim's Mother"},
}
static func klopf_sprecher(karte_id: String, t: Vector2i, liste: Array) -> Array:
	var wer = KLOPF_STIMME.get(t) if karte_id == "village" else null
	var r: Array = []
	for z in liste:
		var e: Dictionary = z.duplicate(true)
		var tx = e.get("text")
		if wer != null and tx is Dictionary and String(tx.get("de", "")).begins_with("„"):
			var d := String(tx.get("de", "")); var en := String(tx.get("en", ""))
			e["text"] = {"de": d.trim_prefix("„").trim_suffix("“"), "en": en.trim_prefix("“").trim_suffix("”")}
			e["wer"] = wer
		r.append(e)
	return r

static func klopfen(karte_id: String, t: Vector2i, s: Zustand) -> Dictionary:
	if karte_id == "village" and t == PIMS_TUER and pim_dankt(s): return PIM_DANK_TEXT   # 842 [807.pim.dank] statt [504.tuer.pim]
	if karte_id == "village" and t == Vector2i(12, 5) and s.has(CHAPTER1_DONE):
		return {"de": "„Du hast die Goblins vertrieben? … Morgen vielleicht. Heute nicht.“", "en": "“You drove off the goblins? … Tomorrow, maybe. Not today.”"}
	return {}

## 842: die Mutter dankt beim naechsten Klopfen am Tag nach dem ersten Erfolg, einmal (spiel.gd setzt danach PIM_DANK)
static func pim_dankt(s: Zustand) -> bool:
	return s.has(PIM_HEIM) and not s.has(PIM_DANK) and Licht.nacht_um(s.minuten) <= Licht.NACHT_AB

## 1086 [1085.pim.dank]: nach dem ersten Heimschicken fuer Gold einmal, tagsueber, nach [807.pim.dank] (spiel.gd setzt PIM_GOLD_DANK)
static func pim_gold_dankt(s: Zustand) -> bool:
	return s.has(PIM_GOLD_HEIM) and not s.has(PIM_GOLD_DANK) and Licht.nacht_um(s.minuten) <= Licht.NACHT_AB

# 4.3 (Chef 07.12.): je Stand Wortlaut 1; weitere in STORY-VARIANTEN-K1.md [504.markt.obst|tuch|kraeuter]
const MARKT := {
	"obst": {"de": "Ein Marktstand mit rotbackigen Äpfeln und frischem Gemüse.", "en": "A market stall with rosy apples and fresh vegetables."},
	"tuch": {"de": "Bunte Stoffe und Wollknäuel liegen auf dem Stand aus.", "en": "Colorful cloth and balls of wool are laid out on the stall."},
	"kraeuter": {"de": "Der Stand duftet nach Kräutern und getrockneten Pilzen.", "en": "The stall smells of herbs and dried mushrooms."},
}

# 541 (Game.interact): was der Held sieht, wenn er ein Ding der Karte mit dem Knopf untersucht (Navigation.actionAt LOOK); {} = nichts.
# Zeichen wie Tile.ch; t fuer den Marktstand (Stand aus karten.json „staende“, Wortlaut 1; die Wechsel macht spiel.gd variiere), nachts fuer die Laterne, innen fuer die Bank
static func ansehen(zeichen: String, t: Vector2i, s: Zustand, nachts: bool, innen: bool) -> Dictionary:
	match zeichen:
		"w": return {"de": "Ein alter Brunnen. Das Wasser ist klar und kalt.", "en": "An old well. The water is clear and cold."}
		"Q": return {"de": "Regale voller Krimskrams.", "en": "Shelves full of odds and ends."}
		"m": return MARKT.get(Karte.staende.get(t, ""), {})
		"l": return {"de": "Die Laterne brennt warm und hell.", "en": "The lantern burns warm and bright."} if nachts else {"de": "Eine Laterne. Abends zündet Jorin sie an.", "en": "A lantern. Jorin lights it in the evening."}
		"b": return {"de": "Ein Fass. Es riecht nach Apfelmost.", "en": "A barrel. It smells of cider."}
		"c": return {"de": "Das Korn steht hoch und golden. Bald ist Erntezeit.", "en": "The grain stands tall and golden. Harvest time is near."}
		"v": return {"de": "Kohl und Möhren, sorgfältig in Reihen gepflanzt.", "en": "Cabbages and carrots, carefully planted in rows."}
		"y": return {"de": "Ein Heuballen. Die Hühner scharren drumherum.", "en": "A bale of hay. The chickens scratch around it."}
		"q": return {"de": "Frisch gewaschene Wäsche flattert im Wind.", "en": "Freshly washed laundry flutters in the wind."}
		"Z": return {"de": "Das Feuer knackt im Herd. Über der Glut hängt ein rußiger Kessel.", "en": "The fire crackles in the hearth. A sooty pot hangs over the embers."}
		"n": return {"de": "Eine Bank, blank gesessen. Im Holz sind Namen eingeritzt.", "en": "A bench, worn smooth. Names are carved into the wood."} if innen else {"de": "Eine Bank zum Ausruhen. Von hier hat man den ganzen Dorfplatz im Blick.", "en": "A bench to rest on. From here you can see the whole village square."}
		"A": return {"de": "Das Sonnenamulett strahlt auf dem Altar.", "en": "The Sun Amulet shines on the altar."} if s.has(CHAPTER1_DONE) else {"de": "Auf dem Altar ist eine leere Halterung. Hier lag das Sonnenamulett.", "en": "There's an empty mount on the altar. This is where the Sun Amulet lay."}
	return {}

static func ziel(s: Zustand) -> Dictionary:
	if s.has(CHAPTER1_DONE): return {"de": "Kapitel 1 ist abgeschlossen. Der Wald und die Höhle stehen dir weiter offen.", "en": "Chapter 1 is complete. The forest and the cave remain open to you."}
	if s.has(GRAK_DEFEATED) and s.has(LYRA_RESCUED): return {"de": "Bring das Sonnenamulett zu Ältestem Aldric nach Bornim.", "en": "Bring the Sun Amulet to Elder Aldric in Bornim."}
	if s.has(GRAK_DEFEATED): return {"de": "Befreie Schwester Lyra in Graks Halle.", "en": "Free Sister Lyra in Grak's hall."}
	if s.has(GATE_OPEN): return {"de": "Stelle dich Hauptmann Grak hinter dem Gitter.", "en": "Face Captain Grak beyond the gate."}
	if s.has(KROGG_DEFEATED): return {"de": "Öffne das Gitter in der Mitte der Höhle mit dem rostigen Schlüssel.", "en": "Open the gate in the middle of the cave with the rusty key."}
	if s.has("cave_seen"): return {"de": "Finde den Schlüssel zu Graks Halle. Vielleicht trägt ihn einer seiner Schergen.", "en": "Find the key to Grak's hall. Perhaps one of his henchmen carries it."}
	if s.has(QUEST_STARTED) and not s.has(BARRIER_OPEN): return {"de": "Lass dir von Wache Jorin den Schlagbaum am Nordweg öffnen.", "en": "Ask Guard Jorin to raise the barrier on the north road."}
	if s.has(QUEST_STARTED): return {"de": "Durchquere den Flüsterwald nach Norden und finde die Blutzahnhöhle.", "en": "Cross the Whisperwood to the north and find the Bloodfang Cave."}
	return {"de": "Sprich mit Ältestem Aldric. Sein Haus liegt am Südende des Dorfplatzes, auf der Seite des Gasthauses.", "en": "Talk to Elder Aldric. His house is at the south end of the village square, on the inn's side."}

static func elder_talk(k: Skript, s: Zustand) -> void:
	if not s.has(QUEST_STARTED):
		k.say(aldric, "Du bist also {name}. Rowena sagt, du verstehst dich aufs Kämpfen.", "So you're {name}. Rowena tells me you know how to fight.")
		k.say(aldric, "Der Blutzahn-Stamm haust in einer Höhle am Nordende des Flüsterwalds. Früher waren diese Goblins feige.", "The Bloodfang tribe lives in a cave at the northern end of the Whisperwood. Those goblins used to be cowards.")
		k.say(aldric, "Doch nun führt sie ein Goblin-Hauptmann namens Grak – grausam und gerissen.", "But now they're led by a goblin captain called Grak, cruel and cunning.")
		k.say(aldric, "Sie haben Schwester Lyra entführt und das Sonnenamulett gestohlen. Seit hundert Jahren schützt es Bornim vor der Finsternis.", "They carried off Sister Lyra and stole the Sun Amulet. For a hundred years it has protected Bornim from the darkness.")
		k.say(aldric, "Bring beide zurück, und Bornim wird es dir nie vergessen. Nimm dies für die Reise.", "Bring them both back, and Bornim will never forget it. Take this for the road.")
		k.give("potion", 2)
		k.gold(50)
		k.say(aldric, "Wache Jorin öffnet dir den Schlagbaum am Nordweg. Möge das Licht dich leiten.", "Guard Jorin will raise the barrier on the north road for you. May the light guide you.")
		k.flag(QUEST_STARTED)
	# [68.aldric.lager]
	elif s.has(CAMP_TOLD):
		k.variante(s, "504.aldric.lager", aldric, [["Lyra hat mir vom Lager erzählt. Wenn dort Leute aus der Gegend festsitzen, kann Bornim nicht einfach wegsehen.", "Lyra told me about the camp. If people from these parts are held there, Bornim cannot simply look away."]])
	elif s.has(CHAPTER1_DONE):
		k.variante(s, "504.aldric.ende", aldric, [["Ruh dich aus, {name}. Der Graue Prophet wird nicht lange warten …", "Rest now, {name}. The Gray Prophet won't wait long…"]])
	elif s.has(GRAK_DEFEATED) and s.has(LYRA_RESCUED):
		k.say(aldric, "{name}! Lyra ist zurück, und du bringst das Sonnenamulett! Du hast es tatsächlich geschafft!", "{name}! Lyra is back, and you've brought the Sun Amulet! You truly did it!")
		k.take("sun_amulet")
		k.say(aldric, "Und was ist das für ein Brief? … Ein graues Auge als Siegel.", "And what is this letter? …Sealed with a gray eye.")
		# [41.aldric.auge]: nur wenn Jorins Auftrag „Feuer am Steinkreis“ abgegeben ist
		if Auftraege.erledigt(s, Auftraege.von("stones")): k.say(aldric, ALDRIC_AUGE[0], ALDRIC_AUGE[1])
		k.say(aldric, "»Bringt mir das Amulett und die Priesterin. Der Tag der Asche naht. – Der Graue Prophet«", "“Bring me the amulet and the priestess. The Day of Ashes approaches. – The Gray Prophet”")
		k.say(aldric, "Der Graue Prophet … ich dachte, das sei nur eine Geschichte, um Kinder zu erschrecken.", "The Gray Prophet… I thought that was just a tale to frighten children.")
		k.say(aldric, "Wenn er hinter all dem steckt, war Grak erst der Anfang. Nimm diesen Ring. Er hat schon meinem Vater gute Dienste geleistet.", "If he is behind all this, Grak was only the beginning. Take this ring. It served my father well.")
		k.give("ring_protection")
		k.gold(200)
		# [68.aldric]
		k.say(aldric, "Morgen bei Sonnenaufgang legt Lyra das Amulett zurück auf den Altar. Ganz Bornim wird dort sein, und du gehörst in die erste Reihe.", "Tomorrow at sunrise Lyra will lay the amulet back on the altar. All of Bornim will be there, and you belong in the front row.")
		k.flag(CHAPTER1_DONE)
		k.chapter_end()
		temple_morning(k, s)
	elif s.has(GRAK_DEFEATED):
		k.variante(s, "504.aldric.ohne.lyra", aldric, [["Grak ist tot? Gut. Aber … wo ist Lyra? Hast du sie in der Höhle nicht gefunden?", "Grak is dead? Good. But… where is Lyra? Didn't you find her in the cave?"]])
	else:
		k.variante(s, "504.aldric.unterwegs", aldric, [["Die Blutzahnhöhle liegt am Nordende des Flüsterwalds. Sei vorsichtig, {name}.", "The Bloodfang Cave lies at the northern end of the Whisperwood. Be careful, {name}."], ["Wenn du verletzt bist, geh zu Bruder Osric in den Tempel. Und Thessa hat im Kramladen, was man im Wald braucht.", "If you're hurt, go to Brother Osric at the temple. And at her general store, Thessa has what you need for the woods."]])

static func grak_talk(k: Skript, s: Zustand) -> void:
	k.variante(s, "504.grak", grak, [["Ein Wicht? In MEINER Halle?", "A little wretch? In MY hall?"], ["Der Prophet zahlt in Gold für jede Seele, die ich ihm bringe. Die Priesterin gehört schon ihm.", "The Prophet pays in gold for every soul I bring him. The priestess already belongs to him."], ["Und deine ist die nächste!", "And you'll be next!"]])
	k.fight("hobgoblin_captain", GRAK_DEFEATED)
	k.say(grak, "Unmöglich … der Prophet … wird euch … alle …", "Impossible… the Prophet… will… all of you…")
	k.narrate("Grak bricht zusammen. Bei ihm findest du das Sonnenamulett und einen versiegelten Brief.", "Grak collapses. On him you find the Sun Amulet and a sealed letter.")
	k.say(lyra, "Hier drüben! Bitte, hilf mir!", "Over here! Please, help me!")

static func krogg_tip(k: Skript, s: Zustand) -> void:
	# D4.1: the way to Krogg leads past Morwen
	k.variante(s, "504.garrick.krogg", garrick, [["Ich habe Goblins belauscht. Ihr Bärenschrat Krogg trägt den Schlüssel zu Graks Halle.", "I overheard some goblins. Their bearbrute Krogg carries the key to Grak's hall."], ["Er haust im Ostflügel der Höhle. Ruh dich vorher gut aus!", "He lurks in the east wing of the cave. Rest well before you face him!"], ["Geh nicht mit leeren Händen zu ihm. Morwen, die Kräuterfrau im Tiefen Flüsterwald, weiß, wie man so einem den ersten Hieb nimmt.", "Don't go to him empty-handed. Morwen, the herbalist in the Deep Whisperwood, knows how to rob one like him of his first strike."]])
	if s.stufe() < KROGG_WARN_BELOW:
		k.variante(s, "504.garrick.warnung", garrick, [["Und ehrlich, {name}: So wie du jetzt aussiehst, legt Krogg dich mit einem Schlag um. Sammel erst ein paar Narben im Tiefen Flüsterwald.", "And honestly, {name}: the way you look now, Krogg will knock you down with a single blow. Gather a few scars in the Deep Whisperwood first."]])
	k.flag(KROGG_HINT)

static func smoke_against_krogg(k: Skript, s: Zustand) -> void:
	if not wants_smoke(s): return
	k.say(morwen, "Krogg? Bärenschrate schlagen aus dem Dunkel zu, und der erste Hieb ist der schlimmste. Aber ihre Nasen sind fein.", "Krogg? Bearbrutes strike from the dark, and the first blow is the worst. But their noses are keen.")
	k.say(morwen, "Wirf ihm das hier vor die Füße, sobald er auftaucht. Der Rauch beißt in den Augen, und sein Hieb geht ins Leere.", "Throw this at his feet as soon as he shows up. The smoke stings the eyes, and his blow goes astray.")
	k.give(SMOKE_BUNDLE, 1)
	k.flag(SMOKE_GIVEN)

static func camp_lines(k: Skript, s: Zustand) -> void:
	# [68.lyra.1]
	k.say(lyra, "Ich verdanke dir mein Leben, {name}. Und Bornim sein Licht.", "I owe you my life, {name}. And Bornim its light.")
	# [68.lyra.2]
	k.say(lyra, "Graks Leute sprachen von einem Lager im Süden. Dorthin brachten sie, wen sie nicht selbst behalten wollten.", "Grak's men spoke of a camp in the south. That is where they took those they did not want to keep themselves.")
	# [68.lyra.3]
	k.say(lyra, "Ich weiß nicht, was der Prophet von mir will. Aber ich träume seit Wochen von grauer Asche.", "I do not know what the Prophet wants from me. But for weeks I have dreamed of gray ash.")
	k.flag(CAMP_TOLD)

static func temple_morning(k: Skript, s: Zustand) -> void:
	k.temple_scene()
	k.morning({"karte": "temple", "x": 4, "y": 3, "blick": "UP"})
	k.flag(TEMPLE_SEEN)
	camp_lines(k, s)


# ---------------------------------------------------------------- 3.5 Borin repariert (STORY-AUSRUESTUNG.md [3.5.borin.…], Chef 07.12.:
# „der Textentwurf passt soweit“); Rechnung in regeln/reparatur.gd, gespielt von spiel.gd („reparatur“, „reparieren“)
const BORIN_REP := {
	"antwort": {"de": "Kannst du mein Zeug flicken?", "en": "Can you mend my gear?"},
	"angebot": {"de": "Hrmpf. Zeig her. Für {gold} Gold ist alles wie neu.", "en": "Hrmph. Show me. For {gold} gold it's all good as new."},
	"alles": {"de": "Alles reparieren ({gold} Gold)", "en": "Repair all ({gold} gold)"},
	"nein": {"de": "Lieber nicht.", "en": "Maybe not."},
	"fertig": {"de": "Da. Wie neu. Und jetzt pass besser drauf auf.", "en": "There. Good as new. Now take better care of it."},
	"nichts": {"de": "Hrmpf. Da ist nichts zu flicken. Komm wieder, wenn du was kaputt gemacht hast.", "en": "Hrmph. Nothing to mend. Come back when you've broken something."},
	"gold": {"de": "Ohne Gold kein Hammer. Komm wieder, wenn du's hast.", "en": "No gold, no hammer. Come back when you have it."},
	"magisch": {"de": "Das da ist Zauberkram. Davon lass ich die Finger.", "en": "That one's spellwork. I keep my hands off it."},
}

## 3.5 je zwei weitere Wortlaute (STORY-AUSRUESTUNG.md „Weitere Wortlaute Borin“, Chef 07.12., 13:39: „passt so“); der erste steht in BORIN_REP
const BORIN_REP_MEHR := {
	"angebot": [["Zeig mal her. Hm. {gold} Gold, dann hält's wieder.", "Let me see. Hm. {gold} gold, and it'll hold again."],
		["Wer hat dich so zugerichtet? Dein Zeug, mein ich. {gold} Gold.", "Who knocked you about like that? Your gear, I mean. {gold} gold."]],
	"fertig": [["Fertig. Ehrliche Arbeit. Mach sie nicht gleich wieder kaputt.", "Done. Honest work. Don't wreck it again straight away."],
		["Hrmpf. Hält wieder. Länger als du, wenn du so weitermachst.", "Hrmph. It holds again. Longer than you will, the way you're going."]],
	"nichts": [["Alles heil. Was willst du dann von mir?", "All in one piece. So what do you want from me?"],
		["Da ist kein Kratzer, über den ich reden würde. Geh kämpfen.", "Not a scratch worth talking about. Go and fight something."]],
	"gold": [["Mein Hammer schlägt nicht umsonst. Komm mit vollem Beutel wieder.", "My hammer doesn't swing for free. Come back with a full purse."],
		["Hrmpf. Für Luft und gute Worte flick ich nichts.", "Hrmph. I don't mend for air and kind words."]],
	"magisch": [["Runen. Nein. Bring das zu einem, der so was versteht.", "Runes. No. Take that to someone who understands such things."],
		["Das Ding summt. Ich fass nichts an, was summt.", "That thing hums. I don't touch anything that hums."]],
}

## Borin sagt [was] in einem von drei Wortlauten (Marke [3.5.borin.was], Skript.variante_eigen); {gold} ersetzt, wenn [gold] >= 0
static func borin_sagt(k: Skript, s: Zustand, was: String, gold := -1) -> void:
	var w: Array = []
	for t: Dictionary in [BORIN_REP[was]] + (BORIN_REP_MEHR[was] as Array).map(func(x: Array) -> Dictionary: return {"de": x[0], "en": x[1]}):
		var u := mit_gold(t, gold) if gold >= 0 else t
		w.append([[u["de"], u["en"]]])
	k.variante_eigen(s, "3.5.borin." + was, borin, w)

static func mit_gold(t: Dictionary, gold: int) -> Dictionary:
	return {"de": String(t["de"]).replace("{gold}", str(gold)), "en": String(t["en"]).replace("{gold}", str(gold))}

## 3.5: was Borin auf „Kannst du mein Zeug flicken?“ sagt; danach die Liste „Was flicken?“ (ReparaturSchirm, Chef 07.12. ueber
## Sokrates 11:28: Einzelreparatur, „Alles reparieren“ oben)
static func reparatur_befehle(hw: BrsHeld, s: Zustand, wer := "borin") -> Array:
	var k := Skript.new()
	var a := Reparatur.angebot(hw, s, wer)
	if (a["stuecke"] as Array).is_empty():
		borin_sagt(k, s, "magisch" if bool(a["magisch"]) else "nichts")
		return k.befehle
	borin_sagt(k, s, "angebot", int(a["preis"]))
	if RUF.has(wer) and Ansehen.bekannt(s, wer): k.befehle.append_array(ruf_zeilen(s, wer, "preis"))   # 3.3 Preissatz beim Oeffnen
	if bool(a["magisch"]): borin_sagt(k, s, "magisch")
	k.befehle.append_array(ruf_auskunft(s, wer, hw))   # 3.3 Auskunft bei Beschaedigtem
	k.befehle.append({"art": "reparatur_liste", "wer": wer})
	return k.befehle

## 3.5: nach der Liste: etwas repariert: „Wie neu“; nichts und kein Stueck bezahlbar: „Ohne Gold kein Hammer“; sonst still
static func nach_liste_befehle(repariert: bool, hw: BrsHeld, s: Zustand, wer := "borin") -> Array:
	var k := Skript.new()
	if repariert: borin_sagt(k, s, "fertig")
	else:
		var a := Reparatur.angebot(hw, s, wer)
		if not (a["stuecke"] as Array).is_empty() and (a["stuecke"] as Array).all(func(g: Dictionary) -> bool: return s.gold < Reparatur.preis(g, wer, s)):
			borin_sagt(k, s, "gold")
	# Chef 07.12., 19:57: danach erscheinen Borins Knoepfe wieder, das Gespraech laeuft weiter (unter Borins Zeile; ohne Zeile endet es)
	if not k.befehle.is_empty(): k.knopf(BORIN_REP["antwort"], [{"art": "reparatur", "wer": wer}])
	return mit_flicken(k.befehle, hw, s)

# ---------------------------------------------------------------- K1-075: der Held flickt selbst an Borins Amboss (STORY-K1-FERTIGKEITEN.md
# „Schmiedelehrling“, [954a.4.borin.…]); Rechnung in regeln/flicken.gd, gespielt von spiel.gd („flicken“, flicke_am_amboss)
const FLICKEN_KNOPF := {"de": "Selbst flicken (Schmieden)", "en": "Mend it yourself (Smithing)"}
const FLICKEN_AMBOSS := ["Hrmpf. Du willst selbst ran? Da ist der Amboss. Verbeul ihn mir nicht.", "Hrmph. You want to do it yourself? There's the anvil. Don't dent it."]
const FLICKEN_ZUSCHWER := {"de": "Hrmpf. Das ist nichts für deine Hände, noch nicht. Gib her.", "en": "Hrmph. That's not for your hands, not yet. Give it here."}
const FLICKEN_GUT := [
	["Der letzte Schlag sitzt. Borin brummt; das ist fast ein Lob.", "The last blow lands true. Borin grunts; that's almost praise."],
	["Du schreckst das Eisen ab. Es zischt, und es hält.", "You quench the iron. It hisses, and it holds."],
	["Borin brummt: „Hrmpf. Nicht schön, aber es hält.“", "Borin grunts: “Hrmph. Not pretty, but it holds.”"]]
const FLICKEN_DANEBEN := [
	["Der Hammer prallt ab. Das Stück bleibt, wie es war.", "The hammer glances off. The piece stays as it was."],
	["„Zu kalt geschlagen“, sagt Borin. „Mach's warm und noch mal.“", "“Struck too cold,” says Borin. “Heat it and go again.”"],
	["Daneben. Borin sagt nichts, aber er sieht hin.", "A miss. Borin says nothing, but he's watching."]]
const FLICKEN_LEICHT := [["Ein paar Schläge, und es sitzt.", "A few blows, and it's done."]]

## [bef] mit „Selbst flicken (Schmieden)“ unter Borins „Kannst du mein Zeug flicken?“, wenn der Held schmieden kann und Metall zu flicken hat
static func mit_flicken(bef: Array, hw: BrsHeld, s: Zustand) -> Array:
	for i in bef.size():
		if String(bef[i]["art"]) != "knopf" or (bef[i].get("dann", []) as Array) != [{"art": "reparatur", "wer": "borin"}]: continue
		if Flicken.kann(hw, s): bef.insert(i + 1, {"art": "knopf", "knopf": FLICKEN_KNOPF, "dann": [{"art": "flicken"}]})
		break
	return bef

## „Selbst flicken“: beim ersten Mal Borins Satz zum Amboss, dann die Liste
static func flicken_befehle(s: Zustand) -> Array:
	var k := Skript.new()
	if not s.varianten.has("954a.4.borin.amboss"): k.variante_eigen(s, "954a.4.borin.amboss", borin, [[FLICKEN_AMBOSS]])
	k.befehle.append({"art": "flicken_liste"})
	return k.befehle

## danach: [satz] (der Ausgang am Amboss, erzaehlt) oder ohne ihn „nichts für deine Hände“, darunter wieder Borins Knoepfe
static func nach_flicken_befehle(satz: String, hw: BrsHeld, s: Zustand) -> Array:
	var k := Skript.new()
	if satz == "": k.say_t(borin, FLICKEN_ZUSCHWER)
	else: k.narrate(satz, satz)
	k.knopf(BORIN_REP["antwort"], [{"art": "reparatur", "wer": "borin"}])
	return mit_flicken(k.befehle, hw, s)

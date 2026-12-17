# Kampf auf der Ebene: Nachträge aus dem Projektplan (Sturz, Treffer, Reichweite, Deckung, Meldungen)

**Ort:** Diese Regeln standen bisher im Projektplan und sind am 13.12. nach `docs/regeln/` übernommen (Thread Christian; Sokrates 13.12., 22:50: „Übernimm dort den Chef-Wortlaut aus dem Plan wörtlich mit Datum, ohne etwas umzuformulieren.“). Der Wortlaut ist unverändert aus dem Plan kopiert; im Plan steht nur noch ein Verweis. Ersetzt ein späteres Chefwort einen Satz, wird der alte Satz als „ersetzt durch …“ markiert, nicht umformuliert (Chef 13.12., 21:52). Offene Fragen: `docs/regeln/offen.md`. Das BRS dazu: `docs/DESIGN-BRS.md`.

## 1. Liegen nach dem Sturz (Plan 4.4.3)

die Regeln kennen das Liegen schon (Kerben: eine Kerbe weniger, nächster Angriff mit Ungunst, kein Platzwechsel nach dem Aufstehen)

## 2. Nach dem Sturz auf die Knie oder angeschlagen stehen (Plan 4.4.3, Chef 11.12., 06:21)

**Richtung Chef 11.12., 06:21:** „ich versuche zumindest wieder auf die Knie zu kommen … Entweder, dass ich dann so angeschlagen rumstehe … oder dass ich halt noch auf den Knien bin … dann ist es vielleicht auch wieder für den Wolf leichter, irgendein Ziel anzugreifen, das nicht flach auf dem Boden liegt.“

## 3. Treffer und Blut (Plan 4.4.3, Chef 11.12., 06:58)

**Regel Chef 06:58:** „die Monster, die Wölfe müssen den Helden treffen, weil wenn sie nicht treffen, kann ich nicht bluten. Okay? Und wenn ich aufstehe, kann es nicht sein, dass ich mir Schilder oder Schwerter durch meine Körperteile stecke oder das Schwert durch das Schild stecke.“

## 4. Angriffsplatz und gemessene Maße (Plan 4.4.3, Sokrates 11.12.)

Sokrates 10:09 „Der Angriffsplatz rückt auf die gemessene Reichweite heran, die Regel bleibt“, 10:39 „Die Maße aus dem Bild gelten, also das, was der Spieler sieht. Gleiche Regel- und Datenwerte daran an und schwäche keinen Test“

## 5. Das gemessene Bild gilt (Plan 4.4.3, Sokrates 11.12., 10:43)

Sokrates 11.12., 10:43 „Danach gilt das gemessene Bild“

## 6. Wiedergänger-Reichweite (Plan 4.4.3, Sokrates 11.12., 10:50)

Wiedergänger (Sokrates 10:50): Regelreichweite der Klaue nach Messung 1,08 bis 1,16 m statt 0,39 bis 0,41 m (die genannten 1,35 m gehörten zur alten Kapsel). Ausgleich, groesse_mess.gd, 200 Kämpfe: Kämpfer gegen drei Wiedergänger Siegquote 0,56/0,62 → 0,42/0,42, Leben am Ende 32 % → 28 %; Magier 0,88/0,92 → 0,84/0,94; einzelner Wiedergänger unverändert 1,00.

## 7. Wiedergänger-Reichweite gebilligt (Plan 4.4.3)

(A, Nachricht 5645, zu „Wiedergänger bekommt seine richtige Reichweite“, Kämpfer gegen drei gewinnt 42 % statt etwa 60 %): gebilligt, der Wert bleibt.

## 8. Grabhund stößt im Biss vor (Plan 4.4.3)

(B, Nachricht 5646, zu „Grabhund darf beim Biss vorstoßen und wege_15894 nimmt den Rückweg vom eigenen Biss aus“)

## 9. Abwehrart in der Meldung (Plan 4.4.3, Sokrates 11.12.)

Die Regel nennt der Ebene die Abwehr des Helden (`mars.abwehr_name`: Schild, Waffe, Ausweichen; `ebene.gd abwehr_art`), die Ebene wählt danach die Abwehrbewegung des Fehlschlags, das Bild weicht aus statt zu parieren, wenn die Regel Ausweichen sagt.

## 10. Streifer bei voll geschluckter Wunde (Plan 4.4.3, Sokrates 11.12.)

Streifer nur im Bild: schluckt die Rüstung den vollen Deckel (`brs.gd endschaden`, Meldung „streif“), kommen zum Blut die Funken des Effekts „parade“ (`fx.anlass.streifer`).

## 11. Deckung als Ausgang eines Angriffs (Plan 4.4.3, Chef 11.12., 10:57 und 10:58)

10:57 Rüstung und Deckung dazu (Deckung: „dann treffe ich den Gegner auch nicht, weil dann schlage ich ja die Deckung“); 10:58 „das muss ja auf der Ebene berechnet werden, dass ich eine Deckung habe“

Zweite Fundstelle derselben Chefworte (Plan 4.4.3, Eintrag zu den Ausgängen eines Angriffs):

Chef 11.12., 10:57: „Deckung, dann treffe ich den Gegner auch nicht, weil dann schlage ich ja die Deckung“; 10:58: „das muss ja auf der Ebene berechnet werden, dass ich eine Deckung habe … und sehe, wie die Deckung geschlagen wird“

**Entschieden, Chef 14.12., 22:13** (Antwort auf Frage 42 von Sokrates 21:27; Wortlaut: „42 A dein Rat, 42 B ja,  42 C  dein Rat., 42 D nein, schützt nicht.“):

- A. Frage: „Schützt volle Deckung ganz, oder macht sie einen Treffer nur viel unwahrscheinlicher?“ Rat: „ganz, das ist ehrlicher und lesbar“. Es gilt: Volle Deckung schützt ganz.
- B. Frage: „Darf man über niedrige Hindernisse wie einen kniehohen Busch hinweg zuschlagen? Heute sperrt jeder Busch.“ Es gilt: ja. Die Grenze aus dem Rat („was niedriger als die Hüfte ist, sperrt den Nahkampf nicht“) hat der Chef nicht eigens genannt.
- C. Frage: „Wirkt Deckung auch gegen Zauber?“ Rat: „nur gegen Geschosszauber wie Feuerpfeile, nicht gegen Flächen- oder Geistzauber“. Es gilt der Rat.
- D. Frage: „Schützt Deckung gegen Flieger wie Fledermäuse?“ Es gilt: nein, sie schützt nicht.

**Entschieden, Chef 15.12.:**

- 07:25, Antwort „Nummer 1 ja“ auf Frage 47 von Sokrates („Kommen Flieger wie die Fledermaus über alles bis Hüfthöhe hinweg, während hohe Felsen und Wände sie aufhalten?“; Anlass Chef 06:50: „Weil wie soll die Fledermaus mich denn angreifen, wenn ich hinter einem Stein stehe?“). Es gilt: Flieger kommen über alles bis Hüfthöhe hinweg, hohe Hindernisse halten sie auf.
- 07:23: „dann interessiert mich tendenziell die Trefferchance mehr“; 07:24: „Ja, das mit dem Deckungszeichen macht Sinn.“ Es gilt: Vor dem Angriff zeigt das Ziel die Trefferchance mit Deckung eingerechnet; senkt Deckung sie, steht ein Deckungszeichen daneben. Nach dem Wurf steht nur der Ausgang, ohne Zahl (07:22: „Deckung 0% bedeutet ja, dass es keine Deckung gibt“).

- 09:28: „Ja, ich wähle Nummer 3, die Mauer.“ Das Deckungszeichen ist ein Mauerstück.
- 42 D („schützt nicht“ gegen Flieger) gilt damit für Hindernisse unter Hüfthöhe; höhere geben auch gegen Flieger Deckung und sperren ihnen den Weg (Sokrates 15.12., 09:28, aus Frage 47). „Über alles hinweg“ schließt das Hinüberfliegen ein.

- 15:11, Antwort auf Frage 71 von Sokrates („Soll man in der hinteren Reihe hinter einem Vordermann extra geschützt sein?“ A: „Nein. Es zählt nur, wer oder was wirklich auf der Schusslinie steht, und das rechnet die Ebene schon.“): „71a. Ja, nicht extra geschützt, man ist halt geschützt, wenn man Deckung hat, aber das war's auch.“ Es gilt: keine Reihen-Deckung; es zählt nur, was auf der Linie steht. (Die alte Reihen-Deckung `mars.gd` `_row_mode` ruft der Kerbenkampf schon nicht mehr auf.)
- Kleinste sichtbare Fläche (`werte.json` `groesse.flaeche_min` 0,05 m²): bleibt als reine Rechengrenze ohne Spielbedeutung (Sokrates 15.12., 15:05, kein Chefwort).
- Schussweiten 18, 10, 6 und 4 m: siehe `2188-regelseite.md` Abschnitt 3.
- 15:12, Antwort auf Frage 72 („Kommt das Verstecken hinter Hindernissen jetzt in (7) oder als eigener Schritt danach?“): „Nur dann 72a.“ Verstecken wird ein eigener Schritt (Plan 2.3 (7a)); die Regel dazu ist offen (`offen.md` A 11).

Stand des Baus: Plan 2.3 (7). „Voll“ ist Deckung im Bau, wenn das Hindernis mindestens so hoch ist wie das Ziel (keine neue Zahl); „Hüfte“ ist die halbe Höhe des Angreifers (Sokrates 15.12., 07:10, ohne eigenes Chefwort).

## 12. Kampfmeldungen nach F10 (Plan 4.4.3)

**F10-Kampfmeldungen (Chef 16:43 „Ja zu 1.“, 16:57 „2 Ja, 3 Ja, 4 Ja“):** Fehlangriff nennt Ausweichen, Schild oder Waffe (STORY-SPIEL.md `[279.fehl.*]`, `[279.wolf.fehl.*]`; mars.fehl_art/fehl_text), „Der Sprung geht ins Leere“ bleibt nach Reihenwechsel, Monster weichen aus. *Geändert für bewaffnete Gegner durch Chef 15.12., 13:48 (Abschnitt 21).*

## 13. Treffer und Fehlangriff sichtbar (Plan 4.4.3, Chef 11.12., 08:26 bis 08:30)

Chef 08:26 „1 ja. Aber da muss ein sichtbarer Treffer sein bzw. ein sichtbarer Fehlangriff (da in diesem Fall mit Schild abgewehrt)“, 08:28 „Das ist aus Arena, Ebenenberechnung, Rechnung nicht aus Bildern“, 08:30 Würfel und Geometrie müssen eins sein

## 14. Biss: Körpermitte im Umriss (Plan 4.4.3, Chef 12.12., 22:50)

(d) **Chef 12.12., 22:50 „Ja zu 1“** (Frage Sokrates: „im Biss darf die Körpermitte in den Umriss, der Körper selbst bleibt draußen“; Bilder `/mnt/project-files/theodor/438a-regelfrage-fledermaus-seite.jpg`): Schalter `arena.vorstoss.biss.im_umriss` an; ändert die Regel vom 25.11. nur für den Biss.

## 15. Biss am tiefsten Punkt der Bewegung (Plan 4.4.3, 438a Teil 2, Film 27)

Entscheid Sokrates (nicht Chef), wörtlich: Sokrates 13.12., 00:48 „Die Ebene misst den Biss am tiefsten Punkt der Bewegung“

## 16. Tiefe Abwehr gegen kleine Beißer (Plan 4.4.3, 438a Teil 2)

Entscheid Sokrates (nicht Chef), wörtlich: Sokrates 13.12., 02:28 „tiefe Abwehr gegen kleine Beißer. Schild vor dem Leib, Schwerthand zur Seite“

## 17. Gegner in Ruhe und Sturz nach hinten (Plan 4.4.3, Filme 37 und 38)

Entscheid Sokrates (nicht Chef), wörtlich: Sokrates 13:07: Gegner schauen im Kampf in Ruhe zu ihrem Ziel, „geduckt und lauernd, ohne Kopf zur Kamera und ohne Schnüffeln“; 12:27 und 14:13: Sturz nach hinten, „von vorn heißt nach hinten“ (13.12.).

## 18. Biss: Ruck erst nach dem Treffer mit Blut (Plan 4.4.3, Chef 13.12., 19:45)

Chef 13.12., 19:45: „Ich denke, dass die Bewegung, dass es dann besser animiert aussieht, aber halt dann erst nach dem Treffer mit Blut. Dann geht's ja wieder“

## 19. Liegen nach dem Sturz: Lösung für die freie Kamera (Plan 4.4.3, Chef 13.12., 16:17)

Chef 16:17: „Das Spiel an sich bleibt aber nicht, weil wir irgendwann doch die freie Kamera wollen.“

**Festgehaltene Lösung für später (Chef 16:17, zur freien Kamera, Zeile „Raum, Flucht, Kamera“ (h) und Kamera 1402):** „Hand zur Seite ausgeklappt, Schwert ausgeklappt und dann so aufstehen und dann halt wieder normal weitermachen. Wenn es dann später mal so ist. Aber dann haben wir schon eine Lösung nachgehalten, die ginge.“ Also: den Schwertarm im Liegen in eine feste Haltung führen (Arm zur Seite, Klinge am Boden vom Körper weg), statt ihn je Bild zu rechnen; jetzt nicht gebaut (Sokrates 16:18).

## 20. Kein Blut gegen die Rechnung (Plan 4.4.3, Film 32)

Sokrates 13.12., 09:56 (nicht Chef), wörtlich: „kein Blut gegen die Rechnung“.

## 21. Bewaffnete Gegner parieren (Plan 2.3 (10), Chef 15.12., 13:48)

Frage 65 von Sokrates (15.12., 13:52 im Chat, Zeitstempel des Posts): „Sollen bewaffnete Gegner wie Goblins, Kobolde oder Grak künftig parieren, statt immer auszuweichen? Tiere wie Wölfe würden weiter ausweichen.“ Chef 15.12., 13:48 (Nachricht 12:48:58 UTC): „65, ja gerne, ist ja eine Variante. Entweder ausweichen, zur Seite oder nach hinten oder eben mit der Waffe parieren, klar.“

Regel: Ein Fehlangriff gegen einen Gegner mit Waffe zeigt eine von mehreren Varianten: Ausweichen zur Seite, Ausweichen nach hinten oder Parade mit der Waffe. Tiere und Gegner ohne Waffe weichen weiter nur aus (Abschnitt 12). Kampfbericht wie beim Helden (`[279.fehl.aus]`, `[279.fehl.waffe]`). Offen: wie sich ein Fehlangriff auf die Varianten aufteilt (kein Chefwort, keine Zahl).

**Bogen ist keine Parierwaffe** (Frage 66 von Sokrates: „Pariert ein Bogenschütze mit seinem Bogen? Mein Rat: Nein, er weicht aus.“; Chef 15.12., 13:49: „66 richtig, also nein, es ist keine Parierwaffe.“): Wer nur einen Bogen führt, Held, Gefährte oder Gegner, weicht bei einem Fehlangriff aus. Das Spiel hält das schon ein: `brs_kampf.gd` `held_abwehr` nimmt nur Waffen der Art „nah“ zur Parade, der Bogenheld bekommt nie „Waffe“ (geprüft 15.12. im Probekampf ROGUE/Kurzbogen: Abwehr „Ausweichen“); nur ein Messwerkzeug erzwang „Waffe“. Das Bild pariert mit Bogen nie (`figur.gd` `parade_liste`).

## 22. Rüstung fängt ab (Plan 2.3 (10), Chef 15.12., 13:51)

Frage 67 von Sokrates (15.12., 13:55, Rechnung `/mnt/project-files/konstantin/ruestung-streifer-vorschlag.md`): „A: Ist der Rüstungsabzug mindestens so groß wie der ganze Schaden, gibt es 0 Schaden, nur Funken und kein Blut. Dafür wird für diesen einen Fall die Hälfte-Grenze aufgehoben. … Mein Rat ist A, mit einer Ausnahme: Ein kritischer Treffer geht immer durch.“ Chef 15.12., 13:51: „67. Ich folge deinem Rat. Also A und der kritische Treffer schlägt zu.“ Klarstellung Chef 15.12., 13:52: „Ich habe die Regel festgelegt, Rüstung fängt ab, wenn der Rüstungswert höher ist als der Schadenswert. Nicht grundsätzlich, Rüstung fängt ab. Das stimmt ja nicht.“

Regel: Ist der Abzug von Rüstung und Schild (`brs_kampf.gd` `held_abzug`, beim Gegner `ruestung`) höher als der Schaden vor Abzug (Wortlaut 13:52; Frage 67 sagte „mindestens so groß“; gleich kommt praktisch nicht vor, weil der Schaden mit der Streuung keine ganze Zahl ist), gibt es 0 Schaden: Ausgang „Rüstung fängt ab“, Funken, kein Blut, eigene Zeile. Für diesen Fall gilt der Deckel `abzug_deckel` (Chef 15.11., 12:44) nicht. Ausnahme: ein kritischer Treffer fängt die Rüstung nie ganz ab, für ihn gilt der Deckel wie bisher. Sonst bleibt alles: schluckt die Rüstung die volle Hälfte, ist es ein Streifer (Abschnitt 10, Zeile `[279.streif]`).


## 23. Helden parieren anteilig (Plan 2.3 (10), Chef 15.12., 19:16)

Frage 90 von Sokrates (15.12., 19:16): „A: Es bleibt so. Parieren kann nur, wer seine Waffe stark ausgebaut hat … B: Ein Fehlschlag des Gegners wird im Verhältnis der beiden Werte aufgeteilt. Wer etwa doppelt so gut ausweicht wie pariert, weicht in zwei von drei Fällen aus und pariert im dritten.“ Chef 15.12., 19:16: „90b.“

Regel: Führt der Held eine Nahkampfwaffe und ist der Schild nicht seine beste Abwehr, wird ein Fehlschlag gegen ihn aufgeteilt: Parade mit dem Anteil Paradewert / (Paradewert + Ausweichwert), sonst Ausweichen (Paradewert = Waffenfertigkeit × `parieren_anteil_waffenfertigkeit`, Ausweichwert wie in `held_abwehr`). Kein neuer Wurf: der knappe Teil des Fehlbereichs (Wurf dicht über der Chance) wird pariert, der Rest ausgewichen (`mars.gd` `fehl_art`). Die Trefferchance bleibt unverändert. Bogen pariert nie (21). Mit Schild gilt weiter: Schild, außer der Wurf hätte auch ohne Abwehr verfehlt.

Stab (Frage 93 von Sokrates, 15.12., 19:48: „C: Nur der Stab bekommt einen eigenen Paradewert von 5, weil er von seiner Form her pariert. Treffen, Schaden und die Trefferchance des Gegners bleiben gleich.“; Chef 15.12., 19:53: „93C“): Für die Aufteilung gilt beim Stab mindestens `kampf.paradewert_ding` (quarterstaff, staff: 5), auch ohne Fertigkeit „Stumpfe Waffen“ (`brs_kampf.gd` `parade_bild_wert`). In `held_abwehr` (Trefferchance) zählt er nicht.

## 24. „Ins Leere“ bei behindertem Angreifer (Chef 16.12., 08:37)

Frage 114 von Sokrates (16.12., 07:06): „Darf „geht ins Leere“ bleiben, wenn der Angreifer behindert ist, etwa Krogg mit Rauch in den Augen oder ein taumelnder Gegner? A: Ja, weil der Angreifer selbst behindert ist. B: Nein, nur Ausweichen oder Abwehr.“ Chef 16.12., 08:37: „114 A“.

Regel: F10 (kein Fehlangriff ins Leere, Chef 13.12., 12:20) gilt, wenn das Ziel reagiert. Ist der Angreifer selbst behindert (Rauch in den Augen, taumelt), darf sein Schlag ins Leere gehen (`STORY-BRS-KAMPF.md` 35, 207; `tip.gegenschlag`).

## 25. Kein Wurf, wenn kein Hieb den Körper erreicht; Dolch von oben (Plan 2.3 (9), Chef 16.12., 16:37)

Frage 169 von Sokrates (16.12.), Teil B: Die Ebene würfelt keinen Treffer, wenn von diesem Platz kein Hieb den Körper erreicht; der Held muss sich anders aufstellen, die Umriss-Sperre bleibt. Frage 170: ein Dolchstoß von oben für flache Ziele. Chef 16.12., 16:37: „169b und 170.“ Dazu Chef 16:33 (Film Dolch gegen Hundertfüßer): „der Dolchstoß ja anscheinend rechts neben den 100-Füßer“ und 16:36: „Und das Blut spritzt, nicht zu vergessen.“ Chef 16:57: „Es gibt keinen Hinweis für die Platzwahl. Aber du kannst von hier aus nicht angreifen, dürfte doch eigentlich dann auch klar sein, wenn ich nicht angreifen kann. … Also auf jeden Fall keine aktive nach dem Motto, stell dich doch dahin. Das wird es nicht geben.“

Regel 169 B: Held und Gefährten greifen nur an, wenn von ihrem Platz mindestens eine gemessene Bewegung ihrer Waffe den gemessenen Körper des Ziels erreicht (gerade, seitlich versetzt oder im Schlag zurück, wie der Vorstoß). Sonst gilt das Ziel als nicht erreichbar: kein Würfel, die Vorschau bietet keinen Angriff, kein Hinweis, wo er stehen müsste (`ebene.gd` `_reicht_hier`, gerufen von `_nah_in`, `_trifft_zu`, `heranruecken`). Beispiel: Grimmzahn von vorn mit dem Dolch (Schnauze unten 1,85 m, Dolchspitze höchstens 1,76 m). Heranrücken geht weiter an den Platz, nie vom Ziel weg (Chef 06.12., „A“).

Regel 170: Der Dolch hat den Stoß „Dolch_oben“ (UAL2 Sword_Heavy_D, CC0) nur gegen flache Ziele (`arena.vorstoss.hieb.nur_niedrig`, Ziel höchstens `niedrig_m` hoch); dort geht er vor. Die Klinge landet auf der Linie zur Körpermitte (die Ebene versetzt den Vorstoß um den Seitenversatz der Spitze), Aufschlagzeit gemessen in `form_je_art` (`tief.t`), Blut beim Aufschlag wie bei jedem Treffer.

Offen (gemeldet 16.12.): Steht der Held zu nah an einem flachen Ziel (Stab gegen Hundertfüßer von vorn, 1,27 m statt Platz 1,62 m), erreicht ihn kein Hieb, und Heranrücken darf nicht zurück. Im Autokampf bleibt er dann stehen (Probekampf Kleriker gegen Hundertfüßer: Siegquote 1,00 → 0,79). *Gelöst 17.12. mit Regel 175 C.*

Regel 175 C (Chef 17.12., 08:03 „Den Stock führt man nach vorne und schlägt damit mit der langen Seite auf den Boden“, 08:15 „Also 175, beides genau als Abwechslung. Und da ist aber ganz entscheidend, dass genau berechnet wird, dass er trifft“, 08:15 „Ziel muss ja nicht vorne getroffen werden … mittig oder hinten … Hauptsache, ich treffe“; Film 👍 08:57): Der Held mit Stab schlägt nur „Stab_vor“ (Protofactor 2 Handed Melee AttackAForward) und „Stab_sprung“ (JumpAttack), im Wechsel; reicht nur einer, nimmt er den. Er greift den Stab mit beiden Händen am Ende (`godot/regeln/stab.json`). Die Ebene misst beide Schläge mit der echten Stablänge (Form `held:WIZARD:quarterstaff`); getroffen wird, wo die lange Seite den Körper erreicht, vorn, mittig oder hinten. Dazu Rest 2: Der Gegenschlag kommt nur, wenn ein Hieb des Helden den Körper erreicht (`kerbe.gd`). Offen: Beim Sprung steckt das Stabende 0,22 m im Boden.

## 26. Gegner planen den Weg um ihr Rudel; wer festsitzt, tritt zurück (Plan 2.3, Chef 17.12., 18:30)

Fund Chef 17.12., 17:50 (Testbuild 331, Wald/Felsen): „Wolf 3 hat es jetzt 2 Runden lang nicht geschafft, mich anzugreifen. Er tippelte auf der Stelle und dann war ein anderer dran.“ Ursache (Thread Osnabrück, `/mnt/project-files/osnabrueck/bericht.md`): Der Wolf lief geradeaus, wich an Wolf 1 seitlich aus und steckte mit der Schnauze zwischen Wolf 1 und 2; nach vorn war alles versperrt, zurück verbot die Regel „Heranrücken nie weg vom Ziel“ (Chef 06.12., „A“). Frage 193 von Sokrates (A: gleich einen Weg um das Rudel planen; B: wer festsitzt, darf einen Schritt zurück und neu ansetzen; C: Platztausch). Chef 17.12., 18:30: „193. A und B. Logo, was sonst?“

Regel 193 A: Steht einem Gegner beim Heranrücken am Kampfort auf der Geraden zu seinem Platz eine Figur oder ein Hindernis für seine ganze Form im Weg, plant er den Weg gleich um Figuren und Hindernisse, für den Umkreis seiner ganzen Form, zum nächsten Platz am Ziel, den er so erreicht (alle freien Plätze rundum, von denen er trifft; `ebene.gd` `_plaetze`). Gibt es keinen, plant er für seine Breite zu seinem Platz; nur wenn auch das nicht geht, geht er wie bisher geradeaus mit Ausweichen (`ebene.gd` `heranruecken`).

Regel 193 B: Findet ein Gegner beim Heranrücken keinen freien Schritt zum Ziel und keinen Umweg, tritt er zurück (Blick bleibt beim Ziel; höchstens `arena.klemme_zurueck_schritte` = 1 je Heranrücken, `tools/sim444/werte.json`) und setzt dann neu an. Das ist die einzige Ausnahme von „Heranrücken nie weg vom Ziel“ (Chef 06.12., „A“); sie gilt nur, wenn er sonst feststeckt (`ebene.gd` `_klemme_zurueck`). Held und Gefährten bleiben unverändert.

## 27. Auch Gegner würfeln nur, wenn ihr Schlag den Körper erreicht (Plan 2.3 (10), Chef 17.12., 22:09)

Frage 198 von Sokrates (17.12., 21:06, nach der Fehleranalyse `/mnt/project-files/offenbach/fehleranalyse-10.md` Ursache A: Skelett, Kobold und Krogg würfelten aus 1,5 bis 2,6 m, ihre Waffe blieb 0,1 bis 0,3 m vor dem Helden): „Ja dazu, dass 169 B auch für Gegner gilt? Ein Gegner, dessen Schlag nicht reicht, tritt dann erst heran, bevor er würfelt.“ Chef 17.12., 22:09: „198, ja.“

Regel 198: Regel 169 B gilt auch für Gegner mit gemessenen Waffenschlägen. Ein Gegner würfelt nur, wenn von seinem Platz mindestens eine gemessene Bewegung seiner Waffe den gemessenen Körper des Ziels erreicht; sonst tritt er weiter an seinen Platz heran (`ebene.gd` `_reicht_hier`, `heranruecken`). Gegner treten dabei nicht im Schlag heran wie Held und Gefährten (Regel 148), es zählt ihr gerader Vorstoß. Wer nur beißt (alle gemessenen Angriffe sind Biss), bleibt wie bisher. Fernangriffe (Schamane, Späher) sind nicht betroffen.

Nachtrag (Messung 17.12., 23:35, `/mnt/project-files/offenbach/fehleranalyse-10-ebene-bild.md`; Entscheide Sokrates 17.12., 23:38 und 23:41):
- Wer nicht vorstößt (Sture: Untote, Krogg, `setzt_ab` false), wird gerechnet, wie er schlägt: vom Platz aus, ohne Vorstoß, seitlichen Versatz und Rückschritt im Schlag.
- 198 A (Entscheid Sokrates 23:41, wie 193 B): Steht ein Sturer so nah, dass sein Schlag hinter dem Körper durchgeht, tritt er einen Schritt zurück an seinen Platz und schlägt dann (`_stur_zurueck`). „Untote setzen sich nicht ab“ (DESIGN-GEGNER) betrifft das Absetzen, nicht diesen Schritt.
- Darstellung (Entscheid Sokrates 23:38): Zweibeinige Gegner schlagen Hieb und Prankenhieb im Bild um den gemessenen Winkel gedreht (`<art>-info.json` hieb/pranke [2]); so liegt die Spitze dort, wo die Ebene sie rechnet (`figur.gd` `_hieb_dreh`).
Abnahme des Chefs dazu steht aus (Film).

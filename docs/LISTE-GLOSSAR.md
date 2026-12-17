# Glossar: unsere Begriffe

Vorgang 648 (Chef 08.11., 13:01–13:08: „für Menschen nutzbar. Selbsterklärend“; Kontext entscheidend, „Unterbegriff … zu dem Oberbegriff“). Je Sachgebiet ein Begriffsbaum: **gehört zu** (Oberbegriff) und **darunter** (Unterbegriffe); Spalte **nicht** nennt Wörter, die wir dafür nie benutzen. Am Ende Abkürzungen und ein Verzeichnis A–Z. Wird nicht laufend gepflegt: neue Begriffe trägt ein, wer sie einführt. **Fundstellen** zeigt das Werkzeug: `python3 tools/glossar.py <Begriff>` (Dateien, die ihn nennen); `python3 tools/glossar.py --pruefen` zählt, wo ein Wort aus „nicht“ noch steht.

Namen im Spiel (Völker, Zauber, Monster, Regelwerte) stehen nicht hier, sondern in `DESIGN-BRS.md` Abschnitt 12 „Namen“ (Entscheidung 24). Neue Spielbegriffe legen Chef und Sokrates gemeinsam fest (`LEITFADEN.md` 2). Fortgeschrieben 09.12. (Nordpol, Chef 09.12., 19:29: „das Glossar sollte man natürlich auch mal wieder fortschreiben“); „ungeprüft“ heißt: Name aus dem Code, noch nicht vom Chef bestätigt.

## 1 Firma und Rollen

Seit 06.12. gibt es nur Chef, Sokrates und Threads (`LEITFADEN.md`); die übrigen Rollen sind die alte Firma, abgelegt in `alt/`.

| Begriff | Bedeutung | gehört zu → darunter | nicht | steht in |
|---|---|---|---|---|
| **Sokrates** | Berater des Chefs im Projekt; startet Threads, entscheidet Kleinkram nach dem Leitfaden (Chef 09.12., 19:17) | Chef → Thread | – | `LEITFADEN.md` 2 |
| **Thread** | eine Arbeit im Projekt mit eigenem Auftrag und Zweig, benannt nach der Buchstabiertafel (Anton, Berta …) | Sokrates | – | `LEITFADEN.md`, Projektanweisung |
| **BornWire TCS** | unsere Firma; baut „Chroniken von Bornim“ | – → Chef, Rollen | – | `CLAUDE.md` „Wer wir sind“, `FIRMA.md` |
| **Chef** | der Nutzer; entscheidet Grundsätzliches, testet Code vor `main` je Punkt in seiner Art, Kleinkram nicht (1173) | BornWire TCS | – | `CLAUDE.md` „Rollen“ |
| **Rolle** | (alte Firma bis 06.12.) feste Aufgabe einer Sitzung: Sokrates, Homer, Perikles, Diogenes, Ford, Team Tom, Team Jerry | BornWire TCS → Sitzung | – | `CLAUDE.md` „Rollen“ |
| **Team Tom**, **Team Jerry**, **Spike** | die drei Entwicklerrollen (Spike: Technik, 1328); Tuffy arbeitet als Zusatzentwickler bei Jerry | Rolle | – | `ROLLE-ENTWICKLUNG.md` |
| **Sitzung** | eine laufende Claude-Code-Sitzung mit einer Rolle; jede Rolle gibt es genau einmal | Rolle → Übergabe, Nachfolger | Klon | `CLAUDE.md` „Wer wir sind“, `LISTE-RELEASE-NEUSTART.md` |
| **Zentrale** | Toms Account (Max), auf dem alle laufen | BornWire TCS | – | `CLAUDE.md` „Rollen“, `FIRMA.md` |
| **Niederlassung** | zweiter Account (Pro); ruht, nur noch als Gedanke | BornWire TCS | Ford 2 | `FIRMA.md` |
| **Helfer** | Unteragent einer Sitzung, prüft oder sieht an; urteilt nicht über Aussehen | Sitzung | – | `ROLLE-ENTWICKLUNG.md` |
| **Testspieler** | ein Mensch außerhalb der Firma, der das Spiel vor der Veröffentlichung spielt (1737, Chef 20.11., 08:09: „Testspieler passt.“) | Chef | Tester | `STORY-PLAN-K1.md` |

## 2 Arbeit und Vorgänge

Alte Firma bis 06.12.: nur zum Lesen alter Stellen; Vorgangsnummern werden weiter zitiert.

| Begriff | Bedeutung | gehört zu → darunter | nicht | steht in |
|---|---|---|---|---|
| **Vorgang** | eine Sache mit fester Nummer („Vorgang 72s.1“, in Meldungen „72s.1:“); sein Inhalt heißt Thema (Sitzungsname „<Vorgang>: <Thema>“, 436) | Vorgangsliste → Unternummer (7.1), Rückfrage (7a) | „Thema“ oder „Nummer“ für den Vorgang selbst, Blatt | `CLAUDE.md` „Nummern“ |
| **Vorgangsliste** | `LISTE-VORGAENGE.md`, je Vorgang eine Zeile mit Feldern; schreiben nur mit `vorgang.py` | – → Vorgang | – | `LISTE-VORGAENGE.md` |
| **Klasse** | **M** Muss, **K** Kür, **M?** (Perikles entscheidet) | Vorgang | Priorität | `LISTE-VORGAENGE.md` (Kopf), `CLAUDE.md` „Wo was steht“ |
| **Stand** | ein Wort aus der festen Liste (startbar, in Arbeit, gebaut, zu testen, wartet, ruht, erledigt …) | Vorgang | – | `tools/startbar.py` |
| **Bereich** | Hauptthema und Teilbereich aus der festen Liste, z. B. „E Kampf“ | Vorgang | – | `tools/bereiche.py`, `FIRMA.md` |
| **Vorrat** | `ARBEIT-<Rolle>.md`: Übergabe, „Zu <Nr>“-Einzelheiten; keine Tabelle | Rolle → Übergabe, Zu-Absatz | Backlog | `CLAUDE.md` „Wo was steht“ |
| **Übergabe** | Zeile oben im Vorrat: Getanes und „Nachfolger: <Titel>“ | Vorrat | Stand | `LISTE-RELEASE-NEUSTART.md`, `CLAUDE.md` „Vorräte klein halten“ |
| **Besetzung** | wer gerade woran arbeitet; schreibt `lauf.py` | Ford | – | `ARBEIT-BESETZUNG.md` |
| **Chefsache** | `docs/chefsache/`: was der Chef entscheiden oder ansehen soll | – → entscheiden, ansehen, billigen, tun | – | `docs/chefsache/README.md` |
| **Vorgang beim Chef** | Vorgang, der auf Antwort, Test oder Tat des Chefs wartet (Feld „wartet auf Chef“, meist mit Datei in der Chefsache) | Vorgang, Chefsache | – | `CLAUDE.md` „Begriffe“ (480) |
| **Rückfrage** | Frage an den Chef; gilt nur mit Datei in `chefsache/entscheiden/` | Chefsache | – | `CLAUDE.md` 8 |
| **Vorentscheid** | Entscheidung von Perikles, Homer oder Sokrates in ihrem Rahmen, Chef billigt nachträglich | Chefsache (billigen) | – | `docs/chefsache/README.md` |
| **Vorgangsarchiv** | was entschieden ist, kurz mit Wortlaut des Chefs | – | – | `VORGANGSARCHIV.md` |
| **Wochenziel** | Ziel der Woche mit Meilenstein, oben im Projektplan | Projektplan | – | `PROJEKTPLAN.md` |
| **Übernahme** | ein Team nimmt ein Muss des anderen, wenn es kein startbares Muss hat, vor eigener Kür (783 W3) | Vorgang | – | `ROLLE-ENTWICKLUNG.md` |
| **Idee** | Einfall, auch des Chefs; heißt prüfen, nicht bauen | – | Auftrag | `LISTE-IDEEN.md` |

## 3 Bauen, Prüfen, Testen

| Begriff | Bedeutung | gehört zu → darunter | nicht | steht in |
|---|---|---|---|---|
| **Build** | APK zum Testen auf dem Handy des Chefs, mit Nummer | – → Sammelbuild, Prüfliste | – | `LISTE-CHECK-BUILD-TEST.md` |
| **Sammelbuild** | gemeinsamer Build beider Teams auf `claude/build-<n>` | Build | – | `LISTE-CHECK-BUILD-TEST.md` |
| **Prüfliste** | Weg durchs Spiel, den der Chef im Test abgeht; Ergebnis als `tN` im Archiv | Build → Testpunkt (tN.k) | – | `LISTE-CHECK-BUILD-TEST.md` |
| **Rückläufer** | Punkt, der im Test des Chefs durchfiel und zurück ans Team geht | Prüfliste | – | `LISTE-BAUEN-TESTEN.md` |
| **Probe** | ein Lauf, der etwas Sichtbares erzeugt; je Aussehen-Thema eine, danach an den Chef | – → Probelauf, Probebild | Messlauf als Ausrede | `ROLLE-ENTWICKLUNG.md` (621 A, 646) |
| **Probelauf** | Bildlauf am Rechner (`PROBE=<Nr>`), Push, der einen Ablauf auslöst, oder Start von Hand; zählt `probelauf.py` | Probe | – | `tools/probelauf.py` |
| **Probebild** | Einzelbild am Rechner vor einem Film, sieht nur der Ersteller selbst an (kein Lauf, keine Freigabe) | Probe | – | `LISTE-BAUEN-TESTEN.md` Prüftreppe 4 (783 W1) |
| **Abgleich** | alte Fassung gegen neue: am Anfang „Alt zuerst“ (Zeile „Alt:“), am Ende vor der Testbitte | – | – | `ROLLE-ENTWICKLUNG.md`, `LISTE-UMZUG-348.md` |
| **alte Fassung** | Kotlin-Spiel in `app/` und `core/`; Untergrenze, nicht Vorlage | – | – | `LISTE-ABGLEICH-ALT.md`, `LISTE-UMZUG-348.md` |
| **Spielfassung** | die Godot-Fassung unter `godot/` | – | – | `godot/LIESMICH.md`, `alt/LISTE-UMZUG-348.md` (399) |
| **Kerntests** | Regeltests mit Exit-Code vor jedem Code-Commit | – | – | `CLAUDE.md` „Feste Regeln“ |
| **Weckruf** | Erinnerung an sich selbst nach einem Push, der baut | – | – | `LISTE-CHECK-BUILD-TEST.md`, `CLAUDE.md` „Feste Regeln“ |
| **Bestand** | alles Gekaufte und Geladene; vor jedem Eigenbau lesen | – | – | `LISTE-BESTAND.md` |
| **Signatur** | unser Bildstil: Toon-Licht, Tusche, Schablone, schwarz-gold | Stil | – | `DESIGN-STIL.md` |

## 4 Betrieb

Alte Firma bis 06.12., abgeschaltet (Chef 06.12., 15:09); Dateien in `alt/`.

| Begriff | Bedeutung | gehört zu → darunter | nicht | steht in |
|---|---|---|---|---|
| **Ford-Lauf** | stündlicher Lauf von Ford: `startbar.py`, `lauf.py`, Starts | Ford | – | `LISTE-BETRIEB.md` |
| **Startsperre** | Marke im Protokoll, die einen zweiten Start derselben Rolle 20 Minuten verhindert | Ford-Lauf | – | `tools/lauf.py` |
| **Neustart** | Sitzung übergibt, Ford startet den Nachfolger | Übergabe | – | `LISTE-RELEASE-NEUSTART.md` |
| **Ford-Wache** | Wächtersitzung, falls morgens keine Meldung von Ford kommt | Ford | – | `LISTE-BETRIEB.md` |
| **Guthaben** | Wochenkontingent des Accounts; Stufen 80/95/100 % | – | – | `ARBEIT-BETRIEB.md` |
| **Meldung** | Nachricht über Telegram (`meldung.sh`), das Protokoll | – | – | `CLAUDE.md` 9 |

## 5 Spielwelt und Kampf

| Begriff | Bedeutung | gehört zu → darunter | nicht | steht in |
|---|---|---|---|---|
| **Landkarte** | Überblick über alle Gebiete | – → Gebietskarte | – | `CLAUDE.md` „Begriffe“ |
| **Gebietskarte** | Karte unter freiem Himmel (Dorf, Wald) | Landkarte → Grundriss | – | `CLAUDE.md` „Begriffe“ |
| **Grundriss** | Karte hinter einem Eingang (Haus, Höhle) | Gebietskarte → Ebene | – | `CLAUDE.md` „Begriffe“ |
| **Ebene** | übereinanderliegende Teile eines Grundrisses | Grundriss | Stockwerk; nie für Kartenstufen | `CLAUDE.md` „Begriffe“ |
| **MARS** | unser Kampfsystem; nach dem römischen Kriegsgott, zugleich **M**eisterschaft, **A**bsicht, **R**eaktion, **S**tellung (EN Mastery, Aim, Reaction, Stance) | – → Kampfort | – | `alt/LISTE-MARS.md`, Vorgangsarchiv 761 |
| **Kampfort** | wo gekämpft wird; was der Spieler sieht (Wald, Höhle) | MARS | Bühne | `alt/LISTE-MARS.md`, `CLAUDE.md` „Begriffe“ |
| **Kerbe** | was der Spieler im Zug tut, drei je Zug, „drei leere Plätze zu deinen Füßen wie an einem Kerbholz“; Schlag, Schuss, Zauber, Trank schlagen je eine, Übriges wartet auf den Gegner; im Spiel an (Chef 09.12., 12:14) | MARS → Großer Schlag | Glut, Aktionspunkt | `DESIGN-GLUT.md` (1260 D), `texte.json` |
| **Arena** | unsichtbare flache Ebene unter dem Kampfort: jede Figur mit Punkt, Umriss, Reichweite, frei in X und Y ohne Felder (Millimeterpapier); dort entscheiden die Regeln; 14 × 10 m, auf `main` (Chef 08.12.) | MARS → Stellung, Beinarbeit, Ebene (Kampf) | Blatt, Schachbrett, Brett (= Aushangbrett) | `DESIGN-GEGNER.md` 1 (Chef 17.11., 23:44) |
| **Ebene (Kampf)** | bestätigt, Chef 14.12., 07:35: „Ebene passt.“ Die Rechnung der Arena, die allein entscheidet; je Figur Punkt, Blick, Form, Angriffe, dazu Rand und Hindernisse; das Bild (3D) liest nur ab. Nicht dasselbe wie „Ebene“ eines Grundrisses | Arena | – | `godot/regeln/ebene.gd` (2188.2), `PROJEKTPLAN.md` 2.3 |
| **Vorstoß** | der kurze Weg einer Figur im Angriff über ihren Punkt in der Ebene hinaus an das Ziel heran; Tiere mit Schritten hin und zurück; Untote und Krogg ohne Vorstoß (Chef 05.12., 19:46) | Beinarbeit | – | `godot/kampf/figur.gd` (2188.4), `PROJEKTPLAN.md` 2.3 |
| **Großer Schlag** | Gegnerhandlung für 2 Kerben, immer angesagt und mit Ring; nie unangesagt | Kerbe → Ring, Taumeln | – | `DESIGN-GLUT.md`, `DESIGN-GEGNER.md` 8 |
| **Ring** | der Kreis um einen Schlag, Schuss oder Zauber, den der Spieler im rechten Moment trifft; nur „perfekt“ zählt; Ring der Abwehr bei jedem großen Schlag der Gegner (1048 A, D) | Kerbe | – | `DESIGN-GLUT.md`, `DESIGN-KAMPF.md` |
| **Flucht** | den Kampf verlassen; gelingt nicht sicher, kostet alle übrigen Kerben; nicht in der Sackgasse (mit Warnung) und nicht vor dem Boss (Chef 08.12., 10:20) *(„keine Flucht“ ersetzt durch Durchbruch, Chef 13.12., 22:08, `regeln/raum-flucht.md` R3)* | MARS → Sackgasse | – | `DESIGN-GEGNER.md` 8, `profile/Kampf.md` |
| **Sackgasse** | Stellung, aus der keine Flucht geht; das Spiel warnt vor dem Bestätigen (Chef 07.12.) *(„keine Flucht“ ersetzt durch Durchbruch, Chef 13.12., 22:08, `regeln/raum-flucht.md` R3)* | Flucht | – | `PROJEKTPLAN.md` 2.3, `regeln/raum-flucht.md` |
| **Ausgang** | markierter Teil des Randes in der Arena; fliehen heißt, einen Ausgang zu erreichen; ohne vermessenen Rand ist das Rechteck 14 × 10 ganz Ausgang | Flucht | – | `regeln/raum-flucht.md` R4 (Chef 08.12., 10:20) |
| **Zurückweichen** | der Held oder ein Gefährte geht im eigenen Zug frei nach hinten, Blick zum nächsten Feind; danach darf er im selben Zug handeln | Stellung | – | `regeln/raum-flucht.md` R1 (Chef 08.12., 10:20) |
| **Freischlag** | gebaut mit (5a) 14.12. (Regel `regeln/raum-flucht.md` R3 „Durchbruch“): freier Schlag gegen eine Figur, die direkt vorbeiflieht; gilt für beide Seiten | Flucht | – | `PROJEKTPLAN.md` 2.3 (5a) (Chef 13.12., 16:39) |
| **Fehlangriff** | ein Angriff, der nicht trifft, zeigt immer Abwehr (Schild oder Waffe) oder Ausweichen; ein bloßes „daneben“ gibt es nicht | MARS | daneben | `regeln/2188-regelseite.md` 3, `DESIGN-KAMPF.md` F10 (bestätigt Chef 13.12., 12:20) |
| **Treffer am Körper** | sagen die Würfel Treffer, endet der Angriff in der Ebene am Körper des Ziels, sichtbar; das Bild spielt nur ab und rechnet nichts (Chef 11.12., 08:26: „da muss ein sichtbarer Treffer sein bzw. ein sichtbarer Fehlangriff“; 08:28: „Das ist aus Arena, Ebenenberechnung, Rechnung nicht aus Bildern“; 08:30: fundamentaler Grundsatz) | MARS → Fehlangriff | – | `regeln/2188-regelseite.md` 3 |
| **Streifer** | ein eigener Ausgang eines Angriffs (Chef 14.12., 07:23 „Abwehrbegriffe ja“; Bedeutung wie `regeln/2188-regelseite.md` 3) | Ausgang | – | `regeln/2188-regelseite.md` 3, `regeln/offen.md` A 4 |
| **Parade** | die Abwehr mit der Waffe (Chef 14.12., 07:23 „Abwehrbegriffe ja“; Chef 11.12., 10:56 „abwehren kann er mit Schild oder Waffen“) | Ausgang, Abwehr | – | `regeln/2188-regelseite.md` 3, `regeln/offen.md` A 4 |
| **Deckung** | bestätigt, Chef 14.12., 07:36 „Nummer 7 passt.“ (Fassung Sokrates 08:24): Deckung ist ein Hindernis zwischen Angreifer und Ziel. Sie schützt gegen jeden Angriff, und zwar umso stärker, je mehr vom Ziel sie verdeckt. Wer einem Angreifer gegenüber so tief gedeckt ist, dass dieser ihn nicht erreicht, kann von ihm nicht getroffen werden. Fängt die Deckung einen Angriff ab, sieht man das als „Deckung im Weg“. Reihen gibt es noch für Start, Deckung und Wechsel (Chef 09.12., 17:09); „Deckung und Schussbahn“ ist Schritt 5 in 2.3 | Ebene (Kampf) | – | `godot/regeln/ebene.gd`, `PROJEKTPLAN.md` 2.3 |
| **Tempo** | Einstellung im Menü Kampf: Ruhig, Normal, Schnell (Sehr schnell nur im Testmodus); Kampftempo ist Spielgefühl und Chefsache (Chef 09.12., 19:22) | – | Kampftakt | `godot/skripte/menue.gd`, `bedienung.gd` |
| **Pfad** | Spezialisierung des Helden beim Lehrmeister, je Gruppe zwei oder drei (etwa Wächter, Assassine, Magier); bringt neue Fähigkeiten, keine großen Zahlenaufschläge; Wechsel beim Lehrmeister | BRS → Gruppe | – | `DESIGN-BRS.md` 5 |
| **Gruppe** (der Pfade) | ordnet die Pfade, keine eigene Stufe: Schutz (Bewahrer), Kampf (Kämpe), Schatten (Schattengänger), Wildnis (Waldgänger), Magie (Adept), Heilung (Heilkundiger). Bestätigt, Chef 14.12., 07:30: „Die Gruppe wie von dir vorgeschlagen.“ (Namen wie hier; „Schleicher“ und „Zauberkundiger“ vom 09.12. sind damit verworfen) | BRS → Pfad | – | `DESIGN-BRS.md` 5 |
| **Stellung** | was man in der Arena einnehmen kann und was es bringt: nah, mittel, fern, gebunden; Seite, Rücken, einkreisen, versperren, Abstand halten | Arena → Sicht, nah, mittel, fern, gebunden (Chef 01.12., 11:42) | Aufstellung | `DESIGN-GEGNER.md` |
| **Sicht** | Abstände misst immer die Figur, die am Zug ist; für den Helden „mittel“ kann für den Wolf „nah“ sein | Stellung | – | `DESIGN-GEGNER.md` 1 (Chef 01.12., 11:42) |
| **nah** | mein Nahangriff reicht | Stellung | – | `DESIGN-GEGNER.md` 1 (Chef 01.12., 11:42) |
| **mittel** | Weg und Schlag gehen noch in diesem Zug; nur ein Abstand, keine Waffenlänge | Stellung | – | `DESIGN-GEGNER.md` 1 (Chef 01.12., 11:42) |
| **fern** | alles über mittel; Bogen und Zauber wirken bis zu ihrer Schussweite; fliehen heißt, den Rand der Arena erreichen *(ersetzt durch R4: einen Ausgang erreichen, Chef 08.12., 10:20)* | Stellung | weit (als Abstand) | `DESIGN-GEGNER.md` 1 (Chef 01.12., 11:42) |
| **gebunden** | Zustand statt Abstand: Griff, Netz, festgesaugter Egel, Liegen; kein Weg, bis man sich löst | Stellung | – | `DESIGN-GEGNER.md` 1 (Chef 01.12., 11:42) |
| **Schritt** | Einheit des Wegs im Kampf, feste Länge; das Wort „Feld“ fällt im Kampf weg | Arena | – | `DESIGN-GEGNER.md` 1 (Chef 01.12., 11:42) |
| **Waffenlänge** | kurz, normal, lang | MARS | mittel (als Waffenlänge) | `DESIGN-KAMPF.md` 930 Regel 6 (Chef 01.12., 11:42) |
| **Taumeln** | ein Gegner hat seit seiner Ansage ein Fünftel seines Lebens verloren; sein angesagter großer Schlag geht ins Leere (Brechen). Nicht dasselbe: der Taumel nach perfektem Ring (Baustein 2) und das Zurücktaumeln durch Schildstoß oder Wuchtschlag (930 Regel 5), beides Verlauf | MARS | – | `DESIGN-GLUT.md` 19 (1352a A; Sokrates 2166) |
| **Beinarbeit** | wie eine Figur zu ihrer Stellung kommt und das in 3D zeigt: vorwärts, rückwärts, Seitschritt, vorbeigehen | Arena | – | `DESIGN-GEGNER.md` 5 |
| **Denkweise** | warum ein Gegner so handelt: Instinkt, List, Stur, Plan | MARS | – | `DESIGN-GEGNER.md` 2 |
| **Aufstellung** | wer zu Kampfbeginn vorn und hinten steht, wer mit wem tauscht | MARS | Stellung | `alt/LISTE-MARS.md` |
| **Gefährte**, **Söldner** | Menschen an der Seite des Helden; andere, die mitgehen: **Begleiter** | – | – | `CLAUDE.md` „Begriffe“ |
| **Hauptmenü** | erster Schirm mit Auswahl | – | Titelbild | `CLAUDE.md` „Begriffe“ (292) |
| **BRS** | Bornimer Rollenspielsystem, unsere Regeln | – → Glossar des Spielsystems | – | `DESIGN-BRS.md` |
| **Leben** | was der Held und jede Figur aushält, auch an Zahlen („+5 Leben“; EN Life, „+5 Life“) | BRS | Trefferpunkte, TP, Lebenspunkte, LP, HP | `DESIGN-BRS.md` 12, `STORY-REGELN.md` (3), Vorgangsarchiv 1320 |
| **Stufen** | jede Stufenleiter im Spiel (Heldenstufe, Ränge, Ruf, Schlossstufe, Gegenstandsstufe, Güte, Seltenheit, Zustand) mit Stufen und wovon sie abhängt | BRS | Klassenstufe | `DESIGN-BRS.md` „Alle Stufen auf einen Blick“ |
| **Figurenkatalog** | die eine Datei für alle Lebewesen: Held, Gefährten, Leute, Dorftiere und Monster; Datei `figuren.json`, im Code `FigurenKatalog`; ab Umbau 161 die einzige Quelle der Figurenwerte, die Regeln bleiben in `werte.json` (Chef 17.12., 11:41 „Figurenkatalog, Gegenstandskatalog“) | – → Figur | Figurenkabinett | `docs/PROJEKTPLAN.md` 4.4.2 |
| **Gegenstandskatalog** | die eine Datei für alle Dinge: Waffen, Rüstung, Kleidung, Tränke und Beute; Datei `gegenstaende.json`, im Code `Katalog`; ab Umbau 161 die einzige Quelle der Gegenstandswerte, die Regeln bleiben in `werte.json` (Chef 17.12., 11:41) | – → Gegenstand | – | `docs/PROJEKTPLAN.md` 4.4.2 |

## Abkürzungen

| Kürzel | heißt | steht in |
|---|---|---|
| APK | Android-Installationsdatei (ein Build) | `LISTE-BAUEN-TESTEN.md` |
| BRS | Bornimer Rollenspielsystem | `DESIGN-BRS.md` |
| CC0 | freie Lizenz ohne Bedingungen | `LISTE-QUELLEN.md` |
| CI | Bauserver, Abläufe auf GitHub | `.github/workflows/` |
| D<n> | Befund von Diogenes (D85.1 = Lauf 85, Befund 1) | `PRUEFBERICHT.md` |
| E, G, Q, B, M | Hauptthemen Entwicklung, Gestaltung, Qualität, Betrieb, Markt | `tools/bereiche.py` |
| M, K, M? | Muss, Kür, offen (Perikles entscheidet) | `LISTE-VORGAENGE.md` (Kopf) |
| MARS | unser Kampfsystem; nach dem römischen Kriegsgott, zugleich Meisterschaft, Absicht, Reaktion, Stellung | `alt/LISTE-MARS.md`, Vorgangsarchiv 761 |
| QS, QM | Qualitätssicherung (Builds, Prüflisten), Qualitätsmessung (Prüfläufe, Kennzahlen) | `FIRMA.md` |
| SRD | System Reference Document 5.1 (CC BY 4.0), wird ersetzt | `CLAUDE.md` |
| tN, tN.k | Test des Chefs an Build N, Punkt k | `LISTE-BAUEN-TESTEN.md` |
| Z1–Z6 | Ziele der Zielvereinbarung Perikles | `ROLLE-PROJEKT.md` |

## A–Z

Abgleich (3) · alte Fassung (3) · APK (Abk.) · Begleiter (5) · Bereich (2) · Besetzung (2) · Bestand (3) · BornWire TCS (1) · BRS (5) · Build (3) · Chef (1) · Chefsache (2) · Ebene (5) · Figurenkatalog (5) · Ford-Lauf (4) · Ford-Wache (4) · Gebietskarte (5) · Gefährte (5) · Gegenstandskatalog (5) · Grundriss (5) · Guthaben (4) · Hauptmenü (5) · Helfer (1) · Idee (2) · Kampfort (5) · Kerntests (3) · Klasse (2) · Landkarte (5) · Leben (5) · MARS (5) · Meldung (4) · Neustart (4) · Niederlassung (1) · Probe, Probebild, Probelauf (3) · Prüfliste (3) · Rolle (1) · Rückfrage (2) · Rückläufer (3) · Sammelbuild (3) · Signatur (3) · Sitzung (1) · Söldner (5) · Spielfassung (3) · Stand (2) · Startsperre (4) · Team Tom, Team Jerry (1) · Übergabe (2) · Übernahme (2) · Vorentscheid (2) · Vorgang (2) · Vorgang beim Chef (2) · Vorgangsarchiv (2) · Vorgangsliste (2) · Vorrat (2) · Weckruf (3) · Wochenziel (2) · Zentrale (1)

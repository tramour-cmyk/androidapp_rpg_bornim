# Betrieb (Ford)

Fords Vorrat (`ROLLE-BETRIEB.md`). Oben Zähler, Stellung und Kennungen; darunter Eingang; unten Protokoll. Aufgeräumt 23.11., 08:46 (1688): was seit dem Umschalten 22.11., 16:17 nicht mehr gilt, steht in Git (`git log -p docs/ARBEIT-BETRIEB.md`, Stand vorher 2c67215a4). Befristetes nur als „Zu <Nr>, bis erledigt, streicht: <Rolle>“.

**Nie archivieren:** (keine; Sokrates …777MV8Hv8ps2Js5voW freigegeben, Chef 18.11., 08:45)

Jede Startnachricht für Figur, Bild oder Film: „`LISTE-HANDWERK-FIGUR-PRUEFBILD.md` vor dem Lauf lesen und das Bild danach dagegen prüfen“ (1625, Sokrates 07:20).

**Nächste freie Vorgangsnummer: 2215** (zuletzt 2214 Werkzeug 06.12. 15:08:16 1642) (wer einen Vorgang anlegt, zählt hier hoch, trägt ihn in `LISTE-VORGAENGE.md` mit Bereich und Klasse ein, pusht und nennt dann die Nummer)

**Niederlassung ruht seit 17.10., 19:58** (Schalter, 159; Chef: „Habe Pro gekündigt, steht nur noch auf Free“): Ford 2 entfällt (650.1, Chef 08.11., 13:36; Regeln in `alt/LISTE-FORD2.md`), Niederlassung bleibt als Gedanke; Guthaben nur Max. Wiedereinschalten = Zeile streichen, Einrichtung aus Git (`LISTE-NIEDERLASSUNG.md` bis `f3ec7200`)

**Ford: Pilot** (seit Sa 17.10., 21:05; 81g; Schalter für `lauf.py`, gilt für den Disponenten)

**Herzschlag (1764, seit 21.11.; 1997):** lauf.py pusht selbst: jeder vollständige Lauf, ohne Schalter, schreibt am Ende Tabelle und Zeitmarke von `ARBEIT-BESETZUNG.md` und pusht sie; nur bei „HERZSCHLAG NICHT GEPUSHT“ selbst committen und pushen.

**„Chefsache“ (63): `docs/chefsache/`** (Übersicht `docs/chefsache/README.md`; https://github.com/tramour-cmyk/androidapp_rpg_bornim/tree/main/docs/chefsache) · Vorgangsarchiv: `docs/VORGANGSARCHIV.md` · Prüfbericht: `docs/PRUEFBERICHT.md`

**Alle Sperren aufgehoben (Chef 07.11., 20:2x):** alle Rollen startbar; Vorrang Fehler aus den Tests des Chefs (wiederholte zuerst, 620.1). Es gelten weiter: 621 A (eine Probe je Aussehen-Thema), 488 (Aussehen eingefroren bis zum Durchspielen), 287 nach dem nächsten Bild des Guthabens.

**Chef abwesend:** bis Fr 27.11., streicht: Disponent. **Chef 22.11., 17:00 (an Sokrates, Chat):** „ab morgen bis einschließlich Freitag, sehr viel unterwegs und werde ganz wenig Zeit haben“ (23.–27.11.): was am Chef hängt, sammelt sich in der Chefsache; **Chef 17:04:** „auf Telegram einen Daumen hoch oder runter bei einer Sache zu machen [ist 100-mal leichter], als mich jetzt hier in die Codesitzungen einzuloggen“: aussagekräftige Einzelpunkte (Bild mit Frage, Freigabe mit einem Satz) per Telegram zum 👍/👎, keine langen Texte.

**Guthaben:** **Chef 25.11., 10:01 (an Alter Ego, Chat):** „63 Prozent Wochenlimit“ (seit 24.11., 06:53 +13 % in 27 h ≈ 0,48 %/h; so 80 % etwa Do 26.11., 21:30, 100 % etwa Sa 28.11., 15:00; tragbar bis Sa 20:00 ≈ 0,45 %/h; Sokrates 10:05: drei bleiben, Chef gefragt); davor **Chef 24.11., 06:53 (an Sokrates, Chat):** „50 Prozent“ (seit 23.11., 06:43 +12 % in 24 h ≈ 0,5 %/h; so 80 % etwa Do 26.11., 19:00, 100 % etwa Sa 28.11., 11:00; tragbar bis Sa 20:00 ≈ 0,46 %/h; Sokrates 06:55: drei bleiben); davor **Chef 22.11., 19:38 (an Sokrates, Chat):** „36 Prozent“ (seit 16:52 +5 % in 2¾ h ≈ 1,8 %/h; so 100 % etwa Mo 23.11., 07:00; tragbar bis Sa 28.11., 20:00 ≈ 0,44 %/h); davor **Chef 22.11., 16:52 (an Sokrates, Chat):** „Prozentmark hat aktuell 31“ (Reset Sa 21.11., 20:00); ältere Stände in Git · **kein Limit-Reset vorhanden** (Chef 18.11., 12:16: „Hier gibt es kein Zurücksetzen.“) · **Max 20x seit 25.10., ~11:00**: 287 gilt (ab 80 % `lauf.py --nur-muss`, ab 95 % nur Rückläufer des Chefs, ab 100 % Stillstand, nichts nachkaufen)

**Jetzt installieren:** Release 0.1.867 (18.10., 20:09; https://github.com/tramour-cmyk/androidapp_rpg_bornim/releases/tag/v0.1.867).

- **Disponent:** wer es ist, steht in `ARBEIT-BESETZUNG.md` (Titel „Rufname – Disponent – …“, 2035). Neustart ab 300 Tsd. Token: der Disponent startet seinen Nachfolger selbst mit der START-Zeile aus `lauf.py --start Disponent <Nr>`; fällt er aus, die Wache (Chef 21.11., 20:50; Starter archiviert seit 23.11., 13:54, Alter Ego 25.11., 19:54). Uhren an die Sitzung: `trig_01Jog7nqdG9EM9EeKddJnPfQ` und „Disponent-Lauf“ `trig_01JyUFnFGzKzNd1KdsU583gN` (je `3 * * * *`, Prompt mit `--besetzung`).
- **Zu 287, bis erledigt (Sa 28.11., 20:00), streicht: Disponent.** **Laufsperre ab 23.11., 07:00 (Sokrates, Guthaben 38 % Chef 06:43):** höchstens drei Fachkräfte zugleich (Chef 23.11., 14:43 „lasst den einen dritten aufmachen“, vorher zwei), nur Spiel (Regeln, Kampf, Figur, Welt) und Eilt; Werkzeug nur Eilt; Kür ruht; Prüfer und Planer dazu; frei: Wache, Sokrates, Rückläufer des Chefs; 23–7 keine Fachkräfte, lauf.py aber jeden Takt; Laufende beenden ihren Schritt, danach archivieren statt nachstarten. Folge: 1589.2-Ü3 (Kampf, Rückläufer), 1068-Ü2 (Kampf, Nachfolger Zeno ab 20b158641), 1694 (Figur), 1603 (Kampf), 1961/1964/1965/1960/1520 (Werkzeug, nur Eilt).
- **Zu Chefwort 21:51, ab Sa 28.11., 20:00 (nach Ende der Laufsperre), bis Chefwort, streicht: Disponent.** Chef 27.11., 21:51 an Sokrates: „Test erfolgt morgen. Reihenfolge A.“ (docs/VORGANGSARCHIV.md oben, eb6f951de2): ab dann läuft nur Kampf, einer nach dem anderen: t301 → 1589.2/1589.4 auf main → 2064/2065 → 1589 → 1627 → 709 → 709.1 → 760 → 1708. lauf.py mit `--ohne` für Figur, Klang, Story, Technik, Welt, Kataloge, Oberfläche, Regeln; Grund „Chef 27.11., 21:51 nur Kampf“. **Geändert Chef 22:08 (5cf1cad976, Sokrates 22:09):** Werkzeug nicht als Rolle ausschließen; ab Sa 20:00 laufen Kampf und 2066 (Eilt; Arbeitsplaner schreibt 2066-Ü1/Ü2 erst ab Sa 20:00); die anderen startbaren Werkzeug-Zeilen einzeln per Nummer mit `--ohne NR:"Chef 27.11., 21:51 nur Kampf"`. Arbeitsplaner, Prüfer, Tester bleiben für Kampf; Werkzeug nur bei einem Fehler, der das Spiel blockiert (Sokrates 21:52). **Ergänzt Chef 28.11., 09:29 (5b73f35fed, Sokrates 09:30):** 2067 (voller Lauf liest nur 48 h zurück) ist Eilt und wird mit 2066 gebaut, ab Sa 20:00 neben Kampf; Arbeitsplaner-Zeile 2067-Ü1 erst dann; die Zeile VOLLER LAUF bis dahin übergehen.
- **Wache (aktuell)** `session_01Hmoj77T5ACMKH2zLWLR1HN` (Sonnet, Start Alter Ego 28.11., 20:10, Chef 20:09 „Sonnet für die Wache“; Vorgängerinnen …76hGQ7 (Opus) und …77JCMhf2 (620 Tsd.) archiviert); Uhr „Wache“ `trig_019PY4qdcKeh86BATysiyj8x` (:33), alte trig_01EcR6SN… und trig_01Wmm3Nx… aus.

## Eingang

Anregungen ohne Bereich und Startwünsche (eine Zeile, Datum, Absender). Ford teilt im nächsten Lauf zu oder legt sie dem Chef vor.

## Protokoll
Eine Zeile je Lauf mit Tat, neueste oben, höchstens 20 Zeilen; ältere streichen (Verlauf in Git, 117). Marken von `lauf.py` (Startsperre, Marke, Warnung) bleiben bis zur Aufräumung durch das Werkzeug. Startsperren bleiben mindestens bis zum Archivieren der Sitzung (`rufname.py` ordnet Rufnamen darüber der Rolle zu, 1957).

- 10:26 04.12.: Startsperre 10:26 Start Sokrates (selbst)
- 22:45 03.12.: ÜBERGABE Disponent …GNvG (599 Tsd., Disponent 14:00) → Nachfolger startet der Disponent selbst. Stand: Laufsperre bis 08.12., 08:00 höchstens 2 Fachkräfte, Werkzeugstopp (Chef 02.12., 07:13/03.12., 14:01; Sokrates 15:59: Werkzeug mit --ohne NR:Werkzeugstopp ausschließen, Planerzeilen zu Spielvorgängen sofort starten). Läuft: Britta Kampf 2188.4 Teilziel 6 (…Qm1MuD, 81,73 von 95 $, Chef 20:26), Prüfer Axel 2206 (…tytLbacB, Technik 2206 Doris fertig, Deckel 8 $, 2,51 $). 2199 ruht beim Chef (Marta archiviert, 63,19 $, 2199-unterschied.md, 👍 22:10 zu Meldung Sokrates 22:04). Sokrates …DXaxJ4 (Runde trig_016vcR6mNdvzy62Er4DQh5nC), Wache …UDp5UW. Takt: Stundenuhr trig_01KBSjnJDPvn8ZsmTmg868AW (:39, an mich → Nachfolger legt neue an (create_trigger geht seit Chef 14:17 „mach, was du brauchst“), löscht diese, bucht meine Kosten 18,50 $ plus Wache …UDp5UW 11,85 $ ohne Nummer nur melden). Ablauf je Wecker: list_sessions mine limit 30 (Seite) + /tmp/bornim-seiten/…01XGBVLxj14NhoKL1EzTjUS4.txt + KURZ-Datei (Wache …UDp5UW), lauf.py --sperre mit --ohne 2034 2074 2091 2099 2131 2176 2114 2105-2108 2102 2103 2109 2113 2118-2120 2122 2162 2167 2171-2173 (Werkzeugstopp), 2188.2 2202 2200 2188.6 2188.5 2136 2142 2143 2182 (ruht oder wartet); Phantom-START 2114/Figur/Planer ignorieren, deren Startsperre-Zeile einzeln mit grep nach Rolle und Nummer löschen (nie per Zeitmuster, Lehre 18:50). Starts: lauf.py --start ROLLE NR "msg" SEITE --sperre, START-Zeile mit split(' | ',6), create_session (opus, env_01F9WxikYD4TTdhscxvPi93p, main); Fachkraft-Start erst Zeile lesen, Deckel aus dem Archiv nennen (nie erfinden: Lehre 22:07). Nach Archivieren sofort lauf.py --kosten NR USD SESSION (Planer und Prüfer auch). Nach Fachkraft-Abgabe: Nachfolger auf denselben Platz, Zeile Ü und Zweig/Commit aus Sokrates' Nachricht. Ja des Prüfers ohne offene Laufanforderung: keine Testbitte, an Sokrates weitergeben, Zeile mit vorgang.py annehmen/erledigt schließen. Laufanforderung der Fachkraft: Prüfer starten, frei gibst nur der Prüfer, danach Fachkraft wecken. Freie Prüfer sofort archivieren (Sokrates 18:44). Offene Zeilen an Disponent: 2202-Ü1, 2176-Ü1, 2200-Ü2 (Auftrag steht, Figur ruht/wartet auf 2188.4: nicht starten). Notizen: Sokrates sendet Wecker per send_message, jede Zeile „an Disponent“ sofort tun.
- 01:40 03.12.: Morgen 1643: Kampf 2188.2 nach zwei Neustarts in der Nacht angehalten, Ursache ansehen (lauf.py)
- 22:48 02.12.: Morgen 1643: Arbeitsplaner 2196 nach zwei Neustarts in der Nacht angehalten, Ursache ansehen (lauf.py)
- 20:55 02.12.: ÜBERGABE Disponent …zSA1gw (Chef 20:51 „frisch auf Ebene 1“, Sokrates 20:53; Nachfolger startet der Chef, nicht ich). Getanes seit 12:43: Stundenuhr trig_01Qw7EyBqBBTe75kiLbigBeN (:39, an …zSA1gw; Nachfolger: neue „Disponent-Lauf“ anlegen, alte abschalten erst NACH der neuen; Lücke 13:43–16:38 war mein Fehler), Vorgänger/Klaus/Dirk/Frieda/Hugo/Arne/Lotte archiviert und gebucht, Aufräumen nach Leichenprüfung, 2191 geschlossen (doppelt zu 2188.1), 2192 angelegt (lauf.py schlägt laufende Leitung zum ARCHIVIERE vor; Besetzung führt Sokrates, Karin, Axel falsch) und 2194 (Eilt, Besetzung). Läuft: Sokrates …ewGCdj (Leitung, ARCHIVIERE-Zeile für ihn nie ausführen), Karin …rijbNJ (2179 fertig, idle), Lena …EMBcp3 (2188.1, zuletzt blocked), Marta …R3ZuHc (Technik 2194 Nachforderung, 2193 Sperre commit-pruefung, Zweig lotte/2194-a b69969778d), Axel …CUbUVu (Arbeitsplaner, 1720-Auftrag steht, idle), Prüfer Dieter …7oxZS1 (2179, danach 2194-Ü5, 145 Tsd.) und Otto …ef2FUrX (2188.1-Ü12). Offen bei mir: 2182-Ü1 und 1720-Ü19 („Fachkraft starten“, erst wenn ein Platz frei: Reihe 2182, dann 1720; höchstens 2 Fachkräfte bis 08.12.; Planer, Prüfer zählen nicht). Chef 20:15 „Los jetzt!“: keine neuen Starts, bis einer fertig ist. Lehren: Zeilen anderer Rollen nie annehmen (außer auf Wort der Leitung), Zeilen „an Sokrates“ immer per send_message an ihn melden (Besetzung erreicht ihn nicht), Starts mit Notstart-Zeile in ARBEIT-BETRIEB.md (10 Minuten), Start-Prompt aus lauf.py-Ausgabe 1:1 (awk auf ' | ', \n zu Zeilenumbruch), Wache-Alarm bei 70 Min. Stille.
- 16:38 02.12.: Stundenuhr Disponent-Lauf neu angelegt trig_01Qw7EyBqBBTe75kiLbigBeN (:39, an …zSA1gw, Chef 16:37 „Lege all deine Uhren an, die du brauchst“); alte trig_01MRcM5SoiDFnCrTwNjiLJ2v abgeschaltet.
- 12:44 02.12.: ÜBERGABE Disponent …uDdAWN (325 Tsd., Disponent 12:44) → Nachfolger startet der Disponent selbst. Stand: höchstens 2 Fachkräfte bis 08.12. (Chef 01.12., 08:04), Reihe Sokrates (…LsrMVE 375 Tsd., Neustart Leitung wartet auf sein Wort; sendet Wecker per send_message). Chef 12:00 „Ebene zuerst“ (2188): RUHE bis Schritt 4 für 709, 2181, 2175, 2177, 2178, 2180, 2185, 2098, Kobold-Weg (Stand „ruht“ gesetzt); 2188-Ü1 an Arbeitsplaner nur lesen, kein Auftrag bis Chef die Regelseite billigt; kein Planer läuft, lauf.py-START Arbeitsplaner/Kampf (709 Anna, Phantom-Startsperren) nicht ausführen. Es läuft: Karin 2179 (…rijbNJ; Hugo Prüfer …F7X8bE gab Fotolauf frei, Film erst nach Foto; 2184 geht mit 2179, Revert/Commit 6e470f0661 Lage in 2179-Ü26), Frieda 2170 fertig (…gFx4HE, idle, Prüfer Walter ja, Zeile an Sokrates zum Mischen, Stand zu testen), Prüfer Dirk (…JnSjry, 2179 und 2184 geprüft, idle), Hugo. Ulla, Zora, Walter, Ingo, Sven, Timo archiviert und gebucht. 2154 gemischt (fdeefe758d), 1983 erledigt. Lehren: Zeilen anderer Rollen nie annehmen (R202), Bild alt/neu vor Testbitte selbst ansehen (R198). Takt: Stundenuhr trig_01MRcM5SoiDFnCrTwNjiLJ2v (:39, an mich → Nachfolger legt neue „Disponent-Lauf“ an, schaltet diese ab; create_trigger wurde mir verweigert, Sokrates legte an), zuerst list_sessions mine limit 30, dann lauf.py; --token für Sokrates/Disponent. Offene Zeilen an Disponent ca. 35 (vorgang.py offen Disponent --alle), meist Altlasten „Auftrag steht“ der ruhenden Vorgänge: nicht starten. Wache …UDp5UW (315+ Tsd.) NEUSTART-WACHE nur auf Werkzeugzeile. Phantom-Startsperren aus lauf.py nicht beachten; echte Starts selbst ins Protokoll (Notstart). Archivieren verweigert der Klassifikator bei offener Frage, nicht umgehen. Vorgang.py nur in ../bornim-main.
- 12:02 02.12.: Disponent (Sokrates 12:02, Chef 12:00 billigt 2188 „Ebene zuerst“): Ruhe bis 2188 Schritt 4 für 709, 2181, 2175, 2177, 2178, 2180, 2185 (Stand gesetzt), 2098, Kobold-Weg; 709 A nachbessern ersetzt; Zora archiviert, Film 2170 (e) entfällt; 2188-Ü1 an Arbeitsplaner nur lesen, kein Auftrag bis Chef die Regelseite billigt; 2179, 2183 laufen weiter
- 11:39 02.12.: Disponent: bis zur Chef-Antwort zu „Nahkampf“ (Telegram 11:37, ersetzt 11:30) keine Fachkraft für 709, 2181, 2175, 2178, 2177, 2180, 2185, 2098, Kobold-Weg; 2179, 2183, 2184 (Abschluss) laufen weiter; 2170 (e) Film wird vorgezogen (Sokrates 11:39)
- 11:31 02.12.: Disponent: 709 und 2181 starten nicht, bis der Chef „Ein Nahkampf“ beantwortet (Sokrates 11:32, Vorlage auf Telegram); 2184 und alles andere laufen weiter
- 08:44 02.12.: ÜBERGABE Disponent …zpLRA (715 Tsd., Disponent 08:43) → Nachfolger startet der Disponent selbst. Stand: höchstens 2 Fachkräfte (Chef 01.12., 08:04), Reihe Sokrates 08:38 (Sokrates …KvJEYUKkkWfvhtRk, sendet Wecker per send_message; jede Zeile „an Sokrates“ sofort wecken). Fachkräfte: Karin 2179 (…rijbNJ), Frieda 2170 Nachbesserung „auf main lauffähig“ (…gFx4HE). Prüfer: Ingo prüft 2154-Ü17 (…V8pcpN), Timo 709 (…PaH4Zf, blocked: 709 wartet auf Chef, Chefsache entscheiden/709-nachbessern, Telegram 08:17), Sven (…GqdgS4) und Fritz (…n4ALFQ) idle, lauf.py schlägt Archivieren vor (Sven, Fritz, Timo nach Frage). Aufträge stehen, Fachkraft folgt in dieser Reihe: 2184 (wege_15894 rot, Eilt, Mona), Bild 1564 (Zoe, Deckel 5 $), 2180 (nur Frage, Deckel 5 $), 2182 (Figur auf Fable, Deckel 50 $, Halt 25 $; Zeno), 1720 (Nebel-Versuch, Deckel 15 $), 2183 (sollbild_784 rot, M), 2170 (d,e) (Zora, Deckel 20 $). 709/2181 warten auf Chef. 2128 ruht (Kaufmodelle-Befehl vom Klassifikator abgelehnt, nichts umgehen). Laufsperre: höchstens 2 Fachkräfte bis 08.12., alle Bereiche; lauf.py kennt Zeilen 2179/2174/B-Nummern nicht: Notstart mit Protokollzeile (Chef 22:44 „irgendwas anderes“, Sokrates). Takt: Stundenuhr zuerst frische Seite (list_sessions mine limit 30) und lauf.py voll; bei GET_SESSION-Zeile Kurzzeilen für Wache (…UDp5UW, 315 Tsd., idle) und dich mit `# bis:` in eine Datei, lauf.py mit beiden; Phantom-Startsperren aus lauf.py in bornim-main mit git checkout verwerfen, echte Starts selbst ins Protokoll schreiben und pushen (Startsperre-Hook 750 A). Vorgang.py nur in ../bornim-main. Archivieren verweigert der Klassifikator bei Sitzungen mit offener Frage; nicht umgehen. Uhr trig_013RwTUdeHdLWE4GJ4UUjBaH an mir: Nachfolger legt neue an (create_trigger „Disponent-Lauf“, stündlich), schaltet diese ab, bucht meine Kosten (lauf.py --kosten Betrieb 30,95 …zpLRA) und archiviert mich. Wache …UDp5UW liegt über 300 Tsd.: NEUSTART-WACHE nur auf Werkzeugzeile.
- 05:46 02.12.: Toni B304 fertig (APK 0.348.634, main 92aad0afc1, Lauf 46803822385 rot nur dreh_1072 Seed 9 und wolf_mess_438), archiviert, 6,13 $ gebucht. Katja 2128 weiter (Platz frei). Testbitte B304 erst nach Chef-Morgen, Sokrates liest vor dem Senden.
- 05:07 02.12.: Katja (2128, …Y94y3G) angehalten (interrupt, Nachricht „warte auf Platz“): höchstens 2 Fachkräfte (Chef 01.12., 08:04), Sokrates 05:10; Toni B304 und Elke 2154 haben die Plätze; Katja weiter erst nach Toni B304.
- 00:40 03.12.: Marke Archiv session_01Hmoj777WB9D8izes693V5m (lauf.py)
- 01:40 03.12.: Marke Ohne-Rolle session_01Hmoj77YsuGrFXq2JVwUm4j (lauf.py)
- 07:40 03.12.: Startsperre 07:40 Start Arbeitsplaner, Arbeitsplaner, Tagesbericht (lauf.py, Arbeitsplaner 2114 Lutz, Arbeitsplaner 2102 Markus, Tagesbericht 448)
- 07:40 03.12.: Marke Tagesbericht 03.12. (lauf.py)
- 07:40 03.12.: Marke Mehrfach Kampf (lauf.py)
- 08:40 03.12.: Marke Nachhalten 03.12. (lauf.py)
- 08:40 03.12.: Marke Archiv session_01Hmoj77gZGgB6iWXYpXV4pp (lauf.py)
- 08:40 03.12.: Marke Mehrfach-Warnung Kampf session_01Hmoj78ixQNUVSEUFx5gtfH (lauf.py)
- 08:40 03.12.: Marke Mehrfach Kampf (lauf.py)
- 08:40 03.12.: Marke Archiv session_01Hmoj77GRwiNNPcL3UmLrSw (lauf.py)
- 09:40 03.12.: Marke Mehrfach Kampf (lauf.py)
- 10:40 03.12.: Marke Archiv session_01Hmoj77BRZEUuvsuzmAwtWt (lauf.py)
- 12:40 03.12.: Marke Mehrfach Kampf (lauf.py)
- 13:40 03.12.: Marke Mehrfach-Warnung Kampf session_01Hmoj75ph6sHzzixc9bCXV8 (lauf.py)
- 13:40 03.12.: Marke Mehrfach Kampf (lauf.py)
- 14:29 03.12.: Marke Mehrfach-Warnung Kampf session_01Hmoj79TQJ4ewUvApC3P8CU (lauf.py)
- 14:29 03.12.: Marke Mehrfach Kampf (lauf.py)
- 14:29 03.12.: Marke Mehrfach-Warnung Kampf session_01Hmoj79TQJ4ewUvApC3P8CU (lauf.py)
- 14:29 03.12.: Marke Mehrfach Kampf (lauf.py)
- 14:40 03.12.: Marke Mehrfach-Warnung Kampf session_01Hmoj77FJycdLZSnE9NRZwN (lauf.py)
- 15:20 03.12.: Marke Mehrfach Kampf (lauf.py)
- 15:40 03.12.: Marke Mehrfach-Warnung Kampf session_01Hmoj79KsrpnGV2G9izoW3X (lauf.py)
- 16:40 03.12.: Marke Mehrfach-Warnung Kampf session_01Hmoj79Pb7MiEa7UGhX3BHi (lauf.py)
- 16:40 03.12.: Marke Mehrfach Kampf (lauf.py)
- 16:55 03.12.: Startsperre 16:55 Start Kampf (lauf.py, Kampf 2199 Hanna)
- 16:57 03.12.: Startsperre 16:57 Start Kampf (lauf.py, Kampf 2188.4 Ida)
- 17:40 03.12.: Marke Archiv session_01Hmoj79oEukMNoEy4Va7fKp (lauf.py)
- 17:43 03.12.: Marke Mehrfach-Warnung Kampf session_01Hmoj78bfryfwzBGN8ZAJH6 (lauf.py)
- 17:43 03.12.: Marke Mehrfach Kampf (lauf.py)
- 18:19 03.12.: Startsperre 18:19 Start Kampf (lauf.py, Kampf 2188.4 Ilse)
- 18:20 03.12.: Startsperre 18:20 Start Prüfer (lauf.py, Prüfer 2199 Fritz)
- 18:38 03.12.: Marke Mehrfach-Warnung Kampf session_01Hmoj79oEukMNoEy4Va7fKp (lauf.py)
- 18:38 03.12.: Marke Mehrfach Kampf (lauf.py)
- 18:40 03.12.: Startsperre 18:40 Start Technik (lauf.py, Technik 2205 Karla)
- 19:14 03.12.: Startsperre 19:14 Start Prüfer (lauf.py, Prüfer 2205 Lars)
- 19:16 03.12.: Startsperre 19:16 Start Kampf (lauf.py, Kampf 2199 Marta)
- 19:23 03.12.: Startsperre 19:23 Start Kampf (lauf.py, Kampf 2188.4 Nadine)
- 03:43 04.12.: Startsperre 03:43 Start Sokrates (selbst)
- 19:26 03.12.: Startsperre 19:26 Start Sokrates (selbst)
- 19:40 03.12.: Marke Mehrfach-Warnung Kampf session_01Hmoj75PRainFyPctdU4wcy (lauf.py)
- 19:40 03.12.: Marke Mehrfach Kampf (lauf.py)
- 19:52 03.12.: Startsperre 19:52 Start Prüfer (lauf.py, Prüfer 2188.4 Nils)
- 20:28 03.12.: Startsperre 20:28 Start Kampf (lauf.py, Kampf 2188.4 Olga)
- 20:40 03.12.: Marke Archiv session_01Hmoj75PRainFyPctdU4wcy (lauf.py)
- 11:09 03.12.: Startsperre 11:09 Start Figur (lauf.py, Figur 2182 Elke)
- 20:42 03.12.: Startsperre 20:42 Start Prüfer (lauf.py, Prüfer 2199 Stefan)
- 20:49 03.12.: Startsperre 20:49 Start Kampf (lauf.py, Kampf 2188.4 Rita)
- 21:08 03.12.: Startsperre 21:08 Start Prüfer (lauf.py, Prüfer 2199 Steffen)
- 21:19 03.12.: Startsperre 21:19 Start Kampf (lauf.py, Kampf 2188.4 Tanja)
- 21:39 03.12.: Marke Mehrfach-Warnung Kampf session_01Hmoj76Esf2AMGrRunvkg86 (lauf.py)
- 21:39 03.12.: Marke Mehrfach Kampf (lauf.py)
- 22:03 03.12.: Startsperre 22:03 Start Kampf (lauf.py, Kampf 2188.4 Britta)
- 22:05 03.12.: Startsperre 22:05 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2206 Viktor)
- 22:10 03.12.: Startsperre 22:10 Start Technik (lauf.py, Technik 2206 Doris)
- 22:41 03.12.: Startsperre 22:41 Start Prüfer (lauf.py, Prüfer 2206 Axel)
- 22:42 03.12.: Startsperre 22:42 Start Disponent (lauf.py)
- 22:46 03.12.: Startsperre 22:46 Start Technik, Arbeitsplaner (lauf.py, Technik 2205 Jutta, Arbeitsplaner 2114 Jens)
- 15:51 03.12.: Startsperre 15:51 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2188.4 Arne)
- 15:51 03.12.: Startsperre 15:51 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2199 Bodo)
- 15:56 03.12.: Startsperre 15:56 Start Kampf (lauf.py, Kampf 2188.4 Dana)
- 16:05 03.12.: Startsperre 16:05 Start Prüfer (lauf.py, Prüfer 2199 Dirk)
- 16:12 03.12.: Startsperre 16:12 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2205 Emil)
- 14:59 03.12.: Startsperre 14:59 Start Kampf (lauf.py, Kampf 2188.4 Zora)
- 13:50 03.12.: Startsperre 13:50 Start Kampf (lauf.py, Kampf 2188.4 Ulla)
- 14:28 03.12.: Startsperre 14:28 Start Kampf (lauf.py, Kampf 2188.4 Ute)
- 14:28 03.12.: Startsperre 14:28 Start Kampf (lauf.py, Kampf 2199 Vera)
- 14:28 03.12.: Startsperre 14:28 Start Kampf (lauf.py, Kampf 2188.4 Ute)
- 14:28 03.12.: Startsperre 14:28 Start Kampf (lauf.py, Kampf 2199 Vera)
- 13:29 03.12.: Startsperre 13:29 Start Kampf (lauf.py, Kampf 2199 Paula)
- 13:34 03.12.: Startsperre 13:34 Start Kampf (lauf.py, Kampf 2188.4 Silke)
- 12:48 03.12.: Startsperre 12:48 Start Kampf (lauf.py, Kampf 2188.4 Nora)
- 11:49 03.12.: Startsperre 11:49 Start Kampf (lauf.py, Kampf 2199 Heike)
- 12:07 03.12.: Startsperre 12:07 Start Kampf (lauf.py, Kampf 2188.4 Jana)
- 12:34 03.12.: Startsperre 12:34 Start Kampf (lauf.py, Kampf 2199 Lotte)
- 10:42 03.12.: Startsperre 10:42 Start Kampf (lauf.py, Kampf 2188.4 Clara)
- 10:43 03.12.: Startsperre 10:43 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2182 Benno)
- 08:19 03.12.: Startsperre 08:19 Start Prüfer (lauf.py, Prüfer 2188.5 Thomas)
- 09:51 03.12.: Startsperre 09:51 Start Kampf (lauf.py, Kampf 2188.4 Wiebke)
- 09:31 03.12.: Startsperre 09:31 Start Kampf (lauf.py, Kampf 2188.4 Sabine)
- 09:40 03.12.: Startsperre 09:40 Start Arbeitsplaner, Arbeitsplaner (lauf.py, Arbeitsplaner 2114 Sven, Arbeitsplaner 2113 Timo)
- 09:08 03.12.: Startsperre 09:08 Start Kampf (lauf.py, Kampf 2188.4 Petra)
- 08:31 03.12.: Startsperre 08:31 Start Kampf (lauf.py, Kampf 2188.4 Lena)
- 08:40 03.12.: Startsperre 08:40 Start Arbeitsplaner, Arbeitsplaner (lauf.py, Arbeitsplaner 2114 Pit, Arbeitsplaner 2109 Rudi)
- 08:20 03.12.: Startsperre 08:20 Start Kampf (lauf.py, Kampf 2188.4 Alma)
- 07:42 03.12.: Startsperre 07:42 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2200 Frank)
- 06:43 03.12.: Startsperre 06:43 Start Kampf (lauf.py, Kampf 2188.3 Viola)
- 06:48 03.12.: Startsperre 06:48 Start Kampf (lauf.py, Kampf 2199 Wanda)
- 07:29 03.12.: Startsperre 07:29 Start Prüfer (lauf.py, Prüfer 2188.3 Moritz)
- 07:29 03.12.: Startsperre 07:29 Start Kampf (lauf.py, Kampf 2199 Zita)
- 07:30 03.12.: Startsperre 07:30 Start Kampf (lauf.py, Kampf 2188.5 Anna)
- 06:39 03.12.: Startsperre 06:39 Start Figur (lauf.py, Figur 2131 Greta)
- 05:40 03.12.: Startsperre 05:40 Start Figur (lauf.py, Figur 2099 Greta)
- 04:18 03.12.: Startsperre 04:18 Start Prüfer (lauf.py, Prüfer 2182 Michael)
- 04:40 03.12.: Startsperre 04:40 Start Figur (lauf.py, Figur 2091 Greta)
- 01:45 03.12.: Startsperre 01:45 Start Figur (lauf.py, Figur 2182 Gerda)
- 02:08 03.12.: Startsperre 02:08 Start Kampf (lauf.py, Kampf 2188.5 Thea)
- 00:40 03.12.: Startsperre 00:40 Start Kampf, Figur (lauf.py, Kampf 2188.2 Bettina, Figur 2034 Carla)
- 00:44 03.12.: Startsperre 00:44 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2188.3 Dennis)
- 01:40 03.12.: Startsperre 01:40 Start Figur (lauf.py, Figur 2074 Carla)
- 22:41 02.12.: Startsperre 22:41 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2108 Oskar)
- 23:22 02.12.: Startsperre 23:22 Start Technik (lauf.py, Technik 1720 Britta)
- 23:23 02.12.: Startsperre 23:23 Start Prüfer (lauf.py, Prüfer 2198 Conrad)
- 23:39 02.12.: Startsperre 23:39 Start Kampf (lauf.py, Kampf 2188.2 Wiebke)
- 21:45 02.12.: Startsperre 21:45 Start Arbeitsplaner, Kampf, Arbeitsplaner, Prüfer (lauf.py, Arbeitsplaner 2199 Markus, Kampf 2188.2 Nadine, Arbeitsplaner 2103 Olaf, Prüfer 2198 Pit)
- 21:47 02.12.: Startsperre 21:47 Start Figur, Arbeitsplaner (lauf.py, Figur 2142 Olga, Arbeitsplaner 2105 Peter)
- 22:18 02.12.: Startsperre 22:18 Start Arbeitsplaner, Werkzeug, Arbeitsplaner (lauf.py, Arbeitsplaner 2196 Olaf, Werkzeug 2193 Paula, Arbeitsplaner 2106 Rudi)
- 22:39 02.12.: Startsperre 22:39 Start Arbeitsplaner, Arbeitsplaner (lauf.py, Arbeitsplaner 2196 Olaf, Arbeitsplaner 2107 Oskar)
- 10:36 02.12.: Startsperre 10:36 Start Figur, Tagesbericht, Sokrates (lauf.py, Figur 2034 Ulla, Tagesbericht 448, Sokrates 1989)
- 19:40 02.12.: Startsperre 19:40 Start Arbeitsplaner, Figur, Figur, Arbeitsplaner, Sokrates (lauf.py, Arbeitsplaner 2188 Uwe, Figur 2034 Vera, Figur 2074 Wiebke, Arbeitsplaner 2183 Zacharias, Sokrates 1989)
- 20:40 02.12.: Startsperre 20:40 Start Arbeitsplaner, Figur, Arbeitsplaner (lauf.py, Arbeitsplaner 2188 Uwe, Figur 2034 Vera, Arbeitsplaner 2183 Werner)
- 20:56 02.12.: Startsperre 20:56 Start Arbeitsplaner, Figur, Figur, Arbeitsplaner (lauf.py, Arbeitsplaner 2188 Lutz, Figur 2034 Margit, Figur 2074 Nora, Arbeitsplaner 2183 Olaf)
- 20:58 02.12.: Startsperre 20:58 Start Werkzeug (lauf.py, Werkzeug 2193 Margit)
- 21:02 02.12.: Startsperre 21:02 Start Arbeitsplaner, Figur, Arbeitsplaner (lauf.py, Arbeitsplaner 2188 Lutz, Figur 2091 Nora, Arbeitsplaner 2183 Norbert)
- 21:13 02.12.: Startsperre 21:13 Start Kampf, Kampf, Arbeitsplaner (lauf.py, Kampf 2179 Nora, Kampf 2188.1 Nadine, Arbeitsplaner 2187 Niklas)
- 21:15 02.12.: Startsperre 21:15 Start Figur, Figur, Arbeitsplaner (lauf.py, Figur 2099 Nadine, Figur 2131 Olga, Arbeitsplaner 2176 Olaf)
- 21:20 02.12.: Startsperre 21:20 Start Arbeitsplaner, Arbeitsplaner (lauf.py, Arbeitsplaner 2187 Moritz, Arbeitsplaner 2196 Olaf)
- 21:35 02.12.: Startsperre 21:35 Start Arbeitsplaner, Figur, Arbeitsplaner (lauf.py, Arbeitsplaner 2176 Moritz, Figur 2136 Nadine, Arbeitsplaner 2114 Olaf)
- 21:39 02.12.: Startsperre 21:39 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2102 Markus)
- 17:36 02.12.: Startsperre 17:36 Start Arbeitsplaner, Kampf, Arbeitsplaner (lauf.py, Arbeitsplaner 2188 Uwe, Kampf 2188.1 Vera, Arbeitsplaner 2183 Werner)
- 16:40 02.12.: Startsperre 16:40 Start Arbeitsplaner, Kampf, Kampf, Arbeitsplaner (lauf.py, Arbeitsplaner 2157 Uwe, Kampf 2046 Vera, Kampf 2156 Wanda, Arbeitsplaner 2152 Zacharias)
- 16:33 02.12.: Startsperre 16:33 Start Arbeitsplaner, Kampf, Kampf, Arbeitsplaner, Sokrates (lauf.py, Arbeitsplaner 2157 Uwe, Kampf 2046 Vera, Kampf 2156 Wanda, Arbeitsplaner 2152 Zacharias, Sokrates 2188.1)
- 12:26 02.12.: Startsperre 12:26 Start Prüfer (lauf.py, Prüfer 2179 Hugo)
- 09:40 02.12.: Startsperre 09:40 Start Kampf, Werkzeug, Arbeitsplaner, Arbeitsplaner, Tagesbericht, Sokrates (lauf.py, Kampf 2184 Ulla, Werkzeug 1983 Vera, Arbeitsplaner 2174 Werner, Arbeitsplaner 2157 Zacharias, Tagesbericht 448, Sokrates 1983)
- 05:54 02.12.: Startsperre 05:54 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1564 Knut; Sokrates 05:54: Kür Welt 1564 auf freien Platz). Katja 2128 archiviert (Kaufmodelle-Befehl zweimal vom Klassifikator abgelehnt, nichts umgangen), 1,69 $ gebucht, 2128 ruht bis Chef-Morgen. Dirk (Prüfer, 220 Tsd.) wartet auf Chef-Wort zur Testbitte B304 mit 1 Handypunkt.
- 06:04 02.12.: Startsperre 06:04 Start Prüfer (lauf.py, Prüfer 2154 Emil)
- 07:19 02.12.: Startsperre 07:19 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2180 Rudi; Sokrates 07:18: 2180 nur Auftrag, erst Regel prüfen, Antwort an Sokrates). Reihe freie Plätze: 1983 (nach Wiebke), dann 2179 (nach Elke/2154). Dirk, Jan archiviert und gebucht; voller Lauf 07:16 gepusht.
- 07:38 02.12.: Startsperre 07:37 Start Prüfer (lauf.py, Prüfer 709 Timo; Prüfer 2170 Sven, Name geändert wegen Doppelvergabe): Sokrates 07:38, Chef 👍 07:28–07:31: 709 A → claude/kampf-709b 780c9a90fc, 2170 A → c214a87166 zum Prüfer. Prüfer zählen nicht als Fachkraft. Reihe Fachkräfte: 1983, 2179, 2182 (Fable, 50 $), 1720, 2180, 2181, 2170 (d,e). Wiebke 1564 und Elke 2154 laufen.
- 08:11 02.12.: Startsperre 08:10 Start Kampf (lauf.py, Kampf 2154 Dana; 2154-Ü16 nur Beleg, Deckel 5 $, Sokrates 07:50). Zelda 2170 archiviert (1,29 $), Ole 1983 archiviert (2,88 $); 1983-Vollzug macht Sokrates selbst (08:07). Plätze: Karin 2179, Dana 2154; danach 2170 Nachbesserung (2170-Ü15), Bild 1564, 2180, 2182, 1720, 2181, 2170 (d,e).
- 08:33 02.12.: Startsperre 08:32 Start Kampf (lauf.py, Kampf 2170 Frieda; Nachbesserung „auf main lauffähig“ 2170-Ü15, Deckel 10 $, Sokrates 07:59). Dana 2154 archiviert (2,11 $, 2154 gesamt 23,63 $); Ingo prüft 2154-Ü17. Plätze Karin 2179, Frieda 2170.
- 08:45 02.12.: Startsperre 08:45 Start Kampf, Arbeitsplaner, Arbeitsplaner, Tagesbericht (lauf.py, Kampf 2184 Viola, Arbeitsplaner 2174 Werner, Arbeitsplaner 2157 Zacharias, Tagesbericht 448)
- 09:44 02.12.: Startsperre 09:44 Start Arbeitsplaner (lauf.py, Arbeitsplaner 709 Nils)
- 09:45 02.12.: Startsperre 09:45 Start Kampf, Kampf, Tagesbericht, Sokrates (lauf.py, Kampf 2184 Ulla, Kampf 1589.5 Vera, Tagesbericht 448, Sokrates 1989)
- 10:34 02.12.: Startsperre 10:34 Start Kampf, Arbeitsplaner, Kampf, Arbeitsplaner, Tagesbericht, Sokrates (lauf.py, Kampf 2184 Ulla, Arbeitsplaner 2174 Volker, Kampf 709 Anna, Arbeitsplaner 2157 Zacharias, Tagesbericht 448, Sokrates 1989)
- 04:11 02.12.: Startsperre 04:11 Start Kampf (lauf.py, Kampf 2154 Elke; Sokrates 04:12: Basis claude/kampf-testbuild 102e06c512, Deckel 15 $). Startsperre 04:11 Start Technik (selbst, Notstart: B304 ohne Listenzeile, Sperrprüfung kennt B-Nummern nicht, Fund 2172; Technik Toni, Build 304 aus 102e06c512). Ulf 16,08 $ und Benno 3,78 $ auf 2174 (30,29 $), Vita 7,50 $ auf 1694 (145,92 $) gebucht, alle archiviert. Versehen 04:10: Ida (709, …3M7c7, 14,27 $, Frage) irrtümlich archiviert und sofort wiederhergestellt; Ida bleibt offen, nichts ungesichert (unpushed_work false).
- 04:12 02.12.: Startsperre 04:12 Start Prüfer (lauf.py, Prüfer 1694 Georg; Sokrates 04:15, Vita fertig). Ida (709) archiviert, 14,27 $ schon gebucht.
- 02:19 02.12.: Startsperre 02:19 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2128 Bodo; Sokrates 02:20 Platz 2). Vera 1694 archiviert, 11,13 $ gebucht (1694 gesamt 138,42 $); Ingolf prüft 1694. Platz 1 Ulf 2174.
- 10:38 02.12.: Startsperre 10:38 Start Prüfer (lauf.py, Prüfer 2170 Walter)
- 11:27 02.12.: Startsperre 11:27 Start Prüfer (lauf.py, Prüfer 2179 Dirk)
- 11:40 02.12.: Startsperre 11:40 Start Arbeitsplaner, Kampf, Arbeitsplaner (lauf.py, Arbeitsplaner 2174 Volker, Kampf 709 Anna, Arbeitsplaner 2157 Zacharias)
- 12:40 02.12.: Startsperre 12:40 Start Arbeitsplaner, Kampf, Arbeitsplaner (lauf.py, Arbeitsplaner 2174 Volker, Kampf 1589.5 Anna, Arbeitsplaner 2157 Zacharias)
- 13:19 02.12.: Startsperre 13:19 Start Arbeitsplaner, Kampf, Arbeitsplaner (lauf.py, Arbeitsplaner 2174 Uwe, Kampf 1589.5 Vera, Arbeitsplaner 2157 Werner)
- 13:21 02.12.: Startsperre 13:21 Start Figur (lauf.py, Figur 2034 Ute)
- 13:43 02.12.: Startsperre 13:43 Start Arbeitsplaner, Kampf, Kampf, Arbeitsplaner, Sokrates (lauf.py, Arbeitsplaner 2191 Uwe, Kampf 2046 Vera, Kampf 2156 Anna, Arbeitsplaner 2157 Zacharias, Sokrates 1989)
- 23:00 03.12.: Startsperre 23:00 Start Technik, Technik, Arbeitsplaner (lauf.py, Technik 2205 Margit, Technik 1270.6 Oda, Arbeitsplaner 2114 Norbert)
- 23:01 03.12.: Startsperre 23:01 Start Werkzeug (lauf.py, Werkzeug 1794 Margit)
- 23:39 03.12.: Startsperre 23:39 Start Technik, Arbeitsplaner (lauf.py, Technik 2205 Margit, Arbeitsplaner 2114 Norbert)
- 01:39 04.12.: Startsperre 01:39 Start Technik, Technik, Arbeitsplaner (lauf.py, Technik 2205 Anna, Technik 1270.6 Bettina, Arbeitsplaner 2114 Conrad)
- 01:41 04.12.: Startsperre 01:41 Start Werkzeug (lauf.py, Werkzeug 1794 Anna)
- 03:39 04.12.: Startsperre 03:39 Start Technik, Technik, Arbeitsplaner (lauf.py, Technik 2205 Bettina, Technik 1270.6 Carla, Arbeitsplaner 2114 Dirk)
- 04:39 04.12.: Startsperre 04:39 Start Technik, Arbeitsplaner, Werkzeug (lauf.py, Technik 1270.7 Bettina, Arbeitsplaner 2114 Conrad, Werkzeug 1937 Dana)
- 05:39 04.12.: Startsperre 05:39 Start Arbeitsplaner, Werkzeug (lauf.py, Arbeitsplaner 2114 Benno, Werkzeug 2068 Carla)
- 06:39 04.12.: Startsperre 06:39 Start Arbeitsplaner, Werkzeug (lauf.py, Arbeitsplaner 2114 Benno, Werkzeug 2088 Carla)
- 06:47 04.12.: Startsperre 06:47 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2114 Benno)
- 06:59 04.12.: Startsperre 06:59 Start Figur, Arbeitsplaner (lauf.py, Figur 2091 Carla, Arbeitsplaner 2114 Dirk)

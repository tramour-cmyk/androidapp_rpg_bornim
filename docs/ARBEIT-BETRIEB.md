# Betrieb (Ford)

Fords Vorrat (`ROLLE-BETRIEB.md`). Oben Zähler, Stellung und Kennungen; darunter Eingang; unten Protokoll. Aufgeräumt 23.11., 08:46 (1688): was seit dem Umschalten 22.11., 16:17 nicht mehr gilt, steht in Git (`git log -p docs/ARBEIT-BETRIEB.md`, Stand vorher 2c67215a4). Befristetes nur als „Zu <Nr>, bis erledigt, streicht: <Rolle>“.

**Nie archivieren:** (keine; Sokrates …777MV8Hv8ps2Js5voW freigegeben, Chef 18.11., 08:45)

Jede Startnachricht für Figur, Bild oder Film: „`LISTE-HANDWERK-FIGUR-PRUEFBILD.md` vor dem Lauf lesen und das Bild danach dagegen prüfen“ (1625, Sokrates 07:20).

**Nächste freie Vorgangsnummer: 2171** (zuletzt 2170 Kampf 01.12. 11:42:41 8d16) (wer einen Vorgang anlegt, zählt hier hoch, trägt ihn in `LISTE-VORGAENGE.md` mit Bereich und Klasse ein, pusht und nennt dann die Nummer)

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

- 07:59 01.12.: ÜBERGABE Disponent …nZkbke (240 Tsd., Disponent 07:58) → Nachfolger startet der Disponent selbst (lauf.py --start Disponent). Stand: Sokrates-Reihe 07:30/07:40: höchstens 2 Fachkräfte, bis Chefwort zur Tageshöchstzahl (Telegram 07:39) keine Starts, 1607 nicht starten (Schritt 7), 2154 startbar wartet auf Chefwort. Laufen: Lena 709 (…8CbdXt?), Oda 2157 (session_01Hmoj77unjveoZsTjGWf859, meldet Neustart a515729f3a: ihren Nachfolger „Oda – 2157: glut2.py Nachzug, Messung und Fragen“ als Ersatz, nicht zusätzlich, starten; Sokrates vorher kurz fragen), Planer Ingo (1607, beendet), Peter (2156), Bettina 1588 (ohne Auto, nicht ersetzen), Tagesbericht. Lauf.py braucht echte Sitzungsliste (list_sessions mine, nicht meine /tmp/s.txt, die ist veraltet), Takt: Uhr trig_018H6vi6Tot9iPJbhkEgbEa6 an den Nachfolger (Alter Ego bitten), dann mich archivieren (--kosten Betrieb).
- 21:25 30.11.: ÜBERGABE Disponent …LzRHVr (344 Tsd., Alter Ego 21:24) → Nachfolger startet der Disponent selbst; Lauf-Uhr trig_017QbVeK3RhoJp8uCFvdY9qR hängt Alter Ego (…ZmTfFgy2jAT4ek5n) um und archiviert mich (session_01Hmoj77TzDK8Rn6kQLzRHVr). Takt: list_sessions mine limit 30, Seiten mit after_id bis created vor 30.11., 08:00 UTC (nur als SEITE an lauf.py), dann aus /home/user/bornim-main `python3 tools/lauf.py --ohne 1270.6:"wartet t302" --ohne 1484:"wartet t302" --ohne 1709:"ruht" --ohne 2114:"kein Auftrag" --ohne 1676:"wartet auf 2126" --ohne 2024:"läuft/erledigt" --ohne 1794:"zwei Planer" --ohne 1937:"zwei Planer" <Seiten>`; START-Prompt aus /tmp/bornim-lauf-rest.txt (sed -n <Zeile>p | awk -F' [|] ' '{print $7}' | sed 's/\\n/\n/g'), create_session mit model/Titel aus der Zeile; vorher Hook verlangt Startblock („**Profil**“ + „Auftrag:“). Kosten je Archiv: get_session, `lauf.py --kosten <Nr> <$> <Kennung>`, committen. Laufend: Clara …aaPERm Figur 2126 (Fable, hält bei ~90 $, Raster rund 3,5 h bis ~00:45, danach übergeben: ARCHIVIEREN, Kosten buchen, Sokrates Stand 2126 nennen, KEIN Nachfolger; vor dem Mischen: durchstich_1631 am Zweig claude/figur-2126-umhang 1 Fehler mit Kaufmodellen, 2145-Ü6); Figur 2131 …hzTGNy (Zweig claude/figur-2131-kragen, Halt 40 $); Kampf 2147 …P2wMVa; Zora Kampf 2077 …ztqnya (Laufanforderung beim Prüfer); Figur 1694 …Rfo12W (Deckel 30 $, Teil 1 und 2); Figur 2034 …bHotec; Rita Technik 2124 …xvaBPn (frei, 2124-Ü13 beim Prüfer, danach archivieren); Werkzeug …foteuTD7Hh5Kfhmo (2063, danach 2149, 2134 Muss); Vera Werkzeug …ieZrPA (275 Tsd., Neustart gemeldet, nach Übergabe archivieren, Kosten 2063 7,21+); Planer Ingo …A92Hf9 (2063 steht; danach 2134); Prüfer Egon …LDcLN6; Wiebke Welt …1VzAY9 fertig (1998 erledigt, archivieren); Sokrates …BWeBSS; Alter Ego …ZmTfFgy2jAT4ek5n; Wache …dRZsUFca6JPmkfa. Höchstzahl 6 Fachkräfte, Planer höchstens zwei. Offene Zeilen an mich: 2142-Ü1, 2136-Ü2 (Figur, Aufträge stehen, wartet auf Platz), 2124-Ü14, 2145-Ü5, 1189-Ü12 (Leichenprüfung, ohne Bewegung), B302-Ü35/Ü36, 1983-Ü1; 2098 Zweig claude/kampf-2098-heimweg: Prüfer ja, kein Handypunkt, wartet auf Sammelbuild (keine Testbitte); Chef-👍 20:17–20:21 (2086, 1720, 709) liegen bei Sokrates zum Mischen. Nicht starten: 1709 (ruht), 2064 (erledigt), 1774 (erledigt). Neue Vorgänge heute: 2145 Bauserver-Frist, 2146 erledigt, 2147 Figurpunkte Arena, 2148 wolf_mess_438, 2149 Bildlauf-Haken; nächste Nummer 2150. Lehren: Titel von Vorgängen beginnen nie mit einer Ziffer (titel_thema_test, R179); `vorgang.py fertig` schließt Hinweiszeilen mit (2145-Ü6); lauf.py --start Rufnamen doppelt möglich (Klaus 2×); Handstart mit `lauf.py --start ROLLE NR "Nachricht" SEITE --sperre`, dessen Prompt gekürzt in create_session reicht. Hilfe: Alter Ego archiviert und hängt Uhr um, nicht selbst umhängen.
- 18:25 30.11.: ÜBERGABE Disponent …uj9q (333 Tsd., Alter Ego 18:23) → Nachfolger startet der Disponent selbst. Lauf-Uhr trig_016PheFaToxxPMkLLgjZeW4y (stündlich :03 UTC, Disponent-Lauf) muss an den Nachfolger: Alter Ego (…uWHm7E) bitten, dann Vorgänger session_01Hmoj75ZnuctuwE6pqzuj9q archivieren (--kosten Betrieb). Takt: `list_sessions` mine limit 30, Seiten mit `after_id` bis created vor 30.11., 08:00 UTC (Seiten nur an lauf.py), dann `python3 tools/lauf.py --ohne 1270.6:"wartet t302" --ohne 1484:"wartet t302" --ohne 1709:"ruht" --ohne 2114:"kein Auftrag" --ohne 1676:"wartet auf 2126" --ohne 2024:"wartet auf t302" <Seiten>` aus /home/user/bornim-main; 1709 trotz --ohne vorgeschlagen: nicht starten. Hilfe: /tmp/sync.sh "Text" (add, commit, pull --rebase -X ours, push) ist nur in dieser Sitzung; sonst `git pull --rebase -X ours` vor jedem Commit. Fachkräfte laufen (Höchstzahl 6): Fenja …774rRk Technik 1720/B302 (Kosten laufender Sitzung nicht lesbar; nach Ende cost_usd auf 1720 und B302 buchen, Sokrates will den Betrag), Zita …FfsvMC Figur 2131 und B302-Ü31 (aufschlag_2024), Petra …juzDE3 Figur 2126, Kampf …7GxUw4 709 (Messauftrag bis 15 $), Kampf …95dyh 1589.6, Werkzeug …92bya8 2073 (Vollzug bfcf6e1e45 nach main, dann 2139, Zeile 2139-Ü2); Prüfer Florian …oywcS 1720; Planer Frank …YGqioY (2136, 709, 2140: dritter Auftrag, danach archivieren), Sokrates …ksQt1S, Alter Ego …uWHm7E. Frei nach Rang ohne Platz: 2098-Ü1 (Kampf, Auftrag steht), 2142-Ü1 und 2136-Ü2 (Figur, Aufträge stehen), danach 1998 (wartet auf 2073), 2077 (wartet auf 1998; Sokrates 17:24, Alter Ego prüft). Beim Chef: Chefsache ansehen/2086 (Telegram 18:06, 👍 = Sokrates mischt Zweig claude/figur-2086-leute). Bei Sokrates: 2064-Ü12 (2064 schließen?), 2127-Ü18 (Nachbesserung c33925d50e), 2058-Ü7 (Widerspruch CLAUDE.md 8 gegen 1311), 2136/2137-Entscheidungen. Offene Zeilen an mich: 1189-Ü12 (Leichenprüfung, ohne Bewegung), 2098-Ü1, 2142-Ü1, 2136-Ü2, 2139-Ü2, 2073-Ü3. Neue Vorgänge heute: 2133, 2134, 2138, 2140, 2143, 2144 (2135 doppelt zu 2142, geschlossen). Lehre: laufbremse_test und titel_thema_test hängen an der lebenden Liste (Titel mit Anführungszeichen, offener Rundblick); Titel von Vorgängen ohne „…“ schreiben. Chefsache-Ordner ansehen/ verschwindet bei Leere: `mkdir -p docs/chefsache/ansehen` vor dem Anlegen.
- 16:10 30.11.: ÜBERGABE Disponent …rSrTXf (352 Tsd., Disponent 16:08) → Nachfolger startet der Disponent selbst (lauf.py --start Disponent). Lauf-Uhr trig_0145MR5RAXXw8hc2ncnWbKWi (Alter Ego hat sie an …rSrTXf umgehängt) muss an den Nachfolger: Alter Ego (…uWHm7E) bitten, dann Vorgänger archivieren (--kosten Betrieb). Takt: `list_sessions` mine limit 30, Seiten mit `after_id` bis created vor 29.11., 23:00 UTC (Wache …JPmkfa liegt auf der 4. Seite); Seitendateien in /tmp/bornim-seiten sind die Seiten; `python3 tools/lauf.py --ohne 1270.6:"wartet t302" --ohne 1484:"wartet t302" --ohne 1998:"Kür ruht" --ohne 1977:"Kür ruht" --ohne 2112:"fertig" --ohne 2034/2045/2071:"bei Chef/Sokrates" --ohne 1709:"ruht" --ohne 2114:"kein Auftrag" --ohne 1676:"wartet auf 2126" --ohne 2024:"wartet auf t302" <Seiten>` aus /home/user/bornim-main; „Seite abgeschnitten“-Warnung ist mit vollständigen Seiten falsch. Höchstzahl 6 Fachkräfte (Chef 06:31); Rang freie Plätze (Sokrates 15:42): B302 Technik (Olga läuft), 2131 (Zita läuft), 1720 (Fenja läuft). Rang Werkzeug (Chef 14:12): 2129, 2114, 2058, 2061, 2072 (Planer Bodo), 2073 (Planer Clemens), 1852, 2130; 2068, 2092, 2100, 1129, 1728, 1998 „wartet auf 2130“. 2126: Petra (Fable high), Halt bei 2126-Summe 100 $ laut Verzeichnis (Sokrates 14:24). Läuft 16:08: Hanna 2086, Lotte 2099, Petra 2126, Silke 2125 (beim Prüfer), Ilse 2091, Olga 2124/B302, Zita 2131, Fenja 1720; Planer Bodo 2072, Clemens 2073; Prüfer Michael …4cmXtW; Sokrates …ksQt1S, Alter Ego …uWHm7E (neu 15:06). Offene Zeilen an mich: 2125-Ü6 (ja des Prüfers, Testbitte nur nach Build, Sokrates gefragt 16:08), 2125-Ü7, 2124-Ü8, 2129-Ü3 bis Ü6, 2111-Ü1 bis Ü4, 2058-Ü4/Ü5, B302-Ü23/Ü24 Hinweise; 2086-Ü13 hält noch …3AErv (Vorgänger, nach Archivierung erledigt setzen). Fragen bei Sokrates: 2029-Ü50 (Kostendeckel Paula), 2127-Ü5 (Thea). Lehre: vorgang.py/lauf.py hängen bei gleichzeitigen Schreibern; bei Konflikt `git pull --rebase -X ours` (kein reset --hard, wird verweigert); lauf.py schlägt 1709 trotz --ohne vor: nicht starten.
- 13:44 30.11.: Jutta (2126) nicht bei 50 $ archivieren: Chef 13:43 Deckel bis 100 $, Sokrates entscheidet Freigabe (Disponent)
- 04:42 30.11.: Morgen 1643: Technik 2024 nach zwei Neustarts in der Nacht angehalten, Ursache ansehen (lauf.py)
- 00:10 30.11.: Morgen 1643: Arbeitsplaner 1709 nach zwei Neustarts in der Nacht angehalten, Ursache ansehen (lauf.py)
- 02:03 01.12.: Startsperre 02:03 Start Arbeitsplaner, Kampf, Figur, Figur, Figur, Figur, Sokrates (lauf.py, Arbeitsplaner 1607 Emil, Kampf 2147 Frieda, Figur 2091 Gerda, Figur 2099 Heike, Figur 2126 Ilse, Figur 2131 Jutta, Sokrates 1694)
- 02:12 01.12.: Startsperre 02:12 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2155 Fritz)
- 02:17 01.12.: Startsperre 02:17 Start Kampf (lauf.py, Kampf 2155 Greta)
- 03:00 01.12.: Startsperre 03:00 Start Kampf (lauf.py, Kampf 2152 Karla)
- 03:03 01.12.: Startsperre 03:03 Start Kampf (lauf.py, Kampf 2152 Katja)
- 03:03 01.12.: Startsperre 03:03 Start Arbeitsplaner, Kampf, Technik, Werkzeug, Werkzeug, Werkzeug (lauf.py, Arbeitsplaner 1607 Ingo, Kampf 2155 Jutta, Technik 1720 Lena, Werkzeug 1983 Lotte, Werkzeug 2088 Marta, Werkzeug 2094 Nora)
- 03:06 01.12.: Startsperre 03:06 Start Kampf (lauf.py, Kampf 2065 Thea)
- 03:41 01.12.: Startsperre 03:41 Start Prüfer (lauf.py, Prüfer 2152 Lutz)
- 03:44 01.12.: Startsperre 03:44 Start Kampf (lauf.py, Kampf 2152 Wanda)
- 04:01 01.12.: Startsperre 04:01 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2152 Axel)
- 04:04 01.12.: Startsperre 04:04 Start Kampf, Technik, Werkzeug, Werkzeug (lauf.py, Kampf 2065 Lena, Technik 1720 Marta, Werkzeug 1983 Nora, Werkzeug 2088 Olga)
- 04:17 01.12.: Startsperre 04:17 Start Kampf (lauf.py, Kampf 2065 Hanna)
- 04:30 01.12.: Startsperre 04:30 Start Kampf (lauf.py, Kampf 2156 Margit)
- 05:04 01.12.: Startsperre 05:04 Start Werkzeug, Werkzeug, Werkzeug, Sokrates, Arbeitsplaner (lauf.py, Werkzeug 1983 Nora, Werkzeug 2088 Olga, Werkzeug 2094 Paula, Sokrates 1694, Arbeitsplaner 2152 Rudi)
- 05:28 01.12.: Startsperre 05:28 Start Kampf (lauf.py, Kampf 1588 Oda)
- 05:29 01.12.: Startsperre 05:29 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1588 Pit)
- 05:56 01.12.: Startsperre 05:56 Start Kampf, Werkzeug (lauf.py, Kampf 2154 Olga, Werkzeug 2077 Paula)
- 06:25 01.12.: Startsperre 06:25 Start Kampf (lauf.py, Kampf 2065 Petra, Sokrates mit Vollmacht Chef 06:02, session_01Hmoj78Jdw4Ph7kDQV1nRKy)
- 07:31 01.12.: Startsperre 07:31 Start Arbeitsplaner, Kampf, Kampf, Kampf, Kampf, Kampf, Kampf, Arbeitsplaner, Tagesbericht (lauf.py, Arbeitsplaner 1607 Ingo, Kampf 2154 Jana, Kampf 2065 Karla, Kampf 709 Lena, Kampf 2077 Marta, Kampf 2147 Nora, Kampf 2157 Oda, Arbeitsplaner 2156 Peter, Tagesbericht 448)
- 08:55 30.11.: Startsperre 08:55 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2112 Otto)
- 01:10 30.11.: Startsperre 01:10 Start Kampf, Figur, Technik (lauf.py, Kampf 2071 Frieda, Figur 1570 Gustav, Technik 1270.7 Heike)
- 01:13 30.11.: Startsperre 01:13 Start Werkzeug (lauf.py, Werkzeug 1520 Ingo)
- 01:49 30.11.: Startsperre 01:49 Start Werkzeug (lauf.py, Werkzeug 1387 Hugo)
- 02:19 30.11.: Startsperre 02:19 Start Werkzeug (lauf.py, Werkzeug 1642 Jonas)
- 04:34 30.11.: Startsperre 04:34 Start Kampf, Figur, Technik, Werkzeug (lauf.py, Kampf 1589.6 Nora, Figur 2024 Olga, Technik 1270.7 Paula, Werkzeug 1642 Rudi)
- 04:42 30.11.: Startsperre 04:42 Start Kampf, Figur, Werkzeug, Arbeitsplaner, Welt (lauf.py, Kampf 1589.6 Nora, Figur 2029 Olga, Werkzeug 1642 Paula, Arbeitsplaner 1977 Rudi, Welt 1998 Sabine)
- 05:30 30.11.: Startsperre 05:30 Start Kampf, Figur, Werkzeug, Arbeitsplaner, Welt (lauf.py, Kampf 1708 Olga, Figur 2029 Paula, Werkzeug 2082 Rudi, Arbeitsplaner 1977 Sabine, Welt 1998 Tanja)
- 06:26 30.11.: Startsperre 06:26 Start Figur, Werkzeug, Arbeitsplaner, Welt (lauf.py, Figur 2031 Sabine, Werkzeug 2082 Sven, Arbeitsplaner 1977 Tanja, Welt 1998 Ulla)
- 00:04 30.11.: Startsperre 00:04 Start Werkzeug, Kampf, Figur, Technik, Arbeitsplaner (lauf.py, Werkzeug 2080 Anna, Kampf 2046 Britta, Figur 2024 Carla, Technik 2085 Dana, Arbeitsplaner 1708 Elke)
- 00:10 30.11.: Startsperre 00:10 Start Werkzeug, Figur, Technik, Arbeitsplaner (lauf.py, Werkzeug 2080 Anna, Figur 2024 Britta, Technik 2085 Carla, Arbeitsplaner 1708 Dana)
- 00:13 30.11.: Startsperre 00:13 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1642 Dirk)
- 00:15 30.11.: Startsperre 00:15 Start Werkzeug (lauf.py, Werkzeug 2080 Elke)
- 07:27 30.11.: Startsperre 07:27 Start Arbeitsplaner, Werkzeug, Arbeitsplaner, Welt (lauf.py, Arbeitsplaner 1709 Ulla, Werkzeug 2036 Vera, Arbeitsplaner 2099 Wiebke, Welt 1998 Zora)
- 07:32 30.11.: Startsperre 07:32 Start Technik, Arbeitsplaner, Tagesbericht, Welt (lauf.py, Technik 2024 Werner, Arbeitsplaner 2097 Zora, Tagesbericht 448, Welt 1998 Anna)
- 07:37 30.11.: Startsperre 07:37 Start Welt (lauf.py, Welt 1998 Zeno)
- 07:56 30.11.: Startsperre 07:56 Start Arbeitsplaner, Welt (lauf.py, Arbeitsplaner 1676 Axel, Welt 1998 Bettina)
- 07:57 30.11.: Startsperre 07:57 Start Figur, Arbeitsplaner (lauf.py, Figur 2034 Anna, Arbeitsplaner 1676 Benno)
- 07:59 30.11.: Startsperre 07:59 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1676 Axel)
- 08:04 30.11.: Startsperre 08:04 Start Werkzeug, Arbeitsplaner, Welt (lauf.py, Werkzeug 2080 Anna, Arbeitsplaner 1676 Benno, Welt 1998 Doris)
- 08:10 30.11.: Startsperre 08:10 Start Arbeitsplaner, Wochenzählung, Welt (lauf.py, Arbeitsplaner 2097 Axel, Wochenzählung 2104, Welt 1998 Britta)
- 08:26 30.11.: Startsperre 08:26 Start Technik, Arbeitsplaner, Welt (lauf.py, Technik 1270.6 Zita, Arbeitsplaner 2097 Axel, Welt 1998 Britta)
- 08:29 30.11.: Startsperre 08:29 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1129 Zeno)
- 08:45 30.11.: Startsperre 08:45 Start Technik (lauf.py, Technik 1270.7 Alma; Werkzeug 2080 und Welt 1998 nicht gestartet)
- 08:51 30.11.: Startsperre 08:51 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1728 Zacharias; Welt 1998 nicht gestartet)
- 09:00 30.11.: Startsperre 09:00 Start Kampf (lauf.py, Kampf 2071 Ulla)
- 09:03 30.11.: Startsperre 09:03 Start Figur, Figur, Figur, Figur (lauf.py, Figur 1676 Britta, Figur 2034 Bettina, Figur 2045 Carla, Figur 2074 Dana)
- 09:09 30.11.: Startsperre 09:09 Start Figur (lauf.py, Figur 2086 Doris)
- 09:11 30.11.: Startsperre 09:11 Start Figur (lauf.py, Figur 2086 Oda)
- 09:13 30.11.: Startsperre 09:13 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2032 Moritz)
- 09:13 30.11.: Startsperre 09:13 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2029 Nils)
- 09:13 30.11.: Startsperre 09:13 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1694 Olaf)
- 09:13 30.11.: Startsperre 09:13 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2077 Pit)
- 09:26 30.11.: Startsperre 09:26 Start Figur (lauf.py, Figur 2091 Ute)
- 10:04 30.11.: Startsperre 10:04 Start Arbeitsplaner, Figur, Figur, Arbeitsplaner (lauf.py, Arbeitsplaner 2115 Volker, Figur 1694 Wanda, Figur 2032 Zita, Arbeitsplaner 2071 Axel)
- 11:04 30.11.: Startsperre 11:04 Start Werkzeug, Kampf, Arbeitsplaner, Figur, Figur, Figur, Arbeitsplaner, Sokrates (lauf.py, Werkzeug 2112 Erna, Kampf 2071 Gerda, Arbeitsplaner 1709 Georg, Figur 2034 Heike, Figur 2045 Ida, Figur 2086 Jana, Arbeitsplaner 2121 Knut, Sokrates 2032)
- 11:47 30.11.: Startsperre 11:47 Start Werkzeug, Kampf, Arbeitsplaner, Figur, Figur, Figur, Arbeitsplaner (lauf.py, Werkzeug 2112 Marta, Kampf 2071 Nora, Arbeitsplaner 1709 Oskar, Figur 2034 Paula, Figur 2045 Sabine, Figur 2091 Silke, Arbeitsplaner 2114 Timo)
- 11:48 30.11.: Startsperre 11:48 Start Figur, Figur (lauf.py, Figur 2091 Marta, Figur 2099 Nora)
- 11:55 30.11.: Startsperre 11:55 Start Technik (lauf.py, Technik 2097 Margit)
- 12:04 30.11.: Startsperre 12:04 Start Figur, Figur, Arbeitsplaner, Werkzeug (lauf.py, Figur 1694 Sabine, Figur 2086 Silke, Arbeitsplaner 1728 Timo, Werkzeug 2112 Ute)
- 12:06 30.11.: Startsperre 12:06 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2126 Walter)
- 12:36 30.11.: Startsperre 12:36 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2123 Zoltan)
- 12:41 30.11.: Startsperre 12:41 Start Werkzeug (lauf.py, Werkzeug 2123 Greta)
- 13:04 30.11.: Startsperre 13:04 Start Arbeitsplaner, Figur, Figur, Figur, Technik, Arbeitsplaner (lauf.py, Arbeitsplaner 1709 Werner, Figur 2086 Hanna, Figur 2121 Ilse, Figur 2126 Jutta, Technik 2024 Karla, Arbeitsplaner 2127 Dennis)
- 13:06 30.11.: Startsperre 13:06 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1694 Markus)
- 13:07 30.11.: Startsperre 13:07 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1694 Norbert)
- 13:27 30.11.: Startsperre 13:27 Start Figur, Figur, Figur, Technik, Technik, Arbeitsplaner (lauf.py, Figur 2086 Hanna, Figur 2091 Ilse, Figur 2121 Karla, Technik 2127 Katja, Technik 2024 Lena, Arbeitsplaner 2129 Ingolf)
- 14:05 30.11.: Startsperre 14:05 Start Arbeitsplaner, Technik, Werkzeug, Werkzeug, Arbeitsplaner (lauf.py, Arbeitsplaner 1709 Jens, Technik 2127 Lotte, Werkzeug 2129 Nadine, Werkzeug 2075 Oda, Arbeitsplaner 1773 Niklas)
- 14:21 30.11.: Startsperre 14:21 Start Figur (lauf.py, Figur 2126 Petra)
- 14:41 30.11.: Startsperre 14:41 Start Prüfer (lauf.py, Prüfer 2129 Fritz)
- 14:57 30.11.: Startsperre 14:57 Start Arbeitsplaner, Figur, Figur, Technik, Technik, Arbeitsplaner, Sokrates (lauf.py, Arbeitsplaner 1709 Niklas, Figur 2029 Paula, Figur 2125 Silke, Technik 2124 Tanja, Technik 2127 Thea, Arbeitsplaner 2131 Timo, Sokrates 2051)
- 15:21 30.11.: Startsperre 15:21 Start Figur, Werkzeug, Werkzeug, Arbeitsplaner (lauf.py, Figur 2099 Lotte, Werkzeug 2058 Viola, Werkzeug 2111, Arbeitsplaner 1720 Alfred)
- 15:24 30.11.: Startsperre 15:24 Start Prüfer (lauf.py, Prüfer 2129 Peter)
- 15:39 30.11.: Startsperre 15:39 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2072 Bodo)
- 16:05 30.11.: Startsperre 16:05 Start Figur, Technik, Technik, Arbeitsplaner (lauf.py, Figur 2131 Zita, Technik 1720 Fenja, Technik 2124 Olga, Arbeitsplaner 2073 Clemens)
- 16:12 30.11.: Startsperre 16:12 Start Prüfer (lauf.py, Prüfer Wolfgang)
- 16:12 30.11.: Startsperre 16:12 Start Technik, Werkzeug, Arbeitsplaner (lauf.py, Technik 2127, Werkzeug 2058, Arbeitsplaner 1773 Jens)
- 16:20 30.11.: Startsperre 16:20 Start Figur, Arbeitsplaner (lauf.py, Figur 2125, Arbeitsplaner 2135 Jens)
- 16:28 30.11.: Startsperre 16:28 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2098 Günter)
- 17:04 30.11.: Startsperre 17:04 Start Kampf, Kampf, Arbeitsplaner, Arbeitsplaner (lauf.py, Kampf 2064, Kampf 709, Arbeitsplaner 1709 Heiko, Arbeitsplaner 2135 Jürgen)
- 17:23 30.11.: Startsperre 17:23 Start Kampf, Arbeitsplaner (lauf.py, Kampf 1589.6 Jana, Arbeitsplaner 2136 Frank)
- 18:04 30.11.: Startsperre 18:04 Start Kampf, Kampf, Prüfer, Arbeitsplaner (lauf.py, Kampf 2064 Jana, Kampf 1589.6, Prüfer 1720 Florian, Arbeitsplaner 2140 Georg)
- 18:27 30.11.: Startsperre 18:27 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1774 Dirk)
- 18:29 30.11.: Startsperre 18:29 Start Kampf, Arbeitsplaner (lauf.py, Kampf 2064 Carla, Arbeitsplaner 1794 Emil)
- 18:30 30.11.: Startsperre 18:30 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1937 Christoph)
- 18:37 30.11.: Startsperre 18:37 Start Figur (lauf.py, Figur 2024 Rita)
- 18:37 30.11.: Startsperre 18:37 Start Figur (lauf.py, Figur 2024 Ruth)
- 18:45 30.11.: Startsperre 18:45 Start Kampf, Arbeitsplaner (lauf.py, Kampf 2098 Elke, Arbeitsplaner 1966 Emil)
- 18:48 30.11.: Startsperre 18:48 Start Figur (lauf.py, Figur 2126 Clara)
- 19:03 30.11.: Startsperre 19:03 Start Prüfer, Figur, Arbeitsplaner (lauf.py, Prüfer 2086 Erik, Figur 1694 Frieda, Arbeitsplaner 1774 Gustav)
- 19:30 30.11.: Startsperre 19:30 Start Technik, Werkzeug, Arbeitsplaner, Welt (lauf.py, Technik 2124 Rita, Werkzeug 1773 Vera, Arbeitsplaner 1983 Gustav, Welt 1998 Wiebke)
- 19:43 30.11.: Startsperre 19:43 Start Kampf, Kampf (lauf.py, Kampf 2077 Zora, Kampf 2147)
- 20:03 30.11.: Startsperre 20:03 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2010 Hugo)
- 21:04 30.11.: Startsperre 21:04 Start Kampf, Arbeitsplaner, Figur, Figur, Arbeitsplaner (lauf.py, Kampf 2098 Anna, Arbeitsplaner 1709 Heiko, Figur 1694, Figur 2034, Arbeitsplaner 2063 Ingo)
- 21:27 30.11.: Startsperre 21:27 Start Kampf, Kampf, Figur, Arbeitsplaner (lauf.py, Kampf 2077, Kampf 2098, Figur 2045, Arbeitsplaner 2148 Heiko)
- 21:39 30.11.: Startsperre 21:39 Start Prüfer (lauf.py, Prüfer 2134 Stefan)
- 22:03 30.11.: Startsperre 22:03 Start Kampf, Kampf, Kampf, Arbeitsplaner, Arbeitsplaner (lauf.py, Kampf 709, Kampf 2077, Kampf 2148, Arbeitsplaner 1709 Burkhard, Arbeitsplaner 2088 Christoph)
- 22:12 30.11.: Startsperre 22:12 Start Figur, Arbeitsplaner (lauf.py, Figur 1694, Arbeitsplaner 2090 Kurt)
- 22:23 30.11.: Startsperre 22:23 Start Werkzeug, Figur, Arbeitsplaner (lauf.py, Werkzeug 2150, Figur 2034, Arbeitsplaner 2094 Lars)
- 23:04 30.11.: Startsperre 23:04 Start Werkzeug, Arbeitsplaner, Kampf, Kampf, Arbeitsplaner (lauf.py, Werkzeug 2151, Arbeitsplaner 1607 Lothar, Kampf 709, Kampf 2077, Arbeitsplaner 2090 Markus)
- 00:04 01.12.: Startsperre 00:04 Start Arbeitsplaner, Kampf, Figur, Figur, Figur, Figur, Figur, Arbeitsplaner, Sokrates (lauf.py, Arbeitsplaner 2154 Arne, Kampf 709 Britta, Figur 2074 Carla, Figur 2091 Dana, Figur 2099 Elke, Figur 2126 Frieda, Figur 2131 Gerda, Arbeitsplaner 2090 Hugo, Sokrates 1694)
- 00:07 01.12.: Startsperre 00:07 Start Kampf (lauf.py, Kampf 2147 Ida)
- 00:07 01.12.: Startsperre 00:07 Start Kampf (lauf.py, Kampf 2065 Jana)
- 01:03 01.12.: Startsperre 01:03 Start Arbeitsplaner, Kampf, Figur, Figur, Figur, Figur (lauf.py, Arbeitsplaner 2154 Conrad, Kampf 2152 Dana, Figur 2074 Elke, Figur 2091 Frieda, Figur 2099 Gerda, Figur 2126 Heike)
- 01:12 01.12.: Startsperre 01:12 Start Kampf (lauf.py, Kampf 1589.6 Tanja)
- 08:02 01.12.: Startsperre 08:02 Start Kampf, Kampf, Kampf, Arbeitsplaner, Figur, Arbeitsplaner, Prüfer (lauf.py, Kampf 2154 Frieda, Kampf 2077 Gerda, Kampf 1607 Heike, Arbeitsplaner 1709 Ivo, Figur 1694 Jutta, Arbeitsplaner 2114 Knut, Prüfer 2065 Lutz)
- 08:04 01.12.: Startsperre 08:04 Start Kampf (lauf.py, Kampf 2157 Doris, Ersatz für Oda, Sokrates 08:03)
- 09:03 01.12.: Startsperre 09:03 Start Kampf, Kampf, Arbeitsplaner, Arbeitsplaner, Prüfer (lauf.py, Kampf 2154 Margit, Kampf 709 Nadine, Arbeitsplaner 1709 Otto, Arbeitsplaner 2114 Pit, Prüfer 2065 Rudi)
- 09:05 01.12.: Startsperre 09:05 Start Kampf (lauf.py, Kampf 2157 Rita)
- 09:06 01.12.: Startsperre 09:06 Start Prüfer, Arbeitsplaner (lauf.py, Prüfer 1588 Sven, Arbeitsplaner 709 Sven)
- 09:27 01.12.: Startsperre 09:27 Start Kampf, Arbeitsplaner, Sokrates (lauf.py, Kampf 2154 Margit, Arbeitsplaner 1709 Nils, Sokrates 2157)
- 09:30 01.12.: Startsperre 09:30 Start Kampf (lauf.py, Kampf 1588 Wiebke)
- 10:03 01.12.: Startsperre 10:03 Start Kampf, Arbeitsplaner, Arbeitsplaner, Prüfer (lauf.py, Kampf 2154 Nadine, Arbeitsplaner 1709 Otto, Arbeitsplaner 2114 Pit, Prüfer 2157 Rudi)
- 10:24 01.12.: Startsperre 10:24 Start Alter Ego, Kampf (lauf.py, Alter Ego Neustart Chef 10:23, Kampf 2157 Fenja)
- 10:25 01.12.: Startsperre 10:25 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2157 Erik)
- 10:36 01.12.: Startsperre 10:36 Start Kampf, Arbeitsplaner (lauf.py, Kampf 2154 Margit, Arbeitsplaner 1709 Nils)
- 10:52 01.12.: Startsperre 10:52 Start Wache (lauf.py)
- 10:57 01.12.: Startsperre 10:57 Start Kampf (lauf.py, Kampf 2166 Ruth)
- 11:03 01.12.: Startsperre 11:03 Start Arbeitsplaner, Arbeitsplaner (lauf.py, Arbeitsplaner 2157 Lutz, Arbeitsplaner 1794 Moritz)
- 11:08 01.12.: Notstart Kampf 2157 Ulla (Phantom-Startsperre Ruth 10:57, Sokrates 11:07, Chef 10:58)
- 11:43 01.12.: Startsperre 11:43 Start Arbeitsplaner, Kampf, Kampf, Arbeitsplaner (lauf.py, Arbeitsplaner 2157 Moritz, Kampf 709 Nadine, Kampf 2077 Olga, Arbeitsplaner 1794 Pit)
- 11:45 01.12.: Startsperre 11:45 Start Werkzeug, Kampf (lauf.py, Werkzeug 2168 Sabine, Kampf 2166 Sabine)

# Betrieb (Ford)

Fords Vorrat (`ROLLE-BETRIEB.md`). Oben Zähler, Stellung und Kennungen; darunter Eingang; unten Protokoll. Aufgeräumt 23.11., 08:46 (1688): was seit dem Umschalten 22.11., 16:17 nicht mehr gilt, steht in Git (`git log -p docs/ARBEIT-BETRIEB.md`, Stand vorher 2c67215a4). Befristetes nur als „Zu <Nr>, bis erledigt, streicht: <Rolle>“.

**Nie archivieren:** (keine; Sokrates …777MV8Hv8ps2Js5voW freigegeben, Chef 18.11., 08:45)

Jede Startnachricht für Figur, Bild oder Film: „`LISTE-HANDWERK-FIGUR-PRUEFBILD.md` vor dem Lauf lesen und das Bild danach dagegen prüfen“ (1625, Sokrates 07:20).

**Nächste freie Vorgangsnummer: 2145** (zuletzt 2144 Technik 30.11. 18:06:39 1503) (wer einen Vorgang anlegt, zählt hier hoch, trägt ihn in `LISTE-VORGAENGE.md` mit Bereich und Klasse ein, pusht und nennt dann die Nummer)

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
- 18:25 30.11.: ÜBERGABE Disponent …uj9q (333 Tsd., Alter Ego 18:23) → Nachfolger startet der Disponent selbst. Lauf-Uhr trig_016PheFaToxxPMkLLgjZeW4y (stündlich :03 UTC, Disponent-Lauf) muss an den Nachfolger: Alter Ego (…uWHm7E) bitten, dann Vorgänger session_01Hmoj75ZnuctuwE6pqzuj9q archivieren (--kosten Betrieb). Takt: `list_sessions` mine limit 30, Seiten mit `after_id` bis created vor 30.11., 08:00 UTC (Seiten nur an lauf.py), dann `python3 tools/lauf.py --ohne 1270.6:"wartet t302" --ohne 1484:"wartet t302" --ohne 1709:"ruht" --ohne 2114:"kein Auftrag" --ohne 1676:"wartet auf 2126" --ohne 2024:"wartet auf t302" <Seiten>` aus /home/user/bornim-main; 1709 trotz --ohne vorgeschlagen: nicht starten. Hilfe: /tmp/sync.sh "Text" (add, commit, pull --rebase -X ours, push) ist nur in dieser Sitzung; sonst `git pull --rebase -X ours` vor jedem Commit. Fachkräfte laufen (Höchstzahl 6): Fenja …774rRk Technik 1720/B302 (Kosten laufender Sitzung nicht lesbar; nach Ende cost_usd auf 1720 und B302 buchen, Sokrates will den Betrag), Zita …FfsvMC Figur 2131 und B302-Ü31 (aufschlag_2024), Petra …juzDE3 Figur 2126, Kampf …7GxUw4 709 (Messauftrag bis 15 $), Kampf …95dyh 1589.6, Werkzeug …92bya8 2073 (Vollzug bfcf6e1e45 nach main, dann 2139, Zeile 2139-Ü2); Prüfer Florian …oywcS 1720; Planer Frank …YGqioY (2136, 709, 2140: dritter Auftrag, danach archivieren), Sokrates …ksQt1S, Alter Ego …uWHm7E. Frei nach Rang ohne Platz: 2098-Ü1 (Kampf, Auftrag steht), 2142-Ü1 und 2136-Ü2 (Figur, Aufträge stehen), danach 1998 (wartet auf 2073), 2077 (wartet auf 1998; Sokrates 17:24, Alter Ego prüft). Beim Chef: Chefsache ansehen/2086 (Telegram 18:06, 👍 = Sokrates mischt Zweig claude/figur-2086-leute). Bei Sokrates: 2064-Ü12 (2064 schließen?), 2127-Ü18 (Nachbesserung c33925d50e), 2058-Ü7 (Widerspruch CLAUDE.md 8 gegen 1311), 2136/2137-Entscheidungen. Offene Zeilen an mich: 1189-Ü12 (Leichenprüfung, ohne Bewegung), 2098-Ü1, 2142-Ü1, 2136-Ü2, 2139-Ü2, 2073-Ü3. Neue Vorgänge heute: 2133, 2134, 2138, 2140, 2143, 2144 (2135 doppelt zu 2142, geschlossen). Lehre: laufbremse_test und titel_thema_test hängen an der lebenden Liste (Titel mit Anführungszeichen, offener Rundblick); Titel von Vorgängen ohne „…“ schreiben. Chefsache-Ordner ansehen/ verschwindet bei Leere: `mkdir -p docs/chefsache/ansehen` vor dem Anlegen.
- 16:10 30.11.: ÜBERGABE Disponent …rSrTXf (352 Tsd., Disponent 16:08) → Nachfolger startet der Disponent selbst (lauf.py --start Disponent). Lauf-Uhr trig_0145MR5RAXXw8hc2ncnWbKWi (Alter Ego hat sie an …rSrTXf umgehängt) muss an den Nachfolger: Alter Ego (…uWHm7E) bitten, dann Vorgänger archivieren (--kosten Betrieb). Takt: `list_sessions` mine limit 30, Seiten mit `after_id` bis created vor 29.11., 23:00 UTC (Wache …JPmkfa liegt auf der 4. Seite); Seitendateien in /tmp/bornim-seiten sind die Seiten; `python3 tools/lauf.py --ohne 1270.6:"wartet t302" --ohne 1484:"wartet t302" --ohne 1998:"Kür ruht" --ohne 1977:"Kür ruht" --ohne 2112:"fertig" --ohne 2034/2045/2071:"bei Chef/Sokrates" --ohne 1709:"ruht" --ohne 2114:"kein Auftrag" --ohne 1676:"wartet auf 2126" --ohne 2024:"wartet auf t302" <Seiten>` aus /home/user/bornim-main; „Seite abgeschnitten“-Warnung ist mit vollständigen Seiten falsch. Höchstzahl 6 Fachkräfte (Chef 06:31); Rang freie Plätze (Sokrates 15:42): B302 Technik (Olga läuft), 2131 (Zita läuft), 1720 (Fenja läuft). Rang Werkzeug (Chef 14:12): 2129, 2114, 2058, 2061, 2072 (Planer Bodo), 2073 (Planer Clemens), 1852, 2130; 2068, 2092, 2100, 1129, 1728, 1998 „wartet auf 2130“. 2126: Petra (Fable high), Halt bei 2126-Summe 100 $ laut Verzeichnis (Sokrates 14:24). Läuft 16:08: Hanna 2086, Lotte 2099, Petra 2126, Silke 2125 (beim Prüfer), Ilse 2091, Olga 2124/B302, Zita 2131, Fenja 1720; Planer Bodo 2072, Clemens 2073; Prüfer Michael …4cmXtW; Sokrates …ksQt1S, Alter Ego …uWHm7E (neu 15:06). Offene Zeilen an mich: 2125-Ü6 (ja des Prüfers, Testbitte nur nach Build, Sokrates gefragt 16:08), 2125-Ü7, 2124-Ü8, 2129-Ü3 bis Ü6, 2111-Ü1 bis Ü4, 2058-Ü4/Ü5, B302-Ü23/Ü24 Hinweise; 2086-Ü13 hält noch …3AErv (Vorgänger, nach Archivierung erledigt setzen). Fragen bei Sokrates: 2029-Ü50 (Kostendeckel Paula), 2127-Ü5 (Thea). Lehre: vorgang.py/lauf.py hängen bei gleichzeitigen Schreibern; bei Konflikt `git pull --rebase -X ours` (kein reset --hard, wird verweigert); lauf.py schlägt 1709 trotz --ohne vor: nicht starten.
- 13:44 30.11.: Jutta (2126) nicht bei 50 $ archivieren: Chef 13:43 Deckel bis 100 $, Sokrates entscheidet Freigabe (Disponent)

- 09:14 30.11.: Berichtigung: Startsperre 09:11 Start Figur 2086 Oda war ein Doppelstart; Doris (2086) lief seit 09:10, die Liste war vor ihrem Start geholt, nicht gestartet (Disponent)
- 09:12 30.11.: Berichtigung: Startsperre 09:00 (Werkzeug, Arbeitsplaner, Figur, Arbeitsplaner, Welt) war ein Fehllauf mit veralteter Liste, nicht gestartet, die Zeile wurde von Hand entfernt (Disponent)
- 08:55 30.11.: Startsperre 08:55 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2112 Otto)
- 08:03 30.11.: Startsperre 08:03 Start Sokrates (selbst): Notfall-Neustart auf Wunsch Sokrates 07:40 und 07:59 (424 Tsd., Übergabe 5df47e76a); lauf.py --start gibt wegen „Sokrates läuft schon“ (2049) keine START-Zeile; Disponent startet mit dem Starttext der WEITER-Zeile von lauf.py und dem Auftrag von Sokrates; Sitzung …5gkH beendet Sokrates selbst (nicht vom Disponenten archiviert, 2063).
- 04:42 30.11.: Morgen 1643: Technik 2024 nach zwei Neustarts in der Nacht angehalten, Ursache ansehen (lauf.py)
- 00:10 30.11.: Morgen 1643: Arbeitsplaner 1709 nach zwei Neustarts in der Nacht angehalten, Ursache ansehen (lauf.py)
- 00:06 30.11.: Startsperre 00:06 Start Disponent (lauf.py)
- 00:07 30.11.: Marke Archiv session_01Hmoj76Gsx9cVvCkKHj3Kp5 (lauf.py)
- 00:07 30.11.: Marke Archiv session_01Hmoj79E9peq2Q5veUi13AR (lauf.py)
- 00:07 30.11.: Marke Archiv session_01Hmoj75Q3nWuCeoVCEF134G (lauf.py)
- 00:07 30.11.: Marke Ohne-Rolle session_01Hmoj76enpNeecjWh5EvEci (lauf.py)
- 00:07 30.11.: Marke Ohne-Rolle session_01Hmoj79CNAhzcgjPgp7djfF (lauf.py)
- 00:07 30.11.: Marke Freigabe session_01Hmoj76Qy7qJABKMn6Hx44M 2026-11-29T22:07 (lauf.py)
- 00:07 30.11.: Marke Freigabe session_01Hmoj79JX1LU76BZrQw4ueY 2026-11-29T22:07 (lauf.py)
- 00:07 30.11.: Marke Freigabe session_01Hmoj79E9peq2Q5veUi13AR 2026-11-29T19:11 (lauf.py)
- 00:10 30.11.: Marke Archiv session_01Hmoj769yxrrrGMRyiurFvT (lauf.py)
- 00:10 30.11.: Marke Archiv session_01Hmoj79JX1LU76BZrQw4ueY (lauf.py)
- 00:10 30.11.: Marke Archiv session_01Hmoj76Qy7qJABKMn6Hx44M (lauf.py)
- 00:15 30.11.: Marke Mehrfach Arbeitsplaner (lauf.py)
- 01:10 30.11.: Startsperre 01:10 Start Kampf, Figur, Technik (lauf.py, Kampf 2071 Frieda, Figur 1570 Gustav, Technik 1270.7 Heike)
- 01:10 30.11.: Marke Archiv session_01Hmoj78W5FpnRfve5Rq8Yiu (lauf.py)
- 01:10 30.11.: Marke Archiv-Warnung session_01Hmoj76Gsx9cVvCkKHj3Kp5 (lauf.py)
- 01:10 30.11.: Marke Archiv session_01Hmoj79xCuKT73yh8U1LWh1 (lauf.py)
- 01:10 30.11.: Marke Archiv-Warnung session_01Hmoj76Qy7qJABKMn6Hx44M (lauf.py)
- 01:10 30.11.: Marke Archiv-Warnung session_01Hmoj769yxrrrGMRyiurFvT (lauf.py)
- 01:10 30.11.: Marke Freigabe session_01Hmoj7876e8XC4ycgKSiaK1 2026-11-29T23:36 (lauf.py)
- 01:10 30.11.: Marke Start-fehlt Figur 30.11.-00:10 (lauf.py)
- 01:10 30.11.: Marke Archiv session_01Hmoj79ZxguTKJWdGQF2XCU (lauf.py)
- 01:10 30.11.: Marke Archiv session_01Hmoj76npXESEkEHvuNyDZz (lauf.py)
- 01:13 30.11.: Startsperre 01:13 Start Werkzeug (lauf.py, Werkzeug 1520 Ingo)
- 01:49 30.11.: Startsperre 01:49 Start Werkzeug (lauf.py, Werkzeug 1387 Hugo)
- 01:49 30.11.: Marke Stellungnahme Sokrates 30.11. (lauf.py)
- 01:49 30.11.: Marke Mehrfach Kampf (lauf.py)
- 01:49 30.11.: Marke Start-fehlt Werkzeug 30.11.-01:13 (lauf.py)
- 02:09 30.11.: Startsperre 02:09 Start Sokrates (lauf.py, 2071)
- 02:09 30.11.: Marke Freigabe session_01Hmoj75gAtSFDWCifYV9Pkb 2026-11-30T00:54 (lauf.py)
- 02:09 30.11.: Marke Freigabe session_01Hmoj76VSzsRb7kuaP7p6xt 2026-11-30T00:52 (lauf.py)
- 02:09 30.11.: Marke Archiv session_01Hmoj79gS8YqQ6yZFFMqKpE (lauf.py)
- 02:19 30.11.: Startsperre 02:19 Start Werkzeug (lauf.py, Werkzeug 1642 Jonas)
- 02:24 30.11.: Marke Mehrfach Werkzeug (lauf.py)
- 04:34 30.11.: Startsperre 04:34 Start Kampf, Figur, Technik, Werkzeug (lauf.py, Kampf 1589.6 Nora, Figur 2024 Olga, Technik 1270.7 Paula, Werkzeug 1642 Rudi)
- 04:34 30.11.: Marke Archiv session_01Hmoj78hS8eivjkCYLRT2h2 (lauf.py)
- 04:34 30.11.: Marke Archiv session_01Hmoj77HAqcKtzpJqgovnzH (lauf.py)
- 04:34 30.11.: Marke Archiv session_01Hmoj768xi1z2fZEi78warz (lauf.py)
- 04:34 30.11.: Marke Freigabe session_01Hmoj75gAtSFDWCifYV9Pkb 2026-11-30T01:32 (lauf.py)
- 04:34 30.11.: Marke Freigabe session_01Hmoj767Uf5x4X8Wp2j5gkH 2026-11-30T01:45 (lauf.py)
- 04:34 30.11.: Marke Archiv session_01Hmoj75gAtSFDWCifYV9Pkb (lauf.py)
- 04:34 30.11.: Marke Archiv session_01Hmoj76VSzsRb7kuaP7p6xt (lauf.py)
- 04:34 30.11.: Marke Archiv session_01Hmoj7773PimuJSW1acasJn (lauf.py)
- 04:35 30.11.: Marke Hängt session_01Hmoj77HAqcKtzpJqgovnzH 2026-11-30T01:34 (lauf.py)
- 04:42 30.11.: Startsperre 04:42 Start Kampf, Figur, Werkzeug, Arbeitsplaner, Welt (lauf.py, Kampf 1589.6 Nora, Figur 2029 Olga, Werkzeug 1642 Paula, Arbeitsplaner 1977 Rudi, Welt 1998 Sabine)
- 04:42 30.11.: Marke Start-fehlt Figur 30.11.-04:34 (lauf.py)
- 04:42 30.11.: Marke Start-fehlt Kampf 30.11.-04:34 (lauf.py)
- 04:42 30.11.: Marke Start-fehlt Technik 30.11.-04:34 (lauf.py)
- 04:42 30.11.: Marke Start-fehlt Werkzeug 30.11.-04:34 (lauf.py)
- 05:30 30.11.: Startsperre 05:30 Start Kampf, Figur, Werkzeug, Arbeitsplaner, Welt (lauf.py, Kampf 1708 Olga, Figur 2029 Paula, Werkzeug 2082 Rudi, Arbeitsplaner 1977 Sabine, Welt 1998 Tanja)
- 05:30 30.11.: Marke Ohne-Rolle session_01Hmoj78mmpDD8NfGFaM1KKe (lauf.py)
- 05:30 30.11.: Marke Freigabe session_01Hmoj767Uf5x4X8Wp2j5gkH 2026-11-30T03:49 (lauf.py)
- 05:30 30.11.: Marke Start-fehlt Arbeitsplaner 30.11.-04:42 (lauf.py)
- 05:30 30.11.: Marke Start-fehlt Figur 30.11.-04:42 (lauf.py)
- 05:30 30.11.: Marke Start-fehlt Kampf 30.11.-04:42 (lauf.py)
- 05:30 30.11.: Marke Start-fehlt Welt 30.11.-04:42 (lauf.py)
- 05:30 30.11.: Marke Start-fehlt Werkzeug 30.11.-04:42 (lauf.py)
- 06:26 30.11.: Startsperre 06:26 Start Figur, Werkzeug, Arbeitsplaner, Welt (lauf.py, Figur 2031 Sabine, Werkzeug 2082 Sven, Arbeitsplaner 1977 Tanja, Welt 1998 Ulla)
- 06:26 30.11.: Marke Archiv session_01Hmoj79zwcVuSXoBSBDGQHA (lauf.py)
- 06:26 30.11.: Marke Start-fehlt Arbeitsplaner 30.11.-05:30 (lauf.py)
- 06:26 30.11.: Marke Start-fehlt Figur 30.11.-05:30 (lauf.py)
- 06:26 30.11.: Marke Start-fehlt Welt 30.11.-05:30 (lauf.py)
- 06:26 30.11.: Marke Start-fehlt Werkzeug 30.11.-05:30 (lauf.py)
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
- 08:00 30.11.: Startsperre 08:00 Start Wochenzählung (lauf.py, 2104)
- 08:03 30.11.: Startsperre 08:03 Start Sokrates (selbst, Alter Ego; 444 Tsd., Übergabe 5df47e76a)
- 08:04 30.11.: Startsperre 08:04 Start Werkzeug, Arbeitsplaner, Welt (lauf.py, Werkzeug 2080 Anna, Arbeitsplaner 1676 Benno, Welt 1998 Doris)
- 08:10 30.11.: Startsperre 08:10 Start Arbeitsplaner, Wochenzählung, Welt (lauf.py, Arbeitsplaner 2097 Axel, Wochenzählung 2104, Welt 1998 Britta)
- 08:11 30.11.: Startsperre 08:11 Start Wochenzählung (lauf.py, 2104)
- 08:24 30.11.: Startsperre 08:24 Start Disponent (lauf.py, 2078)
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
- 09:23 30.11.: Startsperre 09:23 Start Disponent (lauf.py, 2078)
- 09:26 30.11.: Startsperre 09:26 Start Figur (lauf.py, Figur 2091 Ute)
- 10:04 30.11.: Startsperre 10:04 Start Arbeitsplaner, Figur, Figur, Arbeitsplaner (lauf.py, Arbeitsplaner 2115 Volker, Figur 1694 Wanda, Figur 2032 Zita, Arbeitsplaner 2071 Axel)
- 10:25 30.11.: Startsperre 10:25 Start Sokrates (selbst, Alter Ego; 397 Tsd., Übergabe b85134088f)
- 11:04 30.11.: Startsperre 11:04 Start Werkzeug, Kampf, Arbeitsplaner, Figur, Figur, Figur, Arbeitsplaner, Sokrates (lauf.py, Werkzeug 2112 Erna, Kampf 2071 Gerda, Arbeitsplaner 1709 Georg, Figur 2034 Heike, Figur 2045 Ida, Figur 2086 Jana, Arbeitsplaner 2121 Knut, Sokrates 2032)
- 11:47 30.11.: Startsperre 11:47 Start Werkzeug, Kampf, Arbeitsplaner, Figur, Figur, Figur, Arbeitsplaner (lauf.py, Werkzeug 2112 Marta, Kampf 2071 Nora, Arbeitsplaner 1709 Oskar, Figur 2034 Paula, Figur 2045 Sabine, Figur 2091 Silke, Arbeitsplaner 2114 Timo)
- 11:48 30.11.: Startsperre 11:48 Start Figur, Figur (lauf.py, Figur 2091 Marta, Figur 2099 Nora)
- 11:55 30.11.: Startsperre 11:55 Start Technik (lauf.py, Technik 2097 Margit)
- 12:04 30.11.: Startsperre 12:04 Start Figur, Figur, Arbeitsplaner, Werkzeug (lauf.py, Figur 1694 Sabine, Figur 2086 Silke, Arbeitsplaner 1728 Timo, Werkzeug 2112 Ute)
- 12:06 30.11.: Startsperre 12:06 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2126 Walter)
- 12:25 30.11.: Startsperre 12:25 Start Sokrates (selbst): Neustart durch Alter Ego auf Wunsch Sokrates 12:26 (389 Tsd., Übergabe 071af7e5f)
- 12:36 30.11.: Startsperre 12:36 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2123 Zoltan)
- 12:41 30.11.: Startsperre 12:41 Start Werkzeug (lauf.py, Werkzeug 2123 Greta)
- 13:04 30.11.: Startsperre 13:04 Start Arbeitsplaner, Figur, Figur, Figur, Technik, Arbeitsplaner (lauf.py, Arbeitsplaner 1709 Werner, Figur 2086 Hanna, Figur 2121 Ilse, Figur 2126 Jutta, Technik 2024 Karla, Arbeitsplaner 2127 Dennis)
- 13:06 30.11.: Startsperre 13:06 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1694 Markus)
- 13:07 30.11.: Startsperre 13:07 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1694 Norbert)
- 13:24 30.11.: Startsperre 13:24 Start Disponent (lauf.py)
- 13:24 30.11.: Startsperre 13:24 Start Disponent (lauf.py)
- 13:27 30.11.: Startsperre 13:27 Start Figur, Figur, Figur, Technik, Technik, Arbeitsplaner (lauf.py, Figur 2086 Hanna, Figur 2091 Ilse, Figur 2121 Karla, Technik 2127 Katja, Technik 2024 Lena, Arbeitsplaner 2129 Ingolf)
- 14:05 30.11.: Startsperre 14:05 Start Arbeitsplaner, Technik, Werkzeug, Werkzeug, Arbeitsplaner (lauf.py, Arbeitsplaner 1709 Jens, Technik 2127 Lotte, Werkzeug 2129 Nadine, Werkzeug 2075 Oda, Arbeitsplaner 1773 Niklas)
- 14:21 30.11.: Startsperre 14:21 Start Figur (lauf.py, Figur 2126 Petra)
- 14:41 30.11.: Startsperre 14:41 Start Prüfer (lauf.py, Prüfer 2129 Fritz)
- 14:57 30.11.: Startsperre 14:57 Start Arbeitsplaner, Figur, Figur, Technik, Technik, Arbeitsplaner, Sokrates (lauf.py, Arbeitsplaner 1709 Niklas, Figur 2029 Paula, Figur 2125 Silke, Technik 2124 Tanja, Technik 2127 Thea, Arbeitsplaner 2131 Timo, Sokrates 2051)
- 15:03 30.11.: Startsperre 15:03 Start Sokrates (selbst): Neustart durch Alter Ego auf Wunsch Sokrates 15:04 (~360 Tsd., Übergabe a93e303387)
- 15:21 30.11.: Startsperre 15:21 Start Figur, Werkzeug, Werkzeug, Arbeitsplaner (lauf.py, Figur 2099 Lotte, Werkzeug 2058 Viola, Werkzeug 2111, Arbeitsplaner 1720 Alfred)
- 15:24 30.11.: Startsperre 15:24 Start Prüfer (lauf.py, Prüfer 2129 Peter)
- 15:39 30.11.: Startsperre 15:39 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2072 Bodo)
- 16:05 30.11.: Startsperre 16:05 Start Figur, Technik, Technik, Arbeitsplaner (lauf.py, Figur 2131 Zita, Technik 1720 Fenja, Technik 2124 Olga, Arbeitsplaner 2073 Clemens)
- 16:08 30.11.: Startsperre 16:08 Start Disponent (lauf.py)
- 16:12 30.11.: Startsperre 16:12 Start Prüfer (lauf.py, Prüfer Wolfgang)
- 16:12 30.11.: Startsperre 16:12 Start Technik, Werkzeug, Arbeitsplaner (lauf.py, Technik 2127, Werkzeug 2058, Arbeitsplaner 1773 Jens)
- 16:20 30.11.: Startsperre 16:20 Start Figur, Arbeitsplaner (lauf.py, Figur 2125, Arbeitsplaner 2135 Jens)
- 16:28 30.11.: Startsperre 16:28 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2098 Günter)
- 17:04 30.11.: Startsperre 17:04 Start Kampf, Kampf, Arbeitsplaner, Arbeitsplaner (lauf.py, Kampf 2064, Kampf 709, Arbeitsplaner 1709 Heiko, Arbeitsplaner 2135 Jürgen)
- 17:23 30.11.: Startsperre 17:23 Start Kampf, Arbeitsplaner (lauf.py, Kampf 1589.6 Jana, Arbeitsplaner 2136 Frank)
- 18:04 30.11.: Startsperre 18:04 Start Kampf, Kampf, Prüfer, Arbeitsplaner (lauf.py, Kampf 2064 Jana, Kampf 1589.6, Prüfer 1720 Florian, Arbeitsplaner 2140 Georg)
- 18:23 30.11.: Startsperre 18:23 Start Sokrates (selbst): Neustart durch Alter Ego (359 Tsd., Übergabe 7f1c1306da)
- 18:27 30.11.: Startsperre 18:27 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1774 Dirk)
- 18:29 30.11.: Startsperre 18:29 Start Kampf, Arbeitsplaner (lauf.py, Kampf 2064 Carla, Arbeitsplaner 1794 Emil)
- 18:30 30.11.: Startsperre 18:30 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1937 Christoph)
- 18:37 30.11.: Startsperre 18:37 Start Figur (lauf.py, Figur 2024 Rita)

# Betrieb (Ford)

Fords Vorrat (`ROLLE-BETRIEB.md`). Oben Zähler, Stellung und Kennungen; darunter Eingang; unten Protokoll. Aufgeräumt 23.11., 08:46 (1688): was seit dem Umschalten 22.11., 16:17 nicht mehr gilt, steht in Git (`git log -p docs/ARBEIT-BETRIEB.md`, Stand vorher 2c67215a4). Befristetes nur als „Zu <Nr>, bis erledigt, streicht: <Rolle>“.

**Nie archivieren:** (keine; Sokrates …777MV8Hv8ps2Js5voW freigegeben, Chef 18.11., 08:45)

Jede Startnachricht für Figur, Bild oder Film: „`LISTE-HANDWERK-FIGUR-PRUEFBILD.md` vor dem Lauf lesen und das Bild danach dagegen prüfen“ (1625, Sokrates 07:20).

**Nächste freie Vorgangsnummer: 2185** (zuletzt 2184 Kampf 02.12. 08:35:03 e071) (wer einen Vorgang anlegt, zählt hier hoch, trägt ihn in `LISTE-VORGAENGE.md` mit Bereich und Klasse ein, pusht und nennt dann die Nummer)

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

- 16:37 01.12.: ÜBERGABE Disponent …3tj (339 Tsd., Disponent 16:36) → Nachfolger startet der Disponent selbst (lauf.py --start Disponent). Stand: Werkzeug-Stopp bis Testbuild Kampf (Chef 14:48), Reihe Sokrates (Chef 👍 15:01): 709, 2170, 2154, 2163, 1589.6, 2024, höchstens 2 Fachkräfte, Starts nur nach dieser Reihe (lauf.py-Startvorschläge nicht beachten, nur Archivieren/Buchen/Zählen), jeder Start mit Protokollzeile. Läuft: Paula 709 (…qz9Tcs), Ulrike 2154 (…KoyJak), Wache …UDp5UW, Sokrates …7LF8RUiwhfTpTS6KR (225 Tsd.). Wartet: 2170 Stufe 2 (Auftrag steht, Tilda archiviert, Kosten Tilda/Moritz/Kurt/Jonas noch buchen: lauf.py BUCHE), Fachkraft Kampf auf 2170 beim nächsten freien Platz. 1588 und 2170 Stufe 1: Prüfer-Ja, gehen mit Testbuild Kampf. Uhr trig_012tisDECpssiacFnRRQgMGc an mir: Nachfolger legt neue an (create_trigger „Disponent-Lauf“, stündlich), schaltet diese ab, bucht meine Kosten (lauf.py --kosten Betrieb 7,4 …3tj) und archiviert mich. Fehlende Vorgänge: 2172 Sammelvorgang Werkzeug (ruht), lauf.py-Phantom-Sperren bei nicht ausgeführten Vorschlägen: bei jedem Takt --ohne für jede Nummer außerhalb der Reihe.
- 16:06 01.12.: Start Arbeitsplaner 2170 Stufe 2 Tilda und Kampf 2154 Ulrike (Handstart nach Sokrates 16:05 und Reihe Chef 👍 15:01; lauf.py-Vorschläge nicht beachtet)
- 15:48 01.12.: Start Kampf 709 Paula (Handstart nach Sokrates 15:46/15:50 und Chef 👍 15:01: Reihe 709, 2170, 2154, 2163, 1589.6, 2024; lauf.py-Vorschläge nicht beachtet)
- 14:56 01.12.: Notstart Kampf 2170 Arne (Phantom-Startsperren Kampf 14:55 und Werkzeug 14:50 für nicht ausgeführte, veraltete Vorschläge 1588/2169/2103; Sokrates 14:55 „2170 startbar“, 14:39 Notstart bei Phantom erlaubt, Chef 10:58)
- 14:39 01.12.: Notstart Kampf 2166 Sabine (Phantom-Startsperre Werkzeug 14:36 für erledigten Vorgang 2168, Fund 2172; Sokrates 14:39, Chef 10:58)
- 11:08 01.12.: Notstart Kampf 2157 Ulla (Phantom-Startsperre Ruth 10:57, Sokrates 11:07, Chef 10:58)
- 07:59 01.12.: ÜBERGABE Disponent …nZkbke (240 Tsd., Disponent 07:58) → Nachfolger startet der Disponent selbst (lauf.py --start Disponent). Stand: Sokrates-Reihe 07:30/07:40: höchstens 2 Fachkräfte, bis Chefwort zur Tageshöchstzahl (Telegram 07:39) keine Starts, 1607 nicht starten (Schritt 7), 2154 startbar wartet auf Chefwort. Laufen: Lena 709 (…8CbdXt?), Oda 2157 (session_01Hmoj77unjveoZsTjGWf859, meldet Neustart a515729f3a: ihren Nachfolger „Oda – 2157: glut2.py Nachzug, Messung und Fragen“ als Ersatz, nicht zusätzlich, starten; Sokrates vorher kurz fragen), Planer Ingo (1607, beendet), Peter (2156), Bettina 1588 (ohne Auto, nicht ersetzen), Tagesbericht. Lauf.py braucht echte Sitzungsliste (list_sessions mine, nicht meine /tmp/s.txt, die ist veraltet), Takt: Uhr trig_018H6vi6Tot9iPJbhkEgbEa6 an den Nachfolger (Alter Ego bitten), dann mich archivieren (--kosten Betrieb).
- 12:05 01.12.: ÜBERGABE Disponent …Yyb (322 Tsd., Disponent 12:04) → Nachfolger startet der Disponent selbst (lauf.py --start Disponent). Stand: höchstens 2 Fachkräfte zugleich (Chef 08:04), zwei Plätze immer voll (Chef 10:58). Läuft: Sabine Werkzeug 2168 (…cFtrbk), Sabine Kampf 2166 Schritt 2 (…w4ndmR), Prüfer Volker (…s7crnu, 1588-Ü7 Film), Wache …79dvKb, Sokrates …XXqj34. Reihe freie Plätze (Sokrates): 2170 Stufe 1, 2068, 709 Schritt 2; 2157 und 1588 gebaut, warten Testbuild Kampf (keine Testbitte einzeln); 1607 ruht bis Testbuild; 2154, 1709, 2114 nicht starten (lauf.py schlägt sie vor: bei jedem Takt `--ohne 2154:"nicht in der Reihe" --ohne 1709:"nicht starten" --ohne 2114:"nicht in der Reihe"`, sonst Phantom-Startsperre 20 Min., Handstart sonst Notstart-Grund „Phantom-Startsperre (Chef 10:58)“ bis 2168 gebaut). Handstart: `lauf.py --start ROLLE NR "Nachricht" SEITE`, Startblock aus der Ausgabe in create_session, Startsperre selbst in dieses Protokoll schreiben und pushen; Seite immer frisch holen (alte Seite zeigt archivierte als laufend). Alter Ego gibt es nicht mehr (Chef 10:44): Stundenrunde von Hand (Token Disponent und Sokrates, Hänger, offene Zeilen ohne Halter, Funde an Sokrates) bis 2167. Uhr trig_01Lx4hiBdMRkZE1bDEwnsWhP an mir: Nachfolger legt neue an, schaltet diese ab, bucht meine Kosten (lauf.py --kosten Betrieb 6,3 …Yyb) und archiviert mich.
- 07:31 01.12.: Startsperre 07:31 Start Arbeitsplaner, Kampf, Kampf, Kampf, Kampf, Kampf, Kampf, Arbeitsplaner, Tagesbericht (lauf.py, Arbeitsplaner 1607 Ingo, Kampf 2154 Jana, Kampf 2065 Karla, Kampf 709 Lena, Kampf 2077 Marta, Kampf 2147 Nora, Kampf 2157 Oda, Arbeitsplaner 2156 Peter, Tagesbericht 448)
- 08:02 01.12.: Startsperre 08:02 Start Kampf, Kampf, Kampf, Arbeitsplaner, Figur, Arbeitsplaner, Prüfer (lauf.py, Kampf 2154 Frieda, Kampf 2077 Gerda, Kampf 1607 Heike, Arbeitsplaner 1709 Ivo, Figur 1694 Jutta, Arbeitsplaner 2114 Knut, Prüfer 2065 Lutz)
- 10:24 01.12.: Startsperre 10:24 Start Alter Ego, Kampf (lauf.py, Alter Ego Neustart Chef 10:23, Kampf 2157 Fenja)
- 10:36 01.12.: Startsperre 10:36 Start Kampf, Arbeitsplaner (lauf.py, Kampf 2154 Margit, Arbeitsplaner 1709 Nils)
- 10:52 01.12.: Startsperre 10:52 Start Wache (lauf.py)
- 10:57 01.12.: Startsperre 10:57 Start Kampf (lauf.py, Kampf 2166 Ruth)
- 11:03 01.12.: Startsperre 11:03 Start Arbeitsplaner, Arbeitsplaner (lauf.py, Arbeitsplaner 2157 Lutz, Arbeitsplaner 1794 Moritz)
- 11:43 01.12.: Startsperre 11:43 Start Arbeitsplaner, Kampf, Kampf, Arbeitsplaner (lauf.py, Arbeitsplaner 2157 Moritz, Kampf 709 Nadine, Kampf 2077 Olga, Arbeitsplaner 1794 Pit)
- 11:45 01.12.: Startsperre 11:45 Start Werkzeug, Kampf (lauf.py, Werkzeug 2168 Sabine, Kampf 2166 Sabine)
- 12:04 01.12.: Startsperre 12:04 Start Disponent (lauf.py, Nachfolger …3tj)
- 12:07 01.12.: Startsperre 12:07 Start Arbeitsplaner, Kampf, Kampf, Arbeitsplaner (lauf.py, Arbeitsplaner 2168 Hugo, Kampf 709 Ida, Kampf 1588 Jutta, Arbeitsplaner 2166 Knut)
- 12:35 01.12.: Startsperre 12:35 Start Arbeitsplaner, Kampf, Kampf, Arbeitsplaner, Sokrates (lauf.py, Arbeitsplaner 2168 Hugo, Kampf 709 Ida, Kampf 1588 Jutta, Arbeitsplaner 2166 Knut, Sokrates 2157)
- 12:35 01.12.: Marke Nachhalten 01.12. (lauf.py)
- 12:35 01.12.: Marke Archiv session_01Hmoj768JmV63ZbZ7bb4Yyb (lauf.py)
- 12:35 01.12.: Marke Start-fehlt Alter 01.12.-10:24 (lauf.py)
- 12:35 01.12.: Marke Start-fehlt Arbeitsplaner 01.12.-12:07 (lauf.py)
- 12:35 01.12.: Marke Start-fehlt Kampf 01.12.-12:07 (lauf.py)
- 12:35 01.12.: Marke Archiv session_01Hmoj78E9JW9gp7mew4ndmR (lauf.py)
- 12:35 01.12.: Marke Archiv session_01Hmoj787YBJH6fpWGXXqj34 (lauf.py)
- 13:23 01.12.: Startsperre 13:23 Start Werkzeug, Arbeitsplaner, Prüfer, Arbeitsplaner (lauf.py, Werkzeug 2168 Katja, Arbeitsplaner 2169 Klaus, Prüfer 2166 Lutz, Arbeitsplaner 1794 Moritz)
- 13:23 01.12.: Marke Archiv session_01Hmoj78CSMg7EPoocroiZG4 (lauf.py)
- 13:23 01.12.: Marke Archiv-Warnung session_01Hmoj78E9JW9gp7mew4ndmR (lauf.py)
- 13:23 01.12.: Marke Archiv session_01Hmoj783h1KBTpoKks7crnu (lauf.py)
- 13:23 01.12.: Marke Archiv session_01Hmoj79fVpcfQnFRQcFtrbk (lauf.py)
- 13:23 01.12.: Marke Archiv session_01Hmoj76ygsqn9JBMHoBuoXi (lauf.py)
- 13:23 01.12.: Marke Archiv session_01Hmoj76NHPXaKcUsyG4L3Wg (lauf.py)
- 13:35 01.12.: Startsperre 13:35 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1937 Jonas)
- 13:40 01.12.: Startsperre 13:40 Start Prüfer (lauf.py, Prüfer 2168 Lars)
- 14:11 01.12.: Startsperre 14:11 Start Arbeitsplaner, Arbeitsplaner, Sokrates (lauf.py, Arbeitsplaner 2169 Jens, Arbeitsplaner 2090 Kurt, Sokrates 2157)
- 14:11 01.12.: Marke Archiv session_01Hmoj78yXWBGTSSkhh39Yx1 (lauf.py)
- 14:11 01.12.: Marke Archiv session_01Hmoj77LF8RUiwhfTpTS6KR (lauf.py)
- 14:13 01.12.: Startsperre 14:13 Start Kampf, Arbeitsplaner (lauf.py, Kampf 1588 Lotte, Arbeitsplaner 2101 Lothar)
- 14:36 01.12.: Startsperre 14:36 Start Werkzeug, Prüfer, Arbeitsplaner, Sokrates (lauf.py, Werkzeug 2168 Margit, Prüfer 2166 Markus, Arbeitsplaner 2102 Michael, Sokrates 2157)
- 14:36 01.12.: Marke Archiv session_01Hmoj77GVAmDzQ5KxpQAmCj (lauf.py)
- 14:36 01.12.: Marke Archiv session_01Hmoj78kMF1RvH5PhhZm5qJ (lauf.py)
- 14:36 01.12.: Marke Archiv session_01Hmoj76P42FzxN72RropcA4 (lauf.py)
- 14:37 01.12.: Startsperre 14:37 Start Sokrates (lauf.py, 2157)
- 14:50 01.12.: Startsperre 14:50 Start Werkzeug, Arbeitsplaner, Arbeitsplaner (lauf.py, Werkzeug 2168 Margit, Arbeitsplaner 2169 Markus, Arbeitsplaner 2102 Nils)
- 14:50 01.12.: Marke Ohne-Rolle session_01Hmoj7A94mgRNxDo9rjuu5w (lauf.py)
- 14:50 01.12.: Marke Mehrfach Prüfer (lauf.py)
- 14:50 01.12.: Marke Start-fehlt Arbeitsplaner 01.12.-14:36 (lauf.py)
- 14:50 01.12.: Marke Start-fehlt Werkzeug 01.12.-14:36 (lauf.py)
- 14:55 01.12.: Startsperre 14:55 Start Arbeitsplaner, Kampf, Arbeitsplaner (lauf.py, Arbeitsplaner 2169 Markus, Kampf 1588 Margit, Arbeitsplaner 2103 Nils)
- 14:55 01.12.: Marke Start-fehlt Arbeitsplaner 01.12.-14:50 (lauf.py)
- 14:55 01.12.: Marke Start-fehlt Werkzeug 01.12.-14:50 (lauf.py)
- 15:35 01.12.: Startsperre 15:35 Start Arbeitsplaner, Prüfer, Kampf, Arbeitsplaner, Sokrates (lauf.py, Arbeitsplaner 2169 Markus, Prüfer 2166 Michael, Kampf 709 Nadine, Arbeitsplaner 2105 Otto, Sokrates 2157)
- 15:35 01.12.: Marke Archiv session_01Hmoj78mWhifsUMFee3M7c7 (lauf.py)
- 15:35 01.12.: Marke Start-fehlt Arbeitsplaner 01.12.-14:55 (lauf.py)
- 15:36 01.12.: Startsperre 15:36 Start Sokrates (lauf.py, 2157)
- 16:35 01.12.: Startsperre 16:35 Start Arbeitsplaner, Arbeitsplaner (lauf.py, Arbeitsplaner 2169 Markus, Arbeitsplaner 2106 Michael)
- 16:35 01.12.: Marke Ohne-Rolle session_01Hmoj77Td8r3icaq6KoyJak (lauf.py)
- 10:03 01.12.: Startsperre 10:03 Start Kampf, Arbeitsplaner, Arbeitsplaner, Prüfer (lauf.py, Kampf 2154 Nadine, Arbeitsplaner 1709 Otto, Arbeitsplaner 2114 Pit, Prüfer 2157 Rudi)
- 10:25 01.12.: Startsperre 10:25 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2157 Erik)
- 09:03 01.12.: Startsperre 09:03 Start Kampf, Kampf, Arbeitsplaner, Arbeitsplaner, Prüfer (lauf.py, Kampf 2154 Margit, Kampf 709 Nadine, Arbeitsplaner 1709 Otto, Arbeitsplaner 2114 Pit, Prüfer 2065 Rudi)
- 09:05 01.12.: Startsperre 09:05 Start Kampf (lauf.py, Kampf 2157 Rita)
- 09:06 01.12.: Startsperre 09:06 Start Prüfer, Arbeitsplaner (lauf.py, Prüfer 1588 Sven, Arbeitsplaner 709 Sven)
- 09:27 01.12.: Startsperre 09:27 Start Kampf, Arbeitsplaner, Sokrates (lauf.py, Kampf 2154 Margit, Arbeitsplaner 1709 Nils, Sokrates 2157)
- 09:30 01.12.: Startsperre 09:30 Start Kampf (lauf.py, Kampf 1588 Wiebke)
- 08:04 01.12.: Startsperre 08:04 Start Kampf (lauf.py, Kampf 2157 Doris, Ersatz für Oda, Sokrates 08:03)
- 06:25 01.12.: Startsperre 06:25 Start Kampf (lauf.py, Kampf 2065 Petra, Sokrates mit Vollmacht Chef 06:02, session_01Hmoj78Jdw4Ph7kDQV1nRKy)
- 16:41 01.12.: Disponent-Nachfolger …9zpLRA übernommen (Uhr trig_013RwTUdeHdLWE4GJ4UUjBaH, alte aus, Vorgänger …3tj archiviert, 7,4 $ gebucht). Startvorschläge 16:40 (Kampf 1588, Arbeitsplaner 1709 und 2114) NICHT ausgeführt, nicht in Sokrates' Reihe: keine Startsperre.
- 16:42 01.12.: Start Arbeitsplaner Benno 2170 Stufe 2 (session_01Hmoj78kh5VG3y4JBKMsjMi), Reihe Sokrates 16:43. Paula 709 (…qz9Tcs, 302 Tsd.) Archivieren vom Auto-Prüfer verweigert, Chef muss freigeben; Kosten Tilda/Moritz/Kurt/Jonas offen (lauf.py BUCHE).
- 16:43 01.12.: Phantom-Startsperre 16:42 (Kampf 1588, Arbeitsplaner 1709, 2114) von lauf.py: nicht gestartet, ungültig.
- 17:40 01.12.: Phantom-Startsperre 17:39 (Kampf 709, Arbeitsplaner 1709/2114, Sokrates) von lauf.py: nichts gestartet, ungültig. Platz 2 belegt durch Paula 709 (wartet auf Chef, Archivieren vom Prüfer verweigert); 2170-Ü9 Fachkraft Kampf wartet auf freien Platz. Benno 2170 (Auftrag stand schon 16:08) archiviert.
- 19:06 01.12.: Start Kampf Silke 709 (session_01Hmoj785iHoTqc8zgabeBsh) nach Sokrates 19:06 und Chef 👍 17:16 (Nachricht 5307); Paula …qz9Tcs von Sokrates archiviert und gebucht. Vor 2163. Platz 2: Ulrike 2154 (idle, Frage an Sokrates).
- 20:32 01.12.: Start Kampf Tanja 2170 Stufe 2 (session_01Hmoj79nVG7c1x7ZY4EV4PU), Deckel 30 $ (Sokrates 20:33); Ulrike 2154 archiviert, 5,09 $ gebucht. Platz 1 Silke 709. 2154 danach auf nächsten freien Platz (Entscheid 20:33).
- 21:08 01.12.: Notstart Kampf 2174 Ute (Sperrprüfung erkennt Zeile 2174 nicht, Fund für 2172; Sokrates 21:12, Chef 21:04 „Ja, so machen wir das.“). Tanja 2170 archiviert, 4,98 $ gebucht. Silke 709 offen, wartet auf Chef (10,42 $).
- 21:42 01.12.: Startsperre 21:42 Start Sokrates (selbst; Nachfolger auf Wort Sokrates 21:43, Übergabe gedaechtnis.md 16bba27c8c, Vorgänger …7LF8RUiwhfTpTS6KR 341 Tsd.). Silke 709 (…bsh) archiviert, 10,43 $ auf 709 gebucht; 709 ruht bis nach Testbuild Kampf (A, Chef 👍 21:10, Nachricht 5309).
- 21:54 01.12.: Startsperre 21:54 Start Technik (lauf.py, Technik 1720 Tanja; Sokrates 21:54, Chef 21:53 „Laufen 2 Fachkräfte.“)
- 22:28 01.12.: Notstart Technik B303 Tobias (Sperrprüfung erkennt B-Nummern ohne Liste nicht, Fund für 2172; Sokrates 22:27 „Build-Auftrag B<n> an Technik, Platz Utes“). Startsperre 22:28 Start Technik (selbst). Ute 2174 archiviert, 10,43 $ gebucht; Ingolf Prüfer-Ja 2174 22:27.
- 22:45 01.12.: Nachtplan Sokrates (Chef 22:43, Archiv d9abf00376): höchstens 2 Plätze, durchgehend besetzt. Platz 1: Tobias B303, danach 2170 Stufe 2 (Deckel 30 $), danach 2154 (Deckel 15 $), beide auf claude/kampf-testbuild b437152120, Prüfer je danach, nichts nach main. Platz 2: Tanja 1720, danach 1694 (Chef 13:34, Deckel 30 $). 709 wartet auf den Morgen. Starts Modus Auto, Notstart wenn Sperrprüfung Zeile nicht kennt.
- 22:46 01.12.: Ergänzung Nachtplan (Chef 22:44): hängt ein Kampfvorgang, Platz sofort mit nächstem startbaren Muss außerhalb Kampf füllen: Figuren 1621, 1649, 1657, 1676 (nach 1694, Griff zuerst), Technik 1270.6. Kein Platz leer, Werkzeug-Stopp bleibt.
- 23:42 01.12.: Notstart Kampf 2174 Ulf (Nachbesserung 2174-Ü10, Sokrates 23:46; Sperrprüfung erkennt Zeile 2174 nicht, Fund 2172). Startsperre 23:42 Start Kampf (selbst). Tobias B303 archiviert, 8,90 $ gebucht (auf Betrieb, B303 ohne Listenzeile). Platz 2 Tanja 1720.
- 00:28 02.12.: Notstart Figuren 1694 Vera (Laufsperre Werkzeug-Stopp lässt nur E Kampf/E Technik/Eilt zu; Chef 22:44 „dann macht heute Nacht halt irgendwas anderes weiter“, Sokrates 00:28 Platz 2 mit 1694, Deckel 30 $). Startsperre 00:28 Start Figuren (selbst). Tanja 1720 archiviert, 4,41 $ gebucht. Platz 1 Ulf 2174.
- 02:19 02.12.: Startsperre 02:19 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2128 Bodo; Sokrates 02:20 Platz 2). Vera 1694 archiviert, 11,13 $ gebucht (1694 gesamt 138,42 $); Ingolf prüft 1694. Platz 1 Ulf 2174.
- 02:41 02.12.: Notstart Figuren 1694 Vita (Rückläufer 1694-Ü96, Sokrates 02:27; Laufsperre lässt nur E Kampf/E Technik/Eilt zu, Chef 22:44 „irgendwas anderes“). Startsperre 02:41 Start Figuren (selbst). Bodo 2128 archiviert (1,24 $), Auftrag steht, 2128-Fachkraft Kataloge als nächste. Platz 1 Ulf 2174 wartet auf Sokrates (2174-Ü13).
- 04:11 02.12.: Startsperre 04:11 Start Kampf (lauf.py, Kampf 2154 Elke; Sokrates 04:12: Basis claude/kampf-testbuild 102e06c512, Deckel 15 $). Startsperre 04:11 Start Technik (selbst, Notstart: B304 ohne Listenzeile, Sperrprüfung kennt B-Nummern nicht, Fund 2172; Technik Toni, Build 304 aus 102e06c512). Ulf 16,08 $ und Benno 3,78 $ auf 2174 (30,29 $), Vita 7,50 $ auf 1694 (145,92 $) gebucht, alle archiviert. Versehen 04:10: Ida (709, …3M7c7, 14,27 $, Frage) irrtümlich archiviert und sofort wiederhergestellt; Ida bleibt offen, nichts ungesichert (unpushed_work false).
- 04:12 02.12.: Startsperre 04:12 Start Prüfer (lauf.py, Prüfer 1694 Georg; Sokrates 04:15, Vita fertig). Ida (709) archiviert, 14,27 $ schon gebucht.
- 04:36 02.12.: Notstart Figuren B304-Ü2 Frida (Film 304.3, 2024 am Stand claude/build-304, Toni wartet darauf; Toni idle zählt nicht als arbeitend; Laufsperre lässt E Figuren nicht zu, Chef 22:44 „irgendwas anderes“, Sokrates 04:23 Figur auf ersten freien Platz). Startsperre 04:36 Start Figuren (selbst). Wache-Alarm 04:34: lauf.py lief seit 01:39 nicht (Lücke, nur Nachtmeldungen von Sokrates bedient).
- 05:08 02.12.: Notstart Kataloge 2128 Katja (Auftrag Bodo 02:23 steht; Laufsperre lässt E Kataloge nicht zu; Chef 22:44 „irgendwas anderes“, Sokrates 05:07 nächstes startbares Muss außerhalb Werkzeug). Startsperre 05:08 Start Kataloge (selbst). Frida B304-Ü2/Ü9 erledigt, archiviert; Toni baut 304 (e56ca0976c, Lauf 46803822385).
- 05:07 02.12.: Katja (2128, …Y94y3G) angehalten (interrupt, Nachricht „warte auf Platz“): höchstens 2 Fachkräfte (Chef 01.12., 08:04), Sokrates 05:10; Toni B304 und Elke 2154 haben die Plätze; Katja weiter erst nach Toni B304.
- 05:46 02.12.: Toni B304 fertig (APK 0.348.634, main 92aad0afc1, Lauf 46803822385 rot nur dreh_1072 Seed 9 und wolf_mess_438), archiviert, 6,13 $ gebucht. Katja 2128 weiter (Platz frei). Testbitte B304 erst nach Chef-Morgen, Sokrates liest vor dem Senden.
- 05:54 02.12.: Startsperre 05:54 Start Arbeitsplaner (lauf.py, Arbeitsplaner 1564 Knut; Sokrates 05:54: Kür Welt 1564 auf freien Platz). Katja 2128 archiviert (Kaufmodelle-Befehl zweimal vom Klassifikator abgelehnt, nichts umgangen), 1,69 $ gebucht, 2128 ruht bis Chef-Morgen. Dirk (Prüfer, 220 Tsd.) wartet auf Chef-Wort zur Testbitte B304 mit 1 Handypunkt.
- 05:58 02.12.: Notstart Welt 1564 Wanda (Auftrag Knut 05:57 steht; Laufsperre lässt E Welt/Kür nicht zu; Chef 22:44 „irgendwas anderes“, Sokrates 05:54 Kür Welt 1564, ein Platz frei, Elke 2154 der andere). Startsperre 05:58 Start Welt (selbst). Bei Ablehnung von Kaufmodelle-Befehlen: Halt, nichts umgehen.
- 06:04 02.12.: Startsperre 06:04 Start Prüfer (lauf.py, Prüfer 2154 Emil)
- 06:26 02.12.: Notstart Welt 1564 Wiebke (Nachfolger Wanda, Zeile 1564-Ü3: Kontext voll, Bildlauf Teich alt gegen neu; Wanda …A1PyLh archiviert, 5,72 $ gebucht, 1564 gesamt 7,08 $; Laufsperre lässt E Welt/Kür nicht zu, Chef 22:44, Sokrates 05:54). Startsperre 06:26 Start Welt (selbst). Elke 2154 hat Lauf frei (Dirk 06:25).
- 06:43 02.12.: Startsperre 06:43 Start Sokrates (selbst; Nachfolger auf Wort Sokrates 06:45, Übergabe im Gedächtnis, Vorgänger …ZuZG17D 367 Tsd.). Elke 2154, Wiebke 1564 laufen.
- 07:19 02.12.: Startsperre 07:19 Start Arbeitsplaner (lauf.py, Arbeitsplaner 2180 Rudi; Sokrates 07:18: 2180 nur Auftrag, erst Regel prüfen, Antwort an Sokrates). Reihe freie Plätze: 1983 (nach Wiebke), dann 2179 (nach Elke/2154). Dirk, Jan archiviert und gebucht; voller Lauf 07:16 gepusht.
- 07:38 02.12.: Startsperre 07:37 Start Prüfer (lauf.py, Prüfer 709 Timo; Prüfer 2170 Sven, Name geändert wegen Doppelvergabe): Sokrates 07:38, Chef 👍 07:28–07:31: 709 A → claude/kampf-709b 780c9a90fc, 2170 A → c214a87166 zum Prüfer. Prüfer zählen nicht als Fachkraft. Reihe Fachkräfte: 1983, 2179, 2182 (Fable, 50 $), 1720, 2180, 2181, 2170 (d,e). Wiebke 1564 und Elke 2154 laufen.
- 07:45 02.12.: Notstart Werkzeug 1983 Ole (Prüfer bis drei Aufträge; Ausnahme Chef 07:00, Laufsperre-Datei hält Werkzeug noch an; Sokrates 07:38) und Notstart Kampf 2179 Karin (Eilt; Sperrprüfung erkennt Zeile 2179 nicht, Fund 2172). Startsperre 07:45 Start Werkzeug und Kampf (selbst). Elke 2154 (13,12 $) und Wiebke 1564 (5,18 $) archiviert und gebucht; Prüfer Fritz prüft 2154-Ü14, Timo 709, Sven 2170.
- 07:48 02.12.: Startsperre 07:48 Start Arbeitsplaner ×4 (lauf.py; Namen vergeben Zeno 2182, Zita 2181, Zora 2170 (d,e), Zoe 1564 Bild Westrand, Deckel 5 $): Sokrates 07:48 „für 2182, 2181, 2170 (d,e), 2180 und das Bild 1564 erst Arbeitsplaner-Auftrag, dann Fachkraft (Planer zählt nicht)“. 2180 hat Auftrag Rudi 07:23, Chef 07:37 änderte es in Frage: Sokrates schreibt kurz. 2154-Ü16 (Beleg fehlt, Fritz 07:47) wartet auf Kampf-Fachkraft, Plätze Ole 1983 und Karin 2179.
- 07:59 02.12.: Startsperre 07:59 Start Arbeitsplaner (lauf.py-Art, Arbeitsplaner 2170 Nachbesserung „auf main lauffähig“ Zelda; Sokrates 07:59: Svens Nein 07:57 bricht main, Kampf-Fachkraft Deckel 10 $, (d)(e) danach). Reihe: 2154-Ü16, 2170 Nachbesserung, Bild 1564, 2180, 2182, 1720, 2181, 2170 (d,e). Plätze Ole 1983, Karin 2179.
- 08:11 02.12.: Startsperre 08:10 Start Kampf (lauf.py, Kampf 2154 Dana; 2154-Ü16 nur Beleg, Deckel 5 $, Sokrates 07:50). Zelda 2170 archiviert (1,29 $), Ole 1983 archiviert (2,88 $); 1983-Vollzug macht Sokrates selbst (08:07). Plätze: Karin 2179, Dana 2154; danach 2170 Nachbesserung (2170-Ü15), Bild 1564, 2180, 2182, 1720, 2181, 2170 (d,e).
- 08:33 02.12.: Startsperre 08:32 Start Kampf (lauf.py, Kampf 2170 Frieda; Nachbesserung „auf main lauffähig“ 2170-Ü15, Deckel 10 $, Sokrates 07:59). Dana 2154 archiviert (2,11 $, 2154 gesamt 23,63 $); Ingo prüft 2154-Ü17. Plätze Karin 2179, Frieda 2170.
- 08:36 02.12.: Startsperre 08:36 Start Arbeitsplaner 2184 Mona (wege_15894 rot nach 2179, Eilt, Ursache finden; Sokrates 08:38). Reihe: 2154-Ü16 (läuft/geprüft Ingo), 2170 Nachbesserung (Frieda), 2184, Bild 1564, 2180, 2182, 1720, 2183, 2170 (d,e); 709/2181 warten auf Chef. Karin 2179 läuft.

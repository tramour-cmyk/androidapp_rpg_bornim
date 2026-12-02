# Betrieb (Ford)

Fords Vorrat (`ROLLE-BETRIEB.md`). Oben Zähler, Stellung und Kennungen; darunter Eingang; unten Protokoll. Aufgeräumt 23.11., 08:46 (1688): was seit dem Umschalten 22.11., 16:17 nicht mehr gilt, steht in Git (`git log -p docs/ARBEIT-BETRIEB.md`, Stand vorher 2c67215a4). Befristetes nur als „Zu <Nr>, bis erledigt, streicht: <Rolle>“.

**Nie archivieren:** (keine; Sokrates …777MV8Hv8ps2Js5voW freigegeben, Chef 18.11., 08:45)

Jede Startnachricht für Figur, Bild oder Film: „`LISTE-HANDWERK-FIGUR-PRUEFBILD.md` vor dem Lauf lesen und das Bild danach dagegen prüfen“ (1625, Sokrates 07:20).

**Nächste freie Vorgangsnummer: 2186** (zuletzt 2185 Kampf 02.12. 08:50:30 4fb2) (wer einen Vorgang anlegt, zählt hier hoch, trägt ihn in `LISTE-VORGAENGE.md` mit Bereich und Klasse ein, pusht und nennt dann die Nummer)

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
- 21:42 01.12.: Startsperre 21:42 Start Sokrates (selbst; Nachfolger auf Wort Sokrates 21:43, Übergabe gedaechtnis.md 16bba27c8c, Vorgänger …7LF8RUiwhfTpTS6KR 341 Tsd.). Silke 709 (…bsh) archiviert, 10,43 $ auf 709 gebucht; 709 ruht bis nach Testbuild Kampf (A, Chef 👍 21:10, Nachricht 5309).
- 21:54 01.12.: Startsperre 21:54 Start Technik (lauf.py, Technik 1720 Tanja; Sokrates 21:54, Chef 21:53 „Laufen 2 Fachkräfte.“)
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
- 08:44 02.12.: ÜBERGABE Disponent …zpLRA (715 Tsd., Disponent 08:43) → Nachfolger startet der Disponent selbst. Stand: höchstens 2 Fachkräfte (Chef 01.12., 08:04), Reihe Sokrates 08:38 (Sokrates …KvJEYUKkkWfvhtRk, sendet Wecker per send_message; jede Zeile „an Sokrates“ sofort wecken). Fachkräfte: Karin 2179 (…rijbNJ), Frieda 2170 Nachbesserung „auf main lauffähig“ (…gFx4HE). Prüfer: Ingo prüft 2154-Ü17 (…V8pcpN), Timo 709 (…PaH4Zf, blocked: 709 wartet auf Chef, Chefsache entscheiden/709-nachbessern, Telegram 08:17), Sven (…GqdgS4) und Fritz (…n4ALFQ) idle, lauf.py schlägt Archivieren vor (Sven, Fritz, Timo nach Frage). Aufträge stehen, Fachkraft folgt in dieser Reihe: 2184 (wege_15894 rot, Eilt, Mona), Bild 1564 (Zoe, Deckel 5 $), 2180 (nur Frage, Deckel 5 $), 2182 (Figur auf Fable, Deckel 50 $, Halt 25 $; Zeno), 1720 (Nebel-Versuch, Deckel 15 $), 2183 (sollbild_784 rot, M), 2170 (d,e) (Zora, Deckel 20 $). 709/2181 warten auf Chef. 2128 ruht (Kaufmodelle-Befehl vom Klassifikator abgelehnt, nichts umgehen). Laufsperre: höchstens 2 Fachkräfte bis 08.12., alle Bereiche; lauf.py kennt Zeilen 2179/2174/B-Nummern nicht: Notstart mit Protokollzeile (Chef 22:44 „irgendwas anderes“, Sokrates). Takt: Stundenuhr zuerst frische Seite (list_sessions mine limit 30) und lauf.py voll; bei GET_SESSION-Zeile Kurzzeilen für Wache (…UDp5UW, 315 Tsd., idle) und dich mit `# bis:` in eine Datei, lauf.py mit beiden; Phantom-Startsperren aus lauf.py in bornim-main mit git checkout verwerfen, echte Starts selbst ins Protokoll schreiben und pushen (Startsperre-Hook 750 A). Vorgang.py nur in ../bornim-main. Archivieren verweigert der Klassifikator bei Sitzungen mit offener Frage; nicht umgehen. Uhr trig_013RwTUdeHdLWE4GJ4UUjBaH an mir: Nachfolger legt neue an (create_trigger „Disponent-Lauf“, stündlich), schaltet diese ab, bucht meine Kosten (lauf.py --kosten Betrieb 30,95 …zpLRA) und archiviert mich. Wache …UDp5UW liegt über 300 Tsd.: NEUSTART-WACHE nur auf Werkzeugzeile.
- 08:44 02.12.: Startsperre 08:41 Start Disponent (lauf.py, Nachfolger auf NEUSTART-DISPONENT …zpLRA 715 Tsd.; Titel „Disponent – Büro (02.12., 08:44)“, Übergabezeile 08:44). Mona 2184 archiviert (0,69 $).
- 08:45 02.12.: Startsperre 08:45 Start Kampf, Arbeitsplaner, Arbeitsplaner, Tagesbericht (lauf.py, Kampf 2184 Viola, Arbeitsplaner 2174 Werner, Arbeitsplaner 2157 Zacharias, Tagesbericht 448)
- 08:50 02.12.: Startsperre 08:50 Start Sokrates (selbst; Neustart auf Wunsch des Vorgängers, lauf.py meldet „läuft schon“)
- 09:40 02.12.: Startsperre 09:40 Start Kampf, Werkzeug, Arbeitsplaner, Arbeitsplaner, Tagesbericht, Sokrates (lauf.py, Kampf 2184 Ulla, Werkzeug 1983 Vera, Arbeitsplaner 2174 Werner, Arbeitsplaner 2157 Zacharias, Tagesbericht 448, Sokrates 1983)
- 09:44 02.12.: Startsperre 09:44 Start Arbeitsplaner (lauf.py, Arbeitsplaner 709 Nils)
- 09:45 02.12.: Startsperre 09:45 Start Kampf, Kampf, Tagesbericht, Sokrates (lauf.py, Kampf 2184 Ulla, Kampf 1589.5 Vera, Tagesbericht 448, Sokrates 1989)

- 09:45 02.12.: Marke Tagesbericht 02.12. (lauf.py)

- 09:45 02.12.: Marke Nachhalten 02.12. (lauf.py)

- 09:45 02.12.: Marke Abgleich ganz 02.12. (lauf.py)

- 09:45 02.12.: Marke Archiv session_01Hmoj797TzXunDbn2GqdgS4 (lauf.py)

- 09:45 02.12.: Marke Archiv session_01Hmoj7983j4v9UeQXPaH4Zf (lauf.py)

- 09:45 02.12.: Marke Ohne-Rolle session_01Hmoj786zgkcgjswRrijbNJ (lauf.py)

- 09:45 02.12.: Marke Start-fehlt Kampf 02.12.-09:40 (lauf.py)

- 09:45 02.12.: Marke Start-fehlt Tagesbericht 02.12.-09:40 (lauf.py)

- 09:45 02.12.: Marke Start-fehlt Werkzeug 02.12.-09:40 (lauf.py)

- 09:45 02.12.: Marke Archiv session_01Hmoj79UmQVFBR9TogFx4HE (lauf.py)

- 09:45 02.12.: Marke Archiv session_01Hmoj775DkdHNn4BbLsrMVE (lauf.py)

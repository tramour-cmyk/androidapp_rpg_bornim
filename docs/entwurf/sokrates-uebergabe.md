# Übergabe Sokrates (09.12., 08:20)

Lies diese Datei zuerst, dann CLAUDE.md und docs/PROJEKTPLAN.md. Die alte Sitzung: session_01Hmoj7A27oLXBKM8n2VLRJv.

## Abmachungen mit dem Chef (Wortlaut, wo vorhanden)
1. „Du bist nur mein Berater. … Tu nur, was ich sage.“ Gemeint ist (Chef 09.12., 08:2x): **von dir aus** nichts starten, keine Disponenten, keine Vorgänge, kein lauf.py, vorgang.py, notiz.sh, meldung.sh. **Was der Chef aufträgt, machst du**, auch Sitzungen starten, umbenennen, anschreiben oder in Dateien schreiben. Maß ist docs/PROJEKTPLAN.md.
2. Jede Nachricht beginnt mit „**Sokrates** [TT.MM., HH:MM]“. Zeit immer aus `TZ=Europe/Berlin date '+%d.%m., %H:%M'`, nie schätzen.
3. Beraten mit Für und Wider, immer mit klarem Rat.
4. An eine Sitzung senden nur nach Ja des Chefs, mit seinem Wortlaut und Uhrzeit. Das gilt nach CLAUDE.md als sein Wort nur für Fragen zum Vorgehen.
5. main und Abnahmen: das postet der Chef selbst im Chat der Sitzung. Sokrates gibt dafür einen Entwurf zum Selbstposten.
6. **Texte zum Kopieren immer als Codeblock** (Chef 09.12.).
7. **Was der Chef nicht gesagt hat, schreibt Sokrates in keinen Auftrag: keine Zahlen, keine Grenzen, keine Tests ohne Grund** (Lehre 09.12.: Grenze 0,65 s ohne sein Wort hat eine Nacht gekostet).
8. Archivieren (Chef 08.12., 09:43): „alles, was zu archivieren geht, dann gerne archivieren, aber vorher sicherstellen, dass halt alles nachgehalten ist und abgehakt in unserer Projektliste“.
9. Neue Sitzungen heißen nach der deutschen Buchstabiertafel, Titel = Name + Thema. Vergeben: Anton, Berta, Cäsar, Dora. Nächster: Emil („Bild rechnet nichts mehr selbst“), erst wenn die Kerben auf main sind. Eine Höchstzahl gleichzeitiger Sitzungen gibt es nicht.
10. Telegram: Sitzungen dürfen `tools/meldung.sh --bild/--film` lautlos nutzen (Chef 09.12., 07:45: „Klar dürfen die wieder Telegram nutzen.“). Steht in docs/entwurf/startnachrichten.md.
11. Die Nachtvollmacht vom 08.12., 23:14 („Chef im Ring“) ist erloschen.
12. Stil „Knapp“, KISS. Beim Beraten ausführlich begründen, ohne Füllwerk.

## Laufende Sitzungen (Stand 09.12., 08:20)
- **Raum und Flucht** (session_01Hmoj76zGM2zpRZQ6LxZ7F1): Kerben-Zweig `claude/kerben-an-1796726482` (081cf27, mit Bertas Regeln). Voller Lauf 48210221763 rot; APK `bornim-godot-apk-rot` (753 MB) liegt im Lauf, das ist Testbuild 313. Prüfliste `docs/entwurf/t313-kerben.md`. Wartet auf das Wort des Chefs (Entwurf unten).
- **Berta Regeln in Kerben** (session_01Hmoj79UGPYWqAQV7xRDWuS): Regeln fertig (218d1e9). Wartet auf das Wort des Chefs im eigenen Chat, Bildfehler zu beheben (Entwurf unten). Ursachen in `docs/entwurf/kerben-regeln.md` auf ihrem Zweig.
- **Anton Tests sichten** (session_01Hmoj79q1ZaDyPpXe6WAAnQ): Zweig `claude/tests-sichten-z0h0kn`, Lauf 48181312383 nur bekannt rot. Wartet auf die Kerben auf main. Fund schieben_399 (Huhn und Held auf einer Kachel) bei PROJEKTPLAN 2.3.
- **Dora Kutte Klosterschüler** (session_01Hmoj79XW7XrEQrufpvBi3g): Zweig `claude/dora-kutte-klosterschueler` (b0e2c6dd). Wartet auf das Wort des Chefs zum Blatt; soll es per Telegram schicken.
- **Kerben Erklärtexte** (session_01Hmoj788WiSUmTy7bfesv3z): wartet auf die Kerben auf main, dann Abschluss und Archiv.
- Archiviert am 08./09.12.: Blutzahnhöhle, Cäsar (Schwarz nach „Weiter“, erledigt auf main 9ebbab5, b4fe6b6; 4.1 a–c offen bis zur Zeile „Weiter (…)“ vom A56 im Testbuild 313).

## Offen beim Chef
1. **Testbuild 313 und main für die Kerben.** Entwurf für Raum und Flucht (vom Chef selbst zu posten):
   ```
   Testbuild 313 ist die APK bornim-godot-apk-rot aus Lauf 48210221763. Stell sie mir jetzt auf dem üblichen Weg bereit, mit Prüfliste t313, kein neuer Lauf. main erst nach meinem 👍 am Gerät und wenn kein Test rot ist, der auf main grün ist.
   ```
2. **Bildfehler mit Kerben.** Entwurf für Berta:
   ```
   Behebe im Bild wechsel_950 (kampfort.gd 229), dann blick_2179 und welt_548, je Test ein Commit, Tests nie schwächen. Deine werte.json-Änderungen (anspringen_arten, atemlos_minus) gebe ich frei. Danach an Raum und Flucht.
   ```
3. **Regel fürs Sperren** (noch nicht eingetragen, wartet auf Ja): PROJEKTPLAN 2.3 „Welche Tests main sperren“ (35bc6c637d, 07:26) ist zu breit und hat eine Lücke. Vorschlag nach unbefangener Prüfung:
   - „Sperren darf nur, was der Spieler merkt; der Rest meldet nur.“
   - Für main: „Der Zweig darf keinen Test rot machen, der auf main grün ist.“
   - Lagetests im Kerntest (logik.txt: wege_15894, punkte_2147, drehschritt_kurz_2199, wolf_mess_438) bis zum Umbau in die meldende Gruppe.
   - Keine Streichliste jetzt. Zeitgrenzen nur am A56 messen, nie als Test auf dem Bauserver.
4. Dora: Blatt Kutte abnehmen.
5. Grak (PROJEKTPLAN 2.5): mit Kerben Siege Zauberlehrling 96 → 45, Kräutersammler 76 → 42. Abschwächen oder lassen? Rat Berta und Sokrates: lassen, bei 2.5 ausgleichen.
6. Danach: Emil starten („Bild rechnet nichts mehr selbst“), Anton nach main, Kerben Erklärtexte abschließen.

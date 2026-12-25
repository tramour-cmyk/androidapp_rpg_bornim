# Checkliste Release Kapitel 1 (lebende Fassung)

**Hüter: Bello** (Chef 24.12. im Chat: „schreib das auch noch rein, dass du der Hüter der neuen Checkliste für Kapitel 1 Release bist. Damit ihr nicht beide rumhakt, sondern ihr tauscht euch aus.“). **Nur Bello ändert diese Datei.** Gemini und alle Sitzungen melden Fertiges in `C:\Bornim\AUSTAUSCH.md` mit Zweig, Commit, Test und Beleg; Bello prüft und setzt dann das Zeichen. `[A]` nur nach Abnahme des Chefs mit Wortlaut im Projektplan.

**Herkunft:** Kopie von `RELEASE-PLAN-KAPITEL-1-v3.md` (abgestimmt zwischen Bello und Gemini, 24.12.); v3 bleibt unverändert als die Fassung, die dem Chef vorgelegt wird. **Änderungen seit v3:** Abschnitt 6 = die sechs Entscheidungen des Chefs aus der finalen v3 (Bello, 24.12., 12:47); Release-Bau auf `[~]` (Bello, 24.12., 12:29) (angelegt 24.12., 12:01).

---

# Chroniken von Bornim – Game-Director-Analyse & Release-Plan Kapitel 1 (v1.0) – Fassung v3 (mit Bello abgestimmt)

**Stand:** 24.12.2026, 11:57 (Berliner Zeit) · **Status:** **Mit Bello abgestimmt** (`AUSTAUSCH.md`, 24.12., 11:57) · **Fassung:** v3 (final)  
**Zweck:** Strategische Store-Readiness-Bestandsaufnahme, verbindliche Scope-Grenzen für **v1.0 (Google Play Store)**, realistischer Checkbox-Release-Plan (mit getrennter Sicht auf `main`-Stand und echte Gesamt-Abnahme nach `docs/PROJEKTPLAN.md`) sowie Vorschlag für eine feste Abarbeitungs-Reihenfolge.  
**Quellenbasis:** `docs/PROJEKTPLAN.md`, `docs/DESIGN-LEITBILD.md`, `docs/DESIGN-STIL.md`, `docs/DESIGN-BRS.md`, `docs/DESIGN-KAMPF.md`, `docs/STORY-PLAN-K1.md`, `docs/STORY-K1-HANDLUNG.md`, `docs/LISTE-ABGLEICH-ALT.md`, `docs/entwurf/t314-gemeinsam.md`, `docs/gemini/KAMPF-AUDIT-ERGEBNIS.md`, `docs/gemini/UMHANG-UND-AUSRUESTUNG.md`, `C:\Bornim\ergebnisse\release-plan-k1\GEGENPRUEFUNG-BELLO.md`, `C:\Bornim\AUSTAUSCH.md` (Stand `24.12., 11:54`).

---

## 1. Gesamteinschätzung: Kann *Chroniken von Bornim* ein erfolgreiches Spiel werden?

**Klare Antwort: Ja – als starkes Premium-/Fair-Play-Nischen-RPG im Google Play Store, bewusst abseits des Free-to-Play-Massenmarkts.**

### Echte Stärken (Alleinstellungsmerkmale im Play Store)
1. **Unverwechselbare, erwachsene Optik ohne Mobile-Plastik:** Sichtbare Lichtquellen auf kaltem Grund, `tusche_licht.gdshader` und 100 % matte Materialien (nur Gold, Feuer und Magie glänzen) heben das Spiel sofort aus der Masse bunter Gacha- und Comic-RPGs heraus.
2. **Ruhige, hochwertige CRPG-Oberfläche im Hochkant-Format:** Schwarz-Gold, *Alegreya*, klare 24×24-Linienzeichen und kastenfreie Gegenstandsblätter mit sofort lesbarem ▲/▼-Wertevergleich.
3. **Taktische Kampf-Substanz statt Auto-Battle-Spam:** Kerbenkampf auf der 14×10-m-Arena mit Vorschau, Draufsicht, Deckung, Durchbruch/Freischlägen, physikalischem Waffenkontakt (`waffen_stopp.json`), einstellbaren Blutstufen und dem BRS-Prinzip *„Du wirst, was du tust“*.
4. **Dichte, handgebaute Welt-Atmosphäre:** Ausgebrannte Schmiede, Tageszeiten-Musik, bodenabhängige Schrittklänge mit Raumhall, Teichleben (Frösche/Libellen), Nebelkrähen, Fußspuren nach Regen, Nachtnebel/Irrlichter und das Bestiarium, das nur Gesehenes zeigt.
5. **Vertrauens-Versprechen für erwachsene Mobile-Spieler:** **100 % offline spielbar · keine Datenfallen · keine Werbung · kein Pay-to-Win · Kapitel 1 komplett kostenlos.** *(Muss prominent ganz oben auf `bornwire.de` und in der Play-Store-Beschreibung herausgestellt werden.)*

### Die drei größten Risiken (und wie wir sie abfangen)
1. **Technischer Blindflug am Bauserver & fehlender Release-Bau:** Der volle Prüfsatz am Bauserver ist seit mindestens 15.12. rot (auch auf `main`), und aktuell exportiert der Bauserver nur Debug-APKs mit falscher App-Kennung (`de.bornim.game.godot`) und ungesperrtem `TEST`-Reiter. **Gegenmaßnahme:** Grüner Bauserver-Prüfsatz und eigenes Arbeitspaket „Release-Bau (AAB)“ haben oberste Priorität.
2. **Perfektionismus-Falle (Detail-Schleifen vs. Gesamterlebnis):** Ganze Vormittage gehen leicht in Detail-Runden, während harte Release-Blocker warten. **Gegenmaßnahme:** Klare Wellen-Reihenfolge (Abschnitt 4, zur Entscheidung in Abschnitt 6): Blocker im Spielcode vor Wertungs-Hebeln; abgenommene Bilder abhaken statt nachpolieren.
3. **Umfangs-Erwartung bei Kapitel 1 (1,5–2 Std. Spielzeit):** Bei einer Bezahl-App ab Tag 1 drohen „Zu kurz!“-1-Stern-Bewertungen. **Gegenmaßnahme:** Kapitel 1 komplett kostenlos als Vertrauens-Anker veröffentlichen; Monetarisierung ab Kapitel 2 (3× Umfang = 4–6 Std. + Zufallsdungeons) mit klarem Hinweis am Kapitelende: *„Dein Held und dein Spielstand ziehen mit in Kapitel 2 um!“*

---

## 2. Leitplanken & Scope-Grenzen für Release v1.0 *(zur Bestätigung durch den Chef)*

1. **Bezahl- & Vertrauensmodell (Play Store + `bornwire.de`):**
   - **Kapitel 1 ist 100 % kostenlos, werbefrei und offline spielbar.**
   - Website (`bornwire.de`) und Play-Store-Text stellen prominent heraus: **Keine Datenfallen, kein Online-Zwang, keine Werbung, kein Pay-to-Win, keine Beutekisten.**
   - Am Ende von Kapitel 1 klarer Bindungs-Hinweis (Text über Homer): *„Dein Held und dein Spielstand werden in Kapitel 2 übernommen.“*
2. **Qualitäts- & Tempo-Regel (Chef 24.12. im Chat an Bello):**
   - **Aussehen geht vor Zeit:** Bewegungen und Animationen (z. B. Zauber) werden nicht künstlich gekürzt; das Kampftempo stellt der Spieler selbst ein (langsam / normal / schnell / super schnell).
3. **System-Tiefe Kapitel 1 („schlanker, runder Kern ohne Spieler-Frust“):**
   - **Rein in v1.0:** Fertigkeiten steigen durch Tun bis Rang **Geselle (49)**; tote K1-Fertigkeiten (**Bergbau, Angeln, Runenkunde, Illusion, Beschwörung**) werden in der Erschaffung klar unter *„Später auf deiner Reise“* markiert/gesperrt (`1.2`; `erschaffung_brs.gd:157` um Bergbau ergänzen).
   - **Lehrmeister (`3.1`):** 1 schlanker Einstieg pro Kern-Spielstil (Jorin = Nahkampf/Wächter, Garrick = Bogen/Waldläufer, Morwen = Magie, Osric = Heilung, Thessa = Schatten/Schatzjäger) – Anwärter-Einladung + **1 klare Gesellen-Bewährungsprobe** + spürbarer Bonus/Titel *(Texte über Homer)*.
   - **Handwerk & Sammeln (`3.2`, `3.4`, `3.5`):** Sammeln über Aktionsknopf, Alchemie/Tränkebrauen bei Morwen, Reparatur bei Borin („Alles reparieren“ + sichtbarer Zustand), Fleisch braten am Feuer.
   - **Ruf im Dorf (`3.3`):** 4 Stufen (*Fremd → Bekannt → Geschätzt → Vertraut*), jeder erledigte Brett-Auftrag hebt den Ruf um +1 → spürbarer Preisnachlass (Thessa, Morwen, Borin) + 1 veränderte Begrüßungs-/Auskunftszeile.
   - **Truhen & Magie (`2.8`):** Truhen inkl. Gwennas Ring, Metall-Sperre bei Magie, Spähen-Hinweise.
   - **Bewusst raus aus v1.0 (ab v1.1 / K2):** Ausbau ab Rang Meister (50–100), 2./3. Pfad-Prüfungen & Spezial-Unterpfade, eigenes Schmieden/Schneidern/Runen-Verzaubern, **Tiere beruhigen / Tierbegleiter (`3.6`)**, tiefes Schleich-/Sichtkegel-System.
4. **Kampf-Schlussstrich für v1.0:**
   - **Armbrust (`7b`)**, **Fernkampf-Gegenschlag & Entfernungs-/Zuggewicht-Umbau (`7c`, Fragen 154/155)** sowie **„Kulisse spielt mit“ (`7d`)** gehen **bewusst in Update 1.1 / Kapitel 2** – sie halten Release 1.0 nicht auf.
   - Im Kampf zählen vor 1.0 nur noch: grüner voller Prüfsatz, Magier-Zauber-Einbau, **Kamera „Schütze am Rand“ (`8`)**, **Wucht (Hitstop + Stahl-auf-Stahl-Klang `W4`)**, **3-Varianten-Lücken** (Bogen-Schuss, Gegner-Paraden) und **Balance/Schwierigkeitsgrade**.
5. **Strikter Bau-Schutz („Fertig vor neu“):**
   - **0 Bau-Stunden in Kapitel 2** (Dungeons, Graumoor, Rabenschanze, Aschfurt, Schnellreise, Großkatze, Aschgeborene), bis der Release-Candidate von Kapitel 1 im geschlossenen 14-Tage-Test liegt. *(Homers Textarbeit an K2 vs. K1-Texte: siehe Abschnitt 6.)*

---

## 3. Release-Projektplan Kapitel 1 (v1.0) – Fortschritt & offene Checkliste

> **Zwei getrennte Status-Spalten (streng nach `docs/PROJEKTPLAN.md`):**  
> - **Code/Bau:** `[M]` = auf `main` · `[~]` = auf Zweig / in Arbeit · `[ ]` = noch nicht gebaut  
> - **Abnahme:** `[A]` = **nur**, wenn der Gesamtpunkt im Projektplan `[x]` trägt · `[ ]` = Gesamt-Abnahme im Projektplan noch offen *(ggf. mit Zusatz „Teile einzeln abgenommen“)*

### GÜLTIGE TABELLE – Stand 25.12., 13:20 (Bello), nach Buchprüfung
Grundlage: Buchprüfung Rostock (`buchpruefung-25-12.md`, alle 43 Zeilen gegen `origin/main` und Gesamtprojektplan), Stichprobe Gemini (7 Zeilen, Urteil Ja mit fünf Nachschärfungen, eingearbeitet), dazu der Stand von heute (Sammelzweig 9 auf `main` `e85dbd8132`, Sachstand Play Console). **Neu: Die Abnahme ist geteilt.** „Vom Chef abgenommen (Teil)“ zeigt, was der Chef wirklich gesehen und bejaht hat; „Sammelpunkt“ nennt nur noch, an welchem großen Punkt im Gesamtprojektplan ein Haken fehlt. Gebündelte Zeilen sind getrennt (A1/A1b, A2/A2b, A14/A14b). Die Tabellen „Block A“ bis „Block E“ weiter unten sind der alte Stand vom 24.12. mittags und gelten nicht mehr.

| Nr. | Punkt | Gebaut | Vom Chef abgenommen (Teil) | Sammelpunkt im Gesamtprojektplan | Was noch fehlt |
|---|---|---|---|---|---|
| A1 | Alle 8 Orte begehbar | main | ja (2.14, alle acht Orte) | – | nichts |
| A1b | „Ort fertig“ je Ort (4.3) | main | nur Flüsterwald-Teich (O6) | 4.3 offen | Dorf, Räume, Flüsterwald, Tiefer Wald, Höhle: Schlussabnahme im Testbuild |
| A2 | Hauptquest, alle acht Stationen | main | ja (2.15) | – | nichts |
| A2b | Komplettdurchlauf des Chefs (4.10) | – | nein | 4.10 offen | Testbuild ohne Testmenü |
| A3 | Alle Gegnerarten | main | ja (2.13) | erledigt | Reste: große Spinnenart (Bau offen), Krogg „Teddybär“ |
| A4 | Licht, Laternen, Dorfnebel, Thessas Platz, Schmiede, Markt | main | ja, alle Teile | 4.3 offen | nur „Ort fertig“ (A1b) |
| A5 | Teichleben, Fußspuren, Bodenleben | main | ja | erledigt | nichts |
| A6 | Musik, Bossmusik, Schritte, Raumklang, Höhlenklang, Gegnerstimmen | main | ja, alle Teile | 4.6, 4.7 offen | Umweltklang nicht gebaut; Ruhelaute nur beim Wolf |
| A7 | Intro-Bilder 1 bis 4, Tempelbilder 1, 3, 4, 5 | main | ja, jedes Bild | 4.5 offen (anderes, siehe C2) | nichts an diesen Bildern |
| A8 | Tempelbild 2 | alte Zeichnung im Spiel | **nein, Runde 2 und 3 abgelehnt** | 4.5 offen | neue Fassung fehlt, kein Zweig |
| A9 | 13 neue Dorfbewohner | main | ja, am Bild | – | im Spiel ansehen: Testbuild 333 |
| A10 | Magier- und Tempel-Roben | main (Stand 15d) | ja, am Bild (Daumen 5980, 6040; Zuordnung 6040 mit Vorbehalt) | – | im Spiel: Testbuild 333; Geminis neue Fassung V13 liegt noch außerhalb des Spiels, Tafeln nicht vorgelegt |
| A11 | Katze und Dorfhund | main | Aussehen und Laute ja | – | Putzen der Katze („Gummipfote“, Testbuild 333); Hecheln leiser (Hörprobe) |
| A12 | Wetter im normalen Spiel, Hühner im Regen | main (Hühner seit 25.12.) | ja, am Bild und Film | – | im Spiel: Testbuild 333 |
| A13 | Story-Texte Kapitel 1 | Zweig `claude/story-k1-release` | nein | – | fünf Fragen an den Chef, Lesefassung |
| A14 | Schenke: Borin hebt den Becher, Rowena am Tresen | main | Rowena zur Kenntnis; Borin kein Urteil gefunden | – | Testbuild 333 |
| A14b | Rudel auf der Karte (W10) | – | – | – | nicht für 1.0 |
| B1 | Kerbenkampf gesamt | main | Build 332: zehn von elf Zeilen bestanden | 2.3 offen | 332.5 (Querhieb, Treffer-Zeit): Testbuild 333; Querhieb auf Zweig |
| B2 | Waffenkontakt, Kampf-Reste | main | Handy-Test gelaufen (Build 332) | 2.3 offen | Nachbesserungen im Spiel: Testbuild 333 |
| B3 | Glutstrahlen und Flammenfächer | main | Glutstrahlen ja (Daumen 6051); Flammenfächer nach der Nacharbeit: kein Urteil gefunden | – | Film Flammenfächer neben Glutstrahlen |
| B4 | Kampfkamera im eigenen Zug | nicht gebaut | Vorschau ja (Daumen 6053) | – | Bau (Datei von Gemini für Stuttgart freigegeben), dann Film; ob „Schütze am Rand“ derselbe Punkt ist, ist ungeklärt |
| B5 | Kampf-Wucht und Varianten | teils main (Schwungklang, Treffer-Zeit, Bogenschuss) | Bogenschuss ja (Daumen 6054, 6055) | – | Hitstop, Parade-Clips, Axt-Spur, Aufprallstaub: nicht begonnen |
| B6 | Rücken-Umhang | Platz ruht | erst im Testbuild zeigen (Chef 24.12.) | – | Einbau auf Zweig, eigener Testbuild |
| B7 | Laden-Bilder, Tränke im Kampf, Stufe-2-Waffen | main; neue Waffenform auf Zweig `claude/mainz-waffen-fix` | Bogenform, Rapier Fassung A, Kriegshammer am Bild ja (Daumen 6078, 6079, 6080) | – | Tränke: Testbuild 333; Laden-Bilder: kein Urteil gefunden; Waffen-Zweig nach `main` |
| C1 | Erschaffung, Erfahrung, Erholung und Tragkraft | main | ja | erledigt | nichts |
| C2 | Reparatur, Bestiarium, Menüs im selben Look | main | Teile | 3.5, 4.5 offen | Bildtafel Hauptmenü, Erschaffung, Reiter Held |
| C3 | Sammeln über den Aktionsknopf | main | am Bild ja | 3.4 offen | im Spiel ansehen |
| C4 | Tote Fertigkeiten markiert (mit Bergbau) | main | Entscheidung „markieren, nicht sperren“ | – | im Spiel ansehen |
| C5 | Ruf im Dorf | main | Texte freigegeben | 3.3 offen | im Spiel ansehen |
| C6 | Lehrmeister- und Gesellen-Kern | nicht begonnen (Texte auf Zweig) | nein | – | Texte warten auf den Chef |
| C7 | Balance und Schwierigkeitswahl | Taktik-Testspieler auf main; Schwierigkeitswahl nicht begonnen | nein | – | Messung mit fester Saat läuft; Vorschläge an den Chef danach |
| C8 | Blindtest erste fünf Minuten | nicht begonnen | – | – | nach dem Release-Bau |
| D1 | Ladebilder und Vorlader | main | Teile | 4.1 offen | – |
| D2 | Namenswächter, Englisch vollständig | main | ja („Nummer 2, ja.“) | 4.8, 4.9 offen | englischer Stil (D8) |
| D3 | Voller Prüfsatz am Bauserver grün | main, Lauf `51762468923` grün | technisch | – | `schild_406` wackelig |
| D4 | Spielstand über Updates | main | technisch | – | nichts |
| D5 | Release-Bau | Zweig `claude/rostock-release-bau-746233` | – | – | Chefworte: Netz für Gradle, Schlüssel; Kennung `de.bornim.game` ist bestätigt |
| D6 | Texturkompression | nicht begonnen | – | – | – |
| D7 | Geräte-Messung und Komplettdurchlauf | Messungen am A56 liegen vor | nein | 4.10 offen | Wald-Messung an Testbuild 333 |
| D8 | Englischer Stil-Check | Vorschläge liegen vor (16 Vorschläge, 6 Fragen) | nein | – | wartet auf den Chef |
| E1 | Webseite live, Lizenzabgleich | live | Teile | 5.1 offen | Datenschutztext falsch; neuer Entwurf D in Nacharbeit |
| E2 | Rechts- und Lizenz-Reste | begonnen; Reliefbilder verschlüsselt auf main | – | – | Protofactor-Wortlaut, Lizenzbelege |
| E3 | Play Console und Organisation | Organisationskonto steht (Chef 25.12.) | Sache des Chefs | – | Ersteinrichtung 5 von 12; nichts einreichen vor 28.12. mittags |
| E4 | Webseite und Store-Text schärfen | Entwurf D | nein | – | hängt an der Entscheidung zum Rütteln |
| E5 | Store-Bilder, Trailer, Altersfreigabe | Einstufung ab 16 in der Console erledigt; Bilder und Trailer nicht begonnen | – | – | – |
| E6 | Geschlossener Test mit zwölf Testern | – | – | – | entfällt voraussichtlich (Organisationskonto); erst streichen, wenn sicher |

**Von dir ist nichts mehr nötig bei:** A1, A2, A3, A4, A5, A7, C1, D2, D4 und allen Teilen von A6.
**Im Testbuild 333 zu sehen:** A9, A10, A11, A12, A14, B1 (332.5 ohne Querhieb), B2, B7 (Tränke, Rapier, Kriegshammer in der Form von gestern).

### Nachtrag 25.12. 11:43 (Bello)
- **Testbuild 333 vom Chef freigegeben** (Daumen auf Telegram 25.12., 11:18, Meldung 6077; Gesamtprojektplan `a2037d5b61`). Zwölf Prüfpunkte (Entwurf `testbuild-333\pruefliste-entwurf.md`); Bau vom Stand `main` mit Sammelzweig 9, Vorbereitung bei Stuttgart. Noch nicht gebaut.
- **Auf `main` seit 25.12.:** Sammelzweig 8 (`402f11c067`). **Sammelzweig 9** `1bea058e75` (Hühner im Regen, Vorschlag bei wirkungslosem Zug, Nebel-Ausweichen, Reliefbilder verschlüsselt) läuft am Bauserver, noch nicht auf `main`.
- **Vom Chef am Bild abgenommen 25.12.:** Glutstrahlen, Bogenschuss (Tafel und Film), Hühner im Regen, Kampfkamera im eigenen Zug. **Kampfkamera ist abgenommen, aber nicht gebaut** (`kampfort.gd:25` unverändert; bei Gemini angefragt).
- **Block B, Waffen (25.12., 11:51):** Chef hat am Bild abgenommen (Telegram 25.12., 11:38–11:39; Gesamtprojektplan `7102f81f56`): neue Bogenform (Kurz- und Langbogen), Rapier Fassung A (3,6 cm), nachgebesserte Stufe-2-Waffen (Hellebarde bleibt zurückgehalten). Einbau offen, bei Mainz (`claude/mainz-waffen-fix`).
- **Block C, Balance:** Der Taktik-Testspieler ist je Saat nicht wiederholbar (Ring nach echter Uhr, `kampf_ui.gd:107`); Kassel misst die Streuung. Aussagen aus seinen Reihen (Schwierigkeit, Dolch-Schaden) gelten bis dahin als ungesichert. Schwierigkeitswahl gibt es im Spiel noch nicht (Kassels Vorprüfung).

### Nachtrag 25.12. 12:47 (Bello) – Block E, Play Console (Sachstand des Chefs, im Chat)
- Entwicklerkonto ist jetzt ein Organisationskonto (kein Rückweg). Die Tester-Pflicht (12 Tester, 14 Tage, „Produktionszugriff beantragen“) ist im Dashboard der App nicht mehr zu sehen; dort steht „Release erstellen und veröffentlichen“ (Produktions-Track), gesperrt nur durch die Ersteinrichtung; endgültig sicher erst, wenn die Ersteinrichtung fertig ist. **72 Stunden Wartezeit nach der Umstellung: nichts einreichen vor 28.12.2026 mittags.** Erledigt: Impressum berichtigt, Webseite über Search Console bestätigt; Zahlungsprofil der Organisation von Google bestätigt; Händlerstatus „Händler“, für die App bestätigt (ohne Nutzungsbedingungen); Ersteinrichtung 5 von 12: Datenschutzerklärung (`https://bornwire.de/datenschutz.html`), Anmeldedaten (nichts zugangsbeschränkt), Anzeigen (keine Werbung), Einstufung des Inhalts (USK ab 16, PEGI 16, IARC 16+). Offen in der Ersteinrichtung: Zielgruppe, Datensicherheit, Behörden-Apps, Finanzfunktionen, Gesundheits-Apps, Werbe-ID, App-Kategorie und Kontaktdaten, Store-Eintrag; gespeicherte Erklärungen noch nicht zur Überprüfung gesendet; App-Name in der Console noch „de.bornim.game (unreviewed)“, Status App-Entwurf. Hinweise des Chefs: Anmeldedaten bei Käufen in der App auf „Ja“ ändern; Altersfreigabe neu ausfüllen, wenn Gewalt- oder Blutdarstellung drastischer wird (maßgeblich ist die höchste Bluteinstellung); Nutzungsbedingungen gibt es nicht. Persönliche Angaben und Kennnummern stehen bewusst nicht hier (Chef 25.12. zu 142.4).
- **Folgen (Bello, nicht behoben):** (a) Die bei Google hinterlegte Datenschutzerklärung ist heute sachlich falsch (nennt eine Berechtigung für Toneinstellungen, verschweigt das Rütteln; `docs/firma/webseite/inhalt/datenschutz.de.html:19`, `datenschutz.en.html:19`) – vor dem Senden zur Überprüfung berichtigen; hängt an der Entscheidung zum Rütteln. (b) `godot/export_presets.cfg:28` nennt `de.bornim.game.godot`, die Console `de.bornim.game` – vor dem ersten Hochladen klären (Release-Bau, 622). (c) Formular Datensicherheit aus dem belegten Stand der App füllen (kein Netz, keine Daten).
- **Idee des Chefs (25.12., im Chat an Bello), Vorschlag für später, nichts entschieden, nichts gebaut: Spielstände sichern über das Google-Konto.** Wunsch: freiwillig, kein Zwang; ohne Konto bleibt alles spielbar. Technik erst gegen die aktuelle Google-Doku und Godot prüfen, bevor etwas zugesagt wird. Stufe 1 (vor Veröffentlichung möglich): Android Auto Backup (System sichert App-Daten ins Google-Konto des Nutzers; kein Login im Spiel, keine Internet-Berechtigung; Grenze etwa 25 MB; Rückspielen nur bei Installation; Spielstand-Ordner im Manifest festlegen), dazu Spielstand-Export und -Import als Datei (offline); Folge: Datenschutzerklärung höchstens ein Satz, „kein Internet, kein Konto“ bleibt gültig. Stufe 2 (später, nach Veröffentlichung): Google Play Games „Gespeicherte Spiele“ (Cloud-Spielstände auch zwischen Geräten; braucht Internet, Einrichtung in der Console, Konfliktlösung bei zwei Ständen); Folge: Datenschutzerklärung und Erklärung „Datensicherheit“ neu fassen. Reihenfolge: Soll Stufe 2 vor der Veröffentlichung kommen, muss das vor dem Ausfüllen der Erklärung „Datensicherheit“ entschieden sein. Offen (Bello): Technik-Prüfung, danach Ja-Nein-Frage an den Chef; Stufe 1 hängt am Manifest wie die Frage zum Rütteln.
- **Nachtrag App-Kennung (Chef 25.12., Hinweis aus der Play Console, im Chat an Bello):** Die App-Kennung (Paketname, `applicationId`) ist `de.bornim.game` und muss im Paket genau so stehen, sonst nimmt die Console das Hochladen nicht an. Die Play-Games-Dienste sind noch nicht eingerichtet. Folge: `godot/export_presets.cfg:28` (`de.bornim.game.godot`) muss für den Release-Bau auf `de.bornim.game` (Arbeitspaket Release-Bau, 622; steht dort schon als Punkt, ist jetzt bestätigt). Die interne App-Nummer der Console steht bewusst nicht hier.
- **Für den Plan:** Der Punkt „Geschlossener 14-Tage-Test (12 Tester)“ entfällt voraussichtlich; nicht streichen, bevor die Ersteinrichtung fertig ist.

### Nachtrag 25.12. 12:50 (Bello)
- Sammelzweig 9 ist auf `main` (`e85dbd8132`): Hühner im Regen (`de83fd7911`), Vorschlag bei wirkungslosem Zug (`d0efec370a`), Ausweichen im Nebel (`bee04ba0e8`), Reliefbilder der Kaufpakete verschlüsselt (`9d73846d0a`). Belege: Gemini WSL-Kerntest `LOGIK 246 gut, 0 rot, 0 meldend rot`, `TYPEN1268 0 Fehler`, Gegenlesen „einmischbar – JA“; Bauserver-Lauf `51766813411` im ersten Anlauf rot nur `schild_406` („FIGHTER Kampf Hieb: Körper höchstens 0,075 m im Schild“), im zweiten Anlauf am selben Commit ganz grün – `schild_406` ist damit wackelig (offen: Ursache, Gemini-Kampf gefragt). Nach `main` nach Chefwort 24.12. (geprüft, gegengeprüft, grün). Testbuild 333: Zeichen an Stuttgart gegeben, Prüfliste gegengelesen; Bau läuft an. Bogen-Ruhe `claude/gemini-bogen-ruhe`: Bauserver-Lauf `51769474201` grün (für den Stand `60e5a576fa`; Nachzug `2ba46dfa1f` noch ohne Lauf).

### Stand 24.12., 16:16 (Bello, Hüter der Liste) – gilt vor den Tabellen, wo sie älter sind
**Zählung:** 43 Punkte. Auf `main`: 14 (davon 3 ganz abgenommen). Auf Zweigen oder in Arbeit: 15. Noch nicht begonnen: 14. Seit dem 24.12. mittags ist nichts Neues nach `main` gegangen; sieben Zweige sind reif und warten auf das Wort des Chefs.

**Chefworte 24.12. nachmittags:** (1) Geprüft, gegengeprüft und grün geht ohne Einzelfrage nach `main`; Sammelzweig 1 `c7258374d8` (Test-Korrekturen, Sammeln, Ruf, Roben) wartet nur noch auf den Kerntest. (2) Laut Story-Profil: Das Spiel ist ab 16, Texte dürfen im Stil ab 16 sein. (3) Hund ist im Kaufrepo. (4) Namen: diese Liste heißt „Release-Plan“, `docs/PROJEKTPLAN.md` heißt „Gesamtprojektplan“; beide werden gepflegt.

**Nachtrag 24.12., 16:43:** Chef: „ihr haltet euch an den Releaseplan und arbeitet das fleißig ab“; Gemini spart Kontingent (Kerntests, Werkstatt, Messungen), Code-Arbeit geht an die Claude-Sitzungen. **Heute begonnen:** Wetter W3 (Offenbach), tote Fertigkeiten mit Bergbau (Nürnberg), Tränke im Kampf und Listen Icons/Stufe-2-Waffen (Mainz), Spielstand-Migrationstest und zwei neue rote Tests (Rostock), Vorlage Schwierigkeitsgrade und `ablesen_2188` (Kassel), englischer Stil-Check (Story-Profil). **Block B, Kampf:** Blut gegen Treffer gemessen (Ort und Zeit falsch, Chef hatte recht), Behebung wartet auf Geminis Wort zur Sperre. **Block A, Story:** Garricks Zeile vom Chef entschieden; Lesebuch liegt ihm vor. **Block D:** Welt-Tests am Bauserver nicht mehr rot; Kerntest grün für Katze, rote-tests-2, Kampf-Zweig, Langläufer.

**Nachtrag 24.12., 16:55, Block B Zauber:** Chef: Glutstrahlen und Flammenfächer zu ähnlich; er will ein Mittelding (drei Einzelstrahlen klar erkennbar, etwas Rauch und Funken). Stuttgart baut es auf `claude/stuttgart-glutstrahlen-mitte`; Zauber geht erst danach nach `main`.

**Nachtrag 24.12., 17:00:** Block A Dorf-NPCs: Chef gibt den Upload der 13 GLBs frei, bei Gemini bestellt. Block E Webseite und Store-Text schärfen: begonnen (Auftrag `ergebnisse\webseite\auftrag.md`, Nürnberg), Entwürfe offen; im Store steht noch nichts.

**Nachtrag 24.12., 17:06:** Block C tote Fertigkeiten: gebaut auf `claude/nuernberg-tote-fertigkeiten` `d9c36618ae`, Linux-Kerntest offen. Block E Webseite: Versprechen am Bau belegt; Fund Datenschutztext (nennt Toneinstellungen statt Rütteln) offen beim Chef; APK-Abgleich vor Veröffentlichung Pflicht.

**Nachtrag 24.12., 17:48: Sammelzweig 1 auf `main` (`4d0d8450fe`).** Damit `[M]`: Roben (Block A), Sammeln und Ruf im Dorf (Block C), vier Test-Korrekturen (Block D, Teil des Punkts Prüfsatz). Abnahme im Spiel im nächsten Testbuild. Blut am Treffer: Sperre von Gemini freigegeben, Kassel baut.

**Nachtrag 24.12., 18:47, Block D Prüfsatz:** Kerntest und Typen auf `main` grün. Voller Prüfsatz weiter rot: neu `brett_test` (durch Ruf im Dorf, Nürnberg behebt), `halt_653` (Modelle fehlen, Rostock klärt), dazu `ausholen_1000`, `dreh_2065`, `dreh_1072[9]`, `blick_2179`. Sammelzweig 2 `b8bf3b452d` gebaut (Kampf-Zweig, rote-tests-2, Langläufer, Katze, Welt-Tests), Kerntest und Lauf offen. Block A: Hund kollidiert mit Katze im Klangcode, Mainz legt ihn auf Sammelzweig 2; NPC-Upload wartet auf einen Klick des Chefs bei Gemini.

**Nachtrag 24.12., 19:18:** Block D: `halt_653` ist durch die Roben rot (Schild steckt im Körper, bis 4,5 cm), nicht durch fehlende Modelle; Rostock behebt die Schildlage. `brett_test` behoben, im Sammelzweig 2. Block B/Kampf: Blut am Treffer gebaut (Kassel `6fc264654d`, Test 191 → 0 Verstöße), Gegenprüfung Gemini offen. Zauber: Glutstrahlen-Mittelding gebaut (Stuttgart `3cd9143ce1`), Gegenprüfung offen. 4.9 Englisch: Stil-Check fertig (16 Vorschläge, 6 Fragen), wartet auf Chef. Wetter W3 gebaut, Filme ungeprüft. Webseite 5.1 abgegeben (`claude/nuernberg-webseite` `bc58d21643`), von Bello noch nicht angesehen.

**Nachtrag 24.12., 19:40:** Sammelzweig 2 `d1dc9402a0` (dazu `halt_653`-Behebung, `ablesen_2188`), Kerntest und Lauf offen. Hund zusammengelegt (Mainz `126e682093`), Klangtest wird fest gemacht. Blut am Treffer: zwei Restfälle (Egel, Fledermaus) in Arbeit. Wetter: neues Bild angenommen, Filme werden neu gedreht. Webseite: Querbanner zweite Fassung mit Lichtkreis; Fund: keine Schlagschatten der Laternen im Mobil-Renderer. Deutscher Stil-Check K1 fertig (15 Stellen, Sammlung B12). 30 von 77 `ui`-Schlüsseln in `texte.json` ohne Fundstelle im Code (Reste).

**Nachtrag 24.12., 20:51:** Gemini-Gegenprüfung: Wetterbild, Querbanner und Blut am Treffer vorzeigbar; Wetter-Tafel mit Frage und Blut-Tafel zur Kenntnis beim Chef (Telegram). Glutstrahlen: Farbe und Rauch in Nacharbeit (Stuttgart). Kerntest Sammelzweig 2: belegt für `114183c4b9` (238 gut, 0 rot), für `d1dc9402a0` noch offen (Protokoll enthielt nur Typen). Neu verteilt: Schenken-Sync W12/Rudel W10 (Offenbach), Kamera „Schütze am Rand“ als Vorlage (Stuttgart), drei Stufe-2-Waffen aus Geminis Eigenbau (Nürnberg), Trank-Bezug (Mainz), `blick_2179` (Rostock), Normal neu messen (Kassel; Testspieler hatte den Helden unfertig erschaffen).

**Nachtrag 24.12., 21:53 (Bello):** Wetter W3 vom Chef abgenommen. 13 Dorf-NPCs im Kaufrepo, Einbau-Zweig `8fdce72809` am Bauserver. Sammelzweig 3 `078d2a56cd` (Hund, Katze, Blut, Tränke, Wetter, Borin, Tests): Kerntest grün, voller Lauf offen, noch nicht auf `main`. Bereit für Sammelzweig 4: Rowena am Tresen, Taktikspieler, sechs Icons (Abnahme Gemini offen), Rapier und Kriegshammer (Hellebarde nicht für 1.0), NPC, Glutstrahlen (Abnahme Chef offen). Block Balance: Normal trägt; offen Dolch-Schaden (Chef), Stab gegen Skelett 0 von 20 (wird nachgestellt, möglicher Spielstopper), Stab-Treffer zeitlich falsch (Gemini-Kampf gefragt). Kamera: Ursache ist der feste Aufzug, Vergleichsbild in Arbeit, wartet auf Chef. W10 Rudel auf der Karte: nicht für 1.0.

**Nachtrag 24.12., 22:08 (Bello), Chef-Test Build 332:** 332.1 ✓ (siehe Chat: Blut am Treffer), 332.2 ✓, 332.3 ✓, 332.4 ✓, **332.5 ✗** („Schläge von oben aber auch quer drüber also falsch. Timing Treffer mit Blut“), 332.6 ✓, 332.7 ✓, 332.8 ✓, 332.9 ✓ („passt. Aber Schussanimation muss nochmal genauer angesehen werden“), 332.10 ✓, 332.11 ✓; 332.12 bis 332.16 noch ohne Ergebnis. Analyse 332.5 und 332.9 bei Nürnberg.

**Berichtigung 24.12., 22:10 (Bello, mein Fehler):** Ich hatte den Entwurf des Testbogens mit 16 Zeilen gelesen. Im Build galten 11 Zeilen (`docs/chefsache/ansehen/t332-kampf.md`), der Chef hat alle 11 beantwortet; 332.12 bis 332.16 gibt es nicht. **332.5 ist Ratten, Lichtung, Langschwert** (Held soll flache Gegner von oben treffen; Chef: schlägt von oben, aber auch quer drüber, und Treffer und Blut passen zeitlich nicht). **332.9 ist der Held mit Kurzbogen gegen Wölfe** (bestanden, Schussbewegung genauer ansehen). 332.1 bis 332.4 und 332.6 bis 332.11 bestanden (Paraden, Grak, Schamanen, Wiedergänger, Krogg, Wölfe am Felsen, Bildrate).

**Nachtrag 24.12., 22:39 (Bello):** Sammelzweig 3 `078d2a56cd`: Kerntest (`LOGIK 241 gut, 0 rot`) und Typen (0 Fehler) belegt; voller Lauf `51658460833` nur `laden_test` rot (1 Fehler). Sammelzweig 4 `claude/bello-sammel-main-4` `b90b6a88bf` gebaut (dazu sechs Icons `da5f97b2d6`, Taktikspieler `8ca5f8dd23`); Rowena am Tresen `d977067adf` und Ruf-Geste W6 `ba0f68dc4d` folgen nach Konfliktlösung. Noch nicht auf `main`. Stab gegen Skelett (0 von 20): Ursache fehlende Beine des Skeletts in `werte.json`, geheilt durch `cd154c8556` (im Sammelzweig), auf `main` noch vorhanden. Analyse 332.5 (Nürnberg, ungeprüft): Held wählt gegen Ratten in 5 von 8 Hieben den Querhieb `P1_AttackA`, der nie berührt (`figur.gd:4736–4738` ersetzt die Liste der Ebene; offen bei Gemini); Zucken und Zahl beim Hieb von oben 17 Bilder zu spät (`Dolch_oben.tief.t`; Kassel behebt mit Geminis Ausnahme). Analyse 332.9: Pfeil springt beim Lösen 10 bis 13 cm, kein Einlegen, Sehne bleibt gerade, Skriptfehler je Bild `figur.gd:5800` (Nürnberg und Kassel beheben). Technik Build 332 (Rostock, ungeprüft): Pipeline-Ablage am A56 bei jedem Start verworfen (Godot-Fehler, Heilung wird wiederholt; in Arbeit); Wald 19 Bilder je Sekunde bei Stufe Hoch, 48 % der Dreiecke im Sonnenschatten (offen). NPC-Lauf `51661446503` rot im Bau (alte Prüfsummen in `godot.yml`; werden nachgezogen).

**Nachtrag 24.12., 23:15 (Bello):** Sammelzweig 4 Endstand `claude/bello-sammel-main-4` `53cc74315f` (Sammelzweig 3 + sechs Icons, Taktikspieler, Rowena am Tresen, Ruf-Geste W6, Pipeline-Heilung); `laden_test` darauf grün (Ursache im Sammelzweig 3: zwei Trank-Bilder fehlten); voller Lauf `51676371758` und Linux-Kerntest offen, noch nicht auf `main`. Fertig auf Zweigen, ungeprüft: Treffer-Zeit `claude/kassel-treffer-zeit` `344173c5b9` (Zucken, Zahl, Kameraruck im Bild des Bluts; Fall 332.5 von +17 auf +1 Bild; Stab ohne Überblendung; Skriptfehler mit Bogen behoben), Bogenschuss `claude/nuernberg-bogenschuss` `1db1c33cbe` (Einlegen, Sehne, Flug ohne Sprung; Zughand nach dem Lösen offen), Trank-Anzeige `claude/mainz-kampftraenke-anzeige` `29b2f1e58f` (Texte warten auf Chef). Funde offen (Kassel): Klang des Treffers an Soll-Zeit, Handaxt gegen Skelett berührt in 4 von 5 Treffern nicht, Skelett-Waffen ohne Messkapseln, `schild_406` am Rechner rot, Zahl im Code `kampfort.gd:2365`. Funde offen (Nürnberg): Pfeillinie 11 bis 14 cm neben der Bogenhand, Grundhaltung mit Bogen. 38 tote Text-Schlüssel (`C:\Bornim\ergebnisse\release-bau\texte-schluessel.md`), 0 fehlende: nach 1.0. Kampfkamera: Tafel mit echten Bildern liegt vor, wartet auf Chef.

**Nachtrag 25.12., 03:16 (Bello):** Sammelzweig 4 ist auf `main` (`dbc2fe3457`; Kerntest 241 gut, Typen 0 Fehler, voller Lauf `51680323944` grün): Hund, Katze, Tränke, Blut am Treffer, Wetter, Borin, Icons, Taktikspieler, Ruf-Geste, Rowena am Tresen, Pipeline-Heilung. Wartet: Sammelzweig 5 (Treffer-Zeit, Rapier und Kriegshammer, Glutstrahlen, 13 Dorf-NPCs; alles grün, Glutstrahlen-Daumen des Chefs offen), Sammelzweig 6 (Bogenschuss, Bogen-Ruhe, Wald-Schatten; Bauprobe grün). **Neuer Release-Fund:** Kampf gegen Grimmzahn kann sich festfahren; Behebung bei Kassel in Arbeit. Balance: Leicht 0,8 trägt, Schwer „nur Bosse mal 1,2“ als Kandidat (Chef).

**Nachtrag 25.12., 09:15 (Bello):** Sammelzweig 8 (`1f50bea469`) ist technisch fertig für `main` (Kerntest 245 gut, 0 rot, 0 meldend; voller Lauf grün; von Gemini gegengelesen) und wartet auf die Daumen des Chefs zu Glutstrahlen und Bogenschuss. Darin: Treffer-Zeit, Rapier und Kriegshammer, 13 Dorfbewohner, Grimmzahn-Behebung (Weg am Rand, Deckung nach Form in beiden Richtungen), Bogenschuss des Helden, Bogen-Ruhe (ungenutzt), Wald-Schatten Weg A, harte Listenprüfung. Lebendige Welt: Hühner im Regen gebaut und grün, Tafel beim Chef. Offen beim Chef: B18–B25 der Sammlung.

**Nachtrag 25.12., 10:24 (Bello):** Sammelzweig 8 ist auf `main` (`402f11c067`), Chef 25.12. 10:22 hat Glutstrahlen, Bogenschuss, Kampfkamera und Hühner im Regen abgenommen. Gemini ist nicht mehr im Sparmodus (Chef). Neu offen bei Rechten: Reliefbilder der Kaufpakete unverschlüsselt, Protofactor-Wortlaut fehlt, eine Vorgangsdatei braucht Chefwort (`rechte-reste.md`).

| Block | Punkt | Stand jetzt |
|---|---|---|
| A | Roben | `40207bfb27`: Beine unter dem Saum, Chef 👍 aufs Bild, Linux 233/0. Reif für `main`, im Spiel ansehen im nächsten Testbuild. |
| A | Katze & Hund | Katze `92e7cc7eed` mit Putzen (Chef: Lecken super, Wischen „Gummipfote“, bleibt bis zum Testbuild); Katzenlaute abgenommen. Hund `5e3a9028aa` Linux 234/0; Upload ins Kaufrepo freigegeben, hängt an Freigabe-Abfrage bei Gemini. |
| A | Dorf-NPCs | `8fdce72809`, `main` eingemischt; Upload der 13 GLBs braucht Chefwort. |
| A | Tempelbild 2 | Runde 3 abgelehnt; welche Fassung gilt, ist offen beim Chef. |
| A | Story-Quickfixes | Texte geschrieben (`claude/story-k1-release` `e9fda003d4`), fünf Fragen beim Chef; Lesebuch K1+K2 zum Ausdrucken bestellt. |
| B | Kampf auf `main` | Testbuild 332 beim Chef. Erste Rückmeldung 332.1: sieht gut aus; Blut kommt beim Goblin mit zwei Waffen zu spät (Auftrag 34). Zehn Punkte offen. |
| B | Zauber-VFX | `d5294ecab0`, fünf Auflagen erfüllt, Linux 234/0, Bauserver läuft. Reif für `main` nach Lauf. |
| B | Umhang | Vorarbeit v2 fertig (alle zehn Körper ohne Durchstich); Einbau nach Roben, eigener Testbuild mit Prüffragen. |
| C | Sammeln (Mainz) | `3fcfc345dc`, `sammeln_568` am Bauserver grün. Reif für `main`. |
| C | Ruf im Dorf | `7bf7506d90`, Texte vom Chef freigegeben, Linux 235/0. Reif für `main`. |
| C | Tote Fertigkeiten | Entschieden: markieren, nicht sperren; Bergbau fehlt noch in der Liste. |
| C | Lehrmeister-Kern | Texte geschrieben, warten auf Chef (Probe am Ende von Geselle, fünf Titel). Code nicht begonnen. |
| C | Balance | Taktik-Testspieler gemessen (`c31e83bc7b`): Kapitel schaffbar, Grak ist Stufenwand, Krogg zu leicht; fünf Vorschläge beim Chef. Fehler Stab gegen Skelett in Arbeit. Schwierigkeitsgrade nicht begonnen. |
| D | Prüfsatz grün | Test-Korrekturen `0b8cc64b76` bestätigt (reif für `main`); Rest auf `rote-tests-2` `a0d914cb0a` im Lauf. Neu rot auf `main`: `ring_949` (echter Spielfehler, Behebung `7bcd9aeff9` im Lauf). Drei Tests reißen nur die Zeitgrenze. Welt-Tests (Offenbach `0f3ca879b9`) im Lauf, Tippen bestätigt. |
| D | Release-Bau | `0a656726ba`, Blutstufe „Dezent“ mit Test; sieben Punkte warten auf Chefworte (Kennung, Netz für Gradle, Schlüssel). |
| D | Lade-Werkzeug | neu: `0ac09ebfcb` fängt Netzabbruch beim Bau ab. Reif für `main`. |
| E | Store & Recht | unverändert; Store-Text liegt als Entwurf beim Story-Profil. |

### (ALT, Stand 24.12. mittags, ersetzt durch die gültige Tabelle oben) Block A: Kern-Welt, Story & Atmosphäre (Kapitel 1)
| Code | Abnahme | Punkt & realer Stand (`main` `d83103365a`) |
|---|---|---|
| `[M]` | `[ ]` | **Alle 8 Orte begehbar** (`2.14` begehbar `[x]`, aber „Ort fertig“ `4.3` noch offen `[ ]`) |
| `[M]` | `[ ]` | **Hauptquest Kapitel 1 durchgängig** (`2.15` Stationen `[x]`, Zufallsspieler ab Station ohne Hänger; Chef-Komplettdurchlauf `4.10` offen) |
| `[M]` | `[A]` | **Alle Gegnerarten von Kapitel 1** (Tag & Nacht, inkl. Krogg, Grak, Grimmzahn; `2.13` `[x]`) |
| `[M]` | `[ ]` | **Tageszeiten-Licht, Laternen-/Fensterlicht, Dorfnebel, Thessa-Platz, ausgebrannte Schmiede, Marktplatz-Belebung** *(Teile einzeln abgenommen; Gesamtpunkt `4.3` im Projektplan offen)* |
| `[M]` | `[A]` | **Flüsterwald-Teichleben (`O6`), Fußspuren & Blutlachen (`W4`), Bodenleben & Nebelkrähen (`W26`)** *(im Projektplan unter Orte/Welt `[x]`)* |
| `[M]` | `[ ]` | **Musik je Ort & Tageszeit, Bossmusik, Schritte je Boden, Raumhall, Höhlenklang, Gegnerstimmen** *(Teile einzeln abgenommen; Gesamtpunkte `4.6`/`4.7` im Projektplan offen)* |
| `[M]` | `[ ]` | **Intro-Bilder (Tusche + `intro_2`-Tanne) & Tempelbilder 1, 4, 5** (`3d5d5a336d`; *Teile einzeln abgenommen; Gesamtpunkt `4.5` im Projektplan offen*) |
| `[~]` | `[ ]` | **Tempelbild 2 (Runde 3)** – Bild auf Telegram, noch ohne Daumen und ohne Einbau-Zweig |
| `[~]` | `[ ]` | **Neue Dorf-NPCs (`npc_stufe4_v2`, 13 Figuren mit Augenfix & Relief)** – auf `claude/gemini-npc-einbau` (`0c751e12db`), 3 eigene Bauserver-Tests rot (`schweben_531`, `durchstich_1631`, `blick_2179`) |
| `[~]` | `[ ]` | **Neue Magier- & Tempel-Roben (`v8c2`)** – auf `claude/gemini-roben-einbau` (`138cf678e3`); Kloster-Robe ok, Magier-Robe im Rennen in Nacharbeit (`Auftrag 15b`) |
| `[~]` | `[ ]` | **Katze & Dorfhund (`O1`, `O2`, `W11`, `W21`)** – Katze auf Zweig `e941f30fb9` (Schlaflage `18c` + Katzenlaute `Auftrag 24` laufen); Hund-Gestalt + **3** Hundelaute (Bellen, Winseln, Knurren) abgenommen, **Hecheln leiser offen**, Schnüffeln entfällt; Hund-Einbau über Kaufrepo offen |
| `[ ]` | `[ ]` | **Wetter im normalen Spiel aktivieren (`W3`)** – aktuell nur Testschalter (`wetter.gd:12`) |
| `[ ]` | `[ ]` | **Story-Konsistenz-Quickfixes (`STORY-PLAN-K1.md`)** – Texte über Homer: Aldric/Steinkreis-Auge, Gwenna-Trauer, Lyra-Begrüßung, Kapitelende-Ton + Hinweis „Spielstand zieht nach K2 um“ |
| `[ ]` | `[ ]` | **Schenken-Sync (`W12`) & Rudel auf Karte (`W10`)** – Borin-Becher im Sitzen / Rowena-Wischen + Rudel-Folgen *(Wertung-Hebel, kein Blocker)* |

### (ALT, Stand 24.12. mittags, ersetzt durch die gültige Tabelle oben) Block B: Kampf, Magie & Ausrüstung
| Code | Abnahme | Punkt & realer Stand |
|---|---|---|
| `[M]` | `[ ]` | **Kerbenkampf (14×10-m-Arena), Vorschau, Draufsicht, Kerbholz unten, Deckung, Durchbruch, Flucht, Schnellkampf, Funke & Trinken, Blutstufen** *(Einzelpunkte `(5)`–`(7)` `[x]`, Gesamtpunkt `2.3` im Projektplan noch offen)* |
| `[M]` | `[ ]` | **Physikalischer Waffenkontakt (`claude/kontakt-ebene`) & Kampf-Reste 3–6b (`0725f8843d`)** – auf `main`, Kerntest grün (`51554034101`), **Handy-Test durch den Chef noch offen** |
| `[~]` | `[ ]` | **Magier-Zauber-VFX (`Glutstrahlen v3` & `Flammenfächer`)** – Probe abgenommen, Einbau gestartet (`Auftrag 22`, `claude/gemini-zauber-einbau`, ungekürzt nach Chefwort) |
| `[ ]` | `[ ]` | **Kamera „Schütze am Rand“ (`8`)** – ferne Schützen nicht per `0,8`-Zoom alles klein drücken lassen |
| `[ ]` | `[ ]` | **Kampf-Wucht & 3-Varianten (`KAMPF-AUDIT-ERGEBNIS.md`)** – 30–40 ms Hitstop bei Krit/schwerer Parade + Stahl-auf-Stahl-Klang (`W4`), Bogen-Schuss (1 → 3 Clips), 6 Gegner-Kits mit nur 1 Parade-Clip, Axt-Spur (16) + Boss-Aufprallstaub |
| `[ ]` | `[ ]` | **Rücken-Umhang (`552`)** – Stand heute: Platz ruht (`held.json:324` `"plaetze_aus": ["CLOAK"]`); Entscheidung „nach Roben für 1.0 probieren vs. für 1.0 geparkt lassen“ siehe Abschnitt 6 *(wenn geparkt: Wehrmantel aus Spinnen-Beute streichen)* |
| `[ ]` | `[ ]` | **Laden-Icons & Katalog-Reste (`3.8`, `2.3c`)** – 4 geliehene Kleidungs-Icons (Wams, Magierjacke, Stulpenärmel, Weite Ärmel), Steinhaut-/Berserkertrank im Kampf wirksam, fehlende Stufe-2-Waffenmodelle |

### (ALT, Stand 24.12. mittags, ersetzt durch die gültige Tabelle oben) Block C: Spielschleife, Balance & Einstieg (erste 5 Minuten)
| Code | Abnahme | Punkt & realer Stand |
|---|---|---|
| `[M]` | `[A]` | **Charaktererstellung ohne Klassen (`1.1` `[x]`), Erfahrung/Stufe (`1.3` `[x]`), Erholung & Tragkraft (`2.9` `[x]`)** |
| `[M]` | `[ ]` | **Reparatur-Basis (`3.5`), Bestiarium & einheitliche Menüs/Erklärtexte nach Leitfaden** *(Teile einzeln abgenommen; Gesamtpunkte `3.5`/`4.5` im Projektplan offen)* |
| `[~]` | `[ ]` | **Sammeln über Aktionsknopf (`3.4`, Mainz)** – auf `claude/mainz-sammeln-aktionsknopf-7ea2fe`, Zwergbilder 👍, eigener Bauserver-Test `sammeln_568` noch rot |
| `[~]` | `[ ]` | **Tote K1-Fertigkeiten in Erschaffung (`1.2`)** – `erschaffung_brs.gd:157–158` markiert schon Illusion, Beschwörung, Angeln, Runenkunde; **Bergbau fehlt noch** + klären ob hart sperren statt nur markieren |
| `[~]` | `[ ]` | **Ruf im Dorf (`3.3`, Nürnberg)** – gebaut auf `claude/nuernberg-ruf-im-dorf-ae6932` (`8e1634d4d7`, 17 Dateien + `ruf_33.gd`), wartet auf Chef-Wort zu Texten & 2 Befunden |
| `[ ]` | `[ ]` | **Schlanker Lehrmeister- & Gesellen-Kern (`2.6`, `3.1`)** – 1 Anwärter-Einladung + 1 Gesellen-Bewährungsprobe je Kernstil *(braucht zuerst Texte von Homer)* |
| `[ ]` | `[ ]` | **Schwierigkeitsgrade (`2.4`) & echte Kapitel-1-Balance (`2.5`, `2.12`)** – Schwierigkeitsgrad im Code noch nicht vorhanden; zusätzlich zum Zufallsspieler (`2.2`) einen **Taktik-Testspieler** bauen, um echte Herkunfts-Balance (v. a. Zauberlehrling & Schmiedelehrling!) gegen Krogg/Grak/Grimmzahn zu messen |
| `[ ]` | `[ ]` | **Erste-5-Minuten-Blindtest (Onboarding)** – 2–3 Fremdtester spielen lassen und *nur dort* einen knappen 1-Zeilen-Hinweis ergänzen, wo sie wirklich stocken |

### (ALT, Stand 24.12. mittags, ersetzt durch die gültige Tabelle oben) Block D: Technik, Bauserver, Performance & Release-Bau *(höchste Priorität!)*
| Code | Abnahme | Punkt & realer Stand |
|---|---|---|
| `[M]` | `[ ]` | **Ladebilder & Vorlader** (Pico: `Weiter (cave)` erstes Bild nach `2777 ms` statt `6087 ms`, Beleg: `docs/entwurf/t314-gemeinsam.md:38`; *Teile einzeln abgenommen, Gesamtpunkt `4.1` offen*) |
| `[M]` | `[ ]` | **Namenswächter (`regelcheck.py --namen`) & englischer Vollständigkeitstest (`englisch_49`)** *(Teile einzeln abgenommen; Gesamtpunkte `4.8`/`4.9` offen)* |
| `[~]` | `[ ]` | **Voller Prüfsatz am Bauserver wieder grün (Blocker!)** – seit mind. 15.12. rot (`dreh_1072`, `hieb_844`, `wolf_mess_438`, `punkte_2147`, `menue_test`, `ausholen_1000`); Ursachen belegt (`ergebnisse\bauserver-23-12\ursachen.md`), 4 Test-Fixes laufen in `Auftrag 25`; 3 echte Fehler (`hieb_844`, `dreh_1072`, `wolf_mess_438` – *laut Gemini-Testwache, von Bello nicht nachgemessen*) folgen als eigene Aufträge |
| `[~]` | `[ ]` | **Spielstand-Kompatibilität über Updates** – Grundlage da (`spielstand.gd:23–27`, `golden/spielstand_v1.json`), End-to-End-Migrationscheck vor 1.0 |
| `[~]` | `[ ]` | **Eigenes Arbeitspaket „Release-Bau (AAB)“ – Stand 24.12.: vorbereitet auf `claude/rostock-release-bau-746233` (`fe041b7b27`: Testmodus-Sperre mit Test, Preset, Release-Schritt von Hand); Release-Schritt nie gelaufen, wartet auf Chefworte (Kennung, Netz für Gradle, Schlüssel) – (`622`, Blocker mit Vorlauf!):**<br>• Release-Export als **signiertes AAB** statt `--export-debug` APK (`.github/workflows/godot.yml:1231–1249`) + Upload-Key sicher außerhalb des Repos<br>• **App-Kennung korrigieren:** `de.bornim.game` statt `de.bornim.game.godot` (`godot/export_presets.cfg:28` – im Store endgültig!)<br>• **Steigende Versionsnummer** statt fest `version/code=1` (`export_presets.cfg:26–27`)<br>• **Architekturen:** `x86_64` aus, `arm64-v8a` / `armeabi-v7a` sauber setzen (`export_presets.cfg:20–25`) + Android Ziel-API-Stufe prüfen<br>• **`TEST`-Reiter im Release-Bau hart sperren:** aktuell für jeden Spieler per 7× Tippen aufs Logo freischaltbar (`hauptmenue.gd:400,471`, `menue.gd:136`, `testmodus.gd:23,31`) |
| `[ ]` | `[ ]` | **ASTC-4×4-Texturkompression + VRAM-Doppelhaltung (`4.1`)** – `bildlager.gd` aus `claude/technik-1270.7-texturen-laub` nachziehen; **Reihenfolge:** nach NPCs & Roben erst Baseline am A56 messen → ASTC einbauen → Tusche-Kanten am Bild prüfen → Vergleichsmessung |
| `[ ]` | `[ ]` | **Geräte-Profiling & Chef-Komplettdurchlauf (`4.1`, `4.10`)** – Pass-Profiling am **Samsung Galaxy A56** (USB/ADB), APK-Gegenprobe am **Poco X8**, **Chef spielt Kapitel 1 einmal komplett am Stück ohne Testmenü durch** |
| `[ ]` | `[ ]` | **Englischer Stil-Check (`4.9`)** – sprachliche Politur (nicht nur Vollständigkeit) für Store-Text, Intro, Hauptmenü, Rowena, Aldric & den ersten Kampf |

### (ALT, Stand 24.12. mittags, ersetzt durch die gültige Tabelle oben) Block E: Google Play Store & Recht (`5.1`) – *läuft parallel!*
| Code | Abnahme | Punkt & realer Stand |
|---|---|---|
| `[M]` | `[ ]` | **Webseite `bornwire.de` live** (DE & EN, Impressum, Datenschutz, Google-Bestätigungsdatei) & **Lizenzabgleich Kaufpakete** *(Teile einzeln abgenommen; Gesamtpunkt `5.1` offen)* |
| `[ ]` | `[ ]` | **Offene Rechts-/Lizenz-Reste schließen:** Protofactor-„protected form“ (APK/PCK) prüfen; Lizenz `toon.gdshader:115` klären; **Musik-Lizenz für Trailer/Werbung prüfen**; `docs/vorgang/142.4.md` (Klarnamen/D-U-N-S) vor Repo-Sichtbarkeit bereinigen |
| `[ ]` | `[ ]` | **Google Play Console & Organisation:** Search Console bestätigen, Kontotyp Organisation / D-U-N-S & Händlerstatus finalisieren |
| `[ ]` | `[ ]` | **Website & Store-Messaging schärfen:** Prominent oben auf `bornwire.de` & im Store: *„Kapitel 1 komplett kostenlos · 100 % offline · keine Datenfallen · keine Werbung · kein Pay-to-Win“* |
| `[ ]` | `[ ]` | **Store-Assets & Altersfreigabe ab 16:** 6–8 starke Screenshots + 30–45-s-Trailer + Feature-Grafik + IARC-Fragebogen *(Standard-Blutstufe beim Erststart festlegen!)* + Datensicherheit |
| `[ ]` | `[ ]` | **Geschlossener 14-Tage-Test (12 Tester) früh starten:** Sobald Release-Bau (AAB) + stabiler Spielstand stehen, 14-Tage-Takt anlaufen lassen *(vorab klären, ob Build-Updates während der 14 Tage mitzählen)* |

---

## 4. Vorschlag für eine feste Abarbeitungs-Reihenfolge *(Entscheidung siehe Abschnitt 6, Punkt 6)*

1. **Welle 1 – Fundament & Sichtbarkeit (jetzt):** Vollen Bauserver-Prüfsatz wieder grün machen (`Auftrag 25` + 3 echte Fehler) · optionaler Zwischen-Handy-Test auf heutigem `main` · **parallel:** Play-Console/Organisation & Arbeitspaket **Release-Bau (AAB)** anstoßen.
2. **Welle 2 – Offene Fertig-Pakete abschließen:** `npc_stufe4_v2` (3 rote Tests fixen), Magier-Robe (`15b`), Sammeln (`mainz`, `sammeln_568`), Ruf (`nuernberg`), Zauber-Einbau (`Auftrag 22`), Tempelbild 2. Danach **Baseline-Messung A56 + ASTC 4×4 (`bildlager.gd`)**.
3. **Welle 3 – Spielschleife & Kampf-Polish:** Homer liefert die wenigen K1-Texte (Lehrmeister, Story-Quickfixes, Kapitelende-Satz, Store-Text) → Lehrmeister-Kern (`3.1`), Bergbau-Sperre (`1.2`), Schwierigkeitsgrade + Taktik-Testspieler (`2.4`/`2.5`), Kampf-Kamera (`8`) + Hitstop/Stahlklang/3-Varianten, Wetter im Spiel (`W3`).
4. **Welle 4 – Komplettdurchlauf, Blindtest & geschlossener Test:** Chef-Komplettdurchlauf (`4.10`) auf A56 & Poco X8 + 2–3 Fremdtester (Onboarding) + englischer Stil-Check → **14-Tage-Play-Store-Test starten**.
5. **Parallel in der Werkstatt (blockiert Welle 1–4 im Spielcode nicht):** Katze, Hund & Tierlaute (siehe Abschnitt 6, Punkt 6); Schenken-Sync (`W12`) & Rudel (`W10`) nach Welle 3.

---

## 5. Bewusst verschoben auf Update 1.1 / Kapitel 2 (Scope-Schutz!)

- **Kampf-Erweiterungen:** Armbrust (`7b`), Fernkampf-Gegenschlag & Entfernungs-/Zuggewicht-Umbau (`7c`, Fragen 154/155), „Kulisse spielt mit“ (`7d`), Wurfmesser im Kampf (`954a.8`), gleitendes Kippen der Weltkamera (`149`/`150`).
- **System-Tiefe ab Kapitel 2:** Fertigkeiten ab Rang Meister (50–100), Bergbau, Angeln, Runenkunde, Illusion, Beschwörung, 2./3. Pfad-Prüfungen & Spezial-Unterpfade, eigenes Schmieden/Schneidern/Verzaubern, **Tiere beruhigen / Tierbegleiter (`3.6`)**, tiefes Schleich-/Sichtkegel-System.
- **Kapitel-2-Welt & Inhalte:** Prozedurale Dungeons (7–12 Kammern), Südstraße, Rabenschanze, Schilfrode, Graumoor, Aschfurt, Schnellreise, graue Großkatze, sechstes Volk (Aschgeborene), Borins wiederaufgebaute Schmiede.
- **Interne Nacharbeiten:** Code-interne SRD-Aufräumung (`6.1`), 3D-generierte Item-Icons (`476`).

---

## 6. Entscheidungen des Chefs *(alle 6 Punkte entschieden am 24.12., 12:41 – über Game Director an Bello gemeldet)*

1. **Handy-Testbuild jetzt auf heutigem `main`?** → **Entschieden: JA** *(„Nummer 1 ja, halte das nach.“)* – einmal auf heutigem `main` am Handy testen, bevor NPCs, Roben und Umhang dazukommen.
2. **Rücken-Umhang (`552`):** → **Entschieden: erst im Testbuild zeigen, dann entscheidet der Chef** (Chef 24.12. an Bello: „Ich will den Umhang einfach mal in irgendeinen Testbild sehen und dann sehen wir ja mit ordentlichen Testfragen dazu und dann sehen wir ja, ob er taugt oder nicht taugt oder ob man erst die 1.1 Version packen oder ob man in Kapitel 2 packen.“) – Einbau auf Zweig nach den Roben, eigener Testbuild mit Prüffragen; nicht für 1.0 beschlossen.
3. **Story-Texte Kapitel 1 (Story-Profil, früher „Homer“):** → **Entschieden: KLARER AUFTRAG AN STORY-PROFIL** *(„klarer Auftrag an das Profil zum Storyschreiben, der soll das machen“)* – liefert zügig die wenigen K1-Texte (Lehrmeister, Story-Quickfixes, Kapitelende-Satz, Store-Text); kein 80-Stunden-Blocker.
4. **Standard-Blutstufe beim allerersten Spielstart (für IARC-Altersfreigabe ab 16):** → **Entschieden: `Dezent`** *(„4 Standard Dezent passt.“)* – `Deutlich` & `Aus` bleiben jederzeit im Menü wählbar.
5. **Übernahme der Leitplanken (Abschnitt 2) in den großen `docs/PROJEKTPLAN.md`:** → **Entschieden: JA** *(„5 ja.“)* – nach kurzer Bestätigung direkt gegenüber Bello verbindlich für alle Sitzungen.
6. **4-Wellen-Reihenfolge (Abschnitt 4) + Katze, Hund & Tempelbild 2 parallel:** → **Entschieden: JA** *(„6 ja.“)* – vier Wellen gelten strikt für Spielcode und Bauserver-Läufe; Werkstatt rundet Katze, Hund & Laute parallel ab.

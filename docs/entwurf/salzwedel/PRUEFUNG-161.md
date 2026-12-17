# Prüfung Umbauplan 161 (17.12., 08:21)
Zwei unabhängige Prüfer am Code, Stand ae40144: P1 Lücken, P2 Ablauf. Kernfunde von Salzwedel nachgesehen (godot/.gitignore:4 `daten/*`; godot.yml:122 erzeugt figuren.json; figuren.py liest SHOP_STOCK).

## Ablauf (P2)
1. Einfrieren erst in Schritt 7, Schritte 2–6 brauchen es vorher. figuren.json wird bei jedem Bau neu erzeugt (godot.yml:122) und ist von git ausgeschlossen. → Neuer Schritt 0: Quelle `tools/figuren/figuren.json` (heute schon Handquelle für Hintergründe), Bau kopiert nur noch wie bei gegenstaende.json (godot.yml:125).
2. Abgeleitete Felder (masse, klangdateien, sonder_im_code, erfahrung_basis, beute_dinge …) würden mit eingefroren → neue Dopplung. → Vor dem Einfrieren je Feld „gepflegt“ oder „abgeleitet“; Abgeleitetes prüft nur das Werkzeug.
3. Schritt 1 bricht den Bau: figuren.py liest SHOP_STOCK usw. aus geschichte.gd (figuren.py:467–487). → Code-Listen erst nach Schritt 0 löschen.
4. Schritt 1 ändert die Simulation: 9 Tierteile fehlen im Katalog, Giftdrüse 20 gegen 30. → Erst Teile anlegen, Preise klären, Abweichung dem Chef vorlegen.
5. 16 Tabellen in werte.json stehen unter „Wolf“ statt „wolf“ (u. a. kerbe.tempo_gegner, 12× arena, merkmale.rudel). → Zuordnung Name→Kennung bleibt bis zuletzt; kerbe-Tabellen in den Plan.
6. Schritt 4 greift in figur.gd/kampfort.gd (Kampfarbeit läuft, 5 Kampf-Commits 16.12.). → Teilen: 4a ohne Kampfdateien jetzt, 4b mit Schritt 5 nach „Kampf fertig“.
7. „Größe einmal entscheiden“ (Grimmzahn 1,75 gegen 2,45) ändert das Bild. → Erledigt (Salzwedel 08:25): kein Widerspruch. 1,75 ist der Maßstab gegen den Wolf (figur.gd:64 = kaufwolf.py:28), 2,45 m die Höhe daraus. Chef 16.12., 15:14: Grimmzahn bleibt so. Nur die Doppelung Code/Bau wandert in den Katalog.
8. Testmaßstab zu grob: grüne Tests beweisen keine Wertegleichheit. → Vor jedem Schritt Abzug als JSON (Tabellen.lade, Brs.monster, Läden) und vergleichen.

## Lücken (P1)
9. godot/.gitignore `daten/*` sperrt figuren.json. → In Schritt 0 Quelle unter tools/ (wie gegenstaende.json), keine Ausnahme nötig.
10. Weitere Felder je Figur ohne Ziel: angriffe/gang/fern_je_art, reichweite_je_figur, schussweite_je, absichten.je_art, grund_je_art, fx.monster. → Liste mit Zielort an Schritt 4/5.
11. Weitere Simulationswerkzeuge lesen W["monster"]["Wolf"] oder grundformen: glut.py, glut2.py, handgemenge.py, abstand_2170*.py, stufe644a.py, draufsicht_2188.py u. a. → In Schritt 1/4 alle mitziehen.
12. held.json grundformen hat mehr als Flags (de/en, geschlecht, gewicht, reichweite), grundform_reihe bestimmt die Beutereihenfolge (beute.gd:34). → Alles samt Reihenfolge übernehmen.
13. Weitere Gegenstandswerte: kampftraenke (Steinhaut, Berserkertrank fehlen im Katalog), wirtschaft.ausruestung, welt.heilung, einzelstuecke (werte.json und texte.json), rezepte. → Tabelle A ergänzen.
14. figurenpruefung.py im Bau (godot.yml:110) prüft gegen werte.json kennungen. → Mit figuren.py zu einem Prüfer zusammenlegen.
15. Tests figurenkatalog_442, katalog_test hängen an der alten Quelle. → Ausdrücklich in Schritt 0/7.
16. Spielstand speichert Kennungen (zustand.gd:77, 134). → Regel: Kennungen bleiben unverändert; spielstand_test je Schritt.
17. Mehrere Zeilenangaben veraltet (aus dem Ökonom-Bericht 13.12. übernommen, z. B. mars.gd WISSEN_GEGEN 3258 statt 2900). → Konstantennamen statt Zeilen.

Verworfen: P1 „Umzug tools/→godot/daten fehlt“: kein Umzug nötig, tools/ bleibt Quelle, der Bau kopiert (godot.yml:125).

## Neue Reihenfolge
0 Figurenkatalog einfrieren (Quelle tools/figuren/figuren.json, nur Gepflegtes, Bau kopiert, ein Prüfer, Abzugsvergleich) · 1 Gegenstände (fehlende Teile anlegen, Preise klären) · 2 Beute · 3 Leute/Dorftiere · 4a Monster ohne Kampfdateien · nach „Kampf fertig“: 4b (figur.gd, kampfort, Kits, streuner) und 5 Gemessenes samt arena/kerbe nach Kennung · 6 Held/Söldner · 7 Zuordnung Name→Kennung entfernen, wenn grep keinen Zugriff mehr zeigt.

## Zweite Prüfung (Fassung 3, 17.12., 08:3x): P3 offene Frage, P4 Ablauf; in Fassung 4 eingearbeitet
18. Bestiarium liest aus figuren.json auch schwaeche, staerke, gebiete, rolle (bestiarium.gd:57); Einfrieren auf einmal ließe es leer. → Schritt 0: Bau erzeugt weiter, Felder wechseln je Schritt.
19. Prüfwerkzeuge brechen in Schritt 1–4a (figuren.py:310–315 SystemExit; figurenpruefung.py im Bau und Commit-Haken). → Regel je Schritt: Prüfer im selben Commit mitziehen.
20. Schritt 1 berührt Kampfdateien: kampfort.gd:2923 WAFFE_GRUPPE, aufruf.gd:177 grundformen, mars.gd kampftraenke. → Hüllen bis 4b.
21. aufruf.gd, mars.gd sind laufende Kampfdateien (Commits 16.12.). → nach 4b.
22. Schritt 2: Simulation ändert Werte zwangsläufig. → 2a Spiel (Abzug gleich), 2b Simulation nach Chefwort.
23. Abzugswerkzeug fehlt. → Erster Teil von Schritt 0.
24. Fehlende Leser: figurenbilder.sh:27, katalog_kampf_2188.gd, draufsicht_2188.py, gegenstaende.py:62 (Spalten), Tests reparatur_35/knopf_bild_842/pim_verband_842 (SHOP_STOCK), absichten.grund_je_art, Brs.begleiter. → Je Schritt genannt.
25. Tabellen oben widersprachen Fassung 2 (grundformen löschen, einfrieren), Zeilen WISSEN_GEGEN/RUHE_LAUT/TIERLAUT falsch. → Berichtigt.
26. Vermutung: Bau-Cache auf Katalog = lange Neubauten bei jedem Text. → leute.json bleibt Bauquelle.

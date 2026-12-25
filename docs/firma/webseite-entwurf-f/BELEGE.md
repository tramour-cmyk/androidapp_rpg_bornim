# Entwurf F: Belege der Sachaussagen

Stand: 25.12.2026, gelesen auf `origin/main` (`b1b912c8f0`). Nur gelesen, nicht im Spiel nachgespielt.
Grundlage der Seite: Geminis Entwurf E v3 (`3897ced810`), dazu aus Entwurf D Dorfleben und Fußspuren. Das Tempelbild 2 aus D ist wieder heraus (Chef lehnt es ab, über Bello 25.12.).

| Aussage auf der Seite | Beleg (Datei:Zeile) | Hinweis |
|---|---|---|
| Kein Idle-Game | kein Fortschritt ohne Spielen gefunden; Autopilot im Kampf `godot/regeln/mars.gd:450` (ab Werk aus), Knopf `godot/kampf/kampf_ui.gd:1269–1279` | **Offen für Bello:** „Held Auto“ kämpft die Züge allein (nie gegen Bosse, hält unter einem Drittel Leben an), „Schnell“ spielt leichte Kämpfe durch (`kampf_ui.gd:1204–1213`). |
| 3D-Welt zum Drehen und Zoomen, rundum (360°), mit zwei Fingern | `godot/skripte/steuerung.gd:575–584`, `godot/skripte/kamera.gd:113`, `:134–136` | Zoom von 3,4 m bis 10,2 Kacheln Bildbreite (`kamera.gd:7–8`). |
| … im Dorf wie im Kampf | `godot/kampf/kampf_ui.gd:299–303`, `:348–362`, `godot/kampf/kampfort.gd:1692–1704` | Im Kampf nur im eigenen Zug. |
| von Anfang an fürs Handy gebaut | `godot/project.godot:34` (hochkant) | |
| 5 Völker: Mensch, Elf, Zwerg, Hügelvolk, Orkblütiger | `tools/sim444/werte.json:591–595`, `godot/skripte/erschaffung_brs.gd:42–48` | Englische Namen aus `erschaffung_brs.gd:46–47`. |
| 8 Orte in Kapitel 1, vom Dorf Bornim bis in die Blutzahnhöhle | `godot/daten/karten.json:187`, `:808`, `:860`, `:894`, `:927`, `:970`, `:1264`, `:1640` | Acht Karten, vier davon Innenräume im Dorf. Chef 25.12.: „Alle 8 Orte begehbar“ (über Bello). |
| Deutsch & Englisch, im Spiel umschaltbar | `godot/skripte/menue.gd:2059–2060`, `godot/skripte/hauptmenue.gd:389` | Mitten im Kampf nicht belegt. |
| 4 Spielstände, vier Plätze für Helden | `godot/skripte/spielstand.gd:7`, `godot/daten/texte.json:636` | Chef 25.12.: bleibt. |
| Monster streifen sichtbar durch Wald und Höhle | `godot/skripte/herde.gd:36–54`, `:117–199` | |
| Wer von hinten angreift, schlägt zuerst | `godot/skripte/herde.gd:128–130`, `:270–271`, `godot/daten/texte.json:467` | |
| Im hohen Gras und in der Höhle lauert mancher Hinterhalt | `godot/skripte/herde.gd:323–340`, `godot/daten/texte.json:467` | Deshalb ist „Keine Zufallskämpfe“ gestrichen. |
| Nachts Skelette und Zombies im Wald | `godot/daten/karten.json:1239–1242`, `:1613–1616` | Chef 25.12.: bleibt. Ghule nur im Tiefen Wald. |
| Musik in Dorf und Wald nachts eine andere | `godot/daten/klang/musik_tageszeit.json:3–10`, `godot/klang/klang.gd:239–247` | Wechsel mit dem nächsten Stück. |
| Pim, Bram, Gwenna und Liska haben ihren Tagesablauf | `godot/daten/karten.json:167–185`, `godot/skripte/leute.gd:330–352` | Nur diese vier. |
| Regen und Gewitter ziehen von selbst auf | `godot/skripte/wetter.gd:123–146`, `godot/daten/wetter.json:239–250` | |
| Im nassen Boden bleiben Fußspuren | `godot/regeln/spuren.gd:137–146`, `godot/skripte/wetter.gd:518–537` | Verblassen nach zwei Minuten. |
| Über jedem Gegner steht, was er vorhat; wie viel du siehst, hängt an der Wahrnehmung | `godot/daten/texte.json:482`, `godot/kampf/kampf_ui.gd:3577–3613` | Wortlaut der Spielhilfe. |
| Draufsicht: Figuren, Hindernisse, Ausgänge; wie weit du laufen kannst | `godot/daten/texte.json:496`, `godot/kampf/vorschau.gd:282–300`, `:349–360` | „Reichweite“ in E war die Laufweite, „Deckung“ steht an der Trefferchance; beides umformuliert. |
| Angriff oder Abwehr; Figur weicht aus, pariert oder hebt den Schild | `godot/daten/texte.json:603` | Die Abwehrart wählt die Regel. |
| Gift, Brand und Blutung wirken nach | `godot/regeln/mars.gd:2188–2222`, `godot/daten/texte.json:508` | |
| Blut stellst du selbst ein | `godot/skripte/menue.gd:2070–2073` | Aus, Dezent, Deutlich. |
| Keine Klasse zu Beginn; was du benutzt, wird besser | `godot/daten/texte.json:455`, `:562`, `godot/regeln/brs_fertigkeit.gd:3–7` | |
| Wer zu tief in den Met schaut, kämpft schlechter | `godot/skripte/rast.gd:10`, `:80–88`, `godot/regeln/mars.gd:1774–1776` | Ab dem fünften Met. |
| Kräuter sammeln | `godot/skripte/spiel.gd:1110–1134`, `godot/daten/sammeln.json:6–8` | |
| Fleisch am Lagerfeuer braten | `godot/skripte/rast.gd:72–77` | Geschieht beim Rasten am Feuer. |
| Tränke bei Kräuterfrau Morwen | `godot/skripte/geschichte.gd:184–194`, `godot/daten/texte.json:164` | |
| Zimmer im Gasthaus | `godot/skripte/rast.gd:12`, `:50–54` | |
| Bestiarium nur mit Kreaturen, gegen die du gekämpft hast | `godot/skripte/bestiarium.gd:3–5`, `:29–45` | E schrieb „begegnet“; Sehen allein reicht nicht. |
| Chronik hält fest, was geschah | `godot/skripte/chronik.gd:3–23` | Zwölf feste Einträge. |
| Geschichte (Überfall, Lyra, Sonnenamulett, hundert Jahre, Flüsterwald, Höhle, Grak) | `godot/daten/texte.json:201`, `:210`, `:237`, `docs/STORY-ROTER-FADEN.md:57–65` | Der Graue Prophet ist gestrichen (verrät das Ende). |
| Kein Internet, Standort, Kamera, Mikrofon, Kontakte, Dateien, Werbe-Kennung | `godot/export_presets.cfg:1–37` (keine `permissions/…`-Zeile) | Manifest des Release-Baus noch nicht geprüft (`docs/PROJEKTPLAN.md:226`). |
| Keine Werbung, nichts zu erkaufen | kein Werbe- oder Kaufcode im Bau | Kapitel 1 kostenlos ist Zusage des Chefs. |

## Gestrichen oder geändert gegenüber E v3

- „Keine Zufallskämpfe“ (zweimal): stimmt nicht, siehe Hinterhalt.
- „kippen“ (dreimal): Die Neigung der Kamera ist fest (`godot/skripte/kamera.gd:20`, `:146`).
- „37 Fertigkeiten“ (zweimal): 37 stehen im Regelwerk, 13 davon sind in Kapitel 1 ohne Wirkung (`tools/sim444/werte.json:599–614`).
- „Der Wolf duckt sich zum Sprung, der Hauptmann holt aus“: passt nicht zu den Bildern (Goblins bei Nacht).
- „Fackeln, Feuer und Fenster sind das einzige Licht“ und „Tiere hörst du erst, wenn du näher kommst“: nur teilweise belegt, entfallen.
- Namen „Mira“ und „Elric“ in den Bildunterschriften: Namen der Aufnahme, keine Figuren der Geschichte.
- Eckpunkte „100 % Offline“ und „Kapitel 1 gratis“: standen schon in der Zusagen-Leiste, ersetzt durch Sprachen und Spielstände.

## Bilder und Film (Nachtrag 25.12.)

| Bild | Unterschrift | Beleg |
|---|---|---|
| Film im Teil zur Welt | (keine) | Geminis Aufnahme `kamera_3d_welt_nacht.mp4`; Drehen und Zoomen siehe oben. |
| Gasthaus | Wirtin Rowena am Tresen im Gasthaus Zum Schlafenden Greif | Geminis Aufnahme `gasthaus_neu.png`; Ort `godot/daten/karten.json:810`, Rowena `godot/daten/texte.json:132`, `:136`. |
| Tempel | Der Altar im Tempel des Morgenlichts | eigene Aufnahme mit `godot/tests/webseite_bild_probe.gd`, Osric für das Bild aus dem Raum gestellt; Ort `godot/daten/karten.json:929`. |
| Galerie: Morwens Hütte | Morwens Hütte | Bild aus Entwurf 5.1 (`tiefer_wald_ruine`); Morwen im Tiefen Wald `godot/daten/karten.json:1599`, `godot/daten/texte.json:291`. |

Aus der Seite genommen: Tempelbild 2 (gezeichnet), Standbild mit Borin, Glutstrahlen mit Leisten (dieselbe Szene wie im Kampfteil).

# Sichtung Bereich B Werkzeuge (30.11., 13:49)

Stand `main` 6beee06329 (30.11., 13:36). 79 offene Vorgänge geprüft mit `tools/vorgang.py`, `docs/vorgang/NR.md`, grep in `tools/`, `.claude/settings.json`, `.github/workflows/` und `git log`. „angelegt“ = erster Commit mit der Zeile in `docs/LISTE-VORGAENGE.md` (`git log -S`).

**Zählung:** ERLEDIGT 15 · ÜBERHOLT 4 · DOPPELT 6 · GILT 48 · UNKLAR 6 (zusammen 79)

★ = Chefwort, Chefwunsch oder Chefentscheid am Vorgang: schließt nur der Chef.

| NR | Titel kurz | angelegt | Urteil | Beleg |
|---|---|---|---|---|
| 1400 | „Geprüft an“ nennt Commits, die es nicht gibt | 16.11. | ERLEDIGT | 795ae6325 auf main; `vorgang.py`:132–152 prüft Commit auf origin; wartet nur auf „greift?“ von Diogenes (Rolle abgeschafft) |
| 1414 | Warnung Vorgangsnummer ohne Wort (meldung.sh) | 16.11. | ERLEDIGT | 5307f68d3 auf main; `meldung.sh`:101; wartet nur auf Diogenes |
| 1762 | Haken D trägt Chefwort in Vorgangsdatei | 21.11. | ERLEDIGT | 34de71832 auf main (`chefwort.py`); Abschnitte „Chefworte“ werden geschrieben (z. B. 1961.md 23.11.) |
| 1763 | lauf.py startet Sokrates bei „steckt fest“ u. a. (C) | 21.11. | ERLEDIGT | 17623dce7 auf main; `lauf.py`:1376 (1763 C) |
| 1790 | rueckmeldung: Prüfer-„ja“ bei Werkzeug keine Testbitte | 21.11. | ERLEDIGT | d526b0a68 auf main; `rueckmeldung.py`:510 |
| 1793 | startbar „nach“: Rundblick nach Wochenzählung | 21.11. | ERLEDIGT | 69abfefa0 auf main; `startbar.py`:312, 344; Wochenzählung ohnehin weg (Chef 24.11., 12:49) |
| 1853 | tagesbericht: „Wo stehen wir“ statt „Rest geschätzt“ | 22.11. | ERLEDIGT | 24a0297704 (21.11.) mit `tools/1727-SCHARF`; Tagesbericht 30.11. Zeile 3 „Wo stehen wir“; `vorratspruefung.py` gibt es nicht mehr |
| 1870 | PreToolUse-Sperre Keystore, Zugangsdaten, Force-Push, main | 22.11. | ERLEDIGT | 3ebb795801 `sperre-haken.py` (in settings.json:119); Spielcode auf main hält `commit-pruefung.py` (1765) |
| 1781 | Kaufrepo-Satz „wie es in deinem Sockel steht“ ★ | 21.11. | ERLEDIGT | fd939a5121 `lauf.py`:470–479 `KAUFREPO_SCHARF`, `1727-SCHARF` vorhanden |
| 1961 | Ford heißt Disponent ★ | 22.11. | ERLEDIGT | d5accc3cd0 (25.11.) `FESTER_TITEL` „Disponent – Büro“; Disponent-Sitzungen laufen; Rest-„Ford“ in Hakentexten = 2051 |
| 1716 | Buildzweig gehört dem Build-Macher ★ | 18.11. | ERLEDIGT | c315ec551; `buildzweig-haken.py` aktiv (settings.json:114), `ERLAUBT = ("Build-Macher", "Technik")` (B301, 26.11.); nur „greift“-Beleg fehlt |
| 2059 | erledigte Übergaben ganz ins Archiv ★ | 26.11. | ERLEDIGT | durch 2060: a09b3bcc69 (27.11., Chef „Ab nach Main damit.“), Test `schlank_2060_test.py` „Ü-Nummer und Zählung über Datei plus Archiv“ |
| 2083 | Knöpfe 👍 👎 unter Textmeldungen ★ | 29.11. | ERLEDIGT | als 2084 erledigt: Merge 49d6677b7 (Archiv 30.11., 08:22), `meldung.sh`:328, `meldung_2084_test.py` |
| 2003 | PermissionDenied-Block raus, falls keine Lehrenzeile ★ | 23.11. | ERLEDIGT | Bedingung geprüft: echte Ablehnung erzeugt Zeile (R55 25.11., R84, R118 in `LISTE-LEHREN.md`), Block bleibt |
| 423.1 | Spielerhandbuch BRS als Seite im Spiel | 01.11. | ERLEDIGT | 86ba442ab7 (15.11., 870.13) `menue.gd`:1920–1928, Platzhalter aus Regelwerten; Bereich B war falsch (Spielinhalt) |
| 1965 | WEITER nie an Planer, Prüfer, Tester ★ | 22.11. | ÜBERHOLT | Chef 25.11., 17:21 „Prüfer wie Fachkraft“ (Archiv), 2058 Planer bis drei Aufträge (Chef 👍 26.11., 16:05); offen nur noch Tester |
| 1739 | Werkzeuge der Bauliste bauen (Sammelvorgang) ★ | 20.11. | ÜBERHOLT | aufgeteilt in 1850–1870 (2cdb8aee7e); umgeschaltet 1871 (22.11.) |
| 1868 | Kennzahlen Wochenzählung: Liegezeit | 22.11. | ÜBERHOLT | Chef 24.11., 12:49 „Wochenzählung … Lass es einfach weg.“ (Archiv Z. 304) |
| 383.2 | Kosten frisch gegen groß messen ★ | 27.10. | ÜBERHOLT | 383 A (Chef 09.11., 18:05) `lauf.py`:552 `WEITER_TOKEN` 200 Tsd.; neue Messung in 2061 |
| 2054 | Werkzeugtests auf main 7× rot | 26.11. | DOPPELT | 2129 (Auftrag 30.11., 13:32, alle Tests aus werkzeuge.yml) |
| 2079 | werkzeuge.yml-Tests rot auf main | 29.11. | DOPPELT | 2129 |
| 2110 | 11 Werkzeugtests auf main rot | 30.11. | DOPPELT | 2129 (Auftrag schließt „rote außerhalb der sieben“ ein) |
| 2016 | Tagesbericht: Zählung, Rollentabelle alt | 24.11. | DOPPELT | 1969 (Rollentabelle 30.11. weiter Tom … Diogenes); Zeile 2 zählt heute (28 / 172) |
| 2116 | Bildproben ohne Vulkan im Ersatz-Renderer | 30.11. | DOPPELT | 2118 (gleicher Fund, 2118 hat Vorgangsdatei) |
| 2117 | Bildproben ohne Vulkan im Ersatz-Renderer | 30.11. | DOPPELT | 2118 |
| 2129 | Werkzeugtests auf origin/main rot | 30.11. | GILT | heute, Auftrag steht, 2129-Ü1 offen |
| 2114 | Disponent wächst ≈250 Tsd. Token je Stunde | 30.11. | GILT | heute; Teilmaßnahme 2072 |
| 2005 | lauf.py startet Planer für ruhende Vorgänge ★ | 23.11. | GILT | Chefwort 24.11., 07:24; gleiche Art 2088 (1709 trotz Ruhen gestartet, 29.11.) |
| 1954 | Chefsache-README als Dashboard ★ | 22.11. | GILT | Überblick steht (df294abb23, `ueberblick.py`); „laufende Sitzungen, wer woran“ fehlt in README |
| 1765 | Build-Werkzeug, commit-pruefung, godot.yml | 21.11. | GILT | Kern da (44eb13bf45, `ALTER_WEG = False`); Rest: `godot.yml`:9 Zweige `claude/tom-348-**`, `claude/jerry-348-**` |
| 1858 | Testbitte-Schreiber | 22.11. | GILT | kein Werkzeug; 1955 Checkliste von Hand (05046b79c9, 29.11.) |
| 1937 | Ersatz je Probelauf-Prüfung ★ | 22.11. | GILT | Rest: `probelauf.py`:952 `bereich_merken` (822), :891 `PROBEBILD`; Stichtag 06.12. |
| 1863 | werkzeuge.yml: alle Tests, tools/** | 22.11. | GILT | 16 von 89 `tools/*_test.py` fehlen (z. B. chef_fund, rotbuch, zaehlzeile); paths nur oberste Ebene (:9) |
| 1956 | lauf.py: zweite Startsperre beim zweiten Lauf | 22.11. | GILT | `lauf.py`:2533 `scharf_push`; kein Weg zum Wiederholen ohne neue Sperre gefunden |
| 1969 | Tagesbericht-Rollentabelle nur alte Rollen | 22.11. | GILT | `ARBEIT-TAGESBERICHT.md` 30.11., 07:38: Tom, Jerry, Homer, Sokrates, Perikles, Diogenes alle 0 |
| 1972 | Kennzahlen je Stunde, Tag, Vorgang ★ | 22.11. | GILT | Chefwunsch ruht bis Rundblick; Werkzeug fehlt |
| 1974 | kein Archiv bei wartender Freigabe | 22.11. | GILT | `lauf.py`:973 schützt blocked nur unter 60 Min. |
| 1975 | Verweis bl → ~/bl im Repo ★ | 22.11. | GILT | `bau_am_rechner.py`:5 weiter „ln -s ~/bl bl (im Repo …)“; Chefwunsch ruht |
| 1982 | Telegram des Chefs weckt keinen ★ | 23.11. | GILT | `reaktionen.py` holt nur beim Abruf (getUpdates), kein Wecker |
| 1990 | WECKER an archivierte Sitzung | 23.11. | GILT | `uebergabe.py`:616 liest `ARBEIT-BESETZUNG.md`; verwandt 2113 (Sitzungsliste veraltet) |
| 1995 | Kür nach Abhängigen ordnen ★ | 23.11. | GILT | Chef 23.11., 11:19; nicht gebaut, ruht |
| 1996 | Weckruf-Sperre ★ | 23.11. | GILT | Chef 23.11., 11:22; nicht gebaut (kein Treffer in tools/, settings.json) |
| 2004 | meldung.sh: Lehrenzeile Wache vor dem Senden | 23.11. | GILT | `meldung.sh`:104 `lehren.py wache-laut` vor `exit 3` (:117) |
| 2058 | Planer nimmt bis drei Aufträge ★ | 26.11. | GILT | Chef 👍 26.11., 16:05; nicht in `lauf.py`, nicht im Profil Disponent |
| 2063 | --ohne Sokrates: ARCHIVIERE der Leitung | 27.11. | GILT | kein Behebungs-Commit; wartete auf Sa 28.11., 20:00 |
| 2068 | Wache startet mit Opus statt Sonnet ★ | 28.11. | GILT | `lauf.py`:489 Sonnet nur für Disponent; Auftrag 30.11., 00:23 steht |
| 2072 | lauf.py --start: Starttext nur in Datei | 28.11. | GILT | `lauf.py`:1938 druckt alle Zeilen voll |
| 2073 | herzschlag --wache Fehlalarm | 29.11. | GILT | kein `last_fired` in `herzschlag.py` |
| 2081 | Knopf 👍/👎 sofort beantworten | 29.11. | GILT | `reaktionen.py` antwortet erst beim Abruf |
| 2088 | Planer-Starts ohne Spur, 1709 trotz Ruhen | 29.11. | GILT | kein Behebungs-Commit; Ruhen-Teil wie 2005 |
| 2092 | Disponent startet keinen eigenen Nachfolger ★ | 29.11. | GILT | Chef 29.11., 20:24 A; Profil Disponent Z. 5 „deinen Nachfolger startest du selbst“ |
| 2094 | bau_am_rechner lässt project.godot geändert | 29.11. | GILT | `bau_am_rechner.py` stellt `godot/project.godot` nicht zurück |
| 2100 | vorgang.py pruefen kennt ROUTINE_BESITZER nicht | 30.11. | GILT | Sokrates 30.11., 08:15 „2100 bleibt (Werkzeugfehler allgemein)“ |
| 2101 | notiz.sh schluckt startwarnung --pflegen | 30.11. | GILT | `notiz.sh`:90 `>/dev/null 2>&1` |
| 2102 | lauf.py liest Rolle aus Sitzungstitel | 30.11. | GILT | heute, kein Behebungs-Commit; verwandt 2119 |
| 2103 | Weiter-Haken verlangt Vorgangsliste von der Wache | 30.11. | GILT | `weiter-haken.py` nimmt Wache nicht aus (kein Treffer „Wache“) |
| 2109 | Wochentermin Wochenzählung nicht anlegen ★ | 30.11. | GILT | `startbar.py`:282 legt Termin weiter an; Chef 24.11., 12:49 |
| 2113 | Widerspruch 261.5 gegen 2080 | 30.11. | GILT | heute, drei Nachträge (5f894d7b87, eea037de5c, f0b7cd702e) |
| 2118 | Bildproben ohne Vulkan im Ersatz-Renderer | 30.11. | GILT | heute; Abbruch nur in 87d2294ef (`abzug_2034.gd`, `mess_2034.gd`) |
| 2119 | vorgang.py erkennt Prüfer am Titelwort | 30.11. | GILT | heute, kein Behebungs-Commit |
| 2120 | Wiederholrot legt Dubletten an | 30.11. | GILT | heute; Fall 2115 = 2065 |
| 2122 | bau_am_rechner --cache baut keine Dorftiere | 30.11. | GILT | `cache()` ohne Schritt „Dorftiere bauen“ (`godot.yml`:404) |
| 1666 | bau_am_rechner --cache ohne Blender | 18.11. | GILT | 542827cdb nur auf Zweig `claude/spike-1666-ohne-blender`, nie auf main |
| 1742 | notiz.sh gibt Modell und Aufwand aus ★ | 20.11. | GILT | kein Treffer „Modell/Aufwand“ in `notiz.sh`; Chefwunsch ruht |
| 1749 | Präfix je Katalog für Wortschlüssel ★ | 20.11. | GILT | Chef 20.11., 14:09; Chefwunsch ruht, nichts gebaut |
| 2014 | Sitzungstitel: 8 Themen nur ein Wort | 24.11. | GILT | `lauf.py`:903 Thema endet vor Zahlwort; ruht |
| 2047 | Spalte Frist wirkt nirgends | 26.11. | GILT | kein „Frist“ in `ueberblick.py`, `startbar.py` nur Wochentermine |
| 2050 | commit-pruefung findet Telegram-Kennung nur hinter „Nachricht“ | 26.11. | GILT | `commit-pruefung.py`:94–96 unverändert |
| 2051 | Hakentexte nennen noch „Ford“ | 26.11. | GILT | `startsperre-haken.py`:17, 72, 115, 117; `neustart-haken.py`:8 |
| 2053 | kuer_ruht prüft Laufbremse, Nachtdeckel, --ohne nicht | 26.11. | GILT | `startbar.py`:1405–1416 |
| 2061 | Neustart-Grenzen messen ★ | 27.11. | GILT | Termin 27.12. (Chef 27.11., 10:57) |
| 2070 | kein Werkzeug räumt Chefsache nach Chef-Nein | 28.11. | GILT | Einzelfall von Hand gelöscht 15b9e6b6f4 (29.11.); Werkzeuglücke bleibt |
| 2095 | Prüfer-Hinweise 2078 (Konsole, Docstring, SEITE) | 30.11. | GILT | heute, kein Behebungs-Commit |
| 1852 | Quelle ARBEIT-BETRIEB.md ersetzen | 22.11. | UNKLAR | `ARBEIT-BETRIEB.md` lebt weiter als Protokoll (118 Startsperre-Zeilen, `lauf.py` schreibt dorthin); Entscheid, ob Ersatz noch gewollt, fehlt |
| 1856 | Ende-Haken statt weiter-haken.py | 22.11. | UNKLAR | G:111 nur Votum, nie entschieden (`werkzeuge.md` „unbelegt (nicht entschieden)“) |
| 1857 | zug-index.yml Auslöser ARBEIT-*.md | 22.11. | UNKLAR | `zug-index.yml`:18 unverändert; G:502 nur Vorschlag, nie entschieden |
| 1864 | Build-Auftrag B<n> aus der Warteschlange | 22.11. | UNKLAR | Weg B<n> steht (1949), Einfrieren `buildwerkzeug.py --auftrag`; offen nur Auslöser „wann ein Build“ = Regel des Chefs, nicht entschieden |
| 1991 | Rufnamen doppelt an verschiedene Rollen | 23.11. | UNKLAR | `rufname.py`:5 „nie doppelt am Tag“; kein Behebungs-Commit, Fall nicht nachgestellt |
| D75 | Filmsperre 511 zählte Film-Pushes nicht | – | UNKLAR | D75.1 da (`probelauf.py`:869); D75.2 (`meldung.sh --film` legt ab) nicht geprüft; Besitzer Perikles abgeschafft |

## Funde außerhalb des Auftrags (nicht behoben)

- `buildzweig-haken.py`:108–109 Meldetext nennt noch „Spike“.
- `lauf.py`:1941 liest Stellung „**Ford: …**“ aus `ARBEIT-BETRIEB.md`; Kopf `ARBEIT-BETRIEB.md` „Betrieb (Ford)“, Kopf `ARBEIT-TAGESBERICHT.md` nennt Perikles und Ford.
- 1400, 1414, 1762, 1763, 1790, 1793 warten laut `vorgang.py` auf „Diogenes (greift?)“: Rolle gibt es nicht mehr, der Grund hält die Zeilen offen.

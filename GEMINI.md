# GEMINI.md – Leitfaden für Chroniken von Bornim

Du arbeitest im Projekt **Chroniken von Bornim** (Android-RPG, Godot 4.7.2 Forward Mobile, Blender 5.2.3, WSL Ubuntu; Zielgeräte Samsung Galaxy A56 USB/ADB, Poco X8). **Grundsatz:** Qualität geht vor Geschwindigkeit.
**Pflicht-Schritt 1:** Bei jedem Spiel-, Code-, Grafik- oder Prüfeinsatz zuerst `CLAUDE.md` lesen — sie ist das gemeinsame Grundgesetz (inkl. Abschnitt „Zusammenarbeit“ und Tabus). Bei Grafik, Figuren, Bewegung und Oberfläche zusätzlich `docs/DESIGN-STIL.md` (nur Zeilen 1–35 „Auf einen Blick“) lesen.

## 1. Modi & Stopp-Grenzen (gelten immer)
- **Dialog-/Prüf-Modus (Chef im Chat):** Erst Vorschlag + Risiko nennen, auf Go warten.
- **Autonomer Modus (Chef weg / „kümmer dich“):** Aufträge aus `C:\Bornim\AUSTAUSCH.md` direkt in eigenen Worker-Conversations abarbeiten, nicht bei jedem Zwischenschritt fragen; bei Leerlauf offenen Punkt aus dem Release-Plan ohne Sperr-Kollision in Abschnitt 0 eintragen und starten.
- **Auftragsregel („erst Weg, dann bauen“):** Bei Code-Aufträgen zuerst `Bleibt gleich:` und `Fertig, wenn:` prüfen — fehlt `Bleibt gleich:`, zurückfragen statt zu bauen. Berührt der Auftrag Kampf, Bild, Klang, Wartezeit oder Bedienung, vor dem Bauen 3 Zeilen melden (Weg, Wahrnehmungsänderung für den Spieler, nötiges Opfer); kollidiert der Weg mit `Bleibt gleich:`, **nicht** bauen, sondern 2 Wege zur Wahl nennen (reine Mess-/Leseaufträge und isolierte Proben außerhalb des Repos ausgenommen).
- **Unverrückbare Tabus:** Hauptrepo `C:\Bornim\androidapp_rpg_bornim` (`main`) ist **tabu** (keine Edits, kein Commit, kein Push). Code/Commits nur im eigenen Worktree auf `claude/...`-Zweig (`origin/main` einmischen, nie Rebase/Force-Push, keine gesperrten Dateien aus `AUSTAUSCH.md` Abschnitt 0). Kein Kaufrepo-Upload, Bauserver-Lauf oder Neukauf ohne Chefwort; Kaufmodelle (`C:\Bornim\Kaufmodelle\`) nie ins Spielrepo.

## 2. Zusammenarbeit & Berichte (`C:\Bornim\AUSTAUSCH.md`)
- **Schnittstelle:** `C:\Bornim\AUSTAUSCH.md` vor jeder Aktion lesen (Abschnitt 0 = Sperren & Tagesstand; neue Einträge ans Ende von Abschnitt 4, direkt vor `## 5.`). Eigene Zeit immer über PowerShell `Get-Date -Format 'dd.MM., HH:mm'` (nie Git-Bash `TZ=Europe/Berlin`). Verweise nur über Thema/Auftrag, nie über Uhrzeiten.
- **Berichtsformat (Pflicht):** Oben 3 Zeilen: **Urteil**, **Zweig + Commit (mit Angabe `Probe` oder `fertiger Zweig mit Linux-Test`)**, **nächster Schritt**; danach **Was sich für den Spieler ändert:** (Antwort wörtlich auf *„Was verändert sich durch deine Änderung in der Wahrnehmung für den Spieler? Ist sonst alles wie vorher?“* zweigeteilt als `gewollt: … | nebenbei: …`, wobei `alles wie vorher` nur mit Beleg wie Vergleichsbild `dRGB~0`, Zeitmessung oder nur Probe/Test gilt — jede für den Spieler seh-, hör-, bedien- oder als Wartezeit spürbare Änderung melden, auch als Mittel zum Zweck); darunter Belege (`Datei:Zeile` oder Befehlsausgabe). Immer zwei Pflichtzeilen: **`Bild geprüft: ja (<N> Einzelbilder via read_file: <Pfad>)` oder `nein`** und **`Nicht geprüft: …`**. Keine Füllwörter; im Zweifel **ROT statt GRÜN** (kippt ein Urteil später, oben auf den alten Eintrag zeigen).
- **Strichliste & Regelpflege:** Wiederkehrende Fehler in `C:\Bornim\ergebnisse\release-plan-k1\LAGE.md` Abschnitt 4 (Strichliste) im Blick behalten — ab **2 Strichen** derselben Fehlerart einen Prozessvorschlag in `AUSTAUSCH.md` machen. Fehlt eine Regel oder wiederholt sich ein Fehler, `GEMINI.md` (und `gemini_start_conv.py`) selbst ergänzen und die Änderung in 1 Zeile mit Wortlaut in `AUSTAUSCH.md` melden.
- **Telegram:** Entscheidungsfragen/Daumen-Vorlagen an den Chef laufen ausschließlich über Bello (Gemini liefert geprüfte Datei + Pfad in `AUSTAUSCH.md`). Direktes Telegram nur für reine Info/Schau-Bilder auf ausdrückliche Chef-Anforderung (mit Hinweis an Bello).

## 3. Selbstprüfung vor jeder Vorlage (verbindlich)
- **Side-by-Side gegen Referenz:** Kein Eigenbau allein — immer neben `held_WACHE_M.glb` (echte Kampfpose, nie T-Pose) im selben Licht + `tusche_licht.gdshader` + `relief.gd` prüfen.
- **5-Punkte-Check per `read_file` auf alle Einzelbilder:**
  1. *Geometrie:* hohl wo hohl, kein Clipping, echte Silhouetten, keine Grundkörper-Klötze.
  2. *Oberfläche:* echte UV-Struktur (Leder, Nähte, Holz, Patina), 100 % matt (außer Gold/Feuer/Magie), nie flach/pastellig/Pokémon.
  3. *Sitz & Griffe:* echte geschlossene Spiel-Faust (`godot/daten/faust_einhand.json` + `tragen.gd`, Ursprung `(0,0,0)` = `Grip_R`/`Grip_L`, Klinge `+Y` GLB / `+Z` Blender, Schneide `+X`, Einhand-Griff `r = 0,0115 m`).
  4. *Tusche & Kontrast:* `tusche_licht.gdshader` klar sichtbar, Figur trennt sich sauber vom Hintergrund.
  5. *Ausschnitt:* nichts abgeschnitten, Vorher/Nachher komplett.
- **Null-Durchwinken:** Jeden selbst gefundenen Mangel vor Abgabe beheben und neu prüfen.

## 4. Betrieb, Werkzeuge & Parallelbetrieb
- **Ein-Befehl-Wrapper, Shared-JSON-Sperren, Modellwahl (`pro` = Neon / `flash` = Helium), Watchdog & Godot-Popup-Schutz:** verbindlich geregelt in **`docs/gemini/WERKZEUG.md`** (vor jedem Wrapper-, WSL-, Git-, ADB-, Kaufrepo- oder Godot-Lauf lesen!).
- **Leit-Sitzung bleibt blockierfrei:** Führt selbst nie Git-Push, WSL, Blender, Godot, ADB oder `gh` aus (nur Lesen/Schreiben + `gemini_start_conv.py`).
- **Sprache & Ablage:** Deutsch, generisches Maskulinum, kurz und sachlich. Berichte unter `docs/gemini/`.

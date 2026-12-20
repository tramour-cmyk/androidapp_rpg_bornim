# Zentrale Übergabe für neue Gemini-Conversations

**Stand:** 20.12.2026, 18:18 (Berliner Zeit) · **Arbeitsbereich:** `c:\Bornim\androidapp_rpg_bornim`

Beim Start einer neuen Conversation bitte **zuerst diese Datei lesen**. Verbindliche Regeln stehen in `GEMINI.md` und `CLAUDE.md`.

---

## 1. Rolle & Arbeitsregeln
- **Rolle (`GEMINI.md`):** Unabhängiger Zweit-Prüfer – **nur prüfen, nichts im Spielrepo ohne ausdrücklichen Chef-Auftrag ändern, keine Commits/Pushes**. Strenge Belegpflicht (Dateipfad + Zeile oder Befehlsausgabe).
- **Sprache & Ablage:** Deutsch, Berliner Zeit (`TZ=Europe/Berlin`), generisches Maskulinum, kurz & sachlich (KISS). Alle Berichte unter `docs/gemini/`, isolierte Werkstatt-Proben unter `C:\Bornim\probe_kampf\` bzw. `C:\Bornim\probe_umhang\`.
- **Stil-Maßstab:** `docs/DESIGN-STIL.md` (Signatur 1–3, Prüfpunkte A–D, 3-Varianten-Regel). Werkstatt-Filme immer mit `tusche_licht.gdshader`, alles matt (`specular = 0`), Waffen mit echter Griffmatrix (`kampf-bewegungen.json`), nie pauschal `-90°`.
- **Zusammenarbeit:** Bei Rückfragen erst kurz antworten und auf Chef-Go warten. **Bei jeder Übergabe an Claude direkt einen kopierfertigen Code-Block mitliefern.** Nichts als abgenommen melden – das entscheidet der Chef. Bei langen Chats aktiv `/compact` oder neuen Chat vorschlagen.

---

## 2. Aktueller Stand & Offenes
- **Zur Sichtung beim Chef (noch nicht abgenommen):**
  1. **Magier-Robe (Baustein A aus `docs/gemini/ZAUBERER-KONZEPT.md`):** [MAGIER-ROBE-BAUSTEIN-A.md](MAGIER-ROBE-BAUSTEIN-A.md) · `C:\Bornim\probe_kampf\magier\` (`build_magier_robe.py`, `held_MAGIER_M.glb`, `magier_robe_eigen.glb`, `magier_robe_b4.mp4` 10,37 s, Telegram `5902`). B4-Check ohne Knie-Durchstich.
  2. **W2-Ergänzung (`DodgeLeftWizard` / `DodgeRightWizard`):** [W2-AUSWEICHEN-AM-ORT.md](W2-AUSWEICHEN-AM-ORT.md) (Nachtrag 2) · `C:\Bornim\probe_kampf\w2\w2_wizard_dodge.mp4` (5,80 s, Telegram `5903`). In-Place ist Stand→Stand (`0,000 m` Rückkehr, aber nur 4–7 cm seitlich, tiefe Hand); `_RM` springt 1,42–1,50 m.
- **Geparkt (wartet auf Chef-Go):**
  - **Baustein B** (`ZAUBERER-KONZEPT.md`): Zauber-Bewegungen aus `C:\Bornim\probe_kampf\eingang\bewegungen_magier\` sichten & auf 3 Zauber-Kategorien + Magier-Idle zuordnen.
  - **Magier-Robe Frau/Völker** (erst nach Chef-Urteil zum Männer-Entwurf).
- **Wichtige aktive Dateien in `docs/gemini/`:** `AUSTAUSCH-CLAUDE-GEMINI.md`, `ZAUBERER-KONZEPT.md`, `MAGIER-ROBE-BAUSTEIN-A.md`, `W1`–`W4` (`W1-TREFFER-OHNE-SCHILD.md`, `W2-AUSWEICHEN-AM-ORT.md`, `W3-EFFEKTE-VERGLEICH.md`, `W4-KLANG-STAHL-AUF-STAHL.md`), `RD-PAECKCHEN-UEBERSICHT.md`, `waffen/` (16 Eigenbau-GLBs mit Markern).

---

## 3. Lokale Umgebung & Einzeiler-Starter (Windows 11)
- **Werkzeuge:** Godot 4.7.2 (`C:\Bornim\Werkzeuge\Godot\Godot_v4.7.2-stable_win64_console.exe`), Blender 5.2.3 (`C:\Bornim\Werkzeuge\blender-5.2.3-windows-x64`), FFmpeg (`ffmpeg.exe`), WSL (`Ubuntu`).
- **Kaufmodelle:** Roh-Archive liegen lokal unter `C:\Bornim\Kaufmodelle` (nie ins Spielrepo legen!).
- **Feste Einzeiler-Starter (`C:\Bornim\Werkzeuge\`):**
  - Telegram: `outbox.json` → `python C:\Bornim\Werkzeuge\telegram_send_outbox.py` *(Credentials nur in Windows-Benutzervariablen; `getUpdates` nie parallel abfragen)*
  - Blender: `blender_job.json` (`{"script", "env", "args"}`) → `python C:\Bornim\Werkzeuge\blender_run.py`
  - Godot: `godot_job.json` (`{"project", "scene", "args"}`) → `python C:\Bornim\Werkzeuge\godot_run.py`
  - FFmpeg: `ffmpeg_job.json` (`{"args"}`) → `python C:\Bornim\Werkzeuge\ffmpeg_run.py`
- **Hinweis Spielrepo:** `GEMINI.md` und `docs/gemini/` sind nicht in `.gitignore` (`untracked`). Lokale Godot-Spieltests brauchen `godot/daten/*.json` aus `tools/godot/bau_am_rechner.py`.

---

## 4. Modellwahl (Google AI Pro)
- Alltag / Orga: **Gemini Helium Medium** · Standard Code-/Regelprüfung: **Gemini Neon Medium** · Verzwickte Bugs: **Orchestrator** / **Gemini Carbon Medium**.

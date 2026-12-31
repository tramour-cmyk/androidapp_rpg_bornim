#!/usr/bin/env python3
"""Ein-Befehl-Vorflug (Paket 1A): prüft Daten, Karten, Regeln, Diff-Sperren und neue Tests vor dem Push.

WARNUNG – TEMP-ORDNER NIE REKURSIV LÖSCHEN:
  Das Godot-Staging unter <temp>/bornim_vorflug_godot_<hash>/ enthält Verknüpfungen
  (Windows-Junctions / Linux-Symlinks) für tools/ und docs/, die direkt in den
  Arbeitsbaum des Repos zeigen! Rekursives Löschen dieses Temp-Ordners (z. B. rm -rf,
  Remove-Item -Recurse, shutil.rmtree ohne Link-Prüfung) kann Dateien im Repo löschen!
  Zum Aufräumen erst die Verknüpfungen tools/ und docs/ einzeln lösen (rmdir / unlink).

Windows- & Linux-tauglich (nutzt sys.executable, kein bash/pipefail), 100 % read-only im Repo (unter 1 Minute):
  - 6 schnelle Datenprüfungen: figurenpruefung, gegenstaende, regelwerte, figuren, inhalt, regelcheck --namen
  - karten.py pruefen mit allen 6 JSON-Dateien aus godot.yml
  - kaufquelle_test.py (-I) und glb_vergleich_probe.py
  - auf claude/build-<n>: zusätzlich pruefliste.py --pruefe
  - Diff gegen origin/main:
    (a) Verbotene Dateien (godot/project.godot, docs/firma/webseite/*, .claude/settings.local.json) -> ROT
        (mit --erlaube-verbotene nur nach ausdrücklicher Chef-Freigabe als Warnung)
    (b) tools/sim444/werte.json geändert -> godot/tests/abstand_2170_code.gd & godot/tests/brs_470.gd lokal mit Godot headless (brs_470.gd auch bei godot/regeln/*-Diff)
    (c) Neu hinzugefügte Tests (godot/tests/*.gd): sperrend & genau 1x in godot.yml, nicht doppelt in logik.txt,
        „ohne Daten / übersprungen“-Exit nur mit KERNTEST=1
    (d) Alle neu hinzugefügten Tests lokal mit Godot headless starten (ohne Modelle: bei Bedarf logik.txt prüfen)
"""
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
VERBOTEN_EXAKT = {"godot/project.godot", ".claude/settings.local.json"}
VERBOTEN_PRAEFIXE = ("docs/firma/webseite/",)
SKIP_MUSTER = re.compile(r"ohne\s+daten|übersprungen|uebersprungen|ohne\s+paket|modelle\s+fehlen|ohne\s+kauf", re.I)
HARDLINK_ENDUNGEN = (".bild", ".ogg", ".wav", ".glb", ".bin", ".png", ".jpg", ".ttf")


def _norm(p: str) -> str:
    return p.replace("\\", "/").strip()


def _git(*args: str, cwd: str = REPO, timeout: int = 20) -> subprocess.CompletedProcess:
    return subprocess.run(
        ["git", "-C", cwd, *args],
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        timeout=timeout,
    )


def _sub_env(extra: dict | None = None) -> dict:
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1", PYTHONUTF8="1")
    if extra:
        env.update(extra)
    return env


def suche_godot() -> str | None:
    """Findet Godot 4.7.2 Konsole/Binary unter Windows und Linux."""
    kandidaten = [
        os.environ.get("GODOT", ""),
        os.environ.get("GODOT_BIN", ""),
    ]
    if os.name == "nt":
        kandidaten += [
            r"C:\Bornim\Werkzeuge\Godot\Godot_v4.7.2-stable_win64_console.exe",
            r"C:\Bornim\Werkzeuge\Godot\Godot_v4.7.2-stable_win64.exe",
        ]
    kandidaten += [
        shutil.which("godot") or "",
        os.path.expanduser("~/godot/godot"),
        "/usr/local/bin/godot",
        "/usr/bin/godot",
    ]
    for k in kandidaten:
        if k and os.path.isfile(k):
            return k
    return None


def ohne_kommentar_gd(text: str) -> str:
    """Entfernt GDScript-Kommentare (#) außerhalb von Zeichenketten."""
    aus, i, n, s = [], 0, len(text), None
    while i < n:
        c = text[i]
        if s:
            aus.append(c)
            if c == "\\" and i + 1 < n:
                aus.append(text[i + 1])
                i += 2
                continue
            if c == s:
                s = None
        elif c in "\"'":
            s = c
            aus.append(c)
        elif c == "#":
            while i < n and text[i] != "\n":
                i += 1
            continue
        else:
            aus.append(c)
        i += 1
    return "".join(aus)


def skripte_pruefen_zeilen() -> list[str]:
    """Liest alle nicht-auskommentierten Zeilen im Schritt 'Skripte pruefen' aus godot.yml."""
    pfad = os.path.join(REPO, ".github", "workflows", "godot.yml")
    zeilen = open(pfad, encoding="utf-8").read().splitlines()
    im_schritt = False
    im_run = False
    aus = []
    for z in zeilen:
        if not im_schritt:
            if re.match(r"^\s*-\s+name:\s*Skripte pruefen\s*$", z):
                im_schritt = True
            continue
        if not im_run:
            if re.match(r"^\s*run:\s*\|\s*$", z):
                im_run = True
            elif re.match(r"^\s{0,6}-\s", z):
                break
            continue
        if z.strip() and not z.startswith("          ") and not z.lstrip().startswith("#"):
            break
        s = z.strip()
        if s and not s.startswith("#"):
            aus.append(s)
    return aus


def logik_zaehler() -> Counter:
    """Zählt alle Testeinträge in godot/tests/logik.txt (strippt 'meldet ')."""
    pfad = os.path.join(REPO, "godot", "tests", "logik.txt")
    zaehler: Counter = Counter()
    for raw in open(pfad, encoding="utf-8").read().splitlines():
        s = raw.split("#", 1)[0].strip()
        if not s:
            continue
        teile = s.split()
        name = teile[1] if len(teile) == 2 and teile[0] == "meldet" else teile[0]
        zaehler[name] += 1
    return zaehler


def diff_gegen_basis(basis: str) -> tuple[list[str], list[str], str | None]:
    """Liefert (alle_geaenderten_dateien, neu_hinzugefuegte_tests, fehlertext)."""
    if _git("rev-parse", "--verify", "-q", basis).returncode != 0:
        return [], [], f"Basis-Ref '{basis}' fehlt (git fetch origin durchführen)."
    mb = _git("merge-base", basis, "HEAD")
    ref = mb.stdout.strip() if mb.returncode == 0 and mb.stdout.strip() else basis
    r_diff = _git("diff", "--name-only", ref)
    r_untracked = _git("ls-files", "--others", "--exclude-standard")
    r_added = _git("diff", "--diff-filter=A", "--name-only", ref, "--", "godot/tests/*.gd")
    if r_diff.returncode != 0 or r_untracked.returncode != 0 or r_added.returncode != 0:
        return [], [], f"git diff gegen {ref} fehlgeschlagen."

    untracked = [_norm(p) for p in r_untracked.stdout.splitlines() if p.strip()]
    alle = sorted({_norm(p) for p in r_diff.stdout.splitlines() if p.strip()} | set(untracked))
    neu_tests = sorted(
        {_norm(p) for p in r_added.stdout.splitlines() if p.strip()}
        | {p for p in untracked if p.startswith("godot/tests/") and p.endswith(".gd") and p.count("/") == 2}
    )
    return alle, neu_tests, None


def _run_py_check(name: str, args: list[str], isoliert: bool = False) -> tuple[str, int, float, str]:
    cmd = [sys.executable] + (["-I"] if isoliert else []) + args
    env = None if isoliert else _sub_env()
    t0 = time.time()
    p = subprocess.run(cmd, cwd=REPO, env=env, capture_output=True, text=True, encoding="utf-8", errors="replace")
    dt = time.time() - t0
    out = (p.stdout + ("\n" + p.stderr if p.stderr else "")).strip()
    return name, p.returncode, dt, out


def standard_pruefungen(zweig: str) -> list[tuple[str, int, float, str]]:
    """Führt die 9 schnellen Standardprüfungen (+ pruefliste.py auf claude/build-<n>) aus."""
    aufgaben = [
        ("figurenpruefung", ["tools/figurenpruefung.py", "--pruefen"], False),
        ("gegenstaende", ["tools/gegenstaende.py", "--pruefen"], False),
        ("regelwerte", ["tools/regelwerte.py", "--pruefen"], False),
        ("figuren", ["tools/figuren.py", "--pruefen", "docs/LISTE-FIGUREN.md"], False),
        ("inhalt", ["tools/inhalt.py"], False),
        ("regelcheck --namen", ["tools/regelcheck.py", "--namen"], False),
        (
            "karten (6 JSONs)",
            [
                "tools/karten/karten.py",
                "pruefen",
                "godot/daten/karten.json",
                "godot/daten/texte.json",
                "godot/daten/held.json",
                "godot/daten/intro.json",
                "godot/daten/kartenblatt.json",
                "godot/daten/klang/kampfklang.json",
            ],
            False,
        ),
        ("kaufquelle_test (-I)", ["tools/blender348/kaufquelle_test.py"], True),
        ("glb_vergleich_probe", ["tools/godot/glb_vergleich_probe.py"], False),
    ]
    with ThreadPoolExecutor(max_workers=4) as pool:
        ergebnisse = list(pool.map(lambda a: _run_py_check(*a), aufgaben))

    m = re.fullmatch(r"claude/build-(\d+)", zweig)
    if m:
        ziel = os.path.join(REPO, "godot", "daten", "pruefliste.json")
        if os.path.isfile(ziel):
            ergebnisse.append(_run_py_check("pruefliste --pruefe", ["tools/pruefliste.py", "--pruefe", ziel]))
        else:
            with tempfile.TemporaryDirectory(prefix="vorflug-pl-") as tmp:
                tmp_json = os.path.join(tmp, "pruefliste.json")
                r_gen = _run_py_check("pruefliste (erzeugen)", ["tools/pruefliste.py", tmp_json, "--build", m.group(1)])
                if r_gen[1] != 0:
                    ergebnisse.append(r_gen)
                else:
                    ergebnisse.append(_run_py_check("pruefliste --pruefe", ["tools/pruefliste.py", "--pruefe", tmp_json]))
    return ergebnisse


def pruefe_verbotene(alle_diff: list[str], erlaube_verbotene: bool) -> tuple[bool, list[str]]:
    """(a) Verbotene Dateien im Diff melden."""
    treffer = [p for p in alle_diff if p in VERBOTEN_EXAKT or p.startswith(VERBOTEN_PRAEFIXE)]
    if not treffer:
        return True, ["OK   Verbotene Dateien: keine im Diff"]
    if erlaube_verbotene:
        return True, [f"WARN Verbotene Dateien im Diff (durch --erlaube-verbotene erlaubt): {', '.join(treffer)}"]
    return False, [
        f"ROT  Verbotene Dateien im Diff: {', '.join(treffer)}",
        "     Hinweis: Nur bei ausdrücklicher Chef-Erlaubnis mit --erlaube-verbotene übergehen.",
    ]


def _zeile_sperrend(zeile: str) -> tuple[bool, str]:
    if "|| true" in zeile:
        return False, "enthält '|| true' (nicht sperrend)"
    if "|" in zeile and "set -o pipefail" not in zeile and not re.search(r"(?:;|&&)\s*grep\s+-q", zeile):
        return False, "Pipe ohne 'set -o pipefail' oder '; grep -q' / '&& grep -q'"
    return True, ""


def pruefe_neue_tests_statisch(
    neu_tests: list[str], yml_zeilen: list[str], logik_counts: Counter
) -> tuple[bool, dict[str, list[str]], list[str]]:
    """(c) Prüft godot.yml-Eintrag, logik.txt-Duplikate und KERNTEST=1-Schutz neuer Tests."""
    ok = True
    meldungen: list[str] = []
    yml_treffer_map: dict[str, list[str]] = {}
    for rel in neu_tests:
        name = os.path.splitext(os.path.basename(rel))[0]
        if not re.fullmatch(r"[a-z0-9_]+", name):
            ok = False
            meldungen.append(f"ROT  {rel}: Dateiname muss [a-z0-9_]+.gd entsprechen (für logik.py/pruefsatz.py)")
            continue
        pat = re.compile(rf"res://tests/{re.escape(name)}\.gd\b")
        treffer = [z for z in yml_zeilen if pat.search(z)]
        yml_treffer_map[rel] = treffer
        if len(treffer) == 0:
            ok = False
            meldungen.append(f"ROT  {rel}: fehlt in .github/workflows/godot.yml ('Skripte pruefen')")
        elif len(treffer) > 1:
            ok = False
            meldungen.append(f"ROT  {rel}: doppelt in .github/workflows/godot.yml ({len(treffer)}x)")
        else:
            sperrend, grund = _zeile_sperrend(treffer[0])
            if not sperrend:
                ok = False
                meldungen.append(f"ROT  {rel}: godot.yml-Zeile nicht sperrend ({grund})")

        cnt_logik = logik_counts.get(name, 0)
        if cnt_logik > 1:
            ok = False
            meldungen.append(f"ROT  {rel}: doppelt in godot/tests/logik.txt ({cnt_logik}x)")

        code = ohne_kommentar_gd(open(os.path.join(REPO, rel), encoding="utf-8", errors="replace").read())
        if SKIP_MUSTER.search(code):
            in_gd = "KERNTEST" in code
            in_yml = any("KERNTEST" in z for z in treffer)
            if not in_gd and not in_yml:
                ok = False
                meldungen.append(
                    f"ROT  {rel}: enthält 'ohne Daten / übersprungen'-Zweig ohne KERNTEST=1-Schutz (weder im Test noch in godot.yml)"
                )
    if ok and neu_tests:
        meldungen.append(f"OK   Neue Tests Listen/KERNTEST-Prüfung: {len(neu_tests)} Test(s) sauber")
    return ok, yml_treffer_map, meldungen


def _sync_datei(src: str, dst: str) -> bool:
    """Synchronisiert eine Datei; liefert True, wenn dst neu angelegt oder aktualisiert wurde."""
    if os.path.exists(dst):
        st_s, st_d = os.stat(src), os.stat(dst)
        if st_s.st_size == st_d.st_size and int(st_s.st_mtime) == int(st_d.st_mtime):
            return False
        try:
            os.remove(dst)
        except OSError:
            pass
    if src.lower().endswith(HARDLINK_ENDUNGEN):
        try:
            os.link(src, dst)
            return True
        except OSError:
            pass
    shutil.copy2(src, dst)
    return True


def _schreibe_wenn_anders(pfad: str, inhalt: bytes) -> bool:
    """Schreibt Inhalt atomar über eine Temp-Datei im Zielordner + os.replace() (bricht Hardlinks)."""
    if os.path.isfile(pfad):
        try:
            with open(pfad, "rb") as f:
                if f.read() == inhalt:
                    return False
        except OSError:
            pass
    ziel_dir = os.path.dirname(os.path.abspath(pfad))
    os.makedirs(ziel_dir, exist_ok=True)
    tmp_pfad = ""
    try:
        with tempfile.NamedTemporaryFile(
            mode="wb",
            dir=ziel_dir,
            prefix=f".{os.path.basename(pfad)}.",
            suffix=".tmp",
            delete=False,
        ) as tmp_f:
            tmp_pfad = tmp_f.name
            tmp_f.write(inhalt)
        os.replace(tmp_pfad, pfad)
    except Exception:
        if tmp_pfad and os.path.exists(tmp_pfad):
            try:
                os.unlink(tmp_pfad)
            except OSError:
                pass
        raise
    return True


def _verknuepfe_ordner(ziel: str, quelle: str) -> None:
    """Verknüpft einen Ordner lesend (Junction unter Windows, Symlink unter Linux, sonst Kopie)."""
    if os.path.islink(ziel):
        if os.path.normcase(os.path.realpath(ziel)) == os.path.normcase(os.path.realpath(quelle)):
            return
        os.unlink(ziel)
    elif os.path.isdir(ziel):
        if os.name == "nt":
            try:
                # Junction erkennen und bei gleichem Ziel behalten, sonst entfernen
                r = subprocess.run(["cmd", "/c", "rmdir", ziel], capture_output=True)
                if r.returncode != 0:
                    shutil.rmtree(ziel, ignore_errors=True)
            except OSError:
                shutil.rmtree(ziel, ignore_errors=True)
        else:
            shutil.rmtree(ziel, ignore_errors=True)
    if os.name == "nt":
        r = subprocess.run(["cmd", "/c", "mklink", "/J", ziel, quelle], capture_output=True)
        if r.returncode == 0:
            return
    else:
        try:
            os.symlink(quelle, ziel)
            return
        except OSError:
            pass
    shutil.copytree(quelle, ziel, dirs_exist_ok=True)


def godot_staging_vorbereiten(godot_bin: str) -> tuple[str, float, str | None]:
    """Spiegelt godot/ read-only in einen Temp-Cache außerhalb des Repos inkl. generierter Spieldaten."""
    t0 = time.time()
    h = hashlib.sha1(os.path.abspath(REPO).encode("utf-8")).hexdigest()[:8]
    basis = os.path.join(tempfile.gettempdir(), f"bornim_vorflug_godot_{h}")
    g_src = os.path.join(REPO, "godot")
    g_dst = os.path.join(basis, "godot")
    os.makedirs(g_dst, exist_ok=True)

    for ordner in ("tools", "docs"):
        q = os.path.join(REPO, ordner)
        if os.path.isdir(q):
            _verknuepfe_ordner(os.path.join(basis, ordner), q)

    # Saat-.godot vom Worktree oder Hauptrepo übernehmen, damit --import beim ersten Lauf schnell ist
    dst_godot_cache = os.path.join(g_dst, ".godot")
    if not os.path.isdir(dst_godot_cache):
        seed = os.path.join(g_src, ".godot")
        if not os.path.isdir(seed):
            r_common = _git("rev-parse", "--git-common-dir")
            if r_common.returncode == 0 and r_common.stdout.strip():
                common_abs = os.path.abspath(os.path.join(REPO, r_common.stdout.strip()))
                kand = os.path.join(os.path.dirname(common_abs), "godot", ".godot")
                if os.path.isdir(kand):
                    seed = kand
        if os.path.isdir(seed):
            shutil.copytree(seed, dst_godot_cache, dirs_exist_ok=True)

    geaendert = False
    soll_dateien: set[str] = set()
    for root, dirs, files in os.walk(g_src):
        dirs[:] = [d for d in dirs if d != ".godot"]
        rel = os.path.relpath(root, g_src)
        dst_dir = g_dst if rel == "." else os.path.join(g_dst, rel)
        os.makedirs(dst_dir, exist_ok=True)
        for fn in files:
            src_f = os.path.join(root, fn)
            dst_f = os.path.join(dst_dir, fn)
            soll_dateien.add(os.path.normcase(os.path.abspath(dst_f)))
            if _sync_datei(src_f, dst_f):
                geaendert = True

    # Generierte CI-Dateien in Cache-godot/daten/ aktualisieren (wie godot.yml 'Karten und Texte' + 'Klang')
    gen_pfade = [
        os.path.join(g_dst, "daten", "werte.json"),
        os.path.join(g_dst, "daten", "gegenstaende.json"),
        os.path.join(g_dst, "daten", "figuren.json"),
        os.path.join(g_dst, "daten", "logo.bild"),
        os.path.join(g_dst, "daten", "klang", "liste.json"),
    ]
    for gp in gen_pfade:
        soll_dateien.add(os.path.normcase(os.path.abspath(gp)))

    # Veraltete Dateien im Cache bereinigen (außer .godot sowie erzeugte .import/.uid zu vorhandenen Dateien)
    for root, dirs, files in os.walk(g_dst):
        if os.path.normcase(os.path.abspath(root)) == os.path.normcase(os.path.abspath(dst_godot_cache)):
            dirs[:] = []
            continue
        if ".godot" in dirs:
            dirs.remove(".godot")
        for fn in files:
            voll = os.path.join(root, fn)
            p = os.path.normcase(os.path.abspath(voll))
            if p in soll_dateien:
                continue
            if fn.endswith((".import", ".uid")) and os.path.normcase(os.path.abspath(voll.rsplit(".", 1)[0])) in soll_dateien:
                continue
            try:
                os.remove(voll)
                geaendert = True
            except OSError:
                pass

    _schreibe_wenn_anders(os.path.join(g_dst, "daten", "werte.json"), open(os.path.join(REPO, "tools", "sim444", "werte.json"), "rb").read())
    _schreibe_wenn_anders(
        os.path.join(g_dst, "daten", "gegenstaende.json"),
        open(os.path.join(REPO, "tools", "gegenstaende", "gegenstaende.json"), "rb").read(),
    )
    if _schreibe_wenn_anders(os.path.join(g_dst, "daten", "logo.bild"), open(os.path.join(g_src, "bilder", "logo-quer.svg"), "rb").read()):
        geaendert = True
    fig_json_pfad = os.path.join(g_dst, "daten", "figuren.json")
    r_fig = subprocess.run(
        [sys.executable, os.path.join(REPO, "tools", "figuren.py"), "--katalog", fig_json_pfad],
        cwd=REPO,
        env=_sub_env(),
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    if r_fig.returncode != 0:
        return g_dst, time.time() - t0, f"figuren.py --katalog fehlgeschlagen: {r_fig.stdout + r_fig.stderr}"

    kd = os.path.join(g_dst, "daten", "klang")
    namen = lambda p: sorted(f[:-4] for f in os.listdir(p) if f.endswith((".ogg", ".wav"))) if os.path.isdir(p) else []
    klang_j = {o: namen(os.path.join(kd, o)) for o in ("music", "sfx")}
    raum_dir = os.path.join(kd, "raum")
    klang_j["raum"] = {r: namen(os.path.join(raum_dir, r)) for r in sorted(os.listdir(raum_dir))} if os.path.isdir(raum_dir) else {}
    _schreibe_wenn_anders(os.path.join(kd, "liste.json"), json.dumps(klang_j).encode("utf-8"))

    class_cache = os.path.join(dst_godot_cache, "global_script_class_cache.cfg")
    if geaendert or not os.path.isfile(class_cache):
        with tempfile.TemporaryDirectory(prefix="vorflug-imp-") as ud:
            env = _sub_env({"APPDATA": ud, "XDG_DATA_HOME": ud})
            r_imp = subprocess.run(
                [godot_bin, "--headless", "--import", "--path", g_dst],
                env=env,
                capture_output=True,
                text=True,
                encoding="utf-8",
                errors="replace",
                timeout=180,
            )
            if r_imp.returncode != 0:
                return g_dst, time.time() - t0, f"Godot --import fehlgeschlagen (Exit {r_imp.returncode})"
    return g_dst, time.time() - t0, None


def _skriptfehler_in_lauf(user_dir: str, rc: int, out: str) -> list[str]:
    funde = []
    for z in out.splitlines():
        if re.search(r"SCRIPT ERROR:|Parse Error:|Failed to load", z):
            funde.append(z.strip())
    logs = []
    for root, _, files in os.walk(user_dir):
        if os.path.basename(root) == "logs":
            for fn in files:
                if fn.endswith(".log"):
                    logs.append(os.path.join(root, fn))
    if not logs and rc == 0:
        funde.append("Godot-Protokoll fehlt unter user://logs")
    for lp in logs:
        for z in open(lp, encoding="utf-8", errors="replace").read().splitlines():
            if re.match(r"(USER )?SCRIPT ERROR:|Parse Error:", z) and z.strip() not in funde:
                funde.append(z.strip())
    return funde


def godot_test_laufen(godot_bin: str, g_dst: str, res_pfad: str, kerntest: str = "0", timeout: int = 120) -> tuple[int, float, str, str, list[str]]:
    with tempfile.TemporaryDirectory(prefix="vorflug-ud-") as ud:
        env = _sub_env({"APPDATA": ud, "XDG_DATA_HOME": ud, "KERNTEST": kerntest})
        # nennt der Test in seinem Aufruf einen festen Bildtakt, gilt er auch hier wie im Bauserver (godot.yml)
        with open(os.path.join(g_dst, res_pfad.removeprefix("res://")), encoding="utf-8", errors="replace") as f:
            m = re.search(r"--fixed-fps (\d+)", f.read())
        takt = ["--fixed-fps", m.group(1)] if m else []
        t0 = time.time()
        try:
            p = subprocess.run(
                [godot_bin, "--headless", "--path", g_dst, *takt, "-s", res_pfad],
                env=env,
                capture_output=True,
                text=True,
                encoding="utf-8",
                errors="replace",
                timeout=timeout,
            )
            rc = p.returncode
            stdout = p.stdout.strip()
            out = (p.stdout + ("\n" + p.stderr if p.stderr else "")).strip()
        except subprocess.TimeoutExpired:
            return 124, time.time() - t0, "", f"Zeitüberschreitung nach {timeout}s", ["Timeout"]
        dt = time.time() - t0
        sf = _skriptfehler_in_lauf(ud, rc, out)
        return rc, dt, stdout, out, sf


def pruefe_godot_tests(
    alle_diff: list[str],
    neu_tests: list[str],
    yml_treffer_map: dict[str, list[str]],
    logik_counts: Counter,
) -> tuple[bool, list[str]]:
    """(b) abstand_2170_code.gd (werte.json) & brs_470.gd (werte.json oder godot/regeln/*) + (d) neue Tests lokal headless."""
    braucht_abstand = "tools/sim444/werte.json" in alle_diff
    hat_regeln_diff = any(p.startswith("godot/regeln/") for p in alle_diff)
    braucht_brs470 = braucht_abstand or hat_regeln_diff
    if not braucht_abstand and not braucht_brs470 and not neu_tests:
        return True, ["OK   Godot-Lauf: weder werte.json/regeln geändert noch neue Tests"]

    godot_bin = suche_godot()
    if not godot_bin:
        return False, ["ROT  Godot nicht gefunden (C:\\Bornim\\Werkzeuge\\Godot\\Godot_v4.7.2-stable_win64_console.exe, PATH, ~/godot/godot)"]

    meldungen: list[str] = []
    g_dst, dt_stage, stage_err = godot_staging_vorbereiten(godot_bin)
    if stage_err:
        return False, [f"ROT  Godot-Staging fehlgeschlagen ({dt_stage:.1f}s): {stage_err}"]
    meldungen.append(f"INFO Godot-Staging bereit in {dt_stage:.1f}s ({godot_bin})")

    ok = True
    pflicht_tests: list[tuple[str, str]] = []
    if braucht_abstand:
        pflicht_tests.append(("abstand_2170_code.gd", "werte.json geändert"))
    if braucht_brs470:
        if braucht_abstand and hat_regeln_diff:
            grund_brs = "werte.json & godot/regeln geändert"
        elif braucht_abstand:
            grund_brs = "werte.json geändert"
        else:
            grund_brs = "godot/regeln geändert"
        pflicht_tests.append(("brs_470.gd", grund_brs))

    for test_datei, grund in pflicht_tests:
        rc, dt, stdout, out, sf = godot_test_laufen(godot_bin, g_dst, f"res://tests/{test_datei}", kerntest="0")
        if rc != 0 or sf:
            ok = False
            meldungen.append(f"ROT  {test_datei} ({grund}, {dt:.1f}s): rc={rc}, sf={sf[:3]}")
            meldungen.extend("     " + z for z in out.splitlines()[-8:])
        else:
            letzte = stdout.splitlines()[-1] if stdout.splitlines() else "ok"
            meldungen.append(f"OK   {test_datei} ({dt:.1f}s): {letzte}")

    for rel in neu_tests:
        name = os.path.splitext(os.path.basename(rel))[0]
        res_pfad = f"res://tests/{name}.gd"
        code = ohne_kommentar_gd(open(os.path.join(REPO, rel), encoding="utf-8", errors="replace").read())
        rc, dt, stdout, out, sf = godot_test_laufen(godot_bin, g_dst, res_pfad, kerntest="0")
        hat_skip = bool(SKIP_MUSTER.search(stdout))

        if sf:
            ok = False
            meldungen.append(f"ROT  {rel} ({dt:.1f}s): Skript-/Ladefehler: {sf[:3]}")
            continue

        if rc == 0 and not hat_skip:
            if logik_counts.get(name, 0) == 0:
                ok = False
                meldungen.append(f"ROT  {rel} ({dt:.1f}s): läuft ohne Kaufmodelle, fehlt aber in godot/tests/logik.txt!")
            else:
                letzte = stdout.splitlines()[-1] if stdout.splitlines() else "ok"
                meldungen.append(f"OK   {rel} ({dt:.1f}s, ohne Modelle): {letzte}")
        elif rc == 0 and hat_skip:
            in_yml_gate = any("KERNTEST" in z for z in yml_treffer_map.get(rel, []))
            if "KERNTEST" in code or not in_yml_gate:
                ok = False
                meldungen.append(f"ROT  {rel} ({dt:.1f}s): Exit 0 mit 'ohne Daten/übersprungen' trotz KERNTEST=0!")
            else:
                letzte = stdout.splitlines()[-1] if stdout.splitlines() else "ok"
                meldungen.append(f"OK   {rel} ({dt:.1f}s, yml-KERNTEST-Gate): {letzte}")
        else:
            # Fehlgeschlagen bei KERNTEST=0 -> prüfen, ob sauberer KERNTEST=1-Schutz (Kaufmodell-Test)
            rc2, dt2, stdout2, out2, sf2 = godot_test_laufen(godot_bin, g_dst, res_pfad, kerntest="1")
            if rc2 == 0 and not sf2 and SKIP_MUSTER.search(stdout2):
                letzte2 = stdout2.splitlines()[-1] if stdout2.splitlines() else "übersprungen"
                meldungen.append(f"OK   {rel} ({dt:.1f}s+{dt2:.1f}s, KERNTEST=1-Schutz aktiv): {letzte2}")
            else:
                ok = False
                meldungen.append(f"ROT  {rel} ({dt:.1f}s): Exit {rc} (auch mit KERNTEST=1 rc={rc2}, sf={sf2[:2]})")
                meldungen.extend("     " + z for z in (out2 if rc2 != 0 else out).splitlines()[-8:])

    return ok, meldungen


def main(argv: list[str] | None = None) -> int:
    for s in (sys.stdout, sys.stderr):
        s.reconfigure(encoding="utf-8", errors="replace")

    args = list(sys.argv[1:] if argv is None else argv)
    erlaube_verbotene = "--erlaube-verbotene" in args
    if erlaube_verbotene:
        args.remove("--erlaube-verbotene")
    basis = "origin/main"
    if "--basis" in args:
        idx = args.index("--basis")
        if idx + 1 >= len(args):
            print("FEHLER: --basis erwartet eine Ref", file=sys.stderr)
            return 2
        basis = args[idx + 1]
        del args[idx : idx + 2]
    if args:
        print(f"FEHLER: Unbekannte Argumente: {' '.join(args)}", file=sys.stderr)
        return 2

    t_start = time.time()
    zweig = _git("rev-parse", "--abbrev-ref", "HEAD").stdout.strip()
    print(f"== VORFLUG auf Zweig '{zweig}' (Basis '{basis}') ==")

    gesamt_ok = True

    # 1. Schnelle Standardprüfungen
    for name, rc, dt, out in standard_pruefungen(zweig):
        status = "OK  " if rc == 0 else "ROT "
        print(f"{status} {name:<24} ({dt:.2f}s)")
        if rc != 0:
            gesamt_ok = False
            for z in out.splitlines()[-12:]:
                print(f"     {z}")

    # 2. Diff gegen origin/main
    alle_diff, neu_tests, diff_err = diff_gegen_basis(basis)
    if diff_err:
        print(f"ROT  Diff-Prüfung: {diff_err}")
        gesamt_ok = False
    else:
        print(f"INFO Diff gegen {basis}: {len(alle_diff)} geänderte Datei(en), {len(neu_tests)} neuer Test(s)")
        ok_verb, verb_meld = pruefe_verbotene(alle_diff, erlaube_verbotene)
        gesamt_ok = gesamt_ok and ok_verb
        for z in verb_meld:
            print(z)

        yml_zeilen = skripte_pruefen_zeilen()
        logik_counts = logik_zaehler()
        ok_listen, yml_map, listen_meld = pruefe_neue_tests_statisch(neu_tests, yml_zeilen, logik_counts)
        gesamt_ok = gesamt_ok and ok_listen
        for z in listen_meld:
            print(z)

        ok_godot, godot_meld = pruefe_godot_tests(alle_diff, neu_tests, yml_map, logik_counts)
        gesamt_ok = gesamt_ok and ok_godot
        for z in godot_meld:
            print(z)

    gesamt_dt = time.time() - t_start
    urteil = "GRÜN" if gesamt_ok else "ROT"
    print(f"== VORFLUG {urteil} in {gesamt_dt:.2f}s ==")
    return 0 if gesamt_ok else 1


if __name__ == "__main__":
    sys.exit(main())

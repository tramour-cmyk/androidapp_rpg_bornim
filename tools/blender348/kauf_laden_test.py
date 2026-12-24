#!/usr/bin/env python3
"""Selbsttest für tools/blender348/kauf_laden.sh (Lauf 51580090047 / Exit 9 nach Abbruch).

Stellt mit Mock-`gh` einen abgebrochenen Download nach (abgeschnittene .zip bleibt nach
Versuch 1 liegen) und prüft:
  (a) alte Logik (--skip-existing ohne Prüfung) läuft bei unzip in Exit 9,
  (b) neue Logik erkennt und löscht die defekte .zip, lädt sie im nächsten Versuch nach (Exit 0),
  (c) stumme Kürzung (gh meldet Exit 0 ohne release-view-Metadaten) wird über unzip -tqq behoben,
  (d) dauerhaft defekte .zip über alle 4 Versuche bricht vor dem Entpacken aller Zips ab,
  (e) MUSTER-Modus lädt eine halb geladene .zip nach Löschung sauber neu,
  (f) vorbestehende defekte .zip bei leerem TAGS-Lauf (wie bau_am_rechner.py) wird vor dem Entpacken abgefangen.

Aufruf: python3 tools/blender348/kauf_laden_test.py (Exit 0 = grün).
"""
import hashlib
import io
import os
import shutil
import subprocess
import sys
import tempfile
import zipfile

REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SKRIPT = os.path.join(REPO, "tools", "blender348", "kauf_laden.sh")

fehler = []


def pruefe(name, ok, info=""):
    print(("ok   " if ok else "ROT  ") + name + ("" if ok or not info else "  [" + str(info) + "]"))
    if not ok:
        fehler.append(name)


def baue_zip(eintraege):
    buf = io.BytesIO()
    with zipfile.ZipFile(buf, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        for pfad, inhalt in eintraege.items():
            zf.writestr(pfad, inhalt)
    return buf.getvalue()


def baue_unitypackage(eintraege):
    import tarfile
    buf = io.BytesIO()
    with tarfile.open(fileobj=buf, mode="w:gz") as tf:
        for idx, (pfad, inhalt) in enumerate(eintraege.items()):
            guid = f"0000000000000000000000000000000{idx}"
            for name, raw in (("pathname", pfad.encode("utf-8")), ("asset", inhalt)):
                ti = tarfile.TarInfo(f"{guid}/{name}")
                ti.size = len(raw)
                tf.addfile(ti, io.BytesIO(raw))
    return buf.getvalue()


def zu_posix(pfad):
    pfad = os.path.abspath(pfad)
    if os.name == "nt" and len(pfad) >= 2 and pfad[1] == ":":
        return "/" + pfad[0].lower() + pfad[2:].replace("\\", "/")
    return pfad


def finde_bash():
    if os.name == "nt":
        git_bash = r"C:\Program Files\Git\bin\bash.exe"
        if os.path.isfile(git_bash):
            return git_bash
    b = shutil.which("bash")
    if not b:
        raise RuntimeError("bash nicht gefunden")
    return b


def richte_werkzeuge_ein(bin_dir, py_posix):
    """Stellt python3/unzip-Wrapper bereit, falls das Host-System (z. B. Windows Git Bash) sie nicht hat."""
    if not shutil.which("python3"):
        p3 = os.path.join(bin_dir, "python3")
        with open(p3, "w", encoding="utf-8", newline="\n") as f:
            f.write(f'#!/usr/bin/env bash\nexec "{py_posix}" "$@"\n')
        os.chmod(p3, 0o755)

    # Auf Linux/CI wird das echte System-unzip verwendet. Nur wenn unzip fehlt, emuliert ein Python-Helfer
    # genau die benötigten Flags (-tqq und -q -o <zip> -d <ziel>) inklusive Exit 9 bei fehlender EOCD.
    if not shutil.which("unzip"):
        helper = os.path.join(bin_dir, "_unzip_helper.py")
        with open(helper, "w", encoding="utf-8", newline="\n") as f:
            f.write(
                """import os, sys, zipfile
args = sys.argv[1:]
test_only = "-tqq" in args or "-t" in args
dest = None
zpath = None
i = 0
while i < len(args):
    a = args[i]
    if a == "-d" and i + 1 < len(args):
        dest = args[i + 1]
        i += 2
    elif a.startswith("-"):
        i += 1
    else:
        zpath = a
        i += 1
if not zpath or not os.path.isfile(zpath):
    sys.exit(9)
data = open(zpath, "rb").read()
if b"PK\\x05\\x06" not in data:
    sys.stderr.write("  End-of-central-directory signature not found.\\n")
    sys.exit(9)
try:
    with zipfile.ZipFile(zpath, "r") as zf:
        bad = zf.testzip()
        if bad is not None:
            sys.exit(2)
        if not test_only:
            os.makedirs(dest or ".", exist_ok=True)
            zf.extractall(dest or ".")
except zipfile.BadZipFile:
    sys.exit(9)
sys.exit(0)
"""
            )
        uz = os.path.join(bin_dir, "unzip")
        with open(uz, "w", encoding="utf-8", newline="\n") as f:
            f.write(f'#!/usr/bin/env bash\nexec "{py_posix}" "{zu_posix(helper)}" "$@"\n')
        os.chmod(uz, 0o755)


def schreibe_mock_gh(bin_dir, state_dir, assets, verhalten, mit_view=True):
    """Schreibt ein Mock-`gh`-Skript in bin_dir.

    assets: dict[name, bytes]
    verhalten: list[dict[name, tuple[mode, rc]]] je Download-Versuch (mode: 'ok'|'trunc'|'empty'),
               oder letzter Eintrag wird für weitere Versuche wiederholt.
    """
    raw_dir = os.path.join(state_dir, "raw")
    os.makedirs(raw_dir, exist_ok=True)
    meta_lines = []
    for name, data in assets.items():
        with open(os.path.join(raw_dir, name), "wb") as f:
            f.write(data)
        with open(os.path.join(raw_dir, name + ".trunc"), "wb") as f:
            f.write(data[: max(16, len(data) // 2)])
        sha = hashlib.sha256(data).hexdigest()
        meta_lines.append(f"{name}\t{len(data)}\tsha256:{sha}")

    meta_file = os.path.join(state_dir, "meta.tsv")
    with open(meta_file, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(meta_lines) + ("\n" if meta_lines else ""))

    plan_py = os.path.join(state_dir, "gh_impl.py")
    with open(plan_py, "w", encoding="utf-8", newline="\n") as f:
        f.write(
            """import fnmatch, json, os, shutil, sys
STATE = sys.argv[1]
MIT_VIEW = sys.argv[2] == "1"
VERHALTEN = json.loads(sys.argv[3])
args = sys.argv[4:]
cmd = " ".join(args[:2])
log = open(os.path.join(STATE, "gh.log"), "a", encoding="utf-8")

if cmd == "release list":
    log.write("list\\n")
    if os.environ.get("LEERE_TAGS") == "1":
        sys.exit(0)
    print("stufe1")
    sys.exit(0)

if cmd == "release view":
    log.write("view\\n")
    if not MIT_VIEW:
        sys.exit(1)
    print(open(os.path.join(STATE, "meta.tsv"), encoding="utf-8").read(), end="")
    sys.exit(0)

if cmd == "release download":
    dest = "."
    skip = False
    patterns = []
    i = 2
    while i < len(args):
        if args[i] == "-D" and i + 1 < len(args):
            dest = args[i + 1]; i += 2
        elif args[i] == "--skip-existing":
            skip = True; i += 1
        elif args[i] == "-p" and i + 1 < len(args):
            patterns.append(args[i + 1]); i += 2
        elif args[i] in ("-R",) and i + 1 < len(args):
            i += 2
        else:
            i += 1
    cnt_file = os.path.join(STATE, "dl_count")
    n = int(open(cnt_file).read()) + 1 if os.path.exists(cnt_file) else 1
    open(cnt_file, "w").write(str(n))
    plan = VERHALTEN[min(n - 1, len(VERHALTEN) - 1)]
    os.makedirs(dest, exist_ok=True)
    rc = 0
    matched = False
    for name, spec in plan["files"].items():
        if patterns and not any(fnmatch.fnmatch(name, p) for p in patterns):
            continue
        matched = True
        ziel = os.path.join(dest, name)
        if skip and os.path.exists(ziel):
            log.write(f"dl#{n}:skip:{name}\\n")
            continue
        mode = spec
        log.write(f"dl#{n}:write:{mode}:{name}\\n")
        if mode == "ok":
            shutil.copyfile(os.path.join(STATE, "raw", name), ziel)
        elif mode == "trunc":
            shutil.copyfile(os.path.join(STATE, "raw", name + ".trunc"), ziel)
            sys.stderr.write("connection reset by peer\\n")
        elif mode == "empty":
            open(ziel, "wb").close()
    if patterns and not matched:
        rc = 1
    else:
        rc = plan.get("rc", 0)
    log.write(f"dl#{n}:rc={rc}\\n")
    sys.exit(rc)

sys.exit(1)
"""
        )

    import json as _json
    gh_sh = os.path.join(bin_dir, "gh")
    py_posix = zu_posix(sys.executable)
    plan_json = _json.dumps(verhalten).replace("'", "'\"'\"'")
    with open(gh_sh, "w", encoding="utf-8", newline="\n") as f:
        f.write(
            f'#!/usr/bin/env bash\nexec "{py_posix}" "{zu_posix(plan_py)}" '
            f'"{zu_posix(state_dir)}" "{"1" if mit_view else "0"}" \'{plan_json}\' "$@"\n'
        )
    os.chmod(gh_sh, 0o755)


def run_bash(bash_bin, cmd, bin_dir, extra_env=None):
    env = os.environ.copy()
    env["PATH"] = bin_dir + os.pathsep + env.get("PATH", "")
    env["GH_TOKEN"] = "test-token"
    env["NETZ_PAUSE"] = "0"
    if extra_env:
        env.update(extra_env)
    return subprocess.run(
        [bash_bin, "-c", cmd],
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
        env=env,
    )


def main():
    bash_bin = finde_bash()
    py_posix = zu_posix(sys.executable)
    skript_posix = zu_posix(SKRIPT)

    good_leeches = baue_zip({
        "leeches/mesh.txt": b"Bornim Leech Mesh Data " * 40,
        "leeches/info.json": b'{"ok": true, "frames": 24}\n',
    })
    good_zweites = baue_zip({"zweites/ok.txt": b"zweites paket intakt " * 20})

    # (a) Gegenbeweis: alte Logik (--skip-existing ohne Prüfung/Löschung) läuft mit abgeschnittener .zip in Exit 9
    with tempfile.TemporaryDirectory() as tmp:
        bin_dir = os.path.join(tmp, "bin")
        state_dir = os.path.join(tmp, "state")
        kauf_dir = os.path.join(tmp, "kauf")
        os.makedirs(bin_dir); os.makedirs(state_dir); os.makedirs(os.path.join(kauf_dir, ".git"))
        richte_werkzeuge_ein(bin_dir, py_posix)
        schreibe_mock_gh(
            bin_dir,
            state_dir,
            {"mobile.leeches.collection.zip": good_leeches},
            [
                {"files": {"mobile.leeches.collection.zip": "trunc"}, "rc": 1},
                {"files": {"mobile.leeches.collection.zip": "ok"}, "rc": 0},
            ],
        )
        alt_cmd = (
            f'set -euo pipefail; K="{zu_posix(kauf_dir)}"; '
            'gh release download stufe1 -R x/y -D "$K/anhang/stufe1" --skip-existing || true; '
            'gh release download stufe1 -R x/y -D "$K/anhang/stufe1" --skip-existing; '
            'unzip -q -o "$K/anhang/stufe1/mobile.leeches.collection.zip" -d "$K/anhang/stufe1/mobile.leeches.collection"'
        )
        res_alt = run_bash(bash_bin, alt_cmd, bin_dir)
        pruefe(
            "(a) alte Logik (--skip-existing ohne Löschung) stirbt an unzip Exit 9",
            res_alt.returncode == 9 and "End-of-central-directory" in res_alt.stderr,
            f"rc={res_alt.returncode} err={res_alt.stderr.strip()}",
        )

    # (b) Neue Logik mit Mock-gh: Versuch 1 bricht ab -> defekte .zip gelöscht -> Versuch 2 lädt nach -> Exit 0
    with tempfile.TemporaryDirectory() as tmp:
        bin_dir = os.path.join(tmp, "bin")
        state_dir = os.path.join(tmp, "state")
        kauf_dir = os.path.join(tmp, "kauf")
        os.makedirs(bin_dir); os.makedirs(state_dir); os.makedirs(os.path.join(kauf_dir, ".git"))
        richte_werkzeuge_ein(bin_dir, py_posix)
        schreibe_mock_gh(
            bin_dir,
            state_dir,
            {"zweites.zip": good_zweites, "mobile.leeches.collection.zip": good_leeches},
            [
                {"files": {"zweites.zip": "ok", "mobile.leeches.collection.zip": "trunc"}, "rc": 1},
                {"files": {"zweites.zip": "ok", "mobile.leeches.collection.zip": "ok"}, "rc": 0},
            ],
            mit_view=True,
        )
        res = run_bash(bash_bin, f'bash "{skript_posix}" "{zu_posix(kauf_dir)}"', bin_dir)
        gh_log_p = os.path.join(state_dir, "gh.log")
        gh_log = open(gh_log_p, encoding="utf-8").read().splitlines() if os.path.exists(gh_log_p) else []
        entpackt_a = os.path.join(kauf_dir, "anhang", "stufe1", "mobile.leeches.collection", "leeches", "mesh.txt")
        entpackt_b = os.path.join(kauf_dir, "anhang", "stufe1", "zweites", "zweites", "ok.txt")
        pruefe(
            "(b) neue Logik: Exit 0, defekte .zip gelöscht & in Versuch 2 neu geladen, intakte übersprungen",
            res.returncode == 0
            and "dl#1:write:trunc:mobile.leeches.collection.zip" in gh_log
            and "dl#2:write:ok:mobile.leeches.collection.zip" in gh_log
            and "dl#2:skip:zweites.zip" in gh_log
            and os.path.isfile(entpackt_a)
            and os.path.isfile(entpackt_b),
            f"rc={res.returncode} log={gh_log} err={res.stderr.strip()}",
        )

    # (c) Ohne release-view-Metadaten + stummer Abbruch (gh Exit 0): unzip -tqq fängt trotzdem und lädt neu
    with tempfile.TemporaryDirectory() as tmp:
        bin_dir = os.path.join(tmp, "bin")
        state_dir = os.path.join(tmp, "state")
        kauf_dir = os.path.join(tmp, "kauf")
        os.makedirs(bin_dir); os.makedirs(state_dir); os.makedirs(os.path.join(kauf_dir, ".git"))
        richte_werkzeuge_ein(bin_dir, py_posix)
        schreibe_mock_gh(
            bin_dir,
            state_dir,
            {"mobile.leeches.collection.zip": good_leeches},
            [
                {"files": {"mobile.leeches.collection.zip": "trunc"}, "rc": 0},
                {"files": {"mobile.leeches.collection.zip": "ok"}, "rc": 0},
            ],
            mit_view=False,
        )
        res = run_bash(bash_bin, f'bash "{skript_posix}" "{zu_posix(kauf_dir)}"', bin_dir)
        gh_log_p = os.path.join(state_dir, "gh.log")
        gh_log = open(gh_log_p, encoding="utf-8").read().splitlines() if os.path.exists(gh_log_p) else []
        entpackt_a = os.path.join(kauf_dir, "anhang", "stufe1", "mobile.leeches.collection", "leeches", "mesh.txt")
        pruefe(
            "(c) ohne release-view + stummer Truncation-Exit-0: über unzip -tqq erkannt, gelöscht, neu geladen",
            res.returncode == 0
            and "dl#1:write:trunc:mobile.leeches.collection.zip" in gh_log
            and "dl#2:write:ok:mobile.leeches.collection.zip" in gh_log
            and os.path.isfile(entpackt_a),
            f"rc={res.returncode} log={gh_log} err={res.stderr.strip()}",
        )

    # (d) Dauerhaft kaputte .zip in allen 4 Versuchen: Abbruch vor dem Entpacken aller Zips (auch intakte nicht entpackt)
    with tempfile.TemporaryDirectory() as tmp:
        bin_dir = os.path.join(tmp, "bin")
        state_dir = os.path.join(tmp, "state")
        kauf_dir = os.path.join(tmp, "kauf")
        os.makedirs(bin_dir); os.makedirs(state_dir); os.makedirs(os.path.join(kauf_dir, ".git"))
        richte_werkzeuge_ein(bin_dir, py_posix)
        schreibe_mock_gh(
            bin_dir,
            state_dir,
            {"zweites.zip": good_zweites, "mobile.leeches.collection.zip": good_leeches},
            [{"files": {"zweites.zip": "ok", "mobile.leeches.collection.zip": "trunc"}, "rc": 1}],
            mit_view=True,
        )
        res = run_bash(bash_bin, f'bash "{skript_posix}" "{zu_posix(kauf_dir)}"', bin_dir)
        kaputt_zip = os.path.join(kauf_dir, "anhang", "stufe1", "mobile.leeches.collection.zip")
        zweites_ordner = os.path.join(kauf_dir, "anhang", "stufe1", "zweites")
        pruefe(
            "(d) 4x kaputte .zip: bricht mit Fehler != 0 ab, löscht defekte Datei, entpackt vorher nichts",
            res.returncode != 0 and not os.path.exists(kaputt_zip) and not os.path.exists(zweites_ordner),
            f"rc={res.returncode} zip_da={os.path.exists(kaputt_zip)} zweites_da={os.path.exists(zweites_ordner)}",
        )

    # (e) MUSTER-Modus mit abgebrochenem Download: zweiter Versuch lädt nach und entpackt
    with tempfile.TemporaryDirectory() as tmp:
        bin_dir = os.path.join(tmp, "bin")
        state_dir = os.path.join(tmp, "state")
        kauf_dir = os.path.join(tmp, "kauf")
        os.makedirs(bin_dir); os.makedirs(state_dir); os.makedirs(os.path.join(kauf_dir, ".git"))
        richte_werkzeuge_ein(bin_dir, py_posix)
        schreibe_mock_gh(
            bin_dir,
            state_dir,
            {"zweites.zip": good_zweites, "mobile.leeches.collection.zip": good_leeches},
            [
                {"files": {"mobile.leeches.collection.zip": "trunc"}, "rc": 1},
                {"files": {"mobile.leeches.collection.zip": "ok"}, "rc": 0},
            ],
            mit_view=False,
        )
        res = run_bash(
            bash_bin,
            f'bash "{skript_posix}" "{zu_posix(kauf_dir)}"',
            bin_dir,
            extra_env={"MUSTER": "mobile*"},
        )
        entpackt_a = os.path.join(kauf_dir, "anhang", "stufe1", "mobile.leeches.collection", "leeches", "mesh.txt")
        pruefe(
            "(e) MUSTER-Modus: defekte .zip nach Versuch 1 gelöscht und nachgeladen (Exit 0)",
            res.returncode == 0 and os.path.isfile(entpackt_a),
            f"rc={res.returncode} err={res.stderr.strip()}",
        )

    # (f) Vorbestehende defekte .zip bei leerem TAGS-Lauf (wie bau_am_rechner.py): vor dem Entpacken erkannt & gelöscht
    with tempfile.TemporaryDirectory() as tmp:
        bin_dir = os.path.join(tmp, "bin")
        state_dir = os.path.join(tmp, "state")
        kauf_dir = os.path.join(tmp, "kauf")
        stufe_dir = os.path.join(kauf_dir, "anhang", "stufe1")
        os.makedirs(bin_dir); os.makedirs(state_dir)
        os.makedirs(os.path.join(kauf_dir, ".git")); os.makedirs(stufe_dir)
        with open(os.path.join(stufe_dir, "zweites.zip"), "wb") as f:
            f.write(good_zweites)
        with open(os.path.join(stufe_dir, "vorher_kaputt.zip"), "wb") as f:
            f.write(good_leeches[: len(good_leeches) // 2])
        richte_werkzeuge_ein(bin_dir, py_posix)
        schreibe_mock_gh(bin_dir, state_dir, {}, [], mit_view=False)
        res = run_bash(
            bash_bin,
            f'bash "{skript_posix}" "{zu_posix(kauf_dir)}"',
            bin_dir,
            extra_env={"LEERE_TAGS": "1"},
        )
        pruefe(
            "(f) leerer TAGS-Lauf mit vorbestehender defekter .zip: gelöscht, Exit != 0, nichts entpackt",
            res.returncode != 0
            and not os.path.exists(os.path.join(stufe_dir, "vorher_kaputt.zip"))
            and not os.path.exists(os.path.join(stufe_dir, "zweites")),
            f"rc={res.returncode} err={res.stderr.strip()}",
        )

    # (g) Nicht-Zip-Anhänge: halbes .glb (Größe/SHA) und halbes .unitypackage (tarfile) gelöscht & nachgeladen
    good_upkg = baue_unitypackage({"Assets/ok.txt": b"unity-daten " * 30})
    good_glb = b"glTF\x02\x00\x00\x00" + b"X" * 120
    with tempfile.TemporaryDirectory() as tmp:
        bin_dir = os.path.join(tmp, "bin")
        state_dir = os.path.join(tmp, "state")
        kauf_dir = os.path.join(tmp, "kauf")
        os.makedirs(bin_dir); os.makedirs(state_dir); os.makedirs(os.path.join(kauf_dir, ".git"))
        richte_werkzeuge_ein(bin_dir, py_posix)
        schreibe_mock_gh(
            bin_dir,
            state_dir,
            {"modell.glb": good_glb, "paket.unitypackage": good_upkg},
            [
                {"files": {"modell.glb": "trunc", "paket.unitypackage": "trunc"}, "rc": 1},
                {"files": {"modell.glb": "ok", "paket.unitypackage": "ok"}, "rc": 0},
            ],
            mit_view=True,
        )
        res = run_bash(bash_bin, f'bash "{skript_posix}" "{zu_posix(kauf_dir)}"', bin_dir)
        glb_p = os.path.join(kauf_dir, "anhang", "stufe1", "modell.glb")
        upkg_out = os.path.join(kauf_dir, "anhang", "stufe1", "paket", "Assets", "ok.txt")
        pruefe(
            "(g) halbes .glb (Größe/SHA) & .unitypackage (tarfile): gelöscht, nachgeladen, entpackt (Exit 0)",
            res.returncode == 0
            and os.path.isfile(glb_p)
            and open(glb_p, "rb").read() == good_glb
            and os.path.isfile(upkg_out),
            f"rc={res.returncode} err={res.stderr.strip()}",
        )

    print(f"KAUF_LADEN_TEST: {len(fehler)} Fehler")
    return 1 if fehler else 0


if __name__ == "__main__":
    sys.exit(main())

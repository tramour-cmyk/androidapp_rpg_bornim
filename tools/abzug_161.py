#!/usr/bin/env python3
"""161 Schritt 0: Abzug der Werte je Figur und je Gegenstand eines Commits und Vergleich zweier Commits.

Baut den Commit in einem eigenen Arbeitsbaum (git worktree) wie der Bau (godot.yml „Karten und Texte“: werte.json,
figuren.py --katalog, gegenstaende.json), zieht per Godot headless godot/tests/abzug_161.gd (Tabellen.lade, Brs.monster,
Brs.begleiter, Läden) und legt figuren.json mit sortierten Schlüsseln dazu. Werkzeug am Rechner, nicht im Bau (Chef 14.12., 17:19).

  python3 tools/abzug_161.py <commit>                  Abzug nach abzug-<commit>.json (aktueller Ordner)
  python3 tools/abzug_161.py <vorher> <nachher>        beide ziehen, vergleichen; Ausgang 1 bei Unterschied
  Für den Arbeitsstand: <nachher> = .  (der Ordner selbst, ohne worktree)
Godot: Umgebung GODOT, sonst ~/godot/godot.
"""
import json, os, shutil, subprocess, sys, tempfile
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
GODOT = os.environ.get("GODOT", str(Path.home() / "godot/godot"))


def baue(baum: Path) -> None:
    d = baum / "godot/daten"
    shutil.copy(baum / "tools/sim444/werte.json", d)
    subprocess.run([sys.executable, str(baum / "tools/figuren.py"), "--katalog", str(d / "figuren.json")], cwd=baum, check=True,
                   stdout=subprocess.DEVNULL)
    shutil.copy(baum / "tools/gegenstaende/gegenstaende.json", d)


def godot(baum: Path, *args: str) -> str:
    r = subprocess.run([GODOT, "--headless", "--path", str(baum / "godot"), *args], capture_output=True, text=True, timeout=600)
    return r.stdout + r.stderr


def abzug(commit: str, ziel: Path, arbeit: Path) -> dict:
    if commit == ".":
        baum = WURZEL
    else:
        baum = arbeit / commit.replace("/", "_")
        subprocess.run(["git", "-C", str(WURZEL), "worktree", "add", "--detach", "-f", str(baum), commit], check=True,
                       capture_output=True)
        # abzug_161.gd gibt es in alten Ständen noch nicht: immer die Fassung aus dem Arbeitsstand
        shutil.copy(WURZEL / "godot/tests/abzug_161.gd", baum / "godot/tests/abzug_161.gd")
    try:
        baue(baum)
        godot(baum, "--import")
        aus = Path(tempfile.mktemp(suffix=".json"))
        log = godot(baum, "-s", "res://tests/abzug_161.gd", "--", "--aus=" + str(aus))
        zeile = [z for z in log.splitlines() if z.startswith("ABZUG161") or "SCRIPT ERROR" in z]
        print(commit, *zeile, sep="\n  ")
        if not aus.exists():
            sys.exit("abzug_161: kein Abzug für %s\n%s" % (commit, log[-2000:]))
        a = {"spiel": json.loads(aus.read_text()), "figuren": json.loads((baum / "godot/daten/figuren.json").read_text())}
        a["figuren"].pop("_quelle", None)     # Erzeugungshinweis, kein Wert
        # 161 Schritt 4a: Kopie der Monsterblöcke für brs.gd lade(); verglichen wird, was das Spiel daraus liest (spiel/monster_roh)
        a["figuren"].pop("monsterwerte", None)
        ziel.write_text(json.dumps(a, ensure_ascii=False, sort_keys=True, indent=1))
        return a
    finally:
        if commit != ".":
            subprocess.run(["git", "-C", str(WURZEL), "worktree", "remove", "--force", str(baum)], capture_output=True)


def unterschiede(a, b, pfad="") -> list:
    if isinstance(a, dict) and isinstance(b, dict):
        out = []
        for k in sorted(set(a) | set(b), key=str):
            if k not in a or k not in b:
                out.append("%s/%s nur %s" % (pfad, k, "nachher" if k not in a else "vorher"))
            else:
                out += unterschiede(a[k], b[k], "%s/%s" % (pfad, k))
        return out
    if isinstance(a, list) and isinstance(b, list) and len(a) == len(b):
        out = []
        for i, (x, y) in enumerate(zip(a, b)):
            out += unterschiede(x, y, "%s[%d]" % (pfad, i))
        return out
    # Typ zählt mit (Prüfer 17.12.: in Python ist 1 == 1.0 == True)
    return [] if a == b and type(a) is type(b) else ["%s: %s -> %s" % (pfad, json.dumps(a, ensure_ascii=False)[:120], json.dumps(b, ensure_ascii=False)[:120])]


def main() -> None:
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    arbeit = Path(tempfile.mkdtemp(prefix="abzug161-"))
    zuege = [abzug(c, Path("abzug-%s.json" % c.replace("/", "_").replace(".", "arbeit")), arbeit) for c in sys.argv[1:]]
    if len(zuege) == 2:
        u = unterschiede(*zuege)
        for z in u[:200]:
            print("UNTERSCHIED " + z)
        print("abzug_161: %d Unterschiede" % len(u))
        sys.exit(1 if u else 0)


if __name__ == "__main__":
    main()

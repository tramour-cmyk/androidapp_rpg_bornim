#!/usr/bin/env python3
"""1387: Takt der Übersicht-Commits an echten Pushzeiten 22.–26.11. nachrechnen (tools/zug_index_takt_daten.txt).

Rot, wenn die neue Regel an einem Tag mehr als 50 Commits ergäbe, der jüngste Stand länger als 80 min ausbliebe oder die Regel
nicht in zug-index.yml steht; ebenso, wenn der Versionslauf (workflow_run, 894) bei einer Übersicht jünger als 20 min die
Version 0.348.<Laufnummer> nicht sofort in die t<n>-Prüfliste schreibt (Schritt aus zug-index.yml echt ausgeführt, schritt_probe).
Die Verspätung ist nach oben begrenzt durch ABSTAND − KAPPE + TAKT + Laufzeit (ohne Push, ohne Zeitplan, nur Herzschlag-Kette). Die heutige Regel (4ab0c0655) muss an 22.–25.11. über 60 liegen (zeigt den Fehler)."""
import collections
import os
import shutil
import subprocess
import sys
import tempfile
import time
from datetime import datetime
from zoneinfo import ZoneInfo

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import zug_index_takt as takt  # noqa: E402

BERLIN = ZoneInfo("Europe/Berlin")
HIER = os.path.dirname(os.path.abspath(__file__))
# Gezählt 29.11.: TZ=Europe/Berlin git log origin/main --since=<Tag> --until=<Tag 23:59:59> --format=%s | grep -c '^Chefsache: Übersicht'
ECHT_ALT = {"22.11.": 110, "23.11.": 69, "24.11.": 69, "25.11.": 66, "26.11.": 67}


def lade():
    zeilen = [z.strip() for z in open(os.path.join(HIER, "zug_index_takt_daten.txt"), encoding="utf-8")]
    return [datetime.fromisoformat(z).replace(tzinfo=BERLIN).timestamp() for z in zeilen if z and not z.startswith("#")]


def lade_godot():
    zeilen = [z.split() for z in open(os.path.join(HIER, "zug_index_takt_godot.txt"), encoding="utf-8") if z.strip() and z[0] != "#"]
    return [datetime.fromisoformat(f"{d} {u}").replace(tzinfo=BERLIN).timestamp() for d, u, _ in zeilen]


def schritt(yml):
    """Skript des Schritts „Übersicht schreiben und pushen“ aus zug-index.yml."""
    import yaml
    for st in yaml.safe_load(yml)["jobs"]["index"]["steps"]:
        if st.get("name") == "Übersicht schreiben und pushen":
            return st["run"]
    raise SystemExit("zug-index.yml ohne Schritt „Übersicht schreiben und pushen“")


def schritt_probe(yml, ereignis, alter_min=5):
    """Führt den Schritt in einem Wegwerf-Repo aus: letzte Übersicht `alter_min` min alt, zug-index.py (Attrappe) trägt nur die
    Version nach (wie versionen_nachtragen). Liefert True, wenn origin/main danach die Version in der Prüfliste hat."""
    tmp = tempfile.mkdtemp(prefix="takt1387-")
    try:
        lauf = lambda *a, **k: subprocess.run(a, cwd=k.pop("cwd", arbeit), check=True, capture_output=True, text=True, **k)
        ursprung, arbeit = os.path.join(tmp, "ursprung.git"), os.path.join(tmp, "arbeit")
        subprocess.run(["git", "init", "-q", "--bare", "-b", "main", ursprung], check=True)
        subprocess.run(["git", "clone", "-q", ursprung, arbeit], check=True, capture_output=True)
        os.makedirs(os.path.join(arbeit, "tools"))
        os.makedirs(os.path.join(arbeit, "docs", "chefsache", "ansehen"))
        shutil.copy(os.path.join(HIER, "zug_index_takt.py"), os.path.join(arbeit, "tools"))
        pruef = os.path.join(arbeit, "docs", "chefsache", "ansehen", "t600-probe.md")
        open(pruef, "w").write("# Build 600 · PR #12 · Probe\n")
        open(os.path.join(arbeit, "docs", "chefsache", "README.md"), "w").write("Übersicht\n")
        open(os.path.join(arbeit, "tools", "zug-index.py"), "w").write(
            "p='docs/chefsache/ansehen/t600-probe.md'\ns=open(p).read()\nopen(p,'w').write(s.replace('Build 600 ·','Build 600 · 0.348.600 ·'))\n")
        lauf("git", "-c", "user.name=t", "-c", "user.email=t@t", "checkout", "-q", "-b", "main")
        lauf("git", "add", "-A")
        alt = str(int(time.time()) - alter_min * 60)
        env = dict(os.environ, GIT_AUTHOR_DATE=f"@{alt}", GIT_COMMITTER_DATE=f"@{alt}")
        lauf("git", "-c", "user.name=t", "-c", "user.email=t@t", "commit", "-qm", "Chefsache: Übersicht mit Rollen", env=env)
        lauf("git", "push", "-q", "origin", "main")
        skript = schritt(yml).replace("${{ github.event_name }}", ereignis)
        r = subprocess.run(["bash", "-e", "-c", skript], cwd=arbeit, capture_output=True, text=True, timeout=120,
                           env=dict(os.environ, TZ="Europe/Berlin", PATH=os.environ["PATH"]))
        kopf = subprocess.run(["git", "--git-dir", ursprung, "show", "main:docs/chefsache/ansehen/t600-probe.md"],
                              capture_output=True, text=True).stdout
        print(f"  Schritt mit {ereignis}, letzte Übersicht {alter_min} min alt: Exit {r.returncode}, Prüfliste „{kopf.strip()}“"
              f"{' | ' + r.stdout.strip().splitlines()[-1] if r.stdout.strip() else ''}")
        return "0.348.600" in kopf
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def je_tag(zeiten):
    c = collections.Counter(datetime.fromtimestamp(t, BERLIN).strftime("%d.%m.") for t in zeiten)
    return {tag: c.get(tag, 0) for tag in ECHT_ALT}


def main():
    fehler = []
    # Einheit warten()
    assert takt.warten(1000, None) == 0
    assert takt.warten(5000, 1000) == 0
    assert takt.warten(1000 + 600, 1000) is None      # 20 min zu früh: ohne Commit enden, Nachlauf holt nach
    assert takt.warten(1000 + 1500, 1000) == 300      # 5 min zu früh: warten
    pushes = lade()
    assert len(pushes) > 1000, len(pushes)
    godot = lade_godot()
    assert len(godot) == 18, len(godot)
    alt, min_alt = takt.simuliere_alt(pushes, versionen=godot)
    neu, verspaetung, min_neu, gewartet = takt.simuliere_neu(pushes, versionen=godot)
    a, b = je_tag(alt), je_tag(neu)
    tage = len(ECHT_ALT)
    print(f"{len(pushes)} Pushes, {len(godot)} Godot-Läufe (je ein Versionslauf, eingerechnet), {tage} Tage; Commits je Tag: echt (alte Regel, mit Stempelfilter) / alte Regel nachgerechnet / neue Regel")
    for tag in ECHT_ALT:
        print(f"  {tag}  {ECHT_ALT[tag]:4d} / {a[tag]:4d} / {b[tag]:3d}")
        if tag != "26.11." and not (ECHT_ALT[tag] > 60 and a[tag] > 60):
            fehler.append(f"{tag}: alte Regel nicht über 60 (Test zeigt den Fehler nicht)")
        if b[tag] > 50:
            fehler.append(f"{tag}: neue Regel {b[tag]} Commits (über 50)")
    grenze = (takt.ABSTAND - takt.KAPPE + takt.TAKT + 60) / 60
    print(f"größte Verspätung des jüngsten Stands (neu): {verspaetung / 60:.1f} min nachgerechnet, höchstens {grenze:.0f} min"
          " (ohne Push und ohne Zeitplan, Nachlauf über die Herzschlag-Kette)")
    print(f"Runner-Minuten je Tag (abgerechnet, auf volle Minuten je Job): alt {min_alt / tage:.0f}, neu {min_neu / tage:.0f},"
          f" Mehrkosten {(min_neu - min_alt) / tage:+.0f}; davon Warten neu {gewartet / 60 / tage:.0f} min")
    if verspaetung > 80 * 60 or grenze > 80:
        fehler.append(f"Verspätung {verspaetung / 60:.1f} min (Grenze {grenze:.0f}) über 80 min")
    yml = open(os.path.join(HIER, "..", ".github", "workflows", "zug-index.yml"), encoding="utf-8").read()
    # 1387 (drittes Nein, Prüfer 29.11., 20:40): Versionslauf schreibt trotz jüngerer Übersicht, Index-Lauf bleibt gedrosselt
    print("Schritt „Übersicht schreiben und pushen“ echt ausgeführt (Wegwerf-Repo):")
    if not schritt_probe(yml, "workflow_run"):
        fehler.append("workflow_run schreibt bei jüngerer Übersicht (5 min) die Version 0.348.600 nicht in die Prüfliste")
    if schritt_probe(yml, "push"):
        fehler.append("push schreibt trotz Übersicht jünger als 20 min (Drosselung fehlt)")
    for muss in ("tools/zug_index_takt.py", "cancel-in-progress: false"):
        if muss not in yml:
            fehler.append(f"zug-index.yml ohne {muss!r}")
    kette = open(os.path.join(HIER, "..", ".github", "workflows", "herzschlag-kette.yml"), encoding="utf-8").read()
    if "gh workflow run zug-index.yml" not in kette:
        fehler.append("Herzschlag-Kette stößt zug-index.yml nicht an (Nachlauf fehlt)")
    if "sleep 60" in yml:
        fehler.append("zug-index.yml hat noch die alte 60-s-Wartezeit")
    for f in fehler:
        print("FEHLER:", f)
    print("rot" if fehler else "grün")
    return 1 if fehler else 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""2129 (Prüfer Fritz 14:56): Auftragsköpfe von Hand („## Auftrag (29.11., 20:33, Jutta)“ in 1189, 3a2c57090e) gehen an
auftrag.pruefen vorbei; die Commit-Prüfung hält einen neuen Kopf in docs/vorgang/*.md an, der nicht auf lauf.AUFTRAG_KOPF passt.
Aufruf: python3 tools/auftrag_kopf_2129_test.py"""
import os, shutil, subprocess, sys, tempfile
HIER = os.path.dirname(os.path.abspath(__file__))
os.environ["BORNIM_HAKEN_TROCKEN"] = "1"  # 1941: Halte im Test zählen nicht
fehler = 0
def soll(name, ok, info=""):
    global fehler
    print(("gut  " if ok else "ROT  ") + name + ("" if ok else "  " + str(info)[-600:]))
    fehler += not ok

def lauf(kopf):
    """Vorgangsdatei mit diesem Kopf in einem Wegwerf-Repo stagen, Commit-Prüfung laufen lassen: (Exit, Meldungen zum Kopf)."""
    with tempfile.TemporaryDirectory() as t:
        subprocess.run(["git", "init", "-q", "-b", "main", t], check=True)
        os.makedirs(os.path.join(t, "tools")); os.makedirs(os.path.join(t, "docs", "vorgang"))
        for f in os.listdir(HIER):
            if f.endswith(".py"): shutil.copy(os.path.join(HIER, f), os.path.join(t, "tools", f))
        p = "docs/vorgang/9001.md"
        open(os.path.join(t, p), "w", encoding="utf-8").write("# 9001 · Probe\n\n%s\n\n1. **Ziel:** x\n" % kopf)
        subprocess.run(["git", "add", p], cwd=t, check=True)
        r = subprocess.run([sys.executable, "tools/commit-pruefung.py"], cwd=t, capture_output=True, text=True)
        return r.returncode, [z for z in r.stderr.splitlines() if "Auftrag" in z and "Kopf" in z]

for k in ("## Auftrag (29.11., 20:33, Jutta)", "## Auftrag (30.11., 08:55, Zacharias)"):
    rc, m = lauf(k)
    soll("Kopf „%s“ (Name hinter der Zeit): hält an" % k, rc == 1 and m, (rc, m))
for k in ("## Auftrag (29.11., 20:33)", "## Auftrag (Jutta, 29.11., 20:33)", "## Auftrag (Ingolf, Arbeitsplaner, 30.11., 13:32)",
          "## Auftrag (Nora, 22.11., 18:17; ersetzt 17:01)", "## Auftrag (Vorschlag Sokrates)"):
    rc, m = lauf(k)
    soll("Kopf „%s“: geht durch" % k, not m, (rc, m))
print("AUFTRAG_KOPF_2129 %s" % ("gut" if not fehler else "%d rot" % fehler))
sys.exit(1 if fehler else 0)

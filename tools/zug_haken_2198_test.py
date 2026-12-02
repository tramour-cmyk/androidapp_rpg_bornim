# 2198 (Chef 👍 02.12., 21:26, Nachricht 5367): Stop-Haken (zug-haken.py) lässt Sokrates nicht enden, solange uebergabe.py eine offene
# Zeile an Sokrates zeigt; Meldung nennt die Zeilen. Ohne Netz. Aufruf: python3 tools/zug_haken_2198_test.py
import json, os, subprocess, sys, tempfile
HIER = os.path.dirname(os.path.abspath(__file__))
HAKEN = os.path.join(HIER, "zug-haken.py")
fehl = 0
def soll(name, ok, zeige=""):
    global fehl; fehl += not ok; print(("ok  " if ok else "FEHL"), name, ("" if ok else zeige))
KOPF = "# 9 · x\n\n## Übergaben\n\n| Ü | an | was | seit | Zustand |\n|---|---|---|---|---|\n"
def haken(text, zeilen, aktiv=False):
    w = tempfile.mkdtemp(); os.makedirs(os.path.join(w, "docs", "vorgang"))
    open(os.path.join(w, "docs", "vorgang", "9.md"), "w").write(KOPF + "".join("| %s |\n" % z for z in zeilen))
    env = dict(os.environ, BORNIM_WURZEL=w, BORNIM_REGELTREUE=os.path.join(w, "z.tsv"), BORNIM_HAKEN63=os.path.join(w, "h.json"), HOME=w)
    e = {"session_id": "session_T2198", "last_assistant_message": text, "stop_hook_active": aktiv}
    a = subprocess.run([sys.executable, HAKEN], input=json.dumps(e), capture_output=True, text=True, env=env).stdout.strip()
    return json.dumps(json.loads(a), ensure_ascii=False) if a else ""
S = "**Sokrates** [02.12., 21:40] Erledigt."
OFFEN = "9-Ü1 | Sokrates | Frage Margit lesen | 02.12., 21:10 | offen"
a = haken(S, [OFFEN])
soll("Sokrates, offene Zeile an Sokrates: hält an und nennt sie", '"block"' in a and "9-Ü1" in a and "2198" in a, a)
a = haken(S, ["9-Ü2 | Sokrates | x | 02.12., 21:10 | offen (wieder 1)"])
soll("offen (wieder 1) zählt als offen: hält an", '"block"' in a and "9-Ü2" in a, a)
soll("Zeile an Sokrates angenommen: durch", haken(S, ["9-Ü1 | Sokrates | x | 02.12., 21:10 | angenommen 02.12., 21:30 bis 02.12., 22:30 session_x"]) == "")
soll("Zeile erledigt: durch", haken(S, ["9-Ü1 | Sokrates | x | 02.12., 21:10 | erledigt 02.12., 21:30 session_x"]) == "")
soll("offene Zeile an andere Rolle: durch", haken(S, ["9-Ü1 | Prüfer | x | 02.12., 21:10 | offen"]) == "")
soll("andere Rolle, offene Zeile an Sokrates: durch", haken("**Margit** [02.12., 21:40] fertig.", [OFFEN]) == "")
soll("zweites Beenden: durch (keine Schleife)", haken(S, [OFFEN], aktiv=True) == "")
print("ZUG-HAKEN-2198 %s" % ("gut" if not fehl else "%d rot" % fehl))
sys.exit(1 if fehl else 0)

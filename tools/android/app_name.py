#!/usr/bin/env python3
"""622, Name unter dem App-Symbol im Store-Paket (Chef 28.12.): deutsch „Chroniken“, sonst „Chronicles“ (app_name.json).
Das Spiel selbst ist auf jedem nicht deutschen Gerät englisch (sprache.gd waehle), darum ist der englische Name die Grundfassung.
Aufruf vor dem Export, nur am Bauserver: app_name.py <project.godot>. Trägt application/config/name_localized ein (nie einchecken);
daraus schreibt Godot beim Gradle-Export values-de. Eine Datei values-de oder values-en in der Bauvorlage überschriebe Godot; die
Grundfassung und alle übrigen Sprachen der Vorlage füllt es aus package/name im Preset „Android Release“.
Aufruf nach dem Export: app_name.py --pruefe <paket.aab>. Bricht ab, wenn im fertigen Paket ein Name fehlt oder abweicht."""
import json
import os
import sys
import zipfile

from sicherung import feld, felder

TEXT = "godot_project_name_string"   # so heißt der Name in Godots Bauvorlage
with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "app_name.json"), encoding="utf-8") as f:
    NAMEN = json.load(f)


def fehler(was):
    sys.exit("::error::Release-Bau 622: Name unter dem Symbol, " + was)


def eintragen(ziel):
    with open(ziel, encoding="utf-8", newline="") as f:
        zeilen = f.read().splitlines(keepends=True)
    stellen = [i for i, z in enumerate(zeilen) if z.startswith("config/name=")]
    if len(stellen) != 1 or any(z.startswith("config/name_localized") for z in zeilen):
        fehler("%s sieht anders aus als erwartet" % ziel)
    sprachen = {s: n for s, n in NAMEN.items() if s != "grund"}
    zeilen.insert(stellen[0] + 1, "config/name_localized=%s\n" % json.dumps(sprachen, ensure_ascii=False))
    with open(ziel, "w", encoding="utf-8", newline="") as f:
        f.writelines(zeilen)
    print("622 Name: %s in %s" % (sprachen, ziel))


def alle(b, nr):
    return [w for n, w in felder(b) if n == nr]


def namen_im_paket(tabelle):
    """base/resources.pb (ResourceTable aus Resources.proto, aapt2) -> {Sprache: Name}, "" ist die Grundfassung.
    ResourceTable package=2; Package type=3; Type name=2, entry=3; Entry name=2, config_value=6; ConfigValue config=1, value=2;
    Configuration locale=3; Value item=4; Item str=2; String value=1"""
    aus = {}
    for paket in alle(tabelle, 2):
        for typ in alle(paket, 3):
            if feld(typ, 2) != b"string":
                continue
            for eintrag in alle(typ, 3):
                if feld(eintrag, 2) != TEXT.encode():
                    continue
                for w in alle(eintrag, 6):
                    aus[feld(feld(w, 1), 3).decode()] = feld(feld(feld(feld(w, 2), 4), 2), 1).decode()
    return aus


def schilder(knoten):
    """Alle android:label an application, activity und activity-alias im Manifest (XmlNode, siehe sicherung.py)."""
    e = feld(knoten, 1)
    if not e:
        return []
    aus = []
    if feld(e, 3) in (b"application", b"activity", b"activity-alias"):
        aus = [feld(a, 3).decode() for a in alle(e, 4) if feld(a, 2) == b"label"]
    for kind in alle(e, 5):
        aus += schilder(kind)
    return aus


def pruefen(aab):
    with zipfile.ZipFile(aab) as z:
        ist = namen_im_paket(z.read("base/resources.pb"))
        label = schilder(z.read("base/manifest/AndroidManifest.xml"))
    if set(label) != {"@string/" + TEXT}:
        fehler("das Manifest im AAB nennt %s statt @string/%s" % (label, TEXT))
    for sprache in {"", "de", "en"} | set(ist):
        soll = NAMEN.get(sprache.split("-")[0], NAMEN["grund"])
        if ist.get(sprache) != soll:
            fehler("„%s“ im AAB ist „%s“ statt „%s“" % (sprache or "Grundfassung", ist.get(sprache, "nicht da"), soll))
    print("622 Name im AAB: deutsch „%s“, englisch „%s“, Grundfassung „%s“ (%d Sprachen geprüft)" % (ist["de"], ist["en"], ist[""], len(ist) - 1))


if __name__ == "__main__":
    pruefen(sys.argv[2]) if sys.argv[1] == "--pruefe" else eintragen(sys.argv[1])

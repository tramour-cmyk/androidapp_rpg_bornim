#!/usr/bin/env python3
"""622, Spielstand-Sicherung (Chef 25.12.: „Nummer 1, ja.“): Android sichert die vier Spielstände, sonst nichts.
Aufruf: sicherung.py <android_source.zip>. Trägt die zwei Regeldateien neben diesem Skript in Godots Bauvorlage ein und nennt sie
im Manifest der Vorlage; Gradle führt es mit dem Manifest zusammen, das Godot beim Export schreibt (dort steht allowBackup aus
user_data_backup/allow im Preset „Android Release“). user:// ist auf Android getFilesDir(), in den Regeln domain="file"."""
import os
import sys
import zipfile

MANIFEST = "src/main/AndroidManifest.xml"
REGELN = {"android:fullBackupContent": "sicherung_bis11", "android:dataExtractionRules": "sicherung_ab12"}


def main():
    ziel = sys.argv[1]
    hier = os.path.dirname(os.path.abspath(__file__))
    neu = ziel + ".neu"
    with zipfile.ZipFile(ziel) as alt, zipfile.ZipFile(neu, "w", zipfile.ZIP_DEFLATED) as z:
        for i in alt.infolist():
            daten = alt.read(i)
            if i.filename == MANIFEST:
                text = daten.decode("utf-8")
                if text.count("<application\n") != 1 or any(a in text for a in REGELN):
                    sys.exit("FEHLER 622: Manifest der Bauvorlage sieht anders aus als erwartet (%s)" % MANIFEST)
                eintrag = "".join('        %s="@xml/%s"\n' % r for r in REGELN.items())
                daten = text.replace("<application\n", "<application\n" + eintrag).encode("utf-8")
            z.writestr(i, daten)
        for r in REGELN.values():
            z.write(os.path.join(hier, r + ".xml"), "res/xml/%s.xml" % r)
    os.replace(neu, ziel)
    print("622 Sicherung: Regeln %s in der Bauvorlage" % ", ".join(REGELN.values()))


if __name__ == "__main__":
    main()

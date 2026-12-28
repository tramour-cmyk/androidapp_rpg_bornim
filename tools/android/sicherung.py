#!/usr/bin/env python3
"""622, Spielstand-Sicherung (Chef 25.12.: „Nummer 1, ja.“): Android sichert die vier Spielstände, sonst nichts.
Aufruf vor dem Export: sicherung.py <android_source.zip>. Trägt die zwei Regeldateien neben diesem Skript in Godots Bauvorlage ein
und nennt sie im Manifest der Vorlage; Gradle führt es mit dem Manifest zusammen, das Godot beim Export schreibt (dort steht
allowBackup aus user_data_backup/allow im Preset „Android Release“). user:// ist auf Android getFilesDir(), in den Regeln domain="file".
Aufruf nach dem Export: sicherung.py --pruefe <paket.aab>. Bricht ab, wenn im fertigen Manifest die Sicherung nicht an ist oder
eine der zwei Regeln fehlt oder woandershin zeigt."""
import os
import sys
import zipfile

MANIFEST = "src/main/AndroidManifest.xml"
REGELN = {"android:fullBackupContent": "sicherung_bis11", "android:dataExtractionRules": "sicherung_ab12"}


def eintragen(ziel):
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


def felder(b):
    """Protobuf-Nachricht -> Liste (Feldnummer, Inhalt)."""
    aus, i = [], 0

    def zahl():
        nonlocal i
        n = s = 0
        while True:
            c = b[i]
            i += 1
            n |= (c & 127) << s
            s += 7
            if c < 128:
                return n

    while i < len(b):
        nr, art = divmod(zahl(), 8)
        if art == 0:
            wert = zahl()
        else:
            laenge = {1: 8, 5: 4}.get(art) or zahl()
            wert = b[i:i + laenge]
            i += laenge
        aus.append((nr, wert))
    return aus


def feld(b, nr):
    return next((w for n, w in felder(b) if n == nr), b"")


def pruefen(aab):
    # Das Manifest im AAB ist eine XmlNode aus Resources.proto (aapt2): element=1; XmlElement name=3, attribute=4, child=5;
    # XmlAttribute name=2, value=3
    with zipfile.ZipFile(aab) as z:
        wurzel = feld(z.read("base/manifest/AndroidManifest.xml"), 1)
    apps = [e for e in (feld(k, 1) for n, k in felder(wurzel) if n == 5) if e and feld(e, 3) == b"application"]
    if len(apps) != 1:
        sys.exit("::error::Release-Bau 622: %d application im Manifest des AAB statt 1" % len(apps))
    ist = {"android:" + feld(a, 2).decode(): feld(a, 3).decode() for n, a in felder(apps[0]) if n == 4}
    soll = {"android:allowBackup": "true"}
    soll.update({a: "@xml/" + r for a, r in REGELN.items()})
    for a, w in soll.items():
        if ist.get(a) != w:
            sys.exit("::error::Release-Bau 622: Spielstand-Sicherung, %s im AAB ist %s statt %s" % (a, ist.get(a, "nicht da"), w))
    print("622 Sicherung im AAB: " + ", ".join("%s=%s" % p for p in soll.items()))


if __name__ == "__main__":
    pruefen(sys.argv[2]) if sys.argv[1] == "--pruefe" else eintragen(sys.argv[1])

# Hängende Vorgänge, Prüfung 30.11., 08:04 (Auftrag Chef 08:01, an main 3927de4c0; nur gelesen, ungeprüft durch Sokrates)

Abarbeiten: Sokrates-Nachfolger (Entscheide), Disponent (Übergaben, Stände), Arbeitsplaner (Startbedingungen).

## 1 Übergaben offen/angenommen seit vor 02:00 (Disponent)
- Schließen, Vorgang erledigt: 1589.4-Ü58, 1128.3-Ü3, 1387-Ü16, 1268-Ü1.
- Frist abgelaufen, neu vergeben oder schließen: 2068-Ü2, 2046-Ü46, 1627-Ü3.
- Auftrag steht, keine Fachkraft gestartet: 2086-Ü1, 2091-Ü1 (hält 1627 auf), 2092-Ü2.
- Prüfer-Ja „an den Chef“ offen, Vorlage prüfen: 1270.6-Ü3, 1484-Ü5.

## 2 Prüfer-Ja/Nein, danach nichts (Sokrates)
- 431: Prüfer-Ja 25.11., Stand „zu testen, Testbuild Sa“, nicht in B301; 1297, 1174, 861, 1519 hängen dran → nächster Testbuild oder Stand berichtigen.

## 3 Wartet, Grund erfüllt
- 1676 wartet auf 1570 (erledigt 07:42) → Arbeitsplaner: Unterarm-Fehler neu beauftragen.
- 458.3 „zu testen, Film beim Chef“, aber Chef 👎 29.11., 17:33 → Stand Rückläufer, wartet auf 1694 (Sokrates).
- 2032 „ruht, beim Chef“, aber Entscheid 26.11., 01:10 „Shader statt Innenlage“ (Vertretung) → Versuch beauftragen oder Chefsache (Sokrates).
- 1716, 1725 „ruht bis Sa 28.11.“ abgelaufen → wieder vorlegen (Sokrates).

## 4 Startbar, Bedingung nicht erfüllt (Arbeitsplaner)
- 2077 (Start erst nach 2071 fertig), 1588 (nach 2065), 644.5, 1755, 1958, 2064, 1563, 976 → auf „wartet“ setzen.

## 5 Werkzeug: Mischen fehlt bzw. schon gemischt
- Prüfer-Ja, nicht gemischt: 2084 (claude/2084-text-knoepfe, 2 vor main, Ja 29.11., 14:26), 1189 (claude/greta-1189-leichen, 4 vor main, Ja 30.11., 00:26) → Sokrates mischt nach Diff-Prüfung (CLAUDE.md 8).
- „gebaut“, Commit schon auf main: 1100, 1125, 1572, 1610, 1764, 1766, 1767, 1859, 1871, 1894 → erledigt setzen (Disponent); löst 1937.

## 6 Überflüssig durch Chefentscheid (Sokrates)
- 2018, 2019 (Wochenzählung): Chef 24.11., 12:49 „Lass es einfach weg“ → schließen, danach 2027 und 2100 prüfen; behebt Fehler von vorgang.py pruefen.

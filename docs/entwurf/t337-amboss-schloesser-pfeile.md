# Amboss, Schlösser, Pfeile · Build 337 · 0.348 · Amboss, schwere Schlösser, Pfeile, Netz, Zauber
Amboss, Schlösser, Pfeile · Bello · im Bau, APK folgt

Gegengelesen: Bello, 01.01. (Inhalt, Reihenfolge und Lagen). Jede Lage ist am Rechner hergestellt, nicht am Handy.

Auftrag: Chef, 01.01., 11:35 im Chat: „ja, bau das Testbild“. Ohne die vier Zweihandwaffen.

Hier steht nur, wofür du selbst spielen musst. Was du auf Bild oder Film angenommen hast, fehlt mit Absicht.

Ein Weg: über Build 336 installieren und mit 337.1 anfangen, denn der neue Held wird für 337.2 bis 337.4 gebraucht. Danach der Reihe nach: Reiter „Test“, Zeile wählen, „Lage herstellen“.

| # | Team | Nr. | Art | Wo und wie | Passt | Falsch |
|---|---|---|---|---|---|---|
| 337.1 | Spiel | K1-075 | Handy | Hauptmenü → „Neues Spiel“. Mensch und Schmiedelehrling wählen, das Abenteuer beginnen. Dann „Lage herstellen“ (Thessas Laden), einen Streitkolben kaufen und anlegen | Du findest alles ohne Suchen | Du musst suchen; er lässt sich nicht kaufen oder nicht anlegen |
| 337.2 | Spiel | K1-075 | Handy | „Lage herstellen“ (vor Borins ausgebrannter Schmiede, dein Streitkolben ist beschädigt). Den Amboss antippen und flicken. Tippen, wenn der große Ring auf dem kleinen liegt | Du verstehst sofort, was zu tun ist. Ring, Hammerschlag und Klang passen zusammen | Der Amboss reagiert nicht; der Schlag kommt zu früh oder zu spät; du weißt nicht, was du tun sollst |
| 337.3 | Spiel | K1-090 | Handy | „Lage herstellen“ (Truhe im Flüsterwald). Truhe antippen, „Knacken“. Erst kommt ein Ring von außen, dann einer von innen | Schwerer als im letzten Build, aber zu schaffen | Zu leicht oder zu schwer. Bitte sagen, was davon |
| 337.4 | Spiel | K1-090 | Handy | „Lage herstellen“ (Truhe in der Höhle, schweres Schloss). „Knacken“, bis sie aufgeht | Spürbar schwerer als die erste, aber zu schaffen | Nach mehreren Versuchen nur noch ärgerlich |
| 337.5 | Kampf | K1-120 | Handy | „Lage herstellen“ (Jägerkind, drei Goblins). Den Kampf mit dem Bogen zu Ende spielen und auf die Zahl am „Angriff“ achten | Die Zahl sinkt mit jedem Schuss. Pfeile zu zählen macht den Kampf spannender | Die Zahl stimmt nicht; das Zählen nervt nur |
| 337.6 | Kampf | K1-013 | Handy | „Lage herstellen“ (Tiefwaldspinne, du bist Zauberer auf Stufe 5 mit einem Wachsoldaten). Zu Ende kämpfen, dabei zaubern | Beim ersten Netz und beim ersten Zauber stockt nichts. Mit der zweiten Spinne ist es ein harter Kampf | Das Bild bleibt beim ersten Netz oder Zauber stehen; der Kampf ist zu leicht oder nicht zu schaffen |
| 337.7 | Spiel | K1-003 | Handy | Wenn du Zeit hast: „Neues Spiel“ und Kapitel 1 ganz durchspielen, ohne den Reiter „Test“ | Du kommst ohne Hilfe bis zum Ende | Du hängst fest, langweilst dich oder etwas passt nicht zur Geschichte. Bitte die Stelle nennen |

## Lagen

- 337.1: ort=shop:4:4:UP uhr=12:00
- 337.2: ort=village:32:15:UP uhr=12:00 zustand=30
- 337.3: ort=forest:15:4:RIGHT uhr=12:00 vorraete ruhig
- 337.4: ort=cave:18:9:UP vorraete ruhig
- 337.5: probe=GOBLINS kampfort=lichtung herkunft=Jägerkind
- 337.6: probe=SPINNE2 kampfort=lichtung herkunft=Zauberlehrling pstufe=5 soeldner=Wachsoldat

## Ergebnis

- **337.1** (Chef 01.01. im Chat): Streitkolben gekauft und angelegt, im Ausrüstungsbildschirm am Helden zu sehen. In Thessas Laden und im Wirtshaus nicht in der Hand, draußen schon. Kein Fehler: In Innenräumen trägt der Held keine Waffe (Vorgang 1168, Chef 31.10. „innen ausgeblendet“, Build 285 bestanden; `spiel.gd` `figur_wahl`). Das Gold reichte nicht für den Streitkolben (über 20 Gold; Chef: „wurscht“), er hat es im Testmenü ergänzt.
- **337.2** (Chef 01.01. im Chat): „Keine Aktionstaste zum Schmieden / Flicken“; Antippen des Ambosses öffnet die Liste. Behoben auf Zweig `claude/bello-amboss-knopf` (K1-133): Aktionsknopf mit Amboss und Hammer. Ring, Schlag und Klang: Urteil offen.
- **Nebenbei** (Chef 01.01. im Chat): Dachbalken an Borins Schmiede schwebt. Behoben auf demselben Zweig (K1-134), Bild liegt beim Chef.
- **337.5** (Chef 01.01. im Chat): am Schuss keine Zahl, Pfeilart nirgends zu sehen, kein Wechsel der Art. Mit „Lage herstellen“ nicht prüfbar: der Probekampf zählt keine Pfeile. Neuer Punkt K1-135.
- **Nebenbei** (Chef 01.01. im Chat): der Gang in der Höhle ist am Handy sehr hell, kaum dunkle Stellen. Ursache offen, Vergleichsbild folgt (K1-132).
- **337.6** (Chef 01.01. im Chat): greift der Gefährte an, steht während der Ausführung in allen Kerbenfeldern „frei“ (K1-136). Idee, nicht beauftragt: Gegner antippen und dort wählen, womit man angreift, beim Zauberer die Zauber. Stocken und Schwierigkeit: Urteil offen.
- **337.6** Nachtrag (Chef 01.01. im Chat): kein Stocken, aber der Funkenpfeil ist nicht zu sehen. Nachgestellt: auf Grafikstufe Niedrig fehlt er, auf Hoch fliegt er (K1-137). Arkanpfeil ist sichtbar, das Lila soll zur Signatur passen (K1-139). Gegner antippen soll zeigen, was Held oder Gefährte tun kann: erst Entwurf (K1-138).
- **Gesamt** (Chef 01.01. im Chat): 337.1 ✓, 337.2 ✓, 337.3 ✓ „deutlich besser“, bei niedriger Fertigkeit darf der Ring noch schneller laufen, 337.4 ✓ „deutlich besser“, bei niedrigerer Fertigkeit darf es schwerer sein, 337.5 ✗ (K1-135), 337.6 ✓; 337.7 offen, macht er später.

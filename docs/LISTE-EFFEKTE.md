# Effekte im Spiel (Zuordnungsseite)

Vorgang 623, Sokrates, angelegt 07.11. (Chef 07.11., 17:2x). Hier steht **je Anlass**, welcher Effekt ihn zeigt und woher er kommt, damit niemand selbst baut, was wir haben, und jeder Held, jedes Monster, jeder Ort jedes Mal gleich aussieht. Paketnummern R1–R11: `LISTE-QUELLEN.md`. **Gekauft (09.11.):** R1–R4, R7–R11 und Status Effects; Namen der Effekte unten gegen die Pakete geprüft (21:08); R5, R6 zurückgestellt, Ersatz eingetragen. **Stand je Zeile: Vorschlag**, bis die Probe am Handy bestanden ist; dann trägt der Einbauende die Datei des Effekts ein und setzt „gilt“. **Inventur 15.11. (Sokrates, `claude/build-289`):** im Spiel sind Dorf (814: chimney_smoke, torch_flame, dust_motes, footstep_dust, feather_burst, R11 cloth_flag), Kampfort (806: R8 mist, R7 dust_motes), Zustände (1036), Pfeilspur (R3 arrow_streak), Arkanpfeil (993, R2 arcane), Rauchbündel (1222, R7 smoke_poof); die Zeilen unten tragen es.

**Regel (Vorschlag 623):** Vor jedem Eigenbau eines Effekts, Shaders oder Teilchens hier und in `LISTE-BESTAND.md` nachsehen. Was hier steht, steht auch in den Daten (Feld `fx` je Waffe, Zauber, Zustand, Monster), nicht verstreut im Code. Ein neuer Effekt bekommt zuerst eine Zeile hier; die Commit-Prüfung warnt bei neuem Shader oder Teilchenknoten ohne Zeile (623.3). **Stand 15.11.:** `tabellen.json` gibt es seit 870.6 nicht mehr, ein Feld `fx` in `werte.json` ist nicht gebaut; die Pfade stehen als Tabellen im Code (`kampf_ui.gd` `ZUSTAND_PAKET`, `ARKAN_R2`, `SPUR_R3`, `RAUCH_R7`; `kampf_effekte.gd`; `dorfeffekte.gd`). Feld `fx` kommt mit 623.2 (Jerry), wenn die Kampfeffekte Szene 2 eingebaut werden.

**Reihenfolge (623.8 A, Chef 09.11., 22:23):** Szene für Szene, je eine Testbitte; Farben gedämpft (kein Leuchtbunt, Gold nur wo Licht ist), Bilder/s vor und nach messen, nie schlechter als heute, jeder Effekt an der Grafikstufe (698).
1. **Dorf am Abend** (Tom, 816): Kaminrauch (R7 chimney_smoke), Fackeln an Schlagbaum und Schenke (R7 torch_flame; Kaminfeuer eigen), Staubflocken in Schenke und Laden (R7 dust_motes), Fußstaub (R7 footstep_dust), Fahne (R11), Wind für Gras und Bäume, Gras weicht aus (R9, mit 804), Federn beim Huhn (R4 feather_burst); dazu (Chef 22:26): Bach und Fluss (R10 river, gegen `wasser.gdshader` vergleichen), Wiese (R9), Wege und Felsen mit Oberfläche (R11 Surface, Stylized Rock; Felsen aus dem Nature MegaKit), Schmetterlinge über der Wiese (Janpec Schmetterling `fly_cycle`, nur bei Tag; abends Glühwürmchen 514; Lizenz wie Wolf, 780 offen).
2. **Wolfskampf** (Jerry, 623.2): R3 steel_slash, R4 blood_hit, R7 parry_block, R3 dash_wind, R7 critical_hit, R7 dust_impact.
3. **Wald und Höhle** (Tom Wald, Jerry Höhle 623.2): Nebel (R8), Laub (R7 falling_leaves), Geisterlichter an Morwens Hütte (R4 spirit_wisps), Teich (R10), Kristalle (R4 crystal_growth). Regen und Sturm: eigene Vorlage. Nicht in dieser Runde: R5, R6, Wetter, Zauber über Stufe 1.

## Kampf: Treffer, Waffen, Bewegung

| Anlass | Effekt (Vorschlag) | Quelle | Stand |
|---|---|---|---|
| Hieb mit Klinge (Schwert, Dolch, Axt) | Klingenspur + Hiebbogen | R3 Steel Slash, R1 Slashes | Vorschlag |
| Wucht (Keule, Morgenstern, Hammer) | Aufprall mit Staub | R1 Impacts | Vorschlag |
| Treffer am Körper | Blut-Treffer, Trefferblitz am Getroffenen | R4 blood_hit; Trefferblitz eigen (Material kurz aufhellen) | Vorschlag |
| Kritischer Treffer | großer Aufprall, kurzer Halt | R1, R7 critical_hit | Vorschlag |
| Parade, Block mit Schild | Funken am Schild | R7 parry_block, R1 | Vorschlag |
| Fehlschlag, Ausweichen | Luftzug | R3 Dash Wind | Vorschlag |
| Waffe episch und göttlich (1613, Chef 02.11.: Effekt statt Färbung) | Schein (Rand, Streifen vom Griff zur Spitze) und Glut (Funken steigen auf), Farbe der Seltenheit | Schein eigen (`shader/glanz.gdshader`); Funken R7 `vfx_add` in eigenen Teilchen (`staffel.gd` `glanz`) | Probe (Film 18.11.), Zweig `claude/spike-1613-glanz` |
| Pfeil (Späher, Garrick, Held mit Bogen) | Pfeilspur, auch beim Fehlschuss | R3 Arrow Streak | im Spiel (`kampf_ui.gd` `SPUR_R3`, Build 289); Einschlag 601.1 |
| Sterben | Todesstoß bei Untoten, Auflösen bei Geistern; Tiere ohne Effekt (Bewegung, 596) | R4 death_burst; Geister verwehen mit R4 spirit_wisps | Vorschlag |
| Ansage eines harten Schlags | Fläche am Boden | AoE Telegraphs (ungeprüft) oder R1 AoE | Frage |
| Herbeirufen (alle gerufenen Zweibeiner, keine Tiere) | Beschwörungskreis in warmem Glutstrahlen-Bernstein, ohne Zusatzlichter (2,0 s Kreis, Erscheinen im Effekt, bis 3,6 s Ausklingen) | R4 `pack3_effects/summon_circle.tscn` (gedämpft über `TrefferFx.daempfe`) | eingebaut (K1-149, Chef 02.01., 454514526; `werte.json` `fx.effekte.herbeirufen` / `fx.anlass.herbeirufen`, `kampfort.gd` `_herbeirufen_fx`, `treffer_fx.gd` `dauer_ms`) |

## Zauber (Liste 2.17) und Zustände

| Anlass | Effekt (Vorschlag) | Quelle | Stand |
|---|---|---|---|
| Funkenpfeil, Glutkugel, Flammenfächer, Glutstrahlen | Feuer: Wirken an der Stabspitze, Flug, Einschlag | R2 fire | Vorschlag (385.2) |
| Arkanpfeil | Arkan, ein Pfeil | R2 arcane | im Spiel (993, `kampf_ui.gd` `ARKAN_R2`) |
| Gleißstrahl, Untote vertreiben | Heilig, heiliger Strahl | R2 holy, R7 holy_light | Vorschlag |
| Wundsegen, Heiltrank | Heilband, Heilschein | R4 heal_beam, R7 heal | Vorschlag |
| Kältestrahl, Frost | Eis, Frostnova | R2 ice, R7 frost_nova | Vorschlag |
| Gift, Säure | Säure | R2 acid | Vorschlag |
| Vergiftet, Betäubt, Verlangsamt, Gestärkt | Zustand am Körper | Status Effects (415d.1) | im Spiel außer Gestärkt (1036, unten) |
| Im Schatten (Späher) | blass, Schatten | R7 shadow_burst beim Verschwinden, blass eigen (Material) | Vorschlag (566) |
| Gefroren, versteinert | Körper vereist oder grau | R7 ice_burst; versteinert eigen (Material grau) | Vorschlag |
| Wiederkehr im Tempel | Licht | R7 resurrect | Vorschlag |

## Monster von Kapitel 1

| Monster | Angriff | Besonderes | Quelle | Stand |
|---|---|---|---|---|
| Wolf, Jungwolf, Grimmzahn | Biss: Aufprall klein | Anspringen: Staub beim Aufprall | R1 | Vorschlag |
| Riesenratte, Riesenfledermaus | Biss klein | – | R1 | Vorschlag |
| Wildschwein | Hauer | Ansturm: Staubspur | R3 Dash Wind, R7 footstep_dust | Vorschlag |
| Blutflügler | Biss | **Blutsaugen**: Strahl zum Blutflügler | R4 Drain Beam | Vorschlag |
| Ockerschleim | Säure | Schleim am Boden | R2 acid, R11 Toxic Ooze | Vorschlag |
| Riesenspinne | Biss | Netzwurf: Flug, Einschlag | R2 nature | Vorschlag |
| Goblin-Späher | Pfeil | Schatten | R3 arrow_streak, R7 shadow_burst | Vorschlag |
| Goblin-Schamane | Zauber | Wirken | R2 void oder nature | Frage (Homer: Art seiner Magie) |
| Krogg | Morgenstern | schwerer erster Schlag: Bodenstoß; Rauchbündel (Morwen) | R1 AoE; Rauch R7 smoke_poof | Bodenstoß Vorschlag; Rauchbündel im Spiel (1222, `kampf_ui.gd` `RAUCH_R7`) |
| Grak | Axt | – | R3, R1 | Vorschlag |
| Skelett, Zombie, Ghul (506) | – | Todesstoß, Geisterlichter | R4 | Vorschlag |

## Orte und Welt

| Ort | Effekt (Vorschlag) | Quelle | Stand |
|---|---|---|---|
| Dorf | Kaminrauch, Fackeln, Fahne im Wind, Hühner flattern (591) | R7 chimney_smoke, torch_flame, R11 cloth_flag, R4 feather_burst | im Spiel (814, `skripte/dorfeffekte.gd`), dazu R7 footstep_dust auf Erdwegen |
| Schenke, Häuser innen | Kerzen (eigene Flamme bleibt); **kein Staub im Licht** | – | Staub in Innenräumen gestrichen (990, Chef 12.11., 08:34: „sieht eher aus wie ein Mückenschwarm … lassen wir echt komplett in Innenräumen raus“) |
| draußen: dunkler Wald, Teich, Kampfort | Licht schimmert durch, Teilchen wie Staub oder Mückenschwarm | R7 dust_motes, R8 mist | Kampfort im Spiel (806, `kampf/kampf_effekte.gd`); Wald und Teich: Idee des Chefs (12.11., 08:34): „vielleicht … draußen in Kampfszenen oder … in der Nähe eines Teichs oder … im dunklen Wald, dass da Licht durchschimmert“, mit 1155 |
| Tempel | Glühende Runen, Licht der Wiederkehr | R11 Glowing Runes, R7 | Vorschlag |
| Flüsterwald | Blätter im Wind, Gras weicht aus, Glühwürmchen (eigen, 514) | R8, R9 | Vorschlag |
| Tiefer Wald, Morwens Hütte | Nebel, Geisterlichter, Rauch der Hütte | R8 fog, R4 Spirit Wisps, R7 | gebaut, abgenommen: Nachtnebel Chef 👍 10.12., 06:02; main Chef 10.12., 06:05 „1 ja“; auf main cb344353a7 (4.3 Nachtstücke): Nachtnebel R8 `mist` mit Ortsmaske in Flüsterwald und Tiefem Flüsterwald; Irrlichter R4 `spirit_wisps` am Moor und am Steinkreis (`dorfeffekte.gd`, `daten/nachtstuecke.json`) |
| Steinkreis (Jorins Auftrag) | Runen glimmen; Idee des Chefs (13.11., 20:28): auf der Gebietskarte zwischen den Steinen „VFX2-Effekt Snow-Aura … das weiß ja keiner, aber das würde dann vielleicht so einen schönen Effekt geben“, 20:29: „könnte vielleicht etwas mystisch wirken … Oder auch da die Fireflies vielleicht reinpacken … dass es halt … dieses Steinkreis-Flair ein bisschen mehr zur Geltung kommt“ | R11 Glowing Runes; Snow Aura vermutlich R7 (Pack 2, Name im Kaufbestand nicht geprüft); Fireflies aus einem Kaufpaket, nicht die eigenen (Chef 20:31: „nicht die selbstgemachten Glühwürmchen, sondern die gekauften … weil die ein bisschen anders aussehen“; Paket in `LISTE-BESTAND.md` nicht verzeichnet, das Team sucht es im Kaufbestand) | Vorschlag; Probe als kurzer Film mit den dreien je allein, gedämpft, keine Flocken, die nach Winter aussehen |
| Blutzahnhöhle | Teich, Tropfen, Kristalle, Fels | R10 pond, R4 Crystal Growth, R11 Stylized Rock | Vorschlag (507, 492) |
| Wetter je Ort | Regen, Sturm mit Blitz, Nebel; ein Wind für Gras, Bäume, Klang | R8, R9; Klang 598 | Frage (neues Spielgefühl) |
| Bach, Fluss | Fluss des Kits statt `wasser.gdshader`, wenn die Probe am Dorfbach besser ist (Chef 07.11.: „ernsthaft etwas besser“) | R10 river | Vorschlag (Probe) |
| Gras, Blumen | Gräser, Blumen, Windrichtungen, Ausweichen des Kits statt `halm.gdshader`, wenn die Probe im Flüsterwald besser ist (Chef 07.11.: „sah schon wirklich sehr gut aus“) | R9 | Vorschlag (Probe) |
| Lagerfeuer (Garrick), Kamin | eigene Flamme bleibt (Signatur), Funken und Rauch dazu | eigen + R7 campfire | Garrick und Morwen gebaut, abgenommen: Nachtnebel Chef 👍 10.12., 06:02; main Chef 10.12., 06:05 „1 ja“; auf main cb344353a7 (4.3 Nachtstücke): R7 campfire nur Embers, dazu Dreibein mit Kessel (Props [Source]) |
| Leuchtfunke über dem Kopf (84.5, 677) | kühl weißer Kern mit Hof, treibt und wippt, Licht nur im Dunkeln, im Raum auf Schulterhöhe (wie alt `WorldScreen.kt` 1443) | eigen (`held.gd` baue_funke) | gebaut, Zweig `claude/tom-677-funke` |

## Zustände im Kampf gegen Status Effects (623.5, Jerry 08.11.)

Zustände des Spiels aus `godot/regeln/mars.gd` STATUS; volles Paket Status Effects (23 Effekte, Liste von der Händlerseite 08.11.), Gratisprobe nur Armor Up, Poisoned, Buff Gain. Bluten (Chef 13:09 „Visualisieren wir … Bluten?“): im vollen Paket als „Bleeding“; in der Probe 623.5 zeigt der kritische Treffer das Element Blut aus Combat VFX Mega (R1).

| Zustand im Spiel | Effekt im vollen Paket | in der Gratisprobe |
|---|---|---|
| Vergiftet (POISON) | Poisoned | ja |
| Blutend (BLEED) | Bleeding | nein (Treffer mit Element Blut, R1) |
| Brennend (BURN) | keiner; Feuer aus R1/R2 am Körper | nein |
| Betäubt (STUN) | Shocked oder Confused; R7 stun_stars | nein |
| Verlangsamt (SLOW) | Chilled | nein |
| Geschwächt (WEAK) | Weakened | nein |
| Geblendet (BLIND) | keiner (Cursed am nächsten) | nein |
| Betrunken (DRUNK) | keiner (Confused am nächsten) | nein |
| Gestärkt, Segen, Rüstung (Zauber) | Blessed, Armor Up, Buff Gain | Armor Up, Buff Gain |
| Im Schatten (566) | keiner; R7 shadow_burst beim Verschwinden, blass eigen (Material) | nein |

**Gebaut bis zur Probe des Pakets (1036, Tuffy 12.11.; Chef 14:48 „Das hatten wir alles schon unter Kotlin“):** alle acht Zustände eigen wie alt (`BattleFx.kt` drawStatus, Blutlache, Aufflackern je Runde; Betäubte schwanken), `godot/kampf/zustandsbild.gd`, Zweig `claude/jerry-1036-zustaende`, Stand Vorschlag. Status Effects aus dem Paket: wartet auf Kaufrepo (391).

**Im Spiel (1036, Chef 12.11., 20:52 zum Film 18:22; Tuffy, `d55fba1e1`, Build 281):** Brennend `reeboo_vfx/effects/burning`, Vergiftet `status_effects/poisoned`, Blutend `status_effects/bleeding` (Lache im Effekt), Betäubt `status_effects/shocked` (nicht `stun_stars`), Verlangsamt `status_effects/chilled`; Tabelle `ZUSTAND_PAKET` in `godot/kampf/kampf_ui.gd`, hängt an der Figur, solange der Zustand hält (Tiere nach Körpergröße 0,7–2), ohne Paket eigen (`zustandsbild.gd`). Geschwächt, Geblendet, Betrunken bleiben eigen bis zur neuen Vorlage (alle Zustände, alle passenden Effekte, Brennen in zwei, drei Größen).

## Vorauswahl Waffenspuren und Treffereffekte (Ignaz, Chef 15.12., 14:01–14:10)
Gesichtet an den vollen Paketen aus dem Kaufrepo-Release `stufe1` (Filme 15.12. auf Telegram; Nummern wie dort). Chef 14:10: alle drei Vorauswahlfilme abgenommen, ohne den Kreuzschnitt 27 (wir spielen nicht mit zwei Waffen). Chef 14:01: Zauber haben immer einen Effekt, bei den übrigen Anlässen darf variiert werden, auch ohne Effekt. Nicht kitschig, ernst, erwachsen. Bau noch nicht beauftragt (Sokrates 14:10).

| Einsatz | Gewählt (Paket) | Stand |
|---|---|---|
| Spur der Waffe | 1 Stahlspur (Weapon Trails steel_slash); 7 Goldklinge (holy_edge) nur für besondere Waffen | 1 im Spiel |
| Kritischer Treffer | 31 Funkenfächer (Combat Mega hit_critical) und/oder 32 heutiger Goldstern (Stylized VFX critical_hit) | 32 im Spiel |
| Metall auf Metall, Parade | 21 Rüstung klirrt (hit_armor_clang), 22 Funkenschauer (hit_parry_sparks) | neu |
| Zauberer | 45 Feuertreffer (hit_fire_heavy), 47 Donnerschlag (hit_lightning_heavy); Magier fliegend: 51 Feuerball (projectile_fireball), 41 Feuerbolzen, 42 Arkangeschoss | 42 als Arkan im Spiel |
| Schleicher ohne Magie | 25 Stich in den Rücken (hit_stab); 27 Kreuzschnitt **gestrichen** (zwei Waffen) | neu |
| Wuchtangriff | 26 Keule/Hammer (hit_heavy_smash), 16 Halbmond für Axt (slash_heavy_crescent, orange, für Axt auf Stahl umfärben) | neu |

Abgelehnt (bunt, kitschig oder zwei Waffen): Anime-Hieb, Regenbogenband, Frost-/Gift-/Heilig-Säulen, Wirbelhieb, Doppelhieb, Kreuzhieb. Im Film Paketgröße und Farbe, im Spiel gedämpft (werte.json fx). Gesamtliste: `/mnt/project-files/ignaz/effektliste.md`.

**Stand Einbau (Ignaz 15.12., Zweig claude/project-thread-pjoas6, nicht auf main, kein Build):** `werte.json` fx.effekte parade_funken (22), klirren (21), krit_funken (31), wuchtschlag (26) aus Combat Mega, gedämpft über „kampf“ (Farben, Stärke); fx.alternativen lässt sie mit 50 % statt Parade, Streifer-Funken, Krit-Goldstern und Staubschlag der stumpfen Waffen laufen (Chef 14:01 „variieren oder ohne“). `treffer_fx.gd` `_wahl`, `_daempfe`; godot.yml lädt Combat Mega jetzt immer. Zauber (Ignaz 15.12., Abend): Glutkugel (FIREBALL) fliegt als Feuerball (51), Funkenpfeil (FIRE_BOLT) als Feuerbolzen (41), Arkanpfeil (MISSILES) bleibt R2; kampf_ui.gd _geschoss_flug, treffer_fx.gd projektil, werte.json fx.zauber. Eingebaut 16.12. (Chef 06:44 folgt dem Rat): Goldspur 7 nur für epische und göttliche Waffen (fx.spur_selten, Seltenheit der Waffe über brs_held.getragen und brs_kampf.aus_blatt), Stich 25 nur beim Stich aus dem Hinterhalt (mars.gd hinterhalt_jetzt, Meldung e.hinterhalt, fx.anlass hinterhalt). Noch nicht eingebaut: Axt 16 (Stahlgrau, Aussehen Sokrates), 45 Feuertreffer (steckt im Feuerball), 47 Donnerschlag (kein Donnerzauber vorhanden), Glutstrahlen und Flammenfächer (RAYS, BURNING_HANDS) bleiben gemalt. fx_623 Datenteil am Rechner grün (21 Effekte, 0 Fehler); Sichtprobe über TrefferFx.zeige am Rechner (Film spiel-probe-r1.mp4).

**Entscheide (Sokrates 15.12., 22:30):** Axt 16 darf auf Stahlgrau umgefärbt werden (Aussehen entscheidet Sokrates); 47 Donnerschlag und 45 Feuertreffer für spätere Zauber vormerken, nicht streichen. Offen für den Chef: Spur Gold 7 (ab welcher Seltenheit) und Stich 25 (Auslöser Hinterhalt oder jeder Dolchtreffer von hinten).

**Herbeirufen (K1-149, Chef 02.01., 👍 454514526 zur Tafel Runde 2):** `tools/sim444/werte.json` `fx.effekte.herbeirufen` (`fx.anlass.herbeirufen = "herbeirufen"`) nutzt `res://addons/reeboo_vfx/pack3_effects/summon_circle.tscn` mit `lichter: false` (0 zusätzliche Lichter, Höhle bleibt dunkel), `weg: ["Flash", "Shock", "Pillar"]`, `grau: 1.0`, `ton: [1.0, 0.88, 0.62]`, `hell: 0.85`, `glanz: 0.38`, `groesse: 0.68`, `Smoke` (`anzahl: 20`, `groesse: [0.9, 1.4]`), `zeige_ms: 2000`, `dauer_ms: 3600`. `godot/kampf/treffer_fx.gd` liest in `zeige()` optional `dauer_ms` für den Freigabe-Timer (Standard weiter `3000`). `godot/kampf/kampfort.gd` `_herbeirufen_fx()` gilt einheitlich für alle gerufenen Zweibeiner (`f.called_in` und `Mars.koerper_of(f.monster) in Figur.ZWEI`, keine Tiere, keine nicht gerufenen Figuren); solange der Kreis läuft, rahmt ihn die Kamera samt Kreisradius mit (`_herbeirufen_aktiv`, `_kamera_zaehlt`, `_herbeirufen_punkte`). `godot/kampf/vorbereiten.gd` lädt und wärmt `summon_circle.tscn` unter der Kampfblende vor, wenn ein Gegner `"call"` in `absichten` hat (z. B. Grak); fehlt das Paket oder sind Effekte aus, bleibt der Gerufene sofort sichtbar. Test: `godot/tests/herbeirufen_k1_149.gd`.

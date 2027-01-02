# Quellen der Klänge (Thema 18)

Alle Aufnahmen stehen unter **CC0 1.0** (gemeinfrei, kommerzielle Nutzung erlaubt, keine Namensnennung nötig; Regel in `CLAUDE.md`). Lizenz auf der Quellseite geprüft am 11.10.2026; bei Bearbeitungen auch das Original. Die Klänge in `godot/daten/klang/sfx` (bis 870.9 `app/src/main/assets/sfx`) entstehen mit `tools/klang/rezepte.py` daraus (geschnitten, teils tiefer gestimmt, gefiltert, mit Raumhall).

| Klang im Spiel | Aufnahme(n) | Urheber, Paket | Quelle |
|---|---|---|---|
| `click_1` | bookPlace1 | Kenney, RPG Audio | https://kenney.nl/assets/rpg-audio |
| `loot_1–3` | handleSmallLeather, dropLeather, cloth1 + metalClick | Kenney, RPG Audio | https://kenney.nl/assets/rpg-audio |
| `loot_epic_1` | impactBell_heavy_000 + dropLeather | Kenney, Impact Sounds / RPG Audio | https://kenney.nl/assets/impact-sounds |
| `coins_1–2` | handleCoins, handleCoins2 | Kenney, RPG Audio | https://kenney.nl/assets/rpg-audio |
| `coins_3` | coin_drop | vinrax, Coin Drop | https://opengameart.org/content/coin-drop |
| `chest_1` | metalLatch + creak1 | Kenney, RPG Audio | https://kenney.nl/assets/rpg-audio |
| `chest_2` | wooded_box_open | rubberduck, 100 CC0 SFX | https://opengameart.org/content/100-cc0-sfx |
| `chest_3` | keyhole-lockbox-unlock-01 + wood_squeak_01 | vehicle, Fantasy Accessory SFX Library; rubberduck, 100 CC0 metal and wood SFX | https://opengameart.org/content/fantasy-accessory-sfx-library , https://opengameart.org/content/100-cc0-metal-and-wood-sfx |
| `krach_1` (K1-159, Truhe aufbrechen, −18,8 LUFS; Chef 👍 454514528) | metal_slam_01 + crack07 + metal_spring_02 | rubberduck, 100 CC0 metal and wood SFX und 75 CC0 breaking, falling, hit sfx; Independent.nu (via qubodup), 35 wooden cracks/hits/destructions | https://opengameart.org/content/100-cc0-metal-and-wood-sfx , https://opengameart.org/content/75-cc0-breaking-falling-hit-sfx , https://opengameart.org/content/35-wooden-crackshitsdestructions |
| `krach_2` (−19,0 LUFS) | lock_open_01 + crack09 + wood_breaking_01 + bfh1_metal_hit_02 | wie `krach_1` | wie `krach_1` |
| `krach_3` (−18,9 LUFS; alle drei: Lizenz geprüft 02.01.2027, nur geschnitten und gemischt; `raum/cave` mit der Rechnung aus `raum.py`, verschlossene Truhen stehen nur im Freien und in der Höhle) | crack10 + wood_slam_04 + crack08 + bfh1_breaking_01 + metal_falling_02 | wie `krach_1` | wie `krach_1` |
| `door_1, door_3` | qubodup-DoorOpen03, -07 | qubodup, Door Open, Door Close Set | https://opengameart.org/content/door-open-door-close-set |
| `door_2` | doorOpen_1 | Kenney, RPG Audio | https://kenney.nl/assets/rpg-audio |
| `chains_1–3` (1144, `tools/klang/ketten.py`, nach `godot/daten/klang/sfx`; Lizenz geprüft 13.11.2026) | chain_01, chain_02, chain_03 | rubberduck, 80 CC0 RPG SFX | https://opengameart.org/content/80-cc0-rpg-sfx |
| `kerbe_1–3`, `kerbe_tief_1–3`, `kerbe_antwort_1–3`, `kerbe_verstreichen_1–3`, `kerbe_gold_1`, `haltung_klinge_1–3`, `haltung_sehne_1–3`, `haltung_schild_1–3`, `ring_daneben_1–3` (1266, `tools/klang/kerben.py`, nach `godot/daten/klang/sfx`; Lizenz geprüft 15.11.2026: CC0 1.0) | tools_07, _08, _12, wood_hit_01, _03–_09, wood_misc_05, _08, wood_squeak_01, _02, wood_close_01, _02, wood_hammer_02; blade_01–03, item_wood_01–03, wood_01, _04, _05; bell_02, wooden_01 | rubberduck, 100 CC0 metal and wood SFX; 80 CC0 RPG SFX; 100 CC0 SFX | https://opengameart.org/content/100-cc0-metal-and-wood-sfx , https://opengameart.org/content/80-cc0-rpg-sfx , https://opengameart.org/content/100-cc0-sfx |
| `knock_1–3` (215.1, `tools/klang/klopfen.py`; Lizenz geprüft 20.10.2026) | impactWood_light_000, _001, _003, impactWood_medium_000–_004 | Kenney, Impact Sounds | https://kenney.nl/assets/impact-sounds |
| `brand_1` (292.1, Klanglogo Probe 5, `tools/klang/klanglogo4.py` a5, −19,4 LUFS; Lizenz geprüft 22.10.2026: CC0 1.0) | Strings/Harp KSHarp_C5_mf, _G5_mf, _D6_mf (umgestimmt), Percussion/Glock glock_medium_G4 | Sam Gossner, VS Chamber Orchestra 2 Community Edition | https://github.com/sgossner/VSCO-2-CE |
| `arrow_1–3` (Schuss des Bogens; Chef 11.12.2026, 06:41 👍 auf Telegram, Nachricht 5619; Lizenz geprüft 11.12.2026: CC0 1.0; Vorschau 394/394178_7280678, Stille vorn weg, 2 und 3 um 6 % tiefer und 5 % höher gestimmt; Raumfassungen mit `tools/klang/raum.py arrow_`) | Longbow Release 1 | saturdaysoundguy, Freesound 394178 | https://freesound.org/people/saturdaysoundguy/sounds/394178/ |
| `level_up_1` | gong_01 | rubberduck, 100 CC0 SFX | https://opengameart.org/content/100-cc0-sfx |
| `enemy_down_1–3` | wet_towel_on_floor-01, -05, -07 + chain_01, dropLeather, bfh1_wood_falling_02 | qubodup, 12 wet towel … floor sounds; rubberduck, 80 CC0 RPG SFX / 75 CC0 breaking, falling, hit sfx; Kenney | https://opengameart.org/content/12-wet-towel-hittingfallingpunching-floor-sounds , https://opengameart.org/content/80-cc0-rpg-sfx , https://opengameart.org/content/75-cc0-breaking-falling-hit-sfx |
| `wolf_angriff_1–2`, `wolf_tod_2` | dog-snarl, dog-growl, dog-grumble | qubodup, Dog Snarl Grunt Grumble | https://opengameart.org/content/dog-snarl-grunt-grumble |
| `wolf_angriff_3` | dog-growl | bonebrah, Dog Growl | https://opengameart.org/content/dog-growl |
| `wolf_schmerz_1–2`, `wolf_tod_1, wolf_tod_3` | Sad Dog (+ breath) | pauliuw, Dog sounds; rubberduck, 80 CC0 creature SFX | https://opengameart.org/content/dog-sounds , https://opengameart.org/content/80-cc0-creature-sfx |
| `wolf_schmerz_3` | dog-frieda-grunt-96khz-01 | qubodup, Dog Grunt | https://opengameart.org/content/dog-grunt |
| `goblin_*` (außer unten) | goblin-1, -3, -8, -9, -10, -12, -15 | artisticdude, Goblins Sound Pack | https://opengameart.org/content/goblins-sound-pack |
| `goblin_angriff_2`, `goblin_tod_2` | zombieYell1, zombieDeath1 | arcadeparty, Zombie / Skeleton / Monster Voice Effects | https://opengameart.org/content/zombie-skeleton-monster-voice-effects |
| `skeleton_*` | bones rattle 0–9 (abgeleitet von freesound 249319 „blukotek“, ebenfalls CC0) + wood_hit, wood_cracking, wood_falling (rubberduck), breath (rubberduck), bfh1_wood_falling (rubberduck), wet_towel (qubodup) | congusbongus, Bones rattle; rubberduck | https://opengameart.org/content/bones-rattle |

## Runde 2 (Hörproben, noch nicht im Spiel)

Alle CC0 1.0, Lizenz auf der Quellseite geprüft am 11.10.2026. Freesound-Aufnahmen werden als Vorschau (128 kbit/s) geladen; die Lizenz gilt für die Aufnahme.

| Klang | Aufnahme(n) | Urheber, Paket | Quelle |
|---|---|---|---|
| `encounter`, `alert`, `ambush`, `hero_down`, `holy`, `buff` (Teile), `throw`, `potion` (Teile) | drawKnife, impactMetal/Wood/Bell/Punch/Glass, footstep_grass, cloth, chain, gong, bell, stones, wood_cracking/breaking, creature_roar, humanDeath, wet_towel, bfh1_*, glass, splash | Kenney (RPG Audio, Impact Sounds); rubberduck (100 CC0 SFX, 100 CC0 metal and wood, 80 CC0 RPG SFX, 80 CC0 creature SFX, 75 CC0 breaking/falling); arcadeparty; qubodup | wie oben |
| `fire` | spell_fire_02, _05 (rubberduck, 80 CC0 RPG SFX); flame_0 | themightyglider, Catching fire | https://opengameart.org/content/catching-fire |
| `fire` | LEGIT_FIR_Fire_Staff 1 | legit-audio, Fire Staff Sound Effects | https://opengameart.org/content/fire-staff-sound-effects |
| `magic`, `buff`, `holy` | magical_1–7 | jaggedstone, Magic Spell SFX | https://opengameart.org/content/magic-spell-sfx |
| `magic` | fout-02 | qubodup, 3 dark magic spells | https://opengameart.org/content/3-dark-magic-spells |
| `magic` | qubodup-PowerDrain | qubodup, Energy Drain | https://opengameart.org/content/energy-drain |
| `holy`, `buff` | ethereal_chant Subclip 01, 05, 08 | owlishmedia, Creepy incoherent chanting | https://opengameart.org/content/creepy-incoherent-chanting |
| `heal` | healing | haeldb, Spell sounds (CC0 oder OGA-BY, hier CC0) | https://opengameart.org/content/spell-sounds |
| `poison`, `potion`, `throw` | burble, bubble, slime, spit, loop_bubbles, loop_water, splash | rubberduck, 80 CC0 creature SFX / 40 CC0 water, splash, slime SFX | https://opengameart.org/content/40-cc0-water-splash-slime-sfx |
| `potion` | vial-glass-round-uncork, bottle-clay-uncork, bottle-glass-uncork, vial-glass-small-drop | vehicle, Fantasy Accessory SFX Library | https://opengameart.org/content/fantasy-accessory-sfx-library |
| `bird` | Forest Birds 1, 4, 6 | pauliuw, Forest Bird Sounds | https://opengameart.org/content/forest-bird-sounds |
| `cricket` | Crickets At Night – Raw sound (522299) | Defelozedd94, Freesound | https://freesound.org/people/Defelozedd94/sounds/522299/ |
| `cricket` | cricketsounds090613 | syncopika, Cricket sounds | https://opengameart.org/content/cricket-sounds |
| `owl` | Owl Hoot (465697) | Breviceps, Freesound | https://freesound.org/people/Breviceps/sounds/465697/ |
| `owl` | owl_hooting (558396, 558398) | Gerent, Freesound | https://freesound.org/people/Gerent/sounds/558396/ , https://freesound.org/people/Gerent/sounds/558398/ |
| `drip` | atmosbasement | qubodup, Dripping water loop | https://opengameart.org/content/dripping-water-loop |
| `drip` | Water drops with reverb (696438) | Patrick_Corra, Freesound | https://freesound.org/people/Patrick_Corra/sounds/696438/ |
| `drip` | Water Drop 01, 02 (348022, 349873) | LilMati, Freesound | https://freesound.org/people/LilMati/sounds/348022/ , https://freesound.org/people/LilMati/sounds/349873/ |
| `crackle` (Schleife 1, 18k) | Fire Crackling 01 (181563) | kingsrow, Freesound | https://freesound.org/people/kingsrow/sounds/181563/ |
| `crackle` (Schleifen 2, 3, 18k) | fire-crackling (370938) | jmehlferber, Freesound | https://freesound.org/people/jmehlferber/sounds/370938/ |


## Runde 3: Ortsklang (24.8, 24.8.4)

Alle CC0 1.0, Lizenz auf der Quellseite geprüft am 11.10.2026 (BigSoundBank: „Free and Royalty Free“ auf jeder Seite, Lizenz CC0). Laden mit `holen.sh`, schneiden mit `orte.py`.

| Klang | Aufnahme(n) | Urheber, Paket | Quelle |
|---|---|---|---|
| `wind`, `hall` | wind background noise 2 | bashar3a, Mild wind background noise | https://opengameart.org/content/mild-wind-background-noise |
| `irrlicht_unheimlich_1`, `irrlicht_kalt_1` (4.3 Irrlichter, `tools/klang/irrlichter.py` Fassungen a und c; Chef 10.12., 10:48 „1, ja“: A und C im Wechsel, B fällt weg; Lizenz geprüft 10.12.2026: CC0 1.0) | ethereal_chant Subclip 03, 11, fout-01; wind background noise 2, qubodup-PowerDrain, magical_6 | owlishmedia, Creepy incoherent chanting; qubodup, 3 dark magic spells; bashar3a, Mild wind background noise; qubodup, Energy Drain; jaggedstone, Magic Spell SFX | https://opengameart.org/content/creepy-incoherent-chanting , https://opengameart.org/content/3-dark-magic-spells , https://opengameart.org/content/mild-wind-background-noise , https://opengameart.org/content/energy-drain , https://opengameart.org/content/magic-spell-sfx |
| `wind`, `hall` | park_ambience_wind (`wind_3` über 1,8 kHz gedämpft: Vogelrufe des Parks weg, 517) | thimras, Park ambiences | https://opengameart.org/content/park-ambiences |
| `creak` | creak1, creak3 | Kenney, RPG Audio | https://kenney.nl/assets/rpg-audio |
| `creak` | tree_creak | antumdeluge, Tree creaking | https://opengameart.org/content/tree-creaking |
| `heartbeat` | heartbeat_slow_0, heartbeat_fast_reverb | bart, Heartbeat sounds | https://opengameart.org/content/heartbeat-sounds |
| `heartbeat` | heartbeat | qubodup, Heartbeat single sound | https://opengameart.org/content/heartbeat-single-sound |
| `cup` | Cup on a table (0627), Glass placed on table (1204), 3 glasses on table (1205) | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/cup-on-a-table-s0627.html , https://bigsoundbank.com/glass-placed-on-table-s1204.html , https://bigsoundbank.com/3-glasses-on-table-s1205.html |
| `pour` | Serving wine (1721), Cold water in mug (1156), Beer service (1933) | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/serving-wine-1-s1721.html , https://bigsoundbank.com/cold-water-in-mug-s1156.html , https://bigsoundbank.com/beer-service-2-s1933.html |
| `wipe` | Cleaning glass (0689), Synthetic coat rubbed (1104) | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/cleaning-glass-s0689.html , https://bigsoundbank.com/synthetic-coat-rubbed-s1104.html |
| `chair` | Chair (0666), Squeaking parquet (3053), Floating floor squeaks (0518) | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/chair-s0666.html , https://bigsoundbank.com/squeaking-parquet-3-s3053.html , https://bigsoundbank.com/floating-floor-squeaks-s0518.html |
| `cough` | Man cough (0488, 2183), Cough average (0207) | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/man-cough-s0488.html , https://bigsoundbank.com/man-cough-5-s2183.html , https://bigsoundbank.com/cough-average-s0207.html |

## Runde 4: Waldweiher (27j, Hörproben, noch nicht im Spiel)

Alle CC0 1.0, Lizenz auf der Quellseite geprüft am 12.10.2026. Proben mit `tools/klang/teich.py`.

| Klang | Aufnahme | Urheber | Quelle |
|---|---|---|---|
| `frosch_1–3` (`frog_1–3`), `froschchor_2` | Frogs_Toad__River_Stream_Lake (710246) | Sahand.Zangeneh, Freesound | https://freesound.org/s/710246/ |
| `frosch_4` | croak_03 | EZduzziteh, Frog Croaks | https://opengameart.org/content/frog-croaks |
| `froschchor_1` (`frog_chorus_1`) | frogs_01.flac (426462) | musicbrain, Freesound | https://freesound.org/s/426462/ |
| `libelle_1–2` (`dragonfly_1–2`) | Creature, Insect - Dragonfly, Caught in Net (240549) | jaegrover, Freesound | https://freesound.org/s/240549/ |
| `libelle_3` | Insect wings (511326) | onehugeeye, Freesound | https://freesound.org/s/511326/ |

## Runde 5: Hühner im Dorf (83c, Hörproben, noch nicht im Spiel)

Alle BigSoundBank, Urheber Joseph Sardin, CC0 1.0 („CC0 (public domain): Free and royalty-free“, Quellseite geprüft 14.10.2026). Rezept `tools/klang/huehner.py`.

| Nr. | Titel | Verwendet für | Quelle |
|---|---|---|---|
| 1039 | Hens worried | Glucksen 1–2 (`hen_cluck_1–2`) | https://bigsoundbank.com/hens-worried-s1039.html |
| 0975 | Hen lays #1 | Glucksen 3 (`hen_cluck_3`) | https://bigsoundbank.com/hen-lays-1-s0975.html |
| 1040 | Hen scared | Gackern 1–3 (`hen_alarm_1–3`) | https://bigsoundbank.com/hen-scared-s1040.html |
| 0453 | Annoyed hen | Gackern 4 (`hen_alarm_4`) | https://bigsoundbank.com/annoyed-hen-s0453.html |
| 0840 | Flight of a pigeon | Flügelschlag 1 (`hen_flap_1`) | https://bigsoundbank.com/flight-of-a-pigeon-s0840.html |
| 2891, 2894 | Flight bird #1, #4 | Flügelschlag 2–3 (`hen_flap_2–3`) | https://bigsoundbank.com/flight-bird-1-s2891.html |
| 3202 | Schritte auf Erde (wie 74) | Scharren 1–3 | https://bigsoundbank.com |

## Musik (Thema 28, Auswahl des Nutzers 11.10.2026)

Alle CC0 1.0, Lizenz auf der Quellseite geprüft am 11.10.2026. Laden mit `tools/klang/musik_holen.sh`. Vorgabe in `docs/DESIGN-STIL.md` (orchestral, düster; Dorf mittelalterlich). Titel, Sieg und Kapitelende sind fest vergeben; alle übrigen Stücke darf die Sitzung frei den Lagen zuordnen (Nutzer 28f, 11.10.); die Lage unten ist der Vorschlag. Nicht genommen: Great Labyrinth, Menace, Epic Fight Theme (aussortiert 37, 12.10.), The Final Battle, Battle Theme (wolfgang), War Theme, Open Warfare, Prepare to Fight, Epic Combat, Medieval Battle (Hörproben 37, 12.10.; Battle Theme A von cynicmusic nur Reserve), Eerie Forest, Boss Battle #2 Symphonic Metal, The Bard's Tale, Opening Theme. Freesound: Vorschau (128 kbit/s), Lizenz gilt für die Aufnahme.

| Lage | Datei | Titel | Urheber | Quelle |
|---|---|---|---|---|
| titel | `titel_adventure_intro` | Adventure Intro Title [Cinematic, Epic] | nene | https://opengameart.org/content/adventure-intro-title-cinematic-epic |
| sieg | `sieg_heros_reprise` | Hero's Reprise | nene | https://opengameart.org/content/heros-reprise |
| ende | `ende_new_sunrise` | New Sunrise (V2) | nene | https://opengameart.org/content/new-sunrise |
| dorf | `dorf_minstrel_dance` | Medieval: Minstrel Dance | RandomMind | https://opengameart.org/content/medieval-minstrel-dance |
| dorf | `dorf_lament` | Fantasy: Lament for a Warrior's Soul | RandomMind | https://opengameart.org/content/fantasy-lament-for-a-warriors-soul |
| dorf | `dorf_small_fire` | A Small Fire Will Do (Calming Loop) | trex0n | https://opengameart.org/content/a-small-fire-will-do-calming-loop |
| wald | `wald_beautiful_forest` | Beautiful Forest [Orchestra] | nene | https://opengameart.org/content/beautiful-forest-orchestra |
| wald | `wald_dark_forest` | Dark Forest Theme | cynicmusic | https://opengameart.org/content/dark-forest-theme |
| wald | `wald_dark_woods` | Dark Woods Loop | beardalaxy | https://opengameart.org/content/dark-woods-loop |
| wald | `wald_adventurers_path` | Adventurer's Path | vitalezzz | https://opengameart.org/content/adventurers-path |
| wald | `wald_eternal_light` | Eternal Light (V2) | vitalezzz | https://opengameart.org/content/eternal-light |
| hoehle | `hoehle_mysterious` | Mysterious | nene | https://opengameart.org/content/mysterious |
| hoehle | `hoehle_night_of_the_streets` | Night of the Streets [Horror/Suspense] | nene | https://opengameart.org/content/night-of-the-streets-horrorsuspense |
| hoehle | `hoehle_mysterious_orchestral` | Mysterious Orchestral Theme | nihilocrat | https://opengameart.org/content/mysterious-orchestral-theme |
| hoehle | `hoehle_dark_theme` | Dark Theme | rhayn | https://opengameart.org/content/dark-theme-0 |
| hoehle | `hoehle_graveyard` | Kokopelli's Graveyard Theme | cleytonkauffman | https://opengameart.org/content/kokopellis-graveyard-theme |
| hoehle | `hoehle_dark_castle` | Dark Castle - Part I | umplix | https://opengameart.org/content/dark-castle-part-i |
| hoehle | `hoehle_arcanum` | Arcanum | vitalezzz | https://opengameart.org/content/arcanum |
| grund | `grund_dark_cavern` | Dark Cavern Ambient (2) | Paul Wortmann | https://opengameart.org/content/dark-cavern-ambient |
| grund | `grund_deep_humidity` | Deep Humidity | tinyworlds | https://opengameart.org/content/deep-humidity |
| grund | `grund_dungeon_ambience` | Dungeon Ambience | yd | https://opengameart.org/content/dungeon-ambience |
| grund | `grund_forgotten_tombs` | Forgoten tomb ambience | kindland | https://opengameart.org/content/forgoten-tomb-ambience |
| grund | `grund_loopable_dungeon` | Loopable Dungeon Ambience | jaggedstone | https://opengameart.org/content/loopable-dungeon-ambience |
| grund | `grund_eternal_sleep` | Eternal Sleep | Kaiser (the-oracle) | https://opengameart.org/content/eternal-sleep |
| grund | `grund_fs_38963` | archi_soundscape_cavern3 | ElanHickler | https://freesound.org/s/38963/ |
| grund | `grund_fs_460459` | Ambient Rumble | Fission9 | https://freesound.org/s/460459/ |
| grund | `grund_fs_516566` | Dark Dungeon Ambience | Kinoton | https://freesound.org/s/516566/ |
| grund | `grund_fs_530161` | Dungeon Air | Flamiffer | https://freesound.org/s/530161/ |
| kampf | `kampf_evil_approach` | Evil Approach | nene | https://opengameart.org/content/evil-approach |
| kampf | `kampf_determined_pursuit` | Determined Pursuit (epic orchestra loop) | emmama | https://opengameart.org/content/determined-pursuit-epic-orchestra-loop |
| kampf | `kampf_corrupted_minds` | Corrupted Minds | vitalezzz | https://opengameart.org/content/corrupted-minds |
| kampf | `kampf_eclipse_legion` | Eclipse Legion | vitalezzz | https://opengameart.org/content/eclipse-legion |
| kampf | `kampf_battlefield` | The Battlefield | umplix | https://opengameart.org/content/the-battlefield |
| kampf | `kampf_devils_dome` | The March of Devils Dome (ab 27 s, 37.1) | eldritch-grim | https://opengameart.org/content/the-march-of-devils-dome |
| boss | `boss_fall_of_nightmares` | Fall of Nightmares [Epic, Orchestral] | nene | https://opengameart.org/content/fall-of-nightmares-epic-orchestral |
| boss | `boss_fantasy_choir1` | Fantasy Choir 1 | cesisco | https://opengameart.org/content/fantasy-choir-3-orchestral-pieces |
| boss | `boss_fantasy_choir2` | Fantasy Choir 2 | cesisco | https://opengameart.org/content/fantasy-choir-3-orchestral-pieces |
| Rückkehr Amulett (37a, noch ungenutzt) | `boss_ancient_legend` | The Ancient Legend | vitalezzz | https://opengameart.org/content/the-ancient-legend |

### 4.6 Musik je Tageszeit (Chef 09.12., Auswahl aus Hörproben A–D)

Alle CC0 1.0, Lizenz auf der Quellseite geprüft am 09.12.2026 (Forest Whisper zusätzlich readme.txt im Paket, nicht genommen). Laden mit `tools/klang/musik_holen.sh`, bauen mit `musik_bauen.py`. Zuordnung je Tageszeit in `godot/daten/klang/musik_tageszeit.json`. Gehört, nicht genommen: Wooden Inn, Medieval Theme, Forest Exploration, Forest Whisper Theme, Lonely Night, Night Prowler.

| Lage | Name | Stück | Urheber | Quelle |
|---|---|---|---|---|
| dorf Tag (nur Marktzeit) | `dorf_market_day` | Medieval: Market Day | RandomMind | https://opengameart.org/content/medieval-market-day |
| dorf Tag | `dorf_harvest_season` | Medieval: Harvest Season | RandomMind | https://opengameart.org/content/medieval-harvest-season |
| dorf Tag | `dorf_rejoicing` | Medieval: Rejoicing | RandomMind | https://opengameart.org/content/medieval-rejoicing |
| dorf Tag | `dorf_kings_feast` | Medieval: King's Feast | RandomMind | https://opengameart.org/content/medieval-kings-feast |
| dorf Tag | `dorf_tavern` | Tavern | yd | https://opengameart.org/content/tavern-0 |
| dorf Nacht | `dorf_old_tower_inn` | Medieval: The Old Tower Inn | RandomMind | https://opengameart.org/content/medieval-the-old-tower-inn |
| dorf Nacht | `dorf_rising_moon` | Fantasy: Rising Moon | RandomMind | https://opengameart.org/content/fantasy-rising-moon |
| wald Tag | `wald_exploration` | Medieval: Exploration | RandomMind | https://opengameart.org/content/medieval-exploration |
| wald Tag | `wald_winged_forest` | The Winged Forest | tsorthan-grove | https://opengameart.org/content/the-winged-forest |
| wald Tag | `wald_shades_of_a_forest` | Shades of a Forest | tsorthan-grove | https://opengameart.org/content/shades-of-a-forest |
| wald Tag | `wald_forest_of_no_memory` | The Forest of No Memory | tsorthan-grove | https://opengameart.org/content/the-forest-of-no-memory |
| wald Tag | `wald_midnights_dream` | A Midnight's Dream | tsorthan-grove | https://opengameart.org/content/a-midnights-dream |
| wald Nacht | `wald_moonlit_lullaby` | Moonlit Lullaby for the Lost | tsorthan-grove | https://opengameart.org/content/moonlit-lullaby-for-the-lost |
| wald Nacht | `wald_iremos_forest` | Iremo's Forest Theme (Loop) | beardalaxy | https://opengameart.org/content/iremos-forest-theme-loop |
| hoehle | `hoehle_moongate` | Moongate | tsorthan-grove | https://opengameart.org/content/moongate |

## 83c Scharren, zweiter Versuch (15.10., im Spiel: Strohbesen, `hen_scratch_1–4`)

BigSoundBank, Joseph Sardin, CC0 (https://bigsoundbank.com, Lizenz auf der Seite: CC0): 0163 „Straw broom“ (Strohbesen), 0137 „Feet in leaves“ (Füße im Laub). Schnitte in `scharren.py`.
## Runde 6 (74 Schritte je Untergrund, Hörproben, noch nicht im Spiel)

CC0 1.0, Lizenz in den Paketen (License.txt) und auf der Quellseite geprüft am 14.10.2026. Rezept: `tools/klang/schritte.py`.

| Klang | Aufnahme(n) | Urheber, Paket | Quelle |
|---|---|---|---|
| `step_grass_1–3` | footstep_grass_000, _002, _004 | Kenney, Impact Sounds | https://kenney.nl/assets/impact-sounds |
| `step_earth_1–3` (zweite Runde) | 3202 „Footsteps on Gravels #3“, Schritte bei 2,81 / 3,46 / 4,84 s | Pierre, BigSoundBank, CC0 (Seite geprüft 14.10.2026) | https://bigsoundbank.com/footsteps-on-gravels-3-s3202.html |
| `step_cobble_1–3` (zweite Runde) | 0606 „Step, Shoe on Stone Staircase“, Schritte bei 1,15 / 9,85 / 10,7 s | BigSoundBank, CC0 | https://bigsoundbank.com/search?q=footsteps |
| `step_wood_1–3` | footstep_wood_000, _002, _003 | Kenney, Impact Sounds | https://kenney.nl/assets/impact-sounds |
| ~~`step_stone_1–3`~~ (bis 08.12.) | footstep_concrete_001, _003, _004 (tiefer, mit Höhlenhall); ersetzt in Runde 8 | Kenney, Impact Sounds | https://kenney.nl/assets/impact-sounds |

## Runde 7: Keuchen des Helden (95, `tools/klang/atem.py`)

| Klang | Aufnahme(n) | Urheber, Paket | Quelle |
|---|---|---|---|
| `pant_man_1–3` | 1103 „Breathless Man“, Atemzüge bei 1,35 / 8,30 / 12,55 s | Joseph Sardin, BigSoundBank, CC0 (Seite geprüft 16.10.2026) | https://bigsoundbank.com/breathless-man-s1103.html |
| `pant_woman_1–3` | 1345 „Breathless Woman“, Atemzüge bei 1,50 / 6,20 / 11,05 s | Joseph Sardin, BigSoundBank, CC0 (Seite geprüft 16.10.2026) | https://bigsoundbank.com/breathless-woman-s1345.html |

## 84 Umweltklang (16.10., im Spiel: `wolf_far_1–3`, `rumble_1–3`, `bird_flap_1–3`, `bird_scratch_1–3`)

Alle CC0 1.0, Lizenz auf der Quellseite geprüft am 16.10.2026. Geschnitten mit `tools/klang/umwelt.py`; Freesound als Vorschau (128 kbit/s), die Lizenz gilt für die Aufnahme.

| Klang im Spiel | Aufnahme(n) | Urheber, Paket | Quelle |
|---|---|---|---|
| `wolf_far_1` | Cooper Creek 20160313_014852 solitary wolf howl very clear (500646): erster Heuler, dumpfer, Hall | betchkal, Freesound | https://freesound.org/people/betchkal/sounds/500646/ |
| `wolf_far_2` | wolfs.wav (143568, fünf Wölfe): 18,0–29,4 s, ebenso (D3.8, Lizenz geprüft 16.10.2026) | ondrosik, Freesound | https://freesound.org/people/ondrosik/sounds/143568/ |
| `wolf_far_3` | wolves.wav (158780, Rudel in Wolf Haven International): 0,9–10,4 s, ebenso (D3.8, Lizenz geprüft 16.10.2026) | Paresh, Freesound | https://freesound.org/people/Paresh/sounds/158780/ |
| `rumble_1` | rockfall2a (389303), tiefer, nur unter 600 Hz, Höhlenhall | AlanCat, Freesound | https://freesound.org/people/AlanCat/sounds/389303/ |
| `rumble_2` | S24-18 Landslide (675736), ebenso | craigsmith, Freesound | https://freesound.org/people/craigsmith/sounds/675736/ |
| `rumble_3` | RockFall1b (381645), ebenso | AlanCat, Freesound | https://freesound.org/people/AlanCat/sounds/381645/ |
| `bird_flap_1–3` | 2891, 2894 „Flight bird“, 0840 „Flight of a pigeon“, höher und kürzer; seit 28.12. Flügelschlag der auffliegenden Krähen, im Spiel tiefer abgespielt (`godot/daten/bodenleben.json` `kraehe_klang`) | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/ |
| `bird_scratch_1–3` | 3202 (Schritte auf Erde), viel höher, nur das Helle | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/ |

## Runde 8 (D6.4 Fluss am Dorf)

CC0 1.0, Lizenz auf der Quellseite geprüft am 16.10.2026. Rezept: `tools/klang/fluss.py` (je 12 s, gedämpft, nahtlos).

| Klang | Aufnahme | Urheber, Paket | Quelle |
|---|---|---|---|
| `river_1` | VistulaShort (Wellen an der Weichsel), ab 75 s | RandomMind, OpenGameArt | https://opengameart.org/content/sea-and-river-wave-sounds |
| `river_2` | 0864 „Brooklet“, ab 20 s | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/brooklet-s0864.html |
| `river_3` | 0823 „Small Stream“, ab 30 s | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/detail-0823-small-stream.html |

## 120 Musik in Schichten (`spur_*.ogg` in `assets/music`)

Dunkle Spur unter der Ortsmusik, wenn ein Jäger näher kommt (`tools/klang/schichten.py`). CC0 1.0, Lizenz auf der Quellseite geprüft am 16.10.2026; geladen als Freesound-Vorschau (128 kbit/s), bis 2,5 kHz gefiltert.

| Spur | Aufnahme | Urheber | Quelle |
|---|---|---|---|
| Cello (`music/spur_cello`) | cello drone.wav | carrieedick | https://freesound.org/s/465558/ |
| gedehnt (`music/spur_gedehnt`) | Cellos Destroyed and Droned with Paulstretch.wav | RutgerMuller | https://freesound.org/s/195850/ |
| tief (`music/spur_tief`) | Dark Strings Music 02 | Magmi.Soundtracks | https://freesound.org/s/507741/ |

## Runde 9 (69c.1 Nacht unter dem Schwarzbild des Intros)

CC0 1.0, Lizenz auf der Quellseite geprüft am 16.10.2026. Rezept: `tools/klang/nacht.py` (gedämpft, mit Hall, wie durch Wände).

| Klang | Aufnahme | Urheber, Paket | Quelle |
|---|---|---|---|
| `alarm_bell_1` | 0830 „1 church bell“, ab 20,5 s, vier Schwünge (Schleife) | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/1-church-bell-s0830.html |
| `alarm_bell_2` | 0135 „Church Bell“, ab 3,2 s, vier Schläge (Schleife) | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/church-bell-s0135.html |
| `alarm_bell_3` | 0829 „4 church bells“, ab 20 s (Schleife) | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/4-church-bells-s0829.html |
| `far_shout_1–3` | humanYell1, humanYell2, humanYell4 | arcadeparty, Zombie / Skeleton / Monster Voice Effects | https://opengameart.org/content/zombie-skeleton-monster-voice-effects |
| `far_scream_1–2` | humanDeath1, humanDeath2 | arcadeparty, ebenda | https://opengameart.org/content/zombie-skeleton-monster-voice-effects |
| `far_scream_3` | 2361 „Cry of Pain“ | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/cry-of-pain-s2361.html |

## Gegnerstimmen (18: Angriff, Schmerz, Tod der übrigen Gegner; alle Fassungen im Spiel, 18.11)

Alle CC0 1.0. Freesound (09.12.2026, 4.7): Lizenz „Creative Commons 0“ je Quellseite geprüft 09.12.2026; geladen wird die Vorschau (128 kbit/s) wie bei den übrigen Freesound-Klängen. BigSoundBank: Joseph Sardin, Lizenz „CC0 (public domain): Free and royalty-free“ auf der Seite geprüft 16.10.2026 (0458). Laden mit `holen.sh`, schneiden mit `stimmen.py`. OpenGameArt-Pakete wie oben (rubberduck 80 CC0 creature SFX; arcadeparty Voice Effects).

| Gegner | Aufnahme(n) | Urheber, Paket | Quelle |
|---|---|---|---|
| Krogg (`bugbear`) | troll_01, _03, roar_02, grunt_02, monster_04, _07; 0486 „Grunts“; Körperfall 2452, 2454, 2456 | rubberduck, 80 CC0 creature SFX; BigSoundBank | https://opengameart.org/content/80-cc0-creature-sfx , https://bigsoundbank.com/search?CatID=CREA , https://bigsoundbank.com/search?CatID=FGHT |
| Grak (`hobgoblin_captain`) | humanYell1–4, humanDeath1–2; hurt_03, _04, breath; 2361 „Cry of Pain“; Körperfall 2453–2455 | arcadeparty, Zombie / Skeleton / Monster Voice Effects; rubberduck; BigSoundBank | https://opengameart.org/content/zombie-skeleton-monster-voice-effects , https://bigsoundbank.com/search?CatID=VOX |
| Keiler (`boar`) | 1658, 1659 „Grumpy Pig, with the Mouth“ (Mensch ahmt Schwein nach); 1886, 1888 „Growling Cat“ (tief gestimmt); 0459 „Mouse Screams“; 3177 „Stomach Gurgling“; hurt_05, snore | BigSoundBank; rubberduck | https://bigsoundbank.com/search?CatID=ANML , https://bigsoundbank.com/search?CatID=GORE |
| Riesenspinne (`giant_spider`) | 1881–1884 „Cat Roar“ (Fauchen); bug_01–04, spit_02, alien_03, burble_02; 1409 „Bones Cracking“; Gore 2583, 2587, 2594 | BigSoundBank; rubberduck | wie oben |
| Riesenfledermaus (`giant_bat`) | 0458 „Cries of Bats“; 0459; alien_05, _06 | BigSoundBank; rubberduck | wie oben |
| Kobold (`kobold`) | 0941 „Hedgehog Cry“; misc_01, _06, hurt_01, _02, weird_02; 1281 „Stomach Gurgling“ | BigSoundBank; rubberduck | wie oben |
| Riesenratte (`giant_rat`) | 0459 „Mouse Screams“; 1073 „Garden Dormouse“; eat_02 | BigSoundBank; rubberduck | wie oben |
| Riesenegel (`stirge`, neu 09.12., 4.7) | Freesound: 557647 „Schlorp“ (Clagnar), 516643 „Squelch“ (LucasDuff), 433840 „Slime 27“ (Archos), 414296 „goreSplat“ (ThefitzyG), 680447 „slime - squishing sounds“ (rubberduck9999); BigSoundBank 0508 „Straw, end of glass“, 1261, 1262 „Suction cup“, Gore 2583; burble_02 | Freesound-Urheber wie genannt; BigSoundBank; rubberduck | https://freesound.org/people/Clagnar/sounds/557647/ , https://freesound.org/people/LucasDuff/sounds/516643/ , https://freesound.org/people/Archos/sounds/433840/ , https://freesound.org/people/ThefitzyG/sounds/414296/ , https://freesound.org/people/rubberduck9999/sounds/680447/ , https://bigsoundbank.com/straw-end-of-glass-s0508.html , https://bigsoundbank.com/suction-cup-on-window-s1262.html |
| Riesenhundertfüßer (`giant_centipede`) | bug_01–04, spit_01, _03; 1881–1883; 1408, 1409 „Bones Cracking“; Gore 2594 | rubberduck; BigSoundBank | wie oben |
| Zombie (`zombie`) | 2106–2112 „Zombie #1–7“; Körperfall 2452, 2454, 2456 | BigSoundBank | https://bigsoundbank.com/search?CatID=CREA |
| Grabhund (`ghoul`, neu 09.12., 4.7) | Freesound: 404920 „Dog Growl - Beast / Creature“ (coldvet), 619045 „Large Dog Aggressive Bark“ (mrrap4food), 733320 „25 low growl“ (annieroze), 827541 „Barking and Yelping“ (qubodup), 157283 „ANIMAL_PUG_DOG_BARK_YELP_GROAN_BREATH_NICKER_MONSTER_H4N_NTG3_20120528.wav“ (samueljustice00), 724927 „Dog death cry“ (greyfeather), 505828 „dog whine 2“ (jedg); BigSoundBank 2106 „Zombie #1“ (leise darunter); Körperfall 2452, 2454, 2456 | Freesound-Urheber wie genannt; BigSoundBank | https://freesound.org/people/coldvet/sounds/404920/ , https://freesound.org/people/mrrap4food/sounds/619045/ , https://freesound.org/people/annieroze/sounds/733320/ , https://freesound.org/people/qubodup/sounds/827541/ , https://freesound.org/people/samueljustice00/sounds/157283/ , https://freesound.org/people/greyfeather/sounds/724927/ , https://freesound.org/people/jedg/sounds/505828/ |
| Säureschnecke (`ochre_jelly`) | Gore 2583, 2587, 2594; 0334 „Tripes“; 1280, 1281, 3177 „Stomach Gurgling“; burble_01, _02, eat_04 | BigSoundBank; rubberduck | https://bigsoundbank.com/search?CatID=GORE |

## Runde 10 (D3.10 Regen und Donner, im Spiel: `rain_1–3`, `thunder_1–3`, `thunder_near_1–3`)

BigSoundBank, Joseph Sardin, CC0 1.0 („CC0 (public domain): Free and royalty-free“, Quellseite geprüft 16.10.2026). Rezept: `tools/klang/regen.py` (Regen je 12 s nahtlos; Donner seit Chef 10.12., 22:14 zweifach aus denselben Aufnahmen: `thunder` fern und klarer bis 2500 Hz, `thunder_near` nah mit Anschlag; vorher nur unter 700 Hz).

| Klang | Aufnahme | Quelle |
|---|---|---|
| `rain_1` | 0124 „Rain and storm“, ab 2 s (vor dem Gewitter) | https://bigsoundbank.com/rain-and-storm-s0124.html |
| `rain_2` | 0740 „Rain and storm #2“, ab 30 s (zwischen den Donnern) | https://bigsoundbank.com/rain-and-storm-2-s0740.html |
| `rain_3` | 1019 „Summer rain on terrace“, ab 42 s | https://bigsoundbank.com/summer-rain-on-terrace-s1019.html |
| `rain_indoor_1–3` | `rain_1–3` unter 1500 Hz, gleich laut: Regen in den Häusern (K1-006, 31.12.; Rezept `tools/klang/regen_drinnen.py`) | wie `rain_1–3` |
| `thunder_1` | 3116 „Thunder #5“ | https://bigsoundbank.com/thunder-5-s3116.html |
| `thunder_2` | 3182 „Thunder #9“ | https://bigsoundbank.com/thunder-9-s3182.html |
| `thunder_3` | 3179 „Thunder #6“ | https://bigsoundbank.com/thunder-6-s3179.html |

## D3.9 Leerlauf-Laute der Monster auf der Karte (16.10., im Spiel: `idle_<familie>_1–3`)

Alle CC0 1.0, Lizenz auf der Quellseite geprüft am 16.10.2026 (BigSoundBank: Joseph Sardin). Geschnitten mit `tools/klang/ruhe.py`.

| Klang im Spiel | Aufnahme(n) | Urheber, Paket | Quelle |
|---|---|---|---|
| `idle_wolf_1–3` | 0784 „Sniff“; dog-grumble; nose, breath | Joseph Sardin, BigSoundBank; qubodup, Dog Snarl Grunt Grumble; rubberduck, 80 CC0 creature SFX | https://bigsoundbank.com/sniff-s0784.html , https://opengameart.org/content/dog-snarl-grunt-grumble , https://opengameart.org/content/80-cc0-creature-sfx |
| `idle_boar_1–3` | 1691, 1692, 1693 „Prout'cochons“ | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/prout-cochons-1-s1691.html |
| `idle_goblin_1–3` | 1095 „Man sniffing“; grunt_01, cough_01 | Joseph Sardin, BigSoundBank; rubberduck, 80 CC0 creature SFX | https://bigsoundbank.com/man-sniffing-s1095.html |
| `idle_kobold_1–3` | 0941 „Hedgehog cry“, drei Stellen | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/ |
| `idle_giant_rat_1–3` | 0185 „Rat nibbling“; 1073 „Garden dormouse“ | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/rat-nibbling-s0185.html |
| `idle_giant_bat_1–3` | 2892, 2893 „Flight bird“; 0458 „Cries of bats“ | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/cries-of-bats-s0458.html |
| `idle_stirge_1–3` (Riesenegel, neu 09.12.) | 435896 „squishy_flesh_thingy_seamless“ (1urker), 680447 (rubberduck9999); BigSoundBank 1261 „Suction cup on plastic“ | Freesound; Joseph Sardin, BigSoundBank | https://freesound.org/people/1urker/sounds/435896/ , https://freesound.org/people/rubberduck9999/sounds/680447/ , https://bigsoundbank.com/suction-cup-on-plastic-s1261.html |
| `idle_giant_spider_1–3`, `idle_giant_centipede_1–3` | bug_01–04 | rubberduck, 80 CC0 creature SFX | https://opengameart.org/content/80-cc0-creature-sfx |
| `idle_skeleton_1–3` | bones rattle 0–9 | congusbongus, Bones rattle | https://opengameart.org/content/bones-rattle |
| `idle_zombie_1–3` | 2106, 2107, 2108 „Zombie“ | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/ |
| `idle_ghoul_1–3` (Grabhund, neu 09.12.) | 688861 „Big dog - sniffing“ (Elanor1995), 476032 „Heavy Dog Breathing“ (Sheyvan), 829986 „Low dog growl“ (randbsoundbites) | Freesound | https://freesound.org/people/Elanor1995/sounds/688861/ , https://freesound.org/people/Sheyvan/sounds/476032/ , https://freesound.org/people/randbsoundbites/sounds/829986/ |
| `idle_bugbear_1–3` (Krogg, neu 09.12.) | 844096 „heavy_breathing_beast“ (perspektywa_tn), 574208 „MONSTER BREATH 1“ (mucky_pete7); BigSoundBank 0486 „Grunts“ (7,2–8,1 s) | Freesound; Joseph Sardin, BigSoundBank | https://freesound.org/people/perspektywa_tn/sounds/844096/ , https://freesound.org/people/mucky_pete7/sounds/574208/ , https://bigsoundbank.com/search?CatID=CREA |
| `idle_hobgoblin_captain_1–3` (Grak, neu 09.12.) | 352407 „NPX Throat Clearing and Spit 2“ (noahpardo), 852756 „Clearing Throat“ (qubodup), 718909 „Snorts_Male“ (BaggoNotes) | Freesound | https://freesound.org/people/noahpardo/sounds/352407/ , https://freesound.org/people/qubodup/sounds/852756/ , https://freesound.org/people/BaggoNotes/sounds/718909/ |
| `idle_ochre_jelly_1–3` (Säureschnecke) | 1280, 3176 „Stomach gurgling“; burble_01 | Joseph Sardin, BigSoundBank; rubberduck, 80 CC0 creature SFX | https://bigsoundbank.com/stomach-gurgling-3-s3176.html |

## D3 Kampfgeheul des Leitwolfs (16.10., im Spiel: `howl_1–3`, ersetzt das erzeugte Heulen)

Alle CC0 1.0, Lizenz auf der Quellseite geprüft am 16.10.2026. Geschnitten mit `tools/klang/geheul.py` (je Fassung eine andere Aufnahme und eine andere Stelle als `wolf_far`).

| Klang im Spiel | Aufnahme(n) | Urheber, Paket | Quelle |
|---|---|---|---|
| `howl_1` | Cooper Creek 20160313_014852 solitary wolf howl very clear (500646): zweiter Heuler, 11,4–14,4 s | betchkal, Freesound | https://freesound.org/people/betchkal/sounds/500646/ |
| `howl_2` | wolfs.wav (143568): 9,4–12,4 s | ondrosik, Freesound | https://freesound.org/people/ondrosik/sounds/143568/ |
| `howl_3` | Wolfes howl howling Wolf Pack heulen (651193, Harz): 67,15–69,7 s | Borgory, Freesound | https://freesound.org/people/Borgory/sounds/651193/ |

## 134.3 Ruf zum goldenen Zeichen (19.10., im Spiel: `hail_man_1–3`, `hail_woman_1–3`, `hail_child_1–3`)

Alle CC0 1.0, Lizenz auf der Quellseite geprüft am 19.10.2026; Freesound-Vorschau (128 kbit/s). Laden mit `holen.sh`, schneiden mit `ruf.py`.

| Klang | Aufnahme(n) | Urheber, Paket | Quelle |
|---|---|---|---|
| `hail_man_1` | Voice_Man_mmh_calling_closed-mouth (557374): 0,30–0,78 s | ValentinPetiteau, Freesound | https://freesound.org/people/ValentinPetiteau/sounds/557374/ |
| `hail_man_2` | Young man clearing throat (704174): 0,24–0,68 s | magicjoshua, Freesound | https://freesound.org/people/magicjoshua/sounds/704174/ |
| `hail_man_3` | OneHmm-question (170779) | esperar, Freesound | https://freesound.org/people/esperar/sounds/170779/ |
| `hail_woman_1` | Hmm question (170768) | esperar, Freesound | https://freesound.org/people/esperar/sounds/170768/ |
| `hail_woman_2` | Hmms various 1 (170767): 0,84–1,66 s | esperar, Freesound | https://freesound.org/people/esperar/sounds/170767/ |
| `hail_woman_3` | Woman Clearing Throat FX (532425): 0,10–0,62 s | ZoshP, Freesound | https://freesound.org/people/ZoshP/sounds/532425/ |
| `hail_child_1–3` | psst noise boy.girl (363584): 0,12–0,68 s; psst noise boy/girl (363585): 0,09–0,68 s, 0,97–1,42 s | SkyRaeVoicing, Freesound | https://freesound.org/people/SkyRaeVoicing/sounds/363584/ , https://freesound.org/people/SkyRaeVoicing/sounds/363585/ |

## 401 Laute der Dorftiere (28.10., im Spiel: `goat_bleat_1–4`, `goat_graze_1–3`, `rabbit_munch_1–3`)

BigSoundBank, Urheber Joseph Sardin, CC0 1.0 („CC0 (public domain): Free and royalty-free“, Quellseiten geprüft 28.10.2026); das Klopfen des Kaninchens ist raus (Chef 29.10., 10:52: „nicht tauglich“). Rezept `tools/klang/dorftiere.py`; die Hühner seit 83c (Runde 5).

| Nr. | Titel | Verwendet für | Quelle |
|---|---|---|---|
| 0279, 0280 | Bleating goat #1, #2 | Meckern 1–2 | https://bigsoundbank.com/bleating-goat-1-s0279.html , https://bigsoundbank.com/bleating-goat-2-s0280.html |
| 1380, 1381 | Goat #1, #2 | Meckern 3–4 | https://bigsoundbank.com/goat-1-s1380.html , https://bigsoundbank.com/goat-2-s1381.html |
| 0990 | Horse eating grass #2 | Grasrupfen 1–3 (höher, dunkler) | https://bigsoundbank.com/horse-eating-grass-2-s0990.html |
| 0185 | Rat nibbling | Knabbern 1–3 (dunkler) | https://bigsoundbank.com/rat-nibbling-s0185.html |

### Dorfhund (Auftrag 23, 24.12.2026, im Spiel: `dog_bark_1`, `dog_pant_1`, `dog_whine_1`, `dog_growl_1`)

Abgeleitet aus den bereits oben geprüften CC0-1.0-Aufnahmen über `tools/klang/dorftiere.py --hund` (kein Schnüffeln):

| Klang im Spiel | Grundlage (`sfx/`) | Bearbeitung | Quelle (CC0 1.0) |
|---|---|---|---|
| `dog_bark_1` | `ghoul_angriff_2` (Freesound 619045, `mrrap4food`) | Tempo `+26 %` (`1.26`) | https://freesound.org/people/mrrap4food/sounds/619045/ |
| `dog_pant_1` | `idle_ghoul_2` (Freesound 476032, `Sheyvan`) | Tempo `+26 %` (`1.26`), Hochpass `180 Hz` | https://freesound.org/people/Sheyvan/sounds/476032/ |
| `dog_whine_1` | `wolf_tod_1` (`Sad Dog`, `pauliuw`) | Tempo `+19 %` (`1.19`) | https://opengameart.org/content/dog-sounds |
| `dog_growl_1` | `idle_wolf_2` (`dog-grumble`, `qubodup`) | Tempo `+20 %` (`1.20`) | https://opengameart.org/content/dog-snarl-grunt-grumble |

## 402 Herzschlag beim Hinterhalt (28.10., im Spiel: `heartbeat_strong_1`, seit 31.10. 2b als Paare)

Aus den Aufnahmen von `heartbeat` (24.8, oben): bart „Heartbeat sounds“ (heartbeat_slow_0.wav) und qubodup „Heartbeat single sound“ (heartbeat.mp3_.flac), OpenGameArt, CC0 1.0 (Quellseiten geprüft 28.10.2026). Rezept `tools/klang/herzschlag.py`: drei Schläge (Fassung 1 und 3 als Doppelschlag bumm-bumm), tiefer, Brust voller, leicht angezerrt, schneller werdend; seit 29.10. mit Mittelschicht (derselbe Schlag hart angezerrt, 200–1400 Hz), damit er im Handylautsprecher hörbar ist (Chef 23:0x „völlig unauffällig“). Seit 29.10. (Chef 10:52: „Da nehmen wir die Fassung 2“) im Spiel nur Fassung 2 (`heartbeat_strong_1`). Ultraschall verworfen (Chef 11:2x); Hörprobe Fassung 2 tiefer und dumpfer (2a, 2b), aus derselben Aufnahme. Seit 31.10. (Chef 21:07: „Fassung 2b … Bubum. Bubum.“) im Spiel 2b als Paare: Lub und Dub einzeln aus heartbeat_slow_0 geschnitten, drei Paare in der Blende.

## 4.3 Leute am Markt (07.12., `tools/klang/markt_leute.py`, im Spiel: `markt_aepfel_1–3`, `markt_kiste_1–3`, `reifen_rollen_1–3`, `reifen_fall_1–3`, `frauen_gespraech_1–3`)

Freesound, Vorschau (hq), alle CC0 1.0; Lizenz auf der Quellseite geprüft am 07.12.2026 (je Seite „creativecommons.org/publicdomain/zero/1.0“).

| Nr. | Aufnahme | Urheber | im Spiel | Quelle |
|---|---|---|---|---|
| 276882 | Bumping apples Pouring Apples | ScratchnSniff | `markt_aepfel_1–3` | https://freesound.org/s/276882/ |
| 481890 | R22-42-Moving Wood Objects in Room | craigsmith | `markt_kiste_1–3` | https://freesound.org/s/481890/ |
| 452151 | metallic lid of pan rolling | kooust | `reifen_rollen_1–3` (tiefer gestimmt) | https://freesound.org/s/452151/ |
| 775018 | Metal lid - Roll and fall | Vrymaa | `reifen_fall_1–3` (tiefer gestimmt) | https://freesound.org/s/775018/ |
| 617521 | 2 young Women talking (Swiss German) | neilraouf | `frauen_gespraech_1–3` (dumpf, keine Worte zu verstehen) | https://freesound.org/s/617521/ |

## Runde 8: 4.7 Schritte je Untergrund (08.12., `tools/klang/schritte_orte.py`, im Spiel: `step_forest_1–3`, `step_tallgrass_1–3`, `step_rubble_1–3`, `step_rug_1–3`, `step_stone_1–3`)

Chef 08.12., 09:32 (über Sokrates): bauen wie vorgeschlagen, `step_stone` trocken. Alle BigSoundBank, Joseph Sardin, CC0 1.0 („CC0 (public domain)“ auf jeder Quellseite, geprüft 08.12.2026). Zuordnung Kachel → Klang in `godot/daten/klang/schritte.json`.

| Klang im Spiel | Aufnahme(n) | Urheber, Paket | Quelle |
|---|---|---|---|
| `step_forest_1–3` | 0137 „Feet in Leaves #1“, Schritte bei 5,56 / 10,68 / 18,23 s; in Fassung 3 leise darunter 1301 „Steps on the Twigs“ bei 4,2 s | Joseph Sardin, BigSoundBank, CC0 | https://bigsoundbank.com/feet-in-leaves-s0137.html , https://bigsoundbank.com/steps-on-the-twigs-s1301.html |
| `step_tallgrass_1–3` | 1843 „Running in the Tall Grass“, Tritte bei 3,83 / 4,46 / 5,60 s | Joseph Sardin, BigSoundBank, CC0 | https://bigsoundbank.com/running-in-the-tall-grass-s1843.html |
| `step_rubble_1–3` | 0839 „Feet on Pebbles“, Schritte bei 3,07 / 8,37 / 9,70 s, zwei Halbtöne tiefer | Joseph Sardin, BigSoundBank, CC0 | https://bigsoundbank.com/feet-on-pebbles-s0839.html |
| `step_rug_1–3` | 0373 „Feet (slipper on floor)“, Schritte bei 0,12 / 3,70 / 8,07 s, gedämpft | Joseph Sardin, BigSoundBank, CC0 | https://bigsoundbank.com/feet-slipper-on-floor-s0373.html |
| `step_stone_1–3` (trocken) | 0606 „Step, Shoe on Stone Staircase“, Schritte bei 11,19 / 15,46 / 15,08 s, drei Halbtöne tiefer, ohne Hall | Joseph Sardin, BigSoundBank, CC0 | https://bigsoundbank.com/step-shoe-on-stone-staircase-s0606.html |

Raumfassungen der Schritte (4.7, Chef 08.12.: Schritte hallen im Raum): `raum/<cave|hall|tavern|room>/step_*` aus den Schritten oben mit `tools/klang/raum.py` (Rechnung wie Room.kt der alten Fassung), keine neue Aufnahme.

## 4.3 Schritte in der Höhle: Pfütze und Knochen (08.12., `tools/klang/schritte_hoehle.py`, im Spiel: `step_puddle_1–3`, `step_bones_1–3`)

Chef 08.12. (Hörprobe `docs/entwurf/4.3-hoehle/klang/`): „Also die Hörproben sind okay“. Alle BigSoundBank, Joseph Sardin, CC0 1.0 („CC0 (public domain)“ auf der Quellseite, geprüft 08.12.2026). Pfützen: Kacheln in `karten.json` cave „pfuetzen“ (klang.gd `ist_pfuetze`), Knochen: Kachel BONES. Raumfassung nur `raum/cave` (`tools/klang/raum.py step_puddle step_bones`).

| Klang im Spiel | Aufnahme(n) | Urheber, Paket | Quelle |
|---|---|---|---|
| `step_puddle_1–3` | 0495 „Steps in the Mud“, Schritte bei 0,12 / 1,26 / 2,52 s, Schlamm unten weg (Hochpass 180 Hz) | Joseph Sardin, BigSoundBank, CC0 | https://bigsoundbank.com/sound-s0495.html |
| `step_bones_1–3` | 0839 „Feet on Pebbles“ wie `step_rubble`, darunter leise 0596 „Bones cracking #1“ bei 3,88 / 5,52 / 8,92 s | Joseph Sardin, BigSoundBank, CC0 | https://bigsoundbank.com/feet-on-pebbles-s0839.html , https://bigsoundbank.com/sound-s0596.html |

## Auftrag 28: Gasthaus-Katze (24.12., im Spiel: `cat_purr_1`, `cat_meow_1–3`, `cat_wake_1`)

Chef 24.12.2026: „Katzenlaute passen. Abgenommen.“ Alle Aufnahmen strikt **CC0 1.0**, Lizenz auf der jeweiligen Quellseite geprüft am **24.12.2026**; Laden mit `tools/klang/holen.sh`, Schnitt in `tools/klang/dorftiere.py`.

| Klang im Spiel | Aufnahme(n) | Urheber, Paket | Lizenz & Prüfdatum | Quelle |
|---|---|---|---|---|
| `cat_purr_1` (neu 28.12.2026, Chef 15:18: „schnurren nicht erkennbar“; vorher Freesound 449926) | 1010 „Cat Purring #3“, 36,95–45,00 s, nahtlose Schleife aus zehn Atemzügen; Rasseln 400–2200 Hz nach vorn, Brummen 70–350 Hz darunter, Atempausen leiser | Joseph Sardin, BigSoundBank | CC0 („CC0 (public domain)“, geprüft 28.12.2026) | https://bigsoundbank.com/cat-purring-3-s1010.html |
| `cat_meow_1` | 1476 „Little meow of a cat #6“ (0,633 s, HP 120 Hz) | Joseph Sardin, BigSoundBank | CC0 1.0 (geprüft 24.12.2026) | https://bigsoundbank.com/little-meow-of-a-cat-6-s1476.html |
| `cat_meow_2` | `cat_mewfood.wav` („Cat Purr & Meow“, Schnitt 0,45–0,92 s, 0,470 s, HP 120 Hz) | Kerzoven, OpenGameArt | CC0 1.0 (geprüft 24.12.2026) | https://opengameart.org/content/cat-purr-meow |
| `cat_meow_3` | 1478 „Little meow of a cat #8“ (0,798 s, HP 120 Hz) | Joseph Sardin, BigSoundBank | CC0 1.0 (geprüft 24.12.2026) | https://bigsoundbank.com/little-meow-of-a-cat-8-s1478.html |
| `cat_wake_1` | `cat_mewpurr.wav` („Cat Purr & Meow“, 1,097 s, HP 90 Hz / TP 4500 Hz, leise) | Kerzoven, OpenGameArt | CC0 1.0 (geprüft 24.12.2026) | https://opengameart.org/content/cat-purr-meow |

## Krähenrufe (28.12., `tools/klang/kraehen.py`, im Spiel: `crow_caw_1–3`, `crow_far_1–3`)

Chef 28.12.2026, Entscheidung C: Flügelschlag und Krächzen beim Auffliegen, dazu ab und zu ein ferner Ruf. Alle Aufnahmen **CC0** („CC0 (public domain)“ auf der jeweiligen Quellseite), Lizenz geprüft am **28.12.2026**; Laden mit `tools/klang/holen.sh`. Alle einen Halbton tiefer; nah 350–5000 Hz, fast ohne Raum; fern 400–1800 Hz, Rauschen zwischen den Rufen gesenkt, Hall 1,8 s. Pegel und Pausen: `godot/daten/bodenleben.json` `kraehe_klang`. Flügelschlag: `bird_flap` (oben).

| Klang im Spiel | Aufnahme(n) | Urheber, Paket | Lizenz & Prüfdatum | Quelle |
|---|---|---|---|---|
| `crow_caw_1` | 3461 „Carrion crow #1“, 0,02–0,51 s, ein Ruf | Le tiroir du fond, BigSoundBank | CC0 (geprüft 28.12.2026) | https://bigsoundbank.com/carrion-crow-1-s3461.html |
| `crow_caw_2` | 3462 „Carrion Crow #2“, 0,65–1,86 s, zwei Rufe | Le tiroir du fond, BigSoundBank | CC0 (geprüft 28.12.2026) | https://bigsoundbank.com/carrion-crow-2-s3462.html |
| `crow_caw_3` | 3463 „Carrion Crow #3“, 1,36–2,62 s, zwei Rufe | Le tiroir du fond, BigSoundBank | CC0 (geprüft 28.12.2026) | https://bigsoundbank.com/carrion-crow-3-s3463.html |
| `crow_far_1` | 3464 „Carrion Crow #4“, 3,05–5,10 s, drei Rufe | Le tiroir du fond, BigSoundBank | CC0 (geprüft 28.12.2026) | https://bigsoundbank.com/carrion-crow-4-s3464.html |
| `crow_far_2` | 3465 „Carrion Crow #5“, 2,13–3,45 und 3,49–4,24 s, zwei Rufe auf gleiche Lautheit | Le tiroir du fond, BigSoundBank | CC0 (geprüft 28.12.2026) | https://bigsoundbank.com/carrion-crow-5-s3465.html |
| `crow_far_3` | 0956 „Crows #2“, 0,06–1,95 s, zwei Krähen, drei Rufe | Joseph Sardin, BigSoundBank | CC0 (geprüft 28.12.2026) | https://bigsoundbank.com/crows-2-s0956.html |

## Netz der Riesenspinne (29.12., `tools/klang/netz.py`, angenommen 29.12., Reaktion 454514376: `netz_wurf_1–3`, `netz_treffer_1–3`)

Keine neue Aufnahme, nur gemischt aus Klängen, die schon im Spiel sind (alle CC0, Lizenz bei der jeweiligen Zeile oben); Raumfassungen mit `tools/klang/raum.py netz_`.

| Klang im Spiel | Teile | Urheber, Paket | Quelle |
|---|---|---|---|
| `netz_wurf_1–3` | `wipe_3` (1104 „Synthetic coat rubbed“), tiefer, weich an- und abschwellend | Joseph Sardin, BigSoundBank | https://bigsoundbank.com/synthetic-coat-rubbed-s1104.html |
| `netz_treffer_1–3` | Aufschlag `loot_2` (dropLeather), Fasern `step_tallgrass_1–3` (1843), Zuziehen `wipe_3` (1104 „Synthetic coat rubbed“), jeweils tiefer gestimmt | Kenney, RPG Audio; Joseph Sardin, BigSoundBank | https://kenney.nl/assets/rpg-audio , https://bigsoundbank.com/running-in-the-tall-grass-s1843.html , https://bigsoundbank.com/synthetic-coat-rubbed-s1104.html |

## Ambossschläge (31.12., `tools/klang/amboss.py`, im Spiel: `anvil_1–3`, `anvil_daneben_1`)

Chef 31.12.2026, 19:33: „Vor allem brauchen wir auch ein Ambossgeräusch und am besten 3 verschiedene.“ Drei Aufnahmen von drei Ambossen, alle **CC0** („CC0 (public domain)“ bzw. „Creative Commons 0“ mit creativecommons.org/publicdomain/zero/1.0 auf der jeweiligen Quellseite), Lizenz geprüft am **31.12.2026**; Laden mit `tools/klang/holen.sh`. Tiefer gestimmt, Höhen gedämpft, Tiefen angehoben, Ausklang verkürzt; Anschlag 1 ms nach Dateibeginn; −19 LUFS (lautestes Fenster von 400 ms) in der Raumrechnung der Schenke. Keine Raumfassung im Spiel: der Amboss steht draußen vor Borins Schmiede (Chef 31.12., 20:57).

| Klang im Spiel | Aufnahme(n) | Urheber, Paket | Lizenz & Prüfdatum | Quelle |
|---|---|---|---|---|
| `anvil_1` | 3590 „Anvil #2“, Schlag bei 8,57 s, vier Halbtöne tiefer | Pablo Bergel, BigSoundBank | CC0 (geprüft 31.12.2026) | https://bigsoundbank.com/anvil-2-s3590.html |
| `anvil_2` | 434339 „Hammer hitting an anvil“ (Vorschau), Schlag bei 13,78 s, drei Halbtöne tiefer | draftcraft, Freesound | CC0 1.0 (geprüft 31.12.2026) | https://freesound.org/people/draftcraft/sounds/434339/ |
| `anvil_3` | 321889 „Hammer and anvil“ (Vorschau, linker Kanal), Schlag bei 5,23 s, sechs Halbtöne tiefer | Duasun, Freesound | CC0 1.0 (geprüft 31.12.2026) | https://freesound.org/people/Duasun/sounds/321889/ |
| `anvil_daneben_1` | 434339 „Hammer hitting an anvil“ (Vorschau), Schlag bei 7,59 s, sieben Halbtöne tiefer, Höhen ab 1,8 kHz gedämpft; Fehlschlag (Chef 31.12.: 👍 454514458) | draftcraft, Freesound | CC0 1.0 (geprüft 31.12.2026) | https://freesound.org/people/draftcraft/sounds/434339/ |

## Eigene Klänge (Synthese, keine fremde Aufnahme)

Die 27 Kampfklänge `bite_1–3`, `block_1–3`, `crit_1–3`, `hit_pierce_1–3`, `hit_slash_1–3`, `hit_smash_1–3`, `miss_1–3`, `swing_1–3`, `swing_heavy_1–3` (`godot/daten/klang/sfx/*.wav`, mit Raumfassungen unter `godot/daten/klang/raum/`) sind eigene, synthetisch erzeugte Klänge und stammen aus keiner fremden Aufnahme (siehe `godot/tests/klang_test.gd`, „Kampfklang“). Nachgetragen am 26.12.2026 nach Geminis Abgleich aller Klangdateien mit dieser Liste.

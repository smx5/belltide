---
tags: [research]
created: 2026-12-31
---
# Research - Feel and Design


**Labels:** [O] official/developer. [M] community-measured or datamined. [Op] press, player or tutorial opinion. [S] seen only in a search summary, page not opened. [T] my proposed target, untested and not a sourced fact. Opened pages were read through a summarising fetch tool, so check key numbers before locking them. Numbers in brackets point to the source list.

## 1. Movement feel

**Dodge**
- Elden Ring roll i-frames at 30 fps: 14 for light/medium load, 13 for heavy, about 0.47 s and 0.43 s [M][1]. Another breakdown uses 433 ms for a Dark Souls 3 medium roll [M][2]. Other guides say 12-13 [Op][S][3].
- Jump: 25 i-frames at 30 fps on torso and legs only [M][1].
- Recovery frames: a guide gives 8 (light/medium) and 16 (heavy) at 30 fps [Op][S][3]. The wiki lists none [1].
- Roll startup: no reliable figure. The roll fires on button release, adding an estimated 1-4 frames of latency [M][S][4].

**Buffering and cancels**
- Elden Ring queues a press and runs it at the next opening; mashing dodge can produce unwanted actions [O][5]. No window length found.
- Hit recovery for a level 1 hit: 10 frames to roll, 7 to a weapon skill (30 fps) [M][6].
- An over-long buffer makes games act on stale input; newest-input priority is suggested [Op][S][7].
- Celeste coyote time is 5 frames (about 83 ms) [Op][S][8]. The developer article confirms jump buffering and coyote time without frame counts [O][9].

**Speed and camera**
- Nightfarers have a surge sprint much faster than normal running, plus wall jump [M][S][10].
- Roblox defaults: walk speed 16 studs/s, jump height 7.2 studs [O][11].
- **Not found:** Elden Ring or Nightreign speeds in m/s, sprint ratios, acceleration, turn rate, landing recovery, camera lag, FOV or lock-on range.

### What this means for Belltide
All [T]; tune by playtest on phone and PC.
- Speeds: walk 8, run 16, sprint 24 studs/s. Surge 30 outside combat.
- Reach full speed in 0.10-0.18 s, stop in 0.08-0.12 s. Turn 180 degrees in about 0.2 s; much slower turning during attack active frames.
- Roll: 0.70 s total, i-frames 0.05-0.45 s, cancel into attack or roll from 0.55 s.
- Buffer 200 ms, newest input wins. Coyote time 100 ms. Roll on press, with sprint on a separate hold or threshold.
- Landing: no lock for ordinary jumps; at most 0.25 s after large falls.
- Camera: start at FOV 70, distance 12-14 studs, follow settling about 0.1 s. Soft lock-on with target switching, break range about 80 studs.

## 2. Combat and boss readability

**Attack structure**
- One Dark Souls 3 analysis uses five phases: opening pose, attack signal, attack, end pose, return. Return is usually the main punish window [Op/M][2].
- The same article: signal plus attack should be at least 340 ms; bait end pose at least 240 ms; end pose before return at least 170 ms; hitboxes often active only 2-4 frames [2].
- Its reaction model is about 100 ms perceive, 70 ms decide, 70 ms act [2].
- Animation, sound, voice and VFX together form the tell; sound helps players learn rhythm [2].
- Nightreign adds a glow and audio cue before certain grabs [Op][S][12].

**Hitstop**
- Tutorials suggest 2-4 or 4-8 frames, scaled to hit weight [Op][S][13].
- Capcom example for Street Fighter V: 8/12/16 frames for light/medium/heavy [O][S][14]. This is fighting-game timing, longer than a 3-player action game likely wants.
- Smash Bros scales it by damage and attack, with a cap [O][S][15].

**Poise and stagger**
- Elden Ring enemy stance regenerates at 13 per second after a delay of base/13: about 9.2 s for a 120-poise boss [M][16].
- A stance break exposes a critical hit; guard counters, charged and jumping heavies build it strongly [O][5]. Stagger duration not found.

**Co-op, healing, resources**
- Aggro: a guide says it can switch when someone is downed or a player deals heavy DPS [Op][S][17]. No formula found.
- Downed allies are revived by hitting them [Op][S][18]. A datamine headline says revives get much harder with repeated downs; figures not retrieved [M][S][19].
- Nightreign flasks: 3 to start, up to 7 per run, 60% max HP each [M][20].
- Elden Ring: 4 starting flask charges, 14 maximum across both flasks, healing 250 to 810 by upgrade [M][21].
- Stamina regen, roll cost, sprint drain, mana (FP) costs and boss time-to-kill: **not found** [22].

### What this means for Belltide
All [T].
- Tells, from first motion to hit: trash at least 0.45 s, boss basic at least 0.6 s, boss heavy or party-wide at least 1.0 s. This leaves room above [2]'s floor for network delay (a forum poster cites 80-150 ms round trips [23]).
- Every heavy has a pose readable in silhouette plus a unique sound starting at least 0.4 s before impact.
- Delayed attacks: a visible held pose, fixed per move; at most one in three of a boss's moves.
- Punish windows: light 0.6-1.0 s, major 1.5-2.5 s.
- Hitstop: light 40-60 ms, heavy 90-120 ms, stagger 150 ms. Freeze animation for attacker and target only.
- Stagger: 4-5 s open window, roughly 2-3 per night boss; poise decays 8 s after the last hit.
- Aggro: weigh damage, proximity and recent revive; hold a target at least 4 s; show who is targeted.
- Time to kill: trash 3-6 s, elite 30-60 s, night boss 2.5-4 min, final boss 5-8 min.
- Flask: 3 charges, 55-60%, drink 1.0-1.2 s, shared-heal option.
- Stamina: 100 pool, regen 40/s after 0.5 s, roll 20; no sprint drain outside combat. Keep one other resource for skills.

## 3. VFX

**Principles (Riot)**
- Goals are gameplay clarity, low clutter, theme and delight; tools are gameplay priority, value, colour, shape and timing [O][S][24].
- Avoid pure black and white [O][S][24].
- From a third-party summary [Op][25]: one opaque high-contrast primary element, dim secondary ones; brightest values only for the impact flash; muted environments, saturated effects; peak within the first quarter of lifetime, then a clean fade; few stacked alpha layers; size matched to importance.
- The official PDF link now redirects and was not read.

**Ground markers**
- Players in several games ask for animation tells over circles, and report markers lost under terrain and clutter [Op][S][26].
- FFXIV markers work as a consistent shape language [Op][S][26]. No official rule for when a marker is justified was found.

**Roblox techniques**
- Particle emitter rate caps at 400/s, 100/s on mobile; lifetime caps at 20 s [O][27].
- Flipbooks: 4, 16, 64 or custom frames, up to 30 fps; they cost memory and may be disabled on low-memory devices. Large overlapping particles cause costly overdraw [O][27].
- Trails connect two attachments, with Lifetime, colour and transparency sequences and FaceCamera. Roblox gives no trail budget [O][28].
- Beam and mesh VFX budgets: not found.

### What this means for Belltide
All [T].
- Weapon trail on active frames only, lifetime 0.10-0.20 s, white-gold for players and a distinct hue for enemies.
- Impact: flash up to 80 ms, sparks gone by 0.35 s, debris by 1.5 s.
- Ground marker only when the danger area cannot be read from the body: delayed ground eruptions, off-screen or from-above attacks, safe-zone mechanics. Draw it as an in-world effect (cracks, rising embers), with timing fill.
- Mobile budget: at most 150 live particles per effect and 600 on screen; flipbooks up to 1024 px, shared; pooled mesh arcs.
- Teammate VFX at reduced opacity. Test at lowest and highest quality.

## 4. Hub design

- Firelink Shrine works as a calm hub with visible spokes and shortcuts back; NPCs gather there and change over time [Op][S][29]. Its stated mood goal was a healing place with water, greenery and soft light [O, secondhand][S][29].
- Supergiant wanted returning to the House of Hades to feel like coming home; each return adds dialogue and unlocks [O/Op][S][30].
- Players look toward contrast in colour, shape, light and movement [O, Unity guide][S][31]. Large landmarks ("weenies") anchor wayfinding [Op][S][32].
- Nightreign's Roundtable Hold handles expedition choice, matchmaking or password groups, character, relics and skins [Op][S][33]. One reviewer wanted a way for the trio to restart without waiting to die [Op][S][34].

### What this means for Belltide
All [T].
- One landmark (the bell tower) visible from spawn and brightest on screen.
- Departure within 10 s run of spawn; all services within 15 s.
- At most 4-5 NPCs, each with a silhouette, idle action, light source and one new line after a run.
- A new player starts a first expedition within 90 s; 9 of 10 testers find it unaided.
- Customisation: a lit mirror or plinth with close camera, rotate and live preview.
- Training dummy showing damage, stagger and dodge timing. Party "go again" button on the results screen.

## 5. Player criticism of Nightreign

| Complaint | How widespread | Source |
|---|---|---|
| No voice or text chat; thin pings | Most prominent launch complaint | [35][36] |
| No duo queue at launch | Major; FromSoftware added duos in patch 1.02 (July 2025) | [35][37][S] |
| Solo felt rushed and hard | Common at launch | [35] |
| Matchmaking slow or failing | Widely reported at launch; no measured rate | [38][S] |
| Relic randomness, clutter, weak sorting, inventory cap | Recurring in press and players; share unknown | [36][39][S] |
| Repetitive map and long road to bosses | Several critics; share unknown | [40][S] |
| Runs lost late feel costly | Opinion piece | [41][S] |
| DLC thin on content | 46% positive of 1,171 reviews at launch | [42][43][S] |

- Launch base game: 67% positive of 8,020 Steam reviews [35]. This is an early snapshot; current scores were not checked.
- Expedition timing: sources say about 15 minutes per day phase [S][44]; another gives circle stages of 3 + 3.5 + 3 minutes [S][45]. They do not agree exactly.

### What this means for Belltide
All [T].
- Contextual ping (enemy, loot, go, help, wait) on one button, plus a map route marker; full runs winnable with pings only.
- 1, 2 and 3 players all supported at launch, with scaled health and aggro and one solo self-revive.
- Queue: offer start-as-duo or backfill after 45 s.
- Run length 20-28 minutes; solo shrink timers about 25% longer.
- Rewards: every run gives deterministic currency; no unusable duplicates; auto-salvage, filters, no hard block on playing.
- At least 3 layout variants, 4+ night bosses.

## 6. Roblox specifics

- **Character Controller Library:** beta per docs. Modular abilities with priorities, Blocks/Stops/Suspends, Input Action slots 1-11, and prediction-safe callbacks that must not yield [O][46]. A forum title calls it a full release [S][47], which conflicts with the docs page.
- **Animation Graphs:** full release 15 July 2026; blend, sequence and mask nodes, script parameters, replication in both authority modes. IK, procedural nodes and marker-driven logic were not yet available [O][48].
- **Input Action System:** recommended with keyboard, gamepad and touch bindings [O][S][49]. Input Action Manager is announced as full release [O][S][50].
- **Server Authority:** needs AuthorityMode=Server, next-generation replication, IAS player scripts, deferred signals, fixed simulation and StreamingEnabled. Limits include Tool equip methods, only 64 replicated attributes per instance, and unsynchronised os.clock/tick; effects must tolerate rollback [O][51]. Release stage not stated there; a forum post calls it client beta [S][52].
- **AnimationConstraint:** replaces Motor6D on upgraded R15 avatars; force limits apply only when not kinematic [O][S][53].
- **Audio API:** AudioPlayer, AudioEmitter and Wire, with custom distance curves; docs now discourage the legacy Sound objects [O][54].
- **Performance:** 16.67 ms frame at 60 fps. The docs' example baseline device stayed under 1,000 draw calls and 1,000,000 triangles; this is not a universal budget. Streaming is recommended; mobile memory is tight [O][55].
- **Feel lessons:** developers suggest predicting animation and VFX on the client, validating hits on the server, and driving effects from animation events [Op][S][23]. No primary developer postmortem from a well-known Roblox action game was found.

### What this means for Belltide
All [T].
- Decide Server Authority early with a one-week prototype (roll, attack, boss hit at 150 ms latency).
- Input to visible response under 100 ms; server rejection of valid-looking dodges under 2% at 150 ms.
- 60 fps on a mid phone, 30 fps floor on a low one; under 500 draw calls and 500k triangles in boss fights.
- All actions bound through IAS with touch buttons. Do not make core combat depend on unreleased graph features.

## Main gaps
Movement speeds and ratios, turn and acceleration values, camera numbers, stamina and FP economy, stagger duration, time-to-kill, revive gauge values, and Beam/mesh budgets. The targets above fill these by judgment, not evidence.

## Sources
1. https://eldenring.wiki.gg/wiki/I-Frame
2. https://www.gamedeveloper.com/game-platforms/anatomy-of-an-enemy-attack-in-dark-souls-3
3. https://progameguides.com/elden-ring/how-to-dodge-faster-in-elden-ring-how-to-increase-your-i-frames-explained/ and https://twinfinite.net/guides/elden-ring-dodge-rolls-equip-load-explained/
4. https://www.nexusmods.com/eldenring/mods/101
5. https://www.bandainamcoent.com/news/elden-ring-introduction-part-4-combat-guide
6. https://docs.google.com/document/d/1dTJsUb28vCvyTeQZPOMY5KFei4MG9TfLqHzkrvPzvXQ/mobilebasic
7. https://tooster.itch.io/chapter-01/devlog/560384/input-buffering-coyote-time
8. https://gamerant.com/celeste-coyote-time-mechanic-platforming-impact-hidden-mechanics/
9. https://maddymakesgames.com/articles/celeste_and_forgiveness/index.html
10. https://eldenring.wiki.gg/wiki/Nightreign:Game
11. https://create.roblox.com/docs/reference/engine/classes/StarterPlayer.md
12. https://www.gamesradar.com/games/action-rpg/elden-ring-nightreign-sleuth-finds-fromsoftware-significantly-changed-how-grab-attacks-work-creating-a-0-2-second-window-for-one-old-boss
13. https://www.seeles.ai/game-glossary/hit-stop-freeze-frame and https://gamejuice.pages.dev/articles/hit-stop-frame-trick
14. https://game.capcom.com/cfn/sfv/column/131545?lang=en
15. https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/
16. https://eldenring.wiki.gg/wiki/Stance
17. https://sites.google.com/view/nightreign-guide-9999/guide
18. https://opencritic.com/news/12094/you-can-revive-teammates-in-elden-ring-nightreign-by-attacking-them
19. https://www.gamesradar.com/games/action-rpg/elden-ring-nightreign-data-miner-uses-math-to-prove-fromsoftware-really-wants-you-to-stay-dead-reviving-teammates-gets-exponentially-harder-the-more-they-die
20. https://www.switchbladegaming.com/elden-ring-nightreign/flask-guide/
21. https://eldenring.wiki.gg/wiki/Flask_of_Crimson_Tears
22. https://eldenring.wiki.gg/wiki/Stamina
23. https://devforum.roblox.com/t/combat-system-clientserver-relations/2812097 and https://devforum.roblox.com/t/best-way-to-replicate-vfxanimations-for-a-battlegrounds-game-tsbjjs-style-architecture/4814813
24. https://nexus.leagueoflegends.com/en-us/2017/10/dev-leagues-vfx-style-guide/
25. https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips
26. https://ffxiv.consolegameswiki.com/wiki/AoE and https://forum.lastepoch.com/t/you-have-gone-overboard-with-the-telegraphing/26464
27. https://create.roblox.com/docs/effects/particle-emitters
28. https://create.roblox.com/docs/effects/trails.md
29. https://techraptor.net/gaming/features/dark-souls-firelink-shrine-core
30. https://gamespot.com/articles/hades-changes-what-it-means-to-be-a-roguelike/1100-6483420/
31. https://unity.com/blog/level-design-basics
32. https://www.gameanalytics.com/blog/five-simple-ways-use-level-design-improve-player-experience
33. https://www.gamerguides.com/elden-ring-nightreign/reviews/review
34. https://gameinformer.com/review/elden-ring-nightreign/encapsulating-efficiency
35. https://www.pcgamesn.com/elden-ring-nightreign/steam-reviews-player-count
36. https://www.pcgamer.com/games/rpg/fromsoftwares-clunky-ui-and-coy-descriptions-are-keeping-me-from-truly-loving-elden-ring-nightreign/
37. https://www.rpgsite.net/news/18039-elden-ring-nightreign-version-1-02-update-patch-notes-two-player-mode-download-duos-expeditions
38. https://www.pcgamer.com/games/action/its-not-just-you-elden-ring-nightreigns-matchmaking-is-taking-forever-if-it-works-at-all-and-there-doesnt-seem-to-be-a-fix-aside-from-queueing-with-a-full-group
39. https://www.pcgamer.com/games/rpg/ah-crap-nightreign-players-have-discovered-theres-a-relic-inventory-cap-and-you-cant-play-once-youve-hit-the-limit
40. https://www.rpgfan.com/review/elden-ring-nightreign/
41. https://www.pcgamer.com/games/action/singleplayer-elden-ring-nightreign-is-no-longer-hell-to-play-but-its-still-a-compromised-game-of-30-minute-boss-runbacks
42. https://www.gamesradar.com/games/action-rpg/elden-ring-nightreign-dlc-forsaken-hollows-faces-storm-of-negative-steam-reviews-over-lacking-content-becoming-fromsoftwares-worst-rated-pc-release-at-46-percent-positive
43. https://gamingbolt.com/elden-ring-nightreigns-the-forsaken-hollows-gets-mixed-steam-rating-fans-bemoan-lack-of-content
44. https://www.sportskeeda.com/esports/elden-ring-nightreign-day-night-cycle-explained
45. https://mobalytics.gg/elden-ring-nightreign/guides/day-length
46. https://create.roblox.com/docs/characters/character-controller-library.md
47. https://devforum.roblox.com/t/full-release-the-future-of-character-movement-character-controller-library/4565267
48. https://devforum.roblox.com/t/full-release-animation-graphs-create-complex-character-motion-visually/4739840
49. https://create.roblox.com/docs/input/input-action-system
50. https://devforum.roblox.com/t/full-release-input-action-manager/4965021/1
51. https://create.roblox.com/docs/projects/server-authority.md
52. https://devforum.roblox.com/t/client-beta-publish-test-your-server-authoritative-experiences/4606949
53. https://create.roblox.com/docs/reference/engine/classes/AnimationConstraint
54. https://create.roblox.com/docs/audio/objects.md
55. https://create.roblox.com/docs/performance-optimization/design.md


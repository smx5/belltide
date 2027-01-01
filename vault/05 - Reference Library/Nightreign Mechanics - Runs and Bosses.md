# Nightreign Mechanics - Runs and Bosses

Mechanics and pacing only. Checked 2026-12-31. [C] confirmed (official, wiki, measured), [R] reported (guide, review, player, or search snippet only), [NF] not found. Code paths are under `src/`. See also [[Research - Feel and Design]].

## Why one more run
Judgment from the facts below:
- Every run gives something permanent, even a loss [1][2].
- The boss, shop stock, events and loot change [2][5].
- Power climbs fast, from level 1, through visible choices [1][2].
- The circle forces a plan: what can we still reach? [1][4]
- Losses are mostly team mistakes the players can name, so they try again.

## A run
- Day 1, 0:00: explore. 4:30: first ring closes over about 3 min. 11:00: second, faster shrink; night boss at about 14:00 [4] [C]. Days are called 15 min [3] [C].
- Good day 1: churches for flasks, camps and small bosses, a mine, the centre if strong enough; about level 7-8 at night [9] [R].
- Night 1: smaller enemy groups hint at the boss, then the boss [2] [C].
- Day 2: same clock, harder places; about level 11-12 [9] [R]. Night 2 boss.
- Day 3: a calm shelter to level, shop and upgrade with no timer, then the final boss [2] [C].
- Circle damage: about 2% plus a flat amount each second, then far heavier after 110 s outside; two minutes kills. Leaving resets the ramp [4] [C]. Another guide says 100 s [R].

## Places and choices
Marked on the map from the start [2] [C]: church (+1 flask), fort (treasure map), great church (seals), camp (strong patrols), ruins (underground fights), tunnel (smithing stones), castle (hardest), field boss (strong reward), evergaol (locked boss, needs a key), township and merchants (shopping), sorcerer's rise (seal puzzle), hawk tree and spirit spring (fast travel). Players choose by need (flasks first, then a weapon matching the boss weakness, then levels) and by what lies on the way to the circle [2][9] [R].

## Mechanics compared

| Mechanic | Nightreign | Belltide now | Verdict |
|---|---|---|---|
| Day clock | About 14 min to boss [4] [C] | 9:15; first ring also at 4:30 (`replicated/Shared/Data.luau:11`) | different |
| Circle damage | Ramps after 110 s [4] [C] | Flat 3.5% a second, 7% at night (`Data.luau:13`); healing halved (`server/Game/Hero.luau:389`) | different |
| Levels | Level 1; spend runes at shrines [1] [C] | Same, cap 15 (`Data.luau:15,24`) | same |
| Flasks | 3, up to 7, churches add one [1][10] [C] | 3, fonts add one (`Hero.luau:121`, `server/Game/World.luau:155-169`) | same |
| Shrine | Level, refill; circle can swallow it [4] [C] | Full heal, refill (`World.luau:128-138`) | same |
| Reward choice | Private pick of 2-3; strong foes give a weapon or a run-long power [1][2] [C] | Private pick of 3: weapon, relic or boon, 1 reroll (`server/Game/Loot.luau:116-131`, `Hero.luau:192`) | same |
| Weapon passives | Active just by carrying [1] [C] | Marks on weapons, by rarity (`Loot.luau:64`); carried-only stacking not checked | unchecked |
| Rarity gate | Higher tiers need levels (3, 7, 10) [11] [R] | No gate seen in the drop roll (`Loot.luau:27-30`) | missing |
| Smithing | Stones from tunnels or merchants raise a weapon's rarity tier [1][11] [C/R] | Whetstone and anvil raise a grade (`Data.luau:439`, `World.luau:191`); no material to hunt | different |
| Merchants | Fixed spot pool; stock leans to the boss weakness; private stock [2] [C] | 4 a day, same six goods (`server/Game/Run.luau:789`, `Data.luau:440-447`) | different |
| Gear kept between runs | Relics: 3 worn, up to 3 effects each, paid even on a loss [1][2] [C] | 3 chimes, won or lost (`replicated/Shared/Chimes.luau:4`) | same |
| Regular foes vs bosses | Camps feed levels; 60 field bosses give loot; night bosses gate the day [5] [C] | 8 regular kinds, 10 mid bosses (`Data.luau:268-408`) | same jobs, fewer |
| Night and final bosses | 18 night-1 and 17 night-2 entries, 10 final bosses, DLC included [5] [C] | 2 per night, 2 finals (`Data.luau:481-482`) | much fewer |
| Boss weakness | Each final boss has damage and status weaknesses [5] [C] | None found in boss data | missing |
| Party scaling | Built for 3; solo health and poise about 1/3 [2][3] [C] | Health 0.72 / 1.4 / 2.2 for 1 / 2 / 3 (`Run.luau:244`), also 1/3 solo | same |
| Revive | Strike the downed; each down adds a gauge bar (max 3) that decays; grace resets [1][2] [C] | Strike 3-5 times, never harder; 28 s timer (`Hero.luau:419,646`) | different |
| Death in the field | Lose a level, runes drop and can be recovered; foes may steal them [1][2] [C] | Lose a level and all tolls for good (`Run.luau:275-284`) | different |
| Death at night | All down ends the run [1][3] [C]; solo gets one self-revive per boss [3] | Every player, any party size, gets one free rise per boss (`Run.luau:262-266`) | different |
| Pings | Map pins, light pillar, compass; stacked pins mean "let's go" [1] [C] | Contextual mark: help, foe, find, go (`Hero.luau:1673-1693`) | same or better |
| Random events | Timed raids with a penalty and reward [7] [C] | Optional rites (`Data.luau:256-262`) | different |
| Map changes | Large terrain events with a special reward [6] [C] | Frost, Ember, Rot regions (`replicated/Shared/Realm.luau:79-87`) | same |

## Events
Day 1 events start at 6-8 min, day 2 at 2-8 min [7] [C]:
- A hunter raid: one death fails it and the team takes more damage; winning gives a damage buff.
- A pest swarm that steals levels; killing it returns them.
- A curse on max health: pay to lift it or fight the caster.
- A lured duel that upgrades flasks.
- Also: extra night boss, meteor beast, a tower that builds madness, a walking shrine that copies a weapon.
- Map events: crater (weapon to top rarity), mountain, rot forest, hidden city, each with a run-long favour [6] [C].

## Bosses
- Length in minutes: [NF]. Health reported for the first final boss: about 11,300 solo, 34,000 trio [12] [R].
- Duo scaling: [NF] (sources disagree). Two-player mode arrived in patch 1.016 [3] [C].
- Belltide: night 22,500-24,400 and final 41,200-43,800 base health (`Data.luau:306-360`), then party and day scaling (`Run.luau:244`); second phase at 52% (`server/Game/Foes.luau:417`).

What makes the best-loved ones good:
- A real second form with a jump in difficulty [13] [R].
- Spectacle and scale: the dragon and the last boss are praised most [14][15] [R].
- A weakness that rewards preparing during the days [2][5] [C].
- Needing the whole team [16] [R].
- The opposite case: the easiest, simplest one ranks last [14] [R].

## Players

Like: boss design [15]; teamwork that the win requires [16]; short, dense progression [2].

Dislike, strongest first:
1. No voice or text chat, thin pings; strangers scatter [17] [R].
2. No duos at launch (since added) [3][17] [C/R].
3. Relic randomness, clutter and inventory cap [18] [R].
4. Same map and few events after many runs [19] [R].
5. Solo rushed and punishing [17] [R].
6. Long way back to a lost final boss [20] [R].
7. Unclear menus and descriptions [21] [R].
8. Matchmaking failures [R], see [[Research - Feel and Design]].

## Not found
Minute targets per stop, measured boss fight lengths, duo multipliers, how many regular enemy kinds, exact late-circle damage, measured drop odds. The official pages were read; the official PDF guide was not.

## Sources
1. https://en.bandainamcoent.eu/elden-ring/news/elden-ring-nightreign-gameplay-guide
2. https://en.bandainamcoent.eu/elden-ring/news/elden-ring-nightreign-the-official-starter-guide
3. https://eldenring.wiki.gg/wiki/Nightreign:Game
4. https://eldenring.wiki.gg/wiki/Night%27s_Tide
5. https://eldenring.wiki.gg/wiki/Nightreign:Bosses
6. https://eldenring.wiki.gg/wiki/Nightreign:Shifting_Earth
7. https://eldenring.wiki.gg/wiki/Nightreign:Special_Events
9. https://www.powerpyx.com/elden-ring-nightreign-tips-tricks/ and https://mobalytics.gg/elden-ring-nightreign/guides/how-to-level-faster
10. https://www.switchbladegaming.com/elden-ring-nightreign/flask-guide/
11. https://www.videogamer.com/guides/elden-ring-nightreign-weapon-upgrades-smithing-stones-legendary-weapons
12. https://www.switchbladegaming.com/elden-ring-nightreign/solo-guide-2/
13. https://blog.acer.com/en/discussion/3176/all-nightlords-ranked-in-elden-ring-nightreign
14. https://www.windowscentral.com/gaming/all-elden-ring-nightreign-nightlord-bosses-ranked
15. https://techradar.com/gaming/elden-ring-nightreign-review
16. https://www.rogerebert.com/?p=256732
17. https://www.pcgamesn.com/elden-ring-nightreign/steam-reviews-player-count
18. https://www.pcgamer.com/games/rpg/elden-ring-nightreigns-relic-system-could-learn-a-lot-from-mmos-like-world-of-warcraft-which-figured-out-pure-rng-loot-sucks-years-ago/
19. https://www.gamer.org/fromsoftwares-next-update-could-save-nightreign/
20. https://www.pcgamer.com/games/action/singleplayer-elden-ring-nightreign-is-no-longer-hell-to-play-but-its-still-a-compromised-game-of-30-minute-boss-runbacks
21. https://www.pcgamer.com/games/rpg/fromsoftwares-clunky-ui-and-coy-descriptions-are-keeping-me-from-truly-loving-elden-ring-nightreign/

---
tags: [research, combat]
created: 2026-12-31
---
# Nightreign Mechanics - Combat

Mechanics only. Labels: **C** confirmed (official, wiki or measured), **R** reported (one guide, player or search summary), **NF** not found. Numbers in brackets are sources. Frame counts are as printed; the wiki gives no frame rate (30 fps likely). Timing basics are in [[Research - Feel and Design]].

## How it feels and why
- It is Elden Ring's combat with faster legs: sprint hard, jump walls, never take fall damage [1][3] (C).
- The weapon is found and swapped; the **character** is the fixed identity. Most of that identity sits in one passive, one skill and one ultimate that change what you *do*, not how big your numbers are [4]-[13].
- Most bodies share one roll. Where a roll differs, it is a deliberate trade tied to the kit [4][5][8] (C).
- Skills add movement, setup or team timing: grapple, mark, replay, summon, transform.
- Team play is built into hits: downed allies are revived by attacking them, and several ultimates help with that [2][14] (C).

## Comparison
Code paths are under `src/`.

| Mechanic | Nightreign | Belltide now | Verdict |
|---|---|---|---|
| Standard roll | 13 invincible, 7 recovery [4] (C). Stamina cost NF | 17 stamina; invincible 0.44 s (Ranger 0.40 s). `Shared/Data.luau:22`, `Hero.luau:1234-1259` | Same idea |
| Roll by character | Duchess: short dash 10/0, then second 11/6, 75% cheaper [4]. Guardian: short dash, 10 [5]. Executor with cursed sword: 8 [8] (C). Backstep protection only for Duchess [15] (R) | Four looks, distances and rests; protection nearly identical. `Shared/Moves.luau:14-37` | Partly |
| Perfect dodge | No general reward found (NF) | 0.26 s window gives ultimate and mana; Blade +35 stamina. `Hero.luau:494-520,1259` | Belltide extra |
| Sprint, surge | Surge is much faster and costs much stamina [1][3] (C). Start and end rules NF | Speed builds from 23.5 to 31, not while locked on; stamina only in fights. `Data.luau:19`, `Client.client.luau:1062,1076` | Different |
| Wall jump, climb, falls | Jump, kick off a wall, grab the ledge [1]; no fall damage, pits kill [3] (C) | Ledge climb with one kick per jump, no cliffs; no fall damage code seen. `Climb.luau:1-3` | Same |
| Wind lifts, hawk | Spiritstreams launch you up; hawk trees fly you across and let you drop onto foes [1] (C) | Wind stones: `Client.client.luau:1134-1150`. No hawk seen | Lift same, hawk missing |
| Light, heavy, charged | Elden Ring set [3]; changes NF | Combo, heavy, hold to charge 0.75 s. `Hero.luau:867-1060` | Same |
| Jump, roll, run, crouch attacks | Elden Ring set; crouch differences NF | Jump, roll, run, plunge exist; crouch missing. `Hero.luau:891,989`, `Data.luau:36-40` | Crouch missing |
| Two-handing, dual wield | Elden Ring base; changes NF | Neither found | Missing |
| Weapon skills | Each found weapon rolls a compatible skill and a passive; staves and seals have fixed light and random heavy spells [3] (C) | One art per weapon type, costs mana. `Hero.luau:1063-1143`, `Arts.luau` | Different |
| Guard, guard counter | Base: heavy right after a block [16] (C, not reopened). Guardian's is faster and chargeable [5] | Counter window 1.1 s, heavy ×1.45. `Hero.luau:548,1001` | Same |
| Parry | Skill or character based; Executor's deflect is not a parry [8] (C) | Guard pressed under 0.3 s before impact parries, with any weapon. `Hero.luau:522-540` | Different |
| Stance, critical | Break exposes a critical; charged, jump heavies and counters build it [16] (C). Duration NF | Big foes open 4 s; next heavy ×4.2. `Foes.luau:388-396`, `Hero.luau:664` | Same |
| Hit stop and reactions | Nightreign values NF | Per weapon 0.016-0.21 s, shake, rumble, flash. `Shared/Weight.luau:10-29`, `Blow.luau:60-91` | Cannot compare |
| Camera | Lock-on; complaints below (R). FOV, distance NF | Lock-on and sprint pull-back. `Client.client.luau:154,1299` | Similar |
| Sound | Purple lightning cue before grabs [13] (C) | One colour and sound per attack kind. `Data.luau:28-32` | Same idea |

## Characters: what is different in the hands
All from wiki character pages (C) unless marked.

| Nightfarer | Passive, skill, ultimate | What the player gets |
|---|---|---|
| Wylder [6] | Survives one lethal hit. **Grapple** (10 s): pull small foes or yank yourself, then leap. **Blast stake**: invincible, charge for more; midair recoil is a second jump. | The mobile all-rounder who is forgiven one mistake. |
| Guardian [5] | Guard then dodge plants a far stronger 180-degree block, but you only walk. **Whirlwind** (13 s) pulls foes in. **Dive**: invincible, revives allies, then a damage-immunity zone. | Anchor and rescuer. |
| Ironeye [7] | Better loot for the team. **Marking** (10 s): invincible dash that tags a weak point (+10% damage from all; break it to stagger). **Giant arrow**: pierces cover, can revive. | Archer who steps in to set up everyone's burst. |
| Duchess [4] | Double dodge, cheap. **Restage** (12 s): replays the last 3 s of hits at 50%. **Finale**: 15 s invisibility, foes drop her allies. | Fast dancer; timing after the team's burst is the skill. |
| Raider [9] | **Retaliate**: brace with hyperarmor, cannot die during it, stronger after taking damage. **Stone pillar**: damage buff zone, climbable, blocks arrows. | Wants to be hit, then answers; builds terrain. |
| Recluse [10] | Elemental hits leave residue. **Cocktail**: collect three to cast a spell chosen by the mix. **Soul song**: brands foes so team hits restore HP and FP. | A recipe caster who keeps moving to harvest. |
| Executor [8] | Buff after recovering from an ailment. **Toggle to cursed sword** (no cooldown): walk only, short dodge, timed guard deflects; three deflects empower it. **Beast form**: new moveset, 15 s. | Stand and deflect; a risky stance you choose. |
| Revenant [11] | Damaged foes rise as helpers. **Summon** one of three (fast, sturdy, immobile), placed on your target. **Deathless**: 15 s nobody drops below 1 HP; revives. | Commander and team safety net. |
| Scholar, DLC [12] | Carries and levels consumables. **Scan** foes, then buff self or weaken them. **Thread** enemies to share damage, allies to share healing. | Preparation and information. |
| Undertaker, DLC [13] | Free ultimate after an ally's ultimate or a dodged grab. **Trance** (14 s): armor, damage, free running, shorter dodge. **Flying strike** to the target. | Aggressive brawler who chains off the team. |

Belltide (`Data.luau:46-57`, `Hero.luau:1329-1490`): Blade dash cut and leap slam; Bastion ward and bell drop; Oracle heal and comets; Ranger fan shot and arrow rain. All are press-once, and all four ultimates are area damage. Passives are mostly flat or automatic. No mode, resource, mark or ally-timing mechanic.

## Status effects and weaknesses
- Elden Ring statuses carry over; buildup needed rises with each proc on bosses [17] (R).
- Most Nightlords are weak to a damage type (holy, lightning, fire); only a few to a status (poison, madness, sleep) [17] (R).
- Belltide has burn, frost and blood gauges (`Foes.luau:238,333-357`).

## What players like and dislike
All R, from search summaries of reviews, not full pages.
- Like: combat is the core and feels as good as or better than Elden Ring; swapping found weapons; bow free aim [18].
- Dislike: lock-on picks the wrong target in crowds; camera struggles with huge or flying bosses [18]. Wider complaints are in [[Research - Feel and Design]] section 5.

## Not found
Standard and backstep stamina costs; surge and sprint rules; wall-jump numbers; per-character roll for the other seven; startup frames; hit stop, reaction and camera values; Nightreign-only changes to crouch, dual wield and two-handing; measured combat sound.

## Sources
1. https://en.bandainamcoent.eu/elden-ring/news/elden-ring-nightreign-gameplay-guide
2. https://en.bandainamcoent.eu/elden-ring/news/elden-ring-nightreign-the-official-starter-guide
3. https://eldenring.wiki.gg/wiki/Nightreign:Game
4. https://eldenring.wiki.gg/wiki/Nightreign:Duchess
5. https://eldenring.wiki.gg/wiki/Nightreign:Guardian
6. https://eldenring.wiki.gg/wiki/Nightreign:Wylder
7. https://eldenring.wiki.gg/wiki/Nightreign:Ironeye
8. https://eldenring.wiki.gg/wiki/Nightreign:Executor
9. https://eldenring.wiki.gg/wiki/Nightreign:Raider
10. https://eldenring.wiki.gg/wiki/Nightreign:Recluse
11. https://eldenring.wiki.gg/wiki/Nightreign:Revenant
12. https://eldenring.wiki.gg/wiki/Nightreign:Scholar (last 7% unread)
13. https://eldenring.wiki.gg/wiki/Nightreign:Undertaker
14. https://eldenring.wiki.gg/wiki/Nightreign:Nightfarers
15. https://eldenringnightreign.wiki.fextralife.com/Magnificent_Pose (search summary)
16. https://www.bandainamcoent.com/news/elden-ring-introduction-part-4-combat-guide (via the research note)
17. https://www.pcgamer.com/games/rpg/elden-ring-nightreign-players-have-made-the-mother-of-all-charts-listing-every-boss-and-all-their-resistances-and-weaknesses (search summary)
18. https://gameluster.com/elden-ring-nightreign-review-dropping-into-limveld/ and https://www.espn.co.uk/gaming/story/_/id/45348683/elden-ring-nightreign-review (search summaries)

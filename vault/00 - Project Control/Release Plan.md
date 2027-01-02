---
updated: 2027-01-01
---
# Release Plan
This is the order of work until the game comes out. It replaces the order in [[Roadmap]] and [[Next Build Plan]].

**Where it comes from:** the owner's Nightreign catalog (kept privately in `reference-local/nightreign`, never in the repository) set beside an inventory of our code made on 2027-01-01. The inventory read the code and played nothing.

**Aim, in the owner's words:** as much in the game as Nightreign has, published as soon as possible. Their rules take what works and our names, looks, stories and numbers stay our own.

## Focus now: one good quarter of an hour
The owner asked on 2027-01-01 what matters most and left the choice to the manager. Until this is done, nothing else from the list is started.
1. The new hub, ordered by the owner on 2027-01-01: [[New Hub]]. Straight to the finished quality, no grey versions or sketches. The new entrance stays and moves into it.
2. Daylight and ground of the whole island. What is begun gets finished first, and the rest comes after the hub.
3. The town, rebuilt to the final quality (the manager's pick).
4. Near the town: one sealed cell and one raid, the captain who hunts a player.
5. The Vesper Knight at night, against the boss list in part 4.
6. **Owner** plays it from the Hall to the Vesper Knight and says whether it is fun.

Then the rest of the list, built to that level. Saves and cheating (part 6) come before the game opens; do them when Studio pictures are not possible.

## How each part is done
1. Before: read [[Lessons]], the owner's open answers on the review board, and the skill that fits (`roblox-dev` for saving, safety, speed and screens; `improve-loop` for looks).
2. Look in the catalog how the mechanic works, and what can be read about why it is good.
3. Build on what exists. Prefer one table in `Data` or `Arms` over a new system.
4. One play check that the part works, `tools/check_code.js`, commit, save the place.
5. Put it on the board: before and after, what is weak. Go on with the next part without waiting, unless it says **owner**.
6. Something learned goes into [[Lessons]] the same day.

Models: no creature without a drawing the owner said yes to. Places and props follow the sheets. No bell on new things unless it is needed.

## What we have and what is missing

| Area | Nightreign | Belltide | For the release |
|---|---|---|---|
| Characters | 10 | 4, with three own abilities each | keep 4 |
| Weapons | 390 in 33 classes | 41 in 11 families, 26 arts | keep; more marks and arts later |
| Run-long powers | 56 | 7, and 4 from the islands | about 24 |
| Carried items | about 100 | 10 | about 16 |
| Kinds of places with their own reward | 12 | about 6 clear ones | 11 |
| World events | 14, most with a win and a loss | 5 optional rites, no raids | 5 rites and 5 raids |
| Island changes | 4 on the base map | 4 | keep |
| Night guardians | 30 or more | 4, two for each night | 4 finished, more with drawings |
| Final bosses | 10, eight with a harder form | 2 | 2 finished, third is the dragon |
| Regular foes | about 190 rows | 6 in use, 9 captains | 10 in use |
| Ailments on the player | yes | none found | 3 |
| Rarity needs a level | yes | no | yes |
| Music for day, evening and night | yes | one set, none in the Hall | yes |
| Kept between runs | relics, outfits, stories | chimes, dyes, keepsakes, stories | keep |
| Harder modes | 5 depths | 5 tides | keep |

We do not chase the count of weapons and bosses for the release. What makes runs differ is places, raids and powers, and those can be built from what we have.

## The order

### 1. First impression
- [x] Hall entrance: arch, leaves, posts, ground, path. Waits for the owner's look.
- [x] Daylight and ground colours of the whole island.
- [ ] One area of the island rebuilt to the final quality. **Owner** picks from pictures before the building starts.
- [ ] The rest of the island to that level, area by area: ground that is never empty, clear paths, something to walk towards from every spot, at least three heights.
- [ ] Hall music.

### 2. Every place is a reason to go there
Each kind gets its own shape seen from far away, its own map sign and one clear reward.
- [ ] **Sealed cells.** Opened with a key found in chests and at merchants. One captain in a closed ring. Reward: a run-long power or many tolls. Uses the captains we have.
- [ ] **Mines.** Short tunnel, upgrade stones at the end. Stones raise a weapon at an anvil. Anvils in the town on every island, not only on the Ember one.
- [ ] **Great chapels.** The map shows an element. A captain inside, the reward carries that element.
- [ ] **Ruins.** Chests of the element the map shows.
- [ ] **Forts.** Beating the captain marks hidden treasure on the map for the team.
- [ ] **Castle.** One strong foe on the roof and one in the cellar, best loot of the day.
- [ ] **Wind roads.** Four to six fixed glides across the island, so a team can cross it before the ring closes.

### 3. Runs that differ
- [ ] **Raids.** One or two a run, never more than one at a time, with a banner, a sound and a map mark. Each has a prize for the whole run and a price for losing:
  - a captain hunts one player across the island until one of them falls
  - a swarm steals tolls and levels; find its source to get them back
  - a curse takes part of everyone's health; pay a stranger or beat them
  - half the flasks are gone until three marked foes are beaten
  - something falls from the sky and a strong foe stands in the crater
- [ ] **Second guardian.** Sometimes the night sends another one, after a full heal.
- [ ] **Run-long powers** from 7 to about 24. Most change what the player does (after a dodge, a parry, a critical, a flask), few are plain percent.
- [ ] Six more items to carry, among them cures for the ailments below.
- [ ] Rarity needs a level: fine 3, rare 7, legendary 10. Show it on the weapon.
- [ ] Loot and merchants lean a little towards the weakness of the final boss.

### 4. Bosses
- [ ] The players know the final boss before the run starts, with its weakness.
- [ ] The weakness does something visible: the boss staggers, loses a power or drops its guard for a while. Not only more damage.
- [ ] Each boss passes this list: every attack has its own sign; held blows punish an early dodge; a special announces itself with one light and one sound; the sky or the arena changes with the second half; one clear sign says "now you can hit".
- [ ] Order: Vesper Knight, the two finals, Gale Widow, Bellringer, Pale Prior.
- [ ] Three ailments foes can put on players: poison, frost, burn. Gauge on screen, cure in the bag.
- [ ] The dragon as third final. **Owner:** drawing.

### 5. Foes
- The Drowned Husk stays as it is. The owner said no to the new model on 2027-01-01; it is not used.
- [ ] Mourner, Walker, Warden modelled from drawings, and one new kind. **Owner:** drawings.
- [ ] Camps get a mix that plays together: one in front, one at range, one that helps the others.

### 6. Safe to open
Does not wait for the end. These go first whenever Studio pictures are not possible.
- [x] Saves: session lock, save every minute.
- [ ] Keep the run's rewards if the server closes: built, cannot be tried in Studio. Try on a real server.
- [x] The server checks movement speed, leaps and hovering. Walking through walls is not checked.
- [x] In the test zone normal players wake ordinary foes only. Bosses and switched-off foes answer testers.
- [x] Store items without a product are hidden instead of "coming soon".
- [x] The Blood Pact gives a relic, a weapon and 200 tolls.
- [ ] Steady frame rate in a crowd, also on a phone.

### 7. Sound
- [ ] Day, evening and night version of the island music, so the hour is heard.
- [ ] Blows, steps and boss signs: two or three candidates each, **owner** picks by ear.

### 7b. All other screens
Ordered by the owner on 2027-01-02: "a nice polished UI like these AAA games for the rest of the UIs in the game", as good as the ability and flask HUD, which they like and which sets the style. It is the last thing that gets built, just before the last check.
- [ ] One screen finished first and shown on the board. The rest follows its style after the **owner** says yes.
- [ ] Start screens, character choice, bag and equipment, map, shop, talking, settings, team, results after a run, messages and banners.
- [ ] One set of fonts, colours, frames, icons, sounds and movements for all of them. Our own art.
- [ ] Readable and usable with mouse, gamepad and thumb on a phone.

### 8. The last check
- [ ] A whole run at normal difficulty, alone.
- [ ] A whole run with two or three people. **Owner** and friends.
- [ ] Phone and gamepad on real devices. **Owner.**
- [ ] First ten minutes of a new player, watched without help.
- [ ] Bug hunt, icon, pictures and text for the game page.
- [ ] **Owner publishes.**

## When to open it
The release needs part 1, part 2, three raids, the powers, the first three bosses of part 4, part 6, part 7b and part 8. What is left comes as updates: players get something new every time.

## After the release
More guardians and finals, a harder form of each final, a fifth and sixth character, two weapons at once, outfits, a second island.

## Not confirmed
- How many players fit on a server. It is a setting of the place. Three is the plan.
- Whether every ruin holds a chest.
- Saving was never tried in Studio, because Studio may not reach the saves.

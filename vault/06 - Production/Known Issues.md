---
updated: 2027-01-01
---
# Known Issues
Worst first. Evidence in [[Audit v7]].

1. **Boss fights are far too long with light hits.** By estimate 235 to 510 light hits, solo, **not counting heavies, crits or stance breaks**. Earlier the complaint was the opposite. Measure real fight times before touching numbers. **Tried 2027-01-01 with a scripted player:** four fights of 285 to 420 s, none won. He has about 17,000 health against one player on the first night, a light sword blow does about 60 (level 6, rare sword). 2.5 to 4 minutes would need 70 to 115 harm a second; the script managed 7 to 27. It lands far fewer blows than a person, so this does not prove he is too strong. Numbers not changed.
2. **Night-two bosses may be harder than the final.** Per hit they need nearly as many, at a lower level. Check the curve.
3. **A roll out of an attack** now waits until the blade is through. Built, not tested in Play.
4. **Lock-on switching** works by wheel; stick and swipe are built but not tried on a real device.
5. (fixed 2026-12-31: lost jump presses)
6. **Delayed ground attacks had no sound of their own** (rain, line, chains). Added 2026-12-31, still to be heard by a person.
7. **The ring effect is used for too many things** (level up, entrances), so it means nothing. Gone from enemy slams and the perfect dodge since 2026-12-31.
8. **Sea theme** across data, code and art. See [[Creature Rules]].
9. **Hall:** glowing cube lamps, unreadable title text, dark mass with no outline, 12 beds in the saved place (all but one removed when the game starts).
10. **Cheating by movement:** the server checks speed (about 1.5 times a sprint), leaps and hovering every second. Walking through walls and standing in a boss's blind spot are not checked. Tighter speed limits would punish players with a bad connection.
11. (fixed 2027-01-01: each visit claims its profile, a second server waits for the first, a retried save counts once, autosave every minute. Tested with a pretend store only: Studio has no access to the real one. Before release: leave and rejoin once on a real server. One rare double remains: a last save that arrived but was answered with an error, while the next server saves within about 7 s. Keeping the last few stamps would close it.)
12. (fixed 2027-01-01: boss plates in the test zone only answer testers, `D.Testers` and the owner)
13. **Very large files:** Hud and Client are over 2,000 lines each.
14. (fixed 2027-01-01: waking inside the Keep's floor; several levels lost for one death)
15. **Revive bars** have never been tried with two players.
- Reward when the server closes in a run: built, never seen working. Studio removes the player before the closing step, so only a real server can show it. Who leaves by themselves gets nothing for that run, as before.
- Other tables keyed weakly by parts or models (`Client`, `React`, `Steps`) may forget entries the way the dream colours did. Not checked.
- Ranger's dash (Thornmark) shows a sword cut and swing sound even with a bow in the hand.
- Bell maul: its dull mouth was set on the model in the place. `Tailor` still makes it glow if the weapon is ever built again.
- The display with the two Gale Widows (`Workspace.Showcase`) stands on the path to the Hall. The camera goes through it when you walk back from the gate.
- Glowing pillars are still used by other effects (`V.pillar`: arrivals, `V.boom` with style ult or arrive, Wild, Dream, Entrance). Rejected on the boss slam, so they should go everywhere, one sample first.
- Falling stars (`V.comet`) come down with a hard pale beam behind them.
- New hub at the lowest phone setting, triangles drawn: round hall 528,000, cliff 375,000, throne room 271,000, library 213,000, dining hall 440,000, cellar 294,000, garden 456,000. The garden and the dining hall are the heaviest: look at them first if a phone is slow. Four characters are about 100,000 of that and the far island about 150,000, because the place does not stream. Ferns cost 640 each. To save first: characters, streaming, ferns. Not seen on a real phone.
- At low graphics settings the haze on the horizon is not drawn (a hard blue line between sea and clouds) and the lantern makes the player's own back much too bright. Both also on the island.
- **Before publishing:** the land of the new hub is written into the place's own terrain. Until the new hub replaces the old one, players would get a bare island far east of today's Hall. Finish the hub or clear that land first.
- New hub: the fallen wall of the dining hall is closed by an invisible wall. Close it with rubble high enough to see why.
- New hub: Rowan's bed, Maren and the training dummies have no place yet. In the walk-in they are left out or hidden.

## Our own mechanics
Things that are ours and not Nightreign's. The rule is to follow Nightreign, so the owner decides which stay. Source: the verdicts in [[Nightreign Mechanics - Combat]].
- **Perfect dodge** pays: ultimate, mana, and breath for the Blade.
- **Sprint gathers pace** from 23.5 to 31, and costs breath only with a foe after you.
- **Every weapon can parry** with a tap of the guard.
- **One art for each kind of weapon, paid in mana**, and mana is earned by hitting. An empty staff is swung like a stick.
- **One colour and one sound for each kind of attack**, always 0.36 s before the blow.
- **Oracle:** the traces are by spell size (Salt, Star) because our staffs have no elements. Five kinds of verse, where Nightreign has many more. Three Salt heal.
- **Missing that Nightreign has:** crouching, two-handing, two weapons at once, the hawk.

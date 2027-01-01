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
10. **Cheating:** movement is trusted from the player's side with loose checks.
11. **Saves:** no session lock seen. Two servers could overwrite each other.
12. **Test zone** lets any player call up bosses.
13. **Very large files:** Hud and Client are over 2,000 lines each.
14. (fixed 2027-01-01: waking inside the Keep's floor; several levels lost for one death)
15. **Revive bars** have never been tried with two players.
- Ranger's dash (Thornmark) shows a sword cut and swing sound even with a bow in the hand.
- Bell maul: its dull mouth was set on the model in the place. `Tailor` still makes it glow if the weapon is ever built again.
- Hall entrance: the ivy on the garden arch is a row of green boulders. It is part of the arch's own model, so it needs a new arch from Blender: flat leaves, hanging strands, dark olive, a quarter of the stone.
- Glowing pillars are still used by other effects (`V.pillar`: arrivals, `V.boom` with style ult or arrive, Wild, Dream, Entrance). Rejected on the boss slam, so they should go everywhere, one sample first.
- Falling stars (`V.comet`) come down with a hard pale beam behind them.

## Our own mechanics
Things that are ours and not Nightreign's. The rule is to follow Nightreign, so the owner decides which stay. Source: the verdicts in [[Nightreign Mechanics - Combat]].
- **Perfect dodge** pays: ultimate, mana, and breath for the Blade.
- **Sprint gathers pace** from 23.5 to 31, and costs breath only with a foe after you.
- **Every weapon can parry** with a tap of the guard.
- **One art for each kind of weapon, paid in mana**, and mana is earned by hitting. An empty staff is swung like a stick.
- **One colour and one sound for each kind of attack**, always 0.36 s before the blow.
- **Oracle:** the traces are by spell size (Salt, Star) because our staffs have no elements. Five kinds of verse, where Nightreign has many more. Three Salt heal.
- **Missing that Nightreign has:** crouching, two-handing, two weapons at once, the hawk.

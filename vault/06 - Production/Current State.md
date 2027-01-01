---
updated: 2026-12-31
---
# Current State

Place "Beltide V7" in Roblox Studio. 76 scripts, about 33,000 lines. Details with file and line: [[Audit v7]].

**Exists:** hall with NPCs, shops, armoury, test zone; four characters, each with a four-part story; island with four variations; seals, climbing, chimes, bounties, relics; six bosses, nine captains, seven regular enemies; stamina, mana, parry, stance breaks, weapon arts; brush-style fight screen.

| Area | Works | Finished |
|---|---|---|
| Hall | yes | **no** |
| Movement | yes | **no**, big cause of the scuffed feel fixed (below), owner has not played it |
| Combat rules | yes | partly |
| Boss readability | partly | **no** |
| VFX | yes | **no**, first fix done |
| Character stories | yes | close |
| World theme | - | **no**, sea theme everywhere |
| Two or three players | not tested | - |
| Phones | partly tested | - |
| A full run at real difficulty, no cheats | not tested | - |

## Changed on 2026-12-31
- Each class has its own walk, roll and backstep everywhere. The server uses the same times. Dodging with no direction now steps back.
- Place saved to Roblox as version 18. Not published.
- Swings no longer draw a ground ring (`Vfx.boom`, style "dust").
- Light, heavy and charged attacks no longer draw the neon crescent. The blade's own trail remains. Arts and skills keep the crescent.
- Other games' character names removed from `Moves.luau` and eight test-zone signs.

## Changed later on 2026-12-31 (saved as version 22, not published)
**Movement**
- Roblox control script was overruling our braking: the body stopped dead and turned round at once while the legs acted out a slow-down. `Stride` now speaks last. Sprint stop about 0.35 s (was under 0.1), a turn back passes through zero.
- Limp fixed: after a hard turn one foot could stay in the air for the whole run (`Gait`). Feet no longer hang about one stud up after a jump on the spot.
- A jump tapped during an attack or up to 0.1 s after a ledge is kept: 7 of 7 and 3 of 3.
- Lock-on moves to the next foe on that side: mouse wheel 6 of 6. Stick flick and thumb swipe use the same code, **not tried on a real pad or phone**.
- A roll waits until the blade is through its hit. **Not tested in Play yet.**

**Vesper Knight**
- No random delays, for any boss. Slam lands 1.50 s after it starts, every time. Circling without dodging is hit 10 of 10, rolling after he commits escapes 10 of 10 (movement driven by a script at real speeds).
- New slam pose (`GreatFall`), stone impact without rings (`cleave`), longer openings, second half always opens with the planted sword, one new quick sweep up close.
- **Nobody has looked at the new pose or impact yet**: the Studio window was minimized. Fight length not timed.

**Sword and hit feel (item 3, started)**
- Blades stay above the floor in every downward blow, for players and foes. 113 blows checked by numbers, sword and Vesper Knight checked in Play.
- A roll pressed during the cut waits for it: 7 of 7 came out, at 0.35 s for the sword.

**First beast (item 4, started)**
- **Bellhound**: four legs, own skeleton and movement (`Shared.Beast`). Circles, bites, rends, leaps from a deep crouch. Hunts in packs of 2 and 3: wanderers, camps, Golden Grove, Old March Wall.
- **Tocsin, Mother of the Pack**: field boss. Bite and rend, leap, a howl that calls two hounds.
- In Play: staggered and killed with the sword, five at once cost no frame time, no script errors. Seen only as drawn poses, not in the game itself. Not fought in a real run yet.

## Next step
1. Read the reviewer on the hound and the blades, fix the one weakest thing.
2. Fight a pack and Tocsin in a real run. Time three Vesper fights.
3. Hit feel still open: look at trails and sparks when Studio shows a picture; ring on the perfect dodge (Known Issue 7); sound for late ground attacks (Known Issue 6).
4. Next enemy: the shield knight (Humanoid), then the long-armed mourner (Undead).
How to see poses without the Studio window: `tools/draw.js`.

## Waiting for the owner
- Sign in `gh` so the project can go on GitHub.
- Play the movement and the Vesper Knight and say how they feel.
- Keep the Studio window open (not minimized) while the work goes on, or nothing can be looked at.

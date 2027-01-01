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

## Next step
1. When Studio shows a picture: stills of all Vesper wind-ups, the `cleave` impact, the sprint stop, sword trails.
2. Test the roll that waits for the blade. Time three Vesper fights.
3. Item 3 (sword feel): numbers in `Weight` are already detailed per weapon; what is missing is a look at trails and sparks.
4. Item 4: first beast. Two-legged animation code cannot move it, it needs its own small one.

## Waiting for the owner
- Sign in `gh` so the project can go on GitHub.
- Play the movement and the Vesper Knight and say how they feel.
- Keep the Studio window open (not minimized) while the work goes on, or nothing can be looked at.

---
updated: 2026-12-31
---
# Current State

Place "Beltide V7" in Roblox Studio. 76 scripts, about 33,000 lines. Details with file and line: [[Audit v7]].

**Exists:** hall with NPCs, shops, armoury, test zone; four characters, each with a four-part story; island with four variations; seals, climbing, chimes, bounties, relics; six bosses, nine captains, seven regular enemies; stamina, mana, parry, stance breaks, weapon arts; brush-style fight screen.

| Area | Works | Finished |
|---|---|---|
| Hall | yes | **no** |
| Movement | yes | **no**, class moves are in, still feels scuffed to the owner |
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

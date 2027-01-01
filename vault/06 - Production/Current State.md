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

**Effects and sound**
- Enemy slams split the ground and throw stone and dust. The white circles are gone. The ring on the perfect dodge is gone too.
- Ground attacks that land late (rain, line, chains) grumble and ring just before they burst. **Nobody has listened to them yet**, only the code path was changed.
- The loading screen could wait up to 60 s for one piece that never came. Now it opens about 2 s after the last progress: 16 to 20 s from the start in Studio.

**New enemies (item 4): four families of six have one**
- **Bellhound** and field boss **Tocsin** (Beast): packs, leap, howl. Paws follow slopes up to 25 degrees. The howl never leaves more than three hounds.
- **Unburied Warden** (Humanoid): tall shield. Blows from the front land on it until it breaks (heavy ones count double). Open from behind and while his own blow falls.
- **Thorn Mourner** (Undead): very long arms, a flat sweep and a claw rake with its own furrows. Dangerous at a distance, safe up close until it opens its arms.
- **Waystone Walker** (Construct): slow and heavy. Blows on the lit crack in its back count 1.6 times, on the front 0.75.
- All of them: seen in the real game, fought and killed or hurt with the sword in the test zone (the Walker was not killed, 24 hits in 20 s), five at once at full speed, no script errors, standing at their places in a real run (Gravewatch, Saltmarsh, Chapel, Old March Wall, Quarry, wanderers).
- Not done: fought in a run without cheats, two players, balance. Reviewed once (2026-12-31): working, not finished. Its four points were then changed: shield blows show as blocked, the Walker glows only at the eyes and back, the Mourner has longer arms, the rake has its own effect. **Not reviewed again.** After the change only these were tried: Warden (6 blocked, 7 full hits), Mourner (all attacks, claws land where the blow hurts), one Walker slam.
- Bodies are made by `Shared.Dress` (people and stones) and `Shared.Beast` (four legs), stored in `Assets.Rigs`. Build them again there after changing those files.

**All six bosses, one sweep (item 5, only measured)**
- Every attack of every boss was called once in the test zone and played, no script errors. Warnings are 0.86 to 1.50 s; follow-up blows in a chain 0.46 to 0.79 s.
- Planted weapons went 7 to 11 studs under the floor. Now they stand at most about 42% of their length in it (5 to 7 studs), 4 frames of about 4000 over the limit. Measured on five bosses, **not seen by eye**.
- No boss other than Vesper has been changed on its own. They share the blade, slam and sound changes.

**Effects at the root (part 1 of the new order, started, not reviewed)**
- Sword trail: only the outer half of the blade, steel coloured, own streak texture, gone in 0.15 s. It was a white sheet from hand to tip.
- Hits: thin sparks along the cut where a solid stick of light was. The flash on the body is much weaker, so armour stays visible.
- The glowing floor circle (V.ring, used about 30 times) is now low dust everywhere. Seen so far: sword blows on a Knight only.

**Real models instead of blocks (owner: "he's making models out of blocks ... I don't want this for my game")**
- Bellhound: first version as a model, **not finished** (see Next step), 42 meshes, no visible blocks (`tools/models/hound.py`). Walks, bites, rends and leaps in Play, two at once at full speed. Seen in one still picture. **Art director has not seen it.** One measurement put a paw 1.06 studs under the floor; cause not checked.
- Tocsin: should get the same body, larger. Not looked at. Her own scarred version is in the script (`scarred`), not exported.
- **Still blocks: Unburied Warden, Thorn Mourner, Waystone Walker.**
- Pieces live in `Assets.Beasts`; `Beast.build` puts them on the joints and turns them by 180 degrees. Old block body: `ServerStorage.BellhoundBlocks`.

## Next step
1. **Bellhound, second round.** The bar is the first Belltide character picture (`reference-local/blender/renders/dq_q.png`, not in git). Next to it the hound falls short: its planes are rough and random where those are clean and planned; the body is one dark tone where that one has a base, a second tone and light edges; the tufts are loose splinters where that one has few large shapes with a clear outline; collar and bell have no trim or buckle. Read the updated `blender-models` skill and use its helpers, drop the random roughness, add a lighter underside and edges on the tufts, and give the collar straps. Then `belltide-art-director` with both pictures, and check the paws on the floor.
2. Tocsin: export the scarred version, upload, `Assets.Beasts.Tocsin`, own rig.
3. Warden: modelled armour, helm, shield and sword over the plain Roblox body. Mourner: a stretched Roblox body with modelled cloak, mask, hair and claws. Walker: a full model. Full modelled bodies are only for beasts, constructs and strange things.
4. Effects: look at the stronger sparks (changed, not seen yet) and the slam, then the rest in the [[Owner Brief]].
5. Dragon, strange night boss, character kits.
Push after review.

## Waiting for the owner
- Play the movement, the Vesper Knight and the new enemies (Bellhound, Warden, Mourner, Walker) and say how they feel. Listen to the late ground attacks.
- Publish the place. Nothing since the start of this job is with the players yet.
- Keep the Studio window open (not minimized) while the work goes on, or nothing can be looked at.

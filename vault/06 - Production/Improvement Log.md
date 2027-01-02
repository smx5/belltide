# Improvement Log
Newest first. One line for each round of the `improve-loop` skill. Nothing goes in without proof.

| Date | Area | Weakest thing | What we tried | Before, after | Kept? |
|---|---|---|---|---|---|
| 2027-01-01 | Bastion's skill | a ward, pressed once | a whirl that drags small foes in, after Nightreign | the whirl first carried him 9 studs away from the foes he had pulled; now he stands | yes, **not seen** |
| 2027-01-01 | Ranger's skill | a press-once volley | a dash that marks a weak spot, after Nightreign | the first version missed most dashes: the server stopped looking before the player arrived there. Now 18 of 18 | yes, **not seen** |
| 2027-01-01 | Vesper fight length | nobody knows it | a scripted player, twice; in a run the night removed the boss before the end, in the test zone the script was too clumsy | no usable time | dropped, a person has to fight him |
| 2027-01-01 | Blade's skill | a press-once dash, like everybody's | a hook that pulls, after Nightreign | distances in Current State | yes, **not seen** |
| 2027-01-01 | Falling in a run | tested for the first time: fell through the world, lost several levels at once | standing room is looked for above the land; one death is counted once | level 3 to 1 with tolls gone, now 3 to 2 and 300 of 300 tolls back; height steady at 186 | yes |
| 2027-01-01 | Sword swing and hit, second try | "looks as if nothing was hit" | streak along the tip's path, falling sparks, dust for heavy blows, jolt in the same frame | only numbers: body moves 36 and 23 degrees in the first frame | **not judged, window minimized** |
| 2026-12-31 | Bellhound body | 44 blocks, 0 meshes | modelled in Blender, 42 meshes | **rejected by the owner**: "it looks like AI slop". Rough random planes, one dark tone, splinters for fur | no, taken out of the game |
| 2026-12-31 | Sword swing and hit | owner: "the VFX effects are so bad". White sheet, white stick, body whited out | thin steel streak, sparks along the cut, weak flash; floor circle replaced by dust | pictures "heavy blow before (white sheet)" and "after, first try" (taken a moment later in the blow) | yes, sparks too faint, not reviewed |
| 2026-12-31 | Planted boss weapons | whole weapon under the floor, down to -11 studs | it stops at 42% of its length | deepest planted -5.1 to -6.8 | yes, not seen by eye |
| 2026-12-31 | Thorn Mourner | blows landed past its claws: rake centre 10.6 studs out, claw 5.3 | longer arms, a flat sweep, rake with a step | rake centre 9.5 (radius 4), claw 7.3 | yes, not reviewed again |
| 2026-12-31 | Shield knight | a blow on the shield looked like a wound | own "blocked" result, no flash or spray | 6 of 13 blows came back as blocked | yes, not seen in a picture |
| 2026-12-31 | Enemy slams | two thin white circles around the player | split ground, stone, low dust to the edge of the hit | pictures "enemy slam before" and "after" | yes, owner has not seen it |
| 2026-12-31 | Loading | one missing piece held the door for up to 60 s | it opens 2 s after the last progress | now 16 to 20 s | yes |
| 2026-12-31 | Shield knight | the shield blocked 0 blows in a fight, he was always mid-attack | it covers him until his own blow falls | light blows: 5 blocked of 11, 1 break; heavy: 8 of 18, 2 breaks | yes |
| 2026-12-31 | Sword and hit feel | every blow from above went 3 to 6 studs through the floor, the weapon vanished as it hit | the wrist now keeps the blade on the ground (`bear` in `Rig`) | sword 14 live blows: lowest was -3.4, now -0.3. Vesper Knight: whole blow under the floor, now 3 to 15 frames between moves | yes, owner has not played it |
| 2026-12-31 | Vesper slam pose | the sword pointed at the player instead of far behind | arm angles found by trying 256 and measuring | pictures in `Pictures/` | yes, owner has not seen it |
| 2026-12-31 | Sword swings | a ring on the ground and a fake neon slash | removed both, the blade's own trail stays | ring count on a swing: now 0, real slams still 2 | yes |
| 2026-12-31 | Class movement | four classes moved the same | own walk, roll, backstep, server times matched | over 200 dodges, no snapping back | yes, owner has not played it |

## How we work
| Date | What went wrong | What changed |
|---|---|---|
| 2026-12-31 | The owner rejected the Blender Bellhound as AI slop: no drawing came first, and the manager chat praised it | No model without a model sheet, and the owner sees a picture before it enters the game |
| 2026-12-31 | The good modelling work of the first Belltide chat was not being used | Its scripts and pictures are in `reference-local/`, the method is in `blender-models` |
| 2026-12-31 | New creatures were built from blocks: the Blender tools did not answer and nobody tried running Blender in the background | `blender-models` skill and a tested starter script |
| 2026-12-31 | Studio was minimized, so nothing could be looked at and a wrong pose was called done | `tools/draw.js` draws the real poses from numbers, without the Studio window |
| 2026-12-31 | Lessons from earlier chats never reached the builder | collected into one page in the Reference Library |
| 2026-12-31 | The builder built for a while with no research | one question is researched before or beside each area |
| 2027-01-01 | Blows at night: sparks could not be seen, heavy streak was a sheet of glass, boss slams left a white pillar in the sky, the bell maul's mouth outshone the fight | The art director said no to all three from frames. Sparks longer, orange, started in front of the armour; a blow from above throws them to both sides; streak is one edge, gone in 0.15 s; no streak on a giant's downward slam; the bell's mouth is dull bronze. Pictures `blows-2027-01-01-after`, `boss-slam-2027-01-01-after` |
| 2027-01-01 | The ring round a night fight was a row of blue slabs with glowing bars on top | One picture of cold mist of our own on 44 beams (`veil` in `tools/fx_textures.py`), joined without gaps, drifting. Pictures `arena-night-2027-01-01` |
| 2027-01-01 | Found on the way: a Beam reads its picture turned by 90 degrees, so the sword streak had hard edges since it was made | Both pictures turned in the tool, with a line that says so |
| 2027-01-01 | Hall: 25 lamps were bare glowing boxes | Iron cups with the game's own flame. Pictures `hall-door-2027-01-01` |
| 2027-01-01 | Hall: green sky, pink band on the horizon, a moonbeam of glass boxes, the table fire washing the floor and Old Tobb white | Clock past sunset, darker air, one soft beam, weaker fire. Pictures `hall-inside-2027-01-01`, `hall-door-2027-01-01` |
| 2027-01-01 | Island by day was nearly black: low sun, weak sky light and very dark ground colours together | Ground colours about 1.5 times lighter, sun one hour higher, lighter shade. Pictures `day-1-high` to `day-7-dreams` |
| 2027-01-01 | A grey hub was built and walked while the order had already changed to "final product only" | Look at new commits and the board before each new step, not only at the start. Layout and walk times kept as the base |
| 2027-01-01 | Round hall of the new hub: first version had every stone outlined, a thin plate for a table, a pale floor, and a tree that looked broken in two | Art director, two rounds: plain wall with bricks only in patches, one heavy slab, darker floor, one trunk from floor to sky. Pictures `round-hall-1` to `round-hall-3`. Lesson used: "many tiny parts", "hostile visual review", `blender-models` |
| 2027-01-01 | Round hall again after the review: dark squares in every passage, holes over the arches, no people | The stones were inside out, fixed where stones are made. Small bell, four characters and a fire in each passage added. Pictures `round-hall-5`. Lesson used: `improve-loop`, one weakest thing at a time |
| 2027-01-02 | Cliff: bright striped band on the horizon, knee-high grass over the roots, leaves that were square tiles, the dream bridge hanging in the sky | Haze takes the grey of the sky, bare ground in a ring of 40, one modelled leaf, bridge hidden from the hub. Pictures `hub-cliff-1` to `-4`. Lesson used: "a thing must do what its name says" |
| 2027-01-02 | Torn wall was a neat staircase, the small bell looked like yellow plastic | Every second row bitten back or hanging over, loose blocks on the edge; dark bronze with green and one bright rim. Art director's order of three. Lesson used: `improve-loop`, `blender-models` |
| 2027-01-02 | Library: new room | Wood instead of stone, own roof, gallery, one round window. Built in one model round because the layout was written down first. Pictures `hub-library-1` to `-5`. Lesson used: "build a kit of bays", `blender-models` |
| 2027-01-02 | Library after the art director's yes: rug and picture looked like pixel art, rings too small, orange everywhere, light between the boards | Both redrawn from a few flat shapes, rings 1.7 times bigger and 6 lower, warm light only at the desks and the pictures, boards closed. Fallen column in the throne room turned so its pale end faces away. Lesson used: art director's "one thing first", `blender-models` |
| 2027-01-02 | A run could start with nobody ready, when the last one stepped back while the island was still changing | Counted again after the change (`Run.loop`). Found by the reviewer. Not tried with two players |
| 2027-01-02 | Cellar: the bottled dreams looked like modern light bulbs, then like flat stickers | Real bottle outlines, clear glass outside, glowing liquid inside filled to two thirds, a few empty ones. Lesson used: "a thing must do what its name says", `blender-models` |

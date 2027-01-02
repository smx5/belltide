---
updated: 2027-01-01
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

**Models: stopped by the owner**
- The modelled Bellhound was **rejected** ("it looks like AI slop"). Do not finish it and build nothing from it. It lies in `ServerStorage.Rejected`, its script is `tools/models/hound.py`, both only as an example of what not to do.
- Bellhound and Tocsin are out of every spawn list (`D.Off` in Data). Husks stand in their places; Tocsin is no longer a field boss. Code and attacks are kept.
- Warden, Mourner and Walker (block versions) are switched off the same way, also in the book of enemies. Checked in the lists, **not in Play**.
- **No sheet, no model:** see the `blender-models` skill. New creatures wait for their sheets from the main chat.

## Changed on 2027-01-01 (not published)
**Hit and swing, second try: built, NOT SEEN.** The Studio window is minimized, so no picture could be taken. Do not call it good.
- Swing: one curved streak along the path of the tip (`Ribbon`), three layers, wider and warmer for heavy blows. Replaces the two trails (the Gale look keeps its own).
- Armour: hard flash for about 0.05 s, 10 (light) or 20 (heavy) sparks that fall and bounce (`Grit`). Anything else: dark drops in the colour of its body.
- Heavy only: dust at the front foot and under the victim. Own pictures, made by `tools/fx_textures.py`.
- Measured on a Knight on the island: the body moves in the same frame as the sparks, 36 degrees for a heavy blow, 23 for a light one. Bend of armoured foes raised.

**Falling, as in Nightreign (numbers are our guess)**
- Tolls stay where you fell, with a small light and a mark. Fetched again: 300 of 300. Falling again loses the old pile. Foes do not steal them (Nightreign's may).
- Every fall adds a bar to strike away, three at most; one fades every 90 s, a bell clears them. Counting and fading checked, **striking a friend with more bars not tried: needs two players.**
- Two old bugs found and fixed: whoever woke at the island's middle was put inside the Keep's floor and fell out of the world again and again; and one death cost several levels, because it was counted again in every frame until the new body came.

**Boss weakness**
- Vesper and Leviathan: storm. Bellringer and Widow: frost. Prior: blood. Regent: ember. A blade with it does 1.25 times the harm, and fills or burns twice as fast (`D.Weak`).
- Shown in the book of enemies and at the round table. A merchant's weapon carries the last boss's weakness six times in ten.
- Measured on Vesper: 43 to 47 a light blow with storm, 33 to 36 without. The other five only by the same code.

**Blade's kit, first part** (switch: `D.NewKit`): lives through one deadly blow, once between wayside bells. Checked: 1 health, a knight's blow, 28 health, the next blow fells him. The charged blast is not built.
- **Gravehook** replaces Tidecutter (10 s): a small foe or a knight is pulled to his feet, a big one, a boss or a wall pulls him there, a miss is ready again in 2 s. Measured: husk 25 to 6 studs, knight 22 to 6, Brute 18 to 7, Vesper Knight 40 to 9, a wall 41 to 4. Uses the old throw pose and chain. Reviewed, six points fixed, then husk, knight, Brute and open ground tried again. **Not seen by anybody.** Not tried: edges, water, targets on a height (he stops at the foot), two players, the two relics that change it.

**Ranger's kit, first part** (same switch): **Thornmark** replaces Fan Volley (10 s). He dashes through a foe untouched and marks it for 10 s, everyone hurts it 12% more, and enough harm breaks the mark so that it staggers (5% of a boss's health, 8% of an elite's, 15% of others: our guess). Measured: 18 of 18 dashes marked a husk, knight or Brute; a knight's mark broke after four light blows. Reviewed, six points fixed: a second mark does not undo what the first has done, a boss broken this way cannot be broken so again for 20 s, a dash that marks nobody is ready again in 2 s. On the Vesper Knight (23,800 health, strong test sword) it broke once in the first 10 s, then not before the rest was over. **Not seen by anybody.** Not tried: two players, the two relics, a wall in the way. With a bow in hand he still uses the sword dash and its sound.

**Bastion's kit, first part** (same switch): **Millstone** replaces Bulwark (13 s). He stands and turns three times, small foes within 24 studs are dragged to him and take all three blows, big ones stay where they are. Measured: two husks and a knight from 14 to 17 studs to under 6, Brute at 23 untouched. His protection of allies is gone with Bulwark until the new ultimate is built. **Not seen by anybody.** Not tried: two players, the two relics, edges. Still to build: the strong guard stance, the dive that raises allies.

**Reviewed** (code only), eight points fixed: a twin blade's streak could stay in the air, a failed waking charged again, lost tolls were still marked on the last day, and others. After the fixes checked again: waking, fetching, no streak left after three weapons, eight knights at 60 frames a second (**window minimized, so nothing was drawn: not a real speed test**). Not tried: two players, the last day with tolls lying out.

**Checked:** a run starts; the book of enemies opens and lists the six bosses only.

## Night of 2027-01-01: blows, ground slam, light (saved as version 64, not published)
- Blows judged frame by frame in a night fight. Art director: heavy blow, boss slam, ring and the inside of the hall are good enough to show. The light blow got brighter orange sparks after that verdict and has not been judged again.
- The sword streak's picture had been lying across since it was made (a Beam reads it turned by 90 degrees). Now one soft edge, gone in 0.15 s.
- Boss slams no longer leave a white pillar. The bell maul's mouth is dull bronze.
- The ring round a night fight is a veil of cold mist. Measured closed at radius 500, 300, 190 and 123.
- Hall: flames in iron cups instead of 25 glowing boxes, night sky without green, soft moonbeam, weaker table fire. The moonbeam was dimmed once more at the end: not looked at since.
- Ranger's miss costs 5 s (measured), Bastion's Millstone: moved 0.0 and pulled the foes (measured).
- Not seen by anybody yet: the looks of hook, mark and whirl. Nobody has tested with two players.

## Character kits (2027-01-01, saved as version 77, not published)
All four heroes have the new kit. Old ones: `D.NewKit` in `Data.luau`. What they do follows [[Nightreign Mechanics - Combat]], every number is our guess.
- **Blade, Last Toll:** a blast from the open hand, untouchable meanwhile. Same foe: 180 on a tap, 317 held for 1.2 s. In the air he hangs, then is thrown up again (11 studs).
- **Bastion, Bellfall:** leaps and comes down, raises the fallen near him, 6 s of ground where nothing hurts. Measured: two blows stopped, no wound until after it ended.
- **Ranger, The Long Thorn:** one great arrow. Through a wall: 374, where a normal arrow did 0. Raises the fallen it passes.
- **Oracle, Gathered Verse:** spells leave a trace on a foe (Salt from small, Star from great, or the weapon's element). Take three, then sing. 3 Salt mend, 2 Salt + Star a ring of water (172), 2 Star + Salt five stars (230), 3 Star one great star (237), with an element a burst that fills foes with it (156 storm, 360 frost). Small lights circle the Oracle and the foe instead of a new bar on screen.
- **Oracle, Drowned Song:** brands foes, every blow on them gives health and mana back.
- **Bastion, planted guard:** guard, then dodge. Plain block 14 health and 18 breath, planted 0 and 6 (heavy blow 31 and 40 against 6 and 14). He only walks. A dodge from it is a short step of 9 studs.
- **One roll for all four:** 18.0 to 18.6 studs forward, 11.5 to 11.7 back (measured). Only the pose is their own.
- Not tested: raising the fallen and anything else with two players, swapping between two weapons after the last fix (picking up was), controller, the relics that change these powers.
- Pictures: `ults-2027-01-01.jpg`, `oracle-verses-2027-01-01.jpg`. The art director has not seen them.

## Next step

**Order after the owner's review (passed on by the manager chat, 2027-01-01). This comes before the numbered list below.**
1. Done: five pictures of the island by day in `reference-local/review/` (`island-1-high` to `island-5-quarry`).
2. Hall entrance: rebuilt in Blender (`tools/models/gate.py`): broken gate, ivy, fire baskets, path. In the game, walked through once. Waits for the owner's look. The old pieces are in `ServerStorage.HallEntranceOld`.
3. Comes after the new hub. First area of the island to rework: **Harrow** (`island-3-harrow.jpg`). It is small, players land near it and the Keep stands behind it. Weak today: empty meadow, box houses in a ring, no street.
4. Husk: the owner said no to the new model. The old one stays, untouched.
5. The order now: "Focus now" in [[Release Plan]]. Daylight and ground: built (see 7). **[[New Hub]] step 2: the first finished view (round hall, seen from where players appear) is built and waits for the owner's yes on the board.** It is kept in `ServerStorage.HubRooms`, out of the running game; to look at it in Play, move that folder to `workspace` and go to x 1600, y 63, z 5236. Kit `ServerStorage.RoundKit`, made by `tools/models/hub_round.py`. Seen in Play, walked from the spawn past the torn wall in 16 s, 60 frames a second on this computer. Not seen on a phone. The small bell stands in the west and the four characters in the east, but nobody can be spoken to and the bell does not ring. They come from `D.Hub.heroes`, only when the folder is in `workspace`. Still a backdrop: the throne room (bare dark sides) and the five other passages (closed doors). No spawn, table menu or music there yet.  **The owner agreed with the look on 2027-01-01** (told by the manager chat): fix three things, then build the other rooms in this style without stopping between them. **Play in Studio now starts in the round hall** so the owner can walk it. Switch: `D.Hub.walk` in `Data`, false brings today's Hall back; it only works in Studio, never for players. Invisible walls close the way north before the gold tree. To start a run while it is on: debug menu (P). **Stopped here, next:** **the nine changes at the end of [[New Hub]], together with these:** (1) the darker floor with soot and dirt is baked and uploaded (`hub_round.glb` in the upload folder), but not in the place: replace `RoundKit`, build, look; (2) same pictures as `round-hall-7`, then the board item `hall` and a push (the last commits are only local); (3) before the next room: about 480,000 triangles are drawn here with phone settings, too many. Find out what they are and halve it, every room copies this one; (4) throne room, north cliff with the new start of a run, music, and on in the order of [[New Hub]]. Done: stains, torn banners, fallen blocks, softer grass, a loft behind the upper arches. Art director: yes for the board, only the floor was still too clean. Walked again in 16.5 s. With phone settings the look holds; no real phone was tried. The layout is proven by walking and no grey version is shown to anyone. Base: `src/storage/Hub.luau`; its land is already in the place at x 1600, z 5200.
7. Island by day (2027-01-01): higher sun, lighter shade, ground colours in `D.Realm.Calm` and in each dream's `look`; the evening a little lighter. Trees and rocks give a dream's colour back when it ends. Three houses in Harrow got their missing roofs. Pictures `day-1-high` to `day-7-dreams`. Seen in Play: calm by day, evening, night, drowned, red and burning dream at Harrow. Not seen: snow dream, day 2, a phone.
6. Saves and test zone: done and reviewed (see [[Known Issues]] 10 to 12). Not tried on a real server. Later: weapon that fills the camera in the slam.

Leave alone: sword swing, hits and the flinch (the owner is happy for now). The mist ring: way better than the glass walls, but no new one until the owner has chosen between ideas. No new abilities for now. The review board is fed from here: before each part read the owner's unanswered reviews once.
Read first: the top of [[Owner Brief]], and "No sheet, no model" in the `blender-models` skill. No Bellhound, Tocsin, Warden, Mourner or Walker models.
1. (Husk: rejected 2027-01-01, the old one stays)
2. **Effects.** The wave follows the ground (measured on five hills: typically 0.2 studs off, worst 7 for a moment), droplets are round and teal, reviewed and pushed. The droplets and the wave on a hill were NOT SEEN: the Studio window was minimized.
   Art director YES: storm verse, water ring. Still to judge: held blast, hook, mark, whirl, great arrow.
3. Smoothness: frame time measured in Studio on this computer, 12 foes more on the test ground: 16.7 ms average, longest 20.4, no frame over 33 ms, also with the song and spells. Not measured: phones, a real run, four players, input delay, blends, feet, camera.
Still open: how long the Vesper Knight really takes (a person has to fight him, see [[Known Issues]] 1), phase 2, planted boss weapons seen from the side.

## Waiting for the owner
- Look at the new entrance of the Hall.
- The display with the two Gale Widows (`Workspace.Showcase`) stands on the path before the gate and blocks the view. May it move to the side?
- Play the movement, the Vesper Knight and the new enemies (Bellhound, Warden, Mourner, Walker) and say how they feel. Listen to the late ground attacks.
- Publish the place. Nothing since the start of this job is with the players yet.
- Keep the Studio window open (not minimized) while the work goes on, or nothing can be looked at.

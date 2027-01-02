# Lessons from Earlier Chats

## Studio and tools
- `execute_luau` has its own module cache, so `require` gives a second copy of game modules (even a second HUD); test through a temporary Script or BindableFunction in the game VM, then delete it.
- The tool thread may be unable to require game modules or fire remotes; read module source, or drive actions through a temporary Script/LocalScript listening to an attribute. (check first)
- Instances created around a Play session can vanish on Stop while script edits survive; re-verify they exist, and never hard-index UI paths from long scripts.
- Replacing everything between two anchors can silently delete thousands of characters and still compile; print the exact range first, prefer single-anchor edits, compare length afterwards.
- A huge client script can hit Luau's 200-local limit, with a misleading error and the whole HUD gone; put new features in their own module or script.
- One failing model in an unguarded spawn loop stops all later spawns; wrap each spawn in `pcall`.
- A `require` that fails every frame floods Output and lags Studio; cache the failure.
- Studio's id changes after a restart or reconnect, and unsaved work can be lost; recheck the target place and redo backups.
- A long Studio session or a hanging plugin causes lag and dropped connections; keep tests short and check the Studio log for the plugin name. (check first)
- Synthetic mouse Y differs from screenshot Y by the 58 px top bar. (check first)
- In `IgnoreGuiInset` ScreenGuis, `AbsolutePosition` and `Position` use different origins; convert before mixing them.
- Runtime BillboardGuis failed to render in one place; screen-project a ScreenGui label instead. (check first)
- Never add an unverified asset id; a shadow image that failed to load drew a grey slab. Check `IsLoaded`.
- Game-wide UI polish scripts can restyle or grey new panels, and a second UIScale is ignored; provide an opt-out attribute.
- Touch never sends `MouseLeave`; reset hover state on button release.
- Back up into ServerStorage, with a dated name, before rebuilding or restyling anything.
- Do not rerun a builder script over hand edits; it replaces whole folders.

## Animation and movement
- A second system writing CFrames fights the animator; give each model one owner for all its parts.
- Procedural animators that sweep every BasePart absorb added cosmetics as limbs; match parts by name, or skip a dedicated cosmetics folder.
- Animating only after detail clones are copied shows nothing; move the source parts before the copy step.
- Walk cycles tied to time make feet skate; tie step phase to distance travelled.
- Characters are client-owned, so server pushes and pulls do nothing reliable; apply them through a client effect, by CFrame nudge if grounded.
- The server sees client movement late and smooths teleports; rewind timed hazards and judge position triggers only after a plausible speed window.
- Review poses by freezing them with debug attributes, with anticipation and follow-through; screen capture can time out while things move.
- Temporary animation ids work only in Studio; upload them before release.
- Large carried weapons can make the running character shake; test the run with the biggest weapon.

## Combat, hits and effects
- Layer effects: wind-up, travel, impact flash with debris and shake, then lingering smoke; a single mesh looks cheap.
- Layer a few real sound recordings per hit; the owner stresses sound and judges by ear, so offer candidates to audition.
- Short client effects under a second must be verified by video; code existing is not proof they render.
- `AlwaysOnTop` BillboardGuis may not appear in Studio captures; verify in real Play. (check first)
- Play tests found silent audio, covered pools and black characters that simulated suites missed; run a real Play round after each batch.
- Solo testing hides multiplayer faults (health locked before friends join, what spectators see); test with 2 or more real players before calling combat done.
- Time attacks from one server payload so damage and visuals agree.

## Models, Blender and creatures
- Blender imports can arrive rotated 180 degrees, unanchored and grey; set rotation, anchor, colour and material in Studio. (check first)
- Edits to an inserted package model can revert; copy its MeshParts into a plain Model.
- Raycasts hit the collision hull, not the visible mesh; use precise fidelity where walking or placement matters.
- Overlapping faces at the same height flicker; offset by at least 0.1 stud and check for it.
- Stretching a mesh far from its designed size smears texture; stack natural-sized pieces.
- Model clothes and hair on the real Roblox body, not on boxes drawn from measurements.
- Study the reference from front, back, side, top and player height, and fix at least five faults before showing.
- Glass or translucent overlapping shells show seams and rings; use opaque SmoothPlastic.
- Generate AI meshes one at a time in Edit mode; parallel jobs failed. (check first)
- Upload tools may read only from an approved folder. (check first)

## Light, look and speed
- Edit-mode captures may omit local lights; judge lighting in Play.
- Captures without a camera position showed lamp light only after the camera stood still a few seconds. (check first)
- A strong coloured ambient turns browns olive, greys navy and greens teal; push colours warm and check under the final lighting.
- Check the saved `ClockTime`; one place was stuck at night all day.
- Neon can wash violet to pink; use Glass for coloured crystals.
- Sky clouds can become black blobs at night; swap to a cloudless night sky.
- Small rooms feel smaller in third person; build doors, halls and landmarks oversized.
- Scattered buildings and code-scattered paths read as chaos; set layout first (axis, street edge, facing, landmark at the end), then floor, then decoration.
- Part counts grow fast and phone speed stayed unmeasured; measure on a phone early.

## What the owner likes and dislikes
- Likes: chunky low-poly Roblox style, few big shapes, moving cloth, animation and effects.
- Dislikes: many tiny parts that read as smooth, stacked boxes passing as armour or bosses, floating pieces, holes and flicker.
- Dislikes: painted textures that make props look like another engine; shape plus Roblox material and colour was preferred.
- Dislikes: invisible barriers; block only with things players can see.
- Dislikes: extra HUD clutter, forced camera takeovers and shakes in the first minutes.
- Likes: organic, connected layouts with few useless objects.
- Wants new versions built beside the old, and nothing removed or swapped without asking.
- Wants to see a picture or sample of a new look before it spreads across the map. (check first)
- Wants short plain messages.

## Ways of working that failed
- Building whole areas before the owner saw one sample led to repeated rejection.
- Treating another AI's approval as the owner's approval steered areas the owner then rejected.
- Reporting passing tests as progress while things looked like prototypes lost trust.
- Calling work finished without a hostile visual review let obvious flaws reach the owner.
- Large helper swarms hit the usage limit within minutes and finished little; use few helpers with short fresh briefs and separate files.
- Repeating a failing animation or effect wastes usage; after about two tries, change approach or propose an asset pack for the owner to decide on.
- Running every test suite after each small change wasted time; run what covers the change, all of it at the end.
- Long polish loops on decoration delayed the game; mechanics, combat and feel come first.

- **Water, mist and other ragged walls: draw one picture and put it on a ring of curved Beams.** A ring of parts read first as castle battlements and then as a bathtub. The picture gives uneven crests, and 12 ribbons cost less than 80 moving parts. Load the picture ahead, or the first cast is a white wall.
- A model from Blender that turns black in Roblox: the file carried vertex colours, and Roblox multiplies them over the texture. Export with `export_vertex_color="NONE"`.
- A weak table with parts as keys forgets them: Roblox drops the entry while the part still stands. Use a normal table and remove destroyed parts.
- **Stone walls: most of the wall is plain.** Bricks show in patches and round the arches, about 40%. When every stone has a dark joint the eye finds no rest.
- Big stone places: build a kit of bays in Blender (`tools/models/stonework.py` has the stones, arches, leaves and the baking) and repeat it round the room. A new mesh is invisible in Studio until it has loaded, so wait before judging.
- Light for a dark room: set the shade so black stays just readable, one warm fire, one cold light from the opening, and the way out as the brightest place.
- **Dark squares in a wall = stones turned inside out.** Roblox does not draw the back of a face, Blender does, so the Blender picture looks fine. `Pile.hexa` in `stonework.py` now turns them by itself. For shapes made another way, count closed pieces with a negative volume before uploading.
- **Grass that turns black:** give every blade a second skin for its back and let all normals point up. Dark, strong green in the picture, because light from above washes it out. Two bends per blade are enough, no shadows.
- Dirt belongs in the colour that is baked: big soft stains, soot by the fire, earth along the walls. Floors need more of it than walls. Used: `blender-models`, `improve-loop`.
- Save the pictures in a kit as JPEG: 25 MB became 8, the upload takes 20 at most.
- **A tear in a wall: no two steps alike.** Take every second row back or let it hang over, change the stone width, leave loose blocks on the edge. Even small random steps read as a staircase.
- Leaves, books, coins in the air need one real modelled piece. Square parts with a cloth material look like tiles.
- Terrain comes out about 2 studs higher than the height written into it. Put pads 2 lower.
- After changing `Data` in Studio, Edit still uses the old one (`require` is kept). Set the value by hand on the required table before building, or reopen the place.
- Bake one kit at a time. `only=Name` on the command line bakes a single piece again.
- To walk a route by script in Play: hold W with the keyboard tool and turn the camera towards the next point. `MoveTo` does nothing, our own movement moves the body.
- **Pictures, rugs and banners: a few big flat shapes laid over each other** (`flats` in `hub_library.py`), never a grid of small squares. A grid looks like pixel art.
- The colour of a mesh with its own picture does not change it in Roblox. To make one darker, change the picture, the light or the way it faces.
- **Something that glows inside glass is two meshes:** a clear shell of Glass and a smaller Neon core. One neon mesh turns into a white lamp when bright and a flat sticker when dark.
- Terrain grass grows through floors. Under our own floors the ground must be slate, grass only outside.
- Moving the player by script in Play needs the debug switch "fast" pressed twice first, or the check against cheating puts them back.
- **Mirror on water (`Reflectance`) shows the blue sky box, not our grey sky.** For a dark pond: nearly black, 0.07, and let a lantern shine on it.
- **A wide fire is five small flames side by side**, not one big one. One light is enough for all of them.
- Long grass hides paths and edges. Leave trodden ground where the eye should go.
- **Terrain Slate and Rock look like snow or puddles in flat daylight.** For bare patches in grass take Mud (Ground looks like sand).
- **Cloud cover 0.74 shows a cheerful blue sky, 0.84 to 0.86 stays grey and still has shapes.** Clouds only drift when `GlobalWind` is set.
- A red carpet in cold light turns pink. Paint it much darker than it should look.
- A straight wall top makes an open box of a yard. Take stones off the same wall in the script (`worn_wall`) instead of modelling a second one.

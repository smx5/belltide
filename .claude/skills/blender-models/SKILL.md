---
name: blender-models
description: Make real 3D models in Blender for Belltide and bring them into Roblox Studio. Use for every creature, boss, weapon, piece of armour, prop, building part and effect texture, before reaching for Roblox parts. Covers running Blender without a window, the import steps, and what may stay blocky.
---
# Blender models

**Never build a creature, armour or weapon from Roblox blocks as the finished version.** Blocks are only for testing size and timing.

## No sheet, no model
The owner rejected the first Bellhound as "AI slop ... never do that in my game again". It was invented in code with no drawing. Every model they loved was built from a drawn model sheet. So:
1. **A model sheet comes first**: front, side, back, the weapon or loose parts, three to five named colours, size next to a player. The sheets we have are in `reference-local/sheets/`. No sheet for it means no model: ask the manager chat for one and work on something else.
2. Build what the sheet shows. Measure proportions and colours from it. Add nothing that is not on it.
3. Put the render beside the sheet, same angles. `belltide-art-director` lists every difference. Fix them.
4. **The owner says yes to the picture before it enters the game.** Send it to the manager chat and carry on with other work while waiting.

Signs of slop, each one is a fail: random spikes and shards all over; an ordinary animal or knight with one prop stuck on; glowing angry eyes as the only idea; one grey or purple colour everywhere; detail spread evenly with nowhere calm to look; thin limbs on a lumpy body; parts that float or push into each other.
What the good sheets do: one idea that can be said in five words, big calm shapes, flat colour areas with light trim, one glow, chunky Roblox proportions, a few torn edges placed on purpose.

## What is one piece and what is separate
The owner's words: AI "doesn't know when to connect things and when to separate things ... like he'll put a block on top of a block". Think how the real thing is made:
- **One continuous mesh**: anything made from one material in one go. A scarf, a cloak, trousers, a sleeve, a hood, a blade, a beast's body with its neck and upper legs. Shape the folds into the surface; never pile up slabs to suggest them.
- **Separate piece**: what you could take off in real life. The belt over the trousers, the helm, the shoulder plate, the cloak pin. It sits on the surface with a small gap or thickness of its own, never half sunk.
- **Joined to its parent**: small parts that are fixed on. Buckle and rivets to the belt, guard and pommel to the sword. One object, one texture.
- **Cut for movement only at a joint**, with the two sides overlapping inside so no gap opens when it bends.
- **Faces and eyes**: one clean shape for each eye, flat in the surface or drawn in the texture. No circles on circles.
- **UV map on every piece**, seams in hidden places (inside of a leg, under an arm, back of the blade), even texture size, nothing stretched. Then bake shade and colour into the texture. The rejected wolf had no UV at all; the characters the owner loved had one on every piece.

Run `tools/model_check.py` on each GLB. **NO uv is a fail.** `stuck` counts lumps pushed into each other: go through each one and ask whether it should be one surface. A rivet in a belt may stay, a fold or a strand made from stacked pieces may not. The number alone proves nothing (the loved character has many), the eye decides.

## What may be blocky
- **Anything shaped like a person** (players, people, most mobs, human bosses) keeps the plain Roblox body, only taller, wider or smaller. No modelled hands or bodies. Simple clothes are drawn on as shirt and trousers pictures; the hat, hair, mask, armour pieces, cloak and weapon are modelled. Few pieces, each one clear. "I want my game to still feel like a Roblox game."
- Beasts, dragons, constructs and strange things get a full model of their own.
- Chunky and low-poly, few big shapes, a clear outline. Not smooth, not realistic.

## The bar: what the owner already loved
Earlier work on this game made two characters the owner called "amazing" and "immaculate", and said of the low-poly one "the low poly look is literally perfect". The scripts are in `reference-local/blender/` (on this computer only, never committed), pictures in `reference-local/pictures/`. **Look at the pictures before you model, and build with the same helpers instead of starting from nothing.**

| Script | Use it for |
|---|---|
| `duchess.py`, `widow.py` | Full outfits: hat, hair in pointed strands, coat, belt, buckles, feather, blade. `duchess.py -- q` draws a picture in about 10 seconds |
| `kit.py`, `wear.py` | The basics: shapes, cloth round a body, colour and shade baked into a texture |
| `bosses.py`, `oaths.py`, `oathkit.py` | The bosses and class armour now in the game |
| `arms.py`, `gear.py` | Weapons and single armour pieces |
| `figures.py`, `clothes.py` | People and mobs, drawn clothes |
| `flameatlas.py`, `fxart.py` | Effect pictures |

Why they worked: one clear outline you know from far away (a wide hat, a long feather); sharp folded planes, not smooth blobs; three or four colours with one bright accent; shading baked into the texture; cloth, hair and feather on bones so they move; small true details (buckle, chain, stitching) in only a few places; a model sheet drawn first with front, side and back, and colours measured from it.

What the owner did not like: modelled hands, shoulder pieces that swing about, the smoother version over the low-poly one, class armour that was "just parts on top of each other".

These two characters are for learning the method. Make new designs and new names, and leave the two originals alone. Scripts write into `reference-local/blender/out` and `renders`.

## Running Blender
It does not need to be open, and the Blender MCP tools are not needed. Run it in the background, which takes seconds:
`"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" -b --factory-startup -P <script.py> -- <out folder> <name>`
Start from `tools/blender_model.py` (tested): `skin()` grows a body round a skeleton, then it writes a GLB and a picture. Copy it for each model, and keep the scripts in `tools/models/`.

Look at the picture from the front, the side, behind and at player height. Fix at least the five worst faults before importing. Let `belltide-reviewer` see it next to the one-page design.

## Into Roblox (tested in Belltide on 2026-12-31, all steps work)
1. One unit in Blender is one stud. Export GLB with Y up.
2. Moving pieces (head, jaw, legs, wings, tail) are separate meshes with their origin at the joint, so the rig can turn them.
3. Put the file in `Downloads\MMO_Assets\Belltide`, inside the upload folder the owner approved. Upload the GLB with the Studio tool `open_cloud_invoke` (`POST /assets/v1/assets`), as the creator of the open place (`game.CreatorId`). Then ask `GET /assets/v1/operations/<id>` until it is done, and use the asset id it gives. Free uploads only. Never write account or asset ids into the vault.
4. Insert it with `insert_asset` into ServerStorage. It arrives as a package: copy the MeshParts into a plain Model, or later edits can undo themselves. Each mesh arrives turned 180 degrees about Y, grey and not anchored: turn it, set colour and material, weld or rig it. Under about 100 meshes for each file.
5. Play: walk, attack, be hit, die. Look at it at 60 studs and at 5.

## Animation
Blender is for the shape. Movement in the game comes from our own code (`Rig`, `Beast`, `Clips`), so a new body needs joints that match it. Draw the key poses first: wind-up, blow, recovery.

## Effect textures
Render slashes, dust, smoke and impacts in Blender as sheets (4x4 or 8x8 frames, clear background, 1024 px) and use them as flipbooks in particles. Free upload of our own pictures.

## How professionals do it (researched 2027-01-01)
Read on the page:
- Order: separate blockout until the outline reads, then merge, clean mesh, unwrap, baked shade (AO), **values in grey**, colour, last shadows and small detail. [1]
- Strongest contrast at one focal point (head, mouth); darker towards the bottom, so the eye goes up. [1]
- Simple colours and gradients, palette chosen early, calm areas beside one detailed area; mix hard and soft edges, big, medium and small shapes. [2]
- Roblox: at most 20,000 triangles a mesh, closed, no zero thickness (so cloaks need thickness), 4 bones a vertex. [3]

Only from search summaries: a strong light baked from above and a darker one from below gives shade without brush strokes; test every joint in its extreme pose before adding detail; about three edge loops at a bending joint (only for one skinned mesh, not for our separate pieces).

Not found: an artist's own account of what makes low-poly look AI-made, and a triangle count for creatures in a Roblox-like style.

[1] https://80.lv/articles/designing-a-stylized-creature-in-zbrush-blender-marmoset-toolbag
[2] https://80.lv/articles/creating-visual-interest-in-low-poly-artworks (about scenes)
[3] https://create.roblox.com/docs/art/modeling/specifications

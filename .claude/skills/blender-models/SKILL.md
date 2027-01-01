---
name: blender-models
description: Make real 3D models in Blender for Belltide and bring them into Roblox Studio. Use for every creature, boss, weapon, piece of armour, prop, building part and effect texture, before reaching for Roblox parts. Covers running Blender without a window, the import steps, and what may stay blocky.
---
# Blender models

**Never build a creature, armour or weapon from Roblox blocks as the finished version.** Blocks are only for testing size and timing.

## What may be blocky
- The owner's rule: people and anything shaped like a person keep the Roblox body. Their **armour, helmets, hair, cloth and weapons are modelled**, not boxes stuck on.
- Beasts, dragons, constructs and strange things get a full model of their own.
- Chunky and low-poly, few big shapes, a clear outline. Not smooth, not realistic.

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

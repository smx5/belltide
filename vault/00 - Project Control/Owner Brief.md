---
updated: 2026-12-31
status: active, this is the job
---
# Owner Brief

> **What this game is, in the owner's words (2026-12-31):** Elden Ring Nightreign in Roblox, "like literally". "I don't want my game to feel like a Roblox game, but I want it to look like a Roblox game ... like it was made in Unreal Engine." Roblox bodies and chunky shapes, with the light, effects, weight, sound and finish of a big game. "There's a difference between a nice low poly and a trash low poly and an AI slop low poly." Mechanics, structure and mood follow Nightreign closely; names, creatures, story and art are our own.
What the owner asked for on 2026-12-31, then how we do it.

**Asked for**
- The manager runs everything. The owner does not want to manage anything and is away while it is built.
- Several agents at once, each with its own job. Medium effort. Save usage without losing quality.
- The whole game should feel like Nightreign: bosses, swords, effects, every part of it.
- Movement still feels scuffed. So do the boss fights and the effects.
- **Keep the enemies that exist. Add more.** Some of today's do not feel like they belong, some are nice. A lot is missing.
- A polished game, ready to publish. Nothing that looks cheap.

**How we read "like Nightreign"**
The same quality and feel: weight, readable bosses, speed, pressure, mood, co-op. Belltide keeps its own world, names, characters, creatures, models, music and art. Nothing is copied or renamed from another game.

## What the owner said later (2026-12-31, passed on by the main chat)
- After playing: "one thing that pisses me off so much is the VFX effects are so bad and they don't match at all how they are in Nightreign or Elden Ring."
- After playing: "the bosses: we have some weird creatures in Nightreign and Elden Ring. Why in my game don't we have a dragon, a weird looking creature, bizarre things."
- "Let's use all the mechanics from Nightreign from now on. If when I play the game there's some things I want to change, we'll change them."
- "We need to not rushing, but we need to make quality." And: "Without getting stuck on it too much, because the game needs to advance too."
- The look to aim for is a polished piece of key art of Belltide, not today's screenshots. It should run like "a nice smooth version" of that kind of game.

## Order of work
The order below is the main chat's reading of those words. Work in passes over the whole game: one improve-loop round per part, then the next part. Two failed tries on one thing: log it and move on. Each part ends with a Play test, a save of the place, a commit, a push and an updated [[Current State]].

1. **Effects, rebuilt at the root.** Dark and physical: steel, dust, stone, embers, thin bright edges gone in a blink, heavy smoke that stays a little. No flat glowing shapes, no circles on the floor, no rainbow. Own textures. First the sword swing, the hit (flesh and armour) and the slam, judged before and after. Then parry, stance break, spell, boss entrance, boss death. Then every use of the ring.
2. **Strange and big creatures (on hold: no models until the new way of working arrives).** One page of design each, questioned once by `belltide-brain`, then built as real models. First a dragon that belongs to the land and the bell, as a new final boss (ground, air, breath, head and tail as own targets, second form). Then one bizarre night boss. Blender if it runs, and the owner's own models first.
3. **Character kits**, one at a time: Blade, Bastion, Oracle, Ranger. Old kit stays behind one switch. See [[Nightreign Mechanics - Combat]].
4. **Falling and rising, boss weakness, two timed events, clock and circle.** See [[Nightreign Mechanics - Runs and Bosses]].
5. **Three bosses to a professional level:** the Vesper Knight, one second-night boss, one final boss. Time real fights: 2.5 to 4 minutes at night, 5 to 8 for a final one.
6. **Hall**, see [[Hub Design]].
7. **A whole run with no cheats,** with friends, phone size, saving and speed.

Movement, the Vesper Knight, sword feel and four enemy families had their first pass on 2026-12-31. The last two families (otherworldly, mythical) and the other bosses come later; nothing is removed.

**Mechanics:** the default is how Nightreign does it. Invent nothing new. Where a number is unknown, pick one that fits and mark it "our guess". Names, creatures, models, maps, text, music and art stay our own.
**Rolls:** one shared roll for Blade, Oracle and Ranger. Bastion has a shorter one only in the strong guard stance. Poses stay their own.
**Places:** treat each one as a picture: same camera view before and after; light and mood, big shapes, materials, small detail, in that order.
**Smoothness** is a check of its own: frame time, key press to movement, blends, feet, camera.

## Limits
- Never publish the place. The owner does that. The project is on GitHub since 2026-12-31: push finished commits normally, after checking them for private details.
- Never delete or replace an existing enemy, boss or story.
- Buy nothing. Change no account or privacy setting.
- Anything that needs the owner's yes: skip it, list it in [[Current State]] under "Waiting for the owner", go on with the next item.
- "Ready to publish" is a claim that needs proof. Say what was tested and what was not.

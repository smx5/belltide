---
updated: 2026-12-31
status: A, B and C built 2026-12-31, B not looked at yet
---
# Next Build Plan
From the main brain. Key claims checked in the source; B and C have not been played yet. Paths under `src/`.

## A. Every class moves its own way in real runs (DONE 2026-12-31)
Played with real input, four classes, 20 to 31 rolls and 24 to 31 backsteps each, then 20 to 25 backsteps each at 150 ms lag. Style is right in the hall and after every oath change. No snapping back. A direct trace shows each dodge costs 17 once.
**Still to check:** one Bastion step of 21 and one Ranger step of 26 under lag were sent but not seen charged; forward rolls under lag; a real run, a revive, leaving the test zone; how it looks to a second player. The owner has not played it.

Today only the test zone sets `Style` (Zone:110) and everywhere else it is removed (Zone:153-155).

**Walks:** set `Style` to `p.hero` when the body is made (Hero, about 259). Zone:110-117 and 153-155 give back `p.hero` instead of nil.

**Rolls switch on with the same attribute, so the server changes in the same job.** `Act.roll` (Hero:1250-1258) uses 0.40 s for everyone, while class dodges last 0.24 to 0.50 s. Without the fix the Blade can show a backstep the server refused.
- Server looks up `Moves.Styles[p.hero]`: `back` if the clip sent is that class's backstep, else `dodge`. Never take numbers from the player.
- `rollAt = t + dur + rest - 0.08`; `begin(p, dur)`; safe = `min(0.44, dur + 0.04)`; perfect = `min(0.26, safe)`; play the clip at the style's own `rate`.
- Client:539: 0.42 becomes 0.46.

**Pass:** each class, 20 chained rolls and 20 backsteps at 0 and 150 ms lag: every dodge shown is accepted, no double cost, no snapping back. Style survives hall, run, revive, oath change and leaving the test zone.

## B. Vesper Knight can be read
- Foes:567: the random 26% delay becomes `a.late or 0`; `late = 0.34` only on Vesper's slam (Data:297). This removes the random delay from **all** bosses.
- Vfx:186: the slam draws the same cracks as other area attacks.
- The slam gets its own wind-up. `Great3` is now both the combo ender (Data:296) and the slam (Data:297).

**Pass:** same delay in 10 recorded slams within a phase; cracks every time; the owner names slam or combo before the glint in 8 of 10.

## C. No lost jumps, target switching
- Client:775: remember the press; use it within 0.20 s after an attack or 0.10 s after a ledge, once.
- Client:872: right stick flick changes target, with a cooldown. `acquire` has no left or right yet.

**Pass:** 20 of 20 late presses jump once; 10 of 10 flicks change target once.

## Who works when
A then C: one builder (Hero, Zone, Client). B: a second builder (Foes, Vfx, Data). Only one uses Studio at a time.

## Do not
- Use one 0.60 to 0.70 s roll for everyone: at today's speed it would fly about 24 to 28 studs or more.
- Change boss health from estimates. Time three real fights first.
- Rewrite the movement controller, or start the sea rewrite before the owner picks a story.

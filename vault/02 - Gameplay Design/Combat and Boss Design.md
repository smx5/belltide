---
status: targets to try
---
# Combat and Boss Design

An attack is read from the **body, the weapon and the sound**, in that order. Never from the floor first.

## Every boss attack has
1. A wind-up pose you can name from its outline alone.
2. Its own sound, at least 0.4 s before the blow.
3. A short hold, then a committed swing that stops following the player.
4. A recovery long enough to punish: 0.6 to 1.0 s small, 1.5 to 2.5 s large.

| From first movement to blow | v7 minimum | Target |
|---|---|---|
| Regular enemy | 0.62 s | 0.45 to 0.7 s |
| Boss, normal | 0.86 s | 0.6 to 0.9 s |
| Boss, heavy | 0.86 s | 1.0 s or more |

## Fight length targets
Regular 3 to 6 s. Captain 30 to 60 s. Night boss 2.5 to 4 min. Final 5 to 8 min. Two or three stance breaks per night boss.

## A boss is hard because of its moves, not its health
A delayed swing is fixed to a move and has a visible held pose. v7 delays 26% of boss melee and slam openers at random. The glint still comes 0.36 s before the blow, but the wind-up misleads, so it should go.

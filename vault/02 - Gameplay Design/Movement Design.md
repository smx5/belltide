---
status: targets to try, owner decides by feel
---
# Movement Design

The v7 controller is **not** bare: it has acceleration, braking, turn rate, input buffer and camera lead. Tune it; do not rewrite it.

| Thing | v7 | Try | Why |
|---|---|---|---|
| Normal run | 14.5 | 16 | close to the Roblox default people know |
| Sprint | 23.5, rising to 31 | keep | already has a build-up |
| Roll | 0.40 s, 0.44 s safe | each class its own, see [[Next Build Plan]] | one long roll for all would fly too far; a longer roll is a later test |
| Roll out of an attack | almost always | only before the blow starts and after it ends | gives attacks weight |
| Attack buffer | 0.38 s | 0.20 s | fewer unwanted attacks |
| Jump after leaving a ledge | none | 0.10 s | no lost jumps |
| Jump during an attack | ignored | remembered 0.20 s | no lost jumps |
| No-direction dodge | rolls forward | steps back | expected by players |
| Lock-on switch | mouse wheel only | right stick flick, swipe | needed on gamepad and phone |

The class-specific walks and rolls in `Moves.luau` exist but are only used in the test zone. Bringing them into the game is the biggest visible gain for the least work.

**Method:** change one row, record the same course in the test zone before and after, owner plays both.

---
name: improve-loop
description: The improvement loop for Belltide. Use every time an area, boss, enemy, effect or screen is built or changed, before calling it done, and after any feedback from the owner. Finds the weakest thing, learns how to fix it, fixes it, proves it, and writes the lesson down.
---
# Improve loop

Run this on each area once it works. Two rounds at most, then move on: a third round only after the owner has played it.

1. **Look.** Capture what the player sees and measure what can be measured (timing, counts, frame time). Same camera spot every time.
2. **Judge.** `belltide-reviewer` compares it with [[Quality Standard]] and the target look, and names the ONE weakest thing a player would notice. Not a list.
3. **Ask why.** Code, model, animation, light, sound, or design? If nobody knows how to do it better, go to 4. If it is known, go to 5.
4. **Learn.** Search `vault/05 - Reference Library` first. Then one `belltide-researcher` with one question. It must end in something to try.
5. **Change one thing.** Keep the old version until 6 is answered.
6. **Prove.** Same capture, same numbers. Better: keep it. Not better: put the old one back and say so.
7. **Write it down.** One line in `vault/06 - Production/Improvement Log.md`. If the lesson helps other areas, add it to `Lessons.md` in the Reference Library too.

## Improving the way we work
After every third area, `belltide-brain` reads the Improvement Log and answers: which mistake came back, what took the most usage for the least gain, and which rule, agent or tool should change. Make that one change, in the agent file, skill or Claude Rules, and log it. Remove a rule that did not help.

## Owner feedback
The owner's words beat every score. Write them in the log as they said them, find the cause, and run the loop on it before new work.

## Do not
- Loop for its own sake. No change the player can notice: stop.
- Score your own work. The one who built it does not judge it.
- Claim an improvement without the before and after.

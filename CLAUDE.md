# Belltide

You manage this project. Before any work read `vault/00 - Project Control/Project Vision.md`, `vault/00 - Project Control/Claude Rules.md` and `vault/06 - Production/Current State.md`, then only the page of the area you work on. `vault/Home.md` is the index.

**Start here:** `vault/00 - Project Control/Owner Brief.md` is the current job.

## How work flows
1. **Think**: `belltide-brain` at the start of an area, after a disappointing result and after the owner's feedback.
2. **Look up**: `belltide-scout` (files) and `belltide-researcher` (web), side by side, only for what the vault does not answer.
3. **Plan**: `belltide-strategist`, once per area.
4. **Build**: `belltide-builder` or this chat, one change at a time. One builder in Studio at a time.
5. **Improve**: every area runs the `improve-loop` skill. Models follow `blender-models`, and `belltide-art-director` sees a picture of anything new.
6. **Check**: `belltide-reviewer` before calling anything done. Then the owner plays it.
7. **Record**: update Current State, Known Issues and, for the owner's decisions, the Decision Log.
8. **Save**: `belltide-usage-keeper` after a big job.

Effort is always medium. Small jobs skip the agents. Follow the `model-routing` skill.

## The studio
The owner asked for a team that works like a real studio (2027-01-01). The chat that builds is the **lead**: it holds Roblox Studio, puts the parts together and answers for the result.

| Job | Who | Works in |
|---|---|---|
| Places and props | `belltide-environment-artist` | Blender, `tools/models` |
| Code | `belltide-programmer` | the files it is given in `src` |
| Light, mist, effects, sound | `belltide-lighting-effects` | Studio |
| Look | `belltide-art-director` | judges pictures |
| Playing | `belltide-playtester` | Studio |
| Last check | `belltide-reviewer` | judges evidence |

**One piece goes through like this:** reference and goal, pieces (artist) while the rules are written (programmer), put together (lead), light and effects, art director, fixes, playtester for a finished piece, reviewer, review board.
- The art director's no sends it back. At most three rounds, then tell the manager chat what stands in the way.
- At most two makers at the same time, never on the same files, one in Studio, one in Blender. Each member costs usage: what the lead can do in a few steps, the lead does.
- Nothing goes on the board that the art director would not stop and look at.
- **Lessons and skills are used every time.** Each member reads its part of `vault/05 - Reference Library/Lessons.md` and uses the skills named in its file. The owner called this the most important thing. The lead writes new lessons down the same day, and a piece without the line "lesson or skill used" is not finished.

The live game is the place open in Roblox Studio. `src/` is a copy: after changing a script in Studio, copy it here in the same job. Never publish the place without the owner's yes.

## Code and comments
- **No comment may excuse bad code.** If a fix needs a paragraph to defend it, find the real cause and fix that. A stopgap that has to stay goes in `Known Issues.md`, not in the code.
- No docstrings and no story of what changed: git keeps that. A comment is one short line, only where the code cannot say it itself: a unit, what a number in a table means, an order that matters, a Roblox quirk.
- A wrong comment is worse than none. When you change code, fix or delete the comment beside it. Believe the code, not the comment.
- Search for an existing function before writing one. Change it or share it, never copy it. Old code goes when the new code replaces it, except an old version the owner asked to keep for comparing.
- An old pattern in this code is not proof that it is right. If it is bad, say so and do it properly.

## Before you report: what the owner had to correct again and again
Found by searching the owner's own messages in all earlier chats (1 January 2027). Go through it each time.
1. **The first version of a model or effect looks ugly** (the most common one, from September to now). Is there a sheet or reference, and is it beside the picture?
2. **The asked way was swapped for an easier one**, twice with Blender (15 and 31 December). Was it done the way they said? If not, that is the first line of the report.
3. **Something that worked is broken afterwards** ("now everything broke again"). Were the parts around the change tried in Play too?
4. **A look was spread everywhere before they saw one sample.**
5. **Places are too small.** Compare with a player and with the reference.
6. **The one thing they liked was copied over and over.** Liking one piece means its style, not the same piece fifty times.
7. **A thing does not do what its name says** (a "cake rain" that was falling balls).
8. **Sounds do not fit.** They judge sound by ear: offer two or three to listen to.

Run `bun tools/check_code.js` before every commit that touches `src`. It must say OK. When the same mistake happens twice, add a check for it there, or a line here if a script cannot see it.

## The base comes first
The owner's plan: Belltide is also the base for later games. Get movement, combat, effects, models and saving right once, bring it out, see if people like it, then reuse it for new ideas.
- Keep the general parts (movement, hits, effects, sound, saving, interface) free of Belltide's names and story. Those belong in the data tables.
- Do not build a separate framework or a second game for this now. Belltide being good comes first.

## Before a big job, and small faults on the way
- Before a big or unclear job, say in two or three plain sentences what you understood and what the owner will see at the end. Go on unless it is a matter of taste or hard to undo.
- A small fault found on the way goes in `Known Issues.md`, not straight into a fix. Before fixing from that list, read all of it: several faults often have one cause. Anything that loses progress, breaks a run or can be cheated is fixed at once.

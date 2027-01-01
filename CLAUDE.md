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

The live game is the place open in Roblox Studio. `src/` is a copy: after changing a script in Studio, copy it here in the same job. Never publish the place without the owner's yes.

## Code and comments
- **No comment may excuse bad code.** If a fix needs a paragraph to defend it, find the real cause and fix that. A stopgap that has to stay goes in `Known Issues.md`, not in the code.
- No docstrings and no story of what changed: git keeps that. A comment is one short line, only where the code cannot say it itself: a unit, what a number in a table means, an order that matters, a Roblox quirk.
- A wrong comment is worse than none. When you change code, fix or delete the comment beside it. Believe the code, not the comment.
- Search for an existing function before writing one. Change it or share it, never copy it. Old code goes when the new code replaces it, except an old version the owner asked to keep for comparing.
- An old pattern in this code is not proof that it is right. If it is bad, say so and do it properly.

---
name: model-routing
description: Choose which Claude model does each piece of work and keep usage low. Use at the start of any multi-step task, before spawning an agent, and before reading many files. Reading, searching and summarising go to Sonnet 5.6; demanding work (design, code, building, debugging, final review) goes to Opus 5.6.
---
# Model routing

| Work | Model | `model` value |
|---|---|---|
| Reading files, searching code, web research, listing, summarising, log reading | Sonnet 5.6 | `sonnet` |
| Design decisions, writing or changing code, building in Studio or Blender, debugging, judging quality | Opus 5.6 | `opus` |

A skill cannot switch the model of the chat that is already running. It works by sending the work to an agent on the right model. The chat's own model is picked by the user in the app.

## Keep usage low
1. Look in the project's notes first. Do not research or read again what is already written down.
2. A few direct searches beat an agent. Use an agent only when the reading is large (roughly 10+ files or several web pages), because every agent starts from zero.
3. Give an agent one clear job, exact paths, and a word limit for its report. Ask for facts with file:line, not file dumps.
4. One agent at a time unless jobs are truly independent. Never two agents on the same question.
5. Use search and line ranges. Do not open files over 500 lines whole.
6. Take one screenshot that answers the question, not ten.
7. Write lasting findings into the notes, so they are paid for once.

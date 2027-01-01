---
name: model-routing
description: Choose which Claude model does each piece of work, run agents side by side, and keep usage low. Use at the start of any multi-step task, before spawning an agent, and before reading many files. Reading, searching and research go to Sonnet 5.6; thinking, design, code, building, debugging and final review go to Opus 5.6. Effort is always medium.
---
# Model routing

| Work | Model | `model` | `effort` |
|---|---|---|---|
| Reading files, searching code, web research, summarising, logs | Sonnet 5.6 | `sonnet` | `medium` |
| Thinking, design, code, building in Studio or Blender, debugging, judging quality | Opus 5.6 | `opus` | `medium` |

**Effort is always medium**, never lower and never higher, for every agent. This is the owner's rule.

A skill cannot switch the model of the chat that is already running. It works by sending the work to an agent on the right model.

## Side by side
- Start independent jobs in one message so they run together.
- Two agents never change the same files, and only one works in Roblox Studio at a time. Readers can run beside a builder.
- Two agents never get the same question.

## Same quality, less usage
1. Look in the project's notes first. Never research or read again what is written down.
2. A few direct searches beat an agent. Use an agent when the reading is large (about 10 files or several web pages): each one starts from zero.
3. Give an agent one job, exact paths and a word limit. Ask for facts with file:line.
4. Search, then read line ranges. Do not open files over 500 lines whole.
5. One screenshot that answers the question.
6. Spend on building and testing, save on reading and talking. Never save by skipping a test.
7. Write lasting findings into the notes, so they are paid for once.

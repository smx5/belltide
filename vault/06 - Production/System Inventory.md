# System Inventory

| Area | Files under `src/` |
|---|---|
| Movement | `client/Belltide/` Client, Stride, Eye (camera), Climb; `replicated/Shared/` Gait, Moves, Weight |
| Fighting, player | `server/Game/Hero`, Arts, Proj; `client/Belltide/` Client, Blow, React |
| Fighting, enemies | `server/Game/Foes`, Wild |
| Numbers and all text | `replicated/Shared/Data`, Arms, Realm |
| Body animation | `replicated/Shared/` Rig, Clips; `client/Belltide/` Rigs, Walkers, Cloth |
| Effects | `client/Belltide/` Vfx, Storm, Fire, Marks |
| Screen | `client/Belltide/` Hud, Screens, Panels, Wares, Fitting |
| Hall | `storage/HallGen` (outside), HallRound (inside, rebuilt at start), `server/Game/Hall` |
| Island | `storage/` WorldGen, Dresser, Kit, DreamGen, LastGen |
| Run and saving | `server/Game/` Run, Loot, Market, Bounty, Chimes, Seals |
| Test zone and cheats | `storage/TestGen`, `server/Game/` Zone, Debug |

## Line map (2026-12-31)
Read these ranges, not whole files. Check with a search before editing, lines move.

| File | Sections |
|---|---|
| Client (2187) | aim and lock 100-192; swing prediction 201-268; attacks, skills 269-527; roll, buffer, guard 528-630; input 686-919; movement step 920-1112; camera 1153-1346; footsteps, landing 1383-1413; effect handlers 1415-2187 |
| Hud (2255) | helpers 20-121; bars 123-343; map 345-538; prompts 539-824; banner 825-886; title 929-991; story panels 994-1189; shops 1190-1319; debug 1434-1605; talk 1606-1731; touch 1788-1895; goals 1896-2255 |
| Hero (1844) | stats, spawn 15-443; damage taken 444-632; hit helpers 633-865; attacks 866-1061; arts 1062-1220; roll, guard, flask 1221-1322; skills 1323-1512; menus 1556-1694; step 1729-end |
| Foes (1154) | spawn 16-130; death, stagger 131-260; hurt 261-422; parry 423-493; attacks 494-841; thinking 842-1136 |
| Vfx (1019) | basics 17-182; ground marks 183-219; impacts 220-437; body tells 438-569; magic 604-721; slash, shots 741-929; ground effects 930-end |
| Data (729, wide) | movement, balance 19-42; heroes 43-112; weapons, relics 113-174; cosmetics, rites 175-265; enemies, bosses 266-411; shops 412-465; hall 477-620; stories, options 621-729 |

Costly to open whole: Hud, Dresser, Data, Client, Clips, Kit, Hero. `Scree` has only 40 lines but is 44 KB.

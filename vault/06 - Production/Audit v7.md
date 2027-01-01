---
tags: [audit]
created: 2026-12-31
---
# Audit v7 (2026-12-31)

Belltide audit (read-only). Paths are under `src`. Short names: Client = client\Belltide\Client.client.luau; Data = replicated\Shared\Data.luau; Hero, Foes, Run, Debug = server\Game. Sampled from relevant sections, not every line.

## A. Movement
**Ownership:** the client owns it (Hero:273 SetNetworkOwner). It moves, rolls and lunges through Humanoid plus LinearVelocity (Client:~936-1110). The server owns stamina, i-frames and damage, also writes WalkSpeed (Hero:1794) and rubber-bands gross cheating (Hero:~1800-1830).

**Files:** client Client.client, Stride, Eye (camera), Lean (performance only, not body lean), Climb, React (hit flinch); shared Gait, Moves, Weight; server Hero.

**Numbers:**
- Speed (Data:19): walk 14.5, sprint 23.5 rising to 31 over about 1.1 s (Client:997), guard 7, attacking 6. Ranger +8%. Spent: walk x0.8.
- Acceleration (Stride:~85-100), studs/s²: about 56 + 5 x speed gap (min 30). Stop 62 + 4.2v; reversal 1.12x that; easing off 48 + 3 x gap; air 26 + 3 x gap.
- Turning: exponential, rate 15 falling to 11 at a sprint (Stride:~115).
- Dodge: 47 studs/s, 0.4 s, about 16 studs; repeat 0.42 s client (Client:545), 0.4 s server. I-frames 0.44 s, perfect window 0.26 s (Hero:1250-1253). Cost 17; Blade has 105 stamina at level 1, regen 42/s after 0.7 s.
- The per-class rolls in Moves.luau are test-zone only (Zone.luau:110).
- Buffer 0.38 s (Client:614). Roll is not held by `act.busy`, so it cancels almost any attack; server refuses only just after being hurt (Hero:1238). Attacks wait until clip x0.72/rate.
- Jump: height 8, 9.5 sprinting, 0 while busy or guarding (Client:1012). Jump buffer only during a roll; no coyote time.
- Landing: camera dip; hard falls slow the first steps (Client:~1412, Stride.land).
- Camera: distance 11.2 (zoom 7-22) plus up to 2.25 when running; FOV 70 +4 sprint; follow rate 15 horizontal, 9 vertical; lead up to 3.2; spherecast collision (Eye.luau).
- Lock-on: T, middle mouse, R3; 95 studs (bosses 200), 50° cone, drops past 220 (Client:104-130, 760, 1222).

**Likely to feel bad:**
- No gamepad or touch target switching found. Only the mouse wheel cycles (Client:~885), and lock overrides the right stick.
- No line-of-sight lock release seen.
- Jump is ignored during attacks; no coyote time.
- The roll cancels nearly everything, so attacks carry little commitment.
- "BACKSTEP... today this rolls forward" (Moves.luau:~56) applies to the test-zone description; no-direction roll goes along the look vector in runs (Client:553-560).

## B. Combat
- **Light:** combo x1, 1.12, 1.24 (+0.25 finisher). Roll, run and jump attacks x1.1, 1.35, 1.35 (Data:36-40).
- **Heavy and charged:** heavy 1.95, charged 3.05 (hold 0.75 s), plunge 2.6, counter x1.45, crit 4.2 on broken stance. SwordH hits twice, each /1.24 (Hero:~918).
- **Poise:** stagger 4 s on big foes, 0.95 s small (Foes:367-375). Parries to break: 1/2/3 (Data:41).
- **Parry:** tap within 0.3 s, frontal, melee only; block within 0.75 s reads "early" (Hero:~521-545).
- **Mana:** yes (Data:34). Weapon arts and staff casts use it.
- **Hitstop:** per weapon, Weight.luau:~11-45. Sword 0.055/0.10/0.14 s, Maul 0.115/0.17/0.21. Attacker freeze is x0.35 on bosses (Blow.luau:~64).

Weapons (damage/poise/stamina): Sword 34/13/13, Scimitar 27/9/10, Greatsword 62/34/19, Maul 66/42/20, Spear 38/14/14, Staff 33/8/4, Bow 36/7/11 (Data:114-135). Player HP = 100 + 11 x Vigor.

Foe HP/damage (Data:268-392): Husk 250/40, Archer 225/42, Wrecker 345/50, Cantor 360/50, Knight 860/64, Brute 1780/94.
Level 1 Sword Blade, light hits to kill (estimate, solo day 1 HP x0.72): Husk about 5, Wrecker 6, Knight 16, Brute 32. At x1.0: 7, 9, 22, 45. Husk takes about 9 hits to kill the player.

**Bosses, solo, light hits only.** Assumes level 7 rare (~69 per hit), level 10 epic (~99), level 12 epic (~108); no crits, skills, relics or stagger. Scaling at Run:244.

| Boss | Base HP/dmg | Solo HP | Hits (approx.) |
|---|---|---|---|
| Vesper Knight (night 1) | 23800/122 | 17.1k | 250 |
| Bellringer (night 1) | 22500/126 | 16.2k | 235 |
| Pale Prior (night 2) | 24400/130 | 36.0k | 365 |
| Gale Widow (night 2) | 23100/122 | 34.1k | 345 |
| Salt Leviathan (final) | 43800/150 | 55.2k | 510 |
| Thorn Regent (final) | 41200/142 | 51.9k | 480 |

Night-2 HP is higher than the final's per weapon hit, so check that curve. Field bosses base: Captain 7400, Old Harpooner 7200, Choirmaster 6900, Gatebreaker 9000, Sealkeeper 6400.

## C. Telegraphs
**Drawing:** server `Ctx.fx("tele"/"tell")` → Client:1626 `Fx.tele`, 1750 `Fx.tell` → Vfx.luau:183 `V.tele`, 486 `V.tell`.

**Key fact:** "Attack markers" (`oMark`) is OFF by default (Data:~711).
- Off: circle attacks show ground cracks (`brew`) or a shadow; melee shows glint, sound and dust; red/grab attacks also burn the weapon.
- On: adds filled ground discs and the closing timer ring (Vfx:195-210, 520-535).

**Real area attacks with a mark:**

| Attack | Server line | Mark to impact | Draws with markers off |
|---|---|---|---|
| leap | Foes:546 | 0.62 s (plus wind-up) | shadow |
| slam | Foes:588 | first-hit time | **nothing on ground** (Vfx:~187 skips "slam") |
| chains | Foes:705 | 0.7 s | cracks |
| rain | Foes:729 | 0.95 s | cracks, then comet |
| line | Foes:770 | 0.6 s each | cracks |
| briar | Foes:786 | 0.9 s | cracks |
| skyfall | server\Game\Wild.luau:61 | 1 s, after a hunt mark | cracks |

Slam (radius 10-16) is the main gap. Other area attacks: ring (Foes:745, speed 46, jumpable), flood (811, 3.2 s), walls (1.1 s charge).

**Melee swings with an unwanted ring:** melee/dash draws no telegraph disc, but combo hit 3 or a heavy first hit fires `boom ... "dust"` (Foes:623-625). `V.boom` dust draws `V.ring` radius 5 x scale (Vfx:~277-281). It looks like an area blast, but damage is only the arc sweep.

**Wind-ups (Data:28):** minimum first hit boss 0.86, elite 0.76, foe 0.62, follow-up 0.46; cue at -0.36 s. Bosses add 0.34 s to 26% of melee/slam (Foes:567). Grab 1.05 s.

**Audio:** melee-style cues exist (tellSwing/Heavy/Red/Grab/Area, Vfx:552), plus a growl (545). `V.tele`/`brew` play no sound of their own, so the delayed circles (rain, line, chains) rely on the caster's single cue.

## D. VFX
- **Vfx.luau:** emit, disc, brew, shade, tele, cancel, ring, cracks, debris, pillar, dome, boom, spray, hit, flash, glint, untell, threat, tell, spent, charge, comet, geyser, bell, arrows, ward, tide, zap, burst, slash, proj, chain, vanish, projEnd, wave, briar, flood, dissolve.
- **Storm.luau:** Gale Widow: aura, lance arcs, gather, gust, blade, funnel.
- **Fire.luau:** braziers and flames.
- **Blow.luau:** hit feedback: land, struck, perfect, parry, block, rally, spent.
- **Marks.luau:** ground stains and chips (cap 44).
- **Trails:** real Trail objects on the weapon, so they follow it (Rigs.luau:17-55, 200-212).
- **Overused:** `crescent` → `Vfx.slash` fires on every ordinary melee light (Client:340), heavy (375), release (438), art (493) and Blade skill (514). It is a flat neon arc of 11 Parts placed from the root with preset tilts. It does not follow the blade and doubles the trail.
- `V.ring` is also widely reused (entrances, level, perfect dodge, melee dust), which weakens its meaning as danger.

## E. Story and creatures
**Classes** (Data:45-57): Blade "Relentless duelist", Bastion "Unmoving wall", Oracle "Voice of the deep", Ranger "Never where the blow lands".

**Enemies:** Husk "Drowned Husk", Harpooner "Wrecker", Lantern Archer, Drowned Knight, Drowned Cantor, Bellbound Brute, Toll Thief, Petal of the Regent, Straw Dummy.
**Elites:** Sealkeeper, Castellan (Keeper of an Empty Throne), Choirmaster, Captain of the Watch, Old Harpooner, Gatebreaker, Warden of the White Teeth, Ember Glutton, Keeper of the Red Bloom, Lio (story fight).
**Bosses:** the six above. Codex lore Data:720-727.

**NPCs** (Data:489-577): Maren (small-bell keeper), Old Tobb (peddler), Hesk (smith), Ilvane (dream writer), Brannoc (drill), Sable (tailor), Ysolt (bounties), Pell (cook), Dunmore (ferryman), Anneth (garden), Corrin/Hale/Sefa/Wick (oaths), Nell (baker), Garrick (guard), Wren (messenger), Aldous (singer), Cuthbert (clockmaker), Edda (storyteller), Rowan (sleeping bell-ringer). Story companions: Lio, Orrin, Mother, Pip (Data:621-680).

**Premise** (Data:690): the Great Bell did not ring and dreams became monsters.

**Locations:** Realm.luau:23-75, island POIs (Kingsrest Keep, Cathedral of the Drowned Choir, Gravewatch, Harrowgate etc.); 78-112 the four shifts. Hall rooms Data:585-597.

**Sea theme, lines to change:**
- Data: enemies 268, 271, 277, 280, 313, 332 (with its "Sea Stands Up"/"Last High Tide" strings), 384.
- Data: classes/skills 47, 53 (and Oracle colour `sea`); tides 246-251; "Drowned Light" 260; relics 160-171 (Eel, Lamprey, Brinefire, Diver's, Anchor).
- Data: dialogue 505 (Salt Smith), 536 (fish), 539 (Ferryman); tales 627-680 (tide, "little fish", Fish Lantern); codex 725. Also flagged by search: 174-193, 384-457, 494, 535.
- replicated\Shared\Arms.luau: 20, 25, 29, 31, 64-72, 92-160 (Saltforged, Pillar of the Deep, Leviathan's Spine, Harpooner's Oath, Coral Pike, King's Tide, Gullfeather, Fishwives, Fog Bell), 284-299. Gull feather item ~357.
- replicated\Shared\Realm.luau: 2, 23-75 (Wrecker's Cove, Saltmarsh, Tidebreak, Gull's Watch, Saltward, Salt Rise, Lost Ships), 89-90, 99, 112; landings ("drowned coast", "wrecks") and "sea's moods" comment.
- Chimes.luau:11, 17. Weight.luau: `tide` stuff and `W.of`.
- Code strings: first\Loading.client.luau:17, 169; Run:820, 922 ("THE DROWNED SANDS"); Hero:1827; Client/Dream.luau:95; Hud.luau:1372 (coral props), 1379-1427; Screens.luau:810 ("Salt and Steel").
- Art: storage\Kit.luau:511 (Coral), 521 (Wreck).

**Other games' names:** Moves.luau:12-29 (`like = "Wylder"/"Raider"/"Recluse"/"Ironeye"`) and 59-62 ("Closest to ..."). **Players can see 59-62:** storage\TestGen.luau:431-432 puts them on test-zone signs, and the Proving Stone opens that zone to everyone. "Sovereign" and "Last Toll" matched no other-game search; the regex was limited, so this is not a trademark clearance. "Tarnished Relic" (Data:424) is an ordinary word but evokes Elden Ring.

## F. Hub
- `storage\HallGen.luau` is the edit-time builder for the whole exterior and hall. `HallRound.luau` is only the round-chapel interior, called by `H.rotunda` (HallGen:906-907).
- **Both are used at runtime:** Hall.start calls `HallGen.renew` (server\Game\Hall.luau:24), which deletes the old nave parts by position and builds HallRound. HallGen's "Not used at runtime" header (line 1) is stale.
- **Beds:** HallGen:694 builds 12. Hall.luau:~64-100 removes all but bed 7 and spawns Rowan (Data:578, wakes at 3 wins).
- **NPC spots:** `D.Folk.pos`, relative to hall origin (0,60,5200). Panels: `D.Stations` (Data:601-619).
- **Spawn:** (0,0,36) with jitter; first visit at the gate, z about 91; after waking Rowan, (0,0.6,-74) (Hall.arrive).

## G. Top 10 risks
1. Client-authoritative movement with loose checks (over 95 studs/s or accumulated drift over 130, Hero:~1800-1815) leaves room for speed and teleport exploits.
2. Test zone is open to all: `spawn`, `clear`, `heal` are public (Debug:854-864). Players can spawn bosses (cap 10) in a shared space.
3. Giant files: Hud 2255, Client 2197 (one LocalScript), Dresser 1868, Hero 1844, Kit 1294, Foes 1154, Run 1121.
4. Hall is rebuilt at server boot by position heuristics (HallGen:965-991); fragile to any hand edit. Zone.luau:12-13 can also run `TestGen.build` at boot.
5. Uncached, unpooled effects: 11 Parts per swing crescent; Part + SurfaceGui per ring or disc.
6. Telegraph readability: markers off by default, slam unmarked, cosmetic rings on melee (section C).
7. Saves: UpdateAsync is used (Run:127), but I saw no session lock; keep/dye/chimes are last-writer-wins (Run:~140-155).
8. Dev, test and production logic are mixed in the 882-line Debug.luau (cheat commands plus the proving ground).
9. Combat state is split across client prediction and server timers (Client `act`, Hero `nextAct`), a likely desync source.
10. Sea theme and other-game names are spread across data, code and art (section E).

**Debug access:** `D.Testers = {}` (Data:459) holds **no user ids**. The menu is for Studio, the user-type place owner, and listed testers (Debug:11-15); group-owned places would have no owner access. `Act.debug` checks a server-set attribute and bounds numbers. The `BelltideDebug` BindableFunction is Studio-only (Main.server.luau:~72). The one remote entry seen is rate-limited (Hero:1700-1722).

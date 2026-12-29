# Prehistoric Tribes — Game Structure (Foundation Document)

> উদ্দেশ্য: Zisan level-wise change plan দেওয়ার আগে পুরো game structure এক জায়গায়।
> Step 1 = শুধু study। JAR edit, GitHub repo, APK/.exe build — সব পরে, Zisan-এর plan অনুযায়ী।
> শর্ত (Zisan): main game-এর logic/content বদলাবে না, original graphics থাকবে কারণ ওই graphics-ই প্রিয়।
>
> Source: Keitaro0104 reverse-engineering docs (PETA-SISTEM, ANALISIS-alur-utama, MA-MAPS,
> PD0-ANALYSIS, DECODE-REMAINING, ANDROID-PORT-PLAN, task-table.csv, MOD-FORMAT),
> deep research report, আর Zisan-এর JAR-এর file list/manifest inspection।
> Label: **PROVEN** = bytecode/data দিয়ে যাচাই; **PROPOSED** = evidence-backed প্রস্তাব;
> **INFERRED** = pattern থেকে অনুমান; **UNKNOWN** = decode হয়নি; **CONFLICT** = docs-এ মতভেদ।

## 0. এক নজরে

- 2008, THQ Wireless (publisher), Gear Games (developer, PROPOSED), Java ME MIDP-2.0/CLDC-1.0।
- Real-time village RTS/sim: নিজের tribe গড়া, villager-দের কাজ দেওয়া, enemy AI tribe-এর wave ঠেকানো।
- 12টি level value `q=0..11`, কিন্তু মাত্র 10টি map piece। Campaign q=0–6, q=7 "the end", q=8–11 custom-only (PROPOSED ভাগ, progression code PROVEN)।
- Hard limits (PROVEN): প্রতি tribe max 50 villagers, 30 buildings; map max 96×96; 12 building type, max level 3; 6 weapon নাম, 10 role, 112 task code; ~20 ticks/sec; 3 save slot; 5 MIDI song; 5 ভাষা (EN/FR/IT/DE/ES)।
- Zisan-এর JAR: v0.0.20, 408 KB, early build। `ma` 42,381 ও `a` 18,842 byte — Keitaro target build-এর সমান size; `pd0` 96,929 vs target 96,990 (**61 byte ছোট**)।

---

## 1. Per-level structure (q=0..11)

Global (PROVEN): display name `s[82+mapIdx[q]]`, শুধু q=7 special "the end"। Win করলে q<5 হলে q+1, q=6 win → q=7; lose করলে q=1/q=6-এ এক ধাপ পিছনে, বাকি same retry। **q=5 win anomaly (PROVEN bytecode): advance হয় না** — original bug নাকি menu-unlock পথ, UNKNOWN। Custom list = `[0,2,3,4,5,7,8,9,10,11]` (q=1, q=6 custom-এ নেই); custom থেকে q=0 বাছলে tutorial prompt। Save: q<7 → `t1` campaign, q≥7 → `t2` custom। Tutorial pass না করলে campaign locked ("pass the tutorial first!")।

Story (PROVEN, text `d0`): Ice Age-এর শেষ, Avnotaklu tribe গুহা থেকে বেরিয়ে village গড়ে। `d0[0..17]` opening, `[18..84]` tutorial dialogue, `[85..212]` mission cutscene, `[213..228]` spells/upgrades। **কোন dialogue কোন q-এর — UNKNOWN**, তাই per-level scenario নাম থেকে অনুমান মাত্র (INFERRED)।

| q | নাম | Role | Map size | Piece | Blocked | Enemy M | Wave base/max (easy) | Skill cap (easy/hard) | Duration | Win flag | Scripted events |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 | outside | Tutorial (PROPOSED) | 40×32 (forced) | 0-এর 43% | 46% | 0 | 2/4, gate 3 | 0/2 | 8,000 tick | 2 | 3 |
| 1 | outside | Campaign 1 | 64×48 | 0 (100%) | 41% | 9 | 2/4 | 1/3 | **0 = no limit** | 3 | 5 |
| 2 | revenge | Campaign 2 | 64×80 | 1 | 45% | 14 | 2/5 | 2/6 | 25,000 | 2 | 3 |
| 3 | escape | Campaign 3, **enemy-হীন** | 64×64 | 2 | 56% | **0** | **0/0** | 0/0 | 50,000 (সবচেয়ে লম্বা) | 4 | 6 (সবচেয়ে বেশি) |
| 4 | wastelands | Campaign 4 | 64×96 | 3 | 37% | 16 | 3/6 | 4/5 | 30,000 | 3 | 1 |
| 5 | a new home | Campaign 5 | 64×96 (width −32 forced) | 4-এর 66% | 33% | 19 | 3/7 | 5/7 | 30,000 | 2 | 1 |
| 6 | a new home | Campaign 6 | 96×96 | 4 (100%) | 35% | 29 | 3/7 | 6/9 | 7,500 (সবচেয়ে ছোট) | 3 | 2 |
| 7 | the end (piece নাম great lake) | Final? UNKNOWN | 96×64 | 5 | 35% | 25 | 3/7 | 5/8 | 30,000 | 3? | 0 |
| 8 | desert pass | Custom-only | 80×80 | 6 | 29% | 20 | 3/7 | 5/8 | 30,000 | UNKNOWN | — |
| 9 | forest belt | Custom-only | 96×48 | 7 | 32% | 24 | 3/7 | 4/7 | 30,000 | UNKNOWN | — |
| 10 | slaughter | Custom-only | 48×96 | 8 | 38% | 21 | 3/7 | 6/8 | 30,000 | UNKNOWN | — |
| 11 | plot of land | Custom-only | 64×64 | 9 | 43% | 19 | 3/7 | 6/9 | 30,000 | UNKNOWN | — |

সব size/piece/blocked/enemy/wave/duration সংখ্যা PROVEN (exact RLE re-decode + data table)। Hard-এ wave base/max +1, skill cap বেশি, q≤6-এ interval কমে; q=7–11-এ interval কমে না।

**Win/lose (PROVEN):** flag bit1 = সব enemy building ধ্বংসে win (শুধু q=1,4,6); bit2 = player building slot 1 ধ্বংসে lose (q=3 ছাড়া সব; slot 1 কোন building UNKNOWN); population 0 হলে সবসময় lose। q=0,2,3,5-এর win scripted event থেকে (মোট 21 event, প্রতিটার কাজ UNKNOWN; q=3-তে chief-alive check, q=2/q=4-এ timer আছে — PROVEN)। Verdict ~40 tick পরে।

**Starting villagers/buildings/resources: UNKNOWN।** Per-level setup table আছে (record `250+q`, entry count q অনুযায়ী 10/27/52/35/60/67/60/70/62/65/61/60, প্রতি entry 5 byte INFERRED) কিন্তু ভেতরের অর্থ decode হয়নি। Record 263 (22 byte/level) ও 273–278-ও UNKNOWN। Spawn tile 175–179 (type 1–5, arg `[20,20,20,15,25]`) mechanism PROVEN, কোন type কী বসায় UNKNOWN; q=3-তে একটাও নেই।

Level one-liner:
- q0 outside 40×32 — tutorial, enemy build করে না, ছোট wave gate দিয়ে।
- q1 outside 64×48 — প্রথম আসল mission, time limit নেই, destroy-all win।
- q2 revenge 64×80 — বড় map, scripted win, timer।
- q3 escape 64×64 — যুদ্ধহীন, সবচেয়ে blocked, সবচেয়ে লম্বা, chief বাঁচানোই সম্ভবত মূল (INFERRED)।
- q4 wastelands 64×96 — destroy-all win, মাঝারি enemy।
- q5 a new home 64×96 — scripted win, win-advance anomaly আছে।
- q6 a new home 96×96 — সবচেয়ে বড় map, সবচেয়ে শক্ত enemy (M=29), সবচেয়ে কম সময়।
- q7 the end 96×64 — final/custom দ্বৈত ভূমিকা, role UNKNOWN।
- q8 desert pass 80×80 — সবচেয়ে খোলা (29% blocked) custom।
- q9 forest belt 96×48 — চওড়া custom।
- q10 slaughter 48×96 — সরু লম্বা custom।
- q11 plot of land 64×64 — custom; mod-এর জন্য সবচেয়ে নিরাপদ slot (শেষ piece, campaign-এ ভূমিকা নেই — PROVEN reasoning)।


---

## 2. Core systems

### 2.1 Game loop, UI, controls
- Loop (PROVEN): pause/music check → logic → draw off-screen → repaint → sleep; target 50 ms ≈ 20 ticks/sec (অন্য mode-এর interval UNKNOWN)। Animation counter 8 tick, আরেকটা 120 tick-এ reset। প্রতি 6 tick-এ periodic trigger (resource/time accounting INFERRED)।
- Startup: THQ logo ~1s → Gear Games logo ~2s → title ~2s → menu। Main menu: play/help/options/about/more games/exit; pause: resume/save/load/quit; options: music, hints, difficulty easy/hard।
- Controls (PROVEN): D-pad বা 2/4/6/8 cursor, 5/centre select, left softkey build menu, right softkey close/pause, 1/3/7/9 group, 0 group 0; centre ধরে রাখলে area/group select। Tile 22×16 px, camera 11×18 tile, half-tile smooth scroll।
- Cheat (PROVEN sequence): `8,7,3,9,1` তারপর 7 = প্রথম 5 resource +100 (999 cap), 9 = instant win, 1 = unlock, 3 = unit death রোধ (medium confidence, community report)। Zisan-এর manifest-এ `Cheat-Support: Off` — community বলছে manifest `on` করলে কাজ করে (CONFLICT docs-এ off/on দুটোই)।
- Weather/season/day-night নেই (PROVEN অনুপস্থিতি)। Random seed fixed `Random(1L)`।

### 2.2 Villagers — needs ও অভ্যাস (habits)
- Max 50/tribe, parallel array (object নয়), field: position, age, gender, HP, task, 2 combat + 7 civilian skill, speed, 3 need meter, role।
- Age: player villager প্রতি 125 tick, enemy প্রতি 50 tick-এ বয়স বাড়ে; adulthood 12 (এর নিচে কাজ পারে না); age 100-এ max HP 0 = মৃত্যু। HP/tick = `rec97[age] + rand − 2`, clamp `rec98[age]` (99 পর্যন্ত)।
- Needs (0–99): happiness/mood, hunger, tiredness (label INFERRED)। Hunger/tiredness কমে, villager নিজে eat/rest-এ যায়; mood কমলে কাজ refuse করে ("leave me alone, tyrant! i'm depressed")। Kitchen না থাকলে starvation warning। Decay rate/threshold UNKNOWN।
- অভ্যাস: idle হলে wander, ফুল তোলা, chat, eat, sleep (review + text PROVEN); task 69 idle/return home, 87 dismiss/flee, 105 player-held।
- Procreation: opposite-sex pair, যথেষ্ট mood → hut (task 109→110→111), birth counter 3 হলে age 2 child; task 17 newborn, 107 child। Nursery child-কে animal/enemy থেকে বাঁচায়; wild animal child খেতে পারে, enemy child steal করতে পারে (text PROVEN, হার UNKNOWN)।
- Disease: flag আছে, পাশের tile-এ ছড়ায় (INFERRED), task 96/97 disease-সংক্রান্ত; sanctuary-তে shaman heal/spell। Formula UNKNOWN।
- Chief মারা গেলে নতুন chief বাছতে হয় (PROVEN)। নাম ~122টি random (CONFLICT 122/124)।

### 2.3 Roles / jobs
10 role index (PROVEN সংখ্যা, order INFERRED): villager, warrior, chief, shaman, cook, armourer, DJ, scout, guard, child। Job task = `44+role` (role 0–6)। Damage bonus by role `[1,1,2,3,5,3,0,0,0,0]`। নির্দিষ্ট building-এ নির্দিষ্ট role লাগে (cook→kitchen, shaman→sanctuary, armourer→armoury, DJ→disco)। Role 9 child নাকি unemployed — CONFLICT।

### 2.4 112 task codes (grouped)
Mechanics (PROVEN): task বদলালে progress reset, duration record 38 (বেশিরভাগ 1; 51–91 ইত্যাদি 0 = untimed state; 5–9/92/93/106 = −18 entity-field duration), movement class record 39 (0 move-to-target 47টি, 1 stationary 38টি, 2 other 27টি), category record 41 (17 category, নাম UNKNOWN), priority record 43, mood delta record 51 (−3..+6), period/chance record 50/52 (127 = sentinel), completion effect record 45–47+64 (bit অর্থ UNKNOWN), material consumption record 71/72/73।

| Code | অর্থ | Evidence |
|---|---|---|
| 0–4 / 5–9 | go-to + interact (effect type 1 / 2) | INFERRED |
| 10–16 | resource gathering family (কোনটা কোন resource UNKNOWN) | INFERRED, 12 assigned PROVEN |
| 17 / 107 | newborn / child | PROVEN |
| 19–26 | work family | INFERRED |
| 28–43 | spell/skill family | INFERRED |
| 44–50 | job tasks (44+role) | PROVEN |
| 51,55,57,58,59 | building-linked/worker (57,59 PROVEN) | mixed |
| 69 / 87 / 105 | idle-return home / dismiss-flee / player-held | PROVEN |
| 77–85 | combat/formation (79,80,83,85 PROVEN) | mixed |
| 92,93 (+106?) | wild animal attacker | PROVEN (106 CONFLICT) |
| 94 / 95 / 96 / 97 | fetch / clear building flag / mood99+disease / disease list | PROVEN |
| 109–111 | mate sequence | PROVEN |
| বাকি ~35টি | UNKNOWN (18,27,52–54,56,61–68,70–76,81,82,86,88–91,98,100–104,106,108 ইত্যাদি) | UNKNOWN |

Eat/sleep-এর exact code, কোন gathering কোন resource — UNKNOWN। নতুন habit যোগের জন্য এই UNKNOWN slotগুলোই প্রথম খোঁজার জায়গা, কিন্তু slot ফাঁকা মানেই ব্যবহারযোগ্য নয়।

### 2.5 Buildings (12টি, সব PROVEN সংখ্যা)
Cost A/B/C = stock[2]/[3]/[4] (wood/stone/bones order UNKNOWN)। Max level 3, L3-তে সবার HP 90 (data oddity)।

| # | Building | কাজ | Size | HP L1/L2/L3 | Build A/B/C | Upgrade A/B/C | Worker | Mood L1/L2/L3 |
|---|---|---|---|---|---|---|---|---|
| 0 | Armoury | weapon তৈরি | 3×2 | 40/55/70 | 10/5/0 | 20/10/0 | 3 | −1/0/+1 |
| 1 | Gym | melee training | 5×4 | 70/100/90 | 15/15/0 | 40/30/0 | 7 | 0/0/0 |
| 2 | Hut | rest, procreate, living space +4 (cap 50) | 2×2 | 25/40/90 | 5/10/0 | 15/5/0 | 3 | 0/+2/0 |
| 3 | Chief's hut | chief-এর ঘর | 4×4 | 120/70/90 | 50/50/0 | 30/20/0 | 5 | 0/0/0 |
| 4 | Kitchen | খাওয়া, cook লাগে | 4×3 | 60/80/90 | 10/20/0 | 30/20/0 | 5 | 0/+2/0 |
| 5 | Range | throwing training | 6×4 | 70/100/90 | 15/15/0 | 40/30/0 | 7 | 0/0/0 |
| 6 | Store | resource/weapon জমা | 3×3 | 50/70/90 | 18/18/0 | 25/20/0 | 5 | 0/0/0 |
| 7 | Disco | mood, DJ লাগে | 5×4 | 90/110/90 | 10/25/0 | 30/25/0 | 6 | +2/+3/0 |
| 8 | Sanctuary | shaman heal/spell | 3×3 | 50/60/90 | 10/0/10 | 0/20/10 | 3 | 0/+1/0 |
| 9 | PIA centre | scout training (বেশি দেখে, hide) | 4×4 | 60/80/90 | 10/15/0 | 30/15/0 | 5 | 0/0/0 |
| 10 | Nursery | child সুরক্ষা | 4×4 | 40/50/90 | 10/5/0 | 20/10/0 | 3 | 0/0/0 |
| 11 | Tower | guard, throwing attack | 1×1 | 50/70/90 | 10/10/0 | 10/10/0 | 2 | 0/+1/0 |

Traps (type 20–22): net 10/0/0, spring 10/5/0, pit 5/10/0 (damage/radius UNKNOWN)। Construction proxy type 12–19, type 23–25 UNKNOWN। Marketing-এ "13 building" বলা হয় (sandpit সহ) — code-এ 12 + traps; sandpit সম্ভবত range-এর পুরনো নাম (INFERRED)। Repair/upgrade cost progressive, demolish আছে।

### 2.6 Resources, weapons, combat
- Resource: food, wood, stones, bones + weapon stock; stock array 26 short (CONFLICT 25/26), cap 999 (শুধু পুরনো doc)। stock[0]=food INFERRED, [11] population, [14] buildings, [16] living space, [24] score। Production rate UNKNOWN। Video/remake HUD-তে starting stock দেখা যায় 10 food / 20 wood / 10 stone / 5 tools (custom/Green Valley context)।
- Weapon নাম 6টি: club, stone, spear, stone axe, bone mace, tomahawk; projectile type মাত্র 3টি, gravity factor `[25,30,40]`, কোন নাম কোনটা UNKNOWN।
- Melee damage (PROVEN): `(meleeSkill/3 + roleBonus) × (rand(11−defense)+defense)/10`। Throw bonus by skill `[1,1,1,2,2,3,3,4,6,8]`। Defence-এর উৎস UNKNOWN।
- Training: gym melee, range throwing, PIA scout, sanctuary spell; gain rate UNKNOWN।
- Commands: "call to arms!", "form up!" (PROVEN), formation bonus UNKNOWN।

### 2.7 Enemy AI, fog, save, music, language, difficulty
- Enemy পূর্ণ AI tribe: নিজে build/upgrade/repair (HP < max/4 হলে repair), per-level build order (record 243–247), role table, wave attack (continuous নয়)। Wave size `x=clamp(base+tick/growth/1000,0,max)`, attackers `x/2+rand(x+1)`; timing `aQ=(interval−reduction×difficulty)×100`, next `tick+aQ/4+rand(aQ×3/2)`; waypoint প্রতি 150 tick। Attacker adult, skill ≥ cap/2। Wild animal attack + child theft আছে।
- Fog of war: visibility bitmask আছে (INFERRED), radius/explored-memory UNKNOWN; tower/scout বেশি দেখে (text PROVEN)। Video-তে black unexplored area স্পষ্ট — fog আছে নিশ্চিত, mechanics নয়।
- Save: `t0` settings/progress, `t1` campaign, `t2` custom; পুরো 96×96 map 3 layer, 100 villager, 60 building, resource, camera, score। Autosave শুধু mission end/win-এ।
- Music: `sa`-তে 5 MIDI (8014/6315/5648/3405/3234 byte), SFX নেই; random/phase অনুযায়ী বাজে (INFERRED)।
- Language: folder 0–4 = EN/FR/IT/DE/ES, প্রতিটিতে `s` UI 229, `t` help 72, `d0` story 236 piece। Selection screen সবসময় English।
- Difficulty easy/hard: proven প্রভাব শুধু wave size/skill/interval-এ; অন্য প্রভাব UNKNOWN।


---

## 3. Data architecture

### 3.1 JAR layout (Zisan-এর v0.0.20, নিজে inspection করা)
42 entry: `META-INF/MANIFEST.MF` (MIDP-2.0/CLDC-1.0, main `tribes`, vendor THQ, Created-By Metaflow, Cheat-Support Off, GameUrl en/de/fr/es/it), 7 class (`tribes` 1,268; `f` 100,026; `b` 123,805; `c` 9,071; `e` 5,799; `a` 2,097; `d` 1,360 byte), language folder `0`–`4` (`d0`/`s`/`t` প্রতিটিতে), `a` 18,842, `ma` 42,381, `pd0` 96,929, `pi0` 47,562, `pi8` 83,330, `pi9` 8,597, `sa` 26,616, `l0`/`l1`/`l2` logo/title, `icon.png`। (বাড়তি দুইটা Polish .txt আছে — archive-এর অংশ নয়, public share নিষেধ।)
Target build (240×320)-এ `pi0` 62,502, `pi8` 129,809 — Zisan-এর sprite pack ছোট, অর্থাৎ ছোট resolution variant (INFERRED)। `l3` advert file Zisan-এর JAR-এ নেই।

### 3.2 Class roles (PROVEN)
`tribes` MIDlet entry; `d` splash/loading; `f` main game (Canvas, loop, input, render, save/load, map loader); `b` world logic (villager/building/economy/combat/enemy AI, win/lose `ak()`); `e` resource loader; `c` text/language loader + bitmap text; `a` MIDI player। Decompiled মোট ~13,418 line (f 6,680, b 5,805)।

### 3.3 `/a` records (PROVEN format)
312 record, `[u16 LE length][blob]` interleaved, blob মোট 17,638 byte, শেষে 5 trailing group। Record 0–279 game data, 280–311 font। ~150 record-এর অর্থ UNKNOWN।
Key records: tasks 26–52 (+53 distance, 64 effect, 71–73 consumption, 76 need-icon); buildings **138** (24 row × 26 col: size row 4/5, HP 7–9, upgrade cost 10–12, build cost 13–15, mood 21–23), worker capacity 80 (INFERRED), HP ladder 83/84; villager age/HP 97/98; combat 102 role bonus, 124 throw bonus, 79 weapon-by-task, 159 gravity; maps 149 size, 150 cursor, 197 RLE control, 248 level→piece, 249 custom list, 250–261 setup, 262 counts, 263 per-level table; enemy 206–215 waves, 216 duration, 217 gate, 220–232 roles, 233–240 rally/path, 241 AI interval, 243–247 build order, 264–272 spawn/trap/sanctuary; win/lose 279 flags, scripted events 286–302।

### 3.4 `ma` map format (PROVEN)
10 piece, offset `{0,2545,6965,10649,15487,22633,27261,31708,35466,39214}`। Byte <250 literal tile; 250+k run (record 197: lengths `[4,4,2,2,2,2]`, values `[3,0,43,6,3,0]`)। Base tile ≤8-এ load-এ random jitter — re-encode byte-identical হবে না, play-identical হতে হবে। Tile 0 open, 43 common obstacle, 175–179 spawn type 1–5; blocked tile list `pd0` b[9] bit13 থেকে। **Tile ID → ছবি (grass/water/forest) mapping UNKNOWN** — নতুন map design-এর সবচেয়ে বড় অজানা। Camera tribe follow করে; record 150 cursor tribe-এর ওপর না বসালে fog-এ black screen (PROVEN)।

### 3.5 `pd0` ও text
`pd0` = graphics/animation/sprite table (PROVEN, পুরনো "balance" দাবি superseded): header byte 11 + 11 BE short table + 25 byte table; tile property/blocked, sprite group/offset, frame data। Balance প্রায় সব `/a`-তে।
Text: `s` UI (building নাম 0–11, weapon 12–17, map নাম 82–91, villager নাম 106–227), `t` help/message 72, `d0` story/tutorial/cutscene 236। Accent replacement code-এ রাখা।

### 3.6 Zisan-এর variant-এর প্রভাব
`ma`/`a` size target-এর সমান → map/balance tooling চলার সম্ভাবনা বেশি (byte-identical কিনা hash ছাড়া বলা যাবে না)। `pd0` 61 byte ছোট + sprite pack ছোট → Keitaro parser-এর hardcoded `pd0` table length Zisan-এর file-এ misalignment করবে; আগে diff করে কোন table ছোট তা বের করতে হবে। Repack test-এ ঠিক এই assert-এ আটকেছিল (96,929 ≠ 96,990)। Graphics original রাখলে এই variant-এর sprite-ই থাকবে।

---

## 4. Changeability map (Zisan-এর plan-এর জন্য)

### 4.1 Data edit দিয়েই হবে (bytecode ছোঁয়া ছাড়া)
- **নতুন level/map**: বিদ্যমান q slot-এ (সবচেয়ে নিরাপদ q=11 plot of land, তারপর custom q=8–10) নতুন tile layout, size (96×96-এর মধ্যে), নাম, win/lose flag বসানো। Green Valley repack load/play proven (target build-এ)।
- **Scenario setup**: enemy M, wave base/max/growth/skill/interval, AI build order/position, rally/path, trap chance, duration, spawn cursor — সব per-level data।
- **Balance**: building cost/HP/mood/worker, trap cost, age/HP curve, damage/throw table, task parameter (duration/priority/mood/chance/threshold — semantics না বদলে)।
- **Text**: level নাম, message, villager নাম, translation (piece count/index ঠিক রেখে)।
- **Building variant**: বিদ্যমান type-এর ওপর নতুন মান (যেমন Large Hut example); size বদলালে proxy footprint ঝুঁকি।
- সতর্কতা: signed byte (>127 negative), piece length/offset hardcoded জায়গা, setup table (250+q) অর্থ UNKNOWN বলে starting villager/building বদলানো এখনো data-edit-এ নিশ্চিত নয় — আগে decode করতে হবে।

### 4.2 Bytecode patch লাগবে
- Custom unlock (1-byte patch proven), q=5 win anomaly fix, cheat enable।
- সত্যিকারের বাড়তি level slot (q=12+), বাড়তি building/weapon/role/task type, cap বাড়ানো (50 villager/30 building/96 map)।
- **নতুন habit/AI আচরণ** (নতুন task semantics, নতুন need, নতুন enemy আচরণ) — obfuscated `f`/`b` class-এ patch, সবচেয়ে কঠিন অংশ।
- Menu/UI বদল, নতুন language folder, save format, resolution/layout, fog/pathfinding formula, hut living-space নিয়ম।

### 4.3 Effectively fixed (original logic/graphics শর্তে)
- Core simulation architecture, task state machine, sprite/graphics (Zisan রাখতে চায়), 21 scripted event-এর অসম্পূর্ণ decode, ~150 unknown record, tile→ছবি ও spawn-type অর্থ না বুঝে বদলানো যাবে না।
- টানাপোড়েন স্পষ্ট: "logic/content একদম বদলাবে না" + "নতুন level/task/habit" — দুটো একসঙ্গে পুরোপুরি হয় না। বাস্তব সমঝোতা: engine/logic/graphics original, content data-level-এ নতুন (map/scenario/balance/text), habit শুধু parameter পর্যায়ে — এর বেশি চাইলে bytecode patch-এর সিদ্ধান্ত Zisan-কে নিতে হবে।

---

## 5. শেষ ধাপের build route (পরে, সংক্ষেপে)

1. **Emulator wrapper (সবচেয়ে exact)**: Android-এ J2ME Loader-ভিত্তিক, PC-তে FreeJ2ME-ভিত্তিক; user নিজের JAR import করবে (BYOG)। Logic/graphics হুবহু, D-pad cursor-ই থাকবে। APK/.exe দুটোই সম্ভব।
2. **KewunGTA recomp (.exe, released)**: decompile→C++, mouse control, BYOG, Visual Studio 2012 build, campaign untested, Zisan-এর variant-এ unverified, repo-তে license নেই (derived code copy ঝুঁকিপূর্ণ)।
3. **libGDX + Kotlin reimplementation (Keitaro plan)**: নিজের engine, BYOG on-device extract, touch-first, JSON mod loader; desktop থেকে .exe-ও। Fidelity decode-এর ওপর নির্ভরশীল — spawn/fog/scripted unknown থেকে যাবে।
ক্রম: exact খেলা = emulator; PC mouse = recomp (match যাচাই সাপেক্ষে); publishable নিজের project = libGDX।

**GitHub legal boundary:** নিজের code/tools/docs/mod JSON/original art publish OK। Original JAR, extracted asset (sprite/MIDI/text/`ma`/`a`/`pd0`), decompiled Java, JAR থেকে convert করা dump publish করা যাবে না — THQ/Gear Games copyright, "abandonware" legal status নয়। BYOG pattern: repo/APK-তে game data নয়, runtime-এ user-এর JAR। Unofficial/fan disclaimer রাখা উচিত।

---

## 6. Internet / YouTube cross-check

### 6.1 Video ও community source
- Tutorial gameplay (1h11, Spanish desc.): https://www.youtube.com/watch?v=Q8sNSp_EanQ
- Level 1 Outside (48m): https://www.youtube.com/watch?v=Pt7fQu3zLVE — একই channel-এ Level 2/3/5 (Revenge/Escape/A New Home) আছে বলে report, exact URL যাচাই হয়নি।
- Lunacy gameplay (1h08): https://www.youtube.com/watch?v=vYAT1ymMav4
- Spanish review: https://www.youtube.com/watch?v=PskMwSdpjzY
- J2ME Loader tutorial (Spanish): https://www.youtube.com/watch?v=aEnFsXIYJsM
- Preview (44s, 18 বছর পুরনো): https://www.youtube.com/watch?v=FoyCjc0Ww6s
- Pocket Gamer review (3/5): https://www.pocketgamer.com/prehistoric-tribes/review/
- Pocket Gamer announcement: https://www.pocketgamer.com/prehistoric-tribes/thq-wireless-goes-back-to-basics-with-prehistoric-tribes/
- Softpedia announcement: https://news.softpedia.com/news/Prehistoric-Tribes-Clubbing-On-Your-Mobile-77284.shtml
- Spanish description page (2009): https://damecien.blogspot.com/2009/09/juego-prehistoric-tribes.html
- Vietnamese community/gameplay: https://www.aow.vn/2020/06/java-bo-lac-thoi-tien-su-viet-hoa-gia.html ; Facebook gameplay part 2/3: https://www.facebook.com/reel/1272004648392584/ , https://www.facebook.com/reel/3019381838408253/
- Filipino retro gameplay (call to arms, enemy tower): https://www.facebook.com/reel/1473384748193731/
- Cheat discovery community post: https://www.facebook.com/groups/gamejavaid/permalink/2549549195539137/
- Keitaro docs (public): https://github.com/Keitaro0104/blueberry-prehistribes_code/blob/main/MA-MAPS.md
- Per-level walkthrough Revenge/Escape/Wastelands/A New Home/The End আলাদা করে খুঁজে পাওয়া যায়নি — video coverage tutorial + Level 1-এই বেশি, বাকি campaign প্রায় অনথিভুক্ত। Dedicated wiki/guide site নেই (search-qualified)।

### 6.2 মিল ও অমিল
**মিল:** Ice Age শেষে গুহা থেকে বেরোনো, hut→kitchen/store/armoury/gym ক্রম, resource gather/hunt/fish/cook, villager-এর নিজস্ব মন (wander/sleep/flower/chat/procreate), cannibal enemy wave, repair/rebuild চক্র, trap, training, fog-এ black unexplored area, "ENEMY SIGHTED!"/"WE'RE UNDER ATTACK!"/"CALL TO ARMS!", নামসহ villager (JUMBO/GUMBO ইত্যাদি), chief মারা গেলে নতুন chief, birth/death message — সব docs-এর সঙ্গে মেলে। Difficulty "gentle" (review) — wave সংখ্যার ছোট base-এর সঙ্গে সঙ্গতিপূর্ণ।
**অমিল/সতর্কতা:**
- Marketing সব জায়গায় "13 building" (sandpit সহ), code-এ 12 type + 3 trap — sandpit আলাদা building হিসেবে code-এ নেই।
- Video HUD-তে population "16/13" ধরনের সংখ্যা ও resource-এ "gold" label দেখা যায় (search summary) — আসলে living space-এর বেশি population ও bones/tool stock-এর ভুল পাঠ হতে পারে; docs-এর stock mapping-এর সঙ্গে সরাসরি মেলানো যায় না।
- Virmil reconstruction video-তে Mine/Hospital/Shrine/Arena building ও "release water" spell choice দেখা যায় — এগুলো fan remake-এর যোগ, original-এ নেই; original structure ধরে নেওয়া যাবে না।
- Bộ Lạc Online remake-এর starting stock 10/20/10/5 ও desert map multiplayer — remake-এর মান, original custom-এর সঙ্গে মিল থাকলেও প্রমাণ নয়।
- Cheat: community বলছে manifest Cheat-Support on করলে 8,7,3,9,1 sequence কাজ করে — docs-এর off/on CONFLICT-এর ব্যবহারিক সমাধান এটাই হতে পারে, Zisan-এর JAR-এ test হয়নি।

---

## 7. Zisan-এর plan-এর জন্য open question

1. প্রতি level-এ scenario কী হবে — কোন q slot বদলাবে, নাকি campaign-এর গল্পই নতুন করে সাজাবে?
2. Map size কত বড় (96×96 cap-এর মধ্যে), blocked/খোলা অনুপাত, নদী/পাহাড়ের মতো layout চাই কিনা — tile→ছবি mapping আগে decode করতে হবে।
3. Enemy কেমন: wave সংখ্যা/শক্তি, AI village বড় হবে নাকি শুধু wave, q=3-এর মতো যুদ্ধহীন level থাকবে কিনা।
4. নতুন habit বলতে ঠিক কী — existing task-এর parameter বদল, নাকি সত্যিকারের নতুন আচরণ (bytecode patch-এর সিদ্ধান্ত)?
5. Win/lose শর্ত প্রতি level-এ: destroy-all, survive timer, chief বাঁচানো, resource লক্ষ্য?
6. Starting villager/building/resource কত — setup table decode না হলে এই অংশ সীমিত থাকবে, decode-এ সময় দেবে কিনা।
7. Difficulty: easy/hard-এর পার্থক্য শুধু wave-এ থাকবে নাকি আরও বাড়বে?
8. নাম/গল্পের ভাষা: English নামই থাকবে, নাকি Bangla নাম/text যোগ হবে (text data-edit-এ সম্ভব)?
9. শেষ build কোনটা আগে: APK (emulator wrapper) নাকি .exe (recomp/wrapper), আর GitHub repo-তে শুধু নিজের code/docs/mod থাকবে — এই legal সীমা মেনে চলা হবে তো?
10. Original logic/graphics অপরিবর্তিত শর্তের সীমা কোথায় — data-level নতুন content পর্যন্ত, নাকি প্রয়োজনে ছোট bytecode patch (unlock/anomaly fix) চলবে?

## 8. Docs-এর conflict সারসংক্ষেপ
- `pd0` balance (পুরনো) vs graphics/animation (সংশোধিত, গ্রহণযোগ্য)।
- Tutorial q=0 (MA-MAPS, শক্ত প্রমাণ) vs PD0-র "level 3 tutorial" মন্তব্য (q=3 enemy-হীন escape দিয়েই ব্যাখ্যা হয়)।
- Great Lake বনাম The End একই q=7/piece 5; custom menu-তে display নাম unsettled।
- Stock 25 vs 26, cap 999 অনিশ্চিত; task 106 proven vs unknown; role 9 child vs unemployed; cheat-support off vs on; tick rate ~20 INFERRED পর্যায়ে।

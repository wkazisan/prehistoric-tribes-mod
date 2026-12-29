# OpenCode + FreeAI Analysis যাচাই — Prehistoric Tribes (fix-v7)

তারিখ: 29 Dec 2026। OpenCode ফাইল: `/tmp/opencode-final1.md` (দাবি source JAR **v0.1.28**)।
FreeAI ফাইল: `~/workspace/user/files/freeai.md` (nemotron-3.5-lightning-free, আমাদের Godot code পড়ে audit)।
আমাদের JAR **v0.0.20**; যেখানে সংখ্যা আমাদের ফাইলের সঙ্গে হুবহু মিলেছে সেখানে version পার্থক্য সত্ত্বেও claim গ্রহণ করা হয়েছে।
Evidence: `analysis/` (STAGE0, VILLAGERS, GAME-STRUCTURE, ENEMY-AND-CODEMAP, LOGIC-AUDIT-V2, FIX-V5, CLAUDE-ANALYSIS-CHECK), decompiled `b.java`/`f.java` (local), binary parse (`/a`, `pd0`), current `repo/game/scripts/main.gd`।

PLAN override সবসময় প্রযোজ্য: 4× map, idle stand still, minimap click, enemy attack 40 বছরের আগে নয়, marriage age 14, hut capacity 10, shop free, population cap নেই, 1 minute = 1 year।
মৌলিক নিয়ম (Zisan): নতুন সিস্টেমও hunger/tired/mood, skills, worker role/capacity, gather→carry→store→use, building capacity, age/disease, damage, breeding condition মেনে চলবে।

---

## অংশ ১ — OpenCode

### ✅ Accepted (প্রমাণিত, code-এ আছে/রাখা হয়েছে)

| Claim | Evidence |
|---|---|
| Class roles (tribes/d/e/c/a/f/b ভাগ) | decompiled file structure, GAME-STRUCTURE |
| Text pack 229 / 72 / 236 entry | `/0/s`, `/0/t`, `/0/d0` parse |
| Map 96×96, tile 22×16 | STAGE0, pd0 |
| Slot 50 people / 30 building per tribe | occupancy code; PLAN অনুযায়ী cap ফেরত আনা হয়নি |
| Occupancy code (1–50 / 51–100, negative marker) | tile layer parse |
| Entity field offset (age/sex/HP/hunger/task/home ইত্যাদি) | field_map + b.java |
| Adult age 12 | VILLAGERS; marriage PLAN 14 আলাদা |
| Pairing: 10 slot/pair cap, hut occupant ≤1, mood ≥75, cooldown 750 ticks | b.java breeding; code-এ `breed_cooldown` 37.5s |
| rec138 24×26: building size/HP | সরাসরি parse, CLAUDE-ANALYSIS-CHECK §3 |
| Wave budget rec206/208/210/212 | ENEMY-AND-CODEMAP |
| Save t0/t1/t2 slot | f.java save/load |
| Cheat flag আছে | f.java (detail নিচে rejected) |
| Pathfinding 3 variant | b.java |
| Tick 120 / 50 (mode অনুযায়ী) | f.java loop; PLAN 1min=1year রাখা |

### ❌ Rejected (ভুল, implement করা হয়নি)

| Claim | আসলটা |
|---|---|
| 13 levels | **12 level, q0–q11** (নাম 10টা, q1/q5/q6 repeat) |
| Original-এ farming আছে | **নেই** — rice farming আমাদের PLAN mod |
| Resource boost 5000 periodic | একবারের enemy weapon grant (rec277 axe, rec278 bone mace+tomahawk) |
| stock[0]=food, [1..4] cap 999 generic | 0 cooked, 1 raw, 2 wood, 3 stone, 4 bones, 5–10 weapons; cap শুধু player stock 1–4 |
| Hunger threshold <100 | eat/sleep **≤20**, mood ≤5 হলে ≤50, disco mood ≤30 |
| Newborn age 0 | **age 2** |
| `void_c` = birth | child-stealing transfer (task 107 carry) |
| sex 0=female | **0 male, 1 female** |
| type/subtype/behavior label (2828/6464/6565) | 2828 task, 6464 resume, 6565 weapon, 2929 anim |
| Flag meaning বানানো (0x04 disease, 0x08 inside, 0x10 protection, 0x40 wave/call) | প্রমাণ নেই, বাদ |
| Attack period/strength flag | rec124 skill table + rec102 weapon bonus |
| Building row ভুল পড়া | row 0–2 inside cap, 10–12 upgrade cost, 13–15 build cost, 21–23 mood bonus |
| HP 8688 | field offset ভুল |
| pi0 31 record | **27 valid / 26** usable |
| ma offset | মেলে না |
| Save slot role | **t1 campaign, t2 custom** |
| Cheat detail | sequence **8,7,3,9,1** তারপর 1/3/7/9 |
| rec53 = path cost | distance class |
| Gather job 52/53 | gather job **10–16** |
| q0..6 / difficulty 0..2 | q0–11, difficulty easy/hard |
| block 250/263 uncertain বলা | আসলে proven |

### ❓ Uncertain (প্রমাণ নেই, implement করা হয়নি)

- Trap damage exact মান — বাদ (আগের সিদ্ধান্তই রাখা)।
- Armoury level অনুযায়ী weapon/trap menu gating exact (rec143/144) — নেই code-এ।
- rec245/246 — data ছাড়া implement নয়।
- Civilian skill কাজ করলে বাড়ে কিনা, skill gain exact rate।

---

## অংশ ২ — FreeAI

FreeAI আমাদের পুরনো Godot code (fix-v4-এর আগের অবস্থা) পড়ে audit করেছে; বেশিরভাগ priority v4–v6-এই fix হয়ে গেছে, তাই এখন **stale**। ওর বানানো formula (role bonus ইত্যাদি) ভুল।

### 12 priority — per-item অবস্থা

| # | FreeAI priority | অবস্থা | Evidence |
|---|---|---|---|
| 1 | Enemy waves attack করে না | ✅ আগেই done (v4/v5) | `_send_wave` fight task, wave budget x/2+rand(x+1), skill cap/filter; test: year-40 gate + wave active |
| 2 | Building worker slot ignored | ✅ আগেই done (v5/v6) | slot reservation `_building_occupants`, cap = min(worker cap, inside cap rec138), slot-0 role; test: kitchen assigned ≤5 |
| 3 | Children-কে work করানো যায় | ✅ আগেই done (v4) | age<12 order/assign refuse (`_action_order`, `_assign_worker`, `_order_at`) |
| 4 | Mood-refuse call-to-arms আটকায় | ✅ আগেই done (v5) + **আজ Form Up যোগ** | refuse শুধু `source=="player"`; Call Arms/Form Up source `"arms"` bypass |
| 5 | Inside-building state sprite লুকায় না | ⚠️ আংশিক/ইচ্ছাকৃত পার্থক্য | eat/sleep/deposit/work-এ `inside` set হয়, কিন্তু courtyard-এ worker **দৃশ্যমান** থাকে (original video অনুযায়ী, FIX-V5); FreeAI-র "hide sprite" প্রস্তাব rejected |
| 6 | Projectile combat missing (hitscan) | ✅ আগেই done (v5) + **আজ throwing skill fix** | real projectile, lead/parabola/landing impact, damage number; আজ damage-এ melee-র বদলে throwing (field1616) |
| 7 | Damage formula invented (building ×1.4, role bonus) | ❌ FreeAI formula ভুল; ✅ আসলটা আগেই done (v5) | melee: rec124[melee]+rec102[weapon]; projectile: throwing/3+rec102, defence factor; building/inside half, chief aura ×1.5 tribe-0; **roleBonus বলে কিছু নেই** |
| 8 | Gather/cargo missing | ✅ আগেই done (v4/v5) | tile 175–179 সব gather, cargo labour+2 cap 3 (chief ×3/2), exact node deplete, real-store deposit |
| 9 | Cook/eat broken (×7 cooked) | ✅ আগেই done (v4/v5) + **আজ eat-loop fix** | cook ঠিক +1/cycle, slot-0 cook only; আজ: খাবার না থাকলে mood +5 বন্ধ + loop guard + kitchen seat cap |
| 10 | Save/load incomplete | ✅ আগেই done (v5) + **আজ বাকিটা** | v2 round-trip chief/captured/waves/elapsed/next_id/nodes/camera; আজ breed_cooldown/enemy_stock_stage/verdict_timer + autosave game_over stuck fix |
| 11 | Level setup same big stock | ✅ আগেই done (v5) | level JSON stock (q0 zero, q11 wood20/stone10), q3 ঠিক 10 জন, carryover q0→q1/q5→q6 |
| 12 | Weapon crafting/shield/trap cost missing | ⚠️ আংশিক done (v5/v6) + **আজ cage worker** | craft chain armourer→store→villager, shield slot, pit trap 5w/10s worker place করে; net/spring trap + armoury-level menu gating এখনো নেই (uncertain) |

### Level setup / guaranteed full town

FreeAI বলেছিল `_finish_level_setup` জোর করে full town বসায় — সেটা **v5-এর আগের code-এর জন্য ঠিক ছিল, এখন outdated**। v5 থেকে: original level-এ forced full town/zamindari/+6 people/livestock/rice injection সরানো হয়েছে; building/stock/villager level data থেকে আসে (q0: 9 জন, 1 chief hut, zero stock; q11: 11 জন, church/byre নেই)। PLAN building (church/shop/byre/low-chief) buildable + enemy-AI goal, free pre-built নয়। Themed new map-এ full village থাকে — সেটা PLAN new content, labelled।

### Skills + enemy village AI (FreeAI audit-এর বাকি item)

- **Skills:** FreeAI-র "skill factor/role bonus" ধারণা ভুল। আসল: 9 skill (melee, throwing, labour, armourer, cook, dj, shaman, guard, scout), cap combat 5 / training L2-তে 7 / civilian+scout 10, weapon ছাড়া training নয় — v5/v6-এ done। আজ projectile damage-এ throwing skill বসানো হয়েছে (আগে melee ছিল)।
- **Enemy village AI:** FreeAI বলেছিল enemy শুধু idle থাকে — stale। v5 থেকে enemy build order (store→training→kitchen→armoury→tower…), repair/upgrade AI tick, free income নেই, walking raid/crop burn/cattle theft/spell, wave formula — done। আজ enemy build-এ placement validity (water/overlap/blocked) + pay-last এবং progressive upgrade যোগ হয়েছে।

### FreeAI rejected/uncertain সারাংশ

- ❌ Damage role-bonus formula, building ×1.4 দাবি (পুরনো code-এর), inside sprite hide প্রস্তাব, function/line map-এর অনেক নাম (`_ai_tick`, `_can_place`, `_spawn_wave` — code-এ এমন function নেই, বানানো)।
- ❓ ওর audit-এর যেসব জায়গায় original মান অনুমান করা — rec table দিয়ে যাচাই ছাড়া নেওয়া হয়নি।

---

## fix-v7 — আজ implement করা verified বাকি bug

1. **Carryover id remap:** spouse/spouses/home_id/chief_id/friend old→new map দিয়ে remap; carryover tribe-এর role/marriage re-assign বন্ধ (`carryover_applied`); building পুরনো জায়গা invalid হলে spiral করে valid footprint খোঁজে।
2. **Building placement validity:** footprint water/overlap/blocked/node/outside check (`_placement_reason`), player + enemy দুজনেই, **pay last**; bridge/trap-ও validity আগে।
3. **Eat loop:** খাবার না থাকলে mood +5-এর বদলে −5 + 20s loop guard; kitchen seat cap (inside cap 5/7, cook সহ)।
4. **Save/load:** breed_cooldown, enemy_stock_stage, verdict_timer/won, drum/disease timer, node/carcass accumulator save হয়; mission-end autosave load করলে game_over stuck আর নয়।
5. **Shaman baby magic:** breed cooldown, 10-pair cap, hut occupant ≤1, দুজনের mood ≥75, married, age 14–44 — সব মানে; refusal-এ medicine খরচ হয় না। Shaman auto baby magic-ও একই নিয়মে।
6. **Progressive upgrade:** worker কাজ করে, cost কাজের সঙ্গে সঙ্গে progressive pay, resource না থাকলে pause; **Cancel upgrade/repair** command (upgrade refund, repair HP থাকে)। Enemy upgrade-ও progressive।
7. **Form Up + Villagers/Info command:** action bar-এ দুটোই; Form Up formation-এ জড়ো করে (mood bypass), Villagers প্রতিবার পরের villager select + camera jump + info।
8. **Nursery graduation (PLAN 14):** 12 বছর হলে store-এ গিয়ে পছন্দের weapon নেয়; না থাকলে store-এ বসে অপেক্ষা করে।
9. **Cage/release worker:** click-এ instant নয়, worker গিয়ে cage/release করে; caged tiger-এর কাছে শিশুদের mood বাড়ে (PLAN 32)।
10. **Throwing skill:** projectile damage = throwing/3 + rec102 weapon bonus (আগে ভুল করে melee ছিল)।

**Implement করা হয়নি (unproven):** trap damage, armoury gating exact, rec245/246।

## Test

- `tests/run_tests.gd` — **TESTS PASS** (fix-v7-এর 10টা fix-এর নতুন assert সহ; throwing damage hp 100→92.5)।
- `tests/smoke_all.gd` — **SMOKE ALL PASS**, 20 level।

## Remaining (সৎভাবে বাকি)

- Net/spring trap craft/place, armoury level menu gating (rec143/144)।
- Enemy breeding cooldown rec273 আলাদা নয়।
- Civilian skill growth by doing uncertain; work base per task সরলীকরণ।
- Chief succession auto (PLAN chief-child), original player-chosen নয়।
- Inside capacity L3 row-0: PLAN-এর জন্য L3 capacity L2 মানেই রাখা।

---

## অংশ ৩ — Research bundle (50 file) যাচাই

Bundle: `research-bundle/` — RECONCILED (582 line), DEEP_ANALYSIS (400), SAVE_FORMAT_SPEC (82), metadata CSV (building/resource/map/save/evidence/text segments), EN/FR/DE/IT/ES text, javap bytecode, asset PNG।
**নিরাপত্তা:** bundle-এর JAR ও token-থাকা reference ফাইল repo/Drive/report-এ তোলা হয়নি; Polish txt ফাইল খোলাই হয়নি।

### ✅ Accepted
- 12 named building, 26 internal type (সব buildable নয়); 12 setup q0–q11, 10 map segment, 10 story নাম।
- Save RMS: t0 settings 10 byte, t1/t2 fixed 12,463 byte + sparse map overlay (marker −111..−122, delimiter 127); save_layout.csv offset যোগফল মেলে।
- EN text: ui_labels-এ command list (form up!/call to arms!/villagers/dismiss/back to work/upgrade/demolish/get out!/info/repair/cancel upgrade/cancel repair/unload/select a chief) — আমাদের command-এর সঙ্গে মেলে; help_text-এ 12 building description + thought message; story_tutorial 236 segment।
- Text প্রমাণ: **skill কাজ করলে বাড়ে** ("as a villager performs a task, the related skill grows") — আজ civil skill growth chance implement (cap 10, rate invented labelled)।
- Metadata CSV: building_catalog (hut capacity 4 original; PLAN 10 override), map_scenario_index offset (শেষটা 39214; OpenCode-র 39414 ভুল ছিল), resource_rules 4 core resource।

### ❌ Rejected / সংশোধন
- Bundle-এর "newborn age 0" ও "`void_c` = newborn creation" — আগের যাচাই অনুযায়ী newborn **age 2**, `void_c` child-stealing transfer।
- Save slot role bundle-এ "t1 full / t2 alternate, W-এর অর্থ অজানা" — যাচাই করা: **t1 campaign, t2 custom**; আমাদের save menu-তে slot 1 (campaign) / slot 2 (custom) label যোগ হয়েছে। Desktop JSON save রাখা হয়েছে (RMS binary PLAN desktop-এ দরকার নেই)।
- Species 0/2 নাম অজানা বলা ঠিক; saber-tooth inferred মাত্র।

### Implement (bundle থেকে)
- **Story intro:** EN story segment q0–q7-এ map করে level শুরুর আগে page (Next/Skip/Begin), custom map-এ story নেই, English only।
- **Help screen:** original building description + adapted controls, scrollable।
- **Thought/UI message:** mood refuse ("leave me alone, tyrant!"), child labour, building ready + "we need a cook/armourer/dj/shaman", enemy sighted, we're under attack, building is lost, need resources।
- **Menu art:** title_art + background_pi8 main menu/story-তে, icon + Gear Games + THQ Wireless logo About-এ; carrier/Orange ad ব্যবহার হয়নি।
- **pi0/pi9 যাচাই:** current asset-এ icon আলাদা করে extract করা (72 PNG: task bubble/cat, HUD, weapon, mood, rank) আর tiles_exact 243 tile — sheet (pi0 128×136, pi9 76×111) reference মাত্র, missing tile নেই; নতুন task (upgrade/cage/release/graduate) glyph icon ব্যবহার করে।
- **javap যাচাই:** b/f javap (মোট ~90k line) class ভাগ ও save path-এর সঙ্গে মেলে; Polish txt/class-bin-এর বিষয়বস্তু ব্যবহার করা হয়নি।
- Screenshot proof: `repo/screenshots/fix-v7-menu.png`, `fix-v7-story.png`, `fix-v7-help.png`।

---

## অংশ ৪ — OpenCode2 (opencode1-এর supersede, final section যাচাই)

নতুন/সংশোধিত দাবি:
- ✅ **No standalone farming** — এবার ঠিক বলেছে; rice আমাদের PLAN mod-ই থাকে।
- ⚠️ **Damage formula section:** skill/3 + bonus, distance divisor, building half, inside half — আকার ঠিক, কিন্তু "behavior bonus/flags&7 attack period/strength from spawn flags" এখনো ভুল label (আসল rec124 + rec102, field1616 throwing)। আমাদের code আগের verified formula-তেই আছে।
- ✅ **No numbered wave list** — ঠিক; wave budget rec206/208/210/212 formula-ই আছে, numbered schedule নেই।
- ✅ **Save format spec** — bundle SAVE_FORMAT_SPEC-এর সঙ্গে মেলে (t0 10 byte, t1/t2 12,463 + sparse overlay); slot role-এ t1 campaign/t2 custom আমাদের verified মান।
- ✅ **Upgrade proof** — builder লাগে, progressive; আমাদের fix-v7 progressive upgrade-এর সঙ্গে মেলে।
- ❌ এখনো ভুল: flag meaning বানানো, gather job 52/53 (আসল 10–16), difficulty 0–2 (আসল easy/hard), attack period/strength flag।

## অংশ ৫ — External audit (8 bug) per-bug রায়

Audit আমাদের code-এর 4010-line অবস্থা (fix-v6) মেপে করেছে; branch `master` দাবি ভুল — আমাদের push `main`-এ যায়। Godot 4.3 project, আমরা 4.8 দিয়ে build করি। Patch file দেওয়া হয়নি, নিজে implement করা হয়েছে।

| # | Bug | রায় |
|---|---|---|
| 1 | শত্রু পুরো শেষ করলে জয় আসে না | ✅ Accepted, fix: `enemies_at_start` |
| 2 | Wave timer double decrement | ✅ Accepted, fix: generic loop-এ wave বাদ |
| 3 | পানি/overlap-এ building | ✅ আগেই fix-v7-এ (`_placement_reason`, pay last); audit-র clear-footprint-এর বদলে reject রাখা — গাছ/নোডের ওপর বসানো যায় না |
| 4 | Eat loop mood+5 | ✅ আগেই fix-v7-এ (mood −5 + loop guard + seat cap) |
| 5 | Enemy upgrade stuck return | ✅ Accepted, fix: worker না থাকলে build order-এ এগোয় |
| 6 | Save-এ breed/enemy_stock/enemies_at_start নেই | ✅ breed/enemy_stock fix-v7-এ, enemies_at_start এখন যোগ |
| 7 | Fishing-এ spear লাগে না | ✅ Accepted, fix: spear equip/stock না থাকলে original thought |
| 8 | Max skill-এও training-এ আটকে | ✅ Accepted, fix: cap-এ leave |
| ছোট | Carcass node overwrite | ✅ fix: পাশের free tile খোঁজে |
| ছোট | Hut sleep cap | ✅ fix: occupant ≥10 হলে বাইরে ঘুম |
| ছোট | Kitchen seat | ✅ fix-v7-এ আগেই |
| ছোট | Minimap refresh 0.7s | ⚠️ রাখা হয়েছে (fog-এর সঙ্গে sync; বড় map-এ ঝাঁকুনি playtest-এ দেখতে হবে) |
| ছোট | wave_active timeout | ✅ fix: 300s পর retreat |
| ছোট | Call to arms equip+point | ✅ fix: stock থেকে equip + chief hut point |
| নোট | Hut 4×2 (PLAN long hut) vs original 2×2 | PLAN রাখা হয়েছে |

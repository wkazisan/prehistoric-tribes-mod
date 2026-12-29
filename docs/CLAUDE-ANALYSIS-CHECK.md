# Claude Analysis যাচাই — Prehistoric Tribes

Claude-এর ফাইল: `~/workspace/user/files/Prehistoric_Tribes.md` (209 line, দাবি source JAR **v0.1.28**)।
Zisan-এর JAR **v0.0.20** (408 KB, early build; `pd0` 96,929 byte, 176-wide variant — `analysis/STAGE0.md` §0)।
যেখানে সংখ্যা Zisan-এর ফাইলের সঙ্গে হুবহু মিলেছে, version পার্থক্য সত্ত্বেও claim গ্রহণ করা হয়েছে; যেখানে মেলেনি তা নিচে আলাদা করে বলা আছে।

Evidence: `analysis/` (VILLAGERS, GAME-STRUCTURE, STAGE0, buildings-data, LOGIC-AUDIT, LOGIC-AUDIT-V2, VIDEO-LOGIC, STONE-FIX, FIX-V5, ENEMY-AND-CODEMAP), keitaro-tools (PD0-ANALYSIS, task-table.csv), decompiled `b.java`/`f.java` (local only, publish নয়), `original-unzipped/a` ও `pd0` binary parse, current `repo/game/scripts/main.gd`।

Zisan-এর নির্দেশ (29 Dec 2026): **"নতুন যা এড হইসে এই এসব নিয়ম ফলো করেই, কারণ এইসব হলো গেমের মৌলিক নিয়ম"** — নতুন সিস্টেমও মৌলিক নিয়ম (hunger/tiredness/mood, skills, worker role/capacity, gather→carry→store→use, building capacity, age/disease, damage, breeding, work speed) মেনে চলবে। সেই audit §19-এ।

PLAN.md override সবসময় প্রযোজ্য: 4× map, population limit নেই (slot cap 50/30 ফেরত আনা হয়নি), hut capacity 10, idle stand still, minimap click, enemy attack 40 বছরের আগে নয়, 1 minute = 1 year, shop free।

---

## §1 Resources — ✅ ACCEPTED

Food (berry/mushroom/fish-plant/meat node, hunting, fishing), wood (tree tile 180–231, task 11), stone (pile 63–75/115–127, task 14), bones (carcass→bones node, task 16) — সব ঠিক।
Stock index প্রমাণিত (STAGE0 §1): 0 cooked, 1 raw food, 2 wood, 3 stones, 4 bones, 5–10 weapons club/stone/spear/stone axe/bone mace/tomahawk (order INFERRED, stock6=stone supported)।
Spear দিয়ে fishing gate tutorial text (d0[82]) থেকে INFERRED, exact gate trace হয়নি।

## §2 Resource nodes — বেশিরভাগ ✅, একটা সংখ্যা ❌

- **Max 50 nodes ✅** slot count হিসেবে (50-slot map-object list; keitaro MA-MAPS, ANDROID-PORT-PLAN)। PLAN 4× map/no pop limit বলে current game-এ ফেরত আনা হয়নি।
- **Regen +1 / 512 ticks, cap 20/20/20/15/25 ✅** (rec110 = `[0,20,20,20,15,25,25,15]` সরাসরি parse; STAGE0 §1, VILLAGERS §2.2)। Map node type 4 (meat pile, 15) ও type 5 (bone/fish pile, 25)-ও regenerate করে (STONE-FIX) — carcass type 6 / bones type 7 থেকে আলাদা।
- **Appearance threshold ≤20%/≤40%/≤70%/≤100% ✅** (rec85 `[2,4,7,10]`/10)।
- **Type 6 decay −1/128 ticks ✅**, 0 হলে type 7 হয় ✅, কিন্তু **amount 25 ❌ — type 7 amount 15** (rec110[7]=15; STAGE0 §3, LOGIC-AUDIT-V2)। Claude-এর 🔶 অনুমান "meat পচে bones হয়" আসলে প্রমাণিত: carcass type 6 (species অনুযায়ী 25/15/15, rec183) → bones node type 7 amount 15, gather task 16 → stock4; carcass gather task 12 → stock1 raw food।

**Implement:** map node type 1–5 regen (আগে শুধু 1–3 ছিল), carcass আলাদা type 6, bones type 7 amount 15, node amount stage dot (20/40/70/100%) drawing-এ।

## §3 Buildings — size/HP/capacity ✅, build↔upgrade cost উল্টো ❌ (বড় ভুল)

rec138 (24 row × 26 col) সরাসরি parse + PD0-ANALYSIS §3:

- **Size সব ✅**: armoury 3×2, gym 5×4, hut 2×2, chief 4×4, kitchen 4×3, range 6×4, store 3×3, disco 5×4, sanctuary 3×3, PIA 4×4, nursery 4×4, tower 1×1।
- **HP L1/L2 ✅** যেগুলো দেখিয়েছে (armoury 40/55, gym 70/100, hut 25/40, kitchen 60/80, range 70/100, disco 90/110, sanctuary 50/60, PIA 60/80, tower 50/70)। Chief/store/nursery L2 বাদ দিয়েছে, L3 পুরো বাদ। আসল L3 HP প্রায় সব 90 (armoury 70) — data oddity; PLAN অনুযায়ী L3 HP drop fix current code-এ আগেই ছিল।
- **Capacity ✅ — এটা Claude-এর আসল নতুন identification।** rec138 row0/1 = inside-slot capacity L1/L2: row0 `[1,2,4,2,5,2,0,5,2,2,5,2]`, row1 `[1,4,4,0,7,4,0,7,2,3,0,2]` — হুবহু Claude-এর column। Keitaro PD0 §11 row 0–3,15 UNKNOWN বলেছিল; decompiled b.java প্রমাণ করে ব্যবহার: capacity check (b.java:1813), slot assignment (2196/2203), building search full check (3208), hut assignment (3917), builder recruitment (4389)। এটা **inside-slot capacity**, rec80 `[3,7,3,5,5,7,5,6,3,5,3,2]` worker-assignment capacity থেকে আলাদা — দুটোই আছে।
- Row2 (L3 capacity) = `[1,0,0,0,0,0,0,0,0,0,0,0]` — শুধু armoury-র L3 capacity 1। Chief/store/nursery L2 capacity 0। অর্থ (আমার inference): ওই তিনটা কার্যত upgrade হয় না/হলেও কেউ ঢুকতে পারে না; বাকিরা কার্যত L2 পর্যন্ত, armoury একা L3।
- **Max level resolution:** data structure-এ max level **3** (HP row 7–9, AI max level rec244 সব 1–3, initial level rec113 1–3, upgrade menu gate f.java:3940 `level < f[type]`)। Claude শুধু L1→L2 দেখানো **incomplete, পুরো ভুল নয়**: L3 data-তে আছে (enemy armoury L3 setup, STAGE0 §2) কিন্তু capacity row2 L3-কে armoury ছাড়া প্রায় অকেজো করে। আগের study-র "max level 3"-ই ঠিক।
- **Build/upgrade cost SWAPPED ❌।** Construction = rec138 row 13–15, upgrade = row 10–12 (PD0 §3; b.java:2964-2975)। সঠিক মান (wood/stone/bones): armoury build 10/5/0 up 20/10/0; gym 15/15/0 up 40/30/0; hut 5/10/0 up 15/5/0; chief 50/50/0 up 30/20/0; kitchen 10/20/0 up 30/20/0; range 15/15/0 up 40/30/0; store 18/18/0 up 25/20/0; disco 10/25/0 up 30/25/0; sanctuary 10/0/10 up 0/20/10; PIA 10/15/0 up 30/15/0; nursery 10/5/0 up 20/10/0; tower 10/10/0 up 10/10/0। Claude-এর "construction" column = আসল upgrade cost, তার 🔶 "upgrade" column = আসল construction cost (tower বাদে সব)। Chief/store/nursery upgrade cost (30/20/0, 25/20/0, 20/10/0) বাদ দিয়েছে।
- Worker দরকার (armourer/cook/DJ/shaman slot-0) ✅ (VILLAGERS §4)।
- **Repair formula আকার ✅, base cost ভুল।** সঠিক: repair (ও upgrade) row 10–12 (upgrade-cost row) থেকে `cost × damage / (maxHP × 2)`, কাজের সঙ্গে সঙ্গে progressive payment (PD0 §3, b.java:2964,3016)। Claude construction cost বলেছে; column swap-এর কারণে তার hut উদাহরণের সংখ্যা কাকতালীয়ভাবে মিলে গেছে।
- Mood bonus row 21–23 (Claude-এ নেই): L1 armoury −1, disco +2; L2 hut/kitchen +2, disco +3, sanctuary/tower +1; L3 armoury +1 (PD0 §8, b.java:4064)।

**Implement:** inside-slot capacity (`INSIDE_CAP`, PLAN override: hut/chief/low-chief 10, training merged 6/7/7, নতুন building labelled invented), capacity = min(worker cap, inside cap); repair progressive cost deduction (resource না থাকলে থামে + message); upgrade-এ occupant eject, full heal নয় (HP += max diff); building mood bonus। Progressive upgrade payment (কাজ করে ধীরে ধীরে pay) এখনো বাকি — upgrade এখনো instant pay, তবে eject + no-full-heal ঠিক করা হয়েছে।

## §4 Weapons/traps — cost ✅ (একটা বাদে), "power" ❓

- Craft cost ✅: club wood5, spear 5+2, stone axe 4+4, bone mace 5+bones3, tomahawk 4+bones4 (rec71/72/73, VILLAGERS §2.4)।
- **Stone 0/5/0**: rec138 col13 row10–12 = 0/5/0, অর্থাৎ table-এ stone cost 5 stone আছে; কিন্তু craft chain 28–32-তে stone নেই (LOGIC-AUDIT:327), stock6 এক UI path-এ stock3/5 থেকে derived। তাই "armoury-তে stone craft হয়" ❓ UNCERTAIN, কিন্তু cost table মান 0/5/0 ঠিক। Current code-এর [0,1,0] invented ছিল → **0/5/0 করা হয়েছে**।
- Trap cost net 10/0/0, spring 10/5/0, pit 5/10/0 ✅ (rec138 row10–12 col20–22)।
- Menu "power" 2,3,4,5,6,7 ❓ UNCERTAIN — কোনো table মেলেনি, মান = weapon index+2। Claude নিজেও 🔶 দিয়েছে। Damage হিসেবে implement করা হয়নি; display-তে power দেখানো হয় (craft cycle message-এ cost সহ)।
- Melee/ranged ভাগ ✅ (throwing = stone/spear/tomahawk)। Armoury level অনুযায়ী weapon/trap menu বাড়ে (rec143/144) — Claude বাদ দিয়েছে, current code-এও নেই (remaining)।
- Production armourer→store→villager নেয় ✅।

**Implement:** stone cost 5, power display, pit trap cost 5w/10s + worker গিয়ে place করে (আগে free instant ছিল), weapon store থেকে নিতে হয় (দূরে থাকলে store-এ যায়, teleport নয়), শুধু slot-0 armourer craft করে।

## §5 People/skills/roles — ✅, grouping সংশোধন

- Field (name/gender/age/mood/HP/hunger/tired/weapon/speed/cargo/task) ✅; meter 0–99 (0–100 নয়)।
- **Skill মোট 9। আগের 2 combat + 7 civilian field অনুযায়ী ঠিক** (combat 1616/1717; civilian 6969,7070,7171,7272 DJ,7373 shaman,7474,7575 scout)। Claude-এর 3 combat + 6 civilian একই 9, scout-কে combat ধরেছে। Cap: civilian 10, combat 5 (training upgraded হলে 7), scout 10; weapon ছাড়া training নয়; gain chance-based, exact rate UNKNOWN। "কাজ করলে civilian skill বাড়ে" ❓ UNCERTAIN।
- Role field নেই (PROVEN) — cook/armourer/DJ/shaman = slot-0 worker, warrior = হাতে weapon, chief = pointer, child <12 ✅।
- Chief bonus নিজে+±4 tile ×1.5 work/combat ✅ (combat aura শুধু tribe-0, b.java:3816; work aura player civil)। Chief মরলে player নতুন chief বাছে ✅ (current code PLAN chief-child succession — PLAN-driven পার্থক্য)।
- Shaman spell healing/defence/love potion/disease ✅ (task 94–97; 94 +10 HP, 95 cure+protection flag, 96 mood 99+mating, 97 enemy-তে disease)।
- "Warrior skill full হলে নিজে বেরিয়ে যায়" ❓ evidence-এ পাওয়া যায়নি। Scout দূরে দেখে/লুকায় (scout>3 hide) ✅। Child কাজ পারে না, animal খেতে পারে/enemy চুরি করতে পারে ✅।

**Implement:** heal spell +10 একজনকে (আগে +25 radius + cure ছিল), defence spell cure+protection 6s radius-এ (আগে পুরো tribe instant cure ছিল)।

## §6 Happiness — ✅

Mood বাড়ে rest/food/hut/disco; কমে attack/death (chief −25)/hunger/tired/homeless; mood<10 player order refuse ("leave me alone, tyrant!"); breeding-এ mood ≥75; need thought icon ✅ (VILLAGERS §3/§5)। সংখ্যা §10-এ।

## §7 Enemy/animals/slots — বেশিরভাগ ✅, barbarian ❓

- Cannibal নাম আছে ✅ (text list, VIDEO-LOGIC dialogue)। **Barbarian ❓ UNCERTAIN** — analysis/keitaro/text কোথাও পাওয়া যায়নি। Enemy একটাই AI tribe (slot 51–100), দুই ধরনের enemy প্রমাণিত নয়।
- Animal 3 species, শুধু tiger নয়: HP `[30,50,20]`, aggression `[5,100,0]`, damage `[2,4,0]`, carcass `[25,15,15]` (rec180–183)। Species1 aggression100 INFERRED saber-tooth, species2 passive।
- **Child stealing ✅** (task 107 carry, child carrier tribe-এ যোগ দেয়)। **Women kidnapping ❓** — evidence নেই; hut ভেঙে rescue mission ❓ (scripted event 21, পুরো decode হয়নি)।
- Slot people 1–50/51–100, building 1–30/31–60 ✅। **PLAN: cap ফেরত আনা হয়নি।**

## §8 Commands — ✅, list incomplete

আসল order: build, form up!, call to arms!, villagers, dismiss, back to work, upgrade, demolish, get out!, healing/defence/love potion/disease, info, repair, cancel upgrade/repair, unload, select a chief… Claude villagers/get out/cancel/unload/info বাদ দিয়েছে।

**Implement:** Demolish, Get out!, Dismiss, Back to work, Unload button + function (build panel-এ)। Form up আলাদা নেই (Call Arms আছে), cancel upgrade/repair নেই (remaining)।

## §9 Logic flow — Claude-এর নিজের proposal, original নয়

প্রমাণিত order (VILLAGERS §3): death/disease > player order (need interrupt করে না; mood<10 refuse) > mating > sleep > eat > disco/refuse > heal (HP<2/3 বা disease → sanctuary) > resume previous > idle wander/chat/flower। Claude-এর danger>eat>rest>work>idle সরলীকরণ — আংশিক ❌। PLAN idle-stand-still player-এর জন্য override।

**Implement:** player-এরও disco need (mood≤30, idle হলে, capacity মেনে; আগে শুধু enemy ছিল), mood≤5 + disco না থাকলে কাজ ছেড়ে idle।

## §10 Hunger/tired/mood/HP — ✅ প্রায় পুরোটা (শক্ত section)

- Meter 0–99। Drain period rec50/rec52 task অনুযায়ী, 127 = drain নেই; মান 35/50/65/80/100/120/127। "35–120" ✅। Enemy 5× ধীর ✅ (`u*4+1`)।
- Threshold ≤20 eat/sleep, mood≤5 হলে ≤50; mood≤30 disco; mood≤5 + disco নেই → কাজ ছাড়ে ✅ হুবহু (b.java n())।
- Mood প্রতি 32 ticks ✅: mood += rec51[task] (−3..+6) + building bonus −1 tired<20 −1 hunger<20 −3 homeless (task mood negative হলে) +1 প্রথম দুই level **+1 enemy (Claude বাদ দিয়েছে)**। Clamp 0–99।
- Chief death: সব **adult** player villager mood −25 ✅ (age<12 বাদ)।
- DJ: disco occupant mood ও tired +(djSkill+2)/2 ✅।
- HP: hunger/tired 0 হলে drain event-এ −1 ✅; healthy regen +1/128 ticks ✅; diseased −1/32 ticks ✅। Shaman passive heal interval (46−3×skill) ticks-এ +2 HP ✅ — healing spell +10 থেকে আলাদা, দুটোই আছে।

**Implement:** hunger/tired আলাদা period task অনুযায়ী (fight 35/45, gather 65/90, idle 100/120, sleep/eat none, cook 120/90, train 50/70, disco/shop/pray/heal/craft/herd/guard 80/120 — নতুন সিস্টেমের task-ও drain করে); mood formula-তে building bonus, homeless −3, q<2 +1, enemy +1, hunger/tired <20; chief death −25 শুধু adult; healthy regen +1/6.4s; shaman passive +2 (আগে +30 + cure ছিল); meter clamp 99।

## §11 Age/disease — ✅ (শক্ত section)

- **Ticks/year 250/500/100/800 ✅ হুবহু**: age counter threshold player 125/enemy 50, increment child প্রতি 2 ticks, player adult 4, enemy adult 16। PLAN 1min=1year pacing override করে।
- Yearly max-HP change rec97 + rand(5)−2 ✅ (female হলে delta 1 কমে 0-র দিকে — Claude বাদ দিয়েছে): 0–12 +3, 13–19 +2, 20–29 +1, 30–39 0, 40–55 −1, 56–60 −2, 61–70 −3, 71–75 −4, 76–79 −5, 80–82 −6, 83–85 −7, 86–88 −8, 89–91 −9, 92–94 −10, 95–96 −11, 97–98 −12, 99–100 −20। Per year, per tick নয়।
- Max HP cap rec98 ✅ হুবহু: 0–49 বছর 99, 60→88, 70→72, 80→52, 90→28, 99→1, 100→0 death।
- **Disease spread ✅**: diseased adult প্রতি 8 ticks-এ 3×3 neighbour adult-এর counter-এ +8, counter ≥30 হলে infected, counter decay, whole-building spread, defence spell protection।

**Implement:** yearly rec97 delta ±rand, rec98 cap (anchor interpolation), age 100-এ মৃত্যু, আগের invented age>85 HP drain বাদ; disease counter system (+8/0.4s, ≥30 infect, protection block, দুই tribe-ই ছড়ায়, −1 HP/1.6s)। Chief-child max_hp 130 PLAN exception রাখা হয়েছে।

## §12 Damage — table ✅, melee/ranged নাম ❓, trap damage ❓

- Skill table rec124 `[1,1,1,2,2,3,3,4,6,8]` ✅। Weapon bonus rec102 `[1,1,2,3,5,3,0,0,0,0]` = club1 stone1 spear2 axe3 bone mace5 tomahawk3 ✅ (Claude-এর 🔶 মান হুবহু ঠিক)।
- দুই formula প্রমাণিত: direct = rec124[field1717] + rec102[weapon]; projectile = (field1616/3 + rec102[weapon]) × (rand(11−defence)+defence)/10। Field 1616/1717 কোনটা melee কোনটা throwing — নাম INFERRED ❓। Current code Claude-এর মতোই; evidence ছাড়া বদলানো হয়নি।
- Chief ×1.5 ±4 tile, শুধু tribe 0 ✅। উদাহরণ skill7(4)+mace(5)=9, chief→13 ✅।
- Building target half (1 থাকলে 1) ✅; inside/defence flag half ✅; distance falloff /(distanceClass+1), <1 হলে no damage (Claude exact divisor বাদ দিয়েছে)। Counter-attack order 4 বাদ দিয়েছে।
- **Trap damage 10/20/30 ❓ UNCERTAIN** — কোনো evidence নেই। Implement করা হয়নি।

## §13 Enemy AI — ✅

- **Weapon stock timing ✅**: tick = rec277[q]×(1000/(1+3d))-এ enemy stock[8]=5000 (stone axe); rec278-এ stock[9]=stock[10]=5000 (bone mace+tomahawk)। Hard d=1 → **4× আগে ✅**। rec277 `[255,255,20,255,15,15,10,15,15,15,15,15]`, rec278 `[255,255,255,255,30,25,25,30,30,30,30,30]` (255 = কার্যত কখনো নয়)।
- Attack timer level/difficulty অনুযায়ী random, hard-এ ছোট ✅। PLAN 40-year gate শুরু override করে।
- Enemy build/upgrade/repair এক AI tick-এ এক action, repair HP<max/4 — Claude বাদ দিয়েছে, current code-এ আগেই ছিল।

**Implement:** rec277/278 enemy weapon stock grant (level_elapsed second-এ রূপান্তর, 20 ticks/s ধরে; 255 skip)।

## §14 Campaign goals — ❓ story অনুমান, আংশিক ❌

প্রমাণিত: q0 tutorial, q1 outside, q2 revenge, q3 escape (scripted), q4 wastelands, q5/q6 a new home, q7 the end, q8–11 custom। Win flag rec279: destroy-all-enemy-buildings শুধু q1/q4/q6; player building slot1 ধ্বংস হলে lose (q3 বাদে); pop0 lose সবসময়; q0/q2/q3/q5 scripted win (21 event, content UNKNOWN)। Claude-এর goal (rescue women/children, escape captivity, chief alive রাখা, barbarian দমন) 🔶 অনুমান — **UNCERTAIN**, Wastelands chief-alive সমর্থিত নয়। PLAN q3 capture+10 waves ও q11 peaceful goal override করে।

## §15 Animation frames — ✅

pd0 j4 প্রথম 8 = `[4,4,3,3,4,2,4,4]` হুবহু। Death anim 43 adult/44 child, frame 9/10 ✅। কোনটা walking 🔶 inferred-ই থাকে।

## §16 Tick — ✅ সম্ভবত, mode clarification সহ

Normal 120 ms ≈ 0.12s, fast mode 50 ms (f.java run()/h())। Derived time (adult year 500 ticks=60s) arithmetically ঠিক; PLAN 1min=1year কাকতালীয়ভাবে adult year-এর সমান।

## §17 Breeding — ✅ প্রায় হুবহু (শক্ত section)

Cooldown player 750 ticks, enemy rec273[q+d]×50; initiator mood ≥75, rand10<4 fail → **60% success ✅**; partner opposite gender, adult, mood ≥75, paired নয়; hut complete, occupant ≤1 (**hut-এ আগে সর্বোচ্চ 1 জন ✅**); **max 10 pairs ✅**। Love potion bypass ✅ সারমর্মে। Birth: hut counter → age-2 child; living space hut +4 cap50 original (PLAN hut10/no pop limit override)।

**Implement (PLAN marriage-এর মধ্যে):** tribe breeding cooldown 750 ticks=37.5s, দুই spouse-এর mood ≥75, 60% roll, max 10 pregnant/pair, hut occupant ≤1 check। Enemy cooldown আলাদা rec273 এখনো নেই (remaining; একই 37.5s ব্যবহার হয়)।

## §18 Work speed — ✅

Progress increment = skill + base (rec35/rec36), civil skill + player + chief ±4 tile হলে ×3/2 ✅।

**Implement:** `_work_rate = (skill+base)/5`, chief ×1.5 civil player ±4 tile, low-chief ×1.25 (PLAN kingdom, labelled)। Base gather/craft 2, cook/heal 4 (সরলীকরণ, labelled)।

## Tips / বাকি

Start store→hut→kitchen + wood/stone/berry tutorial-এর সঙ্গে মেলে ✅। Publish করলে নতুন name/art/story — legal boundary GAME-STRUCTURE §5-এর সঙ্গে একমত ✅। তার stated unknown (mission trigger, skill gain rate, trap damage) সত্যিই unknown — নিশ্চিত করা হয়েছে।

---
## §19 নতুন সিস্টেম audit — মৌলিক নিয়ম (Zisan-এর নির্দেশ)

নিয়ম: hunger/tiredness/mood, skills, worker role/capacity, gather→carry→store→use, building capacity, age/disease, damage, breeding condition, work speed — নতুন সিস্টেমেও প্রযোজ্য। Free/instant bypass শুধু Zisan-এর explicit (shop free, hut10, 40yr, 4x, no pop cap)।

### Violation পাওয়া গেছে ও fix করা হয়েছে

1. **Marriage/Church/Father**: `_try_marry`-তে mood/hut/Father শর্ত ছিল না; wedding guest সব idle+family-কে কাজ থেকে টেনে নিত। Fix: দুজনের mood ≥10 (refuse নয়), hut-এ জায়গা থাকতে হবে, Church থাকলে Father (slot-0) লাগবে; guest শুধু idle family, church inside capacity পর্যন্ত, player-ordered/worker নয়। Father শুধু church-এ কাজ করে (আগেই ছিল), pray mood cap 99, disease cure শুধু Father থাকলে নিজের।
2. **Rice farming/recipes**: harvest cargo 6 (cap ভাঙত) → skill+2 cap3, chief ×1.5; field যেকোনো জায়গায় unlimited বসত → spacing 44px + water নয়; farmer hunger/tired/mood ও labour skill আগেই পেত, harvest store দিয়ে যেত। Cook: সব kitchen worker প্রত্যেকে +1 cooked বানাত → শুধু slot-0 cook বানায়, helper assist। Fruit stock কোথাও থেকে আসত না (recipe/alcohol chain মৃত) → berry node (175) থেকে fruit cargo → store। Eat-এ fruit fallback।
3. **Livestock/byre/herdsman/milk**: slaughter instant meat8/leather2/bones3/food8 stock-এ যেত (carry/store bypass) → carcass node type6 + leather cargo store-এ, meat/bones gather করে। Milk cargo 3 fixed → cap formula; শুধু cow milk দিত → cow/buffalo/goat (rate আলাদা), milk store→kitchen। Herdsman slot-0 byre capacity-র মধ্যে (আগেই), livestock baby byre capacity (byre×10) cap।
4. **Kingdom/low-chief**: low-chief role-এর কোনো effect ছিল না → civil work aura ×1.25 ±4 tile (labelled PLAN extension; chief ×1.5 original)। Capture PLAN অনুযায়ী রাখা।
5. **New diseases**: random same-tribe spread → original counter system (সব disease-এ), cross-tribe, protection block, −1 HP/32 ticks। Defence spell পুরো tribe instant cure → radius cure+protection। Heal spell +25 radius cure → +10 একজন। Shaman passive +30 cure → +2, cure নয়। Baby magic/shaman baby magic mood/age/marriage শর্ত ছাড়া pregnant করত → married, 14–44, mood ≥75।
6. **Free shop/alcohol**: shop free PLAN explicit, রাখা। কিন্তু যেকেউ fruit→alcohol বানাত, alcohol কখনো খরচ হতো না → slot-0 shopkeeper বানায়, disco-তে alcohol খরচ হয় (mood +10, tired −10, disco নিয়মে)। Fruit এখন berry থেকে আসে।
7. **New weapons**: cost invented labelled রাখা; weapon যেকোনো জায়গা থেকে হাতে teleport হতো → store-এর কাছে থাকতে হবে, নাহলে store-এ যায়। শুধু slot-0 armourer craft করে; armoury inside capacity 1।
8. **Bridge**: free ছিল → 5 wood store stock থেকে, armourer/selected adult worker বানায়, child নয়।
9. **Tiger trap/cage**: free instant placement → pit cost 5w/10s (original trap table), worker গিয়ে place করে। Cage/release click instant — remaining (নিচে)।
10. **Drum alarm**: cooldown শুধু message-এ ছিল, effect প্রতি guard scan-এ হতো, সারা map থেকে লোক আসত → effect-এ 20s cooldown, 650px earshot radius, flee radius আগের মতো।
11. **Psychology**: quarrel/steal/laziness player order, কাজ, slot-0 role, chief — সব override করত; steal free hunger দিত; laziness জায়গায় instant sleep। Fix: শুধু idle, player-ordered নয়, slot-0 role/chief/low-chief নয়; steal store stock থেকে food/cooked খরচ করে; laziness বাড়ি গিয়ে sleep; chief শুধু idle হলে quarrel মেটায়; parents শুধু idle child-কে story শোনায়।
12. **Shaman assistant**: medicine cargo 2 fixed, node deplete হতো না → shaman skill+2 cap3, node deplete, store দিয়ে।
13. **Building capacity**: শুধু worker cap ছিল → inside-slot capacity (rec138) যোগ, capacity = min(worker, inside); unbuilt building-এ worker assign হয় না; disco need capacity মানে।
14. **Work speed/skill**: `_work_rate` invented 1+0.12×skill, chief aura ছিল না → (skill+base)/5, chief ×1.5 civil, low-chief ×1.25। নতুন task-এর skill mapping: rice/herd/milk labour, shop dj, pray shaman, trap armourer, bridge armourer।
15. **Hunger/tired/mood**: সব task একই drain, mood formula অসম্পূর্ণ, clamp 100 → task অনুযায়ী আলাদা period, পূর্ণ mood formula, clamp 99 (§10)।
16. **Age/disease/breeding/damage**: §11/§17 অনুযায়ী; damage formula আগেই original ছিল, বদলানো হয়নি।

### Remaining (সৎভাবে বাকি)

- Progressive upgrade payment (কাজের সঙ্গে ধীরে pay) — upgrade এখনো instant pay; eject + no-full-heal করা হয়েছে। Cancel upgrade/repair command নেই।
- Armoury level অনুযায়ী weapon/trap menu (rec143/144) নেই; net/spring trap craft/place নেই (শুধু pit, tiger-এর জন্য PLAN)।
- Trap damage 10/20/30 UNCERTAIN — implement করা হয়নি। Cage/release instant click, worker লাগে না।
- Enemy breeding cooldown rec273 আলাদা নয় (player-এর 37.5s-ই ব্যবহার হয়)।
- Civilian skill growth by doing UNCERTAIN — cook-এর ছোট chance ছাড়া যোগ করা হয়নি।
- Form up আলাদা command নেই (Call Arms আছে); villagers/info command নেই।
- Animal old-age death নেই; livestock gestation নেই (byre cap আছে)।
- Work base per task সরলীকরণ (gather/craft 2, cook/heal 4; rec36 exact per-task নয়)।
- Chief succession auto (PLAN chief-child) — original player-chosen নয়।
- Inside capacity L3 row0 সমস্যা: PLAN-এর জন্য সব building L3 পর্যন্ত upgrade হয়, capacity L2 মানেই রাখা হয়েছে (chief/store/nursery সহ) — original-এর কার্যত-no-upgrade আচরণ ফেরত আনা হয়নি।
- Shaman passive heal এখন +2 — আগের +30-এর চেয়ে ধীর, playability নজরে রাখতে হবে।

## Implement করা হয়েছে (সারাংশ)

Stone cost 0/5/0 + power display; inside-slot capacity + building mood bonus; repair progressive cost; upgrade eject/no-full-heal; demolish/get out/dismiss/back to work/unload; player disco need + mood≤5 quit; hunger/tired আলাদা period; পূর্ণ mood formula; chief-death −25 adult only; healthy regen; shaman +2; heal/defence spell original; age rec97/rec98 + death at 100; disease counter; breeding cooldown/60%/10 pairs/hut≤1/spouse mood; enemy weapon stock rec277/278; node regen type1–5, carcass type6→bones type7/15, stage dot; work rate skill+base chief ×1.5; §19-এর সব fix।

**Implement করা হয়নি (rejected/uncertain):** Claude-এর swapped build/upgrade cost; type7 amount 25; weapon power 2–7 damage হিসেবে; trap damage 10/20/30; barbarian আলাদা enemy; women kidnapping; campaign goal অনুমান; warrior full-skill leave; slot cap 50/30 ও node cap 50 (PLAN); tick বদলে PLAN 1min=1year ভাঙা।

## Test

- `tests/run_tests.gd` — TESTS PASS (নতুন check সহ: stone cost/power, inside capacity, repair pays wood, upgrade no full heal, disease counter infect + protection block, enemy axe stock grant, slaughter no instant meat)।
- `tests/smoke_all.gd` — SMOKE ALL PASS, 20 level।

# Prehistoric Tribes — Logic Audit (original vs Godot rewrite)

> Zisan-এর অভিযোগ (29 Dec 2026): “tmi main game er sb logic venge felso”।
> এই audit-এ শুধু research হয়েছে, **game code বদলানো হয়নি**।
> তুলনা: original logic-এর প্রমাণ `analysis/VILLAGERS.md`, `GAME-STRUCTURE.md`,
> `LEVELS.md`, `ENEMY-AND-CODEMAP.md`, `STAGE0.md`, `keitaro-tools/` docs
> (বিশেষ করে `PD0-ANALYSIS.md`, `DECODE-REMAINING.md`, `PETA-SISTEM.md`)
> বনাম বর্তমান `repo/game/scripts/main.gd` (audit-এর সময় 2,787 line;
> line নম্বর এই snapshot-এর)। Zisan-এর explicit change-এর উৎস
> `repo/docs/PLAN.md` (item 1–42) আর `repo/docs/MASTER-PLAN.md`।
>
> **রায়ের ধরন:** ✅ ঠিক আছে · 🟡 **PLAN** = Zisan-এর বলা change, রাখতে হবে ·
> 🔴 **ভাঙা** = plan-এ নেই, original-এ ফেরত নিতে হবে ·
> ⚪ **UNKNOWN** = original-এর মানই জানা নেই, তাই বর্তমান মানকে “ভুল” বলা যায় না,
> কিন্তু invented মানকে original বলে চালানোও যাবে না।
> **Severity:** Critical = খেলার মূল loop/জিত-হার ভাঙে · High = বড় আচরণ বদলে যায় ·
> Medium = balance/অনুভূতি বদলায় · Low = ছোট তফাত।

## 0. এক নজরে রায়

Zisan-এর অভিযোগ মূলত **ঠিক**। Building-এর cost/HP/size, weapon craft cost,
needs drain-এর গতি, threshold 20/50, mood refuse 10, chief-এর ×1.5, animal
HP/damage, wave base/max table — এই সংখ্যাগুলো অনেক জায়গায় হুবহু বসানো হয়েছে।
কিন্তু **আচরণের কাঠামো** (কে কখন সিদ্ধান্ত নেয়, building-এর slot, কাজের loop,
শত্রুর wave, শিকারের yield, জন্ম) প্রায় পুরোটাই নতুন করে বানানো, আর তাতে
original-এর মূল logic ভেঙে গেছে। সবচেয়ে বড় প্রমাণ তিনটা:

1. **Enemy wave আসলে আক্রমণই করে না** — `_send_wave()` (line 2143) attacker-দের
   `fight` task দেয় target_id ছাড়া, আর `_villager_task()` (1523) target না পেয়ে
   সঙ্গে সঙ্গে `idle` করে দেয়। অর্থাৎ wave-এর সৈন্য দাঁড়িয়ে থাকে।
2. **শিকার করে খাবার পাওয়া যায় না** — জন্তু মরলে meat node (tile 178) বসে
   (`_kill_animal`, 1911), কিন্তু gather শুধু tile 175/176 চেনে
   (`_find_resource`, `_order_at` 1239)। Carcass/bones node তোলার কোনো পথ নেই।
3. **কাজ করা মানুষ খায়ও না, ঘুমায়ও না** — needs check শুধু
   `idle/move/story/bath` task-এ চলে (`_update_villagers`, 1479)। Gather loop,
   cook, training চলতেই থাকে; hunger/tired 0 হয়ে HP কমে মরে যাবে, নিজে থেকে
   kitchen/hut-এ যাবে না। Original-এ সিদ্ধান্তের ক্রমই ছিল game-এর প্রাণ।

এর ওপর প্রতি level শুরুর setup (মানুষ/ঘর/stock) original table থেকে না নিয়ে
সব level-এ একই বড় stock আর জোর করে বসানো church/shop/byre/low-chief গ্রাম
দিয়ে বদলে দেওয়া হয়েছে (`_new_stock` 597, `_finish_level_setup` 853) —
tutorial-ও আর tutorial নেই।

---

## 1. Task assignment / building-এ ঢোকা (enter building)

**Original** (VILLAGERS §2–§4): role বলে field নেই; cook/shaman/DJ/armourer মানে
ওই building-এর **slot-0 designated worker**, warrior মানে হাতে weapon, chief মানে
pointer। মানুষ select করে building-এ click করলে গিয়ে ঢোকে, **slot ফাঁকা থাকলেই**
worker হয়; প্রতি building-এর worker capacity আছে (armoury 3, gym/range 7, hut 3,
chief hut 5, kitchen 5, store 5, disco 6, sanctuary 3, PIA 5, nursery 3, tower 2 —
GAME-STRUCTURE §2.5)। একই জায়গায় দুজন গেলে task priority (`prio43`) ঠিক করে কে
জায়গা পাবে। বাচ্চা (12-এর নিচে) কাজ পারে না। সিদ্ধান্তের ক্রম (PROVEN):
মৃত্যু/রোগ > player order > জোড়া বাঁধা > ঘুম > খাওয়া > disco/refuse > চিকিৎসা >
আগের কাজে ফেরা > idle। Order চলাকালে hunger/sleep-এর তাড়া কাজ করে না, কিন্তু
**mood < 10 হলে player order refuse** করে (“leave me alone, tyrant!”), চলমান
order-ও বাতিল হতে পারে; call to arms/form up এই refuse ভাঙতে পারে (task 83–85)।

**বর্তমান code:** `_order_at()` (1239) right-click-এ enemy/animal/building/tile
দেখে task দেয়, `_assign_worker()` (1294) building অনুযায়ী role বসিয়ে দেয়।
কিন্তু:

- 🔴 **Critical — slot/capacity নেই।** `BUILDINGS[...]["worker"]` (37–50) শুধু
  data-তে আছে, কোথাও check হয় না। এক kitchen-এ 20 জন cook, এক tower-এ 20 জন
  guard বসানো যায়; আগের worker বের হয় না, role চুপচাপ overwrite হয়। Chief-কেও
  cook বানিয়ে দেওয়া যায়, chief pointer থেকে যায়।
- 🔴 **High — বাচ্চাকে কাজ দেওয়া যায়।** `_order_at`/`_assign_worker`/`_action_order`
  (1071)-এ বয়সের check নেই। Original-এ 12-এর নিচে কাজ অসম্ভব, nursery slot
  73–75-এ থাকে।
- 🔴 **High — mood refuse ভুল জায়গায়।** `_set_task()` (1025) mood < 10 হলে
  eat/sleep/disco/idle ছাড়া **সব** task আটকে দেয় — enemy AI-এর order, পালানো
  (flee), drum-এর ডাক, প্রতিশোধ, shaman-এর চিকিৎসা পর্যন্ত। Original-এ refuse
  শুধু player order-এর জন্য; call to arms তা ভাঙে। এখানে call to arms/form up
  command-ই নেই (action bar-এও নেই, `_build_ui` 305)।
- 🔴 **High — “inside” শুধু ছবি লুকানো।** পৌঁছালে `inside` বসে (1555-এর দিকে,
  `_villager_task`) আর `_draw()` মানুষটাকে না এঁকে building-এর ওপর task icon
  আঁকে। কিন্তু eat/sleep-এর needs order-এ target_id দেওয়া হয় না
  (`_update_villagers` 1479), deposit-এও না (`_go_deposit`), তাই ওই কাজগুলোতে
  মানুষ building-এর **বাইরে দাঁড়িয়ে** খায়/ঘুমায়/জমা দেয়। ভেতরে থাকা অবস্থায়
  আক্রমণ/রোগ/মৃত্যুর কোনো আলাদা নিয়মও নেই (original-এ ভেতরে মরলে বের করে
  দেওয়া হয়, ভেতরে রোগ ছড়ালে পুরো building আক্রান্ত হয়)।
- 🟡 **PLAN:** idle player villager দাঁড়িয়ে থাকবে (PLAN 40) — ঠিক আছে, রাখতে
  হবে। কিন্তু এর ফলে original idle wander/flower/chat শুধু enemy-র জন্য রয়ে
  গেছে; সেটা Zisan-এরই সিদ্ধান্ত, ভাঙা নয়। Minimap click (41), mouse control
  (26) — plan।

**Fix:** building-এ slot list রাখো (`workers: []`, capacity = worker মান, slot-0 =
designated role); slot পূর্ণ হলে assign refuse করে message দাও; বয়স < 12 হলে
কাজের order নেবে না (nursery-তে যাবে); `_set_task`-এ `source` parameter যোগ
করো — mood refuse শুধু `source == "player"` হলে, call to arms/form up যোগ করে
সেটা refuse ভাঙবে; eat/sleep/deposit-সহ সব building task-এ target_id পাঠাও যাতে
`inside` সত্যিই বসে।

## 2. Attack / hunt

**Original** (VILLAGERS §2.1, §6; GAME-STRUCTURE §2.6; PD0-ANALYSIS §6):
melee task 0/1, building attack 3/4; stone/spear/tomahawk হাতে থাকলে task +5 হয়ে
দূর থেকে ছোড়া version (5–9) হয়, projectile parabola পথে যায়, target-এর হাঁটা
আন্দাজ করে ছোড়ে। Melee damage = `(meleeSkill/3 + roleBonus) × (rand(11−defence)
+ defence)/10`, roleBonus `[1,1,2,3,5,3,0,0,0,0]` (villager 1, warrior 1, chief 2,
shaman 3, cook 5, armourer 3, বাকিরা 0)। Throwing-এ যোগ হয়
`rec124[throwSkill] = [1,1,1,2,2,3,3,4,6,8]`। **Building-এর বিরুদ্ধে damage
অর্ধেক।** Chief কাছে থাকলে ×1.5। মার খেলে বড় মানুষ পাল্টা আক্রমণ করে
(order flag 4)। Tower/building-এর ভেতর থেকে দূর-আক্রমণ task 92 (মানুষ), 93
(building), 106 (জন্তু)। শত্রু বাচ্চায় click করলে মার নয়, **বয়ে নেওয়া** (task
107) — শেষ হলে বাচ্চা বাহকের tribe-এ চলে যায়।

**বর্তমান code:** `_combat()` (1837) — cooldown 1.1s, damage =
`weapon.dmg + skill×0.5 + (chief হলে 2)`, random 0.7–1.3 গুণ; পৌঁছানোর দূরত্ব
weapon range-এর 80% (`_villager_task` 1545)।

- 🔴 **Critical — projectile নেই, hitscan।** Range-এর ভেতরে এলেই সঙ্গে সঙ্গে
  damage; ছোড়া অস্ত্রের উড়ে যাওয়া, miss, parabola — কিছুই নেই। Spear range
  60px, stone 90, tomahawk 70 (56–62) — এই range মানগুলো invented (⚪ original
  range px-এ জানা নেই, কিন্তু আচরণটা জানা: projectile)।
- 🔴 **High — damage formula invented।** Weapon-ভিত্তিক flat dmg (club 3 …
  bone mace 7) original-এ নেই; original-এ weapon damage দেয় না বললেই চলে,
  skill আর role দেয়। Cook-এর +5, shaman/armourer-এর +3 bonus নেই; chief-এর
  +2 ঠিক আছে কিন্তু সেটা roleBonus, aura নয়। Defence-এর কোনো হিসাব নেই
  (shield flag আছে কিন্তু কখনো true হয় না — §8)।
- 🔴 **High — building damage উল্টো।** Code-এ `dmg × 1.4` (1837), original-এ
  **অর্ধেক (×0.5)**। Building প্রায় 3 গুণ দ্রুত ভাঙে।
- 🔴 **High — chief aura লড়াইয়ে নেই।** `_chief_near()` (1469) শুধু work rate আর
  cargo-তে লাগে; combat-এ ×1.5 নেই।
- 🔴 **High — পাল্টা আক্রমণ নেই।** মার খাওয়া মানুষ দাঁড়িয়ে মার খায়; শুধু
  জন্তুর কামড়ে `_fear_reaction()` (2041) অস্ত্র থাকলে hunt করে। Spouse মরলে
  প্রতিশোধের code আছে (`_kill` 1869) কিন্তু target_id ছাড়া `fight` দেওয়ায়
  সেটাও সঙ্গে সঙ্গে idle হয়ে যায় — ভাঙা।
- 🔴 **High — tower guard tower ছেড়ে ছোটে।** `_guard_scan()` (1773) শত্রু দেখলেই
  guard-কে `fight` task দেয়; সে tower থেকে নেমে melee করতে যায়। Original-এ
  guard ভেতর থেকে ছোড়ে (81/82, 92/93/106)।
- 🔴 **High — বাচ্চা চুরি নেই।** Enemy বাচ্চায় click করলে তাকে **মেরে ফেলা**
  হয় (`_order_at` বয়স দেখে না); `_random_event()` (2200) শুধু “Enemy tries to
  steal a child!” message দেয়, আসলে কেউ বাচ্চা বয়ে নেয় না।

**Fix:** projectile entity যোগ করো (parabola, target-এর গতি আন্দাজ); damage =
`(skill_melee/3 + roleBonus[role]) × random factor`, throwing-এ rec124 যোগ;
building-এ ×0.5; chief aura combat-এও ×1.5; মার খেলে order-4 পাল্টা আক্রমণ;
guard tower-এর ভেতর থেকে ছুড়বে; enemy বাচ্চায় click = carry task (107)।

## 3. Gather / carry / deposit

**Original** (VILLAGERS §2.2; STAGE0 §1, §3): gather task 10–16, deposit 19–25।
Node: berry (175, amount 20), mushroom (176, 20), fish/water-plant (177, 20),
meat pile (178, 15), bone/fish pile (179, 25); কাঠ গাছের tile (180–231) থেকে,
পাথর stone pile (63–75, 115–127) থেকে। প্রতি cycle-এ progress 100 হলে node −1,
cargo += `skill69 + 2` (chief-এর 4 tile-এর মধ্যে player হলে ×3/2), **cargo
capacity 2–3 — সাধারণত এক cycle-এই বোঝা ভরে**, তারপর store-এ জমা দিয়ে নিজে
ফিরে আসে (loop)। Node আবার ভরে প্রতি **512 tick-এ +1**, নিজের সর্বোচ্চ amount
পর্যন্ত। মাছ ধরতে spear লাগে (tutorial text, INFERRED gate)। Deposit: bones →
stock4, raw food → stock1, wood → stock2, stones → stock3।

**বর্তমান code:** `_villager_task`-এর wood/stone/food/fish (2.2s cycle),
`_deplete_node()`, `_go_deposit()`, deposit match; `_find_resource()`।

- 🔴 **Critical — অর্ধেক node-ই তোলা যায় না।** Food gather শুধু tile 175/176;
  meat (178), bone (179), fish node (177) click করলেও কিছু হয় না, action
  button-ও খুঁজে পায় না। ফলে bones জোগাড়ের পথই নেই বলতে গেলে (শুধু livestock
  মারলে instant bones)।
- 🔴 **High — cargo capacity নেই।** `cargo_n = 2 + skill` — skill 10 হলে এক
  trip-এ 12, chief কাছে থাকলে 18। Original-এ capacity 2–3, তাই trip-এর
  সংখ্যাই ছিল অর্থনীতির গতি। এখন অর্থনীতি 4–6 গুণ দ্রুত।
- 🔴 **High — node depletion ভুল node-এ লাগে।** `_deplete_node()` আশেপাশের
  5×5-এর **যেকোনো** node থেকে −1 করে — কাঠ কাটতে গিয়ে পাশের berry bush কমে
  যায়। কাঠ/পাথরের tile নিজে কখনো কমে না (original-এও terrain wood/stone
  deplete হয় না — এই অংশ ঠিক), কিন্তু ভুল node কমাটা ভাঙা।
- 🔴 **Medium — regrowth invented।** `_update_world()` (2108): random chance-এ
  type ≤3 node +1, cap 25 সবার। Original: প্রতি 512 tick (~25.6s) +1, cap =
  node-এর নিজের amount (20/20/20/15/25)। Meat/bone node regrow করে না
  (carcass decay করে — §10), code-এ type 4/5 regrow না করাটা ঠিক, কিন্তু
  cap/গতি ভুল।
- 🔴 **Medium — deposit-এ double counting।** Fish জমা দিলে `fish += n` **আর**
  `food += n`; meat/milk-ও একইভাবে দুই জায়গায় যোগ হয়; food জমা দিলে বাড়তি
  `fruit += 1`। Original-এ এক cargo এক stock-এই যায়। (Rice/fruit/fish/meat/
  milk আলাদা stock PLAN-এর recipe-র জন্য 🟡, কিন্তু double count plan-এ নেই।)
- 🔴 **Medium — store না থাকলে জাদু।** `_go_deposit()` store না পেলে village
  centre-এ গিয়ে জমা দিয়ে দেয়। Original-এ store-ই জমার জায়গা।
- ⚪ Fish: যেকোনো পানিতে click করলেই মাছ, spear লাগে না। Original gate
  INFERRED, তাই severity Medium — কিন্তু “fish where the fish splash, spear
  required” text-এর সঙ্গে মেলে না।

**Fix:** tile 177/178/179-কে gather target করো (task 10/15/13/16 অনুযায়ী);
cargo capacity 3 বসাও (cycle শেষে ভরলে deposit, না ভরলে আরেক cycle);
depletion শুধু আসল node-এ; regrowth 512 tick-এর হিসাবে নিজের cap পর্যন্ত;
deposit-এ এক cargo এক stock; store না থাকলে deposit হবে না, warning যাবে।

## 4. Cook / eat

**Original** (VILLAGERS §2.5, §6): cook kitchen slot-0; হাতে খাবার থাকলে task 54
রান্না — **প্রতি cycle-এ cooked food stock +1** (কাঁচা কাটে কিনা UNKNOWN), না
থাকলে task 37 কাঁচা খাবার আনতে যায়। খাওয়া task 70/71: বসে খায়, cooked stock
থেকে −1 করে কমে, hunger ধীরে ধীরে বাড়ে। Kitchen-এ বসার slot সীমিত (67/68)।
Kitchen না থাকলে starvation warning thought আসে।

**বর্তমান code:** `_cook_once()` (1748), eat task (`_villager_task`)।

- 🟡 **PLAN:** recipe 4টা (plain rice / meat-rice / fish-rice / jungle fruit),
  kitchen-এ বেশি বসা (PLAN 10, 18) — রাখতে হবে।
- 🔴 **High — রান্নায় খাবার বহুগুণ বেড়ে যায়।** Plain rice: rice 1 → cooked 3;
  meat/fish-rice: 2 উপকরণ → cooked 5; তার ওপর প্রতি cycle-এ milk থাকলে +1,
  raw food >2 হলে −2 করে আরও +2। এক cycle-এ (3s) cooked +7 পর্যন্ত। Original
  +1/cycle। Recipe plan-এ আছে, কিন্তু এই গুণিতক plan-এ নেই — invented।
- 🔴 **High — cook কাঁচা আনতে যায় না।** Stock থেকেই জাদুতে রান্না হয়; task 37
  (fetch) নেই। Cook kitchen-এ বসেই থাকে।
- 🔴 **High — খেতে kitchen/cook লাগে না।** Hunger কমলে মানুষ kitchen-এর দিকে
  যায়, কিন্তু kitchen না থাকলে **নিজের জায়গায় দাঁড়িয়ে** খেয়ে নেয়; cooked না
  থাকলে raw food খেয়ে hunger 75 হয়ে যায় (original-এ খাওয়া শুধু cooked
  stock থেকে)। খাবার একদম না থাকলেও mood +5 পেয়ে “খাওয়া শেষ” হয়ে যায়।
  বসার capacity-ও নেই (PLAN-এ “বেশি বসা”, অসীম নয়)।
- ⚪ Eat-এ hunger একবারে 95 — original-এ ধীরে বাড়ে, মোট কত ভরে UNKNOWN।
  Medium।

**Fix:** recipe রাখো কিন্তু প্রতি cycle-এ cooked +1 (বা recipe অনুযায়ী সর্বোচ্চ
+2, Zisan-কে জিজ্ঞেস করে); cook উপকরণ আনতে যাবে (fetch task); খাওয়া শুধু
kitchen-এর ভেতরে, cooked stock থেকে, slot capacity সহ; kitchen/খাবার না থাকলে
warning, জাদুতে খাওয়া নয়।

## 5. Sleep

**Original** (VILLAGERS §2.10, §3): task 65 hut-এ ঘুম/বিশ্রাম — mood বাড়ে
(task table-এ +3, hut slot-এ +5 বলা আছে), hunger/tired **কমে না**। Hut না
পেলে জায়গায় দাঁড়িয়ে ঘুম (79), তারপর alert/formation (80)। কোন hut-এ ঘুমায়
তা hut id দিয়ে বাঁধা; hut প্রতি living space +4 (PLAN-এ 10)।

**বর্তমান code:** sleep task — tired +14/s, mood +2/s, tired ≥98 হলে শেষ;
`_home_for()` (1060) capacity 10 ধরে hut বাছে।

- 🟡 **PLAN:** hut-এ 10 জন (PLAN 5) — `_home_for`-এর cap 10 ঠিক।
- 🔴 **Medium — hut ছাড়া ঘুমও সমান ভালো।** Hut না পেলে নিজের জায়গায় ঘুমায়,
  একই গতিতে tired ভরে। Original-এ 79 আলাদা task; hut-এর সুবিধা থাকার কথা।
- 🔴 **Medium — hut-এ assign করলে capacity check নেই।** `_assign_worker`-এ
  hut/chief_hut click করলে সরাসরি home_id বসে যায়, 10 পেরিয়ে গেলেও।
  Chief-এর বউ ছাড়া সবাই chief hut-এও ঘুমাতে পারে।
- ⚪ Tired ভরার গতি (+14/s, অর্থাৎ ~6s-এ পুরো) original-এ UNKNOWN; তবে
  hunger 20 থেকে 0 হতে লাগে ~65s, ঘুম মাত্র 6s — অনুপাতটা invented। Medium।
- 🔴 **Medium — ঘুম/খাওয়া শেষে আগের কাজে ফেরে না।** `done` হলে task idle;
  repeat gather থাকলেও ফেরে না (deposit-এর পর repeat চলে, কিন্তু eat/sleep
  interrupt-এর পর নয়)। Original-এ “আগের কাজে ফেরা” সিদ্ধান্তের ক্রমে আছে।
  অবশ্য বর্তমানে eat/sleep শুধু idle মানুষকেই interrupt করে (§6), তাই এই
  ভাঙাটা needs ঠিক করলেই সামনে আসবে।

**Fix:** hut-এর বাইরে ঘুম ধীর/কম mood; assign-এও capacity 10 check; eat/sleep
শেষে আগের task/repeat-এ ফেরা।

## 6. Mood / hunger / tired — drain ও threshold

**Original** (VILLAGERS §3): meter 0–99। Drain task অনুযায়ী: লড়াইয়ে 35 tick-এ
−1, সাধারণ কাজে 65 tick-এ −1, idle-এ 100 tick-এ −1, ঘুমে কমে না; hunger আর
tired-এর period আলাদা column (`period50`/`chance52`, 127 = কমে না)। Enemy-র
5 গুণ ধীরে। Meter 0 হলে প্রতি decay-তে −1 HP। Threshold: tired ≤20 (mood ≤5
হলে ≤50) হলে ঘুম, hunger ≤20 (mood ≤5 হলে ≤50) হলে খাওয়া, mood ≤30 হলে
disco; disco না থাকলে mood ≤5-এ কাজ ছেড়ে idle। Mood হিসাব প্রতি 32 tick-এ:
task-এর mood মান (−3 আক্রমণ, −1 বেশিরভাগ কাজ, +3 idle/ঘুম, +5 mating) +
building bonus − hunger/tired বেশি হলে −1 করে − hut না থাকলে বাড়তি −।
Chief মরলে সবার mood −25।

**বর্তমান code:** `_update_villagers()` (1479)।

- ✅ **Drain-এর গতি ঠিক।** `20/35`, `20/65`, `20/100` per second — 20 tick/s
  ধরে original period-এরই রূপান্তর। Enemy ÷5-ও ঠিক। HP drain-ও একই হারে।
  Mood প্রতি 1.6s (=32 tick) হিসাবে −3/−1/+3 — ঠিক।
- 🔴 **Critical — needs শুধু idle মানুষের।** Check চলে শুধু
  `task in [idle, move, story, bath]` হলে। Gather/cook/train/craft/fight করা
  মানুষ hunger/tired 0 হলেও কাজ চালিয়ে যায়, HP কমতে কমতে মরে। Original-এ
  player order needs-কে আটকায় ঠিকই, কিন্তু নিজের loop-এর কাজ (gather deposit
  loop, cook) needs-এর কাছে হার মানে — সিদ্ধান্তের ক্রম সবার জন্য।
- 🔴 **High — জোড়া বাঁধা আর চিকিৎসা সিদ্ধান্তে নেই।** Original ক্রমে mating
  সবার আগে, তারপর sleep/eat/disco, তারপর HP < ⅔ বা রোগ হলে sanctuary।
  Code-এ autonomous mating নেই (§11), আহত/রোগী নিজে sanctuary-তে যায় না
  (shaman ঘুরে চিকিৎসা করে — সেটা PLAN 8 🟡, কিন্তু রোগীর নিজে যাওয়াটাও
  original)।
- 🔴 **Medium — disco শুধু enemy-র।** `mood<=30 and task=="idle" and
  tribe!=0` — player-এর মানুষ mood কমলে disco-তে যায় না। PLAN 40 (idle
  দাঁড়িয়ে থাকা) দিয়ে এটা ব্যাখ্যা হয় না; needs interrupt idle-এর ক্ষেত্রে
  চলার কথা ছিল।
- 🔴 **Medium — mood-এর building bonus আর hut-না-থাকার penalty নেই।**
  Building mood table (armoury −1/0/+1, hut 0/+2/0, disco +2/+3/0 ইত্যাদি)
  code-এ নেই-ই। Hunger/tired penalty threshold ≤20 ধরা — original-এ “বেশি
  হলে” ঠিক কত, UNKNOWN (⚪)।
- 🔴 **Low — meter 100 পর্যন্ত যায়।** Eat/sleep/disco-তে clamp 0–100, original
  0–99। Hunger/tired-ও 100।

**Fix:** needs check সব autonomous task-এ চালাও (শুধু সরাসরি player order
চলাকালে আটকাও, order শেষ হলেই needs); ক্রম বসাও mating > sleep > eat > disco
> heal > আগের কাজ; player-এর জন্যও disco; building mood bonus table যোগ;
clamp 99।

## 7. Training / skills

**Original** (VILLAGERS §4): 2 combat skill (melee, throwing) + 7 civilian
(building/labour, armourer, cook, DJ, shaman, guard, scout)। Training building-এ
থাকলে skill বাড়ে chance অনুযায়ী, cap: civilian 10, **combat 5 (building
upgrade হলে 7)**, scout 10। Gym/range/PIA-তে max HP আর গতি/দৃষ্টিও বাড়ে।
Warrior হতে হাতে weapon লাগে; **অস্ত্র ছাড়া training হয় না**। Skill বেশি =
কাজের progress দ্রুত। জন্মের সময় কিছু skill random বেশি থাকে; level setup-এ
profile tier অনুযায়ী skill বসে (STAGE0 §2)।

**বর্তমান code:** একটাই `skill` (শুরুতে random 1–4), train task-এ প্রতি 4s-এ
+1, cap 10, সঙ্গে max_hp +4 (অসীম), weapon না থাকলে পরে `_take_weapon()`।

- 🟡 **PLAN:** gym+range+PIA এক training building (PLAN 12) — রাখতে হবে।
- 🔴 **High — 9 skill গলে 1টা।** Melee/throwing আলাদা নেই, cook/DJ/shaman/
  armourer/guard/scout skill নেই। ফলে DJ-র mood effect, cook-এর গতি, shaman-এর
  ক্ষমতা — কিছুই skill দিয়ে বদলায় না। এক skill সব কাজের গতি বাড়ায়
  (`_work_rate` 1473: `1 + skill×0.12`)।
- 🔴 **High — combat cap 10, প্রতি 4 সেকেন্ডে +1।** Original cap 5/7, chance
  অনুযায়ী ধীরে। এখানে 40 সেকেন্ডে সবাই max skill, max_hp-ও প্রতি ধাপে +4 করে
  বাড়তেই থাকে (train চালিয়ে গেলে HP অসীম)।
- 🔴 **Medium — অস্ত্র ছাড়াই training হয়**, weapon পরে জোটে। Original-এ উল্টো।
- 🔴 **Medium — scout/guard আলাদা training নেই।** Scout শুধু ঘোরে আর drum
  বাজায়; দৃষ্টি radius fog-এ 30 বনাম 24 (invented, ⚪ original radius UNKNOWN,
  কিন্তু scout/tower বেশি দেখে তা PROVEN)।

**Fix:** skill আলাদা করো (melee, throwing, আর civilian অন্তত cook/armourer/DJ/
shaman/guard/scout/labour); training-এ weapon বাধ্যতামূলক; combat cap 5,
training level 2+ হলে 7; skill বাড়া chance-ভিত্তিক ধীর; max_hp বাড়ার cap।

## 8. Weapons — damage / range / cost

**Original** (VILLAGERS §2.4, §2.7): 6 weapon — club, stone, spear, stone axe,
bone mace, tomahawk। Craft chain (armoury): club কাঠ 5, spear কাঠ 5+পাথর 2,
stone axe কাঠ 4+পাথর 4, bone mace কাঠ 5+হাড় 3, tomahawk কাঠ 4+হাড় 4; তারপর
বানানোর কাজ (52) হয়ে stock-এ জমা (26)। Trap: net কাঠ 10, spring কাঠ 10+পাথর 5,
pit কাঠ 5+পাথর 10 → মাটিতে বসানো (27)। Store থেকে weapon নেওয়া task 44–49,
**পুরনো weapon stock-এ ফেরত যায়**; খালি হাতের মানুষ নিজে বেছে নেয় (50,
skill/stock দেখে), call to arms-এ এটাই চলে। Stone craft chain-এ নেই (stock6
পাথর থেকে derived হওয়ার ইঙ্গিত আছে, STAGE0 §1)।

**বর্তমান code:** `WEAPONS` table (56–62), craft task, `_take_weapon()` (1764)।

- ✅ **5টা craft cost হুবহু ঠিক** (club/spear/axe/mace/tomahawk)।
- 🟡 **PLAN:** নতুন weapon bow, shield, bone knife, sling, torch, bamboo spear;
  উপকরণ leather (পশু থেকে) আর vines (জঙ্গল থেকে) (PLAN 11/16)।
- 🔴 **Medium — নতুন weapon-এর cost-এ plan-এর উপকরণই নেই।** Bow শুধু কাঠ 4
  (vines নেই), shield শুধু কাঠ 4 (leather নেই), bone knife হাড় 2, sling
  কাঠ1+পাথর1, torch কাঠ2, bamboo spear কাঠ3+পাথর1 — সব invented, আর
  leather/vines stock জমলেও খরচ হয় না। Stone cost পাথর 1 invented।
- 🔴 **High — craft chain নেই।** Armourer দাঁড়িয়ে 5s পর stock থেকে সরাসরি
  cost কেটে weapon বানিয়ে ফেলে; material আনা-নেওয়া (28–32 → 52 → 26) নেই।
  Trap আরও খারাপ: build menu থেকে **ফ্রি, সঙ্গে সঙ্গে** বসে যায়
  (`_place_build_mode` 2429), কোনো cost/worker নেই (বাঘের pit trap PLAN 32 🟡,
  কিন্তু ফ্রি নয় — original trap-এর cost আছে)।
- 🔴 **High — store থেকে weapon নেওয়ার order নেই।** Store-এ click মানে deposit
  task; player কোন weapon নেবে বেছে দিতে পারে না। `_take_weapon` নিজের
  পছন্দের ক্রমে (tomahawk > bow > spear…) তুলে দেয়, পুরনো weapon ফেরত যায় না
  (হারিয়ে যায়)। Nursery graduate নিজে weapon নেবে (PLAN 14) — বয়স 12/14
  পেরোনোর কোনো event-ই নেই, তাই এটা implement হয়নি।
- 🔴 **Medium — shield/torch weapon হিসেবে গণ্য।** Shield হাতে নিলে dmg 1-এর
  “অস্ত্র” হয়ে যায়, `shield` flag কখনো true হয় না, তাই defence bonus মৃত
  code। Torch হাতে থাকলে বাঘ পালায় (`_update_animals`) — PLAN 16-এর “বাঘ ভয়
  পায়” 🟡 ঠিক আছে, কিন্তু torch-ও মূল weapon দখল করে।
- ⚪ Damage/range মান invented (§2) — original-এ weapon-ভিত্তিক flat damage
  নেই।

**Fix:** craft-এ material fetch chain ফেরাও; trap-এ cost + বসানোর কাজ; store
click-এ weapon বেছে নেওয়ার order (44–50), পুরনো weapon ফেরত; bow-তে vines,
shield-এ leather cost; shield আলাদা slot-এ defence দেবে; nursery graduate
event।

## 9. Enemy AI / waves

**Original** (ENEMY-AND-CODEMAP §1; VILLAGERS §7; GAME-STRUCTURE §2.7): শত্রু
পূর্ণ village AI। কাজের table প্রতি level-এ data-তে বাঁধা (M জন worker: q1-এ 9,
q6-এ 29), বাকিরা military — gym/range-এ training, নাহলে rally point-এ জড়ো।
Building বানায় data-র build order অনুযায়ী নির্দিষ্ট জায়গায়; HP ¼-এর নিচে
repair, level কম থাকলে upgrade; প্রতি AI tick-এ একটা কাজ। Wave ঘড়ি মেনে আসে:
আকার `clamp(base + tick/growth/1000, 0, max)`, attacker সংখ্যা `x/2 + rand(x+1)`,
বাছাই অস্ত্রধারী বড়দের মধ্যে skill ≥ cap/2 দেখে; **সৈন্য কম পড়লে rally
point-এ নতুন সৈন্য spawn হয়**। Waypoint ধরে ধাপে ধাপে আসে (প্রতি 150 tick)।
Player ওদের এলাকায় ঢুকলে military তাড়া করে। Raid-এ বাচ্চা চুরি করে। Hard-এ
wave +1, skill cap বেশি, q≤6-এ interval কম (q7–11-এ কমে না)। Retreat নেই
(INFERRED)। শত্রুর stock প্রায় অসীম (×20, STAGE0 §2)।

**বর্তমান code:** `_enemy_ai()` (2178, প্রতি 2s), `_send_wave()` (2143),
`_update_world`-এর wave timer, `_weakest_base()`।

- 🟡 **PLAN:** 40 বছরের আগে enemy attack নয় (PLAN 42); শত্রুও সব system পাবে,
  দুর্বল base বেছে আক্রমণ, রাতের raid, ফসল পোড়ানো, গরু চুরি, অর্ধেক মরলে
  পালানো, shaman-এর জাদু (PLAN 17/20/30, MASTER-PLAN §6) — দিক ঠিক।
- 🔴 **Critical — wave আক্রমণই করে না** (§0)। `_send_wave` target_id ছাড়া
  `fight` দেয়, `_villager_task` target না পেয়ে idle করে। 40 বছর পরেও শত্রু
  কখনো আসবে না। Level 4-এর 10 wave-ও এই পথেই আসে, তাই ওই level-ও ভাঙা
  (wave “survived” গোনা হয় 45s timer-এ, আক্রমণকারী বেঁচে থাকলেও)।
- 🔴 **High — attacker বাছাই ভুল।** তালিকার প্রথম বড়দের নেয়, skill/weapon
  দেখে না; weapon না জুটলে খালি হাতেই “আক্রমণে” যায়। Spawn-এর লুকানো
  সৈন্য নেই, waypoint/rally নেই — সোজা weakest base-এর দিকে হাঁটার কথা ছিল।
- 🔴 **High — শত্রু building বানায় না, upgrade করে না।** `_enemy_ai`-তে শুধু
  HP < 25% হলে repair-এর লোক পাঠানো আছে। নতুন ঘর, upgrade, build order —
  নেই। অথচ শুরুতে `_finish_level_setup` শত্রুকে সব ঘর বসিয়ে দেয় (§12), তাই
  ঘাটতিটা চোখে পড়ে না, কিন্তু ভাঙা ঘর আর ওঠে না।
- 🔴 **Medium — শত্রুর অর্থনীতি দ্বিগুণ।** প্রতি 2s-এ ফ্রি `wood+2, stone+1,
  food+2` যোগ হয়, আবার ওর মানুষ সত্যিই gather-ও করে। Original-এ শত্রুর
  stock শুরু থেকেই বিশাল, কিন্তু এমন per-tick ফ্রি আয় নেই।
- 🔴 **Medium — “বুদ্ধি” মানে instant জাদু।** ফসল পোড়ানো, গরু চুরি, spell —
  সব দূর থেকে সঙ্গে সঙ্গে ঘটে, কেউ হেঁটে আসে না। PLAN-এ শত্রুর এই আচরণ
  আছে, কিন্তু সৈন্য/shaman গিয়ে করবে — teleport করে নয়।
- ✅ Wave base/max table (`WAVE_TABLE`, 64) হুবহু ঠিক; hard-এ +1 আর q≤6-এ
  interval কম — ঠিক। কিন্তু আকার বাড়ার হিসাব `base + sim_time/240` invented
  (original growth data-ভিত্তিক), আর skill cap hard-এ বাড়ে না।

**Fix:** wave attacker-কে আসল target দাও (base-এর building/মানুষের id, পথে
waypoint); বাছাই skill ≥ cap/2 অস্ত্রধারী; কম পড়লে rally spawn; enemy build
order + upgrade ফেরাও; ফ্রি stock আয় বাদ; raid/spell-এর জন্য লোক পাঠাও।

## 10. Animals — species / spawn / damage

**Original** (VILLAGERS §8; STAGE0 §3): আলাদা 22 slot। 3 species: HP
`[30,50,20]`, aggression `[5,100,0]`, damage `[2,4,0]`, carcass amount
`[25,15,15]`। Species 1 সবচেয়ে বিপজ্জনক (বাঘ জাতীয়), species 2 শান্ত — মার
খেলে পালায়। Spawn map-এর “জন্তুর বাড়ি” (home point) থেকে timer ধরে, প্রতি
বাড়িতে cap, species mix data-তে। বাড়ির চারপাশে ঘোরে; 6 tile-এর মধ্যে
মানুষ/building দেখলে target, 5 tile-এর বেশি দূরে গেলে ছেড়ে দেয়। কামড়ে
species অনুযায়ী damage (species 1: 2–4 HP), বাচ্চা মারলে warning, building-ও
ভাঙতে পারে। মরলে **carcass node type 6** (amount species অনুযায়ী), gather
task 12 → raw food; carcass প্রতি 128 tick-এ −1 decay, শেষ হলে **bones node
type 7, amount 15**, gather task 16 → bones।

**বর্তমান code:** `_add_animal()` (978-এর দিকে), `_update_animals()` (2018),
`_respawn_animals()` (2082), `_kill_animal()` (1911)।

- ✅ HP/damage মিলেছে: boar 30/2, tiger 50/4, deer 20/0 — species 0/1/2-এরই
  মান। বাঘের কামড় 2–4-ও ঠিক (`dmg×0.5` থেকে `dmg`)।
- 🟡 **PLAN:** cow/buffalo/goat খাবারের পশু, গোয়াল/রাখাল/দুধ/বাছুর (PLAN 3,
  22, 31); রাতে বেশি বাঘ (16); বাঘ ফাঁদ/খাঁচা (32)।
- 🔴 **Critical — carcass তোলা যায় না, bones হয় না** (§0, §3)। মরা জন্তু
  tile 178 amount 15 সবার জন্য (species অনুযায়ী 25/15/15 নয়), decay নেই,
  bones node-এ রূপ নেয় না, আর ওই tile gather-ই করা যায় না। Livestock মারলে
  উল্টো instant `meat+8, leather+2, bones+3, food+8` (double count সহ)।
- 🔴 **High — aggression নেই।** Boar (species 0, aggression 5) নিজে কাউকে
  তাড়া করে না, শুধু 20px-এর মধ্যে কেউ এলে কামড়ায়। বাঘ target নেয় 120px
  (রাতে 190px) দূর থেকে — tile হিসাবে প্রায় 5–9 tile, original 6 tile acquire
  / 5 tile drop-এর কাছাকাছি হলেও drop নিয়ম নেই; একবার target নিলে পেছনে
  ছুটতেই থাকে। মার খেলে শান্ত জন্তু পালায় না, দাঁড়িয়ে মার খায়। Building
  আক্রমণ করে না, বাচ্চা খেলে warning নেই।
- 🔴 **High — spawn যেখানে-সেখানে।** Wild < 22 হলে প্রতি 10s-এ map-এর যেকোনো
  খালি জায়গায় একটা জন্তু জন্মায় (`_random_land`) — গ্রামের মাঝখানেও বাঘ
  আসতে পারে। Original-এ home point, cap, mix বাঁধা। শুরুতেও প্রতি level-এ
  18টা wild জন্তু ছড়িয়ে দেওয়া হয়, tutorial (q0) আর peaceful plot of land
  (q11)-এও বাঘ থাকে।
- 🔴 **Medium — 22 cap শুধু wild-এর।** Livestock cap-এর বাইরে (PLAN-এ পাল
  বাড়বে, তাই দিকটা ঠিক), কিন্তু wild respawn-এ species mix invented
  (deer/boar/tiger), q3-র 14টা species-1 setup ঠিকমতো বসে কিনা তা
  `_load_original_level`-এর animal entry থেকে আসে — তার ওপর আরও 18টা যোগ হয়।

**Fix:** carcass node type 6 (amount 25/15/15) → decay 128 tick → bones node
15; gather task 12/16 চালু; aggression অনুযায়ী আচরণ (boar মাঝে মাঝে আক্রমণ,
শান্ত জন্তু মার খেলে পালাবে); spawn home point থেকে cap/mix মেনে; tutorial/
peaceful level-এ বাঘ নয়।

## 11. Birth / death / ageing

**Original** (VILLAGERS §5): জোড়া বাঁধার শর্ত — দুজনের mood ≥75, ছেলে-মেয়ে
জোড়া, ফাঁকা hut, tribe cooldown শেষ (~750 tick ≈ 37s); love potion জোর করে।
Hut-এ গেলে (109/110 → 111) hut counter বাড়ে, পূর্ণ হলে **2 বছর বয়সী** বাচ্চা
জন্মায়। Tribe-এ 50 জন পূর্ণ হলে জন্ম বন্ধ; hut প্রতি living space +4। 12 বছরে
adult। বয়স বাড়ার গতি: বাচ্চা ~12.5s/বছর, player ~25s/বছর, enemy ~40s/বছর।
Max HP বয়স অনুযায়ী বাড়ে, 30-এর পর থামে, বুড়ো হলে কমে — **100 বছরে max HP
0, বার্ধক্যে মৃত্যু**। মৃত্যু: লড়াই, জন্তু, না-খাওয়া/না-ঘুমানো, রোগ, বার্ধক্য।
Chief মরলে mood −25, **player-কে নতুন chief বেছে দিতে হয়**।

**বর্তমান code:** `_marry()` (989-এর দিকে), `_try_marry()` (1111), `_birth()`
(1923), `_kill()` (1869), ageing `_update_villagers`।

- 🟡 **PLAN:** বিয়ে/church/Father, বয়স 14, বিধবার আবার বিয়ে, 2–3 বউ, বাচ্চা
  শুধু spouse-এর সঙ্গে (PLAN 7, 25); chief পরিবার, chief-এর ছেলে পরের chief,
  জন্ম থেকে শক্তিশালী (6); কবর (9); 1 minute = 1 year (21); population limit
  নেই (36)।
- 🔴 **Critical — স্বাভাবিক জন্মই হয় না।** Pregnancy বসে শুধু baby magic
  spell-এ আর shaman-এর random baby magic-এ (`_shaman_cycle` 1815)। দম্পতি
  নিজে থেকে hut-এ যায় না, mood ≥75 শর্ত নেই, cooldown নেই, living space
  check নেই। অর্থাৎ shaman না থাকলে জনসংখ্যা বাড়বেই না — original-এর মূল
  loop উল্টে গেছে। (PLAN-এ baby magic বাড়তি, মূল পথ নয়।)
- 🔴 **High — বয়স/HP curve নেই।** সবার বয়স একই গতিতে (60s/বছর, PLAN 21
  অনুযায়ী ঠিক), কিন্তু enemy-র ধীর বয়স, বাচ্চার দ্রুত বড় হওয়া নেই; HP =
  `60 + age`, max HP বয়সে কমে না; 85 পেরোলে −1.2 HP/s করে মরে — invented।
  12 বছরে adult হওয়ার কোনো event নেই (কাজের বয়স code-এ জায়গায় জায়গায় 14,
  PLAN-এ বিয়ের বয়স 14 — দুটো গুলিয়ে গেছে)।
- 🔴 **High — chief succession automatic।** Chief মরলে chief_child, না থাকলে
  তালিকার প্রথম বড় মানুষ নিজে থেকে chief হয়ে যায়। PLAN 6 অনুযায়ী chief-এর
  ছেলে হবে ঠিক, কিন্তু ছেলে না থাকলে PLAN 24 অনুযায়ী **player বেছে দেবে**
  (cook/Father/shaman বদলির মতোই) — code-এ বেছে দেওয়ার সুযোগ নেই। Cook/
  Father/shaman মরলেও বদলি automatic-ও হয় না, player-ও বাছতে পারে না;
  role শূন্য পড়ে থাকে যতক্ষণ না কাউকে assign করা হয়।
- 🔴 **Medium — মৃত্যুতে বাড়তি invented শাস্তি।** Spouse-এর mood −30, প্রতিশোধের
  ভাঙা fight (§2)। কবর PLAN 9 অনুযায়ী আছে, কিন্তু funeral-এর ডাক সবার চলমান
  order override করে দেয় (পরিবার + idle — PLAN 24 অনুযায়ী ঠিক, কিন্তু কাজ
  করা পরিবারের সদস্যের order-ও ভাঙে)।
- ✅ জন্মে বয়স 2, chief-এর বাচ্চা শক্তিশালী (skill 8, HP 130), chief মরলে
  mood −25 — ঠিক।

**Fix:** autonomous mating ফেরাও (mood ≥75, ফাঁকা hut, cooldown; বিয়ের নিয়ম
PLAN অনুযায়ী spouse-only); living space = hut×10 check; বয়স অনুযায়ী max HP
curve, 100 বছরে মৃত্যু; chief/cook/Father/shaman বদলি player বাছবে (chief-এর
ছেলে থাকলে সে-ই)।

## 12. Buildings — cost / HP / worker / size, level setup

**Original** (GAME-STRUCTURE §2.5; buildings-data.md): 12 building, size/HP/
build cost/upgrade cost/worker/mood table PROVEN। Max level 3; L3 HP সবার 90
(armoury 70), chief hut HP 120→70→90 — data-র অদ্ভুতুড়ে মান। বসালে আগে
construction proxy, idle মানুষ নিজে recruit হয়ে আসে (task 77), material
আনা-নেওয়া (38–43), HP পূর্ণ হলে আসল building; খরচ কাজের অনুপাতে কাটে (99)।
Upgrade/repair-এ মানুষ বের করে দেওয়া হয়। Demolish আছে। Building বসাতে stock
+ প্রয়োজনীয় role লাগে (“need resources!”, “we need a cook…”)। প্রতি tribe
সর্বোচ্চ 30 building। Level setup data-তে বাঁধা (STAGE0 §2): q0-তে 9 জন + chief
hut, stock সব 0; q2-তে 11 জন/7 ঘর, stock `[0,30,20,20,0,2,0,2,0,0,0]`; q7–q11-এ
`[0,10,20,10,5,0,0,0,0,0,0]`; enemy stock বিশাল (×20); q1/q6-এ player-এর
গ্রাম আগের level থেকে carryover হয়।

**বর্তমান code:** `BUILDINGS` (36–51), `_place_build_mode()` (2429),
`_upgrade_selected()` (1216), `_new_stock()` (597), `_finish_level_setup()` (853),
`_load_original_level()`।

- ✅ **Cost/size প্রায় হুবহু।** 12টার মধ্যে যেগুলো আছে, build/upgrade cost সব
  মিলেছে; size-ও (hut 4×2 PLAN-এর বড় hut 🟡, training gym-এর 5×4)।
- 🟡 **PLAN:** L3 HP drop fix (16) — training 110, disco 120, chief hut
  120/130/140 করা হয়েছে। কিন্তু chief hut-এর **L2-ও** 70 থেকে 130 — plan-এ
  শুধু L3 fix ছিল, L2 বদলানো বাড়তি। Medium।
- 🔴 **Critical — level setup বদলে দেওয়া।** সব tribe সব level-এ একই stock
  (cooked 20, food 60, wood 120, stone 80, bones 20, rice 20…) নিয়ে শুরু করে।
  তার ওপর `_finish_level_setup` প্রতি tribe-কে জোর করে church/shop/byre/
  sanctuary/kitchen/store/armoury/training/disco/nursery বসিয়ে দেয়, low-chief
  জমিদারি + 6 জন মানুষ + গরু-ছাগল + ধানক্ষেত যোগ করে। ফলে q0 tutorial-এও
  পূর্ণ গ্রাম, q3-তে শত্রুর গ্রাম original-এর চেয়ে বড়, q1/q6 carryover নেই
  (12 জনের তৈরি গ্রাম বসে)। PLAN 17/20-তে শত্রুও সব system পাবে ঠিকই, কিন্তু
  MASTER-PLAN §8 অনুযায়ী stage 1 = original game হুবহু; শুরুতে সব বসিয়ে
  দেওয়া plan-এ নেই।
- 🔴 **High — construction নেই বললেই চলে।** বসানোর সঙ্গে সঙ্গে পুরো cost কেটে
  যায়, selected (না থাকলে প্রথম 3 জন বড়) মানুষ গিয়ে 20s-এ (progress
  0.05/s, সব building একই) বানিয়ে ফেলে। Material hauling, নিজে recruit,
  অনুপাতে খরচ — নেই। জায়গা check-ও নেই: পানিতে, গাছে, আরেক building-এর
  ওপরে বসানো যায়; role requirement (cook/shaman…) check নেই।
- 🔴 **High — upgrade instant + full heal।** Cost দিলেই level বাড়ে, HP পুরো
  ভরে যায়, ভেতরের মানুষ বের হয় না, কাজ লাগে না। Repair ফ্রি, 4 HP/s।
  Demolish নেই।
- 🔴 **High — capture সব level-এ।** Chief hut/low chief/hut/store HP 0 হলে
  75% সম্ভাবনায় attacker-এর হয়ে যায় (`_destroy_building`)। PLAN-এ জমিদারি
  দখল আর level 4-এর capture আছে 🟡, কিন্তু সব building সব level-এ random
  capture original-এ নেই; destroy-all win-ও এতে আটকে যায় (§13)।
- 🔴 **Medium — building footprint পথ আটকায় না।** `_blocked_tile` building
  দেখে না; `_move_towards`-এর corner-steering শুধু এড়িয়ে যাওয়ার চেষ্টা করে,
  মানুষ ঘরের ভেতর দিয়ে হেঁটে যেতে পারে।

**Fix:** level setup STAGE0 table অনুযায়ী বসাও (stock সহ), q1/q6 carryover;
`_finish_level_setup`-এর জোর করে বসানো বাদ (নতুন system building player/
enemy বানাবে); construction-এ material hauling + recruit + অনুপাতে খরচ;
placement check (খালি জমি, role); upgrade-এ কাজ + evacuate; demolish যোগ;
capture শুধু জমিদারি/level 4-এর নিয়মে।

## 13. Win / lose

**Original** (GAME-STRUCTURE §1; LEVELS §1): flag bit1 = সব enemy building
ধ্বংসে win (শুধু q1, q4, q6); bit2 = player-এর building slot 1 ধ্বংসে lose
(q3 ছাড়া সব); population 0 হলে সবসময় lose। q0/q2/q3/q5-এর win scripted event
থেকে (21 event, কাজ UNKNOWN; q3-তে chief-alive check)। প্রতি level-এর duration
আছে (q1 অসীম, q6 মাত্র 7,500 tick)। Win-এ q<5 হলে q+1, q6→q7; q5 win-advance
anomaly (bug)। Tutorial pass না করলে campaign locked।

**বর্তমান code:** `_check_win_lose()` (2282)।

- 🟡 **PLAN:** সব level খোলা (1), q5 bug fix (16), level 4 capture + 10 wave
  (28), q11 peaceful village।
- 🔴 **High — একটাই win নিয়ম সবার জন্য।** Enemy population 0 **এবং** enemy
  building 0 হলেই win (q0/q11 বাদে)। Scripted win, duration, slot-1 building
  lose, chief-alive — কিছুই নেই। Capture-এর কারণে enemy building নিজের হয়ে
  গেলে win সহজ হয়ে যায়, আবার enemy মানুষ বেঁচে থাকলে building ভাঙলেও win
  আসে না (original q1/q4/q6-এ আসত)।
- 🔴 **High — level 4-এর wave গোনা ভুয়া।** Capture যেকোনো building দখলেই
  হয়ে যায়, wave আক্রমণ করে না (§9), 45s timer-এ “survived” বাড়ে। 10 wave
  মানে শুধু 10×~2 মিনিট অপেক্ষা।
- 🔴 **Medium — q0 tutorial-এও হার সম্ভব, শেখানো নেই।** Population 0 হলে
  defeat; tutorial dialogue/objective নেই (PLAN 26: নতুন tutorial শেখানো হবে
  না, কিন্তু original tutorial-এর কাঠামো থাকার কথা)।

**Fix:** per-level win/lose flag বসাও (destroy-all শুধু q1/q4/q6, বাকিগুলোতে
scripted objective অন্তত সরল রূপে); duration; slot-1 lose; level 4-এ আসল
wave ঠেকালে তবেই count।

## 14. Chief bonus

**Original** (VILLAGERS §4; STAGE0 §1): chief নিজে আর ±4 tile-এর মধ্যে সবাই
কাজে/লড়াইয়ে ×1.5; gather cargo-তেও ×3/2 (player)। Chief's hut তার বাড়ি,
slot 0-তে ঘুম (65), elder/meeting slot 103/104।

**বর্তমান code:** `_chief_near()` (1469) — দূরত্ব < 4×22 = 88px; `_work_rate`-এ
×1.5, gather cargo-তে ×1.5।

- ✅ কাজ আর gather-এ bonus ঠিক; chief নিজেও পায়।
- 🔴 **Medium — লড়াইয়ে bonus নেই** (§2)। দূরত্ব px-এ গোল, original tile-এ
  ±4 (22×16 tile, তাই y-দিকে কম) — 4x map-এ tile ছোট হওয়ায় radius আসলে
  original-এর তুলনায় ছোট/বড় কিনা হিসাব করা হয়নি। ⚪ Medium।
- 🔴 **Medium — chief-এর আলাদা আচরণ নেই।** Chief-কে যেকোনো কাজে assign করা
  যায়, chief hut-এ স্ত্রীসহ থাকা (PLAN 6) নিশ্চিত করা হয় না — `_home_for`
  শুধু chief-কে chief hut দেয়, বউকে নয়।

**Fix:** combat-এ ×1.5; chief পরিবার chief hut-এ; chief-কে সাধারণ worker
assign আটকাও বা সতর্ক করো।

## 15. Disease

**Original** (VILLAGERS §5): অসুস্থ মানুষ পাশের 3×3 tile-এর বড়দের মধ্যে
ছড়ায়; building-এর ভেতরে থাকলে পুরো building রোগাক্রান্ত হয়। রোগে −1 HP করে
কমে। Shaman সারাতে পারে, সেরে গেলে কিছুদিন সুরক্ষা (immunity) থাকে। Disease
spell দিয়ে শত্রুর জায়গায় রোগ ফেলা যায়। রোগী sanctuary-তে যায় (HP < ⅔ বা
রোগ হলে, সিদ্ধান্তের ক্রমে)।

**বর্তমান code:** `_update_disease()` (1934), `_random_event`-এ outbreak।

- 🟡 **PLAN:** 3 নতুন রোগ — লাল রোগ (sanctuary-র সামনে শোয়া), কলেরা (নদীতে
  গেলে মাছ 10 বছর মৃত), গাছ-রোগ (PLAN 8); shaman ঘুরে চিকিৎসা, সহকারী ওষুধ
  আনে।
- 🔴 **High — original রোগের কাঠামো নেই।** Spread শুধু একই tribe-এর 30px-এর
  মধ্যে random chance-এ; building-এর ভেতরে ছড়ানো নেই; immunity নেই; রোগী
  নিজে sanctuary-তে যায় না (লাল রোগীকে প্রতি frame-এ `move` task দিয়ে
  reset করা হয় — `_set_task` বারবার ডাকায় timer/state reset হতে থাকে)।
- 🔴 **Medium — সংখ্যা invented।** HP −0.12/s, কলেরা 45s-এ নদীতে, গাছ-রোগ
  90s-এ পুরো গাছ, outbreak প্রতি ~90s-এ random একজন। PLAN-এ আচরণ আছে, এই
  সময়গুলো নেই। মাছ 10 বছর = 600s হিসাবটা ঠিক (1 min = 1 year) ✅।
- 🔴 **Medium — shaman সহকারী ওষুধ আনে না।** `medicine` task আসলে food node
  থেকে “medicine” cargo তোলে; জঙ্গলের ওষুধের আলাদা node নেই।

**Fix:** spread 3×3 tile + building-এর ভেতরে সবার; সারলে immunity; রোগী নিজে
sanctuary-র সামনে যাবে (একবার task, বারবার reset নয়); ওষুধের node আলাদা করো।

## 16. Shaman spells

**Original** (VILLAGERS §2.8): shaman sanctuary slot-0 (57), রোগী থাকলে
চিকিৎসা (55) **+10 HP** করে। 4 spell: 94 healing (+10 HP), 95 defence (রোগ
সারায় + সুরক্ষা flag), 96 love potion (mood 99, জোড়া বাঁধতে পাঠায়), 97
disease (শত্রুর জায়গায় রোগ)।

**বর্তমান code:** `_cast_spell()` (1321), `_shaman_cycle()` (1815),
`_cycle_spell()` (1168)।

- 🟡 **PLAN:** নতুন spell fire, crop curse, baby magic, tree disease (PLAN 30),
  আগের 4টাও থাকবে; সব spell-এ জঙ্গলের ওষুধ লাগবে (MASTER-PLAN §6); শত্রুর
  shaman-ও পারবে।
- 🔴 **High — spell instant, দূরত্ব/সময় নেই।** Player যেখানে click করে সেখানেই
  সঙ্গে সঙ্গে ঘটে; shaman থাকা লাগে না (থাকলে শুধু 2s “spell” task-এর ভান),
  sanctuary লাগে না, cooldown নেই, খরচ শুধু medicine 1। Original-এ spell
  shaman-এর কাজ, sanctuary থেকে হয়।
- 🔴 **Medium — মাত্রা বদলে গেছে।** Heal: 80px-এর মধ্যে সবাই +25 HP ও রোগ
  সারা (original একজনে +10)। Defence: পুরো tribe-এর রোগ সারা, সুরক্ষা flag
  নেই। Love potion: 60px-এর সবাই mood 99 + বিয়ের চেষ্টা (original একজন)।
  Shaman-এর নিজের চিকিৎসা +30/2.5s (original +10/cycle)।
- 🔴 **Medium — baby magic-ই একমাত্র জন্মের পথ** হয়ে গেছে (§11) — spell-এর
  ভূমিকা plan-এর চেয়ে অনেক বড়।

**Fix:** spell-এর জন্য shaman + sanctuary বাধ্যতামূলক, cast time/cooldown,
range সীমিত; heal +10 একজনে; defence-এ immunity flag; স্বাভাবিক জন্ম ফিরলে
baby magic বাড়তি থাকবে।

## 17. Save

**Original** (GAME-STRUCTURE §2.7; keitaro ANALISIS): 3 slot — `t0`
settings/progress, `t1` campaign, `t2` custom; পুরো map 3 layer, 100 villager,
60 building, resource, camera, score। Autosave শুধু mission end/win-এ।

**বর্তমান code:** `save_game()` (2336) / `load_game()` (2349), 6 slot JSON।

- 🟡 **PLAN:** বেশি save slot (16) — 6 slot ঠিক।
- 🔴 **High — load-এ অর্ধেক state হারায়।** Save হয় level/map/tiles/explored/
  bridges/villagers/animals/buildings/fields/graves/traps/stocks/chief/
  captured/waves; কিন্তু load-এ `chief_id`, `captured`, `waves_survived`
  ফেরত বসানো হয় না; `level_elapsed` (40 বছরের হিসাব), `next_id` (id
  collision হবে — নতুন মানুষের id পুরনোর সঙ্গে মিলে target lookup ভাঙবে),
  node-এর amount ( `_register_nodes` আবার পূর্ণ amount বসায়, carcass node
  হারায়), difficulty/speed — কিছুই ফেরে না। আগে `start_level` চালিয়ে তারপর
  overwrite করায় মাঝের setup-এর পার্শ্বপ্রতিক্রিয়াও থাকে।
- 🔴 **Medium — autosave নেই**, mission end-এ save হয় না; progress/unlock
  save নেই (সব level খোলা PLAN 1, তাই unlock-এর দরকার নেই — কিন্তু settings
  আলাদা file-এ আছে ✅)।

**Fix:** save-এর সব field load-এ ফেরাও (chief, captured, waves, level_elapsed,
next_id, nodes); mission end-এ autosave।

## 18. বাকি কাঠামো — pathfinding, fog, সময়, নাম

- **Pathfinding:** original A* নয় — সোজা লাইনের 3 variant, দেয়াল ঘেঁষে ঘোরা
  (সর্বোচ্চ 80 step), আটকে গেলে random জায়গায় গিয়ে আবার চেষ্টা; **fog-এর
  অদেখা জায়গা দিয়ে player-এর মানুষ হাঁটতে পারে না** (VILLAGERS §6)। Code-এ
  `_move_towards()` (1405-এর দিকে) সোজা + slide + corner steering; অদেখা
  জায়গা দিয়েও হাঁটে, নদী পার হতে bridge লাগে ঠিকই (PLAN 27 🟡) কিন্তু
  পানির ধার ঘেঁষে আটকে যাওয়া সাধারণ। Medium।
- **Fog:** original-এ unexplored কালো, tower/scout বেশি দেখে (radius UNKNOWN)।
  Code-এ explored চিরস্থায়ী, radius মানুষ 24 / scout 30 / building 30 / tower
  40 tile (4x map-এর tile হিসাবে original-এর প্রায় 6–10 tile) — invented
  কিন্তু দিক ঠিক। ⚪ Low।
- **সময়:** 1 minute = 1 year PLAN 21 🟡; কিন্তু দিন-রাত cycle 180s = 3 বছর,
  ঋতু 240s — বছরের সঙ্গে মেলে না (এক বছরে ⅓ দিন)। PLAN 16-তে seasons +
  day-night আছে, এই অনুপাত নেই। Medium।
- **নাম:** original ~122 নাম, code-এ 20+20 invented নাম। Low।
- **Cheat:** original sequence আছে (manifest-এ off); code-এ নেই। PLAN-এও নেই।
  Low — সিদ্ধান্ত Zisan-এর।

---

## 19. সারসংক্ষেপ — কী রাখতে হবে, কী ফেরত নিতে হবে

### 🟡 Zisan-এর plan — রাখতে হবে (ভাঙা নয়)
সব level খোলা · map 4x + scrolling + population limit নেই · hut 10 জন ·
gym/range/PIA এক training building · cow/buffalo/goat + গোয়াল/রাখাল/দুধ ·
ধান চাষের cycle · recipe 4টা · বিয়ে/church/Father, বয়স 14, 2–3 বউ · chief
পরিবার ও উত্তরাধিকার · 3 নতুন রোগ + shaman ঘুরে চিকিৎসা · কবর · নতুন weapon
6টা + leather/vines · shop ফ্রি, disco, নদীতে গোসল · English only · L3 HP fix,
win-advance fix, বেশি save slot, speed control, seasons, day-night/torch ·
kingdom/low chief, শত্রুও সব system পাবে · 1 minute = 1 year · bridge armoury-র
লোক বানাবে · shaman-এর নতুন spell 4টা · idle দাঁড়িয়ে থাকা · minimap click ·
40 বছরের আগে enemy attack নয় · level 4 capture + 10 wave · 8 নতুন map ·
human psychology · drum alert।

### 🔴 Accidental breakage — original-এ ফেরত নিতে হবে (অগ্রাধিকার অনুযায়ী)
1. **Enemy wave target** — wave যেন সত্যিই আক্রমণ করে (§9)।
2. **Needs সিদ্ধান্তের ক্রম** — কাজ করা মানুষও খাবে/ঘুমাবে/চিকিৎসা নেবে,
   mating সবার আগে (§6, §11)।
3. **স্বাভাবিক জন্ম** — দম্পতি → hut → বাচ্চা; baby magic বাড়তি (§11)।
4. **শিকারের yield** — carcass → raw food → bones node, gather চালু (§10, §3)।
5. **Building slot/capacity** — worker সীমা, slot-0 role, বাচ্চাকে কাজ নয়,
   inside সত্যিই ভেতরে (§1)।
6. **Level setup** — STAGE0 table অনুযায়ী মানুষ/ঘর/stock, জোর করে বসানো গ্রাম
   বাদ, q1/q6 carryover (§12)।
7. **Combat formula** — projectile, skill+role damage, building-এ অর্ধেক,
   chief aura, পাল্টা আক্রমণ, tower guard ভেতর থেকে, বাচ্চা চুরি (§2)।
8. **Gather অর্থনীতি** — সব node তোলা, cargo capacity 2–3, ঠিক node depletion,
   512-tick regrowth, double count বাদ (§3)।
9. **Cook/eat** — +1/cycle, উপকরণ আনা, kitchen ছাড়া খাওয়া নয় (§4)।
10. **Skills** — 9 skill আলাদা, combat cap 5/7, weapon ছাড়া training নয় (§7)।
11. **Weapon নেওয়া/craft chain/trap cost**, shield আলাদা, nursery graduate (§8)।
12. **Enemy village AI** — build order, upgrade, attacker বাছাই, rally spawn,
    ফ্রি stock বাদ (§9)।
13. **Animal aggression/spawn home**, শান্ত জন্তুর পালানো (§10)।
14. **Win/lose per-level**, level 4-এর আসল wave count (§13)।
15. **Disease spread/immunity**, রোগীর নিজে sanctuary যাওয়া (§15)।
16. **Spell-এ shaman/sanctuary/range/cooldown**, heal +10 (§16)।
17. **Save/load পুরো state**, autosave (§17)।
18. **Construction/upgrade-এ কাজ**, placement check, demolish, capture সীমিত
    (§12); chief/cook/Father/shaman বদলি player বাছবে (§11)।

### ⚪ Original-এই UNKNOWN — invented মান চলবে, কিন্তু “original” বলা যাবে না
Weapon range px · eat-এ hunger কত ভরে · sleep-এ tired ভরার গতি · fog radius ·
mood penalty-র threshold · gather cycle-এর exact সময় · scripted event-এর কাজ ·
species 0/2-এর নাম। এগুলো playtest-এ Zisan-এর অনুভূতি দিয়ে ঠিক করতে হবে।

## Fix pass (29 Dec 2026, same rebuild)
Restored: wave attackers march and fight (target-less fight no longer
cancels), building damage half, needs interrupt autonomous work,
natural birth (married, mood>=75), meat/bone gather tiles 177-179,
cargo capacity 2-3, cook +1/cycle, building worker capacity + child
cannot work, training cap 7 / no infinite HP, housing distribution,
assign-to-building enters inside with icon above roof.
Remaining deviations honestly: projectile combat, separate civilian
skills, level setup stock/carryover exactness, enemy build order,
per-level win flags, save completeness — listed above, not yet fixed.

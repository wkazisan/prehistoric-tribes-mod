# Prehistoric Tribes fix-v8 — বাকি item শেষ (29 Dec 2026)

## যা হলো

### 1. Net / spring / pit trap — আসল নিয়মে
- Build menu-তে তিনটাই: net 10w, spring 10w+5s, pit 5w+10s
  (original rec138 trap cost)। Worker হেঁটে গিয়ে বসায়
  (original task 33–35 → 53 → 27 chain-এর সরল রূপ), free/instant নয়।
- **Damage প্রমাণিত:** rec106 = [10, 20, 30] (b.java:1483-1494) —
  net 10, spring 20, pit 30। আগে uncertain বলা হয়েছিল, এখন proven।
- Single-use: trigger হলে trap শেষ। নিজের tribe-এর মানুষে damage
  হয় না, trap-ও শেষ হয় না। Animal trigger করে না (original-এ
  প্রমাণ নেই) — শুধু PLAN 32 অনুযায়ী pit-এ বাঘ ধরা পড়ে, cage করা যায়।
- আটকে থাকা: trap animation frame 22/37/18 (20 tick/s ধরে
  1.1/1.85/0.9 সেকেন্ড) মানুষ নড়তে/কাজ করতে পারে না।
- Scout (skill ≥6) কাছে গেলে শত্রুর trap ধরা পড়ে, inert হয়ে যায়
  (original scout detection)।
- বাকি সরলীকরণ: original-এ trap armourer queue ধরে বানায়,
  এখানে worker সরাসরি বসায়; enemy AI trap বসায় না (rec268 chance
  implement হয়নি); adult pathfinding trap এড়ায় না।

### 2. Armoury gating — rec143/144 exact
- `/a` parse: rec143 = [0,2,6, 0,2,3,4,6,7, 0,2,3,4,5,6,7,8],
  rec144 offsets [0,3,9,17] (f.java:3848-3863)।
- L1: club, spear, net। L2: + stone axe, bone mace, spring।
  L3: + tomahawk, pit। Stone কখনো craft হয় না (original-এও নেই)।
- Craft cycle শুধু ওই armoury level-এর menu ঘোরে; trap বসাতে
  armoury level লাগে (net L1 / spring L2 / pit L3)।
- PLAN weapon (bow/shield/bone knife L2, sling/torch/bamboo L1)
  একই tier ধারণায় বসানো — invented, labelled।

### 3. Enemy breeding cooldown আলাদা — rec273/274
- b.java e(): player 750 tick, enemy rec[273+difficulty][q]×50 tick।
- rec273 (easy) = [0,40,35,0,30,25,20,25,25,25,25,20],
  rec274 (hard) = [0,15,10,0,18,15,10,18,18,18,20,18]।
- 20 tick/s ধরে সেকেন্ডে: যেমন q6 easy 50s, hard 25s; player 37.5s।
- Baby magic-ও একই cooldown মানে (মৌলিক নিয়ম)।

### 4. Chief succession — PLAN + original দুটোই
- Chief-এর সন্তান থাকলে সেই chief (PLAN 7)।
- না থাকলে original "SELECT A CHIEF": player adult villager-এ
  click করে chief বাছে। Enemy auto-pick করে। Save/load-এ থাকে।

### 5. Civil skill growth
- Exact rate প্রমাণিত (b.java:2923-2937 gain function): প্রতি
  completed work cycle-এ chance roll, +1।
  Gather 15% cap10; armoury 30/40/50% cap5/7/10 (level অনুযায়ী);
  kitchen 5/7% cap6/10; disco DJ 15/20% cap6/10; training 100%
  +1/cycle cap L1=5 L2=7 (scout 5/10), max HP +5/+10।
- Enemy population gate-ও যোগ: rec275/276 cap পেরোলে breeding বন্ধ।

### 6. Inside capacity L3
- Original rec138 row2 (L3) প্রায় সব 0 — original-এ কার্যত L3
  inside slot নেই। PLAN-এ L3 building আছে বলে capacity L2 মানেই
  রাখা হয়েছে, labelled। এটা ইচ্ছাকৃত পার্থক্য, bug নয়।

## Test
- run_tests.gd: TESTS PASS (fix-v8 assert: armoury menu, trap
  damage 20/single-use/own-safe, enemy cooldown 50/25s, chief select)।
- smoke_all.gd: 20 level (ফলাফল CHANGELOG-এ)।

## সৎভাবে বাকি
- Armourer queue ধরে trap/weapon production (এখানে সরল), enemy
  trap AI (rec268), adult trap-avoid pathfinding।
- Civil skill exact rate, work base per task সরলীকরণ।
- Zisan-এর playtest approval এখনো হয়নি — balance ওইটাতেই ঠিক হবে।

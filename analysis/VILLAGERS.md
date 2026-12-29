# Prehistoric Tribes — মানুষ কিভাবে কাজ করে (Code Study)

> Zisan-এর প্রশ্ন (29 Dec 2026): "মানুষের কাজ গুলা কি কি, তারা কিভাবে কি করে — এইসব code বুঝে আয়।"
> নিজের JAR (v0.0.20) decompile করে পড়া হয়েছে (CFR, `analysis/decompiled/b.java` 5,803 line +
> `f.java` 6,636 line — local only, কোথাও publish নয়)। আগের study: `GAME-STRUCTURE.md`,
> Keitaro docs, `task-table.csv`।
> Label: **PROVEN** = code/data-তে সরাসরি দেখা; **INFERRED** = শক্ত অনুমান; **UNKNOWN** = জানা যায়নি।
> Private personal/education project only।

## 0. এক নজরে — সবচেয়ে বড় আবিষ্কার

1. **112টা task code-এর 110টাই এখন চেনা** (PROVEN/INFERRED মিলিয়ে)। অজানা মাত্র **2টা: 18 আর 108** — সম্ভবত reserved/unused, কোনো জায়গা থেকে assign হয় না।
2. **Role বলে আলাদা field নেই** (PROVEN)। Cook/shaman/DJ মানে হলো ওই building-এর designated worker হওয়া। Warrior মানে হাতে weapon থাকা। Chief মানে একটা slot pointer।
3. **44–50 task job নয়, weapon নেওয়ার task** (PROVEN, আগের ধারণা সংশোধন): 44+weapon নম্বর। Store থেকে অস্ত্র নিলে ওই task চলে।
4. **বন্য জন্তু মানুষের slot-এ থাকে না** (PROVEN)। আলাদা 22টা slot-এর struct। আর **3টা species আগে থেকেই আছে, তার একটা (species 2) আগে থেকেই শান্ত** — আক্রমণ করে না (damage 0), মার খেলে পালায়। গরু/মহিষ/ছাগলের জন্য এইটাই সবচেয়ে বড় সুবিধা (§8)।
5. মানুষের সিদ্ধান্তের ক্রম (PROVEN): **মৃত্যু/রোগ > তোর order > জোড়া বাঁধা > ঘুম > খাওয়া > disco/কাজ refuse > চিকিৎসা > আগের কাজে ফেরা > idle ঘোরাঘুরি**।

---

## 1. মানুষের ভেতরের হিসাব (field গুলা)

প্রতি tribe-এ সর্বোচ্চ 50 জন (player slot 1–50, enemy 51–100 — PROVEN)। মানুষ object নয়, একটা বড় byte array-তে সারি সারি হিসাব। মূল field:

| হিসাব | মানে |
|---|---|
| position x/y + pixel offset | কোথায় আছে, হাঁটার মাঝখানের নড়াচড়া |
| age, gender (0 ছেলে / 1 মেয়ে) | বয়স, লিঙ্গ |
| HP / max HP | প্রাণ |
| task (0–111) | এখন কী করছে |
| mood (505), hunger (2020), tiredness (2121) | মন, ক্ষুধা, ক্লান্তি — 0–99 |
| weapon (6565) | হাতে কোন অস্ত্র (0–5), 9 = খালি হাত |
| cargo type + amount + capacity | বয়ে নেওয়া জিনিস (কাঠ/পাথর/খাবার…) |
| hut id | কোন hut-এ ঘুমায় |
| order flag (6161) | 0 = নিজে চলছে, 2/3 = তোর order, 4 = মার খেয়ে পাল্টা আক্রমণ |
| 2 combat skill + 7 civilian skill | §4 |
| disease counter + flags | রোগের হিসাব |

---

## 2. 112টা task — সবগুলা

Task বদলালে progress reset হয়। প্রতি task-এর data table-এ আছে: ক্ষুধা কমার গতি, ক্লান্তি কমার গতি,
mood বাড়া/কমা, priority, category, শেষ হলে পরের task কোনটা।

### 2.1 আক্রমণ / interact (0–9)
- **0, 1** — শত্রু মানুষকে আক্রমণ (কাছের অস্ত্র)। দুই variant-এর তফাত INFERRED।
- **3, 4** — শত্রু building আক্রমণ।
- **2** — বিশেষ resource node-এর কাজ (INFERRED, exact জানা নেই), শেষে 12-তে যায়।
- **5–9** — উপরেরগুলারই দূর থেকে ছোড়া version (stone/spear/tomahawk হাতে থাকলে +5 হয়ে যায় — PROVEN)।

### 2.2 জোগাড় করা (10–16) আর জমা দেওয়া (19–25)
| Gather | কী | Deposit | কোথায় জমা |
|---|---|---|---|
| 10 | খাবার (node type 1–3) | 20 | food stock |
| 11 | কাঠ | 21 | wood |
| 12 | খাবার/শিকার (node 6) | 22 | food |
| 13 | মাছ ধরা (INFERRED, পানির ধারে spear) | 23 | food |
| 14 | পাথর | 24 | stones |
| 15 | খাবার (node 4) | 25 | food |
| 16 | হাড় | 19 | bones |

কাজের ধরন (PROVEN): node-এর কাছে গিয়ে কাজ করে, progress 100 হলে বোঝায় +1, node-এ −1।
বোঝা ভরলে store/home-এ গিয়ে জমা দিয়ে আবার ফিরে আসে — নিজে নিজেই loop চলে।
Node আবার ভরে: প্রতি 512 tick-এ +1 (এক type বাদে, ওইটা কমে)। মাছের জায়গা পানির ধারে চিহ্নিত।

### 2.3 বাচ্চা (17, 73–75, 107)
- **17** — নবজাতক/বাচ্চা। 11 বছরের নিচে nursery থাকলে **73–75** nursery slot-এ যায়।
- **107** — বাচ্চাকে বয়ে নেওয়া/চুরি করা (শত্রু বাচ্চায় click করলে এই task; শেষ হলে বাচ্চা বাহকের tribe-এ চলে যায় — PROVEN)।

### 2.4 Armoury-র কাজ (26–36, 52, 53, 58)
- **58** — armourer-এর আসল কাজের task (armoury slot 0)।
- **28–32** — অস্ত্র বানানোর chain: club (কাঠ 5), spear (কাঠ 5+পাথর 2), stone axe (কাঠ 4+পাথর 4), bone mace (কাঠ 5+হাড় 3), tomahawk (কাঠ 4+হাড় 4) → **52** বানানোর কাজ → **26** শেষ করে stock-এ জমা।
- **33–35** — trap বানানো: net (কাঠ 10), spring (কাঠ 10+পাথর 5), pit (কাঠ 5+পাথর 10) → **53** → **27** মাটিতে trap বসানো।
- **36** — বাড়তি craft chain (কাঠ 10+পাথর 10), product ঠিক জানা নেই (INFERRED)।

### 2.5 Kitchen-এর কাজ (37, 54, 66–68, 70, 71)
- **66** — kitchen slot 0 (cook-এর জায়গা)। হাতে খাবার থাকলে **54** রান্না (প্রতি cycle-এ cooked food stock +1 — PROVEN), না থাকলে **37** কাঁচা খাবার আনতে যাওয়া।
- **67, 68** — kitchen-এ অপেক্ষা/খাওয়ার slot।
- **70, 71** — বসে রান্না খাবার খাওয়া (stock থেকে −1 করে কমে)।

### 2.6 Building বানানো/মেরামত (38–43, 56, 76–78, 99)
- **38–43** — building material আনা: কাঠ 5/10, হাড় 5/10, পাথর 5/10 → **56**।
- **56** — প্রধান builder (slot 0)। **76** — সাহায্যকারী builder। **77** — কাজের জায়গায় ডাক পেয়ে যাওয়া (idle মানুষকে নিজে থেকে recruit করে — PROVEN)। **78** — store-এ delivery/store worker। **99** — কাজ শেষে খরচ পরিশোধ (construction/upgrade/repair-এর টাকা stock থেকে কাটে)।
- **59** — building থেকে বের হওয়া → 69 idle। **87** — dismiss/বের করে দেওয়া/পালানো → 69।

### 2.7 অস্ত্র নেওয়া (44–50)
- **44–49** — store থেকে weapon 0–5 নেওয়া (club, stone, spear, stone axe, bone mace, tomahawk)। পুরনো অস্ত্র stock-এ ফেরত যায় (PROVEN)।
- **50** — খালি হাতের মানুষ store-এ গিয়ে নিজে অস্ত্র বেছে নেয় (skill/stock দেখে — PROVEN)। Call to arms-এ এইটাই চলে।

### 2.8 Sanctuary / shaman (51, 55, 57, 94–97)
- **57** — shaman-এর কাজের task। **51** — রোগী/অতিথি slot। রোগী থাকলে shaman **55** চিকিৎসা করে (+10 HP করে — PROVEN)।
- চারটা spell (PROVEN, text-এর নামের ক্রমে): **94 healing** (+10 HP), **95 defence** (রোগ সারায় + সুরক্ষা flag), **96 love potion** (mood 99, জোড়া বাঁধতে পাঠায়), **97 disease** (শত্রুর জায়গায় রোগ ছড়ায়)।

### 2.9 Training (61–64, 72, 81, 82, 100–102)
- **61–64** — gym-এ melee training-এর slot। **72** (+63/64) — range-এ throwing training।
- **81, 82** — tower guard slot (দূর থেকে ছোড়ে)।
- **100–102** — PIA centre-এ scout training।
- **92, 93, 106** — building/tower-এর ভেতর থেকে দূরে আক্রমণ: 92 মানুষকে, 93 building-কে, **106 জন্তুকে** (PROVEN)।

### 2.10 ঘুম, disco, idle, formation (65, 69, 79, 80, 83–86, 88–91, 98, 103–105)
- **65** — hut-এ ঘুম/বিশ্রাম (mood +5, ক্ষুধা-ক্লান্তি কমে না)। Chief's hut-এর slot 0-ও 65।
- **79** — জায়গায় দাঁড়িয়ে ঘুম (hut না পেলে)। **80** — তারপর alert/formation-এ দাঁড়ানো (INFERRED)।
- **69** — idle / বাড়ি ফেরা। ফাঁকা জায়গায় click করলেও এইটা।
- **83** — call to arms/form up-এর ডাক (আগের কাজ মনে রেখে আসে), **84** formation-এ দাঁড়ানো, **85** আগের কাজে ফিরে যাওয়া (PROVEN)।
- **86** — disco slot 0 (DJ, INFERRED নাম)। **88–91, 98** — disco-তে নাচা/অতিথি slot।
- **103, 104** — chief's hut-এ elder/meeting slot (INFERRED)।
- **105** — তুই select করে ধরে রেখেছিস এমন মানুষ।

### 2.11 জোড়া বাঁধা (109–111) আর বাকি
- **109/110** — hut-এর দিকে যাওয়া (ছেলে 110, মেয়ে 109), **111** — hut-এর ভেতরে mating।
- **60** — শিকার/খাবার খোঁজার fallback (node না পেলে ঘুরে খোঁজে, INFERRED)।
- **18, 108** — UNKNOWN, সম্ভবত unused।

### 2.12 Task table-এর column মানে (এখন PROVEN)
- `period50` = ক্ষুধা কমার period (tick)। `chance52` = ক্লান্তি কমার period (chance নয়!)। 127 = কমে না।
- `mood51` = প্রতি mood হিসাবের সময় mood বাড়া/কমা (−3 আক্রমণ, −1 বেশিরভাগ কাজ, +3 idle/ঘুম, +5 mating)।
- `prio43` = একই জায়গায় দুজন গেলে কে জায়গা পাবে। `cat41` = কাজের category (0 সাধারণ, 1–7 জোগাড়, 8 armoury, 9 kitchen, 10 disco, 11 sanctuary, 12 construction, 13 PIA, 14 gym, 15 range, 16 tower)।
- `thresh49` = progress কত হলে এক cycle শেষ। `dir40` = হাতে ওঠা tool/item type।

---

## 3. সিদ্ধান্ত কিভাবে নেয় (decision loop)

প্রতি tick-এ (সেকেন্ডে ~20 বার) প্রতি মানুষের জন্য ক্রম (PROVEN):

1. **শরীরের হিসাব**: ক্ষুধা/ক্লান্তি কমে, বয়স বাড়ে, mood হিসাব হয়, hut না থাকলে hut খোঁজে, রোগ ছড়ায়।
2. **তোর order থাকলে সেটাই আগে** — order চলাকালে ক্ষুধা/ঘুমের তাড়া কাজ করে না (PROVEN)। তবে **mood 10-এর নিচে হলে order refuse করে** ("leave me alone, tyrant! i'm depressed"), চলমান order-ও মাঝপথে বাতিল হতে পারে। Call to arms / formation এই refuse ভাঙতে পারে।
3. **নিজের সিদ্ধান্ত** (order না থাকলে), এই ক্রমে:
   - **জোড়া বাঁধা** সবার আগে (শর্ত §5)।
   - **ঘুম**: ক্লান্তি ≤ 20 (mood ≤ 5 হলে ≤ 50-তেই) → নিজের hut, না পেলে জায়গায় ঘুম (79)।
   - **খাওয়া**: ক্ষুধা ≤ 20 (mood ≤ 5 হলে ≤ 50) → kitchen। Kitchen না থাকলে warning thought।
   - **Disco**: mood ≤ 30 → disco। Disco না থাকলে আর mood ≤ 5 হলে **কাজ ছেড়ে idle** হয়ে যায়।
   - **চিকিৎসা**: HP ⅔-এর নিচে বা রোগ হলে → sanctuary।
4. কিছু না হলে **আগের কাজে ফিরে যায়** (মনে রাখা কাজের জায়গায়), নাহলে idle ঘোরাঘুরি: কাছাকাছি random জায়গায় হাঁটা, মাঝে মাঝে পাশের মানুষের সঙ্গে chat (1% chance), ফুল তোলা জাতীয় idle আচরণ।

**ক্ষুধা/ক্লান্তি কমার গতি** (PROVEN): কাজ অনুযায়ী — লড়াইয়ে সবচেয়ে দ্রুত (35 tick-এ −1), সাধারণ কাজে 65 tick-এ −1, idle-এ 100 tick-এ −1, ঘুমে কমে না। Enemy-র 5 গুণ ধীরে কমে।
**Meter 0 হলে** সঙ্গে সঙ্গে মরে না — এরপর প্রতি decay-তে **−1 HP** করে কমে, মানে না খেয়ে/না ঘুমিয়ে ধীরে ধীরে মরে (PROVEN)।
**Mood হিসাব** প্রতি 32 tick-এ: কাজের mood মান + building-এর bonus − ক্ষুধা/ক্লান্তি বেশি হলে −1 করে − hut না থাকলে বাড়তি −। Idle মানুষের mood দ্রুত বাড়ে, ক্ষুধার্ত গৃহহীন শ্রমিকের দ্রুত কমে। Chief মারা গেলে সবার mood −25।

---

## 4. Role আর skill

**Role field নেই** (PROVEN) — role মানে অবস্থা:
- **Villager**: বড় মানুষ, খালি হাত, কোনো building-এর দায়িত্বে নেই।
- **Warrior**: হাতে অস্ত্র (0–5)। Gym-এ melee, range-এ throwing training; অস্ত্র ছাড়া training হয় না।
- **Chief**: একটা pointer (`a[0][17]`)। Chief নিজে আর ±4 tile-এর মধ্যে সবাই কাজে/লড়াইয়ে **×1.5 bonus** পায় (PROVEN)। Chief's hut তার বাড়ি।
- **Cook / Armourer / DJ / Shaman**: kitchen/armoury/disco/sanctuary-র slot-0 worker। DJ থাকলে disco-র সবার mood+ক্লান্তি বাড়ে (DJ skill অনুযায়ী)। Shaman রোগী সারায়, spell করে।
- **Scout**: PIA-তে training — বেশি দূর দেখে, লুকাতে পারে, শত্রু scout/trap/রোগের জায়গা ধরতে পারে।
- **Guard**: tower-এ বসে দূর থেকে ছোড়ে, বেশি দেখে।
- **Child**: 12 বছরের নিচে, কাজ পারে না।

কাউকে role দিতে: মানুষ select করে building-এ click — গিয়ে ঢুকে slot ফাঁকা থাকলে worker হয়ে যায়। বদলানো ফ্রি।

**Skill** (PROVEN): 2 combat (melee, throwing) + 7 civilian (building/labour, armourer, cook, DJ, shaman, guard, scout — নাম INFERRED, কাজ PROVEN)।
- জন্মের সময় কিছু skill বেশি থাকে (random)।
- **Training building-এ থাকলে skill বাড়ে**: chance অনুযায়ী, cap পর্যন্ত — civilian cap 10, combat cap 5 (building upgrade হলে 7), scout cap 10। Gym/range/PIA-তে সঙ্গে max HP আর গতি/দৃষ্টিও বাড়ে।
- Skill বেশি = কাজের progress দ্রুত (PROVEN)। কাজ করতে করতে skill বাড়ে কিনা — civilian-দের ক্ষেত্রে প্রমাণ পাওয়া যায়নি (UNKNOWN); মূলত training-ই পথ।

---

## 5. জীবনচক্র

- **জন্ম** (PROVEN): জোড়া hut-এ গেলে hut-এর counter বাড়ে, পূর্ণ হলে **2 বছর বয়সী** বাচ্চা জন্মায়। Tribe-এ 50 জন পূর্ণ হলে আর জন্মায় না। Hut প্রতি +4 living space।
- **জোড়া বাঁধার শর্ত** (PROVEN): দুজনেরই mood ≥ 75, ছেলে-মেয়ে জোড়া, ফাঁকা hut, আর tribe-এর cooldown শেষ (একবারের পর ~750 tick ≈ 37 সেকেন্ড)। Love potion দিলে জোর করে হয়।
- **বড় হওয়া**: 12 বছরে adult, তখন কাজ পায়। বয়স বাড়ার গতি: বাচ্চা ~12.5 সেকেন্ডে 1 বছর, তোর মানুষ ~25 সেকেন্ডে, enemy ~40 সেকেন্ডে (PROVEN হিসাব, tick rate ~20/sec ধরে)।
- **HP বয়স অনুযায়ী**: ছোটবেলায় বাড়ে, 30-এর পর থামে, বুড়ো হলে কমতে থাকে — **100 বছরে max HP 0, মানে বুড়ো হয়ে মৃত্যু** (PROVEN)।
- **মৃত্যুর কারণ**: লড়াই, জন্তুর আক্রমণ, না খাওয়া/না ঘুমানো (−1 HP করে), রোগ (−1 HP করে), বুড়ো হওয়া। Building-এর ভেতরে মরলে বের করে দেওয়া হয়।
- **রোগ** (PROVEN): অসুস্থ মানুষ পাশের 3×3 tile-এর বড়দের মধ্যে ছড়ায়; building-এর ভেতরে থাকলে পুরো building রোগাক্রান্ত হয়। Shaman সারাতে পারে, সেরে গেলে কিছুদিন সুরক্ষা থাকে। Disease spell দিয়ে শত্রুর জায়গায় রোগ ফেলা যায়।
- **Chief মারা গেলে**: সবার mood −25, তোকে নতুন chief বেছে দিতে হয় (নিজে থেকে হয় না — PROVEN)।

---

## 6. হাঁটা, বয়ে নেওয়া, building, লড়াই

- **Pathfinding A* নয়** (PROVEN): আগে সোজা লাইনের 3টা variant চেষ্টা, বাধা পেলে দেয়াল ঘেঁষে ঘুরে যাওয়ার চেষ্টা (সর্বোচ্চ 80 step)। আটকে গেলে কাজ অনুযায়ী হাল ছাড়ে বা কাছাকাছি random জায়গায় গিয়ে আবার চেষ্টা করে। একই tribe-এর মানুষের সঙ্গে জায়গা বদল করে পার হতে পারে। Fog-এর অদেখা জায়গা দিয়ে তোর মানুষ হাঁটতে পারে না।
- **বয়ে নেওয়া**: cargo type+amount; বোঝা ভরলে store-এ জমা, আবার ফিরে যাওয়া — পুরো loop নিজে চলে।
- **Building**: জায়গা বসালে আগে construction proxy ওঠে, idle মানুষ নিজে recruit হয়ে আসে (77), material আনা-নেওয়া হয়, HP পূর্ণ হলে আসল building। Upgrade/repair-এ মানুষ বের করে দেওয়া হয়, খরচ কাজের অনুপাতে কাটে। Demolish-এ refund পাওয়া যায়নি (UNKNOWN)।
- **রান্না/খাওয়া**: cook প্রতি cycle-এ cooked food +1 (কাঁচা খাবার কাটে কিনা UNKNOWN)। খাওয়ার সময় stock থেকে কমে, ক্ষুধা ধীরে ধীরে বাড়ে।
- **লড়াই** (PROVEN): melee damage = (skill/3 + weapon bonus) × random factor; chief কাছে থাকলে ×1.5; building-এর বিরুদ্ধে অর্ধেক। ছোড়া অস্ত্র parabola পথে যায়, target-এর হাঁটা আন্দাজ করে ছোড়ে। মার খেলে বড় মানুষ পাল্টা আক্রমণ করে (order 4)। Tower guard নিজে থেকে ছোড়ে।

---

## 7. শত্রু tribe-এর মানুষ (enemy AI)

শত্রু script-এর পুতুল নয়, পুরো village AI (PROVEN):
- **কাজের table প্রতি level-এ data-তে বাঁধা**: কে কোন কাজ করবে, বাড়ি কোথায়, হাতে কোন অস্ত্র — level অনুযায়ী list (M জন worker)। বাকিরা military: gym/range-এ training করে skill cap পর্যন্ত, নাহলে rally point-এ জড়ো হয়।
- **Building বানায় data-র build order অনুযায়ী** নির্দিষ্ট জায়গায়: ভাঙলে repair (HP ¼-এর নিচে), level কম থাকলে upgrade। প্রতি AI tick-এ একটা করে।
- **Wave**: সময়ের সঙ্গে wave বড় হয়, attacker বাছাই হয় অস্ত্রধারী বড়দের মধ্যে থেকে skill দেখে; কম পড়লে rally point-এ নতুন সৈন্য spawn হয়। Waypoint ধরে ধাপে ধাপে তোর দিকে আসে, শেষ ধাপে আক্রমণ। তুই ওদের এলাকায় ঢুকলে military তোকে তাড়া করে।
- **বাচ্চা চুরি**: raid-এ বাচ্চা পেলে বয়ে নিয়ে নিজের tribe-এ ঢুকিয়ে নেয় (PROVEN)। Nursery-র ভেতরের বাচ্চা নিরাপদ।
- শত্রুরও ক্ষুধা/ঘুম/mood/রোগ/জন্ম আছে, তবে ক্ষুধা-ক্লান্তি 5 গুণ ধীরে কমে, বাচ্চা দ্রুত বড় হয়।

---

## 8. বন্য জন্তু (বাঘ) — আর গরু/মহিষ/ছাগল যোগের verdict

### 8.1 জন্তু কিভাবে চলে (PROVEN)
- জন্তু মানুষের slot-এ নয়, **আলাদা 22টা slot**। সর্বোচ্চ 22টা জন্তু একসঙ্গে (বাঘ+শান্ত মিলিয়ে)।
- **3টা species আগে থেকেই আছে**, data table-এ প্রতি species-এর: গতি, HP, রাগ (aggression), আক্রমণের damage।
  - Species 0: HP 30, damage 2, aggression 5 — মাঝারি বিপজ্জনক।
  - Species 1: HP 50, damage 4, aggression 100 — সবচেয়ে বিপজ্জনক (বড় জন্তু/বাঘ জাতীয়, নাম UNKNOWN)।
  - **Species 2: HP 20, damage 0, aggression 0 — আগে থেকেই শান্ত!** মার খেলে পালায়, নিজে আক্রমণ শুরু করে না।
- **Spawn**: map-এর tile থেকে নয় — প্রতি level-এ data-তে "জন্তুর বাড়ি" (home point) আছে, timer ধরে সেখান থেকে জন্মায়, প্রতি বাড়িতে cap আছে। কোন বাড়ি থেকে কোন species কত % আসবে সেটাও data।
- **চলা**: বাড়ির চারপাশে নির্দিষ্ট ব্যাসার্ধে ঘোরে (graze/wander), 6 tile-এর মধ্যে মানুষ/building দেখলে target করে, 5 tile-এর বেশি দূরে গেলে ছেড়ে দেয়। Path সর্বোচ্চ 5 step।
- **আক্রমণ**: পাশে এসে কামড়, damage species অনুযায়ী (species 1: 2–4 HP)। বাচ্চা মারলে "animals have eaten a child!" warning। Building-ও ভাঙতে পারে।
- **মার খেলে**: aggression থাকলে পাল্টা আক্রমণ (species 0/1), না থাকলে পালায় (species 2)।
- **শিকার**: মানুষকে জন্তুতে click করলে hunter task চলে, জন্তুর পেছনে ছোটে। **কিন্তু জন্তু মরলে খাবার/হাড় পাওয়া যায় কিনা code-এ পাওয়া যায়নি (UNKNOWN)** — tutorial-এ বলা আছে hunting-এ food+bones পাওয়া যায়, হয় yield অন্য জায়গায় (message queue-র ভেতরে, trace হয়নি), নয়তো আসলে নেই। এইটা mod-এর আগে নিশ্চিত করতে হবে।

### 8.2 গরু/মহিষ/ছাগল — কিভাবে হবে
**সহজ পথ (data-only, bytecode ছোঁয়া ছাড়া) — আগে এইটা:**
1. Species 2-এর ছবি (walk/idle frame) গরু/ছাগলের মতো করে একই style-এ নতুন আঁকা — frame size একই রাখতে হবে।
2. Data-তে species 2-এর HP/গতি ঠিক করা (মহিষ হলে HP বেশি), aggression 0, damage 0 그대로।
3. Spawn বাড়ির mix বদলে শান্ত জন্তু বেশি আসা, তোর গ্রামের কাছে herd।
- পাওয়া যাবে: ঘাস খাওয়া/ঘোরা, মার খেলে পালানো, শিকার করা যায়, বাঘ (species 0/1) আগের মতোই বিপজ্জনক।
- সীমা: একটাই শান্ত type (গরু অথবা ছাগল অথবা মহিষ — তিনটা আলাদা নয়)। আর শিকারে খাবার পাওয়া যাবে কিনা ওই UNKNOWN-এর ওপর নির্ভর।

**আসল পথ (bytecode patch) — তিনটাই আলাদা চাইলে:**
- Species table 3 থেকে 6 করা, spawn বাছাইয়ের code বদল, নতুন animation নম্বর (পুরনো নম্বরের সঙ্গে ধাক্কা খায় — audit লাগবে), নতুন ছবি atlas-এ ঢোকানো (loader-এর সীমা আছে, patch লাগতে পারে)।
- শান্ত জন্তু যাতে মানুষের গায়ে এসে 0-damage "আক্রমণ" না করে, সেই ছোট patch।
- শিকারে yield না থাকলে মৃত্যুর জায়গায় ছোট patch: food+bones stock-এ যোগ (কয়েক line-এর কাজ)।
- কঠিন কিন্তু সম্ভব। 22 জন্তুর cap বাড়ানো যাবে না (layout বদলাতে হয় — করা উচিত নয়)।

**Verdict**: বাঘ থাকবে, গরু-মহিষ-ছাগল খাবার হিসাবে থাকবে — **হবে**। আগে সহজ পথে একটা শান্ত জন্তু (গরু) + yield নিশ্চিত করে playtest, তারপর দরকার হলে তিনটা আলাদা species। নতুন villager task লাগবে না — শিকারের task আগেই আছে।

---

## 9. এখনো UNKNOWN

1. Task 18, 108 — সম্ভবত unused। (খুঁজতে: কোনো data table-এও assign নেই, তাই প্রায় নিশ্চিত unused।)
2. **শিকারে yield** — জন্তু মরলে food/bones আসে কিনা, record 183-এর মানের অর্থ। (খুঁজতে: message queue type 6-এর consumer trace।)
3. Species 0/1/2-এর আসল নাম/ছবি কোন জন্তু। (খুঁজতে: sprite frame বের করে চোখে দেখা।)
4. খাবারের node type গুলা ঠিক কী (বেরি/ঝোপ/শিকার), task 2/7 আর 36-এর exact কাজ, 60-এর exact prey।
5. রান্নায় কাঁচা খাবার কাটে কিনা; hut-এ ঘুমালে ক্লান্তি কত দ্রুত ভরে; kitchen-এ খেলে ক্ষুধা মোট কত ভরে।
6. Civilian skill কাজ করে বাড়ে কিনা; skill 6969/7474-এর exact নাম।
7. Enemy-র জোড়া বাঁধা কে শুরু করে; AI-র stock subsidy আছে কিনা; demolish refund আছে কিনা।
8. Melee/throwing skill field কোনটা কোনটা — দুই পাঠে উল্টো এসেছে, training building ধরে নাম দেওয়া হয়েছে, damage formula-তে cross-feed আছে (INFERRED)।
9. আগের study-র unknown গুলা 그대로: starting setup table, tile→ছবি mapping, scripted event-এর কাজ, `pd0` parser adaptation (Zisan-এর variant)।

## 10. সংশোধন (আগের ধারণা ভুল ছিল)
- 44–50 job task নয়, **weapon নেওয়ার task**।
- 28–43 spell নয়, **craft/material chain**; আসল spell 94–97।
- 57 building worker সাধারণ নয়, **shaman**; 58 **armourer**; 59 building work নয়, **বের হওয়া**।
- 92/93/106 জন্তুর task নয়, **মানুষের দূর-আক্রমণ task** (106 জন্তুকে)।
- বয়স বাড়ার গতি আগের হিসাবের চেয়ে ধীর (counter mechanism সহ হিসাব §5)।
- Role field নেই; chief pointer মাত্র।

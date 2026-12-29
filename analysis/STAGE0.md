# Prehistoric Tribes — Stage 0 decode (tile / level setup / hunting)

Private, Zisan personal fun/education only. **Never upload** the original JAR,
assets, extracted data or decompiled code. Derived JSON/contact sheet in
`analysis/stage0/` stay local — do not push to GitHub.

Labels: **PROVEN** = code + Zisan's actual files agree; **INFERRED** = strong
pattern/visual, not pinned by code; **UNKNOWN** = undecodable so far, with a
faithful design-around.

Reproduce: `python3 analysis/stage0/decode_stage0.py`
→ `analysis/stage0/stage0.json` (full per-tile draw lists, per-level
villager/building/animal coordinates) + `analysis/stage0/tiles-contact.png`
(rendered tiles 0–242, local only).

## 0. Variant correction — pd0 sizes (PROVEN)

Zisan's build is the 176-wide variant. `pd0` is 96,929 B vs the Keitaro
240×320 target 96,990 B (−61). The exact table sizes are hardcoded in his
`e.class` bytecode (sipush sequence); with them the parse ends exactly at EOF:

- Short tables b0–b10: `[119,1288,162,162,2782,144,1065,6903,823,1697,5493]`
- Byte tables j0–j24: `[119,1288,1288,1288,162,162,162,2782,2782,144,1065,1065,6903,6903,6903,823,1697,30,5493,5493,1820,1820,1820,1820,1820]`
- Deltas vs 240 build: b1 −3, b6 −4, b9 −24, b10 +1, j17 42→30,
  j20–j24 1810→1820 each, paired byte tables follow their short table.
- `pi0` has 26 PNGs (240 build 27; its `pi0[03]` absent, indices from 03 on
  are −1 vs that inventory), `pi9` 6, `pi8` 12. Pack format
  `[u16 BE length][PNG]…`, zero padding + `0xFF` terminator.
- `/a` (18,842 B, 312 records) and `ma` (42,381 B, 10 pieces) parse exactly
  as previously documented. Map piece decoded lengths:
  `[3072,5120,4096,6144,9216,6144,6400,4608,4608,4096]`.

## 1. Tile ID → terrain / sprite (PROVEN unless noted)

Tile size 22×16. Renderer (`f.o()`): tile <175 → `f.a(tile,x,y)` composite
sprite; tile ≥175 → sprite group `tile−180+34` in b0/j0/b1 (175–179 = groups
29–33, 180+ = group 34+). Composite (`f.a(int,int,int)`): base primitive by
`kind=(b9[tile]>>14)&3` — kind 1/2/3 draws primitive 1/4/7 first =
**grass / dirt / water** base (`pi0[07]` strips x=0/22/44, 22×16), then
`j16[tile]&0x3F` sub-entries from b10 (low 13 bits = primitive or recursive
sprite if bit 13, offsets j18/j19). Primitive = image `j20[id]&0x1F`
(26–29 = line/rect/fill), source rect j21&0x7F, j22, j23, j24.
Full draw list per tile is in `stage0.json:tiles[].draw`.

Loader occupancy (`f.aN()`, q≠3): blocked bit `b9[tile]&0x2000` or tile ≥175
→ `-126`; class `(j16[tile]>>6)&3 == 2` → `-125` (stone-gather target);
tiles 180–231 → `-124` (wood-gather target); tiles 175–179 register a
resource node type `tile−174` with amount `rec110[type]` = `[20,20,20,15,25]`.
Base tiles ≤8 get +0..2 random jitter at load, so stored 0/3/6 become
grass/dirt/water variant families. Border cells forced `-126`.
In q3 none of the node/-124/-125 registration happens (all ≥175 stay -126).

| Tile IDs | Terrain (visual, from rendered contact sheet) | Kind base | Blocked | Class / occupancy | Freq (all levels) |
|---|---|---|---|---|---|
| 0–2 | grass variants | – (prim 1–3) | no | walkable | 0: 16709 stored |
| 3–5 | dirt/sand variants | – (prim 4–6) | no | walkable | 3: 5688 stored |
| 6–8 | water variants | – (prim 7–9) | **yes** | -126 | 6: 2200 stored |
| 9–12 | grass with dirt corner/edge | 1 grass | no | walkable | ~570–600 each |
| 13–24 | grass↔dirt boundary shapes | 0 | no | walkable | ~500–570 each |
| 25–28 | grass with water corner | 1 grass | no | walkable | — |
| 29–40 | water shoreline (grass edge in water) | 3 water | **yes** | -126 | — |
| 41–46 | cliff/rock face, grass top (43 = boulder, most common obstacle, 983) | 0 | **yes** | -126 | 43: 983 |
| 47 | cave entrance in cliff | 1 | **yes** | -126 | — |
| 48–62 | rock/cliff pieces on grass | 0/1 | **yes** | -126 | — |
| 63–75 | stone piles on grass | 1 grass | yes bit | **class 2 → -125, gather stone (task 14)** | — |
| 76–94 | grass with pebbles/dark patches (decor) | 1 grass | no | walkable | 109/110 are in next band |
| 95–114 | grass with flowers (decor) | 1 grass | no | walkable | 109: 639, 110: 557 |
| 115–127 | stone piles on dirt | 2 dirt | yes bit | **class 2 → -125, gather stone** | — |
| 128–134 | dirt with pebbles (decor) | 2 dirt | no | walkable | — |
| 135–142 | dense bush / forest floor | 1 grass | **yes** | -126 | 152 is below |
| 143–156 | bushes, plants, small rocks | 1 grass | **yes** | -126 | 152: 759 |
| 157–165 | reeds / water-edge plants | 1 grass | **yes** | -126 | — |
| 166–172 | water with reeds/lily pads | 3 water | **yes** | -126 | — |
| 173–174 | bush (unused in all 12 maps, freq 0) | 1 grass | yes | -126 | 0 |
| 175 | **berry bush node type 1**, amount 20 | group 29 | node | gather task 10 → raw food | 45 |
| 176 | **mushroom node type 2**, amount 20 | group 30 | node | task 10 → raw food | 55 |
| 177 | water-plant/fish node type 3, amount 20 (INFERRED fish splash) | group 31 | node | task 10 → raw food | 40 |
| 178 | meat pile node type 4, amount 15 | group 32 | node | task 15 → raw food | 74 |
| 179 | bone/fish pile node type 5, amount 25 (visual INFERRED) | group 33 | node | task 13 → raw food; shore neighbours 33/34/37/38 marked -127 | 57 |
| 180–182 | small palms | group 34–36 | no bit | **-124, gather wood (task 11)** | — |
| 183–215 | trees (palm/round, canopy sprite at y−16/−32) | group 37–69 | yes bit | **-124, gather wood** | — |
| 216–231 | trees on grass/dirt | group 70–85 | no bit | **-124, gather wood** | — |
| 232–242 | reeds/bushes at water edge | group 86–96 | no | walkable decor (not -124) | — |
| 243 | single cell in q3 at (59,18); group 97, b9 kind 2 (UNKNOWN purpose) | group 97 | no | q3: -126 (≥175 rule) | 1 |

Blocked ranges (bit 13): `6–8, 29–75, 115–127, 135–176, 183–215`.
Class-2 ranges: `63–75, 115–127`. Exact per-tile freq/neighbours/draw list:
`stage0.json`.

Gather/deposit economy (PROVEN, task table rec27/33/35/36/40/41/160):
gather tasks 10–16 all use skill field 69; each completed gather cycle
node amount −1 (terrain wood/stone: no node to deplete) and
cargo += skill69 + 2 (player ×3/2 if within 4 tiles of chief);
cargo capacity 2–3, so normally one cycle per trip. Deposit tasks:
19→stock4, 20/22/23/25→stock1, 21→stock2, 24→stock3.
Node types 1–5 regenerate +1 per 512 ticks up to their rec110 amount;
stage sprite chosen by amount fraction (rec85 `[2,4,7,10]`/10).

Stock indices (PROVEN/INFERRED): 0 cooked food (cook task 54 +1, eat 70/71
−1), 1 raw food, 2 wood (forest task 11→21), 3 stones (rock task 14→24),
4 bones (task 16→19), 5–10 weapons in text order club/stone/spear/stone
axe/bone mace/tomahawk (INFERRED order; stock 6 is also derived as
stock3/5 in one UI path). Building costs pay stocks 2/3/4.

## 2. Level starting setup, records 250+q (PROVEN)

Format (`f.aP()`): 5 parallel byte arrays, each `rec262[q]` long
`[10,27,52,35,60,67,60,70,62,65,61,60]`; entry = (v0,v1,x,y,v4).
v1≥0 building (v0 tribe, v1 type 0–11, v4 level); v1=−1 villager
(tribe v0&1, age v4, profile v0>>1, enemy profile + difficulty);
v1=−2 animal (species fixed 1, v0 home). Profile bits: 0–2 skill tier,
3–4 skill component, 0x20 skill bonus, 0x40 starts with random weapon.
Gender/HP/skills randomised at spawn; all setup villagers are adults.
Resources: rec263, 12×2×11; player row as-is, enemy row ×20 — but
**skipped for q1 and q6**. q1/q6 setup contains only enemy entries and
campaign progression (`f.c()`: q++, `aP()` only, no reset, same map piece)
carries the player's tribe/buildings/stock over — PROVEN carryover.
Exact coordinates/ages/profiles per entry: `stage0.json:level_setup`.

| q | Map (piece, size) | Player villagers/buildings | Enemy villagers/buildings | Animals | Player stock [0..10] applied | Enemy stock applied |
|---|---|---|---|---|---|---|
| 0 | 0, 40×32 | 9 / 1 chief hut L1 | 0 / 0 | 0 | all 0 | huge* (no enemy yet) |
| 1 | 0, 64×48 | carryover from q0 | 13 / 14 | 0 | **skipped (carryover)** | **skipped** |
| 2 | 1, 64×80 | 11 / 7 | 16 / 18 | 0 | [0,30,20,20,0,2,0,2,0,0,0] | huge* |
| 3 | 2, 64×64 | 3 / 0 | 13 / 5 (4 hut + tower) | **14 species 1** | all 0 | all 0 |
| 4 | 3, 64×96 | 12 / 1 chief hut | 20 / 27 | 0 | all 0 | huge* |
| 5 | 4, 64×96 | 13 / 5 | 25 / 24 | 0 | all 0 | huge* |
| 6 | 4, 96×96 | carryover from q5 | 33 / 27 | 0 | **skipped (carryover)** | **skipped** |
| 7 | 5, 96×64 | 13 / 2 chief hut+store | 29 / 26 | 0 | [0,10,20,10,5,0,0,0,0,0,0] | huge* |
| 8 | 6, 80×80 | 11 / 2 | 24 / 25 | 0 | same as q7 | huge* |
| 9 | 7, 96×48 | 11 / 2 | 28 / 24 | 0 | same | huge* |
| 10 | 8, 48×96 | 11 / 2 | 25 / 23 | 0 | same | huge* |
| 11 | 9, 64×64 | 11 / 2 | 24 / 23 | 0 | same | huge* |

\* huge = `[1000,2000,2000,2000,2000,2000,0,2000,0,0,0]`
(raw `[50,100,100,100,100,100,0,100,0,0,0]` ×20, no cap at init).
Unapplied rows: q1 player `[0,40,30,30,0,0,0,0,0,0,0]`, q1 enemy raw
`[0,50,50,50,127,10,0,10,0,0,0]`; q6 player all 0, q6 enemy raw = huge/20.
Later, timed code sets enemy stock8 = 5000 (rec277) and stock9/10 = 5000
(rec278); enemy reproduction/population thresholds rec273–276.

Building composition highlights (full list in JSON): q2 player chief hut,
store, armoury, kitchen, 3 huts; q5 player chief hut, store, 3 huts;
q4–q11 enemy full villages (store, 2 gyms, 2 ranges, armoury L3, kitchen,
sanctuary, PIA, disco, nursery, 3–7 towers, 8 huts, mostly L2);
q6 enemy has 3 gyms/ranges, 2 armouries L3, 2 kitchens, 5 towers, no chief
hut/nursery. Villager profiles: q0 mostly 0; q3 player 66/66/82 and enemy
64–66 (weapon bit set); q4/q5 player 96–99 (weapon+bonus); later enemy
mostly profile 3 (q11: 2). Enemy military count M (rec220):
`[0,9,14,0,16,19,29,25,20,24,21,19]` — these are role-table assignments
(rec222+q), separate from setup villagers.

q3 starting animals (species 1): home 0 ten at (25,3),(24,6),(23,5),(22,2),
(25,5),(21,3),(26,4),(25,4),(26,2),(24,3); home 1 (8,16); home 2 (12,2);
home 3 (38,26); home 4 (17,7). Animal homes/cap/interval/radius per level
(rec202/205/204/203) and species mix rec265 are in the JSON. Note q3
rec202 = 0 homes, so these are placed directly, not home-spawned.

## 3. Hunting yield (PROVEN — the earlier "no yield" was an overload mix-up)

Animal death (`b.a(106,x,y,slot)`): clears the animal, then calls
`f.a(6, x, y, rec183[species])` — this is the **resource-node constructor**
`f.a(int type,int x,int y,byte amount)`, not the message queue
`f.a(byte,byte,byte,byte)`. So death creates a **carcass node type 6** with
amount `rec183 = [25,15,15]` by species 0/1/2. Then redraw `f.c(x,y,1,1)`.

- Gather carcass with task 12 → deposit task 22 → **stock1 raw food**.
  Per gather cycle: node −1, cargo += skill69+2 (×3/2 near chief, player),
  capacity 2–3. Total raw food if fully harvested ≈ amount × (skill+2),
  e.g. species 0: 25 cycles; a skill-1 gatherer deposits 3/cycle ≈ 75 raw
  food before decay (decay below usually cuts this).
- Carcass **decays**: type-6 amount −1 every 128 ticks (`b.i()`), no regen.
  At 0 it becomes **bones node type 7, amount 15** (rec110[7]).
- Gather bones with task 16 → deposit 19 → **stock4 bones**, same
  cargo maths: 15 cycles × (skill+2). Bones node does not decay or regen;
  removed at 0.
- This matches the tutorial text (language 0, d0[81]): hunting gives food
  and bones. No direct stock credit on death — yield is via the two nodes.
- Species records: HP rec180 `[30,50,20]`, aggression rec181 `[5,100,0]`,
  damage rec182 `[2,4,0]`, carcass rec183 `[25,15,15]`, anim rec184
  `[48,50,52,47,49,51]`. Species 1 (aggression 100, q3's 14 animals) is
  INFERRED saber-tooth; species 0/2 names UNKNOWN (deer/boar/small animal
  sheets pi0[19/21/23] exist; only deer pi0[23] and saber pi0[22] sprites
  1514–1523 were traced in b9).
- Fishing (INFERRED): node type 3 (tile 177) / type 5 shore spots (-127)
  plus tutorial d0[82] "fish where the fish splash, spear required" —
  exact spear gate not traced in this pass.

## 4. Remaining UNKNOWN + faithful design-around

1. **Species names 0/2** — design-around: label them by stats
   (species0 HP30 mild, species1 HP50 aggressive saber-tooth, species2
   HP20 passive) and assign deer/boar art by size; gameplay numbers above
   are exact regardless of name.
2. **Node 177/179 exact identity** (fish splash vs plant; bone vs fish
   pile) — design-around: implement as raw-food nodes amount 20/25 with
   tasks 10/13 exactly as decoded; name them fish/bone pile in UI only.
3. **Tile 243** (one cell, q3) — design-around: treat as blocked decor
   (q3 ≥175 rule already makes it -126); render group-97 ground sprite.
4. **Weapon stock order 5–10** — design-around: use text order
   club/stone/spear/stone axe/bone mace/tomahawk; only stock6=stone is
   supported by the stock3/5 derivation.
5. **Exact gather-cycle duration / tick rate** — progress threshold 100
   (rec49) proven, ticks-per-cycle not traced; design-around: tune cycle
   time so carcass decay (128 ticks/unit) pressures the player as in the
   original, and verify against gameplay feel.
6. **Canopy/second-pass draw order** for tiles ≥180 (ground entry in
   terrain pass, canopy entry j3&7=1 in a later pass) — design-around:
   draw ground in terrain layer, canopy in entity/y-sort layer; the JSON
   draw list contains both entries in order.

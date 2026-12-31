# Prehistoric Tribes (176-wide v0.0.20) — sprite drawing spec for the Java renderer

Private, personal fun/education only. Do not upload original data/assets/code.

Sources: `DATA-SPEC.md`, `repo/analysis/{STAGE0,ASSETS-CATALOGUE,MAIN-CODE-MAP}.md`,
`repo/game/assets_local/` (`sprites/pi0/index.csv`, `tiles_exact/`, `villager2/`,
`buildings|animals|icons/{mapping.json,README.md}`), `repo/game/scripts/main.gd`
(`_load_assets` ~L400, `_draw` ~L5210, HUD ~L600/L4990), plus re-parsing
`java-port/data/pd0` + `pi0/pi9` and pixel-matching the extracted PNGs on
2026-12-31. Labels: **VERIFIED** = re-parsed / pixel-matched here;
**DOC** = proven in the analysis docs / extraction scripts, not re-derived;
**INFERRED/UNKNOWN** = as labelled. Table lengths/offsets are in DATA-SPEC §1;
this file only adds the drawing semantics.

Coordinate convention used below: a draw call `drawX(id, x, y)` takes the
**anchor** `(x,y)` in unscaled game pixels; all offsets inside the sprite are
relative to that anchor and may be negative. Tile = 22×16 px. For an extracted
PNG with `origin_px = (ox,oy)` in its `mapping.json`, draw the PNG top-left at
`(anchorX-ox, anchorY-oy)` — never stretch it (Godot does stretch some, §9).

## 1. The four pd0 drawing primitives (VERIFIED)

Tables `b0..b10` (i16) and `j0..j24` (i8) as in DATA-SPEC §1. Everything on
screen is one of these four; a Java renderer needs exactly these four methods.

### 1.1 Primitive `drawPrim(pid, x, y)` — one atlas rect

```
pid == 0            -> draw nothing
img = j20[pid] & 0x1F          // pi0 image index 0..25
sx  = j21[pid] & 0x7F
sy  = j22[pid] & 0xFF
w   = j23[pid] & 0xFF
h   = j24[pid] & 0xFF
blit pi0[img] rect (sx,sy,w,h) at (x,y)
```

`img` 26–29 are pseudo-images (line/rect/fill, DOC): no pi0 image exists;
skip or implement as 1-px line/fill of `w×h` — they occur e.g. in panel
sprites 618–620, 728–730 and overlay sprite 1569. `pid` range 0..1819.
Examples (VERIFIED): prim 1 = pi0[07] `(0,0,22×16)` grass, 2/3 = grass
variants `(0,16)/(0,32)`, 4–6 = dirt `(22,0/16/32)`, 7–9 = water
`(44,0/16/32)`; prim 0 = empty.

pi0 sheet index (size): 00 UI/icons 99×121, 01 buildings/objects 100×113,
02 portraits 123×96, 03 terrain edges 61×69, 04 villager bodies 76×111,
05 cliff/cave 50×87, 06 trees/plants 52×132, 07 terrain base 66×48,
08 villager heads 105×35, 09 objects 34×125, 10 rocks 94×28,
11 parchment panel 73×59, 12 effects/shadows 28×108, 13 limbs 40×100,
14 limbs small 40×46, 15 clouds 77×72, 16 hills 176×30, 17 logo 110×34,
18 resource piles 35×76, 19 small animal 57×26, 20 sparkles 37×54,
21 boar 50×38, 22 saber-tooth 84×26, 23 deer 38×38, 24 font 129×28,
25 digits 70×24. (Full offsets/lengths: DATA-SPEC §3 / `sprites/pi0/index.csv`.)

Palette variants: prims with `img` 4/8/13/14 can be re-pointed at pi9 for a
different tribe/skin palette, same rects: pi0[04]→pi9[00] bodies,
pi0[08]→pi9[01|02|03] heads (3 hair palettes), pi0[13]→pi9[04],
pi0[14]→pi9[05] (DOC; which palette = which tribe is UNKNOWN).

### 1.2 Composite sprite `drawSprite(sid, x, y)` — tiles, icons, portraits, overlays

```
kind  = (b9[sid] >> 14) & 3
if kind != 0: drawPrim((kind-1)*3 + 1, x, y)   // 1=grass 2=dirt 3=water base, pi0[07] x=0/22/44
start = b9[sid] & 0x1FFF
for i in [start, start + (j16[sid] & 0x3F)):
    e  = b10[i]
    dx = x + j18[i] + ((e & 0xC000) >> 14) * 128
    dy = y + j19[i]
    if e & 0x2000: drawSprite(e & 0x1FFF, dx, dy)   // recursive sub-sprite
    else:          drawPrim  (e & 0x1FFF, dx, dy)
```

`sid` range 0..1696 (`b9`/`j16` length). Also in `b9/j16`: blocked bit
`b9[sid]&0x2000`, class `(j16[sid]>>6)&3` (2 = stone-gather) — logic, not art.
Example (VERIFIED): sid 579 (task icon cat 0) = prim 1554, pi0[00]
`(26,90,11×11)` at `(-1,-17)`; sid 601 (green ring) = prim 1612 pi0[00]
`(0,51,17×10)` at `(3,5)`.

### 1.3 Simple animation `drawAnim(anim, frame, x, y)` — bubbles, arrows, building idle/ambient

```
fr   = b5[anim] + (frame % (j9[anim] & 0xFF))   // j9 = frame count
sid  = b6[fr]
drawSprite(sid, x + j10[fr], y + j11[fr])
```

`anim` range 0..143 (`b5`/`j9` length 144), frame table `b6/j10/j11` length
1065. Examples (VERIFIED): anim 41 = selection arrow, 4 frames
`[(818,0,0),(818,0,3),(818,0,5),(818,0,2)]`; anim 42 = same with sid 819 and
y offsets `5,2,0,3`; anim 106 = torch flame `1018,1019,1020,1019`;
anim 110 = corner flag `1028,1030,1032,1030`; anim 43–46 = cursor resource
icons sid 623–626 with ±1 px jitter offsets around `(17,17)`.

### 1.4 Part animation `drawPartAnim(av, idx, x, y, variant)` — villagers and animals

```
base = b2[av] & 0xFFF                 // first frame entry in b4
au   = b4[base + idx]                 // frame unit 0..822
start = b8[au]                        // first part in b7/j12/j13/j14
for k in [0, j15[au] & 0xFF):         // part count, max 11
    i   = start + k
    cls = j14[i] & 0x7F               // part class (see §4)
    px  = x + j12[i];  py = y + j13[i]
    if j14[i] & 0x80: drawSprite(b7[i] + variantShift(cls), px, py)
    else:             drawPrim  (b7[i] + variantShift(cls), px, py)
```

`av` range 0..161 (`b2/b3/j4/j5/j6` length 162); `j4[av]` = frames per
direction block; total frames of `av` = `(b2[av+1]&0xFFF) - (b2[av]&0xFFF)`.
`b3[av]` is only a class tag in its top 2 bits (`0xC000` villager,
`0x4000` animal, `0x8000` other, `0` small/other — VERIFIED values, meaning
INFERRED); `j5/j6` are `-1` except av 24–33 (workstation anims, DOC/UNKNOWN).
Frame index convention: `idx = dir * j4[av] + frame` for 8-direction anims;
idle animal anims have only 2 direction blocks (§5).

## 2. Tiles — `drawTile(tileId, tileX, tileY)`

Anchor = tile top-left pixel `(tileX*22 - camX, tileY*16 - camY)`.

- **tileId 0..174:** `drawSprite(tileId, anchorX, anchorY)` — the tile id *is*
  the composite sprite id. Kind base (grass/dirt/water) is drawn first by
  §1.2; sub-entries may spill outside the 22×16 cell (cliff/tree tops).
  Ranges (DOC, STAGE0 §1): 0–2 grass, 3–5 dirt, 6–8 water, 9–40 edges/shore,
  41–62 cliff/rock/cave (47 = cave), 63–75 + 115–127 stone piles,
  76–114/128–134 decor, 135–174 bush/reeds.
- **tileId 175..243:** sprite **group** `g = tileId - 180 + 34`
  (175–179 → groups 29–33 resource nodes, 180–231 → 34–85 trees,
  232–242 → 86–96 water-edge decor, 243 → group 97). Group entries
  `i in [b0[g], b0[g]+j0[g])`, each: sprite `b1[i]&0xFFF` at
  `(anchorX + j1[i] + ((b1[i]&0xC000)>>14)*128, anchorY + j2[i])`,
  tag `u = j3[i]&0xFF`, `P = u>>6`, `kind = u&7`, `slot = (u>>3)&7`.
  - Trees/decor: `kind 0` = ground/trunk entry (terrain pass), `kind 1` =
    canopy entry (later/entity pass, typically `dy = -16` or `-33`).
    Example (VERIFIED): tile 183 → group 37, entries
    `[(sid219, 0,0, kind0), (sid254, 10,-33, kind1)]`;
    tile 180 → `[(218,0,0,k0), (251,0,-16,k1)]`;
    tile 232 → `[(247,0,0,k0), (250,14,-4,k1)]`.
  - Resource nodes 175–179: entry 0 is the ground sprite (`kind 0, P 0`);
    the remaining entries are amount **stages** `P = 0..3` — draw the ground
    entry plus only the stage entry matching the node amount fraction
    (thresholds rec85 `[2,4,7,10]/10`, DOC), *not* all stages.
    VERIFIED entries: 175 berry `[(175,0,0,P0k0),(177,8,2,P1k1),(179,15,7,P2k1),(178,4,8,P3k1)]`;
    176 mushroom `[(187,0,0),(186,0,0,P1),(185,0,0,P2),(184,0,0,P3)]` (kind 0);
    177 fish/water-plant `[(6,0,0,P0k0),(136,0,0,P1k6)]` (kind 6 = ambient
    anim 136, draw via §1.3); 178 meat `[(211,0,0),(214,0,0,P1),(214,8,-3,P2),(214,6,3,P3)]`;
    179 bone/fish `[(213,0,0),(213,0,0,P1),(212,0,0,P2),(211,0,0,P3)]`.
    Carcass (node type 6) and bones (type 7) have no tile; they reuse the
    meat/bone stage sprites by the same stage rule (INFERRED).
  - Tile 243 (one cell, q3): group 97 entries
    `[(3,0,0,k1),(1629,-9,0,k1),(134,8,1,k6),(135,9,-14,k6)]` (VERIFIED);
    purpose UNKNOWN, draw ground+canopy as a tree. No `tile_243.png` exists.

Extracted check: `tiles_exact/tile_000..242.png` are all 66×80, tile corner
at image `(22,48)` (Godot `TILE_ANCHOR = (22,48)`, drawn at `pos-(22,48)`);
e.g. tile 0/6/43 bbox `(22,48)-(44,64)` = exactly one cell, tile 183 bbox
`(22,3)-(47,64)` = canopy spill. The PNGs composite *all* group entries
(all node stages overlaid) — identification only, do not copy that.

Draw order (DOC): terrain pass = all tiles' ground entries row by row;
canopy (`kind 1`), buildings, villagers, animals in a y-sorted entity pass.

## 3. Buildings — type 0..11, level 1..3

**Group = type + 1** (VERIFIED/DOC). Anchor = footprint top-left tile pixel.
Iterate group entries in order; skip if `P > level`; then by `kind`:

| kind | meaning | draw |
|---|---|---|
| 0 | ground chunk | `drawSprite(sid, anchorX+dx, anchorY+dy)` |
| 1 | static overlay (level variants have `P=2/3`) | `drawSprite(...)` |
| 2 | idle animation (workstation) | `drawAnim(sid, frame, ...)` §1.3 |
| 6 | ambient animation (torch 106, flag 110, fire 134/135…) | `drawAnim(sid, frame, ...)` |
| 4 | working animation | `drawAnim(sid, frame, ...)` only while that slot works |
| 3,5,7 | villager workstation slots | draw nothing; the villager stands there |

`dx = j1[i] + ((b1[i]&0xC000)>>14)*128`, `dy = j2[i]`, `sid/anim = b1[i]&0xFFF`.
Still-frame extraction (kind 0/1 with `P<=level` + kind 2/6 frame 0) is what
`buildings/<name>_l<level>.png` contains; sizes/origins below are that
canvas (union over levels, footprint included). Draw PNG at
`footprintPx - origin_px`, or draw the group directly (preferred).

| type | name | group | entries | footprint | PNG size | origin_px |
|---|---|---|---|---|---|---|
| 0 | armoury | 1 | 1–22 | 3×2 | 68×51 | (0,19) |
| 1 | gym | 2 | 23–96 | 5×4 | 111×85 | (0,21) |
| 2 | hut | 3 | 97–121 | 2×2 | 49×56 | (3,24) |
| 3 | chief_hut | 4 | 122–161 | 4×4 | 93×89 | (0,24) |
| 4 | kitchen | 5 | 162–208 | 4×3 | 91×60 | (0,11) |
| 5 | range | 6 | 209–270 | 6×4 | 134×85 | (0,21) |
| 6 | store | 7 | 271–294 | 3×3 | 70×54 | (1,5) |
| 7 | disco | 8 | 295–358 | 5×4 | 119×93 | (5,29) |
| 8 | sanctuary | 9 | 359–389 | 3×3 | 74×68 | (5,20) |
| 9 | pia | 10 | 390–433 | 4×4 | 91×83 | (0,19) |
| 10 | nursery | 11 | 434–478 | 4×4 | 95×84 | (1,19) |
| 11 | tower | 12 | 479–497 | 1×1 | 39×65 | (10,48) |

Level art notes (VERIFIED from entry `P` values): chief_hut/store have only
`P=0` entries (L1=L2=L3 art); hut/kitchen/sanctuary/tower gain `P=2` entries
at L2 (L2=L3); armoury gains `P=2` at L2 and `P=3` at L3; gym/range/disco/pia
gain `P=1`/`P=2` ground chunks and `P=3` at L3; nursery detail entries are
`P=1` (present already at L1 under the `P<=level` rule). Building anim ids
used: 0, 106, 108, 110, 112–135, 137–143 (frame counts via `j9[anim]`, §1.3).
Store/kitchen stock-pile variant is `sprite + V` by stock amount — `V`
formula UNKNOWN (DOC); base sprite only is safe.

Construction proxies and traps are the same group mechanism (level-3 entry
set): types 12–19 = groups 13–20 (`construction_4x4` 86×66 origin (0,4),
`5x4` 110×79 (0,15), `6x4` 132×79 (0,15), `4x3` 86×50 (-2,4),
`3x3` 63×52 (-2,5), `3x2` 62×35 (-3,4), `2x2` 40×36 (-3,4),
`1x1` 25×24 (0,8)); traps type 20 net group 21 (22×16, origin (0,0)),
21 spring group 22 (22×15, (0,0)), 22 pit group 23 (11×6, origin (-6,-6)).

## 4. Villagers — man / woman / elder, 8-direction walk

Walk is part-anim **av 0**: `j4[0]=4` frames/dir, 32 frames,
`idx = dir*4 + frame`. Direction order (VERIFIED against
`analysis/anim0-contact.png` and Godot `_dir_of`, angle sector with y down):
`0=E, 1=SE, 2=S(front), 3=SW, 4=W, 5=NW, 6=N(back), 7=NE`.
Anchor = villager feet/centre pixel; parts are drawn at anchor + `(j12,j13)`
(roughly x 5..18, y -19..12 for av 0). Frame advance in Godot:
`frame = int(walkDistance/5.5) % 4` while moving, `int(time*5+id)%4` while
working, else 0 — a Java port can use its own tick counter `% 4`.

Part classes `cls = j14[i]&0x7F` in av 0 (VERIFIED by pixel-matching
`villager2/{male,female,elder}_d*_f*.png`, all 48×48, content bbox ≈
9–13 wide × 23 tall, bottom-aligned at y=42 in the extraction):

| cls | part | av0 example (dir 2, frame 0) | variant shift |
|---|---|---|---|
| 10 | shadow | sprite 597 at (0,1) → prim 705 pi0[04] `(66,56,9×4)` at +(7,7) | — |
| 3 | legs | prim 757 pi0[13] `(0,0,9×6)` at (7,5) | — |
| 0 | body/torso | sprite 1368 at (7,-5) → prim 597 pi0[04] `(9,0,9×11)` | female **+72** (sid) |
| 1 | arm | prim 783 pi0[13] `(0,19,4×8)` at (5,-3) | — |
| 2 | arm | prim 784 pi0[13] `(3,19,4×8)` at (14,-3) | — |
| 9 | head | prim 710 pi0[08] `(17,0,9×10)` at (7,-11) | male **+36**, female **+12** (pid), elder +0 |
| 5,6,7,8 | conditional overlays (cargo/tool/weapon/hat…) | sprites 503/425/851/327 | **skip for plain walk** |

So, VERIFIED exact (0 differing pixels, all 8 dirs × frame 0, and the
extraction canvas anchor is `(14, 42-bboxBottom)`):

```
elder : drawPartAnim(av=0, idx=dir*4+frame, x, y, shifts={})
male  : shifts={9:+36}            // head prim id +36
female: shifts={9:+12, 0:+72}     // head prim +12, body sprite +72
skip classes 5,6,7,8 unless the villager's state needs that overlay
```

Godot kind choice: `child if age<12, elder if age>=55, female if gender F,
else male`. **Child is UNKNOWN in pd0 terms**: `villager2/child_*.png`
content is only ≈11×12–14 (half height, bottom y=42) and matches no av frame
or simple downscale of av 0 that I could verify; Godot just draws it in the
same 42×42 rect so it appears small. Java fallback: draw av 0 (male/female
shifts) scaled 0.55, bottom-aligned at the anchor — labelled substitute.

Other villager part-anims (same §1.4 mechanism, same shifts apply;
names INFERRED from contact sheets / part composition):
av 1 = carry walk (32 fr, basket sprite 821 class 4 + prim 1182 class 8),
av 7 = run (32 fr), av 8 = idle stand (8 fr, 1/dir, same parts as av 0
frame 0), av 9 = carry idle (8 fr), av 15/18 = walk/carry variants
(head prim 709/711), av 16 = 64 fr (8/dir), av 17 = 48 fr (6/dir) work
cycles, av 21 = 16 fr (2/dir), av 22 = 112 fr (14/dir), av 23 = 16 fr.
Enemy tribe palette: re-point img 4/8/13/14 prims to pi9 (§1.1) — exact
assignment UNKNOWN. Overlay classes 5–8 (sprites 317–328, 423–433, 473–503,
627–876, 1511–1619 by class) are state-dependent; which state enables which
class is UNKNOWN — skipping them gives the clean villager above.

## 5. Animals — species 0 boar, 1 saber-tooth, 2 deer

Part-anims (§1.4), all parts drawn (shadow sprite 596 class 10 included),
anchor = animal centre/feet pixel. Species→av is DOC (rec184
`[48,50,52,47,49,51]`, attack `37+species`); sizes/origins VERIFIED from
`animals/mapping.json` (canvas aligned per anim, draw PNG at `anchor-origin`):

| species | anim | av | dir blocks | frames/dir | PNG size | origin_px |
|---|---|---|---|---|---|---|
| 0 boar (pi0[21]) | idle_a | 48 | 2 | 5 | 44×18 | (11,7) |
| | idle_b | 47 | 2 | 6 | 37×16 | (6,6) |
| | attack | 37 | 8 | 5 | 30×18 | (4,7) |
| 1 saber (pi0[22]) | idle_a | 50 | 2 | 8 | 50×22 | (13,10) |
| | idle_b | 49 | 2 | 9 | 38×16 | (8,6) |
| | attack | 38 | 8 | 4 | 40×24 | (6,12) |
| 2 deer (pi0[23]) | idle_a | 52 | 2 | 5 | 39×19 | (9,5) |
| | idle_b | 51 | 2 | 9 | 29×20 | (3,8) |
| — small (pi0[19]) | av44 / av45 / av46 | 44/45/46 | 1/4/4 | 10/5/9 | 38×25 / 16×16 / 22×17 | (0,3)/(-4,3)/(-1,3) |

Idle/walk uses only 2 direction blocks: block 0 = facing right/east,
block 1 = facing left/west (Godot: `block = 1 if target.x < pos.x else 0`;
`idx = block*framesPerDir + frame`). Attack uses the full 8-dir order of §4
(`idx = dir*framesPerDir + frame`). Deer has no attack anim (damage 0).
idle_a vs idle_b is a random pick in the original (DOC). Godot frame choice:
`int(walkDistance/7) % frames` moving, else `int(time*2+id) % frames`, and
it only loads idle_a. Small animal av 44–46 has no species slot (UNKNOWN use).

## 6. Task icons above head

Two systems, both anchored at the villager anchor (offsets already lift the
icon above the head — do not add your own lift when using composite ids):

**(a) Task-category icon:** `drawSprite(579 + rec41[task], x, y)`,
category 0..16 (DOC, `f.java q()`). All are pi0[00] prims; VERIFIED
sprite → prim rect @(offset), extracted PNG size/origin:

| cat | sid | prim rect in pi0[00] @(dx,dy) | PNG | origin |
|---|---|---|---|---|
| 0 fish_blue | 579 | (26,90,11×11) @(-1,-17) | 11×11 | (1,17) |
| 1 pot | 580 | (26,80,9×10) @(0,-16) | 9×10 | (0,16) |
| 2 basket_hut | 581 | (26,85,9×5)@(0,-11) + (9,39,11×6)@(-1,-17) | 11×11 | (1,17) |
| 3 meat | 582 | (26,85,9×5)@(0,-11) + (0,40,9×6)@(0,-16) | 9×10 | (0,16) |
| 4 fish_water | 583 | (26,85,9×5)@(0,-11) + (21,46,9×6)@(0,-17) | 9×11 | (0,17) |
| 5 stone_pot | 584 | (26,85,9×5)@(0,-11) + (20,34,11×6)@(-1,-16) | 11×10 | (1,16) |
| 6 mushroom | 585 | (26,85,9×5)@(0,-11) + (21,40,10×6)@(0,-16) | 10×10 | (0,16) |
| 7 basket | 586 | (26,85,9×5)@(0,-11) + (9,45,12×6)@(-2,-17) | 12×11 | (2,17) |
| 8 axe | 587 | (39,102,11×11) @(-1,-17) | 11×11 | (1,17) |
| 9 pot_white | 588 | (28,101,11×10) @(-1,-16) | 11×10 | (1,16) |
| 10 tent | 589 | (13,93,13×10) @(-2,-16) | 13×10 | (2,16) |
| 11 animal_head | 590 | (62,92,10×12) @(-1,-18) | 10×12 | (1,18) |
| 12 helmet | 591 | (0,99,13×13) @(-2,-18) | 13×13 | (2,18) |
| 13 tree | 592 | (37,91,11×11) @(-1,-17) | 11×11 | (1,17) |
| 14 spear | 593 | (48,92,14×12) @(-3,-18) | 14×12 | (3,18) |
| 15 fish | 594 | (13,103,15×9) @(-3,-16) | 15×9 | (3,16) |
| 16 eyes | 595 | (50,104,11×10) @(-1,-16) | 11×10 | (1,16) |

English names INFERRED from art; category meanings (VILLAGERS.md): 0 general,
1–7 gather, 8 armoury, 9 kitchen, 10 disco, 11 sanctuary, 12 construction,
13 PIA, 14 gym, 15 range, 16 tower. Godot instead maps its string tasks to
these PNGs by name (`icon_map`, main.gd L424: wood→cat13, stone→cat05,
food/carry→cat07, fish→cat15, hunt→cat11, meat→cat03, deposit→cat02,
build/rest→cat10, cook/milk→cat01, guard/scout→cat16, train→cat14, …) and
draws them 9×9 in a hand-drawn cloud at `pos+(8,-36)`.

**(b) Thought bubble:** `drawAnim(77 + field, frame, x, y)`, 16 frames:
frames 0–2 grow (`692@(3,3), 691@(2,2), 690@(1,1)`), frames 3–12 hold the
held sprite at `(0,0)`, frames 13–15 shrink (`690,691,692`). VERIFIED
anim → held sid: 77 food_meat 679, 78 love_hearts 680, 79 sleep_zzz 681,
80 heal_cross 682, 81 angry 685, 82 sad 686, 83 happy 687, 84 happy2 688,
85 happy3 689, 86 poop 683, 87 weapon_club 684. Held sprite canvas
22×25, origin (20,24) — i.e. bubble sits up-left of the anchor.
Also: need/rank chevrons `drawSprite(604+n, x, y)` n=0..4 (7×6..12,
origin (3,6..8)); HP bar frame `drawSprite(609 + maxHP/20, x, y)`
(sid 609–616, widths 7,9,11,13,15,17,24,32 × 4, origin y=5 for 609–614);
selection rings sid 601 green / 602 yellow / 603 red (17×10 at +(3,5),
origin (-3,-5)); selection arrows anim 41 (sid 818) / 42 (sid 819), §1.3.

## 7. HUD / menu icons

All `drawSprite(sid, x, y)` at the HUD anchor (prim offsets are small,
mostly +(0..2,0..2)); extracted PNG = draw at `anchor - origin_px`.
VERIFIED sid → main prim rect (pi0[00] unless noted):

| use | sid | rect @(dx,dy) | PNG size / origin |
|---|---|---|---|
| resource food/meat | 623 | (28,111,10×10)@(1,1) | 10×10 / (-1,-1) |
| resource wood | 624 | (10,112,12×9)@(1,1) | 12×9 / (-1,-1) |
| resource stone | 625 | (35,81,12×10)@(1,1) | 12×10 / (-1,-1) |
| resource bones | 626 | (0,112,10×9)@(1,1) | 10×9 / (-1,-1) |
| sand pile (INFERRED) | 627 | (58,58,10×10)@(1,0) | 10×10 / (-1,0) |
| raw meat (INFERRED) | 628 | (9,8,9×9)@(2,1) | 9×9 / (-2,-1) |
| cost wood/stone/bones | 629/630/631 | (18,0,11×8)@(1,2) / (41,30,11×9)@(1,1) / (9,0,9×8)@(2,2) | 11×8, 11×9, 9×8 |
| berries (INFERRED, multi-prim pi0[01]) | 641 | — | 12×10 / (0,-1) |
| cooked food bowl (INFERRED, pi0[01]) | 650 | — | 15×10 / (-1,-4) |
| basket food (INFERRED) | 651 | (61,77,14×15)@(2,3) | 14×15 / (-2,-3) |
| weapons club/stone/spear/axe/bone mace/tomahawk | 644–649 | pi0[09] prims, e.g. 644: (12,77,8×10)@(7,4)+(30,92,4×7)@(3,9) | 12×12, 10×8, 13×13, 14×14, 13×14, 12×12 |
| mood angry/sad/neutral/happy/very happy | 655–659 | (77/67/57/47/37, 0, 11×11)@(0,0) | 11×11 / (0,0) |
| gender male / female | 621 / 622 | (18,8,11×11)@(0,0) / (29,0,8×11)@(2,0) | 11×11 / 8×11 |
| arrows down green/yellow | 818 / 819 | (88,58,11×12)@(0,0) / (70,105,11×8)@(0,4)+… | 11×12 / (0,0) |

Cost icons are `629+i` for stock 2/3/4 (wood/stone/bones, DOC); menu weapons
`644+weapon` (0 club … 5 tomahawk, DOC); cursor resource anims 43–46 =
sid 623–626 (§1.3). Whole-strip/panel sprites (VERIFIED composition):
sid 654 = top HUD strip (~176 wide, pi0[11] parchment + icons at
x≈1/52/83/115/147), sid 618 = parchment panel with pseudo-image frame,
619/620 = frame lines, 728–730 = parchment bars (38×9 / 21×10 / 21×14).
Inline text icons: glyph 90–112 → `drawSprite(560 + glyph - 90, x, y)`
(DOC, DATA-SPEC §7; note 579–582 overlap the task-cat range).
Font: pi0[24] glyphs, pi0[25] digit strips — **not** pi0[25+style]/pi0[26]
as the 240-build code arithmetic suggests (DATA-SPEC §3 font trap).
Godot HUD order (main.gd L612): people (gender_male 621), food (berries 641,
red-tinted), wood 624, stone 625, bones 626, then cooked 650 / rice cat07;
selected panel: gender 621/622, mood 655–659 by mood ≥80/55/35/15,
skill icons reuse task-cat/bubble PNGs.

## 8. Portraits

Original: composite sprites **sid 699–727** (29 faces), all pi0[02] prims,
drawn `drawSprite(sid, panelX, panelY)`; content ≈22×25, prim offsets
0..2 px inside that box. VERIFIED sid → main prim rect in pi0[02]
(123×96) @(dx,dy) (some have 1–5 small overlay prims, e.g. hair/mouth):

```
699 (0,36,20x18)@(1,2)    700 (65,74,21x22)@(1,0)   701 (103,0,20x15)@(1,3)
702 (23,54,24x21)@(0,2)   703 (47,54,22x25)@(0,0)   704 (69,54,20x20)@(1,2)
705 (22,75,22x21)@(0,2)   706 (86,72,22x21)@(1,1)   707 (0,20,19x16)@(1,1)
708 (3,24,15x12)@(4,5)    709 (39,0,21x17)@(1,2)    710 (60,0,21x18)@(1,1)
711 (39,17,21x19)@(0,1)   712 (61,18,21x18)@(1,1)   713 (81,0,21x17)@(1,4)
714 (89,54,19x18)@(2,3)   715 (44,79,21x17)@(1,6)   716 (0,75,22x21)@(0,1)
717 (104,15,19x19)@(2,2)  718 (104,34,18x17)@(3,5)  719 (0,0,21x20)@(1,1)
720 (3,2,18x18)@(4,4)     721 (41,36,20x18)@(2,4)   722 (62,36,20x18)@(2,3)
723 (82,17,22x20)@(1,4)   724 (0,54,23x21)@(1,1)    725 (83,37,21x17)@(1,5)
726 (21,0,18x19)@(3,1)    727 (19,19,20x24)@(1,-1)
```

Which sid a given villager gets (gender/age/role mapping) is **UNKNOWN**
from the sources read; safe Java choice: pick deterministically, e.g.
`699 + (villagerId % 29)`, or by gender/age band — labelled substitute.
Godot does not use pi0[02] at all: its portrait is a crop
`Rect2(14,10,22,34)` of the villager's dir-2 frame-0 48×48 PNG, shown in a
46×46 box (main.gd L5004–5009); building portrait = the building PNG.

## 9. How Godot drew it (for parity checks, not to copy blindly)

- Tiles: `tiles_exact/tile_%03d.png` (0..242) at `pos-(22,48)`, nearest
  filter; dirt-category tiles ≤134 are replaced by a hand-drawn orange blob
  over a grass variant, grass/water get colour modulation — not original.
- Buildings: `buildings/<name>_l<level>.png` **stretched** into the footprint
  rect `Rect2(tileX*22, tileY*16, w*22, h*16)` (e.g. hut 49×56 → 44×32),
  y-sorted, with invented sand courtyard/stone ring/campfire. Training
  building reuses gym art; hut reuses `new/long_hut.png` if present.
- Villagers: `villager2/<kind>_d<dir>_f<frame>.png` (48×48) stretched into
  `Rect2(pos-(21,37), 42×42)` (+1.4 px bob on even walk frames), y-sorted,
  hand-drawn shadow/selection ellipse, task icon 9×9 in a drawn cloud at
  `pos+(8,-36)`, cargo/weapon drawn with lines/circles.
- Animals: `animals/<kind>_idle_a_d<block>_f<frame>.png` at natural size,
  `pos-(w/2, h-4)`, block by target x sign (see §5).
- HUD/portrait: §7/§8 above; chunky system font instead of pi0[24].

## 10. Remaining UNKNOWN (do not invent silently)

Child villager pd0 form (§4); portrait sid selection (§8); overlay part
classes 5–8 state mapping and pi9 palette→tribe assignment (§4);
store/kitchen stock-pile `sprite+V` formula (§3); pseudo-image prims
26–29 exact line/rect semantics (§1.1); node stage entry choice for
carcass/bones (§2, INFERRED); small animal av 44–46 use (§5);
`j5/j6` workstation fields and `b3` class-tag meaning (§1.4).

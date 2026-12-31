# Prehistoric Tribes v0.0.20 (176-wide variant) — data parse spec

Private, personal fun/education only. Do not upload original data/assets/code.

Sources: `analysis/{STAGE0,ASSETS-CATALOGUE,MAIN-CODE-MAP,GAME-STRUCTURE,LEVELS}.md`,
`repo/game/assets_local/` (extracted PNGs, `levels/q*.json`, `sprites/*/index.csv`),
and direct Python/hex verification of every file in `original-unzipped/` on
2026-12-31. Labels: **VERIFIED** = re-parsed from the actual bytes here and the
parse ends exactly at EOF / counts match; **DOC** = proven in code-map/STAGE0
from bytecode, not re-derived here; **INFERRED/UNKNOWN** = as labelled.
Where docs conflict, STAGE0 (later, variant-specific) supersedes
GAME-STRUCTURE/LEVELS (which still call level setup and tile meaning UNKNOWN)
and MAIN-CODE-MAP Part 3's 240-build `pd0` lengths.

Variant: `META-INF/MANIFEST.MF` VERIFIED: MIDlet-Version 0.0.20, vendor THQ,
MIDP-2.0/CLDC-1.0, main class `tribes`, Cheat-Support Off, GameLinkEnabled
false. This is the 176-wide build, not the 240×320 build: `pi0` 26 PNGs (240
build's `pi0[03]` absent, indices ≥03 are −1 vs that inventory), `pd0` 61 B
smaller. All sizes below are this build.

## 1. `pd0` (96,929 B) — sprite/animation/tile tables

VERIFIED exact EOF parse:

```
u8 header = 0x0B (11)                      # number of short tables
11 short tables b0..b10: BE signed i16 each, lengths hardcoded in e.class
25 byte  tables j0..j24: signed i8 each,    lengths hardcoded in e.class
(no lengths/offsets stored in file; wrong table lengths misalign everything)
```

| table | len | file offset | table | len | file offset |
|---|---:|---:|---|---:|---:|
| b0 | 119 | 1 | j0 | 119 | 41277 |
| b1 | 1288 | 239 | j1 | 1288 | 41396 |
| b2 | 162 | 2815 | j2 | 1288 | 42684 |
| b3 | 162 | 3139 | j3 | 1288 | 43972 |
| b4 | 2782 | 3463 | j4 | 162 | 45260 |
| b5 | 144 | 9027 | j5 | 162 | 45422 |
| b6 | 1065 | 9315 | j6 | 162 | 45584 |
| b7 | 6903 | 11445 | j7 | 2782 | 45746 |
| b8 | 823 | 25251 | j8 | 2782 | 48528 |
| b9 | 1697 | 26897 | j9 | 144 | 51310 |
| b10 | 5493 | 30291 | j10 | 1065 | 51454 |
| | | | j11 | 1065 | 52519 |
| Σb=20,638 | | | j12–j14 | 6903 ea | 53584 / 60487 / 67390 |
| | | | j15 | 823 | 74293 |
| | | | j16 | 1697 | 75116 |
| | | | j17 | 30 | 76813 |
| | | | j18 / j19 | 5493 ea | 76843 / 82336 |
| | | | j20–j24 | 1820 ea | 87829 / 89649 / 91469 / 93289 / 95109 |

Check: `1 + 2*20638 + 55652 = 96929`. 240-build lengths
(b:119,1291,162,162,2782,144,1069,6903,823,1721,5492; j17=42, j20–24=1810)
give 96,990 and must NOT be used here.

Semantics (DOC, STAGE0 §1 + decoder): tile size 22×16.

- Composite sprite `sid` (<175 for tiles; also entities): start =
  `b9[sid]&0x1FFF`, base kind = `(b9[sid]>>14)&3` (1/2/3 → draw primitive
  1/4/7 first = grass/dirt/water, `pi0[07]` strips x=0/22/44), blocked bit
  `b9[sid]&0x2000`, sub-entry count `j16[sid]&0x3F`, class `(j16[sid]>>6)&3`
  (2 = stone-gather). Sub-entries `i` in `[start, start+count)` of `b10`:
  low 13 bits = primitive id, or recursive sprite if bit 13 set; offset
  `dx = j18[i] + ((b10[i]&0xC000)>>14)<<7`, `dy = j19[i]` (signed bytes).
- Primitive `pid` (0 = draw nothing): image `j20[pid]&0x1F` into `pi0`
  (26–29 = line/rect/fill pseudo-images, DOC), source rect
  `x=j21[pid]&0x7F, y=j22[pid]&0xFF, w=j23[pid]&0xFF, h=j24[pid]&0xFF`.
- Tile ≥175: sprite group `g = tile-180+34` (175–179 → groups 29–33,
  180+ → 34+; max tile in maps 243 → group 97). Group entries
  `i` in `[b0[g], b0[g]+j0[g])`: sprite `b1[i]&0xFFF` at `(j1[i], j2[i])`
  signed; `j3[i]&7` = draw pass (0 ground/terrain, 1 canopy later pass, DOC).
- Other tables (b2–b8, j4–j15, j17) = animation frames/entity sprites/
  distances etc. Exact per-table meaning: only partly mapped (DOC);
  UNKNOWN in detail — port must carry them verbatim and port the `f`/`b`
  indexing code, not reinterpret. `j17` is only 30 B here (42 in 240 build).

Tile meaning (DOC STAGE0, visual+code): 0–2 grass, 3–5 dirt, 6–8 water
(blocked), 9–40 grass/dirt/water edges (29–40 blocked shore), 41–62
cliff/rock/cave (blocked), 63–75 + 115–127 stone piles (class 2, gather
stone), 76–114/128–134 decor (walkable), 135–174 bush/reeds (blocked),
175–179 resource nodes type 1–5 (berry/mushroom/water-plant-or-fish/meat/
bone-or-fish; amounts rec110 = 20,20,20,15,25), 180–231 trees (wood),
232–242 water-edge decor (walkable), 243 one cell in q3 only, purpose
UNKNOWN (treat blocked decor). Blocked-bit ranges: 6–8, 29–75, 115–127,
135–176, 183–215.

## 2. `a` (18,842 B) — game/balance records (note: file `a`, not class `a`)

VERIFIED exact EOF parse:

```
312 records:  [u16 LE length][length bytes]     # blob total 17,638 B, ends @18262
5 groups:     [u16 LE count][count × i16 LE]    # counts 122,121,6,24,12 = 285 values
                                                # offsets 18262,18508,18752,18766,18816; ends 18842
```

Record bytes are signed i8 in game code (values >127 read negative — e.g.
setup profile bytes). Blob offset of record r = Σ lengths of records <r
(loader keeps `short[312]` offsets into the concatenated blob). Trailing
groups are LE (VERIFIED: group0 = 0,101,202,…; group1 = 0,22,44,…;
group2 = 50,50,2000,750,350,50; group3 starts 200,300,1000,…; group4 starts
5000,0,4000,12000,…) — fixed-point/math tables, exact use DOC/UNKNOWN.
(`analysis/stage0/decode_stage0.py:parse_a` reads them BE; that is wrong and
unused — do not copy.)

Key records (VERIFIED lengths/values; meaning DOC unless noted):

| rec | len | content |
|---|---:|---|
| 26–52,53,64,71–73,76 | mostly 112 (tasks); rec42=17, 44=14, 53=625, 64=14, 71/72=29, 73=23, 76=11 | 112 task codes: duration rec38 (mostly 1, 0=untimed, −18=entity-field), progress threshold rec49 (99/100), movement class 39, category 41, priority 43, mood 51, period/chance 50/52, effects 45–47+64, consumption 71–73. Many task meanings still UNKNOWN (~35 codes). Records 221 and 224 are zero-length. |
| 80 | 12 | building worker capacity `[3,7,3,5,5,7,5,6,3,5,3,2]` (INFERRED label) |
| 97 / 98 | 101 ea | villager HP-by-age delta / cap by age 0–100 |
| 102 | 10 | role damage bonus `[1,1,2,3,5,3,0,0,0,0]` |
| 110 | 8 | node amounts `[0,20,20,20,15,25,25,15]` (types 1–7; 6=carcass 25, 7=bones 15) |
| 124 | 10 | throw bonus by skill `[1,1,1,2,2,3,3,4,6,8]` |
| 138 | 624 | buildings 24 rows × 26 cols (types 0–11 + proxies/traps): size rows 4/5, HP 7–9, upgrade cost 10–12, build cost 13–15, mood 21–23 (DOC) |
| 149 | 24 | level sizes as 12 (w,h) pairs — see §5, but loader overrides q0/q5 |
| 150 | 24 | start cursor (x,y) per q: q0 (15,5), q1 (15,5), q2 (8,69), q3 (39,61), q4 (24,86), q5/q6 (10,87), q7 (85,44), q8 (69,71), q9 (87,24), q10 (4,83), q11 (14,44) |
| 180–184 | 3,3,3,3,6 | animal species: HP `[30,50,20]`, aggression `[5,100,0]`, damage `[2,4,0]`, carcass amount `[25,15,15]`, anim `[48,50,52,47,49,51]` |
| 197 | 12 | `ma` RLE table: run lengths `[4,4,2,2,2,2]`, run tiles `[3,0,43,6,3,0]` |
| 202–205 | 12 ea | per-q animal homes / radius / spawn interval / cap per home. q0: 1 home, radius 8, interval 40, cap 2 |
| 206–215,216,217 | 12 ea | enemy waves; rec216 duration `[16,0,50,100,60,60,15,60,60,60,60,60]` (×500 ticks, DOC; q1 0=no limit) |
| 220 | 12 | enemy military count M `[0,9,14,0,16,19,29,25,20,24,21,19]` |
| 222–232, 233–247 | — | enemy role tables, rally/path, AI interval, build order (DOC) |
| 248 | 12 | level q → map piece `[0,0,1,2,3,4,4,5,6,7,8,9]` |
| 249 | 10 | custom level list `[0,2,3,4,5,7,8,9,10,11]` |
| 250–261 | 5×count | level setup, §6 |
| 262 | 12 | setup counts `[10,27,52,35,60,67,60,70,62,65,61,60]` |
| 263 | 264 | starting stock 12 q × 2 tribes × 11, §6 |
| 265 | 60 | animal species mix, 5 per q (q0 `[0,0,0,0,0]`) |
| 273–278 | 12 ea | enemy population/reproduction thresholds, timed stock8/9/10 grants (DOC) |
| 279 | 12 | win/lose flags `[2,3,2,4,3,2,3,3,3,3,3,3]` (bit1 destroy-all-enemy-buildings win, bit2 lose if player building slot 1 destroyed; pop 0 always lose) |
| 280 | 128 | text byte → glyph map (§7) |
| 281–285 | 63,63,6,6,6 | font metrics per style 0–2: glyph x-offsets 281, widths, row heights rec283 `[9,9,10,8,8,8]`, tall-glyph y-fix rec285 `[-2,3,3,3,3,3]` (DOC) |
| 286–302 | — | 21 scripted events (exact actions mostly UNKNOWN) |
| 308 / 309 | 1 / 76 | dialogue chunking: rec308=76, rec309 = 76 chunk boundaries into `d0` |
| 310 / 311 | 142 / 687 | dialogue/script tables (DOC, partly UNKNOWN) |

~150 of 312 records have UNKNOWN meaning (DOC). Port rule: load all records
verbatim as signed bytes + offsets; never drop/reorder.

## 3. `pi0` / `pi8` / `pi9` — PNG packs

VERIFIED format (all three):

```
repeat: [u16 BE length][length bytes = one complete PNG]
end:    0xFF terminator byte
pi0: 26 PNGs, then 8 zero bytes + 0xFF   (tail @47553: 00×8 FF; a 0 length
     prefix must be treated as padding/end, as the original loader does)
pi8: 12 PNGs, then 0xFF @83329
pi9:  6 PNGs, then 0xFF @8596
```

Every PNG VERIFIED: signature + chunks `IHDR(13) gAMA(4) tEXt(25)
PLTE tRNS? IDAT IEND(0)`, single IDAT, all CRCs valid, IHDR bit-depth 8,
colour type 3 (palette), no interlace; `gAMA=0x0000AFC8`,
`tEXt="Software\0Adobe ImageReady"`. `tRNS` absent only in `pi0[07]`
(opaque terrain) and in `l0/l1/l2/icon.png`. PLTE length = 3×colours,
tRNS = 1 alpha byte per palette entry. Standard PNG decoder suffices;
preserve palette alpha (transparent pixels matter).

`pi0` in-game art — header offset / PNG length / size (VERIFIED; content DOC
from ASSETS-CATALOGUE):

```
00 @0     5654  99x121  UI/icon atlas (mood, rings, resource icons)
01 @5656  5336 100x113  buildings/objects atlas
02 @10994 4497 123x96   villager portraits (~25 faces)
03 @15493 1327  61x69   terrain edges (grass/water shoreline)
04 @16822 2860  76x111  villager bodies (headless torsos)
05 @19684 2253  50x87   cliff/rock + cave entrance
06 @21939 3873  52x132  trees/plants
07 @25814 1677  66x48   terrain base: grass|dirt|water strips 22px ea, opaque
08 @27493 1076 105x35   villager heads
09 @28571 2199  34x125  objects/resources (logs, baskets, rocks, fish…)
10 @30772 1092  94x28   rocks/boulders
11 @31866 1412  73x59   parchment UI panel (exact screen UNKNOWN)
12 @33280 1246  28x108  effects/shadows (discs UNKNOWN)
13 @34528 1620  40x100  villager limbs
14 @36150  915  40x46   villager limbs small + eyes/mouth
15 @37067 1282  77x72   clouds
16 @38351  469 176x30   hills silhouette strip
17 @38822 1884 110x34   "PREHISTORIC TRIBES" logo
18 @40708 1046  35x76   resource piles (sticks/stones/bones)
19 @41756  836  57x26   small quadruped frames (species UNKNOWN)
20 @42594  784  37x54   star/sparkle effects
21 @43380  983  50x38   boar frames
22 @44365 1000  84x26   saber-tooth frames
23 @45367  796  38x38   deer frames
24 @46165  904 129x28   bitmap font A–Z 0–9 punctuation (yellow)
25 @47071  480  70x24   digit strips ×3 colours "0123456789-+"
```

`pi9` villager palette variants (VERIFIED offsets/sizes; tribe assignment
UNKNOWN): `00 @0 2814 76x111` bodies variant, `01 @2816 1076 105x35`,
`02 @3894 1076 105x35`, `03 @4972 1070 105x35` heads ×3 palettes,
`04 @6044 1620 40x100`, `05 @7666 928 40x46` limbs darker skin.
Same layouts as `pi0[04/08/13/14]`, different palettes (not duplicates).

`pi8` story art, loaded lazily on demand (DOC; caller in `f`, exact trigger
UNKNOWN): 10 scenes 176×95 (`00 @0 7730`, `01 @7732 8783`, `02 @16517 6051`,
`03 @22570 6669`, `04 @29241 8403`, `05 @37646 7297`, `06 @44945 6346`,
`07 @51293 5208`, `08 @56503 7211`, `09 @63716 8615`), `10 @72333 5073
124x140` victory, `11 @77408 5919 151x110` defeat. Loader pack order is
`pi0, pi9, pi8` (`e` class, DOC); max images per pack `{31,6,12}`, only
index <27 stored.

Extracted copies already exist (VERIFIED against pack offsets):
`repo/game/assets_local/sprites/{pi0,pi8,pi9}/NN.png` + `index.csv`
(offset = header offset above).

Font-index trap (DOC/UNKNOWN): class `c` draws text from `pi0[25+style]`
(styles 0–2) and floating numbers from `pi0[26]`, which matched the 240
build (font at 25). Here font=24, digits=25, and 26/27 do not exist.
Whether the original 176 build rendered text via a different path is
UNKNOWN — a port must remap deliberately (font 24 / digits 25), not copy
the index arithmetic blindly.

## 4. `sa` (26,616 B) — music; `l0/l1/l2`, `icon.png`

`sa` VERIFIED: 5 concatenated Standard MIDI files, no header/index in file;
offsets/lengths hardcoded in `e.g()` (DOC) and each segment verified to
start `MThd`, header length 6, format 1, 480 ppq:

| song | offset | length | tracks |
|---|---:|---:|---:|
| 0 | 0 | 8014 | 6 ("main theme 1-2", dated 2007.12.01 in track text) |
| 1 | 8014 | 6315 | 4 |
| 2 | 14329 | 5648 | 5 |
| 3 | 19977 | 3405 | 3 |
| 4 | 23382 | 3234 | 4 |

Sum = 26,616 = EOF. State→song map `{0,1,2,3,4,4}` for 6 game states
(which state is which UNKNOWN). No SFX. Extracted:
`assets_local/music/sa.mid` + `track1..5.mid`.

`l0` 1,210 B PNG 176×51 THQ Wireless logo; `l1` 1,278 B PNG 144×86 Gear
Games logo; `l2` 17,088 B PNG 176×220 title screen; `icon.png` 828 B PNG
26×26. All VERIFIED single PNGs, palette type 3, no `tRNS`, chunks as §3,
exact EOF. No `l3/l4` (splash sequence never requests them, DOC).
Copies in `assets_local/ui/`.

## 5. `ma` (42,381 B) — maps, RLE

VERIFIED exact decode of all 10 pieces:

```
No header. Piece start offsets hardcoded in e.h():
  [0,2545,6965,10649,15487,22633,27261,31708,35466,39214]
  piece compressed lengths: 2545,4420,3684,4838,7146,4628,4447,3758,3748,3167
Byte stream per piece, row-major tiles:
  byte < 250   -> one literal tile id (0..243 seen; 244..249 never occur)
  byte 250+k   -> run: rec197 lengths [4,4,2,2,2,2][k] copies of
                  rec197 tiles   [3,0,43,6,3,0][k]     (k=0..5)
Decoded piece lengths: [3072,5120,4096,6144,9216,6144,6400,4608,4608,4096]
```

Level q → piece (rec248) and play size. rec149 stores (w,h) per q, but the
loader overrides q0 to 40×32 and q5 width−32 (DOC); the level grid is the
**flat prefix** of the decoded piece reshaped to the narrower width, NOT a
sub-rectangle crop (VERIFIED in `assets_local/levels/q*.json`:
q0 tiles = q1 tiles[:1280], q5 = q6[:6144]):

| q | piece | size | q | piece | size |
|---|---|---|---|---|---|
| 0 | 0 | **40×32** (piece 64×48) | 6 | 4 | 96×96 |
| 1 | 0 | 64×48 | 7 | 5 | 96×64 |
| 2 | 1 | 64×80 | 8 | 6 | 80×80 |
| 3 | 2 | 64×64 | 9 | 7 | 96×48 |
| 4 | 3 | 64×96 | 10 | 8 | 48×96 |
| 5 | 4 | **64×96** (piece 96×96) | 11 | 9 | 64×64 |

Load-time transforms (DOC `f.aN()`): stored base tiles ≤8 get +0..2 random
jitter (0/3/6 → grass/dirt/water variant families; re-encode is therefore
not byte-identical); border cells forced blocked (−126 occupancy);
blocked-bit or tile ≥175 → −126, except q≠3 where class-2 tiles → −125
(stone), tiles 180–231 → −124 (wood), tiles 175–179 register resource node
type tile−174 with rec110 amount; in q3 no node/−124/−125 registration.
Tile 179 shore neighbours 33/34/37/38 marked −127 (fishing spots, DOC).

## 6. Level setup (rec250+q, rec262, rec263) and q0 start

Format (DOC `f.aP()`, VERIFIED against record lengths/values): record
250+q holds **5 parallel signed-byte arrays**, each `n=rec262[q]` long
(`[10,27,52,35,60,67,60,70,62,65,61,60]`), entry i =
`(v0[i], v1[i], x[i], y[i], v4[i])` — column-major, not interleaved.

- `v1 ≥ 0`: building. v0 = tribe (0 player / 1 enemy), v1 = type 0–11
  (armoury, gym, hut, chief's hut, kitchen, range, store, disco, sanctuary,
  pia center, nursery, tower — `0/s` pieces 0–11 VERIFIED), (x,y) tile,
  v4 = level 1–3.
- `v1 = −1`: villager. tribe = `v0&1`, profile = `(v0&0xFF)>>1`, (x,y),
  v4 = age. Profile bits: 0–2 skill tier, 3–4 skill component, 0x20 skill
  bonus, 0x40 starts with random weapon. Gender/HP/skills randomised at
  spawn; all setup villagers adult (age ≥12).
- `v1 = −2`: animal, species fixed 1, v0 = home id, (x,y), v4 ignored.
- `v0 = −1`: skip entry (decoder guard; occurrence UNKNOWN).

Stock rec263 (VERIFIED layout): 12 q × [player 11][enemy 11] signed bytes,
stock indices 0 cooked food, 1 raw food, 2 wood, 3 stones, 4 bones,
5–10 weapons (club/stone/spear/stone axe/bone mace/tomahawk, order
INFERRED from `0/s` 12–17). Player row applied as-is, enemy row ×20, no cap
at init — **except q1 and q6, where stock (and player setup) is skipped**:
campaign progression carries the player's tribe/buildings/stock from
q0→q1 and q5→q6 (same map piece, DOC). Full per-level setup table:
STAGE0 §2; machine-readable: `analysis/stage0/stage0.json:level_setup` and
`assets_local/levels/q*.json:setup`.

### q0 (tutorial, "outside", 40×32) starting setup — VERIFIED from rec250

10 entries: 1 building + 9 player villagers, no enemy, no animals.
Player stock all zero; enemy stock row `[50,100,100,100,100,100,0,100,0,0,0]`
×20 applied but no enemy exists yet. Cursor (15,5), duration rec216=16
(≈8,000 ticks DOC), win flag 2 (scripted), enemy M=0, animal home 1×cap 2.

| entry | kind | tribe/profile | x | y | age/level |
|---|---|---|---:|---:|---:|
| 0 | building type 3 chief's hut | tribe 0 | 6 | 11 | level 1 |
| 1 | villager | profile 1 (skill tier 1) | 4 | 11 | age 35 |
| 2 | villager | profile 0 | 3 | 8 | age 20 |
| 3 | villager | profile 0 | 5 | 9 | age 25 |
| 4 | villager | profile 0 | 5 | 8 | age 17 |
| 5 | villager | profile 0 | 6 | 8 | age 22 |
| 6 | villager | profile 0 | 3 | 9 | age 27 |
| 7 | villager | profile 0 | 4 | 8 | age 17 |
| 8 | villager | profile 0 | 4 | 9 | age 22 |
| 9 | villager | profile 0 | 6 | 9 | age 15 |

Raw parallel arrays: v0=`[0,2,0,0,0,0,0,0,0,0]`, v1=`[3,-1×9]`,
x=`[6,4,3,5,5,6,3,4,4,6]`, y=`[11,11,8,9,8,8,9,8,9,9]`,
v4=`[1,35,20,25,17,22,27,17,22,15]`. Which villager becomes chief, and
genders/skills, are decided at spawn (DOC/UNKNOWN detail).

## 7. Language files `0..4/{d0,s,t}`

VERIFIED: plain byte text, lowercase, pieces separated by `|` (0x7C), no
trailing separator, no newlines except one 0x0A inside each `d0` (a skill
list, piece ~229) and one byte 0x1F per `d0` (version-string placeholder,
in the credits piece). Accented letters are encoded as ASCII substitutes
(`\ ] ^ _ $ \`` etc.) resolved by the glyph map. Piece counts identical in
all 5 languages: `s` 229, `t` 72, `d0` 236.

| folder | language | s | t | d0 |
|---|---|---:|---:|---:|
| 0 | English | 1734 | 2576 | 28921 |
| 1 | Français | 1710 | 2941 | 32196 |
| 2 | Italiano | 1833 | 3227 | 34332 |
| 3 | Deutsch | 1821 | 3086 | 32986 |
| 4 | Español | 1887 | 3095 | 31998 |

Content (DOC, spot-VERIFIED in `0/s`): `s` 0–11 building names, 12–17
weapons, 18–20 traps, 21–78 menu/action names, 79 hard, 80 warning,
81 main menu, 82 pause, 83–92 map names (outside, revenge, escape,
wastelands, a new home, great lake, desert pass, forest belt, slaughter,
plot of land), 93–97 language names, 98–104 score/about/controls/game
play/villagers/tutorial/the end, 105–227 villager names (105 chief,
106 shaman, …), 228 empty (runtime string slot). `t`: 0–11 building
descriptions, then help/messages (win/lose, save warnings, "pass the
tutorial first!"). `d0`: 0–17 opening story, 18–84 tutorial dialogue,
85–212 mission cutscenes, 213–228 spells/upgrades, 229 controls,
230–231 gameplay explanation, 233 credits, 234 score names; which dialogue
belongs to which q is UNKNOWN (chunked via rec308/309, §2).

Text encoding at load (DOC class `c`): each byte → glyph id via rec280
(128-entry map); `|` starts a new piece (offset recorded); byte 31 inserts
the version string (e.g. "0.0.20"). Special glyphs: 126 space, 127 line
break, 90–112 inline icon (width 15), 113–125 number placeholder,
42 followed by 90–111 placeholder-like (exact meaning UNKNOWN).

## 8. Classes `c` and `d` (from MAIN-CODE-MAP Part 3, DOC)

Obfuscated names: same field/method name reused with different types —
distinguish by signature. Neither class owns game state; both read/write
fields of the main class `f`.

### `d` — splash/loading screen (1,360 B, `final class d extends Canvas`)

Fields (2): `byte a` = image index to show (0,1,2; finally 5 = done),
`boolean a` = offscreen buffer created.
Methods (5):

- `d(tribes)` — `byte a=0`, `setFullScreenMode(true)`; argument unused.
- `a()` — lazily creates 264×352 offscreen Image+Graphics in `f` statics;
  if `byte a<4`, fills white rect (11,8,240,321) and draws `/l<byte a>`
  centred at (131,168) anchor HCENTER|VCENTER; `repaint()`. Exceptions
  swallowed. (Coordinates are 240×320-space; 176-wide images centre inside
  it — port must decide scaling, UNKNOWN what original phone showed.)
- `paint(Graphics)` — draws offscreen at (−11,−8).
- `private static b()` — white-rect fill helper (11,8,240,321).
- `keyPressed(int)` — empty.

Driven by `tribes.run()`: image 0, sleep 1000 ms, image 0 again, 2000 ms,
image 1 (`l1`), gc, 2000 ms, image 2 (`l2`), then index 5 + `new f(this)`.

### `c` — text loading + bitmap-font rendering (9,071 B, `final class c`)

Role: loads `s`/`t`/`d0` for the selected language, converts bytes to glyph
ids, lays out wrapped/aligned/floating text, draws it from the `pi0` font
sheet. 52 fields, 12 methods (incl. constructor). Key state: shared `/a`
blob+record offsets; `byte[1674]/short[230]` buffer+offsets for `s`
(229 pieces+1); `byte[37488]/short[310]` shared buffer for `t` (72 pieces)
then `d0` chunks appended after piece 71; type→buffer maps `{s,t/t}`;
`String[]{"/s","/t","/d"}`; 33 text slots (0–12 normal, 13–32 floating)
each with 25 glyph columns/rows (`glyph%30`, `glyph/30`), length, pixel
width, x, y/entity-id, style 0–2; `byte[122]` floating-number queue
(who fills it: `b`/`f`, UNKNOWN here); `short[250]`×2 wrapped-line
start/x; current `d0` chunk id (init −1), requested dialogue id.

Methods:

- `c(f)` — allocate buffers, take `/a` blob/offsets from `f`.
- `a()` — reset floating slots and the 122-value queue.
- `a(int)` — select dialogue: find needed `d0` chunk via rec308/309
  boundaries; reload with `b(2)` if changed.
- `b(int)` — load text file type 0/1/2 from `/{lang}/s|t|d{chunk}`
  (only `d0` exists, so chunk always 0); byte loop: `|` = new piece
  offset, 31 = insert version string, else rec280 glyph map. Type 2
  writes after `t`'s end.
- `a(int,int,int,String,int)` — lay out arbitrary String (written into
  empty `s` piece 228), delegates to next.
- `a(int,int,int,int,int)` — lay out one `s` piece: x, y, align
  (0 left/1 centre/2 right via width×align/2), piece, style; y=−100 takes
  a floating slot; piece 97 also queues two icons (which text: UNKNOWN).
- `a(int,int,int,int,int,int,int)` — up to 3 `s` pieces on one line
  (−1 = skip), then align whole line.
- `a(Graphics)` — draw queued normal slots glyph-by-glyph from
  `pi0[25+style]` (see font-index trap §3); 126 = space; tall glyphs
  (column ≥14) y-adjusted; clears queue.
- `b()` — advance floating numbers (rise, expire at y≥15; dequeue one
  "+N"/"−N" every 3 ticks, style by sign/index, colour meaning INFERRED).
- `a(int,int,int)` — draw floating text above entity id at (x,y) with
  jitter, digits from `pi0[26]` (absent here, §3).
- `b(int,int,int,int,int,int,int)` — word-wrap layout: x,y,w,h,piece,
  align, style; piece ≥71 resolves dialogue chunk via rec309; breaks at
  glyphs 126/127 and punctuation 70/73/78; outputs top y, style, visible
  lines, total lines; align 3 = vertically centred.
- `a(Graphics,int)` — draw wrapped text from scroll line, line height 17;
  glyphs 113–125 replaced by numbers from a `pd0` short table (which
  numbers UNKNOWN) drawn at both x=24 and x=216 (INFERRED two columns);
  90–112 draw icons `f.a(560+glyph−90,…)`; sets scroll-arrow flags.

## 9. Remaining UNKNOWN (port-relevant)

- `pd0` tables b2–b8/j4–j15/j17 exact semantics; entity animation frame
  indexing must be ported from `f`/`b` code, not guessed.
- ~35 of 112 task codes, ~150 of 312 `/a` records, 21 scripted events,
  dialogue→level mapping, placeholder glyphs 113–125 values, `s` piece 97.
- Font/digit image index mismatch (§3); splash 240-space coordinates (§8);
  `pi9` palette→tribe assignment; species names 0/2 (1 = saber-tooth
  INFERRED); node tiles 177/179 exact identity; tile 243; weapon stock
  order 5–10 (INFERRED); exact tick rate (~20/s INFERRED) and gather-cycle
  duration; fog radius/mechanics; `sa` state→song mapping; who loads `pi8`
  and when (in `f`, trigger UNKNOWN).
- Re-encoding maps/`pd0` byte-identically is not required and for maps not
  possible after load jitter; play-identical is the target (DOC).

# Prehistoric Tribes — logic spec for Java reimplementation

Research-only extraction. Sources, in priority order where they conflict:

1. `java-port/DATA-SPEC.md` (2026-12-31, re-parsed from the actual
   v0.0.20 176-wide variant bytes) and `repo/analysis/STAGE0.md`
   (later, variant-specific decode) — supersede older docs on level
   setup, tile/node meaning, stock order and hunting yield.
2. `repo/analysis/{GAME-STRUCTURE,VILLAGERS,LEVELS,ENEMY-AND-CODEMAP}.md`
   (bytecode/data study of the same JAR).
3. `repo/game/scripts/main.gd` + `scripts/modules/*.gd` — the Godot
   remake. It contains (a) numbers its comments attribute to the
   original records/bytecode that the analysis docs do not spell out,
   and (b) PLAN/invented remake numbers. Both are useful for a Java
   port, but they must not be confused.

Labels used on every number/table:

- **VERIFIED** — re-parsed from the variant's bytes in DATA-SPEC, or
  stated PROVEN in STAGE0 with code+data agreeing.
- **PROVEN** — stated PROVEN in GAME-STRUCTURE/VILLAGERS/LEVELS/
  ENEMY-AND-CODEMAP (bytecode or data table).
- **MAIN-GD-ORIGINAL** — only in a `main.gd`/module comment claiming
  an original record/bytecode source (e.g. `rec106`, `b.java:1483`).
  Plausible and specific, but not independently in the analysis docs;
  re-verify against `/a` before treating as ground truth.
- **REMAKE** — Godot remake value (PLAN change or invented tuning).
  Use only if the Java port wants remake behaviour, not original.
- **INFERRED / UNKNOWN** — as labelled; UNKNOWN means no source
  gives the number, so the port must choose and document its own.

Private personal fun/education project only. Do not publish original
data/assets/code (see DATA-SPEC header).

---

## 0. Global constants

| Item | Value | Label |
|---|---|---|
| Tick rate | ~20 ticks/sec (50 ms loop target); all tick→second conversions below use 20/s | PROVEN target, rate INFERRED |
| Level values | `q = 0..11`, only 10 map pieces (q0/q1 share piece 0, q5/q6 share piece 4) | VERIFIED |
| Map max | 96×96 tiles; tile 22×16 px; camera 11×18 tiles, half-tile smooth scroll | PROVEN |
| Villagers per tribe | max 50 (player slots 1–50, enemy 51–100) | PROVEN |
| Buildings per tribe | max 30 (save holds 60 = 2 tribes) | PROVEN |
| Building types | 12 (types 0–11) + 3 traps (20–22) + construction proxies 12–19; types 23–25 UNKNOWN | PROVEN |
| Building max level | 3 | PROVEN |
| Weapons | 6 names (see §2); projectile types only 3 | PROVEN |
| Task codes | 112 (0–111); only 18 and 108 unidentified, probably unused | PROVEN (VILLAGERS) |
| Wild animals alive at once | max 22 (separate struct, not villager slots) | PROVEN |
| Save slots | 3 (`t0` settings/progress, `t1` campaign q<7, `t2` custom q≥7); autosave only at mission end/win | PROVEN |
| Random seed | fixed `Random(1L)` in original | PROVEN |
| Weather/season/day-night | none in original (REMAKE adds 180 s day, 60 s = 1 year, seasons — do not port as original) | PROVEN absence |
| Difficulty | easy/hard; proven effects only on enemy waves/skill/interval (§9) and enemy breeding/population gates (§7) and weapon-stock grant timing (§9) | PROVEN |

### Stock array (per tribe)

Original stock is a 26-short array (one old doc says 25 — CONFLICT);
only indices 0–10 and a few derived ones are identified:

| Index | Meaning | Label |
|---|---|---|
| 0 | cooked food (cook task 54: +1; eat tasks 70/71: −1) | VERIFIED (STAGE0) |
| 1 | raw food (deposit tasks 20/22/23/25) | VERIFIED |
| 2 | wood (deposit 21) — building cost column A | VERIFIED |
| 3 | stones (deposit 24) — building cost column B | VERIFIED |
| 4 | bones (deposit 19) — building cost column C | VERIFIED |
| 5–10 | weapon stock: club, stone, spear, stone axe, bone mace, tomahawk (text order `0/s` 12–17) | INFERRED order; only stock 6 = stone is supported (one UI path derives it as `stock[3]/5`) |
| 11 | population | PROVEN (GAME-STRUCTURE) |
| 14 | building count | PROVEN |
| 16 | living space | PROVEN |
| 18 | breeding cooldown counter (player reset value 750 ticks) | MAIN-GD-ORIGINAL |
| 24 | score | PROVEN index; formula UNKNOWN (§12) |
| cap | 999 claimed by one old doc only; enemy init stock is 1000/2000 with **no cap at init**, and timed grants set 5000 — so no 999 cap on at least enemy stock | CONFLICT / VERIFIED no-init-cap |

Cheat (PROVEN sequence, manifest `Cheat-Support: Off` in this
variant): `8,7,3,9,1` then `7` = first 5 resources +100 (999 cap),
`9` = instant win, `1` = unlock, `3` = prevent unit death (medium
confidence).

---

## 1. Buildings — the 12 types

Type order is `0/s` pieces 0–11 (VERIFIED) and matches setup
records and `decode_stage0.py:BUILDINGS`. Costs are
**wood / stone / bones** = stock[2]/[3]/[4] (VERIFIED via STAGE0;
GAME-STRUCTURE §2.5 left the order UNKNOWN, later resolved).
Size/HP/costs/mood are record 138 (24 rows × 26 cols: size rows 4/5,
HP rows 7–9, upgrade cost rows 10–12, build cost rows 13–15, mood
rows 21–23) — PROVEN. Worker cap is record 80 — values VERIFIED,
label "worker capacity" INFERRED. Inside-slot capacity is record
138 rows 0/1/2 per MAIN-GD-ORIGINAL comment (see note under table).

| # | Building | Size w×h | HP L1/L2/L3 | Build wood/stone/bones | Upgrade wood/stone/bones | Worker cap (rec80) | Inside cap L1/L2/L3 | Mood L1/L2/L3 | Effect |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Armoury | 3×2 | 40/55/70 | 10/5/0 | 20/10/0 | 3 | 1/1/1 | −1/0/+1 | Craft weapons/traps (§2); slot-0 worker = armourer (task 58) |
| 1 | Gym | 5×4 | 70/100/90 | 15/15/0 | 40/30/0 | 7 | 2/4/? | 0/0/0 | Melee training (tasks 61–64); weapon required |
| 2 | Hut | 2×2 | 25/40/90 | 5/10/0 | 15/5/0 | 3 | 4/4/? | 0/+2/0 | Sleep (task 65), procreation (109–111), **living space +4** (cap 50) |
| 3 | Chief's hut | 4×4 | 120/70/90 | 50/50/0 | 30/20/0 | 5 | 2/?/? | 0/0/0 | Chief's home; slot 0 also sleeps (task 65); elder/meeting slots 103/104 INFERRED |
| 4 | Kitchen | 4×3 | 60/80/90 | 10/20/0 | 30/20/0 | 5 | 5/7/? | 0/+2/0 | Cook (slot 0 = cook, task 66→54) and eat (67/68 wait, 70/71 eat) |
| 5 | Range | 6×4 | 70/100/90 | 15/15/0 | 40/30/0 | 7 | 2/4/? | 0/0/0 | Throwing training (task 72, +63/64); weapon required. Marketing "sandpit" is probably this building's old name (INFERRED) — there is no 13th building in code |
| 6 | Store | 3×3 | 50/70/90 | 18/18/0 | 25/20/0 | 5 | 0/0/0 | 0/0/0 | Deposit point for all cargo; weapon pickup tasks 44–50 happen here; store worker task 78 |
| 7 | Disco | 5×4 | 90/110/90 | 10/25/0 | 30/25/0 | 6 | 5/7/? | +2/+3/0 | Mood recovery; slot 0 = DJ (task 86 INFERRED name), guests dance (88–91, 98); DJ raises occupants' mood+tiredness by DJ skill (rate §6) |
| 8 | Sanctuary | 3×3 | 50/60/90 | 10/0/10 | 0/20/10 | 3 | 2/2/? | 0/+1/0 | Slot 0 = shaman (task 57), patient slot 51, treatment 55 (+10 HP), spells 94–97 (§8) |
| 9 | PIA centre | 4×4 | 60/80/90 | 10/15/0 | 30/15/0 | 5 | 2/3/? | 0/0/0 | Scout training (tasks 100–102): sees further, can hide, detects enemy scout/trap/disease ground (text PROVEN, radii UNKNOWN) |
| 10 | Nursery | 4×4 | 40/50/90 | 10/5/0 | 20/10/0 | 3 | 5/?/? | 0/0/0 | Children <11 go to nursery slots 73–75; protects children from animal eating and enemy child-theft (text PROVEN) |
| 11 | Tower | 1×1 | 50/70/90 | 10/10/0 | 10/10/0 | 2 | 2/2/? | 0/+1/0 | Guard slots 81/82; guard throws from inside (tasks 92 villager / 93 building / 106 animal), sees further |

Data oddities to reproduce or consciously fix (PROVEN as written):
L3 HP is 90 for every building except armoury (70) — i.e. gym,
range, disco and chief's hut **lose** max HP going L2→L3; chief's
hut HP goes 120 → 70 → 90. REMAKE fixes this (chief 120/130/140,
disco 90/110/120, merged training 70/100/110) and also **swaps
build/upgrade costs** in its `BUILDINGS` table (e.g. armoury
`cost [20,10,0], up [10,5,0]`) and changes hut to 4×2 "Hut (10)".
For an original-faithful Java port use the table above, not
`main.gd:48-63`.

Inside-cap note (MAIN-GD-ORIGINAL, `main.gd:64-77`): rec138 rows
0/1/2 give armoury 1/1/1, gym 2/4, hut 4/4, chief 2, kitchen 5/7,
range 2/4, store 0, disco 5/7, sanctuary 2/2, PIA 2/3, nursery 5,
tower 2/2, and "L3 row is 0 except armoury" — so L3 inside caps
above are `?`: either the L3 row really is 0 (bug/placeholder) or
the row mapping is off. REMAKE uses L2 value for L3, merges
gym+range+PIA into "training" 6/7/7, and overrides hut/chief home
capacity to 10 (PLAN). Worker cap (rec80) and inside cap are
separate limits; REMAKE assignment cap = `min(worker, inside)`
except store (worker cap, inside 0) and homes (10).

Living space: hut +4, tribe cap 50 (PROVEN). Whether chief's hut
adds living space, and the exact breeding gate on living space vs
population, is UNKNOWN. REMAKE has no living-space stock at all
(home capacity 10 per hut/chief/low-chief house).

### Construction / upgrade / repair / demolish

Original (PROVEN mechanics, exact rates partly UNKNOWN):

- Placing a building creates a construction proxy (types 12–19);
  idle villagers self-recruit (task 77); material-fetch tasks 38–43
  carry wood 5/10, bones 5/10, stone 5/10 to the site; main builder
  task 56, helper 76; cost is paid at completion/progressively
  (task 99 settles construction/upgrade/repair cost from stock).
  Exact build duration / progress-per-tick: UNKNOWN.
- Upgrade and repair eject occupants; upgrade/repair cost is
  progressive (paid in proportion to work). Demolish exists;
  refund UNKNOWN (none found).
- Enemy AI repairs when HP < max/4, upgrades when level is below
  its build-order target, one action per AI tick (§9).

REMAKE numbers (use only for remake parity): new building starts
at 15% HP, `progress += dt * 0.05 * work_rate` per builder (so one
skill-0 builder, work_rate 0.4, takes 50 s; skill 5, rate 1.4,
≈14.3 s); upgrade same 0.05 rate with progressive payment in whole
units, occupants ejected only on completion, HP gains only the
max-HP difference (not refilled); repair `gain = dt * 4 *
work_rate` HP, cost = upgrade cost × damage/(2×maxHP) paid
progressively per HP; demolish no refund; build cost paid in full
up front on placement (differs from original progressive payment).

### Traps (types 20–22, not buildings)

| Trap | Craft cost wood/stone/bones | Damage | Hold |
|---|---|---|---|
| Net | 10/0/0 | 10 | 1.1 s |
| Spring | 10/5/0 | 20 | 1.85 s |
| Pit | 5/10/0 | 30 | 0.9 s |

Costs PROVEN (rec138 cols 20–22). Damage MAIN-GD-ORIGINAL
(rec106 = [10,20,30], single use, own tribe unharmed, animals do
not trigger in original); hold times REMAKE (trap anim frames
22/37/18 at 20 ticks/s). Craft chain tasks 33–35 → 53 → 27 (place).
REMAKE additionally: trigger radius 18 px, mood −10, spring
knockback 36 px, scout skill ≥6 within 150 px reveals/inerts an
enemy trap, pit can cage a tiger (PLAN) — none of these radii are
original-verified.

---

## 2. Weapons — the 6 types

Names/order `0/s` 12–17 (VERIFIED names; stock order INFERRED, §0).
There is **no per-weapon damage/range table in the original data
found so far**: damage comes from skill + a bonus table, range
from a skill formula. The `dmg`/`range`/`power` fields in
`main.gd` `WEAPONS` are REMAKE tuning — listed separately below so
they are not mistaken for original values.

| # | Weapon | Bonus (rec102) | Melee or throwing | Craft cost wood/stone/bones | Armoury level gate | Notes |
|---|---|---|---|---|---|---|
| 0 | Club | 1 | melee | 5/0/0 (task 28) | L1 | |
| 1 | Stone | 1 | throwing | **never crafted** (no task 28–32 entry); stock 6 also derived as stones/5 in one UI path | — | Pickup task 45 |
| 2 | Spear | 2 | throwing | 5/2/0 (task 29) | L1 | Required for fishing (tutorial text PROVEN; exact gate INFERRED) |
| 3 | Stone axe | 3 | melee | 4/4/0 (task 30) | L2 | Enemy timed grant rec277 (§9) |
| 4 | Bone mace | 5 | melee | 5/0/3 (task 31) | L2 | Enemy timed grant rec278 |
| 5 | Tomahawk | 3 | throwing | 4/0/4 (task 32) | L3 | Enemy timed grant rec278 |
| — | Bare hands | 0 (weapon field 9) | melee | — | — | |

- Bonus table rec102 = `[1,1,2,3,5,3,0,0,0,0]` (10 entries):
  GAME-STRUCTURE/DATA-SPEC call it **role** damage bonus,
  VILLAGERS/`main.gd` use the first six as **weapon** bonus in the
  same order. CONFLICT in labelling, same numbers; the port should
  treat entries 0–5 as weapon bonus (that is how the damage
  formulas below use them) and note entries 6–9 are 0 either way.
- Craft chain: tasks 28–32 (per weapon above) → 52 (making) → 26
  (finish, +1 to weapon stock). Trap chain 33–35 → 53 → 27.
  Task 36 is an extra craft chain costing wood 10 + stone 10,
  product UNKNOWN (INFERRED).
- Armoury menu gating MAIN-GD-ORIGINAL (rec143/rec144): L1 items
  [club, spear, net], L2 [club, spear, stone axe, bone mace, net,
  spring], L3 [club, spear, stone axe, bone mace, tomahawk, net,
  spring, pit]. Stone is never on the menu.
- Pickup: tasks 44–49 = take weapon 0–5 from store (old weapon
  returns to stock, PROVEN); task 50 = unarmed villager goes to
  store and self-selects by skill/stock (call-to-arms uses this).
- Throwing weapons add +5 to attack task codes 0–4 → 5–9 (PROVEN).
  Which weapons count as throwing (stone/spear/tomahawk) is
  PROVEN by task behaviour in VILLAGERS/`main.gd` `THROWING`.

### Damage formulas

| Formula | Value | Label |
|---|---|---|
| Melee raw | `rec124[meleeSkill] + weaponBonus`, rec124 = `[1,1,1,2,2,3,3,4,6,8]` for skill 0–9 | MAIN-GD-ORIGINAL (rec124 throw-bonus-by-skill is VERIFIED as a table; GAME-STRUCTURE's older melee formula `(meleeSkill/3 + roleBonus) × (rand(11−defence)+defence)/10` conflicts — see below) |
| Throw raw | `(throwingSkill/3 + weaponBonus) × roll/10`, `roll = rand(defence..10)`, defence 9 stationary / 5 moving | MAIN-GD-ORIGINAL; GAME-STRUCTURE gives the same shape for melee with defence source UNKNOWN |
| Chief aura | ×1.5 damage (and work, §5) if attacker within ±4 tiles of own chief (both axes) | PROVEN |
| Vs building | damage /2 if raw > 1 (VILLAGERS: "half vs building") | PROVEN half; `>1` guard REMAKE |
| Target inside building | ×0.5 | REMAKE (`combat.gd`), not in analysis docs |
| Distance falloff | `dmg /= (floor(distPx / (10×22)) + 1)`; result <1 → 0 | REMAKE (`combat.gd` "distance-class falloff") |
| Throw range | `clamp(3 + meleeSkill/2, 3, 7)` tiles (66–154 px at 22 px/tile); note it keys off **melee** skill even for throwing in `main.gd` | MAIN-GD-ORIGINAL |
| Projectile gravity | 3 classes rec159 = `[25,30,40]`; weapon→class mapping UNKNOWN (REMAKE assigns stone 25, spear 30, tomahawk 40 by feel) | Table VERIFIED, mapping UNKNOWN |
| Projectile flight | original: flight ticks = `dist > g ? dist/g : 1` (g = gravity class), target led by velocity; REMAKE: `clamp(distPx/270, 0.35, 0.95)` s, lead 42 px/s × flight, impact = nearest entity within 26 px of landing point | MAIN-GD-ORIGINAL / REMAKE |
| Attack cooldown | melee 1.1 s, throw 1.4 s, tower guard 1.4 s | REMAKE (original cooldown UNKNOWN) |
| Counter-attack | adult hit while idle/moving retaliates (order flag 4) | PROVEN |

Worked melee examples (raw, before aura/falloff): skill 0 + club =
1+1 = 2; skill 5 + stone axe = 3+3 = 6; skill 9 + bone mace =
8+5 = 13 (×1.5 near chief = 19.5). Throw example: throwing 6 +
spear, stationary target roll 9–10: (2+2)×0.9–1.0 = 3.6–4.0.

REMAKE-only weapon tuning in `main.gd` `WEAPONS` (do not port as
original): club dmg 3 range 14 power 2; stone dmg 2 range 90
power 3 cost 0/5/0; spear dmg 5 range 60 power 4; stone axe dmg 6
range 14 power 5; bone mace dmg 7 range 14 power 6; tomahawk
dmg 6 range 70 power 7. (Plus PLAN weapons bow/shield/bone
knife/sling/torch/bamboo spear, out of scope here.) The remake's
actual combat code does not use `dmg`/`range` — it uses the
formulas above; `power` is display only.

### Training / skills

- 2 combat skills (melee, throwing) + 7 civilian (labour/building,
  armourer, cook, DJ, shaman, guard, scout — names INFERRED, work
  PROVEN). No role field: role = state (weapon in hand = warrior;
  slot-0 worker of kitchen/armoury/disco/sanctuary = cook/
  armourer/DJ/shaman; chief = pointer `a[0][17]`).
- Caps (PROVEN): civilian 10, combat 5 (7 if training building
  upgraded), scout 10. Training requires a weapon in hand.
  Gym = melee, range = throwing, PIA = scout, sanctuary = spell;
  gym/range/PIA also raise max HP and speed/sight (amounts partly
  UNKNOWN).
- REMAKE training numbers (MAIN-GD-ORIGINAL claims): +1 skill per
  completed cycle at 100% chance, cycle timer 4.0/work_rate,
  max HP +5 per cycle (cap 5) or +10 (cap ≥7), scout cap 5→10.
  Civilian skill gain by working: original UNKNOWN; REMAKE rolls
  per completed cycle — gather labour 15% cap 10; cook 5% (L1,
  cap 6) / 7% (L2+, cap 10); DJ 15%/20% cap 6/10; armourer
  30/40/50% by armoury level cap 5/7/10. Generic gain rule
  MAIN-GD-ORIGINAL: `rand(100) < chance and skill < cap → +1`,
  rolled per completed work cycle.
- Spawn skills: some skills start higher (random, PROVEN); setup
  profile bits §11. REMAKE: each skill `tier−1 + rand(0..2)`
  clamped 0–10, bonus bit adds +2 to one random skill.

---

## 3. Villager body: age, HP, speed

| Item | Value | Label |
|---|---|---|
| Fields | position + pixel offset, age, gender (0 M / 1 F), HP/max HP, task 0–111, mood/hunger/tiredness 0–99, weapon 0–5 (9 = bare), cargo type+amount+capacity, hut id, order flag (0 autonomous, 2/3 player order, 4 counter-attack), 9 skills, disease counter+flags | PROVEN |
| Adulthood | age 12; below 12 cannot work (nursery slots <11) | PROVEN |
| Newborn age | 2 years | PROVEN |
| Ageing rate | player villager +1 year per 125 ticks (≈6.25 s… see note), enemy per 50 ticks in GAME-STRUCTURE; VILLAGERS recomputes with counter mechanism: child ~12.5 s/year, player ~25 s/year, enemy ~40 s/year at 20 ticks/s | CONFLICT — VILLAGERS §10 explicitly corrects the earlier rate; use VILLAGERS, flag uncertainty |
| Max HP by age | rec97 yearly delta + `rand − 2`, clamped by rec98 cap (cap 99 to age ~49, then falls; age 100 cap 0 = death of old age) | PROVEN shape; exact rec97/98 per-age values not transcribed in sources |
| REMAKE age bands | delta by age ≤12:+3, ≤19:+2, ≤29:+1, ≤39:0, ≤55:−1, ≤60:−2, ≤70:−3, ≤75:−4, ≤79:−5, ≤82:−6, ≤85:−7, ≤88:−8, ≤91:−9, ≤94:−10, ≤96:−11, ≤98:−12, ≤100:−20; plus `rand(0..4)−2`, females step 1 toward 0; cap anchors (49,99) (60,88) (70,72) (80,52) (90,28) (99,1) (100,0) linearly interpolated; spawn HP = max HP = 60+age, mood 75, hunger 80, tired 80 | REMAKE transcription of rec97/98 shape (MAIN-GD-ORIGINAL bands) |
| HP regen | REMAKE: +1 HP per 128 ticks (6.4 s) if not diseased/starving/exhausted | REMAKE (original regen UNKNOWN) |
| Move speed | REMAKE 42 px/s villager (≈1.9 tiles/s horizontally); original speed field exists, value UNKNOWN | REMAKE |
| Pathfinding | Original is **not** A*: 3 straight-line variants, then wall-following, max 80 steps; same-tribe villagers swap places; player villagers cannot path through fog-unseen tiles. REMAKE uses A* (8-dir, no corner cutting, 9000-node budget) | PROVEN original / REMAKE |
| Chief death | all tribe mood −25 (REMAKE: adults only), player must manually select new chief (no auto-succession in original) | PROVEN |

Death causes (PROVEN): combat, animal attack, starvation/
exhaustion (−1 HP per decay step at meter 0, §4), disease
(−1 HP per step, §8), old age (100). Dying inside a building
ejects the corpse.

---

## 4. Needs: hunger, tiredness, mood

Meters 0–99. Hunger/tiredness **drain** (99 = full/rested);
at 0 the villager does not die instantly — each further decay
step costs −1 HP (PROVEN).

### Drain periods (ticks per −1)

Per-task exact values live in rec50 (hunger period) / rec52
(tiredness period), 127 = no drain (PROVEN semantics). The
analysis docs only pin the extremes; `needs.gd` groups tasks as
follows (REMAKE grouping of MAIN-GD-ORIGINAL values — the only
concrete table available):

| Task group | Hunger period | Tired period | At 20 ticks/s |
|---|---|---|---|
| Fight/hunt/flee/carry | 35 | 45 | −1 hunger / 1.75 s |
| Train/scout | 50 | 70 | |
| Gather/build/default work | 65 | 90 | −1 hunger / 3.25 s |
| Disco/shop/pray/heal/craft/herd/guard | 80 | 120 | |
| Cook | 120 | 90 | |
| Idle/move/story/bath/wedding/funeral/quarrel | 100 | 120 | −1 hunger / 5 s |
| Sleep/eat | 127 (none) | 127 (none) | |

PROVEN anchors: fighting drains fastest (35 ticks), normal work
65, idle 100, sleep does not drain; **enemy drains 5× slower**
(both meters). REMAKE applies drain continuously
(`dt×20/period`, enemy ÷5) and HP loss at meter 0 at the same
rate — original is discrete −1 HP per decay step.

### Decision priority and thresholds (PROVEN, VILLAGERS §3)

Per tick, in order: body accounting (drain, ageing, mood, hut
search, disease spread) → player order (needs do not interrupt
an order) → autonomous needs → return to remembered previous
work → idle wander/chat (1% chat chance)/flower picking.

| Rule | Threshold |
|---|---|
| Player order refused | mood < 10 ("leave me alone, tyrant! i'm depressed"); running order can cancel mid-way; call-to-arms/formation breaks refusal |
| Pairing | checked before sleep/eat (§7) |
| Sleep | tiredness ≤ 20 (≤ 50 if mood ≤ 5) → own hut (task 65), else sleep on spot (79), then alert/formation stand (80 INFERRED) |
| Eat | hunger ≤ 20 (≤ 50 if mood ≤ 5) → kitchen; no kitchen = warning thought ("starvation" warning) |
| Disco | mood ≤ 30 → disco; no disco and mood ≤ 5 → quit work, go idle |
| Treatment | HP < 2/3 max, or diseased → sanctuary |
| Idle | task 69 idle/return home; 87 dismiss/flee; 105 player-held |

REMAKE narrows this: needs interrupt only non-protected tasks
(protected: eat/sleep/fight/flee/hunt/carry) and never a player
order; disco only from idle; quit only if no disco exists;
eat retry blocked 20 s after a no-food failure.

### Mood accounting (every 32 ticks = 1.6 s, PROVEN shape)

`mood += taskMood(rec51) + buildingMood(rec138 rows 21–23, §1)
−1 if hunger low −1 if tiredness low − homeless penalty`

- Task mood rec51 range −3..+6: attack −3, most work −1,
  idle/sleep +3 (VILLAGERS also lists sleep task 65 as mood +5 and
  mating +5 — CONFLICT between the +3 summary and +5 task note;
  `needs.gd` uses fight/hunt −3, sleep +5, idle/disco +3, most
  else −1).
- REMAKE `mood_delta`: task delta + building bonus, −1 if
  hunger <20, −1 if tired <20, −3 more if homeless adult and
  delta negative, +1 on q0/q1 ("early level"), +1 for enemy;
  applied continuously scaled by dt/1.6, clamped 0–99. The
  homeless/early/enemy terms are MAIN-GD-ORIGINAL claims, not in
  the analysis docs.
- Chief death: −25 all tribe (PROVEN, §3). Love potion: mood = 99
  (PROVEN, §8).

---

## 5. Work rate and gathering

### Work rate

Original: progress threshold rec49 = 99/100 per cycle (PROVEN);
skill raises progress speed (PROVEN); exact ticks-per-cycle
UNKNOWN (STAGE0 §4.5). Task duration rec38 mostly 1, 0 = untimed
state, −18 = entity-field duration (tasks 5–9/92/93/106).

REMAKE work rate (`villager_ai.gd`, MAIN-GD-ORIGINAL shape):
`rate = (skill + base)/5`, base 4 for cook/heal, else 2;
×1.5 civilian work within ±4 tiles of chief (PROVEN aura),
×1.25 near low chief (PLAN), ×1.15 pride (PLAN). Task timer
accumulates `dt × rate` against per-task thresholds (§6 table).

### Gather tasks, nodes, yields (VERIFIED/PROVEN)

| Gather task | Source | Deposit task | Stock |
|---|---|---|---|
| 10 | Food nodes type 1–3 (tiles 175 berry, 176 mushroom, 177 water-plant/fish INFERRED) | 20 | 1 raw food |
| 11 | Trees tiles 180–231 (occupancy −124) | 21 | 2 wood |
| 12 | Carcass node type 6 (from dead animal, §10) | 22 | 1 raw food |
| 13 | Fish/bone pile tile 179, node type 5 (shore neighbours marked −127 fishing spots); fishing INFERRED, spear required per tutorial | 23 | 1 raw food |
| 14 | Stone piles tiles 63–75, 115–127 (class 2, occupancy −125) | 24 | 3 stones |
| 15 | Meat pile tile 178, node type 4 | 25 | 1 raw food |
| 16 | Bones node type 7 (decayed carcass) | 19 | 4 bones |
| 2 | Special resource node work (INFERRED), chains to 12 | — | — |
| 60 | Hunt/food-search fallback when no node found (INFERRED) | — | — |

- Yield per completed cycle (VERIFIED, STAGE0): node amount −1
  (wood/stone terrain has no node to deplete in original),
  **cargo += labourSkill(field 69) + 2**, player ×3/2 if within
  4 tiles of chief; cargo capacity 2–3, so normally one cycle
  per trip; then deposit at store/home and loop back automatically.
  REMAKE caps cargo at 3 (`min(3, skill+2)`, chief aura
  `round(×1.5)` then cap 3) — so skill ≥1 already fills cargo.
- Node amounts rec110 = `[0,20,20,20,15,25,25,15]` for types
  0–7 (VERIFIED): type1 berry 20, type2 mushroom 20, type3 20,
  type4 meat 15, type5 25, type6 carcass by species (§10),
  type7 bones 15. Node stage sprite by amount fraction
  rec85 `[2,4,7,10]/10`.
- Regeneration: node types 1–5 **+1 per 512 ticks** (25.6 s) up
  to cap (one type excepted in VILLAGERS — "one type decreases";
  STAGE0 pins decrease to type 6 carcass). Carcass type 6
  **−1 per 128 ticks** (6.4 s), no regen; at 0 becomes bones
  type 7 amount 15; bones node neither decays nor regens,
  removed at 0 (VERIFIED).
- In q3 (escape) no node/wood/stone registration happens at load
  — all tiles ≥175 stay blocked (VERIFIED).
- REMAKE deviations: gather cycle timer 2.2/rate (skill 0:
  5.5 s, skill 5: ≈1.57 s, skill 10: ≈0.92 s, before travel);
  tree/rock wears out after 4 cycles and becomes grass (original:
  terrain never depletes); berry tile 175 yields "fruit" stock
  instead of raw food; fish/bones deposit to separate fish/bones
  stocks; no store = cargo held, task cancelled.

Total carcass value example (VERIFIED maths): species 0 carcass
25 cycles × (skill+2) cargo, e.g. skill-1 gatherer deposits
3/cycle ≈ 75 raw food if harvested before 128-tick decay, then
bones 15 cycles × (skill+2).

---

## 6. Cook, eat, sleep, disco (cycle numbers)

Original task structure (PROVEN): kitchen slot 0 = cook (66);
cook with raw food in hand runs task 54, **+1 cooked food
(stock 0) per cycle**; without, task 37 fetches raw food.
Eaters wait in slots 67/68, eat seated tasks 70/71, stock −1.
Whether cooking consumes raw food, and how much hunger eating
restores / sleep restores tiredness: **UNKNOWN** in analysis docs.

REMAKE concrete numbers (only source; label REMAKE):

| Activity | Cycle | Effect |
|---|---|---|
| Cook | timer 3.0/rate, rate=(cookSkill+4)/5 (skill 0: 3.75 s, skill 5: ≈1.67 s); only slot-0 cook produces (helpers assist) | Recipe 0 plain: −1 rice, else −2 raw food, else −1 milk → +1 cooked. Recipe 1 meat-rice: −1 rice −1 meat. Recipe 2 fish-rice: −1 rice −1 fish. Recipe 3 jungle fruit: −1 fruit, else −1 raw food. No ingredients = no output. (Rice/milk/fruit are PLAN stocks; original raw consumption UNKNOWN) |
| Eat | timer 2.5/rate (labour rate); kitchen seats = inside cap 5 (L1) / 7 (L2+), full kitchen = wait | −1 cooked → hunger = 95; else −1 raw food → hunger = 75; else −1 fruit → hunger = 70; mood +5. No food: mood −5, eat-retry blocked 20 s |
| Sleep | continuous until tired ≥ 98 | tired +14/s, mood +2/s (plus §4 mood accounting; no hunger/tired drain while sleeping). Hut full (REMAKE cap 10) = sleep outside |
| Disco | timer 6.0/rate | mood +dt×(5+(djSkill+2)/2), tired +dt×(djSkill+2)/4 (DJ skill effect PROVEN in shape: "mood+tiredness up by DJ skill"); PLAN alcohol: −1 alcohol once, mood +10, tired −10 |
| Train | timer 4.0/rate | §2 |
| Craft weapon | timer 5.0/rate; only armourer produces if one exists | pay craft cost (§2), +1 weapon stock |
| Build/upgrade | progress 0.05×rate/s | §1 |
| Repair | 4×rate HP/s | §1 |
| Trap set / bridge | timer 3.0/rate / 4.0/rate | bridge is PLAN |
| Guard scan | reposition every 8.0/rate; tower throw cooldown 1.4 s, scan radius 150 px (animal 130 px) | scout skill >3 hides beyond 70 px (MAIN-GD-ORIGINAL) |
| Heal (shaman) | +2 HP per (46−3×shamanSkill) ticks passive; treatment task 55 +10 HP | MAIN-GD-ORIGINAL passive / PROVEN +10 |

After eat/sleep the villager returns to the remembered previous
task (PROVEN).

---

## 7. Breeding / population

Original (PROVEN unless noted):

- Pairing: opposite-sex pair, **both mood ≥ 75**, free hut;
  sequence tasks 109 (female to hut) / 110 (male) / 111 (inside
  hut mating); hut birth counter fills → child born **age 2**;
  task 17 newborn, 107 child-carry (enemy child clicked → carried
  home, joins carrier's tribe).
- Tribe cooldown: player **750 ticks** (37.5 s) between pairings
  (stock[18] counter). Enemy cooldown rec273 (easy) / rec274
  (hard) × 50 ticks per q — table in §9.
- Enemy population gate for breeding rec275 (easy) / rec276
  (hard) per q — table in §9. Player gate is the 50 cap /
  living space (§1).
- Max 10 simultaneous pairs and 60% success per attempt:
  MAIN-GD-ORIGINAL (`main.gd` breeding comment). Hut counter
  threshold ("counter full") exact value UNKNOWN.
- Love potion (spell 96) forces pairing: mood 99 + sent to pair.
- Who initiates enemy pairing, and any enemy stock subsidy:
  UNKNOWN (but enemy stock is huge, §11, and wave shortfalls
  spawn soldiers, §9).
- Children: cannot work <12; nursery (§1) protects from animal
  eating ("animals have eaten a child!") and enemy theft;
  wild animal can eat a child, enemy can steal a child
  (text PROVEN, rates UNKNOWN).

REMAKE/PLAN differences: marriage required (church, age ≥14,
mother 14–44), pregnancy 0.8 year = 48 s at 60 s/year, breeding
attempt roll `rand < dt×0.01` per eligible mother per frame
check, hut-inside ≤1 before pairing, baby-magic spell obeys the
same rules. None of marriage/pregnancy exists in the original.

---

## 8. Disease, healing, spells

Original (PROVEN):

- Diseased adult spreads to adults in adjacent **3×3 tiles**;
  inside a building, the whole building is exposed. Disease
  costs −1 HP per step (period MAIN-GD-ORIGINAL: −1 HP per
  32 ticks). Children do not spread/catch in REMAKE rule
  (age ≥12 both sides) — analysis docs say "adults" for spread.
- Spread mechanics MAIN-GD-ORIGINAL: every 8 ticks (0.4 s) a
  diseased adult adds **+8** to each exposed adult's disease
  counter; counter **≥30** infects; counter decays when
  unexposed (REMAKE: −2/s); defence-spell protection blocks
  infection. So continuous exposure infects in 4 spread steps
  ≈ 1.6 s.
- Treatment: HP < 2/3 or diseased → sanctuary (§4); shaman
  treatment task 55 **+10 HP**; passive sanctuary heal +2 HP per
  (46−3×shamanSkill) ticks (MAIN-GD-ORIGINAL); cured villagers
  keep protection for a while (duration: defence spell 120 ticks
  = 6 s MAIN-GD-ORIGINAL).
- Four spells (PROVEN, tasks 94–97): **94 healing** +10 HP;
  **95 defence** cures disease + protection flag; **96 love
  potion** mood 99 + pairing; **97 disease** spreads disease at
  enemy location. Spell cost/cooldown/range in original: UNKNOWN.
  REMAKE: each spell −1 medicine (PLAN stock), radii heal/defence
  80 px, love 60 px, disease 70 px; PLAN spells fire (building
  fire 8 s, −3 HP/s), crop curse, baby magic, tree disease are
  not original.
- REMAKE disease types (PLAN, not original): red (goes to
  sanctuary), cholera (after 45 s fish dead 600 s = 10 years),
  tree (after 90 s becomes a tree tile, removed as villager);
  random outbreak every ≥90 s with 5% per 6 s event roll.
  Original has one disease flag/counter only.

---

## 9. Enemy AI, waves, M counts

Enemy is a full AI tribe (PROVEN): builds/upgrades/repairs,
assigns workers, trains military, waves, steals children; its
villagers have hunger/sleep/mood/disease/birth with 5× slower
need drain and faster child growth.

### Per-level enemy numbers (VERIFIED/PROVEN)

`M` = rec220 military/role-table count (rec222+q assignments:
who works where, home, weapon — separate from setup villagers
§11). Wave base/max easy; **hard: base+1 and max+1**, skill cap
higher, wave interval shorter only q≤6. Skill cap = wave attacker
skill cap easy/hard. Duration rec216 ×500 ticks. AI tick =
REMAKE seconds from rec241×10 ticks (MAIN-GD-ORIGINAL approx).

| q | Name | M | Wave base/max (easy) | Skill cap easy/hard | Duration ticks (rec216) | Enemy AI tick (s, REMAKE) | Scripted events |
|---|---|---|---|---|---|---|---|
| 0 | outside (tutorial) | 0 | 2/4, gate 3 (rec217) | 0/2 | 8,000 (16) | 50 | 3 |
| 1 | outside | 9 | 2/4 | 1/3 | 0 = no limit | 50 | 5 |
| 2 | revenge | 14 | 2/5 | 2/6 | 25,000 (50) | 35 | 3 |
| 3 | escape (no enemy) | 0 | 0/0 | 0/0 | 50,000 (100) | 5 | 6 |
| 4 | wastelands | 16 | 3/6 | 4/5 | 30,000 (60) | 30 | 1 |
| 5 | a new home | 19 | 3/7 | 5/7 | 30,000 (60) | 25 | 1 |
| 6 | a new home | 29 | 3/7 | 6/9 | 7,500 (15) | 25 | 2 |
| 7 | the end / great lake | 25 | 3/7 | 5/8 | 30,000 (60) | 25 | 0 |
| 8 | desert pass | 20 | 3/7 | 5/8 | 30,000 (60) | 25 | — |
| 9 | forest belt | 24 | 3/7 | 4/7 | 30,000 (60) | 25 | — |
| 10 | slaughter | 21 | 3/7 | 6/8 | 30,000 (60) | 25 | — |
| 11 | plot of land | 19 | 3/7 | 6/9 | 30,000 (60) | 25 | — |

q0 note: enemy does not build in tutorial; small wave comes
through a gate (rec217 gate value 3, PROVEN). q3 has setup enemy
villagers/buildings (§11) but M=0 and no waves — "enemy-less"
for wave/AI purposes.

### Wave mechanics (PROVEN formulas, some constants UNKNOWN)

- Wave size parameter `x = clamp(base + tick/growth/1000, 0, max)`
  — per-level growth divisor UNKNOWN. Attackers sent =
  **`x/2 + rand(x+1)`** (integer; REMAKE minimum 1). Example
  x=7: 3 + rand(0..7) = 3–10 attackers.
- Timing: `aQ = (interval − reduction×difficulty) × 100`, next
  wave at `tick + aQ/4 + rand(aQ×3/2)`; interval/reduction values
  UNKNOWN (records 206–215). Waypoint re-path every 150 ticks;
  wave follows fixed waypoints (rec233–240 rally/path), final leg
  attacks. No retreat logic found (INFERRED absent).
- Attacker selection: adults with weapon, combat skill at least
  **cap/2**; non-role-table villagers are military (train in
  gym/range to cap, else rally). If attackers are short, **new
  soldiers spawn at the rally point** (PROVEN hidden subsidy).
  Player entering enemy territory → military chases (PROVEN).
  Raid may carry off a child (task 107); nursery children safe.
- REMAKE wave tuning (not original): first wave timer 210 s,
  then interval `aQ/4 + rand×1.5aQ` with invented aQ = 200 s
  (hard q≤6: 150 s), `x = clamp(base + elapsed/240 s, base, max)`,
  no waves before year 40 (2400 s, PLAN rule; q3 capture-defend
  exempt, waves every 75 s sized 4+waves_survived, survive 10),
  attackers age ≥14, exclude chief/cook/father/shaman, skills
  clamped down to cap, spawn age-25 soldiers if short, wave
  declared over when no attacker remains in fight task (300 s
  timeout), target = weakest player base (REMAKE scoring:
  guards within 220 px ×10 + building HP ×0.05). Original target
  selection is waypoint-fixed, not weakest-base.

### Enemy village AI (PROVEN)

- Build order per level from data (rec243–247) at fixed
  positions; one action per AI tick: repair if HP < max/4, else
  upgrade if below target level, else next build-order building.
  REMAKE order head MAIN-GD-ORIGINAL: store, gym, range, kitchen,
  armoury, tower, tower, … (gym/range/PIA merged to training).
- Role table rec220–232 binds M workers to jobs/homes/weapons;
  rest are military (§9 waves).
- Timed weapon-stock grants (MAIN-GD-ORIGINAL, rec277/278):
  at tick `rec×1000/(1+3×difficulty)` enemy stock8 (stone axe)
  set to 5000, later stock9+stock10 (bone mace + tomahawk) set
  to 5000; 255 = never. Hard (d=1) is 4× earlier.

| q | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| rec277 (axe) | 255 | 255 | 20 | 255 | 15 | 15 | 10 | 15 | 15 | 15 | 15 | 15 |
| rec278 (mace+tomahawk) | 255 | 255 | 255 | 255 | 30 | 25 | 25 | 30 | 30 | 30 | 30 | 30 |
| rec273 breed cooldown easy (×50 ticks) | 0 | 40 | 35 | 0 | 30 | 25 | 20 | 25 | 25 | 25 | 25 | 20 |
| rec274 breed cooldown hard (×50 ticks) | 0 | 15 | 10 | 0 | 18 | 15 | 10 | 18 | 18 | 18 | 20 | 18 |
| rec275 pop gate easy | 0 | 15 | 20 | 0 | 25 | 30 | 40 | 35 | 35 | 35 | 35 | 35 |
| rec276 pop gate hard | 0 | 20 | 30 | 0 | 30 | 35 | 45 | 40 | 40 | 40 | 40 | 40 |

Example: q6 easy axe grant at 10,000 ticks (500 s), hard at
2,500 ticks; q6 enemy breeding cooldown easy 20×50 = 1000 ticks
(50 s), hard 10×50 = 500 ticks; population gate 40 easy / 45 hard.
Player breeding cooldown 750 ticks for comparison (§7).

Fog of war: visibility bitmask exists (INFERRED mechanics),
unexplored = black (video PROVEN); tower/scout see further
(text PROVEN); radius/explored-memory UNKNOWN. REMAKE radii
(in 4×-scaled tiles): villager 24, scout 24+scoutSkill, building
30, tower 40, explored permanent.

---

## 10. Animals

3 species in original data (VERIFIED records 180–184); names
UNKNOWN except species 1 INFERRED saber-tooth (aggression 100,
q3's 14 placed animals). Deer/boar/small-animal sprite sheets
exist (`pi0[19/21/23]`); only deer and saber sprites traced.

| Species | HP rec180 | Aggression rec181 | Damage rec182 | Carcass amount rec183 | Anim rec184 | Behaviour |
|---|---|---|---|---|---|---|
| 0 | 30 | 5 | 2 | 25 | 48/47 | Mildly dangerous; counter-attacks when hit |
| 1 | 50 | 100 | 4 (bite 2–4) | 15 | 50/49 | Most dangerous (saber-tooth INFERRED); counter-attacks |
| 2 | 20 | 0 | 0 | 15 | 52/51 | Passive; flees when hit, never initiates attack |

- Spawn: per-level animal homes (rec202 count, rec203 radius,
  rec204 spawn interval, rec205 cap per home), species mix
  rec265 (5 weights per q). Timer spawns at home points, not
  from map tiles. Cap 22 alive total (§0).
- Behaviour (PROVEN): wander/graze around home within radius;
  target villager/building within 6 tiles; drop target beyond
  5 tiles (as written in VILLAGERS — note 6 acquire / 5 leash);
  path max 5 steps; bite adjacent for species damage (species 1:
  2–4 HP); can damage buildings; killing a child gives
  "animals have eaten a child!" warning.
- Hunting (VERIFIED, STAGE0 §3): click animal → hunter task
  (ranged vs animal = task 106). Death creates **carcass node
  type 6** amount rec183 — no direct stock credit. Gather with
  task 12 → raw food; carcass decays −1/128 ticks → bones node
  type 7 amount 15 → task 16 → bones (§5). Matches tutorial
  "hunting gives food and bones".
- REMAKE mapping/tuning: species 2→deer (HP20 dmg0 speed 34,
  flee 52), species 0→boar (HP30 dmg2 speed 30), species 1→tiger
  (HP50 dmg4 speed 34); bite cooldown 1.0 s, bite
  `rand(dmg/2..dmg)`, prey scan 120 px (190 at night), flee if
  hunter within 105 px with hunt/fight task; carcass meat
  25 for deer/cow/buffalo else 15 (note: original species 2
  carcass is 15, remake deer gives 25 — deviation); leather
  yield 2 cow/buffalo/goat else 1 (PLAN); respawn check every
  10 s up to homes×cap. Cow/buffalo/goat livestock is PLAN.

### Animal homes per level (VERIFIED from level JSON/records)

| q | Homes rec202 | Radius rec203 | Interval rec204 | Cap/home rec205 | Mix rec265 (5 weights) | Placed at start |
|---|---|---|---|---|---|---|
| 0 | 1 | 8 | 40 | 2 | [0,0,0,0,0] | 0 |
| 1 | 1 | 8 | 40 | 3 | [2,2,0,0,1] | 0 |
| 2 | 3 | 8 | 35 | 3 | [2,2,1,0,1] | 0 |
| 3 | 0 | 1 | 100 | 0 | [0,0,0,0,0] | **14 species 1** (home 0: ten around (21–26,2–6); home 1 (8,16); home 2 (12,2); home 3 (38,26); home 4 (17,7)) |
| 4 | 2 | 5 | 25 | 6 | [2,2,1,1,0] | 0 |
| 5 | 2 | 4 | 35 | 3 | [1,1,1,2,0] | 0 |
| 6 | 2 | 4 | 30 | 3 | [1,1,1,2,0] | 0 |
| 7 | 2 | 7 | 30 | 3 | [1,1,1,1,0] | 0 |
| 8 | 2 | 6 | 30 | 3 | [1,1,1,1,0] | 0 |
| 9 | 2 | 5 | 30 | 3 | [1,1,1,1,0] | 0 |
| 10 | 2 | 5 | 30 | 3 | [1,1,1,1,0] | 0 |
| 11 | 1 | 4 | 40 | 3 | [1,1,1,1,0] | 0 |

Interval units (ticks vs seconds) and mix-weight→species mapping:
UNKNOWN in sources; REMAKE treats mix as weights over
[deer, boar, tiger, saber, small] and respawns on a 10 s timer.

---

## 11. Levels: win/lose, starting setup, stock

### Win/lose flags (VERIFIED rec279 = `[2,3,2,4,3,2,3,3,3,3,3,3]`)

- Bit 1 (value 2... as documented: flag bit1) = win when all
  enemy buildings destroyed — only q1, q4, q6 have flag 3 with
  this bit in campaign; q7–q11 flag 3 as well (DATA-SPEC table)
  but GAME-STRUCTURE lists their win as UNKNOWN — CONFLICT:
  rec279 says q7–q11 = 3, older docs had not decoded them.
  Trust rec279 bytes, flag the doc conflict.
- Bit 2 = lose if player building **slot 1** destroyed — all
  levels except q3 (flag 4 = lose-bit only, no destroy-win);
  which building is slot 1: UNKNOWN (REMAKE substitutes chief's
  hut, labelled invented).
- Population 0 = always lose (PROVEN).
- q0/q2/q3/q5 win comes from scripted events (21 total, records
  286–302; exact actions mostly UNKNOWN; q3 has a chief-alive
  check, q2/q4 have timers — PROVEN). Verdict delivered ~40 ticks
  after condition (PROVEN; REMAKE 2.0 s).
- Duration (§9 table) expiry effect: UNKNOWN in sources (timer
  exists; q1 unlimited).
- Progression (PROVEN): win q<5 → q+1; win q6 → q7; **win q5
  does not advance** (bytecode anomaly — original bug or
  menu-unlock path UNKNOWN); lose at q1/q6 → one step back,
  otherwise same-level retry. Custom list
  `[0,2,3,4,5,7,8,9,10,11]` (rec249 VERIFIED; q1/q6 not in
  custom); custom q0 prompts tutorial; campaign locked until
  tutorial passed ("pass the tutorial first!").
- REMAKE objectives (substitutes, labelled): q0 build store+
  kitchen+hut; q3 capture enemy land then survive 10 waves
  (exactly 10 player villagers enforced); q11 peaceful: pop ≥20
  + church+kitchen+byre, enemy removed; all other levels
  destroy-all-enemy-buildings. Lose: pop 0, or chief's hut
  destroyed if present at start (except q3/q11).

| q | Name (piece name) | Map size (piece) | Blocked % | Win flag | Win type | Lose |
|---|---|---|---|---|---|---|
| 0 | outside | 40×32 forced (piece 0, 64×48, flat prefix) | 46% | 2 | scripted (tutorial) | slot-1 / pop 0 |
| 1 | outside | 64×48 (piece 0) | 41% | 3 | destroy all enemy buildings | slot-1 / pop 0 |
| 2 | revenge | 64×80 (piece 1) | 45% | 2 | scripted + timer | slot-1 / pop 0 |
| 3 | escape | 64×64 (piece 2) | 56% | 4 | scripted (chief-alive check) | pop 0 only |
| 4 | wastelands | 64×96 (piece 3) | 37% | 3 | destroy all | slot-1 / pop 0 |
| 5 | a new home | 64×96 width−32 forced (piece 4, 96×96 prefix) | 33% | 2 | scripted; win-advance anomaly | slot-1 / pop 0 |
| 6 | a new home | 96×96 (piece 4) | 35% | 3 | destroy all | slot-1 / pop 0 |
| 7 | the end (great lake) | 96×64 (piece 5) | 35% | 3 | destroy-all per rec279 / UNKNOWN per older docs | slot-1 / pop 0 |
| 8 | desert pass | 80×80 (piece 6) | 29% | 3 | same conflict | slot-1 / pop 0 |
| 9 | forest belt | 96×48 (piece 7) | 32% | 3 | same conflict | slot-1 / pop 0 |
| 10 | slaughter | 48×96 (piece 8) | 38% | 3 | same conflict | slot-1 / pop 0 |
| 11 | plot of land | 64×64 (piece 9) | 43% | 3 | same conflict | slot-1 / pop 0 |

Map load transforms (VERIFIED/DOC): base tiles ≤8 get +0..2
random jitter (grass/dirt/water families 0/3/6); border forced
blocked; blocked-bit or tile ≥175 → occupancy −126, except
class-2 stone → −125, trees 180–231 → −124, tiles 175–179
register nodes type tile−174; q3 registers none of these.
Tile bands: 0–2 grass, 3–5 dirt, 6–8 water blocked, 9–40 edges
(29–40 blocked shore), 41–62 cliff/rock/cave blocked, 63–75 +
115–127 stone piles, 76–114/128–134 decor walkable, 135–174
bush/reeds blocked, 175–179 nodes, 180–231 trees, 232–242
water-edge decor walkable, 243 one cell in q3 (treat blocked).

### Setup format (VERIFIED, rec250+q / rec262 / rec263)

Record 250+q = **5 parallel signed-byte arrays**, each
`n = rec262[q]` long, `rec262 = [10,27,52,35,60,67,60,70,62,65,61,60]`;
entry i = `(v0[i], v1[i], x[i], y[i], v4[i])` column-major:

- `v1 ≥ 0`: building — v0 = tribe (0 player / 1 enemy),
  v1 = type 0–11 (§1), (x,y) tile, v4 = level 1–3.
- `v1 = −1`: villager — tribe = `v0&1`, profile = `(v0&0xFF)>>1`,
  (x,y), v4 = age (all setup villagers adult ≥12). Profile bits:
  0–2 skill tier, 3–4 skill component, 0x20 skill bonus,
  0x40 starts with random weapon. Enemy profile += difficulty.
  Gender/HP/skills randomised at spawn.
- `v1 = −2`: animal — species fixed 1, v0 = home id, (x,y),
  v4 ignored.
- `v0 = −1`: skip entry (decoder guard; occurrence UNKNOWN).

Stock rec263: 12 q × [player 11][enemy 11] signed bytes, indices
§0. Player row applied as-is; **enemy row ×20, no cap at init**.
**q1 and q6 skip stock (and player setup)**: campaign carryover
keeps the player's tribe/buildings/stock from q0→q1 and q5→q6
(same map piece). Start cursor rec150: q0/q1 (15,5), q2 (8,69),
q3 (39,61), q4 (24,86), q5/q6 (10,87), q7 (85,44), q8 (69,71),
q9 (87,24), q10 (4,83), q11 (14,44).

### Starting setup per level (VERIFIED counts/stock)

Stock arrays are `[cooked, raw, wood, stone, bones, club, stone,
spear, axe, mace, tomahawk]` (weapon order INFERRED §0).
"huge" enemy stock = `[1000,2000,2000,2000,2000,2000,0,2000,0,0,0]`
(raw `[50,100,100,100,100,100,0,100,0,0,0]` ×20).

| q | Entries | Player villagers / buildings | Enemy villagers / buildings | Animals | Player stock applied | Enemy stock applied |
|---|---|---|---|---|---|---|
| 0 | 10 | 9 / 1 chief hut L1 at (6,11) | 0 / 0 | 0 | all 0 | huge (no enemy yet) |
| 1 | 27 | carryover from q0 | 13 / 14 | 0 | skipped (raw row `[0,40,30,30,0,0,0,0,0,0,0]` unapplied) | skipped (raw `[0,50,50,50,127,10,0,10,0,0,0]` unapplied) |
| 2 | 52 | 11 / 7 (chief hut, store, armoury, kitchen, 3 huts) | 16 / 18 | 0 | `[0,30,20,20,0,2,0,2,0,0,0]` | huge |
| 3 | 35 | 3 / 0 | 13 / 5 (4 huts + tower) | 14 species 1 | all 0 | all 0 |
| 4 | 60 | 12 / 1 chief hut | 20 / 27 | 0 | all 0 | huge |
| 5 | 67 | 13 / 5 (chief hut, store, 3 huts) | 25 / 24 | 0 | all 0 | huge |
| 6 | 60 | carryover from q5 | 33 / 27 | 0 | skipped (raw all 0) | skipped (raw = huge/20) |
| 7 | 70 | 13 / 2 chief hut+store | 29 / 26 | 0 | `[0,10,20,10,5,0,0,0,0,0,0]` | huge |
| 8 | 62 | 11 / 2 | 24 / 25 | 0 | same as q7 | huge |
| 9 | 65 | 11 / 2 | 28 / 24 | 0 | same | huge |
| 10 | 61 | 11 / 2 | 25 / 23 | 0 | same | huge |
| 11 | 60 | 11 / 2 | 24 / 23 | 0 | same | huge |

Enemy villages q4–q11 are full villages (store, 2 gyms, 2 ranges,
armoury L3, kitchen, sanctuary, PIA, disco, nursery, 3–7 towers,
8 huts, mostly L2); q6 enemy: 3 gyms/ranges, 2 armouries L3,
2 kitchens, 5 towers, no chief hut/nursery. Villager profiles:
q0 mostly 0 (one tier-1); q3 player 66/66/82, enemy 64–66
(weapon bit set); q4/q5 player 96–99 (weapon+bonus); later enemy
mostly profile 3 (q11: 2). Exact coordinates/ages/profiles:
`analysis/stage0/stage0.json:level_setup` /
`game/assets_local/levels/q*.json:setup` (local only).

q0 detail (VERIFIED): chief hut L1 (6,11); 9 villagers ages
35,20,25,17,22,27,17,22,15 at (4,11),(3,8),(5,9),(5,8),(6,8),
(3,9),(4,8),(4,9),(6,9); raw arrays v0=`[0,2,0,0,0,0,0,0,0,0]`,
v1=`[3,−1×9]`, x=`[6,4,3,5,5,6,3,4,4,6]`, y=`[11,11,8,9,8,8,9,8,9,9]`,
v4=`[1,35,20,25,17,22,27,17,22,15]`. Which villager becomes
chief, genders, skills: decided at spawn (detail UNKNOWN).

REMAKE standalone-entry fallbacks (not original): q1/q6 entered
directly use player raw stock row + huge enemy stock and a
12-villager fallback village if no carryover save; q3 topped up
to exactly 10 player villagers; q11 enemy deleted. REMAKE themed
maps start stock: cooked 20, raw 60, wood 120, stone 80, bones
20, rice 20, fruit 20, fish 10, meat 10, medicine 5, club 3,
spear 2.

---

## 12. Score

Original: score lives at stock[24] (PROVEN index); score screen
names exist (`d0` piece 234, DATA-SPEC); **formula UNKNOWN** —
no source gives weights. Do not invent silently; either decode
`b.ak()`/score code or adopt the remake formula labelled as such.

REMAKE formula (`main.gd` `_show_end`, counters per tribe:
built = buildings completed, razed = enemy buildings destroyed
by that tribe, killed = enemy villagers killed by that tribe):

```
resources = rawFood + wood + stone + bones      (cooked/weapons excluded)
total     = population×10 + built×25 + razed×50 + killed×20 + resources
```

Displayed as player | enemy columns: POPULATION, BUILDINGS
BUILT, BUILDINGS RAZED, ENEMIES KILLED, RESOURCES, TOTAL SCORE
(video SCORE parchment layout, weights REMAKE).

---

## 13. Open unknowns the Java port must decide (not guess silently)

1. Exact per-task rec50/rec52 drain, rec51 mood, rec38 duration,
   rec49 threshold ticks-per-cycle for gather/cook/craft/build —
   tables exist in `/a`; decode or adopt §4–§6 REMAKE values.
2. Cooking raw-food consumption and hunger restored per meal;
   tiredness restored per sleep (REMAKE §6 values available).
3. Rec97/rec98 exact per-age HP delta/cap (REMAKE bands §3).
4. Weapon→gravity-class mapping (rec159 [25,30,40]); defence
   source in throw formula; melee formula conflict (§2).
5. Rec102 bonus = role vs weapon labelling (§2).
6. Building L3 inside caps (rec138 row 2 = 0 except armoury);
   chief-hut living space; demolish refund.
7. Wave growth divisor, interval/reduction constants
   (rec206–215); scripted events 21 actions; dialogue→level map;
   duration-expiry effect; building slot-1 identity (lose flag).
8. Fog radius/memory; scout/tower sight radii; animal interval
   units and mix→species mapping; species 0/2 names; node
   177/179 exact identity (implement as raw-food nodes 20/25,
   tasks 10/13, per STAGE0 design-around).
9. Score formula (stock[24]); stock cap (999 claim vs 2000/5000
   enemy values); ageing-rate conflict (§3).
10. Enemy pairing initiator and any stock subsidy beyond huge
    init stock + rally soldier spawn.

## 14. Source map for implementers

- Buildings/costs/mood/worker: GAME-STRUCTURE §2.5, DATA-SPEC §2
  (rec80/138), `analysis/buildings-data.md`; inside caps and
  armoury menu/trap damage only in `main.gd:64-103` comments.
- Needs/thresholds/decision order: VILLAGERS §3,
  `modules/needs.gd`, `modules/task_priority.gd`.
- Gather/nodes/carcass: STAGE0 §1/§3, DATA-SPEC §1/§2 (rec110),
  `modules/gathering.gd`.
- Cook/eat/sleep/disco/train/craft cycles: `main.gd`
  `_villager_task` (REMAKE), task structure VILLAGERS §2.5/§2.10.
- Breeding/disease/spells: VILLAGERS §5/§2.8, `main.gd`
  `_update_villagers`/`_update_disease`/`_cast_spell`,
  `modules/enemy.gd` (rec273–276).
- Enemy/waves/M: GAME-STRUCTURE §1/§2.7, ENEMY-AND-CODEMAP §1,
  DATA-SPEC §2 (rec206–220, 273–279), `main.gd:104-152` tables.
- Animals: VILLAGERS §8, STAGE0 §3, DATA-SPEC §2 (rec180–184,
  202–205, 265), `modules/animals.gd`.
- Levels/setup/stock/win-lose: STAGE0 §2, DATA-SPEC §5/§6,
  GAME-STRUCTURE §1, LEVELS §1 (design proposals in LEVELS §2–§5
  are **not** original logic and are excluded above except where
  `main.gd` implemented them as REMAKE).
- Score: GAME-STRUCTURE §2.6 (stock[24]), `main.gd` `_show_end`.

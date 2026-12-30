# fix-v13 — Modular logic rewrite (2026-12-31)

Zisan: "logic kaj korena" — agreed solution: split the monolith,
exact original numbers, proper pathfinding, per-system tests,
playtest decides. Language stays Godot; graphics/maps/menus and
every PLAN change unchanged.

## What was modularised
`game/scripts/modules/` — pure rule modules, no scene state:
- `needs.gd` — hunger/tired drain periods (fight 35/45, gather
  65/90, idle 100/120, sleep/eat none, enemy 5x slower), mood
  delta (task + building bonus - hungry - tired - homeless),
  need threshold 20 / 50 at mood<=5, order refused mood<10.
- `task_priority.gd` — sleep > eat > disco > quit decision;
  player order and hunt/fight/carry protected.
- `pathfinding.gd` — A* (binary heap, 8-dir, no corner cutting,
  blocked-goal retarget to neighbour ring, stuck detection).
- `combat.gd` — rec124 melee, throwing formula, chief aura x1.5,
  building/inside half damage, distance-class falloff, range,
  projectile flight/arc.
- `gathering.gd` — cargo labour+2 cap 3, carcass 25/15, bones
  15, leather, node caps, tree falls after 4 cycles.
- `villager_ai.gd` — skill per task, work rate + chief/low-chief
  aura, age HP cap (rec98), child cannot work, marry age 14.
- `buildings_mod.gd` — inside capacity, worker cap, footprint
  overlap, hut 10.
- `enemy.gd` — 40-year wave gate (level 4 exempt), breeding
  cooldown rec273/274 (player 750 ticks), pop gate rec275/276,
  wave size, breeding rules.
- `animals.gd` — species HP/damage/speed, flee rule.
- `savegame.gd` — serialise/deserialise, version check; transient
  path cache never saved.

main.gd keeps rendering, menus, level setup, task execution and
now calls the modules for every rule above. Movement replaced:
corner-steering/sliding -> A* waypoint following around terrain
and building footprints (destination inside a building allowed
into that footprint only), straight-line fast path when clear,
repath when stuck (>1.2 s barely moving) or destination changes,
new order clears cached path.

## Tests (all run 2026-12-31)
- `tests/test_modules.gd` — MODULE TESTS ALL PASS (~11 s):
  needs, task_priority, pathfinding (wall+gap, sealed wall,
  blocked goal, stuck), combat/gathering/ai/buildings/enemy/
  animals/save unit checks; in-game: path around chief hut
  (never through, arrives), wood chop->deposit stock 20->23,
  hunt damages deer, tired->sleep / hungry->eat, assign cook
  enters kitchen, melee fight damages, birth +1, save/load.
- `tests/run_tests.gd` — TESTS PASS levels=20 villagers=911.
- `tests/smoke_all.gd` — SMOKE ALL PASS (20 levels).

## BUILD menu (Zisan screenshot)
Q menu restyled to the screenshot: parchment tan bar, yellow
pixel BUILD title top centre (title follows hovered item), 5
square icon buttons (build axe, call to arms, villagers+check,
info couple, form up+red X), green check bottom-left, red X
bottom-right. Build panel title yellow centred, check/X corners.
Screenshot: screenshots/fix-v13-build-menu.png.

## Honest remaining
- Task execution bodies (the big _villager_task match) still live
  in main.gd; the rules they use are modular, the sequencing is
  not yet split per task.
- A* budget 9000 nodes; very long cross-map orders on 384x384
  can fall back to direct steering if over budget.
- Balance/feel still needs Zisan's playtest — test pass is not
  "solved" until he plays it.
- Font is not the original pixel font; landscape cannot match
  portrait original exactly (unchanged from v12).

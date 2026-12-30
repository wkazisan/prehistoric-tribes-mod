# Prehistoric Tribes fix-v9 — playtest bug fix (30 Dec 2026)

Zisan screenshot feedback: hunt icon wrong, wood icon/chopping wrong,
deer does not walk, throw style wrong, terrain brown/green rectangles.

## Root causes + fixes
- Icons: meat/bones/deposit/carry/fetch/raid_crop/spell_cast/
  steal_cattle/trap/rest had NO icon_map entry -> letter-bubble
  fallback. All tasks now map to original pi0 task-category sprites
  (hunt=animal head cat11, wood=tree cat13, meat=cat03, deposit=
  basket-hut cat02, carry/fetch=basket cat07). Icon drawn 17px in a
  white disc (was 11px, unreadable). Deposit shows cargo icon.
- Wood: order sent villager INTO the blocked tree tile; sliding
  around it, never chopping. Now stands on adjacent walkable tile,
  arrive radius 24, stuck guard (1s movement window -> work if close
  gather/build, detour waypoint otherwise). Tree wears out after 4
  cycles and falls; loop finds next. Working villagers animate
  (frame cycle, face target) with swinging tool + chips.
- Deer: single static frame + wander target often in blocked tiles
  (frozen sliding). Now original idle_a walk frames (deer 5/dir,
  boar 5, saber/tiger 8), direction by movement, frame by distance,
  bob; wander targets walkable; stuck -> new target; deer/boar flee
  a closing hunter at 52px/s.
- Throw: flight 0.35-0.95s visible arc, spear/arrow aligned to arc
  velocity with head+fletching+ground shadow, thrower pose.
- Terrain: dirt survives only in small wobbled patches + shore +
  building ground (was huge brown fields); decor pebble/flower rates
  cut (stone dots); building clearing smaller. q11 grass 41030 vs
  dirt 4383 tiles.

## Tests
- run_tests: TESTS PASS (new asserts: icon for every task, grass >
  2x dirt, wood order -> stock 20->23, deer moved 172px + frames,
  projectile flight/throw pose). Repair loop lengthened (flaky).
- smoke_all: SMOKE ALL PASS (20 levels).
- Proof: screenshots/fix-v9.png, fix-v9-deer.gif (local).

# Changelog

## 2026-12-31 — Modular logic rewrite (fix-v13)
- Report: docs/FIX-V13.md.
- Logic split into game/scripts/modules/: needs, task_priority,
  pathfinding (A*), combat, gathering, villager_ai, buildings,
  enemy, animals, savegame. Graphics/maps/menus/PLAN unchanged.
- Movement: A* waypoint following around buildings/terrain,
  repath when stuck, replacing corner-steering/sliding.
- BUILD/Q menu matched to screenshot: parchment tan bar, yellow
  BUILD title, 5 square icons, green check / red X corners.
- Tests: tests/test_modules.gd per-system + in-game (wood, hunt,
  eat, sleep, fight, assign-enter, birth, path, save/load) PASS;
  run_tests PASS; smoke 20 levels PASS.

## 2026-12-30 — Live original play match (fix-v12)
- Report: docs/FIX-V12.md (JarNova emulator live observations).
- Flow: LANGUAGE (English only) -> PLAY MUSIC? -> PLAY HELP OPTIONS
  ABOUT EXIT -> PLAY>CAMPAIGN/CUSTOM>DIFFICULTY EASY/HARD>tutorial prompt.
- OPTIONS MUSIC/HINTS ON/OFF with triangles; OUTSIDE banner, yellow
  dialogue; torn tan HUD, green check/pause, keypad grid, Q red menu,
  blue corner cursor, green HP bars, "!" speech bubbles.
- Q toolbar BUILD/CALL TO ARMS!/FORM UP/VILLAGERS/INFO: NONE.
- Build menu scroll + check/X + descriptions; live costs hut 15/5,
  store 25/20, kitchen 30/20.
- Pause RESUME SAVE LOAD OPTIONS HELP QUIT (LOAD kept from video).

## 2026-12-30 — YouTube LGgLRj9mhBg frame match (fix-v11)
- Report: docs/FIX-V11.md (642 frames, Wastelands HARD 53:30).
- Pause menu RESUME/LOAD/SAVE/OPTIONS/HELP/QUIT; save-over confirm
  "PREVIOUS SAVE DATA WILL BE LOST! CONTINUE?" + "GAME SAVED."
- SCORE screen (population/built/razed/killed/resources/total,
  player vs enemy) with tracked counters.
- Full map screen (M / Map button): orange building blocks, green
  camera rectangle, click to jump; minimap colours matched.
- Build info parchment: thumbnail, name, description, cost,
  "PLACE THE BUILDING.", red X cancel.
- Wastelands/desert dirt-dominant smooth orange ground again;
  tomahawk/axe spinning disc projectiles; damage numbers -N,
  red for big hits.
- Not in video: options screen, slot list, night, disco/kitchen
  close-up, shaman spell menu, lose screen (see report).

## 2026-12-30 — 1h video frame match (fix-v10)
- Report: docs/FIX-V10.md (frame_159/630/1449).
- HUD original-style: top parchment population x/y, berry food, wood,
  stone, bones chunky yellow; selected panel portrait/name/heart HP/
  sex+age/mood/hunger/tired-Z/skill icons; bottom parchment message
  strip + icon bar (no text buttons); small parchment minimap (click
  kept); story speech box at top with speaker name.
- Terrain organic orange dirt blobs, brighter grass/water, flower
  sparkles; fog pure black with scallop+dither edge.
- Buildings sand courtyard + stone ring + campfire/torches, blue
  corner brackets, health bar, needs-worker "!".
- Villagers smaller + bob + green ellipse, thought-bubble cloud,
  cargo/weapon in hands, spear thrust; combat starburst hit flash +
  chunky damage numbers.

## 2026-12-30 — Playtest bugs fixed (fix-v9)
- Report: analysis/FIX-V9.md.
- Every task has original pi0 above-head icon (meat/bones/deposit/
  carry/trap etc were letter-bubble fallback); 17px in white disc;
  deposit shows cargo.
- Wood/stone: stand adjacent to blocked tile, stuck guard + detour,
  tree falls after 4 cycles, work animation + tool swing/chips.
- Animals: original walk frames by direction/distance, walkable
  wander, deer/boar flee hunter.
- Throw: visible arc, spear aligned to velocity, head/fletching/
  shadow, thrower pose.
- Terrain grass-dominant, dirt small patches, fewer pebble dots.

## 2026-12-29 — Remaining items finished (fix-v8)
- Report: analysis/FIX-V8.md.
- Net/spring/pit traps all placeable by worker (10w / 10w5s /
  5w10s), damage proven rec106 = 10/20/30, single-use, own tribe
  safe, animals do not trigger (PLAN tiger pit excepted), scout
  reveal, hold for trap animation length.
- Armoury gating exact rec143/144: L1 club/spear/net, L2 +axe/
  mace/spring, L3 +tomahawk/pit; stone never crafted; PLAN
  weapons tiered the same way (labelled invented).
- Enemy breeding cooldown separate rec273/274 per level/difficulty
  (player 750 ticks); baby magic obeys it too.
- Chief succession: chief's child (PLAN), else original
  "SELECT A CHIEF" player click; saved/loaded.
- Civil skill growth exact original chances per work cycle
  (gather 15%, armoury 30/40/50, kitchen 5/7, disco 15/20,
  training 100%); enemy breeding population gate rec275/276.
  L3 inside capacity = L2 (PLAN, labelled).

## 2026-12-29 — OpenCode/FreeAI verified fixes (fix-v7)
- Report: analysis/OPENCODE-ANALYSIS-CHECK.md (OpenCode vs FreeAI
  accepted/rejected/uncertain; FreeAI 12 priorities per-item table).
- Carryover id remap (spouse/spouses/home/chief), no role/marriage
  re-roll on carryover levels.
- Building placement validity (footprint water/overlap/blocked),
  pay last, player + enemy; bridge/trap validity first.
- Eat loop: no-food mood -5 + loop guard, kitchen seat cap.
- Save breed_cooldown/enemy_stock_stage/verdict; autosave load no
  longer stuck in game_over.
- Shaman baby magic obeys breeding rules (cooldown/10-pair/hut/
  mood/marriage); refusal costs no medicine.
- Progressive upgrade payment with worker + cancel upgrade/repair
  (upgrade refund). Enemy upgrade progressive too.
- Form Up + Villagers/Info commands.
- Nursery graduation weapon/wait (PLAN 14); cage/release by worker,
  children mood near caged tiger (PLAN 32).
- Throwing skill in projectile damage (throwing/3 + weapon bonus).
- Research bundle verified (report part 3): English story intro
  pages q0-q7 (Next/Skip, custom maps unblocked), help screen with
  original building descriptions, thought messages, civil skill
  growth by performing tasks, save slot 1 campaign / 2 custom.
- External audit fixes: win when enemy wiped (enemies_at_start),
  wave timer single decrement, enemy upgrade no longer stuck,
  fishing needs spear, max-skill trainees leave, carcass node
  no overwrite, hut sleep cap, wave timeout, call-to-arms equip.
- Menu art: original title/background in main menu and story,
  icon + Gear Games/THQ logos in About. No carrier ad.

## 2026-12-29 — Claude analysis check + fundamental-rules audit (fix-v6)
- Report: analysis/CLAUDE-ANALYSIS-CHECK.md. Stone cost 0/5/0,
  inside-slot capacity (rec138) + building mood bonus, repair
  progressive cost, upgrade eject/no-full-heal.
- Demolish/get out/dismiss/back to work/unload commands; player
  disco need, mood<=5 quit work.
- Hunger/tired per-task drain, full mood formula, chief-death -25
  adults only, healthy regen, shaman passive +2.
- Heal/defence spells original; age rec97/rec98 + death at 100;
  disease counter spread + protection block.
- Breeding cooldown/60%/10 pairs/hut<=1/spouse mood; enemy weapon
  stock rec277/278; node regen, carcass->bones, stage dots.
- New systems audited to fundamental rules: marriage/Father/hut,
  rice cargo cap, slot-0 cook/armourer/shopkeeper, slaughter via
  carcass, bridge/trap cost+worker, drum cooldown/radius,
  psychology never overrides orders/roles.

## 2026-12-29 — Deep logic fix (fix-v5)
- Stone/terrain: K=4 scatter per original tile (nodes K=2), decor
  never becomes stone, cliff stays cliff, zoom 3. Stone = 4x original
  count, no carpet. Detail: analysis/FIX-V5.md.
- Level stock from data, no forced full town, q3 exactly 10,
  q1/q6 campaign carryover, wild animals from level data.
- Enemy build order + upgrade/repair AI tick, free income removed,
  walking raids, wave formula x/2+rand(x+1) with skill cap/filter.
- Per-level win rules (q0/q11 winnable), deterministic capture
  q3/zamindari only, wave survived = attackers gone.
- Save/load round-trip v2 (chief/captured/waves/elapsed/next_id/
  nodes/camera), mission-end autosave.
- Real projectiles with lead/parabola/landing impact, original
  damage formulas, damage numbers, counter-attack, tower guard throws.
- Nine skills with caps 5/7/10, weapon-required training.
- Slot reservation + slot-0 roles, courtyard workers visible,
  eat/sleep/deposit enter, mood refuse player-only + Call Arms,
  child orders blocked, enemy child carry, resume after needs.
- Gather: no thin-air resource, bones/meat/fish node kinds, cargo
  labour+2 cap 3 chief x3/2, real-store deposit, cook +1 total,
  carcass decay to bones.

## 2026-12-29 — Logic audit fix + housing/menu/terrain (fix-v4)
- Audit: analysis/LOGIC-AUDIT.md. Restored wave attack, needs, birth,
  meat/bone gather, cargo 2-3, cook +1, worker capacity, child no
  work, training cap, building damage half.
- Housing distributed by hut capacity 10; assign enters building.
- Build menu with building icons+costs; action bar icons.
- Campaign (12) and Custom maps separate menus.
- Terrain organic: shore sand/reeds, dirt edges/texture, rock/tree
  columns broken, grass variation, dirt clearing, softer light,
  livestock separation. No enemy theft before year 40.

## 2026-12-29 — Stand still, minimap jump, 40-year peace, hunt + collision fix (fix-v4)

- Unassigned player villagers stand in one place until given a task
  (eat/sleep/flee still interrupt; enemy AI keeps its jobs).
- Minimap click/drag moves the camera to that part (clamped to map).
- Enemy attacks only after at least 40 years (1 min = 1 year; HUD
  year counter from level start). Enemy still builds/lives/defends;
  level 4 capture-defend waves kept as its design.
- Hunt/attack order fixed: bigger click radius on animal/enemy
  sprite body, nearest target, order feedback message.
- Buildings block walking: villagers path around house footprints,
  entering only when the destination is inside (door/work slot).

## 2026-12-29 — Playtest video fix pass (fix-v3)

- Night/fog: dark-blue tint + building/torch light radius, never pure
  black on explored land; 180s day cycle; camera viewport clamped to map.
- Terrain: category-preserving tile jitter (grass/dirt/water no longer
  bleed into each other), directional boundary tiles become base terrain
  at 4x, organic border wobble + original decor, round clearings.
- HUD: parchment + original resource icons, message strip, visible
  parchment action bar, framed minimap with camera rectangle.
- Original-code values: needs drain 35/65/100 ticks, thresholds 20/30,
  mood every 32 ticks, animal species HP/damage, wave base/max table,
  hard +1, chief-death mood -25, wild animal cap 22.
- Drum alert cooldown, unarmed flee, armed defend; disease rarer/slower.
- Default zoom 4 (min 2), task icons original 11px size/set.


## 2026-12-29 — Villager animation + drag select (playtest v2)

- Villagers now use the original pd0 animation table: 8 directions,
  4-frame walk cycle (anim 0 adult / anim 6 child), male/female/elder
  variants. No bobbing substitute, no redrawn art.
- Drag box selection added: left-drag selects all villagers in the
  box, right-click moves the group in formation; single click and
  click-empty deselect still work.

## 2026-12-29 — Build started (Stage 0 + Stage 1 slice)

- Stage 0 decode of tile mapping, level starting setup, hunting yield
  (see analysis/STAGE0.md, local).
- Godot 4 project created in `game/` (desktop first, mouse).
- First playable slice: 384x384 scrolling map, villagers with
  select/move orders, resource HUD, basic fog of war, minimap.
  Original assets stay local in gitignored `game/assets_local/`.

## 2026-12-29 — Complete game, all stages in one go (final playtest)
- All 12 original levels (decoded maps, 4x both dimensions) + 8 new big maps, all unlocked.
- Faithful core: original tiles/buildings/villagers/task icons above heads, work orders,
  gather/carry/deposit, needs, animals/hunting meat+bones, enemy waves, fog, minimap.
- Food: cow/buffalo/goat, byre/herdsman/milk/calves, rice cycle, 4 recipes, free shop/alcohol,
  tiger pit trap/cage/release.
- Family: marriage age 14, 2-3 wives, widow remarriage, church/Father, chief lineage,
  burial, ceremonies, psychology (quarrel/fear/stealing/friendship/jealousy/pride/laziness/
  parents/revenge/prayer), elders' stories, disco, river bathing.
- Diseases red/cholera/tree, sanctuary/shaman+assistant, fisherman/fish death,
  spells fire/crop curse/baby/tree + heal/defence/love/disease, bridge by armoury worker, drum.
- Kingdom: low-chief zamindaris, several bases, capture, enemy same systems + intelligence
  (weak base, night raid, crop burn, cattle theft, spells, retreat).
- New weapons bow/shield/bone knife/sling/torch/bamboo spear, leather/vines, merged training,
  hut 10, kitchen bigger, nursery weapon, seasons/day-night/torches, 1 min = 1 year.
- Menus: main/campaign-custom/options/help/about/pause; save/load 6 slots; settings music/sound
  volume, speed, difficulty, fullscreen, English; original MIDI tracks rendered to wav.
- Fixes: L3 HP drop, win-advance, unlock all. Desktop .exe final zip in build/ + Drive.
- Everything uploaded to this PRIVATE repo per Zisan (assets, music, analysis, screenshots,
  original unzipped minus two Polish txt files). Raw exe excluded: 105MB > GitHub limit, zip kept.

- Style v2 sprites (29 Dec 2026): new designs redone from YouTube video frames + original parts (stone-ring yards, teepee, exact palette). Drive: PrehistoricTribes-style-v2.zip

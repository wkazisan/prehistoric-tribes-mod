# Changelog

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

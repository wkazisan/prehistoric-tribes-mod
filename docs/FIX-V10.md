# Prehistoric Tribes fix-v10 — 1h video frame match (30 Dec 2026)

Reference: 670 frames in `video-frames-1h/`, sheets
`analysis/frame-sheets-1h/`; key frames frame_159 (selected villager),
frame_630 (village/buildings), frame_1449 (combat/water/fog).
Zisan's plan systems stay (build menu, minimap click, new buildings/
systems); presentation moved to the original style as a compromise.

## HUD (original parchment, plan features kept)
- Top strip, original order: population x/y (housing cap = huts/chief
  x10), berry food, wood, stone, bones in chunky yellow outlined font
  with icons. Cooked/rice (plan) follow smaller; year/season right.
- Selected villager panel (frame_159): portrait crop, NAME, heart+HP
  number+bar, sex symbol+age, mood face, hunger bar, tired Z bar,
  9 skill icons+numbers, role/task/weapon line. Multi-select and
  selected building get the same panel (building: level, workers,
  recipe/craft, NEEDS WORKER).
- Bottom parchment strip: message/objective in chunky font + faint
  key hints (7 / 9 / 3~ style). Action/build = parchment ICON bar
  (46px icons, hover name in hint line, no text buttons), green ||
  pause mark. Build menu panel kept above the strip.
- Minimap: small 138px parchment-framed corner, click/drag camera
  jump kept; fog on minimap is pure black now.
- Story dialogue: parchment speech box at the TOP with speaker name
  (ELDER/CHIEF/TRIBESMAN/JAFAR), not a centre menu.

## Terrain / fog
- Dirt: grass base + wobbled orange-brown organic blobs (no flat tan
  rectangles); building ground and shore merge organically.
- Grass brighter/saturated, water brighter blue with sparkle lines,
  flower sparkles on grass, reeds/shore tiles unchanged.
- Fog: unexplored pure black; explored edge gets black scallop blobs
  + dither dots (frame_159/1449), was dark-blue flat.

## Buildings / villagers / combat
- Sand courtyard ellipse + grey stone ring under buildings, campfire
  with flicker + torch posts (chief/hut/kitchen/disco/low chief).
- Selected building: blue corner brackets + health bar above
  (also when damaged); yellow bobbing "!" when a worker building has
  nobody assigned (frame_630).
- Villager sprite slightly smaller vs buildings, walk bob, ground
  shadow, filled green selection ellipse.
- Thought bubble = light-blue cloud cluster + tail + task icon
  (frame_159), not a big white disc/letter.
- Carried cargo icon visible in hands; weapon visible in hand for
  fight/hunt/guard/train/scout; spear thrusts horizontally in melee.
- Combat: white/yellow starburst hit flash on every hit (villager,
  animal, building), chunky outlined floating damage numbers,
  spear throw arc unchanged from fix-v9.

## Tests / proof
- run_tests: fix-v10 asserts (population x/y, housing cap, selected
  panel name/skills, bottom message, icon-not-text buttons,
  needs-worker, starburst spawn/expire) + all previous.
- smoke_all: 20 levels.
- Screenshots: screenshots/fix-v10.png (village, selected panel,
  brackets, cloud bubbles, starburst), fix-v10-story.png (top speech
  box), side-by-side vs frame_159/630/1449 crops:
  screenshots/fix-v10-side-by-side.png.

## Honest remaining
- Font is a heavy system font with outline, not the original pixel
  font (no font asset in the JAR extract).
- Portrait is a sprite crop, not the original painted face.
- Original has no bottom icon bar/minimap at all; both kept at
  Zisan's plan direction, restyled parchment.
- Building sprites/teepee, trees, mountains/caves are the original
  extracted tiles; courtyard ring/fire are drawn props around them.

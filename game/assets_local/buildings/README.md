# Buildings (LOCAL ONLY — original THQ art, never upload/commit)

`<name>_l<1-3>.png` for 12 types in GAME-STRUCTURE order: armoury, gym, hut,
chief_hut, kitchen, range, store, disco, sanctuary, pia, nursery, tower.
Plus `construction_<WxH>.png` (8 proxy footprints) and `trap_net/spring/pit.png`.

PROVEN mapping: pd0 group = type+1, footprints match table exactly; entry
j3 bits6-7 = min level, bits0-2 = kind (f.java). Still = ground+static
(P<=level) + idle/ambient anim frame0; working-anim frames and villager
workstation slots excluded (villager drawn there in game). Store/kitchen
stock-pile variant (sprite+V by stock) exported as base sprite only.
Some types have no level-variant art (chief_hut/store/pia/nursery L1=L2=L3
or near-identical) — that is the original data, not a copy error.
Canvas is union bbox across levels (aligned); `mapping.json` gives size,
origin_px (footprint top-left inside image), footprint tiles, entries used.
Tile = 22x16 px. Regenerate: analysis/extract_buildings_icons_animals.py

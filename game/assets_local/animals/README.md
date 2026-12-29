# Animals (LOCAL ONLY — original THQ art, never upload/commit)

`<name>_<anim>_d<dir>_f<frame>.png`, shadow part included as in game.
PROVEN species (rec184 av pairs + prim sheet): species0 boar pi0[21]
(av48/47 idle, av37 attack), species1 saber pi0[22] (av50/49, av38 attack),
species2 deer pi0[23] (av52/51, no attack — damage 0). idle_a/idle_b are
the two rec184 rows picked randomly in game. `small_*` = pi0[19] av44/45/46,
no species slot (unused/carried? UNKNOWN); its direction-block split is
INFERRED from segment size. Canvas aligned per anim; mapping.json has
av, dir_blocks, frames_per_dir, size, origin_px.
Regenerate: analysis/extract_buildings_icons_animals.py

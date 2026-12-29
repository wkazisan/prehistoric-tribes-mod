#!/usr/bin/env python3
"""Export original level maps q0-q11 + setup to Godot assets_local JSON.

Private derived original data: output goes to
repo/game/assets_local/levels/q<N>.json, which is gitignored
(game/assets_local/ and **/assets_local/). Never commit/push these.

Tile grids are re-decoded from the local original `ma` file using
decode_stage0.parse_maps() (stage0.json itself stores only levels_map
metadata, not the tile arrays). Setup is copied verbatim from
stage0.json:level_setup[q].

Schema per file:
  q, piece, width, height,
  tiles: flat row-major base tile ids, index = y*width + x,
         pre-jitter (stored 0/3/6 families; original loader adds
         +0..2 random jitter to tiles <=8 at load),
  setup: stage0.json level_setup entry verbatim (villagers, buildings,
         animals, stock_applied, player/enemy stock + raw rows,
         enemy_military_M_rec220, animal home/radius/interval/cap/mix).

Shared pieces: q0 (40x32) is the flat prefix of piece 0 that q1 reads
in full (64x48); q5 (64x96) is the flat prefix of piece 4 that q6
reads in full (96x96). This is the original loader behaviour
(q0 forced 40x32, q5 width-32), not a sub-rectangle crop: the same
flat stream is reshaped to the narrower width.
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import decode_stage0 as d  # noqa: E402

OUT = os.path.expanduser(
    "~/workspace/prehistoric-tribes/repo/game/assets_local/levels")

# STAGE0.md section 2 table: (piece, width, height,
#   player villagers, player buildings, enemy villagers, enemy buildings,
#   animals) -- None = carryover (q1/q6 player side not in setup)
STAGE0_TABLE = [
    (0, 40, 32, 9, 1, 0, 0, 0),
    (0, 64, 48, None, None, 13, 14, 0),
    (1, 64, 80, 11, 7, 16, 18, 0),
    (2, 64, 64, 3, 0, 13, 5, 14),
    (3, 64, 96, 12, 1, 20, 27, 0),
    (4, 64, 96, 13, 5, 25, 24, 0),
    (4, 96, 96, None, None, 33, 27, 0),
    (5, 96, 64, 13, 2, 29, 26, 0),
    (6, 80, 80, 11, 2, 24, 25, 0),
    (7, 96, 48, 11, 2, 28, 24, 0),
    (8, 48, 96, 11, 2, 25, 23, 0),
    (9, 64, 64, 11, 2, 24, 23, 0),
]


def main():
    recs, _groups = d.parse_a()
    pieces, levels = d.parse_maps(recs)
    stage0 = json.load(open(os.path.join(HERE, "stage0.json")))
    assert stage0["map_pieces_decoded_lengths"] == [len(p) for p in pieces]

    os.makedirs(OUT, exist_ok=True)
    for q, lv in enumerate(levels):
        meta = stage0["levels_map"][q]
        setup = stage0["level_setup"][q]
        assert meta == {"q": q, "piece": lv["piece"],
                        "w": lv["w"], "h": lv["h"]}, (q, meta, lv)
        piece, w, h, pv, pb, ev, eb, na = STAGE0_TABLE[q]
        assert (lv["piece"], lv["w"], lv["h"]) == (piece, w, h), q
        assert len(lv["tiles"]) == w * h, q
        assert all(0 <= t <= 243 for t in lv["tiles"]), q

        def count(kind, tribe):
            return sum(1 for e in setup[kind] if e["tribe"] == tribe)
        if pv is not None:
            assert count("villagers", 0) == pv, q
            assert count("buildings", 0) == pb, q
        else:  # carryover: setup holds enemy entries only
            assert count("villagers", 0) == 0 and count("buildings", 0) == 0, q
            assert setup["stock_applied"] is False, q
        assert count("villagers", 1) == ev, q
        assert count("buildings", 1) == eb, q
        assert len(setup["animals"]) == na, q
        for kind in ("villagers", "buildings", "animals"):
            for e in setup[kind]:
                assert 0 <= e["x"] < w and 0 <= e["y"] < h, (q, kind, e)

        data = {
            "q": q,
            "piece": lv["piece"],
            "width": w,
            "height": h,
            "tiles": lv["tiles"],
            "setup": setup,
        }
        path = os.path.join(OUT, "q%d.json" % q)
        with open(path, "w") as f:
            json.dump(data, f, separators=(",", ":"))
            f.write("\n")
        spawn = sum(1 for t in lv["tiles"] if 175 <= t <= 179)
        print("q%-2d piece%d %dx%d tiles=%d spawn175-179=%d "
              "villagers=%d buildings=%d animals=%d stock_applied=%s "
              "bytes=%d" % (q, piece, w, h, len(lv["tiles"]), spawn,
                            len(setup["villagers"]),
                            len(setup["buildings"]), na,
                            setup["stock_applied"],
                            os.path.getsize(path)))

    # Shared-piece prefix relations (flat stream, reshaped narrower)
    assert levels[0]["tiles"] == levels[1]["tiles"][:40 * 32]
    assert levels[5]["tiles"] == levels[6]["tiles"][:64 * 96]
    print("prefix checks ok: q0 = q1[:1280], q5 = q6[:6144]")


if __name__ == "__main__":
    main()

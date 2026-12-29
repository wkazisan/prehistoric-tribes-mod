#!/usr/bin/env python3
"""Stage-0 decode for Prehistoric Tribes (Zisan's 176-wide variant).
Newly authored script; reads only local original data files, writes local
JSON + a tile contact sheet. Derived data: keep local, never upload/push.
"""
import collections
import io
import json
import os
import struct

from PIL import Image, ImageDraw

BASE = os.path.expanduser("~/workspace/prehistoric-tribes/original-unzipped")
OUT = os.path.dirname(os.path.abspath(__file__))


def s8(x):
    return x - 256 if x >= 128 else x


# ---------- /a records ----------
def parse_a():
    raw = open(os.path.join(BASE, "a"), "rb").read()
    off, recs = 0, []
    for _ in range(312):
        n = struct.unpack_from("<H", raw, off)[0]
        off += 2
        recs.append([s8(b) for b in raw[off:off + n]])
        off += n
    groups = []
    for _ in range(5):
        n = struct.unpack_from("<H", raw, off)[0]
        off += 2
        groups.append(list(struct.unpack_from(">%dH" % n, raw, off)))
        off += 2 * n
    assert off == len(raw) == 18842, (off, len(raw))
    return recs, groups


# ---------- pd0 (176-wide variant sizes, from e.class bytecode) ----------
PD0_SHORT = [119, 1288, 162, 162, 2782, 144, 1065, 6903, 823, 1697, 5493]
PD0_BYTE = [119, 1288, 1288, 1288, 162, 162, 162, 2782, 2782, 144, 1065,
            1065, 6903, 6903, 6903, 823, 1697, 30, 5493, 5493, 1820, 1820,
            1820, 1820, 1820]
PD0_SHORT_240 = [119, 1291, 162, 162, 2782, 144, 1069, 6903, 823, 1721, 5492]
PD0_BYTE_240 = [119, 1291, 1291, 1291, 162, 162, 162, 2782, 2782, 144, 1069,
                1069, 6903, 6903, 6903, 823, 1721, 42, 5492, 5492, 1810, 1810,
                1810, 1810, 1810]


def parse_pd0():
    raw = open(os.path.join(BASE, "pd0"), "rb").read()
    assert raw[0] == 11
    off, b, j = 1, [], []
    for n in PD0_SHORT:
        b.append([x & 0xFFFF for x in struct.unpack_from(">%dh" % n, raw, off)])
        off += 2 * n
    for n in PD0_BYTE:
        j.append([s8(x) for x in raw[off:off + n]])
        off += n
    assert off == len(raw) == 96929, (off, len(raw))
    return b, j


# ---------- image packs ----------
def parse_pack(name):
    raw = open(os.path.join(BASE, name), "rb").read()
    off, imgs = 0, []
    while off < len(raw):
        if raw[off] == 0xFF:
            off += 1
            break
        n = struct.unpack_from(">H", raw, off)[0]
        if n == 0:  # zero padding before 0xFF terminator (pi0)
            break
        off += 2
        imgs.append(Image.open(io.BytesIO(raw[off:off + n])).convert("RGBA"))
        off += n
    return imgs, len(raw) - off


# ---------- ma maps ----------
MAP_OFF = [0, 2545, 6965, 10649, 15487, 22633, 27261, 31708, 35466, 39214]
LEVEL_PIECE = [0, 0, 1, 2, 3, 4, 4, 5, 6, 7, 8, 9]
# (w,h) per level q after loader adjustments (q0 forced, q5 width-32)
LEVEL_SIZE = [(40, 32), (64, 48), (64, 80), (64, 64), (64, 96), (64, 96),
              (96, 96), (96, 64), (80, 80), (96, 48), (48, 96), (64, 64)]


def parse_maps(recs):
    raw = open(os.path.join(BASE, "ma"), "rb").read()
    t = recs[197][:6]
    v = recs[197][6:12]
    pieces = []
    for pi, start in enumerate(MAP_OFF):
        end = MAP_OFF[pi + 1] if pi + 1 < len(MAP_OFF) else len(raw)
        tiles = []
        for byte in raw[start:end]:
            if byte < 250:
                tiles.append(byte)
            else:
                tiles.extend([v[byte - 250]] * t[byte - 250])
        pieces.append(tiles)
    levels = []
    for q in range(12):
        w, h = LEVEL_SIZE[q]
        tiles = pieces[LEVEL_PIECE[q]][:w * h]
        assert len(tiles) == w * h, (q, len(tiles), w * h)
        levels.append({"q": q, "piece": LEVEL_PIECE[q], "w": w, "h": h,
                       "tiles": tiles})
    return pieces, levels


# ---------- tile composition ----------
def flatten_sprite(b, j, sid, dx, dy, out, depth=0):
    """f.a(sid,x,y): kind base primitive + b10 sub-entries (recursive)."""
    if depth > 6:
        out.append({"error": "depth", "sprite": sid})
        return
    start = b[9][sid] & 0x1FFF
    kind = (b[9][sid] >> 14) & 3
    if kind:
        prim(b, j, (kind - 1) * 3 + 1, dx, dy, out)
    for i in range(start, start + (j[16][sid] & 0x3F)):
        e = b[10][i]
        sub = e & 0x1FFF
        ox = dx + j[18][i] + (((e & 0xC000) >> 14) << 7)
        oy = dy + j[19][i]
        if (e >> 13) & 1:
            flatten_sprite(b, j, sub, ox, oy, out, depth + 1)
        else:
            prim(b, j, sub, ox, oy, out)


def prim(b, j, pid, dx, dy, out):
    if pid == 0:
        return
    img = j[20][pid] & 0x1F
    out.append({"prim": pid, "img": img,
                "src": [j[21][pid] & 0x7F, j[22][pid] & 0xFF,
                        j[23][pid] & 0xFF, j[24][pid] & 0xFF],
                "at": [dx, dy]})


def tile_entries(b, j, tile):
    """Draw list for a map tile id, offsets relative to tile corner
    (the +11/+8 centre shift in f.b() normalised out)."""
    out = []
    if tile < 175:
        flatten_sprite(b, j, tile, 0, 0, out)
    else:
        group = tile - 180 + 34
        start, count = b[0][group], j[0][group]
        for i in range(start, start + count):
            # Terrain pass draws only the first (ground) entry; canopy /
            # stage entries follow in later passes. For identification we
            # composite every entry (fullest stage for node tiles 175-179).
            flatten_sprite(b, j, b[1][i] & 0xFFF, j[1][i], j[2][i], out)
    return out


def render_tiles(b, j, pi0, max_tile=242):
    cw, ch, scale = 66, 64, 2
    cols = 10
    rows = (max_tile + 1 + cols - 1) // cols
    sheet = Image.new("RGBA", (cols * cw * scale, rows * ch * scale),
                      (40, 40, 40, 255))
    dr = ImageDraw.Draw(sheet)
    for tile in range(max_tile + 1):
        cx = (tile % cols) * cw * scale
        cy = (tile // cols) * ch * scale
        ox, oy = cx + 22 * scale, cy + 28 * scale  # tile corner
        dr.rectangle([ox, oy, ox + 22 * scale - 1, oy + 16 * scale - 1],
                     outline=(255, 255, 0, 255))
        for e in tile_entries(b, j, tile):
            if e["img"] >= 26 or e["img"] >= len(pi0):
                continue
            sx, sy, w, h = e["src"]
            if w == 0 or h == 0:
                continue
            region = pi0[e["img"]].crop((sx, sy, sx + w, sy + h))
            region = region.resize((w * scale, h * scale), Image.NEAREST)
            sheet.alpha_composite(region, (ox + e["at"][0] * scale,
                                           oy + e["at"][1] * scale))
        dr.text((cx + 2, cy + 2), str(tile), fill=(255, 255, 255, 255))
    sheet.save(os.path.join(OUT, "tiles-contact.png"))


# ---------- level setup ----------
BUILDINGS = ["armoury", "gym", "hut", "chief_hut", "kitchen", "range",
             "store", "disco", "sanctuary", "pia", "nursery", "tower"]


def level_setup(recs):
    counts = recs[262]
    out = []
    for q in range(12):
        rec = recs[250 + q]
        n = counts[q]
        assert len(rec) == 5 * n, (q, len(rec), n)
        cols = [rec[i * n:(i + 1) * n] for i in range(5)]
        villagers, buildings, animals = [], [], []
        for i in range(n):
            v0, v1, x, y, v4 = (cols[0][i], cols[1][i], cols[2][i],
                                cols[3][i], cols[4][i])
            if v0 == -1:
                continue
            if v1 >= 0:
                buildings.append({"tribe": v0, "type": v1,
                                  "name": BUILDINGS[v1], "x": x, "y": y,
                                  "level": v4})
            elif v1 == -1:
                tribe = (v0 & 0xFF) & 1
                profile = ((v0 & 0xFF) >> 1)
                villagers.append({
                    "tribe": tribe, "x": x, "y": y, "age": v4,
                    "profile": profile,
                    "skill_tier": profile & 7,
                    "profile_bits34": (profile >> 3) & 3,
                    "skill_bonus_bit": bool(profile & 0x20),
                    "weapon_bit": bool(profile & 0x40)})
            elif v1 == -2:
                animals.append({"species": 1, "x": x, "y": y,
                                "home": v0, "v4_ignored": v4})
            else:
                raise ValueError((q, i, v0, v1))
        applied = q not in (1, 6)
        player_stock = recs[263][22 * q:22 * q + 11]
        enemy_raw = recs[263][22 * q + 11:22 * q + 22]
        out.append({
            "q": q, "setup_entries": n,
            "villagers": villagers, "buildings": buildings,
            "animals": animals,
            "stock_applied": applied,
            "player_stock_raw": player_stock,
            "enemy_stock_raw": enemy_raw,
            "player_stock": player_stock if applied else None,
            "enemy_stock": [x * 20 for x in enemy_raw] if applied else None,
            "enemy_military_M_rec220": recs[220][q],
            "animal_homes_rec202": recs[202][q],
            "animal_radius_rec203": recs[203][q],
            "animal_spawn_interval_rec204": recs[204][q],
            "animal_cap_per_home_rec205": recs[205][q],
            "animal_species_mix_rec265": recs[265][5 * q:5 * q + 5],
        })
    return out


def main():
    recs, groups = parse_a()
    b, j = parse_pd0()
    pi0, pi0_tail = parse_pack("pi0")
    pi9, pi9_tail = parse_pack("pi9")
    pi8, pi8_tail = parse_pack("pi8")
    pieces, levels = parse_maps(recs)

    freq = collections.Counter()
    for lv in levels:
        freq.update(lv["tiles"])
    # neighbour context (base tiles as stored, pre-jitter)
    neigh = collections.defaultdict(collections.Counter)
    for lv in levels:
        w, h, tiles = lv["w"], lv["h"], lv["tiles"]
        for y in range(h):
            for x in range(w):
                t = tiles[y * w + x]
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h:
                        neigh[t][tiles[ny * w + nx]] += 1

    tiles = []
    for t in range(243):
        entries = tile_entries(b, j, t)
        tiles.append({
            "tile": t,
            "freq_all_levels": freq.get(t, 0),
            "b9_start": b[9][t] & 0x1FFF,
            "kind_base": (b[9][t] >> 14) & 3,
            "blocked_bit13": bool(b[9][t] & 0x2000),
            "j16_count": j[16][t] & 0x3F,
            "j16_class": (j[16][t] >> 6) & 3,
            "group_175plus": (t - 180 + 34) if t >= 175 else None,
            "draw": entries,
            "images_used": sorted({e["img"] for e in entries}),
            "top_neighbours": neigh[t].most_common(6),
        })

    data = {
        "variant": {
            "pd0_bytes": 96929, "pd0_bytes_240build": 96990,
            "pd0_short_sizes": PD0_SHORT, "pd0_byte_sizes": PD0_BYTE,
            "pd0_short_sizes_240": PD0_SHORT_240,
            "pd0_byte_sizes_240": PD0_BYTE_240,
            "pi0_images": len(pi0), "pi0_tail_bytes": pi0_tail,
            "pi9_images": len(pi9), "pi9_tail_bytes": pi9_tail,
            "pi8_images": len(pi8), "pi8_tail_bytes": pi8_tail,
            "pi0_dims": [list(im.size) for im in pi0],
            "pi9_dims": [list(im.size) for im in pi9],
        },
        "map_pieces_decoded_lengths": [len(p) for p in pieces],
        "levels_map": [{k: lv[k] for k in ("q", "piece", "w", "h")}
                       for lv in levels],
        "tiles": tiles,
        "level_setup": level_setup(recs),
        "animal_records": {
            "hp_rec180": recs[180], "aggression_rec181": recs[181],
            "damage_rec182": recs[182], "carcass_amount_rec183": recs[183],
            "anim_rec184": recs[184], "node_amounts_rec110": recs[110],
        },
    }
    with open(os.path.join(OUT, "stage0.json"), "w") as f:
        json.dump(data, f, indent=1)
    render_tiles(b, j, pi0)
    print("pd0 ok, pi0", len(pi0), "pi9", len(pi9), "pi8", len(pi8))
    print("piece lengths", [len(p) for p in pieces])
    print("tile freq top", freq.most_common(15))
    print("tiles used", sorted(freq))
    for lv in data["level_setup"]:
        pv = sum(1 for v in lv["villagers"] if v["tribe"] == 0)
        ev = sum(1 for v in lv["villagers"] if v["tribe"] == 1)
        pb = sum(1 for x in lv["buildings"] if x["tribe"] == 0)
        eb = sum(1 for x in lv["buildings"] if x["tribe"] == 1)
        print("q%d villagers P%d/E%d buildings P%d/E%d animals %d "
              "stock_applied=%s player=%s enemy=%s" % (
                  lv["q"], pv, ev, pb, eb, len(lv["animals"]),
                  lv["stock_applied"], lv["player_stock"], lv["enemy_stock"]))


if __name__ == "__main__":
    main()

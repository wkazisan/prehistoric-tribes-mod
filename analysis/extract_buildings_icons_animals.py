#!/usr/bin/env python3
"""Extract ORIGINAL building/icon/animal sprites (LOCAL ONLY, never upload).

Provenance (176-wide variant, decompiled f.java/b.java + pd0 tables):
- Buildings: pd0 sprite groups 1..12 = building types 0..11 in
  GAME-STRUCTURE order (footprints match exactly: armoury 3x2 ... tower 1x1).
  Construction proxies types 12..19 = groups 13..20. Traps 20..22 = groups 21..23.
  Entry j3: bits6-7 = minimum building level P (drawn if P<=level; ground
  kind0 chunks drawn in order, P variants overlay), bits0-2 = kind
  (0 ground, 1 static, 2 idle-anim, 4 working-anim frames, 6 ambient-anim,
  3/5/7 villager workstation slots), bits3-5 = slot.
  Still export: kind0/1 with P<=level + kind2/6 anim frame0.
  Skipped: kind4 (working frames), kind3/5/7 (villager drawn there in game).
  Store/kitchen kind1 stock-pile variant sprite+V: base sprite only.
- Task icons: sprite 579+rec41[task] (category 0..16), drawn above head
  (f.java q()). Thought bubbles: anim 77+field3333, held frame sprite
  679..689. HUD/cost/weapon/mood sprites traced in f.java (629+i cost
  wood/stone/bones, 644+ menu weapons, 604+ mood, 609+ HP bar, 601-603 rings).
- Animals: villager-style part composites (b2/b4/b7/b8). rec184 pairs
  species0 av48/47 (pi0[21] boar), species1 av50/49 (pi0[22] saber),
  species2 av52/51 (pi0[23] deer); attack av37 boar / av38 saber
  (37+species in b.java). Small animal pi0[19] av44/45/46 (no species slot).
Outputs: repo/game/assets_local/{buildings,icons,animals}/ (gitignored)
+ analysis/buildings-icons-contact.png. Derived from original art: local only.
"""
import importlib.util, json, os
from PIL import Image, ImageDraw

ROOT = os.path.expanduser("~/workspace/prehistoric-tribes")
spec = importlib.util.spec_from_file_location(
    "d", os.path.join(ROOT, "analysis/stage0/decode_stage0.py"))
d = importlib.util.module_from_spec(spec); spec.loader.exec_module(d)
b, j = d.parse_pd0(); pi0, _ = d.parse_pack("pi0"); recs, _ = d.parse_a()
OUT = os.path.join(ROOT, "repo/game/assets_local")

def prim_list_sprite(sid, dx=0, dy=0):
    out = []; d.flatten_sprite(b, j, sid, dx, dy, out)
    return [e for e in out if e.get("img", 99) < len(pi0)
            and e["src"][2] and e["src"][3]]

def prim_entry(pid, dx, dy):
    if pid == 0: return []
    img = j[20][pid] & 0x1F
    if img >= len(pi0): return []
    return [{"img": img, "src": [j[21][pid] & 0x7F, j[22][pid] & 0xFF,
            j[23][pid] & 0xFF, j[24][pid] & 0xFF], "at": [dx, dy]}]

def render(entries, canvas=None):
    """entries: prim dicts. Returns (image, origin) origin=footprint (0,0)
    position inside image. canvas=(x0,y0,x1,y1) fixed bounds if given."""
    if canvas is None:
        x0 = min(e["at"][0] for e in entries); y0 = min(e["at"][1] for e in entries)
        x1 = max(e["at"][0] + e["src"][2] for e in entries)
        y1 = max(e["at"][1] + e["src"][3] for e in entries)
        canvas = (x0, y0, x1, y1)
    x0, y0, x1, y1 = canvas
    im = Image.new("RGBA", (x1 - x0, y1 - y0), (0, 0, 0, 0))
    for e in entries:
        sx, sy, w, h = e["src"]
        im.alpha_composite(pi0[e["img"]].crop((sx, sy, sx + w, sy + h)),
                           (e["at"][0] - x0, e["at"][1] - y0))
    return im, (-x0, -y0), canvas

def anim_frame0_entries(anim, dx, dy):
    fr = b[5][anim]
    return prim_list_sprite(b[6][fr], dx + j[10][fr], dy + j[11][fr])

# ---------------- buildings ----------------
BUILDINGS = [  # type, name, footprint tiles (GAME-STRUCTURE table)
    (0, "armoury", (3, 2)), (1, "gym", (5, 4)), (2, "hut", (2, 2)),
    (3, "chief_hut", (4, 4)), (4, "kitchen", (4, 3)), (5, "range", (6, 4)),
    (6, "store", (3, 3)), (7, "disco", (5, 4)), (8, "sanctuary", (3, 3)),
    (9, "pia", (4, 4)), (10, "nursery", (4, 4)), (11, "tower", (1, 1))]

def group_entries(group, level):
    entries, used = [], []
    s, c = b[0][group], j[0][group]
    for i in range(s, s + c):
        u = j[3][i] & 0xFF; P, kind, slot = u >> 6, u & 7, (u >> 3) & 7
        if P > level: continue
        sid = b[1][i] & 0xFFF
        x = j[1][i] + (((b[1][i] & 0xC000) >> 14) << 7); y = j[2][i]
        if kind in (0, 1):
            entries += prim_list_sprite(sid, x, y); used.append(i)
        elif kind in (2, 6):
            entries += anim_frame0_entries(sid, x, y); used.append(i)
        # kind 4 working frames / 3,5,7 villager slots: not in still
    return entries, used

os.makedirs(f"{OUT}/buildings", exist_ok=True)
os.makedirs(f"{OUT}/icons", exist_ok=True)
os.makedirs(f"{OUT}/animals", exist_ok=True)
bmap = {"confidence": "PROVEN group=type+1 (footprint+order), j3 level/kind "
        "from f.java; still-frame choices documented in script header",
        "tile_px": [22, 16], "buildings": {}}
contact_rows = []
for typ, name, (tw, th) in BUILDINGS:
    per_level = {lv: group_entries(typ + 1, lv) for lv in (1, 2, 3)}
    all_e = [e for lv in (1, 2, 3) for e in per_level[lv][0]]
    _, _, canvas = render(all_e)
    # include full footprint in canvas
    canvas = (min(canvas[0], 0), min(canvas[1], 0),
              max(canvas[2], tw * 22), max(canvas[3], th * 16))
    info = {"type": typ, "group": typ + 1, "footprint_tiles": [tw, th],
            "levels": {}}
    row = []
    for lv in (1, 2, 3):
        entries, used = per_level[lv]
        im, origin, _ = render(entries, canvas)
        fn = f"{name}_l{lv}.png"; im.save(f"{OUT}/buildings/{fn}")
        info["levels"][str(lv)] = {"file": fn, "size": list(im.size),
            "origin_px": list(origin), "entries_used": used}
        row.append((f"{name} L{lv}", im))
    bmap["buildings"][name] = info; contact_rows.append(row)

# construction proxies (types 12-19, groups 13-20) + traps (20-22, groups 21-23)
PROXY = [(12, "construction_4x4"), (13, "construction_5x4"),
         (14, "construction_6x4"), (15, "construction_4x3"),
         (16, "construction_3x3"), (17, "construction_3x2"),
         (18, "construction_2x2"), (19, "construction_1x1"),
         (20, "trap_net"), (21, "trap_spring"), (22, "trap_pit")]
bmap["construction_and_traps"] = {}
row = []
for typ, name in PROXY:
    entries, used = group_entries(typ + 1, 3)
    im, origin, _ = render(entries)
    fn = f"{name}.png"; im.save(f"{OUT}/buildings/{fn}")
    bmap["construction_and_traps"][name] = {
        "type": typ, "group": typ + 1, "file": fn, "size": list(im.size),
        "origin_px": list(origin), "entries_used": used,
        "note": "level-3 entry set (P<=3); proxy footprint per rec138 row16"}
    row.append((name, im))
contact_rows.append(row)
json.dump(bmap, open(f"{OUT}/buildings/mapping.json", "w"), indent=1)

# ---------------- icons ----------------
imap = {"confidence": "PROVEN sprite/anim ids from f.java; English names "
        "INFERRED from art", "icons": {}}
icon_row = []
def save_icon(fn, entries, meta):
    im, origin, _ = render(entries)
    im.save(f"{OUT}/icons/{fn}")
    imap["icons"][fn] = {"size": list(im.size), "origin_px": list(origin), **meta}
    icon_row.append((fn[:-4], im)); return im

CAT = ["fish_blue", "pot", "basket_hut", "meat", "fish_water", "stone_pot",
       "mushroom", "basket", "axe", "pot_white", "tent", "animal_head",
       "helmet", "tree", "spear", "fish", "eyes"]
for cat in range(17):
    save_icon(f"task_cat{cat:02d}_{CAT[cat]}.png",
              prim_list_sprite(579 + cat),
              {"sprite": 579 + cat, "use": "above-head task-category icon, "
               "579+rec41[task] (f.java q()); name INFERRED"})
BUBBLE = [(77, "food_meat"), (78, "love_hearts"), (79, "sleep_zzz"),
          (80, "heal_cross"), (81, "angry"), (82, "sad"), (83, "happy"),
          (84, "happy2"), (85, "happy3"), (86, "poop"), (87, "weapon_club")]
for anim, nm in BUBBLE:
    held = b[6][b[5][anim] + 3]
    save_icon(f"task_bubble_{nm}.png", prim_list_sprite(held),
              {"anim": anim, "held_sprite": held,
               "use": "thought bubble anim 77+field3333, held frame (f3 of 16)"})
HUD = [
    ("hud_food_meat", 623, "cursor/resource anim43 sprite"),
    ("hud_wood_logs", 624, "cursor/resource anim44 sprite"),
    ("hud_stone_pile", 625, "cursor/resource anim45 sprite"),
    ("hud_bones_pile", 626, "cursor/resource anim46 sprite"),
    ("hud_sand_pile", 627, "INFERRED sand/dirt pile"),
    ("cost_wood", 629, "build/upgrade cost icon i=0 stock2 (f.java 629+i)"),
    ("cost_stone", 630, "cost icon i=1 stock3"),
    ("cost_bones", 631, "cost icon i=2 stock4"),
    ("hud_meat_raw", 628, "INFERRED"), ("hud_berries", 641, "INFERRED"),
    ("hud_cooked_food", 650, "INFERRED bowl"), ("hud_basket_food", 651, "INFERRED"),
    ("weapon_club", 644, "menu sprite 644+0"), ("weapon_stone", 645, "644+1"),
    ("weapon_spear", 646, "644+2"), ("weapon_stone_axe", 647, "644+3"),
    ("weapon_bone_mace", 648, "644+4"), ("weapon_tomahawk", 649, "644+5"),
    ("mood_angry_red", 655, "mood face"), ("mood_sad_orange", 656, "mood face"),
    ("mood_neutral", 657, "mood face"), ("mood_happy", 658, "mood face"),
    ("mood_very_happy", 659, "mood face"),
    ("ring_green", 601, "selection ring (f.java a(601))"),
    ("ring_yellow", 602, "selection ring"), ("ring_red", 603, "selection ring"),
    ("gender_male", 621, "male symbol"), ("gender_female", 622, "female symbol"),
    ("arrow_down_green", 818, "anim41 selection arrow sprite"),
    ("arrow_down_yellow", 819, "anim42 sprite"),
]
for nm, sid, use in HUD:
    save_icon(f"{nm}.png", prim_list_sprite(sid), {"sprite": sid, "use": use})
for k in range(5):
    save_icon(f"rank_chevron{k}.png", prim_list_sprite(604 + k),
              {"sprite": 604 + k, "use": "above-head need/rank chevron 604+n (f.java)"})
for k in range(8):
    save_icon(f"hpbar_frame{k}.png", prim_list_sprite(609 + k),
              {"sprite": 609 + k, "use": "HP bar frame 609+maxHP/20 (f.java)"})
json.dump(imap, open(f"{OUT}/icons/mapping.json", "w"), indent=1)

# ---------------- animals ----------------
# (name, [(av, label, dir_blocks)], species or None)
ANIMALS = [
    ("boar", [(48, "idle_a", 2), (47, "idle_b", 2), (37, "attack", 8)], 0),
    ("saber", [(50, "idle_a", 2), (49, "idle_b", 2), (38, "attack", 8)], 1),
    ("deer", [(52, "idle_a", 2), (51, "idle_b", 2)], 2),
    ("small", [(44, "av44", 1), (45, "av45", 4), (46, "av46", 4)], None),
]
def animal_frame_entries(av, idx):
    base = b[2][av] & 0xFFF
    au = b[4][base + idx]; start = b[8][au]; entries = []
    for k in range(j[15][au]):
        pid = b[7][start + k]; x, y = j[12][start + k], j[13][start + k]
        if pid == 0: continue
        if (j[14][start + k] & 0xFF) >> 7:
            entries += prim_list_sprite(pid, x, y)
        else:
            entries += prim_entry(pid, x, y)
    return entries

amap = {"confidence": "PROVEN species->sheet/av via rec184 + prim image ids; "
        "idle_a/idle_b = rec184 row0/row1 random pick (b.java ai()); "
        "small-animal direction blocks INFERRED from segment size; "
        "shadow part included as in game", "animals": {}}
animal_row = []
for name, avs, species in ANIMALS:
    info = {"species": species, "anims": {}}
    for av, label, dirs in avs:
        frames_per = j[4][av]; total = dirs * frames_per
        per = [animal_frame_entries(av, i) for i in range(total)]
        all_e = [e for fr in per for e in fr]
        _, _, canvas = render(all_e)
        files = []
        for i, entries in enumerate(per):
            im, origin, _ = render(entries, canvas)
            fn = f"{name}_{label}_d{i // frames_per}_f{i % frames_per}.png"
            im.save(f"{OUT}/animals/{fn}"); files.append(fn)
            if i == 0: animal_row.append((f"{name} {label}", im))
        info["anims"][label] = {"av": av, "dir_blocks": dirs,
            "frames_per_dir": frames_per, "files": files,
            "size": [canvas[2] - canvas[0], canvas[3] - canvas[1]],
            "origin_px": [-canvas[0], -canvas[1]]}
    amap["animals"][name] = info
json.dump(amap, open(f"{OUT}/animals/mapping.json", "w"), indent=1)

# ---------------- contact sheet ----------------
rows = contact_rows + [icon_row[i:i + 12] for i in range(0, len(icon_row), 12)] \
       + [animal_row]
scale = 2
row_h = [max(im.height for _, im in r) * scale + 16 for r in rows]
W = max(sum(im.width * scale + 6 for _, im in r) for r in rows)
sheet = Image.new("RGBA", (W, sum(row_h)), (48, 48, 48, 255))
dr = ImageDraw.Draw(sheet); y = 0
for r, rh in zip(rows, row_h):
    x = 0
    for label, im in r:
        big = im.resize((im.width * scale, im.height * scale), Image.NEAREST)
        sheet.alpha_composite(big, (x, y + 14))
        dr.text((x + 1, y + 2), label[:28], fill=(255, 255, 0, 255))
        x += im.width * scale + 6
    y += rh
sheet.save(os.path.join(ROOT, "analysis/buildings-icons-contact.png"))
print("contact", sheet.size)
for sub in ("buildings", "icons", "animals"):
    files = sorted(f for f in os.listdir(f"{OUT}/{sub}") if f.endswith(".png"))
    print(sub, len(files), "pngs")

#!/usr/bin/env python3
"""Adapted copy of keitaro-tools/extract_pngs.py for Zisan's smaller variant.

Reads packs from ../original-unzipped/ (pi0/pi8/pi9) plus l0/l1/l2/icon.png
and sa (MIDI). Writes LOCAL-ONLY assets to ../repo/game/assets_local/
(gitignored, never commit original art) and contact sheets to this dir.
"""
import csv, io, json, shutil, struct
from pathlib import Path
from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
SRC = ROOT / "original-unzipped"
OUT = ROOT / "repo" / "game" / "assets_local"
PACKS = ("pi0", "pi8", "pi9")

def split_pack(data, name):
    out, pos, idx = [], 0, 0
    while pos < len(data):
        if data[pos] == 0xFF:
            break
        if pos + 2 > len(data):
            break
        length = struct.unpack(">H", data[pos:pos+2])[0]
        end = pos + 2 + length
        if length == 0 or end > len(data):
            break
        png = data[pos+2:end]
        if png[:8] != b"\x89PNG\r\n\x1a\n":
            raise ValueError(f"{name}[{idx}] bad PNG magic at {pos}")
        out.append((idx, pos, length, png))
        pos, idx = end, idx + 1
    return out, pos

def stats(im):
    rgba = im.convert("RGBA")
    alpha = rgba.getchannel("A")
    hist = alpha.histogram()
    total = rgba.width * rgba.height
    transp = hist[0] / total
    # dominant opaque colours (quantised)
    small = rgba.copy(); small.thumbnail((64, 64))
    from collections import Counter
    c = Counter()
    for r, g, b, a in small.getdata():
        if a > 128:
            c[(r//32*32, g//32*32, b//32*32)] += 1
    top = ["#%02x%02x%02x" % k for k, _ in c.most_common(3)]
    return round(transp, 3), top

def contact_sheet(items, path, scale, cols):
    """items: [(label, PIL.Image)]"""
    cells = []
    for label, im in items:
        rgba = im.convert("RGBA")
        w, h = rgba.width * scale, rgba.height * scale
        bg = Image.new("RGBA", (w, h), (255, 0, 255, 255))  # magenta = transparent
        bg.alpha_composite(rgba.resize((w, h), Image.NEAREST))
        cells.append((label, bg))
    cw = max(c.width for _, c in cells) + 8
    ch = max(c.height for _, c in cells) + 24
    rows = (len(cells) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * cw, rows * ch), (30, 30, 30))
    d = ImageDraw.Draw(sheet)
    for i, (label, c) in enumerate(cells):
        x, y = (i % cols) * cw + 4, (i // cols) * ch + 20
        sheet.paste(c.convert("RGB"), (x, y))
        d.text(((i % cols) * cw + 4, (i // cols) * ch + 4), label, fill=(255, 255, 0))
    sheet.save(path)
    return sheet.size

summary = {}
for name in PACKS:
    data = (SRC / name).read_bytes()
    entries, end_pos = split_pack(data, name)
    dest = OUT / "sprites" / name
    dest.mkdir(parents=True, exist_ok=True)
    rows, items = [], []
    for idx, offset, length, png in entries:
        (dest / f"{idx:02d}.png").write_bytes(png)
        im = Image.open(io.BytesIO(png)); im.load()
        transp, top = stats(im)
        rows.append([idx, offset, length, im.width, im.height, im.mode, transp, " ".join(top)])
        items.append((f"{name}[{idx:02d}] {im.width}x{im.height}", im.copy()))
    with open(dest / "index.csv", "w", newline="") as fh:
        wr = csv.writer(fh)
        wr.writerow(["index", "offset", "length", "width", "height", "mode", "transparent_frac", "top_colours"])
        wr.writerows(rows)
    scale = 2 if name == "pi8" else 3
    cols = 3 if name == "pi8" else 4
    size = contact_sheet(items, HERE / f"contact-{name}.png", scale, cols)
    summary[name] = {"pack_bytes": len(data), "pngs": len(entries),
                     "consumed": end_pos, "trailing": len(data) - end_pos,
                     "sheet": str(size), "rows": rows}
    print(name, len(data), "->", len(entries), "PNGs, trailing", len(data)-end_pos, "sheet", size)
    for r in rows:
        print(f"  {name}[{r[0]:02d}] {r[3]}x{r[4]} mode={r[5]} len={r[2]} transp={r[6]} top={r[7]}")

# UI + music
ui = OUT / "ui"; ui.mkdir(parents=True, exist_ok=True)
ui_items = []
for fn in ("l0", "l1", "l2", "icon.png"):
    dest = ui / (fn if fn.endswith(".png") else fn + ".png")
    shutil.copyfile(SRC / fn, dest)
    im = Image.open(dest); im.load()
    transp, top = stats(im)
    ui_items.append((f"{fn} {im.width}x{im.height}", im.copy()))
    print(f"ui {fn} {im.width}x{im.height} mode={im.mode} transp={transp} top={top}")
contact_sheet(ui_items, HERE / "contact-ui.png", 2, 2)

music = OUT / "music"; music.mkdir(parents=True, exist_ok=True)
shutil.copyfile(SRC / "sa", music / "sa.mid")
print("music sa.mid", (music / "sa.mid").stat().st_size, "bytes")
(HERE / "assets-summary.json").write_text(json.dumps(summary, indent=1))
print("OUT", OUT)

# Prehistoric Tribes — extracted assets catalogue (LOCAL ONLY)

> Original THQ Wireless (2008) art/music. Private, Zisan personal fun/education
> only. **Never upload to GitHub.** Extracted files live in
> `repo/game/assets_local/` (gitignored); contact sheets stay in this
> `analysis/` folder (outside the repo). Regenerate with
> `analysis/extract_assets_local.py` (adapted copy of
> `keitaro-tools/extract_pngs.py`, paths pointed at `original-unzipped/`).

## Source variant

Zisan's JAR is the **176-wide variant**: `pi0` 47,562 B, `pi8` 83,330 B,
`pi9` 8,597 B. Versus the 240×320 build inventoried in
`keitaro-tools/DECODE-REMAINING.md` (pi0 62,502 B / 27 PNGs, pi8 129,809 B /
12 PNGs, pi9 identical size / 6 PNGs):

- **pi0 here has 26 PNGs, not 27.** The 240-build's `pi0[03]` (114×62) is
  absent, so from index 03 onward every index here is **−1** versus that
  inventory (e.g. trees are `pi0[06]` here, `pi0[07]` there; logo `pi0[17]`
  here, `pi0[18]` there). A few sheets are also redrawn smaller
  (`pi0[00]` 99×121 vs 128×136, `pi0[02]` 123×96 vs 121×151,
  `pi0[11]` 73×59 vs 102×71, logo 110×34 vs 190×59, font 129×28 vs 181×39).
  Most other sheets match the 240 build's dimensions exactly.
- **pi8**: same 12 scenes, smaller (176×95 vs 240×130; last two 124×140 /
  151×110 vs 200×211 / 226×165).
- **pi9**: 6 PNGs, same dimensions as the 240 build.

Pack format (proven earlier): concatenated PNGs, 2-byte big-endian length
prefix, `0xFF` terminator. Trailing bytes: pi0 9, pi8 1, pi9 1.
All PNGs are 8-bit palette with transparency (magenta in contact sheets =
transparent). Per-pack `index.csv` (offset/length/dimensions/transparency)
sits beside the PNGs in `assets_local/sprites/<pack>/`.

## Layout

```
repo/game/assets_local/
  sprites/pi0/00.png … 25.png   (+ index.csv)
  sprites/pi8/00.png … 11.png   (+ index.csv)
  sprites/pi9/00.png … 05.png   (+ index.csv)
  ui/l0.png  ui/l1.png  ui/l2.png  ui/icon.png
  music/sa.mid
analysis/contact-pi0.png  contact-pi8.png  contact-pi9.png  contact-ui.png
analysis/zoom-pi0-00-01.png  zoom-pi0-04-08-09-11.png  zoom-pi0-small.png  zoom-pi9.png
```

## pi0 — in-game art (26 PNGs)

| Idx | Size | What it appears to be |
|---|---|---|
| 00 | 99×121 | **UI/icon atlas**: mood faces (happy→angry), ♂/♀ symbols, Zzz, hearts, selection rings (green/yellow/red ovals), pointing hands, arrows, resource/tool icons, speech bubble, ✓/✗, status bars |
| 01 | 100×113 | **Buildings/objects atlas**: big tent/hut, boulder, campfire (bottom-right), storage pots/baskets, fences, bones/skulls, tools, tent parts, haystack, sun-like disc |
| 02 | 123×96 | **Villager portraits**: grid of ~25 faces (men/women, varied hair) |
| 03 | 61×69 | **Terrain edges**: green grass blobs + cyan water shoreline/river edge pieces |
| 04 | 76×111 | **Villager bodies**: grid of headless torsos/tunics in yellow, brown and dark variants (poses × clothing colours) |
| 05 | 50×87 | **Cliff/rock face** pieces with cave entrance and moss |
| 06 | 52×132 | **Trees/plants**: palm trees, round trees, bushes, small plants/flowers at bottom |
| 07 | 66×48 | **Terrain base tiles**: three opaque strips — grass \| dirt/sand \| water (22 px each) |
| 08 | 105×35 | **Villager heads**: brown-haired head frames, several directions/expressions |
| 09 | 34×125 | **Objects/resources**: logs, antlers/bones, baskets (berries, mushrooms), rocks, fish-like/blue item, gold, sparkles, tools |
| 10 | 94×28 | **Rocks**: grey boulder clusters in several sizes |
| 11 | 73×59 | Parchment/stone **UI panel** background with small numerals (7, 9, 4~1, 3~…) — exact screen UNKNOWN |
| 12 | 28×108 | **Effects/shadows**: white swirls, dotted shadow, black oval shadow, two round brown discs (exact use UNKNOWN) |
| 13 | 40×100 | **Villager limbs**: arm/leg segment frames in many poses (skin-tone) |
| 14 | 40×46 | **Villager limbs** (smaller set) + a pair of eyes and red mouth at bottom |
| 15 | 77×72 | **Clouds** (sky background pieces) |
| 16 | 176×30 | **Hills/mountain silhouette** strip (background parallax) |
| 17 | 110×34 | **"PREHISTORIC TRIBES" stone logo** |
| 18 | 35×76 | **Resource piles**: sticks/branches, grey stones, pale bone piles |
| 19 | 57×26 | Small quadruped **animal frames** (yellow/brown) — species UNKNOWN |
| 20 | 37×54 | **Star/sparkle effects** (multi-colour) |
| 21 | 50×38 | **Boar/pig animal frames** (side views + heads) |
| 22 | 84×26 | **Saber-tooth / big-cat animal frames** (orange-brown, fangs visible) |
| 23 | 38×38 | **Deer/antelope animal frames** (brown, pale belly, horns) |
| 24 | 129×28 | **Bitmap font**: A–Z, 0–9, punctuation (yellow) |
| 25 | 70×24 | **Digit strips** ×3 colours (yellow/red/cyan): `0123456789-+` |

Villager rendering is clearly **modular**: bodies `pi0[04]` + heads
`pi0[08]` + limbs `pi0[13]`/`pi0[14]`, portraits `pi0[02]`. Which atlas
region each animation frame uses is still unproven (needs the `pd0`
sprite/frame table traced against these sheets).

## pi9 — villager palette variants (6 PNGs)

Same layouts as pi0 sheets but different palettes (hashes all differ — not
duplicates). Presumably other tribes / enemy villagers / hair-colour sets;
exact assignment UNKNOWN.

| Idx | Size | Variant of |
|---|---|---|
| 00 | 76×111 | `pi0[04]` bodies — orange/dark clothing palette |
| 01 | 105×35 | `pi0[08]` heads — dark-brown hair |
| 02 | 105×35 | `pi0[08]` heads — reddish-brown hair |
| 03 | 105×35 | `pi0[08]` heads — black hair |
| 04 | 40×100 | `pi0[13]` limbs — darker skin tone |
| 05 | 40×46 | `pi0[14]` limbs + eyes — darker skin tone |

## pi8 — story/cutscene art (12 PNGs, loaded lazily on demand)

| Idx | Size | Scene |
|---|---|---|
| 00 | 176×95 | Green valley: mammoth, waterfall, saber-tooth tiger, stream |
| 01 | 176×95 | Same valley frozen/snowy: mammoth, icy waterfall, small birds |
| 02 | 176×95 | Two cavemen at a campfire in a cave |
| 03 | 176×95 | Building a tent (man with rock, woman, village behind) |
| 04 | 176×95 | Hunters/warriors with spears and clubs, angry |
| 05 | 176×95 | Tribe group celebrating by tents |
| 06 | 176×95 | Tribe migrating across desert (snake, skeleton) |
| 07 | 176×95 | Man leaping/fleeing by a volcano, woman watching |
| 08 | 176×95 | Couple talking at a lake with waterfall, small animal |
| 09 | 176×95 | Feast/celebration with drums and meat |
| 10 | 124×140 | Victory: warrior, spear raised, standing on defeated enemy (transparent bg) |
| 11 | 151×110 | Defeat: man tied over a fire being roasted, bones (transparent bg) |

## UI screens & music

| File | Size | What |
|---|---|---|
| `ui/l0.png` | 176×51 | THQ Wireless logo splash |
| `ui/l1.png` | 144×86 | Gear Games logo splash |
| `ui/l2.png` | 176×220 | Title screen (logo, tent, family, saber-tooth cub) |
| `ui/icon.png` | 26×26 | App icon (caveman family) |
| `music/sa.mid` | 26,616 B | Standard MIDI format 1, 6 tracks, 480 ppq; track text "main theme 1-2", dated 2007.12.01 |

## Unknowns / next steps

- `pi0[11]` panel's exact screen, `pi0[12]` discs, `pi0[19]` species,
  pi9 palette→tribe assignment: UNKNOWN.
- Atlas region → tile/entity/frame mapping still needs `pd0` tracing;
  this catalogue is sheet-level only.
- Godot note: palette PNGs import fine; set texture filter to Nearest
  (project already does) to keep pixels crisp.

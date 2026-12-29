# Prehistoric Tribes — building data table (transcription)

Private, Zisan personal fun/education only. Transcribed 2026-12-29 from
`analysis/GAME-STRUCTURE.md` lines 109–127 (§2.5, "সব PROVEN সংখ্যা") for
the Godot code owner to embed by hand. **Transcription only** — no JSON
was put in `game/scripts/`; derived original data stays local.

Type index order matches `decode_stage0.py:BUILDINGS` and the `type` /
`name` fields in `game/assets_local/levels/q*.json` setup buildings:
`armoury, gym, hut, chief_hut, kitchen, range, store, disco, sanctuary,
pia, nursery, tower`.

Cost columns A/B/C are stock[2]/stock[3]/stock[4]. GAME-STRUCTURE §2.5
left the resource order UNKNOWN; the later STAGE0 decode (§1) proved
stock 2 = wood, 3 = stones, 4 = bones, so read A = wood, B = stone,
C = bones. Max level 3. Worker = worker capacity (GAME-STRUCTURE §3.3:
record 80, INFERRED). Mood is per level L1/L2/L3.

| # | type (`name`) | Building | Function | Size (w×h) | HP L1/L2/L3 | Build cost A/B/C (wood/stone/bones) | Upgrade cost A/B/C | Worker | Mood L1/L2/L3 |
|---|---|---|---|---|---|---|---|---|---|
| 0 | `armoury` | Armoury | weapon making | 3×2 | 40/55/70 | 10/5/0 | 20/10/0 | 3 | −1/0/+1 |
| 1 | `gym` | Gym | melee training | 5×4 | 70/100/90 | 15/15/0 | 40/30/0 | 7 | 0/0/0 |
| 2 | `hut` | Hut | rest, procreate, living space +4 (cap 50) | 2×2 | 25/40/90 | 5/10/0 | 15/5/0 | 3 | 0/+2/0 |
| 3 | `chief_hut` | Chief's hut | chief's home | 4×4 | 120/70/90 | 50/50/0 | 30/20/0 | 5 | 0/0/0 |
| 4 | `kitchen` | Kitchen | eating, needs cook | 4×3 | 60/80/90 | 10/20/0 | 30/20/0 | 5 | 0/+2/0 |
| 5 | `range` | Range | throwing training | 6×4 | 70/100/90 | 15/15/0 | 40/30/0 | 7 | 0/0/0 |
| 6 | `store` | Store | resource/weapon storage | 3×3 | 50/70/90 | 18/18/0 | 25/20/0 | 5 | 0/0/0 |
| 7 | `disco` | Disco | mood, needs DJ | 5×4 | 90/110/90 | 10/25/0 | 30/25/0 | 6 | +2/+3/0 |
| 8 | `sanctuary` | Sanctuary | shaman heal/spell | 3×3 | 50/60/90 | 10/0/10 | 0/20/10 | 3 | 0/+1/0 |
| 9 | `pia` | PIA centre | scout training (sees more, hide) | 4×4 | 60/80/90 | 10/15/0 | 30/15/0 | 5 | 0/0/0 |
| 10 | `nursery` | Nursery | child protection | 4×4 | 40/50/90 | 10/5/0 | 20/10/0 | 3 | 0/0/0 |
| 11 | `tower` | Tower | guard, throwing attack | 1×1 | 50/70/90 | 10/10/0 | 10/10/0 | 2 | 0/+1/0 |

Notes carried over from the source (lines 110, 127):

- L3 HP is 90 for every building except armoury (70) — a data oddity in
  the original, not a transcription error. Chief's hut HP also drops
  120 (L1) → 70 (L2) → 90 (L3) as written in the source.
- Traps are types 20–22, not part of the 12: net 10/0/0, spring 10/5/0,
  pit 5/10/0 (damage/radius UNKNOWN). Construction proxy types 12–19;
  types 23–25 UNKNOWN. "13 buildings" in marketing counts the sandpit,
  probably the range's old name (INFERRED).
- Repair/upgrade cost is progressive; demolish exists (no numbers in
  the source section).

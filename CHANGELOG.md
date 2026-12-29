# Changelog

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

# Prehistoric Tribes Mod

Private fan modding project for the classic Java ME game **Prehistoric Tribes** (THQ Wireless / Gear Games, 2008), led by Waiz Kuruni Ahmed Zisan.

Goal: keep the original engine, logic, content and graphics exactly as they are, and add new level content on top — new scenarios, enemies, habits and map sizes, planned level by level.

## Bring your own game

This repository contains **only our own work**: documentation, analysis, tools and mod data we create. It does **not** contain the original game JAR, graphics, music, text or decompiled code. Prehistoric Tribes is © 2008 THQ Wireless Inc.; "abandonware" is not a legal status.

To build/play you need your own copy of the original JAR:

1. Put your JAR in `original/` (it is git-ignored and will never be committed).
2. Reference build used for analysis: v0.0.20, 408 KB, MIDP-2.0 / CLDC-1.0,
   SHA-256 `7d9047c76f923c02fb49b96bb2fdf6a2faf15df197050ec6a0bead1a3d274864`.

## Status

- [x] Step 1: full game/level structure study — see `docs/GAME-STRUCTURE.md`
- [ ] Level-wise change plan (scenario, enemy, new habits, map size)
- [ ] Mod tools adapted to the v0.0.20 build
- [ ] New level content
- [ ] APK / .exe build (last step)

## Docs

- `docs/GAME-STRUCTURE.md` — per-level structure, systems, data architecture, changeability map
- `docs/PLAN.md` — level-wise change plan (to be filled in)

## Private use only - not open source

This is a **private** project for the owner's personal fun and education only.
It is **not open source** and **not commercial**. No one may use, copy,
modify, distribute or build upon anything in this repository without the
owner's written permission. See `LICENSE`.

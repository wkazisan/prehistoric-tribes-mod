# Prehistoric Tribes — desktop rewrite (private)

Private fan rewrite for Zisan's personal fun and education only.
Not open source, not commercial. Original game © 2008 THQ Wireless / Gear Games.

## Assets (bring your own JAR)

Original sprites/music are **never committed to git**. Extract them from
your own JAR into `game/assets_local/` (gitignored):

```
assets_local/
  mapping.json      {"terrain": {"0": "res://assets_local/sprites/...png"},
                     "villager": "res://assets_local/sprites/...png"}
  sprites/pi0/00.png ...
  music/
```

Without `assets_local/` the game still runs with flat placeholder colours.

## Run

Open this folder in Godot 4.x and press Play, or:

```
godot --path game
```

Controls: left-click select villager, right-click move, mouse edge /
WASD / arrows / middle-drag scroll, wheel zoom.

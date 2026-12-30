class_name PTSavegame
extends RefCounted
## Save serialisation helpers (version 2 format kept).

const VERSION := 2

static func ser(v):
	if v is Vector2:
		return [v.x, v.y]
	if v is Vector2i:
		return [v.x, v.y]
	if v is Dictionary:
		var o := {}
		for k in v.keys():
			# Transient pathfinding cache is never saved.
			if str(k) in ["path", "path_dest", "path_i", "stuck_t", "stuck_from"]:
				continue
			o[str(k)] = ser(v[k])
		return o
	if v is Array:
		return v.map(func(x): return ser(x))
	return v

static func deser_pos(a) -> Vector2:
	return Vector2(float(a[0]), float(a[1])) if a is Array and a.size() >= 2 else Vector2.ZERO

static func valid(data) -> bool:
	return data is Dictionary and int(data.get("version", 0)) == VERSION

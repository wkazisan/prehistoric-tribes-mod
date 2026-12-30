class_name PTBuildings
extends RefCounted
## Building capacity / placement rules. Inside capacity (rec138)
## is separate from worker-assignment cap (rec80).

static func can_enter(occupants: int, inside_cap: int) -> bool:
	return occupants < inside_cap

static func can_assign_worker(assigned: int, worker_cap: int) -> bool:
	return assigned < worker_cap

static func footprints_overlap(a_tile: Vector2i, a_w: int, a_h: int,
		b_tile: Vector2i, b_w: int, b_h: int) -> bool:
	return Rect2i(a_tile, Vector2i(a_w, a_h)).intersects(
		Rect2i(b_tile, Vector2i(b_w, b_h)))

static func housing_ok(residents: int, cap: int = 10) -> bool:
	return residents <= cap  # PLAN hut capacity 10

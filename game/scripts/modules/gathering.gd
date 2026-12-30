class_name PTGathering
extends RefCounted
## Gathering yields/caps. Cargo = labour+2 capped 3 (original);
## carcass meat pile 25/15/15 by species, rots to bones 15.

const NODE_CAPS := [20, 20, 20, 15, 25]

static func cargo_amount(labour_skill: int, chief_aura: bool) -> int:
	var n := labour_skill + 2
	if chief_aura:
		n = int(round(float(n) * 1.5))
	return mini(3, maxi(1, n))

static func carcass_meat(kind: String) -> int:
	return 25 if kind in ["deer", "cow", "buffalo"] else 15

static func bones_yield() -> int:
	return 15

static func leather_yield(kind: String) -> int:
	return 2 if kind in ["cow", "buffalo", "goat"] else 1

static func node_cap(node_type: int) -> int:
	return int(NODE_CAPS[clampi(node_type, 0, NODE_CAPS.size() - 1)])

static func tree_falls(wear_cycles: int) -> bool:
	return wear_cycles >= 4

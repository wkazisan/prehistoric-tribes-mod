class_name PTCombat
extends RefCounted
## Combat numbers from original tables (rec102 weapon bonus,
## rec124 skill table, distance-class falloff, chief aura x3/2).

const REC124 := [1, 1, 1, 2, 2, 3, 3, 4, 6, 8]
const TILE_W := 22.0

static func melee_raw(melee_skill: int, weapon_bonus: int) -> float:
	return float(REC124[clampi(melee_skill, 0, 9)] + weapon_bonus)

static func throw_raw(throwing_skill: int, weapon_bonus: int, defence_roll: int) -> float:
	# (throwing/3 + rec102[weapon]) x roll/10; defence 9 still, 5 moving.
	return float(throwing_skill / 3 + weapon_bonus) * float(defence_roll) / 10.0

static func resolve(raw: float, chief_aura: bool, is_building: bool,
		inside_building: bool, dist_px: float, shield: bool = false) -> float:
	var dmg := raw
	if chief_aura:
		dmg *= 1.5
	if is_building:
		dmg = dmg / 2.0 if dmg > 1.0 else dmg
	elif inside_building:
		dmg *= 0.5
	var dclass := int(dist_px / (10.0 * TILE_W))
	dmg = dmg / float(dclass + 1)
	if dmg < 1.0:
		return 0.0
	if shield:
		dmg *= 0.55  # PLAN shield, invented factor (labelled)
	return dmg

static func attack_range_tiles(melee_skill: int, weapon: String) -> float:
	# Original clamp(3 + melee/2, 3, 7); bow +2 invented (PLAN).
	var t := clampf(3.0 + float(melee_skill) / 2.0, 3.0, 7.0)
	if weapon == "bow":
		t += 2.0
	return t

static func flight_time(dist_px: float) -> float:
	return clampf(dist_px / 270.0, 0.35, 0.95)

static func arc_height(gravity: float, f: float) -> float:
	return gravity * 1.6 * f * (1.0 - f) * 4.0 * 0.25

class_name PTEnemy
extends RefCounted
## Enemy gates: Zisan 40-year no-attack rule, breeding cooldown
## rec273/274, population gate rec275/276, wave size formula.

const REC273 := [0, 40, 35, 0, 30, 25, 20, 25, 25, 25, 25, 20]
const REC274 := [0, 15, 10, 0, 18, 15, 10, 18, 18, 18, 20, 18]
const REC275 := [0, 15, 20, 0, 25, 30, 40, 35, 35, 35, 35, 35]
const REC276 := [0, 20, 30, 0, 30, 35, 45, 40, 40, 40, 40, 40]

static func wave_allowed(level_elapsed_sec: float, level_idx: int, captured: bool) -> bool:
	# No enemy attack before year 40 (1 min = 1 year); level 4
	# capture-defend waves are that level's design, exempt.
	if level_elapsed_sec < 40.0 * 60.0 and not (level_idx == 3 and captured):
		return false
	return true

static func breed_cooldown_seconds(tribe: int, q: int, difficulty: int) -> float:
	if tribe == 0:
		return 37.5  # player 750 ticks / 20
	var table: Array = REC274 if difficulty == 1 else REC273
	var rec: int = int(table[q]) if q >= 0 and q < 12 else 25
	if rec <= 0:
		rec = 25
	return float(rec) * 50.0 / 20.0

static func pop_gate(tribe: int, q: int, difficulty: int) -> int:
	if tribe == 0 or q < 0 or q >= 12:
		return 999
	var g: int = int((REC276 if difficulty == 1 else REC275)[q])
	return g if g > 0 else 999

static func wave_size(x: int, rand_part: int) -> int:
	# Original: x/2 + rand(x+1), at least 1.
	return maxi(1, x / 2 + rand_part)

static func breeding_ok(mother_mood: float, spouse_mood: float, pairs: int,
		hut_inside: int, population: int, gate: int) -> bool:
	return mother_mood >= 75.0 and spouse_mood >= 75.0 and pairs < 10 \
		and hut_inside <= 1 and population < gate

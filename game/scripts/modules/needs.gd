class_name PTNeeds
extends RefCounted
## Hunger / tiredness / mood — exact periods from original code
## (MAIN-CODE-MAP: rec50/rec52 drain, rec51 mood, 127 = no drain).
## 20 ticks/sec in original; values are 0..99.

static func periods(task: String) -> Vector2:
	# (hunger_period, tired_period) in original ticks.
	if task in ["fight", "hunt", "slaughter", "flee", "carry"]:
		return Vector2(35, 45)
	if task in ["idle", "move", "story", "bath", "wedding", "funeral", "quarrel"]:
		return Vector2(100, 120)
	if task in ["disco", "shop", "pray", "heal", "craft", "herd", "guard"]:
		return Vector2(80, 120)
	if task in ["train", "scout"]:
		return Vector2(50, 70)
	if task == "cook":
		return Vector2(120, 90)
	if task in ["sleep", "eat"]:
		return Vector2(127, 127)
	return Vector2(65, 90)  # gathering / building / default work

static func drain(task: String, dt: float, tribe: int) -> Vector2:
	# Amount subtracted from (hunger, tired) this frame.
	# Enemy drains 5x slower (original).
	var p := periods(task)
	var slow := 5.0 if tribe > 0 else 1.0
	var h := 0.0 if p.x >= 127.0 else dt * 20.0 / p.x / slow
	var t := 0.0 if p.y >= 127.0 else dt * 20.0 / p.y / slow
	return Vector2(h, t)

static func mood_task_delta(task: String) -> float:
	if task in ["fight", "hunt", "slaughter"]:
		return -3.0
	if task == "sleep":
		return 5.0
	if task in ["idle", "disco", "story", "bath", "wedding"]:
		return 3.0
	if task in ["shop", "pray", "funeral"]:
		return 2.0
	return -1.0

static func mood_delta(task: String, building_bonus: float, hunger: float,
		tired: float, homeless_adult: bool, early_level: bool, enemy: bool) -> float:
	# Per 32 ticks (1.6 s). Caller scales by dt/1.6.
	var d := mood_task_delta(task) + building_bonus
	if hunger < 20.0:
		d -= 1.0
	if tired < 20.0:
		d -= 1.0
	if d < 0.0 and homeless_adult:
		d -= 3.0
	if early_level:
		d += 1.0
	if enemy:
		d += 1.0
	return d

static func need_threshold(mood: float) -> float:
	# Sleep/eat at <=20, or <=50 when mood has collapsed (<=5).
	return 50.0 if mood <= 5.0 else 20.0

static func order_refused(mood: float) -> bool:
	# Original t(): player order refused when mood < 10.
	return mood < 10.0

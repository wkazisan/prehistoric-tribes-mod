class_name PTVillagerAI
extends RefCounted
## Work rate / skills / age cap (original J() progress, rec98).

static func skill_name(task: String) -> String:
	match task:
		"cook":
			return "cook"
		"craft", "bridge", "trap":
			return "armourer"
		"disco", "shop":
			return "dj"
		"heal", "medicine", "spell", "pray":
			return "shaman"
		"guard":
			return "guard"
		"scout":
			return "scout"
		"fight", "hunt", "slaughter":
			return "melee"
		_:
			return "labour"

static func work_rate(skill: int, task: String, chief_near: bool,
		low_chief_near: bool, pride: bool) -> float:
	var base := 4.0 if task in ["cook", "heal"] else 2.0
	var r := (float(skill) + base) / 5.0
	var civil := task not in ["fight", "hunt", "slaughter", "guard", "scout"]
	if civil and chief_near:
		r *= 1.5
	elif civil and low_chief_near:
		r *= 1.25  # PLAN zamindari aura (labelled)
	if pride:
		r *= 1.15
	return r

static func age_hp_cap(age: float) -> float:
	var a := int(age)
	if a <= 49:
		return 99.0
	if a >= 100:
		return 0.0
	var anchors := [[49, 99], [60, 88], [70, 72], [80, 52], [90, 28], [99, 1], [100, 0]]
	for i in anchors.size() - 1:
		if a >= anchors[i][0] and a <= anchors[i + 1][0]:
			var f := float(a - anchors[i][0]) / float(anchors[i + 1][0] - anchors[i][0])
			return lerpf(float(anchors[i][1]), float(anchors[i + 1][1]), f)
	return 99.0

static func can_work(age: float) -> bool:
	return age >= 12.0  # children cannot work (original)

static func can_marry(age: float) -> bool:
	return age >= 14.0  # PLAN marriage age

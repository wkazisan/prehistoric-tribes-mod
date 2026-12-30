class_name PTAnimals
extends RefCounted
## Animal species (original 3 species + PLAN livestock).
## Species: deer HP20 dmg0 flees, boar HP30 dmg2, tiger HP50 bite 2-4.

static func stats(kind: String) -> Dictionary:
	match kind:
		"deer":
			return {"hp": 20.0, "dmg": 0.0, "speed": 34.0, "flees": true}
		"boar":
			return {"hp": 30.0, "dmg": 2.0, "speed": 30.0, "flees": true}
		"tiger", "saber":
			return {"hp": 50.0, "dmg": 4.0, "speed": 34.0, "flees": false}
		"cow", "buffalo":
			return {"hp": 40.0, "dmg": 0.0, "speed": 22.0, "flees": false}
		"goat":
			return {"hp": 20.0, "dmg": 0.0, "speed": 26.0, "flees": true}
		_:
			return {"hp": 20.0, "dmg": 0.0, "speed": 22.0, "flees": true}

static func should_flee(kind: String, hunter_dist: float, hunter_task: String) -> bool:
	return kind in ["deer", "boar", "small"] and hunter_dist < 105.0 \
		and hunter_task in ["hunt", "fight", "slaughter"]

static func flee_speed(kind: String, fleeing: bool) -> float:
	if fleeing:
		return 52.0
	return float(stats(kind)["speed"])

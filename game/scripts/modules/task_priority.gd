class_name PTTaskPriority
extends RefCounted
## Villager decision priority (original, VILLAGERS.md):
## death/disease > player order (refused mood<10) > pairing >
## sleep (<=20) > eating (<=20) > disco (mood<=30) > treatment >
## previous work > idle. This module decides only the needs
## interrupt; disease/fleeing are handled before it in main.

const PROTECTED := ["eat", "sleep", "fight", "flee", "hunt", "carry"]

static func decide(task: String, player_order: bool, hunger: float,
		tired: float, mood: float, eat_blocked: bool = false) -> String:
	# Returns "sleep" / "eat" / "disco" / "quit" / "" (keep task).
	if task in PROTECTED or player_order:
		return ""
	var need_at := 50.0 if mood <= 5.0 else 20.0
	if tired <= need_at:
		return "sleep"
	if hunger <= need_at and not eat_blocked:
		return "eat"
	if mood <= 30.0 and task == "idle":
		return "disco"
	if mood <= 5.0 and task not in ["idle", "sleep", "eat", "disco"]:
		return "quit"  # no disco available is checked by caller
	return ""

static func is_civil(task: String) -> bool:
	return task not in ["fight", "hunt", "slaughter", "guard", "scout"]

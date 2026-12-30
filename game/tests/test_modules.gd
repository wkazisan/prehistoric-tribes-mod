extends SceneTree
## fix-v13 modular tests: each system separately, then in-game.
const Needs = preload("res://scripts/modules/needs.gd")
const TaskPriority = preload("res://scripts/modules/task_priority.gd")
const Pathfinding = preload("res://scripts/modules/pathfinding.gd")
const Combat = preload("res://scripts/modules/combat.gd")
const Gathering = preload("res://scripts/modules/gathering.gd")
const VillagerAI = preload("res://scripts/modules/villager_ai.gd")
const BuildingsMod = preload("res://scripts/modules/buildings_mod.gd")
const EnemyMod = preload("res://scripts/modules/enemy.gd")
const AnimalsMod = preload("res://scripts/modules/animals.gd")
const Savegame = preload("res://scripts/modules/savegame.gd")

func _init() -> void:
	create_timer(120.0).timeout.connect(func(): print("MODULE TEST TIMEOUT"); quit(2))
	# --- needs ---
	assert(Needs.periods("fight") == Vector2(35, 45), "fight drain periods")
	assert(Needs.periods("sleep") == Vector2(127, 127), "sleep no drain")
	assert(Needs.drain("sleep", 1.0, 0) == Vector2.ZERO, "sleep drain zero")
	assert(Needs.drain("wood", 1.0, 1).x < Needs.drain("wood", 1.0, 0).x, "enemy 5x slower")
	assert(Needs.need_threshold(50) == 20.0 and Needs.need_threshold(5) == 50.0, "need threshold")
	assert(Needs.order_refused(9) and not Needs.order_refused(10), "mood<10 refuse")
	assert(Needs.mood_delta("sleep", 0, 99, 99, false, false, false) == 5.0, "sleep mood +5")
	assert(Needs.mood_delta("fight", 0, 10, 10, true, false, false) == -8.0, "fight/hungry/tired/homeless mood")
	print("PASS needs")
	# --- task priority ---
	assert(TaskPriority.decide("wood", false, 99, 10, 50) == "sleep", "sleep before eat/work")
	assert(TaskPriority.decide("wood", false, 10, 99, 50) == "eat", "eat interrupt")
	assert(TaskPriority.decide("wood", true, 0, 0, 50) == "", "player order protected")
	assert(TaskPriority.decide("hunt", false, 0, 0, 50) == "", "hunt protected")
	assert(TaskPriority.decide("idle", false, 99, 99, 20) == "disco", "disco mood<=30")
	assert(TaskPriority.decide("wood", false, 99, 99, 3) == "quit", "mood collapse quit")
	print("PASS task_priority")
	# --- pathfinding: wall with one gap, must route through gap ---
	var wall := {}
	for y in 20:
		if y != 15:
			wall[10 + y * 20] = true
	var blocked := func(x: int, y: int) -> bool: return wall.has(x + y * 20)
	var path: Array = Pathfinding.find_path(Vector2i(2, 2), Vector2i(18, 2), 20, 20, blocked)
	assert(path.size() > 16, "path around wall exists")
	assert(Vector2i(10, 15) in path, "path uses the gap")
	for t in path:
		assert(not wall.has(t.x + t.y * 20), "path never through wall")
	var sealed := func(x: int, y: int) -> bool: return x == 10
	assert(Pathfinding.find_path(Vector2i(2, 2), Vector2i(18, 2), 20, 20, sealed).is_empty(),
		"sealed wall unreachable, no fake path")
	var goal_blocked: Array = Pathfinding.find_path(Vector2i(2, 2), Vector2i(10, 2), 20, 20, blocked)
	assert(not goal_blocked.is_empty(), "blocked goal retargets to neighbour")
	assert(Pathfinding.stuck(1.0, 2.0) and not Pathfinding.stuck(50.0, 2.0), "stuck detection")
	print("PASS pathfinding")
	# --- combat / gathering / ai / buildings / enemy / animals / save ---
	assert(Combat.melee_raw(9, 3) == 11.0, "melee rec124+weapon")
	assert(Combat.resolve(10, false, true, false, 0) == 5.0, "building half damage")
	assert(Combat.resolve(1, false, false, false, 500) == 0.0, "distance falloff no damage")
	assert(Combat.resolve(10, true, false, false, 0) == 15.0, "chief aura x1.5")
	assert(Gathering.cargo_amount(9, true) == 3, "cargo cap 3")
	assert(Gathering.carcass_meat("deer") == 25 and Gathering.carcass_meat("boar") == 15, "carcass yield")
	assert(VillagerAI.skill_name("cook") == "cook" and VillagerAI.skill_name("wood") == "labour", "skill map")
	assert(VillagerAI.age_hp_cap(30) == 99.0 and VillagerAI.age_hp_cap(100) == 0.0, "age hp cap")
	assert(not VillagerAI.can_work(11) and VillagerAI.can_work(12), "child cannot work")
	assert(BuildingsMod.can_enter(9, 10) and not BuildingsMod.can_enter(10, 10), "hut cap 10")
	assert(BuildingsMod.footprints_overlap(Vector2i(0, 0), 4, 2, Vector2i(3, 0), 4, 2), "overlap")
	assert(not EnemyMod.wave_allowed(10 * 60, 0, false), "no wave before year 40")
	assert(EnemyMod.wave_allowed(41 * 60, 0, false), "wave after year 40")
	assert(EnemyMod.wave_allowed(60, 3, true), "level4 waves exempt")
	assert(EnemyMod.breed_cooldown_seconds(0, 0, 0) == 37.5, "player breed 750 ticks")
	assert(EnemyMod.breeding_ok(80, 80, 0, 1, 5, 15), "breeding rules pass")
	assert(not EnemyMod.breeding_ok(80, 50, 0, 1, 5, 15), "breeding mood gate")
	assert(AnimalsMod.should_flee("deer", 50, "hunt"), "deer flees hunter")
	assert(not AnimalsMod.should_flee("tiger", 50, "hunt"), "tiger does not flee")
	assert(Savegame.valid({"version": 2}) and not Savegame.valid({"version": 1}), "save version")
	var serd: Dictionary = Savegame.ser({"pos": Vector2(3, 4), "path": [1], "task": "wood"})
	assert(serd["pos"] == [3.0, 4.0] and not serd.has("path"), "save ser strips path cache")
	print("PASS combat/gathering/ai/buildings/enemy/animals/save")

	# --- in-game systems, one by one ---
	var main = load("res://Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	main.start_level(11)
	main.animals.clear()
	main.timers["event"] = 99999.0
	main.timers["psych"] = 99999.0
	var adult = null
	for v in main.villagers:
		if v["tribe"] == 0 and v["age"] >= 14:
			adult = v
			break
	# path around building (A* in game)
	var hut = null
	for b in main.buildings:
		if b["tribe"] == 0 and b["type"] == "chief_hut":
			hut = b
			break
	adult["pos"] = hut["pos"] + Vector2(-170, 0)
	adult["mood"] = 99
	var dest: Vector2 = hut["pos"] + Vector2(170, 0)
	main.selected_list = [adult["id"]]
	main._order_at(dest)
	var crossed := false
	for i in 900:
		main._process(1.0 / 30.0)
		if not main._building_block(adult["pos"], dest).is_empty():
			crossed = true
		if adult["pos"].distance_to(dest) < 20:
			break
	assert(not crossed, "A* never through house")
	assert(adult["pos"].distance_to(dest) < 60, "A* arrives around house")
	print("PASS in-game pathfinding")
	# wood end-to-end
	main.start_level(11)
	main.timers["event"] = 99999.0
	main.timers["psych"] = 99999.0
	var chopper = null
	for v in main.villagers:
		if v["tribe"] == 0 and v["age"] >= 14:
			chopper = v
			break
	chopper["mood"] = 99
	chopper["hunger"] = 99
	chopper["tired"] = 99
	main.selected_list = [chopper["id"]]
	main._action_order("wood")
	assert(chopper["task"] == "wood", "wood order")
	var wood0: int = int(main.stocks[0]["wood"])
	for i in 3600:
		main._process(1.0 / 30.0)
		if int(main.stocks[0]["wood"]) > wood0:
			break
	assert(int(main.stocks[0]["wood"]) > wood0, "wood chopped+deposited")
	print("PASS in-game wood ", wood0, "->", main.stocks[0]["wood"])
	# hunt
	main.start_level(11)
	var hunter = null
	for v in main.villagers:
		if v["tribe"] == 0 and v["age"] >= 14:
			hunter = v
			break
	hunter["mood"] = 99
	hunter["weapon"] = "spear"
	var prey = main._add_animal("deer", hunter["pos"] + Vector2(55, 0), -1)
	main.selected_list = [hunter["id"]]
	main._order_at(prey["pos"] + Vector2(0, -10))
	assert(hunter["task"] == "hunt", "hunt order")
	var php: float = prey["hp"]
	for i in 900:
		main._process(1.0 / 30.0)
		if not prey["alive"]:
			break
	assert(not prey["alive"] or prey["hp"] < php, "hunt damages prey")
	print("PASS in-game hunt")
	# eat + sleep via needs priority
	main.start_level(11)
	main.animals.clear()
	var v1 = null
	for v in main.villagers:
		if v["tribe"] == 0 and v["age"] >= 14:
			v1 = v
			break
	for v in main.villagers:
		v["hunger"] = 99
		v["tired"] = 99
		v["mood"] = 99
	main.stocks[0]["cooked"] = 5
	v1["task"] = "idle"
	v1["player_order"] = false
	v1["tired"] = 5
	main._update_villagers(0.05)
	assert(v1["task"] == "sleep", "tired -> sleep task")
	v1["task"] = "idle"
	v1["tired"] = 99
	v1["hunger"] = 5
	main._update_villagers(0.05)
	assert(v1["task"] == "eat", "hungry -> eat task")
	print("PASS in-game eat/sleep priority")
	# assign-enter building
	main.start_level(11)
	var ki: int = main._add_building("kitchen", 0, Vector2i(30, 30), 1, true)
	var kitchen = main.buildings[ki]
	var cook = null
	for v in main.villagers:
		if v["tribe"] == 0 and v["age"] >= 14 and v["role"] not in ["chief", "father"]:
			cook = v
			break
	cook["mood"] = 99
	cook["pos"] = kitchen["pos"] + Vector2(-120, 0)
	main._assign_worker(cook, kitchen)
	assert(cook["task"] == "cook", "assign cook task")
	for i in 600:
		main._process(1.0 / 30.0)
		if int(cook.get("inside", -1)) == int(kitchen["id"]):
			break
	assert(int(cook.get("inside", -1)) == int(kitchen["id"]), "assigned worker enters building")
	print("PASS in-game assign-enter")
	# fight damage + birth
	var foe = main._add_villager(1, cook["pos"] + Vector2(15, 0), 25, true)
	cook["weapon"] = "club"
	cook["cooldown"] = 0
	main._set_task(cook, "fight", foe["pos"], foe["id"])
	var fhp: float = foe["hp"]
	main._combat(cook, 0.05)
	assert(foe["hp"] < fhp, "melee fight damages")
	var mother = null
	for v in main.villagers:
		if v["tribe"] == 0 and v["gender"] == "F" and v["age"] >= 14:
			mother = v
			break
	var pop0: int = main._count_tribe(0)
	main._birth(mother)
	assert(main._count_tribe(0) == pop0 + 1, "birth adds villager")
	print("PASS in-game fight/birth")
	# save/load round-trip with path cache present
	cook["path"] = [Vector2(1, 2)]
	main.save_game(6)
	main.load_game(6)
	assert(main.in_game, "save/load round-trip")
	print("PASS in-game save/load")
	# Q BUILD menu style (screenshot): parchment, yellow title, 5 icons
	main._toggle_toolbar()
	assert(main.q_menu_panel.visible, "Q menu opens")
	assert(main.q_menu_title.text == "BUILD", "Q menu BUILD title")
	main._toggle_toolbar()
	assert(not main.q_menu_panel.visible, "Q menu closes")
	print("PASS Q build menu")
	print("MODULE TESTS ALL PASS")
	quit(0)

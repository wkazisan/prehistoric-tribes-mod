extends SceneTree
func _init() -> void:
	var scene: PackedScene = load("res://Main.tscn")
	var main = scene.instantiate()
	root.add_child(main)
	await process_frame
	assert(main.LEVELS.size()==20, "20 levels")
	main.start_level(11)
	await process_frame
	assert(main.map_w==256 and main.map_h==256, "q11 4x map")
	assert(main._count_tribe(0)>10, "player villagers")
	assert(main._find_building(0,"church")>=0, "church")
	assert(main._find_building(0,"byre")>=0, "byre")
	assert(main.animals.size()>10, "animals")
	# select + order + simulate
	var c: Vector2 = main._village_center(0)
	main._select_box(c-Vector2(500,500),c+Vector2(500,500))
	assert(main.selected_list.size()>0, "drag select")
	main._action_order("wood")
	for i in 240:
		main._process(1.0/30.0)
	# marriage, spell, save/load, other levels
	main.start_level(3)
	assert(main._count_tribe(0)>=10, "level4 10 people")
	main.start_level(12)
	assert(main._count_tribe(1)>0, "new map enemy")
	main.save_game(6)
	main.load_game(6)
	assert(main.in_game, "save/load")
	# scale test
	main.start_level(11)
	for i in 900:
		main._add_villager(0, main._village_center(0), 25, false)
	var t0 := Time.get_ticks_msec()
	for i in 30:
		main._process(1.0/30.0)
	print("TESTS PASS levels=20 villagers=", main.villagers.size(), " sim30_ms=", Time.get_ticks_msec()-t0)
	quit(0)

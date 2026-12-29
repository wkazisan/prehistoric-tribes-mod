extends SceneTree
## Headless logic tests: godot --headless --path game --script tests/run_tests.gd

func _init() -> void:
	var scene: PackedScene = load("res://Main.tscn")
	var main = scene.instantiate()
	root.add_child(main)
	await process_frame
	assert(main.terrain.size() == 384 * 384, "map size")
	assert(main.v_pos.size() == 24, "starting villagers")
	# Select + move order
	main._select_at(main.v_pos[0])
	assert(main.selected == 0, "select villager")
	var before: Vector2 = main.v_pos[0]
	main.v_target[0] = before + Vector2(200, 0)
	main.v_has_target[0] = true
	for i in 60:
		main._process(1.0 / 60.0)
	assert(main.v_pos[0].x > before.x + 30.0, "villager walks to target")
	# Drag box selection + group move
	var c: Vector2 = main.v_pos[0]
	main._select_box(c - Vector2(500, 500), c + Vector2(500, 500))
	assert(main.selected_list.size() == 24, "drag box selects all in box")
	main._order_move(c + Vector2(300, 0))
	for i in main.selected_list:
		assert(main.v_has_target[i], "group move order")
	# Walk animation: direction + frame advance with distance
	assert(main._dir_of(Vector2(1, 0)) == 0, "dir right")
	assert(main._dir_of(Vector2(0, 1)) == 2, "dir down")
	assert(main._dir_of(Vector2(-1, 0)) == 4, "dir left")
	assert(main._dir_of(Vector2(0, -1)) == 6, "dir up")
	var walk0: float = main.v_walk[0]
	for i in 30:
		main._process(1.0 / 60.0)
	assert(main.v_walk[0] > walk0 + 10.0, "walk distance advances frames")
	assert(main.villager_frames["male"].size() == 8, "8 directions loaded")
	assert(main.villager_frames["female"][2][1] != null, "female frames loaded")
	# Scale: 1000 villagers update cost
	main._spawn_villagers(976)
	assert(main.v_pos.size() == 1000, "1000 villagers")
	for i in main.v_pos.size():
		main.v_target[i] = main.v_pos[i] + Vector2(300, 100)
		main.v_has_target[i] = true
	var t0 := Time.get_ticks_msec()
	for i in 60:
		main._process(1.0 / 60.0)
	var ms := Time.get_ticks_msec() - t0
	print("TESTS PASS map=384x384 villagers=1000 update60frames_ms=", ms)
	quit(0)

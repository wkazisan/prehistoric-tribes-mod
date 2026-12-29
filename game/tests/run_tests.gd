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

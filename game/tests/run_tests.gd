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
	# unassigned player villagers stand still (29 Dec)
	main.start_level(11)
	var idle_pos := {}
	for v in main.villagers:
		if v["tribe"]==0:
			v["task"]="idle"; v["hunger"]=99; v["tired"]=99; v["mood"]=99
			idle_pos[v["id"]]=v["pos"]
	for i in 300:
		main._process(1.0/30.0)
	for v in main.villagers:
		if idle_pos.has(v["id"]) and v["alive"]:
			assert(v["pos"].distance_to(idle_pos[v["id"]])<1.0, "idle stands still")
	# minimap click jumps camera (clamped)
	main.minimap.size=Vector2(172,172)
	main._minimap_jump(Vector2(172,172))
	assert(main.camera.position.x>main.map_w*22*0.5, "minimap jump")
	# hunt order: select villager, right-click animal -> chase/attack
	main.start_level(11)
	var hunter = null
	for v in main.villagers:
		if v["tribe"]==0 and v["age"]>=14: hunter=v; break
	var prey = main._add_animal("deer", hunter["pos"]+Vector2(60,0), -1)
	hunter["mood"]=99; hunter["weapon"]="spear"
	main.selected_list=[hunter["id"]]
	main._order_at(prey["pos"]+Vector2(0,-10))
	assert(hunter["task"]=="hunt", "hunt order assigned")
	var prey_hp: float = prey["hp"]
	for i in 600:
		main._process(1.0/30.0)
		if not prey["alive"]: break
	assert(not prey["alive"] or prey["hp"]<prey_hp, "hunt damages prey")
	# building collision: walk around chief hut, never through it
	var hut = null
	for b in main.buildings:
		if b["tribe"]==0 and b["type"]=="chief_hut": hut=b; break
	var walker = hunter
	walker["task"]="idle"; walker["pos"]=hut["pos"]+Vector2(-160,0)
	var dest: Vector2 = hut["pos"]+Vector2(160,0)
	main.selected_list=[walker["id"]]
	main._order_at(dest)
	var crossed := false
	for i in 900:
		main._process(1.0/30.0)
		if not main._building_block(walker["pos"], dest).is_empty(): crossed=true
		if walker["pos"].distance_to(dest)<20: break
	assert(not crossed, "never walks through house")
	assert(walker["pos"].distance_to(dest)<30, "paths around house")
	# enemy does not attack before year 40
	main.start_level(12)
	main.level_elapsed=0.0
	main._send_wave(1,5)
	assert(not main.wave_active, "no wave before year 40")
	main.level_elapsed=41.0*60.0
	main._send_wave(1,3)
	assert(main.wave_active, "wave allowed after year 40")
	# housing distributed across huts, capacity 10
	main.start_level(11)
	var homes := {}
	for v in main.villagers:
		if v["tribe"]==0:
			var h = main._home_for(v)
			if not h.is_empty(): homes[h["id"]] = int(homes.get(h["id"],0))+1
	for k in homes.keys():
		assert(homes[k]<=10, "hut capacity 10")
	print("HOMES ", homes)
	# scale test
	main.start_level(11)
	for i in 900:
		main._add_villager(0, main._village_center(0), 25, false)
	var t0 := Time.get_ticks_msec()
	for i in 30:
		main._process(1.0/30.0)
	print("TESTS PASS levels=20 villagers=", main.villagers.size(), " sim30_ms=", Time.get_ticks_msec()-t0)
	quit(0)

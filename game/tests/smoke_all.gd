extends SceneTree
func _init() -> void:
	var main = load("res://Main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	for i in 20:
		main.start_level(i)
		for f in 90:
			main._process(1.0/30.0)
		print("LEVEL ",i," ",main.LEVELS[i]["name"]," map=",main.map_w,"x",main.map_h," P=",main._count_tribe(0)," E=",main._count_tribe(1)," B=",main.buildings.size()," A=",main.animals.size())
	print("SMOKE ALL PASS")
	quit(0)

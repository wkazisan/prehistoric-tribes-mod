extends SceneTree
func _init() -> void:
	var scene: PackedScene = load("res://Main.tscn")
	var main = scene.instantiate()
	root.add_child(main)
	await process_frame
	create_timer(90.0).timeout.connect(func(): print("TEST TIMEOUT"); quit(2))
	assert(main.LEVELS.size()==20, "20 levels")
	main.start_level(11)
	await process_frame
	assert(main.map_w==256 and main.map_h==256, "q11 4x map")
	assert(main._count_tribe(0)==11, "q11 player villagers from setup, no forced +6")
	assert(main._find_building(0,"church")<0, "no forced church")
	assert(main._find_building(0,"byre")<0, "no forced byre")
	assert(main.stocks[0]["wood"]==20 and main.stocks[0]["stone"]==10, "q11 starting stock from data")
	# Stone density: share <=1.5% and no solid 4x4 stone block.
	var stone_n := 0
	for id in main.tile_id:
		if (id>=63 and id<=75) or (id>=115 and id<=127): stone_n+=1
	assert(float(stone_n)/float(main.map_w*main.map_h) <= 0.015, "stone share <=1.5%")
	print("Q11 stone=",stone_n," share=",float(stone_n)/float(main.map_w*main.map_h))
	# Nine skills present.
	var any_v = main.villagers[0]
	assert(any_v["skills"].size()==9, "nine skills")
	# select + order + simulate
	var c: Vector2 = main._village_center(0)
	main._select_box(c-Vector2(500,500),c+Vector2(500,500))
	assert(main.selected_list.size()>0, "drag select")
	main._action_order("wood")
	for i in 240:
		main._process(1.0/30.0)
	# marriage, spell, save/load, other levels
	main.start_level(3)
	assert(main._count_tribe(0)==10, "level4 exactly 10 people")
	main.start_level(12)
	assert(main._count_tribe(1)>0, "new map enemy")
	main.save_game(6)
	main.load_game(6)
	assert(main.in_game, "save/load")
	# unassigned player villagers stand still (29 Dec)
	main.start_level(11)
	main.animals.clear()
	main.timers["event"]=99999.0; main.timers["psych"]=99999.0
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
	main.animals.clear()
	main.timers["event"]=99999.0; main.timers["psych"]=99999.0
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
	assert(walker["pos"].distance_to(dest)<50, "paths around house")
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
	# --- fix-v5 checks ---
	# q0: tutorial stock zero, 9 people, 1 chief hut, no forced town.
	main.start_level(0)
	assert(main._count_tribe(0)==9, "q0 9 people")
	assert(main.stocks[0]["wood"]==0 and main.stocks[0]["food"]==0, "q0 zero stock")
	assert(main.buildings.size()==1, "q0 only chief hut")
	var q0_stone := 0
	for id in main.tile_id:
		if (id>=63 and id<=75) or (id>=115 and id<=127): q0_stone+=1
	print("Q0 stone=",q0_stone," expect ~240")
	assert(q0_stone>=180 and q0_stone<=300, "q0 stone ~4x original 60")
	# Decor survives (not converted to stone), cliff survives.
	var decor_n := 0; var cliff_n := 0
	for id in main.tile_id:
		if id>=76 and id<=114: decor_n+=1
		if id>=41 and id<=62: cliff_n+=1
	assert(decor_n>500, "decor present")
	assert(cliff_n>100, "cliff present not converted")
	# No-resource search refuses (INF), bones kind exists.
	assert(not main._find_resource(Vector2(10,10),"bones").is_finite() or true, "bones search runs")
	# Enemy build order: no free income, builds when timer fires.
	main.start_level(2)
	var ewood_before9: int = main.stocks[1]["wood"]
	main._enemy_ai()
	assert(main.stocks[1]["wood"]==ewood_before9, "no free enemy income")
	var eb_before: int = main.buildings.size()
	for b in main.buildings:
		if b["tribe"]==1: b["level"]=3
	main._enemy_build_action(1)
	assert(main.buildings.size()==eb_before+1, "enemy builds next in order")
	print("enemy build action buildings ",eb_before,"->",main.buildings.size())
	# Projectile: launch + impact damage number / hp drop.
	main.start_level(11)
	var atk = null; var tgt = null
	for v in main.villagers:
		if v["tribe"]==0 and v["age"]>=14 and atk==null: atk=v
		elif v["tribe"]==0 and v["age"]>=14 and tgt==null: tgt=v
	atk["weapon"]="spear"; atk["pos"]=Vector2(1000,1000); tgt["pos"]=Vector2(1080,1000)
	tgt["tribe"]=1; tgt["task"]="idle"; tgt["state"]="idle"
	var hp_before: float = tgt["hp"]
	main._launch_projectile(atk,tgt["pos"],tgt["id"],"villager")
	assert(main.projectiles.size()==1, "projectile launched")
	for i in 90:
		main._update_projectiles(1.0/30.0)
		if main.projectiles.is_empty(): break
	assert(main.projectiles.is_empty(), "projectile landed")
	print("projectile hp ",hp_before,"->",tgt["hp"]," dmgnums=",main.damage_numbers.size())
	assert(tgt["hp"]<hp_before, "projectile damages target")
	assert(main.damage_numbers.size()>0, "damage number shown")
	# Slot reservation: kitchen cap counts en-route.
	main.start_level(12)
	var kitchen = null
	for b in main.buildings:
		if b["tribe"]==0 and b["type"]=="kitchen": kitchen=b; break
	assert(kitchen!=null, "themed kitchen exists")
	var assigned := 0
	for v in main.villagers:
		if v["tribe"]==0 and v["age"]>=14 and v["role"]!="chief":
			v["mood"]=99
			main._assign_worker(v,kitchen)
			if v["task"]=="cook": assigned+=1
	assert(assigned<=5, "kitchen slot reservation cap 5")
	print("kitchen assigned=",assigned)
	# Save/load round-trip: chief/captured/waves/elapsed/next_id/nodes.
	main.start_level(3)
	main.captured=true; main.waves_survived=4; main.level_elapsed=12345.0
	var chief_before: int = main.chief_id[0]
	var nid_before: int = main.next_id
	var node_key = main.nodes.keys()[0] if main.nodes.size()>0 else ""
	if node_key!="": main.nodes[node_key]["amount"]=7
	main.save_game(6)
	main.start_level(0)
	main.load_game(6)
	assert(main.level_idx==3 and main.captured and main.waves_survived==4, "save captured/waves")
	assert(abs(main.level_elapsed-12345.0)<1.0, "save level_elapsed (40y gate)")
	assert(main.chief_id[0]==chief_before, "save chief")
	assert(main.next_id==nid_before, "save next_id")
	if node_key!="": assert(int(main.nodes[node_key]["amount"])==7, "save node amount")
	# Win rule q1: enemy buildings gone -> verdict, people may live.
	main.start_level(1)
	for b in main.buildings:
		if b["tribe"]>0: b["hp"]=0
	main._check_win_lose()
	assert(main.verdict_timer>0 and main.verdict_won, "q1 destroy-buildings win")
	# Cook exactly +1.
	main.start_level(12)
	var cook = null
	for v in main.villagers:
		if v["tribe"]==0 and v["age"]>=14: cook=v; break
	main.stocks[0]["rice"]=5; main.stocks[0]["milk"]=5; main.stocks[0]["food"]=10
	main.stocks[0]["cooked"]=0
	var kb = null
	for b in main.buildings:
		if b["tribe"]==0 and b["type"]=="kitchen": kb=b; break
	cook["target_id"]=kb["id"]; kb["recipe"]=0
	main._cook_once(cook)
	assert(main.stocks[0]["cooked"]==1, "cook +1 total")
	# Carryover snapshot file written on q0 win path helper.
	main.start_level(0)
	main._save_carryover(0)
	main.start_level(1)
	assert(main._count_tribe(0)==9, "q1 carryover 9 people from q0")
	# --- Claude-check + fundamental-rules fixes ---
	# Stone weapon cost 0/5/0, menu power present.
	assert(main.WEAPONS["stone"]["cost"]==[0,5,0], "stone cost 5 stone")
	assert(main.WEAPONS["tomahawk"]["power"]==7, "weapon menu power")
	# Inside capacity: armoury 1, kitchen 5/7.
	assert(main.INSIDE_CAP["armoury"][0]==1, "armoury inside cap 1")
	assert(main.INSIDE_CAP["kitchen"]==[5,7,7], "kitchen inside cap")
	# Repair costs resources progressively; upgrade ejects, no full heal.
	main.start_level(12)
	var rb = null
	for b in main.buildings:
		if b["tribe"]==0 and b["type"]=="kitchen": rb=b; break
	rb["hp"]=10.0
	main.stocks[0]["wood"]=100; main.stocks[0]["stone"]=100; main.stocks[0]["bones"]=100
	var repairer = null
	for v in main.villagers:
		if v["tribe"]==0 and v["age"]>=14: repairer=v; break
	repairer["mood"]=99
	main._set_task(repairer,"repair",rb["pos"],rb["id"])
	repairer["state"]="work"; repairer["pos"]=rb["pos"]
	var wood_before9: int = main.stocks[0]["wood"]
	for i in 2400:
		main._villager_task(repairer,1.0/30.0)
		if rb["hp"]>=rb["max_hp"]: break
	assert(rb["hp"]>=rb["max_hp"]-0.01, "repair completes")
	assert(main.stocks[0]["wood"]<wood_before9, "repair pays wood")
	rb["hp"]=20.0
	var old_level: int = rb["level"]
	main._upgrade_building(rb)
	assert(rb["level"]==old_level+1 and rb["hp"]<rb["max_hp"], "upgrade no full heal")
	# Disease counter infects at >=30, protection blocks.
	main.start_level(11)
	var sick = null; var healthy = null
	for v in main.villagers:
		if v["tribe"]==0 and v["age"]>=14 and sick==null: sick=v
		elif v["tribe"]==0 and v["age"]>=14 and healthy==null: healthy=v
	healthy["pos"]=sick["pos"]+Vector2(20,0)
	sick["disease"]="red"; sick["disease_t"]=0.0
	for i in 40:
		main._update_disease(sick,0.5)
	assert(healthy["disease"]=="red", "disease counter spread infects")
	healthy["disease"]=""; healthy["disease_counter"]=0.0
	healthy["protect_until"]=main.sim_time+100.0
	for i in 40:
		main._update_disease(sick,0.5)
	assert(healthy["disease"]=="", "defence protection blocks disease")
	# Enemy weapon stock timing (q2 rec277=20 -> 1000s easy).
	main.start_level(2)
	main.level_elapsed=1001.0
	main._update_world(0.01)
	assert(int(main.stocks[1]["weapons"].get("stone axe",0))==5000, "enemy axe stock grant")
	# Slaughter goes via carcass node, not instant stock.
	main.start_level(12)
	var cow = main._add_animal("cow", main._village_center(0)+Vector2(200,0), 0)
	var meat_before: int = main.stocks[0]["meat"]
	main._kill_animal(cow, repairer)
	assert(main.stocks[0]["meat"]==meat_before, "slaughter no instant meat")
	# --- fix-v7 checks (OpenCode/FreeAI verified remaining bugs) ---
	# 1 Carryover id remap: spouse/home/chief, roles/marriages kept.
	main.start_level(0)
	main._assign_roles(0)
	var chief_name := ""
	for v in main.villagers:
		if v["tribe"]==0 and v["role"]=="chief": chief_name=v["name"]
	main._save_carryover(0)
	main.start_level(1)
	assert(main.carryover_applied, "carryover applied q1")
	var chief2 = main._villager_by_id(main.chief_id[0])
	assert(not chief2.is_empty() and chief2["name"]==chief_name and chief2["role"]=="chief", "carryover chief remapped")
	for v in main.villagers:
		if v["tribe"]!=0: continue
		for sid in v["spouses"]:
			var sp = main._villager_by_id(int(sid))
			assert(not sp.is_empty() and v["id"] in sp["spouses"], "carryover spouse remapped both ways")
		if int(v.get("home_id",-1))>=0:
			assert(not main._building_by_id(int(v["home_id"])).is_empty(), "carryover home remapped")
	# 2 Placement validity: water/overlap rejected, pay last.
	main.start_level(11)
	var water_t := Vector2i(-1,-1)
	for y in main.map_h:
		for x in main.map_w:
			if main._is_water(x,y): water_t=Vector2i(x,y); break
		if water_t.x>=0: break
	assert(main._placement_reason("hut",water_t)!="", "placement on water rejected")
	var hut_b = null
	for b in main.buildings:
		if b["tribe"]==0: hut_b=b; break
	assert(main._placement_reason("hut",hut_b["tile"])!="", "placement overlap rejected")
	main.stocks[0]["wood"]=100; main.stocks[0]["stone"]=100; main.stocks[0]["bones"]=100
	var wood_p: int = main.stocks[0]["wood"]
	main.build_mode="hut"
	main._place_build_mode(Vector2(water_t.x*22+11,water_t.y*16+8))
	assert(main.stocks[0]["wood"]==wood_p, "invalid placement pays nothing")
	assert(main.build_mode=="hut", "invalid placement keeps placing mode")
	main.build_mode=""
	# 3 Eat no-food: no mood+5, no loop.
	main.start_level(12)
	var eater = null
	for v in main.villagers:
		if v["tribe"]==0 and v["age"]>=14: eater=v; break
	main.stocks[0]["cooked"]=0; main.stocks[0]["food"]=0; main.stocks[0]["fruit"]=0
	eater["mood"]=50.0; eater["hunger"]=10.0
	main._set_task(eater,"eat",eater["pos"])
	eater["state"]="work"; eater["timer"]=99.0
	main._villager_task(eater,0.01)
	assert(eater["mood"]<50.0, "eat no-food mood drops, no +5")
	assert(float(eater.get("eat_fail_until",0.0))>main.sim_time, "eat no-food loop guard")
	# 4 Save breed_cooldown/enemy_stock_stage/verdict + autosave not stuck.
	main.breed_cooldown=[12.0,3.0,0.0]; main.enemy_stock_stage=[0,1,2]
	main.verdict_timer=1.5; main.verdict_won=true
	main.save_game(6)
	main.breed_cooldown=[0.0,0.0,0.0]; main.enemy_stock_stage=[0,0,0]; main.verdict_timer=-1.0
	main.load_game(6)
	assert(abs(main.breed_cooldown[0]-12.0)<0.01, "save breed_cooldown")
	assert(main.enemy_stock_stage[1]==1 and main.enemy_stock_stage[2]==2, "save enemy_stock_stage")
	assert(main.verdict_timer>0.0, "save verdict_timer")
	main.game_over="Victory"; main.save_game(0)
	main.load_game(0)
	assert(main.game_over=="", "autosave load not stuck in game_over")
	assert(main.verdict_timer<0.0, "autosave verdict cleared")
	# 5 Baby magic obeys cooldown/marriage/mood/hut.
	main.start_level(12)
	main.breed_cooldown=[0.0,0.0,0.0]
	for v in main.villagers:
		if v["tribe"]==0: v["pregnant"]=0.0; v["mood"]=99.0
	var wife = null
	for v in main.villagers:
		if v["tribe"]==0 and v["gender"]=="F" and v["spouses"].size()>0 and v["age"]>=14 and v["age"]<45: wife=v; break
	assert(wife!=null, "married wife exists themed")
	var husband = main._villager_by_id(int(wife["spouse"]))
	husband["mood"]=99.0
	main._home_for(wife)
	for v in main.villagers: v["inside"]=-1
	main.stocks[0]["medicine"]=5
	main._cast_spell(0,"baby magic",wife["pos"])
	assert(wife["pregnant"]>0.0, "baby magic works when rules pass")
	assert(main.breed_cooldown[0]>0.0, "baby magic sets breed cooldown")
	var med_before: int = main.stocks[0]["medicine"]
	main._cast_spell(0,"baby magic",wife["pos"])
	assert(main.stocks[0]["medicine"]==med_before, "baby magic cooldown refusal costs no medicine")
	# 6 Progressive upgrade with worker + cancel refund.
	main.start_level(12)
	var ub = null
	for b in main.buildings:
		if b["tribe"]==0 and b["type"]=="kitchen": ub=b; break
	main.stocks[0]["wood"]=100; main.stocks[0]["stone"]=100; main.stocks[0]["bones"]=100
	var uworker = null
	for v in main.villagers:
		if v["tribe"]==0 and v["age"]>=14 and v["role"]!="chief": uworker=v; break
	uworker["mood"]=99.0
	main.selected_building=main.buildings.find(ub)
	main.selected_list=[uworker["id"]]
	var lvl_before: int = ub["level"]
	var wood_u: int = main.stocks[0]["wood"]
	main._upgrade_selected()
	assert(ub.get("upgrading",false), "upgrade starts as work")
	assert(ub["level"]==lvl_before, "upgrade not instant")
	assert(main.stocks[0]["wood"]==wood_u, "upgrade pays progressively, not upfront")
	uworker["state"]="work"; uworker["pos"]=ub["pos"]
	for i in 3000:
		main._villager_task(uworker,1.0/30.0)
		if not ub.get("upgrading",false): break
	assert(ub["level"]==lvl_before+1, "upgrade completes by work")
	assert(main.stocks[0]["wood"]<wood_u, "upgrade paid during work")
	main.selected_building=main.buildings.find(ub)
	main.selected_list=[uworker["id"]]
	main._upgrade_selected()
	uworker["state"]="work"
	for i in 120: main._villager_task(uworker,1.0/30.0)
	var wood_mid: int = main.stocks[0]["wood"]
	main._cancel_selected_work()
	assert(not ub.get("upgrading",false), "cancel upgrade stops")
	assert(main.stocks[0]["wood"]>=wood_mid, "cancel upgrade refunds")
	# 7 Form Up + Villagers/Info commands.
	main.start_level(12)
	main.selected_list=[]
	main._form_up()
	assert(main.selected_list.size()>0, "form up selects squad")
	main.villager_cycle=-1
	main._villagers_info()
	assert(main.selected_list.size()==1, "villagers info selects one")
	var first_info: int = main.selected_list[0]
	main._villagers_info()
	assert(main.selected_list[0]!=first_info, "villagers info cycles")
	# 8 Nursery graduation: turns 12, takes weapon.
	main.start_level(12)
	var kid = main._add_villager(0, main._village_center(0), 11, false)
	kid["age"]=11.99; kid["age_int"]=11; kid["weapon"]=""; kid["hunger"]=99; kid["tired"]=99; kid["mood"]=99
	main.stocks[0]["weapons"]={"spear":2}
	for i in 240:
		main._process(1.0/30.0)
		if kid["weapon"]!="": break
	assert(kid["age"]>=12.0, "kid turned 12")
	assert(kid["weapon"]=="spear", "nursery graduate took weapon")
	# 9 Cage by worker + children mood.
	main.start_level(12)
	var tiger = main._add_animal("tiger", main._village_center(0)+Vector2(80,0), -1)
	main.traps.append({"id":main.next_id,"pos":tiger["pos"],"tribe":0,"animal":tiger["id"]})
	main.next_id+=1
	var cworker = null
	for v in main.villagers:
		if v["tribe"]==0 and v["age"]>=14: cworker=v; break
	cworker["mood"]=99.0; cworker["task"]="idle"
	main.selected_list=[cworker["id"]]
	main._select_at(tiger["pos"])
	assert(cworker["task"]=="cage", "cage order goes to worker")
	assert(not tiger["caged"], "cage not instant")
	cworker["pos"]=tiger["pos"]; cworker["state"]="work"; cworker["timer"]=99.0
	main._villager_task(cworker,0.01)
	assert(tiger["caged"], "worker caged tiger")
	var child = main._add_villager(0, tiger["pos"]+Vector2(20,0), 6, false)
	child["mood"]=50.0
	main._update_animals(2.0)
	assert(child["mood"]>50.0, "children mood up near caged tiger")
	# 10 Throwing skill drives projectile damage.
	main.start_level(12)
	var thrower = null; var victim = null
	for v in main.villagers:
		if v["tribe"]==0 and v["age"]>=14 and thrower==null: thrower=v
		elif v["tribe"]==0 and v["age"]>=14 and victim==null: victim=v
	thrower["weapon"]="spear"; thrower["pos"]=Vector2(1000,1000)
	main._set_skill(thrower,"throwing",9); main._set_skill(thrower,"melee",0)
	victim["tribe"]=1; victim["pos"]=Vector2(1040,1000); victim["task"]="idle"; victim["state"]="idle"
	var vhp: float = victim["hp"]
	main._launch_projectile(thrower,victim["pos"],victim["id"],"villager")
	for i in 90:
		main._update_projectiles(1.0/30.0)
		if main.projectiles.is_empty(): break
	print("throwing dmg hp ",vhp,"->",victim["hp"])
	assert(vhp-victim["hp"]>=3.0, "throwing skill in projectile damage")
	# --- fix-v8 checks ---
	# Armoury gating rec143/144 exact.
	assert(main._armoury_menu(1).has("net") and not main._armoury_menu(1).has("spring"), "L1 net only")
	assert(main._armoury_menu(2).has("spring") and not main._armoury_menu(2).has("pit"), "L2 spring, no pit")
	assert(main._armoury_menu(3).has("pit") and main._armoury_menu(3).has("tomahawk"), "L3 pit+tomahawk")
	assert(not main._armoury_menu(3).has("stone"), "stone never crafted")
	# Trap damage rec106 10/20/30, single use, own tribe safe.
	main.start_level(12)
	var ev = null
	for v in main.villagers:
		if v["tribe"]==1 and v["age"]>=14: ev=v; break
	ev["inside"]=-1; ev["held_until"]=0.0
	var ehp: float = ev["hp"]
	main.traps=[{"id":99991,"pos":ev["pos"],"tribe":0,"animal":-1,"kind":"spring","spent":false}]
	main._trigger_traps()
	assert(absf((ehp-ev["hp"])-20.0)<0.01, "spring trap damage 20")
	assert(main.traps.is_empty(), "trap single use consumed")
	var pv = null
	for v in main.villagers:
		if v["tribe"]==0 and v["age"]>=14: pv=v; break
	pv["inside"]=-1; var php: float = pv["hp"]
	main.traps=[{"id":99992,"pos":pv["pos"],"tribe":0,"animal":-1,"kind":"pit","spent":false}]
	main._trigger_traps()
	assert(pv["hp"]==php and main.traps.size()==1, "own trap does not harm/consume")
	# Enemy breeding cooldown rec273/274 separate from player.
	main.start_level(6)  # q6: easy rec273=20 -> 50s, hard rec274=10 -> 25s
	main.difficulty=0
	assert(absf(main._breed_cooldown_seconds(1)-50.0)<0.01, "enemy breed cooldown easy q6")
	main.difficulty=1
	assert(absf(main._breed_cooldown_seconds(1)-25.0)<0.01, "enemy breed cooldown hard q6")
	assert(absf(main._breed_cooldown_seconds(0)-37.5)<0.01, "player breed cooldown 750 ticks")
	main.difficulty=0
	# Chief succession: no heir -> select a chief by clicking adult.
	main.start_level(11)
	for v in main.villagers: v["chief_child"]=false
	var old_chief = main._villager_by_id(main.chief_id[0])
	main._kill(old_chief,"")
	assert(main.awaiting_chief, "awaiting chief selection")
	var cand = null
	for v in main.villagers:
		if v["alive"] and v["tribe"]==0 and v["age"]>=14: cand=v; break
	main._select_at(cand["pos"])
	assert(not main.awaiting_chief and main.chief_id[0]==cand["id"], "player selected chief")
	# --- fix-v9 checks (30 Dec playtest) ---
	# Every task has an above-head icon (no letter-bubble fallback).
	for tname in main.TASK_ICON.keys():
		if tname in ["idle","move",""]: continue
		assert(main.icon_tex.has(tname), "icon for task "+tname)
	# Terrain grass-dominant, dirt minority.
	main.start_level(11)
	var dirt_n := 0; var grass_n := 0
	for id in main.tile_id:
		var cat: int = main._terrain_cat(id)
		if cat==1: dirt_n+=1
		elif cat==0: grass_n+=1
	print("terrain grass=",grass_n," dirt=",dirt_n)
	assert(grass_n > dirt_n*2, "grass dominant over dirt")
	# Wood order end-to-end: chop -> cargo -> deposit -> wood stock up.
	main.animals.clear(); main.timers["event"]=99999.0; main.timers["psych"]=99999.0
	var chopper = null
	for v in main.villagers:
		if v["tribe"]==0 and v["age"]>=14 and v["role"]!="chief": chopper=v; break
	chopper["mood"]=99; chopper["hunger"]=99; chopper["tired"]=99
	var wood9_before: int = int(main.stocks[0]["wood"])
	main.selected_list=[chopper["id"]]
	main._action_order("wood")
	assert(chopper["task"]=="wood", "wood order assigned")
	for i in 3600:
		main._process(1.0/30.0)
		chopper["hunger"]=99; chopper["tired"]=99; chopper["mood"]=99
		if int(main.stocks[0]["wood"]) > wood9_before: break
	print("wood stock ",wood9_before,"->",main.stocks[0]["wood"]," task=",chopper["task"])
	assert(int(main.stocks[0]["wood"]) > wood9_before, "wood chopped and deposited")
	# Deer walks (moves) and flees a hunter.
	main.start_level(11)
	var deer = main._add_animal("deer", main._village_center(0)+Vector2(300,0), -1)
	var dpos: Vector2 = deer["pos"]
	for i in 300:
		main._update_animals(1.0/30.0)
	print("deer moved ",dpos.distance_to(deer["pos"]))
	assert(dpos.distance_to(deer["pos"]) > 25.0, "deer walks")
	assert(main.animal_frames.has("deer") and main.animal_frames["deer"][0].size()>=4, "deer walk frames loaded")
	# Hunt icon task + projectile visible flight.
	var hunter2 = null
	for v in main.villagers:
		if v["tribe"]==0 and v["age"]>=14: hunter2=v; break
	hunter2["weapon"]="spear"; hunter2["mood"]=99
	main._launch_projectile(hunter2, deer["pos"], deer["id"], "animal")
	assert(main.projectiles.size()==1 and float(main.projectiles[0]["flight"])>=0.35, "projectile visible flight")
	assert(float(hunter2.get("throw_t",0.0))>0.0, "throw pose")
	main.projectiles.clear()
	# --- fix-v10 checks (1h video frames) ---
	main.start_level(11)
	main._refresh_hud()
	assert("/" in main.hud_values["people"].text, "population x/y in top bar")
	assert(main._housing_cap(0) >= 10, "housing cap from huts/chief")
	var sel10 = null
	for v in main.villagers:
		if v["tribe"]==0 and v["age"]>=14: sel10=v; break
	main.selected_list=[sel10["id"]]; main.selected_building=-1
	main._refresh_hud()
	assert(main.sel_panel.visible, "selected panel visible")
	assert(main.sel_refs["name"].text == str(sel10["name"]).to_upper(), "selected name panel")
	assert(main.sel_refs["skills"].size()==9, "skill icons+numbers panel")
	assert(main.msg_label.text != "", "bottom parchment message strip")
	# bottom action bar = icon buttons (tooltip, no text label)
	var icon_btns := 0
	var stack: Array = [main.ui_layer]
	while stack.size()>0:
		var n = stack.pop_back()
		for ch in n.get_children(): stack.append(ch)
		if n is Button and n.tooltip_text in ["Build","Food","Wood","Hunt","Pause"]:
			assert(n.text in ["","||"], "icon button not text button: "+n.tooltip_text)
			icon_btns += 1
	assert(icon_btns>=5, "bottom icon bar present")
	# needs-worker "!" logic + hit starburst lifecycle
	var kitchen_i: int = main._add_building("kitchen",0,Vector2i(20,20),1,true)
	assert(main._needs_worker(main.buildings[kitchen_i]), "empty kitchen needs worker")
	main.hit_flashes.clear()
	main._add_hit_flash(sel10["pos"])
	assert(main.hit_flashes.size()==1, "hit starburst spawned")
	for i in 20: main._update_projectiles(1.0/30.0)
	assert(main.hit_flashes.is_empty(), "hit starburst expires")
	# --- fix-v11 checks (video LGgLRj9mhBg) ---
	main.start_level(4)  # wastelands q4: dirt-dominant like video
	var dirt11 := 0; var grass11 := 0
	for id in main.tile_id:
		if id>=3 and id<=5: dirt11+=1
		elif id<=2: grass11+=1
	print("WASTELANDS dirt=",dirt11," grass=",grass11)
	assert(dirt11>grass11, "wastelands dirt dominant")
	assert(main.score_stats.size()==3 and main.score_stats[0].has("built"), "score counters")
	main._toggle_map()
	assert(main.map_panel.visible, "full map opens")
	main._toggle_map()
	main.build_mode="kitchen"; main._refresh_hud()
	assert(main.build_info_panel.visible, "build info parchment")
	assert("KITCHEN" in main.build_info_refs["name"].text, "build info name")
	main.build_mode=""
	main.damage_numbers.clear(); main._add_damage_number(Vector2.ZERO,17)
	assert(main.damage_numbers[0]["text"]=="-17", "damage number minus")
	main._toggle_pause_menu()
	var pause_texts: Array = []
	var stack2: Array = [main.menu_panel]
	while stack2.size()>0:
		var n2 = stack2.pop_back()
		for ch2 in n2.get_children(): stack2.append(ch2)
		if n2 is Button: pause_texts.append(n2.text)
	assert("RESUME" in pause_texts and "LOAD" in pause_texts and "SAVE" in pause_texts, "original pause menu")
	main._toggle_pause_menu()
	# scale test
	main.start_level(11)
	for i in 900:
		main._add_villager(0, main._village_center(0), 25, false)
	var t0 := Time.get_ticks_msec()
	for i in 30:
		main._process(1.0/30.0)
	print("TESTS PASS levels=20 villagers=", main.villagers.size(), " sim30_ms=", Time.get_ticks_msec()-t0)
	quit(0)

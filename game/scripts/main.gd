extends Node2D
## Prehistoric Tribes — complete private rewrite for Zisan (personal fun/education).
## Original graphics/logic feel from his JAR (assets_local/, gitignored, BYOG),
## plus every change in docs/PLAN.md. English only, desktop mouse, single player.
## Maps 4x in both dimensions, scrolling camera, no population limit.

# Modular logic (fix-v13): pure rule modules, unit-tested separately.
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

const TILE_W := 22
const TILE_H := 16
const TILE_ANCHOR := Vector2(22, 48)
const SCALE := 4

const LEVELS := [
	{"name":"outside","kind":"Campaign 1 - Tutorial","q":0},
	{"name":"outside","kind":"Campaign 2 - First Kingdom","q":1},
	{"name":"revenge","kind":"Campaign 3 - Revenge","q":2},
	{"name":"escape","kind":"Campaign 4 - Capture and Defend","q":3},
	{"name":"wastelands","kind":"Campaign 5 - Water Fight","q":4},
	{"name":"a new home","kind":"Campaign 6 - Family","q":5},
	{"name":"a new home","kind":"Campaign 7 - Big War","q":6},
	{"name":"great lake","kind":"Campaign 8 - The End","q":7},
	{"name":"desert pass","kind":"Custom - Desert","q":8},
	{"name":"forest belt","kind":"Custom - Jungle","q":9},
	{"name":"slaughter","kind":"Custom - Head-on War","q":10},
	{"name":"plot of land","kind":"Custom - Peaceful Village","q":11},
	{"name":"two kingdoms","kind":"New Map","q":-1,"theme":"kingdoms"},
	{"name":"river delta","kind":"New Map","q":-1,"theme":"delta"},
	{"name":"tiger forest","kind":"New Map","q":-1,"theme":"tiger"},
	{"name":"cattle plains","kind":"New Map","q":-1,"theme":"cattle"},
	{"name":"winter valley","kind":"New Map","q":-1,"theme":"winter"},
	{"name":"island lake","kind":"New Map","q":-1,"theme":"island"},
	{"name":"old ruins","kind":"New Map","q":-1,"theme":"ruins"},
	{"name":"three brothers","kind":"New Map","q":-1,"theme":"brothers"},
]
# Original 12 buildings (gym/range/PIA merged into training per plan) + new.
# hp fixed: level 3 never drops below level 2 (original bug fixed).
const BUILDINGS := {
	"armoury":{"label":"Armoury","w":3,"h":2,"hp":[40,55,70],"cost":[20,10,0],"up":[10,5,0],"worker":3},
	"training":{"label":"Training","w":5,"h":4,"hp":[70,100,110],"cost":[15,15,0],"up":[40,30,0],"worker":7},
	"hut":{"label":"Hut (10)","w":4,"h":2,"hp":[25,40,90],"cost":[15,5,0],"up":[5,10,0],"worker":3},
	"chief_hut":{"label":"Chief's Hut","w":4,"h":4,"hp":[120,130,140],"cost":[50,50,0],"up":[30,20,0],"worker":5},
	"kitchen":{"label":"Kitchen","w":4,"h":3,"hp":[60,80,90],"cost":[30,20,0],"up":[10,20,0],"worker":5},
	"store":{"label":"Store","w":3,"h":3,"hp":[50,70,90],"cost":[25,20,0],"up":[18,18,0],"worker":5},
	"disco":{"label":"Disco","w":5,"h":4,"hp":[90,110,120],"cost":[30,25,0],"up":[10,25,0],"worker":6},
	"sanctuary":{"label":"Sanctuary","w":3,"h":3,"hp":[50,60,90],"cost":[0,20,10],"up":[10,0,10],"worker":3},
	"nursery":{"label":"Nursery","w":4,"h":4,"hp":[40,50,90],"cost":[20,10,0],"up":[10,5,0],"worker":3},
	"tower":{"label":"Tower","w":1,"h":1,"hp":[50,70,90],"cost":[10,10,0],"up":[10,10,0],"worker":2},
	"church":{"label":"Church","w":3,"h":4,"hp":[60,80,100],"cost":[20,15,0],"up":[25,20,0],"worker":3},
	"shop":{"label":"Shop","w":3,"h":3,"hp":[50,70,90],"cost":[15,10,0],"up":[20,15,0],"worker":3},
	"byre":{"label":"Byre","w":4,"h":3,"hp":[40,60,80],"cost":[15,5,0],"up":[20,10,0],"worker":3},
	"low_chief":{"label":"Low Chief House","w":3,"h":3,"hp":[80,100,120],"cost":[30,25,0],"up":[25,20,0],"worker":4},
}
# Inside-slot capacity per level (original rec138 rows 0/1/2: armoury
# 1/1/1, gym 2/4, hut 4/4, chief 2, kitchen 5/7, range 2/4, store 0,
# disco 5/7, sanctuary 2/2, PIA 2/3, nursery 5, tower 2/2; L3 row is 0
# except armoury). PLAN overrides: hut/chief/low-chief home = 10,
# training = merged gym+range+PIA, new buildings labelled invented.
# This is separate from rec80 worker-assignment cap ("worker" above).
const INSIDE_CAP := {
	"armoury":[1,1,1],"training":[6,7,7],"hut":[10,10,10],
	"chief_hut":[10,10,10],"kitchen":[5,7,7],"store":[0,0,0],
	"disco":[5,7,7],"sanctuary":[2,2,2],"nursery":[5,5,5],
	"tower":[2,2,2],"church":[5,7,9],"shop":[3,5,7],"byre":[3,5,7],
	"low_chief":[10,10,10],
}
# Building mood bonus per level (original rec138 rows 21/22/23).
const MOOD_BONUS := {
	"armoury":[-1,0,1],"training":[0,0,0],"hut":[0,2,0],
	"chief_hut":[0,0,0],"kitchen":[0,2,0],"store":[0,0,0],
	"disco":[2,3,0],"sanctuary":[0,1,0],"nursery":[0,0,0],
	"tower":[0,1,0],"church":[1,2,3],"shop":[1,1,2],"byre":[0,0,0],
	"low_chief":[0,1,1],
}
# Trap craft costs (original rec138 cols 20-22): net/spring/pit.
const TRAP_COSTS := {"net":[10,0,0],"spring":[10,5,0],"pit":[5,10,0]}
# Armoury menu gating, original rec143/rec144 (parsed from /a):
# rec144 offsets [0,3,9,17], rec143 item ids by armoury level:
# L1 [0,2,6], L2 [0,2,3,4,6,7], L3 [0,2,3,4,5,6,7,8]
# where 0 club,2 spear,3 stone axe,4 bone mace,5 tomahawk,
# 6 net trap,7 spring trap,8 pit trap. Stone (1) is never crafted
# in original (tasks 28-32); PLAN weapons follow same tier idea,
# labelled invented: simple L1, bow/shield L2, advanced L3.
const ARMOURY_MENU := {
	1:["club","spear","net","sling","torch","bamboo spear"],
	2:["club","spear","stone axe","bone mace","net","spring","sling","torch","bamboo spear","bow","shield","bone knife"],
	3:["club","spear","stone axe","bone mace","tomahawk","net","spring","pit","sling","torch","bamboo spear","bow","shield","bone knife"],
}
# Trap damage PROVEN rec106=[10,20,30] (b.java:1483-1494), single
# use, own tribe unharmed, animals do not trigger (PLAN tiger pit
# is the exception). Hold = trap anim frames 22/37/18 at 20/s.
const TRAP_HOLD := {"net":1.1,"spring":1.85,"pit":0.9}
const TRAP_DAMAGE := {"net":10.0,"spring":20.0,"pit":30.0}
# Enemy weapon-stock timing per q (original rec277 axe, rec278
# bone mace+tomahawk; 255 = effectively never). Tick = rec*1000/(1+3d).
const REC277 := [255,255,20,255,15,15,10,15,15,15,15,15]
const REC278 := [255,255,255,255,30,25,25,30,30,30,30,30]
# Enemy breeding cooldown (b.java e(): stock[18] counter resets at
# rec[273+difficulty][q]*50 ticks; player 750 ticks). 20 ticks/s.
const REC273 := [0,40,35,0,30,25,20,25,25,25,25,20]
const REC274 := [0,15,10,0,18,15,10,18,18,18,20,18]
# Enemy population gate for breeding (rec275 easy / rec276 hard).
const REC275 := [0,15,20,0,25,30,40,35,35,35,35,35]
const REC276 := [0,20,30,0,30,35,45,40,40,40,40,40]
# Yearly max-HP change by age band (original rec97) and max-HP cap
# (rec98): cap 99 to age 49, then falls; age 100 cap 0 = death.
const AGE_HP_DELTA := [[12,3],[19,2],[29,1],[39,0],[55,-1],[60,-2],
	[70,-3],[75,-4],[79,-5],[82,-6],[85,-7],[88,-8],[91,-9],[94,-10],
	[96,-11],[98,-12],[100,-20]]
const BUILD_ORDER := ["hut","chief_hut","low_chief","store","kitchen","armoury",
	"training","tower","disco","sanctuary","nursery","church","shop","byre"]
const SETUP_TYPE := {0:"armoury",1:"training",2:"hut",3:"chief_hut",4:"kitchen",
	5:"training",6:"store",7:"disco",8:"sanctuary",9:"training",10:"nursery",11:"tower"}
const WEAPONS := {
	"club":{"power":2,"cost":[5,0,0],"dmg":3,"range":14},"stone":{"cost":[0,5,0],"dmg":2,"range":90,"power":3},
	"spear":{"power":4,"cost":[5,2,0],"dmg":5,"range":60},"stone axe":{"power":5,"cost":[4,4,0],"dmg":6,"range":14},
	"bone mace":{"power":6,"cost":[5,0,3],"dmg":7,"range":14},"tomahawk":{"power":7,"cost":[4,0,4],"dmg":6,"range":70},
	"bow":{"cost":[4,0,0],"dmg":5,"range":130},"shield":{"cost":[4,0,0],"dmg":1,"range":14},
	"bone knife":{"cost":[0,0,2],"dmg":4,"range":14},"sling":{"cost":[1,1,0],"dmg":3,"range":110},
	"torch":{"cost":[2,0,0],"dmg":3,"range":14},"bamboo spear":{"cost":[3,1,0],"dmg":5,"range":60},
}
const WAVE_TABLE := [[2,4],[2,4],[2,5],[0,0],[3,6],[3,7],[3,7],[3,7],[3,7],[3,7],[3,7],[3,7]]
# Original rec102 weapon bonus (club,stone,spear,axe,bone mace,tomahawk);
# PLAN weapons labelled invented. rec124 = skill table 0..9.
const WEAPON_BONUS := {"club":1,"stone":1,"spear":2,"stone axe":3,"bone mace":5,
	"tomahawk":3,"bow":2,"sling":1,"bamboo spear":2,"bone knife":2,"torch":1,"shield":0,"":0}
const REC124 := [1,1,1,2,2,3,3,4,6,8]
const THROWING := ["stone","spear","tomahawk","bow","sling","bamboo spear"]
# Projectile gravity classes rec159=[25,30,40]; weapon->class mapping is
# UNKNOWN in original, assigned by feel (invented): stone 25, spear/bamboo 30,
# tomahawk/bow/sling 40.
const PROJ_GRAVITY := {"stone":25,"spear":30,"bamboo spear":30,"tomahawk":40,"bow":40,"sling":40}
const SKILL_NAMES := ["melee","throwing","labour","armourer","cook","dj","shaman","guard","scout"]
const NODE_CAPS := [20,20,20,15,25]
# Enemy AI tick seconds approx rec241 x10 ticks at 20 ticks/s, per q.
const ENEMY_AI_TICK := [50.0,50.0,35.0,5.0,30.0,25.0,25.0,25.0,25.0,25.0,25.0,25.0]
# Wave attacker skill cap per q (easy/hard), original PD0 table.
const WAVE_SKILL_CAP := [[0,2],[1,3],[2,6],[0,0],[4,7],[5,9],[6,9],[5,8],[5,8],[4,7],[6,9],[6,9]]
# Enemy build order (rec243 head: store,gym,range,kitchen,armoury,tower,tower;
# gym/range/PIA merged to training per PLAN 12; rest incl. PLAN buildings).
const ENEMY_BUILD_ORDER := ["store","training","training","kitchen","armoury","tower","tower",
	"hut","hut","church","shop","byre","sanctuary","disco","nursery","hut","tower","low_chief","hut","store"]
const RECIPES := ["plain rice","meat-rice","fish-rice","jungle fruit"]
const NAMES_M := ["Uurka","Mog","Boro","Kala","Rok","Joro","Goro","Tuku","Babu","Duma",
	"Koro","Pako","Rudo","Tamo","Vek","Zoro","Hanu","Miro","Sago","Turo"]
const NAMES_F := ["Tara","Nila","Sima","Pila","Mina","Rani","Chini","Luma","Kira","Sona",
	"Mala","Rina","Tila","Vina","Zara","Hina","Mira","Sela","Tuna","Ruma"]
const TASK_ICON := {"wood":"W","stone":"S","food":"F","fish":"f","hunt":"H","build":"B",
	"repair":"R","cook":"C","eat":"e","sleep":"Z","disco":"D","marry":"<3","pray":"+",
	"bury":"G","rice":"r","herd":"c","milk":"m","shop":"$","bath":"~","train":"T",
	"scout":"o","guard":"!","heal":"h","spell":"*","medicine":"x","bridge":"=",
	"fight":"X","flee":"!","craft":"A","trap":"v","story":"s","quarrel":"?","steal":"f",
	"wedding":"<3","funeral":"G","slaughter":"k","restock":"f","idle":"","move":"",
	"meat":"M","bones":"b","deposit":"D","carry":"c","fetch":"F","raid_crop":"W",
	"spell_cast":"*","steal_cattle":"H","rest":"Z",
	"upgrade":"U","cage":"#","release":"!","graduate":"W"}

var map_w := 384
var map_h := 384
var tile_id: PackedByteArray = PackedByteArray()
var explored: PackedByteArray = PackedByteArray()
var bridges := {}          # "x,y" -> true
var nodes := {}            # "x,y" -> {type,amount,x,y} resource nodes
var fields: Array = []     # rice fields {pos,stage,tribe}
var graves: Array = []
var traps: Array = []      # {pos,tribe,cage:bool,animal}
var villagers: Array = []  # dictionaries
var animals: Array = []
var buildings: Array = []
var stocks: Array = []     # per tribe dict
var chief_id := [-1,-1,-1]
var awaiting_chief := false  # original "select a chief"
var level_idx := 11
var in_game := false
var paused := false
var game_speed := 1.0
var difficulty := 0        # 0 easy 1 hard
var sim_time := 0.0        # seconds; 60s = 1 year
var level_elapsed := 0.0   # seconds in this level; enemy attacks after 40 years
var fish_dead_until := -1.0
var captured := false
var waves_survived := 0
var wave_active := false
var game_over := ""
var message := ""
var message_until := 0.0
var selected_list: Array = []
var selected_building := -1
var build_mode := ""
var spell_mode := ""
var save_slot := 1
var settings := {"music":true,"music_vol":0.7,"sound":true,"sound_vol":0.7,
	"speed":1.0,"difficulty":0,"fullscreen":false,"language":"English","hints":true}
var rng := RandomNumberGenerator.new()
var camera: Camera2D
var tile_tex := {}
var villager_frames := {}
var building_tex := {}
var icon_tex := {}
var animal_tex := {}
var animal_frames := {}  # kind -> [dir0 frames, dir1 frames] original walk/idle anim
var new_tex := {}
var menu_tex := {}
var ui_layer: CanvasLayer
var hud_label: Label
var info_label: Label
var menu_panel: PanelContainer
var build_panel: PanelContainer
var minimap: TextureRect
var hud_values := {}
var msg_label: Label
var hint_label: Label
var sel_panel: PanelContainer
var sel_refs := {}
var hit_flashes: Array = []   # {pos,t} white starburst on hit (original)
var chunky_font: SystemFont
var last_drum_time := -100.0
var last_disease_time := -100.0
var music_player: AudioStreamPlayer
var music_track := 0
var timers := {"ai":0.0,"event":5.0,"spawn":8.0,"fog":0.0,"hud":0.0,"wave":90.0,"psych":7.0}
var selecting := false
var select_start := Vector2.ZERO
var select_now := Vector2.ZERO
var cam_dragging := false
var minimap_dragging := false
var drag_start := Vector2.ZERO
var cam_start := Vector2.ZERO
var next_id := 1
var projectiles: Array = []      # {pos,from,to,t,flight,attacker,weapon,tribe}
var damage_numbers: Array = []   # {pos,text,t}
var wave_attacker_ids: Array = []
var verdict_timer := -1.0
var verdict_won := false
var enemy_build_idx := [0,0,0]
var enemy_build_timer := [8.0,8.0,8.0]
var node_regen_acc := 0.0
var carcass_acc := 0.0
var level_animal := {"homes":0,"radius":8,"interval":40,"cap":0,"mix":[0,0,0,0,0]}
var chief_hut_at_start := false
var breed_cooldown := [0.0,0.0,0.0]  # original stock[18] 750 ticks
var enemy_stock_stage := [0,0,0]     # rec277/278 weapon stock grants
var objective_text := ""
# Score counters (video 53:20 SCORE screen): per tribe built/razed/killed.
var score_stats := [{}, {}, {}]
var toolbar_panel: PanelContainer
var q_menu_panel: PanelContainer
var q_menu_title: Label
var flow_custom := false
var map_panel: PanelContainer
var map_view: TextureRect
var build_info_panel: PanelContainer
var build_info_refs := {}
# Original English story segments (story_tutorial.txt) mapped to
# campaign levels q0-q7; custom maps get no story. English only.
const STORY := {
0:["Long ago these lands were a verdant wonderland. Giant mammoths roamed the forests... then the ice age began and killed everything. Well, almost everything.",
"Chief! The ice is gone! The ice age is over! We can go outside again!",
"The time has come to leave this cave and venture forth! Get your behinds out there!",
"I'm hungry! And it's cold! Go and find me some shelter... and get me something to eat while you're at it!",
"Let's start with some huts, a store and a kitchen. We'll need to gather materials to build with... let's get to work!"],
1:["Chief! Some strange feral looking men are running towards the camp very quickly, what should we do?",
"They look very angry... and they seem to be brandishing clubs in a threatening manner!",
"Oh my... I guess they're not friendly after all... we'd probably better stop them...",
"Now seems like the perfect opportunity to teach you the 'call to arms' command!",
"We should build a gym and a range, and make ourselves new and better weapons!"],
2:["Hail chief, here are our finest and most ferocious warriors!",
"It's time to go and take on the world! Select the 'form up!' command and let's march!",
"We come in peace! ... We'd better get out of here now if we want to leave in peace, one piece that is!",
"Our men are worth three of theirs! Even if that were true, they'd still outnumber us ten to one!",
"Thus the Avnotaklu tribe chased its hostile neighbours from the land."],
3:["They've nicked all our women and kids!",
"Don't you know the first thing about reproduction? Come men! Let us go and save our people from the cooking pot!",
"And so it was that the Avnotaklu separated and went in search of their families...",
"Sssssshhh! I think that's their settlement... let's see if we can't get closer...",
"They're in this hut... we're gonna have to break it down. You saved us, our big strong, muscular heroes!"],
4:["My name is Jafar and I have come to lead you to the promised land, where the sun shines all year round!",
"After many days a mountain loomed on the horizon and at its feet there stood an oasis.",
"Chief, the tribe are miserable, they don't want to go any further, can't we just go home?",
"No! We must carry on! There's nothing but zombies for us back home!",
"Behold! They have blocked the way back, tis a sign! We must go on!"],
5:["Chief! We've found a cave! It looks deep, maybe it leads through the mountain?",
"A thousand greetings, oh mighty chief, we've been expecting you!",
"This is not the land you seek, but you are here! And we are in need of slaves...",
"Attack! Take the women and the children... kill the old ones and the chief!",
"The prophecy! That cactii-addled shaman was right! Protect the chief!"],
6:["It seems like we've built our camp near someone's watering hole... those tigers don't look happy.",
"Zombies, tigers, barbarians, what next? We'd better keep an eye on them...",
"We used them against our enemies once... why not try it again? Well volunteered!",
"I've learned some new moves! I can conjure disease and give people niagra love potion!",
"We're going to have to use every means at our disposal to get out of this place."],
7:["We have journeyed far and wide to find this place. I am tired of wandering, so let us make this place our home.",
"We do not know when peril will strike... oh, there it is.",
"More barbarians! I've had enough of these guys, let's deal with them once and for all!",
"Fighting for peace? Isn't that a bit of a contradiction in terms? Shut up and start killing!",
"And so it was that the Avnotaklu came to find their home."],
}
# Original building descriptions (help_text.txt), PLAN buildings labelled.
const BUILDING_DESC := {
"armoury":"An armourer produces weapons here.",
"training":"Warriors improve melee and throwing skills here. (gym+range+PIA merged)",
"hut":"Villagers rest and reproduce here. (PLAN: one hut houses ten tribesmen)",
"chief_hut":"The chief lives here and the elders meet here to solve the tribes' problems.",
"kitchen":"People eat here, a cook is needed to cook meals.",
"store":"All available resources and weapons are stored here.",
"disco":"People come here to raise their spirits: rest, dance, drink a shot of tigerilla. A DJ is needed.",
"sanctuary":"The shaman communes with the gods here. He can heal people and conjure spells.",
"nursery":"Small children will play here instead of roaming around the map. It's kind of like a pen.",
"tower":"Guards can see further and attack the enemy with throwing weapons from a tower.",
"church":"(New) The Father marries couples here; prayer raises spirits.",
"shop":"(New) Free shop: fruit becomes alcohol for the disco.",
"byre":"(New) Cattle live here; the herdsman milks them.",
"low_chief":"(New) A low chief rules this zamindari base.",
}
var story_pages: Array = []
var story_page := 0
var carryover_applied := false  # campaign carryover: keep roles/marriages
var villager_cycle := -1
var enemies_at_start := false
var wave_start_time := -1.0        # Villagers/Info command cursor

func _ready() -> void:
	rng.seed = 2008
	_load_settings()
	_load_assets()
	camera = Camera2D.new()
	camera.zoom = Vector2(3,3)
	add_child(camera)
	camera.make_current()
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	music_player.finished.connect(_next_music)
	_build_ui()
	_show_language_menu()
	_play_music()
	var args := OS.get_cmdline_user_args()
	if "--shot-menu" in args or "--shot-story" in args or "--shot-help" in args or "--shot-options" in args or "--shot-build" in args or "--shot-language" in args:
		if "--shot-story" in args: start_level(0)
		elif "--shot-help" in args: _show_help()
		elif "--shot-options" in args: _show_options()
		elif "--shot-build" in args: start_level(0); story_pages=[]; menu_panel.visible=false; paused=false; q_menu_panel.visible=true
		elif "--shot-language" in args: _show_language_menu()
		elif "--shot-menu" in args: _show_main_menu()
		await get_tree().create_timer(1.5).timeout
		var shot2 := "res://screenshot.png"
		for a in args:
			if a.begins_with("--shot-out="): shot2 = a.trim_prefix("--shot-out=")
		get_viewport().get_texture().get_image().save_png(shot2)
		get_tree().quit()
	elif "--screenshot" in args or "--shot-day" in args or "--shot-night" in args or "--shot-village" in args or "--shot-traps" in args:
		var shot_level := 11
		for a in args:
			if a.begins_with("--shot-level="): shot_level = int(a.trim_prefix("--shot-level="))
		start_level(shot_level)
		if "--shot-traps" in args:
			var c0 := _village_center(0)
			traps=[{"id":90001,"pos":c0+Vector2(-70,50),"tribe":0,"animal":-1,"kind":"net","spent":false},
				{"id":90002,"pos":c0+Vector2(0,60),"tribe":0,"animal":-1,"kind":"spring","spent":false},
				{"id":90003,"pos":c0+Vector2(70,50),"tribe":0,"animal":-1,"kind":"pit","spent":false}]
			_say("Net / Spring / Pit traps (armoury L1/L2/L3)")
		elif shot_level==11: _showcase()
		if "--shot-night" in args:
			sim_time = 140.0  # deep night in 180s day cycle
			_refresh_hud()
		if "--shot-village" in args or "--shot-traps" in args:
			camera.zoom = Vector2(3,3)
			_clamp_camera()
		await get_tree().create_timer(2.0).timeout
		var shot := "res://screenshot.png"
		for a in args:
			if a.begins_with("--shot-out="): shot = a.trim_prefix("--shot-out=")
		get_viewport().get_texture().get_image().save_png(shot)
		get_tree().quit()
	elif "--autostart" in args:
		start_level(11)

# ---------------------------------------------------------------- assets
func _load_tex(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D

func _first_tex(paths: Array) -> Texture2D:
	for p in paths:
		var t := _load_tex(p)
		if t: return t
	return null

func _load_assets() -> void:
	for id in 244:
		var t := _load_tex("res://assets_local/tiles_exact/tile_%03d.png" % id)
		if t: tile_tex[id] = t
	for kind in ["male","female","elder","child"]:
		var dirs: Array = []
		for d in 8:
			var frames: Array = []
			for f in 4:
				frames.append(_load_tex("res://assets_local/villager2/%s_d%d_f%d.png" % [kind,d,f]))
			dirs.append(frames)
		villager_frames[kind] = dirs
	for bname in BUILDINGS.keys():
		var src: String = "gym" if bname=="training" else bname
		for lvl in [1,2,3]:
			var t := _first_tex([
				"res://assets_local/buildings/%s_l%d.png" % [src,lvl],
				"res://assets_local/buildings/%s_%d.png" % [bname,lvl],
				"res://assets_local/buildings/%s.png" % bname,
				"res://assets_local/new/%s.png" % bname])
			if t: building_tex[bname + str(lvl)] = t
	# Above-head icons = original pi0 task-category sprites 579+cat
	# (f.java q()). Hunt=animal head, wood=tree, meat=meat, deposit=
	# basket-hut, carry/fetch=basket. Every task must have an icon:
	# a missing entry fell back to a letter bubble (playtest bug).
	var icon_map := {"wood":"task_cat13_tree","stone":"task_cat05_stone_pot",
		"food":"task_cat07_basket","fish":"task_cat15_fish","hunt":"task_cat11_animal_head",
		"meat":"task_cat03_meat","bones":"hud_bones_pile","deposit":"task_cat02_basket_hut",
		"carry":"task_cat07_basket","fetch":"task_cat07_basket","raid_crop":"task_cat13_tree",
		"spell_cast":"task_bubble_heal_cross","steal_cattle":"task_cat11_animal_head",
		"rest":"task_cat10_tent","upgrade":"task_cat08_axe","cage":"task_cat11_animal_head",
		"release":"task_cat11_animal_head","graduate":"task_cat14_spear",
		"build":"task_cat10_tent","repair":"task_cat08_axe","cook":"task_cat01_pot",
		"eat":"task_bubble_food_meat","sleep":"task_bubble_sleep_zzz","disco":"task_bubble_happy",
		"marry":"task_bubble_love_hearts","wedding":"task_bubble_love_hearts",
		"heal":"task_bubble_heal_cross","fight":"task_bubble_weapon_club",
		"guard":"task_cat16_eyes","scout":"task_cat16_eyes","train":"task_cat14_spear",
		"craft":"task_cat08_axe","rice":"task_cat06_mushroom","herd":"task_cat11_animal_head",
		"pray":"task_bubble_happy","bury":"task_cat10_tent","funeral":"task_cat10_tent",
		"shop":"task_cat07_basket","bath":"task_cat04_fish_water","spell":"task_bubble_heal_cross",
		"medicine":"task_cat06_mushroom","bridge":"task_cat08_axe","trap":"task_cat08_axe","flee":"task_bubble_angry",
		"story":"task_bubble_happy2","quarrel":"task_bubble_angry","steal":"task_cat07_basket",
		"slaughter":"task_cat03_meat","restock":"task_cat15_fish","milk":"task_cat01_pot",}
	for task in TASK_ICON.keys():
		var t := _first_tex(["res://assets_local/icons/%s.png" % icon_map.get(task,""),
			"res://assets_local/icons/task_%s.png" % task,
			"res://assets_local/icons/%s.png" % task])
		if t: icon_tex[task] = t
	# Original animal animation frames (idle_a, 2 direction blocks):
	# deer 5/dir, boar 5/dir, saber 8/dir. One static frame made the
	# deer look frozen (playtest bug).
	for spec in [["deer","deer",5],["boar","boar",5],["saber","saber",8],["tiger","saber",8]]:
		var dirs: Array = []
		for d in 2:
			var fr: Array = []
			for f in int(spec[2]):
				var ft := _load_tex("res://assets_local/animals/%s_idle_a_d%d_f%d.png" % [spec[1],d,f])
				if ft: fr.append(ft)
			dirs.append(fr)
		if dirs[0].size()>0: animal_frames[spec[0]] = dirs
	for a in ["deer","boar","saber","tiger","small","cow","buffalo","goat"]:
		var t := _first_tex(["res://assets_local/animals/%s.png" % a,
			"res://assets_local/animals/%s_idle_a_d0_f0.png" % a,
			"res://assets_local/animals/saber_idle_a_d0_f0.png" if a=="tiger" else "",
			"res://assets_local/new/%s.png" % a])
		if t: animal_tex[a] = t
	for n in ["background_pi8","title_art","icon","gear_games","thq_wireless"]:
		var mt := _load_tex("res://assets_local/menu/%s.png" % n)
		if mt: menu_tex[n] = mt
	for n in ["church","shop","byre","rice_field","rice_ripe","bridge","grave",
			"cage","trap_pit","training","long_hut","drum","torch","bow","shield"]:
		var t := _load_tex("res://assets_local/new/%s.png" % n)
		if t: new_tex[n] = t

func _play_music() -> void:
	if not settings["music"]:
		music_player.stop()
		return
	for i in range(5):
		var idx := (music_track + i) % 5 + 1
		var stream = _load_tex_stream("res://assets_local/music/track%d.wav" % idx)
		if stream:
			music_track = idx - 1
			music_player.stream = stream
			music_player.volume_db = linear_to_db(maxf(0.01, settings["music_vol"]))
			music_player.play()
			return

func _load_tex_stream(path: String):
	if ResourceLoader.exists(path):
		return load(path)
	return null

func _next_music() -> void:
	music_track = (music_track + 1) % 5
	_play_music()

# ---------------------------------------------------------------- settings
func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://settings.cfg") == OK:
		for k in settings.keys():
			settings[k] = cfg.get_value("settings", k, settings[k])
	game_speed = settings["speed"]
	difficulty = settings["difficulty"]
	if settings["fullscreen"]:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _save_settings() -> void:
	settings["speed"] = game_speed
	settings["difficulty"] = difficulty
	var cfg := ConfigFile.new()
	for k in settings.keys():
		cfg.set_value("settings", k, settings[k])
	cfg.save("user://settings.cfg")

# ---------------------------------------------------------------- UI / menus
func _btn(parent: Control, text: String, fn: Callable) -> Button:
	var b := Button.new()
	b.text = text
	_style_btn(b)
	b.pressed.connect(fn)
	parent.add_child(b)
	return b

func _parchment(bg: Color = Color(0.87,0.74,0.50,0.96)) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = Color(0.42,0.28,0.14)
	st.set_border_width_all(2)
	st.set_corner_radius_all(4)
	st.set_content_margin_all(6)
	return st

func _style_btn(b: Button) -> void:
	b.add_theme_stylebox_override("normal", _parchment(Color(0.82,0.68,0.44,0.97)))
	b.add_theme_stylebox_override("hover", _parchment(Color(0.92,0.78,0.52,0.97)))
	b.add_theme_stylebox_override("pressed", _parchment(Color(0.72,0.56,0.34,0.97)))
	b.add_theme_color_override("font_color", Color(0.25,0.16,0.08))
	b.add_theme_color_override("font_hover_color", Color(0.18,0.11,0.05))
	b.add_theme_font_size_override("font_size", 15)

func _chunky(l: Label, size: int, col: Color = Color(1.0,0.82,0.25)) -> Label:
	# Original HUD font: chunky yellow pixel letters, dark outline.
	if chunky_font == null:
		chunky_font = SystemFont.new()
		chunky_font.font_names = PackedStringArray(["DejaVu Sans","Arial Black","Arial"])
		chunky_font.font_weight = 900
	l.add_theme_font_override("font", chunky_font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.23,0.12,0.04))
	l.add_theme_constant_override("outline_size", maxi(4, size/4))
	return l

func _hud_icon(parent: Control, path: String, px: int = 24) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = _load_tex(path)
	tr.custom_minimum_size = Vector2(px,px)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(tr)
	return tr

func _bar(parent: Control, w: float, fg: Color) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.min_value = 0; pb.max_value = 100; pb.value = 100
	pb.show_percentage = false
	pb.custom_minimum_size = Vector2(w,13)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.16,0.10,0.05); bg.set_corner_radius_all(3)
	bg.border_color = Color(0.35,0.22,0.10); bg.set_border_width_all(1)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fg; fill.set_corner_radius_all(3)
	pb.add_theme_stylebox_override("background", bg)
	pb.add_theme_stylebox_override("fill", fill)
	parent.add_child(pb)
	return pb

func _housing_cap(tribe: int) -> int:
	var cap := 0
	for b in buildings:
		if b["tribe"]==tribe and b["hp"]>0 and b["built"] and b["type"] in ["hut","chief_hut","low_chief"]:
			cap += 10
	return cap

func _needs_worker(b: Dictionary) -> bool:
	# Original yellow "!" over a building with nobody working in it.
	if b["tribe"]!=0 or not b["built"] or b["hp"]<=0: return false
	if b["type"] not in ["kitchen","armoury","disco","sanctuary","training","store","shop","byre","church","nursery"]:
		return false
	return _building_occupants(b) == 0

func _add_hit_flash(pos: Vector2) -> void:
	hit_flashes.append({"pos":pos+Vector2(0,-14),"t":0.0})

func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	# ---- Top parchment strip, ORIGINAL order (frame_630/1449):
	# population x/y, food(berry), wood, stone, bones — chunky yellow.
	# Cooked/rice (plan systems) follow smaller; year/season at right.
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	var torn := _parchment(Color(0.80,0.63,0.38,0.98))
	torn.border_width_bottom = 5
	torn.border_color = Color(0.45,0.30,0.14)
	panel.add_theme_stylebox_override("panel", torn)
	ui_layer.add_child(panel)
	var hud_row := HBoxContainer.new()
	hud_row.add_theme_constant_override("separation", 7)
	panel.add_child(hud_row)
	var items := [["people","gender_male"],["food","hud_berries"],
		["wood","hud_wood_logs"],["stone","hud_stone_pile"],["bones","hud_bones_pile"],
		["cooked","hud_cooked_food"],["rice","task_cat07_basket"]]
	for it in items:
		var main_res: bool = it[0] in ["people","food","wood","stone","bones"]
		var htr := _hud_icon(hud_row, "res://assets_local/icons/%s.png" % it[1], 26 if main_res else 19)
		if it[0]=="food": htr.modulate = Color(1.7,0.55,0.50)
		var val := _chunky(Label.new(), 24 if main_res else 17,
			Color(1.0,0.82,0.25) if main_res else Color(0.45,0.30,0.14))
		hud_row.add_child(val)
		hud_values[it[0]] = val
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud_row.add_child(spacer)
	hud_label = _chunky(Label.new(), 17, Color(0.45,0.30,0.14))
	hud_row.add_child(hud_label)
	# ---- Selected panel (frame_159): portrait, NAME, heart+HP+bar,
	# sex+age, mood face, hunger bar, tired-Z bar, skill icons+numbers.
	sel_panel = PanelContainer.new()
	sel_panel.position = Vector2(10, 50)
	sel_panel.add_theme_stylebox_override("panel", _parchment(Color(0.90,0.77,0.52,0.96)))
	sel_panel.visible = false
	ui_layer.add_child(sel_panel)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 3)
	sel_panel.add_child(sv)
	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 8)
	sv.add_child(row1)
	var portrait := TextureRect.new()
	portrait.custom_minimum_size = Vector2(46,46)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	row1.add_child(portrait)
	sel_refs["portrait"] = portrait
	var name_box := VBoxContainer.new()
	row1.add_child(name_box)
	sel_refs["name"] = _chunky(Label.new(), 26)
	name_box.add_child(sel_refs["name"])
	var hp_row := HBoxContainer.new()
	name_box.add_child(hp_row)
	sel_refs["hp_label"] = _chunky(Label.new(), 20, Color(0.95,0.30,0.20))
	hp_row.add_child(sel_refs["hp_label"])
	sel_refs["hp_bar"] = _bar(hp_row, 110, Color(0.25,0.80,0.30))
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 8)
	sv.add_child(row2)
	sel_refs["row2"] = row2
	sel_refs["sex_icon"] = _hud_icon(row2, "res://assets_local/icons/gender_male.png", 20)
	sel_refs["sex_age"] = _chunky(Label.new(), 20)
	row2.add_child(sel_refs["sex_age"])
	sel_refs["mood_icon"] = _hud_icon(row2, "res://assets_local/icons/mood_happy.png", 24)
	_hud_icon(row2, "res://assets_local/icons/task_bubble_food_meat.png", 20)
	sel_refs["hunger_bar"] = _bar(row2, 74, Color(0.90,0.55,0.15))
	var zl := _chunky(Label.new(), 19, Color(0.25,0.45,0.95))
	zl.text = "Z"
	row2.add_child(zl)
	sel_refs["tired_bar"] = _bar(row2, 74, Color(0.30,0.55,0.95))
	var row3 := HBoxContainer.new()
	row3.add_theme_constant_override("separation", 5)
	sv.add_child(row3)
	sel_refs["row3"] = row3
	var skill_icons := {"melee":"fight","throwing":"train","labour":"build",
		"armourer":"craft","cook":"cook","dj":"disco","shaman":"spell",
		"guard":"guard","scout":"scout"}
	sel_refs["skills"] = {}
	for sk in SKILL_NAMES:
		var tr := TextureRect.new()
		tr.texture = icon_tex.get(skill_icons.get(sk,""), null)
		tr.custom_minimum_size = Vector2(19,19)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		tr.tooltip_text = sk
		row3.add_child(tr)
		var num := _chunky(Label.new(), 17)
		row3.add_child(num)
		sel_refs["skills"][sk] = num
	sel_refs["sub"] = _chunky(Label.new(), 15, Color(0.40,0.26,0.12))
	sv.add_child(sel_refs["sub"])
	# Build/spell mode line only (no text info box in original).
	info_label = _chunky(Label.new(), 17, Color(0.95,0.35,0.15))
	info_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	info_label.position = Vector2(-220, 50)
	info_label.size = Vector2(440, 26)
	info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info_label.add_theme_stylebox_override("normal", _parchment(Color(0.90,0.78,0.54,0.92)))
	info_label.visible = false
	ui_layer.add_child(info_label)
	# ---- Minimap: small parchment-framed corner (Zisan click kept).
	var mm_frame := PanelContainer.new()
	mm_frame.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	mm_frame.position = Vector2(-148,-240)
	mm_frame.size = Vector2(138,138)
	mm_frame.add_theme_stylebox_override("panel", _parchment())
	ui_layer.add_child(mm_frame)
	minimap = TextureRect.new()
	minimap.custom_minimum_size = Vector2(126,126)
	minimap.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	minimap.stretch_mode = TextureRect.STRETCH_SCALE
	minimap.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	minimap.mouse_filter = Control.MOUSE_FILTER_STOP
	minimap.gui_input.connect(_on_minimap_input)
	mm_frame.add_child(minimap)
	# ---- Bottom parchment strip (original): message/dialogue line in
	# chunky font + faint key hints, then parchment ICON bar (plan
	# actions/build kept, icons not text buttons; hover shows name).
	var bar_panel := PanelContainer.new()
	bar_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar_panel.offset_top = -96
	bar_panel.offset_bottom = 0
	bar_panel.add_theme_stylebox_override("panel", _parchment())
	ui_layer.add_child(bar_panel)
	var bv2 := VBoxContainer.new()
	bv2.add_theme_constant_override("separation", 2)
	bar_panel.add_child(bv2)
	var msg_row := HBoxContainer.new()
	bv2.add_child(msg_row)
	msg_label = _chunky(Label.new(), 20, Color(0.55,0.25,0.08))
	msg_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	msg_label.size_flags_stretch_ratio = 3.0
	msg_label.custom_minimum_size = Vector2(0,0)
	msg_label.clip_text = true
	msg_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	msg_row.add_child(msg_label)
	hint_label = Label.new()
	hint_label.text = "Q menu · WASD scroll · wheel zoom · right-click order"
	hint_label.add_theme_font_size_override("font_size", 14)
	hint_label.add_theme_color_override("font_color", Color(0.55,0.42,0.24,0.75))
	msg_row.add_child(hint_label)
	var keypad := GridContainer.new()
	keypad.columns = 3
	keypad.add_theme_constant_override("h_separation", 3)
	keypad.add_theme_constant_override("v_separation", 0)
	for kn in ["7","8","9","4","5","6","1","2","3"]:
		var kl := _chunky(Label.new(), 12, Color(0.45,0.30,0.14))
		kl.text = kn
		keypad.add_child(kl)
	msg_row.add_child(keypad)
	var bar := HBoxContainer.new()
	toolbar_panel = bar_panel
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 4)
	bv2.add_child(bar)
	var actions: Array = [
		["BUILD","build", func(): build_panel.visible = not build_panel.visible],
		["Food","food", func(): _action_order("food")],
		["Wood","wood", func(): _action_order("wood")],
		["Stone","stone", func(): _action_order("stone")],
		["Rice","rice", func(): _action_order("rice")],
		["Hunt","hunt", func(): _action_order("hunt")],
		["Train","train", func(): _action_order("train")],
		["Scout","scout", func(): _action_order("scout")],
		["Guard","guard", func(): _action_order("guard")],
		["Marry","marry", func(): _action_order("marry")],
		["Pray","pray", func(): _action_order("pray")],
		["Shop","shop", func(): _action_order("shop")],
		["Disco","disco", func(): _action_order("disco")],
		["Bath","bath", func(): _action_order("bath")],
		["CALL TO ARMS!","fight", func(): _call_to_arms()],
		["FORM UP","train", func(): _form_up()],
		["VILLAGERS","scout", func(): _villagers_info()],
		["Spell","spell", func(): _cycle_spell()],
		["Map","scout", func(): _toggle_map()],
		["INFO: NONE","scout", func(): _villagers_info()],
		["Pause","", func(): _toggle_pause_menu()],
		["OK","", func(): build_panel.visible=false; map_panel.visible=false; _say("OK")],
	]
	for a in actions:
		var b := Button.new()
		b.custom_minimum_size = Vector2(46,46)
		b.tooltip_text = a[0]
		_style_btn(b)
		if icon_tex.has(a[1]):
			b.icon = icon_tex[a[1]]
			b.expand_icon = true
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		else:
			b.text = "✓" if a[0]=="OK" else "||"  # green check / pause, bottom strip
			b.add_theme_color_override("font_color", Color(0.10,0.70,0.18))
			b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(a[2])
		var aname: String = a[0]
		b.mouse_entered.connect(func(): hint_label.text = aname)
		bar.add_child(b)
	# Q menu (Zisan screenshot 31 Dec): parchment tan bar, yellow
	# pixel title top centre, 5 square icon buttons in a row,
	# green check bottom-left, red X bottom-right.
	q_menu_panel = PanelContainer.new()
	q_menu_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	q_menu_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	q_menu_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	q_menu_panel.offset_bottom = -104
	q_menu_panel.visible = false
	q_menu_panel.add_theme_stylebox_override("panel", _parchment(Color(0.85,0.70,0.45,0.98)))
	ui_layer.add_child(q_menu_panel)
	var qv := VBoxContainer.new()
	qv.add_theme_constant_override("separation", 4)
	q_menu_panel.add_child(qv)
	q_menu_title = _chunky(Label.new(), 30, Color(1.0,0.82,0.10))
	q_menu_title.text = "BUILD"
	q_menu_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	qv.add_child(q_menu_title)
	var qrow := HBoxContainer.new()
	qrow.alignment = BoxContainer.ALIGNMENT_CENTER
	qrow.add_theme_constant_override("separation", 8)
	qv.add_child(qrow)
	var qitems: Array = [
		["BUILD", "craft", "", func(): build_panel.visible = true],
		["CALL TO ARMS!", "fight", "", func(): _call_to_arms()],
		["VILLAGERS", "scout", "✓", func(): _villagers_info()],
		["INFO: NONE", "marry", "", func(): _villagers_info()],
		["FORM UP", "train", "✕", func(): _form_up()],
	]
	for qi in qitems:
		var qb := Button.new()
		qb.custom_minimum_size = Vector2(72, 72)
		qb.tooltip_text = qi[0]
		_style_btn(qb)
		if icon_tex.has(qi[1]):
			qb.icon = icon_tex[qi[1]]
			qb.expand_icon = true
			qb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if qi[2] != "":
			var mark := _chunky(Label.new(), 26,
				Color(0.10,0.75,0.18) if qi[2] == "✓" else Color(0.90,0.12,0.08))
			mark.text = qi[2]
			mark.position = Vector2(46, 38)
			mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
			qb.add_child(mark)
		var qname: String = qi[0]
		qb.mouse_entered.connect(func(): q_menu_title.text = qname)
		qb.pressed.connect(func(): q_menu_title.text = qname)
		qb.pressed.connect(qi[3])
		qrow.add_child(qb)
	var qfoot := HBoxContainer.new()
	qv.add_child(qfoot)
	var qok := _btn(qfoot, "✓", func(): q_menu_panel.visible = false)
	qok.add_theme_color_override("font_color", Color(0.10,0.75,0.18))
	qok.add_theme_font_size_override("font_size", 30)
	qok.custom_minimum_size = Vector2(56, 44)
	var qsp := Control.new()
	qsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	qfoot.add_child(qsp)
	var qx := _btn(qfoot, "✕", func(): q_menu_panel.visible = false; build_panel.visible = false)
	qx.add_theme_color_override("font_color", Color(0.90,0.12,0.08))
	qx.add_theme_font_size_override("font_size", 30)
	qx.custom_minimum_size = Vector2(56, 44)
	# Build panel (plan menu kept, parchment, above bottom strip).
	build_panel = PanelContainer.new()
	build_panel.position = Vector2(12, 52)
	build_panel.visible = false
	build_panel.add_theme_stylebox_override("panel", _parchment())
	ui_layer.add_child(build_panel)
	var bv := VBoxContainer.new()
	build_panel.add_child(bv)
	var bl := _chunky(Label.new(), 26, Color(1.0,0.82,0.10))
	bl.text = "BUILD"
	bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bv.add_child(bl)
	var bscroll := ScrollContainer.new()
	bscroll.custom_minimum_size = Vector2(440, 300)
	bv.add_child(bscroll)
	var bgrid := GridContainer.new()
	bgrid.columns = 1
	bscroll.add_child(bgrid)
	for bname in BUILD_ORDER:
		var d: Dictionary = BUILDINGS[bname]
		var bb := _btn(bgrid, "%s  %dw %ds %db
%s" % [d["label"].to_upper(), d["cost"][0], d["cost"][1], d["cost"][2], BUILDING_DESC.get(bname,"")],
			func(): build_mode = bname; _say("PLACE THE BUILDING."))
		var btex: Texture2D = building_tex.get(bname+"1")
		if bname=="hut" and new_tex.has("long_hut"): btex = new_tex["long_hut"]
		if btex:
			bb.icon = btex
			bb.expand_icon = true
			bb.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			bb.custom_minimum_size = Vector2(400,56)
		bb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		bb.clip_text = true
	var bridge_btn := _btn(bv, "Bridge (5 wood, armoury worker)", func(): build_mode = "bridge"; _say("Click water for bridge"))
	if new_tex.has("bridge"): bridge_btn.icon = new_tex["bridge"]; bridge_btn.expand_icon = true
	_btn(bv, "Net trap (10w, armoury L1, worker places)", func(): build_mode = "trap_net"; _say("Click land for net trap"))
	_btn(bv, "Spring trap (10w 5s, armoury L2, worker places)", func(): build_mode = "trap_spring"; _say("Click land for spring trap"))
	var trap_btn := _btn(bv, "Pit trap (5w 10s, armoury L3, worker places)", func(): build_mode = "trap_pit"; _say("Click jungle path for pit trap"))
	if new_tex.has("trap_pit"): trap_btn.icon = new_tex["trap_pit"]; trap_btn.expand_icon = true
	_btn(bv, "Upgrade selected building", func(): _upgrade_selected())
	_btn(bv, "Demolish selected building", func(): _demolish_selected())
	_btn(bv, "Get out! (eject occupants)", func(): _get_out_selected())
	_btn(bv, "Dismiss selected", func(): _dismiss_selected())
	_btn(bv, "Back to work", func(): _back_to_work_selected())
	_btn(bv, "Unload cargo at store", func(): _unload_selected())
	_btn(bv, "Repair selected building", func(): _repair_selected())
	_btn(bv, "Cancel upgrade/repair", func(): _cancel_selected_work())
	_btn(bv, "Recipe: next", func(): _cycle_recipe())
	_btn(bv, "Craft weapon: next", func(): _cycle_craft())
	var brow := HBoxContainer.new()
	bv.add_child(brow)
	var okb := _btn(brow, "✓", func(): build_panel.visible = false)
	var bsp := Control.new(); bsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; brow.add_child(bsp)
	okb.add_theme_color_override("font_color", Color(0.10,0.70,0.18))
	okb.add_theme_font_size_override("font_size", 26)
	var xb := _btn(brow, "X", func(): build_mode = ""; build_panel.visible = false; _refresh_hud())
	xb.add_theme_color_override("font_color", Color(0.85,0.15,0.10))
	xb.add_theme_font_size_override("font_size", 26)
	for c in bv.get_children():
		if c is Button: _style_btn(c)
	# Build info parchment (video 14:00 kitchen / 31:15 armoury):
	# thumbnail left, NAME + description, cost, PLACE THE BUILDING.
	build_info_panel = PanelContainer.new()
	build_info_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	build_info_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	build_info_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	build_info_panel.offset_bottom = -104
	build_info_panel.add_theme_stylebox_override("panel", _parchment())
	build_info_panel.visible = false
	ui_layer.add_child(build_info_panel)
	var bih := HBoxContainer.new()
	bih.add_theme_constant_override("separation", 10)
	build_info_panel.add_child(bih)
	var bthumb := TextureRect.new()
	bthumb.custom_minimum_size = Vector2(84,84)
	bthumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bthumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bthumb.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bih.add_child(bthumb)
	build_info_refs["thumb"] = bthumb
	var biv := VBoxContainer.new()
	bih.add_child(biv)
	build_info_refs["name"] = _chunky(Label.new(), 24, Color(0.45,0.28,0.12))
	biv.add_child(build_info_refs["name"])
	build_info_refs["desc"] = _chunky(Label.new(), 16, Color(0.45,0.28,0.12))
	build_info_refs["desc"].autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	build_info_refs["desc"].custom_minimum_size = Vector2(380,0)
	biv.add_child(build_info_refs["desc"])
	build_info_refs["cost"] = _chunky(Label.new(), 18)
	biv.add_child(build_info_refs["cost"])
	var bx := Button.new()
	bx.text = "X"
	bx.custom_minimum_size = Vector2(40,40)
	bx.add_theme_color_override("font_color", Color(0.85,0.15,0.10))
	bx.add_theme_font_size_override("font_size", 26)
	bx.pressed.connect(func(): build_mode = ""; _refresh_hud())
	bih.add_child(bx)
	# Full map parchment (video 27:55 / 49:35): explored land,
	# orange building blocks, green camera rectangle, click to jump.
	map_panel = PanelContainer.new()
	map_panel.set_anchors_preset(Control.PRESET_CENTER)
	map_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	map_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	map_panel.add_theme_stylebox_override("panel", _parchment())
	map_panel.visible = false
	ui_layer.add_child(map_panel)
	var mv := VBoxContainer.new()
	map_panel.add_child(mv)
	var ml := _chunky(Label.new(), 24, Color(0.45,0.28,0.12))
	ml.text = "MAP (click to go there, M to close)"
	ml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mv.add_child(ml)
	map_view = TextureRect.new()
	map_view.custom_minimum_size = Vector2(600,600)
	map_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_view.stretch_mode = TextureRect.STRETCH_SCALE
	map_view.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	map_view.mouse_filter = Control.MOUSE_FILTER_STOP
	map_view.gui_input.connect(_on_fullmap_input)
	mv.add_child(map_view)
	menu_panel = PanelContainer.new()
	menu_panel.set_anchors_preset(Control.PRESET_CENTER)
	menu_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	menu_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	menu_panel.add_theme_stylebox_override("panel", _parchment())
	ui_layer.add_child(menu_panel)

func _menu_box(title: String) -> VBoxContainer:
	for c in menu_panel.get_children():
		c.queue_free()
	menu_panel.set_anchors_preset(Control.PRESET_CENTER)
	menu_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	menu_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	menu_panel.offset_left=0; menu_panel.offset_right=0
	menu_panel.offset_top=0; menu_panel.offset_bottom=0
	menu_panel.visible = true
	var v := VBoxContainer.new()
	menu_panel.add_child(v)
	var l := _chunky(Label.new(), 30, Color(0.45,0.28,0.12))
	l.text = title
	v.add_child(l)
	return v

func _menu_art(v: VBoxContainer, name: String, w: float) -> void:
	if not menu_tex.has(name): return
	var tr := TextureRect.new()
	tr.texture = menu_tex[name]
	var tex: Texture2D = menu_tex[name]
	tr.custom_minimum_size = Vector2(w, w*tex.get_height()/maxf(tex.get_width(),1.0))
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	v.add_child(tr)

func _show_language_menu() -> void:
	# Live original: language parchment first. Zisan plan: English
	# only, so ENGLISH is the one choice (other languages removed).
	in_game = false
	var v := _menu_box("LANGUAGE")
	_menu_art(v, "title_art", 150.0)
	_btn(v, "▶ ENGLISH ◀", func(): _show_play_music_menu())
	_refresh_hud()

func _show_play_music_menu() -> void:
	# Live original title parchment: "PLAY MUSIC?"
	var v := _menu_box("PLAY MUSIC?")
	_menu_art(v, "background_pi8", 300.0)
	_btn(v, "YES", func(): settings["music"]=true; _save_settings(); _play_music(); _show_main_menu())
	_btn(v, "NO", func(): settings["music"]=false; _save_settings(); _play_music(); _show_main_menu())

func _show_main_menu() -> void:
	# Live original main menu: PLAY HELP OPTIONS ABOUT EXIT.
	in_game = false
	paused = false
	var v := _menu_box("PREHISTORIC TRIBES")
	_menu_art(v, "title_art", 150.0)
	_menu_art(v, "background_pi8", 300.0)
	_btn(v, "PLAY", func(): _show_play_menu())
	_btn(v, "HELP", func(): _show_help())
	_btn(v, "OPTIONS", func(): _show_options())
	_btn(v, "ABOUT", func(): _show_about())
	_btn(v, "EXIT", func(): get_tree().quit())
	_refresh_hud()

func _show_play_menu() -> void:
	var v := _menu_box("PLAY")
	_btn(v, "CAMPAIGN", func(): flow_custom=false; _show_difficulty_menu())
	_btn(v, "CUSTOM", func(): flow_custom=true; _show_difficulty_menu())
	_btn(v, "LOAD", func(): _show_save_menu(false))
	_btn(v, "BACK", func(): _show_main_menu())

func _show_difficulty_menu() -> void:
	var v := _menu_box("DIFFICULTY")
	_btn(v, "▶ EASY ◀" if difficulty==0 else "EASY", func(): difficulty=0; _save_settings(); _show_level_menu(flow_custom))
	_btn(v, "▶ HARD ◀" if difficulty==1 else "HARD", func(): difficulty=1; _save_settings(); _show_level_menu(flow_custom))
	_btn(v, "BACK", func(): _show_play_menu())

func _show_level_menu(custom: bool = false) -> void:
	# Campaign maps and Custom maps are separate lists (Zisan 29 Dec),
	# all unlocked (plan). Campaign 1 asks the tutorial prompt.
	var v := _menu_box("CUSTOM" if custom else "CAMPAIGN")
	var grid := GridContainer.new()
	grid.columns = 2
	v.add_child(grid)
	var idxs: Array = range(8,20) if custom else range(0,12)
	for n in idxs.size():
		var i: int = idxs[n]
		var lv: Dictionary = LEVELS[i]
		if i==0:
			_btn(grid, "1. OUTSIDE — TUTORIAL", func(): _show_tutorial_prompt())
		else:
			_btn(grid, "%d. %s — %s" % [n+1, lv["name"].to_upper(), lv["kind"]],
				func(): start_level(i))
	_btn(v, "BACK", func(): _show_difficulty_menu())

func _show_tutorial_prompt() -> void:
	var v := _menu_box("PLAY TUTORIAL?")
	_btn(v, "YES", func(): start_level(0))
	_btn(v, "NO", func(): start_level(1))

func _opt_row(v: VBoxContainer, label: String, value: String, fn: Callable) -> void:
	# Live OPTIONS: MUSIC ON / HINTS ON with ◀ ▶ triangles.
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	var l := _chunky(Label.new(), 22, Color(0.45,0.28,0.12))
	l.text = label
	row.add_child(l)
	_btn(row, "◀", fn)
	var val := _chunky(Label.new(), 22, Color(0.45,0.28,0.12))
	val.text = value
	row.add_child(val)
	_btn(row, "▶", fn)

func _show_options() -> void:
	var v := _menu_box("OPTIONS")
	_opt_row(v, "MUSIC", "ON" if settings["music"] else "OFF", func():
		settings["music"] = not settings["music"]; _save_settings(); _play_music(); _show_options())
	_opt_row(v, "HINTS", "ON" if settings.get("hints",true) else "OFF", func():
		settings["hints"] = not settings.get("hints",true); _save_settings(); _show_options())
	_btn(v, "Music volume: %d%%" % int(settings["music_vol"]*100), func():
		settings["music_vol"] = fmod(settings["music_vol"] + 0.25, 1.01)
		_save_settings(); _play_music(); _show_options())
	_btn(v, "Sound: %s" % ("On" if settings["sound"] else "Off"), func():
		settings["sound"] = not settings["sound"]; _save_settings(); _show_options())
	_btn(v, "Game speed: x%.1f" % game_speed, func():
		game_speed = 0.5 if game_speed >= 4.0 else game_speed * 2.0
		_save_settings(); _show_options())
	_btn(v, "Fullscreen: %s" % ("On" if settings["fullscreen"] else "Off"), func():
		settings["fullscreen"] = not settings["fullscreen"]
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN
			if settings["fullscreen"] else DisplayServer.WINDOW_MODE_WINDOWED)
		_save_settings(); _show_options())
	var ll := Label.new()
	ll.text = "Language: English"
	v.add_child(ll)
	_btn(v, "BACK", func(): _show_main_menu() if not in_game else _toggle_pause_menu())

func _show_help() -> void:
	var v := _menu_box("Help")
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(620,0)
	var lines: Array = ["Lead your tribe in its bid to survive in the prehistoric world. There are 4 types of resources: food, wood, stones and bones.",
	"Each villager has name, gender, age, happiness, hit points, hunger, tiredness, weapon and skills. Skills grow by performing the task.",
	"",
	"Controls (adapted): Left-click / drag box: select. Right-click land, tree, stone, bush, water, animal or building: order.",
	"Build button: choose a building, click land (red reason = cannot place there). Bridge and tiger pit trap there too.",
	"Action bar: gather, rice, hunt, train, scout, guard, marry, pray, shop, disco, bath, Call Arms, Form Up, Villagers, Spell.",
	"WASD / screen edge / middle-drag / minimap click: scroll. Wheel: zoom. Space: pause. 1/2/3: speed. F5: save, F9: load.",
	"",
	"Buildings:"]
	for bname in BUILD_ORDER:
		lines.append(BUILDINGS[bname]["label"]+": "+BUILDING_DESC.get(bname,""))
	lines.append("")
	lines.append("Keep people fed, rested and happy. The chief nearby makes work faster. Enemy attacks only after year 40.")
	l.text = "\n".join(lines)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(640,560)
	scroll.add_child(l)
	v.add_child(scroll)
	_btn(v, "Back", func(): _show_main_menu() if not in_game else _toggle_pause_menu())

func _show_about() -> void:
	var v := _menu_box("About")
	var l := Label.new()
	l.text = "Prehistoric Tribes (2008) — private fan rewrite.\nFor Zisan's personal fun and education only.\nNot open source, not commercial. Original game (c) THQ Wireless / Gear Games."
	v.add_child(l)
	_menu_art(v, "icon", 72.0)
	_menu_art(v, "gear_games", 192.0)
	_menu_art(v, "thq_wireless", 240.0)
	_btn(v, "Back", func(): _show_main_menu())

func _show_save_menu(saving: bool) -> void:
	var v := _menu_box("SAVE" if saving else "LOAD")
	for slot in range(1, 7):
		var exists := FileAccess.file_exists("user://save%d.json" % slot)
		var sl := slot
		_btn(v, "Slot %d%s %s" % [slot, " (campaign)" if slot==1 else " (custom)" if slot==2 else "", "(saved)" if exists else "(empty)"], func():
			save_slot = sl
			if saving and exists:
				# Original confirm parchment (video 05:05).
				var cv := _menu_box("")
				var cl := _chunky(Label.new(), 24, Color(0.45,0.28,0.12))
				cl.text = "PREVIOUS SAVE\nDATA WILL BE\nLOST! CONTINUE?"
				cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				cv.add_child(cl)
				_btn(cv, "YES", func():
					save_game(sl); menu_panel.visible = false; paused = false
					_say("GAME SAVED."))
				_btn(cv, "NO", func(): _show_save_menu(true))
			elif saving:
				save_game(sl); menu_panel.visible = false; paused = false
				_say("GAME SAVED.")
			elif exists:
				load_game(sl); menu_panel.visible = false; paused = false)
	_btn(v, "Back", func(): _show_main_menu() if not in_game else _toggle_pause_menu())

func _toggle_pause_menu() -> void:
	if not in_game:
		return
	if menu_panel.visible and paused:
		menu_panel.visible = false
		paused = false
		return
	paused = true
	# Live pause: RESUME SAVE OPTIONS HELP QUIT. Video pause also
	# showed LOAD, so LOAD stays (reconciled, report FIX-V12).
	var v := _menu_box("")
	_btn(v, "RESUME", func(): menu_panel.visible = false; paused = false)
	_btn(v, "SAVE", func(): _show_save_menu(true))
	_btn(v, "LOAD", func(): _show_save_menu(false))
	_btn(v, "OPTIONS", func(): _show_options())
	_btn(v, "HELP", func(): _show_help())
	_btn(v, "MAIN MENU", func(): _show_main_menu())
	_btn(v, "QUIT", func(): get_tree().quit())

func _say(t: String) -> void:
	message = t
	message_until = sim_time + 6.0
	_refresh_hud()

# ---------------------------------------------------------------- levels
func start_level(idx: int) -> void:
	level_idx = idx
	menu_panel.visible = false
	build_panel.visible = false
	in_game = true
	paused = false
	sim_time = 36.0  # morning; 180s day cycle, 60s = 1 year
	level_elapsed = 0.0
	timers["wave"] = 210.0
	last_drum_time = -100.0
	last_disease_time = -100.0
	game_over = ""
	captured = false
	waves_survived = 0
	wave_active = false
	wave_attacker_ids.clear(); projectiles.clear(); damage_numbers.clear()
	score_stats = [{"built":0,"razed":0,"killed":0},{"built":0,"razed":0,"killed":0},{"built":0,"razed":0,"killed":0}]
	verdict_timer = -1.0; enemy_build_idx = [0,0,0]; enemy_build_timer = [8.0,8.0,8.0]
	node_regen_acc = 0.0; carcass_acc = 0.0; chief_hut_at_start = false
	breed_cooldown = [0.0,0.0,0.0]; enemy_stock_stage = [0,0,0]
	carryover_applied = false; villager_cycle = -1
	level_animal = {"homes":0,"radius":8,"interval":40,"cap":0,"mix":[0,0,0,0,0]}
	fish_dead_until = -1.0
	villagers.clear(); animals.clear(); buildings.clear()
	fields.clear(); graves.clear(); traps.clear(); nodes.clear(); bridges.clear()
	selected_list.clear(); selected_building = -1; build_mode = ""; spell_mode = ""
	stocks = [_empty_stock(), _empty_stock(), _empty_stock()]
	chief_id = [-1,-1,-1]; awaiting_chief=false
	var lv: Dictionary = LEVELS[idx]
	if int(lv["q"]) >= 0 and _load_original_level(int(lv["q"])):
		pass
	else:
		_generate_themed_map(str(lv.get("theme","kingdoms")))
	_organic_terrain()
	_finish_level_setup()
	camera.zoom = Vector2(3,3)
	_clamp_camera()
	_update_fog()
	_refresh_minimap()
	_refresh_hud()
	chief_hut_at_start = _find_building(0,"chief_hut") >= 0
	enemies_at_start = _count_tribe(1)>0 or _count_tribe(2)>0
	objective_text = _objective_for(idx)
	_say("%s — %s. %s" % [lv["name"], lv["kind"], objective_text])
	queue_redraw()
	if STORY.has(idx) and "-s" not in OS.get_cmdline_args():
		story_pages = STORY[idx]
		story_page = 0
		_show_story_page()

func _show_story_page() -> void:
	paused = true
	var lv: Dictionary = LEVELS[level_idx]
	var line: String = str(story_pages[story_page])
	var speaker := "CHIEF"
	if "Jafar" in line: speaker = "JAFAR"
	elif line.begins_with("Chief") or "Chief!" in line: speaker = "TRIBESMAN"
	elif story_page == 0: speaker = "ELDER"
	var v := _menu_box(str(lv["name"]).to_upper())
	var sp := _chunky(Label.new(), 18, Color(0.85,0.20,0.10))
	sp.text = speaker
	v.add_child(sp)
	# Speech box sits at the top, like original dialogue (not centre).
	menu_panel.anchor_left=0.5; menu_panel.anchor_right=0.5
	menu_panel.anchor_top=0.0; menu_panel.anchor_bottom=0.0
	menu_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	menu_panel.grow_vertical = Control.GROW_DIRECTION_END
	menu_panel.offset_left=-380; menu_panel.offset_right=380
	menu_panel.offset_top=54; menu_panel.offset_bottom=54
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(720,0)
	_chunky(l, 21, Color(1.0,0.85,0.20))
	l.text = line
	v.add_child(l)
	var pg := Label.new()
	pg.text = "%s — %s   (%d / %d)" % [lv["name"], lv["kind"], story_page+1, story_pages.size()]
	v.add_child(pg)
	if story_page+1 < story_pages.size():
		_btn(v, "Next", func(): story_page+=1; _show_story_page())
	else:
		_btn(v, "Begin", func(): menu_panel.visible=false; paused=false)
	_btn(v, "Skip story", func(): menu_panel.visible=false; paused=false)

func _new_stock() -> Dictionary:
	return {"cooked":20,"food":60,"wood":120,"stone":80,"bones":20,"rice":20,
		"fruit":20,"fish":10,"meat":10,"milk":0,"leather":0,"vines":0,"medicine":5,
		"alcohol":0,"weapons":{"club":3,"spear":2}}

func _empty_stock() -> Dictionary:
	return {"cooked":0,"food":0,"wood":0,"stone":0,"bones":0,"rice":0,"fruit":0,
		"fish":0,"meat":0,"milk":0,"leather":0,"vines":0,"medicine":0,"alcohol":0,"weapons":{}}

func _stock_from_array(a: Array) -> Dictionary:
	# Original stock index: 0 cooked,1 raw food,2 wood,3 stone,4 bones,
	# 5..10 weapons club/stone/spear/stone axe/bone mace/tomahawk.
	var s := _empty_stock()
	if a.size() < 11: return s
	s["cooked"]=int(a[0]); s["food"]=int(a[1]); s["wood"]=int(a[2])
	s["stone"]=int(a[3]); s["bones"]=int(a[4])
	var wn := ["club","stone","spear","stone axe","bone mace","tomahawk"]
	for i in 6:
		if int(a[5+i]) > 0: s["weapons"][wn[i]] = int(a[5+i])
	return s

func _objective_for(idx: int) -> String:
	match idx:
		0: return "Objective: build a Store, Kitchen and Hut."
		3: return "Objective: capture the enemy land, then survive 10 waves."
		11: return "Peaceful village: grow to 20 people with Church, Kitchen and Byre (free play until then)."
		_: return "Objective: destroy all enemy buildings."

func _hash2(x: int, y: int, salt: int = 0) -> int:
	return absi((x*73856093) ^ (y*19349663) ^ (salt*83492791) ^ (x*y*2971215073))

func _terrain_cat(id: int) -> int:
	# 0 grass, 1 dirt, 2 water, 3 other (trees/rocks/nodes/decor handled apart)
	if id <= 2 or (id >= 9 and id <= 28) or (id >= 76 and id <= 114): return 0
	if (id >= 3 and id <= 5) or (id >= 115 and id <= 134): return 1
	if (id >= 6 and id <= 8) or (id >= 29 and id <= 40) or (id >= 166 and id <= 172): return 2
	return 3

func _variant(cat: int, x: int, y: int) -> int:
	# Category-preserving original variant (grass 0-2, dirt 3-5, water 6-8).
	return cat*3 + _hash2(x,y,cat) % 3

func _organic_terrain() -> void:
	# Break 4x block scaling: wobble category borders, then original
	# boundary/shore/decor tiles (9-28 grass edges, 29-40 shoreline,
	# 76-114 grass decor, 128-134 dirt decor, 166-172 reeds).
	var protected := PackedByteArray()
	protected.resize(map_w*map_h)
	for b in buildings:
		var d: Dictionary = BUILDINGS[b["type"]]
		for yy in range(b["tile"].y, b["tile"].y+int(d["h"])):
			for xx in range(b["tile"].x, b["tile"].x+int(d["w"])):
				if xx>=0 and yy>=0 and xx<map_w and yy<map_h:
					protected[yy*map_w+xx] = 1
	# Several majority passes break 4x rectangles (dirt/water/grass).
	for pass_i in 3:
		var src0 := tile_id.duplicate()
		for y in range(1,map_h-1):
			for x in range(1,map_w-1):
				var i := y*map_w+x
				var id0: int = src0[i]
				if id0 > 8 or protected[i]: continue
				var cat0 := _terrain_cat(id0)
				var counts0 := [0,0,0]
				for o in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1),
						Vector2i(1,1),Vector2i(-1,-1),Vector2i(1,-1),Vector2i(-1,1)]:
					var nc0 := _terrain_cat(src0[(y+o.y)*map_w+x+o.x])
					if nc0 < 3: counts0[nc0] += 1
				var best0 := cat0
				for c in 3:
					if counts0[c] > counts0[best0]: best0 = c
				if best0 != cat0 and counts0[best0] >= 4 and _hash2(x,y,pass_i) % 100 < 70:
					tile_id[i] = _variant(best0,x,y)
	var src := tile_id.duplicate()
	for y in range(1,map_h-1):
		for x in range(1,map_w-1):
			var i := y*map_w+x
			var id: int = src[i]
			if id > 8 or protected[i]: continue
			var cat := _terrain_cat(id)
			var counts := [0,0,0]
			for o in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1),
					Vector2i(1,1),Vector2i(-1,-1),Vector2i(1,-1),Vector2i(-1,1)]:
				var nc := _terrain_cat(src[(y+o.y)*map_w+x+o.x])
				if nc < 3: counts[nc] += 1
			var best := cat
			for c in 3:
				if counts[c] > counts[best]: best = c
			if best != cat and counts[best] >= 3 and _hash2(x,y,9) % 100 < 55:
				tile_id[i] = _variant(best,x,y)
	# Base pass only (no decor yet): shore sand, dirt patches, variants.
	src = tile_id.duplicate()
	for y in range(1,map_h-1):
		for x in range(1,map_w-1):
			var i := y*map_w+x
			var id: int = src[i]
			if id > 8 or protected[i]: continue
			var cat := _terrain_cat(id)
			var adj := [false,false,false]
			for o in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
				var nc := _terrain_cat(src[(y+o.y)*map_w+x+o.x])
				if nc < 3: adj[nc] = true
			var h := _hash2(x,y,21)
			if cat == 0:
				if adj[2]: tile_id[i] = _variant(1,x,y)  # sandy shore
				elif _hash2(x/9,y/9,31) % 7 == 0 and h % 3 == 0:
					tile_id[i] = _variant(1,x,y)  # dirt patch in grass
				else: tile_id[i] = _variant(0,x,y)
			elif cat == 1:
				# Grass-dominant like original video: the 4x dirt
				# regions became huge brown fields with green
				# rectangles (playtest). Dirt now survives only in
				# small wobbled patches + shore; rest turns grass.
				# Video LGgLRj9mhBg (Wastelands): orange dirt is the
				# dominant ground there, grass is the patch. Desert
				# pass same. Other levels keep grass-dominant.
				var dirt_land: bool = int(LEVELS[level_idx].get("q",-1)) in [4,8]
				var patch := _hash2(x/11,y/11,61) % 6 == 0 and _hash2(x/3,y/3,71) % 4 != 0 and h % 5 != 0
				if dirt_land:
					patch = _hash2(x/13,y/13,61) % 5 != 0 or h % 4 != 0
				var shore: bool = adj[2]
				if patch or shore: tile_id[i] = _variant(1,x,y)
				else: tile_id[i] = _variant(0,x,y)
			elif cat == 2:
				if adj[0] or adj[1]: tile_id[i] = 166 + h % 7  # shore reeds
				elif h % 29 == 0: tile_id[i] = 166 + h % 7
				else: tile_id[i] = _variant(2,x,y)
	# Rock pass (STONE-FIX B): cliff 41-62 stays cliff (cave 47 kept),
	# stone 63-75/115-127 stays stone. Decor 76-114 is NOT rock and is
	# never converted. Edge thinning 38% applies to cliff only;
	# scattered stone/tree objects are not thinned or rewritten.
	src = tile_id.duplicate()
	for y in range(1,map_h-1):
		for x in range(1,map_w-1):
			var i := y*map_w+x
			var id: int = src[i]
			if protected[i]: continue
			if id < 41 or id > 62: continue  # cliff/rock face only
			var open_n := 0
			for o in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
				if _terrain_cat(src[(y+o.y)*map_w+x+o.x]) < 3: open_n += 1
			var h := _hash2(x,y,43)
			if open_n>=2 and h%100<38:
				tile_id[i] = _variant(1 if h%3==0 else 0,x,y)
			elif id != 47:
				tile_id[i] = 41 + h % 22
				if tile_id[i] == 47: tile_id[i] = 48  # cave only where original
	# Decor pass AFTER rock pass so flowers/pebbles survive (STONE-FIX B).
	# Rates kept: flowers h%9, pebbles h%7 on grass; dirt pebbles h%6.
	for y in range(1,map_h-1):
		for x in range(1,map_w-1):
			var i := y*map_w+x
			var id: int = tile_id[i]
			if id > 8 or protected[i]: continue
			var h := _hash2(x,y,21)
			if id <= 2:
				if h % 17 == 0: tile_id[i] = 95 + h % 20
				elif h % 29 == 0: tile_id[i] = 76 + h % 19
			elif id >= 3 and id <= 5:
				if h % 23 == 0: tile_id[i] = 128 + h % 7
	# Dirt clearing around buildings, as original village ground.
	for b in buildings:
		var d: Dictionary = BUILDINGS[b["type"]]
		for yy in range(b["tile"].y-1, b["tile"].y+int(d["h"])+1):
			for xx in range(b["tile"].x-1, b["tile"].x+int(d["w"])+1):
				if xx<1 or yy<1 or xx>=map_w-1 or yy>=map_h-1: continue
				var i := yy*map_w+xx
				if _terrain_cat(tile_id[i])==0 and _hash2(xx,yy,53)%3==0:
					tile_id[i] = _variant(1,xx,yy)

func _scatter_cells(x: int, y: int, id: int) -> Array:
	# STONE-FIX A: K=4 point objects per original tile, one jittered cell
	# per 2x2 quadrant of the 4x4 block (distinct, spacing >=2 mostly).
	var cells: Array = []
	for qy in 2:
		for qx in 2:
			var h := _hash2(x*2+qx, y*2+qy, id)
			cells.append(Vector2i(x*SCALE+qx*2+(h%2), y*SCALE+qy*2+((h/2)%2)))
	return cells

func _load_original_level(q: int) -> bool:
	var path := "res://assets_local/levels/q%d.json" % q
	if not FileAccess.file_exists(path):
		return false
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (data is Dictionary):
		return false
	var ow := int(data["width"]); var oh := int(data["height"])
	map_w = ow * SCALE; map_h = oh * SCALE
	tile_id.resize(map_w * map_h)
	explored.resize(map_w * map_h)
	explored.fill(0)
	var tiles: Array = data["tiles"]
	# Area terrain fills its 4x4 block; point objects (stone, decor,
	# bush, trees, nodes) scatter K=4 (nodes K=2) over underlying base,
	# so one original stone pile is no longer a 16-pile carpet.
	var node_extra: Array = []
	for y in oh:
		for x in ow:
			var id := int(tiles[y*ow+x])
			if id >= 9 and id <= 28: id = 0
			elif id >= 29 and id <= 40: id = 6
			var base_cat := 0
			if id >= 3 and id <= 5: base_cat = 1
			elif id >= 6 and id <= 8: base_cat = 2
			elif id >= 115 and id <= 134: base_cat = 1
			elif id == 243: base_cat = 1
			# Wastelands/desert (video): objects stand on orange dirt,
			# not grass. Flowers keep grass.
			if q in [4,8] and id > 8 and not (id>=95 and id<=114):
				base_cat = 1
			# Fill block with underlying base (cliff fills as itself).
			for dy in SCALE:
				for dx in SCALE:
					var gx := x*SCALE+dx; var gy := y*SCALE+dy
					tile_id[gy*map_w+gx] = id if (id>=41 and id<=62) else _variant(base_cat,gx,gy)
			if id <= 8 or (id>=41 and id<=62):
				continue
			var cells := _scatter_cells(x,y,id)
			if id >= 175 and id <= 179:
				var c0: Vector2i = cells[0]
				tile_id[c0.y*map_w+c0.x] = id
				node_extra.append([x,y,id])  # second node offset below
			elif id == 243:
				var c1: Vector2i = cells[0]
				tile_id[c1.y*map_w+c1.x] = 150  # blocked decor, one only
			else:
				# Stone/decor/bush/tree/reeds keep their own band/id.
				for c in cells:
					var nid := id
					var h := _hash2(c.x,c.y,17)
					if id>=63 and id<=75: nid = 63 + h%13
					elif id>=115 and id<=127: nid = 115 + h%13
					tile_id[c.y*map_w+c.x] = nid
	# Node K=2: second copy offset >=6 tiles onto nearby unblocked base.
	for ne in node_extra:
		var ox := int(ne[0])*SCALE; var oy := int(ne[1])*SCALE; var nid2 := int(ne[2])
		var placed := false
		for r in range(6,26,2):
			if placed: break
			for a in 8:
				var h := _hash2(ox+a,oy+r,nid2)
				var gx := clampi(ox + int(round(cos(a*PI/4.0)*r)) + h%3-1, 1, map_w-2)
				var gy := clampi(oy + int(round(sin(a*PI/4.0)*r)) + (h/3)%3-1, 1, map_h-2)
				var cur: int = tile_id[gy*map_w+gx]
				if cur <= 5:
					tile_id[gy*map_w+gx] = nid2; placed = true; break
	var setup: Dictionary = data.get("setup", {})
	level_animal = {"homes":int(setup.get("animal_homes_rec202",0)),
		"radius":int(setup.get("animal_radius_rec203",8)),
		"interval":int(setup.get("animal_spawn_interval_rec204",40)),
		"cap":int(setup.get("animal_cap_per_home_rec205",0)),
		"mix":setup.get("animal_species_mix_rec265",[0,0,0,0,0])}
	# Starting stock from level data (original table), not one big pile.
	if bool(setup.get("stock_applied",false)):
		stocks[0] = _stock_from_array(setup.get("player_stock",[]))
		stocks[1] = _stock_from_array(setup.get("enemy_stock",[]))
	else:
		# Carryover levels q1/q6: stock skipped in original setup.
		# Standalone entry (PLAN 1 all unlocked): player raw row,
		# enemy huge table (invented fallback, labelled in FIX-V5).
		stocks[0] = _stock_from_array(setup.get("player_stock_raw",[]))
		stocks[1] = _stock_from_array([1000,2000,2000,2000,2000,2000,0,2000,0,0,0])
	var has_player := false
	for e in setup.get("villagers", []):
		if int(e["tribe"]) == 0: has_player = true
	var carry := {}
	if not has_player:
		carry = _load_carryover(q)
	for e in setup.get("buildings", []):
		var tribe := int(e["tribe"])
		if q == 11 and tribe == 1: continue  # peaceful village per plan
		_add_building(SETUP_TYPE.get(int(e["type"]), "hut"), tribe,
			Vector2i(int(e["x"])*SCALE, int(e["y"])*SCALE), int(e.get("level",1)), true)
	for e in setup.get("villagers", []):
		var tribe := int(e["tribe"])
		if q == 11 and tribe == 1: continue
		var v := _add_villager(tribe, _tile_center(int(e["x"])*SCALE+2, int(e["y"])*SCALE+2),
			int(e.get("age",25)), bool(e.get("weapon_bit",false)))
		_apply_profile_skills(v, int(e.get("skill_tier",1)), bool(e.get("skill_bonus_bit",false)))
	if not has_player:
		if not carry.is_empty():
			_apply_carryover(carry)
		else:
			# Standalone fallback only: modest village, no forced town.
			_place_village(0, Vector2i(map_w/5, map_h/2), 12, false)
	for e in setup.get("animals", []):
		_add_animal("tiger", _tile_center(int(e["x"])*SCALE, int(e["y"])*SCALE), -1)
	if q == 3:
		# Zisan design: exactly 10 people, capture enemy land, 10 waves.
		while _count_tribe(0) < 10:
			_add_villager(0, _village_center(0) + Vector2(rng.randf_range(-60,60), rng.randf_range(-40,40)), 24, true)
	return true

func _apply_profile_skills(v: Dictionary, tier: int, bonus: bool) -> void:
	# Spawn skills from setup profile tier (exact original mapping
	# partly UNKNOWN; tier raises base, bonus adds one higher skill).
	for name in SKILL_NAMES:
		v["skills"][name] = clampi(tier-1 + rng.randi_range(0,2), 0, 10)
	if bonus:
		var name: String = SKILL_NAMES[rng.randi()%SKILL_NAMES.size()]
		v["skills"][name] = clampi(int(v["skills"][name])+2, 0, 10)
	v["skill"] = int(v["skills"]["labour"])

func _save_carryover(from_q: int) -> void:
	# Campaign carryover q0->q1, q5->q6: snapshot player tribe at win.
	var pv: Array = []; var pb: Array = []
	for v in villagers:
		if v["tribe"]==0 and v["alive"]: pv.append(_ser(v))
	for b in buildings:
		if b["tribe"]==0 and b["hp"]>0: pb.append(_ser(b))
	var data := {"from_q":from_q,"villagers":pv,"buildings":pb,"stock":_ser(stocks[0]),
		"chief":chief_id[0],"next_id":next_id}
	var f := FileAccess.open("user://carryover%d.json"%from_q, FileAccess.WRITE)
	if f: f.store_string(JSON.stringify(data))

func _load_carryover(q: int) -> Dictionary:
	var from_q := 0 if q==1 else 5
	var path := "user://carryover%d.json" % from_q
	if not FileAccess.file_exists(path): return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	return data if data is Dictionary else {}

func _apply_carryover(carry: Dictionary) -> void:
	# Campaign carryover: every id is re-issued in the new level, so
	# spouse/spouses/home_id/chief_id/friend MUST be remapped through
	# the old->new table or marriages/homes/chief point at strangers.
	# Roles and marriages are kept as-is (no _assign_roles re-roll).
	carryover_applied = true
	stocks[0] = carry.get("stock", stocks[0])
	var id_map := {}
	for bd in carry.get("buildings", []):
		var b: Dictionary = bd.duplicate(true)
		var tile := Vector2i(clampi(int(b["tile"][0]),1,map_w-6), clampi(int(b["tile"][1]),1,map_h-6))
		if _placement_reason(str(b["type"]), tile) != "":
			# Old spot is water/blocked/occupied here: spiral to a
			# nearby valid footprint instead of stacking buildings.
			for r in range(2, 60, 2):
				var found := false
				for a in 8:
					var cand := tile + Vector2i(int(round(cos(a*PI/4.0)*r)), int(round(sin(a*PI/4.0)*r)))
					if _placement_reason(str(b["type"]), cand) == "":
						tile = cand; found = true; break
				if found: break
		b["tile"] = tile
		var d: Dictionary = BUILDINGS[b["type"]]
		b["pos"] = _tile_center(tile.x+int(d["w"])/2, tile.y+int(d["h"])/2)
		b["upgrading"] = false; b["upgrade_progress"] = 0.0
		id_map[int(b["id"])] = next_id
		b["id"] = next_id; next_id += 1
		buildings.append(b)
	for vd in carry.get("villagers", []):
		var v: Dictionary = vd.duplicate(true)
		for k in ["pos","target","target_pos","home","prev_pos","gather_pos"]:
			if v.has(k): v[k] = _deser_pos(v[k])
		v["pos"] = Vector2(clampf(v["pos"].x, 40.0, map_w*TILE_W-40.0),
			clampf(v["pos"].y, 40.0, map_h*TILE_H-40.0))
		id_map[int(v["id"])] = next_id
		v["id"] = next_id; next_id += 1
		v["inside"] = -1; v["slot"] = -1; v["task"] = "idle"; v["state"] = "idle"
		v["target_id"] = -1; v["prev_task"] = ""; v["prev_target"] = -1
		v["repeat"] = ""; v["player_order"] = false
		if not v.has("skills"): v["skills"] = _new_skills(2)
		villagers.append(v)
	for v in villagers:
		if v["tribe"] != 0: continue
		v["spouse"] = int(id_map.get(int(v.get("spouse",-1)), -1))
		var sp: Array = []
		for sid in v.get("spouses", []):
			if id_map.has(int(sid)): sp.append(int(id_map[int(sid)]))
		v["spouses"] = sp
		if sp.is_empty(): v["spouse"] = -1
		elif v["spouse"] < 0: v["spouse"] = sp[0]
		v["home_id"] = int(id_map.get(int(v.get("home_id",-1)), -1))
		v["friend"] = int(id_map.get(int(v.get("friend",-1)), -1))
	chief_id[0] = int(id_map.get(int(carry.get("chief",-1)), -1))
	if chief_id[0] < 0:
		for v in villagers:
			if v["tribe"]==0 and v["alive"] and v.get("role","")=="chief":
				chief_id[0] = v["id"]; break

func _generate_themed_map(theme: String) -> void:
	map_w = 320; map_h = 320
	if theme in ["kingdoms","delta","brothers"]:
		map_w = 384; map_h = 320
	tile_id.resize(map_w*map_h)
	explored.resize(map_w*map_h)
	explored.fill(0)
	var noise := FastNoiseLite.new(); noise.seed = hash(theme); noise.frequency = 0.014
	var forest := FastNoiseLite.new(); forest.seed = hash(theme)+7; forest.frequency = 0.03
	for y in map_h:
		for x in map_w:
			var n := noise.get_noise_2d(x,y)
			var id := _variant(0,x,y)
			if theme == "delta" and (abs(x-map_w/2) < 7 or abs(x-y) < 5 or abs(x+y-map_w) < 5):
				id = _variant(2,x,y)
			elif theme == "kingdoms" and abs(x-map_w/2) < 8:
				id = _variant(2,x,y)
			elif theme == "island" and Vector2(x-map_w/2,y-map_h/2).length() > map_w*0.34:
				id = _variant(2,x,y)
			elif n < -0.45: id = _variant(2,x,y)
			elif n + float(_hash2(x,y,5)%21-10)*0.004 < -0.36: id = _variant(1,x,y)
			elif forest.get_noise_2d(x,y) > (0.05 if theme=="tiger" else 0.30) and _hash2(x,y,7) % 3 != 0:
				id = 183 + _hash2(x,y,7) % 49
			elif n > 0.72: id = 41 + _hash2(x,y,11) % 22  # cliff high ground
			elif n > 0.58 and _hash2(x,y,11) % 4 == 0: id = 63 + _hash2(x,y,11) % 13
			elif _hash2(x,y,13) % 23 == 0: id = 95 + _hash2(x,y,13) % 20
			tile_id[y*map_w+x] = id
	# Resource nodes: 320, mix berry/mushroom/fish/meat/bone, spacing 5.
	var node_mix: Array = []
	for i in 112: node_mix.append(175)
	for i in 96: node_mix.append(176)
	for i in 48: node_mix.append(177)
	for i in 32: node_mix.append(178)
	for i in 32: node_mix.append(179)
	var placed_nodes: Array = []
	for nid in node_mix:
		for attempt in 40:
			var x := rng.randi_range(4,map_w-5); var y := rng.randi_range(4,map_h-5)
			if _blocked_tile(x,y): continue
			var ok := true
			for pn in placed_nodes:
				if abs(pn.x-x)<5 and abs(pn.y-y)<5: ok=false; break
			if ok:
				tile_id[y*map_w+x] = nid
				placed_nodes.append(Vector2i(x,y))
				break
	# Themed maps are new content (PLAN 34): invented starting stock.
	stocks = [_new_stock(), _new_stock(), _new_stock()]
	level_animal = {"homes":2,"radius":8,"interval":35,"cap":4,"mix":[2,2,1,1,0]}
	_place_village(0, Vector2i(map_w/6, map_h/2), 16, true)
	if theme != "cattle":
		_place_village(1, Vector2i(map_w*5/6, map_h/2), 16, true)
	else:
		_place_village(1, Vector2i(map_w*5/6, map_h/2), 14, true)
	if theme == "brothers":
		_place_village(2, Vector2i(map_w/2, map_h/6), 14, true)
	for tribe in [0,1,2]:
		if _count_tribe(tribe)==0: continue
		var c := _village_center(tribe)
		for kind in ["cow","cow","buffalo","goat","goat","goat"]:
			_add_animal(kind, c+Vector2(rng.randf_range(-120,120), rng.randf_range(50,110)), tribe)
		for i in 4:
			fields.append({"pos":c+Vector2(-140+i*26, 90),"stage":rng.randf_range(0.2,0.9),"tribe":tribe,"cursed":false})
	if theme == "ruins":
		for i in 8:
			_add_building(["hut","store","kitchen","tower"][i%4], -1,
				Vector2i(map_w/2+rng.randi_range(-30,30), map_h/2+rng.randi_range(-30,30)), 1, true)

func _place_village(tribe: int, c: Vector2i, people: int, full: bool) -> void:
	_clear_area(c, 26)
	_add_building("chief_hut", tribe, c+Vector2i(-2,-2), 1, true)
	_add_building("store", tribe, c+Vector2i(4,-2), 1, true)
	_add_building("kitchen", tribe, c+Vector2i(-8,3), 1, true)
	_add_building("hut", tribe, c+Vector2i(4,3), 1, true)
	_add_building("hut", tribe, c+Vector2i(-8,-8), 1, true)
	if full:
		_add_building("armoury", tribe, c+Vector2i(9,3), 1, true)
		_add_building("training", tribe, c+Vector2i(-14,3), 1, true)
		_add_building("sanctuary", tribe, c+Vector2i(9,-8), 1, true)
		_add_building("church", tribe, c+Vector2i(-14,-9), 1, true)
		_add_building("shop", tribe, c+Vector2i(14,-2), 1, true)
		_add_building("byre", tribe, c+Vector2i(14,5), 1, true)
		_add_building("disco", tribe, c+Vector2i(-3,9), 1, true)
		_add_building("nursery", tribe, c+Vector2i(5,9), 1, true)
		_add_building("tower", tribe, c+Vector2i(18,0), 1, true)
	for i in people:
		_add_villager(tribe, _tile_center(c.x,c.y)+Vector2(rng.randf_range(-90,90),rng.randf_range(-60,60)),
			rng.randi_range(14,45), i%4==0)

func _clear_area(c: Vector2i, r: int) -> void:
	# Organic round clearing, not a square.
	for y in range(maxi(1,c.y-r), mini(map_h-1,c.y+r)):
		for x in range(maxi(1,c.x-r), mini(map_w-1,c.x+r)):
			var rr := float(r) * (0.82 + float(_hash2(x,y,31)%36)/100.0)
			if Vector2(x-c.x,y-c.y).length() > rr: continue
			if tile_id[y*map_w+x] >= 175 or _is_water(x,y):
				tile_id[y*map_w+x] = _variant(0,x,y)

func _finish_level_setup() -> void:
	# No forced full town: buildings/livestock/rice are buildable and
	# enemy-AI goals (PLAN systems exist, not pre-built free). Roles
	# only where the building exists; wild animals from level data.
	_register_nodes()
	for tribe in [0,1,2]:
		if _count_tribe(tribe) > 0:
			# Carryover tribe keeps its chief/roles/marriages.
			if tribe==0 and carryover_applied: continue
			_assign_roles(tribe)
	var mix: Array = level_animal.get("mix",[0,0,0,0,0])
	var cap_total := int(level_animal.get("homes",0)) * int(level_animal.get("cap",0))
	var species := ["deer","boar","tiger","saber","small"]
	var bag: Array = []
	for i in mini(5,mix.size()):
		for j in int(mix[i]): bag.append(species[i])
	var existing_wild := 0
	for a in animals:
		if a["tribe"]==-1: existing_wild += 1
	if not bag.is_empty():
		for i in maxi(0, cap_total-existing_wild):
			_add_animal(bag[i%bag.size()], _random_land(), -1)
	camera.position = _village_center(0)
	_clamp_camera()

func _register_nodes() -> void:
	nodes.clear()
	for y in map_h:
		for x in map_w:
			var id: int = tile_id[y*map_w+x]
			if id >= 175 and id <= 179:
				var amounts := [20,20,20,15,25]
				nodes["%d,%d"%[x,y]] = {"type":id-174,"amount":amounts[id-175],"x":x,"y":y}

func _assign_roles(tribe: int) -> void:
	var adults: Array = []
	for v in villagers:
		if v["tribe"]==tribe and v["age"]>=14: adults.append(v)
	if adults.is_empty(): return
	var chief: Dictionary = adults[0]
	for v in adults:
		if v["age"] > chief["age"]: chief = v
	chief["role"] = "chief"; chief["chief_child"] = true
	chief_id[tribe] = chief["id"]
	# Slot-0 roles only where that building already exists.
	var role_building := [["cook","kitchen"],["father","church"],["shaman","sanctuary"],
		["herdsman","byre"],["armourer","armoury"],["dj","disco"],["guard","tower"],["scout","training"]]
	var ai := 1
	for rb in role_building:
		if _find_building(tribe, rb[1]) < 0: continue
		while ai < adults.size() and adults[ai]["role"] != "villager": ai += 1
		if ai >= adults.size(): break
		adults[ai]["role"] = rb[0]; ai += 1
	if _find_building(tribe,"sanctuary")>=0:
		while ai < adults.size() and adults[ai]["role"] != "villager": ai += 1
		if ai < adults.size(): adults[ai]["role"] = "shaman_helper"; ai += 1
	if _find_building(tribe,"low_chief")>=0:
		for v in adults:
			if v["role"]=="villager":
				v["role"] = "low_chief"; break
	var males: Array = []; var females: Array = []
	for v in adults:
		if v["role"] in ["father"]: continue
		(males if v["gender"]=="M" else females).append(v)
	for i in mini(males.size(), females.size()):
		if i % 2 == 0 and males[i]["spouses"].is_empty() and females[i]["spouses"].is_empty():
			_marry(males[i], females[i], false)

func _count_tribe(tribe: int) -> int:
	var n := 0
	for v in villagers:
		if v["tribe"]==tribe and v["alive"]: n += 1
	return n

func _village_center(tribe: int) -> Vector2:
	var bi := _find_building(tribe, "chief_hut")
	if bi >= 0: return buildings[bi]["pos"]
	for v in villagers:
		if v["tribe"]==tribe: return v["pos"]
	return Vector2(map_w*TILE_W/2.0, map_h*TILE_H/2.0)

func _find_building(tribe: int, bname: String) -> int:
	for i in buildings.size():
		if buildings[i]["tribe"]==tribe and buildings[i]["type"]==bname and buildings[i]["hp"]>0:
			return i
	return -1

func _tile_center(x: int, y: int) -> Vector2:
	return Vector2(x*TILE_W+TILE_W/2.0, y*TILE_H+TILE_H/2.0)

func _world_to_tile(p: Vector2) -> Vector2i:
	return Vector2i(clampi(int(p.x/TILE_W),0,map_w-1), clampi(int(p.y/TILE_H),0,map_h-1))

func _random_land() -> Vector2:
	for i in 60:
		var x := rng.randi_range(3,map_w-4); var y := rng.randi_range(3,map_h-4)
		if not _blocked_tile(x,y): return _tile_center(x,y)
	return _tile_center(map_w/2, map_h/2)

func _is_water(x: int, y: int) -> bool:
	if x<0 or y<0 or x>=map_w or y>=map_h: return true
	var id: int = tile_id[y*map_w+x]
	return (id>=6 and id<=8) or (id>=29 and id<=40) or (id>=166 and id<=172)

func _blocked_tile(x: int, y: int) -> bool:
	if x<=0 or y<=0 or x>=map_w-1 or y>=map_h-1: return true
	if bridges.has("%d,%d"%[x,y]): return false
	var id: int = tile_id[y*map_w+x]
	if id>=175 and id<=179: return false
	if id>=180 and id<=231: return true
	return (id>=6 and id<=8) or (id>=29 and id<=75) or (id>=115 and id<=127) \
		or (id>=135 and id<=176) or (id>=183 and id<=215)

func _placement_reason(bname: String, tile: Vector2i) -> String:
	# Footprint validity: inside map, no water, no blocked terrain
	# (tree/stone/cliff/decor), no resource node, no overlap with an
	# existing building. "" means the footprint is buildable.
	var d: Dictionary = BUILDINGS[bname]
	if tile.x < 1 or tile.y < 1 or tile.x+int(d["w"]) > map_w-1 or tile.y+int(d["h"]) > map_h-1:
		return "outside the map"
	for y in range(tile.y, tile.y+int(d["h"])):
		for x in range(tile.x, tile.x+int(d["w"])):
			if _is_water(x,y): return "on water"
			var id: int = tile_id[y*map_w+x]
			if id>=175 and id<=179: return "on a resource pile"
			if _blocked_tile(x,y): return "blocked by trees/stone"
	for b in buildings:
		if b["hp"]<=0: continue
		var bd: Dictionary = BUILDINGS[b["type"]]
		var r1 := Rect2i(tile, Vector2i(int(d["w"]), int(d["h"])))
		var r2 := Rect2i(b["tile"], Vector2i(int(bd["w"]), int(bd["h"])))
		if r1.intersects(r2): return "overlaps another building"
	return ""

func _add_building(bname: String, tribe: int, tile: Vector2i, lvl: int, done: bool) -> int:
	var d: Dictionary = BUILDINGS[bname]
	tile.x = clampi(tile.x, 1, map_w-int(d["w"])-1)
	tile.y = clampi(tile.y, 1, map_h-int(d["h"])-1)
	var hp: float = d["hp"][clampi(lvl,1,3)-1]
	buildings.append({"id":next_id,"type":bname,"tribe":tribe,"tile":tile,
		"pos":_tile_center(tile.x+int(d["w"])/2, tile.y+int(d["h"])/2),
		"level":lvl,"hp":hp if done else hp*0.15,"max_hp":hp,"built":done,
		"progress":1.0 if done else 0.0,"recipe":0,"craft":"spear","fire":0.0,"base":0,
		"upgrading":false,"upgrade_progress":0.0,"upgrade_acc":[0.0,0.0,0.0],"upgrade_paid":[0,0,0]})
	next_id += 1
	return buildings.size()-1

func _new_skills(base: int = 1) -> Dictionary:
	var d := {}
	for name in SKILL_NAMES:
		d[name] = clampi(base-1 + rng.randi_range(0,2), 0, 10)
	return d

func _skill(v: Dictionary, name: String) -> int:
	if not v.has("skills") or not (v["skills"] is Dictionary):
		v["skills"] = _new_skills(2)
	return int(v["skills"].get(name,0))

func _skill_roll(v: Dictionary, name: String, chance_pct: float, cap: int) -> void:
	# Original gain (b.java:2923-2937): rand(100)<chance and
	# current<cap -> +1, rolled per completed work cycle.
	if _skill(v,name) < cap and rng.randf()*100.0 < chance_pct:
		_set_skill(v, name, _skill(v,name)+1)

func _set_skill(v: Dictionary, name: String, val: int) -> void:
	if not v.has("skills"): v["skills"] = _new_skills(2)
	v["skills"][name] = clampi(val,0,10)
	v["skill"] = int(v["skills"].get("labour",0))

func _add_villager(tribe: int, pos: Vector2, age: int, armed: bool) -> Dictionary:
	var gender := "M" if rng.randf()<0.5 else "F"
	var v := {"id":next_id,"tribe":tribe,"pos":pos,"target":pos,"task":"idle",
		"state":"idle","timer":0.0,"name":(NAMES_M if gender=="M" else NAMES_F)[rng.randi()%20],
		"gender":gender,"age":float(age),"skin":"white" if rng.randf()<0.5 else "black",
		"hp":60.0+age,"max_hp":60.0+age,"mood":75.0,"hunger":80.0,"tired":80.0,
		"role":"villager","weapon":"spear" if armed else "","shield":false,
		"skill":1,"skills":_new_skills(2),"cargo":"","cargo_n":0,"spouse":-1,"spouses":[],
		"player_order":false,"prev_task":"","prev_pos":pos,"prev_target":-1,"prev_repeat":"",
		"gather_pos":pos,"gather_tile":[-1,-1],"slot":-1,
		"family":rng.randi_range(1,8),"home_id":-1,"inside":-1,"disease":"","disease_t":0.0,"pregnant":0.0,
		"disease_counter":0.0,"protect_until":-1.0,"age_int":age,"hp_regen_acc":0.0,"disco_drank":false,
		"dir":2,"walk":0.0,"alive":true,"chief_child":false,"friend":-1,"pride":0.0,
		"target_id":-1,"target_pos":pos,"repeat":"","home":pos,"cooldown":0.0}
	v["skill"] = int(v["skills"]["labour"])
	next_id += 1
	villagers.append(v)
	return v

func _add_animal(kind: String, pos: Vector2, tribe: int) -> Dictionary:
	var stats := {"deer":[20,0],"boar":[30,2],"tiger":[50,4],"saber":[50,4],
		"cow":[40,0],"buffalo":[55,0],"goat":[20,0],"small":[20,0]}
	var s: Array = stats.get(kind,[30,0])
	var a := {"id":next_id,"kind":kind,"pos":pos,"target":pos,"tribe":tribe,
		"hp":float(s[0]),"dmg":float(s[1]),"age":rng.randf_range(2,8),"timer":rng.randf_range(1,4),
		"dir":2,"walk":0.0,"alive":true,"caged":false,"milk":1.0,"home":pos,"bite_cd":0.0}
	next_id += 1
	animals.append(a)
	return a

func _marry(a: Dictionary, b: Dictionary, ceremony: bool) -> void:
	if a["id"] in b["spouses"]: return
	a["spouses"].append(b["id"]); b["spouses"].append(a["id"])
	a["spouse"] = b["id"]; b["spouse"] = a["id"]
	a["family"] = b["family"]
	if ceremony:
		var church := _find_building(a["tribe"], "church")
		var p: Vector2 = buildings[church]["pos"] if church>=0 else a["pos"]
		_set_task(a,"wedding",p); _set_task(b,"wedding",p)
		# Guests: idle family only, up to church inside capacity;
		# never pull workers/player-ordered villagers off their jobs.
		var cap := 10
		if church>=0:
			cap = INSIDE_CAP["church"][clampi(int(buildings[church]["level"]),1,3)-1]
		var guests := 0
		for v in villagers:
			if guests>=cap: break
			if v["tribe"]==a["tribe"] and v["alive"] and v["family"]==a["family"] \
					and v["task"]=="idle" and not v.get("player_order",false):
				_set_task(v,"wedding",p+Vector2(rng.randf_range(-50,50),rng.randf_range(-30,30)))
				guests += 1
		if a["tribe"]==0: _say("%s married %s" % [a["name"],b["name"]])

# ---------------------------------------------------------------- orders
func _set_task(v: Dictionary, task: String, pos: Vector2, target_id: int = -1, source: String = "auto") -> void:
	if not v["alive"]: return
	# Original: mood<10 refuses PLAYER orders only; flee/enemy/drum/
	# autonomous tasks are never blocked. Call-to-arms uses source
	# "arms" and also bypasses.
	if source == "player" and Needs.order_refused(v["mood"]) and task not in ["eat","sleep","disco","idle"]:
		if v["tribe"]==0: _say(v["name"] + ": leave me alone, tyrant! I'm depressed.")
		return
	v["task"] = task
	v["inside"] = -1
	v["slot"] = -1
	v["target_pos"] = pos
	v["target"] = pos
	v["target_id"] = target_id
	v["state"] = "go"
	v["timer"] = 0.0
	v["player_order"] = source == "player"
	v["path"] = []  # new order: repath from scratch
	v["stuck_t"] = 0.0

func _call_to_arms() -> void:
	# Original call to arms: breaks mood refusal, unarmed adults
	# equip from store stock, everyone gathers at the chief's hut.
	var c := _village_center(0)
	var n := 0
	for v in villagers:
		if not v["alive"] or v["tribe"]!=0 or v["age"]<14: continue
		if v["weapon"]=="":
			for wname in ["tomahawk","bow","spear","bone mace","stone axe","bamboo spear","club","sling","stone","bone knife","torch"]:
				if int(stocks[0]["weapons"].get(wname,0))>0:
					stocks[0]["weapons"][wname]-=1; v["weapon"]=wname; break
		if v["weapon"]!="":
			_set_task(v,"move",c+Vector2((n%6-2.5)*22,(n/6)*18),-1,"arms")
			n += 1
	_say("Call to arms! %d armed villagers gather at the chief's hut." % n)

func _form_up() -> void:
	# Original command: form up! Selected villagers (or all armed
	# adults when nothing is selected) gather in formation rows at
	# the village centre; breaks mood refusal like call to arms.
	var sel := _selected_villagers()
	var squad: Array = []
	for v in sel:
		if v["age"]>=12: squad.append(v)
	if squad.is_empty():
		for v in villagers:
			if v["alive"] and v["tribe"]==0 and v["age"]>=14 and v["weapon"]!="":
				squad.append(v)
	if squad.is_empty():
		_say("No armed villagers to form up"); return
	var c := _village_center(0)
	selected_list = []
	for n in squad.size():
		var v: Dictionary = squad[n]
		_set_task(v,"move",c+Vector2((n%8-3.5)*24.0,(n/8)*20.0),-1,"arms")
		selected_list.append(v["id"])
	_say("Form up! %d villagers in formation" % squad.size())
	_refresh_hud()

func _villagers_info() -> void:
	# Original command: villagers/info. Each press selects the next
	# player villager, jumps the camera to them and shows their
	# info line (skills/role/task/mood in the info panel).
	var mine: Array = []
	for v in villagers:
		if v["alive"] and v["tribe"]==0: mine.append(v)
	if mine.is_empty():
		_say("No villagers"); return
	villager_cycle = (villager_cycle+1) % mine.size()
	var v: Dictionary = mine[villager_cycle]
	selected_list = [v["id"]]; selected_building = -1
	camera.position = v["pos"]; _clamp_camera()
	_say("%s (%d/%d) %s age %d task %s mood %d" % [v["name"],
		villager_cycle+1, mine.size(), v["role"], int(v["age"]), v["task"], int(v["mood"])])
	_refresh_hud(); queue_redraw()

func _selected_villagers() -> Array:
	var out: Array = []
	for id in selected_list:
		var v := _villager_by_id(id)
		if not v.is_empty() and v["tribe"]==0: out.append(v)
	return out

func _villager_by_id(id: int) -> Dictionary:
	for v in villagers:
		if v["id"]==id: return v
	return {}

func _building_by_id(id: int) -> Dictionary:
	for b in buildings:
		if b["id"]==id: return b
	return {}

func _animal_by_id(id: int) -> Dictionary:
	for a in animals:
		if a["id"]==id: return a
	return {}

func _home_for(v: Dictionary) -> Dictionary:
	# Each person/family assigned own hut (capacity 10), distributed
	# across huts; chief family in chief hut. New huts get occupants.
	var cur := _building_by_id(int(v.get("home_id",-1)))
	if not cur.is_empty() and cur["hp"]>0 and cur["tribe"]==v["tribe"]:
		return cur
	var want := "hut"
	if v["role"]=="chief": want = "chief_hut"
	elif v["spouse"]>=0:
		var sp := _villager_by_id(int(v["spouse"]))
		if not sp.is_empty() and sp["role"]=="chief": want = "chief_hut"
	var best := {}; var best_n := 999
	for b in buildings:
		if b["tribe"]!=v["tribe"] or b["hp"]<=0 or not b["built"]: continue
		if b["type"]!=want and not (want=="hut" and b["type"]=="low_chief"): continue
		var n := 0; var fam := false
		for o in villagers:
			if o["alive"] and int(o.get("home_id",-1))==b["id"]:
				n += 1
				if o["family"]==v["family"]: fam = true
		var cap := 10
		if n>=cap: continue
		var score := n - (4 if fam else 0)
		if score<best_n: best_n=score; best=b
	if best.is_empty():
		best = _nearest_building(v["tribe"],"hut",v["pos"])
	if not best.is_empty(): v["home_id"] = best["id"]
	return best

func _nearest_building(tribe: int, bname: String, pos: Vector2) -> Dictionary:
	var best := {}; var bd := 1e18
	for b in buildings:
		if b["tribe"]==tribe and b["type"]==bname and b["built"] and b["hp"]>0:
			var d: float = pos.distance_squared_to(b["pos"])
			if d<bd: bd=d; best=b
	return best

func _ensure_spear(v: Dictionary) -> bool:
	# Fishing needs a spear (tutorial text): equip from store stock
	# if available, else the original thought and no order.
	if v["weapon"] in ["spear","bamboo spear"]: return true
	for wname in ["spear","bamboo spear"]:
		if int(stocks[v["tribe"]]["weapons"].get(wname,0))>0:
			if v["weapon"]!="":
				stocks[v["tribe"]]["weapons"][v["weapon"]]=int(stocks[v["tribe"]]["weapons"].get(v["weapon"],0))+1
			stocks[v["tribe"]]["weapons"][wname]-=1
			v["weapon"]=wname
			return true
	if v["tribe"]==0: _say(v["name"]+": how am I supposed to fish without a spear, genius?")
	return false

func _action_order(action: String) -> void:
	var sel := _selected_villagers()
	if sel.is_empty():
		_say("Select villagers first")
		return
	for v in sel:
		if v["age"]<12 and action not in ["bath"]:
			_say(v["name"]+": don't you know child labour is immoral?"); continue
		match action:
			"food","wood","stone","fish","meat","bones":
				if action=="fish" and not _ensure_spear(v): continue
				var p := _find_resource(v["pos"], action)
				if not p.is_finite():
					_say("No "+action+" found nearby"); continue
				var gt := _world_to_tile(p)
				_set_task(v, action, _adjacent_walkable(gt, v["pos"]), -1, "player")
				v["repeat"] = action
				v["gather_pos"] = p
				v["gather_tile"] = [gt.x,gt.y]
			"rice":
				v["role"] = "farmer"
				_set_task(v,"rice",_nearest_field(v),-1,"player")
				v["repeat"] = "rice"
			"hunt":
				var a := _nearest_animal(v["pos"], -1)
				if not a.is_empty(): _set_task(v,"hunt",a["pos"],a["id"],"player")
			"train":
				var b := _nearest_building(0,"training",v["pos"])
				if not b.is_empty(): _assign_worker(v,b)
			"scout":
				v["role"]="scout"; _set_task(v,"scout",_village_center(0),-1,"player")
			"guard":
				v["role"]="guard"; _set_task(v,"guard",v["pos"],-1,"player")
			"marry":
				_try_marry(v)
			"pray","shop","disco":
				var bname: String = {"pray":"church","shop":"shop","disco":"disco"}[action]
				var b := _nearest_building(0,bname,v["pos"])
				if not b.is_empty(): _assign_worker(v,b)
				else: _say("No "+bname+" built yet")
			"bath":
				_set_task(v,"bath",_nearest_water(v["pos"]),-1,"player")
	_refresh_hud()

func _try_marry(v: Dictionary) -> bool:
	if v["age"] < 14 or v["role"]=="father": return false
	# Fundamental rules: mood<10 refuses (original), a home hut with
	# space must exist, and where a Church stands the Father (slot-0
	# church worker) performs the marriage (PLAN church/Father).
	if v["mood"] < 10.0:
		if v["tribe"]==0: _say(v["name"]+" refuses marriage: mood too low")
		return false
	if _home_for(v).is_empty():
		if v["tribe"]==0: _say("No hut with space for a new family")
		return false
	if _find_building(v["tribe"],"church")>=0:
		var has_father := false
		for o in villagers:
			if o["alive"] and o["tribe"]==v["tribe"] and o["role"]=="father":
				has_father = true; break
		if not has_father:
			if v["tribe"]==0: _say("Assign a Father to the Church first")
			return false
	if v["gender"]=="M" and v["spouses"].size()>=3: return false
	if v["gender"]=="F" and v["spouses"].size()>=1: return false
	var best := {}; var bd := 1e18
	for o in villagers:
		if o["tribe"]!=v["tribe"] or not o["alive"] or o["id"]==v["id"]: continue
		if o["gender"]==v["gender"] or o["age"]<14 or o["role"]=="father": continue
		if o["mood"] < 10.0: continue  # partner must not be refusing
		if o["gender"]=="F" and o["spouses"].size()>=1: continue
		if o["gender"]=="M" and o["spouses"].size()>=3: continue
		var d: float = v["pos"].distance_squared_to(o["pos"])
		if d<bd: bd=d; best=o
	if best.is_empty(): return false
	_marry(v,best,true)
	return true

func _adjacent_walkable(tile: Vector2i, from_pos: Vector2) -> Vector2:
	# Stand NEXT TO a tree/stone (its tile is blocked), not on it:
	# ordering wood sent villagers into the blocked tree tile where
	# they slid around and never chopped (playtest bug).
	var best := Vector2.INF; var bd := 1e18
	for o in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1),
			Vector2i(1,1),Vector2i(-1,-1),Vector2i(1,-1),Vector2i(-1,1)]:
		var tx: int = tile.x+o.x; var ty: int = tile.y+o.y
		if _blocked_tile(tx,ty): continue
		var pp := _tile_center(tx,ty)
		var d := from_pos.distance_squared_to(pp)
		if d<bd: bd=d; best=pp
	return best if best.is_finite() else _tile_center(tile.x,tile.y)

func _find_resource(pos: Vector2, kind: String) -> Vector2:
	# Returns Vector2.INF when nothing exists: no gathering from thin air.
	var t := _world_to_tile(pos)
	var best := Vector2.INF; var bd := 1e18
	for y in range(maxi(1,t.y-90), mini(map_h-1,t.y+90)):
		for x in range(maxi(1,t.x-90), mini(map_w-1,t.x+90)):
			var id: int = tile_id[y*map_w+x]
			var ok := false
			if kind=="wood": ok = id>=180 and id<=231
			elif kind=="stone": ok = (id>=63 and id<=75) or (id>=115 and id<=127)
			elif kind=="food": ok = id==175 or id==176
			elif kind=="fish": ok = id==177
			elif kind=="meat": ok = id==178
			elif kind=="bones": ok = id==179
			if ok:
				var p := _tile_center(x,y)
				var d := pos.distance_squared_to(p)
				if d<bd: bd=d; best=p
	return best

func _nearest_water(pos: Vector2) -> Vector2:
	var t := _world_to_tile(pos); var best := pos; var bd := 1e18
	for y in range(maxi(1,t.y-70), mini(map_h-1,t.y+70)):
		for x in range(maxi(1,t.x-70), mini(map_w-1,t.x+70)):
			if _is_water(x,y):
				var p := _tile_center(x,y); var d := pos.distance_squared_to(p)
				if d<bd: bd=d; best=p
	return best

func _nearest_animal(pos: Vector2, tribe: int) -> Dictionary:
	var best := {}; var bd := 1e18
	for a in animals:
		if a["alive"] and not a["caged"] and a["tribe"]==tribe:
			var d: float = pos.distance_squared_to(a["pos"])
			if d<bd: bd=d; best=a
	return best

func _nearest_field(v: Dictionary) -> Vector2:
	var best: Vector2 = v["pos"]; var bd := 1e18
	for f in fields:
		if f["tribe"]==v["tribe"]:
			var d: float = v["pos"].distance_squared_to(f["pos"])
			if d<bd: bd=d; best=f["pos"]
	return best

func _cycle_spell() -> void:
	var spells := ["fire","crop curse","baby magic","tree disease","heal","defence","love potion","disease"]
	var i := spells.find(spell_mode)
	spell_mode = spells[(i+1)%spells.size()]
	_say("Shaman spell: " + spell_mode + " — right-click target")

func _cycle_recipe() -> void:
	var b := _selected_building_dict()
	if b.is_empty() or b["type"]!="kitchen":
		_say("Select a kitchen first"); return
	b["recipe"] = (int(b["recipe"])+1)%RECIPES.size()
	_say("Recipe: " + RECIPES[b["recipe"]])

func _armoury_level(tribe: int) -> int:
	var lvl := 0
	for b in buildings:
		if b["tribe"]==tribe and b["type"]=="armoury" and b["built"] and b["hp"]>0:
			lvl = maxi(lvl, int(b["level"]))
	return lvl

func _armoury_menu(level: int) -> Array:
	return ARMOURY_MENU.get(clampi(level,1,3), [])

func _trap_required_level(kind: String) -> int:
	return {"net":1,"spring":2,"pit":3}.get(kind,3)

func _cycle_craft() -> void:
	var b := _selected_building_dict()
	if b.is_empty() or b["type"]!="armoury":
		_say("Select an armoury first"); return
	var keys: Array = []
	for k in _armoury_menu(int(b["level"])):
		if WEAPONS.has(k): keys.append(k)
	b["craft"] = keys[(keys.find(b["craft"])+1)%keys.size()]
	var wd: Dictionary = WEAPONS[b["craft"]]
	_say("Craft: %s (power %s, cost %dw %ds %db)" % [b["craft"],
		str(wd.get("power","-")), wd["cost"][0], wd["cost"][1], wd["cost"][2]])

func _selected_building_dict() -> Dictionary:
	if selected_building>=0 and selected_building<buildings.size():
		return buildings[selected_building]
	return {}

func _upgrade_selected() -> void:
	var b := _selected_building_dict()
	if b.is_empty() or b["tribe"]!=0: _say("Select your building"); return
	if int(b["level"])>=3: _say("Already level 3"); return
	if not b["built"]: _say("Building is not finished yet"); return
	if b.get("upgrading",false): _say("Upgrade already in progress"); return
	var workers: Array = []
	for v in _selected_villagers():
		if v["age"]>=12 and v["role"]!="chief": workers.append(v)
	if workers.is_empty():
		for v in villagers:
			if workers.size()>=3: break
			if v["tribe"]==0 and v["alive"] and v["age"]>=12 and v["task"]=="idle" and v["role"]!="chief":
				workers.append(v)
	if workers.is_empty():
		_say("Select a worker for the upgrade"); return
	_start_upgrade(b, workers)

func _start_upgrade(b: Dictionary, workers: Array) -> void:
	# Original: upgrade is work, paid progressively as it advances
	# (same shape as repair), not instant. Occupants are ejected
	# only when the new level completes (_upgrade_building).
	b["upgrading"] = true
	b["upgrade_progress"] = 0.0
	b["upgrade_acc"] = [0.0,0.0,0.0]
	b["upgrade_paid"] = [0,0,0]
	b["upgrade_blocked"] = false
	for v in workers:
		_set_task(v,"upgrade",b["pos"],b["id"],"player" if b["tribe"]==0 else "auto")
	if b["tribe"]==0:
		var cost: Array = BUILDINGS[b["type"]]["up"]
		_say("Upgrading %s to level %d (%dw %ds %db paid as work goes)" % [
			BUILDINGS[b["type"]]["label"], int(b["level"])+1, cost[0], cost[1], cost[2]])

func _cancel_selected_work() -> void:
	# Original command: cancel upgrade/repair. Upgrade workers stop
	# and the progressively paid resources are refunded (level was
	# never gained); repair HP already gained stays, no refund.
	var b := _selected_building_dict()
	if b.is_empty() or b["tribe"]!=0: _say("Select your building"); return
	var stopped := 0
	for v in villagers:
		if int(v.get("target_id",-1))==b["id"] and v["task"] in ["upgrade","repair"]:
			v["task"]="idle"; v["state"]="idle"; v["inside"]=-1; v["slot"]=-1
			v["player_order"]=false; stopped+=1
	if b.get("upgrading",false):
		var paid: Array = b.get("upgrade_paid",[0,0,0])
		var keys := ["wood","stone","bones"]
		for i in 3: stocks[0][keys[i]] += int(paid[i])
		b["upgrading"]=false; b["upgrade_progress"]=0.0
		b["upgrade_acc"]=[0.0,0.0,0.0]; b["upgrade_paid"]=[0,0,0]
		_say("Upgrade cancelled, resources refunded")
	elif stopped>0:
		_say("Repair cancelled")
	else:
		_say("No upgrade/repair in progress here")

func _upgrade_building(b: Dictionary) -> void:
	# Original upgrade work ejects occupants; HP is not refilled,
	# it only gains the max-HP difference of the new level.
	for o in villagers:
		if int(o.get("inside",-1))==b["id"]:
			o["inside"]=-1; o["slot"]=-1; o["task"]="idle"; o["state"]="idle"
	var old_max: float = b["max_hp"]
	b["level"] = int(b["level"])+1
	b["max_hp"] = BUILDINGS[b["type"]]["hp"][clampi(int(b["level"]),1,3)-1]
	b["hp"] = minf(b["max_hp"], b["hp"] + (b["max_hp"]-old_max))

func _demolish_selected() -> void:
	# Original command: demolish (no refund proven).
	var b := _selected_building_dict()
	if b.is_empty() or b["tribe"]!=0: _say("Select your building"); return
	_destroy_building(b, {"tribe":0,"name":"","id":-1})
	_say(BUILDINGS[b["type"]]["label"]+" demolished")

func _get_out_selected() -> void:
	# Original command: get out! — eject everyone inside.
	var b := _selected_building_dict()
	if b.is_empty(): _say("Select a building"); return
	var n := 0
	for o in villagers:
		if int(o.get("inside",-1))==b["id"]:
			o["inside"]=-1; o["slot"]=-1; o["task"]="idle"; o["state"]="idle"; n+=1
	_say("%d villagers came out" % n)

func _dismiss_selected() -> void:
	# Original command: dismiss — selected stop work and stand idle.
	for v in _selected_villagers():
		v["task"]="idle"; v["state"]="idle"; v["inside"]=-1; v["slot"]=-1
		v["repeat"]=""; v["player_order"]=false
	_say("Dismissed")

func _back_to_work_selected() -> void:
	# Original command: back to work — resume role/repeat task.
	for v in _selected_villagers():
		if str(v.get("repeat",""))!="":
			var p := _find_resource(v["pos"], v["repeat"])
			if p.is_finite():
				_set_task(v,v["repeat"],p,-1,"player")
				v["gather_pos"]=p
				var gt := _world_to_tile(p); v["gather_tile"]=[gt.x,gt.y]
				continue
		_resume_role(v)
	_say("Back to work")

func _unload_selected() -> void:
	# Original command: unload — carry cargo to the store.
	for v in _selected_villagers():
		if str(v.get("cargo",""))!="" and int(v.get("cargo_n",0))>0:
			_go_deposit(v)
	_say("Unloading at store")

func _repair_selected() -> void:
	var b := _selected_building_dict()
	if b.is_empty(): return
	for v in _selected_villagers():
		_set_task(v,"repair",b["pos"],b["id"])

func _pay(tribe: int, cost: Array) -> bool:
	var s: Dictionary = stocks[tribe]
	if s["wood"]<cost[0] or s["stone"]<cost[1] or s["bones"]<cost[2]: return false
	s["wood"]-=cost[0]; s["stone"]-=cost[1]; s["bones"]-=cost[2]
	return true

func _order_at(world: Vector2) -> void:
	var sel := _selected_villagers()
	if sel.is_empty(): return
	if spell_mode != "":
		_cast_spell(0, spell_mode, world)
		spell_mode = ""
		return
	# Building clicked directly wins over a nearby animal/enemy;
	# enemy/animal only when actually clicked on the sprite.
	var bidx := _building_at(world)
	var enemy := {}; var ed := 22.0
	for v in villagers:
		if v["alive"] and v["tribe"]!=0 and v["pos"].distance_to(world)<ed:
			ed = v["pos"].distance_to(world); enemy=v
	var animal := {}; var ad := 34.0
	for a in animals:
		var d: float = (a["pos"]+Vector2(0,-10)).distance_to(world)
		if a["alive"] and d<ad:
			ad = d; animal=a
	var t := _world_to_tile(world)
	var id: int = tile_id[t.y*map_w+t.x]
	for k in sel.size():
		var v: Dictionary = sel[k]
		var off := Vector2((k%5)-2,(k/5)-1)*Vector2(14,10)
		var child: bool = v["age"]<12
		if bidx>=0 and enemy.is_empty() and animal.is_empty():
			var b: Dictionary = buildings[bidx]
			if child:
				_set_task(v,"move",world+off,-1,"player"); continue
			if b["tribe"]>0:
				_set_task(v,"fight",b["pos"],b["id"],"player"); v["repeat"]=""
			elif b["tribe"]<0:
				_say("Neutral ruin — capture it by fighting nearby enemies first")
			elif not b["built"]:
				_set_task(v,"build",b["pos"],b["id"],"player"); v["repeat"]=""
			elif b.get("upgrading",false):
				_set_task(v,"upgrade",b["pos"],b["id"],"player"); v["repeat"]=""
			elif b["hp"]<b["max_hp"]*0.5 and v["role"] in ["villager","armourer","low_chief"]:
				_set_task(v,"repair",b["pos"],b["id"],"player"); v["repeat"]=""
			else:
				_assign_worker(v,b)
		elif not enemy.is_empty():
			if child:
				_say(v["name"]+" is a child, cannot fight"); continue
			if enemy["age"]<12:
				# Original task 107: carry enemy child, joins tribe.
				_set_task(v,"carry",enemy["pos"],enemy["id"],"player")
				if k==0: _say("Carry "+enemy["name"]+" to your village")
			else:
				_set_task(v,"fight",enemy["pos"],enemy["id"],"player")
				if k==0: _say("Attack "+enemy["name"]+"!")
			v["repeat"]=""
		elif not animal.is_empty():
			if child:
				_say(v["name"]+" is a child, cannot hunt"); continue
			if animal["tribe"]==0 and animal["kind"] in ["cow","buffalo","goat"]:
				_set_task(v,"slaughter",animal["pos"],animal["id"],"player")
			else:
				_set_task(v,"hunt",animal["pos"],animal["id"],"player")
				if k==0: _say("Hunt the "+animal["kind"]+"!")
			v["repeat"]=""
		elif child:
			_set_task(v,"move",world+off,-1,"player"); v["repeat"]=""
		elif id>=180 and id<=231:
			_set_task(v,"wood",_adjacent_walkable(t,v["pos"]),-1,"player"); v["repeat"]="wood"
			v["gather_pos"]=world; v["gather_tile"]=[t.x,t.y]
		elif (id>=63 and id<=75) or (id>=115 and id<=127):
			_set_task(v,"stone",_adjacent_walkable(t,v["pos"]),-1,"player"); v["repeat"]="stone"
			v["gather_pos"]=world; v["gather_tile"]=[t.x,t.y]
		elif id>=175 and id<=179:
			# Per node: 175/176 food, 177 fish, 178 meat, 179 bones.
			var kind: String = ["food","food","fish","meat","bones"][id-175]
			if kind=="fish" and not _ensure_spear(v): continue
			_set_task(v,kind,world,-1,"player"); v["repeat"]=kind
			v["gather_pos"]=world; v["gather_tile"]=[t.x,t.y]
		elif _is_water(t.x,t.y):
			if not _ensure_spear(v): continue
			_set_task(v,"fish",world,-1,"player"); v["repeat"]="fish"
			v["gather_pos"]=world; v["gather_tile"]=[t.x,t.y]
		else:
			_set_task(v,"move",world+off,-1,"player"); v["repeat"]=""

func _building_occupants(b: Dictionary, exclude_id: int = -1) -> int:
	# Slot reservation: count inside + en-route to this building.
	var n := 0
	for o in villagers:
		if not o["alive"] or o["id"]==exclude_id: continue
		if int(o.get("inside",-1))==b["id"]:
			n += 1
		elif int(o.get("target_id",-1))==b["id"] and o["task"] in ["cook","craft","train","heal","pray","disco","shop","sleep","eat","guard","herd","story","deposit"]:
			n += 1
	return n

func _slot_pos(b: Dictionary, slot: int) -> Vector2:
	# Courtyard work slot inside the footprint; worker stays visible.
	var d: Dictionary = BUILDINGS[b["type"]]
	var cols := maxi(1,int(d["w"]))
	var sx := slot % cols; var sy := (slot/cols) % maxi(1,int(d["h"]))
	return Vector2((b["tile"].x+sx)*TILE_W+TILE_W*0.5, (b["tile"].y+sy)*TILE_H+TILE_H*0.7)

func _assign_worker(v: Dictionary, b: Dictionary) -> void:
	if v["age"]<12:
		if v["tribe"]==0: _say(v["name"]+" is a child, cannot work")
		return
	if v["role"]=="chief":
		if v["tribe"]==0: _say("The chief cannot be assigned as a worker")
		return
	if v["role"]=="father" and b["type"]!="church":
		if v["tribe"]==0: _say("The Church Father only performs marriages")
		return
	if not b["built"]:
		if v["tribe"]==0: _say(BUILDINGS[b["type"]]["label"]+" is not built yet")
		return
	var is_home: bool = b["type"] in ["hut","chief_hut","low_chief"]
	# Capacity = min(rec80 worker cap, rec138 inside-slot cap);
	# home = PLAN 10; store deposit uses worker cap (inside cap 0).
	var cap: int = 10 if is_home else int(BUILDINGS[b["type"]]["worker"])
	if not is_home and b["type"]!="store":
		cap = mini(cap, INSIDE_CAP[b["type"]][clampi(int(b["level"]),1,3)-1])
	var n := _building_occupants(b, int(v["id"]))
	if n>=cap:
		if v["tribe"]==0: _say(BUILDINGS[b["type"]]["label"]+" is full ("+str(cap)+" slots)")
		return
	var slot := n
	var dest := _slot_pos(b, slot)
	if v["tribe"]==0:
		_say(v["name"]+" assigned to "+BUILDINGS[b["type"]]["label"])
	# Slot-0 is the designated worker/role; others are helpers.
	var slot0: bool = n==0
	match b["type"]:
		"kitchen":
			if slot0: v["role"]="cook"
			_set_task(v,"cook",dest,b["id"],"player")
		"church":
			if slot0: v["role"]="father"
			_set_task(v,"pray",dest,b["id"],"player")
		"sanctuary":
			if slot0: v["role"]="shaman"
			elif v["role"]=="villager": v["role"]="shaman_helper"
			_set_task(v,"heal",dest,b["id"],"player")
		"armoury":
			if slot0: v["role"]="armourer"
			_set_task(v,"craft",dest,b["id"],"player")
		"disco":
			if slot0: v["role"]="dj"
			_set_task(v,"disco",dest,b["id"],"player")
		"byre":
			if slot0: v["role"]="herdsman"
			_set_task(v,"herd",dest,b["id"],"player")
		"training": _set_task(v,"train",dest,b["id"],"player")
		"tower":
			if slot0: v["role"]="guard"
			_set_task(v,"guard",dest,b["id"],"player")
		"shop":
			if slot0: v["role"]="shopkeeper"
			_set_task(v,"shop",dest,b["id"],"player")
		"hut","chief_hut","low_chief":
			v["home_id"]=b["id"]; _set_task(v,"sleep",dest,b["id"],"player")
		"store": _set_task(v,"deposit",dest,b["id"],"player")
		"nursery": _set_task(v,"story",dest,b["id"],"player")
		_: _set_task(v,"move",dest,b["id"],"player")
	v["slot"] = slot
	v["repeat"] = ""

func _building_at(world: Vector2) -> int:
	for i in buildings.size():
		var b: Dictionary = buildings[i]
		var d: Dictionary = BUILDINGS[b["type"]]
		var r := Rect2(b["tile"].x*TILE_W, b["tile"].y*TILE_H, d["w"]*TILE_W, d["h"]*TILE_H)
		if r.has_point(world): return i
	return -1

func _breed_cooldown_seconds(tribe: int) -> float:
	return EnemyMod.breed_cooldown_seconds(tribe, int(LEVELS[level_idx].get("q", -1)), difficulty)

func _baby_magic(tribe: int) -> bool:
	# Baby magic obeys the fundamental breeding rules, same as
	# natural pairing: tribe cooldown (750 ticks), max 10 pregnant
	# pairs, married mother age 14-44, both spouses mood>=75, home
	# hut with at most 1 occupant inside. No bypass.
	if breed_cooldown[tribe] > 0.0: return false
	var pairs := 0
	for o in villagers:
		if o["alive"] and o["tribe"]==tribe and o["pregnant"]>0: pairs+=1
	if pairs >= 10: return false
	for v in villagers:
		if not v["alive"] or v["tribe"]!=tribe or v["gender"]!="F": continue
		if v["spouses"].is_empty() or v["pregnant"]>0: continue
		if v["age"]<14 or v["age"]>=45 or v["mood"]<75: continue
		var spouse := _villager_by_id(int(v["spouse"]))
		if spouse.is_empty() or not spouse["alive"] or spouse["mood"]<75: continue
		var hut := _home_for(v)
		if hut.is_empty(): continue
		if _building_occupants(hut, int(v["id"])) > 1: continue
		breed_cooldown[tribe] = _breed_cooldown_seconds(tribe)
		v["pregnant"] = 0.8
		if tribe==0: _say("Baby magic: "+v["name"]+" is pregnant")
		return true
	return false

func _cast_spell(tribe: int, spell: String, world: Vector2) -> void:
	var s: Dictionary = stocks[tribe]
	if spell=="baby magic":
		# Check breeding rules first: a refused spell costs nothing.
		if breed_cooldown[tribe] > 0.0:
			if tribe==0: _say("Baby magic: tribe must wait (breeding cooldown)")
			return
		if s["medicine"]<1:
			if tribe==0: _say("No jungle medicine")
			return
		if not _baby_magic(tribe):
			if tribe==0: _say("Baby magic failed: need married couple, mood 75+, hut space")
			return
		s["medicine"] -= 1
		var sh0 := {}
		for v in villagers:
			if v["tribe"]==tribe and v["role"]=="shaman" and v["alive"]: sh0=v
		if not sh0.is_empty(): _set_task(sh0,"spell",sh0["pos"])
		return
	if s["medicine"]<1:
		if tribe==0: _say("No jungle medicine")
		return
	s["medicine"] -= 1
	var shaman := {}
	for v in villagers:
		if v["tribe"]==tribe and v["role"]=="shaman" and v["alive"]: shaman=v
	if not shaman.is_empty():
		_set_task(shaman,"spell",shaman["pos"])
	match spell:
		"fire":
			var bi := _building_at(world)
			if bi>=0: buildings[bi]["fire"]=8.0
			for f in fields:
				if f["pos"].distance_to(world)<60: f["stage"]=0.0
		"crop curse":
			for f in fields:
				if f["pos"].distance_to(world)<90: f["cursed"]=true; f["stage"]=0.0
		"baby magic":
			pass  # handled above with full breeding rules
		"tree disease":
			for v in villagers:
				if v["alive"] and v["tribe"]!=tribe and v["pos"].distance_to(world)<40:
					v["disease"]="tree"; v["disease_t"]=0.0
		"heal":
			# Original healing spell (task 94): +10 HP, one target.
			var best := {}; var bd := 80.0
			for v in villagers:
				if v["alive"] and v["tribe"]==tribe and v["pos"].distance_to(world)<bd:
					bd = v["pos"].distance_to(world); best = v
			if not best.is_empty():
				best["hp"]=minf(best["max_hp"],best["hp"]+10)
		"defence":
			# Original defence spell (task 95): cure + protection
			# flag (immunity 120 ticks = 6s at 20 ticks/s) near point.
			for v in villagers:
				if v["alive"] and v["tribe"]==tribe and v["pos"].distance_to(world)<80:
					v["disease"]=""; v["disease_counter"]=0.0
					v["protect_until"]=sim_time+6.0
		"love potion":
			for v in villagers:
				if v["tribe"]==tribe and v["pos"].distance_to(world)<60:
					v["mood"]=99; _try_marry(v)  # love potion: mood 99 (original)
		"disease":
			for v in villagers:
				if v["alive"] and v["tribe"]!=tribe and v["pos"].distance_to(world)<70:
					v["disease"]=["red","cholera"][rng.randi()%2]; v["disease_t"]=0.0
	if tribe==0: _say("Spell cast: "+spell)

# ---------------------------------------------------------------- simulation
func _process(delta: float) -> void:
	if not in_game:
		queue_redraw()
		return
	_camera_process(delta)
	if paused or game_over != "":
		queue_redraw()
		return
	var dt := delta * game_speed
	sim_time += dt
	level_elapsed += dt
	_trigger_traps()
	_update_villagers(dt)
	_update_animals(dt)
	_update_projectiles(dt)
	_update_world(dt)
	for k in timers.keys():
		if k=="wave": continue  # wave timer ticks in _update_world only
		timers[k] -= dt
	if timers["ai"]<=0: timers["ai"]=2.0; _enemy_ai()
	if timers["event"]<=0: timers["event"]=6.0; _random_event()
	if timers["psych"]<=0: timers["psych"]=5.0; _psychology()
	if timers["spawn"]<=0: timers["spawn"]=10.0; _respawn_animals()
	if timers["fog"]<=0: timers["fog"]=0.7; _update_fog(); _refresh_minimap()
	if timers["hud"]<=0: timers["hud"]=0.4; _refresh_hud()
	_check_win_lose()
	queue_redraw()

func _camera_process(delta: float) -> void:
	var move := Vector2.ZERO
	var vp := get_viewport_rect().size
	var mouse := get_viewport().get_mouse_position()
	if menu_panel.visible: mouse = vp*0.5
	if mouse.x<12: move.x-=1
	if mouse.x>vp.x-12: move.x+=1
	if mouse.y<12: move.y-=1
	if mouse.y>vp.y-12: move.y+=1
	if Input.is_key_pressed(KEY_A): move.x-=1
	if Input.is_key_pressed(KEY_D): move.x+=1
	if Input.is_key_pressed(KEY_W): move.y-=1
	if Input.is_key_pressed(KEY_S): move.y+=1
	if move!=Vector2.ZERO:
		camera.position += move.normalized()*650.0*delta/camera.zoom.x
		_clamp_camera()

func _clamp_camera() -> void:
	# Clamp the whole viewport inside the map: no black void outside.
	var half := get_viewport_rect().size * 0.5 / camera.zoom.x
	var mw := map_w * TILE_W
	var mh := map_h * TILE_H
	camera.position.x = mw*0.5 if mw <= half.x*2 else clampf(camera.position.x, half.x, mw-half.x)
	camera.position.y = mh*0.5 if mh <= half.y*2 else clampf(camera.position.y, half.y, mh-half.y)

func _dir_of(to: Vector2) -> int:
	var sector := int(round(to.angle()/(PI/4.0)))
	return ((sector%8)+8)%8

func _building_block(pos: Vector2, dest: Vector2) -> Dictionary:
	# Building footprint blocks walking; entering only when the
	# destination itself is inside that building (door/work slot).
	for b in buildings:
		if b["hp"]<=0: continue
		var d: Dictionary = BUILDINGS[b["type"]]
		var r := Rect2(b["tile"].x*TILE_W+3, b["tile"].y*TILE_H+3,
			d["w"]*TILE_W-6, d["h"]*TILE_H-6)
		if r.has_point(pos) and not r.has_point(dest):
			return {"rect":r}
	return {}

func _direct_clear(pos: Vector2, dest: Vector2) -> bool:
	# Candidate building rects intersecting the segment bbox only
	# (checked once, not per sample — 900-villager scale).
	var bbox := Rect2(pos, Vector2.ZERO).expand(dest).grow(4.0)
	var rects: Array = []
	for b in buildings:
		if b["hp"] <= 0: continue
		var d: Dictionary = BUILDINGS[b["type"]]
		var r := Rect2(b["tile"].x * TILE_W + 3, b["tile"].y * TILE_H + 3,
			d["w"] * TILE_W - 6, d["h"] * TILE_H - 6)
		if r.intersects(bbox) and not r.has_point(dest):
			rects.append(r)
	var steps := maxi(1, int(pos.distance_to(dest) / 16.0))
	for i in range(1, steps):
		var q := pos.lerp(dest, float(i) / float(steps))
		var t := _world_to_tile(q)
		if _blocked_tile(t.x, t.y) and not bridges.has("%d,%d" % [t.x, t.y]):
			return false
		for r in rects:
			if r.has_point(q):
				return false
	return true

func _compute_path(v: Dictionary, dest: Vector2) -> void:
	# A* around terrain + building footprints. Destination inside a
	# building (door/work slot) is allowed into that footprint only.
	var start_t := _world_to_tile(v["pos"])
	var goal_t := _world_to_tile(dest)
	var bset := {}
	var allow := {}
	for b in buildings:
		if b["hp"] <= 0: continue
		var d: Dictionary = BUILDINGS[b["type"]]
		var inside_dest: bool = goal_t.x >= b["tile"].x and goal_t.y >= b["tile"].y \
			and goal_t.x < b["tile"].x + int(d["w"]) and goal_t.y < b["tile"].y + int(d["h"])
		for yy in range(b["tile"].y, b["tile"].y + int(d["h"])):
			for xx in range(b["tile"].x, b["tile"].x + int(d["w"])):
				if inside_dest: allow[xx + yy * map_w] = true
				else: bset[xx + yy * map_w] = true
	var bridges_ref := bridges
	var blocked := func(x: int, y: int) -> bool:
		if allow.has(x + y * map_w): return false
		if bset.has(x + y * map_w): return true
		if bridges_ref.has("%d,%d" % [x, y]): return false
		return _blocked_tile(x, y)
	var tiles: Array = Pathfinding.find_path(start_t, goal_t, map_w, map_h, blocked)
	var pts: Array = []
	for t in tiles:
		pts.append(_tile_center(t.x, t.y))
	if pts.is_empty() or pts[pts.size() - 1].distance_to(dest) > 6.0:
		pts.append(dest)
	v["path"] = pts
	v["path_i"] = 0
	v["path_dest"] = dest
	v["repath_cd"] = 0.8

func _move_towards(v: Dictionary, dest: Vector2, dt: float, speed: float = 42.0) -> bool:
	# fix-v13: A* waypoint following + repath when stuck, replacing
	# corner-steering/sliding that left villagers frozen on houses.
	var to: Vector2 = dest - v["pos"]
	if to.length() < 7.0:
		v["path"] = []
		return true
	v["repath_cd"] = maxf(0.0, float(v.get("repath_cd", 0.0)) - dt)
	var waypoint := dest
	var path_active: bool = v.has("path") and not (v["path"] as Array).is_empty() \
		and int(v.get("path_i", 0)) < (v["path"] as Array).size() \
		and (v.get("path_dest", Vector2(-9999, -9999)) as Vector2).distance_to(dest) <= 30.0
	if path_active or not _direct_clear(v["pos"], dest):
		var need_path: bool = not v.has("path") or (v["path"] as Array).is_empty() \
			or int(v.get("path_i", 0)) >= (v["path"] as Array).size() \
			or (v.get("path_dest", Vector2(-9999, -9999)) as Vector2).distance_to(dest) > 30.0
		if need_path and float(v.get("repath_cd", 0.0)) <= 0.0:
			_compute_path(v, dest)
		var path: Array = v.get("path", [])
		var pi: int = int(v.get("path_i", 0))
		while pi < path.size() and v["pos"].distance_to(path[pi]) < 9.0:
			pi += 1
		v["path_i"] = pi
		if pi < path.size():
			waypoint = path[pi]
	else:
		v["path"] = []
	var wto: Vector2 = waypoint - v["pos"]
	if wto.length() < 3.0:
		return v["pos"].distance_to(dest) < 9.0
	var step: Vector2 = wto.normalized() * speed * dt
	var np: Vector2 = v["pos"] + step
	# Never step into a building footprint unless dest is inside it.
	if not _building_block(np, dest).is_empty() and _building_block(v["pos"], dest).is_empty():
		var fixed := false
		for cand in [Vector2(np.x, v["pos"].y), Vector2(v["pos"].x, np.y),
				v["pos"] + Vector2(-step.y, step.x), v["pos"] + Vector2(step.y, -step.x)]:
			if _building_block(cand, dest).is_empty():
				np = cand; fixed = true; break
		if not fixed:
			np = v["pos"]
	# Stuck detection -> drop path, next frame repaths (A* again).
	var moved: float = np.distance_to(v["pos"])
	if moved < speed * dt * 0.25:
		v["stuck_t"] = float(v.get("stuck_t", 0.0)) + dt
		if Pathfinding.stuck(moved, float(v["stuck_t"])):
			v["stuck_t"] = 0.0
			v["path"] = []
			v["repath_cd"] = 0.0
	else:
		v["stuck_t"] = 0.0
	v["dir"] = _dir_of(wto)
	v["walk"] = float(v.get("walk", 0.0)) + moved
	v["pos"] = np
	return v["pos"].distance_to(dest) < 9.0

func _chief_near(v: Dictionary) -> bool:
	# Within +-4 tiles on both axes of own chief (88x64 px preserved).
	var chief := _villager_by_id(chief_id[v["tribe"]])
	if chief.is_empty(): return false
	var d: Vector2 = chief["pos"]-v["pos"]
	return absf(d.x) <= 4*TILE_W and absf(d.y) <= 4*TILE_H

func _task_skill_name(task: String) -> String:
	return VillagerAI.skill_name(task)

func _work_rate(v: Dictionary) -> float:
	return VillagerAI.work_rate(_skill(v, _task_skill_name(v["task"])), v["task"],
		v["tribe"] == 0 and _chief_near(v), _low_chief_near(v), v["pride"] > 0)

func _low_chief_near(v: Dictionary) -> bool:
	for o in villagers:
		if o["alive"] and o["tribe"]==v["tribe"] and o["role"]=="low_chief":
			var d: Vector2 = o["pos"]-v["pos"]
			if absf(d.x) <= 4*TILE_W and absf(d.y) <= 4*TILE_H:
				return true
	return false

func _age_hp_cap(age: float) -> float:
	return VillagerAI.age_hp_cap(age)

func _update_villagers(dt: float) -> void:
	var year_dt := dt/60.0
	for tribe in 3:
		breed_cooldown[tribe] = maxf(0.0, breed_cooldown[tribe]-dt)
	for v in villagers:
		if not v["alive"]: continue
		v["age"] += year_dt
		# Yearly max-HP change (rec97 + rand(5)-2, female step toward
		# 0) capped by rec98; age 100 cap 0 = death of old age.
		if int(v["age"]) > int(v.get("age_int",int(v["age"]))):
			v["age_int"] = int(v["age"])
			# PLAN 14: nursery graduate (turns adult, 12) goes to the
			# store and takes a preferred weapon; if none, waits there.
			if int(v["age"])==12 and not v.get("graduated",false):
				v["graduated"]=true
				if v["weapon"]=="" and _find_building(v["tribe"],"nursery")>=0:
					var store := _nearest_building(v["tribe"],"store",v["pos"])
					var nur := _nearest_building(v["tribe"],"nursery",v["pos"])
					var dest_b: Dictionary = store if not store.is_empty() else nur
					if not dest_b.is_empty():
						_set_task(v,"graduate",dest_b["pos"],dest_b["id"])
						if v["tribe"]==0: _say(v["name"]+" graduated from nursery")
			if not v.get("chief_child",false) or v["age"]>=12:
				var delta := -20
				for band in AGE_HP_DELTA:
					if int(v["age"])<=band[0]: delta = band[1]; break
				delta += rng.randi_range(0,4)-2
				if v["gender"]=="F":
					delta -= signi(delta)
				v["max_hp"] = clampf(v["max_hp"]+delta, 1.0, _age_hp_cap(v["age"]))
				v["hp"] = minf(v["hp"], v["max_hp"])
			if v["age"]>=100:
				v["hp"] = 0.0
		# Hunger/tired drain periods per task (rec50/rec52, 127=none;
		# fight 35/45, gather 65/90, idle 100/120, sleep/eat none).
		# Every new-system task drains too (fundamental rules).
		var dr: Vector2 = Needs.drain(v["task"], dt, v["tribe"])
		if dr.x > 0.0:
			v["hunger"] = maxf(0.0, v["hunger"] - dr.x)
			if v["hunger"] <= 0: v["hp"] -= dr.x
		if dr.y > 0.0:
			v["tired"] = maxf(0.0, v["tired"] - dr.y)
			if v["tired"] <= 0: v["hp"] -= dr.y
		# Mood every 32 ticks (1.6s): task mood (rec51) + building
		# bonus (rows21-23) -1 hunger<20 -1 tired<20 -3 homeless
		# when task mood negative +1 first two levels +1 enemy.
		var inside_b := _building_by_id(int(v.get("inside", -1)))
		var bbonus := 0.0
		if not inside_b.is_empty():
			bbonus = MOOD_BONUS[inside_b["type"]][clampi(int(inside_b["level"]), 1, 3) - 1]
		var qq0: int = int(LEVELS[level_idx]["q"])
		var mood_delta: float = Needs.mood_delta(v["task"], bbonus, v["hunger"], v["tired"],
			int(v.get("home_id", -1)) < 0 and v["age"] >= 12, qq0 >= 0 and qq0 < 2, v["tribe"] > 0)
		v["mood"] = clampf(v["mood"] + mood_delta*dt/1.6, 0, 99)
		v["cooldown"] = maxf(0.0, v["cooldown"]-dt)
		if v["pride"]>0: v["pride"]-=dt
		# Healthy regen +1 HP per 128 ticks (6.4s), not when diseased
		# or starving/exhausted.
		if v["disease"]=="" and v["hunger"]>0 and v["tired"]>0 and v["hp"]<v["max_hp"]:
			v["hp_regen_acc"] = float(v.get("hp_regen_acc",0.0))+dt
			if v["hp_regen_acc"]>=6.4:
				v["hp_regen_acc"]=0.0
				v["hp"]=minf(v["max_hp"],v["hp"]+1.0)
		_update_disease(v,dt)
		# Breeding (original a()): tribe cooldown 750 ticks (37.5s),
		# both spouses mood>=75, 60% success, max 10 pairs, hut with
		# at most 1 inside before the pair enters. PLAN: spouse only,
		# marriage age 14.
		if v["gender"]=="F" and v["spouses"].size()>0 and v["pregnant"]<=0 \
				and v["mood"]>=75 and v["age"]>=14 and v["age"]<45 \
				and breed_cooldown[v["tribe"]]<=0.0 and rng.randf()<dt*0.01:
			var spouse := _villager_by_id(int(v["spouse"]))
			var pairs := 0
			for o in villagers:
				if o["alive"] and o["tribe"]==v["tribe"] and o["pregnant"]>0: pairs+=1
			var hut := _home_for(v)
			var hut_inside := 99
			if not hut.is_empty(): hut_inside = _building_occupants(hut,int(v["id"]))
			var pop_gate := 999
			if v["tribe"]>0:
				var qq: int = int(LEVELS[level_idx].get("q",-1))
				if qq>=0 and qq<12:
					pop_gate = int((REC276 if difficulty==1 else REC275)[qq])
					if pop_gate<=0: pop_gate = 999
			if not spouse.is_empty() and spouse["alive"] and spouse["mood"]>=75 \
					and pairs<10 and hut_inside<=1 and _count_tribe(v["tribe"])<pop_gate:
				breed_cooldown[v["tribe"]] = _breed_cooldown_seconds(v["tribe"])
				if rng.randf()<0.6:
					v["pregnant"]=0.8
		if v["pregnant"]>0:
			v["pregnant"] -= year_dt
			if v["pregnant"]<=0: _birth(v)
		if v["hp"]<=0:
			_kill(v,"")
			continue
		# Original priority: player order first; own needs when idle/light.
		# Sleep/eat at <=20 (<=50 when mood<=5), disco at mood<=30.
		var decision: String = TaskPriority.decide(v["task"], bool(v.get("player_order", false)),
			v["hunger"], v["tired"], v["mood"], sim_time < float(v.get("eat_fail_until", 0.0)))
		if decision != "":
			if decision == "sleep":
				var hut := _home_for(v)
				if not hut.is_empty() and not BuildingsMod.can_enter(_building_occupants(hut,int(v["id"])), 10):
					hut = {}  # hut full (PLAN 10): sleep outside, retry later
				if v["task"]!="idle":
					v["prev_task"]=v["task"]; v["prev_pos"]=v["target_pos"]
					v["prev_target"]=v["target_id"]; v["prev_repeat"]=v["repeat"]
				if not hut.is_empty():
					_set_task(v,"sleep",_slot_pos(hut,_building_occupants(hut,int(v["id"]))),hut["id"])
				else:
					_set_task(v,"sleep",v["pos"])
			elif decision == "eat":
				var k := _nearest_building(v["tribe"],"kitchen",v["pos"])
				# Kitchen seat cap: inside capacity (5/7) incl. cooks;
				# when full, wait instead of stacking inside.
				var seats := 999
				if not k.is_empty():
					seats = INSIDE_CAP["kitchen"][clampi(int(k["level"]),1,3)-1]
				if not k.is_empty() and not BuildingsMod.can_enter(_building_occupants(k,int(v["id"])), seats):
					pass  # kitchen full, try again next tick
				else:
					if v["task"]!="idle":
						v["prev_task"]=v["task"]; v["prev_pos"]=v["target_pos"]
						v["prev_target"]=v["target_id"]; v["prev_repeat"]=v["repeat"]
					if not k.is_empty():
						_set_task(v,"eat",_slot_pos(k,_building_occupants(k,int(v["id"]))),k["id"])
					else:
						_set_task(v,"eat",v["pos"])
			elif decision == "disco":
				var d := _nearest_building(v["tribe"],"disco",v["pos"])
				if not d.is_empty() and _building_occupants(d,int(v["id"])) < \
						INSIDE_CAP["disco"][clampi(int(d["level"]),1,3)-1]:
					_set_task(v,"disco",d["pos"],d["id"])
			elif decision == "quit":
				# Original: mood<=5 and no disco -> quit work, go idle.
				if _nearest_building(v["tribe"],"disco",v["pos"]).is_empty():
					v["task"]="idle"; v["state"]="idle"; v["inside"]=-1
		_villager_task(v,dt)
	# Remove long-dead after burial handled in _kill; keep list stable for ids.
	villagers = villagers.filter(func(v): return v["alive"] or v.get("corpse",false))

func _villager_task(v: Dictionary, dt: float) -> void:
	if sim_time < float(v.get("held_until",0.0)):
		return  # held by net/pit trap: cannot move or work
	var task: String = v["task"]
	if task=="idle":
		# Zisan 29 Dec: unassigned player villagers stand still until
		# given a task. Needs (eat/sleep) and fleeing still interrupt
		# via the needs check / danger code. Enemy keeps its own jobs.
		if v["tribe"]!=0 and rng.randf()<dt*0.10:
			_idle_behaviour(v)
		return
	# Dynamic targets.
	if task in ["fight","hunt","slaughter","carry"]:
		var tgt := _villager_by_id(v["target_id"]) if task in ["fight","carry"] else _animal_by_id(v["target_id"])
		var b := _building_by_id(v["target_id"])
		if not tgt.is_empty() and tgt.get("alive",false):
			v["target_pos"] = tgt["pos"]
		elif task=="fight" and not b.is_empty() and b["hp"]>0:
			v["target_pos"] = b["pos"]
		elif task=="fight" and v["target_id"]==-1:
			pass  # wave attack: march to target_pos, fight on arrival
		else:
			v["task"]="idle"; return
	var dest: Vector2 = v["target_pos"]
	var arrive_dist := 24.0 if task in ["wood","stone","food","fish","meat","bones"] else 16.0
	if task in ["fight","hunt","slaughter"]:
		arrive_dist = _attack_range_px(v)
	if v["state"]=="go":
		# Stuck guard: blocked/sliding forever -> start work if close,
		# else sidestep. Never stand vibrating against a tree.
		# Measure movement over a 1s window (per-frame step is ~1.4px).
		v["stuck_check_t"] = float(v.get("stuck_check_t",0.0)) + dt
		if float(v["stuck_check_t"]) >= 1.0:
			var lp: Vector2 = v.get("check_pos", v["pos"])
			v["stuck_t"] = 1.3 if v["pos"].distance_to(lp) < 8.0 else 0.0
			v["check_pos"] = v["pos"]
			v["stuck_check_t"] = 0.0
		var stuck_close: bool = float(v.get("stuck_t",0.0)) > 1.2 and v["pos"].distance_to(dest) < 52.0 \
			and task in ["wood","stone","food","fish","meat","bones","build","repair","upgrade"]
		if float(v.get("stuck_t",0.0)) > 1.2 and not stuck_close:
			# Detour waypoint around whatever is blocking.
			v["stuck_t"]=0.0
			var perp := Vector2(-(dest-v["pos"]).y,(dest-v["pos"]).x).normalized()
			v["detour_dest"]=dest
			v["target_pos"]=v["pos"]+perp*70.0
			dest=v["target_pos"]
		if stuck_close or _move_towards(v,dest,dt) or v["pos"].distance_to(dest)<=arrive_dist:
			v["stuck_t"] = 0.0
			if v.has("detour_dest") and v["detour_dest"]!=null:
				v["target_pos"]=v["detour_dest"]; v["detour_dest"]=null
				return
			v["state"]="work"; v["timer"]=0.0
			# Enter building: worker/resident goes inside (original),
			# task icon still shows above the building.
			if task in ["cook","craft","train","heal","pray","disco","shop",
					"sleep","eat","guard","herd","story","deposit"]:
				var bb := _building_by_id(v["target_id"])
				if not bb.is_empty(): v["inside"]=bb["id"]
		return
	# Working.
	v["timer"] += dt*_work_rate(v)
	# Skill growth is per completed cycle at original chances
	# (gather 15%, building cycles by level) — see _skill_roll calls.
	var done := false
	match task:
		"move": done=true
		"wood","stone","food","fish","meat","bones":
			if v["timer"]>=2.2:
				# Cargo += gather skill + 2, cap 3; player x3/2 near chief.
				var amt := _skill(v,"labour") + 2
				if v["tribe"]==0 and _chief_near(v):
					amt = int(round(float(amt)*1.5))
				v["cargo"]=task; v["cargo_n"]=mini(3,amt)
				if task=="food":
					var gt3: Array = v.get("gather_tile",[-1,-1])
					if gt3.size()>=2 and int(gt3[0])>=0 and \
							tile_id[int(gt3[1])*map_w+int(gt3[0])]==175:
						v["cargo"]="fruit"  # berry -> fruit stock
				_deplete_node(v,task)
				_skill_roll(v,"labour",15.0,10)
				if task=="fish" and sim_time<fish_dead_until:
					v["cargo_n"]=0
					if v["tribe"]==0: _say("Fish are dead from cholera")
				_go_deposit(v)
		"deposit":
			var s: Dictionary = stocks[v["tribe"]]
			# One cargo -> one stock, no double counting.
			match v["cargo"]:
				"wood": s["wood"]+=v["cargo_n"]
				"stone": s["stone"]+=v["cargo_n"]
				"food": s["food"]+=v["cargo_n"]
				"fish": s["fish"]+=v["cargo_n"]
				"meat": s["meat"]+=v["cargo_n"]
				"bones": s["bones"]+=v["cargo_n"]
				"rice": s["rice"]+=v["cargo_n"]
				"milk": s["milk"]+=v["cargo_n"]
				"medicine": s["medicine"]+=v["cargo_n"]
				"vines": s["vines"]+=v["cargo_n"]
				"fruit": s["fruit"]+=v["cargo_n"]
				"leather": s["leather"]+=v["cargo_n"]
			v["cargo"]=""; v["cargo_n"]=0
			if v["repeat"] in ["wood","stone","food","fish","meat","bones"]:
				# Return to the same pile/node, not nearest; if node
				# depleted, find another of same kind or stop.
				var gt: Array = v.get("gather_tile",[-1,-1])
				var still := false
				if gt.size()>=2 and int(gt[0])>=0:
					var tid: int = tile_id[int(gt[1])*map_w+int(gt[0])]
					still = (v["repeat"]=="wood" and tid>=180 and tid<=231) or \
						(v["repeat"]=="stone" and ((tid>=63 and tid<=75) or (tid>=115 and tid<=127))) or \
						(v["repeat"]=="food" and (tid==175 or tid==176)) or \
						(v["repeat"]=="fish" and tid==177) or \
						(v["repeat"]=="meat" and tid==178) or \
						(v["repeat"]=="bones" and tid==179)
				if still:
					_set_task(v,v["repeat"],_adjacent_walkable(Vector2i(int(gt[0]),int(gt[1])),v["pos"]))
				else:
					var p := _find_resource(v["pos"],v["repeat"])
					if p.is_finite():
						_set_task(v,v["repeat"],_adjacent_walkable(_world_to_tile(p),v["pos"]))
						v["gather_pos"]=p
						var nt := _world_to_tile(p); v["gather_tile"]=[nt.x,nt.y]
					else:
						v["repeat"]=""; done=true
			elif v["repeat"]=="rice":
				_set_task(v,"rice",_nearest_field(v))
			else: done=true
		"rice":
			_rice_cycle(v,dt)
		"build":
			var b := _building_by_id(v["target_id"])
			if b.is_empty() or b["built"]: done=true
			else:
				b["progress"] += dt*0.05*_work_rate(v)
				if b["progress"]>=1.0:
					b["built"]=true; b["hp"]=b["max_hp"]; done=true
					if score_stats.size()>int(b["tribe"]):
						score_stats[int(b["tribe"])]["built"] = int(score_stats[int(b["tribe"])].get("built",0))+1
					if b["tribe"]==0:
						var need_role: String = {"kitchen":"cook","armoury":"armourer","disco":"dj","sanctuary":"shaman"}.get(b["type"],"")
						var has_role := false
						for o in villagers:
							if o["alive"] and o["tribe"]==0 and o["role"]==need_role: has_role=true
						_say(BUILDINGS[b["type"]]["label"]+" building is ready." + ((" We need a "+need_role+".") if need_role!="" and not has_role else ""))
		"upgrade":
			var b := _building_by_id(v["target_id"])
			if b.is_empty() or b["hp"]<=0 or not b.get("upgrading",false):
				done=true
			else:
				# Progressive payment: cost accrues with progress,
				# paid in whole units; no resources = work pauses.
				var dprog: float = dt*0.05*_work_rate(v)
				var cost: Array = BUILDINGS[b["type"]]["up"]
				var acc: Array = b.get("upgrade_acc",[0.0,0.0,0.0])
				var paid: Array = b.get("upgrade_paid",[0,0,0])
				var keys := ["wood","stone","bones"]
				var need := [0,0,0]
				for i in 3:
					need[i] = int(floor(float(acc[i]) + float(cost[i])*dprog))
				var can := true
				for i in 3:
					if stocks[v["tribe"]][keys[i]] < need[i]: can=false
				if can:
					for i in 3:
						acc[i] = float(acc[i]) + float(cost[i])*dprog - float(need[i])
						paid[i] = int(paid[i]) + need[i]
						stocks[v["tribe"]][keys[i]] -= need[i]
					b["upgrade_acc"]=acc; b["upgrade_paid"]=paid
					b["upgrade_blocked"]=false
					b["upgrade_progress"]=float(b.get("upgrade_progress",0.0))+dprog
					if float(b["upgrade_progress"])>=1.0:
						# Settle the last fractional units, then level up.
						var settle := [0,0,0]; var sok := true
						for i in 3:
							settle[i] = int(ceil(float(acc[i])-0.001))
							if stocks[v["tribe"]][keys[i]] < settle[i]: sok=false
						if sok:
							for i in 3:
								stocks[v["tribe"]][keys[i]] -= settle[i]
								paid[i] = int(paid[i]) + settle[i]
							b["upgrading"]=false; b["upgrade_progress"]=0.0
							b["upgrade_acc"]=[0.0,0.0,0.0]; b["upgrade_paid"]=[0,0,0]
							_upgrade_building(b)
							if b["tribe"]==0:
								_say("%s upgraded to level %d" % [BUILDINGS[b["type"]]["label"], int(b["level"])])
							done=true
						else:
							b["upgrade_progress"]=0.999
				else:
					if not b.get("upgrade_blocked",false):
						b["upgrade_blocked"]=true
						if v["tribe"]==0:
							_say("Upgrade paused: not enough wood/stone/bones")
		"repair":
			var b := _building_by_id(v["target_id"])
			if b.is_empty() or b["hp"]>=b["max_hp"]: done=true
			else:
				# Original repair cost = upgrade-row cost x
				# damage/(2*maxHP), paid progressively per HP.
				var gain: float = minf(b["max_hp"]-b["hp"], dt*4*_work_rate(v))
				var up: Array = BUILDINGS[b["type"]]["up"]
				var acc: Array = b.get("repair_acc",[0.0,0.0,0.0])
				var keys := ["wood","stone","bones"]
				var can := true
				for i in 3:
					acc[i] = float(acc[i]) + float(up[i])*gain/(2.0*b["max_hp"])
					if acc[i]>=1.0 and stocks[v["tribe"]][keys[i]]<1: can=false
				if can:
					for i in 3:
						while acc[i]>=1.0:
							acc[i]-=1.0; stocks[v["tribe"]][keys[i]]-=1
					b["repair_acc"]=acc
					b["hp"]+=gain
				else:
					b["repair_acc"]=acc
					if v["tribe"]==0: _say("No resources to repair "+BUILDINGS[b["type"]]["label"])
					done=true
		"bridge":
			if v["timer"]>=4.0:
				var t := _world_to_tile(v["target_pos"])
				bridges["%d,%d"%[t.x,t.y]]=true; done=true
				if v["tribe"]==0: _say("Bridge built")
		"trap":
			if v["timer"]>=3.0:
				var tkind: String = str(v.get("trap_kind","pit"))
				traps.append({"id":next_id,"pos":v["target_pos"],"tribe":v["tribe"],"animal":-1,"kind":tkind,"spent":false}); next_id+=1
				done=true
				if v["tribe"]==0: _say(tkind.capitalize()+" trap set")
		"cook":
			if v["timer"]>=3.0:
				v["timer"]=0.0
				# Slot-0 cook only (original); helpers assist in the
				# kitchen but do not each produce +1 cooked.
				var has_cook := false
				for o in villagers:
					if o["alive"] and o["tribe"]==v["tribe"] and o["role"]=="cook":
						has_cook=true; break
				if v["role"]=="cook" or not has_cook:
					_cook_once(v)
					var kb := _building_by_id(v["target_id"])
					var klvl := int(kb["level"]) if not kb.is_empty() else 1
					_skill_roll(v,"cook",5.0 if klvl<=1 else 7.0,6 if klvl<=1 else 10)
		"eat":
			if v["timer"]>=2.5:
				var s: Dictionary = stocks[v["tribe"]]
				var ate := true
				if s["cooked"]>0: s["cooked"]-=1; v["hunger"]=95
				elif s["food"]>0: s["food"]-=1; v["hunger"]=75
				elif s["fruit"]>0: s["fruit"]-=1; v["hunger"]=70
				else: ate = false
				if ate:
					v["mood"]=clampf(v["mood"]+5,0,99)
				else:
					# No food: no mood bonus, and do not loop straight
					# back into eating every tick.
					v["mood"]=clampf(v["mood"]-5,0,99)
					v["eat_fail_until"]=sim_time+20.0
					if v["tribe"]==0: _say("No food for "+v["name"]+"!")
				done=true
		"sleep":
			v["tired"]=minf(99,v["tired"]+dt*14)
			v["mood"]=clampf(v["mood"]+dt*2,0,99)
			if v["tired"]>=98: done=true
		"disco":
			# DJ skill: occupants gain mood and tired +(djSkill+2)/2 per cycle.
			var dj := 0
			for o in villagers:
				if o["alive"] and o["role"]=="dj" and o["tribe"]==v["tribe"]:
					dj = _skill(o,"dj"); break
			v["mood"]=clampf(v["mood"]+dt*(5.0+float(dj+2)/2.0),0,99)
			v["tired"]=minf(99.0, v["tired"]+dt*float(dj+2)/4.0)
			# Shop alcohol is drunk at the disco: mood up, tired down.
			if not v.get("disco_drank",false) and stocks[v["tribe"]]["alcohol"]>0:
				v["disco_drank"]=true
				stocks[v["tribe"]]["alcohol"]-=1
				v["mood"]=clampf(v["mood"]+10,0,99)
				v["tired"]=maxf(0.0,v["tired"]-10)
			if v["timer"]>=6.0:
				v["disco_drank"]=false; done=true
				if v["role"]=="dj":
					var db := _building_by_id(v["target_id"])
					var dlvl := int(db["level"]) if not db.is_empty() else 1
					_skill_roll(v,"dj",15.0 if dlvl<=1 else 20.0,6 if dlvl<=1 else 10)
		"shop":
			v["mood"]=clampf(v["mood"]+dt*8,0,99)
			if v["timer"]>=4.0:
				if v["role"]=="shopkeeper":
					var s: Dictionary = stocks[v["tribe"]]
					if s["fruit"]>0: s["fruit"]-=1; s["alcohol"]+=1
				done=true
		"bath":
			v["mood"]=clampf(v["mood"]+dt*6,0,99)
			if v["timer"]>=4.0: done=true
		"pray":
			v["mood"]=clampf(v["mood"]+dt*7,0,99)
			# Prayer may cure own disease only with a Father present.
			if v["disease"]!="" and rng.randf()<dt*0.02:
				for o in villagers:
					if o["alive"] and o["tribe"]==v["tribe"] and o["role"]=="father":
						v["disease"]=""; v["disease_counter"]=0.0; break
			if v["timer"]>=5.0 and v["role"]!="father": done=true
		"wedding","funeral":
			v["mood"]=clampf(v["mood"]+dt*4,0,99)
			if v["timer"]>=6.0: done=true
		"bury":
			if v["timer"]>=4.0:
				graves.append({"pos":v["target_pos"],"name":str(v.get("bury_name",""))})
				done=true
		"train":
			if v["timer"]>=4.0:
				v["timer"]=0.0
				if v["weapon"]=="":
					_take_weapon(v)  # no weapon = no training (original)
				else:
					# Original: training gain 100% +1/cycle, cap by level.
					var tb := _building_by_id(v["target_id"])
					var cap := 7 if (not tb.is_empty() and int(tb["level"])>=2) else 5
					var sname := "scout" if v["role"]=="scout" else \
						"throwing" if v["weapon"] in THROWING else "melee"
					var scap := (10 if cap>=7 else 5) if sname=="scout" else cap
					if _skill(v,sname)>=scap:
						done=true
						if v["tribe"]==0: _say(v["name"]+" finished training ("+sname+" "+str(scap)+")")
					else:
						_set_skill(v,sname,_skill(v,sname)+1)
						if sname!="scout": v["max_hp"]+= 10.0 if cap>=7 else 5.0
		"craft":
			if v["timer"]>=5.0:
				v["timer"]=0.0
				var has_armourer := false
				for o in villagers:
					if o["alive"] and o["tribe"]==v["tribe"] and o["role"]=="armourer":
						has_armourer=true; break
				if v["role"]!="armourer" and has_armourer:
					pass  # helper assists, slot-0 armourer produces
				else:
					var b := _building_by_id(v["target_id"])
					var wname: String = b["craft"] if not b.is_empty() else "spear"
					if not b.is_empty() and wname not in _armoury_menu(int(b["level"])):
						wname = "club"; b["craft"] = "club"
					var cost: Array = WEAPONS[wname]["cost"]
					if _pay(v["tribe"],cost):
						var s: Dictionary = stocks[v["tribe"]]
						s["weapons"][wname]=int(s["weapons"].get(wname,0))+1
					var alvl := int(b["level"]) if not b.is_empty() else 1
					_skill_roll(v,"armourer",[30.0,40.0,50.0][clampi(alvl,1,3)-1],[5,7,10][clampi(alvl,1,3)-1])
		"guard":
			_guard_scan(v)
			if v["timer"]>=8.0: v["timer"]=0.0; v["state"]="go"
		"scout":
			if v["timer"]>=1.0:
				v["timer"]=0.0; v["state"]="go"
				v["target_pos"]=_village_center(v["tribe"])+Vector2(rng.randf_range(-260,260),rng.randf_range(-180,180))
			_guard_scan(v)
		"herd":
			_herd_cycle(v,dt)
		"milk":
			if v["timer"]>=2.5:
				v["cargo"]="milk"
				v["cargo_n"]=Gathering.cargo_amount(_skill(v,"labour"), v["tribe"]==0 and _chief_near(v))
				_go_deposit(v)
		"heal":
			_shaman_cycle(v,dt)
		"medicine":
			if v["timer"]>=3.0:
				v["cargo"]="medicine"
				v["cargo_n"]=mini(3,_skill(v,"shaman")+2)
				_deplete_node(v,"food")
				_go_deposit(v)
				v["repeat"]=""
		"spell":
			if v["timer"]>=2.0: done=true
		"story":
			if v["timer"]>=6.0: done=true
		"quarrel":
			if v["timer"]>=4.0:
				v["mood"]=clampf(v["mood"]-8,0,99); done=true
		"steal":
			if v["timer"]>=2.0:
				# Stolen food comes out of the store stock, not thin air.
				var s: Dictionary = stocks[v["tribe"]]
				if s["food"]>0:
					s["food"]-=1; v["hunger"]=minf(99,v["hunger"]+25)
				elif s["cooked"]>0:
					s["cooked"]-=1; v["hunger"]=minf(99,v["hunger"]+35)
				done=true
		"graduate":
			if v["timer"]>=1.5:
				v["timer"]=0.0
				if v["weapon"]!="":
					done=true
				else:
					var pref: Array = ["tomahawk","bow","spear","bone mace","stone axe","bamboo spear","club","sling","stone","bone knife","torch"] \
						if _skill(v,"throwing")>=_skill(v,"melee") else \
						["bone mace","stone axe","club","bone knife","spear","tomahawk","bamboo spear","torch","bow","sling","stone"]
					var got := false
					for wname in pref:
						if int(stocks[v["tribe"]]["weapons"].get(wname,0))>0:
							stocks[v["tribe"]]["weapons"][wname]-=1
							v["weapon"]=wname; got=true; break
					if got:
						if v["tribe"]==0: _say(v["name"]+" took a "+v["weapon"]+" from the store")
						done=true
					# else: sit at the store waiting for a weapon (PLAN 14)
		"cage","release":
			if v["timer"]>=2.0:
				var tr := {}
				for t2 in traps:
					if int(t2.get("id",-1))==v["target_id"]: tr=t2; break
				if not tr.is_empty():
					if task=="cage" and int(tr["animal"])>=0:
						var a := _animal_by_id(int(tr["animal"]))
						if not a.is_empty():
							a["caged"]=true
							a["pos"]=tr["pos"]+Vector2(30,20)
							tr["animal"]=-2
							_say("Tiger caged in the village — children watch it")
					elif task=="release" and int(tr["animal"])==-2:
						for a in animals:
							if a["caged"]:
								a["caged"]=false
								a["target"]=_village_center(1)
								_say("Tiger released toward the enemy!")
								break
						tr["animal"]=-1
				done=true
		"carry":
			var child := _villager_by_id(v["target_id"])
			if not child.is_empty() and child["alive"]:
				child["tribe"]=v["tribe"]; child["family"]=v["family"]
				child["pos"]=v["pos"]+Vector2(12,4); child["task"]="idle"
				if v["tribe"]==0: _say(child["name"]+" joined your tribe")
			done=true
		"raid_crop":
			for f in fields:
				if f["tribe"]==0 and f["pos"].distance_to(v["pos"])<70:
					f["stage"]=0.0
			_say("Enemy burned your rice fields!")
			done=true
		"steal_cattle":
			var a := _animal_by_id(v["target_id"])
			if not a.is_empty() and a["alive"]:
				a["tribe"]=v["tribe"]; a["target"]=_village_center(v["tribe"])
				_say("Enemy stole livestock!")
			done=true
		"spell_cast":
			_cast_spell(v["tribe"], str(v.get("spell_name","fire")), v["target_pos"])
			done=true
		"fight","hunt","slaughter":
			_combat(v,dt)
		_:
			if v["timer"]>=3.0: done=true
	if done:
		v["inside"]=-1; v["slot"]=-1
		if task in ["eat","sleep"] and str(v.get("prev_task",""))!="":
			var pt: String = v["prev_task"]; var pp: Vector2 = v["prev_pos"]
			var ptid: int = int(v["prev_target"]); var prep: String = v["prev_repeat"]
			v["prev_task"]=""
			_set_task(v,pt,pp,ptid)
			v["repeat"]=prep
		else:
			v["task"]="idle"; v["state"]="idle"; v["timer"]=0.0; v["player_order"]=false

func _go_deposit(v: Dictionary) -> void:
	var store := _nearest_building(v["tribe"],"store",v["pos"])
	if store.is_empty():
		if v["tribe"]==0: _say("No store built — cargo held, build a Store to deposit")
		v["task"]="idle"; v["state"]="idle"; v["player_order"]=false
		return
	var slot := _building_occupants(store,int(v["id"]))
	_set_task(v,"deposit",_slot_pos(store,slot),store["id"])
	v["slot"]=slot

func _deplete_node(v: Dictionary, task: String) -> void:
	# Wood/stone: each cycle visibly wears the tree/rock; after 4
	# cycles it falls/is quarried out (grass), loop finds the next.
	if task in ["wood","stone"]:
		var gt0: Array = v.get("gather_tile",[-1,-1])
		if gt0.size()>=2 and int(gt0[0])>=0:
			var key0 := "%d,%d" % [int(gt0[0]),int(gt0[1])]
			var wear := int(nodes.get(key0,{}).get("wear",0)) + 1
			if Gathering.tree_falls(wear):
				tile_id[int(gt0[1])*map_w+int(gt0[0])] = _variant(0,int(gt0[0]),int(gt0[1]))
				nodes.erase(key0)
			else:
				nodes[key0] = {"type":0,"amount":99,"x":int(gt0[0]),"y":int(gt0[1]),"wear":wear}
		return
	var gt: Array = v.get("gather_tile",[-1,-1])
	if gt.size()<2 or int(gt[0])<0:
		var t := _world_to_tile(v["gather_pos"])
		gt = [t.x,t.y]
	var key := "%d,%d" % [int(gt[0]),int(gt[1])]
	if nodes.has(key):
		nodes[key]["amount"] = int(nodes[key]["amount"]) - 1
		if int(nodes[key]["amount"])<=0:
			var gx := int(gt[0]); var gy := int(gt[1])
			tile_id[gy*map_w+gx] = _variant(0,gx,gy)
			nodes.erase(key)

func _rice_cycle(v: Dictionary, dt: float) -> void:
	# Whole cycle himself: jungle seed -> plant -> wait ripe -> harvest -> deposit -> again.
	var phase: String = v.get("rice_phase","seed")
	if phase=="seed":
		if v["timer"]>=3.0:
			v["rice_phase"]="plant"; v["timer"]=0.0
			_set_task(v,"rice",_nearest_field(v))
	elif phase=="plant":
		if v["timer"]>=3.0:
			var fp: Vector2 = v["pos"]+Vector2(20,0)
			var ft := _world_to_tile(fp)
			var ok := not _is_water(ft.x,ft.y)
			for f in fields:
				if f["pos"].distance_to(fp)<44.0: ok=false
			if ok:
				fields.append({"pos":fp,"stage":0.05,"tribe":v["tribe"],"cursed":false})
			v["rice_phase"]="wait"; v["timer"]=0.0
	elif phase=="wait":
		var f := _ripe_field(v)
		if not f.is_empty():
			v["rice_phase"]="harvest"
			_set_task(v,"rice",f["pos"])
		elif v["timer"]>8.0:
			v["timer"]=0.0; v["state"]="go"
			v["target_pos"]=v["pos"]+Vector2(rng.randf_range(-60,60),rng.randf_range(-40,40))
	elif phase=="harvest":
		if v["timer"]>=3.0:
			var f := _ripe_field(v)
			if not f.is_empty(): f["stage"]=0.05; f["cursed"]=false
			v["cargo"]="rice"
			v["cargo_n"] = Gathering.cargo_amount(_skill(v, "labour"),
				v["tribe"] == 0 and _chief_near(v))
			v["rice_phase"]="seed"
			_go_deposit(v)

func _ripe_field(v: Dictionary) -> Dictionary:
	for f in fields:
		if f["tribe"]==v["tribe"] and f["stage"]>=1.0 and not f["cursed"]:
			return f
	return {}

func _cook_once(v: Dictionary) -> void:
	# Original task 54: exactly +1 cooked per cycle, total.
	var b := _building_by_id(v["target_id"])
	var recipe: int = int(b["recipe"]) if not b.is_empty() else 0
	var s: Dictionary = stocks[v["tribe"]]
	var cooked := false
	match recipe:
		0:
			if s["rice"]>0: s["rice"]-=1; cooked=true
			elif s["food"]>=2: s["food"]-=2; cooked=true
			elif s["milk"]>0: s["milk"]-=1; cooked=true
		1:
			if s["rice"]>0 and s["meat"]>0: s["rice"]-=1; s["meat"]-=1; cooked=true
		2:
			if s["rice"]>0 and s["fish"]>0: s["rice"]-=1; s["fish"]-=1; cooked=true
		3:
			if s["fruit"]>0: s["fruit"]-=1; cooked=true
			elif s["food"]>0: s["food"]-=1; cooked=true
	if cooked:
		s["cooked"] += 1
		_set_skill(v,"cook",mini(10,_skill(v,"cook")+(1 if rng.randf()<0.02 else 0)))

func _take_weapon(v: Dictionary) -> void:
	# Weapons are taken from the store stock at the store, not
	# teleported into the hand from anywhere (original 44-49).
	var store0 := _nearest_building(v["tribe"],"store",v["pos"])
	if not store0.is_empty() and v["pos"].distance_to(store0["pos"])>90.0:
		_set_task(v,"move",store0["pos"],store0["id"])
		return
	var s: Dictionary = stocks[v["tribe"]]
	if int(s["weapons"].get("shield",0))>0 and not v["shield"]:
		s["weapons"]["shield"]-=1; v["shield"]=true
	for wname in ["tomahawk","bow","spear","bone mace","stone axe","bamboo spear","club","sling","stone","bone knife","torch"]:
		if int(s["weapons"].get(wname,0))>0:
			if v["weapon"]!="":
				s["weapons"][v["weapon"]]=int(s["weapons"].get(v["weapon"],0))+1
			s["weapons"][wname]-=1; v["weapon"]=wname; return
	var store := _nearest_building(v["tribe"],"store",v["pos"])
	if not store.is_empty(): _set_task(v,"move",store["pos"],store["id"])

func _guard_scan(v: Dictionary) -> void:
	# Guard in tower throws from inside (original 92/93/106), never
	# climbs down to melee. Scout/guard on ground may fight.
	var in_tower := false
	if int(v.get("inside",-1))>=0:
		var bb := _building_by_id(int(v["inside"]))
		in_tower = not bb.is_empty() and bb["type"]=="tower"
	for o in villagers:
		if o["alive"] and o["tribe"]!=v["tribe"] and o["pos"].distance_to(v["pos"])<150:
			if o["role"]=="scout" and _skill(o,"scout")>3 and o["pos"].distance_to(v["pos"])>70:
				continue  # scout >3 hides (original)
			_drum(v["tribe"], o["pos"])
			if in_tower:
				if v["weapon"] in THROWING and v["cooldown"]<=0:
					v["cooldown"]=1.4
					_launch_projectile(v,o["pos"],o["id"],"villager")
			else:
				_set_task(v,"fight",o["pos"],o["id"])
			return
	for a in animals:
		if a["alive"] and a["kind"] in ["tiger","saber"] and a["pos"].distance_to(v["pos"])<130:
			_drum(v["tribe"], a["pos"])
			if in_tower:
				if v["weapon"] in THROWING and v["cooldown"]<=0:
					v["cooldown"]=1.4
					_launch_projectile(v,a["pos"],a["id"],"animal")
			else:
				_set_task(v,"hunt",a["pos"],a["id"])
			return

func _drum(tribe: int, pos: Vector2) -> void:
	# Drum alarm (PLAN): 20s cooldown on the effect itself, armed
	# adults within earshot gather, others nearby flee home.
	if tribe==0:
		if sim_time-last_drum_time <= 20.0: return
		last_drum_time = sim_time
		_say("Enemy sighted! Drum!")
	for v in villagers:
		if v["tribe"]!=tribe or not v["alive"]: continue
		if v["pos"].distance_to(pos) > 650.0: continue
		if v["age"]>=14 and (v["weapon"]!="" or v["role"] in ["guard","scout"]):
			if v["task"] not in ["fight","hunt"]:
				_set_task(v,"move",pos+Vector2(rng.randf_range(-40,40),rng.randf_range(-25,25)))
		elif v["pos"].distance_to(pos) < 170 and v["task"] not in ["flee","sleep"]:
			var hut := _home_for(v)
			_set_task(v,"flee",hut["pos"] if not hut.is_empty() else _village_center(tribe))

func _herd_cycle(v: Dictionary, dt: float) -> void:
	var day := _day_fraction()
	var byre := _nearest_building(v["tribe"],"byre",v["pos"])
	var dest: Vector2 = byre["pos"] if not byre.is_empty() else _village_center(v["tribe"])
	if day>0.08 and day<0.58:
		dest += Vector2(150,80)  # morning grazing field
	for a in animals:
		if a["alive"] and a["tribe"]==v["tribe"] and a["kind"] in ["cow","buffalo","goat"]:
			a["target"] = dest+Vector2(rng.randf_range(-70,70),rng.randf_range(-45,45))
			if a["kind"] in ["cow","buffalo","goat"] and a["milk"]>=1.0 and v["timer"]>5.0:
				a["milk"]=0.0
				_set_task(v,"milk",a["pos"],a["id"])
				return
	if v["timer"]>=6.0:
		v["timer"]=0.0; v["state"]="go"; v["target_pos"]=dest

func _shaman_cycle(v: Dictionary, dt: float) -> void:
	# Walks village treating; assistant fetches medicine; baby magic for childless.
	for o in villagers:
		if o["alive"] and o["tribe"]==v["tribe"] and (o["disease"]!="" or o["hp"]<o["max_hp"]*0.6):
			if o["pos"].distance_to(v["pos"])>24:
				v["state"]="go"; v["target_pos"]=o["pos"]; v["timer"]=0.0
			elif v["timer"]>=float(46-3*_skill(v,"shaman"))/20.0:
				# Original passive sanctuary heal: +2 HP per
				# (46-3*skill) ticks; disease cure is defence spell.
				v["timer"]=0.0; o["hp"]=minf(o["max_hp"],o["hp"]+2)
			return
	if v["timer"]>=8.0:
		v["timer"]=0.0
		# Shaman baby magic: same breeding rules, no bypass.
		if rng.randf()<0.4:
			_baby_magic(v["tribe"])
		v["state"]="go"
		v["target_pos"]=_village_center(v["tribe"])+Vector2(rng.randf_range(-160,160),rng.randf_range(-100,100))
	for o in villagers:
		if o["tribe"]==v["tribe"] and o["role"]=="shaman_helper" and o["task"]=="idle":
			var mp := _find_resource(o["pos"],"food")
			if mp.is_finite():
				_set_task(o,"medicine",mp)
				o["gather_pos"]=mp
				var mt := _world_to_tile(mp); o["gather_tile"]=[mt.x,mt.y]

func _nearest_enemy(v: Dictionary) -> Dictionary:
	var best := {}; var bd := 70.0
	for o in villagers:
		if o["alive"] and o["tribe"]!=v["tribe"] and o["pos"].distance_to(v["pos"])<bd:
			bd=o["pos"].distance_to(v["pos"]); best=o
	return best

func _attack_range_px(v: Dictionary) -> float:
	# Original range clamp(3+melee/2,3,7) tiles; px preserved at 4x map
	# (3-7 tiles = 66-154px, matching old weapon ranges). Bow +2 tiles
	# invented (PLAN weapon, no original value).
	if v["weapon"] in THROWING:
		return Combat.attack_range_tiles(_skill(v, "melee"), v["weapon"]) * TILE_W
	return 20.0

func _launch_projectile(v: Dictionary, target_pos: Vector2, target_id: int, target_kind: String) -> void:
	var dist: float = v["pos"].distance_to(target_pos)
	var g := float(PROJ_GRAVITY.get(v["weapon"],30))
	# Flight ticks = distance>g ? distance/g : 1 (original), 20 ticks/s.
	var flight := Combat.flight_time(dist)  # visible arc, original-style throw
	v["throw_t"] = 0.38  # thrower wind-up/release pose
	# Lead a moving target by velocity x flight.
	var lead := target_pos
	var tgt := _villager_by_id(target_id) if target_kind=="villager" else _animal_by_id(target_id) if target_kind=="animal" else {}
	if not tgt.is_empty() and tgt.has("target_pos") and tgt.get("state","")=="go":
		var vel: Vector2 = (tgt["target_pos"]-tgt["pos"])
		if vel.length()>1.0:
			lead = target_pos + vel.normalized()*42.0*flight
	projectiles.append({"pos":v["pos"]+Vector2(0,-18),"from":v["pos"]+Vector2(0,-18),
		"to":lead+Vector2(0,-10),"t":0.0,"flight":flight,"attacker":v["id"],
		"weapon":v["weapon"],"tribe":v["tribe"],"gravity":g,
		"target_id":target_id,"target_kind":target_kind})

func _update_projectiles(dt: float) -> void:
	for pr in projectiles.duplicate():
		pr["t"] = float(pr["t"]) + dt
		var f: float = clampf(float(pr["t"])/float(pr["flight"]),0.0,1.0)
		var base: Vector2 = pr["from"].lerp(pr["to"],f)
		var height := Combat.arc_height(float(pr["gravity"]), f)
		pr["pos"] = base - Vector2(0,height)
		if f>=1.0:
			projectiles.erase(pr)
			_projectile_impact(pr)
	for hf in hit_flashes.duplicate():
		hf["t"] = float(hf["t"]) + dt
		if float(hf["t"])>0.30: hit_flashes.erase(hf)
	for dn in damage_numbers.duplicate():
		dn["t"] = float(dn["t"]) + dt
		dn["pos"] = dn["pos"] + Vector2(0,-22*dt)
		if float(dn["t"])>1.1: damage_numbers.erase(dn)

func _add_damage_number(pos: Vector2, amount: float) -> void:
	if amount>=1.0:
		damage_numbers.append({"pos":pos+Vector2(0,-34),"text":"-"+str(int(round(amount))),"amount":amount,"t":0.0})

func _resolve_damage(attacker: Dictionary, target: Dictionary, raw: float, is_building: bool, dist_px: float) -> float:
	return Combat.resolve(raw, attacker["tribe"] == 0 and _chief_near(attacker),
		is_building, int(target.get("inside", -1)) >= 0, dist_px, bool(target.get("shield", false)))

func _apply_hit(attacker: Dictionary, target: Dictionary, dmg: float, is_animal: bool) -> void:
	if dmg<=0.0: return
	target["hp"] = float(target["hp"]) - dmg
	_add_hit_flash(target["pos"])
	_add_damage_number(target["pos"], dmg)
	if target["hp"]<=0:
		if is_animal: _kill_animal(target, attacker)
		else: _kill(target, attacker["name"], int(attacker["id"]))
	elif not is_animal and target["age"]>=12 and target["task"] in ["idle","move"]:
		# Counter-attack (original order 4).
		_set_task(target,"fight",attacker["pos"],attacker["id"])

func _projectile_impact(pr: Dictionary) -> void:
	var attacker := _villager_by_id(int(pr["attacker"]))
	if attacker.is_empty(): return
	var land: Vector2 = pr["to"]+Vector2(0,10)
	# Impact resolved at landing tile: nearest entity there can be hit,
	# a target that changed direction can be missed.
	var best := {}; var bd := 26.0; var is_animal := false
	for o in villagers:
		if o["alive"] and o["tribe"]!=attacker["tribe"] and o["pos"].distance_to(land)<bd:
			bd=o["pos"].distance_to(land); best=o; is_animal=false
	for a in animals:
		if a["alive"] and a["pos"].distance_to(land)<bd:
			bd=a["pos"].distance_to(land); best=a; is_animal=true
	if best.is_empty():
		# Building at landing tile?
		var bi := _building_at(land)
		if bi>=0 and buildings[bi]["tribe"]!=attacker["tribe"] and buildings[bi]["tribe"]>=0:
			var b: Dictionary = buildings[bi]
			var rawb := float(_skill(attacker,"throwing")/3 + int(WEAPON_BONUS.get(pr["weapon"],0)))
			var dmgb := _resolve_damage(attacker,b,rawb,true,attacker["pos"].distance_to(land))
			if dmgb>0:
				b["hp"]-=dmgb; _add_hit_flash(b["pos"]); _add_damage_number(b["pos"],dmgb)
				if b["hp"]<=0: _destroy_building(b,attacker)
		return
	# (throwing/3 + rec102[weapon]) x (rand(11-defence)+defence)/10
	# (original field1616 = throwing skill), defence 9 stationary.
	var defence := 9
	if best.has("state") and best["state"]=="go": defence = 5
	var raw := Combat.throw_raw(_skill(attacker, "throwing"),
		int(WEAPON_BONUS.get(pr["weapon"], 0)), rng.randi_range(defence, 10))
	var dmg := _resolve_damage(attacker,best,raw,false,attacker["pos"].distance_to(land))
	_apply_hit(attacker,best,dmg,is_animal)

func _combat(v: Dictionary, dt: float) -> void:
	if v["cooldown"]>0: return
	var tgt := _villager_by_id(v["target_id"]) if v["task"]=="fight" else _animal_by_id(v["target_id"])
	var b := _building_by_id(v["target_id"])
	if tgt.is_empty() or not tgt.get("alive",false):
		if v["task"]=="fight" and b.is_empty():
			var near := _nearest_enemy(v)
			if not near.is_empty():
				tgt = near
			else:
				for bb in buildings:
					if bb["tribe"]!=v["tribe"] and bb["tribe"]>=0 and bb["hp"]>0 and bb["pos"].distance_to(v["pos"])<70:
						b = bb; break
	if not tgt.is_empty() and tgt.get("alive",false):
		var dist: float = v["pos"].distance_to(tgt["pos"])
		if v["weapon"] in THROWING and dist>26.0 and dist<=_attack_range_px(v):
			v["cooldown"]=1.4
			_launch_projectile(v,tgt["pos"],tgt["id"],"villager" if v["task"]=="fight" else "animal")
			return
		if dist>30.0:
			v["state"]="go"; return
		v["cooldown"]=1.1
		v["thrust_t"]=0.28; v["thrust_dir"]=(tgt["pos"]-v["pos"]).normalized()
		# Melee/other path: rec124[melee] + rec102[weapon].
		var raw := Combat.melee_raw(_skill(v, "melee"), int(WEAPON_BONUS.get(v["weapon"], 0)))
		var dmg := _resolve_damage(v,tgt,raw,false,dist)
		_apply_hit(v,tgt,dmg,v["task"]!="fight")
		return
	if not b.is_empty() and b["hp"]>0:
		var distb: float = v["pos"].distance_to(b["pos"])
		if v["weapon"] in THROWING and distb>40.0 and distb<=_attack_range_px(v):
			v["cooldown"]=1.4
			_launch_projectile(v,b["pos"],b["id"],"building")
			return
		v["cooldown"]=1.1
		var rawb := Combat.melee_raw(_skill(v, "melee"), int(WEAPON_BONUS.get(v["weapon"], 0)))
		var dmgb := _resolve_damage(v,b,rawb,true,distb)
		if dmgb>0:
			b["hp"]-=dmgb; _add_hit_flash(b["pos"]); _add_damage_number(b["pos"],dmgb)
			if b["hp"]<=0: _destroy_building(b,v)

func _destroy_building(b: Dictionary, attacker: Dictionary) -> void:
	# Capture deterministic, only level 4 design + zamindari bases.
	var capturable: bool = b["type"]=="low_chief" or \
		(level_idx==3 and b["type"] in ["chief_hut","low_chief","hut","store"])
	if capturable and int(attacker.get("tribe",-1))>=0 and b["tribe"]!=attacker["tribe"]:
		b["tribe"] = attacker["tribe"]
		b["hp"] = b["max_hp"]*0.5
		b["built"] = true
		if attacker["tribe"]==0:
			_say("Captured "+BUILDINGS[b["type"]]["label"]+"!")
			if level_idx==3 and not captured:
				captured=true
				timers["wave"]=20.0
				_say("Enemy land captured! Survive 10 waves!")
		return
	if int(attacker.get("tribe",-1))>=0 and score_stats.size()>int(attacker["tribe"]):
		score_stats[int(attacker["tribe"])]["razed"] = int(score_stats[int(attacker["tribe"])].get("razed",0))+1
	var was_player_chief: bool = b["tribe"]==0 and b["type"]=="chief_hut"
	b["hp"]=0; b["built"]=false; b["upgrading"]=false; b["upgrade_progress"]=0.0
	# Eject occupants.
	for o in villagers:
		if int(o.get("inside",-1))==b["id"]:
			o["inside"]=-1; o["task"]="idle"; o["state"]="idle"
	if b["tribe"]==0: _say(BUILDINGS[b["type"]]["label"]+" building is lost!")
	if was_player_chief and chief_hut_at_start and level_idx!=3 and level_idx!=11 and game_over=="":
		# Slot-1 lose substitute (identity UNKNOWN, labelled invented).
		verdict_timer=2.0; verdict_won=false

func _kill(v: Dictionary, killer: String, killer_id: int = -1) -> void:
	if not v["alive"]: return
	if killer_id>=0:
		var kv := _villager_by_id(killer_id)
		if not kv.is_empty() and int(kv["tribe"])!=int(v["tribe"]) and score_stats.size()>int(kv["tribe"]):
			score_stats[int(kv["tribe"])]["killed"] = int(score_stats[int(kv["tribe"])].get("killed",0))+1
	v["alive"]=false; v["corpse"]=true; v["inside"]=-1
	# Widow/widower free to remarry.
	for sid in v["spouses"]:
		var s := _villager_by_id(sid)
		if not s.is_empty():
			s["spouses"].erase(v["id"])
			if s["spouse"]==v["id"]: s["spouse"]=-1
			s["mood"]=maxf(0,s["mood"]-30)
			if killer_id>=0:
				var k := _villager_by_id(killer_id)
				if not k.is_empty() and k["alive"]:
					_set_task(s,"fight",k["pos"],killer_id)  # revenge on killer
	# Chief succession: PLAN chief's child first; if none, original
	# "select a chief" — player clicks an adult (enemy auto-picks).
	if v["role"]=="chief":
		for o in villagers:
			if o["alive"] and o["tribe"]==v["tribe"] and o["age"]>=12:
				o["mood"] = maxf(0.0, o["mood"]-25.0)  # adults only
		var heir := {}
		for o in villagers:
			if o["alive"] and o["tribe"]==v["tribe"] and o["chief_child"] and o["age"]>=12:
				heir=o; break
		if heir.is_empty() and v["tribe"]!=0:
			for o in villagers:
				if o["alive"] and o["tribe"]==v["tribe"] and o["age"]>=14:
					heir=o; break
		if not heir.is_empty():
			heir["role"]="chief"; chief_id[v["tribe"]]=heir["id"]
			if v["tribe"]==0: _say(heir["name"]+" is the new chief")
		elif v["tribe"]==0:
			chief_id[0]=-1; awaiting_chief=true
			_say("SELECT A CHIEF: click an adult villager")
	# Burial: family + idle gather, anyone digs.
	var digger := {}
	for o in villagers:
		if o["alive"] and o["tribe"]==v["tribe"] and o["age"]>=12:
			if o["family"]==v["family"] or o["task"]=="idle":
				_set_task(o,"funeral",v["pos"]+Vector2(rng.randf_range(-40,40),rng.randf_range(-25,25)))
			if digger.is_empty(): digger=o
	if not digger.is_empty():
		digger["bury_name"]=v["name"]
		_set_task(digger,"bury",v["pos"])
	v["corpse"]=false
	if v["tribe"]==0: _say(v["name"]+" died")

func _kill_animal(a: Dictionary, hunter: Dictionary) -> void:
	a["alive"]=false
	var s: Dictionary = stocks[hunter["tribe"]]
	# Resource flow: carcass node (type 6, amounts [25,15,15] by
	# species, order inferred) gathered for meat, decays to bones
	# node type 7 amount 15; leather is carried to the store.
	var t := _world_to_tile(a["pos"])
	var amt := Gathering.carcass_meat(a["kind"])
	# Do not overwrite an existing node/water/building tile.
	var placed := false
	for r in range(0,7):
		if placed: break
		for dy in range(-r,r+1):
			if placed: break
			for dx in range(-r,r+1):
				var gx := t.x+dx; var gy := t.y+dy
				if gx<1 or gy<1 or gx>=map_w-1 or gy>=map_h-1: continue
				if _is_water(gx,gy) or nodes.has("%d,%d"%[gx,gy]): continue
				if _building_at(_tile_center(gx,gy))>=0: continue
				var cur: int = tile_id[gy*map_w+gx]
				if cur>5 and not (cur>=76 and cur<=114): continue
				tile_id[gy*map_w+gx]=178
				nodes["%d,%d"%[gx,gy]]={"type":6,"amount":amt,"x":gx,"y":gy}
				placed=true; break
	if hunter.has("cargo") and str(hunter.get("cargo",""))=="":
		hunter["cargo"]="leather"
		hunter["cargo_n"] = Gathering.leather_yield(a["kind"])
		_go_deposit(hunter)

func _birth(mother: Dictionary) -> void:
	var hut := _nearest_building(mother["tribe"],"hut",mother["pos"])
	var pos: Vector2 = hut["pos"] if not hut.is_empty() else mother["pos"]
	var child := _add_villager(mother["tribe"], pos, 2, false)
	child["family"]=mother["family"]
	var father := _villager_by_id(mother["spouse"])
	if not father.is_empty() and father["role"]=="chief":
		child["chief_child"]=true
		for name in SKILL_NAMES: _set_skill(child,name,5)
		child["max_hp"]=130; child["hp"]=130
	if mother["tribe"]==0: _say("Baby born: "+child["name"])

func _update_disease(v: Dictionary, dt: float) -> void:
	# Counter decays when not exposed (original X()).
	if v["disease"]=="":
		v["disease_counter"]=maxf(0.0,float(v.get("disease_counter",0.0))-dt*2.0)
		return
	v["disease_t"]+=dt
	v["hp"]-=dt/1.6  # -1 HP per 32 ticks
	match v["disease"]:
		"red":
			var s := _nearest_building(v["tribe"],"sanctuary",v["pos"])
			if not s.is_empty() and v["task"] not in ["heal"]:
				_set_task(v,"move",s["pos"]+Vector2(0,34))
		"cholera":
			if v["disease_t"]>45.0:
				fish_dead_until=sim_time+600.0  # 10 years at 1 min/year
				v["disease"]=""
				if v["tribe"]==0: _say("Cholera reached the river! Fish dead for 10 years!")
		"tree":
			if v["disease_t"]>90.0:
				# Fully a tree: shade, cannot cut, no longer counts as villager.
				var t := _world_to_tile(v["pos"])
				tile_id[t.y*map_w+t.x]=200
				v["alive"]=false; v["corpse"]=false
				if v["tribe"]==0: _say(v["name"]+" turned into a tree")
	# Original spread: diseased adult adds +8 to disease counter of
	# adult neighbours (3x3 tiles) every 8 ticks (0.4s); counter
	# >=30 infects. Whole-building spread via inside flag. Defence
	# spell protection blocks infection. Both tribes can spread.
	v["disease_acc"]=float(v.get("disease_acc",0.0))+dt
	if v["age"]>=12 and v["disease_acc"]>=0.4:
		v["disease_acc"]=0.0
		for o in villagers:
			if not o["alive"] or o["id"]==v["id"] or o["age"]<12: continue
			if o["disease"]!="" or sim_time<float(o.get("protect_until",-1.0)): continue
			var near: bool = o["pos"].distance_to(v["pos"])<=44.0
			var same_building: bool = int(v.get("inside",-1))>=0 and \
				int(o.get("inside",-1))==int(v["inside"])
			if near or same_building:
				o["disease_counter"]=float(o.get("disease_counter",0.0))+8.0
				if o["disease_counter"]>=30.0:
					o["disease"]=v["disease"]; o["disease_t"]=0.0
					o["disease_counter"]=0.0

func _idle_behaviour(v: Dictionary) -> void:
	var r := rng.randf()
	if v["age"]<12:
		var n := _nearest_building(v["tribe"],"nursery",v["pos"])
		if not n.is_empty(): _set_task(v,"move",n["pos"]); return
	if v["age"]>=55 and r<0.3:
		_set_task(v,"story",v["pos"])  # elders tell stories
		for o in villagers:
			if o["tribe"]==v["tribe"] and o["age"]<12 and o["pos"].distance_to(v["pos"])<120:
				_set_task(o,"story",v["pos"]+Vector2(16,8))
		return
	if r<0.25:
		_set_task(v,"move",v["pos"]+Vector2(rng.randf_range(-90,90),rng.randf_range(-60,60)))  # wander/flowers/chat
	elif r<0.35:
		_action_for(v,"bath")
	elif r<0.45 and v["age"]>=14:
		_try_marry(v)
	elif r<0.55:
		_action_for(v,"pray")
	elif r<0.65:
		_action_for(v,"shop")
	elif r<0.75:
		_action_for(v,"disco")
	elif v["role"] in ["cook","father","shaman","armourer","dj","herdsman","guard","scout"]:
		_resume_role(v)

func _action_for(v: Dictionary, action: String) -> void:
	var bname: String = {"bath":"","pray":"church","shop":"shop","disco":"disco"}.get(action,"")
	if action=="bath":
		_set_task(v,"bath",_nearest_water(v["pos"])); return
	var b := _nearest_building(v["tribe"],bname,v["pos"])
	if not b.is_empty(): _set_task(v,action,b["pos"],b["id"])

func _resume_role(v: Dictionary) -> void:
	match v["role"]:
		"cook":
			var b:=_nearest_building(v["tribe"],"kitchen",v["pos"])
			if not b.is_empty(): _set_task(v,"cook",b["pos"],b["id"])
		"father":
			var b:=_nearest_building(v["tribe"],"church",v["pos"])
			if not b.is_empty(): _set_task(v,"pray",b["pos"],b["id"])
		"shaman":
			var b:=_nearest_building(v["tribe"],"sanctuary",v["pos"])
			if not b.is_empty(): _set_task(v,"heal",b["pos"],b["id"])
		"armourer":
			var b:=_nearest_building(v["tribe"],"armoury",v["pos"])
			if not b.is_empty(): _set_task(v,"craft",b["pos"],b["id"])
		"dj":
			var b:=_nearest_building(v["tribe"],"disco",v["pos"])
			if not b.is_empty(): _set_task(v,"disco",b["pos"],b["id"])
		"herdsman":
			var b:=_nearest_building(v["tribe"],"byre",v["pos"])
			if not b.is_empty(): _set_task(v,"herd",b["pos"],b["id"])
		"guard": _set_task(v,"guard",v["pos"])
		"scout": _set_task(v,"scout",_village_center(v["tribe"]))
		"farmer": _set_task(v,"rice",_nearest_field(v))

func _trigger_traps() -> void:
	# Net holds, spring wounds+knocks back, pit holds (tiger can be
	# caged per PLAN 32). Enemy villagers and wild animals trigger;
	# own tribe and own livestock do not. One use, then spent.
	# Exact original damage is unproven: values labelled invented.
	for tr in traps:
		if tr.get("spent",false) or int(tr.get("animal",-1))!=-1: continue
		if tr.get("revealed",false): continue
		# Scout reveal (original sight>=6): enemy trap becomes inert.
		var revealed := false
		for v in villagers:
			if v["alive"] and v["tribe"]!=tr["tribe"] and v["role"]=="scout" \
					and _skill(v,"scout")>=6 and v["pos"].distance_to(tr["pos"])<150:
				tr["revealed"]=true; revealed=true
				if v["tribe"]==0: _say("Scout spotted an enemy "+str(tr.get("kind","pit"))+" trap!")
				break
		if revealed: continue
		var kind: String = str(tr.get("kind","pit"))
		var victim_v := {}
		for v in villagers:
			if v["alive"] and v["tribe"]!=tr["tribe"] and v["inside"]==-1 \
					and sim_time>=float(v.get("held_until",0.0)) \
					and v["pos"].distance_to(tr["pos"])<18:
				victim_v=v; break
		if not victim_v.is_empty():
			tr["spent"]=true
			victim_v["hp"] -= TRAP_DAMAGE[kind]
			if TRAP_HOLD[kind]>0: victim_v["held_until"]=sim_time+TRAP_HOLD[kind]
			if kind=="spring":
				victim_v["pos"] += (victim_v["pos"]-tr["pos"]).normalized()*36.0
			victim_v["mood"]=clampf(victim_v["mood"]-10,0,99)
			if tr["tribe"]==0: _say(kind.capitalize()+" trap caught "+victim_v["name"]+"!")
			continue
		for a in animals:
			if kind!="pit" or a["kind"] not in ["tiger","saber"]: continue
			if not a["alive"] or a["caged"] or a["tribe"]==tr["tribe"]: continue
			if sim_time<float(a.get("held_until",0.0)): continue
			if a["pos"].distance_to(tr["pos"])>=18: continue
			tr["spent"]=true
			a["hp"] -= TRAP_DAMAGE[kind]
			if kind=="pit" and a["kind"] in ["tiger","saber"]:
				a["caged"]=true; tr["animal"]=a["id"]; tr["spent"]=false
				if tr["tribe"]==0: _say("Tiger trapped in the pit! Click trap: kill or cage")
			else:
				if TRAP_HOLD[kind]>0: a["held_until"]=sim_time+TRAP_HOLD[kind]
				if kind=="spring": a["pos"] += (a["pos"]-tr["pos"]).normalized()*36.0
				if tr["tribe"]==0: _say(kind.capitalize()+" trap caught a "+a["kind"]+"!")
			break
	traps = traps.filter(func(tr): return not tr.get("spent",false))

func _update_animals(dt: float) -> void:
	for a in animals:
		if not a["alive"]: continue
		if sim_time < float(a.get("held_until",0.0)):
			continue  # held by net/pit trap
		if a["caged"]:
			# PLAN 32: children watch the caged tiger, mood up.
			for v in villagers:
				if v["alive"] and v["age"]<12 and v["pos"].distance_to(a["pos"])<170:
					v["mood"]=clampf(v["mood"]+dt*1.5,0,99)
			continue
		a["age"]+=dt/60.0
		if a["kind"]=="cow": a["milk"]=minf(1.0,a["milk"]+dt*0.02)
		elif a["kind"]=="buffalo": a["milk"]=minf(1.0,a["milk"]+dt*0.012)
		elif a["kind"]=="goat": a["milk"]=minf(1.0,a["milk"]+dt*0.008)
		# Deer/boar flee a hunter closing in (original species 2
		# flees when attacked; a standing deer was a playtest bug).
		if a["tribe"] < 0:
			var hunter := _nearest_villager(a["pos"], 105)
			if not hunter.is_empty() and AnimalsMod.should_flee(a["kind"],
					a["pos"].distance_to(hunter["pos"]), hunter["task"]):
				a["target"] = a["pos"] + (a["pos"]-hunter["pos"]).normalized()*190.0
				a["timer"] = maxf(a["timer"], 1.2)
		a["timer"]-=dt
		if a["timer"]<=0:
			a["timer"]=rng.randf_range(2,6)
			var night := _is_night()
			if a["kind"] in ["tiger","saber"]:
				var prey := _nearest_villager(a["pos"], 190 if night else 120)
				if not prey.is_empty():
					a["target"]=prey["pos"]
					if prey["tribe"]==0: _drum(0,a["pos"])
				else:
					a["target"]=a["home"]+Vector2(rng.randf_range(-160,160),rng.randf_range(-110,110))
			elif a["tribe"]>=0:
				pass  # herdsman sets target
			else:
				# Wander to a walkable spot (not into trees/stone,
				# where sliding left the animal frozen).
				for try_i in 8:
					var cand: Vector2 = a["home"]+Vector2(rng.randf_range(-170,170),rng.randf_range(-115,115))
					var ct := _world_to_tile(cand)
					if not _blocked_tile(ct.x,ct.y):
						a["target"]=cand; break
		# Graze briefly, then walk: idle timer pauses are short.
		var fleeing: bool = a["kind"] in ["deer","boar"] and a["pos"].distance_to(a["target"])>150.0
		var speed := AnimalsMod.flee_speed(a["kind"], fleeing)
		var before: Vector2 = a["pos"]
		_move_towards(a,a["target"],dt,speed)
		a["moving"] = a["pos"].distance_to(before) > 0.05
		# Stuck animal picks a new wander target instead of freezing.
		if not a["moving"] and a["pos"].distance_to(a["target"])>30.0:
			a["stuck_t"] = float(a.get("stuck_t",0.0)) + dt
			if float(a["stuck_t"]) > 0.8:
				a["stuck_t"]=0.0; a["timer"]=0.0
				a["target"]=a["pos"]+Vector2(rng.randf_range(-120,120),rng.randf_range(-80,80))
		else:
			a["stuck_t"]=0.0
		# Livestock do not cluster/overlap: gentle separation.
		if a["tribe"]>=0:
			for o in animals:
				if o!=a and o["alive"] and o["tribe"]==a["tribe"]:
					var dd: float = a["pos"].distance_to(o["pos"])
					if dd>0.1 and dd<26.0:
						a["pos"] += (a["pos"]-o["pos"]).normalized()*(26.0-dd)*0.5
		# Trap trigger handled in _trigger_traps (all kinds).
		a["bite_cd"] = maxf(0.0, a.get("bite_cd",0.0)-dt)
		if a["dmg"]>0 and a["bite_cd"]<=0:
			var prey := _nearest_villager(a["pos"],20)
			if not prey.is_empty():
				a["bite_cd"] = 1.0
				if prey["weapon"]=="torch":
					a["target"]=a["pos"]+(a["pos"]-prey["pos"]).normalized()*160
				else:
					prey["hp"] -= rng.randf_range(a["dmg"]*0.5, a["dmg"])  # tiger bite 2-4 (original)
					_fear_reaction(prey,a["pos"],a["id"])
		# Livestock babies.
		if a["tribe"]>=0 and a["age"]>3 and rng.randf()<dt*0.0006:
			var byres := 0; var herd_n := 0
			for b in buildings:
				if b["tribe"]==a["tribe"] and b["type"]=="byre" and b["hp"]>0: byres+=1
			for o in animals:
				if o["alive"] and o["tribe"]==a["tribe"]: herd_n+=1
			if herd_n < maxi(1,byres)*10:
				_add_animal(a["kind"],a["pos"]+Vector2(14,8),a["tribe"])
	animals = animals.filter(func(a): return a["alive"])

func _nearest_villager(pos: Vector2, radius: float) -> Dictionary:
	var best := {}; var bd := radius*radius
	for v in villagers:
		if v["alive"]:
			var d: float = pos.distance_squared_to(v["pos"])
			if d<bd: bd=d; best=v
	return best

func _fear_reaction(v: Dictionary, from_pos: Vector2, animal_id: int = -1) -> void:
	if v["weapon"]!="" and v["age"]>=14 and animal_id>=0:
		_set_task(v,"hunt",from_pos,animal_id)
	elif v["task"] != "flee":
		var hut := _home_for(v)
		_set_task(v,"flee",hut["pos"] if not hut.is_empty() else _village_center(v["tribe"]))

func _respawn_animals() -> void:
	# Wild animals return per level home/cap/mix data; none extra in
	# levels whose mix is empty (q0/q3 setup animals only).
	var mix: Array = level_animal.get("mix",[0,0,0,0,0])
	var cap_total := int(level_animal.get("homes",0)) * int(level_animal.get("cap",0))
	if cap_total<=0: return
	var wild := 0
	for a in animals:
		if a["tribe"]==-1: wild+=1
	if wild>=cap_total: return
	var species := ["deer","boar","tiger","saber","small"]
	var bag: Array = []
	for i in mini(5,mix.size()):
		for j in int(mix[i]): bag.append(species[i])
	if bag.is_empty(): return
	_add_animal(bag[rng.randi()%bag.size()],_random_land(),-1)

func _day_fraction() -> float:
	# 180s day cycle (year is 60s): night is a short part, not half the game.
	return fmod(sim_time,180.0)/180.0

func _night_amount() -> float:
	var f := _day_fraction()
	if f < 0.62: return 0.0
	if f < 0.72: return (f-0.62)/0.10
	if f < 0.86: return 1.0
	if f < 0.96: return 1.0-(f-0.86)/0.10
	return 0.0

func _is_night() -> bool:
	return _night_amount() > 0.6

func _season() -> String:
	return ["Spring","Monsoon","Autumn","Winter"][int(fmod(sim_time,240.0)/60.0)]

func _update_world(dt: float) -> void:
	var season := _season()
	for f in fields:
		if not f["cursed"]:
			var rate := 0.006
			if season=="Monsoon": rate*=1.8
			if season=="Winter": rate*=0.35
			f["stage"]=minf(1.0,f["stage"]+dt*rate)
	for b in buildings:
		if b["fire"]>0:
			b["fire"]-=dt; b["hp"]-=dt*3
			if b["hp"]<=0: _destroy_building(b,{"tribe":1-b["tribe"]})
	# Node regrowth +1 per 512 ticks (25.6s) to own cap, map node
	# types 1-5 (caps 20/20/20/15/25). Carcass type 6 decays -1 per
	# 128 ticks (6.4s) to bones node type 7 amount 15; type 7 and
	# carcass do not regenerate.
	node_regen_acc += dt
	if node_regen_acc>=25.6:
		node_regen_acc=0.0
		for key in nodes.keys():
			var nd: Dictionary = nodes[key]
			if int(nd["type"])>=1 and int(nd["type"])<=5:
				nd["amount"]=mini(NODE_CAPS[int(nd["type"])-1],int(nd["amount"])+1)
	carcass_acc += dt
	if carcass_acc>=6.4:
		carcass_acc=0.0
		for key in nodes.keys():
			var nd2: Dictionary = nodes[key]
			if int(nd2["type"])==6:
				nd2["amount"]=int(nd2["amount"])-1
				if int(nd2["amount"])<=0:
					nd2["type"]=7; nd2["amount"]=15
					tile_id[int(nd2["y"])*map_w+int(nd2["x"])]=179
	# Enemy weapon stock grants (rec277/278): at tick
	# rec*1000/(1+3d) enemy stock gets stone axe, later bone
	# mace+tomahawk (5000). Hard (d=1) is 4x earlier. 255 = never.
	var qq: int = int(LEVELS[level_idx]["q"])
	if qq>=0 and qq<12:
		for tribe in [1,2]:
			if _count_tribe(tribe)==0: continue
			var div := float(1+3*difficulty)
			if enemy_stock_stage[tribe]==0 and REC277[qq]<255 and \
					level_elapsed >= float(REC277[qq])*1000.0/div/20.0:
				enemy_stock_stage[tribe]=1
				stocks[tribe]["weapons"]["stone axe"]=5000
			if enemy_stock_stage[tribe]<=1 and REC278[qq]<255 and \
					level_elapsed >= float(REC278[qq])*1000.0/div/20.0:
				enemy_stock_stage[tribe]=2
				stocks[tribe]["weapons"]["bone mace"]=5000
				stocks[tribe]["weapons"]["tomahawk"]=5000
	# Wave survival: all attackers dead or retreated (not a timer).
	if wave_active:
		if wave_start_time>=0.0 and sim_time-wave_start_time>300.0:
			wave_active=false; wave_attacker_ids.clear(); wave_start_time=-1.0
			_say("Enemy wave retreated")
		var remaining := 0
		for aid in wave_attacker_ids:
			var av := _villager_by_id(int(aid))
			if not av.is_empty() and av["alive"] and av["task"]=="fight":
				remaining += 1
		if remaining==0:
			wave_active=false
			wave_attacker_ids.clear()
			if level_idx==3 and captured:
				waves_survived+=1
				_say("Wave survived: %d / 10" % waves_survived)
	# Enemy build-order AI tick (one action per tick, per level).
	for tribe in [1,2]:
		if _count_tribe(tribe)==0: continue
		enemy_build_timer[tribe]-=dt
		if enemy_build_timer[tribe]<=0:
			var q: int = int(LEVELS[level_idx]["q"])
			enemy_build_timer[tribe]=ENEMY_AI_TICK[q] if q>=0 and q<12 else 25.0
			_enemy_build_action(tribe)
	if level_idx==3 and captured and not wave_active and waves_survived<10:
		timers["wave"]-=dt
		if timers["wave"]<=0:
			timers["wave"]=75.0
			_send_wave(1, 4+waves_survived)
	elif level_idx!=3 and _count_tribe(1)>0 and level_idx!=11 and not wave_active:
		timers["wave"]-=dt
		if timers["wave"]<=0:
			var q: int = int(LEVELS[level_idx]["q"])
			# Interval aQ/4+rand(3aQ/2) shape; aQ exact UNKNOWN, 200s base
			# invented, hard q<=6 shorter, q7-11 hard does not shorten.
			var aq := 200.0
			if difficulty==1 and q>=0 and q<=6: aq=150.0
			timers["wave"] = aq/4.0 + rng.randf()*1.5*aq
			var base := 3; var wmax := 7
			if q>=0 and q<12:
				base = WAVE_TABLE[q][0]; wmax = WAVE_TABLE[q][1]
			if difficulty==1: base += 1; wmax += 1
			var x: int = clampi(base + int(level_elapsed/240.0), base, wmax)
			_send_wave(1, x)

func _enemy_build_action(tribe: int) -> void:
	# One action: repair <max/4, else upgrade, else next build order.
	for b in buildings:
		if b["tribe"]==tribe and b["hp"]>0 and b["hp"]<b["max_hp"]/4.0:
			for v in villagers:
				if v["tribe"]==tribe and v["alive"] and v["task"]=="idle" and v["age"]>=12:
					_set_task(v,"repair",b["pos"],b["id"]); return
			return
	for b in buildings:
		if b["tribe"]==tribe and b["built"] and int(b["level"])<3 and b["type"] in ["training","tower","chief_hut"] and not b.get("upgrading",false):
			var worker := {}
			for v in villagers:
				if v["tribe"]==tribe and v["alive"] and v["task"]=="idle" and v["age"]>=12:
					worker=v; break
			if not worker.is_empty():
				_start_upgrade(b,[worker])
				return
			break  # no worker: do not block the build order forever
	# Next building in order that tribe does not yet have enough of.
	for step in ENEMY_BUILD_ORDER.size():
		var idx: int = (int(enemy_build_idx[tribe])+step) % ENEMY_BUILD_ORDER.size()
		var bname: String = ENEMY_BUILD_ORDER[idx]
		var want := ENEMY_BUILD_ORDER.count(bname)
		var have := 0
		for b in buildings:
			if b["tribe"]==tribe and b["type"]==bname and b["hp"]>0: have+=1
		if have>=want: continue
		var cost2: Array = BUILDINGS[bname]["cost"]
		var s2: Dictionary = stocks[tribe]
		if s2["wood"]<cost2[0] or s2["stone"]<cost2[1] or s2["bones"]<cost2[2]: return
		# Find a valid footprint first (no water/overlap/blocked),
		# pay last only when the spot is confirmed.
		var c := _village_center(tribe)
		var base_t := _world_to_tile(c)
		var t := Vector2i(-1,-1)
		for attempt in 60:
			var cand := base_t+Vector2i(rng.randi_range(-30,30),rng.randi_range(-24,24))
			cand.x=clampi(cand.x,3,map_w-8); cand.y=clampi(cand.y,3,map_h-8)
			if _placement_reason(bname,cand)=="":
				t=cand; break
		if t.x<0: return  # no valid spot this tick, nothing paid
		if not _pay(tribe,cost2): return
		enemy_build_idx[tribe]=idx+1
		var bi := _add_building(bname,tribe,t,1,false)
		var assigned := 0
		for v in villagers:
			if assigned>=3: break
			if v["tribe"]==tribe and v["alive"] and v["task"]=="idle" and v["age"]>=12:
				_set_task(v,"build",buildings[bi]["pos"],buildings[bi]["id"])
				assigned+=1
		return

func _send_wave(tribe: int, x: int) -> void:
	# Zisan: no enemy attack before year 40 (level 4 waves exempt).
	if not EnemyMod.wave_allowed(level_elapsed, level_idx, captured):
		return
	if wave_active: return
	# Original: attackers = x/2 + rand(x+1).
	var size: int = EnemyMod.wave_size(x, rng.randi() % (x + 1))
	var q: int = int(LEVELS[level_idx]["q"])
	var cap := 9
	if q>=0 and q<12: cap = WAVE_SKILL_CAP[q][difficulty]
	var target := _weakest_base(0)
	var sent := 0
	wave_attacker_ids.clear()
	for v in villagers:
		if sent>=size: break
		if not v["alive"] or v["tribe"]!=tribe or v["age"]<14: continue
		if v["role"] in ["chief","cook","father","shaman"]: continue
		var cs := maxi(_skill(v,"melee"),_skill(v,"throwing"))
		if cs < cap/2: continue
		if _skill(v,"melee")>cap: _set_skill(v,"melee",cap)
		if _skill(v,"throwing")>cap: _set_skill(v,"throwing",cap)
		if v["weapon"]=="": _take_weapon(v)
		if v["weapon"]=="": v["weapon"]="club"
		_set_task(v,"fight",target)
		wave_attacker_ids.append(v["id"])
		sent+=1
	# If short, new soldiers spawn at rally point (original).
	while sent<size:
		var nv := _add_villager(tribe,_village_center(tribe)+Vector2(rng.randf_range(-40,40),rng.randf_range(-25,25)),25,true)
		_set_skill(nv,"melee",maxi(1,cap/2))
		_set_task(nv,"fight",target)
		wave_attacker_ids.append(nv["id"])
		sent+=1
	wave_active = sent>0
	if wave_active: wave_start_time = sim_time
	if tribe==1 and wave_active: _say("We're under attack!")

func _weakest_base(tribe: int) -> Vector2:
	var best := _village_center(tribe); var best_score := 1e18
	for b in buildings:
		if b["tribe"]==tribe and b["type"] in ["chief_hut","low_chief","hut","store"]:
			var guards := 0
			for v in villagers:
				if v["alive"] and v["tribe"]==tribe and v["weapon"]!="" and v["pos"].distance_to(b["pos"])<220:
					guards+=1
			var score: float = guards*10.0+b["hp"]*0.05
			if score<best_score: best_score=score; best=b["pos"]
	return best

func _enemy_ai() -> void:
	for tribe in [1,2]:
		if _count_tribe(tribe)==0: continue
		# No free income: enemy gathers/builds from huge starting stock.
		for v in villagers:
			if not v["alive"] or v["tribe"]!=tribe: continue
			if v["task"]=="idle":
				var r := rng.randf()
				if v["role"] in ["cook","father","shaman","armourer","dj","herdsman","guard","scout"]:
					_resume_role(v)
				elif r<0.30:
					var kind: String = ["wood","stone","food","bones"][rng.randi()%4]
					var rp := _find_resource(v["pos"],kind)
					if rp.is_finite():
						_set_task(v,kind,rp); v["repeat"]=kind
						v["gather_pos"]=rp
						var gt2 := _world_to_tile(rp); v["gather_tile"]=[gt2.x,gt2.y]
				elif r<0.42:
					v["role"]="farmer"; _set_task(v,"rice",_nearest_field(v)); v["repeat"]="rice"
				elif r<0.55:
					var b:=_nearest_building(tribe,"training",v["pos"])
					if not b.is_empty(): _assign_worker(v,b)
				elif r<0.65:
					_try_marry(v)
				elif r<0.75:
					var a:=_nearest_animal(v["pos"],-1)
					if not a.is_empty(): _set_task(v,"hunt",a["pos"],a["id"])
				else:
					_idle_behaviour(v)
		# Build/repair/upgrade with same costs.
		for b in buildings:
			if b["tribe"]==tribe and b["hp"]>0 and b["hp"]<b["max_hp"]*0.25:
				for v in villagers:
					if v["tribe"]==tribe and v["task"]=="idle":
						_set_task(v,"repair",b["pos"],b["id"]); break
		# Intelligent attacks by walking units (no teleport effects,
		# no extra wave roll stacking on the timer wave).
		var roll := rng.randf() if level_elapsed>=40.0*60.0 else 1.0
		if roll<0.04 and _is_night() and not wave_active:
			_send_wave(tribe, 4)
			_say("Night raid!")
		elif roll<0.08:
			for v in villagers:
				if v["alive"] and v["tribe"]==tribe and v["task"]=="idle" and v["age"]>=14:
					var fp := _weakest_base(0)
					for f in fields:
						if f["tribe"]==0: fp=f["pos"]; break
					_set_task(v,"raid_crop",fp); break
		elif roll<0.12:
			for a in animals:
				if a["alive"] and a["tribe"]==0 and a["kind"] in ["cow","goat"]:
					for v in villagers:
						if v["alive"] and v["tribe"]==tribe and v["task"]=="idle" and v["age"]>=14:
							_set_task(v,"steal_cattle",a["pos"],a["id"]); break
					break
		elif roll<0.16:
			for v in villagers:
				if v["alive"] and v["tribe"]==tribe and v["role"]=="shaman":
					v["spell_name"]=["fire","crop curse","tree disease","disease"][rng.randi()%4]
					_set_task(v,"spell_cast",_weakest_base(0)); break
		# Retreat if half of attackers dead is handled by fear/mood; send wounded home.
		for v in villagers:
			if v["alive"] and v["tribe"]==tribe and v["hp"]<v["max_hp"]*0.3 and v["task"]=="fight":
				_set_task(v,"move",_village_center(tribe))

func _random_event() -> void:
	var r := rng.randf()
	if r<0.05 and sim_time-last_disease_time>90.0:
		last_disease_time=sim_time
		# Disease outbreak.
		var cands: Array = villagers.filter(func(v): return v["alive"] and v["age"]>=12)
		if not cands.is_empty():
			var v: Dictionary = cands[rng.randi()%cands.size()]
			v["disease"]=["red","cholera","tree"][rng.randi()%3]
			v["disease_t"]=0.0
			if v["tribe"]==0: _say(v["name"]+" is sick: "+v["disease"])
	elif r<0.28 and level_elapsed>=40.0*60.0:
		# Child stealing attempt by enemy (not before year 40).
		for v in villagers:
			if v["alive"] and v["tribe"]==0 and v["age"]<12 and _count_tribe(1)>0:
				_drum(0,v["pos"]); _say("Enemy tries to steal a child!"); break
	elif r<0.40:
		for v in villagers:
			if v["alive"] and v["tribe"]==0 and v["age"]>=14 and v["spouses"].is_empty():
				_try_marry(v); break

func _psychology() -> void:
	for v in villagers:
		if not v["alive"]: continue
		# Psychology never overrides player orders, work, or slot-0
		# roles (cook/father/shaman/armourer/dj/herdsman/chief).
		if v["task"]!="idle" or v.get("player_order",false): continue
		if v["role"] in ["chief","cook","father","shaman","armourer","dj","herdsman","shopkeeper","low_chief"]: continue
		var r := rng.randf()
		if r<0.03:
			# Quarrel; chief settles only if the chief is idle.
			_set_task(v,"quarrel",v["pos"])
			var chief := _villager_by_id(chief_id[v["tribe"]])
			if not chief.is_empty() and chief["task"]=="idle":
				_set_task(chief,"move",v["pos"])
		elif r<0.05 and v["hunger"]<45:
			_set_task(v,"steal",v["pos"])  # food stealing (from stock)
		elif r<0.07:
			# Laziness: go home and sleep properly, not on the spot.
			var hut := _home_for(v)
			_set_task(v,"sleep",hut["pos"] if not hut.is_empty() else v["pos"],
				hut["id"] if not hut.is_empty() else -1)
		elif r<0.10:
			# Friendship with nearby co-worker; jealousy/pride flavour via mood.
			for o in villagers:
				if o["alive"] and o["id"]!=v["id"] and o["tribe"]==v["tribe"] and o["pos"].distance_to(v["pos"])<50:
					v["friend"]=o["id"]; v["mood"]=clampf(v["mood"]+3,0,99); break
		elif r<0.12 and v["gender"]=="F":
			v["mood"]=clampf(v["mood"]-2,0,99)  # jealousy
	# Parents teach children.
	for v in villagers:
		if v["alive"] and v["age"]>=14 and v["spouses"].size()>0 and rng.randf()<0.02:
			for o in villagers:
				if o["alive"] and o["age"]<12 and o["family"]==v["family"] and o["task"]=="idle":
					_set_task(o,"story",v["pos"]+Vector2(14,6)); break

func _check_win_lose() -> void:
	if game_over!="": return
	if verdict_timer>0.0:
		verdict_timer-=get_process_delta_time()*game_speed
		if verdict_timer<=0.0:
			game_over="Victory" if verdict_won else "Defeat"
			_show_end(verdict_won)
		return
	if _count_tribe(0)==0:
		verdict_timer=2.0; verdict_won=false; return
	var won := false
	if level_idx==0:
		# Tutorial scripted objective substitute (labelled): build
		# Store + Kitchen + Hut as tutorial teaches.
		won = _find_building(0,"store")>=0 and _find_building(0,"kitchen")>=0 and _find_building(0,"hut")>=0
	elif level_idx==3:
		won = captured and waves_survived>=10
	elif level_idx==11:
		# Peaceful village goal (PLAN design decision, labelled).
		won = _count_tribe(0)>=20 and _find_building(0,"church")>=0 and \
			_find_building(0,"kitchen")>=0 and _find_building(0,"byre")>=0
	else:
		# Destroy-all: enemy buildings alone (q1/q4/q6 original flag;
		# q2/q5/q7-10 + themed labelled substitute). Enemy people may live.
		var enemy_b := 0
		for b in buildings:
			if b["tribe"]>0 and b["hp"]>0: enemy_b+=1
		won = enemy_b==0 and (enemies_at_start or level_idx>=12)
	if won:
		verdict_timer=2.0; verdict_won=true

func _show_end(won: bool) -> void:
	# Mission-end autosave (original) + campaign carryover snapshot.
	save_game(0)
	if won and level_idx in [0,5]:
		_save_carryover(level_idx)
	for v in villagers:
		if v["tribe"]==0: v["pride"]=30.0
	var v := _menu_box("Victory!" if won else "Defeat")
	# Original SCORE parchment (video 53:20): player | enemy columns.
	var sc := _chunky(Label.new(), 22, Color(0.45,0.28,0.12))
	var rows: Array = []
	for tribe in [0,1]:
		var st: Dictionary = score_stats[tribe] if score_stats.size()>tribe else {}
		var res := 0
		if stocks.size()>tribe:
			for k in ["food","wood","stone","bones"]: res += int(stocks[tribe].get(k,0))
		var pop := _count_tribe(tribe)
		var total := pop*10 + int(st.get("built",0))*25 + int(st.get("razed",0))*50 \
			+ int(st.get("killed",0))*20 + res
		rows.append([pop, int(st.get("built",0)), int(st.get("razed",0)),
			int(st.get("killed",0)), res, total])
	sc.text = "SCORE\nPOPULATION  %d | %d\nBUILDINGS BUILT  %d | %d\nBUILDINGS RAZED  %d | %d\nENEMIES KILLED  %d | %d\nRESOURCES  %d | %d\nTOTAL SCORE  %d | %d" % [
		rows[0][0],rows[1][0],rows[0][1],rows[1][1],rows[0][2],rows[1][2],
		rows[0][3],rows[1][3],rows[0][4],rows[1][4],rows[0][5],rows[1][5]]
	sc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sc)
	_btn(v,"Next Level",func(): start_level(mini(level_idx+1,LEVELS.size()-1)))
	_btn(v,"Play Again",func(): start_level(level_idx))
	_btn(v,"Main Menu",func(): _show_main_menu())

func _update_fog() -> void:
	for v in villagers:
		if v["tribe"]!=0 or not v["alive"]: continue
		var c := _world_to_tile(v["pos"])
		var radius := 24+_skill(v,"scout") if v["role"]=="scout" else 24
		for y in range(maxi(0,c.y-radius),mini(map_h,c.y+radius+1)):
			for x in range(maxi(0,c.x-radius),mini(map_w,c.x+radius+1)):
				if Vector2(x-c.x,y-c.y).length()<=radius:
					explored[y*map_w+x]=1
	for b in buildings:
		if b["tribe"]!=0: continue
		var c := _world_to_tile(b["pos"])
		var radius := 40 if b["type"]=="tower" else 30
		for y in range(maxi(0,c.y-radius),mini(map_h,c.y+radius+1)):
			for x in range(maxi(0,c.x-radius),mini(map_w,c.x+radius+1)):
				if Vector2(x-c.x,y-c.y).length()<=radius:
					explored[y*map_w+x]=1

# ---------------------------------------------------------------- save/load
func _ser(v):
	return Savegame.ser(v)

func save_game(slot: int) -> void:
	var data := {"version":2,"level":level_idx,"map_w":map_w,"map_h":map_h,
		"time":sim_time,"level_elapsed":level_elapsed,"next_id":next_id,
		"tiles":Array(tile_id),"explored":Array(explored),"bridges":bridges.keys(),
		"nodes":_ser(nodes),
		"villagers":_ser(villagers),"animals":_ser(animals),"buildings":_ser(buildings),
		"fields":_ser(fields),"graves":_ser(graves),"traps":_ser(traps),
		"stocks":_ser(stocks),"chief":chief_id,"captured":captured,"waves":waves_survived,
		"wave_active":wave_active,"wave_attackers":wave_attacker_ids,
		"fish_dead_until":fish_dead_until,"difficulty":difficulty,"game_speed":game_speed,
		"camera":[camera.position.x,camera.position.y],"zoom":camera.zoom.x,
		"selected":selected_list,"selected_building":selected_building,
		"timers":timers,"enemy_build_idx":enemy_build_idx,"enemy_build_timer":enemy_build_timer,
		"projectiles":_ser(projectiles),"level_animal":level_animal,
		"chief_hut_at_start":chief_hut_at_start,"game_over":game_over,
		"breed_cooldown":breed_cooldown,"awaiting_chief":awaiting_chief,"enemy_stock_stage":enemy_stock_stage,
		"verdict_timer":verdict_timer,"verdict_won":verdict_won,
		"last_drum_time":last_drum_time,"last_disease_time":last_disease_time,
		"node_regen_acc":node_regen_acc,"carcass_acc":carcass_acc,
		"carryover_applied":carryover_applied,"enemies_at_start":enemies_at_start}
	var f := FileAccess.open("user://save%d.json"%slot,FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))
		if slot>0: _say("Saved slot %d"%slot)

func _deser_pos(a) -> Vector2:
	return Savegame.deser_pos(a)

func load_game(slot: int) -> void:
	var path := "user://save%d.json" % slot
	if not FileAccess.file_exists(path):
		_say("No save in slot %d"%slot); return
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not Savegame.valid(data):
		_say("Save slot %d is old or corrupt"%slot); return
	if int(data["map_w"])*int(data["map_h"]) != (data["tiles"] as Array).size():
		_say("Save slot %d is corrupt (map size)"%slot); return
	# Load without running level setup: no forced villages/roles/timers leak.
	level_idx=int(data["level"]); map_w=int(data["map_w"]); map_h=int(data["map_h"])
	sim_time=float(data["time"]); level_elapsed=float(data.get("level_elapsed",0.0))
	next_id=int(data.get("next_id",1))
	tile_id=PackedByteArray(data["tiles"]); explored=PackedByteArray(data["explored"])
	bridges.clear()
	for k in data["bridges"]: bridges[k]=true
	nodes=data.get("nodes",{})
	villagers=data["villagers"]; animals=data["animals"]; buildings=data["buildings"]
	fields=data["fields"]; graves=data["graves"]; traps=data["traps"]; stocks=data["stocks"]
	chief_id=data.get("chief",[-1,-1,-1])
	for i in chief_id.size(): chief_id[i]=int(chief_id[i])
	captured=bool(data.get("captured",false)); waves_survived=int(data.get("waves",0))
	wave_active=bool(data.get("wave_active",false))
	wave_attacker_ids=data.get("wave_attackers",[])
	fish_dead_until=float(data.get("fish_dead_until",-1.0))
	awaiting_chief=bool(data.get("awaiting_chief",false))
	difficulty=int(data.get("difficulty",0)); game_speed=float(data.get("game_speed",1.0))
	timers=data.get("timers",timers)
	enemy_build_idx=data.get("enemy_build_idx",[0,0,0])
	enemy_build_timer=data.get("enemy_build_timer",[8.0,8.0,8.0])
	level_animal=data.get("level_animal",level_animal)
	chief_hut_at_start=bool(data.get("chief_hut_at_start",false))
	# Loading always resumes play: the mission-end autosave (slot 0)
	# is written after Victory/Defeat, and restoring game_over left
	# the loaded game frozen forever. Win/lose re-checks live.
	game_over=""
	breed_cooldown=data.get("breed_cooldown",[0.0,0.0,0.0])
	for i in breed_cooldown.size(): breed_cooldown[i]=float(breed_cooldown[i])
	enemy_stock_stage=data.get("enemy_stock_stage",[0,0,0])
	for i in enemy_stock_stage.size(): enemy_stock_stage[i]=int(enemy_stock_stage[i])
	verdict_won=bool(data.get("verdict_won",false))
	last_drum_time=float(data.get("last_drum_time",-100.0))
	last_disease_time=float(data.get("last_disease_time",-100.0))
	node_regen_acc=float(data.get("node_regen_acc",0.0))
	carcass_acc=float(data.get("carcass_acc",0.0))
	carryover_applied=bool(data.get("carryover_applied",false))
	enemies_at_start=bool(data.get("enemies_at_start", _count_tribe(1)>0 or _count_tribe(2)>0))
	projectiles=data.get("projectiles",[])
	for pr in projectiles:
		pr["pos"]=_deser_pos(pr["pos"]); pr["from"]=_deser_pos(pr["from"]); pr["to"]=_deser_pos(pr["to"])
	damage_numbers.clear()
	verdict_timer=float(data.get("verdict_timer",-1.0)) if slot!=0 else -1.0
	for v in villagers:
		for k in ["pos","target","target_pos","home","prev_pos","gather_pos"]:
			if v.has(k): v[k]=_deser_pos(v[k])
		v["id"]=int(v["id"]); v["tribe"]=int(v["tribe"])
		v["target_id"]=int(v.get("target_id",-1)); v["inside"]=int(v.get("inside",-1))
		v["home_id"]=int(v.get("home_id",-1)); v["spouse"]=int(v.get("spouse",-1))
		v["friend"]=int(v.get("friend",-1)); v["slot"]=int(v.get("slot",-1))
		v["prev_target"]=int(v.get("prev_target",-1))
		var sp2: Array = []
		for sid in v.get("spouses",[]): sp2.append(int(sid))
		v["spouses"]=sp2
		if not v.has("skills"): v["skills"]=_new_skills(2)
	for a in animals:
		a["pos"]=_deser_pos(a["pos"]); a["target"]=_deser_pos(a["target"]); a["home"]=_deser_pos(a["home"])
		a["id"]=int(a["id"]); a["tribe"]=int(a["tribe"])
	for b in buildings:
		b["pos"]=_deser_pos(b["pos"])
		b["tile"]=Vector2i(int(b["tile"][0]),int(b["tile"][1]))
		b["id"]=int(b["id"]); b["tribe"]=int(b["tribe"]); b["level"]=int(b["level"])
		if not b.has("upgrading"): b["upgrading"]=false
		if not b.has("upgrade_progress"): b["upgrade_progress"]=0.0
	for f in fields: f["pos"]=_deser_pos(f["pos"])
	for g in graves: g["pos"]=_deser_pos(g["pos"])
	for t in traps:
		t["pos"]=_deser_pos(t["pos"]); t["animal"]=int(t.get("animal",-1))
		if not t.has("id"): t["id"]=next_id; next_id+=1
		else: t["id"]=int(t["id"])
	selected_list=data.get("selected",[])
	selected_building=int(data.get("selected_building",-1))
	build_mode=""; spell_mode=""
	in_game=true; paused=false
	menu_panel.visible=false; build_panel.visible=false
	camera.position=_deser_pos(data.get("camera",[0,0]))
	var z := float(data.get("zoom",3.0)); camera.zoom=Vector2(z,z)
	_clamp_camera()
	objective_text=_objective_for(level_idx)
	_say("Loaded slot %d"%slot)
	_refresh_minimap(); _refresh_hud(); queue_redraw()

# ---------------------------------------------------------------- input
func _screen_to_world(screen: Vector2) -> Vector2:
	var vp := get_viewport_rect().size
	return camera.position+(screen-vp*0.5)/camera.zoom.x

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_SPACE: _toggle_pause_menu()
			KEY_ESCAPE:
				if in_game: _toggle_pause_menu()
			KEY_1: game_speed=1.0; _say("Speed x1")
			KEY_2: game_speed=2.0; _say("Speed x2")
			KEY_3: game_speed=4.0; _say("Speed x4")
			KEY_F5: save_game(save_slot)
			KEY_F9: load_game(save_slot)
			KEY_B: build_panel.visible=not build_panel.visible
			KEY_Q: _toggle_toolbar()
			KEY_M: _toggle_map()
		return
	if not in_game or menu_panel.visible: return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index==MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			var z:=clampf(roundf(camera.zoom.x)+1,1,6); camera.zoom=Vector2(z,z); _clamp_camera(); queue_redraw()
		elif mb.button_index==MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			var z:=clampf(roundf(camera.zoom.x)-1,1,6); camera.zoom=Vector2(z,z); _clamp_camera(); queue_redraw()
		elif mb.button_index==MOUSE_BUTTON_MIDDLE:
			cam_dragging=mb.pressed; drag_start=mb.position; cam_start=camera.position
		elif mb.button_index==MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if build_mode!="":
					_place_build_mode(get_global_mouse_position())
				else:
					selecting=true; select_start=mb.position; select_now=mb.position
			elif selecting:
				selecting=false
				if select_start.distance_to(mb.position)<6:
					_select_at(get_global_mouse_position())
				else:
					_select_box(_screen_to_world(select_start),_screen_to_world(mb.position))
				queue_redraw()
		elif mb.button_index==MOUSE_BUTTON_RIGHT and mb.pressed:
			build_mode=""
			_order_at(get_global_mouse_position())
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		queue_redraw()  # blue corner cursor follows mouse
		if cam_dragging:
			camera.position=cam_start-(mm.position-drag_start)/camera.zoom.x
			_clamp_camera(); queue_redraw()
		elif selecting:
			select_now=mm.position; queue_redraw()

func _toggle_toolbar() -> void:
	# Q menu (screenshot): parchment bar, yellow BUILD title,
	# 5 square icons, green check / red X corners.
	if not in_game: return
	q_menu_panel.visible = not q_menu_panel.visible
	if q_menu_panel.visible:
		q_menu_title.text = "BUILD"

func _place_build_mode(world: Vector2) -> void:
	var t := _world_to_tile(world)
	if build_mode=="bridge":
		if not _is_water(t.x,t.y):
			_say("Bridge must be on water"); return
		if bridges.has("%d,%d"%[t.x,t.y]):
			_say("Bridge already there"); return
		# Armoury worker builds it; wood paid from store stock.
		var worker := {}
		for v in villagers:
			if v["tribe"]==0 and v["role"]=="armourer" and v["age"]>=12: worker=v
		if worker.is_empty():
			var sel:=_selected_villagers()
			for v in sel:
				if v["age"]>=12: worker=v; break
		if worker.is_empty():
			_say("Select a worker (or assign an armourer) for the bridge"); return
		if not _pay(0,[5,0,0]):
			_say("Bridge needs 5 wood"); return
		_set_task(worker,"bridge",world,-1,"player")
		build_mode=""; return
	if build_mode.begins_with("trap_"):
		var kind: String = build_mode.substr(5)
		if _is_water(t.x,t.y) or _building_at(world)>=0:
			_say(kind.capitalize()+" trap needs open land"); return
		# Original armoury gating rec143/144: net L1, spring L2, pit L3.
		var req := _trap_required_level(kind)
		if _armoury_level(0) < req:
			_say(kind.capitalize()+" trap needs armoury level "+str(req)); return
		# Original trap costs; a worker walks there and places it
		# (tasks 33-35 craft -> 53 -> 27 place), not instant/free.
		var tw := {}
		for v in _selected_villagers():
			if v["age"]>=12: tw=v; break
		if tw.is_empty():
			for v in villagers:
				if v["tribe"]==0 and v["role"]=="armourer" and v["age"]>=12: tw=v; break
		if tw.is_empty():
			_say("Select a worker to place the "+kind+" trap"); return
		if not _pay(0,TRAP_COSTS[kind]):
			var tc: Array = TRAP_COSTS[kind]
			_say(kind.capitalize()+" trap needs %dw %ds %db" % [tc[0],tc[1],tc[2]]); return
		tw["trap_kind"] = kind
		_set_task(tw,"trap",world,-1,"player")
		build_mode=""; _say(tw["name"]+" placing "+kind+" trap"); return
	var d: Dictionary = BUILDINGS[build_mode]
	var reason := _placement_reason(build_mode, t)
	if reason != "":
		_say("Cannot build here: "+reason); return  # keep placing
	if not _pay(0,d["cost"]):
		_say("Need resources! Not enough wood/stone/bones"); return
	var bi := _add_building(build_mode,0,t,1,false)
	build_mode=""
	build_panel.visible=false
	var sel := _selected_villagers()
	if sel.is_empty():
		for v in villagers:
			if v["tribe"]==0 and v["age"]>=14 and sel.size()<3: sel.append(v)
	for v in sel:
		_set_task(v,"build",buildings[bi]["pos"],buildings[bi]["id"])
	_refresh_hud()

func _select_at(world: Vector2) -> void:
	if awaiting_chief:
		var cand := {}
		var bd2 := 24.0
		for v in villagers:
			if v["alive"] and v["tribe"]==0 and v["age"]>=12:
				var dd: float = v["pos"].distance_to(world)
				if dd<bd2: bd2=dd; cand=v
		if not cand.is_empty():
			cand["role"]="chief"; chief_id[0]=cand["id"]; awaiting_chief=false
			_say(cand["name"]+" is the new chief"); return
		_say("SELECT A CHIEF: click an adult villager"); return
	# Trap click: a worker walks there to cage/release the tiger
	# (not instant). Click trapped tiger = cage, caged = release.
	for tr in traps:
		if int(tr["animal"])!=-1 and tr["pos"].distance_to(world)<22:
			var worker := {}
			for v in _selected_villagers():
				if v["age"]>=12: worker=v; break
			if worker.is_empty():
				for v in villagers:
					if v["tribe"]==0 and v["alive"] and v["age"]>=12 and v["task"]=="idle":
						worker=v; break
			if worker.is_empty():
				_say("Select a worker to cage/release the tiger"); return
			if not tr.has("id"): tr["id"]=next_id; next_id+=1
			var act := "cage" if int(tr["animal"])>=0 else "release"
			_set_task(worker,act,tr["pos"],int(tr["id"]),"player")
			_say(worker["name"]+" going to "+act+" the tiger")
			return
	var best := -1; var bd := 18.0
	for v in villagers:
		if v["alive"] and v["tribe"]==0:
			var d: float = v["pos"].distance_to(world)
			if d<bd: bd=d; best=v["id"]
	selected_building=_building_at(world)
	selected_list=[best] if best>=0 else []
	_refresh_hud(); queue_redraw()

func _select_box(a: Vector2, b: Vector2) -> void:
	var rect := Rect2(a,Vector2.ZERO).expand(b)
	selected_list=[]
	for v in villagers:
		if v["alive"] and v["tribe"]==0 and rect.has_point(v["pos"]):
			selected_list.append(v["id"])
	selected_building=-1
	_refresh_hud()

# ---------------------------------------------------------------- HUD
func _refresh_hud() -> void:
	if hud_label == null: return
	if not in_game:
		hud_label.text = "Prehistoric Tribes"
		for k in hud_values.keys(): hud_values[k].text = ""
		info_label.visible = false
		msg_label.text = ""
		if sel_panel: sel_panel.visible = false
		return
	var s: Dictionary = stocks[0]
	# Original order: population x/y, berry food, wood, stone, bones.
	hud_values["people"].text = "%d/%d" % [_count_tribe(0), _housing_cap(0)]
	hud_values["food"].text = str(int(s["food"]))
	hud_values["wood"].text = str(int(s["wood"]))
	hud_values["stone"].text = str(int(s["stone"]))
	hud_values["bones"].text = str(int(s["bones"]))
	hud_values["cooked"].text = str(int(s["cooked"]))
	hud_values["rice"].text = str(int(s["rice"]))
	var year := int(level_elapsed/60.0)+1
	hud_label.text = "Year %d %s %s x%.0f%s" % [year,_season(),
		"Night" if _is_night() else "Day",game_speed," PAUSED" if paused else ""]
	# Bottom parchment strip always carries message/objective.
	msg_label.text = message if (message!="" and sim_time<message_until) else (objective_text if settings.get("hints",true) else "")
	# Selected panel (frame_159 layout).
	var sel := _selected_villagers()
	var b := _selected_building_dict()
	sel_panel.visible = sel.size()>0 or not b.is_empty()
	if sel.size()==1:
		var v: Dictionary = sel[0]
		sel_refs["row2"].visible = true
		sel_refs["row3"].visible = true
		var kind: String = "child" if v["age"]<12 else "elder" if v["age"]>=55 else \
			"female" if v["gender"]=="F" else "male"
		var frames: Array = villager_frames.get(kind, [])
		if frames.size()==8 and frames[2][0]:
			var at := AtlasTexture.new()
			at.atlas = frames[2][0]
			at.region = Rect2(14,10,22,34)  # head/body crop = portrait
			sel_refs["portrait"].texture = at
		sel_refs["name"].text = str(v["name"]).to_upper()
		sel_refs["hp_label"].text = "♥ %d" % int(v["hp"])
		sel_refs["hp_bar"].value = 100.0*float(v["hp"])/maxf(float(v["max_hp"]),1.0)
		sel_refs["sex_icon"].texture = _load_tex("res://assets_local/icons/gender_%s.png" %
			("female" if v["gender"]=="F" else "male"))
		sel_refs["sex_age"].text = str(int(v["age"]))
		var mood: float = float(v["mood"])
		var mood_name := "mood_very_happy" if mood>=80 else "mood_happy" if mood>=55 else \
			"mood_neutral" if mood>=35 else "mood_sad_orange" if mood>=15 else "mood_angry_red"
		sel_refs["mood_icon"].texture = _load_tex("res://assets_local/icons/%s.png" % mood_name)
		sel_refs["hunger_bar"].value = clampf(float(v["hunger"]),0,100)
		sel_refs["tired_bar"].value = clampf(float(v["tired"]),0,100)
		for sk in SKILL_NAMES:
			sel_refs["skills"][sk].text = str(_skill(v,sk))
		sel_refs["sub"].text = "%s · %s%s%s" % [v["role"], v["task"],
			(" · "+str(v["weapon"])) if str(v["weapon"])!="" else "",
			(" · "+str(v["disease"])) if str(v["disease"])!="" else ""]
	elif sel.size()>1:
		sel_refs["row2"].visible = false
		sel_refs["row3"].visible = false
		sel_refs["portrait"].texture = _load_tex("res://assets_local/icons/gender_male.png")
		sel_refs["name"].text = "%d VILLAGERS" % sel.size()
		sel_refs["hp_label"].text = ""
		sel_refs["hp_bar"].value = 100
		sel_refs["sub"].text = "Right-click land / tree / animal to order"
	elif not b.is_empty():
		sel_refs["row2"].visible = false
		sel_refs["row3"].visible = false
		sel_refs["portrait"].texture = building_tex.get(b["type"]+str(b["level"]), null)
		sel_refs["name"].text = str(BUILDINGS[b["type"]]["label"]).to_upper()
		sel_refs["hp_label"].text = "♥ %d/%d" % [int(b["hp"]), int(b["max_hp"])]
		sel_refs["hp_bar"].value = 100.0*float(b["hp"])/maxf(float(b["max_hp"]),1.0)
		sel_refs["sub"].text = "Level %d · workers %d%s%s%s" % [int(b["level"]),
			_building_occupants(b),
			(" · upgrading %d%%" % int(float(b.get("upgrade_progress",0.0))*100.0)) if b.get("upgrading",false) else "",
			(" · recipe "+RECIPES[b["recipe"]]) if b["type"]=="kitchen" else
			(" · craft "+str(b["craft"])) if b["type"]=="armoury" else "",
			" · NEEDS WORKER !" if _needs_worker(b) else ""]
	var mode_line := ""
	if build_mode!="": mode_line = "Placing: "+build_mode+" (right-click cancel)"
	if spell_mode!="": mode_line = "Spell: "+spell_mode+" — right-click target"
	info_label.visible = mode_line != ""
	info_label.text = mode_line
	if build_info_panel:
		build_info_panel.visible = build_mode != ""
		if build_mode != "":
			if BUILDINGS.has(build_mode):
				var bd: Dictionary = BUILDINGS[build_mode]
				build_info_refs["name"].text = str(bd["label"]).to_upper()
				build_info_refs["desc"].text = str(BUILDING_DESC.get(build_mode,"")) + "\nPLACE THE BUILDING."
				build_info_refs["cost"].text = "Wood %d   Stone %d   Bones %d" % [bd["cost"][0],bd["cost"][1],bd["cost"][2]]
				build_info_refs["thumb"].texture = building_tex.get(build_mode+"1", null)
			else:
				build_info_refs["name"].text = build_mode.to_upper().replace("_"," ")
				build_info_refs["desc"].text = "PLACE THE BUILDING."
				build_info_refs["cost"].text = ""
				build_info_refs["thumb"].texture = new_tex.get(build_mode, null)

func _on_minimap_input(event: InputEvent) -> void:
	# Zisan 29 Dec: click/drag on minimap takes camera to that part.
	if not in_game: return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index==MOUSE_BUTTON_LEFT:
			minimap_dragging = mb.pressed
			if mb.pressed: _minimap_jump(mb.position)
			get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and minimap_dragging:
		_minimap_jump((event as InputEventMouseMotion).position)
		get_viewport().set_input_as_handled()

func _minimap_jump(local_pos: Vector2) -> void:
	var frac := Vector2(clampf(local_pos.x/maxf(minimap.size.x,1.0),0.0,1.0),
		clampf(local_pos.y/maxf(minimap.size.y,1.0),0.0,1.0))
	camera.position = Vector2(frac.x*map_w*TILE_W, frac.y*map_h*TILE_H)
	_clamp_camera()
	_refresh_minimap()
	queue_redraw()

func _refresh_minimap() -> void:
	if not in_game or tile_id.is_empty(): return
	var img := Image.create(map_w,map_h,false,Image.FORMAT_RGB8)
	for y in map_h:
		for x in map_w:
			var i:=y*map_w+x
			var id: int=tile_id[i]
			var col := Color(0.35,0.72,0.22)              # bright grass
			if explored[i]==0: col=Color.BLACK           # unexplored pure black
			elif _is_water(x,y): col=Color(0.10,0.40,0.95)
			elif id>=180 and id<=231: col=Color(0.12,0.45,0.16)
			elif _terrain_cat(id)==1: col=Color(0.82,0.55,0.18)
			elif id>=41 and id<=127: col=Color(0.55,0.52,0.48)
			img.set_pixel(x,y,col)
	for b in buildings:
		if b["hp"]>0:
			var t:=_world_to_tile(b["pos"])
			if explored[t.y*map_w+t.x]:
				# Orange building blocks like the original map screen.
				var bc := Color(0.98,0.55,0.04) if b["tribe"]==0 else Color(0.9,0.3,0.25)
				for dy in 2:
					for dx in 2:
						if t.x+dx<map_w and t.y+dy<map_h:
							img.set_pixel(t.x+dx,t.y+dy,bc)
	for v in villagers:
		if v["alive"]:
			var t:=_world_to_tile(v["pos"])
			if v["tribe"]==0 or explored[t.y*map_w+t.x]:
				img.set_pixel(t.x,t.y,Color.WHITE if v["tribe"]==0 else Color.RED)
	# Camera view rectangle.
	var half := get_viewport_rect().size*0.5/camera.zoom.x
	var tl := _world_to_tile(camera.position-half)
	var br := _world_to_tile(camera.position+half)
	for x in range(tl.x,br.x+1):
		img.set_pixel(x,tl.y,Color(0.2,0.9,0.3)); img.set_pixel(x,br.y,Color(0.2,0.9,0.3))
	for y in range(tl.y,br.y+1):
		img.set_pixel(tl.x,y,Color(0.2,0.9,0.3)); img.set_pixel(br.x,y,Color(0.2,0.9,0.3))
	minimap.texture=ImageTexture.create_from_image(img)

func _toggle_map() -> void:
	if not in_game: return
	map_panel.visible = not map_panel.visible
	if map_panel.visible:
		_refresh_minimap()
		map_view.texture = minimap.texture

func _on_fullmap_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index==MOUSE_BUTTON_LEFT and mb.pressed:
			var frac := Vector2(clampf(mb.position.x/maxf(map_view.size.x,1.0),0.0,1.0),
				clampf(mb.position.y/maxf(map_view.size.y,1.0),0.0,1.0))
			camera.position = Vector2(frac.x*map_w*TILE_W, frac.y*map_h*TILE_H)
			_clamp_camera(); _refresh_minimap(); queue_redraw()
			map_panel.visible = false
			get_viewport().set_input_as_handled()

func _showcase() -> void:
	# Screenshot proof: new buildings/animals beside original ones.
	camera.position=_village_center(0)
	camera.zoom=Vector2(3,3)
	var ct:=Vector2i(int(camera.position.x/TILE_W),int(camera.position.y/TILE_H))
	_add_building("church",0,ct+Vector2i(-12,-8),1,true)
	_add_building("shop",0,ct+Vector2i(-7,-8),1,true)
	_add_building("byre",0,ct+Vector2i(-2,-8),1,true)
	_add_building("low_chief",0,ct+Vector2i(4,-8),1,true)
	_add_building("hut",0,ct+Vector2i(-12,3),1,true)
	_add_building("sanctuary",0,ct+Vector2i(-6,3),1,true)
	var kinds := ["cow","buffalo","goat","goat"]
	for i in kinds.size():
		_add_animal(kinds[i],camera.position+Vector2(-90+i*40,86),0)
	# fix-v10 proof: ONE selected villager (top panel + green ellipse),
	# chief hut bracketed, cloud bubbles, cargo, starburst, spear.
	var crew: Array=[]
	for v in villagers:
		if v["tribe"]==0 and crew.size()<8: crew.append(v)
	var tasks:=["wood","food","rice","cook","marry","pray","herd","train"]
	for i in crew.size():
		crew[i]["pos"]=camera.position+Vector2((i%4-1.5)*46,(i/4)*48-4)
		_set_task(crew[i],tasks[i],crew[i]["pos"]+Vector2(30,10))
		crew[i]["state"]="work"
	if crew.size()>0:
		selected_list=[crew[0]["id"]]
		crew[0]["cargo"]="wood"; crew[0]["cargo_n"]=3
		crew[0]["weapon"]="spear"
	if crew.size()>1:
		crew[1]["thrust_t"]=2.5; crew[1]["thrust_dir"]=Vector2.RIGHT
		crew[1]["weapon"]="spear"
	var chief_i := _find_building(0,"chief_hut")
	if chief_i>=0:
		selected_building = buildings[chief_i]["id"]
		buildings[chief_i]["hp"] = buildings[chief_i]["max_hp"]*0.72
	_add_hit_flash(camera.position+Vector2(70,30))
	hit_flashes[hit_flashes.size()-1]["t"] = -1.75  # visible at shot time
	_add_damage_number(camera.position+Vector2(70,20), 7)
	damage_numbers[damage_numbers.size()-1]["t"] = -1.0
	projectiles.append({"pos":camera.position+Vector2(-70,-30),
		"from":camera.position+Vector2(-130,-10),"to":camera.position+Vector2(60,20),
		"t":-1.55,"flight":0.7,"attacker":crew[0]["id"] if crew.size()>0 else -1,
		"weapon":"spear","tribe":0,"gravity":30,"target_id":-1,"target_kind":"villager"})
	timers["fog"] = 99999.0  # keep the fog proof strip for the shot
	# Fog proof: unexplored black with scallop edge at right (frame_1449).
	for yy in map_h:
		for xx in range(ct.x+8, map_w):
			explored[yy*map_w+xx]=0
	_say("HURDY HAS DIED")
	_refresh_minimap()
	_refresh_hud()

# ---------------------------------------------------------------- drawing
func _draw() -> void:
	if not in_game or tile_id.is_empty():
		draw_rect(Rect2(Vector2.ZERO,get_viewport_rect().size),Color(0.10,0.22,0.12))
		return
	var vp := get_viewport_rect().size/camera.zoom.x
	var origin := camera.position-vp*0.5
	var x0:=clampi(int(origin.x/TILE_W)-2,0,map_w-1)
	var y0:=clampi(int(origin.y/TILE_H)-2,0,map_h-1)
	var x1:=clampi(int((origin.x+vp.x)/TILE_W)+2,0,map_w-1)
	var y1:=clampi(int((origin.y+vp.y)/TILE_H)+4,0,map_h-1)
	for y in range(y0,y1+1):
		for x in range(x0,x1+1):
			var i:=y*map_w+x
			var pos:=Vector2(x*TILE_W,y*TILE_H)
			if explored[i]==0:
				# Unexplored = pure black (original), scalloped edge below.
				draw_rect(Rect2(pos-Vector2(1,1),Vector2(TILE_W+2,TILE_H+2)),Color.BLACK)
				continue
			var id: int=tile_id[i]
			var cat := _terrain_cat(id)
			if cat==1 and id<=134:
				# Organic orange-brown dirt: grass base + wobbled blob
				# (flat tan rectangles were the playtest complaint).
				if tile_tex.has(_variant(0,x,y)):
					draw_texture(tile_tex[_variant(0,x,y)],pos-TILE_ANCHOR,Color(1.05,1.12,0.90))
				var c := pos+Vector2(TILE_W,TILE_H)*0.5
				var dn := 0
				for o2 in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
					var qx: int=x+o2.x; var qy: int=y+o2.y
					if qx>=0 and qy>=0 and qx<map_w and qy<map_h and _terrain_cat(tile_id[qy*map_w+qx])==1:
						dn += 1
				if dn>=3:
					# Interior dirt (Wastelands video): smooth orange
					# ground, not per-tile cobblestone blobs.
					draw_rect(Rect2(pos-Vector2(1,1),Vector2(TILE_W+2,TILE_H+2)),Color(0.76,0.49,0.14))
					if _hash2(x,y,79)%4==0:
						draw_circle(pos+Vector2(_hash2(x,y,80)%17+2,_hash2(x,y,81)%11+2),1.3,Color(0.64,0.41,0.15))
					continue
				var dscale := 0.52 + 0.12*float(dn)
				var pts := PackedVector2Array()
				for k in 10:
					var ang := TAU*float(k)/10.0
					var wob := 0.82 + float(_hash2(x*3+k,y*5-k,77)%40)/100.0
					pts.append(c+Vector2(cos(ang)*15.5*dscale*wob, sin(ang)*11.0*dscale*wob))
				draw_colored_polygon(pts, Color(0.74,0.47,0.13))
				var pts2 := PackedVector2Array()
				for k in 8:
					var ang2 := TAU*float(k)/8.0
					var wob2 := 0.75 + float(_hash2(x-k,y+k,78)%40)/100.0
					pts2.append(c+Vector2(cos(ang2)*10.5*dscale*wob2, sin(ang2)*7.5*dscale*wob2))
				draw_colored_polygon(pts2, Color(0.80,0.53,0.17))
				if _hash2(x,y,79)%5==0:
					draw_circle(c+Vector2(_hash2(x,y,80)%13-6,_hash2(x,y,81)%7-3),1.4,Color(0.62,0.40,0.14))
			elif tile_tex.has(id):
				# Bright saturated grass / bright blue water (frames).
				var mod := Color.WHITE
				if cat==0: mod = Color(1.05,1.14,0.88)
				elif cat==2: mod = Color(0.80,1.00,1.35)
				draw_texture(tile_tex[id],pos-TILE_ANCHOR,mod)
				var h := _hash2(x,y,91)
				if cat==0 and h%23==0:
					# Flower sparkle.
					var fc := pos+Vector2(4+h%14, 4+(h/7)%9)
					draw_circle(fc,1.5,Color(1,0.95,0.55))
					draw_circle(fc+Vector2(3,2),1.1,Color(1,1,1))
				elif cat==2 and h%17==0:
					var wc := pos+Vector2(3+h%13, 5+(h/5)%8)
					draw_line(wc,wc+Vector2(5,0),Color(0.85,0.95,1,0.9),1.2)
			else:
				draw_rect(Rect2(pos,Vector2(TILE_W,TILE_H)),Color(0.36,0.62,0.22))
			# Fog edge: black scallop blobs + dither into explored land.
			for o in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
				var nx: int=x+o.x; var ny: int=y+o.y
				if nx<0 or ny<0 or nx>=map_w or ny>=map_h: continue
				if explored[ny*map_w+nx]==0:
					var ec := pos+Vector2(TILE_W,TILE_H)*0.5+Vector2(o.x*TILE_W*0.5,o.y*TILE_H*0.5)
					draw_circle(ec, 8.5+float(_hash2(x+o.x,y+o.y,93)%5), Color.BLACK)
					draw_circle(ec-Vector2(o.x*7,o.y*6), 4.5, Color.BLACK)
					for di in 4:
						var dp := ec-Vector2(o.x*(11+di*3),o.y*(9+di*3)) + \
							Vector2(float(_hash2(x+di,y,94)%7-3), float(_hash2(x,y+di,95)%7-3))
						draw_rect(Rect2(dp,Vector2(2,2)),Color.BLACK)
			if bridges.has("%d,%d"%[x,y]):
				if new_tex.has("bridge"):
					draw_texture(new_tex["bridge"],pos)
				else:
					draw_rect(Rect2(pos,Vector2(TILE_W,TILE_H)),Color(0.45,0.30,0.16))
	# Resource node amount stage (rec85 [2,4,7,10]/10): dots show
	# how full the node is (<=20/40/70/100%).
	for key in nodes.keys():
		var nd: Dictionary = nodes[key]
		var np := _tile_center(int(nd["x"]),int(nd["y"]))
		if not _visible(np,origin,vp): continue
		var cap := 25.0
		if int(nd["type"])>=1 and int(nd["type"])<=5:
			cap = float(NODE_CAPS[int(nd["type"])-1])
		elif int(nd["type"])==7:
			cap = 15.0
		var frac := clampf(float(nd["amount"])/cap,0.0,1.0)
		var stage := 1 if frac<=0.2 else 2 if frac<=0.4 else 3 if frac<=0.7 else 4
		for di in stage:
			draw_circle(np+Vector2(-6+di*4,6),1.6,Color(1,0.95,0.6,0.9))
	# Rice fields, graves, traps.
	for f in fields:
		if not _visible(f["pos"],origin,vp): continue
		var tex = new_tex.get("rice_ripe" if f["stage"]>=1.0 else "rice_field")
		if tex: draw_texture(tex,f["pos"]-Vector2(11,8))
		else:
			draw_rect(Rect2(f["pos"]-Vector2(11,8),Vector2(22,16)),
				Color(0.75,0.65,0.25) if f["stage"]>=1.0 else Color(0.35,0.65,0.35))
	for g in graves:
		if _visible(g["pos"],origin,vp):
			if new_tex.has("grave"): draw_texture(new_tex["grave"],g["pos"]-Vector2(11,8))
			else: draw_rect(Rect2(g["pos"]-Vector2(5,10),Vector2(10,12)),Color(0.6,0.6,0.6))
	for tr in traps:
		if _visible(tr["pos"],origin,vp):
			var tkind2: String = str(tr.get("kind","pit"))
			if tkind2=="pit" and new_tex.has("trap_pit"): draw_texture(new_tex["trap_pit"],tr["pos"]-Vector2(11,8))
			else:
				draw_circle(tr["pos"],9,Color(0.25,0.18,0.10) if tkind2=="pit" else Color(0.75,0.70,0.45) if tkind2=="net" else Color(0.55,0.35,0.15))
				draw_string(ThemeDB.fallback_font,tr["pos"]+Vector2(-4,-10),tkind2.substr(0,1).to_upper(),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color.WHITE)
	# Buildings sorted by y.
	var bs := buildings.duplicate()
	bs.sort_custom(func(a,b): return a["pos"].y<b["pos"].y)
	for b in bs:
		if b["hp"]<=0 or not _visible(b["pos"],origin,vp): continue
		var d: Dictionary=BUILDINGS[b["type"]]
		var rect:=Rect2(b["tile"].x*TILE_W,b["tile"].y*TILE_H,d["w"]*TILE_W,d["h"]*TILE_H)
		# Sand courtyard + stone ring under the building (frame_630).
		var centre := rect.position+rect.size*0.5
		var sand := PackedVector2Array()
		for k in 18:
			var ang := TAU*float(k)/18.0
			sand.append(centre+Vector2(cos(ang)*(rect.size.x*0.55), sin(ang)*(rect.size.y*0.58+4)))
		draw_colored_polygon(sand, Color(0.85,0.58,0.20,0.55))
		if b["type"]!="tower":
			for k in 16:
				var ang2 := TAU*float(k)/16.0
				var sp := centre+Vector2(cos(ang2)*(rect.size.x*0.55), sin(ang2)*(rect.size.y*0.58+4))
				draw_circle(sp,2.7,Color(0.62,0.62,0.60))
				draw_arc(sp,2.7,0,TAU,10,Color(0.38,0.38,0.36),0.9)
		var tex = building_tex.get(b["type"]+str(b["level"]))
		if b["type"]=="hut" and new_tex.has("long_hut"): tex=new_tex["long_hut"]
		if tex:
			draw_texture_rect(tex,rect,false)
		else:
			draw_rect(rect,Color(0.62,0.48,0.30))
			draw_colored_polygon(PackedVector2Array([
				rect.position+Vector2(-3,10),rect.position+Vector2(rect.size.x/2,-14),
				rect.position+Vector2(rect.size.x+3,10)]),Color(0.72,0.58,0.28))
			draw_rect(Rect2(rect.position+Vector2(rect.size.x/2-5,rect.size.y-18),Vector2(10,18)),Color(0.30,0.20,0.12))
		if not b["built"]:
			draw_rect(rect,Color(1,1,1,0.25))
			draw_rect(Rect2(rect.position+Vector2(0,-8),Vector2(rect.size.x*b["progress"],4)),Color.GREEN)
		if b["fire"]>0:
			draw_circle(b["pos"]+Vector2(0,-18),14,Color(1,0.45,0.1,0.8))
		if b["tribe"]==1:
			draw_circle(rect.position+Vector2(6,4),4,Color.RED)
		elif b["tribe"]==2:
			draw_circle(rect.position+Vector2(6,4),4,Color.BLUE)
		# Campfire + torch posts in the courtyard (original props).
		if b["built"] and b["type"] in ["chief_hut","hut","kitchen","disco","low_chief"]:
			var fp := centre+Vector2(0,rect.size.y*0.42)
			draw_circle(fp,4.5,Color(0.45,0.42,0.40))
			var fl := 3.5+sin(sim_time*11.0+float(b["id"]))*1.2
			draw_circle(fp+Vector2(0,-3),fl,Color(1,0.55,0.12))
			draw_circle(fp+Vector2(0,-5),fl*0.55,Color(1,0.85,0.30))
			for sx in [-1,1]:
				var tp := centre+Vector2(sx*rect.size.x*0.55, rect.size.y*0.30)
				draw_line(tp,tp+Vector2(0,-13),Color(0.40,0.27,0.13),2.0)
				draw_circle(tp+Vector2(0,-15),3.0+sin(sim_time*13.0+sx)*0.7,Color(1,0.65,0.18))
		# Health bar above building (selected or damaged, frame_630).
		if b["id"]==selected_building or b["hp"]<b["max_hp"]:
			var bw := rect.size.x*0.72
			var bp := Vector2(centre.x-bw*0.5, rect.position.y-11)
			draw_rect(Rect2(bp,Vector2(bw,5)),Color(0.08,0.08,0.08))
			var frac := clampf(float(b["hp"])/maxf(float(b["max_hp"]),1.0),0,1)
			draw_rect(Rect2(bp+Vector2(1,1),Vector2((bw-2)*frac,3)),
				Color(0.25,0.85,0.30) if frac>0.25 else Color(0.90,0.25,0.18))
		# Blue corner brackets on the selected building (frame_630).
		if b["id"]==selected_building:
			var r := rect.grow(7)
			var L := 13.0
			for corner in [r.position, r.position+Vector2(r.size.x,0),
					r.position+Vector2(0,r.size.y), r.position+r.size]:
				var dx := L if corner.x<r.position.x+r.size.x*0.5 else -L
				var dy := L if corner.y<r.position.y+r.size.y*0.5 else -L
				draw_line(corner,corner+Vector2(dx,0),Color(0.25,0.65,1.0),2.6)
				draw_line(corner,corner+Vector2(0,dy),Color(0.25,0.65,1.0),2.6)
		# Yellow "!" — building needs a worker (frame_630).
		if _needs_worker(b):
			var ep := Vector2(centre.x, rect.position.y-16+sin(sim_time*4.0)*2.0)
			draw_string_outline(ThemeDB.fallback_font,ep,"!",HORIZONTAL_ALIGNMENT_CENTER,-1,20,6,Color(0.25,0.14,0.04))
			draw_string(ThemeDB.fallback_font,ep,"!",HORIZONTAL_ALIGNMENT_CENTER,-1,20,Color(1,0.85,0.20))
	# Animals.
	for a in animals:
		if not a["alive"] or not _visible(a["pos"],origin,vp): continue
		var tex = animal_tex.get(a["kind"])
		# Original walk/idle frames, direction by movement, frame by
		# distance walked (a["walk"] from _move_towards).
		if animal_frames.has(a["kind"]):
			var dirs: Array = animal_frames[a["kind"]]
			var dblock: int = 1 if a["target"].x < a["pos"].x else 0
			if dirs.size()>dblock and dirs[dblock].size()>0:
				var fr: Array = dirs[dblock]
				var fi: int = int(a.get("walk",0.0)/7.0) % fr.size() if a.get("moving",false) else int(sim_time*2.0 + float(a["id"])) % fr.size()
				tex = fr[fi]
		if tex:
			var bob := -1.5 if a.get("moving",false) and int(a.get("walk",0.0)/7.0)%2==0 else 0.0
			draw_texture(tex,a["pos"]-Vector2(tex.get_width()/2,tex.get_height()-4+bob))
		else:
			var col := Color(0.85,0.55,0.20) if a["kind"] in ["tiger","saber"] else \
				Color(0.92,0.90,0.85) if a["kind"]=="cow" else Color(0.55,0.45,0.35)
			draw_circle(a["pos"]+Vector2(0,-7),8,col)
			draw_circle(a["pos"]+Vector2(9,-11),4,col)
		if a["caged"] and new_tex.has("cage"):
			draw_texture(new_tex["cage"],a["pos"]-Vector2(16,20))
	# Villagers sorted by y, floating task icon above head (original).
	var vs := villagers.duplicate()
	vs.sort_custom(func(a,b): return a["pos"].y<b["pos"].y)
	for v in vs:
		if not v["alive"] or not _visible(v["pos"],origin,vp): continue
		var p: Vector2=v["pos"]
		var task: String=v["task"]
		# Courtyard workers stay VISIBLE inside the building yard
		# (original video), task icon above head as usual.
		# Ground shadow + green selection ellipse (frame_159).
		draw_set_transform(p+Vector2(0,1),0,Vector2(1,0.42))
		draw_circle(Vector2.ZERO,7,Color(0,0,0,0.22))
		if v["id"] in selected_list:
			draw_circle(Vector2.ZERO,10,Color(0.35,1,0.30,0.28))
			draw_arc(Vector2.ZERO,10,0,TAU,28,Color(0.35,1,0.30),1.6)
		draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
		var kind: String = "child" if v["age"]<12 else "elder" if v["age"]>=55 else \
			"female" if v["gender"]=="F" else "male"
		var frames: Array=villager_frames.get(kind,[])
		var drawn := false
		if frames.size()==8:
			# Working villagers animate too (chop/build/craft cycle),
			# facing their target; throwers lean into the throw.
			var working: bool = v["state"]=="work" and task not in ["sleep","eat","idle","move"]
			if working:
				v["dir"] = _dir_of(v["target_pos"]-p) if v["target_pos"].distance_to(p)>4.0 else v["dir"]
			var frame := int(v["walk"]/5.5)%4 if v["state"]=="go" else \
				int(sim_time*5.0 + float(v["id"]))%4 if working else 0
			var tex: Texture2D=frames[v["dir"]][frame]
			if tex:
				var mod := Color.WHITE
				if v["disease"]=="red": mod=Color(1,0.45,0.45)
				elif v["disease"]=="tree": mod=Color(0.55,0.9,0.55)
				elif v["skin"]=="black": mod=Color(0.72,0.60,0.52)
				if v["tribe"]==1: mod=mod*Color(1,0.82,0.82)
				# Small vs buildings + walk bob (original proportions).
				var bob := -1.4 if (v["state"]=="go" and frame%2==0) else 0.0
				draw_texture_rect(tex,Rect2(p-Vector2(21,37+bob*-1.0),Vector2(42,42)),false,mod)
				drawn=true
		if not drawn:
			draw_circle(p+Vector2(0,-18),4,Color(0.85,0.62,0.42))
			draw_rect(Rect2(p.x-4,p.y-14,8,14),Color(0.55,0.35,0.20))
		if v["role"]=="chief":
			draw_circle(p+Vector2(0,-30),3,Color(1,0.85,0.2))
		# Floating task icon above head, original position.
		if task not in ["idle","move",""]:
			# Thought-bubble CLOUD with icon (frame_159), not a disc.
			var ip := p+Vector2(8,-36)
			var icon_task: String = task
			if task=="deposit" and str(v.get("cargo","")) in icon_tex:
				icon_task = str(v["cargo"])
			var cloud := Color(0.88,0.96,1.0,0.95)
			var edge := Color(0.45,0.75,0.95,0.95)
			draw_circle(p+Vector2(3,-26),1.7,cloud)
			draw_circle(p+Vector2(5,-30),2.4,cloud)
			for off in [Vector2(-4.5,0.5),Vector2(4.5,0.5),Vector2(-2.5,-3.5),Vector2(2.5,-3.5),Vector2(0,2),Vector2(0,-1)]:
				draw_circle(ip+off,4.4,edge)
			for off in [Vector2(-4.5,0.5),Vector2(4.5,0.5),Vector2(-2.5,-3.5),Vector2(2.5,-3.5),Vector2(0,2),Vector2(0,-1)]:
				draw_circle(ip+off,3.6,cloud)
			if icon_tex.has(icon_task):
				var it: Texture2D=icon_tex[icon_task]
				draw_texture_rect(it,Rect2(ip-Vector2(4.5,4.5),Vector2(9,9)),false)
			else:
				var glyph: String=TASK_ICON.get(task,"?")
				draw_string(ThemeDB.fallback_font,ip+Vector2(-2,3),glyph,
					HORIZONTAL_ALIGNMENT_LEFT,-1,9,Color(0.15,0.15,0.15))
		if v["state"]=="work" and task in ["wood","stone","food","meat","bones","build","craft"]:
			# Swinging tool + chips so chopping/work reads clearly.
			var sw := sin(sim_time*9.0 + float(v["id"]))
			var hand := p+Vector2(7,-20)
			var tip := hand + Vector2(9+sw*5, -6+absf(sw)*9)
			draw_line(hand,tip,Color(0.42,0.28,0.12),2.0)
			draw_circle(tip,2.4,Color(0.6,0.58,0.52))
			for ci in 3:
				var ph := fmod(sim_time*2.2 + float(ci)*0.37 + float(v["id"])*0.1, 1.0)
				draw_circle(p+Vector2(12+ph*10,-8-ph*12+ph*ph*16),1.5,Color(0.75,0.6,0.35,1.0-ph))
		if float(v.get("throw_t",0.0))>0.0:
			v["throw_t"] = float(v["throw_t"]) - 0.016
			var tp := p+Vector2(8,-26)
			draw_line(tp,tp+Vector2(10,-8),Color(0.42,0.28,0.12),2.2)
		# Carried item visible in hands.
		if int(v.get("cargo_n",0))>0 and str(v.get("cargo",""))!="":
			var hand2 := p+Vector2(6,-13)
			draw_circle(hand2,4.2,Color(0.62,0.45,0.24))
			if icon_tex.has(str(v["cargo"])):
				draw_texture_rect(icon_tex[str(v["cargo"])],Rect2(hand2-Vector2(5,5),Vector2(10,10)),false)
		# Weapon in hand; spear thrusts horizontally in melee.
		if float(v.get("thrust_t",0.0))>0.0:
			v["thrust_t"] = float(v["thrust_t"]) - 0.016
			var td: Vector2 = v.get("thrust_dir",Vector2.RIGHT)
			var th := p+Vector2(0,-16)
			draw_line(th-td*6,th+td*20,Color(0.42,0.28,0.12),2.4)
			draw_line(th+td*20,th+td*26,Color(0.88,0.88,0.82),2.8)
		elif str(v.get("weapon",""))!="" and task in ["fight","hunt","guard","train","scout"]:
			var wd := Vector2(1,0.12) if v["dir"] in [0,1,7] else Vector2(-1,0.12) if v["dir"] in [3,4,5] else Vector2(0.7,0.35)
			var wh := p+Vector2(wd.x*5,-15)
			if v["weapon"]=="bow":
				draw_arc(wh+wd*4,8,-1.2,1.2,12,Color(0.42,0.28,0.12),1.8)
			elif v["weapon"] in ["club","bone mace","tomahawk","stone axe","torch"]:
				draw_line(wh,wh+wd*11+Vector2(0,-4),Color(0.42,0.28,0.12),2.6)
				draw_circle(wh+wd*12+Vector2(0,-5),3.0,Color(0.60,0.50,0.38))
			else:
				draw_line(wh-wd*7,wh+wd*13,Color(0.42,0.28,0.12),2.2)
				draw_line(wh+wd*13,wh+wd*18,Color(0.88,0.88,0.82),2.6)
		# "!" speech bubble: hungry / unhappy / fleeing (live).
		if v["tribe"]==0 and (float(v["hunger"])<20.0 or float(v["mood"])<25.0 or task=="flee"):
			var bp2 := p+Vector2(-13,-44+sin(sim_time*4.0+float(v["id"]))*1.5)
			draw_circle(bp2,6.5,Color(0.95,0.97,1.0,0.95))
			draw_circle(bp2+Vector2(3,6),2.0,Color(0.95,0.97,1.0,0.95))
			draw_string(ThemeDB.fallback_font,bp2+Vector2(-1.5,4),"!",
				HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color(0.85,0.15,0.10))
		if v["hp"]<v["max_hp"]*0.6:
			draw_rect(Rect2(p+Vector2(-8,-30),Vector2(16,3)),Color(0.4,0,0))
			draw_rect(Rect2(p+Vector2(-8,-30),Vector2(16*v["hp"]/v["max_hp"],3)),Color.GREEN)
	# Projectiles in flight (parabola) + floating damage numbers.
	for pr in projectiles:
		var pp: Vector2 = pr["pos"]
		# Spear/arrow aligned to its arc (velocity incl. gravity),
		# shaft + head + fletching, ground shadow below.
		var f: float = clampf(float(pr["t"])/float(pr["flight"]),0.0,1.0)
		var vel: Vector2 = (pr["to"]-pr["from"]) + Vector2(0,-float(pr["gravity"])*1.6*(1.0-2.0*f))
		var dirv: Vector2 = vel.normalized()
		var ground: Vector2 = pr["from"].lerp(pr["to"],f) + Vector2(0,10)
		draw_circle(ground,3.0,Color(0,0,0,0.25))
		if pr["weapon"] in ["tomahawk","stone axe"]:
			# Video 42:25: thrown axes fly as spinning pale discs.
			var spin := float(pr["t"])*22.0
			var disc := PackedVector2Array()
			for k in 14:
				var ang := TAU*float(k)/14.0
				disc.append(pp+Vector2(cos(ang)*9.0,sin(ang)*3.4).rotated(spin))
			draw_colored_polygon(disc,Color(0.88,0.84,0.72))
			draw_circle(pp,2.0,Color(0.45,0.32,0.16))
		elif pr["weapon"] in ["stone","sling"]:
			draw_circle(pp,2.6,Color(0.55,0.52,0.48))
		else:
			draw_line(pp-dirv*13,pp+dirv*7,Color(0.42,0.28,0.12),2.2)
			draw_line(pp+dirv*7,pp+dirv*11,Color(0.85,0.85,0.80),2.6)  # head
			var perp := Vector2(-dirv.y,dirv.x)
			draw_line(pp-dirv*13,pp-dirv*16+perp*3,Color(0.9,0.85,0.7),1.6)
			draw_line(pp-dirv*13,pp-dirv*16-perp*3,Color(0.9,0.85,0.7),1.6)
	# White starburst hit flash (frame_1449 combat).
	for hf in hit_flashes:
		var ft: float = clampf(float(hf["t"])/0.30,0.0,1.0)
		var r_out := 9.0+13.0*ft
		var star := PackedVector2Array()
		for k in 16:
			var ang := TAU*float(k)/16.0
			var rr := r_out if k%2==0 else r_out*0.42
			star.append(hf["pos"]+Vector2(cos(ang)*rr,sin(ang)*rr))
		draw_colored_polygon(star,Color(1,0.92,0.55,0.95*(1.0-ft)))
		draw_circle(hf["pos"],r_out*0.45,Color(1,1,1,0.98*(1.0-ft)))
	for dn in damage_numbers:
		draw_string_outline(ThemeDB.fallback_font,dn["pos"],str(dn["text"]),
			HORIZONTAL_ALIGNMENT_CENTER,-1,14,5,Color(0.25,0.12,0.04))
		# Video combat: -1 dark, big hits red (-17/-16 at 50:15).
		draw_string(ThemeDB.fallback_font,dn["pos"],str(dn["text"]),
			HORIZONTAL_ALIGNMENT_CENTER,-1,14,
			Color(0.92,0.15,0.08) if float(dn.get("amount",0))>=10.0 else Color(0.15,0.10,0.05))
	# Night: dark-blue tint (never pure black on explored land) with
	# warm light radius around buildings, torches and villagers.
	var na := _night_amount()
	if na > 0.01:
		draw_rect(Rect2(origin,vp),Color(0.04,0.08,0.36,0.46*na))
		for b in buildings:
			if b["hp"]>0 and b["built"] and _visible(b["pos"],origin,vp):
				for ri in 7:
					var rr := 92.0 - ri*12.0 + float(_hash2(int(b["pos"].x),ri,7)%9-4)
					draw_circle(b["pos"]+Vector2(0,-10),rr,Color(1,0.72,0.30,0.020*na))
		for v in villagers:
			if v["alive"] and _visible(v["pos"],origin,vp):
				var lr := 46.0 if v["weapon"]=="torch" else 22.0
				for ri in 4:
					draw_circle(v["pos"]+Vector2(0,-14),lr-ri*8.0,Color(1,0.74,0.34,0.035*na))
	# Blue corner cursor on the mouse tile (live original).
	if in_game and not menu_panel.visible:
		var mp := get_global_mouse_position()
		var mt := _world_to_tile(mp)
		var mr := Rect2(mt.x*TILE_W, mt.y*TILE_H, TILE_W, TILE_H).grow(2)
		var CL := 7.0
		for corner in [mr.position, mr.position+Vector2(mr.size.x,0),
				mr.position+Vector2(0,mr.size.y), mr.position+mr.size]:
			var cdx := CL if corner.x<mr.position.x+mr.size.x*0.5 else -CL
			var cdy := CL if corner.y<mr.position.y+mr.size.y*0.5 else -CL
			draw_line(corner,corner+Vector2(cdx,0),Color(0.20,0.55,1.0),2.2)
			draw_line(corner,corner+Vector2(0,cdy),Color(0.20,0.55,1.0),2.2)
	# Drag box.
	if selecting and select_start.distance_to(select_now)>=6:
		var a:=_screen_to_world(select_start); var b:=_screen_to_world(select_now)
		var rect:=Rect2(a,Vector2.ZERO).expand(b)
		draw_rect(rect,Color(0.4,1,0.3,0.15))
		draw_rect(rect,Color(0.4,1,0.3),false,1.0)

func _visible(p: Vector2, origin: Vector2, vp: Vector2) -> bool:
	return p.x>origin.x-70 and p.y>origin.y-70 and p.x<origin.x+vp.x+70 and p.y<origin.y+vp.y+70

extends Node2D
## Prehistoric Tribes — complete private rewrite for Zisan (personal fun/education).
## Original graphics/logic feel from his JAR (assets_local/, gitignored, BYOG),
## plus every change in docs/PLAN.md. English only, desktop mouse, single player.
## Maps 4x in both dimensions, scrolling camera, no population limit.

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
	"armoury":{"label":"Armoury","w":3,"h":2,"hp":[40,55,70],"cost":[10,5,0],"up":[20,10,0],"worker":3},
	"training":{"label":"Training","w":5,"h":4,"hp":[70,100,110],"cost":[15,15,0],"up":[40,30,0],"worker":7},
	"hut":{"label":"Hut (10)","w":4,"h":2,"hp":[25,40,90],"cost":[5,10,0],"up":[15,5,0],"worker":3},
	"chief_hut":{"label":"Chief's Hut","w":4,"h":4,"hp":[120,130,140],"cost":[50,50,0],"up":[30,20,0],"worker":5},
	"kitchen":{"label":"Kitchen","w":4,"h":3,"hp":[60,80,90],"cost":[10,20,0],"up":[30,20,0],"worker":5},
	"store":{"label":"Store","w":3,"h":3,"hp":[50,70,90],"cost":[18,18,0],"up":[25,20,0],"worker":5},
	"disco":{"label":"Disco","w":5,"h":4,"hp":[90,110,120],"cost":[10,25,0],"up":[30,25,0],"worker":6},
	"sanctuary":{"label":"Sanctuary","w":3,"h":3,"hp":[50,60,90],"cost":[10,0,10],"up":[0,20,10],"worker":3},
	"nursery":{"label":"Nursery","w":4,"h":4,"hp":[40,50,90],"cost":[10,5,0],"up":[20,10,0],"worker":3},
	"tower":{"label":"Tower","w":1,"h":1,"hp":[50,70,90],"cost":[10,10,0],"up":[10,10,0],"worker":2},
	"church":{"label":"Church","w":3,"h":4,"hp":[60,80,100],"cost":[20,15,0],"up":[25,20,0],"worker":3},
	"shop":{"label":"Shop","w":3,"h":3,"hp":[50,70,90],"cost":[15,10,0],"up":[20,15,0],"worker":3},
	"byre":{"label":"Byre","w":4,"h":3,"hp":[40,60,80],"cost":[15,5,0],"up":[20,10,0],"worker":3},
	"low_chief":{"label":"Low Chief House","w":3,"h":3,"hp":[80,100,120],"cost":[30,25,0],"up":[25,20,0],"worker":4},
}
const BUILD_ORDER := ["hut","chief_hut","low_chief","store","kitchen","armoury",
	"training","tower","disco","sanctuary","nursery","church","shop","byre"]
const SETUP_TYPE := {0:"armoury",1:"training",2:"hut",3:"chief_hut",4:"kitchen",
	5:"training",6:"store",7:"disco",8:"sanctuary",9:"training",10:"nursery",11:"tower"}
const WEAPONS := {
	"club":{"cost":[5,0,0],"dmg":3,"range":14},"stone":{"cost":[0,1,0],"dmg":2,"range":90},
	"spear":{"cost":[5,2,0],"dmg":5,"range":60},"stone axe":{"cost":[4,4,0],"dmg":6,"range":14},
	"bone mace":{"cost":[5,0,3],"dmg":7,"range":14},"tomahawk":{"cost":[4,0,4],"dmg":6,"range":70},
	"bow":{"cost":[4,0,0],"dmg":5,"range":130},"shield":{"cost":[4,0,0],"dmg":1,"range":14},
	"bone knife":{"cost":[0,0,2],"dmg":4,"range":14},"sling":{"cost":[1,1,0],"dmg":3,"range":110},
	"torch":{"cost":[2,0,0],"dmg":3,"range":14},"bamboo spear":{"cost":[3,1,0],"dmg":5,"range":60},
}
const WAVE_TABLE := [[2,4],[2,4],[2,5],[0,0],[3,6],[3,7],[3,7],[3,7],[3,7],[3,7],[3,7],[3,7]]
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
	"wedding":"<3","funeral":"G","slaughter":"k","restock":"f","idle":"","move":""}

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
	"speed":1.0,"difficulty":0,"fullscreen":false,"language":"English"}
var rng := RandomNumberGenerator.new()
var camera: Camera2D
var tile_tex := {}
var villager_frames := {}
var building_tex := {}
var icon_tex := {}
var animal_tex := {}
var new_tex := {}
var ui_layer: CanvasLayer
var hud_label: Label
var info_label: Label
var menu_panel: PanelContainer
var build_panel: PanelContainer
var minimap: TextureRect
var hud_values := {}
var msg_label: Label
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

func _ready() -> void:
	rng.seed = 2008
	_load_settings()
	_load_assets()
	camera = Camera2D.new()
	camera.zoom = Vector2(4,4)
	add_child(camera)
	camera.make_current()
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	music_player.finished.connect(_next_music)
	_build_ui()
	_show_main_menu()
	_play_music()
	var args := OS.get_cmdline_user_args()
	if "--screenshot" in args or "--shot-day" in args or "--shot-night" in args or "--shot-village" in args:
		start_level(11)
		_showcase()
		if "--shot-night" in args:
			sim_time = 140.0  # deep night in 180s day cycle
			_refresh_hud()
		if "--shot-village" in args:
			camera.zoom = Vector2(4,4)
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
	var icon_map := {"wood":"task_cat13_tree","stone":"task_cat05_stone_pot",
		"food":"task_cat07_basket","fish":"task_cat15_fish","hunt":"task_cat11_animal_head",
		"build":"task_cat10_tent","repair":"task_cat08_axe","cook":"task_cat01_pot",
		"eat":"task_bubble_food_meat","sleep":"task_bubble_sleep_zzz","disco":"task_bubble_happy",
		"marry":"task_bubble_love_hearts","wedding":"task_bubble_love_hearts",
		"heal":"task_bubble_heal_cross","fight":"task_bubble_weapon_club",
		"guard":"task_cat16_eyes","scout":"task_cat16_eyes","train":"task_cat14_spear",
		"craft":"task_cat08_axe","rice":"task_cat06_mushroom","herd":"task_cat11_animal_head",
		"pray":"task_bubble_happy","bury":"task_cat10_tent","funeral":"task_cat10_tent",
		"shop":"task_cat07_basket","bath":"task_cat04_fish_water","spell":"task_bubble_heal_cross",
		"medicine":"task_cat06_mushroom","bridge":"task_cat08_axe","flee":"task_bubble_angry",
		"story":"task_bubble_happy2","quarrel":"task_bubble_angry","steal":"task_cat07_basket",
		"slaughter":"task_cat03_meat","restock":"task_cat15_fish","milk":"task_cat01_pot",}
	for task in TASK_ICON.keys():
		var t := _first_tex(["res://assets_local/icons/%s.png" % icon_map.get(task,""),
			"res://assets_local/icons/task_%s.png" % task,
			"res://assets_local/icons/%s.png" % task])
		if t: icon_tex[task] = t
	for a in ["deer","boar","saber","tiger","small","cow","buffalo","goat"]:
		var t := _first_tex(["res://assets_local/animals/%s.png" % a,
			"res://assets_local/animals/%s_idle_a_d0_f0.png" % a,
			"res://assets_local/animals/saber_idle_a_d0_f0.png" if a=="tiger" else "",
			"res://assets_local/new/%s.png" % a])
		if t: animal_tex[a] = t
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

func _build_ui() -> void:
	ui_layer = CanvasLayer.new()
	add_child(ui_layer)
	# Top parchment HUD with original resource icons (original game style).
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	panel.add_theme_stylebox_override("panel", _parchment())
	ui_layer.add_child(panel)
	var hud_row := HBoxContainer.new()
	hud_row.add_theme_constant_override("separation", 10)
	panel.add_child(hud_row)
	var items := [["food","hud_basket_food"],["cooked","hud_cooked_food"],
		["wood","hud_wood_logs"],["stone","hud_stone_pile"],["bones","hud_bones_pile"],
		["rice","task_cat07_basket"],["people","gender_male"]]
	for it in items:
		var tr := TextureRect.new()
		tr.texture = _load_tex("res://assets_local/icons/%s.png" % it[1])
		tr.custom_minimum_size = Vector2(22,22)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hud_row.add_child(tr)
		var val := Label.new()
		val.add_theme_font_size_override("font_size", 18)
		val.add_theme_color_override("font_color", Color(0.25,0.16,0.08))
		hud_row.add_child(val)
		hud_values[it[0]] = val
	hud_label = Label.new()
	hud_label.add_theme_font_size_override("font_size", 18)
	hud_label.add_theme_color_override("font_color", Color(0.25,0.16,0.08))
	hud_row.add_child(hud_label)
	# Selected-villager info, parchment, only when there is something to say.
	info_label = Label.new()
	info_label.position = Vector2(12, 48)
	info_label.add_theme_font_size_override("font_size", 15)
	info_label.add_theme_color_override("font_color", Color(0.25,0.16,0.08))
	info_label.add_theme_stylebox_override("normal", _parchment(Color(0.87,0.74,0.50,0.88)))
	info_label.visible = false
	ui_layer.add_child(info_label)
	# Message line, original style: parchment strip above the action bar.
	msg_label = Label.new()
	msg_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	msg_label.position = Vector2(-320,-92)
	msg_label.size = Vector2(640,30)
	msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg_label.add_theme_font_size_override("font_size", 17)
	msg_label.add_theme_color_override("font_color", Color(0.35,0.12,0.05))
	msg_label.add_theme_stylebox_override("normal", _parchment(Color(0.90,0.78,0.54,0.92)))
	msg_label.visible = false
	ui_layer.add_child(msg_label)
	# Minimap in a parchment frame, above the action bar.
	var mm_frame := PanelContainer.new()
	mm_frame.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	mm_frame.position = Vector2(-196,-244)
	mm_frame.size = Vector2(184,184)
	mm_frame.add_theme_stylebox_override("panel", _parchment())
	ui_layer.add_child(mm_frame)
	minimap = TextureRect.new()
	minimap.custom_minimum_size = Vector2(172,172)
	minimap.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	minimap.stretch_mode = TextureRect.STRETCH_SCALE
	minimap.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	minimap.mouse_filter = Control.MOUSE_FILTER_STOP
	minimap.gui_input.connect(_on_minimap_input)
	mm_frame.add_child(minimap)
	# Bottom action bar (visible, parchment).
	var bar_panel := PanelContainer.new()
	bar_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar_panel.offset_top = -52
	bar_panel.offset_bottom = 0
	bar_panel.add_theme_stylebox_override("panel", _parchment())
	ui_layer.add_child(bar_panel)
	var bar := HBoxContainer.new()
	bar.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_theme_constant_override("separation", 4)
	bar_panel.add_child(bar)
	_btn(bar, "Build", func(): build_panel.visible = not build_panel.visible)
	_btn(bar, "Food", func(): _action_order("food"))
	_btn(bar, "Wood", func(): _action_order("wood"))
	_btn(bar, "Stone", func(): _action_order("stone"))
	_btn(bar, "Rice", func(): _action_order("rice"))
	_btn(bar, "Hunt", func(): _action_order("hunt"))
	_btn(bar, "Train", func(): _action_order("train"))
	_btn(bar, "Scout", func(): _action_order("scout"))
	_btn(bar, "Guard", func(): _action_order("guard"))
	_btn(bar, "Marry", func(): _action_order("marry"))
	_btn(bar, "Pray", func(): _action_order("pray"))
	_btn(bar, "Shop", func(): _action_order("shop"))
	_btn(bar, "Disco", func(): _action_order("disco"))
	_btn(bar, "Bath", func(): _action_order("bath"))
	_btn(bar, "Spell", func(): _cycle_spell())
	_btn(bar, "Pause", func(): _toggle_pause_menu())
	for c in bar.get_children():
		if c is Button:
			_style_btn(c)
			var key: String = c.text.to_lower()
			if icon_tex.has(key):
				c.icon = icon_tex[key]; c.expand_icon = true
			elif key=="build" and icon_tex.has("build"):
				c.icon = icon_tex["build"]; c.expand_icon = true
	# Build panel
	build_panel = PanelContainer.new()
	build_panel.position = Vector2(12, 150)
	build_panel.visible = false
	build_panel.add_theme_stylebox_override("panel", _parchment())
	ui_layer.add_child(build_panel)
	var bv := VBoxContainer.new()
	build_panel.add_child(bv)
	var bl := Label.new()
	bl.text = "Build (click, then click land)"
	bl.add_theme_color_override("font_color", Color(0.25,0.16,0.08))
	bv.add_child(bl)
	var bgrid := GridContainer.new()
	bgrid.columns = 2
	bv.add_child(bgrid)
	for bname in BUILD_ORDER:
		var d: Dictionary = BUILDINGS[bname]
		var bb := _btn(bgrid, "%s\n%dw %ds %db" % [d["label"], d["cost"][0], d["cost"][1], d["cost"][2]],
			func(): build_mode = bname; _say("Place: " + d["label"]))
		var btex: Texture2D = building_tex.get(bname+"1")
		if bname=="hut" and new_tex.has("long_hut"): btex = new_tex["long_hut"]
		if btex:
			bb.icon = btex
			bb.expand_icon = true
			bb.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			bb.custom_minimum_size = Vector2(190,52)
	var bridge_btn := _btn(bv, "Bridge (armoury worker)", func(): build_mode = "bridge"; _say("Click water for bridge"))
	if new_tex.has("bridge"): bridge_btn.icon = new_tex["bridge"]; bridge_btn.expand_icon = true
	var trap_btn := _btn(bv, "Tiger pit trap", func(): build_mode = "trap"; _say("Click jungle path for pit trap"))
	if new_tex.has("trap_pit"): trap_btn.icon = new_tex["trap_pit"]; trap_btn.expand_icon = true
	_btn(bv, "Upgrade selected building", func(): _upgrade_selected())
	_btn(bv, "Repair selected building", func(): _repair_selected())
	_btn(bv, "Recipe: next", func(): _cycle_recipe())
	_btn(bv, "Craft weapon: next", func(): _cycle_craft())
	for c in bv.get_children():
		if c is Button: _style_btn(c)
	menu_panel = PanelContainer.new()
	menu_panel.set_anchors_preset(Control.PRESET_CENTER)
	menu_panel.add_theme_stylebox_override("panel", _parchment())
	ui_layer.add_child(menu_panel)

func _menu_box(title: String) -> VBoxContainer:
	for c in menu_panel.get_children():
		c.queue_free()
	menu_panel.visible = true
	var v := VBoxContainer.new()
	menu_panel.add_child(v)
	var l := Label.new()
	l.text = title
	l.add_theme_font_size_override("font_size", 30)
	v.add_child(l)
	return v

func _show_main_menu() -> void:
	in_game = false
	paused = false
	var v := _menu_box("PREHISTORIC TRIBES")
	_btn(v, "Campaign (12 levels, all unlocked)", func(): _show_level_menu(false))
	_btn(v, "Custom Game (custom maps)", func(): _show_level_menu(true))
	_btn(v, "Load Game", func(): _show_save_menu(false))
	_btn(v, "Options / Settings", func(): _show_options())
	_btn(v, "Help", func(): _show_help())
	_btn(v, "About", func(): _show_about())
	_btn(v, "Quit", func(): get_tree().quit())
	_refresh_hud()

func _show_level_menu(custom: bool = false) -> void:
	# Campaign maps and Custom maps are separate lists (Zisan 29 Dec).
	var v := _menu_box("Custom Game" if custom else "Campaign")
	var grid := GridContainer.new()
	grid.columns = 2
	v.add_child(grid)
	var idxs: Array = range(8,20) if custom else range(0,12)
	for n in idxs.size():
		var i: int = idxs[n]
		var lv: Dictionary = LEVELS[i]
		_btn(grid, "%d. %s — %s" % [n+1, lv["name"], lv["kind"]],
			func(): start_level(i))
	_btn(v, "Back", func(): _show_main_menu())

func _show_options() -> void:
	var v := _menu_box("Options")
	_btn(v, "Music: %s" % ("On" if settings["music"] else "Off"), func():
		settings["music"] = not settings["music"]; _save_settings(); _play_music(); _show_options())
	_btn(v, "Music volume: %d%%" % int(settings["music_vol"]*100), func():
		settings["music_vol"] = fmod(settings["music_vol"] + 0.25, 1.01)
		_save_settings(); _play_music(); _show_options())
	_btn(v, "Sound: %s" % ("On" if settings["sound"] else "Off"), func():
		settings["sound"] = not settings["sound"]; _save_settings(); _show_options())
	_btn(v, "Sound volume: %d%%" % int(settings["sound_vol"]*100), func():
		settings["sound_vol"] = fmod(settings["sound_vol"] + 0.25, 1.01)
		_save_settings(); _show_options())
	_btn(v, "Game speed: x%.1f" % game_speed, func():
		game_speed = 0.5 if game_speed >= 4.0 else game_speed * 2.0
		_save_settings(); _show_options())
	_btn(v, "Difficulty: %s" % ("Hard" if difficulty else "Easy"), func():
		difficulty = 1 - difficulty; _save_settings(); _show_options())
	_btn(v, "Fullscreen: %s" % ("On" if settings["fullscreen"] else "Off"), func():
		settings["fullscreen"] = not settings["fullscreen"]
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN
			if settings["fullscreen"] else DisplayServer.WINDOW_MODE_WINDOWED)
		_save_settings(); _show_options())
	var ll := Label.new()
	ll.text = "Language: English"
	v.add_child(ll)
	_btn(v, "Back", func(): _show_main_menu() if not in_game else _toggle_pause_menu())

func _show_help() -> void:
	var v := _menu_box("Help")
	var l := Label.new()
	l.text = "Left-click / drag box: select villagers.\nRight-click land, tree, stone, bush, water, animal or building: order.\nBuild button: choose a building, click land. Bridge and tiger trap there too.\nAction bar: gather, rice, hunt, train, scout, guard, marry, pray, shop, disco, bath, spell.\nWASD / screen edge / middle-drag: scroll. Wheel: zoom.\nSpace: pause menu. 1/2/3: speed. F5: save, F9: load. Esc: menu.\nKeep people fed, rested and happy. Chief nearby makes work faster."
	v.add_child(l)
	_btn(v, "Back", func(): _show_main_menu())

func _show_about() -> void:
	var v := _menu_box("About")
	var l := Label.new()
	l.text = "Prehistoric Tribes (2008) — private fan rewrite.\nFor Zisan's personal fun and education only.\nNot open source, not commercial. Original game (c) THQ Wireless / Gear Games."
	v.add_child(l)
	_btn(v, "Back", func(): _show_main_menu())

func _show_save_menu(saving: bool) -> void:
	var v := _menu_box("Save Game" if saving else "Load Game")
	for slot in range(1, 7):
		var exists := FileAccess.file_exists("user://save%d.json" % slot)
		_btn(v, "Slot %d %s" % [slot, "(saved)" if exists else "(empty)"], func():
			save_slot = slot
			if saving: save_game(slot)
			elif exists: load_game(slot)
			menu_panel.visible = false
			paused = false)
	_btn(v, "Back", func(): _show_main_menu() if not in_game else _toggle_pause_menu())

func _toggle_pause_menu() -> void:
	if not in_game:
		return
	if menu_panel.visible and paused:
		menu_panel.visible = false
		paused = false
		return
	paused = true
	var v := _menu_box("Paused")
	_btn(v, "Resume", func(): menu_panel.visible = false; paused = false)
	_btn(v, "Save Game", func(): _show_save_menu(true))
	_btn(v, "Load Game", func(): _show_save_menu(false))
	_btn(v, "Options / Settings", func(): _show_options())
	_btn(v, "Help", func(): _show_help())
	_btn(v, "Main Menu", func(): _show_main_menu())
	_btn(v, "Quit", func(): get_tree().quit())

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
	fish_dead_until = -1.0
	villagers.clear(); animals.clear(); buildings.clear()
	fields.clear(); graves.clear(); traps.clear(); nodes.clear(); bridges.clear()
	selected_list.clear(); selected_building = -1; build_mode = ""; spell_mode = ""
	stocks = [_new_stock(), _new_stock(), _new_stock()]
	chief_id = [-1,-1,-1]
	var lv: Dictionary = LEVELS[idx]
	if int(lv["q"]) >= 0 and _load_original_level(int(lv["q"])):
		pass
	else:
		_generate_themed_map(str(lv.get("theme","kingdoms")))
	_organic_terrain()
	_finish_level_setup()
	camera.zoom = Vector2(4,4)
	_clamp_camera()
	_update_fog()
	_refresh_minimap()
	_refresh_hud()
	_say("%s — %s" % [lv["name"], lv["kind"]])
	queue_redraw()

func _new_stock() -> Dictionary:
	return {"cooked":20,"food":60,"wood":120,"stone":80,"bones":20,"rice":20,
		"fruit":20,"fish":10,"meat":10,"milk":0,"leather":0,"vines":0,"medicine":5,
		"alcohol":0,"weapons":{"club":3,"spear":2}}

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
		for yy in range(b["tile"].y-1, b["tile"].y+int(d["h"])+1):
			for xx in range(b["tile"].x-1, b["tile"].x+int(d["w"])+1):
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
				if adj[2]:
					tile_id[i] = _variant(1,x,y)  # sandy shore by water
				elif h % 9 == 0: tile_id[i] = 95 + h % 20   # flowers
				elif h % 7 == 0: tile_id[i] = 76 + h % 19   # pebbles/dark patch
				elif _hash2(x/7,y/7,31) % 5 == 0 and h % 3 == 0:
					tile_id[i] = _variant(1,x,y)  # dirt patch in grass
				else: tile_id[i] = _variant(0,x,y)
			elif cat == 1:
				if adj[0] and h % 3 == 0: tile_id[i] = _variant(0,x,y)  # grass bites dirt edge
				elif h % 6 == 0: tile_id[i] = 128 + h % 7     # dirt pebbles/texture
				elif h % 11 == 0: tile_id[i] = 76 + h % 19    # dark patch
				else: tile_id[i] = _variant(1,x,y)
			elif cat == 2:
				if adj[0] or adj[1]: tile_id[i] = 166 + h % 7  # shore reeds edge
				elif h % 29 == 0: tile_id[i] = 166 + h % 7     # reeds/lily
				else: tile_id[i] = _variant(2,x,y)

	# Break straight rock/tree columns from 4x scaling: thin edges
	# irregularly, scatter some back as grass/dirt.
	src = tile_id.duplicate()
	for y in range(1,map_h-1):
		for x in range(1,map_w-1):
			var i := y*map_w+x
			var id: int = src[i]
			if protected[i]: continue
			var is_rock := (id>=41 and id<=127)
			var is_tree := (id>=180 and id<=231)
			if not is_rock and not is_tree: continue
			var open_n := 0
			for o in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
				if _terrain_cat(src[(y+o.y)*map_w+x+o.x]) < 3: open_n += 1
			var h := _hash2(x,y,43)
			if open_n>=2 and h%100<38:
				tile_id[i] = _variant(1 if h%3==0 else 0,x,y)
			elif is_rock:
				tile_id[i] = 63 + h % 13 if id<115 else 115 + h % 13
			elif is_tree:
				tile_id[i] = 183 + h % 49
	# Dirt clearing around buildings, as original village ground.
	for b in buildings:
		var d: Dictionary = BUILDINGS[b["type"]]
		for yy in range(b["tile"].y-2, b["tile"].y+int(d["h"])+2):
			for xx in range(b["tile"].x-2, b["tile"].x+int(d["w"])+2):
				if xx<1 or yy<1 or xx>=map_w-1 or yy>=map_h-1: continue
				var i := yy*map_w+xx
				if _terrain_cat(tile_id[i])==0 and _hash2(xx,yy,53)%4!=0:
					tile_id[i] = _variant(1,xx,yy)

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
	for y in oh:
		for x in ow:
			var id := int(tiles[y*ow+x])
			# Directional boundary/shore tiles (9-40) become base terrain at
			# 4x scale; _organic_terrain re-creates organic edges. Keeping
			# them as 4x4 blocks made the checkerboard in playtest video.
			if id >= 9 and id <= 28: id = 0
			elif id >= 29 and id <= 40: id = 6
			for dy in SCALE:
				for dx in SCALE:
					var nid := id
					if id <= 8:
						# Original load jitter, category-preserving: grass
						# must stay grass, dirt dirt, water water.
						nid = _variant(_terrain_cat(id), x*SCALE+dx, y*SCALE+dy)
					tile_id[(y*SCALE+dy)*map_w + x*SCALE+dx] = nid
	var setup: Dictionary = data.get("setup", {})
	# Player carryover levels q1/q6: give a starting village (original carries over).
	var has_player := false
	for e in setup.get("villagers", []):
		if int(e["tribe"]) == 0: has_player = true
	if not has_player:
		_place_village(0, Vector2i(map_w/5, map_h/2), 12, true)
	for e in setup.get("buildings", []):
		var tribe := int(e["tribe"])
		if q == 11 and tribe == 1: continue  # peaceful village per plan
		_add_building(SETUP_TYPE.get(int(e["type"]), "hut"), tribe,
			Vector2i(int(e["x"])*SCALE, int(e["y"])*SCALE), int(e.get("level",1)), true)
	for e in setup.get("villagers", []):
		var tribe := int(e["tribe"])
		if q == 11 and tribe == 1: continue
		_add_villager(tribe, _tile_center(int(e["x"])*SCALE+2, int(e["y"])*SCALE+2),
			int(e.get("age",25)), bool(e.get("weapon_bit",false)))
	for e in setup.get("animals", []):
		_add_animal("tiger", _tile_center(int(e["x"])*SCALE, int(e["y"])*SCALE), -1)
	if q == 3:
		# Zisan design: 10 people, capture enemy land, defend 10 waves.
		while _count_tribe(0) < 10:
			_add_villager(0, _village_center(0) + Vector2(rng.randf_range(-60,60), rng.randf_range(-40,40)), 24, true)
		_say("Capture the enemy land, then survive 10 waves!")
	return true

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
			elif forest.get_noise_2d(x,y) > (0.05 if theme=="tiger" else 0.30):
				id = 183 + _hash2(x,y,7) % 49
			elif n > 0.58: id = 63 + _hash2(x,y,11) % 13
			elif _hash2(x,y,13) % 23 == 0: id = 95 + _hash2(x,y,13) % 20
			tile_id[y*map_w+x] = id
	# Resource nodes sprinkled like original spawn tiles.
	for i in 260:
		var x := rng.randi_range(4,map_w-5); var y := rng.randi_range(4,map_h-5)
		if not _blocked_tile(x,y):
			tile_id[y*map_w+x] = [175,176,175,176][i%4]
	_place_village(0, Vector2i(map_w/6, map_h/2), 16, true)
	if theme != "cattle":
		_place_village(1, Vector2i(map_w*5/6, map_h/2), 16, true)
	else:
		_place_village(1, Vector2i(map_w*5/6, map_h/2), 14, true)
	if theme == "brothers":
		_place_village(2, Vector2i(map_w/2, map_h/6), 14, true)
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
	_register_nodes()
	# Every tribe gets same systems: church/shop/byre/sanctuary/kitchen if missing,
	# livestock, rice fields, roles, chief + low-chief zamindari base.
	for tribe in [0,1,2]:
		if _count_tribe(tribe) == 0: continue
		var c := _village_center(tribe)
		for need in ["church","shop","byre","sanctuary","kitchen","store","armoury","training","disco","nursery"]:
			if _find_building(tribe, need) < 0:
				var off := Vector2i(rng.randi_range(-22,22), rng.randi_range(-18,18))
				var t := _world_to_tile(c) + off
				_clear_area(t, 5)
				_add_building(need, tribe, t, 1, true)
		# Zamindari: low chief house + huts + people, offset from main base.
		if _find_building(tribe, "low_chief") < 0:
			var lt := _world_to_tile(c) + Vector2i(34 if tribe==0 else -38, 26)
			lt.x = clampi(lt.x, 4, map_w-8); lt.y = clampi(lt.y, 4, map_h-8)
			_clear_area(lt, 14)
			_add_building("low_chief", tribe, lt, 1, true)
			_add_building("hut", tribe, lt+Vector2i(5,0), 1, true)
			_add_building("store", tribe, lt+Vector2i(-5,2), 1, true)
			for i in 6:
				_add_villager(tribe, _tile_center(lt.x,lt.y)+Vector2(rng.randf_range(-50,50),rng.randf_range(-35,35)), rng.randi_range(16,40), i%3==0)
		for kind in ["cow","cow","buffalo","goat","goat","goat"]:
			_add_animal(kind, c+Vector2(rng.randf_range(-120,120), rng.randf_range(50,110)), tribe)
		for i in 4:
			fields.append({"pos":c+Vector2(-140+i*26, 90),"stage":rng.randf_range(0.2,0.9),"tribe":tribe,"cursed":false})
		_assign_roles(tribe)
	# Wild animals respawn homes in jungle.
	for i in 18:
		var p := _random_land()
		_add_animal(["deer","boar","deer","boar","tiger"][i%5], p, -1)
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
	# Chief: oldest strong adult; chief child inherits later.
	var chief: Dictionary = adults[0]
	for v in adults:
		if v["age"] > chief["age"]: chief = v
	chief["role"] = "chief"; chief["chief_child"] = true
	chief_id[tribe] = chief["id"]
	var roles := ["cook","father","shaman","shaman_helper","herdsman","armourer","dj","guard","scout"]
	for i in roles.size():
		if i+1 < adults.size():
			var v: Dictionary = adults[(i+1) % adults.size()]
			if v["role"] == "villager":
				v["role"] = roles[i]
	# Low chief for zamindari.
	for v in adults:
		if v["role"]=="villager":
			v["role"] = "low_chief"; break
	# Marry some adults so families exist from start.
	var males: Array = []; var females: Array = []
	for v in adults:
		if v["role"] in ["father"]: continue
		(males if v["gender"]=="M" else females).append(v)
	for i in mini(males.size(), females.size()):
		if i % 2 == 0:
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

func _add_building(bname: String, tribe: int, tile: Vector2i, lvl: int, done: bool) -> int:
	var d: Dictionary = BUILDINGS[bname]
	tile.x = clampi(tile.x, 1, map_w-int(d["w"])-1)
	tile.y = clampi(tile.y, 1, map_h-int(d["h"])-1)
	var hp: float = d["hp"][clampi(lvl,1,3)-1]
	buildings.append({"id":next_id,"type":bname,"tribe":tribe,"tile":tile,
		"pos":_tile_center(tile.x+int(d["w"])/2, tile.y+int(d["h"])/2),
		"level":lvl,"hp":hp if done else hp*0.15,"max_hp":hp,"built":done,
		"progress":1.0 if done else 0.0,"recipe":0,"craft":"spear","fire":0.0,"base":0})
	next_id += 1
	return buildings.size()-1

func _add_villager(tribe: int, pos: Vector2, age: int, armed: bool) -> Dictionary:
	var gender := "M" if rng.randf()<0.5 else "F"
	var v := {"id":next_id,"tribe":tribe,"pos":pos,"target":pos,"task":"idle",
		"state":"idle","timer":0.0,"name":(NAMES_M if gender=="M" else NAMES_F)[rng.randi()%20],
		"gender":gender,"age":float(age),"skin":"white" if rng.randf()<0.5 else "black",
		"hp":60.0+age,"max_hp":60.0+age,"mood":75.0,"hunger":80.0,"tired":80.0,
		"role":"villager","weapon":"spear" if armed else "","shield":false,
		"skill":rng.randi_range(1,4),"cargo":"","cargo_n":0,"spouse":-1,"spouses":[],
		"family":rng.randi_range(1,8),"home_id":-1,"inside":-1,"disease":"","disease_t":0.0,"pregnant":0.0,
		"dir":2,"walk":0.0,"alive":true,"chief_child":false,"friend":-1,"pride":0.0,
		"target_id":-1,"target_pos":pos,"repeat":"","home":pos,"cooldown":0.0}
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
		for v in villagers:
			if v["tribe"]==a["tribe"] and v["alive"] and (v["family"]==a["family"] or v["task"]=="idle"):
				_set_task(v,"wedding",p+Vector2(rng.randf_range(-50,50),rng.randf_range(-30,30)))
		if a["tribe"]==0: _say("%s married %s" % [a["name"],b["name"]])

# ---------------------------------------------------------------- orders
func _set_task(v: Dictionary, task: String, pos: Vector2, target_id: int = -1) -> void:
	if not v["alive"]: return
	if v["mood"] < 10.0 and task not in ["eat","sleep","disco","idle"]:
		if v["tribe"]==0: _say(v["name"] + " refuses: mood too low")
		return
	v["task"] = task
	v["inside"] = -1
	v["target_pos"] = pos
	v["target"] = pos
	v["target_id"] = target_id
	v["state"] = "go"
	v["timer"] = 0.0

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
	var want := "chief_hut" if v["role"]=="chief" else "hut"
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

func _action_order(action: String) -> void:
	var sel := _selected_villagers()
	if sel.is_empty():
		_say("Select villagers first")
		return
	for v in sel:
		match action:
			"food","wood","stone":
				var p := _find_resource(v["pos"], action)
				_set_task(v, action, p)
				v["repeat"] = action
			"rice":
				v["role"] = "farmer"
				_set_task(v,"rice",_nearest_field(v))
				v["repeat"] = "rice"
			"hunt":
				var a := _nearest_animal(v["pos"], -1)
				if not a.is_empty(): _set_task(v,"hunt",a["pos"],a["id"])
			"train":
				var b := _nearest_building(0,"training",v["pos"])
				if not b.is_empty(): _set_task(v,"train",b["pos"],b["id"])
			"scout":
				v["role"]="scout"; _set_task(v,"scout",_village_center(0))
			"guard":
				v["role"]="guard"; _set_task(v,"guard",v["pos"])
			"marry":
				_try_marry(v)
			"pray":
				var b := _nearest_building(0,"church",v["pos"])
				if not b.is_empty(): _set_task(v,"pray",b["pos"],b["id"])
			"shop":
				var b := _nearest_building(0,"shop",v["pos"])
				if not b.is_empty(): _set_task(v,"shop",b["pos"],b["id"])
			"disco":
				var b := _nearest_building(0,"disco",v["pos"])
				if not b.is_empty(): _set_task(v,"disco",b["pos"],b["id"])
			"bath":
				_set_task(v,"bath",_nearest_water(v["pos"]))
	_refresh_hud()

func _try_marry(v: Dictionary) -> bool:
	if v["age"] < 14 or v["role"]=="father": return false
	if v["gender"]=="M" and v["spouses"].size()>=3: return false
	if v["gender"]=="F" and v["spouses"].size()>=1: return false
	var best := {}; var bd := 1e18
	for o in villagers:
		if o["tribe"]!=v["tribe"] or not o["alive"] or o["id"]==v["id"]: continue
		if o["gender"]==v["gender"] or o["age"]<14 or o["role"]=="father": continue
		if o["gender"]=="F" and o["spouses"].size()>=1: continue
		if o["gender"]=="M" and o["spouses"].size()>=3: continue
		var d: float = v["pos"].distance_squared_to(o["pos"])
		if d<bd: bd=d; best=o
	if best.is_empty(): return false
	_marry(v,best,true)
	return true

func _find_resource(pos: Vector2, kind: String) -> Vector2:
	var t := _world_to_tile(pos)
	var best := pos; var bd := 1e18
	for y in range(maxi(1,t.y-90), mini(map_h-1,t.y+90)):
		for x in range(maxi(1,t.x-90), mini(map_w-1,t.x+90)):
			var id: int = tile_id[y*map_w+x]
			var ok := false
			if kind=="wood": ok = id>=180 and id<=231
			elif kind=="stone": ok = (id>=63 and id<=75) or (id>=115 and id<=127)
			elif kind=="food": ok = id==175 or id==176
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

func _cycle_craft() -> void:
	var b := _selected_building_dict()
	if b.is_empty() or b["type"]!="armoury":
		_say("Select an armoury first"); return
	var keys := WEAPONS.keys()
	b["craft"] = keys[(keys.find(b["craft"])+1)%keys.size()]
	_say("Craft: " + str(b["craft"]))

func _selected_building_dict() -> Dictionary:
	if selected_building>=0 and selected_building<buildings.size():
		return buildings[selected_building]
	return {}

func _upgrade_selected() -> void:
	var b := _selected_building_dict()
	if b.is_empty() or b["tribe"]!=0: _say("Select your building"); return
	if int(b["level"])>=3: _say("Already level 3"); return
	var cost: Array = BUILDINGS[b["type"]]["up"]
	if not _pay(0,cost): _say("Not enough wood/stone/bones"); return
	b["level"] = int(b["level"])+1
	b["max_hp"] = BUILDINGS[b["type"]]["hp"][int(b["level"])-1]
	b["hp"] = b["max_hp"]
	_say("Upgraded to level %d" % b["level"])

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
	# Spell target first.
	if spell_mode != "":
		_cast_spell(0, spell_mode, world)
		spell_mode = ""
		return
	# Enemy villager / animal / building / resource tile / move.
	var enemy := {}; var ed := 34.0
	for v in villagers:
		if v["alive"] and v["tribe"]!=0 and v["pos"].distance_to(world)<ed:
			ed = v["pos"].distance_to(world); enemy=v
	var animal := {}; var ad := 44.0
	for a in animals:
		# Click point is on the sprite body, above the feet position.
		var d: float = (a["pos"]+Vector2(0,-10)).distance_to(world)
		if a["alive"] and d<ad:
			ad = d; animal=a
	var bidx := _building_at(world)
	var t := _world_to_tile(world)
	var id: int = tile_id[t.y*map_w+t.x]
	for k in sel.size():
		var v: Dictionary = sel[k]
		var off := Vector2((k%5)-2,(k/5)-1)*Vector2(14,10)
		if not enemy.is_empty():
			_set_task(v,"fight",enemy["pos"],enemy["id"])
			if k==0: _say("Attack "+enemy["name"]+"!")
		elif not animal.is_empty():
			if animal["tribe"]==0 and animal["kind"] in ["cow","buffalo","goat"]:
				_set_task(v,"slaughter",animal["pos"],animal["id"])
			else:
				_set_task(v,"hunt",animal["pos"],animal["id"])
				if k==0: _say("Hunt the "+animal["kind"]+"!")
		elif bidx>=0:
			var b: Dictionary = buildings[bidx]
			if b["tribe"]!=0 and b["tribe"]>=0:
				_set_task(v,"fight",b["pos"],b["id"])
			elif not b["built"]:
				_set_task(v,"build",b["pos"],b["id"])
			elif b["hp"]<b["max_hp"]*0.5:
				_set_task(v,"repair",b["pos"],b["id"])
			else:
				_assign_worker(v,b)
		elif id>=180 and id<=231:
			_set_task(v,"wood",world); v["repeat"]="wood"
		elif (id>=63 and id<=75) or (id>=115 and id<=127):
			_set_task(v,"stone",world); v["repeat"]="stone"
		elif id>=175 and id<=179:
			_set_task(v,"food",world); v["repeat"]="food"
		elif _is_water(t.x,t.y):
			_set_task(v,"fish",world); v["repeat"]="fish"
		else:
			_set_task(v,"move",world+off); v["repeat"]=""

func _assign_worker(v: Dictionary, b: Dictionary) -> void:
	if v["age"]<12:
		if v["tribe"]==0: _say(v["name"]+" is a child, cannot work")
		return
	var cap: int = BUILDINGS[b["type"]]["worker"]
	var n := 0
	for o in villagers:
		if o!=v and o["alive"] and o["tribe"]==v["tribe"] and int(o.get("inside",-1))==b["id"]:
			n += 1
	if n>=cap and b["type"] not in ["hut","chief_hut","low_chief"]:
		if v["tribe"]==0: _say(BUILDINGS[b["type"]]["label"]+" is full ("+str(cap)+" workers)")
		return
	if v["tribe"]==0:
		_say(v["name"]+" assigned to "+BUILDINGS[b["type"]]["label"])
	match b["type"]:
		"kitchen": v["role"]="cook"; _set_task(v,"cook",b["pos"],b["id"])
		"church": v["role"]="father"; _set_task(v,"pray",b["pos"],b["id"])
		"sanctuary": v["role"]="shaman"; _set_task(v,"heal",b["pos"],b["id"])
		"armoury": v["role"]="armourer"; _set_task(v,"craft",b["pos"],b["id"])
		"disco": v["role"]="dj"; _set_task(v,"disco",b["pos"],b["id"])
		"byre": v["role"]="herdsman"; _set_task(v,"herd",b["pos"],b["id"])
		"training": _set_task(v,"train",b["pos"],b["id"])
		"tower": v["role"]="guard"; _set_task(v,"guard",b["pos"],b["id"])
		"shop": _set_task(v,"shop",b["pos"],b["id"])
		"hut","chief_hut","low_chief":
			v["home_id"]=b["id"]; _set_task(v,"sleep",b["pos"],b["id"])
		"store": _set_task(v,"deposit",b["pos"],b["id"])
		"nursery": _set_task(v,"story",b["pos"],b["id"])
		_: _set_task(v,"move",b["pos"],b["id"])

func _building_at(world: Vector2) -> int:
	for i in buildings.size():
		var b: Dictionary = buildings[i]
		var d: Dictionary = BUILDINGS[b["type"]]
		var r := Rect2(b["tile"].x*TILE_W, b["tile"].y*TILE_H, d["w"]*TILE_W, d["h"]*TILE_H)
		if r.has_point(world): return i
	return -1

func _cast_spell(tribe: int, spell: String, world: Vector2) -> void:
	var s: Dictionary = stocks[tribe]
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
			for v in villagers:
				if v["tribe"]==tribe and v["gender"]=="F" and v["spouses"].size()>0 and v["pregnant"]<=0:
					v["pregnant"]=0.8; break
		"tree disease":
			for v in villagers:
				if v["alive"] and v["tribe"]!=tribe and v["pos"].distance_to(world)<40:
					v["disease"]="tree"; v["disease_t"]=0.0
		"heal":
			for v in villagers:
				if v["tribe"]==tribe and v["pos"].distance_to(world)<80:
					v["hp"]=minf(v["max_hp"],v["hp"]+25); v["disease"]=""
		"defence":
			for v in villagers:
				if v["tribe"]==tribe: v["disease"]=""
		"love potion":
			for v in villagers:
				if v["tribe"]==tribe and v["pos"].distance_to(world)<60:
					v["mood"]=99; _try_marry(v)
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
	_update_villagers(dt)
	_update_animals(dt)
	_update_world(dt)
	for k in timers.keys():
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

func _move_towards(v: Dictionary, dest: Vector2, dt: float, speed: float = 42.0) -> bool:
	var to: Vector2 = dest - v["pos"]
	if to.length() < 7.0:
		return true
	var step: Vector2 = to.normalized()*speed*dt
	var np: Vector2 = v["pos"] + step
	# Houses block: steer around the nearest corner of the footprint.
	var blk := _building_block(np, dest)
	if not blk.is_empty():
		var r: Rect2 = blk["rect"]
		var corners := [r.position+Vector2(-8,-8), Vector2(r.end.x+8,r.position.y-8),
			Vector2(r.position.x-8,r.end.y+8), r.end+Vector2(8,8)]
		var best: Vector2 = corners[0]; var bd := 1e18
		for c in corners:
			var score: float = v["pos"].distance_to(c)+c.distance_to(dest)
			if score<bd: bd=score; best=c
		var cto: Vector2 = best - v["pos"]
		if cto.length()>4.0:
			np = v["pos"] + cto.normalized()*speed*dt
			if not _building_block(np, dest).is_empty():
				np = v["pos"] + Vector2(-step.y, step.x)
	var t := _world_to_tile(np)
	if _blocked_tile(t.x,t.y) and not bridges.has("%d,%d"%[t.x,t.y]):
		# slide along obstacle
		var alt := Vector2(np.x, v["pos"].y)
		var at := _world_to_tile(alt)
		if not _blocked_tile(at.x,at.y): np = alt
		else:
			alt = Vector2(v["pos"].x, np.y); at = _world_to_tile(alt)
			if not _blocked_tile(at.x,at.y): np = alt
			else: np = v["pos"] + Vector2(-step.y, step.x)*0.7
	v["dir"] = _dir_of(to)
	v["walk"] += (np - v["pos"]).length()
	v["pos"] = np
	return v["pos"].distance_to(dest) < 9.0

func _chief_near(v: Dictionary) -> bool:
	var chief := _villager_by_id(chief_id[v["tribe"]])
	return not chief.is_empty() and chief["pos"].distance_to(v["pos"]) < 4*TILE_W

func _work_rate(v: Dictionary) -> float:
	var r := 1.0 + float(v["skill"])*0.12
	if _chief_near(v): r *= 1.5
	if v["pride"]>0: r *= 1.15
	return r

func _update_villagers(dt: float) -> void:
	var year_dt := dt/60.0
	for v in villagers:
		if not v["alive"]: continue
		v["age"] += year_dt
		var drain := 20.0/35.0 if v["task"] in ["fight","hunt"] else \
			20.0/100.0 if v["task"] in ["idle","move","story","bath","disco"] else 20.0/65.0
		if v["tribe"]>0: drain /= 5.0  # original: enemy needs drain 5x slower
		if v["task"] != "sleep":
			v["hunger"] = maxf(0.0, v["hunger"]-dt*drain)
			v["tired"] = maxf(0.0, v["tired"]-dt*drain)
			if v["hunger"]<=0 or v["tired"]<=0: v["hp"] -= dt*drain
		var mood_delta := -3.0 if v["task"] in ["fight","hunt"] else \
			3.0 if v["task"] in ["idle","sleep","disco","story","bath"] else -1.0
		if v["hunger"]<=20: mood_delta -= 1.0
		if v["tired"]<=20: mood_delta -= 1.0
		v["mood"] = clampf(v["mood"] + mood_delta*dt/1.6, 0, 99)
		v["cooldown"] = maxf(0.0, v["cooldown"]-dt)
		if v["pride"]>0: v["pride"]-=dt
		if v["age"]>85: v["hp"]-=dt*1.2
		_update_disease(v,dt)
		if v["gender"]=="F" and v["spouses"].size()>0 and v["pregnant"]<=0 \
				and v["mood"]>=75 and v["age"]>=14 and v["age"]<45 and rng.randf()<dt*0.002:
			v["pregnant"]=0.8  # original: mood>=75 couple -> child
		if v["pregnant"]>0:
			v["pregnant"] -= year_dt
			if v["pregnant"]<=0: _birth(v)
		if v["hp"]<=0:
			_kill(v,"")
			continue
		# Original priority: player order first; own needs when idle/light.
		# Sleep/eat at <=20 (<=50 when mood<=5), disco at mood<=30.
		if v["task"] not in ["eat","sleep","fight","flee","hunt"]:
			var need_at := 50.0 if v["mood"]<=5 else 20.0
			if v["tired"]<=need_at and v["task"]!="sleep":
				var hut := _home_for(v)
				_set_task(v,"sleep",hut["pos"] if not hut.is_empty() else v["pos"])
			elif v["hunger"]<=need_at and v["task"]!="eat":
				var k := _nearest_building(v["tribe"],"kitchen",v["pos"])
				_set_task(v,"eat",k["pos"] if not k.is_empty() else v["pos"])
			elif v["mood"]<=30 and v["task"]=="idle" and v["tribe"]!=0:
				var d := _nearest_building(v["tribe"],"disco",v["pos"])
				if not d.is_empty(): _set_task(v,"disco",d["pos"],d["id"])
		_villager_task(v,dt)
	# Remove long-dead after burial handled in _kill; keep list stable for ids.
	villagers = villagers.filter(func(v): return v["alive"] or v.get("corpse",false))

func _villager_task(v: Dictionary, dt: float) -> void:
	var task: String = v["task"]
	if task=="idle":
		# Zisan 29 Dec: unassigned player villagers stand still until
		# given a task. Needs (eat/sleep) and fleeing still interrupt
		# via the needs check / danger code. Enemy keeps its own jobs.
		if v["tribe"]!=0 and rng.randf()<dt*0.10:
			_idle_behaviour(v)
		return
	# Dynamic targets.
	if task in ["fight","hunt","slaughter"]:
		var tgt := _villager_by_id(v["target_id"]) if task=="fight" else _animal_by_id(v["target_id"])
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
	var arrive_dist := 16.0
	if task in ["fight","hunt","slaughter"]:
		var w: Dictionary = WEAPONS.get(v["weapon"],{"range":14})
		arrive_dist = maxf(16.0, float(w["range"])*0.8)
	if v["state"]=="go":
		if _move_towards(v,dest,dt) or v["pos"].distance_to(dest)<=arrive_dist:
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
	var done := false
	match task:
		"move": done=true
		"wood","stone","food","fish":
			if v["timer"]>=2.2:
				v["cargo"]=task; v["cargo_n"]=3 if v["skill"]>=5 else 2
				
				_deplete_node(v,task)
				_go_deposit(v)
		"deposit":
			var s: Dictionary = stocks[v["tribe"]]
			match v["cargo"]:
				"wood": s["wood"]+=v["cargo_n"]
				"stone": s["stone"]+=v["cargo_n"]
				"food": s["food"]+=v["cargo_n"]; s["fruit"]+=1
				"fish": s["fish"]+=v["cargo_n"]; s["food"]+=v["cargo_n"]
				"rice": s["rice"]+=v["cargo_n"]
				"meat": s["meat"]+=v["cargo_n"]; s["food"]+=v["cargo_n"]
				"bones": s["bones"]+=v["cargo_n"]
				"milk": s["milk"]+=v["cargo_n"]; s["food"]+=v["cargo_n"]
				"medicine": s["medicine"]+=v["cargo_n"]
				"vines": s["vines"]+=v["cargo_n"]
			v["cargo"]=""; v["cargo_n"]=0
			if v["repeat"] in ["wood","stone","food","fish"]:
				_set_task(v,v["repeat"],_find_resource(v["pos"],v["repeat"]) if v["repeat"]!="fish" else _nearest_water(v["pos"]))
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
					if b["tribe"]==0: _say(BUILDINGS[b["type"]]["label"]+" built")
		"repair":
			var b := _building_by_id(v["target_id"])
			if b.is_empty() or b["hp"]>=b["max_hp"]: done=true
			else: b["hp"]=minf(b["max_hp"],b["hp"]+dt*4*_work_rate(v))
		"bridge":
			if v["timer"]>=4.0:
				var t := _world_to_tile(v["target_pos"])
				bridges["%d,%d"%[t.x,t.y]]=true; done=true
				if v["tribe"]==0: _say("Bridge built")
		"cook":
			if v["timer"]>=3.0:
				v["timer"]=0.0
				_cook_once(v)
		"eat":
			if v["timer"]>=2.5:
				var s: Dictionary = stocks[v["tribe"]]
				if s["cooked"]>0: s["cooked"]-=1; v["hunger"]=95
				elif s["food"]>0: s["food"]-=1; v["hunger"]=75
				v["mood"]=clampf(v["mood"]+5,0,100); done=true
		"sleep":
			v["tired"]=minf(100,v["tired"]+dt*14)
			v["mood"]=clampf(v["mood"]+dt*2,0,100)
			if v["tired"]>=98: done=true
		"disco":
			v["mood"]=clampf(v["mood"]+dt*9,0,100)
			if v["timer"]>=6.0: done=true
		"shop":
			v["mood"]=clampf(v["mood"]+dt*8,0,100)
			if v["timer"]>=4.0:
				var s: Dictionary = stocks[v["tribe"]]
				if s["fruit"]>0: s["fruit"]-=1; s["alcohol"]+=1
				done=true
		"bath":
			v["mood"]=clampf(v["mood"]+dt*6,0,100)
			if v["timer"]>=4.0: done=true
		"pray":
			v["mood"]=clampf(v["mood"]+dt*7,0,100)
			if rng.randf()<dt*0.05: v["disease"]=""
			if v["timer"]>=5.0 and v["role"]!="father": done=true
		"wedding","funeral":
			v["mood"]=clampf(v["mood"]+dt*4,0,100)
			if v["timer"]>=6.0: done=true
		"bury":
			if v["timer"]>=4.0:
				graves.append({"pos":v["target_pos"],"name":str(v.get("bury_name",""))})
				done=true
		"train":
			if v["timer"]>=4.0:
				v["timer"]=0.0
				if v["skill"]<7:  # original combat cap 5, upgraded 7
					v["skill"]+=1
					v["max_hp"]+=4; v["hp"]+=4
				if v["weapon"]=="":
					_take_weapon(v)
		"craft":
			if v["timer"]>=5.0:
				v["timer"]=0.0
				var b := _building_by_id(v["target_id"])
				var wname: String = b["craft"] if not b.is_empty() else "spear"
				var cost: Array = WEAPONS[wname]["cost"]
				if _pay(v["tribe"],cost):
					var s: Dictionary = stocks[v["tribe"]]
					s["weapons"][wname]=int(s["weapons"].get(wname,0))+1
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
				v["cargo"]="milk"; v["cargo_n"]=3; _go_deposit(v)
		"heal":
			_shaman_cycle(v,dt)
		"medicine":
			if v["timer"]>=3.0:
				v["cargo"]="medicine"; v["cargo_n"]=2; _go_deposit(v)
				v["repeat"]=""
		"spell":
			if v["timer"]>=2.0: done=true
		"story":
			if v["timer"]>=6.0: done=true
		"quarrel":
			if v["timer"]>=4.0:
				v["mood"]=clampf(v["mood"]-8,0,100); done=true
		"steal":
			if v["timer"]>=2.0:
				v["hunger"]=minf(100,v["hunger"]+25); done=true
		"fight","hunt","slaughter":
			_combat(v,dt)
		_:
			if v["timer"]>=3.0: done=true
	if done:
		v["task"]="idle"; v["state"]="idle"; v["timer"]=0.0

func _go_deposit(v: Dictionary) -> void:
	var store := _nearest_building(v["tribe"],"store",v["pos"])
	var dest: Vector2 = store["pos"] if not store.is_empty() else _village_center(v["tribe"])
	_set_task(v,"deposit",dest)

func _deplete_node(v: Dictionary, task: String) -> void:
	var t := _world_to_tile(v["pos"])
	for dy in range(-2,3):
		for dx in range(-2,3):
			var key := "%d,%d"%[t.x+dx,t.y+dy]
			if nodes.has(key):
				nodes[key]["amount"] -= 1
				if nodes[key]["amount"]<=0:
					tile_id[(t.y+dy)*map_w+t.x+dx] = (t.x+t.y)%3
					nodes.erase(key)
				return
	if task=="fish" and sim_time<fish_dead_until:
		v["cargo_n"]=0
		if v["tribe"]==0: _say("Fish are dead from cholera")

func _rice_cycle(v: Dictionary, dt: float) -> void:
	# Whole cycle himself: jungle seed -> plant -> wait ripe -> harvest -> deposit -> again.
	var phase: String = v.get("rice_phase","seed")
	if phase=="seed":
		if v["timer"]>=3.0:
			v["rice_phase"]="plant"; v["timer"]=0.0
			_set_task(v,"rice",_nearest_field(v))
	elif phase=="plant":
		if v["timer"]>=3.0:
			fields.append({"pos":v["pos"]+Vector2(20,0),"stage":0.05,"tribe":v["tribe"],"cursed":false})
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
			v["cargo"]="rice"; v["cargo_n"]=6
			v["rice_phase"]="seed"
			_go_deposit(v)

func _ripe_field(v: Dictionary) -> Dictionary:
	for f in fields:
		if f["tribe"]==v["tribe"] and f["stage"]>=1.0 and not f["cursed"]:
			return f
	return {}

func _cook_once(v: Dictionary) -> void:
	var b := _building_by_id(v["target_id"])
	var recipe: int = int(b["recipe"]) if not b.is_empty() else 0
	var s: Dictionary = stocks[v["tribe"]]
	match recipe:
		0:
			if s["rice"]>0: s["rice"]-=1; s["cooked"]+=1
		1:
			if s["rice"]>0 and s["meat"]>0: s["rice"]-=1; s["meat"]-=1; s["cooked"]+=1
		2:
			if s["rice"]>0 and s["fish"]>0: s["rice"]-=1; s["fish"]-=1; s["cooked"]+=1
		3:
			if s["fruit"]>0: s["fruit"]-=1; s["cooked"]+=1
	if s["milk"]>0: s["milk"]-=1; s["cooked"]+=1
	if s["food"]>2: s["food"]-=2; s["cooked"]+=1

func _take_weapon(v: Dictionary) -> void:
	var s: Dictionary = stocks[v["tribe"]]
	for wname in ["tomahawk","bow","spear","bone mace","stone axe","bamboo spear","club","sling","stone"]:
		if int(s["weapons"].get(wname,0))>0:
			s["weapons"][wname]-=1; v["weapon"]=wname; return
	# Nursery graduate waits at store if none.
	var store := _nearest_building(v["tribe"],"store",v["pos"])
	if not store.is_empty(): _set_task(v,"move",store["pos"])

func _guard_scan(v: Dictionary) -> void:
	for o in villagers:
		if o["alive"] and o["tribe"]!=v["tribe"] and o["pos"].distance_to(v["pos"])<150:
			_drum(v["tribe"], o["pos"])
			_set_task(v,"fight",o["pos"],o["id"])
			return
	for a in animals:
		if a["alive"] and a["kind"] in ["tiger","saber"] and a["pos"].distance_to(v["pos"])<130:
			_drum(v["tribe"], a["pos"])
			_set_task(v,"hunt",a["pos"],a["id"])
			return

func _drum(tribe: int, pos: Vector2) -> void:
	# Alert with cooldown (no spam); armed adults gather, others flee home.
	if tribe==0 and sim_time-last_drum_time > 20.0:
		last_drum_time = sim_time
		_say("Drum! Enemy or tiger spotted!")
	for v in villagers:
		if v["tribe"]!=tribe or not v["alive"]: continue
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
			if a["kind"]=="cow" and a["milk"]>=1.0 and v["timer"]>5.0:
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
			elif v["timer"]>=2.5:
				v["timer"]=0.0; o["disease"]=""; o["hp"]=minf(o["max_hp"],o["hp"]+30)
			return
	if v["timer"]>=8.0:
		v["timer"]=0.0
		for o in villagers:
			if o["tribe"]==v["tribe"] and o["gender"]=="F" and o["spouses"].size()>0 and o["pregnant"]<=0 and rng.randf()<0.4:
				o["pregnant"]=0.8
				if v["tribe"]==0: _say("Shaman baby magic for "+o["name"])
				break
		v["state"]="go"
		v["target_pos"]=_village_center(v["tribe"])+Vector2(rng.randf_range(-160,160),rng.randf_range(-100,100))
	for o in villagers:
		if o["tribe"]==v["tribe"] and o["role"]=="shaman_helper" and o["task"]=="idle":
			_set_task(o,"medicine",_find_resource(o["pos"],"food"))

func _nearest_enemy(v: Dictionary) -> Dictionary:
	var best := {}; var bd := 70.0
	for o in villagers:
		if o["alive"] and o["tribe"]!=v["tribe"] and o["pos"].distance_to(v["pos"])<bd:
			bd=o["pos"].distance_to(v["pos"]); best=o
	return best

func _combat(v: Dictionary, dt: float) -> void:
	if v["cooldown"]>0: return
	v["cooldown"]=1.1
	var w: Dictionary = WEAPONS.get(v["weapon"],{"dmg":2,"range":14})
	var dmg: float = float(w["dmg"]) + v["skill"]*0.5 + (2.0 if v["role"]=="chief" else 0.0)
	var tgt := _villager_by_id(v["target_id"]) if v["task"]=="fight" else _animal_by_id(v["target_id"])
	if not tgt.is_empty() and tgt.get("alive",false):
		if tgt.has("shield") and tgt["shield"]: dmg*=0.55
		tgt["hp"] -= dmg*rng.randf_range(0.7,1.3)
		if tgt["hp"]<=0:
			if v["task"]=="fight": _kill(tgt, v["name"])
			else: _kill_animal(tgt, v)
		return
	var b := _building_by_id(v["target_id"])
	if b.is_empty() and v["task"]=="fight":
		# Wave attacker at destination: hit nearest enemy in range.
		var near := _nearest_enemy(v)
		if not near.is_empty():
			near["hp"] -= dmg*rng.randf_range(0.7,1.3)
			if near["hp"]<=0: _kill(near, v["name"])
			return
		for bb in buildings:
			if bb["tribe"]!=v["tribe"] and bb["tribe"]>=0 and bb["hp"]>0 and bb["pos"].distance_to(v["pos"])<60:
				b = bb; break
	if not b.is_empty() and b["hp"]>0:
		b["hp"] -= dmg*0.5  # original: half damage to buildings
		if b["hp"]<=0: _destroy_building(b, v)

func _destroy_building(b: Dictionary, attacker: Dictionary) -> void:
	# Capture instead of destroy for kingdom bases / level 4.
	if b["type"] in ["chief_hut","low_chief","hut","store"] and rng.randf()<0.75:
		b["tribe"] = attacker["tribe"]
		b["hp"] = b["max_hp"]*0.5
		if attacker["tribe"]==0:
			_say("Captured "+BUILDINGS[b["type"]]["label"]+"!")
			if level_idx==3 and not captured:
				captured=true
				_say("Enemy land captured! Survive 10 waves!")
		return
	b["hp"]=0; b["built"]=false
	if b["tribe"]==0: _say(BUILDINGS[b["type"]]["label"]+" destroyed!")

func _kill(v: Dictionary, killer: String) -> void:
	if not v["alive"]: return
	v["alive"]=false; v["corpse"]=true
	# Widow/widower free to remarry.
	for sid in v["spouses"]:
		var s := _villager_by_id(sid)
		if not s.is_empty():
			s["spouses"].erase(v["id"])
			if s["spouse"]==v["id"]: s["spouse"]=-1
			s["mood"]=maxf(0,s["mood"]-30)
			if killer!="":
				_set_task(s,"fight",v["pos"])  # revenge
				s["task"]="fight"
	# Chief succession: chief's child, else player-chosen oldest.
	if v["role"]=="chief":
		for o in villagers:
			if o["alive"] and o["tribe"]==v["tribe"]:
				o["mood"] = maxf(0.0, o["mood"]-25.0)
		var heir := {}
		for o in villagers:
			if o["alive"] and o["tribe"]==v["tribe"] and o["chief_child"] and o["age"]>=12:
				heir=o; break
		if heir.is_empty():
			for o in villagers:
				if o["alive"] and o["tribe"]==v["tribe"] and o["age"]>=14:
					heir=o; break
		if not heir.is_empty():
			heir["role"]="chief"; chief_id[v["tribe"]]=heir["id"]
			if v["tribe"]==0: _say(heir["name"]+" is the new chief")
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
	if a["kind"] in ["cow","buffalo","goat"]:
		s["meat"]+=8; s["leather"]+=2; s["bones"]+=3; s["food"]+=8
	else:
		# Meat pile then bones pile (original carcass nodes).
		var t := _world_to_tile(a["pos"])
		tile_id[t.y*map_w+t.x]=178
		nodes["%d,%d"%[t.x,t.y]]={"type":4,"amount":15,"x":t.x,"y":t.y}
		s["leather"]+=1

func _birth(mother: Dictionary) -> void:
	var hut := _nearest_building(mother["tribe"],"hut",mother["pos"])
	var pos: Vector2 = hut["pos"] if not hut.is_empty() else mother["pos"]
	var child := _add_villager(mother["tribe"], pos, 2, false)
	child["family"]=mother["family"]
	var father := _villager_by_id(mother["spouse"])
	if not father.is_empty() and father["role"]=="chief":
		child["chief_child"]=true
		child["skill"]=8; child["max_hp"]=130; child["hp"]=130
	if mother["tribe"]==0: _say("Baby born: "+child["name"])

func _update_disease(v: Dictionary, dt: float) -> void:
	if v["disease"]=="": return
	v["disease_t"]+=dt
	v["hp"]-=dt*0.12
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
	# Spread to nearby adults.
	if rng.randf()<dt*0.003:
		for o in villagers:
			if o["alive"] and o["tribe"]==v["tribe"] and o["disease"]=="" and o["pos"].distance_to(v["pos"])<30:
				o["disease"]=v["disease"]; o["disease_t"]=0.0; break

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

func _update_animals(dt: float) -> void:
	for a in animals:
		if not a["alive"] or a["caged"]: continue
		a["age"]+=dt/60.0
		if a["kind"]=="cow": a["milk"]=minf(1.0,a["milk"]+dt*0.02)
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
				a["target"]=a["home"]+Vector2(rng.randf_range(-140,140),rng.randf_range(-95,95))
		var speed := 30.0 if a["kind"] in ["tiger","saber","deer"] else 20.0
		_move_towards(a,a["target"],dt,speed)
		# Livestock do not cluster/overlap: gentle separation.
		if a["tribe"]>=0:
			for o in animals:
				if o!=a and o["alive"] and o["tribe"]==a["tribe"]:
					var dd: float = a["pos"].distance_to(o["pos"])
					if dd>0.1 and dd<26.0:
						a["pos"] += (a["pos"]-o["pos"]).normalized()*(26.0-dd)*0.5
		# Attack / flee / trap.
		for tr in traps:
			if a["kind"] in ["tiger","saber"] and a["pos"].distance_to(tr["pos"])<18 and tr["animal"]==-1:
				a["caged"]=true; tr["animal"]=a["id"]
				if tr["tribe"]==0: _say("Tiger trapped in the pit! Click trap: kill or cage")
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
	# Deer/boar return from jungle homes after hunting (original rule).
	var wild := 0
	for a in animals:
		if a["tribe"]==-1: wild+=1
	if wild<22:  # original: 22 animal slots
		_add_animal(["deer","boar","deer","deer","boar","tiger"][rng.randi()%6],_random_land(),-1)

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
	# Node regrowth.
	if rng.randf()<dt*0.2:
		for key in nodes.keys():
			if nodes[key]["type"]<=3:
				nodes[key]["amount"]=mini(25,nodes[key]["amount"]+1)
	# Wave defence level 4.
	if level_idx==3 and captured and not wave_active:
		timers["wave"]-=dt
		if timers["wave"]<=0:
			timers["wave"]=75.0
			_send_wave(1, 4+waves_survived)
	elif level_idx!=3 and _count_tribe(1)>0 and level_idx!=11:
		timers["wave"]-=dt
		if timers["wave"]<=0:
			var q: int = int(LEVELS[level_idx]["q"])
			timers["wave"] = 105.0 if difficulty==1 and q>=0 and q<=6 else 150.0
			var base := 3; var wmax := 7
			if q>=0 and q<12:
				base = WAVE_TABLE[q][0]; wmax = WAVE_TABLE[q][1]
			if difficulty==1: base += 1; wmax += 1  # original hard: +1
			var size: int = clampi(base + int(sim_time/240.0), base, wmax)
			_send_wave(1, size)

func _send_wave(tribe: int, size: int) -> void:
	# Zisan 29 Dec: enemy attacks only after at least 40 years
	# (1 min = 1 year). Level 4 capture-defend waves are its design.
	if level_elapsed < 40.0*60.0 and not (level_idx==3 and captured):
		return
	wave_active=true
	var target := _weakest_base(0)
	var sent := 0
	for v in villagers:
		if sent>=size: break
		if v["alive"] and v["tribe"]==tribe and v["age"]>=14:
			if v["weapon"]=="": _take_weapon(v)
			_set_task(v,"fight",target)
			sent+=1
	if tribe==1: _say("Enemy wave attacking!")
	# Count survival when wave attackers gone/dead/retreated (checked in AI).
	get_tree().create_timer(45.0).timeout.connect(func():
		if wave_active:
			wave_active=false
			if level_idx==3 and captured:
				waves_survived+=1
				_say("Wave survived: %d / 10" % waves_survived))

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
		var s: Dictionary = stocks[tribe]
		s["wood"]+=2; s["stone"]+=1; s["food"]+=2  # gathering abstraction, same economy
		for v in villagers:
			if not v["alive"] or v["tribe"]!=tribe: continue
			if v["task"]=="idle":
				var r := rng.randf()
				if v["role"] in ["cook","father","shaman","armourer","dj","herdsman","guard","scout"]:
					_resume_role(v)
				elif r<0.30:
					var kind: String = ["wood","stone","food"][rng.randi()%3]
					_set_task(v,kind,_find_resource(v["pos"],kind)); v["repeat"]=kind
				elif r<0.42:
					v["role"]="farmer"; _set_task(v,"rice",_nearest_field(v)); v["repeat"]="rice"
				elif r<0.55:
					var b:=_nearest_building(tribe,"training",v["pos"])
					if not b.is_empty(): _set_task(v,"train",b["pos"],b["id"])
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
		# Intelligent attacks: weak base, night raid, crop burn, cattle theft, spells.
		# None before year 40 (enemy still builds/lives/defends).
		var roll := rng.randf() if level_elapsed>=40.0*60.0 else 1.0
		if roll<0.10:
			_send_wave(tribe, 3+rng.randi()%4+(2 if difficulty else 0))
		elif roll<0.14 and _is_night():
			_send_wave(tribe, 4)
			_say("Night raid!")
		elif roll<0.17:
			for f in fields:
				if f["tribe"]==0: f["stage"]=0.0
			_say("Enemy burned your rice fields!")
		elif roll<0.20:
			for a in animals:
				if a["alive"] and a["tribe"]==0 and a["kind"] in ["cow","goat"]:
					a["tribe"]=tribe; a["target"]=_village_center(tribe)
					_say("Enemy stole livestock!"); break
		elif roll<0.24:
			_cast_spell(tribe,["fire","crop curse","tree disease","disease"][rng.randi()%4],_weakest_base(0))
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
		var r := rng.randf()
		if r<0.03 and v["task"]=="idle":
			# Quarrel; chief settles.
			_set_task(v,"quarrel",v["pos"])
			var chief := _villager_by_id(chief_id[v["tribe"]])
			if not chief.is_empty(): _set_task(chief,"move",v["pos"])
		elif r<0.05 and v["hunger"]<45:
			_set_task(v,"steal",v["pos"])  # food stealing
		elif r<0.07:
			v["task"]="sleep"; v["state"]="work"; v["timer"]=0.0  # laziness
		elif r<0.10:
			# Friendship with nearby co-worker; jealousy/pride flavour via mood.
			for o in villagers:
				if o["alive"] and o["id"]!=v["id"] and o["tribe"]==v["tribe"] and o["pos"].distance_to(v["pos"])<50:
					v["friend"]=o["id"]; v["mood"]=clampf(v["mood"]+3,0,100); break
		elif r<0.12 and v["gender"]=="F":
			v["mood"]=clampf(v["mood"]-2,0,100)  # jealousy
	# Parents teach children.
	for v in villagers:
		if v["alive"] and v["age"]>=14 and v["spouses"].size()>0 and rng.randf()<0.02:
			for o in villagers:
				if o["alive"] and o["age"]<12 and o["family"]==v["family"]:
					_set_task(o,"story",v["pos"]+Vector2(14,6)); break

func _check_win_lose() -> void:
	if game_over!="": return
	if _count_tribe(0)==0:
		game_over="Defeat"
		_show_end(false)
		return
	if level_idx==3 and captured and waves_survived>=10:
		game_over="Victory"; _show_end(true); return
	if level_idx!=11 and _count_tribe(1)==0 and _count_tribe(2)==0 and level_idx!=0:
		# Enemy buildings also gone or captured.
		var enemy_b := 0
		for b in buildings:
			if b["tribe"]>0 and b["hp"]>0: enemy_b+=1
		if enemy_b==0:
			game_over="Victory"; _show_end(true)

func _show_end(won: bool) -> void:
	for v in villagers:
		if v["tribe"]==0: v["pride"]=30.0
	var v := _menu_box("Victory!" if won else "Defeat")
	_btn(v,"Next Level",func(): start_level(mini(level_idx+1,LEVELS.size()-1)))
	_btn(v,"Play Again",func(): start_level(level_idx))
	_btn(v,"Main Menu",func(): _show_main_menu())

func _update_fog() -> void:
	for v in villagers:
		if v["tribe"]!=0 or not v["alive"]: continue
		var c := _world_to_tile(v["pos"])
		var radius := 30 if v["role"]=="scout" else 24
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
	if v is Vector2: return [v.x,v.y]
	if v is Vector2i: return [v.x,v.y]
	if v is Dictionary:
		var o := {}
		for k in v.keys(): o[str(k)]=_ser(v[k])
		return o
	if v is Array:
		return v.map(func(x): return _ser(x))
	return v

func save_game(slot: int) -> void:
	var data := {"level":level_idx,"map_w":map_w,"map_h":map_h,"time":sim_time,
		"tiles":Array(tile_id),"explored":Array(explored),"bridges":bridges.keys(),
		"villagers":_ser(villagers),"animals":_ser(animals),"buildings":_ser(buildings),
		"fields":_ser(fields),"graves":_ser(graves),"traps":_ser(traps),
		"stocks":_ser(stocks),"chief":chief_id,"captured":captured,"waves":waves_survived}
	var f := FileAccess.open("user://save%d.json"%slot,FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	_say("Saved slot %d"%slot)

func _deser_pos(a) -> Vector2:
	return Vector2(float(a[0]),float(a[1])) if a is Array and a.size()>=2 else Vector2.ZERO

func load_game(slot: int) -> void:
	var path := "user://save%d.json"%slot
	if not FileAccess.file_exists(path):
		_say("No save in slot %d"%slot); return
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (data is Dictionary): return
	start_level(int(data["level"]))
	map_w=int(data["map_w"]); map_h=int(data["map_h"]); sim_time=float(data["time"])
	tile_id=PackedByteArray(data["tiles"]); explored=PackedByteArray(data["explored"])
	bridges.clear()
	for k in data["bridges"]: bridges[k]=true
	villagers=data["villagers"]; animals=data["animals"]; buildings=data["buildings"]
	fields=data["fields"]; graves=data["graves"]; traps=data["traps"]; stocks=data["stocks"]
	for v in villagers:
		v["pos"]=_deser_pos(v["pos"]); v["target"]=_deser_pos(v["target"])
		v["target_pos"]=_deser_pos(v["target_pos"]); v["home"]=_deser_pos(v["home"])
	for a in animals:
		a["pos"]=_deser_pos(a["pos"]); a["target"]=_deser_pos(a["target"]); a["home"]=_deser_pos(a["home"])
	for b in buildings:
		b["pos"]=_deser_pos(b["pos"])
		b["tile"]=Vector2i(int(b["tile"][0]),int(b["tile"][1]))
	for f in fields: f["pos"]=_deser_pos(f["pos"])
	for g in graves: g["pos"]=_deser_pos(g["pos"])
	for t in traps: t["pos"]=_deser_pos(t["pos"])
	_register_nodes()
	camera.position=_village_center(0)
	_say("Loaded slot %d"%slot)
	_refresh_hud(); queue_redraw()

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
		return
	if not in_game or menu_panel.visible: return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index==MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			var z:=clampf(roundf(camera.zoom.x)+1,2,6); camera.zoom=Vector2(z,z); _clamp_camera(); queue_redraw()
		elif mb.button_index==MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			var z:=clampf(roundf(camera.zoom.x)-1,2,6); camera.zoom=Vector2(z,z); _clamp_camera(); queue_redraw()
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
		if cam_dragging:
			camera.position=cam_start-(mm.position-drag_start)/camera.zoom.x
			_clamp_camera(); queue_redraw()
		elif selecting:
			select_now=mm.position; queue_redraw()

func _place_build_mode(world: Vector2) -> void:
	var t := _world_to_tile(world)
	if build_mode=="bridge":
		if not _is_water(t.x,t.y):
			_say("Bridge must be on water"); return
		# Armoury worker builds it.
		var worker := {}
		for v in villagers:
			if v["tribe"]==0 and v["role"]=="armourer": worker=v
		if worker.is_empty():
			var sel:=_selected_villagers()
			if not sel.is_empty(): worker=sel[0]
		if not worker.is_empty():
			_set_task(worker,"bridge",world)
		build_mode=""; return
	if build_mode=="trap":
		traps.append({"pos":world,"tribe":0,"animal":-1})
		build_mode=""; _say("Tiger pit trap set"); return
	var d: Dictionary = BUILDINGS[build_mode]
	if not _pay(0,d["cost"]):
		_say("Not enough wood/stone/bones"); return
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
	# Trap click: kill or cage trapped tiger.
	for tr in traps:
		if tr["animal"]!=-1 and tr["pos"].distance_to(world)<22:
			var a := _animal_by_id(tr["animal"])
			if not a.is_empty():
				a["caged"]=true
				a["pos"]=tr["pos"]+Vector2(30,20)
				_say("Tiger caged in village. Right-click enemy side later to release (select trap again)")
				tr["animal"]=-2
			return
		if tr["animal"]==-2 and tr["pos"].distance_to(world)<22:
			for a in animals:
				if a["caged"]:
					a["caged"]=false
					a["target"]=_village_center(1)
					_say("Tiger released toward enemy!")
			tr["animal"]=-1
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
		hud_label.text = "  Prehistoric Tribes"
		for k in hud_values.keys(): hud_values[k].text = ""
		info_label.visible = false
		msg_label.visible = false
		return
	var s: Dictionary = stocks[0]
	hud_values["food"].text = str(int(s["food"]))
	hud_values["cooked"].text = str(int(s["cooked"]))
	hud_values["wood"].text = str(int(s["wood"]))
	hud_values["stone"].text = str(int(s["stone"]))
	hud_values["bones"].text = str(int(s["bones"]))
	hud_values["rice"].text = str(int(s["rice"]))
	hud_values["people"].text = str(_count_tribe(0))
	var year := int(level_elapsed/60.0)+1
	hud_label.text = "  Year %d %s %s  x%.0f%s" % [year,_season(),
		"Night" if _is_night() else "Day",game_speed,"  PAUSED" if paused else ""]
	msg_label.visible = message!="" and sim_time<message_until
	if msg_label.visible: msg_label.text = message
	var lines: Array = []
	var sel := _selected_villagers()
	if sel.size()==1:
		var v: Dictionary = sel[0]
		lines.append("%s, %d, %s, %s skin, %s, task %s, mood %d hunger %d tired %d HP %d %s %s" % [
			v["name"],int(v["age"]),v["gender"],v["skin"],v["role"],v["task"],
			int(v["mood"]),int(v["hunger"]),int(v["tired"]),int(v["hp"]),
			v["weapon"],v["disease"]])
	elif sel.size()>1:
		lines.append("Selected %d villagers — right-click to order" % sel.size())
	var b := _selected_building_dict()
	if not b.is_empty():
		lines.append("%s L%d HP %d/%d %s" % [BUILDINGS[b["type"]]["label"],b["level"],
			int(b["hp"]),int(b["max_hp"]),
			("recipe "+RECIPES[b["recipe"]]) if b["type"]=="kitchen" else
			("craft "+str(b["craft"])) if b["type"]=="armoury" else ""])
	if build_mode!="":
		lines.append("Placing: "+build_mode+" (right-click cancel)")
	if spell_mode!="":
		lines.append("Spell: "+spell_mode+" — right-click target")
	info_label.visible = not lines.is_empty()
	info_label.text = "
".join(lines)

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
			var col := Color(0.45,0.62,0.30)              # grass
			if explored[i]==0: col=Color(0.10,0.14,0.20)  # fog, dark blue not black
			elif _is_water(x,y): col=Color(0.20,0.45,0.75)
			elif id>=180 and id<=231: col=Color(0.16,0.40,0.18)
			elif _terrain_cat(id)==1: col=Color(0.80,0.70,0.46)
			elif id>=41 and id<=127: col=Color(0.55,0.52,0.48)
			img.set_pixel(x,y,col)
	for b in buildings:
		if b["hp"]>0:
			var t:=_world_to_tile(b["pos"])
			if explored[t.y*map_w+t.x]:
				img.set_pixel(t.x,t.y,Color(0.95,0.85,0.55) if b["tribe"]==0 else Color(0.9,0.3,0.25))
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
		img.set_pixel(x,tl.y,Color.WHITE); img.set_pixel(x,br.y,Color.WHITE)
	for y in range(tl.y,br.y+1):
		img.set_pixel(tl.x,y,Color.WHITE); img.set_pixel(br.x,y,Color.WHITE)
	minimap.texture=ImageTexture.create_from_image(img)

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
	for i in animals.size():
		if animals[i]["kind"] in ["cow","buffalo","goat"]:
			animals[i]["pos"]=camera.position+Vector2(-90+i*36,86)
	var sel: Array=[]
	for v in villagers:
		if v["tribe"]==0 and sel.size()<8: sel.append(v["id"])
	selected_list=sel
	var tasks:=["wood","food","rice","cook","marry","pray","herd","train"]
	var sv:=_selected_villagers()
	for i in sv.size():
		sv[i]["pos"]=camera.position+Vector2((i%4-1.5)*42,(i/4)*44-10)
		_set_task(sv[i],tasks[i],sv[i]["pos"]+Vector2(30,10))
		sv[i]["state"]="work"
	_say("outside — Peaceful Village")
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
				draw_rect(Rect2(pos,Vector2(TILE_W,TILE_H)),Color(0.07,0.11,0.18))
				continue
			var id: int=tile_id[i]
			if tile_tex.has(id):
				draw_texture(tile_tex[id],pos-TILE_ANCHOR)
			else:
				draw_rect(Rect2(pos,Vector2(TILE_W,TILE_H)),Color(0.36,0.55,0.25))
			if bridges.has("%d,%d"%[x,y]):
				if new_tex.has("bridge"):
					draw_texture(new_tex["bridge"],pos)
				else:
					draw_rect(Rect2(pos,Vector2(TILE_W,TILE_H)),Color(0.45,0.30,0.16))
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
			if new_tex.has("trap_pit"): draw_texture(new_tex["trap_pit"],tr["pos"]-Vector2(11,8))
			else: draw_circle(tr["pos"],9,Color(0.25,0.18,0.10))
	# Buildings sorted by y.
	var bs := buildings.duplicate()
	bs.sort_custom(func(a,b): return a["pos"].y<b["pos"].y)
	for b in bs:
		if b["hp"]<=0 or not _visible(b["pos"],origin,vp): continue
		var d: Dictionary=BUILDINGS[b["type"]]
		var rect:=Rect2(b["tile"].x*TILE_W,b["tile"].y*TILE_H,d["w"]*TILE_W,d["h"]*TILE_H)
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
	# Animals.
	for a in animals:
		if not a["alive"] or not _visible(a["pos"],origin,vp): continue
		var tex = animal_tex.get(a["kind"])
		if tex:
			draw_texture(tex,a["pos"]-Vector2(tex.get_width()/2,tex.get_height()-4))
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
		if int(v.get("inside",-1))>=0 and v["state"]=="work":
			# Inside building: sprite hidden, task icon above roof.
			var bb := _building_by_id(int(v["inside"]))
			if not bb.is_empty() and icon_tex.has(v["task"]):
				var it2: Texture2D=icon_tex[v["task"]]
				draw_texture_rect(it2,Rect2(bb["pos"]+Vector2(-7,-52),Vector2(13,15)),false)
			continue
		if v["id"] in selected_list:
			draw_set_transform(p,0,Vector2(1,0.45))
			draw_arc(Vector2.ZERO,9,0,TAU,24,Color(0.4,1,0.3),1.2)
			draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
		var kind: String = "child" if v["age"]<12 else "elder" if v["age"]>=55 else \
			"female" if v["gender"]=="F" else "male"
		var frames: Array=villager_frames.get(kind,[])
		var drawn := false
		if frames.size()==8:
			var frame := int(v["walk"]/5.5)%4 if v["state"]=="go" else 0
			var tex: Texture2D=frames[v["dir"]][frame]
			if tex:
				var mod := Color.WHITE
				if v["disease"]=="red": mod=Color(1,0.45,0.45)
				elif v["disease"]=="tree": mod=Color(0.55,0.9,0.55)
				elif v["skin"]=="black": mod=Color(0.72,0.60,0.52)
				if v["tribe"]==1: mod=mod*Color(1,0.82,0.82)
				draw_texture(tex,p-Vector2(25,42),mod)
				drawn=true
		if not drawn:
			draw_circle(p+Vector2(0,-18),4,Color(0.85,0.62,0.42))
			draw_rect(Rect2(p.x-4,p.y-14,8,14),Color(0.55,0.35,0.20))
		if v["role"]=="chief":
			draw_circle(p+Vector2(0,-30),3,Color(1,0.85,0.2))
		# Floating task icon above head, original position.
		var task: String=v["task"]
		if task not in ["idle","move",""]:
			var ip := p+Vector2(0,-34)
			if icon_tex.has(task):
				# Original above-head icon size (~11px), not a big bubble.
				var it: Texture2D=icon_tex[task]
				var isz := Vector2(11,11) if it.get_width()<=13 else Vector2(13,15)
				draw_texture_rect(it,Rect2(ip-isz*0.5,isz),false)
			else:
				draw_circle(ip,5,Color(1,1,1,0.92))
				draw_arc(ip,5,0,TAU,18,Color(0.25,0.25,0.25),1.0)
				var glyph: String=TASK_ICON.get(task,"?")
				draw_string(ThemeDB.fallback_font,ip+Vector2(-2,2),glyph,
					HORIZONTAL_ALIGNMENT_LEFT,-1,7,Color(0.15,0.15,0.15))
		if v["hp"]<v["max_hp"]*0.6:
			draw_rect(Rect2(p+Vector2(-8,-36),Vector2(16,3)),Color(0.4,0,0))
			draw_rect(Rect2(p+Vector2(-8,-36),Vector2(16*v["hp"]/v["max_hp"],3)),Color.GREEN)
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
	# Drag box.
	if selecting and select_start.distance_to(select_now)>=6:
		var a:=_screen_to_world(select_start); var b:=_screen_to_world(select_now)
		var rect:=Rect2(a,Vector2.ZERO).expand(b)
		draw_rect(rect,Color(0.4,1,0.3,0.15))
		draw_rect(rect,Color(0.4,1,0.3),false,1.0)

func _visible(p: Vector2, origin: Vector2, vp: Vector2) -> bool:
	return p.x>origin.x-70 and p.y>origin.y-70 and p.x<origin.x+vp.x+70 and p.y<origin.y+vp.y+70

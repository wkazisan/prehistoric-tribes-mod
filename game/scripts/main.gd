extends Node2D
## Prehistoric Tribes — Stage 1 first playable slice.
## Big scrolling map (384x384 tiles), original sprites from assets_local/
## (gitignored, bring-your-own-JAR), villagers, select/move orders,
## resource HUD, basic fog of war, minimap.
## Villagers are plain data in arrays (no per-villager nodes) so hundreds
## can update cheaply. All drawing is done in _draw() for visible tiles only.

const MAP_W := 384
const MAP_H := 384
const TILE_W := 22  # original tile size 22x16 (proven, STAGE0.md)
const TILE_H := 16
const TILE_ANCHOR := Vector2(22, 48)  # anchor inside exact tile PNGs

# Terrain ids
const T_GRASS := 0
const T_FOREST := 1
const T_WATER := 2
const T_STONE := 3
const T_SAND := 4

const TERRAIN_COLORS := {
	T_GRASS: Color(0.36, 0.55, 0.25),
	T_FOREST: Color(0.16, 0.38, 0.18),
	T_WATER: Color(0.15, 0.35, 0.65),
	T_STONE: Color(0.45, 0.45, 0.48),
	T_SAND: Color(0.76, 0.68, 0.45),
}

var terrain: PackedByteArray = PackedByteArray()
var explored: PackedByteArray = PackedByteArray()
var tile_tex: Dictionary = {}  # original tile id -> Texture2D (exact render)
var tile_id: PackedByteArray = PackedByteArray()  # per-cell original tile id
var villager_frames: Dictionary = {}  # kind -> [dir][frame], original pd0 anim table
const VILLAGER_KINDS := ["male", "female", "elder", "child"]

# Villager data (parallel arrays)
var v_pos: Array[Vector2] = []
var v_target: Array[Vector2] = []
var v_has_target: Array[bool] = []
var v_name: Array[String] = []
var v_kind: Array[String] = []
var v_dir: Array[int] = []  # 0=right,1=down-right,2=down,3=down-left,4=left,5=up-left,6=up,7=up-right
var v_walk: Array[float] = []  # distance walked, drives 4-frame cycle
var selected_list: Array[int] = []
var selected: int = -1  # first selected, for HUD/tests

var resources := {"food": 100, "wood": 80, "stone": 40, "bones": 10}
var camera: Camera2D
var hud_label: Label
var info_label: Label
var minimap: TextureRect
var dragging := false  # middle-mouse camera drag
var drag_start := Vector2.ZERO
var cam_start := Vector2.ZERO
var selecting := false  # left-mouse drag box selection
var select_start := Vector2.ZERO  # screen coords
var select_now := Vector2.ZERO
var rng := RandomNumberGenerator.new()
var fog_timer := 0.0

const NAMES := ["Uurka", "Mog", "Tara", "Boro", "Kala", "Nila", "Rok", "Sima",
	"Joro", "Pila", "Goro", "Mina", "Tuku", "Rani", "Babu", "Chini"]


func _ready() -> void:
	rng.seed = 2008
	_generate_map()
	_assign_tile_ids()
	_load_assets()
	_spawn_villagers(24)
	camera = Camera2D.new()
	camera.position = Vector2(MAP_W * TILE_W, MAP_H * TILE_H) * 0.5
	camera.zoom = Vector2(3, 3)  # integer zoom = pixel-perfect
	add_child(camera)
	camera.make_current()
	_build_hud()
	_update_fog()
	queue_redraw()
	if "--screenshot" in OS.get_cmdline_user_args():
		_select_box(camera.position - Vector2(160, 110),
			camera.position + Vector2(160, 110))
		_order_move(camera.position + Vector2(120, 40))
		await get_tree().create_timer(1.2).timeout
		var img := get_viewport().get_texture().get_image()
		img.save_png("res://screenshot.png")
		get_tree().quit()


func _generate_map() -> void:
	terrain.resize(MAP_W * MAP_H)
	explored.resize(MAP_W * MAP_H)
	var noise := FastNoiseLite.new()
	noise.seed = 42
	noise.frequency = 0.012
	var forest := FastNoiseLite.new()
	forest.seed = 7
	forest.frequency = 0.03
	for y in MAP_H:
		for x in MAP_W:
			var n := noise.get_noise_2d(x, y)
			var t := T_GRASS
			if n < -0.42:
				t = T_WATER
			elif n < -0.34:
				t = T_SAND
			elif forest.get_noise_2d(x, y) > 0.28:
				t = T_FOREST
			elif n > 0.55:
				t = T_STONE
			terrain[y * MAP_W + x] = t
	# Clearing in the middle for the starting village.
	var c := Vector2i(MAP_W / 2, MAP_H / 2)
	for y in range(c.y - 14, c.y + 15):
		for x in range(c.x - 14, c.x + 15):
			if terrain[y * MAP_W + x] == T_WATER:
				terrain[y * MAP_W + x] = T_SAND
			elif terrain[y * MAP_W + x] == T_FOREST and rng.randf() < 0.8:
				terrain[y * MAP_W + x] = T_GRASS


func _assign_tile_ids() -> void:
	# Original tile ids with variation + edges (STAGE0.md mapping).
	tile_id.resize(MAP_W * MAP_H)
	for y in MAP_H:
		for x in MAP_W:
			var i := y * MAP_W + x
			var h := (x * 73856093) ^ (y * 19349663)
			var t: int = terrain[i]
			var id := 0
			match t:
				T_GRASS:
					id = absi(h) % 3
					if absi(h >> 4) % 9 == 0:
						id = 76 + absi(h >> 8) % 39  # pebbles/flowers decor
					if _near(x, y, T_WATER):
						id = 29 + absi(h >> 3) % 12  # shoreline
					elif _near(x, y, T_SAND):
						id = 9 + absi(h >> 3) % 16  # grass/dirt edge
				T_SAND: id = 3 + absi(h) % 3
				T_WATER: id = 6 + absi(h) % 3
				T_FOREST: id = 183 + absi(h) % 49  # full trees
				T_STONE: id = 63 + absi(h) % 13  # stone piles
			tile_id[i] = id


func _near(x: int, y: int, t: int) -> bool:
	for d in [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1)]:
		var nx: int = x + d.x
		var ny: int = y + d.y
		if nx >= 0 and ny >= 0 and nx < MAP_W and ny < MAP_H \
				and terrain[ny * MAP_W + nx] == t:
			return true
	return false


func _load_assets() -> void:
	# Exact original tiles + villager frames from assets_local/ (gitignored).
	for id in 243:
		var tex := _load_tex("res://assets_local/tiles_exact/tile_%03d.png" % id)
		if tex:
			tile_tex[id] = tex
	for kind in VILLAGER_KINDS:
		var dirs: Array = []
		for d in 8:
			var frames: Array = []
			for f in 4:
				frames.append(_load_tex(
					"res://assets_local/villager2/%s_d%d_f%d.png" % [kind, d, f]))
			dirs.append(frames)
		villager_frames[kind] = dirs


func _read_asset_mapping() -> Dictionary:
	var path := "res://assets_local/mapping.json"
	if FileAccess.file_exists(path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			return parsed
	return {}


func _load_tex(path: String) -> Texture2D:
	# ResourceLoader so textures work inside exported .exe pck too.
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


func _spawn_villagers(count: int) -> void:
	var c := Vector2(MAP_W * TILE_W, MAP_H * TILE_H) * 0.5
	for i in count:
		var p := c + Vector2(rng.randf_range(-110, 110), rng.randf_range(-80, 80))
		v_pos.append(p)
		v_target.append(p)
		v_has_target.append(false)
		v_name.append(NAMES[i % NAMES.size()] + " " + str(i / NAMES.size() + 1))
		var kind := "female" if i % 2 == 1 else "male"
		if i % 9 == 8: kind = "elder"
		v_kind.append(kind)
		v_dir.append(2)
		v_walk.append(0.0)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	layer.add_child(panel)
	hud_label = Label.new()
	hud_label.add_theme_font_size_override("font_size", 20)
	panel.add_child(hud_label)
	info_label = Label.new()
	info_label.position = Vector2(12, 44)
	info_label.add_theme_font_size_override("font_size", 16)
	layer.add_child(info_label)
	minimap = TextureRect.new()
	minimap.custom_minimum_size = Vector2(192, 192)
	minimap.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	minimap.position = Vector2(-204, -204)
	minimap.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	minimap.stretch_mode = TextureRect.STRETCH_SCALE
	layer.add_child(minimap)
	_refresh_minimap()
	_refresh_hud()


func _refresh_hud() -> void:
	hud_label.text = "  Food %d    Wood %d    Stone %d    Bones %d    Villagers %d" % [
		resources["food"], resources["wood"], resources["stone"],
		resources["bones"], v_pos.size()]
	if selected_list.size() > 1:
		info_label.text = "Selected: %d villagers — right-click to move together" % selected_list.size()
	elif selected >= 0:
		info_label.text = "Selected: %s — right-click to move" % v_name[selected]
	else:
		info_label.text = "Click or drag a box to select villagers, right-click to move. Edge / WASD to scroll, wheel to zoom."


func _refresh_minimap() -> void:
	var img := Image.create(MAP_W, MAP_H, false, Image.FORMAT_RGB8)
	for y in MAP_H:
		for x in MAP_W:
			var i := y * MAP_W + x
			var col: Color = TERRAIN_COLORS[terrain[i]]
			if explored[i] == 0:
				col = Color(0.05, 0.05, 0.05)
			img.set_pixel(x, y, col)
	for p in v_pos:
		var tx := clampi(int(p.x / TILE_W), 0, MAP_W - 1)
		var ty := clampi(int(p.y / TILE_H), 0, MAP_H - 1)
		img.set_pixel(tx, ty, Color.WHITE)
	minimap.texture = ImageTexture.create_from_image(img)


func _update_fog() -> void:
	var radius := 18
	for p in v_pos:
		var cx := int(p.x / TILE_W)
		var cy := int(p.y / TILE_H)
		for y in range(maxi(0, cy - radius), mini(MAP_H, cy + radius + 1)):
			for x in range(maxi(0, cx - radius), mini(MAP_W, cx + radius + 1)):
				if Vector2(x - cx, y - cy).length() <= radius:
					explored[y * MAP_W + x] = 1


func _process(delta: float) -> void:
	# Camera: edge pan + WASD/arrows
	var move := Vector2.ZERO
	var vp := get_viewport_rect().size
	var mouse := get_viewport().get_mouse_position()
	if mouse.x < 12: move.x -= 1
	if mouse.x > vp.x - 12: move.x += 1
	if mouse.y < 12: move.y -= 1
	if mouse.y > vp.y - 12: move.y += 1
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): move.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): move.x += 1
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): move.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): move.y += 1
	if move != Vector2.ZERO:
		camera.position += move.normalized() * 620.0 * delta / camera.zoom.x
		_clamp_camera()
		queue_redraw()
	# Villagers walk to targets; idle ones wander a little (original habit).
	var speed := 38.0  # native px/s, original pace
	var moved := false
	for i in v_pos.size():
		if v_has_target[i]:
			var to: Vector2 = v_target[i] - v_pos[i]
			if to.length() < 4.0:
				v_has_target[i] = false
			else:
				var step: Vector2 = to.normalized() * speed * delta
				v_pos[i] += step
				v_walk[i] += step.length()
				v_dir[i] = _dir_of(to)
				moved = true
		elif rng.randf() < delta * 0.05:
			v_target[i] = v_pos[i] + Vector2(rng.randf_range(-88, 88), rng.randf_range(-64, 64))
			v_has_target[i] = true
	if moved:
		fog_timer -= delta
		if fog_timer <= 0.0:
			fog_timer = 0.5
			_update_fog()
		queue_redraw()


func _clamp_camera() -> void:
	camera.position.x = clampf(camera.position.x, 0, MAP_W * TILE_W)
	camera.position.y = clampf(camera.position.y, 0, MAP_H * TILE_H)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			var z := clampf(roundf(camera.zoom.x) + 1.0, 1.0, 6.0)
			camera.zoom = Vector2(z, z)
			queue_redraw()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			var z := clampf(roundf(camera.zoom.x) - 1.0, 1.0, 6.0)
			camera.zoom = Vector2(z, z)
			queue_redraw()
		elif mb.button_index == MOUSE_BUTTON_MIDDLE:
			dragging = mb.pressed
			drag_start = mb.position
			cam_start = camera.position
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				selecting = true
				select_start = mb.position
				select_now = mb.position
			elif selecting:
				selecting = false
				if select_start.distance_to(mb.position) < 6.0:
					_select_at(get_global_mouse_position())
				else:
					_select_box(_screen_to_world(select_start),
						_screen_to_world(mb.position))
				queue_redraw()
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed \
				and not selected_list.is_empty():
			_order_move(get_global_mouse_position())
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if dragging:
			camera.position = cam_start - (mm.position - drag_start) / camera.zoom.x
			_clamp_camera()
			queue_redraw()
		elif selecting:
			select_now = mm.position
			queue_redraw()


func _dir_of(to: Vector2) -> int:
	# 8 original directions, sector by angle (0=right, clockwise in screen space)
	var sector := int(round(to.angle() / (PI / 4.0)))
	return ((sector % 8) + 8) % 8


func _screen_to_world(screen: Vector2) -> Vector2:
	var vp := get_viewport_rect().size
	return camera.position + (screen - vp * 0.5) / camera.zoom.x


func _set_selected(list: Array[int]) -> void:
	selected_list = list
	selected = list[0] if not list.is_empty() else -1
	_refresh_hud()
	queue_redraw()


func _select_at(world: Vector2) -> void:
	var best := -1
	var best_d := 16.0
	for i in v_pos.size():
		var d := v_pos[i].distance_to(world)
		if d < best_d:
			best_d = d
			best = i
	_set_selected([best] as Array[int] if best >= 0 else [] as Array[int])


func _select_box(a: Vector2, b: Vector2) -> void:
	var rect := Rect2(a, Vector2.ZERO).expand(b)
	var list: Array[int] = []
	for i in v_pos.size():
		if rect.has_point(v_pos[i]):
			list.append(i)
	_set_selected(list)


func _order_move(world: Vector2) -> void:
	# Group move: keep formation-ish grid offsets around the click point.
	var n := selected_list.size()
	var cols := int(ceil(sqrt(float(n))))
	for k in n:
		var i := selected_list[k]
		var off := Vector2((k % cols) - (cols - 1) / 2.0,
			(k / cols) - (cols - 1) / 2.0) * Vector2(16, 12)
		v_target[i] = world + off
		v_has_target[i] = true


func _draw() -> void:
	var vp := get_viewport_rect().size / camera.zoom.x
	var origin := camera.position - vp * 0.5
	var x0 := clampi(int(origin.x / TILE_W) - 2, 0, MAP_W - 1)
	var y0 := clampi(int(origin.y / TILE_H) - 2, 0, MAP_H - 1)
	var x1 := clampi(int((origin.x + vp.x) / TILE_W) + 2, 0, MAP_W - 1)
	var y1 := clampi(int((origin.y + vp.y) / TILE_H) + 4, 0, MAP_H - 1)
	# Ground pass: exact original tiles (22x16), native size, no scaling.
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var i := y * MAP_W + x
			var pos := Vector2(x * TILE_W, y * TILE_H)
			if explored[i] == 0:
				draw_rect(Rect2(pos, Vector2(TILE_W, TILE_H)), Color(0.04, 0.04, 0.06))
				continue
			var id: int = tile_id[i]
			if tile_tex.has(id):
				draw_texture(tile_tex[id], pos - TILE_ANCHOR)
			else:
				draw_rect(Rect2(pos, Vector2(TILE_W, TILE_H)), TERRAIN_COLORS[terrain[i]])
	# Villagers: original 8-direction, 4-frame walk cycle from pd0 anim
	# table (anim 0 adult, anim 6 child), rendered from his JAR sprites.
	# Canvas 48x48, feet at (25,42) in canvas -> draw at p-(25,42).
	for i in v_pos.size():
		var p: Vector2 = v_pos[i]
		if p.x < origin.x - 24 or p.y < origin.y - 32 \
				or p.x > origin.x + vp.x + 24 or p.y > origin.y + vp.y + 24:
			continue
		if i in selected_list:
			# original selection ring (oval at feet)
			draw_set_transform(p, 0, Vector2(1, 0.45))
			draw_arc(Vector2.ZERO, 9.0, 0, TAU, 24, Color(0.4, 1.0, 0.3), 1.2)
			draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		var frames: Array = villager_frames.get(v_kind[i], [])
		if frames.size() == 8:
			var frame := 0
			if v_has_target[i]:
				frame = int(v_walk[i] / 5.5) % 4
			var tex: Texture2D = frames[v_dir[i]][frame]
			if tex:
				draw_texture(tex, p - Vector2(25, 42))
		else:
			draw_circle(p + Vector2(0, -18), 4.0, Color(0.85, 0.62, 0.42))
			draw_rect(Rect2(p.x - 4, p.y - 14, 8, 14), Color(0.55, 0.35, 0.20))
	# Drag selection box
	if selecting and select_start.distance_to(select_now) >= 6.0:
		var a := _screen_to_world(select_start)
		var b := _screen_to_world(select_now)
		var rect := Rect2(a, Vector2.ZERO).expand(b)
		draw_rect(rect, Color(0.4, 1.0, 0.3, 0.15))
		draw_rect(rect, Color(0.4, 1.0, 0.3), false, 1.0)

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
var villager_frames: Array = []  # 4 direction frames, native 12x25

# Villager data (parallel arrays)
var v_pos: Array[Vector2] = []
var v_target: Array[Vector2] = []
var v_has_target: Array[bool] = []
var v_name: Array[String] = []
var selected: int = -1

var resources := {"food": 100, "wood": 80, "stone": 40, "bones": 10}
var camera: Camera2D
var hud_label: Label
var info_label: Label
var minimap: TextureRect
var dragging := false
var drag_start := Vector2.ZERO
var cam_start := Vector2.ZERO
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
		await get_tree().create_timer(1.0).timeout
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
	for i in 4:
		var tex := _load_tex("res://assets_local/villager/frame%d.png" % i)
		if tex:
			villager_frames.append(tex)


func _read_asset_mapping() -> Dictionary:
	var path := "res://assets_local/mapping.json"
	if FileAccess.file_exists(path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			return parsed
	return {}


func _load_tex(path: String) -> Texture2D:
	if path.is_empty() or not FileAccess.file_exists(path):
		return null
	var img := Image.load_from_file(ProjectSettings.globalize_path(path))
	if img == null:
		return null
	return ImageTexture.create_from_image(img)


func _spawn_villagers(count: int) -> void:
	var c := Vector2(MAP_W * TILE_W, MAP_H * TILE_H) * 0.5
	for i in count:
		var p := c + Vector2(rng.randf_range(-110, 110), rng.randf_range(-80, 80))
		v_pos.append(p)
		v_target.append(p)
		v_has_target.append(false)
		v_name.append(NAMES[i % NAMES.size()] + " " + str(i / NAMES.size() + 1))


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
	if selected >= 0:
		info_label.text = "Selected: %s — right-click to move" % v_name[selected]
	else:
		info_label.text = "Left-click a villager, right-click to move. Drag / edge / WASD to scroll, wheel to zoom."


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
				v_pos[i] += to.normalized() * speed * delta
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
		elif mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_select_at(get_global_mouse_position())
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed and selected >= 0:
			v_target[selected] = get_global_mouse_position()
			v_has_target[selected] = true
	elif event is InputEventMouseMotion and dragging:
		var mm := event as InputEventMouseMotion
		camera.position = cam_start - (mm.position - drag_start) / camera.zoom.x
		_clamp_camera()
		queue_redraw()


func _select_at(world: Vector2) -> void:
	var best := -1
	var best_d := 16.0
	for i in v_pos.size():
		var d := v_pos[i].distance_to(world)
		if d < best_d:
			best_d = d
			best = i
	selected = best
	_refresh_hud()
	queue_redraw()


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
	# Villagers (native 12x25, ~1 tile wide, 1.5 tiles tall as original).
	for i in v_pos.size():
		var p: Vector2 = v_pos[i]
		if p.x < origin.x - 24 or p.y < origin.y - 32 \
				or p.x > origin.x + vp.x + 24 or p.y > origin.y + vp.y + 24:
			continue
		if i == selected:
			draw_arc(p, 9.0, 0, TAU, 24, Color.YELLOW, 1.0)
		if villager_frames.size() == 4:
			var dir := 2
			if v_has_target[i]:
				var to: Vector2 = v_target[i] - p
				if absf(to.x) > absf(to.y):
					dir = 0 if to.x < 0 else 1
				else:
					dir = 3 if to.y < 0 else 2
			var bob := -1.0 if v_has_target[i] and int(Time.get_ticks_msec() / 180 + i) % 2 == 0 else 0.0
			draw_texture(villager_frames[dir], p + Vector2(-6, -24 + bob))
		else:
			draw_circle(p + Vector2(0, -18), 4.0, Color(0.85, 0.62, 0.42))
			draw_rect(Rect2(p.x - 4, p.y - 14, 8, 14), Color(0.55, 0.35, 0.20))

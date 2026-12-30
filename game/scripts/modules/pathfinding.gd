class_name PTPathfinding
extends RefCounted
## A* on the tile grid. Blocked test is a Callable(x:int,y:int)->bool
## supplied by main (terrain + building footprints), so this module
## has no scene/map state and is unit-testable on a synthetic grid.
## 8 directions, no corner cutting through blocked diagonals.

static func find_path(start: Vector2i, goal: Vector2i, map_w: int, map_h: int,
		blocked: Callable, max_nodes: int = 9000) -> Array:
	# Returns Array[Vector2i] from (excluding) start to goal, or []
	# when unreachable / over budget. A blocked goal is retargeted
	# to its nearest walkable neighbour ring (gather/build targets
	# sit on blocked tiles: tree, rock, building door).
	if start == goal:
		return []
	var target := goal
	if blocked.call(goal.x, goal.y):
		target = _nearest_walkable(goal, map_w, map_h, blocked)
		if target.x < 0:
			return []
		if start == target:
			return []
	var open: Array = []  # binary heap of [f, tile]
	var came := {}
	var gscore := {start: 0.0}
	var closed := {}
	_heap_push(open, [_h(start, target), start])
	var dirs := [Vector2i(1,0), Vector2i(-1,0), Vector2i(0,1), Vector2i(0,-1),
		Vector2i(1,1), Vector2i(1,-1), Vector2i(-1,1), Vector2i(-1,-1)]
	var visited := 0
	while not open.is_empty():
		var cur: Vector2i = _heap_pop(open)[1]
		if closed.has(cur):
			continue
		closed[cur] = true
		visited += 1
		if visited > max_nodes:
			return []
		if cur == target:
			var path: Array = []
			var c := cur
			while c != start:
				path.push_front(c)
				c = came[c]
			return path
		for d in dirs:
			var n: Vector2i = cur + d
			if n.x < 0 or n.y < 0 or n.x >= map_w or n.y >= map_h:
				continue
			if closed.has(n):
				continue
			if blocked.call(n.x, n.y):
				continue
			if d.x != 0 and d.y != 0:
				# No squeezing diagonally between two blocked tiles.
				if blocked.call(cur.x + d.x, cur.y) and blocked.call(cur.x, cur.y + d.y):
					continue
			var step := 1.4142 if (d.x != 0 and d.y != 0) else 1.0
			var ng: float = float(gscore.get(cur, 1e18)) + step
			if ng < float(gscore.get(n, 1e18)):
				gscore[n] = ng
				came[n] = cur
				_heap_push(open, [ng + _h(n, target), n])
	return []

static func _h(a: Vector2i, b: Vector2i) -> float:
	var dx := absi(a.x - b.x)
	var dy := absi(a.y - b.y)
	return float(maxi(dx, dy)) + 0.4142 * float(mini(dx, dy))

static func _nearest_walkable(goal: Vector2i, map_w: int, map_h: int,
		blocked: Callable) -> Vector2i:
	for r in range(1, 6):
		var best := Vector2i(-1, -1)
		var bd := 1e18
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var n := goal + Vector2i(dx, dy)
				if n.x < 0 or n.y < 0 or n.x >= map_w or n.y >= map_h:
					continue
				if blocked.call(n.x, n.y):
					continue
				var d := float(dx * dx + dy * dy)
				if d < bd:
					bd = d
					best = n
		if best.x >= 0:
			return best
	return Vector2i(-1, -1)

static func stuck(moved_px: float, seconds: float) -> bool:
	# Repath trigger: barely moved for over a second while en route.
	return seconds > 1.2 and moved_px < 3.0

static func _heap_push(heap: Array, item: Array) -> void:
	heap.append(item)
	var i := heap.size() - 1
	while i > 0:
		var parent := (i - 1) / 2
		if heap[parent][0] <= heap[i][0]:
			break
		var tmp = heap[parent]
		heap[parent] = heap[i]
		heap[i] = tmp
		i = parent

static func _heap_pop(heap: Array) -> Array:
	var top: Array = heap[0]
	var last: Array = heap.pop_back()
	if not heap.is_empty():
		heap[0] = last
		var i := 0
		while true:
			var l := i * 2 + 1
			var r := l + 1
			var m := i
			if l < heap.size() and heap[l][0] < heap[m][0]:
				m = l
			if r < heap.size() and heap[r][0] < heap[m][0]:
				m = r
			if m == i:
				break
			var tmp = heap[m]
			heap[m] = heap[i]
			heap[i] = tmp
			i = m
	return top

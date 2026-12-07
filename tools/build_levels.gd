extends SceneTree
## Sinh bản đồ các màn: scenes/levels/level_N.tscn từ tools/layouts/level_N.gd
## (+ scenes/village_tiles.tres dùng chung).
## Sau khi sinh, có thể sửa thẳng scene trong editor. CHÚ Ý: chạy lại sẽ GHI ĐÈ scene.
##   godot --headless --path . -s res://tools/build_levels.gd            (tất cả)
##   godot --headless --path . -s res://tools/build_levels.gd -- 2       (chỉ màn 2)

enum T { GRASS, PATH, WATER, BRIDGE, FIELD }

var W := 0
var H := 0
var L: Dictionary
var g := PackedByteArray()
var occupied := {}
var rng := RandomNumberGenerator.new()
var terrain: TileMapLayer
var objects: Node2D
var scene_root: Node2D
var warnings := 0


func _init() -> void:
	_save_tileset()
	var only := -1
	for a in OS.get_cmdline_user_args():
		if a.is_valid_int():
			only = int(a)
	for i in range(1, 5):
		if only > 0 and i != only:
			continue
		var path := "res://tools/layouts/level_%d.gd" % i
		if not ResourceLoader.exists(path):
			continue
		L = load(path).DATA
		_build(i)
	print("Cảnh báo: ", warnings)
	quit()


func _warn(msg: String) -> void:
	warnings += 1
	print("  CẢNH BÁO: ", msg)


func gi(x: int, y: int) -> int:
	return g[y * W + x] if x >= 0 and y >= 0 and x < W and y < H else -1


func sg(x: int, y: int, t: int) -> void:
	if x >= 0 and y >= 0 and x < W and y < H:
		g[y * W + x] = t


static func seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0, 1)
	return p.distance_to(a + ab * t)


static func poly_dist(p: Vector2, pts: Array) -> float:
	var d := INF
	for i in pts.size() - 1:
		d = minf(d, seg_dist(p, pts[i], pts[i + 1]))
	return d


func _near_road(p: Vector2, clear: float) -> bool:
	for road in L["roads"]:
		if poly_dist(p, road) < clear:
			return true
	for r in L["plazas"]:
		if Rect2(r).grow(clear - 0.5).has_point(p):
			return true
	return false


func _paint() -> void:
	g.resize(W * H)
	g.fill(T.GRASS)
	occupied.clear()
	for r in L["fields"]:
		for y in range(r.position.y, r.end.y):
			for x in range(r.position.x, r.end.x):
				sg(x, y, T.FIELD)
	for y in H:
		for x in W:
			var p := Vector2(x, y)
			var rw := 1.25 + 0.35 * sin(y * 0.4)
			for river in L["rivers"]:
				if poly_dist(p, river) < rw:
					sg(x, y, T.WATER)
			for pd in L["ponds"]:
				if p.distance_to(pd[0]) < pd[1]:
					sg(x, y, T.WATER)
	for y in H:
		for x in W:
			var on := false
			for road in L["roads"]:
				if poly_dist(Vector2(x, y), road) < 0.72:
					on = true
			for r in L["plazas"]:
				if r.has_point(Vector2i(x, y)):
					on = true
			if on:
				sg(x, y, T.BRIDGE if gi(x, y) == T.WATER or gi(x, y) == T.BRIDGE else T.PATH)
	for b in L["buildings"]:
		var s: int = Prop.KINDS[b[0]]["size"]
		for y in range(b[2], b[2] + s):
			for x in range(b[1], b[1] + s):
				if gi(x, y) == T.WATER or gi(x, y) == T.BRIDGE:
					_warn("%s đè lên nước tại %s" % [b[0], Vector2i(x, y)])
				if gi(x, y) == T.PATH:
					sg(x, y, T.GRASS)
				elif gi(x, y) != T.FIELD:
					sg(x, y, T.GRASS)
				occupied[Vector2i(x, y)] = true


func _save_tileset() -> void:
	var ts := TileSet.new()
	ts.tile_shape = TileSet.TILE_SHAPE_ISOMETRIC
	ts.tile_layout = TileSet.TILE_LAYOUT_DIAMOND_DOWN
	ts.tile_size = Vector2i(66, 34)
	for i in Village.SOURCES.size():
		var src := TileSetAtlasSource.new()
		src.texture = load("res://assets/tiles/tile_%s.png" % Village.SOURCES[i])
		src.texture_region_size = Vector2i(66, 34)
		src.create_tile(Vector2i.ZERO)
		ts.add_source(src, i)
	ResourceSaver.save(ts, "res://scenes/village_tiles.tres")


func _add(parent: Node, n: Node) -> Node:
	parent.add_child(n)
	n.owner = scene_root
	return n


func center(c: Vector2) -> Vector2:
	return Vector2((c.x - c.y) * 33.0, (c.x + c.y) * 17.0) + terrain.map_to_local(Vector2i.ZERO)


func _prop(kind: String, pos: Vector2, flip := false, sc := 1.0) -> void:
	var p := Prop.new()
	p.name = kind.capitalize().replace(" ", "")
	p.kind = kind
	p.flip = flip
	p.scale_mul = sc
	p.position = pos
	_add(objects, p)


func _free_cell(c: Vector2i, road_clear := 1.2) -> bool:
	if occupied.has(c) or (gi(c.x, c.y) != T.GRASS and gi(c.x, c.y) != T.FIELD):
		return false
	return not _near_road(Vector2(c), road_clear)


## Ô đi được (để kiểm tra điểm đánh dấu)
func _walkable(p: Vector2) -> bool:
	var c := Vector2i(p.round())
	var t := gi(c.x, c.y)
	if t < 0 or t == T.WATER:
		return false
	return not occupied.has(c) or _hide_cells.has(c)


var _hide_cells := {}


func _check(what: String, p: Vector2) -> void:
	if not _walkable(p):
		_warn("%s tại %s không đi tới được" % [what, p])


func _markers(parent_name: String, list: Array) -> void:
	var node := _add(scene_root, Node2D.new())
	node.name = parent_name
	for i in list.size():
		var e: Array = list[i]
		var m := Marker2D.new()
		m.name = "%s_%02d" % [e[0], i] if e[0] != "P" else "P%02d" % i
		m.position = center(Vector2(e[1], e[2]))
		_add(node, m)
		_check(parent_name + " " + m.name, Vector2(e[1], e[2]))


func _build(level: int) -> void:
	var sz: Vector2i = L["size"]
	W = sz.x
	H = sz.y
	rng.seed = L["seed"]
	_hide_cells.clear()
	print("Màn %d (%dx%d)" % [level, W, H])
	_paint()

	scene_root = Node2D.new()
	scene_root.name = "Level%d" % level
	scene_root.set_script(load("res://scripts/village.gd"))
	terrain = TileMapLayer.new()
	terrain.name = "Terrain"
	terrain.tile_set = load("res://scenes/village_tiles.tres")
	_add(scene_root, terrain)
	for y in H:
		for x in W:
			var sid := 0
			match gi(x, y):
				T.PATH: sid = 4 if rng.randf() < 0.25 else 3
				T.WATER: sid = 6 if rng.randf() < 0.3 else 5
				T.BRIDGE: sid = 7
				T.FIELD: sid = 8
				_: sid = 1 if rng.randf() < 0.07 else (2 if rng.randf() < 0.15 else 0)
			terrain.set_cell(Vector2i(x, y), sid, Vector2i.ZERO)
	objects = Node2D.new()
	objects.name = "Objects"
	objects.y_sort_enabled = true
	_add(scene_root, objects)

	for b in L["buildings"]:
		var s: int = Prop.KINDS[b[0]]["size"]
		_prop(b[0], center(Vector2(b[1], b[2]) + Vector2(s - 1, s - 1) * 0.5))
	for s in L["singles"]:
		var c := Vector2(s[1], s[2])
		var ci := Vector2i(c.round())
		if gi(ci.x, ci.y) == T.WATER or gi(ci.x, ci.y) == T.PATH or gi(ci.x, ci.y) == T.BRIDGE:
			_warn("%s đặt trên nước/đường tại %s" % [s[0], c])
		occupied[ci] = true
		_prop(s[0], center(c), rng.randf() < 0.5)
	for h in L["hides"]:
		var ci := Vector2i(h.round())
		if gi(ci.x, ci.y) == T.WATER:
			_warn("bụi tre trên nước tại %s" % h)
		occupied[ci] = true
		_hide_cells[ci] = true
		_prop("bamboo" if rng.randf() < 0.5 else "bamboo2", center(h), rng.randf() < 0.5, rng.randf_range(0.95, 1.15))
	# giữ chỗ cho điểm nhặt, NPC, đồ ẩn trước khi trồng cây
	var reserved := {}
	for s in L["spots"]:
		reserved[Vector2i(roundi(s[1]), roundi(s[2]))] = true
	for n in L["npcs"] + L["secrets"]:
		reserved[Vector2i(roundi(n[1]), roundi(n[2]))] = true
	for gr in L["groves"]:
		var placed := 0
		var tries := 0
		while placed < gr[1] and tries < 200:
			tries += 1
			var c: Vector2 = gr[0] + Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * gr[2]
			var ci := Vector2i(c.round())
			if not _free_cell(ci) or reserved.has(ci):
				continue
			occupied[ci] = true
			var k: String = ["tree", "tree", "tree", "banana", "blossom"][rng.randi() % 5]
			_prop(k, center(c), rng.randf() < 0.5, rng.randf_range(0.9, 1.2))
			placed += 1
	for c in L["water_decor"]:
		if gi(roundi(c.x), roundi(c.y)) == T.WATER:
			_prop("fishtrap", center(c), rng.randf() < 0.5, 0.8)
	for c in L["field_decor"]:
		_prop("fieldtrap", center(c), rng.randf() < 0.5, 0.8)
	# Lũy tre + cây rậm bao quanh (ngoài rìa, không đi tới được)
	for y in range(-7, H + 7):
		for x in range(-7, W + 7):
			if x >= 0 and y >= 0 and x < W and y < H:
				continue
			var d: int = maxi(maxi(-x, x - W + 1), maxi(-y, y - H + 1))
			var near_river := false
			for river in L["rivers"]:
				if poly_dist(Vector2(x, y), river) < 2.0:
					near_river = true
			if near_river:
				continue
			if rng.randf() < 0.1 + 0.07 * d:
				var k: String = ["bamboo", "bamboo2", "tree", "tree", "willow", "banana"][rng.randi() % 6]
				var c := Vector2(x, y) + Vector2(rng.randf_range(-0.35, 0.35), rng.randf_range(-0.35, 0.35))
				_prop(k, center(c), rng.randf() < 0.5, rng.randf_range(0.9, 1.25))
	for s in L["spots"]:
		var sp := GatherSpot.new()
		sp.name = "Spot_" + s[0]
		sp.res = s[0]
		sp.position = center(Vector2(s[1], s[2]))
		_add(objects, sp)
		_check("điểm nhặt " + s[0], Vector2(s[1], s[2]))
	for n in L["npcs"]:
		var q: Dictionary = Levels.QUESTS[n[0]]
		var npc := QuestNpc.new()
		npc.name = "Npc_" + n[0]
		npc.quest_id = n[0]
		npc.char_name = q["char"]
		npc.tint = q["tint"]
		npc.position = center(Vector2(n[1], n[2]))
		_add(objects, npc)
		_check("NPC " + n[0], Vector2(n[1], n[2]))
	for s in L["secrets"]:
		var sc := Secret.new()
		sc.name = "Secret_" + s[0]
		sc.item = s[0]
		sc.position = center(Vector2(s[1], s[2]))
		_add(objects, sc)
		_check("đồ ẩn " + s[0], Vector2(s[1], s[2]))

	_markers("PatrolRoute", L["patrol"])
	_markers("GuardRoute", L["guard"])
	var vs := Node2D.new()
	vs.name = "VillagerSpots"
	_add(scene_root, vs)
	for i in L["villager"].size():
		var m := Marker2D.new()
		m.name = "V%d" % i
		m.position = center(L["villager"][i])
		_add(vs, m)
		_check("chỗ dân làng", L["villager"][i])
	for pair in [["PlayerStart", "player_start"], ["QuanStart", "quan_start"], ["GuardStart", "guard_start"]]:
		var m := Marker2D.new()
		m.name = pair[0]
		var p: Vector2 = L.get(pair[1], L["quan_start"])
		m.position = center(p)
		_add(scene_root, m)
		_check(pair[0], p)

	var ps := PackedScene.new()
	ps.pack(scene_root)
	var err := ResourceSaver.save(ps, "res://scenes/levels/level_%d.tscn" % level)
	print("  đã lưu level_%d.tscn (%d vật thể), lỗi = %d" % [level, objects.get_child_count(), err])
	scene_root.free()

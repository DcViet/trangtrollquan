class_name Village
extends Node2D
## Làng: đọc scene village.tscn (vẽ/sửa trong editor) rồi dựng lúc chạy:
## mặt đất hoà trộn bằng shader, va chạm mặt nước, lưới điều hướng (navmesh),
## danh sách chỗ nấp, điểm nhặt đồ, lộ trình tuần tra.
##
## Sửa bản đồ: mở scenes/village.tscn
##   Terrain       — TileMapLayer: tô cỏ / đường / nước / cầu / ruộng
##   Objects       — kéo thả Prop (nhà, cây, bụi tre...) và GatherSpot
##   PatrolRoute   — các Marker2D quan đi lần lượt (tên bắt đầu "Stop" = dừng ngó)
##   VillagerSpots — chỗ bà Tú lui tới
##   PlayerStart / QuanStart

enum T { GRASS, PATH, WATER, BRIDGE, FIELD }
## Thứ tự nguồn ảnh trong village_tiles.tres
const SOURCES := ["grass", "grass_flower", "grass_tuft", "path", "path_pebble", "water", "water_ripple", "bridge", "field"]
const SOURCE_TYPE := [T.GRASS, T.GRASS, T.GRASS, T.PATH, T.PATH, T.WATER, T.WATER, T.BRIDGE, T.FIELD]
const CELL := 47.0          # 1 ô đo trên mặt đất (px, toạ độ "ground")
const L_OBSTACLE := 1
const L_WATER := 2
const L_ACTOR := 4

@onready var terrain: TileMapLayer = $Terrain
@onready var objects: Node2D = $Objects

var rect: Rect2i
var types := PackedByteArray()
var hide_points: Array[Vector2] = []
var spots: Array[GatherSpot] = []
var patrol: Array[Vector2] = []
var patrol_stop: Array[bool] = []
var villager_points: Array[Vector2] = []
var player_start := Vector2.ZERO
var quan_start := Vector2.ZERO
var guard_start := Vector2.ZERO
var guard_route: Array[Vector2] = []
var guard_stop: Array[bool] = []
var npcs: Array[QuestNpc] = []
var secrets: Array[Secret] = []
var nav_region: NavigationRegion2D
var corners: PackedVector2Array


## Toạ độ "mặt đất": kéo giãn trục dọc x2 để khoảng cách đều mọi hướng trên góc nhìn isometric.
static func to_ground(v: Vector2) -> Vector2:
	return Vector2(v.x, v.y * 2.0)


static func to_screen(g: Vector2) -> Vector2:
	return Vector2(g.x, g.y * 0.5)


static func gdist(a: Vector2, b: Vector2) -> float:
	return to_ground(b - a).length()


func _ready() -> void:
	rect = terrain.get_used_rect()
	types.resize(rect.size.x * rect.size.y)
	for y in rect.size.y:
		for x in rect.size.x:
			var sid := terrain.get_cell_source_id(rect.position + Vector2i(x, y))
			types[y * rect.size.x + x] = SOURCE_TYPE[sid] if sid >= 0 else T.GRASS
	var p0 := rect.position
	var p1 := rect.end - Vector2i.ONE
	corners = PackedVector2Array([
		terrain.map_to_local(p0) + Vector2(0, -17), terrain.map_to_local(Vector2i(p1.x, p0.y)) + Vector2(33, 0),
		terrain.map_to_local(p1) + Vector2(0, 17), terrain.map_to_local(Vector2i(p0.x, p1.y)) + Vector2(-33, 0)])
	_build_ground()
	_build_water_and_walls()
	_collect()
	_build_nav()


func type_at_cell(c: Vector2i) -> int:
	var l := c - rect.position
	if l.x < 0 or l.y < 0 or l.x >= rect.size.x or l.y >= rect.size.y:
		return -1
	return types[l.y * rect.size.x + l.x]


func cell_of(pos: Vector2) -> Vector2i:
	return terrain.local_to_map(pos)


func cell_center(c: Vector2i) -> Vector2:
	return terrain.map_to_local(c)


func is_water(pos: Vector2) -> bool:
	return type_at_cell(cell_of(pos)) == T.WATER


## Ô nước gần nhất quanh vị trí (để quan ngã xuống). Trả Vector2.INF nếu không có.
func water_near(pos: Vector2) -> Vector2:
	var c := cell_of(pos)
	var best := Vector2.INF
	var bd := 1.6 * CELL
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var n := c + Vector2i(dx, dy)
			if type_at_cell(n) == T.WATER:
				var p := cell_center(n)
				var d := gdist(pos, p)
				if d < bd:
					bd = d
					best = p
	return best


func is_hide_spot(pos: Vector2) -> bool:
	for h in hide_points:
		if gdist(pos, h) < 26:
			return true
	return false


## Nhìn xuyên được qua nước, ruộng, bụi tre; bị nhà và cây chắn.
func line_of_sight(a: Vector2, b: Vector2) -> bool:
	var q := PhysicsRayQueryParameters2D.create(a + Vector2(0, -2), b + Vector2(0, -2), L_OBSTACLE)
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()


## Tia nhìn: trả về điểm bị chắn (hoặc b nếu thông).
func ray_end(a: Vector2, b: Vector2) -> Vector2:
	var q := PhysicsRayQueryParameters2D.create(a, b, L_OBSTACLE)
	var hit := get_world_2d().direct_space_state.intersect_ray(q)
	return hit["position"] if not hit.is_empty() else b


func bounds() -> Rect2:
	var r := Rect2(corners[0], Vector2.ZERO)
	for c in corners:
		r = r.expand(c)
	return r.grow_individual(-60, -40, -60, -60)


func _build_ground() -> void:
	var img := Image.create(rect.size.x, rect.size.y, false, Image.FORMAT_RGBA8)
	for y in rect.size.y:
		for x in rect.size.x:
			var t := types[y * rect.size.x + x]
			img.set_pixel(x, y, Color(
				1.0 if t == T.PATH else 0.0,
				1.0 if t == T.WATER or t == T.BRIDGE else 0.0,
				1.0 if t == T.FIELD else 0.0,
				1.0 if t == T.BRIDGE else 0.0))
	var splat := ImageTexture.create_from_image(img)
	var fn := FastNoiseLite.new()
	fn.seed = 7
	fn.frequency = 0.02
	fn.fractal_octaves = 3
	var noise := ImageTexture.create_from_image(fn.get_seamless_image(256, 256))

	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/terrain.gdshader")
	mat.set_shader_parameter("splat", splat)
	mat.set_shader_parameter("splat_n", splat)
	mat.set_shader_parameter("noise", noise)
	for n in SOURCES:
		mat.set_shader_parameter("t_" + n, load("res://assets/tiles/tile_%s.png" % n))
	var o := terrain.map_to_local(Vector2i.ZERO)
	mat.set_shader_parameter("origin", o)
	mat.set_shader_parameter("ex", terrain.map_to_local(Vector2i(1, 0)) - o)
	mat.set_shader_parameter("ey", terrain.map_to_local(Vector2i(0, 1)) - o)
	mat.set_shader_parameter("map_pos", Vector2(rect.position))
	mat.set_shader_parameter("map_size", Vector2(rect.size))

	var r := Rect2(corners[0], Vector2.ZERO)
	for c in corners:
		r = r.expand(c)
	r = r.grow(700)
	var ground := Polygon2D.new()
	ground.name = "Ground"
	ground.polygon = PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	ground.material = mat
	add_child(ground)
	move_child(ground, 0)
	terrain.visible = false
	var rails := Node2D.new()
	rails.name = "BridgeRails"
	rails.draw.connect(_draw_rails.bind(rails))
	add_child(rails)
	move_child(rails, 1)


## Lan can gỗ dọc những mép cầu giáp nước
func _draw_rails(n: Node2D) -> void:
	var post := Color(0.36, 0.22, 0.1)
	var rail := Color(0.55, 0.36, 0.18)
	# cạnh giáp ô hàng xóm: (dx, dy) -> hai đỉnh hình thoi
	var edges := {
		Vector2i(1, 0): [Vector2(33, 0), Vector2(0, 17)], Vector2i(-1, 0): [Vector2(-33, 0), Vector2(0, -17)],
		Vector2i(0, 1): [Vector2(-33, 0), Vector2(0, 17)], Vector2i(0, -1): [Vector2(0, -17), Vector2(33, 0)],
	}
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var c := Vector2i(x, y)
			if type_at_cell(c) != T.BRIDGE:
				continue
			var p := cell_center(c)
			for d in edges:
				if type_at_cell(c + d) != T.WATER:
					continue
				var a: Vector2 = p + edges[d][0] * 0.92
				var b: Vector2 = p + edges[d][1] * 0.92
				var h := Vector2(0, -11)
				n.draw_line(a + Vector2(0, 2), b + Vector2(0, 2), Color(0, 0, 0, 0.25), 3)
				n.draw_line(a, a + h, post, 3)
				n.draw_line(b, b + h, post, 3)
				n.draw_line(a.lerp(b, 0.5), a.lerp(b, 0.5) + h, post, 2)
				n.draw_line(a + h, b + h, rail, 3)
				n.draw_line(a + h * 0.45, b + h * 0.45, rail, 2)


func _build_water_and_walls() -> void:
	# Nước: mỗi dải ô nước liền nhau theo trục x là một hình bình hành lồi
	var body := StaticBody2D.new()
	body.name = "WaterBody"
	body.collision_layer = L_WATER
	body.collision_mask = 0
	body.add_to_group("nav_source")
	for y in range(rect.position.y, rect.end.y):
		var x := rect.position.x
		while x < rect.end.x:
			if type_at_cell(Vector2i(x, y)) != T.WATER:
				x += 1
				continue
			var x0 := x
			while x < rect.end.x and type_at_cell(Vector2i(x, y)) == T.WATER:
				x += 1
			var a := cell_center(Vector2i(x0, y))
			var b := cell_center(Vector2i(x - 1, y))
			var poly := CollisionPolygon2D.new()
			poly.polygon = PackedVector2Array([a + Vector2(0, -17), b + Vector2(33, 0), b + Vector2(0, 17), a + Vector2(-33, 0)])
			body.add_child(poly)
	add_child(body)
	# Rìa bản đồ
	var wall := StaticBody2D.new()
	wall.name = "Edge"
	wall.collision_layer = L_OBSTACLE
	wall.collision_mask = 0
	for i in 4:
		var seg := CollisionShape2D.new()
		var s := SegmentShape2D.new()
		s.a = corners[i]
		s.b = corners[(i + 1) % 4]
		seg.shape = s
		wall.add_child(seg)
	add_child(wall)


func _collect() -> void:
	for n in get_tree().get_nodes_in_group("hide_spot"):
		hide_points.append((n as Node2D).global_position + Vector2(0, -8))
	for n in objects.get_children():
		if n is GatherSpot:
			spots.append(n)
	for n in objects.get_children():
		if n is QuestNpc:
			npcs.append(n)
		elif n is Secret:
			secrets.append(n)
	for m in $PatrolRoute.get_children():
		patrol.append((m as Node2D).global_position)
		patrol_stop.append(String(m.name).begins_with("Stop"))
	if has_node("GuardRoute"):
		for m in $GuardRoute.get_children():
			guard_route.append((m as Node2D).global_position)
			guard_stop.append(String(m.name).begins_with("Stop"))
	if has_node("VillagerSpots"):
		for m in $VillagerSpots.get_children():
			villager_points.append((m as Node2D).global_position)
	player_start = $PlayerStart.global_position
	quan_start = $QuanStart.global_position
	guard_start = $GuardStart.global_position if has_node("GuardStart") else quan_start


func _build_nav() -> void:
	nav_region = NavigationRegion2D.new()
	nav_region.name = "Nav"
	var np := NavigationPolygon.new()
	var c := corners
	np.add_outline(PackedVector2Array([c[0] + Vector2(0, 8), c[1] + Vector2(-14, 0), c[2] + Vector2(0, -8), c[3] + Vector2(14, 0)]))
	np.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	np.parsed_collision_mask = L_OBSTACLE | L_WATER
	np.source_geometry_mode = NavigationPolygon.SOURCE_GEOMETRY_GROUPS_WITH_CHILDREN
	np.source_geometry_group_name = "nav_source"
	np.agent_radius = 11.0
	nav_region.navigation_polygon = np
	add_child(nav_region)
	nav_region.bake_navigation_polygon(false)

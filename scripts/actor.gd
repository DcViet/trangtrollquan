class_name Actor
extends CharacterBody2D
## Nhân vật: CharacterBody2D đi tự do (không theo ô), có tăng tốc / giảm tốc,
## trượt dọc tường khi va chạm. NPC tìm đường bằng NavigationAgent2D (đường đi
## được kéo thẳng, không gấp khúc theo lưới). Ảnh 4 hướng × 3 tư thế, bóng chân,
## bong bóng thoại.
##
## Tốc độ tính theo "mặt đất" (px/giây, xem Village.to_ground): đi lên/xuống màn
## hình chậm hơn sang ngang đúng như góc nhìn isometric.

const WALK_SEQ := [1, 0, 2, 0]   # walk1, idle, walk2, idle

var village: Village
var accel := 1500.0
var heading := Vector2(1, 1).normalized()   # hướng mặt, toạ độ mặt đất
var face_front := true
var face_left := false
var moving := false
var anim_t := 0.0
var frames := {}
var sprite: Sprite2D
var agent: NavigationAgent2D
var nav_active := false
var stuck_t := 0.0
var bubble: PanelContainer
var bubble_label: Label
var bubble_t := 0.0


func setup(v: Village, char_name: String, start: Vector2) -> void:
	village = v
	position = start
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = Village.L_ACTOR
	collision_mask = Village.L_OBSTACLE | Village.L_WATER
	var cs := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 8
	cs.shape = circle
	add_child(cs)
	for f in ["front", "back"]:
		for s in ["l", "r"]:
			var base := "res://assets/characters/char_%s_%s_%s_" % [char_name, f, s]
			frames[f + "_" + s] = [load(base + "idle.png"), load(base + "walk1.png"), load(base + "walk2.png")]
	sprite = Sprite2D.new()
	sprite.centered = false
	sprite.offset = Vector2(-48, -86)
	add_child(sprite)
	agent = NavigationAgent2D.new()
	agent.path_desired_distance = 12
	agent.target_desired_distance = 14
	agent.path_max_distance = 60
	add_child(agent)
	_make_bubble()
	_refresh()


func _make_bubble() -> void:
	bubble = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 0.97, 0.88, 0.95)
	sb.border_color = Color(0.35, 0.2, 0.1)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	bubble.add_theme_stylebox_override("panel", sb)
	bubble_label = Label.new()
	bubble_label.add_theme_font_size_override("font_size", 12)
	bubble_label.add_theme_color_override("font_color", Color(0.2, 0.1, 0.05))
	bubble.add_child(bubble_label)
	bubble.z_index = 20
	bubble.visible = false
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bubble)


func say(text: String, dur := 2.2) -> void:
	bubble_label.text = text
	bubble.visible = true
	bubble.reset_size()
	bubble.position = Vector2(-bubble.size.x * 0.5, -112 - bubble.size.y)
	bubble_t = dur


func go_to(pos: Vector2) -> void:
	agent.target_position = pos
	nav_active = true
	stuck_t = 0


func stop() -> void:
	nav_active = false


func has_path() -> bool:
	return nav_active


## Lái theo hướng (toạ độ mặt đất) với tốc độ spd; hướng rỗng = phanh dần.
func steer(dir_ground: Vector2, spd: float, delta: float) -> void:
	var target := Vector2.ZERO
	if dir_ground.length() > 0.01:
		target = Village.to_screen(dir_ground.normalized() * spd)
	velocity = velocity.move_toward(target, accel * delta)
	move_and_slide()
	moving = velocity.length() > 12
	if moving:
		heading = Village.to_ground(velocity).normalized()
		face_screen(velocity)


## Đi theo navmesh; trả về true khi đã tới nơi (hoặc kẹt quá lâu).
func follow_nav(delta: float, spd: float) -> bool:
	if not nav_active:
		steer(Vector2.ZERO, spd, delta)
		return true
	if agent.is_navigation_finished():
		nav_active = false
		steer(Vector2.ZERO, spd, delta)
		return true
	var next := agent.get_next_path_position()
	var d := Village.to_ground(next - global_position)
	var to_goal := Village.gdist(global_position, agent.target_position)
	steer(d, spd * clampf(to_goal / 40.0, 0.45, 1.0), delta)
	stuck_t = stuck_t + delta if velocity.length() < 10 else 0.0
	if stuck_t > 1.2:
		nav_active = false
		return true
	return false


func face_screen(sd: Vector2) -> void:
	if sd.length() < 0.001:
		return
	if absf(sd.y) > absf(sd.x) * 0.15:
		face_front = sd.y > 0
	if absf(sd.x) > absf(sd.y) * 0.3:
		face_left = sd.x < 0


func face_ground(g: Vector2) -> void:
	heading = g.normalized()
	face_screen(Village.to_screen(g))


func tick_visual(delta: float) -> void:
	# nhịp bước theo tốc độ thật
	anim_t += delta * clampf(Village.to_ground(velocity).length() / 140.0, 0.6, 1.6)
	if bubble_t > 0:
		bubble_t -= delta
		if bubble_t <= 0:
			bubble.visible = false
	_refresh()


func _refresh() -> void:
	var key := ("front_" if face_front else "back_") + ("l" if face_left else "r")
	var f: Array = frames[key]
	var idx := 0
	if moving:
		idx = WALK_SEQ[int(anim_t * 8.0) % WALK_SEQ.size()]
	sprite.texture = f[idx]
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.42))
	draw_circle(Vector2(2, 1), 18, Color(0.05, 0.08, 0.02, 0.18))
	draw_circle(Vector2(1, 0), 12, Color(0.05, 0.08, 0.02, 0.18))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

class_name Quan
extends Actor
## Quan Tri phủ: tuần tra quanh làng, bị mồi thơm dụ, dính bẫy, nghi ngờ và đuổi Quỳnh.

signal caught_player
signal lure_eaten
signal lost_player(hidden: bool)
signal feast_revealed

enum S { PATROL, PAUSE, LURED, EATING, STUNNED, CHASE, SEARCH, FEAST_GO, FEAST_WAIT, FEAST_REVEAL }

# ---------- Thông số cân bằng (khoảng cách tính trên mặt đất, 1 ô ≈ 47 px) ----------
const PATROL_SPEED := 95.0
const CHASE_SPEED := 158.0
const VIEW_RANGE := 260.0
const VIEW_RANGE_ANGRY := 350.0
const VIEW_HALF_ANGLE := deg_to_rad(48)
const SUSPECT_RATE := 32.0       # /giây khi thấy Quỳnh
const SUSPECT_NEAR_BONUS := 35.0 # thêm khi Quỳnh đứng gần (< 140 px)
const SUSPECT_DECAY := 9.0
const LURE_RADIUS := 420.0
const LOSE_TRACK_TIME := 2.6
const PAUSE_TIME := 2.2
const CATCH_DIST := 30.0
const FEAST_WAIT_TIME := 14.0   # giây quan ngồi chờ mầm đá chín
const FEAST_RING := 62.0       # bán kính vòng đi quanh nồi (px mặt đất, ~1,3 ô)
const FEAST_VIEW_MUL := 0.55    # đói, mắt dán vào nồi: nhìn kém hẳn

const LINES_PAUSE := ["Hừm... làng này yên ổn quá.", "Ta là quan phụ mẫu!", "Đứa nào lảng vảng đấy?", "E hèm!"]
const LINES_CHASE := ["Thằng Quỳnh kia! Đứng lại!", "Bắt lấy nó!", "Lại là mày à Quỳnh!"]
const LINES_LOST := ["Nó biến đâu mất rồi?", "Hừ, trốn kỹ thật...", "Để ta tìm được thì biết tay!"]
const LINES_HUNGRY := ["Mầm đá chín chưa hả?", "Sao mầm đá lâu chín thế?!", "Bụng ta sôi ùng ục rồi...", "Đói quá... đói lả cả người..."]
const LINES_EAT := ["Ồ! Mồi thơm của ai đánh rơi?", "Thơm quá... ăn thử miếng.", "Của rơi thì quan nhặt!"]

var state: S = S.PATROL
var wp_i := 0
var state_t := 0.0
var suspicion := 0.0
var suspect_mul := 1.0           # Tiếng tăm cao -> nghi nhanh hơn
var angry_t := 0.0
var wet_t := 0.0
var player: Player
var lure: Node2D = null
var last_seen := Vector2.ZERO
var lost_t := 0.0
var repath_t := 0.0
var look_angle := 0.0
var look_base := Vector2.ZERO
var stun_kind := ""
var stun_dur := 0.0
var hop_dir := Vector2.ZERO
var hop_t := 0.0
var splash_pos := Vector2.INF
var stun_origin := Vector2.ZERO
var feast: Node2D = null
var feast_t := 0.0
var feast_line := 0
var pace_t := 0.0
var pace_angle := 0.0
var reveal_said := false
var rng := RandomNumberGenerator.new()
# cấu hình theo phản diện (Levels.VILLAINS / Levels.GUARD)
var display_name := "Quan"
var sprite_tint := Color.WHITE
var is_guard := false
var route: Array[Vector2] = []
var route_stop: Array[bool] = []
var home := Vector2.ZERO
var patrol_speed := PATROL_SPEED
var chase_speed := CHASE_SPEED
var view_mul := 1.0
var lure_mul := 1.0
var ignores_lure := false
var lines_pause: Array = LINES_PAUSE
var lines_chase: Array = LINES_CHASE
var lure_refuse := ""
var refused_lure: Node2D = null


func start(v: Village, p: Player, prof: Dictionary, guard := false) -> void:
	is_guard = guard
	home = v.guard_start if guard else v.quan_start
	route = v.guard_route if guard else v.patrol
	route_stop = v.guard_stop if guard else v.patrol_stop
	setup(v, "npc_tri_phu_nghiem_khac", home)
	player = p
	display_name = prof.get("name", "Quan")
	sprite_tint = prof.get("tint", Color.WHITE)
	sprite.modulate = sprite_tint
	patrol_speed = PATROL_SPEED * prof.get("speed", 1.0)
	chase_speed = CHASE_SPEED * prof.get("speed", 1.0)
	view_mul = prof.get("view", 1.0)
	lure_mul = prof.get("lure", 1.0)
	ignores_lure = prof.get("ignores_lure", false)
	lines_pause = prof.get("pause", LINES_PAUSE)
	lines_chase = prof.get("chase", LINES_CHASE)
	lure_refuse = prof.get("lure_refuse", "")
	# nhãn tên nhỏ trên đầu để phân biệt quan / lính
	var tag := Label.new()
	tag.text = display_name
	tag.add_theme_font_size_override("font_size", 11)
	tag.add_theme_color_override("font_color", Color(1, 0.95, 0.8) if not guard else Color(0.85, 0.9, 1))
	tag.add_theme_color_override("font_outline_color", Color(0.15, 0.06, 0.02))
	tag.add_theme_constant_override("outline_size", 4)
	tag.position = Vector2(-40, 2)
	tag.size = Vector2(80, 16)
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tag)
	accel = 900.0
	rng.randomize()
	reset_to_home()


func reset_to_home() -> void:
	position = home
	velocity = Vector2.ZERO
	state = S.PATROL
	suspicion = 0
	angry_t = 0
	wet_t = 0
	lure = null
	feast = null
	feast_t = 0
	wp_i = 1
	collision_mask = Village.L_OBSTACLE | Village.L_WATER
	_unstun_visual()
	_goto_wp()


func _goto_wp() -> void:
	if has_feast():
		_go_feast()
		return
	go_to(route[wp_i])
	state = S.PATROL


# ---------------------------------------------------------------- mầm đá
func has_feast() -> bool:
	return feast != null and is_instance_valid(feast) and feast.get("armed")


func in_feast() -> bool:
	return state in [S.FEAST_GO, S.FEAST_WAIT, S.FEAST_REVEAL] or (state == S.STUNNED and has_feast())


## Quỳnh bày nồi mầm đá: quan đang rảnh thì bỏ tuần tra tới ngay, đang bận thì xong việc mới tới.
func invite(f: Node2D) -> void:
	if is_guard:
		return
	feast = f
	feast_t = 0
	feast_line = 0
	if state in [S.PATROL, S.PAUSE, S.SEARCH, S.LURED]:
		say("Mời quan ăn mầm đá? Của ngon hiếm có, ta tới ngay!", 2.4)
		_go_feast()


func _seat() -> Vector2:
	return feast.get("at") + Vector2(-34, 14)


func _go_feast() -> void:
	state = S.FEAST_GO
	state_t = 0
	go_to(_seat())


func _tick_feast(delta: float, spd_mul: float) -> void:
	if state != S.FEAST_REVEAL and not has_feast():
		feast = null
		_goto_wp()
		return
	match state:
		S.FEAST_GO:
			if follow_nav(delta, patrol_speed * 1.2 * spd_mul):
				state = S.FEAST_WAIT
				state_t = 0
				pace_t = 2.0
				say("Nào, mầm đá đâu? Ta chờ đây.", 2.0)
		S.FEAST_WAIT:
			feast_t += delta
			var h := feast_t / FEAST_WAIT_TIME
			if feast_line < LINES_HUNGRY.size() and h > 0.12 + 0.22 * feast_line:
				say(LINES_HUNGRY[feast_line], 2.2)
				feast_line += 1
			if nav_active:
				# đói sốt ruột, đi đi lại lại quanh nồi
				if follow_nav(delta, patrol_speed * 0.85 * spd_mul):
					pace_t = rng.randf_range(0.5, 1.1)
			else:
				steer(Vector2.ZERO, patrol_speed, delta)
				face_ground(Village.to_ground(feast.get("at") - position))
				pace_t -= delta
				if pace_t <= 0:
					# đi vòng quanh nồi, cách chừng một bước chân — gài bẫy trên vòng này là trúng
					pace_angle += rng.randf_range(0.9, 1.4)
					var off := Vector2.RIGHT.rotated(pace_angle) * FEAST_RING
					go_to(feast.get("at") + Village.to_screen(off))
			if feast_t >= FEAST_WAIT_TIME:
				stop()
				state = S.FEAST_REVEAL
				state_t = 0
				reveal_said = false
				face_ground(Village.to_ground(feast.get("at") - position))
				say("Chín rồi à? Ơ... hũ tương ghi chữ «Đại phong»?", 2.4)
		S.FEAST_REVEAL:
			steer(Vector2.ZERO, patrol_speed, delta)
			if state_t > 2.4 and not reveal_said:
				reveal_said = true
				say("Đại phong là gió lớn, gió lớn đổ chùa, đổ chùa tượng lo... LỌ TƯƠNG! Thằng Quỳnh!!!", 3.2)
				if is_instance_valid(feast):
					feast.call("consume")
				feast = null
				feast_t = 0
				angry_t = 20.0
				feast_revealed.emit()
			if state_t > 4.2:
				_goto_wp()


func can_trigger_traps() -> bool:
	if state == S.STUNNED:
		return stun_kind == "crab" or stun_kind == "bird"
	return state != S.EATING and state != S.FEAST_REVEAL


func view_range() -> float:
	var r := (VIEW_RANGE_ANGRY if angry_t > 0 else VIEW_RANGE) * view_mul
	return r * FEAST_VIEW_MUL if state == S.FEAST_WAIT else r


func view_half() -> float:
	return VIEW_HALF_ANGLE * 0.7 if state == S.FEAST_WAIT else VIEW_HALF_ANGLE


func view_dir() -> Vector2:
	return heading


func can_see_player() -> bool:
	if state == S.STUNNED or state == S.EATING:
		return false
	var d := Village.to_ground(player.position - position)
	var dist := d.length()
	if dist < 45:
		return true
	if player.in_hiding:
		return false
	if dist > view_range():
		return false
	if absf(heading.angle_to(d)) > view_half():
		return false
	return village.line_of_sight(position, player.position)


func sees_anywhere(radius: float) -> bool:
	if player.in_hiding:
		return false
	return Village.gdist(position, player.position) <= radius and village.line_of_sight(position, player.position)


func tick(delta: float) -> void:
	state_t += delta
	angry_t = maxf(angry_t - delta, 0)
	if wet_t > 0:
		wet_t -= delta
		sprite.modulate = sprite_tint * Color(0.65, 0.8, 1.0) if wet_t > 0 else sprite_tint
	var spd_mul := 0.8 if wet_t > 0 else 1.0

	var seen := can_see_player()
	if seen and state != S.CHASE:
		var near := SUSPECT_NEAR_BONUS if Village.gdist(position, player.position) < 140 else 0.0
		suspicion = minf(suspicion + (SUSPECT_RATE + near) * suspect_mul * delta, 100)
		if state == S.PAUSE:
			face_ground(Village.to_ground(player.position - position))
		if suspicion >= 100:
			_start_chase()
	elif state != S.CHASE:
		suspicion = maxf(suspicion - SUSPECT_DECAY * delta, 0)

	match state:
		S.PATROL:
			if _check_lure():
				pass
			elif follow_nav(delta, patrol_speed * spd_mul):
				if route_stop[wp_i]:
					state = S.PAUSE
					state_t = 0
					look_angle = 0
					look_base = heading
					if rng.randf() < 0.4:
						say(lines_pause[rng.randi() % lines_pause.size()])
				else:
					wp_i = (wp_i + 1) % route.size()
					go_to(route[wp_i])
		S.PAUSE:
			steer(Vector2.ZERO, patrol_speed, delta)
			look_angle += delta * 2.6
			if not seen:
				face_ground(look_base.rotated(sin(look_angle) * 1.3))
			if not _check_lure() and state_t > PAUSE_TIME:
				wp_i = (wp_i + 1) % route.size()
				_goto_wp()
		S.LURED:
			if not is_instance_valid(lure) or not lure.get("armed"):
				_goto_wp()
			elif follow_nav(delta, patrol_speed * 1.3 * spd_mul) or Village.gdist(position, lure.get("at")) < 24:
				state = S.EATING
				state_t = 0
				say(LINES_EAT[rng.randi() % LINES_EAT.size()], 2.6)
		S.EATING:
			steer(Vector2.ZERO, patrol_speed, delta)
			sprite.position.y = -absf(sin(state_t * 10)) * 3
			if state_t > 2.8:
				sprite.position.y = 0
				if is_instance_valid(lure):
					lure.call("consume")
				lure = null
				lure_eaten.emit()
				_goto_wp()
		S.STUNNED:
			_tick_stun(delta)
		S.CHASE:
			_tick_chase(delta, seen, spd_mul)
		S.FEAST_GO, S.FEAST_WAIT, S.FEAST_REVEAL:
			_tick_feast(delta, spd_mul)
		S.SEARCH:
			look_angle += delta * 3.5
			if follow_nav(delta, patrol_speed * spd_mul):
				face_ground(look_base.rotated(sin(look_angle) * 1.6))
				if state_t > 3.5:
					say(LINES_LOST[rng.randi() % LINES_LOST.size()])
					suspicion = 35
					_goto_wp()
	tick_visual(delta)


func _check_lure() -> bool:
	if lure == null or not is_instance_valid(lure) or not lure.get("armed"):
		return false
	if Village.gdist(position, lure.get("at")) > LURE_RADIUS * lure_mul:
		return false
	if ignores_lure or lure_mul <= 0.0:
		if lure_refuse != "" and refused_lure != lure:
			refused_lure = lure
			say(lure_refuse, 2.2)
		return false
	go_to(lure.get("at"))
	state = S.LURED
	state_t = 0
	say("Hửm? Mùi gì thơm thế nhỉ...", 1.6)
	return true


func _start_chase() -> void:
	state = S.CHASE
	state_t = 0
	lost_t = 0
	repath_t = 0
	suspicion = 100
	last_seen = player.position
	say(lines_chase[rng.randi() % lines_chase.size()], 2.0)


func _tick_chase(delta: float, seen: bool, spd_mul: float) -> void:
	if seen:
		last_seen = player.position
		lost_t = 0
	else:
		lost_t += delta
	repath_t -= delta
	if repath_t <= 0:
		repath_t = 0.25
		go_to(last_seen)
	follow_nav(delta, chase_speed * spd_mul)
	if Village.gdist(position, player.position) < CATCH_DIST and not player.invulnerable:
		caught_player.emit()
		return
	if lost_t > LOSE_TRACK_TIME:
		lost_player.emit(player.in_hiding)
		state = S.SEARCH
		state_t = 0
		look_base = heading
		suspicion = 70
		go_to(last_seen)


## Bị Quỳnh đối lại trúng: đứng cứng họng một lúc rồi bỏ đi tuần tiếp.
func speechless(line: String, dur := 3.0) -> void:
	state = S.STUNNED
	state_t = 0
	stun_kind = "speechless"
	stun_dur = dur
	velocity = Vector2.ZERO
	stop()
	_unstun_visual()
	suspicion = 0
	say(line, dur)


## Bị trúng bẫy. kind: trip / worm / crab / bird. Trả về true nếu ngã xuống nước.
func hit_by_trap(kind: String, trap_pos: Vector2) -> bool:
	state = S.STUNNED
	state_t = 0
	stun_kind = kind
	stun_origin = trap_pos
	velocity = Vector2.ZERO
	stop()
	_unstun_visual()
	var splashed := false
	match kind:
		"trip":
			splash_pos = village.water_near(trap_pos)
			if splash_pos != Vector2.INF:
				splashed = true
				stun_dur = 3.6
				collision_mask = 0
				say("Á á á!!! Ùm!", 2.0)
			else:
				stun_dur = 2.6
				sprite.rotation = -1.35 if face_left else 1.35
				sprite.position = Vector2(0, -14)
				say(["Ối giời ơi! Cái lưng ta!", "Đứa nào giăng dây đây?!"][rng.randi() % 2])
		"worm":
			stun_dur = 3.0
			say(["Ngứa quá! Giun bò vào áo!", "Ối ối ối! Nhột quá!"][rng.randi() % 2])
		"crab":
			stun_dur = 3.0
			hop_t = 0
			say(["Á! Cua kẹp ngón chân!", "Buông ra! Buông ra!"][rng.randi() % 2])
		"bird":
			stun_dur = 3.2
			hop_t = 0
			say(["Chim ở đâu ra lắm thế này!", "Cái mũ của ta!!"][rng.randi() % 2])
	angry_t = 10.0
	return splashed


func _tick_stun(delta: float) -> void:
	match stun_kind:
		"trip":
			if splash_pos != Vector2.INF:
				if state_t < 0.35:
					position = stun_origin.lerp(splash_pos, state_t / 0.35)
				else:
					position = splash_pos
					sprite.region_enabled = true
					sprite.region_rect = Rect2(0, 0, 96, 68)
					sprite.position = Vector2(0, 18 + sin(state_t * 6) * 2)
				if state_t >= stun_dur:
					position = stun_origin
					collision_mask = Village.L_OBSTACLE | Village.L_WATER
					wet_t = 20.0
		"worm":
			sprite.position.x = sin(state_t * 45) * 4
			face_left = int(state_t * 5) % 2 == 0
		"crab", "bird":
			hop_t -= delta
			if hop_t <= 0:
				hop_t = 0.45 if stun_kind == "crab" else 0.6
				hop_dir = Vector2.RIGHT.rotated(rng.randf() * TAU)
			steer(hop_dir, 120.0 if stun_kind == "crab" else 170.0, delta)
			if get_slide_collision_count() > 0:
				hop_t = 0
			if stun_kind == "crab":
				sprite.position.y = -absf(sin(state_t * 11)) * 14
			queue_redraw()
	if stun_kind == "speechless":
		sprite.position.x = sin(state_t * 30) * 1.5 if state_t < 0.8 else 0.0
		if state_t >= stun_dur:
			_unstun_visual()
			suspicion = 0
			_goto_wp()
		return
	if state_t >= stun_dur:
		_unstun_visual()
		say(["Đứa nào?! Ra đây!", "Hừ! Ta mà bắt được thì...", "Tức quá đi mất!"][rng.randi() % 3], 1.8)
		if sees_anywhere(280.0):
			suspicion = minf(suspicion + 55, 100)
			if suspicion >= 100:
				_start_chase()
				return
		_goto_wp()


func _unstun_visual() -> void:
	sprite.rotation = 0
	sprite.position = Vector2.ZERO
	sprite.region_enabled = false


func _draw() -> void:
	if state == S.STUNNED and stun_kind == "trip" and splash_pos != Vector2.INF and state_t >= 0.35:
		draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.45))
		var r := 20 + fmod(state_t * 18, 14)
		draw_arc(Vector2.ZERO, r, 0, TAU, 24, Color(1, 1, 1, 0.7), 2)
		draw_arc(Vector2.ZERO, r * 0.6, 0, TAU, 24, Color(1, 1, 1, 0.5), 2)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		return
	super._draw()
	if state == S.STUNNED and stun_kind == "bird":
		for i in 5:
			var a := state_t * 5.0 + i * TAU / 5
			var p := Vector2(cos(a) * 26, -92 + sin(a) * 9)
			var flap := sin(state_t * 30 + i) * 3
			draw_polyline(PackedVector2Array([p + Vector2(-5, -flap), p, p + Vector2(5, -flap)]), Color(0.15, 0.1, 0.05), 2)
	if state == S.STUNNED and stun_kind == "worm":
		for i in 3:
			var a := state_t * 7.0 + i * 2.1
			draw_circle(Vector2(cos(a) * 14, -45 + sin(a * 1.3) * 18), 2.5, Color(0.8, 0.45, 0.45))
	if state == S.FEAST_WAIT:
		# thanh "đói" trên đầu
		var h := clampf(feast_t / FEAST_WAIT_TIME, 0, 1)
		draw_rect(Rect2(-22, -98, 44, 6), Color(0.2, 0.12, 0.06, 0.8))
		draw_rect(Rect2(-21, -97, 42 * h, 4), Color(1, 0.6 - 0.4 * h, 0.15))
		draw_string(ThemeDB.fallback_font, Vector2(-30, -102), "đói", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(0.3, 0.15, 0.05))
	if state == S.CHASE:
		draw_string(ThemeDB.fallback_font, Vector2(-6, -100), "!", HORIZONTAL_ALIGNMENT_CENTER, -1, 26, Color(0.9, 0.1, 0.1))

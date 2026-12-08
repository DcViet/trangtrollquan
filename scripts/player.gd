class_name Player
extends Actor
## Quỳnh: WASD/mũi tên (đi tự do, có quán tính nhẹ) hoặc nhấp/chạm để tự tìm đường.
## Đứng trong bụi tre là đang nấp.

const SPEED := 175.0          # px/giây trên mặt đất (~3.7 ô/giây)

var in_hiding := false
var tint := Color.WHITE          # màu áo (trang phục)
var invulnerable := false
var inv_t := 0.0


func start(v: Village) -> void:
	setup(v, "quynh", v.player_start)
	accel = 1800.0


func respawn() -> void:
	position = village.player_start
	velocity = Vector2.ZERO
	stop()
	inv_t = 2.5


func tick(delta: float) -> void:
	# InputMap: WASD / mũi tên / tay cầm / VirtualJoystick (Godot 4.7) đều đổ về 4 action move_*
	var v := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if v.length() > 0.1:
		stop()
		steer(v, SPEED, delta)
	else:
		follow_nav(delta, SPEED)
	inv_t = maxf(inv_t - delta, 0)
	invulnerable = inv_t > 0
	in_hiding = village.is_hide_spot(position)
	var a := 0.55 if in_hiding else 1.0
	if invulnerable:
		a = 0.5 + 0.5 * absf(sin(inv_t * 12))
	sprite.modulate = Color(tint.r, tint.g, tint.b, a)
	tick_visual(delta)

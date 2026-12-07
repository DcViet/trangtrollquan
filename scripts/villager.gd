class_name Villager
extends Actor
## Bà Tú bán bánh: đi lại giữa lò bánh, chợ, bến. Lỡ dẫm bẫy thì mắng ầm lên;
## gặp Quỳnh thì thỉnh thoảng cho nắm thóc.

const SPEED := 70.0

var target_i := 0
var wait_t := 2.0
var gift_cd := 0.0
var rng := RandomNumberGenerator.new()


func start(v: Village) -> void:
	setup(v, "npc_ba_tu", v.villager_points[0])
	rng.randomize()


func tick(delta: float) -> void:
	gift_cd = maxf(gift_cd - delta, 0)
	if wait_t > 0:
		wait_t -= delta
		steer(Vector2.ZERO, SPEED, delta)
		if wait_t <= 0:
			var n := village.villager_points.size()
			target_i = (target_i + 1 + rng.randi() % 2) % n
			go_to(village.villager_points[target_i])
	elif follow_nav(delta, SPEED):
		wait_t = rng.randf_range(3.0, 6.0)
	tick_visual(delta)


func scold() -> void:
	say(["Quỳnh ơi là Quỳnh! Bẫy cả bà già à?", "Ối dào! Cái thằng ranh này!"][rng.randi() % 2], 2.5)

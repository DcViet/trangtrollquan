class_name Joystick
extends Control
## Joystick ảo cho màn hình cảm ứng. Đặt ở góc trái dưới; chạm vào đâu trong vùng
## thì tâm cần gạt nhảy tới đó (kiểu "floating"), kéo để đi. Chuột cũng dùng được.
## Đọc hướng qua `dir` (Vector2, độ dài 0..1).

const BASE_RADIUS := 78.0   # bán kính cần gạt
const BASE_KNOB := 32.0

var RADIUS := BASE_RADIUS
var KNOB := BASE_KNOB
const DEAD := 0.12

var dir := Vector2.ZERO
var active := false
var touch_id := -1
var center := Vector2.ZERO
var knob := Vector2.ZERO
var rest := Vector2.ZERO


func set_size_mul(m: float) -> void:
	RADIUS = BASE_RADIUS * m
	KNOB = BASE_KNOB * m
	queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_layout)
	_layout()


func _layout() -> void:
	rest = size * 0.5
	if not active:
		center = rest
		knob = rest
	queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed and not active:
			_begin(e.index, e.position)
		elif not e.pressed and e.index == touch_id:
			_end()
		accept_event()
	elif e is InputEventScreenDrag and e.index == touch_id:
		_drag(e.position)
		accept_event()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed and not active:
			_begin(-2, e.position)
		elif not e.pressed and touch_id == -2:
			_end()
		accept_event()
	elif e is InputEventMouseMotion and touch_id == -2:
		_drag(e.position)
		accept_event()


func _begin(id: int, p: Vector2) -> void:
	active = true
	touch_id = id
	center = p
	knob = p
	dir = Vector2.ZERO
	queue_redraw()


func _drag(p: Vector2) -> void:
	var d := p - center
	if d.length() > RADIUS:
		d = d.normalized() * RADIUS
	knob = center + d
	var v := d / RADIUS
	dir = Vector2.ZERO if v.length() < DEAD else v
	queue_redraw()


func _end() -> void:
	active = false
	touch_id = -1
	dir = Vector2.ZERO
	center = rest
	knob = rest
	queue_redraw()


func _draw() -> void:
	var a := 0.55 if active else 0.3
	draw_circle(center, RADIUS + 6, Color(0.15, 0.08, 0.03, a * 0.6))
	draw_circle(center, RADIUS, Color(0.95, 0.85, 0.6, a * 0.5))
	draw_arc(center, RADIUS, 0, TAU, 40, Color(0.4, 0.22, 0.08, a), 3)
	for i in 4:
		var ang := i * TAU / 4
		var p := center + Vector2.RIGHT.rotated(ang) * (RADIUS - 12)
		var tri := PackedVector2Array([p + Vector2.RIGHT.rotated(ang) * 7,
			p + Vector2.RIGHT.rotated(ang + 2.2) * 6, p + Vector2.RIGHT.rotated(ang - 2.2) * 6])
		draw_colored_polygon(tri, Color(0.4, 0.22, 0.08, a))
	draw_circle(knob + Vector2(2, 3), KNOB, Color(0, 0, 0, a * 0.4))
	draw_circle(knob, KNOB, Color(0.85, 0.5, 0.15, a + 0.3))
	draw_circle(knob, KNOB - 6, Color(1.0, 0.75, 0.35, a + 0.3))

@tool
class_name GatherSpot
extends Node2D
## Điểm nhặt nguyên liệu: Quỳnh đi ngang qua là tự nhặt; mọc lại sau một lúc.
## Kéo thả trong editor, chọn "res" ở Inspector.

const RESPAWN := 22.0
const TEX := {
	"tre": "spot_gather_bamboo", "day_may": "spot_gather_vine",
	"thoc": "spot_gather_grain", "giun": "spot_gather_soil",
}

@export_enum("tre", "day_may", "thoc", "giun") var res := "tre":
	set(v):
		res = v
		_rebuild()

var available := true
var respawn_mul := 1.0           # Tiếng tăm cao -> mọc nhanh hơn
var timer := 0.0
var t := 0.0
var spr: Sprite2D
var sparkle: Sprite2D


func _ready() -> void:
	_rebuild()
	if not Engine.is_editor_hint():
		add_to_group("gather_spot")


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for c in get_children():
		remove_child(c)
		c.queue_free()
	spr = Sprite2D.new()
	spr.texture = load("res://assets/spots/%s.png" % TEX[res])
	spr.centered = false
	spr.offset = Vector2(-spr.texture.get_width() * 0.5, -spr.texture.get_height())
	spr.scale = Vector2(0.8, 0.8)
	spr.position = Vector2(0, 4)
	add_child(spr)
	sparkle = Sprite2D.new()
	sparkle.texture = load("res://assets/fx/fx_sparkle.png")
	sparkle.scale = Vector2(0.4, 0.4)
	sparkle.position = Vector2(10, -spr.texture.get_height() * 0.7)
	add_child(sparkle)


func take() -> bool:
	if not available:
		return false
	available = false
	timer = RESPAWN * respawn_mul
	spr.modulate = Color(1, 1, 1, 0.25)
	sparkle.visible = false
	return true


func reset() -> void:
	available = true
	timer = 0
	spr.modulate = Color.WHITE
	sparkle.visible = true


func tick(delta: float) -> void:
	t += delta
	if not available:
		timer -= delta
		if timer <= 0:
			reset()
	sparkle.rotation = t
	sparkle.modulate.a = 0.6 + 0.4 * sin(t * 4)

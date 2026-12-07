@tool
class_name Secret
extends Node2D
## Đồ ẩn trên bản đồ (trong bụi tre, sau nhà, góc khuất). Chỉ lấp lánh mờ;
## Quỳnh đi tới gần là nhặt được. item trỏ tới Levels.ITEMS.

@export var item := "ca_chep_vang":
	set(v):
		item = v
		_rebuild()

var found := false
var t := 0.0
var icon: Sprite2D
var sparkle: Sprite2D


func _ready() -> void:
	_rebuild()
	if not Engine.is_editor_hint():
		add_to_group("secret")


func _rebuild() -> void:
	if not is_inside_tree() or not Levels.ITEMS.has(item):
		return
	for c in get_children():
		remove_child(c)
		c.queue_free()
	icon = Sprite2D.new()
	icon.texture = load("res://assets/" + Levels.ITEMS[item]["icon"])
	icon.scale = Vector2(0.26, 0.26)
	icon.position = Vector2(0, -12)
	add_child(icon)
	sparkle = Sprite2D.new()
	sparkle.texture = load("res://assets/fx/fx_sparkle.png")
	sparkle.scale = Vector2(0.35, 0.35)
	sparkle.position = Vector2(8, -26)
	add_child(sparkle)


func collect() -> void:
	found = true
	var tw := create_tween().set_parallel()
	tw.tween_property(icon, "position:y", -60.0, 0.6)
	tw.tween_property(self, "modulate:a", 0.0, 0.6)
	tw.chain().tween_callback(func(): visible = false)


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or found or icon == null:
		return
	t += delta
	# chỉ thấp thoáng: lúc ẩn lúc hiện cho người tinh mắt
	icon.modulate.a = 0.35 + 0.25 * sin(t * 2.0)
	sparkle.modulate.a = maxf(sin(t * 3.1), 0.0)
	sparkle.rotation = t

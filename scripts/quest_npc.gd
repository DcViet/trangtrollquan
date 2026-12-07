@tool
class_name QuestNpc
extends Node2D
## Dân làng giao nhiệm vụ. Đứng yên tại chỗ; Quỳnh tới gần bấm E (hoặc nhấp vào) để nói chuyện.
## quest_id trỏ tới Levels.QUESTS. Dấu "!" trên đầu = có việc, dấu xong = đã xong.

@export var quest_id := "ba_tu":
	set(v):
		quest_id = v
		_rebuild()
@export var char_name := "npc_ba_tu":
	set(v):
		char_name = v
		_rebuild()
@export var tint := Color.WHITE:
	set(v):
		tint = v
		_rebuild()
@export var face_left := true:
	set(v):
		face_left = v
		_rebuild()

var sprite: Sprite2D
var marker: Sprite2D
var prompt: Label
var t := 0.0
var state := 0          # 0 chưa nhận, 1 đang làm, 2 xong chờ báo, 3 đã xong


func _ready() -> void:
	_rebuild()
	if not Engine.is_editor_hint():
		add_to_group("quest_npc")


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for c in get_children():
		remove_child(c)
		c.queue_free()
	sprite = Sprite2D.new()
	sprite.texture = load("res://assets/characters/char_%s_front_%s_idle.png" % [char_name, "l" if face_left else "r"])
	sprite.centered = false
	sprite.offset = Vector2(-48, -86)
	sprite.modulate = tint
	add_child(sprite)
	marker = Sprite2D.new()
	marker.texture = load("res://assets/fx/fx_marker_npc_new.png")
	marker.scale = Vector2(0.55, 0.55)
	marker.position = Vector2(0, -104)
	add_child(marker)
	prompt = Label.new()
	prompt.text = "E: nói chuyện"
	prompt.add_theme_font_size_override("font_size", 12)
	prompt.add_theme_color_override("font_color", Color(1, 0.97, 0.85))
	prompt.add_theme_color_override("font_outline_color", Color(0.15, 0.08, 0.02))
	prompt.add_theme_constant_override("outline_size", 4)
	prompt.position = Vector2(-40, 6)
	prompt.visible = false
	prompt.z_index = 20
	add_child(prompt)
	queue_redraw()


func set_state(s: int) -> void:
	state = s
	marker.visible = s != 1 and s != 3
	marker.texture = load("res://assets/fx/fx_marker_npc_%s.png" % ("done" if s == 2 else "new"))


func show_prompt(on: bool) -> void:
	prompt.visible = on


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or marker == null:
		return
	t += delta
	marker.position.y = -104 + sin(t * 3) * 4


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.42))
	draw_circle(Vector2(2, 1), 18, Color(0.05, 0.08, 0.02, 0.2))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)

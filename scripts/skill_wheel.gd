class_name SkillWheel
extends Control
## Cụm nút kỹ năng kiểu ARPG mobile, góc phải dưới: một nút chính to + các nút bẫy
## xếp theo cung tròn quanh nó. Bấm nút bẫy = đặt ngay tại chân Quỳnh (không cần chọn trước).
## Mỗi nút có vòng hồi chiêu, mờ đi khi thiếu nguyên liệu.

signal skill_pressed(kind: String)
signal main_pressed

const MAIN_R := 52.0
const SKILL_R := 34.0
const ARC_RADIUS := 128.0
const ARC_FROM := deg_to_rad(182)     # cung từ trái sang trên (quanh nút chính)
const ARC_TO := deg_to_rad(272)

var kinds: Array = []                 # loại bẫy đang mở trong màn
var icons := {}
var afford := {}
var cooldown := {}                    # kind -> 0..1 (1 = vừa đặt)
var main_text := "ĐẶT\nBẪY"
var main_icon: Texture2D
var pressed_id := ""
var font: Font


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	font = ThemeDB.fallback_font
	for k in Trap.ORDER:
		icons[k] = load("res://assets/" + Trap.DEFS[k]["icon"])


func set_kinds(list: Array) -> void:
	kinds = list.duplicate()
	queue_redraw()


func set_state(aff: Dictionary, cd: Dictionary, main_label: String, main_tex: Texture2D) -> void:
	afford = aff
	cooldown = cd
	main_text = main_label
	main_icon = main_tex
	queue_redraw()


func _main_center() -> Vector2:
	return Vector2(size.x - MAIN_R - 14, size.y - MAIN_R - 14)


func _skill_center(i: int) -> Vector2:
	var n := maxi(kinds.size(), 1)
	var t := 0.5 if n == 1 else float(i) / (n - 1)
	var a := lerpf(ARC_FROM, ARC_TO, t)
	return _main_center() + Vector2(cos(a), sin(a)) * ARC_RADIUS


func _hit(p: Vector2) -> String:
	if p.distance_to(_main_center()) <= MAIN_R:
		return "__main"
	for i in kinds.size():
		if p.distance_to(_skill_center(i)) <= SKILL_R + 6:
			return kinds[i]
	return ""


func _gui_input(e: InputEvent) -> void:
	var down := false
	var up := false
	var pos := Vector2.ZERO
	if e is InputEventScreenTouch:
		down = e.pressed
		up = not e.pressed
		pos = e.position
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		down = e.pressed
		up = not e.pressed
		pos = e.position
	else:
		return
	var id := _hit(pos)
	if id == "":
		return          # chạm ra ngoài nút: để lọt xuống bản đồ
	accept_event()
	if down:
		pressed_id = id
		queue_redraw()
	elif up:
		if pressed_id == id:
			if id == "__main":
				main_pressed.emit()
			else:
				skill_pressed.emit(id)
		pressed_id = ""
		queue_redraw()


func _draw() -> void:
	# nút chính
	var c := _main_center()
	_button(c, MAIN_R, pressed_id == "__main", true)
	if main_icon:
		var s := MAIN_R * 1.1
		draw_texture_rect(main_icon, Rect2(c - Vector2(s, s) * 0.5 + Vector2(0, -8), Vector2(s, s)), false)
		_text(c + Vector2(0, MAIN_R - 16), main_text.replace("\n", " "), 11)
	else:
		_text(c + Vector2(0, -2), main_text, 15)
	# nút bẫy
	for i in kinds.size():
		var k: String = kinds[i]
		var p := _skill_center(i)
		var ok: bool = afford.get(k, true)
		var cd: float = cooldown.get(k, 0.0)
		_button(p, SKILL_R, pressed_id == k, ok and cd <= 0)
		var s := SKILL_R * 1.25
		draw_texture_rect(icons[k], Rect2(p - Vector2(s, s) * 0.5, Vector2(s, s)), false,
			Color(1, 1, 1, 1.0 if ok else 0.45))
		if cd > 0:
			# vòng hồi chiêu: phần tối thu dần theo chiều kim đồng hồ
			var pts := PackedVector2Array([p])
			var n := 24
			for j in n + 1:
				var a := -PI / 2 + TAU * cd * j / n
				pts.append(p + Vector2(cos(a), sin(a)) * (SKILL_R + 2))
			draw_colored_polygon(pts, Color(0, 0, 0, 0.55))
		# nhãn phím tắt / số lượng tối thiểu
		_text(p + Vector2(0, SKILL_R + 12), str(Trap.ORDER.find(k) + 1), 11)
		if not ok:
			_text(p, "thiếu\nđồ", 10, Color(1, 0.75, 0.6))


func _button(c: Vector2, r: float, pressed: bool, enabled: bool) -> void:
	var base := Color(0.62, 0.38, 0.14) if enabled else Color(0.4, 0.35, 0.3)
	if pressed:
		base = base.darkened(0.25)
	draw_circle(c + Vector2(3, 4), r + 4, Color(0, 0, 0, 0.35))
	draw_circle(c, r + 4, Color(0.3, 0.17, 0.06, 0.95))
	draw_circle(c, r, base)
	draw_arc(c, r - 3, 0, TAU, 40, Color(1, 0.85, 0.55, 0.5 if enabled else 0.2), 2)


func _text(at: Vector2, s: String, size: int, col := Color(1, 0.95, 0.8)) -> void:
	var lines := s.split("\n")
	var y := at.y - (lines.size() - 1) * size * 0.6 + size * 0.35
	for l in lines:
		var w := font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		draw_string_outline(font, Vector2(at.x - w * 0.5, y), l, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, Color(0.15, 0.06, 0.02))
		draw_string(font, Vector2(at.x - w * 0.5, y), l, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)
		y += size * 1.2

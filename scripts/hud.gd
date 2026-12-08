class_name Hud
extends CanvasLayer
## Giao diện: thanh bực mình / nghi ngờ, mạng, giờ, huy hiệu, túi đồ, ô bẫy,
## màn hình mở đầu và kết thúc. Toàn bộ dựng bằng code.

signal start_pressed
signal place_pressed
signal talk_pressed
signal trap_selected(index: int)
signal duel_answer(index: int)
signal map_level_chosen(index: int)
signal dialog_advance
signal map_pressed
signal map_back
signal pause_pressed
signal next_pressed

const A := "res://assets/"
const RES_ORDER := ["tre", "day_may", "thoc", "giun"]
const RES_NAME := {"tre": "Tre", "day_may": "Mây", "thoc": "Thóc", "giun": "Giun"}
const RES_ICON := {"tre": "item_item_tre", "day_may": "item_item_day_may", "thoc": "item_item_thoc", "giun": "item_item_giun"}
const BADGES := {
	"wet": {"tex": "badge_boat_common", "name": "Ướt như chuột lột", "desc": "Cho quan ngã tõm xuống nước"},
	"combo": {"tex": "badge_bell_uncommon", "name": "Liên hoàn kế", "desc": "Quan dính 3 bẫy liền nhau"},
	"lure": {"tex": "badge_bell_uncommon", "tint": Color(1, 0.7, 0.75), "name": "Tham thì thâm", "desc": "Dụ bằng mồi thơm rồi cho dính bẫy"},
	"daiphong": {"tex": "badge_cake_rare", "name": "Thiết chúa Đại phong", "desc": "Quan dính 2 bẫy trong lúc chờ ăn mầm đá"},
	"bird": {"tex": "badge_hat_common", "name": "Mũ cánh chuồn bay", "desc": "Cho bầy chim vây quan"},
	"hide": {"tex": "badge_leaf_uncommon", "name": "Biến vào bụi tre", "desc": "Cắt đuôi quan khi đang nấp"},
	"clean": {"tex": "badge_seal_epic", "name": "Trạng thoát thân", "desc": "Thắng mà không mất mạng nào"},
}
const BADGE_ORDER := ["wet", "combo", "lure", "daiphong", "bird", "hide", "clean"]

var root: Control
var rage_bar: TextureProgressBar
var rage_label: Label
var sus_bar: ProgressBar
var lives_box: HBoxContainer
var weather_icon: TextureRect
var time_label: Label
var badge_rects := {}
var res_labels := {}
var trap_buttons: Array[Button] = []
var place_btn: Button
var talk_btn: Button
var joystick: VirtualJoystick
var wheel: SkillWheel
var trap_bar: HBoxContainer
var touch_mode := false
var hint_label: Label
var toast_label: Label
var combo_label: Label
var toast_tw: Tween
var title_layer: Control
var end_layer: Control
var end_text: Label
var end_badges: HBoxContainer
var duel_layer: Control
var duel_title: Label
var duel_quan: Label
var duel_quynh: Label
var duel_react: Label
var duel_timer: ProgressBar
var duel_buttons: Array[Button] = []
var weather := {}
var head_tex: AtlasTexture
var stat_bars := {}
var stat_labels := {}
var map_profile: Label
var levelup_label: Label
var villain_name := "Quan"
var duel_villain: TextureRect
var quest_label: Label
var quest_panel: PanelContainer
var end_retry: Button
var end_map: Button
var end_next: Button
var end_stars: Label
var map_layer: Control
var map_art: TextureRect
var map_buttons: Array[Button] = []
var dialog_layer: Control
var dialog_art: TextureRect
var dialog_dim: ColorRect
var dialog_title: Label
var dialog_sub: Label
var dialog_portrait: TextureRect
var dialog_name: Label
var dialog_text: Label


func _ready() -> void:
	layer = 10
	for w in ["nang", "suong", "dem"]:
		weather[w] = load(A + "ui/icon_weather_%s.png" % w)
	head_tex = AtlasTexture.new()
	head_tex.atlas = load(A + "characters/char_quynh_front_r_idle.png")
	head_tex.region = Rect2(28, 6, 40, 40)
	root = _full(Control.new())
	add_child(root)
	_build_top_left()
	_build_top_right()
	_build_bottom()
	_build_toast()
	_build_title()
	_build_map()
	_build_end()
	_build_duel()
	_build_quest_log()
	_build_dialog()


# ---------------------------------------------------------------- helpers
func _full(c: Control) -> Control:
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


func _panel_style() -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load(A + "ui/ui_panel.png")
	sb.set_texture_margin_all(18)
	sb.set_content_margin_all(12)
	return sb


func _btn_style(n: String) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load(A + "ui/ui_button_%s.png" % n)
	sb.set_texture_margin_all(10)
	sb.set_content_margin_all(6)
	return sb


func _style_button(b: Button, size := 16) -> void:
	for n in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(n, _btn_style(n))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_font_size_override("font_size", size)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, Color(0.25, 0.12, 0.04))
	b.add_theme_color_override("font_disabled_color", Color(0.45, 0.4, 0.35))


func _label(text: String, size := 16, col := Color(0.25, 0.12, 0.04)) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _outlined(l: Label, outline := 6) -> Label:
	l.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02))
	l.add_theme_constant_override("outline_size", outline)
	return l


func _icon(tex: Texture2D, s: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(s, s)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


# ---------------------------------------------------------------- dựng HUD
func _build_top_left() -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _panel_style())
	p.position = Vector2(12, 12)
	root.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	p.add_child(v)
	rage_label = _label("Quan bực mình: 0%", 15)
	v.add_child(rage_label)
	rage_bar = TextureProgressBar.new()
	rage_bar.texture_under = load(A + "ui/ui_bar_bg.png")
	rage_bar.texture_progress = load(A + "ui/ui_bar_fill.png")
	rage_bar.nine_patch_stretch = true
	rage_bar.stretch_margin_left = 6
	rage_bar.stretch_margin_right = 6
	rage_bar.stretch_margin_top = 4
	rage_bar.stretch_margin_bottom = 4
	rage_bar.custom_minimum_size = Vector2(250, 22)
	rage_bar.max_value = 100
	v.add_child(rage_bar)
	v.add_child(_label("Bị nghi ngờ", 13))
	sus_bar = ProgressBar.new()
	sus_bar.show_percentage = false
	sus_bar.custom_minimum_size = Vector2(250, 12)
	sus_bar.max_value = 100
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.25, 0.18, 0.12, 0.8)
	bg.set_corner_radius_all(4)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.85, 0.2, 0.15)
	fill.set_corner_radius_all(4)
	sus_bar.add_theme_stylebox_override("background", bg)
	sus_bar.add_theme_stylebox_override("fill", fill)
	v.add_child(sus_bar)
	lives_box = HBoxContainer.new()
	v.add_child(lives_box)
	v.add_child(HSeparator.new())
	for k in Profile.STAT_ORDER:
		var st: Dictionary = Profile.STATS[k]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		row.tooltip_text = st["desc"]
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		v.add_child(row)
		row.add_child(_icon(load(A + st["icon"]), 22))
		var l := _label("%s 1" % st["name"], 12)
		l.custom_minimum_size = Vector2(96, 0)
		row.add_child(l)
		stat_labels[k] = l
		var pb := ProgressBar.new()
		pb.show_percentage = false
		pb.custom_minimum_size = Vector2(110, 10)
		pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var pbg := StyleBoxFlat.new()
		pbg.bg_color = Color(0.25, 0.18, 0.12, 0.8)
		pbg.set_corner_radius_all(4)
		var pf := StyleBoxFlat.new()
		pf.bg_color = st["color"]
		pf.set_corner_radius_all(4)
		pb.add_theme_stylebox_override("background", pbg)
		pb.add_theme_stylebox_override("fill", pf)
		row.add_child(pb)
		stat_bars[k] = pb


func _build_top_right() -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _panel_style())
	p.anchor_left = 1
	p.anchor_right = 1
	p.offset_left = -350
	p.offset_right = -12
	p.offset_top = 12
	root.add_child(p)
	var v := VBoxContainer.new()
	p.add_child(v)
	var h := HBoxContainer.new()
	v.add_child(h)
	weather_icon = _icon(weather["nang"], 40)
	h.add_child(weather_icon)
	time_label = _label("Còn 6:00", 20)
	time_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(time_label)
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 2)
	v.add_child(bh)
	for k in BADGE_ORDER:
		var r := _icon(load(A + "badges/badge_locked.png"), 42)
		r.mouse_filter = Control.MOUSE_FILTER_STOP
		r.tooltip_text = "%s\n%s" % [BADGES[k]["name"], BADGES[k]["desc"]]
		bh.add_child(r)
		badge_rects[k] = r


func _build_bottom() -> void:
	# Túi nguyên liệu
	var rp := PanelContainer.new()
	rp.add_theme_stylebox_override("panel", _panel_style())
	rp.anchor_top = 1
	rp.anchor_bottom = 1
	rp.offset_left = 12
	rp.offset_top = -86
	rp.offset_bottom = -12
	root.add_child(rp)
	var rh := HBoxContainer.new()
	rh.add_theme_constant_override("separation", 10)
	rp.add_child(rh)
	for r in RES_ORDER:
		var box := VBoxContainer.new()
		box.add_theme_constant_override("separation", -4)
		box.add_child(_icon(load(A + "items/%s.png" % RES_ICON[r]), 38))
		var l := _label("%s 0" % RES_NAME[r], 13)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(l)
		res_labels[r] = l
		rh.add_child(box)

	# Ô chọn bẫy
	var th := HBoxContainer.new()
	trap_bar = th
	th.add_theme_constant_override("separation", 6)
	th.anchor_left = 0.5
	th.anchor_right = 0.5
	th.anchor_top = 1
	th.anchor_bottom = 1
	th.offset_left = -350
	th.offset_right = 350
	th.offset_top = -108
	th.offset_bottom = -12
	th.alignment = BoxContainer.ALIGNMENT_CENTER
	root.add_child(th)
	for i in Trap.ORDER.size():
		var k: String = Trap.ORDER[i]
		var d: Dictionary = Trap.DEFS[k]
		var b := Button.new()
		_style_button(b, 12)
		b.icon = load(A + d["icon"])
		b.expand_icon = true
		b.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_theme_constant_override("icon_max_width", 46)
		var cost: Array[String] = []
		for r in d["cost"]:
			cost.append("%d %s" % [d["cost"][r], RES_NAME[r]])
		b.text = "%d. %s\n%s" % [i + 1, d["name"], ", ".join(cost)]
		b.custom_minimum_size = Vector2(108, 96)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func(): trap_selected.emit(i))
		th.add_child(b)
		trap_buttons.append(b)

	place_btn = Button.new()
	_style_button(place_btn, 20)
	place_btn.text = "ĐẶT BẪY\n(Space)"
	place_btn.focus_mode = Control.FOCUS_NONE
	place_btn.anchor_left = 1
	place_btn.anchor_right = 1
	place_btn.anchor_top = 1
	place_btn.anchor_bottom = 1
	place_btn.offset_left = -170
	place_btn.offset_right = -12
	place_btn.offset_top = -100
	place_btn.offset_bottom = -12
	place_btn.pressed.connect(func(): place_pressed.emit())
	root.add_child(place_btn)
	# ---- điều khiển cảm ứng (ẩn cho tới khi phát hiện màn hình chạm) ----
	# VirtualJoystick có sẵn trong Godot 4.7: tự bắn 4 action move_* (dùng chung với bàn phím/tay cầm)
	joystick = VirtualJoystick.new()
	joystick.joystick_mode = 1          # Dynamic: chạm đâu, cần gạt hiện ở đó
	joystick.visibility_mode = 0        # Always (ta tự bật/tắt theo chế độ cảm ứng)
	joystick.action_left = "move_left"
	joystick.action_right = "move_right"
	joystick.action_up = "move_up"
	joystick.action_down = "move_down"
	joystick.deadzone_ratio = 0.12
	joystick.anchor_top = 1
	joystick.anchor_bottom = 1
	joystick.offset_left = 16
	joystick.offset_right = 300
	joystick.offset_top = -390
	joystick.offset_bottom = -110
	joystick.visible = false
	root.add_child(joystick)
	talk_btn = Button.new()
	_style_button(talk_btn, 18)
	talk_btn.text = "NÓI\nCHUYỆN"
	talk_btn.focus_mode = Control.FOCUS_NONE
	talk_btn.anchor_left = 1
	talk_btn.anchor_right = 1
	talk_btn.anchor_top = 1
	talk_btn.anchor_bottom = 1
	talk_btn.offset_left = -170
	talk_btn.offset_right = -12
	talk_btn.offset_top = -200
	talk_btn.offset_bottom = -112
	talk_btn.visible = false
	talk_btn.pressed.connect(func(): talk_pressed.emit())
	root.add_child(talk_btn)
	wheel = SkillWheel.new()
	wheel.anchor_left = 1
	wheel.anchor_right = 1
	wheel.anchor_top = 1
	wheel.anchor_bottom = 1
	wheel.offset_left = -330
	wheel.offset_right = -8
	wheel.offset_top = -330
	wheel.offset_bottom = -8
	wheel.visible = false
	root.add_child(wheel)

	hint_label = _outlined(_label("", 15, Color(1, 0.95, 0.8)), 5)
	hint_label.anchor_left = 0.5
	hint_label.anchor_right = 0.5
	hint_label.anchor_top = 1
	hint_label.anchor_bottom = 1
	hint_label.offset_left = -380
	hint_label.offset_right = 380
	hint_label.offset_top = -140
	hint_label.offset_bottom = -112
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(hint_label)
	var pause := Button.new()
	_style_button(pause, 18)
	pause.text = "❚❚"
	pause.focus_mode = Control.FOCUS_NONE
	pause.anchor_left = 0.5
	pause.anchor_right = 0.5
	pause.offset_left = -26
	pause.offset_right = 26
	pause.offset_top = 10
	pause.offset_bottom = 54
	pause.pressed.connect(func(): pause_pressed.emit())
	root.add_child(pause)


func _build_toast() -> void:
	toast_label = _outlined(_label("", 26, Color(1, 0.88, 0.4)), 8)
	toast_label.anchor_left = 0.5
	toast_label.anchor_right = 0.5
	toast_label.offset_left = -400
	toast_label.offset_right = 400
	toast_label.offset_top = 96
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(toast_label)
	combo_label = _outlined(_label("", 30, Color(1, 0.45, 0.25)), 8)
	combo_label.anchor_left = 0.5
	combo_label.anchor_right = 0.5
	combo_label.offset_left = -200
	combo_label.offset_right = 200
	combo_label.offset_top = 140
	combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(combo_label)
	levelup_label = _outlined(_label("", 34, Color(1, 0.85, 0.35)), 9)
	levelup_label.set_anchors_preset(Control.PRESET_CENTER)
	levelup_label.offset_left = -300
	levelup_label.offset_right = 300
	levelup_label.offset_top = -120
	levelup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	levelup_label.modulate.a = 0
	root.add_child(levelup_label)


func _cover_art(path: String) -> TextureRect:
	var bg := TextureRect.new()
	bg.texture = load(path)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	return bg


func _build_title() -> void:
	title_layer = Control.new()
	title_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(title_layer)
	title_layer.add_child(_cover_art(A + "bo_sung/art/art_title.png"))
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.05, 0.02, 0.45)
	dim.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	dim.offset_right = 640
	title_layer.add_child(dim)
	var v := VBoxContainer.new()
	v.position = Vector2(48, 60)
	v.custom_minimum_size = Vector2(560, 0)
	v.add_theme_constant_override("separation", 12)
	title_layer.add_child(v)
	v.add_child(_outlined(_label("TRẠNG TROLL QUAN", 54, Color(1, 0.85, 0.35)), 10))
	v.add_child(_outlined(_label("Cả làng là sân chơi — bẫy đặt ngoài đường, không cần lẻn vào nhà!", 17, Color(1, 0.95, 0.85)), 5))
	var how := _outlined(_label(
		"• Đi: WASD / mũi tên, hoặc nhấp / chạm lên bản đồ\n" +
		"• Đi ngang điểm lấp lánh để nhặt Tre, Mây, Thóc, Giun\n" +
		"• Chọn bẫy (phím 1–6), đứng trên đường quan đi rồi bấm Space\n" +
		"• Đừng để quan thấy lúc đặt bẫy! Bị nghi thì chui vào bụi tre\n" +
		"• Mồi thơm dụ quan rẽ khỏi đường — dụ thẳng vào bẫy khác\n" +
		"• Mầm đá: mời quan tới chờ ăn, gài bẫy quanh nồi cho quan đói sốt ruột dẫm phải\n" +
		"• Dây vấp đặt sát mép nước: quan ngã tõm xuống ao\n" +
		"• Làm quan bực 100% trước khi trời tối. Bị bắt 3 lần là thua.", 16, Color(1, 0.97, 0.9)), 5)
	how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	how.custom_minimum_size = Vector2(560, 0)
	v.add_child(how)
	var b := Button.new()
	_style_button(b, 24)
	b.text = "Bắt đầu chơi"
	b.custom_minimum_size = Vector2(240, 64)
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.pressed.connect(func(): start_pressed.emit())
	v.add_child(b)


func _build_end() -> void:
	end_layer = Control.new()
	end_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	end_layer.visible = false
	add_child(end_layer)
	end_layer.add_child(_cover_art(A + "bo_sung/art/art_story_card.png"))
	var dim := ColorRect.new()
	dim.color = Color(0.1, 0.05, 0.02, 0.35)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	end_layer.add_child(dim)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _panel_style())
	p.anchor_left = 0.5
	p.anchor_right = 0.5
	p.anchor_top = 0.5
	p.anchor_bottom = 0.5
	p.offset_left = -300
	p.offset_right = 300
	p.offset_top = -200
	p.offset_bottom = 200
	end_layer.add_child(p)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	p.add_child(v)
	end_text = _label("", 22)
	end_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(end_text)
	end_badges = HBoxContainer.new()
	end_badges.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(end_badges)
	end_stars = _label("", 40, Color(0.85, 0.55, 0.05))
	end_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(end_stars)
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 12)
	v.add_child(hb)
	end_retry = _end_button(hb, "Chơi lại", func(): start_pressed.emit())
	end_map = _end_button(hb, "Về bản đồ", func(): map_pressed.emit())
	end_next = _end_button(hb, "Màn tiếp ▶", func(): next_pressed.emit())


func _end_button(parent: Control, text: String, cb: Callable) -> Button:
	var b := Button.new()
	_style_button(b, 20)
	b.text = text
	b.custom_minimum_size = Vector2(160, 52)
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


func _portrait(path: String) -> TextureRect:
	var r := _icon(load(path), 150)
	r.custom_minimum_size = Vector2(150, 150)
	return r


func _build_duel() -> void:
	duel_layer = Control.new()
	duel_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	duel_layer.visible = false
	add_child(duel_layer)
	var dim := ColorRect.new()
	dim.color = Color(0.08, 0.04, 0.02, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	duel_layer.add_child(dim)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _panel_style())
	p.anchor_left = 0.5
	p.anchor_right = 0.5
	p.anchor_top = 0.5
	p.anchor_bottom = 0.5
	p.offset_left = -380
	p.offset_right = 380
	p.offset_top = -215
	p.offset_bottom = 215
	duel_layer.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	duel_title = _label("ĐỐI ĐÁP!", 30, Color(0.6, 0.12, 0.05))
	duel_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(duel_title)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)
	duel_villain = _portrait(A + "characters/char_npc_tri_phu_nghiem_khac_front_r_idle.png")
	h.add_child(duel_villain)
	var talk := VBoxContainer.new()
	talk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	talk.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(talk)
	duel_quan = _label("", 20)
	duel_quan.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	duel_quan.custom_minimum_size = Vector2(380, 0)
	talk.add_child(duel_quan)
	duel_quynh = _label("", 20, Color(0.15, 0.4, 0.1))
	duel_quynh.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	duel_quynh.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	duel_quynh.custom_minimum_size = Vector2(380, 0)
	talk.add_child(duel_quynh)
	duel_react = _label("", 20, Color(0.6, 0.12, 0.05))
	duel_react.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	duel_react.custom_minimum_size = Vector2(380, 0)
	talk.add_child(duel_react)
	h.add_child(_portrait(A + "characters/char_quynh_front_l_idle.png"))
	duel_timer = ProgressBar.new()
	duel_timer.show_percentage = false
	duel_timer.custom_minimum_size = Vector2(0, 12)
	duel_timer.max_value = 1.0
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.25, 0.18, 0.12, 0.8)
	bg.set_corner_radius_all(4)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.9, 0.6, 0.15)
	fill.set_corner_radius_all(4)
	duel_timer.add_theme_stylebox_override("background", bg)
	duel_timer.add_theme_stylebox_override("fill", fill)
	v.add_child(duel_timer)
	for i in 3:
		var b := Button.new()
		_style_button(b, 19)
		b.custom_minimum_size = Vector2(0, 48)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func(): duel_answer.emit(i))
		v.add_child(b)
		duel_buttons.append(b)


func show_duel(challenge: String, options: Array, round_no: int) -> void:
	duel_layer.visible = true
	duel_title.text = "ĐỐI ĐÁP!" if round_no <= 1 else "ĐỐI ĐÁP! (lần %d — quan đếm nhanh hơn)" % round_no
	duel_quan.text = "%s: «Thằng ranh! Đối được thì ta tha:\n%s...»" % [villain_name, challenge]
	duel_quynh.text = "Quỳnh: «...»"
	duel_react.text = ""
	duel_timer.value = 1.0
	for i in 3:
		duel_buttons[i].text = "%d.  %s" % [i + 1, options[i]]
		duel_buttons[i].modulate = Color.WHITE


func update_duel_timer(frac: float) -> void:
	duel_timer.value = frac


func show_duel_result(ok: bool, picked: int, correct: int, quynh_line: String, quan_line: String) -> void:
	duel_quynh.text = "Quỳnh: «%s»" % quynh_line
	duel_react.text = "%s: «%s»" % [villain_name, quan_line]
	duel_title.text = "ĐỐI HAY! Quan cứng họng!" if ok else "ĐỐI HỎNG RỒI!"
	for i in 3:
		if i == correct:
			duel_buttons[i].modulate = Color(0.7, 1, 0.6)
		elif i == picked:
			duel_buttons[i].modulate = Color(1, 0.55, 0.5)


func hide_duel() -> void:
	duel_layer.visible = false


# ---------------------------------------------------------------- cập nhật
func show_title() -> void:
	title_layer.visible = true
	map_layer.visible = false
	end_layer.visible = false
	root.visible = false


## Bật/tắt điều khiển cảm ứng: joystick + nút nói chuyện; ô bẫy dồn sang phải nhường chỗ.
func set_touch_mode(on: bool, size_mul := 1.0) -> void:
	touch_mode = on
	joystick.joystick_size = 150.0 * size_mul
	joystick.tip_size = 60.0 * size_mul
	wheel.pivot_offset = wheel.size
	wheel.scale = Vector2.ONE * size_mul
	joystick.visible = on
	wheel.visible = on
	# kiểu ARPG: vòng kỹ năng thay cho thanh bẫy + nút đặt + nút nói chuyện riêng
	trap_bar.visible = not on
	place_btn.visible = not on
	hint_label.visible = not on
	talk_btn.visible = false
	quest_panel.visible = not on


func show_talk_button(_on: bool) -> void:
	pass


## Cập nhật vòng kỹ năng: bẫy đang mở, đủ đồ hay không, hồi chiêu, nút chính (nói chuyện / đặt bẫy vừa dùng)
func update_wheel(allowed: Array, can_afford: Dictionary, cooldown: Dictionary, near_npc: bool, last_kind: String) -> void:
	if wheel.kinds != allowed:
		wheel.set_kinds(allowed)
	if near_npc:
		wheel.set_state(can_afford, cooldown, "NÓI\nCHUYỆN", null)
	elif last_kind != "":
		wheel.set_state(can_afford, cooldown, Trap.DEFS[last_kind]["name"], load(A + Trap.DEFS[last_kind]["icon"]))
	else:
		wheel.set_state(can_afford, cooldown, "ĐẶT\nBẪY", null)


func show_play() -> void:
	title_layer.visible = false
	map_layer.visible = false
	end_layer.visible = false
	root.visible = true
	toast_label.text = ""
	combo_label.text = ""


func show_end(win: bool, summary: String, badges: Dictionary, stars := 0, has_next := false) -> void:
	end_layer.visible = true
	root.visible = false
	end_stars.text = ("★".repeat(stars) + "☆".repeat(3 - stars)) if win else ""
	end_next.visible = win and has_next
	end_retry.visible = true
	end_text.text = ("THẮNG RỒI!\n" if win else "THUA MẤT RỒI...\n") + summary
	for c in end_badges.get_children():
		c.queue_free()
	for k in BADGE_ORDER:
		var r := _icon(load(A + "badges/%s.png" % (BADGES[k]["tex"] if badges.has(k) else "badge_locked")), 64)
		if badges.has(k):
			r.modulate = BADGES[k].get("tint", Color.WHITE)
		r.mouse_filter = Control.MOUSE_FILTER_STOP
		r.tooltip_text = "%s\n%s" % [BADGES[k]["name"], BADGES[k]["desc"]]
		end_badges.add_child(r)


func set_badge(k: String) -> void:
	badge_rects[k].texture = load(A + "badges/%s.png" % BADGES[k]["tex"])
	badge_rects[k].modulate = BADGES[k].get("tint", Color.WHITE)


func reset_badges() -> void:
	for k in BADGE_ORDER:
		badge_rects[k].texture = load(A + "badges/badge_locked.png")
		badge_rects[k].modulate = Color.WHITE


func update_stats(rage: float, suspicion: float, lives: int, time_left: float, day_frac: float) -> void:
	rage_bar.value = rage
	rage_label.text = "%s bực mình: %d%%" % [villain_name, int(rage)]
	sus_bar.value = suspicion
	if lives_box.get_child_count() != lives:
		for c in lives_box.get_children():
			c.queue_free()
		for i in lives:
			lives_box.add_child(_icon(head_tex, 30))
	var s := int(ceil(time_left))
	time_label.text = "  Trời tối sau %d:%02d" % [s / 60, s % 60]
	weather_icon.texture = weather["nang"] if day_frac < 0.55 else (weather["suong"] if day_frac < 0.82 else weather["dem"])


func update_inventory(inv: Dictionary, selected: int, can_afford: Array, allowed: Array = []) -> void:
	for r in RES_ORDER:
		res_labels[r].text = "%s %d" % [RES_NAME[r], inv[r]]
	for i in trap_buttons.size():
		var b := trap_buttons[i]
		var ok: bool = allowed.is_empty() or Trap.ORDER[i] in allowed
		b.visible = ok
		b.modulate = Color(1, 1, 1) if can_afford[i] else Color(0.7, 0.7, 0.7)
		b.add_theme_stylebox_override("normal", _btn_style("pressed" if i == selected else "normal"))
	var d: Dictionary = Trap.DEFS[Trap.ORDER[selected]]
	hint_label.text = "%s — %s" % [d["name"], d["desc"]]


func toast(text: String, col := Color(1, 0.88, 0.4)) -> void:
	toast_label.text = text
	toast_label.add_theme_color_override("font_color", col)
	toast_label.modulate.a = 1
	if toast_tw:
		toast_tw.kill()
	toast_tw = create_tween()
	toast_tw.tween_interval(2.2)
	toast_tw.tween_property(toast_label, "modulate:a", 0.0, 0.6)


func show_combo(n: int) -> void:
	combo_label.text = "Liên hoàn x%d!" % n if n >= 2 else ""
	combo_label.scale = Vector2(1.3, 1.3)
	combo_label.pivot_offset = Vector2(200, 20)
	create_tween().tween_property(combo_label, "scale", Vector2.ONE, 0.25)


# ---------------------------------------------------------------- phản diện, nhiệm vụ
func set_villain(n: String, tint: Color) -> void:
	villain_name = n
	duel_villain.modulate = tint


func _build_quest_log() -> void:
	quest_panel = PanelContainer.new()
	quest_panel.add_theme_stylebox_override("panel", _panel_style())
	quest_panel.position = Vector2(12, 262)
	quest_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(quest_panel)
	quest_label = _label("", 13)
	quest_label.custom_minimum_size = Vector2(270, 0)
	quest_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quest_panel.add_child(quest_label)


func update_quests(text: String) -> void:
	quest_label.text = text
	quest_panel.reset_size()


# ---------------------------------------------------------------- bản đồ chọn màn
const MAP_POINTS := [Vector2(445, 1030), Vector2(1380, 560), Vector2(440, 475), Vector2(1120, 215)]


func _build_map() -> void:
	map_layer = Control.new()
	map_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_layer.visible = false
	add_child(map_layer)
	var bg := ColorRect.new()
	bg.color = Color(0.36, 0.26, 0.15)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_layer.add_child(bg)
	map_art = TextureRect.new()
	map_art.texture = load(A + "bo_sung/art/art_region_map.png")
	map_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	map_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	map_art.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_layer.add_child(map_art)
	var title := _outlined(_label("Hành trình của Quỳnh", 30, Color(1, 0.88, 0.45)), 8)
	title.position = Vector2(18, 10)
	map_layer.add_child(title)
	var back := Button.new()
	_style_button(back, 16)
	back.text = "◀ Menu"
	back.focus_mode = Control.FOCUS_NONE
	back.position = Vector2(18, 56)
	back.custom_minimum_size = Vector2(130, 44)
	back.pressed.connect(func(): map_back.emit())
	map_layer.add_child(back)
	var pp := PanelContainer.new()
	pp.add_theme_stylebox_override("panel", _panel_style())
	pp.anchor_left = 1
	pp.anchor_right = 1
	pp.offset_left = -300
	pp.offset_right = -12
	pp.offset_top = 12
	map_layer.add_child(pp)
	map_profile = _label("", 14)
	map_profile.custom_minimum_size = Vector2(270, 0)
	map_profile.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	pp.add_child(map_profile)
	for i in Levels.LEVELS.size():
		var b := Button.new()
		_style_button(b, 14)
		b.custom_minimum_size = Vector2(196, 74)
		b.size = Vector2(196, 74)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func(): map_level_chosen.emit(i))
		map_layer.add_child(b)
		map_buttons.append(b)


func show_map(unlocked: int, stars: Dictionary, profile: Profile = null) -> void:
	if profile:
		var lines: Array[String] = ["HỒ SƠ TRẠNG"]
		for k in Profile.STAT_ORDER:
			var x := profile.xp_in_level(k)
			lines.append("%s: cấp %d  (%d/%d XP)" % [Profile.STATS[k]["name"], profile.level(k), x[0], x[1]])
		var bag: Array[String] = []
		for r in RES_ORDER:
			if profile.bag.get(r, 0) > 0:
				bag.append("%d %s" % [profile.bag[r], RES_NAME[r]])
		lines.append("Túi mang theo: " + (", ".join(bag) if bag.size() > 0 else "trống"))
		lines.append("Bẫy trúng %d · Đối thắng %d · Việc xong %d" % [profile.trap_count, profile.duel_wins, profile.quests_done])
		map_profile.text = "\n".join(lines)
	title_layer.visible = false
	end_layer.visible = false
	root.visible = false
	map_layer.visible = true
	var vs := get_viewport().get_visible_rect().size
	var sc := minf(vs.x / 1600.0, vs.y / 1200.0)
	var off := (vs - Vector2(1600, 1200) * sc) * 0.5
	for i in map_buttons.size():
		var b := map_buttons[i]
		var lv: Dictionary = Levels.LEVELS[i]
		var st: int = stars.get(lv["id"], 0)
		b.position = off + MAP_POINTS[i] * sc - b.size * 0.5
		if i < unlocked:
			b.text = "Màn %d: %s\n%s\n%s" % [i + 1, lv["title"], lv["subtitle"], "★".repeat(st) + "☆".repeat(3 - st)]
			b.disabled = false
			b.modulate = Color.WHITE
		else:
			b.text = "Màn %d: %s\n(chưa mở)" % [i + 1, lv["title"]]
			b.disabled = true
			b.modulate = Color(0.85, 0.8, 0.75)


# ---------------------------------------------------------------- hộp thoại
func _build_dialog() -> void:
	dialog_layer = Control.new()
	dialog_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	dialog_layer.visible = false
	dialog_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	dialog_layer.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			dialog_advance.emit())
	add_child(dialog_layer)
	dialog_art = _cover_art(A + "bo_sung/art/art_story_card.png")
	dialog_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialog_layer.add_child(dialog_art)
	dialog_dim = ColorRect.new()
	dialog_dim.color = Color(0.08, 0.04, 0.02, 0.35)
	dialog_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dialog_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialog_layer.add_child(dialog_dim)
	dialog_title = _outlined(_label("", 44, Color(1, 0.86, 0.4)), 10)
	dialog_title.set_anchors_preset(Control.PRESET_TOP_WIDE)
	dialog_title.offset_top = 40
	dialog_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialog_layer.add_child(dialog_title)
	dialog_sub = _outlined(_label("", 24, Color(1, 0.96, 0.88)), 6)
	dialog_sub.set_anchors_preset(Control.PRESET_TOP_WIDE)
	dialog_sub.offset_top = 104
	dialog_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialog_layer.add_child(dialog_sub)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _panel_style())
	p.anchor_top = 1
	p.anchor_bottom = 1
	p.anchor_right = 1
	p.offset_left = 110
	p.offset_right = -110
	p.offset_top = -210
	p.offset_bottom = -24
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialog_layer.add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(h)
	dialog_portrait = _portrait(A + "characters/char_quynh_front_r_idle.png")
	h.add_child(dialog_portrait)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	dialog_name = _label("", 22, Color(0.6, 0.15, 0.05))
	v.add_child(dialog_name)
	dialog_text = _label("", 20)
	dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(dialog_text)
	var hint := _label("▶ Space / nhấp để tiếp", 13, Color(0.45, 0.3, 0.15))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(hint)


func show_dialog_line(who: String, text: String, portrait: Texture2D, tint: Color, narrator: bool,
		title := "", subtitle := "") -> void:
	dialog_layer.visible = true
	dialog_art.visible = narrator
	dialog_dim.visible = not narrator
	dialog_title.text = title
	dialog_sub.text = subtitle
	dialog_name.text = who
	dialog_text.text = text
	dialog_portrait.visible = portrait != null
	if portrait:
		dialog_portrait.texture = portrait
		dialog_portrait.modulate = tint


func hide_dialog() -> void:
	dialog_layer.visible = false


# ---------------------------------------------------------------- hồ sơ Trạng
func update_profile(p: Profile) -> void:
	for k in Profile.STAT_ORDER:
		var x := p.xp_in_level(k)
		stat_labels[k].text = "%s %d" % [Profile.STATS[k]["name"], p.level(k)]
		stat_bars[k].max_value = x[1]
		stat_bars[k].value = x[0]


func level_up(stat: String, lv: int) -> void:
	levelup_label.text = "%s lên cấp %d!" % [Profile.STATS[stat]["name"].to_upper(), lv]
	levelup_label.modulate.a = 1
	levelup_label.scale = Vector2(1.4, 1.4)
	levelup_label.pivot_offset = Vector2(300, 20)
	var tw := create_tween()
	tw.tween_property(levelup_label, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK)
	tw.tween_interval(1.8)
	tw.tween_property(levelup_label, "modulate:a", 0.0, 0.5)

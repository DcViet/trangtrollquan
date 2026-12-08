class_name UiKit
## Bộ dựng giao diện dùng chung (khung, nút, chữ, icon) theo bộ ảnh ui/ của asset.
## Mọi màn hình (HUD, menu, nhân vật, cài đặt) dùng chung để đồng bộ phong cách.

const A := "res://assets/"
const INK := Color(0.25, 0.12, 0.04)        # màu chữ chính (mực nâu)
const INK_SOFT := Color(0.45, 0.3, 0.15)
const GOLD := Color(1, 0.86, 0.4)
const CREAM := Color(1, 0.97, 0.88)
const RED := Color(0.6, 0.12, 0.05)


static func panel_style(margin := 12) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load(A + "ui/ui_panel.png")
	sb.set_texture_margin_all(18)
	sb.set_content_margin_all(margin)
	return sb


static func btn_style(n: String) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = load(A + "ui/ui_button_%s.png" % n)
	sb.set_texture_margin_all(10)
	sb.set_content_margin_all(6)
	return sb


static func style_button(b: Button, size := 16) -> void:
	for n in ["normal", "hover", "pressed", "disabled"]:
		b.add_theme_stylebox_override(n, btn_style(n))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_font_size_override("font_size", size)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, INK)
	b.add_theme_color_override("font_disabled_color", Color(0.3, 0.2, 0.12))
	b.focus_mode = Control.FOCUS_NONE


static func button(text: String, size := 18, min_size := Vector2(160, 52)) -> Button:
	var b := Button.new()
	style_button(b, size)
	b.text = text
	b.custom_minimum_size = min_size
	return b


static func label(text: String, size := 16, col := INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func outlined(l: Label, outline := 6) -> Label:
	l.add_theme_color_override("font_outline_color", Color(0.1, 0.05, 0.02))
	l.add_theme_constant_override("outline_size", outline)
	return l


static func title(text: String, size := 34) -> Label:
	return outlined(label(text, size, GOLD), 8)


static func icon(tex: Texture2D, s: float) -> TextureRect:
	var r := TextureRect.new()
	r.texture = tex
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(s, s)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


static func panel(margin := 12) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", panel_style(margin))
	return p


static func cover(path: String) -> TextureRect:
	var bg := TextureRect.new()
	bg.texture = load(path)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bg


static func dim(alpha := 0.5) -> ColorRect:
	var d := ColorRect.new()
	d.color = Color(0.08, 0.04, 0.02, alpha)
	d.set_anchors_preset(Control.PRESET_FULL_RECT)
	return d


static func bar(fill_col: Color, min_size := Vector2(200, 12)) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.show_percentage = false
	pb.custom_minimum_size = min_size
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.25, 0.18, 0.12, 0.8)
	bg.set_corner_radius_all(4)
	var fl := StyleBoxFlat.new()
	fl.bg_color = fill_col
	fl.set_corner_radius_all(4)
	pb.add_theme_stylebox_override("background", bg)
	pb.add_theme_stylebox_override("fill", fl)
	return pb


static func slider(value: float, min_v := 0.0, max_v := 1.0, step := 0.05) -> HSlider:
	var sl := HSlider.new()
	sl.min_value = min_v
	sl.max_value = max_v
	sl.step = step
	sl.value = value
	sl.custom_minimum_size = Vector2(240, 24)
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.focus_mode = Control.FOCUS_NONE
	return sl


## Chân dung nửa người cắt từ ảnh nhân vật 96×96
static func bust(char_name: String) -> Texture2D:
	var at := AtlasTexture.new()
	at.atlas = load(A + "characters/char_%s_front_r_idle.png" % char_name)
	at.region = Rect2(18, 0, 60, 60)
	return at

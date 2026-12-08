class_name Menu
extends CanvasLayer
## Bộ màn hình ngoài trận cho mobile ngang: menu chính, Nhân vật (trang phục / huy hiệu /
## huy chương / chỉ số), Cài đặt, tạm dừng. Bố cục: thanh trên (hồ sơ + sao), cột nút trái,
## nội dung giữa, nút CHƠI lớn góc phải dưới.

signal play_pressed
signal continue_pressed
signal quit_level_pressed
signal settings_changed
signal outfit_changed
signal reset_requested

var profile: Profile
var total_stars := 0
var level_count := 4

var root: Control
var screens := {}
var current := ""
var top_name: Label
var top_stars: Label
var top_levels: Label
# nhân vật
var preview: Sprite2D
var preview_t := 0.0
var tabs := {}
var tab_buttons := {}
var outfit_grid: GridContainer
var outfit_desc: Label
var badge_grid: GridContainer
var medal_grid: GridContainer
var stats_box: VBoxContainer
# cài đặt
var s_music: HSlider
var s_sfx: HSlider
var s_joy: HSlider
var s_touch: OptionButton
var s_full: CheckButton
var confirm_box: PanelContainer
var pause_box: PanelContainer


func _ready() -> void:
	layer = 12
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	_build_main()
	_build_character()
	_build_settings()
	_build_pause()
	hide_all()


func _process(delta: float) -> void:
	if current == "character" and preview:
		preview_t += delta
		preview.position.y = -8 + sin(preview_t * 2.0) * 3


# ================================================================ khung chung
func _screen(id: String, art: String) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.visible = false
	root.add_child(c)
	screens[id] = c
	if art != "":
		c.add_child(UiKit.cover(UiKit.A + art))
		c.add_child(UiKit.dim(0.35))
	return c


## Thanh trên: chân dung + tên + sao + cấp
func _top_bar(parent: Control, title: String, back: Callable) -> void:
	var p := UiKit.panel(8)
	p.set_anchors_preset(Control.PRESET_TOP_WIDE)
	p.offset_left = 12
	p.offset_right = -12
	p.offset_top = 10
	parent.add_child(p)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	p.add_child(h)
	if back.is_valid():
		var b := UiKit.button("◀", 20, Vector2(52, 44))
		b.pressed.connect(back)
		h.add_child(b)
	h.add_child(UiKit.icon(UiKit.bust("quynh"), 44))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -2)
	h.add_child(v)
	var n := UiKit.label("Trạng Quỳnh", 18)
	v.add_child(n)
	var lv := UiKit.label("", 12, UiKit.INK_SOFT)
	v.add_child(lv)
	if title == "":
		top_name = n
		top_levels = lv
	var t := UiKit.label(title, 22, UiKit.RED)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_child(t)
	var st := UiKit.label("★ 0/12", 20, Color(0.85, 0.55, 0.05))
	h.add_child(st)
	if title == "":
		top_stars = st
	else:
		p.set_meta("stars", st)
		p.set_meta("levels", lv)


func _refresh_top() -> void:
	var lv_text := "Mưu %d · Chữ %d · Tiếng %d" % [profile.level("muu"), profile.level("chu"), profile.level("tieng")]
	var st_text := "★ %d/%d" % [total_stars, level_count * 3]
	top_levels.text = lv_text
	top_stars.text = st_text
	for id in screens:
		for c in screens[id].get_children():
			if c is PanelContainer and c.has_meta("stars"):
				c.get_meta("stars").text = st_text
				c.get_meta("levels").text = lv_text


# ================================================================ menu chính
func _build_main() -> void:
	var c := _screen("main", "bo_sung/art/art_title.png")
	c.get_child(1).color = Color(0.08, 0.04, 0.02, 0.2)
	_top_bar(c, "", Callable())
	var logo := UiKit.title("TRẠNG TROLL QUAN", 52)
	logo.position = Vector2(40, 96)
	c.add_child(logo)
	var sub := UiKit.outlined(UiKit.label("Cả làng là sân chơi — bẫy đặt ngoài đường", 17, UiKit.CREAM), 5)
	sub.position = Vector2(44, 160)
	c.add_child(sub)
	# cột nút trái
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	col.position = Vector2(40, 215)
	c.add_child(col)
	for item in [["Nhân vật", "character"], ["Cài đặt", "settings"]]:
		var b := UiKit.button(item[0], 20, Vector2(220, 56))
		b.pressed.connect(func(): show_screen(item[1]))
		col.add_child(b)
	# nút CHƠI lớn góc phải dưới
	var play := UiKit.button("CHƠI  ▶", 30, Vector2(280, 84))
	play.anchor_left = 1
	play.anchor_right = 1
	play.anchor_top = 1
	play.anchor_bottom = 1
	play.offset_left = -320
	play.offset_right = -40
	play.offset_top = -124
	play.offset_bottom = -40
	play.pressed.connect(func(): play_pressed.emit())
	c.add_child(play)
	var ver := UiKit.outlined(UiKit.label("v" + ProjectSettings.get_setting("application/config/version", "0"), 12, UiKit.CREAM), 4)
	ver.anchor_top = 1
	ver.anchor_bottom = 1
	ver.offset_top = -28
	ver.offset_left = 14
	c.add_child(ver)


# ================================================================ nhân vật
func _build_character() -> void:
	var c := _screen("character", "bo_sung/art/art_story_card.png")
	c.get_child(1).color = Color(0.08, 0.04, 0.02, 0.55)
	_top_bar(c, "NHÂN VẬT", func(): show_screen("main"))
	# khung xem trước bên trái
	var left := UiKit.panel(10)
	left.position = Vector2(12, 84)
	left.size = Vector2(300, 600)
	c.add_child(left)
	var lv := VBoxContainer.new()
	lv.alignment = BoxContainer.ALIGNMENT_CENTER
	left.add_child(lv)
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(280, 330)
	lv.add_child(holder)
	var stage := Node2D.new()
	stage.position = Vector2(140, 300)
	holder.add_child(stage)
	var shadow := Polygon2D.new()
	shadow.color = Color(0, 0, 0, 0.18)
	var pts := PackedVector2Array()
	for i in 24:
		pts.append(Vector2(cos(i * TAU / 24) * 70, sin(i * TAU / 24) * 22))
	shadow.polygon = pts
	stage.add_child(shadow)
	preview = Sprite2D.new()
	preview.texture = load(UiKit.A + "characters/char_quynh_front_r_idle.png")
	preview.centered = false
	preview.offset = Vector2(-48, -86)
	preview.scale = Vector2(3, 3)
	stage.add_child(preview)
	var nm := UiKit.label("Trạng Quỳnh", 24, UiKit.RED)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lv.add_child(nm)
	outfit_desc = UiKit.label("", 13, UiKit.INK_SOFT)
	outfit_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	outfit_desc.custom_minimum_size = Vector2(270, 60)
	outfit_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lv.add_child(outfit_desc)
	# tab bên phải
	var right := UiKit.panel(10)
	right.position = Vector2(324, 84)
	right.size = Vector2(944, 600)
	c.add_child(right)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 8)
	right.add_child(rv)
	var th := HBoxContainer.new()
	th.add_theme_constant_override("separation", 6)
	rv.add_child(th)
	for item in [["Trang phục", "outfit"], ["Huy hiệu", "badges"], ["Huy chương", "medals"], ["Chỉ số", "stats"]]:
		var b := UiKit.button(item[0], 17, Vector2(150, 44))
		b.pressed.connect(func(): _show_tab(item[1]))
		th.add_child(b)
		tab_buttons[item[1]] = b
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rv.add_child(sc)
	var inner := MarginContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(inner)
	# tab trang phục
	outfit_grid = GridContainer.new()
	outfit_grid.columns = 4
	outfit_grid.add_theme_constant_override("h_separation", 10)
	outfit_grid.add_theme_constant_override("v_separation", 10)
	inner.add_child(outfit_grid)
	tabs["outfit"] = outfit_grid
	badge_grid = GridContainer.new()
	badge_grid.columns = 4
	badge_grid.add_theme_constant_override("h_separation", 10)
	badge_grid.add_theme_constant_override("v_separation", 10)
	inner.add_child(badge_grid)
	tabs["badges"] = badge_grid
	medal_grid = GridContainer.new()
	medal_grid.columns = 3
	medal_grid.add_theme_constant_override("h_separation", 10)
	medal_grid.add_theme_constant_override("v_separation", 10)
	inner.add_child(medal_grid)
	tabs["medals"] = medal_grid
	stats_box = VBoxContainer.new()
	stats_box.add_theme_constant_override("separation", 10)
	inner.add_child(stats_box)
	tabs["stats"] = stats_box


func _card(w := 216, h := 150) -> PanelContainer:
	var p := UiKit.panel(8)
	p.custom_minimum_size = Vector2(w, h)
	return p


func _fill_outfits() -> void:
	for ch in outfit_grid.get_children():
		ch.queue_free()
	for id in Profile.OUTFIT_ORDER:
		var o: Dictionary = Profile.OUTFITS[id]
		var ok := profile.outfit_unlocked(id, total_stars)
		var card := _card()
		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(v)
		var sw := UiKit.icon(load(UiKit.A + "characters/char_quynh_front_r_idle.png"), 72)
		sw.modulate = o["tint"] if ok else Color(0.3, 0.3, 0.3)
		v.add_child(sw)
		var n := UiKit.label(o["name"], 14)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(n)
		var b := UiKit.button("Đang mặc" if profile.outfit == id else ("Mặc" if ok else "🔒 Khoá"), 13, Vector2(120, 34))
		b.disabled = not ok or profile.outfit == id
		b.pressed.connect(func():
			profile.outfit = id
			profile.save()
			outfit_changed.emit()
			_fill_outfits()
			_update_preview())
		v.add_child(b)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.gui_input.connect(func(e: InputEvent):
			if e is InputEventMouseButton and e.pressed:
				outfit_desc.text = o["desc"])
		outfit_grid.add_child(card)
	_update_preview()


func _update_preview() -> void:
	preview.modulate = profile.outfit_tint()
	outfit_desc.text = Profile.OUTFITS[profile.outfit]["desc"]


func _fill_badges() -> void:
	for ch in badge_grid.get_children():
		ch.queue_free()
	for k in Hud.BADGE_ORDER:
		var bd: Dictionary = Hud.BADGES[k]
		var got: bool = profile.badges.has(k)
		var card := _card(216, 150)
		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(v)
		var ic := UiKit.icon(load(UiKit.A + "badges/%s.png" % (bd["tex"] if got else "badge_locked")), 64)
		if got:
			ic.modulate = bd.get("tint", Color.WHITE)
		v.add_child(ic)
		var n := UiKit.label(bd["name"] if got else "???", 14)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(n)
		var d := UiKit.label(bd["desc"], 11, UiKit.INK_SOFT)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		d.custom_minimum_size = Vector2(190, 0)
		d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(d)
		badge_grid.add_child(card)


func _fill_medals() -> void:
	for ch in medal_grid.get_children():
		ch.queue_free()
	for k in Profile.MEDAL_ORDER:
		var md: Dictionary = Profile.MEDALS[k]
		var got: bool = profile.medals.has(k)
		var card := _card(292, 120)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		card.add_child(h)
		var ic := UiKit.icon(load(UiKit.A + (md["tex"] if got else "badges/badge_locked.png")), 72)
		h.add_child(ic)
		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(v)
		v.add_child(UiKit.label(md["name"], 15, UiKit.INK if got else UiKit.INK_SOFT))
		var d := UiKit.label(md["desc"], 12, UiKit.INK_SOFT)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(d)
		v.add_child(UiKit.label("Đã đạt" if got else "Chưa đạt", 12, Color(0.2, 0.55, 0.2) if got else Color(0.6, 0.3, 0.2)))
		medal_grid.add_child(card)


func _fill_stats() -> void:
	for ch in stats_box.get_children():
		ch.queue_free()
	for k in Profile.STAT_ORDER:
		var st: Dictionary = Profile.STATS[k]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		stats_box.add_child(row)
		row.add_child(UiKit.icon(load(UiKit.A + st["icon"]), 40))
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(v)
		var x := profile.xp_in_level(k)
		v.add_child(UiKit.label("%s — cấp %d  (%d/%d XP)" % [st["name"], profile.level(k), x[0], x[1]], 17))
		var pb := UiKit.bar(st["color"], Vector2(400, 14))
		pb.max_value = x[1]
		pb.value = x[0]
		v.add_child(pb)
		var d := UiKit.label(st["desc"], 12, UiKit.INK_SOFT)
		d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(d)
	stats_box.add_child(HSeparator.new())
	stats_box.add_child(UiKit.label("Bẫy trúng quan: %d   ·   Đối thắng: %d   ·   Nhiệm vụ xong: %d   ·   Màn thắng: %d" % [
		profile.trap_count, profile.duel_wins, profile.quests_done, profile.wins], 15))
	var bag: Array[String] = []
	for r in Hud.RES_ORDER:
		bag.append("%d %s" % [profile.bag.get(r, 0), Hud.RES_NAME[r]])
	stats_box.add_child(UiKit.label("Túi mang theo: " + ", ".join(bag), 15))


func _show_tab(id: String) -> void:
	for k in tabs:
		tabs[k].visible = k == id
		tab_buttons[k].add_theme_stylebox_override("normal", UiKit.btn_style("pressed" if k == id else "normal"))
	match id:
		"outfit": _fill_outfits()
		"badges": _fill_badges()
		"medals": _fill_medals()
		"stats": _fill_stats()


# ================================================================ cài đặt
func _build_settings() -> void:
	var c := _screen("settings", "bo_sung/art/art_region_map.png")
	c.get_child(1).color = Color(0.08, 0.04, 0.02, 0.6)
	_top_bar(c, "CÀI ĐẶT", go_back)
	var p := UiKit.panel(16)
	p.anchor_left = 0.5
	p.anchor_right = 0.5
	p.offset_left = -330
	p.offset_right = 330
	p.offset_top = 90
	c.add_child(p)
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 20)
	g.add_theme_constant_override("v_separation", 14)
	p.add_child(g)
	g.add_child(UiKit.label("Nhạc nền", 17))
	s_music = UiKit.slider(profile.settings["music"] if profile else 0.8)
	g.add_child(s_music)
	g.add_child(UiKit.label("Âm thanh", 17))
	s_sfx = UiKit.slider(profile.settings["sfx"] if profile else 1.0)
	g.add_child(s_sfx)
	g.add_child(UiKit.label("Điều khiển cảm ứng", 17))
	s_touch = OptionButton.new()
	UiKit.style_button(s_touch, 15)
	for o in ["Tự động (bật khi chạm)", "Luôn bật", "Luôn tắt"]:
		s_touch.add_item(o)
	g.add_child(s_touch)
	g.add_child(UiKit.label("Cỡ joystick / nút", 17))
	s_joy = UiKit.slider(1.0, 0.7, 1.5, 0.1)
	g.add_child(s_joy)
	g.add_child(UiKit.label("Toàn màn hình", 17))
	s_full = CheckButton.new()
	s_full.focus_mode = Control.FOCUS_NONE
	g.add_child(s_full)
	for sl in [s_music, s_sfx, s_joy]:
		sl.value_changed.connect(func(_v): _apply_settings())
	s_touch.item_selected.connect(func(_i): _apply_settings())
	s_full.toggled.connect(func(_on): _apply_settings())
	var note := UiKit.label("Nhạc và âm thanh sẽ có ở bản sau; mức chọn ở đây được lưu sẵn.", 12, UiKit.INK_SOFT)
	g.add_child(note)
	g.add_child(Control.new())
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	hb.alignment = BoxContainer.ALIGNMENT_END
	var reset := UiKit.button("Xoá toàn bộ tiến độ", 15, Vector2(220, 44))
	reset.pressed.connect(func(): confirm_box.visible = true)
	hb.add_child(reset)
	g.add_child(hb)
	g.add_child(Control.new())
	# hộp xác nhận xoá
	confirm_box = UiKit.panel(16)
	confirm_box.anchor_left = 0.5
	confirm_box.anchor_right = 0.5
	confirm_box.anchor_top = 0.5
	confirm_box.anchor_bottom = 0.5
	confirm_box.offset_left = -260
	confirm_box.offset_right = 260
	confirm_box.offset_top = -90
	confirm_box.offset_bottom = 90
	confirm_box.visible = false
	c.add_child(confirm_box)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 14)
	cv.alignment = BoxContainer.ALIGNMENT_CENTER
	confirm_box.add_child(cv)
	var ct := UiKit.label("Xoá hết sao, cấp độ, trang phục, huy chương?\nKhông hoàn tác được.", 17, UiKit.RED)
	ct.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cv.add_child(ct)
	var ch := HBoxContainer.new()
	ch.alignment = BoxContainer.ALIGNMENT_CENTER
	ch.add_theme_constant_override("separation", 14)
	cv.add_child(ch)
	var yes := UiKit.button("Xoá", 17, Vector2(140, 46))
	yes.pressed.connect(func():
		confirm_box.visible = false
		reset_requested.emit()
		_refresh_top())
	ch.add_child(yes)
	var no := UiKit.button("Thôi", 17, Vector2(140, 46))
	no.pressed.connect(func(): confirm_box.visible = false)
	ch.add_child(no)


func _load_settings_ui() -> void:
	s_music.set_value_no_signal(profile.settings["music"])
	s_sfx.set_value_no_signal(profile.settings["sfx"])
	s_joy.set_value_no_signal(profile.settings["joy_size"])
	s_touch.select(["auto", "on", "off"].find(profile.settings["touch"]))
	s_full.set_pressed_no_signal(profile.settings["fullscreen"])


func _apply_settings() -> void:
	profile.settings["music"] = s_music.value
	profile.settings["sfx"] = s_sfx.value
	profile.settings["joy_size"] = s_joy.value
	profile.settings["touch"] = ["auto", "on", "off"][s_touch.selected]
	profile.settings["fullscreen"] = s_full.button_pressed
	profile.save()
	settings_changed.emit()


# ================================================================ tạm dừng
func _build_pause() -> void:
	var c := _screen("pause", "")
	c.add_child(UiKit.dim(0.55))
	pause_box = UiKit.panel(18)
	pause_box.anchor_left = 0.5
	pause_box.anchor_right = 0.5
	pause_box.anchor_top = 0.5
	pause_box.anchor_bottom = 0.5
	pause_box.offset_left = -200
	pause_box.offset_right = 200
	pause_box.offset_top = -170
	pause_box.offset_bottom = 170
	c.add_child(pause_box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	pause_box.add_child(v)
	var t := UiKit.label("TẠM DỪNG", 26, UiKit.RED)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	for item in [["Tiếp tục", func(): continue_pressed.emit()], ["Cài đặt", func(): show_screen("settings", "pause")],
			["Về bản đồ", func(): quit_level_pressed.emit()]]:
		var b := UiKit.button(item[0], 19, Vector2(300, 52))
		b.pressed.connect(item[1])
		v.add_child(b)


# ================================================================ điều phối
var back_to := ""


func setup(p: Profile, stars: int, levels: int) -> void:
	profile = p
	total_stars = stars
	level_count = levels
	_load_settings_ui()
	_refresh_top()


func show_screen(id: String, back := "") -> void:
	if back != "":
		back_to = back
	elif id == "main":
		back_to = ""
	for k in screens:
		screens[k].visible = k == id
	current = id
	_refresh_top()
	match id:
		"character":
			_show_tab("outfit")
		"settings":
			_load_settings_ui()
			# nút quay lại của Cài đặt: về menu chính hoặc về hộp tạm dừng
			confirm_box.visible = false
	if id == "settings" and back_to == "pause":
		pass


func go_back() -> void:
	if current == "settings" and back_to == "pause":
		show_screen("pause")
	else:
		show_screen("main")


func hide_all() -> void:
	for k in screens:
		screens[k].visible = false
	current = ""


func is_open() -> bool:
	return current != ""

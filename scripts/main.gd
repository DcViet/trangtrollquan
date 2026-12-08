extends Node2D
## Trạng Troll Quan — điều phối: bản đồ chọn màn, nạp màn, cốt truyện, nhiệm vụ,
## vòng lặp chơi, đối đáp, thắng/thua, lưu tiến độ.

# ---------- Thông số cân bằng ----------
const MAX_LIVES := 3
const MAX_LIVES_CAP := 5          # nhiệm vụ thưởng mạng, tối đa bấy nhiêu
const MAX_TRAPS := 6
const COMBO_WINDOW := 8.0         # giây giữa hai lần dính bẫy để tính liên hoàn
const LURE_COMBO_WINDOW := 8.0
const WATER_RAGE_BONUS := 14.0
const SPOTTED_SUSPICION := 45.0
const TRAP_RADIUS := 22.0         # bước vào trong bán kính này là dính
const FEAST_REVEAL_RAGE := 10.0   # quan đọc ra «Đại phong» = lọ tương
const FEAST_MULT := 1.2           # đang đói chờ mầm đá: dính bẫy tức thêm 20%
const FEAST_COOLDOWN := 75.0      # bị lừa xong, phải đợi bấy lâu mới mời lại được
const CAMERA_ZOOM := 1.45
const CAMERA_ZOOM_TOUCH := 1.75   # kiểu ARPG mobile: nhìn gần hơn
const SKILL_COOLDOWN := 1.6       # giây hồi chiêu sau khi đặt một loại bẫy
const TALK_DIST := 70.0
const SAVE_PATH := "user://progress.cfg"

const DUEL_TIME := 10.0          # giây để chọn vế đối (lần đầu)
const DUEL_TIME_MIN := 5.0       # mỗi lần bị bắt sau, đếm nhanh hơn 2 giây
const DUEL_RESULT_TIME := 2.4

enum G { TITLE, MAP, DIALOG, PLAY, DUEL, END, PAUSE }

var village: Village
var ents: Node2D
var cone: Node2D
var player: Player
var quan: Quan
var guard: Quan
var villager: Villager
var watchers: Array[Quan] = []
var traps: Array[Trap] = []
var camera: Camera2D
var tint: CanvasModulate
var hud: Hud
var menu: Menu
var dm: Node                   # autoload DialogueManager (lấy qua cây để test -s cũng chạy)
var audio: Node                # autoload Audio
var story: Resource            # dialogue/story.dialogue (Dialogue Manager)
var dm_line = null             # DialogueLine đang hiện

var state: G = G.TITLE
var level_i := 0
var level := {}
var day_length := 360.0
var allowed_traps: Array = []
var inv := {}
var selected := 0
var rage := 0.0
var lives := MAX_LIVES
var time_left := 360.0
var clock := 0.0
var warmup := 0
var combo := 0
var last_hit_t := -100.0
var last_lure_t := -100.0
var times_caught := 0
var traps_hit := 0
var badges := {}
var auto_test := false

# nhiệm vụ, đồ ẩn
var quest_state := {}             # id -> 0 chưa nhận / 1 đang làm / 2 xong chờ báo / 3 đã nhận thưởng
var found_items := {}
var splashes := 0
var trap_kinds := {}
var guard_hits := 0
var feast_reveals := 0

# tiến độ
var unlocked := 1
var stars := {}
var profile := Profile.new()

# hộp thoại
var dialog_queue: Array = []
var dialog_cb := Callable()
var dialog_title := ""
var dialog_sub := ""

# đối đáp
var duel_pool: Array[int] = []
var duel_q := {}
var duel_opts: Array = []
var duel_correct := 0
var duel_t := 0.0
var duel_time := 0.0
var duel_round := 0
var duel_done := false
var duel_ok := false
var duels_won := 0
var duel_catcher: Quan
var skill_cd := {}
var last_kind := ""
var feast_cd := 0.0
var feast_hits := 0


func _ready() -> void:
	auto_test = "--autotest" in OS.get_cmdline_user_args()
	camera = Camera2D.new()
	camera.zoom = Vector2(CAMERA_ZOOM, CAMERA_ZOOM)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	add_child(camera)
	tint = CanvasModulate.new()
	add_child(tint)
	hud = Hud.new()
	add_child(hud)
	hud.start_pressed.connect(_on_start_pressed)
	hud.place_pressed.connect(_place_trap)
	hud.talk_pressed.connect(_talk_nearest)
	hud.wheel.skill_pressed.connect(func(k: String):
		_select(Trap.ORDER.find(k))
		_place_trap())
	hud.wheel.main_pressed.connect(func():
		if not _talk_nearest():
			if last_kind != "":
				_select(Trap.ORDER.find(last_kind))
			_place_trap())
	if DisplayServer.is_touchscreen_available():
		hud.set_touch_mode(true)
	hud.trap_selected.connect(_select)
	hud.duel_answer.connect(_duel_answer)
	hud.map_level_chosen.connect(func(i): begin_level(i))
	hud.map_pressed.connect(show_map)
	hud.next_pressed.connect(func(): begin_level(mini(level_i + 1, Levels.LEVELS.size() - 1)))
	hud.dialog_advance.connect(_dialog_next)
	_load_progress()
	profile.load_from_disk()
	dm = get_tree().root.get_node("DialogueManager")
	audio = get_tree().root.get_node("Audio")
	story = dm.create_resource_from_text(FileAccess.get_file_as_string("res://dialogue/story.dialogue"))
	menu = Menu.new()
	add_child(menu)
	menu.setup(profile, _total_stars(), Levels.LEVELS.size())
	menu.play_pressed.connect(show_map)
	menu.continue_pressed.connect(_resume)
	menu.quit_level_pressed.connect(show_map)
	menu.settings_changed.connect(_apply_settings)
	menu.outfit_changed.connect(func():
		if player:
			player.tint = profile.outfit_tint())
	menu.reset_requested.connect(_reset_all)
	hud.map_back.connect(show_main_menu)
	hud.pause_pressed.connect(_pause)
	_apply_settings()
	show_main_menu()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):
			_debug_shots(a.substr(7))


# ================================================================ tiến độ
func _load_progress() -> void:
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) == OK:
		unlocked = cf.get_value("progress", "unlocked", 1)
		stars = cf.get_value("progress", "stars", {})


func _save_progress() -> void:
	if auto_test:
		return
	var cf := ConfigFile.new()
	cf.set_value("progress", "unlocked", unlocked)
	cf.set_value("progress", "stars", stars)
	cf.save(SAVE_PATH)


func _on_start_pressed() -> void:
	begin_level(level_i, false)


func _total_stars() -> int:
	var n := 0
	for k in stars:
		n += stars[k]
	return n


func show_main_menu() -> void:
	_unload()
	state = G.TITLE
	hud.hide_dialog()
	hud.hide_duel()
	hud.map_layer.visible = false
	hud.end_layer.visible = false
	hud.title_layer.visible = false
	hud.root.visible = false
	menu.setup(profile, _total_stars(), Levels.LEVELS.size())
	menu.show_screen("main")
	audio.music("menu")


func _pause() -> void:
	if state != G.PLAY:
		return
	state = G.PAUSE
	player.velocity = Vector2.ZERO
	menu.show_screen("pause")


func _resume() -> void:
	if state != G.PAUSE:
		return
	menu.hide_all()
	state = G.PLAY


func _apply_settings() -> void:
	var st: Dictionary = profile.settings
	audio.set_volumes(st["music"], st["sfx"])
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if st["fullscreen"] else DisplayServer.WINDOW_MODE_WINDOWED)
	var on := hud.touch_mode
	match st["touch"]:
		"on": on = true
		"off": on = false
		"auto": on = on or DisplayServer.is_touchscreen_available()
	hud.set_touch_mode(on, st["joy_size"])
	if state == G.PLAY or state == G.PAUSE:
		camera.zoom = Vector2.ONE * (CAMERA_ZOOM_TOUCH if hud.touch_mode else CAMERA_ZOOM)


func _reset_all() -> void:
	profile.reset()
	profile.save()
	stars = {}
	unlocked = 1
	_save_progress()
	menu.setup(profile, 0, Levels.LEVELS.size())


func show_map() -> void:
	_unload()
	state = G.MAP
	menu.hide_all()
	hud.hide_dialog()
	hud.hide_duel()
	hud.show_map(unlocked, stars, profile)


# ================================================================ nạp màn
func _unload() -> void:
	if village and is_instance_valid(village):
		remove_child(village)
		village.queue_free()
	village = null
	quan = null
	guard = null
	villager = null
	watchers.clear()
	traps.clear()
	tint.color = Color.WHITE


## Vào màn i. intro = có chiếu cốt truyện mở đầu.
func begin_level(i: int, intro := true) -> void:
	_unload()
	hud.map_layer.visible = false
	hud.end_layer.visible = false
	hud.title_layer.visible = false
	level_i = i
	level = Levels.LEVELS[i]
	village = load(level["scene"]).instantiate()
	add_child(village)
	move_child(village, 0)
	ents = village.objects
	cone = Node2D.new()
	cone.draw.connect(_draw_cone)
	village.add_child(cone)
	village.move_child(cone, village.objects.get_index())

	player = Player.new()
	ents.add_child(player)
	player.start(village)
	player.tint = profile.outfit_tint()
	var vp: Dictionary = Levels.VILLAINS[level["villain"]]
	quan = Quan.new()
	ents.add_child(quan)
	quan.start(village, player, vp)
	quan.caught_player.connect(_on_caught.bind(quan))
	quan.lure_eaten.connect(_on_lure_eaten)
	quan.lost_player.connect(_on_lost_player)
	quan.feast_revealed.connect(_on_feast_revealed)
	watchers = [quan]
	if level.get("guard", false) and village.guard_route.size() > 1:
		guard = Quan.new()
		ents.add_child(guard)
		guard.start(village, player, Levels.GUARD, true)
		guard.caught_player.connect(_on_caught.bind(guard))
		guard.lost_player.connect(_on_lost_player)
		watchers.append(guard)
	if village.villager_points.size() > 1:
		villager = Villager.new()
		ents.add_child(villager)
		villager.start(village)
		villager.sprite.modulate = Color(0.85, 0.82, 1.0)

	var b := village.bounds()
	camera.limit_left = int(b.position.x)
	camera.limit_top = int(b.position.y)
	camera.limit_right = int(b.end.x)
	camera.limit_bottom = int(b.end.y)
	camera.position = player.position
	camera.reset_smoothing()
	hud.set_villain(quan.display_name, quan.sprite_tint)
	_reset_state()
	if intro:
		_play_story("lv_%s_intro" % level["id"], _begin_play, "Màn %d — %s" % [i + 1, level["title"]], level["subtitle"])
	else:
		_begin_play()


func _reset_state() -> void:
	day_length = level.get("time", 360.0)
	allowed_traps = level["traps"].duplicate()
	inv = level["inv"].duplicate()
	for k in inv:
		inv[k] += profile.bag.get(k, 0)     # túi mang từ màn trước
	rage = 0
	lives = MAX_LIVES
	time_left = day_length
	clock = 0
	combo = 0
	last_hit_t = -100
	last_lure_t = -100
	times_caught = 0
	traps_hit = 0
	badges.clear()
	quest_state.clear()
	for n in village.npcs:
		quest_state[n.quest_id] = 0
		n.set_state(0)
	found_items.clear()
	splashes = 0
	trap_kinds.clear()
	guard_hits = 0
	feast_reveals = 0
	duel_pool.clear()
	for k in DuelData.QUESTIONS.size():
		duel_pool.append(k)
	duel_pool.shuffle()
	duel_round = 0
	duels_won = 0
	feast_cd = 0
	feast_hits = 0
	selected = Trap.ORDER.find(allowed_traps[0])
	hud.hide_duel()
	hud.reset_badges()


func _begin_play() -> void:
	state = G.PLAY
	warmup = 3
	audio.music("village")
	skill_cd.clear()
	last_kind = ""
	hud.hide_dialog()
	hud.show_play()
	menu.hide_all()
	_apply_settings()
	_apply_profile()
	hud.update_profile(profile)
	_refresh_inventory()
	_update_quest_ui()
	hud.toast("Làm %s bực mình 100%% trước khi trời tối!" % quan.display_name)


# ================================================================ hộp thoại
func _speaker(who: String) -> Array:
	## -> [tên, chân dung, màu, là lời kể]
	var tri := "npc_tri_phu_nghiem_khac"
	match who:
		"narrator":
			return ["", null, Color.WHITE, true]
		"quynh":
			return ["Quỳnh", _bust("quynh"), Color.WHITE, false]
		"villain":
			return [quan.display_name, _bust(tri), quan.sprite_tint, false]
		"guard":
			return [Levels.GUARD["name"], _bust(tri), Levels.GUARD["tint"], false]
	if Levels.QUESTS.has(who):
		var q: Dictionary = Levels.QUESTS[who]
		return [q["name"], _bust(q["char"]), q["tint"], false]
	return [who, null, Color.WHITE, false]


## Chân dung nửa người (cắt từ ảnh nhân vật 96×96) cho hộp thoại
func _bust(char_name: String) -> Texture2D:
	var at := AtlasTexture.new()
	at.atlas = load("res://assets/characters/char_%s_front_r_idle.png" % char_name)
	at.region = Rect2(18, 0, 60, 60)
	return at


## Lời thoại viết sẵn (mảng [ai, câu]) — dùng cho câu sinh động theo tình huống
func _play_dialog(lines: Array, cb: Callable, title := "", sub := "") -> void:
	state = G.DIALOG
	player.velocity = Vector2.ZERO
	player.moving = false
	dialog_queue = lines.duplicate()
	dm_line = null
	dialog_cb = cb
	dialog_title = title
	dialog_sub = sub
	_dialog_next()


## Đoạn thoại trong dialogue/story.dialogue (Dialogue Manager), theo tên đoạn "~ title"
func _play_story(title_id: String, cb: Callable, title := "", sub := "") -> void:
	state = G.DIALOG
	player.velocity = Vector2.ZERO
	player.moving = false
	dialog_queue = []
	dialog_cb = cb
	dialog_title = title
	dialog_sub = sub
	dm_line = await dm.get_next_dialogue_line(story, title_id)
	_show_dm_line()


func _show_dm_line() -> void:
	if state != G.DIALOG:
		return
	if dm_line == null:
		_dialog_finish()
		return
	var sp := _speaker(dm_line.character)
	hud.show_dialog_line(sp[0], dm_line.text, sp[1], sp[2], sp[3], dialog_title, dialog_sub)
	dialog_title = ""
	dialog_sub = ""


func _dialog_finish() -> void:
	hud.hide_dialog()
	var cb := dialog_cb
	dialog_cb = Callable()
	if cb.is_valid():
		cb.call()


func _dialog_next() -> void:
	if state != G.DIALOG:
		return
	audio.play("ui_click", 0.6)
	if dm_line != null:
		var nxt = await dm.get_next_dialogue_line(story, dm_line.next_id)
		dm_line = nxt
		_show_dm_line()
		return
	if dialog_queue.is_empty():
		_dialog_finish()
		return
	var line: Array = dialog_queue.pop_front()
	var sp := _speaker(line[0])
	hud.show_dialog_line(sp[0], line[1], sp[1], sp[2], sp[3], dialog_title, dialog_sub)
	dialog_title = ""
	dialog_sub = ""


# ================================================================ nhiệm vụ
func _quest_done(id: String) -> bool:
	var t: Dictionary = Levels.QUESTS[id]["task"]
	match t["type"]:
		"fetch":
			return found_items.has(t["item"])
		"splash":
			return splashes >= 1
		"trap":
			return trap_kinds.get(t["kind"], 0) >= t["count"]
		"guard":
			return guard_hits >= t["count"]
		"feast":
			return feast_reveals >= 1
	return false


func _quest_progress(id: String) -> String:
	var t: Dictionary = Levels.QUESTS[id]["task"]
	match t["type"]:
		"fetch":
			return "tìm %s" % Levels.ITEMS[t["item"]]["name"]
		"splash":
			return "cho %s ngã xuống nước" % quan.display_name
		"trap":
			return "%s dính %s %d/%d" % [quan.display_name, Trap.DEFS[t["kind"]]["name"], mini(trap_kinds.get(t["kind"], 0), t["count"]), t["count"]]
		"guard":
			return "lính lệ dính bẫy %d/%d" % [mini(guard_hits, t["count"]), t["count"]]
		"feast":
			return "mời %s ăn mầm đá" % quan.display_name
	return ""


func _update_quest_ui() -> void:
	var lines: Array[String] = ["Mục tiêu: %s bực mình 100%%" % quan.display_name]
	for n in village.npcs:
		var q: Dictionary = Levels.QUESTS[n.quest_id]
		match quest_state[n.quest_id]:
			0:
				lines.append("• Gặp %s (dấu !)" % q["name"])
			1:
				lines.append("• %s: %s" % [q["title"], _quest_progress(n.quest_id)])
			2:
				lines.append("• %s: xong — quay lại gặp %s" % [q["title"], q["name"]])
			3:
				lines.append("• %s (đã xong)" % q["title"])
	lines.append("Đồ ẩn: %d/%d" % [_secrets_found(), village.secrets.size()])
	hud.update_quests("\n".join(lines))


func _secrets_found() -> int:
	var n := 0
	for s in village.secrets:
		if s.found:
			n += 1
	return n


func _on_progress() -> void:
	for n in village.npcs:
		if quest_state[n.quest_id] == 1 and _quest_done(n.quest_id):
			quest_state[n.quest_id] = 2
			n.set_state(2)
			hud.toast("Xong việc! Quay lại gặp %s." % Levels.QUESTS[n.quest_id]["name"], Color(0.6, 0.9, 1))
	_update_quest_ui()


func _remind(id: String) -> String:
	var t: Dictionary = Levels.QUESTS[id]["task"]
	match t["type"]:
		"fetch":
			return "Cháu đã tìm thấy %s chưa? Chắc ở chỗ nào khuất lắm." % Levels.ITEMS[t["item"]]["name"].to_lower()
		"guard":
			return "Lính lệ mới dính %d lần thôi cháu ạ." % guard_hits
	return "Việc ấy nhờ cháu nhé: %s." % _quest_progress(id)


func _talk(npc: QuestNpc) -> void:
	var id := npc.quest_id
	var q: Dictionary = Levels.QUESTS[id]
	match quest_state[id]:
		0:
			_play_story("quest_%s_start" % id, func():
				quest_state[id] = 1
				npc.set_state(1)
				_on_progress()
				_begin_play_resume())
		1:
			_play_dialog([[id, _remind(id)]], _begin_play_resume)
		2:
			_play_story("quest_%s_done" % id, func():
				quest_state[id] = 3
				npc.set_state(3)
				_give_reward(q["reward"])
				profile.quests_done += 1
				_xp("tieng", Profile.XP_QUEST)
				_update_quest_ui()
				_begin_play_resume())
		3:
			_play_story("quest_%s_thanks" % id, _begin_play_resume)


func _begin_play_resume() -> void:
	state = G.PLAY
	hud.hide_dialog()


func _give_reward(r: Dictionary) -> void:
	var parts: Array[String] = []
	for k in r:
		match k:
			"life":
				lives = mini(lives + r[k], MAX_LIVES_CAP)
				parts.append("+%d mạng" % r[k])
			"unlock":
				if not r[k] in allowed_traps:
					allowed_traps.append(r[k])
				parts.append("mở khoá bẫy %s (phím %d)" % [Trap.DEFS[r[k]]["name"], Trap.ORDER.find(r[k]) + 1])
			_:
				inv[k] += r[k]
				parts.append("+%d %s" % [r[k], Hud.RES_NAME[k]])
	hud.toast("Phần thưởng: " + ", ".join(parts), Color(0.6, 0.9, 1))
	_refresh_inventory()


func _nearest_npc(pos: Vector2, dist: float) -> QuestNpc:
	var best: QuestNpc = null
	for n in village.npcs:
		var d := Village.gdist(pos, n.position)
		if d < dist:
			dist = d
			best = n
	return best


# ================================================================ vòng lặp
func _physics_process(delta: float) -> void:
	if state != G.PLAY:
		return
	if warmup > 0:          # chờ navmesh của màn mới đồng bộ
		warmup -= 1
		return
	clock += delta
	feast_cd = maxf(feast_cd - delta, 0)
	time_left -= delta
	player.tick(delta)
	for w in watchers:
		w.tick(delta)
		if state != G.PLAY:
			return
	if villager:
		villager.tick(delta)
	for s in village.spots:
		s.tick(delta)
		if s.available and Village.gdist(player.position, s.position) < 34 and s.take():
			var amount := 2 if s.res == "thoc" else 1
			inv[s.res] += amount
			audio.play("pickup", 0.7, randf_range(0.95, 1.1))
			hud.toast("+%d %s" % [amount, Hud.RES_NAME[s.res]], Color(0.75, 1, 0.6))
			_refresh_inventory()
	for s in village.secrets:
		if not s.found and Village.gdist(player.position, s.position) < 34:
			s.collect()
			found_items[s.item] = true
			_xp("tieng", Profile.XP_SECRET)
			hud.toast("Tìm thấy: %s!" % Levels.ITEMS[s.item]["name"], Color(1, 0.9, 0.5))
			_on_progress()
	var near := _nearest_npc(player.position, TALK_DIST)
	for n in village.npcs:
		n.show_prompt(n == near)
	for k in skill_cd.keys():
		skill_cd[k] = maxf(skill_cd[k] - delta / SKILL_COOLDOWN, 0.0)
		if skill_cd[k] <= 0:
			skill_cd.erase(k)
	if hud.touch_mode:
		var aff := {}
		for k in allowed_traps:
			aff[k] = _can_afford(k)
		hud.update_wheel(allowed_traps, aff, skill_cd, near != null, last_kind)
	if villager and villager.gift_cd <= 0 and Village.gdist(player.position, villager.position) < 60:
		villager.gift_cd = 45
		inv["thoc"] += 1 + profile.gift_bonus()
		villager.say("Cháu Quỳnh cầm nắm thóc này!", 2.2)
		_refresh_inventory()
	_check_traps()


func _process(delta: float) -> void:
	if state == G.DUEL:
		_tick_duel(delta)
		return
	if state != G.PLAY and state != G.DIALOG:
		return
	if not village:
		return
	camera.position = player.position
	var day := clock / day_length
	tint.color = Color.WHITE.lerp(Color(0.55, 0.6, 0.85), clampf((day - 0.7) / 0.3, 0, 1))
	var sus := 0.0
	for w in watchers:
		sus = maxf(sus, w.suspicion)
	hud.update_stats(rage, sus, lives, maxf(time_left, 0), day)
	cone.queue_redraw()
	if state == G.PLAY and time_left <= 0:
		_end(false, "Trời tối rồi, %s về nghỉ ngon giấc.\nMới bực %d%%." % [quan.display_name, int(rage)])


func _check_traps() -> void:
	for t in traps.duplicate():
		if not is_instance_valid(t) or not t.armed:
			traps.erase(t)
			continue
		if t.kind == "feast":
			continue
		if t.kind == "lure":
			if quan.lure == null or not is_instance_valid(quan.lure):
				quan.lure = t
			continue
		var hit := false
		for w in watchers:
			if w.can_trigger_traps() and Village.gdist(w.position, t.at) < TRAP_RADIUS:
				hit = true
				if t.spotted and w == quan:
					t.consume()
					quan.say("Hừ! Trò trẻ con, ta thấy từ lâu rồi!", 2.0)
					hud.toast("Bẫy này bị thấy lúc đặt, mất rồi...", Color(1, 0.6, 0.5))
				elif w == quan:
					_trap_hit(t)
				else:
					_guard_hit(t)
				break
		if hit or state != G.PLAY:
			continue
		if villager and Village.gdist(villager.position, t.at) < TRAP_RADIUS:
			t.consume()
			villager.scold()
			hud.toast("Dân làng dẫm phải bẫy! Phí mất một bẫy.", Color(1, 0.6, 0.5))
			if Village.gdist(villager.position, quan.position) < 380:
				quan.suspicion = minf(quan.suspicion + 25, 99)


func _guard_hit(t: Trap) -> void:
	t.consume()
	guard.hit_by_trap(t.kind, t.at)
	guard_hits += 1
	hud.toast("Lính lệ dính %s!" % Trap.DEFS[t.kind]["name"], Color(0.9, 1, 0.8))
	_on_progress()


func _trap_hit(t: Trap) -> void:
	t.consume()
	traps_hit += 1
	trap_kinds[t.kind] = trap_kinds.get(t.kind, 0) + 1
	var splashed := quan.hit_by_trap(t.kind, t.at)
	audio.play("splash" if splashed else "hit")
	var gain: float = Trap.DEFS[t.kind]["rage"]
	if splashed:
		gain += WATER_RAGE_BONUS
		splashes += 1
		_badge("wet")
	if t.kind == "bird":
		_badge("bird")
	if clock - last_hit_t < COMBO_WINDOW:
		combo += 1
	else:
		combo = 1
	last_hit_t = clock
	if combo >= 3:
		_badge("combo")
	if clock - last_lure_t < LURE_COMBO_WINDOW:
		_badge("lure")
	var mult := minf(1.0 + 0.5 * (combo - 1), 3.0)
	gain *= mult
	var feasting := quan.in_feast()
	if feasting:
		gain *= FEAST_MULT
		gain = minf(gain, Trap.DEFS[t.kind]["rage"] * 3.0 + (WATER_RAGE_BONUS if splashed else 0.0))
		feast_hits += 1
		if feast_hits >= 2:
			_badge("daiphong")
	gain *= profile.trap_rage_mul()
	rage = minf(rage + gain, 100)
	profile.trap_count += 1
	_xp("muu", Profile.XP_TRAP + (Profile.XP_SPLASH if splashed else 0) + Profile.XP_COMBO * (combo - 1))
	var msg := "%s dính %s! +%d%% bực mình" % [quan.display_name, Trap.DEFS[t.kind]["name"], int(gain)]
	if splashed:
		msg = "Ùm! %s ngã tõm xuống nước! +%d%%" % [quan.display_name, int(gain)]
	if feasting:
		msg += " (đang đói, x%.1f)" % FEAST_MULT
	hud.toast(msg)
	hud.show_combo(combo)
	_on_progress()
	_check_win()


func _check_win() -> void:
	if rage < 100 or state == G.END:
		return
	if times_caught == 0:
		_badge("clean")
	var all_q := true
	for id in quest_state:
		if quest_state[id] < 2:
			all_q = false
	var all_s := _secrets_found() == village.secrets.size()
	var st := 1 + int(all_q) + int(all_s)
	var id: String = level["id"]
	stars[id] = maxi(stars.get(id, 0), st)
	unlocked = maxi(unlocked, mini(level_i + 2, Levels.LEVELS.size()))
	_save_progress()
	_xp("tieng", Profile.XP_WIN)
	profile.wins += 1
	for m in profile.check_medals(_total_stars(), stars.size(), Levels.LEVELS.size()):
		hud.toast("Huy chương mới: %s!" % Profile.MEDALS[m]["name"], Color(1, 0.85, 0.4))
	for k in profile.bag:
		profile.bag[k] = mini(inv[k], 9)       # mang tối đa 9 mỗi loại sang màn sau
	profile.save()
	var summary := "Dính %d bẫy · Bị bắt %d lần · Nhiệm vụ %s · Đồ ẩn %d/%d" % [
		traps_hit, times_caught, "đủ" if all_q else "chưa đủ", _secrets_found(), village.secrets.size()]
	audio.play("win")
	_play_story("lv_%s_outro" % level["id"], func(): _end(true, summary, st))


func _on_feast_revealed() -> void:
	rage = minf(rage + FEAST_REVEAL_RAGE, 100)
	feast_cd = FEAST_COOLDOWN
	feast_hits = 0
	feast_reveals += 1
	hud.toast("Lọ tương «Đại phong»! %s biết mình bị lừa, +%d%% bực mình" % [quan.display_name, int(FEAST_REVEAL_RAGE)])
	if quan.sees_anywhere(300.0):
		quan.suspicion = minf(quan.suspicion + 40, 99)
	_on_progress()
	_check_win()


func _xp(stat: String, amount: int) -> void:
	var lv := profile.gain(stat, amount)
	hud.update_profile(profile)
	if lv > 0:
		audio.play("levelup")
		hud.level_up(stat, lv)
		_apply_profile()


## Đưa hiệu ứng cấp độ vào quan, lính, điểm nhặt (gọi lúc vào màn và khi lên cấp)
func _apply_profile() -> void:
	for w in watchers:
		w.suspect_mul = profile.suspect_mul()
	for sp in village.spots:
		sp.respawn_mul = profile.respawn_mul()
	_refresh_inventory()


func _badge(k: String) -> void:
	if badges.has(k):
		return
	badges[k] = true
	profile.badges[k] = true
	audio.play("badge")
	hud.set_badge(k)
	hud.toast("Huy hiệu mới: %s!" % Hud.BADGES[k]["name"], Color(0.6, 0.9, 1))


# ================================================================ bẫy
func _select(i: int) -> void:
	if i < 0 or i >= Trap.ORDER.size() or not Trap.ORDER[i] in allowed_traps:
		return
	selected = i
	_refresh_inventory()


func _can_afford(k: String) -> bool:
	var cost: Dictionary = Trap.DEFS[k]["cost"]
	for r in cost:
		if inv[r] < cost[r]:
			return false
	return true


func _refresh_inventory() -> void:
	var aff := []
	for k in Trap.ORDER:
		aff.append(_can_afford(k))
	hud.update_inventory(inv, selected, aff, allowed_traps)


func _place_trap() -> void:
	if state != G.PLAY:
		return
	var k: String = Trap.ORDER[selected]
	var pos := player.position
	if not k in allowed_traps:
		return
	if not _can_afford(k):
		hud.toast("Chưa đủ nguyên liệu cho %s." % Trap.DEFS[k]["name"], Color(1, 0.6, 0.5))
		return
	if skill_cd.get(k, 0.0) > 0:
		return
	for t in traps:
		if is_instance_valid(t) and Village.gdist(t.at, pos) < 30:
			hud.toast("Chỗ này có bẫy rồi.", Color(1, 0.6, 0.5))
			return
		if k == "feast" and is_instance_valid(t) and t.kind == "feast" and t.armed:
			hud.toast("Nồi mầm đá đang ninh rồi.", Color(1, 0.6, 0.5))
			return
		if k == "lure" and is_instance_valid(t) and t.kind == "lure" and t.armed:
			hud.toast("Mỗi lúc chỉ dụ được bằng một mồi thơm.", Color(1, 0.6, 0.5))
			return
	var max_traps := MAX_TRAPS + profile.max_traps_bonus()
	if traps.size() >= max_traps:
		hud.toast("Đặt tối đa %d bẫy cùng lúc." % max_traps, Color(1, 0.6, 0.5))
		return
	if k == "feast" and feast_cd > 0:
		hud.toast("Vừa bị lừa ăn mầm đá, đợi %d giây nữa mới dám mời lại." % ceili(feast_cd), Color(1, 0.6, 0.5))
		return
	if player.in_hiding:
		hud.toast("Không đặt bẫy trong bụi tre được.", Color(1, 0.6, 0.5))
		return
	var cost: Dictionary = Trap.DEFS[k]["cost"]
	for r in cost:
		inv[r] -= cost[r]
	var seen_by: Quan = null
	if k != "feast":
		for w in watchers:
			if w.can_see_player():
				seen_by = w
	var t := Trap.new()
	t.setup(k, pos, seen_by != null)
	skill_cd[k] = 1.0
	last_kind = k
	audio.play("place")
	ents.add_child(t)
	traps.append(t)
	if seen_by:
		seen_by.suspicion = minf(seen_by.suspicion + SPOTTED_SUSPICION, 100)
		seen_by.say("Thằng kia! Mày bày trò gì đấy?!", 2.0)
		hud.toast("Bị %s nhìn thấy! Bẫy này lộ rồi." % seen_by.display_name, Color(1, 0.5, 0.4))
	elif k == "feast":
		quan.invite(t)
		hud.toast("Đã mời %s ăn mầm đá! Mau gài bẫy quanh nồi." % quan.display_name, Color(0.9, 1, 0.8))
	else:
		hud.toast("Đã đặt %s." % Trap.DEFS[k]["name"], Color(0.9, 1, 0.8))
	_refresh_inventory()


# ================================================================ bị bắt / đối đáp
func _on_caught(catcher: Quan) -> void:
	if state != G.PLAY:
		return
	duel_catcher = catcher
	if duel_pool.is_empty():
		_lose_life()
	else:
		_start_duel()


func _start_duel() -> void:
	state = G.DUEL
	player.velocity = Vector2.ZERO
	player.stop()
	player.moving = false
	for w in watchers:
		w.velocity = Vector2.ZERO
		w.moving = false
	duel_catcher.say("Tóm được rồi nhé!", 1.5)
	audio.play("caught")
	hud.set_villain(duel_catcher.display_name, duel_catcher.sprite_tint)
	duel_q = DuelData.QUESTIONS[duel_pool.pop_back()]
	duel_opts = [duel_q["a"]] + duel_q["wrong"]
	duel_opts.shuffle()
	duel_correct = duel_opts.find(duel_q["a"])
	duel_round += 1
	duel_time = maxf(DUEL_TIME - 2.0 * (duel_round - 1), DUEL_TIME_MIN) + profile.duel_time_bonus()
	duel_t = duel_time
	duel_done = false
	hud.show_duel(duel_q["q"], duel_opts, duel_round)


func _tick_duel(delta: float) -> void:
	duel_t -= delta
	if not duel_done:
		hud.update_duel_timer(maxf(duel_t, 0) / duel_time)
		if duel_t <= 0:
			_duel_answer(-1)
	elif duel_t <= 0:
		_duel_finish()


func _duel_answer(i: int) -> void:
	if state != G.DUEL or duel_done:
		return
	duel_done = true
	duel_ok = i == duel_correct
	audio.play("duel_ok" if duel_ok else "duel_fail")
	var quynh_line := "Ờ... ờ... con quên mất rồi ạ!"
	if i >= 0:
		quynh_line = "%s, %s!" % [duel_q["q"], duel_opts[i]]
	var quan_line: String = duel_q["quan"]
	if not duel_ok:
		quan_line = "Đối thế mà cũng đòi! Bắt lấy!" if i >= 0 else "Câm như hến rồi à? Bắt!"
	hud.show_duel_result(duel_ok, i, duel_correct, quynh_line, quan_line)
	duel_t = DUEL_RESULT_TIME


func _duel_finish() -> void:
	hud.hide_duel()
	hud.set_villain(quan.display_name, quan.sprite_tint)
	state = G.PLAY
	if not duel_ok:
		_lose_life()
		return
	duels_won += 1
	profile.duel_wins += 1
	_xp("chu", Profile.XP_DUEL + (Profile.XP_DUEL_HARD if duel_q["rage"] >= 8 else 0))
	duel_catcher.speechless(duel_q["quan"], 3.0)
	player.inv_t = 3.5
	if duel_catcher == quan:
		var gain: float = duel_q["rage"] * profile.duel_rage_mul()
		rage = minf(rage + gain, 100)
		hud.toast("Đối trúng! %s cứng họng phải tha, +%d%% bực mình" % [quan.display_name, int(gain)], Color(0.75, 1, 0.6))
		_check_win()
	else:
		hud.toast("Đối trúng! %s cứng họng phải tha." % duel_catcher.display_name, Color(0.75, 1, 0.6))


func _lose_life() -> void:
	lives -= 1
	times_caught += 1
	duel_catcher.say("Bắt được rồi nhé! Lần này tha, lần sau ăn roi!", 2.5)
	hud.toast("Bị tóm! Còn %d mạng." % lives, Color(1, 0.5, 0.4))
	if lives <= 0:
		_end(false, "Quỳnh bị giải về công đường.\n%s mới bực %d%%." % [quan.display_name, int(rage)])
		return
	player.respawn()
	for w in watchers:
		w.suspicion = 0
		w.angry_t = 0
		if w.state == Quan.S.CHASE or w.state == Quan.S.SEARCH:
			w._goto_wp()


func _on_lure_eaten() -> void:
	last_lure_t = clock


func _on_lost_player(was_hidden: bool) -> void:
	if was_hidden:
		_badge("hide")
	hud.toast("Mất dấu Quỳnh rồi!", Color(0.75, 1, 0.6))


func _end(win: bool, summary: String, st := 0) -> void:
	state = G.END
	hud.hide_duel()
	hud.hide_dialog()
	var has_next := win and level_i + 1 < Levels.LEVELS.size()
	hud.show_end(win, summary, badges, st, has_next)
	if auto_test:
		print("AUTOTEST END win=%s rage=%d hits=%d" % [win, rage, traps_hit])


# ================================================================ điều khiển
## Nói chuyện với dân làng gần nhất; trả về false nếu không có ai gần.
func _talk_nearest() -> bool:
	if state != G.PLAY:
		return false
	var npc := _nearest_npc(player.position, TALK_DIST)
	if npc == null:
		return false
	_talk(npc)
	return true


func _input(e: InputEvent) -> void:
	# chạm màn hình lần đầu -> hiện joystick (trình duyệt điện thoại không báo trước là có cảm ứng)
	if e is InputEventScreenTouch and not hud.touch_mode and profile.settings["touch"] == "auto":
		hud.set_touch_mode(true, profile.settings["joy_size"])


func _unhandled_input(e: InputEvent) -> void:
	var key: bool = e is InputEventKey and e.pressed and not e.echo
	match state:
		G.DUEL:
			if key and e.physical_keycode in [KEY_1, KEY_2, KEY_3]:
				_duel_answer(e.physical_keycode - KEY_1)
			return
		G.DIALOG:
			if e.is_action_pressed("confirm") or e.is_action_pressed("interact"):
				_dialog_next()
			return
		G.TITLE:
			if e.is_action_pressed("pause") and menu.current != "main":
				menu.go_back()
			return
		G.PAUSE:
			if e.is_action_pressed("pause"):
				if menu.current == "settings":
					menu.go_back()
				else:
					_resume()
			return
		G.MAP:
			if e.is_action_pressed("pause"):
				show_main_menu()
			return
		G.END:
			return
	# đang chơi — action từ InputMap (bàn phím, tay cầm)
	if e.is_action_pressed("pause"):
		_pause()
	elif e.is_action_pressed("interact"):
		if not _talk_nearest():
			_place_trap()
	elif e.is_action_pressed("toggle_touch"):
		hud.set_touch_mode(not hud.touch_mode, profile.settings["joy_size"])   # thử trên máy tính
		camera.zoom = Vector2.ONE * (CAMERA_ZOOM_TOUCH if hud.touch_mode else CAMERA_ZOOM)
	elif e.is_action_pressed("place_trap"):
		_place_trap()
	elif key and e.physical_keycode >= KEY_1 and e.physical_keycode <= KEY_6:
		_select(e.physical_keycode - KEY_1)
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var at := get_global_mouse_position()
		var npc := _nearest_npc(at, 40.0)
		if npc and Village.gdist(player.position, npc.position) < TALK_DIST:
			_talk(npc)
		else:
			player.go_to(at)


func _draw_cone() -> void:
	## Vùng nhìn trên mặt đất, bị nhà/cây che khuất; vàng -> đỏ khi nghi ngờ.
	if state != G.PLAY:
		return
	for w in watchers:
		if w.state == Quan.S.STUNNED or w.state == Quan.S.EATING:
			continue
		var r := w.view_range()
		var dir := w.view_dir()
		var apex := w.position
		var pts := PackedVector2Array([apex])
		var n := 18
		for i in n + 1:
			var a := -w.view_half() + 2.0 * w.view_half() * i / n
			pts.append(village.ray_end(apex, apex + Village.to_screen(dir.rotated(a) * r)))
		var s := w.suspicion / 100.0
		var col := Color(1, 0.9, 0.3).lerp(Color(1, 0.15, 0.1), s)
		col.a = 0.14 + 0.14 * s
		cone.draw_colored_polygon(pts, col)


# ================================================================ gỡ lỗi
## --shot=thư_mục : chụp các màn hình chính rồi thoát.
func _debug_shots(dir: String) -> void:
	var vp := get_viewport()
	var shot := func(n: String): vp.get_texture().get_image().save_png(dir + "/" + n + ".png")
	await get_tree().create_timer(0.8).timeout
	shot.call("01_menu")
	stars = {"lang_que": 3, "cho_huyen": 2}
	profile.badges = {"wet": true, "hide": true}
	profile.medals = {"first_win": true}
	menu.setup(profile, _total_stars(), Levels.LEVELS.size())
	menu.show_screen("character")
	await get_tree().create_timer(0.4).timeout
	shot.call("01b_character")
	menu._show_tab("medals")
	await get_tree().create_timer(0.3).timeout
	shot.call("01c_medals")
	menu.show_screen("settings")
	await get_tree().create_timer(0.3).timeout
	shot.call("01d_settings")
	profile.badges = {}
	profile.medals = {}
	unlocked = 4
	stars = {"lang_que": 3, "cho_huyen": 2}
	show_map()
	await get_tree().create_timer(0.5).timeout
	shot.call("02_map")
	begin_level(0)
	await get_tree().create_timer(0.5).timeout
	shot.call("03_intro_narrator")
	_dialog_next()
	await get_tree().create_timer(0.3).timeout
	shot.call("04_intro_talk")
	while state == G.DIALOG:
		_dialog_next()
	await get_tree().create_timer(1.0).timeout
	player.position = village.npcs[0].position + Vector2(-40, 20)
	await get_tree().create_timer(0.4).timeout
	shot.call("05_play_npc")
	_talk(village.npcs[0])
	await get_tree().create_timer(0.3).timeout
	shot.call("06_quest_talk")
	while state == G.DIALOG:
		_dialog_next()
	for i in 8:
		_xp("muu", 6)
	_xp("chu", 20)
	_xp("tieng", 75)
	await get_tree().create_timer(0.35).timeout
	shot.call("07_levelup")
	show_map()
	await get_tree().create_timer(0.4).timeout
	shot.call("08_map_profile")
	profile.reset()
	for i in 4:
		begin_level(i, false)
		await get_tree().create_timer(0.6).timeout
		hud.visible = false
		camera.position_smoothing_enabled = false
		camera.zoom = Vector2(0.42, 0.42)
		camera.limit_left = -100000
		camera.limit_right = 100000
		camera.limit_top = -100000
		camera.limit_bottom = 100000
		var sz: Vector2i = village.rect.size
		player.position = village.cell_center(sz / 2)
		await get_tree().create_timer(0.4).timeout
		shot.call("1%d_overview_level_%d" % [i, i + 1])
		camera.zoom = Vector2(CAMERA_ZOOM, CAMERA_ZOOM)
		camera.position_smoothing_enabled = true
		hud.visible = true
	begin_level(2, false)
	await get_tree().create_timer(0.3).timeout
	player.position = guard.position + Vector2(-200, 120)
	await get_tree().create_timer(1.2).timeout
	shot.call("20_level3_guard")
	get_tree().quit()

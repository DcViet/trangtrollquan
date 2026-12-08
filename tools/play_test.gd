extends SceneTree
## Thử các tình huống chơi chính bằng cách điều khiển trực tiếp (không cần người).
## Chạy: godot --headless --fixed-fps 60 --path . -s res://tools/play_test.gd
## Thêm "-- 7" để chỉ chạy từ bước có số đó trở đi (gỡ lỗi nhanh).

const MAXL := 3

var main: Node
var v: Village
var q: Quan
var p: Player
var t := 0.0
var step := -1
var fails := 0
var rage_before := 0.0
var pot := Vector2.ZERO
var seen_wait := false
var loop_level := 0
var loop_guard := false


func _init() -> void:
	# chạy bằng -s nên không có autoload: tự nạp DialogueManager và Audio như lúc chơi thật
	for a in [["DialogueManager", "res://addons/dialogue_manager/dialogue_manager.gd"], ["Audio", "res://scripts/audio.gd"]]:
		var n: Node = load(a[1]).new()
		n.name = a[0]
		root.add_child.call_deferred(n)
	main = load("res://scenes/main.tscn").instantiate()
	main.set("auto_test", true)
	root.add_child.call_deferred(main)


func _check(ok: bool, what: String) -> void:
	print(("  OK   " if ok else "  LỖI  ") + what)
	if not ok:
		fails += 1


func _restart(i: int) -> void:
	main.begin_level(i, false)
	v = main.village
	q = main.quan
	p = main.player
	t = 0


func _put(kind: String, pos: Vector2) -> void:
	var tr := Trap.new()
	tr.setup(kind, pos, false)
	main.ents.add_child(tr)
	main.traps.append(tr)


func _key(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = down
	Input.parse_input_event(e)


func _far() -> Vector2:
	return v.player_start


func _finish_dialog() -> void:
	var guard := 0
	while main.state == main.G.DIALOG and guard < 50:
		main._dialog_next()
		guard += 1


func _npc(id: String) -> QuestNpc:
	for n in v.npcs:
		if n.quest_id == id:
			return n
	return null


func _secret(item: String) -> Secret:
	for s in v.secrets:
		if s.item == item:
			return s
	return null


func _physics_process(delta: float) -> bool:
	if not main.is_node_ready():
		return false
	t += delta
	match step:
		-1:
			if t > 0.2:
				step = 0
				for a in OS.get_cmdline_user_args():
					if a.is_valid_int():
						step = int(a)
		0:
			_restart(0)
			print("Tình huống 1: mồi thơm dụ quan, dính ổ giun trên đường tới mồi")
			p.position = _far()
			q.position = v.patrol[7]
			q.wp_i = 8
			q._goto_wp()
			var lure_pos := v.cell_center(Vector2i(18, 22))
			_put("lure", lure_pos)
			_put("worm", lure_pos + (q.position - lure_pos).normalized() * 30)
			step = 1
		1:
			if t > 20 or main.traps_hit >= 1:
				_check(main.traps_hit >= 1, "quan bị dụ tới mồi và dính ổ giun (bẫy dính: %d)" % main.traps_hit)
				step = 2
				t = 0
		2:
			if t < 4:
				return false
			print("Tình huống 2: lờ cua làm quan nhảy lò cò dẫm thêm bẫy (liên hoàn)")
			_restart(0)
			p.position = _far()
			q.position = v.patrol[2]
			q.wp_i = 3
			q._goto_wp()
			var c := v.patrol[2].lerp(v.patrol[3], 0.35)
			_put("crab", c)
			for i in 5:
				_put("worm", c + Village.to_screen(Vector2.RIGHT.rotated(TAU * i / 5 + 0.3) * 50))
			step = 3
		3:
			if t > 14:
				_check(main.traps_hit >= 2, "nhảy lò cò dẫm thêm bẫy (bẫy dính: %d, liên hoàn x%d)" % [main.traps_hit, main.combo])
				step = 4
		4:
			print("Tình huống 3: bị bắt -> đối đáp")
			_restart(0)
			q.position = v.patrol[1]
			q.wp_i = 2
			q._goto_wp()
			p.position = v.patrol[2]
			step = 5
		5:
			if main.state == main.G.DUEL or t > 15:
				_check(main.state == main.G.DUEL and main.lives == MAXL, "bị bắt -> mở màn đối đáp, chưa mất mạng")
				main._duel_answer((main.duel_correct + 1) % 3)
				step = 50
				t = 0
		50:
			if main.state == main.G.PLAY:
				_check(main.lives == MAXL - 1, "đối sai -> mất 1 mạng (còn %d)" % main.lives)
				q.position = p.position + Vector2(40, 0)
				q._start_chase()
				p.inv_t = 0
				step = 51
				t = 0
		51:
			if main.state == main.G.DUEL or t > 10:
				_check(main.duel_round == 2 and main.duel_time < main.DUEL_TIME, "lần bị bắt thứ hai: đếm nhanh hơn (%d giây)" % int(main.duel_time))
				rage_before = main.rage
				main._duel_answer(main.duel_correct)
				step = 52
				t = 0
		52:
			if main.state == main.G.PLAY:
				_check(main.lives == MAXL - 1 and main.rage > rage_before, "đối đúng -> giữ mạng, quan tức thêm")
				_check(q.state == Quan.S.STUNNED and q.stun_kind == "speechless", "quan đứng cứng họng")
				step = 6
				t = 0
		6:
			print("Tình huống 4: bị đuổi thì chui bụi tre cắt đuôi")
			_restart(0)
			q.position = v.patrol[3]
			p.position = v.patrol[3] + Vector2(0, 90)
			q._start_chase()
			step = 7
		7:
			if t > 0.3 and t < 0.4:
				var best := v.hide_points[0]
				for h in v.hide_points:
					if Village.gdist(h, q.position) > Village.gdist(best, q.position):
						best = h
				p.position = best + Vector2(0, 8)
			if main.badges.has("hide") or t > 12:
				_check(main.badges.has("hide") and main.lives == MAXL, "quan mất dấu khi Quỳnh nấp, không bị bắt")
				step = 8
		8:
			print("Tình huống 5: dây vấp trên cầu -> ngã xuống sông (nhiệm vụ Bà Hai)")
			_restart(0)
			p.position = _far()
			q.position = v.patrol[24]
			q.wp_i = 25
			q._goto_wp()
			_put("trip", v.patrol[25])
			step = 9
		9:
			if t > 10 or main.badges.has("wet"):
				_check(main.badges.has("wet") and main.splashes == 1, "quan ngã xuống sông")
				step = 10
				t = 0
		10:
			if t > 4:
				_check(q.wet_t > 0 and not v.is_water(q.position), "quan đã leo lên bờ, người ướt sũng")
				step = 11
		11:
			print("Tình huống 6: đi bằng bàn phím, không lội xuống sông")
			_restart(0)
			p.position = v.patrol[24]
			q.position = v.patrol[0]
			_key(KEY_A, true)
			step = 12
		12:
			if t > 3.0:
				_key(KEY_A, false)
				_check(Village.gdist(p.position, v.patrol[24]) > 100 and not v.is_water(p.position), "Quỳnh đi bằng phím, không xuống nước")
				step = 13
		13:
			print("Tình huống 7: nhiệm vụ Bà Tú — tìm chim cút, được mở khoá Bẫy chim")
			_restart(0)
			q.position = v.patrol[0]
			var npc := _npc("ba_tu")
			p.position = npc.position + Vector2(-30, 10)
			_check(not "bird" in main.allowed_traps, "đầu màn chưa có Bẫy chim")
			main._talk(npc)
			_check(main.state == main.G.DIALOG, "nói chuyện mở hộp thoại")
			_finish_dialog()
			_check(main.quest_state["ba_tu"] == 1, "đã nhận việc")
			p.position = _secret("chim_cut").position
			step = 14
			t = 0
		14:
			if t > 0.5:
				_check(main.quest_state["ba_tu"] == 2, "nhặt được chim cút -> việc xong, chờ báo")
				p.position = _npc("ba_tu").position + Vector2(-30, 10)
				main._talk(_npc("ba_tu"))
				_finish_dialog()
				_check(main.quest_state["ba_tu"] == 3 and "bird" in main.allowed_traps, "báo lại -> mở khoá Bẫy chim")
				_check(main._secrets_found() == 1, "đồ ẩn 1/%d" % v.secrets.size())
				step = 15
		15:
			print("Tình huống 8: thắng màn 1 -> cốt truyện kết -> mở màn 2")
			main.unlocked = 1
			main.rage = 100
			main._check_win()
			_check(main.state == main.G.DIALOG, "chiếu cốt truyện kết màn")
			_finish_dialog()
			_check(main.state == main.G.END, "màn hình kết thúc")
			_check(main.unlocked >= 2 and main.stars.get("lang_que", 0) >= 1, "mở màn 2, được %d sao" % main.stars.get("lang_que", 0))
			step = 16
		16:
			print("Tình huống 9: Chúa kén ăn không thèm mồi thơm, nhưng mắc mầm đá")
			_restart(3)
			p.position = _far()
			q.position = v.patrol[4]
			q.wp_i = 5
			q._goto_wp()
			_put("lure", v.patrol[4] + Vector2(60, 20))
			step = 17
		17:
			if t > 3:
				_check(q.state != Quan.S.LURED and q.state != Quan.S.EATING, "Chúa bỏ qua mồi thơm")
				pot = v.patrol[10] + Vector2(0, -30)
				main.inv = {"tre": 9, "day_may": 9, "thoc": 9, "giun": 9}
				p.position = pot
				main.selected = Trap.ORDER.find("feast")
				main._place_trap()
				# trốn vào bụi tre xa nồi nhất, khỏi bị Chúa thấy
				var far_hide := v.hide_points[0]
				for h in v.hide_points:
					if Village.gdist(h, pot) > Village.gdist(far_hide, pot):
						far_hide = h
				p.position = far_hide + Vector2(0, 8)
				for i in 5:
					_put("worm" if i % 2 == 0 else "crab", pot + Village.to_screen(Vector2.RIGHT.rotated(TAU * i / 5) * 62))
				seen_wait = false
				step = 18
				t = 0
		18:
			if q.state == Quan.S.FEAST_WAIT:
				seen_wait = true
			if main.feast_cd > 0 or t > 90 or main.state != main.G.PLAY:
				_check(seen_wait, "Chúa tới ngồi chờ mầm đá")
				_check(main.traps_hit >= 2 or main.state != main.G.PLAY, "đi quanh nồi dính %d bẫy" % main.traps_hit)
				_check(main.feast_reveals == 1 or main.rage >= 100, "lật bài «Đại phong» (bực %d%%)" % int(main.rage))
				step = 19
		19:
			print("Tình huống 10: lính lệ màn 3 bắt được -> đối đáp với Lính lệ")
			_restart(2)
			var gd: Quan = main.guard
			_check(gd != null and gd.is_guard, "màn 3 có lính lệ")
			q.position = v.patrol[5]
			p.position = v.guard_route[1]          # đứng chắn đường lính sắp đi
			step = 20
		20:
			if main.state == main.G.DUEL or t > 10:
				_check(main.state == main.G.DUEL and main.duel_catcher == main.guard and main.hud.villain_name == "Lính lệ", "Lính lệ tóm được, ra đối")
				main._duel_answer(main.duel_correct)
				step = 21
				t = 0
		21:
			if main.state == main.G.PLAY:
				_check(main.rage == 0 and main.hud.villain_name == main.quan.display_name, "đối thắng lính: quan Huyện không tức thêm, giao diện trả lại tên quan")
				p.position = _far()
				var g2: Quan = main.guard
				main.quan.position = v.patrol[11]        # quan Huyện đi tuần xa phía nam
				main.quan.wp_i = 12
				main.quan._goto_wp()
				_put("worm", g2.route[6])               # góc sân lính sắp đi qua
				step = 22
				t = 0
		22:
			if main.guard_hits >= 1 or t > 20:
				_check(main.guard_hits == 1, "lính lệ dính bẫy, tính cho nhiệm vụ chú tiều phu")
				loop_level = 0
				loop_guard = false
				step = 30
		30:
			_restart(loop_level)
			var who: Quan = main.guard if loop_guard else main.quan
			print("Tình huống 11.%d: %s màn %d đi trọn vòng tuần tra" % [loop_level + 1, who.display_name, loop_level + 1])
			step = 31
		31:
			p.position = _far()
			p.in_hiding = true
			var who: Quan = main.guard if loop_guard else main.quan
			for w in main.watchers:
				w.suspicion = 0
			if t > 260 or (who.wp_i == 0 and t > 15):
				_check(who.wp_i == 0, "đi hết %d điểm trong %d giây" % [who.route.size(), int(t)])
				if not loop_guard and loop_level >= 2:
					loop_guard = true
				else:
					loop_guard = false
					loop_level += 1
				step = 30 if loop_level < 4 else 40
		40:
			print("Tình huống 12: hồ sơ Trạng — XP, lên cấp, hiệu ứng, túi mang qua màn")
			main.profile.reset()
			_restart(0)
			var pr: Profile = main.profile
			_check(pr.level("muu") == 1 and main.MAX_TRAPS + pr.max_traps_bonus() == 6, "cấp 1: 6 bẫy, chưa có thưởng")
			for i in 12:
				main._xp("muu", 6)
			_check(pr.level("muu") == 3 and pr.max_traps_bonus() == 1, "72 XP Mưu mẹo -> cấp 3, +1 bẫy (%d)" % (main.MAX_TRAPS + pr.max_traps_bonus()))
			main._xp("chu", 40)
			_check(pr.level("chu") == 2 and pr.duel_time_bonus() == 1.0, "Chữ nghĩa cấp 2 -> +1 giây đối đáp")
			main._xp("tieng", 80)
			_check(pr.level("tieng") == 3 and q.suspect_mul > 1.1 and v.spots[0].respawn_mul < 0.9, "Tiếng tăm cấp 3 -> quan nghi nhanh hơn, nguyên liệu mọc nhanh hơn")
			main.inv = {"tre": 12, "day_may": 3, "thoc": 0, "giun": 1}
			main.rage = 100
			main._check_win()
			_finish_dialog()
			_check(pr.bag["tre"] == 9 and pr.bag["day_may"] == 3, "thắng màn: túi mang theo (tối đa 9/loại): %s" % str(pr.bag))
			_restart(1)
			_check(main.inv["tre"] == 2 + 9 and main.inv["day_may"] == 1 + 3, "màn 2 bắt đầu với túi + gói nguyên liệu của màn: %s" % str(main.inv))
			var p2 := Profile.new()
			p2.load_from_disk()
			_check(p2.xp == pr.xp and p2.bag == pr.bag, "hồ sơ lưu xuống đĩa và nạp lại đúng")
			pr.reset()
			pr.save()
			step = 41
		41:
			print("Tình huống 13: joystick ảo")
			_restart(0)
			q.position = v.patrol[0]
			main.hud.set_touch_mode(true)
			_check(main.hud.joystick.visible, "bật chế độ cảm ứng -> joystick hiện")
			pot = p.position
			Input.action_press("move_right")      # VirtualJoystick của Godot cũng bắn action này
			step = 42
		42:
			if t > 1.5:
				Input.action_release("move_right")
				_check(p.position.x - pot.x > 100, "kéo cần sang phải -> Quỳnh đi sang phải (%d px)" % int(p.position.x - pot.x))
				p.position = _npc("ba_tu").position + Vector2(-30, 10)
				main._physics_process(1.0 / 60)
				_check(main.hud.wheel.visible and main.hud.wheel.kinds == main.allowed_traps, "vòng kỹ năng hiện đúng các bẫy đang mở")
				var n0: int = main.traps.size()
				main.hud.wheel.skill_pressed.emit("trip")
				_check(main.traps.size() == n0 + 1 and main.last_kind == "trip", "bấm nút Dây vấp -> đặt ngay, nút chính nhớ bẫy vừa dùng")
				main.inv["tre"] += 5
				main.inv["day_may"] += 5
				p.position += Vector2(60, 0)
				main.hud.wheel.skill_pressed.emit("trip")
				_check(main.traps.size() == n0 + 1, "đang hồi chiêu -> chưa đặt được cái thứ hai")
				p.position = _npc("ba_tu").position + Vector2(-30, 10)
				main._physics_process(1.0 / 60)
				main.hud.wheel.main_pressed.emit()
				_check(main.state == main.G.DIALOG, "đứng gần dân làng, bấm nút chính -> nói chuyện")
				_finish_dialog()
				main.hud.set_touch_mode(false)
				step = 43
		43:
			print("Tình huống 14: menu, trang phục, huy chương, cài đặt, tạm dừng")
			var pr: Profile = main.profile
			pr.reset()
			main.stars = {}
			main.show_main_menu()
			_check(main.state == main.G.TITLE and main.menu.current == "main", "về menu chính")
			_check(pr.outfit_unlocked("nau", 0) and not pr.outfit_unlocked("cham", 0), "áo nâu mở sẵn, áo chàm khoá khi 0 sao")
			_check(pr.outfit_unlocked("cham", 3), "áo chàm mở khi đủ 3 sao")
			pr.badges["wet"] = true
			_check(pr.outfit_unlocked("tim", 0), "áo tím mở khi có huy hiệu Ướt như chuột lột")
			pr.outfit = "tim"
			main.menu.show_screen("character")
			_check(main.menu.current == "character" and main.menu.preview.modulate == pr.outfit_tint(), "màn Nhân vật: xem trước đúng màu áo đang mặc")
			main.stars = {"lang_que": 3}
			pr.wins = 1
			var got := pr.check_medals(3, 1, 4)
			_check(got == ["first_win"] and pr.medals.has("first_win"), "huy chương Trạng ra mắt sau màn thắng đầu")
			main.menu.show_screen("settings")
			main.menu.s_joy.value = 1.3
			main.menu.s_touch.select(1)
			main.menu._apply_settings()
			var p2 := Profile.new()
			p2.load_from_disk()
			_check(is_equal_approx(p2.settings["joy_size"], 1.3) and p2.settings["touch"] == "on", "cài đặt lưu xuống đĩa")
			_restart(0)
			_check(main.hud.touch_mode and main.hud.joystick.joystick_size > 150.0 * 1.2 and p.tint == pr.outfit_tint(), "vào màn: cảm ứng luôn bật, joystick to hơn, Quỳnh mặc áo tím")
			main._pause()
			_check(main.state == main.G.PAUSE and main.menu.current == "pause", "ESC -> tạm dừng")
			main._resume()
			_check(main.state == main.G.PLAY and not main.menu.is_open(), "tiếp tục -> chơi tiếp")
			pr.settings["touch"] = "auto"
			pr.settings["joy_size"] = 1.0
			pr.reset()
			pr.save()
			main.hud.set_touch_mode(false)
			step = 44
		44:
			print("XONG — số lỗi: %d" % fails)
			quit(1 if fails > 0 else 0)
	return false

extends SceneTree
## Chạy MỘT LẦN để chuyển lời thoại trong levels.gd sang dialogue/story.dialogue
## (định dạng Dialogue Manager). Sau đó sửa lời thoại thẳng trong file .dialogue.
##   godot --headless --path . -s res://tools/export_dialogue.gd

func _init() -> void:
	var out := "# Cốt truyện & lời NPC — Trạng Troll Quan (Dialogue Manager)\n"
	out += "# Tên nhân vật = id: narrator / quynh / villain / guard / id người giao việc (Levels.QUESTS)\n"
	out += "# Sửa ở đây, không cần sửa code. Mỗi đoạn bắt đầu bằng '~ tên_đoạn', kết thúc '=> END'.\n\n"
	for lv in Levels.LEVELS:
		out += "## ===== Màn: %s =====\n" % lv["title"]
		out += _block("lv_%s_intro" % lv["id"], lv["intro"])
		out += _block("lv_%s_outro" % lv["id"], lv["outro"])
	for id in Levels.QUESTS:
		var q: Dictionary = Levels.QUESTS[id]
		out += "## ===== Nhiệm vụ: %s (%s) =====\n" % [q["title"], q["name"]]
		out += _block("quest_%s_start" % id, q["start"])
		out += _block("quest_%s_done" % id, q["done"])
		out += _block("quest_%s_thanks" % id, [[id, "Cảm ơn cháu nhé, Quỳnh!"]])
	var f := FileAccess.open("res://dialogue/story.dialogue", FileAccess.WRITE)
	f.store_string(out)
	f.close()
	print("Đã ghi dialogue/story.dialogue (%d dòng)" % out.split("\n").size())
	quit()


func _block(title: String, lines: Array) -> String:
	var s := "~ %s\n" % title
	for l in lines:
		s += "%s: %s\n" % [l[0], l[1]]
	return s + "=> END\n\n"

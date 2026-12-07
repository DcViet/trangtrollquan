class_name Profile
## Hồ sơ Trạng — lớp RPG nhẹ: ba chỉ số lên cấp theo cách chơi, giữ qua các màn và lưu lại.
##
##   Mưu mẹo  (XP khi bẫy trúng)      → bẫy đặt được nhiều hơn, bẫy làm quan tức hơn
##   Chữ nghĩa(XP khi đối thắng)      → thêm thời gian đối đáp, đối thắng quan tức hơn
##   Tiếng tăm(XP khi xong nhiệm vụ)  → dân làng cho thóc hậu hơn, nguyên liệu mọc nhanh hơn;
##                                      nhưng quan nghe tên là nghi sớm hơn (khó lên tự nhiên)
##
## Túi nguyên liệu cũng mang theo giữa các màn (đầu màn cộng thêm gói nguyên liệu của màn).
## Cân bằng: sửa STATS / XP_TABLE. Mỗi cấp cần XP = XP_TABLE[cấp-1].

const SAVE_PATH := "user://profile.cfg"
const MAX_LEVEL := 6
const XP_TABLE := [30, 70, 130, 220, 340]        # XP cần để lên cấp 2..6

const STATS := {
	"muu": {"name": "Mưu mẹo", "icon": "items/item_item_day_may.png", "color": Color(0.85, 0.5, 0.15),
		"desc": "Mỗi cấp: +1 bẫy đặt cùng lúc (từ cấp 3), bẫy làm quan tức thêm 8%"},
	"chu": {"name": "Chữ nghĩa", "icon": "badges/badge_seal_epic.png", "color": Color(0.25, 0.4, 0.75),
		"desc": "Mỗi cấp: +1 giây đối đáp, đối thắng quan tức thêm 25%"},
	"tieng": {"name": "Tiếng tăm", "icon": "ui/icon_coin.png", "color": Color(0.8, 0.65, 0.1),
		"desc": "Mỗi cấp: dân cho thêm thóc, nguyên liệu mọc nhanh 8%; nhưng quan nghi nhanh hơn 6%"},
}
const STAT_ORDER := ["muu", "chu", "tieng"]

## XP mỗi việc
const XP_TRAP := 6             # bẫy trúng quan
const XP_SPLASH := 6           # cộng thêm khi ngã xuống nước
const XP_COMBO := 3            # mỗi bậc liên hoàn
const XP_DUEL := 12            # đối thắng
const XP_DUEL_HARD := 6        # cộng thêm nếu câu xỏ quan (rage >= 8)
const XP_QUEST := 20           # xong nhiệm vụ
const XP_SECRET := 5           # tìm được đồ ẩn
const XP_WIN := 15             # thắng màn (vào Tiếng tăm)

var xp := {"muu": 0, "chu": 0, "tieng": 0}
var bag := {"tre": 0, "day_may": 0, "thoc": 0, "giun": 0}
var trap_count := 0
var duel_wins := 0
var quests_done := 0


func level(stat: String) -> int:
	var lv := 1
	for need in XP_TABLE:
		if xp[stat] >= need:
			lv += 1
	return lv


func xp_in_level(stat: String) -> Array:
	## -> [xp đã có trong cấp hiện tại, xp cần cho cấp này] ; cấp tối đa -> [1, 1]
	var lv := level(stat)
	if lv >= MAX_LEVEL:
		return [1, 1]
	var base: int = XP_TABLE[lv - 2] if lv >= 2 else 0
	return [xp[stat] - base, XP_TABLE[lv - 1] - base]


## Cộng XP; trả về cấp mới nếu lên cấp, 0 nếu không.
func gain(stat: String, amount: int) -> int:
	var before := level(stat)
	xp[stat] = mini(xp[stat] + amount, XP_TABLE[-1] + 999)
	var after := level(stat)
	return after if after > before else 0


# ---------- hiệu ứng theo cấp ----------
func max_traps_bonus() -> int:
	return maxi(level("muu") - 2, 0)


func trap_rage_mul() -> float:
	return 1.0 + 0.08 * (level("muu") - 1)


func duel_time_bonus() -> float:
	return float(level("chu") - 1)


func duel_rage_mul() -> float:
	return 1.0 + 0.25 * (level("chu") - 1)


func gift_bonus() -> int:
	return level("tieng") - 1


func respawn_mul() -> float:
	return 1.0 / (1.0 + 0.08 * (level("tieng") - 1))


func suspect_mul() -> float:
	return 1.0 + 0.06 * (level("tieng") - 1)


# ---------- lưu / nạp ----------
func save() -> void:
	var cf := ConfigFile.new()
	cf.set_value("profile", "xp", xp)
	cf.set_value("profile", "bag", bag)
	cf.set_value("profile", "trap_count", trap_count)
	cf.set_value("profile", "duel_wins", duel_wins)
	cf.set_value("profile", "quests_done", quests_done)
	cf.save(SAVE_PATH)


func load_from_disk() -> void:
	var cf := ConfigFile.new()
	if cf.load(SAVE_PATH) != OK:
		return
	xp = cf.get_value("profile", "xp", xp)
	bag = cf.get_value("profile", "bag", bag)
	trap_count = cf.get_value("profile", "trap_count", 0)
	duel_wins = cf.get_value("profile", "duel_wins", 0)
	quests_done = cf.get_value("profile", "quests_done", 0)


func reset() -> void:
	xp = {"muu": 0, "chu": 0, "tieng": 0}
	bag = {"tre": 0, "day_may": 0, "thoc": 0, "giun": 0}
	trap_count = 0
	duel_wins = 0
	quests_done = 0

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

## Trang phục: đổi màu áo Quỳnh (modulate). unlock: điều kiện mở (sao tổng / huy hiệu / cấp)
const OUTFITS := {
	"nau": {"name": "Áo nâu làng", "tint": Color(1, 1, 1), "unlock": "", "desc": "Áo nâu sồng quen thuộc của Quỳnh."},
	"cham": {"name": "Áo chàm", "tint": Color(0.62, 0.78, 1.0), "unlock": "stars:3", "desc": "Nhuộm chàm xứ Thanh. Mở khi có 3 sao."},
	"luc": {"name": "Áo lục", "tint": Color(0.72, 1.0, 0.7), "unlock": "stars:6", "desc": "Xanh như lúa non. Mở khi có 6 sao."},
	"tim": {"name": "Áo tím Huế", "tint": Color(0.9, 0.72, 1.0), "unlock": "badge:wet", "desc": "Mở khi được huy hiệu Ướt như chuột lột."},
	"do": {"name": "Áo điều", "tint": Color(1.0, 0.6, 0.55), "unlock": "badge:daiphong", "desc": "Đỏ như hội làng. Mở khi được huy hiệu Thiết chúa Đại phong."},
	"vang": {"name": "Áo gấm vàng", "tint": Color(1.0, 0.9, 0.5), "unlock": "level:muu:4", "desc": "Mưu mẹo cấp 4 mới xứng mặc."},
	"den": {"name": "Áo the thâm", "tint": Color(0.55, 0.55, 0.62), "unlock": "stars:12", "desc": "Áo the của ông Trạng. Mở khi đủ 12 sao."},
}
const OUTFIT_ORDER := ["nau", "cham", "luc", "tim", "do", "vang", "den"]

## Huy chương: thành tích tích luỹ cả hành trình
const MEDALS := {
	"first_win": {"name": "Trạng ra mắt", "desc": "Thắng màn đầu tiên", "tex": "badges/badge_boat_common.png"},
	"all_levels": {"name": "Đi hết hành trình", "desc": "Thắng cả 4 màn", "tex": "badges/badge_seal_epic.png"},
	"stars_12": {"name": "Trọn vẹn", "desc": "Đủ 12 sao", "tex": "badges/badge_cake_rare.png"},
	"traps_50": {"name": "Vua bẫy", "desc": "50 bẫy trúng quan", "tex": "badges/badge_leaf_uncommon.png"},
	"duels_10": {"name": "Miệng lưỡi Trạng", "desc": "Đối thắng 10 lần", "tex": "badges/badge_bell_uncommon.png"},
	"quests_8": {"name": "Ơn làng", "desc": "Xong 8 nhiệm vụ", "tex": "badges/badge_hat_common.png"},
}
const MEDAL_ORDER := ["first_win", "all_levels", "stars_12", "traps_50", "duels_10", "quests_8"]

var xp := {"muu": 0, "chu": 0, "tieng": 0}
var outfit := "nau"
var badges := {}            # huy hiệu đã từng đạt (tích luỹ qua mọi ván)
var medals := {}
var wins := 0
var settings := {"music": 0.8, "sfx": 1.0, "touch": "auto", "joy_size": 1.0, "fullscreen": false}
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
	cf.set_value("profile", "outfit", outfit)
	cf.set_value("profile", "badges", badges)
	cf.set_value("profile", "medals", medals)
	cf.set_value("profile", "wins", wins)
	cf.set_value("settings", "v", settings)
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
	outfit = cf.get_value("profile", "outfit", "nau")
	badges = cf.get_value("profile", "badges", {})
	medals = cf.get_value("profile", "medals", {})
	wins = cf.get_value("profile", "wins", 0)
	var sv: Dictionary = cf.get_value("settings", "v", {})
	for k in sv:
		settings[k] = sv[k]


func reset() -> void:
	xp = {"muu": 0, "chu": 0, "tieng": 0}
	bag = {"tre": 0, "day_may": 0, "thoc": 0, "giun": 0}
	trap_count = 0
	duel_wins = 0
	quests_done = 0
	outfit = "nau"
	badges = {}
	medals = {}
	wins = 0


# ---------- trang phục / huy chương ----------
func outfit_unlocked(id: String, total_stars: int) -> bool:
	var u: String = OUTFITS[id]["unlock"]
	if u == "":
		return true
	var p := u.split(":")
	match p[0]:
		"stars":
			return total_stars >= int(p[1])
		"badge":
			return badges.has(p[1])
		"level":
			return level(p[1]) >= int(p[2])
	return false


func outfit_tint() -> Color:
	return OUTFITS.get(outfit, OUTFITS["nau"])["tint"]


## Xét huy chương mới; trả về danh sách id vừa đạt.
func check_medals(total_stars: int, levels_won: int, level_count: int) -> Array:
	var got: Array = []
	var cond := {
		"first_win": wins >= 1, "all_levels": levels_won >= level_count, "stars_12": total_stars >= 12,
		"traps_50": trap_count >= 50, "duels_10": duel_wins >= 10, "quests_8": quests_done >= 8,
	}
	for k in cond:
		if cond[k] and not medals.has(k):
			medals[k] = true
			got.append(k)
	return got

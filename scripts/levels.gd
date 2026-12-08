class_name Levels
## Dữ liệu hành trình: 4 màn, mỗi màn một nơi, một phản diện, cốt truyện, nhiệm vụ, đồ ẩn.
## Cốt truyện viết mới, phỏng theo tinh thần giai thoại Trạng Quỳnh dân gian.
##
## Lời thoại (cốt truyện, lời NPC) nằm trong dialogue/story.dialogue (Dialogue Manager):
##   lv_<id>_intro / lv_<id>_outro / quest_<id>_start / quest_<id>_done / quest_<id>_thanks

## Vật phẩm ẩn (đồ tìm được trên bản đồ)
const ITEMS := {
	"chim_cut": {"name": "Chim cút của bà Tú", "icon": "items/item_item_chim_cut.png"},
	"ca_chep_vang": {"name": "Cá chép vàng", "icon": "items/item_item_ca_chep_vang.png"},
	"ca_chep": {"name": "Giỏ cá chép", "icon": "items/item_item_ca_chep.png"},
	"cua_dong": {"name": "Cua đồng", "icon": "items/item_item_cua_dong.png"},
	"chim_se": {"name": "Chim sẻ", "icon": "items/item_item_chim_se.png"},
	"ca_dong": {"name": "Cá đồng", "icon": "items/item_item_ca_dong.png"},
	"khe_dat": {"name": "Tờ khế đất đóng triện", "icon": "badges/badge_seal_epic.png"}
}

## Nhiệm vụ. task.type: fetch (tìm đồ) / trap (phản diện dính bẫy loại kind, count lần)
##   / splash (cho ngã xuống nước) / guard (lính lệ dính bẫy count lần) / feast (lừa ăn mầm đá) / give (nộp nguyên liệu)
## reward: nguyên liệu, "life": +mạng, "unlock": mở khoá loại bẫy
const QUESTS := {
	"ba_tu": {"name": "Bà Tú", "char": "npc_ba_tu", "tint": Color(1, 1, 1),
		"title": "Con chim cút của bà",
		"task": {"type": "fetch", "item": "chim_cut"},
		"reward": {"unlock": "bird", "thoc": 2}},
	"ba_hai": {"name": "Bà Hai bán cá", "char": "npc_ba_tu", "tint": Color(0.75, 0.9, 1.0),
		"title": "Cho quan tắm sông",
		"task": {"type": "splash"},
		"reward": {"unlock": "crab", "giun": 2}},
	"co_xoi": {"name": "Cô bán xôi", "char": "npc_ba_tu", "tint": Color(1.0, 0.85, 0.75),
		"title": "Giỏ cá bị cân điêu",
		"task": {"type": "fetch", "item": "ca_chep"},
		"reward": {"tre": 2, "thoc": 2}},
	"ong_nhieu": {"name": "Bà hàng nước", "char": "npc_ba_tu", "tint": Color(0.85, 1.0, 0.8),
		"title": "Chim vỡ tổ giữa chợ",
		"task": {"type": "trap", "kind": "bird", "count": 1},
		"reward": {"life": 1}},
	"ba_cu": {"name": "Bà cụ làng Đông", "char": "npc_ba_tu", "tint": Color(0.9, 0.85, 0.95),
		"title": "Tờ khế đất",
		"task": {"type": "fetch", "item": "khe_dat"},
		"reward": {"life": 1, "day_may": 2}},
	"chu_tieu": {"name": "Chú tiều phu", "char": "npc_ba_tu", "tint": Color(0.95, 0.9, 0.7),
		"title": "Dạy lính lệ một bài",
		"task": {"type": "guard", "count": 2},
		"reward": {"tre": 3, "giun": 2}},
	"thi_nu": {"name": "Thị nữ", "char": "npc_ba_tu", "tint": Color(1.0, 0.8, 0.85),
		"title": "Cá chép vàng tiến chúa",
		"task": {"type": "fetch", "item": "ca_chep_vang"},
		"reward": {"tre": 2, "thoc": 2}},
	"ong_bep": {"name": "Ông bếp", "char": "npc_ba_tu", "tint": Color(0.85, 0.85, 0.85),
		"title": "Món ăn lạ dâng chúa",
		"task": {"type": "feast"},
		"reward": {"life": 1}}
}

## Phản diện. speed/view: hệ số so với quan Tri phủ. lure: hệ số bán kính bị mồi thơm dụ.
const VILLAINS := {
	"tri_phu": {"name": "Quan Tri phủ", "tint": Color(1, 1, 1), "speed": 1.0, "view": 1.0, "lure": 1.0},
	"phu_ong": {"name": "Phú ông", "tint": Color(1.0, 0.82, 0.5), "speed": 0.85, "view": 0.85, "lure": 2.0,
		"pause": ["Tiền! Tiền của ta đâu?", "Hôm nay thu được bao nhiêu lãi nhỉ...", "Đứa nào ăn chịu thì liệu hồn!"],
		"chase": ["Thằng ranh, trả tiền đây!", "Đứng lại, ta cho vay nặng lãi bây giờ!"]},
	"quan_huyen": {"name": "Quan Huyện", "tint": Color(1.0, 0.72, 0.68), "speed": 1.1, "view": 1.15, "lure": 1.0,
		"pause": ["Lính đâu! Canh cho cẩn thận!", "Thằng Quỳnh dám vào phủ ta à?"],
		"chase": ["Bắt lấy thằng Quỳnh cho ta!", "Lính đâu, vây nó lại!"]},
	"chua": {"name": "Chúa", "tint": Color(1.0, 0.92, 0.55), "speed": 0.9, "view": 1.2, "lure": 1.0, "ignores_lure": true,
		"pause": ["Ta chán ăn quá...", "Sơn hào hải vị cũng nhạt như nước ốc.", "Có món gì lạ không?"],
		"chase": ["Kẻ nào dám vô lễ?!", "Quân đâu, bắt nó!"],
		"lure_refuse": "Hừ, đồ ăn vặt ven đường, ta không thèm!"}
}
const GUARD := {"name": "Lính lệ", "tint": Color(0.55, 0.5, 0.45), "speed": 1.05, "view": 0.95, "lure": 0.0, "ignores_lure": true,
	"pause": ["Canh gác cẩn mật!", "Ngáp... trưa rồi mà chưa đổi gác."], "chase": ["Đứng lại! Lính lệ đây!", "Bắt được mày rồi!"]}

const LEVELS := [
	{"id": "lang_que", "title": "Làng quê", "subtitle": "Quan Tri phủ về làng", "scene": "res://scenes/levels/level_1.tscn",
		"villain": "tri_phu", "time": 360.0, "traps": ["trip", "worm", "lure"],
		"inv": {"tre": 1, "day_may": 1, "thoc": 2, "giun": 0}},
	{"id": "cho_huyen", "title": "Chợ huyện", "subtitle": "Phú ông keo kiệt", "scene": "res://scenes/levels/level_2.tscn",
		"villain": "phu_ong", "time": 360.0, "traps": ["trip", "worm", "crab", "bird", "lure"],
		"inv": {"tre": 2, "day_may": 1, "thoc": 3, "giun": 1}},
	{"id": "phu_huyen", "title": "Phủ quan Huyện", "subtitle": "Lính lệ canh gác", "scene": "res://scenes/levels/level_3.tscn",
		"villain": "quan_huyen", "guard": true, "time": 420.0, "traps": ["trip", "worm", "crab", "bird", "lure"],
		"inv": {"tre": 2, "day_may": 2, "thoc": 2, "giun": 1}},
	{"id": "kinh_thanh", "title": "Kinh thành", "subtitle": "Thiết chúa Đại phong", "scene": "res://scenes/levels/level_4.tscn",
		"villain": "chua", "guard": true, "time": 420.0, "traps": ["trip", "worm", "crab", "bird", "lure", "feast"],
		"inv": {"tre": 3, "day_may": 1, "thoc": 2, "giun": 1}},
]

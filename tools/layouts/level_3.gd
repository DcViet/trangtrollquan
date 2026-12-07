extends RefCounted
## Màn 3 — Phủ quan Huyện: dinh và công đường quanh sân lớn, lính lệ đi tuần, làng phía nam, sông phía đông.

const DATA := {
	"size": Vector2i(36, 36), "seed": 1503,
	"rivers": [[Vector2(33, -3), Vector2(31.5, 8), Vector2(32, 18), Vector2(30.6, 28), Vector2(31, 39)]],
	"roads": [
		[Vector2(16, 8.5), Vector2(16, 10)],
		[Vector2(5.5, 8.5), Vector2(8, 10)],
		[Vector2(16, 16), Vector2(16, 22), Vector2(14, 30), Vector2(12, 37)],
		[Vector2(24, 13), Vector2(29, 12.8), Vector2(37, 12.4)],
		[Vector2(8, 13), Vector2(-1, 14)],
		[Vector2(4, 21), Vector2(16, 22), Vector2(27, 21)],
		[Vector2(27, 21), Vector2(27, 30)],
		[Vector2(27, 30), Vector2(16, 31), Vector2(14, 30)],
	],
	"plazas": [Rect2i(8, 10, 17, 7)],
	"ponds": [[Vector2(17.5, 19.5), 1.9], [Vector2(11, 19.5), 1.7]],
	"fields": [Rect2i(5, 32, 6, 4), Rect2i(18, 32, 8, 4)],
	"buildings": [
		["mansion", 13, 2], ["dinh", 4, 4], ["forge", 22, 5], ["loom", 25, 8], ["banyan", 26, 14],
		["house", 4, 24], ["house", 9, 27], ["house", 20, 27], ["house", 25, 24], ["bakery", 2, 29],
	],
	"singles": [
		["well", 22, 24], ["gate", 10, 35], ["gate", 14.4, 34.2], ["blossom", 20, 1], ["blossom", 9, 2], ["blossom", 23, 17.4],
		["willow", 14.5, 18], ["willow", 20.4, 19], ["willow", 8.6, 20], ["banana", 7, 25.5], ["banana", 19, 25],
		["rock", 29, 17], ["rock", 28.6, 7], ["rock", 2, 17],
	],
	"hides": [
		Vector2(11, 3), Vector2(11, 5.5), Vector2(20, 3), Vector2(20.4, 5.6), Vector2(9, 17.6), Vector2(24.6, 17.4),
		Vector2(7, 11), Vector2(25.6, 11), Vector2(12, 24), Vector2(20.5, 23.6), Vector2(5, 19), Vector2(28.6, 19.4),
		Vector2(13.6, 27), Vector2(24, 28.6), Vector2(3, 10), Vector2(29, 10),
	],
	"groves": [[Vector2(2, 2), 4, 1.8], [Vector2(28, 2), 4, 2.0], [Vector2(34, 34), 3, 1.5], [Vector2(2, 35), 3, 1.2],
		[Vector2(34, 22), 3, 1.5]],
	"water_decor": [Vector2(17.5, 20), Vector2(30.8, 24)],
	"field_decor": [Vector2(7, 34), Vector2(22, 34)],
	"spots": [
		["tre", 2, 6], ["tre", 29, 5], ["tre", 10, 31], ["tre", 25, 34],
		["day_may", 6, 16], ["day_may", 23, 27], ["day_may", 2, 27], ["day_may", 29, 18],
		["thoc", 19, 33], ["thoc", 23, 34], ["thoc", 6, 33], ["thoc", 9, 34],
		["giun", 12, 22.2], ["giun", 19, 23.6], ["giun", 25, 27], ["giun", 2, 19],
	],
	"patrol": [
		["Stop_PhuHuyen", 16, 9.5], ["P", 16, 13], ["P", 16, 17], ["P", 16, 22], ["P", 10, 21.5], ["Stop_LangTay", 4, 21],
		["P", 10, 21.5], ["P", 16, 22], ["P", 22, 21.5], ["P", 27, 21], ["Stop_BenSong", 27, 25.5], ["P", 27, 30],
		["P", 20, 30.6], ["Stop_XomNam", 14.5, 30.4], ["P", 15.6, 26], ["P", 16, 22], ["P", 16, 17], ["P", 20, 13.5],
		["P", 24, 13], ["Stop_CauDong", 30, 12.8], ["P", 24, 13], ["P", 16, 13], ["P", 8, 13], ["Stop_CongTay", 2, 13.8],
		["P", 8, 13], ["P", 16, 13],
	],
	"guard": [["Stop_G1", 9, 9], ["P", 9, 13], ["P", 9, 17.4], ["P", 16, 17.6], ["Stop_G2", 24, 17.2], ["P", 24, 13],
		["P", 24, 9.4], ["Stop_G3", 16, 9.4]],
	"villager": [],
	"npcs": [["ba_cu", 6.6, 26.6], ["chu_tieu", 21.4, 25.4]],
	"secrets": [["khe_dat", 15.5, 0.8], ["ca_chep_vang", 14.1, 20.6], ["chim_se", 28.6, 19.4]],
	"player_start": Vector2(12.4, 34.6), "quan_start": Vector2(16, 9.5), "guard_start": Vector2(9, 9),
}

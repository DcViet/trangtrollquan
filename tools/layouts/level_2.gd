extends RefCounted
## Màn 2 — Chợ huyện: con kênh cắt ngang thị trấn, chợ giữa phố, nhà Phú ông góc tây bắc.

const DATA := {
	"size": Vector2i(36, 36), "seed": 702,
	"rivers": [[Vector2(-3, 21), Vector2(6, 20), Vector2(13, 21.5), Vector2(20, 20.5), Vector2(27, 21.5), Vector2(39, 20.5)]],
	"roads": [
		[Vector2(-1, 14), Vector2(37, 14)],
		[Vector2(17, -1), Vector2(17, 6)],
		[Vector2(17, 12), Vector2(17, 37)],
		[Vector2(7, 14), Vector2(7, 31)],
		[Vector2(28, 14), Vector2(28, 31)],
		[Vector2(7, 31), Vector2(28, 31)],
		[Vector2(4, 9.5), Vector2(4, 14)],
	],
	"plazas": [Rect2i(12, 6, 10, 7)],
	"ponds": [[Vector2(31, 30), 2.0]],
	"fields": [Rect2i(33, 24, 3, 6)],
	"buildings": [
		["mansion", 1, 3], ["stall", 13, 7], ["stall", 19, 7], ["stall", 13, 10], ["stall", 19, 10],
		["bakery", 23, 8], ["house", 9, 16], ["house", 19, 16], ["house", 24, 16], ["house", 31, 16],
		["house", 2, 24], ["house", 10, 24], ["house", 20, 24], ["house", 31, 24], ["house", 10, 33],
		["forge", 24, 24], ["loom", 13, 27], ["kiln", 32, 33], ["banyan", 29, 4],
	],
	"singles": [
		["well", 23, 4], ["willow", 3, 18], ["willow", 12, 24.6], ["willow", 22, 18], ["willow", 33, 22.6],
		["blossom", 8, 2], ["blossom", 22, 2], ["blossom", 33, 10], ["banana", 11, 18], ["banana", 26, 18],
		["banana", 33, 18.4], ["banana", 3, 28], ["rock", 14, 19], ["rock", 25, 22.8],
	],
	"hides": [
		Vector2(6, 12), Vector2(6.6, 12.6), Vector2(15.6, 15.6), Vector2(18.3, 18.2), Vector2(26.4, 12.3),
		Vector2(29.6, 12.6), Vector2(5.6, 26), Vector2(8.6, 29.4), Vector2(15.6, 29), Vector2(19, 33),
		Vector2(26.4, 26), Vector2(26.4, 33), Vector2(33, 12.5), Vector2(10.6, 8.6),
	],
	"groves": [[Vector2(26, 2), 5, 2.5], [Vector2(33, 3), 4, 2.0], [Vector2(2, 33), 5, 2.5], [Vector2(34, 34), 3, 1.5],
		[Vector2(22, 28), 3, 1.5], [Vector2(1, 18), 3, 1.2]],
	"water_decor": [Vector2(30.5, 30.5), Vector2(12, 21.5)],
	"field_decor": [Vector2(34, 26)],
	"spots": [
		["tre", 26, 6], ["tre", 3, 30], ["tre", 34.4, 17.6], ["tre", 20, 34],
		["day_may", 10, 10], ["day_may", 24, 18.4], ["day_may", 2, 23], ["day_may", 31, 27],
		["thoc", 34, 25], ["thoc", 34, 28], ["thoc", 14, 4], ["thoc", 9, 27],
		["giun", 12, 19], ["giun", 21, 23], ["giun", 33, 31], ["giun", 5, 34],
	],
	"patrol": [
		["Stop_NhaPhuOng", 4, 10], ["P", 4, 14], ["P", 12, 14], ["P", 17, 13], ["Stop_Cho", 17, 9], ["P", 17, 13],
		["P", 24, 14], ["P", 28, 14], ["P", 28, 20.5], ["Stop_AoSen", 28, 27], ["P", 28, 31], ["P", 22, 31],
		["P", 17, 31], ["P", 17, 25], ["Stop_CauGiua", 17, 20.5], ["P", 17, 15], ["P", 12, 14], ["P", 7, 14],
		["P", 7, 20.5], ["Stop_XomTay", 7, 27], ["P", 7, 20.5], ["P", 7, 14], ["P", 4, 14],
	],
	"guard": [],
	"villager": [Vector2(15.5, 12.5), Vector2(21, 13), Vector2(17, 31), Vector2(7, 26), Vector2(28, 26)],
	"npcs": [["co_xoi", 11.4, 12.4], ["ong_nhieu", 22.4, 12.4]],
	"secrets": [["ca_chep", 3.5, 1.4], ["cua_dong", 12.4, 34.4], ["chim_se", 29.6, 12.6]],
	"player_start": Vector2(17, 34.5), "quan_start": Vector2(4, 10),
}

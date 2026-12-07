extends RefCounted
## Màn 1 — Làng quê. Toạ độ lưới (x xuống-phải, y xuống-trái trên màn hình).

const DATA := {
	"size": Vector2i(44, 44), "seed": 2026,
	"rivers": [[Vector2(33, -4), Vector2(32, 3), Vector2(29.5, 8), Vector2(29.5, 13), Vector2(27.5, 18),
		Vector2(26.5, 23), Vector2(27.5, 29), Vector2(25.5, 35), Vector2(25, 41), Vector2(24, 48)]],
	"roads": [
		[Vector2(5, 8.5), Vector2(6, 12), Vector2(10, 14), Vector2(16, 14), Vector2(22, 13.2), Vector2(29, 13.4), Vector2(34, 13), Vector2(41, 12.5), Vector2(44, 12.5)],
		[Vector2(16, 14), Vector2(15.4, 19), Vector2(14.4, 24), Vector2(14.4, 30), Vector2(16, 35), Vector2(21, 37.2), Vector2(30, 37), Vector2(35, 35), Vector2(38, 31)],
		[Vector2(3, 22.5), Vector2(7, 21), Vector2(11, 19.4), Vector2(15.4, 19)],
		[Vector2(34, 13), Vector2(36, 10), Vector2(36.6, 6.5)],
		[Vector2(34, 13), Vector2(35, 19), Vector2(37, 25), Vector2(38, 31), Vector2(38.5, 44)],
		[Vector2(14.4, 26.5), Vector2(19.2, 27)],
		[Vector2(10, 38.3), Vector2(13, 36.2), Vector2(16, 35)],
	],
	"plazas": [],
	"ponds": [[Vector2(20.5, 27.5), 3.4], [Vector2(22.5, 25), 2.4], [Vector2(39.5, 9.5), 1.7]],
	"fields": [Rect2i(2, 29, 10, 13), Rect2i(38, 14, 6, 12), Rect2i(16, 3, 6, 7), Rect2i(29, 40, 8, 4)],
	"buildings": [
		["mansion", 2, 2], ["dinh", 1, 17], ["pagoda", 35, 1], ["bakery", 18, 19], ["stall", 17, 16],
		["banyan", 9, 15], ["house", 8, 36], ["house", 32, 17], ["house", 31, 20], ["house", 39, 27],
		["forge", 12, 9], ["kiln", 23, 9], ["loom", 21, 15],
	],
	"singles": [
		["well", 33, 23], ["gate", 43, 11],
		["blossom", 8, 8], ["blossom", 34, 6], ["blossom", 19, 24], ["blossom", 6, 15],
		["willow", 17, 30], ["willow", 24, 21], ["willow", 22, 32], ["willow", 30, 26], ["willow", 31, 9],
		["willow", 38, 11], ["banana", 30, 18], ["banana", 33, 15], ["banana", 7, 35], ["banana", 41, 29],
		["banana", 20, 18], ["rock", 30, 29], ["rock", 26, 15], ["rock", 23, 36], ["rock", 31, 11],
	],
	"hides": [
		Vector2(8, 11), Vector2(8.6, 11.8), Vector2(12.5, 16.2), Vector2(13, 22), Vector2(12.8, 22.8),
		Vector2(17.6, 12), Vector2(18.3, 11.6), Vector2(25.5, 12), Vector2(31, 14.8), Vector2(36.3, 15),
		Vector2(36.8, 15.8), Vector2(12.4, 31), Vector2(12.6, 31.8), Vector2(18.5, 38.8), Vector2(27.6, 38.6),
		Vector2(33.5, 33.5), Vector2(36.6, 22), Vector2(9, 23), Vector2(16.6, 25), Vector2(37.4, 8.0),
	],
	"groves": [
		[Vector2(13, 4), 7, 3.0], [Vector2(25, 3), 6, 3.0], [Vector2(2, 12), 5, 2.0], [Vector2(42, 3), 5, 2.5],
		[Vector2(20, 42), 6, 2.5], [Vector2(41, 39), 6, 3.0], [Vector2(3, 43), 4, 2.0], [Vector2(33, 28), 3, 1.5],
		[Vector2(10, 26), 3, 1.2], [Vector2(24, 18), 3, 1.5], [Vector2(41, 21), 4, 1.8],
	],
	"water_decor": [Vector2(21, 29), Vector2(23.5, 26.5), Vector2(19.5, 25.5), Vector2(27, 33)],
	"field_decor": [Vector2(4, 35), Vector2(8, 30), Vector2(41, 16), Vector2(42, 23)],
	"spots": [
		["tre", 19, 11], ["tre", 11, 32], ["tre", 35, 16], ["tre", 23, 40],
		["day_may", 5, 14], ["day_may", 21, 22], ["day_may", 32, 25], ["day_may", 16, 40],
		["thoc", 5, 31], ["thoc", 9, 34], ["thoc", 40, 18], ["thoc", 18, 6],
		["giun", 18, 25], ["giun", 25, 32], ["giun", 30, 23], ["giun", 7, 24],
	],
	"patrol": [
		["Stop_DinhQuan", 5, 9.5], ["P", 6, 12], ["P", 10, 14], ["P", 13.5, 17], ["P", 11, 19.4], ["Stop_Dinh", 4, 22.3],
		["P", 11, 19.4], ["P", 15.4, 19], ["Stop_Cho", 15.2, 21.5], ["P", 14.4, 24], ["Stop_BenAo", 18, 27],
		["P", 14.4, 30], ["P", 16, 35], ["P", 21, 37.2], ["Stop_CauNam", 25.5, 37.1], ["P", 30, 37], ["P", 35, 35],
		["P", 38, 31], ["P", 37, 25], ["Stop_Gieng", 35, 21], ["P", 34, 13], ["P", 36, 10], ["Stop_Chua", 36.6, 7],
		["P", 36, 10], ["P", 34, 13], ["Stop_CauBac", 29, 13.4], ["P", 22, 13.2], ["P", 16, 14], ["P", 10, 14], ["P", 6, 12],
	],
	"guard": [],
	"villager": [Vector2(16.5, 18.6), Vector2(18, 27), Vector2(14.4, 30), Vector2(11, 20.5), Vector2(22, 13.2)],
	"npcs": [["ba_tu", 20.5, 23], ["ba_hai", 13.2, 27.5]],
	"secrets": [["chim_cut", 1, 5], ["ca_chep_vang", 12.5, 31.4], ["ca_chep_vang", 40, 1.5]],
	"player_start": Vector2(11, 38.5), "quan_start": Vector2(5, 9.5),
}

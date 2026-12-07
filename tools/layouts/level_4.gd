extends RefCounted
## Màn 4 — Kinh thành: điện Chúa phía bắc, chùa trên gò phía đông, hồ lớn phía tây, ao sen, bếp ngự phía nam.

const DATA := {
	"size": Vector2i(38, 38), "seed": 1789,
	"rivers": [],
	"roads": [
		[Vector2(19, 8.5), Vector2(19, 39)],
		[Vector2(-1, 18), Vector2(39, 18)],
		[Vector2(25, 11), Vector2(30, 9), Vector2(32.5, 7.5)],
		[Vector2(5.5, 10.5), Vector2(8, 12), Vector2(13, 11)],
		[Vector2(28, 18), Vector2(28, 21.4)],
		[Vector2(9, 34), Vector2(28.5, 34)],
		[Vector2(9, 34), Vector2(4, 30), Vector2(3, 26)],
	],
	"plazas": [Rect2i(13, 9, 13, 5)],
	"ponds": [[Vector2(9, 22.5), 4.0], [Vector2(12, 27), 2.4], [Vector2(28, 24.5), 3.0], [Vector2(33, 1.2), 1.4]],
	"fields": [Rect2i(31, 30, 7, 7)],
	"buildings": [
		["mansion", 16, 2], ["pagoda", 31, 3], ["dinh", 4, 6], ["bakery", 27, 30], ["banyan", 10, 13],
		["house", 3, 31], ["loom", 23, 31], ["kiln", 31, 12], ["stall", 9, 30],
	],
	"singles": [
		["well", 24, 20], ["gate", 18, 37], ["gate", 20, 37],
		["blossom", 17.4, 15], ["blossom", 20.6, 15], ["blossom", 17.4, 23], ["blossom", 20.6, 23],
		["blossom", 17.4, 28], ["blossom", 20.6, 28], ["blossom", 29, 6.4], ["blossom", 13, 6],
		["willow", 14, 20.6], ["willow", 4.6, 16.6], ["willow", 15.4, 28.4], ["willow", 24.4, 25], ["willow", 32, 22],
		["rock", 6.6, 28.2], ["rock", 35, 14], ["banana", 34, 27], ["banana", 6, 33],
	],
	"hides": [
		Vector2(14, 16), Vector2(24, 16), Vector2(16, 21), Vector2(22, 21), Vector2(6, 14), Vector2(33, 15.6),
		Vector2(12.6, 31.4), Vector2(25.4, 27.6), Vector2(31.4, 27.6), Vector2(16.4, 32.4), Vector2(21.6, 32.4),
		Vector2(35, 21.6), Vector2(2.6, 23.6), Vector2(14.6, 5), Vector2(23.4, 5),
	],
	"groves": [[Vector2(3, 3), 5, 2.5], [Vector2(36, 36), 3, 1.5], [Vector2(2, 36), 3, 1.5], [Vector2(36, 9), 3, 1.5],
		[Vector2(26, 2), 3, 1.5], [Vector2(9, 37), 3, 1.2]],
	"water_decor": [Vector2(8, 24), Vector2(11, 21), Vector2(29, 25.5)],
	"field_decor": [Vector2(33, 33), Vector2(36, 31)],
	"spots": [
		["tre", 2, 13], ["tre", 35, 29], ["tre", 12, 35.6], ["tre", 29, 14.6],
		["day_may", 8, 15.6], ["day_may", 25, 29], ["day_may", 24, 36], ["day_may", 35, 24],
		["thoc", 33, 32], ["thoc", 35, 35], ["thoc", 2.6, 20.6], ["thoc", 23, 22.4],
		["giun", 14.6, 23.6], ["giun", 6, 27.6], ["giun", 31.4, 20.6], ["giun", 22, 36.4],
	],
	"patrol": [
		["Stop_DienChua", 19, 9.5], ["P", 19, 13], ["P", 19, 18], ["Stop_HoTay", 13.4, 18], ["P", 19, 18],
		["P", 28, 18], ["Stop_AoSen", 28, 20.8], ["P", 28, 18], ["P", 19, 18], ["P", 19, 26], ["P", 19, 34],
		["Stop_BepNgu", 28, 33.8], ["P", 19, 34], ["Stop_TayNam", 9, 34], ["P", 19, 34], ["P", 19, 18],
		["P", 22, 12], ["P", 30, 9], ["Stop_Chua", 32.5, 7.8], ["P", 30, 9], ["P", 22, 12], ["P", 19, 13],
	],
	"guard": [["Stop_G1", 13, 13.4], ["P", 13, 9.4], ["P", 19, 9.2], ["P", 25, 9.4], ["Stop_G2", 25, 13.4], ["P", 19, 13.6]],
	"villager": [],
	"npcs": [["thi_nu", 24.6, 22.8], ["ong_bep", 25.8, 33.2]],
	"secrets": [["ca_chep_vang", 30.4, 1.8], ["cua_dong", 6.4, 30], ["chim_se", 14.6, 5]],
	"player_start": Vector2(19, 36.4), "quan_start": Vector2(19, 9.5), "guard_start": Vector2(13, 13.4),
}

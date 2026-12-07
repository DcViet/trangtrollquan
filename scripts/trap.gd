class_name Trap
extends Node2D
## Bẫy đã đặt trên bản đồ. Chỉ Quỳnh thấy dấu hiệu; quan nhìn thấy lúc đặt thì bẫy bị lộ.
## Riêng "Mầm đá" là nồi ninh đá đỏ lửa, ai cũng thấy — vì đó là lời mời quan tới ăn.

const DEFS := {
	"trip": {"name": "Dây vấp", "icon": "items/item_item_day_may.png", "cost": {"day_may": 1, "tre": 1}, "rage": 14,
		"desc": "Quan vấp ngã. Đặt sát mép nước: ngã tõm xuống ao!"},
	"worm": {"name": "Ổ giun", "icon": "items/item_item_giun.png", "cost": {"giun": 2}, "rage": 10,
		"desc": "Giun bò vào áo, quan nhảy loạn vì ngứa."},
	"crab": {"name": "Lờ cua", "icon": "items/item_item_lo_cua.png", "cost": {"tre": 2, "giun": 1}, "rage": 13,
		"desc": "Cua kẹp chân, quan nhảy lò cò — có thể dẫm tiếp bẫy khác."},
	"bird": {"name": "Bẫy chim", "icon": "items/item_item_bay_chim.png", "cost": {"tre": 1, "thoc": 1}, "rage": 11,
		"desc": "Bầy chim bay ra, quan chạy tán loạn."},
	"lure": {"name": "Mồi thơm", "icon": "items/item_item_moi_thom.png", "cost": {"thoc": 2}, "rage": 0,
		"desc": "Dụ quan rời đường tuần tra tới chỗ mồi (trong 9 ô)."},
	"feast": {"name": "Mầm đá", "icon": "bo_sung/decor/decor_rock.png", "cost": {"tre": 2, "thoc": 1}, "rage": 0,
		"desc": "Mời quan ăn mầm đá: quan bỏ tuần tra tới chờ, đói sốt ruột đi vòng quanh nồi — gài bẫy cách nồi một bước!"},
}
const ORDER := ["trip", "worm", "crab", "bird", "lure", "feast"]

var kind := ""
var at := Vector2.ZERO          # vị trí chân bẫy trên mặt đất
var armed := true
var spotted := false
var t := 0.0
var icon: Sprite2D
var marker: Sprite2D
var steam: Texture2D


func setup(k: String, pos: Vector2, was_spotted: bool) -> void:
	kind = k
	at = pos
	spotted = was_spotted
	position = pos - Vector2(0, 6)
	icon = Sprite2D.new()
	icon.texture = load("res://assets/" + DEFS[k]["icon"])
	icon.scale = Vector2(0.3, 0.3)
	icon.position = Vector2(0, -8)
	icon.modulate = Color(1, 1, 1, 0.9 if k == "lure" else 0.75)
	add_child(icon)
	marker = Sprite2D.new()
	marker.texture = load("res://assets/fx/fx_marker_trap_ready.png")
	marker.scale = Vector2(0.45, 0.45)
	marker.position = Vector2(0, -36)
	if spotted:
		marker.modulate = Color(1, 0.35, 0.3)
	add_child(marker)
	if k == "feast":
		# nồi ninh đá vẽ tay: không dùng icon/dấu bẫy
		icon.visible = false
		marker.visible = false
		position = pos + Vector2(0, 4)
		steam = load("res://assets/fx/fx_fog_puff.png")


func _process(delta: float) -> void:
	t += delta
	if marker:
		marker.position.y = -36 + sin(t * 3) * 3
	if kind == "feast":
		queue_redraw()


func _draw() -> void:
	if kind != "feast" or not armed:
		return
	# bóng + ba ông đầu rau
	draw_set_transform(Vector2(0, -4), 0, Vector2(1, 0.45))
	draw_circle(Vector2(2, 2), 26, Color(0.05, 0.08, 0.02, 0.25))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	for s in [Vector2(-14, -4), Vector2(14, -4), Vector2(0, 4)]:
		draw_set_transform(s, 0, Vector2(1, 0.7))
		draw_circle(Vector2.ZERO, 6, Color(0.45, 0.42, 0.38))
		draw_circle(Vector2(-1, -1), 4, Color(0.6, 0.57, 0.52))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# lửa bập bùng
	for i in 4:
		var x := -9.0 + i * 6.0
		var h := 9.0 + sin(t * 14 + i * 1.7) * 4.0
		draw_colored_polygon(PackedVector2Array([Vector2(x - 4, -4), Vector2(x + 4, -4), Vector2(x + sin(t * 9 + i) * 2, -4 - h)]),
			Color(1, 0.55 + 0.2 * sin(t * 11 + i), 0.1, 0.9))
	# nồi đất
	draw_set_transform(Vector2(0, -18), 0, Vector2(1, 0.8))
	draw_circle(Vector2.ZERO, 15, Color(0.42, 0.24, 0.12))
	draw_circle(Vector2(-4, -4), 8, Color(0.55, 0.33, 0.17))
	draw_set_transform(Vector2(0, -29), 0, Vector2(1, 0.35))
	draw_circle(Vector2.ZERO, 12, Color(0.2, 0.11, 0.05))
	draw_circle(Vector2.ZERO, 9, Color(0.5, 0.48, 0.45))      # đá trong nồi
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# hơi nước bốc lên
	for i in 3:
		var ph := fmod(t * 0.35 + i / 3.0, 1.0)
		var sz := Vector2(256, 96) * (0.1 + ph * 0.16)
		var c := Vector2(sin(t + i * 2.0) * 6.0, -36.0 - ph * 46.0)
		draw_texture_rect(steam, Rect2(c - sz * 0.5, sz), false, Color(1, 1, 1, (1.0 - ph) * 0.55))


func consume() -> void:
	armed = false
	queue_redraw()
	var puff := Sprite2D.new()
	puff.texture = load("res://assets/fx/fx_fog_puff.png")
	puff.scale = Vector2(0.3, 0.3)
	puff.position = Vector2(0, -20)
	add_child(puff)
	icon.visible = false
	marker.visible = false
	var tw := create_tween().set_parallel()
	tw.tween_property(puff, "scale", Vector2(0.7, 0.7), 0.6)
	tw.tween_property(puff, "modulate:a", 0.0, 0.6)
	tw.chain().tween_callback(queue_free)

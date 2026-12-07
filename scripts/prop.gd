@tool
class_name Prop
extends Node2D
## Vật thể đặt trên bản đồ (nhà, cây, bụi tre, đá...). Kéo thả trong editor,
## chọn "kind" ở Inspector là ảnh, va chạm và bóng tự dựng.
##
## Gốc toạ độ của Prop = điểm "chân": tâm nền với công trình, gốc cây với cây.
## Thứ tự vẽ trước/sau (y-sort) tính theo điểm này.

const HW := 33.0
const HH := 17.0
const A := "res://assets/"

## size = cạnh nền vuông (ô). col = va chạm: "diamond" theo nền, [rx, ry] elip quanh gốc, hoặc không có.
## hide = Quỳnh nấp vào được. shadow = bán kính bóng.
const KINDS := {
	"mansion": {"tex": "buildings/building_mansion.png", "size": 6, "col": "diamond"},
	"dinh": {"tex": "buildings/building_communal_house.png", "size": 4, "col": "diamond"},
	"pagoda": {"tex": "bo_sung/buildings/building_pagoda.png", "size": 4, "col": "diamond", "scale": 0.9},
	"bakery": {"tex": "buildings/building_bakery.png", "size": 3, "col": "diamond"},
	"stall": {"tex": "buildings/building_stall.png", "size": 2, "col": "diamond", "scale": 0.92},
	"banyan": {"tex": "buildings/building_banyan.png", "size": 3, "col": "diamond"},
	"house": {"tex": "bo_sung/buildings/building_house_thatch.png", "size": 2, "col": "diamond", "scale": 0.92},
	"forge": {"tex": "bo_sung/buildings/building_forge.png", "size": 2, "col": "diamond", "scale": 0.9},
	"kiln": {"tex": "bo_sung/buildings/building_kiln.png", "size": 2, "col": "diamond"},
	"loom": {"tex": "bo_sung/buildings/building_loom.png", "size": 2, "col": "diamond", "scale": 0.9},
	"well": {"tex": "bo_sung/buildings/building_well.png", "size": 1, "col": [20, 11], "scale": 0.8, "shadow": 26},
	"gate": {"tex": "bo_sung/buildings/gate_village.png", "size": 1, "col": [22, 10], "scale": 0.85, "shadow": 26},
	"stall_dock": {"tex": "buildings/building_dock.png", "size": 1, "col": null, "flat": true},
	"tree": {"tex": "decor/decor_tree.png", "size": 1, "col": [11, 6], "shadow": 24},
	"willow": {"tex": "bo_sung/decor/decor_willow.png", "size": 1, "col": [13, 7], "scale": 0.85, "shadow": 38},
	"banana": {"tex": "bo_sung/decor/decor_banana.png", "size": 1, "col": [10, 5], "shadow": 26},
	"blossom": {"tex": "bo_sung/decor/decor_blossom.png", "size": 1, "col": [11, 6], "scale": 0.85, "shadow": 34},
	"rock": {"tex": "bo_sung/decor/decor_rock.png", "size": 1, "col": [22, 11], "scale": 0.8, "shadow": 0},
	"bamboo": {"tex": "decor/decor_bamboo4.png", "size": 1, "col": null, "hide": true, "shadow": 22},
	"bamboo2": {"tex": "decor/decor_bamboo5.png", "size": 1, "col": null, "hide": true, "shadow": 22},
	"fishtrap": {"tex": "spots/spot_trap_water.png", "size": 1, "col": null, "flat": true},
	"fieldtrap": {"tex": "spots/spot_trap_field.png", "size": 1, "col": null, "flat": true},
}

@export var kind := "tree":
	set(v):
		kind = v
		_rebuild()
@export var flip := false:
	set(v):
		flip = v
		_rebuild()
@export_range(0.5, 1.6) var scale_mul := 1.0:
	set(v):
		scale_mul = v
		_rebuild()

var sprite: Sprite2D
var hide_spot := false
var _shadow_r := 0.0
var _size := 1


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_inside_tree() or not KINDS.has(kind):
		return
	for c in get_children():
		remove_child(c)
		c.queue_free()
	var k: Dictionary = KINDS[kind]
	_size = k["size"]
	hide_spot = k.get("hide", false)
	var sc: float = k.get("scale", 1.0) * scale_mul
	var tex: Texture2D = load(A + k["tex"])
	sprite = Sprite2D.new()
	sprite.texture = tex
	sprite.centered = false
	sprite.offset = Vector2(-tex.get_width() * 0.5, -tex.get_height())
	sprite.scale = Vector2(sc, sc)
	sprite.flip_h = flip
	if _size > 1:
		sprite.position = Vector2(0, _size * HH)          # đáy hình thoi nền
	elif k.get("flat", false):
		sprite.position = Vector2(0, tex.get_height() * sc * 0.45)
	else:
		sprite.position = Vector2(0, 4)
	add_child(sprite)
	_shadow_r = k.get("shadow", 0) * scale_mul
	var col = k["col"]
	if col != null:
		var body := StaticBody2D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var poly := CollisionPolygon2D.new()
		if col is String:
			var s := _size * 0.92
			poly.polygon = PackedVector2Array([Vector2(0, -s * HH), Vector2(s * HW, 0), Vector2(0, s * HH), Vector2(-s * HW, 0)])
		else:
			poly.polygon = ellipse(col[0] * scale_mul, col[1] * scale_mul, 10)
		body.add_child(poly)
		add_child(body)
	if hide_spot:
		add_to_group("hide_spot")
	add_to_group("nav_source")
	queue_redraw()


static func ellipse(rx: float, ry: float, n: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := TAU * i / n
		pts.append(Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func _draw() -> void:
	# Bóng đổ mềm (nắng chiếu từ trên-trái) giúp vật thể "đứng" trên mặt đất
	if _size > 1:
		var s := _size * 1.02
		var o := Vector2(10, 4)
		draw_colored_polygon(PackedVector2Array([o + Vector2(0, -s * HH), o + Vector2(s * HW, 0),
			o + Vector2(0, s * HH), o + Vector2(-s * HW, 0)]), Color(0.05, 0.08, 0.02, 0.22))
	elif _shadow_r > 0:
		for i in 3:
			var r := _shadow_r * (1.0 - i * 0.22)
			draw_colored_polygon(Transform2D(0, Vector2(8, 3)) * ellipse(r, r * 0.42, 18),
				Color(0.05, 0.08, 0.02, 0.1))

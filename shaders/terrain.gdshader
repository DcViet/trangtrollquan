shader_type canvas_item;
// Vẽ mặt đất cả làng trong một lần: đọc "bản đồ trộn" (mỗi ô một điểm ảnh:
// R = đường, G = nước, B = ruộng, A = cầu), lọc tuyến tính + nhiễu để mép
// cỏ/đường/nước loang tự nhiên thay vì răng cưa theo ô. Ảnh ô gốc 66×34 được
// lấy mẫu theo toạ độ lưới nên giữ nguyên nét vẽ của bộ asset.

uniform sampler2D splat : filter_linear, repeat_disable;
uniform sampler2D splat_n : filter_nearest, repeat_disable;
uniform sampler2D noise : filter_linear, repeat_enable;
uniform sampler2D t_grass : filter_linear;
uniform sampler2D t_grass_flower : filter_linear;
uniform sampler2D t_grass_tuft : filter_linear;
uniform sampler2D t_path : filter_linear;
uniform sampler2D t_path_pebble : filter_linear;
uniform sampler2D t_water : filter_linear;
uniform sampler2D t_water_ripple : filter_linear;
uniform sampler2D t_bridge : filter_linear;
uniform sampler2D t_field : filter_linear;
uniform vec2 origin;
uniform vec2 ex;
uniform vec2 ey;
uniform vec2 map_pos;
uniform vec2 map_size;

varying vec2 world;

void vertex() {
	world = VERTEX;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

vec2 to_grid(vec2 p) {
	return inverse(mat2(ex, ey)) * (p - origin);
}

vec2 tile_uv(vec2 f) {
	return vec2(33.0 + (f.x - f.y) * 33.0, 17.0 + (f.x + f.y) * 17.0) / vec2(66.0, 34.0);
}

// Lấy mẫu ảnh ô hình thoi; lật ngẫu nhiên từng ô cho đỡ lặp lại
vec3 tile(sampler2D t, vec2 g) {
	vec2 c = floor(g + 0.5);
	vec2 f = (g - c) * 0.94;
	if (hash(c + 7.0) < 0.5) {
		f = f.yx;
	}
	return texture(t, tile_uv(f)).rgb;
}

void fragment() {
	vec2 g = to_grid(world);
	float n1 = texture(noise, g * 0.09).r;
	float n2 = texture(noise, g * 0.23 + 0.37).r;
	vec2 gw = g + (vec2(n1, n2) - 0.5) * 1.0;
	vec4 s = texture(splat, (gw - map_pos + 0.5) / map_size);
	vec2 c = floor(g + 0.5);
	float h = hash(c);

	// Cỏ: ba biến thể + loang màu theo vùng lớn
	vec3 grass = h < 0.07 ? tile(t_grass_flower, g) : (h < 0.2 ? tile(t_grass_tuft, g) : tile(t_grass, g));
	float big = texture(noise, g * 0.03 + 0.5).r;
	grass *= mix(vec3(0.88, 0.95, 0.82), vec3(1.1, 1.06, 0.94), big);
	vec3 col = grass;

	// Ruộng lúa: tông xanh non + bờ ruộng chia thửa (mỗi thửa ~3 ô, lệch nhẹ theo nhiễu)
	float wf = smoothstep(0.42, 0.6, s.b);
	vec3 field = tile(t_field, g) * vec3(1.08, 1.12, 0.78) + vec3(0.03, 0.04, -0.02);
	field *= mix(0.92, 1.06, texture(noise, g * 0.15).r);
	vec2 pg = (g + (vec2(n2, n1) - 0.5) * 0.5) / 3.0;
	vec2 pd = abs(fract(pg) - 0.5);
	float dike = smoothstep(0.43, 0.47, max(pd.x, pd.y));
	field = mix(field, vec3(0.55, 0.6, 0.32), dike * 0.85);
	col = mix(col, field, wf);

	// Đường đất: viền đất nén sẫm rồi tới mặt đường
	float wp = smoothstep(0.4, 0.58, s.r + (n2 - 0.5) * 0.12);
	col = mix(col, col * vec3(0.86, 0.82, 0.7), smoothstep(0.18, 0.42, s.r) * (1.0 - wp));
	vec3 path = h < 0.25 ? tile(t_path_pebble, g) : tile(t_path, g);
	col = mix(col, path, wp);

	// Nước: bờ đất ướt -> bọt sóng -> mặt nước chuyển động
	float w = s.g;
	col = mix(col, col * vec3(0.68, 0.64, 0.52), smoothstep(0.15, 0.46, w));
	vec2 flow = vec2(sin(TIME * 0.6 + g.y * 1.3), cos(TIME * 0.5 + g.x * 1.1)) * 0.05;
	vec3 water = mix(tile(t_water, g + flow), tile(t_water_ripple, g - flow),
		0.5 + 0.5 * sin(TIME * 0.8 + h * 6.28));
	water *= mix(vec3(1.05, 1.05, 1.0), vec3(0.78, 0.88, 0.95), smoothstep(0.6, 1.0, w));
	// bóng cầu đổ xuống mặt nước
	vec2 cb = floor(g - vec2(0.28) + 0.5);
	if (texture(splat_n, (cb - map_pos + 0.5) / map_size).a > 0.5) {
		water *= 0.62;
	}
	float ww = smoothstep(0.46, 0.54, w);
	float foam = smoothstep(0.43, 0.5, w) * (1.0 - smoothstep(0.5, 0.63, w));
	foam *= 0.55 + 0.45 * sin(TIME * 2.0 + (g.x + g.y) * 3.0);
	col = mix(col, water, ww);
	col = mix(col, vec3(0.95, 0.97, 0.9), foam * 0.45);

	// Cầu gỗ: không hoà trộn, lấy đúng ô
	vec4 sn = texture(splat_n, (c - map_pos + 0.5) / map_size);
	if (sn.a > 0.5) {
		vec4 b = texture(t_bridge, tile_uv((g - c) * 0.98));
		col = mix(col, b.rgb, b.a);
	}

	// Bóng mây trôi chậm + tông ấm
	float cloud = texture(noise, g * 0.022 + vec2(TIME * 0.006, TIME * 0.004)).r;
	col *= 1.0 - 0.15 * smoothstep(0.56, 0.72, cloud);
	col *= vec3(1.02, 1.0, 0.94);
	COLOR = vec4(col, 1.0);
}

shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform float hp_ratio : hint_range(0.0, 1.0) = 1.0;
uniform float trail_ratio : hint_range(0.0, 1.0) = 1.0;
uniform float hit_flash : hint_range(0.0, 1.0) = 0.0;
uniform float bar_alpha : hint_range(0.0, 1.0) = 1.0;

void vertex() {
	// Billboard penuh menghadap kamera sambil menjaga skala lokal QuadMesh!
	vec3 sx = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0] * sx.x,
		INV_VIEW_MATRIX[1] * sx.y,
		INV_VIEW_MATRIX[2] * sx.z,
		MODEL_MATRIX[3]
	);
}

void fragment() {
	vec2 uv = UV;
	// Bingkai luar gelap (#1D1410) + lis emas tipis (#8F7246) khas HUD Husada Girah!
	float bx = 0.032;
	float by = 0.16;
	float gx = 0.052;
	float gy = 0.24;

	vec3 col = vec3(0.11, 0.08, 0.06);
	if (uv.x > bx && uv.x < 1.0 - bx && uv.y > by && uv.y < 1.0 - by) {
		col = vec3(0.56, 0.44, 0.27); // lis emas tipis
		if (uv.x > gx && uv.x < 1.0 - gx && uv.y > gy && uv.y < 1.0 - gy) {
			float t = (uv.x - gx) / (1.0 - 2.0 * gx);
			float vy = (uv.y - gy) / (1.0 - 2.0 * gy);
			// Latar kosong merah tua gelap
			col = vec3(0.20, 0.07, 0.07);
			// Jejak kerusakan emas-kuning lembut (delay trail ala action-RPG!)
			if (t <= trail_ratio) {
				col = vec3(0.95, 0.76, 0.26);
			}
			// Isi HP aktif merah menyala + sorot bevel halus di atas
			if (t <= hp_ratio) {
				vec3 fill_c = mix(vec3(0.84, 0.16, 0.14), vec3(0.96, 0.30, 0.22), smoothstep(0.6, 0.1, vy));
				col = mix(fill_c, vec3(1.0, 0.96, 0.86), hit_flash * 0.85);
			}
		}
	}
	ALBEDO = col;
	ALPHA = bar_alpha;
}

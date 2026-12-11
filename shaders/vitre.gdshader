shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never;

uniform sampler2D bruit : hint_default_white, filter_linear_mipmap, repeat_enable;

float h(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV * vec2(14.0, 12.0);
	uv.y -= TIME * 0.05;
	vec2 id = floor(uv);
	vec2 f = fract(uv) - 0.5;
	float r = h(id);
	float goutte = smoothstep(0.12, 0.05, length(f * vec2(1.0, 0.7) + vec2(r - 0.5, 0.0) * 0.4)) * step(0.55, r);
	// gouttes qui glissent, chacune dans sa colonne, en laissant une traînée
	float colonnes = 11.0;
	float c = floor(UV.x * colonnes);
	float r2 = h(vec2(c, 3.7));
	float y = fract(UV.y * 1.3 - TIME * (0.035 + r2 * 0.05) + r2 * 7.0);
	float x = fract(UV.x * colonnes) - 0.5 + sin(UV.y * 23.0 + r2 * 6.3) * 0.07;
	float tete = smoothstep(0.09, 0.035, length(vec2(x, (y - 0.82) * 2.2)));
	float trainee = smoothstep(0.045, 0.0, abs(x)) * smoothstep(0.3, 0.8, y) * step(y, 0.82) * 0.55;
	float glisse = (tete + trainee) * step(0.45, r2);
	float sale = texture(bruit, UV * 1.7).r;
	ALBEDO = vec3(0.55, 0.62, 0.68);
	ALPHA = 0.10 + goutte * 0.35 + glisse * 0.45 + sale * 0.12;
	ROUGHNESS = 0.05;
	SPECULAR = 0.8;
}

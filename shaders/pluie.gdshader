shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec3 ciel_haut : source_color = vec3(0.03, 0.06, 0.10);
uniform vec3 ciel_bas : source_color = vec3(0.10, 0.15, 0.22);
uniform vec3 batiment : source_color = vec3(0.025, 0.03, 0.04);
uniform vec3 fenetre_allumee : source_color = vec3(0.85, 0.62, 0.32);
// Éclair (0 = rien, 1 = flash) : le ciel s'illumine derrière les bâtiments.
uniform float eclair = 0.0;

float h(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;
	uv.y = 1.0 - uv.y;
	vec3 col = mix(ciel_bas, ciel_haut, uv.y);
	col += vec3(0.30, 0.35, 0.46) * eclair * (0.35 + 0.65 * uv.y);
	// silhouettes de bâtiments
	float bx = floor(uv.x * 7.0);
	float bh = 0.25 + h(vec2(bx, 3.0)) * 0.35;
	if (uv.y < bh) {
		col = batiment + vec3(0.02, 0.025, 0.035) * eclair;
		vec2 w = vec2(uv.x * 42.0, uv.y * 30.0);
		vec2 wi = floor(w);
		vec2 wf = fract(w);
		if (wf.x > 0.3 && wf.x < 0.7 && wf.y > 0.25 && wf.y < 0.75 && h(wi) > 0.93) {
			col = fenetre_allumee * 0.8;
		}
	}
	// traînées de pluie
	float t = TIME;
	for (int i = 0; i < 3; i++) {
		float fi = float(i);
		vec2 p = uv * vec2(90.0 + fi * 37.0, 3.0 + fi);
		p.y += t * (2.2 + fi * 0.7);
		p.x += p.y * 0.08;
		vec2 id = floor(p);
		vec2 fp = fract(p);
		float r = h(id + fi * 13.1);
		float trait = step(0.86, r) * smoothstep(0.0, 0.25, fp.y) * smoothstep(1.0, 0.6, fp.y) * smoothstep(0.08, 0.0, abs(fp.x - 0.5));
		col += vec3(0.25, 0.32, 0.40) * trait * (0.35 - fi * 0.08);
	}
	ALBEDO = col;
}

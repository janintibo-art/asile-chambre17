shader_type spatial;

uniform vec3 clair : source_color = vec3(0.69, 0.67, 0.59);
uniform vec3 sombre : source_color = vec3(0.24, 0.29, 0.27);
uniform vec3 joint : source_color = vec3(0.16, 0.15, 0.13);
uniform vec3 sale : source_color = vec3(0.20, 0.17, 0.13);
uniform sampler2D bruit : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float taille = 0.30;
uniform float humidite = 0.5;
// v55 (cour) : pavés rectangulaires (rapport longueur / largeur), rangs décalés, damier atténué.
// Valeurs par défaut : le carrelage d'avant, inchangé.
uniform float rapport = 1.0;
uniform float decalage = 0.0;
uniform float damier_force = 1.0;

varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 c = wp.xz / vec2(taille * rapport, taille);
	c.x += decalage * mod(floor(c.y), 2.0);
	vec2 cell = floor(c);
	vec2 f = fract(c);
	float damier = mod(cell.x + cell.y, 2.0) * damier_force;
	float n = texture(bruit, wp.xz * 0.35).r;
	float n2 = texture(bruit, wp.xz * 2.3 + vec2(0.31, 0.77)).r;
	float var_carreau = texture(bruit, cell * 0.137).r;
	vec3 col = mix(clair, sombre, damier) * (0.88 + 0.24 * var_carreau);
	float bord = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y));
	float j = 1.0 - smoothstep(0.012, 0.03, bord);
	col = mix(col, joint, j * 0.8);
	float g = clamp((n - 0.42) * 2.2, 0.0, 1.0);
	col = mix(col, sale, g * 0.55 + n2 * 0.1);
	ALBEDO = col * (0.9 + 0.2 * n2);
	float mouille = smoothstep(0.58, 0.68, n) * humidite;
	ROUGHNESS = mix(0.55 + n2 * 0.3, 0.08, mouille);
	SPECULAR = mix(0.45, 0.7, mouille);
}

shader_type spatial;
// Sols d'extérieur (v77) : terre, herbe, feuilles, ballast. Deux couleurs mêlées par un bruit large,
// une troisième en taches, un grain fin, et jusqu'à six tronçons de chemin de terre battue.
// Trois lectures de texture, plus une boucle courte : tenu pour le Quest.

uniform vec3 couleur_a : source_color = vec3(0.30, 0.33, 0.18);
uniform vec3 couleur_b : source_color = vec3(0.42, 0.40, 0.24);
uniform vec3 couleur_c : source_color = vec3(0.25, 0.20, 0.14);
uniform vec3 couleur_chemin : source_color = vec3(0.45, 0.37, 0.27);
uniform float taches = 0.5;
uniform float grain = 0.35;
uniform float echelle_grain = 1.4;
uniform float humidite = 0.0;
uniform sampler2D bruit : hint_default_white, filter_linear_mipmap, repeat_enable;
// x, z du début puis x, z de la fin.
uniform vec4 chemins[6];
uniform int nb_chemins = 0;
uniform float largeur = 0.85;

varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float large = texture(bruit, wp.xz * 0.045).r;
	float moyen = texture(bruit, wp.xz * 0.31 + vec2(0.37, 0.11)).r;
	float fin = texture(bruit, wp.xz * echelle_grain + vec2(0.71, 0.53)).r;
	vec3 col = mix(couleur_a, couleur_b, smoothstep(0.35, 0.65, large * 0.55 + moyen * 0.45));
	col = mix(col, couleur_c, smoothstep(0.52, 0.72, moyen) * taches);
	float d = 1000.0;
	for (int i = 0; i < nb_chemins; i++) {
		vec2 a = chemins[i].xy;
		vec2 ab = chemins[i].zw - a;
		float t = clamp(dot(wp.xz - a, ab) / max(dot(ab, ab), 0.001), 0.0, 1.0);
		d = min(d, distance(wp.xz, a + ab * t));
	}
	float c = 1.0 - smoothstep(largeur * 0.6, largeur * 1.25, d + (moyen - 0.5) * 1.1);
	col = mix(col, couleur_chemin, c * 0.9);
	ALBEDO = col * (1.0 - grain + 2.0 * grain * fin);
	ROUGHNESS = mix(0.95, 0.45, humidite * smoothstep(0.5, 0.65, large));
	SPECULAR = 0.25;
}

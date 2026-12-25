shader_type spatial;
render_mode cull_back;

// Revêtements de mur du centre de contrôle (v73) : chaque salle a le sien. Dessin dans l'espace du
// monde (faces le long de X ou de Z), relief par la normale, sans texture en plus.
// motif : 1 lames de bois, 2 mousse acoustique, 3 papier peint rayé, 4 panneaux de métal rivetés,
// 5 béton banché, 6 grands panneaux de bois encadrés, 7 peinture mate.

uniform int motif = 7;
uniform vec3 couleur : source_color = vec3(0.6);
uniform vec3 couleur_b : source_color = vec3(0.4);
uniform vec3 couleur_c : source_color = vec3(0.8, 0.7, 0.5);
uniform float pas = 0.12;
uniform float hauteur_bande = 0.0;
uniform vec3 couleur_bande : source_color = vec3(0.3);
uniform vec3 couleur_plinthe : source_color = vec3(0.1);
uniform float rugosite = 0.8;
uniform float metal = 0.0;
uniform float salete = 0.3;
uniform sampler2D bruit : hint_default_white, filter_linear_mipmap, repeat_enable;

varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float hash(float p) {
	return fract(sin(p * 127.1) * 43758.5453);
}

void fragment() {
	bool long_z = abs(wn.x) > abs(wn.z);
	float h = long_z ? wp.z : wp.x;
	vec2 q = vec2(h, wp.y);
	float n1 = texture(bruit, q * 0.35).r;
	float n2 = texture(bruit, q * 2.3 + vec2(0.3, 0.7)).r;
	vec3 col = couleur;
	vec2 relief = vec2(0.0);
	float rough = rugosite;
	float met = metal;
	bool bande = wp.y < hauteur_bande;
	if (bande) {
		col = couleur_bande;
		met = 0.0;
	} else if (motif == 1) {
		float x = h / pas;
		float f = fract(x);
		float t = hash(floor(x));
		float fil = texture(bruit, vec2(h * 9.0 + t * 7.0, wp.y * 0.35 + t)).r;
		col = mix(couleur, couleur_b, clamp(t * 0.55 + fil * 0.5, 0.0, 1.0));
		float creux = smoothstep(0.80, 0.86, f);
		col *= 1.0 - creux * 0.82;
		relief.x = (smoothstep(0.70, 0.80, f) - smoothstep(0.10, 0.0, f)) * 0.7 * (1.0 - creux);
	} else if (motif == 2) {
		// Pointes de mousse : quatre pentes par case.
		vec2 f = fract(q / pas) - 0.5;
		relief = abs(f.x) > abs(f.y) ? vec2(sign(f.x), 0.0) : vec2(0.0, sign(f.y));
		float d = max(abs(f.x), abs(f.y));
		col = mix(couleur, couleur_b, smoothstep(0.1, 0.5, d));
		// Une dalle sur deux tourne d'un ton, tous les six pas.
		vec2 g = floor(q / (pas * 6.0));
		col *= 0.88 + 0.16 * mod(g.x + g.y, 2.0);
	} else if (motif == 3) {
		float f = fract(h / pas);
		col = f < 0.34 ? couleur : (f < 0.5 ? couleur_b : (f < 0.6 ? couleur_c : (f < 0.76 ? couleur_b : couleur)));
	} else if (motif == 4) {
		vec2 t = vec2(pas, pas * 0.75);
		vec2 f = fract(q / t) * t;
		vec2 d = min(f, t - f);
		float joint = 1.0 - smoothstep(0.004, 0.009, min(d.x, d.y));
		vec2 cell = floor(q / t);
		col = mix(couleur, couleur_b, hash(cell.x * 3.7 + cell.y * 11.3) * 0.6);
		vec2 r = vec2(min(mod(f.x, 0.2), 0.2 - mod(f.x, 0.2)), d.y - 0.045);
		float rivet = 1.0 - smoothstep(0.007, 0.011, length(r));
		col = mix(col, couleur_c, rivet * 0.8);
		col *= 1.0 - joint * 0.7;
		rough += (n2 - 0.5) * 0.2;
	} else if (motif == 5) {
		vec2 t = vec2(pas, pas * 0.5);
		vec2 f = fract(q / t) * t;
		vec2 d = min(f, t - f);
		float joint = 1.0 - smoothstep(0.004, 0.010, min(d.x, d.y));
		vec2 trou = vec2(d.x - t.x * 0.2, d.y - t.y * 0.24);
		float rond = 1.0 - smoothstep(0.016, 0.021, length(trou));
		col = mix(couleur, couleur_b, clamp((n1 - 0.4) * 1.6, 0.0, 1.0));
		col *= (1.0 - joint * 0.4) * (1.0 - rond * 0.6);
	} else if (motif == 6) {
		vec2 t = vec2(pas, 1.0);
		vec2 f = vec2(fract(h / t.x) * t.x, wp.y);
		float dx = min(f.x, t.x - f.x);
		float fil = texture(bruit, vec2(h * 5.0, wp.y * 0.3 + floor(h / t.x) * 0.37)).r;
		col = mix(couleur, couleur_b, fil);
		float bas = 0.95;
		float dy = min(abs(wp.y - bas), abs(wp.y - 2.75));
		float cadre = min(dx, dy);
		col *= mix(0.62, 1.0, smoothstep(0.05, 0.065, cadre));
		float filet = 1.0 - smoothstep(0.004, 0.008, abs(cadre - 0.11));
		col = mix(col, couleur_c, filet * 0.7);
		relief.x = (smoothstep(0.075, 0.06, dx) - smoothstep(0.05, 0.04, dx)) * (f.x < t.x * 0.5 ? 1.0 : -1.0) * 0.6;
	}
	if (hauteur_bande > 0.0) {
		float filet = 1.0 - smoothstep(0.010, 0.014, abs(wp.y - hauteur_bande));
		col = mix(col, couleur_c, filet);
	}
	if (wp.y < 0.11) {
		col = couleur_plinthe;
		relief = vec2(0.0);
	}
	col *= 0.93 + 0.14 * n1;
	float pied = 1.0 - smoothstep(0.0, 0.7, wp.y);
	col *= 1.0 - salete * clamp(pied * 0.3 + (n1 - 0.55) * 0.8, 0.0, 0.5);
	ALBEDO = col * (0.95 + 0.1 * n2);
	ROUGHNESS = clamp(rough, 0.05, 1.0);
	METALLIC = met;
	SPECULAR = 0.4;
	if (abs(wn.y) < 0.5) {
		vec3 axe = long_z ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
		vec3 n = normalize(wn + (axe * relief.x + vec3(0.0, relief.y, 0.0)) * 0.7);
		NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	}
}

shader_type spatial;
render_mode cull_back;

// Mur de briques vieilli (v55, cour du chapitre 7) : appareil en panneresse dans l'espace du monde
// (faces le long de X ou de Z), teinte propre à chaque brique, joints creusés (relief par la
// normale), soubassement en béton, crasse au pied, coulures et mousse. Dessus des murs : béton.

uniform vec3 brique_a : source_color = vec3(0.50, 0.30, 0.22);
uniform vec3 brique_b : source_color = vec3(0.62, 0.40, 0.29);
uniform vec3 brique_c : source_color = vec3(0.40, 0.25, 0.20);
uniform vec3 joint : source_color = vec3(0.58, 0.56, 0.50);
uniform vec3 beton : source_color = vec3(0.52, 0.51, 0.48);
uniform vec3 sale : source_color = vec3(0.22, 0.19, 0.15);
uniform vec3 mousse : source_color = vec3(0.27, 0.32, 0.18);
uniform sampler2D bruit : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float longueur = 0.25;
uniform float rang = 0.075;
uniform float epaisseur_joint = 0.011;
uniform float hauteur_socle = 0.45;
uniform float salete = 0.7;
uniform float coulures = 0.8;

varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	float h = abs(wn.x) > abs(wn.z) ? wp.z : wp.x;
	float n1 = texture(bruit, vec2(h, wp.y) * 0.35).r;
	float n2 = texture(bruit, vec2(h, wp.y) * 2.1 + vec2(0.3, 0.7)).r;
	float n3 = texture(bruit, vec2(h, wp.y) * 7.3 + vec2(0.6, 0.1)).r;
	vec3 col;
	float rough = 0.92;
	vec2 relief = vec2(0.0);
	if (abs(wn.y) > 0.5) {
		col = beton * (0.85 + 0.25 * n2);
	} else if (wp.y < hauteur_socle) {
		col = beton * (0.8 + 0.3 * n2) * (0.9 + 0.1 * n3);
		float filet = 1.0 - smoothstep(0.0, 0.015, abs(wp.y - hauteur_socle + 0.01));
		col *= 1.0 - filet * 0.35;
	} else {
		float y = (wp.y - hauteur_socle) / rang;
		float r = floor(y);
		float x = h / longueur + mod(r, 2.0) * 0.5;
		float c = floor(x);
		vec2 f = vec2(fract(x) * longueur, fract(y) * rang);
		float tirage = hash(vec2(c, r));
		col = tirage < 0.45 ? mix(brique_a, brique_b, tirage / 0.45) : mix(brique_a, brique_c, (tirage - 0.45) / 0.55);
		col *= 0.85 + 0.3 * n3;
		// Brique cuite plus sombre sur une face rare.
		col *= hash(vec2(r, c) + 3.1) < 0.08 ? 0.7 : 1.0;
		float dx = min(f.x, longueur - f.x);
		float dy = min(f.y, rang - f.y);
		float d = min(dx, dy);
		float j = 1.0 - smoothstep(epaisseur_joint * 0.5, epaisseur_joint, d);
		col = mix(col, joint * (0.85 + 0.2 * n2), j);
		rough = mix(0.88, 0.97, j);
		// Relief : bord de brique qui descend vers le joint.
		float bord = 1.0 - smoothstep(epaisseur_joint, epaisseur_joint * 2.2, d);
		vec2 dir = dx < dy ? vec2(f.x < longueur * 0.5 ? -1.0 : 1.0, 0.0) : vec2(0.0, f.y < rang * 0.5 ? -1.0 : 1.0);
		relief = dir * bord * (1.0 - j) * 0.6;
		// De loin (v77), une brique tient dans moins d'un pixel : sa couleur moyenne remplace le dessin,
		// sinon les joints forment des vagues qui bougent avec la tête.
		float loin = smoothstep(rang * 0.2, rang * 0.5, max(fwidth(h), fwidth(wp.y)));
		col = mix(col, mix(brique_a, joint, 0.2) * (0.9 + 0.2 * n2), loin);
		relief *= 1.0 - loin;
	}
	// Crasse au pied, taches, coulures depuis le haut, mousse rare près du sol.
	float pied = 1.0 - smoothstep(0.0, 0.9, wp.y);
	col = mix(col, sale, clamp(pied * 0.55 * salete + (n1 - 0.55) * 0.5 * salete, 0.0, 0.7));
	float s = texture(bruit, vec2(h * 1.7, wp.y * 0.08)).r;
	float zone = smoothstep(0.5, 0.75, texture(bruit, vec2(h * 0.21 + 0.5, 0.31)).r);
	float coul = smoothstep(0.6, 0.85, s) * zone * coulures * smoothstep(0.5, 2.8, wp.y);
	col = mix(col, sale, coul * 0.45);
	float m = smoothstep(0.62, 0.78, n1 * 0.6 + n3 * 0.4) * (1.0 - smoothstep(0.2, 1.6, wp.y));
	col = mix(col, mousse, m * 0.7);
	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = 0.35;
	NORMAL_MAP = vec3(0.5 + relief.x * 0.5, 0.5 - relief.y * 0.5, 1.0);
}

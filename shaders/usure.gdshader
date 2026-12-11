shader_type spatial;
render_mode cull_back;

// Peinture ou surface usée : marbrure légère, écaillage rare à bords nets,
// coulures verticales, rouille, crasse vers le sol. Projection triplanaire.

uniform vec3 couleur : source_color = vec3(0.4, 0.46, 0.42);
uniform vec3 couleur_bande : source_color = vec3(0.3, 0.36, 0.32);
uniform float hauteur_bande = -1.0;
uniform vec3 couleur_sale : source_color = vec3(0.22, 0.19, 0.15);
uniform vec3 couleur_ecaille : source_color = vec3(0.70, 0.68, 0.60);
uniform vec3 couleur_rouille : source_color = vec3(0.46, 0.29, 0.21);
uniform sampler2D bruit : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float echelle = 1.2;
uniform vec3 etirement = vec3(1.0, 1.0, 1.0);
uniform float salete = 0.5;
uniform float ecaillage = 0.0;
uniform float seuil_ecaille = 0.66;
uniform float rouille = 0.0;
uniform float coulures = 0.0;
uniform float contraste = 0.22;
uniform float rugosite = 0.8;
uniform float metal = 0.0;
uniform float specularite = 0.5;
uniform bool espace_local = false;

varying vec3 p_tri;
varying vec3 n_tri;
varying float hauteur;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	hauteur = wp.y;
	if (espace_local) {
		p_tri = VERTEX;
		n_tri = NORMAL;
	} else {
		p_tri = wp;
		n_tri = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	}
}

float tri(vec3 p, vec3 n) {
	vec3 b = pow(abs(n), vec3(4.0)) + 0.001;
	b /= (b.x + b.y + b.z);
	return texture(bruit, p.zy).r * b.x + texture(bruit, p.xz).r * b.y + texture(bruit, p.xy).r * b.z;
}

void fragment() {
	vec3 p = p_tri * etirement;
	float n1 = tri(p * echelle, n_tri);
	float n2 = tri(p * echelle * 4.1 + vec3(0.37), n_tri);
	float n3 = tri(p * echelle * 11.3 + vec3(0.71), n_tri);
	vec3 base = couleur;
	if (hauteur_bande > 0.0) {
		float b = 1.0 - smoothstep(hauteur_bande - 0.003, hauteur_bande + 0.003, hauteur);
		base = mix(couleur, couleur_bande, b);
		float filet = 1.0 - smoothstep(0.0, 0.012, abs(hauteur - hauteur_bande - 0.006));
		base *= 1.0 - filet * 0.25;
	}
	// marbrure douce de la peinture
	base *= 0.93 + 0.14 * n1;
	// écaillage : plaques rares, bord légèrement sombre
	float masque = n1 * 0.55 + n2 * 0.30 + n3 * 0.15;
	float ecaille = smoothstep(seuil_ecaille, seuil_ecaille + 0.008, masque) * ecaillage;
	float bord = (smoothstep(seuil_ecaille - 0.02, seuil_ecaille, masque) - smoothstep(seuil_ecaille, seuil_ecaille + 0.008, masque)) * ecaillage;
	base = mix(base, couleur_ecaille, ecaille);
	base *= 1.0 - bord * 0.3;
	// rouille
	float r = smoothstep(0.64, 0.80, n2 * 0.6 + n3 * 0.4) * rouille;
	base = mix(base, couleur_rouille, r);
	// coulures verticales sur les faces verticales
	float vertical = clamp(1.0 - abs(n_tri.y) * 1.5, 0.0, 1.0);
	float horiz = abs(n_tri.x) > abs(n_tri.z) ? p_tri.z : p_tri.x;
	float s = texture(bruit, vec2(horiz * 1.9, p_tri.y * 0.12)).r;
	float zone = smoothstep(0.55, 0.75, texture(bruit, vec2(horiz * 0.23 + 0.5, 0.31)).r);
	float depuis_haut = smoothstep(0.9, 2.7, hauteur);
	float coulure = smoothstep(0.62, 0.82, s) * vertical * coulures * zone * (0.35 + 0.65 * depuis_haut) * (0.6 + 0.4 * n3);
	base = mix(base, couleur_sale, coulure * 0.4);
	// crasse : taches diffuses et pied des surfaces
	float bas = 1.0 - clamp(hauteur / 0.5, 0.0, 1.0);
	float g = clamp((n2 - 0.52) * 1.5 + bas * bas * 0.55, 0.0, 1.0) * salete;
	base = mix(base, couleur_sale, g * 0.6);
	ALBEDO = base * (1.0 - contraste * 0.5 + contraste * n3);
	ROUGHNESS = clamp(rugosite + (n2 - 0.5) * 0.3 + r * 0.3 + coulure * 0.1, 0.04, 1.0);
	METALLIC = metal * (1.0 - g * 0.5) * (1.0 - ecaille) * (1.0 - r);
	SPECULAR = specularite;
}

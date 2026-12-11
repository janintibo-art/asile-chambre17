shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, blend_mix;

uniform float opacite : hint_range(0.0, 1.0) = 1.0;
// Noir pour les fondus ; vert pour la nausée (voile des gags, v14).
uniform vec3 teinte : source_color = vec3(0.0);

void fragment() {
	ALBEDO = teinte;
	ALPHA = opacite;
}

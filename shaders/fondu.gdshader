shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, blend_mix;

uniform float opacite : hint_range(0.0, 1.0) = 1.0;

void fragment() {
	ALBEDO = vec3(0.0);
	ALPHA = opacite;
}

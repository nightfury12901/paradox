shader_type spatial;
render_mode cull_front, unshaded, shadows_disabled;
// The outer contour of characters and round objects.
#include "ink_common.gdshaderinc"
uniform sampler2D ink_noise : repeat_enable, filter_linear_mipmap;
uniform float width = 0.011;
varying vec3 world;
void vertex() {
	float dist = distance((MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz, CAMERA_POSITION_WORLD);
	float n = textureLod(ink_noise, UV * 0.9, 0.0).r;
	VERTEX += NORMAL * width * mix(0.5, 1.5, n) * clamp(dist * 0.24, 0.6, 4.0);
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float edge = wave_edge(world, ink_noise);
	if ((era_show > 0.5 && edge > 0.0) || (era_show < -0.5 && edge < 0.0)) {
		discard;
	}
	vec4 quill = mix(era_a_pen, era_b_pen, step(edge, 0.0));
	ALBEDO = mix(vec3(0.020, 0.016, 0.030), quill.rgb, quill.a);
	FOG = vec4(fog_colour(mix(era_a_fog, era_b_fog, step(edge, 0.0)), mix(era_a_glow.rgb, era_b_glow.rgb, step(edge, 0.0)), mix(era_a_high.rgb, era_b_high.rgb, step(edge, 0.0)), world, CAMERA_POSITION_WORLD), fog_amount(world, CAMERA_POSITION_WORLD));
}

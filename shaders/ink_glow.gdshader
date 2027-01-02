shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Windows, lanterns, clock faces: the only strong colour in the picture.
#include "ink_common.gdshaderinc"
uniform sampler2D ink_noise : repeat_enable, filter_linear_mipmap;
uniform float power = 1.5;
uniform vec4 own_colour : source_color = vec4(0.0);
instance uniform float flicker = 1.0;
varying vec3 world;
void vertex() { world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float edge = wave_edge(world, ink_noise);
	if ((era_show > 0.5 && edge > 0.0) || (era_show < -0.5 && edge < 0.0)) {
		discard;
	}
	vec3 glow = mix(era_a_glow.rgb, era_b_glow.rgb, step(edge, 0.0));
	glow = mix(glow, own_colour.rgb, own_colour.a);
	float n = texture(ink_noise, UV * 0.35).g;
	float ink = 1.0 - smoothstep(0.018, 0.045, UV2.x + (n - 0.5) * 0.02);
	vec3 c = glow * COLOR.r * power * flicker * mix(0.72, 1.18, n);
	ALBEDO = mix(c, vec3(0.02), ink);
	vec3 fogc = fog_colour(mix(era_a_fog, era_b_fog, step(edge, 0.0)), mix(era_a_glow.rgb, era_b_glow.rgb, step(edge, 0.0)), mix(era_a_high.rgb, era_b_high.rgb, step(edge, 0.0)), world, CAMERA_POSITION_WORLD);
	FOG = vec4(fogc, fog_amount(world, CAMERA_POSITION_WORLD) * 0.42);
}

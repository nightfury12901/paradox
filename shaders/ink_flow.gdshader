shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled;
// Water, molten iron and the void: flat washes with drawn ripples that move.
#include "ink_common.gdshaderinc"
uniform sampler2D ink_noise : repeat_enable, filter_linear_mipmap;
uniform vec4 deep : source_color = vec4(0.02, 0.14, 0.17, 1.0);
uniform vec4 crest : source_color = vec4(0.45, 0.95, 0.85, 1.0);
uniform float pace = 0.03;
uniform float scale = 0.16;
// 1: lit by itself and never lost in the mist
uniform float molten = 0.0;
// 1: takes its colours from the time he stands in
uniform float of_the_era = 0.0;
varying vec3 world;
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += (textureLod(ink_noise, world.xz * 0.03 + TIME * pace * 0.5, 0.0).r - 0.5) * 0.16;
}
void fragment() {
	float edge = wave_edge(world, ink_noise);
	if ((era_show > 0.5 && edge > 0.0) || (era_show < -0.5 && edge < 0.0)) {
		discard;
	}
	float there = step(edge, 0.0);
	vec4 fog = mix(era_a_fog, era_b_fog, there);
	vec3 glow = mix(era_a_glow.rgb, era_b_glow.rgb, there);
	vec3 top = mix(era_a_high.rgb, era_b_high.rgb, there);
	vec3 low = mix(deep.rgb, mix(fog.rgb * 0.45, top, 0.5), of_the_era);
	vec3 high = mix(crest.rgb, glow, of_the_era);
	float a = texture(ink_noise, world.xz * scale + vec2(TIME * pace, TIME * pace * 0.4)).g;
	float b = texture(ink_noise, world.zx * scale * 0.6 - vec2(TIME * pace * 0.7, 0.0)).g;
	float h = (a + b) * 0.5;
	float lines = 1.0 - smoothstep(0.010, 0.028, abs(fract(h * 7.0) - 0.5) * 0.22);
	float broad = smoothstep(0.52, 0.66, h);
	vec3 c = mix(low, mix(low, high, 0.42), broad);
	c = mix(c, high * mix(0.9, 1.5, molten), lines * mix(0.55, 1.0, molten));
	c = mix(c, high * 1.3, molten * smoothstep(0.40, 0.72, h));
	ALBEDO = c;
	FOG = vec4(fog_colour(fog, glow, top, world, CAMERA_POSITION_WORLD), fog_amount(vec3(world.x, max(world.y, 0.0), world.z), CAMERA_POSITION_WORLD) * mix(1.0, 0.35, molten));
}

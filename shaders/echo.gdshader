shader_type spatial;
render_mode unshaded, cull_back, shadows_disabled;
// An echo is Elias drawn in gold hatching, with the paper showing through.
uniform sampler2D ink_noise : repeat_enable, filter_linear_mipmap;
instance uniform float presence = 1.0;
varying vec3 world;
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float n = textureLod(ink_noise, vec2(world.y * 0.8 - TIME * 0.25, TIME * 0.1), 0.0).r - 0.5;
	VERTEX += NORMAL * n * 0.022;
}
void fragment() {
	float rim = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	vec2 p = FRAGCOORD.xy;
	float n = texture(ink_noise, UV * 0.9 + vec2(0.0, TIME * 0.05)).r;
	float stripe = abs(fract((p.x + p.y) / 9.0 + n * 1.4) - 0.5) * 2.0;
	float edge = 1.0 - smoothstep(0.004, 0.012, UV2.x);
	float ripple = smoothstep(0.86, 1.0, sin(world.y * 7.0 - TIME * 4.0));
	float keep = max(max(smoothstep(0.42, 0.62, rim), edge), max(step(0.66, stripe) * 0.8, ripple * 0.9));
	float gone = texture(ink_noise, UV * 1.7).g;
	if (keep < 0.5 || gone > presence * 1.25) {
		discard;
	}
	ALBEDO = mix(vec3(0.85, 0.42, 0.08), vec3(1.0, 0.80, 0.42), max(rim, ripple)) * 1.25;
}

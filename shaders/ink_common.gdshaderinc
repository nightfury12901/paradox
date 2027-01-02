// Shared by every inked surface in PARADOX.
// Era A is the timeline we are in, era B the one washing outward during a shift.
global uniform vec4 era_a_fog : source_color;
global uniform vec4 era_a_tint : source_color;
global uniform vec4 era_a_glow : source_color;
global uniform vec4 era_b_fog : source_color;
global uniform vec4 era_b_tint : source_color;
global uniform vec4 era_b_glow : source_color;
global uniform vec4 era_a_high : source_color;
global uniform vec4 era_b_high : source_color;
// The pen's own colour, and in alpha how far everything is drawn in the one colour of the paper.
global uniform vec4 era_a_pen : source_color;
global uniform vec4 era_b_pen : source_color;
global uniform vec3 shift_origin;
global uniform float shift_radius;

// 0 = in both eras, -1 = only outside the wave (leaving), 1 = only inside it (arriving)
#ifndef IS_SKY
instance uniform float era_show = 0.0;
// 1 while the Core holds this thing still
instance uniform float held = 0.0;
// 1 for the instant a blow lands
instance uniform float struck = 0.0;
// What clings to it: fire, ink, frost. Alpha is how much.
instance uniform vec4 stain : source_color = vec4(0.0);
#endif

// Signed distance to the edge of the shift wave: negative is inside, in the new era.
float wave_edge(vec3 world, sampler2D noise_tex) {
	float n = texture(noise_tex, world.xz * 0.07 + world.y * 0.05).r - 0.5;
	return distance(world, shift_origin) - shift_radius + n * 3.0;
}

float fog_amount(vec3 world, vec3 cam) {
	float d = distance(world, cam);
	float far_fog = pow(smoothstep(10.0, 66.0, d), 3.0) * 0.965;
	// A skirt of mist where walls meet the ground.
	far_fog = max(far_fog, smoothstep(3.6, -0.4, world.y) * smoothstep(13.0, 46.0, d) * 0.62);
	// The ground mist is thickest in the chasm.
	float low = smoothstep(-1.0, -17.0, world.y);
	return clamp(max(far_fog, low), 0.0, 0.97);
}

// The era's fog alpha says how whole its heavens are: 1 unbroken (light), 0 shattered (dark).
vec3 sky_base(vec4 fog, vec3 glow, vec3 top, float up) {
	vec3 low = mix(fog.rgb, glow, mix(0.62, 0.30, fog.a));
	vec3 high = top;
	vec3 c = mix(low, fog.rgb, smoothstep(-0.06, mix(0.24, 0.16, fog.a), up));
	return mix(c, high, smoothstep(0.10, 0.72, up));
}

vec3 fog_colour(vec4 fog, vec3 glow, vec3 top, vec3 world, vec3 cam) {
	float up = normalize(world - cam).y;
	vec3 base = sky_base(fog, glow, top, up * 0.6);
	// Farther rows of the city are laid in as flat washes, each a step nearer the sky.
	base *= mix(1.0, mix(0.50, 0.74, fog.a), smoothstep(58.0, 130.0, distance(world, cam)));
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	// This renderer encodes FOG to sRGB a second time; undo it so walls match the sky.
	base = pow(base, vec3(2.2));
#endif
	return base;
}

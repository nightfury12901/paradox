// Shared by every inked surface in PARADOX.
// Era A is the timeline we are in, era B the one washing outward during a shift.
global uniform vec4 era_a_fog : source_color;
global uniform vec4 era_a_tint : source_color;
global uniform vec4 era_a_glow : source_color;
global uniform vec4 era_b_fog : source_color;
global uniform vec4 era_b_tint : source_color;
global uniform vec4 era_b_glow : source_color;
global uniform vec3 shift_origin;
global uniform float shift_radius;

// 0 = in both eras, -1 = only outside the wave (leaving), 1 = only inside it (arriving)
instance uniform float era_show = 0.0;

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

vec3 fog_colour(vec3 base, vec3 world, vec3 cam) {
	// Dark above, glowing at the horizon, the way the sky is painted.
	float up = normalize(world - cam).y;
	// Farther rows of the city are laid in darker, like cut paper.
	base *= mix(1.0, 0.5, smoothstep(58.0, 130.0, distance(world, cam)));
	base *= mix(0.95, 0.34, smoothstep(0.02, 0.62, up));
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	// This renderer encodes FOG to sRGB a second time; undo it so walls match the sky.
	base = pow(base, vec3(2.2));
#endif
	return base;
}

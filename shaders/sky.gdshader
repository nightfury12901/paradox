shader_type sky;
// A star chart: orbit rings and constellations ruled in gold on a washed sheet.
// The heavens are whole in the past and broken in the present (see sky_base).
#define IS_SKY
#include "ink_common.gdshaderinc"
global uniform float shift_mix;
uniform sampler2D ink_noise : repeat_enable, filter_linear_mipmap;
uniform vec3 moon_dir = vec3(0.34, 0.30, -0.89);
uniform float moon_size = 0.17;

float ruled(float d, float w) { return 1.0 - smoothstep(w, w * 2.2, abs(d)); }

// One orbit: a circle on the sky, graduated like an astrolabe, missing pieces when broken.
float orbit(vec3 e, vec3 axis, float c, float whole, float seed) {
	vec3 a = normalize(axis);
	vec3 r = normalize(cross(a, vec3(0.13, 1.0, 0.21)));
	float ang = atan(dot(e, r), dot(e, cross(a, r))) / TAU;
	float d = dot(e, a) - c;
	float gap = texture(ink_noise, vec2(ang * 1.6 + seed, seed)).g;
	float keep = mix(smoothstep(0.50, 0.53, gap), 1.0, whole);
	float l = ruled(d, 0.0011) + ruled(d - 0.016, 0.0007);
	float tick = step(abs(fract(ang * 90.0) - 0.5), 0.045) * step(0.0, d) * step(d, 0.016);
	return max(l, tick * 0.8) * keep;
}

vec2 star_at(vec2 cell) { return fract(sin(vec2(dot(cell, vec2(127.1, 311.7)), dot(cell, vec2(269.5, 183.3)))) * 43758.5453); }

float seg(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a, ba = b - a;
	return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
}

void sky() {
	vec4 fog = mix(era_a_fog, era_b_fog, shift_mix);
	vec3 glow = mix(era_a_glow.rgb, era_b_glow.rgb, shift_mix);
	float up = EYEDIR.y;
	float az = atan(EYEDIR.x, -EYEDIR.z);
	vec3 col = sky_base(fog, glow, mix(era_a_high.rgb, era_b_high.rgb, shift_mix), up);
	float cloud = texture(ink_noise, vec2(az * 0.42 + TIME * 0.0012, up * 1.5)).g;
	float cloud2 = texture(ink_noise, vec2(az * 0.9 - TIME * 0.002, up * 3.3)).r;
	col *= mix(1.0, mix(0.62, 1.30, cloud) * mix(0.88, 1.1, cloud2), mix(1.0, 0.55, fog.a));
	vec3 gold = mix(vec3(0.95, 0.66, 0.26), vec3(0.58, 0.36, 0.10), fog.a);
	float clear = smoothstep(0.02, 0.22, up) * mix(0.35, 1.0, smoothstep(0.65, 0.40, cloud));

	float g = orbit(EYEDIR, vec3(0.25, 0.75, -0.62), 0.55, fog.a, 0.1);
	g = max(g, orbit(EYEDIR, vec3(-0.35, 0.62, -0.70), 0.72, fog.a, 0.43));
	g = max(g, orbit(EYEDIR, vec3(0.62, 0.66, -0.20), 0.30, fog.a, 0.77));

	// Constellations: bright stars in a loose grid, joined to a neighbour.
	vec2 q = vec2(az * 2.6, up * 4.2);
	vec2 cell = floor(q);
	float stars = 0.0;
	float joins = 0.0;
	for (int i = -1; i <= 1; i++) {
		for (int j = -1; j <= 1; j++) {
			vec2 c = cell + vec2(float(i), float(j));
			vec2 h = star_at(c);
			vec2 s = c + 0.15 + h * 0.7;
			stars = max(stars, 1.0 - smoothstep(0.012, 0.030 + 0.016 * h.x, length(q - s)));
			vec2 n = c + (h.y > 0.5 ? vec2(1.0, 0.0) : vec2(0.0, 1.0));
			if (h.x > 0.30) joins = max(joins, 1.0 - smoothstep(0.003, 0.009, seg(q, s, n + 0.15 + star_at(n) * 0.7)));
		}
	}
	g = max(g * 0.85, max(stars, joins * 0.38));
	col = mix(col, gold, g * clear * mix(0.85, 0.70, fog.a));

	// A moon with its dark side shaded by ruling.
	vec3 f = normalize(moon_dir);
	vec3 r = normalize(cross(f, vec3(0.0, 1.0, 0.0)));
	vec3 u = cross(r, f);
	if (dot(EYEDIR, f) > 0.2) {
		vec2 p = vec2(dot(EYEDIR, r), dot(EYEDIR, u)) / dot(EYEDIR, f) / moon_size;
		float rad = length(p);
		float lit = smoothstep(-0.25, 0.35, p.x * 0.8 + p.y * 0.5 + (texture(ink_noise, p * 0.25).g - 0.5) * 0.9);
		float cuts = smoothstep(0.35, 0.65, abs(fract((p.x + p.y * 0.3) * 15.0) - 0.5) * 2.0);
		vec3 moon = mix(col * mix(0.7, 1.25, cuts), mix(vec3(0.90, 0.84, 0.68), vec3(0.97, 0.90, 0.72), fog.a), lit);
		moon = mix(moon, gold, ruled(rad - 0.96, 0.016));
		col += glow * 0.16 * exp(-max(rad - 1.0, 0.0) * 1.7) * step(1.0, rad) * (1.0 - fog.a);
		col = mix(col, moon, 1.0 - smoothstep(0.985, 1.0, rad));
		col = mix(col, gold, ruled(rad - 1.22, 0.009) * 0.8);
	}
	if (up < 0.0) { col = mix(col, fog.rgb * 0.5, smoothstep(0.0, -0.5, up)); }
	COLOR = col;
}

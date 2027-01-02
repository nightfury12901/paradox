shader_type sky;
// A star chart: orbit rings and constellations ruled in gold on a washed sheet.
// The heavens are whole in the past and broken in the present (see sky_base).
#define IS_SKY
#include "ink_common.gdshaderinc"
global uniform float shift_mix;
// 0 star chart, 1 drifting pages, 2 rain and tide, 3 a plan on blue paper, 4 nothing but rings
global uniform float sky_kind;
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

// A sheet of paper turning as it falls past, one to a cell of the sky.
float pages(vec2 q, float t, out float shade) {
	float hit = 0.0;
	shade = 0.0;
	for (int k = 0; k < 3; k++) {
		float size = 3.0 + float(k) * 2.6;
		vec2 p = q * size + vec2(t * (0.05 + 0.02 * float(k)), t * 0.07);
		vec2 c = floor(p);
		vec2 h = star_at(c + float(k) * 17.0);
		if (h.x < 0.45) { continue; }
		float turn = h.y * TAU + t * (0.3 + h.x * 0.5);
		vec2 f = p - c - 0.5 - (h - 0.5) * 0.4;
		f = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * f;
		f.x /= 0.25 + 0.75 * abs(cos(turn * 1.7 + h.x * 9.0));
		float d = max(abs(f.x) / 0.16, abs(f.y) / 0.23);
		float in_it = step(d, 1.0);
		float line = smoothstep(0.84, 0.92, d) + step(0.78, fract(f.y * 26.0)) * step(abs(f.x), 0.11) * 0.6;
		shade = mix(shade, line, in_it);
		hit = max(hit, in_it);
	}
	return hit;
}

// The other four heavens. Each is ruled differently, so that no two regions stand under the same one.
vec3 other_sky(vec3 col, vec3 glow, vec3 fog, float whole, float up, float az, vec3 e, float t, float cloud) {
	int kind = int(sky_kind + 0.5);
	if (kind == 1) {
		vec3 ink = mix(vec3(0.16, 0.08, 0.09), vec3(0.30, 0.16, 0.26), step(0.95, 1.0 - whole));
		float shade;
		float on = pages(vec2(az * 1.3, up * 1.9), t, shade) * smoothstep(0.03, 0.16, up);
		col = mix(col, mix(vec3(0.97, 0.94, 0.87), ink, shade * 0.75), on * 0.9);
		float strata = ruled(fract(up * 9.0 + cloud * 1.4) - 0.5, 0.02) * smoothstep(0.02, 0.1, up) * smoothstep(0.7, 0.2, up);
		col = mix(col, ink, strata * 0.16);
		float sun = length(vec2(az + 0.5, (up - 0.34) * 1.2));		// a red seal for a sun
		col = mix(col, vec3(0.74, 0.16, 0.14), (1.0 - smoothstep(0.108, 0.112, sun)) * 0.92);
		col = mix(col, vec3(0.74, 0.16, 0.14), ruled(sun - 0.135, 0.004));
	} else if (kind == 2) {
		if (whole < 0.5) {
			for (int k = 0; k < 2; k++) {		// rain, falling slantwise
				vec2 p = vec2(az * (26.0 + 16.0 * float(k)) + up * 7.0, up * 3.0 + t * (1.5 + float(k)));
				float h = star_at(floor(p) + float(k) * 31.0).x;
				col += glow * 0.20 * step(0.55, h) * smoothstep(0.07, 0.0, abs(fract(p.x) - 0.5)) * smoothstep(0.0, 0.3, fract(p.y)) * smoothstep(0.9, 0.5, fract(p.y));
			}
			float deep = sin(az * 9.0 + sin(up * 7.0 + t * 0.2) * 1.5 + t * 0.15) * 0.5 + 0.5;		// light from the top of the water
			col += glow * 0.16 * pow(deep, 6.0) * smoothstep(0.15, 0.8, up);
		} else {
			float sun = length(vec2(az - 0.15, (up - 0.16) * 1.15));
			col = mix(col, vec3(1.0, 0.93, 0.74), 1.0 - smoothstep(0.155, 0.160, sun));
			float rays = ruled(fract(atan(az - 0.15, up - 0.16) * 5.0) - 0.5, 0.05) * smoothstep(0.2, 0.3, sun) * smoothstep(1.0, 0.3, sun);
			col = mix(col, vec3(1.0, 0.86, 0.6), rays * 0.5);
		}
		float swell = ruled(fract(up * 11.0 + sin(az * 5.0 + t * 0.06) * 0.35 + cloud) - 0.5, 0.03) * smoothstep(0.5, 0.1, up);
		col = mix(col, glow, swell * 0.18);
	} else if (kind == 3) {
		vec2 p = vec2(az * 9.0, up * 11.0);
		float fine = max(ruled(fract(p.x * 2.0) - 0.5, 0.012), ruled(fract(p.y * 2.0) - 0.5, 0.012));
		float coarse = max(ruled(fract(p.x * 0.5) - 0.5, 0.005), ruled(fract(p.y * 0.5) - 0.5, 0.005));
		vec3 pen = mix(glow, vec3(0.86, 0.94, 1.0), whole);
		col = mix(col, pen, max(fine * 0.13, coarse * 0.30) * mix(0.55, 1.0, step(0.1, whole)));
		for (int k = 0; k < 4; k++) {		// construction lines and the arcs of a compass
			float fk = float(k);
			float d = length(vec2(az - 1.1 + fk * 0.9, (up - 0.35 - 0.12 * sin(fk * 2.0)))) - (0.16 + 0.09 * fk);
			col = mix(col, pen, ruled(d, 0.0028) * 0.75);
			col = mix(col, pen, ruled(az * 0.5 * cos(fk) + up * sin(fk + 0.6) - 0.2 - fk * 0.07, 0.0016) * 0.5);
		}
		if (whole < 0.1) {		// three suns that have not been
			for (int k = 0; k < 3; k++) {
				float s = length(vec2(az + 0.55 - 0.5 * float(k), up - 0.26 - 0.1 * float(k))) - 0.11 + 0.028 * float(k);
				col = mix(col, glow, (1.0 - smoothstep(0.0, 0.004, s)) * 0.85);
				col = mix(col, pen, ruled(s - 0.02, 0.002));
			}
		}
	} else {
		float r = 0.0;
		for (int k = 0; k < 7; k++) {
			float fk = float(k);
			vec3 axis = vec3(sin(fk * 1.9 + t * 0.03), 0.7 * cos(fk * 1.3), cos(fk * 2.3 - t * 0.02));
			r = max(r, orbit(e, axis, 0.15 + 0.1 * fk - 0.3 * step(3.5, fk), whole, 0.13 * fk));
		}
		float split = smoothstep(0.03, 0.0, abs(az * 0.35 + (cloud - 0.5) * 0.34)) * smoothstep(-0.15, 0.2, up);		// the tear
		col = mix(col, mix(vec3(0.95, 0.66, 0.26), vec3(0.55, 0.36, 0.12), whole), r * 0.9);
		col = mix(col, glow * 1.3, split * mix(0.95, 0.25, whole));
	}
	return col;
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
	if (sky_kind > 0.5) {
		col = other_sky(col, glow, fog.rgb, fog.a, up, az, EYEDIR, TIME, cloud);
		if (up < 0.0) { col = mix(col, fog.rgb * mix(0.5, 0.9, step(0.95, fog.a)), smoothstep(0.0, -0.5, up)); }
		COLOR = col;
	} else {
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
}

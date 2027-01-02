shader_type spatial;
render_mode cull_disabled, specular_disabled, diffuse_lambert;
// Pen and wash surface. The models carry their own drawing information:
//   UV     position on the face in metres
//   UV2.x  distance in metres to the nearest drawn edge
//   UV2.y  1 - (pattern + 0.9 * random per face); 0 plain, 1 masonry, 2 shingles, 3 planks
//   COLOR  flat wash colour
#include "ink_common.gdshaderinc"

uniform sampler2D ink_noise : repeat_enable, filter_linear_mipmap;
uniform float line_width = 0.018;
uniform float hatch_strength = 0.62;
uniform float hatch_scale = 1.0;
uniform float fog_scale = 1.0;
uniform vec4 flat_add : source_color = vec4(0.0, 0.0, 0.0, 1.0);

const vec3 SKETCH_LIGHT = vec3(-0.50, 0.68, 0.53);
varying vec3 world;
varying vec3 world_n;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

// Engraver's ruling: straight parallel cuts whose width carries the tone, crossed in the darks.
float ruling(vec2 uv, float freq, float tone) {
	float wob = (texture(ink_noise, uv * 0.03 * freq).r - 0.5) * 0.35;
	float a = abs(fract((uv.x * 0.34 + uv.y * 0.94) * freq + wob) - 0.5) * 2.0;
	float b = abs(fract((uv.x * 0.88 - uv.y * 0.47) * freq + wob) - 0.5) * 2.0;
	float w = mix(0.03, 0.52, tone);
	float one = 1.0 - smoothstep(w, w + 0.22, a);
	float two = (1.0 - smoothstep(w * 0.7, w * 0.7 + 0.22, b)) * smoothstep(0.55, 0.85, tone);
	return max(one, two) * smoothstep(0.02, 0.16, tone);
}

float line(float d, float w, float px) {
	return 1.0 - smoothstep(w, w + max(px * 1.2, w * 0.35), d);
}

void fragment() {
	float edge = wave_edge(world, ink_noise);
	if ((era_show > 0.5 && edge > 0.0) || (era_show < -0.5 && edge < 0.0)) {
		discard;
	}
	float inside = step(edge, 0.0);
	vec3 tint = mix(era_a_tint.rgb, era_b_tint.rgb, inside);
	vec4 fog = mix(era_a_fog, era_b_fog, inside);
	vec3 glow = mix(era_a_glow.rgb, era_b_glow.rgb, inside);

	vec3 top = mix(era_a_high.rgb, era_b_high.rgb, inside);
	vec4 quill = mix(era_a_pen, era_b_pen, inside);
	float dist = distance(world, CAMERA_POSITION_WORLD);
	float code = 1.0 - UV2.y;
	float pattern = floor(code + 0.02);
	float seed = clamp((code - pattern) / 0.9, 0.0, 1.0);

	vec4 broad = texture(ink_noise, UV * 0.07 + seed * 3.7);
	vec4 fine = texture(ink_noise, UV * 0.43 + seed);
	float wash = mix(0.72, 1.2, broad.g) * mix(0.9, 1.08, fine.b) * mix(0.84, 1.12, seed);

	// Drawn edges: a pen line that swells, thins and now and then lifts off the paper.
	float px = fwidth(UV2.x);
	float d = UV2.x + (fine.r - 0.5) * line_width * 1.3;
	float w = line_width * mix(0.35, 1.5, broad.r) + px * 0.45;
	float ink = line(d, w, px) * smoothstep(0.20, 0.34, fine.g + 0.14);

	// Patterns are only suggested, in patches, as an illustrator would.
	if (pattern > 0.5) {
		vec2 cell = pattern < 1.5 ? vec2(1.15, 0.52) : (pattern < 2.5 ? vec2(0.52, 0.40) : vec2(3.2, 0.27));
		vec2 q = UV / cell + (fine.rg - 0.5) * 0.10;
		float row = floor(q.y);
		q.x += fract(sin(row * 12.99) * 43.7) ;
		vec2 f = abs(fract(q) - 0.5);
		vec2 to_edge = (0.5 - f) * cell;
		float pd = min(to_edge.x, to_edge.y);
		float patch_mask = smoothstep(0.40, 0.56, texture(ink_noise, UV * 0.045 + 0.3).g + (pattern > 1.5 ? 0.13 : 0.0));
		float ppx = max(fwidth(UV.x), fwidth(UV.y));
		float fade = 1.0 - smoothstep(0.05, 0.16, ppx);
		ink = max(ink, line(pd, line_width * 0.32, ppx) * patch_mask * fade * 0.8);
		float block = fract(sin(dot(vec2(floor(q.x), row), vec2(41.3, 17.7))) * 91.7);
		wash *= mix(1.0, mix(0.76, 1.12, block), fade);
	}

	// Hatching keeps a constant density on screen by stepping through octaves.
	float facing = dot(normalize(world_n), normalize(SKETCH_LIGHT));
	float shade = 1.0 - smoothstep(-0.35, 0.75, facing);
	float lvl = log2(max(dist, 1.5) / 3.0);
	float base_f = 15.0 * hatch_scale;
	float tone = clamp(shade * 0.95 + (0.5 - broad.g) * 0.7, 0.0, 1.0);
	float h0 = ruling(UV, base_f * exp2(-floor(lvl)), tone);
	float h1 = ruling(UV, base_f * exp2(-floor(lvl) - 1.0), tone);
	float hatch = mix(h0, h1, smoothstep(0.55, 1.0, fract(lvl)));

	// Watercolour: pigment drifts warm and cool, and pools where the wash meets an edge.
	vec3 col = COLOR.rgb * tint * wash * mix(vec3(1.13, 1.0, 0.80), vec3(0.84, 0.98, 1.16), smoothstep(0.35, 0.65, broad.b));
	col *= mix(0.74, 1.0, smoothstep(0.0, line_width * 9.0, d + (broad.g - 0.5) * line_width * 5.0));
	// Iron-gall ink: brown by daylight, blue-black at night. Never pure black.
	vec3 pen = quill.rgb;
	col = mix(col, fog.rgb * (0.55 + 0.9 * dot(col, vec3(0.3, 0.6, 0.1))), quill.a);
	col *= mix(vec3(1.0), vec3(0.58, 0.60, 0.72), shade);
	col = mix(col, mix(col * 0.25, pen, 0.5 + 0.5 * quill.a), hatch * hatch_strength);
	col = mix(col, pen, ink);
	// Gold leaf runs beside some of the lines, and glints as you pass.
	float leaf = line(abs(d - w * 2.4), w * 0.34, px * 0.6) * smoothstep(0.58, 0.68, broad.r) * (1.0 - smoothstep(10.0, 34.0, dist));
	float glint = 0.55 + 0.75 * pow(abs(dot(normalize(world - CAMERA_POSITION_WORLD), normalize(vec3(0.4, -0.2, 0.9)))), 3.0);
	col = mix(col, vec3(0.80, 0.52, 0.15) * glint, leaf * 0.6);

	// Held still by the Core: the thing becomes a drawing of itself in gold.
	if (held > 0.0) {
		float lum = dot(col, vec3(0.3, 0.6, 0.1));
		vec3 leafed = mix(vec3(0.16, 0.10, 0.07), vec3(1.0, 0.70, 0.28), clamp(lum * 1.5 + ink * 0.9, 0.0, 1.0));
		col = mix(col, leafed, held * 0.85);
	}
	col = mix(col, stain.rgb * (0.35 + broad.g), stain.a * (0.45 + 0.4 * ink));
	col = mix(col, vec3(1.0, 0.93, 0.78), struck * (0.55 + 0.45 * hatch));
	ALBEDO = col;
	ROUGHNESS = 1.0;
	float spread = 1.0 + max(shift_radius, 0.0) * 0.06;
	float ring = (1.0 - smoothstep(0.0, 0.35 * spread, abs(edge))) + (1.0 - smoothstep(0.0, 2.4 * spread, abs(edge))) * 0.25;
	ring *= step(0.0, shift_radius);
	EMISSION = vec3(1.0, 0.42, 0.10) * ring * 1.1 + flat_add.rgb;
	// Enamel (the whitest wash) holds a little light of its own, so masks read in the dark.
	EMISSION += vec3(0.34, 0.31, 0.25) * smoothstep(0.93, 0.98, COLOR.r) * (1.0 - ink) * (1.0 - hatch * 0.5);
	EMISSION += vec3(0.75, 0.42, 0.10) * held * (ink * 0.9 + 0.10);
	EMISSION += vec3(1.0, 0.85, 0.6) * struck * 0.7 + stain.rgb * stain.a * 0.35;
	FOG = vec4(fog_colour(fog, glow, top, world, CAMERA_POSITION_WORLD), fog_amount(world, CAMERA_POSITION_WORLD) * fog_scale);
}

void light() {
	float l = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	// Light falls in washes, not gradients.
	float a = LIGHT_IS_DIRECTIONAL ? l * ATTENUATION : l * 0.6 + 0.4;
	float band = smoothstep(0.02, 0.10, a) * 0.45 + smoothstep(0.34, 0.46, a) * 0.55;
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * (LIGHT_IS_DIRECTIONAL ? band : a * ATTENUATION);
}

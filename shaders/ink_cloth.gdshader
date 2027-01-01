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

float stripes(vec2 uv, float freq) {
	vec2 p = vec2(uv.x * 0.86 + uv.y * 0.5, uv.y * 0.86 - uv.x * 0.5);
	float warp = texture(ink_noise, p * 0.11 * freq * 0.12).r;
	float s = abs(fract(p.x * freq + warp * 2.2) - 0.5) * 2.0;
	float gap = texture(ink_noise, vec2(p.x * 0.31, p.y * 0.09) * freq * 0.13).g;
	return smoothstep(0.42, 0.78, s) * smoothstep(0.34, 0.56, gap);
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
	vec3 fog = mix(era_a_fog.rgb, era_b_fog.rgb, inside);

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
	float h0 = stripes(UV, base_f * exp2(-floor(lvl)));
	float h1 = stripes(UV, base_f * exp2(-floor(lvl) - 1.0));
	float hatch = mix(h0, h1, smoothstep(0.55, 1.0, fract(lvl)));
	hatch *= mix(0.5, 1.0, shade) * smoothstep(0.34, 0.60, broad.g * 0.8 + 0.12 + shade * 0.3);

	vec3 col = COLOR.rgb * tint * wash;
	col *= mix(1.0, 0.62, shade);
	col *= 1.0 - hatch * hatch_strength;
	col = mix(col, COLOR.rgb * 0.04, ink);
	// Worn upper edges catch a little dry light.
	float rim = line(abs(d - w * 2.2), w * 0.45, px) * smoothstep(0.52, 0.7, broad.r) * (1.0 - smoothstep(8.0, 26.0, dist));
	col += tint * rim * 0.05;

	ALBEDO = col;
	ROUGHNESS = 1.0;
	float spread = 1.0 + max(shift_radius, 0.0) * 0.06;
	float ring = (1.0 - smoothstep(0.0, 0.35 * spread, abs(edge))) + (1.0 - smoothstep(0.0, 2.4 * spread, abs(edge))) * 0.25;
	ring *= step(0.0, shift_radius);
	EMISSION = vec3(1.0, 0.42, 0.10) * ring * 1.1 + flat_add.rgb;
	FOG = vec4(fog_colour(fog, world, CAMERA_POSITION_WORLD), fog_amount(world, CAMERA_POSITION_WORLD) * fog_scale);
}

void light() {
	float l = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	// Light falls in washes, not gradients.
	float a = LIGHT_IS_DIRECTIONAL ? l * ATTENUATION : l * 0.6 + 0.4;
	float band = smoothstep(0.02, 0.10, a) * 0.45 + smoothstep(0.34, 0.46, a) * 0.55;
	DIFFUSE_LIGHT += LIGHT_COLOR / PI * (LIGHT_IS_DIRECTIONAL ? band : a * ATTENUATION);
}

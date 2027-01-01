shader_type sky;
// A dark paper sky, lit from the horizon, with the worn dial of a dead sun behind the tower.
global uniform vec4 era_a_fog : source_color;
global uniform vec4 era_b_fog : source_color;
global uniform float shift_mix;
uniform sampler2D ink_noise : repeat_enable, filter_linear_mipmap;
uniform vec3 dial_dir = vec3(0.34, 0.30, -0.89);
uniform float dial_size = 0.40;
void sky() {
	vec3 base = mix(era_a_fog.rgb, era_b_fog.rgb, shift_mix);
	float up = EYEDIR.y;
	float az = atan(EYEDIR.x, -EYEDIR.z);
	vec3 col = base * mix(1.0, 0.055, smoothstep(0.0, 0.62, up));
	float cloud = texture(ink_noise, vec2(az * 0.42 + TIME * 0.0012, up * 1.5)).g;
	float cloud2 = texture(ink_noise, vec2(az * 0.9 - TIME * 0.002, up * 3.3)).r;
	col *= mix(0.55, 1.25, cloud) * mix(0.85, 1.1, cloud2);

	vec3 f = normalize(dial_dir);
	vec3 r = normalize(cross(f, vec3(0.0, 1.0, 0.0)));
	vec3 u = cross(r, f);
	if (dot(EYEDIR, f) > 0.2) {
		vec2 p = vec2(dot(EYEDIR, r), dot(EYEDIR, u)) / dot(EYEDIR, f) / dial_size;
		float n = texture(ink_noise, p * 0.3).r - 0.5;
		float rad = length(p) + n * 0.03;
		float ang = atan(p.x, p.y);
		float disc = 1.0 - smoothstep(0.93, 1.02, rad);
		vec3 sun = base * mix(0.95, 1.35, cloud) * mix(0.55, 1.0, smoothstep(-1.1, 0.5, -p.y));
		float ticks = abs(fract(ang / TAU * 12.0 + 0.5) - 0.5) * rad;
		float mark = (1.0 - smoothstep(0.02, 0.035, ticks)) * smoothstep(0.68, 0.70, rad) * (1.0 - smoothstep(0.84, 0.86, rad));
		mark = max(mark, 1.0 - smoothstep(0.004, 0.014, abs(rad - 0.9)));
		mark = max(mark, 1.0 - smoothstep(0.003, 0.010, abs(rad - 0.64)));
		sun *= 1.0 - mark * 0.30 * smoothstep(0.35, 0.6, cloud2 + 0.1);
		col = mix(col, sun, disc * 0.9);
		col += base * 0.5 * exp(-max(rad - 1.0, 0.0) * 3.5) * (1.0 - disc);
	}
	if (up < 0.0) { col = mix(base, base * 0.5, smoothstep(0.0, -0.5, up)); }
	COLOR = col;
}

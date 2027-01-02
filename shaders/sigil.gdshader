shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// A clock face in gold line. reveal 0 to 1 draws it round like a hand; 1 to 2 lets it crumble.
uniform sampler2D ink_noise : repeat_enable, filter_linear_mipmap;
uniform vec4 gold : source_color = vec4(1.0, 0.66, 0.24, 1.0);
instance uniform float reveal = 1.0;
instance uniform vec4 dye : source_color = vec4(0.0);
float ring(float r, float at, float w) { return 1.0 - smoothstep(w, w * 2.2, abs(r - at)); }
void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r = length(p);
	float a = fract(atan(p.x, p.y) / TAU + 1.0);
	float n = texture(ink_noise, UV * 1.7).r;
	r += (n - 0.5) * 0.012;
	float ink = max(max(ring(r, 0.94, 0.010), ring(r, 0.86, 0.004)), max(ring(r, 0.58, 0.006), ring(r, 0.20, 0.005)));
	float m = abs(fract(a * 60.0) - 0.5) * 2.0;
	float h = abs(fract(a * 12.0) - 0.5) * 2.0;
	ink = max(ink, smoothstep(0.72, 0.86, m) * step(0.87, r) * step(r, 0.935));
	ink = max(ink, smoothstep(0.90, 0.95, h) * step(0.66, r) * step(r, 0.84));
	float star = abs(fract(a * 8.0) - 0.5) * 2.0;
	ink = max(ink, (1.0 - smoothstep(0.006, 0.016, abs(r - mix(0.20, 0.57, pow(star, 1.6))))) * step(0.2, r) * step(r, 0.58));
	float seen = step(a, reveal) * (1.0 - smoothstep(1.0, 1.9, reveal + n * 0.4 * step(1.0, reveal)));
	float tip = reveal < 1.0 ? exp(-abs(a - reveal) * 26.0) * step(r, 0.95) * 0.5 : 0.0;
	ALBEDO = mix(gold.rgb, dye.rgb, dye.a) * (ink * mix(0.7, 1.5, n) + tip) * max(seen, tip) * 1.6;
}

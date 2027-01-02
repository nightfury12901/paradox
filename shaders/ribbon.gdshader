shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
uniform vec4 gold : source_color = vec4(1.0, 0.60, 0.20, 1.0);
instance uniform vec4 dye : source_color = vec4(0.0);
void fragment() {
	float v = 1.0 - abs(UV.y - 0.5) * 2.0;
	float streak = 0.6 + 0.4 * step(0.35, fract(UV.y * 5.0));
	ALBEDO = mix(gold.rgb, dye.rgb, dye.a) * smoothstep(0.0, 0.5, v) * COLOR.r * streak * 1.5;
}

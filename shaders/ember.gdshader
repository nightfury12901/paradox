shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, blend_add, depth_draw_never;
uniform vec4 own_colour : source_color = vec4(1.0);
instance uniform vec4 dye : source_color = vec4(0.0);
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0]), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[0]), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	float d = abs(UV.x - 0.5) + abs(UV.y - 0.5);
	ALBEDO = mix(own_colour.rgb, dye.rgb, dye.a) * 1.5;
	ALPHA = 1.0 - smoothstep(0.22, 0.48, d);
}

shader_type canvas_item;
// The finished page: vignette, paper tooth, a trace of misregistered print at the corners.
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform sampler2D ink_noise : repeat_enable, filter_linear_mipmap;
uniform float memory = 0.0;
void fragment() {
	vec2 c = SCREEN_UV - 0.5;
	float r = dot(c, c);
	vec2 o = c * r * 0.006;
	vec3 col = vec3(texture(screen, SCREEN_UV + o).r, texture(screen, SCREEN_UV).g, texture(screen, SCREEN_UV - o).b);
	float tooth = texture(ink_noise, FRAGCOORD.xy / 420.0).b - 0.5;
	col *= 1.0 + tooth * 0.16;
	col += tooth * 0.012;
	col *= 1.0 - smoothstep(0.14, 0.66, r) * 0.7;
	float g = dot(col, vec3(0.3, 0.59, 0.11));
	col = mix(col, vec3(g) * vec3(1.05, 0.98, 0.9), memory);
	COLOR = vec4(col, 1.0);
}

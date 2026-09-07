shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform float scanline_intensity = 0.04;
uniform float scanline_count = 800.0;
uniform float vignette_intensity = 0.25;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec4 color = texture(screen_texture, uv);
	float scanline = sin(uv.y * scanline_count) * scanline_intensity;
	color.rgb -= scanline;
	float vignette = uv.x * uv.y * (1.0 - uv.x) * (1.0 - uv.y);
	color.rgb *= clamp(pow(vignette * 15.0, vignette_intensity), 0.0, 1.0);
	COLOR = color;
}
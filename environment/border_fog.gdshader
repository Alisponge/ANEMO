shader_type spatial;
render_mode cull_front;

uniform sampler2D noise_tex : repeat_enable, filter_linear;
uniform vec3 base_color : source_color = vec3(0.02, 0.022, 0.028);
uniform vec3 wisp_color : source_color = vec3(0.08, 0.09, 0.11);
uniform vec2 scroll_speed = vec2(0.015, 0.008);
uniform vec2 uv_tiling = vec2(8.0, 4.0);
// Adjust these two to match the height where your dome hits the ground
uniform float bottom_fade_start = -5.0;
uniform float bottom_fade_end = 15.0;

varying vec2 uv_layer_1;
varying vec2 uv_layer_2;
varying float world_y;

void vertex() {
	vec2 base_uv = UV * uv_tiling;
	uv_layer_1 = base_uv + TIME * scroll_speed;
	uv_layer_2 = base_uv * 1.5 - TIME * (scroll_speed * 0.7);
	// Pass the vertex's world-space height to fragment()
	world_y = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	float n1 = texture(noise_tex, uv_layer_1).r;
	float n2 = texture(noise_tex, uv_layer_2).r;
	float mist = clamp((n1 + n2) * 0.5, 0.0, 1.0);
	
	vec3 mist_col = mix(base_color, wisp_color, mist);
	// Smoothly darken the mist to pure black near ground level
	float height_mask = smoothstep(bottom_fade_start, bottom_fade_end, world_y);
	
	ALBEDO = mist_col * height_mask;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}

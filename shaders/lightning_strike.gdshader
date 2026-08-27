shader_type spatial;
render_mode blend_add, depth_draw_opaque, cull_disabled, unshaded;
uniform sampler2D albedo_texture : source_color, filter_nearest, repeat_enable;
uniform sampler2D noise_texture : repeat_enable;

uniform float distortion_strength = 0.5;
uniform float scroll_speed = 5.0;
uniform vec4 emission_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float emission_energy = 5.0;

uniform vec2 uv_scale = vec2(1.0, 133.0);

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
			vec4(normalize(cross(vec3(0.0, 1.0, 0.0), MAIN_CAM_INV_VIEW_MATRIX[2].xyz)), 0.0),
			vec4(0.0, 1.0, 0.0, 0.0),
			vec4(normalize(cross(MAIN_CAM_INV_VIEW_MATRIX[0].xyz, vec3(0.0, 1.0, 0.0))), 0.0),
			MODEL_MATRIX[3]);
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

void fragment() {
	float taper = 1.0 - UV.y;
	vec2 noise_uv = vec2(UV.x, UV.y - (TIME * scroll_speed));
	float noise_val = texture(noise_texture, noise_uv).r;

	float offset = (noise_val - 0.5) * 2.0;

	vec2 warped_uv = UV;
	warped_uv.x += offset * distortion_strength * taper;

	vec2 tiled_uv = warped_uv * uv_scale;

	vec4 tex_color = texture(albedo_texture, tiled_uv);

	ALBEDO = tex_color.rgb;
	EMISSION = tex_color.rgb * emission_color.rgb * emission_energy;
}